# Phase 5 단계 4 작업자 브리프 — P5-M 조립·시연·측정 (Queen, 2026-12-12)

> PLAN 작업 분해 "4 P5-M" 행 + 단계 6 남은 몫(타임아웃 = 실측 × 5). 단계 4는 Core PATCH 0.2.1·0.2.2 때문에 단계 5·6 뒤로 밀렸다(D-101·D-105) — **측정 대상 = Core 0.2.2 main(`core-v0.2.2`)**.
> 공통 규칙·보고 형식 = `PHASE4_STEP2_BRIEF.md` §2·§3(메모 `docs/phase-reports/PHASE5_NOTES_M.md` · 커밋 신원 xgeekover noreply · 끝 줄 `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>` · 개인 경로 0).
> 결정 = `docs/_shared/BRIEF.md` D-093~D-105. 측정 정본 = `docs/quality/PERFORMANCE_PLAN.md`(§3 MC-1~MC-8 · §7.1 BENCH · §8 PT-01·PT-04 · §10.1 P5 행). 이 브리프와 PLAN이 어긋나면 이 브리프가 이긴다.

## 0. 이번 단계의 조건 (P4 측정이 "판정 불가 — 참고"로 끝난 까닭을 되풀이하지 않는다)

- **혼자 돈다**: 이 단계 동안 같은 기계에서 다른 작업자·CI가 Godot을 돌리지 않는다(Queen 보장). 그래도 벤치는 **런처**(`tests/performance/launcher/run_bench.sh`·`run_matrix.sh`)로만 돌려 MC-1·MC-2를 실행마다 기록한다 — 직접 실행해 조건을 건너뛰지 않는다. 런처가 SKIPPED를 내면 기다렸다 다시(PLAN §3.1), 끝까지 안 되면 그 사실을 적고 멈춰 Queen에게.
- **깨끗한 빌드(MC-6)**: 벤치 빌드는 **커밋된 깨끗한 트리**에서만 만든다(`build_info.json` `git_dirty: false`). 벤치 장면·런처를 고쳤으면 먼저 커밋하고 빌드한다. 측정 표마다 빌드 커밋을 적는다.
- **창이 필요한 측정**: 화면이 풀려 있어야 한다(`ioreg -n Root -d1 | grep CGSSessionScreenIsLocked` — 줄이 없거나 No면 풀림). 잠겨 있으면 풀릴 때까지 기다리는 작은 루프(10분 상한마다 Queen에게 한 줄)로 — 잠긴 채 잰 값을 쓰지 않는다. `caffeinate -dimsu`로 감싼다.
- **기준 기기 아님**: 이 Mac(M4-DEV, `ref_dev`) 값은 "실측 M4, 기준 기기 아님 — 참고"(PLAN §10.2). 판정 칸은 판정 불가로 두고 예산 대조는 경고로. RD-LOW(Windows) 측정은 사람 몫 — zip(4번)으로 넘긴다.
- **Core 동결**: `core/ presentation/ localization/ assets/ addons/ project.godot` · `modules/**`를 고치지 않는다. 측정에 Core 계측이 꼭 필요하면 **멈추고 Queen에게**(Core PATCH는 Queen 결정).

## 1. 할 일

1. **BENCH-05 네 월드 + 리허설 견본(PT-01·PT-02 일부)**: 지금 `bench_transition`은 W1 축약(P4-I2). PLAN §8 PT-01 절차대로 월드마다(W1~W4 + `sky_garden`) ① 세션 첫 진입 ② 퍼즐에서 돌아온 재진입 ③ 다른 월드에서 넘어온 진입(교차 — P4에서 못 잰 것) × 5회(실행마다 새 프로세스) · 진입 전후 `static_mem_mib`·`rss_mib`·`resource_count` · 이전 월드 전용 경로 `has_cached`(정확 기준 = 전부 false) · Core 범위 재로드 0. 스테이지 = 월드마다 가장 큰 보드 1 + 가장 작은 1(PT-02). 기준 해답 실행은 실제 표현과 함께. 창(1920×1080, 실사용 low) 5회 + headless 5회. 판정 `judge_perf.py pt01`(REFERENCE_ONLY). 런처에 새 계획 `--plan p5`(sh·ps1·cmd 같은 논리)를 더한다. `sky_garden`을 벤치 빌드에 넣는 방법(리허설 복사본 · 견본 루트)은 네가 정하고 메모에 — 실제 4월드 결과와 한 표에 섞지 말고 줄을 나눈다.
2. **`module_discover_ms`(PLAN §10.1 P5 행 — 예산 ≤ 300 ms, 4개 월드)**: **제품은 BokoLog `module.discover_ms`를 아직 내지 않는다**(Queen 조사 — `ModuleService.discover_all`은 "modules discovered" info 줄만, 시간 없음 · MODULE_SYSTEM 11.1절 측정 지점은 계획뿐). Core를 고치지 않고 벤치 쪽에서 잰다: 제품 조립과 같은 출처·검증기·옵션으로 만든 **새 `ModuleService`의 `discover_all()` 한 번**을 벤치 장면에서 시간 재기(릴리스 벤치 빌드 · 첫 실행 = 냉 · 반복 = 각 새 프로세스 5회) + 부팅 전체 `boot_ms` 4모듈 vs 5모듈(`sky_garden` 더함) 비교("리허설 모듈 추가 전후 부팅 시간"). 제품 조립을 그대로 따라 할 수 없으면(비공개 조립 등) 멈추고 Queen에게 — 대신 "제품에 계측 한 줄"은 Phase 6 Core 후보로 메모에 제안만.
3. **BENCH-03 월드맵(PT-04 · SC-MAP)**: 섬 8개(실제 4 + 견본 4 — PLAN §7.1 행) 자리 자동 배치 · 썸네일 모두 로드 · 쪽 넘김(Compact 4개/쪽 — 0.2.0 월드맵) 창 모드 3회. 견본 4를 어디서 오는지(시험 견본 루트) 메모에.
4. **Windows 벤치 zip(MC-6 · P4 CR-I2-5)**: 커밋된 깨끗한 트리에서 `tools/development/build_windows_bench.sh --step all` → zip(커밋 안 함 — `build/`) · 크기·SHA-256을 메모와 `docs/release/perf/WINDOWS_BENCH_HOWTO.md`에 · HOWTO에 `-Plan p5` 한 줄 · "PowerShell이 없는 Mac — 첫 Windows 실행이 첫 시험"을 그대로 밝힌다.
5. **안개 셰이더 첫 컴파일 끊김(D-098 — P5-P N-P06)**: 안개를 켠 스테이지(W3) 첫 진입 전환 중 최대 프레임 · 100 ms 넘는 프레임(덮개 밖)을 1번 BENCH-05 결과에서 따로 뽑아 표로.
6. **시연 그림(창)**: 세 월드 첫 진입(허브) · 허브 변화(`hidden_when` — 월드 완료 전·후) · W4 엔딩(컷신 → 끝 화면 → 월드맵) · 4섬 월드맵. 대리 점검 대본(`run_p4_flow.sh --plan all_worlds` 창 실행 — 그림 저장)을 써도 된다. 저장 = `build/evidence/P5/demo/`(git 무시) · 메모에 파일 이름 목록과 "직접 열어 봄" 한 줄씩(빈 그림·잘림 확인).
7. **C6·W1·PR 시간 실측 → 타임아웃 개정(단계 6 남은 몫)**: 위 측정이 **끝난 뒤**(벤치와 겹치지 않게) `caffeinate -dimsu tools/ci/run_ci.sh --phase 5 --windowed --rehearsal`를 **2번**(깨끗한 트리) — Queen의 단계 6 main 실행 `20261212T091933Z-d20efe9-533u`(C6 1,943 s · PR 1,971 s · W1 580 s · W2 160 s — 재부팅 직후 조용한 기계)과 합쳐 3표본. 지금 한도 = `tools/ci/ci_pipeline.py` `TIMEOUTS`(C6 5000 · PR 6000 · W1 2900 · W2 1500) — PR 안에 C6가 한 번 더 들므로 PR 한도 ≥ 안쪽 한도 합을 지킨다. C6·W1·리허설(PR) 단계 초를 표로 → 한도 = 3표본 최대 × 5(PLAN §위험 "CI 시간" · P4 규칙)를 `tools/ci/ci_pipeline.py` `TIMEOUTS`와 TEST_PLAN의 해당 줄에 반영. 지금 한도보다 줄이는 쪽이면 근거 한 줄.
8. **측정 기록 문서**: `docs/release/perf/2026-12-12_M4-DEV_P5_worlds.md`(`MEASUREMENT_FORM.md` 꼴 — 조건 · 빌드 · 명령 · 원자료 경로 · 표 · 위반 숨기지 않기) + 원자료 축약 JSON `docs/release/perf/data/2026-12-12_M4-DEV_P5_worlds/`(프레임 원자료는 `build/`). PERFORMANCE_PLAN 본문 숫자는 고치지 않는다 — 정본에 넣을 값은 메모 "정본 요청"으로(Queen이 반영).

## 2. 소유 (이 단계 동안 — 혼자지만 경계는 지킨다)

- `tests/performance/**` · `tools/performance/**` · `tools/development/{build_windows_bench.sh,summarize_bench.py}` · `tools/ci/ci_pipeline.py`(**`TIMEOUTS` 줄과 그 주석만**) · `docs/quality/TEST_PLAN.md`(**한도 줄만**) · `docs/release/perf/**` · `docs/phase-reports/PHASE5_NOTES_M.md`
- 시험 견본이 더 필요하면 `tests/fixtures/modules/perf_*`(새 디렉터리)만. 다른 시험·대본(`tools/development/auto_playcheck/**`)은 **실행만**(고칠 것이 생기면 메모 요청으로).
- 금지: Core 경계 · `modules/**` · `tools/ci/check_core_untouched.*` · BRIEF · PLAN · MODULE_SYSTEM · PERFORMANCE_PLAN 본문.

## 3. 끝 조건 · 보고

- 1~8 각각 "끝 / 못 함(까닭)". 측정마다 MC-1·MC-2 결과(실행 몇 번 중 몇 번 맞음) · 빌드 커밋 · dirty 여부.
- 커밋한 것의 끝 CI(7번의 두 번째 실행이 그것이면 된다): 시험 실패 0 · R3·W2 말고 실패 없음(W2 = 기준 그림 후보 — Queen 결정 몫, 결과 줄만 적는다).
- 최종 응답 40줄 이하: 표(항목 · 결과 · 근거 파일) + 예산을 넘은 것 + Queen 결정 요청. 개인 경로 없이.
