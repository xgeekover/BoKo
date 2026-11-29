class_name ResModuleSource
extends ModuleSourcePort
## builtin 모듈 출처 `res://modules`(ARCHITECTURE §5.5·§3.3, MODULE_SYSTEM §1.1). 나열은 ResourceLoader.list_directory()
## (내보낸 빌드에서도 원래 이름 — A1 실측), 원시 파일은 FileAccess, 가져오기 자산 존재는 ResourceLoader.exists()(로드 없음).
## 루트 밖 경로는 읽지도 확인하지도 않는다(경로 탈출 방지). 계층 검사 R-11 예외 등록 파일(§2.4 exceptions — RM-8).
## 테스트는 같은 클래스로 고정 견본 루트를 읽는다(§4.5: `ResModuleSource("res://tests/fixtures/modules")`) —
## source_id·trust_level 인수는 그 용도(external 출처 흉내 — MODULE_SYSTEM §12.2 external_root)의 P1-D 보충(N-D12).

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
func list_files(dir: String, extensions: PackedStringArray, recursive: bool) -> PackedStringArray:
	var out := PackedStringArray()
	var base: String = dir.trim_suffix("/")
	if not _inside(base.path_join("x")):
		return out
	var exts := PackedStringArray()
	for e: String in extensions:
		exts.append(e.trim_prefix(".").to_lower())
	_collect(base, exts, recursive, out)
	out.sort()
	return out


func _collect(dir: String, exts: PackedStringArray, recursive: bool, out: PackedStringArray) -> void:
	for entry: String in ResourceLoader.list_directory(dir):
		if entry.ends_with("/"):
			if recursive and not entry.begins_with("."):
				_collect(dir.path_join(entry.trim_suffix("/")), exts, recursive, out)
			continue
		if entry.begins_with("."):
			continue
		if exts.is_empty() or exts.has(entry.get_extension().to_lower()):
			out.append(dir.path_join(entry))


## 씬 검사(의존 목록 + 텍스트 — 로드 없음)는 P4(G10 씬 보안·SceneInspector, MODULE_SYSTEM §3.6.2). P1 부팅 검증은 부르지 않는다.
func inspect_scene(path: String) -> SceneInspection:
	var s := SceneInspection.new()
	s.ok = false
	s.error = BokoError.make(&"not_implemented", "ResModuleSource.inspect_scene is implemented in Phase 4 (scene security)",
			"", {"path": path})
	return s


## 경로가 이 출처의 루트 안인가(`..` 마디 금지)
func _inside(path: String) -> bool:
	if not path.begins_with(_root + "/"):
		return false
	for seg: String in path.substr(_root.length() + 1).split("/", true):
		if seg == ".." or seg == ".":
			return false
	return true
