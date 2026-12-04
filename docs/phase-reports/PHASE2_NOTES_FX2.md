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
| B-04 · E-6 | `tests/unit/presentation/perf/test_perf_overlay.gd:test_perf_overlay_lists_cpu_gpu`(**PB-T09 태그 시험 안**) — 실제 셸(main.tscn + Autoload `App.boot`)을 release·test 프로필로 부팅 → `App.get_debug_overlay() == null` · DebugRoot에 PerfOverlay 0 · `InputManager.debug_reactions == false` · `accepts(&"debug_overlay") == false` · 허브 args에 `perf_sampler` 없음, 대조군 bench 프로필 = 오버레이 1(DebugRoot·숨김)·반응 켜짐·표본기 넘김. `after_test` = 셸 `mem_log.unconsumed_errors()` 0(DT-12) | `Invalid call to function 'boot (via call)' … Expected 2 argument(s)`(셸 프로필을 App 조립에 넘길 길이 없음 — test 프로필 셸은 InputManager 기본값 `OS.is_debug_build()` = true라 디버그 키 반응이 켜져 있었다) | 6/6(perf) · 셸·입력 포함 33/33 PASS. **검토자 변이 M1 다시 넣음**(`_attach_debug_overlay(main, &"debug" …)` — 프로필 무시): `Overall Summary: 22 test cases \| 0 errors \| 10 failures` — "release profile got an overlay"(이전 라운드 검토: 22 cases 0 failures). 추가 변이 `debug_reactions = true` 고정: `4 failures` — "release profile reacts to debug keys". 모두 되돌림 | `presentation/app/app.gd`(`boot(main, services, profile = &"")` — services를 주면 셸 프로필 = 인수(기본 test), `_attach_debug_overlay`가 `input.debug_reactions = overlay != null`로 프로필마다 정함 — release·test 끔) · N-FX2-02 |
| B-05 | `tests/unit/presentation/perf/test_quality_presets.gd:test_quality_presets_apply`(**PB-T06 태그 시험 안**, 테스트만 — 지시 §2) — ① 표 값 `shadow_map_size` medium 2048 · high 4096을 문서 값과 대조 ② `apply()` 본문(주석 뺀 코드)이 `RenderingServer.directional_shadow_atlas_set_size(…)`에 표 값(직접 또는 그 값을 담은 지역 변수)을 넘기는지 소스로 확인 + 검사 함수 자체의 판별력(호출 삭제·고정 숫자·주석 처리 = 문제, 정상 두 꼴 = 통과) | 검토 변이 M2(적용 호출 → `pass`, 보고 줄은 그대로)가 이전 라운드에서 `6 test cases \| 0 failures`로 살아남음(검토 기록) — 엔진에 아틀라스 크기를 읽는 함수가 없다(Godot 4.7.2 `ClassDB` 실측: `directional_shadow_atlas_set_size`만) | 2/2 PASS. **검토자 변이 M2 다시 넣음**: `Overall Summary: 6 test cases \| 0 errors \| 1 failures` — "apply() does not call RenderingServer.directional_shadow_atlas_set_size". 되돌림 | 시험 파일만. 주입 가능한 적용 지점(코드 변경)은 Q-FX2-1 |
| B-07 | `tests/unit/tools/test_scene_perf_check.gd:test_no_forbidden_post_processing`(PB-T03 — 견본 위반 목록 정확 일치 + 경고 목록 + CLI 표식) · `:test_scene_text_rules_edges`(세터·set()·ClassDB 꼴, false·식 값 통과) · `test_quality_presets.gd:test_shadow_policy`(PB-T04 — `set_shadow(true)`) · `tests/unit/tools/test_asset_check.gd:test_texture_sizes_within_budget`(PB-T02 — `.res`·`.scn` 경고). 견본: `tests/fixtures/scene_perf_check/bad/presentation/procedural/heavy_builder.gd` 22~27행(세터 5꼴 + ClassDB) · `bad/modules/demo_isle/scenes/hub_baked.scn` · `bad/presentation/explore/sky_env.res` · `ok/…/light_builder.gd`(통과 꼴 7줄) · `tests/fixtures/asset_check/bad/{assets/models/rock_baked.res, modules/demo_isle/scenes/hub_baked.scn}` | asset_check `but was '[ASSET_WARNING assets/models/legacy_rock.fbx …]'`(.res·.scn 경고 없음 — 머리 주석은 ".res는 경고"라 적음) · PB-T04 `heavy_builder.gd:25 … shadow_enabled = true (set_shadow)` 없음(세터 못 잡음) · PB-T03 `Too many arguments for "format_violation()"`(경고 출력 길 없음 — 바이너리는 files에도 안 셈) | 6/6 PASS. 검토 탐침 5꼴(`set_ssao_enabled(true)`·`set("sdfgi_enabled", true)`·`set_shadow(true)`·`ClassDB.instantiate("ReflectionProbe")`·대입)이 모두 잡힘(전: 대입 1건만). CLI 표식 `SCENE_PERF_CHECK RESULT: FAIL violations=40 files=8 warnings=1` · `ASSET_CHECK RESULT: FAIL violations=17 files=16 textures=8 meshes=5 warnings=3`. 실제 프로젝트 위반 0(바이너리 씬·리소스 0개) | `tools/development/scene_perf_check.gd`(`.scn`·`.res` = 대상 — 모듈 안 = 위반 `BINARY_SCENE_UNCHECKED`, 밖 = 경고 · `SCENE_PERF_WARNING` 줄 + 표식 `warnings=<w>` · `.gd` 세터·이름 쓰기·`ClassDB.instantiate` 규칙 · 머리 주석 한계 줄), `tools/development/asset_check.gd`(`UNPARSED_MODEL_EXTS` + res·scn, 머리 주석 = 실제 동작). Q-FX2-2 |
| B-02 | 같은 파일 `test_gpu_util_that_is_zero_or_unconditioned_is_unmeasured`(29표본 중 28개 0 · 시스템 전체 값 + MC-2 실패 · 0 하나 섞인 정상) | `Invalid access to property or key 'checks'`(옛 도구는 0을 값으로 평균 — 무효 판단 없음) | 0이 25 % 넘거나 3번 넘게 연속 = "미측정(샘플러 0 …)", 시스템 전체(scope system) 값은 MC-1·MC-2 통과 실행만, 설정 안 하나라도 무효면 그 설정 "미측정(무효 k/n …)", 세션 `checks.gpu_util.verdict` = 측정/일부 측정/**미측정** | 같은 도구(`gpu_util_of`, 문턱 `GPU_ZERO_SHARE_MAX`·`GPU_ZERO_RUN_MAX` — N-FX2-01) |

## 정본과 다르게 한 곳 · 보충

- **N-FX2-01 GPU 사용률 샘플러 불량 문턱(B-02)** — PERFORMANCE_PLAN §1.2 `gpu_util_pct` 행은 "시스템 전체 값은 MC-1·MC-2 아래에서만 의미"까지만
  정한다. 샘플러가 값을 못 읽고 0을 내는 경우(M4 `ioreg … | head -n 1` — 1,248 FPS 여유 측정에서 29표본 중 28개 0)를 가르는 규칙이 없어
  `summarize_bench.py`가 **측정 창 표본의 0 비율 > 25 % 또는 3번 이상 연속 0 = "미측정(샘플러 0)"**으로 정했다(M4 86실행 실측: 정상 실행 0 비율
  0~14 %·연속 최대 2, 불량 48~97 %·연속 3~28). 추정 문턱이다 — Windows(프로세스별 3D 엔진 값)는 실측 뒤 조정. 정본 문구는 아래 R-2.
- **N-FX2-02 `App.boot` 셋째 인수(B-04 · E-6)** — ARCHITECTURE §4.1 "App 공개 보조" `boot(main: Node, services: AppServices = null)`에
  `profile: StringName = &""`를 더했다(services를 줄 때만 쓰임 — 셸 프로필, 기본 test). 제품 경로는 그대로(빌드 프로필). 또 App이 셸
  InputManager의 `debug_reactions`를 **프로필로 정한다**(오버레이가 붙는 debug·dev_scene·bench = 켬, release·test = 끔) — 전에는 test 프로필
  셸에서 InputManager 기본값(`OS.is_debug_build()`)이 남아 시험 실행에서 F3 반응이 켜져 있었다. 정본 문구 R-1.

## 정본 변경 요청 (문서 · 절 · 전 → 후)

| # | 문서 · 절 | 전 | 후 | 이유 |
|---|---|---|---|---|
| R-1 | ARCHITECTURE §4.1 "App 공개 보조"(398행) 첫 항목 | "`boot(main: Node, services: AppServices = null)` — `services`를 주면(테스트 `TestServices`) 조립을 건너뛴다, 두 번째 호출은 무시 + WARN" | "`boot(main: Node, services: AppServices = null, profile: StringName = &\"\")` — `services`를 주면(테스트 `TestServices`) 조립을 건너뛴다(셸 프로필 = `profile`, 기본 `test` — 시험이 release·debug·bench 셸 조립을 볼 때만 준다; 제품 경로는 빌드 프로필), 두 번째 호출은 무시 + WARN. **성능 오버레이(PerfOverlay)와 셸 InputManager `debug_reactions`는 셸 프로필이 debug·dev_scene·bench일 때만** — release·test는 오버레이 없음·디버그 키 반응 끔(PB-T09, Queen E-6)" | B-04·E-6 |
| R-3 | PERFORMANCE_PLAN §5.5 표 아래(검사 도구 줄) — 또는 TEST_PLAN PB-T03 행 | (바이너리 씬에 대한 말 없음) | "C4 `scene_perf_check`는 글 형식(`.tscn`·`.tres`·`.gdshader`·`.gd`)만 읽는다. 바이너리 `.scn`·`.res`는 내용을 볼 수 없어 **모듈 안이면 위반**(`BINARY_SCENE_UNCHECKED` — 텍스트로 저장), Core면 경고. `.gd`는 리터럴 true로 켜는 대입·세터(`set_ssao_enabled(true)`·`set_shadow(true)`)·이름 쓰기(`set("…", true)`)와 금지 노드 `.new()`·`ClassDB.instantiate("…")`를 본다 — 식으로 만든 값은 PB-T04·T06이 실행 결과로 본다" (+ MODULE_SYSTEM §3.1 표 `scenes/` 행 비고에 "바이너리는 C4 성능 검사 위반 — 텍스트 권장이 아니라 필수"를 Q-FX2-2 결정에 따라) | B-07 |
| R-2 | PERFORMANCE_PLAN §1.2 `gpu_util_pct` 행 끝 | "… 시스템 전체 값은 MC-1(다른 Godot 0)·MC-2(부하 통제) 아래에서만 의미가 있다" | "… 시스템 전체 값은 MC-1(다른 Godot 0)·MC-2(부하 통제) 아래에서만 의미가 있다(그 밖 실행은 요약에서 "미측정"). **샘플러가 0을 내면 값이 아니다**: 측정 창 표본의 0이 25 % 넘거나 3번 이상 연속이면 그 실행은 "미측정(샘플러 0)"(문턱은 M4 첫 측정 실측 — 추정), 한 설정의 실행 중 하나라도 무효면 그 설정 칸은 "미측정"" | B-02·N-FX2-01 |

## Queen 결정 요청

- **Q-FX2-2 (B-07 — 모듈 바이너리 씬)**: C4 `scene_perf_check`가 **모듈 안** `.scn`·`.res`를 위반(`BINARY_SCENE_UNCHECKED` — 글로 읽을 수 없어
  §5.5 "모듈 씬 모두" 검사를 증명할 수 없다)으로, 모듈 밖(Core)은 경고로 센다(검토 B-07 권고 그대로). MODULE_SYSTEM §3.1 표는 builtin 모듈
  `scenes/`·`assets/`에 바이너리를 **허용**하고 §3.6.2 ④는 "가능하면 텍스트(권장)"다 → C4가 사실상 builtin 모듈에 텍스트를 요구한다. 유지(정본
  R-3으로 명시) / 경고로 낮춤(상수 하나 — `MODULES_ROOT` 분기) 중 결정. 지금 저장소의 바이너리 씬·리소스는 0개라 영향 없음.

- **Q-FX2-1 (B-05 — 코드 변경 필요, FX2-1 소유 `quality_presets.gd`)**: 그림자 지도 크기 적용을 시험이 기록할 수 있게 `QualityPresets`에
  주입 가능한 적용 지점(예: `static var shadow_atlas_setter: Callable = RenderingServer.directional_shadow_atlas_set_size` 대신 `apply(…, hooks := {})`
  인수 — static var 금지 규칙이 presentation에도 걸리면 인수 쪽)을 둘지. 지금은 PB-T06이 소스 구조(apply 본문의 호출·인수)로 판별한다 —
  FX2-1이 V-1에서 그 줄을 바꾸면 이 시험이 같이 봐야 한다(지역 변수로 받는 꼴은 이미 허용).

## 실행 기록
