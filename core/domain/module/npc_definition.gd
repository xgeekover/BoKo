class_name NpcDefinition
extends RefCounted
## world.json `npcs[]`(DATA_MODEL §8.3). Core 자산 키(rig·accessory)가 표에 있는지는 AssetKeyTable을 가진 ModuleValidator가 본다.

const KNOWN_KEYS: Array[String] = ["npc_id", "name_key", "rig", "appearance", "hub_anchor", "idle_line_keys", "dialogue_hook"]

var npc_id: StringName = &""
var name_key: String = ""
var rig: String = ""                  # Core 자산 키 core.rig.*
var accessory: String = ""            # appearance.accessory(Core 자산 키) — 없으면 ""
var hub_anchor: String = ""           # 허브 씬 마커 이름
var idle_line_keys: PackedStringArray = PackedStringArray()
var dialogue_hook: StringName = &""   # script_id(hook=npc_dialogue) — 없으면 &""
var _source: Dictionary = {}


static func parse(d: Dictionary, at: String, r: SchemaReader, module_id: String) -> NpcDefinition:
	var before: int = SchemaIssue.count_errors(r.issues)
	var npc := NpcDefinition.new()
	npc._source = d.duplicate(true)
	npc.npc_id = r.read_own_ns_id(d, "npc_id", at, module_id)
	var nk: Variant = r.read_loc_key(d, "name_key", at, true)
	if nk != null:
		npc.name_key = nk
	var rig_v: Variant = r.read_string(d, "rig", at, true)
	if rig_v != null:
		if AssetKeyTable.kind_of_key(rig_v) == "rig":
			npc.rig = rig_v
		else:
			r.bad_value(SchemaReader.key_path(at, "rig"), "Core asset key core.rig.*", rig_v)
	var ap: Variant = r.read_object(d, "appearance", at, false)
	if ap != null:
		var ap_d: Dictionary = ap
		var ap_at: String = SchemaReader.key_path(at, "appearance")
		var bc: Variant = r.read_string(ap_d, "body_color", ap_at, false, "")
		if bc != null and bc != "" and not SchemaReader.is_color(bc):
			r.bad_value(SchemaReader.key_path(ap_at, "body_color"), "Color ^#[0-9a-fA-F]{6}$", bc)
		var acc: Variant = r.read_string(ap_d, "accessory", ap_at, false, "", true)
		if acc != null and acc != "":
			if AssetKeyTable.is_asset_key(acc):
				npc.accessory = acc
			else:
				r.bad_value(SchemaReader.key_path(ap_at, "accessory"), "Core asset key", acc)
	var ha: Variant = r.read_string(d, "hub_anchor", at, true)
	if ha != null:
		if SchemaReader.is_marker_name(ha):
			npc.hub_anchor = ha
		else:
			r.bad_value(SchemaReader.key_path(at, "hub_anchor"), "marker name ^[A-Z][A-Za-z0-9]*$", ha)
	npc.idle_line_keys = r.read_loc_key_array(d, "idle_line_keys", at, false, 0)
	npc.dialogue_hook = r.read_script_ref(d, "dialogue_hook", at)
	r.warn_unknown(d, KNOWN_KEYS, at)
	if SchemaIssue.count_errors(r.issues) > before:
		return null
	return npc


static func from_dict(d: Dictionary) -> Result:
	var issues: Array[SchemaIssue] = []
	var v: Variant = d.get("npc_id", "")
	var ns: String = Ids.namespace_of(v) if typeof(v) == TYPE_STRING else ""
	var npc: NpcDefinition = parse(d, "$", SchemaReader.new("WORLD", issues), ns)
	return SchemaIssue.to_result(npc, issues)


func to_dict() -> Dictionary:
	return _source.duplicate(true)
