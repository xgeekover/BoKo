extends GdUnitTestSuite
## (P8-N N2 — 계획 ID 없음, 회귀 시험) REQ-BLOCK-008 "앞이 void · water면 떨어짐(종료 실패)"의 **물** 쪽 점프. SIM-T08은 걷기로 물에,
## SIM-T11은 점프로 구멍에만 빠져서, 점프가 물을 땅처럼 밟거나 구멍으로 잘못 알려도 알아챌 시험이 없었다(R-γ 2차 5절).
## 정본: CODING_ENGINE 8.4절 J5(보드 밖 · 구멍 · 물 — 높이를 보지 않음) · 틈 건너기 없음(8장).
## 실물: BoardSimulation + Core 메커닉 표, 뒤 시험은 게임에 든 스테이지 전부 × 제품 HeadlessRunner(블록 `jump` → VM → 보드). 대역 없음.

const P := preload("res://tests/support/program_builder.gd")
const Shipped = preload("res://tests/support/shipped_worlds.gd")
const MODULES: String = "res://modules"
const BLOCKS_PATH: String = "res://core/data/blocks/blocks.json"
const STEPS: Dictionary = {"N": Vector2i(0, -1), "E": Vector2i(1, 0), "S": Vector2i(0, 1), "W": Vector2i(-1, 0)}


static func _jump() -> Command:
	var c := Command.new()
	c.seq = 1
	c.command = &"jump"
	c.args = {}
	c.node_id = "n1"
	c.unit_index = 1
	c.unit_count = 1
	c.call_stack = PackedStringArray(["main"])
	return c


## 물에 빠진 점프 하나의 결과를 끝까지 본다 — 코드 · 문장 키 · 이벤트 · 보코 자리(떨어진 곳은 이벤트가 알리고 보코 칸은 그대로)
func _assert_splash(o: CommandOutcome, sim: BoardSimulation, water: Vector2i, stood: Vector2i, tag: String) -> void:
	assert_str(String(o.status)).override_failure_message("%s status" % tag).is_equal("failed")
	assert_object(o.failure).override_failure_message("%s no failure" % tag).is_not_null()
	if o.failure == null:
		return
	assert_str(String(o.failure.code)).override_failure_message(tag).is_equal("fell_water")
	assert_bool(o.failure.terminal).override_failure_message(tag).is_true()
	assert_str(o.failure.message_key).override_failure_message(tag).is_equal("core.fail.fell_water")
	assert_that(o.failure.cell).override_failure_message(tag).is_equal(water)
	assert_object(o.warning).override_failure_message("%s also warned" % tag).is_null()
	var types: Array[String] = []
	for e: SimulationEvent in o.events:
		types.append(String(e.type))
		if String(e.type) == "actor_fell":
			var d: Dictionary = e.to_dict()
			assert_array(d["into"]).override_failure_message(tag).is_equal([water.x, water.y])
			assert_str(String(d["hazard"])).override_failure_message(tag).is_equal("water")
			assert_str(String(d["by_command"])).override_failure_message(tag).is_equal("jump")
	assert_array(types).override_failure_message(tag).is_equal(["actor_fell"])
	assert_array(sim.snapshot().to_dict()["actor"]["cell"]).override_failure_message(tag).is_equal([stood.x, stood.y])


## 높이 차가 얼마든(0 · ±1 · ±2) 물이면 빠진다 — 너무 높다는 경고(too_high)나 착지가 아니다. 물 건너 땅이 있어도 건너뛰지 않는다
func test_jump_into_water_falls_whatever_the_height() -> void:
	for h: String in ["000", "100", "200", "010", "020"]:
		var r: Result = BoardFixtures.simulation_result(PackedStringArray(["E→ ~ ."]), [], {"heights": [h]})
		assert_bool(r.ok).is_true()
		var sim: BoardSimulation = r.value
		_assert_splash(sim.apply_command(_jump()), sim, Vector2i(1, 0), Vector2i(0, 0), "heights %s" % h)


## 물 위의 다리: 접혀 있으면 물에 빠지고, 펴져 있으면 그 위에 내려선다(처음부터 접힌 다리 = 기본 문장)
func test_jump_onto_a_bridge_over_water() -> void:
	for state: String in ["retracted", "extended"]:
		var sw: Dictionary = {"id": "sw", "type": "switch", "cell": [2, 0], "params": {"links": ["br"]}}
		var br: Dictionary = {"id": "br", "type": "bridge", "cell": [1, 0], "params": {"orientation": "ew"}, "state": state}
		var r: Result = BoardFixtures.simulation_result(PackedStringArray(["E→ ~ ."]), [], {"entities": [br, sw]})
		assert_bool(r.ok).override_failure_message("%s %s" % [state, r.error.message if r.error != null else ""]).is_true()
		if not r.ok:
			continue
		var sim: BoardSimulation = r.value
		var o: CommandOutcome = sim.apply_command(_jump())
		if state == "retracted":
			_assert_splash(o, sim, Vector2i(1, 0), Vector2i(0, 0), state)
		else:
			assert_str(String(o.status)).is_equal("ok")
			assert_array(sim.snapshot().to_dict()["actor"]["cell"]).is_equal([1, 0])


## 게임에 든 스테이지 전부: 점프 블록이 있고 물이 있는 스테이지마다, 물 옆 땅에서 물을 보고 「점프」 블록 하나를 실행하면 물에 빠져 끝난다.
## 자리 = 물 칸 × 네 이웃 중 땅(깃발 칸 포함)이고 아무것도 없는 칸 전부(스테이지의 시작 칸을 거기로 옮긴다). 월드 2의 물은 모두 다리 아래에 있고 다리는
## 펴진 채 시작한다 → 다리와 스위치를 꺼진 상태로 두고 뛴다(실행 중 접힌 다리의 다른 문장은 test_failure_variants_in_play.gd).
func test_jump_into_every_pond_of_the_shipped_stages() -> void:
	var blocks := BlockRegistry.new(CoreInfo.core_version())
	blocks.register_catalog(JSON.parse_string(FileAccess.get_file_as_string(BLOCKS_PATH)))
	blocks.freeze()
	var runner := HeadlessRunner.new(blocks, BoardFixtures.core_mechanics())
	var program: ProgramModel = P.program(P.main([P.jump()]))
	var stages: int = 0
	var spots: int = 0
	var dry: PackedStringArray = PackedStringArray()   # 물은 있는데 옆에 설 땅이 하나도 없는 스테이지 — 있으면 이 시험이 보지 못한 것
	for world: String in DirAccess.get_directories_at(MODULES):
		var dir: String = MODULES.path_join(world).path_join("stages")
		for f: String in DirAccess.get_files_at(dir):
			var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(f)))
			var tiles: Array = doc["board"]["tiles"]
			if not "~" in "".join(tiles):
				continue
			if not Shipped.has(StringName(world)) and not (doc["palette"]["blocks"] as Array).has("jump"):
				continue                                       # 끼운 섬은 점프를 주지 않아도 된다(뛸 수 없으면 볼 것이 없다) — 출시 섬은 있어야 한다
			assert_array(doc["palette"]["blocks"]).override_failure_message("%s has water but no jump block" % f).contains(["jump"])
			stages += 1
			var spots_before: int = spots
			var busy: Dictionary = {}
			for e: Dictionary in doc["entities"]:
				if String(e["type"]) == "switch":
					e["state"] = "off"
				if String(e["type"]) == "bridge":
					e["state"] = "retracted"
					continue   # 접힌 다리 = 아래 물 그대로
				busy[Vector2i(int(e["cell"][0]), int(e["cell"][1]))] = true
			for z: int in range(tiles.size()):
				for x: int in range(String(tiles[z]).length()):
					var water := Vector2i(x, z)
					if String(tiles[z])[x] != "~" or busy.has(water):
						continue
					for facing: String in STEPS.keys():
						var stand: Vector2i = water - (STEPS[facing] as Vector2i)
						if stand.x < 0 or stand.y < 0 or stand.y >= tiles.size() or stand.x >= String(tiles[stand.y]).length():
							continue
						if not String(tiles[stand.y])[stand.x] in ".G" or busy.has(stand):
							continue
						spots += 1
						doc["actor"]["start"] = {"cell": [stand.x, stand.y], "facing": facing}
						var st: Result = StageDefinition.from_dict(doc)
						var tag: String = "%s/%s %s from %s" % [world, f, water, stand]
						assert_bool(st.ok).override_failure_message(tag).is_true()
						var rep: RunReport = runner.run(st.value, program, ExecutionLimits.core_defaults())
						assert_str(String(rep.ended_by)).override_failure_message(tag).is_equal("failed")
						assert_str(String(rep.failure.code) if rep.failure != null else "none").override_failure_message(tag).is_equal("fell_water")
						if rep.failure != null:
							assert_that(rep.failure.cell).override_failure_message(tag).is_equal(water)
							assert_str(rep.failure.node_id).override_failure_message(tag).is_equal("n1")
			if spots == spots_before:
				dry.append("%s/%s" % [world, f])
	print("P8N_N2 stages_with_water=%d spots=%d" % [stages, spots])
	assert_int(stages).override_failure_message("no shipped stage with water was read").is_greater(0)
	assert_array(Array(dry)).override_failure_message("stages whose water was never tried: %s" % [dry]).is_empty()
