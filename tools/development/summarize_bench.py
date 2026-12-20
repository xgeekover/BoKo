"""BoKo 벤치 결과 요약(PERFORMANCE_PLAN §1.2 지표 · §3 측정 규칙 · §7.3 보관본 · §10.2 보고서 표) — 표준 라이브러리만, `python3 -I`.
런처(`run_bench.sh`·`run_bench.ps1`·`run_matrix.sh`)가 만든 세션 폴더들을 읽어 실행별 지표·설정별 대표값(중앙값·최소–최대·n)·보관용 줄인
원자료·보고서 표를 만든다.
  python3 -I tools/development/summarize_bench.py <세션 묶음 폴더(아래에 runs/<stamp>/<run_id>/ 또는 <stamp>/<run_id>/)> <출력 폴더>
출력: summary.json(실행별 지표 + 설정별 대표값 + gpu_bound_sweep + **checks** — 측정 품질 점검) · runs_reduced.json(실행마다 frame_ms(0.01 ms)·
1 s CPU 표본·바깥 표본·원본 결과 파일 SHA-256) · tables.md(측정 기록에 붙이는 표 + "측정 품질 점검" 절).
PERFORMANCE_PLAN T-5 판정 스크립트(judge_perf.py)가 아니다 — 달성/미달 판정을 하지 않는다. 대신 **측정 조건·반복·편차·지표 유효성**을 스스로
점검해 표와 summary.json `checks`에 적는다(Phase 2 수정 라운드 B-01·B-02·B-03·B-08·B-10 — 보고서가 손으로 "없음"이라 쓰지 않게):
  · 반복 수(§3.2 실사용 설정당 5 · §1.2 냉/온 각 5 · PT-06 여유 측정 3·배율 스윕 각 3)에 못 미치는 설정 = "반복 수 미달".
  · 편차 한도(§3.2) `(최대−최소)/중앙값` fps_avg 15 % · rss_peak_mib 10 % — **모든 설정**(여유 측정 포함). n < 2면 "판단 불가"(0으로 적지 않음).
  · 조건(§3.1): MC-1(다른 Godot·BoKo **실행 파일** 0 — 옛 런처의 명령줄 셈(N-D13)은 믿지 않음 → "기록 믿을 수 없음"), MC-2(macOS·Windows
    `cpu_load_pct_10s_before`(10 s 평균 시스템 CPU) ≤ 15 % · Linux `load_avg_1m_before` ≤ 1.0 · 런처 `load_control_failed` — PERFORMANCE_PLAN v0.5.1 Q-M1,
    macOS의 1분 load는 `load_avg_1m_record`로 기록만). 런처가 MC-1로 건너뛴 실행 = SKIPPED.
  · `proc_cpu_pct_norm` = ÷ **측정한 기기의** 논리 코어 수(결과 `device.threads`, 없으면 세션 `device.json` `threads`) — 없으면 "기록 없음"
    (요약하는 컴퓨터의 코어 수로 나누지 않는다 — B-03).
  · `gpu_util_pct`(GPU 사용률 대체 지표): 측정 창 표본의 0이 25 % 넘거나 3번 넘게 연달아 0이면 샘플러 불량 → "미측정"(0을 값으로 쓰지 않음 —
    `gpu_render_ms` "0이면 미지원"과 같은 원리, 문턱은 M4 첫 측정 실측으로 정한 추정값), 시스템 전체 값(scope system — macOS)은 MC-1·MC-2를
    통과한 실행만 값으로(§1.2). 설정 안 실행 하나라도 무효면 그 설정 = "미측정"(부분 값으로 정상 범위를 만들지 않는다).
  · 빌드(MC-6): 실행마다 결과 `build`(커밋·dirty·출처 — 실행기가 build_info.json에서 읽음, B-08)를 모아 섞임·모름을 센다.
  · 창 그리기(P3-M): 결과 `frames_drawn`(측정 창에서 엔진이 실제로 그린 프레임)이 `frames`의 90 % 아래면 "창 그리기 부족" — 잠긴 화면·가려진 창에서는
    _process는 돌아도 그리지 않아 프레임 시간이 장면 비용이 아니다(판정 무효). 칸이 없는 옛 결과는 점검하지 않는다.
P3-M(퍼즐 실제 장면·PT-AB): 실행 이름 `<벤치>puzzle<A|B>_<run|edit>` = 퍼즐 실제 장면(bench_puzzle.tscn — A = 제품 SubViewport, B = 전체 화면 3D
비교용 Mock)과 그 구간(실행 중 / 편집만). 결과 `content_stats`(프레임당 VM 단계·다시 실행 수·SubViewport 물리 크기)와 `editor_ms`·`vm_sim_ms`를
요약하고, BENCH-09 A/B 짝마다 PT-AB Δ = (A의 frame_ms_p50 − B의 frame_ms_p50) / B(설정별 실행 중앙값끼리 — 여유 측정이 판정 값, PERFORMANCE_PLAN
§8 PT-AB)와 p95 방향을 표로 낸다. BENCH-09 설정의 계약 반복 수는 실사용·여유 모두 5(PT-AB "A·B를 번갈아 5회씩"). 창 크기 칸이 숫자가 아니면
(Windows 전체 화면 태그 `fs-<품질>`) "기본"으로 적는다.
P5-M: 실행 이름 `BENCH-03worldmap` = 섬 8개 월드맵 실제 장면(bench_worldmap.tscn — 장면 키 worldmap). BENCH-05 `transition_<world>` 실행은 세지 않는다
(전환 값 = tools/performance/p5_tables.py · judge_perf.py pt01). BENCH-08 `boot_<묶음>`은 장면 프레임 설정 · 판정 표(configs · runs)에 넣지 않는다.
P7-J2(J-4 — PERFORMANCE_PLAN §1.2 냉/온 각 5 · §2.2 v0.6.0 "P7 초기 로딩 판정 값 = BENCH-08 bench_boot 값"): BENCH-08 `boot_<묶음>` 실행(장면 키
`boot:<묶음>`)을 따로 모아 (장면 · 창 · 품질 · 냉/온 · 드라이버)마다 결과 content_stats `engine_ms_at_menu`(엔진 시작 → 메인 메뉴 입력) · `boot_ms` ·
`discover_cold.ms` 대표값과 점검(반복 수 · 완료 아님 · MC-1 · MC-2 · boot_outcome)을 summary.json `boot_configs` · `boot_runs`와 tables.md "냉시작 / 온시작"
표에 낸다(옛 BENCH-02 허브 냉/온 행도 같은 표에 그대로).
P4-D(CR-J2-4 — P3 회귀의 주기적 끊김은 p50·p95로는 늦게 보였다): 실행마다 **10 ms 넘는 프레임 수·%**(`frames_over_10ms` · `frames_over_10ms_pct` —
"넘는" = frame_ms > 10.0)와 **몰림 간격**(`over_10ms_gap_frames_med` — 이웃한 두 10 ms 초과 프레임 사이 프레임 수의 중앙값, 2개 미만이면 없음 ·
`over_10ms_gap_frames_min`)을 summary.json `runs`에 적고, 설정별 대표값(중앙값·최소–최대·n)과 tables.md "실행별 10 ms 넘는 프레임" 표로 낸다.
판정이 아니다(달성/미달 없음 — 측정 기록용 칸).
P7-K(PERFORMANCE_PLAN v0.6.0 §2.4 · §7.1 · §7.2): 실행 이름 종류 조각 `hub_<world>` = BENCH-02 **실제 월드 허브**(장면 키 `hub:<world>` — 옛 시험
허브 `hub`는 A/B 기준으로 따로 남는다) · `menu` = BENCH-04 메인 메뉴 · `soak` = BENCH-06(판정은 judge_perf.py pt05 — 여기서는 프레임 표만) · `soak_stages` = BENCH-06 44스테이지 메모리 패스(PT-02 — 판정 도구가 읽음).
설정 묶음 키에 **렌더링 드라이버**(결과 device.rendering_driver — compat 계획의 opengl3 · opengl3_angle을 가른다)를 더했다(opengl3이 아니면 이름에 붙음).
`--redraw-counters` 실행(결과 settings.redraw_counters = true — 세는 일이 틀 시간을 늘린다)은 **설정 · 판정 표에서 빼고** "다시 그리기 계수(진단 전용)"
표와 summary.json `redraw_runs`에만 낸다. 배율 스윕(gpu_bound_sweep)은 실제 월드 허브가 있으면 그것, 없으면 옛 시험 허브 — 장면마다의 스윕은
`gpu_bound_sweep_by_scene`(퍼즐 BENCH-01 포함).
P7-K 퍼즐 카드(Queen 결정 P7-O1 Q-O1-1 · BUG-0090): 종류 조각 끝 `_closed`(`puzzleA_run_closed` — 측정 전에 새 블록 카드를 닫은 화면) = 장면 키
`puzzle:<A|B>:<run|edit>_closed`(따로 묶임 · PT-AB 짝도 같은 카드끼리). 끝이 없으면 옛 값과 같은 카드 열린 화면.
v0.6.1(Queen D-131 — BUG-0094): rss.csv `footprint_kib` 열(프로세스가 혼자 쥔 메모리 — 압축 · 스왑 몫 포함, 런처 표본)을 읽어 실행마다 `footprint_peak_mib`,
설정마다 그 중앙값 (최소–최대, n)을 낸다 — tables.md "메모리 — RSS · footprint 최대" 표. 열이 없거나 빈 실행은 "—"(0으로 적지 않음).
"""
import csv
import hashlib
import json
import math
import os
import re
import statistics
import sys

# --- 계약 값(PERFORMANCE_PLAN — 바꾸면 이 도구와 MEASUREMENT_FORM.md를 함께)
CONTRACT_REPS = {("real_use", ""): 5, ("real_use", "cold"): 5, ("real_use", "warm1"): 5, ("headroom", ""): 3}   # §3.2 · §1.2 · PT-06 ①②
SPREAD_LIMITS = (("fps_avg", 0.15), ("rss_peak_mib", 0.10))                                               # §3.2
MC2_KEYS = (("load_avg_1m_before", 1.0), ("cpu_load_pct_10s_before", 15.0))                               # §3.1 MC-2 (Linux / macOS·Windows — 기록에 있는 칸)
GPU_ZERO_SHARE_MAX = 0.25        # 측정 창 표본 중 0의 비율이 이보다 크면 샘플러 불량(추정 문턱 — M4: 정상 실행 0 ~ 14 %, 불량 48 ~ 97 %)
GPU_ZERO_RUN_MAX = 2             # 0이 이보다 길게(3번 이상) 연달아 나오면 샘플러 불량(M4: 정상 실행 최대 2)
OUTER_FROM_S = 4.0               # 바깥 표본은 시작 4 s 뒤부터(엔진 시작 + 워밍업 3 s)
UNKNOWN_COMMITS = ("", "unknown", "nogit")
BENCH_ROWS = (("BENCH-00", "빈 장면(계측 비용 기준선)"), ("BENCH-01", "퍼즐 최악"), ("BENCH-02", "허브"), ("BENCH-03", "월드맵"),
              ("BENCH-04", "메뉴"), ("BENCH-09", "퍼즐 3D 배치 A/B(PT-AB)"))   # PERFORMANCE_PLAN §7.1 · §10.2 CPU/GPU 표 행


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


def over_ms(values, limit=None):
    """frame_ms 목록 → 문턱을 넘는 프레임 수·%·몰림 간격(이웃한 두 초과 프레임 사이 프레임 수 — 중앙값·최솟값, 초과가 2개 미만이면 None).
    주기적 끊김은 간격이 고르게 나온다(예: 0.5 s마다 = 60 FPS에서 간격 30). 프레임이 없으면 모두 None."""
    limit = OVER_MS if limit is None else limit
    if not values:
        return {"count": None, "pct": None, "gap_med": None, "gap_min": None}
    idx = [i for i, x in enumerate(values) if float(x) > limit]
    gaps = [b - a for a, b in zip(idx, idx[1:])]
    return {"count": len(idx), "pct": round(100.0 * len(idx) / len(values), 2),
            "gap_med": statistics.median(gaps) if gaps else None, "gap_min": min(gaps) if gaps else None}


def stats(values):
    vals = [float(x) for x in values if x is not None]
    if not vals:
        return None
    return {"med": round(statistics.median(vals), 3), "p95": round(pct(vals, 0.95), 3), "max": round(max(vals), 3)}


def read_csv(path):
    if not os.path.exists(path):
        return []
    with open(path, newline='', encoding='utf-8-sig') as f:
        return list(csv.DictReader(f))


def read_json(path):
    if not os.path.exists(path):
        return None
    try:
        with open(path, encoding='utf-8-sig') as f:
            return json.load(f)
    except (OSError, ValueError):
        return None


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


def num(v):
    """조건 파일 값 → float(없음·-1·문자열 = None)"""
    if isinstance(v, bool) or v is None:
        return None
    try:
        f = float(v)
    except (TypeError, ValueError):
        return None
    return None if f < 0 else f


TAG_RE = re.compile(r'^\d{8}T\d{6}Z-(BENCH-\d\d)(hub(?:_[a-z0-9_]+)?|worldmap|menu|soak(?:_stages)?|puzzle[AB]_(?:run|edit)(?:_closed)?|boot(?:_[a-z0-9_]+)?)?-r(\d+)-(real_use|headroom)(?:-(.*))?$')
BOOT_FIELDS = ("engine_ms_at_menu", "boot_ms", "discover_cold_ms", "engine_ms_at_start", "discover_warm_ms")   # P7-J2 J-4 — bench_boot content_stats
PT_AB_CONTRACT = 5
OVER_MS = 10.0                   # P4-D CR-J2-4: "10 ms 넘는 프레임" 문턱(넘는 = 초과 — 10.0 ms 자체는 세지 않음)
DRAWN_MIN_RATIO = 0.9            # P3-M: 측정 창 프레임 중 실제로 그린 프레임이 이보다 적으면 "창 그리기 부족"(잠긴 화면·가려진 창 — 판정 무효)               # PERFORMANCE_PLAN §8 PT-AB "A·B를 번갈아 5회씩"(여유 측정 Δ가 판정 값)
SCENE_NAMES = {"hub": "허브(실제)", "worldmap": "월드맵(실제 — 섬 8개)", "standin": "대리", "empty": "빈 장면", "puzzle:A:run": "퍼즐(실제) A 실행 중",
               "menu": "메뉴(실제)", "soak": "장시간(실제)", "soak_stages": "장시간 — 44스테이지 메모리 패스(실제)",
               "puzzle:A:edit": "퍼즐(실제) A 편집만", "puzzle:B:run": "퍼즐 B(Mock 비교용) 실행 중", "puzzle:B:edit": "퍼즐 B(Mock 비교용) 편집만",
               "puzzle:A:run_closed": "퍼즐(실제) A 실행 중 · 카드 닫힘", "puzzle:A:edit_closed": "퍼즐(실제) A 편집만 · 카드 닫힘",
               "puzzle:B:run_closed": "퍼즐 B(Mock 비교용) 실행 중 · 카드 닫힘", "puzzle:B:edit_closed": "퍼즐 B(Mock 비교용) 편집만 · 카드 닫힘",
               "boot:real": "부팅(실제)"}
AB_MODE_NAMES = {"run": "실행 중", "edit": "편집만", "run_closed": "실행 중 · 카드 닫힘", "edit_closed": "편집만 · 카드 닫힘"}


def scene_of(kind, bench):
    """실행 이름의 종류 조각 → 장면 키(hub · hub:<world> · worldmap · menu · soak · puzzle:<A|B>:<run|edit> · empty · standin)"""
    if kind in ("hub", "worldmap", "menu", "soak", "soak_stages"):
        return kind
    if kind and kind.startswith("hub_"):
        return "hub:" + kind[4:]
    if kind and kind.startswith("puzzle"):
        return "puzzle:%s:%s" % (kind[6], kind.split("_", 1)[1])
    if kind and kind.startswith("boot"):                    # P7-J2 J-4 — BENCH-08 boot_<묶음>(boot_real = 제품 모듈)
        return "boot:" + (kind[5:] or "default")
    return "empty" if bench == "BENCH-00" else "standin"


def scene_name(scene):
    """장면 키 → 표 이름(실제 월드 허브 = 월드 id를 붙인다)"""
    if str(scene).startswith("hub:"):
        return "허브(실제 월드 — %s)" % str(scene)[4:]
    if str(scene).startswith("boot:") and scene not in SCENE_NAMES:
        return "부팅(%s)" % str(scene)[5:]
    return SCENE_NAMES.get(scene, scene)


def is_hub(scene):
    """허브 장면(옛 시험 허브 · 실제 월드 허브)"""
    return scene == "hub" or str(scene).startswith("hub:")


def res_num(v):
    """창 크기 칸(요청 해상도 가로) → 정렬용 정수(숫자가 아니면 0 — Windows 전체 화면 태그 fs-<품질>)"""
    return int(v) if isinstance(v, str) and v.isdigit() else 0


# ------------------------------------------------------------------------------------------------ 조건 · 코어 · GPU · 빌드
def mc1_of(cond):
    """MC-1 다른 Godot·BoKo 실행 파일 0. 런처가 실행 파일 이름으로 셌을 때(process_count_method)만 믿는다(N-D13)."""
    n = cond.get("other_godot_processes")
    method = cond.get("process_count_method")
    if n is None or (isinstance(n, (int, float)) and n < 0):
        return {"count": None, "method": method, "ok": None, "note": "기록 없음"}
    if not method:
        if n == 0:
            return {"count": n, "method": "command_line", "ok": True, "note": "옛 런처(명령줄 셈) — 0은 믿을 수 있음"}
        return {"count": n, "method": "command_line", "ok": None, "note": "옛 런처의 명령줄 셈(N-D13 — 저장소 경로가 든 셸까지 셈) — 믿지 않음"}
    ok = cond.get("mc1_ok")
    return {"count": n, "method": method, "ok": bool(ok) if ok is not None else n == 0}


def mc2_of(cond):
    """MC-2 부하. 런처가 기다린 뒤에도 높으면 load_control_failed = true(E-7)."""
    for key, limit in MC2_KEYS:
        v = num(cond.get(key))
        if v is None:
            continue
        ok = v <= limit and cond.get("load_control_failed") is not True
        return {"metric": key, "value": v, "limit": limit, "ok": ok, "waited_s": cond.get("mc_waited_s")}
    return {"metric": None, "value": None, "limit": None, "ok": None, "waited_s": None}


def cores_of(dev, session_device):
    t = dev.get("threads") if isinstance(dev, dict) else None
    if isinstance(t, (int, float)) and not isinstance(t, bool) and t > 0:
        return {"threads": int(t), "source": "result device.threads"}
    t = (session_device or {}).get("threads")
    if isinstance(t, (int, float)) and not isinstance(t, bool) and t > 0:
        return {"threads": int(t), "source": "session device.json threads"}
    return {"threads": None, "source": "기록 없음"}


def gpu_util_of(rows, mc1, mc2):
    """→ 값 사전 {med, max, scope, n, zeros} 또는 "미측정(이유)" 문자열"""
    g = outer(rows, 'gpu_util_pct', OUTER_FROM_S)
    scope = next((r.get('scope') for r in rows if r.get('scope')), "") or "unknown"
    if not g:
        return "미측정(표본 없음)", g
    zeros = sum(1 for x in g if x == 0)
    run = best = 0
    for x in g:
        run = run + 1 if x == 0 else 0
        best = max(best, run)
    reasons = []
    if zeros / len(g) > GPU_ZERO_SHARE_MAX or best > GPU_ZERO_RUN_MAX:
        reasons.append("샘플러 0 — 표본 %d/%d개가 0, 연속 최대 %d" % (zeros, len(g), best))
    if scope == "system" and not (mc1.get("ok") is True and mc2.get("ok") is True):
        reasons.append("시스템 전체 값인데 MC-1·MC-2 통과 아님(MC-1 %s · MC-2 %s — §1.2)" % (_okword(mc1.get("ok")), _okword(mc2.get("ok"))))
    if reasons:
        return "미측정(" + "; ".join(reasons) + ")", g
    return {"med": round(statistics.median(g), 1), "max": round(max(g), 1), "scope": scope, "n": len(g), "zeros": zeros}, g


def _okword(ok):
    return "통과" if ok is True else ("실패" if ok is False else "모름")


def build_key(b):
    commit = str((b or {}).get("git_commit") or "")
    dirty = (b or {}).get("git_dirty")
    pck = str((b or {}).get("pck_sha256") or "")[:12]
    return "%s dirty=%s source=%s%s" % (commit if commit not in UNKNOWN_COMMITS else "unknown", {True: "true", False: "false"}.get(dirty, "unknown"),
                                        (b or {}).get("source") or "none", (" pck=" + pck) if pck else "")


def build_unknown(b):
    b = b or {}
    return str(b.get("git_commit") or "") in UNKNOWN_COMMITS or not isinstance(b.get("git_dirty"), bool) or b.get("source") in (None, "", "none")


# ------------------------------------------------------------------------------------------------ 실행 1개
def run_metrics(run_dir, session_device):
    rid = os.path.basename(run_dir)
    m = TAG_RE.match(rid)
    if not m:
        return None
    bench, hub, rep, meas, tag = m.group(1), m.group(2), int(m.group(3)), m.group(4), m.group(5) or ''
    res_json = os.path.join(run_dir, rid + '.json')
    out = {"run_id": rid, "bench": bench, "scene": scene_of(hub, bench), "rep": rep,
           "measurement": meas, "tag": tag}
    cond = read_json(os.path.join(run_dir, 'conditions.json')) or {}
    out["conditions"] = {k: cond.get(k) for k in ("load_avg_1m_before", "cpu_load_pct_10s_before", "load_ok", "load_control_failed",
                                                  "mc_waited_s", "other_godot_processes", "process_count_method", "mc1_ok", "power")
                         if k in cond}
    out["load_avg_1m_before"] = cond.get("load_avg_1m_before")
    out["other_godot_processes"] = cond.get("other_godot_processes")
    out["power"] = cond.get("power")
    out["mc1"] = mc1_of(cond)
    out["mc2"] = mc2_of(cond)
    logs = ''
    for name in ('stdout.log', 'stderr.log'):
        p = os.path.join(run_dir, name)
        if os.path.exists(p):
            with open(p, errors='replace') as f:
                logs += f.read()
    mk = re.search(r'BOKO_MARK bench_start t=(\d+)', logs)
    out["bench_start_ms"] = int(mk.group(1)) if mk else None
    out["stdout_errors"] = len(re.findall(r'^(?:ERROR|SCRIPT ERROR)', logs, re.M))
    skipped = read_json(os.path.join(run_dir, 'skipped.json'))
    if skipped is not None:
        out["result"] = "SKIPPED"
        out["skip_reason"] = skipped.get("reason")
        return out, None
    if not os.path.exists(res_json):
        out["result"] = "TIMEOUT" if os.path.exists(os.path.join(run_dir, 'timeout.json')) else "MISSING"
        return out, None
    with open(res_json, 'rb') as f:
        raw = f.read()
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
    dev = d.get("device", {}) or {}
    out["device"] = {k: dev.get(k) for k in ("os", "cpu", "threads", "ram_mib", "gpu", "gpu_driver", "video_api_line", "rendering_driver",
                                             "display", "os_scale_percent")}
    out["driver"] = dev.get("rendering_driver")
    out["redraw"] = s.get("redraw_counters") is True
    rc = d.get("redraw_counters")
    if isinstance(rc, dict):
        out["redraw_counters"] = {k: rc.get(k) for k in ("window_s", "nodes_counted", "total_draw_per_s", "total_resized_per_s")}
        out["redraw_counters"]["top"] = (rc.get("top") or [])[:10]
        out["redraw_counters"]["top_resized"] = (rc.get("top_resized") or [])[:10]
    out["cores"] = cores_of(dev, session_device)
    out["build"] = d.get("build")
    out["build_key"] = build_key(d.get("build"))
    out["build_unknown"] = build_unknown(d.get("build"))
    fm = [float(x) for x in d.get("frame_ms", [])]
    win = float(d.get("window_s", 30.0))
    out["frames"] = d.get("frames")
    out["frames_drawn"] = d.get("frames_drawn")         # P3-M: 창이 실제로 그린 프레임(없으면 None — 옛 결과)
    out["draw_short"] = (out["frames_drawn"] is not None and (d.get("frames") or 0) > 0
                         and out["frames_drawn"] < DRAWN_MIN_RATIO * d.get("frames"))
    summ = d.get("summary", {})
    out["fps_avg"] = summ.get("fps_avg")
    out["frame_ms_p50"] = pct(fm, 0.50)
    out["frame_ms_p95"] = pct(fm, 0.95)
    out["frame_ms_p99"] = pct(fm, 0.99)
    out["frame_ms_max"] = max(fm) if fm else None
    l1 = low1(fm)
    out["low1_fps"] = round(l1, 2) if l1 else None
    out["hitches_50ms"] = sum(1 for x in fm if x > 50.0)
    ov = over_ms(fm)                                    # P4-D CR-J2-4
    out["frames_over_10ms"] = ov["count"]
    out["frames_over_10ms_pct"] = ov["pct"]
    out["over_10ms_gap_frames_med"] = ov["gap_med"]
    out["over_10ms_gap_frames_min"] = ov["gap_min"]
    out["first_entry_hitch_ms"] = d.get("first_entry_hitch_ms")
    for k in ("draw_calls_med", "primitives_med", "objects_med", "static_mem_peak_mib", "video_mem_peak_mib", "texture_mem_mib",
              "buffer_mem_mib"):
        out[k] = summ.get(k)
    s1 = d.get("samples_1s", [])
    out["cpu_process_ms_1s"] = stats([x.get("cpu_process_ms_1s") for x in s1])
    out["cpu_physics_ms_1s"] = stats([x.get("cpu_physics_ms_1s") for x in s1])
    fc = d.get("frame_cpu_gpu", {})
    for k in ("cpu_script_ms", "player_ms", "vm_sim_ms", "editor_ms", "cpu_render_ms"):
        out[k] = stats(fc.get(k, []))
    cs = d.get("content_stats") or {}
    out["content_stats"] = cs
    vspf = cs.get("vm_steps_per_frame") or {}
    out["vm_steps_p95"] = vspf.get("p95")
    out["vm_steps_max"] = vspf.get("max")
    out["frames_at_budget"] = vspf.get("frames_at_budget")
    out["reruns"] = cs.get("reruns")
    out["card_open_at_ready"] = cs.get("card_open_at_ready")      # P7-K 퍼즐 카드(없으면 None — 옛 결과)
    if str(out["scene"]).startswith("boot:"):                      # P7-J2 J-4 — BENCH-08 부팅 값(bench_boot.gd content_stats)
        dc, dw = cs.get("discover_cold"), cs.get("discover_warm")
        out["boot"] = {"engine_ms_at_menu": num(cs.get("engine_ms_at_menu")), "engine_ms_at_start": num(cs.get("engine_ms_at_start")),
                       "boot_ms": num(cs.get("boot_ms")), "boot_outcome": cs.get("boot_outcome"),
                       "discover_cold_ms": num(dc.get("ms")) if isinstance(dc, dict) else None,
                       "discover_warm_ms": num(dw.get("ms")) if isinstance(dw, dict) else None}
    svp = cs.get("subviewport_px")
    out["subviewport_px"] = svp[0] * svp[1] if isinstance(svp, list) and len(svp) == 2 and None not in svp else None
    out["gpu_timer_supported"] = bool(d.get("gpu_timer_supported"))
    out["gpu_render_ms"] = stats(fc.get("gpu_render_ms", [])) if out["gpu_timer_supported"] else "미지원"
    samples = d.get("samples", [])
    out["nodes_med"] = statistics.median([x.get("nodes", 0) for x in samples]) if samples else None
    # 바깥 표본(런처): 측정 창 근처만(시작 4 s 뒤부터 — 엔진 시작 + 워밍업 3 s)
    rss = read_csv(os.path.join(run_dir, 'rss.csv'))
    rv = outer(rss, 'rss_kib', 0.0)
    out["rss_peak_mib"] = round(max(rv) / 1024.0, 1) if rv else None
    rv4 = outer(rss, 'rss_kib', OUTER_FROM_S)
    out["rss_med_mib"] = round(statistics.median(rv4) / 1024.0, 1) if rv4 else None
    fv = outer(rss, 'footprint_kib', 0.0)                          # v0.6.1 — 없거나 빈 칸이면 None
    out["footprint_peak_mib"] = round(max(fv) / 1024.0, 1) if fv else None
    cpu = outer(read_csv(os.path.join(run_dir, 'cpu.csv')), 'proc_cpu_pct', OUTER_FROM_S)
    cpu = cpu[:-1] if len(cpu) > 2 else cpu        # 마지막 표본 = 종료 직전(부분 구간)
    out["proc_cpu_pct"] = {"med": round(statistics.median(cpu), 1), "max": round(max(cpu), 1)} if cpu else None
    threads = out["cores"]["threads"]
    out["proc_cpu_pct_norm_med"] = round(statistics.median(cpu) / threads, 1) if cpu and threads else None
    gu, g = gpu_util_of(read_csv(os.path.join(run_dir, 'gpu_util.csv')), out["mc1"], out["mc2"])
    out["gpu_util_pct"] = gu
    reduced = {"run_id": rid, "source_sha256": out["sha256"], "bench_id": d.get("bench_id"), "rep": d.get("rep"),
               "settings": s, "build": d.get("build"), "device": d.get("device"), "gpu_timer_supported": d.get("gpu_timer_supported"),
               "frames": d.get("frames"), "window_s": win, "first_entry_hitch_ms": d.get("first_entry_hitch_ms"),
               "frame_ms": [round(x, 2) for x in fm], "samples_1s": s1, "samples_every_10th": samples[::10],
               "frame_cpu_gpu_stats": {k: stats(v) for k, v in fc.items() if isinstance(v, list) and v and not isinstance(v[0], str)},
               "summary_on_device": summ, "result": d.get("result"), "conditions_launcher": cond, "content_stats": cs,
               "outer": {"rss_kib": [[float(r['t_s']), int(float(r['rss_kib']))] for r in rss if r.get('rss_kib')],
                         "footprint_kib": [[float(r['t_s']), int(float(r['footprint_kib']))] for r in rss if r.get('footprint_kib')],
                         "proc_cpu_pct": cpu, "gpu_util_pct": g,
                         "gpu_util_scope": next((r.get('scope') for r in read_csv(os.path.join(run_dir, 'gpu_util.csv')) if r.get('scope')), "")}}
    return out, reduced


# ------------------------------------------------------------------------------------------------ 설정 묶기 · 점검
def group_key(r):
    return (r["bench"], r["scene"], r["measurement"], r.get("resolution_req"), r.get("quality"), r.get("render_scale"), r.get("phase"),
            r.get("driver"))


def med_range(vals):
    v = [float(x) for x in vals if x is not None and not isinstance(x, str)]
    if not v:
        return None
    return {"med": round(statistics.median(v), 3), "min": round(min(v), 3), "max": round(max(v), 3), "n": len(v),
            "spread": round((max(v) - min(v)) / statistics.median(v), 3) if statistics.median(v) else None}


def pt_ab(cfg):
    """PERFORMANCE_PLAN §8 PT-AB — BENCH-09 A/B 짝(같은 구간·측정·창·품질)마다 Δ = (A p50 − B p50) / B p50(설정별 실행 중앙값끼리, %).
    판정 값은 여유 측정 Δ(실사용 Δ는 함께 보고), p95도 같은 방향인지. 짝 한쪽이 판정 무효(점검 걸림)면 valid = False(값은 기록)."""
    out = []
    by = {}
    for e in cfg:
        if e["bench"] != "BENCH-09" or not str(e["scene"]).startswith("puzzle:"):
            continue
        _, lay, mode = e["scene"].split(":")
        by[(mode, e["measurement"], e["resolution_req"], e["quality"], lay)] = e
    for (mode, meas, res, q, lay), a in sorted(by.items(), key=lambda kv: [str(x) for x in kv[0]]):
        if lay != "A" or (mode, meas, res, q, "B") not in by:
            continue
        b = by[(mode, meas, res, q, "B")]
        ap, bp = (a["frame_ms_p50"] or {}).get("med"), (b["frame_ms_p50"] or {}).get("med")
        a95, b95 = (a["frame_ms_p95"] or {}).get("med"), (b["frame_ms_p95"] or {}).get("med")
        delta = round((ap - bp) / bp * 100.0, 1) if ap is not None and bp else None
        d95 = round((a95 - b95) / b95 * 100.0, 1) if a95 is not None and b95 else None
        out.append({"mode": mode, "measurement": meas, "resolution_req": res, "quality": q, "a_p50": ap, "b_p50": bp, "delta_pct": delta,
                    "a_p95": a95, "b_p95": b95, "delta_p95_pct": d95,
                    "same_direction": (delta is not None and d95 is not None and (delta >= 0) == (d95 >= 0)),
                    "n_a": a["n"], "n_b": b["n"], "valid": bool(a["valid"] and b["valid"]),
                    "problems": ["A: " + x for x in a["problems"]] + ["B: " + x for x in b["problems"]],
                    "reopen_threshold_pct": 10.0})
    return out


def label(e):
    scene = scene_name(e["scene"])
    parts = [e["bench"], scene, e["measurement"]]
    if e.get("driver") not in (None, "opengl3"):
        parts.append(str(e["driver"]))
    for k in ("resolution_req", "quality"):
        if e.get(k):
            parts.append(str(e[k]))
    if e.get("render_scale") not in (None, 1.0):
        parts.append("배율 %s" % e["render_scale"])
    if e.get("phase"):
        parts.append(e["phase"])
    return " ".join(parts)


def check_config(e, rs):
    """설정 하나의 반복·편차·조건·GPU 점검 → e에 n_contract·reps_short·spread·spread_over·spread_unknown·conditions·gpu_util_pct·valid·problems"""
    n = len(rs)
    e["n_contract"] = PT_AB_CONTRACT if e["bench"] == "BENCH-09" else CONTRACT_REPS.get((e["measurement"], e["phase"] or ""), 5)
    e["reps_short"] = n < e["n_contract"]
    e["spread"] = {k: (e[k] or {}).get("spread") if n >= 2 else None for k, _ in SPREAD_LIMITS}
    e["spread_unknown"] = n < 2
    e["spread_over"] = [k for k, lim in SPREAD_LIMITS if e["spread"][k] is not None and e["spread"][k] > lim]
    c = {"n": n}
    for mc in ("mc1", "mc2"):
        c[mc + "_failed"] = sum(1 for x in rs if x[mc]["ok"] is False)
        c[mc + "_unknown"] = sum(1 for x in rs if x[mc]["ok"] is None)
    e["conditions"] = c
    bad = [x["gpu_util_pct"] for x in rs if not isinstance(x.get("gpu_util_pct"), dict)]
    if bad:
        kinds = []
        for b in bad:
            for k in ("샘플러 0", "MC-1·MC-2", "표본 없음"):
                if k in b and k not in kinds:
                    kinds.append(k)
        e["gpu_util_pct"] = "미측정(무효 %d/%d 실행 — %s)" % (len(bad), n, " · ".join(kinds) if kinds else bad[0])
        if "MC-1·MC-2" in kinds:
            e["gpu_util_pct"] = e["gpu_util_pct"][:-1] + "; MC-2 %d/%d · MC-1 %d/%d 실패, 모름 %d·%d)" % (
                c["mc2_failed"], n, c["mc1_failed"], n, c["mc2_unknown"], c["mc1_unknown"])
    else:
        gu = [x["gpu_util_pct"] for x in rs]
        e["gpu_util_pct"] = {s: med_range([x.get(s) for x in gu]) for s in ("med", "max")}
        e["gpu_util_pct"]["scope"] = gu[0].get("scope")
    p = []
    if e["reps_short"]:
        p.append("반복 수 미달 %d/%d" % (n, e["n_contract"]))
    for k, lim in SPREAD_LIMITS:
        if k in e["spread_over"]:
            p.append("편차 초과 %s %.1f %% > %d %%" % (k, e["spread"][k] * 100.0, round(lim * 100)))
    if e["spread_unknown"]:
        p.append("편차 판단 불가(n < 2)")
    if c["mc1_failed"]:
        p.append("MC-1 실패 %d/%d" % (c["mc1_failed"], n))
    if c["mc1_unknown"]:
        p.append("MC-1 기록 믿을 수 없음 %d/%d" % (c["mc1_unknown"], n))
    if c["mc2_failed"]:
        p.append("MC-2 부하 통제 실패 %d/%d" % (c["mc2_failed"], n))
    if c["mc2_unknown"]:
        p.append("MC-2 기록 없음 %d/%d" % (c["mc2_unknown"], n))
    short = sum(1 for x in rs if x.get("draw_short"))
    if short:
        p.append("창 그리기 부족 %d/%d(frames_drawn < %d %% — 잠긴 화면·가려진 창)" % (short, n, round(DRAWN_MIN_RATIO * 100)))
    if str(e["scene"]).startswith("puzzle:"):                       # P7-K: 카드 상태가 설정 이름과 다른 실행(기록이 있는 것만 — 옛 결과는 None)
        want = not str(e["scene"]).endswith("_closed")
        wrong = sum(1 for x in rs if x.get("card_open_at_ready") is not None and bool(x["card_open_at_ready"]) != want)
        if wrong:
            p.append("카드 상태 다름 %d/%d(%s이어야 함)" % (wrong, n, "열림" if want else "닫힘"))
    e["problems"] = p
    e["valid"] = not p


def boot_configs(boot_runs):
    """P7-J2 J-4 — BENCH-08 부팅 실행 → (벤치 · 장면 · 창 · 품질 · 냉/온 · 드라이버)마다 대표값(중앙값 (최소–최대, n)) + 점검.
    n = 완료 실행 수, 계약 = §1.2 냉/온 각 5(그 밖 실사용 5). 점검: 반복 수 미달 · 완료 아님 · MC-1 · MC-2 · boot_outcome이 started 아님"""
    groups = {}
    for r in boot_runs:
        if r.get("redraw"):
            continue
        k = (r["bench"], r["scene"], r.get("resolution_req"), r.get("quality"), r.get("phase") or "", r.get("driver"))
        groups.setdefault(k, []).append(r)
    out = []
    for k, rs in sorted(groups.items(), key=lambda kv: [str(x) for x in kv[0]]):
        done = [x for x in rs if x.get("result") == "COMPLETED"]
        e = {"bench": k[0], "scene": k[1], "measurement": "real_use", "resolution_req": k[2], "quality": k[3], "phase": k[4], "driver": k[5],
             "n": len(done), "n_runs": len(rs), "n_contract": CONTRACT_REPS.get(("real_use", k[4]), 5),
             "resolution_actual": sorted({str(x.get("resolution")) for x in done})}
        for f in BOOT_FIELDS:
            e[f] = med_range([(x.get("boot") or {}).get(f) for x in done])
        for f in ("bench_start_ms", "first_entry_hitch_ms", "fps_avg", "frame_ms_p99", "rss_peak_mib", "footprint_peak_mib"):
            e[f] = med_range([x.get(f) for x in done])
        p = []
        if len(done) < e["n_contract"]:
            p.append("반복 수 미달 %d/%d" % (len(done), e["n_contract"]))
        if len(rs) > len(done):
            p.append("완료 아님 %d/%d(%s)" % (len(rs) - len(done), len(rs), ",".join(sorted({str(x.get("result")) for x in rs
                                                                                          if x.get("result") != "COMPLETED"}))))
        for mc, words in (("mc1", "MC-1"), ("mc2", "MC-2")):
            bad = sum(1 for x in done if x[mc]["ok"] is False)
            unk = sum(1 for x in done if x[mc]["ok"] is None)
            if bad:
                p.append("%s 실패 %d/%d" % (words, bad, len(done)))
            if unk:
                p.append("%s 기록 없음 · 믿을 수 없음 %d/%d" % (words, unk, len(done)))
        odd = sum(1 for x in done if (x.get("boot") or {}).get("boot_outcome") not in (None, "started"))
        if odd:
            p.append("boot_outcome started 아님 %d/%d" % (odd, len(done)))
        e["problems"] = p
        e["valid"] = not p
        out.append(e)
    return out


def sweep_of(rep, scene):
    """장면 하나의 배율 스윕 {"<배율>": frame_ms_p50 중앙값, window, reduction_*} — 여유 측정 · low · 냉/온 아님 · 기본 드라이버, 배율을 바꾼 설정이 있는 창 하나"""
    sweep = {}
    swept = sorted({e["resolution_req"] for e in rep if e["measurement"] == "headroom" and e["scene"] == scene and e["quality"] == "low"
                    and e["render_scale"] not in (None, 1.0)}, key=str)
    for e in rep:
        if swept and e["measurement"] == "headroom" and e["frame_ms_p50"] and e["scene"] == scene and e["resolution_req"] == swept[0] \
                and e["quality"] == "low" and not e["phase"] and e.get("driver") in (None, "opengl3"):
            sweep[str(e["render_scale"])] = e["frame_ms_p50"]["med"]
    if swept:
        sweep["window"] = swept[0]
    if "1.0" in sweep and "0.5" in sweep and sweep["1.0"]:
        sweep["reduction_1_to_0.5_pct"] = round((sweep["1.0"] - sweep["0.5"]) / sweep["1.0"] * 100.0, 1)
    if "1.0" in sweep and "0.75" in sweep and sweep["1.0"]:
        sweep["reduction_1_to_0.75_pct"] = round((sweep["1.0"] - sweep["0.75"]) / sweep["1.0"] * 100.0, 1)
    return sweep


def make_checks(runs, cfg, plan):
    done = [r for r in runs if r.get("result") == "COMPLETED"]
    results = {}
    for r in runs:
        results[str(r.get("result"))] = results.get(str(r.get("result")), 0) + 1

    def mc_count(key):
        d = {"runs": len(done), "ok": 0, "failed": 0, "unknown": 0}
        for r in done:
            ok = r[key]["ok"]
            d["ok" if ok is True else ("failed" if ok is False else "unknown")] += 1
        return d
    mc1 = mc_count("mc1")
    mc1["skipped"] = sum(1 for r in runs if r.get("result") == "SKIPPED" and str(r.get("skip_reason", "")).startswith("MC-1"))
    mc1["methods"] = sorted({str(r["mc1"].get("method")) for r in done})
    mc2 = mc_count("mc2")
    mc2["metrics"] = sorted({str(r["mc2"]["metric"]) for r in done if r["mc2"]["metric"]})
    vals = [r["mc2"]["value"] for r in done if r["mc2"]["value"] is not None]
    mc2["value_min_med_max"] = [min(vals), statistics.median(vals), max(vals)] if vals else None
    mc2["waited_runs"] = sum(1 for r in done if (r["mc2"].get("waited_s") or 0) > 0)
    measured = sum(1 for e in cfg if isinstance(e["gpu_util_pct"], dict))
    gpu = {"configs": len(cfg), "measured_configs": measured,
           "verdict": "미측정" if measured == 0 else ("측정" if measured == len(cfg) else "일부 측정"),
           "rule": "측정 창 표본 중 0이 %d %% 넘거나 %d번 이상 연속이면 샘플러 불량, 시스템 전체 값은 MC-1·MC-2 통과 실행만(§1.2)" % (
               round(GPU_ZERO_SHARE_MAX * 100), GPU_ZERO_RUN_MAX + 1)}
    builds = sorted({r["build_key"] for r in done})
    return {"contract": {"real_use": 5, "headroom": 3, "sweep": 3, "cold": 5, "warm1": 5,
                         "source": "PERFORMANCE_PLAN §3.2(설정당 5) · §1.2(냉/온 각 5) · PT-06(여유 3 · 배율 스윕 각 3)"},
            "plan": plan, "results": results,
            "reps_short": ["%s n=%d/%d" % (label(e), e["n"], e["n_contract"]) for e in cfg if e["reps_short"]],
            "spread_over": ["%s %s" % (label(e), ", ".join("%s %.1f %%" % (k, e["spread"][k] * 100.0) for k in e["spread_over"]))
                            for e in cfg if e["spread_over"]],
            "spread_unknown": [label(e) for e in cfg if e["spread_unknown"]],
            "spread_checked_configs": sum(1 for e in cfg if not e["spread_unknown"]),
            "mc1": mc1, "mc2": mc2, "gpu_util": gpu,
            "cores": sorted({r["cores"]["threads"] for r in done if r["cores"]["threads"]}),
            "cores_missing_runs": sum(1 for r in done if not r["cores"]["threads"]),
            "builds": builds, "build_mixed": len(builds) > 1, "build_unknown": sum(1 for r in done if r["build_unknown"]),
            "invalid_configs": ["%s — %s" % (label(e), "; ".join(e["problems"])) for e in cfg if not e["valid"]],
            "stdout_error_lines": sum(r.get("stdout_errors") or 0 for r in runs)}


def main():
    session, keep = sys.argv[1], sys.argv[2]
    runs = []
    boot_runs = []
    reduced_all = {}
    base = os.path.join(session, 'runs') if os.path.isdir(os.path.join(session, 'runs')) else session
    session_builds = []
    for stamp in sorted(os.listdir(base)):
        sdir = os.path.join(base, stamp)
        if not os.path.isdir(sdir):
            continue
        session_device = read_json(os.path.join(sdir, 'device.json')) or {}
        bi = read_json(os.path.join(sdir, 'build_info.json'))
        if bi is not None:
            session_builds.append({"session": stamp, "git_commit": bi.get("git_commit"), "git_dirty": bi.get("git_dirty"),
                                   "pck_sha256": next((f.get("sha256") for f in bi.get("files", []) if str(f.get("name", "")).endswith(".pck")), None)})
        for rid in sorted(os.listdir(sdir)):
            rdir = os.path.join(sdir, rid)
            if not os.path.isdir(rdir):
                continue
            got = run_metrics(rdir, session_device)
            if got is None:
                continue
            r, red = got
            tag = r["tag"]
            r["resolution_req"] = tag.split('-')[0] if tag and tag.split('-')[0].isdigit() else None
            r["phase"] = "cold" if tag.endswith('cold') else ("warm1" if tag.endswith('warm1') else "")
            if str(r["scene"]).startswith("boot:"):
                boot_runs.append(r)                          # P7-J2 J-4 — 장면 설정 · 판정 표 밖(냉/온 표 · boot_configs만)
                continue
            runs.append(r)
            if red is not None:
                reduced_all[rid] = red
    groups = {}
    redraw_runs = []
    for r in runs:
        if r.get("result") != "COMPLETED":
            continue
        if r.get("redraw"):
            redraw_runs.append(r)                            # 진단 전용(P7-K) — 설정 · 판정 표에서 뺀다
            continue
        groups.setdefault(group_key(r), []).append(r)
    rep = []
    for k, rs in sorted(groups.items(), key=lambda kv: [str(x) for x in kv[0]]):
        e = {"bench": k[0], "scene": k[1], "measurement": k[2], "resolution_req": k[3], "quality": k[4], "render_scale": k[5],
             "phase": k[6], "driver": k[7], "n": len(rs), "resolution_actual": sorted({str(x["resolution"]) for x in rs})}
        for f in ("fps_avg", "frame_ms_p50", "frame_ms_p95", "frame_ms_p99", "frame_ms_max", "low1_fps", "hitches_50ms",
                  "first_entry_hitch_ms", "draw_calls_med", "primitives_med", "objects_med", "static_mem_peak_mib", "video_mem_peak_mib",
                  "rss_peak_mib", "rss_med_mib", "footprint_peak_mib", "proc_cpu_pct_norm_med", "load_avg_1m_before", "bench_start_ms", "nodes_med",
                  "vm_steps_p95", "vm_steps_max", "frames_at_budget", "reruns", "subviewport_px",
                  "frames_over_10ms", "frames_over_10ms_pct", "over_10ms_gap_frames_med"):
            e[f] = med_range([x.get(f) for x in rs])
        for f in ("cpu_process_ms_1s", "cpu_physics_ms_1s", "cpu_script_ms", "player_ms", "vm_sim_ms", "editor_ms", "cpu_render_ms"):
            e[f] = {s: med_range([(x.get(f) or {}).get(s) for x in rs]) for s in ("med", "p95", "max")}
        e["proc_cpu_pct"] = {s: med_range([(x.get("proc_cpu_pct") or {}).get(s) for x in rs]) for s in ("med", "max")}
        e["gpu_render_ms"] = "미지원" if all(x["gpu_render_ms"] == "미지원" for x in rs) else "일부 지원"
        e["quality_applied"] = rs[0].get("quality_applied")
        check_config(e, rs)
        rep.append(e)
    # GPU 한계 판단(여유 측정 배율 스윕 — PT-06 ②: 장면마다 low, 배율을 바꾼 설정이 있는 창 하나). 대표 = 실제 월드 허브(없으면 옛 시험 허브)
    by_scene = {}
    for sc in sorted({e["scene"] for e in rep if e["measurement"] == "headroom"}, key=str):
        sw = sweep_of(rep, sc)
        if len([k for k in sw if k[0].isdigit()]) >= 2:
            by_scene[sc] = sw
    hubs = sorted([sc for sc in by_scene if str(sc).startswith("hub:")]) + [sc for sc in by_scene if sc == "hub"]
    sweep = dict(by_scene[hubs[0]], scene=hubs[0]) if hubs else {}
    os.makedirs(keep, exist_ok=True)
    device = next((r["device"] for r in runs if r.get("device")), {})
    build = next((r["build"] for r in runs if r.get("build")), {})
    cond_txt = ''
    if os.path.exists(os.path.join(session, 'conditions_session.txt')):
        with open(os.path.join(session, 'conditions_session.txt'), errors='replace') as f:
            cond_txt = f.read()
    # 공개 저장소 — 프로세스 이름 목록은 남기지 않는다(부하·Godot 수만)
    cond_txt = "\n".join(l for l in cond_txt.splitlines() if l.startswith(("==", "load", "godot_processes", "mc")))
    plan = read_json(os.path.join(session, 'plan.json'))
    checks = make_checks(runs, rep, plan)
    summary = {"format": "boko.p2_m4_summary", "schema": 2, "device": device, "build": build, "session_builds": session_builds,
               "runs": runs, "configs": rep, "gpu_bound_sweep": sweep, "gpu_bound_sweep_by_scene": by_scene, "pt_ab": pt_ab(rep), "checks": checks,
               "boot_configs": boot_configs(boot_runs), "boot_runs": boot_runs,
               "session_conditions": cond_txt,
               "redraw_runs": [{"run_id": r["run_id"], "bench": r["bench"], "scene": r["scene"], "measurement": r["measurement"],
                                "quality": r.get("quality"), "redraw_counters": r.get("redraw_counters")} for r in redraw_runs]}
    with open(os.path.join(keep, 'summary.json'), 'w', encoding='utf-8') as f:
        json.dump(summary, f, ensure_ascii=False, indent=1)
    with open(os.path.join(keep, 'runs_reduced.json'), 'w', encoding='utf-8') as f:
        json.dump(reduced_all, f, ensure_ascii=False, separators=(',', ':'))
    with open(os.path.join(keep, 'tables.md'), 'w', encoding='utf-8') as f:
        f.write(tables(summary))
    print("runs", len(runs), "completed", sum(1 for r in runs if r.get("result") == "COMPLETED"), "configs", len(rep),
          "invalid_configs", len(checks["invalid_configs"]))
    print("sweep", sweep)


# ------------------------------------------------------------------------------------------------ 보고서 표
def scene_kind(scene):
    """§10.2 장면 행 칸 — 실제 장면 / 대리 장면 / 빈 장면 / 비교용 Mock(PT-AB 방식 B)"""
    if str(scene).startswith("puzzle:B"):
        return "비교용 Mock(방식 B)"
    if scene in ("hub", "worldmap", "menu", "soak", "soak_stages") or str(scene).startswith(("puzzle:", "hub:")):
        return "실제 장면"
    return {"standin": "대리 장면", "empty": "빈 장면"}.get(scene, str(scene))


def tables(d):
    """summary → 보고서 표(마크다운 문자열)"""
    out = []
    ck = d["checks"]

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

    def gus(e):
        gu = e["gpu_util_pct"]
        return gu if isinstance(gu, str) else "%s / %s (%s)" % (m(gu["med"]), m(gu["max"]), gu.get("scope"))

    def chk(e):
        return "; ".join(e["problems"]) if e["problems"] else "—"

    def name(e):
        drv = "" if e.get("driver") in (None, "opengl3") else " [%s]" % e["driver"]
        return _name(e) + drv

    def _name(e):
        if str(e["scene"]).startswith("puzzle:"):
            return "%s %s" % (e["bench"], SCENE_NAMES.get(e["scene"], e["scene"]))
        if str(e["scene"]).startswith("hub:"):
            return "BENCH-02 %s" % scene_name(e["scene"])
        if e["scene"] == "hub":
            return "BENCH-02 허브(실제)" if not any(str(x["scene"]).startswith("hub:") for x in cfg) else "BENCH-02 허브(옛 시험 허브 — A/B 기준)"
        if e["scene"] == "worldmap":
            return "BENCH-03 월드맵(실제 — 섬 8개)"
        if e["scene"] == "menu":
            return "BENCH-04 메뉴(실제)"
        if e["scene"] == "soak":
            return "BENCH-06 장시간(실제)"
        if e["scene"] == "soak_stages":
            return "BENCH-06 44스테이지 메모리 패스(실제 — PT-02)"
        if e["bench"] == "BENCH-01":
            return "BENCH-01 퍼즐(대리)"
        if e["bench"] == "BENCH-02":
            return "BENCH-02 허브(대리)"
        return "BENCH-00 빈 장면"

    cores = ck["cores"]
    norm_h = ("norm ÷ 측정 기기 논리 코어 %s" % "/".join(str(c) for c in cores)) if cores else "norm — 코어 수 기록 없음"

    rows = [e for e in cfg if e["measurement"] == "real_use" and not e["phase"]]
    order = {"BENCH-02 허브(실제)": 0, "BENCH-02 허브(대리)": 1, "BENCH-01 퍼즐(대리)": 2, "BENCH-00 빈 장면": 3}
    for e in cfg:
        if str(e["scene"]).startswith("hub:"):
            order.setdefault(name(e), 0)
    qorder = {"low": 0, "medium": 1, "high": 2}
    rows.sort(key=lambda e: (order.get(name(e), 4), name(e), -res_num(e["resolution_req"]), qorder.get(e["quality"], 9)))

    _p("### 프레임·draw call·메모리 (실사용 측정 — vsync 켬, max_fps 60; 값 = 중앙값 (최소–최대, n))\n")
    _p("| 장면 | 창(요청 → 실제) | 품질 | fps_avg | frame_ms p50 / p95 / p99 | low1_fps | 50 ms 넘는 프레임 | draw call | primitives | 정적 메모리 최대 MiB | RSS 최대 MiB | 점검 |")
    _p("|---|---|---|---|---|---|---|---|---|---|---|---|")
    for e in rows:
        _p("| %s | %s → %s | %s | %s | %s / %s / %s | %s | %s | %s | %s | %s | %s | %s |" % (
            name(e), e["resolution_req"] or "기본", ",".join(e["resolution_actual"]), e["quality"], mr(e["fps_avg"]),
            m(e["frame_ms_p50"]), m(e["frame_ms_p95"]), m(e["frame_ms_p99"]), mr(e["low1_fps"]), m(e["hitches_50ms"], 0),
            m(e["draw_calls_med"], 0), m(e["primitives_med"], 0), m(e["static_mem_peak_mib"]), mr(e["rss_peak_mib"]), chk(e)))

    _p("\n### CPU/GPU 사용량 (실사용 측정; ms = 실행별 중앙값 / p95 / 최대의 중앙값)\n")
    _p("| 장면 | 창 | 품질 | cpu_process_ms_1s | cpu_physics_ms_1s | cpu_script_ms (player) | cpu_render_ms | gpu_render_ms | proc_cpu_pct 중앙값 (%s) | gpu_util_pct 중앙값 / 최대 (scope) |" % norm_h)
    _p("|---|---|---|---|---|---|---|---|---|---|")
    for e in rows:
        _p("| %s | %s | %s | %s | %s | %s (%s) | %s | %s | %s (%s) | %s |" % (
            name(e), e["resolution_req"] or "기본", e["quality"], tri(e["cpu_process_ms_1s"]), tri(e["cpu_physics_ms_1s"]),
            tri(e["cpu_script_ms"]), tri(e["player_ms"], 3), tri(e["cpu_render_ms"]), e["gpu_render_ms"],
            m(e["proc_cpu_pct"]["med"]), m(e["proc_cpu_pct_norm_med"]), gus(e)))

    # 냉시작 / 온시작 — BENCH-08 부팅(p7 ⑥ · §2.2 v0.6.0 P7 초기 로딩 값, P7-J2 J-4) + 옛 BENCH-02 허브 냉/온(P2 꼴 — 그대로)
    boot = d.get("boot_configs") or []
    cw_res = sorted({e["resolution_req"] for e in cfg if e["phase"]}, key=str)
    hub_cw = [e for e in cfg if e["scene"] == "hub" and e["measurement"] == "real_use" and e["resolution_req"] in cw_res and e["quality"] == "low"]
    cw_lab = {"cold": "냉시작(새 사용자 폴더 — 셰이더 캐시 없음)", "warm1": "온시작(바로 다음 실행)", "": "온시작(행렬 실행들)"}
    _p("\n### 냉시작 / 온시작 (BENCH-08 부팅 · 옛 BENCH-02 허브 냉/온; 값 = 중앙값 (최소–최대, n) — engine_ms_at_menu = 엔진 시작 → 메인 메뉴 입력 가능, "
       "PERFORMANCE_PLAN §2.2 P7 초기 로딩 값)\n")
    _p("| 벤치 · 구분 | 창 · 품질 | n (계약) | 엔진 시작 → 메뉴 입력 engine_ms_at_menu (ms) | 셸 boot_ms | 모듈 발견 discover_cold ms | "
       "엔진 시작 → 장면 시작(bench_start, ms) | 첫 진입 끊김 first_entry_hitch_ms | fps_avg | frame_ms p99 | 점검 |")
    _p("|---|---|---|---|---|---|---|---|---|---|---|")
    if not boot and not hub_cw:
        _p("| 냉시작·온시작 | **미측정** — 이 세션에 냉/온 실행 없음(BENCH-08 부팅 · BENCH-02 냉/온) | — | — | — | — | — | — | — | — | — |")
    porder = {"cold": 0, "warm1": 1, "": 2}
    for e in sorted(boot, key=lambda e: (str(e["scene"]), -res_num(e["resolution_req"]), str(e["quality"]), porder.get(e["phase"], 9), str(e["driver"]))):
        drv = "" if e.get("driver") in (None, "opengl3") else " [%s]" % e["driver"]
        _p("| %s %s%s · %s | %s · %s | %d (%d) | %s | %s | %s | %s | %s | %s | %s | %s |" % (
            e["bench"], scene_name(e["scene"]), drv, cw_lab.get(e["phase"], e["phase"]), e["resolution_req"] or "기본", e["quality"], e["n"],
            e["n_contract"], mr(e["engine_ms_at_menu"], 0), mr(e["boot_ms"]), mr(e["discover_cold_ms"]), mr(e["bench_start_ms"], 0),
            mr(e["first_entry_hitch_ms"]), mr(e["fps_avg"]), m(e["frame_ms_p99"]), chk(e)))
    for e in hub_cw:
        _p("| BENCH-02 허브 · %s | %s · %s | %d (%d) | — | — | — | %s | %s | %s | %s | %s |" % (
            cw_lab[e["phase"]], e["resolution_req"] or "기본", e["quality"], e["n"], e["n_contract"], mr(e["bench_start_ms"], 0),
            mr(e["first_entry_hitch_ms"]), mr(e["fps_avg"]), m(e["frame_ms_p99"]), chk(e)))

    _p("\n### 여유 측정(vsync 끔·상한 없음 — 장면 비용; 값 = 중앙값 (최소–최대, n))\n")
    _p("| 장면 | 창 | 품질 | render_scale | fps_avg | frame_ms p50 / p95 / p99 | cpu_process_ms_1s | cpu_render_ms | cpu_script_ms (player) | proc_cpu_pct 중앙값 (norm) | gpu_util_pct 중앙값 / 최대 (scope) | draw call | RSS 최대 MiB | 점검 |")
    _p("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    hr = [e for e in cfg if e["measurement"] == "headroom"]
    hr.sort(key=lambda e: (order.get(name(e), 4), name(e), -res_num(e["resolution_req"]), qorder.get(e["quality"], 9),
                           -float(e["render_scale"] or 0)))
    for e in hr:
        _p("| %s | %s | %s | %s | %s | %s / %s / %s | %s | %s | %s (%s) | %s (%s) | %s | %s | %s | %s |" % (
            name(e), e["resolution_req"] or "기본", e["quality"], e["render_scale"], mr(e["fps_avg"]), m(e["frame_ms_p50"], 2),
            m(e["frame_ms_p95"], 2), m(e["frame_ms_p99"], 2), tri(e["cpu_process_ms_1s"]), tri(e["cpu_render_ms"]),
            tri(e["cpu_script_ms"]), tri(e["player_ms"], 3), m(e["proc_cpu_pct"]["med"]), m(e["proc_cpu_pct_norm_med"]), gus(e),
            m(e["draw_calls_med"], 0), mr(e["rss_peak_mib"]), chk(e)))
    # v0.6.1(D-131): 메모리 두 지표 — RSS(OS가 압축 · 스왑 몫을 빼면 떨어진다)와 footprint(혼자 쥔 메모리 — 누수 추세 · PT-03 큰 값)
    _p("\n### 메모리 — RSS · footprint 최대 (바깥 표본, MiB; 값 = 실행별 최대의 중앙값 (최소–최대, n) — PERFORMANCE_PLAN v0.6.1 footprint_mib)\n")
    _p("| 장면 | 측정 | 창 | 품질 | render_scale | RSS 최대 MiB | footprint 최대 MiB | footprint 표본 있는 실행 |")
    _p("|---|---|---|---|---|---|---|---|")
    for e in rows + hr:
        _p("| %s | %s | %s | %s | %s | %s | %s | %s / %d |" % (
            name(e), e["measurement"] + (" " + e["phase"] if e["phase"] else ""), e["resolution_req"] or "기본", e["quality"], e["render_scale"],
            mr(e["rss_peak_mib"]), mr(e["footprint_peak_mib"]), (e["footprint_peak_mib"] or {}).get("n", 0), e["n"]))
    _p("\ngpu_bound_sweep:", json.dumps(d["gpu_bound_sweep"], ensure_ascii=False))
    for sc, sw in sorted(d.get("gpu_bound_sweep_by_scene", {}).items(), key=lambda kv: str(kv[0])):
        _p("gpu_bound_sweep[%s]: %s" % (sc, json.dumps(sw, ensure_ascii=False)))

    # --- P3: 퍼즐 실제 장면 프레임 비용(스크립트 계측 구간 — vm_sim = controller.tick, editor = 화면 refresh_run_view)
    pz = [e for e in cfg if str(e["scene"]).startswith("puzzle:")]
    if pz:
        _p("\n### 퍼즐 실제 장면 — 프레임당 스크립트 비용 (ms = 실행별 중앙값 / p95 / 최대의 중앙값; VM 단계 = 실행별 p95·최대의 중앙값)\n")
        _p("| 장면 | 측정 | 창 | 품질 | vm_sim_ms (tick) | editor_ms (refresh_run_view) | cpu_script_ms | cpu_render_ms | VM 단계/프레임 p95 / 최대 | 예산(200) 찬 프레임 | 다시 실행 | SubViewport px | 점검 |")
        _p("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
        pz.sort(key=lambda e: (name(e), e["measurement"], -res_num(e["resolution_req"]), qorder.get(e["quality"], 9)))
        for e in pz:
            _p("| %s | %s | %s | %s | %s | %s | %s | %s | %s / %s | %s | %s | %s | %s |" % (
                name(e), e["measurement"], e["resolution_req"] or "기본", e["quality"], tri(e["vm_sim_ms"], 3), tri(e["editor_ms"], 3),
                tri(e["cpu_script_ms"]), tri(e["cpu_render_ms"]), m(e["vm_steps_p95"], 0), m(e["vm_steps_max"], 0),
                m(e["frames_at_budget"], 0), m(e["reruns"], 0), m(e["subviewport_px"], 0), chk(e)))
    if d.get("pt_ab"):
        _p("\n### PT-AB 퍼즐 3D 배치 A/B (BENCH-09 — Δ = (A p50 − B p50) / B p50, 설정별 실행 중앙값끼리; 판정 값 = 여유 측정, 재검토 문턱 +10 %)\n")
        _p("| 구간 | 측정 | 창 | 품질 | A p50 ms (n) | B(Mock) p50 ms (n) | Δ p50 | A p95 | B p95 | Δ p95 | 같은 방향 | 점검 |")
        _p("|---|---|---|---|---|---|---|---|---|---|---|---|")
        for x in d["pt_ab"]:
            _p("| %s | %s | %s | %s | %s (%d) | %s (%d) | %s | %s | %s | %s | %s | %s |" % (
                AB_MODE_NAMES.get(x["mode"], x["mode"]), x["measurement"], x["resolution_req"] or "기본", x["quality"],
                x["a_p50"], x["n_a"], x["b_p50"], x["n_b"], ("%+.1f %%" % x["delta_pct"]) if x["delta_pct"] is not None else "—",
                x["a_p95"], x["b_p95"], ("%+.1f %%" % x["delta_p95_pct"]) if x["delta_p95_pct"] is not None else "—",
                "예" if x["same_direction"] else "아니오", "; ".join(x["problems"]) if x["problems"] else "—"))

    # --- P4-D CR-J2-4: 실행별 10 ms 넘는 프레임(주기적 끊김은 p50·p95로 늦게 보인다 — 기록용 칸, 판정 아님)
    done = [r for r in d["runs"] if r.get("result") == "COMPLETED"]
    if done:
        _p("\n### 실행별 10 ms 넘는 프레임 (frame_ms > %.0f ms — 수 · %% · 몰림 간격 = 이웃한 두 초과 프레임 사이 프레임 수 중앙값 / 최솟값; 기록용, 판정 아님)\n" % OVER_MS)
        _p("| 실행 | 측정 | 창 | 품질 | 프레임 | 10 ms 넘는 프레임 수 | % | 몰림 간격 중앙값 / 최소 (프레임) |")
        _p("|---|---|---|---|---|---|---|---|")
        for r in sorted(done, key=lambda x: str(x.get("run_id"))):
            gm, gn = r.get("over_10ms_gap_frames_med"), r.get("over_10ms_gap_frames_min")
            _p("| %s | %s | %s | %s | %s | %s | %s | %s |" % (
                r.get("run_id"), r.get("measurement"), r.get("resolution_req") or "기본", r.get("quality"), r.get("frames"),
                "—" if r.get("frames_over_10ms") is None else r["frames_over_10ms"],
                "—" if r.get("frames_over_10ms_pct") is None else "%.2f" % r["frames_over_10ms_pct"],
                "—" if gm is None else ("%g / %g" % (gm, gn))))

    # --- P7-K: 다시 그리기 계수(진단 전용 — 판정 표에 넣지 않았다)
    if d.get("redraw_runs"):
        _p("\n### 다시 그리기 계수 (진단 전용 — `--redraw-counters` 실행, 판정 · 설정 표에서 뺌; 초당 횟수, 경로 = 장면 루트 기준)\n")
        _p("| 실행 | 장면 | 측정 | 창 s | 센 노드 | draw/s 합 | resized/s 합 | draw/s 상위 3 | resized/s 상위 3 |")
        _p("|---|---|---|---|---|---|---|---|---|")
        for x in d["redraw_runs"]:
            rc = x.get("redraw_counters") or {}

            def top3(rows, key):
                return "<br>".join("%s (%s) %s" % (t.get("path"), t.get("class"), t.get(key)) for t in (rows or [])[:3]) or "—"
            _p("| %s | %s | %s | %s | %s | %s | %s | %s | %s |" % (
                x["run_id"], scene_name(x["scene"]), x["measurement"], rc.get("window_s"), rc.get("nodes_counted"), rc.get("total_draw_per_s"),
                rc.get("total_resized_per_s"), top3(rc.get("top"), "draw_per_s"), top3(rc.get("top_resized"), "resized_per_s")))

    # --- §10.2 장면 행: 미측정 행을 지우지 않는다(B-09) — 이 세션에 없는 벤치는 "미측정"으로 남긴다
    _p("\n### §10.2 장면 행 (미측정 행을 지우지 않는다 — 보고서 CPU/GPU 표·목표 대비 표에 그대로)\n")
    _p("| 벤치 | 이름 | 이 세션 | 설정 수 · 실행 수 |")
    _p("|---|---|---|---|")
    for bid, title in BENCH_ROWS:
        got = [e for e in cfg if e["bench"] == bid]
        if got:
            kinds = sorted({scene_kind(e["scene"]) for e in got})
            _p("| %s | %s | 측정(%s) | %d · %d |" % (bid, title, ", ".join(kinds), len(got), sum(e["n"] for e in got)))
        else:
            _p("| %s | %s | **미측정** — 이 세션 계획에 없음(이유는 보고서에: 예 \"BENCH-03 월드맵 = P5\", \"BENCH-04 메뉴 = P2 범위 밖\") | 0 · 0 |" % (bid, title))

    # --- 측정 품질 점검(자동 — 보고서는 이 줄들을 그대로 옮긴다. 손으로 "없음"이라 쓰지 않는다)
    _p("\n### 측정 품질 점검 (자동 — PERFORMANCE_PLAN §3.1·§3.2·§1.2·PT-06, summarize_bench.py)\n")
    c = ck["contract"]
    _p("- 계약 반복 수: 실사용 설정당 %d · 냉/온 각 %d · 여유 측정 %d · 배율 스윕 각 %d (%s)" % (c["real_use"], c["cold"], c["headroom"],
                                                                                    c["sweep"], c["source"]))
    if ck["plan"]:
        _p("- 이 세션의 계획(plan.json): `%s`" % json.dumps(ck["plan"].get("reps", ck["plan"]), ensure_ascii=False))
    _p("- 반복 수 미달: %s" % (("%d개 설정 — " % len(ck["reps_short"])) + " · ".join(ck["reps_short"]) if ck["reps_short"] else "없음"))
    if ck["spread_over"]:
        _p("- 편차 초과(fps_avg > 15 %% · rss_peak_mib > 10 %% — 모든 설정, 여유 측정 포함): %d개 설정 — %s" % (
            len(ck["spread_over"]), " · ".join(ck["spread_over"])))
    else:
        _p("- 편차 초과: 없음(fps_avg 15 %% · rss_peak_mib 10 %% — 판단한 설정 %d개 전부, 여유 측정 포함)" % ck["spread_checked_configs"])
    _p("- 편차 판단 불가(n < 2): %s" % (" · ".join(ck["spread_unknown"]) if ck["spread_unknown"] else "없음"))
    m1 = ck["mc1"]
    _p("- MC-1 다른 Godot·BoKo 실행 파일 0: 실행 %d개 중 통과 %d · 실패 %d · 기록 믿을 수 없음/없음 %d(옛 런처 명령줄 셈 — N-D13) · "
       "런처가 MC-1로 건너뜀(SKIPPED) %d · 셈 방법 %s" % (m1["runs"], m1["ok"], m1["failed"], m1["unknown"], m1["skipped"],
                                                    ",".join(m1["methods"]) or "—"))
    m2 = ck["mc2"]
    rng = m2["value_min_med_max"]
    _p("- MC-2 부하(%s; 기준 macOS·Windows cpu_load_pct_10s_before ≤ 15 %% · Linux load_avg_1m_before ≤ 1.0): 실행 %d개 중 통과 %d · **부하 통제 실패 %d** · 기록 없음 %d"
       " · 기다린 실행 %d%s" % (",".join(m2["metrics"]) or "기록 없음", m2["runs"], m2["ok"], m2["failed"], m2["unknown"], m2["waited_runs"],
                             (" · 값 최소 %.2f · 중앙값 %.2f · 최대 %.2f" % tuple(rng)) if rng else ""))
    g = ck["gpu_util"]
    _p("- GPU 사용률 대체 지표(gpu_util_pct): **%s** — 유효 설정 %d/%d (규칙: %s)" % (g["verdict"], g["measured_configs"], g["configs"], g["rule"]))
    _p("- CPU 정규화: proc_cpu_pct_norm = proc_cpu_pct ÷ %s" % (("측정 기기 논리 코어 %s(결과 device.threads)" % "/".join(str(x) for x in cores))
                                                         if cores else "코어 수 기록 없음 → norm 미계산"))
    if ck["cores_missing_runs"]:
        _p("  - 코어 수 기록 없음 실행: %d" % ck["cores_missing_runs"])
    _p("- 빌드(MC-6): %s%s%s" % (" · ".join(ck["builds"]) or "—", " — **빌드 섞임**(한 표에 섞지 않는다)" if ck["build_mixed"] else "",
                              (" · 빌드 모름(커밋·dirty·출처 없음) 실행 %d" % ck["build_unknown"]) if ck["build_unknown"] else ""))
    for sb in d.get("session_builds", []):
        _p("  - 세션 %s build_info.json: 커밋 %s · dirty %s · PCK SHA-256 %s" % (sb["session"], sb["git_commit"], sb["git_dirty"], sb["pck_sha256"]))
    _p("- 판정 무효 설정(위 점검 하나라도 걸림 — 유효 측정처럼 쓰지 않는다): %s" % (
        ("%d개\n" % len(ck["invalid_configs"])) + "\n".join("  - " + x for x in ck["invalid_configs"]) if ck["invalid_configs"] else "없음"))
    _p("- 결과: %s" % json.dumps(ck["results"], ensure_ascii=False, sort_keys=True))
    _p("- stdout·stderr ERROR 줄 합: %d" % ck["stdout_error_lines"])
    _p("\ndevice:", json.dumps(d["device"], ensure_ascii=False))
    _p("build:", json.dumps(d["build"], ensure_ascii=False))
    return "\n".join(out) + "\n"


if __name__ == '__main__':
    main()
