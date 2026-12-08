#!/usr/bin/env python3
"""모듈 폴더 복사 뒤 uid 끊기(MODULE_SYSTEM §10.1 1-b · §0 E-15 · MT-194 — P4-M, Queen CR-M4).

복사로 시작한 모듈(또는 Core에서 복사해 온 자산 폴더)에서 Godot uid 흔적을 지운다 — 남겨 두면 복사본 씬의 uid가 원본 파일을 가리키고
(uid가 path보다 우선 — E-14), 가져오기 뒤에는 겹친 uid를 스캔 순서상 뒤 경로가 가져가 한쪽 모듈이 다른 쪽 파일을 가리킨다(E-15·V1-E3).
지우는 것: `*.uid` 파일 · `*.import`의 `uid=` 줄 · `.tscn`/`.tres`의 `uid="…"`(머리 `[gd_scene …]`·`[gd_resource …]`와 `[ext_resource …]` 모두).
P4-M 실측(MT-194): 이미 한 번 가져온 사본이면 끊은 뒤 **첫** `--import`는 편집기 파일 캐시의 옛 uid로 가져온 자산(텍스처 등)의 겹침 경고를
한 번 더 내고 다시 가져와 새 uid를 붙인다 — 그다음 `--import`부터 경고 0.
`--rename-from <원본 id>`: 그 파일들 안의 `res://modules/<원본 id>/` → `res://modules/<이 폴더 이름>/`.
원본 폴더는 건드리지 않는다(인수로 준 폴더 아래만). 다시 `--import`하면 복사본은 path로 참조하고 새 uid는 가져오기가 정한다.
출력 마지막 줄: `STRIP_MODULE_UIDS RESULT: OK dir=<이름> uid_files=<n> import_uid_lines=<n> scene_uids=<n> renamed_paths=<n>` (종료 0),
사용법 오류 = 종료 2.
사용: python3 -I tools/development/strip_module_uids.py modules/sky_garden --rename-from sky_garden_min
"""
import os
import re
import sys

HEADER_RE = re.compile(r'^(\[(?:gd_scene|gd_resource|ext_resource)\b[^\n]*?)\s+uid="uid://[^"]*"', re.MULTILINE)
IMPORT_UID_RE = re.compile(r'^uid="?uid://[^\n]*\n', re.MULTILINE)
TEXT_SCENE_EXTS = (".tscn", ".tres")


def strip(module_dir, rename_from=None):
    module_dir = os.path.abspath(module_dir)
    name = os.path.basename(module_dir.rstrip(os.sep))
    counts = {"uid_files": 0, "import_uid_lines": 0, "scene_uids": 0, "renamed_paths": 0}
    old_prefix = "res://modules/%s/" % rename_from if rename_from else None
    new_prefix = "res://modules/%s/" % name
    for root, dirs, files in os.walk(module_dir):
        dirs[:] = [d for d in dirs if not d.startswith(".")]
        for f in sorted(files):
            path = os.path.join(root, f)
            if f.endswith(".uid"):
                os.remove(path)
                counts["uid_files"] += 1
                continue
            if not (f.endswith(".import") or f.endswith(TEXT_SCENE_EXTS)):
                continue
            with open(path, encoding="utf-8", newline="") as fh:
                text = fh.read()
            new = text
            if f.endswith(".import"):
                new, n = IMPORT_UID_RE.subn("", new)
                counts["import_uid_lines"] += n
            else:
                total = 0
                while True:
                    new, n = HEADER_RE.subn(r"\1", new)
                    total += n
                    if n == 0:
                        break
                counts["scene_uids"] += total
            if old_prefix and old_prefix != new_prefix:
                counts["renamed_paths"] += new.count(old_prefix)
                new = new.replace(old_prefix, new_prefix)
            if new != text:
                with open(path, "w", encoding="utf-8", newline="") as fh:
                    fh.write(new)
    return name, counts


def main(argv):
    args = argv[1:]
    rename_from = None
    if "--rename-from" in args:
        i = args.index("--rename-from")
        if i + 1 >= len(args):
            print("usage: strip_module_uids.py <module_dir> [--rename-from <old_id>]", file=sys.stderr)
            return 2
        rename_from = args[i + 1]
        del args[i:i + 2]
    if len(args) != 1 or not os.path.isdir(args[0]):
        print("usage: strip_module_uids.py <module_dir> [--rename-from <old_id>]", file=sys.stderr)
        return 2
    name, c = strip(args[0], rename_from)
    print("STRIP_MODULE_UIDS RESULT: OK dir=%s uid_files=%d import_uid_lines=%d scene_uids=%d renamed_paths=%d"
          % (name, c["uid_files"], c["import_uid_lines"], c["scene_uids"], c["renamed_paths"]))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
