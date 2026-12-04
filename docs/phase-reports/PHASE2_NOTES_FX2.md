# Phase 2 수정 라운드 메모 — FX2-2 성능 도구·측정 정직성·테스트 공백 (작업자 메모, 정본 아님)

> 지시: `PHASE2_FIX_ROUND_BRIEF.md`(§1 E-6·E-7, §2 FX2-2 소유) + `PHASE1_WAVE1_BRIEF.md` §2~§5 + `PHASE1_FIX_ROUND_BRIEF.md` §1.
> 입력: `review/P2_REVIEW_B.md` B-01~B-10, `PHASE2_NOTES_D.md` N-D13. 정본(PERFORMANCE_PLAN·TEST_PLAN·ARCHITECTURE·ADR)은 고치지 않았다 —
> 바꿀 문장은 아래 "정본 변경 요청". 측정 보고서 `docs/release/perf/P2_M4_2026-11-30.md`는 고치지 않는다(지시 §2 — 다시 측정 때 새 보고서).
> 형식: `N-FX2-xx` = 정본과 다름 / 보충 — "정본 §… — 무엇 — 이유 — 제안".

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree가 이미 `3c7f7fe`(수정 라운드 지시 커밋). 기준선 `tools/ci/run_ci.sh` = `CI_VERDICT RESULT: PASS failed_checks=0`(run `20261204T212422Z-3c7f7fe-0ubj`) |
| 1. 지적별 수정(실패 먼저) | 완료 | B-01·B-02·B-03 `b93bec1` · B-04·E-6 `32feda5` · B-05 `02f5143` · B-07 `4a9199e` · B-08·B-09(도구)·B-10·E-7·N-D13 `f97ce24`(+ 행렬 배율 `7cf194d`) · B-06 `845594e` · B-09(양식)·HOWTO `1ca6968` · 자기 suite ERROR `06019e3` |
| 2. 끝 조건 | 아래 실행 기록 | `run_ci.sh` PASS(C6 543) · `--phase 2 --windowed`(깨끗한 커밋) · `judge_ci.py --selftest` PASS |

## 소유 해석

- 지시 §2 FX2-2 소유 칸 "`tests/performance/**`(런처·벤치 실행기·`budgets.json` 제외 — 값은 FX2-1이 안 건드림)": 같은 지시가 B-08(실행기가 기록)·
  B-10·E-7·N-D13(런처)을 FX2-2에 맡기고 FX2-1 소유에는 `tests/performance`가 없으므로 **런처·벤치 실행기는 FX2-2가 고치고 `budgets.json`
  (값)만 건드리지 않는다**로 읽었다.

## 지적별 표

| 지적 | 회귀 테스트 파일:함수 | 고치기 전 실패 출력 | 고친 뒤 | 고친 파일 |
|---|---|---|---|---|
| B-01 | `tests/unit/tools/test_summarize_bench.gd:test_spread_and_repetitions_are_checked_for_every_config`(실사용 n 3 · 여유 n 2 = 검토 보관본 값 fps 328.2/390.5 · rss 214.5/155.6 · n 1) + 대조군(5·3, 편차 안) | `Invalid access to property or key 'n_contract'`(점검 없음 — 옛 표는 실사용 표의 fps만 보고 "편차 초과 … 없음") | 모든 설정(여유 포함) fps·RSS 편차 → 여유 설정 `spread_over = [fps_avg, rss_peak_mib]`, 반복 계약(실사용 5 · 여유 3 · 스윕 3 · 냉/온 5) 미달 3개, n 1 = "편차 판단 불가", 대조군 "편차 초과: 없음(… 판단한 설정 2개 전부, 여유 측정 포함)"·"반복 수 미달: 없음". 표마다 "점검" 열, 여유 표에 RSS 열, 끝에 "측정 품질 점검(자동)" 절 | 같은 도구(`CONTRACT_REPS`·`SPREAD_LIMITS`·`check_config`·`make_checks`·`tables` 점검 절) |
| B-02 | `tests/unit/tools/test_summarize_bench.gd:test_gpu_util_that_is_zero_or_unconditioned_is_unmeasured`(29표본 중 28개 0 · 시스템 전체 값 + MC-2 실패 · 0 하나 섞인 정상) | `Invalid access to property or key 'checks'`(옛 도구는 0을 값으로 평균 — 무효 판단 없음) | 0이 25 % 넘거나 3번 넘게 연속 = "미측정(샘플러 0 …)", 시스템 전체(scope system) 값은 MC-1·MC-2 통과 실행만, 설정 안 하나라도 무효면 그 설정 "미측정(무효 k/n …)", 세션 `checks.gpu_util.verdict` = 측정/일부 측정/**미측정** | 같은 도구(`gpu_util_of`, 문턱 `GPU_ZERO_SHARE_MAX`·`GPU_ZERO_RUN_MAX` — N-FX2-01) |
| B-03 | `tests/unit/tools/test_summarize_bench.gd:test_cpu_percent_is_normalized_by_the_measured_device_threads`(Windows 세션 모양 — `<stamp>/<run_id>`, `device.threads = 4`, `cpu.csv` 280 %, 조건 키 `cpu_load_pct_10s_before`) | `ValueError: min() iterable argument is empty`(tables.md 미완성) + 이미 쓴 summary.json `"proc_cpu_pct_norm_med": 28.0`(÷ 요약하는 Mac 10코어) | `norm = 70.0`(÷ 측정 기기 4), MC-2 = `cpu_load_pct_10s_before 8.0 ok`, 표 머리 "norm ÷ 측정 기기 논리 코어 4", 코어 수가 어디에도 없으면 norm `null` + "코어 수 기록 없음" | `tools/development/summarize_bench.py`(`CORES = os.cpu_count()` 삭제 → `cores_of`(결과 `device.threads` → 세션 `device.json`), `mc2_of`(mac·Linux `load_avg_1m_before` ≤ 1.0 / Windows `cpu_load_pct_10s_before` ≤ 15), 빈 목록 `min()` 없앰, `stderr.log`도 ERROR 셈, `utf-8-sig`(PowerShell BOM)) |
| B-04 · E-6 | `tests/unit/presentation/perf/test_perf_overlay.gd:test_perf_overlay_lists_cpu_gpu`(**PB-T09 태그 시험 안**) — 실제 셸(main.tscn + Autoload `App.boot`)을 release·test 프로필로 부팅 → `App.get_debug_overlay() == null` · DebugRoot에 PerfOverlay 0 · `InputManager.debug_reactions == false` · `accepts(&"debug_overlay") == false` · 허브 args에 `perf_sampler` 없음, 대조군 bench 프로필 = 오버레이 1(DebugRoot·숨김)·반응 켜짐·표본기 넘김. `after_test` = 셸 `mem_log.unconsumed_errors()` 0(DT-12) | `Invalid call to function 'boot (via call)' … Expected 2 argument(s)`(셸 프로필을 App 조립에 넘길 길이 없음 — test 프로필 셸은 InputManager 기본값 `OS.is_debug_build()` = true라 디버그 키 반응이 켜져 있었다) | 6/6(perf) · 셸·입력 포함 33/33 PASS. **검토자 변이 M1 다시 넣음**(`_attach_debug_overlay(main, &"debug" …)` — 프로필 무시): `Overall Summary: 22 test cases \| 0 errors \| 10 failures` — "release profile got an overlay"(이전 라운드 검토: 22 cases 0 failures). 추가 변이 `debug_reactions = true` 고정: `4 failures` — "release profile reacts to debug keys". 모두 되돌림 | `presentation/app/app.gd`(`boot(main, services, profile = &"")` — services를 주면 셸 프로필 = 인수(기본 test), `_attach_debug_overlay`가 `input.debug_reactions = overlay != null`로 프로필마다 정함 — release·test 끔) · N-FX2-02 |
| B-05 | `tests/unit/presentation/perf/test_quality_presets.gd:test_quality_presets_apply`(**PB-T06 태그 시험 안**, 테스트만 — 지시 §2) — ① 표 값 `shadow_map_size` medium 2048 · high 4096을 문서 값과 대조 ② `apply()` 본문(주석 뺀 코드)이 `RenderingServer.directional_shadow_atlas_set_size(…)`에 표 값(직접 또는 그 값을 담은 지역 변수)을 넘기는지 소스로 확인 + 검사 함수 자체의 판별력(호출 삭제·고정 숫자·주석 처리 = 문제, 정상 두 꼴 = 통과) | 검토 변이 M2(적용 호출 → `pass`, 보고 줄은 그대로)가 이전 라운드에서 `6 test cases \| 0 failures`로 살아남음(검토 기록) — 엔진에 아틀라스 크기를 읽는 함수가 없다(Godot 4.7.2 `ClassDB` 실측: `directional_shadow_atlas_set_size`만) | 2/2 PASS. **검토자 변이 M2 다시 넣음**: `Overall Summary: 6 test cases \| 0 errors \| 1 failures` — "apply() does not call RenderingServer.directional_shadow_atlas_set_size". 되돌림 | 시험 파일만. 주입 가능한 적용 지점(코드 변경)은 Q-FX2-1 |
| B-06 | ① C6(headless) `tests/unit/presentation/perf/test_godot_perf_source.gd:test_godot_perf_source_reads_the_engine_functions_it_names` — **실물** GodotPerfSource: 같은 프레임 안 어댑터 값 = 엔진 모니터 값(시간·draw·메모리·노드), 측정 켠 뷰포트 렌더 시간 = 엔진 값, 렌더러 식별 칸, 그리고 렌더 시간 두 함수가 CPU↔GPU를 바꿔 읽지 않는지 소스 본문으로(headless는 값이 둘 다 0) ② **W1(창 모드 — 게이트 `--phase 2 --windowed`)** 새 `tests/ui/test_perf_windowed.gd`: `test_godot_perf_source_reads_real_render_times_in_a_window`(창을 보이게 해 상자를 그리며 20프레임 — 어댑터 CPU·GPU = 엔진 CPU·GPU, CPU > 0, draw > 0, 비디오 메모리 > 0) · `test_bench_runner_runs_in_a_real_window`(**벤치 실행기가 게이트 CI 안에서 실제 창으로 한 번 돈다**: BENCH-00 + BENCH-02 허브 실제 장면 하위 프로세스 — COMPLETED·ERROR 0·렌더 CPU > 0·`gpu_timer_supported` = 이 프로세스에서 엔진 GPU 타이머를 직접 읽은 결과·GPU 칸 ≠ CPU 칸·허브 draw > 0·`player_ms` > 0(N-D11 꼴 회귀)·빌드 출처 `none`/`null`) | 검토 변이 M3(`viewport_render_gpu_ms`가 `_cpu`를 읽음)가 이전 라운드 `13 test cases \| 0 failures`로 생존(검토 기록) · `tests/performance` 연기 시험은 C6 기본 묶음 밖 | 1/1 · 2/2 PASS. **검토자 변이 M3 다시 넣음**: headless `Overall Summary: 14 test cases \| 0 errors \| 2 failures`(perf·explore·performance — 검토자와 같은 묶음 + 새 시험) · W1 `2 test cases \| 0 errors \| 17 failures` — "frame 5: adapter GPU 0.1540 ms but engine GPU timer 0.0000 ms" · "BENCH-00: gpu_timer_supported=true but the engine GPU timer here is all 0". 되돌림. 처음 쓴 판정(GPU 칸 ≠ CPU 칸)만으로는 M3가 살아남았다(cpu_render = 뷰포트 CPU + frame setup이라 배열이 달라짐) → 엔진 직접 관찰과 비교로 바꿈 | 시험 2파일(코드 변경 없음). W1 실측: GdUnit 명령줄 실행기가 창을 **최소화**해 두어(`GdUnitCmdTool.gd` 9행) 최소화된 창은 그리지 않는다(`Engine.get_frames_drawn()` 0 증가 — 탐침 실측) → 시험이 장면 실행기 `move_window_to_foreground`처럼 창을 보이게 했다가 다시 최소화. Q-FX2-3 |
| B-07 | `tests/unit/tools/test_scene_perf_check.gd:test_no_forbidden_post_processing`(PB-T03 — 견본 위반 목록 정확 일치 + 경고 목록 + CLI 표식) · `:test_scene_text_rules_edges`(세터·set()·ClassDB 꼴, false·식 값 통과) · `test_quality_presets.gd:test_shadow_policy`(PB-T04 — `set_shadow(true)`) · `tests/unit/tools/test_asset_check.gd:test_texture_sizes_within_budget`(PB-T02 — `.res`·`.scn` 경고). 견본: `tests/fixtures/scene_perf_check/bad/presentation/procedural/heavy_builder.gd` 22~27행(세터 5꼴 + ClassDB) · `bad/modules/demo_isle/scenes/hub_baked.scn` · `bad/presentation/explore/sky_env.res` · `ok/…/light_builder.gd`(통과 꼴 7줄) · `tests/fixtures/asset_check/bad/{assets/models/rock_baked.res, modules/demo_isle/scenes/hub_baked.scn}` | asset_check `but was '[ASSET_WARNING assets/models/legacy_rock.fbx …]'`(.res·.scn 경고 없음 — 머리 주석은 ".res는 경고"라 적음) · PB-T04 `heavy_builder.gd:25 … shadow_enabled = true (set_shadow)` 없음(세터 못 잡음) · PB-T03 `Too many arguments for "format_violation()"`(경고 출력 길 없음 — 바이너리는 files에도 안 셈) | 6/6 PASS. 검토 탐침 5꼴(`set_ssao_enabled(true)`·`set("sdfgi_enabled", true)`·`set_shadow(true)`·`ClassDB.instantiate("ReflectionProbe")`·대입)이 모두 잡힘(전: 대입 1건만). CLI 표식 `SCENE_PERF_CHECK RESULT: FAIL violations=40 files=8 warnings=1` · `ASSET_CHECK RESULT: FAIL violations=17 files=16 textures=8 meshes=5 warnings=3`. 실제 프로젝트 위반 0(바이너리 씬·리소스 0개) | `tools/development/scene_perf_check.gd`(`.scn`·`.res` = 대상 — 모듈 안 = 위반 `BINARY_SCENE_UNCHECKED`, 밖 = 경고 · `SCENE_PERF_WARNING` 줄 + 표식 `warnings=<w>` · `.gd` 세터·이름 쓰기·`ClassDB.instantiate` 규칙 · 머리 주석 한계 줄), `tools/development/asset_check.gd`(`UNPARSED_MODEL_EXTS` + res·scn, 머리 주석 = 실제 동작). Q-FX2-2 |
| B-08 | `tests/unit/tools/test_bench_launcher.gd:test_build_provenance_is_recorded_not_typed` — ① `bench_runner.gd` 정적 `build_provenance(args, build_info)`(아무것도 없으면 `unknown`/`null`/`none`, build_info.json → 커밋·dirty·PCK SHA-256, 인수가 이김) ② `build_windows_bench.sh --step build-info`가 지금 HEAD 커밋·bool dirty·파일별 SHA-256(= `FileAccess.get_sha256`) ③ 런처: 실행 파일 옆 build_info.json → 결과 폴더에 복사 + 커밋·dirty 인수 안 넘김(`device.json build_source: build_info.json`) ④ `--commit/--dirty` → 그 값 · 아무것도 없으면 인수 없음 | 옛 런처는 늘 `--build-commit=`·`--build-dirty=false`를 넘김(빈 커밋·깨끗함으로 기록) · `unknown step: build-info` · `macos-local`은 build_info.json을 안 씀(코드 확인) · 옛 실행기 `git_dirty` 기본 false | PASS | `tests/performance/bench/bench_runner.gd`(`build_provenance`·`read_build_info`, 결과 `build.source`·`build.pck_sha256`, 모르면 `unknown`/`null`), `run_bench.sh`(빌드 출처: 인수 > 에디터 바이너리면 `--project` 저장소 git > 벤치 빌드 build_info.json; 복사), `run_bench.ps1`(build_info.json을 인수로 바꿔 넘기던 것 삭제 — 실행기가 읽음, 결과 폴더에 복사), `tools/development/build_windows_bench.sh`(`write_build_info` 공용 함수 — export·**macos-local**·`--step build-info`; macos-local에 run_matrix.sh도), `summarize_bench.py`(빌드 키에 출처) · N-FX2-03 |
| B-09(도구) · B-01(계획) | `tests/unit/tools/test_bench_launcher.gd:test_plans_meet_contract_repetitions_and_live_in_the_repository` — ① `run_bench.sh --plan full` 23회 → 요약 반복 수 미달 0 ② `run_matrix.sh --dry-run` 146회(냉 5·온 5·실사용 100·여유 30·스윕 6), 이웃 실행 설정 같음 0(MC-4) ③ 줄인 행렬 11회 → plan.json · "반복 수 미달" · §10.2 `BENCH-03`·`BENCH-04` **미측정** 행 · `--resume`은 0회 다시 | 옛 `--plan full`은 BENCH-00 1회(계약 5) · 측정 순서·기다림·이어 쓰기 스크립트가 git 밖(`build/scratch/P2-D/measure.sh` — 기록 명령 칸이 가리킴) · `--pause-s` 없음(usage exit 2) | PASS(suite 5/5, 약 12 s) | 새 `tests/performance/launcher/run_matrix.sh`(계약 그대로 146회, 냉/온 새 사용자 폴더, 설정 번갈아, plan.json·conditions_session.txt·matrix.log, `--resume`, `--dry-run`), `run_bench.sh --plan full`(BENCH-00도 5회 번갈아 — 23회, `--pause-s`), `run_bench.ps1`(같은 계획 23회 + plan.json), `summarize_bench.py`(§10.2 장면 행 BENCH-00~04 — 없는 벤치 = **미측정** 행, 냉/온 없으면 미측정 행, 스윕 창 일반화) |
| B-09(양식) · B-01·B-02(서술 기준) | 문서 — 시험 대상이 아님(도구 쪽 판정은 위 B-01·B-02·B-09(도구) 시험이 본다). 측정 보고서 `P2_M4_2026-11-30.md`는 **고치지 않았다**(지시 §2 — 다시 측정 때 새 보고서) | — | — | `docs/release/perf/MEASUREMENT_FORM.md`(머리에 "채우는 규칙" 8개: 품질 문장은 도구 "측정 품질 점검(자동)" 절 그대로 — 범위를 줄인 "없음" 금지 · 반복 수 미달은 머리 표 "측정 조건 위반" 칸 · 판정 무효 설정은 판정 불가로만 · GPU 대체 지표 무효면 범위 대신 "GPU 사용량 = 미측정(이유)" · 미측정 벤치(BENCH-03·04)·냉/온 행을 지우지 않고 "미측정 — 이유" · 명령 칸 = 저장소 스크립트 + plan.json · 빌드 칸 = 결과 `build.source` · CPU norm = 측정 기기 코어. 표에 BENCH-03·04 행, "실행 결과"·"측정 조건 위반" 칸, "측정 품질 점검" 절, GPU 사용량 확인 행), `docs/release/perf/WINDOWS_BENCH_HOWTO.md`(보호자: 23번·약 25분·조용해질 때까지 기다림·SKIPPED/LOAD_CONTROL_FAILED 안내·BoKo 닫기, 받을 zip은 수정 라운드 뒤 새로 — 옛 `1a44d25` zip은 옛 도구 / 개발자: 새 계획·조건·빌드 출처·요약 도구 동작·M4 다시 측정 명령·ps1 미검증 사실), `build_windows_bench.sh`(zip 안 읽어주세요.txt 시간·안내) |
| B-10 · E-7 | `tests/unit/tools/test_bench_launcher.gd:test_mc1_failure_waits_then_does_not_start_the_run`(Godot 실행 파일이 있으면 `--mc-wait 2` 기다린 뒤 **시작 안 함** — skipped.json, 실행 파일 안 부름, 요약 `mc1.skipped = 1`) · `:test_mc2_waits_then_marks_load_control_failed`(load 3.5 → 2 s 기다린 뒤 측정하되 `load_control_failed: true`·요약 "부하 통제 실패" / load 0.4 → `mc2=ok`) | 옛 런처: 새 인수 usage exit 2 · 조건은 `conditions.json`에 적기만(기다림·거부·표시 없음 — 결과 JSON `conditions`는 늘 -1) | PASS | `run_bench.sh`(`wait_for_conditions` — `--mc-wait`(기본 300 s = §3.1 "최대 5분")·`--mc-poll` 10 s·`--load-max` 1.0, MC-1 실패 = SKIPPED, MC-2 실패 = 측정 + `load_control_failed`, `conditions.json`에 `mc1_ok`·`mc_waited_s`·`logical_cpus`, 요약 줄 `mc2=` · 못 읽은 load = -1 → 통과로 치지 않음) · `run_bench.ps1`(같은 논리 — `Wait-Conditions`·`Get-CpuLoad10s`·`-McWaitS`·`-LoadMaxPct` 15, skipped.json, 조건 키 `cpu_load_pct_10s_before`) · `summarize_bench.py`(이미 B-01~03 줄에서 셈) |
| N-D13 | `tests/unit/tools/test_bench_launcher.gd:test_mc1_counts_only_godot_and_boko_executables`(주입 목록: 저장소 경로 `…/Boko/…`가 든 셸·perl·도구 = 0, Godot.app·homebrew godot·BoKo_bench = 3 + 실제 `ps`로 이 시험을 돌리는 Godot 자신 ≥ 1) | `--check-conditions` 없음(usage exit 2 — JSON 없음) · 옛 셈 `pgrep -fil 'godot\|boko'`는 명령줄 전체를 봐서 작업 셸까지 셌다(M4 1~2, 실제 0 — NOTES_D) | PASS | `tests/performance/launcher/run_bench.sh`(`count_godot` = `ps -A -o comm=`의 실행 파일 이름(경로 끝)이 godot*·boko* — 대소문자 무시, `process_count_method: executable_name`) · `run_bench.ps1`(원래 프로세스 이름 기준 — 필드만 같게) |
| 자기 suite 예상 밖 ERROR | 셸을 띄우는 suite = `after_test`에서 `MemoryLogSink.unconsumed_errors()` 0(SELF-13 견본 — `test_perf_overlay.gd`). 하위 프로세스로 도구·실행기를 돌리는 suite = 출력에 예상 밖 오류 줄 0: `tests/performance/test_bench_runner_smoke.gd`(BENCH-00·01·02 대리·거부에도 `ERROR:` — 전에는 허브 실행만) · `test_scene_perf_check.gd`·`test_asset_check.gd`(CLI `ERROR:`) · `test_summarize_bench.gd`(`Traceback`) · `test_bench_launcher.gd`(`unbound variable`·`syntax error`·`command not found`·`integer expression expected`·`Traceback`·`ERROR:` — bash 3.2 함정) · `tests/ui/test_perf_windowed.gd`(`ERROR:`·`SCRIPT ERROR`). perf 코드(PerfSampler·QualityPresets·GodotPerfSource·오버레이·실행기)는 BokoLog를 쓰지 않는다(grep 0) — 엔진 `push_error`는 GdUnit `report/godot/push_error=true`가 이미 실패로 센다 | 변이: 대리 장면 만들기 앞에 `push_error("MUTATION …")`(실행은 COMPLETED) + **옛** 연기 시험 → `Overall Summary: 3 test cases \| 0 errors \| 0 failures`(놓침) | 같은 변이 + 새 시험 → `3 test cases \| 0 errors \| 3 failures` — "ERROR: MUTATION unexpected error in standin build". 되돌림. 자기 suite 전부 23/23 PASS | 시험 6파일 |

## 정본과 다르게 한 곳 · 보충

- **N-FX2-01 GPU 사용률 샘플러 불량 문턱(B-02)** — PERFORMANCE_PLAN §1.2 `gpu_util_pct` 행은 "시스템 전체 값은 MC-1·MC-2 아래에서만 의미"까지만
  정한다. 샘플러가 값을 못 읽고 0을 내는 경우(M4 `ioreg … | head -n 1` — 1,248 FPS 여유 측정에서 29표본 중 28개 0)를 가르는 규칙이 없어
  `summarize_bench.py`가 **측정 창 표본의 0 비율 > 25 % 또는 3번 이상 연속 0 = "미측정(샘플러 0)"**으로 정했다(M4 86실행 실측: 정상 실행 0 비율
  0~14 %·연속 최대 2, 불량 48~97 %·연속 3~28). 추정 문턱이다 — Windows(프로세스별 3D 엔진 값)는 실측 뒤 조정. 정본 문구는 아래 R-2.
- **N-FX2-02 `App.boot` 셋째 인수(B-04 · E-6)** — ARCHITECTURE §4.1 "App 공개 보조" `boot(main: Node, services: AppServices = null)`에
  `profile: StringName = &""`를 더했다(services를 줄 때만 쓰임 — 셸 프로필, 기본 test). 제품 경로는 그대로(빌드 프로필). 또 App이 셸
  InputManager의 `debug_reactions`를 **프로필로 정한다**(오버레이가 붙는 debug·dev_scene·bench = 켬, release·test = 끔) — 전에는 test 프로필
  셸에서 InputManager 기본값(`OS.is_debug_build()`)이 남아 시험 실행에서 F3 반응이 켜져 있었다. 정본 문구 R-1.
- **N-FX2-03 결과 `build`의 새 칸(B-08)** — PERFORMANCE_PLAN §7.2 `build`에 `source`("args" | "build_info.json" | "none")·`pck_sha256`을 더했고,
  모를 때 `git_commit: "unknown"`·`git_dirty: null`(정본 견본은 bool만)로 적는다. 정본 문구 R-4.
- **N-FX2-04 측정 조건 기다림의 구체 값(E-7)** — PERFORMANCE_PLAN §3.1은 MC-2 "기다렸다 재확인(최대 5분)"만 정한다. 런처는 MC-1도 같은 5분
  동안 기다린 뒤 "측정 시작 안 함"(SKIPPED)으로 하고, 다시 보는 간격은 10 s, Windows MC-2는 매번 10 s 평균을 다시 잰다(한 번 확인 ≈ 10 s).
  load average를 못 읽으면 -1로 적고 통과로 치지 않는다. 런처 `--plan full`·`run_bench.ps1` 기본 계획에 BENCH-00을 5회로 넣었다(전에는 1회 —
  §3.2 "설정당 5회"에 못 미침, 측정 시간 약 +4분).
- **N-FX2-05 측정 행렬의 여유 측정 배율(B-09 — 실측으로 찾음)** — 실제 실행기 끝까지(에디터 바이너리 + `run_bench.sh` + summarize) 한 번 돌려
  보니 low 품질은 `scaling_3d_scale` 0.75를 스스로 적용한다(§6 표) → 배율을 명시하지 않은 허브 여유 측정은 0.75로 재진다. PT-06 ② 스윕의
  기준점 1.0이 되도록 `run_matrix.sh`는 허브 여유 측정에 `--render-scale 1.0`을 **명시**한다(첫 M4 측정 기록의 "허브 품질 3(배율 1.0)"과 같게).
  `run_bench.sh --plan full`·`run_bench.ps1`의 허브 여유 측정 3회는 품질 기본 배율 그대로다(스윕 없음 — 표의 "배율 0.75" 표시로 드러남).

## 정본 변경 요청 (문서 · 절 · 전 → 후)

| # | 문서 · 절 | 전 | 후 | 이유 |
|---|---|---|---|---|
| R-1 | ARCHITECTURE §4.1 "App 공개 보조"(398행) 첫 항목 | "`boot(main: Node, services: AppServices = null)` — `services`를 주면(테스트 `TestServices`) 조립을 건너뛴다, 두 번째 호출은 무시 + WARN" | "`boot(main: Node, services: AppServices = null, profile: StringName = &\"\")` — `services`를 주면(테스트 `TestServices`) 조립을 건너뛴다(셸 프로필 = `profile`, 기본 `test` — 시험이 release·debug·bench 셸 조립을 볼 때만 준다; 제품 경로는 빌드 프로필), 두 번째 호출은 무시 + WARN. **성능 오버레이(PerfOverlay)와 셸 InputManager `debug_reactions`는 셸 프로필이 debug·dev_scene·bench일 때만** — release·test는 오버레이 없음·디버그 키 반응 끔(PB-T09, Queen E-6)" | B-04·E-6 |
| R-2 | PERFORMANCE_PLAN §1.2 `gpu_util_pct` 행 끝 | "… 시스템 전체 값은 MC-1(다른 Godot 0)·MC-2(부하 통제) 아래에서만 의미가 있다" | "… 시스템 전체 값은 MC-1(다른 Godot 0)·MC-2(부하 통제) 아래에서만 의미가 있다(그 밖 실행은 요약에서 "미측정"). **샘플러가 0을 내면 값이 아니다**: 측정 창 표본의 0이 25 % 넘거나 3번 이상 연속이면 그 실행은 "미측정(샘플러 0)"(문턱은 M4 첫 측정 실측 — 추정), 한 설정의 실행 중 하나라도 무효면 그 설정 칸은 "미측정"" | B-02·N-FX2-01 |
| R-3 | PERFORMANCE_PLAN §5.5 표 아래(검사 도구 줄) — 또는 TEST_PLAN PB-T03 행 | (바이너리 씬에 대한 말 없음) | "C4 `scene_perf_check`는 글 형식(`.tscn`·`.tres`·`.gdshader`·`.gd`)만 읽는다. 바이너리 `.scn`·`.res`는 내용을 볼 수 없어 **모듈 안이면 위반**(`BINARY_SCENE_UNCHECKED` — 텍스트로 저장), Core면 경고. `.gd`는 리터럴 true로 켜는 대입·세터(`set_ssao_enabled(true)`·`set_shadow(true)`)·이름 쓰기(`set("…", true)`)와 금지 노드 `.new()`·`ClassDB.instantiate("…")`를 본다 — 식으로 만든 값은 PB-T04·T06이 실행 결과로 본다" (+ MODULE_SYSTEM §3.1 표 `scenes/` 행 비고에 "바이너리는 C4 성능 검사 위반 — 텍스트 권장이 아니라 필수"를 Q-FX2-2 결정에 따라) | B-07 |
| R-4 | PERFORMANCE_PLAN §7.2 JSON 견본 `build` 줄 + 아래 글머리 | `"build": { "core_version": "0.1.0", "git_commit": "abc1234", "git_dirty": false, …` | `"build": { "core_version": "0.1.0", "git_commit": "abc1234", "git_dirty": false, "source": "build_info.json", "pck_sha256": "…", …` + 글머리 "빌드 출처는 실행기가 정한다: `--build-commit`·`--build-dirty` 인수(source `args`) > 실행 파일 옆 `build_info.json`(벤치 빌드 — 빌드 스크립트가 커밋·dirty·파일별 SHA-256을 쓴다, source `build_info.json`) > 모름(source `none`, `git_commit: "unknown"`, `git_dirty: null` — false로 적지 않는다). macOS 로컬 벤치 빌드도 build_info.json을 쓴다(MC-6)" | B-08 |
| R-5 | PERFORMANCE_PLAN §2.3 코드 블록 1)·5) 사이 + §3.1 표 MC-1·MC-2 "어기면" 칸 | 1) "측정 조건 기록: uptime(1분 load), 실행 중인 godot/BoKo 프로세스 수, …" · MC-1 "측정 시작 안 함" · MC-2 "기다렸다 재확인(최대 5분), 그래도 높으면 결과에 '부하 통제 실패' 표시 → 판정 무효" | 1) "측정 조건 확인·기록: 1분 load(Windows 10 s 평균 CPU), 다른 Godot·BoKo **실행 파일** 수(실행 파일 이름 — 명령줄 아님), 전원 … → MC-1·MC-2가 맞을 때까지 10 s마다 다시 보며 최대 5분 기다림 → conditions.json(`mc1_ok`·`load_control_failed`·`mc_waited_s`)" · MC-1 "5분까지 기다린 뒤에도 있으면 측정 시작 안 함(결과 SKIPPED)" · MC-2 그대로 + "(`conditions.json load_control_failed: true` — 요약 도구가 설정별로 센다)" · 측정 행렬 = `tests/performance/launcher/run_matrix.sh`(§3.2·§1.2·PT-06 반복 수 그대로) | B-10·E-7·N-D13·B-09 |

## Queen 결정 요청

- **Q-FX2-1 (B-05 — 코드 변경 필요, FX2-1 소유 `quality_presets.gd`)**: 그림자 지도 크기 적용을 시험이 기록할 수 있게 `QualityPresets`에
  주입 가능한 적용 지점(예: `static var shadow_atlas_setter: Callable = RenderingServer.directional_shadow_atlas_set_size` 대신 `apply(…, hooks := {})`
  인수 — static var 금지 규칙이 presentation에도 걸리면 인수 쪽)을 둘지. 지금은 PB-T06이 소스 구조(apply 본문의 호출·인수)로 판별한다 —
  FX2-1이 V-1에서 그 줄을 바꾸면 이 시험이 같이 봐야 한다(지역 변수로 받는 꼴은 이미 허용).

- **Q-FX2-2 (B-07 — 모듈 바이너리 씬)**: C4 `scene_perf_check`가 **모듈 안** `.scn`·`.res`를 위반(`BINARY_SCENE_UNCHECKED` — 글로 읽을 수 없어
  §5.5 "모듈 씬 모두" 검사를 증명할 수 없다)으로, 모듈 밖(Core)은 경고로 센다(검토 B-07 권고 그대로). MODULE_SYSTEM §3.1 표는 builtin 모듈
  `scenes/`·`assets/`에 바이너리를 **허용**하고 §3.6.2 ④는 "가능하면 텍스트(권장)"다 → C4가 사실상 builtin 모듈에 텍스트를 요구한다. 유지(정본
  R-3으로 명시) / 경고로 낮춤(상수 하나 — `MODULES_ROOT` 분기) 중 결정. 지금 저장소의 바이너리 씬·리소스는 0개라 영향 없음.

- **Q-FX2-3 (B-06 — 게이트에서 성능 suite)**: 벤치 실행기·벤치 허브는 이제 W1(`--windowed` 게이트)에서 실제 창으로 한 번 돈다
  (`tests/ui/test_perf_windowed.gd` — 새 파일. 지시 §2 소유 칸의 `tests/ui/`는 FX2-1 "탐험 파일"뿐이라 탐험과 겹치지 않는 새 성능 파일로 두었다).
  headless `tests/performance` 연기 시험(BENCH-00·01·02 대리·허브 — `test_bench_runner_smoke.gd`)은 여전히 C6 기본 묶음 밖이다
  (`tools/ci/run_tests.sh` 기본 `--add` 네 폴더 — Queen 소유). C6에 `res://tests/performance`를 더할지(+ 약 10 s) 결정 요청. 판정 규칙·SELF는 바꾸지 않았다.

## 실행 기록

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh`(기준선, `3c7f7fe`) | `CI_VERDICT RESULT: PASS failed_checks=0` — run `20261204T212422Z-3c7f7fe-0ubj` |
| `tools/ci/run_ci.sh`(`7cf194d`) | `CI_VERDICT RESULT: PASS failed_checks=0` — run `20261204T220625Z-7cf194d-6ei7`, C6 testcase 543(V6 xml=543 static=543), V7 0 hits, L1 `LAYER_CHECK RESULT: PASS violations=0 files=309`, T1 `SCENE_PERF_CHECK RESULT: PASS violations=0 files=195 warnings=0` · `ASSET_CHECK RESULT: PASS violations=0 files=18 textures=0 meshes=0 warnings=0` |
| `tools/ci/run_ci.sh --phase 2 --windowed`(깨끗한 커밋 `5b4f8d2`) | `CI_VERDICT RESULT: PASS failed_checks=0` — run `20261204T220941Z-5b4f8d2-2284`, C6 543 · **W1 testcases=8**(전 6 + `test_perf_windowed.gd` 2) · R1 required=127 missing=0 · R3 not_executed=0 failed=0 · T1 PASS · G1 dirty=False phase=2 |
| `python3 -I tools/ci/judge_ci.py --selftest` | `CI_SELFTEST RESULT: PASS cases=37 mismatches=0` |
| 자기 suite 묶음(`tests/unit/tools/test_{bench_launcher,summarize_bench,scene_perf_check,asset_check}.gd` · `tests/unit/presentation/perf` · `tests/performance`) | `Overall Summary: 23 test cases \| 0 errors \| 0 failures` |
| W1 `tests/ui/test_perf_windowed.gd`(창 모드 단독) | `2 test cases \| 0 errors \| 0 failures` |
| 셸·입력(`tests/unit/presentation/perf`·`tests/integration/app`·`tests/unit/presentation/input`) | `33 test cases \| 0 errors \| 0 failures` |
| 실제 끝까지(에디터 바이너리 창 모드 + `run_bench.sh --project …` 허브 4 s + summarize) | COMPLETED, 요약 "측정 품질 점검"이 MC-2 부하 통제 실패(load 11.27 — 다른 작업 중)·반복 수 미달 1/5·GPU 대체 지표 미측정·코어 10(결과 device.threads)·빌드 `source=args`(런처가 --project git에서 읽음)를 그대로 적음. 여기서 N-FX2-05(low 배율 0.75)를 찾음 |

### 검토자 변이 다시 넣기(지시 — 이번엔 실패해야)

| 변이 | 이전 라운드(검토 B 기록) | 이번 |
|---|---|---|
| M1 App이 프로필 무시하고 오버레이 붙임(`_attach_debug_overlay(main, &"debug" …)` — 컴파일 경고 없이 같은 뜻) · perf + integration/app | `22 test cases \| 0 errors \| 0 failures` | `22 test cases \| 0 errors \| 10 failures` — "release profile got an overlay" |
| M2 그림자 지도 크기 적용 삭제(`directional_shadow_atlas_set_size(…)` → `pass`) · perf | `6 test cases \| 0 failures` | `6 test cases \| 0 errors \| 1 failures` — "apply() does not call RenderingServer.directional_shadow_atlas_set_size" |
| M3 GPU 타이머 자리에서 CPU 타이머 읽기 · perf + integration/explore + performance(headless) | `13 test cases \| 0 failures` | `14 test cases \| 0 errors \| 2 failures`(새 C6 시험) · W1 `2 test cases \| 0 errors \| 17 failures` |
| (추가) `debug_reactions = true` 고정 | — | `6 test cases \| 0 errors \| 4 failures` |
| (추가) 대리 장면에 `push_error` | 옛 연기 시험 `3 \| 0 failures` | `3 test cases \| 0 errors \| 3 failures` |

변이는 모두 `build/scratch/fx2/mutate.sh`(백업 → 적용 → suite → 복원, `cmp`로 복원 확인)로 했고 끝난 뒤 작업 트리 깨끗.

## Mock 사용 목록

- PB-T09 App 조립 경로: **TestServices**(FakeClock·FakePlatform(release = debug_build false / bench = 기능 태그 bench)·InMemorySaveStorage·MemoryLogSink) — main.tscn·App.boot·SceneManager·UIManager·InputManager·PerfOverlay·PerfSampler는 실물. PB-T09 행 목록 부분은 그대로 FakePerfSource.
- 런처·행렬 시험: **가짜 벤치 실행 파일**(시험 안 bash — 인수 기록 + 결과 파일 하나) · 프로세스 목록·load average **주입**(`--process-list-file`·`--load-override` — 시험 전용 인수). 실제 `ps` 경로는 `--check-conditions` 한 번(이 시험의 Godot 자신 ≥ 1).
- summarize 시험: 런처 모양 견본 세션(손으로 정한 숫자 — 시험이 user://test/에 만든다).
- GodotPerfSource·W1 벤치 실행기·PB-T06/T04·정적 검사: 대역 없음(실물).

## 못 한 것 · 전제 없음

- **`run_bench.ps1`는 실행해 보지 못했다**(이 Mac에 PowerShell 없음). PS 5.1 문법을 사람이 다시 읽고 괄호·중괄호·대괄호·따옴표 균형만 기계로 봤다(156/156 · 112/112 · 63/63).
  같은 논리(조건 기다림·SKIPPED·`load_control_failed`·빌드 출처·plan.json·BENCH-00 × 5)를 `run_bench.sh`에 넣고 시험했다 — 첫 Windows 실행이 ps1의 첫 시험이다.
  Windows zip(`BoKo_bench_windows_1a44d25.zip`)은 옛 도구라 **다시 만들어야 한다**(HOWTO 개발자 칸 — 템플릿 내려받기 1.2 GB가 이 worktree에 없어 만들지 않았다).
- macOS `ioreg … "Device Utilization %"`가 1,248 FPS에서 0을 내는 원인은 찾지 못했다(B-02는 요약에서 무효로 거르는 것까지). 다시 측정에서 또 무효면 샘플러 교체(예: `powermetrics` — 관리자 권한 필요)를 P7에 검토.
- W1 `gpu_timer_supported` 비교는 같은 기기에서 엔진 GPU 타이머를 20프레임 직접 읽은 결과와 맞춘다 — GPU 타이머가 간헐적으로만 값을 주는 기기(Windows·Linux — P8)에서는 흔들릴 수 있다.
- 측정 보고서 `P2_M4_2026-11-30.md`·`budgets.json`·`quality_presets.gd`·`tools/ci/**`는 고치지 않았다(지시).

