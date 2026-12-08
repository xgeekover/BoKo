class_name ModuleFixturePatcher
extends RefCounted
## [테스트 조립 도우미 — tests/support 전용, MODULE_SYSTEM §12.2 · TEST_PLAN §1.4 (나)] 견본 모듈 하나(예: base/sky_garden_min)를 읽어
## InMemoryModuleSource에 담고 **패치**를 적용한다 — 오류 표 시험(MODULE_SYSTEM §12.3 A~F군, `tests/fixtures/modules_text/cases/*.json`)이
## 파일을 복사하지 않고 한 곳만 바꾼 모듈을 만든다.
## 패치 하나 = RFC 6902 부분집합 {op: "add" | "remove" | "replace", file: "<모듈 상대 경로>.json", path: "/json/pointer", value?}
##   + {op: "raw_text", file, text}(파일 전체 교체 — 일부러 깨진 JSON·BOM·.gd 텍스트). add의 배열 끝 = "-". 포인터 이스케이프 ~0 ~1.
## 읽는 파일: 원시 텍스트(.json·.gd·.tscn·.tres·.txt) = source.files, 가져오는 자산(.png·.tscn·.tres·.glb·.ogg·.wav·.mp3·.svg·.jpg·.webp)
##   = source.resources 표시(.tscn·.tres는 둘 다). 숨김·.uid·편집기 .import 사본은 건너뛴다(모듈 안 `*.import` 견본은 modules_text가 맡는다).
## P4 단계 1(P4-S 척추) — 시그니처 + 단순 동작. 쓰는 곳: P4-T(A~F군)·P4-M·P4-K.

const TEXT_EXTS: Array[String] = ["json", "gd", "tscn", "tres", "txt"]
const RESOURCE_EXTS: Array[String] = ["png", "jpg", "webp", "svg", "tscn", "tres", "glb", "gltf", "ogg", "wav", "mp3", "scn", "res"]


## base_dir(res:// 실제 폴더)의 파일을 source(없으면 새 InMemoryModuleSource)의 module_dir(기본 = base_dir 이름) 아래에 담는다
static func load_base(base_dir: String, module_dir: String = "", source: InMemoryModuleSource = null) -> InMemoryModuleSource:
	var src: InMemoryModuleSource = source if source != null else InMemoryModuleSource.new()
	var base: String = base_dir.trim_suffix("/")
	var dir_name: String = module_dir if module_dir != "" else base.get_file()
	_copy(base, "", dir_name, src)
	return src


## 패치 차례대로 적용. 하나라도 못 하면 그 자리에서 멈추고 실패(args.index·args.file) — 이미 적용한 것은 남는다(시험이 실패로 본다)
static func apply(source: InMemoryModuleSource, module_dir: String, patches: Array) -> Result:
	for i: int in range(patches.size()):
		if typeof(patches[i]) != TYPE_DICTIONARY:
			return _fail(i, "", "patch must be an object")
		var p: Dictionary = patches[i]
		var op: String = String(p.get("op", ""))
		var file: String = String(p.get("file", ""))
		if file.is_empty():
			return _fail(i, file, "patch needs a file")
		if op == "raw_text":
			source.put_text(module_dir, file, String(p.get("text", "")))
			continue
		if not ["add", "remove", "replace"].has(op):
			return _fail(i, file, "op must be add, remove, replace or raw_text")
		var path: String = source.path_of(module_dir, file)
		if not source.files.has(path):
			return _fail(i, file, "file not in the fixture")
		var doc: Variant = JSON.parse_string(String(source.files[path]))
		if doc == null:
			return _fail(i, file, "file is not JSON (use raw_text)")
		var r: Variant = _patch(doc, _pointer(String(p.get("path", ""))), op, p.get("value", null))
		if r is BokoError:
			return Result.failure(r)
		source.put_json(module_dir, file, _ints(r))
	return Result.success(null)


## load_base + apply. 패치 실패면 push_error 대신 null(시험이 assert로 본다 — DT-12)
static func patched(base_dir: String, patches: Array, module_dir: String = "") -> InMemoryModuleSource:
	var src: InMemoryModuleSource = load_base(base_dir, module_dir)
	var dir_name: String = module_dir if module_dir != "" else base_dir.trim_suffix("/").get_file()
	var r: Result = apply(src, dir_name, patches)
	return src if r.ok else null


static func _copy(base: String, rel: String, dir_name: String, src: InMemoryModuleSource) -> void:
	var here: String = base if rel.is_empty() else base.path_join(rel)
	for f: String in DirAccess.get_files_at(here):
		if f.begins_with(".") or f.ends_with(".uid") or f.ends_with(".import"):
			continue
		var r: String = f if rel.is_empty() else rel.path_join(f)
		var ext: String = f.get_extension().to_lower()
		if TEXT_EXTS.has(ext):
			src.put_text(dir_name, r, FileAccess.get_file_as_string(here.path_join(f)))
		if RESOURCE_EXTS.has(ext):
			src.put_resource(dir_name, r)
	for d: String in DirAccess.get_directories_at(here):
		if not d.begins_with("."):
			_copy(base, d if rel.is_empty() else rel.path_join(d), dir_name, src)


## "/a/b/0" → ["a", "b", "0"]("" = 문서 전체)
static func _pointer(path: String) -> PackedStringArray:
	var out := PackedStringArray()
	if path.is_empty():
		return out
	for seg: String in path.trim_prefix("/").split("/", true):
		out.append(seg.replace("~1", "/").replace("~0", "~"))
	return out


## 문서 사본에 op 적용 → 새 문서 또는 BokoError
static func _patch(doc: Variant, ptr: PackedStringArray, op: String, value: Variant) -> Variant:
	if ptr.is_empty():
		if op == "remove":
			return BokoError.make(&"patch_invalid", "cannot remove the whole document")
		return value
	var root: Variant = doc
	var parent: Variant = root
	for i: int in range(ptr.size() - 1):
		parent = _child(parent, ptr[i])
		if parent == null:
			return BokoError.make(&"patch_invalid", "path not found", "", {"segment": ptr[i]})
	var last: String = ptr[ptr.size() - 1]
	if typeof(parent) == TYPE_DICTIONARY:
		var d: Dictionary = parent
		if op == "add" or op == "replace":
			if op == "replace" and not d.has(last):
				return BokoError.make(&"patch_invalid", "replace target missing", "", {"segment": last})
			d[last] = value
		elif not d.erase(last):
			return BokoError.make(&"patch_invalid", "remove target missing", "", {"segment": last})
		return root
	if typeof(parent) == TYPE_ARRAY:
		var a: Array = parent
		if op == "add" and last == "-":
			a.append(value)
			return root
		if not last.is_valid_int() or int(last) < 0 or int(last) > a.size() - (0 if op == "add" else 1):
			return BokoError.make(&"patch_invalid", "array index out of range", "", {"segment": last})
		var idx: int = int(last)
		if op == "add":
			a.insert(idx, value)
		elif op == "replace":
			a[idx] = value
		else:
			a.remove_at(idx)
		return root
	return BokoError.make(&"patch_invalid", "parent is not a container", "", {"segment": last})


static func _child(v: Variant, seg: String) -> Variant:
	if typeof(v) == TYPE_DICTIONARY:
		return (v as Dictionary).get(seg, null)
	if typeof(v) == TYPE_ARRAY and seg.is_valid_int() and int(seg) >= 0 and int(seg) < (v as Array).size():
		return (v as Array)[int(seg)]
	return null


## JSON.parse_string이 정수를 float로 읽으므로 다시 쓰기 전에 정수 꼴 float를 int로(파일 글자가 "1.0"이 되지 않게)
static func _ints(v: Variant) -> Variant:
	match typeof(v):
		TYPE_FLOAT:
			var f: float = v
			return int(f) if f == floor(f) and absf(f) < 9007199254740992.0 else f
		TYPE_DICTIONARY:
			var out: Dictionary = {}
			for k: Variant in (v as Dictionary).keys():
				out[k] = _ints((v as Dictionary)[k])
			return out
		TYPE_ARRAY:
			var arr: Array = []
			for item: Variant in (v as Array):
				arr.append(_ints(item))
			return arr
	return v


static func _fail(index: int, file: String, message: String) -> Result:
	return Result.failure(BokoError.make(&"patch_invalid", message, "", {"index": index, "file": file}))
