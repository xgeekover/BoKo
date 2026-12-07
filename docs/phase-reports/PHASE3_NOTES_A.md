# Phase 3 메모 — P3-A 블록·편집 모델·검증기 (단계 2, 작업자 메모, 정본 아님)

> 지시: Queen → P3-A(2026-12-07). 읽은 것: `PHASE3_STEP2_BRIEF.md` 전부 · `PHASE3_PLAN.md`(작업 분해 P3-A 행·부록 A·부록 C) ·
> `PHASE1_WAVE1_BRIEF.md` §2~§5 · `PHASE3_NOTES_S.md` §3·§9 · CODING_ENGINE §1·§2·§3·§4·§13.1~§13.3 · DATA_MODEL §1.3·§1.5·§2.1·§4·§5 · ADR-0014.
> 기준 커밋 `ff8976c`(main). 브랜치 `worktree-agent-a0351ecdf405bb7e0`.

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `ff8976c`, 작업 트리 깨끗, R1(문서) `R1 ALL PASS`(192/192) |
| A. BlockRegistry | 완료 | REG-01~14 등록 규칙 · can_place/can_place_in_input · build_palette |
| B. ProgramModel 편집 모델 | 완료 | EditOp 14종 apply/can_apply · 되돌리기 100 · drop_targets DT-1~8 · ED-CUR1~5 · 자동 채움 · ED-L1 |
| C. ProgramValidator | 완료 | 34코드 · P1~P5 결정적 순서 |
| D. CR-19 · Q-7 | 완료 | CE §1.3·§1.5·§14.6(v0.4.2) · ko·en `blocks.json` |
| E. 시험 78 | 완료 | `tests/unit/coding/test_{block_registry,program_model,program_validator}.gd` — 13·26·39(+ ID 없는 ED-CUR3 확인 1) |
| F. 변이 | 완료 | 9개(파일마다 3) 모두 잡힘 — §6 |
| G. run_ci --phase 3 | 완료 | §7 — 기준(ff8976c)과 같은 꼴: R1(남의 ID 누락)·R3(창 모드 P1·P2 5개 — 기준에도 있음) |

## 2. 만든 것

| 파일 | 내용 |
|---|---|
| `core/domain/coding/block_registry.gd` | **REG-01~14 등록 규칙**(`register`·`register_catalog` 안, 실패 = `block_def_invalid{block_id, rule}`, REG-13 = `Result.warnings`만) — REG-01 CoreId · REG-03 LocKey 꼴(존재는 i18n 검사) · REG-05 열거 · REG-06 유형↔출력 · REG-07 문맥 · REG-08 처리기 표·`repeat_input` · REG-09 입력 · REG-10·11 슬롯 · REG-12 레벨·개념 · REG-14 since_core. REG-04(아이콘 존재)는 정본대로 CoreDataLoader, REG-15·16은 REG-T02·T03 시험 · **`can_place`/`can_place_in_input`**(CP-1~4, 슬롯 `input:<이름>`은 입력 질의로) · **`build_palette`**(§2.6 1~4단계) |
| `core/domain/coding/program_model.gd` | **편집 연산** `apply`/`can_apply`(EditOp 14종 — ED-INS·MOV·DEL·SET·WRAP·UNWRAP·DUP·FN(정의·삭제)·VAR 4·BATCH, ED-R1~R3) · **되돌리기** 100칸(ED-U1~U5, 명령 패턴 — 아래 N-A-06) · **`drop_targets`**(DT-1~8) · **삽입 커서** ED-CUR1~5(`get_cursor`·`set_cursor`·`tap_target`) · **자동 채움** §3.6 · **초안 복구** ED-L1 · `set_read_only` |
| `core/domain/coding/program_validator.gd` | **34코드**(구조 22 + 의미 12) · P1 형식 → P2 노드 순회(명시적 스택) → P3 참조(호출 그래프 반복적 DFS) → P4 한도·팔레트 → P5 경고 · `has_errors` · `input_range`(블록 범위 ∩ `palette.input_limits` ∩ ±9999 — 편집 모델 SetParam과 같은 함수) |
| `core/domain/coding/edit/edit_op.gd` | `duplicate_node` 생성자 더함(정본 `duplicate`는 클래스에서 부를 수 없음 — CR-A1) |
| 값 객체 머리 주석 | `placement_check`·`palette_item`·`palette_flags`·`slot_address`(“스텁” 표기 → 값 객체) |
| `docs/coding-system/CODING_ENGINE.md` v0.4.2 | CR-19: §1.3 이름 2개·"설명" 열 = 전문(`help`) · §1.5 글자 수 규칙 + 줄인 `desc` 4개 표 + Q-7 프리셋 이름 · §14.6 변경 이력 줄(“Queen D-057 CR-19”) |
| `localization/{ko,en}/blocks.json` | ko 이름 `repeat_until` "될 때까지 반복"·`sense_goal` "목표에 왔나?" · `core.func.preset_a~h` ko 별·달·구름·무지개·잎·방울·로켓·물고기 / en Star·Moon·Cloud·Rainbow·Leaf·Bell·Rocket·Fish(GAME_DESIGN §8.5, 그림 글자 없음 — 글꼴 검사) · `note` 갱신 |
| `tests/fixtures/programs/dm_5_{1_example,4_functions_variables}.json` | DATA_MODEL §5.1·§5.4 JSON 그대로(PM-T01·T02·PV-T01) |
| `tests/fixtures/blocks/blocks_plus_turn_around.json` | 실제 30종 + CE §2.7 `turn_around`(experimental) — REG-T14, **P3-G REG-T10이 같은 파일을 쓴다** |
| `tests/unit/coding/test_block_registry.gd` | REG-T01~T09·T11~T14(13) |
| `tests/unit/coding/test_program_model.gd` | PM-T01~T26(26) |
| `tests/unit/coding/test_program_validator.gd` | PV-T01~T39(39) |

`blocks.catalog.json`·`core/data/blocks/blocks.json`: CR-19 대상으로 적혀 있지만 두 파일에는 이름·설명 **문장이 없다**(`name_key`·`description_key`·`help_key`만) — 고칠 것 없음(값 불변, 척추 시험 `test_blocks_json_is_the_catalog_draft` 그대로 통과).

## 3. 실제 / 스텁 / 대역 사용

| 시험 | 실물 | 대역 | 스텁 |
|---|---|---|---|
| REG-T01~T09·T11~T14 | 실제 `core/data/blocks/blocks.json` · BRIEF §4 표(REG-T02·T03은 `res://docs/_shared/BRIEF.md`를 읽어 비교) · 픽스처 `blocks_plus_turn_around.json` · 실제 ProgramValidator(REG-T14) | ProgramBuilder(팔레트 시험의 프로그램 입력) | 없음 |
| PM-T01~T26 | 실제 레지스트리 · DM §5.1·§5.4 예시 | ProgramBuilder | 없음 |
| PV-T01~T39 | 실제 레지스트리(PV-T07은 `jump`만 끈 사본 카탈로그) · DM §5.1 예시 | ProgramBuilder | 없음 |

다른 작업자 스텁에 기대는 시험 0. PV-T40(컨트롤러 연동)·REG-T10(확장 블록 실행)은 부록 A대로 P3-G.

## 4. 정본과 다르게 한 곳 · 내가 정한 것 (N-A)

| # | 곳 | 무엇 · 왜 |
|---|---|---|
| N-A-01 | `can_place` 판정 순서 | 식 자리에서 **CP-4(출력 = expects)를 CP-3(accepts_block_types)보다 먼저** 본다. §2.5 표는 순서를 적지 않았고, 표 아래 예(`value_number` → `if.condition` = `type_mismatch`)와 REG-T11 기대가 이 순서여야만 맞는다(CP-3 먼저면 `wrong_context`) — 변이 M-REG-1로 확인 |
| N-A-02 | `build_palette` `function_define` | §2.6 "항목 대신 편집기 버튼"을 **항목 하나로 낸다**(버튼의 켜짐·꺼짐 = `enabled`, 정의 수 = `max_functions`면 `function_limit`). 버튼 상태를 편집기가 따로 계산하지 않게 한 곳에서. 변수 만들기 버튼은 블록이 아니라 항목 없음(편집기가 `max_variables`로) |
| N-A-03 | **`ProgramModel` `set_edit_context(registry, palette = null, limits = null)`** (새 공개 메서드) | 정본 `apply(op)`에는 레지스트리·팔레트가 없는데 DT-1(can_place)·DT-4(한도)·ED-SET 타입/범위·§3.6 int 기본값·ED-CUR 필수 식 칸·프리셋 변수 잠금은 그것이 있어야 판정된다. 편집기 `bind(program, registry, palette, limits)`가 넘긴다. 문맥이 없으면 그 판정만 건너뛴다(구조 규칙은 언제나) — CR-A2 |
| N-A-04 | **`ProgramModel` `from_raw(d)`** (새 정적) · `duplicate_deep` | `from_dict`는 형식 머리를 거부하고(P1 계약 시험) ED-L1로 `next_node_seq`를 고치므로, 그것으로는 검증기의 `bad_format`(PV-T02)·`bad_node_seq`(PV-T05)에 닿을 수 없다. `from_raw` = 검사·복구 없이 원본을 쥔다(검증기·모듈 검증기용). `duplicate_deep`도 `from_dict` 대신 원본 그대로 복사 — 척추판은 `ProgramModel` 기본 생성자(원본 `{}`)에서 null을 돌려줬다 — CR-A2 |
| N-A-05 | `drop_targets` | 후보 **전부**(main·functions 틈, 노드마다 문장 슬롯 틈·식 슬롯·식을 받는 입력)를 `ok`·`reason_code`와 함께 돌려준다(빛낼 것 = ok, 아닌 곳은 이유 문구 — §3.3 "짧은 이유"). 판정 순서 = DT-8(실행 중) → DT-7(끄는 노드가 잠김 — 모든 자리에 같다) → DT-1 → DT-5 → DT-2 → DT-3 → DT-4 → DT-6 → DT-7(잠긴 식 바꿔 끼우기). DT-5를 DT-2 앞에 둔 것은 자기 안 자리의 깊이 계산이 뜻이 없어서 |
| N-A-06 | 되돌리기 구현 | ADR-0014(스냅숏 기각)대로 명령 패턴: 연산 하나가 원본에 가한 **기본 변경**(붙이기·떼기·입력값·변수 넣기/빼기/필드)을 기록하고, undo = 역변경을 거꾸로, redo = 같은 변경 다시. 역연산을 공개 EditOp로 만들지 않는다(삭제의 역 = "같은 ID로 다시 넣기"는 ED-INS가 아니므로) |
| N-A-07 | ED-L1 "로그" | domain은 로그를 쓸 수 없어(allowed_globals) **`Result.warnings` 1개**(`program_seq_repaired{from, to}`)로 알린다 — 호출자(StageManager)가 로그. 고치는 조건 = `next_node_seq`가 정수이고 가장 큰 `nN` 이하. 없거나 정수가 아니면 손대지 않는다(P1 `test_program_model_stub_round_trips_draft`가 `next_node_seq` 없는 초안의 왕복 동일을 요구) |
| N-A-08 | 잠금 범위(ED-R3) | 지우기·옮기기·감싸기·풀기는 **부분 트리 안에 잠긴 노드가 하나라도** 있으면 `locked`(잠긴 노드가 부모와 함께 움직이거나 사라지지 않게). SetParam은 그 노드 자신만. 복사본(ED-DUP)은 잠기지 않는다 |
| N-A-09 | 연산 실패 코드(§3.4 표 밖) | `not_found` · `not_contiguous`(PM-T11) · `not_wrapper` · `bad_op` · `function_limit`·`variable_limit`(ED-FN·ED-VAR 상한) · `bad_param`·`param_out_of_range`(ED-SET) · `function_in_use`·`variable_in_use`(+`args.node_ids` 문서 순) |
| N-A-10 | 검증기 세부 | 변수 `initial` 범위(`param_out_of_range`, node null)는 P2 맨 앞 · `unknown_function`·`unknown_variable`은 순회 순으로 섞어서 → `duplicate_function_id` → `duplicate_variable_id` → `recursive_call` · P5 = 노드별 경고(순회 순) → `unused_function` → `unused_variable` → `empty_program` · `empty_branch`(if_else 둘 다 빔)의 slot = `then` · `too_many_functions`는 넘친 정의마다 1개 · `bad_slot`은 슬롯 값의 JSON 꼴이 틀려도(목록 아님 등) · 함수 정의가 아닌 노드가 `functions`에 있으면 `wrong_context` · `function_define` 몸체 안 자기 호출도 "부름"으로 세어 `unused_function` 아님(그 자리는 `recursive_call`) |
| N-A-11 | 자동 채움 int 기본값 | §3.6 "명령 블록의 숫자 칸 = 블록 기본값"을 **int 입력 전부**에(`steps`·`count`·`value_number.value`), `palette.input_limits`로 좁힌 범위 밖이면 `min`. 템플릿의 `node_id`·`locked`는 지운다 |
| N-A-12 | `insert_node`로 `function_define` | 빈 `function_id`·이름을 `define_function`과 같은 규칙으로 채우고 상한이면 `function_limit` |
| N-A-13 | 더한 공개 보조(정본에 없음) | ProgramModel `tap_target(block_id, selected_node_id = "")`(ED-CUR3 — 탭한 블록의 자리, 거절 = null) · `is_read_only()` · `clear_history()`(ED-U4) · `depth_of(node_id)` / BlockRegistry 정적 `check_definition(def, core_version)`·`find_slot`·`find_input` + 상수 표 / ProgramValidator 정적 `input_range` / EditOp `duplicate_node` — CR-A2 |
| N-A-14 | 프리셋 변수 `set_variable_initial` | 정본(ED-VAR)은 삭제·이름 변경만 막는다 → 초기값 변경은 허용(그대로) |
| N-A-15 | `remove_node`로 `function_define` | 함수 삭제 규칙(`function_in_use`)을 그대로 쓴다 |
| N-A-16 | CR-19 셈 | 30자를 넘는 ko 설명은 척추 메모의 "10개"가 아니라 **9개**(첫 문장 5 + 줄인 문장 4) — CE §1.5에 9로 적었다 |

## 5. 계약 변경 요청 · Queen 결정 요청

| # | 무엇 | 사실(실측) | 제안 |
|---|---|---|---|
| **CR-A1** | CE §3.2 `static func duplicate(node_id) -> EditOp` | 클래스 이름으로 부르면 `GDScript`(Resource)의 `duplicate(bool)`이 잡힌다: `SCRIPT ERROR: Invalid type in function 'duplicate' in base 'GDScript'. Cannot convert argument 1 from String to bool.` → 이어서 `Parse Error: Class "EditOp" hides a global script class.`(PM-T17·T20 첫 실행) | 정본 이름을 **`duplicate_node`**로(종류 값 `&"duplicate"`는 그대로). 지금은 `duplicate_node`를 더하고 `duplicate`는 그것을 부르게 남겼다(인스턴스에서만 닿음). 편집기(P3-F)는 `duplicate_node`를 쓸 것 |
| **CR-A2** | CE §3.9·§2.2·§4.1 API | N-A-03·04·13의 더한 이름 | 단계 6 정본 반영 때 §3.9에 `set_edit_context`·`from_raw`·`tap_target`·`is_read_only`·`clear_history`·`depth_of`, §2.2에 `check_definition`·`find_slot`·`find_input`, §4.1에 `input_range`를 올릴지 |
| **CR-A3** | 옛 블록 이름 인용(내 소유 밖) | CE §3.2 ED-R3 줄·§9.3 표(`'목표에 도착했나?'`) · BRIEF §4 표 · UI_UX_SPEC §6.8 `endless_loop` 줄('~할 때까지 반복') · GAME_DESIGN `worlds/mystery_forest.md`·`worlds/sim/world_texts.py` · `docs/coding-system/prototype/gen_catalog.py` 92·122행(§1.3 표 생성기 — 이제 §1.3과 다름) | 단계 6 정본 반영 때 "될 때까지 반복"·"목표에 왔나?"로(BRIEF·생성기 포함) |
| **CR-A4** | `core.editor.drop.*` 키(P3-E `coding.json`) | `DropTarget.reason_code`로 나올 수 있는 값 = `wrong_context`·`type_mismatch`·`too_deep`·`too_many_nodes`·`block_limit`·`max_blocks`·`into_itself`·`recursive_call`·`locked`·`edit_locked` + **`function_limit`**(팔레트에서 `function_define`을 끌 때 상한) + `bad_slot`(후보는 정의에서 만들어 정상 흐름에서는 안 나옴) | P3-E가 DT 10개 + `function_limit`(+ 안전하게 `bad_slot`) 키를 ko·en에. 팔레트 이유 `core.editor.palette.{block_limit,max_blocks,need_function,need_variable,function_limit,variable_limit,locked_tutorial}`도 같은 카탈로그 |
| Q-A1 | 변수 프리셋 `core.var.preset_a~h` | Q-7은 함수만. GAME_DESIGN §8.5에 변수 이름(칸 수·개수·크기·풍선·사과·상자·꽃·돌)이 있고 `declare_variable(label_key)`가 쓴다 | 같은 `blocks.json`에 넣을지(P3-F 변수 만들기 전에) |

## 6. 판별력 — 일부러 고장 낸 변이 (시험 파일마다 3개, 코드는 되돌림)

스크립트 `build/scratch/p3a/mutate.py`(git 무시 폴더): 변이 하나를 코드에 넣고 → 그 시험 파일만 `tools/ci/run_tests.sh`로 돌리고 → 원본으로 되돌린다
(끝에 `git status --short core` 빈 것 확인).

| 변이 | 대상 | 고장 | 잡은 시험 · 실패 출력(GdUnit XML에서 옮김) |
|---|---|---|---|
| M-REG-1 | `block_registry.gd` can_place | 식 슬롯에서 CP-3을 CP-4보다 먼저 | REG-T11 — `test_block_registry.gd:217 value_number → if.condition`(type_mismatch 대신 wrong_context) |
| M-REG-2 | build_palette | 함수 부르기 항목 정렬(`nums.sort()`) 빼기 | REG-T12 — `:236 Expecting: 'f1' but was 'f12'`(GdUnit 차이 표기 — 실제 값 `f2`) |
| M-REG-3 | `_apply_counts` | 남은 개수 경계 `== 0` → `< 0` | REG-T13 — `:258 Expecting: 'false' but is 'true'`(jump가 켜진 채) |
| M-PM-1 | `_check_move` | DT-5(자기 안) 검사 빼기 | PM-T09 — `move_node should fail with into_itself` |
| M-PM-2 | `_exec_move` | 같은 목록 index 보정(−1) 빼기 | PM-T08 — `:196 Expecting: '[n2, n3, n1]' but was '[n2, n3]'` · PM-T17도 실패 |
| M-PM-3 | `_push_undo` | merge_key 합치기 끄기 | PM-T13 — `:259 Expecting: 1 but was 5`(undo 한 번에 처음 값이 아님) |
| M-PV-1 | `_check_recursion` | 회색 대신 검정 함수로 가는 호출을 보고 | PV-T28 — `recursive_call in []` · PV-T39도 실패 |
| M-PV-2 | `_check_limits` | too_deep 경계 `> 12` → `>= 12` | PV-T30 — `:358 Expecting: must be empty`(12겹이 too_deep) |
| M-PV-3 | `validate` | 단계 P3 ↔ P4 순서 바꾸기 | PV-T39 — `unknown_function out of order in ["unknown_block", "type_mismatch", "max_blocks_exceeded", "unknown_function", …]` |

## 7. 실제로 돌린 명령과 결과

격리 HOME = `build/scratch/p3a/home`(`BOKO_GODOT_HOME`). 숫자는 실제 출력에서 옮겼다.

| 명령 | 결과 |
|---|---|
| `python3 docs/_shared/review/r1/run_all.py`(시작, ff8976c) | 종료 0, `R1 ALL PASS`(192/192) |
| `python3 -I tools/ci/extract_planned_tests.py --out …` | `PLANNED_TESTS RESULT: PASS total=656 r4=pass` — 내 ID 78개(REG 13·PM 26·PV 39)의 `name` = 시험 함수 이름 |
| `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd`(구현 뒤) | `CHECK files=361 errors=0`(정적 타입 경고 = 오류 포함) |
| `tools/ci/run_tests.sh --add res://tests/unit/coding/test_block_registry.gd` | 13 test cases, 0 errors, 0 failures |
| 같은 명령 `test_program_model.gd`(첫 실행) | 26 중 **2 errors** — PM-T17·T20의 `EditOp.duplicate(...)`(CR-A1) → `duplicate_node`로 고친 뒤 26/26 |
| `--add res://tests/unit/coding`(세 파일) | `Overall Summary: 78 test cases | 0 errors | 0 failures` |
| 이웃 시험 `--add tests/unit/{localization,domain,application/ports,application/stage,application/coding}` | `160 test cases | 0 errors | 0 failures`(척추 시험·글꼴 범위·ko/en 키 집합·P1 왕복 계약 포함) |
| `git archive b9f5d16 docs …`로 뽑은 사본에서 R1 | 종료 0, `R1 ALL PASS`(192/192) — CE v0.4.2 편집이 R1을 깨지 않음 |
| `tools/ci/run_ci.sh --phase 3` — **기준** `ff8976c`(깨끗한 트리) | run `20261207T093805Z-ff8976c-wo9e` — `CI_VERDICT RESULT: FAIL failed_checks=2`: **R1** `required=428 missing=301` · **R3** `not_executed=5`(IT-LO-06·IT-LO-08·IT-SL-04·SCN-01·SCN-02 — 모두 `(windowed)`, `--windowed` 없이 돌면 늘 남는 P1·P2 창 모드 ID). 그 밖 V1~V11·PI·L1·T1·R2·R4·R5·G1 pass. **C6 = 409,263 ms**, GdUnit testcase 621 |
| `python3 build/scratch/p3a/mutate.py` | 변이 9개 모두 해당 시험 실패(§6), 끝에 `core dirty after: ''` |
| R1(문서) 메모 커밋 `27cc635` 뒤 | 종료 1 — **API-USE 1건**(이 메모가 정본에 없는 메서드를 `클래스.메서드(` 꼴로 적음) → `a2cd4f6`에서 풀어 써 종료 0, `R1 ALL PASS`(192/192) |
| **`tools/ci/run_ci.sh --phase 3` — P3-A `a2cd4f6`(깨끗한 트리)** | run **`20261207T094738Z-a2cd4f6-h5kp`** — `CI_VERDICT RESULT: FAIL failed_checks=2`: **R1** `required=428 missing=223`(= 301 − 78, 내 ID 0) · **R3** `not_executed=5 failed=0`(기준과 같은 창 모드 P1·P2 5개, 내 ID 0). 그 밖 V1~V11·PI·L1(`violations=0 files=387`)·T1(BRAND·I18N·SCENE_PERF·ASSET PASS)·R2(`dup=0 orphan=0 placement=0`)·R4·R5·G1(`commit=a2cd4f63f2da dirty=False`) pass. V3 `CHECK files=364 errors=0`, GdUnit testcase **700**(V6 xml=700 static=700 — 621 + 79). `required_tests.json`: `missing_in_source`·`not_executed`·`failed`에 REG·PM·PV 0개, `failed = []` |

**C6 소요 시간(전 → 후)**: **409,263 ms(`ff8976c`) → 560,542 ms(`a2cd4f6`)**. 늘어난 151 s 중 내 세 스위트는 **1,272 ms**(REG 224 · PM 398 · PV 650 — C6 로그의 스위트별 Statistics). 나머지는 서브프로세스를 띄우는 도구 시험에서 났다(`test_layer_rules` 18.0 s → 93.0 s, `test_bench_launcher` 11.9 → 19.6 s, `test_ci_selftest`·`test_scene_perf_check`·`test_asset_check` 각 +5~7 s) — 같은 기계에서 다른 작업자 worktree가 동시에 돌던 때라 부하 흔들림으로 본다(같은 스위트 두 번 측정이 아니라 판정은 하지 않음). TEST_PLAN "실측 × 5"(단계 6 H 실측)에는 내 몫 ≈ 1.3 s만 더하면 된다.

## 8. 다음 작업자에게

- **P3-E(엔진)**: `prepare()`는 `ProgramValidator` 인스턴스(`_init(registry)`)의 `validate(program, ValidationContext.for_stage(stage, limits))` + `has_errors`. 편집 잠금은 `program.set_read_only(is_editing_locked())`. `core.validate.*`(34)·`core.editor.drop.*`(CR-A4)·`core.editor.palette.*` 문장은 `coding.json`.
- **P3-F(편집기)**: `bind`에서 `program.set_edit_context(registry, palette, limits)`. 끌기 = `drop_targets(DragSource…)`의 `ok`만 빛내고 놓으면 `insert_node`/`move_node`, 거절 이유 = `reason_code`. 탭 = `tap_target(block_id, selected)` → `insert_node(template, 그 자리)`(null = 거절 말풍선). 템플릿 = `{"block_id", "params": PaletteItem.preset_params}` — 자동 채움은 모델이 한다. 복사 버튼은 **`EditOp.duplicate_node`**(CR-A1). 함수 만들기 버튼 상태 = 팔레트의 `function_define` 항목(N-A-02).
- **P3-G**: REG-T10은 `tests/fixtures/blocks/blocks_plus_turn_around.json` + `PaletteFlags.debug_build = true` + `ValidationContext.allow_experimental = true`(REG-T14가 같은 픽스처로 릴리스 쪽을 확인). PV-T40은 실제 검증기로 돈다.
