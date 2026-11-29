class_name StageSession
extends RefCounted
## 열린 스테이지 하나의 상태 묶음(ARCHITECTURE §5.14.5). 퍼즐 화면(CodingEditorScreen·PuzzleStage)은 Route.session으로 이것만 받는다.
## **P1 골격**: stage·world_id·편집 원본 ProgramModel(초안 복원)·BoardSimulation 스텁·RunOptions·AttemptInfo가 실제.
## 실행 연결(bind_presenter → CommandDispatcher·ExecutionDebugger·ExecutionController)·팔레트·한도·힌트는 P3 — 그때까지
## get_palette()·get_limits()·bind_presenter()·get_controller()·get_debugger()는 null, request_hint()는 not_implemented.
signal program_changed()                                      # 편집 → StageManager가 초안 저장 디바운스(SaveManager.put_draft)
signal run_started(generation: int, started_by: StringName)   # controller 신호 중계 — P3
signal run_concluded(report: RunReport)                       # controller 신호 중계(ENDING 진입 즉시) → 평가(ST-1) — P3·P4
signal run_finished(report: RunReport)                        # controller 신호 중계(연출 뒤) — 화면용 — P3
signal hint_level_changed(level: int)

var stage: StageDefinition        # 읽기 전용으로만 쓴다
var world_id: StringName

var _program: ProgramModel
var _world: ProgramWorldPort
var _attempt: AttemptInfo
var _serial: int = 0
var _closed: bool = false
var _hint_level: int = 0


func _init(p_stage: StageDefinition, p_world_id: StringName, p_program: ProgramModel, p_world: ProgramWorldPort,
		p_attempt: AttemptInfo, p_serial: int) -> void:
	stage = p_stage
	world_id = p_world_id
	_program = p_program
	_world = p_world
	_attempt = p_attempt
	_serial = p_serial


## 편집 중 원본. 실행에는 duplicate_deep() 복사본을 넘긴다(§3.2 — P3)
func get_program() -> ProgramModel:
	return _program


## 이 세션의 BoardSimulation(P1 = 스텁)
func get_world() -> ProgramWorldPort:
	return _world


## P3(PaletteSpec.from_dict) — 그 전 null
func get_palette() -> PaletteSpec:
	return null


## P3(ExecutionLimits.merge(Core 기본, stage.limits)) — 그 전 null
func get_limits() -> ExecutionLimits:
	return null


## goal_evaluate = stage.goals.evaluate(기본 on_program_end)
func get_run_options() -> RunOptions:
	var o := RunOptions.new()
	if stage != null:
		o.goal_evaluate = stage.goal_evaluate()
	return o


## P3: 표현 어댑터가 준비되면 1회 CommandDispatcher·ExecutionDebugger·ExecutionController를 만든다. P1은 null.
func bind_presenter(_presenter: CommandPresenterPort) -> ExecutionController:
	return null


func get_controller() -> ExecutionController:
	return null


func get_debugger() -> ExecutionDebugger:
	return null


## P3: 다음 힌트 단계(1 → 2 → 3). P1은 not_implemented.
func request_hint() -> Result:
	return Result.failure_code(&"not_implemented", "StageSession.request_hint is implemented in Phase 3")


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
