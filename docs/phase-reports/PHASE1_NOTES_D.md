# Phase 1 작업 메모 — P1-D 모듈·월드·스테이지·게임 흐름·리소스 (작업자 메모, 정본 아님)

> P1-D가 단계마다 진행 상황과 "정본과 다르게 한 곳"을 적는다. 정본(ARCHITECTURE·DATA_MODEL·MODULE_SYSTEM·TEST_PLAN·ADR)은 고치지 않았다.
> 형식: `N-Dxx` = 정본과 다름 / 보충 — "정본 §… — 무엇 — 이유 — 제안".

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree 브랜치가 `bf6a8c9`에 있어 `bf42b2c`(BRIEF 커밋)로 fast-forward. 기준선 `tools/ci/run_ci.sh` = `CI_VERDICT RESULT: PASS failed_checks=0` |
| 1. 정본 읽기 | 완료 | WAVE1_BRIEF, PHASE1_PLAN, PHASE1_NOTES, BRIEF §8·D-041~043, ARCHITECTURE §2·§4·§5.1·§5.5·§5.9·§5.13·§5.14·§6.1·§7·§10.1·§13, MODULE_SYSTEM §1~§5·§12, DATA_MODEL §1~§3·§8·§9·§13·§14, TEST_PLAN §3.9 |
| 2. 실측 | 완료 | Godot 4.7.2 스크래치(`build/scratch/d/p`): `get_string_from_utf8()`·`get_as_text()`가 UTF-8 BOM을 **조용히 지운다**(N-D22), `ResourceLoader.list_directory(없는 폴더)` = `[]`(오류 출력 없음), 폴더 항목은 `"name/"`, `JSON.parse('{"a":1,"a":2,}')` = OK·`{"a":2.0}`(중복 키 뒤 값·끝 쉼표 통과), `01` 통과, 정수는 float, 실패 parse는 오류 출력 없이 코드만 |
| 3. 구현(코드) | 완료 | 커밋 `d5e61cd` — domain/module(+schema), domain/stage StageDefinition(P1 필드), application/module·world·stage·game, infrastructure/module·resource. `check_scripts` = `CHECK files=114 errors=0`, `check_layers.sh` = `LAYER_CHECK RESULT: PASS violations=0 files=115` |
| 4. 테스트 대역·고정 견본·테스트 | 진행 중 | |

## 자기 몫 계획 ID

- **LK-T08** `test_resource_manager_cache_hit` · **LK-T09** `test_release_scope_drops_refs` (TEST_PLAN §3.9, P1).
- MODULE_SYSTEM §12.3 MT-*의 P1 ID = **MT-067**(SemVer 단위) 하나뿐(`extract_planned_tests.py` PHASE_EXCEPTIONS). 이미 P1-A가 `tests/unit/domain/module/test_semver.gd`에 두었다(소유 폴더는 내 것 — 그대로 둔다). 나머지 MT-*는 P4(모듈 그룹)·P5 → 태그하지 않는다(R2·계획 Phase 존중).

## 정본과 다르게 한 곳 / 보충 (Queen 검토 요청)

- **N-D01 저장 진행 읽기 = `ProgressSnapshot`(임시 다리)** — §5.14.4 "진행 = SaveManager.get_progress_view()" — `ProgressView`의 필드·메서드는 P1-B 몫이고 이 worktree에는 빈 골격뿐이라 부를 메서드가 없다. 그래서 계약에 이미 있는 `SaveManager.get_data().to_dict()`(boko.save — DATA_MODEL §12.3 필드 표가 정본)만 읽는 `core/application/world/progress_snapshot.gd`를 두고 WorldManager(별·SV-4 unlocked)·StageManager(완료·별·attempts)·GameManager(last_location·tutorial_done)가 이것만 쓴다. 저장을 고치지 않는다(SM-3). 제안: 병합 뒤 ProgressView API가 정해지면 이 클래스 안만 바꾼다(호출부 변경 0).
- **N-D02 domain ↔ application 문제 타입** — ARCHITECTURE §3.3 "ModuleCandidate·ResolutionPlan = application/module", MODULE_SYSTEM §5.4 `ResolutionPlan.issues: module_id → Array[ModuleIssue]` — 그런데 `DependencyResolver`는 domain이고 시그니처가 두 타입을 쓴다(domain → application 참조 = R-2 위반, 정본 내부 모순). 그래서 `ModuleCandidate`·`ResolutionPlan`을 **domain/module**에 두고, domain 문제 값 `SchemaIssue`(domain/module/schema)를 새로 만들어 `ResolutionPlan.issues`·스키마 parse가 그것을 쓴다. ModuleValidator·ModuleService가 파일 이름을 붙여 `ModuleIssue`로 옮긴다. 제안: §3.3 목록에서 두 타입을 domain/module로 옮기고 §5.4 `issues` 원소 타입을 SchemaIssue로 정정.
- **N-D03 `LexIssue.json_path` 추가** — MODULE_SYSTEM §3.5.3 필드에 없음 — P-7 "모든 문제에 json_path"를 지키려고 스캐너가 문제 위치의 JSONPath를 같이 낸다(문제가 있을 때만 계산).
- **N-D04 `RegisteredWorld.stages` 추가** — MODULE_SYSTEM §5.3 값 객체 필드에 없음 — `WorldRegistry.register(entry)` 하나로 `get_stage`·`list_stages`를 채우려면 검증된 StageDefinition이 entry에 있어야 한다(다른 통로 없음). 더하기만(manifest.stage_list 순서).
- **N-D05 `WorldRegistry.get_cosmetic()`·`get_achievement()` 없음** — §5.3 시그니처 — 반환 타입 CosmeticDefinition·AchievementDefinition(domain/progression, Queen 소유·P4)이 아직 없다. P1 시그니처(§5.14)에는 나오지 않는다. P4가 타입과 함께 더한다. NsId 중복 판정에는 world.json의 `cosmetics[].cosmetic_id`·`achievements[].achievement_id`를 쓴다.
- **N-D06 ModuleValidator P1 생성자·범위** — MODULE_SYSTEM §5.2 `_init(blocks, mechanics, asset_keys: AssetKeyCatalog, core_catalogs: CoreCatalogIndex, script_rules: ModuleScriptRules, probe, solutions: StageSolutionChecker, logger)` — CoreCatalogIndex·ModuleScriptRules·StageSolutionChecker는 P4 타입(아직 없음, ModuleScriptRules는 domain/common = Queen 소유). P1 = `_init(blocks, mechanics, asset_keys: AssetKeyTable, probe, logger)`(AssetKeyCatalog 이름은 DATA_MODEL §14 `AssetKeyTable`로). P1 검사 그룹: G1(크기·BOM·parse·B* 어휘·객체) · G2/G3 manifest 전부(필드·형식·신원·SemVer·`minimum_core_version` 호환·schema_version·신뢰 상승·S-1 external scripts·S-3 경로·훅 종류) · world·stage·locale 머리와 필드 형식 · G4 ID(형식·네임스페이스·모듈 안 NsId 중복·stage_list 중복·파일 ↔ stage_id) · G5 필수 파일(REF_FILE_NOT_FOUND)·가져오기 자산 존재(REF_RESOURCE_NOT_FOUND — `resource_exists`, 로드 없음)·확장자(REF_BAD_ASSET_TYPE)·경로 탈출·Core 자산 키·모듈 안 참조 ID·Script Hook 참조(S-7) · G6 미션 ↔ 스테이지 · I-8 CORE_VALIDATOR_FAULT · X 의존성(DependencyResolver, ModuleService). **P4로 남긴 것**: G0 인벤토리(list_files·FILE_*·금지 파일·S-2), G7 스테이지 규칙·메커닉, G9 로케일 키 규칙·완전성, G10 씬 규칙·S-4, FULL F1~F4, `validate_set()`(세트 검사).
- **N-D07 로컬라이즈 키 정규식 중복** — DATA_MODEL §3.1 — `Ids` 주석은 "LocKey 규칙은 domain/localization(P1-C) 몫"이라 한다. 병렬 작업이라 P1-C의 클래스를 쓸 수 없어 `SchemaReader.is_loc_key()`(같은 정규식, 클래스 이름 겹침 없음)를 두었다. 제안: 병합 뒤 P1-C 함수 하나로 합친다.
- **N-D08 학습 분류 값 목록 하드코딩** — DATA_MODEL §8.5(Core 고정 `core/data/learning/categories.json`) — 그 파일은 P1-C(core/data) 몫이라 `ModuleManifest.LEARNING_CATEGORIES` 상수로 §8.5 표를 옮겼다. 제안: P4에서 CoreDataLoader가 읽은 값을 주입하거나 테스트로 두 값이 같은지 확인.
- **N-D09 번역 등록 실패 = `CORE_VALIDATOR_FAULT`** — MODULE_SYSTEM §1.2 5단계는 레지스트리 거부(ID_DUPLICATE_MODULE)만 정함 — 검증 통과 뒤 `LocalizationManager.register_module_catalogs()`가 거부하면 그 모듈을 격리하고 `CORE_VALIDATOR_FAULT`(details.stage = register_catalogs, error_code)로 적는다(검증기 빈틈 = Core 버그). P1은 G9가 없어(N-D06) 카탈로그 키 규칙 위반이 여기서 드러날 수 있다. 등록 순서 = 카탈로그 → 레지스트리(레지스트리에는 해제가 없으므로 마지막), 레지스트리 거부면 `unregister_source`로 되돌린다(I-3).
- **N-D10 보고 다시 쓰기 묶음 없음** — MODULE_SYSTEM §4.1 "같은 실행 안 최대 1초에 1회로 묶음" — P1은 런타임 문제마다 바로 다시 쓴다(드문 일, 마지막 쓰기를 잃지 않게). 묶음은 P4(훅 문제가 생길 때).
- **N-D11 P1 잠금 판정** — §5.14.4 "P1 골격 = 상태 open·locked" — UnlockEvaluator(domain/progression, P4)가 없으므로 월드 = 저장 `progress.worlds[id].unlocked`(SV-4) ∨ "언제나 열림" UnlockSpec(`requires` 비었거나 always뿐), 스테이지 = 완료함 ∨ (unlock 없음 → stage_list 바로 앞 완료, 첫 스테이지 열림 — DATA_MODEL §7.2 기본) ∨ "언제나 열림" 꼴. 그 밖 조건은 잠금으로 둔다(P4가 평가). `UnlockStatus.unmet`·`assumed`는 비어 있다.
- **N-D12 `ResModuleSource(root, source_id = &"builtin", trust_level = &"builtin")` + `get_root()`** — §5.5·§4.5는 `ResModuleSource("res://modules")`만 — 테스트가 고정 견본 루트를 external 출처로 읽게(MODULE_SYSTEM §12.2 external_root) 선택 인수를 더했다. 기본값은 정본 그대로.
- **N-D13 T7의 `world_unavailable`** — §5.14.5 `check_open` 실패 code에 world_unavailable이 있는데 StageManager 생성자 의존에 ModuleService·WorldManager가 없다 → StageManager는 "스테이지 월드가 레지스트리에 없음"만 world_unavailable로 낸다. 런타임 unavailable(진입 실패)은 `GameManager.enter_stage`가 `WorldManager.check_enter(스테이지 네임스페이스)`로 보충한다. 제안: P4에서 StageManager 생성자에 의존을 더하거나 이 보충을 정본에 적는다.
- **N-D14 T10 "다음이 잠김 → HUB로"** — 전이표 실패 코드 칸 — 해석: 다음 스테이지가 잠겼으면 세션을 닫고(`close_stage(&"leave")`) 허브로 가면서 `failure(&"stage_locked")`를 돌려준다(§5.14.0 "실패 = 아무것도 바꾸지 않음"과 다른 유일한 경우 — 표가 그렇게 정함). NPC 마커 도착(hub anchor)은 MissionService(P4) 몫이라 P1은 마지막 허브 도착 마커를 쓴다.
- **N-D15 T18 대체 경로 세부** — 표에 없는 두 경우: TEST_SCENE 실패 → `main_menu()`(시험 씬은 메인 메뉴에서만 연다), PUZZLE 실패의 "이전 Flow의 Route" = HUB·PUZZLE·RESULT → 허브(들어갈 수 없으면 월드맵), WORLD_MAP → 월드맵, MAIN_MENU·BOOT(T3·T1d) → 메인 메뉴.
- **N-D16 시험 씬에서 `back_to_main_menu()`** — T12 현재 Flow = WORLD_MAP·HUB, T13 "돌아올 때 back_to_main_menu()"(시험 씬 중 Flow = MAIN_MENU 유지) — 두 줄을 함께 지키려고 "마지막 전환이 TEST_SCENE이고 Flow = MAIN_MENU"일 때 back_to_main_menu를 허용한다.
- **N-D17 T18 HUB 실패 토스트** — "토스트 core.module.*" — GameManager 의존에 EventManager가 없어 토스트를 직접 보낼 수 없다 → 대체 `world_map()` Route의 `args = {notice_key: "core.module.resting.title", world_id}`로 월드맵 화면에 넘긴다(Route.args = 화면 setup args). 제안: UI_UX_SPEC·P1-E가 이 키를 받는다.
- **N-D18 시험 씬 허용 프로필** — T13 "디버그·test 프로필만" — `AppConfig.profile ∈ {debug, test, dev_scene}`(F6 단독 실행도 디버그 빌드 전용 프로필이라 포함). 그 밖(release·bench) = `not_allowed`.
- **N-D19 StrictJsonScanner 구현(B* 어휘)** — MODULE_SYSTEM §3.5.3 — 계획 ID MT-100~106은 P4라 태그하지 않았다(같은 사례를 태그 없는 단위 테스트로 고정). 부팅 적용은 §3.5.4 표 그대로(`ValidationOptions.resolves_strict` — external·디버그·FULL·ALWAYS).
- **N-D20 `release_scope(&"core")`는 언제나 무시 + WARN** — RM-2 "앱 종료 때만" — AssetLoaderPort에 "앱 종료" 신호가 없다. 앱 종료 = ResourceManager 객체 해제(참조가 모두 풀린다).
- **N-D21 `ModuleReportSink`(application/module, `@abstract`) + `FileModuleReportSink`(infrastructure/module)** — §1.4·§3.3에 이름만 — `write(report) -> Error` 하나. 파일 = 생성자 경로(기본 `user://logs/module_report.json`, CompositionRoot가 save_root로 정함). held 인스턴스·테스트는 null(쓰지 않음).
- **N-D22 BOM 보존** — Godot 4.7.2 UTF-8 해석이 BOM을 지운다(단계 2 실측) → `ResModuleSource.read_text`가 BOM 바이트를 글자 U+FEFF로 남겨 검증기가 `JSON_BOM`을 낼 수 있게 했다(MODULE_SYSTEM §3.4.2 "Godot도 거부하지만 원인을 분명히" — 실측으로는 Godot가 거부하지도 않는다).
- **N-D23 `StageDefinition` 파일(core/domain/stage)** — BRIEF 소유 표에 core/domain/stage가 없지만 P1-A 골격 머리가 "P1-D가 채운다"이고 §13.0 "P1은 필드·from_dict만 실제"라 채웠다(머리·신원·카드 문구·unlock 꼴·필수 필드 존재. 내용 규칙 G7 = P3·P4). 같은 폴더의 다른 스텁은 건드리지 않았다.
- **N-D24 `inspect_scene()`·GodotModuleProbe는 P4** — ResModuleSource.inspect_scene = `ok=false` + `not_implemented`(씬 보안 G10은 P4). P1 부팅 검증은 부르지 않는다. GodotModuleProbe는 만들지 않았다(P1 계약 §5.14가 요구하지 않음 — SceneManager S5의 HUB probe는 P4 콘텐츠부터). AppServices.module_probe는 P1에 null이어도 된다(P1-E 참고).
- **N-D25 보고 `sources[].root`** — ModuleSourcePort에 루트 질의가 없어 첫 모듈 디렉터리의 부모로 채운다(모듈 0개면 ""). 제안: 포트에 `get_root()`를 더하면 정확해진다(포트 변경 = Queen).
- **N-D26 `from_dict() -> Result`와 문제 여러 개** — DATA_MODEL §14 "모든 도메인 클래스는 from_dict(d) -> Result" — 검증은 문제를 모두 모아야 하므로 각 클래스에 `parse(d, issues…)`를 두고 `from_dict`는 그 감싸개다: 오류가 있으면 `failure(첫 오류)` + 나머지 문제를 `warnings`(args.severity로 오류/경고 구별), 없으면 `success(value)` + 경고.
- **N-D27 LK-T08·T09 파일 위치** — TEST_PLAN §3.9 "`tests/integration/scene/test_scene_transition_leaks.gd`" — 그 폴더는 내 소유가 아니고(LK-T01·T03·T05 = P1-E) ResourceManager 단위 검사라 `tests/unit/infrastructure/resource/test_resource_manager.gd`에 두었다(R1·R3는 파일 위치를 보지 않는다).
- **N-D28 계약 밖 보충(더하기만)** — `StageSession._init(stage, world_id, program, world, attempt, serial)`·`get_serial()`·`mark_closed()`(StageManager만 만든다), `Route.puzzle()`이 transition = tile_flip·world_id·stage_id를 채움, `Route.kind_name()`, `GameState.overlay_name()`, `ModuleRecord.is_registered()`·`sort_issues()`, `ModuleLoadReport.from_records()`·조회 함수, `ModuleManifest.find_script()`·`required_dependency_ids()`·`stage_file_of()`, `WorldDefinition.script_refs()`·`find_mission()`·`find_npc()`, `StageDefinition.goal_evaluate()`.
- **N-D29 domain 하위 폴더 순환 1건** — §2.2 "하위 폴더끼리 참조해도 되지만 순환을 피한다" — `domain/stage`(StageDefinition) → `domain/module/schema`(SchemaReader) 와 `domain/module`(WorldRegistry) → `domain/stage`(StageDefinition, §5.3 시그니처). 공용 스키마 도구를 domain/common에 두면 풀리지만 common은 Queen 소유. 제안: P3에서 SchemaReader를 domain/common으로 옮길지 결정.

## 실행 기록 (실제로 돌린 명령과 결과 요지)

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh` (기준선, `bf42b2c`) | run_id `20261129T052343Z-bf42b2c-7oal` · `CI_VERDICT RESULT: PASS failed_checks=0` · 22.7 s |

## Queen 결정 요청

(작업하면서 채운다)
