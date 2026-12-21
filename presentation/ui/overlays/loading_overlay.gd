extends Control
## 로딩·전환 `loading`(WF-14 §1 · UX-R15). SceneManager가 OverlayRoot 맨 위에 하나 두고 S1에서 덮고 S7에서 걷는다.
## **P1**: 구름 와이프·타일 넘김 대신 하늘색 페이드(움직임 줄이기 모양 — N-E10). 1 s 넘으면 "불러오는 중", 5 s 넘으면 "조금만 기다려 줘…".
## 덮는 동안 아래 입력을 막는다(MOUSE_FILTER_STOP). 시간은 OverlayRoot(ALWAYS)라 일시정지 중에도 흐른다.
## **P4(P4-U — P4-G CR-G1)**: `set_transition(kind, reduce_motion?)` — 다음 덮기·걷기의 모양(Route.transition — UI_UX_SPEC §2.2 · GAME_DESIGN §4.3):
##   &"tile_flip"(허브 ↔ 퍼즐 "타일 넘김" — 화면이 발판 타일 모양으로 대각선 차례로 뒤집혀 덮인다) · &"cloud_wipe"(그 밖 화면 전환 — 구름 띠가
##   왼쪽에서 오른쪽으로 쓸고 지나간다) · &"none"·모르는 값·**움직임 줄이기**(UX-R20 — 페이드로 대체) = 하늘색 페이드(P1 모양 그대로).
##   kind 자리에는 Route(그 transition 값을 쓴다)도 받는다. 둘째 인수: bool = 움직임 줄이기, 숫자 = 무시(길이는 cover/uncover의 duration).
##   길이·신호(covered·uncovered)·입력 막기는 모양과 무관하게 같다 — 덮개가 다 덮인 뒤에만 covered(그때 화면 전체가 하늘색).
## (P6-I0 — CR-AX-4 나머지) 색 = 테마 색 묶음 BokoPalette(`sky_bottom` 덮개 · `paper` 구름 공 — 고대비를 따라감, 테마가 바뀌면 다시 칠함).
## (Core 0.3.4 BUG-0100) SceneManager가 움직임 줄이기를 둘째 인수로 넘긴다. 덮거나 걷는 **도중**에 모양이 바뀌어도(덮인 채 설정이 바뀜) 그 덮기 · 걷기는
##   시작한 모양으로 끝까지 그린다(_anim_style — 전에는 그리기가 지금 모양을 다시 물어 도중에 페이드가 되면 덮개가 안 보였다). 새 모양은 다음 덮기 · 걷기부터.
signal covered()
signal uncovered()

const SHOW_TEXT_AFTER_SEC: float = 1.0
const WAIT_TEXT_AFTER_SEC: float = 5.0
const STYLES: Array[StringName] = [&"tile_flip", &"cloud_wipe"]
const TILE_PX: float = 120.0          # 타일 넘김 한 칸(논리 px)
const TILE_STAGGER: float = 0.55      # 대각선 차례 지연이 차지하는 진행 비율(나머지 = 한 칸이 뒤집히는 시간)
const CLOUD_R: float = 140.0          # 구름 띠 앞머리 공 반지름

var _fill: ColorRect = null
var _text: Label = null
var _tween: Tween = null
var _covered: bool = false
var _elapsed: float = 0.0
var _active: bool = false
var _kind: StringName = &"none"
var _reduce_motion: bool = false
var _progress: float = 0.0            # 0 = 걷힘, 1 = 다 덮임(모양 있는 전환만 — 페이드는 modulate)
var _anim_style: StringName = &"fade" # (BUG-0100) 지금(또는 마지막) 덮기 · 걷기가 그리는 모양 — 시작할 때 정한다


func _init() -> void:
	name = "LoadingOverlay"
	UiBuild.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fill = ColorRect.new()
	_fill.color = UiTokens.SKY_BOTTOM   # 트리에 들어오면 색 묶음 값으로(_notification)
	UiBuild.full_rect(_fill)
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fill)
	_text = UiBuild.label("core.ui.loading", &"BodyLabel")
	_text.name = "Text"
	_text.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_text.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_text.grow_vertical = Control.GROW_DIRECTION_BOTH
	_text.visible = false
	add_child(_text)
	modulate.a = 0.0
	visible = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_ENTER_TREE or what == NOTIFICATION_THEME_CHANGED:
		_fill.color = _sky()
		queue_redraw()


## 덮개 색(색 묶음 sky_bottom — 고대비 = 흰색)
func _sky() -> Color:
	return BlockView.pal(self, &"sky_bottom")


## 다음 덮기·걷기의 모양(머리 주석). 덮인 채로 바꾸면 걷기부터 새 모양
func set_transition(kind: Variant, reduce_motion: Variant = null) -> void:
	var k: StringName = &"none"
	if kind is Route:
		k = (kind as Route).transition
	elif typeof(kind) == TYPE_STRING_NAME or typeof(kind) == TYPE_STRING:
		k = StringName(String(kind))
	_kind = k
	if typeof(reduce_motion) == TYPE_BOOL:
		_reduce_motion = bool(reduce_motion)


## 지금 모양 — &"tile_flip" | &"cloud_wipe" | &"fade"(none·모르는 값·움직임 줄이기)
func get_transition() -> StringName:
	return _kind if STYLES.has(_kind) and not _reduce_motion else &"fade"


## duration 0 = 바로 덮음. 덮이면 covered.
func cover(duration: float) -> void:
	_kill()
	visible = true
	_active = true
	_elapsed = 0.0
	_text.visible = false
	_text.text = "core.ui.loading"
	mouse_filter = Control.MOUSE_FILTER_STOP
	_anim_style = get_transition()
	var styled: bool = _anim_style != &"fade"
	_fill.visible = not styled
	if duration <= 0.0:
		modulate.a = 1.0
		_set_progress(1.0)
		_on_covered()
		return
	_tween = create_tween()
	if styled:
		modulate.a = 1.0
		_tween.tween_method(_set_progress, _progress, 1.0, duration * (1.0 - _progress))
	else:
		_tween.tween_property(self, "modulate:a", 1.0, duration * (1.0 - modulate.a))
	_tween.tween_callback(_on_covered)


func uncover(duration: float) -> void:
	_kill()
	_active = false
	_text.visible = false
	if duration <= 0.0:
		_on_uncovered()
		return
	_tween = create_tween()
	if get_transition() != &"fade" and _progress > 0.0:     # 모양으로 덮였으면 같은 모양으로 걷는다(페이드로 덮였으면 페이드)
		_anim_style = get_transition()
		_fill.visible = false
		_tween.tween_method(_set_progress, _progress, 0.0, duration * _progress)
	else:
		_anim_style = &"fade"
		_set_progress(0.0)
		_fill.visible = true
		_tween.tween_property(self, "modulate:a", 0.0, duration * modulate.a)
	_tween.tween_callback(_on_uncovered)


func is_covered() -> bool:
	return _covered


## 시험·진단 — 모양 있는 전환의 진행(0 걷힘 ~ 1 다 덮임)
func get_progress() -> float:
	return _progress


## (BUG-0100) 시험·진단 — 지금 그리는 모양: 페이드(하늘색 판 + 불투명도) 또는 덮기 · 걷기를 시작할 때 정한 모양(&"tile_flip" | &"cloud_wipe")
func get_drawn_style() -> StringName:
	return &"fade" if _fill.visible else _anim_style


func _process(delta: float) -> void:
	if not _active:
		return
	_elapsed += delta
	if _elapsed >= SHOW_TEXT_AFTER_SEC and not _text.visible:
		_text.visible = true
	if _elapsed >= WAIT_TEXT_AFTER_SEC and _text.text != "core.ui.loading.wait":
		_text.text = "core.ui.loading.wait"


func _set_progress(p: float) -> void:
	_progress = clampf(p, 0.0, 1.0)
	queue_redraw()


## 모양 있는 전환 그리기(페이드면 _fill이 맡는다). 다 덮이면(1) 화면 전체 하늘색 — covered 뒤 장면 바꾸기가 보이지 않게
func _draw() -> void:
	if _fill.visible or _progress <= 0.0:
		return
	var area := Rect2(Vector2.ZERO, size)
	if _progress >= 1.0:
		draw_rect(area, _sky())
		return
	match _anim_style:
		&"tile_flip":
			_draw_tiles(area)
		&"cloud_wipe":
			_draw_cloud(area)


## 타일 넘김: 칸마다 대각선 차례로 세로로 뒤집혀(높이 0 → 칸 전체) 덮는다. 윗면 = 하늘색, 뒤집히는 동안 아래 옆면(§7.5 옆면 = 바탕 × 0.75)
func _draw_tiles(area: Rect2) -> void:
	var cols: int = int(ceil(area.size.x / TILE_PX))
	var rows: int = int(ceil(area.size.y / TILE_PX))
	var span: float = float(maxi(1, cols + rows - 2))
	var sky: Color = _sky()
	var lip: Color = sky * UiTokens.SIDE_FACTOR
	lip.a = 1.0
	for r: int in range(rows):
		for c: int in range(cols):
			var start: float = TILE_STAGGER * float(r + c) / span
			var t: float = clampf((_progress - start) / (1.0 - TILE_STAGGER), 0.0, 1.0)
			if t <= 0.0:
				continue
			var cell := Rect2(Vector2(c, r) * TILE_PX, Vector2(TILE_PX, TILE_PX))
			var h: float = cell.size.y * t
			var top := Rect2(cell.position.x, cell.get_center().y - h * 0.5, cell.size.x, h)
			draw_rect(top, sky)
			if t < 1.0:
				draw_rect(Rect2(top.position.x, top.end.y - minf(6.0, h), top.size.x, minf(6.0, h)), lip)


## 구름 와이프: 왼쪽부터 덮이는 띠 + 앞머리에 구름 공 셋
func _draw_cloud(area: Rect2) -> void:
	var front: float = (area.size.x + CLOUD_R * 2.0) * _progress - CLOUD_R
	if front > 0.0:
		draw_rect(Rect2(0.0, 0.0, front, area.size.y), _sky())
	var white: Color = BlockView.pal(self, &"paper")
	var n: int = int(ceil(area.size.y / CLOUD_R)) + 1
	for i: int in range(n):
		var y: float = float(i) * CLOUD_R
		var bump: float = CLOUD_R * (0.7 if i % 2 == 0 else 1.0)
		draw_circle(Vector2(front, y), bump, white)


func _on_covered() -> void:
	_covered = true
	covered.emit()


func _on_uncovered() -> void:
	_covered = false
	modulate.a = 0.0
	_set_progress(0.0)
	_fill.visible = true
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	uncovered.emit()


func _kill() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
