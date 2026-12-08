#!/usr/bin/env python3
"""BoKo 성능 판정 스크립트 — PERFORMANCE_PLAN §2.1 T-5 · §8 PT-01(첫 판정 = P4, **게이트 아님** — §10.1 P4 행 "기록·예산 대조(경고)").
표준 라이브러리만, `python3 -I`.

  python3 -I tools/performance/judge_perf.py pt01 <결과 폴더…> [--out <폴더>] [--budget-ms 3000] [--reps 5]

입력 = BENCH-05(월드 전환 대본) 실행 결과 `boko.perf_result`(§7.2) JSON — 폴더를 재귀로 찾는다(파일 이름 무관, `format`으로 가림).
PT-01이 읽는 칸(BENCH-05 실행기가 쓴다 — 계약, P4-I 단계 4가 실행기를 만든다):
  · `transitions[]`: {"kind": "world_enter", "world": id, "entry": "first"|"return"|"cross", "ms": 수, "ok": bool,
      "stale_cached": [이전 월드 전용 경로 중 ResourceLoader.has_cached()가 참인 것], "core_reloads": Core 범위 재로드 수,
      "before": {"static_mib", "rss_mib", "resource_count"}, "after": {…}}
  · (`transitions`가 없으면) `marks[]` 짝: `world_enter_request {world, entry}` → 다음 `hub_interactive {world}`(t_ms 차이 = world_enter_ms,
    정확 검사 칸 없음 = "검사 기록 없음"으로 판정 불가)
  · `device.class`(low·normal·floor — 기준 기기) · `result`(COMPLETED가 아니면 진입 실패로 센다 — §7.2)
판정(§8 PT-01 통과 기준):
  · **정확**: 이전 월드 전용 경로 has_cached = false 전부 · Core 범위 재로드 0 · 진입 실패 0 — 하나라도 어기면 NOT_MET
  · **예산**: (월드, 진입 종류)마다 world_enter_ms 중앙값 ≤ 3 s(§5.8 — RD-LOW 추정 예산). 기준 기기(class low)에서만 달성/미달,
    그 밖(M4 등)은 "참고"(REFERENCE_ONLY — 결과 꼬리표 "실측 M4, 기준 기기 아님")
  · 반복: (월드, 진입 종류)마다 5회(실행마다 새 프로세스) — 모자라면 "반복 수 미달"(판정은 내되 표시)
  · 월드별 메모리 측정표(PERF-018): 진입 전후 static_mib·rss_mib·resource_count 중앙값
출력: <out>/pt01.json · pt01.md, 표준 출력 마지막 줄
  `PT01_RESULT: MET|NOT_MET|REFERENCE_ONLY|NO_DATA exact=ok|fail|unknown budget=ok|over|- reps=ok|short device=<class> transitions=<n>`
  종료 코드 = 0(판정을 냈음 — 게이트 아님) · 2(사용법 오류). NOT_MET도 0 — 이 도구는 기록·대조용이고 게이트는 사람이 본다(P4).
"""
import json
import os
import statistics
import sys

BUDGET_WORLD_ENTER_MS = 3000.0     # PERFORMANCE_PLAN §5.8 world_enter_ms ≤ 3 s(추정 — RD-LOW)
CONTRACT_REPS = 5                  # §8 PT-01 "각 5회(실행마다 새 프로세스)"
REFERENCE_CLASSES = ("low",)       # 예산 달성/미달은 RD-LOW에서(§1.1·§5.8)
ENTRY_KINDS = ("first", "return", "cross")


def find_results(paths):
    out = []
    for p in paths:
        if os.path.isfile(p):
            cands = [p]
        else:
            cands = []
            for dp, _dn, fn in os.walk(p):
                cands += [os.path.join(dp, f) for f in fn if f.endswith(".json")]
        for c in sorted(cands):
            try:
                with open(c, encoding="utf-8") as f:
                    d = json.load(f)
            except (OSError, ValueError):
                continue
            if isinstance(d, dict) and d.get("format") == "boko.perf_result":
                d["_file"] = os.path.basename(c)
                out.append(d)
    return out


def transitions_of(result):
    """결과 하나 → 월드 진입 목록(transitions 칸 우선, 없으면 marks 짝)"""
    ts = result.get("transitions")
    if isinstance(ts, list):
        return [dict(t, _from="transitions") for t in ts if isinstance(t, dict) and t.get("kind") == "world_enter"]
    out = []
    pending = None
    for m in result.get("marks", []) or []:
        name = m.get("name")
        args = m.get("args") or {}
        if name == "world_enter_request":
            pending = (m.get("t_ms"), args.get("world"), args.get("entry", "first"))
        elif name == "hub_interactive" and pending is not None and args.get("world") == pending[1]:
            out.append({"kind": "world_enter", "world": pending[1], "entry": pending[2], "ms": float(m.get("t_ms", 0)) - float(pending[0] or 0),
                        "ok": True, "_from": "marks"})
            pending = None
    if pending is not None:
        out.append({"kind": "world_enter", "world": pending[1], "entry": pending[2], "ms": None, "ok": False, "_from": "marks",
                    "note": "hub_interactive never came"})
    return out


def med(vals):
    v = [float(x) for x in vals if x is not None]
    return round(statistics.median(v), 1) if v else None


def judge_pt01(results, budget_ms=BUDGET_WORLD_ENTER_MS, reps=CONTRACT_REPS):
    rows = {}
    exact_problems = []
    exact_unknown = 0
    classes = set()
    n_trans = 0
    for r in results:
        classes.add(str((r.get("device") or {}).get("class") or "unknown"))
        if r.get("result") != "COMPLETED":
            exact_problems.append("%s: result %s (entry failure — §7.2)" % (r.get("_file"), r.get("result")))
        for t in transitions_of(r):
            n_trans += 1
            key = (str(t.get("world")), str(t.get("entry")))
            row = rows.setdefault(key, {"ms": [], "before": [], "after": [], "runs": 0})
            row["runs"] += 1
            row["ms"].append(t.get("ms"))
            if t.get("before"):
                row["before"].append(t["before"])
            if t.get("after"):
                row["after"].append(t["after"])
            if not t.get("ok", False):
                exact_problems.append("%s %s/%s: entry failed%s" % (r.get("_file"), key[0], key[1], (" — " + t["note"]) if t.get("note") else ""))
            if t.get("_from") == "marks" or ("stale_cached" not in t and "core_reloads" not in t):
                exact_unknown += 1
                continue
            stale = t.get("stale_cached") or []
            if stale:
                exact_problems.append("%s %s/%s: previous-world paths still cached %s" % (r.get("_file"), key[0], key[1], stale[:5]))
            if int(t.get("core_reloads") or 0) != 0:
                exact_problems.append("%s %s/%s: core scope reloaded %s times" % (r.get("_file"), key[0], key[1], t.get("core_reloads")))
    table = []
    budget_over = []
    reps_short = []
    for (world, entry), row in sorted(rows.items()):
        m = med(row["ms"])
        line = {"world": world, "entry": entry, "runs": row["runs"], "median_ms": m,
                "min_ms": min([x for x in row["ms"] if x is not None], default=None),
                "max_ms": max([x for x in row["ms"] if x is not None], default=None),
                "mem_before": {k: med([b.get(k) for b in row["before"]]) for k in ("static_mib", "rss_mib", "resource_count")},
                "mem_after": {k: med([a.get(k) for a in row["after"]]) for k in ("static_mib", "rss_mib", "resource_count")}}
        if m is not None and m > budget_ms:
            budget_over.append("%s/%s median %.0f ms > %.0f" % (world, entry, m, budget_ms))
        if row["runs"] < reps:
            reps_short.append("%s/%s %d < %d" % (world, entry, row["runs"], reps))
        table.append(line)
    device = ",".join(sorted(classes)) or "none"
    if not results or not rows:
        verdict = "NO_DATA"
    elif exact_problems:
        verdict = "NOT_MET"                    # 정확 기준은 기기와 무관하게 어기면 미달
    elif not (classes and classes <= set(REFERENCE_CLASSES)):
        verdict = "REFERENCE_ONLY"             # 기준 기기가 아님 — 예산 대조는 참고
    elif budget_over:
        verdict = "NOT_MET"
    else:
        verdict = "MET"
    exact = "fail" if exact_problems else ("unknown" if exact_unknown and rows else "ok")
    if verdict == "MET" and exact == "unknown":
        verdict = "REFERENCE_ONLY"             # 정확 검사 기록이 없으면 달성이라 하지 않는다
    return {"format": "boko.pt01_verdict", "verdict": verdict, "exact": exact, "exact_problems": exact_problems,
            "exact_unknown_transitions": exact_unknown, "budget_ms": budget_ms, "budget_over": budget_over,
            "budget": "over" if budget_over else ("ok" if rows else "-"), "reps": "short" if reps_short else "ok", "reps_short": reps_short,
            "device": device, "transitions": n_trans, "results": len(results), "table": table,
            "note": "P4 첫 판정 — 게이트 아님(PERFORMANCE_PLAN §10.1 P4: 기록·예산 대조 경고). 기준 기기 아닌 값은 참고"}


def write(out_dir, v):
    os.makedirs(out_dir, exist_ok=True)
    with open(os.path.join(out_dir, "pt01.json"), "w", encoding="utf-8") as f:
        json.dump(v, f, ensure_ascii=False, indent=1)
    md = ["# PT-01 월드 로딩 판정(첫 판정 — 게이트 아님)", "",
          "- 판정: **%s** · 정확 %s · 예산 %s(중앙값 ≤ %.0f ms) · 반복 %s · 기기 class %s · 진입 %d · 결과 %d" % (
              v["verdict"], v["exact"], v["budget"], v["budget_ms"], v["reps"], v["device"], v["transitions"], v["results"]), "",
          "| 월드 | 진입 | 실행 | world_enter_ms 중앙값 (최소–최대) | 전 static/rss/resources | 후 static/rss/resources |", "|---|---|---|---|---|---|"]
    for t in v["table"]:
        b, a = t["mem_before"], t["mem_after"]
        md.append("| %s | %s | %d | %s (%s–%s) | %s / %s / %s | %s / %s / %s |" % (
            t["world"], t["entry"], t["runs"], t["median_ms"], t["min_ms"], t["max_ms"], b["static_mib"], b["rss_mib"], b["resource_count"],
            a["static_mib"], a["rss_mib"], a["resource_count"]))
    for p in v["exact_problems"]:
        md.append("- 정확 기준 어김: %s" % p)
    for p in v["budget_over"]:
        md.append("- 예산 초과: %s" % p)
    for p in v["reps_short"]:
        md.append("- 반복 수 미달: %s" % p)
    md.append("- %s" % v["note"])
    with open(os.path.join(out_dir, "pt01.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(md) + "\n")


def main(argv):
    if len(argv) < 3 or argv[1] != "pt01":
        print("usage: judge_perf.py pt01 <result dirs/files…> [--out DIR] [--budget-ms N] [--reps N]", file=sys.stderr)
        return 2
    args = argv[2:]
    out = None
    budget = BUDGET_WORLD_ENTER_MS
    reps = CONTRACT_REPS
    paths = []
    i = 0
    while i < len(args):
        if args[i] == "--out":
            out = args[i + 1]; i += 2
        elif args[i] == "--budget-ms":
            budget = float(args[i + 1]); i += 2
        elif args[i] == "--reps":
            reps = int(args[i + 1]); i += 2
        else:
            paths.append(args[i]); i += 1
    v = judge_pt01(find_results(paths), budget, reps)
    if out:
        write(out, v)
    print("PT01_RESULT: %s exact=%s budget=%s reps=%s device=%s transitions=%d" % (v["verdict"], v["exact"], v["budget"], v["reps"],
                                                                                  v["device"], v["transitions"]))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
