extends GdUnitTestSuite
## 제어 바 단추 그림은 그 배치에서 하나(P8-L BUG-0126 — UI_UX_SPEC UX-R07 · §4.4 칸 너비 규칙). 전에는 상태 칩의 글이 길어지면 자리를 만들려고 단추 그림이 줄어,
## 한 단계를 누를 때마다 40 ↔ 24로 바뀌었다.
## **실물**: ControlBar · ThemeFactory(보통 · 큰 글자) · Core 번역 카탈로그(ko · en). **대역**: TestServices(real_catalogs).

const COMBOS: Array = [["ko", "normal"], ["ko", "large"], ["en", "normal"], ["en", "large"]]
const WIDTHS: Array[float] = [1280.0, 1366.0, 1440.0, 1760.0, 1920.0]
const STEP_LINES: Array = [["", {}], ["core.ui.event.actor_moved", {}], ["core.ui.event.actor_conveyed", {}], ["core.ui.rhythm.next_vanish", {}], ["core.ui.step.in_function", {}],
		["core.ui.step.iteration", {"n": 2, "total": 3}], ["core.ui.event.goal_progress", {}]]

var _sv: AppServices = null


func after_test() -> void:
	if _sv != null:
		(_sv.translation as GodotTranslationAdapter).clear()
		_sv.dispose()
		_sv = null
	TranslationServer.set_locale("ko")


func _bar(combo: Array, width: float) -> ControlBar:
	_sv.localization.set_locale(combo[0])
	var holder: Control = auto_free(Control.new())
	holder.theme = ThemeFactory.build(ThemeOptions.for_text_size(combo[1]))
	add_child(holder)
	var bar := ControlBar.new()
	holder.add_child(bar)
	bar.apply_layout("compact" if width < UiTokens.PUZZLE_REGULAR_MIN.x else "regular", width)
	return bar


## 지금 그림 크기 — 단추 여섯 + 상태 칩
static func _icons(bar: ControlBar) -> Array[int]:
	var out: Array[int] = []
	for b: Button in [bar.run_button, bar.step_button, bar.stop_button, bar.reset_button, bar.speed_button, bar.hint_button]:
		out.append(b.get_theme_constant(&"icon_max_width"))
	out.append(int((bar.find_child("StatusText", true, false).get_parent().get_parent().get_child(0) as Control).custom_minimum_size.x))
	return out


## 준비 → 실행 → 한 단계마다 다른 글(명령 수 1 ~ 188) → 끝까지: 그림 크기가 한 번도 바뀌지 않는다. ⚠ 칩이 생기면 그때 한 번은 바뀔 수 있지만 그 뒤로도 하나다
## @test-id BUG-0126
func test_button_pictures_keep_one_size_while_the_child_steps() -> void:
	_sv = TestServices.build({"real_catalogs": true})
	_sv.localization.load_core_catalogs()
	var problems: Array[String] = []
	for combo: Array in COMBOS:
		for width: float in WIDTHS:
			var bar: ControlBar = _bar(combo, width)
			for warnings: int in [0, 3]:
				bar.set_warning_count(warnings)
				var sizes: Dictionary = {}
				for st: ControlBar.UiState in [ControlBar.UiState.READY, ControlBar.UiState.RUNNING, ControlBar.UiState.STEP_BUSY, ControlBar.UiState.STEP_MODE,
						ControlBar.UiState.ENDING, ControlBar.UiState.STOPPED, ControlBar.UiState.FAILED, ControlBar.UiState.SUCCEEDED, ControlBar.UiState.EXPLORED]:
					bar.show_state(st)
					for n: int in [1, 12, 188]:
						bar.set_counter(n)
						for line: Array in (STEP_LINES if bool(bar.get_model()["counter"]) and st != ControlBar.UiState.RUNNING else [["", {}]]):
							bar.set_detail(String(line[0]), line[1])
							bar.relayout()
							sizes[_icons(bar)] = "%s n=%d %s" % [ControlBar.UiState.keys()[st], n, line[0]]
				if sizes.size() != 1:
					problems.append("%s %d warnings=%d: %s" % [combo, int(width), warnings, sizes])
	assert_array(problems).override_failure_message("\n".join(PackedStringArray(problems))).is_empty()


## 그 하나의 크기: 보통 글자에서는 정본 크기(64 px 단추 40 · 88 px 단추 48 — UX-R07) 그대로, 큰 글자라도 32 이상
func test_the_one_size_is_the_spec_size_at_normal_letters() -> void:
	_sv = TestServices.build({"real_catalogs": true})
	_sv.localization.load_core_catalogs()
	for combo: Array in COMBOS:
		for width: float in WIDTHS:
			var bar: ControlBar = _bar(combo, width)
			var px: int = _icons(bar)[0]
			var spec: int = int(ControlBar.ICON_PX[bar._mode])
			assert_int(px).override_failure_message("%s %d: icon %d" % [combo, int(width), px]).is_greater_equal(spec if combo[1] == "normal" else 32)


## 잠깐 뜨는 "아직 준비가 덜 됐어"도 칩 안에 다 들어간다(전에는 앞 글의 글자 크기로 끝이 잘렸다)
func test_the_not_ready_line_fits_the_chip() -> void:
	_sv = TestServices.build({"real_catalogs": true})
	_sv.localization.load_core_catalogs()
	for combo: Array in [["ko", "normal"], ["ko", "large"], ["en", "normal"]]:
		var bar: ControlBar = _bar(combo, 1280.0)
		bar.show_state(ControlBar.UiState.READY)
		for i: int in range(3):
			await get_tree().process_frame                         # 만든 뒤 미뤄 둔 배치까지 끝난 다음
		bar.show_status_key("core.validate.cheer")
		await get_tree().process_frame
		var l: Label = bar.find_child("StatusText", true, false) as Label
		assert_float(AutoFit.text_width(l, l.text, l.get_theme_font_size(&"font_size"))).override_failure_message(str(combo)).is_less_equal(l.size.x + 1.0)
