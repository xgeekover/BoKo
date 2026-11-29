#!/usr/bin/env python3
"""R2 검토 스크립트 1 — Must REQ가 "담당 문서"에 실제로 인용되는지 대조.

읽기 전용. 프로젝트 루트에서 실행:  python3 docs/_shared/review/r2/req_coverage.py
출력: docs/_shared/review/r2/out/req_coverage.json + 표준 출력 요약.

판정 규칙
- PRD §4(및 §8.2 게이트) 표의 `| REQ-XXX-NNN | ... |` 행을 파싱한다(열: ID·요구·우선·원문 위치·수용 기준·담당·Phase).
- 설계 문서의 인용을 펼친다: `REQ-A-001`, `REQ-A-001~005`, `REQ-A-001·003·007`, `REQ-A-001, 002`, `REQ-A-001(b)`.
- "넓은 범위 인용"(범위 폭 > 6, 예: REQ-PROC-101~184)은 개별 인용과 구분해 기록한다(약한 인용).
- 담당 약어 → 파일 묶음은 DOC_MAP.
"""
from __future__ import annotations
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[4]
DOCS = ROOT / "docs"
OUT = Path(__file__).resolve().parent / "out"

DOC_MAP = {
    "ARC": ["architecture/ARCHITECTURE.md"],
    "DM": ["architecture/DATA_MODEL.md"],
    "CE": ["coding-system/CODING_ENGINE.md", "coding-system/blocks.catalog.json"],
    "MS": ["module-system/MODULE_SYSTEM.md", "module-system/examples/README.md"],
    "GD": ["game-design/GAME_DESIGN.md", "game-design/worlds/*.md"],
    "UX": ["game-design/UI_UX_SPEC.md", "game-design/wireframes/*.md"],
    "TP": ["quality/TEST_PLAN.md"],
    "PP": ["quality/PERFORMANCE_PLAN.md"],
}
EXTRA_DESIGN = ["adr/*.md", "architecture/TECH_SPIKE_REPORT.md"]
WIDE = 6

ROW_RE = re.compile(r"^\| (REQ-[A-Z0-9]+-\d{3}) \|(.*)$")
CITE_RE = re.compile(
    r"REQ-([A-Z0-9]+)-(\d{3})((?:\s*(?:[~∼]|·|,|/)\s*(?:REQ-[A-Z0-9]+-)?\d{3}(?![\d.]))*)"
)
PART_RE = re.compile(r"([~∼]|·|,|/)\s*(?:REQ-([A-Z0-9]+)-)?(\d{3})")


def files_for(patterns):
    out = []
    for p in patterns:
        out.extend(sorted(DOCS.glob(p)))
    return out


def expand(text):
    """returns dict id -> 'exact'|'wide'"""
    found = {}
    for m in CITE_RE.finditer(text):
        area, first, rest = m.group(1), int(m.group(2)), m.group(3) or ""
        cur_area, prev = area, first
        found[f"REQ-{area}-{first:03d}"] = "exact"  # (Queen 11-29) 넓은 범위가 먼저 표시해도 개별 인용이 이긴다(F4 보고)
        for pm in PART_RE.finditer(rest):
            sep, a2, n = pm.group(1), pm.group(2), int(pm.group(3))
            a = a2 or cur_area
            if sep in "~∼" and a == cur_area and n >= prev:
                kind = "wide" if n - prev > WIDE else "exact"
                for k in range(prev + 1, n + 1):
                    key = f"REQ-{a}-{k:03d}"
                    if found.get(key) != "exact":
                        found[key] = kind
            else:
                found[f"REQ-{a}-{n:03d}"] = "exact"
            cur_area, prev = a, n
    return found


def parse_prd():
    reqs = []
    for ln, line in enumerate((DOCS / "PRD.md").read_text(encoding="utf-8").splitlines(), 1):
        m = ROW_RE.match(line)
        if not m:
            continue
        cols = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cols) < 7:
            continue
        rid, req, pri, origin, accept, owner, phase = cols[:7]
        title = re.sub(r"\*\*", "", req.split(" — ")[0])
        reqs.append(dict(id=rid, line=ln, title=title[:60], priority=pri, origin=origin,
                         owners=[o.strip() for o in re.split(r"[,·]", owner) if o.strip()],
                         phase=phase, text=req, accept=accept))
    # 같은 ID가 두 번 나오면(부록 B 색인) 첫 행(본문)만
    seen, uniq = set(), []
    for r in reqs:
        if r["id"] in seen:
            continue
        seen.add(r["id"])
        uniq.append(r)
    return uniq


def main():
    reqs = parse_prd()
    cites_by_doc = {}
    for abbr, pats in DOC_MAP.items():
        agg = {}
        for f in files_for(pats):
            for k, v in expand(f.read_text(encoding="utf-8")).items():
                if agg.get(k) != "exact":
                    agg[k] = v
        cites_by_doc[abbr] = agg
    extra = {}
    for f in files_for(EXTRA_DESIGN):
        for k, v in expand(f.read_text(encoding="utf-8")).items():
            if extra.get(k) != "exact":
                extra[k] = v

    rows = []
    for r in reqs:
        if r["priority"] != "Must":
            continue
        owners = [o for o in r["owners"] if o in DOC_MAP]
        in_owner = {o: cites_by_doc[o].get(r["id"]) for o in owners}
        anywhere = {o: v for o, d in cites_by_doc.items() if (v := d.get(r["id"]))}
        if extra.get(r["id"]):
            anywhere["ADR/SPIKE"] = extra[r["id"]]
        primary = owners[0] if owners else None
        status = (
            "owner-exact" if any(v == "exact" for v in in_owner.values()) else
            "owner-wide-only" if any(v == "wide" for v in in_owner.values()) else
            "other-doc-only" if anywhere else
            "nowhere"
        )
        rows.append(dict(id=r["id"], line=r["line"], title=r["title"], origin=r["origin"],
                         owners=r["owners"], phase=r["phase"], primary=primary,
                         primary_cited=(cites_by_doc[primary].get(r["id"]) if primary else None),
                         in_owner=in_owner, anywhere=anywhere, status=status))
    OUT.mkdir(exist_ok=True)
    (OUT / "req_coverage.json").write_text(json.dumps(rows, ensure_ascii=False, indent=1), encoding="utf-8")

    from collections import Counter
    c = Counter(r["status"] for r in rows)
    print(f"Must REQ {len(rows)}개 (PRD 전체 행 {len(reqs)}개)")
    for k in ("owner-exact", "owner-wide-only", "other-doc-only", "nowhere"):
        print(f"  {k:16s} {c.get(k, 0)}")
    print("\n[담당 문서에 개별 인용 없음] — 내용 판정 대상")
    for r in rows:
        if r["status"] != "owner-exact":
            other = ",".join(f"{k}:{v[0]}" for k, v in r["anywhere"].items()) or "-"
            print(f"  {r['id']:16s} L{r['line']:<5} {r['status']:15s} 담당={'/'.join(r['owners']):10s} Phase={r['phase']:4s} 기타={other:30s} {r['title']}")
    nprim = [r for r in rows if r["status"] == "owner-exact" and r["primary_cited"] != "exact"]
    print(f"\n[보조 담당에만 인용, 주 담당 미인용] {len(nprim)}개")
    for r in nprim:
        print(f"  {r['id']:16s} 주={r['primary']} 담당={'/'.join(r['owners'])} {r['title']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
