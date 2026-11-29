class_name LearningObjective
extends RefCounted
## world.json `learning_objectives[]`(DATA_MODEL §8.5): objective_id(NsId)·category(학습 분류)·level 1~5·title_key·description_key.

const KNOWN_KEYS: Array[String] = ["objective_id", "category", "level", "title_key", "description_key"]

var objective_id: StringName = &""
var category: StringName = &""
var level: int = 1
var title_key: String = ""
var description_key: String = ""
var _source: Dictionary = {}


static func parse(d: Dictionary, at: String, r: SchemaReader, module_id: String) -> LearningObjective:
	var before: int = SchemaIssue.count_errors(r.issues)
	var o := LearningObjective.new()
	o._source = d.duplicate(true)
	o.objective_id = r.read_own_ns_id(d, "objective_id", at, module_id)
	var cat: Variant = r.read_string(d, "category", at, true)
	if cat != null:
		if ModuleManifest.LEARNING_CATEGORIES.has(cat):
			o.category = StringName(cat)
		else:
			r.bad_value(SchemaReader.key_path(at, "category"), "learning category (DATA_MODEL §8.5)", cat)
	var lv: Variant = r.read_int(d, "level", at, true)
	if lv != null:
		var lvi: int = lv
		if lvi < 1 or lvi > 5:
			r.bad_value(SchemaReader.key_path(at, "level"), "level 1..5", lvi)
		else:
			o.level = lvi
	var tk: Variant = r.read_loc_key(d, "title_key", at, true)
	if tk != null:
		o.title_key = tk
	var dk: Variant = r.read_loc_key(d, "description_key", at, true)
	if dk != null:
		o.description_key = dk
	r.warn_unknown(d, KNOWN_KEYS, at)
	if SchemaIssue.count_errors(r.issues) > before:
		return null
	return o


static func from_dict(d: Dictionary) -> Result:
	var issues: Array[SchemaIssue] = []
	var v: Variant = d.get("objective_id", "")
	var ns: String = Ids.namespace_of(v) if typeof(v) == TYPE_STRING else ""
	var o: LearningObjective = parse(d, "$", SchemaReader.new("WORLD", issues), ns)
	return SchemaIssue.to_result(o, issues)


func to_dict() -> Dictionary:
	return _source.duplicate(true)
