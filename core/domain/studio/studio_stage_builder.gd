class_name StudioStageBuilder
extends RefCounted
## StudioBoard ↔ `boko.stage` 사전(STUDIO.md 5절, ADR-0029). 안쪽 형식은 섬 스테이지와 같다 — 같은 검사기 · 실행기 · 퍼즐 화면을 쓴다.
## 파일에서 읽을 때는 판 · 목표 · 블록 묶음 · 풀이만 믿고 나머지(글 키 · 힌트 · 한도)는 언제나 다시 만든다: 손으로 고친 파일이 다른 글이나 한도를
## 넣을 수 없다. 스튜디오가 만들지 않는 꼴(9칸 · 연료 · 안개 …)은 읽지 않는다(null).

const NAMESPACE: String = "studio"
const NPC_ID: String = "core.npc_friend"            # 섬 NPC가 아닌 스튜디오 친구(이름은 메커닉 이름 "친구")
const NPC_LINE_KEY: String = "core.studio.friend_line"
const GEM_TYPE: String = "gem"
const TILE_CHARS: Dictionary = {"ground": ".", "wall": "#", "void": "_", "water": "~", "goal": "G"}
const HINT_PREFIX_MAX: int = 4

## 블록 묶음 → 블록 카테고리(blocks.json). 화면 이름은 `core.studio.pack.<묶음>`
const PACK_CATEGORIES: Dictionary = {
	&"base": [&"motion", &"action"], &"loop": [&"loop"], &"condition": [&"condition"], &"function": [&"function"],
	&"variable": [&"variable", &"math", &"logic"]}
## 다른 묶음이 있어야 쓸 수 있는 블록: '될 때까지'는 살펴보기 블록이 있어야 빈칸을 채운다
const NEEDS_PACK: Dictionary = {&"repeat_until": &"condition"}


## 묶음에 든 블록(카탈로그 순서). only = 만나 본 블록만(null이면 전부)
static func pack_blocks(blocks: BlockRegistry, pack: StringName, only: Variant = null) -> Array[StringName]:
	var out: Array[StringName] = []
	var categories: Array = PACK_CATEGORIES.get(pack, [])
	for def: BlockDefinition in blocks.get_all():
		if categories.has(def.category) and def.availability_enabled and (only == null or (only as Array).has(String(def.block_id))):
			out.append(def.block_id)
	return out


## 켜진 묶음의 블록 목록(팔레트). 짝 묶음이 꺼진 블록은 뺀다
static func palette_blocks(board: StudioBoard, blocks: BlockRegistry, only: Variant = null) -> Array[String]:
	var out: Array[String] = []
	for pack: StringName in StudioBoard.PACKS:
		if not board.is_pack_on(pack):
			continue
		for id: StringName in pack_blocks(blocks, pack, only):
			if not NEEDS_PACK.has(id) or board.is_pack_on(NEEDS_PACK[id]):
				out.append(String(id))
	return out


static func goals_on(board: StudioBoard) -> Array[StringName]:
	var out: Array[StringName] = []
	for g: StringName in StudioBoard.GOALS:
		if board.is_goal_on(g):
			out.append(g)
	return out


## 스테이지 사전. solution = {program, blocks, commands}(만든 사람의 풀이 — 없으면 {}: 아직 풀지 않은 판, 별 기준 = 넉넉한 임시값)
static func build(board: StudioBoard, studio_id: String, look: StringName, place: StringName, palette: Array[String], solution: Dictionary) -> Dictionary:
	var goals: Array[StringName] = goals_on(board)
	var solved: bool = not solution.is_empty()
	var par := {"blocks": int(solution["blocks"]), "commands": int(solution["commands"])} if solved else {"blocks": 1, "commands": null}
	var out: Dictionary = {
		"format": StageDefinition.FORMAT, "schema_version": 1,
		"stage_id": "%s.%s" % [NAMESPACE, studio_id], "mission_id": null, "kind": "normal",
		"title_key": StudioWords.title_key(look, place), "briefing_key": StudioWords.brief_key(goals), "success_key": StudioWords.SUCCESS_KEY,
		"learning": {"objectives": ["%s.obj_free" % NAMESPACE], "concepts": ["problem_solving"], "level": StageRules.LEVEL_MAX},
		"board": _board_dict(board), "entities": _entity_list(board),
		"actor": {"start": {"cell": _cell(board.get_start()), "facing": board.get_facing()}, "inventory": {}, "resources": {}},
		"goals": {"mode": "all", "evaluate": "on_program_end", "list": _goal_list(board, goals)},
		"palette": {"blocks": palette}, "starter_program": null, "par": par, "stars": {"two_star_block_slack": 2},
		"hints": _hints(goals, palette, solution), "reference_solutions": [],
		"unlock": null, "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null}, "tutorial": null,
	}
	if solved:
		out["reference_solutions"] = [{"solution_id": "maker", "expect": {"success": true, "stars": 3, "blocks_used": par["blocks"],
				"commands_executed": par["commands"]}, "program": solution["program"], "note": ""}]
	return out


## 하던 블록을 지금 팔레트에 맞춘다: 쓸 수 없게 된 블록이 든 줄은 뺀다(함수 · 변수가 얽혀 남은 것이 말이 안 되면 {} — 빈 채로 시작)
static func trim_program(program: Dictionary, palette: Array[String]) -> Dictionary:
	if program.is_empty():
		return {}
	var d: Dictionary = program.duplicate(true)
	d["main"] = (d.get("main", []) as Array).filter(func(n: Variant) -> bool: return _uses_only(n, palette))
	for f: Variant in (d.get("functions", []) as Array):
		if not _uses_only(f, palette):
			return {}
	return d if ProgramModel.from_dict(d).ok else {}


static func _uses_only(v: Variant, palette: Array[String]) -> bool:
	if v is Dictionary:
		if (v as Dictionary).has("block_id") and not palette.has(String((v as Dictionary)["block_id"])):
			return false
		return (v as Dictionary).values().all(func(x: Variant) -> bool: return _uses_only(x, palette))
	if v is Array:
		return (v as Array).all(func(x: Variant) -> bool: return _uses_only(x, palette))
	return true


static func _board_dict(board: StudioBoard) -> Dictionary:
	var sz: Vector2i = board.get_size()
	var tiles: Array[String] = []
	var heights: Array[String] = []
	var raised: bool = false
	for y: int in range(sz.y):
		var row: String = ""
		var hrow: String = ""
		for x: int in range(sz.x):
			var c := Vector2i(x, y)
			row += String(TILE_CHARS[String(board.tile_at(c))])
			hrow += str(board.height_at(c))
			raised = raised or board.height_at(c) > 0
		tiles.append(row)
		heights.append(hrow)
	var out: Dictionary = {"size": [sz.x, sz.y], "tiles": tiles}
	if raised:
		out["heights"] = heights
	return out


static func _entity_list(board: StudioBoard) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c: Vector2i in board.entity_cells():
		var e: Dictionary = board.entity_at(c)
		var d: Dictionary = {"id": e["id"], "type": e["type"], "cell": _cell(c)}
		var params: Dictionary = e["params"]
		match String(e["type"]):
			"bridge":
				d["state"] = e["state"]
				params["orientation"] = _bridge_way(board, c)
			"npc":
				params["npc_id"] = NPC_ID
				params["line_key"] = NPC_LINE_KEY
		if not params.is_empty():
			d["params"] = params
		out.append(d)
	return out


## 다리 방향 = 옆 칸을 보고: 위아래가 땅이면 남북, 그 밖은 동서
static func _bridge_way(board: StudioBoard, c: Vector2i) -> String:
	var ns: int = int(_walkable(board, c + Vector2i.UP)) + int(_walkable(board, c + Vector2i.DOWN))
	var ew: int = int(_walkable(board, c + Vector2i.LEFT)) + int(_walkable(board, c + Vector2i.RIGHT))
	return "NS" if ns > ew else "EW"


static func _walkable(board: StudioBoard, c: Vector2i) -> bool:
	return board.tile_at(c) == &"ground" or board.tile_at(c) == &"goal"


static func _goal_list(board: StudioBoard, goals: Array[StringName]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for g: StringName in goals:
		match g:
			&"gem":
				out.append({"type": "collect_all", "entity_type": GEM_TYPE})
			&"device":
				out.append({"type": "activate_all", "entity_type": "device", "state": "on"})
			&"friend":
				for c: Vector2i in board.entity_cells():
					var e: Dictionary = board.entity_at(c)
					if String(e["type"]) == "npc":
						var want: String = String(((e["params"] as Dictionary)["accepts"] as Array)[0])
						out.append({"type": "deliver", "item": want, "to_entity_id": e["id"], "label_key": "core.studio.goal.give_%s" % want})
	if goals.has(&"flag"):
		out.append({"type": "reach"})                     # 칸을 적지 않음 = 아무 깃발(마지막 목표로)
	return out


## 힌트 3단계(STUDIO.md 3.6절): ① 목표 한 줄 ② 풀이에 쓴 블록 ③ 풀이의 앞부분(par의 절반까지 — 검사 규칙과 같음)
static func _hints(goals: Array[StringName], palette: Array[String], solution: Dictionary) -> Array[Dictionary]:
	var first: StringName = &"flag"                      # 깃발은 언제나 마지막에 가는 곳 — 다른 목표가 있으면 그것부터 말한다
	for g: StringName in goals:
		if g != &"flag":
			first = g
			break
	var out: Array[Dictionary] = [{"level": 1, "text_key": "core.studio.hint.%s" % first}]
	if solution.is_empty():
		return out
	var used: Array[String] = []
	for id: String in StageEvaluator.block_ids_of(ProgramModel.from_raw(solution["program"])):
		if palette.has(id):
			used.append(id)
	out.append({"level": 2, "text_key": "core.studio.hint.blocks", "highlight_blocks": used})
	var prefix: int = mini(HINT_PREFIX_MAX, floori(float(int(solution["blocks"])) * 0.5))
	if prefix > 0:
		out.append({"level": 3, "text_key": "core.studio.hint.start", "reveal_solution_prefix": prefix})
	return out


static func _cell(c: Vector2i) -> Array[int]:
	return [c.x, c.y]


# ------------------------------------------------------------------------------------------------ 읽기

## 스테이지 사전 → 판(스튜디오가 만드는 꼴이 아니면 null). 순서: 크기 → 땅 → 높이 → 출발 → 물건 → 이음 → 목표 → 묶음
static func read_board(stage: Dictionary, mechanics: MechanicRegistry, blocks: BlockRegistry) -> StudioBoard:
	var bd: Dictionary = _dict(stage, "board")
	var sz: Variant = _read_cell(bd.get("size", null))
	if sz == null or sz.x < StudioBoard.SIZE_MIN or sz.y < StudioBoard.SIZE_MIN or sz.x > StudioBoard.SIZE_MAX or sz.y > StudioBoard.SIZE_MAX:
		return null
	var b := StudioBoard.new(mechanics)
	b.resize(sz)
	var start: Dictionary = _dict(_dict(stage, "actor"), "start")
	var sc: Variant = _read_cell(start.get("cell", null))
	if sc == null or not b.has_cell(sc) or not StudioBoard.FACINGS.has(str(start.get("facing", ""))):
		return null
	for y: int in range(sz.y):                        # 출발 규칙에 걸리지 않게: 모두 땅으로 → 출발 → 땅 종류
		for x: int in range(sz.x):
			b.place_tile(Vector2i(x, y), &"ground")
	if sc != b.get_start() and b.set_start(sc) != &"":
		return null
	while b.get_facing() != String(start["facing"]):
		b.act(sc, StudioBoard.ACT_TURN)
	if not _read_tiles(b, bd, sz):
		return null
	if not _read_entities(b, stage.get("entities", [])):
		return null
	if not _read_goals(b, _dict(stage, "goals").get("list", null)) or not _read_packs(b, _dict(stage, "palette").get("blocks", null), blocks):
		return null
	b.forget_history()
	return b


static func _read_tiles(b: StudioBoard, bd: Dictionary, sz: Vector2i) -> bool:
	var rows: Variant = bd.get("tiles", null)
	var hs: Variant = bd.get("heights", null)
	if not _rows_ok(rows, sz) or (hs != null and not _rows_ok(hs, sz)):
		return false
	for y: int in range(sz.y):
		for x: int in range(sz.x):
			var tile: Variant = TILE_CHARS.find_key(String((rows as Array)[y])[x])
			if tile == null or b.place_tile(Vector2i(x, y), StringName(String(tile))) != &"":
				return false
			var h: int = String((hs as Array)[y])[x].to_int() if hs != null else 0
			if h > StudioBoard.HEIGHT_MAX:
				return false
			for i: int in range(h):
				if b.change_height(Vector2i(x, y), 1) != &"":
					return false
	return true


static func _rows_ok(rows: Variant, sz: Vector2i) -> bool:
	if not (rows is Array) or (rows as Array).size() != sz.y:
		return false
	return (rows as Array).all(func(r: Variant) -> bool: return r is String and (r as String).length() == sz.x)


static func _read_entities(b: StudioBoard, list: Variant) -> bool:
	if not (list is Array):
		return false
	var cells: Dictionary = {}                        # 파일의 id → 칸(이음은 모두 놓은 뒤에)
	for v: Variant in list:
		var d: Dictionary = v if v is Dictionary else {}
		var c: Variant = _read_cell(d.get("cell", null))
		if c == null or cells.has(d.get("id", null)) or not b.entity_at(c).is_empty() or b.place_entity(c, StringName(str(d.get("type", "")))) != &"":
			return false
		cells[d.get("id", null)] = c
		if not _read_look(b, c, d):
			return false
	for v2: Variant in list:
		var d2: Dictionary = v2
		if String(d2["type"]) != "switch":
			continue
		var links: Variant = _dict(d2, "params").get("links", [])
		if not (links is Array):
			return false
		for id: Variant in links:
			var from: Vector2i = cells[d2.get("id", null)]
			if not cells.has(id) or b.links_of(from).has(cells[id]) or b.toggle_link(from, cells[id]) != &"":
				return false
	return true


## 물건 하나의 모습(방향 · 자물쇠 · 박자 …)을 동작을 돌려 맞춘다 — 없는 값이면 한 바퀴를 돌아도 맞지 않는다(false)
static func _read_look(b: StudioBoard, c: Vector2i, d: Dictionary) -> bool:
	for action: StringName in b.options(c):
		if action == StudioBoard.ACT_LINK:
			continue
		var tries: int = 0
		while not _same_look(b.entity_at(c), d):
			tries += 1
			if tries > 4 or b.act(c, action) != &"":
				return false
	return true


static func _same_look(e: Dictionary, d: Dictionary) -> bool:
	var p: Dictionary = _dict(d, "params")
	match String(e["type"]):
		"bridge":
			return String(e["state"]) == str(d.get("state", "retracted"))
		"timed_platform":
			for k: String in (e["params"] as Dictionary).keys():
				if Ids.to_json_int(p.get(k, null), -1) != int((e["params"] as Dictionary)[k]):
					return false
			return true
		"npc":
			return p.get("accepts", null) is Array and str(p["accepts"]) == str((e["params"] as Dictionary)["accepts"])
	for k2: String in (e["params"] as Dictionary).keys():
		if str(p.get(k2, "")) != str((e["params"] as Dictionary)[k2]):
			return false
	return true


static func _read_goals(b: StudioBoard, list: Variant) -> bool:
	if not (list is Array):
		return false
	var want: Array[StringName] = []
	for v: Variant in list:
		var g: Variant = {"collect_all": &"gem", "activate_all": &"device", "deliver": &"friend", "reach": &"flag"}.get(_dict({"g": v}, "g").get("type", ""), null)
		if g == null:
			return false
		want.append(g)
	for goal: StringName in StudioBoard.GOALS:
		if b.set_goal(goal, want.has(goal)) != &"":
			return false
	return true


static func _read_packs(b: StudioBoard, list: Variant, blocks: BlockRegistry) -> bool:
	if not (list is Array):
		return false
	for id: Variant in list:
		var def: BlockDefinition = blocks.get_block(StringName(str(id)))
		var pack: Variant = null
		for p: StringName in StudioBoard.PACKS:
			if def != null and (PACK_CATEGORIES[p] as Array).has(def.category):
				pack = p
		if pack == null:
			return false
		b.set_pack(pack, true)
	return true


static func _dict(d: Dictionary, key: String) -> Dictionary:
	return d[key] if d.get(key, null) is Dictionary else {}


## [x, y] 정수 두 개 → Vector2i(아니면 null)
static func _read_cell(v: Variant) -> Variant:
	if not (v is Array) or (v as Array).size() != 2 or not Ids.is_json_int((v as Array)[0]) or not Ids.is_json_int((v as Array)[1]):
		return null
	return Vector2i(Ids.to_json_int((v as Array)[0]), Ids.to_json_int((v as Array)[1]))
