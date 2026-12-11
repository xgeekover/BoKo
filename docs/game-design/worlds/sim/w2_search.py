"""W2 로보 공장섬 — 경계 있는 프로그램 탐색: par 최적성 · 개념 필수성(P5-C2 — 월드 전용 파일).

    PYTHONDONTWRITEBYTECODE=1 python3 w2_search.py [--stages s01,s02] [--budget N] [--selftest-only]

무엇을 하나(시험한 범위만 주장한다 — REQ-WORLD-016 · GAME_DESIGN §5.1-4 · PHASE5_PLAN 위험 D-2):
1. **자기 점검**: 이 파일의 빠른 해석기 = Phase 0 기준 시뮬레이터 `boko_sim.Runner`(CODING_ENGINE §8)와 같은 결과인지
   — 모든 기준 해답 + 스테이지마다 무작위 프로그램 N개(성공·실패 코드·블록·명령·끝 칸). 다르면 탐색 결과를 믿지 않는다.
2. **순서 블록만**(반복 없음, L1): 블록 ≤ `max_blocks` 안에 풀이가 있는지 — 상태 탐색(완전, 걸음 1~가로세로 긴 변−1).
3. **전수 탐색**(반복·중첩·계속 반복 포함): 블록 ≤ B인 모든 정규형 프로그램 중 사전식 최소 (블록, 명령).
   B ≥ par.blocks면 "par = 최소"를 증명(아래 범위 안), B < par.blocks면 "블록 ≤ B에는 풀이 없음"만.
4. **개념별 제한 탐색**: 중첩 없이(반복 몸체에 반복 없음) · '계속 반복' 없이 — 블록 ≤ `max_blocks` 안 풀이 유무.

탐색 범위(모두 결과 줄에 적는다): 걸음 1~(긴 변−1) · 반복 횟수 2~20 · 명령 ≤ 스테이지 `max_commands`.
정규형(같은 결과에 블록이 더 드는 꼴은 빼도 최소가 바뀌지 않는다 — 근거는 각 줄 주석): 점프 = 평지에서 '앞으로(1)'과 같음 ·
같은 쪽 걸음 둘 잇기·앞뒤 걸음 잇기(컨베이어 없는 보드) · 돌기 상쇄·세 번 돌기 · 손 두 번 잇기 · 반복 1번·0번 · 몸체가 블록 하나뿐인 반복 ·
맨 바깥에서 아무것도 바꾸지 않는 손 · 첫 바퀴에서 상태가 그대로인 반복.
"""
import json
import os
import random
import sys
import time

from boko_sim import Runner
from build2 import build2
from w2_build import sim_stage, stage_json
from w2_stages import STAGES

DIRS = [(0, -1), (1, 0), (0, 1), (-1, 0)]   # N E S W
FIDX = {"N": 0, "E": 1, "S": 2, "W": 3}


class Fail(Exception):
    pass


class Success(Exception):
    pass


class TimeUp(Exception):
    pass


class Board:
    """W2 메커닉만(ground·void·wall·goal · device · switch → bridge/conveyor · conveyor · coin). 높이는 모두 0이어야 한다."""

    def __init__(self, sim):
        b = sim["board"]
        self.w, self.d = b["size"]
        assert not b.get("heights"), "w2_search: 높이 보드는 지원하지 않음"
        self.tile = [list(r) for r in b["tiles"]]
        self.dev = {}       # cell -> bit
        self.sw = {}        # cell -> bit
        self.bridge = {}    # cell -> switch bit
        self.conv = {}      # cell -> (dir_idx, switch bit | None)
        nd = 0
        ents = sim["entities"]
        for e in ents:
            if e["type"] == "device":
                self.dev[tuple(e["cell"])] = nd
                nd += 1
        self.devmask = (1 << nd) - 1
        sbit = nd
        sw_of = {}
        for e in ents:
            if e["type"] == "switch":
                self.sw[tuple(e["cell"])] = sbit
                for t in e.get("params", {}).get("links", []):
                    sw_of[t] = sbit
                sbit += 1
        for e in ents:
            c = tuple(e["cell"])
            if e["type"] == "bridge":
                assert e["id"] in sw_of and e.get("state", "retracted") == "retracted"
                self.bridge[c] = sw_of[e["id"]]
            elif e["type"] == "conveyor":
                link = sw_of.get(e["id"])
                assert (link is None) == (e.get("state", "on") == "on"), "연결된 컨베이어는 꺼짐에서 시작"
                self.conv[c] = (FIDX[e["params"]["dir"]], link)
            elif e["type"] not in ("device", "switch", "coin"):
                raise ValueError("w2_search: 모르는 엔티티 " + e["type"])
        self.reach = None
        self.need_dev = False
        for g in sim["goals"]["list"]:
            if g["type"] == "reach":
                self.reach = tuple(g["cell"])
            elif g["type"] == "activate_all" and g["entity_type"] == "device":
                self.need_dev = True
            else:
                raise ValueError("w2_search: 모르는 목표 " + g["type"])
        self.on_met = sim["goals"].get("evaluate", "on_program_end") == "on_goals_met"
        assert not self.on_met
        x, z = sim["actor"]["start"]["cell"]
        self.start = (x, z, FIDX[sim["actor"]["start"]["facing"]], 0)
        self.has_conv = bool(self.conv)
        self.kmax = max(self.w, self.d) - 1

    def goal(self, s):
        x, z, f, m = s
        if self.need_dev and (m & self.devmask) != self.devmask:
            return False
        if self.reach is not None and (x, z) != self.reach:
            return False
        return True

    def _cell_kind(self, c, m):
        """'out' · 'wall' · 'fall' · 'ok'"""
        x, z = c
        if not (0 <= x < self.w and 0 <= z < self.d):
            return "out"
        t = self.tile[z][x]
        if t == "#":
            return "wall"
        if t == "_":
            b = self.bridge.get(c)
            if b is not None and (m >> b) & 1:
                return "ok"
            return "fall"
        return "ok"

    def _conv_on(self, c, m):
        cv = self.conv.get(c)
        if cv is None:
            return None
        d, link = cv
        if link is None or (m >> link) & 1:
            return d
        return None

    def move(self, s, back):
        """단위 이동 1(§8.4 M1~M6 + ENTER 컨베이어 §8.6). 반환 (새 상태, 'ok'|'blocked'), 떨어지면 Fail."""
        x, z, f, m = s
        d = (f + 2) % 4 if back else f
        dx, dz = DIRS[d]
        t = (x + dx, z + dz)
        k = self._cell_kind(t, m)
        if k == "wall":
            return s, "blocked"
        if k in ("out", "fall"):
            raise Fail("fell_void")
        cur = t
        seen = {cur}
        while True:
            cd = self._conv_on(cur, m)
            if cd is None:
                break
            ddx, ddz = DIRS[cd]
            n = (cur[0] + ddx, cur[1] + ddz)
            kn = self._cell_kind(n, m)
            if kn == "out":
                raise Fail("fell_void")
            if kn == "wall":
                break
            if n in seen and n in self.conv:
                raise Fail("conveyor_loop")
            seen.add(n)
            cur = n
            if kn == "fall":
                raise Fail("fell_void")
        return (cur[0], cur[1], f, m), "ok"

    def interact(self, s):
        x, z, f, m = s
        c = (x, z)
        b = self.dev.get(c)
        if b is not None:
            if not (m >> b) & 1:
                return (x, z, f, m | (1 << b)), True
            return s, False
        b = self.sw.get(c)
        if b is not None:
            return (x, z, f, m ^ (1 << b)), True
        return s, False


class Ctx:
    __slots__ = ("cmds", "fdepth", "maxc")

    def __init__(self, cmds, fdepth, maxc):
        self.cmds, self.fdepth, self.maxc = cmds, fdepth, maxc


def _cmd(bd, ctx, s):
    ctx.cmds += 1
    if ctx.cmds > ctx.maxc:
        raise Fail("command_limit")


def exec_stmt(bd, st, s, ctx):
    op = st[0]
    if op == "F" or op == "B":
        for _ in range(st[1]):
            _cmd(bd, ctx, s)
            s, status = bd.move(s, op == "B")
            if ctx.fdepth and bd.goal(s):
                raise Success(s)
            if status == "blocked":
                break                      # VM-R3
        return s
    if op == "L" or op == "R":
        _cmd(bd, ctx, s)
        x, z, f, m = s
        s = (x, z, (f + (1 if op == "R" else 3)) % 4, m)
        if ctx.fdepth and bd.goal(s):
            raise Success(s)
        return s
    if op == "I":
        _cmd(bd, ctx, s)
        s, _ = bd.interact(s)
        if ctx.fdepth and bd.goal(s):
            raise Success(s)
        return s
    if op == "T":
        for _ in range(st[1]):
            for b in st[2]:
                s = exec_stmt(bd, b, s, ctx)
        return s
    if op == "V":
        ctx.fdepth += 1
        seen = set()
        try:
            while True:
                if bd.goal(s):
                    raise Success(s)
                if s in seen:
                    raise Fail("endless_loop")
                seen.add(s)
                for b in st[1]:
                    s = exec_stmt(bd, b, s, ctx)
        finally:
            ctx.fdepth -= 1
    raise ValueError(op)


def run_program(bd, prog, maxc):
    """전체 프로그램 실행 → (success, cmds, end_state). on_program_end."""
    ctx = Ctx(0, 0, maxc)
    s = bd.start
    try:
        for st in prog:
            s = exec_stmt(bd, st, s, ctx)
    except Fail:
        return False, ctx.cmds, None
    except Success as e:
        return True, ctx.cmds, e.args[0]
    return bd.goal(s), ctx.cmds, s


def blocks_of(prog):
    n = 0
    for st in prog:
        n += 1
        if st[0] == "T":
            n += blocks_of(st[2])
        elif st[0] == "V":
            n += blocks_of(st[1])
    return n


def to_dsl(prog):
    """탐색 꼴 → build2 DSL(boko_sim 대조·문서 표기용)."""
    out = []
    for st in prog:
        op = st[0]
        if op == "F":
            out.append(("fwd", st[1]))
        elif op == "B":
            out.append(("back", st[1]))
        elif op == "L":
            out.append(("left",))
        elif op == "R":
            out.append(("right",))
        elif op == "I":
            out.append(("interact",))
        elif op == "T":
            out.append(("repeat", st[1], to_dsl(st[2])))
        elif op == "V":
            out.append(("forever", to_dsl(st[1])))
    return out


def text(prog):
    ko = {"L": "왼쪽", "R": "오른쪽", "I": "손"}
    parts = []
    for st in prog:
        op = st[0]
        if op == "F":
            parts.append("앞으로(%d)" % st[1])
        elif op == "B":
            parts.append("뒤로(%d)" % st[1])
        elif op in ko:
            parts.append(ko[op])
        elif op == "T":
            parts.append("반복 %d번{ %s }" % (st[1], text(st[2])))
        elif op == "V":
            parts.append("계속{ %s }" % text(st[1]))
    return "; ".join(parts)


# ---------------- 탐색 ----------------
class Search:
    def __init__(self, bd, maxc, allow_loops=True, allow_nested=True, allow_forever=True, max_count=20):
        self.bd, self.maxc = bd, maxc
        self.allow_loops, self.allow_nested, self.allow_forever = allow_loops, allow_nested, allow_forever
        self.max_count = max_count
        self.prims = [("F", k) for k in range(1, bd.kmax + 1)] + [("B", k) for k in range(1, bd.kmax + 1)] + [("L",), ("R",), ("I",)]
        self.best = None          # (blocks, cmds, prog)
        self.nodes = 0
        self.deadline = None
        self.timed_out = False

    def _canon(self, prev, prev2, p):
        if prev is None:
            return True
        a, b = prev[0], p[0]
        if a in "FB" and b in "FB":
            if a == b:
                return False       # 같은 쪽 걸음 잇기 = 걸음 수 합친 한 블록(명령 ≤)
            if not self.bd.has_conv:
                return False       # 앞뒤 걸음 잇기 = 한 걸음 블록 또는 없음(컨베이어 없으면 지나간 칸 효과 없음)
        if a in "LR" and b in "LR":
            if a != b or a == "R":
                return False       # 상쇄 · 오른쪽 두 번 = 왼쪽 두 번(같은 결과 · 같은 명령)
            if prev2 is not None and prev2[0] == "L":
                return False       # 왼쪽 세 번 = 오른쪽
        if a == "I" and b == "I":
            return False           # 두 번째 손 = 아무 일 없음(장치) 또는 되돌림(스위치)
        if a in "LR" and b == "I":
            return False           # W2에는 앞 칸 상호작용 대상이 없다 → 손과 돌기는 순서를 바꿔도 같다
        return True

    def _record(self, blocks, cmds, prog):
        if self.best is None or (blocks, cmds) < self.best[:2]:
            self.best = (blocks, cmds, prog)

    def _bound_ok(self, blocks, cmds):
        return self.best is None or (blocks, cmds) < self.best[:2]

    def gen_stmts(self, s, cmds, r, prev, prev2, fdepth, acc, top, depth):
        """상태 s에서 비용 ≤ r인 문장들 → (stmt, cost, s2, cmds2, terminal)."""
        bd = self.bd
        for p in self.prims:
            if not self._canon(prev, prev2, p):
                continue
            ctx = Ctx(cmds, fdepth, self.maxc)
            try:
                s2 = exec_stmt(bd, p, s, ctx)
            except Fail:
                continue
            except Success:
                yield p, 1, None, ctx.cmds, True
                continue
            if top and p[0] == "I" and s2 == s:
                continue           # 맨 바깥 빈손
            yield p, 1, s2, ctx.cmds, False
        if not self.allow_loops or r < 3 or (depth > 0 and not self.allow_nested):
            return
        # 반복 n번{몸체}: 몸체 비용 ≥ 2
        for body, bcost, s1, c1, term in self.gen_seq(s, cmds, r - 1, fdepth, acc + 1, depth + 1):
            if term:
                continue           # (계속 반복 안) 첫 바퀴에서 이미 성공 = 몸체만으로도 같은 성공(블록 더 적음)
            if bcost < 2 or len(body) < 2 and body[0][0] in "TV":
                continue           # 몸체가 블록 하나 · 몸체가 반복 하나 = 합친 꼴과 같음
            if s1 == s:
                continue           # 첫 바퀴에 아무것도 안 바뀜
            sk, ck = s1, c1
            for n in range(2, self.max_count + 1):
                ctx = Ctx(ck, fdepth, self.maxc)
                try:
                    for b in body:
                        sk = exec_stmt(bd, b, sk, ctx)
                except Fail:
                    break
                except Success:
                    yield ("T", n, body), 1 + bcost, None, ctx.cmds, True
                    break
                ck = ctx.cmds
                yield ("T", n, body), 1 + bcost, sk, ck, False
        # 계속{몸체}
        if self.allow_forever:
            for body, bcost, s1, c1, term in self.gen_seq(s, cmds, r - 1, fdepth + 1, acc + 1, depth + 1):
                if term:
                    yield ("V", body), 1 + bcost, None, c1, True
                    continue
                if len(body) == 1 and body[0][0] in "TV":
                    continue
                ctx = Ctx(cmds, fdepth, self.maxc)
                try:
                    exec_stmt(bd, ("V", body), s, ctx)
                except Fail:
                    continue
                except Success:
                    yield ("V", body), 1 + bcost, None, ctx.cmds, True

    def gen_seq(self, s, cmds, r, fdepth, acc, depth, prev=None, prev2=None, prefix=(), pcost=0):
        """몸체 후보(비지 않은 문장 열 — 첫 바퀴를 s에서 실행) → (body, cost, s_end, cmds_end, terminal)."""
        for st, cost, s2, c2, term in self.gen_stmts(s, cmds, r, prev, prev2, fdepth, acc + pcost, False, depth):
            body = prefix + (st,)
            self.nodes += 1
            if self.deadline is not None and (self.nodes & 1023) == 0 and time.time() > self.deadline:
                raise TimeUp()
            if term:
                yield body, pcost + cost, None, c2, True
                continue
            yield body, pcost + cost, s2, c2, False
            if r - cost >= 1:
                yield from self.gen_seq(s2, c2, r - cost, fdepth, acc, depth, st, prev, body, pcost + cost)

    def run(self, budget, time_limit=None):
        """블록 ≤ budget 전수 — 맨 바깥 상태 메모(같은 상태에 (블록, 명령)이 더 나쁘게 오면 자른다)."""
        bd = self.bd
        memo = {}
        t0 = time.time()
        self.timed_out = False
        self.deadline = t0 + time_limit if time_limit else None

        def dfs(s, used, cmds, prog, prev, prev2):
            if self.deadline is not None and time.time() > self.deadline:
                raise TimeUp()
            if bd.goal(s):
                self._record(used, cmds, prog)
                return
            if used >= budget or not self._bound_ok(used + 1, 0):
                return
            old = memo.get(s)
            if old is not None and old <= (used, cmds):
                return
            memo[s] = (used, cmds)
            cands = list(self.gen_stmts(s, cmds, budget - used, prev, prev2, 0, used, True, 0))
            cands.sort(key=lambda c: (c[1], c[3]))
            for st, cost, s2, c2, term in cands:
                if term:
                    self._record(used + cost, c2, prog + (st,))
                    continue
                if not self._bound_ok(used + cost, c2):
                    continue
                dfs(s2, used + cost, c2, prog + (st,), st, prev)

        try:
            dfs(bd.start, 0, 0, (), None, None)
        except TimeUp:
            self.timed_out = True     # 시간 한도 — 찾은 것이 있어도 최소라고 주장하지 않는다
        return self.best


# ---------------- 자기 점검 ----------------
def rand_prog(rng, bd, size, allow_forever):
    prims = [("F", k) for k in range(1, bd.kmax + 1)] + [("B", k) for k in range(1, 3)] + [("L",), ("R",), ("I",)] * 2

    def seq(n, depth):
        out = []
        while n > 0:
            roll = rng.random()
            if n >= 3 and depth < 2 and roll < 0.25:
                k = rng.randint(2, min(n - 1, 6))
                out.append(("T", rng.randint(2, 7), tuple(seq(k, depth + 1))))
                n -= k + 1
            elif n >= 2 and allow_forever and depth < 2 and roll < 0.33:
                k = rng.randint(1, min(n - 1, 6))
                out.append(("V", tuple(seq(k, depth + 1))))
                n -= k + 1
            else:
                out.append(rng.choice(prims))
                n -= 1
        return out
    return tuple(seq(size, 0))


def selftest(st, n_random, rng):
    d, sim = stage_json(st)
    maxc = d["execution_limits"]["max_commands"]
    bd = Board(sim)
    bad = []
    progs = []
    for sol in st["solutions"]:
        progs.append(("ref:" + sol[0], None, sol[1]))
    allow_forever = "repeat_forever" in st["palette"]
    for i in range(n_random):
        p = rand_prog(rng, bd, rng.randint(1, 9), allow_forever)
        progs.append(("rand%d" % i, p, to_dsl(p)))
    for name, p, dsl in progs:
        ref = Runner(sim, build2(dsl), max_commands=maxc).run()
        # boko_sim은 endless_loop를 따로 보지 않고 한도에서 끝난다 — 성공 여부·성공 때 명령 수를 대조한다
        if p is None:
            continue
        ok, cmds, endst = run_program(bd, p, maxc)
        rsucc = ref["success"]
        if ok != rsucc or (ok and (cmds != ref["commands_executed"] or (endst[0], endst[1]) != tuple(ref["final_cell"]))):
            bad.append((name, text(p), ok, cmds, rsucc, ref["commands_executed"], ref["failure_code"]))
        if blocks_of(p) != ref["blocks_used"]:
            bad.append((name, "blocks", blocks_of(p), ref["blocks_used"]))
    # 기준 해답: 빠른 해석기로도 돌린다(DSL → 탐색 꼴)
    for sol in st["solutions"]:
        p = from_dsl(sol[1])
        ref = Runner(sim, build2(sol[1]), max_commands=maxc).run()
        ok, cmds, _ = run_program(bd, p, maxc)
        if ok != ref["success"] or (ok and cmds != ref["commands_executed"]):
            bad.append(("ref:" + sol[0], ok, cmds, ref["success"], ref["commands_executed"]))
    return len(progs), bad


def from_dsl(seq):
    out = []
    for it in seq:
        op = it[0]
        if op == "fwd":
            out.append(("F", it[1] if len(it) > 1 else 1))
        elif op == "back":
            out.append(("B", it[1] if len(it) > 1 else 1))
        elif op == "left":
            out.append(("L",))
        elif op == "right":
            out.append(("R",))
        elif op == "interact":
            out.append(("I",))
        elif op == "repeat":
            out.append(("T", it[1], tuple(from_dsl(it[2]))))
        elif op == "forever":
            out.append(("V", tuple(from_dsl(it[1]))))
        else:
            raise ValueError(op)
    return tuple(out)


def main(argv):
    only = None
    budget_cap = None
    n_random = 400
    time_limit = 900
    selftest_only = False
    concept_cap = None
    i = 0
    while i < len(argv):
        a = argv[i]
        if a == "--stages":
            only = set(argv[i + 1].split(","))
            i += 2
        elif a == "--budget":
            budget_cap = int(argv[i + 1])
            i += 2
        elif a == "--random":
            n_random = int(argv[i + 1])
            i += 2
        elif a == "--time":
            time_limit = int(argv[i + 1])
            i += 2
        elif a == "--concept-budget":
            concept_cap = int(argv[i + 1])
            i += 2
        elif a == "--selftest-only":
            selftest_only = True
            i += 1
        else:
            i += 1
    rng = random.Random(20261212)
    results = {}
    total_bad = 0
    for st in STAGES:
        if only and st["loc"] not in only:
            continue
        loc = st["loc"]
        n, bad = selftest(st, n_random, rng)
        total_bad += len(bad)
        print("SELFTEST %s programs=%d mismatches=%d" % (loc, n, len(bad)), flush=True)
        for b in bad[:5]:
            print("  MISMATCH", b)
        if selftest_only:
            continue
        d, sim = stage_json(st)
        maxc = d["execution_limits"]["max_commands"]
        par = d["par"]
        mb = st["max_blocks"]
        bd = Board(sim)
        res = {"par": par, "max_blocks": mb, "max_commands": maxc, "kmax": bd.kmax}
        # 2. 순서 블록만
        t = time.time()
        s1 = Search(bd, maxc, allow_loops=False)
        b1 = s1.run(mb)
        res["l1_only"] = {"budget": mb, "found": None if b1 is None else [b1[0], b1[1], text(b1[2])],
                          "nodes": s1.nodes, "sec": round(time.time() - t, 1)}
        print("L1ONLY %s max_blocks=%d -> %s (%.1fs)" % (loc, mb, "없음" if b1 is None else "%d/%d %s" % b1[:2] + (text(b1[2]),),
                                                           time.time() - t), flush=True)
        # 3. 전수(블록 ≤ B)
        B = par["blocks"] if budget_cap is None else min(par["blocks"], budget_cap)
        t = time.time()
        s3 = Search(bd, maxc, allow_forever="repeat_forever" in st["palette"])
        b3 = s3.run(B, time_limit)
        res["exhaustive"] = {"budget": B, "timed_out": s3.timed_out,
                             "found": None if b3 is None else [b3[0], b3[1], text(b3[2])],
                             "nodes": s3.nodes, "sec": round(time.time() - t, 1)}
        verdict = ("par 최소 증명" if (b3 is not None and not s3.timed_out and b3[:2] == (par["blocks"], par["commands"]) and B >= par["blocks"])
                   else ("더 짧은 풀이!" if b3 is not None and b3[:2] < (par["blocks"], par["commands"]) else
                         ("블록 ≤ %d 풀이 없음" % B if b3 is None and not s3.timed_out else "시간 한도")))
        res["exhaustive"]["verdict"] = verdict
        print("EXHAUSTIVE %s budget=%d -> %s · %s (nodes=%d, %.1fs%s)" % (
            loc, B, "없음" if b3 is None else "%d/%d %s" % (b3[0], b3[1], text(b3[2])), verdict, s3.nodes,
            time.time() - t, ", 시간 한도" if s3.timed_out else ""), flush=True)
        # 4. 개념별
        if loc in ("s06", "s07", "s09"):
            t = time.time()
            cb = mb if concept_cap is None else min(mb, concept_cap)
            s4 = Search(bd, maxc, allow_nested=False, allow_forever=False)
            b4 = s4.run(cb, time_limit)
            res["no_nesting"] = {"budget": cb, "timed_out": s4.timed_out,
                                 "found": None if b4 is None else [b4[0], b4[1], text(b4[2])], "nodes": s4.nodes,
                                 "sec": round(time.time() - t, 1)}
            print("NONEST %s budget=%d -> %s (nodes=%d, %.1fs%s)" % (
                loc, cb, "없음" if b4 is None else "%d/%d %s" % (b4[0], b4[1], text(b4[2])), s4.nodes, time.time() - t,
                ", 시간 한도" if s4.timed_out else ""), flush=True)
        if "repeat_forever" in st["palette"]:
            t = time.time()
            cb = mb if concept_cap is None else min(mb, concept_cap)
            s5 = Search(bd, maxc, allow_forever=False)
            b5 = s5.run(cb, time_limit)
            res["no_forever"] = {"budget": cb, "timed_out": s5.timed_out,
                                 "found": None if b5 is None else [b5[0], b5[1], text(b5[2])], "nodes": s5.nodes,
                                 "sec": round(time.time() - t, 1)}
            print("NOFOREVER %s budget=%d -> %s (nodes=%d, %.1fs%s)" % (
                loc, cb, "없음" if b5 is None else "%d/%d %s" % (b5[0], b5[1], text(b5[2])), s5.nodes, time.time() - t,
                ", 시간 한도" if s5.timed_out else ""), flush=True)
        results[loc] = res
    if not selftest_only:
        out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "out", "w2_search.json")
        prev = {}
        if os.path.exists(out):
            prev = json.load(open(out, encoding="utf-8"))
        prev.update(results)
        with open(out, "w", encoding="utf-8") as f:
            json.dump(prev, f, ensure_ascii=False, indent=1, sort_keys=True)
            f.write("\n")
    print("W2_SEARCH RESULT: %s selftest_mismatches=%d stages=%d" % ("PASS" if total_bad == 0 else "FAIL", total_bad, len(results)))
    return 0 if total_bad == 0 else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
