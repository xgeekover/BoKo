#!/usr/bin/env python3
"""변수 가족 탐색(P6-C — W4 s12 다시 만들기). concept_search.py가 열거하지 않는 **변수 블록을 쓰는 반례 가족**을 정확 실행으로 본다.

concept_search.py(P5-C5)는 관찰 동치 의미 탐색이라 변수·계산 블록을 열거하지 않는다(`unsearched=`). W4 s12처럼 기준 해답이
변수(줄어드는 칸 수)를 쓰는 스테이지에서는 "논리 없이 · 함수 없이 풀리는가"의 반례가 변수를 쓸 수 있다(P5 반례
`v ← 6; 반복5{반복(v){앞으로; 손}; 오른쪽; v ← v − 1}` 10블록). 이 도구는 그 꼴을 **가족**으로 정의해 판정 모형
(Phase 0 시뮬레이터 boko_sim — concept_search.py와 같은 모형)으로 정확 실행한다. 찾은 것은 `--emit-stage`로 제품 엔진 재확인.

가족(스테이지 par 기준 해답의 꼴을 틀로 쓴다 — par = 함수 f1 = {반복(v){칸 몸체}; v 바꾸기} · main = 변수 정하기 + f1 부르기 묶음):
  A   칸 몸체 가족: par의 main 그대로 · f1의 `반복(v){…}` 몸체를 문법 안의 **모든 목록 B**(크기 ≤ --body-max · 손 ≥ 1 ·
      손·만약은 block_limits 안 · 반복 2/3번 겹침 · 앞으로 1/2)로 바꾼다. "모든 칸 손 · 두 번 누르기 · 한 감지 손 · 옆을 보고 손"이 여기 든다.
  A1  한 고리 가족(함수 없이): `v ← a0; 반복 n{반복(v){B}; T; v += d}` — B = A와 같은 목록(크기 ≤ --loop-body-max) ·
      a0 1..9 · n 4..6 · d ±1 · T = 없음/왼쪽/오른쪽. P5 반례 `v ← 6; 반복5{반복(v){앞으로; 손}; 오른쪽; v += −1}` 꼴.
  B   덩어리 일정 가족: f1 = 손을 한 번 쓰는 짧은 몸체(f1_family — 걷기 v칸 → 손 · 손 → 걷기 · 칸마다 손 · 칸마다 한 감지 손 …)를
      고정하고, main을 **토큰 차례(부르기 · 돌기 · 앞으로 k · 점프 · v ← c · v += ±1 · 반복 c{부르기 [· 돌기 · v += ±1]})의 모든 줄**로
      블록 수 차례 최단 경로(다익스트라 — 상태 = 보드 × v × 명령 수)로 본다. 몸체마다 시간을 나눠 `total_blocks_done`
      (그 블록 수까지 모든 토큰 줄을 다 봄 — 몸체들 중 최소)을 적는다. "손 칸만 골라 걸음 수를 정해 손" 꼴이 여기 든다.
  C   돌기 셈 가족(함수 없이 — 한 고리에서 돌기 방향을 셈으로): `v ← a0; 반복 n{반복(e1){B}; 반복(e2){오른쪽|왼쪽}; v += d}`,
      B = par 칸 몸체(그 문법에 있으면) + A와 같은 목록(≤ --loop-body-max) · e1·e2 = 숫자 0..4 또는 v의 식(연산 ≤ --expr-ops) ·
      n 5..6 · d ±1 · a0 1..9.

쓰임: python3 -I tools/development/content/variable_family_search.py --stage <s.json> --without <b1,b2,…> [--family A,A1,B,C]
        [--body-max 5] [--loop-body-max 4] [--expr-ops 2] [--time-s 900(가족마다)] [--emit-stage <폴더>] [--json <파일>]
출력: 가족마다 `VFAM <가족> tried=<n> found=<k> min_blocks=<b|-> <범위> budget_hit=<참|거짓>` · 찾으면 `VFAM_PROGRAM <가족> blocks=<b> stars=<s> text=<…>` ·
  끝 줄 `VARIABLE_FAMILY RESULT: FOUND|NONE|INCOMPLETE stage=<id> without=<…> families=<…> found=<n> time_s=<t>` →
  종료 0 NONE · 1 FOUND · 3 INCOMPLETE(어느 가족이든 시간 상한) · 2 사용법. NONE = "그 가족 문법 안에서 없음"(가족 밖은 보지 않았다).
판정 모형 = boko_sim(제품 엔진과 무작위 2,100개 끝 상태 대조 — PHASE5_NOTES_C5) · 찾은 것은 `--emit-stage` 스테이지로
  tools/development/content/run_reference_solutions.gd(제품 엔진)에서 다시 확인한다.
"""
from __future__ import annotations

import argparse
import copy
import heapq
import itertools
import json
import os
import sys
import time

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "docs", "game-design", "worlds", "sim"))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import boko_sim as bs  # noqa: E402
import concept_search as cs  # noqa: E402

LOGIC = ("logic_and", "logic_or", "logic_not")
FUNC = ("function_define", "function_call")
SENSE = ("sense_item", "sense_blocked", "sense_goal")


class Budget:
    def __init__(self, seconds):
        self.t0 = time.time()
        self.seconds = seconds
        self.hit = False

    def over(self):
        if time.time() - self.t0 > self.seconds:
            self.hit = True
        return self.hit


# ------------------------------------------------------------------ 문법(뺀 블록 반영)
class Grammar:
    def __init__(self, stage, without):
        pal = stage.get("palette") or {}
        self.blocks = set(b for b in pal.get("blocks", []) if b not in without)
        self.limits = dict(pal.get("block_limits") or {})
        self.max_blocks = pal.get("max_blocks") or 99
        self.has = lambda b: b in self.blocks
        self.simple = [b for b in ("move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact")
                       if self.has(b)]
        self.sensors = [s for s in SENSE if self.has(s)]
        self.cond_atoms = [(s,) for s in self.sensors]
        if any(self.has(b) for b in LOGIC):
            atoms = list(self.cond_atoms)
            if self.has("logic_not"):
                self.cond_atoms += [("logic_not", a) for a in atoms]
            for op in ("logic_and", "logic_or"):
                if self.has(op):
                    self.cond_atoms += [(op, a, b) for a, b in itertools.combinations(atoms, 2)]
                    if self.has("logic_not"):
                        self.cond_atoms += [(op, ("logic_not", a), b) for a in atoms for b in atoms if a != b]
                        self.cond_atoms += [(op, a, ("logic_not", b)) for a in atoms for b in atoms if a != b]

    def limit(self, b):
        return self.limits.get(b, 99)


def stmt_blocks(s):
    """문장 꼴의 블록 수(value_number 0 — boko_sim.count_blocks와 같은 규칙)."""
    if isinstance(s, int):
        return 0
    b = s[0]
    if b in ("move_forward", "move_backward"):
        return 1 + expr_blocks(s[1])
    if b in ("turn_left", "turn_right", "jump", "interact", "wait", "function_call"):
        return 1
    if b == "repeat_times":
        return 1 + expr_blocks(s[1]) + sum(stmt_blocks(x) for x in s[2])
    if b == "repeat_forever":
        return 1 + sum(stmt_blocks(x) for x in s[1])
    if b in ("if", "repeat_until"):
        return 1 + expr_blocks(s[1]) + sum(stmt_blocks(x) for x in s[2])
    if b in ("variable_set", "variable_change"):
        return 1 + expr_blocks(s[2])
    raise ValueError(b)


def expr_blocks(e):
    if isinstance(e, int):
        return 0
    b = e[0]
    if b in SENSE or b == "value_variable":
        return 1
    if b == "logic_not":
        return 1 + expr_blocks(e[1])
    return 1 + expr_blocks(e[1]) + expr_blocks(e[2])


def count_block(lst, block_id):
    n = 0
    for s in lst:
        if isinstance(s, tuple):
            if s[0] == block_id:
                n += 1
            for part in s[1:]:
                if isinstance(part, list):
                    n += count_block(part, block_id)
    return n


def text(lst):
    """사람이 읽는 한 줄 — concept_search.ast_text + 변수 문장·변수 식."""
    def e(x):
        if isinstance(x, int):
            return str(x)
        if x[0] == "value_variable":
            return x[1]
        if x[0] in ("op_add", "op_subtract", "op_multiply"):
            return "(%s %s %s)" % (e(x[1]), {"op_add": "+", "op_subtract": "−", "op_multiply": "×"}[x[0]], e(x[2]))
        return cs.ast_text([("if", x, [])])[2:-2]

    def t(s):
        b = s[0]
        if b == "variable_set":
            return "%s ← %s" % (s[1], e(s[2]))
        if b == "variable_change":
            return "%s += %s" % (s[1], e(s[2]))
        if b == "function_call":
            return "부르기"
        if b in ("move_forward", "move_backward") and not isinstance(s[1], int):
            return "%s(%s)" % ("앞으로" if b == "move_forward" else "뒤로", e(s[1]))
        if b == "repeat_times":
            return "반복%s{%s}" % (e(s[1]), "; ".join(t(x) for x in s[2]))
        if b == "if":
            return "만약%s{%s}" % (cs.ast_text([("if", s[1], [])])[2:-2], "; ".join(t(x) for x in s[2]))
        return cs.ast_text([s])
    return "; ".join(t(x) for x in lst)


# ------------------------------------------------------------------ 가족 A: 칸 몸체
def body_lists(g, max_size):
    """손 ≤ 1 · 만약 ≤ 1인 모든 목록(크기 = 블록 수 ≤ max_size). 반복 횟수 2..3(칸 몸체 안 — 두 번·세 번 누르기 가족)."""
    simple = [(b, 1) if b in ("move_forward", "move_backward") else (b,) for b in g.simple]
    if g.has("move_forward"):
        simple.append(("move_forward", 2))
    stmts_by_size = {1: list(simple)}

    def lists_of(size, inner_ok=True):
        out = []
        for first_size in range(1, size + 1):
            for s in stmts(first_size, inner_ok):
                if first_size == size:
                    out.append([s])
                else:
                    for rest in lists_of(size - first_size, inner_ok):
                        out.append([s] + rest)
        return out

    cache = {}

    def stmts(size, inner_ok=True):
        key = (size, inner_ok)
        if key in cache:
            return cache[key]
        out = list(stmts_by_size.get(size, [])) if size == 1 else []
        if inner_ok and size >= 2:
            if g.has("if"):
                for c in g.cond_atoms:
                    cb = expr_blocks(c)
                    if 1 + cb < size:
                        for body in lists_of(size - 1 - cb, False):
                            out.append(("if", c, body))
            if g.has("repeat_times"):
                for k in (2, 3):
                    for body in lists_of(size - 1, False):
                        out.append(("repeat_times", k, body))
        cache[key] = out
        return out

    seen = set()
    for size in range(1, max_size + 1):
        for lst in lists_of(size):
            if count_block(lst, "interact") > g.limit("interact") or count_block(lst, "if") > g.limit("if"):
                continue
            if count_block(lst, "interact") == 0:
                continue                                  # 손이 없는 몸체는 보석·스위치에 닿지 못한다(손은 다른 곳에 없음)
            k = repr(lst)
            if k not in seen:
                seen.add(k)
                yield size, lst


def par_template(stage):
    """par 기준 해답 → (main 꼴, f1 꼴, 칸 몸체 자리). par가 함수 하나 + `반복(v){…}` 꼴이 아니면 None."""
    sol = next((r for r in stage.get("reference_solutions", []) if r.get("solution_id") == "par"), None)
    if sol is None:
        return None
    prog = sol["program"]
    funcs = prog.get("functions", [])
    if len(funcs) != 1:
        return None
    return {"program": prog, "fid": funcs[0]["params"]["function_id"],
            "var": (prog.get("variables") or [{}])[0].get("variable_id")}


def node_ast(n):
    """boko.program 노드 → 문장 꼴(이 도구가 다루는 블록만)."""
    b = n["block_id"]
    p = n.get("params", {})

    def ex(e):
        if isinstance(e, dict):
            eb = e["block_id"]
            if eb == "value_number":
                return e["params"]["value"]
            if eb == "value_variable":
                return ("value_variable", e["params"]["variable_id"])
            if eb in SENSE:
                return (eb,)
            if eb == "logic_not":
                return (eb, ex(e["operand"]))
            return (eb, ex(e["left"]), ex(e["right"]))
        return e
    if b in ("move_forward", "move_backward"):
        return (b, ex(p.get("steps", 1)))
    if b in ("turn_left", "turn_right", "jump", "interact", "wait"):
        return (b,)
    if b == "repeat_times":
        return (b, ex(p.get("count")), [node_ast(x) for x in n.get("body", [])])
    if b == "if":
        return (b, ex(n["condition"]), [node_ast(x) for x in n.get("then", [])])
    if b == "function_call":
        return (b, p["function_id"])
    if b in ("variable_set", "variable_change"):
        return (b, p["variable_id"], ex(n["value"]))
    raise ValueError(b)


def run_prog(stage, main, funcs, var, init=0):
    prog = cs.to_program(main, funcs, stage, [(var, init)] if var else None)
    if bs.validate_program(stage, prog):
        return None, prog
    lim = (stage.get("execution_limits") or {}).get("max_commands", 300)
    r = bs.Runner(stage, prog, max_commands=lim).run()
    r["stars"] = bs.stars(stage, r)
    return r, prog


def _a_parts(tpl):
    prog = tpl["program"]
    main0 = [node_ast(x) for x in prog["main"]]
    f0 = [node_ast(x) for x in prog["functions"][0]["body"]]
    # f1 = {반복(v){칸 몸체}; v 바꾸기} 꼴만 틀로 쓴다
    loop_i = next(i for i, s in enumerate(f0) if s[0] == "repeat_times" and isinstance(s[1], tuple))
    return main0, f0, loop_i


def _try(stage, g, var, tag, main, funcs, hits):
    if sum(stmt_blocks(s) for s in main) + sum(1 + sum(stmt_blocks(x) for x in fb) for fb in (funcs or {}).values()) > g.max_blocks:
        return False
    if count_block(main + [x for fb in (funcs or {}).values() for x in fb], "if") > g.limit("if"):
        return False
    r, p = run_prog(stage, main, funcs, var)
    if r and r["success"]:
        txt = text(main) + ((" / f1 = " + text(list(funcs.values())[0])) if funcs else "")
        hits.append((r["blocks_used"], r["stars"], tag, txt, p))
        return True
    return False


def family_a(stage, g, tpl, a, budget, report):
    """A: par의 main 그대로 · f1의 `반복(v){칸 몸체}` 몸체만 바꾼다(함수 · 변수 그대로, 칸 몸체 = 문법 안 모든 목록 ≤ body_max)."""
    var, fid = tpl["var"], tpl["fid"]
    main0, f0, loop_i = _a_parts(tpl)
    tried, hits, size_done = 0, [], 0
    if not (g.has("function_define") and g.has("function_call")):
        report("A", 0, 0, None, [], "skipped=no_functions")
        return []
    cur = 0
    for size, body in body_lists(g, a.body_max):
        if budget.over():
            break
        if size != cur:
            size_done, cur = cur, size
        f1 = copy.deepcopy(f0)
        f1[loop_i] = ("repeat_times", f1[loop_i][1], body)
        tried += 1
        _try(stage, g, var, "par_main", main0, {fid: f1}, hits)
    else:
        size_done = a.body_max
    report("A", tried, len(hits), min((h[0] for h in hits), default=None), hits, "body_size_done=%d" % size_done)
    return hits


def family_a1(stage, g, tpl, a, budget, report):
    """A1: 함수 없이 한 고리 — `v ← a0; 반복 n{반복(v){칸 몸체}; T; v += d}` (a0 1..9 · n 4..6 · d ∈ {−1, +1} · T = 돌기 0~1개)."""
    var = tpl["var"]
    tried, hits, size_done = 0, [], 0
    if not (g.has("variable_set") and g.has("variable_change") and g.has("value_variable")):
        report("A1", 0, 0, None, [], "skipped=no_variable_blocks")
        return []
    turn_lists = [[]] + [[(t,)] for t in ("turn_left", "turn_right") if g.has(t)]
    cur = 0
    for size, body in body_lists(g, a.loop_body_max):
        if budget.over():
            break
        if size != cur:
            size_done, cur = cur, size
        for a0 in range(1, 10):
            for d in (-1, 1):
                for n in (4, 5, 6):
                    for tl in turn_lists:
                        loop = [("repeat_times", ("value_variable", var), body)] + tl + [("variable_change", var, d)]
                        tried += 1
                        _try(stage, g, var, "one_loop", [("variable_set", var, a0), ("repeat_times", n, loop)], None, hits)
    else:
        size_done = a.loop_body_max
    report("A1", tried, len(hits), min((h[0] for h in hits), default=None), hits, "body_size_done=%d" % size_done)
    return hits


# ------------------------------------------------------------------ 가족 B: 덩어리 일정(main 토큰 다익스트라)
def f1_family(g, var):
    """손을 한 번 쓰는 짧은 함수 몸체. W = 걷기(앞으로(v) · 반복(v){앞으로} · 앞으로(v+1) 꼴은 식 블록이 늘어 뺌)."""
    vv = ("value_variable", var)
    walks = []
    if g.has("move_forward"):
        walks += [[("move_forward", vv)], [("repeat_times", vv, [("move_forward", 1)])]]
    hand = [("interact",)]
    out = []
    for w in walks:
        out += [w + hand, hand + w]
        for d in (-1, 1):
            if g.has("variable_change"):
                out += [w + hand + [("variable_change", var, d)], [("variable_change", var, d)] + w + hand,
                        hand + w + [("variable_change", var, d)]]
    if g.has("move_forward") and g.has("repeat_times"):
        for inner in ([("move_forward", 1), ("interact",)], [("interact",), ("move_forward", 1)]):
            out.append([("repeat_times", vv, inner)])
            if g.has("variable_change"):
                for d in (-1, 1):
                    out.append([("repeat_times", vv, inner), ("variable_change", var, d)])
        if g.has("if"):
            for s in [c for c in g.cond_atoms if c[0] in SENSE]:
                inner = [("move_forward", 1), ("if", s, [("interact",)])]
                out.append([("repeat_times", vv, inner)])
                if g.has("variable_change"):
                    for d in (-1, 1):
                        out.append([("repeat_times", vv, inner), ("variable_change", var, d)])
    out.append(hand)
    out.append([("move_forward", 1)] + hand)
    return out


class Stepper:
    """boko_sim Runner 하나를 두고 상태(보드 열쇠 + 변수)를 넣었다 빼며 main 토큰을 하나씩 실행한다(깊은 복사 없음)."""

    def __init__(self, stage, funcs, var):
        self.var = var
        prog = cs.to_program([], funcs, stage, [(var, 0)])
        self.max_commands = (stage.get("execution_limits") or {}).get("max_commands", 300)
        self.r = bs.Runner(stage, prog, max_commands=10 ** 6, max_steps=10 ** 7)
        self.per = cs._period(self.r.sim)

    def start(self):
        return (cs._skey(self.r.sim, self.per), 0, 0)              # (보드, v, 명령 수)

    def step(self, state, nodes):
        """→ (새 상태, 목표 다 됨?) · 실패(떨어짐·한도)면 (None, False)"""
        key, v, cmds = state
        sim, r = self.r.sim, self.r
        cs._load(sim, key)
        r.vars[self.var] = v
        r.commands, r.steps, r.ended_by, r.depth, r.forever_depth = cmds, 0, None, 0, 0
        try:
            r.run_list(nodes)
        except bs.Halt:
            if r.ended_by != "goals_met":
                return None, False
        if r.commands > self.max_commands or sim.failure:
            return None, False
        nv = r.vars[self.var]
        if not (-99 <= nv <= 99):
            return None, False
        return (cs._skey(sim, self.per), nv, r.commands), all(sim.goal_status())


def main_tokens(g, fid, var):
    """main 토큰(비용 = 블록 수): 부르기 · 돌기 · 앞으로 k · 점프 · v ← c · v += ±1 · 반복 c{부르기 [· 꼬리]}."""
    nid = cs._Ids()
    toks = []

    def add(ast_list):
        nodes = [cs._stmt(x, nid) for x in ast_list]
        toks.append((sum(stmt_blocks(x) for x in ast_list), ast_list, nodes))
    call = ("function_call", fid)
    add([call])
    for t in ("turn_left", "turn_right", "jump"):
        if g.has(t):
            add([(t,)])
    if g.has("move_forward"):
        for k in range(1, 8):
            add([("move_forward", k)])
    if g.has("variable_set"):
        for c in range(0, 10):
            add([("variable_set", var, c)])
    if g.has("variable_change"):
        for c in (-1, 1):
            add([("variable_change", var, c)])
    if g.has("repeat_times"):
        tails = [[]] + [[(t,)] for t in ("turn_left", "turn_right") if g.has(t)] + \
            ([[("variable_change", var, d)] for d in (-1, 1)] if g.has("variable_change") else [])
        for c in range(2, 7):
            for tl in tails:
                add([("repeat_times", c, [call] + tl)])
            for t in ("turn_left", "turn_right"):
                if g.has(t) and g.has("variable_change"):
                    for d in (-1, 1):
                        add([("repeat_times", c, [call, (t,), ("variable_change", var, d)])])
    return toks


def family_b(stage, g, tpl, a, budget, report):
    """B: f1 = 손을 한 번 쓰는 짧은 몸체(F1_FAMILY) 고정 · main = 토큰 차례 전부를 블록 수 차례로(다익스트라 — 상태 = 보드 × v × 명령 수).
    몸체마다 `cost_done` = 그 비용까지 모든 토큰 줄을 다 봄(예산이 끊으면 그보다 작게)."""
    var, fid = tpl["var"], tpl["fid"]
    if not (g.has("function_define") and g.has("function_call")):
        report("B", 0, 0, None, [], "skipped=no_functions")
        return []
    tried, hits = 0, []
    toks = main_tokens(g, fid, var)
    bodies = [b for b in f1_family(g, var) if count_block(b, "if") <= g.limit("if")]
    worst_done = None
    bodies_done = 0
    cut = False                                   # 몸체 시간 조각이 끊었다 = 그 몸체는 max_blocks까지 다 보지 못함
    for bi, body in enumerate(bodies):
        if budget.over():
            worst_done = None                     # 남은 몸체는 보지 못했다 — 범위 주장 없음
            break
        fcost = 1 + sum(stmt_blocks(x) for x in body)
        cap = g.max_blocks - fcost
        st = Stepper(stage, {fid: body}, var)
        s0 = st.start()
        dist = {s0: 0}
        pq = [(0, 0, s0, [])]
        seq = 1
        cost_done = cap
        per_body_end = time.time() + max(1.0, (budget.seconds - (time.time() - budget.t0)) / max(1, len(bodies) - bi))
        found_here = False
        while pq:
            if time.time() > per_body_end or budget.over():
                cost_done = pq[0][0] - 1
                cut = True
                break
            cost, _, state, path = heapq.heappop(pq)
            if cost > dist.get(state, 99):
                continue
            for c, ast_list, nodes in toks:
                nc = cost + c
                if nc > cap:
                    continue
                ns, met = st.step(state, nodes)
                tried += 1
                if ns is None:
                    continue
                if met:
                    prog = cs.to_program(path + ast_list, {fid: body}, stage, [(var, 0)])
                    rr = bs.Runner(stage, prog, max_commands=st.max_commands).run()
                    if rr["success"]:
                        rr["stars"] = bs.stars(stage, rr)
                        hits.append((rr["blocks_used"], rr["stars"], "chunk", text(path + ast_list) + " / f1 = " + text(body), prog))
                        found_here = True
                if nc < dist.get(ns, 99):
                    dist[ns] = nc
                    heapq.heappush(pq, (nc, seq, ns, path + ast_list))
                    seq += 1
            if found_here:
                break
        bodies_done += 1
        worst_done = cost_done + fcost if worst_done is None else min(worst_done, cost_done + fcost)
    if cut or bodies_done < len(bodies):
        budget.hit = True                         # INCOMPLETE로 셈(끝 줄 · 종료 코드 3)
    report("B", tried, len(hits), min((h[0] for h in hits), default=None), hits,
           "bodies=%d/%d total_blocks_done=%s" % (bodies_done, len(bodies), "-" if worst_done is None else worst_done))
    return hits


# ------------------------------------------------------------------ 가족 C: 돌기 셈(함수 없이 한 고리)
def exprs(var, ops, max_ops):
    """v의 식(연산 ≤ max_ops, 숫자 0..9) — (식, 블록 수)."""
    base = [(("value_variable", var), 1)] + [(c, 0) for c in range(0, 10)]
    level = {0: base}
    for k in range(1, max_ops + 1):
        out = []
        for i in range(0, k):
            for l_e, l_c in level[i]:
                for r_e, r_c in level[k - 1 - i]:
                    if isinstance(l_e, int) and isinstance(r_e, int):
                        continue
                    for op in ops:
                        out.append(((op, l_e, r_e), 1 + l_c + r_c))
        level[k] = out
    for k in range(0, max_ops + 1):
        for e, c in level[k]:
            if not isinstance(e, int):
                yield e, c


def _uses_only(g, lst):
    ok = True

    def walk(x):
        nonlocal ok
        if isinstance(x, tuple):
            if isinstance(x[0], str) and x[0] not in ("value_variable",) and x[0] not in g.blocks and not x[0].startswith("value"):
                ok = False
            for part in x[1:]:
                walk(part)
        elif isinstance(x, list):
            for y in x:
                walk(y)
    walk(lst)
    return ok


def family_c(stage, g, tpl, a, budget, report):
    """C: 함수 없이 한 고리에서 돌기 방향·칸 수를 셈으로 — `v ← a0; 반복 n{반복(e1){B}; 반복(e2){돌기}; v += d}`.
    B = par 칸 몸체(문법에 있으면) + 문법 안 칸 몸체 ≤ --loop-body-max · e1·e2 = 숫자 0..4 또는 v의 식(연산 ≤ --expr-ops, 숫자 0..9) ·
    n 5..6(길 다섯) · d ±1 · a0 1..9."""
    var = tpl["var"]
    main0, f0, loop_i = _a_parts(tpl)
    par_body = f0[loop_i][2]
    ops = [o for o in ("op_add", "op_subtract", "op_multiply") if g.has(o)]
    tried, hits = 0, []
    if not (g.has("variable_set") and g.has("value_variable") and g.has("variable_change") and g.has("repeat_times")):
        report("C", 0, 0, None, [], "skipped=no_variable_blocks")
        return []
    bodies = ([par_body] if _uses_only(g, par_body) else []) + [b for _, b in body_lists(g, a.loop_body_max)]
    ex = [(c, 0) for c in range(0, 5)] + list(exprs(var, ops, a.expr_ops))
    done_bodies = 0
    for body in bodies:
        if budget.over():
            break
        body_cost = sum(stmt_blocks(x) for x in body)
        if count_block(body, "if") > g.limit("if"):
            done_bodies += 1
            continue
        for (e1, c1), (e2, c2) in itertools.product(ex, ex):
            cost = 1 + 1 + (1 + c1 + body_cost) + (1 + c2 + 1) + 1
            if cost > g.max_blocks:
                continue
            for turn in ("turn_right", "turn_left"):
                if not g.has(turn):
                    continue
                for a0 in range(1, 10):
                    for d in (-1, 1):
                        for n in (5, 6):
                            main = [("variable_set", var, a0),
                                    ("repeat_times", n, [("repeat_times", e1, body), ("repeat_times", e2, [(turn,)]),
                                                         ("variable_change", var, d)])]
                            tried += 1
                            r, p = run_prog(stage, main, None, var)
                            if r and r["success"]:
                                hits.append((r["blocks_used"], r["stars"], "turn_arith", text(main), p))
            if budget.over():
                break
        else:
            done_bodies += 1
    report("C", tried, len(hits), min((h[0] for h in hits), default=None), hits,
           "bodies_done=%d/%d exprs=%d" % (done_bodies, len(bodies), len(ex)))
    return hits


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--stage", required=True)
    ap.add_argument("--without", default="")
    ap.add_argument("--family", default="A,A1,B,C")
    ap.add_argument("--body-max", type=int, default=5)
    ap.add_argument("--loop-body-max", type=int, default=4)
    ap.add_argument("--expr-ops", type=int, default=2)
    ap.add_argument("--time-s", type=float, default=900.0)
    ap.add_argument("--emit-stage")
    ap.add_argument("--json")
    a = ap.parse_args(argv)
    with open(a.stage, encoding="utf-8") as f:
        stage = json.load(f)
    without = [x for x in a.without.split(",") if x]
    g = Grammar(stage, without)
    tpl = par_template(stage)
    if tpl is None:
        print("VFAM_ERROR par reference solution is not 'one function + repeat(variable)' shape")
        return 2
    budget = Budget(a.time_s)
    any_hit = [False]
    t0 = time.time()
    rows = {}
    all_hits = []

    def report(fam, tried, found, best, hits, extra=""):
        rows[fam] = {"tried": tried, "found": found, "min_blocks": best, "extra": extra, "budget_hit": budget.hit}
        print("VFAM %s tried=%d found=%d min_blocks=%s %s budget_hit=%s t=%.1fs" % (
            fam, tried, found, best if best is not None else "-", extra or "-", budget.hit, time.time() - t0), flush=True)
        for b, s, tag, txt, _ in sorted(hits, key=lambda h: h[0])[:5]:
            print("VFAM_PROGRAM %s blocks=%d stars=%d shape=%s text=%s" % (fam, b, s, tag, txt), flush=True)
    fams = [x.strip().upper() for x in a.family.split(",") if x.strip()]
    print("VFAM stage=%s without=%s families=%s max_blocks=%d limits=%s blocks=%s" % (
        stage["stage_id"], ",".join(without) or "-", ",".join(fams), g.max_blocks, json.dumps(g.limits),
        ",".join(sorted(g.blocks))), flush=True)
    for fam in fams:
        fn = {"A": family_a, "A1": family_a1, "B": family_b, "C": family_c}[fam]
        budget = Budget(a.time_s)                 # 가족마다 따로 상한
        all_hits += fn(stage, g, tpl, a, budget, report)
        any_hit[0] = any_hit[0] or budget.hit
    if a.emit_stage and all_hits:
        os.makedirs(a.emit_stage, exist_ok=True)
        st2 = copy.deepcopy(stage)
        st2["reference_solutions"] = [{"solution_id": "vfam_%d" % i, "expect": {"success": True}, "program": h[4]}
                                      for i, h in enumerate(sorted(all_hits, key=lambda h: h[0])[:10])]
        with open(os.path.join(a.emit_stage, os.path.basename(a.stage)), "w", encoding="utf-8") as f:
            json.dump(st2, f, ensure_ascii=False, indent=1)
    result = "FOUND" if all_hits else ("INCOMPLETE" if any_hit[0] else "NONE")
    print("VARIABLE_FAMILY RESULT: %s stage=%s without=%s families=%s found=%d time_s=%.1f" % (
        result, stage["stage_id"], ",".join(without) or "-", ",".join(fams), len(all_hits), time.time() - t0), flush=True)
    if a.json:
        with open(a.json, "w", encoding="utf-8") as f:
            json.dump({"result": result, "stage": stage["stage_id"], "without": without, "families": rows,
                       "body_max": a.body_max, "expr_ops": a.expr_ops, "time_s": round(time.time() - t0, 1),
                       "found": [{"blocks": h[0], "stars": h[1], "shape": h[2], "text": h[3]} for h in
                                 sorted(all_hits, key=lambda h: h[0])[:20]]}, f, ensure_ascii=False, indent=1)
    return 1 if all_hits else (3 if any_hit[0] else 0)


if __name__ == "__main__":
    sys.exit(main())
