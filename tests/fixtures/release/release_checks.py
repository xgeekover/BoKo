#!/usr/bin/env python3
"""릴리스 도구 자체 시험 — 멀쩡한 견본은 통과하고 **일부러 깨뜨린 견본은 반드시 떨어지는지**(P8-P). 부르는 곳 = tests/unit/tools/test_release_tools.gd.

견본은 실행할 때 임시 폴더에 만든다(커밋된 이진 견본 없음): 작은 git 저장소 + 그 커밋에서 만든 PCK(형식 4 — 엔진 꼴 그대로 손으로 씀) + 깨뜨린 PCK들.
실물 = 도구(check_release_pck.py · package_release.py · make_notices.py · make_guides.py · judge_smoke.py · judge_flow.py · godot_templates.sh) · git · hdiutil(macOS). 대역 = 저장소 ·
PCK · 템플릿 묶음 · 패키지 파일(내용은 짧은 글). 스모크 로그 견본(smoke/)은 실제 내보낸 앱의 헤드리스 실행에서 옮긴 것이다.
사용: python3 -I tests/fixtures/release/release_checks.py <임시 폴더> [시험 묶음 이름…]   끝 줄 `RELEASE_CHECKS RESULT: PASS|FAIL ran=<n> failed=<n> skipped=<n>`
"""
import hashlib
import json
import os
import shutil
import struct
import subprocess
import sys
import tempfile
import unittest
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
TOOLS = os.path.join(REPO, "tools", "release")
TMP = ""
VERSION = "9.8.7"                                  # 실제 판과 다른 값 — 도구에 판이 박혀 있으면 드러난다


def put(root, rel, data):
    path = os.path.join(root, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as h:
        h.write(data if isinstance(data, bytes) else data.encode("utf-8"))
    return path


def run(args, **kw):
    p = subprocess.run(args, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, **kw)
    return p.returncode, p.stdout.decode("utf-8", "replace")


def py(name, *args):
    return run([sys.executable, "-I", os.path.join(TOOLS, name)] + list(args))


def git(root, *args):
    env = {"PATH": os.environ["PATH"], "HOME": root, "GIT_CONFIG_NOSYSTEM": "1", "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.invalid",
           "GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@example.invalid"}
    code, text = run(["git", "-C", root] + list(args), env=env)
    assert code == 0, text
    return text.strip()


def md5(data):
    return hashlib.md5(data).hexdigest()


def write_pck(path, entries, wrong_md5=(), flags=2, entry_flags=0):
    """엔진 PCK 형식 4: 머리 112바이트 · 파일들(16바이트 맞춤) · 끝에 목록."""
    base, body, rows = 112, b"", []
    for name in sorted(entries):
        data = entries[name]
        digest = hashlib.md5(data).digest()
        rows.append((name.encode("utf-8"), len(body), len(data), b"\0" * 16 if name in wrong_md5 else digest))
        body += data + b"\0" * (-len(data) % 16)
    out = struct.pack("<4s5IQQ", b"GDPC", 4, 4, 7, 2, flags, base, base + len(body)) + b"\0" * 64
    out += b"\0" * (base - len(out)) + body + struct.pack("<I", len(rows))
    for name, start, size, digest in rows:
        padded = name + b"\0" * (-len(name) % 4)
        out += struct.pack("<I", len(padded)) + padded + struct.pack("<QQ", start, size) + digest + struct.pack("<I", entry_flags)
    with open(path, "wb") as h:
        h.write(out)
    return path


SOURCE = {
    "project.godot": 'config_version=5\n\n[application]\n\nconfig/version="%s"\n' % VERSION,
    "export_presets.cfg": '[preset.0]\n\ninclude_filter="modules/*/*.json, modules/*/licenses/*.txt, assets/fonts/Test-OFL.txt"\n',
    "core/shared/core_info.gd": 'class_name CoreInfo\nconst CORE_VERSION := "%s"\n' % VERSION,
    "core/data/rules/rules.json": '{"rule": 1}\n',
    "localization/ko/core.json": '{"hello": "안녕"}\n',
    "modules/alpha/manifest.json": '{"module_id": "alpha"}\n',
    "modules/alpha/stages/s01.json": '{"stage": "s01", "coins": 3}\n',
    "modules/alpha/licenses/pack.txt": "module licence\n",
    "modules/alpha/readme.md": "notes\n",
    "modules/alpha/scenes/hub.tscn": "[gd_scene format=3]\n",
    "modules/alpha/scripts/cut.gd": "extends RefCounted\n",
    "modules/alpha/scripts/cut.gd.uid": "uid://aaa\n",
    "modules/alpha/assets/icon.png": b"\x89PNG icon",
    "modules/alpha/assets/icon.png.import": '[remap]\n\nimporter="texture"\nuid="uid://icon"\npath="res://.godot/imported/icon.png-1.ctex"\n\n[deps]\n',
    "assets/fonts/Test-OFL.txt": "SIL OPEN FONT LICENSE\n",
    "presentation/note.txt": "tracked text that is not a licence\n",
    "tests/unit/test_x.gd": "extends Node\n",
    "tools/ci/x.sh": "#!/bin/bash\n",
}


def make_repo(name):
    root = os.path.join(TMP, name)
    shutil.rmtree(root, ignore_errors=True)
    for rel, data in SOURCE.items():
        put(root, rel, data)
    git(root, "init", "-q", "-b", "main")
    git(root, "add", "-A")
    git(root, "commit", "-q", "-m", "base")
    return root


def gdc(body):
    """엔진이 싣는 스크립트 꼴(GDSC · 판 · 푼 크기 · zstd). 파이썬에 zstd가 없으면 누르지 않은 꼴(크기 0)."""
    try:
        from compression import zstd
        return b"GDSC" + struct.pack("<II", 101, len(body)) + zstd.compress(body)
    except ImportError:
        return b"GDSC" + struct.pack("<II", 101, 0) + body


def good_entries():
    raw = {k: v if isinstance(v, bytes) else v.encode("utf-8") for k, v in SOURCE.items()}
    e = {k: raw[k] for k in raw if k.endswith(".json") or k in ("assets/fonts/Test-OFL.txt", "modules/alpha/licenses/pack.txt")}
    e.update({
        "project.binary": b"ECFG", ".godot/uid_cache.bin": b"uids", ".godot/global_script_class_cache.cfg": b"list=[]",
        "modules/alpha/assets/icon.png.import": b'[remap]\n\nimporter="texture"\nuid="uid://icon"\npath="res://.godot/imported/icon.png-1.ctex"\n',
        ".godot/imported/icon.png-1.ctex": b"GST2 converted",
        "modules/alpha/scenes/hub.tscn.remap": b'[remap]\n\npath="res://.godot/exported/1/export-1-hub.scn"\n', ".godot/exported/1/export-1-hub.scn": b"RSRC hub",
        "modules/alpha/scripts/cut.gd.remap": b'[remap]\n\npath="res://modules/alpha/scripts/cut.gdc"\n', "modules/alpha/scripts/cut.gdc": gdc(b"cut \0/home/\0"),
        "core/shared/core_info.gd.remap": b'[remap]\n\npath="res://core/shared/core_info.gdc"\n', "core/shared/core_info.gdc": gdc(b"info"),
    })
    return e


class PckCheck(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.repo = make_repo("pck_repo")
        # presentation/note.txt는 "추적됐지만 실으면 안 되는 글"이라 멀쩡한 견본에서는 저장소에서 뺀 커밋을 쓴다
        git(cls.repo, "rm", "-q", "presentation/note.txt")
        git(cls.repo, "commit", "-q", "-m", "without note")
        cls.cache = os.path.join(TMP, "cache_good")
        put(cls.cache, "icon.png-1.md5", 'source_md5="%s"\ndest_md5="%s"\n' % (md5(SOURCE["modules/alpha/assets/icon.png"]), md5(b"GST2 converted")))

    def check(self, entries, linux=None, cache=None, commit="HEAD", raw=None, drop=(), **pck):
        one = os.path.join(TMP, "a.pck")
        if raw is None:
            write_pck(one, entries, **pck)
        else:
            put(TMP, "a.pck", raw)
        two = write_pck(os.path.join(TMP, "b.pck"), linux) if linux else one
        args = ["--repo", self.repo, "--commit", commit, "--import-cache", cache or self.cache, "--out", os.path.join(TMP, "pck.json")]
        for os_name, path in (("windows", one), ("linux", two), ("macos", one)):
            if os_name not in drop:
                args += ["--pck", "%s=%s" % (os_name, path)]
        code, text = py("check_release_pck.py", *args)
        with open(os.path.join(TMP, "pck.json"), encoding="utf-8") as h:
            return code, text, json.load(h)

    def fails(self, why, item, entries, **kw):
        code, text, res = self.check(entries, **kw)
        self.assertEqual((code, res["result"]), (1, "FAIL"), text)
        self.assertIn("RELEASE_PCK_CHECK RESULT: FAIL", text)
        self.assertTrue(any(r.startswith(why) for r in res["reasons"]), res["reasons"])
        if item:
            found = [(i["path"], i["reason"]) for i in res["mismatch_items"] + res["forbidden_items"]]
            self.assertIn(item, found)
        return res

    def test_good_passes(self):
        code, text, res = self.check(good_entries())
        self.assertEqual(code, 0, text)
        self.assertEqual([res[k] for k in ("format", "result", "compared", "mismatch", "forbidden", "same_across_os")],
                         ["boko.release_pck_check", "PASS", 6, 0, 0, True])
        self.assertEqual(res["commit"], git(self.repo, "rev-parse", "HEAD"))
        self.assertEqual(res["derived"]["import_chain_checked"], 1)

    def test_one_byte_in_module_json(self):
        e = good_entries()
        e["modules/alpha/stages/s01.json"] = e["modules/alpha/stages/s01.json"].replace(b"3", b"4")
        self.fails("mismatch", ("modules/alpha/stages/s01.json", "bytes_differ"), e)

    def test_one_byte_in_core_data(self):
        e = good_entries()
        e["core/data/rules/rules.json"] = b'{"rule": 2}\n'
        self.fails("mismatch", ("core/data/rules/rules.json", "bytes_differ"), e)

    def test_changed_licence_text(self):
        e = good_entries()
        e["assets/fonts/Test-OFL.txt"] += b"x"
        self.fails("mismatch", ("assets/fonts/Test-OFL.txt", "bytes_differ"), e)

    def test_missing_files(self):
        for name, item in (("modules/alpha/manifest.json", ("modules/alpha/manifest.json", "missing")),
                           ("modules/alpha/licenses/pack.txt", ("modules/alpha/licenses/pack.txt", "missing")),
                           (".godot/exported/1/export-1-hub.scn", ("modules/alpha/scenes/hub.tscn", "missing_scene")),
                           ("modules/alpha/scripts/cut.gdc", ("modules/alpha/scripts/cut.gd", "missing_script")),
                           (".godot/imported/icon.png-1.ctex", (".godot/imported/icon.png-1.ctex", "missing_import_result")),
                           ("modules/alpha/assets/icon.png.import", ("modules/alpha/assets/icon.png", "missing_import"))):
            with self.subTest(name):
                e = good_entries()
                del e[name]
                self.fails("mismatch", item, e)

    def test_stale_import(self):
        e = good_entries()
        e[".godot/imported/icon.png-1.ctex"] = b"GST2 older picture"
        self.fails("mismatch", (".godot/imported/icon.png-1.ctex", "import_result_differs"), e)
        stale = os.path.join(TMP, "cache_stale")
        put(stale, "icon.png-1.md5", 'source_md5="%s"\ndest_md5="%s"\n' % (md5(b"older source"), md5(b"GST2 converted")))
        self.fails("mismatch", ("modules/alpha/assets/icon.png", "import_source_differs"), good_entries(), cache=stale)

    def test_forbidden_files(self):
        for name, data, why in (("tests/unit/test_x.gdc", b"GDSC", "forbidden_folder"), ("tools/ci/x.sh", b"#!/bin/bash\n", "forbidden_folder"),
                                ("addons/gdUnit4/plugin.gdc", b"GDSC", "forbidden_folder"), ("override.cfg", b"[autoload]", "forbidden_file"),
                                ("modules/alpha/scripts/cut.gd", b"extends RefCounted\n", "forbidden_type"),
                                ("modules/alpha/stages/untracked.json", b"{}", "not_from_commit"), (".godot/extra.bin", b"x", "not_from_commit"),
                                ("modules/alpha/notes.txt", b"hello", "text_not_allowed"),
                                (".godot/exported/1/export-1-hub.scn", b"RSRC /Users/someone/hub", "local_path_inside"),
                                ("core/shared/core_info.gdc", gdc(b"open(/Users/someone/x)"), "local_path_inside"),
                                ("core/shared/core_info.gdc", gdc("open(/Users/홍길동/x)".encode()), "local_path_inside"),
                                ("core/shared/core_info.gdc", gdc(b"info")[:-3], "script_not_readable")):
            with self.subTest(name):
                self.fails("forbidden", (name, why), dict(good_entries(), **{name: data}))

    def test_tracked_text_outside_licences(self):
        """추적된 글이라도 라이선스 자리가 아니면 싣지 않는다."""
        e = dict(good_entries(), **{"presentation/note.txt": SOURCE["presentation/note.txt"].encode()})
        self.fails("forbidden", ("presentation/note.txt", "text_not_allowed"), e, commit="HEAD~1")

    def test_broken_pck(self):
        whole = open(write_pck(os.path.join(TMP, "whole.pck"), good_entries()), "rb").read()
        for label, raw in (("half", whole[:len(whole) // 2]), ("last_byte", whole[:-1]), ("extra_byte", whole + b"x"), ("empty", b""),
                           ("magic", b"XXXX" + whole[4:]), ("engine", whole[:16] + b"\x03" + whole[17:])):
            with self.subTest(label):
                res = self.fails("pck_broken", None, None, raw=raw)
                self.assertFalse(res["same_across_os"])
        self.fails("pck_broken", None, good_entries(), wrong_md5=("modules/alpha/manifest.json",))
        self.fails("pck_broken", None, good_entries(), entry_flags=2)

    def test_os_packs_must_match(self):
        other = good_entries()
        other[".godot/exported/1/export-1-hub.scn"] = b"RSRC hub, other node ids"
        self.assertFalse(self.fails("pck_differs_across_os", None, good_entries(), linux=other)["same_across_os"])
        self.fails("pck_missing:linux", None, good_entries(), drop=("linux",))


class Tree(unittest.TestCase):
    def test_git_state(self):
        root = make_repo("state_repo")
        self.assertEqual(py("package_release.py", "--git-state", root)[0], 0)
        path = put(root, "stray.txt", "x")
        code, text = py("package_release.py", "--git-state", root)
        self.assertEqual((code, "dirty=true files=1" in text), (4, True), text)
        os.remove(path)
        put(root, "core/data/rules/rules.json", '{"rule": 5}\n')
        self.assertEqual(py("package_release.py", "--git-state", root)[0], 4)

    def test_packager_refuses_dirty_tree(self):
        """진입점 그대로: 도구를 견본 저장소에 넣고 커밋 안 된 파일 하나를 두면 아무것도 만들지 않고 종료 4."""
        root = make_repo("refuse_repo")
        for rel in ("tools/ci/package_release.sh", "tools/ci/to", "tools/release/package_release.py", "tools/release/godot_templates.sh"):
            os.makedirs(os.path.dirname(os.path.join(root, rel)), exist_ok=True)
            shutil.copy2(os.path.join(REPO, rel), os.path.join(root, rel))
        git(root, "add", "-A")
        git(root, "commit", "-q", "-m", "tools")
        put(root, "modules/alpha/stages/s02.json", "{}\n")
        code, text = run([os.path.join(root, "tools/ci/package_release.sh")])
        self.assertEqual(code, 4, text)
        self.assertIn("PACKAGE_RELEASE RESULT: FAIL dirty_tree files=1", text)
        self.assertFalse(os.path.exists(os.path.join(root, "build")))
        self.assertEqual(run([os.path.join(root, "tools/ci/package_release.sh"), "--bogus"])[0], 2)

    def test_version_comes_from_project(self):
        root = make_repo("version_repo")
        self.assertEqual(py("package_release.py", "--core-version", root), (0, "CORE_VERSION %s\n" % VERSION))
        put(root, "project.godot", 'config/version="9.8.8"\n')
        code, text = py("package_release.py", "--core-version", root)
        self.assertEqual(code, 1)
        self.assertIn("core_version_mismatch project.godot=9.8.8 core_info.gd=%s" % VERSION, text)

    def test_log_errors_are_never_filtered(self):
        logs = os.path.join(HERE, "logs")
        self.assertEqual(py("package_release.py", "--check-log", os.path.join(logs, "export_clean.log")), (0, "EXPORT_LOG errors=0\n"))
        # 빈 프리셋 칸이 내던 "알려진" 두 줄(하나는 색 표시 속)도 그대로 센다
        self.assertEqual(py("package_release.py", "--check-log", os.path.join(logs, "export_known_lines.log")), (1, "EXPORT_LOG errors=2\n"))

    def test_records_hide_local_names(self):
        clean, leak = put(TMP, "r1.md", "| 커밋 | abc |\nbuild/release\n"), put(TMP, "r2.md", "log in %s/build\n" % REPO)
        other = put(TMP, "r3.md", "Executable=/Users/someone/BoKo.app\n")
        self.assertEqual([py("package_release.py", "--check-record", p)[0] for p in (clean, leak, other)], [0, 1, 1])


def load_packager():
    import importlib.util
    spec = importlib.util.spec_from_file_location("package_release", os.path.join(TOOLS, "package_release.py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


class Packing(unittest.TestCase):
    WHEN = 1800000000

    def stage(self, name, order=1):
        root = os.path.join(TMP, name)
        shutil.rmtree(root, ignore_errors=True)
        files = [("BoKo/BoKo.x86_64", b"\x7fELF", 0o755), ("BoKo/BoKo.pck", b"pck" * 5000, 0o644), ("BoKo/README_ko.txt", "안내\n".encode(), 0o644),
                 ("BoKo/licenses/a.txt", b"a", 0o644)]
        for rel, data, mode in files[::order]:
            os.chmod(put(root, rel, data), mode)
        return root

    def test_same_content_same_hash(self):
        """만든 차례 · 파일 시각이 달라도 같은 해시, 다시 열면 넣은 것과 같은 목록."""
        m = load_packager()
        one, two = self.stage("s1"), self.stage("s2", -1)
        for root in (one, two):
            for top, dirs, files in os.walk(root):
                for n in dirs:
                    os.chmod(os.path.join(top, n), 0o755)
        os.utime(os.path.join(two, "BoKo/BoKo.pck"), (1, 1))
        for pack, read, ext in ((m.pack_zip, m.list_zip, "zip"), (m.pack_targz, m.list_targz, "tar.gz")):
            with self.subTest(ext):
                a, b = os.path.join(TMP, "one." + ext), os.path.join(TMP, "two." + ext)
                pack(one, a, self.WHEN)
                pack(two, b, self.WHEN)
                self.assertEqual(m.sha256_of(a), m.sha256_of(b))
                self.assertEqual(read(a), m.list_tree(one))
        self.assertIn(("BoKo/BoKo.x86_64", "0755"), [(r["path"], r["mode"]) for r in m.list_targz(os.path.join(TMP, "one.tar.gz")) if r["type"] == "file"])

    def test_any_change_is_seen(self):
        m = load_packager()
        base = self.stage("s3")
        for label, change in (("byte", lambda r: put(r, "BoKo/licenses/a.txt", b"b")), ("mode", lambda r: os.chmod(os.path.join(r, "BoKo/BoKo.x86_64"), 0o644)),
                              ("extra", lambda r: put(r, "BoKo/override.cfg", b"")), ("missing", lambda r: os.remove(os.path.join(r, "BoKo/README_ko.txt")))):
            for pack, read, ext in ((m.pack_zip, m.list_zip, "zip"), (m.pack_targz, m.list_targz, "tar.gz")):
                with self.subTest(label + " " + ext):
                    root = self.stage("s4")
                    change(root)
                    a, b = os.path.join(TMP, "x." + ext), os.path.join(TMP, "y." + ext)
                    pack(base, a, self.WHEN)
                    pack(root, b, self.WHEN)
                    self.assertNotEqual(m.sha256_of(a), m.sha256_of(b))
                    with self.assertRaises(m.Stop):
                        m.same_listing(m.list_tree(base), read(b), "differs")

    @unittest.skipUnless(sys.platform == "darwin", "hdiutil is macOS only")
    def test_dmg_is_compared_by_content(self):
        """dmg는 다시 만들면 파일 해시가 다르다 — 안의 목록 · 바이트로 견주고, 한 바이트가 다르면 떨어진다."""
        m = load_packager()

        def look(path):
            with m.Mounted(path) as top:
                return m.list_tree(top)
        root = self.stage("s5")
        a, b, c = (os.path.join(TMP, n + ".dmg") for n in "abc")
        m.make_dmg(root, a, m.VOLUME)
        m.make_dmg(root, b, m.VOLUME)
        want = m.list_tree(root)
        m.same_listing(want, look(a), "first")
        m.same_listing(want, look(b), "second")
        put(root, "BoKo/licenses/a.txt", b"b")
        m.make_dmg(root, c, m.VOLUME)
        with self.assertRaises(m.Stop):
            m.same_listing(want, look(c), "changed")
        with self.assertRaises(m.Stop):                # 앱이 없으면(서명 확인 불가) 릴리스 목록 읽기는 통과하지 않는다
            m.list_dmg(a)

    @unittest.skipUnless(sys.platform == "darwin", "hdiutil is macOS only")
    def test_dmg_keeps_the_applications_link(self):
        """dmg 안의 응용 프로그램 바로 가기는 링크 그대로 남고, 확장 속성 검사는 링크가 가리키는 진짜 폴더를 보지 않는다."""
        m = load_packager()
        root = self.stage("s6")
        os.symlink(m.APPS_LINK_TARGET, os.path.join(root, m.APPS_LINK))
        rows = [r for r in m.list_tree(root) if r["path"] == m.APPS_LINK]
        self.assertEqual([r.get("target") for r in rows], ["/Applications"])
        out = os.path.join(TMP, "link.dmg")
        m.make_dmg(root, out, m.VOLUME)
        with m.Mounted(out) as top:
            m.same_listing(m.list_tree(root), m.list_tree(top), "link")
            self.assertEqual(os.readlink(os.path.join(top, m.APPS_LINK)), "/Applications")
            self.assertEqual(m.foreign_xattrs(top), [])
        os.remove(os.path.join(root, m.APPS_LINK))
        with m.Mounted(out) as top, self.assertRaises(m.Stop):
            m.same_listing(m.list_tree(root), m.list_tree(top), "link_missing")

    def test_text_forms(self):
        m = load_packager()
        self.assertEqual(m.for_windows("가\n나\n".encode()), b"\xef\xbb\xbf" + "가\r\n나\r\n".encode())
        self.assertEqual(m.for_windows(m.for_windows(b"a\n")), m.for_windows(b"a\n"))
        self.assertEqual(m.for_windows(b"a\n\x0cb\n"), b"\xef\xbb\xbfa\r\n\x0cb\r\n")          # 쪽 나눔 문자는 줄이 아니다
        self.assertEqual(m.for_unix(m.for_windows(b"a\nb\n")), b"a\nb\n")

    def test_wrong_executables(self):
        m = load_packager()
        good = {"windows": "PE32+ executable (GUI) x86-64, for MS Windows", "linux": "ELF 64-bit LSB executable, x86-64, version 1",
                "macos": "Mach-O universal binary with 2 architectures: [x86_64:Mach-O] [arm64]"}
        self.assertTrue(all(m.type_ok(o, t) for o, t in good.items()))
        self.assertFalse(m.type_ok("windows", good["linux"]))
        self.assertFalse(m.type_ok("windows", "PE32 executable (GUI) Intel 80386, for MS Windows"))
        self.assertFalse(m.type_ok("linux", "ELF 64-bit LSB executable, ARM aarch64"))
        self.assertFalse(m.type_ok("macos", "Mach-O 64-bit executable arm64"))


class Records(unittest.TestCase):
    COMMIT = "0123456789abcdef0123456789abcdef01234567"
    made, contents = {}, {}

    def package(self, m, o):
        """진짜로 열리는 작은 패키지(한 번만 만든다) — verify가 속까지 열어 보므로 글 조각으로는 대신할 수 없다."""
        if o not in self.made:
            stage, out = os.path.join(TMP, "mini_" + o), os.path.join(TMP, "mini." + {"windows": "zip", "linux": "tar.gz", "macos": "dmg"}[o])
            if o == "macos":
                put(stage, "BoKo.app/Contents/Info.plist", '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleExecutable</key><string>boko</string>'
                    '<key>CFBundleIdentifier</key><string>test.boko</string><key>CFBundlePackageType</key><string>APPL</string></dict></plist>')
                put(stage, "README_ko.txt", "x")
                if sys.platform == "darwin":
                    os.makedirs(os.path.join(stage, "BoKo.app/Contents/MacOS"))
                    shutil.copyfile("/usr/bin/true", os.path.join(stage, "BoKo.app/Contents/MacOS/boko"))
                    os.chmod(os.path.join(stage, "BoKo.app/Contents/MacOS/boko"), 0o755)
                    self.assertEqual(run(["codesign", "--force", "--sign", "-", os.path.join(stage, "BoKo.app")])[0], 0)
                    m.make_dmg(stage, out, m.VOLUME)
                    self.contents[o] = m.list_dmg(out)
                else:
                    put(TMP, "mini.dmg", "dmg")
                    self.contents[o] = []
            else:
                put(stage, "BoKo/game", "game " + o)
                put(stage, "BoKo/BoKo.pck", "pck")
                (m.pack_zip if o == "windows" else m.pack_targz)(stage, out, 1700000000)
                self.contents[o] = {"windows": m.list_zip, "linux": m.list_targz}[o](out)
            with open(out, "rb") as h:
                self.made[o] = h.read()
        return self.made[o]

    def release(self, name="rel", **over):
        m = load_packager()
        folder = os.path.join(TMP, name)
        shutil.rmtree(folder, ignore_errors=True)
        packages, sums = {}, ""
        for o in m.OSES:
            package = "BoKo-%s-%s" % (VERSION, m.SUFFIX[o])
            put(folder, package, self.package(m, o))
            size, contents = os.path.getsize(os.path.join(folder, package)), self.contents[o]
            sha = m.sha256_of(os.path.join(folder, package))
            sums += "%s  %s\n" % (sha, package)
            packages[o] = {"preset": o, "export_exit": 0, "log_errors": 0, "file": "x", "name": package, "size": size, "sha256": sha, "contents": contents,
                           "pck_check": {"result": "PASS"}, "pck_sha256": "f" * 64, "repack_same_hash": o != "macos", "repack_same_content": True}
        manifest = {"format": "boko.release_manifest", "commit": over.pop("commit", self.COMMIT), "git_dirty": False, "test_only": [], "core_version": VERSION,
                    "module_full": "MODULE_VALIDATOR RESULT: PASS modules=1", "packages": packages, "pck_check": {"result": "PASS", "record": "PCK-CHECK_2026-01-01.json"}}
        manifest.update(over)
        pck = {"format": "boko.release_pck_check", "commit": manifest["commit"], "result": "PASS", "same_across_os": True, "mismatch": 0, "forbidden": 0, "compared": 5,
               "pcks": {o: {"sha256": "f" * 64} for o in m.OSES}}
        put(folder, "release_manifest.json", json.dumps(manifest))
        put(folder, "BoKo-%s-SHA256SUMS.txt" % VERSION, sums)
        put(folder, "PCK-CHECK_2026-01-01.json", json.dumps(pck))
        return folder, manifest, sums, pck

    def problems(self, folder, *want):
        code, text = py("package_release.py", "--verify", folder)
        self.assertEqual(code, 1 if want else 0, text)
        self.assertIn("PACKAGE_VERIFY RESULT: " + ("FAIL" if want else "PASS"), text)
        for w in want:
            self.assertIn(w, text)

    def test_good_and_broken_records(self):
        folder, manifest, sums, pck = self.release()
        self.problems(folder)
        flipped = ("0" if sums[0] != "0" else "1") + sums[1:]
        for label, rel, data, want in (
                ("sum one digit", "BoKo-%s-SHA256SUMS.txt" % VERSION, flipped, "sums_hash:windows"),
                ("sum line gone", "BoKo-%s-SHA256SUMS.txt" % VERSION, sums.split("\n", 1)[1], "sums_lines:2"),
                ("package changed", manifest["packages"]["linux"]["name"], "package linuX", "manifest_hash:linux"),
                ("pck of another commit", "PCK-CHECK_2026-01-01.json", json.dumps(dict(pck, commit="f" * 40)), "pck_record"),
                ("pck failed", "PCK-CHECK_2026-01-01.json", json.dumps(dict(pck, result="FAIL")), "pck_record")):
            with self.subTest(label):
                self.release()
                put(folder, rel, data)
                self.problems(folder, want)
        folder = self.release()[0]
        os.remove(os.path.join(folder, manifest["packages"]["macos"]["name"]))
        self.problems(folder, "package_missing:macos")

    def test_gutted_package_with_matching_records(self):
        """패키지에서 게임 자료를 빼고 해시 · 크기 · 확인값 목록까지 맞춰 고쳐도 떨어진다(R-α 3 — 전에는 통과했다)."""
        m = load_packager()
        for o, pack in (("windows", m.pack_zip), ("linux", m.pack_targz)):
            with self.subTest(o):
                folder, manifest, sums, _pck = self.release()
                stage = os.path.join(TMP, "gutted_" + o)
                put(stage, "BoKo/game", "game " + o)
                path = os.path.join(folder, manifest["packages"][o]["name"])
                old = manifest["packages"][o]["sha256"]
                pack(stage, path, 1700000000)
                new = m.sha256_of(path)
                manifest["packages"][o].update(sha256=new, size=os.path.getsize(path))
                put(folder, "release_manifest.json", json.dumps(manifest))
                put(folder, "BoKo-%s-SHA256SUMS.txt" % VERSION, sums.replace(old, new))
                self.problems(folder, "contents:" + o)

    def test_broken_manifest_values(self):
        base = self.release()[1]
        for key, value, want in (("export_exit", 1, "export:windows"), ("log_errors", 6, "export:windows"), ("repack_same_hash", False, "repack:windows"),
                                 ("repack_same_content", False, "repack:windows"), ("name", "BoKo.zip", "name:windows"), ("pck_sha256", "e" * 64, "pck_hash:windows")):
            with self.subTest(key):
                packages = dict(base["packages"], windows=dict(base["packages"]["windows"], **{key: value}))
                self.problems(self.release(packages=packages)[0], want)
        self.problems(self.release(git_dirty=True)[0], "git_dirty")
        self.problems(self.release(test_only=["overlay"])[0], "git_dirty")
        self.problems(self.release(module_full="MODULE_VALIDATOR RESULT: FAIL")[0], "module_full")

    def test_finished_release_is_not_overwritten(self):
        m = load_packager()
        self.assertTrue(m.finished_release(self.release()[0]))
        self.assertFalse(m.finished_release(self.release(git_dirty=True, test_only=["overlay"])[0]))
        self.assertFalse(m.finished_release(os.path.join(TMP, "nothing_here")))
        self.assertTrue(m.finished_release(os.path.dirname(put(TMP, "damaged/release_manifest.json", "{"))))

    def test_install_only_release_records(self):
        repo = make_repo("records_repo")
        head = git(repo, "rev-parse", "HEAD")
        folder, manifest, _sums, _pck = self.release(commit=head)
        sha = manifest["packages"]["macos"]["sha256"]
        code, text = py("package_release.py", "--install-records", folder, "--repo", repo)
        self.assertEqual((code, "smoke_record_missing:macos" in text), (1, True), text)
        put(folder, "SMOKE_macos_2026-01-01.md", "| 커밋 | %s |\n| 패키지 SHA-256 | %s |\n| 결과 | 실패 |\n" % (head, sha))
        code, text = py("package_release.py", "--install-records", folder, "--repo", repo)
        self.assertEqual((code, "smoke_record_not_usable" in text), (1, True), text)
        put(folder, "SMOKE_macos_2026-01-01.md", "| 커밋 | %s |\n| 패키지 SHA-256 | %s |\n| 결과 | 통과 |\n" % (head, sha))
        put(folder, "AUTO-P8-02_macos_2026-01-01.md", "| 커밋 | %s |\n| 빌드 | %s |\n| 결과 | 실패 |\n" % (head, sha))
        code, text = py("package_release.py", "--install-records", folder, "--repo", repo)
        self.assertEqual((code, "auto_record_not_usable" in text), (1, True), text)
        for kind in ("01", "02"):
            put(folder, "AUTO-P8-%s_macos_2026-01-01.md" % kind, "| 커밋 | %s |\n| 빌드 | %s |\n| 결과 | 통과 |\n" % (head, sha))
        for kind in ("01", "02"):                          # 흐름 점검 기록이 하나라도 없으면 옮기지 않는다(BUG-0141)
            path = os.path.join(folder, "AUTO-P8-%s_macos_2026-01-01.md" % kind)
            os.rename(path, path + ".away")
            code, text = py("package_release.py", "--install-records", folder, "--repo", repo)
            self.assertEqual((code, "auto_record_missing:AUTO-P8-" + kind in text), (1, True), text)
            os.rename(path + ".away", path)
        code, text = py("package_release.py", "--install-records", folder, "--repo", repo)
        self.assertEqual(code, 0, text)
        self.assertEqual(sorted(os.listdir(os.path.join(repo, "docs/release", VERSION))), ["BoKo-%s-SHA256SUMS.txt" % VERSION, "release_manifest.json"])
        self.assertEqual(sorted(os.listdir(os.path.join(repo, "docs/phase-reports/evidence/P8"))), ["AUTO-P8-01_macos_2026-01-01.md", "AUTO-P8-02_macos_2026-01-01.md", "PCK-CHECK_2026-01-01.json", "SMOKE_macos_2026-01-01.md"])
        for over, want in ((dict(commit=head, git_dirty=True, test_only=["dirty_tree"]), "test_only_build"), (dict(commit="f" * 40), "commit_not_in_history")):
            code, text = py("package_release.py", "--install-records", self.release(**over)[0], "--repo", repo)
            self.assertEqual((code, want in text), (1, True), text)


class Notices(unittest.TestCase):
    ROW = "| `%s` | **%s** | https://example.invalid/x | sha | %s | %s | 게임 | 날 |\n"

    def source(self, name, extra=""):
        root = os.path.join(TMP, name)
        shutil.rmtree(root, ignore_errors=True)
        ledger = "# 대장\n\n| 경로 | 이름 | 출처 | 무결성 | 라이선스 | 저작권 | 용도 | 날 |\n|---|---|---|---|---|---|---|---|\n"
        ledger += self.ROW % ("assets/fonts/T.ttf", "Test Font", "SIL OFL 1.1", "Copyright 2020 T") + (self.ROW % ("assets/fonts/T-OFL.txt", "Text", "SIL OFL 1.1", "T")).replace("| sha |", "| SHA-256 `%s` |" % hashlib.sha256(b"OFL text\n").hexdigest())
        ledger += self.ROW % ("assets/audio/song.ogg", "Song", "CC0 1.0", "Someone — CC0") + extra
        ledger += "\n## 자체 제작\n\n| 접두어 | 무엇 |\n|---|---|\n| `assets/audio/own/` | 우리 소리(위 `assets/audio/` 설명) |\n"
        for rel, data in (("assets/THIRD_PARTY.md", ledger), ("assets/fonts/T.ttf", b"f"), ("assets/fonts/T-OFL.txt", "OFL text\n"), ("assets/audio/song.ogg", b"o"),
                          ("assets/audio/own/a.wav", b"w"), ("modules/alpha/manifest.json", "{}")):
            put(root, rel, data)
        return root

    def make(self, root, engine=None, line="© 2026 BoKo. All rights reserved."):
        info = {"format": "boko.engine_notices", "engine": "4.7.2-stable", "license_text": "MIT", "license_info": {"Expat": "x", "Zlib": "z"},
                "copyright_info": [{"name": "Godot Engine", "parts": [{"files": ["*"], "copyright": ["G"], "license": "Expat"}]},
                                   {"name": "Bullet", "parts": [{"files": ["b"], "copyright": ["B"], "license": "Expat and Zlib"}]}]}
        info.update(engine or {})
        out = os.path.join(TMP, "notices")
        shutil.rmtree(out, ignore_errors=True)
        code, text = py("make_notices.py", "--src", root, "--engine", put(TMP, "engine.json", json.dumps(info)), "--out", out, "--copyright", line)
        return code, text, out

    def test_complete(self):
        root = self.source("n1")
        code, text, out = self.make(root)
        self.assertEqual(code, 0, text)
        body = open(os.path.join(out, "THIRD_PARTY.txt"), encoding="utf-8").read()
        for word in ("© 2026 BoKo. All rights reserved.", "Bullet", "Test Font", "Song — Someone", "licenses/font-T-OFL.txt"):
            self.assertIn(word, body)
        self.assertEqual(open(os.path.join(out, "licenses/font-T-OFL.txt"), "rb").read(), b"OFL text\n")
        self.assertNotIn("Independent JPEG Group", body)                       # 그 구성요소가 없으면 적지 않는다
        parts = [{"name": "Godot Engine", "parts": [{"files": ["*"], "copyright": ["G"], "license": "Expat"}]},
                 {"name": "Pictures and fonts", "parts": [{"files": ["j"], "copyright": ["J"], "license": "IJG"}, {"files": ["f"], "copyright": ["F"], "license": "FTL"},
                                                          {"files": ["c"], "copyright": ["C"], "license": "MPL-2.0"}]}]
        code, text, out = self.make(root, {"license_info": {"Expat": "x", "IJG": "i", "FTL": "f", "MPL-2.0": "m"}, "copyright_info": parts})
        self.assertEqual(code, 0, text)
        asked = open(os.path.join(out, "THIRD_PARTY.txt"), encoding="utf-8").read()
        for word in ("based in part on the work of the Independent JPEG Group", "based in part on the work of the FreeType Team",
                     "https://github.com/godotengine/godot/tree/4.7.2-stable"):
            self.assertIn(word, asked)
        self.make(root)
        self.assertIn("Zlib", open(os.path.join(out, "licenses/godot-engine-components.txt"), encoding="utf-8").read())

    def test_module_ledger_without_third_party_rows(self):
        """BUG-0140 — 직접 만든 것만 적은 모듈 대장(예제 섬 sky_garden 그대로)은 통과하고, 서드파티 행이 하나라도 있으면(꼴이 틀려도) 멈춘다."""
        with open(os.path.join(REPO, "docs/module-system/examples/sky_garden/third_party.md"), encoding="utf-8") as h:
            example = h.read()
        rule = "|---|---|---|---|\n"
        self.assertEqual(example.count(rule), 1)
        row = "| `assets/audio/x.ogg` | X | CC0 1.0 | 게임 |\n"
        for label, text, ok in (("own work only", example, True), ("a row", example.replace(rule, rule + row), False),
                                ("a row without code marks", example.replace(rule, rule + row.replace("`", "")), False),
                                ("a row and no header", row, False), ("no table at all", "# 대장\n", True),
                                ("a table under another heading", example + "\n## 서드파티\n\n| 경로 | 무엇 |\n|---|---|\n" + row, False),
                                ("a table without edge pipes", example.replace("## 자체 제작", "경로 | 이름\n---|---\nassets/x.ogg | X\n\n## 자체 제작"), False),
                                ("a list", example.replace("## 자체 제작", "- assets/x.ogg - CC0\n\n## 자체 제작"), False),
                                ("an html table", example.replace("## 자체 제작", "<table><tr><td>x</td></tr></table>\n\n## 자체 제작"), False),
                                ("someone else's work under own work", example.replace("| BoKo 설계", "| Kenney"), False),
                                ("an address", example.replace("처음 — ", "처음 — https://example.invalid "), False)):
            with self.subTest(label):
                root = self.source("n4")
                put(root, "modules/alpha/third_party.md", text)
                code, out, folder = self.make(root)
                self.assertEqual((code == 0, "module_ledger_not_handled:alpha" in out), (ok, not ok), out)
                self.assertEqual(os.path.exists(os.path.join(folder, "THIRD_PARTY.txt")), ok)

    def test_gaps_fail(self):
        for label, change, engine, line, want in (
                ("sound not listed", lambda r: put(r, "assets/audio/stray.ogg", b"o"), None, None, "asset_not_in_ledger:assets/audio/stray.ogg"),
                ("licence text gone", lambda r: os.remove(os.path.join(r, "assets/fonts/T-OFL.txt")), None, None, "ledger_file_missing"),
                ("licence text emptied", lambda r: put(r, "assets/fonts/T-OFL.txt", b""), None, None, "licence_text_changed:assets/fonts/T-OFL.txt"),
                ("engine licence nobody read", lambda r: None, {"license_info": {"Expat": "x", "Zlib": "z", "New-1.0": "n"}}, None, "engine_licence_not_reviewed:New-1.0"),
                ("module licences", lambda r: put(r, "modules/alpha/licenses/p.txt", "x"), None, None, "module_ledger_not_handled:alpha"),
                ("engine licence unknown", lambda r: None, {"license_info": {"Expat": "x"}}, None, "engine_licence_text_missing:Zlib"),
                ("other engine", lambda r: None, {"engine": "4.6.0"}, None, "engine_info_unexpected"),
                ("copyright", lambda r: None, None, "someone else", "copyright_line_unexpected")):
            with self.subTest(label):
                root = self.source("n2")
                change(root)
                code, text, out = self.make(root, engine, line or "© 2026 BoKo.")
                self.assertEqual((code, want in text), (1, True), text)
                self.assertFalse(os.path.exists(os.path.join(out, "THIRD_PARTY.txt")))
        root = self.source("n3", self.ROW % ("assets/audio/song2.ogg", "Song 2", "CC BY-NC 4.0", "Someone"))
        put(root, "assets/audio/song2.ogg", b"o")
        code, text, _out = self.make(root)
        self.assertEqual((code, "unknown_license:assets/audio/song2.ogg" in text), (1, True), text)


class Smoke(unittest.TestCase):
    def judge(self, change=None, code="0", modules="4", extra=(), drop=""):
        folder = tempfile.mkdtemp(dir=TMP)
        paths = {}
        for key, name in (("stdout", "good.stdout.log"), ("log", "good.boko.log"), ("report", "good.module_report.json")):
            with open(os.path.join(HERE, "smoke", name), encoding="utf-8") as h:
                text = h.read()
            if change and change[0] == key:
                self.assertIn(change[1], text)
                text = text.replace(change[1], change[2])
            paths[key] = os.path.join(folder, name)
            if key != drop:
                put(folder, name, text)
        return py("judge_smoke.py", "--label", "t", "--exit", code, "--stdout", paths["stdout"], "--log", paths["log"], "--report", paths["report"],
                  "--modules", modules, *extra)

    def test_good_log(self):
        code, text = self.judge()
        self.assertEqual((code, text), (0, "SMOKE_RUN t PASS loaded=4 quarantined=0 errors=0 warnings=0 reasons=-\n"))
        probe = "RELEASE_SMOKE_PROBE outcome=started state=MAIN_MENU debug=false active=4 total=4\n"
        close = "2026-01-01T00:00:00Z INFO boot window close requested — quitting through T16 {}\n"
        folder = tempfile.mkdtemp(dir=TMP)
        for key, line in (("stdout", probe), ("boko", close)):
            with open(os.path.join(HERE, "smoke", "good.%s.log" % key), encoding="utf-8") as h:
                put(folder, key, h.read() + line)
        self.assertEqual(py("judge_smoke.py", "--label", "h", "--exit", "0", "--stdout", os.path.join(folder, "stdout"), "--log", os.path.join(folder, "boko"),
                            "--report", os.path.join(HERE, "smoke", "good.module_report.json"), "--modules", "4", "--probe")[0], 0)

    def test_broken_logs(self):
        for label, kw, want in (
                ("quarantined", dict(change=("log", '"loaded":4,"quarantined":0', '"loaded":3,"quarantined":1')), "quarantined_1"),
                ("one module short", dict(change=("log", '"loaded":4,"quarantined":0', '"loaded":3,"quarantined":0')), "loaded_3_of_4"),
                ("report", dict(change=("report", '"status": "loaded"', '"status": "quarantined"')), "module_report"),
                ("error in game log", dict(change=("log", " INFO save save loaded", " ERROR save save loaded")), "error_lines"),
                ("engine error", dict(change=("stdout", "[BoKo INFO] boot: boot finished", "ERROR: Condition failed\n[BoKo INFO] boot: boot finished")), "error_lines"),
                ("never finished", dict(change=("log", "boot boot finished", "boot boot stopped")), "boot_finished_line"),
                ("debug build", dict(change=("log", '"profile":"release"', '"profile":"debug"')), "assembled_line"),
                ("lock held", dict(change=("log", '"lock":"acquired"', '"lock":"held"')), "assembled_line"),
                ("other engine", dict(change=("stdout", "v4.7.2.stable", "v4.6.0.stable")), "engine_line"),
                ("crash", dict(code="134"), "exit_134"), ("timeout", dict(code="124"), "exit_124"),
                ("no game log", dict(drop="log"), "log_missing"), ("no report", dict(drop="report"), "module_report_missing"),
                ("no probe", dict(extra=("--probe",)), "probe_line"), ("no real window", dict(extra=("--windowed",)), "no_real_renderer")):
            with self.subTest(label):
                code, text = self.judge(**kw)
                self.assertEqual((code, " FAIL " in text, want in text), (1, True, True), text)


class Templates(unittest.TestCase):
    TPZ = "Godot_v4.7.2-stable_export_templates.tpz"

    def folder(self, version="4.7.2.stable", skip=""):
        root = os.path.join(TMP, "templates")
        shutil.rmtree(root, ignore_errors=True)
        os.makedirs(root)
        names = ["windows_release_x86_64.exe", "windows_debug_x86_64.exe", "linux_release.x86_64", "linux_debug.x86_64", "macos.zip"]
        with zipfile.ZipFile(os.path.join(root, self.TPZ), "w") as z:
            for n in names:
                if n != skip:
                    z.writestr("templates/" + n, n)
            z.writestr("templates/version.txt", version + "\n")
        with open(os.path.join(root, self.TPZ), "rb") as h:
            put(root, "SHA512-SUMS.txt", "%s  %s\n" % (hashlib.sha512(h.read()).hexdigest(), self.TPZ))
        return root

    def tool(self, *args):
        return run([os.path.join(TOOLS, "godot_templates.sh")] + list(args))

    def test_install_into_given_home_only(self):
        root, home = self.folder(), os.path.join(TMP, "iso_home")
        shutil.rmtree(home, ignore_errors=True)
        code, text = self.tool("install", "--dir", root, "--home", home)
        self.assertEqual((code, "RESULT: PASS install" in text), (0, True), text)
        found = [os.path.join(t, f) for t, _d, files in os.walk(home) for f in files]
        self.assertEqual(len(found), 6)

    def test_broken_templates(self):
        root = self.folder()
        with open(os.path.join(root, self.TPZ), "ab") as h:
            h.write(b"x")
        for args, want in ((("verify", "--dir", root), "sha512_mismatch"), (("install", "--dir", root, "--home", os.path.join(TMP, "h2")), "sha512_mismatch"),
                           (("verify", "--dir", TMP), "not_downloaded")):
            code, text = self.tool(*args)
            self.assertEqual((code, want in text), (1, True), text)
        self.assertFalse(os.path.exists(os.path.join(TMP, "h2")))
        code, text = self.tool("install", "--dir", self.folder(version="4.6.stable"), "--home", os.path.join(TMP, "h3"))
        self.assertEqual((code, "template_version_mismatch" in text), (1, True), text)
        code, text = self.tool("install", "--dir", self.folder(skip="macos.zip"), "--home", os.path.join(TMP, "h4"))
        self.assertEqual((code, "extract_failed:macos.zip" in text), (1, True), text)


class Guides(unittest.TestCase):
    """보호자용 PDF의 글(인쇄 앞 단계 — 브라우저 없이): 실제 안내 둘은 통과하고, 깨진 꼴은 글자가 깨진 채 나가지 않고 떨어진다."""

    def root(self, change=None):
        root = os.path.join(TMP, "guides")
        shutil.rmtree(root, ignore_errors=True)
        shutil.copytree(os.path.join(REPO, "docs", "release", "images"), os.path.join(root, "docs", "release", "images"))
        put(root, "core/domain/common/core_info.gd", open(os.path.join(REPO, "core/domain/common/core_info.gd"), encoding="utf-8").read())
        for lang in ("ko", "en"):
            with open(os.path.join(REPO, "docs", "release", "INSTALL_%s.md" % lang), encoding="utf-8") as h:
                text = h.read()
            put(root, "docs/release/INSTALL_%s.md" % lang, change(text) if change and lang == "ko" else text)
        return root

    def make(self, root):
        out = os.path.join(root, "out")
        code, text = py("make_guides.py", "--repo", root, "--out", out, "--html-only")
        return code, text, out

    def test_real_guides(self):
        root, want = self.root(), {}
        for lang in ("ko", "en"):
            with open(os.path.join(root, "docs", "release", "INSTALL_%s.md" % lang), encoding="utf-8") as h:
                want[lang] = h.read().count("![")
        self.assertGreater(min(want.values()), 2)
        code, text, out = self.make(root)
        self.assertEqual((code, "RESULT: PASS" in text, "files=2 pictures=%d " % sum(want.values()) in text), (0, True, True), text)
        for name in sorted(os.listdir(out)):
            with open(os.path.join(out, name), encoding="utf-8") as h:
                body = h.read().split("<body>")[1]
            for left in ("**", "](", "| ", "M-4", "W-", "만드는 사람에게", "For the makers", "그림 자리", "Picture goes here", "INSTALL_ko.md", "INSTALL_en.md", TMP, REPO):
                self.assertNotIn(left, body, name)
            self.assertEqual(body.count("<img "), want["ko" if "_ko" in name else "en"])
            self.assertIn("확인 못 함" if "_ko" in name else "not checked", body)

    def test_broken_guides(self):
        for change, want in ((lambda t: t.replace("## 만드는 사람에게", "## 메모"), "makers_part_missing"),
                             (lambda t: t.replace("BoKo-0.", "BoKo-9.", 1), "version_in_guide"),
                             (lambda t: t.replace("images/mac_1_open_dmg.png", "images/none.png"), "picture_missing"),
                             (lambda t: t.replace("images/mac_1_open_dmg.png", "../../core/domain/common/core_info.gd"), "picture_missing"),
                             (lambda t: t.replace("## 먼저 알아 두세요", "## 먼저 **알아 두세요"), "unknown_inline"),
                             (lambda t: t.replace("## 먼저 알아 두세요", "[누르기](어디로)\n\n## 먼저 알아 두세요"), "unknown_inline"),
                             (lambda t: t.replace("| 맥(macOS) |", "| 맥 | (macOS) |"), "bad_table"),
                             (lambda t: t.replace("## 먼저 알아 두세요", "    들여 쓴 글\n\n## 먼저 알아 두세요"), "unknown_indent")):
            code, text, _out = self.make(self.root(change))
            self.assertEqual((code, "RESULT: FAIL" in text, want in text), (1, True, True), want + text)

    def test_pdf_is_opened_and_its_pictures_counted(self):
        """브라우저 대역이 쓴 PDF로 본다 — 그림이 모자라거나, 오류로 끝났거나, 빈 바이트뿐이면 떨어진다(BUG-0141)."""
        root = self.root()
        fake = os.path.join(TMP, "fake_browser")
        for label, pictures, code, ok, want in (("whole", 5, 0, True, "RESULT: PASS"), ("a picture short", 4, 0, False, "pictures_in_pdf:ko:4/5"),
                                                ("only masks", -5, 0, False, "pictures_in_pdf:ko:0/5"), ("no pictures", 0, 0, False, "pictures_in_pdf:ko:0/5"),
                                                ("browser failed", 5, 1, False, "browser_exit:ko:1")):
            body = "".join("%d 0 obj\\n<</Type /XObject\\n/Subtype /Image\\n/Width 9%s>>\\nstream\\n" % (n, "") for n in range(1, abs(pictures) + 1))
            if pictures < 0:
                body += "".join("%d 0 obj\\n<</SMask %d 0 R>>\\n" % (n + 50, n) for n in range(1, 6))
            put(TMP, "fake_browser", "#!/bin/bash\nfor a in \"$@\"; do case \"$a\" in --print-to-pdf=*) { printf '%%PDF-1.4\\n" + body + "'; head -c 21000 /dev/zero; } > \"${a#*=}\" ;; esac; done\nexit " + str(code) + "\n")
            os.chmod(fake, 0o755)
            with self.subTest(label):
                got, text = py("make_guides.py", "--repo", root, "--out", os.path.join(root, "pdf"), "--browser", fake)
                self.assertEqual((got == 0, want in text), (ok, True), text)


class Flow(unittest.TestCase):
    """흐름 점검의 판정(judge_flow.py) — 멀쩡한 기록은 통과하고, 기록 하나가 빠지거나 비면 떨어진다(BUG-0141)."""
    CANARY = "bokocanary12"
    LOG = "[BoKo INFO] boot: done {\"x\":1}\n"

    def judge(self, change=None, files=None, drop=()):
        flow = os.path.join(TMP, "flow_case")
        shutil.rmtree(flow, ignore_errors=True)
        have = {"%s/%s" % (r, n): self.LOG for r in ("plan", "resume", "move") for n in ("stdout.log", "boko.log")}
        have["move/first_open.stdout.log"] = self.LOG
        have.update(files or {})
        for rel, text in have.items():
            if rel not in drop:
                put(flow, rel, text)
        ok = "AUTO_P4_01_VERDICT RESULT: PASS crash=0"
        facts = {"exits": {"plan": 0, "resume": 0, "move": 0}, "verdicts": {"plan": ok, "resume": ok, "move": ok}, "first": "started", "second": "held", "stages": 44, "need": 44,
                 "sockets": 0, "samples": 700, "hash_before": "a" * 64, "hash_after": "a" * 64, "spctl": "BoKo.app: rejected", "signature": 0,
                 "canary": self.CANARY, "names": [self.CANARY, "somebody", "a-mac", "Somebody's Mac"]}
        for key, value in (change or {}).items():
            if isinstance(value, dict):
                facts[key].update(value)
            else:
                facts[key] = value
        path = put(TMP, "flow_facts.json", json.dumps(facts))
        return py("judge_flow.py", "--flow", flow, "--facts", path)

    def test_whole_record_passes(self):
        code, text = self.judge()
        self.assertEqual((code, "FLOW_JUDGE p1=PASS p2=PASS errors=0 known=0 leaks=0 logs=3 reasons=-" in text), (0, True), text)
        code, text = self.judge(files={"plan/stdout.log": self.LOG + "  <home>/Library\n"})   # 지운 자리 표시는 샌 것이 아니다
        self.assertEqual(code, 0, text)

    SHARED = ("hook_host/hook_session", "hook_host/cutscene_facade_impl", "module_hooks/facades/cutscene_facade", "module_hooks/hooks/cutscene_hook",
              "module_hooks/hooks/module_script_hook", "module_hooks/views/cutscene_context")

    def exit_lines(self, scripts=("adventure_island/scripts/opening_cutscene", "robo_factory/scripts/complete_cutscene"), objects=None, resources=None, extra=(), shared=SHARED):
        """--verbose로 끝난 실행의 종료 줄(BUG-0142 꼴) — 공용 스크립트 여섯 + 모듈 컷신마다 하나"""
        named = ["res://presentation/%s.gd" % n for n in shared] + ["res://modules/%s.gd" % n for n in scripts] + list(extra)
        return (self.LOG + "".join("Resource still in use: %s (GDScript)\n" % n for n in named)
                + "WARNING: %d ObjectDB instances were leaked at exit (run with `--verbose` for details).\n" % (5 * len(scripts) + 7 if objects is None else objects)
                + "ERROR: %d resources still in use at exit.\n" % (len(named) if resources is None else resources))

    def test_known_exit_leak_is_named_not_hidden(self):
        """알려진 결함(BUG-0142)의 종료 줄은 오류와 따로 세고, 남은 것이 하나라도 다르면 오류다"""
        for scripts in (("adventure_island/scripts/opening_cutscene",), ("a/scripts/x_cutscene", "b/scripts/y_cutscene", "c/scripts/ending_cutscene")):
            code, text = self.judge(files={"plan/stdout.log": self.exit_lines(scripts)})
            self.assertEqual((code, "p1=PASS p2=PASS errors=0 known=2 " in text), (0, True), text)
        for label, log in (("one more object", self.exit_lines(objects=18)), ("one more resource", self.exit_lines(resources=9)),
                           ("another script", self.exit_lines(extra=("res://presentation/app/app.gd",))), ("a shared script is missing", self.exit_lines(shared=self.SHARED[1:])),
                           ("no cutscene script", self.exit_lines(scripts=())), ("the same script twice", self.exit_lines(scripts=("a/scripts/x_cutscene",) * 2)),
                           ("the lines twice", self.exit_lines() + self.exit_lines()),
                           ("not named", self.LOG + "WARNING: 12 ObjectDB instances were leaked at exit (run with `--verbose` for details).\nERROR: 7 resources still in use at exit.\n"),
                           ("objects only", self.LOG + "WARNING: 3 ObjectDB instances were leaked at exit (run with `--verbose` for details).\n"),
                           ("another error beside it", self.exit_lines() + "ERROR: something else\n")):
            with self.subTest(label):
                code, text = self.judge(files={"plan/stdout.log": log})
                self.assertEqual((code, "error_lines:plan/stdout.log:" in text, "p1=FAIL" in text), (1, True, True), text)

    def test_missing_or_bad_evidence_fails(self):
        exit_leak = self.LOG + "ERROR: 15 resources still in use at exit (run with --verbose for details).\n"
        for label, want, part, kw in (
                ("error line at exit", "error_lines:plan/stdout.log:1", "p1", dict(files={"plan/stdout.log": exit_leak})),
                ("error line in the first opening", "error_lines:move/first_open.stdout.log:1", "p1", dict(files={"move/first_open.stdout.log": exit_leak})),
                ("error in a rotated log", "error_lines:plan/boko.1.log:1", "p1", dict(files={"plan/boko.1.log": "[BoKo ERROR] x\n"})),
                ("planted name in the log", "name_or_path_in_log:resume/boko.log:1", "p1", dict(files={"resume/boko.log": self.LOG + "save at x/BOKOCANARY12/home\n"})),
                ("a disk path in the log", "name_or_path_in_log:plan/boko.log:1", "p1", dict(files={"plan/boko.log": self.LOG + "at /Volumes/disk/x\n"})),
                ("computer name in the log", "name_or_path_in_log:move/boko.log:1", "p1", dict(files={"move/boko.log": self.LOG + "host Somebody's Mac\n"})),
                ("no planted name", "canary_missing", "p1", dict(change={"names": ["somebody"]})),
                ("game log gone", "game_log_missing:plan", "p1", dict(drop=("plan/boko.log",))),
                ("game log empty", "log_missing_or_empty:resume/boko.log", "p1", dict(files={"resume/boko.log": "\n"})),
                ("stdout gone", "log_missing_or_empty:move/stdout.log", "p1", dict(drop=("move/stdout.log",))),
                ("both hashes empty", "game_copy_hash", "p1", dict(change={"hash_before": "", "hash_after": ""})),
                ("hash changed", "game_copy_hash", "p1", dict(change={"hash_after": "b" * 64})),
                ("broken signature is also rejected", "signature_broken", "p1", dict(change={"signature": 1})),
                ("gatekeeper let it in", "gatekeeper_did_not_reject", "p1", dict(change={"spctl": "accepted"})),
                ("second instance ran", "second_instance:started", "p1", dict(change={"second": "started"})),
                ("verdict line empty", "verdict:plan", "p2", dict(change={"verdicts": {"plan": ""}})),
                ("verdict incomplete", "verdict:move", "p2", dict(change={"verdicts": {"move": "RESULT: INCOMPLETE"}})),
                ("run failed", "exit:plan:1", "p2", dict(change={"exits": {"plan": 1}})),
                ("run stuck at closing", "exit:resume:9", "p2", dict(change={"exits": {"resume": 9}})),
                ("no exit code", "exit:move:None", "p2", dict(change={"exits": {"move": None}})),
                ("43 stages", "stages:43/44", "p2", dict(change={"stages": 43})),
                ("stage count unread", "stages:None/44", "p2", dict(change={"stages": None})),
                ("nothing needed", "stages:44/0", "p2", dict(change={"need": 0})),
                ("sockets never sampled", "socket_samples:0", "p2", dict(change={"samples": 0})),
                ("a socket was open", "sockets:1", "p2", dict(change={"sockets": 1})),
                ("save folder run did not open", "first_open:", "p2", dict(change={"first": ""}))):
            with self.subTest(label):
                code, text = self.judge(**kw)
                self.assertEqual((code, want in text, part + "=FAIL" in text), (1, True, True), text)
        code, text = py("judge_flow.py", "--flow", TMP, "--facts", os.path.join(TMP, "no_facts.json"))
        self.assertEqual((code, "p1=FAIL p2=FAIL" in text), (1, True), text)


def main(argv):
    global TMP
    if len(argv) < 2 or not os.path.isdir(argv[1]):
        print("usage: release_checks.py <empty temp folder> [group ...]", file=sys.stderr)
        return 2
    sys.dont_write_bytecode = True
    TMP = os.path.abspath(argv[1])
    loader = unittest.defaultTestLoader
    me = sys.modules[__name__]
    suite = loader.loadTestsFromNames(argv[2:], me) if argv[2:] else loader.loadTestsFromModule(me)
    res = unittest.TextTestRunner(stream=sys.stdout, verbosity=2).run(suite)
    bad = len(res.failures) + len(res.errors)
    ok = res.wasSuccessful() and res.testsRun > 0
    print("RELEASE_CHECKS RESULT: %s ran=%d failed=%d skipped=%d" % ("PASS" if ok else "FAIL", res.testsRun, bad, len(res.skipped)))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
