#!/usr/bin/env python3
"""기준 해답 재대조 표(P4-C 처음 — W1 첫날, **P5-T 일반화**: 월드 인수 · W2~W4 스케치 기준선).

run_reference_solutions.gd(제품 HeadlessRunner)가 쓴 JSON 배열과 Phase 0 Python 기준선을 맞춰
성공 여부 · 실패 코드 · blocks_used · commands_executed를 대조한 마크다운 표를 찍는다.
기준선 두 꼴:
  ① W1 `docs/game-design/worlds/sim/out/verify.json` — {"rows": [{stage, solution, success, failure, blocks, commands, final, warnings}]}
     (해답 이름까지 맞춘다. 행에 module이 없으면 `--module`(기본 adventure_island)로 본다)
  ② W2~W4 `docs/game-design/worlds/sim/out/sketches.json` — [[module, stage, success, failure, blocks, commands, max_blocks, l1, size], …]
     (스케치 점검의 **의도 해답 하나** — 엔진 쪽 해답 이름 `--solution`(기본 par)과 맞춘다. 끝 칸·경고는 기준선에 없다)
대조 대상은 `--module <id>`로 거른다(엔진 행의 module 칸 — P5 run_reference_solutions가 적는다. 없으면 거르지 않음).
별은 기준선에 없어 대조하지 않는다(엔진 쪽 expect 대조는 run_reference_solutions의 expect_ok가 한다).
끝 줄: `BASELINE_COMPARE rows=<n> match=<m> mismatch=<k> missing=<j>`. 종료 코드: 모두 같으면 0, 하나라도 다르거나 빠지면 1.

실행: python3 -I tools/development/content/compare_baseline.py <engine.json> [--module <id>] [--baseline <파일>] [--solution <id>] [--only-baseline]
  --baseline 기본 = module이 adventure_island면 ①, 아니면 ② · --only-baseline = 기준선에 없는 엔진 해답(실패 예시 등)을 "빠짐"으로 세지 않음.
"""
import json
import sys

W1_BASELINE = "docs/game-design/worlds/sim/out/verify.json"
SKETCH_BASELINE = "docs/game-design/worlds/sim/out/sketches.json"
W1 = "adventure_island"
FIELDS = (("success", "success"), ("failure", "failure"), ("blocks", "blocks"), ("commands", "commands"))


def _fmt(v):
    if v is None:
        return "—"
    if v is True:
        return "성공"
    if v is False:
        return "실패"
    return str(v)


def load_baseline(path, module, solution):
    """→ [{module, stage, solution, success, failure, blocks, commands, final?, warnings?}]"""
    with open(path, encoding="utf-8") as f:
        doc = json.load(f)
    out = []
    if isinstance(doc, dict) and "rows" in doc:
        for r in doc["rows"]:
            row = dict(r)
            row.setdefault("module", module or W1)
            out.append(row)
    elif isinstance(doc, list):
        for r in doc:
            out.append({"module": r[0], "stage": r[1], "solution": solution, "success": r[2], "failure": r[3],
                        "blocks": r[4], "commands": r[5]})
    else:
        raise ValueError("unknown baseline shape: " + path)
    if module:
        out = [r for r in out if r["module"] == module]
    return out


def main(argv):
    if not argv or argv[0].startswith("--"):
        print(__doc__)
        return 2
    engine_path = argv[0]

    def opt(name, default=None):
        return argv[argv.index(name) + 1] if name in argv else default

    module = opt("--module")
    solution = opt("--solution", "par")
    only_baseline = "--only-baseline" in argv
    baseline_path = opt("--baseline") or (W1_BASELINE if module in (None, W1) else SKETCH_BASELINE)
    with open(engine_path, encoding="utf-8") as f:
        engine = json.load(f)
    if module:
        engine = [r for r in engine if r.get("module", module) == module]
    baseline = load_baseline(baseline_path, module, solution)
    eng = {(r.get("module", module or W1), r["stage"], r["solution"]): r for r in engine}
    print("| 모듈 | 스테이지 | 해답 | 기준선 (성공·실패 코드·블록·명령) | 제품 엔진 (성공·실패 코드·블록·명령) | 경고(엔진) | 일치 | 참고: 끝 칸·경고 수 |")
    print("|---|---|---|---|---|---|---|---|")
    match = mismatch = missing = 0
    for b in baseline:
        key = (b["module"], b["stage"], b["solution"])
        e = eng.get(key)
        base_s = " · ".join(_fmt(b[k]) for k, _ in FIELDS)
        if e is None or "error" in e:
            missing += 1
            print(f"| {key[0]} | {key[1]} | `{key[2]}` | {base_s} | (없음/오류 {e.get('error') if e else ''}) | — | ❌ | — |")
            continue
        eng_s = " · ".join(_fmt(e.get(k)) for _, k in FIELDS)
        diffs = [name for name, k in FIELDS if b[name] != e.get(k)]
        ok = not diffs
        match += ok
        mismatch += not ok
        warn = ",".join(e.get("warning_codes", [])) or "0"
        mark = "✅" if ok else "❌ " + ",".join(diffs)
        if "final" in b or "warnings" in b:
            aux_ok = b.get("final") == e.get("final") and b.get("warnings") == e.get("warnings")
            aux = ("같음 " if aux_ok else "다름 ") + f"{b.get('final')}/{e.get('final')} · {b.get('warnings')}/{e.get('warnings')}"
        else:
            aux = f"(기준선 없음) 엔진 끝 칸 {e.get('final')} · 경고 {e.get('warnings')}"
        print(f"| {key[0]} | {key[1]} | `{key[2]}` | {base_s} | {eng_s} | {warn} | {mark} | {aux} |")
    if not only_baseline:
        extra = sorted(set(eng) - {(b["module"], b["stage"], b["solution"]) for b in baseline})
        for k in extra:
            missing += 1
            print(f"| {k[0]} | {k[1]} | `{k[2]}` | (기준선에 없음) | — | — | ❌ | — |")
    print()
    print(f"BASELINE_COMPARE rows={len(baseline)} match={match} mismatch={mismatch} missing={missing}")
    return 0 if mismatch == 0 and missing == 0 and baseline else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
