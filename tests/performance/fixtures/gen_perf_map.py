#!/usr/bin/env python3
"""월드맵 견본 모듈 4개(BENCH-03 "섬 8개 = 실제 4 + 견본 4" — PERFORMANCE_PLAN §7.1, P5-M) 생성기.
원본 = 리허설 모듈 sky_garden(docs/module-system/examples/sky_garden — MODULE_SYSTEM 예제). 원본의 manifest·world·stages·locales·hub 씬·썸네일을
그대로 옮기고 **이름만** 바꾼다(`sky_garden` → `perf_map_<a|b|c|d>`) + 지도 순서(map.order 6~9 — 실제 4개 1~4 · 리허설 5 뒤) · 섬 색(palette
tile_top·tile_side — 지도에서 섬을 가려 보이게) · 표시 이름(견본 섬 A~D / Sample Isle A~D). 잠금 조건(adventure_island 완료)·스테이지·NPC는 원본 그대로.
가져오기 파일(.import)은 만들지 않는다 — Godot 가져오기(`--headless --import`)가 폴더마다 새 uid로 만든다(복사하면 uid가 겹친다).
결정적(난수 없음). 사용: python3 -I gen_perf_map.py <원본 sky_garden 폴더> <출력 뿌리 폴더(아래에 perf_map_a~d)>"""
import json
import os
import shutil
import sys

SRC_ID = "sky_garden"
SAMPLES = (  # (글자, map.order, tile_top, tile_side, 한국어 이름, 영어 이름)
    ("a", 6, "#f2c94c", "#b07d3a", "견본 섬 A", "Sample Isle A"),
    ("b", 7, "#7fd1e8", "#4a7f99", "견본 섬 B", "Sample Isle B"),
    ("c", 8, "#e58fb5", "#a35a7d", "견본 섬 C", "Sample Isle C"),
    ("d", 9, "#b39ddb", "#6f5a99", "견본 섬 D", "Sample Isle D"),
)


def dump(path, data):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")


def make(src, out_root, letter, order, top, side, name_ko, name_en):
    mid = "perf_map_" + letter
    dst = os.path.join(out_root, mid)
    if os.path.isdir(dst):
        for dp, _dn, fn in os.walk(dst):
            for f in fn:
                if not f.endswith(".import"):     # 가져오기 파일(uid)은 그대로 둔다 — 다시 만들어도 uid가 바뀌지 않게
                    os.remove(os.path.join(dp, f))
    for dp, _dn, fn in os.walk(src):
        rel = os.path.relpath(dp, src)
        os.makedirs(os.path.join(dst, rel), exist_ok=True)
        for f in sorted(fn):
            if f.endswith(".import"):
                continue
            s = os.path.join(dp, f)
            d = os.path.join(dst, rel, f)
            if f.endswith(".json") or f.endswith(".tscn"):
                with open(s, encoding="utf-8") as h:
                    text = h.read().replace(SRC_ID, mid)
                with open(d, "w", encoding="utf-8") as h:
                    h.write(text)
            else:
                shutil.copyfile(s, d)
    man_p = os.path.join(dst, "manifest.json")
    with open(man_p, encoding="utf-8") as f:
        man = json.load(f)
    man["x_note"] = ("BENCH-03 월드맵 견본(PERFORMANCE_PLAN §7.1 — 섬 8개 = 4 + 견본 4) — 벤치 빌드 전용(P5-M). 원본 = 리허설 모듈 sky_garden, "
                     "생성기 = tests/performance/fixtures/gen_perf_map.py")
    dump(man_p, man)
    world_p = os.path.join(dst, "world.json")
    with open(world_p, encoding="utf-8") as f:
        w = json.load(f)
    w["map"]["order"] = order
    w["theme"]["palette"]["tile_top"] = top
    w["theme"]["palette"]["tile_side"] = side
    dump(world_p, w)
    for loc, name in (("ko", name_ko), ("en", name_en)):
        p = os.path.join(dst, "locales", loc + ".json")
        with open(p, encoding="utf-8") as f:
            d = json.load(f)
        d["messages"][mid + ".world.name"] = name
        dump(p, d)
    return mid


def main():
    if len(sys.argv) != 3:
        print("usage: gen_perf_map.py <sky_garden dir> <out root>", file=sys.stderr)
        return 2
    src, out_root = sys.argv[1], sys.argv[2]
    os.makedirs(out_root, exist_ok=True)
    for s in SAMPLES:
        print(make(src, out_root, *s))
    return 0


if __name__ == "__main__":
    sys.exit(main())
