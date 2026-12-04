extends GdUnitTestSuite
## 허브 셰이더 미리 데우기(Phase 2 수정 라운드 N-D16 회귀, 계획 ID 없음). 실측(실제 창 — 메모 N-FX1-10): BENCH-02 대본에서 게시판 초점 표시가
## **처음 보이는 프레임**에 96~111 ms 끊김, 그 메시를 미리 한 번 그리면 사라짐. 기대: 허브에 들어올 때 숨은 메시(게시판·NPC 초점 표시,
## 구름 퐁 구름, 자리 표시 몸 등)를 카메라 앞에 아주 작게 WARMUP_FRAMES 동안 그렸다 치우고, 주 방향광 그림자 상태가 바뀌면(품질 low ↔
## medium·high — 다른 셰이더 변형) 다시 데운다 — 허브 apply_quality로든, 벤치처럼 바깥에서 QualityPresets.apply로든.
## **실물**: 시험 허브 씬(WorldHubController·NpcView·ExploreObjectView·PlayerController·CameraController). **대역**: FakeRig.

const Driver = preload("res://tests/unit/presentation/explore/explore_driver.gd")

var _d: Driver = null


func before_test() -> void:
	_d = Driver.new()
	await _d.open(self)


func after_test() -> void:
	await _d.close()
	_d = null


func _mesh_of(path_hint: String) -> Mesh:
	for n: Node in _d.hub.find_children("*", "MeshInstance3D", true, false):
		if String(_d.hub.get_path_to(n)).contains(path_hint):
			return (n as MeshInstance3D).mesh
	return null


func test_entering_the_hub_warms_hidden_meshes_then_clears_them() -> void:
	var report: Dictionary = _d.hub.get_warmup_report()
	assert_int(int(report["warmups"])).is_greater_equal(1)
	var warmed: Array[Mesh] = _d.hub.get_last_warmed_meshes()
	for hint: String in ["TestBoard/FocusCue", "TestGuide/BubbleAnchor/FocusCue", "Player/CloudPuff"]:
		var m: Mesh = _mesh_of(hint)
		assert_object(m).override_failure_message("no mesh at %s" % hint).is_not_null()
		assert_bool(warmed.has(m)).override_failure_message("%s was not warmed (%d meshes warmed)" % [hint, warmed.size()]).is_true()
	# 데우기 복사본은 몇 프레임 뒤 사라지고, 카메라 아래에 남는 것이 없다
	await _d.physics(4)
	await get_tree().process_frame
	assert_bool(bool(_d.hub.get_warmup_report()["active"])).is_false()
	assert_object(_d.camera().get_camera().get_node_or_null(^"ShaderWarmup")).is_null()


func test_shadow_state_change_warms_again_once() -> void:
	var w0: int = int(_d.hub.get_warmup_report()["warmups"])
	_d.hub.apply_quality(&"medium")                       # 그림자 켬 → 다른 변형
	assert_int(int(_d.hub.get_warmup_report()["warmups"])).is_equal(w0 + 1)
	_d.hub.apply_quality(&"high")                         # 그림자 그대로 켬 → 다시 데우지 않음
	assert_int(int(_d.hub.get_warmup_report()["warmups"])).is_equal(w0 + 1)
	await get_tree().process_frame
	# 벤치처럼 바깥에서 QualityPresets.apply(허브 apply_quality를 거치지 않음) → 다음 프레임 허브가 알아채 데운다
	QualityPresets.apply(&"low", _d.hub, null)
	for i: int in range(4):
		await get_tree().process_frame
	assert_int(int(_d.hub.get_warmup_report()["warmups"])).is_equal(w0 + 2)
