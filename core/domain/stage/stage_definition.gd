class_name StageDefinition
extends RefCounted
## 스테이지 정의(`boko.stage`, DATA_MODEL §7.2). [ARCHITECTURE §13.0 — P1은 필드·from_dict만 실제(P1-D)]
## P1 실제: 머리·신원(stage_id·mission_id·kind)·카드 문구 키·잠금 조건 꼴, 그리고 필수 필드의 존재·컨테이너 타입.
## board·entities·actor·goals·palette·par·hints·reference_solutions 등 **내용 규칙(G7)은 P3·P4** — 원본을 보관해
## P3의 BoardSimulation·PaletteSpec 등이 같은 사전에서 읽는다(to_dict()는 받은 원본 그대로).

const FORMAT: String = "boko.stage"
const KINDS: Array[String] = ["normal", "tutorial", "challenge"]
const KNOWN_KEYS: Array[String] = ["format", "schema_version", "stage_id", "mission_id", "kind", "title_key", "briefing_key",
		"success_key", "learning", "board", "entities", "actor", "goals", "palette", "starter_program", "par", "stars",
		"hints", "reference_solutions", "rewards", "unlock", "execution_limits", "resource_rules", "presentation", "tutorial",
		"solve_together"]   # (P5 단계 0) DATA_MODEL §7.2·§7.8 v0.7.11 선택 필드 — 모르는 키 경고가 나지 않게
## SolveTogether(DATA_MODEL §7.8 v0.7.11) 알려진 키
const SOLVE_TOGETHER_KEYS: Array[String] = ["npc_id"]
## 필수 컨테이너(DATA_MODEL §7.2 "필수 Y") — P1은 존재·타입만
const REQUIRED_OBJECTS: Array[String] = ["learning", "board", "actor", "goals", "palette", "par"]
const REQUIRED_ARRAYS: Array[String] = ["hints", "reference_solutions"]

var schema_version: int = 0
var stage_id: StringName = &""
var mission_id: StringName = &""           # 없으면 &""
var kind: StringName = &"normal"
var title_key: String = ""
var briefing_key: String = ""
var success_key: String = ""
var learning_objectives: Array[StringName] = []   # learning.objectives(§7.3) — 모듈 안 존재 대조는 ModuleValidator(REF_UNKNOWN_ID)
var unlock: Dictionary = {}                # UnlockSpec 원본. has_unlock == false면 "stage_list 바로 앞 스테이지 완료"(§7.2 기본)
var has_unlock: bool = false
var starter_program: Dictionary = {}       # boko.program 원본(없으면 {}) — 해석은 ProgramModel.from_dict
var goals: Dictionary = {}                 # GoalSet 원본(evaluate 등 — 의미 P3)
var palette: Dictionary = {}               # Palette 원본 — PaletteSpec.from_dict(P3)
var execution_limits: Dictionary = {}      # 부분 ExecutionLimits 원본 — ExecutionLimits.merge(P3)
var _source: Dictionary = {}


## module_id = 이 스테이지를 담은 모듈(네임스페이스 판정 기준). 머리가 틀리면 null.
static func parse(d: Dictionary, issues: Array[SchemaIssue], module_id: String) -> StageDefinition:
	var r := SchemaReader.new("STAGE", issues)
	if not r.check_header(d, FORMAT):
		return null
	var s := StageDefinition.new()
	s._source = d.duplicate(true)
	s.schema_version = Ids.to_json_int(d["schema_version"])
	s.stage_id = r.read_own_ns_id(d, "stage_id", "$", module_id)
	var mid: Variant = r.read_string(d, "mission_id", "$", false, "", true)
	if mid != null and mid != "":
		if Ids.is_ns_id(mid):
			s.mission_id = StringName(mid)
		else:
			r.add_error(&"ID_BAD_NSID", "$.mission_id", "\"%s\" is not a valid <module_id>.<local_id>" % str(mid), {"value": mid})
	var k: Variant = r.read_string(d, "kind", "$", false, "normal")
	if k != null:
		if KINDS.has(k):
			s.kind = StringName(k)
		else:
			r.bad_value("$.kind", "kind in [normal, tutorial, challenge]", k)
	var tk: Variant = r.read_loc_key(d, "title_key", "$", true)
	if tk != null:
		s.title_key = tk
	var bk: Variant = r.read_loc_key(d, "briefing_key", "$", true)
	if bk != null:
		s.briefing_key = bk
	var sk: Variant = r.read_loc_key(d, "success_key", "$", false, true)
	if sk != null:
		s.success_key = sk
	for key: String in REQUIRED_OBJECTS:
		r.read_object(d, key, "$", true)
	var lv: Variant = d.get("learning", null)
	if typeof(lv) == TYPE_DICTIONARY:
		s.learning_objectives = _read_objectives(lv, r)
	for key: String in REQUIRED_ARRAYS:
		r.read_array(d, key, "$", true)
	var g: Variant = d.get("goals", null)
	if typeof(g) == TYPE_DICTIONARY:
		s.goals = g
	var p: Variant = d.get("palette", null)
	if typeof(p) == TYPE_DICTIONARY:
		s.palette = p
	var sp: Variant = r.read_object(d, "starter_program", "$", false, true)
	if sp != null:
		s.starter_program = sp
	var el: Variant = r.read_object(d, "execution_limits", "$", false)
	if el != null:
		s.execution_limits = el
	var un: Variant = r.read_object(d, "unlock", "$", false, true)
	if un != null:
		s.unlock = un
		s.has_unlock = true
		r.check_unlock_spec(un, "$.unlock")
	_check_solve_together(d, r)
	r.warn_unknown(d, KNOWN_KEYS, "$")
	return s


## (P5-V) solve_together 꼴(DATA_MODEL §7.8 SolveTogether · MODULE_SYSTEM §3.4 "P5 새 선택 필드" 표): 객체 또는 null(없음·null = 함께 풀기 없음)
## — 아니면 STAGE_WRONG_TYPE · npc_id 필수 문자열(STAGE_MISSING_FIELD·STAGE_WRONG_TYPE·STAGE_NULL_NOT_ALLOWED) · NsId 꼴(ID_BAD_NSID) ·
## 모르는 키 = STAGE_UNKNOWN_FIELD 경고. "이 모듈 npcs[]에 있는가"(REF_UNKNOWN_ID)는 world.json을 함께 보는 ModuleValidator(G5).
static func _check_solve_together(d: Dictionary, r: SchemaReader) -> void:
	var v: Variant = r.read_object(d, "solve_together", "$", false, true)
	if v == null:
		return
	var st: Dictionary = v
	var npc: Variant = r.read_string(st, "npc_id", "$.solve_together", true)
	if npc != null and not Ids.is_ns_id(npc):
		r.add_error(&"ID_BAD_NSID", "$.solve_together.npc_id", "\"%s\" is not a valid <module_id>.<local_id>" % str(npc), {"value": npc})
	r.warn_unknown(st, SOLVE_TOGETHER_KEYS, "$.solve_together")


## learning.objectives(DATA_MODEL §7.3): Array[NsId], 1개 이상. concepts·level 같은 나머지 학습 필드 규칙은 G7(P4).
static func _read_objectives(learning: Dictionary, r: SchemaReader) -> Array[StringName]:
	var out: Array[StringName] = []
	var at: String = "$.learning.objectives"
	var v: Variant = r.read_array(learning, "objectives", "$.learning", true)
	if v == null:
		return out
	var arr: Array = v
	if arr.is_empty():
		r.bad_value(at, "at least 1 learning objective", "[]")
	for i: int in range(arr.size()):
		var item: Variant = arr[i]
		if typeof(item) != TYPE_STRING:
			r.wrong_type(SchemaReader.index_path(at, i), "string", item)
		elif not Ids.is_ns_id(item):
			r.add_error(&"ID_BAD_NSID", SchemaReader.index_path(at, i), "\"%s\" is not a valid <module_id>.<local_id>" % str(item),
					{"value": item})
		else:
			out.append(StringName(item))
	return out


## goals.evaluate(기본 on_program_end — DATA_MODEL §7.5) → RunOptions.goal_evaluate
func goal_evaluate() -> StringName:
	var v: Variant = goals.get("evaluate", "on_program_end")
	return StringName(v) if typeof(v) == TYPE_STRING else &"on_program_end"


# --- P4 읽기 접근자(Queen D-074 단계 0 목록 2 — 더하기만, 기존 필드·parse 불변). 받은 원본(_source)에서 그대로 읽는다 —
#     StarRater·RewardCalculator·코치 마크·미션 카드가 같은 값을 읽게. 기본값 채우기·값 규칙(G7)은 읽는 쪽·검증기 몫.
## par.blocks(DATA_MODEL §7.7 — 3별 기준 블록 수). 없거나 정수가 아니면 0
func par_blocks() -> int:
	return Ids.to_json_int(_obj("par").get("blocks", null), 0)


## par.commands(3별 기준 명령 실행 수). null(명령 수를 별에 안 씀)·없음 = −1
func par_commands() -> int:
	return Ids.to_json_int(_obj("par").get("commands", null), -1)


## stars(StarRules 원본 — two_star_block_slack·two_star_command_slack). 없으면 {}(기본 규칙 2·null은 StarRater가 적용 — ST-T10)
func star_rules() -> Dictionary:
	return _obj("stars")


## rewards(StageRewards 원본 — first_clear·per_new_star·replay 덮어쓰기, DATA_MODEL §7.10). 없으면 {}(= Core 기본)
func stage_rewards() -> Dictionary:
	return _obj("rewards")


## tutorial(TutorialStep 원본 목록 — step_id·text_key·highlight·advance_on, DATA_MODEL §7.12). null·없음 = []
func tutorial_steps() -> Array[Dictionary]:
	return _objects("tutorial")


## presentation(StagePresentation 원본 — camera_preset·backdrop_scene·music·theme_override·fog_radius·fog_reveal). 없으면 {}
func presentation() -> Dictionary:
	return _obj("presentation")


## reference_solutions(ReferenceSolution 원본 목록 — solution_id·program·expect·note, DATA_MODEL §7.9). 없으면 []
func reference_solutions() -> Array[Dictionary]:
	return _objects("reference_solutions")


# --- P5 읽기 접근자(Queen D-095 단계 0 계약 목록 2 — 더하기만, 기존 필드·parse 불변). 원본에서 읽기만 — 꼴 검사는 검증기(P5-V), 소비는 화면(P5-E2·P5-P)
## solve_together.npc_id(DATA_MODEL §7.8 SolveTogether — 함께 풀기 NPC). 없음·null·꼴이 다름 = &""(이 스테이지엔 함께 풀기 없음)
func solve_together_npc() -> StringName:
	var v: Variant = _source.get("solve_together", null)
	if typeof(v) != TYPE_DICTIONARY:
		return &""
	var npc: Variant = (v as Dictionary).get("npc_id", null)
	return StringName(npc) if typeof(npc) == TYPE_STRING and Ids.is_ns_id(npc) else &""


## presentation.fog_radius(DATA_MODEL §7.12 — 표현 전용 안개 칸 수). 없음·null·정수가 아님 = 0(안개 없음). 범위 1~16 검사는 G7
func fog_radius() -> int:
	var v: Variant = _obj("presentation").get("fog_radius", null)
	return Ids.to_json_int(v, 0) if v != null and Ids.is_json_int(v) else 0


## (P5-I0 — Queen D-098 CR-C3-5) presentation.fog_reveal(DATA_MODEL §7.12 — 안개 안에서도 그리는 엔티티 id 목록, 표현 전용).
## 없음·null·배열이 아님 = [](모두 안개 규칙대로). 문자열이 아닌 원소는 건너뛴다 — 꼴·참조 검사(STAGE_WRONG_TYPE·REF_UNKNOWN_ID)는 G7
func fog_reveal() -> Array[StringName]:
	var out: Array[StringName] = []
	var v: Variant = _obj("presentation").get("fog_reveal", null)
	if typeof(v) != TYPE_ARRAY:
		return out
	for item: Variant in (v as Array):
		if typeof(item) == TYPE_STRING and not out.has(StringName(item)):
			out.append(StringName(item))
	return out


func _obj(key: String) -> Dictionary:
	var v: Variant = _source.get(key, null)
	return (v as Dictionary).duplicate(true) if typeof(v) == TYPE_DICTIONARY else {}


func _objects(key: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var v: Variant = _source.get(key, null)
	if typeof(v) != TYPE_ARRAY:
		return out
	for item: Variant in (v as Array):
		if typeof(item) == TYPE_DICTIONARY:
			out.append((item as Dictionary).duplicate(true))
	return out


static func from_dict(d: Dictionary) -> Result:
	var issues: Array[SchemaIssue] = []
	var sid: Variant = d.get("stage_id", "")
	var ns: String = Ids.namespace_of(sid) if typeof(sid) == TYPE_STRING else ""
	var s: StageDefinition = parse(d, issues, ns)
	return SchemaIssue.to_result(s, issues)


func to_dict() -> Dictionary:
	return _source.duplicate(true)
