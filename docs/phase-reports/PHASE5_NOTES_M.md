# Phase 5 단계 4 — P5-M 조립·시연·측정 메모 (작업자 메모, 정본 아님)

- 작업자: P5-M · 기준 커밋 main `b5ffee6`(태그 `core-v0.2.2` = `d20efe9` 위 문서 커밋) · 브랜치 = 이 worktree 가지(병합·push 안 함 — Queen).
- 지시문: `PHASE5_STEP4_BRIEF.md`(할 일 1~8 · 소유 · 끝 조건) · 공통 규칙 `PHASE4_STEP2_BRIEF.md` §2·§3 · PERFORMANCE_PLAN §3 · §5.8 · §7.1 · §8 PT-01·PT-02·PT-04 · §10.1 P5 행 ·
  `docs/release/perf/2026-12-08_M4-DEV_P4_w1_transitions.md` · `MEASUREMENT_FORM.md` · `WINDOWS_BENCH_HOWTO.md` · `PHASE4_NOTES_I2.md` §5 · BRIEF D-098 · D-101 · D-105 · MODULE_SYSTEM §11.1.
- 계획 ID 없음. 소유 = `tests/performance/**` · `tools/performance/**` · `tools/development/{build_windows_bench.sh,summarize_bench.py}` · `tools/ci/ci_pipeline.py`(TIMEOUTS 줄·주석만) ·
  `docs/quality/TEST_PLAN.md`(한도 줄만) · `docs/release/perf/**` · 이 메모. Core 경계 · `modules/**` · 남의 시험(`test_bench_launcher.gd` · `test_summarize_bench.gd` · `test_judge_perf.gd`)은 고치지 않았다.
- 기계: Apple M4(10 스레드, 16 GiB) · macOS 27.2 · 화면 2560×1440 · Godot 4.7.2.stable.official.ed1daf0bf · 격리 HOME `build/scratch/m/home`.

## 1. 진행 표

| # | 브리프 할 일 | 상태 | 근거 |
|---|---|---|---|
| 0 | 시작 확인 · 읽기 · `pre_import_check` · `--import` | 끝 | §4 |
| 1 | BENCH-05 네 월드 + 리허설 견본(PT-01 · PT-02 일부) · `--plan p5`(sh · ps1 · cmd) | 코드 끝 · 측정 대기 | §2 · §3 |
| 2 | `module_discover_ms`(벤치 쪽 — 제품 조립 새 ModuleService) · boot_ms 4 vs 5 | 코드 끝 · 측정 대기 | §2 |
| 3 | BENCH-03 월드맵(섬 8개) × 3 | 코드 끝 · 측정 대기 | §2 |
| 4 | Windows 벤치 zip(깨끗한 커밋) · HOWTO | 대기 | |
| 5 | 안개 셰이더 첫 컴파일 끊김 표(D-098) | 대기(1의 자료에서) | |
| 6 | 시연 그림(창) | 대기 | |
| 7 | CI 2회 → 시간 한도 고침 | 대기 | |
| 8 | 측정 기록 문서 + 줄인 원자료 | 대기 | |

## 2. 만든 것 (할 일 1·2·3 — 코드)

- **`tests/performance/bench/bench_p5.gd`**(공용 도우미 — 정적 함수만): 모듈 묶음 → 루트(`real` = `res://modules` · `rehearsal` = + `res://tests/performance/fixtures/rehearsal` ·
  `map` = + `res://tests/performance/fixtures/map_samples`), 파일만 읽는 모듈 목록(지도 순서), 벤치 저장(`seed_save` — 제품 FileSaveStorage로 "끝낸 월드" 저장),
  PT-02 큰·작은 보드 고르기(칸 수 → 엔티티 수 → 앞 순서), 지도 순서 다음 월드.
- **`bench_worlds.gd/.tscn`**(BENCH-05 `--world=<id> [--modules=…]`): 한 프로세스 = 대상 월드 k 한 바퀴. ① k 첫 진입(world_enter_ms first) → ② 가장 큰 보드
  (stage_enter_ms first) → 기준 해답 3배속 → 보상 → ③ 허브로(stage_exit_ms return) → ④ 가장 작은 보드(entry hub) → 기준 해답 → (같은 미션 다음이 있으면) ⑤ T10
  next_stage(entry next) → ⑥ 허브로(return) → ⑦ 월드맵(map_enter_ms — 예산 없음) → ⑧ 지도 순서 다음 월드로 교차 진입(world_enter_ms cross, prev_world k —
  k 허브에서 잰 k 월드 범위 경로가 도착 뒤 모두 `has_cached` 거짓) → (k = sky_garden이면) ⑨ 월드맵 → sky_garden으로 다시 교차 → 실행기 측정 창(마지막 허브 체류).
  월드 k의 cross 값은 지도 순서 **앞** 월드 실행에서 나온다(W1 ← W4, W2 ← W1 …). 기록 칸은 P4 bench_transition 그대로 + `prev_world` · `stage_cells` · `pick`
  (big · small · next) · `fog` · `shader_cache_files_at_start`.
- **`bench_boot.gd/.tscn`**(BENCH-08 `[--modules=real|rehearsal]`): ① `discover_cold` = 프로세스에서 맨 처음, **`CompositionRoot.build(cfg)` 그대로**(제품 조립 —
  ResModuleSource 루트마다 · ModuleValidator(자산 키 표 · Core 카탈로그 색인 · 스크립트 규칙 · 탐침) · 옵션(디버그 빌드 여부 · 거르기) · 보고서 싱크)로 만든 새
  ModuleService에 App.boot와 같은 순서로 `load_core_catalogs()` 뒤 `discover_all()` 한 번만 잰다 → 잠금 풀기 · Translation 빼기 · dispose ② 셸 부팅 boot_ms
  (bench_worlds와 같은 "끝낸" 저장 — 메인 메뉴 입력 가능까지) ③ `discover_warm` = 같은 조립으로 한 번 더(참고) ④ `engine_ms_at_menu`. **제품 조립을 그대로 따랐다 —
  Core 변경 없음, Queen 결정 요청 없음.**
- **`bench_worldmap.gd/.tscn`**(BENCH-03): 모듈 묶음 map(실제 4 + 견본 4 = 섬 8개) · 실제 4개 끝냄 · 견본 4개 열림 → T5 월드맵 → 측정 창 동안 2 s마다 지도 순서 다음 섬
  `select_world`(이름표 누름과 같은 공개 길 — 다른 쪽 섬이면 쪽을 넘긴다). 섬 자리(Island_* x·z) · 쪽 크기(Compact 4 / Regular 6) · 쪽 수 · 쪽 넘김 수를 기록.
- 실행기 `bench_runner.gd`: SCENE_BENCHES에 BENCH-03·08, BENCH-05는 `--world`가 있으면 WORLDS_SCENE(없으면 P4 W1 축약 그대로), 인수 `--world` · `--modules`, 결과
  `settings.world` · `settings.modules`.
- 런처: `run_bench.sh --plan p5` · `run_matrix.sh --plan p5`(창 "1920x1080 headless" · 월드맵 창 "1280x720 1920x1080" · `--dry-run` 66행 — 기본 146행 그대로) ·
  `run_bench.ps1 -Plan p5`(-Plan all에는 넣지 않음) · `run_bench.cmd`(인수 그대로 — 주석에 `-Plan p5`) · 새 `run_bench_p5.cmd`(두 번 클릭 = `-Plan p5`). 실행 이름 조각
  `transition_<world>` · `boot_<real|rehearsal>` · `worldmap`. 측정 창: BENCH-05 3 s + 10 s · BENCH-08 1 s + 5 s · BENCH-03 3 s + 30 s · 외부 시간 제한 BENCH-05 600 s · 그 밖 120 s.
- `summarize_bench.py`: 실행 이름 `BENCH-03worldmap` = 장면 키 worldmap("월드맵(실제 — 섬 8개)" · §10.2 "실제 장면"). BENCH-05 `transition_*` · BENCH-08 `boot_*`는 세지 않는다.
- 새 `tools/performance/p5_tables.py`: 묶음(real · rehearsal) × 창(windowed · headless)마다 `judge_perf.judge_pt01`을 따로 불러 `pt01_<묶음>_<창>/`과
  `PT01_RESULT[<묶음>_<창>]: …` 줄 · PT-02 스테이지 표 · 안개 끊김 표 · 부팅/discover 표 · 월드맵 표 · 조건 표 · 줄인 원자료 `p5_reduced.json`(프레임 배열 없음).
- 시험(계획 표 밖): `tests/performance/test_p5_fixtures.gd`(리허설 복사본 = 원본 · 견본 = 생성기 출력 · 묶음·지도 순서 · 벤치 저장을 제품 `SaveData.from_dict`로 다시 읽음) ·
  `test_bench_runner_smoke.gd`에 2개(BENCH-05 sky_garden 한 바퀴 + p5_tables · BENCH-08 + BENCH-03).

## 3. 정본과 다르게 한 곳 (N-5M-nn)

- **N-5M-01 sky_garden을 벤치 빌드에 넣는 방법** = 리허설 **복사본** `tests/performance/fixtures/rehearsal/sky_garden/`(원본 `docs/module-system/examples/sky_garden/`과
  바이트까지 같고 가져오기가 만든 `.import`만 더함 — `test_p5_fixtures.gd`가 같은지 본다). 까닭: 벤치 프리셋은 `tests/performance/*`만 넣고 `docs/`는 `.gdignore`.
  루트 `res://tests/performance/fixtures/rehearsal`을 모듈 묶음 `rehearsal`일 때만 더한다(이미 `res://modules/sky_garden`이 있으면 더하지 않음 — 같은 id 둘이면 둘 다 격리).
  리허설 행은 실행 이름(`transition_sky_garden` · `boot_rehearsal`)과 결과 `settings.modules`로 갈라 **실제 4개와 따로** 판정한다(p5_tables.py).
- **N-5M-02 월드맵 견본 4개의 출처** = `tests/performance/fixtures/gen_perf_map.py`가 sky_garden(원본 예제)을 옮기며 id만 `perf_map_a~d`로 바꾸고 map.order 6~9 ·
  섬 색 · 표시 이름(견본 섬 A~D)만 바꾼 것(map_anchor 없음 → 자동 배치). `.import`는 Godot 가져오기가 폴더마다 새 uid로 만든다(복사하지 않음).
- **N-5M-03 BENCH-03 "썸네일 모두 로드"**: 제품 월드맵은 썸네일을 **그리지 않는다**(WorldCard.thumbnail_ref를 풀기만 — WorldMap3D는 팔레트로 절차 섬). 계획 문구(SC-MAP
  메모리 "썸네일 포함")를 맞추려고 벤치가 측정 창 앞에 카드 8장의 thumbnail_ref를 load해 쥔다 — 제품 밖 동작, 결과에 `thumbnails_loaded_by_bench: 8` ·
  `thumbnails_drawn_by_product: false`로 남긴다.
- **N-5M-04 벤치 저장**: 큰 보드 스테이지는 새 저장에서 잠겨 있고 릴리스 템플릿 벤치 빌드는 `--unlock-all`(디버그 전용)이 듣지 않는다 → `bench_p5.seed_save`가 묶음의 모든
  월드를 ★3으로 끝낸 저장(자동 대리 점검 `worlds_done`과 같은 칸 — tools/**는 벤치 빌드에 없어 같은 꼴을 tests/performance에 다시 씀). 그래서 ① 첫 진입은 오프닝·월드
  처음 이야기 없이 허브로(이야기 시간 ≠ 로딩 — P4와 같은 까닭) ② 미션 수락·NPC 대화 대신 `enter_stage` 직접 ③ 보상의 「다음」 대신 `next_stage` 직접(같은 흐름 T10).
- **N-5M-05 측정 창 길이**: BENCH-05 p5 = 워밍업 3 s + 창 10 s(P4 p4는 3 + 30 — PT-03 허브 체류는 이번 할 일 밖, 한 바퀴 시간을 줄임) · BENCH-08 = 1 + 5(메인 메뉴 대기 —
  값은 content_stats) · BENCH-03 = 3 + 30(§7.1 그대로). plan.json `p5_warmup_window_s`에 남는다.

## 4. 돌린 명령과 결과

- `git log --oneline -1` → `b5ffee6 BRIEF D-105: …` · 트리 깨끗.
- `python3 tools/ci/pre_import_check.py` → `PRE_IMPORT_CHECK RESULT: PASS violations=0 files=102 warnings=0`(종료 0).
- `BOKO_GODOT_HOME=build/scratch/m/home tools/ci/to 600 tools/ci/g --headless --path . --import` → 종료 0(내보내기 프리셋 `preset.N.options` 줄 6개 — 원래 있던 것).
- 에디터 바이너리 headless 연기(참고 — 수치 아님): BENCH-08 rehearsal discover 냉 234.8 ms · 온 233.9 ms(**디버그 빌드** — 검증 옵션 is_debug_build 참) · boot_ms 626 ·
  BENCH-03 섬 8 · Compact 4/쪽 · 2쪽 · 썸네일 8 · BENCH-05 sky_garden · mystery_forest · robo_factory 한 바퀴 모두 ok(core_reloads 0 · stale 0).
- `tools/ci/run_tests.sh --add res://tests/performance/test_p5_fixtures.gd --add res://tests/performance/test_bench_runner_smoke.gd` → 11 cases 0 failures(49 s).
- `tools/ci/run_tests.sh --add …/test_bench_launcher.gd …/test_summarize_bench.gd …/test_judge_perf.gd …/test_project_settings.gd …/test_asset_check.gd` → 38 cases 0 failures.
- `asset_check.gd` → `PASS violations=0` · `scene_perf_check.gd` → `PASS violations=0` · `check_scripts.gd` → `CHECK files=653 errors=0`.

## 5. 정본 요청

(측정 뒤 채움)

## 6. Queen 결정 요청

(없음 — 측정 뒤 다시 본다)
