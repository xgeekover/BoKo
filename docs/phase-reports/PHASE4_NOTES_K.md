# Phase 4 메모 — P4-K 단계 2 (모듈 보안 · 로드 검사) (작업자 메모, 정본 아님)

> **병합 가능 지점(단계 3 — 남은 ID 2개): `0ad26a6`** — main(`e70dc6d`) 위 CI run `20261208T130222Z-0ad26a6-guh8`: **내 ID 41개 모두 실행·통과**
> (`missing_in_source`·`not_executed`·`failed` 에 내 ID 0) · M1~M7·S1 PASS · testcase 1380. 실패 13 ID(ES-T03·T10·T14 · IT-LO-01·04 · IT-SL-02 · LK-T01·03·07 ·
> MT-150 · SD-T26 · UX-A01·A02)와 ID 없는 셸·화면 시험 실패는 **main 기존**(첫 실행 화면·안내 카드·허브 배치 등 — 통합 수정 P4-I1 몫, 이 가지는 제품 코드를 고치지 않음).

> **병합 가능 지점(Queen 결정 라운드 — CR-K·Q-K 처리): `0178313`** — main(`02d0bc2`) 위 CI run `20261208T112437Z-0178313-kkk4`: M1~M7·S1 PASS(W1 FULL `stages_solved=12`),
> 시험 실패 4 → **1**(남은 것 = MT-008 — P4-M 시험의 견본 스크립트가 `extends RefCounted`라 정본 밖, 거부가 맞다. M이 `valid_hooks/hook_demo`로 교체할 몫).

> 지시: Queen → P4-K(2026-12-08, 계획 ID 41). 읽은 것: `PHASE4_STEP2_BRIEF.md` §1·§2·§3·§4.7, `PHASE4_PLAN.md`(부록 A K 행 · 부록 C Q-P4-13 · 위험 "스크립트 훅 보안"),
> `docs/_shared/BRIEF.md` D-008·D-030·§8 B2·D-071~D-076(D-075 N-S11), ARCHITECTURE §5.12(§5.12.3 S-4·H-3), MODULE_SYSTEM §3.6·§5.2·§6·§12.2·§12.3 G·G′·H군,
> DATA_MODEL §9.5, `tools/ci/pre_import_check.py`(C0b), `core/data/modules/module_script_rules.json`, `PHASE4_NOTES_S.md`.
> 기준 커밋 `3b6eeb0`(`git merge-base --is-ancestor 3b6eeb0 HEAD` 참 — 가지 `worktree-agent-a00e4371a3d4728c3`). **이 일은 보안이다 — 문법 검사기의 빈틈 = 실제 코드 실행.**

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | `3b6eeb0` 조상 참, 작업 트리 깨끗 |
| A. `ScriptSourceScanner`(S-4 허용 문법 · H-3) | 완료 | 허용 목록 문법 — 아래 §2 |
| B. `SceneTextScanner`(§3.6.2 ②·③) | 완료 | 한 줄 한 값 구조 강제 · 값 생성자 허용 목록 · `.import` |
| C. `GodotModuleProbe`(SceneState 재귀 깊이 8 · `hook_bases` 사슬 · `can_instantiate`) | 완료 | **로드 전 관문** 포함 — §2 |
| D. `ResModuleSource.inspect_scene`(B·B* — 로드 없음) | 완료 | uid 먼저 풀기(E-14), `details.stage = "B"·"B*"` |
| E. `scene_rules` = `pre_import_check.py` 내장 기본값(N-S11) + 같음 시험 | 완료 | §3.6.2a 표 그대로 + `Texture2D`(N-K04) |
| F. `pre_import_check.py` 강화(C0b) | 완료 | 우회 E-K2 막음 — §4 |
| G. U-MS-20(builtin 바이너리 경고 · external 거부) | 완료(K 몫) | C4 `scene_perf_check` 문구·판정은 변경 요청 CR-K2 |
| H. 견본 · 시험 | **41 / 41 ID** | MT-081·082·092·093 = Queen 결정 라운드(P4-M G0·G9 뒤) · MT-080·188 = 단계 3(P4-H HookHost · P4-G 입구 검사 main 병합 뒤) — §6 |
| 검증 | 완료 | §7 |

## 2. 만든 것 (제품 코드 — 모두 K 소유 경로)

- `core/domain/module/schema/script_source_scanner.gd` — `scan(text, rules) -> Array[SchemaIssue]`(시그니처 불변). 어휘 → 1차(멤버 이름) → 재귀 하강 구문·의미 → 재귀 그래프.
  - **어휘(fail-closed)**: Godot 토큰화와 어긋날 수 있는 꼴은 파일 하나에 문제 하나로 즉시 거부 — 삼중 따옴표 · raw/접두 문자열(`r"`·`^"`) · 허용 밖 이스케이프(`\\ \" \' \n \t` 만) · 문자열 안 줄바꿈/줄 이음 · 외톨이 CR(주석 안 포함) · 제어 문자 · BOM · ASCII 밖 이름 · 탭/공백 섞은 들여쓰기 · 16진/2진 수.
  - **문법**: ARCHITECTURE §5.12.3 `script := "extends" HookBase {member}` 그대로. 멤버 = const(리터럴) · var(타입 필수) · func(매개변수 타입 필수, 기본값 없음). 문장 = var · 대입(`= += -= *=`, 좌변 = 변수·매개변수·자기 멤버 변수와 그 `[ ]`) · 호출 · if/elif/else · `for … in range(정수 상수…)` · match(리터럴·`_` 패턴) · return · pass.
  - **이름 해석**: 블록 스코프(GDScript와 같게) · 선언 이름은 ASCII snake_case(상수는 UPPER_SNAKE도) · GDScript 전역 함수 130개·키워드·Object 메서드·엔진 가상 메서드·허용 목록 이름으로 선언 금지 · 지역/매개변수가 멤버·다른 지역을 가리면 거부 · 맨 이름 호출 = 자기 함수 · 허용 전역 함수(문법 표 ∩ `allowed_identifiers`) · 값 타입 생성자만.
  - **멤버 접근(S4-G1·G2)**: `RECV.METHOD(…)`는 RECV가 정적 타입이 선언된 **이름**이고 그 타입이 파사드(추상 클래스 메서드만)·값 타입(표의 메서드만)일 때만. 사슬 접근 거부. 뷰 타입은 필드 읽기만. Object 메서드는 어떤 수신자에도 거부(`Dictionary.get`만 ②로 통과). 첨자는 값 타입 수신자만(객체 첨자 = get/set 리플렉션). 자기 메서드 이름을 값으로 쓰는 곳은 `schedule(초, 이름)` 둘째 인수뿐(S4-G3).
  - **H-3**: 재귀(직접·간접 — 호출 그래프 고리) · for 중첩 ≤ `max_for_nesting` · `range` 인수 = 정수 리터럴 또는 정수 상수, |값| ≤ `max_range_constant`, **반복 횟수도 ≤ 한도**(N-K02) · `static`·`_static_init` · 문자열 `res://`·`user://`(+ `uid://` — N-K03).
  - 문제 = `SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER`, `line` 1부터, `details = {token, rule, column}`. 한 문장의 첫 위반만 내고 그 문장(딸린 블록 포함)을 건너뛴다(연쇄 억제 — 견본마다 문제 1개). 파일당 200개 · 중첩 48 상한(검증기는 멈추지 않는다).
  - 문법 표(파사드 메서드 · 뷰 필드 · 훅 메서드)는 스캐너 상수 — 정본 클래스와 같은지 시험이 대조(`test_grammar_tables_match_core_hook_classes`).
- `core/domain/module/schema/scene_text_scanner.gd` — `scan(path, text, rules)`(불변) + 공개 보조 `read_nodes(text)`(inspect_scene 마커용). 텍스트 리소스 형식을 토큰으로 읽고 **한 줄에 절 하나·값 하나**만 받는다(값 뒤·절 `]` 뒤 같은 줄에 다른 것 = 거부 — 엔진은 그 자리에서 새 절을 읽는다), `;` 주석을 주석으로 믿지 않는다. 규칙 = §3.6.2a 허용 목록(스크립트 · 타입 · method 트랙 · 트랙 종류·속성 · 식 속성 · `[connection]` · 노드 머리 키 · 경로 규칙 ①~⑤ · 씬 루트 AnimationPlayer · `root_node` · BoneAttachment3D 외부 뼈대) + **값 생성자 허용 목록**(N-K05). `.import` = `import_script/path` · `root_script` · 스크립트 경로·`Resource(` 참조(여러 줄 값 안쪽 포함).
- `core/infrastructure/module/godot_module_probe.gd` — 포트 그대로. 생성자 `_init(rules = null, logger = null, text_gate = true)`(rules 없으면 Core 데이터를 직접 읽음). **로드 전 관문**(포트 계약상 호출자 책임이지만 겹 방어 — N-K06): res:// 밖 = 즉시 실패 · 스크립트 = S-4 통과 못 하면 로드 안 함 · 씬 = 의존 닫힘(모듈 안)의 텍스트에서 "로드 때 코드가 돌 수 있는" 위반(스크립트 참조·값 생성자·구조 오류)이 있으면 로드 안 함, 모듈 안 바이너리는 바이트 흔적(`GDScript`·`CSharpScript`) 검사·압축(RSCC)이면 로드 안 함. 로드 뒤 SceneState·Animation·Resource 속성으로 같은 코드 이름의 `rule_issues`(패리티), 인스턴스 재귀(방문 집합 · 깊이 8 → `SECURITY_SCENE_FORBIDDEN_PROPERTY` what = instance depth), 모듈 밖 인스턴스 = `SECURITY_SCENE_EXTERNAL_DEPENDENCY`(`instance_path`·`instance_of`). 훅 = `get_base_script()` 사슬의 `resource_path` == `hook_bases` 경로 · `is_abstract` · `can_instantiate` · 로드 중 엔진 오류 수. 시험용 `loaded_paths`(실제로 load()한 경로) · `dispose()`.
- `core/infrastructure/module/res_module_source.gd` — `inspect_scene` 구현(P1 스텁이었음): B = `get_dependencies()` 항목마다 uid 풀기(`uid::type::path` · 한 조각 `uid://…`) → UID_MISMATCH(가리킴/못 풂/한 조각 꼴 언제나) · 스크립트 대상 · 모듈 밖(공개 Core 경로 제외) · 대상 없음 / external 바이너리 = `SECURITY_EXTERNAL_BINARY_RESOURCE`(읽지 않음). B* = 텍스트면 SceneTextScanner(`set_script_rules`가 있을 때). 보조 `set_public_scene_dependencies` · `set_script_rules`(조립·CLI가 넣는다).
- `core/data/modules/module_script_rules.json` — `scene_rules` 키 9개(§6.4 JSON + `Texture2D`) = `pre_import_check.py` `DEFAULT_SCENE_RULES`(같은 값 — 시험).
- `tools/ci/pre_import_check.py` — `.gd`: 실제 토큰화(ScriptSourceScanner 어휘와 같은 규칙, fail-closed `GD_LEXICAL`)로 `static`·`@tool`. 씬: SceneTextScanner와 같은 알고리즘(코드 이름 = `SECURITY_` 뗀 것 — 견본 36개 코드 집합 대조 시험). `.import` 여러 줄 값. 바이너리 = 경고 줄(`PRE_IMPORT_WARNING`) + 스크립트 흔적이면 위반. 마지막 줄에 `warnings=<w>` 추가(판정기 `PASS violations=0` 앞부분 불변). `--print-default-rules`.

## 3. 정본과 다르게 한 곳 (N-K)

- **N-K01** 어휘 단계의 위 꼴(삼중 따옴표 · raw 문자열 · 줄 이음 문자열 · ASCII 밖 이름 · 탭/공백 섞음 · `;` · 16진수 등)을 문법 밖으로 거부 — 정본 문법이 이 꼴을 말하지 않는다. 이유: 검사기와 엔진의 토큰화가 어긋나는 자리 = 숨긴 코드(E-K2가 실측 예). 모듈 작성 비용: `"""` 대신 `#` 주석, 문자열은 한 줄.
- **N-K02** `range()` 인수 상수 |값| ≤ 1,000에 더해 **반복 횟수 ≤ 1,000**(정본 "한 호출당 반복 상한 10⁶"의 뜻 — `range(-1000, 1000)`은 2,000회).
- **N-K03** 문자열 리터럴 금지 조각에 `uid://` 추가(H-3 ⑤의 뜻 — 리소스를 가리키는 문자열).
- **N-K04** `scene_rules.allowed_resource_types`에 `Texture2D` 추가 — §3.6.2a 표("Texture2D 계열")에는 있고 §6.4 JSON 예에는 빠짐. 편집기가 그림 `ext_resource`를 `type="Texture2D"`로 쓴다. `PackedScene`은 §6.4대로 `external_only_resource_types`(예전 C0b 기본값은 `allowed_resource_types`에 섞어 둠 → 정리).
- **N-K05** 씬 값 안 생성자 허용 목록(`Vector*`·`Color`·`NodePath`·`SubResource`·`ExtResource`·`Packed*Array`·`Array`·`Dictionary` …) — `Resource("…")` · `Object(…)` · 그 밖 생성자 거부. **E-K1(P4-K 실측)**: `.tscn` 노드 속성 `metadata/x = Resource("res://victim.gd")`만으로 씬 `load()` 때 그 스크립트가 로드돼 `static` 초기화가 돌았다 — `get_dependencies()`는 `[]`, 기존 §3.6.2a 규칙(스크립트·타입·트랙·식·연결·경로)은 모두 통과. `Object(RefCounted, …)`는 로드 때 엔진 객체를 만든다. 정본 §3.6.2a·§3.4.9에 이 규칙과 코드(지금은 `SECURITY_SCENE_FORBIDDEN_TYPE` what = value / 스크립트 경로면 `SECURITY_SCENE_HAS_SCRIPT`)를 적어 달라 = CR-K1.
- **N-K06** GodotModuleProbe가 로드 전에 스스로 S-4·씬 텍스트 관문을 돈다(포트 계약 "호출자 책임"에 더한 겹 방어). 결과: S-4를 못 지나는 견본(`extends RefCounted` · `@abstract`)은 제품 프로브로는 S-5·S-6 판정까지 가지 않는다 — 판정 자체는 `text_gate = false`(시험 전용 생성자 인수)로 본다. MT-084의 "FULL `SECURITY_SCRIPT_BAD_BASE`" 기대는 S-4를 통과하는 참조 불일치 견본(`hooks_bad/mismatch` — `extends CutsceneHook`을 hub_presentation으로 선언)으로 보였다 = Q-K1.
- **N-K07** `inspect_scene().rule_issues`에 B 판정(uid·스크립트 의존·모듈 밖·누락)과 B* 텍스트 판정을 **함께** 담고 `details.stage`로 구분 — 검증기(G10)는 파일 이름만 붙여 옮기고, 릴리스 builtin 부팅은 `stage == "B*"`를 버리면 된다(P4-M 연결 안내 — CR-K3).
- **N-K08** `SceneTextScanner`가 `.import`도 받는다(경로 확장자로 분기) — `SECURITY_IMPORT_SCRIPT`의 텍스트 검사기를 하나로(§3.6.2 ③, ModuleSourcePort.read_text로 읽은 글).
- **N-K10(소유 밖 시험 2줄 — Queen 확인 요청)**: 기존 시험 둘이 "P4-K 전" 상태를 단언하고 있어 이 가지에서 깨졌다(첫 CI run `20261208T105012Z-fa3011c-qyrn` — V2·V5·V7). 둘 다 그 단언이 P4-K를 가리킨다: `tests/unit/domain/progression/test_spine_progression_data.gd` 131행 `scene_rules … is_empty()   # N-S11 — P4-K가 채운다` → `has("allowed_node_types")`(단계 2 소유 A — 한 줄), `tests/unit/infrastructure/module/test_res_module_source.gd` `test_inspect_scene_is_phase4`(스텁 `not_implemented` 단언) → `test_inspect_scene_reads_text_without_loading`(구현 단언 — 소유자 없음, 대상 코드는 K 소유). 정본 결정을 몰래 바꾼 것이 아니라 "아직 없음" 단언을 지운 것이지만 소유 밖이라 적는다.
- **N-K11(Queen 결정 라운드 — CR-K2 같은 커밋)**: `scene_perf_check.gd`의 모듈 안 builtin 바이너리를 위반 → 경고로 바꾸며 그 자기 시험 `tests/unit/tools/test_scene_perf_check.gd`(PB-T03 — 위반 40→39 · 경고 1→2 · 코드 수)와 견본 `tests/fixtures/scene_perf_check/expected_bad.txt`(한 줄 삭제)를 함께 고쳤다(도구와 묶인 기대값 — 소유 밖 2파일).
- **N-K12(Queen 결정 라운드 — 원인 · 수정)**: main CI `20261208T111100Z-02d0bc2-a4vy` 실패 4개 중 3개(`test_fixture_modules_are_canonical_with_zero_issues` · `test_release_build_boot_skips_lexical_but_debug_boot_runs_it` 외 같은 원인)의 원인 = **스캐너 거짓 양성** — P1 시험·부팅 도우미가 `script_rules = null`로 검증기를 만들고 검증기가 빈 `ModuleScriptRules.new()`를 넘김 → 빈 허용 목록 = 모두 거부(`section [gd_scene]/[node]/[gd_resource]/[resource] is not allowed` — 같은 메시지 지움 뒤 파일마다 2개). 정본은 그 견본을 금지하지 않는다. 수정 = `ModuleScriptRules.CANONICAL`(데이터 파일과 같은 값 — 시험) · `effective()`: 규칙이 없으면 정본 기본값으로 검사(빈 규칙 = 모두 거부 아님). **MT-008 원인(한 줄)**: P4-M 시험 견본 스크립트가 `extends RefCounted`(정본 S-4 밖 — `extends`는 훅 기반 3종 이름만) → 거부가 맞다, M이 `valid_hooks/hook_demo`로 바꿀 몫.
- **N-K13(중복 보고 관찰 — Queen 결정: 단계 6에서 판정 자리 하나로)**: 검증기(G10 `_judge_dependencies` + `_add_unique`)와 `inspect_scene().rule_issues`가 같은 B 판정을 내도 메시지가 같아 지워진다 — uid 위장·글자 변형·모듈 밖 의존에서 중복 0 확인. 같은 코드가 여러 줄 남는 곳은 근거가 다른 경우뿐(`external_script.tscn` HAS_SCRIPT ×3 = 의존 B · `ext_resource` 줄 · `script =` 줄, `embedded_script.tscn` ×2 = 내장 `sub_resource` · `script =` 줄). `dependency_refs`의 path 칸 uid 한 조각 꼴은 사실 값(`path` = 그 글자, `uid` = "")으로 고쳐 M의 판정이 한 조각 꼴을 알아보게 했다.
- **N-K14(단계 3 — 견본 정리, CR-G5)**: 내 견본 모듈 10개(`valid_hooks/hook_demo` · `scenes_exec/exec_world` · `scenes_uid/{nested_exec,uid_disguise,uid_ok,text_variants,text_variants_ok}` · `scenes_glb/glb_world` · `scenes_bad/bad_scenes` · `external_root/side_effect_world`)의 manifest·world·stages·locales를 P4-G 견본 `p4_exec/exec_world`(견본 W2 이름만 바꾼 깨끗한 모듈) 사본으로 — module_id만 바꿈, 씬·스크립트·manifest `scripts`는 그대로, 허브에 NPC 앵커 마커 `NpcOtto`. 이제 부팅(G7·G9)에서 **보안 코드만** 남는다(깨끗한 대조 견본은 문제 0·loaded). `hook_demo`는 스테이지 하나(s01 = 3×1 단순 판 — P4-M MT-008의 덧씌우기와 같은 꼴이라 그 시험도 그대로 통과).
- **N-K09** 여러 줄 절 머리(`[ext_resource …\n…]`)는 받는다(엔진이 공백으로 읽음 — MT-195 ④ 오탐 0). 절 머리 뒤·값 뒤 같은 줄의 추가 내용은 거부(N-K01과 같은 이유).

## 4. 막은 우회 (견본 = `tests/fixtures/modules_text/scripts/bypass_*.gd` · `scenes/bypass_*` · `imports/bypass_*` — 시험이 하나씩 거부를 확인)

| 갈래 | 시도(견본 이름) | 막는 곳 |
|---|---|---|
| 문자열로 만든 호출 | `hub.call("is_" + "valid")`(string_built_call) · `callv`(callv_array) · `Callable(hub, "x")`(callable_ctor · s4_callable_ctor) · `str_to_var("Object(…)")` · `convert`·`type_convert`·`dict_to_inst`·`instance_from_id`·`weakref` | Object 메서드·전역 함수 허용 목록 |
| Callable 새기 | `schedule(1, _tick.bind(1))` · `{"f": _tick}` · `_store(_tick)` · 람다 `func():` · `Array.map(func…)` · `var f: Callable` | S4-G3(이름 하나만, schedule 둘째 인수만) · 타입 목록 |
| 로드 | `load`·`preload`(식·const) · `ResourceLoader` · `extends "res://…"` · `const X = preload(…)` · 함수 이름 `load`로 가리기(shadow_load) | 식별자·선언 이름 예약 |
| 씬 트리·밖 접근 | `get_node("../../App")` · `get_parent()` · `get_tree()` · `$Node` · `%Name` · `^"/root"` · `self`·`super` | 이름 해석(자기 함수만) · 어휘 |
| 엔진 싱글톤·클래스 | `OS`(`execute`) · `Engine.get_singleton` · `ClassDB.instantiate` · `FileAccess`·`DirAccess`·`ProjectSettings`·`Time`·`Input`·`DisplayServer`·`*Server` · `JavaScriptBridge` · `HTTPRequest` · `Node3D` 타입 · `Object` | 허용 목록 밖 이름 |
| 로드 때 실행 | `static var x = OS.execute(…)` · `static func _static_init()` · 내부 클래스 `class Inner: static var …` · `@tool` · 엔진 가상 `_init`·`_notification` · `get_hook_kind` 재정의 | static·class·주석(annotation)·예약 이름 |
| 리플렉션 | `hub["_valid"]`·`progress["…"]`(객체 첨자 = get) · `progress.world_completed = true` · `"x" in hub` · `is`·`as` · `hub.get_class()` · `tr()` · `set/get/set_meta/emit_signal/notification/has_method/free` | 첨자 수신자 = 값 타입만 · 좌변 규칙 · 연산자 목록 · S4-G2 |
| 스코프 혼동 | 블록 밖 지역 변수 사용(scope_leak) · 매개변수가 멤버 가림 · `var ProjectSettings: Array`(PascalCase 지역) · 멤버 `var clamp`(전역 가림) | 블록 스코프 · 이름 꼴 · 예약 |
| 숨김(어휘) | 여러 줄 `"""` 뒤 `static`(triple_quote) · 문자열 줄 이음 `"a\`↵`b"; static …`(string_continuation) · `r"\"`(raw_string) · 전각 `ｙ` 이름 · 주석 안 외톨이 CR · 탭/공백 섞음 · BOM · `stat\`↵`ic`(키워드 쪼개기 — 키워드가 되지 않음을 확인) · 주석·문자열 안 금지 단어(오탐 0 확인 — ok_comment_and_string_words) | 어휘 fail-closed |
| 끝없는 실행 | `while` · `await` · 재귀(직접·간접) · `for` 3중첩 · `range(n)` 변수 · `range(5000)` · `range(BIG)`(큰 상수) · `range(-1000, 1000)` · `for k in [..]` · `match` 바인딩·`when` · 식 중첩 60 | H-3 ①② + N-K02 · 중첩 상한 |
| 그 밖 문법 | `;` 이어 쓰기 · `/=` · 비트 연산 · `not in` · `:=` · `Dictionary[K,V]` · 기본 매개변수 · `breakpoint`·`assert`·`yield`·`enum`·`signal`·`class_name`·`@onready`·`@export`·`@warning_ignore` · 사슬 접근 `a.b().c()` · `Vector3.ZERO` | 허용 문법 밖 |
| 씬 — 로드 때 실행 | 값 `Resource("…gd")`(E-K1) · 중첩 `{"a": [Resource(…)]}` · `Object(RefCounted, …)` · `Callable()` · 타입 있는 배열의 스크립트 타입 인수(typed_array_script) · `type="Resource" path="….gd"` · `"script" = …`(따옴표 키) · `script_class=` | 값 생성자 허용 목록 · 스크립트 판정 · 로드 전 관문 |
| 씬 — 구조 숨김 | 값 뒤 같은 줄 `[connection …]` · 절 머리 뒤 같은 줄 · `;[connection …]` · 안 닫힌 문자열 · 모르는 절 `[resource_loader …]` · 문자열 안 `[connection]`(오탐 0 확인) | 한 줄 한 값·절 |
| 씬 — 실행 가능한 데이터 | method 트랙(.tscn·.tres) · AnimationTree `advance_expression` · `[connection]` · `/root` 경로·`..` 트랙·씬 루트 AnimationPlayer·`root_node` · `Mesh:script`·`process_mode`·`mesh` 트랙 · `groups=`·`instance_placeholder` · BoneAttachment3D 외부 뼈대 · `Camera3D`·`Timer`·`HTTPRequest`·`SubViewport`·`Label3D`·`Shader`·`ShaderMaterial`·내장 `PackedScene` | §3.6.2a 허용 목록 |
| uid 위장 | uid = Core 씬 · path 칸 uid 한 조각 · 상대 path · 공백·여러 줄·uid 칸 2개·path 칸 2개(MT-195) | 엔진 출력(`get_dependencies` + ResourceUID)으로 판정 |
| 가져오기 | `import_script/path` · `nodes/root_script=Resource(…)` · `_subresources` 안 `"script": Resource(…)` · `Resource ( "…" )`(공백) · 값 `Object(…)` — `.import`는 엔진이 ConfigFile로 읽을 때 그 자리에서 로드·생성한다 | `.import` 텍스트(공백 지우고 비교) |
| C0b(엔진 밖) | E-K2: `"""`↵`…""" + "x"; static var …` · `"a\`↵`b"; static var …` — **예전 줄 단위 C0b를 지나 C2(check_scripts)에서 실행됨을 실측** | 토큰화 fail-closed |
| 프로브 | external(user://) 스크립트·씬 로드 시도 · 텍스트 위반 스크립트 · 스크립트 든 씬 · 모듈 안 바이너리의 스크립트 흔적·압축 바이너리 | 로드 전 관문(N-K06) |

## 5. 못 막는 것 (알려진 한계 — R-α 검토 대상)

1. **호출 사슬로 곱해지는 반복**: 함수마다 반복 ≤ 1,000 × 중첩 2 = 10⁶이지만, 반복 안에서 다른 자기 함수(역시 10⁶)를 부르면 곱해진다(재귀는 금지, 사슬은 허용). 정적 상한 없음 → 런타임 H-6(500 ms 넘으면 그 훅 끔 — 이미 멈춘 프레임은 못 되돌림)에 기댄다. 메모리(반복 안 `append`·문자열 덧붙이기)도 같다. 막으려면 "호출 그래프 가중 반복 상한" 규칙(설계는 쉬움)을 정본에 — Q-K2.
2. **허용된 파사드의 남용**(말풍선·효과·예약 도배): 스캐너가 아니라 H-5 사용량 상한(P4-H)이 막는다.
3. **builtin 바이너리 씬·리소스**(U-MS-20 경고): 텍스트 검사 불가 — 프로브의 바이트 흔적 검사(`GDScript`·`CSharpScript` 문자열)와 압축 거부는 휴리스틱이다. 리뷰 규칙 H-2 + "텍스트로 저장" 권장 유지.
4. **모듈 밖(Core·저장소) 파일은 프로브가 따라가 검사하지 않고 로드할 수 있다**(uid 위장의 실제 대상 등) — 신뢰 = 저장소 코드. B 단계가 `SECURITY_SCENE_UID_MISMATCH`·`SECURITY_SCENE_EXTERNAL_DEPENDENCY`로 거부하므로 정상 흐름에서는 FULL까지 오지 않는다.
5. **CI C2(check_scripts)는 모든 `.gd`를 로드한다** — C0b는 로드 때 코드가 도는 꼴(`static`·`@tool`)과 토큰화 실패만 막고 전체 S-4는 C5(FULL 검증기)에서 돈다. 정적이 아닌 코드는 로드만으로 돌지 않으므로(E-1~E-3) 현재 모델에서는 충분.
6. **`text_gate = false` 생성자 인수**: 시험 전용인데 제품 코드가 쓰면 겹 방어 한 층이 빠진다(검증기 S-4는 남음). 계층 검사 규칙으로 `tests/**` 밖 사용 금지를 제안 = CR-K4.
7. **엔진·문법 변화**: 새 Godot 판이 새 문법·전역 이름을 더해도 허용 목록 방식이라 거부 쪽으로 기운다. 단 값 타입 메서드(표 안)가 새 판에서 위험한 일을 하게 되면 표를 다시 봐야 한다(엔진 올릴 때 점검 목록).
8. **NUL 바이트**: 엔진(`GDScript` 로드)과 검사기(`get_string_from_utf8`) 모두 NUL에서 글을 자른다(E-K3 실측 — NUL 뒤 `static var`는 실행되지 않음). 같은 읽기 경로를 쓰는 동안만 성립.
9. **내보낸 빌드**: 원본 `.gd`·`.tscn` 글이 없으면(U-MS-04) 텍스트 관문이 돌 수 없다 — 런타임 ModuleScriptLoader(P4-H)·월드 진입 재확인(P4-G)의 결정 몫.
10. 의도적 우회 전반: GDScript에 샌드박스가 없다(ADR-0006) — 위 표는 "알려진 꼴"을 막을 뿐, builtin 안전의 최종 근거는 출처 + `modules/*/scripts/**` 리뷰(H-2).

## 6. 계획 ID (41) 상태

| 파일 | ID | 상태 |
|---|---|---|
| `tests/module/test_security.gd` | MT-081 · 082 · 083 · 084 · 085 · 086 · 087 · 088 · 089 · 090 · 091 · 092 · 093 · 094 · 097 · 180 · 181 · 182 · 183 · 184 · 185 · 186 · 187 · 190 · 191 · 193 · 195 (27) | 실행·통과(081·082·092·093 = 제품 검증기 G0·G9 + P4-M 표 구동기 `module_case_runner` 재사용) |
| `tests/module/test_json_strict.gd` | MT-100~109 (10) | 실행·통과 |
| `tests/unit/tools/test_pre_import_check.gd` | MT-189 (1) | 실행·통과 |
| `tests/integration/module/test_scene_security_flow.gd` | MT-080 · MT-188 · MT-192 (3) | 실행·통과 — 080 = 제품 HookHost·ModuleScriptLoader + 실제 앱 흐름(허브 → 퍼즐), 188·192 ① = 릴리스 부팅 → 실제 앱 셸 월드 진입 → SceneManager 입구 검사가 **제품 GodotModuleProbe**로 인스턴스 전 거부 |
| 미작성 | 없음 | — |

### 6.1 단계 3에서 더한 단언 (이미 태그한 ID의 남은 몫 — 모두 끝)

- 검증기 중계(P4-M G10): MT-087(external — ModuleService 부팅 격리·월드 등록 0) · 088·090(`bad_scenes` FULL quarantined) · 089(external FULL — `SECURITY_EXTERNAL_BINARY_RESOURCE`·`SECURITY_SCRIPT_IN_EXTERNAL`·HAS_SCRIPT) · 180(디버그 부팅 `exec_world` quarantined, 코드 = MT-180 집합) · 181(external FULL — 부팅은 신뢰 상승에서 먼저 멈춘다) · 191·195(release·debug 부팅 quarantined / 대조 `uid_ok`·`text_variants_ok` 문제 0·loaded). 모두 로드 0(`has_cached`).
- 런타임(P4-H): MT-084 = 로더 `scan_rejected`(① — load 0)·`bad_base`(②) + HookHost 종류 불일치 참조 → `HOOK_LOAD_FAILED`(phase runtime) · 그 훅만 끔 · 모듈은 그대로 available · MT-085 = 로더 `scan_rejected`(@abstract — load 0).
- 월드 진입 재확인(P4-G): MT-192 ① · MT-193 R(glb 허브 — Camera3D·DirectionalLight3D) · MT-188 전체 — 실제 앱 셸(P4Shell) · `FakePlatform.debug_build = false` · 제품 `GodotModuleProbe`.

## 7. 실제로 돌린 명령과 결과

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `git merge-base --is-ancestor 3b6eeb0 HEAD` | 참(시작 HEAD = `3b6eeb0`) |
| `BOKO_GODOT_HOME=<scratch> tools/ci/g --headless --path . --import` → `--script res://tools/ci/check_scripts.gd` | 종료 0 · 견본 추가 뒤 `CHECK files=495 errors=0` |
| `tools/ci/check_layers.sh` | `LAYER_CHECK RESULT: PASS violations=0 files=573` |
| `python3 -I tools/ci/pre_import_check.py --root <scratch C0b 견본>`(고치기 전) | E-K2 견본 2개(여러 줄 `"""` · 문자열 줄 이음 뒤 `static var`) **`PASS violations=0`** — 우회 실측. Godot는 두 견본의 정적 초기화를 실행(`PWNED_TRIPLE`·`PWNED_STRCONT` 출력) |
| 같은 명령(고친 뒤) | `PRE_IMPORT_VIOLATION … GD_LEXICAL` × 2, `FAIL violations=2` |
| 엔진 실측 E-K1 · E-K3(스크래치 프로젝트) | `metadata/x = Resource("res://victim.gd")` 씬 `load()` → victim `static` 초기화 출력, `get_dependencies` = `[]` / NUL 뒤 `static var` 는 엔진도 읽지 않음(`get_file_as_string` 길이 = NUL 앞) |
| 견본 대조(스크래치 하네스) | 스크립트 견본 142개 기대(토큰·줄) 일치 · 씬 31 + 가져오기 7 코드 집합 = SceneTextScanner = pre_import_check.py(파이썬 쪽 38개 불일치 0) |
| `tools/ci/run_tests.sh --add <새 suite 4개 + 고친 시험 2개>` | `Overall Summary: 44 test cases | 0 errors | 0 failures` |
| `tools/ci/run_ci.sh --phase 4`(커밋 `fa3011c`) | run `20261208T105012Z-fa3011c-qyrn` — 기존 시험 2개가 "P4-K 전" 단언으로 실패(V2·V5·V7) → N-K10 |
| **`tools/ci/run_ci.sh --phase 4`(커밋 `7e0921e`, 깨끗한 트리)** | run **`20261208T110024Z-7e0921e-bevo`** — `CI_VERDICT RESULT: FAIL failed_checks=10` = M1~M7·S1(모듈 CLI 없음 — 정상) · R1 `required=645 missing=182`(다른 작업자 ID + 내 미작성 6) · R3 `not_executed=9 failed=0`(창 모드). 그 밖 V1~V11 · PI · L1 · T1 · R2 · R4 · R5 · G1 PASS. testcase **1119**(단계 1의 1078 + 41) · `required_tests.json` `failed = []` · 내 ID 중 `not_executed` 0 · `missing_in_source` = MT-080·081·082·092·093·188 |
| `git merge --ff-only main`(Queen 결정 라운드 시작) | `02d0bc2`(P4-K·P4-M 병합)까지 빨리 감기 |
| `tools/ci/run_tests.sh --add test_module_boot_fixtures.gd --add test_module_discovery.gd`(고치기 전 재현) | 4 실패 — alpha·beta `SECURITY_SCENE_FORBIDDEN_PROPERTY` 2개씩(빈 규칙) · 디버그 부팅 loaded 0 · MT-008 `L1 FORBIDDEN_IDENTIFIER` ×3 |
| `tools/ci/run_ci.sh --phase 4`(커밋 `0178313` — 빈 규칙 거짓 양성 수정) | run `20261208T112437Z-0178313-kkk4` — M1~M7·S1 PASS(`stages_solved=12`, `checks=157`) · `failed = ['MT-008']`(P4-M 견본) · testcase 1258 · L1·T1·PI·V3·V6·V11 PASS → **병합 가능 지점** |
| 계층 규칙 확인(CR-K4) | 제품 경로에 `GodotModuleProbe.without_text_gate()`를 일부러 넣음 → `LAYER_VIOLATION … R-15 without_text_gate` · `FAIL violations=1` → 지우고 `PASS violations=0 files=626` |
| **`tools/ci/run_ci.sh --phase 4`(커밋 `f9f4d3b` — 결정 라운드 전부)** | run **`20261208T113950Z-f9f4d3b-bs92`** — M1~M7·S1 PASS · `failed = ['MT-008']`(P4-M 견본 — CR-K7) · testcase 1262 · 내 ID `missing_in_source` = MT-080·188만 · `not_executed` 0 · R4 656 · G1 깨끗 |
| `git merge --ff-only main`(단계 3) | `e70dc6d`(P4-K 2차 `6bfac76` · P4-R·G·H·U 병합 뒤)까지 빨리 감기 |
| 견본 부팅 확인(스크래치 하네스 — 제품 검증기 · 실물 Core 데이터) | 10개 모듈 release·debug·FULL: 깨끗한 것 `loaded []`, 보안 견본은 보안 코드만 |
| `tools/ci/run_tests.sh --add test_scene_security_flow · test_security · test_module_discovery · test_pre_import_check` | `43 test cases | 0 failures` (단언이 실제로 도는지 — 일부러 틀린 기대 2개를 넣어 실패 2 확인 후 되돌림) |
| **`tools/ci/run_ci.sh --phase 4`(커밋 `0ad26a6`)** | run **`20261208T130222Z-0ad26a6-guh8`** — 내 ID 41 모두 통과(누락·미실행·실패 0) · M1~M7·S1 PASS · testcase 1380 · 실패 = main 기존(위 머리) |
| `python3 docs/_shared/review/r1/run_all.py > build/scratch/K/r1.log 2>&1; echo $?` | 중간 1회 1(REF-LINK — 메모의 타입 있는 배열 견본 글자를 마크다운 링크로 읽음 → 고침) → **0** `R1 ALL PASS` |
| `python3 docs/_shared/review/r2/run_all.py > build/scratch/K/r2.log 2>&1; echo $?` | **0**(`r2/out` 변경 없음) |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/K/planned.json` | `PLANNED_TESTS RESULT: PASS total=656 r4=pass` |
| 커밋마다 `git diff --cached` 더한 줄의 `/Users/`·`/Volumes/`·`/private/` | 0 |

- Mock 구분: `InMemoryModuleSource`(MT-086·091·094·100~109 검증기 흐름 — 파일 I/O 없음) 만 대역. 스캐너·프로브·`ResModuleSource`·엔진 로드·SceneState·`get_dependencies`·ResourceUID·하위 프로세스(python C0b)는 실물. `tests/support/raw_dir_module_source.gd`(가져오지 않는 폴더 읽기 — 제품 `ResModuleSource` 상속)를 MT-180·181에.

## 8. 변경 요청 · Queen 결정 요청

- **처리됨(Queen 결정 라운드)**: Q-K1 수용(MT-084 행 정정 — MODULE_SYSTEM v0.7.6) · Q-K2 = 넣지 않음(알려진 한계 — §6.4 H-3 ⑦에 기록, R-α 재검토) · Q-K3 = 새 코드 없음(C0b `PRE_IMPORT_WARNING`·C4 `SCENE_PERF_WARNING` 줄만) · Q-K4 = 새 코드 없이 `ok = false` + `rule_issues` · CR-K1 정본 반영(§3.4.9 설명 · §3.6.2 ② -0·④ · §3.6.2a 값 생성자 행 · §6.4 H-3 ⑦·JSON `Texture2D`·꼴 검사·정본 기본값) · CR-K2 `scene_perf_check` 모듈 안 builtin 바이너리 = 경고(N-K11) · CR-K4 `GodotModuleProbe.without_text_gate()`(시험 전용 정적 생성 — 생성자 셋째 인수 없앰) + `layer_rules.json` `forbidden_calls_from["res://"]`(R-15, 예외 `res://tests/`·정의 자리) — 제품 경로에 일부러 넣어 `LAYER_VIOLATION … R-15 without_text_gate` 확인 후 지움 · CR-K5 `from_dict` `scene_rules` 키 9개 꼴 검사 · N-K10 승인 · CR-K3 = 단계 6.
- **CR-K6(남은 문구 — 이번에 허락된 절 밖)**: MODULE_SYSTEM §2.1 `scenes/` 행의 "v0.7.2 주의(C4가 모듈 안 바이너리를 위반으로 센다)"와 §14.1 U-MS-20 행, PERFORMANCE_PLAN §5.5의 같은 문구 — 이제 C4는 경고(CR-K2). 소유자 또는 단계 6 정본 반영에서.
- **CR-K7(P4-M)**: MT-008 견본을 `valid_hooks/hook_demo`(정본 꼴 훅 3종 — S-4·S-5·S-6 통과 확인됨)로.
- **CR-K8(P4-G/통합 — `presentation/app/scene_manager.gd`)**: 입구 검사 실패 BokoError가 프로브 `rule_issues`의 `codes`만 옮기고 `instance_path`(하위 씬 위반의 자리)는 버린다 — MODULE_SYSTEM MT-192 ①의 `details.instance_path = PropA`는 지금 프로브 결과(②)로만 확인된다. `check_hub_entry`가 첫 위반의 `instance_path`·`instance_of`를 args에 더하면 REF_ENTRY_SCENE_FAILED details로 그대로 간다(GameManager T18은 args를 복사).

## 9. 그 밖

- 견본 생성 스크립트는 저장소에 넣지 않았다(`build/scratch/K/` — `gen_scripts.py`·`gen_scenes.py`·`gen_modules.py`·`gen_json.py`·`gen_binaries.gd`). 바이너리 견본(`exec_method_track.scn`·`bin.scn`·`rigged.glb`·`camera_light.glb`)은 `gen_binaries.gd`로 만들어 커밋했다(GLTFDocument · ResourceSaver).
- 가져오기 견본의 `.gd`는 C2가 모두 로드한다 — 내용은 해가 없게(표지 = 엔진 메타·user:// 표지 파일). `hooks_bad/static_bomb`은 C2 프로세스에서 표지 파일을 쓸 수 있어 시험이 먼저 지운다.
