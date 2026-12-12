extends GdUnitTestSuite
## (Core PATCH 0.2.1 — P5-F1 · CD-5 기존 결함, 계획 ID 없음) 끝 화면 `ending`이 화면 안에 들어간다 — headless 셸(1280×720) + 실제 4월드 모듈 + 실제 진행
## (마지막 월드까지 끝낸 저장)으로 연 끝 화면을 UI 배율 3(자동·1.25·1.5) × 글자 크기 2 × 언어 3(ko·en·xx 의사 로케일)에서 잰다.
## 판정 몸통 = 창 모드 UX-A03(tests/ui/test_puzzle_layout_windowed.gd clip_problems — 보이는 Label·Button이 화면 안 · 버튼 겹침 · 글자 넘침)과 같은 함수.
## 창 모드 run 20261211T221021Z-ac17ae7-90k1 W1이 잡은 꼴(xx·큰 글자에서 제목·한 줄·끝낸 섬 줄이 폭 1411 px로 화면 밖)을 headless에서 같은 조건으로 다시 본다.
## 그려진 값: 숫자 두 줄(별·끝낸 섬)이 그 저장에서 센 값 그대로(글) · 긴 언어에서는 그 줄만 줄바꿈(autowrap) — 짧은 언어에서는 한 줄 그대로.
## **실물**: 셸 전부 · UIManager(배율·글자 크기 테마 교체) · LocalizationManager(의사 로케일) · EndingScreen · WorldRegistry·SaveManager.
## **대역**: TestServices(InMemory 저장·FakeClock).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Windowed = preload("res://tests/ui/test_puzzle_layout_windowed.gd")
const UI_SCALES: Array[float] = [0.0, 1.25, 1.5]
const TEXT_SIZES: Array[String] = ["normal", "large"]
const LANGS: Array[String] = ["ko", "en", "xx"]

var _sh: ShellFixture = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})


func after_test() -> void:
	var settings: SettingsService = _sh.services.settings
	settings.set_value(&"display", &"ui_scale_auto", true)
	settings.set_value(&"accessibility", &"text_size", "normal")
	settings.set_value(&"accessibility", &"reduce_motion", false)
	_sh.services.localization.set_locale("ko")
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


## 모든 월드·스테이지를 ★3으로 끝낸 저장(끝 화면이 열리는 때와 같은 진행)
func _finish_all_worlds() -> Dictionary:
	var data: SaveData = _sh.services.save.get_data()
	var stars: int = 0
	var worlds: Array[RegisteredWorld] = _sh.services.worlds.list_worlds()
	for w: RegisteredWorld in worlds:
		for st: StageDefinition in _sh.services.worlds.list_stages(w.module_id):
			data.stages[String(st.stage_id)] = {"completed": true, "best_stars": 3, "attempts": 1}
			stars += 3
		data.worlds[String(w.module_id)] = {"completed": true}
	return {"stars": stars, "worlds": worlds.size(), "last": String(worlds[worlds.size() - 1].module_id)}


func test_ending_fits_the_screen_in_every_language_text_size_and_ui_scale() -> void:
	var want: Dictionary = _finish_all_worlds()
	var settings: SettingsService = _sh.services.settings
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	settings.set_value(&"accessibility", &"reduce_motion", true)
	var ui: UIManager = _sh.ui()
	var screen: EndingScreen = ui.open_modal(&"ending", {"world_id": want["last"]}) as EndingScreen
	assert_object(screen).is_not_null()
	await _sh.frames(4)
	var shown: Dictionary = screen.get_shown()
	assert_int(int(shown["worlds_done"])).is_equal(int(want["worlds"]))
	assert_int(int(shown["worlds_total"])).is_equal(int(want["worlds"]))
	assert_int(int(shown["stars"])).is_equal(int(want["stars"]))
	var problems: Array = []
	var combos: int = 0
	var wrapped_in_xx_large: bool = false
	for manual: float in UI_SCALES:
		settings.set_value(&"display", &"ui_scale_auto", manual == 0.0)
		if manual > 0.0:
			settings.set_value(&"display", &"ui_scale", manual)
		for text_size: String in TEXT_SIZES:
			settings.set_value(&"accessibility", &"text_size", text_size)
			for lang: String in LANGS:
				_sh.services.localization.set_locale(lang)
				await _sh.frames(4)
				combos += 1
				var view: Rect2 = ui.get_viewport().get_visible_rect()
				var where: String = "%s/%s/%s" % ["auto" if manual == 0.0 else str(manual), lang, text_size]
				problems.append_array(Array(Windowed.clip_problems(screen, view, where)))
				var worlds_value: Label = screen.find_child("Stats", true, false).find_child("Worlds", false, false) \
						.find_child("Value", false, false) as Label
				if lang != "xx" and worlds_value.text.find(str(int(want["worlds"]))) < 0:
					problems.append("%s: islands line %s does not show %d" % [where, worlds_value.text, int(want["worlds"])])
				if lang == "xx" and text_size == "large" and worlds_value.autowrap_mode != TextServer.AUTOWRAP_OFF:
					wrapped_in_xx_large = true
				if lang == "ko" and text_size == "normal" and worlds_value.autowrap_mode != TextServer.AUTOWRAP_OFF:
					problems.append("%s: islands line wraps in a short language" % where)
	assert_int(combos).is_equal(UI_SCALES.size() * TEXT_SIZES.size() * LANGS.size())
	assert_array(problems).override_failure_message("%d problems:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 20)))]) \
			.is_empty()
	assert_bool(wrapped_in_xx_large).override_failure_message("the long islands line never wrapped (fit did not run)").is_true()
