class_name StageManager
extends RefCounted
## 스테이지 세션 열기·평가·닫기(ARCHITECTURE §5.14.5). v1 열린 세션은 동시에 최대 1개. 화면을 부르지 않는다(GM-3) — 신호로만.
## **P1 골격**(§5.14.5 P 행): list_stage_cards·get_stage_card·check_open·open_stage(정의 조립·초안 복원)·close_stage(초안 저장).
## P3 = bind_presenter·실행 연결(세션 쪽), P4 = 평가·보상·미션(ST-1 — 사슬 본체 = StageOutcomeService, 아래 P4-A 줄).
## **P3-G 단계 3**: open_stage의 월드 = BoardSimulation.from_stage(stage, mechanics)(실패 = WARN `stage_board_invalid` + 빈 보드 —
## 세션은 열린다, 실행하면 internal_error. P1 견본 스테이지는 옛 꼴이라 — 메모 N-G04), 세션에 실행 엔진 부품(attach_engine).
## 초안 디바운스: 세션 program_changed → DRAFT_DEBOUNCE_MS 뒤(ClockPort — Main이 매 프레임 poll()) 편집 원본 to_dict() →
## SaveManager.put_draft(메모리 + 30 s 저장 디바운스, SM-4). close_stage는 기다리던 초안을 먼저 넣고 바뀌었으면 save_now.
## world_unavailable(P1) = 스테이지의 월드가 레지스트리에 없음 — 런타임 unavailable은 StageManager 의존에 ModuleService가 없어
## 여기서 판정할 수 없다(GameManager.enter_stage가 WorldManager.check_enter로 보충, N-D13).
## **P4-A(단계 2)**: 잠금 = UnlockEvaluator.stage_status(완료 → 열림 · unlock 평가(간주 규칙 포함) · 없으면 바로 앞 완료 — 카드 unlock.unmet 안내).
## 평가 사슬(ST-1·PS-2): open_stage가 세션의 run_concluded를 구독 → 시도 ID("<serial>:<generation>") 멱등 확인(ST-5 — 세션마다 확정한 ID 집합,
## 같은 ID가 다시 오면 WARN + 무시) → StageOutcomeService.conclude(생성자에서 이미 받는 의존으로 만든다 — Q-P4-1) → stage_evaluated(result, grant).
## 결과가 null(stop·즉시 실행 — ST-2)이면 신호 없음. 닫힌 세션·지금 세션이 아닌 보고서는 무시(늦은 완료 — IT-SM-09).
## 세션 run_started → ProgressionService.record_run_started(stats.runs_total — Stop한 실행도 셈, 즉시 실행 제외).
signal stage_opened(session: StageSession)
signal stage_evaluated(result: StageResult, grant: RewardGrant)   # 평가된 실행마다(실패 포함). 실패면 grant == null(P4-A — ST-1)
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
var _outcome: StageOutcomeService = null
var _concluded_ids: Dictionary = {}     # 이 세션에서 확정한 시도 ID(ST-5) → true
var _opened_program_json: String = ""   # 열 때의 편집 원본(바뀌었을 때만 초안을 쓴다)
var _drafted_json: String = ""          # 마지막으로 put_draft한 편집 원본("" = 이 세션에서 아직 없음)
var _draft_due_msec: int = -1           # 초안 디바운스 만기(-1 = 기다리는 것 없음)
## (보조 — P3-G) 디버그 빌드면 true — 세션 컨트롤러가 실험 블록을 검증에서 허용(N-G08). CompositionRoot가 platform.is_debug_build()로 넣는다
var allow_experimental: bool = false
## (보조 — P4-G) 개발 잠금 무시(MODULE_SYSTEM §8.1 `--unlock-all` — AppConfig.dev_unlock_all ∧ 디버그 빌드 ∧ 개발 저장). CompositionRoot만 켠다.
## true면 check_open이 stage_locked를 내지 않는다(stage_unknown·world_unavailable은 그대로). 카드(unlock·unlocked)는 그대로 — 화면 표시는 바꾸지 않음
var allow_locked: bool = false

const DRAFT_DEBOUNCE_MS: int = 1500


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
	_outcome = StageOutcomeService.new(registry, save, progression, missions, events, logger)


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
	if card == null or (not card.unlocked and not allow_locked):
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
	var session := StageSession.new(stage, world_id, program, _make_world(stage), attempt, _session_serial)
	session.attach_engine(_blocks, _mechanics, _clock, _logger, allow_experimental)
	session.program_changed.connect(_on_program_changed)
	session.run_concluded.connect(_on_run_concluded.bind(session))
	session.run_started.connect(_on_run_started.bind(session))
	_session = session
	_concluded_ids = {}
	_opened_program_json = _program_json(program)
	_drafted_json = ""
	_draft_due_msec = -1
	_log_info("stage opened", {"stage_id": String(stage_id), "serial": _session_serial})
	stage_opened.emit(session)
	return Result.success(session)


## 없으면 null
func get_session() -> StageSession:
	return _session


## (0.4.0 — ADR-0029) 등록하지 않은 스튜디오 스테이지를 연다: 잠금 · 진행 저장의 초안 · 시도 기록 없음(하던 블록은 stage.starter_program으로 받는다), 평가는 같은 사슬(StageOutcomeService의 스튜디오 갈래 —
## 별만, 보상 0). title_args = 제목 자리표시자 → 글 키. ok → value = StageSession
func open_studio_stage(stage: StageDefinition, title_args: Dictionary = {}) -> Result:
	if stage == null:
		return Result.failure_code(&"stage_unknown", "no studio stage")
	if _session != null:
		close_stage(&"next")
	var program: ProgramModel = ProgramModel.empty(_preset_variables(stage))
	if not stage.starter_program.is_empty():                          # 나갔다 온 아이의 하던 블록(StudioService가 넣는다)
		var r: Result = ProgramModel.from_dict(with_preset_variables(stage.starter_program, _preset_variables(stage)))
		if r.ok:
			program = r.value
	_session_serial += 1
	var session := StageSession.new(stage, &"", program, _make_world(stage), AttemptInfo.new(), _session_serial)
	session.is_studio = true
	session.title_args = title_args.duplicate()
	session.attach_engine(_blocks, _mechanics, _clock, _logger, false)
	session.run_concluded.connect(_on_run_concluded.bind(session))
	_session = session
	_concluded_ids = {}
	_opened_program_json = ""
	_drafted_json = ""
	_draft_due_msec = -1
	_log_info("studio stage opened", {"stage_id": String(stage.stage_id), "serial": _session_serial})
	stage_opened.emit(session)
	return Result.success(session)


## 실행 중이면 controller.close()(P3) → 초안 저장(편집 원본 to_dict() → put_draft + save_now — 바뀌었을 때만) → stage_closed.
## 세션이 없으면 아무것도 하지 않는다(두 번 불러도 안전).
func close_stage(reason: StringName = &"leave") -> void:
	if _session == null:
		return
	var session: StageSession = _session
	_session = null
	_draft_due_msec = -1
	if session.program_changed.is_connected(_on_program_changed):
		session.program_changed.disconnect(_on_program_changed)
	for c: Dictionary in session.run_concluded.get_connections() + session.run_started.get_connections():
		var cb: Callable = c["callable"]
		if cb.get_object() == self:
			(c["signal"] as Signal).disconnect(cb)
	var controller: ExecutionController = session.get_controller()
	if controller != null:
		controller.close()
	var program: ProgramModel = session.get_program()
	var sid: StringName = session.stage.stage_id
	if program != null and _save != null and not session.is_studio:
		var now_json: String = _program_json(program)
		# 바뀌었으면(또는 이 세션에서 디바운스 초안을 이미 넣었는데 지금 값과 다르면) 지금 원본을 초안으로 + 즉시 저장
		if now_json != "" and (now_json != _opened_program_json or (_drafted_json != "" and _drafted_json != now_json)):
			_save.put_draft(sid, program.to_dict())
			_save.save_now(&"stage_leave")
	session.mark_closed()
	_opened_program_json = ""
	_drafted_json = ""
	_log_info("stage closed", {"stage_id": String(sid), "reason": String(reason)})
	stage_closed.emit(sid, reason)


## 초안 디바운스 만기 확인 — Main이 매 프레임(SaveManager.poll과 같은 자리, ARCHITECTURE §7.1 Main 행). 만기면 put_draft 1회
func poll() -> void:
	if _draft_due_msec < 0 or _session == null or _clock == null:
		return
	if _clock.now_msec() >= _draft_due_msec:
		_flush_draft()


## (보조 — 시험·진단) 초안 디바운스가 기다리는 중인가
func is_draft_pending() -> bool:
	return _draft_due_msec >= 0


# ------------------------------------------------------------------------------------------------
func _on_program_changed() -> void:
	if _session == null:
		return
	if _clock == null:
		_flush_draft()                      # 시계 없는 조립(P1 단위 시험) — 디바운스 없이 바로
		return
	_draft_due_msec = _clock.now_msec() + DRAFT_DEBOUNCE_MS


## 지금 편집 원본을 초안으로(SaveManager.put_draft = 메모리 + 30 s 저장 디바운스). 열 때와 같거나 마지막 초안과 같으면 쓰지 않는다
func _flush_draft() -> void:
	_draft_due_msec = -1
	if _session == null or _save == null or _session.get_program() == null:
		return
	var now_json: String = _program_json(_session.get_program())
	if now_json == "" or now_json == _drafted_json or (_drafted_json == "" and now_json == _opened_program_json):
		return
	_save.put_draft(_session.stage.stage_id, _session.get_program().to_dict())
	_drafted_json = now_json


## 세션 월드 = BoardSimulation.from_stage(실제 보드 — P3-B). 만들 수 없으면 빈 보드 + WARN(세션은 연다 — 메모 N-G04)
func _make_world(stage: StageDefinition) -> ProgramWorldPort:
	if _mechanics != null:
		var r: Result = BoardSimulation.from_stage(stage, _mechanics)
		if r.ok and r.value != null:
			return r.value
		if _logger != null:
			_logger.warn(&"exec", "stage board could not be built; the session opens without a board",
					{"code": "stage_board_invalid", "stage_id": String(stage.stage_id),
					"reason": String(r.error.code) if r.error != null else ""})
	return BoardSimulation.new()


## 평가 사슬 입구(ST-1·ST-5 — 위 머리 주석). 세션이 바인드된 run_concluded 중계
func _on_run_concluded(report: RunReport, session: StageSession) -> void:
	if session == null or report == null:
		return
	if session != _session or session.is_closed():
		if _logger != null:
			_logger.warn(&"exec", "run_concluded from a closed session ignored", {"code": "late_conclusion",
					"stage_id": String(session.stage.stage_id) if session.stage != null else "", "generation": report.generation})
		return
	var attempt_id: String = StageOutcomeService.attempt_id_for(session, report)
	if _concluded_ids.has(attempt_id):
		if _logger != null:
			_logger.warn(&"exec", "attempt already concluded; not evaluated again", {"code": "attempt_duplicate",
					"attempt_id": attempt_id})
		return
	_concluded_ids[attempt_id] = true
	var outcome: Dictionary = _outcome.conclude(session, report)
	var result: StageResult = outcome.get("result", null)
	if result == null:
		return
	stage_evaluated.emit(result, outcome.get("grant", null) as RewardGrant)


func _on_run_started(_generation: int, started_by: StringName, session: StageSession) -> void:
	if _progression != null and session == _session and session.stage != null:
		_progression.record_run_started(session.stage.stage_id, started_by)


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
	var st: UnlockStatus = UnlockEvaluator.stage_status(s.stage_id, UnlockEvaluator.make_context(view, _registry))
	if not st.unlocked and index == 0 and not s.has_unlock:
		st.unlocked = true                 # 레지스트리 색인 밖 목록(방어) — stage_list 첫 스테이지는 기본 열림
	c.unlock = st
	c.unlocked = st.unlocked
	return c


## 초안 → (없거나 해석 실패면) starter_program → 빈 프로그램 = ProgramModel.empty(팔레트 preset_variables)(CODING_ENGINE §3.9 시그니처 ·
## DATA_MODEL §7.6 "스테이지가 미리 만들어 둔 변수"). 해석 실패한 초안은 지우지 않는다(§5.14.7 get_draft 주석).
## (Core 0.2.1 — CD-1 기존 결함: 전에는 빈 프로그램이 프리셋 없는 `new()`라 W4 변수 스테이지에서 변수 타일이 꺼져 있었다) 초안·시작 프로그램에
## 프리셋 선언이 없으면(같은 variable_id 선언이 없으면) 그 선언을 variables 끝에 더한다 — 아이 블록·이미 있는 선언(같은 id)은 그대로(옛 초안 호환,
## DATA_MODEL §7.6 프리셋 규칙 줄). 더한 선언은 편집 기록이 아니다(열 때의 모습 — 바뀌지 않았으면 초안을 다시 쓰지 않는다).
func _restore_program(stage: StageDefinition) -> ProgramModel:
	var presets: Array[VariableDecl] = _preset_variables(stage)
	if _save != null:
		var draft: Dictionary = _save.get_draft(stage.stage_id)
		if not draft.is_empty():
			var r: Result = ProgramModel.from_dict(with_preset_variables(draft, presets))
			if r.ok:
				return r.value
			if _logger != null:
				_logger.warn(&"save", "draft could not be restored; starting from the stage program",
						{"stage_id": String(stage.stage_id), "code": String(r.error.code)})
	if not stage.starter_program.is_empty():
		var r2: Result = ProgramModel.from_dict(with_preset_variables(stage.starter_program, presets))
		if r2.ok:
			return r2.value
	return ProgramModel.empty(presets)


## 스테이지 팔레트의 preset_variables(팔레트 꼴이 틀리면 [] — 세션 get_palette와 같은 해석, 꼴 경고는 세션이 낸다)
static func _preset_variables(stage: StageDefinition) -> Array[VariableDecl]:
	var out: Array[VariableDecl] = []
	if stage == null or stage.palette.is_empty():
		return out
	var pr: Result = PaletteSpec.from_dict(stage.palette)
	if pr.ok and pr.value != null:
		out.assign((pr.value as PaletteSpec).preset_variables)
	return out


## (0.2.1 — CD-1) 프로그램 사전(boko.program) 사본에 없는 프리셋 선언(같은 variable_id 없음)을 variables 끝에 더한다. variables가 배열이 아니면
## 손대지 않는다(꼴 오류는 검증기 몫). 원본은 바꾸지 않는다
static func with_preset_variables(program: Dictionary, presets: Array[VariableDecl]) -> Dictionary:
	var d: Dictionary = program.duplicate(true)
	if presets.is_empty():
		return d
	if not d.has("variables"):
		d["variables"] = []
	var vars: Variant = d["variables"]
	if typeof(vars) != TYPE_ARRAY:
		return d
	var have: Dictionary = {}
	for v: Variant in (vars as Array):
		if typeof(v) == TYPE_DICTIONARY:
			have[String((v as Dictionary).get("variable_id", ""))] = true
	for p: VariableDecl in presets:
		if not have.has(p.variable_id):
			(vars as Array).append(p.to_dict())
			have[p.variable_id] = true
	return d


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
