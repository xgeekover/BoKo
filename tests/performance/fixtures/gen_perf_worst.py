#!/usr/bin/env python3
"""perf_worst 견본 모듈(BENCH-01 최악 퍼즐 — PERFORMANCE_PLAN §7.1) 생성기. 출력 폴더에 manifest·world·stage·locales·hub 씬을 쓴다.
결정적(난수 없음). 사용: python3 -I gen_perf_worst.py <out_module_dir>"""
import json
import os
import sys

W = H = 16
MID = "perf_worst"


def build_stage():
    tiles = [["." for _ in range(W)] for _ in range(H)]
    heights = [[0 for _ in range(W)] for _ in range(H)]
    ring = set()
    for x in range(W):
        ring.add((x, 0)); ring.add((x, H - 1))
    for y in range(H):
        ring.add((0, y)); ring.add((W - 1, y))
    for y in range(1, H - 1):
        for x in range(1, W - 1):
            if (x, y) == (1, 1):
                tiles[y][x] = "G"
            elif 4 <= x <= 5 and 3 <= y <= 12:
                tiles[y][x] = "_"          # 빈 칸(낭떠러지) — 다리·구름
            elif 10 <= x <= 11 and 3 <= y <= 12:
                tiles[y][x] = "~"          # 물 — 다리
            elif (x + y) % 7 == 0 and (x, y) not in ((1, 2), (2, 1)):
                tiles[y][x] = "#"
            else:
                tiles[y][x] = "."
                heights[y][x] = (x * 7 + y * 3) % 10   # 높이 0~9 섞음
    heights[1][1] = 0
    ents = []

    def add(eid, etype, cell, params=None):
        e = {"id": eid, "type": etype, "cell": list(cell)}
        if params:
            e["params"] = params
        ents.append(e)

    # 둘레(보코가 도는 길 — 높이 0): 컨베이어 연쇄 2개(시계 방향) + 동전 6
    for i, x in enumerate(range(4, 8)):
        add("belt_top_%d" % (i + 1), "conveyor", (x, 0), {"dir": "E"})
    for i, y in enumerate(range(4, 8)):
        add("belt_right_%d" % (i + 1), "conveyor", (W - 1, y), {"dir": "S"})
    for i, (x, y) in enumerate([(10, 0), (12, 0), (W - 1, 10), (9, H - 1), (5, H - 1), (0, 9)]):
        add("coin_ring_%d" % (i + 1), "coin", (x, y))
    used = {tuple(e["cell"]) for e in ents}
    used.add((1, 0)); used.add((1, 1))     # 기준 해답 길은 비워 둔다
    ground = [(x, y) for y in range(1, H - 1) for x in range(1, W - 1)
              if tiles[y][x] == "." and (x, y) not in used and (x, y) not in ((1, 2), (2, 1))]
    void = [(x, y) for y in range(1, H - 1) for x in range(1, W - 1) if tiles[y][x] == "_"]
    water = [(x, y) for y in range(1, H - 1) for x in range(1, W - 1) if tiles[y][x] == "~"]
    gi = iter(ground)
    # 다리 8(빈 칸 4·물 4) + 구름 8(빈 칸)
    bridges = []
    for i in range(4):
        bid = "bridge_v_%d" % (i + 1)
        add(bid, "bridge", void[i * 2], {"orientation": "EW"}); bridges.append(bid)
    for i in range(4):
        bid = "bridge_w_%d" % (i + 1)
        add(bid, "bridge", water[i * 3], {"orientation": "EW"}); bridges.append(bid)
    for i in range(8):
        add("cloud_%d" % (i + 1), "timed_platform", void[9 + i], {"period": 2 + (i % 4) * 2, "solid_ticks": 1 + (i % 3), "phase": i % 4})
    # 스위치 8 → 다리 8
    for i in range(8):
        add("switch_%d" % (i + 1), "switch", next(gi), {"links": [bridges[i]]})
    # 열쇠 8 + 문 8
    for i in range(8):
        add("key_%d" % (i + 1), "key", next(gi))
    for i in range(8):
        add("door_%d" % (i + 1), "door", next(gi), {"requires_item": "key"})
    # 소포 8 + 주민 4
    for i in range(8):
        add("pkg_%d" % (i + 1), "package", next(gi))
    for i in range(4):
        add("npc_%d" % (i + 1), "npc", next(gi), {"npc_id": "%s.npc_a" % MID, "accepts": ["package"], "line_key": "%s.npc.npc_a.thanks" % MID})
    # 보석 12 · 동전 14 · 장애물 8 · 컨베이어 12(안쪽 연쇄 3개) · 장치 8 · 연료 8
    for i in range(12):
        add("gem_%d" % (i + 1), "gem", next(gi))
    for i in range(14):
        add("coin_%d" % (i + 1), "coin", next(gi))
    for i in range(8):
        add("rock_%d" % (i + 1), "obstacle", next(gi), {"variant": "rock" if i % 2 == 0 else "crate"})
    for i in range(12):
        add("belt_in_%d" % (i + 1), "conveyor", next(gi), {"dir": "NESW"[i % 4]})
    for i in range(8):
        add("device_%d" % (i + 1), "device", next(gi))
    for i in range(8):
        add("fuel_%d" % (i + 1), "fuel_cell", next(gi), {"amount": 1 + i % 9})
    assert len(ents) == 128, len(ents)
    stage = {
        "format": "boko.stage", "schema_version": 1, "stage_id": "%s.s01" % MID, "mission_id": "%s.m01" % MID, "kind": "normal",
        "title_key": "%s.stage.s01.title" % MID, "briefing_key": "%s.stage.s01.briefing" % MID,
        "learning": {"objectives": ["%s.obj_perf" % MID], "concepts": ["sequencing"], "level": 1},
        "board": {"size": [W, H], "tiles": ["".join(r) for r in tiles], "heights": ["".join(str(h) for h in r) for r in heights]},
        "entities": ents,
        "actor": {"start": {"cell": [0, 0], "facing": "E"}, "inventory": {}, "resources": {}},
        "unlock": {"mode": "all", "requires": []},
        "goals": {"mode": "all", "evaluate": "on_program_end", "list": [{"type": "reach"}]},
        "palette": {"blocks": ["move_forward", "turn_left", "turn_right", "jump", "wait", "interact", "repeat_times", "repeat_until",
                               "repeat_forever", "if", "if_else", "sense_blocked", "sense_item", "sense_goal", "logic_not", "logic_and",
                               "logic_or", "variable_set", "variable_change", "value_variable", "value_number"], "max_variables": 2},
        "par": {"blocks": 3, "commands": 3},
        "hints": [{"level": 1, "text_key": "%s.stage.s01.hint.1" % MID}],
        "reference_solutions": [{
            "solution_id": "best",
            "program": {"format": "boko.program", "schema_version": 1, "next_node_seq": 4, "variables": [], "functions": [],
                        "main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
                                 {"node_id": "n2", "block_id": "turn_right"},
                                 {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 1}}]},
            "expect": {"success": True, "stars": 3, "blocks_used": 3, "commands_executed": 3},
            "note": "BENCH-01 최악 견본 — 기준 해답(벤치가 돌리는 300노드 프로그램은 tests/performance/bench/bench_puzzle.gd)"}],
    }
    return stage


def main():
    out = sys.argv[1]
    os.makedirs(os.path.join(out, "stages"), exist_ok=True)
    os.makedirs(os.path.join(out, "locales"), exist_ok=True)
    os.makedirs(os.path.join(out, "scenes"), exist_ok=True)
    stage = build_stage()
    manifest = {
        "format": "boko.manifest", "schema_version": 1, "module_id": MID, "module_version": "1.0.0", "minimum_core_version": "0.1.0",
        "display_name": "%s.world.name" % MID, "description": "%s.world.description" % MID, "thumbnail": "assets/ui/thumbnail.png",
        "entry_scene": "scenes/hub.tscn", "stage_list": ["%s.s01" % MID], "dependencies": [], "learning_categories": ["sequencing"],
        "supported_locales": ["ko", "en"], "content_kind": "world", "world_file": "world.json", "trust_level": "builtin",
        "authors": ["BoKo Team"],
        "x_note": "BENCH-01 최악 퍼즐 견본(PERFORMANCE_PLAN §7.1 — 16×16·높이 0~9·엔티티 128, 메커닉 18종) — 벤치 빌드 전용(P3-M). 생성기 = tests/performance/fixtures/gen_perf_worst.py",
    }
    world = {
        "format": "boko.world", "schema_version": 1, "world_id": MID, "tagline_key": "%s.world.tagline" % MID,
        "map": {"order": 99, "map_anchor": "island_1"}, "unlock": {"mode": "all", "requires": []}, "completion": {"type": "all_stages"},
        "theme": {"palette": {"sky_top": "#8fd3ff", "sky_bottom": "#e9f8ff", "tile_top": "#7bd36a", "tile_side": "#b07d4f",
                              "accent": "#ffcf4a", "fog": "#dff3ff"}, "tile_style": "grass", "music": None, "ambience": None},
        "hub": {"player_spawn": "PlayerSpawn", "camera_preset": "follow_default", "stage_board_anchor": None},
        "npcs": [{"npc_id": "%s.npc_a" % MID, "name_key": "%s.npc.npc_a.name" % MID, "rig": "core.rig.npc_basic", "hub_anchor": "NpcA",
                  "idle_line_keys": ["%s.npc.npc_a.idle.1" % MID]}],
        "missions": [{"mission_id": "%s.m01" % MID, "npc_id": "%s.npc_a" % MID, "title_key": "%s.mission.m01.title" % MID,
                      "intro_keys": ["%s.mission.m01.intro.1" % MID], "outro_keys": [], "stage_ids": ["%s.s01" % MID], "unlock": None,
                      "rewards": None}],
        "learning_objectives": [{"objective_id": "%s.obj_perf" % MID, "category": "sequencing", "level": 1,
                                 "title_key": "%s.obj.obj_perf.title" % MID, "description_key": "%s.obj.obj_perf.desc" % MID}],
        "achievements": [], "cosmetics": [],
    }
    texts = {
        "ko": {"world.name": "성능 측정 섬", "world.description": "가장 무거운 퍼즐을 재는 섬이에요.", "world.tagline": "측정용",
               "npc.npc_a.name": "재미", "npc.npc_a.idle.1": "안녕!", "npc.npc_a.thanks": "고마워!", "mission.m01.title": "측정",
               "mission.m01.intro.1": "재 볼까?", "obj.obj_perf.title": "차례대로", "obj.obj_perf.desc": "블록을 차례대로 놓아요.",
               "stage.s01.title": "가장 큰 판", "stage.s01.briefing": "깃발까지 가 보자!", "stage.s01.hint.1": "한 칸씩 생각해 봐."},
        "en": {"world.name": "Benchmark Island", "world.description": "An island for measuring the heaviest puzzle.", "world.tagline": "Benchmark",
               "npc.npc_a.name": "Jemi", "npc.npc_a.idle.1": "Hi!", "npc.npc_a.thanks": "Thanks!", "mission.m01.title": "Measure",
               "mission.m01.intro.1": "Shall we measure?", "obj.obj_perf.title": "In order", "obj.obj_perf.desc": "Place blocks in order.",
               "stage.s01.title": "The biggest board", "stage.s01.briefing": "Let's get to the flag!", "stage.s01.hint.1": "Think one cell at a time."},
    }

    def dump(path, obj):
        with open(os.path.join(out, path), "w", encoding="utf-8", newline="\n") as f:
            json.dump(obj, f, ensure_ascii=False, indent=2)
            f.write("\n")

    dump("manifest.json", manifest)
    dump("world.json", world)
    dump("stages/s01.json", stage)
    for loc, t in texts.items():
        dump("locales/%s.json" % loc, {"format": "boko.locale", "schema_version": 1, "locale": loc, "namespace": MID,
                                       "messages": {"%s.%s" % (MID, k): v for k, v in t.items()}})
    with open(os.path.join(out, "scenes", "hub.tscn"), "w", encoding="utf-8", newline="\n") as f:
        f.write('[gd_scene format=3]\n\n[node name="Hub" type="Node3D"]\n\n[node name="PlayerSpawn" type="Marker3D" parent="."]\n\n'
                '[node name="NpcA" type="Marker3D" parent="."]\ntransform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 2, 0, 0)\n')
    print("perf_worst: entities=%d board=%dx%d" % (len(stage["entities"]), W, H))


if __name__ == "__main__":
    main()
