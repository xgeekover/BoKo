"""W1 기준 해답 검증 (Phase 0 임시). 결과를 out/verify.json 과 표준 출력으로 낸다.

v0.3(2026-11-28 수정 라운드 1, F2):
- par 최적성 탐색은 palette.input_limits(DATA_MODEL §7.6)를 따른다 — x_input_limits 없음(R1-002).
- 모든 기준 해답이 프로그램 검증(팔레트·max_blocks·block_limits·input_limits 리터럴)을 통과하는지 본다.
- 구름 발판 규칙은 확정 엄격 해석 하나(DATA_MODEL §6.3 TP-3) — v0.2의 "두 해석 결과 동일" 검사는 뺐다.
- D-031 감지 시점(tick + 1, TP-5) 자체 검사: s10 보드에서 sense_blocked 결과 = 바로 다음 move_forward 결과.
- s01·s02 on_goals_met(R2-012), 튜토리얼 키 영역(DM §3.2, R1-007), 새 블록 수(QD-7), max_blocks ≥ par + 2(QD-7).
"""
import copy
import json
import os
import re
import sys

import boko_sim
from boko_sim import Runner, Sim, stars, count_blocks, StageError, validate_input_limits, validate_program
from search import optimal
from w1_stages import STAGES, L1_ALL, NEW_BLOCKS_REASON

LEVEL = {b: 1 for b in L1_ALL}
os.makedirs("out", exist_ok=True)

rows = []
checks = []
ok_all = True


def check(stage_id, name, cond, detail=""):
    global ok_all
    checks.append((stage_id, name, bool(cond), detail))
    if not cond:
        ok_all = False


seen_blocks = set()
for st in STAGES:
    sid = st["stage_id"]
    loc = sid.split(".")[1]
    # --- 형식 검사(스키마 일부) ---
    try:
        sim = Sim(st)
        check(loc, "board/entities/start valid", True)
    except StageError as ex:
        check(loc, "board/entities/start valid", False, str(ex))
        continue
    w, d = st["board"]["size"]
    check(loc, "W1 board <= 8x8", w <= 8 and d <= 8, f"{w}x{d}")
    check(loc, "palette L1 only", all(LEVEL.get(b) == 1 for b in st["palette"]["blocks"]))
    new = [b for b in st["palette"]["blocks"] if b not in seen_blocks]
    seen_blocks.update(st["palette"]["blocks"])
    check(loc, "new palette blocks <= 1 (2 only with recorded reason, QD-7)",
          len(new) <= 1 or (len(new) == 2 and loc in NEW_BLOCKS_REASON), str(new))
    iss = validate_input_limits(st)
    check(loc, "palette.input_limits valid (DM §7.6)", not iss, "; ".join(iss))
    check(loc, "no x_ fields (DM R-4)", not any(k.startswith("x_") for k in st), str([k for k in st if k.startswith("x_")]))
    check(loc, "goals.evaluate explicit", "evaluate" in st["goals"])
    if loc in ("s01", "s02"):
        check(loc, "tutorial stage judged on_goals_met (R2-012)", st["goals"]["evaluate"] == "on_goals_met")
    for t in st.get("tutorial") or []:
        check(loc, "tutorial key area <module>.tutorial.<stage>.<n> (DM §3.2)",
              re.fullmatch(r"adventure_island\.tutorial\.%s\.[0-9]+" % loc, t["text_key"]) is not None, t["text_key"])
    hl = [h["level"] for h in st["hints"]]
    check(loc, "hints 1..3", hl == [1, 2, 3])
    rv = st["hints"][2].get("reveal_solution_prefix", 0)
    check(loc, "reveal <= floor(par/2)", rv <= st["par"]["blocks"] // 2, f"{rv} <= {st['par']['blocks']//2}")
    for h in st["hints"]:
        for b in h.get("highlight_blocks", []):
            check(loc, "hint block in palette", b in st["palette"]["blocks"], b)
        for c in h.get("highlight_cells", []):
            check(loc, "hint cell in board", 0 <= c[0] < w and 0 <= c[1] < d, str(c))
    mb = st["palette"].get("max_blocks")
    if mb is not None:
        check(loc, "max_blocks >= par + 2 (QD-7)", mb >= st["par"]["blocks"] + 2, f"{mb} >= {st['par']['blocks']}+2")
    if st.get("starter_program"):
        check(loc, "starter_program valid", not validate_program(st, st["starter_program"]),
              "; ".join(validate_program(st, st["starter_program"])))
    sols = st["reference_solutions"]
    check(loc, ">=1 solution success&3stars", any(s["expect"]["success"] and s["expect"].get("stars") == 3 for s in sols))
    # --- 해답 실행 ---
    for s in sols:
        vi = validate_program(st, s["program"])
        check(loc, "program valid: palette/max_blocks/block_limits/input_limits (" + s["solution_id"] + ")", not vi, "; ".join(vi))
        r = Runner(st, s["program"]).run()
        lim = st.get("execution_limits", {}).get("max_commands", 300)
        if s["expect"]["success"]:
            check(loc, "commands within stage max_commands", r["commands_executed"] <= lim, f"{r['commands_executed']}<={lim}")
        stv = stars(st, r)
        e = s["expect"]
        match = (r["success"] == e["success"])
        if e["success"]:
            match = match and stv == e["stars"] and r["blocks_used"] == e["blocks_used"] and \
                r["commands_executed"] == e["commands_executed"]
            if mb is not None:
                match = match and r["blocks_used"] <= mb
        else:
            match = match and r["failure_code"] == e["failure_code"]
        if not match:
            ok_all = False
        if s["solution_id"] == "par":
            coin_ids = [x["id"] for x in st["entities"] if x["type"] == "coin"]
            coins_all = all(c in r["coins"] for c in coin_ids)
            check(loc, "all coins on par path", coins_all, str(r["coins"]))
        rows.append(dict(stage=loc, solution=s["solution_id"], expect=e, success=r["success"],
                         failure=r["failure_code"], blocks=r["blocks_used"], commands=r["commands_executed"],
                         stars=stv, warnings=len(r["warnings"]), final=list(r["final_cell"]), match=match))
    # --- par 최적성 (steps 범위 = 1..9 ∩ palette.input_limits) ---
    cost, prog = optimal(st, max_steps=9, max_blocks=st["par"]["blocks"] + 1, limit_states=3000000)
    par = (st["par"]["blocks"], st["par"]["commands"])
    lim = st["palette"].get("input_limits", {}).get("move_forward.steps")
    cap = "%d~%d (input_limits)" % (lim["min"], lim["max"]) if lim else "1~9"
    check(loc, "par == lexicographic optimum", cost == par, f"opt={cost} par={par} (steps {cap})")
    for rr in rows:
        if rr["stage"] == loc and rr["solution"] == "par":
            rr["opt"] = list(cost) if cost else None
            rr["opt_prog"] = prog
            rr["steps_cap"] = cap

# s10: wait 없이는 par 안에 풀 수 없음
s10 = [s for s in STAGES if s["stage_id"].endswith("s10")][0]
nw = copy.deepcopy(s10)
nw["palette"]["blocks"] = [b for b in nw["palette"]["blocks"] if b != "wait"]
c2, p2 = optimal(nw, max_steps=9, max_blocks=9, limit_states=3000000)
check("s10", "no-wait impossible within 9 blocks", c2 is None, str(c2))

# D-031 / DATA_MODEL §6.3 TP-5 자체 검사: sense_blocked(tick+1 기준) == 바로 다음 move_forward 가 제대로 한 칸 못 감
mism = []
for cell, facing in (((1, 1), "E"), ((4, 1), "E"), ((3, 1), "W"), ((0, 1), "E")):
    for t in range(0, 12):
        sim = Sim(s10)
        sim.cell, sim.facing, sim.tick = cell, facing, t
        if sim.entity_at(cell) is not None:
            continue
        said = sim.sense("blocked")
        s2 = copy.deepcopy(sim)
        status = s2.apply("move", "forward")
        moved_ok = status == "ok" and not s2.failure
        if said == moved_ok:
            mism.append((cell, facing, t, said, status))
check("s10", "D-031 sense_blocked(tick+1) agrees with next move_forward (48 cases)", not mism, str(mism))

json.dump(dict(rows=rows, checks=checks, ok=ok_all), open("out/verify.json", "w"), ensure_ascii=False, indent=1)
for r in rows:
    print("%-4s %-18s %-5s %-14s b=%-2d c=%-2d ★%d warn=%d %s opt=%s" % (
        r["stage"], r["solution"], r["success"], r["failure"], r["blocks"], r["commands"], r["stars"],
        r["warnings"], "MATCH" if r["match"] else "MISMATCH", r.get("opt")))
bad = [c for c in checks if not c[2]]
nm = sum(1 for r in rows if not r["match"])
print("solutions:", len(rows), "mismatch:", nm)
print("checks:", len(checks), "failed:", len(bad))
for c in bad:
    print("  FAIL", c)
print("ALL OK" if ok_all else "SOME FAILED")
sys.exit(0 if ok_all else 1)
