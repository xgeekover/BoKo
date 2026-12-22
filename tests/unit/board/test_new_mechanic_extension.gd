extends GdUnitTestSuite
## 새 메커닉 하나를 더하는 길 시연(REQ-ARCH-001 Must ② · ARCHITECTURE §1.2 O 행 · OD-33 — P8-K). 블록 쪽 짝 = REG-T10(test_engine_on_board.gd turn_around).
## **정본이 약속한 것**: 새 메커닉은 모듈이 아니라 **Core에 더하는 절차**(mechanics.json 정의 + 새 규칙이면 BoardSimulation 코드 + 시험 + Core MINOR)로 들어가고,
##   그때 **이미 있는 월드 모듈 · 저장은 고치지 않아도 그대로 돈다**. 이 시험이 보이는 것과 보이지 않는 것:
##   ① 있는 규칙(막기 · 앞에서 쓰기 · 아이템 내기 · 연결 신호)만 조합한 메커닉 = **정의 한 줄로 끝** — 엔진 코드 0줄(소스 어디에도 그 이름이 없다).
##   ② 없는 규칙(예: 미끄러지기)은 데이터로 못 더한다 — 등록이 거부하고 표 전체가 들어가지 않는다. 그 규칙은 BoardSimulation 코드 몫(정본의 경계 그대로).
##   ③ 메커닉이 하나 늘어난 Core에서 출시 섬 넷의 모든 기준 해답이 글자까지 같은 결과 · 예전 저장이 그대로 읽힌다.
##   **보이지 않는 것(솔직하게)**: 제품이 되려면 그림(EntityView에 모습 — 없으면 상자로 대신 그린다) · Core 이름 번역 · 판 올림이 더 든다. 정본 목록 그대로이고 여기서 하지 않는다.
## 견본만 쓴다(제품 mechanics.json은 18종 그대로 — 첫 시험이 단언). 견본 = tests/fixtures/mechanics/gem_lamp.json, 표 = 그때의 실제 mechanics.json + 견본 한 줄.
## 실물: MechanicRegistry · BoardSimulation · StageRules · HeadlessRunner(ExecutionController · VM) · 실제 모듈 4개 · CompositionRoot(TestServices). 대역: TestServices 기본.

const P := preload("res://tests/support/program_builder.gd")
const Shipped = preload("res://tests/support/shipped_worlds.gd")
const SAMPLE: String = "res://tests/fixtures/mechanics/gem_lamp.json"
const NEW_ID: String = "gem_lamp"
const BLOCKS_PATH: String = "res://core/data/blocks/blocks.json"
const OLD_SAVE: String = "res://tests/fixtures/saves/v1/example_full.json"
const MECHANICS_REL: String = "mechanics/mechanics.json"
## 보석(1,1)을 줍고 → 북쪽 등(1,0)에 보석을 내면 등이 켜지고 → 이어진 다리(2,1)가 펴진다 → 깃발(4,1)
const ROWS: Array = [". . . . .", "E→ . _ . G"]


## 실제 Core 데이터에 견본 메커닉 한 줄만 더한 출처(나머지 파일은 그대로 읽는다) — "Core MINOR가 하나 더한 뒤"의 Core
class NextCoreData:
	extends CoreDataLoader
	var mechanics_text: String = ""

	func read_core_data(relative_path: String) -> TextReadResult:
		var r: TextReadResult = super(relative_path)
		if relative_path == MECHANICS_REL:
			r.text = mechanics_text
		return r


static func sample() -> Dictionary:
	return (JSON.parse_string(FileAccess.get_file_as_string(SAMPLE)) as Dictionary)["mechanic"]


static func current_catalog() -> Dictionary:
	var j := JSON.new()
	j.parse(FileAccess.get_file_as_string(BoardFixtures.CORE_MECHANICS))
	return j.data


static func next_catalog() -> Dictionary:
	var cat: Dictionary = current_catalog()
	(cat["entities"] as Array).append(sample())
	return cat


func _registry(cat: Dictionary) -> MechanicRegistry:
	var reg := MechanicRegistry.new()
	var r: Result = reg.register_catalog(cat)
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	reg.freeze()
	return reg


func _blocks() -> BlockRegistry:
	var reg := BlockRegistry.new(CoreInfo.core_version())
	var j := JSON.new()
	j.parse(FileAccess.get_file_as_string(BLOCKS_PATH))
	assert_bool(reg.register_catalog(j.data).ok).is_true()
	reg.freeze()
	return reg


func _lamp_stage() -> StageDefinition:
	return BoardFixtures.stage(PackedStringArray(ROWS), [{"type": "reach"}, {"type": "entity_state", "entity_id": "lamp", "state": "on"}], {"entities": [
		{"id": "gem_1", "type": "gem", "cell": [1, 1]},
		{"id": "lamp", "type": NEW_ID, "cell": [1, 0], "params": {"links": ["bridge_1"]}},
		{"id": "bridge_1", "type": "bridge", "cell": [2, 1], "params": {"orientation": "EW"}},
	]})


func _run(stage: StageDefinition, mechanics: MechanicRegistry, main: Array) -> RunReport:
	return HeadlessRunner.new(_blocks(), mechanics).run(stage, P.program(P.main(main)), ExecutionLimits.core_defaults())


## 스테이지 규칙이 엔티티 · 연결 · 목표에 대해 낸 오류 코드(견본 보드라 생기는 다른 칸 — 학습 · 힌트 · 해답 — 의 오류는 보지 않는다)
func _entity_issues(stage: StageDefinition, mechanics: MechanicRegistry) -> Array:
	var out: Array = []
	for i: SchemaIssue in StageRules.new(mechanics, _blocks(), null, CoreInfo.core_version()).check(stage):
		if i.severity == &"error" and (i.json_path.begins_with("$.entities") or i.json_path.begins_with("$.goals")):
			out.append(String(i.code))
	return out


static func _state_of(report: RunReport, id: String) -> String:
	for e: Variant in (report.final_snapshot.entities if report.final_snapshot != null else []):
		if String((e as Dictionary)["id"]) == id:
			return String((e as Dictionary)["state"])
	return "?"


## ① 정의 한 줄로 끝: 스테이지에 놓이고, 규칙대로 움직이고, 목표로 세어진다 — 엔진 소스에는 그 이름이 없다
func test_new_mechanic_works_from_its_definition_alone() -> void:
	var now: MechanicRegistry = _registry(current_catalog())
	var next: MechanicRegistry = _registry(next_catalog())
	assert_int(now.get_tiles().size() + now.get_entities().size()).is_equal(18)          # 제품에는 더하지 않았다
	assert_bool(now.has_mechanic(StringName(NEW_ID))).is_false()
	assert_int(next.get_tiles().size() + next.get_entities().size()).is_equal(19)
	var stage: StageDefinition = _lamp_stage()
	assert_object(stage).is_not_null()
	assert_bool(BoardSimulation.from_stage(stage, now).ok).override_failure_message("today's Core must refuse the unknown mechanic").is_false()
	# 모듈 검증(G7 — 스테이지 규칙)도 새 메커닉을 안다: 지금 Core에서는 모르는 메커닉, 다음 Core에서는 엔티티 · 연결 · 목표에 문제 0
	assert_array(_entity_issues(stage, now)).contains(["STAGE_UNKNOWN_MECHANIC"])
	assert_array(_entity_issues(stage, next)).is_empty()
	# 보석을 줍고 등에 낸다 → 등 켜짐 → 다리 펴짐 → 깃발
	var win: RunReport = _run(stage, next, [P.move(1), P.interact(), P.left(), P.interact(), P.right(), P.move(3)])
	assert_str(String(win.ended_by)).override_failure_message(str(win.to_dict())).is_equal("finished")
	assert_object(win.failure).override_failure_message(str(win.failure.to_dict()) if win.failure != null else "").is_null()
	assert_str(_state_of(win, "lamp")).is_equal("on")
	assert_str(_state_of(win, "bridge_1")).is_equal("extended")
	for g: Variant in win.goal_status:
		assert_bool(bool((g as Dictionary)["satisfied"])).override_failure_message(str(g)).is_true()
	assert_int(int((win.final_snapshot.actor["inventory"] as Dictionary).get("gem", 0))).is_equal(0)      # 보석을 냈다
	# 보석 없이 쓰면 켜지지 않는다 · 켜지 않고 건너면 구멍에 떨어진다 · 등은 지나갈 수 없다(정의의 passable false)
	var no_gem: RunReport = _run(stage, next, [P.move(1), P.left(), P.interact()])
	assert_str(_state_of(no_gem, "lamp")).is_equal("off")
	var fall: RunReport = _run(stage, next, [P.move(3)])
	assert_str(String(fall.failure.code) if fall.failure != null else "none").is_equal("fell_void")
	var bump: RunReport = _run(stage, next, [P.move(1), P.left(), P.move(1)])
	assert_array([int((bump.final_snapshot.actor["cell"] as Array)[0]), int((bump.final_snapshot.actor["cell"] as Array)[1])] \
			if bump.final_snapshot.actor["cell"] is Array else [bump.final_snapshot.actor["cell"].x, bump.final_snapshot.actor["cell"].y]).is_equal([1, 1])
	# 엔진 코드 0줄: 판정 · 실행 · 모듈 규칙 소스 어디에도 이 메커닉 이름이 없다
	for dir_path: String in ["res://core/domain/board/", "res://core/domain/board/rules/", "res://core/domain/coding/", "res://core/application/coding/",
			"res://core/domain/stage/", "res://core/domain/module/schema/"]:
		for f: String in DirAccess.get_files_at(dir_path):
			if f.ends_with(".gd"):
				assert_bool(FileAccess.get_file_as_string(dir_path + f).contains(NEW_ID)).override_failure_message(dir_path + f).is_false()


## ② 정본의 경계: 엔진에 없는 규칙은 데이터로 들어오지 못한다(그 규칙은 Core 코드 몫) — 표 전체가 거부되고 부팅이 조용히 반쪽으로 돌지 않는다
func test_a_rule_the_engine_does_not_have_is_refused() -> void:
	var cat: Dictionary = current_catalog()
	(cat["entities"] as Array).append({"mechanic_id": "ice", "kind": "entity", "name_key": "core.mechanic.ice.name", "since_core": "0.3.5",
			"properties": {"passable": true}, "on_enter": {"effect": "slide"}, "allowed_tiles": ["ground"], "visual_key": "core.visual.obstacle"})
	var reg := MechanicRegistry.new()
	var r: Result = reg.register_catalog(cat)
	assert_bool(r.ok).is_false()
	assert_str(String(r.error.code)).is_equal("mechanic_def_invalid")
	assert_str(String(r.error.args["rule"])).is_equal("MD-10")
	assert_int(reg.get_tiles().size() + reg.get_entities().size()).is_equal(0)


## ③ 하위 호환: 메커닉이 하나 늘어난 Core로 부팅해도 출시 섬 넷이 그대로 등록되고(고친 파일 0), 모든 기준 해답이 글자까지 같은 결과이고, 예전 저장의 진행이 같다
func test_existing_worlds_and_saves_are_untouched_by_a_new_mechanic() -> void:
	var now: Dictionary = await _boot(CoreDataLoader.new())
	var newer := NextCoreData.new()
	newer.mechanics_text = JSON.stringify(next_catalog())
	var next: Dictionary = await _boot(newer)
	assert_int(int(now["mechanics"])).is_equal(18)
	assert_int(int(next["mechanics"])).is_equal(19)
	assert_array(next["worlds"]).is_equal(now["worlds"])
	assert_int((next["worlds"] as Array).filter(func(w: String) -> bool: return Shipped.has(StringName(w.get_slice(" ", 0)))).size()).is_equal(Shipped.IDS.size())
	assert_int((next["runs"] as Dictionary).size()).is_equal((now["runs"] as Dictionary).size())
	assert_int((next["runs"] as Dictionary).size()).is_greater(100)                      # 실측 128개 기준 해답(스테이지 44)
	var diff := PackedStringArray()
	for k: Variant in (now["runs"] as Dictionary).keys():
		if String((now["runs"] as Dictionary)[k]) != String((next["runs"] as Dictionary).get(k, "missing")):
			diff.append(String(k))
	assert_array(Array(diff)).override_failure_message("reference solutions changed: %s" % str(diff)).is_empty()
	assert_str(String(next["save"])).is_equal(String(now["save"]))
	assert_int(String(now["save"]).length()).is_greater(500)


## 제품 조립(CompositionRoot) + 실제 모듈 넷 + 예전 저장 → {mechanics, worlds, runs: {"<스테이지>#<해답>": 보고서 글}, save: 읽은 저장 글}
func _boot(data: CoreDataPort) -> Dictionary:
	var clock := FakeClock.new()
	var storage := InMemorySaveStorage.new(clock)
	storage.put_text(SaveManager.DOC, SaveStoragePort.Copy.PRIMARY, FileAccess.get_file_as_string(OLD_SAVE))
	var s: AppServices = TestServices.build({"core_data": data, "clock": clock, "save_storage": storage, "module_sources": TestModuleRoots.sources(["res://modules"])})
	assert_array(s.boot_errors).override_failure_message(str(s.boot_errors)).is_empty()
	s.modules.discover_all()
	s.save.load_or_create()
	assert_bool(s.save.is_loaded()).is_true()
	var worlds: Array = []
	var runs: Dictionary = {}
	var runner := HeadlessRunner.new(s.blocks, s.mechanics)
	for w: RegisteredWorld in s.worlds.list_worlds():
		worlds.append("%s %s" % [w.module_id, str(w.manifest.module_version)])
		for sid: StringName in w.manifest.stage_list:
			var st: StageDefinition = s.worlds.get_stage(sid)
			for sol: Dictionary in st.reference_solutions():
				var limits: ExecutionLimits = ExecutionLimits.core_defaults()
				var rep: RunReport = runner.run(st, P.program(sol["program"]), limits)
				runs["%s#%s" % [sid, str(sol.get("solution_id", runs.size()))]] = JSON.stringify(rep.to_dict(), "", true)
		await get_tree().process_frame
	var out: Dictionary = {"mechanics": s.mechanics.get_tiles().size() + s.mechanics.get_entities().size(), "worlds": worlds, "runs": runs,
			"save": JSON.stringify(s.save.get_data().to_dict(), "", true)}
	s.dispose()
	return out
