extends GdUnitTestSuite
## 섬 밖 낙하 "구름 퐁"(Phase 2 수정 라운드 A-05 회귀, 계획 ID 없음 — Queen D-051 E-2). GAME_DESIGN §4.1.2 낙하 행 "섬 밖으로 떨어지면 1.0 s 뒤
## **구름 퐁**으로 마지막 안전 지점에 돌아옴"(REQ-CHAR-013) · §3.4 실패 연출 "작은 구름이 보코를 받아 위로 통 튕겨 마지막 안전한 칸 위에 떠서
## 멈춘다" · §10 "떨어짐 → 구름 퐁". 기대: 1.0 s 뒤 복귀 지점에서 ① 리그 `fail {kind: fall}` 한 번(구름에 쏙 → 퐁 튕김 — P2-A 리그 연출)
## ② 보코 발밑에 작은 구름(CloudPuff)이 퐁 나타났다가 사라진다 ③ 구름이 받는 동안은 조작을 받지 않는다(눌러도 그 자리 — 연출이 끝난 뒤
## 다시 걷는다) ④ `cloud_popped` 신호 한 번(효과음 — ExploreSfx) ⑤ 복귀까지 1.0 s·정해진 복귀 지점은 그대로(SCN-02와 같은 계약).
## **실물**: 시험 허브 씬·PlayerController·CameraController·InputManager·InputMap(실제 W 키). **대역**: FakeRig(호출 기록 — fail 매개변수 확인).

const Driver = preload("res://tests/unit/presentation/explore/explore_driver.gd")

var _d: Driver = null


func before_test() -> void:
	_d = Driver.new()
	await _d.open(self)


func after_test() -> void:
	await _d.close()
	_d = null


func test_falling_off_the_island_pops_back_on_a_cloud() -> void:
	var p: PlayerController = _d.player()
	var popped: Array[int] = []
	var recovered: Array[int] = []
	p.cloud_popped.connect(func() -> void: popped.append(_d.frames_run))
	p.fell_and_recovered.connect(func() -> void: recovered.append(_d.frames_run))
	p.place_at(Vector3(0.0, 0.0, 17.5), Vector3.BACK)
	await _d.physics(3)
	var puff: Node3D = p.get_node_or_null(^"CloudPuff") as Node3D
	assert_object(puff).override_failure_message("no CloudPuff node under the player").is_not_null()
	if puff == null:
		return
	assert_bool(puff.visible).is_false()                          # 평소에는 숨김
	# 남쪽 가장자리로 걸어가 떨어진다 — 복귀 뒤에도 W를 계속 누르고 있다
	_d.key(&"walk_forward", true)
	var below_at: int = -1
	for i: int in range(300):
		await _d.physics(1)
		if below_at < 0 and p.global_position.y < ExploreTestHub.FALL_LIMIT_Y:
			below_at = _d.frames_run
		if not recovered.is_empty():
			break
	assert_int(recovered.size()).is_equal(1)
	var delay_s: float = float(recovered[0] - below_at) / Engine.physics_ticks_per_second
	assert_float(delay_s).is_between(0.9, 1.3)                    # 1.0 s 뒤(정본 그대로)
	assert_array(popped).is_equal(recovered)                       # 구름 퐁 = 복귀 순간
	var at: Vector3 = p.global_position
	assert_float(Vector2(at.x, at.z).distance_to(Vector2(ExploreTestHub.RECOVERY_SOUTH.x, ExploreTestHub.RECOVERY_SOUTH.z))).is_less(0.05)
	# ① 리그 fail {kind: fall}
	assert_int(_d.rig.played(&"fail")).is_equal(1)
	assert_str(String(_d.rig.last_params(&"fail").get("kind", &""))).is_equal("fall")
	# ② 발밑 구름이 보인다(보코 발 아래·가까이)
	assert_bool(puff.visible).is_true()
	assert_bool(p.is_cloud_popping()).is_true()
	var feet_gap: Vector3 = puff.global_position - p.global_position
	assert_float(Vector2(feet_gap.x, feet_gap.z).length()).is_less(0.05)
	assert_float(feet_gap.y).is_between(-0.3, 0.3)
	# ③ 구름이 받는 동안은 W를 눌러도 그 자리(속도 0) — 연출 시간의 절반까지 확인
	var hold_frames: int = int(PlayerTuning.CLOUD_POP_SEC * 0.5 * Engine.physics_ticks_per_second)
	for i: int in range(hold_frames):
		await _d.physics(1)
		assert_float(p.global_position.distance_to(at)).is_less(0.05)
	# 연출이 끝나면 구름은 사라지고 다시 걷는다(W는 계속 누른 채)
	assert_bool(await _d.until(func() -> bool: return not p.is_cloud_popping(), PlayerTuning.CLOUD_POP_SEC + 1.0)).is_true()
	await _d.physics(2)
	assert_bool(puff.visible).is_false()
	await _d.seconds(0.5)
	_d.key(&"walk_forward", false)
	assert_float(p.global_position.distance_to(at)).is_greater(0.5)
	assert_int(popped.size()).is_equal(1)


## 구름 퐁 도중 다른 곳으로 옮겨지면(끼임 복귀·허브 respawn 등 place_at) 연출을 끊고 바로 조작을 받는다
func test_place_at_cancels_the_cloud_pop() -> void:
	var p: PlayerController = _d.player()
	p.place_at(Vector3(-17.5, 0.0, 1.0), Vector3.LEFT)
	await _d.physics(20)
	_d.steer(Vector3.LEFT)
	assert_bool(await _d.until(func() -> bool: return p.recoveries > 0, 5.0)).is_true()
	_d.stop_moving()
	assert_bool(p.is_cloud_popping()).is_true()
	p.place_at(ExploreTestHub.SPAWN, Vector3.FORWARD)
	assert_bool(p.is_cloud_popping()).is_false()
	assert_bool((p.get_node(^"CloudPuff") as Node3D).visible).is_false()
	var at: Vector3 = p.global_position
	_d.key(&"walk_forward", true)
	await _d.seconds(0.5)
	_d.key(&"walk_forward", false)
	assert_float(p.global_position.distance_to(at)).is_greater(0.5)
