"""BoKo Phase 0 임시 시뮬레이터 (B3 GAME_DESIGN 검증용).

DATA_MODEL.md §6.3 의미 규칙 '기본안'과 §6.4 기준 메커닉 표, §7 StageDefinition,
§5 Program AST, §7.7 별 공식을 그대로 옮긴 것. 정식 구현(BoardSimulation, GDScript)이 아니다.

확장(제안, 표시): bridge.params.pulse = {"period", "on", "offset"}  -> GAME_DESIGN DM-GD-01
"""
from __future__ import annotations

import copy
import json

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
    "conveyor": dict(default="on", allowed={"ground"}),
    "device": dict(default="off", allowed={"ground"}),
}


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
        self.update_pulses()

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

    def props(self, c):
        """타일 속성 + 오브젝트 속성 덮어쓰기(§6.2 MechanicProps)."""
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
            elif t in ("npc", "obstacle"):
                p.update(passable=False, sense_blocked=True)
            p["sense_item"] = ENTITY[t].get("sense_item", False)
        else:
            p["sense_item"] = False
        return p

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
            c = self.front()
            if not self.in_board(c):
                return True
            p = self.props(c)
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
            return False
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
                if not pn["passable"] or self.h(n) != self.h(self.cell):
                    break  # 컨베이어가 막히면 멈춤(기본안에 명시 없음 — 가정)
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
        d = self.facing if direction == "forward" else OPP[self.facing]
        dx, dz = DIRS[d]
        t = (self.cell[0] + dx, self.cell[1] + dz)
        if not self.in_board(t):
            if not self.spend_fuel("move"):
                return
            self.fail("fell_void", t)
            return
        p = self.props(t)
        if not p["passable"]:
            self.warnings.append(("blocked", self.blocked_reason(t), t))
            return
        if self.h(t) != self.h(self.cell):
            self.warnings.append(("blocked", "height", t))
            return
        if not self.spend_fuel("move"):
            return
        self.enter(t, "move")

    def cmd_jump(self):
        t = self.front()
        if not self.in_board(t):
            if not self.spend_fuel("jump"):
                return
            self.fail("fell_void", t)
            return
        p = self.props(t)
        if not p["passable"]:
            self.warnings.append(("blocked", self.blocked_reason(t), t))
            return
        if abs(self.h(t) - self.h(self.cell)) >= 2:
            self.warnings.append(("too_high", "height", t))
            return
        if not self.spend_fuel("jump"):
            return
        self.enter(t, "jump")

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

    def cmd_interact(self):
        e = self.entity_at(self.cell)
        here_types = ("gem", "key", "package", "fuel_cell", "switch", "device")
        if e and e["type"] in here_types:
            t = e["type"]
            if t in ("gem", "key", "package", "fuel_cell"):
                self.collect(e)
                return
            if t == "switch":
                e["state"] = "on" if e["state"] == "off" else "off"
                self.set_link_targets(e)
                self.events.append(("switch", e["id"], e["state"]))
                return
            if t == "device":
                if e["state"] == "off":
                    e["state"] = "on"
                    self.events.append(("device_on", e["id"]))
                    return
                self.warnings.append(("interacted_nothing", None, self.cell))
                return
        f = self.front()
        e = self.entity_at(f) if self.in_board(f) else None
        if e and e["type"] == "door":
            if e["state"] == "closed" and e["params"].get("requires_item", "key") == "key":
                if self.inventory.get("key", 0) >= 1:
                    self.inventory["key"] -= 1
                    e["state"] = "open"
                    self.events.append(("door_open", e["id"]))
                else:
                    self.warnings.append(("door_locked", e["id"], f))
                return
            self.warnings.append(("interacted_nothing", None, f))
            return
        if e and e["type"] == "npc":
            acc = e["params"].get("accepts", [])
            for item in acc:
                if e["state"] == "idle" and self.inventory.get(item, 0) >= 1:
                    self.inventory[item] -= 1
                    e["state"] = "served"
                    e.setdefault("received", []).append(item)
                    self.events.append(("item_delivered", item, e["id"]))
                    return
            self.events.append(("npc_spoke", e["id"]))
            return
        self.warnings.append(("interacted_nothing", None, f))

    def update_pulses(self):
        for e in self.entities.values():
            pl = e["params"].get("pulse") if e["type"] == "bridge" else None
            if not pl:
                continue
            if self.cell == e["cell"]:
                e["state"] = "extended"  # 점유 중 유지(제안 규칙)
                continue
            on = ((self.tick + pl.get("offset", 0)) % pl["period"]) < pl["on"]
            e["state"] = "extended" if on else "retracted"

    def apply(self, command, arg=None):
        if command == "move":
            self.cmd_move(arg)
        elif command == "turn":
            self.facing = LEFT[self.facing] if arg == "left" else RIGHT[self.facing]
        elif command == "jump":
            self.cmd_jump()
        elif command == "interact":
            self.cmd_interact()
        elif command == "wait":
            pass
        else:
            raise ValueError(command)
        self.tick += 1
        if self.failure is None:
            self.update_pulses()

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
        pulse_period = 1
        for e in self.entities.values():
            pl = e["params"].get("pulse") if e["type"] == "bridge" else None
            if pl:
                pulse_period = pulse_period * pl["period"]
        return (self.cell, self.facing, ent, inv, res, self.tick % pulse_period)


# ================= Program (AST) =================
class Halt(Exception):
    pass


class Runner:
    def __init__(self, stage, program, max_commands=300, max_steps=5000):
        self.sim = Sim(stage)
        self.program = program
        self.functions = {f["params"]["function_id"]: f for f in program.get("functions", [])}
        self.vars = {v["variable_id"]: v.get("initial", 0) for v in program.get("variables", [])}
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
        self.sim.apply(command, arg)
        if self.sim.failure:
            self.ended_by = "failed"
            raise Halt()
        if self.forever_depth > 0 and all(self.sim.goal_status()):
            self.ended_by = "goals_met"
            raise Halt()
        if self.stage_eval_on_goals_met() and all(self.sim.goal_status()):
            self.ended_by = "goals_met"
            raise Halt()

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
            for _ in range(k):
                self.issue("move", "forward" if b == "move_forward" else "backward")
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
        elif self.ended_by in ("step_limit", "command_limit", "call_depth_limit"):
            failure = self.ended_by
        goals = sim.goal_status()
        success = failure is None and all(goals)
        if failure is None and not success:
            failure = "goals_not_met"
        return dict(success=success, failure_code=failure, ended_by=self.ended_by,
                    commands_executed=self.commands, steps=self.steps,
                    blocks_used=count_blocks(self.program), final_cell=sim.cell, facing=sim.facing,
                    warnings=sim.warnings, goals=goals, coins=list(sim.coins_seen))


def count_blocks(program):
    """§5.6: 모든 노드(functions·main·식 노드) 중 counts_as_block (전부 true로 가정)."""
    def cnt(n):
        if isinstance(n, list):
            return sum(cnt(x) for x in n)
        if not isinstance(n, dict) or "block_id" not in n:
            return 0
        c = 1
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
