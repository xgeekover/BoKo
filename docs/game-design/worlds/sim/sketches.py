"""W2~W4 스케치 점검: 의도 해답이 목표를 달성하는지 + 순차(L1)만으로 max_blocks 안에 풀 수 있는지.

v0.3(수정 라운드 1, F2 — QD-7·R2-005·R2-023):
- 도전이 아닌 스테이지는 max_blocks ≥ 의도 해답 블록 + 2 (W2 s07·s09, W3 s02~s09 올림).
- W4 s01 재설계(par 8: 잠긴 함수 '도킹' + 점프 블록을 팔레트에서 뺌 → 함수 부르기가 꼭 필요),
  W4 s05 = 미리 만든 변수(preset_variables) + value_variable·variable_change, W4 s07 = op_subtract(variable_change를 뺌).
- '앞 월드 전략' 점검(SHORTCUTS): 앞 월드 블록만 쓰는 흔한 풀이(벽 따라가기·계속 반복 등)가 max_blocks 안에서 풀리면 ⚠.
  W4 s05·s07 나선은 v0.2에서 '벽 따라가기'(6블록)로 변수 없이 풀렸다 → 막다른 곁길(spur) 1칸을 더해 막았다.
"""
import copy
import sys
import time

from boko_sim import Runner, stars, count_blocks
from build2 import build2
from search import optimal

GLYPH = {".": ("ground", None), "_": ("void", None), "~": ("water", None), "#": ("wall", None), "G": ("goal", None),
         "d": ("ground", "device"), "*": ("ground", "gem"), "k": ("ground", "key"), "D": ("ground", "door"),
         "s": ("ground", "switch"), "=": ("void", "bridge"), "o": ("ground", "obstacle"), "c": ("ground", "coin"),
         "f": ("ground", "fuel_cell"), "N": ("ground", "npc"), "p": ("ground", "package"),
         ">": ("ground", "conv_E"), "<": ("ground", "conv_W"), "^": ("ground", "conv_N"), "v": ("ground", "conv_S")}
L1 = ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact", "wait"]


def mk(mod, loc, raw, start, facing, goals, palette, max_blocks, heights=None, links=None, npc_accepts=None,
       conveyor_state="on", resource_rules=None, resources=None, evaluate="on_program_end", block_limits=None,
       preset_variables=None, kind="normal"):
    tiles, ents, cnt = [], [], {}
    for z, row in enumerate(raw):
        r = ""
        for x, ch in enumerate(row):
            t, e = GLYPH[ch]
            r += {"ground": ".", "void": "_", "water": "~", "wall": "#", "goal": "G"}[t]
            if e:
                cnt[e] = cnt.get(e, 0) + 1
                eid = "%s_%d" % (e, cnt[e])
                ent = {"id": eid, "cell": [x, z]}
                if e.startswith("conv_"):
                    ent.update(type="conveyor", state=conveyor_state, params={"dir": e[-1]})
                elif e == "bridge":
                    ent.update(type="bridge", state="retracted", params={"orientation": "EW"})
                elif e == "npc":
                    ent.update(type="npc", params={"npc_id": mod + ".npc", "accepts": npc_accepts or ["package"]})
                elif e == "door":
                    ent.update(type="door", params={"requires_item": "key"})
                else:
                    ent["type"] = e
                ents.append(ent)
            r = r
        tiles.append(r)
    for sw, targets in (links or {}).items():
        for e in ents:
            if e["id"] == sw:
                e["params"] = {"links": targets}
    pal = {"blocks": palette}
    if max_blocks:
        pal["max_blocks"] = max_blocks
    if block_limits:
        pal["block_limits"] = block_limits
    if preset_variables:
        pal["preset_variables"] = preset_variables
    st = {"stage_id": "%s.%s" % (mod, loc), "kind": kind, "board": {"size": [len(raw[0]), len(raw)], "tiles": tiles},
          "entities": ents, "actor": {"start": {"cell": list(start), "facing": facing}, "inventory": {},
                                      "resources": resources or {}},
          "goals": {"mode": "all", "evaluate": evaluate, "list": goals}, "palette": pal,
          "par": {"blocks": 1, "commands": None}, "stars": {"two_star_block_slack": 2}}
    if heights:
        st["board"]["heights"] = heights
    if resource_rules:
        st["resource_rules"] = resource_rules
    return st


S = []
W2P = ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact", "repeat_times"]
A = lambda t="device": [{"type": "activate_all", "entity_type": t, "state": "on"}]
R = lambda c: [{"type": "reach", "cell": c}]
CA = lambda t="gem": [{"type": "collect_all", "entity_type": t}]

# ---------------- W2 robo_factory ----------------
S.append(("robo_factory", "s01", mk("robo_factory", "s01", ["______", ".dddd.", "______"], (0, 1), "E", A(), W2P, 6),
          [("repeat", 4, [("fwd",), ("interact",)])], {}))
S.append(("robo_factory", "s02", mk("robo_factory", "s02", ["_____", "__.G_", "_..__", "..___", ".____"], (0, 4), "N", R([3, 1]), W2P, 8),
          [("repeat", 3, [("fwd",), ("right",), ("fwd",), ("left",)])], {}))
S.append(("robo_factory", "s03", mk("robo_factory", "s03", ["_________", "..d.d.d.d", "_________"], (0, 1), "E", A(), W2P, 6),
          [("repeat", 4, [("fwd", 2), ("interact",)])], {}))
S.append(("robo_factory", "s04", mk("robo_factory", "s04", ["..d..", ".###.", "d###d", ".###.", "..d.."], (0, 4), "N", A(), W2P, 8),
          [("repeat", 4, [("fwd", 2), ("interact",), ("fwd", 2), ("right",)])], {}))
S.append(("robo_factory", "s05", mk("robo_factory", "s05", ["_________", ".sddddd>G", "_________"], (0, 1), "E",
                                    A() + R([8, 1]), W2P, 9, links={"switch_1": ["conv_E_1"]}, conveyor_state="off"),
          [("fwd",), ("interact",), ("repeat", 5, [("fwd",), ("interact",)]), ("fwd",)], {}))
S.append(("robo_factory", "s06", mk("robo_factory", "s06", ["ddd_", "ddd_", "ddd_", "...."], (0, 3), "N", A(), W2P, 10),
          [("repeat", 3, [("repeat", 3, [("fwd",), ("interact",)]), ("back", 3), ("right",), ("fwd",), ("left",)])], {}))
S.append(("robo_factory", "s07", mk("robo_factory", "s07", ["dddd_", "dddd_", "....."], (0, 2), "N", A(), W2P, 10),
          [("repeat", 4, [("repeat", 2, [("fwd",), ("interact",)]), ("back", 2), ("right",), ("fwd",), ("left",)])], {}))
S.append(("robo_factory", "s08", mk("robo_factory", "s08", ["____________", ".ddddddddddd", "____________"], (0, 1), "E", A(),
                                    W2P + ["repeat_forever"], 5),
          [("forever", [("fwd",), ("interact",)])], {}))
S.append(("robo_factory", "s09", mk("robo_factory", "s09", [".dddd", ".___.", "dddd."], (0, 0), "E", A(), W2P + ["repeat_forever"], 9),
          [("repeat", 2, [("repeat", 4, [("fwd",), ("interact",)]), ("right",), ("fwd", 2), ("right",)])], {}))
S.append(("robo_factory", "s10", mk("robo_factory", "s10", [".ddddd", "_____.", "ddddd.", "._____", ".ddddd", "_____.", "ddddd."],
                                    (0, 0), "E", A(), W2P + ["repeat_forever"], 14, kind="challenge"),
          [("forever", [("repeat", 5, [("fwd",), ("interact",)]), ("right",), ("fwd", 2), ("right",),
                        ("repeat", 5, [("fwd",), ("interact",)]), ("left",), ("fwd", 2), ("left",)])], {}))

# ---------------- W3 mystery_forest ----------------
W3P = ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact", "repeat_times", "repeat_forever",
       "repeat_until", "sense_goal", "if", "sense_blocked", "sense_item", "if_else"]
s01p = ["move_forward", "turn_left", "turn_right", "jump", "interact", "repeat_until", "sense_goal"]
S.append(("mystery_forest", "s01", mk("mystery_forest", "s01", ["__________", ".........G", "__________"], (0, 1), "E", R([9, 1]), s01p, 5,
                                      heights=["0000000000", "0112101221", "0000000000"]),
          [("until", ("goal",), [("jump",)])], {}))
sp_r = ["_______", "_______", "......_", "_____._", "_____._", "___G.._", "._____ "]
sp_r = ["_______", "_______", "......_", "_____._", "_____._", "___..._", "._______"[:7]]
# 오른쪽 나선: (0,6)->(0,2) N, (1..5,2) E, (5,3..5) S, (4..3,5) W, (3,4) N = G
board02 = ["_______", "_______", "......_", "...G._"[:0] + "___G_._", "_____._", "___...", "._____ "]
board02 = ["_______",
           "_______",
           "......_",
           ".__G_._",
           ".____._",
           ".__...",
           ".______"]
board02 = [r[:7].ljust(7, "_") for r in board02]
S.append(("mystery_forest", "s02", mk("mystery_forest", "s02", board02, (0, 6), "N", R([3, 4]), W3P[:7] + ["repeat_until", "sense_goal", "if", "sense_blocked"], 7),
          [("until", ("goal",), [("if", ("blocked",), [("right",)]), ("fwd",)])], {}))
S.append(("mystery_forest", "s03", mk("mystery_forest", "s03", ["__________", ".**.*__**G"[:0] + ".**.*..**G", "__________"], (0, 1), "E", CA() + R([9, 1]),
                                      W3P[:7] + ["repeat_until", "sense_goal", "if", "sense_blocked", "sense_item"], 8),
          [("until", ("goal",), [("if", ("item",), [("interact",)]), ("fwd",)])], {}))
board04 = ["_______",
           "_______",
           "_......",
           "_.__G_.",
           "_.____.",
           "_...__.",
           "______."]
S.append(("mystery_forest", "s04", mk("mystery_forest", "s04", board04, (6, 6), "N", R([4, 3]), W3P, 6),
          [("until", ("goal",), [("ifelse", ("blocked",), [("left",)], [("fwd",)])])], {}))
S.append(("mystery_forest", "s05", mk("mystery_forest", "s05", ["___________", ".kD.k.DkD.G", "___________"], (0, 1), "E", R([10, 1]), W3P, 10),   # par+1: 11이면 L1 풀이(11블록)가 들어온다
          [("until", ("goal",), [("if", ("item",), [("interact",)]), ("ifelse", ("blocked",), [("interact",)], [("fwd",)])])], {}))
board06 = ["_______",
           "_______",
           "___...?"[:6] + "_",
           "___._._",
           "....._.",
           "._____.",
           "._____G"]
board06 = ["_______",
           "_______",
           "___..._",
           "___._._",
           "...._..",
           ".____..",
           "._____."]
# 경로: (0,6)N->(0,4) / R E (1..3,4) / L N (3,3),(3,2) / R E (4,2),(5,2) / R S (5,3),(5,4),(5,5) / L E (6,5) G
board06 = ["_______",
           "_______",
           "___..._",
           "___._._",
           "....._ "[:6] + "_",
           "._____ "[:5] + "..",
           ".______"]
board06 = ["_______", "_______", "___..._", "___._._", "....._" + "_", ".____.G", ".______"]
S.append(("mystery_forest", "s06", mk("mystery_forest", "s06", board06, (0, 6), "N", R([6, 5]), W3P, 10),
          [("until", ("goal",), [("ifelse", ("blocked",), [("left",), ("if", ("blocked",), [("right",), ("right",)])], [("fwd",)])])], {}))
S.append(("mystery_forest", "s07", mk("mystery_forest", "s07", ["_________", ".*.**.*.G", "_________"], (0, 1), "E", CA() + R([8, 1]),
                                      [b for b in W3P if b != "repeat_until"], 7),
          [("repeat", 8, [("if", ("item",), [("interact",)]), ("fwd",)])], {}))
board08 = ["_______", "_......", "_.____.", "_.__GN.", "_.____.", "_...__.", "______."]
board08 = ["_______",
           "_......",
           "_.____.",
           "_.G___.",
           "_.N__..",
           "_.....".ljust(7, "_"),
           "______."]
# 08: 소포 들고 왼쪽 나선 → 목표 칸에서 앞의 반디(NPC)에게 전달
board08 = ["______.",
           "_.....",
           "_.___.",
           "_.N_..",
           "_.G___",
           "_....",
           "______"]
board08 = [r.ljust(7, "_") for r in ["......", ".____.", ".____.", ".G___.", ".N____", "......", "______"]]
S.append(("mystery_forest", "s08", mk("mystery_forest", "s08", ["_" + r[:-1] for r in board08], (6, 5), "W", [{"type": "deliver", "item": "package", "to_entity_id": "npc_1"}],
                                      W3P, 9),
          [("interact",), ("until", ("goal",), [("ifelse", ("blocked",), [("right",)], [("fwd",)])]), ("interact",)], {}))
board09 = ["_______", "_..*...", "_.____*", "_.__G_.", "_*__._.", "_.....*"[:0] + "_..*...", "______."]
board09 = ["_______",
           "_..*...",
           "_*____.",
           "_.__G_*",
           "_.__._.",
           "_..*...",
           "______."]
S.append(("mystery_forest", "s09", mk("mystery_forest", "s09", board09, (6, 6), "N", CA() + R([4, 3]), W3P, 10),
          [("until", ("goal",), [("ifelse", ("blocked",), [("left",)], [("ifelse", ("item",), [("interact",)], [("fwd",)])])])], {}))
board10 = ["_______", "___*.._", "___._*_", "**.*_._", "*____.G"[:0] + "._____." , ".______", "._____."]
board10 = ["_______",
           "___.*._",
           "___._._",
           "..*.__.",
           "*____.G",
           ".______",
           ".______"]
board10 = ["_______", "___.*._", "___._._", ".*.._" + "._", ".____*G"[:0] + "._____." , "*______", ".______"]
S.append(("mystery_forest", "s10", mk("mystery_forest", "s10",
                                      ["_______", "___.*._", "___._._", ".*.._._", ".____.G", "*______", ".______"][:7],
                                      (0, 6), "N", CA() + R([6, 4]), W3P, 14, kind="challenge"),
          [("until", ("goal",), [("if", ("item",), [("interact",)]),
                                 ("ifelse", ("blocked",), [("left",), ("if", ("blocked",), [("right",), ("right",)])], [("fwd",)])])], {}))

# ---------------- W4 space_adventure (일부) ----------------
W4P = W3P + ["function_define", "function_call"]
# s01 (v0.3): 함수 '부르기' 도입. 도킹 패드(높이 1) 위 포트 — 잠긴 시작 함수 f1 = {점프; 손; 점프}.
#   점프 블록은 팔레트에서 뺐다(GD §5.1-3 "도입 스테이지에서 대체 블록을 일부러 뺀다") → 패드에 오르는 길은 f1 부르기뿐.
#   function_define 도 팔레트에 없다(잠긴 시작 블록으로만 — s02에서 처음 팔레트에). par 8 = 잠긴 4 + 아이가 놓는 4.
W4S01P = [b for b in W3P if b != "jump"] + ["function_call"]
S.append(("space_adventure", "s01", mk("space_adventure", "s01", ["________", ".d..d.dG", "________"], (0, 1), "E",
                                      A() + R([7, 1]), W4S01P, 10, heights=["00000000", "01001010", "00000000"]),
          [("call", "f1"), ("fwd",), ("call", "f1"), ("call", "f1")],
          {"functions": [("f1", [("jump",), ("interact",), ("jump",)])], "locked_functions": True}))
S.append(("space_adventure", "s02", mk("space_adventure", "s02", ["__________", ".........G", "_d_dd__d__"], (0, 1), "E", A() + R([9, 1]), W4P, 17),
          [("fwd",), ("call", "f1"), ("fwd", 2), ("call", "f1"), ("fwd",), ("call", "f1"), ("fwd", 3), ("call", "f1"), ("fwd", 2)],
          {"functions": [("f1", [("right",), ("fwd",), ("interact",), ("back",), ("left",)])]}))


def spiral(lengths, turn, start_facing="N", spur_after=None):
    """나선 길. spur_after=k 이면 k번째(1부터) 구간 끝에서 곧장 한 칸 더 막다른 곁길을 둔다(벽 따라가기 풀이 막기)."""
    from boko_sim import DIRS, RIGHT, LEFT
    pos = (0, 0)
    f = start_facing
    cells = [pos]
    spur = None
    for i, L in enumerate(lengths):
        for _ in range(L):
            dx, dz = DIRS[f]
            pos = (pos[0] + dx, pos[1] + dz)
            cells.append(pos)
        if spur_after == i + 1:
            dx, dz = DIRS[f]
            spur = (pos[0] + dx, pos[1] + dz)
        f = RIGHT[f] if turn == "right" else LEFT[f]
    allc = cells + ([spur] if spur else [])
    xs = [c[0] for c in allc]; zs = [c[1] for c in allc]
    w = max(xs) - min(xs) + 1; d = max(zs) - min(zs) + 1
    grid = [["_"] * w for _ in range(d)]
    for c in allc:
        grid[c[1] - min(zs)][c[0] - min(xs)] = "."
    end = cells[-1]
    grid[end[1] - min(zs)][end[0] - min(xs)] = "G"
    return ["".join(r) for r in grid], (cells[0][0] - min(xs), cells[0][1] - min(zs)), [end[0] - min(xs), end[1] - min(zs)]


VP = W4P + ["variable_set", "variable_change", "value_number", "value_variable"]
# s05 (v0.3): 변수 도입 = 셈이 미리 만든 변수 '칸 수'(preset, 처음 1) + value_variable·variable_change(짝 2개).
#   variable_set 은 아직 팔레트에 없다(s06). value_number 는 숫자 칩(BD-3·BD-6 자동 채움, 안 셈).
S05P = W4P + ["variable_change", "value_number", "value_variable"]
b05, st05, g05 = spiral([1, 2, 3, 4, 5, 6, 7], "right", spur_after=5)
S.append(("space_adventure", "s05", mk("space_adventure", "s05", b05, st05, "N", R(g05), S05P, 7,
                                      preset_variables=[{"variable_id": "v1", "initial": 1}]),
          [("repeat", 7, [("fwd", ("var", "v1")), ("right",), ("change", "v1", 1)])], {}))
# s07 (v0.3): 빼기 도입. variable_change 를 팔레트에서 빼 '칸 수 ← 칸 수 − 1'로(새 블록 op_subtract 하나).
S07P = W4P + ["variable_set", "value_number", "value_variable", "op_add", "op_subtract"]
b07, st07, g07 = spiral([7, 6, 5, 4, 3, 2, 1], "left", "E", spur_after=1)
S.append(("space_adventure", "s07", mk("space_adventure", "s07", b07, st07, "E", R(g07), S07P, 10),
          [("set", "v1", 7), ("repeat", 7, [("fwd", ("var", "v1")), ("left",), ("set", "v1", ("sub", ("var", "v1"), 1))])], {"variables": ["v1"]}))

# ---- W3 보드 수정(경로 확인 후) ----
def _replace(mod, loc, entry):
    for i, e in enumerate(S):
        if e[0] == mod and e[1] == loc:
            S[i] = entry


_S3B = W3P[:7] + ["repeat_until", "sense_goal", "if", "sense_blocked"]
_replace("mystery_forest", "s02", ("mystery_forest", "s02", mk("mystery_forest", "s02",
         ["_______", "_______", "......_", ".____._", ".__G_._", ".__..._", ".______"], (0, 6), "N", R([3, 4]), _S3B, 8),
         [("until", ("goal",), [("if", ("blocked",), [("right",)]), ("fwd",)])], {}))
_replace("mystery_forest", "s04", ("mystery_forest", "s04", mk("mystery_forest", "s04",
         ["_______", "_______", "_......", "_.____.", "_._G__.", "_...__.", "______."], (6, 6), "N", R([3, 4]), W3P, 8),
         [("until", ("goal",), [("ifelse", ("blocked",), [("left",)], [("fwd",)])])], {}))
_replace("mystery_forest", "s06", ("mystery_forest", "s06", mk("mystery_forest", "s06",
         ["_______", "_______", "___..._", "___._._", "...._._", ".____.G", ".______"], (0, 6), "N", R([6, 5]), W3P, 10),   # par+0: 11이면 L1 풀이(11블록)가 들어온다 — Phase 5 보드 확장
         [("until", ("goal",), [("ifelse", ("blocked",), [("left",), ("if", ("blocked",), [("right",), ("right",)])], [("fwd",)])])], {}))
_replace("mystery_forest", "s08", ("mystery_forest", "s08", mk("mystery_forest", "s08",
         ["_______", "_______", "......_", ".__N._"[:0] + ".__N_._", ".__G_._", ".__..._", "p______"], (0, 6), "N",
         [{"type": "deliver", "item": "package", "to_entity_id": "npc_1"}, {"type": "reach", "cell": [3, 4]}], W3P, 10),
         [("interact",), ("until", ("goal",), [("ifelse", ("blocked",), [("right",)], [("fwd",)])]), ("interact",)], {}))
_replace("mystery_forest", "s09", ("mystery_forest", "s09", mk("mystery_forest", "s09",
         ["_______", "_..*...", "_*____.", "_.__G_*", "_.__._.", "_..*._.", "______."], (6, 6), "N", CA() + R([4, 3]), W3P, 11),
         [("until", ("goal",), [("ifelse", ("blocked",), [("left",)], [("ifelse", ("item",), [("interact",)], [("fwd",)])])])], {}))

# '앞 월드 전략' — 앞 월드까지의 블록만 쓰는 흔한 풀이. 팔레트에 블록이 다 있을 때만 시험한다.
W2_BLOCKS = set(L1) | {"repeat_times", "repeat_forever"}
W3_BLOCKS = W2_BLOCKS | {"repeat_until", "sense_goal", "if", "sense_blocked", "sense_item", "if_else"}
SHORTCUTS = {
    "mystery_forest": [
        ("계속{앞으로; 손}", [("forever", [("fwd",), ("interact",)])]),
        ("계속{앞으로}", [("forever", [("fwd",)])]),
    ],
    "space_adventure": [
        ("벽 따라가기(오른쪽, 만약)", [("until", ("goal",), [("if", ("blocked",), [("right",)]), ("fwd",)])]),
        ("벽 따라가기(왼쪽, 만약)", [("until", ("goal",), [("if", ("blocked",), [("left",)]), ("fwd",)])]),
        ("벽 따라가기(오른쪽, 만약-아니면)", [("until", ("goal",), [("ifelse", ("blocked",), [("right",)], [("fwd",)])])]),
        ("벽 따라가기(왼쪽, 만약-아니면)", [("until", ("goal",), [("ifelse", ("blocked",), [("left",)], [("fwd",)])])]),
        ("계속{앞으로; 손}", [("forever", [("fwd",), ("interact",)])]),
        ("도착까지{만약 아이템?{손}; 앞으로}", [("until", ("goal",), [("if", ("item",), [("interact",)]), ("fwd",)])]),
    ],
}
PREV_WORLD_BLOCKS = {"mystery_forest": W2_BLOCKS, "space_adventure": W3_BLOCKS}


def shortcut_check(mod, st):
    """앞 월드 전략 중 max_blocks 안에서 성공하는 것의 이름 목록(비면 ✅). 시험한 전략 수도 돌려준다."""
    from boko_sim import validate_program
    hits, tried = [], 0
    mb = st["palette"].get("max_blocks")
    for name, seq in SHORTCUTS.get(mod, []):
        prog = build2(seq)
        used = set()

        def walk(n):
            if isinstance(n, list):
                for x in n:
                    walk(x)
            elif isinstance(n, dict) and "block_id" in n:
                used.add(n["block_id"])
                for k in ("body", "then", "else", "condition"):
                    if k in n:
                        walk(n[k])
        walk(prog["main"])
        if not used <= set(st["palette"]["blocks"]) or not used <= PREV_WORLD_BLOCKS[mod]:
            continue
        tried += 1
        if validate_program(st, prog):
            continue
        r = Runner(st, prog).run()
        if r["success"] and (mb is None or r["blocks_used"] <= mb):
            hits.append(name)
    return hits, tried


if __name__ == "__main__":
    only = sys.argv[1:]
    out = []
    for mod, loc, st, seq, kw in S:
        if only and loc not in only and mod not in only:
            continue
        prog = build2(seq, **kw)
        r = Runner(st, prog).run()
        mb = st["palette"].get("max_blocks")
        l1 = copy.deepcopy(st)
        l1["palette"]["blocks"] = [b for b in st["palette"]["blocks"] if b in L1]
        t = time.time()
        seqc, _ = optimal(l1, max_steps=9, max_blocks=mb, limit_states=400000)
        from boko_sim import validate_program
        vi = validate_program(st, prog)
        hits, tried = shortcut_check(mod, st)
        slack = "-" if mb is None else ("ok" if (st.get("kind") == "challenge" or mb >= r["blocks_used"] + 2) else "LOW")
        line = "%-16s %s ok=%-5s fail=%-14s blocks=%-2d cmds=%-3d max=%s(+2:%s) valid=%s  L1-only<=max: %s  shortcuts %d tried, hits=%s (%.1fs)" % (
            mod, loc, r["success"], r["failure_code"], r["blocks_used"], r["commands_executed"], mb, slack, not vi,
            ("한도" if __import__("search").LAST_LIMITED else "없음") if seqc is None else str(seqc), tried, hits, time.time() - t)
        print(line, flush=True)
        out.append((mod, loc, r["success"], r["failure_code"], r["blocks_used"], r["commands_executed"], mb, seqc, st["board"]["size"]))
    import json
    json.dump(out, open("out/sketches.json", "w"))
