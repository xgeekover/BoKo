#!/usr/bin/env python3
"""BoKo 성능 판정 스크립트 — PERFORMANCE_PLAN §2.1 T-5 · §8 PT-01(첫 판정 = P4, **게이트 아님** — §10.1 P4 행 "기록·예산 대조(경고)").
표준 라이브러리만, `python3 -I`.

  python3 -I tools/performance/judge_perf.py pt01 <결과 폴더…> [--out <폴더>] [--budgets <budgets.json>] [--budget-ms <ms>] [--reps 5]

입력 = BENCH-05(월드 전환 대본) 실행 결과 `boko.perf_result`(§7.2) JSON — 폴더를 재귀로 찾는다(파일 이름 무관, `format`으로 가림).
예산 = `tests/performance/budgets.json` `transitions_ms`(PERFORMANCE_PLAN §5.8 사본 — world_enter_ms·stage_enter_ms·stage_exit_ms, P4-D CR-D2).
  `--budgets`로 다른 파일, `--budget-ms`로 world_enter_ms만 덮어쓴다(시험·점검용). 칸이 없으면 사용법 오류(2) — 사본 상수로 대신하지 않는다.
PT-01이 읽는 칸(BENCH-05 실행기 tests/performance/bench/bench_transition.gd가 쓴다 — 계약 N-D08, P4-I2):
  · `transitions[]`: {"kind": "world_enter"|"stage_enter", "metric": "world_enter_ms"|"stage_enter_ms"|"stage_exit_ms", "world": id,
      "entry": "first"|"return"|"cross", "ms": 수, "ok": bool,
      "stale_cached": [이전 월드 전용 경로 중 ResourceLoader.has_cached()가 참인 것], "core_reloads": Core 범위 재로드 수,
      "before": {"static_mib", "rss_mib", "resource_count"}, "after": {…}} — PT-01 = kind world_enter 행(퍼즐에서 돌아온 재진입 = entry return,
      metric stage_exit_ms). metric이 없으면 kind로 정한다(world_enter → world_enter_ms)
  · (`transitions`가 없으면) `marks[]` 짝: `world_enter_request {world, entry}` → 다음 `hub_interactive {world}`(t_ms 차이 = world_enter_ms,
    정확 검사 칸 없음 = "검사 기록 없음"으로 판정 불가)
  · `device.class`(low·normal·floor — 기준 기기) · `result`(COMPLETED가 아니면 진입 실패로 센다 — §7.2)
판정(§8 PT-01 통과 기준):
  · **정확**: 이전 월드 전용 경로 has_cached = false 전부 · Core 범위 재로드 0 · 진입 실패 0 — 하나라도 어기면 NOT_MET
  · **예산**: (월드, 진입 종류)마다 world_enter_ms 중앙값 ≤ 3 s(§5.8 — RD-LOW 추정 예산). 기준 기기(class low)에서만 달성/미달,
    그 밖(M4 등)은 "참고"(REFERENCE_ONLY — 결과 꼬리표 "실측 M4, 기준 기기 아님")
  · 반복: (월드, 진입 종류)마다 5회(실행마다 새 프로세스) — 모자라면 "반복 수 미달"(판정은 내되 표시)
  · 월드별 메모리 측정표(PERF-018): 진입 전후 static_mib·rss_mib·resource_count 중앙값
전환 예산 대조(§5.8 · §10.1 P4 "예산 대조(경고)" — PT-01 판정에 들지 않는다): `transitions[]` 모든 행을 (metric, 월드, 진입, 스테이지)마다 중앙값으로
  모아 budgets.json의 그 metric 예산과 대조 — 넘으면 over(경고). 표준 출력 줄 `TRANSITION_BUDGETS: ok|over|- rows=<n> over=<k> device=<class>`
  (기준 기기 아닌 값은 참고 — PT-01과 같은 규칙)
출력: <out>/pt01.json · pt01.md, 표준 출력 마지막 줄
  `PT01_RESULT: MET|NOT_MET|REFERENCE_ONLY|NO_DATA exact=ok|fail|unknown budget=ok|over|- reps=ok|short device=<class> transitions=<n>`
  종료 코드 = 0(판정을 냈음 — 게이트 아님) · 2(사용법 오류). NOT_MET도 0 — 이 도구는 기록·대조용이고 게이트는 사람이 본다(P4).

**P7(v0.6.0 · v0.6.1 — PERFORMANCE_PLAN §8 머리 입출력 계약 + D-131 footprint, 구현 Phase 7 단계 1 P7-L)**:
  python3 -I tools/performance/judge_perf.py pt03|pt04|pt05|pt06 <결과 폴더…> [--out <폴더>] [--budgets <budgets.json>]
  --out 기본 = 첫 입력 폴더(경로에 `_P7`이 있을 때 — §7.3 세션 이름 <YYYY-MM-DD>_<device_id>_P7_<plan>_<commit7>), 없으면 그 아래 judge_P7/.
  E 게이트(check_required_tests.py --evidence --phase 7 — P7-T C-T-3)는 docs/release/perf 아래 경로에 `_P7`이 든 pt0N.json만 찾는다
  (--out에 _P7이 없으면 표준 오류에 경고).
  입력 = 결과 폴더들(재귀, `format`으로 가림 — 기기 · 계획이 섞여도 됨) + 같은 실행 폴더의 런처 파일(rss.csv · cpu.csv · gpu_util.csv · conditions.json ·
  stdout.log · timeout.json) + BENCH-06 `soak_checkpoints.jsonl`(결과 JSON이 없어도 — 크래시). 기기(device_id · class)마다 행.
  판정 값 = MET · NOT_MET · UNDECIDABLE · REFERENCE_ONLY · NO_DATA(pt06 = 보고형 COMPLETE · INCOMPLETE · NO_DATA) + reason[] + evidence[](입력 폴더 기준
  상대 경로). 달성 · 미달 = class low만(P7 기준 기기 — D-128), approx → REFERENCE_ONLY approx, 그 밖(ref_dev 등) → REFERENCE_ONLY not_reference_device,
  normal 결과가 없으면 그 행을 UNDECIDABLE no_reference_device로 남긴다(pt03 · pt04 · pt06 — 계획된 판정 불가). **PT-05 예외**: 기기 행마다 그 OS 몫을
  판정한다(M4 = macOS 몫 — approx만 참고). 예산 대조(경고) = budgets.json runtime_budgets(`budget` 열 — 판정에 들지 않음).
  출력 = <out>/pt0N.json(format boko.pt0N_verdict) · pt0N.md · 표준 출력 `PT0N_RESULT: …`(기기 행마다 한 줄 — 기준 기기 low 행이 **마지막 줄**, 줄 끝 id=<device_id>).
  · pt03: BENCH-01~06(실사용 · 완료 실행 + soak 실행 전체) 장면 · 월드 · 해상도 · 품질 행 × {판정 값 = 실행마다 max(RSS 최대, footprint 최대)의 중앙값
    (v0.6.1 — rss.csv footprint_kib 열, 한 실행이라도 없으면 RSS만 = memory_basis rss_only) · RSS · footprint 대표(최대) · 정적(0 = 릴리스 미지원) · 비디오 ·
    텍스처 · RSS+비디오}. 행 ≤ 1024 MiB → MET, 편차 > 10 % → UNDECIDABLE unstable, 600 MiB(runtime_budgets rss_design_cap_mib) 넘음 = 경고.
    기기 MET = BENCH-01~06 모두 있음(빠지면 UNDECIDABLE scenes_missing)
  · pt04: BENCH-01~04 실사용 · 판정 품질(low = low, normal = medium) 행: fps_avg(결과 summary) · low1_fps(frame_ms에서 §1.2 — 100틀 미만 = 표본 부족)
    중앙값 vs OD-29 기본값(low 30 · 24 / normal 60 · 48), 5회 미만 reps_short · 편차(fps 15 % · RSS 10 %) unstable · 가장 나쁜 실행 < 90 % = unstable_worst
    표시, 58.8 = 참고 열 reference_0_98. 창이 덜 그린 실행(frames_drawn < 90 %) · 완료 아닌 실행 · (P7-P) 부하 통제 실패(MC-2) 실행은 무효로 셈
  · pt05: soak 실행마다 L-1 ~ L-6 · 안정성(결과 COMPLETED · timeout.json 없음 · stdout ERROR 줄 · presentation_timeout · HOOK_ — 검사점 누계와 큰 쪽).
    기준 = 3번째 바퀴, RSS = 검사점 t_ms ↔ rss.csv t_s 가장 가까운 표본(± 2.5 s, 없으면 검사점 rss_mib), footprint = rss.csv footprint_kib 가장 가까운
    표본(± 8 s — macOS 15 s 간격 허용). L-4 · L-5는 RSS와 footprint에 같은 한도 · 둘 다 만족(v0.6.1 D-131), footprint가 없으면 footprint_missing →
    L-4 · L-5 판정 불가. L-4 기울기 = 최소제곱(시간 축 = t_ms), 20바퀴 ·
    2 h가 안 되면 참고(reference_*). 확정 어김(L-1 · L-2 · L-3 · L-5 · L-6 · 안정성)은 바퀴가 모자라도 NOT_MET, 아니면 20바퀴 미만 laps_short ·
    2 h 미만 duration_short · 정적 메모리 0(릴리스 템플릿) static_unsupported · footprint_missing → UNDECIDABLE
  · pt06: BENCH-01~04 실사용 · 여유 행 × §1.3 묶음(cpu_process_ms_1s · cpu_physics_ms_1s · cpu_script_ms(+vm_sim · player · editor · hook) · cpu_render_ms ·
    gpu_render_ms 또는 미지원 · proc_cpu_pct(_norm) · gpu_util_pct — 측정 창 = 결과 표식 bench_measure_start + window_s) 중앙값 · p95 · 최대, 스윕
    BENCH-01 · 02 여유 × 배율 1.0 · 0.75 · 0.5 frame_ms_p50 감소율 → 병목(≥ 25 % GPU · ≤ 5 % CPU), 칸이 다 있으면 COMPLETE(빠진 칸 목록 = gaps)

**v0.6.2(PERFORMANCE_PLAN 0.6.2 · Queen D-134 · D-135 — Phase 7 단계 1 P7-J 후속)**:
  · 퍼즐 카드(P7-K 변경 요청 9): 실행 이름 종류 `puzzle<A|B>_<run|edit>[_closed]` · 결과 `content_stats.card`(요청 값 — 이름보다 먼저) ·
    `card_open_at_ready`를 읽는다. 카드 정보가 없는 BENCH-01 실행(옛 결과)은 카드 열림(`card_source = default` — §7.1 기본 open).
    퍼즐 실제 장면 변형 = `puzzle:<A|B>:<run|edit>`(settings.puzzle_layout · puzzle_mode), 장면 키 = 변형 + 닫힘이면 `_closed`.
    pt03 · pt04 · pt06은 카드 열림 · 닫힘을 **다른 설정으로 따로 묶는다**(한 표본으로 섞지 않음). pt06 스윕(② — 열림만, D-134 Q-K-4)은 닫힘 실행을 뺀다.
  · pt04 퍼즐(D-134): BENCH-01 판정 행을 카드 설정마다 계산(`role = card_part`)하고, 판정 칸 = 둘 중 나쁜 쪽인 행(`role = puzzle_worst` ·
    `worst_card` · `by_card{open, closed}` 두 값 모두). 한쪽만 있으면 그 값으로 판정 + `card_missing=<open|closed>`(행 칸 · 표시). 결과의
    `card_open_at_ready`가 요청과 다른 실행(열림인데 카드가 안 떴음 · 닫힘인데 떠 있음)은 판정에서 빼고 `card_mismatch_runs`로 센다 —
    pt03 · pt06도 같은 규칙(Queen 결정: 설정 이름이 틀린 실행은 어느 표에도 넣지 않는다 · 행 · 기기 `card_mismatch_runs`, pt06 스윕도 뺌).
  · pt05 정적 메모리(D-135 ①): 기준 뒤 검사점 `static_mib`가 모두 0이거나 없으면(릴리스 템플릿) L-4 · L-5 정적 칸 = UNDECIDABLE
    `static_unavailable`(칸 상태 `unavailable` — 묶음 판정에서 뺌) → L-4 · L-5는 RSS · footprint(· 객체) 칸만으로 판정. D-135 ② 20바퀴 · 2 h 미만
    L-4 기울기 = 참고(reference_*) — 그대로.
  · 판정 줄(§8 머리 v0.6.2): 기기 등급 행마다 한 줄, 마지막 줄 `device=low`. 자료 없는 등급도 줄을 낸다 — pt03 · pt04 normal = UNDECIDABLE
    no_reference_device(D-128) · pt06 normal = NO_DATA no_reference_device(보고형) · pt05 · pt02 = NO_DATA(기기 등급 판정 규칙의 예외 — 아래).
  · pt02(D-135 ④ — PT-02 허브 노드 수, 새 하위 명령):
      python3 -I tools/performance/judge_perf.py pt02 <결과 폴더…> [--out <폴더>]
    입력 = BENCH-06 스테이지 패스(`--soak-pass=stages`) 실행 폴더의 `soak_stage_pass.jsonl`(줄 = `boko.soak_stage_row` — kind
    map_start · hub_first · hub_after_stage · map_end, 결과 JSON이 없어도 — 크래시) + 결과 `soak.stage_pass[]`. 월드마다 기준 = 그 허브 **두 번째 진입**
    (첫 hub_after_stage) node_count — 첫 진입(hub_first)은 참고 값. 그 뒤 진입이 기준보다 크면 NOT_MET(increased), 작으면 통과 + `decreased` 표시와
    값, 모든 줄 orphan_nodes = 0. 패스가 끝나지 않았으면(결과 COMPLETED · map_end 없음) UNDECIDABLE pass_incomplete, 허브 진입이 한 번뿐인 월드 =
    UNDECIDABLE baseline_missing. 정확 기준이라 **기기와 무관**(P7-L N-L07 — M4 1회) → 자료가 있는 기기 행은 등급과 상관없이 MET · NOT_MET.
    시간 예산(stage_enter_ms 등)은 pt01 몫 — pt02는 노드 · orphan만. 출력 pt02.json(format boko.pt02_verdict) · pt02.md ·
    `PT02_RESULT: <값> device=<class> worlds=<n> increased=<k> decreased=<m> id=<device_id>`(k · m = 늘어난 · 줄어든 진입이 있는 월드 수).
    **게이트 값(Queen 결정)** = 자료가 있는 기기 행 가운데 가장 나쁜 값(NO_DATA 행은 뺌) — pt02.json `overall{verdict, devices}` + 표준 출력
    `PT02_OVERALL: <값> devices=<자료 있는 등급 목록|->`(마지막 줄 device=low 바로 앞 — 마지막 줄 규칙은 그대로)

**v0.6.4(PERFORMANCE_PLAN 0.6.4 · D-143 Q-M-6 — Phase 7 단계 3 P7-J2: 판정 규칙은 그대로, 도구가 정본 입력대로 읽게)**:
  · J-1 pt01: 입력 = BENCH-05 월드 전환 대본 결과만(§8 PT-01). bench_id가 BENCH-05가 아닌 결과(BENCH-02 허브 진입 표식 · BENCH-08 등)와 BENCH-05 P6 부분
    (settings.p6 — p7 ⑦)은 빼고 pt01.json `excluded_runs{까닭: 수}` · `results_read`로 남긴다(bench_id 없는 옛 결과는 그대로). 표준 출력 꼴 그대로
  · J-2 pt04: 세션 plan.json(format boko.bench_plan — 실행 폴더에서 위로 4단계 안)이 p7이면 실행 이름 창 태그 = res_of(p7_small_window)
    (≠ res_of(p7_window))인 BENCH-01 · 02 실행 = ⑧ 최소 창(§2.4 참고) → 행 plan_part small_window · 판정 "-" · reference_small_window, 반복 수는
    planned_reps(plan reps.small_window)와 대조(모자라면 reps_below_plan). 기기 행 small_window_rows. plan.json이 없으면 예전 동작
  · J-3 pt06: 스윕 ②는 품질 low만(§2.4 ② — 0.75 점 = ① 여유 low 기본 배율). 다른 품질 여유 실행(③ medium 배율 1.0)은 스윕에서 빼고 other_quality_runs

**P7-P(Phase 7 단계 6 — R-α L · D-155: 판정 규칙은 그대로, 있던 규칙을 PT-04에도)**:
  · pt04: 실행 폴더 conditions.json이 부하 통제 실패(`load_control_failed: true` 또는 `load_ok: false` — §3.1 MC-2 "판정 무효")인 실행은
    무효(invalid_runs)로 빼고 행 · 기기 `load_failed_runs`로 따로 센다(md 칸 "n (무효 — 부하 k · 카드 다름)"). 예전에는 pt06 gpu_util 칸만 뺐다.
    conditions.json이 없는 옛 결과는 예전 동작. 다른 명령(pt01 · pt03 · pt05 · pt06 그 밖 칸)은 바꾸지 않았다(메모 PHASE7_NOTES_P.md — Queen 결정 요청)

**확정 예산 대조(P7-P 후속 — Queen D-157 Q-P-5 · REQ-PERF-015 · PERFORMANCE_PLAN §5.8 v0.6.6)**: budgets.json에서 `severity: fail`인 예산
  (`transitions_severity` — 전환 세 행 · `runtime_budgets.items[].severity`)을 **기준 기기 등급(low · normal) 실행에서만** 따로 대조한다 —
  ref_dev(M4) · approx 등 다른 등급은 대조하지 않고(skipped_devices) 경고 열 그대로. **PT 판정 · 표준 출력 PT 줄 · 종료 코드는 바꾸지 않는다**.
  대조 코드가 있는 명령만: pt01(전환 세 행 = 전환 예산 표 행 중앙값 · BENCH-08 결과 = `boot_to_menu_ms_cold|warm`(content_stats.engine_ms_at_menu
  중앙값 — 엔진 시계, 바깥 시계 기록 없음) · `module_discover_ms`(content_stats.discover_cold.ms 중앙값, 냉 · 온 부팅 따로 — 나쁜 쪽). BENCH-08은
  PT-01 입력 밖 그대로(excluded_runs) — 예산 대조만) · pt03(`rss_design_cap_mib` = 행 판정 값 · `video_mem_mib` = 행 비디오 최대) · pt06(§1.3 다섯 —
  행 칸 p95 · 중앙값). 예산마다 = 그 기기 행들 가운데 가장 나쁜 값 → MET(≤ 한도) · NOT_MET(넘는 행 하나라도) · NO_DATA(값 없음 — 미지원 문자열이면
  그 값). 출력 = <cmd>.json `budget_check{rule, classes, fail_budgets, items[], counts, skipped_devices}` · .md 절 · 표준 출력 PT 줄 **앞에**
  `BUDGET_CHECK: MET|NOT_MET|NO_DATA budget=<이름> value=<값|-> max=<한도> unit=<단위> device=<class> id=<device_id> source=<가장 나쁜 행>`
  (예산 × 기준 기기 한 줄 — warn 예산 · 다른 등급은 줄 없음, 마지막 줄 규칙 그대로)
"""
import csv
import json
import math
import os
import re
import statistics
import sys

BUDGETS_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "tests", "performance", "budgets.json")
BUDGET_KEYS = ("world_enter_ms", "stage_enter_ms", "stage_exit_ms")   # budgets.json transitions_ms(§5.8)
KIND_METRIC = {"world_enter": "world_enter_ms", "stage_enter": "stage_enter_ms", "stage_exit": "stage_exit_ms"}
CONTRACT_REPS = 5                  # §8 PT-01 "각 5회(실행마다 새 프로세스)"
REFERENCE_CLASSES = ("low",)       # 예산 달성/미달은 RD-LOW에서(§1.1·§5.8)
ENTRY_KINDS = ("first", "return", "cross")


def load_budgets(path):
    """budgets.json → {metric: ms}. 파일·칸이 없으면 ValueError(사본 상수로 대신하지 않는다)"""
    try:
        with open(path, encoding="utf-8") as f:
            d = json.load(f)
    except (OSError, ValueError) as e:
        raise ValueError("cannot read budgets file: %s" % e)
    tm = d.get("transitions_ms") if isinstance(d, dict) else None
    if not isinstance(tm, dict):
        raise ValueError("budgets file has no transitions_ms table")
    out = {}
    for k in BUDGET_KEYS:
        v = tm.get(k)
        if not isinstance(v, (int, float)) or isinstance(v, bool) or v <= 0:
            raise ValueError("budgets file transitions_ms.%s missing or not a positive number" % k)
        out[k] = float(v)
    return out


def metric_of(t):
    return t.get("metric") or KIND_METRIC.get(t.get("kind"))


# ---------------------------------------------------------------------------------------------- 확정 예산 대조(D-157 — 머리 주석)
BUDGET_CHECK_CLASSES = ("low", "normal")   # 확정(fail) 예산 대조 = 기준 기기 등급 실행만(ref_dev · approx 등은 대조 안 함 — 경고 그대로)
BUDGET_CHECK_RULE = ("budgets.json severity fail 예산만 · 기준 기기 등급(low · normal) 실행만 · 예산마다 가장 나쁜 행 값 vs 한도 — "
                     "PT 판정 · 종료 코드 밖(Queen D-157 · PERFORMANCE_PLAN §5.8 v0.6.6)")
BOOT_BENCH = "BENCH-08"
BOOT_KIND_RE = re.compile(r"-(cold|warm)\d*$")          # 런처 실행 이름 끝 …-low-cold · …-low-warm1(p7m_ab_table.py와 같은 가름)
PT01_BUDGET_NAMES = BUDGET_KEYS + ("boot_to_menu_ms_cold", "boot_to_menu_ms_warm", "module_discover_ms")
PT03_BUDGET_NAMES = ("rss_design_cap_mib", "video_mem_mib")


def load_budget_table(path):
    """budgets.json → {예산: {max, unit, severity, source}} — transitions_ms(심각도 = transitions_severity, 없으면 warn) + runtime_budgets.items.
    읽지 못하거나 표가 없으면 그 몫만 빈다(대조 없음 — 각 명령의 예산 읽기 · 사용법 오류 규칙은 그대로)"""
    try:
        with open(path, encoding="utf-8") as f:
            d = json.load(f)
    except (OSError, ValueError):
        return {}
    if not isinstance(d, dict):
        return {}
    out = {}
    tm = d.get("transitions_ms")
    sev = d.get("transitions_severity") if isinstance(d.get("transitions_severity"), dict) else {}
    if isinstance(tm, dict):
        for k in BUDGET_KEYS:
            v = tm.get(k)
            if isinstance(v, (int, float)) and not isinstance(v, bool):
                out[k] = {"max": float(v), "unit": "ms", "severity": str(sev.get(k, "warn")), "source": "PERFORMANCE_PLAN §5.8"}
    rb = d.get("runtime_budgets")
    items = rb.get("items") if isinstance(rb, dict) else None
    if isinstance(items, dict):
        for k, v in items.items():
            if isinstance(v, dict) and isinstance(v.get("max"), (int, float)) and not isinstance(v.get("max"), bool):
                out[k] = {"max": float(v["max"]), "unit": str(v.get("unit", "")), "severity": str(v.get("severity", "warn")),
                          "source": str(v.get("source", ""))}
    return out


def _fmt_num(x):
    if isinstance(x, bool) or not isinstance(x, (int, float)):
        return "-" if x is None else str(x)
    return ("%.3f" % x).rstrip("0").rstrip(".")


def make_budget_check(table, compared, per):
    """compared = 이 명령에 대조 코드가 있는 예산 이름, per = {(device_id, class): {예산: [(값, 출처, 근거[])…]}}(값 = 수 또는 "미지원" 같은 글).
    fail 예산 × 기준 기기 등급 기기마다 한 항목 — 가장 나쁜 수 값으로 MET · NOT_MET, 수가 없으면 NO_DATA"""
    fails = [n for n in compared if (table.get(n) or {}).get("severity") == "fail"]
    items = []
    skipped = []
    for key in sorted(per):
        dev, cls = key
        if cls not in BUDGET_CHECK_CLASSES:
            skipped.append({"device_id": dev, "class": cls, "reason": class_note(cls) or "not_reference_device"})
            continue
        for n in fails:
            b = table[n]
            cands = per[key].get(n, [])
            nums = [c for c in cands if isinstance(c[0], (int, float)) and not isinstance(c[0], bool)]
            item = {"budget": n, "device_id": dev, "class": cls, "max": b["max"], "unit": b["unit"], "budget_source": b["source"],
                    "rows": len(nums)}
            if not nums:
                txt = sorted({str(c[0]) for c in cands if isinstance(c[0], str)})
                item.update({"status": "NO_DATA", "value": txt[0] if txt else None, "source": "-", "over_rows": 0, "over_sources": [],
                             "evidence": [], "reason": "no_numeric_value" if txt else "no_rows"})
            else:
                worst = max(nums, key=lambda c: c[0])
                over = [c for c in nums if c[0] > b["max"]]
                item.update({"status": "NOT_MET" if over else "MET", "value": round(float(worst[0]), 3), "source": worst[1],
                             "over_rows": len(over), "over_sources": [c[1] for c in over][:10], "evidence": list(worst[2])})
            items.append(item)
    return {"rule": BUDGET_CHECK_RULE, "classes": list(BUDGET_CHECK_CLASSES), "fail_budgets": fails, "items": items,
            "counts": {s: sum(1 for i in items if i["status"] == s) for s in ("MET", "NOT_MET", "NO_DATA")}, "skipped_devices": skipped}


def budget_check_lines(bc):
    """표준 출력 줄(PT 줄 앞에 낸다 — 마지막 줄 규칙 그대로)"""
    return ["BUDGET_CHECK: %s budget=%s value=%s max=%s unit=%s device=%s id=%s source=%s" % (
        i["status"], i["budget"], _fmt_num(i["value"]), _fmt_num(i["max"]), i["unit"] or "-", i["class"], i["device_id"], i["source"])
        for i in (bc or {}).get("items", [])]


def budget_check_md(bc):
    if not bc:
        return []
    md = ["", "## 확정 예산 대조(D-157 — budgets.json severity fail · 기준 기기 등급 %s 실행만 · PT 판정 · 종료 코드 밖)" % " · ".join(bc["classes"]), ""]
    if not bc["fail_budgets"]:
        return md + ["- 이 명령이 대조하는 예산 가운데 fail 예산 없음(모두 경고 — 위 표의 예산 열)", ""]
    if bc["items"]:
        md += _md_table(["예산", "기기", "등급", "결과", "값", "한도", "출처(가장 나쁜 행)", "대조 행(넘음)"],
                        [[i["budget"], i["device_id"], i["class"], i["status"], _fmt_num(i["value"]), "%s %s" % (_fmt_num(i["max"]), i["unit"]),
                          i["source"], "%d (%d)" % (i["rows"], i["over_rows"])] for i in bc["items"]])
    else:
        md.append("- 기준 기기 등급 실행 없음 — 대조 항목 없음(fail 예산: %s)" % " · ".join(bc["fail_budgets"]))
    for s in bc["skipped_devices"]:
        md.append("- 대조하지 않은 기기: %s(%s — %s · 경고 열 그대로)" % (s["device_id"], s["class"], s["reason"]))
    return md + [""]


def _dev_of_result(r):
    dev = r.get("device") or {}
    return (str(dev.get("device_id") or "unknown"), str(dev.get("class") or "unknown"))


def _boot_kind(result):
    for name in (str(result.get("run_id") or ""), str(result.get("_file") or "").rsplit(".", 1)[0]):
        m = BOOT_KIND_RE.search(name)
        if m:
            return m.group(1)
    return None


def pt01_budget_candidates(kept, all_results, budgets):
    """pt01 명령의 확정 예산 대조 후보 {기기: {예산: [(값, 출처, 근거)]}} — 전환 세 행 = 기기마다 전환 예산 표(judge_transition_budgets) 행 중앙값,
    부팅 · discover = BENCH-08 완료 결과(PT-01 입력 밖 — 예산 대조만). 부팅 = engine_ms_at_menu(엔진 시계 — §1.2 바깥 시계 기록 없음)"""
    per = {}
    for key in sorted({_dev_of_result(r) for r in kept}):
        tb = judge_transition_budgets([r for r in kept if _dev_of_result(r) == key], budgets)
        c = per.setdefault(key, {})
        for t in tb["table"]:
            if t["median_ms"] is not None:
                c.setdefault(t["metric"], []).append((t["median_ms"], "%s/%s%s 중앙값(실행 %d)" % (
                    t["world"], t["entry"], (" " + t["stage"]) if t["stage"] else "", t["runs"]), []))
    boots = [r for r in all_results if str(r.get("bench_id") or "") == BOOT_BENCH and r.get("result") == "COMPLETED"]
    for key in sorted({_dev_of_result(r) for r in boots}):
        mine = [r for r in boots if _dev_of_result(r) == key]
        c = per.setdefault(key, {})
        for kind, label in (("cold", "냉"), ("warm", "온"), (None, "종류 모름")):
            rs = [r for r in mine if _boot_kind(r) == kind]
            files = [str(r.get("_file")) for r in rs]
            disc = [x for x in (_num(((r.get("content_stats") or {}).get("discover_cold") or {}).get("ms")) for r in rs) if x is not None]
            if disc:
                c.setdefault("module_discover_ms", []).append((round(statistics.median(disc), 1), "BENCH-08 %s discover_cold.ms 중앙값(%d회)" % (
                    label, len(disc)), files))
            eng = [x for x in (_num((r.get("content_stats") or {}).get("engine_ms_at_menu")) for r in rs) if x is not None]
            if kind and eng:
                c.setdefault("boot_to_menu_ms_" + kind, []).append((round(statistics.median(eng), 1),
                                                                    "BENCH-08 %s engine_ms_at_menu 중앙값(%d회 · 엔진 시계)" % (label, len(eng)), files))
    return per


def pt03_budget_candidates(v):
    per = {}
    for r in v["rows"]:
        c = per.setdefault((r["device_id"], r["class"]), {})
        src = "%s %s %s %s" % (r["bench"], r["scene_key"] or "-", r["resolution"] or "-", r["quality"] or "-")
        for name, val in (("rss_design_cap_mib", r["mem_peak_mib"]), ("video_mem_mib", r["video_peak_mib"])):
            if val is not None:
                c.setdefault(name, []).append((val, src, r["evidence"]))
    return per


def pt06_budget_candidates(v):
    per = {}
    for r in v["rows"]:
        c = per.setdefault((r["device_id"], r["class"]), {})
        src = "%s %s %s %s x%s" % (r["bench"], r["scene_key"] or "-", r["measurement"], r["quality"] or "-", _fmt_num(r["render_scale"]))
        for metric, stat, name in PT06_BUDGETS:
            cell = r["cells"].get(metric)
            if isinstance(cell, dict) and cell.get(stat) is not None:
                c.setdefault(name, []).append((cell[stat], src, r["evidence"]))
            elif isinstance(cell, str):
                c.setdefault(name, []).append((cell, src, r["evidence"]))
    return per


PT01_BENCH = "BENCH-05"            # §8 PT-01 절차 "BENCH-05 대본에서 월드마다" · §2.4 p7 ⑤(P7-J2 J-1)


def pt01_exclusion(result):
    """PT-01 입력이 아닌 결과 → 까닭(넣으면 None). §8 PT-01 입력 = BENCH-05 월드 전환 대본 실행. 같은 세션 폴더의 다른 벤치(BENCH-02 허브 —
    진입 표식 world_enter_request → hub_interactive가 있어 표식 짝 진입으로 잘못 세던 것 · BENCH-08 등) = 그 bench_id, BENCH-05 P6 부분
    (settings.p6 — p7 ⑦ 모달 끊김) = "BENCH-05 p6". bench_id가 없는 옛 · 손 견본 결과는 그대로 넣는다(P4 꼴)"""
    bench = result.get("bench_id")
    if bench not in (None, "") and str(bench) != PT01_BENCH:
        return str(bench)
    settings = result.get("settings")
    if isinstance(settings, dict) and settings.get("p6"):
        return "%s p6" % PT01_BENCH
    return None


def pt01_inputs(results):
    """결과 목록 → (PT-01에 넣을 결과, {까닭: 뺀 수})"""
    kept = []
    excluded = {}
    for r in results:
        why = pt01_exclusion(r)
        if why is None:
            kept.append(r)
        else:
            excluded[why] = excluded.get(why, 0) + 1
    return kept, dict(sorted(excluded.items()))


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


def judge_transition_budgets(results, budgets):
    """전환 예산 대조(경고 — PT-01 판정 밖). transitions[] 모든 행 → (metric, world, entry, stage)마다 중앙값(ok 행만) vs budgets[metric]"""
    rows = {}
    for r in results:
        ts = r.get("transitions")
        if not isinstance(ts, list):
            continue
        for t in ts:
            if not isinstance(t, dict):
                continue
            key = (str(metric_of(t)), str(t.get("world")), str(t.get("entry")), str(t.get("stage") or ""))
            row = rows.setdefault(key, {"ms": [], "failed": 0, "max_frame_ms": [], "uncovered": []})
            if t.get("ok", False) and t.get("ms") is not None:
                row["ms"].append(t.get("ms"))
            else:
                row["failed"] += 1
            if t.get("max_frame_ms") is not None:
                row["max_frame_ms"].append(t.get("max_frame_ms"))
            row["uncovered"].append(t.get("slow_frames_uncovered"))   # §5.8 덮개 밖 frame_ms > 100 — 없거나 null = 모름
    table = []
    over = []
    for (metric, world, entry, stage), row in sorted(rows.items()):
        m = med(row["ms"])
        b = budgets.get(metric)
        status = "-" if (m is None or b is None) else ("over" if m > b else "ok")
        if status == "over":
            over.append("%s %s/%s%s median %.0f ms > %.0f" % (metric, world, entry, (" " + stage) if stage else "", m, b))
        table.append({"metric": metric, "world": world, "entry": entry, "stage": stage, "runs": len(row["ms"]), "failed": row["failed"],
                      "median_ms": m, "min_ms": min([float(x) for x in row["ms"]], default=None),
                      "max_ms": max([float(x) for x in row["ms"]], default=None), "budget_ms": b, "status": status,
                      "max_frame_ms_max": max([float(x) for x in row["max_frame_ms"]], default=None),
                      "slow_uncovered_total": None if any(x is None for x in row["uncovered"]) else sum(int(x) for x in row["uncovered"])})
    return {"table": table, "over": over, "status": "over" if over else ("ok" if any(t["status"] == "ok" for t in table) else "-")}


def judge_pt01(results, budget_ms, reps=CONTRACT_REPS, budgets=None, excluded=None):
    """results = PT-01 입력(pt01_inputs로 거른 것), excluded = {까닭: 뺀 수} — JSON results_read · excluded_runs로만 남긴다(판정에 들지 않음)"""
    excluded = dict(excluded or {})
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
            row = rows.setdefault(key, {"ms": [], "before": [], "after": [], "runs": 0, "metrics": set()})
            row["runs"] += 1
            row["metrics"].add(str(metric_of(t)))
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
        line = {"world": world, "entry": entry, "metric": ",".join(sorted(row["metrics"])), "runs": row["runs"], "median_ms": m,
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
    all_budgets = dict(budgets) if budgets else {"world_enter_ms": budget_ms}
    tb = judge_transition_budgets(results, all_budgets)
    return {"format": "boko.pt01_verdict", "transition_budgets": tb, "budgets_ms": all_budgets, "verdict": verdict, "exact": exact, "exact_problems": exact_problems,
            "exact_unknown_transitions": exact_unknown, "budget_ms": budget_ms, "budget_over": budget_over,
            "budget": "over" if budget_over else ("ok" if rows else "-"), "reps": "short" if reps_short else "ok", "reps_short": reps_short,
            "device": device, "transitions": n_trans, "results": len(results), "table": table,
            "results_read": len(results) + sum(excluded.values()), "excluded_runs": excluded,
            "note": "P4 첫 판정 — 게이트 아님(PERFORMANCE_PLAN §10.1 P4: 기록·예산 대조 경고). 기준 기기 아닌 값은 참고. "
                    "입력 = BENCH-05 월드 전환 대본 결과만(§8 PT-01 — 다른 벤치 · BENCH-05 P6 부분은 excluded_runs로 셈, P7-J2)"}


def write(out_dir, v):
    os.makedirs(out_dir, exist_ok=True)
    with open(os.path.join(out_dir, "pt01.json"), "w", encoding="utf-8") as f:
        json.dump(v, f, ensure_ascii=False, indent=1)
    md = ["# PT-01 월드 로딩 판정(첫 판정 — 게이트 아님)", "",
          "- 판정: **%s** · 정확 %s · 예산 %s(중앙값 ≤ %.0f ms) · 반복 %s · 기기 class %s · 진입 %d · 결과 %d" % (
              v["verdict"], v["exact"], v["budget"], v["budget_ms"], v["reps"], v["device"], v["transitions"], v["results"])]
    if v.get("excluded_runs"):
        md.append("- 넣지 않은 실행(§8 PT-01 입력 = BENCH-05 월드 전환 대본): %s — 읽은 결과 %d" % (
            " · ".join("%s %d" % kv for kv in v["excluded_runs"].items()), v.get("results_read", v["results"])))
    md += ["",
          "| 월드 | 진입 | 지표 | 실행 | 중앙값 ms (최소–최대) | 전 static/rss/resources | 후 static/rss/resources |",
          "|---|---|---|---|---|---|---|"]
    for t in v["table"]:
        b, a = t["mem_before"], t["mem_after"]
        md.append("| %s | %s | %s | %d | %s (%s–%s) | %s / %s / %s | %s / %s / %s |" % (
            t["world"], t["entry"], t["metric"], t["runs"], t["median_ms"], t["min_ms"], t["max_ms"], b["static_mib"], b["rss_mib"],
            b["resource_count"], a["static_mib"], a["rss_mib"], a["resource_count"]))
    for p in v["exact_problems"]:
        md.append("- 정확 기준 어김: %s" % p)
    for p in v["budget_over"]:
        md.append("- 예산 초과: %s" % p)
    for p in v["reps_short"]:
        md.append("- 반복 수 미달: %s" % p)
    tb = v["transition_budgets"]
    md += ["", "## 전환 예산 대조(경고 — PT-01 판정 밖, budgets.json transitions_ms = §5.8) · %s" % tb["status"], "",
           "| 지표 | 월드 | 진입 | 스테이지 | 실행(실패) | 중앙값 ms (최소–최대) | 예산 ms | 대조 | 전환 중 최대 프레임 ms | 덮개 밖 끊김(> 100 ms) |",
           "|---|---|---|---|---|---|---|---|---|---|"]
    for t in tb["table"]:
        md.append("| %s | %s | %s | %s | %d (%d) | %s (%s–%s) | %s | %s | %s | %s |" % (
            t["metric"], t["world"], t["entry"], t["stage"] or "-", t["runs"], t["failed"], t["median_ms"], t["min_ms"], t["max_ms"],
            t["budget_ms"], t["status"], t["max_frame_ms_max"], "모름" if t["slow_uncovered_total"] is None else t["slow_uncovered_total"]))
    for p in tb["over"]:
        md.append("- 예산 초과(경고): %s" % p)
    md += budget_check_md(v.get("budget_check"))
    md.append("- %s" % v["note"])
    with open(os.path.join(out_dir, "pt01.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(md) + "\n")


# ================================================================================================================================
# P7 판정(v0.6.0 · v0.6.1 — PERFORMANCE_PLAN §8 머리 "판정 스크립트 입출력" · PT-03 · PT-04 · PT-05 · PT-06, 구현 Phase 7 단계 1 P7-L)
# 입력 = 결과 폴더들(재귀 — `boko.perf_result` JSON을 `format`으로 가린다) + 같은 실행 폴더의 런처 파일(rss.csv · cpu.csv · gpu_util.csv ·
# conditions.json · stdout.log · timeout.json · skipped.json) + BENCH-06 `soak_checkpoints.jsonl`(결과 JSON이 없어도 = 크래시 — 그 폴더를 soak 실행으로
# 읽고 기기는 세션 device.json에서). 기기(device_id · class)마다 행을 나눈다. 근거 `evidence[]` = 입력 폴더 기준 상대 경로(절대 · 사용자 경로 없음).
# ================================================================================================================================
JUDGE_CLASSES = ("low",)            # 달성 · 미달 = 기준 기기(§8 머리 — Phase 7 = class low, D-128)
APPROX_CLASSES = ("approx",)        # 근사(§4.1 등급 기록 규칙) → REFERENCE_ONLY approx
PLANNED_CLASSES = ("normal",)       # 결과가 없으면 남기는 행(UNDECIDABLE no_reference_device — D-128 계획된 판정 불가)
SCENE_BENCHES = ("BENCH-01", "BENCH-02", "BENCH-03", "BENCH-04")            # 대표 장면 4종(§7.1)
PT03_REQUIRED = ("BENCH-01", "BENCH-02", "BENCH-03", "BENCH-04", "BENCH-05", "BENCH-06")
PT03_BENCHES = PT03_REQUIRED
SOAK_BENCH = "BENCH-06"
STAGE_PASS_BENCH = "BENCH-06/stages"   # bench_soak --soak-pass=stages(PT-02 44스테이지 메모리 패스) — pt03 · pt04 · pt05 · pt06 어느 표에도 넣지 않는다
RSS_TARGET_MIB = 1024.0             # §1.1 1 GB = 1,024 MiB
SPREAD_FPS = 0.15                   # §3.2 편차 한도
SPREAD_RSS = 0.10
REAL_USE_REPS = 5                   # §3.2 · PT-04 실사용 5
HEADROOM_REPS = 3                   # PT-06 ① 여유 3 · ② 스윕 × 3
FPS_CRIT = {"low": (30.0, 24.0), "normal": (60.0, 48.0)}   # OD-29 승인 전 기본값(PF-2 계수 1.0 — §1.1)
FPS_REF_098 = {"normal": (58.8, 48.0)}                      # 58.8 = 참고 열 reference_0_98(판정 칸에 쓰지 않는다)
JUDGE_QUALITY = {"low": "low", "normal": "medium"}          # PT-04 판정 품질(RD-LOW low · RD-NORMAL medium)
WORST_FACTOR = 0.9                  # §3.2 가장 나쁜 실행이 기준의 90 % 미만 → unstable_worst("달성(불안정)")
LOW1_MIN_FRAMES = 100               # §1.2 표본 부족
SOAK_MIN_LAPS = 20                  # PT-05 최소 20바퀴
SOAK_MIN_S = 7200.0                 # PT-05 2시간
SOAK_WARMUP_LAPS = 2                # 처음 2바퀴 = 예열, 기준 = 3번째 바퀴
L4_STATIC_MIB_H = 2.0
L4_RSS_MIB_H = 10.0
L4_OBJECT_PCT_H = 1.0
L5_STATIC_MIB = 8.0
L5_RSS_MIB = 32.0
L6_RESOURCES = 2
RSS_ALIGN_S = 2.5                   # 검사점 t_ms(엔진 시계) ↔ rss.csv t_s(런처 시계) 가장 가까운 표본 허용 거리
FOOTPRINT_ALIGN_S = 8.0             # footprint_kib 표본 허용 거리(v0.6.1 — macOS는 15 s 간격까지 허용 → 반 간격 + 여유)
L4_FOOTPRINT_MIB_H = L4_RSS_MIB_H   # v0.6.1 — D-131: footprint에도 RSS와 같은 한도(둘 다 만족해야 함)
L5_FOOTPRINT_MIB = L5_RSS_MIB
SWEEP_SCALES = (1.0, 0.75, 0.5)     # PT-06 ② gpu_bound_sweep
SWEEP_BENCHES = ("BENCH-01", "BENCH-02")
SWEEP_QUALITY = "low"               # §2.4 p7 ② — 0.75 점 = ① 여유 실행(low 기본 배율) → 세 점 모두 low. ③ medium 여유(배율 1.0)는 섞지 않는다(P7-J2 J-3)
# P7-J2 J-2 — 세션 계획 plan.json(run_matrix.sh · run_bench.ps1, format boko.bench_plan)으로 p7 ⑧ 최소 창 실행을 가른다(§2.4 ⑧ = 참고 · PT-04 입력 아님)
PLAN_FILE = "plan.json"
PLAN_FORMAT = "boko.bench_plan"
PLAN_UP_LEVELS = 4                  # 실행 폴더 · <stamp> · runs · 세션(런처 꼴 <세션>/runs/<stamp>/<실행>)
SMALL_WINDOW_PART = "small_window"  # plan.json reps 열쇠와 같은 이름
SMALL_WINDOW_BENCHES = ("BENCH-01", "BENCH-02")
RUN_WINDOW_TAG_RE = re.compile(r"-r\d+-(?:real_use|headroom)-([^-]+)-")   # 실행 이름 <…>-r<n>-<측정>-<창 태그>-<품질>…(창 태그 = res_of(창))
SWEEP_GPU_PCT = 25.0                # §1.2 gpu_bound_sweep: 감소율 ≥ 25 % = GPU 한계 가능성 높음
SWEEP_CPU_PCT = 5.0                 # ≤ 5 % = CPU 한계
GPU_ZERO_SHARE_MAX = 0.25           # §1.2 gpu_util_pct 샘플러 0 규칙(summarize_bench.py와 같은 문턱)
GPU_ZERO_RUN_MAX = 2
OUTER_FROM_S = 4.0                  # 측정 창 표식이 없을 때 바깥 표본 시작(엔진 시작 + 워밍업 — summarize_bench.py와 같음)
PT06_SCALAR = ("cpu_process_ms_1s", "cpu_physics_ms_1s", "cpu_script_ms", "vm_sim_ms", "player_ms", "editor_ms", "hook_ms",
               "cpu_render_ms", "gpu_render_ms")
PT06_OUTER = ("proc_cpu_pct", "proc_cpu_pct_norm", "gpu_util_pct")
PT06_BUDGETS = (("cpu_script_ms", "p95", "cpu_script_ms_p95"), ("vm_sim_ms", "p95", "vm_sim_ms_p95"),
                ("cpu_render_ms", "p95", "cpu_render_ms_p95"), ("gpu_render_ms", "p95", "gpu_render_ms_p95"),
                ("proc_cpu_pct_norm", "median", "proc_cpu_pct_norm_median"))
ERROR_LINE_RE = re.compile(r"^(?:USER |SCRIPT |SHADER )?ERROR:|\[BoKo ERROR\]")
HOOK_RE = re.compile(r"HOOK_[A-Z_]+")
# v0.6.2 — 퍼즐 카드(D-134 · P7-K 변경 요청 9). 실행 이름 = <stamp>-BENCH-01puzzleA_run_closed-r1-real_use[-tag](summarize_bench.py TAG_RE와 같은 종류 조각)
CARDS = ("open", "closed")
CARD_KIND_RE = re.compile(r"-BENCH-\d\d(puzzle([AB])_(run|edit)(_closed)?)-r\d+-")
PUZZLE_SCENE_TAIL = "/bench_puzzle.tscn"
PUZZLE_BENCH = "BENCH-01"
VERDICT_SEVERITY = {"NOT_MET": 4, "UNDECIDABLE": 3, "MET": 1}   # 나쁜 쪽 고르기(G-RULE-7 가장 나쁜 값 꼴)
STAGE_PASS_FILE = "soak_stage_pass.jsonl"                        # bench_soak --soak-pass=stages(PT-02 — P7-L 메모 0절)
STATIC_UNAVAILABLE = {"status": "unavailable", "verdict": "UNDECIDABLE", "reason": "static_unavailable",   # D-135 ① PT-05 정적 칸
                      "note": "static_mib 0 · 없음 — 릴리스 템플릿 MEMORY_STATIC 측정 불가(정적 메모리는 M4 headless 디버그 실행을 참고로)"}


def load_runtime_budgets(path):
    """budgets.json → runtime_budgets.items {name: {max, unit, severity}}. 파일 · 표가 없으면 ValueError(사용법 오류 2 — pt01과 같은 규칙)"""
    try:
        with open(path, encoding="utf-8") as f:
            d = json.load(f)
    except (OSError, ValueError) as e:
        raise ValueError("cannot read budgets file: %s" % e)
    rb = d.get("runtime_budgets") if isinstance(d, dict) else None
    items = rb.get("items") if isinstance(rb, dict) else None
    if not isinstance(items, dict):
        raise ValueError("budgets file has no runtime_budgets.items table")
    out = {}
    for k, v in items.items():
        if isinstance(v, dict) and isinstance(v.get("max"), (int, float)) and not isinstance(v.get("max"), bool):
            out[k] = {"max": float(v["max"]), "unit": v.get("unit", ""), "severity": v.get("severity", "warn")}
    return out


def _read_json(path):
    try:
        with open(path, encoding="utf-8-sig") as f:
            return json.load(f)
    except (OSError, ValueError):
        return None


def _read_csv(path):
    if not os.path.exists(path):
        return []
    try:
        with open(path, newline="", encoding="utf-8-sig") as f:
            return list(csv.DictReader(f))
    except OSError:
        return []


def _read_text(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return ""


def _num(v):
    if isinstance(v, bool) or v is None:
        return None
    try:
        f = float(v)
    except (TypeError, ValueError):
        return None
    return f if math.isfinite(f) else None


def _rel(root, path):
    r = os.path.relpath(path, root)
    if r.startswith(".."):
        r = os.path.basename(path)
    return r.replace(os.sep, "/")


def os_share(os_name):
    o = str(os_name or "").lower()
    if "windows" in o:
        return "windows"
    if "mac" in o or "darwin" in o:
        return "macos"
    if "linux" in o or "ubuntu" in o:
        return "linux"
    return "unknown"


def pct_rank(values, p):
    """§1.2 최근접 순위법 — 정렬 후 ceil(p × n)번째"""
    v = sorted(float(x) for x in values if x is not None)
    if not v:
        return None
    k = max(1, math.ceil(p * len(v)))
    return v[k - 1]


def low1_fps(frame_ms):
    """§1.2 — 1000 / (가장 느린 1 %의 평균). 100프레임 미만 = None(표본 부족)"""
    v = [float(x) for x in frame_ms if x is not None]
    if len(v) < LOW1_MIN_FRAMES:
        return None
    v.sort(reverse=True)
    n = max(1, len(v) // 100)
    m = sum(v[:n]) / n
    return round(1000.0 / m, 3) if m > 0 else None


def spread(values):
    v = [float(x) for x in values if x is not None]
    if len(v) < 2:
        return None
    m = statistics.median(v)
    return (max(v) - min(v)) / m if m > 0 else None


def lsq_slope(xs, ys):
    pts = [(float(x), float(y)) for x, y in zip(xs, ys) if x is not None and y is not None]
    if len(pts) < 3:
        return None
    mx = sum(p[0] for p in pts) / len(pts)
    my = sum(p[1] for p in pts) / len(pts)
    den = sum((p[0] - mx) ** 2 for p in pts)
    if den <= 0:
        return None
    return sum((p[0] - mx) * (p[1] - my) for p in pts) / den


def _r(v, nd=3):
    return round(v, nd) if isinstance(v, float) else v


# -------------------------------------------------------------------------------------------------------------------- 실행 찾기
def _soak_from_result(d):
    if not isinstance(d, dict):
        return None
    s = d.get("soak")
    if isinstance(s, dict):
        return s
    cs = d.get("content_stats")
    if isinstance(cs, dict) and cs.get("cycle") == "soak":
        return {"laps": cs.get("laps"), "duration_s": cs.get("duration_s"), "stopped": cs.get("stopped")}
    return None


_PLAN_CACHE = {}


def _plan_at(d):
    if d not in _PLAN_CACHE:
        p = _read_json(os.path.join(d, PLAN_FILE))
        _PLAN_CACHE[d] = p if isinstance(p, dict) and p.get("format") == PLAN_FORMAT else None
    return _PLAN_CACHE[d]


def plan_of(run_dir):
    """실행 폴더에서 위로 PLAN_UP_LEVELS 단계 안의 세션 plan.json(format boko.bench_plan — 없으면 None)"""
    d = os.path.abspath(run_dir)
    for _ in range(PLAN_UP_LEVELS):
        p = _plan_at(d)
        if p is not None:
            return p
        up = os.path.dirname(d)
        if up == d:
            break
        d = up
    return None


def _res_tag(window):
    """런처 창 값 → 실행 이름 창 태그(run_matrix.sh res_of · run_bench.ps1와 같음 — "1280x720" → "1280", "fs" → "fs")"""
    return str(window or "").split("x", 1)[0]


def plan_part_of(run_dir, d, bench):
    """(계획 부분, 계획 반복 수) — 지금은 p7 ⑧ 최소 창만 가린다(P7-J2 J-2): plan.json 계획 p7 · BENCH-01 · 02 · 실행 이름 창 태그 =
    res_of(p7_small_window)이고 그것이 res_of(p7_window)와 다를 때. 창 모드로 가르지 않는다(①을 창으로 도는 세션 — run_bench.ps1 -Window WxH,
    P7-K N-K-5). plan.json이 없거나 두 태그가 같으면 가를 근거가 없어 (None, None) — 예전 동작 그대로"""
    plan = plan_of(run_dir)
    if not plan or plan.get("plan") != "p7" or bench not in SMALL_WINDOW_BENCHES:
        return None, None
    small, main = _res_tag(plan.get("p7_small_window")), _res_tag(plan.get("p7_window") or "fs")
    if not small or small == main:
        return None, None
    for name in (str((d or {}).get("run_id") or ""), os.path.basename(run_dir)):
        m = RUN_WINDOW_TAG_RE.search(name + "-")
        if m:
            if m.group(1) != small:
                return None, None
            reps = plan.get("reps") if isinstance(plan.get("reps"), dict) else {}
            n = _num(reps.get(SMALL_WINDOW_PART))
            return SMALL_WINDOW_PART, (int(n) if n else None)
    return None, None


def _make_run(root, run_dir, res_path, d):
    session_dev = _read_json(os.path.join(os.path.dirname(run_dir), "device.json")) or _read_json(os.path.join(run_dir, "device.json")) or {}
    dev = (d or {}).get("device") or {}
    settings = (d or {}).get("settings") or {}
    summary = (d or {}).get("summary") or {}
    cp_path = os.path.join(run_dir, "soak_checkpoints.jsonl")
    soak = _soak_from_result(d)
    bench = str((d or {}).get("bench_id") or "")
    is_soak = bench == SOAK_BENCH or soak is not None or os.path.exists(cp_path)
    cycle = str(((d or {}).get("content_stats") or {}).get("cycle") or "")
    stage_pass = (isinstance(soak, dict) and soak.get("mode") == "stages") or cycle == "soak_stage_pass" \
        or (os.path.exists(os.path.join(run_dir, STAGE_PASS_FILE)) and not os.path.exists(cp_path))
    content = str(settings.get("content") or "")
    card, card_source, kind_m = card_of(d, run_dir, bench, content)
    variant = str(settings.get("world") or "") or (("p6_" + str(settings.get("p6"))) if settings.get("p6") else "")
    if not variant and content.endswith(PUZZLE_SCENE_TAIL):         # v0.6.2 — 퍼즐 실제 장면 = puzzle:<A|B>:<run|edit>(summarize_bench 장면 키)
        variant = "puzzle:%s:%s" % (str(settings.get("puzzle_layout") or (kind_m.group(2) if kind_m else "") or "A").upper(),
                                    str(settings.get("puzzle_mode") or (kind_m.group(3) if kind_m else "") or "run"))
    if not variant and content.startswith("scene:"):
        variant = os.path.basename(content[6:]).rsplit(".", 1)[0]
    ready = ((d or {}).get("content_stats") or {}).get("card_open_at_ready")
    part, planned_reps = plan_part_of(run_dir, d, bench)
    frames = (d or {}).get("frames")
    drawn = (d or {}).get("frames_drawn")
    cond = _read_json(os.path.join(run_dir, "conditions.json")) or {}
    run = {"root": root, "dir": run_dir, "result": d, "result_path": res_path,
           "device_id": str(dev.get("device_id") or session_dev.get("device_id") or "unknown"),
           "class": str(dev.get("class") or session_dev.get("class") or "unknown"),
           "os": str(dev.get("os") or session_dev.get("os") or ""),
           "threads": _num(dev.get("threads")) or _num(session_dev.get("threads")),
           "bench": STAGE_PASS_BENCH if stage_pass else (SOAK_BENCH if is_soak else bench), "bench_id_raw": bench,
           "soak": is_soak and not stage_pass, "soak_field": soak,
           "status": str((d or {}).get("result") or ("TIMEOUT" if os.path.exists(os.path.join(run_dir, "timeout.json")) else "MISSING")),
           "measurement": str(settings.get("measurement") or ""), "quality": str(settings.get("quality") or ""),
           "resolution": str(settings.get("resolution") or ""), "window_mode": str(settings.get("window_mode") or ""),
           "render_scale": _num(settings.get("render_scale")), "variant": variant, "content": content,
           "redraw": bool(settings.get("redraw_counters")) or isinstance((d or {}).get("redraw_counters"), dict),
           "draw_short": isinstance(frames, (int, float)) and isinstance(drawn, (int, float)) and frames > 0 and drawn < 0.9 * frames,
           # P7-P(R-α L · §3.1 MC-2 "부하 통제 실패 → 판정 무효" — 있던 규칙): 런처 conditions.json이 부하 통제 실패를 적은 실행.
           # conditions.json이 없는 옛 결과는 False(모름 = 예전 동작). 지금 쓰는 곳 = pt04 무효 · pt06 gpu_util 칸(_outer_stats)
           "load_control_failed": cond.get("load_control_failed") is True or cond.get("load_ok") is False,
           "summary": summary,
           "card": card, "card_source": card_source,
           "card_open_at_ready": ready if isinstance(ready, bool) else None,
           # 카드 상태가 요청과 다름(열림 요청인데 카드가 안 떴음 · 닫힘 요청인데 떠 있음) — 기록이 없으면 None(옛 결과)
           "card_state_ok": (None if card is None or not isinstance(ready, bool) else ready == (card == "open")),
           # P7-J2 — 계획 부분(plan.json · 실행 이름 창 태그): "small_window" = p7 ⑧(참고 행) · None = 그 밖(가를 근거 없음 포함)
           "plan_part": part, "planned_reps": planned_reps}
    if os.path.exists(os.path.join(run_dir, "skipped.json")) and d is None:
        run["status"] = "SKIPPED"
    return run


def card_of(d, run_dir, bench, content):
    """퍼즐 카드 설정(v0.6.2 — D-134 · P7-K 변경 요청 9) → (card open|closed|None, 출처 result|name|default|None, 이름 종류 match).
    결과 content_stats.card(요청 값) > 실행 이름 종류 조각 `puzzle<A|B>_<run|edit>[_closed]` > BENCH-01 · 퍼즐 장면인데 정보 없음(옛 결과 =
    카드 열린 화면, §7.1 기본 open) > None(카드 없는 장면 — 대리 장면 standin 포함)"""
    cs = (d or {}).get("content_stats") or {}
    kind_m = None
    for name in (str((d or {}).get("run_id") or ""), os.path.basename(run_dir)):
        kind_m = CARD_KIND_RE.search(name + "-")
        if kind_m:
            break
    req = str(cs.get("card") or "").lower() if isinstance(cs, dict) else ""
    if req in CARDS:
        return req, "result", kind_m
    if kind_m:
        return ("closed" if kind_m.group(4) else "open"), "name", kind_m
    if content.endswith(PUZZLE_SCENE_TAIL) or (bench == PUZZLE_BENCH and content != "standin"):
        return "open", "default", kind_m
    return None, None, kind_m


def scene_key(variant, card):
    """표 장면 키 — 변형 + 카드 닫힘이면 `_closed`(summarize_bench.py `puzzle:A:run_closed`와 같은 꼴)"""
    return "%s_closed" % variant if card == "closed" else variant


def _card_order(card):
    return {"open": 1, "closed": 2}.get(card or "", 0)


def find_runs(paths):
    """결과 폴더들 → 실행 목록(머리 주석). 같은 파일이 두 입력에 걸치면 한 번만"""
    runs = []
    seen = set()
    for p in paths:
        root = p if os.path.isdir(p) else os.path.dirname(os.path.abspath(p))
        cands = []
        if os.path.isfile(p):
            cands = [p]
        else:
            for dp, _dn, fn in os.walk(p):
                cands += [os.path.join(dp, f) for f in fn if f.endswith(".json") or f in ("soak_checkpoints.jsonl", STAGE_PASS_FILE)]
        result_dirs = set()
        soak_dirs = []
        for c in sorted(cands):
            if c.endswith("soak_checkpoints.jsonl") or c.endswith(STAGE_PASS_FILE):   # 스테이지 패스(PT-02)도 결과 JSON 없이 읽는다
                if os.path.dirname(c) not in soak_dirs:
                    soak_dirs.append(os.path.dirname(c))
                continue
            d = _read_json(c)
            if not (isinstance(d, dict) and d.get("format") == "boko.perf_result"):
                continue
            real = os.path.realpath(c)
            if real in seen:
                continue
            seen.add(real)
            result_dirs.add(os.path.dirname(c))
            runs.append(_make_run(root, os.path.dirname(c), c, d))
        for sd in soak_dirs:                                   # 결과 JSON 없는 soak 폴더 = 크래시 · 시간 초과(검사점은 남는다)
            real = os.path.realpath(sd)
            if sd in result_dirs or real in seen:
                continue
            seen.add(real)
            runs.append(_make_run(root, sd, None, None))
    return runs


def run_evidence(run, extra=()):
    out = []
    if run["result_path"]:
        out.append(_rel(run["root"], run["result_path"]))
    for name in ("rss.csv",) + tuple(extra):
        fp = os.path.join(run["dir"], name)
        if os.path.exists(fp):
            out.append(_rel(run["root"], fp))
    return out


def rss_rows(run):
    """rss.csv → [(t_s, kib)] (Windows peak_kib 칸은 최댓값 계산에만)"""
    out = []
    for r in _read_csv(os.path.join(run["dir"], "rss.csv")):
        t, k = _num(r.get("t_s")), _num(r.get("rss_kib"))
        if t is not None and k is not None and k > 0:
            out.append((t, k))
    return out


def footprint_rows(run):
    """rss.csv footprint_kib 열(v0.6.1 — D-131: macOS phys_footprint · Windows PrivateMemorySize64 · Linux RssAnon + VmSwap) → [(t_s, kib)]"""
    out = []
    for r in _read_csv(os.path.join(run["dir"], "rss.csv")):
        t, k = _num(r.get("t_s")), _num(r.get("footprint_kib"))
        if t is not None and k is not None and k > 0:
            out.append((t, k))
    return out


def footprint_peak_mib(run):
    vals = [k for _t, k in footprint_rows(run)]
    return round(max(vals) / 1024.0, 1) if vals else None


def rss_peak_mib(run):
    vals = [k for _t, k in rss_rows(run)]
    for r in _read_csv(os.path.join(run["dir"], "rss.csv")):
        pk = _num(r.get("peak_kib"))
        if pk is not None and pk > 0:
            vals.append(pk)
    return round(max(vals) / 1024.0, 1) if vals else None


def device_key(run):
    return (run["device_id"], run["class"])


def class_note(cls):
    if cls in JUDGE_CLASSES:
        return None
    if cls in APPROX_CLASSES:
        return "approx"
    return "not_reference_device"


def _device_rows(runs, always=("low",) + PLANNED_CLASSES):
    """기기 키 목록 — 자료가 있는 기기 + 늘 남기는 등급(자료 없음 행). 순서: 그 밖 등급 → normal → low(표준 출력 마지막 줄 = 기준 기기)"""
    keys = sorted({device_key(r) for r in runs})
    for cls in always:
        if not any(k[1] == cls for k in keys):
            keys.append(("-", cls))
    order = {"low": 2, "normal": 1}
    return sorted(keys, key=lambda k: (order.get(k[1], 0), k[1], k[0]))


def _mark_t_s(run, name):
    for m in ((run["result"] or {}).get("marks") or []):
        if isinstance(m, dict) and m.get("name") == name and _num(m.get("t_ms")) is not None:
            return float(m["t_ms"]) / 1000.0
    mk = re.search(r"BOKO_MARK %s t=(\d+)" % re.escape(name), _read_text(os.path.join(run["dir"], "stdout.log")))
    return int(mk.group(1)) / 1000.0 if mk else None


def _window(run):
    t0 = _mark_t_s(run, "bench_measure_start")
    w = _num((run["result"] or {}).get("window_s")) or 30.0
    if t0 is None:
        return OUTER_FROM_S, None, "no_measure_mark"
    return t0, t0 + w, None


def _outer(run, name, key):
    t0, t1, _note = _window(run)
    out = []
    for r in _read_csv(os.path.join(run["dir"], name)):
        t, v = _num(r.get("t_s")), _num(r.get(key))
        if t is None or v is None or t < t0 or (t1 is not None and t > t1):
            continue
        out.append(v)
    return out


def _stat3(vals):
    v = [float(x) for x in vals if x is not None]
    if not v:
        return None
    return {"median": round(statistics.median(v), 3), "p95": round(pct_rank(v, 0.95), 3), "max": round(max(v), 3), "n": len(v)}


# -------------------------------------------------------------------------------------------------------------------- PT-03
def judge_pt03(runs, budgets):
    design = (budgets.get("rss_design_cap_mib") or {}).get("max", 600.0)
    video_cap = (budgets.get("video_mem_mib") or {}).get("max")
    use = [r for r in runs if r["bench"] in PT03_BENCHES and not r["redraw"]
           and (r["soak"] or (r["status"] == "COMPLETED" and r["measurement"] == "real_use"))]
    rows = []
    devices = []
    for key in _device_rows(use):
        mine = [r for r in use if device_key(r) == key]
        groups = {}
        mismatch = {}
        for r in mine:
            # v0.6.2 — 카드 열림 · 닫힘 = 다른 설정(D-134): 끝 칸 card로 따로 묶는다
            gk = (r["bench"], "soak" if r["soak"] else r["variant"], r["resolution"], r["window_mode"], r["quality"], r["card"] or "")
            if r["card_state_ok"] is False:                      # 카드 상태가 요청과 다름 = 설정 이름이 틀린 실행 → 빼고 센다(Queen 결정 — pt04와 같음)
                mismatch[gk] = mismatch.get(gk, 0) + 1
                continue
            groups.setdefault(gk, []).append(r)
        drows = []
        for gk, rs in sorted(groups.items(), key=lambda kv: (kv[0][:5], _card_order(kv[0][5]))):
            peaks = [rss_peak_mib(r) for r in rs]
            pk = [x for x in peaks if x is not None]
            fpeaks = [footprint_peak_mib(r) for r in rs]
            fpk = [x for x in fpeaks if x is not None]
            # v0.6.1 — D-131: 판정 값 = 실행마다 max(RSS 최대, footprint 최대)의 중앙값. footprint가 한 실행이라도 없으면 RSS만(표에 적음)
            with_fp = bool(rs) and len(fpk) == len(rs)
            mem = [max(x for x in (a, f) if x is not None) for a, f in zip(peaks, fpeaks) if a is not None or f is not None] if with_fp else pk
            basis = "max(rss,footprint)" if with_fp else "rss_only"
            rss_rep = round(statistics.median(pk), 1) if pk else None
            rep = round(statistics.median(mem), 1) if mem else None
            sp = spread(mem)
            stat_v = [_num(r["summary"].get("static_mem_peak_mib")) for r in rs]
            static_max = max([x for x in stat_v if x], default=None)            # 릴리스 템플릿 = 0 → 미지원(None)
            video = max([x for x in (_num(r["summary"].get("video_mem_peak_mib")) for r in rs) if x is not None], default=None)
            tex = max([x for x in (_num(r["summary"].get("texture_mem_mib")) for r in rs) if x is not None], default=None)
            note = class_note(key[1])
            reasons = []
            if rep is None:
                v = "UNDECIDABLE"
                reasons.append("rss_missing")
            elif note:
                v = "REFERENCE_ONLY"
                reasons.append(note)
            elif sp is not None and sp > SPREAD_RSS:
                v = "UNDECIDABLE"
                reasons.append("unstable")
            else:
                v = "MET" if rep <= RSS_TARGET_MIB else "NOT_MET"
            row = {"device_id": key[0], "class": key[1], "bench": gk[0], "variant": gk[1], "resolution": gk[2], "window_mode": gk[3],
                   "quality": gk[4], "card": gk[5] or None, "scene_key": scene_key(gk[1], gk[5]),
                   "runs": len(rs), "card_mismatch_runs": mismatch.get(gk, 0), "mem_peak_mib": rep, "memory_basis": basis,
                   "memory_note": None if with_fp else ("footprint 없음 — RSS만 씀(v0.6.1)" if not fpk else "footprint가 일부 실행에만 — RSS만 씀(v0.6.1)"),
                   "rss_peak_mib": rss_rep, "rss_peak_max_mib": max(pk) if pk else None,
                   "footprint_peak_mib": round(statistics.median(fpk), 1) if fpk else None, "footprint_peak_max_mib": max(fpk) if fpk else None,
                   "rss_spread_pct": round(sp * 100, 1) if sp is not None else None, "static_peak_mib": static_max,
                   "static_note": None if static_max else "미지원(릴리스 템플릿 MEMORY_STATIC = 0)",
                   "video_peak_mib": video, "texture_mib": tex,
                   "rss_plus_video_mib": round(rss_rep + video, 1) if rss_rep is not None and video is not None else None,
                   "over_design": rep is not None and rep > design,
                   "budget": "-" if rep is None else ("over" if rep > design or (video_cap is not None and video is not None and video > video_cap)
                                                      else "ok"),
                   "verdict": v, "reason": reasons, "evidence": [e for r in rs for e in run_evidence(r)]}
            drows.append(row)
        rows += drows
        devices.append(_device_verdict(key, drows, PT03_REQUIRED, lambda rr: rr["bench"]))
        devices[-1]["over_design"] = sum(1 for rr in drows if rr["over_design"])
        devices[-1]["card_mismatch_runs"] = sum(mismatch.values())        # 유효 실행이 하나도 없는 설정 몫도(행이 없어도) 센다
    return {"format": "boko.pt03_verdict", "rss_target_mib": RSS_TARGET_MIB, "design_cap_mib": design, "rows": rows, "devices": devices,
            "note": "판정 값 mem_peak_mib = 실행마다 max(rss 최대(Windows peak_kib 포함), footprint_kib 최대)의 중앙값(§3.2 대표값 · v0.6.1 D-131) — "
                    "footprint가 없으면 RSS만(memory_basis = rss_only). 정적 메모리 0 = 릴리스 템플릿 미지원"}


def _device_verdict(key, drows, required, bench_of):
    """기기 행 판정: 자료 없음 → NO_DATA(normal = UNDECIDABLE no_reference_device) · 기준 기기 아님 → REFERENCE_ONLY · NOT_MET 하나 → NOT_MET ·
    필요한 장면이 빠짐 → UNDECIDABLE scenes_missing · UNDECIDABLE 하나 → UNDECIDABLE · 아니면 MET"""
    dev_id, cls = key
    reasons = []
    covered = sorted({bench_of(r) for r in drows})
    missing = [b for b in required if b not in covered]
    if not drows:
        if cls in PLANNED_CLASSES:
            return {"device_id": dev_id, "class": cls, "verdict": "UNDECIDABLE", "reason": ["no_reference_device"], "scenes": 0,
                    "missing": list(required), "evidence": []}
        return {"device_id": dev_id, "class": cls, "verdict": "NO_DATA", "reason": [], "scenes": 0, "missing": list(required), "evidence": []}
    note = class_note(cls)
    if note:
        v = "REFERENCE_ONLY"
        reasons.append(note)
    elif any(r["verdict"] == "NOT_MET" for r in drows):
        v = "NOT_MET"
    elif missing:
        v = "UNDECIDABLE"
        reasons.append("scenes_missing")
    elif any(r["verdict"] == "UNDECIDABLE" for r in drows):
        v = "UNDECIDABLE"
        for r in drows:
            for x in r["reason"]:
                if x not in reasons:
                    reasons.append(x)
    else:
        v = "MET"
    return {"device_id": dev_id, "class": cls, "verdict": v, "reason": reasons, "scenes": len(drows), "covered": covered, "missing": missing,
            "evidence": sorted({e for r in drows for e in r["evidence"]})}


# -------------------------------------------------------------------------------------------------------------------- PT-04
def run_fps(run):
    s = run["summary"]
    v = _num(s.get("fps_avg"))
    if v is not None:
        return v
    fr, w = _num((run["result"] or {}).get("frames")), _num((run["result"] or {}).get("window_s"))
    return fr / w if fr and w else None


def run_low1(run):
    fm = (run["result"] or {}).get("frame_ms")
    if isinstance(fm, list) and fm:
        return low1_fps(fm)
    return _num(run["summary"].get("low1_fps"))


def _pt04_row(key, crit_cls, quality, gk, rs, n_invalid, n_mismatch, planned=None, n_load=0):
    """판정 묶음 하나(장면 · 변형 · 측정 · 품질 · 해상도 · 창 · 카드 · 계획 부분) → 행. base_verdict = 기준 기기 규칙을 걸기 전 값(나쁜 쪽 고르기에 씀).
    계획 부분 small_window(p7 ⑧ — P7-J2 J-2) = 참고 행(판정 "-" · reference_small_window), 실행 수 < 계획 반복 수(planned)면 reps_below_plan.
    n_invalid = 무효 실행 수(완료 아님 · 덜 그림 · 부하 통제 실패) 가운데 n_load = 부하 통제 실패(MC-2 — P7-P)"""
    cls = key[1]
    part = gk[7] if len(gk) > 7 else ""
    judged = gk[2] == "real_use" and gk[3] == quality and part != SMALL_WINDOW_PART
    fps = [run_fps(r) for r in rs]
    l1 = [run_low1(r) for r in rs]
    fv = [x for x in fps if x is not None]
    lv = [x for x in l1 if x is not None]
    med_fps = round(statistics.median(fv), 3) if fv else None
    med_l1 = round(statistics.median(lv), 3) if lv else None
    peaks = [x for x in (rss_peak_mib(r) for r in rs) if x is not None]
    sp_fps, sp_rss = spread(fv), spread(peaks)
    crit = FPS_CRIT[crit_cls]
    reasons = []
    flags = []
    if not judged:
        v = "-"
    elif not rs:
        v = "NO_DATA"
    elif len(rs) < REAL_USE_REPS:
        v = "UNDECIDABLE"
        reasons.append("reps_short")
    elif (sp_fps is not None and sp_fps > SPREAD_FPS) or (sp_rss is not None and sp_rss > SPREAD_RSS):
        v = "UNDECIDABLE"
        reasons.append("unstable")
    elif med_l1 is None or med_fps is None:
        v = "UNDECIDABLE"
        reasons.append("frames_short")
    else:
        v = "MET" if (med_fps >= crit[0] and med_l1 >= crit[1]) else "NOT_MET"
        worst_f = min(fv) if fv else None
        worst_l = min(lv) if lv else None
        if (worst_f is not None and worst_f < WORST_FACTOR * crit[0]) or (worst_l is not None and worst_l < WORST_FACTOR * crit[1]):
            flags.append("unstable_worst")
    if part == SMALL_WINDOW_PART:
        flags.append("reference_small_window")
        if planned and len(rs) < planned:
            flags.append("reps_below_plan")
    base_v = v
    note = class_note(cls)
    if judged and note and v in ("MET", "NOT_MET", "UNDECIDABLE"):
        reasons = [note] + reasons
        v = "REFERENCE_ONLY"
    ref = FPS_REF_098.get(crit_cls)
    card = gk[6] or None
    return {"device_id": key[0], "class": cls, "bench": gk[0], "variant": gk[1], "measurement": gk[2], "quality": gk[3],
            "resolution": gk[4], "window_mode": gk[5], "card": card, "scene_key": scene_key(gk[1], card),
            "role": "card_part" if (judged and gk[0] == PUZZLE_BENCH and card) else "row",
            "plan_part": part or None, "planned_reps": planned,
            "runs": len(rs), "invalid_runs": n_invalid, "load_failed_runs": n_load, "card_mismatch_runs": n_mismatch,
            "fps_avg": med_fps, "fps_min": round(min(fv), 3) if fv else None, "fps_max": round(max(fv), 3) if fv else None,
            "low1_fps": med_l1, "low1_min": round(min(lv), 3) if lv else None,
            "fps_spread_pct": round(sp_fps * 100, 1) if sp_fps is not None else None,
            "rss_spread_pct": round(sp_rss * 100, 1) if sp_rss is not None else None,
            "criterion": {"fps_avg": crit[0], "low1_fps": crit[1]} if judged else None,
            "reference_0_98": (None if not (judged and ref and med_fps is not None and med_l1 is not None)
                               else ("MET" if med_fps >= ref[0] and med_l1 >= ref[1] else "NOT_MET")),
            "judged": judged, "base_verdict": base_v, "verdict": v, "reason": reasons, "flags": flags,
            "evidence": [e for r in rs for e in run_evidence(r)]}


def _pt04_margin(row):
    """기준 대비 여유(작을수록 나쁨) = min(fps_avg ÷ 기준, low1 ÷ 기준) — 값이 없으면 None(모름 = 더 나쁜 쪽으로 본다)"""
    c = row.get("criterion") or {}
    if row.get("fps_avg") is None or row.get("low1_fps") is None or not c:
        return None
    return min(row["fps_avg"] / c["fps_avg"], row["low1_fps"] / c["low1_fps"])


PT04_CARD_FIELDS = ("verdict", "base_verdict", "reason", "flags", "runs", "invalid_runs", "load_failed_runs", "card_mismatch_runs", "fps_avg",
                    "fps_min", "fps_max", "low1_fps", "low1_min", "fps_spread_pct", "rss_spread_pct", "reference_0_98")


def _pt04_puzzle_worst(parts):
    """D-134 — BENCH-01 퍼즐 판정 칸 = 카드 열림 · 닫힘 중 나쁜 쪽. parts = {card: 판정 행}(같은 장면 · 변형 · 측정 · 품질 · 해상도 · 창).
    유효 실행이 없는 설정 = 빠짐(card_missing) — 한쪽만 있으면 그 값으로 판정. 나쁜 쪽 = 판정 심각도(NOT_MET > UNDECIDABLE > MET — 기준 기기 규칙
    전 값) → 같으면 기준 대비 여유가 작은 쪽. 표 · JSON에는 두 값(by_card)을 모두 남긴다"""
    one = next(iter(parts.values()))
    have = {c: r for c, r in parts.items() if r["runs"] > 0}
    missing = [c for c in CARDS if c not in have]
    row = {k: one[k] for k in ("device_id", "class", "bench", "variant", "measurement", "quality", "resolution", "window_mode", "criterion", "judged",
                               "plan_part", "planned_reps")}
    row.update({"card": "worst", "scene_key": one["variant"], "role": "puzzle_worst",
                "by_card": {c: ({k: parts[c][k] for k in PT04_CARD_FIELDS} if c in parts else None) for c in CARDS},
                "card_missing": (missing[0] if len(missing) == 1 else ("both" if missing else None)),
                "runs": sum(r["runs"] for r in parts.values()), "invalid_runs": sum(r["invalid_runs"] for r in parts.values()),
                "load_failed_runs": sum(r.get("load_failed_runs", 0) for r in parts.values()),
                "card_mismatch_runs": sum(r["card_mismatch_runs"] for r in parts.values()),
                "evidence": [e for c in CARDS if c in parts for e in parts[c]["evidence"]]})
    if not have:
        row.update({"worst_card": None, "verdict": "NO_DATA", "base_verdict": "NO_DATA", "reason": [], "flags": [],
                    "fps_avg": None, "fps_min": None, "fps_max": None, "low1_fps": None, "low1_min": None, "fps_spread_pct": None,
                    "rss_spread_pct": None, "reference_0_98": None})
        return row

    def badness(c):
        m = _pt04_margin(have[c])
        return (VERDICT_SEVERITY.get(have[c]["base_verdict"], 0), -m if m is not None else float("inf"))

    worst = max(sorted(have), key=badness)
    w = have[worst]
    reasons = list(w["reason"])
    flags = []
    for c in CARDS:
        if c not in have:
            continue
        if c != worst and VERDICT_SEVERITY.get(have[c]["base_verdict"]) == VERDICT_SEVERITY.get(w["base_verdict"]):
            reasons += [x for x in have[c]["reason"] if x not in reasons]
        flags += [f for f in have[c]["flags"] if f not in flags]
    flags += ["card_missing=%s" % c for c in missing]
    refs = [have[c]["reference_0_98"] for c in have]
    row.update({"worst_card": worst, "verdict": w["verdict"], "base_verdict": w["base_verdict"], "reason": reasons, "flags": flags,
                "fps_avg": w["fps_avg"], "fps_min": w["fps_min"], "fps_max": w["fps_max"], "low1_fps": w["low1_fps"], "low1_min": w["low1_min"],
                "fps_spread_pct": w["fps_spread_pct"], "rss_spread_pct": w["rss_spread_pct"],
                "reference_0_98": "NOT_MET" if "NOT_MET" in refs else ("MET" if refs and all(x == "MET" for x in refs) else None)})
    return row


def judge_pt04(runs):
    rows = []
    devices = []
    base = [r for r in runs if r["bench"] in SCENE_BENCHES and not r["soak"] and not r["redraw"]]
    for key in _device_rows([r for r in base if r["measurement"] == "real_use"]):
        cls = key[1]
        crit_cls = cls if cls in FPS_CRIT else "low"
        quality = JUDGE_QUALITY.get(crit_cls, "low")
        mine = [r for r in base if device_key(r) == key]
        groups = {}
        invalid = {}
        load_failed = {}
        mismatch = {}
        planned = {}
        for r in mine:
            # v0.6.2 — 카드 열림 · 닫힘 = 다른 설정(D-134): 칸 card로 따로 묶는다. P7-J2 — 끝 칸 = 계획 부분(p7 ⑧ small_window · 그 밖 "")
            gk = (r["bench"], r["variant"], r["measurement"], r["quality"], r["resolution"], r["window_mode"], r["card"] or "", r["plan_part"] or "")
            if r["planned_reps"]:
                planned[gk] = r["planned_reps"]
            # P7-P(R-α L): §3.1 MC-2 부하 통제 실패 실행 = 판정 무효(있던 규칙 — 판정기가 GPU 칸에서만 빼던 것을 PT-04 판정에도). 무효로 세고 따로 셈
            if r["status"] != "COMPLETED" or r["draw_short"] or r["load_control_failed"]:
                invalid.setdefault(gk, []).append(r)
                if r["load_control_failed"]:
                    load_failed.setdefault(gk, []).append(r)
                continue
            if r["card_state_ok"] is False:                      # 카드 상태가 요청과 다름 → 판정에서 빼고 센다(D-134)
                mismatch.setdefault(gk, []).append(r)
                continue
            groups.setdefault(gk, []).append(r)
        for gk in list(invalid) + list(mismatch):
            groups.setdefault(gk, [])
        drows = []
        puzzle_parts = {}
        for gk, rs in sorted(groups.items(), key=lambda kv: (kv[0][:6], kv[0][7], _card_order(kv[0][6]))):
            row = _pt04_row(key, crit_cls, quality, gk, rs, len(invalid.get(gk, [])), len(mismatch.get(gk, [])), planned.get(gk),
                            len(load_failed.get(gk, [])))
            drows.append(row)
            if row["role"] == "card_part":
                puzzle_parts.setdefault(gk[:6], {})[row["card"]] = row
        for pk, parts in sorted(puzzle_parts.items()):          # 나쁜 쪽 행을 그 설정 행들 바로 뒤에
            worst = _pt04_puzzle_worst(parts)
            last = max(i for i, r in enumerate(drows) if r["role"] == "card_part" and
                       (r["bench"], r["variant"], r["measurement"], r["quality"], r["resolution"], r["window_mode"]) == pk)
            drows.insert(last + 1, worst)
        rows += drows
        judged_rows = [r for r in drows if r["judged"] and r["verdict"] != "NO_DATA" and r["role"] != "card_part"]
        dv = _device_verdict(key, judged_rows, SCENE_BENCHES, lambda rr: rr["bench"])
        # 반복 수는 카드 설정 행도 본다(나쁜 쪽이 다른 카드여도 한 설정이 5회 미만이면 short — §2.4 p7 ① 카드마다 5 + 3)
        dv["reps"] = "short" if any("reps_short" in r["reason"] for r in drows if r["judged"] and r["verdict"] != "NO_DATA") or dv["missing"] else "ok"
        dv["flags"] = sorted({f for r in judged_rows for f in r["flags"]})
        dv["quality"] = quality
        dv["criterion"] = {"fps_avg": FPS_CRIT[crit_cls][0], "low1_fps": FPS_CRIT[crit_cls][1]}
        dv["card_missing"] = ["%s %s: %s" % (r["bench"], r["variant"], r["card_missing"]) for r in drows
                              if r["role"] == "puzzle_worst" and r["judged"] and r.get("card_missing")]
        dv["card_mismatch_runs"] = sum(r["card_mismatch_runs"] for r in drows if r["role"] != "puzzle_worst")
        dv["load_failed_runs"] = sum(r["load_failed_runs"] for r in drows if r["role"] != "puzzle_worst")
        dv["small_window_rows"] = sum(1 for r in drows if r.get("plan_part") == SMALL_WINDOW_PART)
        devices.append(dv)
    return {"format": "boko.pt04_verdict", "criteria": FPS_CRIT, "reference_0_98": FPS_REF_098, "rows": rows, "devices": devices,
            "note": "OD-29 승인 전 기본값(PF-2 계수 1.0) — 58.8은 참고 열 reference_0_98. 판정 행 = 실사용 · 판정 품질(low = low, normal = medium). "
                    "v0.6.2 D-134: BENCH-01 퍼즐 = 카드 열림 · 닫힘 설정마다 계산(role card_part)하고 판정 칸은 나쁜 쪽(role puzzle_worst · worst_card · "
                    "by_card), 한쪽만 있으면 card_missing. card_open_at_ready가 요청과 다른 실행은 판정에서 빼고 card_mismatch_runs로 셈. "
                    "P7-J2: p7 ⑧ 최소 창(plan.json p7_small_window · 실행 이름 창 태그 — §2.4 참고)은 판정 행이 아님(plan_part small_window · "
                    "reference_small_window, 반복 수는 planned_reps와 대조 — reps_below_plan). "
                    "P7-P: conditions.json 부하 통제 실패(MC-2 — §3.1 판정 무효) 실행은 무효(invalid_runs)로 빼고 load_failed_runs로 따로 셈"}


# -------------------------------------------------------------------------------------------------------------------- PT-05
def soak_checkpoints(run):
    cps = {}
    for line in _read_text(os.path.join(run["dir"], "soak_checkpoints.jsonl")).splitlines():
        line = line.strip()
        if not line:
            continue
        try:
            c = json.loads(line)
        except ValueError:
            continue
        if isinstance(c, dict) and _num(c.get("lap")) is not None:
            cps[int(c["lap"])] = c
    field = (run["soak_field"] or {}).get("checkpoints")
    if isinstance(field, list):
        for c in field:
            if isinstance(c, dict) and _num(c.get("lap")) is not None:
                cps.setdefault(int(c["lap"]), c)
    return [cps[k] for k in sorted(cps)]


def align_rss(run, cps):
    """검사점마다 RSS(MiB): rss.csv에서 t_ms/1000과 가장 가까운 표본(±RSS_ALIGN_S) — 없으면 검사점 rss_mib(엔진 안 ps). (값 목록, 출처)"""
    rows = rss_rows(run)
    out = []
    src = set()
    for c in cps:
        t = _num(c.get("t_ms"))
        v = None
        if rows and t is not None:
            ts = t / 1000.0
            best = min(rows, key=lambda r: abs(r[0] - ts))
            if abs(best[0] - ts) <= RSS_ALIGN_S:
                v = round(best[1] / 1024.0, 1)
                src.add("rss.csv")
        if v is None and _num(c.get("rss_mib")) is not None:
            v = float(c["rss_mib"])
            src.add("checkpoint")
        out.append(v)
    return out, ",".join(sorted(src)) or "none"


def align_footprint(run, cps):
    """검사점마다 footprint(MiB): rss.csv footprint_kib에서 t_ms/1000과 가장 가까운 표본(±FOOTPRINT_ALIGN_S). (값 목록, 출처)"""
    rows = footprint_rows(run)
    out = []
    for c in cps:
        t = _num(c.get("t_ms"))
        v = None
        if rows and t is not None:
            ts = t / 1000.0
            best = min(rows, key=lambda r: abs(r[0] - ts))
            if abs(best[0] - ts) <= FOOTPRINT_ALIGN_S:
                v = round(best[1] / 1024.0, 1)
        out.append(v)
    return out, ("rss.csv:footprint_kib" if rows else "none")


def judge_one_soak(run):
    cps = soak_checkpoints(run)
    laps = len(cps)
    sf = run["soak_field"] or {}
    dur = _num(sf.get("duration_s"))
    if dur is None and cps:
        dur = _num(cps[-1].get("wall_s"))
        if dur is None and _num(cps[-1].get("t_ms")) is not None and _num(cps[0].get("t_ms")) is not None:
            dur = (float(cps[-1]["t_ms"]) - float(cps[0]["t_ms"])) / 1000.0 + (_num(cps[0].get("lap_ms")) or 0.0) / 1000.0
    rss, rss_src = align_rss(run, cps)
    fpt, fp_src = align_footprint(run, cps)
    log = _read_text(os.path.join(run["dir"], "stdout.log"))
    err_lines = [ln for ln in log.splitlines() if ERROR_LINE_RE.search(ln)]
    pt_lines = [ln for ln in log.splitlines() if "presentation_timeout" in ln]
    hook_lines = [ln for ln in log.splitlines() if HOOK_RE.search(ln)]
    last = cps[-1] if cps else {}
    timed_out = os.path.exists(os.path.join(run["dir"], "timeout.json"))
    stab = {"result": run["status"], "crash": run["status"] != "COMPLETED", "timeout": timed_out,
            "error_lines": max(len(err_lines), int(_num(last.get("error_lines")) or 0)),
            "presentation_timeouts": max(len(pt_lines), int(_num(last.get("presentation_timeouts")) or 0)),
            "hook_errors": max(len(hook_lines), int(_num(last.get("hook_errors")) or 0)),
            "error_samples": err_lines[:5], "hook_samples": hook_lines[:5]}
    stab_fail = []
    if stab["crash"]:
        stab_fail.append("result %s" % run["status"])
    if timed_out:
        stab_fail.append("external timeout")
    for k in ("error_lines", "presentation_timeouts", "hook_errors"):
        if stab[k]:
            stab_fail.append("%s %d" % (k, stab[k]))
    long_enough = laps >= SOAK_MIN_LAPS and dur is not None and dur >= SOAK_MIN_S
    crit = {}
    leak_fail = []
    unknown = []
    cells_undecidable = []
    base_i = next((i for i, c in enumerate(cps) if int(c["lap"]) == SOAK_WARMUP_LAPS + 1), None)
    orphan_bad = [int(c["lap"]) for c in cps if int(_num(c.get("orphan_nodes")) or 0) != 0]
    crit["L-1"] = {"status": "fail" if orphan_bad else ("ok" if cps else "unknown"), "laps_bad": orphan_bad}
    if base_i is None:
        for k in ("L-2", "L-3", "L-4", "L-5", "L-6"):
            crit[k] = {"status": "unknown", "note": "base lap %d missing" % (SOAK_WARMUP_LAPS + 1)}
        unknown.append("base_missing")
    else:
        b = cps[base_i]
        after = cps[base_i:]
        for k, field in (("L-2", "node_count"), ("L-3", "event_connections")):
            bad = [int(c["lap"]) for c in after if _num(c.get(field)) != _num(b.get(field))]
            crit[k] = {"status": "fail" if bad else "ok", "base": b.get(field), "laps_bad": bad, "end": cps[-1].get(field)}
        dres = (_num(cps[-1].get("resource_count")) or 0) - (_num(b.get("resource_count")) or 0)
        crit["L-6"] = {"status": "fail" if dres > L6_RESOURCES else "ok", "delta": dres, "limit": L6_RESOURCES}
        # D-135 ①: 0 · 없음 = 측정 못 함(릴리스 템플릿 MEMORY_STATIC = 0) — 0을 값으로 쓰지 않는다
        static = [x if (x is not None and x > 0) else None for x in (_num(c.get("static_mib")) for c in after)]
        static_pts = [x for x in static if x is not None]
        static_ok = bool(static_pts)
        rss_after = rss[base_i:]
        rss_ok = all(x is not None for x in rss_after) and bool(rss_after)
        fp_after = fpt[base_i:]
        fp_ok = all(x is not None for x in fp_after) and bool(fp_after)
        hours = [(_num(c.get("t_ms")) or 0.0) / 3600000.0 for c in after]
        l5 = {}
        if static_ok:
            ds = static_pts[-1] - static_pts[0]
            l5["static"] = {"delta_mib": round(ds, 2), "limit": L5_STATIC_MIB, "status": "fail" if ds > L5_STATIC_MIB else "ok"}
        else:
            l5["static"] = dict(STATIC_UNAVAILABLE)
        if rss_ok:
            dr = rss_after[-1] - rss_after[0]
            l5["rss"] = {"delta_mib": round(dr, 1), "limit": L5_RSS_MIB, "status": "fail" if dr > L5_RSS_MIB else "ok", "source": rss_src}
        else:
            l5["rss"] = {"status": "unknown", "note": "rss missing at some checkpoints", "source": rss_src}
        if fp_ok:
            df = fp_after[-1] - fp_after[0]
            l5["footprint"] = {"delta_mib": round(df, 1), "limit": L5_FOOTPRINT_MIB, "status": "fail" if df > L5_FOOTPRINT_MIB else "ok",
                               "source": fp_src}
        else:
            l5["footprint"] = {"status": "unknown", "note": "footprint_kib 없음(또는 검사점 근처 표본 없음) — L-4 · L-5 판정 불가(v0.6.1 D-131)",
                               "source": fp_src}
        crit["L-5"] = {"status": _combine([l5["static"]["status"], l5["rss"]["status"], l5["footprint"]["status"]]), "parts": l5}
        l4 = {}
        sl_s = lsq_slope(hours, static) if static_ok else None
        sl_r = lsq_slope(hours, rss_after) if rss_ok else None
        sl_f = lsq_slope(hours, fp_after) if fp_ok else None
        objs = [_num(c.get("object_count")) for c in after]
        sl_o = lsq_slope(hours, objs)
        base_obj = _num(b.get("object_count"))
        sl_o_pct = (sl_o / base_obj * 100.0) if (sl_o is not None and base_obj) else None
        for name, val, lim, ok_in in (("static_mib_per_h", sl_s, L4_STATIC_MIB_H, static_ok), ("rss_mib_per_h", sl_r, L4_RSS_MIB_H, rss_ok),
                                      ("footprint_mib_per_h", sl_f, L4_FOOTPRINT_MIB_H, fp_ok),
                                      ("object_pct_per_h", sl_o_pct, L4_OBJECT_PCT_H, True)):
            if name == "static_mib_per_h" and not static_ok:
                l4[name] = dict(STATIC_UNAVAILABLE)
                continue
            if val is None:
                l4[name] = {"status": "unknown"}
                continue
            st = "fail" if val > lim else "ok"
            if not long_enough:
                st = "reference_" + st                          # 짧은 실행의 기울기 = 참고(판정에 넣지 않음)
            l4[name] = {"value": round(val, 3), "limit": lim, "status": st}
        crit["L-4"] = {"status": _combine([x["status"] for x in l4.values()]), "parts": l4}
        if not static_ok:                                   # 칸만 판정 불가 — L-4 · L-5 묶음은 RSS · footprint(· 객체)로(D-135 ①)
            cells_undecidable += [{"cell": "L-4 static_mib_per_h", "verdict": "UNDECIDABLE", "reason": "static_unavailable"},
                                  {"cell": "L-5 static", "verdict": "UNDECIDABLE", "reason": "static_unavailable"}]
        if not rss_ok:
            unknown.append("rss_missing")
        if not fp_ok:
            unknown.append("footprint_missing")
    for k in ("L-1", "L-2", "L-3", "L-5", "L-6"):
        if crit.get(k, {}).get("status") == "fail":
            leak_fail.append(k)
    if crit.get("L-4", {}).get("status") == "fail":
        leak_fail.append("L-4")
    if leak_fail:
        leak = "fail"
    elif all(crit.get(k, {}).get("status") == "ok" for k in ("L-1", "L-2", "L-3", "L-4", "L-5", "L-6")):
        leak = "ok"
    else:
        leak = "unknown"
    stability = "fail" if stab_fail else "ok"
    reasons = []
    note = class_note(run["class"]) if run["class"] in APPROX_CLASSES else None
    if not cps and run["result"] is None:
        v = "NO_DATA"
    elif note:
        v = "REFERENCE_ONLY"
        reasons.append(note)
    elif leak == "fail" or stability == "fail":
        v = "NOT_MET"
    elif laps < SOAK_MIN_LAPS:
        v = "UNDECIDABLE"
        reasons.append("laps_short")
    elif dur is None or dur < SOAK_MIN_S:
        v = "UNDECIDABLE"
        reasons.append("duration_short")
    elif leak != "ok":
        v = "UNDECIDABLE"
        reasons += unknown or ["leak_unknown"]
    else:
        v = "MET"
    table = []
    for c, rv, fv in zip(cps, rss, fpt):
        table.append(dict({k: c.get(k) for k in ("lap", "t_ms", "wall_s", "lap_ms", "node_count", "object_count", "resource_count", "orphan_nodes",
                                             "static_mib", "video_mib", "event_connections", "error_lines")}, rss_mib=rv, footprint_mib=fv))
    return {"device_id": run["device_id"], "class": run["class"], "os_share": os_share(run["os"]), "verdict": v, "reason": reasons,
            "laps": laps, "duration_s": round(dur, 1) if dur is not None else None, "stopped": sf.get("stopped"),
            "leak": leak, "leak_fail": leak_fail, "stability": stability, "stability_fail": stab_fail, "criteria": crit, "stability_detail": stab,
            "rss_source": rss_src, "footprint_source": fp_src, "checkpoints": table,
            "static_memory": "unavailable" if any(c["reason"] == "static_unavailable" for c in cells_undecidable) else
                             ("measured" if base_i is not None else "unknown"),
            "cells_undecidable": cells_undecidable,
            "evidence": run_evidence(run, ("soak_checkpoints.jsonl", "stdout.log", "timeout.json", "conditions.json"))}


def _combine(sts):
    sts = [s for s in sts if s != "unavailable"]           # D-135 ① 측정 못 한 칸(정적 메모리 — 릴리스)은 묶음 판정에서 뺀다
    if not sts:
        return "unknown"
    if "fail" in sts:
        return "fail"
    if all(s == "ok" for s in sts):
        return "ok"
    if all(s in ("ok", "reference_ok") for s in sts) and "reference_ok" in sts:
        return "reference_ok"
    return "unknown" if "unknown" in sts or "unsupported" in sts else ("reference_fail" if "reference_fail" in sts else "unknown")


def judge_pt05(runs):
    soaks = [r for r in runs if r["soak"]]
    rows = [judge_one_soak(r) for r in soaks]
    # 판정 줄(§8 머리 v0.6.2): 자료 없는 등급도 줄 — PT-05는 기기 등급 규칙의 예외(그 OS 몫)라 normal도 NO_DATA(UNDECIDABLE no_reference_device 아님)
    for cls, share in (("normal", "unknown"), ("low", "windows")):
        if not any(r["class"] == cls for r in rows):
            rows.append({"device_id": "-", "class": cls, "os_share": share, "verdict": "NO_DATA", "reason": [], "laps": 0, "duration_s": None,
                         "stopped": None, "leak": "unknown", "leak_fail": [], "stability": "unknown", "stability_fail": [], "criteria": {},
                         "stability_detail": {}, "rss_source": "none", "footprint_source": "none", "checkpoints": [], "static_memory": "unknown",
                         "cells_undecidable": [], "evidence": []})
    order = {"normal": 1, "low": 2}
    rows.sort(key=lambda r: (order.get(r["class"], 0), r["class"], r["device_id"]))
    return {"format": "boko.pt05_verdict", "rows": rows,
            "limits": {"laps_min": SOAK_MIN_LAPS, "duration_min_s": SOAK_MIN_S, "warmup_laps": SOAK_WARMUP_LAPS, "L4_static_mib_h": L4_STATIC_MIB_H,
                       "L4_rss_mib_h": L4_RSS_MIB_H, "L4_footprint_mib_h": L4_FOOTPRINT_MIB_H, "L4_object_pct_h": L4_OBJECT_PCT_H,
                       "L5_static_mib": L5_STATIC_MIB, "L5_rss_mib": L5_RSS_MIB, "L5_footprint_mib": L5_FOOTPRINT_MIB,
                       "L6_resources": L6_RESOURCES},
            "note": "PT-05 — 기기 행마다 그 OS 몫(M4 = macOS 몫). L-4 · L-5는 RSS와 footprint(v0.6.1 D-131)에 같은 한도 — 둘 다 만족해야 하고 "
                    "footprint가 없으면 판정 불가(footprint_missing). L-4 기울기는 20바퀴 · 2시간이 안 되면 참고(reference_*, D-135 ②). 정적 메모리가 모두 0 · 없음"
                    "(릴리스 템플릿) = L-4 · L-5 정적 칸만 UNDECIDABLE static_unavailable(cells_undecidable) — L-4 · L-5는 RSS · footprint로(D-135 ①)"}


# -------------------------------------------------------------------------------------------------------------------- PT-06
def _scalar_stat(run, name):
    """결과 summary의 {median, p95, max} 또는 "미지원"(gpu_render_ms)"""
    v = run["summary"].get(name)
    if isinstance(v, dict):
        return {k: _num(v.get(k)) for k in ("median", "p95", "max")}
    if isinstance(v, str):
        return v
    return None


def _outer_stats(run):
    cond = _read_json(os.path.join(run["dir"], "conditions.json")) or {}
    cpu = _outer(run, "cpu.csv", "proc_cpu_pct")
    threads = run["threads"]
    out = {"proc_cpu_pct": _stat3(cpu),
           "proc_cpu_pct_norm": _stat3([x / threads for x in cpu]) if (cpu and threads) else None}
    g = _outer(run, "gpu_util.csv", "gpu_util_pct")
    if not g:
        out["gpu_util_pct"] = "미측정(표본 없음)"
    else:
        zeros = sum(1 for x in g if x == 0)
        best = cur = 0
        for x in g:
            cur = cur + 1 if x == 0 else 0
            best = max(best, cur)
        mc_ok = cond.get("mc1_ok") is True and cond.get("load_ok") is not False and cond.get("load_control_failed") is not True
        if zeros / len(g) > GPU_ZERO_SHARE_MAX or best > GPU_ZERO_RUN_MAX:
            out["gpu_util_pct"] = "미측정(샘플러 0)"
        elif not mc_ok:
            out["gpu_util_pct"] = "미측정(MC-1 · MC-2 통과 아님)"
        else:
            out["gpu_util_pct"] = _stat3(g)
    return out


def _agg(cells):
    """실행별 {median, p95, max} → 장면 값(중앙값의 중앙값 · p95의 중앙값 · 최대의 최대). 모두 문자열(미지원 · 미측정)이면 그 문자열"""
    d = [c for c in cells if isinstance(c, dict)]
    if not d:
        s = [c for c in cells if isinstance(c, str)]
        return s[0] if s else None
    def m(k):
        v = [x.get(k) for x in d if x.get(k) is not None]
        return v
    med, p95, mx = m("median"), m("p95"), m("max")
    return {"median": round(statistics.median(med), 3) if med else None, "p95": round(statistics.median(p95), 3) if p95 else None,
            "max": round(max(mx), 3) if mx else None}


def judge_pt06(runs, budgets):
    base = [r for r in runs if r["bench"] in SCENE_BENCHES and not r["soak"] and not r["redraw"] and r["status"] == "COMPLETED"
            and not r["draw_short"]]
    rows = []
    sweeps = []
    devices = []
    for key in _device_rows(base, always=("low",) + PLANNED_CLASSES):
        mine_all = [r for r in base if device_key(r) == key]
        # 카드 상태가 요청과 다른 실행 = 설정 이름이 틀린 실행 → 표 · 스윕 어디에도 넣지 않고 센다(Queen 결정 — pt04와 같음)
        mine = [r for r in mine_all if r["card_state_ok"] is not False]
        mismatch = {}
        for r in mine_all:
            if r["card_state_ok"] is False:
                mk = (r["bench"], r["variant"], r["measurement"], r["quality"], r["resolution"], r["window_mode"], r["render_scale"], r["card"] or "")
                mismatch[mk] = mismatch.get(mk, 0) + 1
        groups = {}
        for r in mine:
            if r["measurement"] not in ("real_use", "headroom"):
                continue
            # v0.6.2 — 카드 열림 · 닫힘 = 다른 설정(D-134): 끝 칸 card로 따로 묶는다
            gk = (r["bench"], r["variant"], r["measurement"], r["quality"], r["resolution"], r["window_mode"], r["render_scale"], r["card"] or "")
            groups.setdefault(gk, []).append(r)
        drows = []
        over = 0
        for gk, rs in sorted(groups.items(), key=lambda kv: (tuple(str(x) for x in kv[0][:7]), _card_order(kv[0][7]))):
            cells = {n: _agg([_scalar_stat(r, n) for r in rs]) for n in PT06_SCALAR}
            outer = [_outer_stats(r) for r in rs]
            for n in PT06_OUTER:
                cells[n] = _agg([o[n] for o in outer])
            missing = [n for n, v in cells.items() if v is None]
            bud = {}
            for metric, stat, bname in PT06_BUDGETS:
                b = budgets.get(bname)
                v = cells.get(metric)
                if b is None or not isinstance(v, dict) or v.get(stat) is None:
                    bud[bname] = "-"
                else:
                    bud[bname] = "over" if v[stat] > b["max"] else "ok"
            over += sum(1 for x in bud.values() if x == "over")
            drows.append({"device_id": key[0], "class": key[1], "bench": gk[0], "variant": gk[1], "measurement": gk[2], "quality": gk[3],
                          "resolution": gk[4], "window_mode": gk[5], "render_scale": gk[6], "card": gk[7] or None,
                          "scene_key": scene_key(gk[1], gk[7]), "runs": len(rs), "card_mismatch_runs": mismatch.get(gk, 0),
                          "cells": cells, "missing": missing,
                          "budget": bud, "evidence": [e for r in rs for e in run_evidence(r, ("cpu.csv", "gpu_util.csv"))]})
        sw = []
        for b in (SWEEP_BENCHES if mine else ()):
            by_scale = {}
            other_q = 0
            for r in mine:                                      # 스윕 ② = 카드 열림만(D-134 Q-K-4) — 0.75 점의 ① 여유 닫힘 실행을 섞지 않는다
                if r["bench"] == b and r["measurement"] == "headroom" and r["render_scale"] is not None and r["card"] != "closed":
                    if r["quality"] != SWEEP_QUALITY:           # P7-J2 J-3 — 같은 품질끼리만(③ medium 여유 배율 1.0을 1.0 점에 섞지 않음)
                        other_q += 1
                        continue
                    by_scale.setdefault(round(r["render_scale"], 2), []).append(r)
            p50 = {}
            for sc in SWEEP_SCALES:
                vals = [_num(r["summary"].get("frame_ms_p50")) for r in by_scale.get(sc, [])]
                if not any(v is not None for v in vals):
                    vals = [pct_rank((r["result"] or {}).get("frame_ms") or [], 0.5) for r in by_scale.get(sc, [])]
                v = [x for x in vals if x is not None]
                p50[sc] = round(statistics.median(v), 3) if v else None
            red = {}
            for sc in SWEEP_SCALES[1:]:
                red[str(sc)] = (round((p50[1.0] - p50[sc]) / p50[1.0] * 100.0, 1)
                                if p50.get(1.0) and p50.get(sc) is not None else None)
            r05 = red.get("0.5")
            if r05 is None:
                bott = None
            elif r05 >= SWEEP_GPU_PCT:
                bott = "GPU 한계 가능성 높음"
            elif r05 <= SWEEP_CPU_PCT:
                bott = "CPU 한계"
            else:
                bott = "혼합(경계 사이)"
            reps = {str(sc): len(by_scale.get(sc, [])) for sc in SWEEP_SCALES}
            sw.append({"device_id": key[0], "class": key[1], "bench": b, "quality": SWEEP_QUALITY, "other_quality_runs": other_q,
                       "frame_ms_p50": {str(k): v for k, v in p50.items()},
                       "reduction_pct": red, "bottleneck": bott, "runs": reps,
                       "evidence": [e for sc in SWEEP_SCALES for r in by_scale.get(sc, []) for e in run_evidence(r)]})
        rows += drows
        sweeps += sw
        # 보고형 완성도(§8 머리 · TEST_PLAN §6.4): 장면 4종 × (실사용 5 · 여유 3) 모든 칸 + 스윕 BENCH-01 · 02 × 배율 3 × 3
        gaps = []
        for b in SCENE_BENCHES:
            for meas, need in (("real_use", REAL_USE_REPS), ("headroom", HEADROOM_REPS)):
                cand = [r for r in drows if r["bench"] == b and r["measurement"] == meas]
                if not cand:
                    gaps.append("%s %s: no run" % (b, meas))
                    continue
                best = max(cand, key=lambda r: r["runs"])
                if best["runs"] < need:
                    gaps.append("%s %s: runs %d < %d" % (b, meas, best["runs"], need))
                for n in best["missing"]:
                    gaps.append("%s %s: %s" % (b, meas, n))
        for s in sw:
            for sc, n in s["runs"].items():
                if n < HEADROOM_REPS:
                    gaps.append("sweep %s x%s: runs %d < %d" % (s["bench"], sc, n, HEADROOM_REPS))
        note = class_note(key[1])
        if not mine_all:
            v = "NO_DATA"
            reason = ["no_reference_device"] if key[1] in PLANNED_CLASSES else []
        else:
            v = "INCOMPLETE" if gaps else "COMPLETE"
            reason = [note] if note else []
        devices.append({"device_id": key[0], "class": key[1], "verdict": v, "reason": reason, "scenes": len({r["bench"] for r in drows}),
                        "over": over, "gaps": gaps, "card_mismatch_runs": sum(mismatch.values()),
                        "bottlenecks": [{"bench": s["bench"], "bottleneck": s["bottleneck"]} for s in sw],
                        "reference": note is not None,
                        "evidence": sorted({e for r in drows for e in r["evidence"]})})
    return {"format": "boko.pt06_verdict", "rows": rows, "sweeps": sweeps, "devices": devices,
            "note": "보고형(TEST_PLAN §6.4) — COMPLETE = 표가 빠짐없음. §1.3 예산 = 경고 열(budget). 기준 기기 아닌 행은 reference. "
                    "v0.6.2: 카드 열림 · 닫힘은 다른 행(card), 스윕은 카드 열림만(D-134). P7-J2: 스윕은 품질 low만(§2.4 ② — 다른 품질 = other_quality_runs)"}


# -------------------------------------------------------------------------------------------------------------------- PT-02
def stage_pass_rows(run):
    """스테이지 패스 줄(`boko.soak_stage_row`) — soak_stage_pass.jsonl(바로 덧붙인 줄 — 크래시에도 남음) 먼저, 결과 soak.stage_pass[]로 채움. 차례 = i"""
    rows = {}
    for idx, line in enumerate(_read_text(os.path.join(run["dir"], STAGE_PASS_FILE)).splitlines()):
        line = line.strip()
        if not line:
            continue
        try:
            c = json.loads(line)
        except ValueError:
            continue
        if isinstance(c, dict) and c.get("kind"):
            rows[int(c["i"]) if _num(c.get("i")) is not None else idx] = c
    field = (run["soak_field"] or {}).get("stage_pass")
    if isinstance(field, list):
        for idx, c in enumerate(field):
            if isinstance(c, dict) and c.get("kind"):
                rows.setdefault(int(c["i"]) if _num(c.get("i")) is not None else idx, c)
    return [rows[k] for k in sorted(rows)]


def _nodes(row):
    v = _num(row.get("node_count"))
    return int(v) if v is not None else None


def judge_one_stage_pass(run):
    """D-135 ④ — 월드마다 기준 = 허브 두 번째 진입(첫 hub_after_stage) node_count. 그 뒤 진입 > 기준 = increased(NOT_MET), < 기준 = decreased
    (통과 · 값을 적음 — 무엇이 사라졌는지는 측정 보고서 몫), 모든 줄 orphan_nodes = 0"""
    rows = stage_pass_rows(run)
    worlds = {}
    order = []
    orphan_bad = []
    unstable = 0
    for r in rows:
        kind = str(r.get("kind") or "")
        orph = int(_num(r.get("orphan_nodes")) or 0)
        if orph != 0:
            orphan_bad.append({"kind": kind, "world": r.get("world") or "", "stage": r.get("stage") or "", "orphans": orph})
        if r.get("stable") is False:
            unstable += 1
        if kind in ("hub_first", "hub_after_stage"):
            w = str(r.get("world") or "")
            if w not in worlds:
                worlds[w] = {"first": None, "after": []}
                order.append(w)
            if kind == "hub_first":
                if worlds[w]["first"] is None:
                    worlds[w]["first"] = r
            else:
                worlds[w]["after"].append(r)
    kinds = [str(r.get("kind") or "") for r in rows]
    complete = run["status"] == "COMPLETED" and "map_end" in kinds
    wrows = []
    for w in order:
        first, after = worlds[w]["first"], worlds[w]["after"]
        orph_w = [o for o in orphan_bad if o["world"] == w]
        wr = {"world": w, "hub_first_nodes": _nodes(first) if first else None, "visits": len(after), "baseline_nodes": None,
              "baseline_stage": None, "max_nodes": None, "min_nodes": None, "increased": [], "decreased": [], "orphans": orph_w,
              "verdict": "UNDECIDABLE", "reason": [], "flags": []}
        if not after:
            wr["reason"].append("baseline_missing")             # 허브 진입이 한 번뿐 — 두 번째 진입 기준이 없다
        else:
            base = _nodes(after[0])
            later = [(a, _nodes(a)) for a in after[1:]]
            if base is None or any(n is None for _a, n in later):
                wr["reason"].append("nodes_missing")
            else:
                wr["baseline_nodes"] = base
                wr["baseline_stage"] = after[0].get("stage") or ""
                vals = [base] + [n for _a, n in later]
                wr["max_nodes"], wr["min_nodes"] = max(vals), min(vals)
                wr["increased"] = [{"stage": a.get("stage") or "", "nodes": n, "delta": n - base} for a, n in later if n > base]
                wr["decreased"] = [{"stage": a.get("stage") or "", "nodes": n, "delta": n - base} for a, n in later if n < base]
                if wr["hub_first_nodes"] is not None:
                    wr["first_to_baseline_delta"] = base - wr["hub_first_nodes"]   # 첫 진입에만 있는 노드(안내 · 첫 캐시) — 참고
        if wr["increased"]:
            wr["reason"].append("increased")
        if orph_w:
            wr["reason"].append("orphans")
        if wr["increased"] or orph_w:
            wr["verdict"] = "NOT_MET"
        elif not wr["reason"]:
            wr["verdict"] = "MET"
        if wr["decreased"]:
            wr["flags"].append("decreased")
        wrows.append(wr)
    run_orph = [o for o in orphan_bad if o["world"] not in worlds]   # 월드맵 줄(map_start · map_end)
    reasons = []
    flags = []
    if not rows:
        v = "NO_DATA"
    elif any(w["verdict"] == "NOT_MET" for w in wrows) or run_orph:
        v = "NOT_MET"
        reasons += sorted({x for w in wrows for x in w["reason"] if x in ("increased", "orphans")} | ({"orphans"} if run_orph else set()))
    elif not complete:
        v = "UNDECIDABLE"
        reasons.append("pass_incomplete")
    elif not wrows:
        v = "UNDECIDABLE"
        reasons.append("no_hub_rows")
    elif any(w["verdict"] == "UNDECIDABLE" for w in wrows):
        v = "UNDECIDABLE"
        reasons += sorted({x for w in wrows for x in w["reason"]})
    else:
        v = "MET"
    if any(w["decreased"] for w in wrows):
        flags.append("decreased")
    if unstable:
        flags.append("unstable_checkpoints=%d" % unstable)
    return {"device_id": run["device_id"], "class": run["class"], "status": run["status"], "complete": complete, "verdict": v, "reason": reasons,
            "flags": flags, "worlds": len(wrows), "increased": sum(1 for w in wrows if w["increased"]),
            "decreased": sum(1 for w in wrows if w["decreased"]),
            "increased_entries": sum(len(w["increased"]) for w in wrows), "decreased_entries": sum(len(w["decreased"]) for w in wrows),
            "hub_visits": sum(w["visits"] for w in wrows), "rows": len(rows), "orphans_map": run_orph, "world_rows": wrows,
            "evidence": run_evidence(run, (STAGE_PASS_FILE, "stdout.log", "timeout.json"))}


def judge_pt02(runs):
    """PT-02 허브 노드 수(D-135 ④) — 정확 기준이라 기기와 무관(P7-L N-L07: M4 1회): 자료가 있는 기기 행은 등급과 상관없이 MET · NOT_MET.
    기기 행 판정 = 실행 중 나쁜 값(NOT_MET > UNDECIDABLE > MET). 자료 없는 등급(normal · low) = NO_DATA 줄"""
    passes = [r for r in runs if r["bench"] == STAGE_PASS_BENCH]
    prow = [judge_one_stage_pass(r) for r in passes]
    devices = []
    for key in _device_rows(passes):
        mine = [p for p in prow if (p["device_id"], p["class"]) == key]
        if not mine:
            devices.append({"device_id": key[0], "class": key[1], "verdict": "NO_DATA", "reason": [], "flags": [], "worlds": 0, "increased": 0,
                            "decreased": 0, "passes": 0, "evidence": []})
            continue
        worst = max(mine, key=lambda p: VERDICT_SEVERITY.get(p["verdict"], 0))
        reasons = []
        for p in mine:
            if VERDICT_SEVERITY.get(p["verdict"], 0) == VERDICT_SEVERITY.get(worst["verdict"], 0):
                reasons += [x for x in p["reason"] if x not in reasons]
        wset = {w["world"] for p in mine for w in p["world_rows"]}
        devices.append({"device_id": key[0], "class": key[1], "verdict": worst["verdict"], "reason": reasons,
                        "flags": sorted({f for p in mine for f in p["flags"]}), "worlds": len(wset),
                        "increased": len({w["world"] for p in mine for w in p["world_rows"] if w["increased"]}),
                        "decreased": len({w["world"] for p in mine for w in p["world_rows"] if w["decreased"]}),
                        "passes": len(mine), "evidence": sorted({e for p in mine for e in p["evidence"]})})
    # Queen 결정(P7-J 검증 뒤): 게이트가 읽는 값 = 자료가 있는 행 가운데 가장 나쁜 값(NO_DATA 행은 뺀다) — 마지막 줄 device=low 규칙과 따로
    with_data = [d for d in devices if d["verdict"] != "NO_DATA"]
    classes = []
    for d in with_data:
        if d["class"] not in classes:
            classes.append(d["class"])
    overall = {"verdict": max((d["verdict"] for d in with_data), key=lambda x: VERDICT_SEVERITY.get(x, 0)) if with_data else "NO_DATA",
               "devices": classes,
               "rule": "자료가 있는 기기 행 가운데 가장 나쁜 값(NOT_MET > UNDECIDABLE > MET) · NO_DATA 행은 뺀다 — 게이트가 읽는 값"}
    return {"format": "boko.pt02_verdict", "overall": overall, "rows": prow, "devices": devices, "exact_device_independent": True,
            "note": "PT-02 허브 노드 수(D-135 ④) — 월드마다 기준 = 허브 두 번째 진입(첫 hub_after_stage) node_count, 그 뒤 진입이 크면 NOT_MET(increased) · "
                    "작으면 통과 + decreased(값은 world_rows — 무엇이 사라졌는지는 측정 보고서), orphan_nodes = 0. 정확 기준이라 기기와 무관(N-L07). "
                    "시간 예산(stage_enter_ms · stage_exit_ms)은 pt01. increased · decreased = 그런 진입이 있는 월드 수(진입 수는 *_entries)"}


# -------------------------------------------------------------------------------------------------------------------- 출력
def _md_table(head, rows):
    out = ["| " + " | ".join(head) + " |", "|" + "---|" * len(head)]
    for r in rows:
        out.append("| " + " | ".join("-" if x is None else str(x) for x in r) + " |")
    return out


def _fmt_cell(c, k="median"):
    if isinstance(c, dict):
        return "%s / %s / %s" % (c.get("median"), c.get("p95"), c.get("max"))
    return c


CARD_LABEL = {"open": "열림", "closed": "닫힘"}


def _pt04_card_cell(r):
    if r.get("role") == "puzzle_worst":
        return "나쁜 쪽(%s)%s" % (CARD_LABEL.get(r.get("worst_card") or "", "-"),
                               (" · 빠짐 %s" % r["card_missing"]) if r.get("card_missing") else "")
    return CARD_LABEL.get(r.get("card") or "", "-")


def write_p7(out_dir, cmd, v):
    os.makedirs(out_dir, exist_ok=True)
    with open(os.path.join(out_dir, cmd + ".json"), "w", encoding="utf-8") as f:
        json.dump(v, f, ensure_ascii=False, indent=1)
    md = []
    if cmd == "pt03":
        md += ["# PT-03 메모리 사용량 판정", "", "- 달성 기준 max(rss_peak_mib, footprint_peak_mib) ≤ %.0f MiB(v0.6.1 — 대표값 = 실행 중앙값, footprint가 없으면 RSS만 = 기준 칸 rss_only) · 설계 상한 %.0f MiB 넘음 = 경고" % (
            v["rss_target_mib"], v["design_cap_mib"]), ""]
        md += _md_table(["기기", "등급", "판정", "까닭", "장면 수", "빠진 장면", "설계 상한 넘음", "카드 다름(뺀 실행)"],
                        [[d["device_id"], d["class"], d["verdict"], ",".join(d["reason"]), d["scenes"], ",".join(d.get("missing", [])),
                          d.get("over_design", 0), d.get("card_mismatch_runs", 0)] for d in v["devices"]])
        md += [""] + _md_table(["기기", "장면", "변형", "카드", "해상도", "품질", "실행", "판정 값 MiB", "기준", "RSS 대표(최대) MiB", "footprint 대표(최대) MiB",
                                "편차 %", "정적 MiB", "비디오 MiB", "텍스처 MiB", "RSS+비디오", "예산", "판정", "까닭"],
                               [[r["device_id"], r["bench"], r["variant"], CARD_LABEL.get(r.get("card") or "", "-"), r["resolution"], r["quality"], r["runs"],
                                 r["mem_peak_mib"], r["memory_basis"],
                                 "%s (%s)" % (r["rss_peak_mib"], r["rss_peak_max_mib"]),
                                 "%s (%s)" % (r["footprint_peak_mib"], r["footprint_peak_max_mib"]) if r["footprint_peak_mib"] is not None else "없음",
                                 r["rss_spread_pct"], r["static_peak_mib"] or "미지원",
                                 r["video_peak_mib"], r["texture_mib"], r["rss_plus_video_mib"], r["budget"], r["verdict"], ",".join(r["reason"])]
                                for r in v["rows"]])
    elif cmd == "pt04":
        md += ["# PT-04 프레임 레이트 판정", "", "- 기준(OD-29 승인 전 기본값): low fps_avg ≥ 30 ∧ low1 ≥ 24 · normal fps_avg ≥ 60 ∧ low1 ≥ 48 — 58.8은 참고 열",
               "- BENCH-01 퍼즐(v0.6.2 — D-134): 카드 열림 · 닫힘을 따로 계산하고 판정 칸 = 둘 중 나쁜 쪽(카드 칸 \"나쁜 쪽\" 행). 한쪽만 있으면 그 값 + "
               "card_missing. 카드 상태가 요청과 다른 실행은 판정에서 뺌(\"카드 다름\" 셈)",
               "- p7 ⑧ 최소 창(P7-J2 — 세션 plan.json p7_small_window와 실행 이름 창 태그로 가림, §2.4 \"참고 · 카드 열림만\"): 판정 행이 아니다"
               "(판정 \"-\" · reference_small_window). 반복 수는 그 행의 계획 반복 수(reps.small_window)와 대조 — 모자라면 reps_below_plan", ""]
        md += _md_table(["기기", "등급", "판정", "까닭", "장면 수", "반복", "표시", "카드 빠짐", "카드 다름(뺀 실행)", "⑧ 참고 행"],
                        [[d["device_id"], d["class"], d["verdict"], ",".join(d["reason"]), d["scenes"], d["reps"], ",".join(d["flags"]),
                          "; ".join(d.get("card_missing", [])), d.get("card_mismatch_runs", 0), d.get("small_window_rows", 0)]
                         for d in v["devices"]])
        md += [""] + _md_table(["기기", "장면", "변형", "카드", "측정", "품질", "해상도", "실행(무효 · 카드 다름)", "fps_avg 중앙(최소–최대)", "low1 중앙(최소)",
                                "편차 fps %", "판정", "까닭 · 표시", "참고 0.98"],
                               [[r["device_id"], r["bench"], r["variant"], _pt04_card_cell(r), r["measurement"], r["quality"], r["resolution"],
                                 ("%d (%d · %d)" % (r["runs"], r["invalid_runs"], r.get("card_mismatch_runs", 0)) if not r.get("load_failed_runs")
                                  else "%d (%d — 부하 %d · %d)" % (r["runs"], r["invalid_runs"], r["load_failed_runs"], r.get("card_mismatch_runs", 0))),
                                 "%s (%s–%s)" % (r["fps_avg"], r["fps_min"], r["fps_max"]),
                                 "%s (%s)" % (r["low1_fps"], r["low1_min"]), r["fps_spread_pct"], r["verdict"], ",".join(r["reason"] + r["flags"]),
                                 r["reference_0_98"]] for r in v["rows"]])
    elif cmd == "pt05":
        md += ["# PT-05 장시간 실행(누수 · 안정성) 판정", ""]
        md += _md_table(["기기", "등급", "OS 몫", "판정", "까닭", "바퀴", "시간 s", "누수", "어긴 것", "안정성", "안정성 문제", "RSS 출처", "footprint 출처",
                         "정적 메모리", "판정 불가 칸"],
                        [[r["device_id"], r["class"], r["os_share"], r["verdict"], ",".join(r["reason"]), r["laps"], r["duration_s"], r["leak"],
                          ",".join(r["leak_fail"]), r["stability"], "; ".join(r["stability_fail"]), r["rss_source"], r.get("footprint_source", "none"),
                          r.get("static_memory", "-"),
                          "; ".join("%s %s %s" % (c["cell"], c["verdict"], c["reason"]) for c in r.get("cells_undecidable", []))]
                         for r in v["rows"]])
        for r in v["rows"]:
            if not r["checkpoints"]:
                continue
            md += ["", "## %s (%s) — 기준별" % (r["device_id"], r["class"]), ""]
            for k in ("L-1", "L-2", "L-3", "L-4", "L-5", "L-6"):
                c = r["criteria"].get(k, {})
                md.append("- %s: %s %s" % (k, c.get("status"), json.dumps({x: y for x, y in c.items() if x != "status"}, ensure_ascii=False)))
            md += ["", "검사점(바퀴 끝 월드맵):", ""]
            md += _md_table(["바퀴", "t_ms", "nodes", "objects", "resources", "orphans", "static MiB", "video MiB", "conns", "errors", "RSS MiB",
                             "footprint MiB"],
                            [[c["lap"], c["t_ms"], c["node_count"], c["object_count"], c["resource_count"], c["orphan_nodes"], c["static_mib"],
                              c["video_mib"], c["event_connections"], c["error_lines"], c["rss_mib"], c.get("footprint_mib")] for c in r["checkpoints"]])
    elif cmd == "pt06":
        md += ["# PT-06 CPU/GPU 사용량 프로파일(보고형)", ""]
        md += _md_table(["기기", "등급", "값", "까닭", "장면 수", "예산 넘음", "빠진 칸", "카드 다름(뺀 실행)"],
                        [[d["device_id"], d["class"], d["verdict"], ",".join(d["reason"]), d["scenes"], d["over"], "; ".join(d["gaps"][:12]),
                          d.get("card_mismatch_runs", 0)] for d in v["devices"]])
        md += ["", "칸 = 중앙값 / p95 / 최대", ""]
        md += _md_table(["기기", "장면", "카드", "측정", "품질", "배율", "실행"] + list(PT06_SCALAR) + list(PT06_OUTER) + ["예산 넘음"],
                        [[r["device_id"], r["bench"], CARD_LABEL.get(r.get("card") or "", "-"), r["measurement"], r["quality"], r["render_scale"], r["runs"]]
                         + [_fmt_cell(r["cells"][n]) for n in PT06_SCALAR + PT06_OUTER]
                         + [",".join(k for k, x in r["budget"].items() if x == "over")] for r in v["rows"]])
        md += ["", "스윕(여유 측정 frame_ms_p50 — 1.0 / 0.75 / 0.5, 감소율 %, 병목 · 카드 열림만 — D-134 · 품질 low만 — §2.4 ② · P7-J2):", ""]
        md += _md_table(["기기", "장면", "품질", "p50 1.0", "p50 0.75", "p50 0.5", "감소 0.75 %", "감소 0.5 %", "병목", "실행 수", "다른 품질(뺀 실행)"],
                        [[s["device_id"], s["bench"], s.get("quality", "-"), s["frame_ms_p50"]["1.0"], s["frame_ms_p50"]["0.75"], s["frame_ms_p50"]["0.5"],
                          s["reduction_pct"]["0.75"], s["reduction_pct"]["0.5"], s["bottleneck"], json.dumps(s["runs"]), s.get("other_quality_runs", 0)]
                         for s in v["sweeps"]])
    elif cmd == "pt02":
        md += ["# PT-02 스테이지 전환 — 허브 노드 수 판정(D-135 ④)", "",
               "- 기준 = 월드마다 허브 **두 번째 진입**(첫 hub_after_stage) node_count. 그 뒤 진입이 크면 NOT_MET · 작으면 통과 + decreased(값을 적음) · "
               "orphan_nodes = 0. 정확 기준 — 기기와 무관", ""]
        md += ["- **전체(게이트 값)**: %s · 자료 있는 등급 %s — 자료가 있는 행 가운데 가장 나쁜 값(NO_DATA 행 뺌)" % (
            v["overall"]["verdict"], ",".join(v["overall"]["devices"]) or "-"), ""]
        md += _md_table(["기기", "등급", "판정", "까닭", "표시", "월드", "늘어난 월드", "줄어든 월드", "패스"],
                        [[d["device_id"], d["class"], d["verdict"], ",".join(d["reason"]), ",".join(d["flags"]), d["worlds"], d["increased"],
                          d["decreased"], d["passes"]] for d in v["devices"]])
        for p in v["rows"]:
            md += ["", "## %s (%s) — %s · 줄 %d · 허브 재진입 %d · 끝까지 %s" % (p["device_id"], p["class"], p["verdict"], p["rows"], p["hub_visits"],
                                                                         "예" if p["complete"] else "아니오"), ""]
            md += _md_table(["월드", "첫 진입 nodes(참고)", "기준 nodes(스테이지)", "재진입 수", "최대", "최소", "늘어남(스테이지 nodes Δ)",
                             "줄어듦(스테이지 nodes Δ)", "orphan", "판정", "까닭 · 표시"],
                            [[w["world"], w["hub_first_nodes"], "%s (%s)" % (w["baseline_nodes"], w["baseline_stage"]), w["visits"], w["max_nodes"],
                              w["min_nodes"], "; ".join("%s %d %+d" % (x["stage"], x["nodes"], x["delta"]) for x in w["increased"]),
                              "; ".join("%s %d %+d" % (x["stage"], x["nodes"], x["delta"]) for x in w["decreased"]),
                              "; ".join("%s %s %d" % (o["kind"], o["stage"], o["orphans"]) for o in w["orphans"]), w["verdict"],
                              ",".join(w["reason"] + w["flags"])] for w in p["world_rows"]])
            for o in p["orphans_map"]:
                md.append("- 월드맵 줄 orphan: %s %d" % (o["kind"], o["orphans"]))
    md += budget_check_md(v.get("budget_check"))
    md += ["", "- %s" % v["note"]]
    with open(os.path.join(out_dir, cmd + ".md"), "w", encoding="utf-8") as f:
        f.write("\n".join(md) + "\n")


def result_lines(cmd, v):
    """표준 출력 줄 — 기기 행마다 한 줄, 기준 기기(low) 행이 마지막(§8 머리 표의 마지막 줄 꼴 + 뒤에 id=)"""
    out = []
    if cmd == "pt03":
        for d in v["devices"]:
            out.append("PT03_RESULT: %s device=%s scenes=%d over_design=%d id=%s" % (d["verdict"], d["class"], d["scenes"], d.get("over_design", 0),
                                                                                    d["device_id"]))
    elif cmd == "pt04":
        for d in v["devices"]:
            out.append("PT04_RESULT: %s device=%s scenes=%d reps=%s id=%s" % (d["verdict"], d["class"], d["scenes"], d["reps"], d["device_id"]))
    elif cmd == "pt05":
        for r in v["rows"]:
            out.append("PT05_RESULT: %s device=%s laps=%d leak=%s stability=%s id=%s" % (r["verdict"], r["class"], r["laps"], r["leak"],
                                                                                         r["stability"], r["device_id"]))
    elif cmd == "pt06":
        for d in v["devices"]:
            out.append("PT06_RESULT: %s device=%s scenes=%d over=%d id=%s" % (d["verdict"], d["class"], d["scenes"], d["over"], d["device_id"]))
    elif cmd == "pt02":
        for d in v["devices"]:
            out.append("PT02_RESULT: %s device=%s worlds=%d increased=%d decreased=%d id=%s" % (d["verdict"], d["class"], d["worlds"], d["increased"],
                                                                                                d["decreased"], d["device_id"]))
        # 게이트 값 줄 — 마지막 줄(device=low) 바로 앞(Queen 결정)
        ov = v["overall"]
        out.insert(max(len(out) - 1, 0), "PT02_OVERALL: %s devices=%s" % (ov["verdict"], ",".join(ov["devices"]) or "-"))
    return out


P7_COMMANDS = ("pt02", "pt03", "pt04", "pt05", "pt06")
USAGE = ("usage: judge_perf.py pt01 <result dirs/files…> [--out DIR] [--budgets FILE] [--budget-ms N] [--reps N]\n"
         "       judge_perf.py pt02|pt03|pt04|pt05|pt06 <result dirs/files…> [--out DIR] [--budgets FILE]")


P7_PATH_RE = re.compile(r"_P7")      # E 게이트(check_required_tests.py --evidence, P7-T C-T-3): pt0N.json은 경로에 _P7이 든 폴더 아래여야 찾는다


def default_out_p7(paths):
    """--out을 주지 않을 때: 첫 입력 폴더(파일이면 그 폴더)의 경로에 _P7이 있으면 그 폴더 — PERFORMANCE_PLAN §7.3 결과 이름
    <YYYY-MM-DD>_<device_id>_P7_<plan>_<commit7> 세션 폴더 그대로. 없으면 그 아래 judge_P7/(이름 규칙을 맞춤)"""
    first = os.path.abspath(paths[0])
    d = first if os.path.isdir(first) else os.path.dirname(first)
    return d if P7_PATH_RE.search(d.replace(os.sep, "/")) else os.path.join(d, "judge_P7")


def main_p7(cmd, args):
    out = None
    budgets_file = BUDGETS_FILE
    paths = []
    i = 0
    while i < len(args):
        if args[i] in ("--out", "--budgets"):
            if i + 1 >= len(args):
                print(USAGE, file=sys.stderr)
                return 2
            if args[i] == "--out":
                out = args[i + 1]
            else:
                budgets_file = args[i + 1]
            i += 2
        elif args[i].startswith("--"):
            print(USAGE, file=sys.stderr)
            return 2
        else:
            paths.append(args[i]); i += 1
    if not paths:
        print(USAGE, file=sys.stderr)
        return 2
    budgets = {}
    if cmd != "pt02":                                          # pt02는 예산을 읽지 않는다(시간 예산 = pt01)
        try:
            budgets = load_runtime_budgets(budgets_file)
        except ValueError as e:
            print("judge_perf: %s (%s)" % (e, os.path.basename(budgets_file)), file=sys.stderr)
            return 2
    runs = find_runs(paths)
    if cmd == "pt02":
        v = judge_pt02(runs)
    elif cmd == "pt03":
        v = judge_pt03(runs, budgets)
    elif cmd == "pt04":
        v = judge_pt04(runs)
    elif cmd == "pt05":
        v = judge_pt05(runs)
    else:
        v = judge_pt06(runs, budgets)
    v["inputs"] = len(paths)
    v["runs"] = len(runs)
    if cmd in ("pt03", "pt06"):                                # 확정 예산 대조(D-157) — 판정 · 종료 코드 밖
        table = load_budget_table(budgets_file)
        if cmd == "pt03":
            v["budget_check"] = make_budget_check(table, PT03_BUDGET_NAMES, pt03_budget_candidates(v))
        else:
            v["budget_check"] = make_budget_check(table, tuple(b for _m, _s, b in PT06_BUDGETS), pt06_budget_candidates(v))
    if not out:
        out = default_out_p7(paths)
    elif not P7_PATH_RE.search(os.path.abspath(out).replace(os.sep, "/")):
        print("judge_perf: warning: --out path has no _P7 — the E gate (check_required_tests.py --evidence) will not find %s.json there"
              % cmd, file=sys.stderr)
    write_p7(out, cmd, v)
    for line in budget_check_lines(v.get("budget_check")) + result_lines(cmd, v):
        print(line)
    return 0


def main(argv):
    if len(argv) >= 3 and argv[1] in P7_COMMANDS:
        return main_p7(argv[1], argv[2:])
    if len(argv) < 3 or argv[1] != "pt01":
        print(USAGE, file=sys.stderr)
        return 2
    args = argv[2:]
    out = None
    budgets_file = BUDGETS_FILE
    budget_override = None
    reps = CONTRACT_REPS
    paths = []
    i = 0
    while i < len(args):
        if args[i] == "--out":
            out = args[i + 1]; i += 2
        elif args[i] == "--budgets":
            budgets_file = args[i + 1]; i += 2
        elif args[i] == "--budget-ms":
            budget_override = float(args[i + 1]); i += 2
        elif args[i] == "--reps":
            reps = int(args[i + 1]); i += 2
        else:
            paths.append(args[i]); i += 1
    try:
        budgets = load_budgets(budgets_file)
    except ValueError as e:
        print("judge_perf: %s (%s)" % (e, os.path.basename(budgets_file)), file=sys.stderr)
        return 2
    if budget_override is not None:
        budgets["world_enter_ms"] = budget_override
    all_results = find_results(paths)
    kept, excluded = pt01_inputs(all_results)
    v = judge_pt01(kept, budgets["world_enter_ms"], reps, budgets, excluded)
    table = load_budget_table(budgets_file)                    # 확정 예산 대조(D-157) — 판정 · 종료 코드 밖
    if budget_override is not None and "world_enter_ms" in table:
        table["world_enter_ms"]["max"] = budget_override
    v["budget_check"] = make_budget_check(table, PT01_BUDGET_NAMES, pt01_budget_candidates(kept, all_results, budgets))
    if out:
        write(out, v)
    for line in budget_check_lines(v["budget_check"]):
        print(line)
    tb = v["transition_budgets"]
    print("TRANSITION_BUDGETS: %s rows=%d over=%d device=%s" % (tb["status"], len(tb["table"]), len(tb["over"]), v["device"]))
    print("PT01_RESULT: %s exact=%s budget=%s reps=%s device=%s transitions=%d" % (v["verdict"], v["exact"], v["budget"], v["reps"],
                                                                                  v["device"], v["transitions"]))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
