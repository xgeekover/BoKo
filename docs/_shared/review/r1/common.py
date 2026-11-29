"""R1 contract/data consistency checks — shared helpers (stdlib only).

Run everything with:  python3 docs/_shared/review/r1/run_all.py
Each check module exposes run(ctx) -> None and records results through ctx.
"""
from __future__ import annotations

import json
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]          # <root>/docs/_shared/review/r1 -> <root>
DOCS = ROOT / "docs"

# Short names used in evidence / cross-references
DOC = {
    "BRIEF": DOCS / "_shared/BRIEF.md",
    "OD": DOCS / "_shared/OPEN_DECISIONS.md",
    "DM": DOCS / "architecture/DATA_MODEL.md",
    "AR": DOCS / "architecture/ARCHITECTURE.md",
    "TS": DOCS / "architecture/TECH_SPIKE_REPORT.md",
    "CE": DOCS / "coding-system/CODING_ENGINE.md",
    "MS": DOCS / "module-system/MODULE_SYSTEM.md",
    "GD": DOCS / "game-design/GAME_DESIGN.md",
    "UX": DOCS / "game-design/UI_UX_SPEC.md",
    "TP": DOCS / "quality/TEST_PLAN.md",
    "PP": DOCS / "quality/PERFORMANCE_PLAN.md",
    "PRD": DOCS / "PRD.md",
    "W1": DOCS / "game-design/worlds/adventure_island.md",
    "W2": DOCS / "game-design/worlds/robo_factory.md",
    "W3": DOCS / "game-design/worlds/mystery_forest.md",
    "W4": DOCS / "game-design/worlds/space_adventure.md",
    "CAT": DOCS / "coding-system/blocks.catalog.json",
    "EXR": DOCS / "module-system/examples/README.md",
}

SEVERITIES = ("CRITICAL", "MAJOR", "MINOR")


def rel(p: Path) -> str:
    try:
        return str(p.resolve().relative_to(ROOT))
    except ValueError:
        return str(p)


_cache: dict[Path, list[str]] = {}


def lines(p: Path) -> list[str]:
    p = Path(p)
    if p not in _cache:
        _cache[p] = p.read_text(encoding="utf-8").split("\n")
    return _cache[p]


def text(p: Path) -> str:
    return "\n".join(lines(p))


def all_md() -> list[Path]:
    """Every design markdown under docs/ (excluding spike & sim outputs & this review dir)."""
    out = []
    for p in sorted(DOCS.rglob("*.md")):
        s = rel(p)
        if "/spike/" in s or "/review/" in s:
            continue
        out.append(p)
    return out


# ---------------------------------------------------------------- markdown parsing
FENCE = re.compile(r"^\s*```")


def code_blocks(p: Path, lang: str | None = None):
    """Yield (start_line_1based, lang, text) for fenced code blocks."""
    ls = lines(p)
    i = 0
    while i < len(ls):
        m = re.match(r"^\s*```\s*([A-Za-z0-9_+-]*)", ls[i])
        if m:
            lg = m.group(1)
            start = i + 1
            j = i + 1
            while j < len(ls) and not FENCE.match(ls[j]):
                j += 1
            if lang is None or lg == lang:
                yield start + 1, lg, "\n".join(ls[start:j])
            i = j + 1
        else:
            i += 1


def in_code_mask(p: Path) -> list[bool]:
    ls = lines(p)
    mask = [False] * len(ls)
    inside = False
    for i, l in enumerate(ls):
        if FENCE.match(l):
            mask[i] = True
            inside = not inside
            continue
        mask[i] = inside
    return mask


def split_row(line: str) -> list[str]:
    s = line.strip()
    if s.startswith("|"):
        s = s[1:]
    if s.endswith("|"):
        s = s[:-1]
    cells, cur, esc = [], "", False
    for ch in s:
        if ch == "\\" and not esc:
            esc = True
            cur += ch
            continue
        if ch == "|" and not esc:
            cells.append(cur.strip())
            cur = ""
        else:
            cur += ch
        esc = False
    cells.append(cur.strip())
    return cells


def tables(p: Path):
    """Yield dicts {line, header, rows:[(lineno, cells)], heading} for every pipe table."""
    ls = lines(p)
    mask = in_code_mask(p)
    heading = ""
    i = 0
    while i < len(ls):
        l = ls[i]
        if not mask[i] and l.startswith("#"):
            heading = l
        if (not mask[i] and l.strip().startswith("|") and i + 1 < len(ls)
                and re.match(r"^\s*\|?\s*:?-{2,}", ls[i + 1])):
            header = split_row(l)
            rows = []
            j = i + 2
            while j < len(ls) and ls[j].strip().startswith("|"):
                rows.append((j + 1, split_row(ls[j])))
                j += 1
            yield {"line": i + 1, "header": header, "rows": rows, "heading": heading}
            i = j
            continue
        i += 1


def section_span(p: Path, heading_regex: str) -> tuple[int, int]:
    """Return (start_idx, end_idx) 0-based line indices of the section whose heading matches."""
    ls = lines(p)
    mask = in_code_mask(p)
    start = None
    level = None
    for i, l in enumerate(ls):
        if mask[i]:
            continue
        m = re.match(r"^(#+)\s", l)
        if not m:
            continue
        if start is None and re.search(heading_regex, l):
            start, level = i, len(m.group(1))
            continue
        if start is not None and len(m.group(1)) <= level:
            return start, i
    if start is None:
        raise KeyError(f"{rel(p)}: heading /{heading_regex}/ not found")
    return start, len(ls)


def section_text(p: Path, heading_regex: str) -> tuple[int, str]:
    s, e = section_span(p, heading_regex)
    return s + 1, "\n".join(lines(p)[s:e])


def headings(p: Path) -> list[tuple[int, int, str]]:
    """(line, level, title) for real headings (outside code)."""
    out = []
    mask = in_code_mask(p)
    for i, l in enumerate(lines(p)):
        if mask[i]:
            continue
        m = re.match(r"^(#+)\s+(.*)$", l)
        if m:
            out.append((i + 1, len(m.group(1)), m.group(2).strip()))
    return out


def section_numbers(p: Path) -> set[str]:
    """Numbers like '7.5', '8.2.1', '12' found at the start of heading titles."""
    nums = set()
    for _, _, t in headings(p):
        t2 = re.sub(r"^(Phase\s+\d+\s*[—-]\s*)", "", t)
        m = re.match(r"^§?\s*([0-9]+(?:\.[0-9]+)*)\.?\s", t2 + " ")
        if m:
            nums.add(m.group(1))
    return nums


META_RX = re.compile(r"변경 제안|변경 이력|브리프 변경|제안 \(DMP|\(AMP|DMP —|AMP —|PRD 정합 메모|다른 작업자에게 넘기는 요구|대상 밖 제안")
_meta_cache: dict[Path, list[bool]] = {}


def meta_mask(p: Path) -> list[bool]:
    """True for lines inside 'change proposal' / 'change history' sections — proposals and history
    are not contracts, so usage checks skip them."""
    p = Path(p)
    if p in _meta_cache:
        return _meta_cache[p]
    ls = lines(p)
    code = in_code_mask(p)
    mask = [False] * len(ls)
    stack: list[tuple[int, bool]] = []   # (level, is_meta)
    cur = False
    for i, l in enumerate(ls):
        if not code[i]:
            m = re.match(r"^(#+)\s+(.*)$", l)
            if m:
                lvl = len(m.group(1))
                while stack and stack[-1][0] >= lvl:
                    stack.pop()
                parent_meta = stack[-1][1] if stack else False
                stack.append((lvl, parent_meta or bool(META_RX.search(m.group(2)))))
                cur = stack[-1][1]
        mask[i] = cur
    _meta_cache[p] = mask
    return mask


def is_meta(p: Path, line1: int) -> bool:
    m = meta_mask(p)
    return 0 < line1 <= len(m) and m[line1 - 1]


def backticked(s: str) -> list[str]:
    return re.findall(r"`([^`]+)`", s)


# ---------------------------------------------------------------- results
@dataclass
class Finding:
    code: str          # stable finding code, e.g. ID-BLK-USAGE
    severity: str
    where: str         # file:line
    message: str
    evidence: str = ""
    known: str = ""    # KNOWN_ISSUES category number if excluded


@dataclass
class Ctx:
    checks: int = 0
    passed: int = 0
    findings: list[Finding] = field(default_factory=list)
    excluded: list[Finding] = field(default_factory=list)
    current: str = ""
    verbose: bool = False

    def check(self, name: str, ok: bool, *, code: str = "", severity: str = "MAJOR",
              where: str = "", message: str = "", evidence: str = "", known: str = ""):
        """Register one check. ok=True passes. Failing checks become findings."""
        self.checks += 1
        if ok:
            self.passed += 1
            if self.verbose:
                print(f"  PASS {name}")
            return True
        f = Finding(code or name, severity, where, message or name, evidence, known)
        if known:
            self.excluded.append(f)
            print(f"  KNOWN#{known} {f.code} {f.where} — {f.message}")
        else:
            self.findings.append(f)
            print(f"  FAIL [{severity}] {f.code} {f.where} — {f.message}")
            if evidence:
                for ln in str(evidence).split("\n")[:12]:
                    print(f"       | {ln}")
        return False


    def items(self, name: str, bad: list, *, code: str, severity: str = "MAJOR", message: str = "",
              known_fn=None, limit: int = 40):
        """bad = list of (where_str, text). Items for which known_fn(where, text) returns a KNOWN_ISSUES
        number are reported as one excluded entry; the rest become one finding."""
        known_fn = known_fn or (lambda w, t: "")
        new = [(w, t) for w, t in bad if not known_fn(w, t)]
        kn = [(w, t, known_fn(w, t)) for w, t in bad if known_fn(w, t)]
        if kn:
            for cat in sorted({k for _, _, k in kn}):
                sub = [(w, t) for w, t, k in kn if k == cat]
                self.excluded.append(Finding(code, severity, sub[0][0], f"{name} — {len(sub)} item(s)",
                                             "\n".join(f"{w} {t}" for w, t in sub[:limit]), cat))
                print(f"  KNOWN#{cat} {code} {len(sub)} item(s) e.g. {sub[0][0]} {sub[0][1][:100]}")
        return self.check(name, not new, code=code, severity=severity,
                          where=new[0][0] if new else "", message=message or name,
                          evidence="\n".join(f"{w} {t}" for w, t in new[:limit]))


def where(p: Path, line: int | None) -> str:
    return f"{rel(p)}:{line}" if line else rel(p)


def find_line(p: Path, needle: str | re.Pattern, start: int = 0) -> int | None:
    for i, l in enumerate(lines(p)[start:], start):
        if (needle.search(l) if isinstance(needle, re.Pattern) else needle in l):
            return i + 1
    return None


def grep(p: Path, pattern: str, flags=0, skip_code: bool = False):
    rx = re.compile(pattern, flags)
    mask = in_code_mask(p) if skip_code else None
    for i, l in enumerate(lines(p)):
        if mask and mask[i]:
            continue
        for m in rx.finditer(l):
            yield i + 1, m, l


def load_catalog() -> dict:
    return json.loads(DOC["CAT"].read_text(encoding="utf-8"))
