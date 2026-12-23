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
	for old: ProgramNode in pm.get_main():                                    # 하던 블록이 남아 있다
		pm.apply(EditOp.remove_node(old.node_id))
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
	assert_str(screen.top_bar.mission_button.text).is_equal("core.ui.studio_fix")   # 미션 자리 = 「판 고치기」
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


## 검토 H4: 풀다가 「판 고치기」로 나갔다 와도 하던 블록이 그대로 — 껐다 켠 뒤에도(파일에 남음). 배우지 않은 블록이 되면 그 줄만 뺀다
func test_the_childs_blocks_wait_for_them() -> void:
	await _open()
	var s: AppServices = _sh.services
	s.game.open_studio()
	await _sh.idle()
	s.studio.create()
	var id: String = s.studio.current.studio_id
	s.game.play_studio_stage(s.studio.playable_stage(StudioService.PROVE), {}, {"studio_id": id, "open": &"editor"})
	await _sh.idle()
	var pm: ProgramModel = s.stage_manager.get_session().get_program()
	var i: int = 0
	for n: Dictionary in Kit.program([["move_forward", 2], ["turn_left"]])["main"]:
		var at := SlotAddress.new()
		at.slot = &"main"
		at.index = i
		assert_bool(pm.apply(EditOp.insert_node(n, at)).ok).is_true()
		i += 1
	(_sh.ui().get_top_screen() as CodingEditorScreen).top_bar.mission_button.pressed.emit()
	await _sh.idle()
	assert_str(String(GameState.flow_name(s.game.get_state()))).is_equal("studio")
	assert_bool((s.save_storage.read_text(StringName(id)).text).contains("\"work\"")).is_true()
	s.studio.open(id)
	s.game.play_studio_stage(s.studio.playable_stage(StudioService.PROVE), {}, {})
	await _sh.idle()
	assert_int(s.stage_manager.get_session().get_program().node_count()).is_equal(2)
	assert_dict(s.save.get_data().to_dict().get("drafts", {})).is_empty()
	s.game.leave_stage()
	await _sh.idle()
	assert_dict(StudioStageBuilder.trim_program(s.studio.current.work, ["move_forward"])["main"][0]).contains_key_value("block_id", "move_forward")
	assert_int((StudioStageBuilder.trim_program(s.studio.current.work, ["move_forward"])["main"] as Array).size()).is_equal(1)


## 더 짧은 풀이로 별 기준을 바꾸면 열려 있는 퍼즐도 새 기준으로 센다(전에는 「다시 하기」가 옛 기준으로 별 셋을 줬다)
func test_adopted_stars_count_at_once() -> void:
	await _open()
	var s: AppServices = _sh.services
	s.game.open_studio()
	await _sh.idle()
	s.studio.create()
	s.studio.current.solution = {"program": Kit.program([["move_forward", 2], ["move_forward", 3], ["turn_left"], ["move_forward", 4]]), "blocks": 4, "commands": 10}
	s.studio.touch()
	assert_bool(s.studio.finish(&"fun", &"maze").ok).is_true()
	s.game.play_studio_stage(s.studio.playable_stage(StudioService.PLAY), {}, {})
	await _sh.idle()
	await _solve()                                                            # 3블록 — 기준 4보다 짧다
	assert_dict(s.studio.better_solution).is_not_empty()
	assert_bool(s.studio.adopt_better().ok).is_true()
	assert_int(s.stage_manager.get_session().stage.par_blocks()).is_equal(3)
	s.game.leave_stage()
	await _sh.idle()


## 서비스가 신호에 묶여 남지 않는다(조립을 풀면 사라진다)
func test_the_service_goes_with_the_app() -> void:
	var s: AppServices = TestServices.build({"core_data": CoreDataLoader.new()})
	var ref: WeakRef = weakref(s.studio)
	s.dispose()
	s = null
	await get_tree().process_frame
	assert_bool(ref.get_ref() == null).is_true()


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
