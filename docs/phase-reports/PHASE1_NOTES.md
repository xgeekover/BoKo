# Phase 1 작업 메모 — P1-A 뼈대·CI (작업자 메모, 정본 아님)

> 이 파일은 P1-A가 단계마다 진행 상황과 "정본과 다르게 한 곳"을 적는 작업 메모다. 설계 정본(docs/**의 ARCHITECTURE·DATA_MODEL·TEST_PLAN·ADR)은 고치지 않았다.
> 형식: `N-xx` = 정본과 다름 / 보충 — "정본 §… — 무엇 — 이유 — 제안".

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 정본 읽기 | 완료 | PHASE1_PLAN, BRIEF §8, ARCHITECTURE §2~§5·§10·§12·§13.0, DATA_MODEL §1·§2·§10·§14, TEST_PLAN §1·§3.10~3.12·§4·§5, ADR 0001·0002·0003·0021·0023·0025·0026·0028, TECH_SPIKE_REPORT §2·§5·§8·§11 |
| 1. GdUnit4 6.2.3 내려받기 | 완료 | 공식 태그 zip 474,730 B, SHA-256 `8fb1a298…228bb` = TECH_SPIKE_REPORT §5.2 값과 일치 |
| 2. project.godot · 디렉터리 · .gitattributes · .gdignore | 완료 | InputMap은 스크래치 생성 스크립트로 직렬화(엔진이 쓴 형식) 후 고정값 줄 4개를 손으로 더함 |
| 3. domain/common · 포트 · 스텁 | 완료(1차) | 첫 `--import` + `check_scripts.gd` = `CHECK files=70 errors=0` |
| 4. CI 도구 | 완료 | to · g · pre_import_check.py · check_scripts.gd · layer_check.gd(+core·rules·globals) · check_layers.sh · check_brand.sh · extract_planned_tests.py · check_modules.sh · run_tests.sh · check_solvability.py · check_required_tests.py · judge_ci.py(+--selftest) · ci_pipeline.py · run_ci.sh · selftest_live.py/.sh |
| 5. 테스트 · 실행 확인 | 완료 | `run_ci.sh` PASS(108 testcases, 태그 ID 62개 실행·통과) · SELF 실제 실행 16/16 일치 · 기록 재생 16/16 · 창 모드 짧은 실행 exit 0 |

## 정본과 다르게 한 곳 / 보충 (Queen 검토 요청)

- **N-01 check_scripts.gd 자기 자신 재로드 금지** — ADR-0002 §2 "모든 .gd 로드" — 실행 중인 `check_scripts.gd`를 `CACHE_MODE_IGNORE`로 다시 로드하면 Godot 4.7.2가 `Internal script error! Opcode: 31` 뒤 끝나지 않는다(P1-A 실측). 자기 자신은 로드를 건너뛰되 `files=N`에는 센다(V10 바깥 계수와 일치). (스파이크 사본도 자기 경로를 목록에서 뺐지만 그러면 V10 계수가 1 어긋난다.)

- **N-02 project.godot 기본값 줄을 손으로 적음** — §12.1 "고정" — `ProjectSettings.save()`는 기본값과 같은 설정을 쓰지 않는다. 그래서 `debug/file_logging/enable_file_logging=false`(PS-T15가 텍스트로 요구)·`display/window/dpi/allow_hidpi=true`·`rendering/gl_compatibility/driver.macos="opengl3"`·`gdunit4/settings/test/flaky_check_enable=false`를 생성 뒤 손으로 넣었다. 에디터가 다시 저장하면 이 줄이 빠질 수 있다 → PS-T02·T03·T13·T15 텍스트 검사가 잡는다. 제안: 에디터로 project.godot을 저장한 뒤에는 CI를 꼭 돌린다(개발 규칙).
- **N-03 Result·BokoError 편의 함수 추가(더하기만)** — §5.1 `static func failure(p_error: BokoError)`인데 §5.14 주석은 `Result.failure(&"not_implemented")`처럼 StringName을 넘기는 줄임 표기를 쓴다(정적 타입에서 파싱 오류). 시그니처는 그대로 두고 `Result.failure_code(code, message="", user_key="", args={})`·`Result.add_warning()`·`has_error_code()`·`to_dict()`, `BokoError.with_cause()`·`to_dict()`를 더했다. 제안: §5.1에 이 보조 함수를 적거나 줄임 표기를 `failure_code`로 바꾼다.
- **N-04 SemVer 숫자 마디 18자리 상한** — DATA_MODEL §1.3 정규식은 길이 상한이 없다. int64를 넘는 마디는 형식 오류(null)로 본다.
- **N-05 §13.0 밖의 시그니처 골격(병렬 작업용)** — §13.0은 P3·P4 타입 스텁만 적었지만, 단계 1의 B·C·D가 서로의 클래스를 시그니처에 쓴다(SaveManager→EventManager, SettingsService→LocalizationManager, GameManager·StageManager·WorldManager→SaveManager, LocalizationManager→ModuleRecord, EventManager→ProgressChange·ModuleLoadReport …). 골격이 없으면 각 worktree가 파싱되지 않는다. 그래서 **본문 = not_implemented·빈 값**인 골격을 두었다(소유 = 구현 작업자, 첫 편집 때 이어받음): EventManager·LocalizationManager(P1-C), SaveManager·SaveLoadResult·SaveData·ProgressView(P1-B), ModuleLoadReport·ModuleManifest·WorldDefinition(P1-D), 포트 시그니처에 나오는 domain 타입 Command·SenseResult·CommandOutcome·GoalStatus·BoardSnapshot·SimulationEvent·FailureInfo·ValidationIssue·UnlockCondition(P3·P4). 값 객체는 필드까지 실제(AppConfig·ProgressChange·AttemptInfo·WorldCard·UnlockStatus·RegisteredWorld·ModuleIssue·ModuleRecord 필드·SaveLoadResult). `BokoLog`(application/common)는 최소 실제 구현(수준 필터·싱크 분배·엔진 오류 수 Callable) — P1-C가 다듬는다. **AppServices는 만들지 않았다**(GameManager·WorldManager·StageManager·SettingsService·ModuleService까지 골격이 필요 — 조립은 P1-E). 제안: §13.0 표에 "단계 간 상호 참조 골격" 행을 더한다.
- **N-06 정본에 시그니처가 없는 스텁** — BlockRegistry는 CODING_ENGINE §2 중 BlockDefinition·PaletteItem이 필요 없는 부분만(`_init(core_version)`·`register_catalog`·`freeze`·`is_frozen`·`has_block`), MechanicRegistry·ExecutionDebugger·MissionService·ProgressionService·RewardGrant는 클래스만(공개 API = P3·P4 문서). 스텁의 쓰지 않는 인수 이름 앞에 `_`(경고 억제 — 호출 호환 같음).
- **N-07 최소 창 크기** — D-017 최소 1280×720은 Godot 4.7.2 ProjectSettings에 항목이 없다(`--doctool` 확인) → `App._ready()`에서 `get_window().min_size`로 적용(I/O 없음). P1-E가 App을 채울 때 유지해야 한다.
- **N-08 InputMap** — ADR-0026 결정 4 표 그대로 + 기본 `ui_*`의 게임패드 이벤트 제거(4.7.2에서 실제로 지운 것: ui_select·ui_left/right/up/down·ui_colorpicker_delete_preset). `program_run/step/stop/reset/hint`(F5·F6·F7·F8·F1)는 "REQ-UI-808 Could — 채택 시만 배정(OD-17)"이라 **배정하지 않았다**(PS-T14가 없음을 확인). `debug_overlay`(F3)는 모든 빌드에 배정 — "릴리스 빌드는 배정 없음"은 InputManager(P2)가 디버그·벤치 빌드에서만 반응하게 해야 한다. 이동·점프·상호작용·카메라·달리기는 물리 키(자판 배열 무관), 편집 단축키는 `command_or_control_autoremap`.
- **N-09 PS-T03 키 경로** — TEST_PLAN은 `gdunit4/test/flaky_check_enable`이라 적었으나 GdUnit4 6.2.3 실제 키는 `gdunit4/settings/test/flaky_check_enable`(`addons/gdUnit4/src/core/GdUnitSettings.gd`). 실제 키로 검사한다. 제안: TEST_PLAN §3.10 표기 정정.
- **N-10 layer_rules.json 보충 키** — §2.4 "요지" JSON을 그대로 옮기고 다음을 더했다: `format`·`note`, `forbidden_by_path_rule`(경로별 금지의 규칙 번호 R-14·R-15·R-16), `r12_forbidden`(§2.3 전 계층 금지 표), `core_layers`·`presentation_layers`, `asset_keys`(R-7 모듈 씬 공개 Core 경로). `allowed_globals.domain`의 "…§2.3 표 그대로"는 표를 펼쳐 적었다(Packed 타입도 표에 있는 7개만). 판정 세부: 같은 `OS.x`가 R-12 목록에 있으면 R-12만 보고(R-16 중복 없음) · R-11 예외의 `symbol: "load"`는 그 파일의 R-11 전부(`ResourceLoader.*` 포함) · 계층 밖 소스 파일(예: `res://assets/*.tscn`)에는 uid 규칙만 · `module_scripts` 허용 식별자(R-9)는 `module_script_rules.json`의 `allowed_identifiers`만 본다(S-4 문법 전체는 P4). 위반 줄의 symbol 값: `uid-mismatch`·`uid-unresolved`·`uid-duplicate`·`target-unknown`·`hides-native`·`duplicate:<Class>`·`path-outside-res:<lit>` 등.
- **N-11 계층 검사기 = CLI + 본체** — `layer_check.gd`(extends SceneTree, CLI)가 `layer_check_core.gd`(class_name 없음)를 상대 경로 preload로 쓴다. LC-T는 본체를 같은 프로세스에서 불러 빠르게 돈다(LC-T14·T31(나)·T32(나)만 하위 프로세스).
- **N-12 LC 견본 기대값** — 견본 하나가 다른 규칙도 걸면 그 줄도 기대 목록(`expected_<bad|ok>.txt`)에 적고, TEST_PLAN 표의 수는 "겨냥한 규칙의 줄 수"로 대조한다(`cases.json`). **정본 내부 모순 1건**: LC-T20의 통과 예 `core/domain`의 `preload("./rules/x.gd")`는 R-1로는 통과지만 §2.3 domain 허용 목록(load/preload 없음)으로 R-4 위반이다 → 테스트는 R-1 = 0만 확인한다. 같은 이유로 LC-T01·T21 domain 견본에 R-4 줄이 함께 나온다. LC-T25 표의 `core/infrastructure/log/`는 규칙 파일·§2.3의 `logging/`으로 썼다. 제안: TEST_PLAN LC-T20 통과 예를 presentation 파일로 바꾸거나 "R-1 기준"으로 명시.
- **N-13 pre_import_check 규칙 데이터** — 씬 허용 목록의 정본 데이터 `core/data/modules/module_script_rules.json`(`scene_rules`, B2·P4 값)이 아직 없다 → MODULE_SYSTEM §3.6.2a 표 값을 내장 기본값으로 쓰고 출력 첫 줄에 그 사실을 적는다. 데이터 파일이 생기면 그 파일을 읽는다.
- **N-14 run_ci.sh 기본 = `--phase 0`** — TEST_PLAN §4는 `run_ci.sh`(매 작업)와 `--phase N`(그 Phase의 요구 ID로 R 판정)을 나눈다. 기본 실행은 요구 집합이 비어 R1은 공집합이지만 R2(태그 정합)·R3(태그된 ID 실행·통과)·R4(문서 합계 = 추출 656)·R5는 언제나 판정한다. **`--phase 1`은 지금 FAIL**(정상): P1 요구 118개 중 70개(SD·IT-SL·IT-LO·LK·L10N·LG·ES-T12)는 B·C·D·E 몫이라 아직 없고, T1의 I18N_CHECK(P1-C)도 없다. 창 모드 ID(IT-SL-04·IT-LO-06 — P1)는 W1(`--windowed`)이 아직 없어 R3 "창 모드 미실행"이 된다.
- **N-15 아직 없는 도구의 판정(정본에 규칙 없음 — Queen 결정 요청)** — TEST_PLAN §4는 C5 모듈 CLI·C4 도구가 "없을 때"를 정하지 않았다. 구현: 도구별 도입 Phase 표(`judge_ci.py DUE_PHASE` — MODULE_CLI P4, I18N_CHECK P1, SCENE_PERF_CHECK·ASSET_CHECK P2)를 두고 **도입 Phase 전에만** `not_applicable`(verdict·summary에 따로 표시), 그 Phase 이상이면 같은 상황이 **fail**. M1~M7·S1은 여기에 "모듈 폴더 0개"를 더 요구한다. `check_modules.sh`는 CLI가 없으면 정본 표식 꼴 `MODULE_VALIDATOR RESULT: ERROR reason=validator_not_implemented modules=0`을 낸다. **정본 틈**: P1 게이트 REQ-PROC-115는 "M1~M7 포함 CI PASS"인데 모듈 CLI 완성은 ARCHITECTURE §13 P4~P5 산출물이다(P1 목록에 없음) → (a) P1 게이트에서 M·S1을 해당 없음으로 인정 (b) P1에 최소 CLI를 추가(그래도 M6 `checks ≥ 157`은 P1에 불가) 중 결정이 필요하다.
- **N-16 계획 ID 적용 Phase** — 문서 표에서 ID를 뽑고(R4: CE 241·MS 163·UX 11·TP 241 = 656, 문서 합계와 일치), Phase는 ① 표의 Phase 열 ② 이름 칸의 `(P4)` 표기 ③ TEST_PLAN §2 스위트 표(구현 Phase — `extract_planned_tests.py` 상수로 옮김) 순. 모드 = 이름 칸 `(창 모드)`(UX-A는 줄 전체). 조건부 = INST-T01·T02(D-018)·RW-T08(끈기 보너스) — `tests/plan_decisions.json` pending.
- **N-17 판정 세부** — V2는 C0·C0b·C1·C2·C3·C4(돈 도구)·C6 종료 코드 0. V6 정적 계수 = tests/{unit,integration,module,scenario}의 `test_*.gd`(또는 GdUnitTestSuite 상속) 파일마다 `func test_` 수 ↔ XML `package/name`별 `<testcase>` 수. V9는 판정기 자신의 로그(C9_*)를 뺀다. V10 바깥 계수 = addons/·숨김·`.gdignore` 폴더 제외(check_scripts.gd와 같은 규칙, 자기 자신 포함).
- **N-18 SELF 견본** — SELF-08·SELF-10은 문서 칸의 두 경우를 각각 실행·기록했다(08a 테스트가 아닌 파일 / 08b `-c` 없는 fail-fast, 10a 태그 삭제(`--phase 1`에서 R1 + `missing_in_source ∋ LC-T01`) / 10b 오타 `PM-T1`(R2)). SELF-05·07은 파이프라인 자기 검증 옵션 `--skip-import`(+07 `--preseed-report` 옛 XML), SELF-06은 `--c6-timeout 60`, 08b는 `--no-continue` — run.json `selftest_options`에 남는다. 기록은 재생 suite(test_ci_selftest.gd)를 뺀 사본에서 했다(재귀 방지). SELF-13은 P1-A가 둔 `tests/support/memory_log_sink.gd`(MemoryLogSink — P1-C가 이어받음, 같은 class_name 다시 만들기 금지 R-10)와 DT-12 `after_test` 단언을 쓴다.
- **N-19 진입점·Windows** — `run_ci.sh`·`selftest_live.sh`는 파이썬 오케스트레이터(`ci_pipeline.py`·`selftest_live.py`, 표준 라이브러리, `python3 -I`)를 부른다. `.ps1` 짝(run_ci·check_layers·run_tests)은 만들지 않았다(Windows 기기 = P8). `--windowed`(W1~W3)는 아직 없음(오류 종료 2).
- **N-20 export_presets.cfg** — PS-T07(P1)을 위해 6개 프리셋(릴리스 3 + 벤치 3)을 필터만 채워 만들었다. 플랫폼 옵션(번들 ID·아이콘 등)은 비움 — P8. 벤치 `exclude_filter`는 `tests/performance/*`를 남기려고 tests 하위 폴더를 하나씩 적었다.
- **N-21 DATA_MODEL §1.6 예시 모순** — asset_keys 예시는 `"kind": "material"`인데 필드 표는 `kind ∈ {mesh, rig, visual, mat, fx, sfx, music, tex}` · 키 둘째 마디와 같아야 함. AssetKeyTable은 표를 따른다(`mat`). 제안: 예시 정정.
- **N-22 R-11과 CoreDataLoader(P1-C에 미리 알림)** — §5.14.8은 CoreDataLoader가 `ResourceLoader.list_directory()`로 나열한다고 하는데, 변수 인수의 `ResourceLoader.*`는 core에서 R-11 위반이고 예외 등록은 ResourceManager·ResModuleSource·GodotModuleProbe 셋뿐이다. P1-C 구현 때 계층 검사가 FAIL을 낸다 → 예외 1줄 추가(A2 승인 — 정본 변경) 또는 다른 길 결정 필요.
- **N-23 GdUnit4 플러그인 비활성** — CLI는 플러그인을 켜지 않아도 돈다. `[editor_plugins]`를 켜면 에디터가 설정을 덧붙일 수 있어(PS-T06 Autoload 하나 규칙 등) 켜 두지 않았다 — 개발자가 에디터에서 직접 켠다.
- **N-24 엔진 실측(4.7.2)** — `ResourceLoader.get_dependencies()` 항목 꼴은 `uid://…::<빈 type>::res://…`(type 칸이 비어 있음), `path="uid://…"` 한 조각 꼴은 `uid://…` 한 조각, 상대 path는 정규화된 `res://`, 같은 키 두 번이면 뒤 값 — 텍스트 흉내와 일치(LC-T31 (가)=(나) 실측 통과). `.gdignore` 폴더의 `.tscn`도 `ResourceLoader.exists()`·`get_dependencies()`가 동작하고 `--script`로 실행도 된다(그래서 견본 판정은 "루트가 res://가 아니면 텍스트 흉내"로 갈랐다). LC-T32 (나): 겹친 uid를 엔진 표가 모듈 파일로 푼다(V1-E4와 같음).

## 실행 기록 (실제로 돌린 명령과 결과 요지)

| 명령 | 결과 |
|---|---|
| `curl … gdUnit4/archive/refs/tags/v6.2.3.zip` → `shasum -a 256` | 474,730 B · `8fb1a298af110be6d73067af66132bf036049deb6d5929d4a16756e18d2228bb` = TECH_SPIKE_REPORT §5.2 |
| `tools/ci/run_ci.sh` (기본 `--phase 0`) | run_id `20261129T050754Z-60d5bd0-m49i` · 단계 C0~C8 종료 코드 0(C5 = 3, CLI 없음 표식) · 21.9 s · **`CI_VERDICT RESULT: PASS failed_checks=0`** · 해당 없음 = M1~M7·S1 · `verdict.json` SHA-256 `c015d65a138b5ebb15be61247694646d57469a88c2a0b82c112288adb1696ec8` |
| `tools/ci/run_ci.sh --phase 1` | run_id `20261129T050824Z-60d5bd0-8yw7` · **FAIL failed_checks=5**(V2·V5 = PS-T11·PS-T13 통합 suite·Core 카탈로그 없음, T1 = I18N_CHECK 없음, R1 = 요구 118 중 56개 없음, R3 = PS-T11·T13) — 단계 1·2 작업자 산출물이 들어오면 풀린다 |
| `python3 -I tools/ci/selftest_live.py --work <scratch>/selftest --record tests/fixtures/ci_selftest` | 16 시나리오 실제 실행(아래 표) — 첫 실행에서 SELF-06 견본이 "안 쓰는 변수" 경고=오류로 파싱 실패해 시간 초과 대신 V3로 떨어짐(MISMATCH) → 견본 고쳐 다시 실행·기록 → 16/16 일치 |
| `python3 -I tools/ci/judge_ci.py --selftest` | `CI_SELFTEST RESULT: PASS cases=16 mismatches=0`(기록 재생 — GdUnit `test_ci_selftest.gd`가 SELF-01~14로 매 실행 돈다) |
| `tools/ci/g --path . --windowed --resolution 1280x720 --quit-after 180`(격리 HOME, `to 60`) | exit 0 · `OpenGL API 4.1 Metal - 91.7 - Compatibility - Using Device: Apple - Apple M4` · 격리 HOME에 `godot.log` 없음 |

### SELF-01~14 실제 실행 결과 (판정기 자기 검증, REQ-TEST-901 확인 기록)

| SELF | 견본 | 심은 것 | 기대 | 결과 | FAIL 검사 |
|---|---|---|---|---|---|
| 01 | self_01 | `assert_int(1).is_equal(2)` | FAIL | FAIL | V2·V5 |
| 02 | self_02 | 테스트 안 `push_error` | FAIL | FAIL | V2·V5 |
| 03 | self_03 | null 메서드 호출 | FAIL | FAIL | V2·V5·V7 |
| 04 | self_04 | 테스트 파일 파싱 오류 | FAIL | FAIL | V2·V3·V4·V5·V6·V7·V11 |
| 05 | self_05 | C1 `--import` 건너뜀 | FAIL | FAIL | V2·V3·V4·V5·V6·V7·V11 |
| 06 | self_06 | 무한 루프(C6 제한 60 s) | FAIL | FAIL | **V1**·V2·V4·V5·V6·V11 |
| 07 | self_07 | 옛 results.xml 미리 복사 + 러너 로드 실패 | FAIL | FAIL | V2·V3·V5·V7·**V9**·V11·R3 |
| 08 | self_08a / self_08b | GdUnitTestSuite가 아닌 테스트 파일 / `-c` 없는 fail-fast | FAIL / FAIL | FAIL / FAIL | **V6** / V2·V5·**V6** |
| 09 | self_09 | 테스트가 아닌 깨진 `.gd` | FAIL | FAIL | V2·**V3**·V7 |
| 10 | self_10a / self_10b | LC-T01 태그 삭제(`--phase 1`) / 오타 `PM-T1` | FAIL / FAIL | FAIL / FAIL | **R1**(missing ∋ LC-T01)·V2·V5·T1·R3 / **R2** |
| 11 | self_11 | `report/godot/push_error=true` 줄 삭제 | FAIL | FAIL | V2·**V3**·V5·V7·R3 |
| 12 | self_12 | 없음(대조군) | **PASS** | **PASS** | — |
| 13 | self_13 | test 프로필 기대 밖 `logger.error()`(MemoryLogSink, `after_test` 단언) | FAIL | FAIL | V2·**V5** |
| 14 | self_14 | 모듈 씬 method 트랙 + `import_script/path` 있는 `.import` | FAIL | FAIL | **PI** + C1 미실행 확인(그 밖 후속 검사 전부) |

## 다음 작업자(B·C·D)에게

- 실행: `tools/ci/run_ci.sh`(매 작업 — 마지막 줄 PASS여야 함) · Phase 게이트 `tools/ci/run_ci.sh --phase 1`. 테스트만: `BOKO_GODOT_HOME=<격리 폴더> tools/ci/run_tests.sh --report-dir res://build/ci/<이름>/gdunit` (먼저 `tools/ci/g --headless --path . --import`). 계층 검사만: `tools/ci/check_layers.sh`.
- 테스트 규칙: `extends GdUnitTestSuite`, 계획 ID는 함수 바로 위 `## @test-id <ID>`(함수 이름 = 계획 표 "이름" 열), 계획에 없는 ID 꼴 문자열 금지(R2). 정적 타입 경고 = 오류(`untyped_declaration`·`unused_variable`·`unused_local_constant`·`shadowed_global_identifier` = 2 — `abs`·`exp`·`log`·`str` 같은 전역 함수 이름을 변수로 쓰면 파싱 오류, `for x in …`도 타입 필요, "대입만 하고 읽지 않는 변수"도 오류).
- 공통 타입: `Result.success(v)` / `Result.failure(BokoError.make(code, msg, user_key, args))` / 줄임 `Result.failure_code(&"code", "msg")`, `r.has_error_code(&"x")`. `Ids.is_module_id/is_ns_id/is_locale/is_json_int/to_json_int`(Godot JSON은 정수를 float로 준다). `Dir.Facing`·`Dir.turn_right/left/delta/from_code/to_code`, `GridMath.step/in_bounds/parse_cell`. `SemVer.parse/compare/in_range/core_compatibility`. `CoreInfo.CORE_VERSION`·`supports_schema(format, v)`. `AssetKeyTable.from_dict(d)`(CoreDataLoader가 읽은 asset_keys.json → ResourceManager에 넘김).
- 골격 이어받기(N-05): 파일 머리에 `[시그니처 골격 — 구현 P1-x]`라 적힌 파일은 그 작업자가 본문을 채운다 — 시그니처는 §5.14 그대로 두고 바꾸면 계약 변경(§13.1). 같은 `class_name`을 새 파일로 다시 만들면 R-10 위반(특히 `MemoryLogSink` — P1-C는 tests/support/memory_log_sink.gd를 이어서 쓴다).
- 테스트 대역은 `tests/support/`에만, 이름 `Fake*`·`InMemory*`·`Recording*`·`Scripted*`(R-17). 하위 프로세스가 필요하면 `SubprocessRunner.run(argv, timeout_s, env)`(외부 시간 제한 포함).
- 단계(Phase)로 요구가 느는 테스트는 `OS.get_environment("BOKO_CI_PHASE")`를 본다(PS-T11 통합 suite ≥ 1, PS-T13 Core 카탈로그 `core.brand.product_name` = "BoKo – Coding Adventure" ko·en 둘 다 — P1-C).
- P1-C 주의: N-22(CoreDataLoader의 `ResourceLoader.list_directory(변수)`는 R-11 위반 — 예외 등록 결정 필요), `tools/development/i18n_check.gd`(표식 `I18N_CHECK RESULT:`)가 생기면 C4가 자동으로 돌리고 `--phase 1`의 T1이 풀린다. P1-B 주의: user:// 실제 파일 테스트는 `user://test/<suite>/`(DT-5). CI는 격리 HOME에서 돈다.
- 계층 검사가 잡는 흔한 실수: domain에서 `preload`·`load`·`print`·`Time`·`OS`(R-4), core의 `load(변수)`(R-11), presentation의 `OS.*`(R-16 — `OS.is_debug_build`만 허용), presentation에서 `save_now`·`open_stage` 등 호출(R-19), `"/root/…"` 문자열(R-3).

## 미해결 · Queen 결정 요청

1. N-15 — 아직 없는 도구(C5 모듈 CLI·C4 i18n/scene_perf/asset)의 "도입 Phase 전 해당 없음" 처리 승인 여부, 그리고 P1 게이트(REQ-PROC-115)의 M1~M7·S1 처리.
2. N-22 — CoreDataLoader R-11 예외(정본 ARCHITECTURE §2.4 `exceptions` 변경 = A2 승인).
3. N-03·N-09·N-12·N-21 — 정본 문서 표기 정정 제안(Result 줄임 표기, GdUnit4 설정 키, LC-T20 통과 예, asset_keys 예시 kind).
4. W1~W3 창 모드 작업(`--windowed`)과 `.ps1` 짝은 아직 없다 — P1 창 모드 ID(IT-SL-04·IT-LO-06)를 R3로 통과시키려면 W1이 필요하다(단계 2 이후 누가 만들지 배정 필요).
5. vault(제2의 두뇌) 적립: 프로젝트 규칙(BRIEF §7-10 저장소 밖 쓰기 금지)에 따라 하지 않았다 — N-01·N-24·정적 타입 경고 함정은 Queen이 적립 여부를 정한다.
