extends GdUnitTestSuite
## IT-LO-01·02·03·04(TEST_PLAN §3.8 — 01·03·04 = P1-E 몫, 02 = P4-I2; IT-LO-05·07·08은 P1-C test_localization_flow.gd). 열린 화면에서 언어 전환·저장·다시 조립.
## **실물**: 셸 전부(App.boot·SceneManager·UIManager·메인 메뉴·설정·시험 씬) + SettingsService·LocalizationManager·GodotTranslationAdapter
##   (TranslationServer 자동 번역)·CoreDataLoader(실제 Core 카탈로그) · IT-LO-04는 FileSaveStorage(user://test/it_lo/ — DT-5).
## **대역**: TestServices(FakeClock·FakePlatform·MemoryLogSink, IT-LO-01·03은 InMemorySaveStorage). DT-6: 끝에 로케일 ko·번역 등록 해제.
## IT-LO-03 = **원형**(P3 — TEST_PLAN §5.7 VR-4, P3-H 단계 4가 P1 변형을 원형 입력으로 바꿈): "실행 중" = 실제 퍼즐 화면(셸 SceneManager PUZZLE
##   경로 — 견본 모듈 engine_lab.s01, 시험 씬 T7 C-4)에서 코딩 엔진이 프로그램을 실행하는 중(보코가 걷고 "앗!" 경고 말풍선이 떠 있는 동안).
##   기대(§3.8 표) = 명령열·결과가 전환 없는 기준(HeadlessRunner)과 같음(ARCHITECTURE §6.6 — 엔진은 키만), 세션·편집 원본·저장·흐름·씬 그대로,
##   말풍선(LocText) 문장만 새 언어로. 퍼즐 화면 = tests/integration/coding/puzzle_screen_support.gd.
## IT-LO-02(P4 계획 ID — P4-I2): 입력 = 실제 셸(P4 흐름 셸 tests/support/p4_shell.gd — main.tscn·App.boot·SceneManager HUB) + 실제 W1(res://modules —
##   모듈 카탈로그 ko·en은 제품 부팅 ModuleService → LocalizationManager.register_module_catalogs → GodotTranslationAdapter로 등록) · W1 허브에서 루미와 대화
##   (첫 진입 오프닝은 아이의 Esc로 건너뜀 · 대사 말풍선이 열린 채 ko → en → ko) → 대화 끝 미션 패널이 열린 채 ko → en → ko(SettingsService.set_locale —
##   설정 저장 경로 그대로).
##   기대 = 보이는 모듈 문장(adventure_island.* — NPC 이름·대사·미션 제목·스테이지 설명·학습 목표·섬 이름)이 그 언어의 모듈 카탈로그 문장, 보이는 글자에
##   키 모양 0, 같은 화면 인스턴스·흐름 HUB·세션 없음·씬 다시 불러오기 없음·저장 문서 그대로(IT-LO-01·03과 같은 방식). 대역: FakeClock·FakePlatform·
##   InMemorySaveStorage(셸 기본 = 첫 실행을 마친 저장)·MemoryLogSink.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Flow = preload("res://tests/integration/save/flow_support.gd")
const Puzzle = preload("res://tests/integration/coding/puzzle_screen_support.gd")
const P4Shell = preload("res://tests/support/p4_shell.gd")
## IT-LO-02: 실제 W1 모듈 카탈로그 파일(기대 문장의 출처 — 화면이 보인 문장과 대조) · 모듈 키 접두 · 루미
const W1_LOCALES: String = "res://modules/adventure_island/locales/"
const W1_PREFIX: String = "adventure_island."
const LUMI: StringName = &"adventure_island.npc_lumi"
const LUMI_NAME_KEY: String = "adventure_island.npc.npc_lumi.name"
const M01_TITLE_KEY: String = "adventure_island.mission.m01.title"
const M01_INTRO_1_KEY: String = "adventure_island.mission.m01.intro.1"
const S01_BRIEFING_KEY: String = "adventure_island.stage.s01.briefing"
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


## 실제 W1 모듈 카탈로그(locales/<locale>.json messages)
static func _w1_catalog(locale: String) -> Dictionary:
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(W1_LOCALES + locale + ".json"))
	return ((doc as Dictionary).get("messages", {}) as Dictionary) if doc is Dictionary else {}


## 셸 전체(UIRoot 화면 + OverlayRoot 모달)의 보이는 글자: 키 모양 0을 단언하고, 모듈 키 문장은 모두 catalog 문장과 같다고 단언한다.
## 돌려주는 값 = 보인 모듈 키(차례대로)
func _assert_module_texts(p: P4Shell, catalog: Dictionary, locale: String) -> Array:
	var texts: Array[Dictionary] = ShellFixture.visible_texts(p.sh.main)
	assert_array(_raw_keys(texts)).override_failure_message("%s raw keys: %s" % [locale, str(_raw_keys(texts))]).is_empty()
	var keys: Array = []
	for d: Dictionary in texts:
		var key: String = String(d["key"])
		if not key.begins_with(W1_PREFIX):
			continue
		keys.append(key)
		assert_bool(catalog.has(key)).override_failure_message("%s: %s is not in the %s module catalog" % [d["path"], key, locale]).is_true()
		assert_str(String(d["shown"])).override_failure_message("%s (%s) in %s" % [d["path"], key, locale]).is_equal(String(catalog.get(key, "")))
	return keys


## @test-id IT-LO-02
func test_switch_updates_module_texts() -> void:
	var platform := FakePlatform.new()
	platform.preferred_locale = "ko"
	var p := P4Shell.new()
	await p.open(self, {"platform": platform})
	_shells.append(p.sh)
	var s: AppServices = p.services()
	assert_str(s.localization.get_locale()).is_equal("ko")
	var catalogs: Dictionary = {"ko": _w1_catalog("ko"), "en": _w1_catalog("en")}
	# 모듈 카탈로그가 제품 부팅 경로(ModuleService → register_module_catalogs)로 두 로케일 모두 등록됐다
	for key: String in [LUMI_NAME_KEY, M01_TITLE_KEY, M01_INTRO_1_KEY, S01_BRIEFING_KEY]:
		for loc: String in ["ko", "en"]:
			assert_bool((catalogs[loc] as Dictionary).has(key)).override_failure_message("%s %s" % [loc, key]).is_true()
			assert_bool(s.localization.has_key(key, loc)).override_failure_message("not registered: %s %s" % [loc, key]).is_true()
	# W1 허브(루미 앞 — T5 → T6, 실제 SceneManager HUB). 첫 진입 오프닝은 아이의 Esc로 건너뛴다(WF-01 §3)
	assert_bool(await p.enter_world(P4Shell.W1, &"NpcLumi")).override_failure_message(str(p.transitions)).is_true()
	var hub: WorldHubController = p.hub()
	await p.idle()
	if hub.get_busy() == &"cutscene":
		assert_bool(p.sh.input().trigger(&"ui_back")).is_true()
		assert_bool(await p.wait_until(func() -> bool: return hub.get_busy() != &"cutscene")).is_true()
		await p.idle()
	var gen: int = p.sh.scenes().get_load_generation()
	# ① 루미에게 말 걸기 → 대사 말풍선(새 미션 m01 intro)이 열린 채 ko → en → ko
	hub.get_player().interacted.emit(LUMI)
	await p.sh.frames(2)
	assert_str(String(p.sh.ui().top_screen_id())).is_equal("dialogue")
	var box: DialogueBox = p.sh.ui().get_top_screen() as DialogueBox
	assert_object(box).is_not_null()
	var line_keys: Array = _assert_module_texts(p, catalogs["ko"] as Dictionary, "ko")
	assert_array(line_keys).contains([LUMI_NAME_KEY, M01_INTRO_1_KEY])               # NPC 이름 · 대사(모듈 문장)
	for loc: String in ["en", "ko"]:
		assert_bool(s.settings.set_locale(loc).ok).is_true()
		await p.sh.frames(2)
		assert_object(p.sh.ui().get_top_screen()).is_same(box)                         # 같은 대화 상자(다시 만들지 않음)
		assert_int(box.get_line_index()).is_equal(0)                                   # 대화 진행 그대로
		assert_array(_assert_module_texts(p, catalogs[loc] as Dictionary, loc)).is_equal(line_keys)
	# ② 대화 끝(「다음」 단추 — 다 보이기 → 다음 줄 … 마지막 다음) → 허브가 미션 패널을 연다
	for i: int in range(24):
		if p.sh.ui().top_screen_id() != &"dialogue":
			break
		box.get_next_button().pressed.emit()
		await p.sh.frames(1)
	await p.sh.frames(2)
	assert_str(String(p.sh.ui().top_screen_id())).is_equal("mission_panel")
	var panel: MissionPanel = p.sh.ui().get_top_screen() as MissionPanel
	assert_object(panel).is_not_null()
	assert_str(String(panel.get_shown().get("mission_id", ""))).is_equal("adventure_island.m01")
	var save_before: Dictionary = s.save.get_data().to_dict()
	var panel_keys: Array = _assert_module_texts(p, catalogs["ko"] as Dictionary, "ko")
	assert_array(panel_keys).contains([LUMI_NAME_KEY, M01_TITLE_KEY, S01_BRIEFING_KEY])   # NPC 이름 · 미션 제목 · 스테이지 설명
	assert_bool(panel_keys.any(func(k: Variant) -> bool: return String(k).begins_with("adventure_island.obj."))).is_true()   # 배우는 것(학습 목표)
	assert_bool(panel_keys.any(func(k: Variant) -> bool: return String(k).begins_with("adventure_island.world."))).is_true()   # HUD 섬 이름
	# ③ 허브 + 미션 패널이 열린 채 ko → en → ko
	for loc: String in ["en", "ko"]:
		assert_bool(s.settings.set_locale(loc).ok).is_true()
		await p.sh.frames(2)
		assert_str(s.localization.get_locale()).is_equal(loc)
		assert_str(TranslationServer.get_locale()).is_equal(loc)
		assert_array(_assert_module_texts(p, catalogs[loc] as Dictionary, loc)).is_equal(panel_keys)   # 같은 모듈 문장 자리, 새 언어 문장
		# 세션·흐름·저장·화면 그대로(전환은 문장만 바꾼다 — §9.2)
		assert_bool(is_instance_valid(panel)).is_true()
		assert_object(p.sh.ui().get_top_screen()).is_same(panel)
		assert_object(p.hub()).is_same(hub)
		assert_int(p.sh.scenes().get_load_generation()).is_equal(gen)
		assert_int(p.flow()).is_equal(GameState.Flow.HUB)
		assert_object(s.stage_manager.get_session()).is_null()
		assert_dict(s.save.get_data().to_dict()).is_equal(save_before)
	# 실제로 다른 문장으로 바뀌었다(두 카탈로그가 그 키에서 서로 다름 — 대조가 공허하지 않게)
	for key: String in [LUMI_NAME_KEY, M01_TITLE_KEY, M01_INTRO_1_KEY, S01_BRIEFING_KEY]:
		assert_str(String((catalogs["en"] as Dictionary)[key])).is_not_equal(String((catalogs["ko"] as Dictionary)[key]))
	s.settings.set_locale("ko")                                                         # DT-6(셸 close가 번역 등록도 지운다)
	p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")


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
