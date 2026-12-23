extends GdUnitTestSuite
## 스튜디오 흐름(ADR-0029 · STUDIO.md S-5) — 실제 셸: 월드맵 → 스튜디오 → 풀어 보기(실제 퍼즐 화면) → 성공 → 이름 → 스튜디오 → 해 보기.
## 앞뒤 진행 저장을 비교한다: 코인 · XP · 별 · 배지 · 섬 진행 · 마지막 장소가 그대로.

const ShellFixture := preload("res://tests/integration/app/shell_fixture.gd")
const Kit := preload("res://tests/support/studio_kit.gd")
const PauseScreen := preload("res://presentation/menus/pause/pause_menu.gd")

var _sh: ShellFixture = null


func after_test() -> void:
	if _sh != null:
		await _sh.close()
	_sh = null


func _open() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	for id: String in ["move_forward", "turn_left", "turn_right", "interact"]:
		_sh.services.progression.mark_seen(&"block", StringName(id))
	assert_bool(_sh.services.game.open_world_map().ok).is_true()
	await _sh.idle()


func _progress() -> Dictionary:
	var d: Dictionary = _sh.services.save.get_data().to_dict().duplicate(true)
	(d["stats"] as Dictionary).erase("play_time_sec")
	d.erase("updated_at")
	return d


func _solve() -> void:
	var session: StageSession = _sh.services.stage_manager.get_session()
	assert_object(session).is_not_null()
	assert_bool(session.is_studio).is_true()
	var pm: ProgramModel = session.get_program()
	var i: int = 0
	for n: Dictionary in Kit.fresh_solution()["main"]:
		var at := SlotAddress.new()
		at.parent_id = ""
		at.slot = &"main"
		at.index = i
		assert_bool(pm.apply(EditOp.insert_node(n, at)).ok).is_true()
		i += 1
	var screen := _sh.ui().get_top_screen() as CodingEditorScreen
	screen.control_bar.speed_changed.emit(3.0)
	screen.control_bar.run_button.pressed.emit()
	var t0: int = Time.get_ticks_msec()
	while _sh.services.game.get_state() != GameState.Flow.RESULT and Time.get_ticks_msec() - t0 < 20000:
		await get_tree().process_frame
	assert_str(String(GameState.flow_name(_sh.services.game.get_state()))).is_equal("result")


func test_make_solve_name_and_play_without_touching_progress() -> void:
	await _open()
	var s: AppServices = _sh.services
	var before: Dictionary = _progress()
	assert_bool(s.game.open_studio().ok).is_true()
	await _sh.idle()
	assert_str(String(GameState.flow_name(s.game.get_state()))).is_equal("studio")
	assert_str(String(_sh.ui().top_screen_id())).is_equal("studio")
	assert_bool(s.studio.create().ok).is_true()
	var id: String = s.studio.current.studio_id
	# --- 풀어 보기
	var stage: StageDefinition = s.studio.playable_stage(StudioService.PROVE)
	assert_bool(s.game.play_studio_stage(stage, s.studio.current.title_args(), {"studio_id": id, "open": &"editor"}).ok).is_true()
	await _sh.idle()
	var screen := _sh.ui().get_top_screen() as CodingEditorScreen
	assert_object(screen).is_not_null()
	assert_bool(is_instance_valid(screen.new_block_card)).is_false()          # 안내 없음 — 섬에서 처음 만나게
	assert_bool(screen.top_bar.mission_button.visible).is_false()
	assert_dict(PauseScreen.leave_items(s)[0]).contains_key_value("name", "ToStudio")
	await _solve()
	assert_int(s.studio.current.solution["blocks"]).is_equal(3)
	assert_int(s.game.get_last_grant().coins).is_equal(0)
	assert_bool(s.studio.finish(&"rainbow", &"cave").ok).is_true()
	# --- 떠나면 스튜디오로
	assert_bool(s.game.next_stage().ok).is_true()
	await _sh.idle()
	assert_str(String(GameState.flow_name(s.game.get_state()))).is_equal("studio")
	assert_dict(_sh.scenes().get_current_route().args).is_equal({"studio_id": id, "open": &"editor"})
	# --- 해 보기: 이름이 제목에
	assert_bool(s.studio.open(id).ok).is_true()
	assert_bool(s.game.play_studio_stage(s.studio.playable_stage(StudioService.PLAY), s.studio.current.title_args(), {}).ok).is_true()
	await _sh.idle()
	await _solve()
	assert_int(s.studio.current.best["stars"]).is_equal(3)
	assert_dict(s.studio.better_solution).is_empty()
	assert_bool(s.game.leave_stage(Route.Kind.WORLD_MAP).ok).is_true()        # 어디로 떠나든 스튜디오
	await _sh.idle()
	assert_str(String(GameState.flow_name(s.game.get_state()))).is_equal("studio")
	assert_bool(s.game.open_world_map().ok).is_true()
	await _sh.idle()
	assert_dict(_progress()).is_equal(before)


func test_leaving_to_the_main_menu_still_works() -> void:
	await _open()
	var s: AppServices = _sh.services
	s.game.open_studio()
	await _sh.idle()
	s.studio.create()
	s.game.play_studio_stage(s.studio.playable_stage(StudioService.PROVE), {}, {})
	await _sh.idle()
	assert_bool(s.game.leave_stage(Route.Kind.MAIN_MENU).ok).is_true()
	await _sh.idle()
	assert_str(String(GameState.flow_name(s.game.get_state()))).is_equal("main_menu")


## 스튜디오는 월드맵에서만, 스튜디오 퍼즐은 스튜디오에서만
func test_studio_routes_are_gated() -> void:
	await _open()
	var s: AppServices = _sh.services
	s.studio.create()
	assert_bool(s.game.play_studio_stage(s.studio.playable_stage(StudioService.PROVE)).ok).is_false()
	assert_bool(s.game.back_to_main_menu().ok).is_true()
	await _sh.idle()
	assert_bool(s.game.open_studio().ok).is_false()
	_sh.mem_log.clear()
