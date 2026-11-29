"""Claim 4 — API & names agree: ports / classes / method signatures declared in ARCHITECTURE
(ProgramWorldPort, CommandPresenterPort, ExecutionController, ProgramInterpreter, CommandDispatcher,
StepResult, ModuleProbePort, Script Hooks + facades, HeadlessRunner) vs CODING_ENGINE / MODULE_SYSTEM /
TEST_PLAN / UI_UX_SPEC; layer placement (domain/application/infrastructure/presentation) per class.
"""
from __future__ import annotations

import re

from common import DOC, DOCS, Ctx, all_md, code_blocks, is_meta, lines, rel, tables, where

LAYER_PREFIX = {"domain": "core/domain/", "application": "core/application/",
                "infrastructure": "core/infrastructure/", "presentation": "presentation/", "tools": "tools/"}
PROPOSAL_DOCS = ("CODING_ENGINE", "MODULE_SYSTEM", "UI_UX_SPEC", "GAME_DESIGN", "TEST_PLAN", "PERFORMANCE_PLAN")


def known1(w, t):
    """KNOWN_ISSUES #1: proposal docs lagging DATA_MODEL/ARCHITECTURE v0.3."""
    return "1" if any(d in w for d in PROPOSAL_DOCS) else ""


def norm_args(s):
    s = re.sub(r"\s+", " ", s.strip())
    s = re.sub(r"\s*([,:=()\[\]])\s*", r"\1", s)
    return s


def parse_gd(p):
    """class -> dict(path, line, funcs{name: (args, ret, line)}, signals{name: (args, line)}, vars{name: (type, line)})"""
    out = {}
    for start, lang, body in code_blocks(p, "gdscript"):
        cur, path = None, None
        bl = body.split("\n")
        for j, raw in enumerate(bl):
            ln = start + j
            l = raw.rstrip()
            m = re.match(r"^#\s*((?:core|presentation|tools|tests)/[a-z0-9_/]+\.gd)", l)
            if m:
                path = m.group(1)
                continue
            m = re.match(r"^class_name\s+(\w+)(?:\s*#\s*((?:core|presentation)/\S+\.gd))?", l)
            if m:
                cur = m.group(1)
                out.setdefault(cur, dict(path=m.group(2) or path, line=ln, funcs={}, signals={}, vars={}))
                path = None
                continue
            if cur is None:
                continue
            m = re.match(r"^\s*(?:@abstract\s+)?(?:static\s+)?func\s+(\w+)\((.*?)\)\s*(?:->\s*([\w\[\], ]+))?\s*:?", l)
            if m and not raw.startswith("\t\t"):
                args = m.group(2)
                # multi-line args
                k = j
                while args.count("(") > args.count(")") or (l.rstrip().endswith(",") and ")" not in l):
                    k += 1
                    if k >= len(bl):
                        break
                    args += " " + bl[k].strip()
                out[cur]["funcs"][m.group(1)] = (norm_args(args), (m.group(3) or "").strip(), ln)
                continue
            if re.match(r"^func\s+\w+\(", l) is None:
                m2 = re.match(r"^\s*(?:@abstract\s+)?func\s+(\w+)\(([^)]*)$", l)
                if m2:
                    args = m2.group(2)
                    k = j + 1
                    while k < len(bl) and ")" not in bl[k]:
                        args += " " + bl[k].strip()
                        k += 1
                    if k < len(bl):
                        mm = re.match(r"^\s*(.*?)\)\s*(?:->\s*([\w\[\], ]+))?", bl[k])
                        args += " " + (mm.group(1) if mm else "")
                        out[cur]["funcs"][m2.group(1)] = (norm_args(args), ((mm and mm.group(2)) or "").strip(), ln)
                    continue
            m = re.match(r"^signal\s+(\w+)\((.*?)\)", l)
            if m:
                out[cur]["signals"][m.group(1)] = (norm_args(m.group(2)), ln)
                continue
            m = re.match(r"^var\s+(\w+)\s*:\s*([\w\[\]]+)", l)
            if m:
                out[cur]["vars"][m.group(1)] = (m.group(2), ln)
    return out


def ar_components():
    """AR §3 tables: component name -> (layer, path, line)."""
    comps = {}
    for t in tables(DOC["AR"]):
        if t["header"][:4] != ["원문 컴포넌트", "REQ", "계층", "파일"] and not (len(t["header"]) > 3 and t["header"][2] == "계층" and t["header"][3] == "파일"):
            continue
        for ln, c in t["rows"]:
            if len(c) < 4:
                continue
            layer = re.sub(r"[*`]", "", c[2]).strip().split()[0] if c[2].strip() else ""
            paths = re.findall(r"`((?:core|presentation|tools)/[^`]+?\.gd)`", c[3])
            for name in re.split(r"\s*[·,/]\s*", re.sub(r"[*`]", "", c[0])):
                name = name.strip()
                if re.fullmatch(r"[A-Z]\w+", name):
                    comps[name] = (layer, paths, ln)
    return comps


def run(ctx: Ctx):
    AR = parse_gd(DOC["AR"])
    CE = parse_gd(DOC["CE"])
    MS = parse_gd(DOC["MS"])
    TP = parse_gd(DOC["TP"])
    UX = parse_gd(DOC["UX"])
    core_classes = ["ProgramWorldPort", "CommandPresenterPort", "ExecutionController", "ProgramInterpreter",
                    "CommandDispatcher", "StepResult", "RunOptions", "ModuleProbePort", "HookScriptProbe",
                    "ModuleScriptHook", "HubPresentationHook", "CutsceneHook", "NpcDialogueHook", "HubFacade",
                    "CutsceneFacade", "DialogueFacade", "ModuleScriptLoader", "HookHost", "CutsceneContext",
                    "HubProgressView"]
    for c in core_classes:
        ctx.check(f"api: AR declares {c}", c in AR, code="API-AR-DECL", severity="MAJOR", evidence=sorted(AR)[:80])

    # ---- AR vs other docs that redeclare the same class
    diffs = []
    for name, other in (("CE", CE), ("MS", MS), ("TP", TP), ("UX", UX)):
        for cls, d in other.items():
            if cls not in AR:
                continue
            a = AR[cls]
            w = f"{rel(DOC[name])}:{d['line']}"
            if d["path"] and a["path"] and d["path"] != a["path"]:
                diffs.append((w, f"{cls}: path {d['path']} vs AR {a['path']}"))
            for fn, (args, ret, ln) in d["funcs"].items():
                if fn not in a["funcs"]:
                    diffs.append((f"{rel(DOC[name])}:{ln}", f"{cls}.{fn}({args}) not in AR"))
                elif (args, ret) != a["funcs"][fn][:2]:
                    diffs.append((f"{rel(DOC[name])}:{ln}", f"{cls}.{fn}: ({args})->{ret} vs AR ({a['funcs'][fn][0]})->{a['funcs'][fn][1]}"))
            for fn in a["funcs"]:
                if fn not in d["funcs"] and d["funcs"]:
                    diffs.append((w, f"{cls}.{fn} declared in AR, missing in {name}"))
            for sg, (args, ln) in d["signals"].items():
                if sg not in a["signals"]:
                    diffs.append((f"{rel(DOC[name])}:{ln}", f"{cls} signal {sg}({args}) not in AR"))
                elif args != a["signals"][sg][0]:
                    diffs.append((f"{rel(DOC[name])}:{ln}", f"{cls} signal {sg}({args}) vs AR ({a['signals'][sg][0]})"))
            for sg in a["signals"]:
                if sg not in d["signals"] and d["signals"]:
                    diffs.append((w, f"{cls} signal {sg} in AR, missing in {name}"))
            for v, (ty, ln) in d["vars"].items():
                if a["vars"] and v not in a["vars"]:
                    diffs.append((f"{rel(DOC[name])}:{ln}", f"{cls}.{v}: {ty} not in AR"))
                elif v in a["vars"] and ty != a["vars"][v][0]:
                    diffs.append((f"{rel(DOC[name])}:{ln}", f"{cls}.{v}: {ty} vs AR {a['vars'][v][0]}"))
    ctx.items("api: classes redeclared in CE/MS/TP/UX match AR signatures", diffs, code="API-SIG", severity="MAJOR",
              known_fn=known1)

    # ---- usages "Class.method(" anywhere must exist in some declaration
    decl = {}
    for src in (AR, CE, MS, TP, UX):
        for cls, d in src.items():
            decl.setdefault(cls, set()).update(d["funcs"]) or None
            decl[cls].update(d["signals"])
            decl[cls].update(d["vars"])
    bad = []
    for p in all_md():
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            for m in re.finditer(r"\b([A-Z][A-Za-z]+)\.([a-z_][a-z0-9_]*)\(", l):
                cls, fn = m.groups()
                if cls in decl and decl[cls] and fn not in decl[cls]:
                    bad.append((f"{rel(p)}:{i+1}", f"{cls}.{fn}() not declared (have {sorted(decl[cls])[:12]}…)"))
    ctx.items("api: Class.method() references resolve to declared members", sorted(set(bad)), code="API-USE",
              severity="MAJOR", known_fn=known1)

    # ---- ModuleScriptLoader.instantiate: AR signature vs AR sequence diagram vs MS
    sig = AR.get("ModuleScriptLoader", {}).get("funcs", {}).get("instantiate")
    calls = []
    for p in (DOC["AR"], DOC["MS"]):
        for i, l in enumerate(lines(p)):
            for m in re.finditer(r"instantiate\(([^)]*)\)", l):
                if "func instantiate" in l:
                    continue
                n = len([x for x in m.group(1).split(",") if x.strip()])
                if n == 0:
                    continue          # prose mention "instantiate()"
                if sig and n != len(sig[0].split(",")):
                    calls.append((f"{rel(p)}:{i+1}", f"instantiate({m.group(1)}) has {n} args; AR signature ({sig[0]})"))
    ctx.items("api: ModuleScriptLoader.instantiate calls match its signature", calls, code="API-LOADER", severity="MINOR",
              known_fn=lambda w, t: "1" if "MODULE_SYSTEM" in w else "")

    # ---- hook kinds: DM §9.5 enum == AR get_hook_kind values == MS
    kinds_ar = set(re.findall(r'return &"(\w+)"', "\n".join(lines(DOC["AR"]))))
    m = re.search(r"`hook` \| Enum\{([^}]*)\}", "\n".join(lines(DOC["DM"])))
    kinds_dm = set(re.findall(r"`(\w+)`", m.group(1))) if m else set()
    ctx.check("api: hook kinds DM §9.5 == AR get_hook_kind()", kinds_ar == kinds_dm == {"hub_presentation", "cutscene", "npc_dialogue"},
              code="API-HOOKKIND", evidence=f"AR={kinds_ar} DM={kinds_dm}")
    # CutsceneContext.trigger values vs DM fields that start cutscenes
    trig = set(re.findall(r'&"(world_intro|mission_intro|mission_outro|world_complete|\w+)"',
                          next((l for l in lines(DOC["AR"]) if "var trigger" in l), "")))
    ctx.check("api: CutsceneContext.trigger covers the 4 DM cutscene fields (hub.intro_cutscene, missions[].intro/outro, completion.cutscene)",
              trig == {"world_intro", "mission_intro", "mission_outro", "world_complete"}, code="API-TRIGGER",
              severity="MINOR", evidence=str(trig))

    # ---- facade / hook methods named in MS & TP & examples exist in AR
    fac = {c: set(AR[c]["funcs"]) for c in ("HubFacade", "CutsceneFacade", "DialogueFacade", "HubPresentationHook",
                                            "CutsceneHook", "NpcDialogueHook") if c in AR}
    allm = set().union(*fac.values()) if fac else set()
    bad = []
    for key in ("MS", "TP", "GD", "W1", "W2", "W3", "W4"):
        p = DOC[key]
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            for m in re.finditer(r"`(?:hub|cutscene|dialogue|facade)\.(\w+)\(", l):
                if m.group(1) not in allm:
                    bad.append((f"{rel(p)}:{i+1}", f"facade method {m.group(1)}() not in AR §5.12.2"))
            for m in re.finditer(r"`(on_[a-z_]+|play|set_emote|show_bubble|show_line|spawn_effect|play_sfx|schedule|move_camera_to|move_actor_to|play_actor_state|focus_camera|fade|finish|play_scene_animation|set_marker_visible|get_marker_position|has_marker)\(", l):
                if m.group(1) not in allm and not m.group(1).startswith("on_") is False:
                    bad.append((f"{rel(p)}:{i+1}", f"hook/facade method {m.group(1)}() not in AR §5.12"))
            for m in re.finditer(r"`(on_[a-z_]+)`", l):
                if m.group(1) not in allm and m.group(1) not in ("on_program_end", "on_goals_met", "on_enter", "on_param"):
                    bad.append((f"{rel(p)}:{i+1}", f"hook callback {m.group(1)} not in AR §5.12.1"))
    ctx.items("api: hook/facade methods used in MS/TP/GD/worlds exist in AR §5.12", sorted(set(bad)), code="API-HOOKUSE",
              severity="MAJOR", known_fn=known1)

    # ---- layer placement
    comps = ar_components()
    bad = []
    for name, (layer, paths, ln) in comps.items():
        pref = LAYER_PREFIX.get(layer)
        for pth in paths:
            if pref and not pth.startswith(pref):
                bad.append((where(DOC["AR"], ln), f"{name}: layer '{layer}' but path {pth}"))
    ctx.items("layers: AR §3 layer column agrees with file path", bad, code="API-LAYER-AR", severity="MAJOR")
    # class "(layer" annotations in other docs
    ar_layer = {n: v[0] for n, v in comps.items() if v[0] in LAYER_PREFIX}
    for cls, d in AR.items():
        if d["path"]:
            for k, pref in LAYER_PREFIX.items():
                if d["path"].startswith(pref):
                    ar_layer.setdefault(cls, k)
    bad = []
    rx = re.compile(r"`?\b([A-Z][A-Za-z]{3,})`?\s*\(\s*\**\s*(domain|application|infrastructure|presentation)\b")
    for p in all_md():
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            for m in rx.finditer(l):
                cls, lay = m.groups()
                if cls in ar_layer and ar_layer[cls] != lay:
                    if "ADR-0004" in rel(p) and cls == "HeadlessRunner" and any("개정" in x and "HeadlessRunner" in x and "application" in x for x in lines(p)):
                        continue      # decision text superseded by the ADR's own amendment line (§결과 개정)
                    bad.append((f"{rel(p)}:{i+1}", f"{cls} said to be {lay}, AR places it in {ar_layer[cls]}"))
    # file paths mentioned anywhere for AR classes
    for p in all_md():
        for i, l in enumerate(lines(p)):
            for m in re.finditer(r"((?:core/(?:domain|application|infrastructure)|presentation)/[a-z0-9_/]+?/)([a-z0-9_]+)\.gd", l):
                base = m.group(2)
                cls = "".join(x.capitalize() for x in base.split("_"))
                if cls in ar_layer:
                    lay = next(k for k, pref in LAYER_PREFIX.items() if (m.group(1)).startswith(pref))
                    if lay != ar_layer[cls]:
                        bad.append((f"{rel(p)}:{i+1}", f"{base}.gd under {lay} but AR layer of {cls} is {ar_layer[cls]}"))
    ctx.items("layers: other documents place AR classes in the same layer", sorted(set(bad)), code="API-LAYER-USE",
              severity="MAJOR", known_fn=lambda w, t: "1" if any(d in w for d in PROPOSAL_DOCS) else "")

    # ---- HeadlessRunner: AR = application + run(stage, program, limits) -> RunReport
    ok_ar = any("`core/application/coding/headless_runner.gd`" in l and "run(stage: StageDefinition, program: ProgramModel, limits: ExecutionLimits) -> RunReport" in l
                for l in lines(DOC["AR"]))
    ctx.check("api: AR §3.2 HeadlessRunner = application + run(stage, program, limits) -> RunReport", ok_ar,
              code="API-HEADLESS", where=rel(DOC["AR"]))
    bad = []
    for p in all_md():
        for i, l in enumerate(lines(p)):
            if "HeadlessRunner" in l and "FakeClock" in l and "VirtualClock" not in l:
                bad.append((f"{rel(p)}:{i+1}", "HeadlessRunner paired with FakeClock (AR §4.5: VirtualClock = product code; FakeClock = tests/support)"))
            if re.search(r"tests/support/", l) and "InstantPresenter" in l and "대역" in l:
                bad.append((f"{rel(p)}:{i+1}", "InstantPresenter listed as a tests/support/ double (AR §3.2: product code core/application/coding/instant_presenter.gd)"))
    ctx.items("api: HeadlessRunner wiring (InstantPresenter + VirtualClock product code) quoted consistently", bad,
              code="API-HEADLESS-WIRING", severity="MAJOR", known_fn=known1)
