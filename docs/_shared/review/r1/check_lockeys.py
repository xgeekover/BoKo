"""Claim 6 — localisation keys quoted in the documents follow DATA_MODEL §3.1 (regex, namespace) and the
§3.2 reserved areas, and use the D-012-corrected stage form `<module>.stage.<local>.title`.
"""
from __future__ import annotations

import json
import re

from common import DOC, DOCS, Ctx, all_md, code_blocks, in_code_mask, is_meta, lines, load_catalog, rel

MODULES = {"adventure_island", "robo_factory", "mystery_forest", "space_adventure", "sky_garden"}
ASSET = {"mesh", "rig", "visual", "mat", "fx", "sfx", "music", "tex"}
CORE_AREAS = {"ui", "block", "fail", "warn", "validate", "debug", "editor", "mechanic", "goal", "unlock", "brand",
              "parent", "module", "func", "var", "learn", "settings", "dialog", "ach", "cos", "lore",
              "npc", "tutorial"}  # (Queen 11-29) DATA_MODEL v0.4 §3.2 R1-007 예약 영역
MOD_FORMS = [
    r"world\.(name|description|tagline)",
    r"stage\.[a-z0-9_]+\.(title|briefing|success|hint\.[1-3])",
    r"stage\.[a-z0-9_]+\.new_block",  # (Queen D-075 CR-S6) DATA_MODEL §3.2 새 블록 카드 스테이지 맥락 문장(Q-P4-17)
    r"stage\.[a-z0-9_]+\.goal\.[a-z0-9_]+",  # (Queen D-099 Q-CQ-5) DATA_MODEL §3.2 목표 칩 label_key(UI_UX_SPEC §1.3 goal_label)
    r"npc\.[a-z0-9_]+\.(name|idle\.\d+|[a-z_]+)",
    r"mission\.[a-z0-9_]+\.(title|intro\.\d+|outro\.\d+)",
    r"obj\.[a-z0-9_]+\.(title|desc)",
    r"tutorial\.[a-z0-9_]+\.\d+",
    r"ach\.[a-z0-9_]+\.(name|desc)",  # (Queen 11-29) DATA_MODEL v0.4 §3.2
    r"cos\.[a-z0-9_]+\.(name|desc)",
    r"cutscene\.[a-z0-9_]+\.\d+",  # (Queen 11-29) DATA_MODEL §3.2 DM-GD-14
]
RX_KEY = re.compile(r"^[a-z0-9_]+(\.[a-z0-9_]+){2,}$")
TOKEN = re.compile(r"(?<![A-Za-z0-9_./-])((?:core|%s)\.[A-Za-z0-9_<>{}*~|-]+(?:\.[A-Za-z0-9_<>{}*~|-]+)*)" % "|".join(MODULES))


def run(ctx: Ctx):
    cat = load_catalog()
    blocks = {b["block_id"]: b for b in cat["blocks"]}
    from check_ids import brief_mechanics, dm_goal_types
    bt, be = brief_mechanics()
    mech = bt | be
    goals = dm_goal_types()
    unlock = {"always", "stage_completed", "stage_stars_at_least", "mission_completed", "world_completed",
              "world_stars_at_least", "stages_completed_in_world", "stars_total_at_least", "xp_at_least"}
    found = []   # (where, key)
    for p in all_md():
        if "TECH_SPIKE_REPORT" in rel(p) or "/_shared/" in rel(p):
            continue      # spike probe keys / logs
        mask = in_code_mask(p)
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            for m in TOKEN.finditer(l):
                k = m.group(1).rstrip(".")
                found.append((f"{rel(p)}:{i+1}", k))
    for p in sorted((DOCS / "module-system/examples").rglob("*.json")):
        if "/invalid/" in str(p):
            continue
        for k in re.findall(r'"((?:core|%s)\.[a-z0-9_.]+)"' % "|".join(MODULES), p.read_text(encoding="utf-8")):
            found.append((rel(p), k))
    n_checked = 0
    bad_form, bad_area, bad_stage_old, bad_ref = [], [], [], []
    for w, k in found:
        segs = k.split(".")
        ns = segs[0]
        if any(ch in k for ch in "<>{}*~|") or re.search(r"[A-Z]", k):
            continue                       # templates / placeholders like core.fail.<code>
        if len(segs) == 2:
            continue                       # NsId (adventure_island.s01) / Core content id (core.ach_x), not a LocKey
        if ns == "core" and segs[1] in ASSET:
            if segs[1] not in ASSET or len(segs) < 3:
                bad_form.append((w, f"{k}: asset key needs core.<kind>.<name>"))
            continue
        if re.search(r"\.(json|md|gd|tscn|png|ogg)$", k):
            continue
        n_checked += 1
        if not RX_KEY.match(k):
            bad_form.append((w, f"{k}: violates ^[a-z0-9_]+(\\.[a-z0-9_]+){{2,}}$"))
            continue
        if ns == "core":
            area = segs[1]
            if area not in CORE_AREAS:
                bad_area.append((w, f"{k}: core area '{area}' not reserved in DM §3.2"))
            if area == "block" and len(segs) >= 4:
                bid = segs[2]
                if bid not in blocks and bid != "turn_around":
                    bad_ref.append((w, f"{k}: unknown block {bid}"))
                elif bid in blocks:
                    tail = ".".join(segs[3:])
                    inputs = {i["name"] for i in blocks[bid]["inputs"]}
                    if not (tail in ("name", "desc", "help") or (segs[3] == "input" and len(segs) == 5 and segs[4] in inputs)):
                        bad_ref.append((w, f"{k}: block key suffix '{tail}' ∉ name/desc/help/input.<input>"))
            if area == "mechanic" and segs[2] not in mech:
                bad_ref.append((w, f"{k}: unknown mechanic {segs[2]}"))
            if area == "goal" and (segs[2] not in goals or segs[-1] != "summary"):
                bad_ref.append((w, f"{k}: goal key must be core.goal.<goal_type>.summary"))
            if area == "unlock" and segs[2] not in unlock:
                bad_ref.append((w, f"{k}: unknown unlock condition {segs[2]}"))
            if area == "func" and not re.fullmatch(r"preset_[a-h]", segs[2]):
                bad_ref.append((w, f"{k}: function preset must be preset_a~h"))
        else:
            rest = ".".join(segs[1:])
            if re.match(r"s\d\d\.", rest):
                bad_stage_old.append((w, f"{k}: pre-D-012 form — use {ns}.stage.{rest}"))
            elif not any(re.fullmatch(f, rest) for f in MOD_FORMS):
                bad_area.append((w, f"{k}: module key area '{segs[1]}' / form not in DM §3.2"))
    ctx.check(f"lockeys: scanned {n_checked} keys", n_checked > 200, code="LOC-SCAN", evidence=str(n_checked))
    ctx.items("lockeys: regex (≥3 lowercase segments)", sorted(set(bad_form)), code="LOC-FORM", severity="MAJOR")
    ctx.items("lockeys: D-012 corrected stage form <module>.stage.<local>.*", sorted(set(bad_stage_old)),
              code="LOC-D012", severity="MAJOR")
    ctx.items("lockeys: reserved areas / module key forms of DM §3.2", sorted(set(bad_area)), code="LOC-AREA",
              severity="MINOR",
              known_fn=lambda w, t: "")
    ctx.items("lockeys: key IDs resolve (block / mechanic / goal / unlock / preset)", sorted(set(bad_ref)),
              code="LOC-REF", severity="MAJOR")
    # D-012 example itself
    ok = "`adventure_island.stage.s01.title`" in "\n".join(lines(DOC["BRIEF"]))
    ctx.check("lockeys: BRIEF D-012 example uses .stage.s01", ok, code="LOC-D012-BRIEF")
