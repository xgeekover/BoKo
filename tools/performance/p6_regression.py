"""BENCH 회귀 비교(P6-M — PHASE6_STEP4_BRIEF 4 · PERFORMANCE_PLAN §10.1 P6 행 "P3·P4 값 대비 10 % 넘게 나빠지면 조사") — 표준 라이브러리만, `python3 -I`.
같은 기기 · 같은 명령으로 잰 전(기준) · 후 값을 맞대어 차(%)를 보이고, **나빠짐 > 10 %** 칸에 표시한다. 판정 스크립트가 아니다(M4 = 판정 불가 — 같은 기기 상대 비교).
비교 묶음:
  ① p5 — 전후 `p5_reduced.json`(tools/performance/p5_tables.py가 쓴 줄인 원자료): BENCH-05 전환(창 · 묶음 · 월드 · 지표 · 진입 · 스테이지)마다 ms 중앙값,
     BENCH-05 측정 창(허브 체류) rss · draw call 중앙값, BENCH-08 discover 냉 · 온 · boot_ms, BENCH-03 map_enter_ms · draw call · rss · frame p50
  ② summarize — 전후 `summary.json`(tools/development/summarize_bench.py): 설정(벤치 · 장면 · 측정 · 해상도 · 품질 · 배율)마다 frame_ms p50 · p95 · fps_avg ·
     draw_calls_med · rss_peak_mib 중앙값
  ③ pt01 — 전후 런처 결과(줄인 원자료 json 또는 세션 폴더): BENCH-05 전환 지표 · 진입마다 중앙값(P4 W1 축약 비교)
  ④ runs — 같은 시각 A/B(옛 빌드 세션 폴더 ↔ 지금 빌드 세션 폴더): 설정(벤치 · 장면 · 측정 · 해상도 · 품질 · 배율)마다 측정 창의
     frame_ms p50 · p95 · fps_avg · draw_calls_med · rss_peak_mib, map_enter_ms · boot_ms, 전환(월드 · 지표 · 진입 · 스테이지) ms · 건너 들어간 뒤 RSS
"나빠짐" 방향: ms · draw call · MiB는 클수록 나쁨, fps는 작을수록 나쁨.
사용: python3 -I tools/performance/p6_regression.py p5 <전 p5_reduced.json> <후 p5_reduced.json> --out <폴더> [--tag 이름]
      python3 -I tools/performance/p6_regression.py summarize <전 summary.json> <후 summary.json> --out <폴더> [--tag 이름]
      python3 -I tools/performance/p6_regression.py pt01 <전 runs 줄인 원자료 json | 세션 폴더> <후 … | 세션 폴더> --out <폴더> [--tag 이름]
      python3 -I tools/performance/p6_regression.py runs <옛 빌드 세션 폴더> <지금 빌드 세션 폴더> --out <폴더> [--tag 이름]
"""
import json
import os
import statistics
import sys

LIMIT_PCT = 10.0
HIGHER_IS_WORSE = True


def med(v):
    v = [float(x) for x in v if isinstance(x, (int, float))]
    return round(statistics.median(v), 2) if v else None


def delta(old, new, higher_is_worse=True):
    if old in (None, 0) or new is None:
        return None, False
    pct = (new - old) / abs(old) * 100.0
    worse = pct > LIMIT_PCT if higher_is_worse else pct < -LIMIT_PCT
    return round(pct, 1), worse


def load(path):
    """파일 = JSON 그대로, 폴더 = 그 아래 런처 결과(format boko.perf_result)를 {"runs": [...]}로(③ pt01 — 새 세션 폴더를 바로)"""
    if not os.path.isdir(path):
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    runs = []
    for dp, _dn, fn in os.walk(path):
        for name in sorted(fn):
            if not name.endswith(".json") or name in ("conditions.json", "plan.json", "build_info.json", "device.json", "skipped.json", "timeout.json"):
                continue
            try:
                with open(os.path.join(dp, name), encoding="utf-8") as f:
                    d = json.load(f)
            except (OSError, ValueError):
                continue
            if isinstance(d, dict) and d.get("format") == "boko.perf_result":
                runs.append(d)
    return {"runs": runs}


# ------------------------------------------------------------------------------------------------ ① p5
def p5_values(d):
    out = {}

    def put(key, v):
        out.setdefault(key, []).append(v)
    for r in d.get("runs") or []:
        b = r.get("bench_id")
        disp = r.get("display") or ("headless" if (r.get("settings") or {}).get("display_server") == "headless" else "windowed")
        grp = r.get("group", "")
        cs = r.get("content_stats") or {}
        sm = r.get("summary") or {}
        if b == "BENCH-05":
            run_world = (r.get("settings") or {}).get("world") or cs.get("world_id", "")
            for t in r.get("transitions") or []:
                if not t.get("ok", True):
                    continue
                key = ("BENCH-05", disp, grp, run_world, t.get("world", ""), t.get("metric", ""), t.get("entry", ""), t.get("stage", "") or "")
                put(key + ("ms",), t.get("ms"))
            if disp == "windowed":
                put(("BENCH-05 hub window", disp, grp, run_world, "draw_calls_med"), sm.get("draw_calls_med"))
                put(("BENCH-05 hub window", disp, grp, run_world, "frame_ms_p50"), sm.get("frame_ms_p50"))
            for t in r.get("transitions") or []:
                if t.get("metric") == "world_enter_ms" and t.get("entry") == "cross":
                    put(("BENCH-05 rss after cross", disp, grp, run_world, "rss_mib"), (t.get("after") or {}).get("rss_mib"))
        elif b == "BENCH-08":
            for k in ("discover_cold", "discover_warm", "boot_ms"):
                v = cs.get(k)
                v = v.get("ms") if isinstance(v, dict) else v
                if isinstance(v, (int, float)):
                    put(("BENCH-08", disp, grp, k + ("_ms" if k != "boot_ms" else "")), v)
        elif b == "BENCH-03":
            res = (r.get("settings") or {}).get("resolution", "")
            v = cs.get("map_enter_ms")
            if isinstance(v, (int, float)):
                put(("BENCH-03", res, "map_enter_ms"), v)
            for k in ("draw_calls_med", "frame_ms_p50", "fps_avg"):
                if isinstance(sm.get(k), (int, float)):
                    put(("BENCH-03", res, k), sm.get(k))
    return out


# ------------------------------------------------------------------------------------------------ ② summarize
SUM_KEYS = ("frame_ms_p50", "frame_ms_p95", "fps_avg", "draw_calls_med", "rss_peak_mib")


def sum_values(d):
    out = {}
    for c in d.get("configs") or []:
        key = (c.get("bench"), c.get("scene"), c.get("measurement"), str(c.get("resolution_req")), c.get("quality"), str(c.get("render_scale")))
        for k in SUM_KEYS:
            v = c.get(k)
            if isinstance(v, dict):
                v = v.get("med")
            elif isinstance(v, list):
                v = v[0] if v else None
            if isinstance(v, (int, float)):
                out[key + (k,)] = [v]
    return out


# ------------------------------------------------------------------------------------------------ ③ pt01(줄인 원자료 — 실행마다 transitions)
def pt01_values(d):
    out = {}
    runs = d.get("runs") if isinstance(d, dict) else d
    for r in runs or []:
        disp = "headless" if (r.get("settings") or {}).get("display_server") == "headless" else "windowed"
        for t in r.get("transitions") or []:
            if t.get("ok", True):
                out.setdefault(("BENCH-05 W1", disp, t.get("metric", ""), t.get("entry", ""), t.get("stage", "") or ""), []).append(t.get("ms"))
    return out


# ------------------------------------------------------------------------------------------------ ④ runs(같은 시각 A/B — 두 세션 폴더의 결과를 그대로)
RUN_KEYS = ("frame_ms_p50", "frame_ms_p95", "fps_avg", "draw_calls_med", "rss_peak_mib")


def runs_values(d):
    out = {}

    def put(key, v):
        if isinstance(v, (int, float)):
            out.setdefault(key, []).append(v)
    for r in d.get("runs") or []:
        s = r.get("settings") or {}
        sm = r.get("summary") or {}
        cs = r.get("content_stats") or {}
        scene = str(s.get("content", "")).rsplit("/", 1)[-1].replace(".tscn", "")
        if s.get("world"):
            scene += ":" + str(s.get("world"))
            if cs.get("window_world") and cs.get("window_world") != s.get("world"):   # 측정 창 = 마지막에 건너 들어간 월드의 허브
                scene += ">" + str(cs.get("window_world"))
        lay = s.get("layout") or cs.get("layout")   # 퍼즐 방식 · 구간(설정에 없으면 content_stats — 실행 중 / 편집만을 섞지 않게)
        if lay:
            scene += ":%s:%s" % (lay, s.get("puzzle_mode") or cs.get("puzzle_mode", ""))
        base = (r.get("bench_id", ""), scene, s.get("measurement", ""), s.get("resolution", ""), s.get("quality", ""), str(s.get("render_scale", "")))
        for k in RUN_KEYS:   # 측정 창(BENCH-05 = 마지막 월드 허브 체류) 요약
            put(base + (k,), sm.get(k))
        put(base + ("map_enter_ms",), cs.get("map_enter_ms"))
        put(base + ("boot_ms",), cs.get("boot_ms"))
        for t in r.get("transitions") or []:
            if t.get("ok", True):
                put(base + (t.get("world", ""), t.get("metric", ""), t.get("entry", ""), t.get("stage", "") or "", "ms"), t.get("ms"))
                if t.get("metric") == "world_enter_ms" and t.get("entry") == "cross":   # 월드를 건너 들어간 뒤 RSS(p5와 같은 자리)
                    put(base + (t.get("world", ""), "rss_after_cross_mib"), (t.get("after") or {}).get("rss_mib"))
    return out


def compare(old, new):
    rows = []
    for key in sorted(set(old) | set(new), key=lambda k: tuple(str(x) for x in k)):
        o = med(old.get(key, []))
        n = med(new.get(key, []))
        hiw = not str(key[-1]).startswith("fps")
        pct, worse = delta(o, n, hiw)
        rows.append({"key": [str(x) for x in key], "old": o, "old_n": len(old.get(key, [])), "new": n, "new_n": len(new.get(key, [])), "pct": pct, "worse": worse})
    return rows


def main(argv):
    if len(argv) < 3 or "--out" not in argv:
        print(__doc__.strip().splitlines()[-3], file=sys.stderr)
        return 2
    mode, a, b = argv[0], argv[1], argv[2]
    out = argv[argv.index("--out") + 1]
    tag = argv[argv.index("--tag") + 1] if "--tag" in argv else mode
    fn = {"p5": p5_values, "summarize": sum_values, "pt01": pt01_values, "runs": runs_values}.get(mode)
    if fn is None:
        print("mode must be p5, summarize, pt01 or runs", file=sys.stderr)
        return 2
    rows = compare(fn(load(a)), fn(load(b)))
    os.makedirs(out, exist_ok=True)
    md = ["# 회귀 비교 %s (p6_regression.py — M4-DEV 참고(기준 기기 아님) · 같은 기기 상대 비교, 나빠짐 > %d %% = **표시**)" % (tag, int(LIMIT_PCT)), "",
          "| 열쇠 | 전 중앙값 (n) | 후 중앙값 (n) | 차 % | 나빠짐 > 10 % |", "|---|---|---|---|---|"]
    for r in rows:
        md.append("| %s | %s (%d) | %s (%d) | %s | %s |" % (" · ".join(x for x in r["key"] if x), r["old"] if r["old"] is not None else "—", r["old_n"],
                                                    r["new"] if r["new"] is not None else "—", r["new_n"], "—" if r["pct"] is None else "%+.1f" % r["pct"],
                                                    "**예**" if r["worse"] else ""))
    worse = [r for r in rows if r["worse"]]
    md.append("")
    md.append("- 비교한 칸 %d · 둘 다 값 있음 %d · **나빠짐 > 10 %% %d**" % (len(rows), sum(1 for r in rows if r["pct"] is not None), len(worse)))
    with open(os.path.join(out, "regression_%s.md" % tag), "w", encoding="utf-8") as f:
        f.write("\n".join(md) + "\n")
    with open(os.path.join(out, "regression_%s.json" % tag), "w", encoding="utf-8") as f:
        json.dump({"format": "boko.p6_regression", "mode": mode, "old": os.path.basename(a), "new": os.path.basename(b), "limit_pct": LIMIT_PCT, "rows": rows},
                  f, ensure_ascii=False, indent=1)
    print("P6_REGRESSION[%s] rows=%d compared=%d worse_over_10pct=%d" % (tag, len(rows), sum(1 for r in rows if r["pct"] is not None), len(worse)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
