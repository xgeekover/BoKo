class_name StageSession
extends RefCounted
## 열린 스테이지 하나의 상태 묶음(ARCHITECTURE §5.14.5). 퍼즐 화면(CodingEditorScreen·PuzzleStage)은 Route.session으로 이것만 받는다.
## P1 골격(stage·world_id·편집 원본·RunOptions·AttemptInfo) + **P3-G 단계 3 실행 연결**:
##   · get_palette() = PaletteSpec.from_dict(stage.palette)(처음 한 번, 깨졌으면 null + WARN) · get_limits() = ExecutionLimits.merge(Core 기본,
##     stage.execution_limits)(범위 밖이면 Core 기본 + WARN)
##   · bind_presenter(p) = 1회: CommandDispatcher(p)·ExecutionDebugger·ExecutionController(§5.11)를 만들고(두 번째 호출은 기존 컨트롤러)
##     dispatcher·controller에 logger(CR-E4), debugger에 구름 파라미터(set_cloud_params — CR-E3, 스테이지 entities의 timed_platform +
##     메커닉 기본값)와 next_hint_level을 넣는다. 그다음 prepare 1회 — 처음 상태 스냅숏을 잡고 표현을 sync_to(EC-T01).
##   · 신호 중계: controller.run_started·run_concluded·run_finished → 같은 이름 신호. 편집 원본의 changed → program_changed(초안 디바운스).
##   · 편집 잠금(CE §3.5): controller.state_changed마다 편집 원본 set_read_only(controller.is_editing_locked()).
##   · 힌트(request_hint): stage.hints(level 오름차순) 다음 단계 1 → 2 → 3(끝 단계 유지), 없으면 failure(&"no_hint").
##   · 시도 기록(AttemptInfo): run_concluded(평가 대상 — exploration 아님)에서 step_mode_used·failures_before_success, 힌트 최고 단계.
## 실행 엔진 부품(BlockRegistry·MechanicRegistry·ClockPort·BokoLog)은 StageManager가 생성 직후 attach_engine으로 넣는다
## (생성자 시그니처는 AR §5.14.5 그대로 — 메모 N-G03). 넣지 않으면(단위 시험의 P1 조립) bind_presenter는 null.
signal program_changed()                                      # 편집 → StageManager가 초안 저장 디바운스(SaveManager.put_draft)
signal run_started(generation: int, started_by: StringName)   # controller 신호 중계(stats.runs_total — Stop한 실행도 셈)
signal run_concluded(report: RunReport)                       # controller 신호 중계(ENDING 진입 즉시) → 평가(ST-1 — P4)
signal run_finished(report: RunReport)                        # controller 신호 중계(연출 뒤 또는 연출 건너뛰기 — EC-END2) — 화면용
signal hint_level_changed(level: int)
## (보조 — P3-G) prepare()마다 그 검증 문제 목록(비면 실행 가능) — 일시정지 메뉴 「다시 실행」처럼 화면 밖에서 prepare한 결과를
## 퍼즐 화면이 검증 말풍선(UI_UX_SPEC §6.7)으로 보이게. 메모 N-G05
signal prepared(issues: Array[ValidationIssue])

const LOG_CATEGORY: StringName = &"exec"
const CLOUD_TYPE: String = "timed_platform"

var stage: StageDefinition        # 읽기 전용으로만 쓴다
var world_id: StringName
## (0.4.0 — ADR-0029) 스튜디오 스테이지: 레지스트리에 없고(world_id = &""), 보상 · 진행 · 초안 · 본 기록을 남기지 않는다. title_args = 제목 낱말 키
var is_studio: bool = false
var title_args: Dictionary = {}

var _program: ProgramModel
var _world: ProgramWorldPort
var _attempt: AttemptInfo
var _serial: int = 0
var _closed: bool = false
var _hint_level: int = 0
# --- 실행 엔진(attach_engine — StageManager) ---
var _blocks: BlockRegistry = null
var _mechanics: MechanicRegistry = null
var _clock: ClockPort = null
var _logger: BokoLog = null
var _allow_experimental: bool = false
var _palette: PaletteSpec = null
var _palette_read: bool = false
var _limits: ExecutionLimits = null
var _hints: Array[HintDefinition] = []
var _hints_read: bool = false
var _controller: ExecutionController = null
var _debugger: ExecutionDebugger = null
var _dispatcher: CommandDispatcher = null


func _init(p_stage: StageDefinition, p_world_id: StringName, p_program: ProgramModel, p_world: ProgramWorldPort,
		p_attempt: AttemptInfo, p_serial: int) -> void:
	stage = p_stage
	world_id = p_world_id
	_program = p_program
	_world = p_world
	_attempt = p_attempt
	_serial = p_serial
	if _program != null:
		_program.changed.connect(_on_program_edited)


## (보조 — P3-G, StageManager가 생성 직후 1회) 실행 엔진 부품. 편집 원본에 편집 문맥(레지스트리·팔레트·한도 — P3-A N-A-03)도 넣는다
## allow_experimental = 디버그 빌드(실험 블록 검증 허용 — ExecutionController.allow_experimental, N-G08)
func attach_engine(blocks: BlockRegistry, mechanics: MechanicRegistry, clock: ClockPort, logger: BokoLog,
		allow_experimental: bool = false) -> void:
	_allow_experimental = allow_experimental
	_blocks = blocks
	_mechanics = mechanics
	_clock = clock
	_logger = logger
	if _program != null and _blocks != null:
		_program.set_edit_context(_blocks, get_palette(), get_limits())


## 편집 중 원본. 실행에는 duplicate_deep() 복사본을 넘긴다(§3.2 — prepare가 복사한다)
func get_program() -> ProgramModel:
	return _program


## 이 세션의 BoardSimulation(StageManager.open_stage가 BoardSimulation.from_stage로 만든다)
func get_world() -> ProgramWorldPort:
	return _world


## PaletteSpec.from_dict(stage.palette). 꼴이 틀리면 null + WARN(내용 규칙은 모듈 검증기 — P4)
func get_palette() -> PaletteSpec:
	if not _palette_read:
		_palette_read = true
		if stage != null:
			var r: Result = PaletteSpec.from_dict(stage.palette)
			if r.ok:
				_palette = r.value
			else:
				_warn("stage palette could not be read", {"code": String(r.error.code), "stage_id": String(stage.stage_id)})
	return _palette


## ExecutionLimits.merge(Core 기본, stage.execution_limits) — DATA_MODEL §7.11. 범위 밖이면 Core 기본 + WARN
func get_limits() -> ExecutionLimits:
	if _limits == null:
		var partial: Dictionary = stage.execution_limits if stage != null else {}
		var r: Result = ExecutionLimits.merge(ExecutionLimits.core_defaults(), partial)
		if r.ok:
			_limits = r.value
		else:
			_warn("stage execution limits are invalid; using core defaults", {"code": String(r.error.code)})
			_limits = ExecutionLimits.core_defaults()
	return _limits


## goal_evaluate = stage.goals.evaluate(기본 on_program_end)
func get_run_options() -> RunOptions:
	var o := RunOptions.new()
	if stage != null:
		o.goal_evaluate = stage.goal_evaluate()
	return o


## 표현 어댑터가 준비되면 1회: CommandDispatcher(presenter)·ExecutionDebugger·ExecutionController를 만든다.
## 두 번째 호출은 기존 컨트롤러를 그대로 돌려준다. 화면 = BoardPresenterAdapter, headless = InstantPresenter.
## attach_engine 전·닫힌 세션·presenter 없음 = null.
func bind_presenter(presenter: CommandPresenterPort) -> ExecutionController:
	if _controller != null:
		return _controller
	if presenter == null or _blocks == null or _clock == null or _closed:
		return null
	_dispatcher = CommandDispatcher.new(presenter)
	_dispatcher.logger = _logger
	_debugger = ExecutionDebugger.new()
	_debugger.set_cloud_params(cloud_params())
	_debugger.next_hint_level = _next_hint_level()
	_controller = ExecutionController.new(_blocks, _dispatcher, _debugger, _clock)
	_controller.logger = _logger
	_controller.allow_experimental = _allow_experimental
	_controller.run_started.connect(_on_run_started)
	_controller.run_concluded.connect(_on_run_concluded)
	_controller.run_finished.connect(_on_run_finished)
	_controller.state_changed.connect(_on_state_changed)
	prepare()
	return _controller


func get_controller() -> ExecutionController:
	return _controller


func get_debugger() -> ExecutionDebugger:
	return _debugger


## (보조 — P3-G) 컨트롤러 prepare를 이 세션의 값으로: 편집 원본(복사는 prepare가) · 세션 월드 · 한도 · 팔레트 · RunOptions.
## 일시정지 메뉴 「다시 실행」·화면의 Run/Step 앞에서 부른다(CE §6.3). bind 전이면 [] — 검증 문제 목록을 돌려준다.
func prepare() -> Array[ValidationIssue]:
	if _controller == null or _program == null or _world == null:
		var none: Array[ValidationIssue] = []
		return none
	var issues: Array[ValidationIssue] = _controller.prepare(_program, _world, get_limits(), get_palette(), get_run_options())
	prepared.emit(issues)
	return issues


## 다음 힌트 단계(1 → 2 → 3, 3 뒤는 3 유지). ok → value = HintDefinition(DATA_MODEL §7.8). 힌트가 없으면 failure(&"no_hint")
func request_hint() -> Result:
	var hints: Array[HintDefinition] = _read_hints()
	if hints.is_empty():
		return Result.failure_code(&"no_hint", "this stage has no hints", "", {"stage_id": String(stage.stage_id) if stage != null else ""})
	var idx: int = 0
	for i: int in range(hints.size()):
		if hints[i].level <= _hint_level:
			idx = mini(i + 1, hints.size() - 1)
	var h: HintDefinition = hints[idx]
	if h.level > _hint_level:
		_hint_level = h.level
		if _attempt != null:
			_attempt.hints_used_max_level = maxi(_attempt.hints_used_max_level, _hint_level)
		if _debugger != null:
			_debugger.next_hint_level = _next_hint_level()
		hint_level_changed.emit(_hint_level)
	return Result.success(h)


## 이 세션 최고 단계(0 = 안 씀) → StageResult 입력
func get_hint_level() -> int:
	return _hint_level


func get_attempt_info() -> AttemptInfo:
	return _attempt


func is_closed() -> bool:
	return _closed


## open_stage마다 1 오르는 앱 실행 안 번호(ST-5 시도 ID의 앞부분)
func get_serial() -> int:
	return _serial


## StageManager 전용 — close_stage()가 stage_closed 신호 전에 부른다
func mark_closed() -> void:
	_closed = true


## (보조 — P3-G, CR-E3) 스테이지 구름 발판 파라미터: entity_id → {period, solid_ticks, phase}(메커닉 기본값 위에 배치 params).
## ExecutionDebugger.set_cloud_params의 입력(StepInfo.next_tick_cloud — CE §9.4). 화면의 박자 구슬도 이것만 쓴다(C6-1).
## R-α A11: 시뮬레이션과 **같은 대응**(그 메커닉 CycleSpec의 *_param 이름 → TimedPlatformRule 입력 — TP-8)으로 만든다 — 순환(cycle)이 있는
## 엔티티 메커닉이면 모두, 키 이름을 고정해 다시 조립하지 않는다. 메커닉 표가 없으면(attach_engine 전) {}
func cloud_params() -> Dictionary:
	var out: Dictionary = {}
	if stage == null or _mechanics == null:
		return out
	var entities: Variant = stage.to_dict().get("entities", [])
	if typeof(entities) != TYPE_ARRAY:
		return out
	for e: Variant in (entities as Array):
		if typeof(e) != TYPE_DICTIONARY:
			continue
		var ed: Dictionary = e
		var def: MechanicDefinition = _mechanics.get_mechanic(StringName(String(ed.get("type", ""))))
		if def == null or def.cycle == null:
			continue
		var p: Dictionary = def.param_defaults()
		var given: Variant = ed.get("params", {})
		if typeof(given) == TYPE_DICTIONARY:
			for k: Variant in (given as Dictionary).keys():
				p[String(k)] = MsgCodec.from_json_value(given[k])
		out[String(ed.get("id", ""))] = def.cycle.rule_params(p)
	return out


# ------------------------------------------------------------------------------------------------
func _read_hints() -> Array[HintDefinition]:
	if _hints_read:
		return _hints
	_hints_read = true
	var raw: Variant = stage.to_dict().get("hints", []) if stage != null else []
	if typeof(raw) != TYPE_ARRAY:
		return _hints
	for item: Variant in (raw as Array):
		var r: Result = HintDefinition.from_dict(item if typeof(item) == TYPE_DICTIONARY else {})
		if r.ok:
			_hints.append(r.value)
		else:
			_warn("stage hint could not be read", {"code": String(r.error.code)})
	_hints.sort_custom(func(a: HintDefinition, b: HintDefinition) -> bool: return a.level < b.level)
	return _hints


## 아직 열지 않은 다음 힌트 단계(없으면 0) — FailureExplanation.suggest.hint_level(CE §10.2, DBG-T07)
func _next_hint_level() -> int:
	for h: HintDefinition in _read_hints():
		if h.level > _hint_level:
			return h.level
	return 0


func _on_program_edited(_change: ProgramChange) -> void:
	program_changed.emit()


func _on_run_started(generation: int, started_by: StringName) -> void:
	run_started.emit(generation, started_by)


## 시도 기록: 평가 대상 보고서만(즉시 실행 exploration 제외 — ST-2). 실패면 중계 전에 +1, 성공이면 중계(평가가 그 값을 읽은) 뒤 0
func _on_run_concluded(report: RunReport) -> void:
	var counted: bool = report != null and not report.exploration and _attempt != null
	if counted:
		if report.mode != &"run":
			_attempt.step_mode_used = true
		if report.failure != null:
			_attempt.failures_before_success += 1
	run_concluded.emit(report)
	if counted and report.failure == null:
		_attempt.failures_before_success = 0


func _on_run_finished(report: RunReport) -> void:
	run_finished.emit(report)


## 편집 잠금(CE §3.5) — RUNNING·STEPPING·WAITING·PAUSED·ENDING 동안 원본 읽기 전용
func _on_state_changed(_state: ExecutionController.State) -> void:
	if _program != null and _controller != null:
		_program.set_read_only(_controller.is_editing_locked())


func _warn(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.warn(LOG_CATEGORY, message, data)
