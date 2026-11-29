class_name InMemoryModuleSource
extends ModuleSourcePort
## [테스트 대역 — tests/support 전용, ARCHITECTURE §4.5] ModuleSourcePort 가짜: 경로 → 텍스트 사전 + 신뢰 수준 지정.
## 가져오기 자산은 "있다"는 표시(resources)만 둔다. read_text 호출을 기록한다(MT-006류 "다른 디렉터리는 읽지 않음" 확인).
## add_module()은 DATA_MODEL §8·§9·§7·§3.3 예시를 줄인 **최소 정상 모듈**을 만든다(로케일 `namespace` = module_id 포함 — §3.3 필수)
## — 테스트는 get_json/put_json으로 고쳐 쓴다.

var root: String
var source_id: StringName
var trust_level: StringName
var files: Dictionary = {}          # 절대 경로 → String
var resources: Dictionary = {}      # 절대 경로 → true
var read_log: PackedStringArray = PackedStringArray()
var scene_inspections: Dictionary = {}   # 절대 경로 → SceneInspection


func _init(p_source_id: StringName = &"memory", p_trust_level: StringName = &"builtin", p_root: String = "mem://modules") -> void:
	source_id = p_source_id
	trust_level = p_trust_level
	root = p_root.trim_suffix("/")


# --- ModuleSourcePort ---
func get_source_id() -> StringName:
	return source_id


func get_trust_level() -> StringName:
	return trust_level


func get_root() -> String:
	return root


func list_module_dirs() -> PackedStringArray:
	var names: Dictionary = {}
	for p: String in files.keys():
		_add_dir_name(p, names)
	for p2: String in resources.keys():
		_add_dir_name(p2, names)
	var out := PackedStringArray()
	for n: String in names.keys():
		out.append(root.path_join(n))
	out.sort()
	return out


func read_text(path: String, max_bytes: int) -> TextReadResult:
	read_log.append(path)
	var r := TextReadResult.new()
	if not files.has(path):
		r.status = &"not_found"
		return r
	var text: String = files[path]
	if max_bytes >= 0 and text.to_utf8_buffer().size() > max_bytes:
		r.status = &"too_large"
		return r
	r.status = &"ok"
	r.text = text
	return r


func raw_file_exists(path: String) -> bool:
	return files.has(path)


func resource_exists(path: String) -> bool:
	return resources.has(path)


func list_files(dir: String, extensions: PackedStringArray, recursive: bool) -> PackedStringArray:
	var base: String = dir.trim_suffix("/") + "/"
	var exts := PackedStringArray()
	for e: String in extensions:
		exts.append(e.trim_prefix(".").to_lower())
	var out := PackedStringArray()
	var all: Array = files.keys() + resources.keys()
	for p: Variant in all:
		var s: String = p
		if not s.begins_with(base):
			continue
		if not recursive and s.substr(base.length()).contains("/"):
			continue
		if exts.is_empty() or exts.has(s.get_extension().to_lower()):
			if not out.has(s):
				out.append(s)
	out.sort()
	return out


func inspect_scene(path: String) -> SceneInspection:
	if scene_inspections.has(path):
		return scene_inspections[path]
	var s := SceneInspection.new()
	s.ok = resources.has(path)
	return s


# --- 테스트 편의 ---
func path_of(module_dir: String, rel: String) -> String:
	return root.path_join(module_dir).path_join(rel)


func put_text(module_dir: String, rel: String, text: String) -> void:
	files[path_of(module_dir, rel)] = text


func put_json(module_dir: String, rel: String, d: Variant) -> void:
	put_text(module_dir, rel, JSON.stringify(d, "  "))


## 없거나 객체가 아니면 {}
func get_json(module_dir: String, rel: String) -> Dictionary:
	var p: String = path_of(module_dir, rel)
	if not files.has(p):
		return {}
	var v: Variant = JSON.parse_string(files[p])
	return v if typeof(v) == TYPE_DICTIONARY else {}


func put_resource(module_dir: String, rel: String) -> void:
	resources[path_of(module_dir, rel)] = true


func remove(module_dir: String, rel: String) -> void:
	var p: String = path_of(module_dir, rel)
	files.erase(p)
	resources.erase(p)


## 그 모듈 디렉터리 아래 read_text 호출 수
func reads_under(module_dir: String) -> int:
	var prefix: String = root.path_join(module_dir) + "/"
	var n: int = 0
	for p: String in read_log:
		if p.begins_with(prefix):
			n += 1
	return n


## 최소 정상 모듈. opts: dir(디렉터리 이름, 기본 module_id) · stages(int, 기본 1) · order(map.order, 기본 1) ·
## version(기본 "1.0.0") · min_core(기본 "0.1.0") · dependencies(Array) · unlock_requires(Array, 기본 [] = 처음부터 열림)
func add_module(module_id: String, opts: Dictionary = {}) -> void:
	var dir: String = opts.get("dir", module_id)
	var n_stages: int = opts.get("stages", 1)
	var stage_ids: Array = []
	for i: int in range(n_stages):
		stage_ids.append("%s.s%02d" % [module_id, i + 1])
	var manifest: Dictionary = {
		"format": "boko.manifest", "schema_version": 1, "module_id": module_id,
		"module_version": opts.get("version", "1.0.0"), "minimum_core_version": opts.get("min_core", "0.1.0"),
		"display_name": module_id + ".world.name", "description": module_id + ".world.description",
		"thumbnail": "assets/ui/thumbnail.png", "entry_scene": "scenes/hub.tscn",
		"stage_list": stage_ids, "dependencies": opts.get("dependencies", []),
		"learning_categories": ["sequencing"], "supported_locales": ["ko", "en"],
	}
	var world: Dictionary = {
		"format": "boko.world", "schema_version": 1, "world_id": module_id,
		"map": {"order": opts.get("order", 1)},
		"unlock": {"mode": "all", "requires": opts.get("unlock_requires", [])},
		"theme": {"palette": {"sky_top": "#8fd3ff", "sky_bottom": "#e9f8ff", "tile_top": "#7bd36a",
				"tile_side": "#b07d4f", "accent": "#ffcf4a", "fog": "#dff3ff"}, "tile_style": "grass"},
		"hub": {"player_spawn": "PlayerSpawn"},
		"npcs": [{"npc_id": module_id + ".npc_pip", "name_key": module_id + ".npc.npc_pip.name",
				"rig": "core.rig.npc_basic", "hub_anchor": "NpcPip"}],
		"missions": [{"mission_id": module_id + ".m01", "npc_id": module_id + ".npc_pip",
				"title_key": module_id + ".mission.m01.title", "intro_keys": [module_id + ".mission.m01.intro.1"],
				"stage_ids": stage_ids}],
		"learning_objectives": [{"objective_id": module_id + ".obj_sequence", "category": "sequencing", "level": 1,
				"title_key": module_id + ".obj.obj_sequence.title", "description_key": module_id + ".obj.obj_sequence.desc"}],
	}
	put_json(dir, "manifest.json", manifest)
	put_json(dir, "world.json", world)
	for sid: Variant in stage_ids:
		var local: String = String(sid).split(".")[1]
		put_json(dir, "stages/%s.json" % local, stage_doc(String(sid), module_id + ".m01"))
	for loc: String in ["ko", "en"]:
		put_json(dir, "locales/%s.json" % loc, {"format": "boko.locale", "schema_version": 1, "locale": loc,
				"namespace": module_id, "messages": {module_id + ".world.name": module_id + " (" + loc + ")"}})
	put_resource(dir, "assets/ui/thumbnail.png")
	put_resource(dir, "scenes/hub.tscn")


## 최소 스테이지 문서(DATA_MODEL §7.2 필수 필드 — 내용 규칙은 P3·P4)
static func stage_doc(stage_id: String, mission_id: String) -> Dictionary:
	var parts: PackedStringArray = stage_id.split(".")
	var ns: String = parts[0]
	var local: String = parts[1] if parts.size() > 1 else stage_id
	var d: Dictionary = {
		"format": "boko.stage", "schema_version": 1, "stage_id": stage_id,
		"title_key": "%s.stage.%s.title" % [ns, local], "briefing_key": "%s.stage.%s.briefing" % [ns, local],
		"learning": {"objectives": [ns + ".obj_sequence"], "concepts": ["sequencing"], "level": 1},
		"board": {"size": [3, 1], "tiles": ["..."]}, "actor": {"cell": [0, 0], "facing": "E"},
		"goals": {"evaluate": "on_program_end", "all": [{"type": "reach", "cell": [2, 0]}]},
		"palette": {"blocks": ["move_forward"]}, "par": {"blocks": 2}, "hints": [], "reference_solutions": [],
	}
	if mission_id != "":
		d["mission_id"] = mission_id
	return d


func _add_dir_name(p: String, names: Dictionary) -> void:
	if not p.begins_with(root + "/"):
		return
	var rest: String = p.substr(root.length() + 1)
	var slash: int = rest.find("/")
	if slash > 0:
		names[rest.substr(0, slash)] = true
