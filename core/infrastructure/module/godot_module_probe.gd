class_name GodotModuleProbe
extends ModuleProbePort
## ModuleProbePort 실구현(ARCHITECTURE §5.13 — 포트 그대로, MODULE_SYSTEM §3.6.2 ④·⑤ · §5.2). FULL 프로필(CLI·CI)·월드 진입만 쓴다 —
## 부팅은 부르지 않는다(로드 = 코드 실행, BRIEF §8 B2). 포트 계약상 호출자가 builtin·텍스트 보안 검사 통과를 책임지지만, 이 구현도
## **로드하기 전에 스스로 한 번 더 막는다**(겹 방어 — P4-K):
##   · res:// 밖(external·user://) 경로 = 즉시 실패, 로드 0
##   · 스크립트(.gd만): 로드 전 ScriptSourceScanner(S-4) — 위반이 하나라도 있으면 로드하지 않는다(loaded = false, error = 첫 위반)
##   · 씬·리소스: 로드 전 **의존 닫힘** 검사 — 그 파일과 `ResourceLoader.get_dependencies()`로 따라간 모듈 안 파일들의 텍스트를
##     SceneTextScanner로 읽어 "로드 때 코드가 돌 수 있는" 위반(스크립트 참조 · 값 생성자 `Resource()`·`Object()` · 읽을 수 없는 구조)이
##     있으면 로드하지 않는다. 모듈 안 바이너리(.scn·.res)는 압축 안 된 바이트에서 스크립트 흔적을 찾고, 압축(RSCC)이면 로드하지 않는다
##     (U-MS-20 — 텍스트 검사가 불가능한 바이너리의 남는 위험을 줄인다)
## 로드한 뒤 = SceneState·Animation·Resource 속성 API로 씬 규칙(§3.6.2a)을 **텍스트 검사와 같은 코드**로 다시 적용(패리티 MT-187) +
## 인스턴스된 하위 씬 재귀(방문 집합 · 깊이 8 넘으면 SECURITY_SCENE_FORBIDDEN_PROPERTY what = instance depth — 멈추지 않음, I-8).
## 훅 스크립트 = get_base_script() 사슬에 hook_bases 경로 · is_abstract · can_instantiate · 로드 중 엔진 오류 수(S-5·S-6).
## 모듈 루트 = 그 파일에서 위로 올라가며 처음 만나는 manifest.json 이 있는 폴더(없으면 파일의 폴더).
## (P4-FS — R-α RA-01·RA-03·RA-09, Queen D-086) 로드 전 관문이 보는 파일 = 엔진이 로드할 파일이어야 한다:
##   · 모듈 안 숨김 이름(점으로 시작) = FILE_BAD_NAME, `<p>.remap` = SECURITY_FORBIDDEN_FILE_TYPE(원본 트리 = 언제나 · 내보낸 빌드 = 내보내기 꼴이
##     아니면 — ModuleRemapRules) → 로드하지 않는다
##   · 원문(.gd·.tscn·.tres)을 읽을 수 없으면: 원본 트리 = 로드하지 않는다(빈 글을 "통과"로 세지 않는다 — 로더와 같은 방향) ·
##     내보낸 빌드 = 내보내기 remap 이 있을 때만 텍스트 관문을 건너뛰고 CI 보증에 기댄다(MODULE_SYSTEM §3.6.1 — 로드 뒤 SceneState 규칙·S-5·S-6은 그대로)
##   내보낸 빌드 판별 = res://project.godot 없음(PCK에는 project.binary 만 — 실측).

const MAX_INSTANCE_DEPTH: int = 8
const RULES_PATH: String = "res://core/data/modules/module_script_rules.json"
const SCRIPT_EXTS: Array[String] = ["gd", "gdc", "cs"]
const BINARY_EXTS: Array[String] = ["scn", "res"]
const TEXT_EXTS: Array[String] = ["tscn", "tres"]
## Animation.track_get_type() → 텍스트 이름(Animation.TrackType 순서)
const TRACK_TYPE_NAMES: Array[String] = ["value", "position_3d", "rotation_3d", "scale_3d", "blend_shape", "method", "bezier", "audio",
		"animation"]
const TRANSFORM_TRACKS: Array[String] = ["position_3d", "rotation_3d", "scale_3d", "blend_shape"]

var _rules: ModuleScriptRules
var _logger: BokoLog
var _text_gate: bool = true
var _exported: bool = not FileAccess.file_exists("res://project.godot")
var _public_scene_deps: PackedStringArray = PackedStringArray()
var _sr: Dictionary = {}
## 시험용 기록: 이 프로브가 실제로 load()한 경로(차례대로) — "텍스트 검사가 로드보다 먼저"를 시험이 본다
var loaded_paths: PackedStringArray = PackedStringArray()


## rules == null 이면 Core 데이터(module_script_rules.json)를 직접 읽는다(못 읽으면 정본 기본값 — ModuleScriptRules.effective, D-082).
func _init(rules: ModuleScriptRules = null, logger: BokoLog = null) -> void:
	_rules = ModuleScriptRules.effective(rules if rules != null else _read_rules())
	_logger = logger
	_sr = _rules.scene_rules


## **시험 전용** — 로드 전 텍스트 관문을 끈 프로브(S-5·S-6 판정 자체를 S-4 위반 견본으로 보려고). `tests/**` 밖에서 부르면 계층 검사
## 위반(layer_rules.json forbidden_calls_from — P4-K CR-K4, D-082). 제품 조립·CLI는 _init만 쓴다.
static func without_text_gate(rules: ModuleScriptRules = null, logger: BokoLog = null) -> GodotModuleProbe:
	var p := GodotModuleProbe.new(rules, logger)
	p._text_gate = false
	return p


## 모듈 씬이 의존해도 되는 공개 Core 경로(asset_keys `module_scene_dependency: true` — DATA_MODEL §1.6)
func set_public_scene_dependencies(paths: PackedStringArray) -> void:
	_public_scene_deps = paths


static func _read_rules() -> ModuleScriptRules:
	var text: String = FileAccess.get_file_as_string(RULES_PATH)
	var parsed: Variant = JSON.parse_string(text) if not text.is_empty() else null
	if typeof(parsed) == TYPE_DICTIONARY:
		var r: Result = ModuleScriptRules.from_dict(parsed)
		if r.ok:
			return r.value
	return ModuleScriptRules.new()


# ================================================================================================
func probe_hook_script(path: String, base_path: String) -> HookScriptProbe:
	var r := HookScriptProbe.new()
	if not path.begins_with("res://"):
		r.error = BokoError.make(&"SECURITY_SCRIPT_IN_EXTERNAL", "only builtin (res://) scripts are probed — never loaded", "",
				{"path": path})
		return r
	if path.get_extension().to_lower() != "gd":
		r.error = BokoError.make(&"SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER", "only text .gd scripts can be checked before loading", "",
				{"path": path})
		return r
	var gate: ModuleIssue = _file_gate(path, module_root_of(path))
	if gate != null:
		r.error = BokoError.make(gate.code, gate.message + " — not loaded", "", {"path": path})
		return r
	var has_source: bool = FileAccess.file_exists(path)
	if not has_source and not (_exported and FileAccess.file_exists(path + ".remap")):
		r.error = BokoError.make(&"REF_FILE_NOT_FOUND", "script not found", "", {"path": path})
		return r
	if _text_gate and has_source:   # 내보낸 빌드 + 원문 없음(.gdc) = CI 보증 — 런타임 S-4 생략(§3.6.1), S-5·S-6 아래 그대로
		var issues: Array[SchemaIssue] = ScriptSourceScanner.scan(FileAccess.get_file_as_string(path), _rules)
		if not issues.is_empty():
			var first: SchemaIssue = issues[0]
			r.error = BokoError.make(first.code, "script failed the source check — not loaded", "",
					{"path": path, "line": first.line, "token": first.details.get("token", ""), "count": issues.size()})
			return r
	var before: int = _error_count()
	loaded_paths.append(path)
	var res: Resource = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REUSE)
	var after: int = _error_count()
	var script: Script = res as Script
	if script == null:
		r.error = BokoError.make(&"SECURITY_SCRIPT_PARSE_ERROR", "script did not load", "", {"path": path})
		return r
	r.is_abstract = script.is_abstract()
	r.can_instantiate = script.can_instantiate()
	r.loaded = after == before and (r.can_instantiate or r.is_abstract)
	var base: Script = script.get_base_script()
	var guard: int = 0
	while base != null and guard < 32:
		if base.resource_path == base_path:
			r.extends_base = true
			break
		base = base.get_base_script()
		guard += 1
	if not r.loaded:
		r.error = BokoError.make(&"SECURITY_SCRIPT_PARSE_ERROR", "script failed to compile", "",
				{"path": path, "engine_errors": after - before})
	return r


# ================================================================================================
func probe_scene(path: String) -> SceneInspection:
	var s := SceneInspection.new()
	if not path.begins_with("res://"):
		s.error = BokoError.make(&"SECURITY_EXTERNAL_BINARY_RESOURCE" if BINARY_EXTS.has(path.get_extension().to_lower())
				else &"SECURITY_SCENE_HAS_SCRIPT", "only builtin (res://) scenes are probed — never loaded", "", {"path": path})
		return s
	if not ResourceLoader.exists(path) and not FileAccess.file_exists(path):
		s.error = BokoError.make(&"REF_SCENE_LOAD_FAILED", "scene not found", "", {"path": path})
		return s
	var module_root: String = module_root_of(path)
	# ---- 로드 전 관문: 의존 닫힘의 로드 위험 ----
	var blocked: Array[ModuleIssue] = []
	_gate_closure(path, module_root, blocked, {}, 0)
	if not blocked.is_empty():
		s.rule_issues = blocked
		s.error = BokoError.make(&"scene_load_unsafe", "scene would run code when loaded — not loaded", "",
				{"path": path, "count": blocked.size()})
		return s
	# ---- 로드 + SceneState 규칙 ----
	var before: int = _error_count()
	loaded_paths.append(path)
	var res: Resource = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REUSE)
	var after: int = _error_count()
	var ps: PackedScene = res as PackedScene
	if ps == null:
		if res != null:
			# 씬이 아닌 리소스(.tres·.res) — 리소스 규칙만
			var rc := _Collector.new(self, _rel(path, module_root), module_root)
			rc.visit_resource(res, "", "")
			s.rule_issues = rc.issues
			s.ok = after == before
			return s
		s.error = BokoError.make(&"REF_SCENE_LOAD_FAILED", "scene did not load", "", {"path": path})
		return s
	var col := _Collector.new(self, _rel(path, module_root), module_root)
	col.visit_scene(ps, "", 0, {path: true})
	s.node_names = col.node_names
	s.node_paths = col.node_paths
	s.node_types = col.node_types
	s.rule_issues = col.issues
	s.has_script = col.has_script
	s.script_paths = col.script_paths
	s.ok = after == before and ps.can_instantiate()
	if not s.ok and s.error == null:
		s.error = BokoError.make(&"REF_SCENE_LOAD_FAILED", "scene failed to load cleanly", "",
				{"path": path, "engine_errors": after - before})
	return s


## 모듈 루트 = 위로 올라가며 처음 만나는 manifest.json 폴더(없으면 그 파일의 폴더)
static func module_root_of(path: String) -> String:
	var dir: String = path.get_base_dir()
	var guard: int = 0
	while dir.begins_with("res://") and dir.length() > "res://".length() and guard < 16:
		if FileAccess.file_exists(dir.path_join("manifest.json")):
			return dir
		dir = dir.get_base_dir()
		guard += 1
	return path.get_base_dir()


static func _rel(path: String, module_root: String) -> String:
	return path.substr(module_root.length() + 1) if path.begins_with(module_root + "/") else path


func _inside(path: String, module_root: String) -> bool:
	return path.begins_with(module_root + "/") or _public_scene_deps.has(path)


## 의존 닫힘(로드 없이): 모듈 안 텍스트 = SceneTextScanner의 로드 위험 위반, 모듈 안 스크립트 의존 = 막음, 모듈 안 바이너리 =
## 바이트 흔적·압축 확인. 모듈 밖 의존은 따라가지 않는다(그 판정은 B 단계 SECURITY_SCENE_EXTERNAL_DEPENDENCY — 모듈 밖 파일은
## 게임과 함께 검토된 Core·저장소 파일이다).
func _gate_closure(path: String, module_root: String, out: Array[ModuleIssue], seen: Dictionary, depth: int) -> void:
	if seen.has(path) or depth > MAX_INSTANCE_DEPTH + 1:
		return
	seen[path] = true
	var ext: String = path.get_extension().to_lower()
	var rel: String = _rel(path, module_root)
	var gate: ModuleIssue = _file_gate(path, module_root)
	if gate != null:
		out.append(gate)
		return
	if SCRIPT_EXTS.has(ext):
		out.append(ModuleIssue.error(&"SECURITY_SCENE_HAS_SCRIPT", rel, "$", "%s is a script" % rel,
				{"what": "dependency", "name": path, "stage": "F"}))
		return
	if TEXT_EXTS.has(ext):
		if FileAccess.file_exists(path):
			for si: SchemaIssue in SceneTextScanner.scan(rel, FileAccess.get_file_as_string(path), _rules):
				if _load_unsafe(si):
					var mi := ModuleIssue.error(si.code, rel, "$", si.message, si.details)
					mi.line = si.line
					out.append(mi)
		elif not (_exported and FileAccess.file_exists(path + ".remap")):
			# 원본 트리에서 원문을 읽을 수 없다 — 빈 글을 "통과"로 세지 않는다(RA-03 방향 일치). 내보낸 빌드 + 내보내기 remap = CI 보증(생략)
			out.append(ModuleIssue.error(&"REF_SCENE_LOAD_FAILED", rel, "$", "scene text of %s cannot be read before loading" % rel,
					{"what": "unreadable", "stage": "F"}))
			return
	elif BINARY_EXTS.has(ext):
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
		if bytes.size() >= 4 and bytes.slice(0, 4).get_string_from_ascii() == "RSCC":
			out.append(ModuleIssue.error(&"SECURITY_SCENE_HAS_SCRIPT", rel, "$",
					"compressed binary resource cannot be checked before loading", {"what": "compressed binary", "stage": "F"}))
			return
		for marker: String in ["GDScript", "CSharpScript"]:
			if _bytes_contain(bytes, marker.to_ascii_buffer()):
				out.append(ModuleIssue.error(&"SECURITY_SCENE_HAS_SCRIPT", rel, "$",
						"binary resource contains a script (%s)" % marker, {"what": "binary script", "name": marker, "stage": "F"}))
				return
	for dep: String in ResourceLoader.get_dependencies(path):
		var target: String = _dep_target(dep, path)
		if target.is_empty():
			continue
		var t_ext: String = target.get_extension().to_lower()
		if not _inside(target, module_root):
			continue
		if SCRIPT_EXTS.has(t_ext) or TEXT_EXTS.has(t_ext) or BINARY_EXTS.has(t_ext):
			_gate_closure(target, module_root, out, seen, depth + 1)


## 파일 하나의 관문(RA-01·RA-09): 모듈 안 숨김 마디 = FILE_BAD_NAME · 옆 `.remap`(원본 트리 = 언제나, 내보낸 빌드 = 내보내기 꼴이 아니면)
## = SECURITY_FORBIDDEN_FILE_TYPE. 통과 = null
func _file_gate(path: String, module_root: String) -> ModuleIssue:
	var rel: String = _rel(path, module_root)
	if path.begins_with(module_root + "/") and ModuleRemapRules.has_hidden_segment(rel):   # 공유 한 줄 규칙(`.DS_Store` 파일만 예외 — D-088)
		return ModuleIssue.error(&"FILE_BAD_NAME", rel, "$", "hidden file %s" % rel, {"what": "hidden", "name": rel.get_file(), "stage": "F"})
	var remap_path: String = path + ".remap"
	if FileAccess.file_exists(remap_path):
		var why: String = ModuleRemapRules.problem(path, FileAccess.get_file_as_string(remap_path), _exported)
		if not why.is_empty():
			return ModuleIssue.error(&"SECURITY_FORBIDDEN_FILE_TYPE", rel, "$", why, {"what": "remap", "name": rel + ".remap",
					"stage": "F"})
	return null


## 로드 때 코드가 돌 수 있는 텍스트 위반인가: 스크립트 참조 · 값 생성자(Resource()·Object()·모르는 것) · 읽을 수 없는 구조.
## 나머지(method 트랙 · 식 · 연결 · 경로 · 노드·리소스 타입)는 로드만으로는 돌지 않는다(E-13) — 로드 뒤 SceneState 검사가 같은 코드로 낸다
static func _load_unsafe(si: SchemaIssue) -> bool:
	var what: String = String(si.details.get("what", ""))
	if si.code == &"SECURITY_SCENE_HAS_SCRIPT":
		return true
	if si.code == &"SECURITY_SCENE_FORBIDDEN_TYPE" and what == "value":
		return true
	return si.code == &"SECURITY_SCENE_FORBIDDEN_PROPERTY" and what == "syntax"


static func _bytes_contain(hay: PackedByteArray, needle: PackedByteArray) -> bool:
	var n: int = needle.size()
	if n == 0 or hay.size() < n:
		return false
	var first: int = needle[0]
	var i: int = hay.find(first)
	while i >= 0 and i + n <= hay.size():
		if hay.slice(i, i + n) == needle:
			return true
		i = hay.find(first, i + 1)
	return false


## get_dependencies 한 항목 → 실제 대상(uid를 먼저 푼다 — E-14). 못 풀면 path 칸
static func _dep_target(dep: String, from_path: String) -> String:
	var parts: PackedStringArray = dep.split("::")
	var uid_text: String = ""
	var p: String = ""
	if parts.size() >= 3:
		uid_text = parts[0]
		p = parts[parts.size() - 1]
	elif dep.begins_with("uid://"):
		uid_text = dep
	else:
		p = dep
	if not uid_text.is_empty() and uid_text.begins_with("uid://"):
		var id: int = ResourceUID.text_to_id(uid_text)
		if id != ResourceUID.INVALID_ID and ResourceUID.has_id(id):
			return ResourceUID.get_id_path(id)
	if p.is_empty():
		return ""
	if not p.begins_with("res://") and not p.begins_with("user://"):
		p = from_path.get_base_dir().path_join(p).simplify_path()
	return p


func _error_count() -> int:
	if _logger != null:
		return _logger.engine_error_count()
	return _capture_count()


var _capture: EngineErrorCapture = null


func _capture_count() -> int:
	if _capture == null:
		_capture = EngineErrorCapture.new()
		_capture.install()
	return _capture.error_count()


## 조립 해제(시험) — 따로 설치한 엔진 오류 포착기를 뗀다
func dispose() -> void:
	if _capture != null:
		_capture.uninstall()
		_capture = null


# ================================================================================================
## SceneState·Resource 를 걸어 씬 규칙을 적용한다(텍스트 SceneTextScanner와 같은 코드 이름)
class _Collector:
	extends RefCounted
	var issues: Array[ModuleIssue] = []
	var node_names: PackedStringArray = PackedStringArray()
	var node_paths: PackedStringArray = PackedStringArray()
	var node_types: PackedStringArray = PackedStringArray()
	var has_script: bool = false
	var script_paths: PackedStringArray = PackedStringArray()
	var _probe: GodotModuleProbe
	var _file: String
	var _module_root: String
	var _nodes: Dictionary = {}
	var _resources: Dictionary = {}
	var _ext_only: Dictionary = {}
	var _track_types: Dictionary = {}
	var _track_props: Dictionary = {}
	var _forbidden_props: Dictionary = {}
	var _ap_root_ok: bool = false
	var _ap_root_node_ok: bool = false
	var _seen_res: Dictionary = {}

	func _init(probe: GodotModuleProbe, file: String, module_root: String) -> void:
		_probe = probe
		_file = file
		_module_root = module_root
		var sr: Dictionary = probe._sr
		_nodes = _set_of(sr.get("allowed_node_types", []))
		_resources = _set_of(sr.get("allowed_resource_types", []))
		_ext_only = _set_of(sr.get("external_only_resource_types", []))
		_track_types = _set_of(sr.get("allowed_track_types", []))
		_track_props = _set_of(sr.get("allowed_track_properties", []))
		_forbidden_props = _set_of(sr.get("forbidden_properties", []))
		var ap: Variant = sr.get("animation_player", {})
		if typeof(ap) == TYPE_DICTIONARY:
			_ap_root_ok = bool((ap as Dictionary).get("allow_as_scene_root", false))
			_ap_root_node_ok = bool((ap as Dictionary).get("allow_root_node_override", false))

	static func _set_of(v: Variant) -> Dictionary:
		var d: Dictionary = {}
		if typeof(v) == TYPE_ARRAY:
			for item: Variant in (v as Array):
				d[str(item)] = true
		return d

	func _add(code: StringName, what: String, name: String, node: String, instance_path: String, instance_of: String,
			message: String) -> void:
		var details: Dictionary = {"what": what, "name": name, "node": node, "stage": "F"}
		if not instance_path.is_empty():
			details["instance_path"] = instance_path
			details["instance_of"] = instance_of
		issues.append(ModuleIssue.error(code, _file, "$", message, details))

	static func _clean(p: String) -> String:
		if p == ".":
			return "."
		return p.trim_prefix("./")

	static func _join(prefix: String, p: String) -> String:
		if prefix.is_empty():
			return p
		if p == ".":
			return prefix
		return prefix + "/" + p

	## 한 PackedScene. prefix = 바깥 씬에서 본 이 씬 루트의 경로("" = 맨 바깥), depth = 인스턴스 깊이
	func visit_scene(ps: PackedScene, prefix: String, depth: int, visiting: Dictionary) -> void:
		var st: SceneState = ps.get_state()
		var inst_path: String = prefix
		var inst_of: String = ps.resource_path if not prefix.is_empty() else ""
		for i: int in range(st.get_node_count()):
			var local: String = _clean(String(st.get_node_path(i)))
			var shown: String = _join(prefix, local)
			var ty: String = String(st.get_node_type(i))
			var node_depth: int = 0 if local == "." else local.split("/", false).size()
			var inst: PackedScene = st.get_node_instance(i)
			if prefix.is_empty():
				node_names.append(String(st.get_node_name(i)))
				node_paths.append(local)
				node_types.append(ty)
			if inst == null and ty != "" and not _nodes.has(ty):
				_add(&"SECURITY_SCENE_FORBIDDEN_TYPE", "node", ty, shown, inst_path, inst_of, "type \"%s\" is not allowed in module scenes" % ty)
			if ty == "AnimationPlayer" and node_depth == 0 and not _ap_root_ok and prefix.is_empty():
				_add(&"SECURITY_SCENE_PATH_ESCAPE", "animation_player_root", ty, shown, inst_path, inst_of,
						"an AnimationPlayer scene root targets nodes outside the scene")
			if not st.get_node_groups(i).is_empty():
				_add(&"SECURITY_SCENE_FORBIDDEN_PROPERTY", "node header", "groups", shown, inst_path, inst_of, "node groups are not allowed")
			if st.is_node_instance_placeholder(i):
				_add(&"SECURITY_SCENE_FORBIDDEN_PROPERTY", "node header", "instance_placeholder", shown, inst_path, inst_of,
						"instance placeholders are not allowed")
			for j: int in range(st.get_node_property_count(i)):
				var pname: String = String(st.get_node_property_name(i, j))
				var v: Variant = st.get_node_property_value(i, j)
				_visit_property(pname, v, ty, node_depth, shown, inst_path, inst_of)
			if inst != null:
				var target: String = inst.resource_path
				if not _probe._inside(target, _module_root):
					_add(&"SECURITY_SCENE_EXTERNAL_DEPENDENCY", "instance", target, shown, shown, target,
							"scene depends on \"%s\" outside the module (instance)" % target)
				elif depth + 1 > GodotModuleProbe.MAX_INSTANCE_DEPTH:
					_add(&"SECURITY_SCENE_FORBIDDEN_PROPERTY", "instance depth", target, shown, shown, target,
							"instance depth is larger than %d" % GodotModuleProbe.MAX_INSTANCE_DEPTH)
				elif not visiting.has(target):
					visiting[target] = true
					visit_scene(inst, shown, depth + 1, visiting)
					visiting.erase(target)
		for c: int in range(st.get_connection_count()):
			_add(&"SECURITY_SCENE_CONNECTION", "connection", String(st.get_connection_signal(c)),
					_join(prefix, _clean(String(st.get_connection_source(c)))), inst_path, inst_of,
					"signal connection %s -> %s is not allowed" % [st.get_connection_signal(c), st.get_connection_method(c)])

	func _visit_property(pname: String, v: Variant, owner_type: String, node_depth: int, node: String, inst_path: String,
			inst_of: String) -> void:
		var leaf: String = pname.get_slice("/", pname.get_slice_count("/") - 1)
		if leaf == "script":
			if v != null:
				has_script = true
				var sp: String = (v as Resource).resource_path if v is Resource else ""
				script_paths.append(sp)
				_add(&"SECURITY_SCENE_HAS_SCRIPT", "script property", sp, node, inst_path, inst_of, "references a script")
			return
		if _forbidden_props.has(leaf) and not _empty(v):
			_add(&"SECURITY_SCENE_EXPRESSION", "expression", leaf, node, inst_path, inst_of, "property \"%s\" holds an expression" % leaf)
		if owner_type == "AnimationPlayer" and pname == "root_node" and not _ap_root_node_ok:
			_add(&"SECURITY_SCENE_PATH_ESCAPE", "root_node", pname, node, inst_path, inst_of, "AnimationPlayer root_node must stay default")
			return
		if owner_type == "BoneAttachment3D" and (pname == "use_external_skeleton" or pname == "external_skeleton"):
			_add(&"SECURITY_SCENE_FORBIDDEN_PROPERTY", "property", pname, node, inst_path, inst_of, "\"%s\" must stay default" % pname)
			return
		_visit_value(v, node_depth, node, inst_path, inst_of, 0)

	static func _empty(v: Variant) -> bool:
		if v == null:
			return true
		match typeof(v):
			TYPE_STRING, TYPE_STRING_NAME:
				return String(v).is_empty()
			TYPE_NODE_PATH:
				return (v as NodePath).is_empty()
		return false

	func _visit_value(v: Variant, node_depth: int, node: String, inst_path: String, inst_of: String, guard: int) -> void:
		if guard > 64:
			return
		match typeof(v):
			TYPE_NODE_PATH:
				_check_node_path(String(v as NodePath), node_depth, node, inst_path, inst_of, false)
			TYPE_ARRAY:
				for item: Variant in (v as Array):
					_visit_value(item, node_depth, node, inst_path, inst_of, guard + 1)
			TYPE_DICTIONARY:
				for k: Variant in (v as Dictionary):
					_visit_value(k, node_depth, node, inst_path, inst_of, guard + 1)
					_visit_value((v as Dictionary)[k], node_depth, node, inst_path, inst_of, guard + 1)
			TYPE_OBJECT:
				if v is Resource:
					visit_resource(v as Resource, inst_path, inst_of)
				elif v != null:
					_add(&"SECURITY_SCENE_FORBIDDEN_TYPE", "value", (v as Object).get_class(), node, inst_path, inst_of,
							"object values are not allowed")

	## 리소스(내장·외부): 타입 허용 목록 · script · 식 속성 · Animation 트랙 · 하위 리소스
	func visit_resource(r: Resource, inst_path: String, inst_of: String) -> void:
		var key: int = r.get_instance_id()
		if _seen_res.has(key):
			return
		_seen_res[key] = true
		var cls: String = r.get_class()
		var rp: String = r.resource_path
		var embedded: bool = rp.is_empty() or rp.contains("::")
		if r is PackedScene:
			if embedded:
				_add(&"SECURITY_SCENE_FORBIDDEN_TYPE", "sub_resource", "PackedScene", "", inst_path, inst_of,
						"type \"PackedScene\" is not allowed in module scenes")
			return
		if r is Script:
			has_script = true
			script_paths.append(rp)
			_add(&"SECURITY_SCENE_HAS_SCRIPT", "resource", rp, "", inst_path, inst_of, "references a script")
			return
		if not _resources.has(cls) and not _resource_family_ok(r):
			_add(&"SECURITY_SCENE_FORBIDDEN_TYPE", "sub_resource" if embedded else "ext_resource", cls, "", inst_path, inst_of,
					"type \"%s\" is not allowed in module scenes" % cls)
		if not embedded and not rp.is_empty() and not _probe._inside(rp, _module_root):
			return   # 모듈 밖 외부 리소스의 속은 보지 않는다(B 단계 EXTERNAL_DEPENDENCY)
		if r is Animation:
			_visit_animation(r as Animation, inst_path, inst_of)
		for p: Dictionary in r.get_property_list():
			if int(p["usage"]) & PROPERTY_USAGE_STORAGE == 0:
				continue
			var pname: String = String(p["name"])
			if pname.begins_with("tracks/") or pname == "resource_path":
				continue
			var v: Variant = r.get(pname)
			var leaf: String = pname.get_slice("/", pname.get_slice_count("/") - 1)
			if leaf == "script":
				if v != null:
					has_script = true
					_add(&"SECURITY_SCENE_HAS_SCRIPT", "script property", cls, "", inst_path, inst_of, "references a script")
				continue
			if _forbidden_props.has(leaf) and not _empty(v):
				_add(&"SECURITY_SCENE_EXPRESSION", "expression", leaf, "", inst_path, inst_of, "property \"%s\" holds an expression" % leaf)
			if v is Resource or typeof(v) == TYPE_ARRAY or typeof(v) == TYPE_DICTIONARY:
				_visit_value(v, -1, "", inst_path, inst_of, 0)
			elif typeof(v) == TYPE_NODE_PATH:
				_check_node_path(String(v as NodePath), -1, "", inst_path, inst_of, false)

	## 텍스트 형식 ext_resource 이름(Texture2D)으로만 허용된 계열 — 가져온 텍스처의 실제 클래스
	func _resource_family_ok(r: Resource) -> bool:
		return _resources.has("Texture2D") and r is Texture2D and not (r is ViewportTexture)

	func _visit_animation(a: Animation, inst_path: String, inst_of: String) -> void:
		for t: int in range(a.get_track_count()):
			var tt: int = a.track_get_type(t)
			var tname: String = GodotModuleProbe.TRACK_TYPE_NAMES[tt] if tt >= 0 and tt < GodotModuleProbe.TRACK_TYPE_NAMES.size() \
					else "unknown"
			var p: String = String(a.track_get_path(t))
			if tname == "method":
				_add(&"SECURITY_SCENE_METHOD_TRACK", "track", tname, "", inst_path, inst_of, "animation has a method track")
			elif not _track_types.has(tname):
				_add(&"SECURITY_SCENE_FORBIDDEN_PROPERTY", "track type", tname, "", inst_path, inst_of, "track type \"%s\" is not allowed" % tname)
			_check_node_path(p, -1, "", inst_path, inst_of, true)
			if tname == "value" or tname == "bezier":
				var parts: PackedStringArray = p.split(":")
				if parts.size() < 2:
					_add(&"SECURITY_SCENE_FORBIDDEN_PROPERTY", "track property", p, "", inst_path, inst_of, "value track without a property")
				elif not _track_props.has(parts[parts.size() - 1]):
					_add(&"SECURITY_SCENE_FORBIDDEN_PROPERTY", "track property", parts[parts.size() - 1], "", inst_path, inst_of,
							"track property \"%s\" is not allowed" % parts[parts.size() - 1])

	## 경로 규칙(§3.6.2a) — SceneTextScanner._check_node_path와 같다
	func _check_node_path(p: String, depth: int, node: String, inst_path: String, inst_of: String, is_track: bool) -> void:
		if p.is_empty():
			return
		var node_part: String = p.get_slice(":", 0)
		if node_part.begins_with("/"):
			_add(&"SECURITY_SCENE_PATH_ESCAPE", "node path", p, node, inst_path, inst_of, "node path \"%s\" leaves the scene" % p)
			return
		if node_part.begins_with("%"):
			return
		var level: int = depth
		for seg: String in node_part.split("/", false):
			if seg == "..":
				if is_track or depth < 0:
					_add(&"SECURITY_SCENE_PATH_ESCAPE", "node path", p, node, inst_path, inst_of, "node path \"%s\" leaves the scene" % p)
					return
				level -= 1
				if level < 0:
					_add(&"SECURITY_SCENE_PATH_ESCAPE", "node path", p, node, inst_path, inst_of, "node path \"%s\" leaves the scene" % p)
					return
			elif seg != ".":
				level += 1
