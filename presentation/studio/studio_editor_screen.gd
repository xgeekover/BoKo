class_name StudioEditorScreen
extends Control
## 스튜디오 고치기 화면 `studio_editor`(STUDIO.md 3.2 ~ 3.4절 · 6.2절 · 그림 ST-2 ~ ST-4). 목록이 push한다 — StudioService.current를 고친다.
## 두 쪽: ① 판(StudioBoardPage — 캔버스 · 도구 칸 · 카드) ② 목표 · 블록(StudioGoalsPage). 이 파일 = 위 막대(뒤로 · 제목 · 걸음 칩) · 아래 막대 ·
##   쪽 넘김 · 말 칩 · 저장과 풀어 보기.
## 판이 바뀌면(StudioBoard.changed) 한 프레임에 한 번 commit(): StudioService.touch()(팔레트 · 옛 풀이 확인 · 1초 뒤 저장) → 두 쪽을 다시 그림.
## 규칙 · 저장 · 검사는 여기에 없다(6.2절) — StudioBoard의 까닭 코드와 StudioService의 문제 코드를 아이 말로 옮길 뿐이다.
## 뒤로: 카드가 열렸으면 카드 닫기 → 2쪽이면 1쪽 → 1쪽이면 목록으로(UIManager.pop). Backspace는 지우개라 화면을 떠나지 않는다.

enum Page { BOARD, GOALS }

## 배치 숫자(UI_UX_SPEC 4.2절의 m · g · T · B와 같은 값)
const LAYOUT: Dictionary = {
	"compact": {"m": 12.0, "g": 12.0, "top": 72.0, "bar": 88.0, "button": 64.0, "primary": Vector2(200.0, 80.0), "chips_x": 330.0},
	"regular": {"m": 16.0, "g": 16.0, "top": 88.0, "bar": 112.0, "button": 72.0, "primary": Vector2(256.0, 88.0), "chips_x": 480.0},
}
const BAR_GAP: float = 16.0
const CHIP_GAP: float = 12.0
const STATUS_ICON: float = 32.0
const STATUS_MIN: float = 410.0             # 말 칩의 가장 좁은 폭. ko · en은 큰 글자에서도 이보다 넓다(418) — 아래 단계는 더 긴 언어에서만
const ERASER_KEY: String = "core.studio.btn.eraser"
const STEPS: Array[Array] = [[1, "Step_board", "core.studio.step.board"], [2, "Step_goals", "core.studio.step.goals"],
		[3, "Step_solve", "core.studio.step.solve"], [4, "Step_name", "core.studio.step.name"]]
## 쪽이 바뀐 뒤 이만큼은 막대의 단추를 받지 않는다 — 「다음」을 두 번 누른 손이 새 쪽의 「풀어 보기」까지, 「판으로」를 두 번 누른 손이 되돌리기까지 누르지 않게
const PAGE_REST_SEC: float = 0.5
## 까닭 · 알림처럼 읽어야 하는 말은 이만큼 머문 뒤에야 "이대로는 못 풀어"로 바뀐다
const LINE_HOLD_SEC: float = 1.5
const HELD_LINES: Array[String] = ["core.studio.no.", "core.studio.dropped.", "core.studio.line.restored", "core.studio.line.board_changed",
		"core.studio.line.blocks_changed", "core.studio.line.meet", "core.studio.line.needs_pack", "core.studio.sub.need_gift"]
## 1쪽 「다음」을 막는 문제. 목표는 2쪽에서 고르고, 길이 없는 판은 말해 줄 뿐 막지 않는다
const STOPS_NEXT: Array[StringName] = [StudioService.ALREADY_DONE, StudioService.BROKEN]
const SAVE_FAILED_TOAST: String = "core.ui.toast.save_failed"

var board_page: StudioBoardPage = null
var goals_page: StudioGoalsPage = null
var back_button: Button = null
var undo_button: Button = null
var redo_button: Button = null
var eraser_button: Button = null
var size_button: Button = null
var to_board_button: Button = null
var primary_button: Button = null
var chips: Array[StudioStepChip] = []

var _services: AppServices = null
var _ui: UIManager = null
var _doc: StudioDoc = null
var _page: Page = Page.BOARD
var _dirty: bool = false
var _dropped: bool = false                  # 이번 고침에서 목표가 저절로 꺼졌다고 이미 말했다
var _packs_changed: bool = false
var _page_msec: int = -1000                 # 쪽을 바꾼 때
var _hold_msec: int = 0                     # 지금 말을 이때까지 둔다
var _way_due: bool = false                  # 풀 길이 없음을 말할 차례(끄는 중 · 읽는 중이면 기다린다)
var _way_said: StringName = &""             # 이미 말한 까닭 — 다시 풀 수 있게 될 때까지 1쪽에서 되풀이하지 않는다
var _save_failed: bool = false
var _mode: String = "compact"
var _painting_background: bool = false
var _title: Label = null
var _status: Panel = null
var _status_icon: TextureRect = null
var _status_text: LocText = null
var _size_text: LocText = null
var _size_short: bool = false                              # 판 크기 단추에 숫자만(긴 언어의 좁은 창)


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
	_doc = _open_doc()
	UiBuild.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_top()
	board_page = StudioBoardPage.new()
	board_page.setup(services, _doc)
	add_child(board_page)
	goals_page = StudioGoalsPage.new()
	goals_page.setup(services, _doc)
	goals_page.visible = false
	add_child(goals_page)
	_build_bar()
	board_page.said.connect(say)
	board_page.tool_changed.connect(_on_tool_changed)
	goals_page.said.connect(say)
	goals_page.pack_changed.connect(func() -> void: _packs_changed = true)
	_doc.board.changed.connect(_on_board_changed)
	_doc.board.goal_dropped.connect(_on_goal_dropped)
	services.studio.list_changed.connect(_on_saved)
	services.studio.current_changed.connect(_refresh_bars)
	services.studio.way_known.connect(_on_way_known)
	services.events.settings_changed.connect(_on_settings_changed)
	_read_settings()
	_refresh_bars()
	board_page.say_hint()


func bind_ui(ui: UIManager) -> void:
	_ui = ui
	board_page.bind_ui(ui)
	goals_page.bind_ui(ui)


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):     # F6 단독 실행(ARCHITECTURE §4.3-3)
		return
	resized.connect(apply_layout)
	apply_layout()
	board_page.canvas.grab_focus(true)                     # 처음부터 방향키로 칸을 옮길 수 있게(초점 테두리는 키를 누르면 보인다)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_THEME_CHANGED:
			if is_node_ready() and not _painting_background:
				apply_layout.call_deferred()
		NOTIFICATION_TRANSLATION_CHANGED:
			if is_node_ready():
				apply_layout.call_deferred()


func _process(_delta: float) -> void:
	if _dirty:
		commit()
	if _way_due and not board_page.is_painting() and Time.get_ticks_msec() >= _hold_msec:
		_say_no_way()


## 화면을 떠날 때(뒤로 · 풀어 보기 · 전환): 끌던 것을 마치고, 기다리던 고침을 알리고, 구독을 끊는다
func teardown() -> void:
	if _services == null:
		return
	_settle()
	for pair: Array in [[_doc.board.changed, _on_board_changed], [_doc.board.goal_dropped, _on_goal_dropped], [_services.studio.list_changed, _on_saved],
			[_services.studio.current_changed, _refresh_bars], [_services.studio.way_known, _on_way_known], [_services.events.settings_changed, _on_settings_changed]]:
		if (pair[0] as Signal).is_connected(pair[1] as Callable):
			(pair[0] as Signal).disconnect(pair[1] as Callable)


## 화면 계약 선택 메서드 — 판 위 작은 카드(스위치 잇기 · 판 크기)가 떠 있나(UIManager — 토스트 · 쉬어 가기 카드를 미룬다)
func has_blocking_overlay() -> bool:
	return board_page != null and board_page.has_card()


## Esc · ←. true = 여기서 처리함, false = UIManager가 목록으로 pop
func handle_back() -> bool:
	if _ui != null and _ui.is_backspace_back():
		return true
	if board_page.has_card():
		board_page.close_card()
		board_page.say_hint()
		return true
	if _page == Page.GOALS:
		show_page(Page.BOARD)
		return true
	_settle()
	return false


# ------------------------------------------------------------------------------------------------ 고침 · 저장

## 판을 고친 뒤 한 번: 서비스에 알리고(자동 저장 · 옛 풀이 확인) 화면을 지금 판에 맞춘다
func commit() -> void:
	_dirty = false
	_way_due = false                                       # 옛 판의 답 — 새 판은 서비스가 처음부터 다시 본다
	var solution: StringName = _services.studio.touch()
	board_page.refresh()
	goals_page.refresh()
	_refresh_bars()
	if solution == StudioService.NEEDS_SOLVE and not _dropped:
		say("core.studio.line.blocks_changed" if _packs_changed else "core.studio.line.board_changed")
	elif solution == StudioService.RESTORED:
		say("core.studio.line.restored_stars" if _doc.is_ready() else "core.studio.line.restored")
	elif _page == Page.GOALS:
		goals_page.say_next()
	_dropped = false
	_packs_changed = false


## 풀 길을 다 찾아봤다(서비스가 매 프레임 조금씩). 없음이 확실하면 말할 차례를 적어 둔다
func _on_way_known(answer: StringName) -> void:
	_way_due = answer == StudioSolver.NO
	if not _way_due:
		_way_said = &""


## "이대로는 못 풀어 …" — 1쪽에서는 같은 까닭을 되풀이하지 않는다(다리를 놓고 스위치를 가지러 가는 아이를 재촉하지 않게). 2쪽은 언제나 지금 맞는 말을 보인다
func _say_no_way() -> void:
	_way_due = false
	if _services.studio.way() != StudioSolver.NO:
		return
	var problems: Array[StringName] = _services.studio.problems()
	if problems.is_empty() or (_page == Page.BOARD and problems[0] == _way_said):
		return
	_way_said = problems[0]
	say(goals_page.problem_key(problems[0]))


func undo() -> void:
	board_page.end_stroke()
	board_page.say_hint()                                  # 아까 한 말("깃발 목표를 껐어")은 되돌리면 맞지 않는다
	if _doc.board.undo():
		_ui_sound(&"core.sfx.rewind")


func redo() -> void:
	board_page.end_stroke()
	board_page.say_hint()
	if _doc.board.redo():
		_ui_sound(&"core.sfx.rewind")


## 떠나기 앞에: 끌던 것을 마치고 기다리던 고침을 서비스에 알린다. 파일 쓰기는 서비스 몫이다 — touch() 1초 뒤 Main의 poll()이, 풀어 보기는 playable_stage()가,
## 앱을 끌 때는 App이 쓴다(화면은 저장을 직접 부르지 않는다 — ARCHITECTURE R-19)
func _settle() -> void:
	board_page.end_stroke()
	if _dirty:
		commit()


## 저장이 끝날 때마다 온다. 실패하면 토스트 한 번(다시 되면 다음 실패 때 또 알린다)
func _on_saved() -> void:
	var failed: bool = _services.studio.has_save_failed()
	if failed and not _save_failed and _ui != null:
		_ui.show_toast(SAVE_FAILED_TOAST, {}, UiTokens.TOAST_LONG_SEC)
	_save_failed = failed


func _on_board_changed() -> void:
	_dirty = true


func _on_goal_dropped(goal: StringName) -> void:
	_dropped = true
	board_page.goal_was_dropped = true
	say("core.studio.dropped.%s" % goal)


# ------------------------------------------------------------------------------------------------ 쪽 · 풀어 보기

func get_page() -> Page:
	return _page


func show_page(page: Page) -> void:
	if page == _page:
		return
	board_page.end_stroke()
	board_page.close_card()
	if _dirty:
		commit()
	var f: Control = get_viewport().gui_get_focus_owner()
	var quiet: bool = f == null or not f.has_focus(true)     # 마우스로 넘겼으면 초점 테두리도 숨긴 채 옮긴다
	_page = page
	_page_msec = Time.get_ticks_msec()
	board_page.visible = page == Page.BOARD
	goals_page.visible = page == Page.GOALS
	_refresh_bars()
	apply_layout()
	if page == Page.BOARD:
		board_page.say_hint()
		board_page.canvas.grab_focus(quiet)
	else:
		goals_page.say_next()
		primary_button.grab_focus(quiet)


## 큰 단추: 1쪽 「다음」 · 2쪽 「풀어 보기」. 문제가 있으면 넘어가지 않고 까닭을 말한다(목표가 없는 것은 2쪽에서 고르므로 1쪽에서는 막지 않는다)
func press_primary() -> void:
	if _page == Page.GOALS:
		start_solving()
		return
	board_page.end_stroke()
	if _dirty:
		commit()
	var problems: Array[StringName] = _services.studio.problems()
	if problems.is_empty() or not STOPS_NEXT.has(problems[0]):
		show_page(Page.GOALS)
	else:
		_explain(problems[0])


## 「풀어 보기」(6.2절 계약): 문제가 없으면 실제 퍼즐 화면으로. 돌아오면 목록이 이 화면을 다시 연다
func start_solving() -> void:
	_settle()
	var stage: StageDefinition = _services.studio.playable_stage(StudioService.PROVE)      # 아직 다 못 본 길 찾기도 여기서 마저 한다
	if stage == null:
		var problems: Array[StringName] = _services.studio.problems()
		if problems.is_empty():                             # 저장을 못 쓰는 실행 — 고칠 판이 없다
			say("core.studio.line.closed")
			return
		if problems[0] == StudioService.NO_GOAL:
			show_page(Page.GOALS)
		_explain(problems[0])
		return
	if not _services.game.play_studio_stage(stage, _doc.title_args(), {"studio_id": _doc.studio_id, "open": &"editor"}).ok:
		say("core.studio.line.closed")


func _explain(problem: StringName) -> void:
	_way_due = false
	_way_said = problem
	say(goals_page.problem_key(problem))
	UiMotion.shake(primary_button, _reduce_motion())
	_ui_sound(&"core.sfx.block_reject")


# ------------------------------------------------------------------------------------------------ 말 칩

## 아래 말 칩 한 줄. key_args = 값이 번역 키인 인수 이름(조각 · 섬 이름)
func say(key: String, args: Dictionary = {}, key_args: PackedStringArray = PackedStringArray()) -> void:
	_status_text.set_key(key, args, key_args)
	var held: bool = HELD_LINES.any(func(p: String) -> bool: return key.begins_with(p))
	_hold_msec = Time.get_ticks_msec() + int(LINE_HOLD_SEC * 1000.0) if held else 0
	_fit_status()


func get_status_key() -> String:
	return _status_text.get_key()


func get_status_text() -> String:
	return _status_text.text


## 말 칩은 상자(Container)가 아니라 자리가 정해진 판이다 — 긴 말이 와도 칩이 옆 단추 밑으로 자라지 않는다. 한 줄에 안 들어가면 가장 작은 글자 그대로 두 줄
func _fit_status() -> void:
	if not is_inside_tree() or _status.size.x <= 0.0:
		return
	var gap: float = float(UiTokens.GAP_S)
	var room: float = _status.size.x - 2.0 * float(UiTokens.GAP_M) - STATUS_ICON - gap
	_status_text.autowrap_mode = TextServer.AUTOWRAP_OFF
	var lines: int = 1
	if not AutoFit.fit_label(_status_text, room):
		lines = AutoFit.wrapped_lines(_status_text, _status_text.text, _status_text.get_theme_font_size(&"font_size"), room)
		_status_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_status_text.set_meta(AutoFit.META_OK, lines <= 2)
	_status_text.update_minimum_size()                     # 엔진은 글자를 줄이거나 줄바꿈을 켜도 앞의 한 줄 폭을 최소 크기로 들고 있다 — 아래에서 폭을 줄이려면 다시 세게 한다
	var w: float = room
	if lines == 1:
		w = minf(room, ceilf(AutoFit.text_width(_status_text, _status_text.text, _status_text.get_theme_font_size(&"font_size"))))
	var h: float = AutoFit.label_height(_status_text, lines)
	var x: float = floorf((_status.size.x - STATUS_ICON - gap - w) * 0.5)
	_status_icon.position = Vector2(x, (_status.size.y - STATUS_ICON) * 0.5)
	_status_icon.size = Vector2(STATUS_ICON, STATUS_ICON)
	_status_text.position = Vector2(x + STATUS_ICON + gap, floorf((_status.size.y - h) * 0.5))
	_status_text.size = Vector2(w, h)


# ------------------------------------------------------------------------------------------------ 배치

func get_layout_mode() -> String:
	return _mode


func apply_layout() -> void:
	if board_page == null or not is_inside_tree() or size.x < 64.0 or size.y < 64.0:      # 미뤄 둔 배치가 화면을 닫은 뒤에 올 수 있다
		return
	_mode = "regular" if size.x >= UiTokens.PUZZLE_REGULAR_MIN.x and size.y >= UiTokens.PUZZLE_REGULAR_MIN.y else "compact"
	var t: Dictionary = LAYOUT[_mode]
	var m: float = t["m"]
	var top: float = t["top"]
	var bar: float = t["bar"]
	_paint_background()
	(eraser_button.get_node(^"Picked") as Panel).add_theme_stylebox_override("panel", StudioLook.picked_box(self, true))
	_status.add_theme_stylebox_override("panel", get_theme_stylebox("panel", "ChipPanel"))
	_layout_top(t)
	_layout_bar(t)
	var area := Rect2(m, top + m, size.x - 2.0 * m, size.y - top - bar - 2.0 * m)
	var tools_w: float = board_page.tools.wanted_width(_mode)
	board_page.position = Vector2.ZERO
	board_page.size = size
	board_page.arrange(Rect2(area.position, Vector2(area.size.x - tools_w - float(t["g"]), area.size.y)),
			Rect2(area.end.x - tools_w, area.position.y, tools_w, area.size.y), _mode)
	goals_page.arrange(area, _mode)
	_fit_status()


## 바탕 = 이 화면 자신의 상자(대비 검사가 글 · 초점 테두리 뒤의 색을 안다). 상자를 걸면 테마가 바뀌었다는 알림이 이 화면에도 온다 — 그 알림으로 배치를 또 하지 않는다
func _paint_background() -> void:
	var color: Color = StudioLook.color(self, &"sky_bottom")
	var now: StyleBoxFlat = get_theme_stylebox(&"panel") as StyleBoxFlat if has_theme_stylebox_override(&"panel") else null
	if now == null or not now.bg_color.is_equal_approx(color):
		_painting_background = true
		add_theme_stylebox_override(&"panel", StudioLook.box(color, color, 0, 0))
		_painting_background = false
		queue_redraw()


func _draw() -> void:
	if has_theme_stylebox_override(&"panel"):
		draw_style_box(get_theme_stylebox(&"panel"), Rect2(Vector2.ZERO, size))


## 위 막대: 테마 글자 → 85 % 글자 → 칩 안쪽 여백 줄이기 → 제목 빼기(파란 칩이 같은 말을 한다). 화면 폭에 들어가는 첫 단계를 쓴다 — ko · en은 언제나 첫 단계
func _layout_top(t: Dictionary) -> void:
	for step: int in range(4):
		_title.visible = step < 3
		if _arrange_top(t, step > 0, step > 1) <= size.x - float(t["m"]):
			return


## → 마지막 칩의 오른쪽 끝
func _arrange_top(t: Dictionary, small: bool, tight: bool) -> float:
	var y: float = (float(t["top"]) - float(UiTokens.TARGET_MIN)) * 0.5
	back_button.position = Vector2(t["m"], y)
	back_button.size = Vector2(UiTokens.TARGET_MIN, UiTokens.TARGET_MIN)
	_title.position = Vector2(back_button.position.x + float(UiTokens.TARGET_MIN) + BAR_GAP, y)
	var title_w: float = ceilf(AutoFit.text_width(_title, AutoFit.shown_text(_title), _font_px(_title, small)))
	_title.size = Vector2(title_w, UiTokens.TARGET_MIN)
	AutoFit.fit_label(_title, title_w)
	var x: float = _title.position.x
	if _title.visible:
		x = maxf(float(t["chips_x"]) if not small else 0.0, x + title_w + 24.0)
	for c: StudioStepChip in chips:
		c.set_tight(tight)
		c.position = Vector2(x, y)
		StudioLook.fit_button(c, Vector2(ceilf(AutoFit.needed_width(c, _font_px(c, small))), UiTokens.TARGET_MIN))
		x += c.size.x + CHIP_GAP
	return x - CHIP_GAP


static func _font_px(c: Control, small: bool) -> int:
	var px: int = AutoFit.base_size(c)
	return AutoFit.min_size(px) if small else px


## 왼쪽 단추들은 글이 들어가는 폭, 큰 단추는 오른쪽 끝, 남는 자리 = 말 칩. 말 칩이 너무 좁아지면 왼쪽 단추를 한 단계씩 줄인다
func _layout_bar(t: Dictionary) -> void:
	var primary: Vector2 = t["primary"]
	primary.x = maxf(primary.x, ceilf(AutoFit.needed_width(primary_button, AutoFit.base_size(primary_button))))
	var mid: float = size.y - float(t["bar"]) * 0.5
	primary_button.position = Vector2(size.x - float(t["m"]) - primary.x, mid - primary.y * 0.5)
	primary_button.size = primary
	var right: float = primary_button.position.x - BAR_GAP
	var x: float = 0.0
	for step: int in range(4):                              # 테마 글자 → 85 % 글자 → 지우개는 그림만 → 판 크기는 숫자만(뺀 말은 도움말로)
		eraser_button.text = ERASER_KEY if step < 2 else ""
		_size_short = step == 3
		_write_size()
		x = _arrange_left(t, mid, step > 0)
		if right - x >= STATUS_MIN:
			break
	eraser_button.tooltip_text = ERASER_KEY if eraser_button.text.is_empty() else ""
	_status.position = Vector2(x, mid - primary.y * 0.5 + 4.0)
	_status.size = Vector2(right - x, primary.y - 8.0)


func _write_size() -> void:
	var sz: Vector2i = _doc.board.get_size()
	size_button.text = "%d×%d" % [sz.x, sz.y] if _size_short else _size_text.text
	size_button.tooltip_text = _size_text.text if _size_short else ""


## → 말 칩이 시작하는 자리
func _arrange_left(t: Dictionary, mid: float, small: bool) -> float:
	var h: float = t["button"]
	var x: float = t["m"]
	for b: Button in [undo_button, redo_button, eraser_button, size_button, to_board_button]:
		if not b.visible:
			continue
		var w: float = maxf(h, ceilf(AutoFit.needed_width(b, _font_px(b, small))))
		b.position = Vector2(x, mid - h * 0.5)
		StudioLook.fit_button(b, Vector2(w, h))
		x += w + BAR_GAP
	return x


# ------------------------------------------------------------------------------------------------ 만들기

## 고칠 문서 = 서비스의 current(목록이 열어 둔 것). 없으면(화면만 따로 띄움 — F6 · 화면 순회) 새 판을 하나 만들고, 그것도 안 되면 저장되지 않는 판을 보여 준다
func _open_doc() -> StudioDoc:
	if _services.studio.current == null:
		_services.studio.create()
	if _services.studio.current != null:
		return _services.studio.current
	var doc := StudioDoc.new()
	doc.board = StudioBoard.new(_services.mechanics)
	return doc


func _build_top() -> void:
	back_button = _icon_button("Back", "back", "core.ui.back", _rested(_on_back))
	_title = UiBuild.label("core.studio.head.board", &"HeadingLabel")
	_title.name = "Title"
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_title)
	for row: Array in STEPS:
		var c := StudioStepChip.new()
		c.setup(int(row[0]), String(row[1]), String(row[2]))
		c.pressed.connect(_on_step.bind(int(row[0])))
		add_child(c)
		chips.append(c)


func _build_bar() -> void:
	undo_button = _icon_button("Undo", "editor/undo", "core.ui.undo", _rested(undo))
	redo_button = _icon_button("Redo", "editor/redo", "core.editor.tool.redo", _rested(redo))
	eraser_button = _text_button("Eraser", "editor/trash", ERASER_KEY, _on_eraser)
	StudioLook.track_keys(eraser_button)
	var picked: Panel = StudioLook.overlay_panel("Picked")
	picked.visible = false
	eraser_button.add_child(picked)
	size_button = _text_button("Size", "studio_size", "", board_page.toggle_size_card)
	size_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_size_text = LocText.new()                              # 단추 글에 숫자가 들어가므로 문장은 이 라벨이 만들고(언어를 바꾸면 다시) 단추는 옮겨 적는다
	_size_text.name = "SizeText"
	_size_text.visible = false
	size_button.add_child(_size_text)
	to_board_button = _text_button("ToBoard", "back", "core.studio.btn.to_board", show_page.bind(Page.BOARD))
	_status = Panel.new()
	_status.name = "Status"
	_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_icon = StudioLook.icon("tip", STATUS_ICON)
	_status.add_child(_status_icon)
	_status_text = UiBuild.loc_text("", {}, &"ChipLabel")
	_status_text.name = "Text"
	_status_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status.add_child(_status_text)
	add_child(_status)
	primary_button = UiBuild.button("core.ui.next", &"PrimaryButton")
	primary_button.name = "Primary"
	primary_button.pressed.connect(_rested(press_primary))
	add_child(primary_button)


func _icon_button(node_name: String, icon: String, tip_key: String, action: Callable) -> Button:
	var b: Button = UiBuild.button("", &"IconButton")
	b.name = node_name
	b.tooltip_text = tip_key
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiBuild.set_icon(b, icon)
	b.pressed.connect(action)
	add_child(b)
	return b


func _text_button(node_name: String, icon: String, key: String, action: Callable) -> Button:
	var b: Button = UiBuild.button(key, &"SecondaryButton")
	b.name = node_name
	UiBuild.set_icon(b, icon)
	b.pressed.connect(action)
	add_child(b)
	return b


## 위아래 막대를 지금 쪽 · 판 · 풀이에 맞춘다
func _refresh_bars() -> void:
	var goals: bool = _page == Page.GOALS
	_title.text = "core.studio.head.goals" if goals else "core.studio.head.board"
	chips[0].show_look(StudioStepChip.Look.DONE if goals else StudioStepChip.Look.NOW)
	chips[1].show_look(StudioStepChip.Look.NOW if goals else StudioStepChip.Look.TODO)
	chips[2].show_look(StudioStepChip.Look.TODO if _doc.solution.is_empty() else StudioStepChip.Look.DONE)
	chips[3].show_look(StudioStepChip.Look.DONE if _doc.is_ready() else StudioStepChip.Look.TODO)
	for b: Button in [undo_button, redo_button, eraser_button, size_button]:
		b.visible = not goals
	to_board_button.visible = goals
	undo_button.disabled = not _doc.board.can_undo()
	redo_button.disabled = not _doc.board.can_redo()
	var sz: Vector2i = _doc.board.get_size()
	_size_text.set_key("core.studio.btn.size", {"w": sz.x, "h": sz.y})
	_write_size()
	primary_button.text = "core.studio.btn.solve" if goals else "core.ui.next"
	UiBuild.set_icon(primary_button, "play" if goals else "next")


# ------------------------------------------------------------------------------------------------ 입력 · 설정

## 되돌리기 · 다시하기 단축키(⌘Z · Ctrl+Z · Shift — 블록 편집기와 같은 액션)
func _unhandled_key_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or _page != Page.BOARD:
		return
	if event.is_action_pressed(&"edit_redo", true, true):
		redo()
	elif event.is_action_pressed(&"edit_undo", true, true):
		undo()
	else:
		return
	get_viewport().set_input_as_handled()


## 쪽이 바뀐 바로 뒤의 누름은 흘려보내는 단추 동작
func _rested(action: Callable) -> Callable:
	return func() -> void:
		if not is_resting():
			action.call()


func is_resting() -> bool:
	return Time.get_ticks_msec() - _page_msec < int(PAGE_REST_SEC * 1000.0)


func _on_eraser() -> void:
	if StudioLook.was_key(eraser_button) and board_page.get_tool() == StudioPieces.ERASER:
		board_page.go_to_board()
	else:
		board_page.toggle_eraser()


## 4번 걸음: 풀이가 있으면 이름 카드(만든 사람이 이미 풀었다), 없으면 풀어 본 뒤라고 말한다
func _open_name() -> void:
	_settle()
	if _doc.solution.is_empty():
		say("core.studio.line.name_later")
	elif _ui != null:
		_ui.open_modal(&"studio_name", {"from": &"editor"})


func _on_back() -> void:
	if not handle_back() and _ui != null:
		_ui.pop()


func _on_step(number: int) -> void:
	match number:
		1:
			show_page(Page.BOARD)
		2:
			if _page == Page.BOARD:
				press_primary()
		3:
			start_solving()
		4:
			_open_name()


func _on_tool_changed(tool: StringName) -> void:
	(eraser_button.get_node(^"Picked") as Panel).visible = tool == StudioPieces.ERASER


func _on_settings_changed(section: StringName) -> void:
	if section == &"accessibility":
		_read_settings()


func _read_settings() -> void:
	board_page.canvas.set_reduce_motion(_reduce_motion())


func _reduce_motion() -> bool:
	return bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))


func _ui_sound(key: StringName) -> void:
	if _ui != null:
		_ui.request_sfx(key)
