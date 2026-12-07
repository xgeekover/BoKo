"""Claim 1 — ID sets agree: blocks, mechanics, goal types, failure/warning codes,
event names, execution states, block categories, validation codes, module error codes.

Two kinds of checks:
  * definition sets equal (BRIEF vs DM vs CE vs catalog vs UX ...)
  * every *used* ID ⊆ the canonical definition set.
"""
from __future__ import annotations

import json
import re

from common import (DOC, Ctx, all_md, backticked, code_blocks, grep, is_meta, lines,
                    load_catalog, rel, section_span, section_text, split_row,
                    tables, where)

BLOCKISH = re.compile(r"^(move_|turn_|repeat_|sense_|function_|variable_|value_|op_|compare_|logic_|if_?|jump$|wait$|interact$)")



def _is_record(p):
    """Worker notes, Queen briefs, gate evidence and dated measurement reports: they quote engine
    method names and screenshot labels that look like block IDs (P2-H Q-5)."""
    n, sp = p.name, str(p)
    if "phase-reports" in sp and n.startswith("PHASE") and ("_NOTES" in n or n.endswith("_BRIEF.md")):
        return True
    return "/phase-reports/evidence/" in sp or ("/release/perf/" in sp and n.startswith("P") and n[1:2].isdigit() and "_" in n)

def is_invalid_example(p):
    return "/examples/invalid/" in str(p)


def known_old_wording(w, t):
    """KNOWN_ISSUES #1: proposal docs still carrying pre-v0.3 wording (e.g. 'FINISHED' state, 'proposal' notes)."""
    if any(d in w for d in ("CODING_ENGINE", "MODULE_SYSTEM", "UI_UX_SPEC", "GAME_DESIGN", "TEST_PLAN",
                             "PERFORMANCE_PLAN", "worlds/")):
        return "1"
    return ""

# --------------------------------------------------------------------------- helpers

def table_in(p, heading_rx, first_header_rx=None):
    """Tables under the section whose heading matches heading_rx."""
    s, e = section_span(p, heading_rx)
    out = []
    for t in tables(p):
        if s < t["line"] <= e:
            if first_header_rx is None or re.search(first_header_rx, t["header"][0]):
                out.append(t)
    return out


def col(t, name_rx):
    for i, h in enumerate(t["header"]):
        if re.search(name_rx, h):
            return i
    raise KeyError(name_rx)


def ticks_in_col(t, idx):
    vals = []
    for ln, cells in t["rows"]:
        if idx < len(cells):
            for v in backticked(cells[idx]):
                vals.append((ln, v))
    return vals


def diff_text(a_name, a, b_name, b):
    return (f"{a_name} - {b_name} = {sorted(a - b)}\n"
            f"{b_name} - {a_name} = {sorted(b - a)}")


def iter_json_docs():
    """(path, line, obj) for every parsable JSON code block in markdown + every real .json design file."""
    for p in all_md():
        for ln, lang, body in code_blocks(p, "json"):
            try:
                yield p, ln, json.loads(body)
            except Exception:
                continue
    for p in sorted((DOC["CAT"].parents[1] / "module-system/examples").rglob("*.json")):
        try:
            yield p, 1, json.loads(p.read_text(encoding="utf-8"))
        except Exception:
            continue


def walk(o, path=""):
    if isinstance(o, dict):
        for k, v in o.items():
            yield path, k, v
            yield from walk(v, f"{path}.{k}")
    elif isinstance(o, list):
        for i, v in enumerate(o):
            yield from walk(v, f"{path}[{i}]")


# --------------------------------------------------------------------------- canonical sets

def brief_blocks():
    t = table_in(DOC["BRIEF"], r"^## 4\.")[0]
    return {v for _, v in ticks_in_col(t, col(t, "block_id"))}


def brief_mechanics():
    s, e = section_span(DOC["BRIEF"], r"^## 5\.")
    tiles, ents = set(), set()
    for l in lines(DOC["BRIEF"])[s:e]:
        if "tile_type:" in l:
            tiles |= set(re.findall(r"`([a-z_]+)`", l))
        if "entity_type:" in l:
            ents |= set(re.findall(r"`([a-z_]+)`", l))
    return tiles, ents


def dm_mechanics():
    s, e = section_span(DOC["DM"], r"^### 6\.4")
    tiles, ents = set(), set()
    for t in tables(DOC["DM"]):
        if s < t["line"] <= e and t["header"][0] == "mechanic_id":
            vals = {v for _, v in ticks_in_col(t, 0)}
            if "passable" in t["header"]:
                tiles |= vals
            else:
                ents |= vals
    return tiles, ents


def dm_goal_types():
    t = table_in(DOC["DM"], r"^### 7\.5", r"type")[0]
    return {v for _, v in ticks_in_col(t, 0)}


def ce_goal_types():
    t = table_in(DOC["CE"], r"^### 8\.7", r"type")[0]
    return {v for _, v in ticks_in_col(t, 0)}


def dm_failure_codes():
    t = [t for t in table_in(DOC["DM"], r"^### 10\.6") if t["header"][:2] == ["`code`", "terminal"]][0]
    term, warn = set(), set()
    for ln, c in t["rows"]:
        codes = backticked(c[0])
        (term if "✔" in c[1] else warn).update(codes)
    return term, warn


def ce_failure_codes():
    term = set()
    for t in table_in(DOC["CE"], r"^### 10\.3", r"code"):
        for ln, c in t["rows"]:
            if c[0].startswith("`"):
                term.update(backticked(c[0]))
    warn = set()
    for t in table_in(DOC["CE"], r"^### 10\.4", r"code"):
        for ln, c in t["rows"]:
            warn.update(backticked(c[0]))
    return term, warn


def dm_event_types():
    t = [t for t in table_in(DOC["DM"], r"^### 10\.3") if t["header"][0] == "`type`"][0]
    return {v for _, v in ticks_in_col(t, 0)}


def ce_event_types():
    _, txt = section_text(DOC["CE"], r"^### 8\.8")
    return set(re.findall(r"`((?:actor|item|entity|npc|resource|goal|interacted|out)_[a-z_]+)", txt))


def ar_exec_states():
    for ln, m, l in grep(DOC["AR"], r"enum State \{([^}]*)\}"):
        if "IDLE" in m.group(1):
            return ln, {s.strip() for s in m.group(1).split(",")}
    raise KeyError("ExecutionController.State")


def ce_exec_states():
    t = table_in(DOC["CE"], r"^### 6\.1", r"상태")[0]
    return {v for _, v in ticks_in_col(t, 0)}


def dm_validation_codes():
    t = table_in(DOC["DM"], r"^### 5\.5", r"코드")[0]
    s = set()
    for _, c in t["rows"]:
        s.update(backticked(c[0]))
    _, txt = section_text(DOC["DM"], r"^### 5\.5")
    m = re.search(r"의미 규칙의 정본은 CODING_ENGINE §4\.3\*\*\(([^)]*)\)", txt)
    sem = set(re.findall(r"`([a-z_]+)`", m.group(1))) if m else set()
    return s, sem


def ce_validation_codes():
    a = {v for t in table_in(DOC["CE"], r"^### 4\.2", r"코드") for _, v in ticks_in_col(t, 0)}
    b = {v for t in table_in(DOC["CE"], r"^### 4\.3", r"코드") for _, v in ticks_in_col(t, 0)}
    return a, b


def ms_error_codes():
    s, e = section_span(DOC["MS"], r"^### 3\.4 ")
    codes = set()
    for t in tables(DOC["MS"]):
        if s < t["line"] <= e and t["header"][0] == "코드":
            for _, c in t["rows"]:
                for v in backticked(c[0]):
                    if v.startswith("F_"):
                        for f in ("MANIFEST", "WORLD", "STAGE", "LOC"):
                            codes.add(f + v[1:])
                    else:
                        codes.add(v)
    return codes


# --------------------------------------------------------------------------- checks

def run(ctx: Ctx):
    run_tables(ctx)
    cat = load_catalog()
    C = [b["block_id"] for b in cat["blocks"]]
    Cset = set(C)
    B = brief_blocks()

    # ---- 1a block definition sets
    ctx.check("blocks: BRIEF §4 == 30", len(B) == 30, code="ID-BLK-COUNT", severity="MAJOR",
              where=rel(DOC["BRIEF"]), message=f"BRIEF §4 block count = {len(B)} (expected 30)")
    ctx.check("blocks: catalog unique", len(C) == len(Cset), code="ID-BLK-CAT-DUP")
    ctx.check("blocks: BRIEF == catalog", B == Cset, code="ID-BLK-BRIEF-CAT",
              where=rel(DOC["CAT"]), evidence=diff_text("BRIEF", B, "catalog", Cset))

    t45 = table_in(DOC["DM"], r"^### 4\.5", r"block_type")[0]
    D45 = set()
    for _, c in t45["rows"]:
        D45 |= {x.strip() for x in c[-1].split(",")}
    ctx.check("blocks: DM §4.5 == BRIEF", D45 == B, code="ID-BLK-DM45",
              where=where(DOC["DM"], t45["line"]), evidence=diff_text("DM§4.5", D45, "BRIEF", B))
    t53 = [t for t in table_in(DOC["DM"], r"^### 5\.3") if t["header"][0] == "block_id"][0]
    D53 = {v for _, v in ticks_in_col(t53, 0)}
    ctx.check("blocks: DM §5.3 params == BRIEF", D53 == B, code="ID-BLK-DM53",
              where=where(DOC["DM"], t53["line"]), evidence=diff_text("DM§5.3", D53, "BRIEF", B))
    t13 = [t for t in table_in(DOC["CE"], r"^### 1\.3") if "block_id" in t["header"]][0]
    CE13 = [v for _, v in ticks_in_col(t13, col(t13, "block_id"))]
    ctx.check("blocks: CE §1.3 == catalog (order too)", CE13 == C, code="ID-BLK-CE13",
              where=where(DOC["CE"], t13["line"]), evidence=diff_text("CE§1.3", set(CE13), "catalog", Cset))

    # DM §4.5 block_type groups vs catalog block_type
    btype = {b["block_id"]: b["block_type"] for b in cat["blocks"]}
    bad = []
    for ln, c in t45["rows"]:
        bt = backticked(c[0])[0]
        for bid in [x.strip() for x in c[-1].split(",")]:
            if btype.get(bid) != bt:
                bad.append(f"L{ln} {bid}: DM={bt} catalog={btype.get(bid)}")
    ctx.check("blocks: DM §4.5 block_type == catalog", not bad, code="ID-BLK-TYPE",
              where=where(DOC["DM"], t45["line"]), evidence="\n".join(bad))

    # ---- 1b categories
    CATS_cat = []
    for b in cat["blocks"]:
        if b["category"] not in CATS_cat:
            CATS_cat.append(b["category"])
    t12 = [t for t in table_in(DOC["CE"], r"^### 1\.2") if "`category`" in t["header"]][0]
    ce_cat = {}
    for ln, c in t12["rows"]:
        k = backticked(c[1])[0]
        ce_cat[k] = [x.strip() for x in c[3].split(",")]
    bad = []
    for k, ids in ce_cat.items():
        for bid in ids:
            got = next((b["category"] for b in cat["blocks"] if b["block_id"] == bid), None)
            if got != k:
                bad.append(f"{bid}: CE§1.2={k} catalog={got}")
    allce = [x for v in ce_cat.values() for x in v]
    ctx.check("categories: CE §1.2 membership == catalog", not bad and sorted(allce) == sorted(C),
              code="ID-CAT-CE12", where=where(DOC["CE"], t12["line"]),
              evidence="\n".join(bad) + f"\nmissing={sorted(Cset-set(allce))} extra={sorted(set(allce)-Cset)}")
    ctx.check("categories: CE §1.2 order == catalog first-appearance order", list(ce_cat) == CATS_cat,
              code="ID-CAT-ORDER", where=where(DOC["CE"], t12["line"]),
              evidence=f"CE={list(ce_cat)}\ncatalog={CATS_cat}")
    m = re.search(r"`category` \| Enum\{([^}]*)\}", "\n".join(lines(DOC["DM"])))
    dm_cats = re.findall(r"`([a-z_]+)`", m.group(1)) if m else []
    ctx.check("categories: DM §4.3 enum == CE §1.2", dm_cats == list(ce_cat), code="ID-CAT-DM",
              where=rel(DOC["DM"]), evidence=f"DM={dm_cats}\nCE={list(ce_cat)}")
    tux = [t for t in table_in(DOC["UX"], r"^### 7\.2") if "`category`" in t["header"]][0]
    ux_cats = []
    for ln, c in tux["rows"]:
        k = backticked(c[1])[0]
        if k not in ux_cats:
            ux_cats.append(k)
    ctx.check("categories: UX §7.2 colour table == CE §1.2 (ids+order)", ux_cats == list(ce_cat),
              code="ID-CAT-UX", where=where(DOC["UX"], tux["line"]),
              evidence=f"UX={ux_cats}\nCE={list(ce_cat)}")
    # UX shape column vs catalog shapes per category
    shapes = {}
    for b in cat["blocks"]:
        shapes.setdefault(b["category"], set()).add(b["ui"]["shape"])
    bad = []
    for ln, c in tux["rows"]:
        k = backticked(c[1])[0]
        ux_sh = set(re.findall(r"\b(stack|c_block|e_block|reporter|hexagon|hat)\b", c[col(tux, "모양")]))
        if not ux_sh <= shapes.get(k, set()):
            bad.append(f"L{ln} {k}: UX shapes {sorted(ux_sh)} ⊄ catalog {sorted(shapes.get(k, set()))}")
    ctx.check("categories: UX §7.2 shapes ⊆ catalog shapes", not bad, code="ID-CAT-UX-SHAPE",
              severity="MINOR", where=where(DOC["UX"], tux["line"]), evidence="\n".join(bad))

    # ---- 1c block usage ⊆ BRIEF
    used = []   # (path, line, id, how)
    for p, ln, obj in iter_json_docs():
        if is_invalid_example(p) or (p == DOC["CE"] and "turn_around" in json.dumps(obj)):
            continue   # invalid/ = deliberately wrong (checked by check_schema); turn_around = CE §2.7 test fixture
        for path, k, v in walk(obj):
            if k == "block_id" and isinstance(v, str):
                used.append((p, ln, v, "json block_id"))
            if k in ("blocks", "highlight_blocks") and isinstance(v, list) and all(isinstance(x, str) for x in v) \
                    and (path.endswith("palette") or k == "highlight_blocks"):
                used += [(p, ln, x, f"json {k}") for x in v]
            if k == "block_limits" and isinstance(v, dict):
                used += [(p, ln, x, "json block_limits") for x in v]
            if k in ("input_limits", "x_input_limits") and isinstance(v, dict):
                used += [(p, ln, x.split(".")[0], f"json {k}") for x in v]
    rx_ctx = [
        (re.compile(r"palette_block:([a-z_]+)"), "palette_block:"),
        (re.compile(r"\bcore\.block\.([a-z_]+)\."), "core.block key"),
        (re.compile(r"\bcore\.ach_block_([a-z_]+)"), None),   # ignored: achievement ids
    ]
    for p in all_md():
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            for rx, how in rx_ctx:
                if how is None:
                    continue
                for m in rx.finditer(l):
                    if m.group(1) not in ("turn_around",):     # CE §2.7 test-fixture-only block (BP-CE-7)
                        used.append((p, i + 1, m.group(1), how))
            if re.search(r"허용 팔레트|블록 범위|\*\*새 블록\*\*|^\| 새 블록 \|", l):
                for v in backticked(l):
                    for tok in re.split(r"[\s,/]+", v):
                        if re.fullmatch(r"[a-z][a-z0-9_]*", tok) and BLOCKISH.match(tok):
                            used.append((p, i + 1, tok, "palette/new-block line"))
    bad = sorted({(rel(p), ln, v, how) for p, ln, v, how in used if v not in B})
    ctx.check(f"blocks: used IDs ⊆ BRIEF ({len(used)} uses)", not bad, code="ID-BLK-USAGE",
              where=f"{bad[0][0]}:{bad[0][1]}" if bad else "",
              evidence="\n".join(f"{a}:{b} {c} ({d})" for a, b, c, d in bad[:40]))
    # every backticked block-ish token anywhere (typo net)
    non_block = {"function_id", "variable_id", "function_ref", "variable_ref", "repeat_input", "repeat_zero_times",
                 "value_out_of_range", "sense_value", "function_limit", "variable_limit", "function_in_use",
                 "variable_in_use", "turn_around", "if_else_count"}
    bad = []
    for p in all_md():
        if _is_record(p):
            continue          # worker notes / evidence / dated measurement reports (P2-H Q-5)
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            for t in re.findall(r"`([a-z][a-z0-9_]*)`", l):
                if BLOCKISH.match(t) and t not in B and t not in non_block and len(t) > 3:
                    bad.append((f"{rel(p)}:{i+1}", t))
    ctx.items("blocks: backticked block-like tokens are real block IDs", bad, code="ID-BLK-TYPO", severity="MINOR")

    # ---- 2 mechanics
    bt, be = brief_mechanics()
    dt, de = dm_mechanics()
    ctx.check("mechanics: BRIEF §5 = 5 tiles + 13 entities = 18", len(bt) == 5 and len(be) == 13,
              code="ID-MECH-COUNT", evidence=f"tiles={len(bt)} entities={len(be)}")
    ctx.check("mechanics: BRIEF §5 tiles == DM §6.4", bt == dt, code="ID-MECH-TILE",
              evidence=diff_text("BRIEF", bt, "DM", dt))
    ctx.check("mechanics: BRIEF §5 entities == DM §6.4", be == de, code="ID-MECH-ENT",
              evidence=diff_text("BRIEF", be, "DM", de))
    M = bt | be
    used = []
    for p, ln, obj in iter_json_docs():
        if is_invalid_example(p):
            continue
        # entities placements
        if isinstance(obj, dict) and isinstance(obj.get("entities"), list):
            for e in obj["entities"]:
                if isinstance(e, dict) and isinstance(e.get("type"), str):
                    used.append((p, ln, e["type"], "stage entity"))
        if isinstance(obj, dict) and isinstance(obj.get("board"), dict):
            for ch, tid in (obj["board"].get("legend") or {}).items():
                used.append((p, ln, tid, "legend"))
        if isinstance(obj, dict) and isinstance(obj.get("goals"), dict):
            for g in obj["goals"].get("list", []):
                if isinstance(g, dict) and "entity_type" in g:
                    used.append((p, ln, g["entity_type"], "goal entity_type"))
    for p in all_md():
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            if l.startswith("| 메커닉(BRIEF §5) |"):
                for v in re.findall(r"`([a-z_]+)`", l):
                    used.append((p, i + 1, v, "mechanic list line"))
            for m in re.finditer(r"core\.mechanic\.([a-z_]+)\.", l):
                used.append((p, i + 1, m.group(1), "core.mechanic key"))
            for m in re.finditer(r"core\.visual\.tile_([a-z_]+)", l):
                if m.group(1) != "":
                    used.append((p, i + 1, m.group(1), "core.visual.tile_ key"))
    bad = sorted({(rel(p), ln, v, how) for p, ln, v, how in used if v not in M})
    ctx.check(f"mechanics: used IDs ⊆ BRIEF §5 ({len(used)} uses)", not bad, code="ID-MECH-USAGE",
              where=f"{bad[0][0]}:{bad[0][1]}" if bad else "",
              evidence="\n".join(f"{a}:{b} {c} ({d})" for a, b, c, d in bad[:40]))
    # MS §3.9 mechanic list (if any) must equal
    try:
        _, ms39 = section_text(DOC["MS"], r"^### 3\.9")
        ms_m = set(re.findall(r"`([a-z_]+)`", ms39)) & (M | {"lava", "ice", "portal", "lever", "teleport"})
        extra = ms_m - M
        ctx.check("mechanics: MS §3.9 names ⊆ BRIEF", not (extra - {"lava"}), code="ID-MECH-MS",
                  evidence=str(sorted(extra)))
    except KeyError:
        pass

    # ---- 3 goal types
    G = dm_goal_types()
    G2 = ce_goal_types()
    ctx.check("goals: DM §7.5 == CE §8.7", G == G2, code="ID-GOAL-CE", evidence=diff_text("DM", G, "CE", G2))
    used = []
    for p, ln, obj in iter_json_docs():
        if isinstance(obj, dict) and isinstance(obj.get("goals"), dict):
            for g in obj["goals"].get("list", []):
                if isinstance(g, dict):
                    used.append((p, ln, g.get("type"), "stage goal"))
    for p in all_md():
        for i, l in enumerate(lines(p)):
            for m in re.finditer(r"core\.goal\.([a-z_]+)\.summary|core\.fail\.goals_not_met\.([a-z_]+)", l):
                v = m.group(1) or m.group(2)
                if v not in ("hint",):
                    used.append((p, i + 1, v, "goal key"))
            # world sketch tables "목표" column: `activate_all device`, `reach` [3,1]
    s_tabs = []
    for w in ("W2", "W3", "W4"):
        for t in tables(DOC[w]):
            if "목표" in t["header"]:
                ci = t["header"].index("목표")
                for ln, c in t["rows"]:
                    for v in backticked(c[ci]):
                        used.append((DOC[w], ln, v.split()[0], "world goal column"))
    for w in ("W2", "W3", "W4"):
        for ln, m, l in grep(DOC[w], r"\*\*목표\*\*: (.*)$"):
            for v in backticked(m.group(1)):
                used.append((DOC[w], ln, v.split()[0], "world **목표** line"))
    bad = sorted({(rel(p), ln, str(v), how) for p, ln, v, how in used if v not in G})
    ctx.check(f"goals: used goal types ⊆ DM §7.5 ({len(used)} uses)", not bad, code="ID-GOAL-USAGE",
              where=f"{bad[0][0]}:{bad[0][1]}" if bad else "",
              evidence="\n".join(f"{a}:{b} {c} ({d})" for a, b, c, d in bad[:40]))

    # ---- 4 failure / warning codes
    dterm, dwarn = dm_failure_codes()
    cterm, cwarn = ce_failure_codes()
    ctx.check("failures: DM §10.6 terminal == CE §10.3", dterm == cterm, code="ID-FAIL-TERM",
              evidence=diff_text("DM", dterm, "CE", cterm))
    ctx.check("failures: DM §10.6 warnings == CE §10.4", dwarn == cwarn, code="ID-FAIL-WARN",
              evidence=diff_text("DM", dwarn, "CE", cwarn))
    ctx.check("failures: 12 terminal + 4 warnings", (len(dterm), len(dwarn)) == (12, 4), code="ID-FAIL-COUNT",
              evidence=f"{len(dterm)} + {len(dwarn)}")
    F = dterm | dwarn
    variant_ok = {"conveyor", "vanish", "input", "hint"} | G
    used = []
    for p, ln, obj in iter_json_docs():
        for path, k, v in walk(obj):
            if k == "failure_code" and isinstance(v, str):
                used.append((p, ln, v, "expect.failure_code"))
            if k == "for_failure_codes" and isinstance(v, list):
                used += [(p, ln, x, "for_failure_codes") for x in v]
            if k == "code" and isinstance(v, str) and re.fullmatch(r"[a-z_]+", v) and "message_key" in json.dumps(obj):
                used.append((p, ln, v, "FailureInfo.code"))
    for p in all_md():
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            for m in re.finditer(r"\bcore\.fail\.([a-z_]+)", l):
                v = m.group(1)
                # cheer = 머리말 예약 이름(CE §10.2 v0.4.3, Queen D-058 CR-E2) — 실패 코드 아님
                if v not in ("forever_limit", "cheer"):
                    used.append((p, i + 1, v, "core.fail key"))
            for m in re.finditer(r"\bcore\.warn\.([a-z_]+)", l):
                used.append((p, i + 1, m.group(1), "core.warn key"))
            for m in re.finditer(r"failure_code\s*[=:]\s*`?\"?([a-z_]+)", l):
                used.append((p, i + 1, m.group(1), "failure_code text"))
            for m in re.finditer(r"for_failure_codes\"?\s*[:=]\s*\[([^\]]*)\]", l):
                for v in re.findall(r"[a-z_]{4,}", m.group(1)):
                    used.append((p, i + 1, v, "for_failure_codes text"))
    bad = sorted({(rel(p), ln, v, how) for p, ln, v, how in used if v not in F})
    ctx.check(f"failures: used codes ⊆ DM §10.6 ({len(used)} uses)", not bad, code="ID-FAIL-USAGE",
              where=f"{bad[0][0]}:{bad[0][1]}" if bad else "",
              evidence="\n".join(f"{a}:{b} {c} ({d})" for a, b, c, d in bad[:40]))
    # warnings must use core.warn.* and terminal codes core.fail.*  (cross-misuse)
    cross = []
    for p in all_md():
        for i, l in enumerate(lines(p)):
            for m in re.finditer(r"\bcore\.fail\.([a-z_]+)", l):
                if m.group(1) in dwarn:
                    cross.append(f"{rel(p)}:{i+1} core.fail.{m.group(1)} (warning code under core.fail)")
            for m in re.finditer(r"\bcore\.warn\.([a-z_]+)", l):
                if m.group(1) in dterm:
                    cross.append(f"{rel(p)}:{i+1} core.warn.{m.group(1)} (terminal code under core.warn)")
    ctx.check("failures: core.fail.* only terminal / core.warn.* only warnings", not cross,
              code="ID-FAIL-KEYNS", evidence="\n".join(cross[:30]),
              where=cross[0].split(" ")[0] if cross else "")

    # ---- 5 events
    DE = dm_event_types()
    CEv = ce_event_types()
    ctx.check("events: DM §10.3 has 16", len(DE) == 16, code="ID-EVT-COUNT", evidence=str(len(DE)))
    ctx.check("events: CE §8.8 names ⊆ DM §10.3", CEv <= DE, code="ID-EVT-CE", evidence=diff_text("CE", CEv, "DM", DE))
    ev_rx = re.compile(r"`((?:actor|item|entity|npc|resource|goal|interacted)_[a-z_]+)")
    known_non_event = {"actor_id", "entity_id", "entity_type", "entity_state", "goal_index", "goal_type",
                       "goal_status", "goal_evaluate", "item_here", "npc_id", "entity_ids", "actor_start",
                       "goals_met", "goals_not_met", "entity_placement", "item_used_key", "goal_progress_all",
                       "resource_rules", "resource_at_least", "entity_count", "npc_dialogue", "actor_view",
                       "item_collected_total", "goal_chips", "item_id", "resource_changed_total",
                       "actor_setup", "entity_view", "entity_views", "entity_state_view"}
    used = []
    for p in all_md():
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            for m in ev_rx.finditer(l):
                v = m.group(1)
                if v in known_non_event or v.endswith("_id") or v.endswith("_key") or v.endswith("_type"):
                    continue
                if v.startswith("npc_") and v != "npc_spoke":
                    continue          # NPC local ids (npc_lumi …)
                if not (v.endswith("ed") or v.endswith("_nothing") or v in ("goal_progress", "npc_spoke")):
                    continue          # event names are past-tense; skip field names like resource_count
                used.append((p, i + 1, v, "event-like token"))
    bad = sorted({(rel(p), ln, v, how) for p, ln, v, how in used if v not in DE})
    ctx.check(f"events: used event names ⊆ DM §10.3 ({len(used)} uses)", not bad, code="ID-EVT-USAGE",
              severity="MAJOR", where=f"{bad[0][0]}:{bad[0][1]}" if bad else "",
              evidence="\n".join(f"{a}:{b} {c}" for a, b, c, d in bad[:40]))

    # ---- 6 execution states
    arl, ARS = ar_exec_states()
    CES = ce_exec_states()
    ctx.check("states: AR §5.11 enum == CE §6.1", ARS == CES, code="ID-STATE-CE",
              evidence=diff_text("AR", ARS, "CE", CES))
    state_rx = re.compile(r"\b(IDLE|RUNNING|STEPPING|PAUSED|WAITING_PRESENTATION|ENDING|SUCCEEDED|FAILED|STOPPED|CLOSED|FINISHED|EXPLORED|FAULTED|AWAITING_COMMAND|READY)\b")
    used = []
    for key in ("UX", "TP", "GD", "CE", "AR", "PRD", "PP"):
        p = DOC[key]
        for i, l in enumerate(lines(p)):
            if "ExecutionController" in l or "ExecutionController" in "".join(lines(p)[max(0, i-3):i]) or key in ("UX", "TP"):
                for m in state_rx.finditer(l):
                    used.append((p, i + 1, m.group(1), l))
    interp_states = {"READY", "RUNNING", "AWAITING_COMMAND", "FINISHED", "FAULTED"}
    bad = []
    for p, ln, v, l in used:
        if v in ARS or is_meta(p, ln):
            continue
        if v in interp_states and ("ProgramInterpreter" in l or "VM" in l or "인터프리터" in l or "interpreter" in l.lower()):
            continue
        if v == "EXPLORED" and re.search(r"즉시 실행|Q-08|CE §11|IX-R", l):
            continue          # CE §11.3 conditional state (D-018 proposal, user decision)
        bad.append((f"{rel(p)}:{ln}", f"{v} :: {l.strip()[:140]}"))
    bad = sorted(set(bad))
    ctx.items("states: ExecutionController state names used ⊆ AR §5.11", bad, code="ID-STATE-USAGE",
              known_fn=lambda w, t: "1" if "FINISHED" in t and ("UI_UX_SPEC" in w or "CODING_ENGINE" in w) else "")

    # ---- 7 validation codes
    ds, dsem = dm_validation_codes()
    cs, csem = ce_validation_codes()
    ctx.check("validation: DM §5.5 structural == CE §4.2", ds == cs, code="ID-VAL-STRUCT",
              evidence=diff_text("DM", ds, "CE", cs))
    ctx.check("validation: DM §5.5 semantic list == CE §4.3", dsem == csem, code="ID-VAL-SEM",
              evidence=diff_text("DM", dsem, "CE", csem))
    V = ds | cs | dsem | csem
    used = []
    for p in all_md():
        for i, l in enumerate(lines(p)):
            for m in re.finditer(r"\bcore\.validate\.([a-z_]+)", l):
                if m.group(1) != "cheer":   # 머리말 예약 이름(CE §10.2 v0.4.3, Queen D-058 CR-E2)
                    used.append((p, i + 1, m.group(1)))
    for p, ln, obj in iter_json_docs():
        for path, k, v in walk(obj):
            if k == "issue_code" and isinstance(v, str):
                used.append((p, ln, v))
    bad = sorted({(rel(p), ln, v) for p, ln, v in used if v not in V})
    ctx.check(f"validation: used core.validate.* ⊆ 34 codes ({len(used)} uses)", not bad, code="ID-VAL-USAGE",
              where=f"{bad[0][0]}:{bad[0][1]}" if bad else "",
              evidence="\n".join(f"{a}:{b} {c}" for a, b, c in bad[:30]))

    # ---- 8 module error codes (MS §3.4 is the canonical table)
    MSC = ms_error_codes()
    fam = ("MANIFEST_", "WORLD_", "STAGE_", "REF_", "ID_", "DEP_", "VERSION_", "SECURITY_", "LOC_", "SIZE_",
           "JSON_", "FILE_", "HOOK_", "CORE_")
    rx = re.compile(r"\b((?:%s)[A-Z0-9_]+)\b" % "|".join(fam))
    used = []
    targets = all_md() + [DOC["EXR"]]
    for p in targets:
        if "spike" in rel(p):
            continue
        if "phase-reports" in str(p) and p.name.startswith("PHASE") and ("_NOTES" in p.name or p.name.endswith("_BRIEF.md")):
            continue          # worker notes / Queen briefs mention rejected alternative codes and code constants (P1-H H-1)
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            for m in rx.finditer(l):
                v = m.group(1)
                if v.endswith("_") or v in ("CORE_VERSION", "CORE_INFO", "WORLD_MAP"):
                    continue          # WORLD_MAP = GameManager state, not a module code
                if re.match(r"\s*RESULT", l[m.end():]):
                    continue          # CI marker line "<NAME> RESULT: PASS"
                used.append((p, i + 1, v, l.strip()[:120]))
    bad = sorted({(rel(p), ln, v) for p, ln, v, _ in used if v not in MSC and not v.endswith("_*")})
    ctx.check(f"module codes: used ⊆ MS §3.4 ({len(used)} uses, {len(MSC)} defined)", not bad,
              code="ID-MSCODE-USAGE", where=f"{bad[0][0]}:{bad[0][1]}" if bad else "",
              evidence="\n".join(f"{a}:{b} {c}" for a, b, c in bad[:60]))


def run_tables(ctx: Ctx):
    """Failure-code tables in GD §8.2 / UX §6.8 / UX §6.9 use canonical codes; UX covers all of them."""
    dterm, dwarn = dm_failure_codes()
    F = dterm | dwarn
    for key, hdr, need in (("GD", r"^### 8\.2", None), ("UX", r"^### 6\.8", dterm), ("UX", r"^### 6\.9", dwarn)):
        used, bad = set(), []
        for t in table_in(DOC[key], hdr):
            if "code" not in t["header"][0] and "코드" not in t["header"][0]:
                continue
            for ln, c in t["rows"]:
                for v in re.findall(r"`([a-z_]+)`", c[0]):
                    if v in ("reach", "collect_all", "deliver", "activate_all", "repeat_forever") or v.startswith("core"):
                        continue
                    used.add(v)
                    if v not in F and not re.match(r"(wall|obstacle|npc|door_closed|height)$", v):
                        bad.append((where(DOC[key], ln), f"{v} not a DM §10.6 code"))
        ctx.items(f"failures: {key} {hdr[5:]} table codes ⊆ DM §10.6", bad, code=f"ID-FAIL-TBL-{key}", severity="MAJOR")
        if need:
            miss = sorted(need - used)
            ctx.check(f"failures: {key} {hdr[5:]} covers every DM code of its kind", not miss,
                      code=f"ID-FAIL-COVER-{key}", severity="MINOR", where=rel(DOC[key]), evidence=f"missing {miss}")
