"""BoKo 벤치 결과 요약(PERFORMANCE_PLAN §1.2 지표 · §3 대표값 · §7.3 보관본) — 표준 라이브러리만, `python3 -I`.
런처(`run_bench.sh`·`run_bench.ps1`)가 만든 세션 폴더들을 읽어 실행별 지표·설정별 대표값(중앙값·최소–최대·n)·보관용 줄인 원자료·보고서 표를 만든다.
  python3 -I tools/development/summarize_bench.py <세션 묶음 폴더(아래에 runs/<stamp>/<run_id>/ 또는 <stamp>/<run_id>/)> <출력 폴더>
출력: summary.json(실행별 지표 + 설정별 대표값 + gpu_bound_sweep + 세션 조건 — 부하·Godot 수만) · runs_reduced.json(실행마다 frame_ms(0.01 ms)·
1 s CPU 표본·바깥 표본·원본 결과 파일 SHA-256) · tables.md(측정 기록에 붙이는 표). PERFORMANCE_PLAN T-5 판정 스크립트(judge_perf.py)가
아니다 — 판정(달성/미달)을 하지 않고 기록용 표만 만든다(P2-D, 2026-11-30 M4 첫 측정에 쓴 것).
"""
import csv
import hashlib
import json
import math
import os
import re
import statistics
import sys

CORES = os.cpu_count() or 10


def pct(values, p):
    v = sorted(values)
    if not v:
        return None
    k = max(1, math.ceil(p * len(v)))
    return v[k - 1]


def low1(values):
    if len(values) < 100:
        return None
    v = sorted(values, reverse=True)
    n = max(1, len(v) // 100)
    return 1000.0 / (sum(v[:n]) / n)


def stats(values):
    vals = [float(x) for x in values if x is not None]
    if not vals:
        return None
    return {"med": round(statistics.median(vals), 3), "p95": round(pct(vals, 0.95), 3), "max": round(max(vals), 3)}


def read_csv(path):
    if not os.path.exists(path):
        return []
    with open(path, newline='') as f:
        return list(csv.DictReader(f))


def outer(rows, key, t_from):
    vals = []
    for r in rows:
        try:
            t = float(r.get('t_s', 0))
            v = r.get(key, '')
            if v == '' or v is None or t < t_from:
                continue
            vals.append(float(v))
        except ValueError:
            continue
    return vals


TAG_RE = re.compile(r'^\d{8}T\d{6}Z-(BENCH-\d\d)(hub)?-r(\d+)-(real_use|headroom)(?:-(.*))?$')


def run_metrics(run_dir):
    rid = os.path.basename(run_dir)
    m = TAG_RE.match(rid)
    if not m:
        return None
    bench, hub, rep, meas, tag = m.group(1), m.group(2), int(m.group(3)), m.group(4), m.group(5) or ''
    res_json = os.path.join(run_dir, rid + '.json')
    out = {"run_id": rid, "bench": bench, "scene": "hub" if hub else ("empty" if bench == "BENCH-00" else "standin"), "rep": rep,
           "measurement": meas, "tag": tag}
    cond = {}
    if os.path.exists(os.path.join(run_dir, 'conditions.json')):
        cond = json.load(open(os.path.join(run_dir, 'conditions.json')))
    out["load_avg_1m_before"] = cond.get("load_avg_1m_before")
    out["other_godot_processes"] = cond.get("other_godot_processes")
    out["power"] = cond.get("power")
    stdout = open(os.path.join(run_dir, 'stdout.log'), errors='replace').read() if os.path.exists(os.path.join(run_dir, 'stdout.log')) else ''
    mk = re.search(r'BOKO_MARK bench_start t=(\d+)', stdout)
    out["bench_start_ms"] = int(mk.group(1)) if mk else None
    out["stdout_errors"] = len(re.findall(r'^(?:ERROR|SCRIPT ERROR)', stdout, re.M))
    if not os.path.exists(res_json):
        out["result"] = "MISSING"
        return out, None
    raw = open(res_json, 'rb').read()
    d = json.loads(raw)
    out["sha256"] = hashlib.sha256(raw).hexdigest()
    out["result"] = d.get("result")
    s = d.get("settings", {})
    out["quality"] = s.get("quality")
    out["resolution"] = s.get("resolution")
    out["render_scale"] = s.get("render_scale")
    out["vsync"] = s.get("vsync")
    out["max_fps"] = s.get("max_fps")
    out["content"] = s.get("content")
    out["quality_applied"] = s.get("quality_applied")
    dev = d.get("device", {})
    out["device"] = {k: dev.get(k) for k in ("os", "cpu", "threads", "ram_mib", "gpu", "gpu_driver", "video_api_line", "rendering_driver",
                                             "display", "os_scale_percent")}
    out["build"] = d.get("build")
    fm = [float(x) for x in d.get("frame_ms", [])]
    win = float(d.get("window_s", 30.0))
    out["frames"] = d.get("frames")
    summ = d.get("summary", {})
    out["fps_avg"] = summ.get("fps_avg")
    out["frame_ms_p50"] = pct(fm, 0.50)
    out["frame_ms_p95"] = pct(fm, 0.95)
    out["frame_ms_p99"] = pct(fm, 0.99)
    out["frame_ms_max"] = max(fm) if fm else None
    l1 = low1(fm)
    out["low1_fps"] = round(l1, 2) if l1 else None
    out["hitches_50ms"] = sum(1 for x in fm if x > 50.0)
    out["first_entry_hitch_ms"] = d.get("first_entry_hitch_ms")
    for k in ("draw_calls_med", "primitives_med", "objects_med", "static_mem_peak_mib", "video_mem_peak_mib", "texture_mem_mib",
              "buffer_mem_mib"):
        out[k] = summ.get(k)
    s1 = d.get("samples_1s", [])
    out["cpu_process_ms_1s"] = stats([x.get("cpu_process_ms_1s") for x in s1])
    out["cpu_physics_ms_1s"] = stats([x.get("cpu_physics_ms_1s") for x in s1])
    fc = d.get("frame_cpu_gpu", {})
    for k in ("cpu_script_ms", "player_ms", "vm_sim_ms", "cpu_render_ms"):
        out[k] = stats(fc.get(k, []))
    out["gpu_timer_supported"] = bool(d.get("gpu_timer_supported"))
    out["gpu_render_ms"] = stats(fc.get("gpu_render_ms", [])) if out["gpu_timer_supported"] else "미지원"
    samples = d.get("samples", [])
    out["nodes_med"] = statistics.median([x.get("nodes", 0) for x in samples]) if samples else None
    # 바깥 표본(런처): 측정 창 근처만(시작 4 s 뒤부터 — 엔진 시작 + 워밍업 3 s)
    rss = read_csv(os.path.join(run_dir, 'rss.csv'))
    rv = outer(rss, 'rss_kib', 0.0)
    out["rss_peak_mib"] = round(max(rv) / 1024.0, 1) if rv else None
    rv4 = outer(rss, 'rss_kib', 4.0)
    out["rss_med_mib"] = round(statistics.median(rv4) / 1024.0, 1) if rv4 else None
    cpu = outer(read_csv(os.path.join(run_dir, 'cpu.csv')), 'proc_cpu_pct', 4.0)
    cpu = cpu[:-1] if len(cpu) > 2 else cpu        # 마지막 표본 = 종료 직전(부분 구간)
    out["proc_cpu_pct"] = {"med": round(statistics.median(cpu), 1), "max": round(max(cpu), 1)} if cpu else None
    out["proc_cpu_pct_norm_med"] = round(statistics.median(cpu) / CORES, 1) if cpu else None
    g = outer(read_csv(os.path.join(run_dir, 'gpu_util.csv')), 'gpu_util_pct', 4.0)
    out["gpu_util_pct"] = {"med": round(statistics.median(g), 1), "max": round(max(g), 1), "scope": "system"} if g else "미측정"
    reduced = {"run_id": rid, "source_sha256": out["sha256"], "bench_id": d.get("bench_id"), "rep": d.get("rep"),
               "settings": s, "build": d.get("build"), "device": d.get("device"), "gpu_timer_supported": d.get("gpu_timer_supported"),
               "frames": d.get("frames"), "window_s": win, "first_entry_hitch_ms": d.get("first_entry_hitch_ms"),
               "frame_ms": [round(x, 2) for x in fm], "samples_1s": s1, "samples_every_10th": samples[::10],
               "frame_cpu_gpu_stats": {k: stats(v) for k, v in fc.items() if isinstance(v, list) and v and not isinstance(v[0], str)},
               "summary_on_device": summ, "result": d.get("result"), "conditions_launcher": cond,
               "outer": {"rss_kib": [[float(r['t_s']), int(r['rss_kib'])] for r in rss if r.get('rss_kib')],
                         "proc_cpu_pct": cpu, "gpu_util_pct_system": g}}
    return out, reduced


def group_key(r):
    return (r["bench"], r["scene"], r["measurement"], r.get("resolution_req"), r.get("quality"), r.get("render_scale"), r.get("phase"))


def med_range(vals):
    v = [float(x) for x in vals if x is not None and not isinstance(x, str)]
    if not v:
        return None
    return {"med": round(statistics.median(v), 3), "min": round(min(v), 3), "max": round(max(v), 3), "n": len(v),
            "spread": round((max(v) - min(v)) / statistics.median(v), 3) if statistics.median(v) else None}


def main():
    session, keep = sys.argv[1], sys.argv[2]
    runs = []
    reduced_all = {}
    base = os.path.join(session, 'runs') if os.path.isdir(os.path.join(session, 'runs')) else session
    for stamp in sorted(os.listdir(base)):
        sdir = os.path.join(base, stamp)
        if not os.path.isdir(sdir):
            continue
        for rid in sorted(os.listdir(sdir)):
            rdir = os.path.join(sdir, rid)
            if not os.path.isdir(rdir):
                continue
            got = run_metrics(rdir)
            if got is None:
                continue
            r, red = got
            tag = r["tag"]
            r["resolution_req"] = tag.split('-')[0] if tag else None
            r["phase"] = "cold" if tag.endswith('cold') else ("warm1" if tag.endswith('warm1') else "")
            runs.append(r)
            if red is not None:
                reduced_all[rid] = red
    groups = {}
    for r in runs:
        if r.get("result") != "COMPLETED":
            continue
        groups.setdefault(group_key(r), []).append(r)
    rep = []
    for k, rs in sorted(groups.items(), key=lambda kv: [str(x) for x in kv[0]]):
        e = {"bench": k[0], "scene": k[1], "measurement": k[2], "resolution_req": k[3], "quality": k[4], "render_scale": k[5],
             "phase": k[6], "n": len(rs), "resolution_actual": sorted({x["resolution"] for x in rs})}
        for f in ("fps_avg", "frame_ms_p50", "frame_ms_p95", "frame_ms_p99", "frame_ms_max", "low1_fps", "hitches_50ms",
                  "first_entry_hitch_ms", "draw_calls_med", "primitives_med", "objects_med", "static_mem_peak_mib", "video_mem_peak_mib",
                  "rss_peak_mib", "rss_med_mib", "proc_cpu_pct_norm_med", "load_avg_1m_before", "bench_start_ms", "nodes_med"):
            e[f] = med_range([x.get(f) for x in rs])
        for f in ("cpu_process_ms_1s", "cpu_physics_ms_1s", "cpu_script_ms", "player_ms", "cpu_render_ms"):
            e[f] = {s: med_range([(x.get(f) or {}).get(s) for x in rs]) for s in ("med", "p95", "max")}
        e["proc_cpu_pct"] = {s: med_range([(x.get("proc_cpu_pct") or {}).get(s) for x in rs]) for s in ("med", "max")}
        gu = [x["gpu_util_pct"] for x in rs if isinstance(x.get("gpu_util_pct"), dict)]
        e["gpu_util_pct"] = {s: med_range([x.get(s) for x in gu]) for s in ("med", "max")} if gu else "미측정"
        e["gpu_render_ms"] = "미지원" if all(x["gpu_render_ms"] == "미지원" for x in rs) else "일부 지원"
        e["quality_applied"] = rs[0].get("quality_applied")
        rep.append(e)
    # GPU 한계 판단(여유 측정 배율 스윕)
    sweep = {}
    for e in rep:
        if e["measurement"] == "headroom" and e["frame_ms_p50"] and e["scene"] == "hub" and e["resolution_req"] == "1920" \
                and e["quality"] == "low":
            sweep[str(e["render_scale"])] = e["frame_ms_p50"]["med"]
    if "1.0" in sweep and "0.5" in sweep and sweep["1.0"]:
        sweep["reduction_1_to_0.5_pct"] = round((sweep["1.0"] - sweep["0.5"]) / sweep["1.0"] * 100.0, 1)
    if "1.0" in sweep and "0.75" in sweep and sweep["1.0"]:
        sweep["reduction_1_to_0.75_pct"] = round((sweep["1.0"] - sweep["0.75"]) / sweep["1.0"] * 100.0, 1)
    os.makedirs(keep, exist_ok=True)
    device = next((r["device"] for r in runs if r.get("device")), {})
    build = next((r["build"] for r in runs if r.get("build")), {})
    cond_txt = open(os.path.join(session, 'conditions_session.txt')).read() if os.path.exists(os.path.join(session, 'conditions_session.txt')) else ''
    # 공개 저장소 — 프로세스 이름 목록은 남기지 않는다(부하·Godot 수만)
    cond_txt = "\n".join(l for l in cond_txt.splitlines() if l.startswith(("==", "load", "godot_processes")))
    summary = {"format": "boko.p2_m4_summary", "device": device, "build": build, "cores": CORES, "runs": runs, "configs": rep,
               "gpu_bound_sweep": sweep, "session_conditions": cond_txt}
    with open(os.path.join(keep, 'summary.json'), 'w', encoding='utf-8') as f:
        json.dump(summary, f, ensure_ascii=False, indent=1)
    with open(os.path.join(keep, 'runs_reduced.json'), 'w', encoding='utf-8') as f:
        json.dump(reduced_all, f, ensure_ascii=False, separators=(',', ':'))
    with open(os.path.join(keep, 'tables.md'), 'w', encoding='utf-8') as f:
        f.write(tables(summary))
    print("runs", len(runs), "completed", sum(1 for r in runs if r.get("result") == "COMPLETED"), "configs", len(rep))
    print("sweep", sweep)


def tables(d):
    """summary → 보고서 표(마크다운 문자열)"""
    out = []

    def _p(*args):
        out.append(" ".join(str(x) for x in args))
    cfg = d["configs"]


    def mr(x, nd=1):
        if not x:
            return "—"
        f = "%." + str(nd) + "f"
        return (f % x["med"]) + " (" + (f % x["min"]) + "–" + (f % x["max"]) + ", " + str(x["n"]) + ")"


    def m(x, nd=1):
        if not x:
            return "—"
        return ("%." + str(nd) + "f") % x["med"]


    def tri(x, nd=2):
        # {"med": mr, "p95": mr, "max": mr} → "med / p95 / max" (각 = 실행들의 중앙값)
        if not x or not x.get("med"):
            return "—"
        return " / ".join(m(x[k], nd) for k in ("med", "p95", "max"))


    SCENE = {"hub": "BENCH-02 허브(실제 장면)", "standin": None, "empty": "BENCH-00 빈 장면"}


    def name(e):
        if e["scene"] == "hub":
            return "BENCH-02 허브(실제)"
        if e["bench"] == "BENCH-01":
            return "BENCH-01 퍼즐(대리)"
        if e["bench"] == "BENCH-02":
            return "BENCH-02 허브(대리)"
        return "BENCH-00 빈 장면"


    rows = [e for e in cfg if e["measurement"] == "real_use" and not e["phase"]]
    order = {"BENCH-02 허브(실제)": 0, "BENCH-02 허브(대리)": 1, "BENCH-01 퍼즐(대리)": 2, "BENCH-00 빈 장면": 3}
    qorder = {"low": 0, "medium": 1, "high": 2}
    rows.sort(key=lambda e: (order[name(e)], -int(e["resolution_req"] or 0), qorder.get(e["quality"], 9)))

    _p("### 프레임·draw call·메모리 (실사용 측정 — vsync 켬, max_fps 60, 창 모드; 값 = 중앙값 (최소–최대, n))\n")
    _p("| 장면 | 창(요청 → 실제) | 품질 | fps_avg | frame_ms p50 / p95 / p99 | low1_fps | 50 ms 넘는 프레임 | draw call | primitives | 정적 메모리 최대 MiB | RSS 최대 MiB |")
    _p("|---|---|---|---|---|---|---|---|---|---|---|")
    for e in rows:
        _p("| %s | %s → %s | %s | %s | %s / %s / %s | %s | %s | %s | %s | %s | %s |" % (
            name(e), e["resolution_req"], ",".join(e["resolution_actual"]), e["quality"], mr(e["fps_avg"]),
            m(e["frame_ms_p50"]), m(e["frame_ms_p95"]), m(e["frame_ms_p99"]), mr(e["low1_fps"]), m(e["hitches_50ms"], 0),
            m(e["draw_calls_med"], 0), m(e["primitives_med"], 0), m(e["static_mem_peak_mib"]), mr(e["rss_peak_mib"])))

    _p("\n### CPU/GPU 사용량 (실사용 측정; ms = 실행별 중앙값 / p95 / 최대의 중앙값)\n")
    _p("| 장면 | 창 | 품질 | cpu_process_ms_1s | cpu_physics_ms_1s | cpu_script_ms (player) | cpu_render_ms | gpu_render_ms | proc_cpu_pct 중앙값 (norm ÷%d) | gpu_util_pct (system) 중앙값 / 최대 |" % d["cores"])
    _p("|---|---|---|---|---|---|---|---|---|---|")
    for e in rows:
        gu = e["gpu_util_pct"]
        gu_s = "미측정" if gu == "미측정" else "%s / %s" % (m(gu["med"]), m(gu["max"]))
        _p("| %s | %s | %s | %s | %s | %s (%s) | %s | %s | %s (%s) | %s |" % (
            name(e), e["resolution_req"], e["quality"], tri(e["cpu_process_ms_1s"]), tri(e["cpu_physics_ms_1s"]),
            tri(e["cpu_script_ms"]), tri(e["player_ms"], 3), tri(e["cpu_render_ms"]), e["gpu_render_ms"],
            m(e["proc_cpu_pct"]["med"]), m(e["proc_cpu_pct_norm_med"]), gu_s))

    _p("\n### 냉시작 / 온시작 (BENCH-02 허브 실제 장면, 1920 요청 창, low)\n")
    _p("| 구분 | n | 엔진 시작 → 장면 시작(bench_start, ms) | 첫 진입 끊김 first_entry_hitch_ms | fps_avg | frame_ms p99 |")
    _p("|---|---|---|---|---|---|")
    for e in cfg:
        if e["scene"] == "hub" and e["measurement"] == "real_use" and e["resolution_req"] == "1920" and e["quality"] == "low":
            label = {"cold": "냉시작(새 사용자 폴더 — 셰이더 캐시 없음)", "warm1": "온시작(바로 다음 실행)", "": "온시작(행렬 실행들)"}[e["phase"]]
            _p("| %s | %d | %s | %s | %s | %s |" % (label, e["n"], mr(e["bench_start_ms"], 0), mr(e["first_entry_hitch_ms"]),
                                                    mr(e["fps_avg"]), m(e["frame_ms_p99"])))

    _p("\n### 여유 측정(vsync 끔·상한 없음 — 장면 비용; 값 = 중앙값 (최소–최대, n))\n")
    _p("| 장면 | 창 | 품질 | render_scale | fps_avg | frame_ms p50 / p95 / p99 | cpu_process_ms_1s | cpu_render_ms | cpu_script_ms (player) | proc_cpu_pct 중앙값 (norm) | gpu_util_pct 중앙값 / 최대 | draw call |")
    _p("|---|---|---|---|---|---|---|---|---|---|---|---|")
    hr = [e for e in cfg if e["measurement"] == "headroom"]
    hr.sort(key=lambda e: (order[name(e)], -int(e["resolution_req"] or 0), qorder.get(e["quality"], 9), -float(e["render_scale"] or 0)))
    for e in hr:
        gu = e["gpu_util_pct"]
        gu_s = "미측정" if gu == "미측정" else "%s / %s" % (m(gu["med"]), m(gu["max"]))
        _p("| %s | %s | %s | %s | %s | %s / %s / %s | %s | %s | %s (%s) | %s (%s) | %s | %s |" % (
            name(e), e["resolution_req"], e["quality"], e["render_scale"], mr(e["fps_avg"]), m(e["frame_ms_p50"], 2),
            m(e["frame_ms_p95"], 2), m(e["frame_ms_p99"], 2), tri(e["cpu_process_ms_1s"]), tri(e["cpu_render_ms"]),
            tri(e["cpu_script_ms"]), tri(e["player_ms"], 3), m(e["proc_cpu_pct"]["med"]), m(e["proc_cpu_pct_norm_med"]), gu_s,
            m(e["draw_calls_med"], 0)))
    _p("\ngpu_bound_sweep:", json.dumps(d["gpu_bound_sweep"], ensure_ascii=False))
    spread = [(name(e), e["resolution_req"], e["quality"], e["fps_avg"]["spread"]) for e in rows if e["fps_avg"] and e["fps_avg"].get("spread") is not None and e["fps_avg"]["spread"] > 0.15]
    _p("\n편차 초과(fps_avg (최대−최소)/중앙값 > 15 %):", spread if spread else "없음")
    loads = [r["load_avg_1m_before"] for r in d["runs"] if r.get("load_avg_1m_before") is not None]
    _p("\nload_avg_1m_before: 최소 %.2f · 중앙값 %.2f · 최대 %.2f (n=%d) · 다른 Godot 프로세스 최대 %s" % (
        min(loads), sorted(loads)[len(loads) // 2], max(loads), len(loads), max(r.get("other_godot_processes") or 0 for r in d["runs"])))
    _p("결과: ", {k: sum(1 for r in d["runs"] if r.get("result") == k) for k in set(r.get("result") for r in d["runs"])})
    _p("stdout ERROR 줄 합:", sum(r.get("stdout_errors") or 0 for r in d["runs"]))
    _p("device:", json.dumps(d["device"], ensure_ascii=False))
    _p("build:", json.dumps(d["build"], ensure_ascii=False))
    return "\n".join(out) + "\n"


if __name__ == '__main__':
    main()
