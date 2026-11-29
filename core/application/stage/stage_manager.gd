class_name StageManager
extends RefCounted
## 스테이지 세션 열기·평가·닫기(ARCHITECTURE §5.14.5). v1 열린 세션은 동시에 최대 1개. 화면을 부르지 않는다(GM-3) — 신호로만.
## **P1 골격**(§5.14.5 P 행): list_stage_cards·get_stage_card·check_open·open_stage(정의 조립·초안 복원)·close_stage(초안 저장).
## P3 = bind_presenter·실행 연결(세션 쪽), P4 = 평가·보상·미션(ST-1 — stage_evaluated는 P4 전까지 보내지 않는다).
## 잠금(P1): 이미 완료했으면 열림 / stage.unlock이 없으면 stage_list 바로 앞 스테이지 완료(첫 스테이지는 열림, §7.2 기본) /
## unlock이 "언제나 열림" 꼴이면 열림 / 그 밖 조건의 평가는 P4(UnlockEvaluator — N-D11)라 잠금으로 둔다.
## world_unavailable(P1) = 스테이지의 월드가 레지스트리에 없음 — 런타임 unavailable은 StageManager 의존에 ModuleService가 없어
## 여기서 판정할 수 없다(GameManager.enter_stage가 WorldManager.check_enter로 보충, N-D13).
signal stage_opened(session: StageSession)
signal stage_evaluated(result: StageResult, grant: RewardGrant)   # 평가된 실행마다(실패 포함). 실패면 grant == null — P4
signal stage_closed(stage_id: StringName, reason: StringName)      # reason: &"leave" | &"next" | &"quit" | &"error"

var _registry: WorldRegistry
var _blocks: BlockRegistry
var _mechanics: MechanicRegistry
var _save: SaveManager
var _progression: ProgressionService
var _missions: MissionService
var _events: EventManager
var _clock: ClockPort
var _logger: BokoLog
var _session: StageSession = null
var _session_serial: int = 0
var _opened_program_json: String = ""   # 열 때의 편집 원본(바뀌었을 때만 초안을 쓴다)


func _init(registry: WorldRegistry, blocks: BlockRegistry, mechanics: MechanicRegistry, save: SaveManager,
		progression: ProgressionService, missions: MissionService, events: EventManager,
		clock: ClockPort, logger: BokoLog) -> void:
	_registry = registry
	_blocks = blocks
	_mechanics = mechanics
	_save = save
	_progression = progression
	_missions = missions
	_events = events
	_clock = clock
	_logger = logger


## manifest.stage_list 순서(WF-05). 월드가 없으면 []
func list_stage_cards(world_id: StringName) -> Array[StageCard]:
	var out: Array[StageCard] = []
	if _registry == null:
		return out
	var view: ProgressView = _progress()
	var stages: Array[StageDefinition] = _registry.list_stages(world_id)
	for i: int in range(stages.size()):
		out.append(_card(stages, i, view))
	return out


## 없으면 null
func get_stage_card(stage_id: StringName) -> StageCard:
	if _registry == null or _registry.get_stage(stage_id) == null:
		return null
	var world_id: StringName = _registry.get_stage_world_id(stage_id)
	var stages: Array[StageDefinition] = _registry.list_stages(world_id)
	var idx: int = _registry.get_stage_index(stage_id)
	if idx < 0 or idx >= stages.size():
		return null
	return _card(stages, idx, _progress())


## ok → value = null. 실패 code: &"stage_unknown" | &"stage_locked" | &"world_unavailable"
func check_open(stage_id: StringName) -> Result:
	if _registry == null or _registry.get_stage(stage_id) == null:
		return Result.failure_code(&"stage_unknown", "stage is not registered", "", {"stage_id": String(stage_id)})
	var world_id: StringName = _registry.get_stage_world_id(stage_id)
	if not _registry.has_world(world_id):
		return Result.failure_code(&"world_unavailable", "stage's world is not registered", "", {"world_id": String(world_id)})
	var card: StageCard = get_stage_card(stage_id)
	if card == null or not card.unlocked:
		return Result.failure_code(&"stage_locked", "stage is locked", "", {"stage_id": String(stage_id)})
	return Result.success(null)


## 열린 세션이 있으면 먼저 close_stage(&"next"). ok → value = StageSession(초안이 있으면 ProgramModel에 복원)
func open_stage(stage_id: StringName) -> Result:
	var chk: Result = check_open(stage_id)
	if not chk.ok:
		return chk
	if _session != null:
		close_stage(&"next")
	var stage: StageDefinition = _registry.get_stage(stage_id)
	var world_id: StringName = _registry.get_stage_world_id(stage_id)
	var program: ProgramModel = _restore_program(stage)
	var attempt := AttemptInfo.new()
	attempt.attempt_index = _progress().get_stage_attempts(stage_id) + 1
	_session_serial += 1
	var session := StageSession.new(stage, world_id, program, BoardSimulation.new(), attempt, _session_serial)
	_session = session
	_opened_program_json = _program_json(program)
	_log_info("stage opened", {"stage_id": String(stage_id), "serial": _session_serial})
	stage_opened.emit(session)
	return Result.success(session)


## 없으면 null
func get_session() -> StageSession:
	return _session


## 실행 중이면 controller.close()(P3) → 초안 저장(편집 원본 to_dict() → put_draft + save_now — 바뀌었을 때만) → stage_closed.
## 세션이 없으면 아무것도 하지 않는다(두 번 불러도 안전).
func close_stage(reason: StringName = &"leave") -> void:
	if _session == null:
		return
	var session: StageSession = _session
	_session = null
	var controller: ExecutionController = session.get_controller()
	if controller != null:
		controller.close()
	var program: ProgramModel = session.get_program()
	var sid: StringName = session.stage.stage_id
	if program != null and _save != null:
		var now_json: String = _program_json(program)
		if now_json != "" and now_json != _opened_program_json:
			_save.put_draft(sid, program.to_dict())
			_save.save_now(&"stage_leave")
	session.mark_closed()
	_opened_program_json = ""
	_log_info("stage closed", {"stage_id": String(sid), "reason": String(reason)})
	stage_closed.emit(sid, reason)


# ------------------------------------------------------------------------------------------------
## 진행 읽기는 SaveManager.get_progress_view() 한 곳(§5.14.7 — F-06). 저장이 없으면 빈 진행.
func _progress() -> ProgressView:
	return _save.get_progress_view() if _save != null else ProgressView.new()


func _card(stages: Array[StageDefinition], index: int, view: ProgressView) -> StageCard:
	var s: StageDefinition = stages[index]
	var c := StageCard.new()
	c.stage_id = s.stage_id
	c.number = index + 1
	c.title_key = s.title_key
	c.kind = s.kind
	c.mission_id = s.mission_id
	c.completed = view.is_stage_completed(s.stage_id)
	c.best_stars = clampi(view.get_stage_best_stars(s.stage_id), 0, 3)
	c.has_draft = _save != null and not _save.get_draft(s.stage_id).is_empty()
	var st := UnlockStatus.new()
	if c.completed:
		st.unlocked = true
	elif s.has_unlock:
		st.unlocked = SchemaReader.is_always_open(s.unlock)
	elif index == 0:
		st.unlocked = true
	else:
		st.unlocked = view.is_stage_completed(stages[index - 1].stage_id)
	c.unlock = st
	c.unlocked = st.unlocked
	return c


## 초안 → (없거나 해석 실패면) starter_program → 빈 프로그램. 해석 실패한 초안은 지우지 않는다(§5.14.7 get_draft 주석).
func _restore_program(stage: StageDefinition) -> ProgramModel:
	if _save != null:
		var draft: Dictionary = _save.get_draft(stage.stage_id)
		if not draft.is_empty():
			var r: Result = ProgramModel.from_dict(draft)
			if r.ok:
				return r.value
			if _logger != null:
				_logger.warn(&"save", "draft could not be restored; starting from the stage program",
						{"stage_id": String(stage.stage_id), "code": String(r.error.code)})
	if not stage.starter_program.is_empty():
		var r2: Result = ProgramModel.from_dict(stage.starter_program)
		if r2.ok:
			return r2.value
	return ProgramModel.new()


static func _program_json(program: ProgramModel) -> String:
	if program == null:
		return ""
	var d: Dictionary = program.to_dict()
	if d.is_empty():
		return ""
	return JSON.stringify(d, "", true)


func _log_info(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.info(&"exec", message, data)
