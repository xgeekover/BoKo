"""Claim 2 — schema conformance of W1 stage JSON (12, extracted from adventure_island.md), the
W1 world.json draft, and docs/module-system/examples/** against the DATA_MODEL v0.3 field tables.
Reference solutions are re-run on an independent L1 simulator (schema_lib.Sim).
invalid/ examples: what the validator finds must equal what examples/README says it should find.
"""
from __future__ import annotations

import json
import re
from pathlib import Path

from common import DOC, DOCS, Ctx, code_blocks, lines, rel, where
from schema_lib import (ADVANCE_ON, ACH_TYPES, CORE_LIMITS, ENT, FAIL_CODES, GOAL_TYPES, LEARN, LIMITS, PRESETS,
                        RX_COLOR, RX_CORE_ASSET, RX_ENTITY, RX_LOCAL, RX_LOCKEY, RX_MARKER, RX_MODULE,
                        RX_PLACEHOLDER, RX_SEMVER, RX_SOLUTION, RX_TUT_UI, STAGE_KEYS, TILES, UNLOCK_TYPES,
                        DEFAULT_LEGEND, Issues, Unsupported, all_nodes, catalog, count_blocks, is_int, lexical,
                        run_solution, validate_program)

EX = DOCS / "module-system/examples"


def nsid(v, mod=None):
    if not isinstance(v, str) or v.count(".") != 1 or len(v) > 72:
        return False
    m, l = v.split(".")
    return bool(RX_MODULE.match(m) and RX_LOCAL.match(l) and (mod is None or m == mod))


def lockey(v, mod=None):
    return isinstance(v, str) and bool(RX_LOCKEY.match(v)) and (mod is None or v.split(".")[0] == mod)


# --------------------------------------------------------------------------------------------- stage
def validate_stage(st, iss: Issues, *, module, local, world=None, content_rule=None):
    P = f"stage {module}.{local}"
    req = ["format", "schema_version", "stage_id", "title_key", "briefing_key", "learning", "board", "actor", "goals",
           "palette", "par", "hints", "reference_solutions"]
    for k in req:
        if k not in st:
            iss.add("STAGE_MISSING_FIELD", P, f"$.{k}")
    for k in st:
        if k not in STAGE_KEYS and not k.startswith("x_"):
            iss.add("STAGE_UNKNOWN_FIELD", P, f"$.{k}")
        if k.startswith("x_"):
            iss.add("R1_X_FIELD_IGNORED", P, f"$.{k} is ignored by the loader (R-4)")
    if st.get("format") != "boko.stage":
        iss.add("STAGE_BAD_FORMAT", P, st.get("format"))
    if st.get("stage_id") != f"{module}.{local}":
        iss.add("STAGE_BAD_VALUE", P, f"stage_id {st.get('stage_id')} != file {module}.{local}")
    if st.get("kind", "normal") not in ("normal", "tutorial", "challenge"):
        iss.add("STAGE_BAD_VALUE", P, f"kind {st.get('kind')}")
    for k, suffix in (("title_key", "title"), ("briefing_key", "briefing"), ("success_key", "success")):
        v = st.get(k)
        if v is None and k == "success_key":
            continue
        if not lockey(v, module):
            iss.add("STAGE_BAD_VALUE", P, f"{k} {v!r} not a {module}.* LocKey")
        elif v != f"{module}.stage.{local}.{suffix}":
            iss.add("R1_LOCKEY_AREA", P, f"{k} {v} ≠ DM §3.2 form {module}.stage.{local}.{suffix}")
    # learning
    L = st.get("learning", {})
    objs = L.get("objectives", [])
    if not objs:
        iss.add("STAGE_BAD_VALUE", P, "learning.objectives empty")
    for o in objs:
        if not nsid(o, module):
            iss.add("STAGE_BAD_VALUE", P, f"objective {o}")
        if world and o not in {x["objective_id"] for x in world.get("learning_objectives", [])}:
            iss.add("REF_UNKNOWN_ID", P, f"objective {o} not in world.learning_objectives")
    for c in L.get("concepts", []):
        if c not in LEARN:
            iss.add("STAGE_BAD_VALUE", P, f"concept {c}")
    if not (is_int(L.get("level")) and 1 <= L["level"] <= 5):
        iss.add("STAGE_BAD_VALUE", P, f"learning.level {L.get('level')}")
    # board
    B = st.get("board", {})
    size = B.get("size")
    if not (isinstance(size, list) and len(size) == 2 and all(is_int(x) for x in size)):
        iss.add("STAGE_NOT_INTEGER" if isinstance(size, list) else "STAGE_BAD_VALUE", P, f"board.size {size}")
        return
    w, d = int(size[0]), int(size[1])
    if not (1 <= w <= 16 and 1 <= d <= 16):
        iss.add("STAGE_BAD_VALUE", P, f"board.size {size} outside 1..16")
    if content_rule and (w > content_rule or d > content_rule):
        iss.add("R1_BOARD_CONTENT_SIZE", P, f"board {w}x{d} > content rule {content_rule}x{content_rule} (D-038)")
    legend = dict(DEFAULT_LEGEND)
    legend.update(B.get("legend") or {})
    tiles = B.get("tiles", [])
    if len(tiles) != d or any(len(r) != w for r in tiles):
        iss.add("STAGE_BAD_VALUE", P, f"tiles shape {[len(r) for r in tiles]} vs {w}x{d}")
        return
    for r in tiles:
        for ch in r:
            if ch not in legend:
                iss.add("STAGE_BAD_VALUE", P, f"tile char {ch!r} not in legend")
    hs = B.get("heights")
    if hs is not None:
        if len(hs) != d or any(len(r) != w or not r.isdigit() for r in hs):
            iss.add("STAGE_BAD_VALUE", P, "heights shape/digits")
            hs = None
    H = [[int(c) for c in r] for r in hs] if hs else [[0] * w for _ in range(d)]

    def inb(c):
        return isinstance(c, list) and len(c) == 2 and all(is_int(x) for x in c) and 0 <= c[0] < w and 0 <= c[1] < d

    def tile_at(c):
        return legend.get(tiles[c[1]][c[0]])
    # entities
    ents = st.get("entities", [])
    ids, cells = set(), {}
    for e in ents:
        eid = e.get("id")
        if not isinstance(eid, str) or not RX_ENTITY.match(eid) or eid == "boko":
            iss.add("STAGE_BAD_VALUE", P, f"entity id {eid}")
        if eid in ids:
            iss.add("ID_DUPLICATE", P, f"entity id {eid}")
        ids.add(eid)
        ty = e.get("type")
        if ty not in ENT:
            iss.add("STAGE_UNKNOWN_MECHANIC", P, f"entity {eid} type {ty}")
            continue
        c = e.get("cell")
        if not inb(c):
            iss.add("STAGE_CELL_OUT_OF_BOARD", P, f"entity {eid} cell {c}")
            continue
        if tile_at(c) not in ENT[ty]["tiles"]:
            iss.add("STAGE_BAD_VALUE", P, f"entity {eid} {ty} on tile {tile_at(c)} ∉ allowed_tiles {sorted(ENT[ty]['tiles'])}")
        if tuple(c) in cells:
            iss.add("STAGE_BAD_VALUE", P, f"two entities on {c} ({cells[tuple(c)]}, {eid})")
        cells[tuple(c)] = eid
        if "state" in e:
            if ty == "timed_platform":
                iss.add("STAGE_BAD_ENTITY_STATE", P, f"{eid}: timed_platform must not set state")
            elif e["state"] not in ENT[ty]["states"]:
                iss.add("STAGE_BAD_ENTITY_STATE", P, f"{eid}: state {e['state']}")
        prm = e.get("params", {}) or {}
        for k, v in prm.items():
            spec = ENT[ty]["params"].get(k)
            if spec is None:
                iss.add("STAGE_BAD_ENTITY_PARAM", P, f"{eid}: unknown param {k}")
            elif isinstance(spec, tuple) and spec[0] == "int":
                if not is_int(v) or not (spec[1] <= v <= spec[2]):
                    iss.add("STAGE_BAD_ENTITY_PARAM", P, f"{eid}: {k}={v} outside {spec[1]}..{spec[2]}")
            elif isinstance(spec, tuple) and spec[0] == "enum" and v not in spec[1]:
                iss.add("STAGE_BAD_ENTITY_PARAM", P, f"{eid}: {k}={v} ∉ {spec[1]}")
            elif spec == "nsid" and not nsid(v):
                iss.add("STAGE_BAD_ENTITY_PARAM", P, f"{eid}: {k}={v} not NsId")
            elif spec == "lockey" and not lockey(v, module):
                iss.add("STAGE_BAD_ENTITY_PARAM", P, f"{eid}: {k}={v} not {module}.* LocKey")
        if ty == "timed_platform":
            per, on, ph = prm.get("period", 4), prm.get("solid_ticks", 2), prm.get("phase", 0)
            if not (1 <= on <= per - 1 and 0 <= ph <= per - 1):
                iss.add("STAGE_BAD_ENTITY_PARAM", P, f"{eid}: period={per} solid_ticks={on} phase={ph} violates CycleSpec")
        if ty == "switch":
            for t in prm.get("links", []):
                tgt = next((x for x in ents if x.get("id") == t), None)
                if not tgt or tgt.get("type") not in ("door", "bridge", "conveyor"):
                    iss.add("REF_UNKNOWN_ID", P, f"{eid}: link {t} not an accepts_links entity")
        if ty == "npc":
            if world and prm.get("npc_id") not in {n["npc_id"] for n in world.get("npcs", [])}:
                iss.add("REF_UNKNOWN_ID", P, f"{eid}: npc_id {prm.get('npc_id')} not in world.npcs")
            for it in prm.get("accepts", []):
                if it not in ("gem", "coin", "key", "package"):
                    iss.add("STAGE_BAD_ENTITY_PARAM", P, f"{eid}: accepts {it}")
    # actor
    A = st.get("actor", {})
    sc = (A.get("start") or {}).get("cell")
    if not inb(sc):
        iss.add("STAGE_ACTOR_START_INVALID", P, f"start {sc} not in board")
    else:
        t = tile_at(sc)
        e = next((x for x in ents if x.get("cell") == sc), None)
        ok = TILES.get(t, {}).get("passable") and TILES.get(t, {}).get("hazard") == "none"
        if e:
            ty = e.get("type")
            if ty == "timed_platform":
                p = e.get("params", {})
                ok = ((0 + p.get("phase", 0)) % p.get("period", 4)) < p.get("solid_ticks", 2)
            elif ty == "coin":
                ok = False
            elif ty in ("npc", "obstacle") or (ty == "door" and e.get("state", "closed") == "closed"):
                ok = False
            elif ty == "bridge":
                ok = e.get("state", "retracted") == "extended"
        if not ok:
            iss.add("STAGE_ACTOR_START_INVALID", P, f"start {sc} tile {t} entity {e and e.get('type')}")
    if (A.get("start") or {}).get("facing") not in ("N", "E", "S", "W"):
        iss.add("STAGE_BAD_VALUE", P, f"facing {(A.get('start') or {}).get('facing')}")
    for k, v in (A.get("inventory") or {}).items():
        if k not in ("gem", "coin", "key", "package") or not is_int(v) or v < 0:
            iss.add("STAGE_BAD_VALUE", P, f"inventory {k}={v}")
    # goals
    G = st.get("goals", {})
    if G.get("mode", "all") != "all" or G.get("evaluate", "on_program_end") not in ("on_program_end", "on_goals_met"):
        iss.add("STAGE_BAD_VALUE", P, f"goals mode/evaluate {G.get('mode')}/{G.get('evaluate')}")
    if "evaluate" not in G and module == "adventure_island":
        iss.add("R1_W1_EVALUATE_EXPLICIT", P, "DM §7.5: W1 states evaluate explicitly in every stage")
    if not G.get("list"):
        iss.add("STAGE_GOAL_INVALID", P, "goals.list empty")
    for g in G.get("list", []):
        t = g.get("type")
        if t not in GOAL_TYPES:
            iss.add("STAGE_GOAL_INVALID", P, f"goal type {t}")
            continue
        if t == "reach" and g.get("cell") is not None and not inb(g["cell"]):
            iss.add("STAGE_GOAL_INVALID", P, f"reach cell {g['cell']}")
        if t in ("collect_all", "collect_count"):
            et = g.get("entity_type")
            if et not in ("gem", "coin", "key", "package", "fuel_cell"):
                iss.add("STAGE_GOAL_INVALID", P, f"{t} entity_type {et}")
            n = sum(1 for e in ents if e.get("type") == et and inb(e.get("cell")))
            if n == 0:
                iss.add("STAGE_GOAL_INVALID", P, f"{t} {et}: no such entity on board")
        if t == "deliver":
            tgt = next((e for e in ents if e.get("id") == g.get("to_entity_id")), None)
            if not tgt or tgt.get("type") != "npc":
                iss.add("STAGE_GOAL_INVALID", P, f"deliver to {g.get('to_entity_id')} not an npc")
            if g.get("item") not in ("package", "gem", "key"):
                iss.add("STAGE_GOAL_INVALID", P, f"deliver item {g.get('item')}")
            elif tgt and g.get("item") not in (tgt.get("params") or {}).get("accepts", []):
                iss.add("STAGE_GOAL_INVALID", P, f"deliver item {g.get('item')} ∉ npc accepts")
    # palette
    PAL = st.get("palette", {})
    cat = catalog()
    blocks = PAL.get("blocks", [])
    if not blocks or len(blocks) != len(set(blocks)) or any(b not in cat for b in blocks):
        iss.add("STAGE_PALETTE_INVALID", P, f"blocks {blocks}")
    par = st.get("par", {})
    if not is_int(par.get("blocks")) or par.get("blocks", 0) < 1:
        iss.add("STAGE_NOT_INTEGER" if isinstance(par.get("blocks"), float) else "STAGE_BAD_VALUE", P, f"par.blocks {par.get('blocks')}")
    if par.get("commands") is not None and not is_int(par.get("commands")):
        iss.add("STAGE_NOT_INTEGER", P, f"par.commands {par.get('commands')}")
    if PAL.get("max_blocks") is not None and is_int(par.get("blocks")) and PAL["max_blocks"] < par["blocks"]:
        iss.add("STAGE_PALETTE_INVALID", P, f"max_blocks {PAL['max_blocks']} < par.blocks {par['blocks']}")
    for k in (PAL.get("block_limits") or {}):
        if k not in blocks:
            iss.add("STAGE_PALETTE_INVALID", P, f"block_limits key {k} ∉ blocks")
    for k in ("max_functions", "max_variables"):
        if k in PAL and not (is_int(PAL[k]) and 0 <= PAL[k] <= 8):
            iss.add("STAGE_PALETTE_INVALID", P, f"{k} {PAL[k]}")
    ilim = PAL.get("input_limits") or {}
    for k, v in ilim.items():
        bid, _, inp = k.partition(".")
        b = cat.get(bid)
        ip = next((i for i in (b or {}).get("inputs", []) if i["name"] == inp), None)
        if bid not in blocks or not ip or ip["type"] != "int":
            iss.add("STAGE_PALETTE_INVALID", P, f"input_limits {k}")
            continue
        lo, hi = v.get("min"), v.get("max")
        if lo is None or hi is None:
            iss.add("STAGE_PALETTE_INVALID", P, f"input_limits {k} needs both min and max ({v})")
    # hints
    hints = st.get("hints", [])
    lv = [h.get("level") for h in hints]
    if lv != list(range(1, len(lv) + 1)) or not 1 <= len(lv) <= 3:
        iss.add("STAGE_HINTS_INVALID", P, f"levels {lv}")
    for h in hints:
        if not lockey(h.get("text_key"), module):
            iss.add("STAGE_HINTS_INVALID", P, f"text_key {h.get('text_key')}")
        elif h["text_key"] != f"{module}.stage.{local}.hint.{h.get('level')}":
            iss.add("R1_LOCKEY_AREA", P, f"hint key {h['text_key']}")
        for c in h.get("highlight_cells", []):
            if not inb(c):
                iss.add("STAGE_HINTS_INVALID", P, f"highlight_cell {c}")
        for b in h.get("highlight_blocks", []):
            if b not in blocks:
                iss.add("STAGE_HINTS_INVALID", P, f"highlight_block {b} ∉ palette")
        r = h.get("reveal_solution_prefix", 0)
        if r and (h.get("level") != 3 or (is_int(par.get("blocks")) and r > par["blocks"] // 2)):
            iss.add("STAGE_HINTS_INVALID", P, f"reveal_solution_prefix {r} (level {h.get('level')}, par.blocks {par.get('blocks')})")
        for fc in h.get("for_failure_codes", []):
            if fc not in FAIL_CODES:
                iss.add("STAGE_HINTS_INVALID", P, f"for_failure_codes {fc}")
    # execution limits
    for k, v in (st.get("execution_limits") or {}).items():
        if k not in LIMITS or not is_int(v) or not (LIMITS[k][0] <= v <= LIMITS[k][1]):
            iss.add("STAGE_LIMITS_INVALID", P, f"{k}={v}")
    # presentation / tutorial
    pr = st.get("presentation") or {}
    if pr.get("camera_preset", "iso_default") not in PRESETS["board_camera"]:
        iss.add("STAGE_BAD_VALUE", P, f"camera_preset {pr.get('camera_preset')}")
    for tstep in st.get("tutorial") or []:
        ui = (tstep.get("highlight") or {}).get("ui")
        if ui is not None:
            ok = bool(RX_TUT_UI.match(ui)) and any(
                re.fullmatch(t.replace("*", "[a-z0-9_]+"), ui) for t in PRESETS["tutorial_targets"])
            if not ok:
                iss.add("STAGE_BAD_VALUE", P, f"tutorial highlight.ui {ui} ∉ presets.tutorial_targets")
        if tstep.get("advance_on") not in ADVANCE_ON:
            iss.add("STAGE_BAD_VALUE", P, f"advance_on {tstep.get('advance_on')}")
        tk = tstep.get("text_key")
        if not lockey(tk, module):
            iss.add("STAGE_BAD_VALUE", P, f"tutorial text_key {tk}")
        elif not re.fullmatch(rf"{module}\.tutorial\.{local}\.[0-9]+", tk):
            iss.add("R1_LOCKEY_AREA", P, f"tutorial key {tk} ≠ DM §3.2 {module}.tutorial.{local}.<n>")
        for c in (tstep.get("highlight") or {}).get("cells", []):
            if not inb(c):
                iss.add("STAGE_BAD_VALUE", P, f"tutorial cell {c}")
    # starter program
    if st.get("starter_program") is not None:
        validate_program(st["starter_program"], PAL, iss, P + " starter_program", ilim)
    # reference solutions
    sols = st.get("reference_solutions", [])
    sids = [s.get("solution_id") for s in sols]
    if len(sids) != len(set(sids)) or any(not RX_SOLUTION.match(str(s)) for s in sids):
        iss.add("STAGE_BAD_VALUE", P, f"solution ids {sids}")
    if not any(s.get("expect", {}).get("success") is True and s.get("expect", {}).get("stars") == 3 for s in sols):
        iss.add("STAGE_NO_THREE_STAR_SOLUTION", P, "no expect.success=true ∧ stars=3")
    results = []
    for s in sols:
        sp = f"{P} solution {s.get('solution_id')}"
        validate_program(s.get("program"), PAL, iss, sp, ilim)
        try:
            r = run_solution(st, s["program"])
        except (Unsupported, KeyError, StopIteration) as e:
            iss.add("R1_SIM_UNSUPPORTED", sp, f"simulator cannot run: {e!r}")
            continue
        results.append((s, r))
        ex = s.get("expect", {})
        mism = []
        if ex.get("success") != r["success"]:
            mism.append(f"success exp {ex.get('success')} got {r['success']} ({r['failure_code']})")
        if ex.get("failure_code") and ex["failure_code"] != r["failure_code"]:
            mism.append(f"failure_code exp {ex['failure_code']} got {r['failure_code']}")
        for k in ("stars", "blocks_used", "commands_executed"):
            if ex.get(k) is not None and ex[k] != r[k]:
                mism.append(f"{k} exp {ex[k]} got {r[k]}")
        if mism:
            iss.add("STAGE_SOLUTION_FAILED" if ex.get("success") and not r["success"] else "STAGE_SOLUTION_MISMATCH",
                    sp, "; ".join(mism))
        if s.get("solution_id") == "par" and r["success"]:
            if r["blocks_used"] != par.get("blocks") or (par.get("commands") is not None and r["commands_executed"] != par["commands"]):
                iss.add("STAGE_PAR_MISMATCH", sp, f"par {par} but par solution = ({r['blocks_used']}, {r['commands_executed']})")
    # D-021/GD: execution_limits.max_commands = max(50, 3 × par.commands) (W1 §4.0 claim)
    if module == "adventure_island" and is_int(par.get("commands")):
        want = max(50, 3 * par["commands"])
        got = (st.get("execution_limits") or {}).get("max_commands")
        if got != want:
            iss.add("R1_W1_MAX_COMMANDS", P, f"execution_limits.max_commands {got} ≠ max(50, 3×{par['commands']})={want}")
    return results


# --------------------------------------------------------------------------------------------- world
def validate_world(wd, iss: Issues, *, module, manifest=None, script_ids=None):
    P = f"world {module}"
    for k in ("format", "schema_version", "world_id", "map", "unlock", "theme", "hub", "missions", "learning_objectives"):
        if k not in wd:
            iss.add("WORLD_MISSING_FIELD", P, f"$.{k}")
    if wd.get("world_id") != module:
        iss.add("WORLD_ID_MISMATCH", P, f"world_id {wd.get('world_id')} ≠ {module}")
    m = wd.get("map", {})
    if not is_int(m.get("order")):
        iss.add("WORLD_BAD_VALUE", P, f"map.order {m.get('order')}")
    if m.get("map_anchor") is not None and m["map_anchor"] not in PRESETS["map_anchor"]:
        iss.add("WORLD_BAD_VALUE", P, f"map_anchor {m['map_anchor']}")
    if wd.get("tagline_key") is not None and wd["tagline_key"] != f"{module}.world.tagline":
        iss.add("R1_LOCKEY_AREA", P, f"tagline_key {wd['tagline_key']}")

    def unlock_spec(u, where_):
        if u is None:
            return
        if u.get("mode") not in ("all", "any"):
            iss.add("WORLD_BAD_VALUE", P, f"{where_}.mode {u.get('mode')}")
        for c in u.get("requires", []):
            if c.get("type") not in UNLOCK_TYPES:
                iss.add("WORLD_BAD_VALUE", P, f"{where_} condition type {c.get('type')} ∉ DM §8.4")
    unlock_spec(wd.get("unlock"), "unlock")
    comp = wd.get("completion", {"type": "all_stages"})
    if comp.get("type") not in ("all_stages", "stages_count", "all_missions"):
        iss.add("WORLD_BAD_VALUE", P, f"completion {comp}")
    th = wd.get("theme", {})
    pal = th.get("palette", {})
    for k in ("sky_top", "sky_bottom", "tile_top", "tile_side", "accent", "fog"):
        if not RX_COLOR.match(str(pal.get(k, ""))):
            iss.add("WORLD_BAD_VALUE", P, f"theme.palette.{k} {pal.get(k)}")
    if th.get("tile_style") not in PRESETS["tile_style"]:
        iss.add("WORLD_BAD_VALUE", P, f"tile_style {th.get('tile_style')}")
    hub = wd.get("hub", {})
    if not RX_MARKER.match(str(hub.get("player_spawn", ""))):
        iss.add("WORLD_BAD_VALUE", P, f"hub.player_spawn {hub.get('player_spawn')}")
    if hub.get("camera_preset", "follow_default") not in PRESETS["hub_camera"]:
        iss.add("WORLD_BAD_VALUE", P, f"hub.camera_preset {hub.get('camera_preset')}")
    for k in ("presentation_hook", "intro_cutscene"):
        v = hub.get(k)
        if v is not None and v not in (script_ids or set()):
            iss.add("REF_UNKNOWN_SCRIPT_ID", P, f"hub.{k} {v}")
    npcs = {}
    for n in wd.get("npcs", []):
        nid = n.get("npc_id")
        if not nsid(nid, module):
            iss.add("WORLD_BAD_VALUE", P, f"npc_id {nid}")
        npcs[nid] = n
        loc = nid.split(".")[1] if isinstance(nid, str) and "." in nid else ""
        if n.get("name_key") != f"{module}.npc.{loc}.name":
            iss.add("R1_LOCKEY_AREA", P, f"npc name_key {n.get('name_key')}")
        if not (isinstance(n.get("rig"), str) and n["rig"].startswith("core.rig.") and RX_CORE_ASSET.match(n["rig"])):
            iss.add("WORLD_BAD_VALUE", P, f"npc rig {n.get('rig')}")
        ap = n.get("appearance") or {}
        if "body_color" in ap and not RX_COLOR.match(str(ap["body_color"])):
            iss.add("WORLD_BAD_VALUE", P, f"npc body_color {ap['body_color']}")
        if ap.get("accessory") is not None and not RX_CORE_ASSET.match(str(ap["accessory"])):
            iss.add("WORLD_BAD_VALUE", P, f"npc accessory {ap['accessory']}")
        if not RX_MARKER.match(str(n.get("hub_anchor", ""))):
            iss.add("WORLD_BAD_VALUE", P, f"hub_anchor {n.get('hub_anchor')}")
        for k in n.get("idle_line_keys", []):
            if not re.fullmatch(rf"{module}\.npc\.{loc}\.idle\.[0-9]+", str(k)):
                iss.add("R1_LOCKEY_AREA", P, f"idle_line_key {k}")
    stage_owner = {}
    stage_list = (manifest or {}).get("stage_list")
    for ms in wd.get("missions", []):
        mid = ms.get("mission_id")
        if not nsid(mid, module):
            iss.add("WORLD_BAD_VALUE", P, f"mission_id {mid}")
        if ms.get("npc_id") not in npcs:
            iss.add("REF_UNKNOWN_ID", P, f"mission {mid} npc_id {ms.get('npc_id')}")
        if not ms.get("intro_keys"):
            iss.add("WORLD_BAD_VALUE", P, f"mission {mid} intro_keys empty")
        if not ms.get("stage_ids"):
            iss.add("WORLD_BAD_VALUE", P, f"mission {mid} stage_ids empty")
        for s in ms.get("stage_ids", []):
            if s in stage_owner:
                iss.add("WORLD_BAD_VALUE", P, f"stage {s} in two missions")
            stage_owner[s] = mid
            if stage_list is not None and s not in stage_list:
                iss.add("REF_UNKNOWN_ID", P, f"mission {mid} stage {s} ∉ stage_list")
        unlock_spec(ms.get("unlock"), f"mission {mid}.unlock")
    if not wd.get("learning_objectives"):
        iss.add("WORLD_BAD_VALUE", P, "learning_objectives empty")
    for o in wd.get("learning_objectives", []):
        if not nsid(o.get("objective_id"), module) or o.get("category") not in LEARN or not (1 <= o.get("level", 0) <= 5):
            iss.add("WORLD_BAD_VALUE", P, f"objective {o.get('objective_id')}")
    for a in wd.get("achievements", []):
        aid = a.get("achievement_id")
        if not nsid(aid, module) or not str(aid).split(".")[-1].startswith("ach_"):
            iss.add("WORLD_BAD_VALUE", P, f"achievement_id {aid}")
        c = (a.get("condition") or {}).get("type")
        if c not in ACH_TYPES:
            iss.add("WORLD_BAD_VALUE", P, f"achievement {aid} condition {c}")
        for k in ("name_key", "description_key"):
            if not lockey(a.get(k), module):
                iss.add("WORLD_BAD_VALUE", P, f"achievement {aid} {k}")
            elif a[k].split(".")[1] not in ("ach",):
                pass
        if a.get("name_key") and a["name_key"].split(".")[1] not in ("world", "stage", "npc", "mission", "obj", "tutorial"):
            iss.add("R1_LOCKEY_AREA", P, f"achievement key area {a['name_key']} (DM §3.2 lists no <module>.ach.* area)")
    for c in wd.get("cosmetics", []):
        cid = c.get("cosmetic_id")
        if not nsid(cid, module) or not str(cid).split(".")[-1].startswith("cos_"):
            iss.add("WORLD_BAD_VALUE", P, f"cosmetic_id {cid}")
        if c.get("slot") not in ("hat", "outfit", "body_color", "accessory"):
            iss.add("WORLD_BAD_VALUE", P, f"cosmetic {cid} slot {c.get('slot')}")
        if c.get("source") not in ("shop", "reward", "achievement", "default"):
            iss.add("WORLD_BAD_VALUE", P, f"cosmetic {cid} source {c.get('source')}")
        v = c.get("visual") or {}
        if v.get("kind") not in ("procedural", "scene") or (v.get("color") is not None and not RX_COLOR.match(v["color"])):
            iss.add("WORLD_BAD_VALUE", P, f"cosmetic {cid} visual {v}")
        if c.get("name_key") and c["name_key"].split(".")[1] not in ("world", "stage", "npc", "mission", "obj", "tutorial"):
            iss.add("R1_LOCKEY_AREA", P, f"cosmetic key area {c['name_key']} (DM §3.2 lists no <module>.cos.* area)")
    for it in ((wd.get("rewards") or {}).get("world_complete") or {}).get("items", []):
        if it not in {c.get("cosmetic_id") for c in wd.get("cosmetics", [])}:
            iss.add("REF_UNKNOWN_ID", P, f"rewards item {it}")
    return stage_owner


# --------------------------------------------------------------------------------------------- manifest / locale
def validate_manifest(mf, iss: Issues, *, dirname):
    P = f"manifest {dirname}"
    for k in ("format", "schema_version", "module_id", "module_version", "minimum_core_version", "display_name",
              "description", "thumbnail", "entry_scene", "stage_list", "dependencies", "learning_categories",
              "supported_locales"):
        if k not in mf:
            iss.add("MANIFEST_MISSING_FIELD", P, f"$.{k}")
    if mf.get("module_id") != dirname:
        iss.add("MANIFEST_BAD_VALUE", P, f"module_id {mf.get('module_id')} ≠ dir {dirname}")
    for k in ("module_version", "minimum_core_version"):
        if k in mf and not RX_SEMVER.match(str(mf[k])):
            iss.add("VERSION_BAD_SEMVER", P, f"{k} {mf[k]}")
    sl = mf.get("stage_list", [])
    if not (1 <= len(sl) <= 64) or len(sl) != len(set(sl)) or not all(nsid(s, dirname) for s in sl):
        iss.add("MANIFEST_BAD_VALUE", P, f"stage_list {sl}")
    if not {"ko", "en"} <= set(mf.get("supported_locales", [])):
        iss.add("MANIFEST_BAD_VALUE", P, "supported_locales must include ko,en")
    for c in mf.get("learning_categories", []):
        if c not in LEARN:
            iss.add("MANIFEST_BAD_VALUE", P, f"learning_category {c}")
    for k in ("display_name", "description"):
        if k in mf and mf[k] != f"{dirname}.world.{'name' if k == 'display_name' else 'description'}":
            iss.add("R1_LOCKEY_AREA", P, f"{k} {mf[k]}")


def validate_locale(lc, iss: Issues, *, module, locale):
    P = f"locale {module}/{locale}"
    if lc.get("format") != "boko.locale" or lc.get("locale") != locale or lc.get("namespace") != module:
        iss.add("LOC_BAD_VALUE", P, f"format/locale/namespace {lc.get('format')}/{lc.get('locale')}/{lc.get('namespace')}")
    for k, v in (lc.get("messages") or {}).items():
        if not RX_LOCKEY.match(k):
            iss.add("LOC_BAD_KEY", P, k)
        if k.split(".")[0] != module:
            iss.add("LOC_FOREIGN_KEY", P, k)
        if not isinstance(v, str) or not v or len(v) > 2000:
            iss.add("LOC_BAD_VALUE", P, k)
            continue
        for ph in RX_PLACEHOLDER.findall(v):
            if not re.fullmatch(r"[a-z_]+", ph):
                iss.add("LOC_BAD_PLACEHOLDER", P, f"{k}: {{{ph}}}")
        if re.search(r"https?://|www\.", v):
            iss.add("LOC_URL_IN_TEXT", P, k)
    return set((lc.get("messages") or {}).keys())


# --------------------------------------------------------------------------------------------- extraction
def w1_json():
    """(world, {local: (line, stage)}) from adventure_island.md fenced json blocks."""
    world, stages = None, {}
    for ln, lang, body in code_blocks(DOC["W1"], "json"):
        obj = json.loads(body)
        if obj.get("format") == "boko.world":
            world = (ln, obj)
        elif obj.get("format") == "boko.stage":
            stages[obj["stage_id"].split(".")[1]] = (ln, obj)
    return world, stages


def keys_referenced(obj):
    out = set()

    def rec(o):
        if isinstance(o, dict):
            for k, v in o.items():
                if isinstance(v, str) and (k.endswith("_key") or k in ("display_name", "description")) and "." in v:
                    out.add(v)
                if isinstance(v, list) and k.endswith("_keys"):
                    out.update(x for x in v if isinstance(x, str))
                rec(v)
        elif isinstance(o, list):
            for v in o:
                rec(v)
    rec(obj)
    return out


# --------------------------------------------------------------------------------------------- run
def report(ctx, name, iss, code, severity, where_, filt=None, known_fn=None):
    sel = [i for i in iss if (filt is None or filt(i))]
    bad = [(where_, f"{c} {p}: {m}") for c, p, m in sel]
    ctx.items(name, bad, code=code, severity=severity, known_fn=known_fn)


def run(ctx: Ctx):
    # ---------------- W1 (12 stages + world draft)
    (wl, world), stages = w1_json()
    ctx.check("W1: 12 stage JSON blocks in adventure_island.md", len(stages) == 12, code="SCH-W1-COUNT",
              evidence=f"found {sorted(stages)}")
    witer = Issues()
    owner = validate_world(world, witer, module="adventure_island",
                           manifest={"stage_list": [f"adventure_island.{s}" for s in sorted(stages)]},
                           # (Queen 11-29) manifest `scripts`에 선언된 script_id를 W1 문서에서 읽는다(하드코딩 빈 집합 제거)
                           script_ids=set(re.findall(r'"script_id"\s*:\s*"([a-z0-9_]+)"', open(DOC["W1"], encoding="utf-8").read())))
    siss = {}
    all_results = {}
    for local, (ln, st) in sorted(stages.items()):
        iss = Issues()
        res = validate_stage(st, iss, module="adventure_island", local=local, world=world, content_rule=8)
        if owner.get(st["stage_id"]) != st.get("mission_id"):
            iss.add("REF_UNKNOWN_ID", f"stage adventure_island.{local}",
                    f"mission_id {st.get('mission_id')} but world puts it in {owner.get(st['stage_id'])}")
        siss[local] = (ln, iss)
        all_results[local] = res
    # group by issue code so each code is one finding
    flat = [(c, p, m, ln) for local, (ln, iss) in siss.items() for c, p, m in iss] + \
           [(c, p, m, wl) for c, p, m in witer]
    # key-area questions (tutorial / ach / cos areas) are owned by check_lockeys (LOC-AREA) — avoid double counting
    flat = [x for x in flat if not (x[0] == "R1_LOCKEY_AREA" and re.search(r"tutorial key|key area", x[2]))]
    groups = {}
    for c, p, m, ln in flat:
        groups.setdefault(c, []).append((where(DOC["W1"], ln), f"{p}: {m}"))
    sev = {"STAGE_SOLUTION_FAILED": "CRITICAL", "STAGE_SOLUTION_MISMATCH": "CRITICAL", "STAGE_PAR_MISMATCH": "MAJOR",
           "STAGE_PROGRAM_INVALID": "CRITICAL", "STAGE_NO_THREE_STAR_SOLUTION": "CRITICAL",
           "R1_X_FIELD_IGNORED": "MAJOR", "R1_LOCKEY_AREA": "MINOR", "R1_W1_MAX_COMMANDS": "MINOR",
           "R1_SIM_UNSUPPORTED": "MINOR", "R1_BOARD_CONTENT_SIZE": "MINOR", "R1_W1_EVALUATE_EXPLICIT": "MINOR"}
    total_checks = ["STAGE_MISSING_FIELD", "STAGE_UNKNOWN_FIELD", "STAGE_BAD_VALUE", "STAGE_NOT_INTEGER",
                    "STAGE_UNKNOWN_MECHANIC", "STAGE_CELL_OUT_OF_BOARD", "STAGE_BAD_ENTITY_STATE",
                    "STAGE_BAD_ENTITY_PARAM", "STAGE_ACTOR_START_INVALID", "STAGE_GOAL_INVALID",
                    "STAGE_PALETTE_INVALID", "STAGE_HINTS_INVALID", "STAGE_LIMITS_INVALID", "STAGE_PROGRAM_INVALID",
                    "STAGE_NO_THREE_STAR_SOLUTION", "STAGE_SOLUTION_FAILED", "STAGE_SOLUTION_MISMATCH",
                    "STAGE_PAR_MISMATCH", "REF_UNKNOWN_ID", "ID_DUPLICATE", "WORLD_MISSING_FIELD",
                    "WORLD_BAD_VALUE", "WORLD_ID_MISMATCH", "REF_UNKNOWN_SCRIPT_ID", "R1_X_FIELD_IGNORED",
                    "R1_LOCKEY_AREA", "R1_W1_MAX_COMMANDS", "R1_SIM_UNSUPPORTED", "R1_BOARD_CONTENT_SIZE",
                    "R1_W1_EVALUATE_EXPLICIT"]
    for c in total_checks + sorted(set(groups) - set(total_checks)):
        ctx.items(f"W1 schema/semantics: {c}", groups.get(c, []), code=f"SCH-W1-{c}", severity=sev.get(c, "MAJOR"))
    n_sol = sum(len(v) for v in all_results.values())
    # (Queen 11-29) 하드코딩 29 제거: 스테이지 JSON에 선언된 reference_solutions 수와 실제로 돌린 수를 대조
    n_decl = sum(len(st.get("reference_solutions", [])) for _, (_, st) in stages.items())
    ctx.check("W1: simulator re-ran every declared reference solution", n_sol == n_decl and n_sol > 0, code="SCH-W1-SOLCOUNT",
              severity="MINOR", evidence=f"ran {n_sol} / declared {n_decl}")
    # W1 §4.0: "코인 15개(모두 par 경로 위)" · "보석 총 7개"
    coins = sum(1 for _, (_, st) in stages.items() for e in st.get("entities", []) if e["type"] == "coin")
    gems = sum(1 for _, (_, st) in stages.items() for e in st.get("entities", []) if e["type"] == "gem")
    ctx.check("W1: 15 coins / 7 gems as §4.0 states", (coins, gems) == (15, 7), code="SCH-W1-COINS",
              severity="MINOR", evidence=f"coins={coins} gems={gems}")
    from schema_lib import Sim, better_program_exists
    off_path = []
    for local, (ln, st) in sorted(stages.items()):
        par_sol = next((s for s in st["reference_solutions"] if s["solution_id"] == "par"), None)
        if not par_sol:
            continue
        sim = Sim(st)
        # replay by hand to read final state
        r = run_solution(st, par_sol["program"])
        n_coin = sum(1 for e in st.get("entities", []) if e["type"] == "coin")
        # recount: run again with a Sim we can inspect
        from schema_lib import run_solution as _rs  # noqa
        import schema_lib as SL
        s2 = SL.Sim(st)
        orig = SL.Sim
        SL.Sim = lambda _st: s2
        try:
            SL.run_solution(st, par_sol["program"])
        finally:
            SL.Sim = orig
        got = s2.inv.get("coin", 0)
        if got != n_coin:
            off_path.append((where(DOC["W1"], ln), f"{local}: par path collects {got}/{n_coin} coins"))
    ctx.items("W1: every coin lies on the par path (§4.0 claim)", off_path, code="SCH-W1-COINPATH", severity="MINOR")
    # par optimality (lexicographic (blocks, commands)) — brute force where the space is small.
    # The *contract* loader ignores x_ keys (DM R-4), so x_input_limits are NOT honoured.
    opt_bad, unverified = [], []
    for local in ("s01", "s02", "s03", "s04", "s10"):
        ln, st = stages[local]
        lim = (st.get("palette") or {}).get("input_limits")      # only the real field counts
        found, n, complete = better_program_exists(st, st["par"], lim, True, cap=260_000)
        if found:
            opt_bad.append((where(DOC["W1"], ln),
                            f"{local}: par {st['par']} but {found} succeeds with fewer blocks/commands "
                            f"(x_input_limits={st.get('x_input_limits')} is ignored by the loader, R-4)"))
        elif not complete:
            unverified.append(local)
    ctx.items("W1: par is optimal under the contract loader (s01~s04, s10 searched)", opt_bad,
              code="SCH-W1-PAROPT", severity="MAJOR")
    # migration probe: x_input_limits copied verbatim into palette.input_limits must validate
    mig = []
    for local, (ln, st) in sorted(stages.items()):
        if "x_input_limits" in st:
            st2 = json.loads(json.dumps(st))
            st2["palette"]["input_limits"] = st2.pop("x_input_limits")
            iss = Issues()
            validate_stage(st2, iss, module="adventure_island", local=local, world=world)
            for c, p, m in iss:
                if "input_limits" in m:
                    mig.append((where(DOC["W1"], ln), f"{local}: {m}"))
    ctx.items("W1: x_input_limits would validate as palette.input_limits if promoted", mig,
              code="SCH-W1-INPUTLIM-MIG", severity="MINOR")

    # ---------------- sky_garden (valid example)
    sg = EX / "sky_garden"
    iss = Issues()
    mf = lexical((sg / "manifest.json").read_text(encoding="utf-8"), iss, "sky_garden/manifest.json")
    validate_manifest(mf, iss, dirname="sky_garden")
    wd = lexical((sg / "world.json").read_text(encoding="utf-8"), iss, "sky_garden/world.json")
    owner = validate_world(wd, iss, module="sky_garden", manifest=mf,
                           script_ids={s["script_id"] for s in mf.get("scripts", [])})
    refkeys = keys_referenced(mf) | keys_referenced(wd)
    for sid in mf["stage_list"]:
        local = sid.split(".")[1]
        st = lexical((sg / "stages" / f"{local}.json").read_text(encoding="utf-8"), iss, f"sky_garden/stages/{local}.json")
        validate_stage(st, iss, module="sky_garden", local=local, world=wd, content_rule=12)
        if owner.get(sid) != st.get("mission_id"):
            iss.add("REF_UNKNOWN_ID", f"stage {sid}", "mission_id mismatch")
        refkeys |= keys_referenced(st)
    keysets = {}
    for loc in mf["supported_locales"]:
        lc = lexical((sg / "locales" / f"{loc}.json").read_text(encoding="utf-8"), iss, f"sky_garden/locales/{loc}.json")
        keysets[loc] = validate_locale(lc, iss, module="sky_garden", locale=loc)
    if len({frozenset(v) for v in keysets.values()}) != 1:
        iss.add("LOC_KEY_SET_MISMATCH", "sky_garden/locales", str({k: len(v) for k, v in keysets.items()}))
    for loc, ks in keysets.items():
        for k in sorted(refkeys - ks):
            iss.add("LOC_MISSING_KEY", f"sky_garden/locales/{loc}.json", k)
    ctx.items("examples/sky_garden validates clean (DM field tables + simulator)",
              [(rel(sg), f"{c} {p}: {m}") for c, p, m in iss if c not in ("R1_LOCKEY_AREA",)],
              code="SCH-EX-SKY", severity="MAJOR")
    ctx.items("examples/sky_garden localisation keys follow DM §3.2 areas",
              [(rel(sg), f"{c} {p}: {m}") for c, p, m in iss if c == "R1_LOCKEY_AREA"],
              code="SCH-EX-SKY-KEYS", severity="MINOR")

    # ---------------- invalid examples: found == README expected
    readme = "\n".join(lines(DOC["EXR"]))
    exp = {}
    cur = None
    for l in lines(DOC["EXR"]):
        m = re.match(r"^### `invalid/([^/`]+)/", l)
        if m:
            cur = m.group(1)
            exp[cur] = set()
        elif cur and l.startswith("|") and not l.startswith("|---") and "기대 코드" not in l:
            cells = [c.strip() for c in l.strip("|").split("|")]
            if len(cells) >= 3:
                exp[cur] |= set(re.findall(r"`([A-Z][A-Z0-9_]+)`", cells[2]))
    found = {}
    # 01 manifest
    iss = Issues()
    mf1 = lexical((EX / "invalid/01_manifest_lexical/manifest.json").read_text(encoding="utf-8"), iss, "01/manifest.json")
    if mf1 is not None:
        validate_manifest(mf1, iss, dirname="sky_garden")
    found["01_manifest_lexical"] = iss
    # 02 stage
    iss = Issues()
    st2 = lexical((EX / "invalid/02_stage_rules/stages/s01.json").read_text(encoding="utf-8"), iss, "02/s01.json")
    validate_stage(st2, iss, module="sky_garden", local="s01", world=wd, content_rule=12)
    found["02_stage_rules"] = iss
    # 03 world + en locale (overlay on sky_garden)
    iss = Issues()
    w3 = lexical((EX / "invalid/03_locale_and_hooks/world.json").read_text(encoding="utf-8"), iss, "03/world.json")
    validate_world(w3, iss, module="sky_garden", manifest=mf, script_ids={s["script_id"] for s in mf.get("scripts", [])})
    l3 = lexical((EX / "invalid/03_locale_and_hooks/locales/en.json").read_text(encoding="utf-8"), iss, "03/en.json")
    ks_en = validate_locale(l3, iss, module="sky_garden", locale="en")
    if ks_en != keysets.get("ko"):
        iss.add("LOC_KEY_SET_MISMATCH", "03/en.json", f"diff {sorted(ks_en ^ keysets.get('ko', set()))}")
    for k in sorted((refkeys | keysets.get("ko", set())) - ks_en):
        if k.startswith("sky_garden."):
            iss.add("LOC_MISSING_KEY", "03/en.json", k)
    found["03_locale_and_hooks"] = iss
    for name, iss in found.items():
        got = {c for c, _, _ in iss if not c.startswith("R1_")}
        e = exp.get(name, set())
        # STAGE_SOLUTION_FAILED is FULL-only per README; we can run it, so it should appear too
        missing = e - got
        extra = got - e
        ctx.check(f"examples/invalid/{name}: README expected codes are all detected", not missing,
                  code=f"SCH-EX-INV-{name[:2]}-MISS", severity="MAJOR", where=rel(DOC["EXR"]),
                  evidence=f"expected {sorted(e)}\nnot detected {sorted(missing)}")
        ctx.check(f"examples/invalid/{name}: no undocumented extra errors", not extra,
                  code=f"SCH-EX-INV-{name[:2]}-EXTRA", severity="MINOR", where=rel(DOC["EXR"]),
                  evidence="\n".join(f"{c} {p}: {m}" for c, p, m in iss if c in extra))
