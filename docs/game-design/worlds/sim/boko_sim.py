"""BoKo Phase 0 임시 시뮬레이터 (B3 GAME_DESIGN 검증용).

v1(2026-11-28 개정): CODING_ENGINE.md §8.2~§8.7(B1 확정 의미 규칙), §5.6·§5.10(반복), §12.2 EV-1·EV-2(집계),
BRIEF D-031(tick + timed_platform)·D-032(경고/종료 구분), DATA_MODEL §6·§7·§7.7을 옮긴 것.
정식 구현(BoardSimulation, GDScript)이 아니다.

timed_platform: D-031 공식 ((tick+phase) mod period) < solid_ticks 일 때만 밟을 수 있음(아니면 void).
SIM-G1: 단위 명령마다 tick += 1 을 먼저 한 뒤 그 틱으로 판정.
'서 있는 동안 사라지면?' = 확정(DATA_MODEL v0.3 §6.3 TP-3, BRIEF D-031): 틱이 넘어가는 순간 발밑 발판이 gone이면
  fell_void(종료 실패), 그 명령은 실행하지 않는다. VANISH = "fall" 이 정본 규칙이다("stay"는 v0.2 비교용으로만 남긴 옛 해석).
v0.3(2026-11-28 수정 라운드 1, F2):
  - 감지 시점 D-031/TP-5: sense_blocked 는 다음 이동이 판정될 틱(tick + 1) 기준으로 앞 칸의 cycle 엔티티를 본다
    (감지 결과 = 바로 다음 move_forward 결과). sense_item·sense_goal 은 현재 상태.
  - 반복 감지 열쇠 TP-7: tick mod L, L = period 의 최소공배수(없으면 1).
  - palette.input_limits(DATA_MODEL §7.6): 리터럴 위반 = 검증 오류 param_out_of_range(validate_program),
    식이 꽂힌 입력의 런타임 위반 = value_out_of_range. block_limits·max_blocks·팔레트 밖 블록(잠긴 시작 블록 제외)도 검증.
"""
from __future__ import annotations

import copy
import json
from math import gcd

DIRS = {"N": (0, -1), "E": (1, 0), "S": (0, 1), "W": (-1, 0)}
RIGHT = {"N": "E", "E": "S", "S": "W", "W": "N"}
LEFT = {v: k for k, v in RIGHT.items()}
OPP = {"N": "S", "S": "N", "E": "W", "W": "E"}

DEFAULT_LEGEND = {".": "ground", "#": "wall", "_": "void", "~": "water", "G": "goal"}

TILE_PROPS = {
    "ground": dict(passable=True, hazard="none", sense_blocked=False, sense_goal=False),
    "void": dict(passable=True, hazard="fall", sense_blocked=True, sense_goal=False),
    "water": dict(passable=True, hazard="water", sense_blocked=True, sense_goal=False),
    "wall": dict(passable=False, hazard="none", sense_blocked=True, sense_goal=False),
    "goal": dict(passable=True, hazard="none", sense_blocked=False, sense_goal=True),
}

# entity: default state, allowed tiles, collect info, sense_item
ENTITY = {
    "gem": dict(default="present", collect=("interact", "gem", "inventory"), sense_item=True, allowed={"ground", "goal"}),
    "coin": dict(default="present", collect=("enter", "coin", "inventory"), sense_item=False, allowed={"ground", "goal"}),
    "key": dict(default="present", collect=("interact", "key", "inventory"), sense_item=True, allowed={"ground"}),
    "package": dict(default="present", collect=("interact", "package", "inventory"), sense_item=True, allowed={"ground"}),
    "fuel_cell": dict(default="present", collect=("interact", "fuel", "resource"), sense_item=True, allowed={"ground"}),
    "switch": dict(default="off", allowed={"ground"}),
    "door": dict(default="closed", allowed={"ground", "goal"}),
    "bridge": dict(default="retracted", allowed={"void", "water"}),
    "npc": dict(default="idle", allowed={"ground"}),
    "obstacle": dict(default="none", allowed={"ground"}),
    "timed_platform": dict(default="cycle", allowed={"void"}),
    "conveyor": dict(default="on", allowed={"ground"}),
    "device": dict(default="off", allowed={"ground"}),
}


VANISH = "fall"


class StageError(Exception):
    pass


class Sim:
    """한 스테이지의 보드 상태(결정적)."""

    def __init__(self, stage: dict):
        self.stage = stage
        b = stage["board"]
        self.w, self.d = b["size"]
        legend = dict(DEFAULT_LEGEND)
        legend.update(b.get("legend", {}))
        rows = b["tiles"]
        if len(rows) != self.d or any(len(r) != self.w for r in rows):
            raise StageError("board size mismatch")
        self.tiles = [[legend[c] for c in r] for r in rows]
        hs = b.get("heights")
        self.heights = [[int(c) for c in r] for r in hs] if hs else [[0] * self.w for _ in range(self.d)]
        self.entities = {}
        self.by_cell = {}
        for e in stage.get("entities", []):
            t = e["type"]
            if t not in ENTITY:
                raise StageError("unknown entity " + t)
            x, z = e["cell"]
            if self.tiles[z][x] not in ENTITY[t]["allowed"]:
                raise StageError(f"entity {e['id']} {t} not allowed on {self.tiles[z][x]}")
            if (x, z) in self.by_cell:
                raise StageError("two entities on one cell (U-DM-05)")
            ent = dict(id=e["id"], type=t, cell=(x, z), state=e.get("state", ENTITY[t]["default"]),
                       params=e.get("params", {}), collected=False)
            self.entities[e["id"]] = ent
            self.by_cell[(x, z)] = e["id"]
        a = stage["actor"]
        self.cell = tuple(a["start"]["cell"])
        self.facing = a["start"]["facing"]
        sx, sz = self.cell
        if not self.in_board(self.cell) or not self.props(self.cell)["passable"] or self.props(self.cell)["hazard"] != "none":
            raise StageError("bad start cell")
        self.inventory = dict(a.get("inventory", {}))
        self.resources = dict(a.get("resources", {}))
        self.resource_rules = stage.get("resource_rules")
        self.tick = 0
        self.events = []
        self.warnings = []
        self.failure = None
        self.coins_seen = []

    # ---------- queries ----------
    def in_board(self, c):
        return 0 <= c[0] < self.w and 0 <= c[1] < self.d

    def h(self, c):
        return self.heights[c[1]][c[0]]

    def entity_at(self, c):
        eid = self.by_cell.get(c)
        if eid is None:
            return None
        e = self.entities[eid]
        if e["collected"]:
            return None
        return e

    def props(self, c, tick=None):
        """타일 속성 + 오브젝트 속성 덮어쓰기(§6.2 MechanicProps). tick=None 이면 현재 틱."""
        p = dict(TILE_PROPS[self.tiles[c[1]][c[0]]])
        e = self.entity_at(c)
        if e:
            t, s = e["type"], e["state"]
            if t in ("gem", "coin", "key", "package", "fuel_cell", "switch", "device", "conveyor"):
                p.update(passable=True, sense_blocked=False)
            elif t == "door":
                p.update(passable=(s == "open"), sense_blocked=(s != "open"))
            elif t == "bridge":
                if s == "extended":
                    p.update(passable=True, hazard="none", sense_blocked=False)
            elif t == "timed_platform":
                if self.platform_solid(e, tick):
                    p.update(passable=True, hazard="none", sense_blocked=False)
            elif t in ("npc", "obstacle"):
                p.update(passable=False, sense_blocked=True)
            p["sense_item"] = ENTITY[t].get("sense_item", False)
        else:
            p["sense_item"] = False
        return p

    def platform_solid(self, e, tick=None):
        """TimedPlatformRule.is_solid(params, tick) — DATA_MODEL §6.3 TP-8 (판정 식은 여기 하나)."""
        pr = e["params"]
        t = self.tick if tick is None else tick
        return ((t + pr.get("phase", 0)) % pr["period"]) < pr["solid_ticks"]

    def front(self):
        dx, dz = DIRS[self.facing]
        return (self.cell[0] + dx, self.cell[1] + dz)

    def blocked_reason(self, c):
        if not self.in_board(c):
            return "edge"
        e = self.entity_at(c)
        t = self.tiles[c[1]][c[0]]
        if e and e["type"] == "door" and e["state"] != "open":
            return "door_closed"
        if e and e["type"] in ("npc", "obstacle"):
            return e["type"]
        if t == "wall":
            return "wall"
        return None

    # ---------- sensors (§6.3) ----------
    def sense(self, sensor):
        if sensor == "blocked":
            # D-031 / DATA_MODEL §6.3 TP-5: "지금 앞으로 가면 괜찮나?" — 다음 이동이 판정될 틱(tick + 1) 기준
            c = self.front()
            if not self.in_board(c):
                return True
            p = self.props(c, self.tick + 1)
            if not p["passable"] or p["sense_blocked"]:
                return True
            return self.h(c) != self.h(self.cell)
        if sensor == "item":
            e = self.entity_at(self.cell)
            return bool(e and ENTITY[e["type"]].get("sense_item", False))
        if sensor == "goal":
            if self.tiles[self.cell[1]][self.cell[0]] == "goal":
                return True
            for g in self.stage["goals"]["list"]:
                if g["type"] == "reach" and g.get("cell") is not None and tuple(g["cell"]) == self.cell:
                    return True
            return all(self.goal_status())  # K-6: 목표를 모두 이룸
        raise ValueError(sensor)

    # ---------- commands ----------
    def fail(self, code, cell):
        self.failure = dict(code=code, cell=cell)

    def enter(self, c, kind):
        """이동/점프 착지 후 판정: hazard -> on_enter -> collect(enter)."""
        self.cell = c
        p = self.props(c)
        if p["hazard"] == "fall":
            self.fail("fell_void", c)
            return
        if p["hazard"] == "water":
            self.fail("fell_water", c)
            return
        e = self.entity_at(c)
        if e and e["type"] == "conveyor" and e["state"] == "on":
            # 컨베이어 연쇄
            steps = 0
            seen = {self.cell}
            while True:
                e = self.entity_at(self.cell)
                if not (e and e["type"] == "conveyor" and e["state"] == "on"):
                    break
                steps += 1
                if steps > self.w * self.d:
                    self.fail("conveyor_loop", self.cell)
                    return
                dx, dz = DIRS[e["params"]["dir"]]
                n = (self.cell[0] + dx, self.cell[1] + dz)
                if not self.in_board(n):
                    self.fail("fell_void", n)
                    return
                pn = self.props(n)
                if not pn["passable"] or (pn["hazard"] == "none" and self.h(n) != self.h(self.cell)):
                    break  # §8.6: 막히면 그 자리에서 멈춤(이벤트·경고 없음)
                if n in seen and self.entity_at(n) and self.entity_at(n)["type"] == "conveyor":
                    self.fail("conveyor_loop", n)
                    return
                seen.add(n)
                self.cell = n
                if pn["hazard"] == "fall":
                    self.fail("fell_void", n)
                    return
                if pn["hazard"] == "water":
                    self.fail("fell_water", n)
                    return
        e = self.entity_at(self.cell)
        if e and ENTITY[e["type"]].get("collect", (None,))[0] == "enter":
            self.collect(e)

    def collect(self, e):
        mode, item, to = ENTITY[e["type"]]["collect"]
        e["collected"] = True
        if to == "inventory":
            self.inventory[item] = self.inventory.get(item, 0) + 1
        else:
            amt = e["params"].get("amount", 3)
            self.resources[item] = self.resources.get(item, 0) + amt
        if e["type"] == "coin":
            self.coins_seen.append(e["id"])
        self.events.append(("item_collected", e["id"]))

    def spend_fuel(self, kind):
        rr = self.resource_rules
        if not rr or "fuel" not in rr:
            return True
        cost = rr["fuel"].get("cost_per_move" if kind == "move" else "cost_per_jump", 1)
        if self.resources.get("fuel", 0) < cost:
            self.fail("out_of_fuel", self.cell)
            return False
        self.resources["fuel"] -= cost
        return True

    def cmd_move(self, direction):
        """CODING_ENGINE §8.4 M1~M6. 반환: ok / blocked / failed"""
        d = self.facing if direction == "forward" else OPP[self.facing]
        dx, dz = DIRS[d]
        t = (self.cell[0] + dx, self.cell[1] + dz)
        inb = self.in_board(t)
        p = self.props(t) if inb else None
        if inb and not p["passable"]:                       # M1
            self.warnings.append(("blocked", self.blocked_reason(t), t))
            return "blocked"
        if inb and p["hazard"] == "none" and self.h(t) != self.h(self.cell):   # M2
            self.warnings.append(("blocked", "height", t))
            return "blocked"
        if not self.spend_fuel("move"):                    # M3/M4
            return "failed"
        if not inb or p["hazard"] in ("fall", "water"):     # M5 (높이와 무관)
            self.fail("fell_water" if inb and p["hazard"] == "water" else "fell_void", t)
            return "failed"
        self.enter(t, "move")                               # M6
        return "failed" if self.failure else "ok"

    def cmd_jump(self):
        """§8.4 J1~J6"""
        t = self.front()
        inb = self.in_board(t)
        p = self.props(t) if inb else None
        if inb and not p["passable"]:                        # J1
            self.warnings.append(("blocked", self.blocked_reason(t), t))
            return "blocked"
        if inb and p["hazard"] == "none" and abs(self.h(t) - self.h(self.cell)) >= 2:   # J2
            self.warnings.append(("too_high", "height", t))
            return "blocked"
        if not self.spend_fuel("jump"):
            return "failed"
        if not inb or p["hazard"] in ("fall", "water"):      # J5
            self.fail("fell_water" if inb and p["hazard"] == "water" else "fell_void", t)
            return "failed"
        self.enter(t, "jump")
        return "failed" if self.failure else "ok"

    def set_link_targets(self, sw):
        on = sw["state"] == "on"
        for tid in sw["params"].get("links", []):
            tgt = self.entities[tid]
            if tgt["type"] == "bridge":
                tgt["state"] = "extended" if on else "retracted"
            elif tgt["type"] == "door":
                tgt["state"] = "open" if on else "closed"
            elif tgt["type"] == "conveyor":
                tgt["state"] = "on" if on else "off"

    def _try_here(self, e, dry):
        t = e["type"]
        if t in ("gem", "key", "package", "fuel_cell"):
            if not dry:
                self.collect(e)
            return True
        if t == "switch":
            if not dry:
                e["state"] = "on" if e["state"] == "off" else "off"
                self.set_link_targets(e)
                self.events.append(("switch", e["id"], e["state"]))
            return True
        if t == "device" and e["state"] == "off":
            if not dry:
                e["state"] = "on"
                self.events.append(("device_on", e["id"]))
            return True
        return False

    def _try_front(self, e, dry):
        t = e["type"]
        if t == "door" and e["state"] == "closed" and e["params"].get("requires_item", "key") == "key" \
                and self.inventory.get("key", 0) >= 1:
            if not dry:
                self.inventory["key"] -= 1
                e["state"] = "open"
                self.events.append(("door_open", e["id"]))
            return True
        if t == "npc":
            if not dry:
                for item in e["params"].get("accepts", []):
                    if e["state"] == "idle" and self.inventory.get(item, 0) >= 1:
                        self.inventory[item] -= 1
                        e["state"] = "served"
                        e.setdefault("received", []).append(item)
                        self.events.append(("item_delivered", item, e["id"]))
                        return True
                self.events.append(("npc_spoke", e["id"]))
            return True  # 말하기도 올바른 상호작용(경고 아님)
        return False

    def cmd_interact(self):
        """§8.5 SIM-I1: 발밑 -> 앞 칸, 규칙이 맞는 첫 후보. 없으면 첫 후보 기준 경고."""
        cands = []
        e = self.entity_at(self.cell)
        if e and e["type"] in ("gem", "key", "package", "fuel_cell", "switch", "device"):
            cands.append(("here", e))
        f = self.front()
        e2 = self.entity_at(f) if self.in_board(f) else None
        if e2 and e2["type"] in ("door", "npc", "obstacle"):
            cands.append(("front", e2))
        for where, c in cands:
            ok = self._try_here(c, True) if where == "here" else self._try_front(c, True)
            if ok:
                (self._try_here if where == "here" else self._try_front)(c, False)
                return "ok"
        if cands and cands[0][1]["type"] == "door":
            self.warnings.append(("door_locked", cands[0][1]["id"], f))
        else:
            self.warnings.append(("interacted_nothing", cands[0][1]["id"] if cands else None, self.cell))
        return "ok"

    def apply(self, command, arg=None):
        """단위 명령 1개. SIM-G1: tick += 1 먼저. 반환 ok/blocked/failed"""
        self.tick += 1
        e = self.entity_at(self.cell)
        if VANISH == "fall" and e and e["type"] == "timed_platform" and not self.platform_solid(e):
            self.fail("fell_void", self.cell)       # 엄격 해석: 서 있던 구름이 사라짐
            return "failed"
        if command == "move":
            return self.cmd_move(arg)
        if command == "turn":
            self.facing = LEFT[self.facing] if arg == "left" else RIGHT[self.facing]
            return "ok"
        if command == "jump":
            return self.cmd_jump()
        if command == "interact":
            return self.cmd_interact()
        if command == "wait":
            return "ok"
        raise ValueError(command)

    # ---------- goals (§7.5) ----------
    def goal_status(self):
        out = []
        for g in self.stage["goals"]["list"]:
            t = g["type"]
            if t == "reach":
                if g.get("cell") is not None:
                    ok = self.cell == tuple(g["cell"])
                else:
                    ok = self.tiles[self.cell[1]][self.cell[0]] == "goal"
            elif t == "collect_all":
                ents = [e for e in self.entities.values() if e["type"] == g["entity_type"]]
                if not ents:
                    raise StageError("collect_all with zero targets")
                ok = all(e["collected"] for e in ents)
            elif t == "collect_count":
                n = sum(1 for e in self.entities.values() if e["type"] == g["entity_type"] and e["collected"])
                ok = n >= g["count"]
            elif t == "deliver":
                e = self.entities[g["to_entity_id"]]
                ok = e["state"] == "served" and g["item"] in e.get("received", [])
            elif t == "activate_all":
                ents = [e for e in self.entities.values() if e["type"] == g["entity_type"]]
                ok = all(e["state"] == g.get("state", "on") for e in ents)
            elif t == "entity_state":
                ok = self.entities[g["entity_id"]]["state"] == g["state"]
            elif t == "resource_at_least":
                ok = self.resources.get(g["resource"], 0) >= g["amount"]
            else:
                raise StageError("unknown goal " + t)
            out.append(ok)
        return out

    def snapshot_key(self):
        ent = tuple(sorted((e["id"], e["state"], e["collected"]) for e in self.entities.values()))
        inv = tuple(sorted(self.inventory.items()))
        res = tuple(sorted(self.resources.items()))
        per = 1   # TP-7: L = 모든 cycle 엔티티 period 의 최소공배수(없으면 1)
        for e in self.entities.values():
            if e["type"] == "timed_platform":
                p = e["params"]["period"]
                per = per * p // gcd(per, p)
        return (self.cell, self.facing, ent, inv, res, self.tick % per)


# ================= Program (AST) =================
class Halt(Exception):
    pass


class Runner:
    def __init__(self, stage, program, max_commands=300, max_steps=10000):
        self.sim = Sim(stage)
        self.program = program
        self.functions = {f["params"]["function_id"]: f for f in program.get("functions", [])}
        self.vars = {v["variable_id"]: v.get("initial", 0) for v in program.get("variables", [])}
        for v in (stage.get("palette") or {}).get("preset_variables", []):   # DATA_MODEL §7.6 preset_variables
            self.vars.setdefault(v["variable_id"], v.get("initial", 0))
        self.commands = 0
        self.steps = 0
        self.max_commands = max_commands
        self.max_steps = max_steps
        self.ended_by = None
        self.forever_depth = 0
        self.depth = 0

    def step(self):
        self.steps += 1
        if self.steps > self.max_steps:
            self.ended_by = "step_limit"
            raise Halt()

    def issue(self, command, arg=None):
        self.commands += 1
        if self.commands > self.max_commands:
            self.commands -= 1
            self.ended_by = "command_limit"
            raise Halt()
        status = self.sim.apply(command, arg)
        if self.sim.failure:
            self.ended_by = "failed"
            raise Halt()
        if self.forever_depth > 0 and all(self.sim.goal_status()):
            self.ended_by = "goals_met"
            raise Halt()
        if self.stage_eval_on_goals_met() and all(self.sim.goal_status()):
            self.ended_by = "goals_met"
            raise Halt()
        return status

    def stage_eval_on_goals_met(self):
        return self.sim.stage["goals"].get("evaluate", "on_program_end") == "on_goals_met"

    def val(self, v):
        if isinstance(v, dict):
            return self.expr(v)
        return v

    def expr(self, n):
        self.step()
        b = n["block_id"]
        if b == "sense_blocked":
            return self.sim.sense("blocked")
        if b == "sense_item":
            return self.sim.sense("item")
        if b == "sense_goal":
            return self.sim.sense("goal")
        if b == "value_number":
            return n["params"]["value"]
        if b == "value_variable":
            return self.vars[n["params"]["variable_id"]]
        if b == "op_add":
            return self.expr(n["left"]) + self.expr(n["right"])
        if b == "op_subtract":
            return self.expr(n["left"]) - self.expr(n["right"])
        if b == "op_multiply":
            return self.expr(n["left"]) * self.expr(n["right"])
        if b == "compare_less":
            return self.expr(n["left"]) < self.expr(n["right"])
        if b == "compare_equal":
            return self.expr(n["left"]) == self.expr(n["right"])
        if b == "compare_greater":
            return self.expr(n["left"]) > self.expr(n["right"])
        if b == "logic_and":
            return self.expr(n["left"]) and self.expr(n["right"])
        if b == "logic_or":
            return self.expr(n["left"]) or self.expr(n["right"])
        if b == "logic_not":
            return not self.expr(n["operand"])
        raise ValueError(b)

    def run_list(self, nodes):
        for n in nodes:
            self.stmt(n)

    def stmt(self, n):
        self.step()
        b = n["block_id"]
        p = n.get("params", {})
        if b in ("move_forward", "move_backward"):
            k = self.val(p.get("steps", 1))
            lo, hi = input_range(self.sim.stage, b, "steps", 1, 9)
            if not lo <= k <= hi:            # VM-V7: 식 값도 좁힌 범위(palette.input_limits)로 확인
                self.ended_by = "value_out_of_range"
                raise Halt()
            for _ in range(k):
                if self.issue("move", "forward" if b == "move_forward" else "backward") == "blocked":
                    break  # VM-R3: 같은 블록의 남은 단위는 건너뜀
        elif b == "turn_left":
            self.issue("turn", "left")
        elif b == "turn_right":
            self.issue("turn", "right")
        elif b == "jump":
            self.issue("jump")
        elif b == "wait":
            self.issue("wait")
        elif b == "interact":
            self.issue("interact")
        elif b == "repeat_times":
            k = self.val(p.get("count", 2))
            lo, hi = input_range(self.sim.stage, b, "count", 0, 20)
            if not lo <= k <= hi:
                self.ended_by = "value_out_of_range"
                raise Halt()
            for _ in range(k):
                self.run_list(n.get("body", []))
        elif b == "repeat_until":
            while not self.expr(n["condition"]):
                self.run_list(n.get("body", []))
                self.step()
        elif b == "repeat_forever":
            self.forever_depth += 1
            try:
                while True:
                    if all(self.sim.goal_status()):   # §5.10 반복 머리마다 확인
                        self.ended_by = "goals_met"
                        raise Halt()
                    self.run_list(n.get("body", []))
                    self.step()
            finally:
                self.forever_depth -= 1
        elif b == "if":
            if self.expr(n["condition"]):
                self.run_list(n.get("then", []))
        elif b == "if_else":
            if self.expr(n["condition"]):
                self.run_list(n.get("then", []))
            else:
                self.run_list(n.get("else", []))
        elif b == "function_call":
            self.depth += 1
            if self.depth > 16:
                self.ended_by = "call_depth_limit"
                raise Halt()
            self.run_list(self.functions[p["function_id"]].get("body", []))
            self.depth -= 1
        elif b == "variable_set":
            self.vars[p["variable_id"]] = self.expr(n["value"])
        elif b == "variable_change":
            self.vars[p["variable_id"]] += self.expr(n["value"])
        else:
            raise ValueError(b)

    def run(self):
        try:
            self.run_list(self.program["main"])
            self.ended_by = "finished"
        except Halt:
            pass
        sim = self.sim
        failure = None
        if self.ended_by == "failed":
            failure = sim.failure["code"]
        elif self.ended_by in ("step_limit", "command_limit", "call_depth_limit", "value_out_of_range"):
            failure = self.ended_by
        goals = sim.goal_status()
        success = failure is None and all(goals)
        if failure is None and not success:
            failure = "goals_not_met"
        return dict(success=success, failure_code=failure, ended_by=self.ended_by,
                    commands_executed=self.commands, steps=self.steps,
                    blocks_used=count_blocks(self.program), final_cell=sim.cell, facing=sim.facing,
                    warnings=sim.warnings, goals=goals, coins=list(sim.coins_seen))


BLOCK_INPUT_RANGE = {("move_forward", "steps"): (1, 9), ("move_backward", "steps"): (1, 9),
                     ("repeat_times", "count"): (0, 20)}   # CODING_ENGINE §1.3 (BD-2), int 입력만


def input_range(stage, block_id, inp, lo, hi):
    """블록 범위 ∩ palette.input_limits (DATA_MODEL §7.6)."""
    lim = (stage.get("palette") or {}).get("input_limits", {}).get("%s.%s" % (block_id, inp))
    if lim:
        return max(lo, lim["min"]), min(hi, lim["max"])
    return lo, hi


def validate_input_limits(stage):
    """DATA_MODEL §7.6 input_limits 형식 검사: 키 block_id ∈ blocks, int 입력, {min,max} 둘 다, 블록 범위 안, min ≤ max."""
    out = []
    pal = stage.get("palette") or {}
    for k, v in (pal.get("input_limits") or {}).items():
        bid, _, inp = k.partition(".")
        if bid not in pal.get("blocks", []):
            out.append("input_limits %s: block not in palette.blocks" % k)
        rng = BLOCK_INPUT_RANGE.get((bid, inp))
        if rng is None:
            out.append("input_limits %s: not an int input" % k)
            continue
        if not (isinstance(v, dict) and set(v) == {"min", "max"}):
            out.append("input_limits %s: needs both min and max (%s)" % (k, v))
            continue
        if not (rng[0] <= v["min"] <= v["max"] <= rng[1]):
            out.append("input_limits %s: %s outside block range %s or min > max" % (k, v, rng))
    return out


def validate_program(stage, program):
    """ProgramValidator 최소 계약(Phase 0 임시): 팔레트 밖 블록(잠긴 시작 블록 제외), max_blocks, block_limits,
    리터럴 param_out_of_range(블록 범위 ∩ input_limits). 반환: 문제 목록(비면 통과)."""
    pal = stage.get("palette") or {}
    blocks = set(pal.get("blocks", []))
    out = []
    counts = {}

    def walk(n, locked=False):
        if isinstance(n, list):
            for x in n:
                walk(x, locked)
            return
        if not isinstance(n, dict) or "block_id" not in n:
            return
        b = n["block_id"]
        lk = locked or bool(n.get("locked"))
        if b not in blocks and not lk:
            out.append("block_not_in_palette %s (%s)" % (b, n.get("node_id")))
        counts[b] = counts.get(b, 0) + 1
        for (bid, inp), (lo, hi) in BLOCK_INPUT_RANGE.items():
            if b == bid and isinstance(n.get("params", {}).get(inp), int):
                v = n["params"][inp]
                lo2, hi2 = input_range(stage, bid, inp, lo, hi)
                if not lo2 <= v <= hi2:
                    out.append("param_out_of_range %s.%s=%d not in %d..%d (%s)" % (bid, inp, v, lo2, hi2, n.get("node_id")))
        for k in ("body", "then", "else"):
            if k in n:
                walk(n[k], lk)
        for k in ("condition", "value", "left", "right", "operand"):
            if k in n:
                walk(n[k], lk)
        for v in n.get("params", {}).values():
            if isinstance(v, dict):
                walk(v, lk)

    walk(program.get("functions", []))
    walk(program["main"])
    mb = pal.get("max_blocks")
    if mb is not None and count_blocks(program) > mb:
        out.append("max_blocks %d > %d" % (count_blocks(program), mb))
    for bid, lim in (pal.get("block_limits") or {}).items():
        if counts.get(bid, 0) > lim:
            out.append("block_limit %s %d > %d" % (bid, counts[bid], lim))
    return out


def count_blocks(program):
    """§5.6: 모든 노드(functions·main·식 노드) 중 counts_as_block (전부 true로 가정)."""
    def cnt(n):
        if isinstance(n, list):
            return sum(cnt(x) for x in n)
        if not isinstance(n, dict) or "block_id" not in n:
            return 0
        c = 0 if n["block_id"] == "value_number" else 1   # K-15 / BD-3
        for k in ("body", "then", "else"):
            if k in n:
                c += cnt(n[k])
        for k in ("condition", "value", "left", "right", "operand"):
            if k in n:
                c += cnt(n[k])
        for v in n.get("params", {}).values():
            if isinstance(v, dict):
                c += cnt(v)
        return c
    return cnt(program.get("functions", [])) + cnt(program["main"])


def stars(stage, res):
    """§7.7 기본 공식."""
    if not res["success"]:
        return 0
    par = stage["par"]
    rules = stage.get("stars", {})
    slack = rules.get("two_star_block_slack", 2)
    cslack = rules.get("two_star_command_slack", None)
    b, c = res["blocks_used"], res["commands_executed"]
    pc = par.get("commands")
    if b <= par["blocks"] and (pc is None or c <= pc):
        return 3
    if b <= par["blocks"] + slack and (pc is None or cslack is None or c <= pc + cslack):
        return 2
    return 1


# ================= Program builder (compact DSL -> boko.program AST) =================
def build(seq, functions=None, variables=None):
    """seq 예: [("fwd",2),("right",),("interact",),("repeat",3,[...])]"""
    counter = [0]

    def nid():
        counter[0] += 1
        return "n%d" % counter[0]

    def node(item):
        op = item[0]
        if op == "fwd":
            n = {"node_id": nid(), "block_id": "move_forward"}
            if len(item) > 1:
                n["params"] = {"steps": item[1]}
            else:
                n["params"] = {"steps": 1}
            return n
        if op == "back":
            n = {"node_id": nid(), "block_id": "move_backward", "params": {"steps": item[1] if len(item) > 1 else 1}}
            return n
        simple = {"left": "turn_left", "right": "turn_right", "jump": "jump", "wait": "wait", "interact": "interact"}
        if op in simple:
            return {"node_id": nid(), "block_id": simple[op]}
        if op == "repeat":
            n = {"node_id": nid(), "block_id": "repeat_times", "params": {"count": item[1]}}
            n["body"] = [node(x) for x in item[2]]
            return n
        if op == "forever":
            n = {"node_id": nid(), "block_id": "repeat_forever"}
            n["body"] = [node(x) for x in item[1]]
            return n
        raise ValueError(op)

    main = [node(x) for x in seq]
    return {"format": "boko.program", "schema_version": 1, "next_node_seq": counter[0] + 1,
            "variables": variables or [], "functions": functions or [], "main": main}


def to_text(program):
    """사람이 읽는 한 줄 표기."""
    names = {"move_forward": "앞으로", "move_backward": "뒤로", "turn_left": "왼쪽", "turn_right": "오른쪽",
             "jump": "점프", "wait": "기다리기", "interact": "상호작용"}

    def t(n):
        b = n["block_id"]
        if b in ("move_forward", "move_backward"):
            return "%s(%d)" % (names[b], n["params"]["steps"])
        if b in names:
            return names[b]
        if b == "repeat_times":
            return "반복(%d){%s}" % (n["params"]["count"], ", ".join(t(x) for x in n["body"]))
        if b == "repeat_forever":
            return "계속{%s}" % ", ".join(t(x) for x in n["body"])
        return b
    return " → ".join(t(n) for n in program["main"])


def to_ids(program):
    def t(n):
        b = n["block_id"]
        if b in ("move_forward", "move_backward"):
            return "%s(%d)" % (b, n["params"]["steps"])
        if b == "repeat_times":
            return "repeat_times(%d){%s}" % (n["params"]["count"], ", ".join(t(x) for x in n["body"]))
        return b
    return ", ".join(t(n) for n in program["main"])
