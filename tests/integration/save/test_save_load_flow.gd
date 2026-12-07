extends GdUnitTestSuite
## IT-SL-01·02·03(TEST_PLAN §3.7). IT-SL-01·02는 **P1 변형 — 원형은 P4**(D-045: W1 콘텐츠·진행 기록을 만드는 ProgressionService·MissionService·
## 허브/월드맵 화면 = P4). **IT-SL-03 = 원형**(P3 — TEST_PLAN §5.7 VR-4, P3-H 단계 4가 P1 변형을 바꿈): 실제 셸의 퍼즐 화면에서 블록을 넣고 떠나면
##   close_stage가 초안을 저장 → 같은 저장 루트로 다시 조립 → 초안이 있는 스테이지에 들어가면 세션 프로그램 = 초안이고 **퍼즐 화면 편집기에 그 블록들이
##   보인다**(BlockEditor 블록·블록 수). 들어가는 길 = 시험 씬 T7(C-4 — P3에 허브·월드맵 화면이 없음), 모듈 = 견본 engine_lab(W1은 P4 콘텐츠).
## IT-SL-01·02의 변형은 공개 API만 쓴다(저장 파일·SaveData를 직접 꾸미지 않는다):
##   GameManager 흐름 요청(T3·T5·T6·T7·T11·T16) · SaveManager.put_draft·save_now(§5.14.7 — P1에서 초안을 만드는 공개 경로; 제품의
##   StageManager.close_stage가 같은 메서드를 부른다) · SettingsService.set_locale·set_value. SceneManager 자리는 flow_support가
##   on_route_finished로 대신한다(HUB·PUZZLE 화면 없음). 모듈 = 고정 견본 alpha_world(W1 대신).
## **실물**: FileSaveStorage(user://test/it_sl_flow/ — DT-5) · SaveManager·SettingsService·LocalizationManager·GodotTranslationAdapter·
##   CoreDataLoader·ModuleService·ResModuleSource·WorldManager·StageManager·GameManager. **대역**: FakeClock·FakePlatform·MemoryLogSink(TestServices).
## IT-SL-02의 "다시 조립한 뒤 화면"은 실제 셸(App.boot·메인 메뉴·UIManager 배율)로 확인한다.

const Flow = preload("res://tests/integration/save/flow_support.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Puzzle = preload("res://tests/integration/coding/puzzle_screen_support.gd")
const ROOT: String = "user://test/it_sl_flow/"

var _clock: FakeClock
var _log: MemoryLogSink
var _live: Array[AppServices] = []


func before_test() -> void:
	SubprocessRunner.fresh_dir("test/it_sl_flow")
	_clock = FakeClock.new()
	_log = MemoryLogSink.new()


func after_test() -> void:
	for s: AppServices in _live:
		if not s.is_disposed():
			Flow.dispose(s)
	_live.clear()
	assert_array(_log.unconsumed_errors()).override_failure_message(str(_log.unconsumed_errors())).is_empty()
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(ROOT))


func _build() -> AppServices:
	var s: AppServices = Flow.services_for(ROOT, _clock, _log)
	_live.append(s)
	return s


## 첫 실행: 메인 메뉴 → 월드맵 → 견본 섬(허브, 마커 PlayerSpawn) → 스테이지 s01(퍼즐) → 초안 2개 → 허브로 → 설정(en·배율 1.25·음악 0.3)
## → 끝내기(T16 — flush 후 종료). 돌려주는 값 = 끝난 뒤의 저장 문서·설정 문서(비교 기준).
func _first_run() -> Dictionary:
	var s: AppServices = _build()
	var r: SaveLoadResult = Flow.boot(s)
	assert_str(String(r.status)).is_equal("created_new")
	var flow := Flow.new()
	flow.attach(s.game)
	s.game.start()
	assert_int(s.game.get_state()).is_equal(GameState.Flow.MAIN_MENU)
	assert_bool(s.game.open_world_map().ok).is_true()
	var entered: Result = s.game.enter_world(&"alpha_world", &"PlayerSpawn")
	assert_bool(entered.ok).override_failure_message(str(entered.to_dict()) + " " + str(s.modules.get_report().to_dict())).is_true()
	assert_int(s.game.get_state()).is_equal(GameState.Flow.HUB)
	assert_bool(s.game.enter_stage(&"alpha_world.s01").ok).is_true()
	assert_int(s.game.get_state()).is_equal(GameState.Flow.PUZZLE)
	s.save.put_draft(&"alpha_world.s01", Flow.DRAFT)
	var draft2: Dictionary = Flow.DRAFT.duplicate(true)
	(draft2["main"] as Array).append({"node_id": 3, "block": "jump"})
	draft2["next_node_seq"] = 4
	s.save.put_draft(&"alpha_world.s02", draft2)
	assert_bool(s.game.leave_stage(Route.Kind.HUB).ok).is_true()
	assert_int(s.game.get_state()).is_equal(GameState.Flow.HUB)
	assert_bool(s.settings.set_locale("en").ok).is_true()
	assert_bool(s.settings.set_value(&"display", &"ui_scale_auto", false).ok).is_true()
	assert_bool(s.settings.set_value(&"display", &"ui_scale", 1.25).ok).is_true()
	assert_bool(s.settings.set_value(&"audio", &"music", 0.3).ok).is_true()
	s.game.request_quit()   # T16: close_stage → flush(더러운 진행 = 위치·초안) → 잠금 해제 → request_quit(0)
	assert_array((s.platform as FakePlatform).quit_calls).is_equal([0])
	var out: Dictionary = {"save": s.save.get_data().to_dict(), "settings": s.settings.get_settings().to_dict()}
	Flow.dispose(s)
	return out


## @test-id IT-SL-01
func test_progress_round_trip_through_rebuild() -> void:
	var before: Dictionary = _first_run()
	# 서비스 폐기 → 같은 루트로 다시 조립
	var s: AppServices = _build()
	var r: SaveLoadResult = Flow.boot(s)
	assert_str(String(r.status)).is_equal("loaded")
	var after: Dictionary = s.save.get_data().to_dict()
	# 문서 전체가 같다(별·코인·XP·미션·업적·통계는 P1에 바꾸는 공개 경로가 없어 기본값끼리 비교 — 변형 표 참고)
	assert_dict(after).is_equal(before["save"])
	assert_dict(s.settings.get_settings().to_dict()).is_equal(before["settings"])
	var view: ProgressView = s.save.get_progress_view()
	assert_bool(view.has_draft(&"alpha_world.s01")).is_true()
	assert_dict(s.save.get_draft(&"alpha_world.s01")).is_equal(Flow.DRAFT)
	assert_int(int((s.save.get_draft(&"alpha_world.s02")["main"] as Array).size())).is_equal(3)
	var loc: Dictionary = view.get_last_location()
	assert_str(String(loc.get("world_id", ""))).is_equal("alpha_world")
	assert_str(String(loc.get("anchor", ""))).is_equal("PlayerSpawn")
	assert_int(view.get_coins()).is_equal(0)
	assert_int(view.total_stars()).is_equal(0)


## @test-id IT-SL-02
func test_screen_state_restored_on_continue() -> void:
	_first_run()
	# 다시 조립 — 실제 셸(App.boot)로: 언어·배율이 부팅 때 적용되는가
	var sh := ShellFixture.new()
	var p := FakePlatform.new()
	p.preferred_locale = "ko"   # OS 언어는 ko — 저장된 설정 en이 이겨야 한다
	# 창 1920×1080으로 부팅(자동 배율 1.0 — 저장한 수동 1.25가 결과를 바꾸는 조건. headless 창 1280×720이면 자동이 이미 1.5라 구별 못 함, B-12)
	await sh.open(self, {"services": Flow.services_for(ROOT, _clock, _log, {"platform": p, "real_assets": true}),
			"window_size": Vector2i(1920, 1080)})
	assert_int(sh.services.game.get_state()).is_equal(GameState.Flow.MAIN_MENU)
	assert_str(TranslationServer.get_locale()).is_equal("en")
	assert_str(sh.services.localization.get_locale()).is_equal("en")
	var shown: Array = ShellFixture.visible_texts(sh.ui().get_top_screen()).map(func(d: Dictionary) -> String: return String(d["shown"]))
	assert_array(shown).contains([TranslationServer.translate("core.ui.menu.settings")])
	assert_str(TranslationServer.translate("core.ui.menu.settings")).is_equal("Settings")
	# 배율(D-036 실제 = max(자동, 수동)): 이 창의 자동 = 1.0 → 저장한 1.25가 적용돼야 1.25(무시하면 1.0)
	assert_float(UIManager.auto_scale_for(Vector2(1920.0, 1080.0))).is_equal_approx(1.0, 0.001)
	assert_float(sh.ui().get_ui_scale()).is_equal_approx(1.25, 0.001)
	assert_float(get_window().content_scale_factor).is_equal_approx(1.25, 0.001)
	# 이어 하기의 근거(마지막 장소)가 되살아났다. 「이어하기 → 그 허브·그 마커」 화면 이동은 전제 없음(P4 — 변형 표)
	var loc: Dictionary = sh.services.save.get_progress_view().get_last_location()
	assert_str(String(loc.get("world_id", ""))).is_equal("alpha_world")
	assert_str(String(loc.get("anchor", ""))).is_equal("PlayerSpawn")
	await sh.close()
	assert_float(get_window().content_scale_factor).is_equal_approx(1.0, 0.001)   # UIManager가 원래 배율로 되돌림


## @test-id IT-SL-03
func test_draft_restored_on_stage_enter() -> void:
	var sid: StringName = &"engine_lab.s01"
	# ① 첫 실행: 퍼즐 화면에서 블록을 넣는다(편집 연산 — 편집기와 같은 길) → 떠나기(T11) = close_stage가 초안 저장(put_draft + save_now)
	var first := Puzzle.new()
	await first.open(self, _shell_overrides())
	assert_bool(await first.enter(sid, Puzzle.S01_SOLUTION)).override_failure_message("puzzle screen did not open").is_true()
	var draft: Dictionary = first.session().get_program().to_dict()
	assert_int(first.screen.editor.block_count()).is_equal(4)
	assert_bool(first.services().game.leave_stage(Route.Kind.MAIN_MENU).ok).is_true()
	await first.sh.idle()
	assert_dict(first.services().save.get_draft(sid)).is_equal(draft)
	var errs1: Array[Dictionary] = first.sh.mem_log.unconsumed_errors()
	await first.close()
	assert_array(errs1).is_empty()
	# ② 다시 조립(같은 저장 루트) → 초안이 있는 스테이지 진입(시험 씬 T7 — C-4)
	var again := Puzzle.new()
	await again.open(self, _shell_overrides())
	assert_bool(again.services().stage_manager.get_stage_card(sid).has_draft).is_true()
	assert_bool(await again.enter(sid)).override_failure_message("puzzle screen did not open (second run)").is_true()
	assert_dict(again.session().get_program().to_dict()).is_equal(draft)               # 세션 프로그램 = 저장된 초안
	# 퍼즐 화면에 블록으로 보인다(편집기 BlockView — 노드마다 · 블록 수 칩)
	var ed: BlockEditor = again.screen.editor
	assert_int(ed.block_count()).is_equal(4)
	assert_object(ed.get_program()).is_same(again.session().get_program())
	for n: Dictionary in draft["main"] as Array:
		var v: BlockView = ed.block_view(String(n["node_id"]))
		assert_object(v).override_failure_message("no block view for %s" % n["node_id"]).is_not_null()
		assert_bool(v.is_visible_in_tree()).override_failure_message("block %s is not visible" % n["node_id"]).is_true()
		assert_str(String(v.block_id)).is_equal(String(n["block_id"]))
		assert_bool(ed.get_global_rect().intersects(v.head.get_global_rect())).is_true()    # 편집기 칸 안에 그려짐
	var errs2: Array[Dictionary] = again.sh.mem_log.unconsumed_errors()
	await again.close()
	assert_array(errs2).is_empty()


## 실제 셸(퍼즐 화면) — 이 suite의 저장 루트(FileSaveStorage)·FakeClock을 같이 쓴다
func _shell_overrides() -> Dictionary:
	var p := FakePlatform.new()
	p.preferred_locale = "ko"
	return {"config": TestServices.default_config(ROOT), "clock": _clock, "save_storage": FileSaveStorage.new(ROOT, _clock.sleep_ms),
			"platform": p}


