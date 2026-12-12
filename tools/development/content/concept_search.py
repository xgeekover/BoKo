#!/usr/bin/env python3
"""개념 필수성 의미 탐색(P5-C5 — PHASE5_REVIEW RA-01 · D-103 ①). "그 개념 없이 max_blocks 안에 풀리는가"를 블록 수 차례로 찾는다.

search_programs.gd(P5-T — 제품 엔진으로 프로그램을 하나씩 돌림)가 크기 4~6에서 멈추는 것을 넓히려고 만든 **빠른 의미 탐색**이다.
판정 모형 = Phase 0 시뮬레이터 `docs/game-design/worlds/sim/boko_sim.py`(제품 엔진과 기준 해답·무작위 프로그램 대조로 맞춘 것 — C2·C3·C4 메모).
찾은 프로그램은 ① 같은 모형의 정확한 실행(명령 한도 포함)으로 다시 보고 ② `--emit-stage`로 스테이지 사본을 써서
`run_reference_solutions.gd --stages <폴더>`(제품 HeadlessRunner)로 확인한다 — 탐색 결과를 그대로 믿지 않는다.

방법(관찰 동치 — C3 메모 3절 방식의 일반화):
  · 우주 U = 출발 상태에서 팔레트의 단위 명령(앞·뒤 한 칸, 돌기, 점프, 손, 기다리기)으로 닿는 모든 보드 상태. 목표 상태(모든 목표
    충족)에 다시 닿을 수 없는 상태는 실패(FAIL)로 합친다(어떤 프로그램도 거기서 성공할 수 없으므로 건전).
  · 프로그램 조각(문장 목록)의 뜻 = U → U ∪ {FAIL, WIN}의 사상 두 벌(m0 = 보통 문맥, m1 = '계속 반복' 안 — 명령마다 목표 확인,
    CE §5.10 · EC-G1) + block_limits 블록 수. 사상과 블록 수가 같은(또는 지배되는) 조각은 어떤 문맥에서도 바꿔 써도 결과가
    같으므로 가장 작은 것 하나만 남긴다. 명령 수 한도는 탐색에서 보지 않는다(완화 — '없음' 주장에 건전, 찾으면 정확 실행으로 확인).
  · ① 크기 차례 전수: 크기 n의 모든 문장·목록(그 문법 안)을 만든다 — 끝난 크기까지는 **완전**.
    ② 맨 위 넓히기: 끝난 크기 K까지의 문장(크기 ≤ K+1)을 간선으로 출발 상태부터 블록 수 최소 경로(다익스트라)를 max_blocks까지 —
    "맨 위 문장이 각각 ≤ K+1블록인 모든 프로그램"에 대해 완전(숫자 고정 반복 묶음 · 모든 칸 손 가족이 여기 든다).
    ③ (선택) 함수 가족 `--functions`: 함수 본문 = 크기 2..F인 모든 목록 사상, main = ② 간선 + 부르기 꼴(부르기 ·
    반복 c번{부르기} · 반복 c번{부르기; 단순} · 반복 c번{단순; 부르기} · 조건{부르기}) — "함수 본문 = 길 조각" 가족.
  · 문법: 단순 블록 · repeat_times(횟수 2..20 ∩ input_limits) · repeat_forever(목록 끝에만) · repeat_until · if · if_else ·
    조건 = 감지 · logic_not/and/or · 비교(변수가 바뀌지 않으면 상수 참/거짓 — 크기 1). **변수·계산 블록은 열거하지 않는다**
    (`unsearched=`에 적음 — 그때 NONE은 "열거한 문법 안에서 없음"이다). block_limits는 지킨다.

쓰임: python3 -I tools/development/content/concept_search.py --stage modules/<id>/stages/<s>.json --without <b1,b2> \
        [--limit N] [--time-s 600] [--functions F] [--emit-stage <폴더>] [--json <파일>]
출력: `CSEARCH …` 머리 · 크기마다 `CSEARCH_LEVEL …` · 찾으면 `CSEARCH_PROGRAM <boko.program>` ·
  끝 줄 `CONCEPT_SEARCH RESULT: FOUND|NONE|INCOMPLETE stage=<id> limit=<n> size_done=<k> top_stmt_max=<k+1> top_done=<bool>
  found_blocks=<b|-> classes=<c> U=<u> unsearched=<…|-> time_s=<t>` → 종료 0 NONE · 1 FOUND · 3 INCOMPLETE · 2 사용법.
"""
from __future__ import annotations

import argparse
import copy
import heapq
import json
import os
import sys
import time
from array import array
from math import gcd
from operator import itemgetter

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "docs", "game-design", "worlds", "sim"))
import boko_sim as bs  # noqa: E402

UNIT_OF = {"move_forward": ("move", "forward"), "move_backward": ("move", "backward"), "turn_left": ("turn", "left"),
           "turn_right": ("turn", "right"), "jump": ("jump", None), "interact": ("interact", None), "wait": ("wait", None)}
SIMPLE = list(UNIT_OF)
SENSORS = {"sense_blocked": "blocked", "sense_item": "item", "sense_goal": "goal"}
COMPARES = ("compare_equal", "compare_less", "compare_greater")
VARIABLE_BLOCKS = ("variable_set", "variable_change", "value_variable", "op_add", "op_subtract", "op_multiply")
KNOWN = set(SIMPLE) | {"repeat_times", "repeat_forever", "repeat_until", "if", "if_else", "logic_not", "logic_and",
                       "logic_or", "function_define", "function_call", "value_number"} | set(SENSORS) | set(COMPARES)


# ------------------------------------------------------------------ 프로그램 꼴(AST) → boko.program
class _Ids:
    def __init__(self):
        self.n = 0

    def __call__(self):
        self.n += 1
        return "n%d" % self.n


def _expr(e, nid):
    if isinstance(e, int):
        return {"node_id": nid(), "block_id": "value_number", "params": {"value": e}}
    b = e[0]
    if b == "value_variable":
        return {"node_id": nid(), "block_id": b, "params": {"variable_id": e[1]}}
    if b in SENSORS:
        return {"node_id": nid(), "block_id": b}
    if b == "logic_not":
        return {"node_id": nid(), "block_id": b, "operand": _expr(e[1], nid)}
    return {"node_id": nid(), "block_id": b, "left": _expr(e[1], nid), "right": _expr(e[2], nid)}


def _pval(v, nid):
    return v if isinstance(v, int) else _expr(v, nid)


def _stmt(s, nid):
    b = s[0]
    n = {"node_id": nid(), "block_id": b}
    if b in ("move_forward", "move_backward"):
        n["params"] = {"steps": _pval(s[1], nid)}
    elif b in ("turn_left", "turn_right", "jump", "interact", "wait"):
        pass
    elif b == "repeat_times":
        n["params"] = {"count": _pval(s[1], nid)}
        n["body"] = [_stmt(x, nid) for x in s[2]]
    elif b == "repeat_forever":
        n["body"] = [_stmt(x, nid) for x in s[1]]
    elif b in ("repeat_until", "if"):
        n["condition"] = _expr(s[1], nid)
        n["body" if b == "repeat_until" else "then"] = [_stmt(x, nid) for x in s[2]]
    elif b == "if_else":
        n["condition"] = _expr(s[1], nid)
        n["then"] = [_stmt(x, nid) for x in s[2]]
        n["else"] = [_stmt(x, nid) for x in s[3]]
    elif b == "function_call":
        n["params"] = {"function_id": s[1]}
    elif b in ("variable_set", "variable_change"):
        n["params"] = {"variable_id": s[1]}
        n["value"] = _expr(s[2], nid)
    else:
        raise ValueError(b)
    return n


FUNC_LABELS = ["core.func.preset_a", "core.func.preset_b", "core.func.preset_c"]
VAR_LABELS = ["core.var.preset_a", "core.var.preset_b", "core.var.preset_c"]


def to_program(main, funcs=None, stage=None, variables=None):
    """main = 문장 꼴 목록 · funcs = {function_id: 문장 꼴 목록} · 미리 만든 변수는 스테이지에서 선언에 넣는다(N-C4-1 ②)."""
    nid = _Ids()
    fl = []
    for i, (fid, body) in enumerate((funcs or {}).items()):
        fl.append({"node_id": nid(), "block_id": "function_define",
                   "params": {"function_id": fid, "label_key": FUNC_LABELS[i % 3]},
                   "body": [_stmt(x, nid) for x in body]})
    ml = [_stmt(x, nid) for x in main]
    vs, seen = [], set()
    for pv in ((stage or {}).get("palette") or {}).get("preset_variables", []) or []:
        vs.append({"variable_id": pv["variable_id"], "label_key": pv["label_key"], "initial": pv.get("initial", 0)})
        seen.add(pv["variable_id"])
    for i, v in enumerate(variables or []):
        if v[0] not in seen:
            vs.append({"variable_id": v[0], "label_key": v[2] if len(v) > 2 else VAR_LABELS[i % 3], "initial": v[1]})
    return {"format": "boko.program", "schema_version": 1, "next_node_seq": nid.n + 1,
            "variables": vs, "functions": fl, "main": ml}


def ast_text(lst):
    """사람이 읽는 한 줄(메모·짝 문서용)."""
    nm = {"move_forward": "앞으로", "move_backward": "뒤로", "turn_left": "왼쪽", "turn_right": "오른쪽", "jump": "점프",
          "interact": "손", "wait": "기다리기", "function_call": "부르기"}
    cn = {"sense_blocked": "막혔나?", "sense_item": "아이템?", "sense_goal": "목표?"}

    def c(e):
        if isinstance(e, tuple) and e and e[0] == "const":
            return "참" if e[1] else "거짓"
        if isinstance(e, int):
            return str(e)
        b = e[0]
        if b in cn:
            return cn[b]
        if b == "logic_not":
            return "아니다(%s)" % c(e[1])
        if b in ("logic_and", "logic_or"):
            return "(%s %s %s)" % (c(e[1]), "그리고" if b == "logic_and" else "또는", c(e[2]))
        if b in COMPARES:
            return "(%s %s %s)" % (c(e[1]), {"compare_equal": "=", "compare_less": "<", "compare_greater": ">"}[b], c(e[2]))
        if b == "value_variable":
            return e[1]
        return str(e)

    def t(s):
        b = s[0]
        if b in ("move_forward", "move_backward"):
            return "%s%s" % (nm[b], "" if s[1] == 1 else "(%s)" % c(s[1]))
        if b in nm:
            return nm[b]
        if b == "repeat_times":
            return "반복%s{%s}" % (c(s[1]), "; ".join(t(x) for x in s[2]))
        if b == "repeat_forever":
            return "계속{%s}" % "; ".join(t(x) for x in s[1])
        if b == "repeat_until":
            return "%s될때까지{%s}" % (c(s[1]), "; ".join(t(x) for x in s[2]))
        if b == "if":
            return "만약%s{%s}" % (c(s[1]), "; ".join(t(x) for x in s[2]))
        if b == "if_else":
            return "만약%s{%s}아니면{%s}" % (c(s[1]), "; ".join(t(x) for x in s[2]), "; ".join(t(x) for x in s[3]))
        return b
    return "; ".join(t(x) for x in lst)


CONST_LITS = {("compare_equal", True): (1, 1), ("compare_equal", False): (1, 2), ("compare_less", True): (1, 2),
              ("compare_less", False): (2, 1), ("compare_greater", True): (2, 1), ("compare_greater", False): (1, 2)}


def cond_ast(c):
    """상수 조건 ("const", 참/거짓, 비교 블록)은 그 비교 블록 하나(리터럴 둘 — 블록 수 1)로 옮긴다."""
    if isinstance(c, tuple) and c and c[0] == "const":
        a, b = CONST_LITS[(c[2], c[1])]
        return (c[2], a, b)
    if isinstance(c, tuple) and c and c[0] in ("logic_not",):
        return ("logic_not", cond_ast(c[1]))
    if isinstance(c, tuple) and c and c[0] in ("logic_and", "logic_or"):
        return (c[0], cond_ast(c[1]), cond_ast(c[2]))
    return c


def fix_ast(lst):
    out = []
    for s in lst:
        b = s[0]
        if b == "repeat_times":
            out.append((b, s[1], fix_ast(s[2])))
        elif b == "repeat_forever":
            out.append((b, fix_ast(s[1])))
        elif b in ("repeat_until", "if"):
            out.append((b, cond_ast(s[1]), fix_ast(s[2])))
        elif b == "if_else":
            out.append((b, cond_ast(s[1]), fix_ast(s[2]), fix_ast(s[3])))
        else:
            out.append(s)
    return tuple(out)


# ------------------------------------------------------------------ 상태 우주
def _period(sim):
    per = 1
    for e in sim.entities.values():
        if e["type"] == "timed_platform":
            p = e["params"]["period"]
            per = per * p // gcd(per, p)
    return per


def _skey(sim, per):
    ent = tuple((eid, e["state"], e["collected"], tuple(e.get("received", ()))) for eid, e in sorted(sim.entities.items()))
    inv = tuple(sorted((k, v) for k, v in sim.inventory.items() if v))
    res = tuple(sorted(sim.resources.items()))
    return (sim.cell, sim.facing, ent, inv, res, sim.tick % per)


def _load(sim, k):
    cell, facing, ent, inv, res, tick = k
    sim.cell, sim.facing = cell, facing
    for eid, st, col, rec in ent:
        e = sim.entities[eid]
        e["state"], e["collected"] = st, col
        if rec:
            e["received"] = list(rec)
        elif "received" in e:
            del e["received"]
    sim.inventory, sim.resources, sim.tick = dict(inv), dict(res), tick
    sim.failure, sim.warnings, sim.events = None, [], []


class Space:
    def __init__(self, stage, blocks, max_states):
        self.sim = bs.Sim(stage)
        self.per = _period(self.sim)
        self.units = [b for b in SIMPLE if b in blocks]
        s0 = _skey(self.sim, self.per)
        idx, keys, trans = {s0: 0}, [s0], []
        i = 0
        self.complete = True
        while i < len(keys):
            row = []
            for b in self.units:
                _load(self.sim, keys[i])
                st = self.sim.apply(*UNIT_OF[b])
                if self.sim.failure:
                    row.append((-1, st))
                    continue
                nk = _skey(self.sim, self.per)
                j = idx.get(nk)
                if j is None:
                    if len(keys) >= max_states:
                        self.complete = False
                        row.append((-2, st))
                        continue
                    j = len(keys)
                    idx[nk] = j
                    keys.append(nk)
                row.append((j, st))
            trans.append(row)
            i += 1
        goal = []
        for k in keys:
            _load(self.sim, k)
            goal.append(all(self.sim.goal_status()))
        rev = [[] for _ in keys]
        for a, row in enumerate(trans):
            for j, _ in row:
                if j >= 0:
                    rev[j].append(a)
        alive = [False] * len(keys)
        stack = [a for a in range(len(keys)) if goal[a]]
        for a in stack:
            alive[a] = True
        while stack:
            a = stack.pop()
            for p in rev[a]:
                if not alive[p]:
                    alive[p] = True
                    stack.append(p)
        self.raw = len(keys)
        self.order = [a for a in range(len(keys)) if alive[a]]
        if not alive[0]:
            self.order = [0] + self.order   # 출발 상태가 죽은 상태여도 번호 0은 둔다(그 스테이지는 이 문법으로 못 푼다)
        remap = {a: i for i, a in enumerate(self.order)}
        self.n = n = len(self.order)
        self.FAIL, self.WIN = n, n + 1
        self.N = n + 2
        self.keys = [keys[a] for a in self.order]
        self.G = [goal[a] for a in self.order] + [False, False]
        self.alive0 = alive[0]
        # 단위 사상: unit[b] = (다음 상태, 막힘?) — 죽은 상태·실패 = FAIL
        self.unit = {}
        for ui, b in enumerate(self.units):
            nxt, blk = [], []
            for a in self.order:
                j, st = trans[a][ui]
                nxt.append(remap.get(j, self.FAIL) if j >= 0 else self.FAIL)
                blk.append(st == "blocked")
            self.unit[b] = (nxt, blk)
        self.sense = {}
        for sb, name in SENSORS.items():
            v = []
            for k in self.keys:
                _load(self.sim, k)
                v.append(bool(self.sim.sense(name)))
            self.sense[sb] = tuple(v) + (False, False)


# ------------------------------------------------------------------ 의미 탐색
_TC = ["H"]


def H(t):
    return array(_TC[0], t).tobytes()


class Search:
    def __init__(self, stage, without, limit, time_s, max_states, cond_max, max_mb=3000, no_nest=False, log=print):
        self.stage = stage
        self.log = log
        pal = stage.get("palette") or {}
        self.blocks = [b for b in pal.get("blocks", []) if b not in without]
        self.unsearched = sorted(b for b in self.blocks if b not in KNOWN or b in VARIABLE_BLOCKS)
        self.limits = {k: int(v) for k, v in (pal.get("block_limits") or {}).items()}
        self.no_nest = no_nest
        if no_nest:
            self.limits["__loop"] = 1 << 20   # 반복 블록 수(중첩 금지 판정용 — 한도 아님)
        self.lim_keys = sorted(self.limits)
        self.limit = limit
        self.deadline = time.time() + time_s
        self.t0 = time.time()
        self.sp = Space(stage, self.blocks, max_states)
        sp = self.sp
        N, n = sp.N, sp.n
        _TC[0] = "H" if N < 65536 else "I"
        self.ident = tuple(range(N))
        il = pal.get("input_limits") or {}
        board = stage["board"]["size"]
        dim = max(board)

        def rng(key, lo, hi):
            v = il.get(key)
            if isinstance(v, dict):
                lo, hi = max(lo, v["min"]), min(hi, v["max"])
            return list(range(lo, hi + 1))
        self.steps = {b: rng(b + ".steps", 1, min(9, dim)) for b in ("move_forward", "move_backward")}
        self.counts = rng("repeat_times.count", 2, 20)
        self.G = sp.G
        # 클래스 저장: 사상 바이트(m0, m1) · 크기 · 블록 수 벡터 · 꼴
        self.M0, self.M1, self.SZ, self.CNT, self.AST, self.FOREVER = [], [], [], [], [], []
        self.index = {}
        self.lists_by_size = {0: []}
        self.stmts_by_size = {}
        self.stmt_done = set()
        self.found = []
        self.cond_max = cond_max
        self.bytes_used = 0
        self.max_bytes = max_mb * 1024 * 1024
        self.mem_capped = False
        self._mk_identity()
        self._mk_conds()

    # ---- 블록 수(block_limits) 벡터
    def _cnt(self, *bids):
        v = [0] * len(self.lim_keys)
        for b in bids:
            if b in self.limits:
                v[self.lim_keys.index(b)] += 1
            if self.no_nest and b in ("repeat_times", "repeat_forever", "repeat_until"):
                v[self.lim_keys.index("__loop")] += 1
        return tuple(v)

    def _nest_bad(self, body_cnt):
        return self.no_nest and body_cnt[self.lim_keys.index("__loop")] > 0

    def _add_cnt(self, a, b):
        return tuple(x + y for x, y in zip(a, b))

    def _ok_cnt(self, c):
        return all(c[i] <= self.limits[k] for i, k in enumerate(self.lim_keys))

    def _dominated(self, key2, cnt):
        lst = self.index.get(key2)
        if lst is None:
            return False
        for c2 in lst:
            if all(x <= y for x, y in zip(c2, cnt)):
                return True
        return False

    def _insert(self, m0, m1, size, cnt, ast, forever=False):
        if not self._ok_cnt(cnt):
            return -1
        b0 = H(m0)
        b1 = b0 if m1 is m0 or m1 == m0 else H(m1)
        key2 = (b0, b1)
        if self._dominated(key2, cnt):
            return -1
        self.index.setdefault(key2, []).append(cnt)
        cid = len(self.SZ)
        mv0 = memoryview(b0).cast(_TC[0])
        self.M0.append(mv0)
        self.M1.append(mv0 if b1 is b0 else memoryview(b1).cast(_TC[0]))
        self.bytes_used += len(b0) + (0 if b1 is b0 else len(b1)) + 200
        if self.bytes_used > self.max_bytes:
            self.mem_capped = True
        self.SZ.append(size)
        self.CNT.append(cnt)
        self.AST.append(ast)
        self.FOREVER.append(forever)
        # 맨 위 성공 확인(출발 상태 = 0, 보통 문맥)
        r = self.M0[cid][0]
        if size <= self.limit and (r == self.sp.WIN or (r < self.sp.n and self.G[r])):
            self.found.append(cid)
        return cid

    def _mk_identity(self):
        cid = self._insert(self.ident, self.ident, 0, self._cnt(), ())
        self.lists_by_size[0] = [cid]

    # ---- 조건(감지 · 논리 · 상수 비교)
    def _mk_conds(self):
        sp = self.sp
        conds = {}   # vec -> (size, ast, cnt)

        def add(vec, size, ast, cnt):
            if not self._ok_cnt(cnt):
                return
            old = conds.get(vec)
            if old is None or old[0] > size:
                conds[vec] = (size, ast, cnt)
        for sb in SENSORS:
            if sb in self.blocks:
                add(sp.sense[sb], 1, (sb,), self._cnt(sb))
        if any(c in self.blocks for c in COMPARES):
            cb = next(c for c in COMPARES if c in self.blocks)
            add(tuple([True] * sp.n + [False, False]), 1, ("const", True, cb), self._cnt(cb))
            add(tuple([False] * sp.N), 1, ("const", False, cb), self._cnt(cb))
        for size in range(2, self.cond_max + 1):
            cur = [(v, d) for v, d in conds.items()]
            for v, (s1, a1, c1) in cur:
                if "logic_not" in self.blocks and s1 + 1 == size:
                    add(tuple([not x for x in v[:sp.n]] + [False, False]), size, ("logic_not", a1), self._add_cnt(c1, self._cnt("logic_not")))
            for op in ("logic_and", "logic_or"):
                if op not in self.blocks:
                    continue
                for v1, (s1, a1, c1) in cur:
                    for v2, (s2, a2, c2) in cur:
                        if 1 + s1 + s2 != size:
                            continue
                        vv = tuple([(x and y) if op == "logic_and" else (x or y) for x, y in zip(v1[:sp.n], v2[:sp.n])] + [False, False])
                        add(vv, size, (op, a1, a2), self._add_cnt(self._add_cnt(c1, c2), self._cnt(op)))
        self.conds = [(v, s, a, c) for v, (s, a, c) in conds.items()]
        self.log("CSEARCH_CONDS n=%d sizes=%s" % (len(self.conds), sorted(set(s for _, s, _, _ in self.conds))))

    # ---- 단순 블록 사상
    def _prim(self, b, k=None):
        sp = self.sp
        n, FAIL, WIN, G = sp.n, sp.FAIL, sp.WIN, self.G
        nxt, blk = sp.unit[b]
        m0, m1 = list(range(sp.N)), list(range(sp.N))
        reps = k if k is not None else 1
        for s in range(n):
            x, win = s, False
            for _ in range(reps):
                y = nxt[x]
                bl = blk[x]
                x = y
                if x == FAIL:
                    break
                if G[x]:
                    win = True
                    break
                if bl:
                    break
            # m0: 승리 확인 없이 끝까지
            x0 = s
            for _ in range(reps):
                y = nxt[x0]
                bl = blk[x0]
                x0 = y
                if x0 == FAIL or bl:
                    break
            m0[s] = x0
            m1[s] = WIN if win else x0
        t0 = tuple(m0)
        t1 = tuple(m1)
        return t0, (t0 if t1 == t0 else t1)

    # ---- 합성: a 다음 b
    @staticmethod
    def _comp(a, b):
        return itemgetter(*a)(b)

    def _loop_fix(self, body, cond=None, forever=False):
        """repeat_until(cond)/repeat_forever의 사상(함수 그래프 — 순환 = FAIL)."""
        sp = self.sp
        n, FAIL, WIN, G = sp.n, sp.FAIL, sp.WIN, self.G
        res = [None] * sp.N
        res[FAIL], res[WIN] = FAIL, WIN
        state = [0] * sp.N   # 0 = 안 봄, 1 = 경로 위, 2 = 끝남
        for s in range(n):
            if res[s] is not None:
                continue
            path = []
            x = s
            while True:
                if x >= n:
                    r = x
                    break
                if res[x] is not None:
                    r = res[x]
                    break
                if forever and G[x]:
                    r = WIN
                    break
                if cond is not None and cond[x]:
                    r = x
                    break
                if state[x] == 1:
                    r = FAIL
                    break
                state[x] = 1
                path.append(x)
                x = body[x]
            for p in path:
                res[p] = r
                state[p] = 2
            if res[s] is None:
                res[s] = r
        return tuple(res)

    def _until(self, C, bm0, bm1):
        m0 = self._loop_fix(bm0, cond=C)
        m1 = self._loop_fix(bm1, cond=C)
        return m0, (m0 if m1 == m0 else m1)

    def _if(self, C, t0, t1, e0=None, e1=None):
        n = self.sp.n
        ident = self.ident
        e0 = e0 or ident
        e1 = e1 or ident
        m0 = tuple((t0[s] if C[s] else e0[s]) if s < n else s for s in range(self.sp.N))
        m1 = tuple((t1[s] if C[s] else e1[s]) if s < n else s for s in range(self.sp.N))
        return m0, (m0 if m1 == m0 else m1)

    # ---- 크기 n의 문장
    def _stmts(self, size, extra_prims=()):
        if size == 1:
            for b in SIMPLE:
                if b not in self.blocks:
                    continue
                if b in ("move_forward", "move_backward"):
                    for k in self.steps[b]:
                        m0, m1 = self._prim(b, k)
                        yield ((m0, m1, self._cnt(b), (b, k), False))
                else:
                    m0, m1 = self._prim(b)
                    yield ((m0, m1, self._cnt(b), (b,), False))
            for (m0, m1, cnt, ast) in extra_prims:
                yield ((m0, m1, cnt, ast, False))
            return
        body_sz = size - 1
        for bid in self.lists_by_size.get(body_sz, []):
            if self.SZ[bid] == 0 or self._nest_bad(self.CNT[bid]):
                continue
            bm0, bm1, bc, ba = self.M0[bid], self.M1[bid], self.CNT[bid], self.AST[bid]
            if "repeat_times" in self.blocks:
                c_rep = self._add_cnt(bc, self._cnt("repeat_times"))
                if self._ok_cnt(c_rep):
                    p0, p1 = bm0, bm1
                    same = bm1 is bm0
                    for c in range(2, max(self.counts) + 1):
                        p0 = self._comp(p0, bm0)
                        p1 = p0 if same else self._comp(p1, bm1)
                        if c in self.counts:
                            yield ((p0, p1, c_rep, ("repeat_times", c, ba), False))
            if "repeat_forever" in self.blocks:
                c_f = self._add_cnt(bc, self._cnt("repeat_forever"))
                if self._ok_cnt(c_f):
                    m = self._loop_fix(bm1, forever=True)
                    yield ((m, m, c_f, ("repeat_forever", ba), True))
            if self.timed_out():
                yield None
                return
        for (C, cs, ca, cc) in self.conds:
            rest = size - 1 - cs
            if rest < 1:
                continue
            for bid in self.lists_by_size.get(rest, []):
                bm0, bm1, bc, ba = self.M0[bid], self.M1[bid], self.CNT[bid], self.AST[bid]
                base = self._add_cnt(bc, cc)
                if "repeat_until" in self.blocks and not self._nest_bad(bc):
                    cu = self._add_cnt(base, self._cnt("repeat_until"))
                    if self._ok_cnt(cu):
                        m0, m1 = self._until(C, bm0, bm1)
                        yield ((m0, m1, cu, ("repeat_until", ca, ba), False))
                if "if" in self.blocks:
                    ci = self._add_cnt(base, self._cnt("if"))
                    if self._ok_cnt(ci):
                        m0, m1 = self._if(C, bm0, bm1)
                        yield ((m0, m1, ci, ("if", ca, ba), False))
                if self.timed_out():
                    yield None
                    return
            if "if_else" in self.blocks and rest >= 2:
                for ts in range(1, rest):
                    for tid in self.lists_by_size.get(ts, []):
                        for eid in self.lists_by_size.get(rest - ts, []):
                            ce = self._add_cnt(self._add_cnt(self._add_cnt(self.CNT[tid], self.CNT[eid]), cc), self._cnt("if_else"))
                            if not self._ok_cnt(ce):
                                continue
                            m0, m1 = self._if(C, self.M0[tid], self.M1[tid], self.M0[eid], self.M1[eid])
                            yield ((m0, m1, ce, ("if_else", ca, self.AST[tid], self.AST[eid]), False))
                            if self.timed_out():
                                yield None
                                return
            if self.timed_out():
                yield None
                return

    def timed_out(self):
        return self.mem_capped or time.time() > self.deadline

    def level(self, size, extra_prims=()):
        """크기 size의 문장·목록을 모두 만든다. 시간이 다 되면 False(그 크기는 미완)."""
        new_lists = []
        stmt_ids = []
        for it in self._stmts(size, extra_prims):
            if it is None:
                self.stmts_by_size[size] = stmt_ids
                return False
            m0, m1, cnt, ast, fe = it
            cid = self._insert(m0, m1, size, cnt, (ast,), forever=fe)
            if cid >= 0:
                stmt_ids.append(cid)
                new_lists.append(cid)
        self.stmts_by_size[size] = stmt_ids
        self.stmt_done.add(size)
        # 여러 문장 목록: 첫 문장(크기 a) + 나머지 목록(크기 size − a)
        for a in range(1, size):
            for sid in self.stmts_by_size.get(a, []):
                if self.FOREVER[sid]:
                    continue
                g0 = itemgetter(*self.M0[sid])
                s_same = self.M1[sid] is self.M0[sid]
                g1 = g0 if s_same else itemgetter(*self.M1[sid])
                sc, sa = self.CNT[sid], self.AST[sid]
                for rid in self.lists_by_size.get(size - a, []):
                    cnt = self._add_cnt(sc, self.CNT[rid])
                    if not self._ok_cnt(cnt):
                        continue
                    m0 = g0(self.M0[rid])
                    if s_same and self.M1[rid] is self.M0[rid]:
                        m1 = m0
                    else:
                        m1 = g1(self.M1[rid])
                    cid = self._insert(m0, m1, size, cnt, sa + self.AST[rid])
                    if cid >= 0:
                        new_lists.append(cid)
                if self.timed_out():
                    return False
        self.lists_by_size[size] = new_lists
        return True

    def stmts_only(self, size):
        """크기 size의 문장만(맨 위 넓히기용) — 목록 합성은 하지 않는다."""
        if size in self.stmt_done:
            return True
        ids = self.stmts_by_size.get(size, [])
        for it in self._stmts(size):
            if it is None:
                self.stmts_by_size[size] = ids
                return False
            m0, m1, cnt, ast, fe = it
            cid = self._insert(m0, m1, size, cnt, (ast,), forever=fe)
            if cid >= 0:
                ids.append(cid)
        self.stmts_by_size[size] = ids
        self.stmt_done.add(size)
        return True

    def top_dijkstra(self, max_stmt, limit, extra=(), start_cnt=None):
        """맨 위 목록: 출발 상태에서 문장 클래스(크기 ≤ max_stmt)를 간선으로 — 블록 수 최소. 반환 (블록 수, 문장 꼴 목록) | None."""
        sp = self.sp
        edges = []
        for a in range(1, max_stmt + 1):
            for sid in self.stmts_by_size.get(a, []):
                edges.append((a, self.M0[sid], self.CNT[sid], self.AST[sid][0]))
        edges.extend(extra)
        sc = start_cnt if start_cnt is not None else self._cnt()
        if not self._ok_cnt(sc):
            return None
        start = (0, sc)
        dist = {start: 0}
        prev = {}
        pq = [(0, 0, sc)]
        best = None
        while pq:
            d, x, c = heapq.heappop(pq)
            if dist.get((x, c), 1 << 30) < d:
                continue
            if d > limit:
                break
            for (a, m, ec, ast) in edges:
                nd = d + a
                if nd > limit:
                    continue
                y = m[x]
                if y == sp.FAIL:
                    continue
                nc = self._add_cnt(c, ec)
                if not self._ok_cnt(nc):
                    continue
                if y == sp.WIN or self.G[y]:
                    if best is None or nd < best[0]:
                        best = (nd, (x, c), ast)
                    continue
                if y == sp.WIN:
                    continue
                if dist.get((y, nc), 1 << 30) > nd:
                    dist[(y, nc)] = nd
                    prev[(y, nc)] = ((x, c), ast)
                    heapq.heappush(pq, (nd, y, nc))
            if best is not None and best[0] <= d:
                break
            if self.timed_out():
                return "timeout"
        if best is None:
            return None
        seq = [best[2]]
        node = best[1]
        while node != start:
            node, ast = prev[node]
            seq.append(ast)
        seq.reverse()
        return best[0], seq


# ------------------------------------------------------------------ 정확 실행 확인(명령 한도 포함)
def exact_check(stage, program):
    lim = (stage.get("execution_limits") or {}).get("max_commands", 300)
    probs = bs.validate_program(stage, program)
    if probs:
        return {"success": False, "failure_code": "invalid:" + probs[0]}
    r = bs.Runner(stage, program, max_commands=lim).run()
    return {"success": r["success"], "failure_code": r["failure_code"], "blocks": r["blocks_used"],
            "commands": r["commands_executed"], "stars": bs.stars(stage, r)}


def emit_stage(stage, out_dir, cands):
    st2 = copy.deepcopy(stage)
    st2["reference_solutions"] = [{"solution_id": sid, "expect": {}, "program": p, "note": "concept_search candidate"}
                                  for sid, p in cands]
    os.makedirs(out_dir, exist_ok=True)
    path = os.path.join(out_dir, stage["stage_id"].split(".")[-1] + ".json")
    with open(path, "w", encoding="utf-8") as f:
        json.dump(st2, f, ensure_ascii=False, indent=2)
    return path


# ------------------------------------------------------------------ 열린 고리(감지 없는) 문법 — 모으는 칸 분리(factored)
MONO_TYPES = ("device", "gem", "coin")


class Factored:
    """감지·조건 블록이 없는 문법(단순 블록 · repeat_times)에서만 쓰는 빠른 모형.
    상태 = 위치 부분(칸·방향·모으는 칸 밖 엔티티·가방·자원) + 모으는 칸 비트(장치 켬·보석 주움·동전). 감지가 없고 모으는 칸이
    움직임·손 후보 차례를 바꾸지 않으면(문·NPC·장애물·열쇠·연료 전지 없음 — applicable()이 확인) 위치 전이는 비트와 무관하므로
    조각의 뜻 = 위치 → (위치', 켠 비트 집합)로 정확하다(합성 = 비트 합집합)."""

    @staticmethod
    def applicable(stage, blocks):
        if any(b in blocks for b in list(SENSORS) + ["repeat_until", "if", "if_else", "repeat_forever"]):
            return "has_sensing_or_forever"
        for e in stage.get("entities", []):
            if e["type"] in ("door", "npc", "obstacle", "timed_platform", "fuel_cell", "key", "package"):
                return "entity_" + e["type"]
        for g in stage["goals"]["list"]:
            if g["type"] not in ("reach", "activate_all", "collect_all"):
                return "goal_" + g["type"]
            if g["type"] == "activate_all" and g.get("state", "on") != "on":
                return "goal_state"
            if g["type"] == "collect_all" and g["entity_type"] != "gem":
                return "goal_collect"
        if stage["goals"].get("evaluate", "on_program_end") != "on_program_end":
            return "goal_eval"
        return None

    def __init__(self, stage, blocks, limit, time_s, no_nest=False, max_mb=800, log=print):
        self.stage, self.limit, self.no_nest, self.log = stage, limit, no_nest, log
        self.bytes_used = 0
        self.max_bytes = max_mb * 1024 * 1024
        self.blocks = list(blocks)
        pal = stage.get("palette") or {}
        self.limits = {k: int(v) for k, v in (pal.get("block_limits") or {}).items()}
        self.lim_keys = sorted(self.limits) + (["__loop"] if no_nest else [])
        self.deadline = time.time() + time_s
        sim = bs.Sim(stage)
        self.sim = sim
        self.mono = [eid for eid, e in sorted(sim.entities.items()) if e["type"] in MONO_TYPES]
        self.bit = {eid: 1 << i for i, eid in enumerate(self.mono)}
        per = _period(sim)
        self.units = [b for b in SIMPLE if b in blocks]
        mono_init = {eid: (sim.entities[eid]["state"], sim.entities[eid]["collected"]) for eid in self.mono}

        def pkey():
            k = _skey(sim, per)
            ent = tuple(x for x in k[2] if x[0] not in self.bit)
            inv = tuple(x for x in k[3] if x[0] not in ("gem", "coin"))   # 모으는 칸이 채우는 가방 칸은 비트가 대신한다
            return (k[0], k[1], ent, inv, k[4], k[5])

        def load(pk):
            cell, facing, ent, inv, res, tick = pk
            full = list(ent) + [(eid, mono_init[eid][0], mono_init[eid][1], ()) for eid in self.mono]
            _load(sim, (cell, facing, tuple(sorted(full)), inv, res, tick))

        def changed():
            m = 0
            for eid in self.mono:
                e = sim.entities[eid]
                if (e["state"], e["collected"]) != mono_init[eid]:
                    m |= self.bit[eid]
            return m
        p0 = pkey()
        idx, keys, trans = {p0: 0}, [p0], []
        i = 0
        while i < len(keys):
            row = []
            for b in self.units:
                load(keys[i])
                st = sim.apply(*UNIT_OF[b])
                if sim.failure:
                    row.append((-1, 0, st))
                    continue
                add = changed()
                nk = pkey()
                j = idx.get(nk)
                if j is None:
                    j = len(keys)
                    idx[nk] = j
                    keys.append(nk)
                row.append((j, add, st))
            trans.append(row)
            i += 1
        self.n = len(keys)
        self.FAIL = -1
        self.keys = keys
        self.trans = trans
        self.need = 0
        for g in stage["goals"]["list"]:
            if g["type"] in ("activate_all", "collect_all"):
                et = g["entity_type"]
                for eid in self.mono:
                    if sim.entities[eid]["type"] == et:
                        self.need |= self.bit[eid]
        self.mask0 = 0   # 처음 상태(sim은 위 넓이 우선 탐색에서 바뀌었으므로 mono_init으로)
        for eid in self.mono:
            if sim.entities[eid]["type"] == "device" and mono_init[eid][0] == "on":
                self.mask0 |= self.bit[eid]
        self.posgoal = []
        for k in keys:
            ok = True
            for g in stage["goals"]["list"]:
                if g["type"] == "reach":
                    ok = ok and (k[0] == tuple(g["cell"]) if g.get("cell") is not None else
                                 sim.tiles[k[0][1]][k[0][0]] == "goal")
            self.posgoal.append(ok)
        il = pal.get("input_limits") or {}
        dim = max(stage["board"]["size"])

        def rng(key, lo, hi):
            v = il.get(key)
            if isinstance(v, dict):
                lo, hi = max(lo, v["min"]), min(hi, v["max"])
            return list(range(lo, hi + 1))
        self.steps = {b: rng(b + ".steps", 1, min(9, dim)) for b in ("move_forward", "move_backward")}
        self.counts = rng("repeat_times.count", 2, 20)
        self.index = {}
        self.MAP, self.SZ, self.CNT, self.AST = [], [], [], []
        self.lists_by_size = {}
        self.stmts_by_size = {}
        self.found = []

    def _cnt(self, *bids):
        v = [0] * len(self.lim_keys)
        for b in bids:
            if b in self.limits:
                v[self.lim_keys.index(b)] += 1
            if self.no_nest and b == "repeat_times":
                v[self.lim_keys.index("__loop")] += 1
        return tuple(v)

    def _ok(self, c):
        for i, k in enumerate(self.lim_keys):
            if k != "__loop" and c[i] > self.limits[k]:
                return False
        return True

    def _prim(self, b, k=1):
        out = []
        ui = self.units.index(b)
        for p in range(self.n):
            x, add, dead = p, 0, False
            for _ in range(k):
                j, a, st = self.trans[x][ui]
                if j < 0:
                    dead = True
                    break
                x, add = j, add | a
                if st == "blocked":
                    break
            out.append(-1 if dead else (x | (add << 10)))
        return tuple(out)

    @staticmethod
    def _comp(A, B):
        """칸 값 = 위치 | (켠 비트 << 10) · 실패 = -1."""
        return tuple(-1 if e < 0 else (-1 if B[e & 1023] < 0 else (B[e & 1023] | (e & ~1023))) for e in A)

    def _insert(self, m, size, cnt, ast):
        if not self._ok(cnt):
            return -1
        lst = self.index.get(array("q", m).tobytes())
        if lst is not None:
            for c2 in lst:
                if all(x <= y for x, y in zip(c2, cnt)):
                    return -1
        cid = len(self.SZ)
        b = array("q", m).tobytes()
        self.index.setdefault(b, []).append(cnt)
        self.MAP.append(memoryview(b).cast("q"))
        self.bytes_used += len(b) + 150
        self.SZ.append(size)
        self.CNT.append(cnt)
        self.AST.append(ast)
        e = m[0]
        if e >= 0 and size <= self.limit and self.posgoal[e & 1023] and ((self.mask0 | (e >> 10)) & self.need) == self.need:
            self.found.append(cid)
        return cid

    def run(self):
        """반환 (끝난 크기, 시간 안에 끝났나)."""
        if self.n >= 1024:
            raise RuntimeError("factored: too many position states")
        ident = tuple(range(self.n))
        self.lists_by_size[0] = [self._insert(ident, 0, self._cnt(), ())]
        size_done = 0
        for size in range(1, self.limit + 1):
            stmt_ids = []
            if size == 1:
                for b in self.units:
                    for k in (self.steps[b] if b in self.steps else [1]):
                        cid = self._insert(self._prim(b, k), 1, self._cnt(b), (((b, k) if b in self.steps else (b,)),))
                        if cid >= 0:
                            stmt_ids.append(cid)
            elif "repeat_times" in self.blocks:
                for bid in self.lists_by_size.get(size - 1, []):
                    bc = self.CNT[bid]
                    if self.no_nest and bc[self.lim_keys.index("__loop")] > 0:
                        continue
                    c_rep = tuple(x + y for x, y in zip(bc, self._cnt("repeat_times")))
                    if not self._ok(c_rep):
                        continue
                    bm = self.MAP[bid]
                    pw = bm
                    for c in range(2, max(self.counts) + 1):
                        pw = self._comp(pw, bm)
                        if c in self.counts:
                            cid = self._insert(pw, size, c_rep, (("repeat_times", c, self.AST[bid]),))
                            if cid >= 0:
                                stmt_ids.append(cid)
                    if time.time() > self.deadline or self.bytes_used > self.max_bytes:
                        return size_done, False
            self.stmts_by_size[size] = stmt_ids
            new = list(stmt_ids)
            for a in range(1, size):
                for sid in self.stmts_by_size.get(a, []):
                    sm, sc, sa = self.MAP[sid], self.CNT[sid], self.AST[sid]
                    for rid in self.lists_by_size.get(size - a, []):
                        cnt = tuple(x + y for x, y in zip(sc, self.CNT[rid]))
                        if not self._ok(cnt):
                            continue
                        cid = self._insert(self._comp(sm, self.MAP[rid]), size, cnt, sa + self.AST[rid])
                        if cid >= 0:
                            new.append(cid)
                    if time.time() > self.deadline or self.bytes_used > self.max_bytes:
                        return size_done, False
            self.lists_by_size[size] = new
            self.log("CSEARCH_LEVEL size=%d complete=True stmts=%d lists=%d classes=%d mode=factored pos_states=%d" % (
                size, len(stmt_ids), len(new), len(self.SZ), self.n), flush=True)
            if self.found:
                return size, True
            size_done = size
        return size_done, True


def seq_search(stage, blocks, limit, time_s, max_states=3000000):
    """순서 블록(단순 블록)만의 프로그램 — 출발 상태부터 넓이 우선(상태 중복 제거, 우주를 미리 만들지 않음). 끝나면 완전.
    반환 (찾은 블록 수|None, 끝남?, 본 상태 수)."""
    sim = bs.Sim(stage)
    per = _period(sim)
    units = [b for b in SIMPLE if b in blocks]
    dim = max(stage["board"]["size"])
    il = (stage.get("palette") or {}).get("input_limits") or {}
    ops = []
    for b in units:
        if b in ("move_forward", "move_backward"):
            lo, hi = 1, min(9, dim)
            v = il.get(b + ".steps")
            if isinstance(v, dict):
                lo, hi = max(lo, v["min"]), min(hi, v["max"])
            ops += [(b, k) for k in range(lo, hi + 1)]
        else:
            ops.append((b, 1))
    deadline = time.time() + time_s
    s0 = _skey(sim, per)
    seen = {s0}
    frontier = [s0]
    for level in range(1, limit + 1):
        nxt = []
        for k in frontier:
            for b, n in ops:
                _load(sim, k)
                for _ in range(n):
                    st = sim.apply(*UNIT_OF[b])
                    if sim.failure or st == "blocked":
                        break
                if sim.failure:
                    continue
                if all(sim.goal_status()):
                    return level, True, len(seen)
                nk = _skey(sim, per)
                if nk not in seen:
                    seen.add(nk)
                    nxt.append(nk)
                    if len(seen) > max_states:
                        return None, False, len(seen)
            if time.time() > deadline:
                return None, False, len(seen)
        frontier = nxt
        if not frontier:
            break
    return None, True, len(seen)


def seq_search_factored(stage, blocks, limit, time_s):
    """seq_search와 같은 문법(순서 블록만)을 모으는 칸 분리 모형으로 — 상태 = (위치, 켠 비트). 반환 같은 꼴."""
    fs = Factored(stage, blocks, limit, time_s)
    prims = []
    for b in fs.units:
        for k in (fs.steps[b] if b in fs.steps else [1]):
            prims.append(fs._prim(b, k))
    deadline = time.time() + time_s
    start = (0, fs.mask0)
    seen = {start}
    frontier = [start]
    for level in range(1, limit + 1):
        nxt = []
        for (p, m) in frontier:
            for pm in prims:
                e = pm[p]
                if e < 0:
                    continue
                q, mm = e & 1023, m | (e >> 10)
                if fs.posgoal[q] and (mm & fs.need) == fs.need:
                    return level, True, len(seen)
                if (q, mm) not in seen:
                    seen.add((q, mm))
                    nxt.append((q, mm))
            if time.time() > deadline:
                return None, False, len(seen)
        frontier = nxt
        if not frontier:
            break
    return None, True, len(seen)


def main_alt(a, stage, without, limit, mode):
    """--mode seq(순서 블록만 — 출발 상태부터 넓이 우선) · factored(감지 없는 열린 고리 문법)."""
    t0 = time.time()
    pal = stage.get("palette") or {}
    blocks = [b for b in pal.get("blocks", []) if b not in without]
    unsearched = sorted(b for b in blocks if b not in SIMPLE and b not in ("repeat_times", "value_number"))
    if mode == "seq":
        unsearched = []   # 순서 블록만의 문법 — 나머지 블록은 정의상 뺀 것(탐색 밖이 아님)
        if Factored.applicable(stage, [x for x in blocks if x in SIMPLE]) is None:
            fb, done, nst = seq_search_factored(stage, [x for x in blocks if x in SIMPLE], limit, a.time_s)
            print("CSEARCH_NOTE seq via factored model")
        else:
            fb, done, nst = seq_search(stage, blocks, limit, a.time_s)
        result = "FOUND" if fb else ("NONE" if done else "INCOMPLETE")
        line = ("CONCEPT_SEARCH RESULT: %s stage=%s limit=%d mode=seq size_done=%s found_blocks=%s states=%d "
                "unsearched=%s time_s=%.1f") % (result, stage["stage_id"], limit, limit if done else "-", fb or "-", nst,
                                                ",".join(unsearched) or "-", time.time() - t0)
        print(line, flush=True)
        if a.json:
            with open(a.json, "w", encoding="utf-8") as f:
                json.dump({"result": result, "stage": stage["stage_id"], "mode": "seq", "without": without, "limit": limit,
                           "done": done, "size_done": limit if done else None, "found_blocks": fb, "states": nst,
                           "unsearched": unsearched,
                           "time_s": round(time.time() - t0, 1)}, f, ensure_ascii=False, indent=1)
        return 1 if fb else (0 if done else 3)
    why = Factored.applicable(stage, blocks)
    if why is not None:
        print("CSEARCH_ERROR factored mode not applicable: " + why)
        return 2
    fs = Factored(stage, blocks, limit, a.time_s, a.no_nest, a.max_mb)
    print("CSEARCH stage=%s limit=%d mode=factored no_nest=%s without=%s pos_states=%d mono=%d blocks=%s limits=%s" % (
        stage["stage_id"], limit, a.no_nest, ",".join(without) or "-", fs.n, len(fs.mono), ",".join(blocks),
        json.dumps(fs.limits)), flush=True)
    size_done, ok = fs.run()
    if fs.bytes_used > fs.max_bytes:
        print("CSEARCH_NOTE memory cap %d MB reached" % a.max_mb)
    result, found_prog, found_blocks, cands = None, None, None, []
    for cid in sorted(set(fs.found), key=lambda c: fs.SZ[c])[:20]:
        ast = list(fix_ast(fs.AST[cid]))
        prog = to_program(ast, stage=stage)
        ex = exact_check(stage, prog)
        cands.append((fs.SZ[cid], ast_text(ast), ex))
        print("CSEARCH_CANDIDATE blocks=%d exact=%s text=%s" % (fs.SZ[cid], json.dumps(ex, ensure_ascii=False), ast_text(ast)), flush=True)
        if ex["success"]:
            result, found_prog, found_blocks = "FOUND", prog, fs.SZ[cid]
            break
    if result is None:
        result = "NONE" if (ok and size_done >= limit and not fs.found) else "INCOMPLETE"
    if found_prog is not None:
        print("CSEARCH_PROGRAM " + json.dumps(found_prog, ensure_ascii=False))
        if a.emit_stage:
            print("CSEARCH_EMIT " + emit_stage(stage, a.emit_stage, [("c5_found", found_prog)]))
    print(("CONCEPT_SEARCH RESULT: %s stage=%s limit=%d mode=factored size_done=%d found_blocks=%s classes=%d pos_states=%d "
           "unsearched=%s time_s=%.1f") % (result, stage["stage_id"], limit, size_done, found_blocks or "-", len(fs.SZ), fs.n,
                                          ",".join(unsearched) or "-", time.time() - t0), flush=True)
    if a.json:
        with open(a.json, "w", encoding="utf-8") as f:
            json.dump({"result": result, "stage": stage["stage_id"], "mode": "factored", "no_nest": a.no_nest, "without": without,
                       "limit": limit, "size_done": size_done, "found_blocks": found_blocks, "program": found_prog,
                       "classes": len(fs.SZ), "pos_states": fs.n, "unsearched": unsearched, "candidates": cands,
                       "time_s": round(time.time() - t0, 1)}, f, ensure_ascii=False, indent=1)
    return {"FOUND": 1, "NONE": 0, "INCOMPLETE": 3}[result]


def selftest(stage, without, n, seed=1, log=print):
    """의미 사상 합성(탐색이 쓰는 것)과 정확 실행(boko_sim Runner — 명령 한도는 넉넉히)을 무작위 프로그램으로 대조한다.
    반환 (대조 수, 어긋남 수). 어긋남이 0이어야 탐색 결과(사상 기반)를 믿는다."""
    import random
    rnd = random.Random(seed)
    s = Search(stage, without, 99, 1e9, 60000, 3)
    sp = s.sp
    simple = []
    for b in SIMPLE:
        if b in s.blocks:
            if b in s.steps:
                simple += [(b, k) for k in s.steps[b][:4]]
            else:
                simple.append((b,))
    conds = [c for c in s.conds]

    def rnd_list(depth, k):
        out = []
        for _ in range(k):
            r = rnd.random()
            if depth < 2 and r < 0.35:
                kinds = [x for x in ("repeat_times", "repeat_until", "if", "if_else", "repeat_forever") if x in s.blocks]
                if kinds:
                    kd = rnd.choice(kinds)
                    body = rnd_list(depth + 1, rnd.randint(1, 3))
                    if kd == "repeat_times":
                        out.append((kd, rnd.choice(s.counts[:5]), tuple(body)))
                    elif kd == "repeat_forever":
                        out.append((kd, tuple(body)))
                        return out
                    elif conds:
                        C = rnd.choice(conds)
                        if kd == "if_else":
                            out.append((kd, C, tuple(body), tuple(rnd_list(depth + 1, rnd.randint(1, 2)))))
                        else:
                            out.append((kd, C, tuple(body)))
                    continue
            out.append(rnd.choice(simple))
        return out

    def ev(lst):
        m0, m1 = s.ident, s.ident
        for st in lst:
            a0, a1 = ev_stmt(st)
            m0, m1 = s._comp(m0, a0), s._comp(m1, a1)
        return m0, m1

    def ev_stmt(st):
        b = st[0]
        if b in SIMPLE:
            return s._prim(b, st[1]) if b in s.steps else s._prim(b)
        if b == "repeat_times":
            b0, b1 = ev(st[2])
            p0, p1 = s.ident, s.ident
            for _ in range(st[1]):
                p0, p1 = s._comp(p0, b0), s._comp(p1, b1)
            return p0, p1
        if b == "repeat_forever":
            b0, b1 = ev(st[1])
            m = s._loop_fix(b1, forever=True)
            return m, m
        C = st[1][0]
        if b == "repeat_until":
            b0, b1 = ev(st[2])
            return s._until(C, b0, b1)
        if b == "if":
            b0, b1 = ev(st[2])
            return s._if(C, b0, b1)
        t0, t1 = ev(st[2])
        e0, e1 = ev(st[3])
        return s._if(C, t0, t1, e0, e1)

    def to_ast(lst):
        out = []
        for st in lst:
            b = st[0]
            if b in ("repeat_until", "if"):
                out.append((b, st[1][2], tuple(to_ast(st[2]))))
            elif b == "if_else":
                out.append((b, st[1][2], tuple(to_ast(st[2])), tuple(to_ast(st[3]))))
            elif b == "repeat_times":
                out.append((b, st[1], tuple(to_ast(st[2]))))
            elif b == "repeat_forever":
                out.append((b, tuple(to_ast(st[1]))))
            else:
                out.append(st)
        return out
    bad = 0
    checked_succ = 0
    kidx = {k: i for i, k in enumerate(sp.keys)}
    sp_per = sp.per
    st2 = copy.deepcopy(stage)
    st2.setdefault("palette", {})["block_limits"] = {}
    st2["palette"]["max_blocks"] = 300
    for i in range(n):
        lst = rnd_list(0, rnd.randint(1, 6))
        m0, _ = ev(lst)
        r = m0[0]
        sem_ok = r == sp.WIN or (r < sp.n and s.G[r])
        prog = to_program(list(fix_ast(tuple(to_ast(lst)))), stage=stage)
        runner = bs.Runner(st2, prog, max_commands=100000, max_steps=10 ** 7)
        rr = runner.run()
        if rr["success"]:
            want = "WIN"
        elif rr["ended_by"] == "finished":
            k = _skey(runner.sim, sp_per)
            j = kidx.get(k)
            want = j if j is not None else sp.FAIL
        else:
            want = sp.FAIL
        got = "WIN" if sem_ok else r
        if got != want:
            bad += 1
            log("SELFTEST_MISMATCH sem=%s exact=%s ended=%s text=%s" % (got, want, rr["ended_by"], ast_text(to_ast(lst))))
        checked_succ += 1 if rr["success"] else 0
    log("SELFTEST stage=%s n=%d successes=%d mismatch=%d" % (stage["stage_id"], n, checked_succ, bad))
    return n, bad


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--stage", required=True)
    ap.add_argument("--without", default="")
    ap.add_argument("--limit", type=int)
    ap.add_argument("--time-s", type=float, default=600.0, help="크기 차례 전수 시간 상한")
    ap.add_argument("--top-time-s", type=float, default=600.0, help="맨 위 넓히기 시간 상한")
    ap.add_argument("--func-time-s", type=float, default=600.0, help="함수 가족 시간 상한")
    ap.add_argument("--max-mb", type=int, default=800, help="사상 저장 상한(MB) — 넘으면 그 크기는 미완")
    ap.add_argument("--max-states", type=int, default=60000)
    ap.add_argument("--cond-max", type=int, default=5)
    ap.add_argument("--functions", type=int, default=0, help="함수 가족: 본문 크기 2..F")
    ap.add_argument("--no-nest", action="store_true", help="반복 안에 반복을 두지 않는 문법(중첩 필수성 확인용)")
    ap.add_argument("--emit-stage")
    ap.add_argument("--json")
    ap.add_argument("--selftest", type=int, default=0, help="무작위 프로그램 N개로 의미 사상 합성 ↔ 정확 실행 대조만 하고 끝낸다")
    ap.add_argument("--mode", choices=["full", "factored", "seq"], default="full",
                    help="full = 관찰 동치 전체 문법 · factored = 감지 없는 열린 고리 문법(모으는 칸 분리) · seq = 순서 블록만")
    a = ap.parse_args(argv)
    stage = json.load(open(a.stage, encoding="utf-8"))
    without = [x for x in a.without.split(",") if x]
    pal = stage.get("palette") or {}
    limit = a.limit if a.limit is not None else int(pal.get("max_blocks") or stage["par"]["blocks"])
    if a.selftest:
        n, bad = selftest(stage, without, a.selftest)
        return 0 if bad == 0 else 1
    if a.mode != "full":
        return main_alt(a, stage, without, limit, a.mode)
    t0 = time.time()
    s = Search(stage, without, limit, a.time_s, a.max_states, a.cond_max, a.max_mb, a.no_nest)
    sp = s.sp
    unsearched = list(s.unsearched)
    if "function_define" in s.blocks and a.functions <= 0:
        unsearched.append("functions")
    print("CSEARCH stage=%s limit=%d no_nest=%s without=%s U_raw=%d U_alive=%d space_complete=%s s0_alive=%s blocks=%s limits=%s steps=%s counts=%s" % (
        stage["stage_id"], limit, a.no_nest, ",".join(without) or "-", sp.raw, sp.n, sp.complete, sp.alive0, ",".join(s.blocks),
        json.dumps(s.limits), s.steps["move_forward"], "%d..%d" % (min(s.counts), max(s.counts)) if s.counts else "-"), flush=True)
    result, found_prog, found_blocks = None, None, None
    size_done = 0
    verified = []

    def try_found(cids_or_seq, kind):
        nonlocal result, found_prog, found_blocks
        progs = []
        if kind == "cls":
            for cid in cids_or_seq:
                progs.append((s.SZ[cid], list(fix_ast(s.AST[cid]))))
        else:
            progs.append(cids_or_seq)
        for blocks, ast in progs:
            prog = to_program(ast, stage=stage)
            ex = exact_check(stage, prog)
            verified.append((blocks, ast_text(ast), ex))
            print("CSEARCH_CANDIDATE blocks=%d exact=%s text=%s" % (blocks, json.dumps(ex, ensure_ascii=False), ast_text(ast)), flush=True)
            if ex["success"]:
                result, found_prog, found_blocks = "FOUND", prog, blocks
                return True
        return False

    if not sp.complete:
        print("CSEARCH_NOTE state space capped at %d — results are not complete" % a.max_states)
    if not sp.alive0:
        result = "NONE"
    top_done = False
    max_stmt = 0
    if result is None:
        for size in range(1, limit + 1):
            ok = s.level(size)
            lv_lists = len(s.lists_by_size.get(size, [])) if ok else -1
            print("CSEARCH_LEVEL size=%d complete=%s stmts=%d lists=%d classes=%d t=%.1fs" % (
                size, ok, len(s.stmts_by_size.get(size, [])), lv_lists, len(s.SZ), time.time() - t0), flush=True)
            if s.found:
                if try_found(sorted(set(s.found), key=lambda c: s.SZ[c])[:20], "cls"):
                    size_done = size
                    break
                s.found = []
            if not ok:
                break
            size_done = size
            if size == limit:
                top_done = True      # 크기 max_blocks까지 전수 끝(함수 가족은 아래에서 따로)
                max_stmt = limit
                break
        if result is None and 1 <= size_done < limit:
            # 맨 위 넓히기: 크기 size_done+1 문장까지(따로 시간 상한)
            s.mem_capped = False
            s.deadline = time.time() + a.top_time_s / 2
            max_stmt = size_done
            if size_done + 1 <= limit:
                if s.stmts_only(size_done + 1):
                    max_stmt = size_done + 1
            s.mem_capped = False
            s.deadline = time.time() + a.top_time_s / 2
            r = s.top_dijkstra(max_stmt, limit)
            if r == "timeout":
                print("CSEARCH_TOP timeout")
            elif r is not None:
                blocks, seq = r
                if not try_found((blocks, list(fix_ast(tuple(seq)))), "seq"):
                    print("CSEARCH_TOP relaxed_only blocks=%d" % blocks)
                    top_done = False
            else:
                top_done = True
            print("CSEARCH_TOP max_stmt=%d limit=%d done=%s t=%.1fs" % (max_stmt, limit, top_done, time.time() - t0), flush=True)
    # 함수 가족
    func_note = "-"
    if result is None and a.functions > 0 and "function_define" in s.blocks and "function_call" in s.blocks:
        s.mem_capped = False
        s.deadline = time.time() + a.func_time_s
        func_note, fprog, fblocks = function_family(s, stage, limit, a.functions, max_stmt, try_found)
        if fprog is not None:
            result, found_prog, found_blocks = "FOUND", fprog, fblocks
    if result is None:
        # NONE = 크기 max_blocks까지 전수 끝. 그 밖(맨 위 넓히기만 끝남 포함)은 INCOMPLETE — 범위는 size_done·top_stmt_max·top_done
        # 맨 위 넓히기가 문장 크기 ≤ limit까지 끝났으면 크기 ≤ limit인 모든 프로그램을 덮는다(문장 하나 = 크기 ≤ limit)
        full_cover = size_done >= limit or (top_done and max_stmt >= limit)
        result = "NONE" if full_cover and sp.complete else "INCOMPLETE"
    if found_prog is not None:
        print("CSEARCH_PROGRAM " + json.dumps(found_prog, ensure_ascii=False))
        if a.emit_stage:
            print("CSEARCH_EMIT " + emit_stage(stage, a.emit_stage, [("c5_found", found_prog)]))
    line = ("CONCEPT_SEARCH RESULT: %s stage=%s limit=%d size_done=%d top_stmt_max=%d top_done=%s found_blocks=%s classes=%d "
            "U=%d unsearched=%s functions=%s time_s=%.1f") % (
        result, stage["stage_id"], limit, size_done, max_stmt, top_done, found_blocks if found_blocks else "-", len(s.SZ), sp.n,
        ",".join(unsearched) or "-", func_note, time.time() - t0)
    print(line, flush=True)
    if a.json:
        with open(a.json, "w", encoding="utf-8") as f:
            json.dump({"result": result, "stage": stage["stage_id"], "without": without, "limit": limit, "size_done": size_done,
                       "top_stmt_max": max_stmt, "top_done": top_done, "found_blocks": found_blocks, "program": found_prog,
                       "classes": len(s.SZ), "U": sp.n, "U_raw": sp.raw, "unsearched": unsearched, "functions": func_note,
                       "candidates": verified, "time_s": round(time.time() - t0, 1)}, f, ensure_ascii=False, indent=1)
    return {"FOUND": 1, "NONE": 0, "INCOMPLETE": 3}[result]


def function_family(s, stage, limit, fmax, max_stmt, try_found):
    """함수 본문 = 크기 2..fmax 목록 클래스. main = 맨 위 간선 + 부르기 꼴. 반환 요약 문자열."""
    sp = s.sp
    done_f = 0
    tried = 0
    for fsz in range(2, fmax + 1):
        if fsz not in s.lists_by_size:
            break
        budget = limit - 1 - fsz
        if budget < 2:
            break
        for fid in s.lists_by_size[fsz]:
            if s.timed_out():
                return "INCOMPLETE body<=%d tried=%d" % (done_f, tried), None, None
            tried += 1
            f0, f1 = s.M0[fid], s.M1[fid]
            start_cnt = s._add_cnt(s.CNT[fid], s._cnt("function_define"))
            fc = s._cnt("function_call")
            call = ("function_call", "f1")
            extra = [(1, f0, fc, call)]
            simples = [(sid, s.AST[sid][0]) for sid in s.stmts_by_size.get(1, [])]
            if "repeat_times" in s.blocks:
                crep = s._add_cnt(fc, s._cnt("repeat_times"))
                bodies = [(f0, (call,), fc, 1)]
                for sid, ast in simples:
                    bodies.append((s._comp(f0, s.M0[sid]), (call, ast), s._add_cnt(fc, s.CNT[sid]), 2))
                    bodies.append((s._comp(s.M0[sid], f0), (ast, call), s._add_cnt(fc, s.CNT[sid]), 2))
                for bm, bast, bc, bsz in bodies:
                    p = bm
                    cc = s._add_cnt(bc, s._cnt("repeat_times"))
                    for c in range(2, max(s.counts) + 1):
                        p = s._comp(p, bm)
                        if c in s.counts:
                            extra.append((1 + bsz, p, cc, ("repeat_times", c, bast)))
            for (C, cs, ca, cc) in s.conds:
                for kind in ("repeat_until", "if"):
                    if kind in s.blocks:
                        if kind == "if":
                            m, _ = s._if(C, f0, f1)
                        else:
                            m, _ = s._until(C, f0, f1)
                        extra.append((2 + cs, m, s._add_cnt(s._add_cnt(fc, cc), s._cnt(kind)), (kind, ca, (call,))))
            if "repeat_forever" in s.blocks:
                m = s._loop_fix(f1, forever=True)
                extra.append((2, m, s._add_cnt(fc, s._cnt("repeat_forever")), ("repeat_forever", (call,))))
            r = s.top_dijkstra(max_stmt, budget, extra=extra, start_cnt=start_cnt)
            if r == "timeout":
                return "INCOMPLETE body<=%d tried=%d" % (done_f, tried), None, None
            if r is not None:
                blocks, seq = r
                if any(x == call or (isinstance(x, tuple) and call in _flat(x)) for x in seq):
                    prog = to_program(list(fix_ast(tuple(seq))), funcs={"f1": list(fix_ast(s.AST[fid]))}, stage=stage)
                    ex = exact_check(stage, prog)
                    tb = blocks + 1 + fsz
                    print("CSEARCH_FUNC_CANDIDATE blocks=%d exact=%s f1={%s} main=%s" % (
                        tb, json.dumps(ex, ensure_ascii=False), ast_text(s.AST[fid]), ast_text(seq)), flush=True)
                    if ex["success"]:
                        return "FOUND blocks=%d" % tb, prog, tb
        done_f = fsz
    return "NONE body<=%d main_stmt<=%d tried=%d" % (done_f, max_stmt, tried), None, None


def _flat(x):
    out = []
    if isinstance(x, tuple):
        out.append(x)
        for y in x:
            if isinstance(y, tuple):
                out.extend(_flat(y))
    return out


if __name__ == "__main__":
    sys.exit(main())
