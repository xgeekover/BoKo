class_name FakeAssetLoader
extends AssetLoaderPort
## [테스트 대역 — tests/support 전용, ARCHITECTURE §4.5] AssetLoaderPort 가짜: 즉시 성공·실패 주입. 디스크를 읽지 않는다 —
## 경로마다 빈 Resource를 하나 만들어 같은 경로엔 같은 인스턴스를 돌려준다(RM-1 흉내). request_async 결과는 다음 poll()에서(RM-3).

var fail_paths: Dictionary = {}       # path → true: load_now = null, request_async = ok false
var asset_keys: Dictionary = {}       # "core.<kind>.<name>" → res:// 경로
var calls: PackedStringArray = PackedStringArray()   # "resolve:<ref>" · "load_now:<path>@<scope>" · "request:<path>@<scope>" · "release:<scope>"
var _loaded: Dictionary = {}          # path → Resource
var _scopes: Dictionary = {}          # scope → {path: true}
var _counts: Dictionary = {}
var _outbox: Array[Array] = []
var _next_id: int = 1


func resolve(ref: String, module_root: String) -> String:
	calls.append("resolve:" + ref)
	if ref.begins_with("core."):
		return asset_keys.get(ref, "")
	if ref.is_empty() or module_root.is_empty() or ref.begins_with("/") or ref.contains(".."):
		return ""
	return module_root.trim_suffix("/").path_join(ref)


func load_now(path: String, scope: StringName) -> Resource:
	calls.append("load_now:%s@%s" % [path, scope])
	if fail_paths.has(path):
		return null
	return _get_or_make(path, scope)


func request_async(path: String, scope: StringName) -> int:
	calls.append("request:%s@%s" % [path, scope])
	var id: int = _next_id
	_next_id += 1
	var ok: bool = not fail_paths.has(path)
	if ok:
		_get_or_make(path, scope)
	_outbox.append([id, path, ok])
	return id


func poll() -> void:
	var queued: Array[Array] = _outbox.duplicate()
	_outbox.clear()
	for item: Array in queued:
		load_finished.emit(int(item[0]), String(item[1]), bool(item[2]))


func get_loaded(path: String) -> Resource:
	return _loaded.get(path, null)


func release_scope(scope: StringName) -> void:
	calls.append("release:" + String(scope))
	if not _scopes.has(scope):
		return
	var held: Dictionary = _scopes[scope]
	_scopes.erase(scope)
	for p: String in held.keys():
		var still: bool = false
		for s: StringName in _scopes.keys():
			if (_scopes[s] as Dictionary).has(p):
				still = true
		if not still:
			_loaded.erase(p)


func list_scope(scope: StringName) -> PackedStringArray:
	var out := PackedStringArray()
	if _scopes.has(scope):
		for p: String in (_scopes[scope] as Dictionary).keys():
			out.append(p)
	out.sort()
	return out


func get_load_counts() -> Dictionary:
	return _counts.duplicate()


func _get_or_make(path: String, scope: StringName) -> Resource:
	if not _loaded.has(path):
		_loaded[path] = Resource.new()
		_counts[path] = int(_counts.get(path, 0)) + 1
	if not _scopes.has(scope):
		_scopes[scope] = {}
	(_scopes[scope] as Dictionary)[path] = true
	return _loaded[path]
