extends GdUnitTestSuite
## ResourceManager(ARCHITECTURE §5.14.6 RM-1~RM-8, §7.3) — 실물 ResourceLoader로 고정 견본 자산을 읽는다(대역 없음).
## LK-T08·T09 = TEST_PLAN §3.9(P1). 파일 위치는 PHASE1_NOTES_D N-D27. Resource를 단언 함수에 넘기지 않는다(참조가 남아
## has_cached 판정을 흐리지 않게) — 인스턴스 비교는 get_instance_id() 정수로.

const ROOT: String = "res://tests/fixtures/modules/valid/alpha_world"
const MAT: String = ROOT + "/assets/materials/ground.tres"
const HUB: String = ROOT + "/scenes/hub.tscn"
const SCOPE_A: StringName = &"world:alpha_world"

var _sink: MemoryLogSink
var _rm: ResourceManager


func before_test() -> void:
	_sink = MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [_sink]
	var keys: Result = AssetKeyTable.from_dict({"format": "boko.asset_keys", "schema_version": 1, "keys": [
		{"key": "core.rig.boko", "kind": "rig", "source": "procedural:boko"},
		{"key": "core.mat.ground", "kind": "mat", "source": MAT, "module_scene_dependency": true}]})
	_rm = ResourceManager.new(keys.value, BokoLog.new(sinks, BokoLog.Level.DEBUG), true)


func after_test() -> void:
	_rm = null
	# DT-12: 단언으로 소비되지 않은 ERROR가 남으면 실패(예상 밖 오류를 놓치지 않게 — SELF-13 견본)
	assert_array(_sink.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_sink.unconsumed_errors())).is_empty()


func _scene_warns() -> int:
	return _sink.count(BokoLog.Level.WARN, &"scene")


func _id_of_load(path: String, scope: StringName) -> int:
	var r: Resource = _rm.load_now(path, scope)
	return r.get_instance_id() if r != null else 0


## @test-id LK-T08
func test_resource_manager_cache_hit() -> void:
	var first: int = _id_of_load(MAT, AssetLoaderPort.SCOPE_CORE)
	var second: int = _id_of_load(MAT, AssetLoaderPort.SCOPE_CORE)
	var from_world: int = _id_of_load(MAT, SCOPE_A)
	assert_int(first).is_not_equal(0)
	assert_int(second).is_equal(first)          # 같은 경로 = 같은 인스턴스(RM-1)
	assert_int(from_world).is_equal(first)      # 다른 범위도 공유
	assert_int(int(_rm.get_load_counts()[MAT])).is_equal(1)   # 실제 디스크 로드 1회(REQ-PERF-005)
	# 이미 캐시에 있는 경로의 비동기 요청 — 결과는 다음 poll()에서, 로드는 늘지 않는다(RM-3)
	var got: Array[Array] = []
	_rm.load_finished.connect(func(id: int, path: String, ok: bool) -> void: got.append([id, path, ok]))
	var rid: int = _rm.request_async(MAT, AssetLoaderPort.SCOPE_STAGE)
	assert_array(got).is_empty()
	_rm.poll()
	assert_int(got.size()).is_equal(1)
	assert_int(int(got[0][0])).is_equal(rid)
	assert_bool(bool(got[0][2])).is_true()
	assert_int(int(_rm.get_load_counts()[MAT])).is_equal(1)
	# 범위마다 쥠만 더한다 — 한 범위를 풀어도 다른 범위가 쥐면 다시 읽지 않는다(Core 재로드 0)
	_rm.release_scope(SCOPE_A)
	_rm.release_scope(AssetLoaderPort.SCOPE_STAGE)
	assert_int(_id_of_load(MAT, AssetLoaderPort.SCOPE_CORE)).is_equal(first)
	assert_int(int(_rm.get_load_counts()[MAT])).is_equal(1)


## @test-id LK-T09
func test_release_scope_drops_refs() -> void:
	assert_int(_id_of_load(HUB, SCOPE_A)).is_not_equal(0)
	assert_int(_id_of_load(MAT, SCOPE_A)).is_not_equal(0)
	assert_array(_rm.list_scope(SCOPE_A)).contains_exactly([MAT, HUB])   # 경로 이름순
	assert_bool(ResourceLoader.has_cached(HUB)).is_true()
	_rm.release_scope(SCOPE_A)
	assert_array(_rm.list_scope(SCOPE_A)).is_empty()
	assert_bool(_rm.get_loaded(HUB) == null).is_true()
	assert_bool(ResourceLoader.has_cached(HUB)).is_false()   # 참조를 놓아 엔진 캐시에서도 사라졌다
	assert_bool(ResourceLoader.has_cached(MAT)).is_false()
	# 다시 요청하면 새로 읽는다(이전 월드 참조 0)
	assert_int(_id_of_load(HUB, SCOPE_A)).is_not_equal(0)
	assert_int(int(_rm.get_load_counts()[HUB])).is_equal(2)


func test_async_threaded_load_merges_same_path() -> void:
	var got: Array[Array] = []
	_rm.load_finished.connect(func(id: int, path: String, ok: bool) -> void: got.append([id, path, ok]))
	var a: int = _rm.request_async(HUB, SCOPE_A)
	var b: int = _rm.request_async(HUB, AssetLoaderPort.SCOPE_STAGE)
	assert_int(a).is_not_equal(b)
	assert_array(got).is_empty()                # 요청한 호출 안에서는 보내지 않는다(RM-3)
	var frames: int = 0
	while got.size() < 2 and frames < 600:
		_rm.poll()
		if got.size() < 2:
			await get_tree().process_frame
		frames += 1
	assert_int(got.size()).is_equal(2)
	assert_bool(bool(got[0][2]) and bool(got[1][2])).is_true()
	assert_int(int(_rm.get_load_counts()[HUB])).is_equal(1)   # 디스크 로드 하나로 합쳤다
	assert_array(_rm.list_scope(SCOPE_A)).contains_exactly([HUB])
	assert_array(_rm.list_scope(AssetLoaderPort.SCOPE_STAGE)).contains_exactly([HUB])


func test_unknown_scope_and_missing_path_are_rejected_with_warn() -> void:
	assert_bool(_rm.load_now(MAT, &"level") == null).is_true()
	assert_bool(_rm.load_now(ROOT + "/nope.tres", AssetLoaderPort.SCOPE_CORE) == null).is_true()
	var got: Array[Array] = []
	_rm.load_finished.connect(func(id: int, path: String, ok: bool) -> void: got.append([id, path, ok]))
	_rm.request_async(MAT, &"world:Bad-Id")
	_rm.request_async(ROOT + "/nope.tscn", AssetLoaderPort.SCOPE_STAGE)
	_rm.poll()
	assert_int(got.size()).is_equal(2)
	assert_bool(bool(got[0][2]) or bool(got[1][2])).is_false()
	assert_int(_scene_warns()).is_equal(4)
	_rm.release_scope(AssetLoaderPort.SCOPE_CORE)   # 앱 종료 때만 — 무시 + WARN(RM-2)
	assert_int(_scene_warns()).is_equal(5)


func test_resolve_asset_keys_and_module_refs() -> void:
	assert_str(_rm.resolve("core.mat.ground", "")).is_equal(MAT)
	assert_str(_rm.resolve("core.rig.boko", "")).is_equal("procedural:boko")
	assert_str(_rm.resolve("core.mesh.unknown", "")).is_equal("")
	assert_str(_rm.resolve("scenes/hub.tscn", ROOT)).is_equal(HUB)
	assert_str(_rm.resolve("scenes/hub.tscn", ROOT + "/")).is_equal(HUB)
	for bad: String in ["../beta_world/scenes/hub.tscn", "/abs.png", "res://core/x.png", "user://x.png", "a\\b.png", "./x.png", ""]:
		assert_str(_rm.resolve(bad, ROOT)).override_failure_message(bad).is_equal("")
	assert_str(_rm.resolve("scenes/hub.tscn", "")).is_equal("")


func test_poll_creates_no_nodes_and_instrument_off_hides_counters() -> void:
	var nodes_before: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	_rm.request_async(HUB, SCOPE_A)
	for i: int in range(60):
		_rm.poll()
		await get_tree().process_frame
	# RM-6·RM-7: 노드를 만들지 않는다(테스트 프레임워크가 그사이 자기 노드를 지울 수는 있어 "늘지 않음"으로 본다)
	assert_int(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))).is_less_equal(nodes_before)
	var plain := ResourceManager.new(null, null, false)
	assert_bool(plain.load_now(MAT, AssetLoaderPort.SCOPE_CORE) != null).is_true()
	assert_array(plain.list_scope(AssetLoaderPort.SCOPE_CORE)).is_empty()
	assert_dict(plain.get_load_counts()).is_empty()
	assert_str(plain.resolve("core.mat.ground", "")).is_equal("")   # 표가 없으면 키를 풀지 못한다


## 기다리던 범위가 풀린 뒤 같은 경로를 다른 범위가 load_now — 그 범위는 캐시에 든 같은 인스턴스를 쥐고, 다시 읽지 않는다
## (RM-1 "같은 경로 = 같은 인스턴스", RM-3 "동시 요청은 디스크 로드 하나" — 검토 A의 대기 중 범위 해제 재현)
func test_load_now_joins_pending_load_after_its_scope_was_released() -> void:
	var oks: Array[bool] = []
	_rm.load_finished.connect(func(_id: int, _p: String, ok: bool) -> void: oks.append(ok))
	_rm.request_async(MAT, AssetLoaderPort.SCOPE_STAGE)
	_rm.release_scope(AssetLoaderPort.SCOPE_STAGE)          # 스테이지를 떠남 — 그 범위의 로드는 아직 진행 중
	var got: int = _id_of_load(MAT, AssetLoaderPort.SCOPE_CORE)
	assert_int(got).is_not_equal(0)
	assert_array(_rm.list_scope(AssetLoaderPort.SCOPE_CORE)).contains_exactly([MAT])
	var cached_id: int = _rm.get_loaded(MAT).get_instance_id() if _rm.get_loaded(MAT) != null else 0
	assert_int(cached_id).override_failure_message("core holds the path but get_loaded() is null").is_equal(got)
	assert_int(_id_of_load(MAT, AssetLoaderPort.SCOPE_CORE)).is_equal(got)   # 캐시 적중 — 같은 인스턴스
	assert_int(int(_rm.get_load_counts()[MAT])).is_equal(1)                   # 디스크 로드 1회
	_rm.poll()
	assert_array(oks).contains_exactly([true])                               # 기다리던 비동기 요청에도 결과는 간다
