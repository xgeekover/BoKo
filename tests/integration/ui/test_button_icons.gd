extends GdUnitTestSuite
## 모든 단추에 그림(REQ-UI-012 Must 「모든 버튼에 아이콘」 · UI_UX_SPEC §1.5) — P8-K, Core 0.3.5. 글을 천천히 읽는 아이가 그림으로 고르게.
## **훑는 법**: 화면 순회(screen_tour.gd — 실제 W1 흐름 + UIManager 화면 표 자동 열거)의 멈춤마다 그 화면의 **모든 보이는 단추**를 본다. 새 화면은 표에 오르면
##   저절로 들어온다. 순회가 열지 않는 상자 · 칸은 여기서 더 연다(_extra — 끝내기 · 기본값 · 지우기 · 모두 빼기 확인, 이야기 고르기 칸, 꾸미기 칸 넷 · 살까 상자,
##   안내의 「다음」, 되돌리기 토스트, 편집기 ⋯ 메뉴 · 숫자 말풍선). 넘겨야 보이는 단추도 본다(보이는 사각형이 아니라 나무에서 보임으로 센다).
## **단추** = BaseButton 전부 + 편집기가 직접 그리는 누름 조각(BlockView.Part에 누름 처리기가 걸린 것 — 팔레트 타일 · 블록 머리 · 칩 · 머리줄 도구 · 말풍선 단추).
##   끌거나 쓰는 것(슬라이더 · 글 칸 · 3D 미리보기)은 단추가 아니다.
## **그림** = Button.icon(파일에서 온 텍스처 — 자리만 비우는 투명 그림은 세지 않음) · 단추 안에 보이는 TextureRect · 편집기의 코드로 그린 꺾쇠.
## **예외**는 EXEMPT 한 표뿐(까닭 필수). 아무것도 걸리지 않는 줄이 남아도 실패한다 — 표가 낡아 구멍이 되지 않게.
## 실물 = 셸 전부 · 화면 · 테마 · 카탈로그 · 실제 모듈 4개. 대역 = TestServices(ShellFixture 기본).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const ScreenTour = preload("res://tests/integration/ui/screen_tour.gd")
const P4Shell = preload("res://tests/support/p4_shell.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
const Windowed = preload("res://tests/ui/test_puzzle_layout_windowed.gd")
const ConfirmDialog = preload("res://presentation/ui/overlays/confirm_dialog.gd")

## "<화면 ID>|<노드 이름 꼴(String.match)>" → 까닭. 글 · 숫자 자체가 그림이거나, 스스로 그림을 그리거나, 단추가 아닌 누름 자리
const EXEMPT: Dictionary = {
	"first_run|Locale_*": "언어 카드 — 그 언어로 쓴 이름이 곧 고를 것(읽을 수 있는 글자를 고른다). 카드 위에 지구본 그림",
	"settings|Locale_*": "언어 카드 — 첫 실행과 같은 카드(탭에 지구본 그림)",
	"first_run|Suggest?": "별명 추천 칩 — 글이 고를 별명 그 자체",
	"settings|Choice_max_fps_*": "숫자 칩 — 숫자가 그림(30 · 60 · 120)",
	"settings|Choice_offer_hints_after_failures_?": "숫자 칩 1~5 — 숫자가 그림(「끄기」는 그림이 있다 — 아래에서 따로 단언)",
	"parent_corner|Break_?0": "숫자 칩 20 · 30분 — 숫자가 그림",
	"parent_corner|Break_45": "숫자 칩 45분 — 숫자가 그림",
	"parent_corner|GateHold": "꾹 누르기 — 채워지는 원을 단추가 스스로 그린다(ParentHoldButton._draw)",
	"parent_corner|EraseHold": "꾹 누르기 — 위와 같은 단추",
	"update|GateHold": "꾹 누르기 — 위와 같은 단추(「새 버전」의 어른 확인)",
	"studio_name|Look_*": "낱말 카드 — 글이 고를 낱말 그 자체(고른 것은 ✓ 그림, STUDIO.md 3.6절)",
	"studio_name|Place_*": "낱말 카드 — 위와 같음",
	"coding_editor|Step-10": "숫자 칩 −10 — 숫자가 그림(±1은 − · ＋ 그림)",
	"coding_editor|Step10": "숫자 칩 ＋10 — 숫자가 그림",
	"coding_editor|Chip_*": "블록 위 숫자 칩 — 숫자가 그림",
	"coding_editor|Head:value_number": "숫자 블록 — 블록이 곧 숫자(그 안의 칩)",
	"coding_editor|Socket_*": "단추가 아님 — 값 · 조건 블록이 끼는 자리(안의 블록에 그림이 있다)",
	"coding_editor|Empty": "단추가 아님 — 블록을 놓는 빈 자리(누르면 그 자리를 고름)",
	"main_menu|TestScene": "개발용 — 디버그 빌드에만 있음(출시 앱에는 없다 — test_debug_only_buttons가 단언)",
	"main_menu|ExploreTest": "개발용 — 위와 같음",
}
## 뒤쪽 섬의 퍼즐(숫자 칩 · 이름 칩 · 조건 · 함수 · 변수 블록이 있는 스테이지 — 첫 섬 s01에는 없다). 프로그램 = 그 스테이지 ★3 기준 해답
const Shipped = preload("res://tests/support/shipped_worlds.gd")
const LATER_STAGES: Array[StringName] = [&"adventure_island.s08", &"robo_factory.s06", &"mystery_forest.s08", &"space_adventure.s09"]
## 그림이 생긴 화면들 — 글이 그림 옆에 그대로 들어가는지 크기 둘 × 글자 둘 × 언어 셋(xx = 긴 말)에서 잰다
const FIT_STOPS: Array[String] = ["explore_hud:w1_hub", "mission_panel:w1_lumi_available", "pause:w1_hub", "pause:w1_puzzle", "character_status:wardrobe",
		"character_status:achievements", "first_run:nickname", "boot_error:boot_failed", "boot_error:already_running", "settings:sound", "settings:display",
		"settings:accessibility", "settings:gameplay", "parent_corner:content", "notice:read_only", "confirm:quit", "coach:default", "world_map:w1_cards",
		"world_map:w1_locked_card"]
const SHOP_ITEM: StringName = &"core.cos_hat_straw"

var _sh: ShellFixture = null
var _tour: ScreenTour = null
var _problems: PackedStringArray = PackedStringArray()
var _used: Dictionary = {}          # EXEMPT 키 → 걸린 수
var _judged: int = 0                # 본 단추 수
var _extra_done: Dictionary = {}    # _extra가 연 상자 이름 → true


func before_test() -> void:
	_sh = await ScreenTour.open_shell(self)
	_tour = ScreenTour.new()
	_problems.clear()
	_used.clear()
	_judged = 0
	_extra_done.clear()


func after_test() -> void:
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


# ------------------------------------------------------------------------------------------------ 판정

## root 아래 보이는 단추 전부(넘김 영역에 가려진 것도)
static func buttons_of(root: Node) -> Array[Control]:
	var out: Array[Control] = []
	_collect(root, out)
	return out


static func _collect(n: Node, out: Array[Control]) -> void:
	if n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
		return
	var c := n as Control
	if c != null and is_button(c):
		out.append(c)
		if c is BaseButton:
			return                             # 단추 안은 그 단추의 그림 · 글
	for k: Node in n.get_children():        # 블록 머리 안의 칩처럼 누름 조각 안에 또 누름 조각이 있다
		_collect(k, out)


static func is_button(c: Control) -> bool:
	return c is BaseButton or (c is BlockView.Part and (c as BlockView.Part).handler.is_valid())


static func has_picture(c: Control) -> bool:
	var b := c as Button
	if b != null and b.icon != null and not b.icon.resource_path.is_empty():
		return true
	for n: Node in c.find_children("*", "TextureRect", true, false):
		var t := n as TextureRect
		if t.texture != null and not t.texture.resource_path.is_empty() and t.is_visible_in_tree() and t.size.x >= 1.0 and t.size.y >= 1.0:
			return true
	for k: Node in c.get_children():                       # 편집기 머리줄의 접기 · ◀ ▶ = 코드로 그린 꺾쇠(파일 없는 그림)
		if k is ProgramAreaView.Chevron and (k as Control).is_visible_in_tree():
			return true
	return false


## 표에서 찾는 이름: "<화면>|<노드 이름>" — 블록 머리는 모두 이름이 Head라 블록 ID를 붙인다(Head:value_number)
static func key_of(id: StringName, c: Control) -> String:
	var part := c as BlockView.Part
	var tail: String = ":" + String(part.block.block_id) if part != null and part.role == &"head" and part.block != null else ""
	return "%s|%s%s" % [id, c.name, tail]


func _judge(id: StringName, where: String, root: Node) -> void:
	if root == null:
		_problems.append("%s: nothing is open" % where)
		return
	for c: Control in buttons_of(root):
		var key: String = key_of(id, c)
		_judged += 1
		if has_picture(c):
			continue
		var why: String = ""
		for k: Variant in EXEMPT.keys():
			if key.match(String(k)):
				why = String(k)
		if why.is_empty():
			_problems.append("%s: button %s '%s' has no icon" % [where, String(root.get_path_to(c)), tr(String(c.get("text"))) if c.get("text") != null else ""])
		else:
			_used[why] = int(_used.get(why, 0)) + 1


# ------------------------------------------------------------------------------------------------ 순회 밖 상자

func _extra(stop: Dictionary) -> void:
	var ui: UIManager = _sh.ui()
	var root: Node = ScreenTour.root_of(stop)
	match "%s:%s" % [stop["id"], stop["state"]]:
		"main_menu:default":
			(root.find_child("Quit", true, false) as Button).pressed.emit()
			await _confirm_box("quit")
		"settings:sound":
			(root.find_child("Defaults", true, false) as Button).pressed.emit()
			await _confirm_box("defaults")
		"parent_corner:content":
			root.find_child("EraseHold", true, false).emit_signal(&"held")
			await _confirm_box("erase")
		"coding_editor:ready":
			ui.open_modal(&"confirm", CodingEditorScreen.CLEAR_DIALOG)   # 편집기 ⋯ → 「모두 지우기」가 여는 상자 그대로
			await _confirm_box("clear_all")
			var editor: BlockEditor = (root as CodingEditorScreen).editor
			editor.more_menu().visible = true
			editor.popover.open(Rect2(200.0, 200.0, 64.0, 48.0), Rect2(Vector2.ZERO, editor.size), "n1", &"steps", 50, -999, 999)
			await _sh.frames(2)
			_judge(&"coding_editor", "coding_editor:ready+popups", root)
			_extra_done["popover"] = editor.popover.is_open()
			editor.popover.close()
			editor.more_menu().visible = false
			await _sh.frames(1)
		"world_map:default":
			var map := root as WorldMapScreen
			map.open_story_picker([&"intro", &"complete"] as Array[StringName])
			await _sh.frames(2)
			_judge(&"world_map", "world_map:story_picker", root)
			_extra_done["story_picker"] = map.is_story_picker_open()
			map.close_story_picker()
		"character_status:wardrobe":
			var cs := root as CharacterStatusScreen
			for slot: StringName in CharacterStatusScreen.SLOTS:
				cs.select_slot(slot)
				await _sh.frames(2)
				_judge(&"character_status", "character_status:slot_%s" % slot, root)
			cs.open_confirm(SHOP_ITEM)
			await _sh.frames(2)
			_judge(&"character_status", "character_status:buy_confirm", root)
			_extra_done["buy_confirm"] = cs.is_confirm_open()
			cs.close_confirm()
		"coach:default":
			var coach := root as CoachOverlay
			coach.show_step("core.editor.coach.step_first", null, true)   # 한 단계 첫 안내 — 「다음」이 있는 말풍선
			await _sh.frames(2)
			_judge(&"coach", "coach:next", root)
			_extra_done["coach_next"] = coach.next_button().is_visible_in_tree()
			coach.hide_coach()
		"toast:save_failed":
			ui.show_action_toast("core.ui.toast.language_undo", {"from": "English"}, "core.ui.undo", Callable(), 3600.0)
			await _sh.frames(4)
			_judge(&"toast", "toast:undo", root)
			_extra_done["toast_undo"] = root.find_children("*", "Button", true, false).size() > 0


## 뒤쪽 섬의 편집기: 기준 해답을 놓은 상태 · 첫 이름 칩의 고르기 칸
func _later_puzzles() -> void:
	var p := P4Shell.new()
	p.suite = self
	p.sh = _sh
	_sh.services.stage_manager.allow_locked = true
	for sid: StringName in LATER_STAGES:
		if not await p.to_world_map() or not await p.enter_stage(sid, p.reference_program(sid, 3)):
			_problems.append("%s did not open" % sid)
			continue
		await _sh.frames(4)
		var screen := _sh.ui().get_top_screen() as CodingEditorScreen
		_judge(&"coding_editor", "coding_editor:%s" % sid, screen)
		_extra_done["puzzle_" + String(sid)] = screen != null
		_sh.services.game.leave_stage(Route.Kind.MAIN_MENU)
		await _sh.idle()
	_sh.services.stage_manager.allow_locked = false


func _confirm_box(id: String) -> void:
	await _sh.frames(3)
	var ui: UIManager = _sh.ui()
	var open: bool = ui.top_screen_id() == &"confirm"
	_extra_done["confirm_" + id] = open
	if not open:
		return
	var box: Node = ui.get_top_screen()
	_judge(&"confirm", "confirm:" + id, box)
	var want: Array = ConfirmDialog.ICONS.get(id, [])
	var confirm := box.find_child("Confirm", true, false) as Button
	if confirm.icon == null or confirm.icon.resource_path.get_file().get_basename() != String(want[0]).get_file():
		_problems.append("confirm:%s: the confirm picture is %s, want %s" % [id, confirm.icon.resource_path if confirm.icon != null else "none", want[0]])
	ui.close_modal(&"confirm")
	await _sh.frames(2)


# ------------------------------------------------------------------------------------------------ 시험

## @test-id BUG-0113
## 모든 화면 · 상자의 모든 보이는 단추에 그림이 있다(예외 = EXEMPT 표). 고치기 전 코드: 일시정지 · 확인 · 알림 · 부팅 오류 · 안내 「다음」 · 첫 실행
## 「건너뛰기」 · 살까 상자 「그만두기」 · 허브 「월드맵」 · 미션 「나중에」 · 꾸미기 칸 · 섬 모자 · 설정의 고르기 단추에서 실패한다
func test_every_visible_button_has_an_icon() -> void:
	var at_stop := func(stop: Dictionary) -> void:
		_judge(stop["id"] as StringName, "%s:%s" % [stop["id"], stop["state"]], ScreenTour.root_of(stop))
		await _extra(stop)
	await _tour.walk(_sh, at_stop)
	_sh.ui().close_modal(&"notice")
	await _later_puzzles()
	assert_array(Array(_tour.open_failures)).override_failure_message("screens that did not open: %s" % str(_tour.open_failures)).is_empty()
	assert_array(Array(_tour.not_visited())).override_failure_message("screens not visited: %s" % str(_tour.not_visited())).is_empty()
	assert_array(Array(_tour.w1_missing())).override_failure_message("W1 states not reached: %s" % str(_tour.w1_missing())).is_empty()
	for box: String in ["confirm_quit", "confirm_defaults", "confirm_erase", "confirm_clear_all", "popover", "story_picker", "buy_confirm", "coach_next", "toast_undo",
			"puzzle_adventure_island.s08", "puzzle_robo_factory.s06", "puzzle_mystery_forest.s08", "puzzle_space_adventure.s09"]:
		assert_bool(bool(_extra_done.get(box, false))).override_failure_message("extra box '%s' did not open" % box).is_true()
	assert_array(Array(_problems)).override_failure_message("%d buttons without an icon:\n%s" % [_problems.size(), "\n".join(_problems)]).is_empty()
	assert_int(_judged).override_failure_message("only %d buttons were looked at" % _judged).is_greater(500)   # 실측 914(기본 설정 · 한 크기 · ko)
	var stale := PackedStringArray()
	for k: Variant in EXEMPT.keys():
		if not _used.has(k):
			stale.append(String(k))
	assert_array(Array(stale)).override_failure_message("exception rows that matched nothing (remove them): %s" % str(stale)).is_empty()


## 그림이 생겨도 글이 잘리거나 단추끼리 겹치거나 화면 밖으로 나가지 않는다: Compact 1280×720 · Regular 1920×1080 × 보통 · 큰 글자 × ko · en · xx,
## 큰 글자 · Compact에서는 고대비도. 확인 상자는 순회가 여는 끝내기 상자에 나머지 셋(지우기 · 모두 빼기 · 기본값)과 살까 상자 · 안내 「다음」을 더한다
func test_labels_still_fit_beside_the_icons() -> void:
	var ui: UIManager = _sh.ui()
	var s: AppServices = _sh.services
	assert_bool(s.localization.register_pseudo_locale().ok).is_true()
	var problems := PackedStringArray()
	var combos: Array[int] = [0]
	var measure := func(where: String, root: Callable) -> void:
		for size: Vector2i in ScreenTour.SIZES:
			ui.window_size_override = size
			ui.recompute_scale()
			for look: String in ["normal", "large", "large_hc"]:
				if look == "large_hc" and size != Vector2i(1280, 720):
					continue
				s.settings.set_value(&"accessibility", &"text_size", "large" if look.begins_with("large") else "normal")
				s.settings.set_value(&"accessibility", &"high_contrast", look == "large_hc")
				for lang: String in ["ko", "en", "xx"]:
					s.localization.set_locale(lang)
					await _sh.frames(4)
					problems.append_array(Windowed.clip_problems(root.call() as Node, ui.get_viewport().get_visible_rect(),
							"%s %dx%d/%s/%s" % [where, size.x, size.y, look, lang]))
					combos[0] += 1
		ui.window_size_override = Vector2i.ZERO
		ui.recompute_scale()
		s.settings.set_value(&"accessibility", &"text_size", "normal")
		s.settings.set_value(&"accessibility", &"high_contrast", false)
		s.localization.set_locale("ko")
		await _sh.frames(2)
	var seen: Dictionary = {}
	var at_stop := func(stop: Dictionary) -> void:
		var key: String = "%s:%s" % [stop["id"], stop["state"]]
		if not FIT_STOPS.has(key):
			return
		seen[key] = true
		var root: Node = ScreenTour.root_of(stop)
		await measure.call(key, func() -> Node: return root)
		if key == "coach:default":
			(root as CoachOverlay).show_step("core.editor.coach.step_first", null, true)
			await measure.call("coach:next", func() -> Node: return (root as CoachOverlay).bubble())
			(root as CoachOverlay).hide_coach()
		elif key == "character_status:wardrobe":
			(root as CharacterStatusScreen).open_confirm(SHOP_ITEM)
			await measure.call("character_status:buy_confirm", func() -> Node: return root.get_node_or_null(^"BuyConfirm"))
			(root as CharacterStatusScreen).close_confirm()
	await _tour.walk(_sh, at_stop)
	for id: String in ["erase", "clear_all", "defaults"]:
		ui.open_modal(&"confirm", {"title_key": "core.dialog.%s.title" % id, "body_key": "core.parent.erase.body" if id == "erase" else "core.dialog.%s.body" % id,
				"confirm_key": "core.dialog.%s.confirm" % id, "cancel_key": "core.dialog.%s.cancel" % id})
		await _sh.frames(2)
		await measure.call("confirm:" + id, func() -> Node: return ui.get_top_screen())
		ui.close_modal(&"confirm")
	assert_array(FIT_STOPS.filter(func(k: String) -> bool: return not seen.has(k))).override_failure_message("stops that did not come").is_empty()
	assert_int(combos[0]).is_equal((FIT_STOPS.size() + 5) * 15)
	assert_array(Array(problems)).override_failure_message("%d problems:\n%s" % [problems.size(), "\n".join(problems)]).is_empty()


## 예외는 좁다: 숫자 줄의 「끄기」 · 「끔」과 켜기 · 끄기는 예외가 아니고 그림이 있다. 표의 꼴이 다른 단추를 삼키지 않는다
func test_exceptions_stay_narrow() -> void:
	for key: String in ["settings|Choice_reduce_motion_true", "settings|Choice_window_mode_windowed", "pause|Resume", "first_run|Skip", "first_run|Use",
			"parent_corner|Break_0", "coding_editor|Step1", "coding_editor|Step-1", "main_menu|Quit"]:
		var hit: Array = EXEMPT.keys().filter(func(k: Variant) -> bool: return key.match(String(k)))
		assert_array(hit).override_failure_message("%s is swallowed by %s" % [key, str(hit)]).is_empty()
	for k: Variant in EXEMPT.keys():
		assert_int(String(EXEMPT[k]).length()).override_failure_message("%s has no reason" % k).is_greater(5)
	var ui: UIManager = _sh.ui()
	var settings: Control = ui.push(&"settings", {})
	settings.call(&"select_tab", &"gameplay")
	await _sh.frames(3)
	assert_bool(has_picture(settings.find_child("Choice_offer_hints_after_failures_0", true, false) as Control)).is_true()
	ui.pop()
	var corner: Control = ui.push(&"parent_corner", {})
	corner.call(&"pass_gate")
	await _sh.frames(3)
	assert_bool(has_picture(corner.find_child("Break_0", true, false) as Control)).is_true()
	ui.pop()


## 확인 상자의 그림은 그 일에 맞는다: 없애는 일(지우기 · 모두 빼기)은 휴지통이고 체크가 아니다 · 카탈로그의 모든 확인 상자가 표에 있다 ·
## 표에 없는 상자는 조심(⚠) · 인수로 준 그림이 먼저 · 취소는 휴지통도 ✕도 아니다
func test_confirm_dialog_icons_fit_the_action() -> void:
	for id: Variant in ConfirmDialog.ICONS.keys():
		var row: Array = ConfirmDialog.ICONS[id]
		for icon: Variant in row:
			var path: String = (UiBuild.ICON_ROOT if String(icon).contains("/") else UiBuild.UI_ICON_DIR) + String(icon) + ".svg"
			assert_bool(ResourceLoader.exists(path)).override_failure_message("%s: no icon file %s" % [id, path]).is_true()
		assert_str(String(row[1])).is_not_equal("close")
		assert_str(String(row[1])).is_not_equal("editor/trash")
	for danger: String in ["erase", "clear_all"]:
		assert_str(String(ConfirmDialog.icons_for({"confirm_key": "core.dialog.%s.confirm" % danger})[0])).is_equal("editor/trash")
	assert_array(ConfirmDialog.icons_for({"confirm_key": "core.dialog.something_new.confirm"})).is_equal(["warn", "back"])
	assert_array(ConfirmDialog.icons_for({"confirm_key": "core.dialog.quit.confirm", "confirm_icon": "home", "cancel_icon": "map"})).is_equal(["home", "map"])
	var texts: Dictionary = UiCheck.core_catalog_texts(false)
	var boxes := PackedStringArray()
	for k: Variant in texts.keys():
		var key: String = String(k).get_slice(":", 1) if String(k).contains(":") else String(k)
		if key.begins_with("core.dialog.") and key.ends_with(".confirm"):
			var id: String = key.trim_prefix("core.dialog.").trim_suffix(".confirm")
			if id != "shop_buy" and not boxes.has(id):   # 살까 상자 = 보코 상태 화면 안 상자(공용 확인 상자가 아님 — WF-12)
				boxes.append(id)
	assert_int(boxes.size()).override_failure_message("no confirm dialogs found in the catalog").is_greater(3)
	for id2: String in boxes:
		assert_bool(ConfirmDialog.ICONS.has(id2)).override_failure_message("core.dialog.%s has no icon row in confirm_dialog.gd ICONS" % id2).is_true()


## 한 메뉴 안에서 한 그림 = 한 뜻: 허브 · 퍼즐 일시정지의 단추 그림이 서로 다 다르다(「출발점으로」와 「메인 메뉴」가 같은 집 그림이던 것)
func test_pause_menu_icons_are_distinct() -> void:
	var seen: Dictionary = {}
	var at_stop := func(stop: Dictionary) -> void:
		if stop["id"] != &"pause":
			return
		var by_icon: Dictionary = {}
		for c: Control in buttons_of(ScreenTour.root_of(stop)):
			var path: String = (c as Button).icon.resource_path if (c as Button).icon != null else "none"
			assert_bool(by_icon.has(path)).override_failure_message("%s: %s and %s share %s" % [stop["state"], by_icon.get(path, ""), c.name, path]).is_false()
			by_icon[path] = String(c.name)
		seen[String(stop["state"])] = by_icon.size()
	await _tour.walk(_sh, at_stop, ["w1"] as Array[String])
	assert_int(int(seen.get("w1_hub", 0))).is_equal(6)       # 계속하기 · 출발점으로 · 월드맵 · 배움 노트 · 설정 · 메인 메뉴
	assert_int(int(seen.get("w1_puzzle", 0))).is_equal(7)    # 계속하기 · 다시 실행 · 처음 자리로 · 섬으로 · 배움 노트 · 설정 · 메인 메뉴


## (D-193 검토) 「보코」는 어디서나 보코 얼굴 — 허브는 조끼, 월드맵은 학사모였다(한 그림 = 한 뜻, UI_UX_SPEC 7.6절). 학사모(배운 것)는 꾸미기 탭에도 쓰지 않는다
func test_the_boko_button_has_one_picture_everywhere() -> void:
	var seen: Dictionary = {}
	var at_stop: Callable = func(stop: Dictionary) -> void:
		var b: Button = null
		var root: Node = ScreenTour.root_of(stop)
		if root is ExploreHud:
			b = (root as ExploreHud).get_boko_button()
		elif root is WorldMapScreen:
			b = (root as WorldMapScreen).get_character_button()
		if b != null:
			seen[StringName(stop["id"])] = b.icon.resource_path
	await _tour.walk(_sh, at_stop, ["w1"] as Array[String])
	assert_int(seen.size()).is_greater_equal(2)
	for id: StringName in seen.keys():
		assert_str(String(seen[id])).override_failure_message(String(id)).is_equal("res://assets/ui/icons/ui/boko.svg")
	assert_str(String(CharacterStatusScreen.TAB_ICONS[&"wardrobe"])).is_not_equal(UiBuild.UI_ICON_DIR + "cap.svg")


## @test-id BUG-0114
## 섬(모듈)이 가진 모자 · 배지 그림이 실제로 보인다 — 모듈 상대 경로를 풀지 않아 꾸미기 타일 · 배지 칸이 빈 그림이던 것
func test_module_owned_item_icons_resolve() -> void:
	var checked: int = 0
	for w: RegisteredWorld in _sh.services.worlds.list_worlds():
		var one: int = 1 if Shipped.has(w.module_id) else 0
		for cid: StringName in w.world.cosmetic_ids:
			var def: CosmeticDefinition = _sh.services.progression.get_cosmetic(cid)
			var path: String = UiBuild.def_icon_path(_sh.services, cid, def.icon)
			assert_bool(ResourceLoader.exists(path)).override_failure_message("%s: icon '%s' → '%s'" % [cid, def.icon, path]).is_true()
			checked += one
		var aid := StringName(String(w.module_id) + ".ach_world_complete")
		var ach: AchievementDefinition = _sh.services.progression.get_achievement(aid)
		if ach == null and one == 0:                       # 끼운 섬은 완주 배지가 없어도 된다(업적은 선택) — 출시 섬은 있어야 한다
			continue
		assert_bool(ResourceLoader.exists(UiBuild.def_icon_path(_sh.services, aid, ach.icon))).override_failure_message("%s: badge icon" % aid).is_true()
		checked += one
	assert_int(checked).is_equal(8)
	assert_str(UiBuild.def_icon_path(_sh.services, &"core.cos_hat_straw", "res://a.svg")).is_equal("res://a.svg")
	assert_str(UiBuild.def_icon_path(null, &"adventure_island.cos_hat_leaf", "assets/ui/x.png")).is_equal("")


## 개발용 단추(예외 두 줄)는 디버그 빌드에만 있다 — 출시 빌드의 메인 메뉴에는 없고, 남은 단추는 모두 그림이 있다
func test_debug_only_buttons() -> void:
	await _sh.close()
	var platform := FakePlatform.new()
	platform.debug_build = false
	_sh = await ScreenTour.open_shell(self, {"platform": platform})
	var menu: Node = _sh.ui().get_top_screen()
	assert_str(String(_sh.ui().top_screen_id())).is_equal("main_menu")
	assert_object(menu.find_child("TestScene", true, false)).is_null()
	assert_object(menu.find_child("ExploreTest", true, false)).is_null()
	assert_int(buttons_of(menu).size()).is_greater(2)
	for c: Control in buttons_of(menu):
		assert_bool(has_picture(c)).override_failure_message("%s has no icon" % c.name).is_true()
