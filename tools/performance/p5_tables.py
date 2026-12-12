"""BoKo P5 측정 정리(P5-M — PERFORMANCE_PLAN §8 PT-01 ①②③ · PT-02 · PT-04 · §5.8 module_discover_ms · §10.1 P5 행 · BRIEF D-098) — 표준 라이브러리만, `python3 -I`.
런처 계획 p5(tests/performance/launcher/run_matrix.sh --plan p5 · run_bench.sh --plan p5 · run_bench.ps1 -Plan p5)의 세션 폴더를 읽어:
  ① PT-01 판정 = tools/performance/judge_perf.py의 judge_pt01을 **묶음마다 따로**(실제 4개 월드 · 리허설 견본 sky_garden) × (창 · headless)
     — 리허설 실행의 교차 진입(sky_garden → adventure_island)이 실제 W1 교차 행과 섞이지 않게(브리프 "실제 4개와 섞지 않는다"). 묶음 폴더마다
     pt01.json·pt01.md, 표준 출력 `PT01_RESULT[<묶음>]: …` 줄.
  ② PT-02 스테이지 표(월드 × 가장 큰·작은 보드 · 다음 스테이지 — stage_enter_ms·stage_exit_ms, 보드 칸 수, 안개)
  ③ 안개 셰이더 첫 컴파일 끊김 표(D-098 — 안개 스테이지(fog_radius > 0) 진입마다 전환 중 최대 프레임 · 100 ms 넘는 프레임 수 · 덮개 밖 수)
  ④ 부팅·discover 표(BENCH-08 discover 냉/온 · 셸 부팅 boot_ms 4개 vs 5개 모듈, + BENCH-05 실행의 냉 boot_ms 묶음별)
  ⑤ 월드맵 표(BENCH-03 — 섬 수 · Compact/Regular · 쪽 수 · 쪽 넘김 · map_enter_ms · fps·프레임·메모리)
  ⑥ 조건 표(실행마다 MC-1·MC-2 — 런처 conditions.json, 빌드 커밋·dirty 섞임)
  ⑦ 줄인 원자료 p5_reduced.json(실행마다 조건·빌드·설정·content_stats·transitions·summary — 프레임 배열 없음, 원본 결과 SHA-256·크기)
판정 스크립트가 아니다(PT-01 판정은 judge_perf.py가 한다 — 여기는 묶음을 나눠 부르고 표를 모은다).
사용: python3 -I tools/performance/p5_tables.py <세션 폴더(들)> --out <출력 폴더>
"""
import hashlib
import json
import os
import statistics
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import judge_perf  # noqa: E402  (같은 폴더 — 판정 논리를 다시 쓰지 않는다)

REHEARSAL_WORLD = "sky_garden"
SLOW_MS = 100.0
DROP_KEYS = ("frame_ms", "frame_cpu_gpu", "samples", "samples_1s", "marks")


def med(vals):
    v = [float(x) for x in vals if x is not None]
    return round(statistics.median(v), 1) if v else None


def rng(vals):
    v = [float(x) for x in vals if x is not None]
    return (round(min(v), 1), round(max(v), 1)) if v else (None, None)


def fmt(m, lo_hi):
    if m is None:
        return "—"
    lo, hi = lo_hi
    return "%s (%s–%s)" % (m, lo, hi)


def load_session(paths):
    """→ 결과 목록. 각 결과에 _dir(실행 폴더) · _path · _cond(conditions.json) · _group · _display를 붙인다"""
    out = []
    for p in paths:
        for dp, _dn, fn in os.walk(p):
            for f in sorted(fn):
                if not f.endswith(".json") or f in ("conditions.json", "plan.json", "build_info.json", "device.json", "skipped.json",
                                                    "timeout.json"):
                    continue
                path = os.path.join(dp, f)
                try:
                    with open(path, "rb") as h:
                        raw = h.read()
                    d = json.loads(raw.decode("utf-8"))
                except (OSError, ValueError):
                    continue
                if not isinstance(d, dict) or d.get("format") != "boko.perf_result":
                    continue
                d["_file"] = f
                d["_path"] = path
                d["_sha256"] = hashlib.sha256(raw).hexdigest()
                d["_size"] = len(raw)
                cond_p = os.path.join(dp, "conditions.json")
                try:
                    with open(cond_p, encoding="utf-8") as h:
                        d["_cond"] = json.load(h)
                except (OSError, ValueError):
                    d["_cond"] = {}
                st = d.get("settings") or {}
                d["_display"] = "headless" if st.get("display_server") == "headless" else "windowed"
                cs = d.get("content_stats") or {}
                mods = st.get("modules") or cs.get("modules") or ""
                d["_group"] = "rehearsal" if mods == "rehearsal" else ("map" if mods == "map" else "real")
                out.append(d)
    return out


def skipped_runs(paths):
    out = []
    for p in paths:
        for dp, _dn, fn in os.walk(p):
            if "skipped.json" in fn or "timeout.json" in fn:
                out.append((os.path.basename(dp), "SKIPPED" if "skipped.json" in fn else "TIMEOUT"))
    return out


def mc_of(d):
    c = d.get("_cond") or {}
    mc1 = c.get("mc1_ok")
    if mc1 is None and isinstance(c.get("other_godot_processes"), (int, float)):
        mc1 = c.get("other_godot_processes") == 0
    load = c.get("cpu_load_pct_10s_before", c.get("load_avg_1m_before"))
    mc2 = c.get("load_ok")
    if c.get("load_control_failed") is True:
        mc2 = False
    return mc1, mc2, load, c.get("mc_waited_s")


def bench_of(d):
    return str(d.get("bench_id"))


def is_p5_transition(d):
    return bench_of(d) == "BENCH-05" and (d.get("content_stats") or {}).get("cycle") == "p5_worlds"


# ------------------------------------------------------------------------------------------------ 표
def conditions_table(results, skipped):
    rows = {}
    builds = {}
    for d in results:
        key = (bench_of(d), d["_group"], d["_display"])
        r = rows.setdefault(key, {"n": 0, "mc1": 0, "mc2": 0, "loads": [], "waited": [], "completed": 0})
        r["n"] += 1
        mc1, mc2, load, waited = mc_of(d)
        r["mc1"] += 1 if mc1 is True else 0
        r["mc2"] += 1 if mc2 is True else 0
        if isinstance(load, (int, float)):
            r["loads"].append(load)
        if isinstance(waited, (int, float)):
            r["waited"].append(waited)
        r["completed"] += 1 if d.get("result") == "COMPLETED" else 0
        b = d.get("build") or {}
        bk = "%s dirty=%s source=%s" % (b.get("git_commit"), b.get("git_dirty"), b.get("source"))
        builds[bk] = builds.get(bk, 0) + 1
    md = ["| 벤치 | 묶음 | 창 | 실행 | COMPLETED | MC-1 맞음 | MC-2 맞음 | CPU 10 s % 중앙값 (최소–최대) | 기다린 s 최대 |", "|---|---|---|---|---|---|---|---|---|"]
    for (b, g, disp), r in sorted(rows.items()):
        md.append("| %s | %s | %s | %d | %d | %d/%d | %d/%d | %s | %s |" % (b, g, disp, r["n"], r["completed"], r["mc1"], r["n"], r["mc2"], r["n"],
                                                                     fmt(med(r["loads"]), rng(r["loads"])), max(r["waited"]) if r["waited"] else "—"))
    md.append("")
    md.append("- 빌드(결과 build — 실행 수): " + " · ".join("`%s` %d" % (k, v) for k, v in sorted(builds.items())))
    if skipped:
        md.append("- 결과 없는 실행: " + " · ".join("%s %s" % (s, r) for r, s in skipped))
    return md, {"rows": {"|".join(k): v for k, v in rows.items()}, "builds": builds, "skipped": skipped}


def pt01_groups(results, out_dir, budgets):
    lines = []
    verdicts = {}
    for grp in ("real", "rehearsal"):
        for disp in ("windowed", "headless"):
            sel = [d for d in results if is_p5_transition(d) and d["_group"] == grp and d["_display"] == disp]
            if not sel:
                continue
            v = judge_perf.judge_pt01(sel, budgets["world_enter_ms"], judge_perf.CONTRACT_REPS, budgets)
            name = "%s_%s" % (grp, disp)
            judge_perf.write(os.path.join(out_dir, "pt01_" + name), v)
            verdicts[name] = v
            tb = v["transition_budgets"]
            line = "PT01_RESULT[%s]: %s exact=%s budget=%s reps=%s device=%s transitions=%d · TRANSITION_BUDGETS: %s rows=%d over=%d" % (
                name, v["verdict"], v["exact"], v["budget"], v["reps"], v["device"], v["transitions"], tb["status"], len(tb["table"]),
                len(tb["over"]))
            print(line)
            lines.append("- `%s`" % line)
    return lines, verdicts


def pt01_table(verdicts):
    md = ["| 묶음·창 | 월드 | 진입 | 지표 | 실행 | 중앙값 ms (최소–최대) | 전 static/rss/resources | 후 static/rss/resources |",
          "|---|---|---|---|---|---|---|---|"]
    for name, v in sorted(verdicts.items()):
        for t in v["table"]:
            b, a = t["mem_before"], t["mem_after"]
            md.append("| %s | %s | %s | %s | %d | %s (%s–%s) | %s / %s / %s | %s / %s / %s |" % (
                name, t["world"], t["entry"], t["metric"], t["runs"], t["median_ms"], t["min_ms"], t["max_ms"], b["static_mib"], b["rss_mib"],
                b["resource_count"], a["static_mib"], a["rss_mib"], a["resource_count"]))
    return md


def stage_table(results):
    """PT-02 — stage_enter_ms·stage_exit_ms를 (창, 월드, 고른 것, 스테이지, 진입)마다"""
    rows = {}
    for d in results:
        if not is_p5_transition(d):
            continue
        for t in d.get("transitions") or []:
            if t.get("metric") not in ("stage_enter_ms", "stage_exit_ms"):
                continue
            key = (d["_display"], d["_group"], str(t.get("world")), str(t.get("pick") or ""), str(t.get("stage") or ""), str(t.get("metric")),
                   str(t.get("entry")))
            r = rows.setdefault(key, {"ms": [], "fail": 0, "cells": t.get("stage_cells"), "fog": t.get("fog"), "maxf": [], "unc": []})
            if t.get("ok") and t.get("ms") is not None:
                r["ms"].append(t["ms"])
            else:
                r["fail"] += 1
            r["maxf"].append(t.get("max_frame_ms"))
            r["unc"].append(t.get("slow_frames_uncovered"))
    md = ["| 창 | 묶음 | 월드 | 고름 | 스테이지(칸 · 안개) | 지표 | 진입 | 실행(실패) | 중앙값 ms (최소–최대) | 예산 ms | 전환 중 최대 프레임 ms 최대 | 덮개 밖 > 100 ms |",
          "|---|---|---|---|---|---|---|---|---|---|---|---|"]
    budgets = {"stage_enter_ms": 1500, "stage_exit_ms": 2000}
    for k, r in sorted(rows.items()):
        disp, grp, world, pick, stage, metric, entry = k
        m = med(r["ms"])
        unc = None if any(x is None for x in r["unc"]) else sum(int(x) for x in r["unc"])
        md.append("| %s | %s | %s | %s | %s (%s · %s) | %s | %s | %d (%d) | %s | %s | %s | %s |" % (
            disp, grp, world, pick or "-", stage.split(".")[-1], r["cells"], "안개" if r["fog"] else "-", metric, entry, len(r["ms"]), r["fail"],
            fmt(m, rng(r["ms"])), budgets.get(metric), max([x for x in r["maxf"] if x is not None], default="—"), "모름" if unc is None else unc))
    return md, {"|".join(k): {"ms": v["ms"], "fail": v["fail"], "cells": v["cells"], "fog": v["fog"]} for k, v in rows.items()}


def fog_table(results):
    """D-098 — 안개 스테이지 진입(이 프로세스에서 첫 안개 진입인지 표시)마다 끊김"""
    rows = []
    for d in results:
        if not is_p5_transition(d):
            continue
        seen_fog = False
        for t in d.get("transitions") or []:
            if t.get("metric") != "stage_enter_ms" or not t.get("fog"):
                continue
            slow = [s for s in (t.get("slow_frames") or []) if float(s.get("ms", 0)) > SLOW_MS]
            rows.append({"run": d.get("run_id"), "display": d["_display"], "world": t.get("world"), "stage": t.get("stage"), "entry": t.get("entry"),
                         "first_fog_in_process": not seen_fog, "ms": t.get("ms"), "max_frame_ms": t.get("max_frame_ms"),
                         "slow_over_100": len(slow), "slow_over_100_uncovered": sum(1 for s in slow if not s.get("covered_before")),
                         "slow_ms": [s.get("ms") for s in slow],
                         "shader_cache_files_at_start": (d.get("content_stats") or {}).get("shader_cache_files_at_start")})
            seen_fog = True
    agg = {}
    for r in rows:
        k = (r["display"], r["world"], str(r["stage"]), r["entry"], r["first_fog_in_process"])
        a = agg.setdefault(k, {"n": 0, "maxf": [], "slow": 0, "unc": 0, "ms": []})
        a["n"] += 1
        a["maxf"].append(r["max_frame_ms"])
        a["slow"] += r["slow_over_100"]
        a["unc"] += r["slow_over_100_uncovered"]
        a["ms"].append(r["ms"])
    md = ["| 창 | 월드 | 안개 스테이지 | 진입 | 프로세스 첫 안개 | 실행 | 전환 ms 중앙값 (최소–최대) | 최대 프레임 ms 중앙값 (최소–최대) | > 100 ms 프레임 합 | 그중 덮개 밖 |",
          "|---|---|---|---|---|---|---|---|---|---|"]
    for k, a in sorted(agg.items(), key=lambda kv: tuple(str(x) for x in kv[0])):
        disp, world, stage, entry, first = k
        md.append("| %s | %s | %s | %s | %s | %d | %s | %s | %d | %d |" % (disp, world, stage.split(".")[-1], entry, "예" if first else "아니오", a["n"],
                                                                    fmt(med(a["ms"]), rng(a["ms"])), fmt(med(a["maxf"]), rng(a["maxf"])), a["slow"],
                                                                    a["unc"]))
    return md, rows


def boot_table(results):
    md = ["| 출처 | 묶음(모듈 수) | 창 | 실행 | discover 냉 ms 중앙값 (최소–최대) | discover 온 ms | 셸 boot_ms | 엔진 시작→메뉴 ms | 등록 |",
          "|---|---|---|---|---|---|---|---|---|"]
    data = {}
    by = {}
    for d in results:
        cs = d.get("content_stats") or {}
        if bench_of(d) == "BENCH-08" and cs.get("cycle") == "p5_boot":
            k = ("BENCH-08", d["_group"], d["_display"])
            r = by.setdefault(k, {"cold": [], "warm": [], "boot": [], "eng": [], "reg": set()})
            r["cold"].append((cs.get("discover_cold") or {}).get("ms"))
            r["warm"].append((cs.get("discover_warm") or {}).get("ms"))
            r["boot"].append(cs.get("boot_ms"))
            r["eng"].append(cs.get("engine_ms_at_menu"))
            r["reg"].add((cs.get("discover_cold") or {}).get("registered"))
        elif is_p5_transition(d):
            k = ("BENCH-05", d["_group"], d["_display"])
            r = by.setdefault(k, {"cold": [], "warm": [], "boot": [], "eng": [], "reg": set()})
            r["boot"].append(cs.get("boot_ms"))
            r["reg"].add(cs.get("registered"))
    for k, r in sorted(by.items()):
        src, grp, disp = k
        nmod = "5" if grp == "rehearsal" else "4"
        md.append("| %s | %s(%s) | %s | %d | %s | %s | %s | %s | %s |" % (
            src, grp, nmod, disp, len(r["boot"]), fmt(med(r["cold"]), rng(r["cold"])) if src == "BENCH-08" else "—",
            fmt(med(r["warm"]), rng(r["warm"])) if src == "BENCH-08" else "—", fmt(med(r["boot"]), rng(r["boot"])),
            fmt(med(r["eng"]), rng(r["eng"])) if src == "BENCH-08" else "—", ",".join(str(x) for x in sorted(r["reg"], key=str))))
        data["|".join(k)] = {kk: (sorted(vv, key=str) if isinstance(vv, set) else vv) for kk, vv in r.items()}
    return md, data


def map_table(results):
    md = ["| 창(요청) | 실행 | 섬 | 배치 | 쪽 크기 · 쪽 수 | 쪽 넘김 | map_enter_ms | fps_avg 중앙값 | frame p95 / p99 / max ms | 50 ms 끊김 | static 최대 MiB | draw calls 중앙값 | 썸네일(벤치 로드) |",
          "|---|---|---|---|---|---|---|---|---|---|---|---|---|"]
    by = {}
    for d in results:
        cs = d.get("content_stats") or {}
        if bench_of(d) != "BENCH-03" or cs.get("cycle") != "p5_worldmap":
            continue
        rid = str(d.get("run_id") or "")
        tag = rid.split("-real_use-", 1)[1] if "-real_use-" in rid else (rid.split("-headroom-", 1)[1] if "-headroom-" in rid else "")
        k = (d["_display"], "%s → %s" % (tag or "?", (d.get("settings") or {}).get("resolution")))
        by.setdefault(k, []).append(d)
    data = {}
    for k, ds in sorted(by.items()):
        cs0 = ds[0].get("content_stats") or {}
        s = [x.get("summary") or {} for x in ds]
        places = cs0.get("island_places") or []
        md.append("| %s %s | %d | %s | %s | %s · %s | %s | %s | %s | %s / %s / %s | %s | %s | %s | %s |" % (
            k[0], k[1], len(ds), cs0.get("islands"), "Compact" if cs0.get("compact") else "Regular", cs0.get("page_size"), cs0.get("pages"),
            ",".join(str((x.get("content_stats") or {}).get("page_turns")) for x in ds),
            fmt(med([(x.get("content_stats") or {}).get("map_enter_ms") for x in ds]), rng([(x.get("content_stats") or {}).get("map_enter_ms") for x in ds])),
            med([y.get("fps_avg") for y in s]), med([y.get("frame_ms_p95") for y in s]), med([y.get("frame_ms_p99") for y in s]),
            max([y.get("frame_ms_max") or 0 for y in s]), sum(int(y.get("hitches_50ms") or 0) for y in s),
            max([y.get("static_mem_peak_mib") or 0 for y in s]), med([y.get("draw_calls_med") for y in s]),
            cs0.get("thumbnails_loaded_by_bench")))
        data["|".join(k)] = {"runs": len(ds), "islands": cs0.get("islands"), "places": places, "compact": cs0.get("compact"),
                             "page_size": cs0.get("page_size"), "pages": cs0.get("pages")}
    return md, data


def reduce_runs(results):
    out = []
    for d in results:
        r = {k: v for k, v in d.items() if not k.startswith("_") and k not in DROP_KEYS}
        r["conditions_launcher"] = d.get("_cond")
        r["sha256_original"] = d["_sha256"]
        r["size_original"] = d["_size"]
        r["group"] = d["_group"]
        r["display"] = d["_display"]
        r["marks_count"] = len(d.get("marks") or [])
        out.append(r)
    return out


def main(argv):
    args = argv[1:]
    out = None
    paths = []
    i = 0
    while i < len(args):
        if args[i] == "--out":
            out = args[i + 1]
            i += 2
        else:
            paths.append(args[i])
            i += 1
    if not paths or not out:
        print("usage: p5_tables.py <session dirs…> --out DIR", file=sys.stderr)
        return 2
    os.makedirs(out, exist_ok=True)
    budgets = judge_perf.load_budgets(judge_perf.BUDGETS_FILE)
    results = load_session(paths)
    skipped = skipped_runs(paths)
    md = ["# P5 측정 정리(p5_tables.py — 표는 그대로 측정 기록에 옮긴다)", ""]
    c_md, c_data = conditions_table(results, skipped)
    md += ["## 조건(실행마다 MC-1·MC-2 — 런처 conditions.json) · 빌드", ""] + c_md + [""]
    pl, verdicts = pt01_groups(results, out, budgets)
    md += ["## PT-01 판정 줄(judge_perf.py pt01 — 묶음 × 창마다)", ""] + pl + [""]
    md += ["## PT-01 표(world_enter_ms first·cross · stage_exit_ms return — 전후 메모리 중앙값)", ""] + pt01_table(verdicts) + [""]
    s_md, s_data = stage_table(results)
    md += ["## PT-02 스테이지(가장 큰·작은 보드 · 다음 스테이지)", ""] + s_md + [""]
    f_md, f_rows = fog_table(results)
    md += ["## 안개 셰이더 첫 컴파일 끊김(D-098 — 안개 스테이지 진입)", ""] + f_md + [""]
    b_md, b_data = boot_table(results)
    md += ["## 부팅 · module_discover_ms(BENCH-08 — 제품 조립 새 ModuleService의 discover_all) · BENCH-05 냉 boot_ms", ""] + b_md + [""]
    m_md, m_data = map_table(results)
    md += ["## 월드맵(BENCH-03 — 섬 8개)", ""] + m_md + [""]
    with open(os.path.join(out, "p5_tables.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(md) + "\n")
    summary = {"format": "boko.p5_tables", "results": len(results), "conditions": c_data,
               "pt01": {k: {kk: v[kk] for kk in ("verdict", "exact", "exact_problems", "budget", "budget_over", "reps", "reps_short", "device",
                                                  "transitions", "results")} for k, v in verdicts.items()},
               "stages": s_data, "fog": f_rows, "boot": b_data, "worldmap": m_data}
    with open(os.path.join(out, "p5_summary.json"), "w", encoding="utf-8") as f:
        json.dump(summary, f, ensure_ascii=False, indent=1)
    with open(os.path.join(out, "p5_reduced.json"), "w", encoding="utf-8") as f:
        json.dump({"format": "boko.p5_reduced", "note": "frame_ms·frame_cpu_gpu·samples·marks 배열은 뺐다(원자료는 build/ — 원본 SHA-256·크기 칸)",
                   "runs": reduce_runs(results)}, f, ensure_ascii=False, indent=1)
    print("P5_TABLES: results=%d skipped=%d groups=%s out=%s" % (len(results), len(skipped), ",".join(sorted(verdicts)), os.path.basename(out.rstrip("/"))))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
