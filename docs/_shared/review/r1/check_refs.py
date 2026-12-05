"""Claim 5 — references resolve: REQ-… ⊆ PRD, D-0xx ⊆ BRIEF, ADR-00xx files exist, OD-xx ⊆ OPEN_DECISIONS,
Q-xx ⊆ PRD, cross-document "§" references point at a real section of the named document, test-ID citations
(CE §13, MS §12.3 MT-xxx, UX-Axx/Hxx, PP PT/BENCH, TP own) exist, relative markdown links resolve.
"""
from __future__ import annotations

import re
import unicodedata
from pathlib import Path

from common import DOC, DOCS, ROOT, Ctx, all_md, headings, in_code_mask, is_meta, lines, rel, section_numbers, tables

ADR_DIR = DOCS / "adr"
ALIASES = [  # (regex, key) — longest first
    (r"DATA_MODEL", "DM"), (r"ARCHITECTURE", "AR"), (r"CODING_ENGINE", "CE"), (r"MODULE_SYSTEM", "MS"),
    (r"UI_UX_SPEC|UI_UX", "UX"), (r"GAME_DESIGN", "GD"), (r"TEST_PLAN", "TP"), (r"PERFORMANCE_PLAN", "PP"),
    (r"TECH_SPIKE_REPORT|TECH_SPIKE", "TS"), (r"ORIGINAL_SPEC|원문", "OS"), (r"BRIEF", "BRIEF"),
    (r"OPEN_DECISIONS", "OD"), (r"PRD", "PRD"),
    (r"\bDM\b", "DM"), (r"\bAR\b|\bARC\b", "AR"), (r"\bCE\b", "CE"), (r"\bMS\b", "MS"), (r"\bUX\b", "UX"),
    (r"\bGD\b", "GD"), (r"\bTP\b", "TP"), (r"\bPP\b", "PP"),
    (r"\bW1\b|adventure_island\.md", "W1"), (r"\bW2\b|robo_factory\.md", "W2"), (r"\bW3\b|mystery_forest\.md", "W3"),
    (r"\bW4\b|space_adventure\.md", "W4"),
    (r"ADR-00\d\d", "ADR"), (r"WF-\d\d", "WF"), (r"examples/README|README", "README"),
]
DOC2 = dict(DOC)
DOC2["OS"] = DOCS / "_shared/ORIGINAL_SPEC.md"
DOC2["OD"] = DOCS / "_shared/OPEN_DECISIONS.md"



def _is_working_note(p):
    """Phase 1~ worker notes / Queen briefs (docs/phase-reports/PHASE<n>_NOTES*.md, *_BRIEF.md):
    informal § and future-file references are expected there. API-USE and code-usage checks
    still scan them (those flag real gaps between code-facing notes and the contract docs)."""
    n = p.name
    sp = str(p)
    if "phase-reports" in sp and (n.startswith("PHASE") and ("_NOTES" in n or n.endswith("_BRIEF.md"))):
        return True
    # records (P2-H Q-5): gate/manual-check evidence and dated measurement reports keep the text they had when written
    return "/phase-reports/evidence/" in sp or ("/release/perf/" in sp and n.startswith("P") and n[1:2].isdigit() and "_" in n)

def defined_reqs():
    out = set()
    for ln, l in enumerate(lines(DOC["PRD"]), 1):
        m = re.match(r"^\| (REQ-[A-Z0-9]+-\d{3}) \|", l)
        if m:
            out.add(m.group(1))
    return out


def expand(area, first, rest):
    """'BLOCK', '004', '~009·902' -> ['REQ-BLOCK-004', 'REQ-BLOCK-009', 'REQ-BLOCK-902'] (range endpoints only)."""
    ids = [f"REQ-{area}-{first}"]
    for sep, num in re.findall(r"([·~,])\s?(\d{3})(?![\d.])", rest):
        ids.append(f"REQ-{area}-{num}")
    return ids


def slug(h):
    h = re.sub(r"[`*]", "", h.strip().lower())
    out = []
    for ch in h:
        if ch.isalnum() or ch in "-_" or unicodedata.category(ch).startswith("L"):
            out.append(ch)
        elif ch == " ":
            out.append("-")
    return "".join(out)


def run(ctx: Ctx):
    docs = all_md()   # includes docs/adr/*.md
    REQ = defined_reqs()
    areas = {r.split("-")[1] for r in REQ}
    ctx.check("refs: PRD defines REQ IDs", len(REQ) > 400, code="REF-REQ-DEF", evidence=str(len(REQ)))

    # ---------------- REQ usage
    bad = []
    full = re.compile(r"\bREQ-([A-Z0-9]+)-(\d{3}|1PN)((?:\s?[·~,]\s?\d{3}(?![\d.]))*)")
    short = re.compile(r"(?<![A-Za-z0-9_-])(%s)-(\d{3})((?:[·~]\d{3}(?![\d.]))*)" % "|".join(sorted(areas, key=len, reverse=True)))
    n_uses = 0
    for p in docs:
        if p == DOC["PRD"]:
            pass
        mask = in_code_mask(p)
        for i, l in enumerate(lines(p)):
            for m in full.finditer(l):
                if m.group(2) == "1PN":
                    continue
                for rid in expand(m.group(1), m.group(2), m.group(3)):
                    n_uses += 1
                    if rid not in REQ:
                        bad.append((f"{rel(p)}:{i+1}", rid))
            # short forms only where a REQ context is explicit on the line
            if re.search(r"관련 REQ|REQ\b|REQ:|REQ-", l):
                l2 = full.sub(" ", l)
                for m in short.finditer(l2):
                    for rid in expand(m.group(1), m.group(2), m.group(3)):
                        n_uses += 1
                        if rid not in REQ:
                            bad.append((f"{rel(p)}:{i+1}", f"{rid} (short form {m.group(0)})"))
    ctx.items(f"refs: every REQ-… cited is defined in PRD ({n_uses} citations)", sorted(set(bad)), code="REF-REQ",
              severity="MAJOR")

    # ---------------- D-xxx
    D = {f"D-{m.group(1)}" for l in lines(DOC["BRIEF"]) for m in [re.match(r"^\| D-(\d{3})", l)] if m}
    bad = []
    for p in docs:
        for i, l in enumerate(lines(p)):
            for m in re.finditer(r"(?<![A-Za-z0-9-])D-(\d{3})\b", l):
                if f"D-{m.group(1)}" not in D:
                    bad.append((f"{rel(p)}:{i+1}", m.group(0)))
    ctx.items(f"refs: D-0xx ⊆ BRIEF ({len(D)} defined)", bad, code="REF-D", severity="MAJOR")

    # ---------------- ADR files
    files = {p.name[:8] for p in ADR_DIR.glob("ADR-*.md")}
    bad = []
    for p in docs:
        for i, l in enumerate(lines(p)):
            for m in re.finditer(r"ADR-(\d{4})", l):
                if f"ADR-{m.group(1)}" not in files:
                    bad.append((f"{rel(p)}:{i+1}", m.group(0)))
    ctx.items(f"refs: ADR-00xx ⊆ docs/adr ({len(files)} files)", bad, code="REF-ADR", severity="MAJOR")
    # ADR title/number sanity: heading "# ADR-00NN:" equals file number
    bad = []
    for p in sorted(ADR_DIR.glob("ADR-*.md")):
        h = lines(p)[0]
        if not h.startswith(f"# {p.name[:8]}"):
            bad.append((rel(p), h[:80]))
        st = next((l for l in lines(p)[:8] if "상태" in l), "")
        if not ("Proposed" in st or "Accepted" in st or "Superseded" in st or "Deprecated" in st):
            bad.append((rel(p), f"status line: {st[:80]}"))
    ctx.items("refs: ADR heading number = file number, status line present", bad, code="REF-ADR-HEAD", severity="MINOR")

    # ---------------- OD-xx
    OD = set(re.findall(r'<a id="od-(\d\d)"></a>', "\n".join(lines(DOC2["OD"]))))
    bad = []
    for p in docs + [DOC2["OD"]]:
        for i, l in enumerate(lines(p)):
            for m in re.finditer(r"\bOD-(\d\d)\b", l):
                if m.group(1) not in OD:
                    bad.append((f"{rel(p)}:{i+1}", m.group(0)))
    ctx.items(f"refs: OD-xx ⊆ OPEN_DECISIONS ({len(OD)} anchors)", sorted(set(bad)), code="REF-OD", severity="MAJOR")

    # ---------------- Q-xx (PRD questions)
    Q = {m.group(1) for l in lines(DOC["PRD"]) for m in [re.match(r"^\| (Q-\d\d) \|", l)] if m}
    bad = []
    for p in docs:
        for i, l in enumerate(lines(p)):
            for m in re.finditer(r"(?<![A-Za-z0-9-])(Q-\d\d)\b", l):
                if m.group(1) not in Q and ("PRD" in l or p == DOC["PRD"]):
                    bad.append((f"{rel(p)}:{i+1}", m.group(1)))
    ctx.items(f"refs: PRD Q-xx cited ⊆ PRD ({len(Q)} defined)", sorted(set(bad)), code="REF-Q", severity="MINOR")

    # ---------------- § references
    secnums = {}
    for k in ("DM", "AR", "CE", "MS", "UX", "GD", "TP", "PP", "PRD", "BRIEF", "OS", "TS", "OD", "W1", "W2", "W3", "W4"):
        secnums[k] = section_numbers(DOC2[k])
    selfkey = {DOC2[k]: k for k in secnums}
    CHAIN = re.compile(r"^[\s`*.]*(?:§\s?\d+(?:\.\d+)*(?:-[A-Z0-9]+)?[^\S\n]*(?:\([^()]*\))?[^\S\n]*(?:[·,~/]|와|과|및)?[\s`*]*)*$")
    aliases = [(r, k) for r, k in ALIASES]
    aliases = [(r"\bTP\b(?!-\d)", "TP") if k == "TP" and r == r"\bTP\b" else (r, k) for r, k in aliases]
    aliases.append((r"\bA1\b", "TS"))
    skip_docs = {"INTEGRATION_LOG_DM_AR.md", "PHASE0_LOG.md", "INTEGRATION_PLAN.md", "ORIGINAL_SPEC.md"}
    ms34 = None
    try:
        from common import section_span as _ss
        ms34 = _ss(DOC["MS"], r"^### 3\.4 ")
    except KeyError:
        pass
    bad, n = [], 0
    for p in docs:
        if p.name in skip_docs or _is_working_note(p):
            continue
        sk = selfkey.get(p)
        if p == DOC["PRD"]:
            sk = "OS"          # PRD §0.2: a bare "§n" in PRD means the ORIGINAL_SPEC section
        mask = in_code_mask(p)
        head_cands = set()
        for i, l in enumerate(lines(p)):
            if mask[i]:
                continue
            if l.startswith("#"):
                head_cands = {k for rx, k in aliases if re.search(rx, l)}
            if is_meta(p, i + 1):
                continue          # proposal / history tables cite the *target* document's sections
            default = sk
            if p == DOC["MS"] and ms34 and ms34[0] <= i < ms34[1] and l.startswith("|"):
                default = "DM"   # MS §3.4 head: "표 안에서 앞에 문서 이름이 없는 §번호는 DATA_MODEL의 절"
            cells = l.split("|") if l.lstrip().startswith("|") else [l]
            for cell in cells:
                for m in re.finditer(r"§\s?(\d+(?:\.\d+)*)", cell):
                    num = m.group(1)
                    before = cell[:m.start()]
                    # lenient resolution: the section must exist in the default document (self / PRD→원문 /
                    # MS §3.4→DM) or in some document named earlier in the same cell
                    cands = {default, selfkey.get(p)} | head_cands
                    if p in (DOC["W1"], DOC["W2"], DOC["W3"], DOC["W4"]):
                        cands.add("GD")   # world files are GAME_DESIGN annexes; bare § → GAME_DESIGN
                    if "/wireframes/" in str(p):
                        cands.add("UX")   # wireframes are UI_UX_SPEC annexes
                    for rx, key in aliases:
                        if p == DOC["PRD"] and key in ("W1", "W2", "W3", "W4"):
                            continue
                        if re.search(rx, before):
                            cands.add(key)
                    cands -= {None, "ADR", "WF", "README"}
                    if not cands:
                        continue
                    n += 1
                    ok = any(num in secnums.get(t, set()) or (t == "OS" and num.split(".")[0] in secnums["OS"]
                                                              and len(num.split(".")) == 1) for t in cands)
                    if not ok and "OS" in cands:
                        ok = num in secnums["OS"]
                    if not ok:
                        bad.append((f"{rel(p)}:{i+1}", f"§{num} not a heading of any of {sorted(cands)} :: …{before[-40:]}§{num}"))
    ctx.items(f"refs: § references point at existing sections ({n} resolved)", bad, code="REF-SEC", severity="MINOR",
              limit=120)

    # ---------------- test IDs
    def ids_in(p, rx, section=None):
        out = set()
        for t in tables(p):
            for ln, c in t["rows"]:
                for m in re.finditer(rx, c[0]):
                    out.add(m.group(0))
        return out
    ce_ids = ids_in(DOC["CE"], r"^(REG|PM|PV|VM|CD|SIM|EC|DBG|INST)-T\d{2}$")
    # MS MT ranges "MT-011~021"
    ms_ids = set()
    for t in tables(DOC["MS"]):
        for ln, c in t["rows"]:
            m = re.match(r"^MT-(\d{3})(?:~(\d{3}))?$", c[0])
            if m:
                a = int(m.group(1))
                b = int(m.group(2) or a)
                ms_ids |= {f"MT-{x:03d}" for x in range(a, b + 1)}
    ux_ids = ids_in(DOC["UX"], r"^UX-[AH]\d{2}$")
    pp_txt = "\n".join(lines(DOC["PP"]))
    pp_ids = set(re.findall(r"^### (PT-\d\d|PT-AB)", pp_txt, re.M)) | ids_in(DOC["PP"], r"^BENCH-\d\d$")
    tp_ids = ids_in(DOC["TP"], r"^[A-Z0-9]+(?:-[A-Z0-9]+)?-T?\d{2}$")
    # CE §13 section counts
    bad = []
    for ln_, lvl, title in headings(DOC["CE"]):
        m = re.match(r"13\.\d+ .*— (REG|PM|PV|VM|CD|SIM|EC|DBG|INST) \((\d+)", title)
        if m:
            k, cnt = m.group(1), int(m.group(2))
            got = len([x for x in ce_ids if x.startswith(k + "-")])
            if got != cnt:
                bad.append((f"{rel(DOC['CE'])}:{ln_}", f"{k}: heading says {cnt}, table has {got}"))
    ctx.items("refs: CE §13 heading counts == table rows", bad, code="REF-TEST-CECOUNT", severity="MINOR")
    # (Queen 2026-11-29) 하드코딩 216 제거: TEST_PLAN이 주장하는 합계·분류 수를 CE §13 실제 표와 대조
    _rx_total = re.compile(r"단위 테스트 \*\*(\d+)개\*\*")
    tp36 = next((l for l in lines(DOC["TP"]) if _rx_total.search(l)), "")
    m_total = _rx_total.search(tp36)
    claimed_total = int(m_total.group(1)) if m_total else -1
    claimed = dict(re.findall(r"(REG|PM|PV|VM|CD|SIM|EC|DBG|INST) (\d+)", tp36))
    real_all = {k: len([x for x in ce_ids if x.startswith(k + "-")]) for k in ("REG", "PM", "PV", "VM", "CD", "SIM", "EC", "DBG", "INST")}
    real_all = {k: v for k, v in real_all.items() if v}
    ctx.check("refs: TEST_PLAN §0.2 CE test counts == CE §13 tables",
              {k: int(v) for k, v in claimed.items()} == real_all and claimed_total == sum(real_all.values()),
              code="REF-TEST-TPCOUNT",
              where=rel(DOC["TP"]), evidence=f"TP total={claimed_total} {claimed}\nCE={real_all} sum={sum(real_all.values())}")
    # (Queen 11-29) 하드코딩 147 제거: MODULE_SYSTEM "개수: … = **N케이스**" 줄의 N과 실제 MT ID 수를 대조
    _ms_line = next((l for l in lines(DOC["MS"]) if l.startswith("**개수**") and "케이스" in l), "")
    _m = re.search(r"\*\*(\d+)케이스\*\*", _ms_line)
    _ms_claim = int(_m.group(1)) if _m else -1
    ctx.check("refs: MS §12.3 MT case count == its stated total", len(ms_ids) == _ms_claim, code="REF-TEST-MSCOUNT",
              severity="MINOR", evidence=f"MT ids={len(ms_ids)} stated={_ms_claim}")
    # citations
    cite_rx = re.compile(r"\b((?:REG|PM|PV|VM|CD|SIM|EC|DBG|INST)-T?\d{2})\b(?:~T?(\d{2}))?|\b(MT-\d{3})\b(?:~(\d{3}))?|\b(UX-[AH]\d{2})\b|\b(BENCH-\d\d|PT-\d\d)\b")
    bad = []
    for p in docs:
        if p in (DOC["CE"],):
            continue
        for i, l in enumerate(lines(p)):
            if is_meta(p, i + 1):
                continue
            for m in cite_rx.finditer(l):
                ce, ce2, mt, mt2, ux, pp = m.groups()
                if ce:
                    if not ce[ce.index("-") + 1].isalpha() and ce.split("-")[0] in ("SIM", "VM", "EC", "PM", "PV"):
                        continue          # SIM-M6 / VM-E1 style rule ids, not tests
                    pre = ce.rsplit("-", 1)[0] + "-" + ("T" if "-T" in ce else "")
                    for x in [ce] + ([f"{ce[:ce.rindex('-') + 1]}T{ce2}" if "-T" in ce else f"{ce[:ce.rindex('-') + 1]}{ce2}"] if ce2 else []):
                        if x not in ce_ids and re.match(r"^[A-Z]+-T\d{2}$", x):
                            bad.append((f"{rel(p)}:{i+1}", f"{x} not in CE §13"))
                if mt:
                    for x in [mt] + ([f"MT-{mt2}"] if mt2 else []):
                        if x not in ms_ids and p != DOC["MS"]:
                            bad.append((f"{rel(p)}:{i+1}", f"{x} not in MS §12.3"))
                if ux and ux not in ux_ids:
                    bad.append((f"{rel(p)}:{i+1}", f"{ux} not in UX §11"))
                if pp and pp not in pp_ids and p != DOC["PP"]:
                    bad.append((f"{rel(p)}:{i+1}", f"{pp} not in PERFORMANCE_PLAN"))
    ctx.items("refs: cited test IDs exist (CE §13 · MS §12.3 · UX §11 · PP)", sorted(set(bad)), code="REF-TESTID",
              severity="MAJOR")

    # ---------------- markdown links
    bad = []
    for p in docs + [DOCS / "README.md"]:
        mask = in_code_mask(p)
        for i, l in enumerate(lines(p)):
            if mask[i]:
                continue
            for m in re.finditer(r"\[[^\]]*\]\(([^)\s]+)\)", l):
                tgt = m.group(1)
                if re.match(r"^[a-z]+://|^mailto:", tgt):
                    continue
                path, _, anchor = tgt.partition("#")
                fp = (p.parent / path).resolve() if path else p
                if path and not fp.exists() and "phase-reports/" not in path:   # phase-reports = Queen's future output (BRIEF §6)
                    bad.append((f"{rel(p)}:{i+1}", f"broken link {tgt}"))
                    continue
                if anchor and fp.suffix == ".md":
                    slugs = {slug(h) for _, _, h in headings(fp)}
                    ids = set(re.findall(r'<a id="([^"]+)"', "\n".join(lines(fp))))
                    if anchor not in slugs and anchor not in ids:
                        bad.append((f"{rel(p)}:{i+1}", f"anchor #{anchor} not found in {rel(fp)}"))
    ctx.items("refs: relative markdown links and anchors resolve", bad, code="REF-LINK", severity="MINOR")
    # backticked doc paths `docs/...` exist
    bad = []
    for p in docs:
        for i, l in enumerate(lines(p)):
            for m in re.finditer(r"`(docs/[A-Za-z0-9_./-]+\.(?:md|json|py|gd))`", l):
                if "NNNN" in m.group(1) or "<" in m.group(1) or not (ROOT / m.group(1)).parent.exists():
                    continue          # template / future directory (defects/, release/, phase-reports/)
                if not (ROOT / m.group(1)).exists() and not _is_working_note(p):
                    bad.append((f"{rel(p)}:{i+1}", f"missing file {m.group(1)}"))
    ctx.items("refs: backticked docs/… paths exist", sorted(set(bad)), code="REF-PATH", severity="MINOR",
              known_fn=lambda w, t: "")
