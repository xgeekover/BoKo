#!/usr/bin/env python3
"""P7-M 같은 시각 전후 A/B 표 — tools/performance/p7m_ab.sh 결과 폴더(before_<c7>/ · after_<c7>/)를 맞대어 본다. 표준 라이브러리만, `python3 -I`.

판정 스크립트가 아니다(M4 = 기준 기기 아님 — 같은 기기 · 같은 시각 상대 비교, PERFORMANCE_PLAN §3.2 "회귀 비교는 같은 시각 A/B로").
  ① 여유 측정(headroom) 설정마다: 측정 창 frame_ms p50 · p95(최근접 순위 — §1.2) · 1 % low(frame_ms에서 — 100틀 미만이면 없음) · fps_avg(결과 summary) ·
     draw call 중앙값 · RSS 최대 · footprint 최대(rss.csv). 빌드마다 실행 중앙값 (최소–최대, n) · 차 % = (후 − 전) / 전 ·
     편차 = (최대 − 최소) / 중앙값 — fps_avg 15 % · RSS 10 %(§3.2) 안인지.
  ② P6 부분(BENCH-05 `p6_ui` · `p6_status`): 구간마다 덮개 밖 최대 틀(실행마다 값의 중앙값) · 50 ms 넘는 틀 수 합 — p6_tables.py와 같은 셈.
  ③ BENCH-08 냉 · 온: content_stats boot_ms(셸 부팅 — 벤치 시계) · engine_ms_at_menu(엔진 시작 → 메뉴 입력 가능) · discover_cold.ms.
  ④ (P7-M 2차) BENCH-05 네 월드 전환(`transition_<world>` — p7m_ab.sh --only …,transition): 결과 transitions[]를 지표 · 월드 · 진입 · 스테이지마다 묶어
     ms 중앙값 (최소–최대, n) · 틀 수(frames) 중앙값 · 전환 중 최대 틀 · 덮개 밖 > 100 ms 틀 수 합(slow_frames_uncovered — judge_perf.py pt01과 같은 칸).
  (P7-M 2차) ② 표에 > 100 ms 표본 수 — status는 열기 · 닫기 한 번(구간 하나)마다, ui는 실행마다 그 구간 최대가 100을 넘은 수(PERFORMANCE_PLAN §5.8 문턱).
실행 유효 = 결과 COMPLETED · MC-1 맞음 · MC-2 맞음(load_control_failed 아님) · 창이 그린 틀 ≥ 90 %(frames_drawn — 화면 잠김 막이) ·
  퍼즐은 카드 상태가 요청과 같음(content_stats.card_open_at_ready). 무효 실행은 중앙값에서 빼고 까닭과 함께 센다(실패를 지우지 않는다).
사용: python3 -I tools/performance/p7m_ab_table.py <A/B 결과 폴더> --out <폴더>
출력: <out>/ab_table.md · ab_table.json(format boko.p7m_ab_table) · 표준 출력 마지막 줄 `P7M_AB: runs=<n> valid=<v> invalid=<i> rows=<r>`.
경로는 결과 폴더 기준 상대만 쓴다.
"""
import hashlib
import json
import math
import os
import re
import statistics
import sys

RUN_RE = re.compile(r"^\d{8}T\d{6}Z-(BENCH-\d\d)([A-Za-z0-9_]*)-r(\d+)-(real_use|headroom)-(.+)$")
FPS_SPREAD = 15.0
RSS_SPREAD = 10.0
HITCH = 50.0
HITCH_100 = 100.0


def med(v):
    v = [float(x) for x in v if isinstance(x, (int, float))]
    return statistics.median(v) if v else None


def rnd(x, n=2):
    return None if x is None else round(x, n)


def pctile(sorted_v, p):
    if not sorted_v:
        return None
    k = max(1, int(math.ceil(p * len(sorted_v))))
    return sorted_v[k - 1]


def low1(frames):
    if len(frames) < 100:
        return None
    s = sorted(frames, reverse=True)
    k = max(1, int(math.ceil(len(s) * 0.01)))
    m = sum(s[:k]) / k
    return 1000.0 / m if m > 0 else None


def read_json(path):
    try:
        with open(path, "rb") as f:
            raw = f.read()
        return json.loads(raw.decode("utf-8")), hashlib.sha256(raw).hexdigest(), len(raw)
    except (OSError, ValueError):
        return None, None, 0


def rss_peaks(path):
    rss, fp = [], []
    try:
        with open(path, encoding="utf-8") as f:
            head = f.readline().strip().split(",")
            ir = head.index("rss_kib") if "rss_kib" in head else 1
            ifp = head.index("footprint_kib") if "footprint_kib" in head else None
            for line in f:
                c = line.strip().split(",")
                if len(c) > ir and c[ir]:
                    rss.append(float(c[ir]) / 1024.0)
                if ifp is not None and len(c) > ifp and c[ifp]:
                    fp.append(float(c[ifp]) / 1024.0)
    except (OSError, ValueError):
        pass
    return (max(rss) if rss else None), (max(fp) if fp else None)


def summarize_segment(frames, covered):
    o = [float(f) for i, f in enumerate(frames) if not (i < len(covered) and int(covered[i]) != 0)]
    o.sort()
    return {"max": o[-1] if o else None, "over_50": sum(1 for x in o if x > HITCH), "n": len(o)}


def load_side(root, side_dir):
    runs = []
    base = os.path.join(root, side_dir)
    for dp, dn, fn in os.walk(base):
        dn.sort()
        name = os.path.basename(dp)
        m = RUN_RE.match(name)
        if not m:
            continue
        rec = {"side": side_dir, "run": name, "rel": os.path.relpath(dp, root), "bench": m.group(1), "kind": m.group(2), "rep": int(m.group(3)),
               "meas": m.group(4), "tag": m.group(5), "status": "MISSING", "invalid": []}
        cond, _, _ = read_json(os.path.join(dp, "conditions.json"))
        cond = cond or {}
        rec["cpu_pct"] = cond.get("cpu_load_pct_10s_before")
        rec["mc_waited_s"] = cond.get("mc_waited_s")
        rec["mc1_ok"] = cond.get("mc1_ok")
        rec["load_failed"] = cond.get("load_control_failed")
        if os.path.isfile(os.path.join(dp, "skipped.json")):
            rec["status"] = "SKIPPED"
        if os.path.isfile(os.path.join(dp, "timeout.json")):
            rec["status"] = "TIMEOUT"
        d, sha, size = read_json(os.path.join(dp, name + ".json"))
        rec["rss_peak_mib"], rec["fp_peak_mib"] = rss_peaks(os.path.join(dp, "rss.csv"))
        if isinstance(d, dict) and d.get("format") == "boko.perf_result":
            rec["sha256"], rec["size"] = sha, size
            if rec["status"] == "MISSING":
                rec["status"] = str(d.get("result", "UNKNOWN"))
            b = d.get("build") or {}
            rec["commit"] = b.get("git_commit")
            rec["dirty"] = b.get("git_dirty")
            rec["display"] = (d.get("device") or {}).get("display")
            st = d.get("settings") or {}
            rec["resolution"] = st.get("resolution")
            rec["render_scale"] = st.get("render_scale")
            sm = d.get("summary") or {}
            fr = [float(x) for x in (d.get("frame_ms") or []) if isinstance(x, (int, float))]
            s = sorted(fr)
            rec["frames"] = d.get("frames")
            rec["frames_drawn"] = d.get("frames_drawn")
            rec["p50"] = pctile(s, 0.50)
            rec["p95"] = pctile(s, 0.95)
            rec["low1"] = low1(fr)
            rec["fps_avg"] = sm.get("fps_avg")
            rec["draw_calls"] = sm.get("draw_calls_med")
            cs = d.get("content_stats") or {}
            rec["card"] = cs.get("card")
            rec["card_open_at_ready"] = cs.get("card_open_at_ready")
            rec["boot_ms"] = cs.get("boot_ms")
            rec["engine_ms_at_menu"] = cs.get("engine_ms_at_menu")
            dc = cs.get("discover_cold")
            rec["discover_cold_ms"] = dc.get("ms") if isinstance(dc, dict) else None
            rec["failed"] = cs.get("failed") or ""
            segs = []
            for sg in cs.get("segments") or []:
                sm2 = summarize_segment(sg.get("frames_ms") or [], sg.get("covered") or [])
                segs.append({"name": sg.get("name"), "cat": sg.get("cat"), "max": sm2["max"], "over_50": sm2["over_50"]})
            rec["segments"] = segs
            trs = []
            for t in d.get("transitions") if isinstance(d.get("transitions"), list) else []:   # 결과 최상위 transitions[] (content_stats 칸은 수)
                if not isinstance(t, dict):
                    continue
                trs.append({"metric": t.get("metric"), "world": t.get("world"), "entry": t.get("entry"), "stage": t.get("stage") or "-",
                            "ms": t.get("ms"), "frames": t.get("frames"), "max_frame_ms": t.get("max_frame_ms"),
                            "uncovered": t.get("slow_frames_uncovered"), "ok": t.get("ok")})
            rec["transitions"] = trs
        # 유효성
        if rec["status"] != "COMPLETED":
            rec["invalid"].append("status=" + rec["status"])
        if rec.get("mc1_ok") is False:
            rec["invalid"].append("mc1")
        if rec.get("load_failed") is True:
            rec["invalid"].append("load_control_failed")
        fdr, frs = rec.get("frames_drawn"), rec.get("frames")
        if isinstance(fdr, (int, float)) and isinstance(frs, (int, float)) and frs > 0 and fdr * 10 < frs * 9:
            rec["invalid"].append("drawn_short")
        if rec["kind"].startswith("puzzle") and rec["status"] == "COMPLETED":
            want_open = not rec["kind"].endswith("_closed")
            if rec.get("card_open_at_ready") is not None and bool(rec["card_open_at_ready"]) != want_open:
                rec["invalid"].append("card_mismatch")
        runs.append(rec)
    return runs


def stat(vals):
    v = [float(x) for x in vals if isinstance(x, (int, float))]
    if not v:
        return {"med": None, "min": None, "max": None, "n": 0, "spread_pct": None}
    m = statistics.median(v)
    return {"med": m, "min": min(v), "max": max(v), "n": len(v), "spread_pct": ((max(v) - min(v)) / m * 100.0) if m else None}


def diff_pct(a, b):
    if a in (None, 0) or b is None:
        return None
    return (b - a) / abs(a) * 100.0


def fmt_stat(s, n=2):
    if s["med"] is None:
        return "—"
    return "%s (%s–%s, %d)" % (rnd(s["med"], n), rnd(s["min"], n), rnd(s["max"], n), s["n"])


def fmt_pct(p):
    return "—" if p is None else ("%+.1f %%" % p)


GROUP_OF = {"BENCH-01": "headroom", "BENCH-02": "headroom", "BENCH-04": "headroom", "BENCH-05": "p6", "BENCH-08": "boot"}


def group_of(bench, kind):
    if bench == "BENCH-05" and kind.startswith("transition"):
        return "transition"
    return GROUP_OF.get(bench, "other")
NAME = {"puzzleA_run": "BENCH-01 퍼즐 A 실행 중 · 카드 열림", "puzzleA_run_closed": "BENCH-01 퍼즐 A 실행 중 · 카드 닫힘",
        "hub_robo_factory": "BENCH-02 실제 월드 허브 robo_factory", "menu": "BENCH-04 메인 메뉴", "p6_ui": "BENCH-05 P6 ui", "p6_status": "BENCH-05 P6 status",
        "boot_real": "BENCH-08 부팅"}


def main(argv):
    if len(argv) < 3 or "--out" not in argv:
        print("usage: p7m_ab_table.py <A/B folder> --out <dir>", file=sys.stderr)
        return 2
    root = os.path.abspath(argv[0])
    out = argv[argv.index("--out") + 1]
    sides = sorted(d for d in os.listdir(root) if os.path.isdir(os.path.join(root, d)) and re.match(r"^(before|after)_[0-9a-f]{7}$", d))
    before = [s for s in sides if s.startswith("before_")]
    after = [s for s in sides if s.startswith("after_")]
    if len(before) != 1 or len(after) != 1:
        print("need exactly one before_<c7> and one after_<c7> folder", file=sys.stderr)
        return 2
    B, A = before[0], after[0]
    runs = load_side(root, B) + load_side(root, A)
    by = {}
    for r in runs:
        key = (group_of(r["bench"], r["kind"]), r["bench"] + r["kind"], r["meas"], r["tag"])
        by.setdefault(key, {B: [], A: []}).setdefault(r["side"], []).append(r)
    md = ["# P7-M 같은 시각 전후 A/B (p7m_ab_table.py — 실측 M4, 기준 기기 아님 · 같은 기기 상대 비교)", "",
          "- 전 = `%s` · 후 = `%s` · 실행 %d · 유효 %d · 무효 %d" % (B, A, len(runs), sum(1 for r in runs if not r["invalid"]), sum(1 for r in runs if r["invalid"])), ""]
    rows = []
    # 조건
    md += ["## 조건(실행마다 — 런처 conditions.json · 결과 build · device.display)", "",
           "| 쪽 | 실행 | COMPLETED | MC-1 맞음 | MC-2 맞음 | CPU 10 s % 중앙값 (최소–최대) | 기다림 s 최대 | 커밋(dirty) | 화면 | 무효(까닭) |", "|---|---|---|---|---|---|---|---|---|---|"]
    for sd in (B, A):
        rs = [r for r in runs if r["side"] == sd]
        cpu = stat([r.get("cpu_pct") for r in rs])
        commits = sorted({"%s(%s)" % (r.get("commit"), r.get("dirty")) for r in rs if r.get("commit")})
        disp = sorted({str(r.get("display")) for r in rs if r.get("display")})
        inv = {}
        for r in rs:
            for x in r["invalid"]:
                inv[x] = inv.get(x, 0) + 1
        md.append("| %s | %d | %d | %d | %d | %s | %s | %s | %s | %s |" % (
            sd, len(rs), sum(1 for r in rs if r["status"] == "COMPLETED"), sum(1 for r in rs if r.get("mc1_ok") is True),
            sum(1 for r in rs if r.get("load_failed") is False), fmt_stat(cpu, 0),
            max([r.get("mc_waited_s") or 0 for r in rs], default=0), " · ".join(commits), " · ".join(disp),
            " · ".join("%s %d" % kv for kv in sorted(inv.items())) or "없음"))
    md.append("")
    # ① 여유 측정
    md += ["## ① 여유 측정(vsync 끔 · 전체 화면 · low · 품질 기본 배율) — 전 → 후", "",
           "| 장면 | 지표 | 전 중앙값 (최소–최대, n) | 후 중앙값 (최소–최대, n) | 차(후−전)/전 | 편차 안(§3.2 fps 15 % · RSS 10 %) |", "|---|---|---|---|---|---|"]
    for key in sorted(k for k in by if k[0] == "headroom"):
        g = by[key]
        vb = [r for r in g.get(B, []) if not r["invalid"]]
        va = [r for r in g.get(A, []) if not r["invalid"]]
        kind = key[1][len("BENCH-0x"):]
        title = NAME.get(kind, key[1])
        fb, fa = stat([r.get("fps_avg") for r in vb]), stat([r.get("fps_avg") for r in va])
        rb, ra = stat([r.get("rss_peak_mib") for r in vb]), stat([r.get("rss_peak_mib") for r in va])
        ok_spread = all(s["spread_pct"] is not None and s["spread_pct"] <= FPS_SPREAD for s in (fb, fa)) and \
            all(s["spread_pct"] is not None and s["spread_pct"] <= RSS_SPREAD for s in (rb, ra))
        sp = "예" if ok_spread else "아니오"
        sp_note = "%s (fps %.1f / %.1f %% · RSS %.1f / %.1f %%)" % (sp, fb["spread_pct"] or 0, fa["spread_pct"] or 0, rb["spread_pct"] or 0, ra["spread_pct"] or 0) \
            if fb["n"] and fa["n"] else "— (유효 실행 없음)"
        for metric, label, nd in (("p50", "frame_ms p50", 2), ("p95", "frame_ms p95", 2), ("low1", "1 % low FPS", 1), ("fps_avg", "fps_avg", 1),
                                  ("draw_calls", "draw call 중앙값", 0), ("rss_peak_mib", "RSS 최대 MiB", 1), ("fp_peak_mib", "footprint 최대 MiB", 1)):
            sb, sa = stat([r.get(metric) for r in vb]), stat([r.get(metric) for r in va])
            dp = diff_pct(sb["med"], sa["med"])
            rows.append({"group": "headroom", "scene": key[1], "measurement": key[2], "tag": key[3], "metric": metric, "before": sb, "after": sa,
                         "diff_pct": dp, "spread_ok": ok_spread, "invalid_before": len(g.get(B, [])) - len(vb), "invalid_after": len(g.get(A, [])) - len(va)})
            md.append("| %s | %s | %s | %s | %s | %s |" % (title, label, fmt_stat(sb, nd), fmt_stat(sa, nd), fmt_pct(dp), sp_note if metric == "p50" else ""))
    md.append("")
    # ② P6
    md += ["## ② BENCH-05 P6 부분(실사용 · 창) — 구간 덮개 밖 최대 틀 ms(실행마다 값의 중앙값) · 50 ms 넘는 틀 수 합", "",
           "| 부분 | 구간 | 전 최대 ms 중앙값 (최소–최대, n) | 후 최대 ms 중앙값 (최소–최대, n) | 차 | 전 > 50 합 | 후 > 50 합 | 전 > 100 표본 | 후 > 100 표본 |",
           "|---|---|---|---|---|---|---|---|---|"]
    for key in sorted(k for k in by if k[0] == "p6"):
        g = by[key]
        part = key[1].split("p6_", 1)[-1]
        seg_b, seg_a, order = {}, {}, []
        for sd, acc in ((B, seg_b), (A, seg_a)):
            for r in g.get(sd, []):
                if r["invalid"]:
                    continue
                per = {}
                for sg in r.get("segments") or []:
                    nm = sg["name"]
                    if part == "status":   # 열기 · 닫기 구간을 바탕마다 묶는다(10번)
                        m2 = re.match(r"^(status_(?:map|hub)_(?:open|close))_", str(nm))
                        nm = m2.group(1) if m2 else nm
                    if nm not in order:
                        order.append(nm)
                    p = per.setdefault(nm, {"max": [], "over_50": 0})
                    if sg["max"] is not None:
                        p["max"].append(sg["max"])
                    p["over_50"] += sg["over_50"]
                for nm, p in per.items():
                    a2 = acc.setdefault(nm, {"max": [], "over_50": 0})
                    if part == "status":
                        a2["max"].extend(p["max"])
                    elif p["max"]:
                        a2["max"].append(max(p["max"]))
                    a2["over_50"] += p["over_50"]
        for nm in order:
            sb = stat((seg_b.get(nm) or {}).get("max", []))
            sa = stat((seg_a.get(nm) or {}).get("max", []))
            dp = diff_pct(sb["med"], sa["med"])
            ob, oa = (seg_b.get(nm) or {}).get("over_50", 0), (seg_a.get(nm) or {}).get("over_50", 0)
            hb = sum(1 for x in (seg_b.get(nm) or {}).get("max", []) if x > HITCH_100)
            ha = sum(1 for x in (seg_a.get(nm) or {}).get("max", []) if x > HITCH_100)
            rows.append({"group": "p6", "scene": key[1], "tag": key[3], "segment": nm, "metric": "open_max_ms", "before": sb, "after": sa, "diff_pct": dp,
                         "over_50_before": ob, "over_50_after": oa, "over_100_samples_before": hb, "over_100_samples_after": ha})
            md.append("| %s | %s | %s | %s | %s | %d | %d | %d/%d | %d/%d |" % (part, nm, fmt_stat(sb, 1), fmt_stat(sa, 1), fmt_pct(dp), ob, oa,
                                                                         hb, sb["n"], ha, sa["n"]))
    md.append("")
    md.append("- status 구간 = 바탕(월드맵 · 허브)마다 열기 10번 · 닫기 10번을 묶어 구간마다 최대 틀(실행 × 10개 표본)의 중앙값. ui 구간 = 실행마다 그 구간 최대의 중앙값.")
    md.append("- > 100 표본 = 그 표본(status = 열기 · 닫기 한 번, ui = 실행 하나)의 덮개 밖 최대 틀이 100 ms를 넘은 수 / 표본 수(§5.8).")
    md.append("")
    # ④ BENCH-05 전환
    tkeys = sorted(k for k in by if k[0] == "transition")
    if tkeys:
        md += ["## ④ BENCH-05 네 월드 전환(실사용 · 전체 화면 · low) — 결과 transitions[] · 전 → 후", "",
               "| 지표 | 월드 | 진입 | 스테이지 | 전 ms 중앙값 (최소–최대, n) | 후 ms 중앙값 (최소–최대, n) | 차 | 전 · 후 틀 수 중앙값 | 전 · 후 전환 중 최대 틀 ms | 전 · 후 덮개 밖 > 100 합 | 실패(ok 아님) 전 · 후 |",
               "|---|---|---|---|---|---|---|---|---|---|---|"]
        tb, ta = {}, {}
        for key in tkeys:
            g = by[key]
            for sd, acc in ((B, tb), (A, ta)):
                for r in g.get(sd, []):
                    if r["invalid"]:
                        continue
                    for t in r.get("transitions") or []:
                        k2 = (str(t.get("metric")), str(t.get("world")), str(t.get("entry")), str(t.get("stage")))
                        a2 = acc.setdefault(k2, {"ms": [], "frames": [], "maxf": [], "unc": 0, "unc_unknown": 0, "fail": 0})
                        if t.get("ok") is True and isinstance(t.get("ms"), (int, float)):
                            a2["ms"].append(t["ms"])
                        else:
                            a2["fail"] += 1
                        if isinstance(t.get("frames"), (int, float)):
                            a2["frames"].append(t["frames"])
                        if isinstance(t.get("max_frame_ms"), (int, float)):
                            a2["maxf"].append(t["max_frame_ms"])
                        if isinstance(t.get("uncovered"), (int, float)):
                            a2["unc"] += int(t["uncovered"])
                        else:
                            a2["unc_unknown"] += 1
        for k2 in sorted(set(tb) | set(ta)):
            xb, xa = tb.get(k2) or {}, ta.get(k2) or {}
            sb, sa = stat(xb.get("ms", [])), stat(xa.get("ms", []))
            fb, fa = stat(xb.get("frames", [])), stat(xa.get("frames", []))
            dp = diff_pct(sb["med"], sa["med"])
            mb, ma = max(xb.get("maxf") or [0]), max(xa.get("maxf") or [0])
            rows.append({"group": "transition", "metric": k2[0], "world": k2[1], "entry": k2[2], "stage": k2[3], "before": sb, "after": sa, "diff_pct": dp,
                         "frames_before": fb, "frames_after": fa, "max_frame_ms_before": mb, "max_frame_ms_after": ma,
                         "uncovered_over_100_before": xb.get("unc", 0), "uncovered_over_100_after": xa.get("unc", 0),
                         "uncovered_unknown_before": xb.get("unc_unknown", 0), "uncovered_unknown_after": xa.get("unc_unknown", 0),
                         "failed_before": xb.get("fail", 0), "failed_after": xa.get("fail", 0)})
            unk = ""
            if xb.get("unc_unknown") or xa.get("unc_unknown"):
                unk = " (모름 %d · %d)" % (xb.get("unc_unknown", 0), xa.get("unc_unknown", 0))
            md.append("| %s | %s | %s | %s | %s | %s | %s | %s · %s | %.1f · %.1f | %d · %d%s | %d · %d |" % (
                k2[0], k2[1], k2[2], k2[3], fmt_stat(sb, 1), fmt_stat(sa, 1), fmt_pct(dp), rnd(fb["med"], 1), rnd(fa["med"], 1), mb, ma,
                xb.get("unc", 0), xa.get("unc", 0), unk, xb.get("fail", 0), xa.get("fail", 0)))
        md.append("")
        md.append("- 유효 실행의 transitions[]만. 틀 수 = 요청 → 상호작용 가능까지 센 틀(실사용 vsync — 틀 길이는 화면 주사율에 매인다, PERFORMANCE_PLAN §3.2).")
        md.append("")
    # ③ BENCH-08
    md += ["## ③ BENCH-08 부팅(냉 = 새 사용자 폴더 · 온 = 바로 다음) — 전 → 후", "",
           "| 냉/온 | 지표 | 전 중앙값 (최소–최대, n) | 후 중앙값 (최소–최대, n) | 차(후−전)/전 |", "|---|---|---|---|---|"]
    for key in sorted(k for k in by if k[0] == "boot"):
        g = by[key]
        cw = "냉" if key[3].endswith("cold") else "온"
        vb = [r for r in g.get(B, []) if not r["invalid"]]
        va = [r for r in g.get(A, []) if not r["invalid"]]
        for metric, label in (("engine_ms_at_menu", "engine_ms_at_menu(엔진 시작 → 메뉴 입력)"), ("boot_ms", "boot_ms(셸 부팅)"),
                              ("discover_cold_ms", "discover_cold ms"), ("rss_peak_mib", "RSS 최대 MiB"), ("fp_peak_mib", "footprint 최대 MiB")):
            sb, sa = stat([r.get(metric) for r in vb]), stat([r.get(metric) for r in va])
            dp = diff_pct(sb["med"], sa["med"])
            rows.append({"group": "boot", "scene": key[1], "tag": key[3], "metric": metric, "before": sb, "after": sa, "diff_pct": dp})
            md.append("| %s | %s | %s | %s | %s |" % (cw, label, fmt_stat(sb, 1), fmt_stat(sa, 1), fmt_pct(dp)))
    md.append("")
    # 무효 실행
    inv = [r for r in runs if r["invalid"]]
    md += ["## 무효 실행(중앙값에서 뺌 — 지우지 않음)", ""]
    if inv:
        md += ["| 쪽 | 실행 | 까닭 |", "|---|---|---|"]
        for r in inv:
            md.append("| %s | %s | %s |" % (r["side"], r["run"], " · ".join(r["invalid"]) + ((" · " + r["failed"]) if r.get("failed") else "")))
    else:
        md.append("- 없음")
    md.append("")
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(out, "ab_table.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(md) + "\n")
    slim = [{k: v for k, v in r.items() if k not in ("segments", "transitions")} for r in runs]
    with open(os.path.join(out, "ab_table.json"), "w", encoding="utf-8") as f:
        json.dump({"format": "boko.p7m_ab_table", "schema_version": 1, "before": B, "after": A, "fps_spread_pct": FPS_SPREAD, "rss_spread_pct": RSS_SPREAD,
                   "rows": rows, "runs": slim}, f, ensure_ascii=False, indent=1, sort_keys=True)
    print("P7M_AB: runs=%d valid=%d invalid=%d rows=%d" % (len(runs), sum(1 for r in runs if not r["invalid"]), len(inv), len(rows)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
