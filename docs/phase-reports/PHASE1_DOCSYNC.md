# Phase 1 정본 동기화 결과 (P1-F — 2026-11-29)

> P1-F(Queen 배정)가 단계 1 작업 메모 4개(`PHASE1_NOTES.md`·`_B`·`_C`·`_D`)의 N-항목 전부와 `PHASE1_STEP2_BRIEF.md` §1 결정(D-044·D-045)을 **병합된 코드와 대조**해 분류한 표다. 코드·테스트·도구는 고치지 않았다.
> 분류: **(가) 반영** = 구현이 계약에 더한 것(보조 메서드·선택 인수·이름 규칙·실측 세부)이거나 문서 내부 모순·표기 오류 정정 — 정본에 반영 · **(나) Queen 판단** = 의미 변경·축소 의심, 계약(포트) 변경 요청, 다른 작업자 코드와 충돌 — 고치지 않고 선택지를 적음 · **(다) 기록만** = 진행 기록·실측 메모.
> 기준 커밋 `c7c2266`. "확인한 코드" 열은 이 커밋의 파일:줄이다.

## 1. 요약

(작성 중 — 항목 표가 끝나면 채운다)

## 2. 검사 전후

| 검사 | 전(`c7c2266`) | 후 |
|---|---|---|
| `python3 docs/_shared/review/r1/run_all.py` | `R1 FAIL: 2 findings (CRITICAL 0 / MAJOR 2 / MINOR 0)` — API-USE 6건, ID-MSCODE-USAGE 5건 | (작성 중) |
| `python3 docs/_shared/review/r2/run_all.py` | Must REQ 457 · owner-exact 456 · other-doc-only 1(REQ-PROC-005) · nowhere 0 · 글자 수 위반 0/58 · 형식 누락 ADR 0/28 | (작성 중) |
| `(cd docs/game-design/worlds/sim && python3 verify.py)` | (작성 중) | (작성 중) |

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

### 3.4 P1-D (`PHASE1_NOTES_D.md`)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|

### 3.5 단계 2 지시 §1 결정 (D-044·D-045)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
