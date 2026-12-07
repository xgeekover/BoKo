# Phase 3 메모 — P3-S 단계 0 (계약 목록: 정본 정정 + 시그니처 스텁) (작업자 메모, 정본 아님)

> 지시: Queen → P3-S(2026-12-07). 읽은 것: `PHASE3_PLAN.md` 전부(특히 "단계 0 — 계약 목록" 1~4·부록 C C-1~C-16),
> `PHASE1_WAVE1_BRIEF.md` §2~§5, `docs/_shared/BRIEF.md` D-054~D-056, 그리고 고친 정본 6개의 해당 절.
> 기준 커밋 `6daa835`(main). 단계 0만 하고 멈춘다 — 단계 1(척추)은 Queen이 diff를 본 뒤.

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `6daa835`(main 끝), 작업 트리 깨끗 |
| A. 정본 정정 | 완료 | 6개 문서, 문서마다 판 올림 + 변경 이력 줄("Queen D-056") — 아래 §2 |
| B. 시그니처 스텁 | 완료 | 새 `.gd` 39개(+ `.gd.uid` 39개)·`.tscn` 2개, 기존 `.gd` 10개 고침(시험 1개 포함) — 아래 §3 |
| C. 검증 | 완료 | 아래 §6(실제로 돌린 명령과 출력만) |

## 2. 정본 정정 (부록 C 반영표)

| # | 문서 · 절 | 바꾼 것 |
|---|---|---|
| C-1 | TEST_PLAN v0.7.7 §3.14 | SCN-03 이름 칸 `` `test_block_editor_drag_and_tap` (P3) (창 모드) `` — 추출 모드 headless → **windowed** |
| C-2 | UI_UX_SPEC v0.4.3 §11.2 · TEST_PLAN §2.2 X10 | §11.2 표에 "이름" 열(둘째 열) — 부록 C의 11개 이름 그대로. 절 머리·"위치" 줄: headless `tests/integration/ui/`(C6), 창 UX-A03·A09만 `tests/ui/`(W1), 화면은 UIManager 화면 표에서 열거. X10 행 위치 같게 |
| C-3 | ARCHITECTURE v0.9.5 §5.11 | `State.EXPLORED`(enum **맨 뒤** — 기존 순번 0~9 불변)·`signal exploration_goals_reached(generation: int)`·`func instant_run(program: ProgramModel) -> Array[ValidationIssue]` + 요약 줄 |
| C-3 | CODING_ENGINE v0.4 §6.1·§6.2·§6.10·§6.11·§11·§12.3·§14 | §6.1 상태 표 EXPLORED 행·상태도 4줄 · §6.2 전이 표 **`instant_run(p)` 열 + EXPLORED 행**(IX-R1·IX-R4) + 내부 사건 "즉시 실행의 끝" 행 · §6.10 API(AR과 같음 — R1 API-SIG) · §6.11 `started_by = instant`·`exploration` · §11 머리·IX-3("AR에는 아직 없음" 삭제)·§11.4 "채택" · U-CE-02·DMP-8·BP-CE-3 해소 |
| C-3 | DATA_MODEL v0.7.4 §10.8·§15 | RunReport `started_by` Enum에 `instant`, 필드 `exploration: bool` · U-DM-20 해소(D-055) — 메모리 객체라 `schema_version` 불변 |
| C-4 | ARCHITECTURE §5.14.2 T7 | 출발에 시험 씬(Flow = MAIN_MENU + 마지막 전환 TEST_SCENE, `debug·test·dev_scene` 프로필만 — T13과 같은 규칙) · P4 전 허브·월드맵 목적지 = T18(ES-T03·ES-T10 그 행 변형, 원형 P4) · 허브 경로를 당기지 않음 |
| C-5 | ARCHITECTURE §3.2·§5.14.5 · TEST_PLAN §3.1 · DATA_MODEL §14 | `StageEvaluator.evaluate(stage, report, attempt: AttemptFacts) -> StageResult`(+ CE EC-G2의 `goals_not_met_failure` 선언) · 새 domain 값 객체 `AttemptFacts`(5필드) · `AttemptInfo.to_facts() -> AttemptFacts` · stopped → `null` · SC 입력에 AttemptFacts, SC-T11 기대 = `null`(NO_RESULT 없앰) |
| C-6 | ARCHITECTURE §13 P3 행 · §3.2 · §5.14.5 P 행 | P3 = StageEvaluator·AttemptFacts·실제 StageResult, **StarRater 시그니처만**(별 계산·ST-T = P4, 요구 축소 아님). `stage_result.gd` 주석 "실제 구현 P3" |
| C-7 | ARCHITECTURE §3.2·§5.11 · CODING_ENGINE §6.12 | HeadlessRunner `_init(blocks: BlockRegistry, mechanics: MechanicRegistry)`, 상속 가능(MT-119), `run()` 그대로 — AR §5.11에 코드 블록 |
| C-8 | ARCHITECTURE §7.2·§10.1 · UI_UX_SPEC §4 머리·§4.6·UX-A10 · TEST_PLAN PB-T10 | 3D 노드 = `presentation/puzzle/board_view.gd` BoardView, 화면 사각형 = `presentation/editor/board_frame.gd` BoardFrame. UI_UX_SPEC은 **이름 주석 + 트리·코드 블록·UX-A10만** 고쳤다(배치 표의 "BoardView" 열 이름 27곳·와이어프레임은 그대로 — 주석이 "= BoardFrame"이라고 밝힘, 아래 Q-4) |
| C-9 | UI_UX_SPEC §4.6 · TEST_PLAN PB-T10 · PERFORMANCE_PLAN v0.5.1 SV-2 | "ALWAYS" 고정 줄 → SV-2(실행 중 ALWAYS · 편집 중 low·medium 30 Hz / high 매 프레임 · 모달·일시정지 DISABLED). PB-T10 기대에 `high` 열. SV-2 ②에 `high` 예외(§6 표와 일치) |
| C-10 | ARCHITECTURE §7.2 | BoardView 상수 `CELL_SIZE = 1.0`·`HEIGHT_STEP = 0.5` + 한 줄(높이 h 칸 위 y = h × HEIGHT_STEP — IT-CE-05가 가리키는 규약) |
| C-11 | UI_UX_SPEC UX-A03 · TEST_PLAN X10 | P3·P4 = P4 부분집합(종횡비마다 2 + 1280×720) × 배율 3 × 언어 3 × 글자 크기 2, 전체 P7, 기준 그림은 그때 있는 화면만 |
| C-12 | CODING_ENGINE §13.0 | ScriptedWorld `evaluate_goals()` 기본 `[]`(목표 없음 → 끝 = 성공) + 선택적 목표 대본 |
| C-13 | TEST_PLAN §3.10 PS-T08 | `addons/**`+`assets/**` 전체(`.import`·`.uid`·`.gitkeep` 제외) = THIRD_PARTY 표 행 **또는** "자체 제작" 목록(경로 접두어). 기존 오디오 대장 시험 그대로 |
| C-14 | TEST_PLAN PB-T07 · PERFORMANCE_PLAN BENCH-07 | C6 100회(기록 전용), 측정 실행 1,000회, 직전 값 `build/perf/` 50 % 비교 |
| C-15 | TEST_PLAN §4.1 | P3 C6·W1 타임아웃 = 단계 6 실측 × 5(문서·`ci_pipeline.py`·`run_tests.sh` 같은 커밋) 한 줄 |
| C-16 | — | 코드 주석(`quality_presets.gd`) — P3-C 몫, 단계 0에서 손대지 않음 |
| D-047 | TEST_PLAN §4.1 C4 · §4.2 T1 | gdlint·gdformat 켜지 않음 유지, P7 경고 전용 재검토 |
| Q-M1 | PERFORMANCE_PLAN §3.1 MC-2 · §2 절차 1) | macOS도 측정 전 10 s 평균 시스템 CPU 사용률 ≤ 15 %(Linux는 1분 load 그대로). 런처 구현 = P3-D |
| Q-AUTO-2 | — | 정본 변경 없음(도구 쪽 이름 목록 + 존재 시험 = P3-D 구현. AR §7.2 마커 규약은 이미 있음) |

- 판 올림: ARCHITECTURE 0.9.4 → **0.9.5**, CODING_ENGINE 0.3 → **0.4**, DATA_MODEL 0.7.3 → **0.7.4**, UI_UX_SPEC 0.4.2 → **0.4.3**, TEST_PLAN 0.7.6 → **0.7.7**, PERFORMANCE_PLAN 0.5 → **0.5.1**. 각 문서 머리 제목·"작성" 칸·변경 이력 줄.
- 계획 ID: 추출 전후 비교 — 바뀐 것은 SCN-03 모드(headless → windowed)와 UX-A01~A11 이름뿐, 합계 656·R4 pass(§6). P3 창 모드 = ES-T05·SCN-03·UX-A03·UX-A09.
- R1 첫 실행에서 API-LAYER-USE 1건 — AR §3.2 표 문장에서 클래스 이름 바로 뒤 괄호가 계층 이름으로 시작해 검사기가 "AttemptFacts의 계층 = application"으로 읽었다 → 괄호 안을 "만드는 곳 = application의 …"으로 바꿔 해소(이 메모도 같은 꼴을 피해 적는다).

### C-3 세부 — 내가 IX 규칙에서 옮긴 칸 (Queen 확인 요청 Q-1)

부록 C는 "EXPLORED 행·열(IX-R1·IX-R4)"까지만 정했다. 표를 채우면서 정본 §11 규칙에서 옮긴 것:
- `instant_run` 열: IDLE·STOPPED·EXPLORED = 검증(IX-2) → 오류면 목록 반환·그대로 / 없으면 g++·**보드·틱 되돌리지 않고** VM start → RUNNING(`started_by = instant`). SUCCEEDED·FAILED = 자동 reset 뒤 같음(IX-R1). 실행 중·일시정지·ENDING = 무시(`run_in_progress`). CLOSED = 무시.
- EXPLORED 행: prepare → IDLE(보드·틱 처음으로 — IX-R4) · run/step 무시(`run_without_prepare`, 끝 상태 행과 같음) · reset → IDLE · restart = reset → run · close → CLOSED · stop·pause·resume 무시.
- 내부 사건 "즉시 실행의 끝": VM finished 또는 EC-G1 충족 → 보고서(`exploration = true`, `failure = null`) → EXPLORED → (모든 목표 충족이면) `exploration_goals_reached(g)` → `run_finished`. **`run_concluded`·`present_outcome` 없음**(IX-4). 목표 미달도 실패 아님. 종료 실패·한도 = 보통 실패 길(ENDING → FAILED — IX-R3)이고 그때 EC-END1대로 `run_concluded`가 나가지만 `exploration = true`라 ST-2로 평가 안 함. stop = 보통과 같음.
- 이 중 "실패 길에서 `run_concluded`를 낸다"는 내 해석이다(EC-END1이 ENDING 진입마다 내므로). 반대로 "즉시 실행은 어떤 경우에도 `run_concluded`를 내지 않는다"로 할 수도 있다 — 그러면 EC-END1에 예외 한 줄이 필요하다.

## 3. 새 계약 파일 (공개 시그니처)

본문은 빈 값·`null`·`Result.failure_code(&"not_implemented", …)`(ARCHITECTURE §13.0 방식). 머리 주석에 "구현 = 누구(단계)"를 적었다.

**domain/coding** (`core/domain/coding/`)
- `BlockRegistry`(고침): `CATEGORY_ORDER` · `register(def: BlockDefinition) -> Result` · `get_block(id) -> BlockDefinition` · `get_all()/get_by_category(c)/get_up_to_level(l) -> Array[BlockDefinition]` · `counts_as_block(id) -> bool` · `handler_of(id) -> StringName` · `can_place(block_id, parent_block_id, slot) -> PlacementCheck` · `can_place_in_input(block_id, parent_block_id, input_name) -> PlacementCheck` · `build_palette(palette: PaletteSpec, program: ProgramModel, flags: PaletteFlags) -> Array[PaletteItem]`(기존 `register_catalog`은 P1 시험이 기대하는 `not_implemented` 그대로)
- `BlockDefinition`: DATA_MODEL §4.3 필드(점 이름은 `_`로 — `placement_contexts`·`availability_enabled`·`availability_since_core`·`availability_experimental`·`ui_shape`) · 안쪽 클래스 `BlockInputParam`(`min`·`max`·`default` → `min_value`·`max_value`·`default_value` — 전역 함수 가림 경고 = 오류)·`BlockSlotDef` · `static from_dict(d) -> Result` · `to_dict()`
- `PlacementCheck`(`ok`·`code`·`message_key`) · `PaletteItem`(7필드) · `PaletteFlags`(`debug_build`) · `BlockHandlers.KNOWN`(kind → 허용 값 — CE §2.4·DM §4.4)
- `ProgramModel`(고침 — P1 `from_dict`/`to_dict` 그대로): `signal changed(change: ProgramChange)` · `static empty(preset_variables: Array[VariableDecl] = []) -> ProgramModel` · `duplicate_deep()` · `apply(op: EditOp)/can_apply(op) -> Result` · `drop_targets(source: DragSource, registry, palette, limits) -> Array[DropTarget]` · `undo/redo/can_undo/can_redo() -> bool` · `set_read_only(locked)` · `find_node(id) -> ProgramNode` · `address_of(id) -> SlotAddress` · `count_blocks(registry)/count_block(block_id)/max_depth()/node_count() -> int` · `get_cursor() -> SlotAddress` · `set_cursor(at)`
- `ProgramNode`(DM §5.3 필드 — `else` → `else_branch`, 예약어) · `VariableDecl`(4필드) · `SlotAddress`(`parent_id`·`slot`·`index`) · `ProgramChange`(필드 없음 — CR-2)
- `edit/EditOp`(필드 없음 — CR-1) · `edit/DragSource`(필드 없음 — CR-3) · `edit/DropTarget`(`address`·`mode`·`ok`·`reason_code`)
- `ProgramValidator`: `_init(registry)` · `validate(program, context: ValidationContext) -> Array[ValidationIssue]` · `static has_errors(issues) -> bool` / `ValidationContext`: `palette`·`limits`·`allow_experimental` · `static for_stage(stage, limits) -> ValidationContext`
- `ProgramInterpreter`: `enum State` · `_init(registry)` · `start(program, world, limits) -> Result` · `step() -> StepResult` · `resume(outcome)` · 조회 8개(AR §5.11 그대로) / `StepResult`(AR §5.11 필드 13개) / `TraceEntry`(DM §10.8 — 필수 4 + 선택 11, `from_dict`/`to_dict`)
- `RunReport`(고침): `trace: Array[TraceEntry]` · `exploration: bool` · `started_by`에 `instant`

**domain/board · stage**
- `BoardSimulation`(고침): `static from_stage(stage: StageDefinition, mechanics: MechanicRegistry) -> Result`
- `MechanicDefinition`(DM §6.2 필드, 안쪽 클래스 `CycleSpec`) · `rules/TimedPlatformRule`: `static is_solid(params: Dictionary, tick: int) -> bool` · `static state_at(params, tick) -> StringName` · `static cycle_lcm(stage) -> int`
- `MechanicRegistry`: 그대로(`freeze`·`is_frozen`) — 공개 API가 정본에 없다(CR-17)
- `AttemptFacts`(5필드) · `StageEvaluator`: `KNOWN_GOAL_TYPES`(DM §7.5 7종) · `static evaluate(stage, report, attempt: AttemptFacts) -> StageResult` · `static goals_not_met_failure(goal_status: Array[GoalStatus], snapshot: BoardSnapshot) -> FailureInfo`

**application** (`core/application/coding/`·`stage/`)
- `ExecutionController`(고침): `State.EXPLORED`(맨 뒤) · `signal exploration_goals_reached(generation: int)` · `instant_run(program: ProgramModel) -> Array[ValidationIssue]`
- `ExecutionDebugger`(고침 — CE §9.6 전부): `signal trace_appended(entry: TraceEntry)` · `signal step_info_changed(info: StepInfo)` · `begin_run(generation, program, registry)` · `on_step(result: StepResult, vm: ProgramInterpreter)` · `on_outcome(command, outcome, world)` · `get_trace() -> Array[TraceEntry]` · `is_trace_truncated()` · `get_step_info() -> StepInfo` · `get_condition_explanation(statement_id) -> ConditionExplanation` · `get_block_run_counts() -> Dictionary` · `get_path_cells() -> Array[Vector2i]` · `explain(failure) -> FailureExplanation` · `explain_validation(issue) -> FailureExplanation` · `clear()`
- `FailureExplanation`(CE §10.2 필드 11개, `mark_cells: Array[Vector2i]`, `suggest: Dictionary{try_step, hint_level}`) · `ConditionExplanation`(필드 없음 — CR-4) · `StepInfo`(필드 없음 — CR-5)
- `HeadlessRunner`: `_init(blocks: BlockRegistry, mechanics: MechanicRegistry)` · `run(stage, program, limits) -> RunReport`
- `InstantPresenter extends CommandPresenterPort`(포트 6메서드 — 생성자 CR-6) · `VirtualClock extends ClockPort`: `now_msec()`·`unix_now()`·`advance(ms: int)`
- `AttemptInfo`(고침): `to_facts() -> AttemptFacts`

**presentation**
- `presentation/puzzle/puzzle_stage.{gd,tscn}` `PuzzleStage extends Node3D`(씬 `process_mode = PAUSABLE` — AR §7.1): `setup(services: AppServices, args: Dictionary)`(**정본** — CR-7) · `get_adapter() -> BoardPresenterAdapter` · `get_camera_rig() -> CameraController`
- `BoardPresenterAdapter extends CommandPresenterPort`(포트 6메서드 — 생성자 CR-8) · `BoardView extends Node3D`: `const CELL_SIZE = 1.0` · `const HEIGHT_STEP = 0.5`
- `presentation/editor/coding_editor_screen.{gd,tscn}` `CodingEditorScreen extends Control`: `setup(services, args)` · `get_3d_host() -> SubViewport`
- `BoardFrame extends Panel`(API 없음 — CR-9)
- `BlockEditor extends Control`: 신호 `program_changed()`·`run_requested()`·`step_requested()`·`stop_requested()`·`reset_requested()`·`restart_requested()`(UI_UX_SPEC §5.13) · `instant_requested(program: ProgramModel)`·`record_toggled(enabled: bool)` · `bind(program, registry, palette, limits)` · `set_locked(locked: bool)` · `highlight(node_id: String)` · `show_run_counts(counts: Dictionary)`(괄호 안 타입 일부 추론 — CR-10)
- `presentation/hud/board_overlay.gd` `BoardOverlay extends Control`: `show_failure(e: FailureExplanation)` · `show_warning(e: FailureExplanation)` · `show_step_info(info: StepInfo)` · `show_banner(message_key: String)` · `clear()`(CR-11)
- `UIManager.SCREENS`에 `&"coding_editor"` → `res://presentation/editor/coding_editor_screen.tscn`

**tests/support (대역 — API만, 구현 단계 1)**
- `ProgramBuilder`: `static main(statements: Array) -> Dictionary` · `static move(steps: int) -> Dictionary` · `static repeat(count: int, body: Array) -> Dictionary`(정본 예시 셋만 — CR-12)
- `BoardFixtures`: 표기만 주석(함수 없음 — CR-13)
- `RecordingPresenter extends CommandPresenterPort`: `calls`·`alive` + 포트 6메서드(수동 완료 보조 — CR-14)
- `ScriptedWorld extends ProgramWorldPort`: `calls` + 포트 6메서드, `evaluate_goals()` 기본 `[]`(대본 필드 — CR-15)
- `RecordingRig extends CharacterRig`: `calls` + 리그 6메서드(CR-16)

**함께 고친 남의 파일 1개**: `tests/integration/scene/test_scene_transition_leaks.gd`(LK-T05) — `UIManager.SCREENS`를 모두 push하는 시험이라 화면 인수 표에 `&"coding_editor": {}`를 더했다(안 더하면 없는 키 → 시험 실패). 단계 0의 UIManager 화면 ID 추가에 딸린 최소 변경.

## 4. 계약 변경 요청 (정본이 비었거나 계획과 어긋난 곳 — 코드에는 넣지 않았다)

제안은 Queen이 승인하면 단계 1(또는 그 파일 소유 작업자)이 그대로 넣는다. 승인 전 스텁은 "필드 없음"·정본 시그니처다.

| # | 대상 | 무엇이 비었나 | 제안 |
|---|---|---|---|
| CR-1 | `EditOp` | CE §3.2는 연산 이름(InsertNode·MoveNode…)과 인수만 정하고 GDScript 모양·종류 값이 없다. "함수 삭제"는 이름도 없다. PHASE3_PLAN P3-A의 "EditOp 8종"과 CE의 ID 10개(ED-INS~ED-BATCH, ED-FN·ED-VAR 안 하위 연산까지 14가지)가 수가 다르다 | 한 클래스 + 종류 값 + 정적 생성자: `kind: StringName` ∈ {insert_node, move_node, remove_node, set_param, wrap, unwrap, duplicate, define_function, remove_function, declare_variable, remove_variable, set_variable_label, set_variable_initial, composite}, 필드 = 표 인수(`template: Dictionary`·`at: SlotAddress`·`node_id`·`to: SlotAddress`·`name: StringName`·`value: Variant`·`merge_key: String`·`node_ids: PackedStringArray`·`wrapper_block_id`·`label_key`·`variable_id`·`initial: int`·`ops: Array[EditOp]`), `static insert_node(template, at) -> EditOp` … 종류마다 하나. "8종"이 무엇을 셌는지 확인 요청 |
| CR-2 | `ProgramChange` | "op 종류, 영향받은 node_id들"(§3.9)만 있고 필드 이름 없음 | `op: StringName`(= EditOp.kind, 되돌리기·다시하기면 &"undo"/&"redo") · `node_ids: PackedStringArray` |
| CR-3 | `DragSource` | 필드 없음(§3.3·§3.4) | `block_id: StringName` + `preset_params: Dictionary`(팔레트에서) / `node_id: String`(프로그램 안 — 비면 팔레트) · `static from_palette(item: PaletteItem)` · `static from_node(node_id: String)` |
| CR-4 | `ConditionExplanation` | 트리 노드 모양 `{node_id, block_id, value, reason_key, args}`(§9.3)만 있고 담는 필드 없음 | `statement_id: String` · `value: bool` · `branch: StringName` · `nodes: Array[Dictionary]`(위 5키, 화면에 보일 순서 — 위에서 아래) |
| CR-5 | `StepInfo` | §9.4는 항목·원천만 | `statement_id`·`block_id`·`visible_index: int`·`tick: int`·`next_tick_cloud: Dictionary`(구름 있는 스테이지만 — entity_id → 다음 틱 solid)·`unit_index`·`unit_count`·`iteration`·`iteration_total`·`branch`·`condition: ConditionExplanation`·`call_stack: PackedStringArray`·`variables: Dictionary`·`actor: Dictionary`(스냅숏 actor)·`last_events: Array[SimulationEvent]`·`last_warning: FailureInfo` |
| CR-6 | `InstantPresenter` 생성자 · `PRESENT_NOMINAL_MS` | §6.12는 "present()마다 VirtualClock을 명목 시간만큼 advance"라 시계가 필요한데 생성자가 없다. LIM-T6 "Core 상수"의 위치도 없다 | `_init(clock: VirtualClock = null)`(null = 시계 앞당김 없음 — 단위 시험) · `static func present_nominal_ms(events: Array[SimulationEvent]) -> int`를 InstantPresenter에(BoardPresenterAdapter·IT-CE-14가 같은 표를 읽는다) |
| CR-7 | `PuzzleStage.setup` | **계획과 정본이 다르다**: PHASE3_PLAN 목록 2 = `setup(stage, snapshot, rig, args)`, ARCHITECTURE §5.14.3 PUZZLE 행·§6.2·§7.4 S5 = 씬 루트 `setup(services, {session})`. GDScript는 겹쳐 정의(overload)가 없다 | **정본 유지 권장**: `setup(services: AppServices, args: Dictionary)`, args = `{session}` + 선택 `rig`(허브 WorldHubController의 `player_rig`·`rig_factory`와 같은 방식 — 시험은 RecordingRig를 args로). 4인수 꼴을 원하면 다른 이름(예: `setup_board(stage, snapshot, rig, args)`)으로 더하고 AR에 한 줄. 지금 스텁 = 정본 |
| CR-8 | `BoardPresenterAdapter` 생성자 · `BoardPresenter` | AR §5.3 "BoardPresenter(Node3D)를 감쌈"인데 생성자·BoardPresenter 시그니처 없음(BoardPresenter는 단계 0 목록에도 없다) | `_init(presenter: BoardPresenter)` + `presentation/puzzle/board_presenter.gd` `BoardPresenter extends Node3D` 스텁(P3-C 소유)을 단계 1에서 함께 |
| CR-9 | `BoardFrame` API | 이름(C-8)만 | `get_board_viewport() -> SubViewport`(CodingEditorScreen.get_3d_host가 넘김) · `get_overlay() -> BoardOverlay` · `set_render_state(state: StringName)`(&"running" \| &"editing" \| &"suspended" — SV-2 세 경우) · `get_render_size() -> Vector2i`(PB-T10) |
| CR-10 | `BlockEditor` 인수 | 신호·메서드 이름은 계획에 있고 인수 타입은 없음 | 지금 스텁 그대로 승인 요청: `instant_requested(program: ProgramModel)`(편집기가 IX-1 프로그램을 만들어 넘김 → 화면이 `instant_run(program)`) · `record_toggled(enabled: bool)` · `highlight(node_id: String)`(세대 대조는 화면 루트가 — CE §9.1) · `show_run_counts(counts: Dictionary)`(= `get_block_run_counts()`). §5.13 표의 `program_changed`도 신호로 넣었다 |
| CR-11 | `BoardOverlay` 인수 | 메서드 이름만 계획에 | 지금 스텁 그대로 승인 요청: `show_failure`·`show_warning`(둘 다 FailureExplanation — 경고도 `explain()` 결과) · `show_step_info(StepInfo)` · `show_banner(message_key: String)` · `clear()` |
| CR-12 | `ProgramBuilder` | 정본 예시 `P.main([P.move(2), P.repeat(3, [P.move(1)])])`뿐 | 반환 = Dictionary(노드·`boko.program`), `main(statements, functions = [], variables = [])`가 앞순서로 `n1…`·`next_node_seq`를 준다. 블록마다 하나: `move(n)`·`back(n)`·`left()`·`right()`·`jump()`·`wait()`·`interact()`·`repeat(n, body)`·`until(cond, body)`·`forever(body)`·`if_(cond, then)`·`if_else(cond, then, else_)`·`blocked()`·`item()`·`goal()`·`define(fid, body)`·`call(fid)`·`set_var(vid, v)`·`change_var(vid, v)`·`num(n)`·`var_(vid)`·`add/sub/mul(l, r)`·`less/equal/greater(l, r)`·`and_/or_(l, r)`·`not_(x)` + `program(d) -> ProgramModel`(from_dict 감싸개). 예약어는 `_` 붙임 |
| CR-13 | `BoardFixtures` | 표기만, 함수 없음 | `static stage(rows: PackedStringArray, goals: Array = [], extra: Dictionary = {}) -> StageDefinition`(행 = 텍스트 보드, `c(p,s,ph)` 토큰, 높이 행은 `extra.heights`) · `static simulation(rows, goals = [], extra = {}) -> BoardSimulation`(from_stage 감싸개 — 단계 2의 B 이후 실제) |
| CR-14 | `RecordingPresenter` 수동 완료 | "수동 완료"의 API 없음 | `pending: Array[Dictionary]`({generation, command_seq}) · `complete_next() -> bool` · `complete_all()` · `auto_complete: bool = false` · `alive`(있음) |
| CR-15 | `ScriptedWorld` 대본 | "감지 값 순서·명령 결과" 대본 필드 없음 | `sense_script: Array[bool]`(순서대로, 비면 false) · `outcome_script: Array[CommandOutcome]`(비면 ok) · `goal_script: Array`(호출마다 Array[GoalStatus], 기본 없음 → `[]` — C-12) · `calls` |
| CR-16 | `RecordingRig` | FakeRig(P2, `play_state`까지 기록)와 하는 일이 겹친다 | `RecordingRig extends FakeRig`(기록·state_history·auto_finish 재사용, 이름만 TEST_PLAN대로) — 승인하면 바탕 클래스를 바꾼다. 지금 = `extends CharacterRig` |
| CR-17 | `MechanicRegistry` API | AR §13.0 "공개 API는 P3(CE §8)에서" — CE §8에도 없다 | BlockRegistry와 같은 꼴: `register_catalog(catalog: Dictionary) -> Result` · `register(def: MechanicDefinition) -> Result` · `has_mechanic(id) -> bool` · `get_mechanic(id) -> MechanicDefinition` · `get_tiles()/get_entities() -> Array[MechanicDefinition]` · `get_default_legend() -> Dictionary` · `freeze`·`is_frozen`(있음). 소유 P3-B |
| CR-18 | `StarRater` | C-6 "시그니처만"인데 정본에 시그니처가 없고 단계 0 목록 1에도 없다 → 스텁을 만들지 않았다 | `static rate(stage: StageDefinition, result: StageResult) -> int`(입력 = CE §12.1: success·blocks_used·commands_executed·par·star_rules — StageDefinition에서 par·stars를 읽음). P4 착수 때 정해도 된다 |

## 5. 정본과 다르게 한 곳 · 내가 정한 것 (N-S 형식)

- **N-S01** 안쪽 클래스: DATA_MODEL §14가 `BlockDefinition (+ BlockInputParam, BlockSlotDef)`를 한 파일, `CycleSpec`을 메커닉 파일에 두므로 GDScript 안쪽 클래스로 만들었다(밖에서 `BlockDefinition.BlockInputParam`·`MechanicDefinition.CycleSpec`). 따로 `class_name` 파일을 원하면 알려 달라(Q-3).
- **N-S02** 필드 이름 기계 규칙: 점 이름 → `_`(DM `placement.contexts` → `placement_contexts` 등), 전역 함수·예약어와 겹치는 `min`·`max`·`default`·`else` → `min_value`·`max_value`·`default_value`·`else_branch`(경고 = 오류 `shadowed_global_identifier`, 예약어). MechanicDefinition의 하위 구조(MechanicProps·Interaction·OnEnter·Collect·Link)는 클래스 이름이 정본에 없어 원본 Dictionary.
- **N-S03** 위치: `EditOp`·`DragSource`·`DropTarget` = `core/domain/coding/edit/`(P3-A `edit/**`), `ProgramChange`·`SlotAddress` = `core/domain/coding/`(P3-A 목록), `StepInfo`·`ConditionExplanation`·`FailureExplanation` = `core/application/coding/`(디버거의 화면용 모델 — P3-E `application/coding/**`). 정본은 셋의 파일 위치를 적지 않았다(Q-3).
- **N-S04** `BlockHandlers.KNOWN` 값 = DM §4.4 ExecutionSpec Enum(CE §2.4 표와 같음) — kind → 값 목록 Dictionary. 처리기 키(`control.if`처럼 둘이 하나로 모이는 것)는 handler_of 구현이 §2.4 표대로.
- **N-S05** `StageEvaluator.KNOWN_GOAL_TYPES` = DM §7.5 목표 7종(SC-T17이 이름으로 가리킴).
- **N-S06** `cycle_lcm` 스텁 반환 = 1(정본 "없으면 1"), InstantPresenter의 `is_alive()` = true(제품 대체 구현은 늘 살아 있음), BoardPresenterAdapter의 `is_alive()` 스텁 = false.
- **N-S07** AR T7 실패 코드 칸에 "시험 씬에서 그 밖 프로필 = `not_allowed`"를 T13과 같게 적었다(Q-2).

## 6. 실제로 돌린 명령과 결과

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `python3 -I tools/ci/extract_planned_tests.py --out build/scratch/p3s/planned_before.json`(고치기 전, `6daa835`) | `PLANNED_TESTS RESULT: PASS total=656 r4=pass` · SCN-03 `headless` · UX-A01~A11 이름 빈칸 |
| `python3 docs/_shared/review/r1/run_all.py > <log> 2>&1; echo $?`(고친 뒤 첫 실행) | 종료 1 — `API-LAYER-USE` 1건(§2 끝 줄) → 문장 고침 |
| 같은 명령(커밋 `7291565` 위, 마지막) | 종료 **0**, 마지막 줄 **`R1 ALL PASS`**(`checks=192 passed=192 findings=0 … known-excluded=1`) |
| `python3 -I tools/ci/extract_planned_tests.py --out build/scratch/p3s/planned_final.json`(`7291565`) | `R4 CE 241 · MS 163 · UX 11 · TP 241 · ALL declared=656 extracted=656 ok` · **`PLANNED_TESTS RESULT: PASS total=656 r4=pass`** · 전후 비교에서 바뀐 것 = SCN-03 `headless → windowed` 하나 + UX-A 이름 11개. P3 창 모드 = ES-T05·SCN-03·UX-A03·UX-A09 |
| `tools/ci/to 300 tools/ci/g --headless --path . --import` → `… --script res://tools/ci/check_scripts.gd`(격리 HOME, 스텁 직후) | `CHECK files=351 errors=0` |
| `tools/ci/run_ci.sh`(커밋 전, 작업 트리 dirty) | run `20261207T080409Z-6daa835-5b9r` — `CI_VERDICT RESULT: PASS failed_checks=0`, testcase 587, G1 warn(dirty — phase 0이라 경고만) |
| **`tools/ci/run_ci.sh`(커밋 `7291565`, 깨끗한 트리)** | run **`20261207T081143Z-7291565-ovpy`** — **`CI_VERDICT RESULT: PASS failed_checks=0`**, GdUnit4 testcase **587**(V6 xml=587 static=587), V3 `CHECK files=351 errors=0`, L1 `LAYER_CHECK RESULT: PASS violations=0 files=374`, G1 pass(`dirty=False`). C5 = not_applicable(모듈 CLI P4 — 전과 같음) |
| `python3 -I tools/ci/judge_ci.py --selftest` | `CI_SELFTEST RESULT: PASS cases=37 mismatches=0` |
| `git grep -nE "/Users/\|/Volumes/" HEAD` → 이 커밋이 바꾼 97개 파일로 거름 + `git diff 6daa835 HEAD`의 더한 줄 검사 | 바뀐 파일 안 일치 2줄은 둘 다 **원래 있던** 경로 모양 설명(ARCHITECTURE §5.10 개인정보 치환 규칙·TEST_PLAN LG-T01), 이 커밋이 **더한 줄의 일치 0** |

- 계획 ID 테스트는 쓰지 않았고 `@test-id` 태그도 달지 않았다(단계 2 작업자 몫). testcase 587은 기존 시험 수 그대로다(새 시험 0).
- 관찰(도구 — 고치지 않음): 추출기는 이름 칸의 첫 `` `test_…` `` 칸 전체를 이름으로 옮겨 SCN-01·SCN-03의 `name`에 `` ` (P3) (창 모드)`` 꼬리가 붙는다(R 게이트는 이름을 대조하지 않아 판정 영향 없음 — `tools/**`는 Queen 몫).

## 7. Queen 결정 요청 · 질문

- **Q-1** C-3 세부(§2 아래): 즉시 실행이 종료 실패로 끝날 때 EC-END1대로 `run_concluded(exploration = true)`를 내고 StageManager가 ST-2로 거르는 해석이 맞는가, 아니면 즉시 실행은 언제나 `run_concluded` 없음인가.
- **Q-2** C-4: T7 시험 씬 출발의 "그 밖 프로필 = `not_allowed`" 표기를 둘지.
- **Q-3** 안쪽 클래스(N-S01)·새 값 객체 위치(N-S03) 그대로 둘지.
- **Q-4** C-8 UI_UX_SPEC: 배치 표의 "BoardView" 열 이름 27곳·WF-06·WF-08을 BoardFrame으로 모두 바꿀지(지금은 §4 머리 이름 주석으로 "= BoardFrame"을 밝히고 트리·코드 블록·UX-A10만 고침 — 표 열 이름을 바꾸면 와이어프레임·ADR-0020과도 맞춰야 해 범위가 커진다).
- **Q-5** 계약 변경 요청 CR-1~CR-18 — 특히 CR-7(PuzzleStage.setup 계획 ↔ 정본)과 CR-1(EditOp 모양·"8종").

## 8. Queen 단계 0 검토 결정 반영 (Queen D-057 — 2026-12-07)

Queen이 단계 0 diff를 받아들이고 CR·질문에 답했다. 변경 이력 줄에는 "Queen D-057"로 적었다(BRIEF·PHASE3_PLAN은 Queen이 병합 뒤 main에서 고친다 — 이 브랜치에서 건드리지 않는다).

| 결정 | 반영한 곳 |
|---|---|
| CR-1 EditOp 모양 채택(종류 14, 함수 삭제 = `remove_function`, "8종"은 셈 오류 — CE §3.2 전부가 계약) | CE v0.4.1 §3.2 코드 블록 · `edit_op.gd` 필드 + 정적 생성자 14개(필드만 채움 — 적용은 P3-A) |
| CR-2·3 ProgramChange·DragSource | CE §3.9·§3.4 코드 블록 · 두 파일 필드(+ `from_palette`·`from_node`) |
| CR-4·5 ConditionExplanation·StepInfo | CE §9.3·§9.4 코드 블록 · 두 파일 필드 |
| CR-6 InstantPresenter 생성자·`present_nominal_ms` | AR v0.9.6 §5.11 코드 블록(VirtualClock `advance` 포함) · CE §6.12·LIM-T6 · 스텁 시그니처(구현은 단계 1) |
| CR-7 PuzzleStage 정본 `setup(services, args)`, args = `{session}` + 선택 `rig` | AR §5.14.3 PUZZLE 행 · §7.2 표현 경계 블록 · `puzzle_stage.gd` 주석 |
| CR-8 `BoardPresenterAdapter._init(presenter: BoardPresenter)` + BoardPresenter 스텁 | AR §5.3 주석·§7.2 · `board_presenter_adapter.gd` · 새 `presentation/puzzle/board_presenter.gd` |
| CR-9 BoardFrame API | AR §7.2 · `board_frame.gd` 4메서드 스텁 |
| CR-10·11 BlockEditor·BoardOverlay 스텁 시그니처 그대로 | AR §7.2 표현 경계 블록 · UI_UX_SPEC v0.4.4 §5.13 의도 표 |
| CR-12~15 대역 API | CE §13.0 "대역 API" 줄(구현은 단계 1 — `call`은 GDScript `Object.call`과 겹쳐 **`call_fn`**으로) |
| CR-16 `RecordingRig extends FakeRig` | TEST_PLAN v0.7.8 §1.4 · CE §13.0 · `recording_rig.gd` |
| CR-17 MechanicRegistry API | CE §8.2 코드 블록 · `mechanic_registry.gd` 스텁(구현 P3-B) |
| CR-18 StarRater `static rate(stage, result) -> int` | AR §5.14.5 · 새 `core/domain/stage/star_rater.gd`(머리 "구현 P4(ST-T)") |
| Q-1 즉시 실행 실패 = 보통 실패 길, `run_concluded(exploration = true)`, ST-2로 거름, EC-END1 예외 없음 | CE §11.3 **IX-R6** · §6.2 내부 사건 행 표기 |
| Q-2 T7 `not_allowed` 유지 | AR 변경 이력에 확정 기록 |
| Q-3 위치 그대로 | — |
| Q-4 화면 사각형 뜻의 "BoardView" → BoardFrame | UI_UX_SPEC 22곳(§3.2 1 · §4 14 · §6 7) + WF-06 1 + WF-08 7 = **30곳**. 그대로 둔 것: §4 머리 이름 주석의 3D 노드 뜻 1, 이력 기록(§12.3 BP-UX-4 1 · 변경 이력 2). §4.6 트리 "표의 BoardFrame 칸"·UX-A10 "BoardFrame 사각형 안"으로 정리 |

- 판 올림: ARCHITECTURE 0.9.6 · CODING_ENGINE 0.4.1 · UI_UX_SPEC 0.4.4 · TEST_PLAN 0.7.8(DATA_MODEL·PERFORMANCE_PLAN은 이번 결정에 해당 없음). WF-06·WF-08 변경 이력 줄.
- **R1 REF-D 주의**: R1의 REF-D("D-0xx ⊆ BRIEF")는 BRIEF 표에 없는 D 번호를 모든 문서에서 찾는다. 지시대로 BRIEF를 건드리지 않았으므로 이 브랜치에서는 "D-057" 인용이 BRIEF에 D-057 행이 생길 때까지 REF-D 발견으로 잡힌다 — §6.2에 실행 결과와, BRIEF에 D-057 행만 더한 사본에서 R1이 통과하는지 확인한 결과를 적는다.

## 9. 단계 1 — 척추 (PHASE3_PLAN 단계 1 행)

### 9.1 실제 / 아직 스텁

| 대상 | 실제(척추) | 아직 스텁(소유) |
|---|---|---|
| `core/data/blocks/blocks.json` | blocks.catalog.json 30종 그대로(`x_source` 설명만) | — |
| 블록 아이콘 `assets/ui/icons/blocks/*.svg` | 30개 자체 제작 + `.import`(`svg/scale=2.0`·무손실 — PERFORMANCE_PLAN TX-2, C4 asset_check가 요구. 첫 run_ci에서 기본 1.0이 30건 위반으로 잡혀 고침) | — |
| `localization/{ko,en}/blocks.json` | `core.block.*` 99키(이름 30·한 줄 설명 30·학습 설명 30·입력칸 라벨 9) | 문구 최종(UI_UX_SPEC 담당 — 단계 2부터 A 소유) |
| `assets/THIRD_PARTY.md` | "자체 제작" 목록(경로 접두어 3) | PS-T08 시험 구현(P3-D) |
| BlockDefinition | `from_dict`(꼴 검사)·`to_dict`(정규형)·`handler_key` | 값 규칙 REG-01~16(P3-A) |
| BlockRegistry | `register`·`register_catalog`(전부 아니면 전무)·`freeze`·조회 7개 | REG 규칙·`can_place`·`can_place_in_input`·`build_palette`(P3-A) |
| ProgramNode·ProgramModel | 읽기: `from_dict`(너그러움)·`to_dict`(원본)·`empty`·`duplicate_deep`·`find_node`·`address_of`·`count_blocks`·`count_block`·`node_count`·`max_depth` (+ 보조 `get_main`·`get_functions`·`get_variables`) | `apply`·`can_apply`·`drop_targets`·undo/redo·`set_read_only`·커서·ED-L1(P3-A) |
| VariableDecl·PaletteSpec·ExecutionLimits·ValidationContext | `from_dict`/`to_dict`·`core_defaults`·`merge`(범위 밖 = `STAGE_LIMITS_INVALID`)·LIM-2 상수·`for_stage` | — |
| DATA_MODEL §10 값 객체 | Command·SenseResult·SimulationEvent·CommandOutcome·BoardSnapshot(정규 직렬화·`state_key(L)`)·FailureInfo·ValidationIssue·GoalStatus·TraceEntry·RunReport·StageResult — 전부 `to_dict`/`from_dict` | 채우는 쪽(VM·보드·컨트롤러·평가 — E·B) |
| FailureCodes·ValidationCodes·SimulationEventTypes | 16·34(구조 22 + 의미 12, 경고 8)·16 | — |
| TimedPlatformRule | `is_solid`·`state_at`·`cycle_lcm`(TP-8) | — |
| CommandDispatcher | CD-1~5 전부 | — |
| InstantPresenter·VirtualClock(제품 코드) | 전부(LIM-T6 표) | — |
| CompositionRoot | blocks.json 등록·freeze·실패 = boot_errors | mechanics.json(P3-B) |
| 대역 5종 | ProgramBuilder·BoardFixtures(`simulation`은 `BoardSimulation.from_stage` 감싸개 — P3-B 뒤 실제)·RecordingPresenter·ScriptedWorld·RecordingRig | — |
| 그 밖 단계 0 스텁 | — | ProgramValidator·ProgramInterpreter·ExecutionController·ExecutionDebugger·HeadlessRunner·BoardSimulation·MechanicRegistry·StageEvaluator·StarRater(P4)·AttemptInfo.to_facts·표현 경계 전부 |

시험(계획 ID 없음 — `@test-id` 0): `tests/unit/domain/coding/test_spine_messages.gd`(11 — 값 객체 왕복·정규 직렬화·코드 표) ·
`test_spine_blocks.gd`(7 — 실제 blocks.json·아이콘·카탈로그 키·조립 루트) · `test_spine_program.gd`(8 — 프로그램 읽기·팔레트·한도·구름 규칙·보드 견본) ·
`tests/unit/application/coding/test_spine_dispatch.gd`(8 — CD-1~5·InstantPresenter·VirtualClock·대역). 남의 시험 1개 고침:
`tests/unit/application/ports/test_port_contracts.gd` — P1 "스텁은 not_implemented" 기대(빈 한도·빈 카탈로그)를 척추의 형식 오류 코드로(이름도 `test_p1_stub_types_reject_empty_input`).

### 9.2 척추가 더한 공개 보조(정본에 없는 이름 — 기록 요청)

시그니처 계약(단계 0)은 그대로 두고 **더하기만** 했다. 정본에 올릴지 Queen 판단을 구한다(Q-6).
`MsgCodec`(새 domain 클래스 — §10 비교 규칙: Cell `[x, z]`·정수·null 빼기·정규 직렬화) · `BoardSnapshot.canonical_string()`·**`state_key(cycle_lcm)`**(TP-7 정의를 그대로 구현 — BoardSimulation.state_key()가 이것을 돌려주면 "별도 직렬화 금지"가 코드로 지켜진다) · `FailureInfo.make(code, node_id)`·`ValidationIssue.make(code, node_id, args)`·`VariableDecl.make(...)` · `BlockDefinition.handler_key()` · `PaletteSpec.has_block()` · `ProgramModel.get_main/get_functions/get_variables()` · `ExecutionLimits` LIM-2 상수(`MAX_NODES` 300 …) · `CommandDispatcher.logger`(선택)·`discarded`·`get_generation()`·`get_pending_kind()` · `InstantPresenter` LIM-T6 상수·`get_speed()` · 대역 보조(`count()`·`BoardFixtures.stage_dict()`·`simulation(…, mechanics = null)`).

### 9.3 새 계약 변경 요청 · 질문

| # | 무엇 | 사실 | 제안 |
|---|---|---|---|
| CR-19 | 블록 이름·한 줄 설명 길이(CODING_ENGINE §1.3 ↔ UI_UX_SPEC §1.3 UX-R12) | ko 이름 상한 8자를 넘는 정본 이름 2개: `repeat_until` "~할 때까지 반복"(9) · `sense_goal` "목표에 도착했나?"(9) — 정본 그대로 넣었다(UX-A07이 P3에서 잡는다). ko 한 줄 설명(상한 30) 10개가 넘어 §1.3 원문은 `help`에 두고 `desc`는 첫 문장(6)·척추 축약(interact·sense_item·sense_goal·function_call 4) | 이름: "될 때까지 반복"(8)·"목표에 왔나?"(7) 같은 줄임을 CE §1.3에 정하거나 UX 상한 예외를 둔다. 설명: CE §1.5에 "desc ≤ 30자(넘으면 첫 문장), 전문 = help" 한 줄 |
| CR-20 | CE §13.0 쓰는 법 `const P := ProgramBuilder` | 파싱 오류("isn't a constant expression") — 실측 | 이번 커밋에서 CE §13.0 문구를 `const P := preload("res://tests/support/program_builder.gd")`로 고쳤다(뜻 불변 — 확인만) |
| Q-6 | §9.2 보조 이름들 | 정본에 없음 | 특히 `BoardSnapshot.state_key(cycle_lcm)`·`MsgCodec`를 DATA_MODEL §10.5·§14(또는 AR §5.2)에 올릴지 |
| Q-7 | 함수 프리셋 이름 `core.func.preset_a~h`(blocks.json `function_define.label_key` enum 값 8개) | 어느 Core 카탈로그에도 아직 없다(CE §1.5: 프리셋 이름 문장은 UI_UX_SPEC·GAME_DESIGN이 채움). 척추 범위는 `core.block.*`라 넣지 않았다 | 어느 작업자·파일이 넣을지(A의 blocks.json 또는 F의 editor.json) |

### 9.4 실제로 돌린 명령과 결과 (단계 0 결정 반영 + 척추)

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `python3 docs/_shared/review/r1/run_all.py > <log> 2>&1; echo $?`(커밋 `a640166` 위) | 종료 **1** — 발견 1건 = **REF-D 하나뿐**(`D-057` 인용 — 표시된 줄 12개 모두 D-057). 지시대로 BRIEF를 고치지 않았기 때문이다 |
| 같은 문서를 `git archive HEAD docs`로 뽑은 사본에 BRIEF `D-057` 행 한 줄만 더해 R1(사본, 커밋 안 함) | 종료 **0**, `R1 ALL PASS`(192/192) — Queen이 main에서 BRIEF에 D-057을 더하면 통과 |
| `python3 -I tools/ci/extract_planned_tests.py --out …` | `PLANNED_TESTS RESULT: PASS total=656 r4=pass` |
| `tools/ci/run_ci.sh`(커밋 `5e2a6f6`) | run `20261207T084814Z-5e2a6f6-rzw1` — **FAIL**(failed_checks=4: V2·V5·T1·R3) — 원인 하나: 블록 아이콘 `.import` 기본 `svg/scale=1.0`이 TX-2(2.0) 위반 30건(C4 asset_check + 시험 test_texture_sizes_within_budget) → `a640166`에서 2.0으로 고침 |
| **`tools/ci/run_ci.sh`(커밋 `a640166`, 깨끗한 트리)** | run **`20261207T085639Z-a640166-ohw1`** — **`CI_VERDICT RESULT: PASS failed_checks=0`**, GdUnit4 testcase **621**(V6 xml=621 static=621 — 단계 0의 587 + 척추 34), V3 `CHECK files=361 errors=0`, L1 `LAYER_CHECK RESULT: PASS violations=0 files=384`, R3 `failed=0`, G1 pass(`dirty=False`) |
| `python3 -I tools/ci/judge_ci.py --selftest` | `CI_SELFTEST RESULT: PASS cases=37 mismatches=0` |
| `git diff 6daa835 HEAD`의 더한 줄에서 `/Users/`·`/Volumes/` | 일치 1줄 = 이 메모 §6의 검사 명령 문자열 자체(경로 아님) — 실제 개인 경로 0 |
| `grep -rn "@test-id"` 척추 시험·대역 | 0 |
