"""BoKo P6 측정 정리(P6-M — PHASE6_STEP4_BRIEF 1~3 · REQ-UI-016 · ADR-0024 · OD-10 · PERFORMANCE_PLAN §3 · §5.8) — 표준 라이브러리만, `python3 -I`.
런처 계획 p6(tests/performance/launcher/run_matrix.sh --plan p6)의 세션 폴더를 읽어:
  ① UI-016 틀 표(`p6_ui` — 창 크기 × 구간): 실행마다 구간 요약(bench_p6.gd의 summarize와 같은 셈 — 덮개 밖/안 따로)을 다시 세고, 구간마다
     5회의 최대 · p99 중앙값(최소–최대) · 33.3 ms 넘는 틀 수 합 · 50 ms 넘는 틀 수 합(덮개 밖) + 덮개 안 틀 수 · 최대
  ② 보코 상태 표(`p6_status` — 창 × 월드맵/허브): 열기 전 → 열림 → 닫힘 검사점(static · RSS · resource_count · node_count · object_count ·
     SubViewport 수)과 처음 값으로 돌아왔나(L-6 resource_count ±2 — PERFORMANCE_PLAN PT-05), 미리보기 뷰포트·리그 해제 수, 열린 동안 틀
  ③ 음악 표(`p6_music`): 곡마다 차가운 첫 로드 전후 · 월드마다 허브/퍼즐/월드맵 검사점 · 한 바퀴·두 바퀴 끝의 처음 대비 차 · 곡 자원(캐시 ·
     Core 범위 · 압축 패킷 바이트) · 곡 바뀜 신호 뒤 0.5 s 최대 틀
  ④ 조건 표(실행마다 MC-1 · MC-2 — 런처 conditions.json, 빌드 커밋 · dirty)
  ⑤ 줄인 원자료 p6_reduced.json(실행마다 조건 · 빌드 · 설정 · 구간 요약 · 검사점 · 행 — 틀 배열 없음, 원본 결과 SHA-256 · 크기)
판정 스크립트가 아니다(UI-016은 "목표 프레임에서 끊김 없음"의 측정 기록 — 수치 예산이 없는 칸은 숫자만 보인다).
사용: python3 -I tools/performance/p6_tables.py <세션 폴더(들)> --out <출력 폴더>
"""
import hashlib
import json
import os
import statistics
import sys

SLOW_MS = 33.3
HITCH_MS = 50.0
RES_TOL = 2          # PT-05 L-6 resource_count ±2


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


def pct(sorted_vals, q):
    if not sorted_vals:
        return None
    k = q * (len(sorted_vals) - 1)
    lo = int(k)
    hi = min(lo + 1, len(sorted_vals) - 1)
    return sorted_vals[lo] + (sorted_vals[hi] - sorted_vals[lo]) * (k - lo)


def summarize(frames, covered):
    """bench_p6.gd summarize와 같은 셈(덮개 밖 open · 안 covered)"""
    out = {"n": len(frames)}
    for part in ("open", "covered"):
        v = sorted(float(f) for i, f in enumerate(frames) if (part == "covered") == (i < len(covered) and int(covered[i]) != 0))
        out[part] = {"n": len(v), "max": round(v[-1], 2) if v else None, "p99": round(pct(v, 0.99), 2) if v else None,
                     "over_33": sum(1 for x in v if x > SLOW_MS), "over_50": sum(1 for x in v if x > HITCH_MS)}
    return out


def load_session(paths):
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
                cs = d.get("content_stats") or {}
                if not str(cs.get("cycle", "")).startswith("p6_"):
                    continue
                d["_file"] = f
                d["_sha256"] = hashlib.sha256(raw).hexdigest()
                d["_size"] = len(raw)
                try:
                    with open(os.path.join(dp, "conditions.json"), encoding="utf-8") as h:
                        d["_cond"] = json.load(h)
                except (OSError, ValueError):
                    d["_cond"] = {}
                st = d.get("settings") or {}
                d["_part"] = cs.get("p6", "")
                d["_display"] = "headless" if st.get("display_server") == "headless" else "windowed"
                win = (cs.get("window") or {}).get("size") or [0, 0]
                d["_win"] = "%dx%d" % (int(win[0]), int(win[1])) if d["_display"] == "windowed" else "headless"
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
    return mc1, mc2, load


def conditions_table(results, skipped):
    rows = {}
    builds = {}
    for d in results:
        key = (d["_part"], d["_win"])
        r = rows.setdefault(key, {"n": 0, "mc1": 0, "mc2": 0, "loads": [], "completed": 0, "failed": []})
        r["n"] += 1
        mc1, mc2, load = mc_of(d)
        r["mc1"] += 1 if mc1 is True else 0
        r["mc2"] += 1 if mc2 is True else 0
        if isinstance(load, (int, float)):
            r["loads"].append(load)
        r["completed"] += 1 if d.get("result") == "COMPLETED" else 0
        f = (d.get("content_stats") or {}).get("failed") or ""
        if f:
            r["failed"].append(f)
        b = d.get("build") or {}
        bk = "%s dirty=%s source=%s" % (b.get("git_commit"), b.get("git_dirty"), b.get("source"))
        builds[bk] = builds.get(bk, 0) + 1
    md = ["| 부분 | 창 | 실행 | COMPLETED | MC-1 맞음 | MC-2 맞음 | CPU 10 s % 중앙값 (최소–최대) | 대본 실패 |", "|---|---|---|---|---|---|---|---|"]
    for (part, win), r in sorted(rows.items()):
        md.append("| %s | %s | %d | %d | %d/%d | %d/%d | %s | %s |" % (part, win, r["n"], r["completed"], r["mc1"], r["n"], r["mc2"], r["n"],
                                                               fmt(med(r["loads"]), rng(r["loads"])), "; ".join(r["failed"]) or "없음"))
    md.append("")
    md.append("- 빌드(결과 build — 실행 수): " + " · ".join("`%s` %d" % (k, v) for k, v in sorted(builds.items())))
    if skipped:
        md.append("- 결과 없는 실행: " + " · ".join("%s %s" % (s, r) for r, s in skipped))
    return md, {"rows": {"|".join(k): {kk: vv for kk, vv in v.items()} for k, v in rows.items()}, "builds": builds, "skipped": skipped}


# ------------------------------------------------------------------------------------------------ ① UI-016
def ui_table(results):
    by = {}
    order = []
    for d in results:
        if d["_part"] != "ui":
            continue
        for s in (d.get("content_stats") or {}).get("segments") or []:
            key = (d["_win"], s["name"])
            if s["name"] not in order:
                order.append(s["name"])
            sm = summarize(s.get("frames_ms") or [], s.get("covered") or [])
            by.setdefault(key, []).append({"cat": s.get("cat", ""), "ms": s.get("ms"), "sm": sm})
    wins = sorted({k[0] for k in by})
    md = []
    data = {}
    for w in wins:
        md.append("**창 %s** (5회 — 최대 · p99 = 실행마다 값의 중앙값 (최소–최대), 틀 수 = 5회 합; 덮개 = 전환 덮개 · 로딩 화면이 덮은 틀)" % w)
        md.append("")
        md.extend(["| 구간 | 종류 | 실행 | 길이 ms 중앙값 | 틀 수(밖) | 최대 ms(밖) | p99 ms(밖) | > 33.3 ms(밖) | > 50 ms(밖) | 덮개 안 틀 수 | 덮개 안 최대 ms | 덮개 안 > 50 ms |",
                   "|---|---|---|---|---|---|---|---|---|---|---|---|"])
        for name in order:
            rows = by.get((w, name))
            if not rows:
                continue
            o = [r["sm"]["open"] for r in rows]
            c = [r["sm"]["covered"] for r in rows]
            mx = [x["max"] for x in o]
            p99 = [x["p99"] for x in o]
            row = {"cat": rows[0]["cat"], "runs": len(rows), "ms_med": med([r["ms"] for r in rows]),
                   "open_n": sum(x["n"] for x in o), "open_max_med": med(mx), "open_max_rng": rng(mx), "open_max_all": max([x for x in mx if x is not None], default=None),
                   "open_p99_med": med(p99), "open_p99_rng": rng(p99), "open_over_33": sum(x["over_33"] for x in o), "open_over_50": sum(x["over_50"] for x in o),
                   "cov_n": sum(x["n"] for x in c), "cov_max": max([x["max"] for x in c if x["max"] is not None], default=None),
                   "cov_over_50": sum(x["over_50"] for x in c)}
            data["%s|%s" % (w, name)] = row
            md.append("| %s | %s | %d | %s | %d | %s | %s | %d | %d | %d | %s | %d |" % (
                name, row["cat"], row["runs"], row["ms_med"], row["open_n"], fmt(row["open_max_med"], row["open_max_rng"]),
                fmt(row["open_p99_med"], row["open_p99_rng"]), row["open_over_33"], row["open_over_50"], row["cov_n"],
                row["cov_max"] if row["cov_max"] is not None else "—", row["cov_over_50"]))
        md.append("")
    notes = {}
    for d in results:
        if d["_part"] == "ui":
            n = (d.get("content_stats") or {}).get("notes") or {}
            for k in ("reference_run", "bell_picked", "walk_distance_m", "reward_anim_ms", "toast_achievement"):
                notes.setdefault("%s|%s" % (d["_win"], k), []).append(n.get(k))
    md.append("- 대본 확인(실행마다): " + " · ".join("%s = %s" % (k, v) for k, v in sorted(notes.items())))
    md.append("")
    return md, {"segments": data, "notes": notes}


# ------------------------------------------------------------------------------------------------ ② 보코 상태
def status_table(results):
    md = ["| 창 | 바탕 | 실행 | resource_count 처음 → 열림 → 닫힘 마지막 (5회 중앙값) | 닫힘 10번이 처음 ±2 안 | node 처음 → 열림 → 닫힘 | object 처음 → 닫힘 | "
          "static MiB 처음 → 닫힘 마지막 | RSS MiB 처음 → 열림 최대 → 닫힘 마지막 | SubViewport 열림 → 닫힘 | 미리보기 해제(뷰포트 · 리그) | 열림 틀 최대 ms(밖) · > 33.3 · > 50 | 닫힘 틀 최대 ms · > 50 |",
          "|---|---|---|---|---|---|---|---|---|---|---|---|---|"]
    data = {}
    keys = sorted({(d["_win"], s) for d in results if d["_part"] == "status" for s in ("map", "hub")})
    for w, surf in keys:
        runs = [d for d in results if d["_part"] == "status" and d["_win"] == w]
        agg = {"res0": [], "res_open": [], "res_last": [], "node0": [], "node_open": [], "node_last": [], "obj0": [], "obj_last": [], "st0": [], "st_last": [],
               "rss0": [], "rss_open_max": [], "rss_last": [], "sv_open": [], "sv_closed": [], "back_ok": 0, "cycles": 0, "vp_freed": 0, "rig_freed": 0,
               "open_max": [], "open_33": 0, "open_50": 0, "close_max": [], "close_50": 0, "res_closed_all": []}
        for d in runs:
            cs = d.get("content_stats") or {}
            cps = {c["name"]: c for c in cs.get("checkpoints") or []}
            b = cps.get("%s_before" % surf)
            if b is None:
                continue
            opens = [cps[k] for k in sorted(cps) if k.startswith("%s_open_" % surf)]
            closes = [cps[k] for k in sorted(cps) if k.startswith("%s_closed_" % surf)]
            agg["res0"].append(b["resource_count"])
            agg["node0"].append(b["node_count"])
            agg["obj0"].append(b["object_count"])
            agg["st0"].append(b["static_mib"])
            agg["rss0"].append(b["rss_mib"])
            if opens:
                agg["res_open"].append(opens[-1]["resource_count"])
                agg["node_open"].append(opens[-1]["node_count"])
                agg["rss_open_max"].append(max(o["rss_mib"] for o in opens))
                agg["sv_open"].append(max(o.get("subviewports", 0) for o in opens))
            if closes:
                last = closes[-1]
                agg["res_last"].append(last["resource_count"])
                agg["node_last"].append(last["node_count"])
                agg["obj_last"].append(last["object_count"])
                agg["st_last"].append(last["static_mib"])
                agg["rss_last"].append(last["rss_mib"])
                agg["sv_closed"].append(max(c.get("subviewports", 0) for c in closes))
                for c in closes:
                    agg["cycles"] += 1
                    agg["back_ok"] += 1 if abs(int(c["resource_count"]) - int(b["resource_count"])) <= RES_TOL else 0
                    agg["res_closed_all"].append(int(c["resource_count"]) - int(b["resource_count"]))
            for r in cs.get("status_rows") or []:
                if r.get("surface") != surf:
                    continue
                agg["vp_freed"] += 1 if r.get("preview_viewport_freed") else 0
                agg["rig_freed"] += 1 if r.get("preview_rig_freed") else 0
            for s in cs.get("segments") or []:
                if s["name"].startswith("status_%s_open_" % surf):
                    sm = summarize(s.get("frames_ms") or [], s.get("covered") or [])
                    agg["open_max"].append(sm["open"]["max"])
                    agg["open_33"] += sm["open"]["over_33"]
                    agg["open_50"] += sm["open"]["over_50"]
                elif s["name"].startswith("status_%s_close_" % surf):
                    sm = summarize(s.get("frames_ms") or [], s.get("covered") or [])
                    agg["close_max"].append(sm["open"]["max"])
                    agg["close_50"] += sm["open"]["over_50"]
        n = len(runs)
        data["%s|%s" % (w, surf)] = {k: v for k, v in agg.items()}
        md.append("| %s | %s | %d | %s → %s → %s | %d/%d (차 최소 %s · 최대 %s) | %s → %s → %s | %s → %s | %s → %s | %s → %s → %s | %s → %s | %d/%d · %d/%d | %s · %d · %d | %s · %d |" % (
            w, "월드맵" if surf == "map" else "허브", n, med(agg["res0"]), med(agg["res_open"]), med(agg["res_last"]), agg["back_ok"], agg["cycles"],
            min(agg["res_closed_all"], default="—"), max(agg["res_closed_all"], default="—"),
            med(agg["node0"]), med(agg["node_open"]), med(agg["node_last"]), med(agg["obj0"]), med(agg["obj_last"]), med(agg["st0"]), med(agg["st_last"]),
            med(agg["rss0"]), med(agg["rss_open_max"]), med(agg["rss_last"]), max(agg["sv_open"], default="—"), max(agg["sv_closed"], default="—"),
            agg["vp_freed"], agg["cycles"], agg["rig_freed"], agg["cycles"], max([x for x in agg["open_max"] if x is not None], default="—"),
            agg["open_33"], agg["open_50"], max([x for x in agg["close_max"] if x is not None], default="—"), agg["close_50"]))
    md.append("")
    # 열고 닫기 10번의 RSS·resource_count 흐름(실행 하나 — 첫 실행)
    for d in [x for x in results if x["_part"] == "status"][:2]:
        cs = d.get("content_stats") or {}
        md.append("- %s %s 검사점 흐름(resource_count · RSS MiB): " % (d["_win"], d.get("run_id", "")) + " · ".join(
            "%s %s/%s" % (c["name"], c["resource_count"], c["rss_mib"]) for c in cs.get("checkpoints") or []))
    md.append("")
    return md, data


# ------------------------------------------------------------------------------------------------ ③ 음악
def music_table(results):
    runs = [d for d in results if d["_part"] == "music"]
    md = []
    data = {"runs": []}
    if not runs:
        return ["(음악 실행 없음)", ""], data
    names = []
    for d in runs:
        for c in (d.get("content_stats") or {}).get("checkpoints") or []:
            if c["name"] not in names:
                names.append(c["name"])
    md.append("| 검사점 | 재생 곡 | RSS MiB 중앙값 (최소–최대) | 처음(menu) 대비 RSS 차 중앙값 | static MiB 중앙값 | resource_count 중앙값 | 캐시에 든 곡 수 |")
    md.append("|---|---|---|---|---|---|---|")
    for nm in names:
        rss, st, rc, diff, cached, playing = [], [], [], [], [], set()
        for d in runs:
            cps = {c["name"]: c for c in (d.get("content_stats") or {}).get("checkpoints") or []}
            c = cps.get(nm)
            if c is None:
                continue
            rss.append(c["rss_mib"])
            st.append(c["static_mib"])
            rc.append(c["resource_count"])
            if "menu" in cps:
                diff.append(round(c["rss_mib"] - cps["menu"]["rss_mib"], 1))
            m = c.get("music") or {}
            playing.add(m.get("playing", ""))
            cached.append(sum(1 for t in (m.get("tracks") or {}).values() if t.get("cached")))
        md.append("| %s | %s | %s | %s | %s | %s | %s |" % (nm, " ".join(sorted(playing)), fmt(med(rss), rng(rss)), med(diff), med(st), med(rc), med(cached)))
        data[nm] = {"rss": rss, "static": st, "resource_count": rc, "rss_vs_menu": diff}
    md.append("")
    # 곡 자원
    tracks = {}
    for d in runs:
        for c in (d.get("content_stats") or {}).get("checkpoints") or []:
            for ref, t in ((c.get("music") or {}).get("tracks") or {}).items():
                if t.get("cached"):
                    tracks[ref] = {"path": t.get("path"), "class": t.get("class"), "packet_bytes": t.get("packet_bytes"), "length_s": t.get("length_s"),
                                   "in_core_scope": t.get("in_core_scope")}
    md.append("| 곡 | 경로 | 자원 종류 | 압축 패킷 바이트(메모리에 쥔 것) | 길이 s | Core 범위(세션 내내 캐시) |")
    md.append("|---|---|---|---|---|---|")
    for ref in sorted(tracks):
        t = tracks[ref]
        md.append("| %s | %s | %s | %s | %s | %s |" % (ref, t["path"], t["class"], t["packet_bytes"], t["length_s"], t["in_core_scope"]))
    md.append("")
    data["tracks"] = tracks
    # 곡 바뀜 뒤 0.5 s 최대 틀
    ev = {}
    for d in runs:
        for e in (d.get("content_stats") or {}).get("music_events") or []:
            seg = str(e.get("segment", ""))
            kind = "switch(월드맵, 흐름 없이)" if seg.startswith("music_") else "flow(전환 중)"
            ev.setdefault((kind, e.get("ref")), []).append(e)
    md.append("| 곡 바뀜 | 곡 | 횟수 | 0.5 s 안 최대 틀 ms 중앙값 (최소–최대) | 덮개가 덮은 틀이 있었나(횟수) |")
    md.append("|---|---|---|---|---|")
    for (kind, ref), es in sorted(ev.items()):
        mx = [e.get("max_ms") for e in es]
        md.append("| %s | %s | %d | %s | %d/%d |" % (kind, ref, len(es), fmt(med(mx), rng(mx)), sum(1 for e in es if e.get("covered_any")), len(es)))
    md.append("")
    # 구간 틀
    segs = {}
    for d in runs:
        for s in (d.get("content_stats") or {}).get("segments") or []:
            sm = summarize(s.get("frames_ms") or [], s.get("covered") or [])
            segs.setdefault(s["name"], []).append(sm)
    md.append("| 구간 | 실행 | 최대 ms(밖) 중앙값 (최소–최대) | > 33.3(밖) 합 | > 50(밖) 합 | 덮개 안 최대 ms | 덮개 안 > 50 합 |")
    md.append("|---|---|---|---|---|---|---|")
    for nm, sms in segs.items():
        mx = [x["open"]["max"] for x in sms]
        cm = [x["covered"]["max"] for x in sms if x["covered"]["max"] is not None]
        md.append("| %s | %d | %s | %d | %d | %s | %d |" % (nm, len(sms), fmt(med(mx), rng(mx)), sum(x["open"]["over_33"] for x in sms),
                                                     sum(x["open"]["over_50"] for x in sms), max(cm) if cm else "—", sum(x["covered"]["over_50"] for x in sms)))
    md.append("")
    return md, data


def reduce(d):
    cs = dict(d.get("content_stats") or {})
    segs = []
    for s in cs.get("segments") or []:
        segs.append({"name": s.get("name"), "cat": s.get("cat"), "ms": s.get("ms"), "note": s.get("note"),
                     "summary": summarize(s.get("frames_ms") or [], s.get("covered") or [])})
    cs["segments"] = segs
    return {"file": d["_file"], "sha256": d["_sha256"], "size": d["_size"], "run_id": d.get("run_id"), "rep": d.get("rep"), "result": d.get("result"),
            "build": d.get("build"), "settings": d.get("settings"), "conditions": d.get("_cond"), "summary": d.get("summary"), "content_stats": cs}


def main(argv):
    if "--out" not in argv or len(argv) < 3:
        print("usage: p6_tables.py <session>... --out <dir>", file=sys.stderr)
        return 2
    i = argv.index("--out")
    out = argv[i + 1]
    paths = argv[:i] + argv[i + 2:]
    os.makedirs(out, exist_ok=True)
    results = load_session(paths)
    skipped = skipped_runs(paths)
    md = ["# P6 측정 표(p6_tables.py — M4-DEV 참고(기준 기기 아님))", ""]
    parts = {}
    for title, fn in (("④ 조건", lambda: conditions_table(results, skipped)), ("① UI-016 틀", lambda: ui_table(results)),
                      ("② 보코 상태 열고 닫기", lambda: status_table(results)), ("③ 음악", lambda: music_table(results))):
        lines, data = fn()
        md.append("## " + title)
        md.append("")
        md.extend(lines)
        parts[title] = data
    with open(os.path.join(out, "p6_tables.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(md) + "\n")
    with open(os.path.join(out, "p6_tables.json"), "w", encoding="utf-8") as f:
        json.dump({"format": "boko.p6_tables", "runs": len(results), "parts": parts}, f, ensure_ascii=False, indent=1, sort_keys=True)
    with open(os.path.join(out, "p6_reduced.json"), "w", encoding="utf-8") as f:
        json.dump({"format": "boko.p6_reduced", "note": "frame_ms · frame_cpu_gpu · samples · marks · 구간 frames_ms 배열은 뺐다(원자료는 build/ — 원본 SHA-256 · 크기 칸)",
                   "runs": [reduce(d) for d in sorted(results, key=lambda x: str(x.get("run_id")))]}, f, ensure_ascii=False, indent=1, sort_keys=True)
    print("P6_TABLES runs=%d skipped=%d out=%s" % (len(results), len(skipped), out))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
