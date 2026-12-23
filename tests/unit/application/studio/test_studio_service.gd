extends GdUnitTestSuite
## StudioService(STUDIO.md 5절 · 4절) — 새로 만들기 · 자동 저장 · 다시 읽기 · 검사 · 풀이 확인 · 완성 · 복사 · 지우기 · 깨진 파일 20가지(S-7). 실제 Core 데이터 +
## 제품 조립(CompositionRoot) · 저장소와 선반은 메모리 대역.

const Kit := preload("res://tests/support/studio_kit.gd")

var _clock: FakeClock = null
var _storage: InMemorySaveStorage = null
var _shelf: InMemoryStudioShelf = null
var _s: AppServices = null


func before_test() -> void:
	_clock = FakeClock.new()
	_storage = InMemorySaveStorage.new(_clock)
	_shelf = InMemoryStudioShelf.new(_storage)
	_s = _boot()


func after_test() -> void:
	_s.dispose()


func _boot() -> AppServices:
	var s: AppServices = TestServices.build({"core_data": CoreDataLoader.new(), "clock": _clock, "save_storage": _storage, "studio_shelf": _shelf,
			"module_sources": [ResModuleSource.new("res://modules")]})
	s.modules.discover_all()
	s.save.load_or_create()
	for id: String in ["move_forward", "turn_left", "turn_right", "interact"]:
		s.progression.mark_seen(&"block", StringName(id))
	return s


func _again() -> StudioService:
	_s.studio.flush()
	_s.save.flush()
	_s.dispose()
	_s = _boot()
	return _s.studio


## 새 판에 풀이를 담고 이름을 지어 완성한다(퍼즐 화면 없이 — 흐름은 통합 시험)
func _finished() -> StudioDoc:
	assert_bool(_s.studio.create().ok).is_true()
	var doc: StudioDoc = _s.studio.current
	doc.solution = {"program": Kit.fresh_solution(), "blocks": 99, "commands": 99}
	assert_str(String(_s.studio.touch())).is_equal("kept")
	assert_bool(_s.studio.finish(&"winding", &"treasure_path").ok).is_true()
	return doc


func test_create_edit_autosave_and_read_back() -> void:
	var st: StudioService = _s.studio
	assert_bool(st.create().ok).is_true()
	var id: String = st.current.studio_id
	assert_bool(StudioDoc.is_id(id)).is_true()
	assert_int(st.count()).is_equal(0)                                        # 손대기 전에는 파일이 없다(그냥 나가면 '이름 없는 판'이 쌓이지 않게)
	assert_str(String(st.touch())).is_equal("none")
	st.flush()
	assert_bool(_storage.has_file("studio/%s.json" % id)).is_true()
	st.current.board.place_entity(Vector2i(2, 2), &"gem")
	assert_str(String(st.touch())).is_equal("none")
	var text: String = _storage.read_text(StringName(id)).text
	st.poll()
	assert_str(_storage.read_text(StringName(id)).text).is_equal(text)        # 1초 전에는 쓰지 않는다
	_clock.advance(StudioService.SAVE_DEBOUNCE_MS)
	st.poll()
	assert_str(_storage.read_text(StringName(id)).text).contains("\"gem\"")
	var st2: StudioService = _again()
	var es: Array[StudioEntry] = st2.list_entries()
	assert_int(es.size()).is_equal(1)
	assert_bool(es[0].readable and not es[0].ready).is_true()
	assert_str(es[0].title_key).is_equal("core.studio.untitled")
	assert_bool(st2.open(id).ok).is_true()
	assert_str(String(st2.current.board.entity_at(Vector2i(2, 2)).get("type", ""))).is_equal("gem")
	assert_bool(st2.current.board.can_undo()).is_false()


## 풀이는 다시 돌려서 센다(99 → 실제 3블록 · 10걸음), 완성하면 별 3개 기록
func test_finish_and_reopen() -> void:
	var doc: StudioDoc = _finished()
	assert_int(doc.solution["blocks"]).is_equal(3)
	assert_int(doc.solution["commands"]).is_equal(10)
	var st: StudioService = _again()
	var e: StudioEntry = st.list_entries()[0]
	assert_bool(e.ready).is_true()
	assert_int(e.best_stars).is_equal(3)
	assert_str(e.title_key).is_equal("core.studio.title")
	assert_dict(e.title_args).is_equal({"look": "core.studio.look.winding", "place": "core.studio.place.treasure_path"})
	assert_bool(st.open(doc.studio_id).ok).is_true()
	assert_bool(st.current.is_ready()).is_true()
	var stage: StageDefinition = st.playable_stage(StudioService.PLAY)
	assert_int(stage.par_blocks()).is_equal(3)
	assert_int((stage.to_dict()["hints"] as Array).size()).is_equal(3)


## 섬 스테이지와 같은 FULL 검사(기준 해답까지)를 통과한다
func test_a_finished_stage_passes_the_full_stage_check() -> void:
	var doc: StudioDoc = _finished()
	var stage: StageDefinition = Kit.parse(doc.stage_dict())
	var checker := StageSolutionChecker.new(Kit.blocks(), Kit.mechanics(), ExecutionLimits.core_defaults(), HeadlessRunner.new(Kit.blocks(), Kit.mechanics()))
	assert_array(checker.check(stage).map(func(i: ModuleIssue) -> String: return "%s %s" % [i.code, i.message])).is_empty()


## 고친 뒤 옛 풀이: 그대로 되면 완성 유지, 안 되면 '만드는 중'
func test_editing_keeps_or_drops_the_solution() -> void:
	var doc: StudioDoc = _finished()
	doc.board.place_tile(Vector2i(2, 1), &"wall")                             # 길 밖
	assert_str(String(_s.studio.touch())).is_equal("kept")
	assert_bool(doc.is_ready()).is_true()
	doc.board.place_tile(Vector2i(3, 4), &"water")                            # 길 위
	assert_str(String(_s.studio.touch())).is_equal("needs_solve")
	assert_bool(doc.is_ready() or not doc.solution.is_empty() or not doc.best.is_empty()).is_false()
	assert_bool(_s.studio.finish(&"fun", &"maze").has_error_code(&"studio_not_solved")).is_true()
	assert_object(_s.studio.playable_stage(StudioService.PLAY)).is_null()
	assert_object(_s.studio.playable_stage(StudioService.PROVE)).is_not_null()


## 완료 기준 S-2: 놓을 수 있는 17종과 목표 4종 — 하나하나를 외길에 끼운 판을, 진짜 규칙으로 찾은 풀이로 완성하고, 껐다 켜도 완성 그대로다
func test_every_piece_and_goal_can_be_finished() -> void:
	for id: String in ["wait", "jump", "move_backward"]:
		_s.progression.mark_seen(&"block", StringName(id))
	# 이름 → [길 (x, 1)의 것들 · 옆길 (x, 0)의 것들 · 켜져 있어야 하는 목표들]
	var boards: Dictionary = {
		"ground(높은 칸)": [{3: &"raised"}, {}, [&"flag"]],
		"wall": [{3: &"wall"}, {2: &"ground", 3: &"ground", 4: &"ground"}, [&"flag"]],
		"water": [{3: &"water"}, {2: &"ground", 3: &"ground", 4: &"ground"}, [&"flag"]],
		"void": [{3: &"void"}, {2: &"ground", 3: &"ground", 4: &"ground"}, [&"flag"]],
		"gem": [{3: &"gem"}, {}, [&"flag", &"gem"]],
		"coin": [{3: &"coin"}, {}, [&"flag"]],
		"obstacle": [{3: &"obstacle"}, {2: &"ground", 3: &"ground", 4: &"ground"}, [&"flag"]],
		"key + door": [{2: &"key", 4: &"door"}, {}, [&"flag"]],
		"package + npc": [{2: &"package"}, {4: &"npc"}, [&"flag", &"friend"]],
		"switch + bridge": [{2: &"switch", 4: &"bridge"}, {}, [&"flag"]],
		"switch + door": [{2: &"switch", 4: &"door"}, {}, [&"flag"]],
		"device": [{3: &"device"}, {}, [&"flag", &"device"]],
		"conveyor": [{3: &"conveyor"}, {}, [&"flag"]],
		"timed_platform": [{3: &"timed_platform"}, {}, [&"flag"]],
		"목표 넷": [{1: &"gem", 2: &"package", 5: &"device"}, {4: &"npc"}, [&"flag", &"gem", &"device", &"friend"]],
	}
	var used: Dictionary = {&"goal": true}
	var finished: Dictionary = {}
	for name_: String in boards.keys():
		assert_bool(_s.studio.create().ok).is_true()
		var b: StudioBoard = _s.studio.current.board
		b.resize(Vector2i(7, 3))
		b.set_start(Vector2i(0, 1))
		b.place_tile(Vector2i(6, 1), &"goal")
		for x: int in range(7):
			for y: int in [0, 2]:
				b.place_tile(Vector2i(x, y), &"wall")
		for lane: int in [0, 1]:
			var row: Dictionary = boards[name_][1 - lane]
			for x: int in row.keys():
				_put(b, Vector2i(x, lane), row[x])
				used[row[x]] = true
		var goals: Array[StringName] = StudioStageBuilder.goals_on(b)
		for g: StringName in boards[name_][2]:
			assert_bool(goals.has(g)).override_failure_message("%s: goal %s is not on" % [name_, g]).is_true()
		_link_all(b)
		_s.studio.touch()
		var way: Array = _find_way(_s.studio.current)
		assert_array(way).override_failure_message("%s: no way" % name_).is_not_empty()
		_s.studio.current.solution = {"program": Kit.program(way), "blocks": 99, "commands": 99}
		assert_str(String(_s.studio.touch())).override_failure_message("%s: the real runner refuses %s" % [name_, way]).is_equal("kept")
		assert_bool(_s.studio.finish(&"fun", &"maze").ok).is_true()
		finished[_s.studio.current.studio_id] = name_
	used.erase(&"raised")
	used[&"ground"] = true
	for piece: StringName in StudioBoard.TILES + StudioBoard.ITEMS + StudioBoard.MACHINES:
		assert_bool(used.has(piece)).override_failure_message("%s is on no board of this test" % piece).is_true()
	var st: StudioService = _again()
	for id: String in finished.keys():
		assert_bool(st.open(id).ok and st.current.is_ready()).override_failure_message("%s after a restart" % finished[id]).is_true()


static func _put(b: StudioBoard, c: Vector2i, what: StringName) -> void:
	if StudioBoard.TILES.has(what):
		assert(b.place_tile(c, what) == &"")
		return
	b.place_tile(c, &"water" if what == &"bridge" else (&"void" if what == &"timed_platform" else &"ground"))
	if what == &"raised":
		assert(b.change_height(c, 1) == &"")
	else:
		assert(b.place_entity(c, what) == &"")


static func _link_all(b: StudioBoard) -> void:
	for from: Vector2i in b.entity_cells():
		for to: Vector2i in b.entity_cells():
			if String(b.entity_at(from)["type"]) == "switch" and b.can_link_to(to):
				b.toggle_link(from, to)


## 진짜 보드 규칙으로 가장 짧은 길을 찾아 블록 차례로(StudioSolver와 같은 훑기 + 온 길 적기)
static func _find_way(doc: StudioDoc) -> Array:
	var sim: BoardSimulation = BoardSimulation.from_stage(Kit.parse(doc.stage_dict()), Kit.mechanics()).value
	var open: Array = [[sim.snapshot(), []]]
	var seen: Dictionary = {sim.state_key(): true}
	while not open.is_empty() and seen.size() < 6000:
		var at: Array = open.pop_front()
		for id: String in doc.palette:
			if not StudioSolver.COMMANDS.has(id):
				continue
			sim.restore(at[0])
			var c := Command.new()
			c.command = (StudioSolver.COMMANDS[id] as Array)[0]
			c.args = (StudioSolver.COMMANDS[id] as Array)[1]
			if sim.apply_command(c).status == &"failed":
				continue
			var way: Array = (at[1] as Array) + [[id, 1] if id.begins_with("move_") else [id]]
			if sim.evaluate_goals().all(func(g: GoalStatus) -> bool: return g != null and g.satisfied):
				return way
			if not seen.has(sim.state_key()):
				seen[sim.state_key()] = true
				open.append([sim.snapshot(), way])
	return []


## 저장이 한 번 실패해도 될 때까지 다시 쓴다(전에는 다시 쓰지 않아, 디스크가 돌아온 뒤에도 고친 것을 잃었다)
func test_failed_save_is_tried_again() -> void:
	var doc: StudioDoc = _finished()
	var id: String = doc.studio_id
	doc.board.place_entity(Vector2i(2, 2), &"coin")
	_s.studio.touch()
	_storage.fail_next_write()
	_clock.advance(StudioService.SAVE_DEBOUNCE_MS)
	_s.studio.poll()
	assert_bool(_s.studio.has_save_failed()).is_true()
	assert_str(_storage.get_text(StringName(id))).not_contains("\"coin\"")
	_s.studio.poll()                                                          # 곧바로 또 쓰지는 않는다
	assert_bool(_s.studio.has_save_failed()).is_true()
	_clock.advance(StudioService.SAVE_RETRY_MS)
	_s.studio.poll()
	assert_bool(_s.studio.has_save_failed()).is_false()
	assert_str(_storage.get_text(StringName(id))).contains("\"coin\"")


## 실패한 채 다른 것을 열어도, 앱을 끌 때도 잊지 않는다
func test_failed_save_survives_switching_and_quitting() -> void:
	var first: StudioDoc = _finished()
	var second: StudioDoc = _finished()
	assert_bool(_s.studio.open(first.studio_id).ok).is_true()
	first.board.place_entity(Vector2i(2, 2), &"coin")
	_s.studio.touch()
	_storage.fail_next_write()
	_storage.fail_next_write()
	_s.studio.flush()
	assert_bool(_s.studio.open(second.studio_id).ok).is_true()
	second.board.place_entity(Vector2i(3, 3), &"coin")
	_s.studio.touch()
	assert_bool(_s.studio.has_save_failed()).is_true()
	assert_object(_s.studio.open(first.studio_id).value).is_same(first)       # 디스크의 옛것이 아니라 고치던 것
	assert_int(_s.studio.flush()).is_equal(OK)
	var st: StudioService = _again()
	for id: String in [first.studio_id, second.studio_id]:
		st.open(id)
		assert_int(st.current.board.count_of(&"coin")).override_failure_message(id).is_equal(1)


## 못 만든 사본은 나중에 저절로 생기지 않는다
func test_failed_copy_does_not_appear_later() -> void:
	var doc: StudioDoc = _finished()
	_storage.fail_next_write()
	assert_bool(_s.studio.duplicate_doc(doc.studio_id).ok).is_false()
	assert_bool(_s.studio.has_save_failed()).is_false()
	_clock.advance(StudioService.SAVE_RETRY_MS)
	_s.studio.poll()
	assert_int(_s.studio.count()).is_equal(1)


## 쉬지 않고 고쳐도 5초에 한 번은 저장한다(전에는 1초보다 빨리 계속 고치면 한 번도 저장하지 않았다)
func test_busy_hands_are_saved_too() -> void:
	_s.studio.create()
	var id: String = _s.studio.current.studio_id
	for i: int in range(12):
		_s.studio.current.board.place_tile(Vector2i(1, 1), &"wall" if i % 2 == 0 else &"ground")
		_s.studio.touch()
		_clock.advance(500)
		_s.studio.poll()
	assert_bool(_storage.has_file("studio/%s.json" % id)).is_true()


## 이름을 바꾸는 사이에 꺼지면 .bak(앞것)과 .tmp(새것)만 남는다 → 새것을 읽고, 다음 저장에서 제자리로
func test_stop_between_renames_is_recovered() -> void:
	var doc: StudioDoc = _finished()
	var id := StringName(doc.studio_id)
	doc.board.place_entity(Vector2i(2, 2), &"coin")
	_s.studio.touch()
	_s.studio.flush()
	var rel: String = SaveFileNames.primary_name(id)
	_storage.files[rel + ".tmp"] = _storage.files[rel]
	_storage.files.erase(rel)
	var st: StudioService = _again()
	assert_int(st.list_entries().size()).is_equal(1)
	assert_bool(st.list_entries()[0].ready).is_true()
	st.open(String(id))
	assert_int(st.current.board.count_of(&"coin")).is_equal(1)
	st.touch()
	assert_int(st.flush()).is_equal(OK)
	assert_bool(_storage.has_file(rel)).is_true()
	_storage.put_text(id, SaveStoragePort.Copy.TEMP, "{\"format\": \"boko.stu")       # 쓰다 만 TEMP는 건너뛰고 앞것
	_storage.files.erase(rel)
	st = _again()
	assert_bool(st.list_entries()[0].readable).is_true()


## 원본이 깨지고 앞것만 성한 스테이지를 지웠다 되살려도 읽을 수 있다 · 1초 안에 고친 것도 되살아난다
func test_undo_of_delete_brings_everything_back() -> void:
	var doc: StudioDoc = _finished()
	var id := StringName(doc.studio_id)
	doc.board.place_entity(Vector2i(2, 2), &"coin")
	_s.studio.touch()
	assert_int(_s.studio.remove(String(id))).is_equal(OK)
	assert_int(_s.studio.count()).is_equal(0)
	assert_int(_s.studio.undo_remove(String(id))).is_equal(OK)
	_s.studio.open(String(id))
	assert_int(_s.studio.current.board.count_of(&"coin")).is_equal(1)
	var st: StudioService = _again()
	_storage.put_text(id, SaveStoragePort.Copy.PRIMARY, "broken")
	assert_bool(st.list_entries()[0].readable).is_true()
	st.remove(String(id))
	st.undo_remove(String(id))
	assert_bool(st.list_entries()[0].readable).is_true()


## 해 보기는 목록의 차례를 바꾸지 않는다 · 짧게 푼 뒤 길게 풀면 '더 짧은 길' 권유가 사라진다
func test_playing_is_not_editing() -> void:
	var doc: StudioDoc = _finished()
	var made: int = doc.updated_at
	_clock.advance(60000)
	_s.stage_manager.open_studio_stage(_s.studio.playable_stage(StudioService.PLAY))
	for blocks: int in [2, 9]:
		var r := StageResult.new()
		r.success = true
		r.stars = 3 if blocks == 2 else 1
		r.blocks_used = blocks
		r.commands_executed = 9
		_s.stage_manager.stage_evaluated.emit(r, null)
		assert_bool(_s.studio.better_solution.is_empty()).is_equal(blocks == 9)
	_s.stage_manager.close_stage(&"left")
	assert_int(doc.updated_at).is_equal(made)
	assert_int(doc.best["blocks"]).is_equal(2)


## 진행을 지운 뒤에도 옛 스테이지는 제 블록을 지킨다(새 스테이지는 다시 만나 봐야 한다)
func test_old_stage_keeps_its_blocks_after_progress_is_gone() -> void:
	_s.progression.mark_seen(&"block", &"repeat_times")
	_s.studio.create()
	var doc: StudioDoc = _s.studio.current
	doc.board.set_pack(&"loop", true)
	_s.studio.touch()
	assert_array(doc.palette).contains(["repeat_times"])
	_s.studio.flush()
	_storage.files.erase(SaveFileNames.primary_name(&"slot_1"))
	_storage.files.erase(SaveFileNames.primary_name(&"slot_1") + ".bak")
	_s.dispose()
	_s = _boot()
	assert_bool(_s.studio.has_seen(&"repeat_times")).is_false()
	_s.studio.open(doc.studio_id)
	_s.studio.current.board.place_entity(Vector2i(2, 2), &"coin")
	_s.studio.touch()
	assert_array(_s.studio.current.palette).contains(["repeat_times"])
	_s.studio.create()
	_s.studio.current.board.set_pack(&"loop", true)
	_s.studio.touch()
	assert_array(_s.studio.current.palette).not_contains(["repeat_times"])


## 아주 큰 풀이도 읽을 수 있는 크기로 쓴다(읽을 때의 한도를 넘게 쓰면 다시 켰을 때 잃는다)
func test_what_is_written_can_be_read() -> void:
	var doc: StudioDoc = _finished()
	var deep: Dictionary = {"format": "boko.program", "schema_version": 1, "next_node_seq": 400, "variables": [], "functions": [], "main": []}
	var n: int = 0
	for k: int in range(24):
		var top: Array = deep["main"]
		for depth: int in range(12):
			n += 1
			var node: Dictionary = {"node_id": "n%d" % n, "block_id": "repeat_times", "params": {"count": 2}, "body": []}
			top.append(node)
			top = node["body"]
	assert_int(JSON.stringify(deep, "  ").length()).is_greater(StudioService.MAX_BYTES / 2)
	doc.work = deep
	doc.solution["program"] = deep
	_s.studio._write_now()
	assert_int(_storage.get_text(StringName(doc.studio_id)).to_utf8_buffer().size()).is_less_equal(StudioService.MAX_BYTES)
	assert_object(_again()._peek(doc.studio_id)).is_not_null()


## 손으로 고친 파일 1,500가지: 자료형이 어긋나도 스크립트 오류 없이 읽거나 거절한다(오류가 나면 GdUnit이 이 시험을 실패시킨다)
func test_wrong_types_never_raise_errors() -> void:
	var doc: StudioDoc = _finished()
	var b: StudioBoard = doc.board
	b.place_tile(Vector2i(1, 1), &"void")
	b.place_tile(Vector2i(2, 1), &"water")
	for row: Array in [[Vector2i(1, 1), &"timed_platform"], [Vector2i(2, 1), &"bridge"], [Vector2i(3, 1), &"switch"], [Vector2i(1, 2), &"door"], [Vector2i(2, 2), &"npc"],
			[Vector2i(3, 2), &"package"], [Vector2i(4, 2), &"conveyor"], [Vector2i(1, 3), &"obstacle"]]:
		assert_str(String(b.place_entity(row[0], row[1]))).is_empty()
	b.toggle_link(Vector2i(3, 1), Vector2i(2, 1))
	doc.work = {"format": "boko.program", "schema_version": 1, "next_node_seq": 9, "variables": [{"variable_id": "v1", "initial": 0}], "functions": [], "main": [
			{"node_id": "n1", "block_id": "repeat_times", "params": {"count": 5}, "body": [{"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}}]},
			{"node_id": "n7", "block_id": "variable_set", "params": {"variable_id": "v1"}, "value": {"node_id": "n8", "block_id": "value_number", "params": {"value": 2}}}]}
	doc.solution["program"] = doc.work.duplicate(true)
	var base: Dictionary = JSON.parse_string(JSON.stringify(doc.to_dict()))
	var paths: Array = []
	_paths(base, [], paths)
	var rng := RandomNumberGenerator.new()
	rng.seed = 31337
	var junk: Array = [null, 0, -1, 1e300, 2.5, "", "x", true, [], {}, [1, 2], {"a": 1}, [null], [[]], 99999999, ["move_forward"], [{}], {"links": 3}]
	var readable: int = 0
	for i: int in range(1500):
		var d: Dictionary = base.duplicate(true)
		for m: int in range(rng.randi_range(1, 2)):
			var p: Array = paths[rng.randi_range(1, paths.size() - 1)]
			var at: Variant = d
			for k: int in range(p.size() - 1):
				at = at[p[k]] if (at is Dictionary and (at as Dictionary).has(p[k])) or (at is Array and p[k] is int and int(p[k]) < (at as Array).size()) else null
			if at is Dictionary or (at is Array and p[-1] is int and int(p[-1]) < (at as Array).size()):
				at[p[-1]] = junk[rng.randi_range(0, junk.size() - 1)]
		var got: StudioDoc = StudioDoc.from_dict(d, doc.studio_id, Kit.mechanics(), Kit.blocks())
		if got == null:
			continue
		readable += 1
		_s.studio._cache[got.studio_id] = got
		_s.studio.current = null
		_s.studio.open(got.studio_id)
		_s.studio.problems()                                                  # (풀 길 찾기는 느려서 뺀다)
		StudioStageBuilder.trim_program(got.work, got.palette)
	assert_int(readable).is_between(100, 1400)


static func _paths(v: Variant, at: Array, out: Array) -> void:
	out.append(at)
	if v is Dictionary:
		for k: Variant in (v as Dictionary).keys():
			_paths((v as Dictionary)[k], at + [k], out)
	elif v is Array:
		for i: int in range((v as Array).size()):
			_paths((v as Array)[i], at + [i], out)


## 검토 H3: 완성한 스테이지를 한 번 잘못 누르고 되돌리면 별 · 이름 · 풀이가 그대로 돌아온다(그 사이 저장됐어도)
func test_undo_brings_the_finished_stage_back() -> void:
	var doc: StudioDoc = _finished()
	doc.board.place_tile(Vector2i(3, 4), &"wall")
	assert_str(String(_s.studio.touch())).is_equal("needs_solve")
	_s.studio.flush()
	assert_bool(doc.is_ready()).is_false()
	doc.board.undo()
	assert_str(String(_s.studio.touch())).is_equal("restored")
	assert_bool(doc.is_ready()).is_true()
	assert_int(doc.best["stars"]).is_equal(3)
	assert_int(doc.solution["blocks"]).is_equal(3)
	assert_str(doc.title_key()).is_equal("core.studio.title")


## 검토 H2: 풀 길이 없음이 확실해지면 말한다 — 다 보기 전에는 막지 않는다
func test_dead_board_is_told() -> void:
	var st: StudioService = _s.studio
	for id: String in ["wait", "jump"]:
		_s.progression.mark_seen(&"block", StringName(id))
	st.create()
	var known: Array[StringName] = []
	st.way_known.connect(func(a: StringName) -> void: known.append(a))
	for c: Vector2i in [Vector2i(4, 0), Vector2i(5, 1)]:
		st.current.board.place_tile(c, &"wall")
	st.touch()
	assert_array(st.problems()).is_empty()                                    # 아직 보는 중
	while known.is_empty():
		st.poll()
	assert_array(known).is_equal([StudioSolver.NO] as Array[StringName])
	assert_array(st.problems()).is_equal([StudioService.NO_WAY] as Array[StringName])
	assert_object(st.playable_stage(StudioService.PROVE)).is_null()
	st.current.board.place_tile(Vector2i(4, 0), &"water")
	st.current.board.place_entity(Vector2i(4, 0), &"bridge")
	st.touch()
	assert_object(st.playable_stage(StudioService.PROVE)).is_null()           # 누르는 순간 마저 본다
	assert_array(st.problems()).is_equal([StudioService.NO_LINK] as Array[StringName])
	st.current.board.place_tile(Vector2i(4, 0), &"ground")
	st.current.board.place_entity(Vector2i(4, 0), &"door")
	st.touch()
	assert_object(st.playable_stage(StudioService.PROVE)).is_null()
	assert_array(st.problems()).is_equal([StudioService.NO_KEY] as Array[StringName])
	st.current.board.erase(Vector2i(4, 0))
	st.touch()
	assert_object(st.playable_stage(StudioService.PROVE)).is_not_null()


func test_problems_are_the_childs_three() -> void:
	var st: StudioService = _s.studio
	st.create()
	assert_array(st.problems()).is_empty()
	st.current.board.place_tile(Vector2i(5, 0), &"ground")                    # 깃발을 지움
	assert_array(st.problems()).is_equal([StudioService.NO_GOAL] as Array[StringName])
	assert_object(st.playable_stage(StudioService.PROVE)).is_null()
	st.current.board.place_tile(st.current.board.get_start(), &"goal")
	assert_bool(st.current.board.is_goal_on(&"flag")).is_true()
	assert_array(st.problems()).is_equal([StudioService.ALREADY_DONE] as Array[StringName])


## U-ST-1 · U-ST-2 — 열림과 잠금은 진행에서 읽는다(섬 이름을 모른다)
func test_unlock_and_learned_blocks() -> void:
	var st: StudioService = _s.studio
	assert_bool(st.is_unlocked()).is_false()
	var first: MissionDefinition = _s.worlds.list_missions(_s.worlds.list_worlds()[0].module_id)[0]
	_s.save.get_data().missions[String(first.mission_id)] = {"state": "completed"}
	assert_bool(st.is_unlocked()).is_true()
	assert_array(st.pack_blocks(&"base")).is_equal([&"move_forward", &"turn_left", &"turn_right", &"interact"] as Array[StringName])
	assert_array(st.pack_blocks(&"loop")).is_empty()
	assert_bool(st.can_use_piece(&"gem")).is_true()
	assert_bool(st.can_use_piece(&"raise")).is_false()
	assert_bool(st.can_use_piece(&"wall")).is_true()
	assert_str(st.meet_world_key(&"loop")).is_equal(_s.worlds.list_worlds()[1].manifest.display_name)
	assert_str(st.meet_world_key(&"raise")).is_equal(_s.worlds.list_worlds()[0].manifest.display_name)
	assert_str(st.meet_world_key(&"variable")).is_equal(_s.worlds.list_worlds()[3].manifest.display_name)
	st.allow_locked = true
	assert_int(st.pack_blocks(&"loop").size()).is_equal(3)
	st.create()
	st.current.board.set_pack(&"loop", true)
	st.touch()
	assert_array(st.current.palette).contains(["repeat_times"])
	assert_array(st.current.palette).not_contains(["repeat_until"])           # 살펴보기 블록이 없으면 빈칸을 채울 수 없다
	st.current.board.set_pack(&"condition", true)
	st.touch()
	assert_array(st.current.palette).contains(["repeat_until"])


## 묶음 다섯 = 블록 30종 전부(빠진 블록 0)
func test_packs_cover_every_block() -> void:
	var all: Array[StringName] = []
	for p: StringName in StudioBoard.PACKS:
		all.append_array(StudioStageBuilder.pack_blocks(Kit.blocks(), p))
	assert_int(all.size()).is_equal(Kit.blocks().get_all().size())


func test_copy_remove_and_undo_remove() -> void:
	var doc: StudioDoc = _finished()
	var st: StudioService = _s.studio
	var copy: Result = st.duplicate_doc(doc.studio_id)
	assert_bool(copy.ok).is_true()
	assert_int(st.count()).is_equal(2)
	var es: Array[StudioEntry] = st.list_entries()
	assert_int(es.filter(func(e: StudioEntry) -> bool: return e.ready).size()).is_equal(2)
	assert_int(es.filter(func(e: StudioEntry) -> bool: return e.studio_id == String(copy.value))[0].best_stars).is_equal(0)
	assert_int(st.remove(doc.studio_id)).is_equal(OK)
	assert_object(st.current).is_null()
	assert_int(st.count()).is_equal(1)
	assert_int(st.undo_remove(doc.studio_id)).is_equal(OK)
	assert_bool(st.open(doc.studio_id).ok).is_true()
	assert_bool(st.current.is_ready()).is_true()


func test_full_shelf_refuses_new_ones() -> void:
	for i: int in range(StudioService.MAX_DOCS):
		assert_bool(_s.studio.create().ok).is_true()
		_s.studio.touch()
	_s.studio.flush()
	assert_bool(_s.studio.create().has_error_code(&"studio_full")).is_true()
	assert_bool(_s.studio.duplicate_doc(_s.studio.current.studio_id).has_error_code(&"studio_full")).is_true()
	assert_int(_s.studio.count()).is_equal(StudioService.MAX_DOCS)


func test_write_failure_is_told() -> void:
	_s.studio.create()
	_storage.fail_next_write()
	_s.studio.touch()
	assert_int(_s.studio.flush()).is_not_equal(OK)
	assert_bool(_s.studio.has_save_failed()).is_true()
	(_s.logger as BokoLog)
	_s.studio.touch()
	assert_int(_s.studio.flush()).is_equal(OK)
	assert_bool(_s.studio.has_save_failed()).is_false()


## S-7: 깨진 · 너무 큰 · 손으로 고친 파일 — 게임은 계속되고, 읽을 수 없는 카드로 보이고, 지울 수 있다. 다른 스테이지는 그대로
func test_broken_files_become_unreadable_cards() -> void:
	var good: StudioDoc = _finished()
	var base: String = _storage.read_text(StringName(good.studio_id)).text
	_s.studio.remove(good.studio_id)
	_s.studio.undo_remove(good.studio_id)
	var cases: Dictionary = {
		"empty": "", "not json": "hello", "array": "[1,2]", "null": "null", "cut": base.substr(0, base.length() / 2),
		"trailing comma": base.replace("\"schema_version\": 1,\n  \"stage\"", "\"schema_version\": 1,\n  \"stage\"").insert(base.length() - 2, ","),
		"duplicate key": base.insert(1, "\"format\": \"x\","), "too large": base + " ".repeat(StudioService.MAX_BYTES),
		"other format": base.replace("boko.studio_stage", "boko.save"), "newer version": _edit(base, ["schema_version"], 2),
		"other id": base.replace("BAD", good.studio_id), "no stage": _edit(base, ["stage"], null), "stage is a list": _edit(base, ["stage"], []),
		"nine wide": _edit(base, ["stage", "board", "size"], [9, 5]), "short row": _edit(base, ["stage", "board", "tiles", 0], "..."),
		"unknown tile": _edit(base, ["stage", "board", "tiles", 0], ".....?"), "start in the sky": _edit(base, ["stage", "actor", "start", "cell"], [50, 50]),
		"start on water": _edit(base, ["stage", "board", "tiles", 4], "~....."), "fuel": _edit(base, ["stage", "entities"], [{"id": "f", "type": "fuel_cell", "cell": [1, 1]}]),
		"gem on water": _edit(_edit(base, ["stage", "board", "tiles", 1], ".~...."), ["stage", "entities"], [{"id": "g", "type": "gem", "cell": [1, 1]}]),
		"two in one cell": _edit(base, ["stage", "entities"], [{"id": "a", "type": "coin", "cell": [1, 1]}, {"id": "b", "type": "coin", "cell": [1, 1]}]),
		"link to nothing": _edit(base, ["stage", "entities"], [{"id": "s", "type": "switch", "cell": [1, 1], "params": {"links": ["zz"]}}]),
		"unknown block": _edit(base, ["stage", "palette", "blocks"], ["move_forward", "rm_rf"]), "unknown goal": _edit(base, ["stage", "goals", "list"], [{"type": "explode"}]),
	}
	var n: int = 0
	for name_: String in cases.keys():
		n += 1
		var id: String = "st_dead%04x" % n
		_storage.put_file("studio/%s.json" % id, String(cases[name_]).replace("\"studio_id\": \"%s\"" % good.studio_id,
				"\"studio_id\": \"%s\"" % (id if name_ != "other id" else "st_0badc0de")))
	assert_int(n).is_greater_equal(20)
	var st: StudioService = _again()
	var es: Array[StudioEntry] = st.list_entries()
	assert_int(es.size()).is_equal(n + 1)
	assert_bool(es[0].readable).is_true()
	for e: StudioEntry in es.slice(1):
		assert_bool(e.readable).override_failure_message("%s was read" % cases.keys()[e.studio_id.right(4).hex_to_int() - 1]).is_false()
		assert_bool(st.open(e.studio_id).has_error_code(&"studio_unreadable")).is_true()
		assert_int(st.remove(e.studio_id)).is_equal(OK)
	assert_int(st.count()).is_equal(1)


## 손으로 고친 파일이 다른 글 · 한도 · 별 기준을 넣어도 쓰지 않는다(언제나 다시 만든다). 안 되는 풀이면 '만드는 중'으로
func test_hand_edits_cannot_smuggle_text_or_limits() -> void:
	var doc: StudioDoc = _finished()
	var id := StringName(doc.studio_id)
	var t: String = _storage.read_text(id).text
	t = _edit(t, ["stage", "briefing_key"], "http://example.com")
	t = _edit(t, ["stage", "hints"], [{"level": 1, "text_key": "http://example.com"}])
	t = _edit(t, ["stage", "execution_limits"], {"max_steps": 2000000000})
	t = _edit(t, ["stage", "par"], {"blocks": 1, "commands": 1})
	_storage.put_text(id, SaveStoragePort.Copy.PRIMARY, t)
	var st: StudioService = _again()
	assert_bool(st.open(String(id)).ok).is_true()
	assert_str(JSON.stringify(st.current.to_dict())).not_contains("http")
	assert_bool(st.current.stage_dict().has("execution_limits")).is_false()
	assert_int(st.current.solution["blocks"]).is_equal(3)
	st.flush()
	t = _edit(t, ["stage", "board", "tiles", 4], "...~..")
	_storage.put_text(id, SaveStoragePort.Copy.PRIMARY, t)
	st = _again()
	assert_bool(st.open(String(id)).ok).is_true()
	assert_bool(st.current.is_ready()).is_false()


## 본 파일이 깨져도 백업이 있으면 그것으로
func test_backup_is_used() -> void:
	var doc: StudioDoc = _finished()
	_s.studio.touch()
	_s.studio.flush()
	_storage.put_text(StringName(doc.studio_id), SaveStoragePort.Copy.PRIMARY, "{")
	assert_bool(_again().list_entries()[0].readable).is_true()


static func _edit(text: String, path: Array, value: Variant) -> String:
	var d: Dictionary = JSON.parse_string(text)
	var at: Variant = d
	for i: int in range(path.size() - 1):
		at = at[path[i]]
	at[path[-1]] = value
	return JSON.stringify(d, "  ")
