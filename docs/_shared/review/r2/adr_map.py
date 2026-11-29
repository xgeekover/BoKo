#!/usr/bin/env python3
"""R2 검토 스크립트 3 — ADR 형식(맥락·결정·근거·대안·결과) 점검 + BRIEF D-번호 → 인용 ADR 대조.

읽기 전용. 프로젝트 루트에서:  python3 docs/_shared/review/r2/adr_map.py
출력: docs/_shared/review/r2/out/adr_map.txt
주의: D-번호 인용 여부는 "ADR이 그 결정을 다룬다"의 필요조건일 뿐이다(내용 판정은 R2 보고서 R2-006·R2-010).
"""
from __future__ import annotations
import re
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[4]
ADR = ROOT / "docs/adr"
OUT = Path(__file__).resolve().parent / "out"
REQUIRED = ["맥락", "결정", "근거", "대안", "결과"]


def main():
    lines = []
    cites = defaultdict(list)
    fmt_bad = []
    files = sorted(ADR.glob("ADR-*.md"))
    for f in files:
        t = f.read_text(encoding="utf-8")
        heads = re.findall(r"^## (.+)$", t, flags=re.M)
        missing = [r for r in REQUIRED if not any(h.startswith(r) for h in heads)]
        status = re.search(r"\*\*상태\*\*:\s*([^\n]+)", t)
        if missing:
            fmt_bad.append((f.name, missing))
        lines.append(f"{f.name[:8]}  상태={status.group(1)[:30] if status else '?':30s}  빠진 절={missing or '-'}")
        for d in sorted(set(re.findall(r"(?<![A-Z-])D-0(\d\d)", t))):
            cites[int(d)].append(f.name[4:8])
    lines.append("")
    lines.append(f"형식 누락 ADR: {len(fmt_bad)}개 / 전체 {len(files)}개")
    lines.append("")
    lines.append("BRIEF D-번호 → 그 번호를 인용하는 ADR")
    for d in range(1, 39):
        lines.append(f"D-{d:03d}: {','.join(cites.get(d, [])) or '-- 없음'}")
    OUT.mkdir(exist_ok=True)
    (OUT / "adr_map.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("\n".join(lines))


if __name__ == "__main__":
    main()
