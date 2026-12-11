"""W4 개념 필수성 — 경계 있는 프로그램 전수 탐색(P5-C4, Phase 5 임시 — 시험한 것만 주장한다).

주어진 블록 집합(= 그 스테이지 팔레트에서 '확인하려는 개념'의 블록을 뺀 것)으로 만들 수 있는 프로그램을
블록 수 1..n 까지 **모두** 만들어 boko_sim 으로 돌리고, 스테이지 목표를 이루면서 프로그램 검증
(팔레트·max_blocks·block_limits)을 통과하는 것을 찾는다. 찾은 것이 없으면 "블록 n개 이하 전수 — 없음"이다.
n 은 계산 시간으로 정한 상한이라 max_blocks 보다 작을 수 있다(그 위는 주장하지 않는다 — verify 표에 n 을 적는다).

문법(DATA_MODEL §5.3 노드 모양 그대로, value_number 는 세지 않는다 — BD-3):
  문장 = 단위 명령(앞으로 k · 뒤로 k · 왼쪽 · 오른쪽 · 점프 · 손 · 기다리기) | N번 반복{…} | 계속 반복{…}
        | 될 때까지(조건){…} | 만약(조건){…} | 만약-아니면(조건){…}{…}
  조건 = 감지(막혔나? · 아이템? · 목표?) | 그리고·또는(조건, 조건) | 아니다(조건)
  리터럴 범위: 칸 수 1..max_steps, 반복 횟수 2..max_count(0·1번 반복은 같은 뜻의 더 짧은 프로그램이 있다).
함수·변수 블록은 문법에 없다(함수는 같은 코드의 다른 자리 재사용, 변수는 바뀌는 수 — 각 스테이지 표에 따로 적는다).
"""
from __future__ import annotations

import itertools
import time

from boko_sim import Runner, validate_program, count_blocks

SENSORS = {"sense_blocked": "blocked", "sense_item": "item", "sense_goal": "goal"}
LEAVES = ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact", "wait"]


TURN_PAIRS = {("turn_left", "turn_right"), ("turn_right", "turn_left")}


def redundant_pair(a, b):
    """같은 뜻의 더 짧은(또는 같은 크기) 프로그램이 따로 열거되는 이웃 쌍 — 빼도 '찾음/없음' 결론이 같다.
    앞으로 a; 앞으로 b = 앞으로 a+b(막히면 남은 단위를 건너뛰고 다시 해도 같은 칸에서 막힌다 — 컨베이어·구름 없는 W4 보드),
    왼쪽; 오른쪽 = 아무것도 안 함, 손; 손 = 손(두 번째는 같은 칸에서 할 것이 없다 — 문을 연 뒤 앞 칸 손은 예외지만 W4 보드에
    '문 앞 아이템'이 없다)."""
    if a[0] == b[0] and a[0] in ("move_forward", "move_backward"):
        return True
    if (a[0], b[0]) in TURN_PAIRS:
        return True
    if a[0] == "interact" and b[0] == "interact":
        return True
    return False


class Enum:
    def __init__(self, blocks, max_steps=9, max_count=9):
        self.b = set(blocks)
        self.max_steps = max_steps
        self.max_count = max_count
        self._st = {}
        self._sl = {}
        self._cond = {}
        self.seq = 0

    def nid(self):
        self.seq += 1
        return "n%d" % self.seq

    # 조건식(크기 n)
    def conds(self, n):
        if n in self._cond:
            return self._cond[n]
        out = []
        if n == 1:
            out = [("s", s) for s in SENSORS if s in self.b]
        else:
            if "logic_not" in self.b:
                out += [("not", c) for c in self.conds(n - 1)]
            for op in ("logic_and", "logic_or"):
                if op in self.b:
                    for a in range(1, n - 1):
                        for x in self.conds(a):
                            for y in self.conds(n - 1 - a):
                                out.append((op, x, y))
        self._cond[n] = out
        return out

    # 문장(크기 n)
    def stmts(self, n):
        if n in self._st:
            return self._st[n]
        out = []
        if n == 1:
            for l in LEAVES:
                if l not in self.b:
                    continue
                if l in ("move_forward", "move_backward"):
                    out += [(l, k) for k in range(1, self.max_steps + 1)]
                else:
                    out.append((l,))
        else:
            if "repeat_times" in self.b:
                for body in self.lists(n - 1):
                    for c in range(2, self.max_count + 1):
                        out.append(("repeat_times", c, body))
            if "repeat_forever" in self.b:
                for body in self.lists(n - 1):
                    out.append(("repeat_forever", body))
            for cn in range(1, n - 1):
                cs = self.conds(cn)
                if not cs:
                    continue
                rest = n - 1 - cn
                for c in cs:
                    for body in self.lists(rest):
                        if "repeat_until" in self.b:
                            out.append(("repeat_until", c, body))
                        if "if" in self.b:
                            out.append(("if", c, body))
                    if "if_else" in self.b:
                        for a in range(1, rest):
                            for t in self.lists(a):
                                for e in self.lists(rest - a):
                                    out.append(("if_else", c, t, e))
        self._st[n] = out
        return out

    # 문장 목록(크기 n)
    def lists(self, n):
        if n in self._sl:
            return self._sl[n]
        out = [(s,) for s in self.stmts(n)]
        for a in range(1, n):
            for s in self.stmts(a):
                for rest in self.lists(n - a):
                    if not redundant_pair(s, rest[0]):
                        out.append((s,) + rest)
        self._sl[n] = out
        return out

    # 내부 표현 → boko.program
    def to_node(self, s):
        k = s[0]
        n = {"node_id": self.nid(), "block_id": k}
        if k in ("move_forward", "move_backward"):
            n["params"] = {"steps": s[1]}
        elif k == "repeat_times":
            n["params"] = {"count": s[1]}
            n["body"] = [self.to_node(x) for x in s[2]]
        elif k == "repeat_forever":
            n["body"] = [self.to_node(x) for x in s[1]]
        elif k in ("repeat_until", "if"):
            n["condition"] = self.to_cond(s[1])
            n["then" if k == "if" else "body"] = [self.to_node(x) for x in s[2]]
        elif k == "if_else":
            n["condition"] = self.to_cond(s[1])
            n["then"] = [self.to_node(x) for x in s[2]]
            n["else"] = [self.to_node(x) for x in s[3]]
        return n

    def to_cond(self, c):
        if c[0] == "s":
            return {"node_id": self.nid(), "block_id": c[1]}
        if c[0] == "not":
            return {"node_id": self.nid(), "block_id": "logic_not", "operand": self.to_cond(c[1])}
        return {"node_id": self.nid(), "block_id": c[0], "left": self.to_cond(c[1]), "right": self.to_cond(c[2])}

    def program(self, lst, variables=None):
        self.seq = 0
        main = [self.to_node(x) for x in lst]
        return {"format": "boko.program", "schema_version": 1, "next_node_seq": self.seq + 1,
                "variables": variables or [], "functions": [], "main": main}


def search(stage, blocks, n_max, max_steps=9, max_count=9, time_budget=600.0, variables=None):
    """블록 수 1..n_max 전수. 반환: dict(n_done, tried, hits(최대 5개 — 사람이 읽는 꼴), seconds, complete)."""
    en = Enum(blocks, max_steps, max_count)
    t0 = time.time()
    tried, hits, n_done = 0, [], 0
    mb = stage["palette"].get("max_blocks")
    lim = (stage.get("execution_limits") or {}).get("max_commands", 300)
    for n in range(1, n_max + 1):
        if mb is not None and n > mb:
            break
        progs = en.lists(n)
        if time.time() - t0 > time_budget:
            return dict(n_done=n_done, tried=tried, hits=hits, seconds=round(time.time() - t0, 1), complete=False)
        for lst in progs:
            p = en.program(lst, variables)
            tried += 1
            if validate_program(stage, p):
                continue
            r = Runner(stage, p, max_commands=lim, max_steps=2000).run()
            if r["success"]:
                if len(hits) < 5:
                    hits.append(dict(blocks=count_blocks(p), commands=r["commands_executed"], program=lst))
            if tried % 200000 == 0 and time.time() - t0 > time_budget:
                return dict(n_done=n_done, tried=tried, hits=hits, seconds=round(time.time() - t0, 1), complete=False)
        n_done = n
    return dict(n_done=n_done, tried=tried, hits=hits, seconds=round(time.time() - t0, 1), complete=True)
