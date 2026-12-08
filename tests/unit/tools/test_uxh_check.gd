extends GdUnitTestSuite
## AUTO-UXH 검출기 `tools/development/uxh_check.gd`(UX-H 객관 몫 — UI_UX_SPEC §11.1, Queen D-052·D-073) — 계획 표 밖 회귀 시험(ID 없음), headless C6.
## 검출기마다 **일부러 넣은 고장**을 잡는지(판별력)와 고장 없는 견본이 조용한지를 손으로 만든 나무·값으로 보인다:
##   H02 자리 어긋남(40 px) · 구역 밖 / H05 아무것도 안 바뀌는 행 · 숨은 노드만 바뀌는 행 / H07 회색조로 같은 두 색 + 같은 표지 /
##   H10 URL·결제·광고·계정·압박 낱말 · LinkButton · [url] / H13 큰 글자에서 넘겨 볼 수 없는 영역 밖으로 밀린 단추.
## 그리고 **지금 있는 실제 화면·글**에 한 번(실행 기록 — 실제 W1 화면 전체는 단계 4 P4-I): H10 Core 카탈로그 전체 · H02·H13 실제 셸 화면 순회
## (screen_tour.gd — UIManager 화면 표 전부 + 퍼즐 4상태, Compact 1280×720 · ko·en).
## **실물**: 검출기 정적 함수 · 실제 셸(ShellFixture — App.boot·UIManager·화면·테마·Core 카탈로그). **대역**: 셸 기본 TestServices(FakeClock·
## FakePlatform·InMemorySaveStorage·MemoryLogSink) · 퍼즐 상태의 RecordingRig·BoardFixtures 견본(screen_tour.gd와 같음).

const Uxh = preload("res://tools/development/uxh_check.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const ScreenTour = preload("res://tests/integration/ui/screen_tour.gd")
## UX-R02 자리 이름표(노드 이름 → 자리) — 지금 화면: 설정 「← 뒤로」(Back) · 퍼즐 상단 ☰(Pause). 오른쪽 위 보조(가이드·설정 단추)는 그 화면이
## 생기면 이름을 더한다(지금 오른쪽 위 고정 단추 없음 — 메인 메뉴·일시정지의 「설정」은 목록 항목)
const SLOTS: Dictionary = {"Back": "top_left", "Pause": "top_left"}

var _root: Control = null


func before_test() -> void:
	_root = Control.new()
	_root.name = "Root"
	_root.size = Vector2(1920, 1080)
	add_child(_root)


func after_test() -> void:
	if is_instance_valid(_root):
		_root.queue_free()
	await get_tree().process_frame


func _button(n: String, rect: Rect2, parent: Node = null) -> Button:
	var b := Button.new()
	b.name = n
	(parent if parent != null else _root).add_child(b)
	b.position = rect.position
	b.size = rect.size
	return b


# ------------------------------------------------------------------------------------------------ H02
func test_h02_catches_a_moved_back_button_and_one_outside_its_region() -> void:
	var same: Dictionary = {"settings": {"top_left": Rect2(24, 24, 64, 64)}, "coding_editor": {"top_left": Rect2(28, 20, 64, 64)}}
	assert_array(Array(Uxh.position_problems(same))).is_empty()
	var moved: Dictionary = same.duplicate(true)
	moved["world_map"] = {"top_left": Rect2(64, 24, 64, 64)}                  # 고장: 40 px 오른쪽
	var p := Uxh.position_problems(moved)
	assert_array(Array(p)).has_size(1)
	assert_str(p[0]).contains("top_left").contains("world_map")
	var views: Dictionary = {"settings": Vector2(1920, 1080), "coding_editor": Vector2(1920, 1080)}
	assert_array(Array(Uxh.slot_region_problems(same, views))).is_empty()
	var wrong: Dictionary = {"reward": {"top_left": Rect2(900, 500, 64, 64), "top_right": Rect2(20, 20, 64, 64)}}   # 고장: 가운데 · 왼쪽
	assert_array(Array(Uxh.slot_region_problems(wrong, {"reward": Vector2(1920, 1080)}))).has_size(2)
	# 이름표로 사각형 모으기(보이는 것만)
	_button("Back", Rect2(24, 24, 64, 64))
	var hidden := _button("Pause", Rect2(24, 24, 64, 64))
	hidden.visible = false
	await get_tree().process_frame
	var got: Dictionary = Uxh.role_rects(_root, SLOTS)
	assert_array(got.keys()).contains_exactly(["top_left"])


# ------------------------------------------------------------------------------------------------ H05
## 행 = 행동 전·뒤 서명 + 그 사이 다시 그린 수. 고장 = 누름에 아무 반응 없는 단추 · 숨은 노드만 바뀜. 반응 = 색 조절 · 직접 그리기
func test_h05_flags_rows_without_a_visual_reaction() -> void:
	var b := _button("Run", Rect2(100, 100, 200, 80))
	var hidden_lbl := Label.new()
	hidden_lbl.name = "Hidden"
	hidden_lbl.visible = false
	_root.add_child(hidden_lbl)
	var drawn := _Drawer.new()
	drawn.name = "Drawer"
	_root.add_child(drawn)
	drawn.size = Vector2(50, 50)
	await get_tree().process_frame
	await get_tree().process_frame
	var rows: Array = []
	# ① 고장: 아무것도 안 함
	rows.append(await _row("dead_button", func() -> void: pass))
	# ② 고장: 숨은 노드 글만 바뀜(보이지 않는 반응은 반응이 아니다)
	rows.append(await _row("hidden_only", func() -> void: hidden_lbl.text = "changed"))
	# ③ 반응: 색 조절(밝게)
	rows.append(await _row("hover_glow", func() -> void: b.modulate = Color(1.1, 1.1, 1.1)))
	# ④ 반응: 속성은 그대로 직접 그림만(눌림 옆면 같은 것)
	rows.append(await _row("pressed_side", func() -> void:
		drawn.pressed_look = true
		drawn.queue_redraw()))
	var p := Uxh.feedback_problems(rows)
	assert_array(Array(p)).contains_exactly_in_any_order([
		"UX-H05 dead_button: no visual reaction (no visible node changed or redrew)",
		"UX-H05 hidden_only: no visual reaction (no visible node changed or redrew)"])


func _row(row: String, act: Callable) -> Dictionary:
	await get_tree().process_frame
	var before: Dictionary = Uxh.visual_signature(_root)
	var w := Uxh.DrawWatch.new()
	w.start(_root)
	act.call()
	await get_tree().process_frame
	await get_tree().process_frame
	var redrawn: int = w.stop()
	return {"row": row, "changes": Uxh.visual_changes(before, Uxh.visual_signature(_root)), "redrawn": redrawn}


class _Drawer:
	extends Control
	var pressed_look: bool = false

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color.GRAY if pressed_look else Color.WHITE)


# ------------------------------------------------------------------------------------------------ H07
func test_h07_needs_luminance_or_a_distinct_non_colour_cue() -> void:
	assert_float(Uxh.lstar(Color.BLACK)).is_equal_approx(0.0, 0.01)
	assert_float(Uxh.lstar(Color.WHITE)).is_equal_approx(100.0, 0.01)
	var alike: Dictionary = {"success": Color("#3DDC84"), "failure": Color("#FFA24C")}      # 지금 토큰 GO_GREEN · OOPS_ORANGE — 회색조로 거의 같음
	var dl: float = absf(Uxh.lstar(alike["success"] as Color) - Uxh.lstar(alike["failure"] as Color))
	prints("UXH07 success/failure ΔL* = %.1f" % dl)
	# 고장: 색만으로 구분(표지 없음 / 같은 표지) → 잡힘
	assert_array(Array(Uxh.grayscale_problems("outcome", alike))).has_size(1)
	assert_array(Array(Uxh.grayscale_problems("outcome", alike, {"success": "star.svg", "failure": "star.svg"}))).has_size(1)
	# 다른 표지(UX-R21 — 아이콘)가 있으면 통과
	assert_array(Array(Uxh.grayscale_problems("outcome", alike, {"success": "banner_star.svg", "failure": "oops.svg"}))).is_empty()
	# 밝기가 충분히 다르면 표지 없이도 통과
	assert_array(Array(Uxh.grayscale_problems("lock", {"locked": Color("#5B6B80"), "open": Color("#FFFFFF")}))).is_empty()


# ------------------------------------------------------------------------------------------------ H10
func test_h10_catches_links_payment_ads_accounts_and_pressure() -> void:
	var bad: Dictionary = {"a": "자세한 건 https://boko.example 에서", "b": "www.example.org", "c": "보석 구매하기", "d": "Buy more coins",
		"e": "광고 보고 별 받기", "f": "Sign in to save", "g": "로그인", "h": "남은 기회 3번", "i": "Price: $2", "j": "QR 코드를 찍어요",
		"k": "Energy left", "l": "1,000원"}
	var p := Uxh.text_problems(bad)
	var caught: Dictionary = {}
	for line: String in p:
		caught[line.get_slice(" ", 1).trim_suffix(":")] = true
	for k: Variant in bad.keys():
		assert_bool(caught.has(String(k))).override_failure_message("not caught: %s (%s)" % [k, bad[k]]).is_true()
	# 보통 낱말은 걸리지 않는다
	var ok: Dictionary = {"a": "Add a block", "b": "Address the goal", "c": "블록을 추가해요", "d": "Load", "e": "Padding", "f": "Bad move",
		"g": "Leading", "h": "보석 3개를 모아요", "i": "Try again", "j": "Ready?"}
	assert_array(Array(Uxh.text_problems(ok))).is_empty()
	# 노드: LinkButton · [url] · 툴팁
	var link := LinkButton.new()
	link.name = "Site"
	link.text = "Visit"
	_root.add_child(link)
	var rt := RichTextLabel.new()
	rt.name = "Credits"
	rt.bbcode_enabled = true
	rt.text = "Made by [url=x]us[/url]"
	_root.add_child(rt)
	var tip := _button("Shop", Rect2(0, 0, 64, 64))
	tip.tooltip_text = "Purchase gems"
	await get_tree().process_frame
	var np := Uxh.node_problems(_root, "w")
	assert_bool(Array(np).any(func(l: String) -> bool: return l.contains("Site: LinkButton"))).is_true()
	assert_bool(Array(np).any(func(l: String) -> bool: return l.contains("Credits: [url]"))).is_true()
	assert_bool(Array(np).any(func(l: String) -> bool: return l.contains("Shop(tooltip): payment"))).is_true()


## 실제 글: Core 카탈로그 전체(모든 로케일 + 의사 로케일 xx — ui_check와 같은 목록)에 금지 표지 0
func test_h10_real_core_catalog_has_no_forbidden_text() -> void:
	var texts: Dictionary = UiCheck.core_catalog_texts(false)
	assert_int(texts.size()).is_greater(100)
	var p := Uxh.text_problems(texts)
	assert_array(Array(p)).override_failure_message("\n".join(p)).is_empty()


# ------------------------------------------------------------------------------------------------ H13
## 고장: 큰 글자에서 머리줄이 넓어져 넘겨 볼 수 없는 영역 밖으로 단추가 밀림 → 잡힘(보통 글자에서는 조용)
func test_h13_catches_a_button_pushed_out_by_large_text() -> void:
	var area := Control.new()
	area.name = "Area"
	area.clip_contents = true
	_root.add_child(area)
	area.size = Vector2(400, 200)
	var row := HBoxContainer.new()
	area.add_child(row)
	var label := Label.new()
	label.text = "Blocks 0"
	row.add_child(label)
	var b := Button.new()
	b.name = "Undo"
	b.custom_minimum_size = Vector2(64, 64)
	row.add_child(b)
	await get_tree().process_frame
	var view := Rect2(0, 0, 1920, 1080)
	assert_array(Array(Uxh.usable_problems(_root, view, "normal"))).is_empty()
	label.custom_minimum_size = Vector2(380, 0)                                 # 큰 글자에서 칩이 넓어짐(고장)
	await get_tree().process_frame
	var p := Uxh.usable_problems(_root, view, "large")
	assert_bool(Array(p).any(func(l: String) -> bool: return l.contains("Undo") and l.contains("UX-H13"))).override_failure_message(str(p)).is_true()
	assert_int(Uxh.COMBOS.size()).is_equal(8)


# ------------------------------------------------------------------------------------------------ 실제 화면 순회(H02 · H13) — 실행 기록
## 지금 있는 화면(UIManager 표 + 퍼즐 4상태) × Compact 1280×720 × ko·en × 설정 조합 8. H02 = 조합 첫째에서 자리 모으기, H13 = 조합마다 쓸 수 있음.
## 고대비는 설정만 바뀐다(테마가 아직 쓰지 않음 — theme_options.gd, P4 화면 작업 몫) — 보고 줄에 적는다
func test_h02_h13_real_screens() -> void:
	var sh: ShellFixture = await ScreenTour.open_shell(self)
	var settings: SettingsService = sh.services.settings
	var per_screen: Dictionary = {}
	var views: Dictionary = {}
	var problems: Array = []
	var visits: Array[int] = [0]
	for combo: Dictionary in Uxh.COMBOS:
		settings.set_value(&"accessibility", &"reduce_motion", bool(combo["reduce_motion"]))
		settings.set_value(&"accessibility", &"high_contrast", bool(combo["high_contrast"]))
		settings.set_value(&"accessibility", &"text_size", String(combo["text_size"]))
		await sh.frames(2)
		var label: String = Uxh.combo_label(combo)
		var first: bool = per_screen.is_empty()
		var tour := ScreenTour.new()
		var visit := func(where: String, root: Node, id: StringName) -> void:
			visits[0] += 1
			var view: Rect2 = sh.ui().get_viewport().get_visible_rect()
			problems.append_array(Array(Uxh.usable_problems(root, view, "%s [%s]" % [where, label])))
			if first and where.contains("/ko/"):
				var r: Dictionary = Uxh.role_rects(root, SLOTS)
				if not r.is_empty():
					per_screen["%s:%s" % [id, where.get_slice(":", 1)]] = r
					views["%s:%s" % [id, where.get_slice(":", 1)]] = view.size
		await tour.run(sh, visit, [Vector2i(1280, 720)] as Array[Vector2i], ["ko", "en"] as Array[String])
		assert_array(Array(tour.open_failures)).is_empty()
	settings.set_value(&"accessibility", &"reduce_motion", false)
	settings.set_value(&"accessibility", &"high_contrast", false)
	settings.set_value(&"accessibility", &"text_size", "normal")
	await sh.close()
	# H02: 구역(UX-R02 왼쪽 위·오른쪽 위) 밖 = 실패 · 같은 구역 안 화면끼리 자리 차이 = **사람 확인 요청 보고 줄**(H02 방법 = 사람이 나란히 비교 —
	# 도구는 차이를 재어 보여 준다. 첫 실행: 설정 ← (48, 48) · 퍼즐 ☰ (12, 4) — 메모 N-D)
	problems.append_array(Array(Uxh.slot_region_problems(per_screen, views)))
	for line: String in Uxh.position_problems(per_screen):
		print("UXH02_REPORT 사람 확인 요청 — %s" % line)
	prints("UXH_REAL visits=%d slots=%s" % [visits[0], str(per_screen.keys())])
	assert_int(per_screen.size()).override_failure_message("no back/pause control was found on any screen").is_greater(0)
	assert_array(problems).override_failure_message("%d problems:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 40)))]).is_empty()
