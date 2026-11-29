"""Claim 3 — numbers agree: stage counts (44 = 12/10/10/12), execution-limit defaults, star rule,
reward/XP values, UI scale formula & range, puzzle-screen pixel layout, performance thresholds,
mechanic count 18, block count 30.
"""
from __future__ import annotations

import json
import re

from common import DOC, DOCS, Ctx, all_md, grep, is_meta, lines, rel, section_span, section_text, tables, where


def stars(par_b, par_c, blocks, cmds, slack=2, cslack=None, success=True):
    if not success:
        return 0
    s = 1
    if blocks <= par_b + slack and (par_c is None or cslack is None or cmds <= par_c + cslack):
        s = 2
    if blocks <= par_b and (par_c is None or cmds <= par_c):
        s = 3
    return s


def layout(W, H):
    base = min(W / 1920, H / 1080)
    ui = min(max(1 / base, 1.0), 1.5)
    lw, lh = W / (base * ui), H / (base * ui)
    lw, lh = round(lw), round(lh)
    reg = lw >= 1760 and lh >= 900
    if reg:
        m, T, B = 16, 88, 112
        P = min(max(round(0.30 * lw), 576), 720)
        L = min(max(round(0.1417 * lw), 272), 320)
    else:
        m, T, B = 12, 72, 88
        P = min(max(round(0.33 * lw), 424), 576)
        L = min(max(round(0.156 * lw), 200), 272)
    V = lw - 4 * m - P - L
    h = lh - T - B - 2 * m
    return dict(ui=ui, lw=lw, lh=lh, mode="R" if reg else "C", V=V, h=h, P=P, L=L, m=m, T=T, B=B)


def run(ctx: Ctx):
    # ------------------------------------------------------------- stage counts
    want = {"W1": 12, "W2": 10, "W3": 10, "W4": 12}
    got = {}
    for w in want:
        n_sections = len([1 for ln, m, l in grep(DOC[w], r"^### 4\.\d+ `[a-z_]+\.s(\d\d)`")])
        decl = None
        for ln, m, l in grep(DOC[w], r"^\| 스테이지 \| (\d+)개"):
            decl = int(m.group(1))
        got[w] = (n_sections, decl)
        ctx.check(f"stage count {w}: sections == declared == D-038", n_sections == decl == want[w],
                  code=f"NUM-STAGES-{w}", where=rel(DOC[w]),
                  evidence=f"### 4.x stage sections={n_sections}, '| 스테이지 | N개'={decl}, D-038={want[w]}")
    # GD §6 table
    s, t = section_text(DOC["GD"], r"^## 6\. ")
    gd = [int(x) for x in re.findall(r"\| (\d+) \(", t)]
    ctx.check("stage count GD §6 table == 12/10/10/12", gd == [12, 10, 10, 12], code="NUM-STAGES-GD",
              where=where(DOC["GD"], s), evidence=str(gd))
    prd = "\n".join(lines(DOC["PRD"]))
    ctx.check("stage count PRD REQ-WORLD-904 == 12·10·10·12 = 44",
              "W1 12 · W2 10 · W3 10 · W4 12(= 44)" in prd, code="NUM-STAGES-PRD", where=rel(DOC["PRD"]))
    # W1 composition (tutorial 2 + normal 9 + challenge 1) vs stage JSON kinds
    from check_schema import w1_json
    _, st = w1_json()
    kinds = [st[k][1].get("kind", "normal") for k in sorted(st)]
    comp = (kinds.count("tutorial"), kinds.count("normal"), kinds.count("challenge"))
    ctx.check("W1 kinds = tutorial 2 + normal 9 + challenge 1", comp == (2, 9, 1), code="NUM-W1-KINDS",
              evidence=str(comp))
    # W2–W4 summary table rows vs ### sections and par/max_blocks sanity
    for w in ("W2", "W3", "W4"):
        rows = []
        for tb in tables(DOC[w]):
            if tb["header"][:1] == ["stage_id"]:
                rows = tb["rows"]
        ids = [re.findall(r"`(s\d\d)`", c[0])[0] for _, c in rows if re.findall(r"`(s\d\d)`", c[0])]
        ctx.check(f"{w}: summary table rows == stage count", len(ids) == want[w] and ids == [f"s{i:02d}" for i in range(1, want[w] + 1)],
                  code=f"NUM-{w}-TABLE", where=rel(DOC[w]), evidence=str(ids))
        bad = []
        for ln, c in rows:
            try:
                hdr = next(tb["header"] for tb in tables(DOC[w]) if tb["header"][:1] == ["stage_id"])
                pi = next(i for i, h in enumerate(hdr) if "par" in h)
                mi = next(i for i, h in enumerate(hdr) if "max_blocks" in h)
                pb = int(re.match(r"\s*(\d+)", c[pi]).group(1))
                mb = c[mi].strip()
                if mb not in ("—", "-", "") and int(re.match(r"\d+", mb).group(0)) < pb:
                    bad.append(f"{rel(DOC[w])}:{ln} max_blocks {mb} < par.blocks {pb}")
            except (StopIteration, AttributeError, ValueError):
                continue
        ctx.items(f"{w}: max_blocks ≥ par.blocks (DM §7.6)", [(b.split(' ')[0], b) for b in bad],
                  code=f"NUM-{w}-MAXBLOCKS")

    # ------------------------------------------------------------- execution limits
    lim_keys = ("max_steps", "max_commands", "max_call_depth", "max_run_ms", "frame_step_budget")

    def lim_table(p, hdr):
        out = {}
        s, e = section_span(p, hdr)
        for tb in tables(p):
            if s < tb["line"] <= e:
                for ln, c in tb["rows"]:
                    k = re.findall(r"`([a-z_]+)`", c[0])
                    if k and k[0] in lim_keys:
                        nums = re.findall(r"\*\*(\d+)\*\*|\b(\d{2,6})\b", " ".join(c[1:3]))
                        vals = [int(a or b) for a, b in nums]
                        out[k[0]] = vals[0] if vals else None
        return out
    dm = lim_table(DOC["DM"], r"^### 7\.11")
    ce = lim_table(DOC["CE"], r"^### 7\.1 ")
    ref = {"max_steps": 10000, "max_commands": 300, "max_call_depth": 16, "max_run_ms": 240000, "frame_step_budget": 200}
    ctx.check("limits: DM §7.11 == CE §7.1 == 10000/300/16/240000/200", dm == ce == ref, code="NUM-LIM-DMCE",
              evidence=f"DM={dm}\nCE={ce}")
    adr = "\n".join(lines(next((DOCS / "adr").glob("ADR-0013-*.md"))))
    m = re.search(r"`max_steps` (\d+)\(상한 (\d+)\) · `max_commands` (\d+)\((\d+)\) · `max_call_depth` (\d+)\((\d+)\) · "
                  r"`max_run_ms` (\d+)\((\d+)\) · `frame_step_budget` (\d+)\((\d+)\)", adr)
    vals = tuple(int(x) for x in m.groups()) if m else None
    ctx.check("limits: ADR-0013 defaults/caps == DM §7.11", vals == (10000, 20000, 300, 1000, 16, 32, 240000, 600000, 200, 2000),
              code="NUM-LIM-ADR", evidence=str(vals))
    # every textual "<limit> = N" / "`<limit>` N" mention elsewhere
    bad = []
    for p in all_md():
        if p in (DOC["DM"], DOC["CE"]) or "worlds/" in rel(p):
            continue
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            for k in lim_keys:
                for mm in re.finditer(rf"`?{k}`?\s*(?:=|:|는|기본|Core 기본)?\s*\**\s*(\d[\d,]*)", l):
                    v = int(mm.group(1).replace(",", ""))
                    if v != ref[k] and not re.search(r"상한|범위|~|덮어|stage|스테이지|max\(|×|clamp|_low|DATA_MODEL 제안값|MT-\d+", l[max(0, mm.start()-60):mm.end()+30]) \
                            and not l.startswith("| MT-"):
                        bad.append((f"{rel(p)}:{i+1}", f"{k}={v} (Core default {ref[k]}) :: {l.strip()[:120]}"))
    ctx.items("limits: other documents quote the same Core defaults", bad, code="NUM-LIM-QUOTES", severity="MAJOR")

    # ------------------------------------------------------------- star rule & TEST_PLAN vectors
    rule_rx = [
        (DOC["BRIEF"], r"★★ 블록 ≤ par\+2 / ★★★ 블록 ≤ par 이고 명령 ≤ par\.commands"),
        (DOC["GD"], r"★★ 블록 ≤ par\+2 / ★★★ 블록 ≤ par \*\*그리고\*\* 명령 수 ≤ par\.commands"),
        (DOC["PRD"], r"★★ = 사용 블록 수 ≤ par \+ 2, ★★★ = 사용 블록 수 ≤ par 이고 실행 명령 수 ≤ `par\.commands`"),
        (next((DOCS / "adr").glob("ADR-0018-*.md")), r"★★ = 성공 ∧ `blocks_used ≤ par\.blocks \+ 2`.*★★★ = 성공 ∧ `blocks_used ≤ par\.blocks` ∧ `commands_executed ≤ par\.commands`"),
        (DOC["DM"], r"`two_star_block_slack`\(int, 기본 2\), `two_star_command_slack`\(int\\\|null, 기본 null\)"),
    ]
    for p, rx in rule_rx:
        ok = any(re.search(rx, l) for l in lines(p))
        ctx.check(f"stars: rule text in {rel(p)}", ok, code="NUM-STAR-TEXT", where=rel(p), evidence=rx)
    s, e = section_span(DOC["TP"], r"^### 3\.2 ")
    bad = []
    for tb in tables(DOC["TP"]):
        if not (s < tb["line"] <= e) or "ID" not in tb["header"][0]:
            continue
        for ln, c in tb["rows"]:
            tid = c[0]
            if not tid.startswith("ST-T0") or tid in ("ST-T01", "ST-T02", "ST-T08", "ST-T09", "ST-T10"):
                continue
            inp, exp = c[2], c[3]
            pb, pc = 4, 9
            if "par.commands null" in inp:
                pc = None
            cs = None
            mm = re.search(r"slack (\d+)", inp)
            if mm:
                cs = int(mm.group(1))
            cases = [x.strip() for x in inp.split(" / ")]
            exps = [int(x) for x in re.findall(r"\d+", exp)]
            last_c = None
            for j, cse in enumerate(cases):
                b = re.search(r"blocks (\d+)", cse)
                cm = re.search(r"commands (\d+)", cse)
                bb = int(b.group(1)) if b else (int(cse) if cse.isdigit() else None)
                cc = int(cm.group(1)) if cm else last_c
                last_c = cc
                if bb is None or j >= len(exps):
                    continue
                got_s = stars(pb, pc, bb, cc if cc is not None else 0, 2, cs)
                if got_s != exps[j]:
                    bad.append((f"{rel(DOC['TP'])}:{ln}", f"{tid} case '{cse}' expects {exps[j]} but DM §7.7 gives {got_s}"))
    ctx.items("stars: TEST_PLAN ST vectors agree with DM §7.7 formula", bad, code="NUM-STAR-TP", severity="MAJOR")
    # XP table GD §7.3 vs formula 8L(L-1)
    _, t73 = section_text(DOC["GD"], r"^### 7\.3")
    row = re.search(r"\| 누적 XP \|([^\n]*)", t73)
    xs = [int(x) for x in re.findall(r"\d+", row.group(1))] if row else []
    ctx.check("XP: GD §7.3 table == 8·L·(L−1), L=1..20", xs == [8 * L * (L - 1) for L in range(1, 21)],
              code="NUM-XP", evidence=str(xs))
    dmxp = re.search(r'"level": 2, "xp_required": (\d+)', "\n".join(lines(DOC["DM"])))
    ctx.check("XP: DM §11 xp_levels example level 2 == GD value 16", dmxp and int(dmxp.group(1)) == 16,
              code="NUM-XP-DM", severity="MINOR", where=rel(DOC["DM"]),
              evidence=f"DM example xp_required(2)={dmxp and dmxp.group(1)} vs GD §7.3 = 16")
    # rewards: GD §7.4 vs TEST_PLAN §3.2 summary sentence vs W1 data
    _, t74 = section_text(DOC["GD"], r"^### 7\.4")
    def g(name):
        m = re.search(rf"\| `{name}`[^|]*\| (\*?\*?\d+\*?\*?) \| (\d+) \|", t74)
        return (int(m.group(1).strip("*")), int(m.group(2))) if m else None
    gd_vals = {"first_clear": g("first_clear"), "replay": g("replay"), "mission_complete": g("mission_complete"),
               "world_complete": g("world_complete")}
    tp_txt = "\n".join(lines(DOC["TP"]))
    tp_ok = all(x in tp_txt for x in ("일반 first_clear 10코인/20XP", "per_new_star 5/5", "도전 30/50·10/10",
                                      "replay 0/2", "미션 20/30", "월드 100/150"))
    ctx.check("rewards: GD §7.4 == TEST_PLAN §3.2 quoted values", gd_vals == {"first_clear": (10, 20), "replay": (0, 2),
              "mission_complete": (20, 30), "world_complete": (100, 150)} and tp_ok, code="NUM-REWARD",
              evidence=f"GD={gd_vals} TP sentence ok={tp_ok}")
    from check_schema import w1_json as _w1
    (wl, world), _ = _w1()
    ctx.check("rewards: W1 world.json world_complete == GD 100/150",
              world["rewards"]["world_complete"]["coins"] == 100 and world["rewards"]["world_complete"]["xp"] == 150,
              code="NUM-REWARD-W1", evidence=str(world["rewards"]))
    dmw = re.search(r'"world_complete": \{ "coins": (\d+), "xp": (\d+)', "\n".join(lines(DOC["DM"])))
    ctx.check("rewards: DM §8.1 example world_complete == GD 100/150 (example drift)",
              dmw and (int(dmw.group(1)), int(dmw.group(2))) == (100, 150), code="NUM-REWARD-DMEX", severity="MINOR",
              where=rel(DOC["DM"]), evidence=str(dmw and dmw.groups()))

    # ------------------------------------------------------------- UI scale
    formula = "clamp(1 / min(창W/1920, 창H/1080), 1.0, 1.5)"
    places = {"DM": DOC["DM"], "ADR-0020": next((DOCS / "adr").glob("ADR-0020-*.md"))}
    for k, p in places.items():
        ctx.check(f"ui scale: auto formula text in {k}", formula in "\n".join(lines(p)), code="NUM-UISCALE-FORMULA",
                  where=rel(p), evidence=formula)
    ctx.check("ui scale: D-036 formula + lower bound 1.0", "clamp(1/기준배율, 1.0, 1.5)" in "\n".join(lines(DOC["BRIEF"]))
              and "UI 배율 하한 1.0" in "\n".join(lines(DOC["BRIEF"])), code="NUM-UISCALE-BRIEF")
    bad = []
    for p in all_md():
        if "/_shared/" in rel(p):
            continue                      # logs / BRIEF history describe the old value on purpose
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            if re.search(r"v0\.2 이전 0\.75|render_scale", l):
                continue
            if re.search(r"UI 배율|ui_scale|UI 크기", l) and re.search(r"0\.85|0\.75|\[작게\]|수동 4단계", l):
                bad.append((f"{rel(p)}:{i+1}", l.strip()[:160]))
    ctx.items("ui scale: no manual option below 1.0 (D-036, DM §12.4 1.0~1.5)", sorted(set(bad)), code="NUM-UISCALE-MIN",
              severity="MAJOR",
              known_fn=lambda w, t: "1" if "UI_UX_SPEC.md" in w else "")

    # ------------------------------------------------------------- puzzle screen layout
    # §4.5 table re-computation
    s, e = section_span(DOC["UX"], r"^### 4\.5 ")
    bad = []
    for tb in tables(DOC["UX"]):
        if not (s < tb["line"] <= e) or tb["header"][0] != "창":
            continue
        for ln, c in tb["rows"]:
            W, H = map(int, re.findall(r"\d+", c[0]))
            L = layout(W, H)
            ui = float(c[2])
            lw, lh = map(int, re.findall(r"\d+", c[3]))
            bw, bh = map(int, re.findall(r"\d+", c[5].replace("**", ""))[:2])
            pw, lpw = int(re.findall(r"\d+", c[6])[0]), int(re.findall(r"\d+", c[7])[0])
            mine = (round(L["ui"], 3), L["lw"], L["lh"], L["mode"], L["V"], L["h"], L["P"], L["L"])
            theirs = (round(ui, 3), lw, lh, c[4].strip(), bw, bh, pw, lpw)
            if mine != theirs:
                bad.append((f"{rel(DOC['UX'])}:{ln}", f"{W}x{H}: UX {theirs} vs formula {mine}"))
    ctx.items("layout: UX §4.5 table == §4.2 formulas", bad, code="NUM-LAYOUT-45", severity="MAJOR")
    L1, L2 = layout(1920, 1080), layout(1280, 720)
    exp = {
        "R-board": f"(16,104) {L1['V']}×{L1['h']}", "R-prog": f"(1040,104) {L1['P']}×{L1['h']}",
        "R-pal": f"(1632,104) {L1['L']}×{L1['h']}",
        "C-board": f"(12,84) {L2['V']}×{L2['h']}", "C-prog": f"(632,84) {L2['P']}×{L2['h']}",
        "C-pal": f"(1068,84) {L2['L']}×{L2['h']}",
    }
    adr20 = "\n".join(lines(places["ADR-0020"]))
    ux = "\n".join(lines(DOC["UX"]))
    miss = [f"ADR-0020 lacks {k} {v}" for k, v in exp.items() if
            v.replace(" ", " ") not in adr20 and f"`{v.split(' ')[0]} {v.split(' ')[1]}`" not in adr20]
    miss += [f"UX §4.4 lacks {k} {v}" for k, v in exp.items() if k.startswith("C") and f"`{v}`" not in ux]
    wf6 = "\n".join(lines(DOCS / "game-design/wireframes/WF-06_coding_editor.md"))
    for needle in (f"(16,104) {L1['V']}×{L1['h']}", f"(12,84) {L2['V']}×{L2['h']}", f"(632,84) {L2['P']}",
                   f"(1068,84) {L2['L']}", "968..1080", "632..720"):
        if needle not in wf6:
            miss.append(f"WF-06 lacks {needle}")
    ctx.check("layout: §4.3/§4.4 rectangles == formulas == ADR-0020 §2 == WF-06", not miss, code="NUM-LAYOUT-RECT",
              evidence="\n".join(miss))
    # TopBar / ControlBar horizontal packing (x_i + w_i + gap == x_{i+1}, last ends at W - m)
    def packing(txt, W, m, gap, label):
        items = [(int(a), int(b)) for a, b in re.findall(r"\((\d+)(?:,\d+)?\) (\d+)", txt)]
        errs = []
        for (x1, w1), (x2, _) in zip(items, items[1:]):
            if x1 + w1 + gap != x2:
                errs.append(f"{label}: {x1}+{w1}+{gap} ≠ {x2}")
        if items and items[-1][0] + items[-1][1] != W - m:
            errs.append(f"{label}: last ends at {items[-1][0] + items[-1][1]} ≠ {W - m}")
        return errs
    errs = []
    for ln, mm, l in grep(DOC["UX"], r"^TopBar 내부\(y 12, 높이 64\): (.*)$"):
        errs += packing(re.sub(r"\(\d+,\d+\) 64×64", lambda q: q.group(0).replace("×64", ""), mm.group(1)).replace("×72", "").replace("×64", ""), 1920, 16, 16, f"UX:{ln} Regular TopBar")
    for ln, mm, l in grep(DOC["UX"], r"^ControlBar 내부\(y 980, 높이 88\): (.*)$"):
        errs += packing(mm.group(1), 1920, 16, 16, f"UX:{ln} Regular ControlBar")
    for ln, mm, l in grep(DOC["UX"], r"^- ControlBar\(y 644, 높이 64\): (.*)$"):
        errs += packing(mm.group(1), 1280, 12, 12, f"UX:{ln} Compact ControlBar")
    ctx.items("layout: TopBar/ControlBar items pack with the stated gap (UX-R06)", [(e.split(" ")[0], e) for e in errs],
              code="NUM-LAYOUT-PACK", severity="MINOR")
    # Compact TopBar first gap (≡ → title) — reported separately (gap 8 vs g 12)
    for ln, mm, l in grep(DOC["UX"], r"^- TopBar\(y 4, 높이 64\): ≡ `\((\d+),4\) (\d+)` · 제목 블록 `\((\d+),4\)"):
        x, w, nx = map(int, mm.groups())
        ctx.check("layout: Compact TopBar ≡→title gap == g(12)", x + w + 12 == nx, code="NUM-LAYOUT-CTOP",
                  severity="MINOR", where=where(DOC["UX"], ln), evidence=f"{x}+{w}+12={x+w+12} but title at {nx}")

    # ------------------------------------------------------------- performance thresholds
    pp = "\n".join(lines(DOC["PP"]))
    a22 = "\n".join(lines(next((DOCS / "adr").glob("ADR-0022-*.md"))))
    pairs = ["fps_avg ≥ 58.8", "low1_fps ≥ 48", "fps_avg ≥ 30", "low1_fps ≥ 24"]
    ctx.check("perf: PP §1.1 thresholds == ADR-0022 §2", all(x.replace(" ", "") in pp.replace(" ", "").replace("`", "")
              and x.replace(" ", "") in a22.replace(" ", "").replace("`", "") for x in pairs), code="NUM-PERF-FPS",
              evidence=str(pairs))
    ctx.check("perf: memory target 1024 MiB in PP and ADR-0022", "1024" in a22 and "1,024 MiB" in pp, code="NUM-PERF-MEM")
    m = re.search(r"판정 = 평균 ≥ 목표 × 0\.98\(60 → 58\.8\) \*\*그리고\*\* 1 % low ≥ 목표 × 0\.8", prd)
    ctx.check("perf: PRD CHG-13 generic rule (×0.98) matches the low-end threshold (PP: fps_avg ≥ 30, not 29.4)",
              not m, code="NUM-PERF-PRD", severity="MINOR", where=rel(DOC["PRD"]),
              evidence="PRD CHG-13: '평균 ≥ 목표 × 0.98' → 30 FPS 목표면 29.4, PP §1.1·ADR-0022는 저사양 fps_avg ≥ 30")
    tp = tp_txt
    ctx.check("perf: TEST_PLAN quotes no different FPS thresholds", not re.search(r"fps_avg ≥ (?!58\.8|30)\d", tp),
              code="NUM-PERF-TP")

    # ------------------------------------------------------------- 18 mechanics / 30 blocks mentions
    bad = []
    for p in all_md():
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            for mm in re.finditer(r"메커닉\s*(\d+)\s*종|(\d+)\s*종의? 메커닉|타일 (\d+) \+ 오브젝트 (\d+)", l):
                nums = [int(x) for x in mm.groups() if x]
                if nums and nums not in ([18], [5, 13]) and not re.search(r"→ \**18", l):
                    bad.append((f"{rel(p)}:{i+1}", l.strip()[:140]))
            for mm in re.finditer(r"블록\s*(\d+)\s*(종|개)(?!\S*까지)", l):
                n = int(mm.group(1))
                if n not in (30,) and re.search(r"블록 카탈로그|BRIEF §4|블록 정의|블록 ID|전체 블록|블록 종류", l):
                    bad.append((f"{rel(p)}:{i+1}", l.strip()[:140]))
    ctx.items("counts: 18 mechanics / 30 blocks quoted consistently", bad, code="NUM-COUNTS", severity="MINOR")
