class_name BoardSimulation
extends ProgramWorldPort
## ProgramWorldPort 실구현(D-005, CODING_ENGINE §8 — P3-B). 메커닉 18종·전역 틱·구름 발판·무한 반복 열쇠 `state_key()`.
## 판정 순서·이벤트 순서의 정본 = CODING_ENGINE §8.2~§8.9(SIM-G1~G6·SIM-TK·M1~M6·J1~J6·SIM-I1·SIM-E1), 형식 = DATA_MODEL §6·§10.
## 동기·결정적(시간·난수·I/O 없음). 엔티티 순회 = 스테이지 entities 배열 순서, 스위치 신호 = links 순서, goal_progress = 목표 순서(§8.9).
##
## 상태 = BoardSnapshot(DATA_MODEL §10.5)과 **같은 모양**으로 들고 있다: `_actor`·`_entities`·`_tick` ↔ to_dict 키 actor·entities·tick.
## snapshot()은 그 사본, state_key() = snapshot().state_key(L)(VM-E2a — 따로 만든 직렬화 없음, 같은 상태 세대면 그 문자열을 다시 씀 —
## C6-5). 구름 발판의 state는 틱에서 계산해
## 넣고(TP-2), restore()는 틱을 되돌린 뒤 다시 계산한다.
## VM-E2b — 인스턴스 변수 분류: ① 스냅숏 필드 = 이름에서 `_`를 뗀 것이 BoardSnapshot.to_dict() 키 ② IMMUTABLE_FIELDS
## ③ DERIVED_CACHE_FIELDS ④ MONOTONIC_FIELDS. 어디에도 없는 변수가 생기면 SIM-T53이 실패한다(새 상태를 열쇠에 넣을지 결정을 강제).
##
## from_stage 없이 `BoardSimulation.new()`로 만든 것 = 빈 보드(P1 StageManager 골격·포트 계약 시험): state_key "" · 목표 없음 ·
## 감지 = 보드 밖(edge) · 명령 = internal_error.

const ACTOR_ID: String = "boko"
## npc_spoke — 전달을 받았거나 이미 받은 NPC의 고마움 말(CODING_ENGINE §8.5)
const NPC_THANKS_KEY: String = "core.dialog.npc_thanks"

## ② 불변(스테이지 데이터·메커닉 정의·구름 파라미터·L) — 이름 → 사유
const IMMUTABLE_FIELDS: Dictionary = {
	"_loaded": "from_stage로 만들었는가(빈 보드 = false)",
	"_mechanics": "메커닉 정의 표(MechanicRegistry — 부팅 때 얼림)",
	"_size": "board.size",
	"_tiles": "칸 순번 → tile id(타일은 바뀌지 않는다 — DATA_MODEL §10.5)",
	"_heights": "칸 순번 → 높이",
	"_tile_props": "tile id → MechanicProps(기본값 채움)",
	"_ent_defs": "엔티티 순번 → MechanicDefinition",
	"_ent_params": "엔티티 순번 → 배치 params(메커닉 기본값 위에 덮어씀)",
	"_cycle_params": "엔티티 순번 → 구름 발판 파라미터 {period, solid_ticks, phase}(cycle 없으면 {})",
	"_ent_start_states": "엔티티 순번 → 스테이지 시작 상태(배치 state 또는 메커닉 기본 — 실패 원인 문장: 이번 실행이 바꾼 상태인가, P5-I0)",
	"_cell_entity": "칸 → 엔티티 순번(v1 칸당 1개, 엔티티는 움직이지 않는다)",
	"_entity_index": "엔티티 id → 순번",
	"_goals": "goals.list 원본",
	"_goal_cells": "reach 목표 칸(sense_goal on_goal)",
	"_goal_tile_cells": "sense_goal 타일 칸(칸 없는 reach의 목표 — 거리 n, Q6 N-B14)",
	"_goal_name_args": "목표 순번 → goals_not_met 문장의 종류 인수(item·npc = 메커닉 id — R-β ⑤)",
	"_fuel_rule": "resource_rules.fuel(없으면 {})",
	"_cycle_lcm": "L = 구름 발판 period의 최소공배수(TP-7)",
}
## ③ 파생 캐시(①+②에서 다시 계산 — restore가 다시 만든다)
const DERIVED_CACHE_FIELDS: Dictionary = {
	"_goal_cache": "evaluate_goals() 결과 — goal_progress 변화 감지용(SIM-G3), 명령마다·restore 때 다시 계산",
	"_key_cache": "state_key() 마지막 결과 문자열(C6-5 — 같은 상태 세대·같은 L이면 같은 직렬화를 다시 쓴다)",
	"_key_cache_gen": "_key_cache를 만든 상태 세대(−1 = 없음)",
	"_key_cache_lcm": "_key_cache를 만든 L",
}
## ④ 앞으로의 동작에 영향이 없는 단조 계수
const MONOTONIC_FIELDS: Dictionary = {
	"_event_seq": "SimulationEvent.seq — 동작에 영향 없음, restore가 0으로(실행 시작 지점)",
	"_state_gen": "상태 세대(C6-5) — ① 스냅숏 필드를 바꿀 수 있는 모든 길(apply_command·restore·불러오기)에서 +1, 줄지 않는다(동작에 영향 없음)",
}


## 명령 하나를 처리하는 동안의 작업 묶음(필드가 아니다 — 지역 값)
class CommandWork:
	extends RefCounted
	var cmd: Command
	var outcome: CommandOutcome = CommandOutcome.new()

	func _init(p_cmd: Command) -> void:
		cmd = p_cmd

	func failed() -> bool:
		return outcome.status == &"failed"


# ① 스냅숏 필드(DATA_MODEL §10.5 — 메모리 꼴은 BoardSnapshot 주석과 같다)
var _actor: Dictionary = {}       # cell: Vector2i, h: int, facing: String, inventory: {item: int}, resources: {res: int}
var _entities: Array = []         # [{id, type, cell: Vector2i, state: String, collected: bool, received: [item]}]
var _tick: int = 0
# ② 불변
var _loaded: bool = false
var _mechanics: MechanicRegistry = null
var _size: Vector2i = Vector2i.ZERO
var _tiles: Array[StringName] = []
var _heights: PackedInt32Array = PackedInt32Array()
var _tile_props: Dictionary = {}
var _ent_defs: Array[MechanicDefinition] = []
var _ent_params: Array[Dictionary] = []
var _cycle_params: Array[Dictionary] = []
var _ent_start_states: Array[String] = []
var _cell_entity: Dictionary = {}
var _entity_index: Dictionary = {}
var _goals: Array[Dictionary] = []
var _goal_cells: Array[Vector2i] = []
var _goal_tile_cells: Array[Vector2i] = []
var _goal_name_args: Array[Dictionary] = []
var _fuel_rule: Dictionary = {}
var _cycle_lcm: int = 1
# ③ 파생 캐시
var _goal_cache: Array[GoalStatus] = []
var _key_cache: String = ""
var _key_cache_gen: int = -1
var _key_cache_lcm: int = 0
# ④ 단조 계수
var _event_seq: int = 0
var _state_gen: int = 0


## 스테이지 정의(board·entities·actor·goals·resource_rules) + 메커닉 표 → 시뮬레이션(틱 0). ok → value = BoardSimulation.
## 실패 코드는 모듈 검증기와 같은 이름(MODULE_SYSTEM §3) — 시뮬레이션이 돌 수 없는 꼴만 본다(나머지 내용 규칙은 검증기 G7).
static func from_stage(stage: StageDefinition, mechanics: MechanicRegistry) -> Result:
	if stage == null:
		return Result.failure_code(&"STAGE_BAD_VALUE", "stage is null")
	if mechanics == null:
		return Result.failure_code(&"STAGE_UNKNOWN_MECHANIC", "mechanic registry is null")
	var sim := BoardSimulation.new()
	var r: Result = sim._load(stage.to_dict(), mechanics, TimedPlatformRule.cycle_lcm(stage))
	if not r.ok:
		return r
	return Result.success(sim)


# --- ProgramWorldPort -------------------------------------------------------------------------------------------------

## CODING_ENGINE §8.3. 감지는 틱을 올리지 않는다. blocked = 앞 칸을 tick + 1에서, item·goal = 선 칸을 현재 tick에서(TP-5)
func sense(sensor: StringName) -> SenseResult:
	var r := SenseResult.new()
	r.sensor = sensor
	if not _loaded:
		r.value = true
		r.reason = &"edge"
		return r
	match sensor:
		&"blocked":
			_sense_blocked(r)
		&"item":
			_sense_item(r)
		&"goal":
			_sense_goal(r)
		_:
			r.reason = &"unknown_sensor"
	return r


## 단위 명령 1개(CODING_ENGINE §8.2 SIM-G1 → SIM-TK → §8.4·§8.5 → SIM-G3). 모든 명령은 이벤트를 1개 이상 만든다(§8.8)
func apply_command(command: Command) -> CommandOutcome:
	if not _loaded or command == null:
		var bad := CommandOutcome.new()
		bad.status = &"failed"
		bad.failure = FailureInfo.make(FailureCodes.INTERNAL_ERROR, command.node_id if command != null else "")
		bad.failure.details = "BoardSimulation has no stage" if not _loaded else "command is null"
		return bad
	var w := CommandWork.new(command)
	_state_gen += 1                                                  # C6-5 — 명령은 언제나 상태를 바꾼다(틱부터)
	_tick += 1                                                       # SIM-G1 틱 넘김 먼저
	_tick_cycles(w)                                                  # SIM-TK ①
	if not _vanish_check(w):                                         # SIM-TK ②
		match command.command:
			&"move":
				_do_move(w, String(command.args.get("direction", "forward")) == "backward")
			&"jump":
				_do_jump(w)
			&"turn":
				_do_turn(w, String(command.args.get("turn", "right")))
			&"wait":
				_event(w, SimulationEventTypes.ACTOR_WAITED, {"ticks": 1})
			&"interact":
				_do_interact(w)
			_:
				w.outcome.status = &"failed"
				w.outcome.failure = _info(w, FailureCodes.INTERNAL_ERROR, null)
				w.outcome.failure.details = "unknown command " + String(command.command)
	_finish_goals(w)                                                 # SIM-G3(실패한 명령은 이벤트 없이 캐시만 — SIM-G4)
	return w.outcome


## CODING_ENGINE §8.7 — 목표 순서대로
func evaluate_goals() -> Array[GoalStatus]:
	var out: Array[GoalStatus] = []
	if not _loaded:
		return out
	for gi: int in range(_goals.size()):
		out.append(_goal_status(gi))
	return out


func snapshot() -> BoardSnapshot:
	var s := BoardSnapshot.new()
	if not _loaded:
		return s
	s.actor = _actor.duplicate(true)
	s.entities = _entities.duplicate(true)
	s.tick = _tick
	return s


## 변하는 것 전부를 되돌린다. 구름 발판 state는 저장 값이 아니라 스냅숏 tick에서 다시 계산(DATA_MODEL §10.5).
## 이벤트 순번은 0으로(④ — 실행 시작 지점), 목표 캐시는 다시 계산(③).
func restore(p_snapshot: BoardSnapshot) -> void:
	if p_snapshot == null or not _loaded:
		return
	_state_gen += 1                                                  # C6-5
	_actor = p_snapshot.actor.duplicate(true)
	var c: Variant = MsgCodec.cell_from_json(_actor.get("cell", null))
	if c != null:
		_actor["cell"] = c
	_entities = p_snapshot.entities.duplicate(true)
	for e: Variant in _entities:
		var ec: Variant = MsgCodec.cell_from_json((e as Dictionary).get("cell", null))
		if ec != null:
			(e as Dictionary)["cell"] = ec
	_tick = p_snapshot.tick
	for i: int in range(mini(_entities.size(), _ent_defs.size())):
		if _ent_defs[i].cycle != null:
			(_entities[i] as Dictionary)["state"] = _cycle_state(i, _tick)
	_event_seq = 0
	_goal_cache = evaluate_goals()


## 무한 반복 열쇠의 보드 부분(TP-7, VM-E2a) = snapshot().to_dict()에서 tick만 tick mod L로 바꾼 정규 직렬화.
## C6-5: 같은 상태 세대·같은 L이면 지난번 직렬화 문자열을 그대로 돌려준다(새 직렬화가 아니라 같은 직렬화의 재사용 — AR3-020).
## 명령 없는 반복(보드가 안 바뀜)에서는 반복 머리마다의 스냅숏 깊은 복사 + 정규 JSON이 0번이 된다(REVIEW M1).
func state_key() -> String:
	if not _loaded:
		return ""
	if _key_cache_gen == _state_gen and _key_cache_lcm == _cycle_lcm:
		return _key_cache
	_key_cache = snapshot().state_key(_cycle_lcm)
	_key_cache_gen = _state_gen
	_key_cache_lcm = _cycle_lcm
	return _key_cache


# --- 조회 보조(정본에 없는 더하기 — 화면·시험용) ---------------------------------------------------------------------

func get_tick() -> int:
	return _tick


func get_cycle_lcm() -> int:
	return _cycle_lcm


func is_loaded() -> bool:
	return _loaded


# --- 불러오기 --------------------------------------------------------------------------------------------------------

func _load(d: Dictionary, mechanics: MechanicRegistry, cycle_lcm: int) -> Result:
	_mechanics = mechanics
	_cycle_lcm = maxi(1, cycle_lcm)
	var r: Result = _load_board(d.get("board", null))
	if not r.ok:
		return r
	r = _load_entities(d.get("entities", []))
	if not r.ok:
		return r
	r = _load_actor(d.get("actor", null))
	if not r.ok:
		return r
	r = _load_rules(d)
	if not r.ok:
		return r
	_tick = 0
	_event_seq = 0
	_state_gen += 1                                                  # C6-5
	_loaded = true
	_goal_cache = evaluate_goals()
	return Result.success(self)


func _load_board(bv: Variant) -> Result:
	if typeof(bv) != TYPE_DICTIONARY:
		return _bad(&"STAGE_BOARD_SHAPE", "board must be an object", "$.board")
	var b: Dictionary = bv
	var sz: Variant = b.get("size", null)
	if typeof(sz) != TYPE_ARRAY or (sz as Array).size() != 2 or not Ids.is_json_int(sz[0]) or not Ids.is_json_int(sz[1]):
		return _bad(&"STAGE_BOARD_SHAPE", "board.size must be [w, d]", "$.board.size")
	_size = Vector2i(Ids.to_json_int(sz[0]), Ids.to_json_int(sz[1]))
	if _size.x < 1 or _size.y < 1 or _size.x > 16 or _size.y > 16:
		return _bad(&"STAGE_BOARD_SHAPE", "board.size must be 1..16", "$.board.size")
	var rows: Variant = b.get("tiles", null)
	if typeof(rows) != TYPE_ARRAY or (rows as Array).size() != _size.y:
		return _bad(&"STAGE_BOARD_SHAPE", "board.tiles must have d rows", "$.board.tiles")
	var legend: Dictionary = _mechanics.get_default_legend()
	var lv: Variant = b.get("legend", {})
	if typeof(lv) == TYPE_DICTIONARY:
		legend.merge(lv, true)
	var hv: Variant = b.get("heights", null)
	var hrows: Array = hv if typeof(hv) == TYPE_ARRAY else []
	if hv != null and (typeof(hv) != TYPE_ARRAY or hrows.size() != _size.y):
		return _bad(&"STAGE_BOARD_SHAPE", "board.heights must have d rows", "$.board.heights")
	_tiles.clear()
	_heights.clear()
	for z: int in range(_size.y):
		var line: Variant = (rows as Array)[z]
		if typeof(line) != TYPE_STRING or String(line).length() != _size.x:
			return _bad(&"STAGE_BOARD_SHAPE", "board.tiles row must have w characters", "$.board.tiles[%d]" % z)
		var hline: String = ""
		if not hrows.is_empty():
			if typeof(hrows[z]) != TYPE_STRING or String(hrows[z]).length() != _size.x:
				return _bad(&"STAGE_BOARD_SHAPE", "board.heights row must have w digits", "$.board.heights[%d]" % z)
			hline = hrows[z]
		for x: int in range(_size.x):
			var ch: String = String(line)[x]
			if not legend.has(ch):
				return _bad(&"STAGE_UNKNOWN_LEGEND_CHAR", "unknown legend character " + ch, "$.board.tiles[%d]" % z)
			var tid := StringName(String(legend[ch]))
			var tdef: MechanicDefinition = _mechanics.get_mechanic(tid)
			if tdef == null or tdef.kind != &"tile":
				return _bad(&"STAGE_UNKNOWN_MECHANIC", "unknown tile mechanic " + String(tid), "$.board.legend")
			if not _tile_props.has(tid):
				var props: Dictionary = MechanicDefinition.PROP_DEFAULTS.duplicate()
				props.merge(tdef.properties, true)
				_tile_props[tid] = props
			_tiles.append(tid)
			var hgt: int = 0
			if not hline.is_empty():
				var hc: String = hline[x]
				if not hc.is_valid_int():
					return _bad(&"STAGE_BOARD_SHAPE", "board.heights must be digits", "$.board.heights[%d]" % z)
				hgt = hc.to_int()
			_heights.append(hgt)
	return Result.success()


func _load_entities(ev: Variant) -> Result:
	if typeof(ev) != TYPE_ARRAY:
		return _bad(&"STAGE_BAD_VALUE", "entities must be an array", "$.entities")
	for i: int in range((ev as Array).size()):
		var at: String = "$.entities[%d]" % i
		var item: Variant = (ev as Array)[i]
		if typeof(item) != TYPE_DICTIONARY:
			return _bad(&"STAGE_BAD_VALUE", "entity must be an object", at)
		var e: Dictionary = item
		var eid: String = String(e.get("id", ""))
		if not Ids.is_entity_id(eid) or eid == ACTOR_ID or _entity_index.has(eid):
			return _bad(&"STAGE_BAD_VALUE", "entity id must be a unique entity id", at + ".id")
		var def: MechanicDefinition = _mechanics.get_mechanic(StringName(String(e.get("type", ""))))
		if def == null or def.kind != &"entity":
			return _bad(&"STAGE_UNKNOWN_MECHANIC", "unknown entity mechanic " + String(e.get("type", "")), at + ".type")
		var cv: Variant = MsgCodec.cell_from_json(e.get("cell", null))
		if cv == null or not GridMath.in_bounds(cv, _size):
			return _bad(&"STAGE_CELL_OUT_OF_BOARD", "entity cell must be on the board", at + ".cell")
		var cell: Vector2i = cv
		if _cell_entity.has(cell):
			return _bad(&"STAGE_CELL_OCCUPIED", "one entity per cell (U-DM-05)", at + ".cell")
		if not def.allowed_tiles.has(_tile(cell)):
			return _bad(&"STAGE_ENTITY_TILE_NOT_ALLOWED", "%s cannot stand on %s" % [def.mechanic_id, _tile(cell)], at + ".cell")
		var params: Dictionary = def.param_defaults()
		var pv: Variant = e.get("params", {})
		if typeof(pv) != TYPE_DICTIONARY:
			return _bad(&"STAGE_BAD_ENTITY_PARAM", "params must be an object", at + ".params")
		for pk: Variant in (pv as Dictionary).keys():
			if not def.has_param(String(pk)):
				return _bad(&"STAGE_BAD_ENTITY_PARAM", "unknown param " + String(pk), at + ".params")
			params[String(pk)] = MsgCodec.from_json_value((pv as Dictionary)[pk])
		var state: String = String(def.default_state)
		var cyc: Dictionary = {}
		if def.cycle != null:
			if e.has("state"):
				return _bad(&"STAGE_BAD_ENTITY_STATE", "a cycle entity state is computed from the tick (TP-6)", at + ".state")
			cyc = def.cycle.rule_params(params)
		elif e.has("state"):
			state = String(e["state"])
			if not def.states.has(StringName(state)):
				return _bad(&"STAGE_BAD_ENTITY_STATE", "unknown state " + state, at + ".state")
		_entity_index[eid] = _entities.size()
		_cell_entity[cell] = _entities.size()
		_ent_defs.append(def)
		_ent_params.append(params)
		_cycle_params.append(cyc)
		_entities.append({"id": eid, "type": String(def.mechanic_id), "cell": cell, "state": state, "collected": false,
				"received": []})
	for i: int in range(_entities.size()):
		if _ent_defs[i].cycle != null:
			(_entities[i] as Dictionary)["state"] = _cycle_state(i, 0)
		_ent_start_states.append(String((_entities[i] as Dictionary)["state"]))
		if _ent_defs[i].link != null and bool((_ent_defs[i].link as Dictionary).get("emits_links", false)):
			var links: Variant = _ent_params[i].get("links", [])
			if typeof(links) != TYPE_ARRAY:
				return _bad(&"STAGE_BAD_LINK", "links must be an array", "$.entities[%d].params.links" % i)
			for target: Variant in (links as Array):
				var ti: int = int(_entity_index.get(String(target), -1))
				if ti < 0 or _ent_defs[ti].link == null or not bool((_ent_defs[ti].link as Dictionary).get("accepts_links", false)):
					return _bad(&"STAGE_BAD_LINK", "link target %s does not accept links" % str(target),
							"$.entities[%d].params.links" % i)
	return Result.success()


func _load_actor(av: Variant) -> Result:
	if typeof(av) != TYPE_DICTIONARY or typeof((av as Dictionary).get("start", null)) != TYPE_DICTIONARY:
		return _bad(&"STAGE_ACTOR_START_INVALID", "actor.start must be an object", "$.actor.start")
	var a: Dictionary = av
	var start: Dictionary = a["start"]
	var cv: Variant = MsgCodec.cell_from_json(start.get("cell", null))
	var facing: String = String(start.get("facing", ""))
	if cv == null or not GridMath.in_bounds(cv, _size) or not Dir.is_code(facing):
		return _bad(&"STAGE_ACTOR_START_INVALID", "actor start must be a board cell and a direction", "$.actor.start")
	var cell: Vector2i = cv
	var p: Dictionary = _props(cell, 0)
	if not bool(p["passable"]) or String(p["hazard"]) != "none":
		return _bad(&"STAGE_ACTOR_START_INVALID", "actor start must be passable without hazard at tick 0", "$.actor.start")
	var inv: Dictionary = {}
	var iv: Variant = a.get("inventory", {})
	if typeof(iv) == TYPE_DICTIONARY:
		for k: Variant in (iv as Dictionary).keys():
			var n: int = Ids.to_json_int((iv as Dictionary)[k], 0)
			if n > 0:
				inv[String(k)] = n
	var res: Dictionary = {}
	var rv: Variant = a.get("resources", {})
	if typeof(rv) == TYPE_DICTIONARY:
		for k: Variant in (rv as Dictionary).keys():
			res[String(k)] = Ids.to_json_int((rv as Dictionary)[k], 0)
	_actor = {"cell": cell, "h": _height(cell), "facing": facing, "inventory": inv, "resources": res}
	return Result.success()


func _load_rules(d: Dictionary) -> Result:
	var gv: Variant = d.get("goals", {})
	var lst: Variant = (gv as Dictionary).get("list", []) if typeof(gv) == TYPE_DICTIONARY else []
	if typeof(lst) != TYPE_ARRAY:
		return _bad(&"STAGE_GOAL_INVALID", "goals.list must be an array", "$.goals.list")
	for i: int in range((lst as Array).size()):
		var g: Variant = (lst as Array)[i]
		if typeof(g) != TYPE_DICTIONARY or not StageEvaluator.KNOWN_GOAL_TYPES.has(StringName(String((g as Dictionary).get("type", "")))):
			return _bad(&"STAGE_GOAL_INVALID", "unknown goal type", "$.goals.list[%d]" % i)
		var goal: Dictionary = MsgCodec.from_json_value(g)
		if goal.get("type", "") == "reach" and goal.get("cell", null) != null:
			var gc: Variant = MsgCodec.cell_from_json(goal["cell"])
			if gc == null:
				return _bad(&"STAGE_GOAL_INVALID", "reach.cell must be a cell", "$.goals.list[%d].cell" % i)
			goal["cell"] = gc
			_goal_cells.append(gc)
		_goals.append(goal)
		_goal_name_args.append(_name_args_of(goal))
	for z: int in range(_size.y):                                    # 칸 없는 reach의 목표 = sense_goal 타일(§8.7)
		for x: int in range(_size.x):
			var c := Vector2i(x, z)
			if bool((_tile_props[_tile(c)] as Dictionary)["sense_goal"]):
				_goal_tile_cells.append(c)
	var rr: Variant = d.get("resource_rules", null)
	if typeof(rr) == TYPE_DICTIONARY and typeof((rr as Dictionary).get("fuel", null)) == TYPE_DICTIONARY:
		var f: Dictionary = (rr as Dictionary)["fuel"]
		_fuel_rule = {"cost_per_move": Ids.to_json_int(f.get("cost_per_move", 1), 1),
				"cost_per_jump": Ids.to_json_int(f.get("cost_per_jump", 1), 1),
				"max": Ids.to_json_int(f.get("max", -1), -1) if f.get("max", null) != null else -1}
	return Result.success()


## goals_not_met 문장의 종류 인수(CODING_ENGINE §10.3 — R-β ⑤): collect_* → item = 목표의 대상 종류(entity_type), deliver → item = 건넬
## 물건 종류 · npc = 받는 엔티티의 메커닉 id. 값은 **메커닉 id**(gem·key·package·npc …) — 화면에 보이는 이름은 그리는 쪽이
## core.mechanic.<id>.name으로 번역한다(CE §10.3 "인수 값 번역"). 메커닉 표에 없는 종류면 그 인수를 넣지 않는다
func _name_args_of(goal: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	match String(goal.get("type", "")):
		"collect_all", "collect_count":
			_put_kind(out, "item", String(goal.get("entity_type", "")))
		"deliver":
			_put_kind(out, "item", String(goal.get("item", "")))
			var ti: int = int(_entity_index.get(String(goal.get("to_entity_id", "")), -1))
			if ti >= 0:
				_put_kind(out, "npc", String(_ent_defs[ti].mechanic_id))
	return out


func _put_kind(out: Dictionary, arg: String, mechanic_id: String) -> void:
	if not mechanic_id.is_empty() and _mechanics.get_mechanic(StringName(mechanic_id)) != null:
		out[arg] = mechanic_id


# --- 칸·속성 ---------------------------------------------------------------------------------------------------------

func _in(cell: Vector2i) -> bool:
	return GridMath.in_bounds(cell, _size)


func _tile(cell: Vector2i) -> StringName:
	return _tiles[GridMath.cell_index(cell, _size)]


func _height(cell: Vector2i) -> int:
	return _heights[GridMath.cell_index(cell, _size)]


## 그 칸의 수집되지 않은 엔티티 순번(없으면 −1)
func _live_entity_at(cell: Vector2i) -> int:
	var i: int = int(_cell_entity.get(cell, -1))
	if i < 0 or bool((_entities[i] as Dictionary)["collected"]):
		return -1
	return i


func _cycle_state(i: int, t: int) -> String:
	var spec: MechanicDefinition.CycleSpec = _ent_defs[i].cycle
	return String(spec.state_on) if TimedPlatformRule.is_solid(_cycle_params[i], t) else String(spec.state_off)


## 엔티티 i의 틱 t 상태(구름 발판 = 계산 — SIM-P3, 그 밖 = 저장 상태)
func _state_at(i: int, t: int) -> String:
	if _ent_defs[i].cycle != null:
		return _cycle_state(i, t)
	return String((_entities[i] as Dictionary)["state"])


## 칸의 유효 속성(SIM-P1): 타일 속성 위에 수집되지 않은 엔티티의 (properties → properties_by_state[state])를 덮어쓴다. t = 판정 틱
func _props(cell: Vector2i, t: int) -> Dictionary:
	var p: Dictionary = (_tile_props[_tile(cell)] as Dictionary).duplicate()
	var i: int = _live_entity_at(cell)
	if i >= 0:
		p.merge(_ent_defs[i].props_for_state(StringName(_state_at(i, t))), true)
	return p


## 지나갈 수 없는 칸의 이유(SenseResult.reason · actor_blocked.reason) — [reason, entity_id]
func _impassable_reason(cell: Vector2i, t: int) -> Array:
	var i: int = _live_entity_at(cell)
	if i >= 0:
		var ep: Dictionary = _ent_defs[i].props_for_state(StringName(_state_at(i, t)))
		if ep.has("passable") and not bool(ep["passable"]):
			var et: String = String(_ent_defs[i].mechanic_id)
			return ["door_closed" if et == "door" else et, _entity_id(i)]
	return [String(_tile(cell)), ""]


func _entity_id(i: int) -> String:
	return String((_entities[i] as Dictionary)["id"])


func _actor_cell() -> Vector2i:
	return _actor["cell"]


func _facing() -> Dir.Facing:
	return Dir.from_code(String(_actor["facing"]))


func _inventory() -> Dictionary:
	return _actor["inventory"]


func _resources() -> Dictionary:
	return _actor["resources"]


# --- 감지 ------------------------------------------------------------------------------------------------------------

func _sense_blocked(r: SenseResult) -> void:
	var t: int = _tick + 1
	var front: Vector2i = _actor_cell() + Dir.delta(_facing())
	r.tick = t
	r.checked_cell = front
	r.value = true
	if not _in(front):
		r.reason = &"edge"
		return
	var p: Dictionary = _props(front, t)
	var live: int = _live_entity_at(front)
	if not bool(p["passable"]):
		var why: Array = _impassable_reason(front, t)
		r.reason = StringName(String(why[0]))
		r.entity_id = why[1]
	elif String(p["hazard"]) == "fall":
		r.reason = &"void"
		r.entity_id = _entity_id(live) if live >= 0 else ""
	elif String(p["hazard"]) == "water":
		r.reason = &"water"
		r.entity_id = _entity_id(live) if live >= 0 else ""
	elif bool(p["sense_blocked"]):
		r.reason = _tile(front)
	elif _height(front) != int(_actor["h"]):
		r.reason = &"height"
	else:
		r.value = false
		r.reason = &"clear"


func _sense_item(r: SenseResult) -> void:
	var cell: Vector2i = _actor_cell()
	r.tick = _tick
	r.checked_cell = cell
	var i: int = _live_entity_at(cell)
	if i >= 0 and bool(_props(cell, _tick)["sense_item"]):
		r.value = true
		r.reason = &"item_here"
		r.entity_id = _entity_id(i)
	else:
		r.value = false
		r.reason = &"no_item"


func _sense_goal(r: SenseResult) -> void:
	var cell: Vector2i = _actor_cell()
	r.tick = _tick
	r.checked_cell = cell
	r.value = true
	if bool(_props(cell, _tick)["sense_goal"]) or _goal_cells.has(cell):
		r.reason = &"on_goal"
	elif _all_goals_met():
		r.reason = &"goals_met"
	else:
		r.value = false
		r.reason = &"not_goal"


func _all_goals_met() -> bool:
	if _goals.is_empty():
		return false
	for g: GoalStatus in evaluate_goals():
		if not g.satisfied:
			return false
	return true


# --- 틱 넘김 (SIM-TK) ------------------------------------------------------------------------------------------------

## ① 새 틱에서 상태가 바뀐 cycle 엔티티마다 entity_state_changed{cause: tick} — entities 배열 순서, 이벤트 열 맨 앞
func _tick_cycles(w: CommandWork) -> void:
	for i: int in range(_entities.size()):
		if _ent_defs[i].cycle == null:
			continue
		var e: Dictionary = _entities[i]
		var to_state: String = _cycle_state(i, _tick)
		if to_state != String(e["state"]):
			_event(w, SimulationEventTypes.ENTITY_STATE_CHANGED, {"entity_id": e["id"], "entity_type": e["type"],
					"from_state": e["state"], "to_state": to_state, "cause": "tick"})
			e["state"] = to_state


## ② 선 칸의 구름 발판이 새 틱에 사라졌으면 vanish 낙하 — 명령은 실행하지 않는다. 떨어졌으면 true
func _vanish_check(w: CommandWork) -> bool:
	var cell: Vector2i = _actor_cell()
	var i: int = _live_entity_at(cell)
	if i < 0 or _ent_defs[i].cycle == null:
		return false
	var hz: String = String(_props(cell, _tick)["hazard"])
	if hz == "none":
		return false
	_fall(w, cell, hz, &"vanish", _entity_id(i))
	return true


# --- 이동 (§8.4) -----------------------------------------------------------------------------------------------------

func _do_move(w: CommandWork, backward: bool) -> void:
	var dir: Dir.Facing = Dir.opposite(_facing()) if backward else _facing()
	var from: Vector2i = _actor_cell()
	var target: Vector2i = from + Dir.delta(dir)
	var hz: String = "fall"
	if _in(target):
		var p: Dictionary = _props(target, _tick)
		hz = String(p["hazard"])
		if not bool(p["passable"]):                                           # M1
			var why: Array = _impassable_reason(target, _tick)
			_blocked(w, target, String(why[0]), String(why[1]), &"move", FailureCodes.BLOCKED, {})
			return
		if hz == "none" and _height(target) != int(_actor["h"]):            # M2
			_blocked(w, target, "height", "", &"move", FailureCodes.BLOCKED, {})
			return
	if not _spend_fuel(w, "cost_per_move"):                                   # M3·M4
		return
	if hz != "none":                                                          # M5 (보드 밖 = fall)
		var live: int = _live_entity_at(target) if _in(target) else -1
		_fall(w, target, hz, &"move", _entity_id(live) if live >= 0 else "")
		return
	_event(w, SimulationEventTypes.ACTOR_MOVED, {"from": from, "to": target, "from_h": _actor["h"], "to_h": _height(target),
			"facing": _actor["facing"], "direction": "backward" if backward else "forward"})      # M6
	_set_actor_cell(target)
	_enter(w, target)


func _do_jump(w: CommandWork) -> void:
	var from: Vector2i = _actor_cell()
	var target: Vector2i = from + Dir.delta(_facing())
	var hz: String = "fall"
	if _in(target):
		var p: Dictionary = _props(target, _tick)
		hz = String(p["hazard"])
		if not bool(p["passable"]):                                           # J1
			var why: Array = _impassable_reason(target, _tick)
			_blocked(w, target, String(why[0]), String(why[1]), &"jump", FailureCodes.BLOCKED, {})
			return
		var dh: int = _height(target) - int(_actor["h"])
		if hz == "none" and absi(dh) >= 2:                                    # J2
			_blocked(w, target, "height", "", &"jump", FailureCodes.TOO_HIGH, {"delta": dh})
			return
	if not _spend_fuel(w, "cost_per_jump"):                                   # J3·J4
		return
	if hz != "none":                                                          # J5
		var live: int = _live_entity_at(target) if _in(target) else -1
		_fall(w, target, hz, &"jump", _entity_id(live) if live >= 0 else "")
		return
	_event(w, SimulationEventTypes.ACTOR_JUMPED, {"from": from, "to": target, "from_h": _actor["h"], "to_h": _height(target),
			"facing": _actor["facing"]})                                       # J6
	_set_actor_cell(target)
	_enter(w, target)


func _do_turn(w: CommandWork, turn: String) -> void:
	var from_f: Dir.Facing = _facing()
	var to_f: Dir.Facing = Dir.turn_left(from_f) if turn == "left" else Dir.turn_right(from_f)
	_actor["facing"] = Dir.to_code(to_f)
	_event(w, SimulationEventTypes.ACTOR_TURNED, {"from_facing": Dir.to_code(from_f), "to_facing": Dir.to_code(to_f),
			"turn": "left" if turn == "left" else "right"})


func _set_actor_cell(cell: Vector2i) -> void:
	_actor["cell"] = cell
	_actor["h"] = _height(cell)


## 막힘(M1·M2·J1·J2) — 제자리, status blocked + 비종료 경고(blocked / too_high)
func _blocked(w: CommandWork, at: Vector2i, reason: String, entity_id: String, by_command: StringName, code: StringName,
		extra_args: Dictionary) -> void:
	var data: Dictionary = {"at": at, "reason": reason, "by_command": String(by_command)}
	if not entity_id.is_empty():
		data["entity_id"] = entity_id
	_event(w, SimulationEventTypes.ACTOR_BLOCKED, data)
	w.outcome.status = &"blocked"
	var f: FailureInfo = _info(w, code, at)
	f.entity_id = entity_id
	if code == FailureCodes.BLOCKED:
		f.message_key = FailureCodes.message_key(code) + "." + reason            # core.warn.blocked.<reason>
		f.message_args["reason"] = reason
	f.message_args.merge(extra_args, true)
	w.outcome.warning = f


## 연료 규칙(§8.6): 실제로 움직일 때만 차감. 모자라면 out_of_fuel 종료 실패 → false
func _spend_fuel(w: CommandWork, cost_key: String) -> bool:
	if _fuel_rule.is_empty():
		return true
	var cost: int = int(_fuel_rule[cost_key])
	var have: int = int(_resources().get("fuel", 0))
	if have < cost:
		var cell: Vector2i = _actor_cell()
		_event(w, SimulationEventTypes.OUT_OF_FUEL, {"cell": cell, "needed": cost, "have": have})
		w.outcome.status = &"failed"
		var f: FailureInfo = _info(w, FailureCodes.OUT_OF_FUEL, cell)
		f.message_args["needed"] = cost
		f.message_args["have"] = have
		w.outcome.failure = f
		return false
	if cost != 0:
		_change_resource(w, "fuel", have - cost)
	return true


func _change_resource(w: CommandWork, res: String, to_value: int) -> void:
	var from_value: int = int(_resources().get(res, 0))
	_resources()[res] = to_value
	_event(w, SimulationEventTypes.RESOURCE_CHANGED, {"resource": res, "from": from_value, "to": to_value,
			"delta": to_value - from_value})


## 떨어짐(M5·J5·컨베이어·vanish) — 종료 실패 fell_void / fell_water. 액터 칸은 그대로(떨어진 곳은 이벤트·FailureInfo.cell)
func _fall(w: CommandWork, into: Vector2i, hazard: String, by_command: StringName, entity_id: String) -> void:
	var hz: String = "water" if hazard == "water" else "fall"
	_event(w, SimulationEventTypes.ACTOR_FELL, {"into": into, "hazard": hz, "by_command": String(by_command)})
	w.outcome.status = &"failed"
	var code: StringName = FailureCodes.FELL_WATER if hz == "water" else FailureCodes.FELL_VOID
	var f: FailureInfo = _info(w, code, into)
	f.entity_id = entity_id
	if not _in(into):
		f.message_args["edge"] = true
	if by_command == &"convey":
		f.message_args["cause"] = "conveyor"
		if code == FailureCodes.FELL_VOID:
			f.message_key = FailureCodes.message_key(code) + ".conveyor"         # core.fail.fell_void.conveyor
	elif by_command == &"vanish":
		f.message_args["cause"] = "vanish"
		f.message_key = FailureCodes.message_key(code) + ".vanish"               # core.fail.fell_void.vanish
	elif _in(into) and _folded_bridge_at(into):
		# (P5-I0 — Queen D-098 CR-C3-6·Q-C3-2 ③) 이번 실행에서 접힌 다리 칸(시작 = 펼침 → 지금 접힘 — 스위치가 접었다)에서 빠짐 = 원인 문장
		f.message_args["cause"] = "bridge_folded"
		f.message_key = FailureCodes.message_key(code) + ".bridge_folded"        # core.fail.fell_water.bridge_folded · fell_void.bridge_folded
	w.outcome.failure = f


## (P5-I0) 그 칸의 다리가 이번 실행에서 접혔는가(시작 상태 = 링크 켜짐 상태(펼침) ∧ 지금 = 링크 꺼짐 상태(접힘))
func _folded_bridge_at(cell: Vector2i) -> bool:
	var i: int = _live_entity_at(cell)
	if i < 0 or _ent_defs[i].mechanic_id != &"bridge" or _ent_defs[i].link == null or i >= _ent_start_states.size():
		return false
	var link: Dictionary = _ent_defs[i].link
	var on_state: String = String(link.get("state_when_on", "extended"))
	var off_state: String = String(link.get("state_when_off", "retracted"))
	return _ent_start_states[i] == on_state and _state_at(i, _tick) == off_state


# --- 들어감 (SIM-E1) -------------------------------------------------------------------------------------------------

## ① hazard(이미 M5·J5에서) ② on_enter ③ collect(mode=enter). 컨베이어 연쇄는 같은 틱, 같은 컨베이어 칸 재진입 = conveyor_loop
func _enter(w: CommandWork, cell: Vector2i) -> void:
	var visited: Dictionary = {}
	var cur: Vector2i = cell
	var guard: int = _size.x * _size.y + 1                                     # 방어 상한(w×d)
	while true:
		var i: int = _live_entity_at(cur)
		if i < 0:
			return
		var def: MechanicDefinition = _ent_defs[i]
		var oe: Dictionary = def.on_enter if def.on_enter != null else {}
		var active: bool = not oe.is_empty() and (oe.get("when_state", null) == null \
				or String(oe["when_state"]) == _state_at(i, _tick))
		if active and String(oe["effect"]) == "convey":
			if visited.has(cur) or guard <= 0:
				_conveyor_loop(w, cur)
				return
			visited[cur] = true
			guard -= 1
			var nxt: Vector2i = cur + Dir.delta(Dir.from_code(String(_ent_params[i].get(String(oe["direction_param"]), "E"))))
			if not _in(nxt):
				_fall(w, nxt, "fall", &"convey", "")
				return
			var np: Dictionary = _props(nxt, _tick)
			if String(np["hazard"]) != "none":
				var live: int = _live_entity_at(nxt)
				_fall(w, nxt, String(np["hazard"]), &"convey", _entity_id(live) if live >= 0 else "")
				return
			if not bool(np["passable"]) or _height(nxt) != _height(cur):
				return                                                          # 그 자리에서 멈춤(이벤트·경고 없음)
			_event(w, SimulationEventTypes.ACTOR_CONVEYED, {"from": cur, "to": nxt, "entity_id": _entity_id(i)})
			_set_actor_cell(nxt)
			cur = nxt
			continue
		if active and String(oe["effect"]) == "add_resource":
			var res: String = String(oe.get("resource", "fuel"))
			var amount: int = int(_ent_params[i].get(String(oe.get("amount_param", "")), 0))
			_change_resource(w, res, int(_resources().get(res, 0)) + amount)
		if def.collect != null and String((def.collect as Dictionary).get("mode", "")) == "enter":
			_collect(w, i)
		return


func _conveyor_loop(w: CommandWork, cell: Vector2i) -> void:
	w.outcome.status = &"failed"
	w.outcome.failure = _info(w, FailureCodes.CONVEYOR_LOOP, cell)


# --- 수집·상호작용 (§8.5) --------------------------------------------------------------------------------------------

func _collect(w: CommandWork, i: int) -> void:
	var e: Dictionary = _entities[i]
	var col: Dictionary = _ent_defs[i].collect
	var item: String = String(col.get("item", e["type"]))
	var amount: int = 1
	if col.get("amount_param", null) != null:
		amount = int(_ent_params[i].get(String(col["amount_param"]), 1))
	e["collected"] = true
	if String(col.get("to", "inventory")) == "resource":
		_event(w, SimulationEventTypes.ITEM_COLLECTED, {"entity_id": e["id"], "entity_type": e["type"], "cell": e["cell"],
				"inventory": _inventory().duplicate()})
		var have: int = int(_resources().get(item, 0))
		var to_value: int = have + amount
		if item == "fuel" and not _fuel_rule.is_empty() and int(_fuel_rule["max"]) >= 0:
			to_value = mini(to_value, int(_fuel_rule["max"]))
		if to_value != have:
			_change_resource(w, item, to_value)
		return
	_inventory()[item] = int(_inventory().get(item, 0)) + amount
	_event(w, SimulationEventTypes.ITEM_COLLECTED, {"entity_id": e["id"], "entity_type": e["type"], "cell": e["cell"],
			"inventory": _inventory().duplicate()})


## SIM-I1: 후보 = ① 선 칸(reach=here 또는 collect.mode=interact) ② 앞 칸(reach=front). 조건이 맞는 규칙이 있는 첫 후보에 적용,
## 없으면 첫 후보 기준 경고(후보가 없으면 nothing_here)
func _do_interact(w: CommandWork) -> void:
	var here: Vector2i = _actor_cell()
	var candidates: Array[int] = []
	var hi: int = _live_entity_at(here)
	if hi >= 0:
		var hd: MechanicDefinition = _ent_defs[hi]
		var collectable: bool = hd.collect != null and String((hd.collect as Dictionary).get("mode", "")) == "interact"
		if collectable or (hd.interaction != null and String((hd.interaction as Dictionary).get("reach", "")) == "here"):
			candidates.append(hi)
	var front: Vector2i = here + Dir.delta(_facing())
	if _in(front):
		var fi: int = _live_entity_at(front)
		if fi >= 0 and _ent_defs[fi].interaction != null and String((_ent_defs[fi].interaction as Dictionary).get("reach", "")) == "front":
			candidates.append(fi)
	for i: int in candidates:
		if _try_interact(w, i, i == hi):
			return
	if candidates.is_empty():
		_nothing(w, here, "", "nothing_here")
		return
	_interact_fallback(w, candidates[0])


func _try_interact(w: CommandWork, i: int, is_here: bool) -> bool:
	var def: MechanicDefinition = _ent_defs[i]
	if is_here and def.collect != null and String((def.collect as Dictionary).get("mode", "")) == "interact":
		_collect(w, i)
		return true
	if def.interaction == null:
		return false
	for rv: Variant in ((def.interaction as Dictionary).get("rules", []) as Array):
		var rule: Dictionary = rv
		if _rule_matches(i, rule):
			_apply_rule(w, i, rule)
			return true
	return false


func _rule_matches(i: int, rule: Dictionary) -> bool:
	if rule.get("when_state", null) != null and String(rule["when_state"]) != _state_at(i, _tick):
		return false
	var rp: Dictionary = rule.get("requires_param", {})
	for k: Variant in rp.keys():
		if str(_ent_params[i].get(String(k), null)) != str(rp[k]):
			return false
	var ri: Dictionary = rule.get("requires_inventory", {})
	for k: Variant in ri.keys():
		if int(_inventory().get(String(k), 0)) < Ids.to_json_int(ri[k], 1):
			return false
	if bool(rule.get("deliver", false)) and _deliverable(i).is_empty():
		return false
	return true


## NPC가 받을 아이템(accepts 순서로 인벤토리에 있는 첫 번째) — 없으면 ""
func _deliverable(i: int) -> String:
	var acc: Variant = _ent_params[i].get("accepts", [])
	if typeof(acc) != TYPE_ARRAY:
		return ""
	for item: Variant in (acc as Array):
		if int(_inventory().get(String(item), 0)) > 0:
			return String(item)
	return ""


func _apply_rule(w: CommandWork, i: int, rule: Dictionary) -> void:
	var e: Dictionary = _entities[i]
	var ci: Dictionary = rule.get("consume_inventory", {})
	for k: Variant in ci.keys():
		_take_item(String(k), Ids.to_json_int(ci[k], 1))
		_event(w, SimulationEventTypes.ITEM_USED, {"item": String(k), "inventory": _inventory().duplicate()})
	var gi: Dictionary = rule.get("give_inventory", {})
	for k: Variant in gi.keys():
		_inventory()[String(k)] = int(_inventory().get(String(k), 0)) + Ids.to_json_int(gi[k], 1)
	var delivered: bool = false
	if bool(rule.get("deliver", false)):
		var item: String = _deliverable(i)
		_take_item(item, 1)
		(e["received"] as Array).append(item)
		_event(w, SimulationEventTypes.ITEM_DELIVERED, {"item": item, "to_entity_id": e["id"], "inventory": _inventory().duplicate()})
		delivered = true
	var new_state: String = String(e["state"])
	if rule.get("set_state", null) != null:
		new_state = String(rule["set_state"])
	elif bool(rule.get("toggle_state", false)):
		var sts: Array[StringName] = _ent_defs[i].states
		new_state = String(sts[1]) if String(e["state"]) == String(sts[0]) else String(sts[0])
	if new_state != String(e["state"]):
		_set_state(w, i, new_state, "interact")
		var lk: Variant = _ent_defs[i].link
		if lk != null and bool((lk as Dictionary).get("emits_links", false)):
			_send_links(w, i)
	if rule.get("speak_key_param", null) != null:
		_event(w, SimulationEventTypes.NPC_SPOKE, {"entity_id": e["id"],
				"line_key": String(_ent_params[i].get(String(rule["speak_key_param"]), ""))})
	elif delivered or String(rule.get("event", "")) == String(SimulationEventTypes.NPC_SPOKE):
		_event(w, SimulationEventTypes.NPC_SPOKE, {"entity_id": e["id"], "line_key": NPC_THANKS_KEY})


func _take_item(item: String, n: int) -> void:
	var left: int = int(_inventory().get(item, 0)) - n
	if left > 0:
		_inventory()[item] = left
	else:
		_inventory().erase(item)


func _set_state(w: CommandWork, i: int, to_state: String, cause: String) -> void:
	var e: Dictionary = _entities[i]
	_event(w, SimulationEventTypes.ENTITY_STATE_CHANGED, {"entity_id": e["id"], "entity_type": e["type"],
			"from_state": e["state"], "to_state": to_state, "cause": cause})
	e["state"] = to_state


## 스위치 신호(§8.5·§8.6): links 순서대로 대상 상태 = state_when_on/off(이미 그 상태면 이벤트 없음)
func _send_links(w: CommandWork, i: int) -> void:
	var on: bool = String((_entities[i] as Dictionary)["state"]) == "on"
	var links: Variant = _ent_params[i].get("links", [])
	for target: Variant in (links as Array):
		var ti: int = int(_entity_index.get(String(target), -1))
		if ti < 0 or _ent_defs[ti].link == null:
			continue
		var lk: Dictionary = _ent_defs[ti].link
		var want: String = String(lk.get("state_when_on" if on else "state_when_off", ""))
		if not want.is_empty() and want != String((_entities[ti] as Dictionary)["state"]):
			_set_state(w, ti, want, "link")


## 맞는 규칙이 없을 때의 경고(§8.5 표): 닫힌 문 = door_locked(needs key|switch), 열린 것 = already_open, 켜진 것 = already_on,
## 그 밖 = not_usable
func _interact_fallback(w: CommandWork, i: int) -> void:
	var e: Dictionary = _entities[i]
	var state: String = _state_at(i, _tick)
	if String(e["type"]) == "door" and state == "closed":
		var needs: String = "switch" if String(_ent_params[i].get("requires_item", "key")) == "none" else "key"
		_event(w, SimulationEventTypes.INTERACTED_NOTHING, {"cell_checked": e["cell"], "entity_id": e["id"],
				"reason": "needs_" + needs})
		var f: FailureInfo = _info(w, FailureCodes.DOOR_LOCKED, e["cell"])
		f.entity_id = String(e["id"])
		f.message_key = FailureCodes.message_key(FailureCodes.DOOR_LOCKED) + ".needs_" + needs   # core.warn.door_locked.needs_*
		f.message_args["needs"] = needs
		w.outcome.warning = f
		return
	var reason: String = "not_usable"
	if state == "open":
		reason = "already_open"
	elif state == "on":
		reason = "already_on"
	_nothing(w, e["cell"], String(e["id"]), reason)


func _nothing(w: CommandWork, cell: Vector2i, entity_id: String, reason: String) -> void:
	var data: Dictionary = {"cell_checked": cell, "reason": reason}
	if not entity_id.is_empty():
		data["entity_id"] = entity_id
	_event(w, SimulationEventTypes.INTERACTED_NOTHING, data)
	var f: FailureInfo = _info(w, FailureCodes.INTERACTED_NOTHING, cell)
	f.entity_id = entity_id
	f.message_key = FailureCodes.message_key(FailureCodes.INTERACTED_NOTHING) + "." + reason   # core.warn.interacted_nothing.<reason>
	f.message_args["reason"] = reason
	w.outcome.warning = f


# --- 목표 (§8.7) -----------------------------------------------------------------------------------------------------

func _goal_status(gi: int) -> GoalStatus:
	var g: Dictionary = _goals[gi]
	var s := GoalStatus.new()
	s.goal_index = gi
	s.type = StringName(String(g.get("type", "")))
	s.message_args = _goal_name_args[gi].duplicate() if gi < _goal_name_args.size() else {}
	match s.type:
		&"reach":
			var cell: Vector2i = _actor_cell()
			var on: bool = (cell == g["cell"]) if g.get("cell", null) != null \
					else bool((_tile_props[_tile(cell)] as Dictionary)["sense_goal"])
			s.current = 1 if on else 0
			s.required = 1
			s.satisfied = on
			var targets: Array[Vector2i] = _goal_tile_cells
			if g.get("cell", null) != null:
				targets = [g["cell"] as Vector2i]
			if not targets.is_empty():                                # n = 목표 칸까지 맨해튼 거리(Q6 N-B14 — "깃발까지 {n}칸")
				var best: int = -1
				for t: Vector2i in targets:
					var dd: int = absi(t.x - cell.x) + absi(t.y - cell.y)
					best = dd if best < 0 or dd < best else best
				s.message_args["n"] = best
		&"collect_all", &"collect_count":
			var et: String = String(g.get("entity_type", ""))
			var total: int = 0
			var got: int = 0
			for e: Variant in _entities:
				if String((e as Dictionary)["type"]) == et:
					total += 1
					if bool((e as Dictionary)["collected"]):
						got += 1
			s.current = got
			if s.type == &"collect_all":
				s.required = total
				s.satisfied = got == total
			else:
				s.required = Ids.to_json_int(g.get("count", 1), 1)
				s.satisfied = got >= s.required
		&"deliver":
			var ti: int = int(_entity_index.get(String(g.get("to_entity_id", "")), -1))
			var ok: bool = ti >= 0 and ((_entities[ti] as Dictionary)["received"] as Array).has(String(g.get("item", "")))
			s.current = 1 if ok else 0
			s.required = 1
			s.satisfied = ok
		&"activate_all":
			var et2: String = String(g.get("entity_type", ""))
			var want: String = String(g.get("state", "on"))
			var total2: int = 0
			var n: int = 0
			for i: int in range(_entities.size()):
				if String((_entities[i] as Dictionary)["type"]) == et2:
					total2 += 1
					if _state_at(i, _tick) == want:
						n += 1
			s.current = n
			s.required = total2
			s.satisfied = n == total2
		&"entity_state":
			var ei: int = int(_entity_index.get(String(g.get("entity_id", "")), -1))
			var ok2: bool = ei >= 0 and _state_at(ei, _tick) == String(g.get("state", ""))
			s.current = 1 if ok2 else 0
			s.required = 1
			s.satisfied = ok2
			# (P5-I0 — Queen D-098 CR-C4-8) 목표 상태 = 시작 상태("그대로 둬" 목표) → 못 이뤘다면 바꿔 버린 것(문장 변형 .keep)
			if ei >= 0 and ei < _ent_start_states.size() and _ent_start_states[ei] == String(g.get("state", "")):
				s.message_args["keep"] = true
		&"resource_at_least":
			s.current = int(_resources().get(String(g.get("resource", "fuel")), 0))
			s.required = Ids.to_json_int(g.get("amount", 0), 0)
			s.satisfied = s.current >= s.required
	return s


## SIM-G3: 명령 끝에 상태가 바뀐 목표마다 goal_progress(목표 순서). 종료 실패면 이벤트 없이 캐시만 맞춘다(SIM-G4 — 캐시는 늘 파생 값)
func _finish_goals(w: CommandWork) -> void:
	var now: Array[GoalStatus] = evaluate_goals()
	if not w.failed():
		for gi: int in range(now.size()):
			var a: GoalStatus = now[gi]
			var b: GoalStatus = _goal_cache[gi] if gi < _goal_cache.size() else null
			if b == null or a.satisfied != b.satisfied or a.current != b.current or a.required != b.required:
				_event(w, SimulationEventTypes.GOAL_PROGRESS, {"goal_index": gi, "goal_type": String(a.type),
						"satisfied": a.satisfied, "current": a.current, "required": a.required})
	_goal_cache = now


# --- 이벤트·실패 정보 ------------------------------------------------------------------------------------------------

func _event(w: CommandWork, type: StringName, data: Dictionary) -> void:
	var e := SimulationEvent.new()
	_event_seq += 1
	e.seq = _event_seq
	e.type = type
	e.command_seq = w.cmd.seq
	e.node_id = w.cmd.node_id
	e.actor_id = ACTOR_ID
	e.data = data
	w.outcome.events.append(e)


## FailureInfo "어디서·왜"(DATA_MODEL §10.6): 원인 블록·명령 순번·칸(message_args x·z)·액터 높이·방향
func _info(w: CommandWork, code: StringName, cell: Variant) -> FailureInfo:
	var f := FailureInfo.make(code, w.cmd.node_id)
	f.command_seq = w.cmd.seq
	f.h = int(_actor.get("h", 0))
	f.facing = StringName(String(_actor.get("facing", "")))
	f.cell = cell
	if cell != null:
		var c: Vector2i = cell
		f.message_args = {"x": c.x, "z": c.y}
	return f


static func _bad(code: StringName, message: String, json_path: String) -> Result:
	return Result.failure_code(code, message, "", {"json_path": json_path})
