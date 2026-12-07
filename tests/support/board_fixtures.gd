class_name BoardFixtures
extends RefCounted
## [테스트 도우미 — tests/support 전용] 텍스트 보드 → StageDefinition(CODING_ENGINE v0.4.1 §13.0 — Queen D-057 CR-13).
## 행 = 북(z=0)부터, 칸은 공백으로 나눈다. 칸 표기(§13.0): `.` 땅 · `#` 벽 · `_` 구멍 · `~` 물 · `G` 목표 ·
## `c(period,solid_ticks,phase)` 구름 발판(타일 `_` + 엔티티 timed_platform — DATA_MODEL §6.3 TP-6) ·
## `N↑`·`E→`·`S↓`·`W←`(또는 `N`·`E`·`S`·`W` 뒤에 `@`) 보코 시작 칸(땅)과 방향.
## extra(모두 선택): heights(Array[String] — 숫자 행) · entities(Array — 원본 EntityPlacement를 덧붙임) · evaluate(goals.evaluate) ·
##   palette(사전) · par(사전) · execution_limits · resource_rules · inventory · resources · stage_id(기본 "fixture.board") ·
##   start({cell: [x, z], facing} — 보코 시작 칸을 따로 준다. 이때 행에 보코 표기가 없어도 된다 — 구름 위 시작 등, P3-B).
## 만든 스테이지가 StageDefinition 규칙(머리·필수 필드)을 어기면 null. 모듈 내용 규칙(G7)은 보지 않는다(시험 전용 견본).
## simulation(): mechanics를 주지 않으면 실제 Core 표(`core/data/mechanics/mechanics.json` — core_mechanics(), P3-B 이후 실제).

const DEFAULT_STAGE_ID: String = "fixture.board"
const TILE_CHARS: Array[String] = [".", "#", "_", "~", "G"]
const ACTOR_TOKENS: Dictionary = {"N↑": "N", "E→": "E", "S↓": "S", "W←": "W", "N@": "N", "E@": "E", "S@": "S", "W@": "W"}
const DEFAULT_PALETTE: Array[String] = ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait", "interact"]
const CORE_MECHANICS: String = "res://core/data/mechanics/mechanics.json"

static var _core_mechanics: MechanicRegistry = null


static func stage(rows: PackedStringArray, goals: Array = [], extra: Dictionary = {}) -> StageDefinition:
	var d: Dictionary = stage_dict(rows, goals, extra)
	if d.is_empty():
		return null
	var r: Result = StageDefinition.from_dict(d)
	return r.value if r.ok else null


## BoardSimulation.from_stage 감싸개(보드 의미 = P3-B). 실패하면 null(이유는 simulation_result)
static func simulation(rows: PackedStringArray, goals: Array = [], extra: Dictionary = {},
		mechanics: MechanicRegistry = null) -> BoardSimulation:
	var r: Result = simulation_result(rows, goals, extra, mechanics)
	return r.value if r.ok else null


## simulation()과 같고 Result 그대로(실패 코드를 보는 시험용)
static func simulation_result(rows: PackedStringArray, goals: Array = [], extra: Dictionary = {},
		mechanics: MechanicRegistry = null) -> Result:
	var st: StageDefinition = stage(rows, goals, extra)
	if st == null:
		return Result.failure_code(&"fixture_invalid", "BoardFixtures could not build the stage")
	return BoardSimulation.from_stage(st, mechanics if mechanics != null else core_mechanics())


## 실제 Core 메커닉 표(res://core/data/mechanics/mechanics.json)를 등록·freeze한 레지스트리 — 처음 한 번 읽고 재사용(읽기 전용)
static func core_mechanics() -> MechanicRegistry:
	if _core_mechanics == null:
		var reg := MechanicRegistry.new()
		var j := JSON.new()
		if j.parse(FileAccess.get_file_as_string(CORE_MECHANICS)) == OK and typeof(j.data) == TYPE_DICTIONARY:
			reg.register_catalog(j.data)
		reg.freeze()
		_core_mechanics = reg
	return _core_mechanics


## 같은 입력의 boko.stage 사전(표기가 틀리면 {})
static func stage_dict(rows: PackedStringArray, goals: Array = [], extra: Dictionary = {}) -> Dictionary:
	var tiles: Array = []
	var entities: Array = []
	var start: Variant = null
	var facing: String = "E"
	var width: int = -1
	var cloud_n: int = 0
	for z: int in range(rows.size()):
		var tokens: PackedStringArray = rows[z].split(" ", false)
		if width < 0:
			width = tokens.size()
		elif tokens.size() != width:
			return {}
		var line: String = ""
		for x: int in range(tokens.size()):
			var t: String = tokens[x]
			if TILE_CHARS.has(t):
				line += t
			elif ACTOR_TOKENS.has(t):
				line += "."
				start = [x, z]
				facing = ACTOR_TOKENS[t]
			elif t.begins_with("c(") and t.ends_with(")"):
				var nums: PackedStringArray = t.substr(2, t.length() - 3).split(",", false)
				if nums.size() != 3:
					return {}
				line += "_"
				cloud_n += 1
				entities.append({"id": "cloud_%d" % cloud_n, "type": "timed_platform", "cell": [x, z],
						"params": {"period": nums[0].to_int(), "solid_ticks": nums[1].to_int(), "phase": nums[2].to_int()}})
			else:
				return {}
		tiles.append(line)
	var sv: Variant = extra.get("start", null)
	if typeof(sv) == TYPE_DICTIONARY:
		start = (sv as Dictionary).get("cell", start)
		facing = String((sv as Dictionary).get("facing", facing))
	if width <= 0 or start == null:
		return {}
	var sid: String = String(extra.get("stage_id", DEFAULT_STAGE_ID))
	var ns: String = sid.get_slice(".", 0)
	var board: Dictionary = {"size": [width, rows.size()], "tiles": tiles}
	if extra.has("heights"):
		board["heights"] = Array(extra["heights"])
	for e: Variant in (extra.get("entities", []) as Array):
		entities.append(e)
	var actor: Dictionary = {"start": {"cell": start, "facing": facing}, "inventory": extra.get("inventory", {}),
			"resources": extra.get("resources", {})}
	var d: Dictionary = {
		"format": "boko.stage", "schema_version": 1, "stage_id": sid, "kind": "normal",
		"title_key": ns + ".stage.board.title", "briefing_key": ns + ".stage.board.briefing",
		"learning": {"objectives": [ns + ".obj_board"]},
		"board": board, "entities": entities, "actor": actor,
		"goals": {"mode": "all", "evaluate": String(extra.get("evaluate", "on_program_end")), "list": goals.duplicate(true)},
		"palette": extra.get("palette", {"blocks": DEFAULT_PALETTE.duplicate()}),
		"par": extra.get("par", {"blocks": 1}),
		"hints": [], "reference_solutions": [],
	}
	if extra.has("execution_limits"):
		d["execution_limits"] = extra["execution_limits"]
	if extra.has("resource_rules"):
		d["resource_rules"] = extra["resource_rules"]
	return d
