#!/usr/bin/env python3
"""윈도우에서 게임이 스스로 바뀌는지 끝까지 해 본다(ADR-0033) — 진짜 배포용 실행 파일 두 개로. 윈도우 전용(GitHub의 윈도우 컴퓨터 · `.github/workflows/update-windows.yml`).

  python -I tools/release/update_windows_test.py --godot <Godot 실행 파일> --work <빈 폴더>

하는 일: 이 저장소를 배포용(릴리스 템플릿)으로 두 번 내보낸다 — 지금 버전과, 버전 번호만 하나 올린 것. 묻는 곳(update_feed.json)만 이 컴퓨터의 작은 서버와 시험용 열쇠로
바꾼다. 옛 게임을 한글 · 빈칸이 든 폴더에 두고 켜서 ① 새 버전 확인 → 받기 → 서명 · 해시 확인 → 풀기 → 저장하고 꺼짐 → 파일 바꾸기 → 새 게임이 켜짐 → 뒤치우기까지 본다.
② 바꾸는 도중 파일 하나가 막히면 모두 되돌리고 옛 게임이 켜지는지 ③ 꾸러미가 바뀌었으면 ④ 목록의 서명이 틀리면 옛 게임이 그대로인지 본다. 창은 없다(--headless) — 그림은 이 시험이 보지 않는다.
마지막 줄: `UPDATE_WINDOWS RESULT: PASS|FAIL …`. 작업 폴더(복사본)의 파일만 고친다 — 저장소를 직접 고치므로 **CI의 새 복사본에서만** 돌린다(--yes-this-is-a-throwaway-copy).
"""
import argparse
import functools
import hashlib
import http.server
import json
import os
import re
import shutil
import subprocess
import sys
import threading
import time
import zipfile

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(REPO, "tools", "release"))
import sign_update  # noqa: E402

INFO, PROJECT, FEED = "core/domain/common/core_info.gd", "project.godot", "core/data/update/update_feed.json"
problems = []


def say(text):
    print(text, flush=True)


def need(ok, what):
    say(("  ok   " if ok else "  FAIL ") + what)
    if not ok:
        problems.append(what)


def read(rel):
    with open(os.path.join(REPO, rel), encoding="utf-8", newline="") as h:
        return h.read()


def write(rel, text):
    with open(os.path.join(REPO, rel), "w", encoding="utf-8", newline="") as h:
        h.write(text)


def sha(path):
    with open(path, "rb") as h:
        return hashlib.sha256(h.read()).hexdigest()


def run(args, limit, env=None):
    p = subprocess.run(args, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=limit, env=env)
    return p.returncode, p.stdout.decode("utf-8", "replace")


def set_version(old, new):
    for rel, a in ((INFO, 'const CORE_VERSION := "%s"'), (PROJECT, 'config/version="%s"')):
        text = read(rel)
        if text.count(a % old) != 1:
            raise SystemExit("version line not found in " + rel)
        write(rel, text.replace(a % old, a % new))


def export(godot, folder):
    os.makedirs(folder)
    code, text = run([godot, "--headless", "--path", REPO, "--export-release", "windows", os.path.join(folder, "BoKo.exe")], 1200)
    if code != 0 or sorted(os.listdir(folder)) != ["BoKo.exe", "BoKo.pck"]:
        say(text[-4000:])
        raise SystemExit("export failed exit=%d files=%s" % (code, os.listdir(folder)))


class Quiet(http.server.SimpleHTTPRequestHandler):
    seen = []

    def log_message(self, *args):
        pass

    def do_GET(self):
        Quiet.seen.append((self.path, self.headers.get("User-Agent")))
        super().do_GET()


def left_processes():
    _code, text = run(["tasklist", "/FI", "IMAGENAME eq BoKo.exe", "/FO", "CSV", "/NH"], 60)
    return text.count("BoKo.exe")


def play(name, work, old_dir, version, limit=300, hold=""):
    """옛 게임을 새 폴더에 두고 켠다. 결과 파일이 생기고 BoKo가 모두 꺼질 때까지 기다린다 → (결과, 게임 폴더, 저장 폴더)"""
    base = os.path.join(work, name)
    game, data = os.path.join(base, "보코 게임 폴더 (시험)", "BoKo"), os.path.join(base, "아이 이름", "Roaming")
    shutil.copytree(old_dir, game)
    os.makedirs(data)
    for f, text in (("내 메모.txt", "아이의 파일"), ("README_ko.txt", "옛 읽을거리")):
        with open(os.path.join(game, f), "w", encoding="utf-8") as h:
            h.write(text)
    held = open(os.path.join(game, hold), "rb") if hold else None      # 열어 둔 파일은 윈도우에서 이름을 바꿀 수 없다
    out = os.path.join(base, "result.json")
    probe = os.path.join(REPO, "tools", "release", "update_probe.gd").replace("\\", "/")
    with open(os.path.join(game, "override.cfg"), "w", encoding="utf-8") as h:
        h.write('[autoload]\n\nBoKoUpdateProbe="*%s"\n\n[boko_update]\n\nout="%s"\nold="%s"\n' % (probe, out.replace("\\", "/"), version))
    env = dict(os.environ, APPDATA=data)
    with open(os.path.join(base, "old.log"), "wb") as log:
        subprocess.Popen([os.path.join(game, "BoKo.exe"), "--headless"], stdin=subprocess.DEVNULL, stdout=log, stderr=subprocess.STDOUT, env=env, cwd=base)
        t0 = time.time()
        while time.time() - t0 < limit and not (os.path.isfile(out) and left_processes() == 0):
            time.sleep(1)
    if held:
        held.close()
    say("[%s] %.0f s" % (name, time.time() - t0))
    result = {}
    if os.path.isfile(out):
        with open(out, encoding="utf-8") as h:
            result = json.load(h)
    say("  result " + json.dumps(result, ensure_ascii=False))
    log_dir = os.path.join(data, "BoKo", "logs")
    for f in sorted(os.listdir(log_dir)) if os.path.isdir(log_dir) else []:
        with open(os.path.join(log_dir, f), encoding="utf-8", errors="replace") as h:
            for line in h.read().splitlines():
                if re.search(r"update|version|ERROR|lock", line, re.I):
                    say("  log %s: %s" % (f, line[:260]))
    if left_processes():
        run(["taskkill", "/F", "/IM", "BoKo.exe"], 60)
        need(False, name + ": every BoKo closed by itself")
    return result, game, os.path.join(data, "BoKo")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--godot", required=True)
    ap.add_argument("--work", required=True)
    ap.add_argument("--yes-this-is-a-throwaway-copy", action="store_true", dest="sure")
    a = ap.parse_args()
    if os.name != "nt" or not a.sure:
        print("UPDATE_WINDOWS RESULT: NOT_RUN windows and a throwaway copy only")
        return 2
    work = os.path.abspath(a.work)
    os.makedirs(work, exist_ok=False)
    old = re.search(r'const CORE_VERSION := "([\d.]+)"', read(INFO)).group(1)
    major, minor, patch = old.split(".")
    new = "%s.%s.%d" % (major, minor, int(patch) + 1)
    key = os.path.join(work, "test_key.pem")
    sign_update.openssl(["genrsa", "-out", key, "2048"])
    web = os.path.join(work, "web")
    files = os.path.join(web, "download", "core-v" + new)
    os.makedirs(files)
    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Quiet, directory=web))
    threading.Thread(target=server.serve_forever, daemon=True).start()
    base = "http://127.0.0.1:%d/" % server.server_address[1]
    feed = json.loads(read(FEED))
    feed.update(releases_url=base + "releases.json", download_base=base + "download/",
                public_key=sign_update.openssl(["rsa", "-in", key, "-pubout"]).decode("ascii").replace("\r", ""))
    write(FEED, json.dumps(feed, ensure_ascii=False, indent=2))
    say("import")
    code, text = run([a.godot, "--headless", "--path", REPO, "--import"], 1800)
    if code != 0:
        say(text[-4000:])
        raise SystemExit("import exit=%d" % code)
    say("export %s and %s" % (old, new))
    export(a.godot, os.path.join(work, "old"))
    set_version(old, new)
    export(a.godot, os.path.join(work, "new"))
    package = os.path.join(files, "BoKo-%s-windows-x86_64.zip" % new)
    with zipfile.ZipFile(package, "w", zipfile.ZIP_DEFLATED) as z:
        for f in ("BoKo.exe", "BoKo.pck"):
            z.write(os.path.join(work, "new", f), "BoKo/" + f)
        z.writestr("BoKo/README_ko.txt", "새 읽을거리")
        z.writestr("BoKo/licenses/a.txt", "license")
    payload_ok = make_list(files, key, new)
    with open(os.path.join(web, "releases.json"), "w", encoding="utf-8") as h:
        json.dump([{"tag_name": "core-v" + new, "draft": False, "prerelease": True, "assets": [{"name": "BoKo-%s-update.json" % new}]}], h)
    new_sha = {f: sha(os.path.join(work, "new", f)) for f in ("BoKo.exe", "BoKo.pck")}
    old_sha = {f: sha(os.path.join(work, "old", f)) for f in ("BoKo.exe", "BoKo.pck")}

    r, game, data = play("good", work, os.path.join(work, "old"), old)
    need(r.get("what") == "new" and r.get("version") == new, "the new version opened by itself")
    need("--updated" in r.get("args", []), "it was told that the update worked")
    need(r.get("coins", 0) >= 4321 and abs(r.get("music", 0) - 0.35) < 0.001, "progress and settings are still there")
    need({f: sha(os.path.join(game, f)) for f in new_sha} == new_sha, "the game folder holds the new files, byte for byte")
    need(os.path.isfile(os.path.join(game, "licenses", "a.txt")), "files in sub-folders arrived")
    need(open(os.path.join(game, "내 메모.txt"), encoding="utf-8").read() == "아이의 파일", "other files in the folder were left alone")
    rest = [f for f in os.listdir(game) if f.endswith((".old", ".new", ".tmp"))]
    need(not rest, "nothing temporary is left in the game folder %s" % rest)
    update_dir = os.path.join(data, "update")
    need(not os.path.isdir(update_dir) or not os.listdir(update_dir), "nothing is left in the download folder %s" % (os.listdir(update_dir) if os.path.isdir(update_dir) else ""))
    need({ua for _p, ua in Quiet.seen} == {"BoKo"}, "the only name sent was BoKo")

    r, game, data = play("blocked_file", work, os.path.join(work, "old"), old, hold="README_ko.txt")
    need(r.get("what") == "came_back" and r.get("version") == old and "--update-failed" in r.get("args", []), "a file in use: everything is put back and the old game opens again")
    need({f: sha(os.path.join(game, f)) for f in old_sha} == old_sha, "the old files are back, byte for byte")
    need(r.get("coins", 0) >= 4321, "progress is still there")
    rest = [f for f in os.listdir(game) if f.endswith((".old", ".new", ".tmp"))]
    need(not rest and not os.path.isfile(os.path.join(game, "licenses", "a.txt.new")), "nothing temporary is left after going back %s" % rest)

    with open(package, "r+b") as h:                 # 한 바이트만 바꾼다 — 크기는 그대로
        h.seek(1000)
        b = h.read(1)
        h.seek(1000)
        h.write(bytes([b[0] ^ 1]))
    r, game, _data = play("changed_package", work, os.path.join(work, "old"), old)
    need(r.get("what") == "error:bad_file" and r.get("version") == old, "a changed package is refused and the old game goes on")
    need({f: sha(os.path.join(game, f)) for f in old_sha} == old_sha, "the old files are untouched")

    at = payload_ok.index('"signature": "') + 14 + 40          # 꼴은 맞고 값만 다른 서명
    text = payload_ok[:at] + ("A" if payload_ok[at] != "A" else "B") + payload_ok[at + 1:]
    with open(os.path.join(files, "BoKo-%s-update.json" % new), "w", encoding="utf-8") as h:
        h.write(text)
    r, game, _data = play("wrong_signature", work, os.path.join(work, "old"), old)
    need(r.get("what") == "none:check_failed" and r.get("version") == old, "a list with a wrong signature is never offered")
    server.shutdown()
    print("UPDATE_WINDOWS RESULT: %s old=%s new=%s problems=%d" % ("FAIL" if problems else "PASS", old, new, len(problems)))
    return 1 if problems else 0


def make_list(folder, key, version):
    """sign_update.sign과 같은 꼴 · 같은 서명 — 확인만 시험용 공개 열쇠로(이미 바꿔 둔 update_feed.json)."""
    sign_update.sign(folder, key, "")
    with open(os.path.join(folder, "BoKo-%s-update.json" % version), encoding="utf-8") as h:
        return h.read()


if __name__ == "__main__":
    sys.exit(main())
