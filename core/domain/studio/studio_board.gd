class_name StudioBoard
extends RefCounted
## 스튜디오에서 만드는 판 하나(STUDIO.md 2절 · 3.2절 · 3.3절, ADR-0029). 땅 · 높이 · 물건과 기계 · 출발 · 목표 · 블록 묶음 + 되돌리기.
## 화면은 이것만 고치고, `boko.stage` 사전은 StudioStageBuilder가 만든다. 규칙을 다시 만들지 않는다 — 놓을 수 있는 땅 · 이을 수 있는 것은
## MechanicRegistry(mechanics.json)에서 읽는다.
##
## 고치는 메서드는 모두 까닭 코드를 돌려준다: &"" = 됐음 · 그 밖 = 안 됨(아무것도 바꾸지 않음). 화면은 `core.studio.no.<코드>`로 말한다.
## 되돌리기 = 앞 상태 통째 보관(판이 8×8이라 작다), 최근 UNDO_MAX번. begin_stroke() ~ end_stroke() 사이의 고침은 한 번으로 묶는다(끌어서 칠하기).

signal changed()
## 판에서 그것이 사라져 목표가 저절로 꺼졌다(화면이 "깃발이 없어서 깃발 목표를 껐어"처럼 알린다)
signal goal_dropped(goal: StringName)

const SIZE_MIN: int = 3
const SIZE_MAX: int = 8
const HEIGHT_MAX: int = 2
const UNDO_MAX: int = 50
const DEFAULT_SIZE: Vector2i = Vector2i(6, 5)

## 화면의 세 묶음(STUDIO.md 2.2절) — 연료 전지는 뺀 17종
const TILES: Array[StringName] = [&"ground", &"wall", &"water", &"void", &"goal"]
const ITEMS: Array[StringName] = [&"gem", &"coin", &"key", &"package", &"obstacle", &"npc"]
const MACHINES: Array[StringName] = [&"switch", &"bridge", &"door", &"device", &"conveyor", &"timed_platform"]

const GOALS: Array[StringName] = [&"flag", &"gem", &"device", &"friend"]
const PACKS: Array[StringName] = [&"base", &"loop", &"condition", &"function", &"variable"]

const FACINGS: Array[String] = ["N", "E", "S", "W"]
const NPC_ITEMS: Array[String] = ["package", "gem", "key"]
## 구름 발판 박자 셋: 느리게 · 보통 · 빠르게. 빠르게 = 2박자 있고 1박자 없음 — 올라서고 다음 칸으로 가려면 두 박자가 있어야 한다(1박자만 있으면 아무도 못 건넌다.
## test_every_cloud_rhythm_can_be_crossed)
const RHYTHMS: Array[Dictionary] = [
	{"period": 6, "solid_ticks": 3, "phase": 0}, {"period": 4, "solid_ticks": 2, "phase": 0}, {"period": 3, "solid_ticks": 2, "phase": 0}]
const OBSTACLES: Array[String] = ["rock", "crate"]
## 그것을 쓰려면 아이가 먼저 만나 봐야 하는 블록(U-ST-2 — 없으면 풀 수 없는 판이 된다). 다리는 스위치로만 움직이므로 스위치와 같다. 구름은
## 때를 맞추려면 기다려야 한다
const NEEDS_BLOCK: Dictionary = {&"gem": &"interact", &"key": &"interact", &"package": &"interact", &"npc": &"interact", &"switch": &"interact",
		&"bridge": &"interact", &"door": &"interact", &"device": &"interact", &"timed_platform": &"wait", &"raise": &"jump"}

## 고른 것의 동작(act) — options()가 그 칸에서 되는 것만 준다
const ACT_TURN: StringName = &"turn"              # 출발 · 컨베이어 방향
const ACT_OPEN: StringName = &"toggle_open"       # 다리 처음 펴짐 / 접힘
const ACT_LOCK: StringName = &"next_lock"         # 문: 열쇠로 / 스위치로
const ACT_RHYTHM: StringName = &"next_rhythm"     # 구름 발판
const ACT_WANT: StringName = &"next_want"         # 친구가 받을 물건
const ACT_LOOK: StringName = &"next_look"         # 장애물 모양
const ACT_LINK: StringName = &"link"              # 스위치 — 화면이 잇기 모드로(act는 하지 않는다: toggle_link)

var _mechanics: MechanicRegistry = null
var _s: Dictionary = {}
var _undo: Array[Dictionary] = []
var _redo: Array[Dictionary] = []
var _stroke: Dictionary = {}
var _in_stroke: bool = false
var _pickable: Array[StringName] = []      # 고치기 바로 앞에 고를 수 있던 목표
var _off: Dictionary = {}                  # 아이가 손으로 끈 목표 — 물건을 지웠다 다시 놓아도 저절로 켜지 않는다(STUDIO.md 2.3절)


func _init(mechanics: MechanicRegistry) -> void:
	_mechanics = mechanics
	_s = _fresh()


## 새 판: 6×5 풀밭 + 왼쪽 아래 출발(동쪽) + 오른쪽 위 깃발 + 깃발 목표(바로 풀어 볼 수 있는 상태)
static func _fresh() -> Dictionary:
	var tiles: Dictionary = {}
	for y: int in range(DEFAULT_SIZE.y):
		for x: int in range(DEFAULT_SIZE.x):
			tiles[Vector2i(x, y)] = "ground"
	tiles[Vector2i(DEFAULT_SIZE.x - 1, 0)] = "goal"
	return {"size": DEFAULT_SIZE, "tiles": tiles, "heights": {}, "entities": {}, "start": Vector2i(0, DEFAULT_SIZE.y - 1), "facing": "E",
			"goals": {"flag": true}, "packs": {"base": true}, "next": 1}


# ------------------------------------------------------------------------------------------------ 읽기

func get_size() -> Vector2i:
	return _s["size"]


func has_cell(cell: Vector2i) -> bool:
	var sz: Vector2i = _s["size"]
	return cell.x >= 0 and cell.y >= 0 and cell.x < sz.x and cell.y < sz.y


func tile_at(cell: Vector2i) -> StringName:
	return StringName(String((_s["tiles"] as Dictionary).get(cell, "")))


func height_at(cell: Vector2i) -> int:
	return int((_s["heights"] as Dictionary).get(cell, 0))


## 그 칸의 물건 · 기계 사본 {id, type, params, state}(없으면 {})
func entity_at(cell: Vector2i) -> Dictionary:
	return ((_s["entities"] as Dictionary).get(cell, {}) as Dictionary).duplicate(true)


## id → 칸(없으면 null)
func cell_of(entity_id: String) -> Variant:
	for c: Vector2i in (_s["entities"] as Dictionary).keys():
		if String(((_s["entities"] as Dictionary)[c] as Dictionary)["id"]) == entity_id:
			return c
	return null


## 물건 · 기계가 있는 칸(행 우선)
func entity_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	out.assign((_s["entities"] as Dictionary).keys())
	out.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x if a.y == b.y else a.y < b.y)
	return out


func count_of(type: StringName) -> int:
	var n: int = 0
	for e: Dictionary in (_s["entities"] as Dictionary).values():
		if String(e["type"]) == String(type):
			n += 1
	return n


func count_tiles(tile: StringName) -> int:
	return (_s["tiles"] as Dictionary).values().count(String(tile))


func get_start() -> Vector2i:
	return _s["start"]


func get_facing() -> String:
	return String(_s["facing"])


func is_goal_on(goal: StringName) -> bool:
	return bool((_s["goals"] as Dictionary).get(String(goal), false))


## 그 목표를 고를 수 있나(판에 놓인 것으로): 깃발 · 보석 · 장치 하나 이상 · 받을 물건이 판에 모두 있는 친구
func can_pick_goal(goal: StringName) -> bool:
	match goal:
		&"flag":
			return count_tiles(&"goal") > 0
		&"gem":
			return count_of(&"gem") > 0
		&"device":
			return count_of(&"device") > 0
		&"friend":
			return count_of(&"npc") > 0 and missing_gift() == &""
	return false


## 친구가 받을 물건 가운데 판에 모자란 것(없으면 &"") — 같은 물건을 받는 친구 수만큼 있어야 한다
func missing_gift() -> StringName:
	var need: Dictionary = {}
	for e: Dictionary in (_s["entities"] as Dictionary).values():
		if String(e["type"]) == "npc":
			var want: String = String(((e["params"] as Dictionary)["accepts"] as Array)[0])
			need[want] = int(need.get(want, 0)) + 1
	for item: String in NPC_ITEMS:
		if int(need.get(item, 0)) > count_of(StringName(item)):
			return StringName(item)
	return &""


func is_pack_on(pack: StringName) -> bool:
	return pack == &"base" or bool((_s["packs"] as Dictionary).get(String(pack), false))


func can_undo() -> bool:
	return not _undo.is_empty()


func can_redo() -> bool:
	return not _redo.is_empty()


## 두 판의 내용이 같은가(되돌리기 기록은 보지 않는다)
func same_as(other: StudioBoard) -> bool:
	return other != null and _s == other._s


## 물건 · 기계의 이름표 순서로 고를 수 있는 동작(없으면 빈 목록). 출발 칸이면 방향 돌리기
func options(cell: Vector2i) -> Array[StringName]:
	var out: Array[StringName] = []
	var e: Dictionary = entity_at(cell)
	match String(e.get("type", "")):
		"switch":
			out.append(ACT_LINK)
		"bridge":
			out.append(ACT_OPEN)
		"door":
			out.append(ACT_LOCK)
		"conveyor":
			out.append(ACT_TURN)
		"timed_platform":
			out.append(ACT_RHYTHM)
		"npc":
			out.append(ACT_WANT)
		"obstacle":
			out.append(ACT_LOOK)
	if e.is_empty() and cell == get_start():
		out.append(ACT_TURN)
	return out


## 스위치가 이은 칸들(스위치가 아니면 빈 목록)
func links_of(cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var e: Dictionary = entity_at(cell)
	if String(e.get("type", "")) != "switch":
		return out
	for id: Variant in ((e["params"] as Dictionary)["links"] as Array):
		var c: Variant = cell_of(String(id))
		if c != null:
			out.append(c)
	return out


## 스위치가 이을 수 있는 것인가(mechanics.json link.accepts_links)
func can_link_to(cell: Vector2i) -> bool:
	var e: Dictionary = entity_at(cell)
	if e.is_empty():
		return false
	var def: MechanicDefinition = _mechanics.get_mechanic(StringName(String(e["type"])))
	return def != null and def.link != null and bool((def.link as Dictionary).get("accepts_links", false))


## 구름 발판 박자 번호(0 느리게 · 1 보통 · 2 빠르게). 구름이 아니면 -1
func rhythm_at(cell: Vector2i) -> int:
	var e: Dictionary = entity_at(cell)
	return RHYTHMS.find(e["params"]) if String(e.get("type", "")) == "timed_platform" else -1


# ------------------------------------------------------------------------------------------------ 고치기

func place_tile(cell: Vector2i, tile: StringName) -> StringName:
	if not has_cell(cell) or not TILES.has(tile):
		return &"outside"
	if cell == get_start() and not _is_floor(tile):
		return &"start_here"
	if tile_at(cell) == tile:
		return &""
	_begin()
	(_s["tiles"] as Dictionary)[cell] = String(tile)
	if not _is_floor(tile):
		(_s["heights"] as Dictionary).erase(cell)
	var e: Dictionary = entity_at(cell)
	if not e.is_empty() and not _allowed_on(StringName(String(e["type"])), tile):
		_drop_entity(cell)
	_commit()
	return &""


## 물건 · 기계를 놓는다(그 칸에 있던 것은 바뀐다). 못 놓으면 까닭: needs_ground · needs_gap(물 · 빈 곳) · needs_void(빈 곳) · start_here
func place_entity(cell: Vector2i, type: StringName) -> StringName:
	if not has_cell(cell) or not (ITEMS.has(type) or MACHINES.has(type)):
		return &"outside"
	if cell == get_start():
		return &"start_here"
	if not _allowed_on(type, tile_at(cell)):
		return _why_not(type)
	if String(entity_at(cell).get("type", "")) == String(type):
		return &""
	_begin()
	_drop_entity(cell)
	var n: int = int(_s["next"])
	_s["next"] = n + 1
	(_s["entities"] as Dictionary)[cell] = {"id": "%s_%d" % [type, n], "type": String(type), "params": _default_params(type),
			"state": "retracted" if type == &"bridge" else ""}
	_commit()
	return &""


## 그 칸의 물건 · 기계를 지운다. 없으면 땅으로 되돌린다(출발 칸 · 이미 땅이면 그대로)
func erase(cell: Vector2i) -> StringName:
	if not has_cell(cell):
		return &"outside"
	if not entity_at(cell).is_empty():
		_begin()
		_drop_entity(cell)
		_commit()
		return &""
	if tile_at(cell) == &"ground" and height_at(cell) == 0:
		return &""
	_begin()
	(_s["tiles"] as Dictionary)[cell] = "ground"
	(_s["heights"] as Dictionary).erase(cell)
	_commit()
	return &""


## 출발을 옮긴다(땅 · 깃발 위만). 그 칸의 물건은 치운다. 같은 칸이면 방향 돌리기
func set_start(cell: Vector2i) -> StringName:
	if not has_cell(cell):
		return &"outside"
	if not _is_floor(tile_at(cell)):
		return &"start_needs_ground"
	if cell == get_start():
		return act(cell, ACT_TURN)
	_begin()
	_drop_entity(cell)
	_s["start"] = cell
	_commit()
	return &""


## 한 단 높이기(+1) · 낮추기(-1). 땅과 깃발만, 0 ~ HEIGHT_MAX
func change_height(cell: Vector2i, delta: int) -> StringName:
	if not has_cell(cell):
		return &"outside"
	if not _is_floor(tile_at(cell)):
		return &"height_needs_ground"
	var next: int = clampi(height_at(cell) + delta, 0, HEIGHT_MAX)
	if next == height_at(cell):
		return &"height_end"
	_begin()
	if next == 0:
		(_s["heights"] as Dictionary).erase(cell)
	else:
		(_s["heights"] as Dictionary)[cell] = next
	_commit()
	return &""


## 판 크기(왼쪽 위 기준). 새 칸 = 땅, 밖으로 나간 것은 사라진다(되돌리기로 돌아옴). 출발이 밖이면 가장 가까운 땅으로
func resize(new_size: Vector2i) -> StringName:
	var sz := Vector2i(clampi(new_size.x, SIZE_MIN, SIZE_MAX), clampi(new_size.y, SIZE_MIN, SIZE_MAX))
	if sz != new_size:
		return &"size_end"
	if sz == get_size():
		return &""
	_begin()
	_s["size"] = sz
	var tiles: Dictionary = _s["tiles"]
	for c: Vector2i in tiles.keys():
		if not has_cell(c):
			_drop_entity(c)
			tiles.erase(c)
			(_s["heights"] as Dictionary).erase(c)
	for y: int in range(sz.y):
		for x: int in range(sz.x):
			if not tiles.has(Vector2i(x, y)):
				tiles[Vector2i(x, y)] = "ground"
	if not has_cell(get_start()):
		_s["start"] = _nearest_floor(get_start().clamp(Vector2i.ZERO, sz - Vector2i.ONE))
		_drop_entity(_s["start"])
	_commit()
	return &""


func act(cell: Vector2i, action: StringName) -> StringName:
	if not options(cell).has(action) or action == ACT_LINK:
		return &"outside"
	_begin()
	if action == ACT_TURN and entity_at(cell).is_empty():
		_s["facing"] = _next_of(FACINGS, get_facing())
		_commit()
		return &""
	var e: Dictionary = (_s["entities"] as Dictionary)[cell]
	var p: Dictionary = e["params"]
	match action:
		ACT_TURN:
			p["dir"] = _next_of(FACINGS, String(p["dir"]))
		ACT_OPEN:
			e["state"] = "extended" if String(e["state"]) == "retracted" else "retracted"
		ACT_LOCK:
			p["requires_item"] = "none" if String(p["requires_item"]) == "key" else "key"
			if String(p["requires_item"]) == "key":
				_unlink(String(e["id"]))                     # 열쇠 문으로 바꾸면 스위치 이음을 끊는다(둘이 섞이지 않게)
		ACT_RHYTHM:
			e["params"] = RHYTHMS[(RHYTHMS.find(p) + 1) % RHYTHMS.size()].duplicate()
		ACT_WANT:
			p["accepts"] = [_next_of(NPC_ITEMS, String((p["accepts"] as Array)[0]))]
		ACT_LOOK:
			p["variant"] = _next_of(OBSTACLES, String(p["variant"]))
	_commit()
	return &""


## 스위치와 받는 것을 잇거나 끊는다. 열쇠 문을 이으면 '스위치로 여는 문'으로 바뀐다(열쇠와 스위치가 섞이면 아이가 헷갈린다)
func toggle_link(switch_cell: Vector2i, target: Vector2i) -> StringName:
	if String(entity_at(switch_cell).get("type", "")) != "switch":
		return &"outside"
	if not can_link_to(target):
		return &"link_needs_machine"
	_begin()
	var links: Array = (((_s["entities"] as Dictionary)[switch_cell] as Dictionary)["params"] as Dictionary)["links"]
	var t: Dictionary = (_s["entities"] as Dictionary)[target]
	if links.has(t["id"]):
		links.erase(t["id"])
	else:
		links.append(t["id"])
		if String(t["type"]) == "door":
			(t["params"] as Dictionary)["requires_item"] = "none"
	_commit()
	return &""


## 목표와 블록 묶음은 되돌리기에 넣지 않는다 — 판 화면의 ↶가 다른 쪽 스위치를 바꾸면 아이는 무엇이 바뀌었는지 볼 수 없다
func set_goal(goal: StringName, on: bool) -> StringName:
	if not GOALS.has(goal) or (on and not can_pick_goal(goal)):
		return &"goal_needs_piece"
	if can_pick_goal(goal):
		_set_flag(_off, goal, not on)
	if is_goal_on(goal) != on:
		_set_flag(_s["goals"], goal, on)
		changed.emit()
	return &""


## 블록 묶음(base는 끌 수 없다). 아이가 만나 본 블록인지는 StudioService가 먼저 본다
func set_pack(pack: StringName, on: bool) -> StringName:
	if not PACKS.has(pack) or (pack == &"base" and not on):
		return &"pack_always_on"
	if is_pack_on(pack) != on:
		_set_flag(_s["packs"], pack, on)
		changed.emit()
	return &""


# ------------------------------------------------------------------------------------------------ 되돌리기

func begin_stroke() -> void:
	end_stroke()
	_in_stroke = true
	_stroke = {}


func end_stroke() -> void:
	if _in_stroke and not _stroke.is_empty():
		_push_undo(_stroke)
	_in_stroke = false
	_stroke = {}


func undo() -> bool:
	end_stroke()
	if _undo.is_empty():
		return false
	_redo.append(_s)
	_swap(_undo.pop_back())
	return true


func redo() -> bool:
	end_stroke()
	if _redo.is_empty():
		return false
	_undo.append(_s)
	_swap(_redo.pop_back())
	return true


## 되돌린(다시 한) 판으로 바꾼다. 묶음은 지금 그대로, 목표도 지금 그대로 — 다만 판에서 사라진 것은 끄고, 이번에 돌아온 것은 그 판에서 켜져 있었으면 켠다
func _swap(to: Dictionary) -> void:
	var before: Array[StringName] = GOALS.filter(can_pick_goal)
	var goals: Dictionary = (_s["goals"] as Dictionary).duplicate()
	var packs: Dictionary = (_s["packs"] as Dictionary).duplicate()
	var then: Dictionary = to["goals"]
	_s = to.duplicate(true)
	_s["packs"] = packs
	_s["goals"] = goals
	for g: StringName in GOALS:
		if not can_pick_goal(g):
			goals.erase(String(g))
		elif not before.has(g):
			_set_flag(goals, g, then.has(String(g)))
	changed.emit()


## 기록을 비운다(파일에서 읽은 뒤 — 읽은 모습이 처음)
func forget_history() -> void:
	_undo.clear()
	_redo.clear()
	_stroke = {}
	_in_stroke = false


# ------------------------------------------------------------------------------------------------ 안쪽

func _begin() -> void:
	_pickable = GOALS.filter(can_pick_goal)
	var before: Dictionary = _s.duplicate(true)
	if _in_stroke:
		if _stroke.is_empty():
			_stroke = before
			_redo.clear()
	else:
		_push_undo(before)


func _push_undo(before: Dictionary) -> void:
	_undo.append(before)
	if _undo.size() > UNDO_MAX:
		_undo.pop_front()
	_redo.clear()


## 고친 뒤: 고를 수 없게 된 목표는 끄고(깃발을 지우면 깃발 목표가 꺼짐 — 검사기가 못 잡는 자리, STUDIO.md 4절), 이번에 처음 고를 수 있게 된
## 목표는 켠다(보석을 처음 놓으면 '보석 모두 모으기' — 놓은 까닭이 그것이므로)
func _commit() -> void:
	var dropped: Array[StringName] = []
	for g: StringName in GOALS:
		var can: bool = can_pick_goal(g)
		if is_goal_on(g) and not can:
			(_s["goals"] as Dictionary).erase(String(g))
			dropped.append(g)
		elif can and not _pickable.has(g) and not _off.has(String(g)):
			(_s["goals"] as Dictionary)[String(g)] = true
	changed.emit()
	for g2: StringName in dropped:
		goal_dropped.emit(g2)


## 켜진 것만 키로 둔다(같은 내용이면 같은 사전)
static func _set_flag(d: Dictionary, key: StringName, on: bool) -> void:
	if on:
		d[String(key)] = true
	else:
		d.erase(String(key))


## 물건을 치우고 그것을 이은 스위치의 이음도 지운다
func _drop_entity(cell: Vector2i) -> void:
	var e: Dictionary = entity_at(cell)
	if e.is_empty():
		return
	(_s["entities"] as Dictionary).erase(cell)
	_unlink(String(e["id"]))


## 모든 스위치에서 그것으로 가는 이음을 끊는다
func _unlink(entity_id: String) -> void:
	for other: Dictionary in (_s["entities"] as Dictionary).values():
		if String(other["type"]) == "switch":
			((other["params"] as Dictionary)["links"] as Array).erase(entity_id)


static func _is_floor(tile: StringName) -> bool:
	return tile == &"ground" or tile == &"goal"


func _allowed_on(type: StringName, tile: StringName) -> bool:
	var def: MechanicDefinition = _mechanics.get_mechanic(type)
	return def != null and def.allowed_tiles.has(tile)


func _why_not(type: StringName) -> StringName:
	if _allowed_on(type, &"water"):
		return &"needs_gap"
	return &"needs_void" if _allowed_on(type, &"void") else &"needs_ground"


func _nearest_floor(from: Vector2i) -> Vector2i:
	var best: Vector2i = from
	var best_d: int = 1000
	for c: Vector2i in (_s["tiles"] as Dictionary).keys():
		var d: int = absi(c.x - from.x) + absi(c.y - from.y)
		if _is_floor(tile_at(c)) and d < best_d:
			best = c
			best_d = d
	if best_d == 1000:
		(_s["tiles"] as Dictionary)[from] = "ground"
	return best


static func _next_of(list: Array[String], now: String) -> String:
	return list[(list.find(now) + 1) % list.size()]


static func _default_params(type: StringName) -> Dictionary:
	match type:
		&"switch":
			return {"links": []}
		&"door":
			return {"requires_item": "key"}
		&"conveyor":
			return {"dir": "E"}
		&"timed_platform":
			return RHYTHMS[1].duplicate()
		&"npc":
			return {"accepts": ["package"]}
		&"obstacle":
			return {"variant": "rock"}
	return {}
