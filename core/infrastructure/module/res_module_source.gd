class_name ResModuleSource
extends ModuleSourcePort
## builtin 모듈 출처 `res://modules`(ARCHITECTURE §5.5·§3.3, MODULE_SYSTEM §1.1). 나열은 내보낸 빌드 = ResourceLoader.list_directory()
## (원래 이름 — A1 실측) · 원본 트리 = 원시 나열(숨김·옆 파일 포함 — P4-FS RA-01, list_files 머리), 원시 파일은 FileAccess,
## 가져오기 자산 존재는 ResourceLoader.exists()(로드 없음).
## 루트 밖 경로는 읽지도 확인하지도 않는다(경로 탈출 방지). 계층 검사 R-11 예외 등록 파일(§2.4 exceptions — RM-8).
## 테스트는 같은 클래스로 고정 견본 루트를 읽는다(§4.5: `ResModuleSource("res://tests/fixtures/modules")`) —
## source_id·trust_level 인수는 그 용도(external 출처 흉내 — MODULE_SYSTEM §12.2 external_root)의 P1-D 보충(N-D12).

const MAX_LIST_DEPTH: int = 32
const _BOM_0: int = 0xEF
const _BOM_1: int = 0xBB
const _BOM_2: int = 0xBF

var _root: String
var _source_id: StringName
var _trust_level: StringName


func _init(root: String = "res://modules", source_id: StringName = &"builtin", trust_level: StringName = &"builtin") -> void:
	_root = root.trim_suffix("/")
	_source_id = source_id
	_trust_level = trust_level


## ModuleSourcePort.get_root()(ARCHITECTURE §5.5 v0.9.1) — 끝 "/" 없이(DATA_MODEL §13 `sources[].root` 예 "res://modules")
func get_root() -> String:
	return _root


func get_source_id() -> StringName:
	return _source_id


func get_trust_level() -> StringName:
	return _trust_level


## 루트 바로 아래 디렉터리(숨김 제외), 이름순. 루트가 없으면 [](모듈 0개 — 정상, MODULE_SYSTEM §1.2)
func list_module_dirs() -> PackedStringArray:
	var out := PackedStringArray()
	for entry: String in ResourceLoader.list_directory(_root):
		if not entry.ends_with("/"):
			continue
		var name_only: String = entry.trim_suffix("/")
		if name_only.is_empty() or name_only.begins_with("."):
			continue
		out.append(_root.path_join(name_only))
	out.sort()
	return out


## max_bytes를 넘으면 읽지 않는다(too_large — 파싱 전 크기 확인, MODULE_SYSTEM §3.5.2 ①).
## UTF-8 BOM은 글자 U+FEFF로 남긴다 — Godot의 UTF-8 해석은 BOM을 조용히 지우므로(P1-D 실측) 검증기가 JSON_BOM을 낼 수 있게.
func read_text(path: String, max_bytes: int) -> TextReadResult:
	var r := TextReadResult.new()
	if not _inside(path) or not FileAccess.file_exists(path):
		r.status = &"not_found"
		return r
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		r.status = &"io_error"
		return r
	var size: int = f.get_length()
	if max_bytes >= 0 and size > max_bytes:
		f.close()
		r.status = &"too_large"
		return r
	var bytes: PackedByteArray = f.get_buffer(size)
	f.close()
	var has_bom: bool = bytes.size() >= 3 and bytes[0] == _BOM_0 and bytes[1] == _BOM_1 and bytes[2] == _BOM_2
	var body: PackedByteArray = bytes.slice(3) if has_bom else bytes
	r.text = (String.chr(0xFEFF) if has_bom else "") + body.get_string_from_utf8()
	r.status = &"ok"
	return r


func raw_file_exists(path: String) -> bool:
	return _inside(path) and FileAccess.file_exists(path)


func resource_exists(path: String) -> bool:
	return _inside(path) and ResourceLoader.exists(path)


## dir 아래 파일(디렉터리 제외), extensions가 비면 전부("json" 또는 ".json" 꼴 모두 받는다). 이름순.
## (P4-FS — RA-01·RA-09, Queen D-086) **숨김(점으로 시작) 파일·폴더도 준다** — 건너뛰면 검증기 G0가 보지 못한 파일을 엔진이 로드할 수 있다
## (`<p>.remap` → 숨김 payload). 나열 방법은 실행 종류로 가른다:
##   · 원본 트리(편집기·CI·개발 실행 — res://project.godot 있음): **원시 나열**(DirAccess, 숨김 포함 — `.remap`·`.import`·`.uid` 옆 파일을
##     있는 그대로). ResourceLoader.list_directory 는 `.remap` 을 원래 이름에 합쳐 옆 파일을 감춘다(R-α 실측) — 원본 트리에서 `.remap` 은 우회다.
##   · 내보낸 빌드(PCK — project.godot 없음, project.binary 만): ResourceLoader.list_directory(원래 이름 — 내보내기가 만든 `.remap`·`.gdc`·`.import`
##     를 합쳐 준다, A1 실측)
func list_files(dir: String, extensions: PackedStringArray, recursive: bool) -> PackedStringArray:
	var out := PackedStringArray()
	var base: String = dir.trim_suffix("/")
	if not _inside(base.path_join("x")):
		return out
	var exts := PackedStringArray()
	for e: String in extensions:
		exts.append(e.trim_prefix(".").to_lower())
	if is_source_tree():
		raw_collect(base, exts, recursive, out, 0)
	else:
		_collect(base, exts, recursive, out, 0)
	out.sort()
	return out


## 원본 트리 실행인가(res://project.godot 가 있다). 내보낸 빌드(PCK)에는 project.godot 가 없고 project.binary 만 있다(P4-FS 실측 —
## `--export-pack` 목록). OS.has_feature 는 계층 규칙상 platform 폴더 밖에서 쓰지 않는다.
static func is_source_tree() -> bool:
	return FileAccess.file_exists("res://project.godot")


## 원시 나열(DirAccess — 숨김 포함, 옆 파일 그대로). 폴더 깊이 32 상한(링크 고리 방지). RawDirModuleSource(CLI --source raw)도 같은 것을 쓴다
static func raw_collect(dir: String, exts: PackedStringArray, recursive: bool, out: PackedStringArray, depth: int) -> void:
	if depth > MAX_LIST_DEPTH:
		return
	var da: DirAccess = DirAccess.open(dir)
	if da == null:
		return
	da.include_hidden = true
	da.include_navigational = false
	for f: String in da.get_files():
		if f == ModuleRemapRules.IGNORED_OS_FILE:
			continue   # 정확히 `.DS_Store` 파일만 조용히 건너뜀(Queen D-088) — 그 밖 숨김 이름은 그대로 준다(검증기 G0가 거부)
		if exts.is_empty() or exts.has(f.get_extension().to_lower()):
			out.append(dir.path_join(f))
	if recursive:
		for d: String in da.get_directories():
			raw_collect(dir.path_join(d), exts, recursive, out, depth + 1)


## (Core 0.2.2 — RA-08) 심볼릭 링크(파일·폴더) 경로 — 원본 트리만(DirAccess.is_link — 링크 폴더 안으로는 내려가지 않는다). 내보낸 빌드(PCK)에는
## 링크가 없다(빈 목록). 루트 밖 dir = 빈 목록
func list_links(dir: String) -> PackedStringArray:
	var out := PackedStringArray()
	var base: String = dir.trim_suffix("/")
	if not _inside(base.path_join("x")) or not is_source_tree():
		return out
	raw_links(base, out, 0)
	out.sort()
	return out


## 원시 링크 나열(숨김 포함 — raw_collect와 같은 깊이 상한). RawDirModuleSource(CLI --source raw)도 같은 것을 쓴다
static func raw_links(dir: String, out: PackedStringArray, depth: int) -> void:
	if depth > MAX_LIST_DEPTH:
		return
	var da: DirAccess = DirAccess.open(dir)
	if da == null:
		return
	da.include_hidden = true
	da.include_navigational = false
	for f: String in da.get_files():
		if da.is_link(f):
			out.append(dir.path_join(f))
	for d: String in da.get_directories():
		if da.is_link(d):
			out.append(dir.path_join(d))
		else:
			raw_links(dir.path_join(d), out, depth + 1)


func _collect(dir: String, exts: PackedStringArray, recursive: bool, out: PackedStringArray, depth: int) -> void:
	if depth > MAX_LIST_DEPTH:
		return
	for entry: String in ResourceLoader.list_directory(dir):
		if entry.ends_with("/"):
			if recursive:
				_collect(dir.path_join(entry.trim_suffix("/")), exts, recursive, out, depth + 1)
			continue
		if entry == ModuleRemapRules.IGNORED_OS_FILE:
			continue   # D-088
		if exts.is_empty() or exts.has(entry.get_extension().to_lower()):
			out.append(dir.path_join(entry))


## 모듈 씬이 의존해도 되는 공개 Core 경로(asset_keys `module_scene_dependency: true` — DATA_MODEL §1.6). 조립·CLI가 넣는다(P4-K)
func set_public_scene_dependencies(paths: PackedStringArray) -> void:
	_public_scene_deps = paths


var _public_scene_deps: PackedStringArray = PackedStringArray()
## 씬 규칙(B* 텍스트 검사용). null 이면 텍스트 규칙 판정을 하지 않는다(rule_issues에 B 단계만)
var _script_rules: ModuleScriptRules = null


## inspect_scene의 B* 텍스트 검사에 쓸 규칙(module_script_rules.json — 조립·CLI가 넣는다, P4-K)
func set_script_rules(rules: ModuleScriptRules) -> void:
	_script_rules = rules


## 씬 검사 — **로드 없음**(MODULE_SYSTEM §3.6.2 ①·②, P4-K). 부팅·CLI 공통.
##   B  : ResourceLoader.get_dependencies()(로드 없음) — uid를 먼저 풀어 실제 대상으로 판정(E-14): uid가 path와 다르거나 풀 수 없음·
##        path 칸 uid 한 조각 = SECURITY_SCENE_UID_MISMATCH · 대상이 스크립트 = SECURITY_SCENE_HAS_SCRIPT · 모듈 밖(공개 Core 경로 아님) =
##        SECURITY_SCENE_EXTERNAL_DEPENDENCY · 대상 없음 = REF_SCENE_DEPENDENCY_MISSING · external 출처의 바이너리 =
##        SECURITY_EXTERNAL_BINARY_RESOURCE(U-MS-20 — builtin 바이너리는 여기서 판정하지 않는다: FULL probe_scene이 유일한 규칙 검사)
##   B* : 텍스트(.tscn·.tres)면 SceneTextScanner(set_script_rules가 있을 때) — details.stage = "B*"(릴리스 builtin 부팅은 검증기가 건너뛴다)
## 결과 rule_issues(ModuleIssue, file = 모듈 루트 기준) · dependency_refs({uid, path, resolved}) · dependencies(실제 대상) ·
## node_names·node_paths·node_types(텍스트에서) · has_script·script_paths. ok = 파일이 있고 읽혔다(문제가 있어도 true — 판정은 rule_issues)
func inspect_scene(path: String) -> SceneInspection:
	var s := SceneInspection.new()
	if not _inside(path) or not (FileAccess.file_exists(path) or ResourceLoader.exists(path)):
		s.error = BokoError.make(&"REF_FILE_NOT_FOUND", "scene not found", "", {"path": path})
		return s
	var module_root: String = _module_root_of(path)
	var rel: String = path.substr(module_root.length() + 1) if path.begins_with(module_root + "/") else path
	var ext: String = path.get_extension().to_lower()
	s.ok = true
	if (ext == "scn" or ext == "res") and _trust_level != &"builtin":
		s.rule_issues.append(ModuleIssue.error(&"SECURITY_EXTERNAL_BINARY_RESOURCE", rel, "$",
				"binary resources are not allowed in external modules: %s" % rel, {"stage": "B"}))
		return s   # 바이너리는 읽지도 의존을 풀지도 않는다
	for dep: String in ResourceLoader.get_dependencies(path):
		_judge_dependency(s, dep, path, module_root, rel)
	if ext == "tscn" or ext == "tres":
		var text: String = FileAccess.get_file_as_string(path)
		var nodes: Dictionary = SceneTextScanner.read_nodes(text)
		s.node_names = nodes["names"]
		s.node_paths = nodes["paths"]
		s.node_types = nodes["types"]
		if _script_rules != null:
			for si: SchemaIssue in SceneTextScanner.scan(rel, text, _script_rules):
				var mi := ModuleIssue.error(si.code, rel, "$", si.message, si.details)
				mi.line = si.line
				if si.code == &"SECURITY_SCENE_HAS_SCRIPT":
					s.has_script = true
				s.rule_issues.append(mi)
	return s


func _judge_dependency(s: SceneInspection, dep: String, from_path: String, module_root: String, rel: String) -> void:
	var parts: PackedStringArray = dep.split("::")
	var uid_text: String = ""
	var p: String = ""
	var one_piece: bool = false
	if parts.size() >= 3:
		uid_text = parts[0]
		p = parts[parts.size() - 1]
	elif dep.begins_with("uid://"):
		uid_text = dep
		one_piece = true
	else:
		p = dep
	if not p.is_empty() and not p.begins_with("res://") and not p.begins_with("user://"):
		p = from_path.get_base_dir().path_join(p).simplify_path()
	var resolved: String = ""
	var uid_ok: bool = false
	if not uid_text.is_empty() and uid_text.begins_with("uid://"):
		var id: int = ResourceUID.text_to_id(uid_text)
		if id != ResourceUID.INVALID_ID and ResourceUID.has_id(id):
			resolved = ResourceUID.get_id_path(id)
			uid_ok = true
	# 사실 값(검증기 판정 입력 — D-082): path 칸에 uid를 적은 한 조각 꼴은 path = 그 글자, uid = ""(uid 칸이 없다)
	s.dependency_refs.append({"uid": "" if one_piece else uid_text, "path": uid_text if one_piece else p, "resolved": resolved})
	var target: String = resolved if uid_ok else p
	if not uid_text.is_empty():
		if one_piece:
			s.rule_issues.append(ModuleIssue.error(&"SECURITY_SCENE_UID_MISMATCH", rel, "$",
					"%s: ext_resource \"%s\" has uid %s that %s" % [rel, dep, uid_text,
					"points to \"%s\"" % resolved if uid_ok else "cannot be resolved"],
					{"uid": uid_text, "path": dep, "how": "points to \"%s\"" % resolved if uid_ok else "cannot be resolved",
					"form": "path uid", "stage": "B"}))
			if not uid_ok:
				target = uid_text
		elif not uid_ok:
			s.rule_issues.append(ModuleIssue.error(&"SECURITY_SCENE_UID_MISMATCH", rel, "$",
					"%s: ext_resource \"%s\" has uid %s that cannot be resolved" % [rel, p, uid_text],
					{"uid": uid_text, "path": p, "how": "cannot be resolved", "stage": "B"}))
		elif resolved != p or _trust_level != &"builtin":
			# external 출처의 uid는 게임 uid 표에 있을 수 없다 — 풀리면 Core 파일을 가리키는 것(§3.6.2 ⑥)
			s.rule_issues.append(ModuleIssue.error(&"SECURITY_SCENE_UID_MISMATCH", rel, "$",
					"%s: ext_resource \"%s\" has uid %s that points to \"%s\"" % [rel, p, uid_text, resolved],
					{"uid": uid_text, "path": p, "how": "points to \"%s\"" % resolved, "resolved": resolved, "stage": "B"}))
	if target.is_empty():
		return
	s.dependencies.append(target)
	var t_ext: String = target.get_extension().to_lower()
	if t_ext == "gd" or t_ext == "gdc" or t_ext == "cs":
		s.has_script = true
		s.script_paths.append(target)
		s.rule_issues.append(ModuleIssue.error(&"SECURITY_SCENE_HAS_SCRIPT", rel, "$", "%s references a script (%s)" % [rel, target],
				{"how": "dependency", "dep": target, "stage": "B"}))
	if not target.begins_with(module_root + "/") and not _public_scene_deps.has(target):
		s.rule_issues.append(ModuleIssue.error(&"SECURITY_SCENE_EXTERNAL_DEPENDENCY", rel, "$",
				"%s depends on \"%s\" outside the module" % [rel, target], {"dep": target, "stage": "B"}))
	elif not ResourceLoader.exists(target) and not FileAccess.file_exists(target):
		s.rule_issues.append(ModuleIssue.error(&"REF_SCENE_DEPENDENCY_MISSING", rel, "$",
				"%s depends on missing \"%s\"" % [rel, target], {"dep": target, "stage": "B"}))


## 모듈 루트 = 이 출처 루트 바로 아래 폴더(MODULE_SYSTEM §1.1)
func _module_root_of(path: String) -> String:
	var tail: String = path.substr(_root.length() + 1)
	var first: String = tail.get_slice("/", 0)
	return _root.path_join(first)


## 경로가 이 출처의 루트 안인가(`..` 마디 금지)
func _inside(path: String) -> bool:
	if not path.begins_with(_root + "/"):
		return false
	for seg: String in path.substr(_root.length() + 1).split("/", true):
		if seg == ".." or seg == ".":
			return false
	return true
