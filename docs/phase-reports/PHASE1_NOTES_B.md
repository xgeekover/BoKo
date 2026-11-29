# Phase 1 작업 메모 — P1-B 저장·설정·플랫폼 (작업자 메모, 정본 아님)

> 이 파일은 P1-B가 단계마다 진행 상황과 "정본과 다르게 한 곳"을 적는 작업 메모다. 정본(ARCHITECTURE·DATA_MODEL·TEST_PLAN·ADR·BRIEF)은 고치지 않았다.
> 형식: `N-Bxx` = 정본과 다름 / 보충 — "정본 §… — 무엇 — 이유 — 제안".

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree가 `bf6a8c9`(브리프 직전)이라 `git merge --ff-only bf42b2c`로 브리프 커밋까지 빨리 감기(문서 1개만 추가) |
| 0. 정본 읽기 | 완료 | WAVE1_BRIEF, PHASE1_PLAN, PHASE1_NOTES(P1-A), BRIEF §8·D-041~043, ARCHITECTURE §2·§4.2·§4.5·§5.4·§5.6·§5.8·§5.14.0·§5.14.7·§5.14.8·§6.1, DATA_MODEL §1.1~§1.5·§5·§11.2·§12·§14, TEST_PLAN §1.3·§1.4·§3.3·§3.7, ADR-0007, UI_UX_SPEC §10.3, WF-14 §4, MODULE_SYSTEM §5.5·SV-1~5 |
| 0. 기준선 CI | 완료 | `tools/ci/run_ci.sh` → `CI_VERDICT RESULT: PASS failed_checks=0`(108 testcase) |
| 1. domain/save | 완료 | SaveData(골격 이어받음)·SettingsData·DocFieldReader·SchemaMigrator·SaveMigrator·SettingsMigrator·ProgressView(골격 이어받음) |
| 2. application/save | 완료 | SaveManager(골격 이어받음 — SM-1~SM-10)·SettingsService·SaveFileNames(N-B02)·SaveLoadResult(그대로) |
| 3. infrastructure | 완료 | save/FileSaveStorage · platform/GodotPlatformAdapter·InstanceLock·SystemClock |
| 4. 테스트 대역 | 완료 | tests/support: FakeClock·InMemorySaveStorage·FakePlatform |
| 5. 테스트 | 완료 | SD-T01~T23·T25·T27~T29 + IT-SL-05·06(서비스 수준) + 계획 ID 없는 보조 테스트. SD-T26은 P1-E로(N-B22) |
| 6. CI | 완료 | `run_ci.sh` PASS(158 testcase) · `--phase 1` 자기 몫 확인(아래 실행 기록) |

## 만든 것

| 계층 | 파일 · 클래스 | 내용 |
|---|---|---|
| domain | `core/domain/save/save_data.gd` `SaveData` | §12.2·§12.3 전 필드, `from_dict`(검증·JSON 정수 정규화·모르는 키 보존 — 최상위·중첩), `to_dict`, `validate()`, `create_default(now)`, `put_draft`(노드 300·합계 200), `set_last_location`, `count_program_nodes`, `trim_drafts`, `schema_field_paths()` |
| domain | `settings_data.gd` `SettingsData` | §12.4 표를 `SCHEMA` 상수로, 관대한 읽기(필드별 기본값 + 경고, ui_scale 자르기), `validate_value`(setting_unknown·setting_out_of_range), 모르는 키 보존 |
| domain | `doc_field_reader.gd` `DocFieldReader` | 타입·범위 검사 읽기 도우미(문제 = `{field, code, detail}`), `normalize_ints` |
| domain | `schema_migrator.gd` `SchemaMigrator` · `save_migrator.gd` `SaveMigrator` · `settings_migrator.gd` `SettingsMigrator` | M-1~M-3·M-7: 순수 단계 함수 사슬(입력 불변·시각은 인수), 오류 코드 5종. 제품 사슬은 v1뿐이라 비어 있음 |
| domain | `progress_view.gd` `ProgressView` | 읽기 전용 질의(아래 N-B18 목록) — 주인 없는 기록 포함(SV-3) |
| application | `core/application/save/save_manager.gd` `SaveManager` | §5.14.7 전부(시그니처 그대로 + 선택 인수 N-B05) |
| application | `settings_service.gd` `SettingsService` | §5.14.8 전부(시그니처 그대로 + 선택 인수 N-B05) |
| application | `save_file_names.gd` `SaveFileNames` | 문서 이름 → 상대 파일 이름·보관본 개수 규칙(N-B02·N-B03·N-B04) |
| infrastructure | `core/infrastructure/save/file_save_storage.gd` `FileSaveStorage` | 원자적 5단계·재시도 3×50 ms·지문·write_aside·preserve_copy·읽기 크기 한도·테스트 훅 `set_fault_injector` |
| infrastructure | `core/infrastructure/platform/godot_platform_adapter.gd` `GodotPlatformAdapter` | PlatformPort 전부(OS·DisplayServer는 이 폴더에만), 잠금은 InstanceLock에 위임 |
| infrastructure | `instance_lock.gd` `InstanceLock` | LK-1~LK-7(디렉터리 배타 생성·owner.json·하트비트·오래됨 판정·token 확인 회수·PID 안 봄) |
| infrastructure | `system_clock.gd` `SystemClock` | ClockPort 실물 + `delay_msec`(재시도·재확인 기다리기 — R-16) |
| 대역 | `tests/support/fake_clock.gd` `FakeClock` · `in_memory_save_storage.gd` `InMemorySaveStorage` · `fake_platform.gd` `FakePlatform` | §4.5 표 그대로(+ 기록·주입 보조) |
| 견본 | `tests/fixtures/saves/v1/example_full.json`(DATA_MODEL §12.2 예시 그대로) · `new_default.json` | M-6 영구 견본(SD-T11이 폴더를 열거) |

## 테스트 (파일 → 계획 ID)

| 파일 | 계획 ID | 대역 / 실물 |
|---|---|---|
| `tests/unit/domain/save/test_save_data.gd` | SD-T01~T08 | 대역 없음(domain) |
| `tests/unit/domain/save/test_save_migrator.gd` | SD-T09~T11 | 대역 없음, SD-T10은 테스트 전용 단계 함수 |
| `tests/unit/application/save/test_save_manager.gd` | SD-T12·T14~T20 (+ 보조 1) | InMemorySaveStorage · FakeClock · MemoryLogSink |
| `tests/unit/application/save/test_settings_service.gd` | SD-T13 (+ 보조 6) | InMemorySaveStorage · FakePlatform · FakeClock · MemoryLogSink · 내부 클래스 StubLocalization |
| `tests/integration/save/test_file_save_storage.gd` | SD-T21~T23·T27 (+ 보조 2) | **실물 FileSaveStorage**(테스트 루트 `user://test/sd_storage/`·`user://test/sd/`) + 실물 SaveManager · FakeClock(재시도 간격 기록만) |
| `tests/integration/save/test_save_conflict_and_fingerprint.gd` | SD-T25·T28·T29 | **실물 FileSaveStorage**(`user://test/sd_conflict/`) + 같은 시나리오를 InMemorySaveStorage로도 · FakePlatform(SD-T28 ④ held 주입) |
| `tests/integration/save/test_save_load_services.gd` | IT-SL-05·06 | **실물 FileSaveStorage**(`user://test/it_sl/`) + SaveManager + SettingsService + EventManager, FakeClock·FakePlatform·MemoryLogSink |
| `tests/unit/infrastructure/platform/test_instance_lock.gd` | (없음 — 보조 8) | **실물 InstanceLock**(`user://test/lock/`) + FakeClock(5 s·15 s·60 s·100 ms를 결정적으로) |
| `tests/unit/infrastructure/platform/test_godot_platform_adapter.gd` | (없음 — 보조 4) | 실물 GodotPlatformAdapter·SystemClock · FakePlatform 자체 확인 |

반증 확인(테스트가 녹색만 내지 않음): SaveManager에서 ① 손상본 보관 줄을 빼면 SD-T15 등 4개 FAIL ② "성공한 쓰기 직후 지문 기억"(SM-7 ②)을 `""`로 바꾸면 SD-T29 FAIL(34 실패 단언 — AR3-202 재현) ③ "읽은 직후 지문 기억"(SM-7 ①)을 빼면 SD-T29·SD-T22·SD-T27 FAIL. 모두 원복 후 PASS.

## 실행 기록 (실제로 돌린 명령과 결과 요지)

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh` (기준선, 작업 전) | `CI_VERDICT RESULT: PASS failed_checks=0` · 108 testcase |
| 엔진 실측 스크래치(`build/scratch/P1-B/probe.gd`, 격리 HOME) | Dictionary `==`는 int 1 ≠ float 1.0(→ `to_dict()`는 정수 필드를 int로 내야 왕복 비교가 맞다) · `JSON.new().parse()`는 실패해도 오류를 찍지 않음 · `make_dir_absolute` 이미 있음 = 32(`ERR_ALREADY_EXISTS`), 부모 없음 = 20 · `JSON.stringify` 기본 키 정렬 · 정적 메서드를 Callable로 넘길 수 있음 · 깨진 UTF-8 해석은 "Unicode parsing error" 줄을 찍는다(테스트 손상 견본은 ASCII로) |
| `build/scratch/P1-B/quick.sh check · layers · test <dir>`(반복용, 격리 HOME) | 각 단계 `CHECK errors=0`·`LAYER_CHECK RESULT: PASS violations=0` · suite별 전부 PASS(위 반증 확인 포함) |
| `tools/ci/run_ci.sh` (작업 후, 커밋 `8f15bd9` + 플랫폼 테스트 작업 트리) | run `20261129T055728Z-8f15bd9-0jq8` · **`CI_VERDICT RESULT: PASS failed_checks=0`** · V6 `xml=158 static=158` · L1 `violations=0 files=108` · R2 `dup=0 orphan=0 placement=0` · R3 `not_executed=0 failed=0` |
| `tools/ci/run_ci.sh --phase 1` (커밋 `ac48f7f`) | run `20261129T055808Z-ac48f7f-0rva` · `FAIL failed_checks=5`(V2·V5·T1·R1·R3 — 다른 작업자 몫, 정상) · `required_tests.json`: required 118 · found 91 · executed_passed 90 · **P1-B 몫 29개(SD-T01~T23·T25·T27~T29 = 27 + IT-SL-05·06) 모두 missing·failed·not_executed에 없음** · missing 27 = ES-T12·IT-LO-01·03~08·IT-SL-01~04·11·12·L10N-T01~T04·LG-T01·T02·LK-T01·T03·T05·T08~T10·**SD-T26**(N-B22 — P1-E로) · failed = PS-T13(Core 카탈로그 — P1-C) · PS-T11(통합 suite ≥ 1)은 이 작업의 integration suite로 풀림 |
| `tools/ci/run_ci.sh` (최종, 커밋 `c49d2a1`) | run `20261129T060059Z-c49d2a1-r9zg` · **`CI_VERDICT RESULT: PASS failed_checks=0`** · V6 `xml=158 static=158`(기준선 108 + P1-B 50) · L1 `violations=0` · R2 `dup=0 orphan=0 placement=0` · R3 `not_executed=0 failed=0` |

## 정본과 다르게 한 곳 / 보충 (Queen 검토 요청)

- **N-B01 시작 커밋** — 지시는 "`bf42b2c` 이후"인데 worktree가 `bf6a8c9`(그 직전, 브리프 문서만 없음)에 있었다 → `git merge --ff-only bf42b2c`(문서 1개 추가뿐)로 맞춘 뒤 시작.
- **N-B02 `SaveFileNames`(application/save, 새 클래스)** — §5.4 포트 주석이 이름 규칙(`&"settings"` → `settings.json`, `<doc 줄기>.<suffix>.json`)을 정하지만 코드 자리가 없다. SaveManager가 `SaveLoadResult.preserved`·충돌 사본 이름(파일 이름 — 경로 아님, SM-6)을 만들 때와 FileSaveStorage·InMemorySaveStorage가 같은 규칙을 쓰도록 이름(글자)만 다루는 정적 클래스를 application에 두었다(infrastructure → application 참조는 허용). I/O 없음.
- **N-B03 보관본 개수 규칙을 저장소 구현이 지킴(계약 변경 요청)** — DATA_MODEL §12.1·SM-8은 "conflict 최근 3개·reset 최근 1개·premigrate 최근 1개"인데 SaveStoragePort에는 나열·삭제 메서드가 없어 SaveManager(정책)가 지울 수 없다. 그래서 `write_aside`·`preserve_copy`가 쓴 직후 같은 가족의 오래된 보관본을 지운다(`SaveFileNames.prune_victims` — 정렬 열쇠 = 이름 속 unix 시각·버전, corrupt는 지우지 않음). 제안: §5.4 주석에 "보관본 개수 규칙은 포트 구현이 지킨다(정본 DATA_MODEL §12.1)"를 적거나 `prune_asides(doc, family, keep)`를 포트에 더한다.
- **N-B04 `preserve_copy` 이름 규칙** — 포트 주석이 이름을 정하지 않는다. DATA_MODEL §12.1 이름(`slot_1.v1.premigrate.bak` · `slot_1.corrupt-<t>.json` · `slot_1.reset-<t>.json`)에 맞추려고: suffix가 `.bak`·`.json`으로 끝나면 `<doc>.<suffix>` 그대로, 아니면 `<doc>.<suffix>.json`. SaveManager는 `"corrupt-<t>"`·`"reset-<t>"`·`"v<N>.premigrate.bak"`을 넘긴다. 제안: §5.4 주석에 이 규칙 한 줄.
- **N-B05 선택 생성자 인수(더하기만)** — `SaveManager._init(storage, clock, events, logger, migrator: SaveMigrator = null)`, `SettingsService._init(storage, localization, platform, events, logger, migrator: SettingsMigrator = null)`. 계약 시그니처(4·5개 인수) 호출은 그대로 되고, 테스트 전용 마이그레이션 단계(SD-T10·T16·T29 "테스트 전용 v1→v2")를 넣는 유일한 길이라 더했다. 생략 = 제품 사슬.
- **N-B06 `GodotPlatformAdapter` 생성자·종료 처리(P1-E 조립 주의)** — `GodotPlatformAdapter.new(clock: ClockPort = null, quit_handler: Callable = Callable(), lock_sleep_ms: Callable = Callable())`. infrastructure는 씬 트리에 닿을 수 없어(R-3 `Engine.get_main_loop` 금지) `request_quit(code)`가 `quit_handler.call(code)`만 한다 — **CompositionRoot(P1-E)가 `func(code: int) -> void: <노드>.get_tree().quit(code)`를 넘기거나 `set_quit_handler()`로 나중에 넣어야 한다**(없으면 아무것도 안 함). `apply_display`는 headless에서 창을 건드리지 않고 `Engine.max_fps`만.
- **N-B07 `FileSaveStorage` 생성자·테스트 훅** — `FileSaveStorage.new(root: String, sleep_ms: Callable = SystemClock.delay_msec, max_read_bytes: int = 4 MiB)`. 재시도 간격 50 ms 기다리기는 `OS.delay_msec`인데 `OS.*`는 platform 폴더 밖 금지(R-16)라 `SystemClock.delay_msec`(platform)을 Callable로 받는다(테스트는 FakeClock.sleep_ms — 기록만). 실패 주입 = `set_fault_injector(f)`(f(step) → Error, 단계 이름 `write_tmp`·`verify_tmp`·`delete_backup`·`primary_to_backup`·`temp_to_primary`·`aside`·`preserve`) — TEST_PLAN SD-T22·T27의 "테스트 훅". 제품 경로에서는 부르지 않는다.
- **N-B08 `InstanceLock`·`refresh_instance_lock()` 의미(P1-E Main 주의)** — `InstanceLock.new(clock, sleep_ms)`. `refresh()`는 "지금 내가 잠금을 쥐고 있고 token이 내 것"일 때만 true다 — **acquire 결과가 `held`·`unavailable`이면 처음부터 false**(쥔 적 없음). 그러니 **Main은 status ∈ {acquired, acquired_stale}일 때만 5 s 하트비트를 돌려야** LK-7 WARN이 거짓으로 나지 않는다. 일시적 owner.json 쓰기 실패는 잃은 것이 아니라 true. 잠금 자리(`boko.lock`)를 **파일**이 막고 있으면 `held`가 아니라 `unavailable`(`lock_path_blocked`) — 아이가 "켜지지 않는 게임"을 겪지 않게. 저장 루트 길 중간이 파일이면 엔진 오류 줄 없이 `unavailable`(`lock_root_unavailable`). 판정 상수: HEARTBEAT 5 s · 오래됨 > 15 s · 시계 되돌림 > 60 s · 재확인 100 ms.
- **N-B09 충돌 모드의 반환값** — SM-8은 반환값을 정하지 않는다. 구현: 충돌을 **알아챈 그 호출** = `ERR_FILE_ALREADY_IN_USE`(포트 값 그대로, 사본은 씀), 그 뒤 충돌 모드의 `save_now`·`flush` = 같은 사본을 갱신하고 `ERR_UNAVAILABLE`(PRIMARY 쓰기 0 = 읽기 전용, SM-2와 같은 값). `conflict_detected`·`events.save_failed(save_conflict)`·`read_only_changed(true)`는 1회. 사본 쓰기 자체가 실패하면 SM-5 경로(ERROR + `save_failed(save_write_failed)`). 제안: §5.14.7 save_now 주석에 이 두 줄.
- **N-B10 `reset_progress()`를 지금 구현** — 골격 주석은 P6이지만 SD-T28 ①이 읽지 않은 상태의 거부를 요구하므로 전체를 구현했다(보관 `slot_1.reset-<t>.json` 최근 1개 → 새 SaveData 원자 쓰기, 닉네임도 초기화). 반환이 `Result`라 SD-T28의 "`reset_progress == ERR_UNAVAILABLE`"는 `failure(code &"save_unavailable", args.error = ERR_UNAVAILABLE)`로 맞췄다(읽지 않음·읽기 전용). 그 밖 실패 code `save_reset_preserve_failed`·`save_reset_write_failed`. 보호자 화면(P6)은 아직 없다.
- **N-B11 보호자 안내 키·표시 경로(P1-C 카탈로그·P1-E 화면, Queen 결정 요청)** — 정본에 키가 없는 것은 새로 정했다: `core.ui.notice.save_recovered`(TEMP·BACKUP에서 되살림 — WF-14 §4 첫 줄), `core.ui.notice.save_corrupt_new`(모두 손상 → 새로 시작), `core.ui.toast.save_failed`(쓰기 실패 토스트 — UI_UX_SPEC §10.3). 정본에 있는 키: `core.ui.notice.read_only`(WF-02 — M-5 안내), `core.parent.save_conflict`(SM-8). **P1-C Core 카탈로그에 이 5개 키(ko·en, 해요체)가 있어야 한다.** 표시: 복구·새로 시작·읽기 전용 안내는 `SaveLoadResult.notice_key` + `events.toast_requested(notice_key, {})` 1회(IT-SL-05 "보호자용 토스트 이벤트")로 둘 다 낸다 — **화면(P1-E)은 둘 중 하나만 써야 한다**(제안: EventManager 쪽 — EV-1). WF-14는 notice 대화 상자로 보여 주라 하므로 토스트 신호를 대화 상자로 열어도 된다.
- **N-B12 TEMP 복구의 안내 생략** — PRIMARY가 **없고** TEMP만 정상(5단계 중단 — 손실 없음, §5.4 표)이면 `recovered_tmp`지만 안내 키를 비운다("지난 기록 일부를 되살렸어요"가 사실이 아님). PRIMARY가 있었는데 깨졌으면 안내.
- **N-B13 불러오기 안의 복구 쓰기** — `recovered_tmp`·`recovered_backup`·`created_after_corrupt`·마이그레이션은 불러오기 안에서 PRIMARY를 다시 쓴다(SM-7 ① 지문으로, 성공 뒤 ② — SD-T29 ③ "썼든 안 썼든 OK"의 "썼다" 쪽). `created_new`(파일 하나도 없음)는 쓰지 않는다(SM-10 — 지문 FP_ABSENT, SD-T28 ③).
- **N-B14 손상본 보관 대상 = PRIMARY 하나** — DATA_MODEL §12.5 이름 `slot_1.corrupt-<unix>.json`이 하나뿐이라 읽지 못한 PRIMARY만 보관한다. TEMP·BACKUP이 함께 깨진 경우 그 두 사본은 따로 보관하지 않는다(이어지는 쓰기의 1·3단계가 덮거나 지운다). 필요하면 이름 규칙(`corrupt-<t>-tmp` 등)을 정본에 더해야 한다.
- **N-B15 SettingsService 읽기 규칙 보충** — (가) 생성자에 ClockPort가 없다(§5.14.8) → 손상본 이름·마이그레이션 시각 = **그 파일의 수정 시각**(`settings.corrupt-<mtime>.json`). (나) 복구: PRIMARY → (PRIMARY가 **없을 때만** TEMP — 5단계 중단 흔적) → 없음·손상 = 기본값. 손상 때 BACKUP으로 내려가지 않는다("없음·손상 = 기본값", SD-T13·IT-SL-06의 기대 "설정 기본값"과 맞추려고). (다) 필드 하나가 틀리면 그 필드만 기본값(+ WARN, `setting_reset`), `display.ui_scale`만 자르기(`setting_clamped`). (라) 손상·마이그레이션·TEMP 복구 뒤에는 정상 파일로 다시 쓴다. (마) 더 새 버전 = 읽기 전용(메모리만, M-8 ← M-5).
- **N-B16 SettingsService 오류 코드 보충** — 계약 코드(setting_out_of_range·setting_unknown) 밖: 불러오기 전 `set_value`·`set_locale` = `failure(&"not_loaded")`(+ WARN 1), LocalizationManager가 없으면 `&"localization_unavailable"`. 설정 쓰기 실패 = 값은 메모리에 적용, `ok` + 경고 `settings_write_failed`(WARN 로그, `save_failed` 이벤트 없음 — 진행이 아니므로). 같은 값이면 쓰기·신호 0. 타입이 틀린 값도 `setting_out_of_range`.
- **N-B17 SaveData 검증의 선택** — §12.3 검증 열 그대로 + §1.3 타입. 보충: `best_blocks`·`best_commands`·`first_cleared_at`·`completed_at` 등 시각·기록 필드는 int|null 허용, 레코드 안 빠진 필드는 기본값(관대), 모르는 장착 칸은 보존(앞으로의 호환), 레코드 키(world_id·NsId) 형식은 보지 않는다(보존 규칙 우선). 불러올 때 노드 300 초과 초안은 버리고 경고(`draft_too_large`), 200 초과는 오래된 것부터(`draft_trimmed`) — 파일 전체를 손상으로 보지 않는다. `stats` 값은 int ≥ 0 또는 목록.
- **N-B18 `ProgressView` 공개 질의(P1-D WorldManager가 쓸 것 — 골격에는 메서드가 없었다)** — `has_progress()` · `get_coins()` · `get_xp_total()` · `get_nickname()` · `get_world_ids()` · `has_world_record(id)` · `is_world_unlocked(id)` · `is_world_completed(id)` · `get_world_record(id)` · `get_stage_ids()` · `has_stage_record(id)` · `is_stage_completed(id)` · `get_stage_best_stars(id)` · `get_stage_record(id)` · `stars_in_world(world_id)` · `stages_completed_in_world(world_id)` · `total_stars()` · `get_mission_ids()` · `get_mission_state(id) -> StringName`(기록 없음 = `&""`) · `is_mission_completed(id)` · `get_mission_record(id)` · `owns_cosmetic(id)` · `get_cosmetics_owned()` · `get_equipped(slot)` · `has_achievement(id)` · `get_achievement_ids()` · `get_stat(key)` · `get_last_location()` · `has_draft(stage_id)` · `get_ui_state()`. 인수는 StringName, 목록·사전은 복사본. **P1-D가 다른 이름을 기대했다면 병합 때 맞춰야 한다.**
- **N-B19 불러오기 전 값** — `get_data()` = null(메모리 진행 없음 — SM-10), `get_progress_view()` = 빈 진행의 보기(null 아님), `has_progress()` = false. 두 번째 `load_or_create()`는 첫 결과를 돌려주고 WARN.
- **N-B20 `save_now` 오류값 보충** — 계약 "포트 오류값" 밖 두 값: 메모리 진행이 §12.3 검증에 실패 = `ERR_INVALID_DATA`(쓰지 않음 — 다음 불러오기가 손상으로 보지 않게), 직렬화 결과 4 MiB 초과 = `ERR_PARAMETER_RANGE_ERROR`(SD-T19 "거부"). 둘 다 SM-5 경로(ERROR + `save_failed`). 실패하면 더러움으로 표시해 flush·다음 디바운스가 다시 시도한다.
- **N-B21 IT-SL-05·06 = 서비스 수준** — 앱 부팅 없이 §6.1의 저장·설정 단계(`load_or_default()` → `load_or_create()`)를 테스트가 대신 부른다(실물 FileSaveStorage·SaveManager·SettingsService·EventManager). 계획 표의 기대(bak 사용·보호자 토스트 이벤트·손상본 보관 / 설정 기본값·진행 그대로)를 그대로 확인했다. 화면 표시(notice 대화 상자)는 P1-E.
- **N-B22 SD-T26은 만들지 않음 — P1-E로 넘김(전제 없음)** — 기대가 전부 부팅·셸 동작이다: `held` → App.boot(P1-E)가 저장·설정을 읽지 않고 `FileLogSink`를 만들지 않으며 `GameManager.report_boot_failure(already_running)`(P1-D) → BOOT_ERROR → 종료, `acquired_stale`·`unavailable` WARN 1(App.boot), 잠금 잃음 WARN 1(Main._process), T16 `release_instance_lock()` 1회(GameManager/App). 이 worktree에는 App.boot·CompositionRoot·GameManager가 없다. P1-B가 준비한 것: FakePlatform(결과 4종·refresh 실패 주입·호출 수), SaveManager·SettingsService의 읽지 않은 상태 쓰기 0(SD-T28 ①④ 통과), InstanceLock 실제 파일 동작(보조 테스트 8개).
- **N-B23 SD-T28 ④의 held 경로** — App.boot이 없어 "held면 불러오지 않는다"(LK-5)를 테스트가 흉내 낸다: FakePlatform.with_lock(held) → 서비스만 만들고 load 없이 T16(flush → release) → A가 남긴 파일 전부의 크기·수정 시각·SHA-256 불변. 부팅 결정 자체의 검증은 SD-T26·IT-SL-11(P1-E).
- **N-B24 견본 위치** — 소유 표는 `tests/fixtures/save/**`인데 정본 세 곳(DATA_MODEL M-6 · ADR-0007 결정 4 · TEST_PLAN SD-T11 `tests/fixtures/saves/v*/`)과 P1-A가 만든 폴더(`tests/fixtures/saves/v1/.gitkeep`)는 `saves/`다 → `saves/`를 썼다(다른 작업자 경로와 겹치지 않음). 확인 요청.
- **N-B25 PRIMARY가 없을 때 3단계도 건너뜀** — §5.4는 "다음 쓰기는 PRIMARY가 없으면 4단계를 건너뛴다". 바꿔 넣을 PRIMARY가 없으므로 3단계(옛 BACKUP 삭제)도 건너뛰어 직전 BACKUP을 남긴다(더 보수적 — SD-T27이 확인).
- **N-B26 지문 대조 시점** — "PRIMARY를 건드리기 직전" = 2단계(다시 읽어 확인) 뒤·3단계(BACKUP 삭제 — 첫 변경) 전. 불일치면 TEMP만 지우고 `ERR_FILE_ALREADY_IN_USE`.
- **N-B27 읽기 크기 한도** — FileSaveStorage는 4 MiB(§1.5 저장 파일) 넘는 사본을 `too_large`로 돌려준다(settings.json에도 같은 한도). SaveManager는 텍스트 길이를 한 번 더 본다.
- **N-B28 람다 구독 순환 참조(P1-E·P1-C 참고 — 실측)** — RefCounted 객체가 자기 필드를 쓰는 **람다**를 EventManager 신호에 연결하면 `EventManager ↔ 그 객체`가 서로 붙잡아 해제되지 않는다(테스트 종료 때 `ObjectDB instances were leaked` · `resources still in use` 실측). **메서드 Callable**(`events.x.connect(_on_x)`)로 바꾸니 사라졌다 — §4.4 "람다 구독 금지"가 RefCounted 구독자에도 필요하다는 근거.
- **N-B29 엔진 오류 줄을 남기는 정상 실패 경로** — `DirAccess.make_dir_recursive_absolute`는 길 중간이 파일이면 엔진 오류(`Could not create directory`)를 찍는다(GdUnit이 테스트 실패로 본다). InstanceLock은 먼저 길을 확인해 오류 줄 없이 `unavailable`. FileSaveStorage의 폴더 만들기는 같은 확인을 하지 않는다(루트가 망가진 드문 경우 — 엔진 오류 1줄 + `ERR_FILE_CANT_WRITE`).
- **N-B30 U-AR-21(fsync)** — 확인하지 않았다(`FileAccess.flush()` 뒤 `close()`만). 전원 차단 실험은 기기·사람이 필요하다 — 읽기 쪽 검증(파싱·스키마 실패 → TEMP → BACKUP)이 거르는 설계 그대로.
- **N-B31 테스트 루트** — DT-5 `user://test/<suite>/`: `sd_storage/`·`sd/`(SD-T23 — 정본 값)·`sd_conflict/`·`it_sl/`·`lock/`. 테스트 전후로 비운다.

## Queen 결정 요청

1. **N-B22** SD-T26을 P1-E 몫으로 옮김(App.boot·Main·CompositionRoot + P1-D GameManager가 전제). `--phase 1`에서 SD-T26은 그때까지 missing이다.
2. **N-B11** 새 안내 키 3개(`core.ui.notice.save_recovered`·`core.ui.notice.save_corrupt_new`·`core.ui.toast.save_failed`) 승인 + P1-C 카탈로그 반영, 안내 표시 경로(`toast_requested` vs `SaveLoadResult.notice_key`) 하나로 정하기.
3. 계약 주석 보충(정본 §5.4·§5.14.7·§5.14.8 — 동작은 구현됨): N-B03(보관본 개수 = 포트 구현) · N-B04(preserve 이름) · N-B06(어댑터 생성자·quit_handler) · N-B09(충돌 모드 반환값) · N-B10(reset_progress 실패 표현) · N-B16(not_loaded 코드) · N-B20(save_now 오류값 2개).
4. **N-B18** ProgressView 질의 목록을 P1-D에 전달(병합 때 이름 맞추기).
5. **N-B24** 견본 폴더 `tests/fixtures/saves/` 확인.
6. vault 적립 후보(BRIEF 규칙상 직접 하지 않음): N-B28(RefCounted 람다 구독 순환 → 누수), Dictionary `==`의 int/float 구분, `make_dir_recursive_absolute` 오류 줄.
