class_name ResourceManager
extends AssetLoaderPort
## 범위(scope)별 캐시 + 스레드 로딩 — AssetLoaderPort 구현(ARCHITECTURE §5.9·§5.14.6, 수명 규칙 RM-1~RM-8 · §7.3 · ADR-0024).
## 공개 메서드는 포트가 전부다 — 호출자는 포트 타입으로만 본다.
##   RM-1 같은 경로 = 같은 Resource 인스턴스. 범위마다 "쥠"만 더하고, 어느 범위도 쥐지 않은 경로만 참조를 놓는다.
##   RM-2 범위 = core · world:<module_id> · stage. 그 밖 = 거부 + WARN. release_scope(core)는 무시 + WARN(앱 종료 = 객체 해제)
##   RM-3 request_async 결과는 호출 안이 아니라 다음 poll()에서(이미 캐시에 있어도). 같은 경로 동시 요청은 디스크 로드 하나로 합친다
##   RM-4 스레드 로딩 = load_threaded_request(path, "", false) + poll의 get_status/get. 실패 = ok false + WARN(&"scene")
##   RM-5 resolve: core.<kind>.<name> 자산 키 → asset_keys 표 / 그 밖 = 모듈 상대 AssetRef(탈출·절대·다른 모듈 = "")
##   RM-6 Resource만 쥔다 — 씬 인스턴스(Node)를 만들거나 쥐지 않는다 · RM-7 poll()은 노드를 만들지 않는다
##   RM-8 이 파일은 계층 검사 R-11(변수 경로 load) 예외 등록 파일이다(§2.4 exceptions)
## instrument = true(디버그·벤치·test 프로필)일 때만 list_scope()·get_load_counts()가 값을 채운다.

var _asset_keys: AssetKeyTable
var _logger: BokoLog
var _instrument: bool
var _cache: Dictionary = {}        # path → Resource
var _holders: Dictionary = {}      # path → {scope: true}
var _scopes: Dictionary = {}       # scope → {path: true}
var _load_counts: Dictionary = {}  # path → int (실제 디스크 로드 횟수)
var _pending: Dictionary = {}      # path → {"ids": Array[int], "scopes": {scope: true}}
var _outbox: Array[Array] = []     # [request_id, path, ok] — 다음 poll()에서 보낸다
var _next_id: int = 1


func _init(asset_keys: AssetKeyTable, logger: BokoLog, instrument: bool) -> void:
	_asset_keys = asset_keys
	_logger = logger
	_instrument = instrument


## RM-5. 해석할 수 없으면 "".
func resolve(ref: String, module_root: String) -> String:
	if ref.is_empty():
		return ""
	if AssetKeyTable.is_asset_key(ref):
		if _asset_keys == null:
			return ""
		return _asset_keys.get_source(ref)
	if module_root.is_empty() or not _is_module_relative(ref):
		return ""
	return module_root.trim_suffix("/").path_join(ref)


func load_now(path: String, scope: StringName) -> Resource:
	if not _valid_scope(scope):
		_warn("load_now: unknown scope rejected", {"path": path, "scope": String(scope)})
		return null
	if _cache.has(path):
		_hold(path, scope)
		return _cache[path]
	if _pending.has(path):
		# 같은 경로가 스레드 로딩 중 — 그 결과를 기다려 받는다(디스크 로드 하나, RM-3). 부른 범위를 기다리는 범위에 먼저 더해
		# _finish_pending이 캐시에 넣고 쥐게 한다(기다리던 범위가 그새 모두 풀렸어도 이 범위가 쥔다 — RM-1)
		var p_wait: Dictionary = _pending[path]
		(p_wait["scopes"] as Dictionary)[scope] = true
		var res_p: Resource = ResourceLoader.load_threaded_get(path)
		for pid: Variant in p_wait["ids"]:
			_outbox.append([int(pid), path, res_p != null])   # 기다리던 request_async에는 다음 poll()에서 알린다
		_finish_pending(path, res_p)
		return res_p
	if not ResourceLoader.exists(path):
		_warn("load_now: resource not found", {"path": path})
		return null
	var res: Resource = ResourceLoader.load(path)
	_count(path)
	if res == null:
		_warn("load_now: load failed", {"path": path})
		return null
	_cache[path] = res
	_hold(path, scope)
	return res


func request_async(path: String, scope: StringName) -> int:
	var id: int = _next_id
	_next_id += 1
	if not _valid_scope(scope):
		_warn("request_async: unknown scope rejected", {"path": path, "scope": String(scope)})
		_outbox.append([id, path, false])
		return id
	if _cache.has(path):
		_hold(path, scope)
		_outbox.append([id, path, true])
		return id
	if _pending.has(path):
		var p: Dictionary = _pending[path]
		(p["ids"] as Array).append(id)
		(p["scopes"] as Dictionary)[scope] = true
		return id
	if not ResourceLoader.exists(path):
		_warn("request_async: resource not found", {"path": path})
		_outbox.append([id, path, false])
		return id
	var err: Error = ResourceLoader.load_threaded_request(path, "", false)
	if err != OK:
		_warn("request_async: threaded request failed", {"path": path, "error": err})
		_outbox.append([id, path, false])
		return id
	_pending[path] = {"ids": [id], "scopes": {scope: true}}
	return id


## Main._process가 매 프레임 1회(RM-7). 앞서 미룬 결과를 먼저 보내고, 끝난 스레드 로딩을 거둔다. 노드를 만들지 않는다.
func poll() -> void:
	var queued: Array[Array] = _outbox.duplicate()
	_outbox.clear()
	for item: Array in queued:
		load_finished.emit(int(item[0]), String(item[1]), bool(item[2]))
	var paths: Array = _pending.keys()
	paths.sort()
	for path: String in paths:
		if not _pending.has(path):
			continue
		var status: int = ResourceLoader.load_threaded_get_status(path)
		if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			continue
		var res: Resource = null
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			res = ResourceLoader.load_threaded_get(path)
		var ids: Array = (_pending[path] as Dictionary)["ids"]
		_finish_pending(path, res)
		for id: Variant in ids:
			load_finished.emit(int(id), path, res != null)


func get_loaded(path: String) -> Resource:
	return _cache.get(path, null)


## RM-1: 그 범위의 쥠만 지우고, 어느 범위도 쥐지 않은 경로만 참조를 놓는다. 진행 중 요청의 그 범위 쥠도 지운다.
func release_scope(scope: StringName) -> void:
	if scope == SCOPE_CORE:
		_warn("release_scope(core) ignored — the core scope lives until the app exits", {})
		return
	if not _valid_scope(scope):
		_warn("release_scope: unknown scope", {"scope": String(scope)})
		return
	for path: String in _pending.keys():
		((_pending[path] as Dictionary)["scopes"] as Dictionary).erase(scope)
	if not _scopes.has(scope):
		return
	var held: Dictionary = _scopes[scope]
	_scopes.erase(scope)
	for path: String in held.keys():
		if not _holders.has(path):
			continue
		var h: Dictionary = _holders[path]
		h.erase(scope)
		if h.is_empty():
			_holders.erase(path)
			_cache.erase(path)


func list_scope(scope: StringName) -> PackedStringArray:
	var out := PackedStringArray()
	if not _instrument or not _scopes.has(scope):
		return out
	for path: String in (_scopes[scope] as Dictionary).keys():
		out.append(path)
	out.sort()
	return out


func get_load_counts() -> Dictionary:
	return _load_counts.duplicate() if _instrument else {}


# ------------------------------------------------------------------------------------------------
func _finish_pending(path: String, res: Resource) -> void:
	var p: Dictionary = _pending[path]
	_pending.erase(path)
	_count(path)
	if res == null:
		_warn("threaded load failed", {"path": path})
		return
	var scopes: Dictionary = p["scopes"]
	if scopes.is_empty():
		return   # 기다리던 범위가 모두 풀렸다 — 쥘 이유가 없다
	_cache[path] = res
	for s: StringName in scopes.keys():
		_hold(path, s)


func _hold(path: String, scope: StringName) -> void:
	if not _holders.has(path):
		_holders[path] = {}
	(_holders[path] as Dictionary)[scope] = true
	if not _scopes.has(scope):
		_scopes[scope] = {}
	(_scopes[scope] as Dictionary)[path] = true


func _count(path: String) -> void:
	_load_counts[path] = int(_load_counts.get(path, 0)) + 1


static func _valid_scope(scope: StringName) -> bool:
	if scope == SCOPE_CORE or scope == SCOPE_STAGE:
		return true
	var s: String = String(scope)
	return s.begins_with("world:") and Ids.is_module_id_syntax(s.substr(6))


## DATA_MODEL §1.6 모듈 상대 경로: 앞 `/`·`..`·`.`·빈 마디·`\`·스킴·드라이브 문자 금지
static func _is_module_relative(ref: String) -> bool:
	if ref.begins_with("/") or ref.contains("\\") or ref.contains(":"):
		return false
	for seg: String in ref.split("/", true):
		if seg == ".." or seg == "." or seg.is_empty():
			return false
	return true


func _warn(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.warn(&"scene", message, data)
