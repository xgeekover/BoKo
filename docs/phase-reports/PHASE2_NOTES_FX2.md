# Phase 2 수정 라운드 메모 — FX2-2 성능 도구·측정 정직성·테스트 공백 (작업자 메모, 정본 아님)

> 지시: `PHASE2_FIX_ROUND_BRIEF.md`(§1 E-6·E-7, §2 FX2-2 소유) + `PHASE1_WAVE1_BRIEF.md` §2~§5 + `PHASE1_FIX_ROUND_BRIEF.md` §1.
> 입력: `review/P2_REVIEW_B.md` B-01~B-10, `PHASE2_NOTES_D.md` N-D13. 정본(PERFORMANCE_PLAN·TEST_PLAN·ARCHITECTURE·ADR)은 고치지 않았다 —
> 바꿀 문장은 아래 "정본 변경 요청". 측정 보고서 `docs/release/perf/P2_M4_2026-11-30.md`는 고치지 않는다(지시 §2 — 다시 측정 때 새 보고서).
> 형식: `N-FX2-xx` = 정본과 다름 / 보충 — "정본 §… — 무엇 — 이유 — 제안".

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree가 이미 `3c7f7fe`(수정 라운드 지시 커밋). 기준선 `tools/ci/run_ci.sh` = `CI_VERDICT RESULT: PASS failed_checks=0`(run `20261204T212422Z-3c7f7fe-0ubj`) |
| 1. 지적별 수정(실패 먼저) | 진행 중 | |
| 2. 끝 조건 | — | |

## 소유 해석

- 지시 §2 FX2-2 소유 칸 "`tests/performance/**`(런처·벤치 실행기·`budgets.json` 제외 — 값은 FX2-1이 안 건드림)": 같은 지시가 B-08(실행기가 기록)·
  B-10·E-7·N-D13(런처)을 FX2-2에 맡기고 FX2-1 소유에는 `tests/performance`가 없으므로 **런처·벤치 실행기는 FX2-2가 고치고 `budgets.json`
  (값)만 건드리지 않는다**로 읽었다.

## 지적별 표

| 지적 | 회귀 테스트 파일:함수 | 고치기 전 실패 출력 | 고친 뒤 | 고친 파일 |
|---|---|---|---|---|
| B-03 | `tests/unit/tools/test_summarize_bench.gd:test_cpu_percent_is_normalized_by_the_measured_device_threads`(Windows 세션 모양 — `<stamp>/<run_id>`, `device.threads = 4`, `cpu.csv` 280 %, 조건 키 `cpu_load_pct_10s_before`) | `ValueError: min() iterable argument is empty`(tables.md 미완성) + 이미 쓴 summary.json `"proc_cpu_pct_norm_med": 28.0`(÷ 요약하는 Mac 10코어) | `norm = 70.0`(÷ 측정 기기 4), MC-2 = `cpu_load_pct_10s_before 8.0 ok`, 표 머리 "norm ÷ 측정 기기 논리 코어 4", 코어 수가 어디에도 없으면 norm `null` + "코어 수 기록 없음" | `tools/development/summarize_bench.py`(`CORES = os.cpu_count()` 삭제 → `cores_of`(결과 `device.threads` → 세션 `device.json`), `mc2_of`(mac·Linux `load_avg_1m_before` ≤ 1.0 / Windows `cpu_load_pct_10s_before` ≤ 15), 빈 목록 `min()` 없앰, `stderr.log`도 ERROR 셈, `utf-8-sig`(PowerShell BOM)) |
| B-01 | 같은 파일 `test_spread_and_repetitions_are_checked_for_every_config`(실사용 n 3 · 여유 n 2 = 검토 보관본 값 fps 328.2/390.5 · rss 214.5/155.6 · n 1) + 대조군(5·3, 편차 안) | `Invalid access to property or key 'n_contract'`(점검 없음 — 옛 표는 실사용 표의 fps만 보고 "편차 초과 … 없음") | 모든 설정(여유 포함) fps·RSS 편차 → 여유 설정 `spread_over = [fps_avg, rss_peak_mib]`, 반복 계약(실사용 5 · 여유 3 · 스윕 3 · 냉/온 5) 미달 3개, n 1 = "편차 판단 불가", 대조군 "편차 초과: 없음(… 판단한 설정 2개 전부, 여유 측정 포함)"·"반복 수 미달: 없음". 표마다 "점검" 열, 여유 표에 RSS 열, 끝에 "측정 품질 점검(자동)" 절 | 같은 도구(`CONTRACT_REPS`·`SPREAD_LIMITS`·`check_config`·`make_checks`·`tables` 점검 절) |
| B-02 | 같은 파일 `test_gpu_util_that_is_zero_or_unconditioned_is_unmeasured`(29표본 중 28개 0 · 시스템 전체 값 + MC-2 실패 · 0 하나 섞인 정상) | `Invalid access to property or key 'checks'`(옛 도구는 0을 값으로 평균 — 무효 판단 없음) | 0이 25 % 넘거나 3번 넘게 연속 = "미측정(샘플러 0 …)", 시스템 전체(scope system) 값은 MC-1·MC-2 통과 실행만, 설정 안 하나라도 무효면 그 설정 "미측정(무효 k/n …)", 세션 `checks.gpu_util.verdict` = 측정/일부 측정/**미측정** | 같은 도구(`gpu_util_of`, 문턱 `GPU_ZERO_SHARE_MAX`·`GPU_ZERO_RUN_MAX` — N-FX2-01) |

## 정본과 다르게 한 곳 · 보충

## 정본 변경 요청 (문서 · 절 · 전 → 후)

## Queen 결정 요청

## 실행 기록
