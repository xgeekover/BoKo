class_name StudioPalettePanel
extends Control
## 오른쪽 도구 칸(ST-2 · ST-3): 탭 셋(땅 · 물건 · 기계) + 조각 타일 3열. 고르면 tool_picked만 보낸다 — 잠긴 조각을 누르면 locked_pressed.

signal tool_picked(piece: StringName, by_key: bool)
signal locked_pressed(piece: StringName)

const COLUMNS: int = 3
const GAP: float = 12.0
const TAB_H: float = 64.0
const TAB_ICON: int = 32
const HINT_SEC: float = 1.2
const TILE_BASE: Dictionary = {"compact": Vector2(112.0, 112.0), "regular": Vector2(144.0, 144.0)}

var _services: AppServices = null
var _back: Panel = null
var _tabs: Dictionary = {}                  # 탭 → Button
var _tab_frames: Dictionary = {}            # 탭 → Panel
var _tiles: Dictionary = {}                 # 조각 → StudioTile
var _sheet: StudioPieceSheet = null
var _tab: StringName = StudioPieces.TABS[0]
var _tool: StringName = StudioPieces.LOOK
var _hint: Panel = null                     # 「여기 있어」 — 탭 둘레의 주황 테두리(안 된 칸의 테두리와 같은 색)
var _hint_tween: Tween = null
var _mode: String = "compact"


func setup(services: AppServices) -> void:
	name = "Tools"
	_services = services
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back = StudioLook.overlay_panel("Back")
	add_child(_back)
	_sheet = StudioPieceSheet.new()
	_sheet.setup(services)
	add_child(_sheet)
	for tab: StringName in StudioPieces.TABS:
		var b: Button = UiBuild.button("core.studio.tab.%s" % tab, &"IconButton")
		b.name = "Tab_%s" % tab
		UiBuild.set_icon(b, String(StudioPieces.TAB_ICONS[tab]), TAB_ICON)
		b.pressed.connect(show_tab.bind(tab))
		add_child(b)
		_tabs[tab] = b
		var f: Panel = StudioLook.overlay_panel("Picked")
		b.add_child(f)
		_tab_frames[tab] = f
	_hint = StudioLook.overlay_panel("Hint")
	_hint.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_hint.visible = false
	add_child(_hint)
	for tab2: StringName in StudioPieces.TABS:
		for piece: StringName in StudioPieces.in_tab(tab2):
			var t := StudioTile.new()
			t.setup(piece)
			t.pressed.connect(_on_tile.bind(piece))
			add_child(t)
			_tiles[piece] = t
	show_tab(_tab)


## 잠금을 다시 읽는다(만나 본 블록 — 화면을 열 때). 낮추기는 높이기와 함께 열린다(높인 땅이 없으면 할 일이 없다)
func refresh_locks() -> void:
	for piece: StringName in _tiles.keys():
		(_tiles[piece] as StudioTile).set_locked(not _services.studio.can_use_piece(StudioPieces.lock_of(piece)))


func show_tab(tab: StringName) -> void:
	_tab = tab
	for t: StringName in _tabs.keys():
		(_tab_frames[t] as Panel).visible = t == tab
	for piece: StringName in _tiles.keys():
		(_tiles[piece] as StudioTile).visible = StudioPieces.in_tab(tab).has(piece)


## 그 탭을 잠깐 반짝인다(구름 · 다리를 놓을 구멍은 땅 탭에 있다). 움직임 줄이기면 테두리만
func hint_tab(tab: StringName, reduced: bool) -> void:
	var b: Button = _tabs[tab]
	_hint.position = b.position - Vector2(4.0, 4.0)
	_hint.size = b.size + Vector2(8.0, 8.0)
	_hint.visible = true
	if _hint_tween != null:
		_hint_tween.kill()
	_hint_tween = create_tween()
	_hint_tween.tween_interval(HINT_SEC)
	_hint_tween.tween_callback(_hint.hide)
	b.scale = Vector2.ONE
	UiMotion.pulse(b, reduced, 1)


## 지금 반짝이는 탭(시험 · 진단). 없으면 &""
func get_hinted_tab() -> StringName:
	for tab: StringName in _tabs.keys():
		if _hint.visible and _hint.position.is_equal_approx((_tabs[tab] as Button).position - Vector2(4.0, 4.0)):
			return tab
	return &""


func get_tab() -> StringName:
	return _tab


func set_tool(tool: StringName) -> void:
	_tool = tool
	for piece: StringName in _tiles.keys():
		(_tiles[piece] as StudioTile).set_picked(piece == tool)
	var tab: StringName = StudioPieces.tab_of(tool)
	if tab != &"" and tab != _tab:
		show_tab(tab)


func get_tile(piece: StringName) -> StudioTile:
	return _tiles.get(piece, null)


func get_tab_button(tab: StringName) -> Button:
	return _tabs.get(tab, null)


func get_sheet() -> StudioPieceSheet:
	return _sheet


## 글이 다 들어가는 폭: 타일 셋(기본 폭 또는 가장 긴 이름)과 탭 셋 가운데 넓은 쪽
func wanted_width(mode: String) -> float:
	return _tile_size(mode).x * COLUMNS + GAP * (COLUMNS + 1)


## 탭마다 글에 맞는 폭 — 남는 폭은 똑같이 나눈다(짧은 「땅」의 자리를 긴 이름이 쓴다)
func _tab_widths() -> Array[float]:
	var out: Array[float] = []
	var total: float = 0.0
	for tab: StringName in StudioPieces.TABS:
		out.append(maxf(UiTokens.TARGET_MIN, ceilf(AutoFit.min_width(_tabs[tab]))))
		total += out.back()
	var spare: float = maxf(0.0, (size.x - GAP * float(COLUMNS + 1) - total) / float(COLUMNS))
	for i: int in range(out.size()):
		out[i] += spare
	return out


func arrange(mode: String) -> void:
	_mode = mode
	var tile: Vector2 = _tile_size(mode)
	var font_px: int = _caption_px(tile.x - StudioTile.EDGE * 2.0)
	var widths: Array[float] = _tab_widths()
	var x: float = GAP
	for tab: StringName in StudioPieces.TABS:
		var b: Button = _tabs[tab]
		var w: float = widths[StudioPieces.TABS.find(tab)]
		b.position = Vector2(x, GAP)
		StudioLook.fit_button(b, Vector2(w, TAB_H))
		x += w + GAP
		var pieces: Array[StringName] = StudioPieces.in_tab(tab)
		for k: int in range(pieces.size()):
			var t: StudioTile = _tiles[pieces[k]]
			t.position = Vector2(GAP + float(k % COLUMNS) * (tile.x + GAP), GAP * 2.0 + TAB_H + float(k / COLUMNS) * (tile.y + GAP))
			t.size = tile
			t.set_caption_size(font_px)
	var shown: float = (_tiles[&"ground"] as StudioTile).picture_rect().size.x
	_sheet.draw_at(shown * get_viewport().get_final_transform().get_scale().x)
	if not RenderingServer.frame_post_draw.is_connected(_show_pictures):
		RenderingServer.frame_post_draw.connect(_show_pictures, CONNECT_ONE_SHOT)


## 그림표를 실제로 그린 뒤에 타일의 그림을 3D로 바꾼다(그 전 한 프레임 · 그리지 않는 실행 = 아이콘 — 빈 타일이 보이는 때가 없다)
func _show_pictures() -> void:
	for piece: StringName in _tiles.keys():
		(_tiles[piece] as StudioTile).set_picture(_sheet.picture(piece), _sheet.sky_color(), piece == &"void")


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and _back != null:
		_back.add_theme_stylebox_override("panel", get_theme_stylebox("panel", "CardPanel"))
		for f: Panel in _tab_frames.values():
			f.add_theme_stylebox_override("panel", StudioLook.picked_box(self, true))
		_hint.add_theme_stylebox_override("panel", StudioLook.box(Color(1, 1, 1, 0), StudioLook.color(self, &"oops_line"), 5, UiTokens.RADIUS_M + 6))


func _tile_size(mode: String) -> Vector2:
	var base: Vector2 = TILE_BASE[mode]
	var w: float = base.x
	for t: StudioTile in _tiles.values():
		var lo: int = AutoFit.min_size(AutoFit.base_size(t.caption))
		w = maxf(w, ceilf(AutoFit.text_width(t.caption, AutoFit.shown_text(t.caption), lo)) + StudioTile.EDGE * 2.0)
	var tabs: float = 0.0
	for b: Button in _tabs.values():
		tabs += maxf(UiTokens.TARGET_MIN, ceilf(AutoFit.min_width(b)))
	return Vector2(maxf(w, ceilf(tabs / float(COLUMNS))), base.y)


## 모든 이름이 한 줄에 들어가는 가장 큰 글자(테마 크기 ~ 85 %)
func _caption_px(width: float) -> int:
	var px: int = 1000
	for t: StudioTile in _tiles.values():
		var had: int = AutoFit.base_size(t.caption)
		var lo: int = AutoFit.min_size(had)
		while had > lo and AutoFit.text_width(t.caption, AutoFit.shown_text(t.caption), had) > width:
			had = maxi(lo, had - AutoFit.STEP_PX)
		px = mini(px, had)
	return px


func _on_tile(piece: StringName) -> void:
	if (_tiles[piece] as StudioTile).is_locked():
		locked_pressed.emit(piece)
	else:
		tool_picked.emit(piece, StudioLook.was_key(_tiles[piece]))
