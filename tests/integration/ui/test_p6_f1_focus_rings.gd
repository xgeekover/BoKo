extends GdUnitTestSuite
## (P6-F1 — Phase 6 단계 6 수정, Core 0.3.1 PATCH · 계획 ID 없음 — 결함 회귀) 단추 밖 Tab 정지점의 포커스 링(UI_UX_SPEC §7.1 `focus` · 1277행
## "포커스 링 항상 보임") — 실제 셸 화면에서 UX-H13 포커스 링 숫자(uxh_check.focus_ring — 두께 ≥ 2 px · 바깥 바탕과 ≥ 3:1 · 엔진이 실제로 그림)를 본다:
##   BUG-0077(R-β RB-04): 배움 노트 다섯 탭의 초점 받는 넘기는 글 영역(BlockDetail · *Scroll — PageScroll) — 보통 · 고대비.
##   BUG-0074(CD-P6-12): 첫 실행 별명 칸(LineEdit — 엔진 기본 옅은 회색 2 px였음) · 설정 「소리」 슬라이더 4개(엔진이 Slider에 focus 상자를 그리지 않음 —
##     UIManager가 붙인 FocusRing이 그림) — 보통 · 고대비. 슬라이더에 초점이 오면 링이 실제로 그려지는 상태(is_drawing)까지.
## **실물**: 셸 전부(ShellFixture · App.boot · UIManager · ThemeFactory · 화면) · 실제 W1 모듈. **대역**: TestServices(FakeClock · InMemory 저장 · MemoryLogSink).

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Uxh = preload("res://tools/development/uxh_check.gd")

var _p: P4Shell = null
var _sh: ShellFixture = null


func after_test() -> void:
	var sh: ShellFixture = _p.sh if _p != null else _sh
	if sh != null:
		sh.services.settings.set_value(&"accessibility", &"high_contrast", false)
		var errs: Array[Dictionary] = sh.mem_log.unconsumed_errors()
		await sh.close()
		assert_array(errs).override_failure_message("unexpected BokoLog ERROR: %s" % str(errs)).is_empty()
	_p = null
	_sh = null


func _hc(sh: ShellFixture, on: bool) -> void:
	sh.services.settings.set_value(&"accessibility", &"high_contrast", on)
	await sh.frames(3)


## 링 숫자 한 번: 문제 줄 없음 · 링 대상 수
func _assert_rings(root: Node, where: String) -> Dictionary:
	var r: Dictionary = Uxh.focus_ring(root, where)
	assert_array(Array(r["below"])).override_failure_message("%s: %s" % [where, "\n".join(r["below"] as PackedStringArray)]).is_empty()
	assert_int(int(r["n"])).override_failure_message("%s: no Tab stop measured" % where).is_greater(0)
	return r


## @test-id BUG-0077
## 배움 노트 탭마다(월드맵 📖 — 실제 push) 초점 받는 넘기는 글 영역이 링 대상으로 세어지고(scroll ≥ 1인 탭이 있음), 모두 draw_focus_border ·
## 링 ≥ 2 px · ≥ 3:1(보통 · 고대비). 변이: PageScroll이 draw_focus_border를 켜지 않음 → "draw_focus_border off" 줄로 실패
func test_learning_guide_text_areas_draw_a_focus_ring() -> void:
	_p = P4Shell.new()
	await _p.open(self)
	assert_bool(await _p.to_world_map()).is_true()
	var ui: UIManager = _p.sh.ui()
	ui.push(&"learning_guide", {"tab": &"blocks"})
	await _p.idle()
	var guide: Control = ui.get_top_screen()
	assert_str(String(ui.top_screen_id())).is_equal("learning_guide")
	var detail: ScrollContainer = guide.find_child("BlockDetail", true, false) as ScrollContainer
	assert_object(detail).override_failure_message("no BlockDetail text area").is_not_null()
	assert_int(detail.focus_mode).is_equal(Control.FOCUS_ALL)
	assert_bool(detail.draw_focus_border).is_true()
	var scrolls: int = 0
	for on: bool in [false, true]:
		await _hc(_p.sh, on)
		for tab: StringName in guide.call(&"get_tab_ids") as Array[StringName]:
			guide.call(&"select_tab", tab)
			await _p.sh.frames(3)
			var r: Dictionary = _assert_rings(guide, "learning_guide/%s hc=%s" % [tab, on])
			scrolls += int(r["scroll"])
	assert_int(scrolls).override_failure_message("no focusable text area was measured").is_greater(0)
	guide.call(&"select_tab", &"blocks")
	await _p.sh.frames(2)
	detail.grab_focus()
	assert_bool(detail.has_focus()).is_true()


## (BUG-0074 회귀 — 결함 태그는 아래 슬라이더 시험 하나: R2 "한 ID = 한 함수")
## 첫 실행 별명 칸(LineEdit) — 테마 focus 상자(엔진이 그림) 링이 카드 위 3:1 이상(전 #CCCCCC 1.51:1). 보통 · 고대비.
## 변이: ThemeFactory가 LineEdit focus를 걸지 않음 → 엔진 기본 상자 대비 미달 줄로 실패
func test_nickname_field_focus_ring() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {ShellFixture.FIRST_RUN_KEY: true})
	await _sh.idle()
	var screen: Control = _sh.ui().get_top_screen()
	assert_str(String(_sh.ui().top_screen_id())).is_equal("first_run")
	var field: LineEdit = screen.call(&"get_field") as LineEdit
	var guard: int = 0
	while not field.is_visible_in_tree() and guard < 10:                        # 언어 단계 → 별명 단계(「다음」)
		var next: Button = screen.find_child("Next", true, false) as Button
		assert_object(next).override_failure_message("no Next on the first-run language step").is_not_null()
		next.pressed.emit()
		await _sh.frames(3)
		guard += 1
	assert_bool(field.is_visible_in_tree()).override_failure_message("nickname step did not show").is_true()
	for on: bool in [false, true]:
		await _hc(_sh, on)
		_assert_rings(screen, "first_run hc=%s" % on)
		var ring: StyleBoxFlat = field.get_theme_stylebox(&"focus") as StyleBoxFlat
		assert_int(ring.border_width_top).is_equal(4 if on else 3)


## @test-id BUG-0074
## 설정 「소리」 탭(실제 셸 push): 슬라이더마다 UIManager가 붙인 FocusRing · 링 숫자 문제 0(보통 · 고대비) · 초점이 오면 링을 그림 · 강조 채움 ≠ 보통 채움.
## 변이: UIManager가 Slider에 FocusRing을 붙이지 않음 → "draws no focus box for HSlider" 줄로 실패
func test_settings_sliders_draw_a_focus_ring() -> void:
	_p = P4Shell.new()
	await _p.open(self)
	_p.game().set_overlay(GameState.Overlay.SETTINGS, true)
	await _p.idle()
	var settings: Control = _p.sh.ui().get_top_screen()
	assert_str(String(_p.sh.ui().top_screen_id())).is_equal("settings")
	settings.call(&"select_tab", &"sound")
	await _p.sh.frames(3)
	var sliders: Array[Node] = settings.find_children("Slider_*", "HSlider", true, false)
	assert_int(sliders.size()).is_greater_equal(4)
	for on: bool in [false, true]:
		await _hc(_p.sh, on)
		_assert_rings(settings, "settings/sound hc=%s" % on)
	for n: Node in sliders:
		var s: HSlider = n as HSlider
		var ring: FocusRing = FocusRing.of(s)
		assert_object(ring).override_failure_message("%s has no FocusRing" % s.name).is_not_null()
		if not s.is_visible_in_tree():
			continue
		s.grab_focus()
		assert_bool(ring.is_drawing()).override_failure_message("%s ring not drawn with focus" % s.name).is_true()
		assert_object(s.get_theme_stylebox(&"grabber_area_highlight")).is_not_same(s.get_theme_stylebox(&"grabber_area"))
