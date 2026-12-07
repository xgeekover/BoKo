extends GdUnitTestSuite
## IT-LO-01·03·04(TEST_PLAN §3.8 — P1-E 몫; IT-LO-05·07·08은 P1-C test_localization_flow.gd). 열린 화면에서 언어 전환·저장·다시 조립.
## **실물**: 셸 전부(App.boot·SceneManager·UIManager·메인 메뉴·설정·시험 씬) + SettingsService·LocalizationManager·GodotTranslationAdapter
##   (TranslationServer 자동 번역)·CoreDataLoader(실제 Core 카탈로그) · IT-LO-04는 FileSaveStorage(user://test/it_lo/ — DT-5).
## **대역**: TestServices(FakeClock·FakePlatform·MemoryLogSink, IT-LO-01·03은 InMemorySaveStorage). DT-6: 끝에 로케일 ko·번역 등록 해제.
## IT-LO-03 = **원형**(P3 — TEST_PLAN §5.7 VR-4, P3-H 단계 4가 P1 변형을 원형 입력으로 바꿈): "실행 중" = 실제 퍼즐 화면(셸 SceneManager PUZZLE
##   경로 — 견본 모듈 engine_lab.s01, 시험 씬 T7 C-4)에서 코딩 엔진이 프로그램을 실행하는 중(보코가 걷고 "앗!" 경고 말풍선이 떠 있는 동안).
##   기대(§3.8 표) = 명령열·결과가 전환 없는 기준(HeadlessRunner)과 같음(ARCHITECTURE §6.6 — 엔진은 키만), 세션·편집 원본·저장·흐름·씬 그대로,
##   말풍선(LocText) 문장만 새 언어로. 퍼즐 화면 = tests/integration/coding/puzzle_screen_support.gd.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Flow = preload("res://tests/integration/save/flow_support.gd")
const Puzzle = preload("res://tests/integration/coding/puzzle_screen_support.gd")
const HANGUL_RE: String = "[\\x{AC00}-\\x{D7A3}]"
const KEY_RE: String = "^[a-z0-9_]+(\\.[a-z0-9_]+)+$"
## 두 로케일에서 같은 글자가 정상인 키(UI_UX_SPEC §9.3 L-5 허용 목록: 제품명·핵심 메시지·숫자)
const SAME_IN_ALL_LOCALES: Array[String] = ["core.brand.product_name", "core.brand.message", "core.ui.menu.version"]
const ROOT: String = "user://test/it_lo/"

var _shells: Array = []
var _re := RegEx.new()


func before_test() -> void:
	_re.compile(KEY_RE)


func after_test() -> void:
	for sh: Variant in _shells:
		await (sh as ShellFixture).close()
		assert_array((sh as ShellFixture).mem_log.unconsumed_errors()).is_empty()
	_shells.clear()
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(ROOT))


func _open(overrides: Dictionary = {}) -> ShellFixture:
	var sh := ShellFixture.new()
	_shells.append(sh)
	var o: Dictionary = overrides.duplicate()
	if not o.has("platform"):
		var p := FakePlatform.new()
		p.preferred_locale = "ko"
		o["platform"] = p
	await sh.open(self, o)
	return sh


func _by_path(texts: Array[Dictionary]) -> Dictionary:
	var out: Dictionary = {}
	for d: Dictionary in texts:
		out[d["path"]] = d
	return out


func _raw_keys(texts: Array[Dictionary]) -> Array:
	var shown: Array = []
	for d: Dictionary in texts:
		# 버전 "v0.1.0"은 키 정규식에 걸리지만 키가 아니다(LocText core.ui.menu.version의 결과) — 키에서 만든 문장은 그 키로 판정
		if String(d["key"]) == "core.ui.menu.version":
			continue
		if _re.search(String(d["shown"])) != null:
			shown.append(d["shown"])
	return shown


## @test-id IT-LO-01
func test_switch_updates_open_screen() -> void:
	var sh: ShellFixture = await _open()
	assert_str(sh.services.localization.get_locale()).is_equal("ko")
	var screen: Control = sh.ui().get_top_screen()
	assert_str(String(sh.ui().top_screen_id())).is_equal("main_menu")
	var ko: Array[Dictionary] = ShellFixture.visible_texts(screen)
	assert_int(ko.size()).is_greater_equal(6)
	assert_array(_raw_keys(ko)).is_empty()
	# 메인 메뉴가 열린 채 ko → en(설정 저장 경로 그대로 — SettingsService.set_locale)
	assert_bool(sh.services.settings.set_locale("en").ok).is_true()
	await sh.frames(2)
	assert_bool(is_instance_valid(screen)).is_true()   # 같은 화면 인스턴스(다시 만들지 않음 — §9.2)
	var en: Array[Dictionary] = ShellFixture.visible_texts(screen)
	assert_array(_raw_keys(en)).override_failure_message(str(_raw_keys(en))).is_empty()
	var ko_by: Dictionary = _by_path(ko)
	var unchanged: Array = []
	for d: Dictionary in en:
		var before: Dictionary = ko_by.get(d["path"], {})
		if before.is_empty() or SAME_IN_ALL_LOCALES.has(String(d["key"])):
			continue
		if String(before["shown"]) == String(d["shown"]):
			unchanged.append(d["path"] + " = " + String(d["shown"]))
	assert_array(unchanged).override_failure_message("not translated: " + str(unchanged)).is_empty()
	# 공식 영어 슬로건(OD-20, 2026-11-29 사용자 결정) — en에서도 보이고 그 문장이다
	var slogan: Label = screen.find_child("Slogan", true, false) as Label
	assert_bool(slogan.is_visible_in_tree()).is_true()
	assert_str(slogan.atr(slogan.text)).is_equal("Build with code, learn through adventure!")
	sh.services.settings.set_locale("ko")
	await sh.frames(1)
	assert_bool(slogan.is_visible_in_tree()).is_true()
	assert_str(slogan.atr(slogan.text)).is_equal("코딩으로 만들고, 모험으로 배우는 세상!")


## @test-id IT-LO-03
func test_switch_during_run_no_effect() -> void:
	var p := FakePlatform.new()
	p.preferred_locale = "ko"
	var pz := Puzzle.new()
	await pz.open(self, {"platform": p})
	_shells.append(pz.sh)
	assert_bool(await pz.enter(&"engine_lab.s01", Puzzle.S01_BLOCKED)).override_failure_message("puzzle screen did not open").is_true()
	var s: AppServices = pz.services()
	pz.set_speed(0.5)                                                                # 경고 말풍선이 1.2 s ÷ 0.5 = 2.4 s 떠 있게
	var ref: RunReport = pz.reference_run()                                         # 전환 없는 기준(같은 엔진, 화면 없음)
	var session: StageSession = pz.session()
	var stage: PuzzleStage = pz.stage()
	var screen: CodingEditorScreen = pz.screen
	var program_before: Dictionary = session.get_program().to_dict()
	var gen_before: int = pz.sh.scenes().get_load_generation()
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	pz.press_run()
	assert_bool(await pz.wait_until(func() -> bool: return overlay.warning_bubble.visible)).override_failure_message(
			"no warning bubble during the run (%s)" % pz.state_name()).is_true()
	var bubble: LocText = _first_loc_text(overlay.warning_bubble)
	var key: String = bubble.get_key()
	var ko_text: String = bubble.text
	assert_bool(_has_hangul(ko_text)).override_failure_message(ko_text).is_true()
	var save_before: Dictionary = s.save.get_data().to_dict()
	var state_before: ExecutionController.State = pz.controller().get_state()
	assert_bool(pz.controller().is_editing_locked()).is_true()                      # 실행 중
	# 실행 중 전환
	assert_bool(s.settings.set_locale("en").ok).is_true()
	await pz.sh.frames(2)
	# 말풍선 문장만 새 언어로(같은 키 — LocText가 TRANSLATION_CHANGED에서 다시 그림)
	assert_bool(overlay.warning_bubble.visible).is_true()
	assert_str(bubble.get_key()).is_equal(key)
	assert_str(bubble.text).is_not_equal(ko_text)
	assert_bool(_has_hangul(bubble.text)).override_failure_message(bubble.text).is_false()
	# 실행·저장·흐름·씬은 그대로(§6.6 · LC-4)
	assert_bool(is_instance_valid(stage) and pz.stage() == stage and pz.screen == screen).is_true()   # 다시 불러오지 않음
	assert_int(pz.sh.scenes().get_load_generation()).is_equal(gen_before)
	assert_int(s.game.get_state()).is_equal(GameState.Flow.PUZZLE)
	assert_object(s.stage_manager.get_session()).is_same(session)
	assert_dict(session.get_program().to_dict()).is_equal(program_before)
	assert_dict(s.save.get_data().to_dict()).is_equal(save_before)
	assert_bool(pz.controller().get_state() == state_before or pz.controller().is_editing_locked()).is_true()   # 실행은 계속
	# 명령열·결과 = 기준(전환 없음)과 같음
	assert_bool(await pz.wait_end()).is_true()
	assert_int(pz.controller().get_state()).is_equal(ExecutionController.State.FAILED)
	assert_dict(Puzzle.signature(pz.controller().get_last_report())).is_equal(Puzzle.signature(ref))
	assert_int(ref.warnings.size()).is_greater(0)
	# 끝난 뒤 실패 패널도 새 언어(키 그대로)
	assert_bool(overlay.failure_panel.visible).is_true()
	for t: Dictionary in ShellFixture.visible_texts(overlay.failure_panel):
		assert_bool(_has_hangul(String(t["shown"]))).override_failure_message("%s: %s" % [t["path"], t["shown"]]).is_false()
	s.settings.set_locale("ko")
	s.game.leave_stage(Route.Kind.MAIN_MENU)
	await pz.sh.idle()


static func _first_loc_text(root: Node) -> LocText:
	for c: Node in root.find_children("*", "Label", true, false):
		if c is LocText and not (c as LocText).get_key().is_empty():
			return c as LocText
	return null


static func _has_hangul(t: String) -> bool:
	var re := RegEx.new()
	re.compile(HANGUL_RE)
	return re.search(t) != null


## @test-id IT-LO-04
func test_locale_persisted_and_applied_on_boot() -> void:
	SubprocessRunner.fresh_dir("test/it_lo")
	var clock := FakeClock.new()
	var first: ShellFixture = await _open({"clock": clock, "save_storage": FileSaveStorage.new(ROOT, clock.sleep_ms),
			"config": TestServices.default_config(ROOT)})
	assert_str(first.services.localization.get_locale()).is_equal("ko")
	# 설정 화면의 언어 카드로 en 선택(WF-11 — 화면 경로 그대로)
	assert_bool(first.services.game.set_overlay(GameState.Overlay.SETTINGS, true).ok).is_true()
	await first.frames(2)
	var settings: Control = first.ui().get_top_screen()
	assert_str(String(first.ui().top_screen_id())).is_equal("settings")
	settings.call(&"press_locale", "en")
	await first.frames(2)
	assert_str(first.services.localization.get_locale()).is_equal("en")
	assert_bool(FileAccess.file_exists(ROOT + "settings.json")).is_true()
	assert_int(first.ui().get_toast_queue_size()).is_greater_equal(1)   # "언어를 바꿨어요"
	_shells.erase(first)
	await first.close()
	assert_str(TranslationServer.get_locale()).is_equal("ko")   # 정리(DT-6) — 다음 조립이 ko에서 시작한다
	# 다시 조립(같은 루트) → en으로 시작
	var second: ShellFixture = await _open({"clock": clock, "save_storage": FileSaveStorage.new(ROOT, clock.sleep_ms),
			"config": TestServices.default_config(ROOT)})
	assert_str(second.services.localization.get_locale()).is_equal("en")
	assert_str(TranslationServer.get_locale()).is_equal("en")
	var texts: Array = ShellFixture.visible_texts(second.ui().get_top_screen()).map(func(d: Dictionary) -> String: return String(d["shown"]))
	assert_array(texts).contains(["Settings", "Quit"])
