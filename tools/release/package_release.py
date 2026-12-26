#!/usr/bin/env python3
"""BoKo 배포 패키지 만들기 (TEST_PLAN 6.2절 REQ-PROC-181 ①~⑧ · ADR-0027 결정 1 · 3 · 6 · 7 · 8 — P8-P). 진입점 = tools/ci/package_release.sh(맥에서만).

차례(앞이 틀리면 거기서 멈추고 패키지를 내놓지 않는다):
  1 작업 트리   커밋 안 된 것이 하나라도 있으면 멈춤(종료 4). 시험용 --allow-dirty면 계속하되 manifest `git_dirty: true`
  2 템플릿      공식 SHA512-SUMS.txt와 SHA-512를 다시 계산해 대조 → 격리 HOME에 설치(tools/release/godot_templates.sh)
  3 새 사본     커밋을 `git archive`로 새 폴더에 푼다 — 작업 폴더의 git 무시 파일 · 옛 `.godot` 캐시가 섞일 수 없다. 거기서 --import(로그 `ERROR` 0)
  4 모듈 검증   tools/ci/check_modules.sh --all --profile full(D-034) PASS — 결과 줄을 manifest에 그대로
  5 내보내기    windows · linux · macos `--export-release` 종료 0 ∧ 로그 `ERROR` 줄 0(**허용 목록 없음** — 거르지 않고 센다)
  6 형식        `file`(PE32+ x86-64 · ELF x86-64 · Mach-O universal) · 앱 ID · 판 · 저작권 줄 · ad-hoc 서명 확인 · 사본이 커밋 그대로인지
  7 PCK 대조    tools/release/check_release_pck.py(가져오기 기록 사슬까지)
  8 고지 글     engine_notices.gd → make_notices.py
  9 묶기        zip · tar.gz = 고정 시각(커밋 시각) · 정렬 · 정해진 권한 · uid 0 → **두 번 묶어 해시가 같은지**. dmg = hdiutil — 만들 때마다 볼륨 ID · 시각이
                달라 파일 해시는 같을 수 없다(실측 — PHASE8_NOTES_P). 두 번 만들어 **안의 파일 목록 · 권한 · 바이트가 같은지**를 본다.
                세 패키지 모두 다시 열어 넣으려던 것과 같은지 대조한다.
 10 기록        SHA256SUMS · release_manifest.json · PCK-CHECK_<날짜>.json(TEST_PLAN 5.6절 꼴) → 다시 읽어 스스로 검사

산출물 = build/release/<core_version>/(git 무시). 실패하면 build/release/_work/에 로그만 남는다. 기록 · 로그에는 저장소 상대 경로만 남긴다.
사용: package_release.sh [--allow-dirty] [--overlay <폴더>] [--placeholder-readme] [--templates <download 폴더>] [--godot <실행 파일>] [--out <폴더>] [--keep-work] [--replace]
      package_release.sh --verify <build/release/판>             이미 만든 묶음을 다시 검사
      package_release.sh --install-records <build/release/판>    커밋할 기록만 docs/release/<판>/ · docs/phase-reports/evidence/P8/로 복사(시험 묶음은 거부)
  --replace = 같은 판의 **끝난 릴리스 묶음**이 이미 있을 때 버리고 새로 만든다(없으면 멈춘다 — 다시 만들면 해시가 달라 기록과 어긋난다).
  --allow-dirty · --overlay(사본 위에 덮어쓸 파일들) · --placeholder-readme는 **시험용** — 하나라도 쓰면 `git_dirty: true` · 결과 TEST_ONLY(종료 3)로 출시할 수 없음을 남긴다.
마지막 줄: `PACKAGE_RELEASE RESULT: PASS|TEST_ONLY|FAIL …`. 종료 0 PASS · 1 FAIL · 2 사용법 · 3 TEST_ONLY · 4 더러운 트리.
"""
import datetime
import filecmp
import gzip
import hashlib
import io
import json
import os
import plistlib
import re
import shutil
import socket
import stat
import subprocess
import sys
import tarfile
import tempfile
import time
import unicodedata
import zipfile
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
OSES = ("windows", "linux", "macos")
ENGINE_VERSION = "4.7.2.stable.official.ed1daf0bf"
TEMPLATE_DIR = "build/godot_templates/4.7.2-stable/download"
BUNDLE_ID = "app.boko.codingadventure"          # ADR-0027 결정 7
COPYRIGHT_MARK = "© 2026 BoKo"
SUFFIX = {"windows": "windows-x86_64.zip", "linux": "linux-x86_64.tar.gz", "macos": "macos-universal.dmg"}
EXPORT_FILE = {"windows": "BoKo.exe", "linux": "BoKo.x86_64", "macos": "BoKo.app"}
VOLUME = "BoKo"                                 # dmg를 열면 보이는 이름. 앱도 BoKo.app — 엔진이 만드는 dmg는 긴 이름이 되어 직접 만든다
APPS_LINK, APPS_LINK_TARGET = "Applications", "/Applications"      # dmg 안 바로 가기 — 보호자가 BoKo를 끌어다 놓는 자리(Queen D-175)
READMES = ("README_ko.txt", "README_en.txt")
README_DIR = "docs/release/package"
ERROR_LINE = re.compile(r"ERROR|Parse Error")
ANSI = re.compile(r"\x1b\[[0-9;]*m")
HEX64 = re.compile(r"^[0-9a-f]{64}$")
OS_XATTRS = ("com.apple.provenance",)           # macOS가 스스로 붙이는 표시 — 우리가 넣은 것이 아니다


class Stop(Exception):
    def __init__(self, reason, code=1):
        super().__init__(reason)
        self.code = code


def say(text):
    print("[package] " + text, flush=True)


def sha256_of(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def git(repo, *args):
    p = subprocess.run(["git", "-C", repo] + list(args), stdin=subprocess.DEVNULL, capture_output=True)
    if p.returncode != 0:
        raise Stop("git_%s_failed" % args[0])
    return p.stdout


def git_state(repo):
    """→ (커밋 40자, 커밋 안 된 것 목록). 추적 안 된 파일도 더러움이다(내보내기는 폴더를 훑는다)."""
    commit = git(repo, "rev-parse", "HEAD").decode().strip()
    rows = [r for r in git(repo, "status", "--porcelain", "-z", "--untracked-files=all").decode("utf-8", "replace").split("\0") if r]
    return commit, rows


def count_errors(text):
    """내보내기 로그의 오류 줄 수. 어떤 줄도 빼지 않는다(허용 목록 없음 — TEST_PLAN 181 ③)."""
    return sum(1 for line in ANSI.sub("", text).splitlines() if ERROR_LINE.search(line))


def core_version(src):
    """판은 언제나 프로젝트에서 읽는다(도구에 판을 적어 두지 않는다). 두 자리가 다르면 멈춘다."""
    with open(os.path.join(src, "project.godot"), encoding="utf-8") as h:
        project = re.search(r'^config/version="([^"]+)"', h.read(), re.M)
    found = ""
    for top, _dirs, files in os.walk(os.path.join(src, "core")):
        if "core_info.gd" in files:
            with open(os.path.join(top, "core_info.gd"), encoding="utf-8") as h:
                m = re.search(r'\bCORE_VERSION\b[^=\n]*=\s*"([^"]+)"', h.read())
            found = m.group(1) if m else ""
    if not project or not found or project.group(1) != found:
        raise Stop("core_version_mismatch project.godot=%s core_info.gd=%s" % (project.group(1) if project else "-", found or "-"))
    if not re.match(r"^\d+\.\d+\.\d+$", found):
        raise Stop("core_version_not_semver")
    return found


def without_local_names(text, places=()):
    """로그 · 기록에서 이 컴퓨터의 자리와 이름을 걷는다 — 오류 줄은 언제나 원본에서 센 뒤에 바꾼다."""
    for place, name in list(places) + [(REPO, "<repo>"), (os.path.expanduser("~"), "<home>")]:
        for form in (os.path.realpath(place), place):
            text = text.replace(form, name)
    host = socket.gethostname()
    for word, name in ((os.environ.get("USER", ""), "<user>"), (host, "<host>"), (host.split(".")[0], "<host>")):
        if len(word) >= 3:
            text = re.sub(r"(?<![A-Za-z0-9])%s(?![A-Za-z0-9])" % re.escape(word), name, text)
    return re.sub(r"(?<![\w>.])(/Users|/home)/[^/\s\"']+", r"\1/<user>", text)


# --- 묶기 -----------------------------------------------------------------------------------------------------------------------------------
def walk_sorted(root):
    """root 아래 모든 것(root 제외)을 이름 순으로 (상대 경로, 절대 경로, lstat)."""
    rows = []
    for top, dirs, files in os.walk(root):
        for name in dirs + files:
            full = os.path.join(top, name)
            rows.append((unicodedata.normalize("NFC", os.path.relpath(full, root).replace(os.sep, "/")), full, os.lstat(full)))
    return sorted(rows)


def row_of(rel, st_mode, data=None, sha=None, size=0, link=""):
    if stat.S_ISDIR(st_mode):
        return {"path": rel, "type": "dir", "mode": "%04o" % stat.S_IMODE(st_mode)}
    if stat.S_ISLNK(st_mode):
        return {"path": rel, "type": "link", "target": link}
    if data is not None:
        sha, size = hashlib.sha256(data).hexdigest(), len(data)
    return {"path": rel, "type": "file", "mode": "%04o" % stat.S_IMODE(st_mode), "size": size, "sha256": sha}


def list_tree(root):
    rows = []
    for rel, full, st in walk_sorted(root):
        is_file = stat.S_ISREG(st.st_mode)
        rows.append(row_of(rel, st.st_mode, sha=sha256_of(full) if is_file else None, size=st.st_size,
                           link=os.readlink(full) if stat.S_ISLNK(st.st_mode) else ""))
    return rows


def pack_zip(stage, out, when):
    with zipfile.ZipFile(out, "w") as z:
        for rel, full, st in walk_sorted(stage):
            is_dir = stat.S_ISDIR(st.st_mode)
            info = zipfile.ZipInfo(rel + ("/" if is_dir else ""), time.gmtime(when)[:6])
            info.create_system = 3                     # 권한을 적는 꼴(유닉스)로 고정
            info.external_attr = (st.st_mode & 0xFFFF) << 16 | (0x10 if is_dir else 0)
            data = b""
            if not is_dir:
                with open(full, "rb") as h:
                    data = h.read()
            z.writestr(info, data, zipfile.ZIP_STORED if is_dir else zipfile.ZIP_DEFLATED, 9)


def pack_targz(stage, out, when):
    with open(out, "wb") as raw, gzip.GzipFile(filename="", mode="wb", fileobj=raw, compresslevel=9, mtime=when) as gz, \
            tarfile.open(fileobj=gz, mode="w", format=tarfile.USTAR_FORMAT) as tar:
        for rel, full, st in walk_sorted(stage):
            info = tarfile.TarInfo(rel)
            info.mtime, info.mode = when, stat.S_IMODE(st.st_mode)
            info.uid = info.gid = 0
            info.uname = info.gname = ""
            if stat.S_ISDIR(st.st_mode):
                info.type = tarfile.DIRTYPE
                tar.addfile(info)
            else:
                with open(full, "rb") as h:
                    data = h.read()
                info.size = len(data)
                tar.addfile(info, io.BytesIO(data))


def list_zip(path):
    with zipfile.ZipFile(path) as z:
        return sorted((row_of(i.filename.rstrip("/"), i.external_attr >> 16, None if i.is_dir() else z.read(i)) for i in z.infolist()),
                      key=lambda r: r["path"])


def list_targz(path):
    rows = []
    with tarfile.open(path, "r:gz") as tar:
        for m in tar:
            kind = stat.S_IFDIR if m.isdir() else stat.S_IFREG
            if not (m.isdir() or m.isreg()) or m.uid or m.gid or m.uname or m.gname:
                raise Stop("tar_entry_unexpected:" + m.name)
            rows.append(row_of(m.name, kind | m.mode, None if m.isdir() else tar.extractfile(m).read()))
    return sorted(rows, key=lambda r: r["path"])


def tool(args, timeout=600):
    p = subprocess.run(args, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=timeout)
    return p.returncode, p.stdout.decode("utf-8", "replace")


def make_dmg(stage, out, volume):
    code, text = 1, ""
    for _try in range(3):                              # hdiutil은 색인기가 볼륨을 잡으면 "Resource busy"로 가끔 실패한다
        code, text = tool(["hdiutil", "create", "-volname", volume, "-srcfolder", stage, "-fs", "HFS+", "-format", "UDZO", "-imagekey", "zlib-level=9",
                           "-ov", "-quiet", out])
        if code == 0:
            return
        time.sleep(3)
    raise Stop("dmg_create_failed:%d %s" % (code, text.strip()[:200]))


class Mounted:
    """dmg를 읽기 전용으로 숨겨 붙였다가 뗀다. 붙이는 자리는 시스템 임시 폴더 — 외장 디스크 위 저장소에는 macOS가 붙여 주지 않는다(실측)."""

    def __init__(self, dmg):
        self.dmg, self.point = dmg, ""

    def __enter__(self):
        self.point = tempfile.mkdtemp(prefix="boko_dmg_")
        code, text = tool(["hdiutil", "attach", "-readonly", "-nobrowse", "-noautoopen", "-mountpoint", self.point, self.dmg])
        if code != 0:
            os.rmdir(self.point)
            raise Stop("dmg_attach_failed:%s" % (text.strip().splitlines() or ["-"])[-1][:200])
        return self.point

    def __exit__(self, *_exc):
        for extra in ([], ["-force"], ["-force"]):
            if tool(["hdiutil", "detach", self.point] + extra)[0] == 0:
                os.rmdir(self.point)
                return
            time.sleep(2)


def foreign_xattrs(root):
    """OS가 스스로 붙이는 것 밖의 확장 속성(격리 표시 등) 줄."""
    _code, text = tool(["/usr/bin/xattr", "-r", "-s", root])   # -s = 바로 가기(Applications)는 가리키는 폴더가 아니라 링크 자체를 본다
    return [line for line in text.splitlines() if line.strip() and not line.endswith(tuple(": " + a for a in OS_XATTRS))]


def signature_ok(app):
    """ad-hoc 서명이 붙어 있고 봉인이 맞는가."""
    return tool(["codesign", "--verify", "--deep", "--strict", app])[0] == 0 and "Signature=adhoc" in tool(["codesign", "-dv", app])[1]


def list_dmg(dmg):
    with Mounted(dmg) as top:
        extra = foreign_xattrs(top)
        if extra:
            raise Stop("dmg_unexpected_xattr:" + extra[0].replace(top, "")[:120])
        if not signature_ok(os.path.join(top, "BoKo.app")):
            raise Stop("macos_signature_in_dmg")
        return list_tree(top)


def same_listing(a, b, what):
    if a != b:
        left, right = {r["path"]: r for r in a}, {r["path"]: r for r in b}
        diff = [p for p in sorted(set(left) | set(right)) if left.get(p) != right.get(p)]
        raise Stop("%s:%s" % (what, ",".join(diff[:5]) or "order"))


# --- 형식 ------------------------------------------------------------------------------------------------------------------------------------
def file_type(path):
    code, text = tool(["file", "-b", path])
    if code != 0:
        raise Stop("file_command_failed")
    return " ".join(text.splitlines()[0].split())      # 첫 줄만 — universal 실행 파일은 다음 줄에 절대 경로를 되풀이한다


def type_ok(os_name, text):
    need = {"windows": ("PE32+ executable", "x86-64"), "linux": ("ELF 64-bit LSB", "x86-64"),
            "macos": ("Mach-O universal binary", "x86_64", "arm64")}[os_name]
    return text.startswith(need[0]) and all(n in text for n in need[1:])


def package_type_ok(os_name, text):
    return text.startswith({"windows": "Zip archive data", "linux": "gzip compressed data", "macos": ""}[os_name])


def pe_strings(path):
    """Windows 판 정보(VS_VERSION_INFO)의 글 값들."""
    with open(path, "rb") as h:
        data = h.read()
    found = {}
    for key in ("LegalCopyright", "FileVersion", "ProductVersion", "ProductName", "FileDescription"):
        mark = b"\x01\x00" + key.encode("utf-16-le") + b"\0\0"      # wType = 1(글) · 이름 · 끝
        at = data.find(mark)
        if at >= 0:
            text = data[at + len(mark):at + len(mark) + 400].decode("utf-16-le", "replace").lstrip("\0")
            found[key] = text.split("\0")[0]
    return found


def for_windows(data):
    """안내 글을 Windows 메모장 꼴로: UTF-8 BOM + CRLF."""
    text = data.decode("utf-8-sig").replace("\r\n", "\n").replace("\r", "\n")      # splitlines()는 쪽 나눔 문자(이용 조건 글에 있다)까지 줄로 자른다
    return b"\xef\xbb\xbf" + (text[:-1] if text.endswith("\n") else text).replace("\n", "\r\n").encode("utf-8") + b"\r\n"


def for_unix(data):
    return "\n".join(data.decode("utf-8-sig").splitlines()).encode("utf-8") + b"\n"


# --- 포장 ------------------------------------------------------------------------------------------------------------------------------------
class Packager:
    def __init__(self, opts):
        self.opts = opts
        self.godot = opts.get("godot") or os.environ.get("GODOT_BIN") or shutil.which("godot") or "/opt/homebrew/bin/godot"
        self.root = os.path.abspath(opts.get("out") or os.path.join(REPO, "build", "release"))
        self.work = os.path.join(self.root, "_work")
        self.src, self.home, self.exp = (os.path.join(self.work, n) for n in ("src", "home", "export"))
        self.logs = os.path.join(self.work, "logs")
        self.test_only = []
        self.packages = {n: {} for n in OSES}

    def clean(self, text):
        return without_local_names(text, [(self.src, "<src>"), (self.work, "<work>"), (self.root, "<out>")])

    def run(self, args, label, timeout, cwd=None):
        """격리 HOME · 최소 환경 · 외부 시간 제한으로 돌리고 로그를 남긴다 → (종료 코드, 로그 원문)"""
        env = {"PATH": os.environ.get("PATH", "/usr/bin:/bin"), "HOME": self.home, "XDG_DATA_HOME": self.home + "/.local/share",
               "XDG_CONFIG_HOME": self.home + "/.config", "TMPDIR": os.environ.get("TMPDIR", "/tmp"), "LANG": "en_US.UTF-8", "GODOT_BIN": self.godot}
        p = subprocess.run([os.path.join(REPO, "tools/ci/to"), str(timeout)] + args, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                           stderr=subprocess.STDOUT, env=env, cwd=cwd or self.work)
        text = p.stdout.decode("utf-8", "replace")
        with open(os.path.join(self.logs, label + ".log"), "w", encoding="utf-8") as h:
            h.write(self.clean(ANSI.sub("", text)))
        return p.returncode, text

    def templates_dir(self):
        if self.opts.get("templates"):
            return self.opts["templates"]
        main = os.path.dirname(git(REPO, "rev-parse", "--path-format=absolute", "--git-common-dir").decode().strip())
        for base in (REPO, main):                      # 작업 트리에 없으면 주 저장소 것을 읽기만 한다
            if os.path.isdir(os.path.join(base, TEMPLATE_DIR)):
                return os.path.join(base, TEMPLATE_DIR)
        raise Stop("templates_not_found")

    def prepare(self):
        self.commit, dirty = git_state(REPO)
        if dirty and not self.opts.get("allow_dirty"):
            for row in dirty[:10]:
                say("not committed: " + row)
            raise Stop("dirty_tree files=%d" % len(dirty), 4)
        if dirty:
            self.test_only.append("dirty_tree")
        if sys.platform != "darwin":
            raise Stop("needs_macos")
        self.when = int(git(REPO, "show", "-s", "--format=%ct", self.commit))
        shutil.rmtree(self.work, ignore_errors=True)
        for d in (self.src, self.logs, self.exp, os.path.join(self.home, ".local/share"), os.path.join(self.home, ".config")):
            os.makedirs(d)
        code, text = self.run([self.godot, "--version"], "engine_version", 30)
        if code != 0 or text.strip().splitlines()[-1:] != [ENGINE_VERSION]:
            raise Stop("engine_version_mismatch")
        say("templates: checking SHA-512, installing into the isolated home")
        code, text = self.run([os.path.join(HERE, "godot_templates.sh"), "install", "--dir", self.templates_dir(), "--home", self.home], "templates", 600)
        m = re.search(r"^GODOT_TEMPLATES RESULT: PASS install sha512=([0-9a-f]{128})$", text, re.M)
        if code != 0 or not m:
            raise Stop("templates:" + (text.strip().splitlines() or ["-"])[-1])
        self.template_sha = m.group(1)

    def checkout(self):
        if self.test_only:                             # 더러운 트리 시험: 작업 폴더 그대로(추적 + 추적 안 된 것, git 무시 제외)
            for name in git(REPO, "ls-files", "-z", "-co", "--exclude-standard").decode("utf-8").split("\0"):
                full = os.path.join(REPO, name)
                if name and os.path.isfile(full):
                    os.makedirs(os.path.dirname(os.path.join(self.src, name)), exist_ok=True)
                    shutil.copy2(full, os.path.join(self.src, name))
        else:
            with tarfile.open(fileobj=io.BytesIO(git(REPO, "archive", "--format=tar", self.commit))) as tar:
                tar.extractall(self.src, filter="tar")
        if self.opts.get("overlay"):
            shutil.copytree(self.opts["overlay"], self.src, dirs_exist_ok=True)
            self.test_only.append("overlay")
        self.version = core_version(self.src)
        self.before = {r["path"]: r.get("sha256") for r in list_tree(self.src) if r["type"] == "file"}
        self.out = os.path.join(self.root, self.version)
        if finished_release(self.out) and not self.opts.get("replace"):
            raise Stop("release_exists:%s (rebuilding cannot give the same hashes - use --replace to discard it)" % self.version)
        shutil.rmtree(self.out, ignore_errors=True)    # 지난 시험 묶음이 이번 실패 뒤에 남아 새것으로 보이지 않게
        say("source: fresh copy of %s · version %s" % (self.commit[:7], self.version))
        code, text = self.run([self.godot, "--headless", "--path", self.src, "--import"], "import", 900)
        self.import_errors = count_errors(text)
        if code != 0 or self.import_errors:
            raise Stop("import exit=%d errors=%d" % (code, self.import_errors))

    def modules(self):
        say("modules: full validation")
        report = os.path.join(self.work, "module_full.json")
        code, text = self.run([os.path.join(self.src, "tools/ci/check_modules.sh"), "--path", self.src, "--all", "--profile", "full", "--out", report],
                              "modules_full", 400)
        lines = [ln.strip() for ln in text.splitlines() if ln.startswith("MODULE_VALIDATOR RESULT:")]
        if code != 0 or not lines or not lines[-1].startswith("MODULE_VALIDATOR RESULT: PASS"):
            raise Stop("module_full:" + (lines[-1] if lines else "no_result_line exit=%d" % code))
        self.module_line = lines[-1]
        say(self.module_line)

    def export(self):
        for name in OSES:
            folder = os.path.join(self.exp, name)
            os.makedirs(folder)
            code, text = self.run([self.godot, "--headless", "--path", self.src, "--export-release", name, os.path.join(folder, EXPORT_FILE[name])],
                                  "export_" + name, 900)
            errors = count_errors(text)
            say("export %s: exit=%d errors=%d" % (name, code, errors))
            self.packages[name].update(preset=name, export_exit=code, log_errors=errors)
            if code != 0 or errors:
                raise Stop("export_%s exit=%d errors=%d" % (name, code, errors))
            want = {"BoKo.app"} if name == "macos" else {EXPORT_FILE[name], "BoKo.pck"}
            if set(os.listdir(folder)) != want:
                raise Stop("export_%s_files:%s" % (name, ",".join(sorted(os.listdir(folder)))))
        after = {r["path"]: r.get("sha256") for r in list_tree(self.src) if r["type"] == "file" and not r["path"].startswith(".godot/")}
        changed = sorted(p for p in set(self.before) | set(after) if self.before.get(p) != after.get(p))
        if changed:                                    # 가져오기가 원본을 고치거나 새 파일을 만들면 "커밋 그대로"가 아니다
            raise Stop("source_changed_by_engine:" + ",".join(changed[:5]))

    def app_paths(self, app):
        """→ (실행 파일, PCK) — 앱 묶음 안에 각각 정확히 하나."""
        mac, res = os.path.join(app, "Contents/MacOS"), os.path.join(app, "Contents/Resources")
        exes, pcks = os.listdir(mac), [f for f in os.listdir(res) if f.endswith(".pck")]
        if len(exes) != 1 or len(pcks) != 1:
            raise Stop("app_layout exe=%d pck=%d" % (len(exes), len(pcks)))
        return os.path.join(mac, exes[0]), os.path.join(res, pcks[0])

    def formats(self):
        app = os.path.join(self.exp, "macos", "BoKo.app")
        self.exe = {n: os.path.join(self.exp, n, EXPORT_FILE[n]) for n in ("windows", "linux")}
        self.pck = {n: os.path.join(self.exp, n, "BoKo.pck") for n in ("windows", "linux")}
        self.exe["macos"], self.pck["macos"] = self.app_paths(app)
        for name in OSES:
            text = file_type(self.exe[name])
            if not type_ok(name, text):
                raise Stop("format_%s:%s" % (name, text[:120]))
            self.packages[name].update(file=text, executable_sha256=sha256_of(self.exe[name]), pck_sha256=sha256_of(self.pck[name]))
        with open(os.path.join(app, "Contents/Info.plist"), "rb") as h:
            plist = plistlib.load(h)
        self.copyright = plist.get("NSHumanReadableCopyright", "")
        if plist.get("CFBundleIdentifier") != BUNDLE_ID:
            raise Stop("bundle_id:%s" % plist.get("CFBundleIdentifier"))
        if plist.get("CFBundleShortVersionString") != self.version:
            raise Stop("macos_version:%s" % plist.get("CFBundleShortVersionString"))
        if not signature_ok(app):
            raise Stop("macos_signature")
        self.packages["macos"].update(bundle_id=BUNDLE_ID, signature="adhoc")
        pe = pe_strings(self.exe["windows"])
        if not pe.get("ProductVersion", "").startswith(self.version):
            raise Stop("windows_version:%s" % pe.get("ProductVersion"))
        if COPYRIGHT_MARK not in self.copyright or pe.get("LegalCopyright") != self.copyright:
            raise Stop("copyright_line windows=%s macos=%s" % (pe.get("LegalCopyright"), self.copyright))
        for name in OSES:
            self.packages[name]["copyright"] = self.copyright if name != "linux" else ""

    def pck_check(self):
        self.pck_report = os.path.join(self.work, "PCK-CHECK_%s.json" % datetime.date.today().isoformat())
        args = ["/usr/bin/env", "python3", "-I", os.path.join(HERE, "check_release_pck.py"), "--repo", REPO, "--commit", self.commit,
                "--import-cache", os.path.join(self.src, ".godot/imported"), "--out", self.pck_report]
        for name in OSES:
            args += ["--pck", "%s=%s" % (name, self.pck[name])]
        code, text = self.run(args, "pck_check", 300)
        line = (text.strip().splitlines() or ["-"])[-1]
        say(line)
        if code != 0 or not line.startswith("RELEASE_PCK_CHECK RESULT: PASS"):
            raise Stop("pck_check:" + line)
        with open(self.pck_report, encoding="utf-8") as h:
            res = json.load(h)
        self.pck_summary = {k: res[k] for k in ("result", "compared", "mismatch", "forbidden", "same_across_os")}
        for name in OSES:
            if res["pcks"][name]["sha256"] != self.packages[name]["pck_sha256"]:
                raise Stop("pck_changed_during_check:" + name)
            self.packages[name]["pck_check"] = self.pck_summary

    def notices(self):
        engine, folder = os.path.join(self.work, "engine_notices.json"), os.path.join(self.work, "notices")
        code, text = self.run([self.godot, "--headless", "--path", self.src, "--script", "res://tools/release/engine_notices.gd", "--", "--out", engine],
                              "engine_notices", 120)
        if code != 0 or "ENGINE_NOTICES RESULT: PASS" not in text or count_errors(text):
            raise Stop("engine_notices exit=%d" % code)
        code, text = self.run(["/usr/bin/env", "python3", "-I", os.path.join(HERE, "make_notices.py"), "--src", self.src, "--engine", engine,
                               "--out", folder, "--copyright", self.copyright], "notices", 60)
        self.notice_line = (text.strip().splitlines() or ["-"])[-1]
        say(self.notice_line)
        if code != 0:
            raise Stop("notices:" + self.notice_line)
        self.notice_dir = folder

    def readmes(self):
        texts = {}
        for name in READMES:
            path = os.path.join(self.src, README_DIR, name)
            if os.path.isfile(path):
                with open(path, "rb") as h:
                    texts[name] = h.read()
            elif self.opts.get("placeholder_readme"):
                texts[name] = ("PLACEHOLDER - NOT FOR RELEASE / 자리 글 - 출시용 아님\n%s\n" % self.copyright).encode("utf-8")
                if "placeholder_readme" not in self.test_only:
                    self.test_only.append("placeholder_readme")
            else:
                raise Stop("readme_missing:%s/%s" % (README_DIR, name))
            if COPYRIGHT_MARK not in texts[name].decode("utf-8", "replace"):
                raise Stop("readme_copyright_missing:" + name)
        return texts

    def stage(self):
        """넣을 것을 OS마다 한 폴더에 모은다 — 이름 · 권한 · 시각을 여기서 정한다."""
        texts = self.readmes()
        with open(os.path.join(self.notice_dir, "THIRD_PARTY.txt"), "rb") as h:
            texts["THIRD_PARTY.txt"] = h.read()
        self.stages = {}
        for name in OSES:
            top = os.path.join(self.work, "stage", name)
            body = top if name == "macos" else os.path.join(top, "BoKo")
            os.makedirs(body)
            if name == "macos":
                code, text = tool(["ditto", "--noextattr", "--noqtn", "--norsrc", os.path.join(self.exp, name, "BoKo.app"), os.path.join(body, "BoKo.app")])
                if code != 0:
                    raise Stop("stage_app:" + text.strip()[:120])
            else:
                shutil.copyfile(self.exe[name], os.path.join(body, EXPORT_FILE[name]))
                shutil.copyfile(self.pck[name], os.path.join(body, "BoKo.pck"))
            for file_name, data in texts.items():
                with open(os.path.join(body, file_name), "wb") as h:
                    h.write(for_windows(data) if name == "windows" else for_unix(data))
            shutil.copytree(os.path.join(self.notice_dir, "licenses"), os.path.join(body, "licenses"), copy_function=shutil.copyfile)
            if name == "windows":                                 # 이용 조건 글도 옛 메모장에서 읽히게(줄 끝 · BOM — 다른 안내 글과 같음)
                for file_name in os.listdir(os.path.join(body, "licenses")):
                    with open(os.path.join(body, "licenses", file_name), "rb+") as h:
                        data = for_windows(h.read())
                        h.seek(0)
                        h.write(data)
                        h.truncate()
            runs = {os.path.join(body, EXPORT_FILE[name])} if name != "macos" else set()
            for _rel, full, st in walk_sorted(top):
                if name == "macos" and "/BoKo.app/" in full:      # 앱 안 권한은 내보내기가 정한 그대로(서명과 함께)
                    continue
                os.chmod(full, 0o755 if stat.S_ISDIR(st.st_mode) or full in runs else 0o644)
            if name == "macos":                                   # 권한을 고친 **뒤에** 넣는다 — chmod는 링크를 따라가 진짜 응용 프로그램 폴더를 건드린다
                os.symlink(APPS_LINK_TARGET, os.path.join(body, APPS_LINK))
            for _rel, full, _st in walk_sorted(top):
                os.utime(full, (self.when, self.when), follow_symlinks=False)
            self.stages[name] = top
            names = set(os.listdir(body))
            want = set(texts) | {"licenses"} | ({"BoKo.app", APPS_LINK} if name == "macos" else {EXPORT_FILE[name], "BoKo.pck"})
            if names != want:
                raise Stop("stage_%s_files:%s" % (name, ",".join(sorted(names ^ want))))
        if not signature_ok(os.path.join(self.stages["macos"], "BoKo.app")):
            raise Stop("macos_signature_after_copy")

    def pack(self):
        self.done = os.path.join(self.work, "done")
        again = os.path.join(self.work, "again")
        os.makedirs(self.done)
        os.makedirs(again)
        for name in OSES:
            package = "BoKo-%s-%s" % (self.version, SUFFIX[name])
            first, second = os.path.join(self.done, package), os.path.join(again, package)
            want = list_tree(self.stages[name])
            for path in (first, second):
                if name == "windows":
                    pack_zip(self.stages[name], path, self.when)
                elif name == "linux":
                    pack_targz(self.stages[name], path, self.when)
                else:
                    make_dmg(self.stages[name], path, VOLUME)
                got = {"windows": list_zip, "linux": list_targz}[name](path) if name != "macos" else list_dmg(path)
                same_listing(want, got, "package_content_differs_" + name)
            same_hash = sha256_of(first) == sha256_of(second)
            if name != "macos" and not same_hash:
                raise Stop("repack_hash_differs_" + name)
            text = file_type(first)
            if not package_type_ok(name, text):
                raise Stop("package_format_%s:%s" % (name, text[:120]))
            if name == "macos":
                code, _out = tool(["hdiutil", "verify", first])
                if code != 0:
                    raise Stop("hdiutil_verify exit=%d" % code)
                self.packages[name].update(hdiutil_verify="pass", signature_in_dmg="adhoc_verified")
            self.packages[name].update(name=package, size=os.path.getsize(first), sha256=sha256_of(first), package_file=text,
                                       repack_same_hash=same_hash, repack_same_content=True, contents=want)
            say("%s %d bytes sha256=%s repack=%s" % (package, os.path.getsize(first), self.packages[name]["sha256"],
                                                     "same_hash" if same_hash else "same_content(hash differs)"))

    def records(self):
        manifest = {
            "format": "boko.release_manifest", "version": 1, "commit": self.commit, "git_dirty": bool(self.test_only), "test_only": self.test_only,
            "core_version": self.version, "engine": ENGINE_VERSION, "template_sha512": self.template_sha,
            "built_at_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "archive_time_utc": datetime.datetime.fromtimestamp(self.when, datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "module_full": self.module_line, "import_log_errors": self.import_errors, "notices": self.notice_line,
            "packages": self.packages, "pck_check": dict(self.pck_summary, record=os.path.basename(self.pck_report)),
            "repack_same_hash": all(self.packages[n]["repack_same_hash"] for n in OSES),
            "repack_same_content": all(self.packages[n]["repack_same_content"] for n in OSES),
            "repeat_check": {
                "kind": "repack_from_same_export",
                "single_import_for_all_os": True,
                "results": {n: "same_hash" if self.packages[n]["repack_same_hash"] else "same_content" for n in OSES},
                "clean_clone_rebuild": "not_checked_not_reproducible",
                "note": "Checked: the same exported files packed twice. zip and tar.gz give the same hash; hdiutil writes a new volume id and new times into every "
                        "dmg, so the two images are compared by file list, modes and bytes inside. Not claimed: a rebuild from a clean clone. A fresh engine import "
                        "gives scenes new random node ids (and sometimes slightly different font import data), so its PCK bytes differ - the recorded hashes "
                        "identify this one build.",
            },
            "tools": {"python": sys.version.split()[0], "zlib": zlib.ZLIB_RUNTIME_VERSION},
        }
        sums = "".join("%s  %s\n" % (self.packages[n]["sha256"], self.packages[n]["name"]) for n in OSES)
        with open(os.path.join(self.done, "release_manifest.json"), "w", encoding="utf-8") as h:
            json.dump(manifest, h, ensure_ascii=False, indent=1)
            h.write("\n")
        with open(os.path.join(self.done, "BoKo-%s-SHA256SUMS.txt" % self.version), "w", encoding="utf-8") as h:
            h.write(sums)
        shutil.copyfile(self.pck_report, os.path.join(self.done, os.path.basename(self.pck_report)))
        shutil.copytree(self.logs, os.path.join(self.done, "logs"))
        for rel, full, st in walk_sorted(self.done):   # 개인 자리 · 이름이 남았으면 내놓지 않는다
            if stat.S_ISREG(st.st_mode) and rel.endswith((".json", ".txt", ".log")):
                with open(full, encoding="utf-8") as h:
                    text = h.read()
                if self.clean(text) != text:
                    raise Stop("local_name_in_record:" + rel)
        problems = verify(self.done)
        if problems:
            raise Stop("self_check:" + ",".join(problems[:5]))
        os.rename(self.done, self.out)

    def all(self):
        for step in (self.prepare, self.checkout, self.modules, self.export, self.formats, self.pck_check, self.notices, self.stage, self.pack, self.records):
            step()
        if not self.opts.get("keep_work"):
            shutil.rmtree(self.work, ignore_errors=True)
        verdict = "TEST_ONLY reasons=%s" % ",".join(self.test_only) if self.test_only else "PASS"
        print("PACKAGE_RELEASE RESULT: %s commit=%s version=%s packages=3 repack=windows:same_hash,linux:same_hash,macos:%s" % (
            verdict, self.commit, self.version, "same_hash" if self.packages["macos"]["repack_same_hash"] else "same_content"))
        return 3 if self.test_only else 0


# --- 만든 묶음 다시 검사 ------------------------------------------------------------------------------------------------------------------------
def verify(folder):
    """기록과 패키지가 서로 맞는지 처음부터 다시 본다 → 문제 목록(비면 통과). TEST_PLAN 5.6절 표의 칸 · 꼴."""
    bad = []
    try:
        with open(os.path.join(folder, "release_manifest.json"), encoding="utf-8") as h:
            m = json.load(h)
    except (OSError, ValueError):
        return ["manifest_unreadable"]
    if m.get("format") != "boko.release_manifest" or not re.match(r"^[0-9a-f]{40}$", str(m.get("commit"))):
        bad.append("manifest_head")
    if not isinstance(m.get("git_dirty"), bool) or m.get("git_dirty") != bool(m.get("test_only")):
        bad.append("git_dirty")
    version = str(m.get("core_version"))
    if not str(m.get("module_full", "")).startswith("MODULE_VALIDATOR RESULT: PASS"):
        bad.append("module_full")
    try:
        with open(os.path.join(folder, "BoKo-%s-SHA256SUMS.txt" % version), encoding="utf-8") as h:
            lines = h.read().splitlines()
    except OSError:
        return bad + ["sums_missing"]
    if len(lines) != 3:
        bad.append("sums_lines:%d" % len(lines))
    sums = {}
    for line in lines:
        got = re.match(r"^([0-9a-f]{64})  (\S+)$", line)
        if not got:
            bad.append("sums_shape")
            continue
        sums[got.group(2)] = got.group(1)
    packages = m.get("packages") or {}
    if set(packages) != set(OSES):
        bad.append("packages")
    for name in OSES:
        p = packages.get(name) or {}
        want = "BoKo-%s-%s" % (version, SUFFIX[name])
        path = os.path.join(folder, want)
        if p.get("name") != want or p.get("preset") != name:
            bad.append("name:" + name)
        if p.get("export_exit") != 0 or p.get("log_errors") != 0 or not p.get("file"):
            bad.append("export:" + name)
        if (p.get("pck_check") or {}).get("result") != "PASS":
            bad.append("pck_check:" + name)
        if not p.get("repack_same_content") or (name != "macos" and not p.get("repack_same_hash")):
            bad.append("repack:" + name)
        if not os.path.isfile(path):
            bad.append("package_missing:" + name)
            continue
        sha = sha256_of(path)
        if not HEX64.match(str(p.get("sha256"))) or p.get("sha256") != sha or p.get("size") != os.path.getsize(path):
            bad.append("manifest_hash:" + name)
        if sums.get(want) != sha:
            bad.append("sums_hash:" + name)
        if name == "macos" and sys.platform != "darwin":       # 다른 OS에서는 dmg를 붙여 볼 수 없다 — 해시까지만
            continue
        try:                                                    # 기록끼리만 맞추지 않고 패키지를 실제로 열어 본다(속이 빠진 묶음이 통과하지 않게 — R-α 3)
            if {"windows": list_zip, "linux": list_targz, "macos": list_dmg}[name](path) != p.get("contents"):
                bad.append("contents:" + name)
        except (Stop, OSError, ValueError, zipfile.BadZipFile, tarfile.TarError) as e:
            bad.append("unreadable:%s(%s)" % (name, str(e).split(":")[0][:40] or type(e).__name__))
    record = os.path.join(folder, str((m.get("pck_check") or {}).get("record")))
    try:
        with open(record, encoding="utf-8") as h:
            pck = json.load(h)
        if pck.get("format") != "boko.release_pck_check" or pck.get("commit") != m.get("commit") or pck.get("result") != "PASS" \
                or pck.get("same_across_os") is not True or pck.get("mismatch") != 0 or pck.get("forbidden") != 0 or not pck.get("compared"):
            bad.append("pck_record")
        for name in OSES:
            if (pck.get("pcks") or {}).get(name, {}).get("sha256") != (packages.get(name) or {}).get("pck_sha256"):
                bad.append("pck_hash:" + name)
    except (OSError, ValueError):
        bad.append("pck_record_missing")
    return bad


def finished_release(folder):
    """시험용이 아닌 묶음이 이미 있는가. 다시 만들면 해시가 달라져 커밋된 기록이 가리키는 패키지가 사라지므로 말없이 지우지 않는다."""
    try:
        with open(os.path.join(folder, "release_manifest.json"), encoding="utf-8") as h:
            return json.load(h).get("git_dirty") is not True
    except OSError:
        return False
    except ValueError:
        return True


def install_records(folder, repo):
    """커밋할 기록만 저장소 자리로 복사(패키지는 복사하지 않는다)."""
    problems = verify(folder)
    if problems:
        raise Stop("verify:" + ",".join(problems[:5]))
    with open(os.path.join(folder, "release_manifest.json"), encoding="utf-8") as h:
        m = json.load(h)
    if m["git_dirty"]:
        raise Stop("test_only_build:" + ",".join(m["test_only"]))
    if subprocess.run(["git", "-C", repo, "merge-base", "--is-ancestor", m["commit"], "HEAD"], stdin=subprocess.DEVNULL, capture_output=True).returncode != 0:
        raise Stop("commit_not_in_history")
    release, evidence = os.path.join(repo, "docs/release", m["core_version"]), os.path.join(repo, "docs/phase-reports/evidence/P8")
    os.makedirs(release, exist_ok=True)
    os.makedirs(evidence, exist_ok=True)
    wanted = []
    if not [n for n in os.listdir(folder) if n.startswith("SMOKE_macos_")]:
        raise Stop("smoke_record_missing:macos")
    for name in sorted(os.listdir(folder)):
        to = release if name == "release_manifest.json" or name.endswith("-SHA256SUMS.txt") else evidence if re.match(r"^(PCK-CHECK|SMOKE|AUTO-P8-0[12])_[\w-]+\.(md|json)$", name) else ""
        if name.startswith("AUTO-P8-"):
            with open(os.path.join(folder, name), encoding="utf-8") as h:
                text = h.read()
            if "| 결과 | 통과 |" not in text or m["commit"] not in text or m["packages"]["macos"]["sha256"] not in text:
                raise Stop("auto_record_not_usable:" + name)
        if name.startswith("SMOKE_"):                  # 통과하지 못한 스모크를 증거 자리에 두지 않는다(E 게이트는 있는지만 본다)
            with open(os.path.join(folder, name), encoding="utf-8") as h:
                text = h.read()
            if "| 결과 | 통과 |" not in text or m["commit"] not in text or m["packages"][name.split("_")[1]]["sha256"] not in text:
                raise Stop("smoke_record_not_usable:" + name)
        if to:
            wanted.append((name, to))
    for kind in ("AUTO-P8-01", "AUTO-P8-02"):          # 흐름 점검을 빼먹은 채 기록을 옮기지 않는다(BUG-0141)
        if not [n for n, _to in wanted if n.startswith(kind + "_macos_")]:
            raise Stop("auto_record_missing:" + kind)
    done = []
    for name, to in wanted:                            # 모두 본 뒤에만 옮긴다(반만 옮겨지지 않게)
        target = os.path.join(to, name) if to == release else free_name(os.path.join(to, name), os.path.join(folder, name))
        shutil.copyfile(os.path.join(folder, name), target)
        done.append(os.path.relpath(target, repo))
    return done


def free_name(target, source):
    """같은 날 내보낸 앞 판의 기록을 덮어쓰지 않는다 — 내용이 다른 파일이 이미 있으면 날짜 뒤에 _2, _3 …(D-210)"""
    stem, ext = os.path.splitext(target)
    n = 1
    while os.path.exists(target) and not filecmp.cmp(target, source, shallow=False):
        n += 1
        target = "%s_%d%s" % (stem, n, ext)
    return target


def main(argv):
    opts, args = {}, argv[1:]
    flags = {"--allow-dirty": "allow_dirty", "--placeholder-readme": "placeholder_readme", "--keep-work": "keep_work", "--replace": "replace"}
    values = {"--overlay": "overlay", "--templates": "templates", "--godot": "godot", "--out": "out", "--verify": "verify",
              "--install-records": "install", "--git-state": "git_state", "--check-log": "check_log", "--repo": "repo",
              "--tree-hash": "tree_hash", "--check-record": "check_record", "--core-version": "core_version"}
    while args:
        a = args.pop(0)
        if a in flags:
            opts[flags[a]] = True
        elif a in values and args:
            opts[values[a]] = args.pop(0)
        else:
            print("usage: package_release.sh [--allow-dirty] [--overlay DIR] [--placeholder-readme] [--templates DIR] [--godot BIN] [--out DIR] [--keep-work] [--replace]"
                  " | --verify DIR | --install-records DIR", file=sys.stderr)
            return 2
    try:
        if "verify" in opts:
            problems = verify(opts["verify"])
            print("PACKAGE_VERIFY RESULT: %s problems=%s" % ("FAIL" if problems else "PASS", ",".join(problems) or "-"))
            return 1 if problems else 0
        if "install" in opts:
            for name in install_records(opts["install"], opts.get("repo") or REPO):
                say("copied " + name)
            print("PACKAGE_RECORDS RESULT: PASS")
            return 0
        if "git_state" in opts:                        # 점검용: 트리 상태만
            commit, dirty = git_state(opts["git_state"])
            print("GIT_STATE commit=%s dirty=%s files=%d" % (commit, str(bool(dirty)).lower(), len(dirty)))
            return 4 if dirty else 0
        if "check_log" in opts:                        # 점검용: 로그 하나의 오류 줄 수(포장과 같은 함수)
            with open(opts["check_log"], encoding="utf-8", errors="replace") as h:
                errors = count_errors(h.read())
            print("EXPORT_LOG errors=%d" % errors)
            return 1 if errors else 0
        if "core_version" in opts:                     # 점검용: 판만
            print("CORE_VERSION %s" % core_version(opts["core_version"]))
            return 0
        if "tree_hash" in opts:                        # 스모크용: 폴더의 파일 목록 · 권한 · 바이트를 한 해시로
            print(hashlib.sha256(json.dumps(list_tree(opts["tree_hash"]), sort_keys=True).encode()).hexdigest())
            return 0
        if "check_record" in opts:                     # 스모크용: 기록에 이 컴퓨터의 자리 · 이름이 없는지
            with open(opts["check_record"], encoding="utf-8") as h:
                text = h.read()
            return 0 if without_local_names(text) == text else 1
        return Packager(opts).all()
    except Stop as e:
        label = "PACKAGE_RECORDS" if "install" in opts else "PACKAGE_RELEASE"
        print("%s RESULT: FAIL %s" % (label, e))
        return e.code


if __name__ == "__main__":
    sys.exit(main(sys.argv))
