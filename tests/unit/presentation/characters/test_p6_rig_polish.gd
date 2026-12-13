extends GdUnitTestSuite
## (P6-AR — 계획 ID 없음) 보코 리그 다듬기(GAME_DESIGN §3.3 · §7.5, PHASE6_STEP1_BRIEF §3.5): 금빛 몸 금속성 0.3 · 꾸미기 움직임(망토 펄럭 ·
## 바람개비 날개 회전 · 탱글이 둥실) · 8초 두리번 1회(조용한 한 번 재생) · ★★★ 마지막 포즈(주머니 블록 불꽃) · 움직임 줄이기 ·
## 퍼즐 결과 연출이 별 수를 리그에 넘김(BoardPresenter.set_outcome_stars) · (1b) 퍼즐 아이 입력 = 두리번 시계 처음부터(PuzzleStage — Q-AR-2).
## **실물**: RigFactory → ProceduralBokoRig/ProceduralNpcRig · ProceduralFx · BoardPresenter · PuzzleStage(서비스 없음 — 입력은 창 window_input을 시험이 보냄). **대역**: RecordingRig(BoardPresenter 시험만 —
## play_state 인수 기록). 자산 키 = 실제 core/data/assets/asset_keys.json(1b — P6-AR 메시·효과 10줄 들어감).
## 시간: 두리번·꾸미기 움직임은 리그 _process(delta)를 시험이 직접 불러 결정적으로 앞당긴다(트리 프레임을 기다리지 않음).

const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"
const GOLD: String = "#F2C14E"

var _table: AssetKeyTable
var _finished: Array[StringName] = []


func before_test() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(KEYS_FILE))).is_equal(OK)
	_table = AssetKeyTable.from_dict(j.data).value
	_finished.clear()


func _spawn(loadout: Dictionary = {}, rig_id: StringName = &"core.rig.boko") -> ProceduralRig:
	var rig: ProceduralRig = RigFactory.from_key_table(_table, ProceduralAssetLibrary.new()).create(rig_id, loadout) as ProceduralRig
	add_child(rig)
	rig.state_finished.connect(_on_finished)
	return rig


func _on_finished(state: StringName) -> void:
	_finished.append(state)


func _despawn(rig: Node) -> void:
	await get_tree().process_frame
	remove_child(rig)
	rig.free()


func _acc(gen: String) -> Dictionary:
	return {&"accessory": {"kind": "procedural", "key": "core.mesh." + gen}}


func _step(rig: ProceduralRig, seconds: float, steps: int) -> void:
	for i: int in range(steps):
		rig._process(seconds / float(steps))


func test_gold_body_is_slightly_metallic_and_other_colours_are_not() -> void:
	var gold: ProceduralRig = _spawn({&"body_color": {"kind": "color", "color": GOLD}})
	assert_str(gold.get_body_color().to_html(false)).is_equal(GOLD.trim_prefix("#").to_lower())
	assert_float(gold.get_body_metallic()).is_equal_approx(0.3, 0.0001)
	assert_float(ProceduralRig.body_metallic(Color(GOLD))).is_equal_approx(0.3, 0.0001)
	# 다시 산호색(기본)으로 = 금속성 0 · 정점 색 재질 기본 거칠기로 돌아온다
	gold.apply_cosmetics({})
	assert_float(gold.get_body_metallic()).is_equal(0.0)
	var coral: ProceduralRig = _spawn({&"body_color": {"kind": "color", "color": "#7FB8FF"}})
	assert_float(coral.get_body_metallic()).is_equal(0.0)
	assert_float(ProceduralRig.body_metallic(LowPolyPalette.BOKO_BODY)).is_equal(0.0)
	await _despawn(gold)
	await _despawn(coral)


func test_cape_flaps_pinwheel_spins_and_tangly_floats_then_rest_under_reduce_motion() -> void:
	var cases: Dictionary = {"acc_cape": &"flap", "acc_pinwheel": &"spin", "acc_tangly": &"float"}
	for gen: String in cases.keys():
		var rig: ProceduralRig = _spawn(_acc(gen))
		assert_str(String(rig.get_cosmetic_motion(&"accessory"))).override_failure_message(gen).is_equal(String(cases[gen]))
		var acc: Node3D = rig.get_cosmetic_node(&"accessory")
		var moving: Node3D = acc.get_node_or_null(ProceduralRig.SPINNER_NODE) as Node3D if gen == "acc_pinwheel" else acc
		assert_object(moving).override_failure_message(gen).is_not_null()
		var rest: Transform3D = moving.transform
		assert_bool(rig.is_processing()).is_true()
		rig.set_locomotion(1.0)
		_step(rig, 0.37, 3)
		assert_bool(moving.transform.is_equal_approx(rest)).override_failure_message("%s did not move while walking" % gen).is_false()
		# 움직임 줄이기 = 쉬는 자리 · 더 지나도 그대로
		rig.set_reduce_motion(true)
		assert_bool(moving.transform.is_equal_approx(rest)).override_failure_message("%s not at rest" % gen).is_true()
		_step(rig, 0.5, 5)
		assert_bool(moving.transform.is_equal_approx(rest)).override_failure_message("%s moved under reduce motion" % gen).is_true()
		assert_bool(rig.get_reduce_motion()).is_true()
		await _despawn(rig)
	# 움직임 없는 꾸미기 = 움직임 종류 없음(노드 그대로)
	var still: ProceduralRig = _spawn(_acc("acc_kite"))
	assert_str(String(still.get_cosmetic_motion(&"accessory"))).is_empty()
	await _despawn(still)


func test_pinwheel_spinner_is_variant_1_on_the_hub_axis_and_spins_faster_when_running() -> void:
	var rig: ProceduralRig = _spawn(_acc("acc_pinwheel"))
	var acc: MeshInstance3D = rig.get_cosmetic_node(&"accessory") as MeshInstance3D
	var sp: MeshInstance3D = acc.get_node_or_null(ProceduralRig.SPINNER_NODE) as MeshInstance3D
	assert_object(sp).is_not_null()
	assert_object(sp.mesh).is_same(rig.library.build_mesh(&"acc_pinwheel", 1))
	assert_vector(sp.position).is_equal_approx(LowPolyCosmetics.PINWHEEL_HUB, Vector3.ONE * 0.0001)
	rig.set_locomotion(0.0)
	var a0: float = sp.rotation.z
	_step(rig, 0.1, 1)
	var idle_turn: float = absf(angle_difference(a0, sp.rotation.z))
	rig.set_locomotion(2.0)
	var a1: float = sp.rotation.z
	_step(rig, 0.1, 1)
	var run_turn: float = absf(angle_difference(a1, sp.rotation.z))
	assert_float(idle_turn).is_greater(0.0)
	assert_float(run_turn).is_greater(idle_turn * 4.0)
	await _despawn(rig)


func test_idle_glance_plays_once_per_idle_streak_silently() -> void:
	var rig: ProceduralRig = _spawn()
	_step(rig, ProceduralRig.IDLE_GLANCE_AFTER - 0.5, 8)
	assert_bool(rig.is_glancing()).is_false()
	_step(rig, 0.6, 2)
	assert_bool(rig.is_glancing()).override_failure_message("no glance after 8 idle seconds").is_true()
	assert_str(String(rig.get_current_state())).is_equal("idle")
	# 움직이기 시작 = 두리번이 끊기고 시계가 처음부터(끊겨도 state_finished 없음)
	rig.set_locomotion(0.5)
	assert_bool(rig.is_glancing()).is_false()
	assert_float(rig.get_idle_time()).is_equal(0.0)
	rig.set_locomotion(0.0)
	_step(rig, ProceduralRig.IDLE_GLANCE_AFTER + 0.2, 10)
	assert_bool(rig.is_glancing()).override_failure_message("new idle streak must glance again").is_true()
	# 끝까지 재생(배속) — 조용하다
	rig.set_playback_speed(ProceduralRig.MAX_SPEED)
	var start: int = Time.get_ticks_msec()
	while rig.is_glancing() and Time.get_ticks_msec() - start < 3000:
		await get_tree().process_frame
	assert_bool(rig.is_glancing()).is_false()
	assert_array(_finished).is_empty()
	# 같은 쉬는 동안에는 다시 하지 않는다(한 번)
	rig.set_playback_speed(1.0)
	_step(rig, ProceduralRig.IDLE_GLANCE_AFTER * 2.0, 16)
	assert_bool(rig.is_glancing()).override_failure_message("glanced twice in one idle streak").is_false()
	# play_state = 입력 — 시계가 처음부터
	rig.play_state(&"turn", {"direction": &"left"})
	assert_float(rig.get_idle_time()).is_equal(0.0)
	await _despawn(rig)


func test_glance_is_off_under_reduce_motion_and_for_npcs() -> void:
	var rig: ProceduralRig = _spawn()
	rig.set_reduce_motion(true)
	_step(rig, ProceduralRig.IDLE_GLANCE_AFTER * 2.0, 16)
	assert_bool(rig.is_glancing()).is_false()
	# 하던 두리번도 움직임 줄이기를 켜면 끊긴다
	rig.set_reduce_motion(false)
	_step(rig, ProceduralRig.IDLE_GLANCE_AFTER + 0.2, 10)
	assert_bool(rig.is_glancing()).is_true()
	rig.set_reduce_motion(true)
	assert_bool(rig.is_glancing()).is_false()
	var npc: ProceduralRig = _spawn({}, &"core.rig.npc_turtle")
	_step(npc, ProceduralRig.IDLE_GLANCE_AFTER * 2.0, 16)
	assert_bool(npc.is_glancing()).is_false()
	assert_bool(npc.is_processing()).override_failure_message("npc without cosmetic motion keeps processing").is_false()
	await _despawn(rig)
	await _despawn(npc)


func test_three_star_success_bursts_blocks_from_the_open_pouch() -> void:
	for reduce: bool in [false, true]:
		var rig: ProceduralRig = _spawn()
		rig.set_reduce_motion(reduce)
		rig.set_playback_speed(ProceduralRig.MAX_SPEED)
		rig.play_state(&"success", {"stars": 3})
		var burst: Node3D = null
		var start: int = Time.get_ticks_msec()
		while burst == null and Time.get_ticks_msec() - start < 3000:
			await get_tree().process_frame
			burst = rig.find_child(ProceduralRig.STAR_BURST_NODE, true, false) as Node3D
		assert_object(burst).override_failure_message("no block burst (reduce=%s)" % reduce).is_not_null()
		if burst != null:
			assert_str(String(burst.get_meta(ProceduralFx.META_EFFECT))).is_equal(String(ProceduralRig.STAR_BURST_FX))
			assert_vector(burst.position).is_equal_approx(BokoParts.POUCH_CENTER + Vector3(0.0, 0.2, 0.04), Vector3.ONE * 0.0001)
			var particles: int = burst.find_children("*", "GPUParticles3D", true, false).size()
			if reduce:
				assert_int(particles).is_equal(0)
				assert_object(burst.get_node_or_null(^"Still")).is_not_null()
			else:
				assert_int(particles).is_greater(0)
				assert_int(ProceduralFx.particle_total(burst)).is_less_equal(ProceduralFx.MAX_PARTICLES_PER_EFFECT)
		start = Time.get_ticks_msec()
		while _finished.is_empty() and Time.get_ticks_msec() - start < 3000:
			await get_tree().process_frame
		assert_array(_finished).contains([&"success"])
		_finished.clear()
		await _despawn(rig)
	# 별 2개 이하 = 예전 마지막 포즈(손 흔들기) — 블록 불꽃 없음
	var two: ProceduralRig = _spawn()
	two.set_playback_speed(ProceduralRig.MAX_SPEED)
	two.play_state(&"success", {"stars": 2})
	var t0: int = Time.get_ticks_msec()
	var seen: bool = false
	while _finished.is_empty() and Time.get_ticks_msec() - t0 < 3000:
		await get_tree().process_frame
		seen = seen or two.find_child(ProceduralRig.STAR_BURST_NODE, true, false) != null
	assert_bool(seen).is_false()
	assert_array(_finished).contains([&"success"])
	await _despawn(two)


func test_board_presenter_hands_stars_and_reduce_motion_to_the_rig() -> void:
	var rr := RecordingRig.new()
	rr.auto_finish = false
	var p: BoardPresenter = auto_free(BoardPresenter.new())
	add_child(p)
	p.build(BoardFixtures.stage_dict(PackedStringArray(["E→ . G"]), [{"type": "reach"}]), null, rr, ProceduralAssetLibrary.new())
	p.set_outcome_stars(3)
	p.play_outcome(true, null, 1)
	p.advance(0.01)
	assert_dict(rr.last_params(&"success")).is_equal({"stars": 3})
	assert_int(p.get_outcome_stars()).is_equal(-1)
	# 모르면(안 넣음) 예전 그대로 {}
	p.play_outcome(true, null, 2)
	p.advance(0.01)
	assert_dict(rr.last_params(&"success")).is_empty()
	# 실패는 별 수를 쓰지 않는다
	p.set_outcome_stars(1)
	p.play_outcome(false, null, 3)
	p.advance(0.01)
	assert_bool(rr.last_params(&"fail").has("stars")).is_false()
	assert_int(p.get_outcome_stars()).is_equal(-1)
	# 움직임 줄이기 = 실제 보코 리그에도(set_reduce_motion이 있는 리그)
	var boko: ProceduralRig = RigFactory.from_key_table(_table, ProceduralAssetLibrary.new()).create(&"core.rig.boko", {}) as ProceduralRig
	var p2: BoardPresenter = auto_free(BoardPresenter.new())
	add_child(p2)
	p2.build(BoardFixtures.stage_dict(PackedStringArray(["E→ . G"]), [{"type": "reach"}]), null, boko, ProceduralAssetLibrary.new())
	p2.set_reduce_motion(true)
	assert_bool(boko.get_reduce_motion()).is_true()
	p2.set_reduce_motion(false)
	assert_bool(boko.get_reduce_motion()).is_false()
	p.set_reduce_motion(true)                     # 기록 리그(그 기능 없음) = 조용히 넘어간다


## (P6-I0 — ARCHITECTURE v0.9.18 §9.1 · Queen D-114 Q-AR-3) set_reduce_motion · reset_idle_timer = CharacterRig 계약 메서드, 기본 = 아무것도 안 함:
## 두 메서드를 정의하지 않은 리그(FakeRig — 계약 추상 메서드만)에 has_method 없이 불러도 되고, 절차 리그는 실제 동작(덮어씀).
func test_reduce_motion_and_idle_timer_are_contract_methods_with_quiet_defaults() -> void:
	var fake: FakeRig = auto_free(FakeRig.new())
	var base: CharacterRig = fake
	base.set_reduce_motion(true)                  # 기본 = 아무것도 안 함(오류 없음)
	base.reset_idle_timer()
	assert_array(fake.calls).is_empty()
	var boko: CharacterRig = _spawn()
	boko.set_reduce_motion(true)                  # 정적 형 = CharacterRig — 계약으로 부름
	assert_bool((boko as ProceduralRig).get_reduce_motion()).is_true()
	boko.set_reduce_motion(false)
	assert_bool((boko as ProceduralRig).get_reduce_motion()).is_false()
	_step(boko as ProceduralRig, 3.0, 3)
	assert_float((boko as ProceduralRig).get_idle_time()).is_greater(2.0)
	boko.reset_idle_timer()
	assert_float((boko as ProceduralRig).get_idle_time()).is_equal(0.0)
	await _despawn(boko)


## (P6-AR 1b — Queen Q-AR-2) 퍼즐: 아이 입력(창 window_input — 보드는 SubViewport 안) = 보코 두리번 시계 처음부터. 호버 이동은 세지 않는다.
## 실물 PuzzleStage(서비스 없음 — 세션 + 실제 보코 리그 주입, test_board_presenter와 같은 조립)
func test_puzzle_input_resets_the_puzzle_boko_glance_clock() -> void:
	var st: StageDefinition = BoardFixtures.stage(PackedStringArray(["E→ . . G"]), [])
	var session := StageSession.new(st, &"fixture", ProgramModel.empty(), ScriptedWorld.new(), null, 1)
	var boko: ProceduralRig = RigFactory.from_key_table(_table, ProceduralAssetLibrary.new()).create(&"core.rig.boko", {}) as ProceduralRig
	var stage: PuzzleStage = auto_free(PuzzleStage.new())
	stage.setup(null, {"session": session, "rig": boko})
	add_child(stage)
	assert_object(stage.get_presenter().get_actor_view().get_rig()).is_same(boko)
	_step(boko, 5.0, 5)
	assert_float(boko.get_idle_time()).is_greater(4.0)
	# 호버 이동 · 뗌 = 입력 아님
	var hover := InputEventMouseMotion.new()
	hover.relative = Vector2(8.0, 0.0)
	get_tree().root.window_input.emit(hover)
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	get_tree().root.window_input.emit(release)
	assert_float(boko.get_idle_time()).is_greater(4.0)
	# 누름 = 처음부터 · 끌기 · 키도
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	get_tree().root.window_input.emit(press)
	assert_float(boko.get_idle_time()).is_equal(0.0)
	for ev: InputEvent in [_drag(), _key()]:
		_step(boko, 3.0, 3)
		assert_float(boko.get_idle_time()).is_greater(2.0)
		get_tree().root.window_input.emit(ev)
		assert_float(boko.get_idle_time()).override_failure_message(ev.as_text()).is_equal(0.0)
	# 두리번 중 누름 = 두리번은 그대로 끝까지(시계만 처음부터 — 다음 두리번은 다시 8초 뒤)
	_step(boko, ProceduralRig.IDLE_GLANCE_AFTER + 0.2, 10)
	assert_bool(boko.is_glancing()).is_true()
	get_tree().root.window_input.emit(press)
	assert_float(boko.get_idle_time()).is_equal(0.0)
	# 떠나면 구독도 끊긴다
	remove_child(stage)
	assert_bool(get_tree().root.window_input.is_connected(stage.note_input)).is_false()
	assert_bool(PuzzleStage.is_child_input(hover)).is_false()
	assert_bool(PuzzleStage.is_child_input(press)).is_true()


func _drag() -> InputEventMouseMotion:
	var m := InputEventMouseMotion.new()
	m.button_mask = MOUSE_BUTTON_MASK_LEFT
	m.relative = Vector2(4.0, 2.0)
	return m


func _key() -> InputEventKey:
	var k := InputEventKey.new()
	k.keycode = KEY_SPACE
	k.pressed = true
	return k
