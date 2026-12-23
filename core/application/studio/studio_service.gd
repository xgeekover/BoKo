class_name StudioService
extends RefCounted
## 스튜디오(STUDIO.md · ADR-0029): 목록 · 새로 만들기 · 자동 저장 · 복사 · 지우기 · 검사 · 풀이 확인 · 완성 · 최고 기록.
## 섬 진행과 닿지 않는다: 저장 = 스튜디오 파일만(SaveStoragePort의 `st_…` 문서), 진행은 **읽기만**(만나 본 블록 · 열림 조건). 코인 · XP · 별 · 배지 없음
## (StageOutcomeService의 스튜디오 갈래가 보상 계산을 건너뛴다).
##
## 화면이 쓰는 차례: list_entries() → create()·open(id) → 판을 고침(doc.board) → touch() → … → problems() → playable_stage(PROVE) →
##   GameManager.play_studio_stage → 성공이면 이 서비스가 stage_evaluated를 듣고 풀이를 담음 → finish(look, place).
## 지금 고치는 문서는 하나(current). touch()는 1초 디바운스 저장 — Main이 매 프레임 poll(). flush()는 화면이 부르지 않는다(R-19): 다른 것을 열 때 ·
## 퍼즐로 갈 때 이 서비스가, 앱을 끌 때 App이 부른다. 화면만 떠나면 1초 안에 저장된다.

signal list_changed()
signal current_changed()                    # 풀이 · 상태가 바뀜(판을 고쳐 '만드는 중'으로 · 풀어서 풀이가 생김)

const MAX_DOCS: int = 50
const MAX_BYTES: int = 65536
const SAVE_DEBOUNCE_MS: int = 1000
const LOG_CATEGORY: StringName = &"save"

## 풀어 보기 = 만든 사람의 풀이를 남긴다 · 해 보기 = 최고 기록만
const PROVE: StringName = &"prove"
const PLAY: StringName = &"play"

## 고친 뒤 옛 풀이(revalidate 결과)
const KEPT: StringName = &"kept"
const NEEDS_SOLVE: StringName = &"needs_solve"
const NOTHING: StringName = &"none"

## problems()의 코드 — 화면 글은 `core.studio.problem.<코드>`
const NO_GOAL: StringName = &"no_goal"
const ALREADY_DONE: StringName = &"already_done"
const BROKEN: StringName = &"broken"        # 만들기 화면이 막지 못한 규칙 위반(있으면 스튜디오 결함 — WARN)

const _SOLUTION_CODES: Array[StringName] = [&"STAGE_NO_THREE_STAR_SOLUTION", &"STAGE_PROGRAM_INVALID", &"STAGE_GOALS_PRESATISFIED"]
const _BASE_PACK: StringName = &"base"

## 개발 잠금 무시(`--unlock-all`)
var allow_locked: bool = false

var current: StudioDoc = null
var play_mode: StringName = &""             # 퍼즐에서 하는 중인 것(PROVE · PLAY · 없으면 &"")
var better_solution: Dictionary = {}        # 완성한 스테이지를 더 짧게 푼 풀이(adopt_better로 별 기준을 바꾼다)
var last_result: StageResult = null

var _storage: SaveStoragePort = null
var _shelf: StudioShelfPort = null
var _save: SaveManager = null
var _worlds: WorldRegistry = null
var _stages: StageManager = null
var _blocks: BlockRegistry = null
var _mechanics: MechanicRegistry = null
var _clock: ClockPort = null
var _logger: BokoLog = null
var _rules: StageRules = null
var _runner: HeadlessRunner = null
var _enabled: bool = true
var _cache: Dictionary = {}                 # id → StudioDoc | null(읽을 수 없음)
var _due_msec: int = -1
var _save_failed: bool = false


func _init(storage: SaveStoragePort, shelf: StudioShelfPort, save: SaveManager, worlds: WorldRegistry, stages: StageManager, blocks: BlockRegistry,
		mechanics: MechanicRegistry, catalogs: CoreCatalogIndex, clock: ClockPort, logger: BokoLog, enabled: bool = true) -> void:
	_storage = storage
	_shelf = shelf
	_save = save
	_worlds = worlds
	_stages = stages
	_blocks = blocks
	_mechanics = mechanics
	_clock = clock
	_logger = logger
	_enabled = enabled and storage != null and shelf != null
	_rules = StageRules.new(mechanics, blocks, catalogs, CoreInfo.core_version())
	_runner = HeadlessRunner.new(blocks, mechanics)
	if _stages != null:
		_stages.stage_evaluated.connect(_on_stage_evaluated)


# ------------------------------------------------------------------------------------------------ 열림 · 만나 본 것

## 열렸나(U-ST-1): 첫 섬의 첫 미션을 끝냄 — 어느 섬인지는 등록 순서로 안다(module_id를 쓰지 않는다)
func is_unlocked() -> bool:
	if allow_locked:
		return true
	if _worlds == null or _save == null:
		return false
	for w: RegisteredWorld in _worlds.list_worlds():
		for m: MissionDefinition in _worlds.list_missions(w.module_id):
			return _save.get_progress_view().is_mission_completed(m.mission_id)
	return false


## 만나 본 블록(저장 ui_state.seen_blocks). 잠금 무시면 null = 전부
func seen_blocks() -> Variant:
	if allow_locked:
		return null
	var seen: Variant = _save.get_progress_view().get_ui_state().get("seen_blocks", []) if _save != null else []
	return Array(seen) if seen is Array or seen is PackedStringArray else []


func has_seen(block_id: StringName) -> bool:
	var seen: Variant = seen_blocks()
	return seen == null or (seen as Array).has(String(block_id))


## 묶음에서 쓸 수 있는 블록(만나 본 것). 비면 잠긴 묶음
func pack_blocks(pack: StringName) -> Array[StringName]:
	return StudioStageBuilder.pack_blocks(_blocks, pack, seen_blocks())


## 놓을 수 있나(U-ST-2 — `&"raise"` = 높이기 포함). 잠겼으면 false
func can_use_piece(piece: StringName) -> bool:
	return not StudioBoard.NEEDS_BLOCK.has(piece) or has_seen(StudioBoard.NEEDS_BLOCK[piece])


## 잠긴 묶음 · 물건을 어디서 만나나 → 그 블록이 처음 나오는 섬의 이름 키(없으면 "")
func meet_world_key(pack_or_piece: StringName) -> String:
	var want: Array[StringName] = []
	if StudioBoard.NEEDS_BLOCK.has(pack_or_piece):
		want.append(StudioBoard.NEEDS_BLOCK[pack_or_piece])
	else:
		want = StudioStageBuilder.pack_blocks(_blocks, pack_or_piece)
	if _worlds == null:
		return ""
	for w: RegisteredWorld in _worlds.list_worlds():
		for st: StageDefinition in _worlds.list_stages(w.module_id):
			for id: Variant in (st.palette.get("blocks", []) as Array):
				if want.has(StringName(String(id))):
					return w.manifest.display_name if w.manifest != null else ""
	return ""


# ------------------------------------------------------------------------------------------------ 목록

## 카드 목록(고친 때가 새것부터). 읽을 수 없는 파일은 끝에
func list_entries() -> Array[StudioEntry]:
	var out: Array[StudioEntry] = []
	if not _enabled:
		return out
	for id: String in _shelf.list_docs():
		var e := StudioEntry.new()
		e.studio_id = id
		var doc: StudioDoc = _peek(id)
		if doc != null:
			e.readable = true
			e.ready = doc.is_ready()
			e.title_key = doc.title_key()
			e.title_args = doc.title_args()
			e.best_stars = int(doc.best.get("stars", 0))
			e.updated_at = doc.updated_at
			e.stage = doc.stage_dict()
		out.append(e)
	out.sort_custom(func(a: StudioEntry, b: StudioEntry) -> bool:
		if a.readable != b.readable:
			return a.readable
		return a.studio_id < b.studio_id if a.updated_at == b.updated_at else a.updated_at > b.updated_at)
	return out


func count() -> int:
	return _shelf.list_docs().size() if _enabled else 0


func is_full() -> bool:
	return count() >= MAX_DOCS


## 새 판을 만들어 current로(파일은 첫 저장 때). 실패: &"studio_full" · &"studio_unavailable"
func create() -> Result:
	var no: Result = _cannot_add()
	if no != null:
		return no
	flush()
	var doc := StudioDoc.new()
	doc.studio_id = _shelf.make_id()
	doc.board = StudioBoard.new(_mechanics)
	doc.palette = StudioStageBuilder.palette_blocks(doc.board, _blocks, seen_blocks())
	_set_current(doc)
	return _write_now()


## 연다 → current. 풀이가 있으면 다시 돌려 본다(손으로 고친 파일 · 규칙이 바뀐 새 판). 실패: &"studio_unreadable"
func open(studio_id: String) -> Result:
	flush()
	var doc: StudioDoc = _peek(studio_id) if _enabled and StudioDoc.is_id(studio_id) else null
	if doc == null:
		return Result.failure_code(&"studio_unreadable", "studio stage cannot be read", "", {"studio_id": studio_id})
	_set_current(doc)
	if not doc.solution.is_empty() and not _verify(doc):
		_forget_solution(doc)
		touch()
	return Result.success(doc)


## 사본을 만든다(이름 · 풀이까지 같고 기록은 비움). value = 새 id
func duplicate_doc(studio_id: String) -> Result:
	var no: Result = _cannot_add()
	if no != null:
		return no
	flush()
	var src: StudioDoc = _peek(studio_id)
	if src == null:
		return Result.failure_code(&"studio_unreadable", "studio stage cannot be read", "", {"studio_id": studio_id})
	var d: Dictionary = JSON.parse_string(JSON.stringify(src.to_dict()))
	var id: String = _shelf.make_id()
	d["studio_id"] = id
	var doc: StudioDoc = StudioDoc.from_dict(d, id, _mechanics, _blocks)
	doc.best = {}
	doc.updated_at = _clock.unix_now()
	var err: Error = _write(doc)
	if err != OK:
		return Result.failure_code(&"studio_write_failed", "copy could not be written", "", {"error": err})
	list_changed.emit()
	return Result.success(id)


func remove(studio_id: String) -> Error:
	if not _enabled:
		return ERR_UNAVAILABLE
	if current != null and current.studio_id == studio_id:
		_due_msec = -1
		_set_current(null)
	var err: Error = _shelf.discard(StringName(studio_id))
	_cache.erase(studio_id)
	list_changed.emit()
	return err


## 방금 지운 것을 되살린다(5초 되돌리기 토스트)
func undo_remove(studio_id: String) -> Error:
	if not _enabled:
		return ERR_UNAVAILABLE
	var err: Error = _shelf.restore(StringName(studio_id))
	_cache.erase(studio_id)
	list_changed.emit()
	return err


# ------------------------------------------------------------------------------------------------ 고치기 · 저장

## 판(또는 묶음)을 고친 뒤 부른다: 팔레트를 다시 고르고, 옛 풀이를 다시 돌려 보고, 1초 뒤 저장한다. → KEPT · NEEDS_SOLVE(풀이가 사라짐) · NOTHING(풀이가 없었음)
func touch() -> StringName:
	if current == null:
		return NOTHING
	current.palette = StudioStageBuilder.palette_blocks(current.board, _blocks, seen_blocks())
	var had: bool = not current.solution.is_empty()
	var kept: bool = had and _verify(current)
	if had and not kept:
		_forget_solution(current)
	current.updated_at = _clock.unix_now()
	_due_msec = _clock.now_msec() + SAVE_DEBOUNCE_MS
	if had and not kept:
		current_changed.emit()
	if not had:
		return NOTHING
	return KEPT if kept else NEEDS_SOLVE


## 매 프레임(Main — SaveManager.poll과 같은 자리)
func poll() -> void:
	if _due_msec >= 0 and _clock.now_msec() >= _due_msec:
		flush()


## 기다리던 저장을 지금(다른 것을 열 때 · 퍼즐로 갈 때 · 앱을 끌 때)
func flush() -> Error:
	if _due_msec < 0 or current == null:
		_due_msec = -1
		return OK
	_due_msec = -1
	var r: Result = _write_now()
	return OK if r.ok else ERR_FILE_CANT_WRITE


## 마지막 저장이 실패했나(화면이 저장 실패 토스트를 띄운다)
func has_save_failed() -> bool:
	return _save_failed


## 다음 단계로 못 가게 하는 것(순서대로, 없으면 빈 목록): NO_GOAL · ALREADY_DONE · BROKEN
func problems(doc: StudioDoc = null) -> Array[StringName]:
	var d: StudioDoc = doc if doc != null else current
	var out: Array[StringName] = []
	if d == null:
		return out
	if StudioStageBuilder.goals_on(d.board).is_empty():
		out.append(NO_GOAL)
		return out
	var issues: Array[SchemaIssue] = []
	var stage: StageDefinition = StageDefinition.parse(d.stage_dict(), issues, StudioStageBuilder.NAMESPACE)
	if stage != null:
		issues.append_array(_rules.check(stage))
	for i: SchemaIssue in issues:
		if not i.is_error() or _SOLUTION_CODES.has(i.code):
			continue
		if not out.has(BROKEN):
			out.append(BROKEN)
			_warn("studio stage breaks a rule the editor should prevent", {"code": String(i.code), "path": i.json_path, "message": i.message})
	if out.is_empty() and _is_won_at_start(stage):
		out.append(ALREADY_DONE)
	return out


## 출발하자마자 성공인가. StageRules의 같은 검사(STAGE_GOALS_PRESATISFIED)는 다른 오류가 하나도 없을 때만 돌아서, 풀이가 없는 판에서는 건너뛴다 →
## 같은 계산(보드를 만들고 목표를 본다)을 여기서 한다
func _is_won_at_start(stage: StageDefinition) -> bool:
	var r: Result = BoardSimulation.from_stage(stage, _mechanics)
	if not r.ok or r.value == null:
		return false
	for g: GoalStatus in (r.value as BoardSimulation).evaluate_goals():
		if g == null or not g.satisfied:
			return false
	return true


# ------------------------------------------------------------------------------------------------ 풀어 보기 · 해 보기 · 완성

## 퍼즐로 열 스테이지(GameManager.play_studio_stage가 받는다). 문제가 있으면 null
func playable_stage(mode: StringName) -> StageDefinition:
	if current == null or not problems().is_empty() or (mode == PLAY and not current.is_ready()):
		return null
	flush()
	var issues: Array[SchemaIssue] = []
	var stage: StageDefinition = StageDefinition.parse(current.stage_dict(), issues, StudioStageBuilder.NAMESPACE)
	play_mode = mode
	better_solution = {}
	last_result = null
	return stage


## 이름을 골라 완성한다. 실패: &"studio_not_solved" · &"studio_bad_title"
func finish(look: StringName, place: StringName) -> Result:
	if current == null or current.solution.is_empty():
		return Result.failure_code(&"studio_not_solved", "the maker has not solved this stage yet")
	if not StudioWords.is_title(look, place):
		return Result.failure_code(&"studio_bad_title", "title words are not in the list")
	current.look = look
	current.place = place
	if not current.is_ready():
		current.status = StudioDoc.READY
		current.best = {"stars": 3, "blocks": current.solution["blocks"], "commands": current.solution["commands"]}
	return _write_now()


## 더 짧은 풀이를 새 별 기준으로(해 보기에서 기준보다 잘 풀었을 때 화면이 묻는다)
func adopt_better() -> Result:
	if current == null or better_solution.is_empty():
		return Result.failure_code(&"studio_not_solved", "there is no better solution")
	current.solution = better_solution
	better_solution = {}
	return _write_now()


func _on_stage_evaluated(result: StageResult, _grant: RewardGrant) -> void:
	var session: StageSession = _stages.get_session()
	if session == null or not session.is_studio or current == null or result == null:
		return
	last_result = result
	if not result.success or session.get_program() == null:
		return
	var mine: Dictionary = {"program": session.get_program().to_dict(), "blocks": result.blocks_used, "commands": result.commands_executed}
	if play_mode == PROVE:
		if current.solution.is_empty() or _shorter(mine, current.solution):
			current.solution = mine
			current_changed.emit()
	else:
		if current.best.is_empty() or result.stars > int(current.best["stars"]) \
				or (result.stars == int(current.best["stars"]) and _shorter(mine, current.best)):
			current.best = {"stars": result.stars, "blocks": result.blocks_used, "commands": result.commands_executed}
		if _shorter(mine, current.solution):
			better_solution = mine
	_write_now()


static func _shorter(a: Dictionary, b: Dictionary) -> bool:
	return int(a["blocks"]) < int(b["blocks"]) or (int(a["blocks"]) == int(b["blocks"]) and int(a["commands"]) < int(b["commands"]))


# ------------------------------------------------------------------------------------------------ 안쪽

func _cannot_add() -> Result:
	if not _enabled:
		return Result.failure_code(&"studio_unavailable", "studio storage is not available in this run")
	return Result.failure_code(&"studio_full", "studio is full", "", {"max": MAX_DOCS}) if is_full() else null


func _set_current(doc: StudioDoc) -> void:
	current = doc
	play_mode = &""
	better_solution = {}
	last_result = null
	current_changed.emit()


func _forget_solution(doc: StudioDoc) -> void:
	doc.solution = {}
	doc.status = StudioDoc.DRAFT
	doc.best = {}


## 저장된 풀이를 지금 판에서 다시 돌린다(약 3 ms). 성공하면 별 기준 수를 새로 센다
func _verify(doc: StudioDoc) -> bool:
	if not problems(doc).is_empty():
		return false
	var issues: Array[SchemaIssue] = []
	var stage: StageDefinition = StageDefinition.parse(doc.stage_dict(), issues, StudioStageBuilder.NAMESPACE)
	var parsed: Result = ProgramModel.from_dict(doc.solution["program"])
	if stage == null or not parsed.ok:
		return false
	var limits: ExecutionLimits = ExecutionLimits.core_defaults()
	if ProgramValidator.has_errors(ProgramValidator.new(_blocks).validate(parsed.value, ValidationContext.for_stage(stage, limits))):
		return false
	var report: RunReport = _runner.run(stage, parsed.value, limits)
	var result: StageResult = StageEvaluator.evaluate(stage, report, AttemptFacts.new())
	if result == null or not result.success:
		return false
	doc.solution["blocks"] = result.blocks_used
	doc.solution["commands"] = result.commands_executed
	return true


## 캐시 또는 파일에서(읽을 수 없으면 null — 까닭은 로그에)
func _peek(id: String) -> StudioDoc:
	if current != null and current.studio_id == id:
		return current
	if not _cache.has(id):
		_cache[id] = _read(id)
	return _cache[id]


func _read(id: String) -> StudioDoc:
	var why: String = ""
	for copy: SaveStoragePort.Copy in [SaveStoragePort.Copy.PRIMARY, SaveStoragePort.Copy.BACKUP]:
		var rr: StorageReadResult = _storage.read_text(StringName(id), copy)
		if rr.status != &"ok":
			why = String(rr.status)
			continue
		var bytes: PackedByteArray = rr.text.to_utf8_buffer()
		if bytes.size() > MAX_BYTES:
			why = "too_large"
			continue
		if not StrictJsonScanner.scan(bytes).is_empty():
			why = "not_strict_json"
			continue
		var j := JSON.new()
		if j.parse(rr.text) != OK or typeof(j.data) != TYPE_DICTIONARY:
			why = "not_json"
			continue
		var doc: StudioDoc = StudioDoc.from_dict(j.data, id, _mechanics, _blocks)
		if doc != null:
			return doc
		why = "not_a_studio_stage"
	_warn("studio stage could not be read", {"studio_id": id, "reason": why})
	return null


func _write_now() -> Result:
	if current == null:
		return Result.failure_code(&"studio_unavailable", "no stage is open")
	_due_msec = -1
	current.updated_at = _clock.unix_now()
	var err: Error = _write(current)
	list_changed.emit()
	if err != OK:
		return Result.failure_code(&"studio_write_failed", "studio stage could not be written", "", {"error": err})
	return Result.success(current)


func _write(doc: StudioDoc) -> Error:
	if not _enabled:
		return ERR_UNAVAILABLE
	var name_: StringName = StringName(doc.studio_id)
	var err: Error = _storage.write_text_atomic(name_, JSON.stringify(doc.to_dict(), "  "), _storage.get_fingerprint(name_))
	_save_failed = err != OK
	if err == OK:
		_cache[doc.studio_id] = doc
	else:
		_warn("studio stage could not be written", {"studio_id": doc.studio_id, "error": err})
	return err


func _warn(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.warn(LOG_CATEGORY, message, data)
