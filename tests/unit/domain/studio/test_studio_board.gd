extends GdUnitTestSuite
## StudioBoard(STUDIO.md 2절 · 3.2절 · 3.3절 · 4절) — 놓기 규칙 · 까닭 코드 · 이음 · 목표 저절로 켜짐/꺼짐 · 되돌리기 · 무작위 고치기(완료 기준 S-4).

const Kit := preload("res://tests/support/studio_kit.gd")


func test_new_board_is_playable_as_is() -> void:
	var b: StudioBoard = Kit.board()
	assert_that(b.get_size()).is_equal(Vector2i(6, 5))
	assert_that(b.get_start()).is_equal(Vector2i(0, 4))
	assert_str(b.get_facing()).is_equal("E")
	assert_int(b.count_tiles(&"goal")).is_equal(1)
	assert_bool(b.is_goal_on(&"flag")).is_true()
	assert_bool(b.can_undo()).is_false()


## 놓을 수 있는 17종 = 메커닉 18종에서 연료 전지만 뺀 것(새 메커닉이 생기면 이 시험이 알린다)
func test_pieces_are_every_mechanic_but_fuel() -> void:
	var all: Array[String] = []
	var core: Dictionary = JSON.parse_string(CoreDataLoader.new().read_core_data("mechanics/mechanics.json").text)
	for m: Dictionary in (core["tiles"] as Array) + (core["entities"] as Array):
		all.append(String(m["mechanic_id"]))
	var mine: Array[String] = ["fuel_cell"]
	for s: StringName in StudioBoard.TILES + StudioBoard.ITEMS + StudioBoard.MACHINES:
		mine.append(String(s))
	all.sort()
	mine.sort()
	assert_array(mine).is_equal(all)


## 손 쓰기로 다루는 것은 모두 interact를 만나 봐야 놓을 수 있다(U-ST-2) — mechanics.json과 대조
func test_needs_block_matches_mechanics() -> void:
	for type: StringName in StudioBoard.ITEMS + StudioBoard.MACHINES:
		var def: MechanicDefinition = Kit.mechanics().get_mechanic(type)
		var by_hand: bool = (def.interaction != null and not ((def.interaction as Dictionary)["rules"] as Array).is_empty()) or (def.collect != null and String((def.collect as Dictionary).get("mode", "")) == "interact") \
				or type == &"bridge"
		assert_bool(StudioBoard.NEEDS_BLOCK.get(type, &"") == &"interact").override_failure_message(String(type)).is_equal(by_hand)
	assert_str(String(StudioBoard.NEEDS_BLOCK[&"timed_platform"])).is_equal("wait")


## 세 박자 모두 건널 수 있다 — 외길의 1 ~ 4번째 칸이 구름일 때 진짜 규칙으로 끝까지 훑어서(움직이기 · 기다리기). 1박자만 있는 구름은 아무도 못 건넌다(검토에서 찾음)
func test_every_cloud_rhythm_can_be_crossed() -> void:
	for rhythm: int in range(StudioBoard.RHYTHMS.size()):
		for at: int in range(1, 5):
			var b: StudioBoard = Kit.board()
			b.resize(Vector2i(7, 3))
			b.set_start(Vector2i(0, 1))
			b.place_tile(Vector2i(6, 1), &"goal")
			b.place_tile(Vector2i(5, 0), &"ground")
			for x: int in range(7):
				for y: int in [0, 2]:
					b.place_tile(Vector2i(x, y), &"wall")
			b.place_tile(Vector2i(at, 1), &"void")
			b.place_entity(Vector2i(at, 1), &"timed_platform")
			while b.rhythm_at(Vector2i(at, 1)) != rhythm:
				b.act(Vector2i(at, 1), StudioBoard.ACT_RHYTHM)
			assert_str(String(_way(b, ["move_forward", "turn_left", "turn_right", "wait"]))).override_failure_message("rhythm %d at %d" % [rhythm, at]).is_equal("yes")


## 풀 길 찾기: 막힌 깃발 · 이어지지 않은 다리 · 열쇠 없는 문 = NO(확실함), 이으면 YES. 넘치면 UNKNOWN
func test_solver_knows_dead_boards() -> void:
	var all: Array[String] = ["move_forward", "turn_left", "turn_right", "jump", "wait", "interact"]
	var b: StudioBoard = Kit.board()
	assert_str(String(_way(b, all))).is_equal("yes")
	for c: Vector2i in [Vector2i(4, 0), Vector2i(5, 1)]:
		b.place_tile(c, &"wall")
	assert_str(String(_way(b, all))).is_equal("no")
	b.place_entity(Vector2i(4, 0), &"door")                                   # 벽 자리 — 놓이지 않음
	b.place_tile(Vector2i(4, 0), &"ground")
	b.place_entity(Vector2i(4, 0), &"door")
	assert_str(String(_way(b, all))).is_equal("no")                           # 열쇠가 없다
	b.place_entity(Vector2i(2, 2), &"key")
	assert_str(String(_way(b, all))).is_equal("yes")
	assert_str(String(_way(b, ["move_forward", "turn_left", "turn_right"]))).is_equal("no")   # 손을 쓸 수 없으면 못 연다
	b.place_tile(Vector2i(4, 0), &"water")
	b.place_entity(Vector2i(4, 0), &"bridge")
	b.place_entity(Vector2i(2, 1), &"switch")
	assert_str(String(_way(b, all))).is_equal("no")
	b.toggle_link(Vector2i(2, 1), Vector2i(4, 0))
	assert_str(String(_way(b, all))).is_equal("yes")
	b.resize(Vector2i(8, 8))
	for x: int in range(8):
		b.place_entity(Vector2i(x, 6), &"gem")
	assert_str(String(_way(b, all))).is_equal("unknown")


static func _way(b: StudioBoard, palette: Array[String]) -> StringName:
	var s := StudioSolver.new(Kit.parse(StudioStageBuilder.build(b, "st_00000001", &"", &"", palette, {})), palette, Kit.mechanics())
	while s.answer == StudioSolver.LOOKING:
		s.step(100)
	return s.answer


func test_wrong_places_say_why_and_change_nothing() -> void:
	for row: Array in [
		["gem", "water", "needs_ground"], ["gem", "wall", "needs_ground"], ["npc", "goal", "needs_ground"], ["bridge", "ground", "needs_gap"],
		["timed_platform", "ground", "needs_void"], ["timed_platform", "water", "needs_void"], ["switch", "void", "needs_ground"]]:
		var b: StudioBoard = Kit.board()
		var c := Vector2i(2, 2)
		assert_str(String(b.place_tile(c, StringName(row[1])))).override_failure_message(str(row)).is_empty()
		var before: Dictionary = _dict(b)
		assert_str(String(b.place_entity(c, StringName(row[0])))).override_failure_message(str(row)).is_equal(row[2])
		assert_dict(_dict(b)).override_failure_message(str(row)).is_equal(before)


func test_start_cell_is_protected() -> void:
	var b: StudioBoard = Kit.board()
	for tile: StringName in [&"wall", &"water", &"void"]:
		assert_str(String(b.place_tile(b.get_start(), tile))).is_equal("start_here")
	assert_str(String(b.place_entity(b.get_start(), &"coin"))).is_equal("start_here")
	b.place_tile(Vector2i(1, 1), &"water")
	assert_str(String(b.set_start(Vector2i(1, 1)))).is_equal("start_needs_ground")
	b.place_entity(Vector2i(3, 3), &"gem")
	assert_str(String(b.set_start(Vector2i(3, 3)))).is_empty()                # 물건은 치우고 선다
	assert_dict(b.entity_at(Vector2i(3, 3))).is_empty()
	assert_str(String(b.set_start(Vector2i(3, 3)))).is_empty()                # 같은 칸 = 돌기
	assert_str(b.get_facing()).is_equal("S")


## 한 칸에 하나 — 새것으로 바뀐다. 땅을 바꾸면 거기 있을 수 없는 물건은 사라진다. 땅이 아니면 높이도 사라진다
func test_replacing_and_repainting() -> void:
	var b: StudioBoard = Kit.board()
	var c := Vector2i(2, 2)
	b.place_entity(c, &"gem")
	b.place_entity(c, &"coin")
	assert_str(String(b.entity_at(c)["type"])).is_equal("coin")
	b.place_tile(c, &"goal")
	assert_str(String(b.entity_at(c)["type"])).is_equal("coin")               # 깃발 위에도 되는 것은 남는다
	assert_str(String(b.change_height(c, 1))).is_empty()
	b.place_tile(c, &"water")
	assert_dict(b.entity_at(c)).is_empty()
	assert_int(b.height_at(c)).is_equal(0)
	assert_str(String(b.change_height(c, 1))).is_equal("height_needs_ground")
	assert_str(String(b.erase(c))).is_empty()
	assert_str(String(b.tile_at(c))).is_equal("ground")
	b.change_height(c, 1)
	b.change_height(c, 1)
	assert_str(String(b.change_height(c, 1))).is_equal("height_end")


func test_goals_follow_the_board() -> void:
	var b: StudioBoard = Kit.board()
	var dropped: Array[StringName] = []
	b.goal_dropped.connect(func(g: StringName) -> void: dropped.append(g))
	assert_str(String(b.set_goal(&"gem", true))).is_equal("goal_needs_piece")
	b.place_entity(Vector2i(2, 2), &"gem")
	assert_bool(b.is_goal_on(&"gem")).is_true()                               # 처음 놓으면 저절로
	b.set_goal(&"gem", false)
	b.place_entity(Vector2i(3, 2), &"gem")
	assert_bool(b.is_goal_on(&"gem")).is_false()                              # 끈 것을 다시 켜지 않는다
	b.place_entity(Vector2i(1, 1), &"npc")
	assert_bool(b.can_pick_goal(&"friend")).is_false()
	assert_str(String(b.missing_gift())).is_equal("package")
	b.place_entity(Vector2i(1, 2), &"package")
	assert_bool(b.is_goal_on(&"friend")).is_true()
	b.place_tile(Vector2i(5, 0), &"ground")                                   # 깃발을 지움 — 검사기가 못 잡는 자리(STUDIO.md 4절)
	assert_bool(b.is_goal_on(&"flag")).is_false()
	b.erase(Vector2i(1, 2))
	assert_array(dropped).is_equal([&"flag", &"friend"] as Array[StringName])


func test_links() -> void:
	var b: StudioBoard = Kit.board()
	var sw := Vector2i(1, 1)
	var door := Vector2i(3, 1)
	b.place_entity(sw, &"switch")
	b.place_entity(door, &"door")
	b.place_entity(Vector2i(2, 2), &"coin")
	assert_str(String(b.toggle_link(sw, Vector2i(2, 2)))).is_equal("link_needs_machine")
	assert_str(String(b.toggle_link(door, sw))).is_equal("outside")
	assert_str(String(b.toggle_link(sw, door))).is_empty()
	assert_array(b.links_of(sw)).is_equal([door] as Array[Vector2i])
	assert_str(String((b.entity_at(door)["params"] as Dictionary)["requires_item"])).is_equal("none")   # 스위치로 여는 문
	b.erase(door)
	assert_array(b.links_of(sw)).is_empty()                                   # 이은 것이 사라지면 이음도
	b.undo()
	assert_array(b.links_of(sw)).is_equal([door] as Array[Vector2i])
	b.toggle_link(sw, door)
	assert_array(b.links_of(sw)).is_empty()


## 열쇠와 스위치가 섞이지 않는다: 이은 문을 열쇠 문으로 바꾸면 이음이 끊긴다
func test_key_door_is_not_linked() -> void:
	var b: StudioBoard = Kit.board()
	b.place_entity(Vector2i(1, 1), &"switch")
	b.place_entity(Vector2i(3, 1), &"door")
	b.toggle_link(Vector2i(1, 1), Vector2i(3, 1))
	b.act(Vector2i(3, 1), StudioBoard.ACT_LOCK)
	assert_str(String((b.entity_at(Vector2i(3, 1))["params"] as Dictionary)["requires_item"])).is_equal("key")
	assert_array(b.links_of(Vector2i(1, 1))).is_empty()


func test_every_action_goes_round() -> void:
	var b: StudioBoard = Kit.board()
	b.place_tile(Vector2i(1, 0), &"water")
	b.place_tile(Vector2i(2, 0), &"void")
	var rounds: Dictionary = {}
	for row: Array in [[Vector2i(1, 0), &"bridge", 2], [Vector2i(2, 0), &"timed_platform", 3], [Vector2i(1, 2), &"door", 2],
			[Vector2i(2, 2), &"conveyor", 4], [Vector2i(3, 2), &"npc", 3], [Vector2i(4, 2), &"obstacle", 2]]:
		assert_str(String(b.place_entity(row[0], row[1]))).is_empty()
		var action: StringName = b.options(row[0])[0]
		var first: Dictionary = b.entity_at(row[0])
		var n: int = 0
		while n == 0 or b.entity_at(row[0]) != first:
			assert_str(String(b.act(row[0], action))).is_empty()
			n += 1
			assert_int(n).is_less(9)
		rounds[row[1]] = n
		assert_int(n).override_failure_message(str(row[1])).is_equal(row[2])
	assert_array(b.options(b.get_start())).is_equal([StudioBoard.ACT_TURN] as Array[StringName])
	assert_array(b.options(Vector2i(4, 4))).is_empty()


func test_resize_keeps_what_fits_and_undo_brings_it_back() -> void:
	var b: StudioBoard = Kit.board()
	b.place_entity(Vector2i(5, 4), &"gem")
	b.set_start(Vector2i(4, 4))
	var before: Dictionary = _dict(b)
	assert_str(String(b.resize(Vector2i(3, 3)))).is_empty()
	assert_dict(b.entity_at(Vector2i(5, 4))).is_empty()
	assert_bool(b.has_cell(b.get_start())).is_true()
	assert_bool(b.is_goal_on(&"flag")).is_false()                             # 깃발도 잘려 나감
	assert_str(String(b.resize(Vector2i(2, 3)))).is_equal("size_end")
	assert_str(String(b.resize(Vector2i(9, 3)))).is_equal("size_end")
	b.undo()
	assert_dict(_dict(b)).is_equal(before)
	assert_str(String(b.resize(Vector2i(8, 8)))).is_empty()
	assert_str(String(b.tile_at(Vector2i(7, 7)))).is_equal("ground")


## 아이가 끈 목표는 물건을 지웠다 다른 곳에 놓아도 저절로 켜지지 않는다(처음 놓을 때만 켠다)
func test_goal_switched_off_by_hand_stays_off() -> void:
	var b: StudioBoard = Kit.board()
	b.place_entity(Vector2i(2, 2), &"gem")
	assert_bool(b.is_goal_on(&"gem")).is_true()
	b.set_goal(&"gem", false)
	b.erase(Vector2i(2, 2))
	b.place_entity(Vector2i(3, 3), &"gem")
	assert_bool(b.is_goal_on(&"gem")).is_false()
	b.set_goal(&"gem", true)
	b.erase(Vector2i(3, 3))
	b.place_entity(Vector2i(2, 2), &"gem")
	assert_bool(b.is_goal_on(&"gem")).is_true()


## 판 화면의 ↶는 판만 되돌린다: 다른 쪽에서 끈 목표 · 켠 묶음은 그대로, 되돌려서 돌아온 깃발의 목표는 그 판에서처럼
func test_undo_leaves_goals_and_packs_alone() -> void:
	var b: StudioBoard = Kit.board()
	b.place_entity(Vector2i(2, 2), &"gem")
	b.place_tile(Vector2i(1, 1), &"wall")
	b.set_goal(&"gem", false)
	b.set_pack(&"loop", true)
	b.undo()
	assert_str(String(b.tile_at(Vector2i(1, 1)))).is_equal("ground")
	assert_bool(b.is_goal_on(&"gem")).is_false()
	assert_bool(b.is_pack_on(&"loop")).is_true()
	b.place_tile(Vector2i(5, 0), &"ground")
	assert_bool(b.is_goal_on(&"flag")).is_false()
	b.undo()
	assert_bool(b.is_goal_on(&"flag")).is_true()
	b.undo()
	assert_bool(b.is_goal_on(&"gem")).is_false()
	b.redo()
	assert_str(String(b.entity_at(Vector2i(2, 2))["type"])).is_equal("gem")
	assert_bool(b.is_goal_on(&"gem")).is_false()                              # 끈 채로 돌아온다
	b.set_goal(&"flag", false)
	assert_bool(b.can_undo()).is_true()


## 끌어서 칠하기 = 한 번에 되돌리기
func test_stroke_is_one_undo() -> void:
	var b: StudioBoard = Kit.board()
	var before: Dictionary = _dict(b)
	b.begin_stroke()
	for x: int in range(1, 5):
		b.place_tile(Vector2i(x, 2), &"wall")
	b.end_stroke()
	assert_int(b.count_tiles(&"wall")).is_equal(4)
	b.undo()
	assert_dict(_dict(b)).is_equal(before)
	assert_bool(b.can_undo()).is_false()
	b.redo()
	assert_int(b.count_tiles(&"wall")).is_equal(4)
	b.begin_stroke()
	b.end_stroke()
	assert_bool(b.can_redo()).is_false()
	b.undo()
	assert_dict(_dict(b)).is_equal(before)


func test_undo_is_capped_at_fifty() -> void:
	var b: StudioBoard = Kit.board()
	for i: int in range(60):
		b.place_tile(Vector2i(2, 2), &"wall" if i % 2 == 0 else &"ground")
	var n: int = 0
	while b.undo():
		n += 1
	assert_int(n).is_equal(StudioBoard.UNDO_MAX)


## S-4: 아무렇게나 1,000번 — 멈추지 않고, 언제나 규칙에 맞는 판이고(검사 오류 = 아직 풀지 않음 · 목표 없음 · 벌써 성공뿐), 되돌리면 앞과 같고,
## 쓰고 읽은 판이 같다. 씨앗 고정 10벌 × 100번
func test_random_edits_always_leave_a_legal_board() -> void:
	var rng := RandomNumberGenerator.new()
	var rules := StageRules.new(Kit.mechanics(), Kit.blocks(), null, CoreInfo.core_version())
	var allowed: Array[StringName] = [&"STAGE_NO_THREE_STAR_SOLUTION", &"STAGE_GOALS_PRESATISFIED"]
	var bad := PackedStringArray()
	var done: int = 0
	for round_no: int in range(10):
		rng.seed = 20261223 + round_no
		var b: StudioBoard = Kit.board()
		for i: int in range(100):
			var before: Dictionary = _dict(b)
			var could: bool = b.can_undo()
			var why: StringName = _random_edit(b, rng)
			done += 1
			if why != &"" and _dict(b) != before:
				bad.append("round %d edit %d refused (%s) but changed" % [round_no, i, why])
			if _dict(b) != before and not _only_switches(before, _dict(b)):   # 목표 · 묶음은 되돌리기에 들지 않는다
				b.undo()
				if _board_only(_dict(b)) != _board_only(before):
					bad.append("round %d edit %d undo differs" % [round_no, i])
				b.redo()
			elif why == &"" and b.can_undo() != could:
				bad.append("round %d edit %d made an empty undo step" % [round_no, i])
			var d: Dictionary = _dict(b)
			var issues: Array[SchemaIssue] = []
			var stage: StageDefinition = StageDefinition.parse(d, issues, StudioStageBuilder.NAMESPACE)
			issues.append_array(rules.check(stage))
			for s: SchemaIssue in issues:
				if s.is_error() and not allowed.has(s.code) and not (s.code == &"STAGE_GOAL_INVALID" and StudioStageBuilder.goals_on(b).is_empty()):
					bad.append("round %d edit %d: %s %s" % [round_no, i, s.code, s.message])
			var again: StudioBoard = StudioStageBuilder.read_board(JSON.parse_string(JSON.stringify(d)), Kit.mechanics(), Kit.blocks())
			if again == null or _plain(_dict(again)) != _plain(d):
				bad.append("round %d edit %d: read back differs" % [round_no, i])
	assert_int(done).is_equal(1000)
	assert_array(Array(bad.slice(0, 10))).override_failure_message("\n".join(bad.slice(0, 10))).is_empty()


func _random_edit(b: StudioBoard, rng: RandomNumberGenerator) -> StringName:
	var sz: Vector2i = b.get_size()
	var c := Vector2i(rng.randi_range(-1, sz.x), rng.randi_range(-1, sz.y))
	match rng.randi_range(0, 11):
		0, 1, 2:
			return b.place_tile(c, StudioBoard.TILES[rng.randi_range(0, 4)])
		3, 4, 5:
			var all: Array[StringName] = StudioBoard.ITEMS + StudioBoard.MACHINES
			return b.place_entity(c, all[rng.randi_range(0, all.size() - 1)])
		6:
			return b.erase(c)
		7:
			return b.set_start(c)
		8:
			return b.change_height(c, 1 if rng.randf() < 0.7 else -1)
		9:
			return b.resize(sz + Vector2i(rng.randi_range(-1, 1), rng.randi_range(-1, 1)))
		10:
			var cells: Array[Vector2i] = b.entity_cells()
			if cells.is_empty():
				return b.set_pack(StudioBoard.PACKS[rng.randi_range(0, 4)], rng.randf() < 0.5)
			var from: Vector2i = cells[rng.randi_range(0, cells.size() - 1)]
			var to: Vector2i = cells[rng.randi_range(0, cells.size() - 1)]
			return b.toggle_link(from, to)
	var at: Array[Vector2i] = b.entity_cells()
	var pick: Vector2i = at[rng.randi_range(0, at.size() - 1)] if not at.is_empty() else b.get_start()
	var opts: Array[StringName] = b.options(pick)
	return b.act(pick, opts[0]) if not opts.is_empty() else b.set_goal(StudioBoard.GOALS[rng.randi_range(0, 3)], rng.randf() < 0.5)


## 판만(목표 · 블록 묶음과 그것을 따라가는 글 키는 뺀다)
static func _board_only(d: Dictionary) -> String:
	return JSON.stringify([d["board"], d["entities"], d["actor"]], "", true)


static func _only_switches(a: Dictionary, b: Dictionary) -> bool:
	return _board_only(a) == _board_only(b)


static func _dict(b: StudioBoard) -> Dictionary:
	return StudioStageBuilder.build(b, "st_00000001", &"", &"", StudioStageBuilder.palette_blocks(b, Kit.blocks()), {})


## 물건 id는 읽을 때 새로 매긴다 → 자리(칸)로 바꿔 비교
static func _plain(d: Dictionary) -> String:
	var out: Dictionary = d.duplicate(true)
	var where: Dictionary = {}
	for e: Dictionary in out["entities"]:
		where[e["id"]] = str(e["cell"])
	for e2: Dictionary in out["entities"]:
		e2["id"] = where[e2["id"]]
		if e2.has("params") and (e2["params"] as Dictionary).has("links"):
			e2["params"]["links"] = (e2["params"]["links"] as Array).map(func(x: String) -> String: return where[x])
	for g: Dictionary in (out["goals"] as Dictionary)["list"]:
		if g.has("to_entity_id"):
			g["to_entity_id"] = where[g["to_entity_id"]]
	return JSON.stringify(out, "", true)
