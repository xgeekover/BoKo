class_name ModuleScriptRules
extends RefCounted
## 모듈 스크립트·씬 규칙 값 객체(`boko.module_script_rules` — DATA_MODEL §14 domain/common, 값 = MODULE_SYSTEM §6.4·ARCHITECTURE §5.12.3).
## ScriptSourceScanner·SceneTextScanner·ModuleValidator·ModuleScriptLoader·GodotModuleProbe가 같은 값을 읽는다(MODULE_SYSTEM AP-1).
## 읽기는 CoreDataLoader(조립 루트) → from_dict. `scene_rules`(선택 키 — §3.6.2a)는 있으면 꼴을 검사한다(키 9개 — P4-K CR-K5).
## **정본 기본값 CANONICAL** = core/data/modules/module_script_rules.json 과 같은 값(시험이 파일·C0b 내장 기본값과 대조 — D-075 N-S11).
## 스캐너·프로브는 effective(rules)를 쓴다: 규칙을 못 읽었거나(조립 루트가 빈 값 객체 — core_data_missing) 규칙 없이 만든 검증기면
## 정본 허용 목록으로 검사한다(빈 규칙 = 모두 거부가 아니라 — C0b pre_import_check.py 의 내장 기본값과 같은 원칙, D-082).

const FORMAT: String = "boko.module_script_rules"
## hook_bases에 반드시 있어야 하는 훅 종류(ARCHITECTURE §5.12.1 get_hook_kind 값)
const HOOK_KINDS: Array[StringName] = [&"hub_presentation", &"cutscene", &"npc_dialogue"]
const LIMIT_INT_KEYS: Array[String] = ["max_for_nesting", "max_range_constant"]
## scene_rules 의 문자열 목록 키(MODULE_SYSTEM §3.6.2a·§6.4) — 있으면 모두 있어야 한다
const SCENE_LIST_KEYS: Array[String] = ["allowed_node_types", "allowed_resource_types", "external_only_resource_types",
		"allowed_track_types", "allowed_track_properties", "forbidden_properties", "allowed_sections", "allowed_node_header_keys"]
const ANIMATION_PLAYER_KEYS: Array[String] = ["allow_as_scene_root", "allow_root_node_override"]
const CANONICAL: Dictionary = {
	"format": "boko.module_script_rules",
	"schema_version": 1,
	"hook_bases": {
		"hub_presentation": "res://presentation/module_hooks/hooks/hub_presentation_hook.gd",
		"cutscene": "res://presentation/module_hooks/hooks/cutscene_hook.gd",
		"npc_dialogue": "res://presentation/module_hooks/hooks/npc_dialogue_hook.gd",
	},
	"allowed_identifiers": [
		"HubPresentationHook", "CutsceneHook", "NpcDialogueHook", "HubFacade", "CutsceneFacade", "DialogueFacade",
		"HubProgressView", "CutsceneContext", "int", "float", "bool", "String", "StringName", "Vector2", "Vector3",
		"Color", "Array", "Dictionary", "PackedStringArray", "sin", "cos", "lerp", "clamp", "min", "max", "abs",
		"floor", "ceil", "round", "str", "len", "range", "randf_range", "randi_range",
	],
	"forbidden_keywords": ["while", "await", "signal", "static", "class_name", "@tool", "preload", "load"],
	"limits": {
		"max_for_nesting": 2,
		"max_range_constant": 1000,
		"allow_recursion": false,
	},
	"scene_rules": {
		"allowed_node_types": [
			"Node3D", "MeshInstance3D", "MultiMeshInstance3D", "Marker3D", "StaticBody3D", "CollisionShape3D", "Path3D",
			"PathFollow3D", "Sprite3D", "Decal", "GPUParticles3D", "CPUParticles3D", "OmniLight3D", "SpotLight3D",
			"AudioStreamPlayer3D", "AnimationPlayer", "Skeleton3D", "BoneAttachment3D",
		],
		"allowed_resource_types": [
			"ArrayMesh", "BoxMesh", "SphereMesh", "CylinderMesh", "PlaneMesh", "PrismMesh", "CapsuleMesh", "TorusMesh",
			"StandardMaterial3D", "ORMMaterial3D", "Texture2D", "CompressedTexture2D", "ImageTexture", "Curve3D",
			"Curve", "Gradient", "GradientTexture1D", "BoxShape3D", "SphereShape3D", "CapsuleShape3D", "CylinderShape3D",
			"ConvexPolygonShape3D", "ConcavePolygonShape3D", "ParticleProcessMaterial", "MultiMesh", "Animation",
			"AnimationLibrary", "Skin", "AudioStreamOggVorbis", "AudioStreamWAV", "AudioStreamMP3",
		],
		"external_only_resource_types": ["PackedScene"],
		"allowed_track_types": ["value", "bezier", "position_3d", "rotation_3d", "scale_3d", "blend_shape", "audio", "animation"],
		"allowed_track_properties": [
			"visible", "position", "rotation", "rotation_degrees", "scale", "transform", "quaternion", "transparency",
			"modulate", "light_energy", "light_color", "emitting", "frame", "albedo_color", "emission_energy_multiplier",
		],
		"forbidden_properties": ["advance_expression", "advance_expression_base_node", "expression"],
		"allowed_sections": ["gd_scene", "gd_resource", "ext_resource", "sub_resource", "node", "editable", "resource"],
		"allowed_node_header_keys": ["name", "type", "parent", "instance", "index", "unique_id"],
		"animation_player": {
			"allow_as_scene_root": false,
			"allow_root_node_override": false,
		},
	},
}

var hook_bases: Dictionary = {}                                   # StringName 훅 종류 → 기반 스크립트 경로(res://presentation/module_hooks/hooks/…)
var allowed_identifiers: PackedStringArray = PackedStringArray()  # S-4 허용 식별자(ARCHITECTURE §5.12.3)
var forbidden_keywords: PackedStringArray = PackedStringArray()
var limits: Dictionary = {}                                       # {max_for_nesting: int, max_range_constant: int, allow_recursion: bool}
var scene_rules: Dictionary = {}                                  # 선택 키 — 모듈 씬 허용 목록(MODULE_SYSTEM §3.6.2a). 없으면 {}


## 실패 code: &"script_rules_bad_format" | &"script_rules_bad_schema" | &"script_rules_bad_value"(args.field)
static func from_dict(d: Dictionary) -> Result:
	if d.get("format", null) != FORMAT:
		return Result.failure(BokoError.make(&"script_rules_bad_format", "format must be \"boko.module_script_rules\""))
	var sv: Variant = d.get("schema_version", null)
	if not Ids.is_json_int(sv) or not CoreInfo.supports_schema(FORMAT, Ids.to_json_int(sv)):
		return Result.failure(BokoError.make(&"script_rules_bad_schema", "unsupported schema_version"))
	var r := ModuleScriptRules.new()
	var hb_v: Variant = d.get("hook_bases", null)
	if typeof(hb_v) != TYPE_DICTIONARY:
		return _bad("hook_bases", "must be an object")
	var hb: Dictionary = hb_v
	for kind: StringName in HOOK_KINDS:
		var path_v: Variant = hb.get(String(kind), null)
		if typeof(path_v) != TYPE_STRING or not (path_v as String).begins_with("res://") or not (path_v as String).ends_with(".gd"):
			return _bad("hook_bases", "%s must be a res:// .gd path" % String(kind))
		r.hook_bases[kind] = String(path_v)
	if hb.size() != HOOK_KINDS.size():
		return _bad("hook_bases", "only the three hook kinds are allowed")
	var ai: Variant = _names(d.get("allowed_identifiers", null))
	if ai == null:
		return _bad("allowed_identifiers", "must be an array of unique non-empty strings")
	r.allowed_identifiers = ai
	var fk: Variant = _names(d.get("forbidden_keywords", null))
	if fk == null:
		return _bad("forbidden_keywords", "must be an array of unique non-empty strings")
	r.forbidden_keywords = fk
	var lim_v: Variant = d.get("limits", null)
	if typeof(lim_v) != TYPE_DICTIONARY:
		return _bad("limits", "must be an object")
	var lim: Dictionary = lim_v
	for key: String in LIMIT_INT_KEYS:
		if not Ids.is_json_int(lim.get(key, null)) or Ids.to_json_int(lim[key]) < 0:
			return _bad("limits", "%s must be an integer >= 0" % key)
		r.limits[key] = Ids.to_json_int(lim[key])
	if typeof(lim.get("allow_recursion", null)) != TYPE_BOOL:
		return _bad("limits", "allow_recursion must be a bool")
	r.limits["allow_recursion"] = bool(lim["allow_recursion"])
	var sr_v: Variant = d.get("scene_rules", null)
	if sr_v != null:
		if typeof(sr_v) != TYPE_DICTIONARY:
			return _bad("scene_rules", "must be an object when present")
		var why: String = _scene_rules_problem(sr_v as Dictionary)
		if not why.is_empty():
			return _bad("scene_rules", why)
		r.scene_rules = (sr_v as Dictionary).duplicate(true)
	return Result.success(r)


## CR-K5: scene_rules 꼴 — 키 9개(목록 8 = 겹치지 않는 비지 않은 문자열 배열, animation_player = 불 2개). 문제 없으면 ""
static func _scene_rules_problem(sr: Dictionary) -> String:
	for key: Variant in sr.keys():
		if not SCENE_LIST_KEYS.has(str(key)) and str(key) != "animation_player":
			return "unknown key %s" % str(key)
	for key2: String in SCENE_LIST_KEYS:
		if _names(sr.get(key2, null)) == null:
			return "%s must be an array of unique non-empty strings" % key2
	var ap: Variant = sr.get("animation_player", null)
	if typeof(ap) != TYPE_DICTIONARY or (ap as Dictionary).size() != ANIMATION_PLAYER_KEYS.size():
		return "animation_player must be {allow_as_scene_root, allow_root_node_override}"
	for k: String in ANIMATION_PLAYER_KEYS:
		if typeof((ap as Dictionary).get(k, null)) != TYPE_BOOL:
			return "animation_player.%s must be a bool" % k
	return ""


## 정본 기본값(CANONICAL)으로 만든 규칙
static func canonical() -> ModuleScriptRules:
	return from_dict(CANONICAL).value


## 파일에서 읽힌 규칙인가(from_dict는 hook_bases 3개를 요구한다 — 빈 값 객체 ModuleScriptRules.new()는 false)
func is_loaded() -> bool:
	return hook_bases.size() == HOOK_KINDS.size()


## 스캐너·프로브가 실제로 쓰는 규칙: 읽힌 규칙이면 그대로(scene_rules가 없으면 정본 scene_rules를 더한 사본), 아니면 정본
static func effective(rules: ModuleScriptRules) -> ModuleScriptRules:
	if rules == null or not rules.is_loaded():
		return canonical()
	if not rules.scene_rules.is_empty():
		return rules
	var copy: ModuleScriptRules = from_dict(rules.to_dict()).value
	copy.scene_rules = (CANONICAL["scene_rules"] as Dictionary).duplicate(true)
	return copy


func to_dict() -> Dictionary:
	var hb: Dictionary = {}
	for kind: StringName in HOOK_KINDS:
		hb[String(kind)] = hook_bases.get(kind, "")
	var d: Dictionary = {
		"format": FORMAT, "schema_version": CoreInfo.max_schema(FORMAT), "hook_bases": hb,
		"allowed_identifiers": Array(allowed_identifiers), "forbidden_keywords": Array(forbidden_keywords),
		"limits": limits.duplicate(true),
	}
	if not scene_rules.is_empty():
		d["scene_rules"] = scene_rules.duplicate(true)
	return d


## 공개 보조(정본에 없는 이름 — 단계 1 기록 요청): 훅 종류 → 기반 스크립트 경로(S-5 상속 사슬 비교). 모르는 종류 = ""
func hook_base_path(kind: StringName) -> String:
	return String(hook_bases.get(kind, ""))


## 공개 보조: S-4 허용 식별자인가
func is_allowed_identifier(identifier: String) -> bool:
	return allowed_identifiers.has(identifier)


static func _names(v: Variant) -> Variant:
	if typeof(v) != TYPE_ARRAY:
		return null
	var out := PackedStringArray()
	for item: Variant in (v as Array):
		if typeof(item) != TYPE_STRING or (item as String).is_empty() or out.has(item):
			return null
		out.append(item)
	return out


static func _bad(field: String, message: String) -> Result:
	return Result.failure(BokoError.make(&"script_rules_bad_value", "%s %s" % [field, message], "", {"field": field}))
