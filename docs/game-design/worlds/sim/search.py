"""L1 순차 프로그램의 사전식 최소 (블록 수, 명령 수) 탐색 — par 검증용.

상태 = Sim.snapshot_key(). 간선 = L1 블록 하나(move_forward(k), move_backward(k), turn_*, jump, interact, wait).
목표를 모두 채운 상태에 처음 도달한 비용이 최적.
- on_program_end: 블록의 모든 단위를 실행한 뒤 목표 확인.
- on_goals_met(EC-G4, DATA_MODEL §7.5): 단위 명령마다 목표를 확인하고 채워지면 그 자리에서 끝(남은 단위·블록 실행 안 함).
v0.3(수정 라운드 1): `steps` 범위 = 1..max_steps ∩ palette.input_limits(DATA_MODEL §7.6 — R1-002).
"""
import copy
import heapq
import itertools

LAST_LIMITED = False

from boko_sim import Sim, input_range

BLOCKS = {
    "move_forward": lambda k: [("move", "forward")] * k,
    "move_backward": lambda k: [("move", "backward")] * k,
    "turn_left": lambda k: [("turn", "left")],
    "turn_right": lambda k: [("turn", "right")],
    "jump": lambda k: [("jump", None)],
    "interact": lambda k: [("interact", None)],
    "wait": lambda k: [("wait", None)],
}


def successors(stage, max_steps):
    palette = stage["palette"]["blocks"]
    out = []
    for b in palette:
        if b in ("move_forward", "move_backward"):
            lo, hi = input_range(stage, b, "steps", 1, max_steps)
            for k in range(lo, hi + 1):
                out.append((b, k))
        elif b in BLOCKS:
            out.append((b, 1))
    return out


def optimal(stage, max_steps=9, max_blocks=20, limit_states=400000):
    start = Sim(stage)
    succ = successors(stage, max_steps)
    on_met = stage["goals"].get("evaluate", "on_program_end") == "on_goals_met"
    cnt = itertools.count()
    pq = [((0, 0), next(cnt), start, [])]
    best = {start.snapshot_key(): (0, 0)}
    explored = 0
    global LAST_LIMITED
    LAST_LIMITED = False
    while pq:
        cost, _, sim, prog = heapq.heappop(pq)
        if best.get(sim.snapshot_key(), (99, 99)) < cost:
            continue
        if all(sim.goal_status()):
            return cost, prog
        explored += 1
        if explored > limit_states:
            LAST_LIMITED = True
            continue
        if cost[0] >= max_blocks:
            continue
        for b, k in succ:
            s2 = copy.deepcopy(sim)
            s2.warnings = []
            n = 0
            for c, a in BLOCKS[b](k):
                stt = s2.apply(c, a)
                n += 1
                if s2.failure or stt == "blocked":   # VM-R3
                    break
                if on_met and all(s2.goal_status()):  # EC-G4: 채워지는 순간 성공으로 끝
                    break
            if s2.failure:
                continue
            nc = (cost[0] + 1, cost[1] + n)
            key = s2.snapshot_key()
            if best.get(key, (99, 99)) <= nc:
                continue
            best[key] = nc
            heapq.heappush(pq, (nc, next(cnt), s2, prog + [(b, k)]))
    return None, None
