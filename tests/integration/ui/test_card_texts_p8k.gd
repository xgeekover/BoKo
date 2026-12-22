extends GdUnitTestSuite
## P8-K(Core 0.3.5) — 만들어 놓고 아무도 못 보던 글 둘:
##   ⑥ 섬 설명(REQ-MOD-029 Must — manifest `description`이 월드 선택 설명에 표시된다): 월드맵 섬 카드의 제 줄. 잠긴 섬에도 보이고 쉬는 중 섬에는 없다.
##   ⑦ 달리기(REQ-CHAR-003 · WF-04 「⇧ 달리기」): 첫 방문 「조작 안내」 카드와 배움 노트의 다시 보기.
## 덤: 허브 위 띠(그림이 생긴 「월드맵」 단추)가 긴 말 · 큰 글자에서 섬 이름 칩을 덮지 않는다.
## 글이 들어가는지는 언어 셋(ko · en · 의사 로캘 xx) × 글자 둘 × 크기 둘에서 잰다. 실물 = 셸 · 실제 모듈 4개 · 카탈로그. 대역 = TestServices(ShellFixture 기본).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const ScreenTour = preload("res://tests/integration/ui/screen_tour.gd")
const P4Shell = preload("res://tests/support/p4_shell.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
const Shipped = preload("res://tests/support/shipped_worlds.gd")
const SIZES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1920, 1080)]
const TEXT_SIZES: Array[String] = ["normal", "large"]
const LANGS: Array[String] = ["ko", "en", "xx"]
const W1: StringName = &"adventure_island"
const EPS: float = 1.0

var _sh: ShellFixture = null
var _p: P4Shell = null


func before_test() -> void:
	_sh = await ScreenTour.open_shell(self)
	_p = P4Shell.new()
	_p.suite = self
	_p.sh = _sh
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()


func after_test() -> void:
	_sh.ui().window_size_override = Vector2i.ZERO
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


## 크기 × 글자 × 언어마다 check(where)를 부른다
func _each_combo(check: Callable) -> int:
	var n: int = 0
	for size: Vector2i in SIZES:
		_sh.ui().window_size_override = size
		_sh.ui().recompute_scale()
		for ts: String in TEXT_SIZES:
			_sh.services.settings.set_value(&"accessibility", &"text_size", ts)
			for lang: String in LANGS:
				assert_bool(_sh.services.localization.set_locale(lang).ok).is_true()
				await _sh.frames(4)
				await check.call("%dx%d/%s/%s" % [size.x, size.y, ts, lang])
				n += 1
	return n


## 이름표 줄 · 위 막대를 덮지 않고, 설명이 다 보이고, 태그라인과 다른 줄에 있다 — 섬 넷 모두
func test_world_card_shows_the_manifest_description() -> void:
	assert_bool(await _p.to_world_map()).is_true()
	var map := _sh.ui().get_top_screen() as WorldMapScreen
	var desc := map.find_child("Description", true, false) as Label
	assert_object(desc).override_failure_message("the island card has no description line").is_not_null()
	if desc == null:
		return
	var worlds: Array[RegisteredWorld] = _sh.services.worlds.list_worlds()
	assert_array(worlds.map(func(w: RegisteredWorld) -> StringName: return w.module_id)).contains(Shipped.IDS)
	var problems := PackedStringArray()
	var check := func(where: String) -> void:
		for w: RegisteredWorld in worlds:
			map.select_world(w.module_id)
			await _sh.frames(3)
			var at: String = "%s %s" % [where, w.module_id]
			var card: Control = map.find_child("Card", true, false) as Control
			var tagline := map.find_child("Tagline", true, false) as Label
			if desc.text != w.manifest.description or not desc.is_visible_in_tree():
				problems.append("%s: description line shows '%s'" % [at, desc.text])
				continue
			if desc.tr(desc.text) == desc.text:
				problems.append("%s: no text for %s" % [at, desc.text])
			if desc.get_line_count() > desc.get_visible_line_count() or desc.get_line_count() > 2:
				problems.append("%s: %d lines, %d visible" % [at, desc.get_line_count(), desc.get_visible_line_count()])
			if not card.get_global_rect().grow(EPS).encloses(desc.get_global_rect()):
				problems.append("%s: description leaves the card" % at)
			if desc.get_global_rect().position.y + EPS < tagline.get_global_rect().end.y:
				problems.append("%s: description sits beside or over the tagline" % at)
			if not map.get_viewport().get_visible_rect().grow(EPS).encloses(card.get_global_rect()):
				problems.append("%s: card leaves the screen %s" % [at, card.get_global_rect()])
			for id: StringName in map.get_tag_ids():
				if map.get_tag(id).get_global_rect().intersects(card.get_global_rect()):
					problems.append("%s: card covers the name tag %s" % [at, id])
			problems.append_array(UiCheck.text_clip_problems(card, at))
	assert_int(await _each_combo(check)).is_equal(12)
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()


## 쉬는 중(모듈이 없는) 섬에는 설명이 없고, 다른 섬을 고르면 다시 보인다 — 진행이 있는 섬 모듈을 뺀 저장
func test_description_is_hidden_for_a_resting_world() -> void:
	var card := WorldCard.new()
	card.world_id = &"sleepy_isle"
	card.state = &"resting"
	var e: WorldMapModel.Entry = WorldMapModel._entry(card, null, ProgressView.new())
	assert_str(e.description_key).is_empty()
	assert_bool(await _p.to_world_map()).is_true()
	var map := _sh.ui().get_top_screen() as WorldMapScreen
	var desc := map.find_child("Description", true, false) as Label
	map._entries.append(e)
	map.select_world(&"sleepy_isle")
	await _sh.frames(2)
	assert_bool(desc.visible).is_false()
	map.select_world(W1)
	await _sh.frames(2)
	assert_bool(desc.visible).is_true()


func _open_hud() -> ExploreHud:
	assert_bool(await _p.enter_world(W1)).is_true()
	var hub: WorldHubController = _p.hub()
	await _p.wait_until(func() -> bool: return hub.get_busy() == &"cutscene")
	hub.get_hook_host().skip_cutscene()
	assert_bool(await _p.wait_until(func() -> bool: return hub.get_busy() == &"" and _sh.ui().top_screen_id() == &"explore_hud")).is_true()
	return _sh.ui().get_top_screen() as ExploreHud


## 첫 방문 카드에 달리기(Shift)가 보인다 · 카드 안에 다 들어간다 · 그 키가 정말 달리기 키다 · 위 띠의 두 묶음이 겹치지 않는다
func test_controls_card_tells_that_shift_runs() -> void:
	var hud: ExploreHud = await _open_hud()
	assert_bool(hud.is_controls_card_visible()).is_true()
	var card := hud.find_child("Controls", true, false) as Control
	var run := card.find_child("RunKey", true, false) as Label
	assert_object(run).override_failure_message("the controls card does not mention running").is_not_null()
	if run == null:
		return
	var shift: bool = false
	for ev: InputEvent in InputMap.action_get_events(InputManager.RUN):
		if ev is InputEventKey and ((ev as InputEventKey).physical_keycode == KEY_SHIFT or (ev as InputEventKey).keycode == KEY_SHIFT):
			shift = true
	assert_bool(shift).override_failure_message("the run action is not on Shift — the card would lie").is_true()
	var left := hud.find_child("TopLeft", true, false) as Control
	var right := hud.find_child("TopRight", true, false) as Control
	var problems := PackedStringArray()
	var check := func(where: String) -> void:
		var xx: bool = where.ends_with("xx")                    # 의사 로캘은 글자를 바꿔 쓴다(Shíft) — 있는지만 본다
		if not run.is_visible_in_tree() or not (xx or run.tr(run.text).contains("Shift")):
			problems.append("%s: run line = '%s'" % [where, run.tr(run.text)])
		for l: Node in card.find_children("*", "Label", true, false):
			if not card.get_global_rect().grow(EPS).encloses((l as Control).get_global_rect()):
				problems.append("%s: %s leaves the card" % [where, l.name])
		if not hud.get_viewport().get_visible_rect().grow(EPS).encloses(card.get_global_rect()):
			problems.append("%s: card leaves the screen" % where)
		problems.append_array(UiCheck.text_clip_problems(card, where))
		if left.get_global_rect().end.x > right.get_global_rect().position.x + EPS:
			problems.append("%s: the top band overlaps (left end %d, right start %d)" % [where, left.get_global_rect().end.x, right.get_global_rect().position.x])
		if not xx:                                             # ko · en은 큰 글자에서도 글을 숨기지 않는다
			for b: Button in [hud.get_world_map_button(), hud.get_boko_button()]:
				if b.text.is_empty():
					problems.append("%s: %s lost its words" % [where, b.name])
		elif hud.get_world_map_button().text.is_empty() and hud.get_world_map_button().tooltip_text.is_empty():
			problems.append("%s: icon-only button without a tooltip" % where)
	assert_int(await _each_combo(check)).is_equal(12)
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()


## 카드를 닫은 뒤 다시 볼 곳(배움 노트 → 다시 보기 → 조작 안내): 세 줄을 차례로 — 걷기 · 달리기 · 길 안내
func test_notes_replay_includes_running() -> void:
	var guide: Control = _sh.ui().push(&"learning_guide", {"tab": &"tutorial"})
	await _sh.frames(3)
	guide.call(&"open_replay", &"controls")
	await _sh.frames(2)
	var text := guide.find_child("ReplayText", true, false) as Label
	var next := guide.find_child("Next", true, false) as Button
	var seen := PackedStringArray([text.text])
	while next.is_visible_in_tree() and not next.disabled and seen.size() < 9:
		next.pressed.emit()
		await _sh.frames(1)
		seen.append(text.text)
	assert_array(Array(seen)).is_equal([ExploreHud.KEY_CONTROLS, ExploreHud.KEY_CONTROLS_RUN, ExploreHud.KEY_CONTROLS_GUIDE])
	_sh.ui().pop()
