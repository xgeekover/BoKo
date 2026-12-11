extends GdUnitTestSuite
## P4-FH(Phase 4 단계 6 — 허브·메뉴 화면) **판별력 시험(계획 ID 없음)**: 반박 검토 R-β 변이 R01~R07·R20·R21·R33·R34와 지적 RB-07(월드맵 Tab)·
## CR-I2-6(Compact 월드맵 카드가 이름표 줄을 덮음)을 **그려진 값 · 실제 목적지 · 키보드 길**로 본다(모델 사전만 보는 단언 금지 — PHASE4_STEP6_BRIEF §1):
##   · 월드맵: 고른 이름표에 실제 Enter 키 → 들어가기 요청(R01) · Tab만으로 고른 섬의 「스테이지」·「들어가기」에 닿고 선택이 바뀌지 않음 + ←→로 섬 고르기(RB-07) ·
##     완료 섬 이름표 ✓ 아이콘 텍스처(R02) · 남은 조건 3개 → 카드 줄 2개(R03 — WF-03 "최대 2개") · 들어가 본 섬 = 「새 섬」 줄 없음(R04) ·
##     Compact·Regular × ko·en × 글자 보통·크게에서 이름표 ≥ 64×64 · 카드가 이름표를 덮지 않음(R34 · CR-I2-6)
##   · 스테이지 선택: 위 막대 별 글 = 합/(3 × 타일 수)(R05) · 미션 둘째 스테이지 타일 → 미션 패널 「시작!」 → 실제 퍼즐 경로가 그 타일(R06) ·
##     실제 → 키로 잠긴 타일에 가면 아래 안내 줄에 남은 조건이 그려짐(R07) · Compact 타일 ≥ 64×64(R33)
##   · 첫 실행: 별명 칸에서 실제 Enter → 별명 저장 + 허브 경로(R20)
##   · 설정: 언어 되돌리기 토스트가 4.9 s 뒤에도 있고 되돌리기가 된다(R21 — 토스트 트윈을 직접 흘려 잰다, 벽시계 없음)
## **실물**: 실제 W1 모듈 + 견본 W2(tests/fixtures/modules/p4_w2) · 제품 화면·UIManager·GameManager·MissionService·StageManager·WorldManager.
## R03만 W2를 메모리 견본(tests/support/p4_world_fixture.gd add_w2 — 해금 조건 3개로 바꿈)으로 쓴다. **대역**: TestServices 기본(test_menu_p4.gd Rig).

const Rig = preload("res://tests/integration/ui/test_menu_p4.gd")
const Fixture = preload("res://tests/support/p4_world_fixture.gd")
const W1: StringName = &"adventure_island"
## 지금의 W2(P5-T — 실제 robo_factory가 res://modules에 있으면 그것, 없으면 견본 sample_w2 — TestModuleRoots). R03 메모리 견본은 MEM_W2
var W2: StringName = TestModuleRoots.w2_id()
const MEM_W2: StringName = &"sample_w2"
const COMPACT := Vector2i(1280, 720)
const REGULAR := Vector2i(1920, 1080)
const HIT_MIN: float = 64.0
## 배치 조합: [창, 수동 UI 배율(0 = 자동)] — Compact 1280×720 · Regular 1920×1080 · 1920×1080 @1.25(논리 1536×864 = Compact — UX-A03 창 조합에서 온 것)
const LAYOUTS: Array = [[Vector2i(1280, 720), 0.0], [Vector2i(1920, 1080), 0.0], [Vector2i(1920, 1080), 1.25]]
## 언어: ko · en · 의사 로캘 xx(en × 1.4 + 괄호 — 모듈 문장도, CR-I2-2). 번역이 길어지면 진짜 언어에서도 같은 결함(D-079 · D-090)
const LANGS: Array[String] = ["ko", "en", "xx"]

var _rig: Dictionary = {}


func after_test() -> void:
	if not _rig.is_empty():
		var ui: UIManager = _rig["ui"]
		if is_instance_valid(ui):
			(_rig["services"] as AppServices).settings.set_value(&"display", &"ui_scale_auto", true)
			ui.window_size_override = Vector2i.ZERO
			ui.recompute_scale()
			ui.apply_text_size("normal")
	Rig.close_rig(_rig)
	_rig = {}


func _s() -> AppServices:
	return _rig["services"]


func _ui() -> UIManager:
	return _rig["ui"]


func _sid(n: int) -> StringName:
	return StringName("adventure_island.s%02d" % n)


## 실제 키 한 번(누름 + 뗌) — 뷰포트 입력 길(초점 컨트롤 gui_input → 못 받으면 ui_* 초점 이동)
func _key(code: Key) -> void:
	for down: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = down
		get_viewport().push_input(ev)
		await get_tree().process_frame


func _focus_name() -> String:
	var f: Control = get_viewport().gui_get_focus_owner()
	return String(f.name) if f != null else "<none>"


# ================================================================================================ 월드맵
func _world_map(with: Array = ["w1", "w2"], world_map_flow: bool = true) -> WorldMapScreen:
	_rig = Rig.open_rig(self, with)
	if world_map_flow:
		Rig.to_world_map(_s())
	else:
		Rig.to_main_menu(_s())
	return _ui().push(&"world_map", {}) as WorldMapScreen


## R01: 이미 고른 섬 이름표에 **실제 Enter 키**(키보드 길) → 들어가기 요청(T6 enter_world) — 같은 섬 그대로
func test_enter_key_on_the_selected_tag_enters_that_island() -> void:
	var screen: WorldMapScreen = _world_map()
	await Rig.frames(self, 2)
	assert_str(String(screen.get_selected())).is_equal(String(W1))
	assert_str(_focus_name()).is_equal("Tag_" + String(W1))
	await _key(KEY_ENTER)
	var r: Route = _s().game.get_pending_route()
	assert_object(r).override_failure_message("Enter on the selected island tag did not ask to enter the island").is_not_null()
	assert_int(r.kind).is_equal(Route.Kind.HUB)
	assert_str(String(r.world_id)).is_equal(String(W1))


## RB-07(WF-03 "←→ 섬 선택, Enter 들어가기, Tab으로 상단 버튼" · UI_UX_SPEC §8 Tab = 위→아래·영역 단위): 섬이 둘 이상이어도 **Tab만으로** 고른 섬의
## 「스테이지」·「들어가기」·위 막대에 닿고, 그 사이 선택이 바뀌지 않는다(이름표 줄 = Tab 정지점 하나). 섬 고르기는 ←→(초점도 따라감)
func test_keyboard_only_reaches_the_selected_island_buttons_and_arrows_pick_islands() -> void:
	var screen: WorldMapScreen = _world_map()
	await Rig.frames(self, 2)
	assert_str(_focus_name()).is_equal("Tag_" + String(W1))
	var seen: PackedStringArray = PackedStringArray()
	for i: int in range(8):
		await _key(KEY_TAB)
		seen.append(_focus_name())
		assert_str(String(screen.get_selected())).override_failure_message("Tab changed the selected island (path %s)" % str(seen)) \
				.is_equal(String(W1))
	for want: String in ["Stages", "Enter", "Back", "Settings", "Tag_" + String(W1)]:
		assert_bool(seen.has(want)).override_failure_message("Tab never reached %s (path %s)" % [want, str(seen)]).is_true()
	assert_bool(seen.has("Tag_" + String(W2))).override_failure_message("Tab stopped on an unselected island tag (path %s)" % str(seen)) \
			.is_false()
	# 이름표 줄에서 → = 다음 섬 고르기(초점 따라감) · ← = 앞 섬
	screen.get_tag(W1).grab_focus()
	await _key(KEY_RIGHT)
	assert_str(String(screen.get_selected())).is_equal(String(W2))
	assert_str(_focus_name()).is_equal("Tag_" + String(W2))
	await _key(KEY_RIGHT)                                                     # 끝에서는 그대로
	assert_str(String(screen.get_selected())).is_equal(String(W2))
	await _key(KEY_LEFT)
	assert_str(String(screen.get_selected())).is_equal(String(W1))
	assert_str(_focus_name()).is_equal("Tag_" + String(W1))
	# 고른 섬의 「스테이지」를 키보드로: Tab으로 가서 Enter → 그 섬 스테이지 선택
	for j: int in range(8):
		await _key(KEY_TAB)
		if _focus_name() == "Stages":
			break
	assert_str(_focus_name()).is_equal("Stages")
	await _key(KEY_ENTER)
	assert_str(String(_ui().top_screen_id())).is_equal("stage_select")
	assert_str(String((_ui().get_top_screen() as StageSelectScreen).get_world_id())).is_equal(String(W1))


## R02: 완료 섬 이름표의 표식 = ✓ 아이콘(색만이 아님 — UI_UX_SPEC §8 색각) — 그려진 TextureRect의 텍스처
func test_completed_island_tag_draws_the_check_icon() -> void:
	_rig = Rig.open_rig(self)
	Rig.to_main_menu(_s())
	for i: int in range(1, 13):
		Rig.put_stage(_s(), "adventure_island.s%02d" % i, 3)
	Rig.put_world(_s(), "adventure_island", {"unlocked": true, "completed": true, "first_entered_at": 100})
	var screen := _ui().push(&"world_map", {}) as WorldMapScreen
	var mark: TextureRect = screen.get_tag(W1).find_child("Mark", true, false) as TextureRect
	assert_object(mark).override_failure_message("completed island tag has no mark icon").is_not_null()
	assert_object(mark.texture).is_not_null()
	assert_str(mark.texture.resource_path.get_file()).is_equal("check.svg")
	assert_bool(mark.is_visible_in_tree()).is_true()
	assert_object(screen.get_tag(W2).find_child("Mark", true, false)).is_null()   # 열렸지만 아직 안 끝낸 섬 = 표식 없음
	Rig.close_rig(_rig)
	# 잠긴 섬은 🔒(다른 모양)
	_rig = Rig.open_rig(self)
	Rig.to_main_menu(_s())
	screen = _ui().push(&"world_map", {}) as WorldMapScreen
	var lock: TextureRect = screen.get_tag(W2).find_child("Mark", true, false) as TextureRect
	assert_str(lock.texture.resource_path.get_file() if lock != null and lock.texture != null else "<none>").is_equal("lock.svg")


## 견본 W2(메모리) — 해금 조건 3개(모두 아직 못 채움)
func _three_condition_w2() -> InMemoryModuleSource:
	var src := InMemoryModuleSource.new()
	Fixture.add_w2(src)
	var world: Dictionary = src.get_json(String(MEM_W2), "world.json")
	world["unlock"] = {"mode": "all", "requires": [{"type": "stage_completed", "stage_id": "adventure_island.s10"},
			{"type": "stars_total_at_least", "stars": 30}, {"type": "xp_at_least", "xp": 500}]}
	src.put_json(String(MEM_W2), "world.json", world)
	return src


## R03(WF-03 "해금 조건 칩 최대 2개"): 남은 조건이 3개인 잠긴 섬 → 카드에 그려진 조건 줄 = 2
func test_locked_card_draws_at_most_two_unlock_lines() -> void:
	_rig = _open_with([ResModuleSource.new(Rig.W1_ROOT), _three_condition_w2()], ["adventure_island", String(MEM_W2)])
	Rig.to_main_menu(_s())
	assert_bool(_s().worlds.has_world(MEM_W2)).override_failure_message(str(_s().modules.get_report().to_dict())).is_true()
	var screen := _ui().push(&"world_map", {}) as WorldMapScreen
	screen.select_world(MEM_W2)
	var lines: int = 0
	for k: String in screen.get_status_keys():
		if k.begins_with("core.unlock."):
			lines += 1
	assert_int(lines).override_failure_message("unlock lines drawn: %s" % str(screen.get_status_keys())).is_equal(WorldMapModel.MAX_UNLOCK_LINES)
	assert_int(WorldMapModel.MAX_UNLOCK_LINES).is_equal(2)


## R04: 열린 다음 섬이라도 **이미 들어가 본 섬**은 "새 섬이 열렸어!"가 아니다(그려진 상태 줄)
func test_entered_island_is_not_new_again() -> void:
	_rig = Rig.open_rig(self)
	Rig.to_main_menu(_s())
	for i: int in range(1, 11):
		Rig.put_stage(_s(), "adventure_island.s%02d" % i, 1)
	Rig.put_world(_s(), "adventure_island", {"unlocked": true, "first_entered_at": 100})
	Rig.put_world(_s(), String(W2), {"unlocked": true, "first_entered_at": 200})
	var screen := _ui().push(&"world_map", {}) as WorldMapScreen
	screen.select_world(W2)
	assert_array(Array(screen.get_status_keys())).not_contains(["core.ui.banner.new_island"])
	screen.select_world(W1)
	assert_array(Array(screen.get_status_keys())).not_contains(["core.ui.banner.new_island"])


## R34 · CR-I2-6 · D-090: LAYOUTS × ko·en·xx × 글자 보통·크게, 어느 섬을 골라도 — 이름표 히트 영역 ≥ 64×64 · 섬 카드(누름을 가로채는 판)가
## 이름표를 덮지 않는다(고치기 전: Compact W2 카드 위 442 < 이름표 아래 502 — 이름표 가운데만 4 px 차로 눌림, P4-I2 CR-I2-6) · 이름표 이름이 다 보인다
## (고치기 전 xx: "Name shows 2 of 3 lines" — UX-A03·IT-LO-08 창 시험) · 카드와 그 안 누를 것·글이 화면 안(고치기 전 xx 크게: 「들어가기」·진행 글이 화면 밖)
func test_island_tags_are_big_enough_and_never_under_the_card() -> void:
	_rig = Rig.open_rig(self)
	Rig.to_world_map(_s())
	var problems: PackedStringArray = await _tag_problems()
	# 가장 긴 카드: 남은 조건 2줄 + 새 섬 + 쉬는 중 섬(제목 + 본문)까지 — 진행 기록이 있는 미등록 월드
	Rig.put_stage(_s(), "old_isle.s01", 2)
	problems.append_array(await _tag_problems())
	Rig.close_rig(_rig)
	# 남은 조건 2줄(해금 조건 3개 — 카드 줄 상한 2)인 잠긴 섬
	_rig = _open_with([ResModuleSource.new(Rig.W1_ROOT), _three_condition_w2()], ["adventure_island", String(MEM_W2)])
	Rig.to_world_map(_s())
	problems.append_array(await _tag_problems())
	assert_array(Array(problems)).is_empty()


## Compact 3D 섬 줄은 이름표 줄과 함께 올라간다 — 섬 가운데가 이름표 위에(가려지지 않게), 위 막대 아래에
func test_compact_island_row_moves_up_with_the_tags() -> void:
	_rig = Rig.open_rig(self)
	Rig.to_world_map(_s())
	var ui: UIManager = _ui()
	ui.replace(&"main_menu", {})
	for win: Vector2i in [COMPACT, REGULAR]:
		ui.window_size_override = win
		ui.recompute_scale()
		var screen := ui.push(&"world_map", {}) as WorldMapScreen
		var map := (load("res://presentation/menus/world_map/world_map_3d.tscn") as PackedScene).instantiate() as WorldMap3D
		map.setup(_s(), {})
		add_child(map)
		(_rig["nodes"] as Array).append(map)
		await Rig.frames(self, 4)
		assert_object(screen.get_map()).is_same(map)
		assert_float(map.get_screen_y()).is_equal_approx(screen.island_row_y(), 0.001)
		var cam: Camera3D = map.find_child("Camera", true, false) as Camera3D
		var top_bar: Control = screen.find_child("TopBar", true, false) as Control
		for id: StringName in map.get_visible_ids():
			var at: Vector2 = cam.unproject_position(map.get_island(id).global_position)
			var tag: Rect2 = screen.get_tag(id).get_global_rect()
			assert_float(at.y).override_failure_message("%dx%d island %s centre %s not above its tag %s" % [win.x, win.y, String(id), str(at),
					str(tag)]).is_less(tag.position.y)
			assert_float(at.y).is_greater(top_bar.get_global_rect().end.y)
			assert_float(absf(at.x - tag.get_center().x)).is_less(tag.size.x * 0.5)   # 같은 칸
		ui.pop()
		map.free()
		(_rig["nodes"] as Array).erase(map)
		await Rig.frames(self, 1)


func _tag_problems() -> PackedStringArray:
	var problems := PackedStringArray()
	var ui: UIManager = _ui()
	ui.replace(&"main_menu", {})                     # 바탕(pop이 남기는 화면) — 월드맵은 조합마다 새로 push
	_ensure_pseudo()
	for layout: Array in LAYOUTS:
		await _set_layout(layout)
		for text_size: String in ["normal", "large"]:
			ui.apply_text_size(text_size)
			for lang: String in LANGS:
				_s().localization.set_locale(lang)
				var screen := ui.push(&"world_map", {}) as WorldMapScreen
				await Rig.frames(self, 3)
				for id: StringName in screen.get_tag_ids():
					screen.select_world(id)
					await Rig.frames(self, 2)
					var where: String = "%s/%s/%s/selected=%s" % [_layout_name(layout), text_size, lang, String(id)]
					var card: Control = screen.find_child("Card", true, false) as Control
					var view: Rect2 = screen.get_viewport_rect()
					if not view.encloses(card.get_global_rect().grow(-0.5)):
						problems.append("%s card %s outside the screen %s" % [where, str(card.get_global_rect()), str(view)])
					problems.append_array(_inside_problems(card, card.get_global_rect(), "%s card" % where))
					for tid: StringName in screen.get_tag_ids():
						var tag: Button = screen.get_tag(tid)
						var r: Rect2 = tag.get_global_rect()
						if r.size.x < HIT_MIN - 0.5 or r.size.y < HIT_MIN - 0.5:
							problems.append("%s tag %s %s < 64x64" % [where, String(tid), str(r.size)])
						if card.get_global_rect().intersects(r):
							problems.append("%s card %s covers tag %s %s" % [where, str(card.get_global_rect()), String(tid), str(r)])
						if not view.encloses(r.grow(-0.5)):
							problems.append("%s tag %s %s outside the screen" % [where, String(tid), str(r)])
						problems.append_array(_inside_problems(tag, r, "%s tag %s" % [where, String(tid)]))
						var nl: Label = tag.find_child("Name", true, false) as Label
						if nl == null or not nl.has_meta(AutoFit.META_OK) or not AutoFit.is_fit(nl):
							problems.append("%s tag %s name not fitted by AutoFit (meta %s)" % [where, String(tid),
									str(nl.get_meta(AutoFit.META_OK, "none")) if nl != null else "no label"])
				ui.pop()
				await Rig.frames(self, 1)
	_s().localization.set_locale("ko")
	return problems


## 의사 로캘 xx(Core + 모듈 문장 — 제품 LocalizationManager)
func _ensure_pseudo() -> void:
	if not _s().localization.is_pseudo_locale_registered():
		assert_bool(_s().localization.register_pseudo_locale().ok).is_true()


func _set_layout(layout: Array) -> void:
	var manual: float = float(layout[1])
	_s().settings.set_value(&"display", &"ui_scale_auto", manual == 0.0)
	if manual > 0.0:
		_s().settings.set_value(&"display", &"ui_scale", manual)
	_ui().window_size_override = layout[0] as Vector2i
	_ui().recompute_scale()
	await Rig.frames(self, 2)


static func _layout_name(layout: Array) -> String:
	var win: Vector2i = layout[0]
	return "%dx%d@%s" % [win.x, win.y, "auto" if float(layout[1]) == 0.0 else str(layout[1])]


## 그 판 안의 보이는 글·누를 것이 다 들어가는가: 줄바꿈 글은 숨은 줄 없음(UX-A03과 같은 규칙) · 보이는 Control 사각형이 판 사각형 안(넘쳐 그려지지 않음)
static func _inside_problems(root: Control, box: Rect2, where: String) -> PackedStringArray:
	var out := PackedStringArray()
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c: Node in n.get_children():
			if c is CanvasItem and not (c as CanvasItem).is_visible_in_tree():
				continue
			stack.append(c)
			var ctl := c as Control
			if ctl == null:
				continue
			if ctl is Label and (ctl as Label).autowrap_mode != TextServer.AUTOWRAP_OFF \
					and (ctl as Label).get_visible_line_count() < (ctl as Label).get_line_count():
				out.append("%s: %s shows %d of %d lines ('%s')" % [where, String(root.get_path_to(ctl)), (ctl as Label).get_visible_line_count(),
						(ctl as Label).get_line_count(), (ctl as Label).text])
			var r: Rect2 = ctl.get_global_rect()
			if r.has_area() and not box.grow(0.5).encloses(r):
				out.append("%s: %s %s spills out of %s" % [where, String(root.get_path_to(ctl)), str(r), str(box)])
	return out


## D-090: 줄바꿈 글자 맞춤(AutoFit.fit_wrapped_label) — 테마 크기에서 3줄인 폭이면 85 %까지 줄여 2줄에 넣고, 실제 Label도 그 폭에서 2줄로 그린다(잰 줄 수 = 그린 줄 수)
func test_wrapped_fit_shrinks_a_name_into_two_lines() -> void:
	_rig = Rig.open_rig(self)
	Rig.to_main_menu(_s())
	var host: Control = _ui().replace(&"main_menu", {})
	var l: Label = UiBuild.wrap_label("", &"BodyLabel")
	l.text = "Windy Lighthouse Islands"
	host.add_child(l)
	await Rig.frames(self, 1)
	var base: int = AutoFit.base_size(l)
	var lo: int = AutoFit.min_size(base)
	assert_int(lo).is_less(base)
	var width: float = -1.0
	for w: int in range(120, 600, 2):                                         # 테마 크기 3줄 · 85 % 2줄이 되는 폭을 찾는다
		if AutoFit.wrapped_lines(l, l.text, base, float(w)) == 3 and AutoFit.wrapped_lines(l, l.text, lo, float(w)) <= 2:
			width = float(w)
			break
	assert_float(width).override_failure_message("no width where shrinking helps").is_greater(0.0)
	assert_bool(AutoFit.fit_wrapped_label(l, width, 2)).is_true()
	assert_bool(AutoFit.is_fit(l)).is_true()
	assert_int(l.get_theme_font_size(&"font_size")).is_less(base)
	l.max_lines_visible = 2
	l.custom_minimum_size.x = width + 2.0
	l.size = Vector2(width + 2.0, 0.0)
	await Rig.frames(self, 2)
	assert_int(l.get_line_count()).override_failure_message("label draws %d lines at %f" % [l.get_line_count(), width]).is_less_equal(2)
	assert_int(l.get_visible_line_count()).is_equal(l.get_line_count())
	# 너무 좁으면 맞추지 못했다고 알린다(말줄임으로 숨기지 않는다 — 창 시험이 "does not fit even at 85 %"로 잡는다)
	assert_bool(AutoFit.fit_wrapped_label(l, 40.0, 2)).is_false()
	assert_bool(AutoFit.is_fit(l)).is_false()
	l.free()


# ================================================================================================ 스테이지 선택
func _stage_select() -> StageSelectScreen:
	if _ui().get_stack_ids().is_empty():
		_ui().replace(&"world_map", {})
	return _ui().push(&"stage_select", {"world_id": W1}) as StageSelectScreen


## R05: 위 막대 별 글 = 얻은 별 합 / (3 × 스테이지 수) — W1 12 스테이지 = /36
func test_star_total_label_counts_three_stars_per_stage() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	Rig.to_world_map(_s())
	Rig.put_stage(_s(), "adventure_island.s01", 3)
	Rig.put_stage(_s(), "adventure_island.s02", 1)
	var screen: StageSelectScreen = _stage_select()
	var total: Label = screen.find_child("StarTotal", true, false) as Label
	assert_str(total.text).is_equal("4/36")


## R06: 미션 둘째 스테이지 타일(m02의 s04 — 미션 오퍼의 다음 = 첫 스테이지 s03)을 누르고 미션 패널 「시작!」 → **실제 퍼즐 경로의 stage_id = s04**
func test_tile_of_a_later_mission_stage_starts_that_stage() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	var s: AppServices = _s()
	Rig.to_world_map(s)
	for i: int in range(1, 4):
		Rig.put_stage(s, "adventure_island.s%02d" % i, 3)
	s.save.get_data().missions["adventure_island.m01"] = {"state": "completed"}
	var screen: StageSelectScreen = _stage_select()
	assert_bool(screen.is_enterable(_sid(4))).is_true()
	var offer: MissionOffer = s.missions.get_offer(&"adventure_island.npc_lumi")
	assert_str(String(offer.mission.mission_id)).is_equal("adventure_island.m02")
	assert_str(String(offer.next_stage_id)).is_equal(String(_sid(3)))       # 오퍼만 보면 s03 — 누른 타일과 다르다
	screen.get_tile(_sid(4)).pressed.emit()
	assert_str(String(_ui().top_screen_id())).is_equal("mission_panel")
	var start: Button = _ui().get_top_screen().find_child("Start", true, false) as Button
	assert_object(start).is_not_null()
	assert_bool(start.disabled).is_false()
	start.pressed.emit()
	var r: Route = s.game.get_pending_route()
	assert_object(r).override_failure_message("start did not request a puzzle").is_not_null()
	assert_int(r.kind).is_equal(Route.Kind.PUZZLE)
	assert_str(String(r.stage_id)).is_equal(String(_sid(4)))


## R07: **실제 → 키**로 잠긴 타일에 초점이 가면 아래 안내 줄에 남은 조건 문장이 그려진다(마우스 누름과 같은 안내 — WF-05)
func test_keyboard_focus_on_a_locked_tile_draws_the_unlock_hint() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	Rig.to_world_map(_s())
	var screen: StageSelectScreen = _stage_select()
	await Rig.frames(self, 3)
	assert_str(_focus_name()).is_equal("Tile_s01")
	var hint: LocText = screen.find_child("Hint", true, false) as LocText
	assert_str(hint.text).is_equal("")
	await _key(KEY_RIGHT)
	assert_str(_focus_name()).is_equal("Tile_s02")
	assert_bool(screen.is_enterable(_sid(2))).is_false()
	assert_str(hint.get_key()).is_equal("core.unlock.stage_completed")
	assert_str(hint.text).is_not_empty()
	assert_bool(hint.text.contains(tr("adventure_island.stage.s01.title"))).override_failure_message("hint '%s'" % hint.text).is_true()


## R33 · D-090: LAYOUTS × ko·en·xx × 글자 보통·크게 스테이지 타일 — 히트 영역 ≥ 64×64(제품 값 — 검출기 판별력은 P4-FT) · 제목이 다 보이고
## 타일 안 글·별 줄이 타일 밖으로 넘쳐 그려지지 않음(고치기 전 xx: "Title shows 2 of 3 lines" — UX-A03·IT-LO-08 창 시험)
func test_stage_tiles_are_big_enough_in_every_layout() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	Rig.to_world_map(_s())
	_ensure_pseudo()
	var problems := PackedStringArray()
	for layout: Array in LAYOUTS:
		await _set_layout(layout)
		for text_size: String in ["normal", "large"]:
			_ui().apply_text_size(text_size)
			for lang: String in LANGS:
				_s().localization.set_locale(lang)
				var screen: StageSelectScreen = _stage_select()
				await Rig.frames(self, 3)
				var where: String = "%s/%s/%s" % [_layout_name(layout), text_size, lang]
				for sid: StringName in screen.get_tile_ids():
					var tile: Button = screen.get_tile(sid)
					var r: Rect2 = tile.get_global_rect()
					if r.size.x < HIT_MIN - 0.5 or r.size.y < HIT_MIN - 0.5:
						problems.append("%s %s %s" % [where, String(sid), str(r.size)])
					problems.append_array(_inside_problems(tile, r, "%s %s" % [where, String(sid)]))
				_ui().pop()
				await Rig.frames(self, 1)
	_s().localization.set_locale("ko")
	assert_array(Array(problems)).is_empty()


# ================================================================================================ 첫 실행 · 설정
## R20: 별명 칸에 쓰고 **실제 Enter**(text_submitted) = 「이걸로 할래」 — 별명 저장 + 첫 월드 허브 경로(건너뛰기가 아님)
func test_enter_in_the_nickname_field_saves_the_nickname() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	Rig.to_main_menu(_s())
	_ui().replace(&"main_menu", {})
	var screen := _ui().push(&"first_run", {}) as FirstRunScreen
	screen.press_next()
	await Rig.frames(self, 1)
	screen.get_field().grab_focus()
	screen.set_nickname_text("별빛")
	await _key(KEY_ENTER)
	assert_str(_s().save.get_data().nickname).is_equal("별빛")
	var r: Route = _s().game.get_pending_route()
	assert_object(r).is_not_null()
	assert_int(r.kind).is_equal(Route.Kind.HUB)


## R21(WF-11 §1 · UI_UX_SPEC §10.2 "5초 되돌리기 토스트"): 언어를 바꾸면 뜬 되돌리기 토스트가 **4.9 s 뒤에도** 있고 「되돌리기」가 듣는다.
## 시간은 토스트 트윈을 직접 흘린다(Tween.custom_step — 벽시계·부하와 무관). 다 흐르면(5.9 s) 사라진다
func test_language_undo_toast_lasts_five_seconds() -> void:
	_rig = Rig.open_rig(self, [])
	Rig.to_main_menu(_s())
	_ui().replace(&"main_menu", {})
	var screen: Control = _ui().push(&"settings", {})
	screen.call(&"select_tab", &"language")
	var before: Array[Tween] = get_tree().get_processed_tweens()
	screen.call(&"press_locale", "en")
	var toast: Control = _ui().get_toast_node()
	assert_object(toast).is_not_null()
	assert_str(String(toast.call(&"get_key"))).is_equal("core.ui.toast.language_undo")
	var mine: Array[Tween] = []
	for t: Tween in get_tree().get_processed_tweens():
		if not before.has(t):
			mine.append(t)
	assert_int(mine.size()).is_greater(0)
	for t2: Tween in mine:
		t2.custom_step(4.9)
	assert_bool(is_instance_valid(toast) and not toast.is_queued_for_deletion()) \
			.override_failure_message("undo toast gone before 5 s").is_true()
	assert_object(_ui().get_toast_node()).is_same(toast)
	var undo: Button = toast.call(&"get_action_button")
	assert_bool(undo != null and undo.is_visible_in_tree()).is_true()
	undo.pressed.emit()
	assert_str(_s().localization.get_locale()).is_equal("ko")
	# 같은 길을 한 번 더 — 이번에는 끝까지 흘리면 사라진다(토스트가 영원히 남지도 않는다)
	before = get_tree().get_processed_tweens()
	screen.call(&"press_locale", "en")
	await Rig.frames(self, 1)
	var toast2: Control = _ui().get_toast_node()
	assert_object(toast2).is_not_null()
	for t3: Tween in get_tree().get_processed_tweens():
		if not before.has(t3):
			t3.custom_step(5.9)
	assert_bool(not is_instance_valid(toast2) or toast2.is_queued_for_deletion()).is_true()
	_s().settings.set_locale("ko")


# ================================================================================================ 도우미
## Rig.open_rig와 같은 조립 — 모듈 출처만 바꿔서(R03 메모리 견본)
## (P5-T) module_filter = 고른 월드만(res://modules에 다른 월드가 있어도 시험의 뜻 그대로 — 비면 거르지 않음)
func _open_with(sources: Array, module_filter: Array = []) -> Dictionary:
	var s: AppServices = TestServices.build({"real_catalogs": true, "module_sources": sources, "module_filter": module_filter})
	s.localization.load_core_catalogs()
	s.settings.load_or_default()
	s.settings.apply_all()
	s.modules.discover_all()
	s.save.load_or_create()
	var overlay := CanvasLayer.new()
	overlay.layer = 50
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(overlay)
	var ui := UIManager.new()
	ui.layer = 10
	add_child(ui)
	ui.setup(s, null, overlay)
	return {"services": s, "ui": ui, "overlay": overlay, "nodes": [ui, overlay]}
