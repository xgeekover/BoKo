#!/usr/bin/env python3
"""R2 검토 스크립트 2 — 아이에게 보이는 문구 초안의 길이를 UI_UX_SPEC §1.3·UX-R13 상한과 대조.

읽기 전용. 프로젝트 루트에서:  python3 docs/_shared/review/r2/text_length.py
대상: docs/game-design/worlds/adventure_island.md(완전 명세 W1)의
  - 미션 수락/완료 대사(§2.2 표의 ① "…" ② "…")        → NPC 말풍선 상한 40자, 한 문장 ≤ 30자(UX-R13), ≤ 2문장
  - 스테이지 힌트 표(| 1 | 문장 | …)                    → 힌트 상한 50자, 한 문장 ≤ 30자
  - 성공 말풍선(| 성공 말풍선 | "…" |)                   → NPC 말풍선 40자
및 GAME_DESIGN.md §8.2 실패 원인 예문(| `code` … | "…" |) → 실패 설명 30자.
글자 수 = 공백 포함 유니코드 문자 수(UI_UX_SPEC §1.3 정의).
"""
from __future__ import annotations
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[4]
W1 = ROOT / "docs/game-design/worlds/adventure_island.md"
GD = ROOT / "docs/game-design/GAME_DESIGN.md"
OUT = Path(__file__).resolve().parent / "out"

LIMITS = {"npc": 40, "hint": 50, "fail": 30, "sentence": 30, "sentences_per_bubble": 2}
SENT_SPLIT = re.compile(r"(?<=[.!?…])\s+")


def sentences(s: str):
    return [x for x in SENT_SPLIT.split(s.strip()) if x]


def check(kind, text, where, out):
    n = len(text)
    lim = LIMITS[kind]
    sents = sentences(text)
    long_s = [x for x in sents if len(x) > LIMITS["sentence"]]
    problems = []
    if n > lim:
        problems.append(f"{n}자 > {lim}")
    if long_s:
        problems.append(f"문장 >{LIMITS['sentence']}자 {len(long_s)}개")
    if kind == "npc" and len(sents) > LIMITS["sentences_per_bubble"]:
        problems.append(f"{len(sents)}문장 > 2")
    out.append(dict(kind=kind, where=where, chars=n, sentences=len(sents), text=text, problems=problems))


def main():
    rows = []
    lines = W1.read_text(encoding="utf-8").splitlines()
    stage = "?"
    in_hint = False
    for i, ln in enumerate(lines, 1):
        m = re.match(r"^### 4\.\d+ `adventure_island\.(s\d+)`", ln)
        if m:
            stage = m.group(1)
        if ln.startswith("힌트 3단계"):
            in_hint = True
            continue
        if in_hint:
            hm = re.match(r"^\| ([123]) \| (.+?) \| .* \|$", ln)
            if hm:
                check("hint", hm.group(2).strip(), f"W1 {stage} hint{hm.group(1)} L{i}", rows)
            elif ln.strip() and not ln.startswith("|"):
                in_hint = False
        sm = re.match(r'^\| 성공 말풍선 \| "(.+)" \|$', ln)
        if sm:
            check("npc", sm.group(1), f"W1 {stage} success L{i}", rows)
        if ln.startswith("| `adventure_island.m0"):
            for q in re.findall(r'[①②] "([^"]+)"', ln):
                check("npc", q, f"W1 mission intro L{i}", rows)
    for i, ln in enumerate(GD.read_text(encoding="utf-8").splitlines(), 1):
        fm = re.match(r'^\| `([a-z_]+)`[^|]*\| "([^"]+)"', ln)
        if fm and 700 <= i <= 735:
            check("fail", fm.group(2), f"GD §8.2 {fm.group(1)} L{i}", rows)
    OUT.mkdir(exist_ok=True)
    (OUT / "text_length.json").write_text(json.dumps(rows, ensure_ascii=False, indent=1), encoding="utf-8")
    bad = [r for r in rows if r["problems"]]
    print(f"검사 {len(rows)}개 · 상한/문장 규칙 위반 {len(bad)}개")
    from collections import Counter
    print("  종류별 위반:", dict(Counter(r["kind"] for r in bad)), "/ 종류별 전체:", dict(Counter(r["kind"] for r in rows)))
    for r in bad:
        print(f"  [{r['kind']}] {r['where']:28s} {r['chars']:3d}자 {';'.join(r['problems']):24s} {r['text'][:60]}")


if __name__ == "__main__":
    main()
