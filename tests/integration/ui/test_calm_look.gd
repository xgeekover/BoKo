extends GdUnitTestSuite
## (그림 다듬기 — D-193, 계획 ID 없음) 새 모습이 지켜야 하는 것 — 그림의 예쁨이 아니라 재 볼 수 있는 약속만:
## ① 알림(토스트)이 보통 화면의 제목 · 탭 · 단추를 덮지 않는다(전에는 늘 위 가운데라 첫 화면 제목 · 보코 상태 탭을 덮었다) — 화면 × ko · en × 두 배치
## ② 스테이지 선택: 미션 묶음을 줄에 나눠 담아도 타일 차례 = 카드 차례, 화면 너비 안, 묶음 수보다 적은 줄. 배치가 바뀌어도 초점은 같은 스테이지
## ③ 새 블록 카드: 모든 블록에서 블록 그림과 보코 그림이 겹치지 않고 카드 안에 있다
## ④ 누르는 동안 단추 그림이 살짝 줄었다가 돌아온다(누를 곳은 그대로) · 모달 카드 열림도 그림만 — 움직임 줄이기면 크기 변화 없음
## **실물**: 셸 전부 · 실제 모듈 · UIManager · Toast · CalmPlace · StageSelectScreen · NewBlockCard. **대역**: TestServices.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const ScreenTour = preload("res://tests/integration/ui/screen_tour.gd")
const Shipped = preload("res://tests/support/shipped_worlds.gd")
const TOAST_KEYS: Array[String] = ["core.ui.toast.save_failed", "core.ui.toast.cannot_save_now"]
## 알림이 뜰 수 있는 보통 화면(모달 · 퍼즐 밖)
const SCREENS: Array = [[&"main_menu", {}], [&"world_map", {}], [&"settings", {}], [&"stage_select", {"world_id": &"adventure_island"}],
		[&"character_status", {"tab": &"record"}], [&"character_status", {"tab": &"wardrobe"}], [&"learning_guide", {"tab": &"journal"}], [&"parent_corner", {}]]

var _sh: ShellFixture = null


func before_test() -> void:
	_sh = await ScreenTour.open_shell(self)


func after_test() -> void:
	_sh.ui().window_size_override = Vector2i.ZERO
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	_sh.services.localization.set_locale("ko")
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


func _resize(size: Vector2i) -> void:
	_sh.ui().window_size_override = size
	_sh.ui().recompute_scale()
	await _sh.frames(3)


# ------------------------------------------------------------------ ①

## 그 화면에서 알림이 덮으면 안 되는 것(누를 것 · 28 px 이상 글). 넘겨 보는 목록 안의 것은 뺀다 — 화면이 목록으로 가득하면 빈 자리가 없다(알림은 누름을 막지 않고 곧 사라진다)
static func _covered(screen: Control, toast: Rect2) -> PackedStringArray:
	var out := PackedStringArray()
	for n: Node in screen.find_children("*", "Control", true, false):
		var c := n as Control
		if not c.is_visible_in_tree() or not (c is BaseButton or c is Slider or (c is Label and (c as Label).get_theme_font_size(&"font_size") >= UiTokens.FONT_H3)):
			continue
		if (c is Label and (c as Label).text.is_empty()) or CalmPlace.in_list(c, screen):
			continue
		if CalmPlace.shown_rect(c).intersects(toast.grow(-1.0)):
			out.append("%s %s" % [c.name, CalmPlace.shown_rect(c)])
	return out


func test_a_toast_leaves_titles_tabs_and_buttons_alone() -> void:
	var ui: UIManager = _sh.ui()
	var problems: Array = []
	var seen: int = 0
	for size: Vector2i in ScreenTour.SIZES:
		await _resize(size)
		for lang: String in ["ko", "en"]:
			_sh.services.localization.set_locale(lang)
			for spec: Array in SCREENS:
				var screen: Control = ui.push(spec[0] as StringName, spec[1] as Dictionary)
				await _sh.frames(3)
				ui.show_toast(TOAST_KEYS[seen % TOAST_KEYS.size()], {}, 60.0)
				await _sh.frames(3)
				var toast: Control = ui.get_toast_node()
				assert_object(toast).is_not_null()
				var r := Rect2(toast.position, toast.size)
				assert_bool(Rect2(Vector2.ZERO, screen.size).encloses(r)).override_failure_message("%s: toast %s leaves the screen" % [spec[0], r]).is_true()
				assert_float(r.size.y).is_greater_equal(64.0)
				var hit: PackedStringArray = _covered(screen, r)
				if not hit.is_empty():
					problems.append("%s %s %s: toast %s over %s" % [spec[0], lang, size, r, ", ".join(hit)])
				seen += 1
				toast.queue_free()
				ui.pop()
				await _sh.frames(3)
	print("CALM_TOAST screens=%d" % seen)
	assert_int(seen).is_equal(ScreenTour.SIZES.size() * 2 * SCREENS.size())
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()


## 알림이 떠 있는 동안 창이 작아지거나 다른 화면으로 가도 화면 안 · 그 화면의 빈 자리
func test_a_shown_toast_follows_the_window_and_the_screen() -> void:
	var ui: UIManager = _sh.ui()
	await _resize(Vector2i(1920, 1080))
	ui.show_toast(TOAST_KEYS[0], {}, 60.0)
	await _sh.frames(3)
	for size: Vector2i in [Vector2i(1280, 720), Vector2i(2560, 1080), Vector2i(1280, 720)]:
		await _resize(size)
		var screen: Control = ui.push(&"settings", {})
		await _sh.frames(4)
		var toast: Control = ui.get_toast_node()
		var r := Rect2(toast.position, toast.size)
		assert_bool(Rect2(Vector2.ZERO, screen.size).encloses(r)).override_failure_message("%s: toast %s, screen %s" % [size, r, screen.size]).is_true()
		assert_array(Array(_covered(screen, r))).override_failure_message("%s %s" % [size, r]).is_empty()
		ui.pop()
		await _sh.frames(3)
	ui.get_toast_node().queue_free()
	await _sh.frames(2)


## @test-id BUG-0151
## 모든 알림 글(번역 표의 core.ui.toast.* 전부 — 빈칸에는 실제로 나오는 긴 이름)이 자리를 두 번 잡은 뒤에도 제 상자와 화면 안에 있다: ko · en · 늘어난 글(xx) × 보통 · 큰 글씨 × 두 창.
## 전에는 줄이 바뀔 만큼 긴 알림의 상자를 두 번째에 49 px로 셈해 글이 상자와 화면 밖으로 나갔다
func test_every_toast_line_stays_inside_its_box_and_the_screen(timeout := 300000) -> void:
	var ui: UIManager = _sh.ui()
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	var args := {"name": "Kindness Collector", "title": "The Very Long Bridge", "from": "English", "count": 12, "mission": "The broken wind road"}
	var keys: Array = []
	for file: String in DirAccess.get_files_at("res://localization/en"):
		if file.ends_with(".json"):
			keys.append_array((JSON.parse_string(FileAccess.get_file_as_string("res://localization/en/" + file))["messages"] as Dictionary).keys().filter(
					func(k: String) -> bool: return k.begins_with("core.ui.toast.")))
	assert_int(keys.size()).is_greater(15)
	var problems := PackedStringArray()
	var wrapped: int = 0
	for size: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080)]:
		await _resize(size)
		for lang: String in ["ko", "en", "xx"]:
			_sh.services.localization.set_locale(lang)
			for text_size: String in ["normal", "large"]:
				ui.apply_text_size(text_size)
				await _sh.frames(2)
				for key: String in keys:
					ui.show_toast(key, args, 60.0)
					await _sh.frames(4)                                       # 뜨자마자 한 번, 한 틀 뒤 한 번 더 자리를 잡는다
					var t: Control = ui.get_toast_node()
					var box: Rect2 = t.get_global_rect()
					var l: Label = t.call(&"get_text_label")
					var where: String = "%s %s %s %s" % [size, lang, text_size, key.get_slice(".", 3)]
					wrapped += int(l.get_line_count() > 1)
					if not box.grow(0.5).encloses(l.get_global_rect()):
						problems.append("%s: the text %s leaves its box %s" % [where, l.get_global_rect(), box])
					if not Rect2(Vector2.ZERO, t.get_parent_control().size).encloses(box) or box.size.x > 640.5:
						problems.append("%s: the box %s" % [where, box])
					t.queue_free()
					await _sh.frames(2)
	ui.apply_text_size("normal")
	assert_int(wrapped).override_failure_message("no toast needed a second line — the test looks at nothing").is_greater(10)
	assert_array(Array(problems)).override_failure_message("%d:\n%s" % [problems.size(), "\n".join(problems.slice(0, 30))]).is_empty()


## 자리 고르기 셈: 막는 것이 없으면 아래 가운데 · 아래가 단추로 차 있으면 다른 자리(언제나 화면 안)
func test_the_place_is_the_emptiest_one() -> void:
	var view := Vector2(1280.0, 720.0)
	var sz := Vector2(400.0, 64.0)
	assert_vector(CalmPlace.pick(view, sz, [])).is_equal(Vector2(440.0, 720.0 - CalmPlace.EDGE - 64.0))
	var bar: Array[Dictionary] = [{"rect": Rect2(0.0, 620.0, 1280.0, 100.0), "weight": CalmPlace.W_PRESS}]
	var up: Vector2 = CalmPlace.pick(view, sz, bar)
	assert_bool(Rect2(up, sz).intersects(bar[0]["rect"] as Rect2)).is_false()
	assert_bool(Rect2(Vector2.ZERO, view).encloses(Rect2(up, sz))).is_true()


# ------------------------------------------------------------------ ②

## 긴 번역(의사 로캘) + 큰 글자 × 작은 화면에서도 위 막대가 목록을 화면 밖으로 밀지 않는다 — 그 설정으로 열 때 · 열어 둔 채 바꿀 때 모두
func test_a_long_title_does_not_push_the_map_off_the_screen() -> void:
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	await _resize(Vector2i(1280, 720))
	for before: bool in [true, false]:
		for w: RegisteredWorld in _sh.services.worlds.list_worlds():
			var screen: StageSelectScreen = null
			if not before:
				screen = _sh.ui().push(&"stage_select", {"world_id": w.module_id}) as StageSelectScreen
				await _sh.frames(3)
			_sh.services.localization.set_locale("xx")
			_sh.services.settings.set_value(&"accessibility", &"text_size", "large")
			if before:
				screen = _sh.ui().push(&"stage_select", {"world_id": w.module_id}) as StageSelectScreen
			await _sh.frames(4)
			var where: String = "%s, opened %s the change" % [w.module_id, "after" if before else "before"]
			var parts: Array[Node] = screen.find_child("Groups", true, false).get_children()
			for part: String in ["TopBar", "StarChip", "Scroll"]:
				parts.append(screen.find_child(part, true, false))
			for part2: Node in parts:
				var r: Rect2 = (part2 as Control).get_global_rect()
				assert_float(r.end.x).override_failure_message("%s: %s %s in %s" % [where, part2.name, r, screen.size]).is_less_equal(screen.size.x)
			_sh.ui().pop()
			_sh.services.settings.set_value(&"accessibility", &"text_size", "normal")
			_sh.services.localization.set_locale("ko")
			await _sh.frames(2)


func test_the_stage_map_keeps_the_order_and_uses_the_width() -> void:
	var ui: UIManager = _sh.ui()
	for w: RegisteredWorld in _sh.services.worlds.list_worlds():
		for size: Vector2i in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2560, 1080)]:
			await _resize(size)
			var screen := ui.push(&"stage_select", {"world_id": w.module_id}) as StageSelectScreen
			await _sh.frames(3)
			var where: String = "%s %s" % [w.module_id, size]
			var order: Array = screen.find_children("Tile_*", "Button", true, false).map(func(b: Node) -> String: return String(b.name))
			var want: Array = screen.get_tile_ids().map(func(id: StringName) -> String: return "Tile_" + String(id).get_slice(".", 1))
			assert_array(order).override_failure_message(where).is_equal(want)
			var lines: Array = screen.find_child("Groups", true, false).get_children()
			assert_int(lines.size()).override_failure_message("%s: one line for each mission" % where).is_less_equal(w.world.missions.size())
			var widest: float = 0.0
			for line: Control in lines:
				var end: float = line.get_global_rect().end.x
				assert_float(end).override_failure_message("%s: a line leaves the screen" % where).is_less_equal(screen.size.x)
				var mine: float = 0.0
				for p: Node in line.get_children():
					if p is PanelContainer:
						mine += (p as Control).size.x
				widest = maxf(widest, mine)
			if Shipped.has(w.module_id):                    # 실측 하한은 출시 섬만 — 스테이지가 둘뿐인 섬은 줄이 짧은 것이 맞다(G-3)
				assert_float(widest).override_failure_message("%s: the widest line uses %.0f of %.0f" % [where, widest, screen.size.x]).is_greater(screen.size.x * 0.5)
			ui.pop()
			await _sh.frames(2)


func test_focus_stays_on_the_stage_when_the_layout_changes() -> void:
	await _resize(Vector2i(1280, 720))
	var screen := _sh.ui().push(&"stage_select", {"world_id": &"adventure_island"}) as StageSelectScreen
	await _sh.frames(3)
	screen.get_tile(&"adventure_island.s02").grab_focus()
	for size: Vector2i in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
		await _resize(size)
		var owner_c: Control = screen.get_viewport().gui_get_focus_owner()
		assert_object(owner_c).override_failure_message("focus was lost at %s" % size).is_same(screen.get_tile(&"adventure_island.s02"))


# ------------------------------------------------------------------ ③

func test_the_block_and_its_picture_never_overlap() -> void:
	for size: Vector2i in ScreenTour.SIZES:
		await _resize(size)
		for lang: String in ["ko", "en"]:
			_sh.services.localization.set_locale(lang)
			for def: BlockDefinition in _sh.services.blocks.get_all():
				var id: StringName = def.block_id
				var card := _sh.ui().open_modal(&"new_block_card", {"block_id": id, "stage_id": &""}) as NewBlockCard
				await _sh.frames(3)
				var where: String = "%s %s %s" % [id, lang, size]
				var block: Rect2 = card.preview_rects().get(String(id), Rect2()) as Rect2
				var art: Rect2 = card.arts()[0].get_global_rect()
				var box: Rect2 = (card.find_child("Card", true, false) as Control).get_global_rect()
				assert_bool(block.has_area() and art.has_area()).override_failure_message(where).is_true()
				assert_bool(block.intersects(art)).override_failure_message("%s: block %s over picture %s" % [where, block, art]).is_false()
				assert_bool(box.position.x <= block.position.x and box.end.x >= maxf(block.end.x, art.end.x)) \
						.override_failure_message("%s: outside the card %s (%s, %s)" % [where, box, block, art]).is_true()
				_sh.ui().close_modal(&"new_block_card")
				await _sh.frames(1)


# ------------------------------------------------------------------ ④

func test_press_and_opening_move_only_the_picture() -> void:
	for reduce: bool in [false, true]:
		_sh.services.settings.set_value(&"accessibility", &"reduce_motion", reduce)
		var modal: Control = _sh.ui().open_modal(&"confirm", {"title_key": "core.dialog.quit.title", "body_key": "core.dialog.quit.body",
				"confirm_key": "core.dialog.quit.confirm", "cancel_key": "core.dialog.quit.cancel"})
		var card: Control = modal.find_children("*", "PanelContainer", true, false)[0] as Control
		await _sh.frames(1)
		var b: Button = modal.find_child("Cancel", true, false) as Button
		var before: Rect2 = b.get_global_rect()
		var smallest: float = 1.0
		for i: int in range(40):
			if card.offset_transform_enabled:
				smallest = minf(smallest, card.offset_transform_scale.x)
			assert_that(b.get_global_rect()).is_equal(before)
			await get_tree().process_frame
		assert_bool(smallest < 1.0).override_failure_message("opening scale %f, reduce %s" % [smallest, reduce]).is_equal(not reduce)
		b.button_down.emit()
		await _wait(0.16)
		assert_float(HoverGrow.shown_scale(b)).is_equal_approx(1.0 if reduce else HoverGrow.PRESS, 0.001)
		assert_that(b.get_global_rect()).is_equal(before)
		b.button_up.emit()
		await _wait(0.16)
		assert_float(HoverGrow.shown_scale(b)).is_equal_approx(1.0, 0.001)
		_sh.ui().close_modal(&"confirm")
		await _sh.frames(2)


func _wait(sec: float) -> void:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(sec * 1000.0):
		await get_tree().process_frame
