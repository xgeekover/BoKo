# Phase 7 메모 — P7-S 단계 0 (계약 고정: 측정 계획 넷 · 판정 스크립트 · 기준 기기 한 대 · LK-T11 · 세션 지시서 뼈대 · Core 판 규칙) (작업자 메모, 정본 아님)

> 지시: Queen → P7-S(2026-12-19). 읽은 것: `PHASE7_PLAN.md` 전부(특히 "단계 0 — 계약 목록" 1~10 · 부록 A Q-PB-1~11 · Q-PA7-1~8),
> `docs/_shared/BRIEF.md` D-124~D-128 · 7절(문서 규칙), `PHASE7_SURVEY_STRUCTURE.md` B.1~B.10 · C절, `PHASE7_SURVEY_TESTS.md` A~G, `PHASE6_NOTES_S.md`(형식) · `PHASE4_STEP2_BRIEF.md` 2 · 3절,
> 고친 정본의 해당 절, 관련 코드(`judge_perf.py` · `run_bench.ps1` · `bench_runner.gd` · `bench_boot.gd` · `bench_hub.gd` · `extract_planned_tests.py` · `test_ci_selftest.gd` · `budgets.json`을 읽는 시험들).
> 기준 커밋 `cac6442`(D-128). **단계 0만 하고 멈춘다** — 측정 장면 · 런처 · 판정 스크립트 · 게임 코드는 손대지 않았다.

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `cac6442`, 작업 트리 깨끗. 기준선 추출 `PLANNED_TESTS RESULT: PASS total=664 r4=pass` |
| A. 정본 계약 | 완료 | 2절 표 — PERFORMANCE_PLAN 0.5.7 → **0.6.0** · TEST_PLAN 0.7.28 → **0.7.29** · MODULE_SYSTEM 0.7.21 → **0.7.22** |
| B. 새 계획 ID LK-T11 + 자기 시험 합계 | 완료 | TEST_PLAN §3.9 · §3.0 합계 664 → **665** · `tests/unit/tools/test_ci_selftest.gd` 기대 `total=665`와 주석 — 같은 커밋(R4) |
| C. `tests/performance/budgets.json` | 완료 | 새 최상위 표 `runtime_budgets`(이름 · 칸만, 값 = 정본 그대로, 항목마다 `severity: warn`) |
| D. 세션 지시서 뼈대 | 완료 | `docs/release/perf/RD_SESSION_GUIDE.md` v0.1(`[P7-K]` 칸은 단계 1) |
| 검증 | 완료 | 6절 — 추출 `total=665 r4=pass` · R1 · R2 · GdUnit 4 suite 36 cases 실패 0 |

## 2. 정본 반영표 (계획 단계 0 계약 목록 ↔ 고친 곳)

| 목록 | 무엇 | 고친 곳(판) |
|---|---|---|
| 1 | 측정 계획 `smoke` · `p7` · `soak` · `compat`(장면 · 반복 · 품질 · 창 · 시간, sh · ps1 같은 이름) | PERFORMANCE_PLAN **0.6.0** 새 2.4절 표 · 2.3절 Windows 기다림 주기 20 → **10 s** · 10.1절 P7 행. 함께: 7.1절 **BENCH-02 실제 월드 허브**(가장 무거운 허브 — 옛 시험 허브는 A/B 기준만) · **BENCH-04 `menu` 정의** · **BENCH-06 대본 · 검사점** · 다시 그리기 계수기(`--redraw-counters`, 진단 전용) · 7.2절 칸 `redraw_counters` · `soak` · `model_recorded` |
| 2 | 결과 이름 · 자리 · 회수 | PERFORMANCE_PLAN 7.3절 새 두 행 — `<YYYY-MM-DD>_<device_id>_P7_<plan>_<commit7>` · 보관본 `docs/release/perf/data/<날짜>_<device_id>_P7/<결과 이름>/` · **측정 전용 가지** `perf/rd-low-<YYYYMMDD>-<n>`(D-128 — 결과 폴더 하나만 `docs/release/perf/incoming/<결과 이름>/`, 병합 안 함) · `session_notes.md`(측정값 아님). 지시서 8 · 9절 |
| 3 | 판정 스크립트 입출력 `judge_perf.py` pt03 · pt04 · pt05 · pt06 | PERFORMANCE_PLAN 8절 머리(명령 · 입력 · 출력 · 값 · 근거 경로 · 기준 기기 규칙 · 표) · 3.3절 코드 값(`REFERENCE_ONLY` = 판정 칸 "판정 불가(참고)") · PT-03 · PT-04 · PT-05 · PT-06 칸. OD-29 기본값 식(일반 `≥ 60 ∧ ≥ 48` · 저사양 `≥ 30 ∧ ≥ 24`) · 58.8 참고 열 |
| 4 | 기기 등급 기록 규칙 | PERFORMANCE_PLAN 4.1절 D-128 줄 · 등급 규칙(범위 밖 = 근사, 또는 사용자 합의 대체 환경) · 4.3절 개인 정보 규칙(컴퓨터 · 사용자 이름 안 적음, 모델명은 동의 때만, 측정자 = 역할). 지시서 3절. D-128: 일반 PC 행 · PERF-010 = **계획된 판정 불가**(이름 지정 승인), PLAT-007 = 근사 또는 판정 불가 — PERFORMANCE_PLAN 4.1 · 10.1 · 10.2절, TEST_PLAN §6.2 172 · TEST-027 · PLAT-007 · §6.3 · §6.4 |
| 5 | T-2 표식 | PERFORMANCE_PLAN 2.1절 T-2 · T-5 · T-8 · 2.2절 릴리스 빌드 행 — **초기 로딩 판정 = 벤치 빌드 `bench_boot`**, 릴리스 표식 미룸(Q-PB-6) |
| 6 | 예산 "P7부터 실패" | PERFORMANCE_PLAN 5.8절 "v0.6.0 — P7에서 실패로 올리는 범위"(기준 기기 값으로 확정한 예산만 · 확정은 단계 6 · M4 대조는 경고) + `budgets.json` `runtime_budgets` |
| 7 | 새 계획 ID LK-T11 | TEST_PLAN **0.7.29** §3.9 행 · §3.0 LK 10 → 11 · 합계 248 → **249** · 전체 664 → **665** · `--phase 7` 필수 = **664** · §3.16 API 표 · `test_ci_selftest.gd` 170 · 178줄(같은 커밋) |
| 8 | SCN-06 3회 꼴 | TEST_PLAN §6.2 171 행 — 같은 커밋 · 새 프로세스 3번 · 저장 루트 매번 새로 · 기록 `docs/release/perf/` · PT-05 = CI 밖(Q-PA7-2) |
| 9 | 세션 지시서 뼈대 | `docs/release/perf/RD_SESSION_GUIDE.md` **v0.1**(첫 문장 · 하지 말 일 10 · 준비 · 기기 기록 · `smoke` · `p7` · `soak` · 선택 `compat` · OS 배율 · 묶음 · 측정 전용 가지 push + 개인 정보 검사 · 두 회차 · Windows 함정 표) |
| 10 | Core 판 규칙 | MODULE_SYSTEM **0.7.22** 10.3절 "Phase 7" 1~5(단계 1 Core 고침 = main 병합 · 판 그대로 → 단계 3 뒤 `core-v0.3.3` 태그 한 번 · 태그 뒤 0.3.x PATCH 보고 · `minimum_core_version` 0.3.0 그대로 · OD-30 설정 키면 MINOR 따로) · 14.7 이력 |
| (지시 2) | E 게이트 최소판 · 창 BUG 태그 · REQ-TEST-026 계약 | TEST_PLAN §5.6(파일 · 필수 칸 존재만 — P7-T · `tests/ui/` BUG 태그 → R3 · R5를 `gdunit_wnd`에서 — P7-T) · §6.2 TEST-026 행(UX-A08 논리 화면 중복 제거 + 15해상도 · UX-A03 15해상도 + 전체 화면 두 크기 · IT-LO-06 · 08 화면 표까지 — P7-R, 축소 없음) |
| (지시 4) | 사본 없는 예산 | `budgets.json` `runtime_budgets.items` 13개 — §5.8: `module_discover_ms` 300 · `boot_to_menu_ms_warm` 5000 · `boot_to_menu_ms_cold` 10000 · `hitch_frame_ms` 100 · `hitch_count_outside_cover` 0 · `modal_open_first_frame_ms` 100 · `rss_design_cap_mib` 600 · `video_mem_mib` 256 / §1.3: `cpu_script_ms_p95` 8 · `vm_sim_ms_p95` 2.0 · `cpu_render_ms_p95` 12 · `gpu_render_ms_p95` 25 · `proc_cpu_pct_norm_median` 70 |

## 3. 확인한 사실

- **`budgets.json`을 읽는 코드**(grep `budgets.json` — `tools/` · `tests/` · `presentation/` · `core/`): `tools/performance/judge_perf.py`는 `transitions_ms` 세 키만 읽는다(`load_budgets` — 그 밖 키 무시). `tools/performance/p5_tables.py`는 그 함수를 쓴다. `presentation/procedural/*.gd` · `tools/development/asset_check.gd`는 주석으로만 가리킨다. `test_procedural_mesh_budgets.gd`는 `format` · `triangles` · `generators`. `test_asset_check.gd`는 `triangles`의 **모든 키**가 asset_check 분류에 대응해야 한다 — 그래서 새 칸을 `triangles`에 넣지 않고 새 최상위 표로 했다. 그 밖 절차 생성 시험(숲 · 공장 · 우주 · NPC 액세서리 · P6 꾸미기 · 보드 코인)은 `triangles` · `generators`만. → 새 최상위 표로는 깨지지 않는다(6.3절 실행으로도 확인).
- **추출기 안에 합계 자기 시험이 없다**(`tools/ci/extract_planned_tests.py` 전부 읽음 — 합계는 문서에서 읽어 대조만) → 고치지 않았다. 합계 줄은 `test_ci_selftest.gd` 한 곳.
- **Phase별 계획 ID 수**(추출 실측, v0.7.29): P1 118 · P2 9 · P3 301 · P4 217 · P5 9 · P6 9 · **P7 1(LK-T11)** · P8 1(SD-T24) = 665. 고치기 전 P7은 0이었다(`--phase 7` 필수 = 663 = P6과 같은 집합 — PHASE7_PLAN 머리 문장과 같다).
- **Windows 런처가 제조사 · 모델을 적는다**: `run_bench.ps1` `Get-DeviceInfo`(63~87줄) — `manufacturer = $cs.Manufacturer; model = $cs.Model`. 컴퓨터 · 사용자 이름은 적지 않는다(`note` 칸). "모델명은 동의 때만"(계약 목록 4)과 어긋나므로 P7-K가 기본 생략 + 동의 인수로 바꿔야 한다(7절).
- **네 월드 모두 바람방울 8개**(`modules/*/world.json` `hub.collectibles` 길이 8 × 4). 가장 무거운 허브 = **공장 `robo_factory`**(P6 M4 기록 `docs/release/perf/2026-12-18_M4-DEV_P6_polish.md` 165 · 166줄 — draw call 120 · 97 · 86 · 81 중 최대, 여유 틀 p50 3.45 ms). BENCH-02 정의에 이 근거를 적었다(1차 RD-LOW 값에서 바뀌면 바꿈).
- **벤치 저장 루트** = `user://bench/…`(`bench_boot.gd` 머리) — Windows에서는 `%APPDATA%\BoKo\bench\`(`project.godot` `custom_user_dir_name="BoKo"`). 지시서 1절 6번에 그 폴더를 건드리지 말라고 적었다.
- **`docs/`에는 `.gdignore`가 있다** → 측정 전용 가지의 `docs/release/perf/incoming/` 아래 CSV를 Godot가 번역 자원으로 가져오지 않는다(가지를 맥에서 열어도 안전).
- **줄 끝**: `.gitattributes` `* text=auto eol=lf` — Windows에서 CRLF로 쓴 결과 파일은 커밋 때 LF로 바뀐다 → Windows 쪽 SHA-256과 맥 checkout 해시가 다를 수 있다. 그래서 지시서는 세션이 해시 목록을 만들지 않고 맥에서 계산하게 했다(PERFORMANCE_PLAN 7.3절 회수 행에도 적음).
- **Core 태그 이름 꼴** = `core-v<판>`(`git tag` — `core-v0.3.0` · `core-v0.3.1` · `core-v0.3.2`). MODULE_SYSTEM 10.3절 Phase 6 1번은 "`v0.3.0` 태그"라고 적혀 있다(옛 줄 — 고치지 않음, Phase 7 줄은 `core-v0.3.3`).
- **`EventManager.connection_count()`**는 ARCHITECTURE 정본 선언에 있다(R1 API-USE 대조 대상 — LK-T11 행이 써도 됨).
- **PERFORMANCE_PLAN T-5 행**의 "v0.5: 아직 없다(첫 판정 PT-01 = P4)"는 옛 문구다 — 지우지 않고 v0.6.0 줄을 덧붙였다.

## 4. 계획 ID → 맡을 작업자

| ID | 파일 · 함수 | 작업자 | 한도 |
|---|---|---|---|
| LK-T11 | `tests/integration/scene/test_long_cycle_leaks.gd`(새) · `test_long_transition_cycles_return_to_baseline` | **P7-L**(단계 1) | 처음 `timeout: int = 600000`(추정 실행 ≤ 120 s) — 첫 실측 뒤 "실측 × 5"로 문서 · 인수를 같은 커밋에서 |

스텁은 만들지 않았다(지시). 그래서 `--phase 7`로 CI를 돌리면 P7-L 병합 전까지 CI R 게이트 R1이 LK-T11을 `missing_in_source`로 낸다 — 예상한 일(Q-S-3).

## 5. 내가 정한 것 · 계획과 다른 곳 (N-S)

| # | 무엇 | 까닭 |
|---|---|---|
| N-S-1 | `budgets.json` 새 표 이름 `runtime_budgets`, 항목 꼴 `{max, unit, severity, source}`, 표 머리 `device_class: low` · `quality: low` | 단계 6에서 항목마다 `fail`로 올릴 수 있게(5.8절 — "확정한 항목만") |
| N-S-2 | §1.3 CPU/GPU 예산 다섯도 넣었다(지시 예시는 §5.8만) | 같은 "사본 없는 예산"이고 pt06 경고 열이 읽어야 한다 — 단계 1 P7-L이 막히지 않게(Q-S-2) |
| N-S-3 | 판정 코드 값 = `MET` · `NOT_MET` · `UNDECIDABLE` · `NO_DATA` + `REFERENCE_ONLY`. 결과 없는 등급(`normal`) 행은 지우지 않고 `UNDECIDABLE` `no_reference_device` | 계약 "4값(달성 · 미달 · 판정 불가 · 참고)"과 정본 3.3절 4값(… · 미측정)을 둘 다 살림. pt01이 이미 `REFERENCE_ONLY` · `NO_DATA`를 쓴다(Q-S-1) |
| N-S-4 | pt05만 OS 몫 예외(M4 = macOS 몫 판정) | PERFORMANCE_PLAN PT-05 기기 행이 원래 "macOS 누수 판정 가능" |
| N-S-5 | pt06 전체 값 = `COMPLETE` · `INCOMPLETE` · `NO_DATA`(보고형) | REQ-PERF-017은 보고형(TEST_PLAN §6.4) — 달성 · 미달이 아니다 |
| N-S-6 | BENCH-06 바퀴 = 월드마다 **고정 스테이지 1개**, PT-02 "44스테이지 한 번씩" 메모리 패스는 soak 바퀴 밖(어디서 돌지는 P7-L) | 바퀴 끝 상태가 같아야 L-2 정확 판정이 선다(Q-S-6) |
| N-S-7 | LK-T11 = 출시 네 월드 × 8바퀴, 바퀴 = 월드맵 → 허브 → 첫 스테이지 → 허브 → 월드맵, 예열 2 · 기준 3번째, L-6도 **정확** | 계약 목록 7 "정확". headless라 렌더 · 드라이버 몫 없음. 흔들리면 P7-L이 실측으로 보고(Q-S-10) |
| N-S-8 | 다시 그리기 계수기는 인수 `--redraw-counters`를 줄 때만, 그 실행은 진단 전용 | 계수 자체가 틀 시간을 늘린다 — 판정 실행과 섞지 않는다 |
| N-S-9 | 측정 전용 가지 = **결과 폴더 하나에 가지 하나**, 자리 `docs/release/perf/incoming/<결과 이름>/`, zip이 아니라 **풀린 폴더**를 올림 | "결과 폴더 하나만"을 가지마다 검사하기 쉽고, 개인 정보 검사(`Select-String`)는 텍스트 파일에만 된다(Q-S-4) |
| N-S-10 | 기기가 RD-LOW 범위 밖이면 `class: approx`(근사), 사용자가 "합의한 대체 환경"으로 이름 지정 승인하면 `low` | PRD Q-01 · REQ-TEST-027 "합의한 대체 환경" 문구 그대로(Q-S-5) |
| N-S-11 | `p7`에 BENCH-09 A/B(PT-AB 재판정) · `medium` 여유 3 · 최소 창 1280×720 3을 넣었다(반복 수 · 시간은 모두 추정) | 조사 PB B.10 "같은 꾸러미로 할 수 있는 것"(PT-AB · 품질 프리셋 자료) — 맥 리허설로 고친다 |
| N-S-12 | `compat` = 호환 경로와 기본 경로를 번갈아(BENCH-08 온 1 + BENCH-01 · 02 실사용 3씩) | "짧은 한 바퀴" + 두 경로 비교가 OD-30 판단 자료가 되게 |

## 6. 실제로 돌린 명령과 결과

### 6.1 계획 ID 추출

| 명령 | 결과 |
|---|---|
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out <스크래치>/planned0.json`(고치기 전) | `R4 TP declared=248 extracted=248 ok` · `R4 ALL declared=664 extracted=664 ok` · `PLANNED_TESTS RESULT: PASS total=664 r4=pass` |
| 같은 명령(고친 뒤 — 커밋 직전 다시) | `R4 CE declared=241 extracted=241 ok` · `R4 MS declared=164 extracted=164 ok` · `R4 UX declared=11 extracted=11 ok` · `R4 TP declared=249 extracted=249 ok` · `R4 ALL declared=665 extracted=665 ok` · **`PLANNED_TESTS RESULT: PASS total=665 r4=pass`** · 종료 0. LK-T11 = phase 7 · headless · 이름 `test_long_transition_cycles_return_to_baseline` |

### 6.2 문서 검사

| 명령 | 결과 |
|---|---|
| `python3 docs/_shared/review/r1/run_all.py > log; echo $?` (이 메모를 쓰기 전) | 종료 1 — 유일한 지적 = REF-PATH(이 메모 파일이 아직 없음 — 여섯 곳). 그 밖 0 |
| 같은 명령(이 메모를 쓴 뒤 — 문서 모두 고친 상태) | 종료 0 · `checks=192 passed=192 findings=0 (CRITICAL 0 / MAJOR 0 / MINOR 0) known-excluded=1` · **`R1 ALL PASS`** |
| `python3 docs/_shared/review/r2/run_all.py > log; echo $?` → `git checkout docs/_shared/review/r2/out/` | 종료 0 · `Must REQ 457개` · `owner-exact 456` · `nowhere 0`(other-doc-only 1 = REQ-PROC-005 — 전과 같음) · `text_length 검사 58개 · 위반 0개`. 출력 폴더 두 파일은 되돌림 |

### 6.3 시험 (headless GdUnit — 격리 HOME `build/scratch/S/home`)

| 명령 | 결과 |
|---|---|
| `tools/ci/to 900 tools/ci/g --headless --path . --import` | `import_exit=0` |
| `tools/ci/run_tests.sh --report-dir res://build/scratch/S/gd_quick --timeout 900 --add` `test_ci_selftest.gd` · `test_judge_perf.gd` · `test_procedural_mesh_budgets.gd` · `test_asset_check.gd` | 종료 0 · `Overall Summary: 36 test cases · 0 errors · 0 failures · 0 flaky · 0 skipped · 0 orphans` — `test_planned_test_names_are_the_first_backtick_pair` PASSED(기대 `total=665`) · `test_budgets_come_from_budgets_json` PASSED · `test_procedural_mesh_triangle_budgets` PASSED · `test_mesh_budgets_match_perf_budgets_json` PASSED |
| `python3 -I tools/performance/judge_perf.py pt01 docs/release/perf/data/2026-12-08_M4-DEV_P4_w1_transitions --out <스크래치>` | 종료 0(사용법 오류 2 아님 — 새 표가 있는 `budgets.json`을 읽음). 이 보관본은 줄인 자료라 `PT01_RESULT: NO_DATA` — 판정 확인이 아니라 읽기 확인만 |

### 6.4 돌리지 않은 것

- 전체 CI(`run_ci.sh`) · 창 모드 시험 · 측정 — 이 단계 범위 밖(문서 · 합계 · 예산 사본만 바꿈). 창 모드 · Docker · 네트워크 내려받기는 쓰지 않았다.
- `run_bench.ps1` · `run_matrix.sh` 새 계획 · `judge_perf.py` pt03~pt06 · BENCH-04 · 06 장면 — 단계 1(P7-K · P7-L) 몫이라 만들지도 돌리지도 않았다.

## 7. 변경 요청 (내 소유가 아닌 곳)

| 받는 이 | 요청 |
|---|---|
| P7-K | ① `run_bench.ps1` `Get-DeviceInfo`: 제조사 · 모델 기본 생략 + 동의 인수(이름 P7-K), `model_recorded` 칸 ② MC 주기 10 s ③ `-Plan smoke\|p7\|soak\|compat` · `run_matrix.sh --plan` 같은 이름(PERFORMANCE_PLAN 2.4절 표) ④ 결과 폴더 · zip 이름 `<YYYY-MM-DD>_<device_id>_P7_<plan>_<commit7>` ⑤ 끝 요약 줄 `RD_RESULT` ⑥ `bench_menu.tscn`(BENCH-04) · BENCH-02 실제 허브(`robo_factory`) · `--redraw-counters` ⑦ 지시서 `[P7-K]` 칸 채우기 · RS-1~3 ⑧ `WINDOWS_BENCH_HOWTO.md`를 "사람이 직접 할 때 · USB 회수" 판으로 두고 지시서를 가리키기 |
| P7-L | `bench_soak.tscn`(BENCH-06 대본 · 검사점 · `soak_checkpoints.jsonl`) · `judge_perf.py` pt03~pt06(PERFORMANCE_PLAN 8절 머리 표 그대로 — 칸 이름을 바꾸면 그 표도) · LK-T11 · PT-02 44스테이지 패스 자리 · SCN-06 3회 스크립트 |
| P7-T | `check_required_tests.py --evidence` 최소판 · `tests/ui/` BUG 태그 → `gdunit_wnd`(TEST_PLAN §5.6) — 표식 줄 이름이 정해지면 §5.6에 옮겨 적기 |
| P7-R | REQ-TEST-026 계약(TEST_PLAN §6.2 TEST-026 행) — 중복으로 뺀 해상도와 대표 해상도를 결과 줄에 |
| P7-O3 | MODULE_SYSTEM 2.1절 BUG-0088 몫은 손대지 않았다(내 소유는 10.3절 · 머리 · 이력뿐) |

## 8. Queen 결정 요청

| # | 무엇 | 제안 |
|---|---|---|
| Q-S-1 | 판정 코드 값 대응(N-S-3): `REFERENCE_ONLY`는 넷째 값이 아니라 보고서 판정 칸에서 "판정 불가(기준 기기 아님 — 값 참고)" | 그대로 |
| Q-S-2 | §1.3 CPU/GPU 예산 다섯을 `budgets.json`에 넣은 것(N-S-2) | 그대로(값은 정본 사본, 경고) |
| Q-S-3 | `--phase 7` CI 시기 — LK-T11이 P7-L 병합 전까지 `missing_in_source` | 단계 1 동안 병합 검사 CI는 `--phase 6`, P7-L 병합 뒤부터 `--phase 7`(P6-S 선례 — 그때는 `--phase 5`) |
| Q-S-4 | 측정 전용 가지 단위(N-S-9) — 결과 폴더 하나 = 가지 하나 vs 세션 하나 = 가지 하나 | 결과 폴더 하나 = 가지 하나(검사 · 검토 단위가 같다) |
| Q-S-5 | 기기가 RD-LOW 범위 밖일 때(N-S-10) | 1차 `smoke` 뒤 `device.json`이 오면 Queen이 사용자에게 한 번 묻는다("이 PC를 합의한 대체 환경으로 쓸까요") — 답 전에는 근사 |
| Q-S-6 | PT-02 44스테이지 메모리 패스 자리(N-S-6) | M4(P7-M)에서만, RD-LOW는 `p7` BENCH-05 네 월드 런(큰 · 작은 보드 행)으로 — P7-L이 확정해 PT-02 칸에 적기 |
| Q-S-7 | REQ-PROC-172 일반 PC 행 · REQ-PERF-010 이름 지정 승인 시기 | 게이트 보고(단계 7) "미해결 게이트"에 행 이름으로 올려 함께 받기 — 미리 받지 않는다 |
| Q-S-8 | `PHASE7_PLAN.md` 단계 0 목록 2의 회수 문구("맥 `build/perf/incoming/`")와 머리 문장 "`--phase 7` 필수 = 663" — Queen 파일 | D-128(가지 push) · 664로 Queen이 고친다. 정본(PERFORMANCE_PLAN 7.3절 · TEST_PLAN §3.0)은 이미 새 값 |
| Q-S-9 | `WINDOWS_BENCH_HOWTO.md`와 지시서의 관계 | HOWTO는 지우지 않고 "사람이 직접 할 때 · USB 회수"로 남김(P7-K) |
| Q-S-10 | LK-T11 L-6 정확(N-S-7) | 정확으로 시작, headless에서 흔들리면 P7-L이 실측 근거와 함께 보고 → 그때 PT-05와 같은 ≤ 2를 Queen이 결정 |
| Q-S-11 | BENCH-02 허브 = `robo_factory`(M4 근거) | 그대로, 1차 RD-LOW 값에서 다른 허브가 더 무거우면 바꿈 |
| Q-S-12 | MODULE_SYSTEM 10.3절 Phase 6 1번의 "`v0.3.0` 태그"(실제 꼴 `core-v0.3.0`) | 다음 MODULE_SYSTEM 판 올림 때 고침(이번에는 Phase 7 줄만 — 소유 범위) |
