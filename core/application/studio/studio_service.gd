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
signal current_changed()                    # 풀이 · 상태가 바뀜(판을 고쳐 '만드는 중'으로 · 되돌려서 되살아남 · 풀어서 풀이가 생김)
signal way_known(answer: StringName)         # 이 판을 풀 길이 있나를 다 봤다(StudioSolver.YES · NO · UNKNOWN)

const MAX_DOCS: int = 50
const MAX_BYTES: int = 65536
const MAX_LISTED: int = 100                 # 목록이 한 번에 읽는 파일 수(손으로 수백 개를 넣어도 화면이 멈추지 않게)
const SAVE_DEBOUNCE_MS: int = 1000
const SAVE_MAX_WAIT_MS: int = 5000          # 쉬지 않고 고쳐도 이만큼에 한 번은 저장한다
const SAVE_RETRY_MS: int = 5000             # 쓰기가 실패하면 이만큼 뒤 다시
const LOG_CATEGORY: StringName = &"save"

## 풀어 보기 = 만든 사람의 풀이를 남긴다 · 해 보기 = 최고 기록만
const PROVE: StringName = &"prove"
const PLAY: StringName = &"play"

## 고친 뒤 옛 풀이(revalidate 결과)
const KEPT: StringName = &"kept"
const NEEDS_SOLVE: StringName = &"needs_solve"
const NOTHING: StringName = &"none"
const RESTORED: StringName = &"restored"    # 되돌렸더니 아까 풀이가 다시 통함 — 별과 이름이 되살아남

## problems()의 코드 — 화면 글은 `core.studio.problem.<코드>`
const NO_GOAL: StringName = &"no_goal"
const ALREADY_DONE: StringName = &"already_done"
## 풀 길이 없음이 확실할 때(StudioSolver.NO) — 짐작 가는 까닭 순서로 하나
const NO_LINK: StringName = &"no_link"      # 이어지지 않은 접힌 다리 · 스위치 문
const NO_KEY: StringName = &"no_key"        # 열쇠 문보다 열쇠가 적음
const NO_WAY: StringName = &"no_way"
const BROKEN: StringName = &"broken"        # 만들기 화면이 막지 못한 규칙 위반(있으면 스튜디오 결함 — WARN)

const _SOLUTION_CODES: Array[StringName] = [&"STAGE_NO_THREE_STAR_SOLUTION", &"STAGE_PROGRAM_INVALID", &"STAGE_GOALS_PRESATISFIED"]
## 풀 길 찾기: 한 틀에 볼 상태 수(약 5 ms) · 「풀어 보기」를 눌렀을 때 더 볼 수(약 0.2초)
const _LOOK_PER_POLL: int = 8
const _LOOK_ON_PRESS: int = 400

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
var _dirty_since: int = -1
var _unsaved: Dictionary = {}               # id → StudioDoc. 쓰기가 실패해 아직 디스크에 없는 고침 — 될 때까지 다시 쓴다
var _retry_msec: int = -1
var _untouched: bool = false                # 새로 만들고 아직 손대지 않음 — 파일이 없다(그냥 나가면 아무것도 남지 않는다)
var _solver: StudioSolver = null
var _play_session: StageSession = null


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
		_stages.stage_opened.connect(_on_stage_opened)                # 람다를 쓰지 않는다 — 신호가 쥔 람다가 이 서비스를 붙잡아 앱이 꺼질 때까지 남는다
		_stages.stage_closed.connect(_on_stage_closed)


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


## 만나 본 것 + 이 스테이지가 이미 쓰는 것 — 보호자가 진행을 지운 뒤 옛 스테이지를 고쳐도 그 풀이의 블록이 빠지지 않게
func _seen_for(doc: StudioDoc) -> Variant:
	var seen: Variant = seen_blocks()
	return seen if seen == null else (seen as Array) + Array(doc.palette)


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
	for id: String in _ids():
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
	return _all_ids().size() if _enabled else 0


## 선반에 있는 것 + 아직 쓰지 못한 것
func _all_ids() -> PackedStringArray:
	var ids: PackedStringArray = _shelf.list_docs()
	for id: String in _unsaved.keys():
		if not ids.has(id):
			ids.append(id)
	return ids


func _ids() -> PackedStringArray:
	var ids: PackedStringArray = _all_ids()
	if ids.size() > MAX_LISTED:
		_warn("too many studio files — only the first ones are listed", {"files": ids.size(), "listed": MAX_LISTED})
		ids = ids.slice(0, MAX_LISTED)
	return ids


func is_full() -> bool:
	return count() >= MAX_DOCS


## 새 판을 만들어 current로. 파일은 처음 고치거나 풀어 볼 때 생긴다(그냥 나가면 남지 않는다). 실패: &"studio_full" · &"studio_unavailable"
func create() -> Result:
	var no: Result = _cannot_add()
	if no != null:
		return no
	flush()
	var doc := StudioDoc.new()
	doc.studio_id = _shelf.make_id()
	doc.board = StudioBoard.new(_mechanics)
	doc.palette = StudioStageBuilder.palette_blocks(doc.board, _blocks, seen_blocks())
	doc.updated_at = _clock.unix_now()
	_set_current(doc)
	_untouched = true
	return Result.success(doc)


## 연다 → current. 풀이가 있으면 다시 돌려 본다(손으로 고친 파일 · 규칙이 바뀐 새 판). 실패: &"studio_unreadable"
func open(studio_id: String) -> Result:
	flush()
	var doc: StudioDoc = _peek(studio_id) if _enabled and StudioDoc.is_id(studio_id) else null
	if doc == null:
		return Result.failure_code(&"studio_unreadable", "studio stage cannot be read", "", {"studio_id": studio_id})
	_set_current(doc)
	if not doc.solution.is_empty():
		if _verify(doc):
			_remember_good(doc)
		else:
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
		_unsaved.erase(id)                                            # 못 만들었다고 알리므로 나중에 저절로 생기면 안 된다
		return Result.failure_code(&"studio_write_failed", "copy could not be written", "", {"error": err})
	list_changed.emit()
	return Result.success(id)


func remove(studio_id: String) -> Error:
	if not _enabled:
		return ERR_UNAVAILABLE
	if current != null and current.studio_id == studio_id:
		flush()                                                       # 방금 고친 것까지 버린 곳에 — 「되돌리기」가 마지막 모습을 돌려준다
		_set_current(null)
	_unsaved.erase(studio_id)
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

## 판(또는 묶음)을 고친 뒤 부른다: 팔레트를 다시 고르고, 옛 풀이를 다시 돌려 보고, 1초 뒤 저장한다. → KEPT · NEEDS_SOLVE(풀이가 사라짐) ·
## RESTORED(되돌려서 아까 풀이가 다시 통함) · NOTHING(풀이가 없었음)
func touch() -> StringName:
	if current == null:
		return NOTHING
	current.palette = StudioStageBuilder.palette_blocks(current.board, _blocks, _seen_for(current))
	var had: bool = not current.solution.is_empty()
	var kept: bool = had and _verify(current)
	if kept:
		_remember_good(current)
	elif had:
		_forget_solution(current)
	var back: bool = not kept and _bring_back(current)
	_untouched = false
	_solver = null
	current.updated_at = _clock.unix_now()
	var now: int = _clock.now_msec()
	if _due_msec < 0:
		_dirty_since = now
	_due_msec = mini(now + SAVE_DEBOUNCE_MS, _dirty_since + SAVE_MAX_WAIT_MS)
	if back != had and not kept:
		current_changed.emit()
	if back:
		return KEPT if had else RESTORED
	if not had:
		return NOTHING
	return KEPT if kept else NEEDS_SOLVE


## 매 프레임(Main — SaveManager.poll과 같은 자리)
func poll() -> void:
	var now: int = _clock.now_msec()
	if (_due_msec >= 0 and now >= _due_msec) or (not _unsaved.is_empty() and now >= _retry_msec):
		flush()
	_look(_LOOK_PER_POLL)


## 기다리던 저장과 실패했던 저장을 지금(다른 것을 열 때 · 퍼즐로 갈 때 · 앱을 끌 때). OK = 디스크에 다 있다
func flush() -> Error:
	var just_failed: String = ""
	if _due_msec >= 0 and current != null and not _write_now(false).ok:
		just_failed = current.studio_id
	_due_msec = -1
	var wrote: bool = false
	for doc: StudioDoc in _unsaved.values():
		if doc.studio_id != just_failed:
			wrote = _write(doc) == OK or wrote
	if wrote:
		list_changed.emit()
	return OK if _unsaved.is_empty() else ERR_FILE_CANT_WRITE


## (0.6.0 — ADR-0031) 놀이 친구를 바꾼다: 앞 친구의 판 · 목록 기억 · 풀이를 모두 버리고 그 친구의 선반으로. **부르기 전에 flush**(쓰지 못한 고침은 여기서 사라진다)
func use_profile(profile: StringName) -> void:
	_set_current(null)
	_due_msec = -1
	_unsaved.clear()
	_cache.clear()
	play_mode = &""
	last_result = null
	if _shelf != null:
		_shelf.set_profile(profile)
	list_changed.emit()


## 디스크에 없는 고침이 있나(화면이 저장 실패 토스트를 띄운다). 다시 쓰기가 되면 거짓으로 돌아간다
func has_save_failed() -> bool:
	return not _unsaved.is_empty()


## 다음 단계로 못 가게 하는 것(순서대로, 없으면 빈 목록): NO_GOAL · ALREADY_DONE · BROKEN · (풀 길이 없음이 확실해진 뒤) NO_LINK · NO_KEY · NO_WAY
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
	if out.is_empty() and d == current and way() == StudioSolver.NO:
		out.append(_why_no_way(d.board))
	return out


## 지금 판을 풀 길이 있나 — 풀이가 있으면 YES, 아직 보는 중이면 LOOKING(매 프레임 조금씩 — 다 보면 way_known)
func way() -> StringName:
	if current == null:
		return StudioSolver.UNKNOWN
	if not current.solution.is_empty():
		return StudioSolver.YES
	return _solver.answer if _solver != null else StudioSolver.LOOKING


func _look(states: int) -> void:
	if current == null or way() != StudioSolver.LOOKING:
		return
	if _solver == null:
		if StudioStageBuilder.goals_on(current.board).is_empty():
			return
		var issues: Array[SchemaIssue] = []
		var d: Dictionary = current.stage_dict()
		d["entities"] = (d["entities"] as Array).filter(func(e: Dictionary) -> bool: return String(e["type"]) != "coin")   # 코인은 길을 바꾸지 않는다
		_solver = StudioSolver.new(StageDefinition.parse(d, issues, StudioStageBuilder.NAMESPACE), current.palette, _mechanics)
	if _solver.step(states) != StudioSolver.LOOKING:
		way_known.emit(_solver.answer)


## 풀 길이 없을 때 짐작 가는 까닭 하나
func _why_no_way(board: StudioBoard) -> StringName:
	var linked: Dictionary = {}
	for c: Vector2i in board.entity_cells():
		for to: Vector2i in board.links_of(c):
			linked[to] = true
	var key_doors: int = 0
	for c2: Vector2i in board.entity_cells():
		var e: Dictionary = board.entity_at(c2)
		var by_key: bool = String((e["params"] as Dictionary).get("requires_item", "")) == "key"
		key_doors += int(by_key)
		if not linked.has(c2) and ((String(e["type"]) == "bridge" and String(e["state"]) == "retracted") or (String(e["type"]) == "door" and not by_key)):
			return NO_LINK
	return NO_KEY if key_doors > board.count_of(&"key") else NO_WAY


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
	_look(_LOOK_ON_PRESS)
	if current == null or not problems().is_empty() or (mode == PLAY and not current.is_ready()):
		return null
	if _untouched:
		_write_now(false)
	flush()
	var issues: Array[SchemaIssue] = []
	var stage: StageDefinition = StageDefinition.parse(current.stage_dict(), issues, StudioStageBuilder.NAMESPACE)
	stage.starter_program = StudioStageBuilder.trim_program(current.work, current.palette)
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
	if _play_session != null and not _play_session.is_closed():      # 열려 있는 퍼즐도 새 기준으로 별을 준다(「다시 하기」)
		var issues: Array[SchemaIssue] = []
		_play_session.stage = StageDefinition.parse(current.stage_dict(), issues, StudioStageBuilder.NAMESPACE)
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
		better_solution = mine if _shorter(mine, current.solution) else {}      # 이번 판의 이야기만 — 아까 더 짧았던 것이 남아 엉뚱하게 권하지 않게
	_write_now(play_mode == PROVE)


func _on_stage_opened(session: StageSession) -> void:
	_play_session = session if session.is_studio else null


## 퍼즐을 떠남 — 하던 블록을 남긴다(다시 풀어 볼 때 그대로 놓인다)
func _on_stage_closed(stage_id: StringName, _reason: StringName) -> void:
	var session: StageSession = _play_session
	_play_session = null
	if session == null or current == null or session.stage == null or session.stage.stage_id != stage_id \
			or String(stage_id) != "%s.%s" % [StudioStageBuilder.NAMESPACE, current.studio_id]:
		return
	var program: ProgramModel = session.get_program()
	var now: Dictionary = program.to_dict() if program != null and program.node_count() > 0 else {}
	if now != current.work:
		current.work = now
		_write_now(false)


static func _shorter(a: Dictionary, b: Dictionary) -> bool:
	return int(a["blocks"]) < int(b["blocks"]) or (int(a["blocks"]) == int(b["blocks"]) and int(a["commands"]) < int(b["commands"]))


# ------------------------------------------------------------------------------------------------ 안쪽

func _cannot_add() -> Result:
	if not _enabled:
		return Result.failure_code(&"studio_unavailable", "studio storage is not available in this run")
	return Result.failure_code(&"studio_full", "studio is full", "", {"max": MAX_DOCS}) if is_full() else null


func _set_current(doc: StudioDoc) -> void:
	current = doc
	_untouched = false
	_solver = null
	play_mode = &""
	better_solution = {}
	last_result = null
	current_changed.emit()


func _remember_good(doc: StudioDoc) -> void:
	doc.last_good = {"solution": doc.solution.duplicate(true), "status": doc.status, "best": doc.best.duplicate()}


## 마지막으로 통한 풀이가 지금 판에서 다시 통하면 상태 · 최고 기록까지 되살린다(한 번 잘못 누르고 되돌린 아이가 별을 잃지 않게)
func _bring_back(doc: StudioDoc) -> bool:
	if doc.last_good.is_empty():
		return false
	doc.solution = (doc.last_good["solution"] as Dictionary).duplicate(true)
	if not _verify(doc):
		doc.solution = {}
		return false
	doc.status = doc.last_good["status"]
	doc.best = (doc.last_good["best"] as Dictionary).duplicate()
	return true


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
	if _unsaved.has(id):
		return _unsaved[id]
	if not _cache.has(id):
		_cache[id] = _read(id)
	return _cache[id]


## 사본을 차례로: 원본 → 쓰다 만 새것(TEMP — 이름을 바꾸는 사이에 꺼짐) → 바로 앞 것. 진행 저장과 같은 차례(ADR-0007)
func _read(id: String) -> StudioDoc:
	var why: String = ""
	for copy: SaveStoragePort.Copy in [SaveStoragePort.Copy.PRIMARY, SaveStoragePort.Copy.TEMP, SaveStoragePort.Copy.BACKUP]:
		var rr: StorageReadResult = _storage.read_text(StringName(id), copy)
		if rr.status != &"ok":
			why = String(rr.status) if why.is_empty() else why
			continue
		var got: Variant = _parse(rr.text, id)
		if got is StudioDoc:
			return got
		why = String(got)
	_warn("studio stage could not be read", {"studio_id": id, "reason": why})
	return null


## 글 → 문서(안 되면 까닭 글자). 빠른 검사부터 — 스튜디오 파일이 아닌 것에 느린 글자 검사(StrictJsonScanner)를 쓰지 않는다
func _parse(text: String, id: String) -> Variant:
	var bytes: PackedByteArray = text.to_utf8_buffer()
	if bytes.size() > MAX_BYTES:
		return "too_large"
	var j := JSON.new()
	if j.parse(text) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return "not_json"
	if not StudioDoc.has_head(j.data, id):
		return "not_a_studio_stage"
	if not StrictJsonScanner.scan(bytes).is_empty():
		return "not_strict_json"
	var doc: StudioDoc = StudioDoc.from_dict(j.data, id, _mechanics, _blocks)
	return doc if doc != null else "not_a_studio_stage"


## edited = 아이가 만들거나 고친 것(목록 맨 앞으로). 해 보기의 기록 · 하던 블록은 차례를 바꾸지 않는다
func _write_now(edited: bool = true) -> Result:
	if current == null:
		return Result.failure_code(&"studio_unavailable", "no stage is open")
	_due_msec = -1
	_untouched = false
	if not current.solution.is_empty():
		_remember_good(current)
	if edited:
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
	var err: Error = _storage.write_text_atomic(name_, _text_of(doc), _storage.get_fingerprint(name_))
	if err == OK:
		_cache[doc.studio_id] = doc
		_unsaved.erase(doc.studio_id)
	else:
		if not _unsaved.has(doc.studio_id):
			_warn("studio stage could not be written — will try again", {"studio_id": doc.studio_id, "error": err})
		_unsaved[doc.studio_id] = doc
		_retry_msec = _clock.now_msec() + SAVE_RETRY_MS
	return err


## 읽을 때의 한도(MAX_BYTES)를 넘지 않게: 보기 좋은 꼴 → 한 줄 꼴 → 하던 블록을 뺀 한 줄 꼴
func _text_of(doc: StudioDoc) -> String:
	var d: Dictionary = doc.to_dict()
	var text: String = JSON.stringify(d, "  ")
	if text.to_utf8_buffer().size() > MAX_BYTES:
		text = JSON.stringify(d)
	if text.to_utf8_buffer().size() > MAX_BYTES:
		d["work"] = null
		text = JSON.stringify(d)
	return text


func _warn(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.warn(LOG_CATEGORY, message, data)
