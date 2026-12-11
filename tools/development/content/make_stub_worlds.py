#!/usr/bin/env python3
"""가짜 W2~W4 모듈(P5-T 시험 준비 리허설 — 브리프 §2.1 "가짜 W2~W4를 임시 루트로 넣어 리허설"). 게이트 판정 도구가 아니다.

실제 콘텐츠가 들어오기 **전에** 시험이 실제 W2~W4를 만나면 어디가 깨지는지 미리 보려고, 실제 월드와 **같은 module_id · 해금 사슬 ·
스테이지 수 · map.order**(GAME_DESIGN §7.1 · OD-18 — robo_factory 10 · mystery_forest 10 · space_adventure 12)인 최소 모듈을 만든다.
내용은 빈 껍데기(스테이지마다 4×3 한 줄 복도 `>..G` · 기준 해답 `앞으로(3)` · 힌트 1 · 미션 1 · NPC 1 · 학습 목표 1 · 허브 마커만 ·
단색 썸네일 512×288)다 — 모듈 검증 FULL(기준 해답 실행 포함)·로케일 완전성·글자 수 상한을 통과하게 만든다.
**저장소에 커밋하지 않는다**(콘텐츠는 C2·C3·C4 몫 — 이 도구는 임시 작업 트리의 modules/에만 쓴다).

실행: python3 -I tools/development/content/make_stub_worlds.py --out <modules 폴더> [--only robo_factory,mystery_forest]
끝 줄: `STUB_WORLDS RESULT: PASS modules=<n> stages=<m>` → 종료 0(이미 있는 폴더는 덮지 않고 FAIL — 실제 모듈을 지우지 않는다).
"""
import json
import os
import struct
import sys
import zlib

# (module_id, map.order, 해금 조건 stage_id, 스테이지 수, 학습 분류, 레벨, 팔레트, 팔레트 색, NPC 리그)
WORLDS = [
    ("robo_factory", 2, "adventure_island.s10", 10, "loops", 2, ["move_forward", "turn_left", "turn_right", "repeat_times"],
     {"sky_top": "#7FB8E6", "sky_bottom": "#FBE3C4", "tile_top": "#9FB2C4", "tile_side": "#5B6C80", "accent": "#FF8C42", "fog": "#F3E6D8"},
     "core.rig.npc_box", "metal"),
    ("mystery_forest", 3, "robo_factory.s09", 10, "conditionals", 3, ["move_forward", "turn_left", "turn_right", "if", "sense_goal"],
     {"sky_top": "#6FB58F", "sky_bottom": "#E6F2D8", "tile_top": "#5E9E5A", "tile_side": "#6B4E37", "accent": "#F2D16B", "fog": "#DCEBDD"},
     "core.rig.npc_basic", "forest"),
    ("space_adventure", 4, "mystery_forest.s09", 12, "functions", 4, ["move_forward", "turn_left", "turn_right", "function_define", "function_call"],
     {"sky_top": "#1E2A5A", "sky_bottom": "#4B5DA8", "tile_top": "#A7B3D9", "tile_side": "#3A4270", "accent": "#FFD66B", "fog": "#2E3A70"},
     "core.rig.npc_cone", "space"),
]


def png(width, height, rgb):
    raw = b"".join(b"\x00" + bytes(rgb) * width for _ in range(height))

    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def dump(path, obj):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps(obj, ensure_ascii=False, indent=2) + "\n")


def stage_doc(mid, i, category, level, palette):
    loc = "s%02d" % i
    k = "%s.stage.%s" % (mid, loc)
    return {
        "format": "boko.stage", "schema_version": 1, "stage_id": "%s.%s" % (mid, loc), "mission_id": mid + ".m01", "kind": "normal",
        "title_key": k + ".title", "briefing_key": k + ".briefing", "success_key": k + ".success",
        "learning": {"objectives": [mid + ".obj_stub"], "concepts": [category], "level": level},
        "board": {"size": [4, 3], "tiles": ["____", "...G", "____"]}, "entities": [],
        "actor": {"start": {"cell": [0, 1], "facing": "E"}, "inventory": {}, "resources": {}},
        "goals": {"mode": "all", "evaluate": "on_program_end", "list": [{"type": "reach", "cell": [3, 1]}]},
        "palette": {"blocks": palette}, "starter_program": None, "par": {"blocks": 1, "commands": 3},
        "stars": {"two_star_block_slack": 2},
        "hints": [{"level": 1, "text_key": k + ".hint.1", "highlight_cells": [[3, 1]]}],
        "reference_solutions": [{"solution_id": "par", "expect": {"success": True, "stars": 3, "blocks_used": 1, "commands_executed": 3},
                                 "program": {"format": "boko.program", "schema_version": 1, "next_node_seq": 2, "variables": [],
                                             "functions": [], "main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 3}}]},
                                 "note": "stub"}],
    }


def make(out, w):
    mid, order, unlock_sid, n, category, level, palette, pal, rig, tile_style = w
    root = os.path.join(out, mid)
    if os.path.exists(root):
        print("STUB_WORLDS_PROBLEM %s already exists (not overwritten)" % root)
        return None
    stage_ids = ["%s.s%02d" % (mid, i) for i in range(1, n + 1)]
    npc = mid + ".npc_stub"
    dump(os.path.join(root, "manifest.json"), {
        "format": "boko.manifest", "schema_version": 1, "module_id": mid, "module_version": "0.0.1", "minimum_core_version": "0.1.0",
        "display_name": mid + ".world.name", "description": mid + ".world.description", "thumbnail": "assets/ui/thumbnail.png",
        "entry_scene": "scenes/hub.tscn", "stage_list": stage_ids, "dependencies": [], "learning_categories": [category],
        "supported_locales": ["ko", "en"], "content_kind": "world", "world_file": "world.json", "trust_level": "builtin",
        "authors": ["BoKo Team"], "x_note": "P5-T 가짜 월드(시험 준비 리허설 전용 — 커밋하지 않는다)"})
    dump(os.path.join(root, "world.json"), {
        "format": "boko.world", "schema_version": 1, "world_id": mid, "tagline_key": mid + ".world.tagline",
        "map": {"order": order, "map_anchor": "island_%d" % order},
        "unlock": {"mode": "all", "requires": [{"type": "stage_completed", "stage_id": unlock_sid}]},
        "completion": {"type": "all_stages"},
        "theme": {"palette": pal, "tile_style": tile_style, "music": None, "ambience": None},
        "hub": {"player_spawn": "PlayerSpawn", "camera_preset": "follow_default", "stage_board_anchor": None},
        "npcs": [{"npc_id": npc, "name_key": mid + ".npc.npc_stub.name", "rig": rig, "appearance": {"body_color": "#D9A441", "accessory": None},
                  "hub_anchor": "NpcStub", "idle_line_keys": [mid + ".npc.npc_stub.idle.1"]}],
        "missions": [{"mission_id": mid + ".m01", "npc_id": npc, "title_key": mid + ".mission.m01.title",
                      "intro_keys": [mid + ".mission.m01.intro.1"], "outro_keys": [mid + ".mission.m01.outro.1"],
                      "stage_ids": stage_ids, "unlock": None, "rewards": {"coins": 20, "xp": 30, "items": []}}],
        "learning_objectives": [{"objective_id": mid + ".obj_stub", "category": category, "level": level,
                                 "title_key": mid + ".obj.obj_stub.title", "description_key": mid + ".obj.obj_stub.desc"}],
        "achievements": [], "cosmetics": [], "rewards": {"world_complete": {"coins": 100, "xp": 150, "items": []}}})
    for i in range(1, n + 1):
        dump(os.path.join(root, "stages", "s%02d.json" % i), stage_doc(mid, i, category, level, palette))
    texts = {"ko": {}, "en": {}}
    base = {
        "world.name": ("가짜 섬 %d" % order, "Stub Isle %d" % order), "world.description": ("시험용 빈 섬이야.", "A test island."),
        "world.tagline": ("시험 섬", "Test isle"), "npc.npc_stub.name": ("도우미", "Helper"), "npc.npc_stub.idle.1": ("안녕!", "Hi!"),
        "mission.m01.title": ("시험 미션", "Test Mission"), "mission.m01.intro.1": ("가 보자!", "Let's go!"),
        "mission.m01.outro.1": ("잘했어!", "Well done!"), "obj.obj_stub.title": ("앞으로 가기", "Move ahead"),
        "obj.obj_stub.desc": ("앞으로 가요.", "Move forward."),
    }
    for i in range(1, n + 1):
        s = "stage.s%02d." % i
        base[s + "title"] = ("시험 %d" % i, "Test %d" % i)
        base[s + "briefing"] = ("깃발까지 가!", "Reach the flag!")
        base[s + "success"] = ("도착!", "Made it!")
        base[s + "hint.1"] = ("앞으로 세 칸이야.", "Three steps ahead.")
    for k, (ko, en) in base.items():
        texts["ko"][mid + "." + k] = ko
        texts["en"][mid + "." + k] = en
    for loc in ("ko", "en"):
        dump(os.path.join(root, "locales", loc + ".json"), {"format": "boko.locale", "schema_version": 1, "locale": loc,
                                                            "namespace": mid, "messages": texts[loc]})
    os.makedirs(os.path.join(root, "scenes"), exist_ok=True)
    with open(os.path.join(root, "scenes", "hub.tscn"), "w", encoding="utf-8", newline="\n") as f:
        f.write('[gd_scene format=3]\n\n[node name="Hub" type="Node3D"]\n\n[node name="PlayerSpawn" type="Marker3D" parent="."]\n\n'
                '[node name="NpcStub" type="Marker3D" parent="."]\ntransform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 4, 0, -6)\n\n'
                '[node name="RecoveryPoints" type="Node3D" parent="."]\n\n'
                '[node name="Landing" type="Marker3D" parent="RecoveryPoints"]\ntransform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1)\n\n'
                '[node name="FallLimit" type="Marker3D" parent="."]\ntransform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -4, 0)\n')
    os.makedirs(os.path.join(root, "assets", "ui"), exist_ok=True)
    rgb = bytes(int(pal["tile_top"][j:j + 2], 16) for j in (1, 3, 5))
    with open(os.path.join(root, "assets", "ui", "thumbnail.png"), "wb") as f:
        f.write(png(512, 288, rgb))
    return n


def main(argv):
    if "--out" not in argv:
        print(__doc__)
        return 2
    out = argv[argv.index("--out") + 1]
    only = set(argv[argv.index("--only") + 1].split(",")) if "--only" in argv else None
    made = stages = problems = 0
    for w in WORLDS:
        if only and w[0] not in only:
            continue
        r = make(out, w)
        if r is None:
            problems += 1
            continue
        made += 1
        stages += r
        print("STUB_WORLD %s stages=%d" % (w[0], r))
    ok = problems == 0 and made > 0
    print("STUB_WORLDS RESULT: %s modules=%d stages=%d" % ("PASS" if ok else "FAIL", made, stages))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
