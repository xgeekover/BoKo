"""Claim 7 — other script-checkable contract mismatches:
  a. stale D-031 rules (endless-loop key without tick, sense_blocked at the *current* tick, "no time mechanic")
  b. CharacterRig STATES (AR §9) vs GD §3.3 vs CE §8.10
  c. presets.json lists (DM §7.12) vs UX §5.12 tutorial targets / UX §4.7 + GD §4.2.2 cameras / WF-04 emotes / WF-03 anchors
  d. Settings keys quoted anywhere ⊆ DM §12.4
  e. dotted DATA_MODEL field paths quoted in docs (hints[].x, palette.x …) ⊆ DM field names
  f. blocks.catalog.json obeys DM §4.3–§4.5 rules; DM §4.2 example == catalog values; BRIEF §4 levels
  g. SimulationEvent payload fields written as event{field,…} ⊆ DM §10.3 fields; sense reasons agree
"""
from __future__ import annotations

import json
import re

from common import (DOC, DOCS, Ctx, all_md, backticked, code_blocks, grep, is_meta, lines, load_catalog, rel,
                    section_span, section_text, tables, where)

PROPOSAL = ("CODING_ENGINE", "MODULE_SYSTEM", "UI_UX_SPEC", "GAME_DESIGN", "TEST_PLAN", "PERFORMANCE_PLAN", "worlds/")


def run(ctx: Ctx):
    # ---------------------------------------------------------------- a. stale D-031 rules
    rules = [
        ("loop key drops tick", r"`?tick`?\s*(뺀|제외|를 빼|을 빼)|tick` 뺀|tick 제외",
         lambda w: "2" if "CODING_ENGINE" in w else ""),
        ("sense_blocked judged at the current tick", r"(감지|sense_blocked)[^.\n]{0,40}현재 틱|현재 틱[^.\n]{0,20}(감지|기준)",
         lambda w: "3" if "UI_UX_SPEC" in w else ("2" if "CODING_ENGINE" in w else "")),
        ("'v1 has no time mechanic'", r"(v1|V1)[^.\n]{0,20}(시간에 따라 바뀌는|시간 메커닉이 없)|시간 메커닉이 없",
         lambda w: "2" if "CODING_ENGINE" in w else ""),
    ]
    for name, rx, kn in rules:
        bad = []
        for p in all_md():
            if "/_shared/" in rel(p):
                continue
            # 작업자 메모(PHASE<n>_NOTES*.md)의 변이 표는 옛 규칙을 일부러 적는다(일부러 고장 낸 코드의 설명) — Queen D-058
            if "/phase-reports/" in str(p) and p.name.startswith("PHASE") and "_NOTES" in p.name:
                continue
            for i, l in enumerate(lines(p)):
                if is_meta(p, i + 1):
                    continue
                if re.search(rx, l) and not re.search(r"tick mod|tick \+ ?1|다음 틱|개정|→ \*?\*?18|D-031로 해소|대안", l):
                    bad.append((f"{rel(p)}:{i+1}", l.strip()[:170]))
        sev = "CRITICAL" if name == "loop key drops tick" else "MAJOR"
        if name == "loop key drops tick" and any("ADR-0013" in w for w, _ in bad):
            bad.append(("(demo)", " | ".join(demo_loop_key())))
        ctx.items(f"D-031: no document keeps the old rule — {name}", bad, code=f"MISC-D031-{name.split()[0].upper()}",
                  severity=sev, known_fn=lambda w, t, kn=kn: kn(w))

    # ---------------------------------------------------------------- b. CharacterRig STATES
    ar_states = None
    for ln, m, l in grep(DOC["AR"], r"const STATES: Array\[StringName\] = \[(.*)\]"):
        ar_states = re.findall(r'&"(\w+)"', m.group(1))
    _, t33 = section_text(DOC["GD"], r"^### 3\.3")
    gd_states = re.findall(r"^\| `(\w+)` \|", t33, re.M)
    _, t810 = section_text(DOC["CE"], r"^### 8\.10")
    ce_states = set(re.findall(r"\| [^|]+ \| (?:[^|`]*)`(\w+)`", t810))
    ctx.check("rig: AR §9 STATES == GD §3.3 (8 states)", ar_states == gd_states and len(gd_states) == 8,
              code="MISC-RIG-GD", evidence=f"AR={ar_states}\nGD={gd_states}")
    ctx.check("rig: CE §8.10 states ⊆ AR STATES", ce_states <= set(ar_states or []), code="MISC-RIG-CE",
              evidence=f"CE={sorted(ce_states)}")
    t103 = [t for t in tables(DOC["DM"]) if t["header"][:2] == ["`type`", "필드"]]
    dm_anim = set()
    for t in t103:
        for ln, c in t["rows"]:
            dm_anim |= set(re.findall(r"\b(idle|walk|run|turn|jump|interact|success|fail)\b", c[2]))
    ctx.check("rig: DM §10.3 animation column ⊆ AR STATES", dm_anim <= set(ar_states or []), code="MISC-RIG-DM",
              evidence=str(sorted(dm_anim)))

    # ---------------------------------------------------------------- c. presets
    dmtxt = "\n".join(lines(DOC["DM"]))
    pj = re.search(r'\{ "format": "boko\.presets".*?\] \}', dmtxt, re.S)
    presets = json.loads(pj.group(0)) if pj else {}
    _, t512 = section_text(DOC["UX"], r"^### 5\.12")
    ux_t = []
    for row in re.findall(r"^\| ([^|]+) \|", t512, re.M):
        for v in re.findall(r"`([a-z_]+(?::<[a-z_]+>)*)`", row):
            ux_t.append(re.sub(r"<[a-z_]+>", "*", v))
    ctx.check("presets: UX §5.12 tutorial targets == DM presets.tutorial_targets",
              sorted(set(ux_t)) == sorted(presets.get("tutorial_targets", [])), code="MISC-PRESET-TUT",
              evidence=f"UX-DM={sorted(set(ux_t)-set(presets.get('tutorial_targets', [])))}\nDM-UX={sorted(set(presets.get('tutorial_targets', []))-set(ux_t))}")
    _, t47 = section_text(DOC["UX"], r"^### 4\.7")
    ux_cam = re.findall(r"^\| `(\w+)`", t47, re.M)
    _, t422 = section_text(DOC["GD"], r"^#### 4\.2\.2")
    gd_cam = re.findall(r"^\| `(\w+)`", t422, re.M)
    ctx.check("presets: board_camera DM == UX §4.7 == GD §4.2.2 (as sets)",
              set(presets.get("board_camera", [])) == set(ux_cam) == set(gd_cam),
              code="MISC-PRESET-CAM", evidence=f"DM={presets.get('board_camera')}\nUX={ux_cam}\nGD={gd_cam}")
    wf4 = "\n".join(lines(DOCS / "game-design/wireframes/WF-04_explore_hud_dialogue.md"))
    m = re.search(r"\*\*대화 표정\(`emote`\) 목록\*\*[^:]*: (.*?)\. ", wf4)
    emotes = re.findall(r"`(\w+)`", m.group(1)) if m else []
    ctx.check("presets: emote DM == WF-04", emotes == presets.get("emote"), code="MISC-PRESET-EMOTE",
              evidence=f"WF-04={emotes}\nDM={presets.get('emote')}")
    wf3 = "\n".join(lines(DOCS / "game-design/wireframes/WF-03_world_map.md"))
    ok = "`island_1` ~ `island_8`" in wf3 and presets.get("map_anchor") == [f"island_{i}" for i in range(1, 9)]
    ctx.check("presets: map_anchor DM == WF-03 island_1~8", ok, code="MISC-PRESET-MAP")

    # ---------------------------------------------------------------- d. settings keys
    sj = re.search(r'\{\n  "format": "boko\.settings".*?\n\}', dmtxt, re.S)
    settings = json.loads(sj.group(0)) if sj else {}
    skeys = {f"{a}.{b}" for a, v in settings.items() if isinstance(v, dict) for b in v}
    bad = []
    rx = re.compile(r"`((?:display|audio|accessibility|gameplay|parental)\.[a-z_]+)`")
    for p in all_md():
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            for m in rx.finditer(l):
                if m.group(1) not in skeys:
                    bad.append((f"{rel(p)}:{i+1}", f"{m.group(1)} not a DM §12.4 Settings field"))
    ctx.items(f"settings: quoted keys ⊆ DM §12.4 ({len(skeys)} fields)", sorted(set(bad)), code="MISC-SETTINGS",
              severity="MAJOR", known_fn=lambda w, t: "1" if any(d in w for d in PROPOSAL) else "")

    # ---------------------------------------------------------------- e. dotted DM field paths
    fields = set()
    for t in tables(DOC["DM"]):
        for ln, c in t["rows"]:
            for v in backticked(c[0]):
                for part in re.split(r"[./\s]+", v):
                    if re.fullmatch(r"[a-z][a-z0-9_]*", part):
                        fields.add(part)
    for blk in code_blocks(DOC["DM"], "json"):
        fields |= set(re.findall(r'"([a-z_][a-z0-9_]*)"\s*:', blk[2]))
    fields |= set(re.findall(r"`([a-z][a-z0-9_]+)`\(", dmtxt)) | set(re.findall(r"\*\*([A-Za-z]+)\*\*: `?([a-z_]+)`", dmtxt)[0] if False else [])
    for m in re.finditer(r"`([a-z_]+)`\((?:string|int|bool|Array|object|Enum|Cell|NsId|LocKey|AssetRef)", dmtxt):
        fields.add(m.group(1))
    for m in re.finditer(r"([a-z_]+)`?\s*\((?:string|int|bool|Array|object|Enum)", dmtxt):
        fields.add(m.group(1))
    fields |= {"fuel", "cells", "ui", "cost_per_move", "cost_per_jump", "max"}
    roots = r"hints\[\]|palette|par|stars|goals|board|actor|presentation|execution_limits|resource_rules|hub|map|theme|npcs\[\]|missions\[\]|reference_solutions\[\]|expect|tutorial\[\]|highlight|entities\[\]|learning"
    rxf = re.compile(rf"(?<![.\w])(?:{roots})\.([a-z_][a-z0-9_]+)(?![\w(.])")
    bad = []
    for p in all_md():
        if "/_shared/" in rel(p):
            continue
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            if re.search(r"새 스키마|DATA_MODEL 후속", l):
                continue          # explicitly a future-schema idea, not a claim about the current schema
            for m in rxf.finditer(l):
                leaf = m.group(1)
                if leaf and leaf not in fields and not re.match(r"(json|gd|md|tscn|png)$", leaf):
                    bad.append((f"{rel(p)}:{i+1}", f"…{m.group(0)} — '{leaf}' is not a DATA_MODEL field"))
    ctx.items("fields: dotted DATA_MODEL paths quoted in docs use real field names", sorted(set(bad)),
              code="MISC-FIELDS", severity="MAJOR",
              known_fn=lambda w, t: "4" if "collectibles" in t else ("1" if any(d in w for d in PROPOSAL) else ""))

    # ---------------------------------------------------------------- f. catalog vs DM §4 rules
    cat = load_catalog()
    B = {b["block_id"]: b for b in cat["blocks"]}
    out_rule = {"command": "none", "control": "none", "function_define": "none", "function_call": "none",
                "variable": "none", "sensor": "boolean", "compare": "boolean", "logic": "boolean",
                "value": "number", "operator": "number"}
    exec_ok = {"command": {"move", "turn", "jump", "interact", "wait"},
               "control": {"repeat_times", "repeat_until", "repeat_forever", "if", "if_else"},
               "sensor": {"blocked", "item", "goal"}, "function": {"define", "call"}, "variable": {"set", "change"},
               "expression": {"literal", "variable", "add", "subtract", "multiply", "less", "equal", "greater", "and",
                              "or", "not"}}
    slot_names = {"body", "then", "else", "condition", "value", "left", "right", "operand"}
    bad = []
    for b in cat["blocks"]:
        bid = b["block_id"]
        if b["output"] != out_rule[b["block_type"]]:
            bad.append(f"{bid}: output {b['output']} ≠ DM §4.3 rule {out_rule[b['block_type']]}")
        ctxs = b["placement"]["contexts"]
        if (b["output"] == "none") != all(c in ("statement", "top_level") for c in ctxs):
            bad.append(f"{bid}: placement {ctxs} vs output {b['output']}")
        if ("top_level" in ctxs) != (b["block_type"] == "function_define"):
            bad.append(f"{bid}: top_level only for function_define")
        ex = b["execution"]
        key = {"command": "command", "sensor": "sensor"}.get(ex["kind"], "op")
        if ex["kind"] not in exec_ok or ex.get(key) not in exec_ok[ex["kind"]]:
            bad.append(f"{bid}: execution {ex} — DM §4.4 requires kind '{ex['kind']}' + {key} ∈ {sorted(exec_ok.get(ex['kind'], []))}")
        for s in b["slots"]:
            if s["name"] not in slot_names:
                bad.append(f"{bid}: slot {s['name']}")
            if s["kind"] == "expression" and "expects" not in s:
                bad.append(f"{bid}: expression slot {s['name']} lacks expects")
        for ip in b["inputs"]:
            if ip.get("accepts_expression") and "expression_type" not in ip:
                bad.append(f"{bid}: input {ip['name']} accepts_expression without expression_type")
            if ip["type"] in ("int", "bool", "enum") and "default" not in ip:
                bad.append(f"{bid}: input {ip['name']} ({ip['type']}) lacks default")
            if ip["type"] == "text" and not (1 <= ip.get("max_length", 0) <= 32):
                bad.append(f"{bid}: text input max_length")
        if b["name_key"] != f"core.block.{bid}.name" or b["description_key"] != f"core.block.{bid}.desc":
            bad.append(f"{bid}: name/desc key form")
        if b.get("counts_as_block", True) != (bid != "value_number"):
            bad.append(f"{bid}: counts_as_block {b.get('counts_as_block')} (DM §5.6: only value_number = false)")
    ctx.items("catalog: blocks.catalog.json obeys DM §4.3–§4.5", [(rel(DOC["CAT"]), x) for x in bad], code="MISC-CAT-RULES",
              severity="CRITICAL")
    # BRIEF levels
    t = [t for t in tables(DOC["BRIEF"]) if "block_id" in t["header"]][0]
    bad = []
    for ln, c in t["rows"]:
        lv = int(c[0].strip("L"))
        for bid in backticked(c[1]):
            if B.get(bid, {}).get("level") != lv:
                bad.append((where(DOC["BRIEF"], ln), f"{bid}: BRIEF L{lv} vs catalog level {B.get(bid, {}).get('level')}"))
    ctx.items("catalog: levels == BRIEF §4", bad, code="MISC-CAT-LEVEL", severity="MAJOR")
    learn = {"sequencing", "loops", "conditionals", "functions", "variables", "problem_solving"}
    bad = [(rel(DOC["CAT"]), f"{b['block_id']}: concept {c}") for b in cat["blocks"] for c in b.get("concepts", []) if c not in learn]
    ctx.items("catalog: concepts ⊆ DM §8.5 learning categories", bad, code="MISC-CAT-CONCEPT", severity="MAJOR")
    # DM §4.2 example blocks vs catalog
    ex = None
    for ln, lang, body in code_blocks(DOC["DM"], "json"):
        if '"format": "boko.blocks"' in body:
            ex = (ln, json.loads(body))
    diffs = []
    if ex:
        for eb in ex[1]["blocks"]:
            cb = B[eb["block_id"]]
            for k, v in eb.items():
                if k in ("inputs",):
                    for ei, ci in zip(v, cb["inputs"]):
                        for kk, vv in ei.items():
                            if ci.get(kk) != vv:
                                diffs.append((where(DOC["DM"], ex[0]), f"{eb['block_id']}.inputs.{ei['name']}.{kk}: DM example {vv!r} vs catalog {ci.get(kk)!r}"))
                elif k == "slots":
                    for es, cs in zip(v, cb["slots"]):
                        for kk, vv in es.items():
                            if cs.get(kk) != vv:
                                diffs.append((where(DOC["DM"], ex[0]), f"{eb['block_id']}.slots.{es['name']}.{kk}: DM example {vv!r} vs catalog {cs.get(kk)!r}"))
                elif cb.get(k) != v:
                    diffs.append((where(DOC["DM"], ex[0]), f"{eb['block_id']}.{k}: DM example {v!r} vs catalog {cb.get(k)!r}"))
    ctx.items("catalog: DM §4.2 example blocks carry the catalog's values", diffs, code="MISC-CAT-DMEX", severity="MINOR")

    # ---------------------------------------------------------------- g. event payload fields & reasons
    evf = {}
    for t in tables(DOC["DM"]):
        if t["header"][:2] == ["`type`", "필드"]:
            for ln, c in t["rows"]:
                et = backticked(c[0])[0]
                evf[et] = set(re.findall(r"`?([a-z_]+)`?\s*:", c[1])) | set(re.findall(r"`([a-z_]+)`", c[1]))
    common_f = {"seq", "type", "command_seq", "node_id", "actor_id"}
    bad = []
    for p in all_md():
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            for m in re.finditer(r"`?(\b[a-z]+_[a-z_]+)\{([^}]*)\}", l):
                et, body = m.groups()
                if et not in evf:
                    continue
                keys = []
                for part in body.split(","):
                    part = part.strip().strip("…").strip()
                    k = part.split(":")[0].strip() if ":" in part else part
                    if re.fullmatch(r"[a-z_]+", k):
                        keys.append(k)
                for f in keys:
                    if f not in evf[et] | common_f and f not in ("tick", "vanish", "conveyor", "interact", "link",
                                                                   "enter", "move", "jump", "convey", "height",
                                                                   "fall", "water", "solid", "gone", "timed_platform", "fuel"):
                        bad.append((f"{rel(p)}:{i+1}", f"{et}{{…{f}…}}: '{f}' not a DM §10.3 field of {et}"))
    ctx.items("events: payload fields written as event{…} ⊆ DM §10.3", sorted(set(bad)), code="MISC-EVT-FIELDS",
              severity="MAJOR", known_fn=lambda w, t: "1" if any(d in w for d in PROPOSAL) else "")
    # interacted_nothing reasons: DM enum vs CE §8.5 table
    m = re.search(r"`interacted_nothing` \| .*?`reason`: Enum\{([^}]*)\}", dmtxt)
    dm_r = set(re.findall(r"`(\w+)`", m.group(1))) if m else set()
    _, t85 = section_text(DOC["CE"], r"^### 8\.5")
    ce_r = set(re.findall(r"reason:(\w+)", t85)) | set(re.findall(r"reason: ?(\w+)", t85))
    ctx.check("events: interacted_nothing reasons DM §10.3 == CE §8.5", dm_r == ce_r, code="MISC-REASON-IN",
              severity="MAJOR", evidence=f"DM={sorted(dm_r)}\nCE={sorted(ce_r)}")


def demo_loop_key():
    """Evidence for MISC-D031-LOOP: W1 s10 cloud (period 4, solid 2, phase 1), Boko on [1,1] facing the cloud,
    program `repeat_until(not sense_blocked) { wait }`. Compare the loop-head key of ADR-0013 (tick removed)
    with DM §6.3 TP-7 (tick mod L). Returns text lines."""
    per, on, ph = 4, 2, 1
    solid = lambda t: ((t + ph) % per) < on
    out, seen_adr, seen_dm, t = [], {}, {}, 0
    for head in range(1, 10):
        state = "solid" if solid(t) else "gone"          # BoardSnapshot.state of the cycle entity at tick t
        k_adr, k_dm = ("[1,1]E", state), ("[1,1]E", state, t % per)
        blocked = not solid(t + 1)                         # TP-5: sense_blocked looks at tick+1
        adr_hit = k_adr in seen_adr
        out.append(f"head {head}: tick={t} cloud={state} sense_blocked={blocked} "
                   f"ADR-0013 key repeats={adr_hit} TP-7 key repeats={k_dm in seen_dm}")
        if adr_hit:
            out.append("→ ADR-0013 key: endless_loop fired although the loop exits at this very head (false positive)")
            break
        seen_adr[k_adr] = head
        seen_dm[k_dm] = head
        if not blocked:
            out.append("→ condition met: loop exits normally")
            break
        t += 1                                             # body: wait = 1 tick
    return out
