"""W4 별항구 스테이지 검증(P5-C4, Phase 5 — Python 기준선). 결과 = out/w4_verify.json + 표준 출력.

입력 = 모듈 데이터 그대로(`modules/space_adventure/stages/*.json`) — 게임과 같은 파일을 이 시뮬레이터(CODING_ENGINE §8 규칙의
Python 사본, boko_sim.py)로 돌려 제품 엔진(HeadlessRunner — tools/development/content/run_reference_solutions.gd)과 대조할
기준선을 만든다(`compare_baseline.py <엔진 결과> --baseline out/w4_verify.json`). 정식 검증은 GdUnit·모듈 검증기다.

하는 일:
 1. 기준 해답 실행(성공·실패 코드·블록·명령·별) + 프로그램 검증(팔레트·max_blocks·block_limits)
 2. 형식 규칙: 보드 가로·세로 3~12(GAME_DESIGN §4.2.1) · 높이 0~4 · 블록 레벨(s01~s08 ≤ L4, s09~ ≤ L5 — §5.1-5) ·
    새 블록 ≤ 2(2개면 사유 표 — §5.1-1, value_number는 숫자 칩이라 세지 않음) · 도전 아닌 스테이지 max_blocks ≥ par + 2(QD-7) ·
    힌트 1~3 · 3단계 공개 ≤ ⌊par/2⌋ · par = 3별 해답의 (블록, 명령)
 3. 개념 필수성(REQ-WORLD-016 · GAME_DESIGN §5.1-4 — 시험한 것만 주장):
    ① 순서 블록(L1)만: max_blocks 안 최적 풀이 탐색(search.optimal — 상태 수 한도)
    ② 앞 월드 전략(sketches.SHORTCUTS 'space_adventure')
    ③ 전수 탐색(w4_search): 그 스테이지의 '확인할 개념' 블록을 뺀 팔레트로 블록 n개 이하 모든 프로그램
       (가) 일반 — 리터럴 칸 1..8·횟수 2..8, n ≤ GENERAL_N (나) 감지 반복 가족 — 한 칸 이동·돌기·손·(점프)·반복·조건만, n ≤ 표
       (다) N번 반복 가족(감지가 팔레트에 없는 스테이지) — 앞으로 1..7·돌기·손·N번 반복(2..7), n ≤ REPEAT_N
    ④ 스테이지 전용 반례 후보(PROBES — 함수 없이 같은 묶음 · 다른 반복 · 다른 계산)
실행: cd docs/game-design/worlds/sim && PYTHONDONTWRITEBYTECODE=1 python3 w4_verify.py [--quick] [--only s11,s12]
  --quick = ③ 생략(결과 파일을 쓰지 않음) · --only = 그 스테이지만 다시 돌려 out/w4_verify.json의 그 스테이지 몫만 바꾼다
  (새 블록 검사는 앞 스테이지 팔레트가 필요해 --only에서도 전부 읽고, 실행·탐색만 고른 스테이지).
"""
import copy
import json
import os
import sys
import time

from boko_sim import Runner, stars, validate_program, count_blocks
from build2 import build2
from search import optimal
import search
from sketches import SHORTCUTS, PREV_WORLD_BLOCKS
from w4_search import search as enum_search

HERE = os.path.dirname(os.path.abspath(__file__))
STAGES_DIR = os.path.normpath(os.path.join(HERE, "../../../../modules/space_adventure/stages"))
BLOCKS_JSON = os.path.normpath(os.path.join(HERE, "../../../../core/data/blocks/blocks.json"))
L1 = ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact", "wait"]
GENERAL_N = 4
REPEAT_N = 5
FUNC = {"function_define", "function_call"}
VARS = {"variable_set", "variable_change", "value_variable", "value_number", "op_add", "op_subtract", "op_multiply"}
CMP = {"compare_equal", "compare_less", "compare_greater"}

# 스테이지 → (확인할 개념, 탐색에서 뺄 블록, 감지 반복 가족 n). 함수·변수 블록은 w4_search 문법에 없다(머리말).
CONCEPT = {
    "s01": ("함수 부르기", FUNC, 6),
    "s02": ("함수", FUNC, 6),
    "s03": ("함수", FUNC, 7),
    "s04": ("함수", FUNC, 7),
    "s05": ("변수(바꾸기)", VARS | FUNC, 7),
    "s06": ("변수 + 더하기(연료 계산)", VARS | FUNC, 8),
    "s07": ("변수 + 빼기", VARS | FUNC, 7),
    "s08": ("세는 변수 + 비교", VARS | CMP | FUNC, 7),
    "s09": ("비교(반복 끝내기) · 곱하기", VARS | CMP | FUNC, 7),
    "s10": ("그리고", VARS | CMP | FUNC | {"logic_and"}, 7),
    "s11": ("논리(또는 · 아니다)", VARS | CMP | FUNC | {"logic_or", "logic_not"}, 7),
    "s12": ("(최종 도전 — 필수성 주장 없음)", VARS | CMP | FUNC, 5),
}
TWO_NEW = {"s05", "s06", "s08", "s09", "s11"}   # 새 블록 2개 사유 — 월드 파일 §4 각 스테이지 설계 메모

# 스테이지 전용 반례 후보(build2 DSL). 성공하면 '필수성 깨짐'으로 보고한다.
PROBES = {
    "s03": [("함수 없이 같은 묶음 둘", [("repeat", 2, [("fwd", 2), ("right",), ("fwd",), ("interact",), ("back",), ("left",)]),
                                    ("left",), ("repeat", 3, [("fwd", 2), ("right",), ("fwd",), ("interact",), ("back",), ("left",)])]),
            ("겹친 반복(같은 횟수로 묶기)", [("repeat", 2, [("repeat", 2, [("fwd", 2), ("right",), ("fwd",), ("interact",), ("back",),
                                                                ("left",)]), ("left",)])]),
            ("막히면 돌기 + 묶음", [("repeat", 5, [("if", ("blocked",), [("left",)]), ("fwd", 2), ("right",), ("fwd",), ("interact",),
                                             ("back",), ("left",)])])],
    "s04": [("함수 없이 반복 셋", [("repeat", 5, [("if", ("item",), [("interact",)]), ("fwd",)]), ("left",),
                               ("repeat", 4, [("if", ("item",), [("interact",)]), ("fwd",)]), ("left",),
                               ("repeat", 3, [("if", ("item",), [("interact",)]), ("fwd",)])]),
            ("도착까지 줍고 막히면 왼쪽", [("until", ("goal",), [("if", ("item",), [("interact",)]), ("if", ("blocked",), [("left",)]),
                                                         ("fwd",)])])],
    "s06": [("연료 전지 없이 나선", [("repeat", 4, [("fwd", ("var", "v1")), ("right",), ("set", "v1", ("add", ("var", "v1"), 2))])]),
            ("벽 따라가기 + 연료", [("until", ("goal",), [("if", ("item",), [("interact",)]),
                                                     ("ifelse", ("blocked",), [("right",)], [("fwd",)])])]),
            ("전지 될 때까지 앞으로(전수 탐색이 찾은 반례 — 감지를 팔레트에서 뺌)",
             [("forever", [("interact",), ("until", ("item",), [("fwd",)]), ("right",)])])],
    "s08": [("끝까지 가서 돌아 한 칸(전수 탐색이 찾은 반례 — 막혔나?를 뺌)",
             [("until", ("blocked",), [("fwd",), ("interact",)]), ("left",), ("left",), ("fwd",)]),
            ("별 조각 될 때까지 함수 여섯 번", [("call", "f1")] * 6 + [("fwd",)])],
    "s09": [("계속 반복(목표 다 이루면 끝)", [("forever", [("repeat", 3, [("fwd", ("var", "v1")), ("interact",), ("right",)]),
                                                      ("set", "v1", ("mul", ("var", "v1"), 2))])]),
            ("더하기로 두 배(정보 — max_blocks 안 ★★, 곱하기는 ★★★에만 필요)", [("until", ("gt", ("var", "v1"), 4), [("repeat", 3, [("fwd", ("var", "v1")), ("interact",), ("right",)]),
                                                               ("set", "v1", ("add", ("var", "v1"), ("var", "v1")))]), ("back",)])],
    "s10": [("겹친 만약(만약 안 만약)", [("until", ("goal",), [("if", ("blocked",), [("if", ("item",), [("interact",), ("left",)])]),
                                                       ("jump",)])]),
            ("아이템만", [("until", ("goal",), [("if", ("item",), [("interact",), ("left",)]), ("jump",)])]),
            ("되풀이를 조건으로(아이템 아닐 때까지)", [("until", ("goal",), [("until", ("item",), [("jump",)]), ("interact",), ("left",)])])],
    "s11": [("늘 손", [("until", ("goal",), [("interact",), ("fwd",)])]),
            ("손 + 막히면 손(전수 탐색이 찾은 반례 — 쉬는 신호등으로 막음)",
             [("forever", [("fwd",), ("interact",), ("if", ("blocked",), [("interact",)])])]),
            ("자리 세어 손(묶음 셋 — 11블록)", [("repeat", 3, [("fwd",), ("interact",)]), ("fwd",),
                                        ("repeat", 4, [("fwd",), ("interact",)]), ("fwd",), ("fwd",), ("interact",), ("fwd",)]),
            ("한 칸 걸러 손(전수 탐색이 찾은 반례 — 손 칸의 홀짝을 섞음)", [("forever", [("fwd",), ("interact",), ("fwd",)])]),
            ("한 칸 걸러 손 + 막히면 손", [("forever", [("fwd",), ("interact",), ("fwd",), ("if", ("blocked",), [("interact",)])])]),
            ("세 칸 박자", [("forever", [("fwd",), ("interact",), ("fwd",), ("fwd",), ("if", ("blocked",), [("interact",)])])]),
            ("아니다 + 그리고(드모르간)", [("until", ("goal",), [("if", ("not", ("and", ("not", ("item",)), ("not", ("blocked",)))),
                                                               [("interact",)]), ("fwd",)])]),
            ("아이템 뒤 막힘(만약 둘)", [("until", ("goal",), [("if", ("item",), [("interact",)]), ("if", ("blocked",), [("interact",)]),
                                                        ("fwd",)])])],
}


PROBE_FUNCS = {("s08", "별 조각 될 때까지 함수 여섯 번"): [("f1", [("until", ("item",), [("fwd",)]), ("interact",)])]}


def load_levels():
    d = json.load(open(BLOCKS_JSON, encoding="utf-8"))
    return {b["block_id"]: b["level"] for b in d["blocks"]}


def main(quick=False, only=None):
    levels = load_levels()
    files = sorted(f for f in os.listdir(STAGES_DIR) if f.endswith(".json"))
    stages = [json.load(open(os.path.join(STAGES_DIR, f), encoding="utf-8")) for f in files]
    rows, checks, nec = [], [], []
    ok_all = [True]

    def check(loc, name, cond, detail=""):
        checks.append((loc, name, bool(cond), detail))
        if not cond:
            ok_all[0] = False

    # 앞 월드(W1~W3) 팔레트 = L1~L3 블록(GAME_DESIGN §5.2) — W4가 처음 내는 블록은 L4·L5와 value_number
    seen = {b for b, lv in levels.items() if lv <= 3}
    for st in stages:
        loc = st["stage_id"].split(".")[1]
        w, d = st["board"]["size"]
        pal = st["palette"]
        mb = pal.get("max_blocks")
        if only and loc not in only:
            seen.update(pal["blocks"])
            continue
        check(loc, "board 3..12 each side (GD §4.2.1)", 3 <= w <= 12 and 3 <= d <= 12, "%dx%d" % (w, d))
        hs = st["board"].get("heights") or []
        hv = [int(c) for r in hs for c in r] or [0]
        check(loc, "heights 0..4", 0 <= min(hv) and max(hv) <= 4, "%d..%d" % (min(hv), max(hv)))
        cap = 4 if int(loc[1:]) <= 8 else 5
        check(loc, "palette level <= L%d (GD §5.1-5)" % cap, all(levels[b] <= cap for b in pal["blocks"]),
              str([b for b in pal["blocks"] if levels[b] > cap]))
        new = [b for b in pal["blocks"] if b not in seen and b != "value_number"]
        seen.update(pal["blocks"])
        check(loc, "new blocks <= 1 (2 with reason)", len(new) <= 1 or (len(new) == 2 and loc in TWO_NEW), str(new))
        check(loc, "2-new reason only where 2 new", loc not in TWO_NEW or len(new) == 2, str(new))
        if st.get("kind") != "challenge" and mb is not None:
            check(loc, "max_blocks >= par + 2 (QD-7)", mb >= st["par"]["blocks"] + 2, "%s >= %d+2" % (mb, st["par"]["blocks"]))
        hl = [h["level"] for h in st["hints"]]
        check(loc, "hints 1..3", hl == [1, 2, 3])
        rv = st["hints"][-1].get("reveal_solution_prefix", 0)
        check(loc, "reveal <= floor(par/2)", rv <= st["par"]["blocks"] // 2, "%d <= %d" % (rv, st["par"]["blocks"] // 2))
        for h in st["hints"]:
            for b in h.get("highlight_blocks", []):
                check(loc, "hint block in palette", b in pal["blocks"], b)
            for c in h.get("highlight_cells", []):
                check(loc, "hint cell in board", 0 <= c[0] < w and 0 <= c[1] < d, str(c))
        three = [s for s in st["reference_solutions"] if s["expect"]["success"] and s["expect"].get("stars") == 3]
        check(loc, ">=1 solution success & 3 stars", bool(three))
        lim = (st.get("execution_limits") or {}).get("max_commands", 300)
        for s in st["reference_solutions"]:
            vi = validate_program(st, s["program"])
            check(loc, "program valid (%s)" % s["solution_id"], not vi, "; ".join(vi))
            r = Runner(st, s["program"], max_commands=lim).run()
            sv = stars(st, r)
            e = s["expect"]
            if e["success"]:
                match = r["success"] and sv == e.get("stars") and r["blocks_used"] == e.get("blocks_used") and \
                    r["commands_executed"] == e.get("commands_executed")
            else:
                match = (not r["success"]) and r["failure_code"] == e.get("failure_code")
            if not match:
                ok_all[0] = False
            rows.append(dict(stage=loc, solution=s["solution_id"], expect=e, success=r["success"], failure=r["failure_code"],
                             blocks=r["blocks_used"], commands=r["commands_executed"], stars=sv, warnings=len(r["warnings"]),
                             final=list(r["final_cell"]), match=match))
        if three:
            check(loc, "par == a 3-star solution", any((s["expect"]["blocks_used"], s["expect"]["commands_executed"]) ==
                                                       (st["par"]["blocks"], st["par"]["commands"]) for s in three))
        # ---- 개념 필수성 ----
        concept, drop, fam_n = CONCEPT[loc]
        item = dict(stage=loc, concept=concept, max_blocks=mb)
        l1 = copy.deepcopy(st)
        l1["palette"]["blocks"] = [b for b in pal["blocks"] if b in L1]
        t = time.time()
        cost, _p = optimal(l1, max_steps=9, max_blocks=mb or 30, limit_states=300000)
        item["l1_only"] = "없음" if cost is None and not search.LAST_LIMITED else (
            "한도(상태 30만)" if cost is None else "풀림 %s" % (cost,))
        item["l1_seconds"] = round(time.time() - t, 1)
        if st.get("kind") != "challenge":
            check(loc, "L1-only not solvable within max_blocks", cost is None, item["l1_only"])
        hits = []
        for name, seq in SHORTCUTS.get("space_adventure", []):
            p = build2(seq)
            if validate_program(st, p):
                continue
            r = Runner(st, p, max_commands=lim).run()
            if r["success"]:
                hits.append(name)
        item["shortcuts"] = hits
        check(loc, "previous-world shortcuts fail", not hits, str(hits))
        ph = []
        pres = pal.get("preset_variables") or []
        for name, seq in PROBES.get(loc, []):
            p = build2(seq, functions=PROBE_FUNCS.get((loc, name)))
            p["variables"] = [dict(v) for v in pres]
            vi = validate_program(st, p)
            r = Runner(st, p, max_commands=lim).run()
            ph.append(dict(name=name, valid=not vi, invalid=vi, success=r["success"], failure=r["failure_code"],
                           blocks=count_blocks(p)))
            if loc != "s12" and not name.endswith("필요)"):
                check(loc, "probe fails or is invalid: %s" % name, vi or not r["success"], "%s %s" % (r["failure_code"], vi))
        item["probes"] = ph
        if not quick:
            base = [b for b in pal["blocks"] if b not in drop]
            flat = not hs or max(hv) == 0
            gen_blocks = [b for b in base if not (flat and b == "jump") and b != "wait"]
            g = enum_search(st, gen_blocks, GENERAL_N, max_steps=min(8, max(w, d) - 1), max_count=8, time_budget=900,
                            variables=[dict(v) for v in pres])
            fam_blocks = [b for b in gen_blocks if b not in ("move_backward", "repeat_times")]
            f = enum_search(st, fam_blocks, fam_n, max_steps=1, max_count=2, time_budget=900,
                            variables=[dict(v) for v in pres])
            sensing = any(b in pal["blocks"] for b in ("sense_blocked", "sense_item", "sense_goal"))
            if not sensing:
                rb = [b for b in ("move_forward", "turn_left", "turn_right", "interact", "repeat_times") if b in pal["blocks"]]
                rp = enum_search(st, rb, REPEAT_N, max_steps=7, max_count=7, time_budget=900,
                                 variables=[dict(v) for v in pres])
                item["repeat_family"] = dict(n=rp["n_done"], tried=rp["tried"],
                                             hits=[(h["blocks"], h["commands"]) for h in rp["hits"]],
                                             seconds=rp["seconds"], complete=rp["complete"])
                if loc != "s12":
                    check(loc, "exhaustive (repeat family n<=%d) without concept: none" % rp["n_done"], not rp["hits"],
                          str(item["repeat_family"]["hits"]))
            item["general"] = dict(n=g["n_done"], tried=g["tried"], hits=[(h["blocks"], h["commands"]) for h in g["hits"]],
                                   seconds=g["seconds"], complete=g["complete"])
            item["family"] = dict(n=f["n_done"], tried=f["tried"], hits=[(h["blocks"], h["commands"]) for h in f["hits"]],
                                  seconds=f["seconds"], complete=f["complete"])
            if loc != "s12":
                check(loc, "exhaustive (general n<=%d) without concept: none" % g["n_done"], not g["hits"], str(item["general"]["hits"]))
                check(loc, "exhaustive (sensing family n<=%d) without concept: none" % f["n_done"], not f["hits"],
                      str(item["family"]["hits"]))
        nec.append(item)
        print("%s %-26s L1=%s shortcuts=%s probes=%s %s %s" % (
            loc, concept, item["l1_only"], hits, [(x["name"], x["success"]) for x in ph],
            "general=%s" % item.get("general", "-"), "family=%s" % item.get("family", "-")), flush=True)
    out = dict(rows=rows, checks=checks, necessity=nec, ok=ok_all[0])
    os.makedirs(os.path.join(HERE, "out"), exist_ok=True)
    if only and not quick:
        old = json.load(open(os.path.join(HERE, "out/w4_verify.json"), encoding="utf-8"))
        keep = lambda xs, key: [x for x in xs if key(x) not in only]
        out = dict(rows=sorted(keep(old["rows"], lambda r: r["stage"]) + rows, key=lambda r: r["stage"]),
                   checks=sorted(keep(old["checks"], lambda c: c[0]) + checks, key=lambda c: c[0]),
                   necessity=sorted(keep(old["necessity"], lambda n: n["stage"]) + nec, key=lambda n: n["stage"]))
        out["ok"] = all(c[2] for c in out["checks"]) and all(r["match"] for r in out["rows"])
        ok_all[0] = out["ok"]
    if not quick:
        json.dump(out, open(os.path.join(HERE, "out/w4_verify.json"), "w"), ensure_ascii=False, indent=1)
    for r in rows:
        print("%-4s %-16s %-5s %-14s b=%-2d c=%-3d *%d warn=%d %s" % (r["stage"], r["solution"], r["success"], r["failure"],
                                                                     r["blocks"], r["commands"], r["stars"], r["warnings"],
                                                                     "MATCH" if r["match"] else "MISMATCH"))
    bad = [c for c in checks if not c[2]]
    print("solutions:", len(rows), "mismatch:", sum(1 for r in rows if not r["match"]))
    print("checks:", len(checks), "failed:", len(bad))
    for c in bad:
        print("  FAIL", c)
    print("ALL OK" if ok_all[0] else "SOME FAILED")
    return 0 if ok_all[0] else 1


if __name__ == "__main__":
    sel = None
    if "--only" in sys.argv:
        sel = set(sys.argv[sys.argv.index("--only") + 1].split(","))
    sys.exit(main("--quick" in sys.argv, sel))
