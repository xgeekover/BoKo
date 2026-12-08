"""W1 Adventure Island 스테이지 12개 — DATA_MODEL §7 StageDefinition 형식(정본 데이터 초안).

이 파일의 dict가 GAME_DESIGN worlds/adventure_island.md 에 JSON으로 그대로 옮겨진다.
v0.3(2026-11-28 수정 라운드 1, F2): x_input_limits → palette.input_limits(DATA_MODEL §7.6, R1-002),
s01·s02·s11 goals.evaluate = on_goals_met(R2-012·R2-004), 튜토리얼 키 = <module>.tutorial.<stage>.<n>(DM §3.2, R1-007),
s11 → 미션 m05 + 잠기지 않은 시작 프로그램(R2-004 완충), s01 실패 예시 교체(on_goals_met 에서는 '한 번 더 누름'이 성공).
"""
from boko_sim import build

M = "adventure_island"
L1_ALL = ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait", "interact"]


def stage(local, mission, kind, objectives, level, size, tiles, heights, entities, start, facing,
          goals, palette, par_blocks, par_commands, solutions, hint_cells=None, hint_blocks=None,
          reveal=0, max_blocks=None, block_limits=None, rewards=None, camera="iso_default",
          tutorial=None, starter=None, concepts=None, input_limits=None, evaluate="on_program_end",
          new_blocks_reason=None):
    sid = f"{M}.{local}"
    pal = {"blocks": palette}
    if max_blocks is not None:
        pal["max_blocks"] = max_blocks
    if block_limits:
        pal["block_limits"] = block_limits
    if input_limits:
        pal["input_limits"] = input_limits   # DATA_MODEL §7.6 (DM-GD-10 채택)
    st = {
        "format": "boko.stage", "schema_version": 1,
        "stage_id": sid, "mission_id": f"{M}.{mission}", "kind": kind,
        "title_key": f"{M}.stage.{local}.title",
        "briefing_key": f"{M}.stage.{local}.briefing",
        "success_key": f"{M}.stage.{local}.success",
        "learning": {"objectives": [f"{M}.{o}" for o in objectives],
                     "concepts": concepts or ["sequencing"], "level": level},
        "board": {"size": list(size), "tiles": tiles},
        "entities": entities,
        "actor": {"start": {"cell": list(start), "facing": facing}, "inventory": {}, "resources": {}},
        "goals": {"mode": "all", "evaluate": evaluate, "list": goals},
        "palette": pal,
        "starter_program": starter,
        "par": {"blocks": par_blocks, "commands": par_commands},
        "stars": {"two_star_block_slack": 2},
        "hints": [
            {"level": 1, "text_key": f"{M}.stage.{local}.hint.1", "highlight_cells": hint_cells or []},
            {"level": 2, "text_key": f"{M}.stage.{local}.hint.2", "highlight_blocks": hint_blocks or []},
            {"level": 3, "text_key": f"{M}.stage.{local}.hint.3", "reveal_solution_prefix": reveal},
        ],
        "reference_solutions": solutions,
        "unlock": None,
        "execution_limits": {"max_commands": max(50, 3 * par_commands)},
        "presentation": {"camera_preset": camera, "backdrop_scene": None, "music": None},
        "tutorial": tutorial,
    }
    if heights:
        st["board"]["heights"] = heights
    if rewards:
        st["rewards"] = rewards
    if new_blocks_reason:
        NEW_BLOCKS_REASON[local] = new_blocks_reason   # 문서용(스테이지 JSON에는 넣지 않음)
    return st


def sol(sid, seq, success=True, stars=None, blocks=None, commands=None, failure=None, note=""):
    p = build(seq)
    e = {"success": success}
    if success:
        e["stars"] = stars
        e["blocks_used"] = blocks
        e["commands_executed"] = commands
    else:
        e["failure_code"] = failure
    return {"solution_id": sid, "expect": e, "program": p, "note": note}


# s01~s03 팔레트에는 move_backward 가 없으므로 move_forward 만 (키의 block_id ∈ blocks — DATA_MODEL §7.6)
STEP1 = {"move_forward.steps": {"min": 1, "max": 1}}

STAGES = []
NEW_BLOCKS_REASON = {}   # 한 스테이지 새 블록 2개(QD-7 "불가피하면 2개, 사유 기록")

# ---------------- s01 첫 걸음 (tutorial) ----------------
STAGES.append(stage(
    "s01", "m01", "tutorial", ["obj_move", "obj_sequence"], 1, (3, 3),
    ["_G_",
     "_._",
     "_._"], None,
    [{"id": "coin_1", "type": "coin", "cell": [1, 1]}],
    (1, 2), "N",
    [{"type": "reach", "cell": [1, 0]}],
    ["move_forward"], 2, 2,
    [sol("par", [("fwd",), ("fwd",)], stars=3, blocks=2, commands=2, note="튜토리얼 그대로"),
     sol("extra_block", [("fwd",), ("fwd",), ("fwd",)], stars=2, blocks=3, commands=2,
         note="신나서 세 번 누름 — on_goals_met: 깃발에 닿는 순간 성공(세 번째 블록은 실행 안 함, R2-012)"),
     sol("fail_short", [("fwd",)], success=False, failure="goals_not_met",
         note="한 칸 모자람 — 목표 미달(reach) 설명 테스트")],
    hint_cells=[[1, 0]], hint_blocks=["move_forward"], reveal=1,
    input_limits=STEP1, evaluate="on_goals_met",
    tutorial=[
        {"step_id": "t1", "text_key": f"{M}.tutorial.s01.1", "highlight": {"ui": "palette_block:move_forward", "cells": []}, "advance_on": "block_added"},
        {"step_id": "t2", "text_key": f"{M}.tutorial.s01.2", "highlight": {"ui": "palette_block:move_forward", "cells": [[1, 0]]}, "advance_on": "block_added"},
        {"step_id": "t3", "text_key": f"{M}.tutorial.s01.3", "highlight": {"ui": "run_button", "cells": []}, "advance_on": "run_started"},
        {"step_id": "t4", "text_key": f"{M}.tutorial.s01.4", "highlight": {"ui": None, "cells": []}, "advance_on": "stage_succeeded"},
    ],
))

# ---------------- s02 빙글 돌아서 (tutorial) ----------------
STAGES.append(stage(
    "s02", "m01", "tutorial", ["obj_turn", "obj_sequence"], 1, (3, 3),
    ["..G",
     ".__",
     ".__"], None,
    [{"id": "coin_1", "type": "coin", "cell": [1, 0]}],
    (0, 2), "N",
    [{"type": "reach", "cell": [2, 0]}],
    ["move_forward", "turn_left", "turn_right"], 5, 5,
    [sol("par", [("fwd",), ("fwd",), ("right",), ("fwd",), ("fwd",)], stars=3, blocks=5, commands=5),
     sol("fail_wrong_turn", [("fwd",), ("fwd",), ("left",), ("fwd",)], success=False, failure="fell_void",
         note="왼쪽/오른쪽 혼동 — 회전 궤적·발밑 화살표 설명 테스트")],
    hint_cells=[[0, 0]], hint_blocks=["turn_right"], reveal=2,
    input_limits=STEP1, evaluate="on_goals_met",
    starter=build([("fwd",), ("fwd",)]),
    new_blocks_reason="`turn_left`·`turn_right`는 한 쌍 — 하나만 있으면 '어느 쪽으로 돌까?'를 고르는 이 스테이지의 학습(발밑 화살표·회전 궤적)이 사라진다. 꼭 필요한 블록은 `turn_right` 하나(`turn_left`는 s03에서 처음 꼭 필요)",
    tutorial=[
        {"step_id": "t1", "text_key": f"{M}.tutorial.s02.1", "highlight": {"ui": "run_button", "cells": [[0, 0]]}, "advance_on": "run_finished"},
        {"step_id": "t2", "text_key": f"{M}.tutorial.s02.2", "highlight": {"ui": "palette_block:turn_right", "cells": []}, "advance_on": "block_added"},
        {"step_id": "t3", "text_key": f"{M}.tutorial.s02.3", "highlight": {"ui": "palette_block:move_forward", "cells": [[2, 0]]}, "advance_on": "run_started"},
        {"step_id": "t4", "text_key": f"{M}.tutorial.s02.4", "highlight": {"ui": None, "cells": []}, "advance_on": "stage_succeeded"},
    ],
))

# ---------------- s03 보물을 찾아라 (interact: 줍기) ----------------
STAGES.append(stage(
    "s03", "m02", "normal", ["obj_interact", "obj_turn", "obj_sequence"], 1, (4, 3),
    ["_...",
     "___.",
     "___."], None,
    [{"id": "gem_1", "type": "gem", "cell": [1, 0]},
     {"id": "coin_1", "type": "coin", "cell": [3, 1]}],
    (3, 2), "N",
    [{"type": "collect_all", "entity_type": "gem"}],
    ["move_forward", "turn_left", "turn_right", "interact"], 6, 6,
    [sol("par", [("fwd",), ("fwd",), ("left",), ("fwd",), ("fwd",), ("interact",)], stars=3, blocks=6, commands=6),
     sol("fail_forgot_pickup", [("fwd",), ("fwd",), ("left",), ("fwd",), ("fwd",)], success=False,
         failure="goals_not_met", note="보석 위에 섰지만 줍지 않음")],
    hint_cells=[[1, 0]], hint_blocks=["interact"], reveal=3,
    input_limits=STEP1,
))

# ---------------- s04 한 번에 쭉! (steps) ----------------
STAGES.append(stage(
    "s04", "m02", "normal", ["obj_move", "obj_sequence"], 1, (6, 5),
    [".....G",
     "._____",
     "._____",
     "._____",
     "._____"], None,
    [{"id": "coin_1", "type": "coin", "cell": [0, 2]},
     {"id": "coin_2", "type": "coin", "cell": [3, 0]}],
    (0, 4), "N",
    [{"type": "reach", "cell": [5, 0]}],
    ["move_forward", "turn_left", "turn_right", "interact"], 3, 10,
    [sol("par", [("fwd", 4), ("right",), ("fwd", 5)], stars=3, blocks=3, commands=10),
     sol("one_by_one", [("fwd",)] * 4 + [("right",)] + [("fwd",)] * 5, stars=1, blocks=10, commands=10,
         note="steps를 안 쓰면 1별 — 숫자 바꾸기 동기"),
     sol("fail_too_far", [("fwd", 5)], success=False, failure="fell_void", note="칸 수 세기 실수")],
    hint_cells=[[0, 0]], hint_blocks=["move_forward"], reveal=1,
))

# ---------------- s05 뒷걸음 동굴 (move_backward) ----------------
STAGES.append(stage(
    "s05", "m02", "normal", ["obj_move", "obj_sequence"], 1, (6, 3),
    ["__#.#_",
     "__#.#_",
     ".....G"], None,
    [{"id": "gem_1", "type": "gem", "cell": [3, 0]},
     {"id": "coin_1", "type": "coin", "cell": [1, 2]}],
    (0, 2), "E",
    [{"type": "collect_all", "entity_type": "gem"}, {"type": "reach", "cell": [5, 2]}],
    ["move_forward", "move_backward", "turn_left", "turn_right", "interact"], 7, 12,
    [sol("par", [("fwd", 3), ("left",), ("fwd", 2), ("interact",), ("back", 2), ("right",), ("fwd", 2)],
         stars=3, blocks=7, commands=12),
     sol("turn_around", [("fwd", 3), ("left",), ("fwd", 2), ("interact",), ("right",), ("right",), ("fwd", 2),
                         ("left",), ("fwd", 2)], stars=2, blocks=9, commands=14, note="뒤로 돌아 나오면 2별")],
    hint_cells=[[3, 0]], hint_blocks=["move_backward"], reveal=3,
))

# ---------------- s06 폴짝 언덕 (jump) ----------------
STAGES.append(stage(
    "s06", "m03", "normal", ["obj_jump", "obj_sequence"], 1, (7, 3),
    ["_______",
     "......G",
     "_______"],
    ["0000000",
     "0012210",
     "0000000"],
    [{"id": "gem_1", "type": "gem", "cell": [4, 1]},
     {"id": "coin_1", "type": "coin", "cell": [1, 1]}],
    (0, 1), "E",
    [{"type": "collect_all", "entity_type": "gem"}, {"type": "reach", "cell": [6, 1]}],
    ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact"], 7, 7,
    [sol("par", [("fwd",), ("jump",), ("jump",), ("fwd",), ("interact",), ("jump",), ("jump",)],
         stars=3, blocks=7, commands=7),
     sol("fail_walk_into_hill", [("fwd", 6)], success=False, failure="goals_not_met",
         note="높이가 다른 칸으로 걸어가면 '콩'(경고) — 언덕 밑에서 멈춤")],
    hint_cells=[[2, 1], [3, 1]], hint_blocks=["jump"], reveal=3, camera="iso_low",
))

# ---------------- s07 다리를 건너라 (switch + bridge) ----------------
STAGES.append(stage(
    "s07", "m03", "normal", ["obj_interact", "obj_sequence"], 1, (7, 3),
    ["_______",
     "...__.G",
     "__.____"], None,
    [{"id": "sw_1", "type": "switch", "cell": [2, 2], "params": {"links": ["br_1", "br_2"]}},
     {"id": "br_1", "type": "bridge", "cell": [3, 1], "state": "retracted", "params": {"orientation": "EW"}},
     {"id": "br_2", "type": "bridge", "cell": [4, 1], "state": "retracted", "params": {"orientation": "EW"}},
     {"id": "coin_1", "type": "coin", "cell": [5, 1]}],
    (0, 1), "E",
    [{"type": "reach", "cell": [6, 1]}],
    ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact"], 7, 11,
    [sol("par", [("fwd", 2), ("right",), ("fwd",), ("interact",), ("back",), ("left",), ("fwd", 4)],
         stars=3, blocks=7, commands=11),
     sol("fail_no_switch", [("fwd", 6)], success=False, failure="fell_void", note="다리를 펼치지 않고 건넘"),
     sol("turn_around", [("fwd", 2), ("right",), ("fwd",), ("interact",), ("left",), ("left",), ("fwd",),
                         ("right",), ("fwd", 4)], stars=2, blocks=9, commands=13)],
    hint_cells=[[2, 2]], hint_blocks=["interact"], reveal=3,
))

# ---------------- s08 장애물을 피해 목적지에 (path finding) ----------------
STAGES.append(stage(
    "s08", "m03", "normal", ["obj_pathfinding", "obj_turn", "obj_sequence"], 1, (7, 6),
    ["~~....G",
     "~~.#..#",
     "...~...",
     "...~...",
     "...#...",
     "......."], None,
    [{"id": "rock_1", "type": "obstacle", "cell": [4, 1], "params": {"variant": "rock"}},
     {"id": "rock_2", "type": "obstacle", "cell": [1, 3], "params": {"variant": "rock"}},
     {"id": "rock_3", "type": "obstacle", "cell": [5, 3], "params": {"variant": "crate"}},
     {"id": "rock_4", "type": "obstacle", "cell": [2, 5], "params": {"variant": "crate"}},
     {"id": "coin_1", "type": "coin", "cell": [2, 2]},
     {"id": "coin_2", "type": "coin", "cell": [4, 0]}],
    (0, 5), "N",
    [{"type": "reach", "cell": [6, 0]}],
    ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact"], 7, 14,
    [sol("par", [("fwd",), ("right",), ("fwd", 2), ("left",), ("fwd", 4), ("right",), ("fwd", 4)],
         stars=3, blocks=7, commands=14),
     sol("fail_pond", [("fwd", 4)], success=False, failure="fell_water", note="왼쪽 연못으로 곧장"),
     sol("long_way", [("fwd", 3), ("right",), ("fwd", 2), ("left",), ("fwd", 2), ("right",), ("fwd", 4)],
         stars=3, blocks=7, commands=14, note="다른 길도 같은 par — 창의적 해답")],
    hint_cells=[[2, 4], [2, 0]], hint_blocks=["turn_right", "turn_left"], reveal=3,
))

# ---------------- s09 NPC에게 아이템을 전달하라 ----------------
STAGES.append(stage(
    "s09", "m04", "normal", ["obj_interact", "obj_sequence"], 1, (5, 4),
    ["__.__",
     "...__",
     ".____",
     ".____"], None,
    [{"id": "pkg_1", "type": "package", "cell": [0, 1]},
     {"id": "npc_sol", "type": "npc", "cell": [2, 0],
      "params": {"npc_id": f"{M}.npc_sol", "accepts": ["package"], "line_key": f"{M}.npc.npc_sol.board_line"}},
     {"id": "coin_1", "type": "coin", "cell": [1, 1]}],
    (0, 3), "N",
    [{"type": "deliver", "item": "package", "to_entity_id": "npc_sol"}],
    ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact"], 6, 8,
    [sol("par", [("fwd", 2), ("interact",), ("right",), ("fwd", 2), ("left",), ("interact",)],
         stars=3, blocks=6, commands=8),
     sol("fail_empty_hands", [("fwd", 2), ("right",), ("fwd", 2), ("left",), ("interact",)], success=False,
         failure="goals_not_met", note="소포를 줍지 않고 말만 검 — NPC가 '소포는 어디 있니?'")],
    hint_cells=[[0, 1], [2, 1]], hint_blocks=["interact"], reveal=3,
))

# ---------------- s10 숨쉬는 구름 발판 (wait) — D-031 timed_platform ----------------
STAGES.append(stage(
    "s10", "m04", "normal", ["obj_wait", "obj_sequence"], 1, (7, 3),
    ["_______",
     ".._.._G",
     "_______"], None,
    [{"id": "cloud_1", "type": "timed_platform", "cell": [2, 1],
      "params": {"period": 4, "solid_ticks": 2, "phase": 1}},
     {"id": "cloud_2", "type": "timed_platform", "cell": [5, 1],
      "params": {"period": 4, "solid_ticks": 2, "phase": 1}}],
    (0, 1), "E",
    [{"type": "reach", "cell": [6, 1]}],
    ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait"], 4, 8,
    [sol("par", [("wait",), ("fwd", 3), ("wait",), ("fwd", 3)], stars=3, blocks=4, commands=8,
         note="구름이 나오기 한 박자 전에 기다리고, 구름이 있는 두 박자 안에 건너기(구름 위에서 기다리지 않음)"),
     sol("fail_rush", [("fwd", 6)], success=False, failure="fell_void", note="첫 구름이 나오기 전에 건넘"),
     sol("fail_second_cloud", [("wait",), ("fwd", 6)], success=False, failure="fell_void",
         note="첫 구름은 맞췄지만 두 번째 구름 앞에서 기다리지 않음")],
    hint_cells=[[2, 1], [5, 1]], hint_blocks=["wait"], reveal=2,
))

# ---------------- s11 섬 한 바퀴 (종합 응용) ----------------
STAGES.append(stage(
    "s11", "m05", "normal", ["obj_jump", "obj_interact", "obj_pathfinding", "obj_sequence"], 1, (7, 6),
    ["____.__",
     "____.__",
     "_______",
     ".....__",
     ".______",
     ".______"],
    ["0000000",
     "0000000",
     "0000000",
     "0121000",
     "0000000",
     "0000000"],
    [{"id": "pkg_1", "type": "package", "cell": [0, 3]},
     {"id": "gem_1", "type": "gem", "cell": [2, 3]},
     {"id": "sw_1", "type": "switch", "cell": [4, 3], "params": {"links": ["br_1"]}},
     {"id": "br_1", "type": "bridge", "cell": [4, 2], "state": "retracted", "params": {"orientation": "NS"}},
     {"id": "npc_lumi", "type": "npc", "cell": [4, 0],
      "params": {"npc_id": f"{M}.npc_lumi", "accepts": ["package"], "line_key": f"{M}.npc.npc_lumi.board_line"}},
     {"id": "coin_1", "type": "coin", "cell": [0, 4]},
     {"id": "coin_2", "type": "coin", "cell": [4, 1]}],
    (0, 5), "N",
    [{"type": "deliver", "item": "package", "to_entity_id": "npc_lumi"},
     {"type": "collect_all", "entity_type": "gem"}],
    L1_ALL, 12, 14,
    [sol("par", [("fwd", 2), ("interact",), ("right",), ("jump",), ("jump",), ("interact",), ("jump",), ("jump",),
                 ("interact",), ("left",), ("fwd", 2), ("interact",)], stars=3, blocks=12, commands=14),
     sol("fail_no_switch", [("fwd", 2), ("interact",), ("right",), ("jump",), ("jump",), ("interact",), ("jump",),
                            ("jump",), ("left",), ("fwd", 2), ("interact",)], success=False, failure="fell_void",
         note="스위치를 안 켜고 다리 자리로"),
     sol("fail_walk_hill", [("fwd", 2), ("interact",), ("right",), ("fwd", 4)], success=False,
         failure="goals_not_met", note="언덕을 걸어서 오르려 함 — 콩 경고 4번")],
    hint_cells=[[4, 3]], hint_blocks=["jump", "interact"], reveal=5, camera="iso_low",
    evaluate="on_goals_met",
    starter=build([("fwd", 2), ("interact",)]),   # R2-004 완충: 첫 할 일(도시락 줍기)을 잠그지 않은 시작 블록으로
))

# ---------------- s12 보물섬 대모험 (challenge, L5 최적화된 명령 작성) ----------------
STAGES.append(stage(
    "s12", "m05", "challenge", ["obj_challenge", "obj_pathfinding"], 5, (6, 6),
    [".....G",   # v0.4(P4-C): 도착 칸 [5,0]을 goal 타일로 — 깃발이 그려지게(결과 불변: 제품 HeadlessRunner 재대조)
     ".#..~.",
     "......",
     ".~~.#.",
     "......",
     "......"], None,
    [{"id": "gem_1", "type": "gem", "cell": [3, 1]},
     {"id": "gem_2", "type": "gem", "cell": [5, 2]},
     {"id": "gem_3", "type": "gem", "cell": [5, 4]},
     {"id": "rock_1", "type": "obstacle", "cell": [3, 0], "params": {"variant": "rock"}},
     {"id": "rock_2", "type": "obstacle", "cell": [4, 2], "params": {"variant": "rock"}},
     {"id": "coin_1", "type": "coin", "cell": [3, 3]},
     {"id": "coin_2", "type": "coin", "cell": [5, 3]}],
    (0, 5), "N",
    [{"type": "collect_all", "entity_type": "gem"}, {"type": "reach", "cell": [5, 0]}],
    L1_ALL, 13, 23,
    [sol("par", [("right",), ("fwd", 3), ("left",), ("fwd", 4), ("interact",), ("back", 3), ("right",), ("fwd", 2),
                 ("interact",), ("left",), ("fwd", 2), ("interact",), ("fwd", 2)], stars=3, blocks=13, commands=23,
         note="가장 먼 보석부터 — 가운데 길로 올라갔다 뒷걸음"),
     sol("turn_around", [("right",), ("fwd", 3), ("left",), ("fwd", 4), ("interact",), ("right",), ("right",),
                         ("fwd", 3), ("left",), ("fwd", 2), ("interact",), ("left",), ("fwd", 2), ("interact",),
                         ("fwd", 2)], stars=2, blocks=15, commands=25, note="뒷걸음 대신 돌아서면 2별(max_blocks 딱 맞음)")],
    hint_cells=[[3, 1]], hint_blocks=["move_backward"], reveal=4, concepts=["sequencing", "problem_solving"],
    max_blocks=15,
    rewards={"first_clear": {"coins": 30, "xp": 50, "items": []}, "per_new_star": {"coins": 10, "xp": 10}},
))
