extends GdUnitTestSuite
## IT-SL-01·02·03(TEST_PLAN §3.7) = **원형**(P4-I2 — PHASE4_PLAN 부록 B-1 · TEST_PLAN §5.7 VR-4). 원형 입력:
##   IT-SL-01 = 실제 W1 s01~s03를 ★3 기준 해답으로 진행(공개 흐름: GameManager T5·T6·T7·T10·T11·T16 · MissionService.accept · 세션 실행 → 평가 사슬) →
##     같은 저장 루트로 다시 조립 → 별·코인·XP·미션·초안·업적·통계 같음.
##   IT-SL-02 = 그 진행이 남긴 last_location {adventure_island, NpcLumi}(m01 끝 「다음」 T10 → 루미 마커 — E-13) + 설정 en·ui_scale 1.25 → 실제 셸로 다시
##     조립 → 「이어하기」(T3) → 실제 SceneManager HUB 경로 → W1 허브, 보코 = NpcLumi 앞 WorldHubController.ANCHOR_STAND_OFF(마커 앞쪽 수평 거리 —
##     상수 그대로 비교: 1.6 → 1.2 m, P4-I2 N-I2-01)에서 루미를 봄 · en·배율 적용.
##   IT-SL-03 = 실제 W1 허브 → 모험 게시판(스테이지 선택) → s01 타일 → 미션 패널 「시작!」 → 퍼즐에서 블록을 넣고 「섬으로」(T11 — close_stage 초안 저장)
##     → 같은 저장 루트로 다시 조립 → 같은 길로 들어가면 세션 프로그램 = 초안, 편집기에 그 블록들.
## 진행·저장은 공개 API로만 만든다(VR-2 — 저장 문서·SaveData를 꾸미지 않는다). IT-SL-01·02의 첫 실행은 화면 없이 서비스로 돈다 — SceneManager 자리는
##   flow_support가 on_route_finished로 대신하고(§5.14.2 "SceneManager가 부른다"), 허브가 첫 진입에 부르는 ProgressionService.mark_world_entered를 허브 대신
##   부른다(같은 공개 경로). 실행 = 세션 컨트롤러 + 제품 InstantPresenter(flow_support.play — 편집 연산으로 해답을 넣음).
## **실물**: FileSaveStorage(user://test/it_sl_flow/ — DT-5) · SaveManager·SettingsService·LocalizationManager·GodotTranslationAdapter·CoreDataLoader·
##   ModuleService·ResModuleSource(실제 W1 res://modules)·WorldManager·StageManager·StageOutcomeService·ProgressionService·MissionService·GameManager ·
##   IT-SL-02·03은 실제 셸(App.boot·SceneManager HUB·PUZZLE·UIManager·허브·스테이지 선택·미션 패널·퍼즐 화면). **대역**: FakeClock·FakePlatform·MemoryLogSink.
## **P4-G 단계 3 — IT-SL-09·10(원형, 실제 W1)**: 09 = 실제 셸(P4 흐름 셸 — 월드맵 → W1 허브 → s01 퍼즐, 기준 해답을 실행 단추로) + FileSaveStorage
##   (user://test/it_sl_09/), 결과 연출(ENDING) 중 GameManager.request_quit(T16) → 같은 루트로 다시 조립. 10 = 바깥 하네스
##   tests/integration/save/kill_harness.sh(실제 게임 프로세스 · 격리 HOME · SIGKILL — 개발용 월드 런처 인수 + --dev-solve). 대역: FakeClock·
##   FakePlatform(09 — 종료 요청 기록)·MemoryLogSink. (계획 표 밖) "P3 모양" 개발 저장 견본(tests/fixtures/saves/v1/p3_dev_shape.json) →
##   실제 W1만 설치: 이어하기 대체 = 월드맵(SV-7) · 주인 없는 기록 보존·쉬는 중 카드·별 총계·열린 월드(SV-1~4).

const Flow = preload("res://tests/integration/save/flow_support.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Puzzle = preload("res://tests/integration/coding/puzzle_screen_support.gd")
const P4Shell = preload("res://tests/support/p4_shell.gd")
const ROOT: String = "user://test/it_sl_flow/"
const ROOT_09: String = "user://test/it_sl_09/"
const KILL_HARNESS: String = "tests/integration/save/kill_harness.sh"
const P3_SAVE: String = "res://tests/fixtures/saves/v1/p3_dev_shape.json"
const W1: StringName = &"adventure_island"
const S01: StringName = &"adventure_island.s01"
const S02: StringName = &"adventure_island.s02"
const S03: StringName = &"adventure_island.s03"
const S04: StringName = &"adventure_island.s04"
const M01: StringName = &"adventure_island.m01"
const M02: StringName = &"adventure_island.m02"
const LUMI: StringName = &"adventure_island.npc_lumi"
## 루미의 허브 마커(world.json npcs[].hub_anchor — E-13)
const LUMI_MARKER: StringName = &"NpcLumi"
const W1_HUB_SCENE: String = "res://modules/adventure_island/scenes/hub.tscn"

var _clock: FakeClock
var _log: MemoryLogSink
var _live: Array[AppServices] = []
## _enter_via_stage_select가 Esc로 건너뛴 첫 진입 오프닝 수
var _openings_skipped: int = 0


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


static func _w1_sources() -> Array:
	return [ResModuleSource.new(Flow.W1_ROOT)]


func _build() -> AppServices:
	var s: AppServices = Flow.services_for(ROOT, _clock, _log, {"module_sources": _w1_sources()})
	_live.append(s)
	return s


## 지금 세션(그 스테이지)을 ★3 기준 해답으로 끝까지(평가 사슬 그대로) → 성공이면 그 편집 원본(close_stage가 초안으로 남길 것)
func _play_reference(s: AppServices, stage_id: StringName) -> Dictionary:
	var session: StageSession = s.stage_manager.get_session()
	assert_object(session).override_failure_message("no session for %s" % stage_id).is_not_null()
	assert_str(String(session.stage.stage_id)).is_equal(String(stage_id))
	var ref: Dictionary = Flow.reference_program(s.worlds, stage_id)
	assert_bool(ref.is_empty()).override_failure_message("%s has no 3-star reference solution" % stage_id).is_false()
	var rep: RunReport = Flow.play(session, ref)
	assert_object(rep).override_failure_message("%s run did not end" % stage_id).is_not_null()
	assert_object(rep.failure).override_failure_message("%s failed: %s" % [stage_id,
			rep.failure.to_dict() if rep.failure != null else {}]).is_null()
	assert_int(s.game.get_state()).override_failure_message("%s not in RESULT" % stage_id).is_equal(GameState.Flow.RESULT)   # T8
	return session.get_program().to_dict()


## 첫 실행(서비스 + 제품 흐름, SceneManager 자리 = flow_support): 메인 메뉴 → 월드맵(T5) → W1 허브(T6) → 루미의 m01 수락(미션 패널 「시작!」과 같은 길 —
## MissionService.accept → GameManager.enter_stage T7) → s01 ★3 → 「다음」(T10) s02 ★3 → 「다음」(T10 — m01 끝 = 허브 루미 마커 NpcLumi) → m02 수락 →
## s03 ★3 → 「섬으로」(T11 — 허브 NpcLumi) → 설정(en·배율 1.25·음악 0.3) → 끝내기(T16 — flush 후 종료).
## 돌려주는 값 = 끝난 뒤의 저장 문서·설정 문서 + 평가 사슬이 준 RewardGrant들 + 스테이지별 편집 원본(초안 비교 기준)
func _first_run() -> Dictionary:
	var s: AppServices = _build()
	var r: SaveLoadResult = Flow.boot(s)
	assert_str(String(r.status)).is_equal("created_new")
	assert_bool(s.worlds.has_world(W1)).override_failure_message(str(s.modules.get_report().to_dict())).is_true()
	var flow := Flow.new()
	flow.attach(s.game)
	var grants: Array[RewardGrant] = []
	s.stage_manager.stage_evaluated.connect(func(res: StageResult, g: RewardGrant) -> void:
		if res != null and res.success:
			grants.append(g))
	var programs: Dictionary = {}
	s.game.start()
	assert_int(s.game.get_state()).is_equal(GameState.Flow.MAIN_MENU)
	assert_bool(s.game.open_world_map().ok).is_true()
	var entered: Result = s.game.enter_world(W1)
	assert_bool(entered.ok).override_failure_message(str(entered.to_dict())).is_true()
	assert_int(s.game.get_state()).is_equal(GameState.Flow.HUB)
	# 허브 자리: P4 허브는 들어올 때 첫 진입을 기록한다(WorldHubController 진입 흐름 → ProgressionService.mark_world_entered — P4-H) — 같은 공개 경로
	assert_bool(s.progression.mark_world_entered(W1)).is_true()
	# m01(루미): s01 → s02
	assert_bool(s.missions.accept(M01).ok).is_true()
	assert_bool(s.game.enter_stage(S01).ok).is_true()
	assert_int(s.game.get_state()).is_equal(GameState.Flow.PUZZLE)
	programs[S01] = _play_reference(s, S01)
	assert_bool(s.game.next_stage().ok).is_true()                                       # T10 — 같은 미션 다음
	assert_int(s.game.get_state()).is_equal(GameState.Flow.PUZZLE)
	programs[S02] = _play_reference(s, S02)
	assert_bool(s.game.next_stage().ok).is_true()                                       # T10 — 미션 끝 → 허브(루미 마커) + outro
	assert_int(s.game.get_state()).is_equal(GameState.Flow.HUB)
	var to_hub: Route = flow.routes[flow.routes.size() - 1]
	assert_str(String(to_hub.anchor)).is_equal(String(LUMI_MARKER))
	assert_str(String(to_hub.args.get("outro_mission", ""))).is_equal(String(M01))
	# m02(루미의 다음 미션): s03 → 「섬으로」
	assert_str(String(s.missions.get_offer(LUMI).mission.mission_id)).is_equal(String(M02))
	assert_bool(s.missions.accept(M02).ok).is_true()
	assert_bool(s.game.enter_stage(S03).ok).is_true()
	programs[S03] = _play_reference(s, S03)
	assert_bool(s.game.leave_stage(Route.Kind.HUB).ok).is_true()                        # T11 — 떠나온 마커(NpcLumi)
	assert_int(s.game.get_state()).is_equal(GameState.Flow.HUB)
	assert_int(grants.size()).is_equal(3)
	assert_bool(s.settings.set_locale("en").ok).is_true()
	assert_bool(s.settings.set_value(&"display", &"ui_scale_auto", false).ok).is_true()
	assert_bool(s.settings.set_value(&"display", &"ui_scale", 1.25).ok).is_true()
	assert_bool(s.settings.set_value(&"audio", &"music", 0.3).ok).is_true()
	s.game.request_quit()   # T16: close_stage → flush(더러운 진행) → 잠금 해제 → request_quit(0)
	assert_array((s.platform as FakePlatform).quit_calls).is_equal([0])
	var out: Dictionary = {"save": s.save.get_data().to_dict(), "settings": s.settings.get_settings().to_dict(), "grants": grants,
			"programs": programs}
	Flow.dispose(s)
	return out


## @test-id IT-SL-01
## 원형 입력 = 실제 W1 s01~s03 ★3 기준 해답 진행(공개 흐름) → 서비스 폐기 → 같은 루트(FileSaveStorage)로 다시 조립
func test_progress_round_trip_through_rebuild() -> void:
	var before: Dictionary = _first_run()
	# 서비스 폐기 → 같은 루트로 다시 조립
	var s: AppServices = _build()
	var r: SaveLoadResult = Flow.boot(s)
	assert_str(String(r.status)).is_equal("loaded")
	assert_array(r.errors).is_empty()
	var after: Dictionary = s.save.get_data().to_dict()
	# 문서 전체가 같다(별·코인·XP·미션·초안·업적·통계·마지막 장소)
	assert_dict(after).is_equal(before["save"])
	assert_dict(s.settings.get_settings().to_dict()).is_equal(before["settings"])
	# 기본값끼리가 아니다 — 첫 실행이 공개 흐름으로 만든 진행이 그대로 되살아났다
	var view: ProgressView = s.save.get_progress_view()
	var coins: int = 0
	var xp: int = 0
	var achievements: Array = []
	for g: RewardGrant in before["grants"] as Array[RewardGrant]:
		coins += g.coins
		xp += g.xp
		achievements.append_array(Array(g.achievements))
	# (P6-PR — DATA_MODEL §11.1 규칙 11 · PS-5) 실행 시작 때 받은 업적(평가 사슬 밖 — core.ach_first_run)도 진행의 일부다
	assert_bool(view.has_achievement(&"core.ach_first_run")).is_true()
	coins += int(s.progression.get_achievement(&"core.ach_first_run").reward.get("coins", 0))
	achievements.append("core.ach_first_run")
	var programs: Dictionary = before["programs"]
	for sid: StringName in [S01, S02, S03]:
		assert_bool(view.is_stage_completed(sid)).override_failure_message(String(sid)).is_true()
		assert_int(view.get_stage_best_stars(sid)).override_failure_message(String(sid)).is_equal(3)          # 별
		assert_int(view.get_stage_attempts(sid)).override_failure_message(String(sid)).is_equal(1)
		assert_bool(view.has_draft(sid)).override_failure_message(String(sid)).is_true()                      # 초안
		# 초안 = 그 스테이지에서 아이가 만든 편집 원본(JSON 값으로 비교 — 저장 문서는 JSON이라 수 1과 1.0이 같은 값: 시작 프로그램이 있는 s02의 편집 원본은
		# schema_version을 스테이지 JSON의 1.0 그대로 들고, 저장한 초안은 정수 1로 정규화돼 있다)
		assert_dict(_json_value(s.save.get_draft(sid))).override_failure_message(String(sid)).is_equal(_json_value(programs[sid]))
	assert_int(view.total_stars()).is_equal(9)
	assert_int(coins).is_greater(0)
	assert_int(view.get_coins()).is_equal(coins)                                        # 코인 = 평가 사슬이 준 보상 합 + 실행 시작 업적(P6)
	assert_int(xp).is_greater(0)
	assert_int(view.get_xp_total()).is_equal(xp)                                        # XP
	assert_str(String(view.get_mission_state(M01))).is_equal("completed")              # 미션
	assert_str(String(view.get_mission_state(M02))).is_equal("accepted")
	assert_str(String(view.get_mission_record(M02).get("current_stage_id", ""))).is_equal(String(S04))
	assert_array(Array(view.get_achievement_ids())).contains_exactly_in_any_order(achievements)   # 업적(받은 것 그대로)
	assert_int(view.get_stat(&"runs_total")).is_equal(3)                               # 통계
	var loc: Dictionary = view.get_last_location()
	assert_str(String(loc.get("world_id", ""))).is_equal(String(W1))
	assert_str(String(loc.get("anchor", ""))).is_equal(String(LUMI_MARKER))
	assert_str(String(loc.get("stage_id", ""))).is_equal("")


## JSON 값(수는 모두 JSON 수 — 정수·실수 표기 차이 없음)
static func _json_value(d: Dictionary) -> Dictionary:
	return JSON.parse_string(JSON.stringify(d)) as Dictionary


## @test-id IT-SL-02
## 원형 입력 = 첫 실행(IT-SL-01과 같은 공개 흐름)이 남긴 last_location {adventure_island, NpcLumi} + 설정 en·ui_scale 1.25 → 실제 셸로 다시 조립 →
## 메인 메뉴 「이어하기」 → 실제 SceneManager HUB 경로로 W1 허브 · 보코가 루미 마커 앞(ANCHOR_STAND_OFF)에서 루미를 봄
func test_screen_state_restored_on_continue() -> void:
	_first_run()
	# 다시 조립 — 실제 셸(App.boot)로: 언어·배율이 부팅 때 적용되는가
	var sh := ShellFixture.new()
	var p := FakePlatform.new()
	p.preferred_locale = "ko"   # OS 언어는 ko — 저장된 설정 en이 이겨야 한다
	# 창 1920×1080으로 부팅(자동 배율 1.0 — 저장한 수동 1.25가 결과를 바꾸는 조건. headless 창 1280×720이면 자동이 이미 1.5라 구별 못 함, B-12)
	await sh.open(self, {"services": Flow.services_for(ROOT, _clock, _log, {"platform": p, "real_assets": true,
			"module_sources": _w1_sources()}), "window_size": Vector2i(1920, 1080)})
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
	# 이어 하기의 근거(마지막 장소) = 첫 실행이 공개 흐름으로 남긴 W1 허브 루미 마커
	var loc: Dictionary = sh.services.save.get_progress_view().get_last_location()
	assert_str(String(loc.get("world_id", ""))).is_equal(String(W1))
	assert_str(String(loc.get("anchor", ""))).is_equal(String(LUMI_MARKER))
	# 「이어하기」(메인 메뉴 주 단추 — 진행 있음) → T3 → 실제 SceneManager HUB 경로
	assert_str(String(sh.ui().top_screen_id())).is_equal("main_menu")
	var cont: Button = sh.ui().get_top_screen().find_child("Continue", true, false) as Button
	assert_object(cont).override_failure_message("main menu has no Continue button").is_not_null()
	assert_bool(cont.is_visible_in_tree()).is_true()
	cont.pressed.emit()
	await sh.idle()
	assert_int(sh.services.game.get_state()).is_equal(GameState.Flow.HUB)
	var route: Route = sh.scenes().get_current_route()
	assert_int(route.kind).is_equal(Route.Kind.HUB)
	assert_str(String(route.reason)).is_equal("continue")
	assert_str(String(route.world_id)).is_equal(String(W1))
	assert_str(String(route.anchor)).is_equal(String(LUMI_MARKER))
	var hub: WorldHubController = sh.scenes().get_current_content() as WorldHubController
	assert_object(hub).override_failure_message("continue did not reach the hub").is_not_null()
	assert_str(hub.get_content().scene_file_path).is_equal(W1_HUB_SCENE)
	assert_str(String(sh.ui().top_screen_id())).is_equal("explore_hud")
	await sh.frames(2)
	# 보코 = 그 마커 앞 ANCHOR_STAND_OFF(마커 앞쪽 수평 방향)에서 마커(루미) 쪽을 봄
	var marker: Node3D = hub.get_content().find_child(String(LUMI_MARKER), true, false) as Node3D
	assert_object(marker).is_not_null()
	var fwd: Vector3 = -marker.global_basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var want: Vector3 = marker.global_position + fwd * WorldHubController.ANCHOR_STAND_OFF
	var pos: Vector3 = hub.get_player().global_position
	var flat := Vector3(pos.x - marker.global_position.x, 0.0, pos.z - marker.global_position.z)
	assert_float(flat.length()).override_failure_message("Boko %s, marker %s" % [pos, marker.global_position]) \
			.is_equal_approx(WorldHubController.ANCHOR_STAND_OFF, 0.05)
	assert_float(Vector2(pos.x - want.x, pos.z - want.z).length()).override_failure_message("Boko %s, expected %s" % [pos, want]).is_less(0.05)
	assert_float(hub.get_player().get_facing().dot(-flat.normalized())).is_greater(0.99)   # 루미 쪽을 본다
	assert_object(hub.get_npc(LUMI)).is_not_null()
	# 허브에서도 언어·배율 그대로
	assert_str(TranslationServer.get_locale()).is_equal("en")
	assert_float(sh.ui().get_ui_scale()).is_equal_approx(1.25, 0.001)
	await sh.close()
	assert_float(get_window().content_scale_factor).is_equal_approx(1.0, 0.001)   # UIManager가 원래 배율로 되돌림


## P4 흐름 셸에서 실제 W1의 그 스테이지로: 허브(T5 → T6) → (첫 진입 오프닝이면 아이의 Esc로 건너뜀 — WF-01 §3) → 모험 게시판 상호작용(BOARD_TARGET →
## 스테이지 선택 stage_select) → 그 타일 → 미션 패널 「시작!」(처음이면 MissionService.accept → GameManager.enter_stage T7) → 실제 SceneManager PUZZLE.
## 도착 = true(그 스테이지의 퍼즐 화면 — p.screen 설정)
func _enter_via_stage_select(p: P4Shell, stage_id: StringName) -> bool:
	if not await p.enter_world(P4Shell.W1):
		return false
	var hub: WorldHubController = p.hub()
	await p.idle()
	if hub.get_busy() == &"cutscene":
		_openings_skipped += 1
		if not p.sh.input().trigger(&"ui_back"):
			return false
		if not await p.wait_until(func() -> bool: return hub.get_busy() != &"cutscene"):
			return false
		await p.idle()
	hub.get_player().interacted.emit(WorldHubController.BOARD_TARGET)              # 게시판 앞에서 상호작용 키(허브 디스패치 그대로)
	await p.sh.frames(2)
	var select: StageSelectScreen = p.sh.ui().get_top_screen() as StageSelectScreen
	if select == null or not select.is_enterable(stage_id):
		return false
	select.press_tile(stage_id)
	await p.sh.frames(2)
	var panel: MissionPanel = p.sh.ui().get_top_screen() as MissionPanel
	if panel == null:
		return false
	var start: Button = panel.find_child("Start", true, false) as Button
	if start == null or start.disabled:
		return false
	start.pressed.emit()
	await p.idle()
	p.screen = p.sh.ui().get_top_screen() as CodingEditorScreen
	if p.screen == null or p.stage() == null or p.session() == null:
		return false
	p.stage().get_camera_rig().skip_intro()
	await p.sh.frames(2)
	return p.session().stage.stage_id == stage_id


## @test-id IT-SL-03
## 원형 입력 = 실제 W1 허브 → 스테이지 선택 타일 → 미션 패널 「시작!」 → s01 퍼즐(블록을 넣고 「섬으로」 — 초안 저장) → 같은 저장 루트로 다시 조립 → 같은 길
func test_draft_restored_on_stage_enter() -> void:
	# ① 첫 실행: 퍼즐 화면에서 블록을 넣는다(편집 연산 — 편집기와 같은 길) → 「섬으로」(T11) = close_stage가 초안 저장(put_draft + save_now)
	var first := P4Shell.new()
	await first.open(self, _shell_overrides())
	first.mark_stage_guides_seen(S01)                       # 안내 카드·튜토리얼을 이미 본 아이(이 시험은 초안을 본다 — 안내 = P4-R 시험)
	_openings_skipped = 0
	assert_bool(await _enter_via_stage_select(first, S01)).override_failure_message("puzzle screen did not open (%s)" % str(
			first.transitions)).is_true()
	assert_str(String(first.services().missions.get_offer(LUMI).state)).is_equal("accepted")   # 「시작!」이 수락했다
	assert_int(_openings_skipped).is_equal(1)                                           # 첫 진입 = 오프닝(Esc로 건너뜀)
	Puzzle.set_program(first.session(), Flow.reference_program(first.services().worlds, S01, 2))   # 블록 3개
	await first.sh.frames(2)
	var draft: Dictionary = first.session().get_program().to_dict()
	assert_int(first.screen.editor.block_count()).is_equal(3)
	assert_bool(first.game().leave_stage(Route.Kind.HUB).ok).is_true()
	await first.idle()
	assert_int(first.flow()).is_equal(GameState.Flow.HUB)
	assert_dict(first.services().save.get_draft(S01)).is_equal(draft)
	var errs1: Array[Dictionary] = first.sh.mem_log.unconsumed_errors()
	await first.close()
	assert_array(errs1).is_empty()
	# ② 다시 조립(같은 저장 루트) → 같은 길(허브 → 스테이지 선택 → 미션 패널 「시작!」)로 초안이 있는 스테이지 진입
	var again := P4Shell.new()
	await again.open(self, _shell_overrides())
	assert_bool(again.services().stage_manager.get_stage_card(S01).has_draft).is_true()
	assert_bool(await _enter_via_stage_select(again, S01)).override_failure_message("puzzle screen did not open (second run %s)" % str(
			again.transitions)).is_true()
	assert_dict(again.session().get_program().to_dict()).is_equal(draft)               # 세션 프로그램 = 저장된 초안
	assert_int(_openings_skipped).is_equal(1)                                           # 다시 조립 뒤 = 이미 들어온 섬(오프닝 없음 — 첫 진입 기록도 저장됨)
	# 퍼즐 화면에 블록으로 보인다(편집기 BlockView — 노드마다 · 블록 수 칩)
	var ed: BlockEditor = again.screen.editor
	assert_int(ed.block_count()).is_equal(3)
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


## 실제 셸(P4 흐름 셸 — 실제 W1) — 이 suite의 저장 루트(FileSaveStorage)·FakeClock을 같이 쓴다
func _shell_overrides() -> Dictionary:
	var p := FakePlatform.new()
	p.preferred_locale = "ko"
	return {"config": TestServices.default_config(ROOT), "clock": _clock, "save_storage": FileSaveStorage.new(ROOT, _clock.sleep_ms),
			"platform": p}


## 같은 루트·실제 W1로 다시 조립(화면 밖 부팅 단계 §6.1 — flow_support와 같은 순서)
func _rebuild_w1(root: String) -> AppServices:
	var s: AppServices = TestServices.build({"config": TestServices.default_config(root), "clock": _clock,
			"save_storage": FileSaveStorage.new(root, _clock.sleep_ms), "module_sources": [ResModuleSource.new(P4Shell.W1_ROOT)],
			"real_catalogs": true, "log": _log})
	_live.append(s)
	return s


## @test-id IT-SL-09
## 스테이지 성공 → **결과 연출(ENDING) 중** GameManager.request_quit()(T16) → 같은 저장 루트로 다시 조립: 그 스테이지 성공·별·코인·XP·미션 진행이
## 있음, 보상 1회(= 평가 사슬이 준 RewardGrant 그대로), 저장 손상 0(loaded · corrupt 보관 0 · .tmp 0) — QD-12 확정·저장이 연출보다 먼저, R3 AR3-004
func test_quit_during_ending_then_relaunch() -> void:
	SubprocessRunner.fresh_dir("test/it_sl_09")
	var platform := FakePlatform.new()
	var p := P4Shell.new()
	await p.open(self, {"config": TestServices.default_config(ROOT_09), "clock": _clock, "platform": platform,
			"save_storage": FileSaveStorage.new(ROOT_09, _clock.sleep_ms), "log": _log})
	assert_bool(await p.enter_world(P4Shell.W1)).override_failure_message(str(p.transitions)).is_true()
	assert_bool(await p.enter_stage(P4Shell.W1_S01, p.reference_program(P4Shell.W1_S01))).is_true()
	var grants: Array[RewardGrant] = []
	p.services().stage_manager.stage_evaluated.connect(func(r: StageResult, g: RewardGrant) -> void:
		if r != null and r.success:
			grants.append(g))
	var ended: Array[bool] = [false]
	p.on_ending(func() -> void: ended[0] = true)
	var finished: Array[int] = [0]
	p.session().run_finished.connect(func(_r: RunReport) -> void: finished[0] += 1)
	p.press_run()
	assert_bool(await p.wait_until(func() -> bool: return ended[0])).override_failure_message("never reached ENDING (%s)" % p.state_name()).is_true()
	assert_int(p.controller().get_state()).override_failure_message("quit must happen during the outcome presentation").is_equal(
			ExecutionController.State.ENDING)
	assert_int(finished[0]).is_equal(0)
	assert_int(grants.size()).is_equal(1)
	var grant: RewardGrant = grants[0]
	p.game().request_quit()                                                         # T16 — 창 닫기와 같은 길
	assert_array(platform.quit_calls).is_equal([0])
	assert_int(finished[0]).is_equal(1)                                              # close가 연출을 끊고 run_finished 1회(EC-END2)
	var at_quit: Dictionary = p.services().save.get_data().to_dict()
	await p.close()
	# 다시 조립(같은 루트)
	var s: AppServices = _rebuild_w1(ROOT_09)
	s.localization.load_core_catalogs()
	s.modules.discover_all()
	var r: SaveLoadResult = s.save.load_or_create()
	assert_str(String(r.status)).is_equal("loaded")
	assert_array(r.errors).is_empty()
	var view: ProgressView = s.save.get_progress_view()
	assert_bool(view.is_stage_completed(P4Shell.W1_S01)).is_true()
	assert_int(view.get_stage_best_stars(P4Shell.W1_S01)).is_equal(3)
	var run_start_coins: int = int(s.progression.get_achievement(&"core.ach_first_run").reward.get("coins", 0)) \
			if view.has_achievement(&"core.ach_first_run") else 0                           # (P6-PR — 규칙 11) 실행 시작 업적
	assert_int(view.get_coins()).is_equal(grant.coins + run_start_coins)            # 보상 1회(처음 0에서)
	assert_int(view.get_xp_total()).is_equal(grant.xp)
	assert_int(grant.coins).is_greater(0)
	var mission: StringName = s.worlds.get_stage(P4Shell.W1_S01).mission_id
	assert_str(String(view.get_mission_state(mission))).is_equal(String((at_quit["progress"]["missions"] as Dictionary)[String(mission)]["state"]))
	assert_dict(s.save.get_data().to_dict()["progress"]["stages"]).is_equal(at_quit["progress"]["stages"])
	var names: PackedStringArray = DirAccess.get_files_at(ProjectSettings.globalize_path(ROOT_09 + "saves"))
	for n: String in names:
		assert_bool(n.contains("corrupt") or n.ends_with(".tmp")).override_failure_message("damaged save files: %s" % names).is_false()
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(ROOT_09))


## @test-id IT-SL-10
## 바깥 하네스(kill_harness.sh ending — 실제 게임 프로세스·격리 HOME·외부 시간 제한)가 성공 저장 로그 줄(save INFO saved, 사유 stage_success) 직후·
## 결과 연출 중에 SIGKILL → 다시 실행: 성공 기록 있음, 손상 0(원자적 저장 — ADR-0007), 보상 중복 0(끝까지 돈 대조 실행과 진행이 같다)
func test_kill_during_ending_then_relaunch() -> void:
	var base: String = SubprocessRunner.fresh_dir("test/it_sl_10")
	var argv := PackedStringArray(["/bin/bash", SubprocessRunner.repo_root() + "/" + KILL_HARNESS, "ending", "--home", base.path_join("home"),
			"--out", base.path_join("out")])
	var r: Dictionary = SubprocessRunner.run(argv, 360)
	var out: String = String(r["output"])
	var result: PackedStringArray = SubprocessRunner.lines_with_prefix(out, "KILL_HARNESS RESULT:")
	assert_int(result.size()).override_failure_message(out).is_equal(1)
	assert_str(result[0]).override_failure_message(out).starts_with("KILL_HARNESS RESULT: PASS mode=ending")
	assert_int(int(r["exit"])).override_failure_message(out).is_equal(0)
	# 핵심 판정이 실제로 돌았는지(표식이 빠진 거짓 통과 방지)
	for name: String in ["a_killed_after_success_save", "a_killed_during_ending", "a_save_intact", "a_success_on_disk", "b_loaded",
			"no_corruption", "b_success_kept", "reward_once"]:
		assert_int(SubprocessRunner.lines_with_prefix(out, "KILL_HARNESS CHECK %s PASS" % name).size()).override_failure_message(out).is_equal(1)
	SubprocessRunner.remove_tree(base)


# (계획 표 밖 — P4-G 단계 3, PHASE4_PLAN 위험 "저장 내용") "P3 모양" 개발 저장(견본 모듈 engine_lab·alpha_world 기록 + 시험 씬 퍼즐 위치·초안)을
# 실제 W1만 설치된 셸로 부팅 → 「이어하기」(T3) = 월드맵(SV-7 — 미등록 월드의 stage_id·초안은 무시) · 주인 없는 기록: 쉬는 중 카드·별 수(SV-2) ·
# 별 총계에 포함(SV-3) · 열린 월드 유지(SV-4) · 저장 왕복 뒤에도 기록·초안 그대로(SV-1)
func test_p3_shaped_dev_save_continues_to_world_map() -> void:
	var p := P4Shell.new()
	await p.open(self, {"log": _log}, [P4Shell.W1_ROOT], FileAccess.get_file_as_string(P3_SAVE))
	var s: AppServices = p.services()
	assert_bool(s.game.has_save()).is_true()
	assert_bool(s.game.is_first_run()).is_false()
	var view: ProgressView = s.save.get_progress_view()
	assert_int(view.total_stars()).is_equal(5)                                       # SV-3 — 주인 없는 기록 포함
	var res: Result = s.game.continue_game()
	assert_bool(res.ok).is_true()
	assert_int((res.value as Route).kind).is_equal(Route.Kind.WORLD_MAP)              # SV-7
	await p.idle()
	assert_int(p.flow()).is_equal(GameState.Flow.WORLD_MAP)
	assert_object(s.stage_manager.get_session()).is_null()                           # 미등록 월드의 초안 스테이지를 열지 않음
	var cards: Dictionary = {}
	for c: WorldCard in s.world_manager.list_world_cards():
		cards[String(c.world_id)] = c
	# (P5-T) 등록 월드 = res://modules 열거(P4 = W1 · P5 = W1~W4 · G-3 리허설 +1) + 저장에만 있는 쉬는 섬 둘 — 고정 목록이면 콘텐츠 병합 때 깨진다(G-1)
	var want: Array = Array(TestModuleRoots.real_ids()) + ["engine_lab", "alpha_world"]
	assert_array(cards.keys()).contains_exactly_in_any_order(want)
	assert_str(String((cards["adventure_island"] as WorldCard).state)).is_equal("open")
	assert_str(String((cards["engine_lab"] as WorldCard).state)).is_equal("resting")   # SV-2
	assert_int((cards["engine_lab"] as WorldCard).stars_earned).is_equal(5)
	assert_bool((cards["engine_lab"] as WorldCard).unlock.unlocked).is_true()          # SV-4
	assert_int(s.save.save_now(&"p3_shape")).is_equal(OK)                            # SV-1 — 다시 써도 지우지 않는다
	var doc: Dictionary = s.save.get_data().to_dict()
	for sid: String in ["engine_lab.s01", "engine_lab.s02", "alpha_world.s01"]:
		assert_bool((doc["progress"]["stages"] as Dictionary).has(sid)).override_failure_message(sid).is_true()
	assert_bool((doc["drafts"] as Dictionary).has("engine_lab.s03")).is_true()
	assert_bool(bool(doc["progress"]["worlds"]["engine_lab"]["unlocked"])).is_true()
	_log.consume(BokoLog.Level.WARN, &"scene")
	await p.close()


