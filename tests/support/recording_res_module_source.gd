class_name RecordingResModuleSource
extends ResModuleSource
## [테스트 도우미 — tests/support 전용, P5-I 원형 재실행] **실제 파일 출처(제품 ResModuleSource 그대로) + 호출 기록 + 모듈 폴더 감추기**.
## MT-006(`module_filter` — 다른 모듈 폴더 읽기 0)·MT-007(실제 4모듈 중 하나씩 뺀 4구성)의 원형 입력: 실제 `res://modules`를 읽되
##   · `hidden`(폴더 이름)은 list_module_dirs에서 빠진다 — "그 모듈 폴더가 없는 설치"(디렉터리를 지우지 않고 같은 출처 하나로 4구성을 만든다).
##     감춘 폴더 안 경로는 읽기·확인 모두 "없음"(read_text not_found · *_exists false · list_files [] · inspect_scene ok=false)으로 답한다
##     (부르면 기록에 남는다 — 시험이 0을 단언한다).
##   · 모든 경로 호출(read_text · raw_file_exists · resource_exists · list_files · inspect_scene)을 `calls`에 [메서드, 경로] 차례로 남긴다.
## 읽기 내용·판정은 부모(제품) 그대로 — 대역이 아니라 기록기다(TEST_PLAN §1.4 (나) 시험 조립 도우미).

var hidden: PackedStringArray = PackedStringArray()
## [메서드 이름, 경로] 차례
var calls: Array[PackedStringArray] = []


func _init(root: String = "res://modules", source_id: StringName = &"builtin", trust_level: StringName = &"builtin",
		p_hidden: PackedStringArray = PackedStringArray()) -> void:
	super(root, source_id, trust_level)
	hidden = p_hidden


func list_module_dirs() -> PackedStringArray:
	var out := PackedStringArray()
	for d: String in super.list_module_dirs():
		if not hidden.has(d.trim_suffix("/").get_file()):
			out.append(d)
	return out


func read_text(path: String, max_bytes: int) -> TextReadResult:
	_log("read_text", path)
	if _is_hidden(path):
		var r := TextReadResult.new()
		r.status = &"not_found"
		return r
	return super.read_text(path, max_bytes)


func raw_file_exists(path: String) -> bool:
	_log("raw_file_exists", path)
	return not _is_hidden(path) and super.raw_file_exists(path)


func resource_exists(path: String) -> bool:
	_log("resource_exists", path)
	return not _is_hidden(path) and super.resource_exists(path)


func list_files(dir: String, extensions: PackedStringArray, recursive: bool) -> PackedStringArray:
	_log("list_files", dir)
	if _is_hidden(dir.trim_suffix("/") + "/x"):
		return PackedStringArray()
	return super.list_files(dir, extensions, recursive)


func inspect_scene(path: String) -> SceneInspection:
	_log("inspect_scene", path)
	if _is_hidden(path):
		var s := SceneInspection.new()
		s.ok = false
		return s
	return super.inspect_scene(path)


## 그 모듈 폴더(이름) 아래 경로 호출 수 — methods가 비면 모든 메서드
func calls_under(module_dir: String, methods: PackedStringArray = PackedStringArray()) -> int:
	var prefix: String = get_root().path_join(module_dir) + "/"
	var n: int = 0
	for c: PackedStringArray in calls:
		if c[1].begins_with(prefix) and (methods.is_empty() or methods.has(c[0])):
			n += 1
	return n


## 루트 아래 모듈 폴더 이름(감춘 것 포함 — 실제 디스크) 정렬
func all_dir_names() -> PackedStringArray:
	var out := PackedStringArray()
	for d: String in super.list_module_dirs():
		out.append(d.trim_suffix("/").get_file())
	out.sort()
	return out


func _is_hidden(path: String) -> bool:
	var base: String = get_root().trim_suffix("/") + "/"
	if not path.begins_with(base):
		return false
	return hidden.has(path.substr(base.length()).get_slice("/", 0))


func _log(method: String, path: String) -> void:
	calls.append(PackedStringArray([method, path]))
