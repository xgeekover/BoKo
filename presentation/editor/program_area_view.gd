class_name ProgramAreaView
extends Control
## 프로그램 영역 "내 코드"(P3-F — UI_UX_SPEC §4.3 ProgramArea · §5.1 레일·시작/끝 · §5.6 변수 띠 · §5.7 되돌리기 · §5.8 블록 수 칩 ·
## §6.6 잠금 표시 · §5.9 "● 기록하기"). 바탕 = program.bg + 점 격자(§7.1).
## 머리줄: [블록 수 칩][기록하기 | 🔒 실행 중][↶][↷] · (변수가 있는 스테이지) 변수 띠 · (P5-E2 — 힌트 3단계일 때만) "따라 넣기" 띠 · 스크롤 내용:
##   (P4-R — D-079 D-Q1) 머리줄은 영역 안쪽 폭을 넘지 않는다: 블록 수 칩에 폭 상한(fit_header)을 주고, 넘으면 칩이 🧩 + 숫자 꼴로 줄어든다.
##   "시작" 깃발 발판 → main 레일 → "끝" 구름 발판 → (함수가 있거나 만들 수 있으면) "내 함수" 구역 + functions 레일.
## 블록 모습은 BlockView, 입력 해석은 BlockEditor(handler). 잠금 중에는 흰 30 % 베일(누름은 통과 — 편집 시도는 BlockEditor가
## "멈추고 고쳐 볼까?"로 받는다), 끄는 동안만 오른쪽 아래 휴지통(96×96).
## (P6-ED — PHASE5_REPORT 미룸 "긴 프로그램 배치" · R-β RB-06 · 메모 N-ED-01·02) 긴 프로그램:
##   · **머리줄 접기**: 머리줄 오른쪽 끝 접기 단추(64 — 변수 띠가 있는 스테이지만 보임)를 누르면 변수 띠(48~64 + 간격 12)를 접어 블록 줄을 한 줄 더 본다.
##     실행 중(잠금)에는 접어도 변수 띠가 보인다(REQ-BLOCK-020 "실행 중 값" — 끝나면 다시 접힘). 머리줄 자체(블록 수 · 기록하기 · ↶ · ↷)는 그대로.
##   · **가로 넘김 단추 ◀ ▶**(64×64 — 팔레트 ▲▼ 꼴): 내용이 보이는 폭보다 넓을 때만 넘김 칸 아래 띠에 보이고, 누르면 보이는 폭 절반(≥ 76)씩 넘긴다.
##     끝에 닿으면 그쪽 단추가 흐려진다. 둘 다 머리줄 도구처럼 화면 Tab 사슬의 정지점(Enter·Space = 누름 — BlockEditor.header_tools).
## (P8-E — UI_UX_SPEC §6.2 · §6.4) 자동 넘김: ensure_visible(지금 블록) · follow_later(한 단계 — 지금 블록과 다음 블록을 함께). 아이가 직접 넘기면(입력으로만 판단)
##   3초 쉰다(note_user_scroll · is_follow_resting) — 한 단계 · 계속 · 실행을 누르면 바로 다시 따라간다(end_follow_rest).

signal header_action(action: StringName)            # undo · redo · record · make_variable · more(⋯ 메뉴) · fold · scroll_left · scroll_right
signal variable_pressed(variable_id: String, chip: Control)

const TRASH: float = 96.0
const GRID_STEP: float = 24.0
const HSCROLL_MIN_STEP: float = 76.0       # (P6-ED) ◀ ▶ 한 번 = 보이는 폭 절반, 적어도 블록 줄 하나(64 + 12)

var fold_button: BlockView.Part = null      # (P6-ED) 머리줄 접기(변수 띠)
var scroll_band: HBoxContainer = null       # (P6-ED) 넘김 칸 아래 ◀ ▶ 띠(내용이 넓을 때만)
var scroll_left: BlockView.Part = null
var scroll_right: BlockView.Part = null
var _folded: bool = false
var _band_wanted: bool = false              # 변수 띠를 보일 스테이지인가(변수가 있거나 만들 수 있음)
var _hband_queued: bool = false
var _hscroll_updates: int = 0               # (P7-R — BUG-0096) ◀ ▶ 띠 판단(_update_hscroll)을 한 횟수(시험이 한 프레임 안 횟수를 본다)

var handler: Callable = Callable()
var key_handler: Callable = Callable()   # 키(초점이 여기일 때) → BlockEditor. 처리했으면 true
var main_list: BlockView.RailList = null
var functions_list: BlockView.RailList = null
var start_tile: BlockView.Part = null
var end_tile: BlockView.Part = null
var cursor: InsertCursor = null
var counter: BlockCounter = null
var trash: BlockView.Part = null
var undo_button: BlockView.Part = null
var redo_button: BlockView.Part = null
var record_button: BlockView.Part = null
var more_button: BlockView.Part = null     # ⋯(제목 줄 — 「모두 지우기」 메뉴)
var lock_chip: Control = null
var variables_band: HBoxContainer = null
var ghost_strip: GhostStrip = null          # (P5-E2) 힌트 3단계 유령 블록 띠(UI_UX_SPEC §6.10 — BlockEditor.show_ghosts가 채운다)
var _m: BlockView.Metrics = BlockView.Metrics.of(false)
var _col: VBoxContainer = null
var _scroll: ScrollContainer = null
var _content: Content = null
var _veil: ColorRect = null
var _corner: BarCorner = null                # (0.5.0) 두 막대가 만나는 귀퉁이 덮개
var _record_label: Label = null
var _lock_label: Label = null             # 🔒 칩 글 "실행 중"(Compact = 숨김 — 아이콘만 + 툴팁, K-D1)
var _title_row: HBoxContainer = null
var _header: HBoxContainer = null
var _fit_queued: bool = false
var _title: BlockView.FitLabel = null
var _locked: bool = false
var _record_available: bool = true
var _var_values: Dictionary = {}        # variable_id → [Label "= n", 처음 값] — show_variable_values(P3-H)
# (P3-J2 — Queen D-067 K-Q3) 점 격자 = 삼각형 목록 하나(점마다 draw_circle이면 보이는 점 수 ≈ 700만큼 draw call). 스크롤 사각형이 바뀔 때만 다시 만든다
var _grid_rect: Rect2 = Rect2()
# (P8-E ⑦ — UI_UX_SPEC §6.2) 아이가 직접 넘기면 자동 넘김을 쉬는 시간. 판단 = **입력**(휠 · 두 손가락 · 막대 · ◀ ▶ · 키보드 ↑↓)만 본다 — 넘김 값의
# 바뀜은 보지 않으므로 자동 넘김 · 꼬리표 틈 · 고른 칩 보이기가 낸 움직임은 직접 넘김으로 세지 않는다
const FOLLOW_REST_MS: int = 3000
const STEP_MARGIN: float = 20.0                     # 지금 · 다음 블록 위아래에 남기는 자리(머리 위로 18 나온 "다음" 꼬리표가 잘리지 않게)
var now_ms: Callable = Time.get_ticks_msec          # 시계(시험이 바꿔 넣는다)
var _user_scrolled_at: int = -1                     # 마지막으로 직접 넘긴 때(−1 = 없음)
var _follow_tween: Tween = null                     # 지금 자동 넘김 움직임(아이가 넘기면 멈춘다)
var _follow_target: float = 0.0                     # 그 움직임이 끝날 자리
# (P8-E ②) follow_later — 한 단계에서 지금 블록과 다음 블록을 함께 보이게
var _step_now: Control = null
var _step_next: Control = null
var _step_gap: float = 0.0
var _step_still: bool = true
var _step_force: bool = false
# (P8-L) show_later — 문제가 난 블록(실패 · 「살펴볼 것」)을 넉넉한 자리에
var _show_pending: Control = null
var _show_up: float = 0.0
var _show_down: float = 0.0
var _show_still: bool = true
var _reveal_pending: Control = null      # (0.2.2 — RB-06) 다시 만든 뒤 배치가 끝나면 보이게 할 머리
var _reveal_frames: int = 0
const REVEAL_MARGIN: float = 16.0        # (0.2.2 — RB-06) 보이게 넘길 때 넘김 칸 가장자리 여백
const REVEAL_FRAMES: int = 2
const LEFT_ROOM: float = 48.0            # (P8-L) 문제가 난 블록 왼쪽에 남기는 자리(레일 점 · 배지)
var _grid_points: PackedVector2Array = PackedVector2Array()
var _grid_colors: PackedColorArray = PackedColorArray()
var _grid_color: Color = BlockView.PROGRAM_GRID      # (P6-ED CR-AX-4) 지금 격자 점 색(색 묶음 program_grid — 고대비가 바뀌면 다시 만든다)


## 스크롤 내용 — 시작 발판 · main · 끝 발판 · 내 함수 머리 · functions를 위에서 아래로. 맨 바깥 레일(시작 점 → 끝 점)을 그린다.
class Content:
	extends Container
	var sections: Array[Control] = []
	var sep: float = 12.0
	var rail_x: float = 16.0
	var start_tile: Control = null
	var end_tile: Control = null
	var title_row: Control = null       # 보이는 폭 전체를 쓴다(제목 1줄 맞춤 — 나머지는 내용 폭)
	var visible_w: float = 0.0          # 프로그램 영역의 보이는 안쪽 폭 — 세로 막대를 뺀 값((0.5.0) 막대가 ⋯를 덮지 않게. 머리줄이 넘쳐 열이 넓어져도 제목 줄·⋯가 영역 밖으로 밀리지 않게)

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _get_minimum_size() -> Vector2:
		var w: float = 0.0
		var h: float = 16.0
		for c: Control in sections:
			if not c.visible:
				continue
			var s: Vector2 = c.get_combined_minimum_size()
			w = maxf(w, s.x + _x_of(c))
			h += s.y + sep
		return Vector2(w + 24.0, h + 48.0)

	func _x_of(c: Control) -> float:
		return 28.0 if c == start_tile or c == end_tile else 0.0

	func _notification(what: int) -> void:
		if what == NOTIFICATION_SORT_CHILDREN:
			var y: float = 16.0
			for c: Control in sections:
				if not c.visible:
					continue
				var s: Vector2 = c.get_combined_minimum_size()
				var w: float = s.x
				if c == title_row:                  # 제목 줄(⋯ 포함) = 보이는 폭(내용이 더 넓어도 스크롤 밖으로 밀리지 않게)
					var seen: float = visible_w if visible_w > 0.0 else size.x
					w = maxf(s.x, minf(size.x, seen) - 12.0)
				fit_child_in_rect(c, Rect2(_x_of(c), y, w, s.y))
				y += s.y + sep
			queue_redraw()

	func _draw() -> void:
		if start_tile == null or end_tile == null:
			return
		var a := Vector2(rail_x, start_tile.position.y + start_tile.size.y * 0.5)
		var b := Vector2(rail_x, end_tile.position.y + end_tile.size.y * 0.5)
		var rail: Color = BlockView.rail_color(self)                # (P6-ED CR-AX-4) 색 묶음(고대비를 따라감)
		draw_line(a, b, rail, 4.0)
		for p: Vector2 in [a, b]:
			draw_circle(p, 14.0, BlockView.pal(self, &"paper"))
			draw_arc(p, 14.0, 0.0, TAU, 32, rail, 2.0, true)


## (0.5.0) 세로 막대와 가로 막대가 함께 있을 때 둘이 만나는 귀퉁이 — 엔진은 그 자리에 내용(블록 조각)을 그대로 비친다. 영역 바탕색으로 덮는다
class BarCorner:
	extends Control

	func _init() -> void:
		name = "BarCorner"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	func _notification(what: int) -> void:
		if what == NOTIFICATION_THEME_CHANGED:
			queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), BlockView.pal(self, &"program_bg"))


func _init() -> void:
	name = "ProgramAreaView"
	focus_mode = Control.FOCUS_ALL                 # Tab 정지점 하나(§5.11) — 키는 여기서 BlockEditor로 올라간다
	mouse_filter = Control.MOUSE_FILTER_IGNORE     # 누름은 안쪽 조각이 받는다(UX-A01·A02 검사기가 안쪽 히트 영역을 재게 — 메모 N-F)
	clip_contents = true
	_col = VBoxContainer.new()
	_col.name = "Column"
	_col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_col.offset_left = 12.0
	_col.offset_top = 8.0
	_col.offset_right = -12.0
	_col.offset_bottom = -8.0
	_col.add_theme_constant_override(&"separation", 12)
	_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_col)
	_col.add_child(_make_header())
	variables_band = HBoxContainer.new()
	variables_band.name = "VariablesBand"
	variables_band.add_theme_constant_override(&"separation", 12)
	variables_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	variables_band.visible = false
	_col.add_child(variables_band)
	ghost_strip = GhostStrip.new()                 # (P5-E2) 힌트 3단계 "따라 넣기" 띠 — 스크롤 내용(아이 블록) 위, 평소 숨김
	_col.add_child(ghost_strip)
	_scroll = ScrollContainer.new()
	_scroll.name = "Scroll"
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	_scroll.focus_mode = Control.FOCUS_NONE
	_scroll.get_h_scroll_bar().theme_type_variation = &"ProgramHScrollBar"   # (0.2.2 — RB-06) 막대 두께 = 테마 값(UiTokens.PROGRAM_SCROLLBAR)
	_scroll.get_v_scroll_bar().theme_type_variation = &"ProgramVScrollBar"
	_col.add_child(_scroll)
	scroll_band = HBoxContainer.new()             # (P6-ED) ◀ ▶ — 내용이 보이는 폭보다 넓을 때만(_update_hscroll)
	scroll_band.name = "ScrollBand"
	scroll_band.alignment = BoxContainer.ALIGNMENT_END
	scroll_band.add_theme_constant_override(&"separation", 12)
	scroll_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll_band.visible = false
	scroll_left = _tool_drawn("ScrollLeft", Vector2.LEFT, &"scroll_left", "core.editor.tool.left")
	scroll_right = _tool_drawn("ScrollRight", Vector2.RIGHT, &"scroll_right", "core.editor.tool.right")
	scroll_band.add_child(scroll_left)
	scroll_band.add_child(scroll_right)
	_col.add_child(scroll_band)
	_content = Content.new()
	_content.name = "Content"
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL   # 적어도 보이는 폭(제목 줄이 그 폭을 쓴다)
	_scroll.add_child(_content)
	_content.minimum_size_changed.connect(_queue_hscroll)
	_scroll.resized.connect(_queue_hscroll)
	_scroll.gui_input.connect(_on_scroll_input)            # (P8-E ⑦) 휠 · 두 손가락 — 블록 위에서 굴려도 여기까지 올라온다
	_scroll.get_v_scroll_bar().gui_input.connect(_on_bar_input)
	_scroll.get_v_scroll_bar().visibility_changed.connect(_place_overlays)      # (0.5.0) 막대가 생기고 사라지면 제목 줄(⋯)의 폭도
	_scroll.get_h_scroll_bar().visibility_changed.connect(_place_overlays)
	_scroll.get_h_scroll_bar().gui_input.connect(_on_bar_input)
	_scroll.get_h_scroll_bar().value_changed.connect(func(_v: float) -> void: _refresh_hscroll_dim())
	_scroll.get_h_scroll_bar().changed.connect(_refresh_hscroll_dim)
	cursor = InsertCursor.new()
	_content.add_child(cursor)
	_veil = ColorRect.new()
	_veil.name = "Veil"
	_veil.color = Color(1, 1, 1, 0.3)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veil.visible = false
	add_child(_veil)
	_corner = BarCorner.new()
	add_child(_corner)
	trash = BlockView.Part.new(&"deco", &"trash")
	trash.name = "Trash"
	trash.min_size = Vector2(TRASH, TRASH)
	trash.set_pad(24.0, 24.0, 24.0, 24.0)
	trash.add_child(BlockView.icon_stone(BlockView.ICON_DIR + "trash.svg", 40.0))
	trash.visible = false
	add_child(trash)
	resized.connect(_place_overlays)
	# 점 격자·베일은 스크롤 사각형을 따른다 — 그 사각형은 열(Column)이 정렬한 뒤(이 노드의 resized보다 늦게) 정해지므로 그때 다시(P3-J2: 전에는
	# 첫 그리기가 정렬 전 사각형으로 끝나 점 격자가 안 보이다가, 화면을 숨겼다 다시 보이면 그제야 그려졌다 — 그때 draw call ≈ +530)
	_scroll.item_rect_changed.connect(_on_scroll_rect_changed)


func _make_header() -> Control:
	var h := HBoxContainer.new()
	_header = h
	h.name = "Header"
	h.custom_minimum_size = Vector2(0.0, 64.0)
	h.add_theme_constant_override(&"separation", 12)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# 제목 "내 코드"는 머리줄이 아니라 스크롤 내용 맨 위(TitleRow)에 — 머리줄(Compact 424)에는 블록 수·기록하기·↶·↷만으로도 자리가 없다(N-F-20)
	counter = BlockCounter.new()
	counter.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(counter)
	var spacer := Control.new()
	spacer.name = "Spacer"
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(spacer)
	record_button = _tool("Record", "record.svg", &"record", "core.ui.instant.record")
	_record_label = BlockView.name_label("core.ui.instant.record", UiTokens.INK, UiTokens.FONT_CAPTION)
	record_button.add_child(_record_label)
	h.add_child(record_button)
	lock_chip = _make_lock_chip()
	h.add_child(lock_chip)
	undo_button = _tool("Undo", "undo.svg", &"undo", "core.ui.undo")
	h.add_child(undo_button)
	redo_button = _tool("Redo", "redo.svg", &"redo", "core.editor.tool.redo")
	h.add_child(redo_button)
	fold_button = _tool_drawn("Fold", Vector2.UP, &"fold", "core.editor.header.fold")   # (P6-ED) 변수 띠 접기(띠가 있을 때만 보임)
	fold_button.visible = false
	h.add_child(fold_button)
	for c: Control in [record_button, lock_chip, undo_button, redo_button, fold_button]:
		c.minimum_size_changed.connect(_queue_fit_header)       # 글(Regular 기록하기·🔒 칩)·글꼴이 바뀌면 칩 상한을 다시
		c.visibility_changed.connect(_queue_fit_header)         # 실행 중 기록하기 ↔ 🔒 칩
	return h


## (P4-R — Queen D-079 D-Q1) 머리줄 폭 상한: 블록 수 칩이 쓸 수 있는 폭 = 영역 안쪽 폭 − 나머지 보이는 머리줄 칸(기록하기/🔒 · ↶ · ↷ ·
## 빈칸)의 최소 폭 − 칸 사이 간격. 칩은 이 폭을 넘지 않게 꼴을 고른다(BlockCounter.set_max_width) — 머리줄이 영역보다 넓어져 ↶·↷가
## 밀려 나가지 않는다(K-D1·D-Q1 꼴: 의사 로케일 xx에서 칩 글이 1.4배 길어져 ↷가 다 밀렸다)
func fit_header() -> void:
	_fit_queued = false
	if _header == null or counter == null:
		return
	var inner: float = size.x - _col.offset_left + _col.offset_right
	if inner <= 0.0:
		return
	var sep: float = float(_header.get_theme_constant(&"separation"))
	var others: float = 0.0
	var gaps: int = 0
	for c: Node in _header.get_children():
		if c == counter or not (c is Control) or not (c as Control).visible:
			continue
		others += (c as Control).get_combined_minimum_size().x
		gaps += 1
	counter.set_max_width(maxf(1.0, inner - others - sep * float(gaps)))


## 머리줄 상한 다시 재기 — 한 프레임에 한 번(크기·글·보이기가 한꺼번에 바뀌어도)
func _queue_fit_header() -> void:
	if _fit_queued:
		return
	_fit_queued = true
	fit_header.call_deferred()


func _tool(node_name: String, icon: String, action: StringName, tip: String) -> BlockView.Part:
	var b := BlockView.Part.new(&"tool", &"tool")
	b.name = node_name
	b.use_tokens(&"paper", &"line")
	b.min_size = Vector2(64.0, 64.0)
	b.set_pad(12.0, 4.0, 12.0, 10.0)
	b.tooltip_text = tip
	b.payload = action
	b.handler = _on_tool_input
	b.add_child(BlockView.icon_stone(BlockView.ICON_DIR + icon, 32.0))
	return b


## (P6-ED) 그림 파일 없이 꺾쇠(⌃ ⌄ ‹ ›)를 그리는 머리줄 도구 — 새 아이콘 자산을 들이지 않으려고(편집기 아이콘 폴더는 이 단계 소유 밖)
func _tool_drawn(node_name: String, dir: Vector2, action: StringName, tip: String) -> BlockView.Part:
	var b := BlockView.Part.new(&"tool", &"tool")
	b.name = node_name
	b.use_tokens(&"paper", &"line")
	b.min_size = Vector2(64.0, 64.0)
	b.set_pad(12.0, 4.0, 12.0, 10.0)
	b.tooltip_text = tip
	b.payload = action
	b.handler = _on_tool_input
	var c := Chevron.new()
	c.dir = dir
	b.add_child(c)
	return b


## 꺾쇠 그림(32×32 — 편집기 아이콘과 같은 선 굵기 4.5 · INK). dir = 가리키는 쪽
class Chevron:
	extends Control
	var dir: Vector2 = Vector2.UP

	func _init() -> void:
		name = "Chevron"
		custom_minimum_size = Vector2(40.0, 40.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_dir(d: Vector2) -> void:
		dir = d
		queue_redraw()

	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var s: float = minf(size.x, size.y) * 0.25
		var side := Vector2(-dir.y, dir.x)
		var tip: Vector2 = c + dir * s * 0.5
		var back: Vector2 = c - dir * s * 0.5
		draw_polyline(PackedVector2Array([back + side * s, tip, back - side * s]), BlockView.pal(self, &"ink"), 4.5, true)


## 🔒 칩(§6.6 잠금 구간 "머리줄 오른쪽에 작은 🔒 칩(누를 수 없음)" · §4.4 Compact "실행 중에는 기록하기 대신 🔒 칩"): 실행 중에 기록하기 **자리**에
## 보인다. Compact = 기록하기처럼 아이콘만 + 툴팁 "실행 중"(칩 폭 = 기록하기 64 — 머리줄 폭이 실행 전과 같아 ↶·↷가 영역 밖으로 밀리지 않는다,
## 결함 K-D1 · Queen D-067 CR-K2). Regular = 아이콘 + 글. 누를 것이 아니다(초점 없음 — 툴팁만 받으려고 마우스는 통과)
func _make_lock_chip() -> Control:
	var c := BlockView.Part.new(&"deco", &"chip")
	c.name = "LockChip"
	c.use_tokens(&"", &"ink_soft")
	c.min_size = Vector2(0.0, 48.0)
	c.set_pad(8.0, 0.0, 12.0, 0.0)
	c.tooltip_text = "core.ui.edit_locked"
	c.mouse_filter = Control.MOUSE_FILTER_PASS
	c.add_child(BlockView.icon_stone(BlockView.ICON_DIR + "lock.svg", 24.0))
	_lock_label = BlockView.name_label("core.ui.edit_locked", UiTokens.INK, UiTokens.FONT_CAPTION)
	_lock_label.theme_type_variation = &"CaptionLabel"           # 글자색 = 잉크(InkLabel — 색 묶음)
	c.add_child(_lock_label)
	c.visible = false
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return c


func _on_tool_input(part: Control, event: InputEvent) -> void:
	var activate: bool = false
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := event as InputEventMouseButton
		(part as BlockView.Part).pressed_look = mb.pressed
		part.queue_redraw()
		activate = not mb.pressed and Rect2(Vector2.ZERO, part.size).has_point(mb.position)
		part.accept_event()
	elif event.is_action_pressed(&"ui_accept"):
		activate = true
		part.accept_event()
	if activate:
		var action: StringName = StringName((part as BlockView.Part).payload)
		match action:                                    # (P6-ED) 보기만 바꾸는 도구는 여기서(편집 아님 — 실행 중에도 된다)
			&"fold":
				set_folded(not _folded)
			&"scroll_left":
				note_user_scroll()
				scroll_h(-1)
			&"scroll_right":
				note_user_scroll()
				scroll_h(1)
		header_action.emit(action)


func set_metrics(m: BlockView.Metrics) -> void:
	_m = m
	_record_label.visible = not m.compact
	_lock_label.visible = not m.compact                       # Compact 🔒 칩 = 아이콘만(K-D1)
	var chip: BlockView.Part = lock_chip as BlockView.Part
	if m.compact:
		chip.set_pad(16.0, 0.0, 16.0, 0.0)                    # 16 + 🔒 돌 32 + 16 = 64 = 기록하기 아이콘 자리(실행 전후 머리줄이 같은 폭)
	else:
		chip.set_pad(8.0, 0.0, 12.0, 0.0)
	chip.update_minimum_size()
	chip.queue_sort()
	fit_header()


## 프로그램 → 내용 다시 만들기(편집마다 — 노드 ≤ 300). ctx.views·parts·lists가 채워진다
func rebuild(program: ProgramModel, ctx: BlockView.Ctx, show_functions: bool) -> void:
	_m = ctx.m
	if cursor.get_parent() == _content:
		_content.remove_child(cursor)            # 커서는 하나를 계속 쓴다(깜빡임 이어짐)
	for c: Node in _content.get_children():
		_content.remove_child(c)
		c.queue_free()
	_content.sections.clear()
	start_tile = _end_tile(&"start", "flag.svg", "core.ui.program.start", UiTokens.BRAND_YELLOW)
	end_tile = _end_tile(&"end", "cloud.svg", "core.ui.program.end", UiTokens.PAPER)
	main_list = BlockView._make_list("", &"main", program.get_main(), ctx, 1)
	main_list.draw_rail = false
	var fn_head := HBoxContainer.new()
	fn_head.name = "FunctionsHead"
	fn_head.custom_minimum_size = Vector2(0.0, 40.0)
	fn_head.add_theme_constant_override(&"separation", 8)
	fn_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fn_head.add_child(BlockView.icon_stone(BlockView.ICON_DIR + "functions.svg", 24.0))
	var fl := Label.new()
	fl.text = "core.editor.functions.title"
	fl.theme_type_variation = &"CaptionLabel"
	fn_head.add_child(fl)
	functions_list = BlockView._make_list("", &"functions", program.get_functions(), ctx, 1)
	var has_fn: bool = show_functions or not program.get_functions().is_empty()
	fn_head.visible = has_fn
	functions_list.visible = has_fn
	_title_row = HBoxContainer.new()
	_title_row.name = "TitleRow"
	_title_row.custom_minimum_size = Vector2(0.0, 48.0)
	_title_row.add_theme_constant_override(&"separation", 8)
	_title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_row.add_child(BlockView.icon_stone(BlockView.ICON_DIR + "program.svg", 28.0))
	_title = BlockView.fit_label("core.ui.program.title")
	_title.name = "Title"
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_row.add_child(_title)
	# ⋯ 메뉴(§5.7 「모두 지우기」 — REQ-UI-811): 머리줄(Compact 424)에는 블록 수·기록하기·↶·↷로 자리가 없어 제목 줄 오른쪽 끝(N-J)
	more_button = _tool("More", "more.svg", &"more", "core.editor.menu.more")
	more_button.min_size = Vector2(48.0, 48.0)
	more_button.set_pad(8.0, 2.0, 8.0, 8.0)
	more_button.add_to_group(BlockView.AUX_GROUP)
	more_button.focus_entered.connect(func() -> void: reveal(more_button))   # (0.2.2 — RB-01) Tab으로 닿으면 넘김 칸 안에 보이게
	_title_row.add_child(more_button)
	_content.title_row = _title_row
	_content.start_tile = start_tile
	_content.end_tile = end_tile
	for c: Control in [_title_row, start_tile, main_list, end_tile, fn_head, functions_list]:
		_content.sections.append(c)
		_content.add_child(c)
	_content.add_child(cursor)
	_content.update_minimum_size()
	_content.queue_sort()


func _end_tile(role: StringName, icon: String, key: String, color: Color) -> BlockView.Part:
	var t := BlockView.Part.new(role, role)
	t.name = "StartTile" if role == &"start" else "EndTile"
	t.fill = color
	t.side = color.darkened(0.25) if color != UiTokens.PAPER else UiTokens.LINE
	if color == UiTokens.PAPER:                                   # (P6-ED CR-AX-4) 흰 끝 발판 = 색 묶음(고대비를 따라감)
		t.use_tokens(&"paper", &"line")
	elif color == UiTokens.BRAND_YELLOW:
		t.use_tokens(&"brand_yellow", &"line_yellow")
	t.handler = handler
	t.min_size = Vector2(160.0, 64.0)
	t.set_pad(14.0, 5.0, 18.0, 11.0)
	t.add_child(BlockView.icon_stone(BlockView.ICON_DIR + icon, 32.0))
	t.add_child(BlockView.name_label(key, UiTokens.INK, _m.font))
	return t


## 변수 띠(§5.6·§5.10): 변수마다 그림 이름 칩 + "변수 만들기"(남은 자리가 있으면)
func set_variables(program: ProgramModel, max_variables: int, interactive: bool) -> void:
	_var_values.clear()
	for c: Node in variables_band.get_children():
		variables_band.remove_child(c)
		c.queue_free()
	var vars: Array[VariableDecl] = program.get_variables() if program != null else []
	_band_wanted = not vars.is_empty() or max_variables > 0
	_apply_band()
	if not _band_wanted:
		return
	for v: VariableDecl in vars:
		var chip := BlockView.Part.new(&"var_chip" if interactive else &"deco", &"chip")
		chip.name = "Var_" + v.variable_id
		chip.side = BlockStyles.side_of(&"variable")
		chip.node_id = v.variable_id
		chip.payload = v.label_key
		chip.min_size = Vector2(56.0, 48.0)
		chip.set_pad(6.0, 0.0, 12.0, 0.0)
		chip.gap = 4.0
		chip.add_child(BlockView.icon_stone(BlockView.preset_icon(v.label_key), 28.0))
		var key: String = v.label_key if not v.label_key.is_empty() else "core.editor.variables.title"
		chip.add_child(BlockView.name_label(key, UiTokens.INK, UiTokens.FONT_CAPTION))
		var value_label: Label = BlockView.plain_label("= %d" % v.initial, UiTokens.INK_SOFT, UiTokens.FONT_CAPTION)
		value_label.name = "Value"
		chip.add_child(value_label)
		_var_values[v.variable_id] = [value_label, v.initial]
		chip.add_to_group(BlockView.AUX_GROUP)
		chip.gui_input.connect(_on_variable_input.bind(chip))
		variables_band.add_child(chip)
	if interactive and vars.size() < max_variables:
		var mk := _tool("MakeVariable", "plus.svg", &"make_variable", "core.editor.variables.make")
		mk.min_size = Vector2(64.0, 64.0)     # (Core 0.2.1 — CD-4 기존 결함) 누르는 단추 = UX-A01 ≥ 64(보조 그룹 아님 — 전에는 48 → Compact 197×54)
		mk.add_child(BlockView.name_label("core.editor.variables.make", UiTokens.INK, UiTokens.FONT_CAPTION))
		variables_band.add_child(mk)


## (P3-H — BlockEditor.show_step_info) 변수 띠의 "= 값"을 실행 중 값으로(variable_id → int). 빈 사전 = 처음 값으로 되돌림
## (P8-E — §5.6) 실행 중 값이 **바뀐** 칩은 잠깐 반짝한다(flash — 움직임 줄이기 = 둘레 고리만). 처음 값으로 되돌림 · 띠를 다시 만든 뒤 채우기는 반짝이지 않는다
func show_variable_values(values: Dictionary, flash: bool = true, reduce_motion: bool = false) -> void:
	for id: Variant in _var_values.keys():
		var pair: Array = _var_values[id]
		var l: Label = pair[0] as Label
		if not is_instance_valid(l):
			continue
		var v: Variant = values.get(String(id), null)
		var shown: String = "= %d" % (int(v) if v != null else int(pair[1]))
		var chip: BlockView.Part = l.get_parent() as BlockView.Part
		if v == null:
			chip.end_flash()
		elif shown != l.text and flash:
			chip.flash_change(reduce_motion)
		l.text = shown


## 변수 띠의 칩(시험·진단 — 반짝 상태)
func variable_chip(variable_id: String) -> BlockView.Part:
	return variables_band.get_node_or_null(NodePath("Var_" + variable_id)) as BlockView.Part


## 변수 띠의 지금 표시 값(시험·진단): variable_id → 보이는 글("= n")
func variable_value_texts() -> Dictionary:
	var out: Dictionary = {}
	for id: Variant in _var_values.keys():
		var l: Label = (_var_values[id] as Array)[0] as Label
		if is_instance_valid(l):
			out[String(id)] = l.text
	return out


## (P6-ED — PHASE5_NOTES_F2 7절 "변수 칩 이름 바꾸기 키보드" · D-104) 변수 띠의 누를 수 있는 변수 칩(이름 바꾸기) — 화면 Tab 사슬 정지점
## (BlockEditor.header_tools). 띠가 접혀 숨으면 화면 사슬이 거른다(_usable — 보이는 것만)
func variable_chips() -> Array[Control]:
	var out: Array[Control] = []
	for c: Node in variables_band.get_children():
		if c is BlockView.Part and (c as BlockView.Part).role == &"var_chip":
			out.append(c as Control)
	return out


## 변수 칩 누름(마우스 놓기) · (P6-ED) 키보드 Enter·Space(초점이 칩일 때) = 이름 고르기 열기
func _on_variable_input(event: InputEvent, chip: Control) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT \
			and not (event as InputEventMouseButton).pressed:
		chip.accept_event()
		variable_pressed.emit((chip as BlockView.Part).node_id, chip)
	elif (chip as BlockView.Part).role == &"var_chip" and event.is_action_pressed(&"ui_accept"):
		chip.accept_event()
		variable_pressed.emit((chip as BlockView.Part).node_id, chip)


func set_counts(used: int, max_blocks: Variant) -> void:
	counter.set_counts(used, max_blocks)


func set_history(can_undo: bool, can_redo: bool) -> void:
	undo_button.dim = not can_undo
	redo_button.dim = not can_redo
	undo_button.queue_redraw()
	redo_button.queue_redraw()


func set_record(on: bool) -> void:
	record_button.style = &"toggle_on" if on else &"tool"
	record_button.queue_redraw()


func set_record_available(on: bool) -> void:
	_record_available = on
	record_button.visible = on and not _locked


## 잠금 표시(§6.6): 흰 30 % 베일 · 머리줄 🔒 칩
func set_locked(on: bool) -> void:
	_locked = on
	_veil.visible = on
	lock_chip.visible = on
	record_button.visible = _record_available and not on    # 실행 중에는 해 보기가 꺼져 있다(IX-R1) — 그 자리에 🔒 칩
	_apply_band()                                           # (P6-ED) 접어도 실행 중에는 변수 띠(지금 값)가 보인다
	_place_overlays()


# ---- (P6-ED) 머리줄 접기 · 가로 넘김 단추 ----

## 변수 띠 접기(머리줄 접기 단추 — 띠가 있는 스테이지만). 접힌 동안에도 실행 중(잠금)에는 띠가 보인다
func set_folded(on: bool) -> void:
	_folded = on
	_apply_band()


func is_folded() -> bool:
	return _folded


## 변수 띠 · 접기 단추 보이기: 띠 = 있어야 하고 (펼쳤거나 실행 중) · 단추 = 띠가 있는 스테이지. 단추 꺾쇠 = 접기 ⌃ / 펴기 ⌄
func _apply_band() -> void:
	variables_band.visible = _band_wanted and (not _folded or _locked)
	fold_button.visible = _band_wanted
	fold_button.tooltip_text = "core.editor.header.unfold" if _folded else "core.editor.header.fold"
	var ch: Chevron = fold_button.get_node_or_null(^"Chevron") as Chevron
	if ch != null:
		ch.set_dir(Vector2.DOWN if _folded else Vector2.UP)
	fold_button.style = &"toggle_on" if _folded else &"tool"
	fold_button.queue_redraw()


## 가로로 한 번 넘기기(dir −1 = ◀ · +1 = ▶): 보이는 폭 절반(≥ HSCROLL_MIN_STEP). 넘긴 양(px)
func scroll_h(dir: int) -> int:
	var before: int = _scroll.scroll_horizontal
	var step: float = maxf(HSCROLL_MIN_STEP, roundf(_visible_scroll_w() * 0.5))
	_scroll.scroll_horizontal = maxi(0, before + roundi(step * float(signi(dir))))
	_refresh_hscroll_dim()
	return _scroll.scroll_horizontal - before


## 넘김 칸에서 내용이 보이는 폭(세로 막대가 보이면 그만큼 뺀다)
func _visible_scroll_w() -> float:
	var vb: VScrollBar = _scroll.get_v_scroll_bar()
	return _scroll.size.x - (vb.size.x if vb.visible else 0.0)


## ◀ ▶ 띠를 보일까 — 띠를 **끈** 칸에서 내용이 보이는 폭보다 넓은가. (P7-R — BUG-0096) 넘김 칸의 지금 크기 · 세로 막대 상태를 읽지 않는다: 그 값은
## 띠를 켜고 끈 뒤 칸이 다시 정렬되기 전이면 낡아서, 띠를 켜면 칸이 낮아져 세로 막대가 생기고 끄면 사라지는 자리(내용 최소 가로가 칸 폭 − 세로 막대 폭과
## 칸 폭 사이 · 내용 높이가 띠 켬 · 끔 두 칸 높이 사이)에서 판단이 매번 뒤집혀 한 프레임 안 지연 호출이 끝없이 쌓였다(메시지 큐 넘침 → 엔진 강제 종료).
## 지금은 열(Column) 크기와 다른 칸의 최소 높이로 띠를 끈 칸 크기를 바로 세고, 세로 막대는 "내용 높이 > 그 칸 높이"일 때 있다고 본다 — 띠 상태가 입력에 없어
## 같은 입력에서 판단은 하나다. 그 자리에서는 끈 쪽을 고른다(끈 칸에서 세로 막대 없이 내용이 다 보인다 — 가려지는 열 없음)
func needs_hscroll() -> bool:
	if _col == null or _col.size.x <= 1.0:
		return false                                      # 아직 배치 전
	var panel: Vector2 = Vector2.ZERO
	var sb: StyleBox = _scroll.get_theme_stylebox(&"panel")
	if sb != null:
		panel = sb.get_minimum_size()
	var w: float = _col.size.x - panel.x                  # 넘김 칸 폭 = 열 폭(띠와 무관)
	var c: Vector2 = _content.get_combined_minimum_size()
	if c.x > w + 0.5:
		return true                                       # 세로 막대가 없어도 넓다
	var v_bar: bool = c.y > _scroll_h_without_band() - panel.y + 0.5
	return v_bar and c.x > w - _scroll.get_v_scroll_bar().get_combined_minimum_size().x + 0.5


## (P7-R — BUG-0096) 띠를 끈 꼴의 넘김 칸 높이 = 열 높이 − 보이는 다른 칸(머리줄 · 변수 띠 · 따라 넣기 띠)의 최소 높이 − 칸 사이 간격.
## 넘김 칸만 늘어나는 칸(SIZE_EXPAND_FILL)이라는 열 배치를 그대로 셈한다 — 열에 늘어나는 칸을 더하면 이 셈도 고친다
func _scroll_h_without_band() -> float:
	var h: float = _col.size.y
	var n: int = 0
	for node: Node in _col.get_children():
		var c: Control = node as Control
		if c == null or c == scroll_band or not c.visible or c.top_level:
			continue
		n += 1
		if c != _scroll:
			h -= c.get_combined_minimum_size().y
	return h - float(_col.get_theme_constant(&"separation")) * float(maxi(n - 1, 0))


func _queue_hscroll() -> void:
	if _hband_queued:
		return
	_hband_queued = true
	_update_hscroll.call_deferred()


## ◀ ▶ 띠 보이기 — (P7-R — BUG-0096) 판단(needs_hscroll)이 띠를 끈 칸 크기로만 정해져 띠를 켜고 끄는 것이 판단을 바꾸지 않는다 → 띠가 바뀌어 칸이
## 다시 정렬되면(resized) 한 번 더 불려도 같은 답이라 멈춘다(입력이 바뀔 때마다 판단 1 + 띠가 바뀐 뒤 1). 예전 주석의 가정("띠가 나타나 칸이 낮아져도 넓은 내용은
## 여전히 넓다")은 낡은 칸 크기를 읽는 동안 맞지 않았다 — 켬 · 끔 두 상태가 다 스스로 맞는 자리가 있다
func _update_hscroll() -> void:
	_hband_queued = false
	_hscroll_updates += 1
	if not is_inside_tree():
		return
	var want: bool = needs_hscroll()
	if want != scroll_band.visible:
		scroll_band.visible = want
	_refresh_hscroll_dim()


## (P7-R — BUG-0096 회귀 시험) 지금까지 ◀ ▶ 띠 판단을 한 횟수
func hscroll_update_count() -> int:
	return _hscroll_updates


func _refresh_hscroll_dim() -> void:
	var hb: HScrollBar = _scroll.get_h_scroll_bar()
	var at_left: bool = _scroll.scroll_horizontal <= 0
	var at_right: bool = float(_scroll.scroll_horizontal) >= hb.max_value - hb.page - 0.5
	if scroll_left.dim != at_left:
		scroll_left.dim = at_left
		scroll_left.queue_redraw()
	if scroll_right.dim != at_right:
		scroll_right.dim = at_right
		scroll_right.queue_redraw()


func show_trash(on: bool) -> void:
	trash.visible = on
	trash.hover = false
	_place_overlays()


func _place_overlays() -> void:
	fit_header()
	var bar: VScrollBar = _scroll.get_v_scroll_bar()
	var inner: float = size.x - _col.offset_left + _col.offset_right - (bar.get_combined_minimum_size().x if bar.visible else 0.0)
	if absf(inner - _content.visible_w) > 0.5:
		_content.visible_w = inner
		_content.queue_sort()
	var sr: Rect2 = scroll_rect_local()
	var across: HScrollBar = _scroll.get_h_scroll_bar()
	_corner.visible = bar.visible and across.visible
	_corner.size = Vector2(bar.get_combined_minimum_size().x, across.get_combined_minimum_size().y)
	_corner.position = sr.end - _corner.size
	_veil.position = sr.position
	_veil.size = sr.size
	trash.size = Vector2(TRASH, TRASH)
	trash.position = sr.end - Vector2(TRASH + 12.0, TRASH + 12.0)


func _on_scroll_rect_changed() -> void:
	_place_overlays()
	queue_redraw()


## 보이는 스크롤 사각형(이 노드 좌표)
func scroll_rect_local() -> Rect2:
	return Rect2(_col.position + _scroll.position, _scroll.size)


## 제목 "내 코드"(내용 맨 위) — 시험·코치 마크
func title_label() -> BlockView.FitLabel:
	return _title


func scroll_by(px: float) -> void:
	_scroll.scroll_vertical = int(float(_scroll.scroll_vertical) + px)


func get_scroll() -> ScrollContainer:
	return _scroll


func content() -> Control:
	return _content


## (Core 0.2.2 — RB-06 이전 Phase 결함) 컨트롤이 넘김 칸 안에 **다** 보이게 바로 넘긴다(세로·가로 — 가장자리 여백 REVEAL_MARGIN; 컨트롤이 칸보다 크면
## 왼쪽·위 끝이 보이게). 돌려주는 값 = 넘긴 양(내용은 그 반대로 움직인다 — 같은 틀에 그 컨트롤 자리를 쓰는 쪽(칩 말풍선)이 뺀다: 넘김 뒤 자식 배치는
## 다음 정렬 때). 고른 칩·Tab으로 닿은 ⋯·넣은 블록이 쓴다(전에는 W4 s12 Compact에서 바꿔야 하는 칩이 36 %만 보였다 — R-β 측정)
func reveal(c: Control, _reduce_motion: bool = true) -> Vector2:
	if c == null or not is_instance_valid(c) or not c.is_inside_tree() or not _scroll.is_ancestor_of(c):
		return Vector2.ZERO
	var view: Rect2 = _scroll.get_global_rect()
	var vb: VScrollBar = _scroll.get_v_scroll_bar()
	var hb: HScrollBar = _scroll.get_h_scroll_bar()
	var w: float = view.size.x - (vb.size.x if vb.visible else 0.0)
	var h: float = view.size.y - (hb.size.y if hb.visible else 0.0)
	var r: Rect2 = c.get_global_rect()
	var d := Vector2(_axis_shift(r.position.x - view.position.x, r.size.x, w), _axis_shift(r.position.y - view.position.y, r.size.y, h))
	if d == Vector2.ZERO:
		return d
	var h0: int = _scroll.scroll_horizontal
	var v0: int = _scroll.scroll_vertical
	_scroll.scroll_horizontal = maxi(0, h0 + roundi(d.x))
	_scroll.scroll_vertical = maxi(0, v0 + roundi(d.y))
	return Vector2(float(_scroll.scroll_horizontal - h0), float(_scroll.scroll_vertical - v0))


## 한 축: 보이는 길이 span 안에서 [at, at + len]이 여백 안에 들도록 넘길 양(크면 앞 끝 우선)
static func _axis_shift(at: float, length: float, span: float) -> float:
	var m: float = REVEAL_MARGIN
	if at < m:
		return at - m
	if at + length > span - m:
		return minf(at + length - (span - m), at - m)
	return 0.0


## 다시 만든 뒤(배치 전) — REVEAL_FRAMES 틀 뒤에 reveal
func reveal_later(c: Control, _reduce_motion: bool = true) -> void:
	_reveal_pending = c
	_reveal_frames = REVEAL_FRAMES
	set_process(true)


func _process(_delta: float) -> void:
	if _reveal_frames <= 0:
		set_process(false)
		return
	_reveal_frames -= 1
	if _reveal_frames == 0:
		var c: Control = _reveal_pending
		_reveal_pending = null
		set_process(false)
		if c != null and is_instance_valid(c):
			reveal(c)
		if _show_pending != null:
			_step_now = null                                  # 문제가 난 블록이 먼저다 — 한 단계 따라가기가 뒤이어 다른 데로 데려가지 않게
			_step_next = null
			_show_block()
		elif _step_now != null:
			_follow_step()


## (P8-L — UI_UX_SPEC §6.8-2 "자동 스크롤로 보이게") 문제가 난 블록 하나를 보여 준다: 배치가 끝난 뒤 머리(위 up — 배지 · 아래 down — 꼬리표 틈)가 보이는 칸
## 위아래 20 % 안쪽에 오게, 가로로도 왼쪽 끝이 보이게 넘긴다. **한 번**이고 직접 넘기고 쉬는 중이어도 한다(실행이 끝났다 — 아이가 봐야 할 것이 이것 하나다).
## 그 뒤 아이가 넘기면 다시 데려오지 않는다
func show_later(c: Control, up: float, down: float, reduce_motion: bool) -> void:
	_show_pending = c
	_show_up = up
	_show_down = down
	_show_still = reduce_motion
	_reveal_frames = maxi(_reveal_frames, REVEAL_FRAMES)
	set_process(true)


func _show_block() -> void:
	var c: Control = _show_pending
	_show_pending = null
	if not is_instance_valid(c) or not c.is_inside_tree():
		return
	var hb: HScrollBar = _scroll.get_h_scroll_bar()
	var h: float = _scroll.size.y - (hb.size.y if hb.visible else 0.0)
	var origin: Vector2 = _content.get_global_rect().position
	var at: Vector2 = c.get_global_rect().position - origin
	var top: float = at.y - _show_up
	var bottom: float = at.y + c.size.y + _show_down
	var base: float = _follow_target if _follow_tween != null and _follow_tween.is_running() else float(_scroll.scroll_vertical)
	var room: float = minf(h * 0.2, maxf(0.0, (h - (bottom - top)) * 0.5))
	var to: float = _fit_range(base, top - room, bottom + room, h)
	if absf(to - base) >= 1.0:
		_scroll_to(to, _show_still)
	var left: float = at.x - LEFT_ROOM
	if left < float(_scroll.scroll_horizontal) or at.x > float(_scroll.scroll_horizontal) + _visible_scroll_w() * 0.6:
		_scroll.scroll_horizontal = maxi(0, floori(left))


## (P8-E ② — 좁은 화면) 한 단계에서 멈췄을 때: ① 지금 블록(머리 + 아래 꼬리표 틈 gap)이 다 보이고 ② "다음" 블록도 함께 들어가면 그것까지 보이게
## 넘긴다. 둘이 한 칸에 안 들어가면(멀리 있는 함수 · 반복 머리) 지금 블록만 — 지금 블록이 먼저다. 배치가 끝난 뒤(REVEAL_FRAMES 틀) 내용 좌표로 세므로
## 하던 자동 넘김과 겹쳐도 자리가 맞는다. 아이가 직접 넘기고 쉬는 동안은 안 한다(force = 아이가 눌러 연 꼬리표 — 그것은 보여야 한다)
func follow_later(now: Control, gap: float, next: Control, reduce_motion: bool, force: bool = false) -> void:
	_step_now = now
	_step_next = next
	_step_gap = gap
	_step_still = reduce_motion
	_step_force = force
	_reveal_frames = maxi(_reveal_frames, REVEAL_FRAMES)
	set_process(true)


func _follow_step() -> void:
	var now: Control = _step_now
	var next: Control = _step_next
	_step_now = null
	_step_next = null
	if not is_instance_valid(now) or not now.is_inside_tree() or (is_follow_resting() and not _step_force):
		return
	var hb: HScrollBar = _scroll.get_h_scroll_bar()
	var h: float = _scroll.size.y - (hb.size.y if hb.visible else 0.0)
	var base: float = _follow_target if _follow_tween != null and _follow_tween.is_running() else float(_scroll.scroll_vertical)
	var origin: float = _content.get_global_rect().position.y
	var top: float = now.get_global_rect().position.y - origin
	var bottom: float = top + now.size.y + _step_gap
	var to: float = _fit_range(base, top - STEP_MARGIN, bottom + STEP_MARGIN, h)
	if is_instance_valid(next) and next != now and next.is_inside_tree():
		var next_top: float = next.get_global_rect().position.y - origin
		var both: float = _fit_range(to, next_top - STEP_MARGIN, next_top + next.size.y + STEP_MARGIN, h)
		if both <= top - 4.0 and both + h >= bottom:
			to = both
	if absf(to - base) >= 1.0:
		_scroll_to(to, _step_still)


## 보이는 길이 h의 창을 [a, b]가 다 들도록 가장 조금 옮긴 자리(창보다 길면 위 끝이 보이게)
static func _fit_range(at: float, a: float, b: float, h: float) -> float:
	if b - a >= h or a < at:
		return maxf(0.0, a)
	return maxf(at, b - h)


## 블록이 보이는 영역 위아래 20 % 밖이면 200 ms 스크롤(§6.2). 움직임 줄이기 = 바로
func ensure_visible(c: Control, reduce_motion: bool) -> void:
	if c == null or not is_instance_valid(c):
		return
	var top: float = c.get_global_rect().position.y - _scroll.get_global_rect().position.y
	var h: float = _scroll.size.y
	var target: float = float(_scroll.scroll_vertical)
	if top < h * 0.2:
		target += top - h * 0.2
	elif top + c.size.y > h * 0.8:
		target += top + c.size.y - h * 0.8
	else:
		return
	_scroll_to(target, reduce_motion)


## 자동 넘김 한 번(200 ms — 움직임 줄이기 = 바로)
func _scroll_to(target: float, reduce_motion: bool) -> void:
	_stop_follow()
	_follow_target = maxf(0.0, target)
	if reduce_motion:
		_scroll.scroll_vertical = int(_follow_target)
		return
	_follow_tween = create_tween()
	_follow_tween.tween_property(_scroll, "scroll_vertical", int(_follow_target), 0.2)


# ---- (P8-E ⑦) 직접 넘기면 자동 넘김 쉬기 ----

func _on_scroll_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if event is InputEventPanGesture or event is InputEventScreenDrag or (mb != null and mb.pressed and mb.button_index in
			[MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]):
		note_user_scroll()


## 막대: 누름 · 끄는 동안(손을 뗀 때부터 3초) · 막대 위 휠
func _on_bar_input(event: InputEvent) -> void:
	var mm := event as InputEventMouseMotion
	if event is InputEventMouseButton or event is InputEventPanGesture or event is InputEventScreenDrag \
			or (mm != null and (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0):
		note_user_scroll()


## 아이가 직접 넘겼다 — 지금부터 FOLLOW_REST_MS 동안 자동 넘김을 쉰다(하던 자동 넘김도 그 자리에서 멈춘다)
func note_user_scroll() -> void:
	_user_scrolled_at = int(now_ms.call())
	_stop_follow()


## 지금 자동 넘김을 쉬는 중인가
func is_follow_resting() -> bool:
	return _user_scrolled_at >= 0 and int(now_ms.call()) - _user_scrolled_at < FOLLOW_REST_MS


## 쉬기 끝(새 실행 · 한 단계 · 계속을 누름 — "지금 블록을 보여 줘"라는 뜻)
func end_follow_rest() -> void:
	_user_scrolled_at = -1


func _stop_follow() -> void:
	if _follow_tween != null and _follow_tween.is_valid():
		_follow_tween.kill()
	_follow_tween = null


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var hc: bool = BlockView.is_high_contrast(self)              # (P6-ED CR-AX-4) 바탕·격자·테두리 = 색 묶음(고대비 = 흰 바탕 · 회색 점 · 3 px 검정)
	draw_style_box(BlockView.box(BlockView.pal(self, &"program_bg"), BlockView.pal(self, &"border"), 24.0, 0.0, float(UiTokens.HC_BORDER) if hc else 2.0), r)
	var sr: Rect2 = scroll_rect_local()
	var gc: Color = BlockView.pal(self, &"program_grid")
	if sr != _grid_rect or gc != _grid_color:
		_build_grid(sr, gc)
	if not _grid_points.is_empty():
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), PackedInt32Array(), _grid_points, _grid_colors)
	if has_focus():
		BlockView.outline(self, r.grow(-2.0), BlockView.pal(self, &"ink"), 3.0)


## 점 격자(§7.1 program.grid — 24 px 간격 · 반지름 1.5) 삼각형 목록: 점 틀(CanvasBatch 원)을 칸마다 옮겨 붙인다
func _build_grid(sr: Rect2, color: Color = BlockView.PROGRAM_GRID) -> void:
	_grid_rect = sr
	_grid_color = color
	var b := CanvasBatch.new()
	var dot: Array = CanvasBatch.disc(1.5, 8)
	var y: float = sr.position.y + GRID_STEP * 0.5
	while y < sr.end.y:
		var x: float = sr.position.x + GRID_STEP * 0.5
		while x < sr.end.x:
			b.put(dot, Vector2(x, y), color)
			x += GRID_STEP
		y += GRID_STEP
	_grid_points = b.points
	_grid_colors = b.colors


## 지금 점 격자의 점 수(시험·진단 — 그린 사각형 기준)
func grid_dot_count() -> int:
	var per: int = (CanvasBatch.disc(1.5, 8)[0] as PackedVector2Array).size()
	return roundi(float(_grid_points.size()) / float(maxi(1, per)))


## 지금 점 격자를 만든 스크롤 사각형(시험·진단)
func grid_rect() -> Rect2:
	return _grid_rect


## (P6-ED CR-AX-4) 지금 점 격자 점 색(시험·진단 — 그린 값)
func grid_color() -> Color:
	return _grid_color


func _notification(what: int) -> void:
	if what == NOTIFICATION_FOCUS_ENTER or what == NOTIFICATION_FOCUS_EXIT:
		queue_redraw()
	elif what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_TRANSLATION_CHANGED:
		_queue_fit_header()                                       # 글자 크기·언어 — 머리줄 칸 폭이 바뀐다(D-Q1)



func _gui_input(event: InputEvent) -> void:
	if event is InputEventKey and key_handler.is_valid() and bool(key_handler.call(event)):
		accept_event()
