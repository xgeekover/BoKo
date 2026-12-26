#!/usr/bin/env python3
"""새 버전 목록 만들기(ADR-0033) — 포장이 끝난 폴더의 꾸러미 세 개를 적고 비밀 열쇠로 서명한다.

  python3 -I tools/release/sign_update.py --release build/release/<버전> [--key ~/.boko/update_signing_key.pem] [--notes docs/release/<버전>/update_notes.json]
  python3 -I tools/release/sign_update.py --check build/release/<버전>          서명 · 해시를 게임에 든 공개 열쇠로 다시 확인

만드는 것: <폴더>/BoKo-<버전>-update.json = {"payload": "<JSON 글>", "signature": "<base64 RSA-SHA256>"} — GitHub 공개에 함께 올린다. 이 파일이 없는 공개는 게임이 알리지 않는다.
비밀 열쇠는 저장소 · 기록 · 화면에 내지 않는다. 잃으면 이미 나간 게임은 스스로 업데이트하지 못한다(손으로 한 번 옮겨야 한다).
"""
import argparse
import base64
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FEED = os.path.join(REPO, "core/data/update/update_feed.json")
SUFFIX = {"windows": "windows-x86_64.zip", "macos": "macos-universal.dmg", "linux": "linux-x86_64.tar.gz"}
MAX_NOTES, NOTE_MAX = 3, {"ko": 26, "en": 50}      # 큰 글자에서도 한 줄(「새 버전」 화면은 넘는 글을 …으로 자른다)


class Stop(Exception):
    pass


def sha256_of(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def openssl(args, data=None):
    p = subprocess.run(["openssl"] + args, input=data, capture_output=True, timeout=60)
    if p.returncode != 0:
        raise Stop("openssl_" + args[0])           # 오류 글에는 자리가 들어 있다 — 옮기지 않는다
    return p.stdout


def read_notes(path):
    if not path:
        return {}
    with open(path, encoding="utf-8") as h:
        notes = json.load(h)
    if set(notes) != {"ko", "en"}:
        raise Stop("notes_need_ko_and_en")
    for lang, lines in notes.items():
        if not 1 <= len(lines) <= MAX_NOTES or any(not isinstance(s, str) or not s.strip() or len(s) > NOTE_MAX[lang] for s in lines):
            raise Stop("notes_%s: 1~%d lines, %d letters each" % (lang, MAX_NOTES, NOTE_MAX[lang]))
    return notes


def version_of(folder):
    found = [m.group(1) for m in (re.fullmatch(r"BoKo-(\d+\.\d+\.\d+)-windows-x86_64\.zip", n) for n in os.listdir(folder)) if m]
    if len(found) != 1:
        raise Stop("one_windows_package_expected:%d" % len(found))
    return found[0]


def packages_of(folder, version):
    out = {}
    for name, suffix in SUFFIX.items():
        path = os.path.join(folder, "BoKo-%s-%s" % (version, suffix))
        if os.path.isfile(path):
            out[name] = {"name": os.path.basename(path), "size": os.path.getsize(path), "sha256": sha256_of(path)}
    if "windows" not in out:
        raise Stop("windows_package_missing")
    return out


def sign(folder, key, notes, feed=FEED):
    version = version_of(folder)
    payload = json.dumps({"format": "boko.update", "schema_version": 1, "version": version, "packages": packages_of(folder, version),
                          "notes": read_notes(notes)}, ensure_ascii=False, sort_keys=True)
    signature = openssl(["dgst", "-sha256", "-sign", key], payload.encode("utf-8"))
    out = os.path.join(folder, "BoKo-%s-update.json" % version)
    with open(out, "w", encoding="utf-8") as h:
        json.dump({"payload": payload, "signature": base64.b64encode(signature).decode("ascii")}, h, ensure_ascii=False, indent=1)
        h.write("\n")
    return check(folder, feed)


def check(folder, feed=FEED):
    """→ 버전. 게임이 보는 것과 같은 순서: 서명(게임에 든 공개 열쇠) → 버전 → 꾸러미의 크기와 해시."""
    version = version_of(folder)
    with open(os.path.join(folder, "BoKo-%s-update.json" % version), encoding="utf-8") as h:
        envelope = json.load(h)
    with open(feed, encoding="utf-8") as h:
        public = json.load(h)["public_key"]
    with tempfile.TemporaryDirectory() as tmp:
        pub, sig = os.path.join(tmp, "k.pub"), os.path.join(tmp, "s.bin")
        with open(pub, "w") as h:
            h.write(public)
        with open(sig, "wb") as h:
            h.write(base64.b64decode(envelope["signature"]))
        openssl(["dgst", "-sha256", "-verify", pub, "-signature", sig], envelope["payload"].encode("utf-8"))
    payload = json.loads(envelope["payload"])
    if payload.get("version") != version:
        raise Stop("version_differs")
    if payload.get("packages") != packages_of(folder, version):
        raise Stop("packages_differ")
    return version


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--release")
    ap.add_argument("--check")
    ap.add_argument("--key", default=os.path.expanduser("~/.boko/update_signing_key.pem"))
    ap.add_argument("--notes", default="")
    ap.add_argument("--feed", default=FEED)
    a = ap.parse_args()
    if bool(a.release) == bool(a.check):
        ap.error("--release or --check")
    try:
        if a.release:
            if not os.path.isfile(a.key):
                raise Stop("signing_key_not_found")
            version = sign(a.release, a.key, a.notes, a.feed)
        else:
            version = check(a.check, a.feed)
    except (Stop, OSError, ValueError, KeyError) as e:
        print("SIGN_UPDATE RESULT: FAIL reason=%s" % (e if isinstance(e, Stop) else type(e).__name__))
        return 1
    print("SIGN_UPDATE RESULT: PASS version=%s signature=ok packages=%s" % (version, "verified"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
