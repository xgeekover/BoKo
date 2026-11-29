"""Independent re-implementation (for review only) of the DATA_MODEL v0.3 field tables for
stage / world / manifest / locale / program documents, plus a tiny L1 BoardSimulation that
follows CODING_ENGINE §8 + DATA_MODEL §6.3 (TP-1~TP-8) to re-run reference solutions.

Issue codes are MODULE_SYSTEM §3.4 names where one exists, else 'R1_*'.
"""
from __future__ import annotations

import json
import re

from common import load_catalog

RX_MODULE = re.compile(r"^[a-z][a-z0-9_]{2,31}$")
RX_LOCAL = re.compile(r"^[a-z0-9][a-z0-9_]{0,39}$")
RX_ENTITY = re.compile(r"^[a-z0-9][a-z0-9_]{0,31}$")
RX_NODE = re.compile(r"^n[1-9][0-9]{0,5}$")
RX_LOCKEY = re.compile(r"^[a-z0-9_]+(\.[a-z0-9_]+){2,}$")
RX_SEMVER = re.compile(r"^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$")
RX_COLOR = re.compile(r"^#[0-9a-fA-F]{6}$")
RX_CORE_ASSET = re.compile(r"^core\.[a-z0-9_]+(\.[a-z0-9_]+)+$")
RX_MARKER = re.compile(r"^[A-Z][A-Za-z0-9]*$")
RX_SOLUTION = re.compile(r"^[a-z0-9_]+$")
RX_TUT_UI = re.compile(r"^[a-z_]+(:[a-z0-9_]+){0,2}$")
RX_PLACEHOLDER = re.compile(r"\{([^{}]*)\}")
ASSET_KINDS = {"mesh", "rig", "visual", "mat", "fx", "sfx", "music", "tex"}

DIRS = {"N": (0, -1), "E": (1, 0), "S": (0, 1), "W": (-1, 0)}
RIGHT = {"N": "E", "E": "S", "S": "W", "W": "N"}
LEFT = {v: k for k, v in RIGHT.items()}
DEFAULT_LEGEND = {".": "ground", "#": "wall", "_": "void", "~": "water", "G": "goal"}
TILES = {  # DM §6.4 tile table
    "ground": dict(passable=True, hazard="none"),
    "void": dict(passable=True, hazard="fall"),
    "water": dict(passable=True, hazard="water"),
    "wall": dict(passable=False, hazard="none"),
    "goal": dict(passable=True, hazard="none"),
}
# DM §6.4 entity table (states, default, allowed tiles, params)
ENT = {
    "gem": dict(states=["present"], tiles={"ground", "goal"}, params={}),
    "coin": dict(states=["present"], tiles={"ground", "goal"}, params={}),
    "key": dict(states=["present"], tiles={"ground"}, params={}),
    "package": dict(states=["present"], tiles={"ground"}, params={}),
    "switch": dict(states=["off", "on"], tiles={"ground"}, params={"links": "list"}),
    "door": dict(states=["closed", "open"], tiles={"ground", "goal"}, params={"requires_item": ("enum", ["key", "none"])}),
    "bridge": dict(states=["retracted", "extended"], tiles={"void", "water"}, params={"orientation": ("enum", ["NS", "EW"])}),
    "npc": dict(states=["idle", "served"], tiles={"ground"}, params={"npc_id": "nsid", "accepts": "list", "line_key": "lockey"}),
    "obstacle": dict(states=[], tiles={"ground"}, params={"variant": ("enum", ["rock", "crate"])}),
    "conveyor": dict(states=["on", "off"], tiles={"ground"}, params={"dir": ("enum", ["N", "E", "S", "W"])}),
    "device": dict(states=["off", "on"], tiles={"ground"}, params={}),
    "fuel_cell": dict(states=["present"], tiles={"ground"}, params={"amount": ("int", 1, 9)}),
    "timed_platform": dict(states=["solid", "gone"], tiles={"void"},
                           params={"period": ("int", 2, 8), "solid_ticks": ("int", 1, 7), "phase": ("int", 0, 7)}),
}
GOAL_TYPES = {"reach", "collect_all", "collect_count", "deliver", "activate_all", "entity_state", "resource_at_least"}
LEARN = {"sequencing", "loops", "conditionals", "functions", "variables", "problem_solving"}
UNLOCK_TYPES = {"always", "stage_completed", "stage_stars_at_least", "mission_completed", "world_completed",
                "world_stars_at_least", "stages_completed_in_world", "stars_total_at_least", "xp_at_least"}
ACH_TYPES = {"stages_completed_total", "stage_completed", "world_completed", "stars_total", "three_stars_total",
             "gems_collected_total", "first_success_with_block", "par_clears_total", "no_hint_clears_total",
             "step_mode_runs_total", "runs_total", "retry_success_total"}
PRESETS = {
    "board_camera": {"iso_default", "iso_low", "wide", "top_down"},
    "hub_camera": {"follow_default"},
    "tile_style": {"grass", "metal", "forest", "space"},
    "map_anchor": {f"island_{i}" for i in range(1, 9)},
    "tutorial_targets": ["palette", "palette_block:*", "program_area", "program_start", "program_end", "insert_cursor",
                         "program_node:*", "param_chip:*:*", "block_counter", "undo_button", "trash",
                         "run_button", "step_button", "stop_button", "reset_button", "speed_toggle", "hint_button",
                         "mission_button", "guide_button", "goal_chips", "pause_button",
                         "board", "board_actor", "camera_buttons"],
}
LIMITS = {"max_steps": (1, 20000), "max_commands": (1, 1000), "max_call_depth": (1, 32),
          "max_run_ms": (1000, 600000), "frame_step_budget": (10, 2000)}
CORE_LIMITS = {"max_steps": 10000, "max_commands": 300, "max_call_depth": 16, "max_run_ms": 240000, "frame_step_budget": 200}
ADVANCE_ON = {"tap", "block_added", "run_started", "run_finished", "stage_succeeded"}
STAGE_KEYS = {"format", "schema_version", "stage_id", "mission_id", "kind", "title_key", "briefing_key", "success_key",
              "learning", "board", "entities", "actor", "goals", "palette", "starter_program", "par", "stars", "hints",
              "reference_solutions", "rewards", "unlock", "execution_limits", "resource_rules", "presentation",
              "tutorial"}
FAIL_CODES = {"fell_void", "fell_water", "out_of_fuel", "conveyor_loop", "goals_not_met", "step_limit",
              "command_limit", "call_depth_limit", "time_limit", "endless_loop", "value_out_of_range",
              "internal_error", "blocked", "too_high", "interacted_nothing", "door_locked"}

_cat = None


def catalog():
    global _cat
    if _cat is None:
        _cat = {b["block_id"]: b for b in load_catalog()["blocks"]}
    return _cat


def is_int(v):
    """DM §1.3 int: integral number (3.0 accepted), not bool."""
    return (isinstance(v, int) and not isinstance(v, bool)) or (isinstance(v, float) and v.is_integer())


class Issues(list):
    def add(self, code, path, msg):
        self.append((code, path, msg))


# ------------------------------------------------------------------------------------------------ JSON lexical
def lexical(text: str, iss: Issues, path: str):
    dup = []

    def hook(pairs):
        seen = set()
        for k, _ in pairs:
            if k in seen:
                dup.append(k)
            seen.add(k)
        return dict(pairs)
    # trailing comma (outside strings) — crude but sufficient for our files
    stripped = re.sub(r'"(?:\\.|[^"\\])*"', '""', text)
    if re.search(r",\s*[\]}]", stripped):
        iss.add("JSON_TRAILING_COMMA", path, "trailing comma")
    if re.search(r"(?<![0-9.eE+-])-?0[0-9]+", stripped):
        iss.add("JSON_LEADING_ZERO", path, "number with leading zero")
    try:
        obj = json.loads(re.sub(r",(\s*[\]}])", r"\1", text), object_pairs_hook=hook)
    except Exception as e:
        iss.add("JSON_PARSE_ERROR", path, str(e))
        return None
    for k in dup:
        iss.add("JSON_DUPLICATE_KEY", path, f"duplicate key {k!r}")
    return obj


# ------------------------------------------------------------------------------------------------ program
def count_blocks(nodes_iter):
    cat = catalog()
    n = 0
    for nd in nodes_iter:
        b = cat.get(nd.get("block_id"))
        if b and b.get("counts_as_block", True):
            n += 1
    return n


def all_nodes(prog):
    stack = list(prog.get("functions", [])) + list(prog.get("main", []))
    out = []
    while stack:
        nd = stack.pop(0)
        if not isinstance(nd, dict):
            continue
        out.append(nd)
        for slot in ("body", "then", "else"):
            if isinstance(nd.get(slot), list):
                stack.extend(nd[slot])
        for slot in ("condition", "value", "left", "right", "operand"):
            if isinstance(nd.get(slot), dict):
                stack.append(nd[slot])
        for v in (nd.get("params") or {}).values():
            if isinstance(v, dict):
                stack.append(v)
    return out


def validate_program(prog, palette, iss: Issues, path: str, input_limits=None):
    cat = catalog()
    if not isinstance(prog, dict) or prog.get("format") != "boko.program" or prog.get("schema_version") != 1:
        iss.add("STAGE_PROGRAM_INVALID", path, "bad_format")
        return
    for k in ("next_node_seq", "variables", "functions", "main"):
        if k not in prog:
            iss.add("STAGE_PROGRAM_INVALID", path, f"bad_format: missing {k}")
    nodes = all_nodes(prog)
    ids = [n.get("node_id") for n in nodes]
    for nid in ids:
        if not isinstance(nid, str) or not RX_NODE.match(nid):
            iss.add("STAGE_PROGRAM_INVALID", path, f"bad_node_id {nid}")
    if len(ids) != len(set(ids)):
        iss.add("STAGE_PROGRAM_INVALID", path, "duplicate_node_id")
    nums = [int(i[1:]) for i in ids if isinstance(i, str) and RX_NODE.match(i)]
    if nums and isinstance(prog.get("next_node_seq"), int) and prog["next_node_seq"] <= max(nums):
        iss.add("STAGE_PROGRAM_INVALID", path, f"bad_node_seq next={prog['next_node_seq']} max={max(nums)}")
    pal = set(palette.get("blocks", [])) if palette else None
    for nd in nodes:
        b = cat.get(nd.get("block_id"))
        if not b:
            iss.add("STAGE_PROGRAM_INVALID", path, f"unknown_block {nd.get('block_id')}")
            continue
        if pal is not None and nd["block_id"] not in pal and not nd.get("locked"):
            iss.add("STAGE_PROGRAM_INVALID", path, f"block_not_in_palette {nd['block_id']}")
        inputs = {i["name"]: i for i in b["inputs"]}
        for k, v in (nd.get("params") or {}).items():
            if k not in inputs:
                iss.add("STAGE_PROGRAM_INVALID", path, f"bad_param {nd['block_id']}.{k}")
                continue
            ip = inputs[k]
            if ip["type"] == "int" and not isinstance(v, dict):
                if not is_int(v):
                    iss.add("STAGE_PROGRAM_INVALID", path, f"bad_param {nd['block_id']}.{k}={v!r}")
                    continue
                lo, hi = ip.get("min"), ip.get("max")
                lim = (input_limits or {}).get(f"{nd['block_id']}.{k}")
                if lim:
                    lo, hi = lim.get("min", lo), lim.get("max", hi)
                if (lo is not None and v < lo) or (hi is not None and v > hi):
                    iss.add("STAGE_PROGRAM_INVALID", path, f"param_out_of_range {nd['block_id']}.{k}={v} not in [{lo},{hi}]")
        slots = {s["name"] for s in b["slots"]}
        for s in ("body", "then", "else", "condition", "value", "left", "right", "operand"):
            if s in nd and s not in slots:
                iss.add("STAGE_PROGRAM_INVALID", path, f"bad_slot {nd['block_id']}.{s}")
    for nd in prog.get("main", []):
        b = cat.get(nd.get("block_id"))
        if b and "statement" not in b["placement"]["contexts"]:
            iss.add("STAGE_PROGRAM_INVALID", path, f"wrong_context {nd.get('block_id')} in main")
    if palette and isinstance(palette.get("max_blocks"), int):
        bu = count_blocks(nodes)
        if bu > palette["max_blocks"]:
            iss.add("STAGE_PROGRAM_INVALID", path, f"max_blocks_exceeded {bu} > {palette['max_blocks']}")
    if palette:
        for bid, lim in (palette.get("block_limits") or {}).items():
            c = sum(1 for n in nodes if n.get("block_id") == bid)
            if c > lim:
                iss.add("STAGE_PROGRAM_INVALID", path, f"block_limit_exceeded {bid} {c}>{lim}")


# ------------------------------------------------------------------------------------------------ simulator
class Unsupported(Exception):
    pass


class Sim:
    """L1 (+ repeat_times literal) BoardSimulation — CE §8.3~§8.8, DM §6.3 TP-1~TP-5."""

    def __init__(self, st):
        b = st["board"]
        self.w, self.d = b["size"]
        legend = dict(DEFAULT_LEGEND)
        legend.update(b.get("legend") or {})
        self.tiles = [[legend[ch] for ch in row] for row in b["tiles"]]
        hs = b.get("heights")
        self.h = [[int(ch) for ch in row] for row in hs] if hs else [[0] * self.w for _ in range(self.d)]
        self.ents = []
        for e in st.get("entities", []):
            if e.get("type") not in ENT or not (isinstance(e.get("cell"), list) and 0 <= e["cell"][0] < self.w
                                                and 0 <= e["cell"][1] < self.d):
                continue        # unknown mechanic / off-board entity: reported by the validator, ignored here
            m = ENT[e["type"]]
            self.ents.append(dict(id=e["id"], type=e["type"], cell=tuple(e["cell"]),
                                  state=e.get("state", m["states"][0] if m["states"] else None),
                                  params=e.get("params", {}), collected=False, received=[]))
        a = st["actor"]
        self.pos = tuple(a["start"]["cell"])
        self.facing = a["start"]["facing"]
        self.inv = dict(a.get("inventory") or {})
        self.res = dict(a.get("resources") or {})
        self.tick = 0
        self.goals = st["goals"]
        self.warnings = []

    def inb(self, c):
        return 0 <= c[0] < self.w and 0 <= c[1] < self.d

    def ent_at(self, c):
        for e in self.ents:
            if e["cell"] == c and not e["collected"]:
                return e
        return None

    def tp_solid(self, e, t):
        p = e["params"]
        per, on, ph = p.get("period", 4), p.get("solid_ticks", 2), p.get("phase", 0)
        return ((t + ph) % per) < on

    def props(self, c, t):
        tile = self.tiles[c[1]][c[0]]
        pr = dict(TILES[tile])
        e = self.ent_at(c)
        if e:
            ty, s = e["type"], e["state"]
            if ty in ("door",):
                pr.update(passable=(s == "open"))
            elif ty == "bridge":
                if s == "extended":
                    pr.update(passable=True, hazard="none")
            elif ty in ("npc", "obstacle"):
                pr.update(passable=False)
            elif ty == "timed_platform":
                if self.tp_solid(e, t):
                    pr.update(passable=True, hazard="none")
            elif ty == "conveyor":
                raise Unsupported("conveyor")
        return pr

    def fail(self, code):
        return ("failed", code)

    def begin(self):
        """TP-1/TP-3: tick += 1 then vanish check."""
        self.tick += 1
        e = self.ent_at(self.pos)
        if e and e["type"] == "timed_platform" and not self.tp_solid(e, self.tick):
            return self.fail("fell_void")
        return None

    def step_to(self, target, jump):
        if self.inb(target):
            pr = self.props(target, self.tick)
            if not pr["passable"]:
                self.warnings.append("blocked")
                return ("blocked", "blocked")
            dh = self.h[target[1]][target[0]] - self.h[self.pos[1]][self.pos[0]]
            if pr["hazard"] == "none":
                if (not jump and dh != 0):
                    self.warnings.append("blocked")
                    return ("blocked", "blocked")
                if jump and abs(dh) >= 2:
                    self.warnings.append("too_high")
                    return ("blocked", "too_high")
            if pr["hazard"] == "fall":
                return self.fail("fell_void")
            if pr["hazard"] == "water":
                return self.fail("fell_water")
        else:
            return self.fail("fell_void")
        self.pos = target
        e = self.ent_at(target)
        if e and e["type"] == "coin":
            e["collected"] = True
            self.inv["coin"] = self.inv.get("coin", 0) + 1
        return ("ok", None)

    def command(self, cmd, arg=None):
        r = self.begin()
        if r:
            return r
        if cmd == "turn":
            self.facing = (RIGHT if arg == "right" else LEFT)[self.facing]
            return ("ok", None)
        if cmd == "wait":
            return ("ok", None)
        if cmd in ("move", "jump"):
            dx, dz = DIRS[self.facing]
            if arg == "backward":
                dx, dz = -dx, -dz
            return self.step_to((self.pos[0] + dx, self.pos[1] + dz), cmd == "jump")
        if cmd == "interact":
            return self.interact()
        raise Unsupported(cmd)

    def interact(self):
        cands = []
        here = self.ent_at(self.pos)
        if here and here["type"] in ("gem", "key", "package", "fuel_cell", "switch", "device"):
            cands.append(here)
        dx, dz = DIRS[self.facing]
        fc = (self.pos[0] + dx, self.pos[1] + dz)
        front = self.ent_at(fc) if self.inb(fc) else None
        if front and front["type"] in ("door", "npc", "obstacle"):
            cands.append(front)
        first_warn = None
        for e in cands:
            ty = e["type"]
            if ty in ("gem", "key", "package"):
                e["collected"] = True
                self.inv[ty] = self.inv.get(ty, 0) + 1
                return ("ok", None)
            if ty == "fuel_cell":
                e["collected"] = True
                self.res["fuel"] = self.res.get("fuel", 0) + e["params"].get("amount", 3)
                return ("ok", None)
            if ty == "switch":
                e["state"] = "on" if e["state"] == "off" else "off"
                for tid in e["params"].get("links", []):
                    t = next(x for x in self.ents if x["id"] == tid)
                    on = e["state"] == "on"
                    t["state"] = {"bridge": ("extended", "retracted"), "door": ("open", "closed"),
                                  "conveyor": ("on", "off")}[t["type"]][0 if on else 1]
                return ("ok", None)
            if ty == "device":
                if e["state"] == "off":
                    e["state"] = "on"
                    return ("ok", None)
                first_warn = first_warn or "interacted_nothing"
                continue
            if ty == "door":
                if e["state"] == "closed" and e["params"].get("requires_item", "key") == "key" and self.inv.get("key", 0) >= 1:
                    self.inv["key"] -= 1
                    e["state"] = "open"
                    return ("ok", None)
                first_warn = first_warn or ("door_locked" if e["state"] == "closed" else "interacted_nothing")
                continue
            if ty == "npc":
                for it in e["params"].get("accepts", []):
                    if e["state"] == "idle" and self.inv.get(it, 0) >= 1:
                        self.inv[it] -= 1
                        e["received"].append(it)
                        e["state"] = "served"
                        return ("ok", None)
                return ("ok", None)          # speaking is a valid interaction
            if ty == "obstacle":
                first_warn = first_warn or "interacted_nothing"
        w = first_warn or "interacted_nothing"
        self.warnings.append(w)
        return ("ok", w)

    def goals_ok(self):
        for g in self.goals["list"]:
            t = g["type"]
            if t == "reach":
                c = g.get("cell")
                if c is None:
                    if self.tiles[self.pos[1]][self.pos[0]] != "goal":
                        return False
                elif tuple(c) != self.pos:
                    return False
            elif t == "collect_all":
                if any(e["type"] == g["entity_type"] and not e["collected"] for e in self.ents):
                    return False
            elif t == "collect_count":
                if sum(1 for e in self.ents if e["type"] == g["entity_type"] and e["collected"]) < g["count"]:
                    return False
            elif t == "deliver":
                e = next((x for x in self.ents if x["id"] == g["to_entity_id"]), None)
                if not e or g["item"] not in e["received"]:
                    return False
            elif t == "activate_all":
                st = g.get("state", "on")
                if any(e["type"] == g["entity_type"] and e["state"] != st for e in self.ents):
                    return False
            elif t == "entity_state":
                e = next((x for x in self.ents if x["id"] == g["entity_id"]), None)
                if not e or e["state"] != g["state"]:
                    return False
            elif t == "resource_at_least":
                if self.res.get(g["resource"], 0) < g["amount"]:
                    return False
        return True


def run_solution(st, prog):
    """Return dict(success, failure_code, blocks_used, commands_executed, stars) or raise Unsupported."""
    cat = catalog()
    sim = Sim(st)
    limits = dict(CORE_LIMITS)
    limits.update(st.get("execution_limits") or {})
    evaluate = st["goals"].get("evaluate", "on_program_end")
    cmds = 0
    nodes = all_nodes(prog)
    blocks_used = count_blocks(nodes)
    failure = None

    def units(nd):
        b = cat[nd["block_id"]]
        ex = b["execution"]
        if ex["kind"] != "command":
            raise Unsupported(nd["block_id"])
        n = 1
        if ex.get("repeat_input"):
            v = (nd.get("params") or {}).get(ex["repeat_input"], next(i["default"] for i in b["inputs"] if i["name"] == ex["repeat_input"]))
            if isinstance(v, dict):
                raise Unsupported("expression param")
            n = v
        arg = ex.get("args", {}).get("direction") or ex.get("args", {}).get("turn")
        return ex["command"], arg, n

    def exec_list(lst):
        nonlocal cmds, failure
        for nd in lst:
            bid = nd["block_id"]
            if bid == "repeat_times":
                cnt = (nd.get("params") or {}).get("count", 2)
                if isinstance(cnt, dict):
                    raise Unsupported("expr count")
                for _ in range(cnt):
                    r = exec_list(nd.get("body", []))
                    if r:
                        return r
                continue
            cmd, arg, n = units(nd)
            for _ in range(n):
                if cmds >= limits["max_commands"]:
                    failure = "command_limit"
                    return "end"
                cmds += 1
                status, code = sim.command(cmd, arg)
                if status == "failed":
                    failure = code
                    return "end"
                if evaluate == "on_goals_met" and sim.goals_ok():
                    return "goals_met"
                if status == "blocked":
                    break
        return None

    r = exec_list(prog.get("main", []))
    if failure is None and not sim.goals_ok():
        failure = "goals_not_met"
    success = failure is None
    stars = 0
    if success:
        par = st["par"]
        slack = (st.get("stars") or {}).get("two_star_block_slack", 2)
        cslack = (st.get("stars") or {}).get("two_star_command_slack")
        pc = par.get("commands")
        stars = 1
        if blocks_used <= par["blocks"] + slack and (pc is None or cslack is None or cmds <= pc + cslack):
            stars = 2
        if blocks_used <= par["blocks"] and (pc is None or cmds <= pc):
            stars = 3
    return dict(success=success, failure_code=failure, blocks_used=blocks_used, commands_executed=cmds,
                stars=stars, warnings=sim.warnings)


# ------------------------------------------------------------------------------------------------ par search
def l1_moves(st, input_limits=None, honor_limits=True):
    """All single L1 statement nodes the palette allows: (block_id, steps|None)."""
    cat = catalog()
    out = []
    for bid in st["palette"]["blocks"]:
        b = cat[bid]
        if b["execution"]["kind"] != "command":
            return None                      # non-L1 palette: search not supported
        if b["execution"].get("repeat_input"):
            ip = next(i for i in b["inputs"] if i["name"] == b["execution"]["repeat_input"])
            lo, hi = ip["min"], ip["max"]
            lim = (input_limits or {}).get(f"{bid}.{ip['name']}") if honor_limits else None
            if lim:
                lo, hi = lim.get("min", lo), lim.get("max", hi)
            out += [(bid, n) for n in range(lo, hi + 1)]
        else:
            out.append((bid, None))
    return out


def better_program_exists(st, par, input_limits=None, honor_limits=True, cap=400_000):
    """Brute force: is there a successful L1 program lexicographically better than (par.blocks, par.commands)?
    Returns (found_program_or_None, explored, complete)."""
    import itertools
    moves = l1_moves(st, input_limits, honor_limits)
    if moves is None:
        return None, 0, False
    explored = 0
    pb, pc = par["blocks"], par.get("commands")
    for k in range(1, pb + 1):
        if len(moves) ** k > cap:
            return None, explored, False
        for seq in itertools.product(moves, repeat=k):
            explored += 1
            prog = {"main": [{"node_id": f"n{i+1}", "block_id": b, **({"params": {"steps": s}} if s else {})}
                             for i, (b, s) in enumerate(seq)]}
            try:
                r = run_solution(st, prog)
            except Unsupported:
                return None, explored, False
            if r["success"] and (k < pb or (pc is not None and r["commands_executed"] < pc)):
                return [(b, s) for b, s in seq], explored, True
    return None, explored, True
