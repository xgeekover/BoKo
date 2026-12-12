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
| 1 | BENCH-05 네 월드 + 리허설 견본(PT-01 · PT-02 일부) · `--plan p5`(sh · ps1 · cmd) | **끝** — 창 25 + headless 25 COMPLETED, MC-1 50/50 · MC-2 50/50, 빌드 `9b62ee1` dirty=false · `PT01_RESULT` 넷 모두 REFERENCE_ONLY exact=ok budget=ok reps=ok | §5.1 · 측정 기록 1·2절 |
| 2 | `module_discover_ms`(벤치 쪽 — 제품 조립 새 ModuleService) · boot_ms 4 vs 5 | **끝** — 5 + 5 COMPLETED, MC-1 10/10 · MC-2 10/10 · 냉 59.5 ms(4) · 63.8 ms(5) ≤ 300 · 제품 조립을 그대로 따름(Queen 결정 요청 없음) | §5.1 · 측정 기록 5절 |
| 3 | BENCH-03 월드맵(섬 8개) × 3 | **끝** — 창 1280x720(Compact) 3 + 1920x1080(Regular) 3 COMPLETED, MC-1 6/6 · MC-2 6/6 · summarize "반복 수 미달 3/5 · 편차 초과"(숨기지 않음) | §5.1 · 측정 기록 4절 |
| 4 | Windows 벤치 zip(깨끗한 커밋) · HOWTO | **끝** — `BoKo_bench_windows_9b62ee1.zip` 44,078,930 B · SHA-256 `e73c315a…d14e` · PCK = 잰 빌드와 같은 해시 | §5.2 · HOWTO 머리 · 개발자 절 |
| 5 | 안개 셰이더 첫 컴파일 끊김 표(D-098) | **끝** — W3 s05 첫 안개 최대 프레임 354.3 ms(창) · 덮개 밖 0 · 따로 튀는 끊김 없음(M4) | 측정 기록 3절 |
| 6 | 시연 그림(창) | **끝** — 13장(W2·W3·W4 첫 진입 · 허브 전 · 중 · 완료 뒤 · W4 컷신 → 끝 화면 → 섬 4개 지도 · 섬 8개 지도), 직접 열어 봄 13/13 · 대리 점검 w2·w3·w4_full 창 PASS · all_worlds 창 1번 FAIL(w1_s06 별 0) · 다시 PASS | §6 |
| 7 | CI 2회 → 시간 한도 고침 | **끝** — 1번째 FAIL(PR1 — 내 시험, 고침) · 2번째 `20261212T151502Z-3a34ad9-twz8` **PASS failed_checks=0** · C6 9900 · W1 3000 · PR 11000 | §7 |
| 8 | 측정 기록 문서 + 줄인 원자료 | **끝** — `docs/release/perf/2026-12-12_M4-DEV_P5_worlds.md` · `data/2026-12-12_M4-DEV_P5_worlds/` | — |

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

- 첫 커밋 `9b62ee1`(측정 코드 · 견본 · 런처 · 정리 도구 · 이 메모) — 더한 줄에 개인 경로 0 · R1 `run_all.py` 종료 0(`R1 ALL PASS` checks=192 findings=0).
- **추가 N-5M(측정 뒤)**:
  - **N-5M-06 BENCH-03 반복 수** = 브리프 3번대로 창 3회(PT-04 계약은 5회) — summarize_bench가 "반복 수 미달 3/5"로 표시 · 판정 무효 설정에 넣는다(측정 기록이 숨기지 않음).
  - **N-5M-07 BENCH-03 창 두 가지** = 1280x720(Compact 4개/쪽 — 브리프 "Compact 4개/쪽") + 1920x1080(Regular 6개/쪽 — 측정 기본 창). 둘 다 쪽 2개 · 쪽 넘김 3 ~ 5번.
  - **N-5M-08 셰이더 캐시** = Compatibility(OpenGL)에서 `user://shader_cache` 파일 0개(66/66 실행 시작 때) — 매 실행이 냉 셰이더라 "프로세스 첫 안개" = 셰이더 첫 컴파일로 본다(측정 기록 3절).
  - **N-5M-09 `-Plan all`은 그대로**(73번 약 80분) — P5 계획은 `-Plan p5` · `run_bench_p5.cmd`로만(보호자 시간이 늘지 않게). Windows p5 = 38번(창만 — headless 줄 없음, 월드맵 창 = 기기 전체 화면 하나).
  - **N-5M-10 시연 그림의 "완료 뒤" 허브** = 대리 점검 대본에는 월드 완료 뒤 그 허브로 다시 들어가는 걸음이 없다(완료 = 컷신 → 월드맵) → 같은 벤치 빌드의 BENCH-05를 `--screenshot`(실행기에 이미 있는 인수 —
    측정 창 끝 화면 절반 크기)로 한 번씩 돌려, "끝낸" 저장으로 교차 진입한 다음 월드 허브를 찍었다(측정 아님 — 런처 밖 직접 실행, 값 쓰지 않음). 코드 변경 없음.

  - **N-5M-11 시험이 실제 모듈 수에 묶여 있던 잘못(내 시험 — CI 1번째 PR1 FAIL)**: `test_p5_fixtures.gd::test_module_sets_and_map_order`와
    `test_bench_runner_smoke.gd::test_bench_08_discover_and_bench_03_world_map`가 "실제 모듈 4개 · 섬 8개"를 숫자로 박아 두어, G-3 플러그 리허설(`modules/sky_garden`을 꽂음)에서
    `pass -> failure`(`PLUG_REHEARSAL_DIFF` 2건 — 7절). 고침 = 기대 수를 `res://modules`를 읽어 정함(`BenchP5.list_modules`) · 리허설 루트 기대는 `modules/sky_garden`이 이미 있으면
    `["res://modules"]`. 벤치 장면 · 런처 · 측정 값과 무관(시험 파일만 — 측정 빌드 `9b62ee1` · zip은 그대로). 꽂은 트리에서 다시 확인 = 7절.

## 5. 측정 결과 (할 일 1~5 — 숫자는 측정 기록이 정본)

### 5.1 P5 측정 행렬 (`run_matrix.sh --plan p5` — 66번)

- 빌드: `tools/development/build_windows_bench.sh --step verify`(tpz SHA-512 공식 일치) → `--step macos-local` → `build/macos_bench_local/` · `build_info.json` 커밋 `9b62ee1` · **dirty false** ·
  untracked 없음 · PCK SHA-256 `73d1edc05c6adba4b412138d48b75cfc1bbc0c7e931e63292c455e89ce8fb92a`. 빌드 연기(런처 1번씩: BENCH-05 robo_factory 창 · BENCH-08 rehearsal · BENCH-03 1280) 모두 COMPLETED.
- 명령: `caffeinate -dimsu tools/ci/to 9000 build/macos_bench_local/run_matrix.sh --exe build/macos_bench_local/BoKo_bench --plan p5 --device-id M4-DEV --device-class ref_dev --out build/perf/p5_m4`
  (외부 상한 150분) → 11:10:34Z ~ 12:06:32Z(56분) · `planned 66 · ran 66`. 화면 잠김 기록(30 s마다 ioreg) 0번.
- 결과: **COMPLETED 66/66 · SKIPPED 0 · TIMEOUT 0 · MC-1 66/66 · MC-2 66/66(부하 통제 실패 0, CPU 10 s 1 ~ 14 %)** · 빌드 66/66 `9b62ee1 dirty=False source=build_info.json`.

| 측정 | 실행 | MC-1 맞음 | MC-2 맞음 | 빌드 · dirty |
|---|---|---|---|---|
| BENCH-05 real 창 / headless | 20 / 20 | 20/20 · 20/20 | 20/20 · 20/20 | `9b62ee1` · false |
| BENCH-05 rehearsal(sky_garden) 창 / headless | 5 / 5 | 5/5 · 5/5 | 5/5 · 5/5 | 〃 |
| BENCH-08 real / rehearsal(창) | 5 / 5 | 5/5 · 5/5 | 5/5 · 5/5 | 〃 |
| BENCH-03 map 1280 / 1920(창) | 3 / 3 | 3/3 · 3/3 | 3/3 · 3/3 | 〃 |

- 정리: `python3 -I tools/performance/p5_tables.py build/perf/p5_m4 --out build/perf/p5_m4_tables` → `P5_TABLES: results=66 skipped=0` · PT01_RESULT 넷(real·rehearsal × 창·headless)
  모두 `REFERENCE_ONLY exact=ok budget=ok reps=ok` · `TRANSITION_BUDGETS: ok … over=0` · `summarize_bench.py build/perf/p5_m4 build/perf/p5_m4_summary` → BENCH-03 `runs 6 completed 6 configs 2 invalid_configs 2`.
- 줄인 원자료 → `docs/release/perf/data/2026-12-12_M4-DEV_P5_worlds/`(p5_reduced.json은 한 줄 JSON으로 다시 씀 — 내용 같음, 533 KB · 개인 경로 0).
- 예산을 넘은 것: **없음**(M4 참고). 판정 무효 설정: BENCH-03 두 창(반복 수 미달 3/5 · 편차 초과 fps 16.1 % · 19.9 % — 두 창 모두 r2만 42 FPS).

### 5.2 Windows 벤치 zip (할 일 4)

- `git status` 깨끗(커밋 `9b62ee1`) → `tools/development/build_windows_bench.sh --step all` → `WINDOWS_BENCH_BUILD RESULT: PASS exported`(13 s — 템플릿은 저장소 루트 `build/godot_templates/` 사본을 하드 링크).
- `build/windows_bench/BoKo_bench_windows_9b62ee1.zip` · **44,078,930 B** · SHA-256 **`e73c315abf079c544d07ad7c8629c7ca40457201f8e1c928ef258c651cebd14e`** · `unzip -t` 이상 없음(8파일 —
  exe · pck · override.cfg · run_bench.ps1(BOM 있음) · run_bench.cmd · **run_bench_p5.cmd**(CRLF) · 읽어주세요.txt · build_info.json) · 안 build_info: 커밋 `9b62ee1` · dirty false · untracked 없음 ·
  PCK `73d1edc0…fb92a` = 측정한 macOS 빌드 PCK와 같은 해시 · exe `d34d36f3…`(공식 템플릿 그대로). 저장소 루트 사본: `build/bench_zips/BoKo_bench_windows_9b62ee1.zip`(같은 SHA-256).
- HOWTO: 머리 "이번에 받을 파일" · 준비물 표 · "잘 안 될 때"에 `run_bench_p5.cmd` 줄 · 개발자 절 "Phase 5 P5-M 고침"(`-Plan p5` 한 줄 · **"PowerShell이 없는 Mac — 첫 Windows 실행이 첫 시험"**).

## 6. 시연 그림 (할 일 6)

- 화면: 30 s마다 ioreg 기록 — 시연 동안 잠김 0번. 창 1920×1080(대리 점검) · 전체 화면 2560×1440(벤치 `--screenshot` — 절반 크기 저장). 모두 `caffeinate -dimsu`.
- 명령(대리 점검 — 실행만): `tools/development/auto_playcheck/run_p4_flow.sh --plan <w2_full|w3_full|w4_full> --size 1920x1080 --out build/evidence/P5/demo/<plan>` → 셋 모두
  `AUTO_P4_01_VERDICT RESULT: PASS crash=0 log_error=0 stuck=0 not_found=0 blank=0 mismatch=0 ux=0`(291 · 261 · 403 s). 「세 월드」 = 이번 Phase의 새 월드 W2 · W3 · W4(`hidden_when`이 있는 월드 — W1에는 없음).
- 완료 뒤 허브 · 섬 8개 지도: 같은 벤치 빌드(`9b62ee1`)를 격리 HOME으로 직접 — `build/macos_bench_local/BoKo_bench --fullscreen -- --bench=BENCH-05 --world=<앞 월드> --modules=real --rep=1
  --quality=low --measurement=real_use --warmup=1 --window=3 --bench-out=<폴더> --run-id=demo_<월드> --screenshot=<png>`(COMPLETED 3/3) · `--bench=BENCH-03 --modules=map …`(COMPLETED). 측정 값으로 쓰지 않는다.
- **대리 점검 `all_worlds` 창 실행(첫 시도) = FAIL**: `AUTO_P4_01_VERDICT RESULT: FAIL … mismatch=3` — `w1_s06_run` 보상 별 want 3 got 0(블록 7개를 놓고 실행 → 보상 화면이 별 0 · 동전·XP 없음),
  걸음 97/870에서 멈춤(122 s). 같은 대본 headless는 P5-F1 기록에서 PASS 839/839. 그래서 시연은 w2·w3·w4_full로 찍었다. **다시 한 번(창, 같은 커밋) = PASS 870/870**(1,219 s — `build/evidence/P5/demo/all_worlds_retry/`) →
  2번 중 1번 실패 = 창 실행의 간헐 실패. 원인은 보지 않았다(대본 · 제품 실행만 — 소유 밖). 첫 실패 기록 `build/evidence/P5/demo/all_worlds/`(events.jsonl 438 ~ 444행) — 9절 확인 요청.

| 파일(`build/evidence/P5/demo/`) | 출처 | SHA-256 | 직접 열어 봄 |
|---|---|---|---|
| `01_w2_hub_first_entry.png` | w2_full `w2_03_hub_first_entry` | `efe9c16d0294cf64c0f936cfd84da17283111bb8f545729154403d2540c4bc25` | 1920×1080 · 직접 열어 봄 — 로보 공장 허브 첫 진입, 보코·공장·컨베이어(멈춤)·등 꺼짐, 조작 안내 카드 · 빈 곳 · 잘림 없음 |
| `02_w3_hub_first_entry.png` | w3_full `w3_03_hub_first_entry` | `bdf29a1136ea33cc38887abd06aa7e579452fd87fd4e7e06a3ed4a8140be5806` | 1920×1080 · 직접 열어 봄 — 신비의 숲 허브 첫 진입, 아치(불 꺼짐)·버섯·게시판 · 빈 곳 · 잘림 없음 |
| `03_w4_hub_first_entry.png` | w4_full `w4_03_hub_first_entry` | `fb815e8442ca13b14ed301506d5b1ad871f4226bb38bccd2cc6c9b24da0f6c44` | 1920×1080 · 직접 열어 봄 — 우주 모험 허브 첫 진입, 별 바닥·안테나·게시판 · 빈 곳 · 잘림 없음 |
| `04_w2_hub_after_m01.png` | w2_full `w2_06_hub_after_m01`(미션 1 뒤) | `4d9f5ec3c50d33962b390011970d057f8ac3e80f93ed7e09bafcc90219ea3e99` | 1920×1080 · 직접 열어 봄 — 공장 앞 NPC 「E · Click to talk」, 컨베이어 화살표 보임 · 잘림 없음 |
| `05_w2_hub_after_world_complete.png` | BENCH-05 `--world=adventure_island --screenshot`(교차 진입한 W2 — 미션 5개 끝낸 저장, N-5M-10) | `318b4e4218ca01bed1dfacab482caa5162d6302f218afe699009614deb5604f4` | 1280×720(절반 크기) · 직접 열어 봄 — 01과 같은 자리: 가로등 머리에 주황 불 · 컨베이어에 주황 화살표(돌아감) — 꺼진 등 · 멈춘 컨베이어 소품(`hidden_when`)이 숨음 · 잘림 없음 |
| `06_w3_hub_after_m02.png` | w3_full `w3_06_hub_after_m02`(미션 2 뒤) | `058181b890034a387cdc398d923b2afbb1c59a771afd48d71a510ebc1e67c795` | 1920×1080 · 직접 열어 봄 — 숲 NPC 둘·표지판 · 잘림 없음 |
| `07_w3_hub_after_world_complete.png` | BENCH-05 `--world=robo_factory --screenshot`(교차 진입한 W3 — 다 끝낸 저장) | `a49ea136156e5f9b5b7b3094d6c51fd129eec6cabae5c65320617035e5d0b787` | 1280×720 · 직접 열어 봄 — 02와 같은 자리: 아치 안이 노랗게 빛남 · NPC가 더 나옴 · 잘림 없음 |
| `08_w4_hub_after_m02.png` | w4_full `w4_06_hub_after_m02`(미션 2 뒤) | `755d6343497ca099b204f796ab36a19305b4d018d94de2d13f40f0547af95d3b` | 1920×1080 · 직접 열어 봄 — 우주 NPC · 게시판 둘 · 우주선 · 잘림 없음 |
| `09_w4_hub_after_world_complete.png` | BENCH-05 `--world=mystery_forest --screenshot`(교차 진입한 W4 — 다 끝낸 저장) | `bb2fa530ce0640ff398608914c4dee2f51bf3d73ac1bba260f1dc42e19b8d6c1` | 1280×720 · 직접 열어 봄 — 03과 같은 자리: 반짝이 조각이 떠 있음 — **이 카메라 자리에서는 W4 전후 차이가 작다**(소품 변화가 화면 밖 쪽) · 잘림 없음 |
| `10_w4_complete_cutscene.png` | w4_full `w4_08_complete_cutscene` | `471683be7a0d1aa0891a8f5d87ffec0f3a38476beaa4d8d813693a53b3b105d6` | 1920×1080 · 직접 열어 봄 — **컷신 시작 무렵**: 남색 하늘 + 자막 타자 중("The mended starship rises to th") + Skip, 3D는 오른쪽 아래 바위 끝만 — 빈 그림 아님(분석기 ⑤ 통과)이지만 장면이 거의 안 보이는 프레임이다(대본이 컷신 도착 즉시 찍음) |
| `11_w4_ending.png` | w4_full `w4_09_ending` | `9d7d4b9517713d9e4d5293ad0a1bde2b96862ce658cb64de414b6d8bbb41c5f2` | 1920×1080 · 직접 열어 봄 — 끝 화면 「Adventure done!」 별 3 · Stars 132 · Islands 4 / 4 · World map 단추 · 잘림 없음 |
| `12_world_map_4_islands.png` | w4_full `w4_99_world_map_end` | `bdd989e97fd5e81a2856edd35495df302553f265ce3e53aa15230a527d4acc75` | 1920×1080 · 직접 열어 봄 — 섬 4개 모두 ✓(36/36 · 30/30 · 30/30 · 36/36), 우주 모험 카드 선택 · Watch story · 잘림 없음 |
| `13_world_map_8_islands_bench.png` | BENCH-03 `--screenshot`(전체 화면 2560×1440 → Regular 6개/쪽, 실제 4 + 견본 A·B가 1쪽) | `b001de91a9f891937319d30fee3b65b0a308d56907dfe92ceb31072f0eaa83d3` | 1280×720 · 직접 열어 봄 — 섬 6개 + 좌우 쪽 화살표, 견본 섬 A·B(0/6) · 잘림 없음(측정 아님 — 참고 그림) |

- 저장소 루트 사본: `build/evidence/P5/demo/`(위 13장 + 대리 점검 폴더 `w2_full/` · `w3_full/` · `w4_full/` · `all_worlds/`).

## 7. CI 2회 · 시간 한도 (할 일 7)

- 명령(벤치 · 시연이 모두 끝난 뒤, 깨끗한 트리, 화면 풀림 — 30 s 기록 잠김 0번): `caffeinate -dimsu tools/ci/to 14400 tools/ci/run_ci.sh --phase 5 --windowed --rehearsal`(외부 상한 4시간).

| run | 커밋 | 판정 줄 | testcase | C6 s | PR s | W1 s | W2 s | 전체 s |
|---|---|---|---|---|---|---|---|---|
| `20261212T091933Z-d20efe9-533u`(Queen — 재부팅 직후) | `d20efe9` | PASS | 1,650 | 1,942.6 | 1,970.9 | 580.3 | 160.4 | — |
| `20261212T135529Z-6e20977-95dz`(P5-M 1번째) | `6e20977` | **`CI_VERDICT RESULT: FAIL failed_checks=1`** — PR1 `diffs=2`(N-5M-11 — 내 시험) | 1,656 | 1,974.7 | 2,006.7 | 555.6 | —(`--w2` 없음) | 4,569 |
| `20261212T151502Z-3a34ad9-twz8`(P5-M 2번째 — **끝 CI**) | `3a34ad9` | **`CI_VERDICT RESULT: PASS failed_checks=0`** · R3 pass(not_executed 0 · failed 0) · CU1 PASS merges=4 · PR1 PASS diffs=0 | 1,656 | 1,971.3 | 2,003.2 | 555.5 | —(`--w2` 없음) | 4,561 |

- 1번째의 PR1 FAIL: `PLUG_REHEARSAL_DIFF testcase test_bench_runner_smoke :: test_bench_08_discover_and_bench_03_world_map pass -> failure` ·
  `… test_p5_fixtures :: test_module_sets_and_map_order pass -> failure` — 내 시험이 실제 모듈 4개 · 섬 8개를 박아 둠(N-5M-11). 고친 커밋 `3a34ad9` → 꽂은 임시 작업 트리
  (`git worktree add --detach` + `modules/sky_garden` 복사 + `--import`)에서 두 시험 파일 11 cases 0 failures 확인 → 임시 트리 지움 → 2번째 CI PASS. PR 단계의 시간(R4_tests 1,997.8 s)은
  1번째도 끝까지 돌았으므로 표본으로 쓴다.
- W2: 브리프 명령에 `--w2`가 없어 두 실행 모두 W2 단계 없음 — 결과 줄 없음(Queen 실행의 `W2_RESULT: PASS shots=48 … candidates=48`만 있음).
- **새 한도 = 3표본 최대 × 5(100 단위 올림)** — `tools/ci/ci_pipeline.py` `TIMEOUTS`(줄 + 주석만) · `docs/quality/TEST_PLAN.md` §4.1 한도 칸(C6 · W1 · PR 세 줄만):

| 단계 | 3표본 최대 | × 5 | 이전 | **새 한도** | 까닭 |
|---|---|---|---|---|---|
| C6 | 1,974.7 | 9,874 | 5,000 | **9,900** | 늘림 — testcase 1,400 → 1,656 · 실측 981 → 1,975 s(지금 5,000은 실측 × 2.5뿐) |
| W1 | 580.3 | 2,902 | 2,900 | **3,000** | 늘림(2 s 넘음) |
| PR | 2,006.7 | 10,034 | 6,000 | **11,000** | 안쪽 한도 합이 더 크다: worktree 120 + pre_import 60 + import 300 + modules 300 + tests(= C6) 9,900 + status 120 + cleanup 120 = 10,920 → 11,000(PR ≥ 안쪽 합) |
| W2 | 160.4(표본 1) | 802 | 1,500 | 1,500 그대로 | 표본이 하나뿐 — 줄이지 않음(브리프 대상 C6 · W1 · PR) |

- 줄인 한도 없음. `judge_ci.py --selftest` → `CI_SELFTEST RESULT: PASS cases=51 mismatches=0` · R1 `R1 ALL PASS`. TIMEOUTS를 고친 커밋 자체의 CI는 돌리지 않았다(브리프 — 2번째 실행이 끝 CI).
- **변경 요청(남의 파일 — 같은 값으로)**: ① `tools/ci/run_tests.sh` 기본 `TIMEOUT=5000` → 9900(머리 주석 근거 줄 포함 — CI는 `--timeout`을 넘기므로 판정에는 영향 없음, 손으로 돌릴 때만)
  ② `tools/ci/plug_rehearsal.py` `TIMEOUTS["tests"]` 5000 → 9900(PR 안쪽 시험 실행 — 지금 실측 1,998 s로 여유 2.5배, C6와 맞추는 요청) ③ TEST_PLAN 변경 이력 줄(버전 · 날짜 —
  이 단계 소유는 한도 칸뿐이라 Queen이).

## 8. 정본 요청 (Queen이 반영 — 이 단계에서 PLAN · PERFORMANCE_PLAN · MODULE_SYSTEM 본문은 고치지 않았다)

1. **PERFORMANCE_PLAN §10.1 P5 행 · §5.8 변경 이력** — 근거 측정 파일 `docs/release/perf/2026-12-12_M4-DEV_P5_worlds.md` 링크(REQ-PERF-015). M4 참고 첫 값(기준 기기 아님):
   `module_discover_ms` 냉 59.5 ms(4모듈) · 63.8 ms(5모듈) — 예산 ≤ 300 ms의 20 % · `world_enter_ms` first 917 ~ 961 · cross 859 ~ 874 · `stage_exit_ms` 1054 ~ 1083 ·
   `stage_enter_ms` 996 ~ 1094 ms(창 — 예산 대조 over 0). 예산 숫자를 바꿀 근거는 아니다(RD-LOW 없음).
2. **PERFORMANCE_PLAN §7.1 BENCH-03 "썸네일 모두 로드"** — 제품 월드맵(0.2.0)은 썸네일을 그리지 않는다(`WorldCard.thumbnail_ref`는 풀기만, 섬 = 절차 메시). 문구를 "카드 썸네일 자원을 모두 로드
   (벤치가 쥠 — 제품이 그리게 되면 그 장면으로)" 쪽으로 — 지금 벤치는 그렇게 함(N-5M-03).
3. **PT-04 반복 수와 P5 BENCH-03** — PT-04는 5회, 이번 브리프는 창 3회. P5 기록은 "반복 수 미달"로 남겼다 — P7 PT-04 전체 측정 때 5회로(또는 §10.1 P5 행에 "3회 — 기록" 명시).
4. **PT-01 정확 기준의 두께** — 월드 범위(`world:<id>`)에 든 경로가 허브 씬 1개뿐이라 "이전 월드 경로 `has_cached` 전부 false"가 전환마다 1경로 검사다. §8 PT-01에 "검사 경로 수를 함께 적는다"
   한 줄(지금 측정 기록은 적었다 — 0/1 × 60).
5. **MODULE_SYSTEM §11.1 · Phase 6 Core 후보(제안만)** — `ModuleService.discover_all()` 끝에 `BokoLog.info("module.discover_ms", {ms, count})` 한 줄(또는 `App.boot`에서 시간 재기). 그러면
   벤치 재현(제품 조립 두 번째 build) 없이 릴리스 빌드 로그에서 바로 `module_discover_ms`를 읽는다. 이번 값은 벤치 쪽 재현이다.
6. **tools/ci/run_tests.sh 기본 시간 한도 · tools/ci/plug_rehearsal.py 안쪽 "tests" 한도 · TEST_PLAN 변경 이력 줄**(남의 파일 · 범위 밖): C6 9900에 맞춤 — 7절 끝 변경 요청 ①~③.

## 9. Queen 결정 요청 · 확인 요청

- **결정 요청(Core)**: 없음 — 측정에 Core 변경이 필요하지 않았다(`module_discover_ms`는 제품 조립 그대로 벤치 쪽 재현, Phase 6 후보는 8절 5번 제안만).
- **확인 요청 1 — 대리 점검 `all_worlds` 창 간헐 실패**: 창 2번 중 1번 `w1_s06_run` 보상 별 0(블록 7개 배치 · 실행 뒤 RESULT 별 0) — 다시 돌리면 PASS 870/870. 대본(`tools/development/auto_playcheck/**`) 또는
  제품 쪽 원인 미상(이 단계 소유 밖 — 실행만). 기록 `build/evidence/P5/demo/all_worlds/`(저장소 루트 사본 있음). 소유자에게 넘길지 Queen 결정.
