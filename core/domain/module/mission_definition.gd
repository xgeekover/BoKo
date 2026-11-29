class_name MissionDefinition
extends RefCounted
## world.json `missions[]`(DATA_MODEL §8.3). npc_id·stage_ids가 정의돼 있는지(REF_UNKNOWN_ID)·한 스테이지 한 미션
## (WORLD_STAGE_IN_MULTIPLE_MISSIONS)은 manifest를 함께 보는 ModuleValidator가 판정한다. unlock·rewards 의미는 P4.

const KNOWN_KEYS: Array[String] = ["mission_id", "npc_id", "title_key", "intro_keys", "outro_keys", "stage_ids", "unlock",
		"rewards", "intro_cutscene", "outro_cutscene"]

var mission_id: StringName = &""
var npc_id: StringName = &""
var title_key: String = ""
var intro_keys: PackedStringArray = PackedStringArray()
var outro_keys: PackedStringArray = PackedStringArray()
var stage_ids: Array[StringName] = []
var unlock: Dictionary = {}            # UnlockSpec 원본(없거나 null이면 {}) — 평가는 P4(UnlockEvaluator)
var rewards: Dictionary = {}           # Reward 원본 — P4
var intro_cutscene: StringName = &""
var outro_cutscene: StringName = &""
var _source: Dictionary = {}


static func parse(d: Dictionary, at: String, r: SchemaReader, module_id: String) -> MissionDefinition:
	var before: int = SchemaIssue.count_errors(r.issues)
	var m := MissionDefinition.new()
	m._source = d.duplicate(true)
	m.mission_id = r.read_own_ns_id(d, "mission_id", at, module_id)
	var npc_v: Variant = r.read_string(d, "npc_id", at, true)
	if npc_v != null:
		if Ids.is_ns_id(npc_v):
			m.npc_id = StringName(npc_v)
		else:
			r.add_error(&"ID_BAD_NSID", SchemaReader.key_path(at, "npc_id"), "\"%s\" is not a valid <module_id>.<local_id>" % str(npc_v),
					{"value": npc_v})
	var tk: Variant = r.read_loc_key(d, "title_key", at, true)
	if tk != null:
		m.title_key = tk
	m.intro_keys = r.read_loc_key_array(d, "intro_keys", at, true, 1)
	m.outro_keys = r.read_loc_key_array(d, "outro_keys", at, false, 0)
	var st_v: Variant = r.read_array(d, "stage_ids", at, true)
	if st_v != null:
		var st: Array = st_v
		var st_at: String = SchemaReader.key_path(at, "stage_ids")
		if st.is_empty():
			r.bad_value(st_at, "at least 1 stage", "[]")
		for i: int in range(st.size()):
			var item: Variant = st[i]
			if typeof(item) != TYPE_STRING:
				r.wrong_type(SchemaReader.index_path(st_at, i), "string", item)
			elif not Ids.is_ns_id(item):
				r.add_error(&"ID_BAD_NSID", SchemaReader.index_path(st_at, i),
						"\"%s\" is not a valid <module_id>.<local_id>" % str(item), {"value": item})
			else:
				m.stage_ids.append(StringName(item))
	var un: Variant = r.read_object(d, "unlock", at, false, true)
	if un != null:
		m.unlock = un
		r.check_unlock_spec(un, SchemaReader.key_path(at, "unlock"))
	var rw: Variant = r.read_object(d, "rewards", at, false, true)
	if rw != null:
		m.rewards = rw
	m.intro_cutscene = r.read_script_ref(d, "intro_cutscene", at)
	m.outro_cutscene = r.read_script_ref(d, "outro_cutscene", at)
	r.warn_unknown(d, KNOWN_KEYS, at)
	if SchemaIssue.count_errors(r.issues) > before:
		return null
	return m


static func from_dict(d: Dictionary) -> Result:
	var issues: Array[SchemaIssue] = []
	var v: Variant = d.get("mission_id", "")
	var ns: String = Ids.namespace_of(v) if typeof(v) == TYPE_STRING else ""
	var m: MissionDefinition = parse(d, "$", SchemaReader.new("WORLD", issues), ns)
	return SchemaIssue.to_result(m, issues)


func to_dict() -> Dictionary:
	return _source.duplicate(true)
