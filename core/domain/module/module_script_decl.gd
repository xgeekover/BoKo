class_name ModuleScriptDecl
extends RefCounted
## manifest `scripts[]` 항목 — Optional Script 선언(DATA_MODEL §9.5 ScriptDecl). Phase 1은 선언 형식만 본다
## (S-3 경로·훅 종류). S-1·S-2·S-4는 G0·G10 텍스트 검사, S-5·S-6은 FULL — 둘 다 P4. 스크립트는 로드하지 않는다(B2).

const HOOKS: Array[String] = ["hub_presentation", "cutscene", "npc_dialogue"]
const KNOWN_KEYS: Array[String] = ["script_id", "hook", "path"]
const SCRIPTS_DIR: String = "scripts/"

var script_id: StringName = &""
var hook: StringName = &""
var path: String = ""
var _source: Dictionary = {}


static func parse(d: Dictionary, at: String, reader: SchemaReader) -> ModuleScriptDecl:
	var before: int = SchemaIssue.count_errors(reader.issues)
	var decl := ModuleScriptDecl.new()
	decl._source = d.duplicate(true)
	var sid: Variant = reader.read_string(d, "script_id", at, true)
	if sid != null:
		if Ids.is_entity_id(sid):
			decl.script_id = StringName(sid)
		else:
			reader.bad_value(SchemaReader.key_path(at, "script_id"), "script_id ^[a-z0-9][a-z0-9_]{0,31}$", sid)
	var hk: Variant = reader.read_string(d, "hook", at, true)
	if hk != null:
		if HOOKS.has(hk):
			decl.hook = StringName(hk)
		else:
			reader.add_error(&"SECURITY_UNKNOWN_HOOK", SchemaReader.key_path(at, "hook"), "unknown hook kind \"%s\"" % str(hk),
					{"hook": hk})
	var p: Variant = reader.read_string(d, "path", at, true)
	if p != null:
		var ok: Variant = reader.check_asset_ref(p, SchemaReader.key_path(at, "path"), "path", SchemaReader.SCRIPT_EXTS)
		if ok != null:
			if String(ok).begins_with(SCRIPTS_DIR):
				decl.path = ok
			else:
				reader.add_error(&"SECURITY_SCRIPT_OUTSIDE_SCRIPTS_DIR", SchemaReader.key_path(at, "path"),
						"script %s must be under scripts/" % str(ok), {"path": ok})
	reader.warn_unknown(d, KNOWN_KEYS, at)
	if SchemaIssue.count_errors(reader.issues) > before:
		return null
	return decl


static func from_dict(d: Dictionary) -> Result:
	var issues: Array[SchemaIssue] = []
	var decl: ModuleScriptDecl = parse(d, "$", SchemaReader.new("MANIFEST", issues))
	return SchemaIssue.to_result(decl, issues)


func to_dict() -> Dictionary:
	return _source.duplicate(true)
