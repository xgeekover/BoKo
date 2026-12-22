#!/usr/bin/env python3
"""출시 PCK 대조 (TEST_PLAN 6.2절 REQ-PROC-181 ⑥ · D-034 · REQ-MOD-911 · ADR-0027 결정 6 — P8-P).

세 OS 패키지에 들어갈 PCK를 엔진 없이 직접 읽어 "출시 바이트 = 그 커밋"인지 본다. 견주는 기준은 작업 트리 파일이 아니라 **커밋의 git 블롭**이다
(CI가 같은 커밋을 검사했으므로 CI 검사본 = 커밋 블롭 = PCK 바이트). 표준 라이브러리만, 실행 = python3 -I.

보는 것(하나라도 어긋나면 FAIL):
  ① 꼴      PCK 머리(GDPC · 형식 4 · 엔진 4.7.2) · 목록 · 항목 자리가 파일 안 · 항목마다 MD5 · 겹친 이름 · 이상한 경로 · 암호/삭제/차분 표시 0.
            잘린 PCK는 여기서 걸린다.
  ② 바이트  modules/ · core/data/ · localization/ 의 추적된 `.json` 전부와 라이선스 원문 `.txt`(assets/ 아래 · modules/<id>/licenses/ 바로 아래)
            전부가 PCK에 있고 블롭과 바이트까지 같다. 그 밖에 추적 파일과 같은 이름으로 든 항목도 바이트가 같아야 한다. → compared · mismatch
  ③ 변환본  엔진이 바꿔 싣는 파일은 원문과 바이트로 견줄 수 없다(그림·소리·글꼴 = 가져오기 결과, `.gd` = 토큰 `.gdc`, `.tscn`·`.tres` = 이진).
            추적 원본마다 변환본이 **있는지**, `.import`의 uid·importer가 커밋과 같은지, --import-cache를 주면 가져오기 기록의 source_md5 = 원본 블롭 MD5 ∧
            dest_md5 = PCK 안 변환본 MD5인지 본다. `.gdc`와 이진 씬은 있음만 본다 — 내용은 "깨끗한 새 사본에서 새 캐시로 내보냄"(package_release.py)이
            받친다. 결과 JSON `derived`에 센 수와 이 한계를 적는다. 빠짐·어긋남은 mismatch에 센다.
  ④ 금지    시험 · 도구 · 애드온 · 문서 · 빌드 · 숨은 폴더 · override.cfg · 내보내기 설정 · 원문 스크립트(.gd .cs) · .sh .py .ps1 .md .uid · 허용한 자리 밖의
            `.txt`(허용 = 커밋의 export_presets.cfg 포함 목록에 이름으로 적힌 글꼴 · 소리 라이선스 글과 modules/<id>/licenses/*.txt), 그리고
            **커밋으로 설명할 수 없는 모든 항목**(허용 목록 방식 — 추적 안 된 파일이 섞이면 걸린다), 파일 안의 개인 경로 흔적. → forbidden
  ⑤ 세 OS   windows · linux · macos PCK의 SHA-256이 서로 같다. → same_across_os

사용: python3 -I tools/release/check_release_pck.py --pck windows=<파일> --pck linux=<파일> --pck macos=<파일>
        [--repo <저장소>] [--commit <커밋>(기본 HEAD)] [--import-cache <.godot/imported 폴더>] [--out <JSON>]
마지막 줄: `RELEASE_PCK_CHECK RESULT: PASS|FAIL commit=<7자> compared=<n> mismatch=<n> forbidden=<n> same_across_os=true|false reasons=<…|->`
종료: 0 PASS · 1 FAIL · 2 사용법. JSON(boko.release_pck_check)에는 저장소 기준 상대 경로만 적는다.
"""
import hashlib
import json
import os
import re
import struct
import subprocess
import sys

try:
    from compression import zstd                       # 파이썬 3.14부터 표준 — 없으면 스크립트 속을 볼 수 없으므로 떨어뜨린다
except ImportError:
    zstd = None

OSES = ("windows", "linux", "macos")
PACK_FORMAT = 4
ENGINE = (4, 7, 2)
HEADER = struct.Struct("<4s5IQQ")          # 표식 · 형식 · 엔진 셋 · 표시 · 파일 시작 · 목록 자리(뒤에 예약 16 × 4바이트)
FLAG_DIR_ENCRYPTED, FLAG_REL_BASE = 1, 2
EXACT_JSON_ROOTS = ("modules/", "core/data/", "localization/")
RESOURCE_ROOTS = ("modules/", "core/", "presentation/", "localization/", "assets/")
NOT_SHIPPED_NAMES = (".gitkeep", ".gdignore")
NOT_SHIPPED_EXTS = (".uid", ".md")         # 모듈 readme.md = 프리셋 exclude_filter, .uid = 엔진 uid 표로 들어감
FORBIDDEN_DIRS = ("tests/", "tools/", "addons/", "docs/", "build/", ".git", ".claude/")
FORBIDDEN_NAMES = ("override.cfg", "export_presets.cfg", "export_credentials.cfg")
FORBIDDEN_EXTS = (".gd", ".cs", ".sh", ".py", ".ps1", ".cmd", ".md", ".uid")
MODULE_LICENCE = re.compile(r"^modules/[^/]+/licenses/[^/]+\.txt$")
ENGINE_FILES = ("project.binary", ".godot/uid_cache.bin", ".godot/global_script_class_cache.cfg")
LOCAL_PATH_MARKS = (b"/Users/", b"/Volumes/", b"/private/", b"/home/", b":\\Users\\")
QUOTED = re.compile(r'^(\w[\w./]*)="([^"]*)"$', re.M)


class PckError(Exception):
    pass


def read_pck(file_path):
    """PCK 한 개 → (항목 {이름: 바이트}, {"sha256", "size", "files"}). 꼴이 틀리면 PckError(까닭)."""
    with open(file_path, "rb") as h:
        data = h.read()
    info = {"sha256": hashlib.sha256(data).hexdigest(), "size": len(data), "files": 0}
    if len(data) < HEADER.size + 64:
        raise PckError("too_short")
    magic, fmt, major, minor, patch, flags, base, dir_at = HEADER.unpack_from(data, 0)
    if magic != b"GDPC":
        raise PckError("bad_magic")
    if fmt != PACK_FORMAT or (major, minor, patch) != ENGINE:
        raise PckError("unexpected_format:%d/%d.%d.%d" % (fmt, major, minor, patch))
    if flags & FLAG_DIR_ENCRYPTED:
        raise PckError("encrypted_directory")
    if not flags & FLAG_REL_BASE or flags & ~FLAG_REL_BASE:
        raise PckError("unexpected_flags:%d" % flags)

    def take(size, what):
        nonlocal at
        if at + size > len(data):
            raise PckError("truncated:" + what)
        chunk = data[at:at + size]
        at += size
        return chunk

    at = dir_at
    count = struct.unpack("<I", take(4, "directory"))[0]
    entries = {}
    for _ in range(count):
        length = struct.unpack("<I", take(4, "directory"))[0]
        try:
            name = take(length, "directory").rstrip(b"\0").decode("utf-8")
        except UnicodeDecodeError:
            raise PckError("bad_entry_name")
        start, size = struct.unpack("<QQ", take(16, "directory"))
        md5 = take(16, "directory")
        entry_flags = struct.unpack("<I", take(4, "directory"))[0]
        if not name or name.startswith("/") or "\\" in name or "\n" in name or ".." in name.split("/"):
            raise PckError("bad_entry_name")
        if name in entries:
            raise PckError("duplicate_entry:" + name)
        if entry_flags:
            raise PckError("entry_flags_%d:%s" % (entry_flags, name))
        if base + start + size > dir_at:
            raise PckError("entry_out_of_range:" + name)
        blob = data[base + start:base + start + size]
        if hashlib.md5(blob).digest() != md5:
            raise PckError("md5_mismatch:" + name)
        entries[name] = blob
    if at != len(data):
        raise PckError("trailing_bytes:%d" % (len(data) - at))
    info["files"] = count
    return entries, info


class Commit:
    """커밋의 추적 파일 목록과 블롭."""

    def __init__(self, repo, rev):
        self.repo = repo
        self.commit = self._git(["rev-parse", "--verify", rev + "^{commit}"]).decode().strip()
        self.blobs = {}
        for row in self._git(["ls-tree", "-r", "-z", "--full-tree", self.commit]).split(b"\0"):
            if row:
                meta, name = row.split(b"\t", 1)
                self.blobs[name.decode("utf-8")] = meta.split()[2].decode()

    def _git(self, args, stdin=None):
        p = subprocess.run(["git", "-C", self.repo] + args, input=stdin, stdin=None if stdin is not None else subprocess.DEVNULL,
                           stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        if p.returncode != 0:
            raise RuntimeError("git %s failed" % args[0])
        return p.stdout

    def read(self, names):
        """이름들의 블롭 바이트 — `git cat-file --batch` 한 번."""
        names = list(names)
        out = self._git(["cat-file", "--batch"], "".join(self.blobs[n] + "\n" for n in names).encode())
        got, at = {}, 0
        for n in names:
            end = out.index(b"\n", at)
            size = int(out[at:end].split()[2])
            got[n] = out[end + 1:end + 1 + size]
            at = end + 1 + size + 1
        return got


def cfg_values(blob):
    """`.import` · `.remap` 글의 key="value" 줄 → {key: value}."""
    return dict(QUOTED.findall(blob.decode("utf-8", "replace")))


def named_licences(tree):
    """커밋의 내보내기 포함 목록에 **이름으로** 적힌 글꼴 · 소리 라이선스 글."""
    if "export_presets.cfg" not in tree.blobs:
        return set()
    text = tree.read(["export_presets.cfg"])["export_presets.cfg"].decode("utf-8")
    names = {n.strip() for row in re.findall(r'^include_filter="([^"]*)"$', text, re.M) for n in row.split(",")}
    return {n for n in names if n.endswith(".txt") and "*" not in n and n.startswith(("assets/fonts/", "assets/audio/"))}


def compare(entries, tree, import_cache):
    """PCK 하나를 커밋과 견준다 → {"compared", "mismatch": [...], "forbidden": [...], "derived": {...}}"""
    tracked = tree.blobs
    explained = set(ENGINE_FILES)
    mismatch, forbidden = [], []
    derived = {"imported": 0, "scripts": 0, "scenes": 0, "import_chain_checked": 0}

    def bad(name, why):
        mismatch.append({"path": name, "reason": why})

    in_roots = [t for t in tracked if t.startswith(RESOURCE_ROOTS)]
    must = [t for t in in_roots if (t.endswith(".json") and t.startswith(EXACT_JSON_ROOTS)) or (t.endswith(".txt") and t.startswith("assets/"))
            or MODULE_LICENCE.match(t)]
    allowed_txt = named_licences(tree)
    same_name = [e for e in entries if e in tracked and not e.endswith(".import")]
    exact = sorted(set(must) | set(same_name))
    want = tree.read(exact)
    for name in exact:
        explained.add(name)
        if name not in entries:
            bad(name, "missing")
        elif entries[name] != want[name]:
            bad(name, "bytes_differ")

    # 변환본: 추적 원본 → PCK 안 짝
    sources = [t[:-len(".import")] for t in in_roots if t.endswith(".import")]
    originals = tree.read([s for s in sources if s in tracked] + [s + ".import" for s in sources])
    for src in sources:
        note = src + ".import"
        if src not in tracked:
            bad(note, "import_without_source")
            continue
        if note not in entries:
            bad(src, "missing_import")
            continue
        explained.add(note)
        derived["imported"] += 1
        got, committed = cfg_values(entries[note]), cfg_values(originals[note])
        if got.get("uid") != committed.get("uid") or got.get("importer") != committed.get("importer"):
            bad(note, "import_header_differs")
        targets = [v[len("res://"):] for k, v in got.items() if (k == "path" or k.startswith("path.")) and v.startswith("res://")]
        if not targets:
            bad(note, "import_without_target")
        for target in targets:
            explained.add(target)
            if target not in entries:
                bad(target, "missing_import_result")
            elif import_cache:
                record = os.path.join(import_cache, re.sub(r"\.[^.]+$", "", os.path.basename(target)) + ".md5")
                try:
                    with open(record, encoding="utf-8") as h:
                        sums = dict(QUOTED.findall(h.read()))
                except OSError:
                    bad(target, "import_record_missing")
                    continue
                derived["import_chain_checked"] += 1
                if sums.get("source_md5") != hashlib.md5(originals[src]).hexdigest():
                    bad(src, "import_source_differs")
                # 가져오기 결과가 여러 개면 dest_md5는 그것들을 이은 값이다 — 하나일 때만 견준다
                if len(targets) == 1 and sums.get("dest_md5") != hashlib.md5(entries[target]).hexdigest():
                    bad(target, "import_result_differs")
    imported_sources = set(sources)
    for name in in_roots:
        base, ext = os.path.splitext(name)
        if name in want or name in imported_sources or name.endswith(".import") or os.path.basename(name) in NOT_SHIPPED_NAMES \
                or ext in NOT_SHIPPED_EXTS:
            continue
        remap = name + ".remap"
        if ext == ".gd":
            derived["scripts"] += 1
            target, kind = base + ".gdc", "missing_script"
        elif ext in (".tscn", ".tres"):
            derived["scenes"] += 1
            target, kind = None, "missing_scene"
        else:
            bad(name, "not_in_pck")
            continue
        if remap not in entries:
            bad(name, kind)
            continue
        explained.add(remap)
        points = cfg_values(entries[remap]).get("path", "")[len("res://"):]
        explained.add(points)
        if points not in entries or (target and points != target) or (not target and not points.startswith(".godot/exported/")):
            bad(name, kind)

    for name, blob in entries.items():
        why = ""
        if name.startswith(FORBIDDEN_DIRS):
            why = "forbidden_folder"
        elif os.path.basename(name) in FORBIDDEN_NAMES:
            why = "forbidden_file"
        elif name.endswith(FORBIDDEN_EXTS):
            why = "forbidden_type"
        elif name.endswith(".txt") and name not in allowed_txt and not MODULE_LICENCE.match(name):
            why = "text_not_allowed"
        elif name not in explained:
            why = "not_from_commit"
        elif readable(name, blob) is None:
            why = "script_not_readable"
        elif has_local_path(name, readable(name, blob)):
            why = "local_path_inside"
        if why:
            forbidden.append({"path": name, "reason": why})
    return {"compared": len(exact), "mismatch": mismatch, "forbidden": forbidden, "derived": derived}


def readable(name, blob):
    """개인 경로를 찾을 바이트. `.gdc`(토큰으로 바꾼 스크립트)는 zstd로 눌려 있어 그대로 보면 아무것도 안 보인다 → 풀어서 본다. 풀지 못하면 None(떨어뜨림)."""
    if not name.endswith(".gdc"):
        return blob
    if len(blob) < 12 or blob[:4] != b"GDSC" or zstd is None:
        return None
    size = struct.unpack("<I", blob[8:12])[0]
    if size == 0:                                      # 누르지 않은 꼴
        return blob[12:]
    try:
        body = zstd.decompress(blob[12:])
    except zstd.ZstdError:
        return None
    return body if len(body) == size else None


def has_local_path(name, body):
    """스크립트에는 로그에서 개인 경로를 지우는 코드(boko_log)의 조각 "/home/"이 있다 — 거기서는 뒤에 이름이 이어질 때만 경로로 본다(한글 이름도 — BUG-0141)."""
    if name.endswith(".gdc"):
        return re.search(rb"(?:/(?:Users|Volumes|private|home)/|:\\Users\\)(?:[A-Za-z0-9_.-]|[\xc3-\xf4][\x80-\xbf])", body) is not None
    return any(mark in body for mark in LOCAL_PATH_MARKS)


def check(pcks, repo, rev, import_cache):
    """pcks = {os: 파일}. → 결과 dict(boko.release_pck_check)"""
    tree = Commit(repo, rev)
    reasons, infos, details = [], {}, {}
    checked = {}                               # 같은 바이트의 PCK는 한 번만 견준다
    for name in OSES:
        if name not in pcks:
            reasons.append("pck_missing:" + name)
            continue
        try:
            entries, infos[name] = read_pck(pcks[name])
        except OSError:
            reasons.append("pck_unreadable:" + name)
            continue
        except PckError as e:
            reasons.append("pck_broken:%s:%s" % (name, e))
            continue
        sha = infos[name]["sha256"]
        if sha not in checked:
            checked[sha] = compare(entries, tree, import_cache)
        details[name] = checked[sha]
    same = len(infos) == len(OSES) and len({i["sha256"] for i in infos.values()}) == 1
    if not same:
        reasons.append("pck_differs_across_os")
    mismatch = max((len(d["mismatch"]) for d in details.values()), default=0)
    forbidden = max((len(d["forbidden"]) for d in details.values()), default=0)
    compared = min((d["compared"] for d in details.values()), default=0)
    if mismatch:
        reasons.append("mismatch")
    if forbidden:
        reasons.append("forbidden")
    if compared == 0:
        reasons.append("nothing_compared")
    worst = max(details.values(), key=lambda d: len(d["mismatch"]) + len(d["forbidden"]), default=None)
    return {
        "format": "boko.release_pck_check",
        "version": 1,
        "commit": tree.commit,
        "result": "FAIL" if reasons else "PASS",
        "reasons": reasons,
        "compared": compared,
        "mismatch": mismatch,
        "forbidden": forbidden,
        "same_across_os": same,
        "pcks": infos,
        "module_json": len([t for t in tree.blobs if t.startswith("modules/") and t.endswith(".json")]),
        "mismatch_items": worst["mismatch"][:50] if worst else [],
        "forbidden_items": worst["forbidden"][:50] if worst else [],
        "derived": dict(worst["derived"], import_chain="checked" if import_cache else "not_checked",
                        note="engine-converted files cannot be byte-compared with their sources: imported assets are tied to the commit by "
                             "source/result MD5, scripts and scenes only by presence") if worst else {},
    }


def main(argv):
    pcks, repo, rev, cache, out = {}, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."), "HEAD", "", ""
    args = argv[1:]
    try:
        while args:
            a = args.pop(0)
            if a == "--pck":
                name, _, file_path = args.pop(0).partition("=")
                if name not in OSES or not file_path or name in pcks:
                    raise ValueError
                pcks[name] = file_path
            elif a == "--repo":
                repo = args.pop(0)
            elif a == "--commit":
                rev = args.pop(0)
            elif a == "--import-cache":
                cache = args.pop(0)
            elif a == "--out":
                out = args.pop(0)
            else:
                raise ValueError
        if not pcks:
            raise ValueError
    except (ValueError, IndexError):
        print("usage: check_release_pck.py --pck windows=F --pck linux=F --pck macos=F [--repo DIR] [--commit REV] [--import-cache DIR] [--out JSON]",
              file=sys.stderr)
        return 2
    if cache and not os.path.isdir(cache):
        print("RELEASE_PCK_CHECK RESULT: FAIL commit=- compared=0 mismatch=0 forbidden=0 same_across_os=false reasons=import_cache_missing")
        return 1
    try:
        res = check(pcks, repo, rev, cache)
    except RuntimeError as e:
        print("RELEASE_PCK_CHECK RESULT: FAIL commit=- compared=0 mismatch=0 forbidden=0 same_across_os=false reasons=%s" % str(e).replace(" ", "_"))
        return 1
    if out:
        with open(out, "w", encoding="utf-8") as h:
            json.dump(res, h, ensure_ascii=False, indent=1)
            h.write("\n")
    for kind in ("mismatch_items", "forbidden_items"):
        for item in res[kind][:20]:
            print("PCK_%s %s %s" % (kind.split("_")[0].upper(), item["path"], item["reason"]))
    d = res["derived"]
    if d:
        print("PCK_DERIVED imported=%d scripts=%d scenes=%d import_chain=%s(%d)" % (d["imported"], d["scripts"], d["scenes"], d["import_chain"],
                                                                                  d["import_chain_checked"]))
    print("RELEASE_PCK_CHECK RESULT: %s commit=%s compared=%d mismatch=%d forbidden=%d same_across_os=%s reasons=%s" % (
        res["result"], res["commit"][:7], res["compared"], res["mismatch"], res["forbidden"], str(res["same_across_os"]).lower(),
        ",".join(res["reasons"]).replace(" ", "_") or "-"))
    return 0 if res["result"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
