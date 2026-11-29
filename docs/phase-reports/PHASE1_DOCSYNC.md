# Phase 1 정본 동기화 결과 (P1-F — 2026-11-29)

> P1-F(Queen 배정)가 단계 1 작업 메모 4개(`PHASE1_NOTES.md`·`_B`·`_C`·`_D`)의 N-항목 전부와 `PHASE1_STEP2_BRIEF.md` §1 결정(D-044·D-045)을 **병합된 코드와 대조**해 분류한 표다. 코드·테스트·도구는 고치지 않았다.
> 분류: **(가) 반영** = 구현이 계약에 더한 것(보조 메서드·선택 인수·이름 규칙·실측 세부)이거나 문서 내부 모순·표기 오류 정정 — 정본에 반영 · **(나) Queen 판단** = 의미 변경·축소 의심, 계약(포트) 변경 요청, 다른 작업자 코드와 충돌 — 고치지 않고 선택지를 적음 · **(다) 기록만** = 진행 기록·실측 메모.
> 기준 커밋 `c7c2266`. "확인한 코드" 열은 이 커밋의 파일:줄이다.

## 1. 요약

- **분류 115행**(P1-A N-01~24 · P1-B N-B01~31 + P1-F 확인 1 · P1-C N-C01~16 + 1 · P1-D N-D01~29 + Q-D1~5 · 단계 2 지시 D44-1~7·D-045): **(가) 78**(이번 반영 72 + 이미 반영 6 — N-03·09·12·15·21·22) · **(나) 11** · **(다) 26**.
- **고친 정본과 새 버전**: ARCHITECTURE 0.8 → **0.9** · DATA_MODEL 0.7.1 → **0.7.2**(스키마 불변) · TEST_PLAN 0.6 → **0.7**(케이스 수·ID 불변) · MODULE_SYSTEM 0.6 → **0.7**(모듈 검증 코드 157 불변) · UI_UX_SPEC 0.3 → **0.4**(WF-02·WF-14 포함) · ADR-0008 정정 줄(결정 불변). 머리 버전 표기도 맞춤(ARCHITECTURE·DATA_MODEL·TEST_PLAN 머리가 변경 이력보다 뒤처져 있던 것 포함).
- **R1 지적 해소 방법**: API-USE 6건 = 실제 코드 시그니처를 정본 선언 블록에 옮김(`SettingsService._init`은 한 줄로 — 여러 줄 `func _init(`은 R1 파서가 읽지 못한다), ID-MSCODE-USAGE 5건 = MODULE_SYSTEM §3.4.12 Core 전용 표(개수 요약 문장 함께). 검사 스크립트·작업 메모는 고치지 않았다.
- **P1-E에 영향 있는 것**: D44-1에 따라 `save_manager.gd:140-141`의 `toast_requested` emit은 아직 코드에 있다(P1-E 몫) · `GodotPlatformAdapter`에 `quit_handler`를 넣어야 실제로 종료(ARCHITECTURE §5.8 메모) · 하트비트는 `acquired`·`acquired_stale`일 때만(LK-7) · `allow_system_fallback = false`면 `✕`·`⭐`·`↶`·`⟳` 같은 기호는 두부가 되므로 아이콘으로(UI_UX_SPEC §7.4) · 월드맵 화면이 Route `args.notice_key`를 토스트로(T18) · D-045 변형 대상 확정(TEST_PLAN §5.7 표).

### 1.1 (나) Queen 판단 목록 — 선택지와 추천

| Q | 항목 | 문제(정본 ↔ 코드) | 선택지 | 추천 |
|---|---|---|---|---|
| Q-1 | N-08 | ADR-0026 결정 4 "`debug_overlay` — 릴리스 빌드는 배정 없음" ↔ `project.godot` `[input]`은 모든 빌드 공통이라 F3이 늘 배정됨 | (a) ADR 표기 정정: "배정은 모든 빌드, **반응**은 InputManager(P2)가 디버그·벤치 빌드에서만 — 릴리스에서 F3은 아무 일도 안 함" (b) 릴리스 내보내기에서 기능 태그 덮어쓰기로 액션을 지우고 PS-T14·PS-T07에 검사 추가 | (a) — 아이가 겪는 결과가 같고 설정 파일 하나로 유지된다 |
| Q-2 | N-B03 | 보관본 개수(DATA_MODEL §12.1 conflict 3·reset 1·premigrate 1)를 `FileSaveStorage`·`InMemorySaveStorage`가 쓴 직후 지움 ↔ ARCHITECTURE §5.4 "정책은 SaveManager, 포트는 원자적 I/O만" | (a) §5.4 주석에 "보관본 개수 규칙은 `write_aside`·`preserve_copy` 구현이 지킨다(포트에 나열·삭제가 없으므로)" (b) 포트에 `prune_asides(doc, family, keep)`를 더해 SaveManager가 정책을 쥠(계약 변경 + 코드) | (a) — 동작이 이미 시험됨(SaveFileNames 공용), 계약 표면을 늘리지 않음 |
| Q-3 | N-B09′ | 충돌을 **알아챈 호출**에서 충돌 사본 쓰기마저 실패하면 ERROR 로그 `save_conflict_copy_failed`만 — SM-5의 `write_failed`·`save_failed(save_write_failed)`는 다음 쓰기부터(`save_manager.gd:366-372`). `save_failed(save_conflict)`는 그 호출에서 나감 | (a) 정본 SM-8에 지금 동작을 적음(사용자 안내는 save_conflict 1회, 더러움 유지 → 다음 저장이 SM-5) (b) 코드: 그 호출에서도 SM-5 경로(토스트 두 개 연속 — EV-1 "같은 사실 한 번"과 부딪힘) | (a) |
| Q-4 | N-B14 | DATA_MODEL §12.5 "모두 실패하면 … 읽지 못한 파일은 `slot_1.corrupt-<unix>.json`으로 보관" ↔ 코드는 **PRIMARY만** 보관(이름이 하나), 손상 TEMP·BACKUP은 이어지는 쓰기가 덮음. 보관 자체가 실패하면 ERROR 로그만 하고 계속(`:409`) | (a) §12.5를 "보관 = 읽지 못한 PRIMARY 하나(BACKUP은 직전 PRIMARY의 사본)"로 정확화 (b) `corrupt-<t>-tmp`·`-bak` 이름을 더하고 셋 다 보관(P1-B 코드 + DATA_MODEL) | (a) — 주 기록은 남고 이름 규칙이 늘지 않음. 원문 "손상 시 처리" 축소가 걱정되면 (b) |
| Q-5 | N-C08 | `EngineErrorCapture.suppress_own(true)` 동안(ConsoleLogSink의 `push_error` 1회 길이) **다른 스레드**의 엔진 오류도 세지 않음 ↔ ARCHITECTURE §5.10 "다른 스레드에서도 불리므로 누계는 Mutex로" — 스레드 구분에는 R-16 밖 `OS.get_thread_caller_id()`가 필요 | (a) §5.10에 한계로 적음(창이 매우 좁음, I-8·S-9 판정은 같은 스레드 호출 앞뒤) (b) R-16 허용 목록(`core/infrastructure/logging/**`)에 `OS.get_thread_caller_id` 추가 + 스레드별 억제(도구 규칙 + 코드) | (a) for P1, 스레드 실행이 늘어나는 P3에 다시 |
| Q-6 | N-C13′ | 토스트: UI_UX_SPEC §1.3 "1줄·en ≤ 52자" ↔ WF-14 §2 상자 640×80(글 폭 544 px) — en 52자는 1줄에 안 들어감(약 549 px 실측), 저장 실패 문장(WF-14·§10.3) ko 25자 > ko 상한 24자 | (a) §1.3 토스트 줄 수를 "≤ 2줄"로(80 px = 24 px × 1.45 두 줄) + 문장을 24자 안으로(예: "저장이 잘 안 됐어요. 어른께 알려 주세요." = 24자) (b) 1줄 유지, en 상한 약 45자로 줄이고 ko 문장도 줄임 | (a) — 상자 크기가 이미 두 줄을 담고 번역 여유가 생김 |
| Q-7 | N-D10 | MODULE_SYSTEM §4.1 "보고 다시 쓰기는 같은 실행 안 최대 1초에 1회로 묶음" ↔ P1은 런타임 문제마다 바로 씀(`module_service.gd:157-166`) | (a) §4.1에 "P1 = 즉시 쓰기(런타임 문제가 드묾), 묶음은 훅 문제가 생기는 P4" (b) 지금 묶음 구현 | (a) |
| Q-8 | N-D13 | ARCHITECTURE §5.14.5 `check_open` 실패 code에 `world_unavailable`(이번 실행 진입 실패) ↔ StageManager 생성자에 WorldManager·ModuleService가 없어 "레지스트리에 없음"만 판정, 런타임 unavailable은 `enter_stage`(T7)가 보충 | (a) 정본에 이 분담을 적고 스테이지 선택 화면은 WorldManager도 본다 (b) P4에 StageManager 생성자 의존 추가(계약 변경) | (a) 지금, P4 화면이 생길 때 (b) 재검토 |
| Q-9 | N-D14 | 전이표 T10 실패 "`stage_locked`(다음이 잠김 → HUB로)" ↔ 코드는 다음 스테이지를 못 여는 **모든** 경우(미등록·진입 실패·`open_stage` 실패)를 `stage_locked`로, 허브에 못 들어가면 WORLD_MAP, T7의 `world_unavailable` 런타임 확인 없음(`game_manager.gd:270-282`) | (a) 정본 T10을 구현대로 넓힘 (b) 코드: `check_open`의 code를 그대로 돌려주고 T7처럼 `WorldManager.check_enter` 확인(P1-D 영역 작은 수정) | (b) — T7과 같은 의미를 유지하고 오류 정보를 잃지 않음. 허브 못 들어가면 월드맵은 T11과 같으므로 (a)로 함께 적음 |
| Q-10 | N-D25 | 보고 `sources[].root`를 포트로 알 수 없어 첫 모듈 디렉터리의 부모로 추정(모듈 0개면 `""`) | (a) 추정 그대로 적음 (b) `ModuleSourcePort`에 `get_root()` 추가(ResModuleSource는 이미 가짐, 대역 InMemoryModuleSource 한 줄) | (b) — 값이 정확해지고 변경이 작음(포트 변경 = Queen) |
| Q-11 | N-D29 | domain 하위 폴더 순환 `domain/stage`(StageDefinition → SchemaReader) ↔ `domain/module`(WorldRegistry → StageDefinition), ARCHITECTURE §2.2 "순환을 피한다" | (a) 기록하고 P3(스테이지 규칙 G7 구현 때) 결정 (b) 지금 `SchemaReader`를 domain/common(Queen 소유)으로 옮김 | (a) — 계층 규칙(R-1·R-2) 위반은 아니고 P3에 스테이지 코드가 크게 바뀐다 |

## 2. 검사 전후

| 검사 | 전(`c7c2266`) | 후 |
|---|---|---|
| `python3 docs/_shared/review/r1/run_all.py` | `checks=192 passed=190 findings=2` · `R1 FAIL: 2 findings (CRITICAL 0 / MAJOR 2 / MINOR 0)` — API-USE 6건, ID-MSCODE-USAGE 5건 | `checks=192 passed=192 findings=0 (CRITICAL 0 / MAJOR 0 / MINOR 0) known-excluded=1` · **`R1 ALL PASS`**(KNOWN#4 MISC-FIELDS 2건은 전과 같음) |
| `python3 docs/_shared/review/r2/run_all.py` | Must REQ 457 · owner-exact 456 · other-doc-only 1(REQ-PROC-005) · nowhere 0 · 글자 수 위반 0/58 · 형식 누락 ADR 0/28 | **출력 전체가 전과 같음**(`diff` 0줄 — 종료 코드 0, `r2/out/` 파일 변경 없음) |
| `(cd docs/game-design/worlds/sim && python3 verify.py)` | `solutions: 30 mismatch: 0` · `checks: 237 failed: 0` · `ALL OK` | 같음 — **`ALL OK`** |

## 3. 항목 표

### 3.1 P1-A (`PHASE1_NOTES.md`)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| N-01 | (가) | `tools/ci/check_scripts.gd:49-53` | TEST_PLAN §4.1 C2 행 | 실행 중인 자기 자신은 다시 로드하지 않고 `files=N`에만 센다(4.7.2 재로드 = Opcode 31 뒤 멈춤 실측) — V10 바깥 계수와 같게. 실측 세부 더하기 |
| N-02 | (다) | `project.godot`(고정 줄 4개) — PS-T02·T03·T13·T15가 텍스트로 지킴 | — | `ProjectSettings.save()`가 기본값과 같은 줄을 쓰지 않아 손으로 둠. 개발 규칙("에디터 저장 뒤 CI")이고 검사가 이미 잡는다 |
| N-03 | (가) 이미 반영 | `core/domain/common/result.gd` | ARCHITECTURE §5.1(v0.8, D-043) | 이번 변경 없음 |
| N-04 | (가) | `core/domain/common/semver.gd:6`(`_MAX_PART_DIGITS = 18`) | DATA_MODEL §1.3 SemVer 줄 | 숫자 마디 19자리 이상 = 형식 오류(int64 범위) — 정규식에 없던 실측 세부 더하기(정상 버전 값의 의미는 그대로) |
| N-05 | (가) | `core/domain/coding/command.gd:1-4`, `sense_result.gd`, `core/domain/stage/goal_status.gd`, `core/domain/board/{board_snapshot,command_outcome,simulation_event}.gd`, `core/domain/coding/{failure_info,validation_issue}.gd`, `core/domain/progression/unlock_condition.gd`(머리 `[P1 스텁 — 실제 구현 P3]`) | ARCHITECTURE §13.0 표(새 행) | 포트(§5.2·§5.3) 시그니처에 나오는 domain 값 타입 9개가 스텁 표에 없던 누락. 단계 간 상호 참조 골격은 병합으로 구현 작업자가 이어받아 끝남(나머지는 진행 기록) |
| N-06 | (가) | `core/domain/coding/block_registry.gd:1-27`(`_init(core_version)`·`register_catalog`·`freeze`·`is_frozen`·`has_block`), `core/domain/board/mechanic_registry.gd:9-13`, `core/application/coding/execution_debugger.gd`, `core/application/stage/mission_service.gd`, `core/application/progression/progression_service.gd` | ARCHITECTURE §13.0 표 AppServices 행 보충 | 정본 시그니처가 아직 없는 스텁의 P1 범위(BlockRegistry는 CODING_ENGINE §2 중 BlockDefinition이 필요 없는 부분만, 나머지는 클래스만)를 적음 |
| N-07 | (가) | `presentation/app/app.gd:7`·`:14`(`window.min_size = MIN_WINDOW_SIZE`) | ARCHITECTURE §12.1 표(새 행) | D-017 최소 창 1280×720은 4.7.2 ProjectSettings에 항목이 없어 `App._ready()`가 적용(I/O 없음) — P1-E가 유지 |
| N-08 | (나) | `project.godot` `[input]`(`debug_overlay` F3 배정 — 모든 빌드 공통 파일) | — | ADR-0026 결정 4 표 "`debug_overlay` — 릴리스 빌드는 배정 없음"과 다름(아래 §1 Q-1). 나머지(`ui_*` 게임패드 이벤트 제거, `program_*` 미배정, 물리 키)는 ADR과 같다 |
| N-09 | (가) 이미 반영 | `addons/gdUnit4/src/core/GdUnitSettings.gd` 키 | TEST_PLAN §3.10 PS-T03(v0.6) | 이번 변경 없음 |
| N-10 | (가) | `tools/development/layer_rules.json:2`·`:94`·`:200`·`:206`·`:292`(최상위 키 20개) | ARCHITECTURE §2.4 "규칙 파일" 아래 한 줄 | 요지 JSON 밖 보충 키(`format`·`note`·`core_layers`·`presentation_layers`·`forbidden_by_path_rule`·`r12_forbidden`·`asset_keys`)와 위반 `symbol` 값 목록을 적음 — 규칙 의미 불변 |
| N-11 | (가) | `tools/development/layer_check.gd:9`(`preload("layer_check_core.gd")`), `tools/development/layer_check_core.gd`(class_name 없음) | ARCHITECTURE §2.4 실행 방식 | CLI(`layer_check.gd`) + 본체(`layer_check_core.gd`) 두 파일 — LC-T가 본체를 같은 프로세스에서 부른다. 자립 스크립트 규칙(G-5) 그대로 |
| N-12 | (가) 이미 반영 | `tests/unit/tools/test_layer_rules.gd` LC-T20 | TEST_PLAN §3.11 LC-T20(v0.6) | 이번 변경 없음 |
| N-13 | (가) | `tools/ci/pre_import_check.py:16-17`·`:28`·`:52-61` | TEST_PLAN §4.1 C0b 행 | 규칙 데이터 `module_script_rules.json`(P4)이 없으면 MODULE_SYSTEM §3.6.2a 표 값을 내장 기본값으로 쓰고 출력 첫 줄에 적는다(같은 값 — 규칙 축소 없음) |
| N-14 | (가) | `tools/ci/ci_pipeline.py:10`·`:37`(`phase` 기본 0) | TEST_PLAN §4 명령 블록 | `run_ci.sh` 기본 = `--phase 0`(요구 집합이 비어 R1 공집합, R2~R5는 언제나 판정) |
| N-15 | (가) 이미 반영 | `tools/ci/judge_ci.py:23`(`DUE_PHASE`)·`:304` | TEST_PLAN §4.1 "아직 없는 도구"(v0.6, D-041) | 이번 변경 없음 |
| N-16 | (가) | `tools/ci/extract_planned_tests.py:7`·`:34-42`(`PHASE_EXCEPTIONS`)·`:118-128` | TEST_PLAN §5.2 | 적용 Phase 결정 순서(표의 Phase 열 → 이름 칸 `(P<n>)` → §2 스위트 Phase)와 실행 모드(이름 칸 `(창 모드)`)를 적음. 조건부 = `tests/plan_decisions.json` pending(INST-T01·T02·RW-T08) — 이미 정본과 같음 |
| N-17 | (가) | `tools/ci/judge_ci.py:98-110`(V2 = C0·C0b·C1·C2·C3·C4 도구·C6)·`:202`(V6)·`:233`(V9 `C9_*` 제외)·`:255-266`(V10) | TEST_PLAN §4.2 V2·V6·V9·V10 | V2에 C0b, V6 정적 계수 폴더, V9가 판정기 자신의 로그를 뺌, V10 바깥 계수 규칙(애드온·숨김·`.gdignore` 폴더 제외) — 판정 세부 더하기 |
| N-18 | (가) | `tests/fixtures/ci_selftest/self_08a`·`self_08b`·`self_10a`·`self_10b`, `tools/ci/ci_pipeline.py:11`·`:208-209`(`selftest_options`) | TEST_PLAN §3.12 표 아래 한 줄 | SELF-08·10의 두 경우를 각각 기록, SELF-10 ①은 P1에 요구되는 LC-T01로(표의 예 PV-T27은 P3 ID라 `--phase 1` R1 대상이 아님), 자기 검증 전용 옵션은 `run.json`에 남음 |
| N-19 | (다) | `tools/ci/run_ci.sh:7`, `tools/ci/ci_pipeline.py:252-253` | — | 진입점 = 파이썬 오케스트레이터(정본 명령 그대로). `.ps1`은 TEST_PLAN대로 P8(D-043), `--windowed`는 P1-E 몫 |
| N-20 | (다) | `export_presets.cfg`(프리셋 6개) | — | PS-T07용 필터만 채움, 플랫폼 옵션은 P8 — 진행 기록 |
| N-21 | (가) 이미 반영 | `core/domain/common/asset_key_table.gd` | DATA_MODEL §1.6 예시 `mat`(v0.7.1, D-043) | 이번 변경 없음 |
| N-22 | (가) 이미 반영 | `tools/development/layer_rules.json` `exceptions` | ARCHITECTURE §2.4(v0.8, D-042) | 이번 변경 없음 |
| N-23 | (다) | `project.godot`(`[editor_plugins]` 없음) | — | GdUnit4 CLI는 플러그인 없이 돈다. 개발자 선택 — 정본 요구 없음 |
| N-24 | (다) | `tests/unit/tools/test_layer_rules.gd`(LC-T31·T32 (가)=(나) 실측 통과) | — | 엔진 실측 기록(`get_dependencies()` 항목 꼴 등) — 정본 §2.4 알고리즘 4와 일치, 바꿀 것 없음 |

### 3.2 P1-B (`PHASE1_NOTES_B.md`)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| N-B01 | (다) | git `bf42b2c`(부모 `bf6a8c9`, 문서 1개 추가) | — | 시작 커밋 빨리 감기 — 진행 기록 |
| N-B02 | (가) | `core/application/save/save_file_names.gd:21-112`(정적 함수 10개, I/O 없음) | ARCHITECTURE §5.4 아래 구현 메모, §10.1 트리 | 포트 주석의 이름 규칙을 코드 한 곳(`SaveFileNames`, application/save)에 둠 — SaveManager·FileSaveStorage·InMemorySaveStorage 공용 |
| N-B03 | (나) | `save_file_names.gd:15-17`(KEEP 3·1·1)·`:95-112`(`prune_victims`), `core/infrastructure/save/file_save_storage.gd:155`·`:168`·`:243-248` | — | 보관본 개수 규칙(DATA_MODEL §12.1)을 포트 구현이 지킨다 — ARCHITECTURE §5.4 "정책은 SaveManager, 포트는 원자적 I/O만"과 어긋남(아래 §1 Q-2) |
| N-B04 | (가) | `save_file_names.gd:60-63`, `core/application/save/save_manager.gd:97`·`:128`·`:268` | ARCHITECTURE §5.4 `preserve_copy` 주석 | suffix가 `.bak`·`.json`으로 끝나면 `<doc>.<suffix>`, 아니면 `<doc>.<suffix>.json` — DATA_MODEL §12.1 이름(`slot_1.v1.premigrate.bak`·`corrupt-<t>.json`·`reset-<t>.json`)과 같게 |
| N-B05 | (가) | `save_manager.gd:60-61`, `core/application/save/settings_service.gd:30-31` | ARCHITECTURE §5.14.7·§5.14.8 `_init` | 마지막 선택 인수 `migrator: SaveMigrator = null`·`migrator: SettingsMigrator = null`(생략 = 제품 사슬) — 계약 인수 그대로 + 더하기. SettingsService `_init`을 한 줄로 옮겨 R1 API-USE가 읽게 함 |
| N-B06 | (가) | `core/infrastructure/platform/godot_platform_adapter.gd:14`·`:20`·`:54-57`·`:84-86` | ARCHITECTURE §5.8 아래 구현 메모 | 생성자 `(clock = null, quit_handler = Callable(), lock_sleep_ms = Callable())`, `set_quit_handler()`, `request_quit`은 주입된 처리기만 부름(R-3 — infrastructure는 트리에 닿지 않음) → CompositionRoot(P1-E)가 넣는다. `apply_display`는 headless면 `Engine.max_fps`만 |
| N-B07 | (가) | `file_save_storage.gd:16-25`·`:34-36`·`:45`·`:187-206` | ARCHITECTURE §5.4 아래 구현 메모 | 생성자 `(root, sleep_ms = Callable(), max_read_bytes = 4 MiB)` — 빈 Callable이면 `SystemClock.delay_msec`(메모의 "기본값 = delay_msec"는 실제로는 실행 중 대체), 테스트 훅 `set_fault_injector(f)`·단계 이름 7개(SD-T22·T27) |
| N-B08 | (가) | `core/infrastructure/platform/instance_lock.gd:18-21`·`:43-54`·`:83-92`·`:172-173`·`:215-224` | ARCHITECTURE §5.8 LK-6·LK-7 | `refresh()`는 쥔 적 없으면(held·unavailable) 처음부터 false → 하트비트는 `acquired`·`acquired_stale`일 때만. `unavailable` 사유 코드 5종(`lock_path_blocked`·`lock_root_unavailable`·`lock_create_failed`·`lock_reclaim_failed`·`lock_owner_write_failed`), 하트비트 중 일시적 쓰기 실패 = 잃음 아님 |
| N-B09 | (가) | `save_manager.gd:190-199`·`:361-390` | ARCHITECTURE §5.14.7 `save_now` 주석 | 충돌을 알아챈 호출 = `ERR_FILE_ALREADY_IN_USE`(사본은 씀), 그 뒤 충돌 모드의 `save_now`·`flush` = 사본 갱신 + `ERR_UNAVAILABLE`. 알림 신호는 1회 |
| N-B09′ | (나) | `save_manager.gd:366-372`(알아챈 호출에서 `write_aside` 실패 = ERROR 로그 `save_conflict_copy_failed`만) | — | P1-F 확인: 그 경우 SM-5의 `write_failed`·`save_failed(save_write_failed)`는 다음 쓰기부터 — 미세 차이(아래 §1 Q-3) |
| N-B10 | (가) | `save_manager.gd:257-279` | ARCHITECTURE §5.14.7 `reset_progress` 주석 | P1에 전체 구현(SD-T28 ①). 실패 code `save_unavailable`(args.error = `ERR_UNAVAILABLE` — 읽지 않음·읽기 전용)·`save_reset_preserve_failed`·`save_reset_write_failed`. 보호자 화면은 P6 그대로 |
| N-B11 | (가) | `save_manager.gd:29-34`(키 상수 — 병합 뒤 `fdd4d4e`로 `core.ui.notice.recovered_backup`·`created_after_corrupt`), `:140-141`(`toast_requested` emit — D44-1에 따라 P1-E가 지움), `localization/{ko,en}/ui.json` | ARCHITECTURE §5.14.7 `SaveLoadResult.notice_key`, UI_UX_SPEC §10.3, WF-14 §4 | 메모의 새 키 이름 2개는 이미 카탈로그 키로 바뀜. 표시 경로 = D44-1(`notice_key`만, 메인 메뉴가 처음 열린 뒤 셸이 1회) — 정본에 키·경로를 적음 |
| N-B12 | (가) | `save_manager.gd:117-120` | ARCHITECTURE §5.14.7 SaveLoadResult 주석, WF-14 §4 | PRIMARY가 **없고** TEMP만 정상(5단계 중단 — 손실 없음)이면 `recovered_tmp` + 안내 없음. PRIMARY가 깨져 TEMP·BACKUP에서 되살리면 `recovered_backup` 안내 |
| N-B13 | (다) | `save_manager.gd:77`·`:101-106`·`:126-131`·`:346` | — | 불러오기 안 복구·마이그레이션 쓰기, `created_new`는 쓰지 않음 — ARCHITECTURE §5.14.7 SM-7 ①②·SM-10과 같음(바꿀 것 없음) |
| N-B14 | (나) | `save_manager.gd:96-97`(PRIMARY만 `corrupt-<t>` 보관), `:409`(보관 실패 = ERROR 로그만) | — | DATA_MODEL §12.5 "읽지 못한 파일은 보관"과 범위가 다를 수 있음 — TEMP·BACKUP 손상 사본은 이어지는 쓰기가 덮는다(아래 §1 Q-4) |
| N-B15 | (가) | `settings_service.gd:46-51`·`:62`·`:67`·`:74-86`·`:183`·`:197-199`, `core/domain/save/settings_data.gd:26`·`:124-129` | DATA_MODEL §12.4 끝, ARCHITECTURE §5.14.8 `load_or_default` 주석 | 설정 읽기 = PRIMARY → (PRIMARY가 **없을 때만** TEMP) → 기본값(손상 때 BACKUP으로 내려가지 않음 — 정본 "없음·손상 = 기본값" 그대로), 손상본 `settings.corrupt-<mtime>.json`(생성자에 ClockPort 없음), 필드별 기본값 + WARN `setting_reset`, `ui_scale`만 자르기 `setting_clamped`, 더 새 버전 = 읽기 전용 |
| N-B16 | (가) | `settings_service.gd:111-124`·`:131-147`·`:201-202`, `settings_data.gd:216-243` | ARCHITECTURE §5.14.8 `set_value`·`set_locale` 주석 | 계약 code 밖 `not_loaded`·`localization_unavailable`, 쓰기 실패 = 메모리 적용 + 경고 `settings_write_failed`(이벤트 없음), 같은 값이면 쓰기·신호 0, 타입 오류도 `setting_out_of_range` |
| N-B17 | (가) | `core/domain/save/save_data.gd:18-19`·`:309-353`·`:410-455` | DATA_MODEL §12.3 표 아래 한 줄 | 관대한 읽기 세부: 시각·기록 필드 int\|null, 레코드 안 빠진 필드 = 기본값, 모르는 장착 칸 보존, 불러올 때 노드 300 초과 초안은 버리고 경고 `draft_too_large`·200 초과는 오래된 것부터 `draft_trimmed`(파일 전체를 손상으로 보지 않음) |
| N-B18 | (가) | `core/domain/save/progress_view.gd:12`·`:16-159`(질의 30개) | ARCHITECTURE §5.14.7(새 `ProgressView` 블록) | `get_progress_view()`가 돌려주는 읽기 질의 목록을 실제 시그니처로 옮김. ProgressSnapshot 통합은 D44-7 정리 대상(N-D01) |
| N-B19 | (가) | `save_manager.gd:42`·`:71-73`·`:147-157` | ARCHITECTURE §5.14.7 주석 | 불러오기 전 `get_data()` = null(SM-10 — SM-1 "그 뒤 non-null"과 같음), `get_progress_view()` = 빈 진행의 보기, 두 번째 `load_or_create()` = 첫 결과 + WARN |
| N-B20 | (가) | `save_manager.gd:331-341`·`:395-400` | ARCHITECTURE §5.14.7 `save_now` 주석 | 포트 오류값 밖 2개: 메모리 진행이 DATA_MODEL §12.3 검증 실패 = `ERR_INVALID_DATA`, 직렬화 4 MiB 초과 = `ERR_PARAMETER_RANGE_ERROR`(SD-T19) — 둘 다 SM-5 경로, 더러움 유지 |
| N-B21 | (다) | `tests/integration/save/test_save_load_services.gd:40-160`(실물 FileSaveStorage·SaveManager·SettingsService·EventManager) | — | IT-SL-05·06은 서비스 수준(부팅 없이 §6.1 저장 단계를 테스트가 부름). 화면 표시는 P1-E(같은 Phase — D-045 대상 아님) |
| N-B22 | (다) | `tests/support/fake_platform.gd:17-39`·`:81-100` | — | SD-T26 → P1-E(D44-2). TEST_PLAN 변경 없음 |
| N-B23 | (다) | `tests/integration/save/test_save_conflict_and_fingerprint.gd:121-130`·`:236-260` | — | SD-T28 ④ held 경로를 테스트가 흉내 — 부팅 결정의 검증은 SD-T26·IT-SL-11(P1-E) |
| N-B24 | (다) | `tests/fixtures/saves/v1/`(`tests/fixtures/save/` 없음) | — | 정본 표기 그대로(D44-3) |
| N-B25 | (가) | `file_save_storage.gd:104-112` | ARCHITECTURE §5.4 단계표 5행 | PRIMARY가 없으면 4단계뿐 아니라 3단계(옛 BACKUP 삭제)도 건너뛰어 직전 BACKUP을 남긴다(더 보수적, SD-T27) |
| N-B26 | (가) | `file_save_storage.gd:97-103` | ARCHITECTURE §5.4 `write_text_atomic` 주석 | 지문 대조 시점 = 2단계(다시 읽어 확인) 뒤·3단계 전, 불일치면 TEMP만 지움 |
| N-B27 | (가) | `file_save_storage.gd:62-67`, `save_manager.gd:286-291`, `settings_service.gd:169-170` | ARCHITECTURE §5.4 `StorageReadResult` 주석 | 읽기 한도 4 MiB(DATA_MODEL §1.5 저장 파일 — `settings.json`에도) 넘으면 `too_large` |
| N-B28 | (가) | `tests/integration/save/test_save_load_services.gd:55-57`(메서드 Callable 구독) | ARCHITECTURE §4.4 구독 정리·§15 U-AR-11 | RefCounted 구독자의 `self` 람다는 EventManager와 서로 붙잡아 해제되지 않음(실측) — N-C07·D44-6과 함께 "람다 구독 금지" 근거를 "확인됨"으로 |
| N-B29 | (다) | `file_save_storage.gd:84-85`·`:209-213`, `instance_lock.gd:43-46` | — | `make_dir_recursive_absolute`가 길 중간이 파일이면 엔진 오류 줄을 찍음 — InstanceLock만 미리 확인(드문 경우), 엔진 실측 기록 |
| N-B30 | (가) | `file_save_storage.gd:13`·`:216-224`(`flush()` → `close()`, fsync 없음) | ARCHITECTURE §15 U-AR-21 | 상태 갱신: Phase 1에 확인하지 않음(전원 차단 실험 = 기기·사람 필요) — 읽기 쪽 검증이 거르는 설계 그대로, 남은 확인 Phase를 적음 |
| N-B31 | (다) | `tests/integration/save/*.gd`·`tests/unit/infrastructure/platform/test_instance_lock.gd` 루트 | — | DT-5 `user://test/<suite>/` 그대로 |

### 3.3 P1-C (`PHASE1_NOTES_C.md`)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| N-C01 | (가) | `core/application/localization/json_catalog_loader.gd`(파일을 읽지 않는 순수 해석) | ARCHITECTURE §10.1 트리 | 트리의 `infrastructure/localization/JsonCatalogLoader`는 v0.4 CoreDataPort 뒤 생긴 내부 모순(application이 infrastructure를 못 부름) — `application/localization/`으로 정정. StrictJsonScanner와 어휘 검사 통합은 D44-7 정리 대상 |
| N-C02 | (가) | `json_catalog_loader.gd:18-41`·`:154`, `core/application/localization/localization_manager.gd:18-24`·`:61-101`·`:120`·`:163-204` | MODULE_SYSTEM §3.4.12(새 Core 전용 표), ARCHITECTURE §5.14.8 주석 | Core 카탈로그 전용 코드 5개(`LOC_ASSET_KEY`·`LOC_DUPLICATE_KEY`·`LOC_READ_FAILED`·`LOC_NO_FILES`·`LOC_BAD_LOCALE`)를 MODULE_SYSTEM §3.4 코드 표 정본 구조 그대로 **Core 전용 줄**로 더함 — 모듈 검증 코드 수 157(M6)에는 세지 않는다(그 문장도 맞춤). `BokoError.code` = `core_catalog_invalid`(user key `core.ui.notice.boot_failed`)·`catalog_invalid`, 실패 Result `value` = 문제 전부 |
| N-C03 | (가) | `localization_manager.gd:104-127` | ARCHITECTURE §5.14.8 `load_core_catalogs` 주석 | 실패여도 LC-1을 통과한 로케일은 등록한다(BOOT_ERROR 화면이 문장을 보여야 함) — 결과는 여전히 `ok = false` |
| N-C04 | (가) | `localization_manager.gd:131`·`:301-319` | ARCHITECTURE §5.14.8 LocalizationManager 블록 | 보조 `register_pseudo_locale()`·`is_pseudo_locale_registered()`·`core_messages(locale)`·정적 `compare_catalogs(...)` — 계약 시그니처 그대로 + 더하기. `xx`는 등록했을 때만 `set_locale` 성공, `get_supported_locales()`에는 없음 |
| N-C05 | (가) | `core/domain/localization/pseudo_locale.gd:8-9`, `core/infrastructure/localization/godot_translation_adapter.gd:10-11`(`【`·`】`) | UI_UX_SPEC §9.3 L-4, ARCHITECTURE §5.14.8 LC-3, DATA_MODEL §3.1, ADR-0008(정정 줄 — 결정 본문 불변) | 표기 정정: 동봉 글꼴 Jua·Pretendard 둘 다 `⟦⟧`(U+27E6·27E7)가 없어(P1-C cmap 실측) 꺾쇠를 `【】`(U+3010·3011)로. 악센트는 Pretendard의 Latin-1만 |
| N-C06 | (가) | `core/application/event/event_manager.gd:26`·`:44` | ARCHITECTURE §5.14.9 | 보조 `SIGNAL_NAMES`(§4.4 표 8개)·`connection_counts()`(신호별 연결 수 — 진단·테스트) |
| N-C07 | (가) | `tests/unit/application/event/test_event_manager.gd`(LK-T10 `test_lambda_subscription_probe` — 실측값 고정) | ARCHITECTURE §4.4 구독 정리·§15 U-AR-11, TEST_PLAN §3.9 LK-T10 | "람다 구독 금지(추정)" → **확인됨**: 해제 뒤 연결이 남는 경우 (C)`self`를 안 쓰는 Node 안 람다 (D)바깥 람다가 Node를 붙잡음 (E)RefCounted 안 `self` 람다. 계층 검사 정적 규칙은 D44-6대로 단계 3 검토 뒤 Queen |
| N-C08 | (나) | `core/infrastructure/logging/engine_error_capture.gd:11`·`:54-59`·`:73` | — | `suppress_own(true)` 동안 다른 스레드의 엔진 오류도 세지 않는다 — ARCHITECTURE §5.10 "다른 스레드에서도 불리므로 누계는 Mutex로" 보다 좁음(아래 §1 Q-5) |
| N-C09 | (가) | `tests/unit/localization/test_font_coverage.gd`(4케이스, 태그 없음) | UI_UX_SPEC §7.4(확정·실측 결과), TEST_PLAN §3.10 L10N 아래 인용 줄 | §7.4 "미확인"을 실측으로: Jua 2,519자(한글 2,367 — KS X 1001 수준, `–`·`·`·`…` 없음), Pretendard 14,336자(한글 11,172 전부). UX-A11 검사의 선행 구현이 있음(태그는 P3 UX-A11 담당이 단다) |
| N-C10 | (가) | `localization/{ko,en}/brand.json`(`core.brand.product_name`) | WF-02 표 | 표기 오류 정정 `core.brand.product` → `core.brand.product_name`(PS-T13·ARCHITECTURE §12.1과 같게) |
| N-C11 | (가) | `core/application/common/boko_log.gd:10`·`:65-76`·`:124`, `engine_error_capture.gd:86-88` | ARCHITECTURE §5.10 BokoLog 블록 | 개인정보 2차 방어 `static func redact(text)`·`redact_data(data)`(OS 홈·볼륨 경로 → `<home>`·`<volume>`) + 보조 `get_min_level()`·`level_name()`. 1차는 호출자 책임(ADR-0028 결정 5) 그대로, 닉네임은 LG-T01 검사기가 잡는다 |
| N-C12 | (가) | `tests/unit/application/event/test_event_manager.gd`(LK-T10), `tests/unit/infrastructure/logging/test_log_privacy_scanner.gd`(LG-T02) | TEST_PLAN §3.9 LK·§3.10 LG 머리 | 계획 표가 적은 파일(P1-E 소유 폴더)과 실제 위치가 다름 — 실제 위치를 적음. 판정(R1~R3)은 파일 위치를 보지 않는다 |
| N-C13 | (가) | `tests/integration/localization/test_localization_flow.gd` `test_pseudo_locale_xx_no_overflow`(와이어프레임 상자 대체 배치) | TEST_PLAN §3.8 IT-LO-08 | D44-4 기록: P1 단계 1의 대체 배치 통과 = **부분 통과**, P1-E가 실제 화면 기하 검사를 더해야 완전 통과. 고정 문자열(제품명·핵심 메시지)은 원문 길이로 잰다(UI_UX_SPEC §9.3 L-5 허용 목록과 같은 생각) |
| N-C13′ | (나) | `localization/ko/ui.json` `core.ui.toast.save_failed`(정본 문장 그대로 25자) | — | 토스트 줄 수·상한의 정본 내부 불일치(UI_UX_SPEC §1.3 "1줄"·en 52자 ↔ WF-14 §2 상자 640×80, ko 문장 25자 > 상한 24자) — 어느 쪽을 바꿀지 선택(아래 §1 Q-6) |
| N-C14 | (가) | `tools/development/i18n_check.gd`·`i18n_check_rules.json`·`privacy_scan.gd` | ARCHITECTURE §10.1 트리, UI_UX_SPEC §9.3 L-1 판정 세부 한 줄 | 새 도구 파일 3개를 트리에. i18n 판정 세부(StringName·NodePath 리터럴은 ID, 속성 대입은 식의 맨 바깥 리터럴만, 호출 규칙은 괄호 바로 안 인수만, 지역 변수 `text =`도 잡힘)는 L-1 범위를 줄이지 않는 구현 해석 |
| N-C15 | (다) | `tests/unit/localization/test_core_catalogs.gd`(L10N-T03) | — | 다른 작업자 코드가 카탈로그에 없는 키를 쓰면 실패(의도) — 정본 그대로. 미리 넣은 키 목록은 진행 기록 |
| N-C16 | (다) | `localization/en/brand.json` `core.brand.slogan`(임시 영문안, note TODO) | — | OD-20 미결정 — WF-01대로 en 화면 슬로건 줄 처리는 P1-E 몫 |

### 3.4 P1-D (`PHASE1_NOTES_D.md`)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| N-D01 | (가) | `core/application/world/progress_snapshot.gd:12-19`, 호출 `world_manager.gd:29`·`:40`·`:45`·`:60`, `stage_manager.gd:47`·`:63`·`:90`, `game_manager.gd:95`·`:150` | ARCHITECTURE §5.14.4 아래 한 줄 | P1 진행 읽기 = 임시 다리 `ProgressSnapshot`(`get_data().to_dict()`만 읽음, 저장을 고치지 않음 — SM-3 그대로). 병합 뒤 `ProgressView`(N-B18) 질의가 생겼으므로 통합은 D44-7 정리 대상으로 적음 |
| N-D02 | (가) | `core/domain/module/module_candidate.gd:1`, `resolution_plan.gd:7-10`, `core/domain/module/schema/schema_issue.gd:1`, `dependency_resolver.gd:13`, `core/application/module/module_service.gd:76-81` | ARCHITECTURE §3.3 "그 밖의 클래스", MODULE_SYSTEM §5.4 | 정본 내부 모순 정정: domain `DependencyResolver`의 시그니처가 application 타입을 쓰면 R-2 위반 → `ModuleCandidate`·`ResolutionPlan`은 domain/module, `ResolutionPlan.issues` 원소 = domain `SchemaIssue`(ModuleService가 파일 이름을 붙여 `ModuleIssue`로 옮김) |
| N-D03 | (가) | `core/domain/module/schema/lex_issue.gd:9`·`:12-13`, `strict_json_scanner.gd:41-93` | MODULE_SYSTEM §3.5.3 `LexIssue` | 필드 `json_path`(P-7 "모든 문제에 json_path") — 문제가 있을 때만 계산 |
| N-D04 | (가) | `core/domain/module/registered_world.gd:14`, `module_service.gd:297-299` | MODULE_SYSTEM §5.3 `RegisteredWorld` | `stages: Array[StageDefinition]`(manifest.stage_list 순서) — `register(entry)` 하나로 스테이지 조회를 채우는 유일한 통로 |
| N-D05 | (가) | `core/domain/module/world_registry.gd:6`·`:46-47`, `world_definition.gd:105-106` | MODULE_SYSTEM §5.3 주석 | `get_cosmetic()`·`get_achievement()`는 반환 타입(domain/progression, P4)과 함께 P4에 더한다 — P1 계약(ARCHITECTURE §5.14)에 나오지 않음. NsId 중복 판정은 world.json의 id로 이미 함 |
| N-D06 | (가) | `core/application/module/module_validator.gd:31-32`·`:66-67`(`validate_set` = 빈 스텁) | MODULE_SYSTEM §5.2 아래 한 줄 | P1 생성자 `_init(blocks, mechanics, asset_keys: AssetKeyTable, probe, logger)` — CoreCatalogIndex·ModuleScriptRules·StageSolutionChecker는 P4 타입이라 P4에 계약 시그니처로 맞춘다(ARCHITECTURE §13 P1 = manifest·world 수준). 계약의 `AssetKeyCatalog`는 DATA_MODEL §14 이름 `AssetKeyTable`로 정정(문서 간 표기 불일치). P1 검사 그룹·P4로 남긴 그룹을 적음 |
| N-D07 | (다) | `core/domain/module/schema/schema_reader.gd:376`(`is_loc_key`) ↔ `core/domain/localization/loc_key.gd:20`(`is_valid`) | — | 같은 규칙 두 벌 — 병합으로 합칠 수 있게 됨. D44-7 정리 대상과 같은 종류(Queen 목록에 더할 후보) |
| N-D08 | (다) | `core/domain/module/module_manifest.gd:11`(`LEARNING_CATEGORIES`), `core/data/learning/`(`.gitkeep`뿐) | — | DATA_MODEL §8.5 Core 파일(`categories.json`)이 아직 없어 상수로 옮김 — 데이터 파일이 생기면(P4) 주입 또는 일치 테스트. 정본 변경 없음 |
| N-D09 | (가) | `module_service.gd:286-291`·`:304-308`·`:324-325` | MODULE_SYSTEM §1.4 아래 한 줄 | 등록 순서 = 카탈로그 → 레지스트리(해제가 없으므로 마지막). 검증 통과 뒤 카탈로그 등록 거부 = 격리 + `CORE_VALIDATOR_FAULT`(details.stage = register_catalogs), 레지스트리 거부면 `unregister_source`로 되돌림(I-3) |
| N-D10 | (나) | `module_service.gd:157-166`(`report_runtime_issue`마다 `_write_report()`) | — | MODULE_SYSTEM §4.1 "같은 실행 안 최대 1초에 1회로 묶음"을 P1은 하지 않음(아래 §1 Q-7) |
| N-D11 | (가) | `world_manager.gd:117`, `stage_manager.gd:139-148`, `schema_reader.gd:357`(`is_always_open`), `core/domain/progression/unlock_status.gd:6-7` | ARCHITECTURE §5.14.4 "P1 골격" 줄 | P1 잠금 판정: 월드 = 저장 `unlocked`(SV-4) ∨ "언제나 열림" UnlockSpec, 스테이지 = 완료 ∨ (unlock 없음 → 첫 스테이지 열림·바로 앞 완료, DATA_MODEL §7.2) ∨ "언제나 열림". 그 밖 조건은 잠금(P4 평가), `unmet`·`assumed` 빈 값 |
| N-D12 | (가) | `core/infrastructure/module/res_module_source.gd:18`·`:24` | ARCHITECTURE §5.5 아래 구현 메모 | `ResModuleSource(root = "res://modules", source_id = &"builtin", trust_level = &"builtin")` + `get_root()`(포트 밖) — 기본값은 정본 그대로, 테스트가 견본 루트를 external로 읽게 |
| N-D13 | (나) | `stage_manager.gd:28-30`·`:68-69`, `game_manager.gd:222-228` | — | `check_open`의 `world_unavailable` = "월드가 레지스트리에 없음"만 — 이번 실행 진입 실패는 `enter_stage`(T7)가 `WorldManager.check_enter`로 보충. `check_open`만 부르는 쪽(스테이지 선택 화면 등)은 런타임 unavailable을 못 봄(아래 §1 Q-8) |
| N-D14 | (나) | `game_manager.gd:270-282`·`:497-506` | — | T10 실패 코드 칸 "`stage_locked`(다음이 잠김 → HUB로)"보다 넓음: `check_open`·`open_stage`의 **어떤 실패**도 `stage_locked`, 허브에 못 들어가면 WORLD_MAP, `world_unavailable` 런타임 확인 없음(P1-F 확인 — 메모는 일치로 적음, 아래 §1 Q-9) |
| N-D15 | (가) | `game_manager.gd:415-434`·`:510-516` | ARCHITECTURE §5.14.2 T18 | 표에 없던 두 경우: TEST_SCENE 실패 → `main_menu()`, PUZZLE 실패의 "이전 Flow의 Route" = HUB·PUZZLE·RESULT → 허브(못 들어가면 월드맵), WORLD_MAP → 월드맵, MAIN_MENU·BOOT → 메인 메뉴 |
| N-D16 | (가) | `game_manager.gd:24`·`:448-449`·`:488-489` | ARCHITECTURE §5.14.2 T12·T13 | 정본 내부 모순 해소: T12 현재 Flow = WORLD_MAP·HUB인데 T13은 "돌아올 때 `back_to_main_menu()`"(시험 씬 중 Flow = MAIN_MENU) → "마지막 전환이 TEST_SCENE이고 Flow = MAIN_MENU"일 때도 허용 |
| N-D17 | (가) | `game_manager.gd:421-422`(`args = {notice_key: "core.module.resting.title", world_id}`), `localization/{ko,en}/module.json:8` | ARCHITECTURE §5.14.2 T18 | HUB 실패 토스트는 GameManager가 직접 보내지 않고(의존에 EventManager 없음) 대체 `world_map()` Route의 `args.notice_key`로 월드맵 화면이 띄운다 — 아이가 보는 결과는 같다 |
| N-D18 | (가) | `game_manager.gd:33`(`TEST_SCENE_PROFILES`)·`:330-332` | ARCHITECTURE §5.14.2 T13 | "디버그·test 프로필" = `AppConfig.profile ∈ {debug, test, dev_scene}`(F6 단독 실행도 디버그 빌드 전용 프로필), 그 밖 `not_allowed` |
| N-D19 | (다) | `strict_json_scanner.gd:7`·`:20`, `validation_options.gd:19-25` | — | MODULE_SYSTEM §3.5.3·§3.5.4 그대로 구현. MT-100~106은 P4 ID라 태그하지 않고 같은 사례를 태그 없는 테스트로 고정 |
| N-D20 | (가) | `core/infrastructure/resource/resource_manager.gd:26`·`:132-135` | ARCHITECTURE §5.14.6 RM-2 | `release_scope(&"core")`는 언제나 무시 + WARN — 포트에 "앱 종료" 신호가 없으므로 앱 종료 = ResourceManager 객체 해제 |
| N-D21 | (가) | `core/application/module/module_report_sink.gd:1-7`, `core/infrastructure/module/file_module_report_sink.gd:2-18`, `module_service.gd:353` | MODULE_SYSTEM §5.1(새 `ModuleReportSink` 블록), ARCHITECTURE §10.1 | 이름만 있던 보고 출구: `@abstract write(report) -> Error`, 실구현 `FileModuleReportSink(path = "user://logs/module_report.json")` + `report_path()`. held 인스턴스·테스트는 null(쓰지 않음) |
| N-D22 | (가) | `res_module_source.gd:52`·`:69-71`, `module_validator.gd:231` | MODULE_SYSTEM §3.4.2 `JSON_BOM` 행 | 실측 정정: Godot 4.7.2 UTF-8 해석은 BOM을 **조용히 지운다**(거부하지 않음) → 출처가 BOM을 U+FEFF로 남겨 검증기가 `JSON_BOM`을 낸다(CoreDataLoader도 같음 — P1-C 실측) |
| N-D23 | (다) | `core/domain/stage/stage_definition.gd:1-6`(같은 폴더 다른 스텁 무변경) | — | ARCHITECTURE §13.0 "P1은 필드·from_dict만 실제" 그대로 |
| N-D24 | (가) | `res_module_source.gd:110-115`(`inspect_scene` = `ok=false` + `not_implemented`), `godot_module_probe.gd` 없음 | ARCHITECTURE §5.5 아래 구현 메모 | 씬 보안(G10)·로드 검사는 P4 — P1 부팅 검증은 `inspect_scene()`·ModuleProbePort를 부르지 않고 `AppServices.module_probe`는 P1에 null이어도 된다(§13 P4 산출물) |
| N-D25 | (나) | `module_service.gd:50`·`:365-366`(`_root_of(dirs)` = 첫 모듈 디렉터리의 부모, 0개면 "") | — | 보고 `sources[].root`를 포트로 알 수 없어 추정 — 포트에 `get_root()` 추가 요청(포트 변경 = Queen, 아래 §1 Q-10) |
| N-D26 | (가) | `schema_issue.gd:39-70`, `module_manifest.gd:41`·`:217`, `world_definition.gd:46`·`:270`, `stage_definition.gd:34`·`:94` | DATA_MODEL §14 머리 | `from_dict(d) -> Result`는 문제를 모두 모으는 `parse(d, issues…)`의 감싸개 — 오류가 있으면 `failure(첫 오류)` + 나머지를 `warnings`(args.severity로 구별), 없으면 `success(value)` + 경고 |
| N-D27 | (가) | `tests/unit/infrastructure/resource/test_resource_manager.gd:48-49`·`:74-75` | TEST_PLAN §3.9 LK 머리(N-C12와 같은 줄) | LK-T08·T09 실제 위치를 적음 — 판정은 위치를 보지 않는다 |
| N-D28 | (가) | `core/application/stage/stage_session.gd:24-25`·`:93`·`:98`, `core/application/game/route.gd:44`·`:84`, `game_state.gd:19`, `module_record.gd:41`·`:46`, `module_load_report.gd:18-20`·`:67-89`, `module_manifest.gd:223-240`, `world_definition.gd:238-263`, `stage_definition.gd:89` | ARCHITECTURE §5.14.2(GameState·Route)·§5.14.5(StageSession), MODULE_SYSTEM §5.1(ModuleRecord), DATA_MODEL §14 머리 | 계약 밖 보조를 실제 시그니처로 옮김(R1 API-USE 6건 중 4건의 원인): `StageSession._init(...)`·`get_serial()`·`mark_closed()`(StageManager만 만든다), `Route.kind_name(p_kind)`(정적)·`puzzle()`이 `transition = tile_flip`·world_id·stage_id를 채움, `GameState.overlay_name(overlay)`, `ModuleRecord.is_registered()`·`sort_issues()`, ModuleLoadReport·ModuleManifest·WorldDefinition·StageDefinition 조회 보조 |
| N-D29 | (나) | `stage_definition.gd:35`(→ `SchemaReader`), `world_registry.gd:11`·`:33`(→ `StageDefinition`) | — | domain 하위 폴더 순환 `domain/stage` ↔ `domain/module` — ARCHITECTURE §2.2 "순환을 피한다"와 어긋남, 풀려면 `SchemaReader`를 Queen 소유 domain/common으로(아래 §1 Q-11) |
| Q-D1 | (다) | `tests/unit/application/ports/test_port_contracts.gd:73-78`(병합 뒤 `61e2d98`에서 `STAGE_MISSING_FIELD` 단언으로 바뀜) | — | 해결됨 |
| Q-D2 | (다) | — | — | D44-7(ProgressSnapshot ↔ ProgressView 통합 = 정리 대상) |
| Q-D3 | (다) | — | — | 항목별 행(N-D02·04·05·06·13·14~17·25)으로 처리 |
| Q-D4 | (다) | `presentation/app/composition/`(`.gitkeep`뿐 — 조립 아직 없음) | — | P1-E 인계 사항(단계 2 지시 §2가 이미 나열) |
| Q-D5 | (다) | — | — | vault 적립 여부는 Queen |

### 3.5 단계 2 지시 §1 결정 (D-044·D-045)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| D44-1 | (가) | `core/application/save/save_manager.gd:140-141`(아직 `toast_requested` emit — 이 지시에 따라 P1-E가 지우는 중, 충돌 아님) | ARCHITECTURE §5.14.7 `SaveLoadResult.notice_key`, WF-14 §4, UI_UX_SPEC §10.3 | 불러오기 안내 표시 경로 = `notice_key` 하나, 메인 메뉴가 처음 열린 뒤 셸이 1회. 실행 중 저장 실패 토스트는 그대로 |
| D44-2 | (다) | `tests/support/fake_platform.gd`(SD-T26 준비) | — | SD-T26 → P1-E. TEST_PLAN은 담당자를 적지 않으므로 변경 없음 |
| D44-3 | (다) | `tests/fixtures/saves/v1/` | — | 정본 표기가 이미 `saves/` |
| D44-4 | (가) | `tests/integration/localization/test_localization_flow.gd` | TEST_PLAN §3.8 IT-LO-08 아래, §6.2 REQ-PROC-114 행 | IT-LO-08 = 부분 통과, 실제 화면 검사를 P1-E가 더해야 완전 통과 |
| D44-5 | (가) | `assets/fonts/`(Jua·Pretendard), `tests/unit/localization/test_font_coverage.gd` | UI_UX_SPEC §7.4(확정 문단·실측 글자 범위) | 제목·버튼·블록 = `FontVariation(Jua → Pretendard)`, 본문·숫자 = Pretendard, `allow_system_fallback = false`, 얕은 `duplicate()` 금지. 결과: 동봉 글꼴에 없는 기호(`✕`·`⭐`·`↶`·`⟳`)는 아이콘으로(주의 한 줄) |
| D44-6 | (가) | `core/application/event/event_manager.gd`, LK-T10 | ARCHITECTURE §4.4·§15 U-AR-11, TEST_PLAN LK-T10 | 구독은 메서드 Callable만(람다 금지 — 실측 확인). 정적 규칙은 단계 3 검토 뒤 Queen |
| D44-7 | (가) | `core/application/world/progress_snapshot.gd`, `core/application/localization/json_catalog_loader.gd` | ARCHITECTURE §5.14.4·§10.1(정리 대상 표시) | ProgressSnapshot ↔ ProgressView, JsonCatalogLoader 어휘 검사 ↔ StrictJsonScanner를 "정리 대상"으로 정본에 표시(이번에 고치지 않음) |
| D-045 | (가) | — | TEST_PLAN §5.7(새 절)·§6.2 REQ-PROC-113·114 행 | 변형 실행 규칙 VR-1~5(같은 공개 계약 경로·견본 모듈, 이름·태그 그대로 + 머리 주석, 공개 API만, "변형 실행" 표, 원형 재실행 Phase를 그 Phase 게이트 요구에 포함, 불가능하면 "전제 없음")와 P1 후보 IT-SL-01(원형 P4)·IT-LO-03(원형 P3) — 실제 변형 여부는 P1-E 확정 |

---

## 4. 수정 라운드 반영 (P1-H(Queen 배정), 2026-11-29)

> 입력: `PHASE1_NOTES_FX1.md` "정본 변경 요청" 1~17 · `PHASE1_NOTES_FX2.md` R-1~R-9 · `PHASE1_NOTES_FX3.md` CR-1~CR-16 · `PHASE1_FIX_LIST.md` F-11~F-19와 끝의 Queen 결정 줄 · BRIEF D-048 C-1~C-6. 기준 커밋 `86b2fa9`(수정 라운드 FX-1·FX-2·FX-3·F-20 병합 뒤). "확인한 코드" 열은 이 커밋의 파일:줄이다 — 요청 문장을 작업자 메모가 아니라 **병합된 코드**와 대조했다.
> 판정: **반영** = 코드와 맞고 원문·기존 계약 의미를 줄이지 않아 정본에 적음(문구를 코드에 맞춰 고친 곳은 "요지"에 적음) · **불일치** = 요청 문장이 지금 코드와 달라 반영하지 않음 · **Queen 판단** = 의미 축소 의심·정본 밖 대상 등 — 고치지 않고 선택지를 적음 · **해당 없음** = 정본 문서가 아닌 대상(도구·테스트·작업 메모).

### 4.1 항목 표

| 요청 ID | 판정 | 확인한 코드(파일:줄) | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| FX1-1 | 반영 | `core/infrastructure/platform/instance_lock.gd:140-144`(`read_owner` — `owner.json`, 없거나 깨졌으면 `.tmp`) · `:200-215`(`_write_owner` — 없거나 깨진 자리는 직접 쓰고 tmp 삭제, 삭제·rename `_retry`) · `:243-252`(3 × 50 ms) | ARCHITECTURE §5.8 LK-2 | 하트비트 재시도·소유 기록 = `owner.json` 또는 tmp·기록이 비는 순간 없음(처음 잡을 때 `_take`도 같은 길 — 괄호로 보충) |
| FX1-2 | 반영 | `instance_lock.gd:66-70`(판정에 `read_owner`) | ARCHITECTURE §5.8 LK-3 | "`owner.json`이 … 없거나 깨짐" → "소유 기록(…)이 …" |
| FX1-3 | 반영 | `instance_lock.gd:74-82`(token 재확인 후 `_remove_lock_dir`) · `:271-280`(`include_hidden = true`로 파일 전부 삭제 → 디렉터리 삭제, 하위 디렉터리면 삭제 실패) · `:106-114`(해제도 같은 함수) | ARCHITECTURE §5.8 LK-4 | 회수·해제 = 잠금 디렉터리 안 파일 전부(숨김 포함) → 디렉터리, 밖은 불변, 하위 디렉터리 있으면 `lock_reclaim_failed`, 링크는 링크만 |
| FX1-4 | 반영 | `instance_lock.gd:93-102`(쓰기 실패해도 true) · `:117-119`·`:260-266`(`set_fault_injector`, 단계 `:212`·`:215`·`:219`) | ARCHITECTURE §5.8 LK-7 끝 | 일시 실패 = 잃음 아님 + 다음 하트비트가 되살림 + 테스트 훅 이름 |
| FX1-5 | 반영 | `instance_lock.gd:140-144` | DATA_MODEL §12.1 트리 `owner.json` 줄 | tmp가 소유 기록일 수 있음(LK-2 가리킴) |
| FX1-6 | 반영 | `core/application/save/save_manager.gd:512-519`(`_corrupt_suffix` — `corrupt-<t>`·`-tmp`·`-bak`) · `:120-123` | DATA_MODEL §12.1 트리 `corrupt` 줄 | "읽을 수 없던" → "읽었지만 쓸 수 없던"(열 수 없는 파일은 보관하지 않으므로 — FX1-7) + TEMP·BACKUP 이름 |
| FX1-7 | 반영(문구 보정) | `save_manager.gd:93-113`(순서대로 읽고 정상본에서 멈춤, `io_error`는 보관 없이 넘어감) · `:115-118`(열 수 없음 → `_finish_unavailable`) · `:120-123`(되살리기 쓰기 **전에** 못 쓴 사본 전부 보관 — 정상본을 찾았어도) · `:333-368`(못 씀 = 크기·파싱·형식·마이그레이션·검증) | DATA_MODEL §12.5 "손상 복구 순서" | 요청 문장은 "모두 실패하면 … 전부 보관"이었으나 코드는 **되살린 경우에도** 못 쓴 사본을 보관한다(`:122`가 `chosen` 판정보다 앞) → "되살렸든 새로 시작했든"으로 정확화. 실패 종류에 마이그레이션 실패(`save_migration_failed`)를 더함. 원문 "손상 시 처리" 축소 없음(보관 범위가 넓어짐) |
| FX1-8 | 반영 | `core/application/save/settings_service.gd:49-65`(PRIMARY, 없으면 TEMP의 `io_error` → `_unavailable`, 기본값) · `:97`·`:209-211`(쓰기 0) | DATA_MODEL §12.4 읽기 세부 끝 | 설정 파일 열 수 없음 = 기본값 메모리 전용, 그 실행 쓰기 0, WARN 1회 |
| FX1-9 | 반영 | `core/infrastructure/save/file_save_storage.gd:99-105`(`current == FP_UNREADABLE` → `ERR_FILE_ALREADY_IN_USE`) · `save_manager.gd:400-406`(쓴 뒤 `FP_UNREADABLE`이면 충돌 아님) | ARCHITECTURE §5.4 `write_text_atomic` 주석 | 이 오류값의 두 뜻과 가르는 쪽(SaveManager) |
| FX1-10 | 반영 | `file_save_storage.gd:13-14`·`:60-63`·`:127-129`·`:199-208`(`_open_read` — 첫 시도 + 3 × 50 ms, 실패 주입 없음) | ARCHITECTURE §5.4 아래 구현 메모 `FileSaveStorage` 항목 | 읽기 열기 재시도 |
| FX1-11 | 반영(문구 보정) | `save_manager.gd:400-408`(③ 단서 — `ERR_FILE_CANT_OPEN`·`save_write_failed`) · `:409`·`:421-435`(④ `_remember_after_failed_write`) · `:115-118`(불러오기 때 `FP_UNREADABLE` → SM-11) | ARCHITECTURE §5.14.7 SM-7 ③·④·끝 | C-1·C-2 그대로. 코드에 맞춘 보정: 지금 지문 = 기억 또는 `FP_UNREADABLE`이면 그대로(경고 없음, `:423-424`), `FP_ABSENT`인데 TEMP ≠ 쓰려던 텍스트면 경고 없이 그대로(`:425-429`) — WARN `save_fingerprint_kept`는 PRIMARY가 다른 내용일 때만(`:434`). Queen Q-FX1-2(실행 중 열 수 없음 = SM-5) 함께 적음 |
| FX1-12 | 반영 | `save_manager.gd:438-457`(`_enter_conflict` — `save_conflict` 뒤 `aerr != OK`면 `_report_failure(save_write_failed)`) · `:475-480`(더러움 표시) · `:461-470`(다음 저장 = 같은 사본) | ARCHITECTURE §5.14.7 SM-8 끝 | F-02. `save_failed` 두 번(사실이 둘)도 적음 |
| FX1-13 | 반영 | `save_manager.gd:162-173`(`_finish_unavailable`) · `:225-231`(디바운스 안 걸음) · `:241-247`·`:264-268`(`ERR_UNAVAILABLE`) · `:276-302`(초안·위치 메모리만) · `:308-313`(`save_unavailable`) · `:176-185`(`is_read_only()` 거짓 → `read_only_changed` 없음) · `presentation/menus/main_menu/main_menu_screen.gd:62-68`·`:178-185`(F-20 원인별 키) | ARCHITECTURE §5.14.7 SM 표 새 행 **SM-11** | C-2 + Q-FX1-1(정상본 앞 TEMP·BACKUP도). 요청 문장의 "메인 메뉴가 '새 버전' 문구를 띄우지 않게"는 F-20 병합 뒤 코드에 맞춰 "메인 메뉴 저장 상태 줄은 원인별(충돌 → 열 수 없음 → 새 버전)"로 바꿔 적음(F-18 문구 맞춤) |
| FX1-14 | 반영 | `save_manager.gd:220-221`(`is_save_unavailable`) · `:238-247`(`save_now` 반환값) · `:305-313`(`reset_progress`) | ARCHITECTURE §5.14.7 SaveManager 블록 | 새 질의 1줄, `save_now`(`ERR_FILE_CANT_OPEN` 추가)·`reset_progress`·`mark_dirty` 주석 |
| FX1-15 | 반영 | `save_manager.gd:166`(`status = &"unavailable"`) · `:42`·`:167`(키) · `:512-519`(보관 이름) — 참고: `core/application/save/save_load_result.gd:4`의 **코드 주석**은 아직 옛 `status` 목록(동작과 무관 — 코드 주석 정리는 FX 소유자 몫) | ARCHITECTURE §5.14.7 `SaveLoadResult` | `status`·`preserved`·`notice_key` 값 목록 |
| FX1-16 | 반영 | `settings_service.gd:9-11`·`:58-65`·`:97`·`:116-118`(`is_read_only`는 M-5만) | ARCHITECTURE §5.14.8 SettingsService 읽기 규칙 주석·`is_read_only` 주석 | C-2 설정 쪽 |
| FX1-17 | 해당 없음 | `tests/integration/save/test_save_conflict_and_fingerprint.gd`(SD-T29 계획 기대 ①~⑤ 불변 — 바뀐 것은 계획 행 밖 보조 단언) | — | 요청 자체가 "(선택) 바꿀 필요 없음" — TEST_PLAN 변경 없음 |
| F-12 | 반영 | `core/application/save/save_file_names.gd:15-17`(KEEP 3·1·1)·`:95`(`prune_victims`) · `file_save_storage.gd:157`·`:170`·`:257-263` · `tests/support/in_memory_save_storage.gd:235` | ARCHITECTURE §5.4 아래 구현 메모(새 글머리) | Queen D-046 Q-2 (a): 보관본 개수 규칙은 포트 구현이 지킨다("정책은 SaveManager" 주석의 예외 하나로 명시), `corrupt` 가족은 지우지 않음 |
| F-18 | 반영 | 위 FX1-7·11·12·13 행의 코드 | DATA_MODEL §12.5 · ARCHITECTURE §5.14.7 SM-7·SM-8·SM-11·`SaveLoadResult` | F-01·F-02 반영 뒤 문구를 코드와 다시 맞춤 = 위 행들(특히 FX1-7 "되살렸든 새로 시작했든", FX1-11 경고 조건, FX1-13 메인 메뉴 원인별) |
| FX2 R-1 | 반영 | `core/domain/module/schema/strict_json_scanner.gd:63-67`(문자열 안 날 제어 문자 — 문자열마다 첫 위치 `first_inside`) · `:102-107`(문자열 밖 공백 아닌 제어 문자) · `:226-227`(`U+%04X`) · `core/application/module/module_validator.gd:241-247`(`resolves_strict` — 어휘 단계, `details.detail`) · `:265-267`(메시지 틀) | MODULE_SYSTEM §3.4.2 `JSON_PARSE_ERROR` 행 | Queen Q-FX2-1(코드 재사용 — 코드 표·157·M6 불변). 단계 칸 `B · B*`(가장 이른 단계 B 그대로라 §3.4 개수 요약 불변) |
| FX2 R-2 | 반영 | `strict_json_scanner.gd:155-190`(`_decode_key` — 서로게이트 쌍 합치기 `:183-186`, 짝 없는 반쪽·NUL은 글자로 만들지 않음 `:191`) · `:289-310`(`_Lines` — 첫 문제 때 줄바꿈 목록 + 이분 탐색) · `:326`(제어 문자 커서) | MODULE_SYSTEM §3.5.3 `LexIssue.code` 주석·첫째·둘째 글머리 | 원문 표기 오류(둘째 키가 풀린 글자로 찍혀 `"a"`와 `"a"`) → `"a"`와 `"\u0061"` 정정 포함. 선형 시간(A-10)·서로게이트(A-09)·제어 문자 커서(A-13). 상한 없음 → U-MS-19 가리킴 |
| FX2 R-3 · Q-FX2-2 | 반영(결정 기록) | `strict_json_scanner.gd:33-122`(상한 없이 모두 기록) | MODULE_SYSTEM §14.1 새 **U-MS-19** · §3.5.3 둘째 글머리 끝 | 요청은 "Queen이 채택할 때만" — Queen 결정(FIX_LIST 끝 줄) = **P4에서 결정** → 정본 U 항목으로만 적음(규칙 추가 없음) |
| FX2 R-4 | 반영 | `core/domain/module/module_manifest.gd:9`·`:129-138`(`/` 포함 또는 `manifest.json`이면 `MANIFEST_BAD_VALUE`) | DATA_MODEL §9.2 필드 표 `world_file` 행 검증 칸 | 문서 간 불일치 정정(MODULE_SYSTEM §2.1 "루트의 `.json`"이 정본). 요청의 이유 문구 "하위 폴더는 내보내기 필터 `modules/*/*.json` 밖"은 쓰지 않음 — `.json`은 필터 없이도 PCK에 들어가고(TECH_SPIKE_REPORT §6, ARCHITECTURE §10.2 표) 실제 필터에 `modules/*/stages/*.json`도 있어 근거로 부정확 → §2.1 최상위 허용 항목을 근거로 |
| FX2 R-5 | 반영 | `core/application/ports/module_source_port.gd:9` · `core/infrastructure/module/res_module_source.gd:19`(`trim_suffix("/")`)·`:24-26` · `tests/support/in_memory_module_source.gd:32` · `core/application/module/module_service.gd:50`(`sources[].root = get_root().trim_suffix("/")`) | ARCHITECTURE §5.5 `get_root()` 주석 · §5.5 아래 구현 메모 | 예 `"res://modules/"` → `"res://modules"`(DATA_MODEL §13 예와 같게), "포트 밖" → 포트 메서드, 추정 함수 삭제 |
| FX2 R-6 | 해당 없음(Queen 처리 확인) | `tests/unit/application/ports/test_port_contracts.gd:8`(PORTS 표에 `get_root` 있음) | — | 테스트 파일(Queen 소유, Q-FX2-3) — 이미 반영됨 |
| FX2 R-7 | 반영 | `core/application/game/game_manager.gd:267-283`(`check_open` → `_runtime_world_check` → `open_stage` 실패 code 그대로, WARN, `close_stage(&"leave")`, `_hub_or_map`) · `:511-516` · `:524-531` | ARCHITECTURE §5.14.2 전이표 T10 실패 코드 칸 | F-03. 이동 = HUB(지금 월드에 못 들어가면 WORLD_MAP) |
| FX2 R-8 | 반영 | `core/domain/save/progress_view.gd:76-77`(`get_stage_attempts`) · `:170-171`(`is_tutorial_done`) | ARCHITECTURE §5.14.7 `ProgressView` 블록 | 질의 30 → 32개 |
| FX2 R-9 | 반영 | `core/application/world/`(`progress_snapshot.gd` 없음) · `world_manager.gd:97-99` · `stage_manager.gd:47`·`:90` | ARCHITECTURE §5.14.4 끝 "P1 진행 읽기" 글머리 · §10.1 트리 `world/` 줄 | F-06 — 임시 다리 삭제 반영(D44-7 정리 대상 하나 해소) |
| F-13 · B-06 나머지 | 반영(결정 기록) | `core/infrastructure/logging/engine_error_capture.gd:11`·`:54-59`·`:70-93`(`_suppress_depth`·`_forwarding` — 스레드 구분 없음) | ARCHITECTURE §5.10 코드 블록 아래 "스레드 한계" · §8 "알려진 한계" · §15 새 **U-AR-25** | Queen D-046 Q-5 (a) + FIX_LIST 끝 줄 "B-06 나머지·F-13 = P3 결정" |
| F-15 | 반영 | `core/application/module/module_service.gd:157-166`(`report_runtime_issue`마다 `_write_report()`) | MODULE_SYSTEM §4.1 "언제 쓰나" | Queen D-046 Q-7 (a): P1 즉시 쓰기, 1초 1회 묶음은 P4 |
| F-16 | 반영 | `game_manager.gd:212-231`(T7 — `check_open` 뒤 `_runtime_world_check`) · `:267-271`(T10 같은 확인) · `core/application/stage/stage_manager.gd:28-30`(생성자에 WorldManager 없음)·`:67-76`(`world_unavailable` = 레지스트리에 없음만) | ARCHITECTURE §5.14.2 GameManager 블록 `enter_stage` 주석 · T10 · §5.14.5 `check_open` 주석 · §15 새 **U-AR-23** | Queen D-046 Q-8 (a), StageManager 의존 추가 = P4 재검토 |
| F-17 | 반영(결정 기록) | `core/domain/stage/stage_definition.gd:35-36`(→ `SchemaReader`, `domain/module/schema/`) · `core/domain/module/world_registry.gd:11`·`:33`(→ `StageDefinition`) | ARCHITECTURE §15 새 **U-AR-24** | Queen D-046 Q-11 (a): 기록하고 P3 결정 |
| FX3 CR-15 | 반영 | `core/infrastructure/logging/file_log_sink.gd:10`·`:23`·`:43-66`(write·close Mutex) | ARCHITECTURE §5.10 코드 블록 아래 `FileLogSink` 글머리 | §5.10에 FileLogSink 줄이 없어 글머리로 더함 |
| FX3 CR-1 | 반영(위치 정정) | `tools/development/layer_check_core.gd:675-677`(R-18 대상 = tests·`main.gd` 밖 전부) · `:700-704`(문자열 판정) · `:764-769`(`.paused =`·`set_pause`) · `:908-929`(`_r18_string_hit` — set 계열·첨자 대입·`call(&"set", &"paused")`) · `tools/development/layer_rules.json` `forbidden_outside["res://presentation/app/main.gd"]`(`property_writes`·`setter_methods`·`set_methods`) | ARCHITECTURE §2.3 금지 표 R-18 행 · §2.4 규칙 요지 JSON·"구현 보충 키" · 알고리즘 8 R-18 · "한계" | 요청은 "§2.4 규칙 표 R-18 행"이나 §2.4에는 규칙 표가 없다 — R-18이 적힌 세 곳(§2.3 표·§2.4 JSON 요지·알고리즘 8)에 같은 내용을 적음. 읽기·사전 키 통과도 코드대로 |
| FX3 CR-2 | 반영 | `layer_check_core.gd:697-699`(이름 문자열 — 문맥 없이) · `:761-763`(`.m` 호출·괄호 없는 참조) · `:885-905`(`_r19_applies` — app·guardian `reset_progress` 예외) | ARCHITECTURE §2.4 알고리즘 8 R-19 · §4.3-2 결정 줄 | 메서드 이름 기준 + 조립한 이름의 한계(리뷰) |
| FX3 CR-3 | 반영 | `tests/fixtures/layer_check/cases.json`(`lc_r18_bypass` `doc_bad` 8 · `lc_r19_bypass` 6) · `tests/unit/tools/test_layer_rules.gd:223`·`:227` | TEST_PLAN §3.11 LC-T26·LC-T27 행 끝 | ID 없는 회귀 견본 표기(케이스 수·ID 불변 — R4 656 그대로 확인) |
| FX3 CR-4 | 반영 | `tests/integration/scene/test_shell_pause.gd:9`·`:70-77`(PAUSABLE 탐침 NOTIFICATION) · `:104`(ES-T12) · `:153`(관찰자 판별력 보조) | TEST_PLAN §3.9 ES-T12 기대 칸 | "호출 기록" → 바깥 관찰(프레임마다 겹침 대조 + 바뀐 순간마다 Main 기록과 짝) |
| FX3 CR-5 | 반영 | `tools/ci/judge_ci.py:421-435`(`check_g1` — phase ≥ 1: commit ≠ nogit ∧ dirty = false, phase 0: warn) | TEST_PLAN §4.2 판정 표 새 행 **G1** · §6.1 G-RULE-2 | Queen D-048 C-5 + Q-FX3-3(nogit도 fail). 판정 행 하나 추가 — 기존 판정을 줄이지 않음 |
| FX3 CR-6 | 반영 | `judge_ci.py:10`·`:519`(`selftest_c8_live`)·`:573-574` · `tests/fixtures/ci_selftest/`(`c8_*` 13 · `self_w1_*` 4 · `self_g1_*` 4, `expected.json` `self_id: null`) | TEST_PLAN §4.5 "기록 재생" | C8 살아 있는 견본·W1·G1 견본 |
| FX3 CR-7 | 반영 | `tools/ci/save_gate_evidence.py:2-11`(복사 5개·경로 지우기·`evidence.json` SHA-256·거부 조건·표식 줄)·`:21-22` | TEST_PLAN §4.3 "게이트 증거로 남길 때" | `results.xml` 복사 → SHA-256만(요약 산출물만 — 수정 라운드 지시 §3), `planned_tests.json` 추가(Q-FX3-2). 증거 보존 범위 축소 아님 — 큰 파일은 해시로 고정(§4.4-4와 같은 방식) |
| FX3 CR-8 | 반영 | `tools/ci/check_required_tests.py:14`·`:114`(`last_gate_planned`)·`:236`·`:250`(WARN) | TEST_PLAN §5.3 마지막 글머리 | 주체 "추출기" → C8, 필드·경고 줄, 판정 불변 |
| FX3 CR-9 | 반영 | `tests/ui/test_shell_windowed.gd:151-156`(`@test-id IT-LO-08` — 창 모드) · `tests/integration/localization/test_localization_flow.gd:164`(보조, 태그 없음) · `tools/ci/extract_planned_tests.py:43-45`·`:126-137`(이름 칸 "(창 모드)" → windowed, 예외 중복이면 WARN) | TEST_PLAN §3.8 IT-LO-08 **이름 칸 "(창 모드)"** · 판정 상태 문단 · §6.2 REQ-PROC-114 | 반영 뒤 추출기를 실제로 돌림(`python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/P1-H/planned_tests.json` — git 무시 폴더): `WARN mode exception for IT-LO-08 is redundant (document already says windowed) — remove it from MODE_EXCEPTIONS` · `PLANNED_TESTS RESULT: PASS total=656 r4=pass` → **Queen이 `MODE_EXCEPTIONS` 줄을 지우면 된다**(Q-FX3-1) |
| FX3 CR-10 | 반영 | `localization/ko/ui.json:35`(24자 — 실측 `len` = 24) · `tests/unit/localization/test_core_catalogs.gd:202` | WF-14 §2 · UI_UX_SPEC §1.4 문체 표 예 · §10.3 저장 실패 행 · ARCHITECTURE §8 표 예 | 같은 문장이 적힌 네 곳을 카탈로그 문장으로(부팅 오류 문장 "어른에게"는 토스트가 아니라 그대로) |
| FX3 CR-11 | 반영(정본 부분만) | `assets/fonts/{Jua-Regular.ttf,Pretendard-Regular.otf,Pretendard-Bold.otf}.import:22`(`allow_system_fallback=false`) · `presentation/ui/theme/theme_factory.gd:7`(대입 없음) · `tests/unit/localization/test_font_coverage.gd:103` | UI_UX_SPEC §7.4 확정 문단 ② | 요청의 "§7.8"은 실제로 §7.4(그 문장이 있는 곳), ARCHITECTURE에는 해당 문장이 없다. "PHASE1_NOTES_E N-E07 정리"는 작업 메모라 고치지 않음(이 지시의 금지 파일) |
| FX3 CR-12 | 반영 | `presentation/audio/audio_manager.gd:6-8`·`:39-41`(`preview_volume`) · `presentation/ui/ui_manager.gd:16-18`(`audio_preview_requested`)·`:221-223`(`preview_audio`)·`:226-231`(`flush_pending`) · `presentation/app/app.gd:199-200`(연결)·`:284-289`(T16 전 `flush_pending`) · `presentation/menus/settings/settings_screen.gd:97`·`:215-224`(저장 실패 토스트 1번, 10 s) | ARCHITECTURE §5.15 UIManager·AudioManager 블록 + 머리 문단 · §4.1 App 일 (4) · WF-11 §1 + 변경 이력 | 코드와 대조하며 같은 블록의 실제 시그니처 차이도 맞춤: `close_modal(screen_id = &"")`·`show_toast(…, seconds = UiTokens.TOAST_SEC)`·`back_unhandled` 신호·`get_toast_keys()`·`auto_scale_for()`·`window_size_override`(CR-16이 가리킴). R1 API-USE 1건(FX3 메모의 `AudioManager.preview_volume()`)이 이것으로 해소 |
| FX3 CR-13 | 반영 | `presentation/app/dev_scene_fallback.gd:1-23`(`ensure` — 디버그 = `dev_services()` → `setup`, 릴리스 = 오류 + 메인 메뉴) · `app.gd:21-30`·`:44-53`(F6 하트비트)·`:114-139`(`dev_services` — held면 설정·저장 I/O 0)·`:142-153`(`dispose_dev_services`)·`:174-179`(창 닫기 해제) | ARCHITECTURE §4.3-3 · §4.1 App 일 (3) | Queen Q-FX3-4 확인 요청 내용 그대로(잠금 held 시 I/O 0은 LK-5와 같은 뜻 — 축소 아님) |
| FX3 CR-14 | 반영 | `tests/integration/scene/test_scene_transition_leaks.gd:45-55`(원본 신호 4개·중계 허용)·`:97`(LK-T03)·`:108`·`:137`(판별력 회귀) | ARCHITECTURE §4.4 EV-1 괄호 | "TEST_PLAN 견본 추가 요청" → 실제 검사 내용 |
| FX3 CR-16 | 반영(위치 정정) | `tests/integration/save/test_save_load_flow.gd:97-116`(창 1920×1080 `window_size` → `window_size_override`, 기대 1.25 상수 `:115`) · `ui_manager.gd:50-54` | TEST_PLAN §5.7 "변형 실행 기록(Phase 1)" 표 IT-SL-02 행 | 요청이 가리킨 "TEST_PLAN §3.7 IT-SL-02 P1 변형 표 '배율 = max(자동, 1.25)'"는 TEST_PLAN에 **없다**(그 문장은 작업 메모 `PHASE1_NOTES_E` 변형 표). TEST_PLAN의 변형 기록 자리는 §5.7 표라 거기에 적음 — 아래 Q-E2 행과 함께 |
| Q-E2 · Q-E7 | 반영(결정 기록) | `tests/integration/save/test_save_load_flow.gd:2`·`tests/integration/localization/test_localization_screens.gd:6`·`tests/ui/test_shell_windowed.gd:8`(머리 "P1 변형 — 원형은 P<n>" 주석) | TEST_PLAN §5.7 변형 실행 기록 표(2행 → 5행, 상태 "확정 대기" → "P1 변형 실행(Q-E2)") | FIX_LIST 끝 "Queen 결정만" 줄 — §5.7 표의 "P1-E 확정 대기"가 낡아 있었다. 원형 재실행 Phase: IT-SL-01·02 = P4, IT-SL-03 = P3·P4, IT-LO-03 = P3, IT-LO-06 = P3·P4·P6 |
| F-11 | 반영 | `project.godot:172-175`(`debug_overlay` F3 — 모든 빌드 공통 파일) · `presentation/`·`core/`에 `debug_overlay`를 읽는 코드 없음(InputManager 반응 = P2) | ADR-0026 개정 이력 **정정 줄**(결정 본문 불변) | Queen D-046 Q-1 (a) |
| F-14 | 반영 | `tests/integration/localization/test_localization_flow.gd:38`(토스트 상자 544 px·2줄로 이미 잼) · `localization/en/ui.json:35` | UI_UX_SPEC §1.3 토스트 행(줄 수 1 → ≤ 2) · WF-14 §2 | Queen D-046 Q-6 (a): ≤ 2줄, en 52자 상한 유지. 기존 "1줄"보다 넓히는 변경이지만 상자 크기(640×80)가 이미 두 줄을 담고 원문에 줄 수 요구가 없다(원문 약화 아님) |
| F-19 | 반영 | `presentation/app/composition/composition_root.gd:26`(`build(config, quit_handler = Callable(), overrides = {})`)·`:14-16`(overrides 키)·`:36`·`:116-152`(개발 인수 — 잠금 전, 디버그만)·`:155-176`(`asset_keys.json` 없음 = null) · `core/application/common/app_services.gd:46-65`(`add_disposer`·`dispose`·`is_disposed`) · `presentation/app/app.gd:57`(`boot(main, services = null)`)·`:157-171`(`shutdown`)·`:232-264`(`--auto-quit=`·`--ui-tour`·`--out=`·`--save-probe`, 릴리스 무시 + WARN) · `presentation/app/scene_manager.gd:160-173`(MAIN_MENU·BOOT_ERROR·TEST_SCENE 밖 = `screen_unavailable`) | ARCHITECTURE §4.1(App 일 (3)·(4) + 새 "App 공개 보조" 문단) · §4.2(`build` 실제 시그니처·overrides·개발 인수·asset_keys, AppServices 블록 `dispose` 3줄) · §6.1(다이어그램 아래 "P1 구현 범위") · §5.14.3 표 아래 P1 Route | Queen Q-E3·Q-E4. `--save-probe`(B-10)도 같은 종류라 함께 적음 |
| F-20 | 반영(결정 기록) | `presentation/menus/main_menu/main_menu_screen.gd:62-68`·`:176-185`(`save_state_notice_key` — 충돌 → 열 수 없음 → 새 버전) · `tests/unit/presentation/menus/test_main_menu_notice.gd` | WF-02 버전·알림 행 · ARCHITECTURE §5.14.7 SM-11 끝 · UI_UX_SPEC §10.3 | FIX_LIST 끝 "F-20 처리(Queen)" — 메인 메뉴 저장 상태 줄이 원인별로 바뀐 것을 정본에 |

### 4.2 BRIEF D-048 C-1~C-6(사전 승인 계약 변경) — 정본에 실제로 적혔는가

반영 전(`86b2fa9`)에는 C-6만 정본에 있었다(ARCHITECTURE v0.9.1 §5.5 `get_root()` 선언). C-1~C-5는 코드에만 있었다 — 이번에 모두 적었다.

| # | 변경 | 코드(확인) | 정본(이번 반영 뒤) |
|---|---|---|---|
| C-1 | SM-7 ④ 지문 재기억 = 디스크 = 쓰려던 바이트일 때만 | `save_manager.gd:409`·`:421-435` | ARCHITECTURE §5.14.7 SM-7 ④ |
| C-2 | "열 수 없음" ≠ "깨짐" ≠ "충돌" — 저장 안 하는 실행 + 보호자 안내 1회, 설정 = 기본값 메모리 전용 | `save_manager.gd:97-101`·`:115-118`·`:162-173`·`:400-406` · `settings_service.gd:49-65` · `localization/{ko,en}/save.json` | ARCHITECTURE §5.4 포트 주석·구현 메모 · §5.14.7 SM-7 ③·**SM-11**·블록·`SaveLoadResult` · §5.14.8 · §8 표 · DATA_MODEL §12.1·§12.4·§12.5 · UI_UX_SPEC §10.3 · WF-14 §4 · WF-02 |
| C-3 | 하트비트 일시 실패가 `owner.json` 없는 상태를 남기지 않음 · 해제/회수 = 잠금 폴더 안 파일 전부 | `instance_lock.gd:140-144`·`:200-215`·`:271-280` | ARCHITECTURE §5.8 LK-2·3·4·7 · DATA_MODEL §12.1 |
| C-4 | R-18/R-19 정적 검사 강화 | `layer_check_core.gd:675-769`·`:885-929` · `layer_rules.json` | ARCHITECTURE §2.3 표 · §2.4 JSON 요지·알고리즘 8·한계 · §4.3-2 · TEST_PLAN §3.11 LC-T26·T27 |
| C-5 | `--phase N` 게이트 = 커밋된 깨끗한 트리에서만 PASS | `judge_ci.py:421-435` | TEST_PLAN §4.2 **G1**·§4.1 C9 행·§6.1 G-RULE-2 · ARCHITECTURE §2.4 CI 순서 |
| C-6 | `ModuleSourcePort.get_root()` 구현 | `module_source_port.gd:9` · `res_module_source.gd:24-26` · `module_service.gd:50` | ARCHITECTURE §5.5(v0.9.1 선언 + 이번 R-5 — 예 표기·포트 메서드) |

### 4.3 요약

- **53행**(FX-1 요청 17 + F-12·F-18 · FX-2 R-1~R-9 + F-13/B-06·F-15·F-16·F-17 · FX-3 CR-1~CR-16 · Q-E2/Q-E7·F-11·F-14·F-19·F-20): **반영 51**(그중 문구를 코드에 맞춰 보정 2 — FX1-7·FX1-11, 가리킨 절을 실제 절로 정정 3 — CR-1·CR-11·CR-16, 결정 기록 5 — R-3/Q-FX2-2·F-13/B-06·F-17·Q-E2/Q-E7·F-20) · **불일치 0** · **Queen 판단 0**(입력 요청 안) · **해당 없음 2**(FX1-17 선택 요청 — 바꿀 것 없음, R-6 테스트 파일 — 이미 Queen 처리). 요청 문장과 병합 코드가 어긋난 곳은 없었다 — 요청 문장이 코드보다 좁거나 가리키는 절이 틀린 5곳은 코드·실제 절에 맞춰 적었다(위 "요지"). 정본 밖 후속(R1 잔여 1건 등)은 §4.4.
- **고친 정본과 새 버전**: ARCHITECTURE 0.9.2 → **0.9.3**(머리 v0.9 → v0.9.3 — v0.9.1·0.9.2가 머리에 빠져 있던 것 포함) · DATA_MODEL 0.7.2 → **0.7.3**(필드·`schema_version` 불변) · TEST_PLAN 0.7 → **0.7.1**(계획 ID·케이스 수 불변 — 추출 656 = 문서 합계) · MODULE_SYSTEM 0.7 → **0.7.1**(코드 157·케이스 163 불변) · UI_UX_SPEC 0.4 → **0.4.1**(WF-02·WF-14 포함) · WF-11 변경 이력 1줄 · ADR-0026 정정 줄(결정 불변).
- **원문 약화 없음 확인**: 넓힌 것 = 손상본 보관 범위(F-01), 토스트 줄 수 1 → ≤ 2(F-14 — 상자가 이미 두 줄), 저장 안 하는 실행 조건(Q-FX1-1). 좁힌 것처럼 보이는 두 곳은 Queen이 이미 정했다: `world_file` = 모듈 루트만(MODULE_SYSTEM §2.1이 원래 정본 — 문서 간 불일치 정정), 게이트 증거의 `results.xml` = 복사 대신 SHA-256(수정 라운드 지시 §3 "요약 산출물만" — 원본은 `build/`, 해시로 고정).

### 4.4 Queen 몫으로 남은 것 (정본 밖 — 이 작업이 고치지 않는 파일)

| # | 무엇 | 근거 | 선택지 | 추천 |
|---|---|---|---|---|
| H-1 | **R1이 `R1 ALL PASS`가 아니다**: `ID-MSCODE-USAGE` 1건 = `PHASE1_NOTES_FX2.md:26`의 GDScript 상수 이름 `MANIFEST_` 계열 토큰 1개, `:48`의 채택되지 않은 대안 코드 이름 `JSON_` 계열 토큰 1개(둘 다 §3.4 모듈 코드가 아님). 작업 메모·검사 스크립트는 이 작업의 금지 파일이고, 정본 §3.4에 가짜 코드를 넣어 통과시키는 것은 거짓 정본 | `docs/_shared/review/r1/check_ids.py`(모든 `*.md`의 대문자 접두 토큰을 §3.4 표와 대조 — 작업 메모 건너뛰기 없음, `check_refs.py:32-36`에는 있음) | (a) R1 `ID-MSCODE-USAGE`가 작업 메모(`PHASE<n>_NOTES*.md`·`*_BRIEF.md`)를 건너뛰게(이미 `check_refs.py`에 같은 판별 함수가 있음) (b) FX-2 메모의 두 토큰을 백틱 밖 꼴로 고침(메모 수정) | (a) — 단계 2 동기화 때 비공식 `§`를 같은 방식으로 처리했다. 정본(설계 문서)의 코드 대조는 그대로 남는다 |
| H-2 | `tools/ci/extract_planned_tests.py`의 `MODE_EXCEPTIONS`(IT-LO-08) 줄 삭제 — 정본 이름 칸에 "(창 모드)"를 넣었으므로 추출기가 `WARN … redundant`를 낸다(실행 확인) | FX3 CR-9 · FIX_LIST Q-FX3-1 | 지운다 / 둔다(경고가 매 실행 남음) | 지운다 |
| H-3 | (참고) `core/application/save/save_load_result.gd:4` 코드 주석의 `status` 목록에 `&"unavailable"`이 없다 — 동작은 `save_manager.gd:166`이 이미 냄, 정본(ARCHITECTURE §5.14.7)은 이번에 적음 | FX1-15 | 다음 저장 코드 손볼 때 주석 맞춤 | 다음 수정 때 |

### 4.5 검사 전후

| 검사 | 전(`86b2fa9`) | 후(이 절을 쓴 트리) |
|---|---|---|
| `python3 docs/_shared/review/r1/run_all.py` | `checks=192 passed=190 findings=2` · `R1 FAIL: 2 findings (CRITICAL 0 / MAJOR 2 / MINOR 0)` — ID-MSCODE-USAGE(FX-2 메모 2토큰) · API-USE(FX-3 메모 `AudioManager.preview_volume()` — 정본에 선언 없음) | `checks=192 passed=191 findings=1 (CRITICAL 0 / MAJOR 1 / MINOR 0) known-excluded=1` · **`R1 FAIL: 1 findings (CRITICAL 0 / MAJOR 1 / MINOR 0)`** — API-USE는 CR-12 반영으로 해소, 남은 1건 = H-1(작업 메모 — 이 작업이 고칠 수 없음) |
| `python3 docs/_shared/review/r2/run_all.py` | Must REQ 457 · owner-exact 456 · nowhere 0 · 글자 수 위반 0/58 · ADR 빠진 절 0 | **출력이 전과 같음**(`86b2fa9` docs를 `build/scratch/P1-H/base/`에 풀어 돌린 출력과 `diff` — 출력 폴더 줄 1줄만 다름), `r2/out/` 변경 없음 |
| `(cd docs/game-design/worlds/sim && python3 verify.py)` | `solutions: 30 mismatch: 0` · `checks: 237 failed: 0` · `ALL OK` | 같음 — **`ALL OK`** |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/P1-H/planned_tests.json`(참고) | — | `PLANNED_TESTS RESULT: PASS total=656 r4=pass` + H-2 경고 1줄, IT-LO-08 `mode: windowed` |
