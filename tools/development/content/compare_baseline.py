#!/usr/bin/env python3
"""기준 해답 재대조 표(P4-C — PHASE4_STEP2_BRIEF §4.1 "첫날").

run_reference_solutions.gd(제품 HeadlessRunner)가 쓴 JSON 배열과 Phase 0 Python 기준선
(docs/game-design/worlds/sim/out/verify.json의 rows)을 (stage, solution)으로 맞춰
성공 여부 · 실패 코드 · blocks_used · commands_executed를 대조한 마크다운 표를 찍는다.
별은 대조하지 않는다(StarRater = P4-A). 끝 줄: `BASELINE_COMPARE rows=<n> match=<m> mismatch=<k> missing=<j>`.
종료 코드: 모두 같으면 0, 하나라도 다르거나 빠지면 1.

실행: python3 -I tools/development/content/compare_baseline.py <engine.json> [--baseline <verify.json>]
"""
import json
import sys

DEFAULT_BASELINE = "docs/game-design/worlds/sim/out/verify.json"
FIELDS = (("success", "success"), ("failure", "failure"), ("blocks", "blocks"), ("commands", "commands"))


def _fmt(v):
    if v is None:
        return "—"
    if v is True:
        return "성공"
    if v is False:
        return "실패"
    return str(v)


def main(argv):
    if not argv:
        print(__doc__)
        return 2
    engine_path = argv[0]
    baseline_path = DEFAULT_BASELINE
    if "--baseline" in argv:
        baseline_path = argv[argv.index("--baseline") + 1]
    with open(engine_path, encoding="utf-8") as f:
        engine = json.load(f)
    with open(baseline_path, encoding="utf-8") as f:
        baseline = json.load(f)["rows"]
    eng = {(r["stage"], r["solution"]): r for r in engine}
    print("| 스테이지 | 해답 | 기준선 (성공·실패 코드·블록·명령) | 제품 엔진 (성공·실패 코드·블록·명령) | 경고(엔진) | 일치 | 참고: 끝 칸·경고 수 |")
    print("|---|---|---|---|---|---|---|")
    match = mismatch = missing = 0
    for b in baseline:
        key = (b["stage"], b["solution"])
        e = eng.get(key)
        base_s = " · ".join(_fmt(b[k]) for k, _ in FIELDS)
        if e is None or "error" in e:
            missing += 1
            print(f"| {key[0]} | `{key[1]}` | {base_s} | (없음/오류 {e.get('error') if e else ''}) | — | ❌ | — |")
            continue
        eng_s = " · ".join(_fmt(e.get(k)) for _, k in FIELDS)
        diffs = [name for name, k in FIELDS if b[name] != e.get(k)]
        ok = not diffs
        match += ok
        mismatch += not ok
        warn = ",".join(e.get("warning_codes", [])) or "0"
        mark = "✅" if ok else "❌ " + ",".join(diffs)
        aux_ok = b.get("final") == e.get("final") and b.get("warnings") == e.get("warnings")
        aux = ("같음 " if aux_ok else "다름 ") + f"{b.get('final')}/{e.get('final')} · {b.get('warnings')}/{e.get('warnings')}"
        print(f"| {key[0]} | `{key[1]}` | {base_s} | {eng_s} | {warn} | {mark} | {aux} |")
    extra = sorted(set(eng) - {(b["stage"], b["solution"]) for b in baseline})
    for k in extra:
        missing += 1
        print(f"| {k[0]} | `{k[1]}` | (기준선에 없음) | — | — | ❌ | — |")
    print()
    print(f"BASELINE_COMPARE rows={len(baseline)} match={match} mismatch={mismatch} missing={missing}")
    return 0 if mismatch == 0 and missing == 0 else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
