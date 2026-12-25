class_name PaletteView
extends Control
## 팔레트(P3-F — UI_UX_SPEC §5.9·§4.3: 프로그램 영역 오른쪽 끝 열). 내용 = 스테이지 `palette.blocks`만 — 항목은 domain
## `BlockRegistry.build_palette`(CE §2.6)가 만든 그대로(순서·켜짐·남은 개수·이유). 배우지 않은 블록은 보이지 않는다.
## 묶음: 카테고리가 2개 이상이면 묶음마다 얇은 머리(32, 누를 수 없음). 함수를 만들면 "내 함수" 묶음이 맨 위(§5.10 — 부르기 타일).
## 타일 = [아이콘][이름] 248×64(Compact 176×64) 발판 — 블록과 같은 카테고리 색. 남은 개수 배지 "×2", 0 또는 꺼짐 = 흐림 + 자물쇠 +
## 툴팁(이유 키). (0.5.0 검토) Compact 176에서는 배지가 이름 칸을 먹지 않는다 — "×2"는 그림 아래, 자물쇠는 그림 귀퉁이에 겹쳐서(전에는 "Make a functio / n"처럼 낱말이 끊겼다). 길면 ▲▼(64×64) + 휠(자동 스크롤 없음 — 아이가 잃어버리지 않게).
## 누르기·끌기·"해 보기"는 handler(BlockEditor)가 해석한다(같은 편집 연산 — §5.2).
## (P5-E2 — ARCHITECTURE §7.2 P5 블록 · UI_UX_SPEC §6.10 2단계) set_hint_glow(block_ids): 그 블록의 타일에 accent 테두리(BlockView.Part.glow) +
##   1회 통통(움직임 줄이기 = 테두리만). 첫 빛나는 타일이 스크롤 밖이면 보이게 넘긴다(이때만 — 편집마다 다시 만들 때는 빛만 다시 입힌다). 키보드 초점은
##   옮기지 않는다. 한도로 흐려진 타일도 빛은 그대로(한도 이유 툴팁 그대로). 빈 목록 = 끔.
## (P6-ED N-ED-07) set_fresh(block_ids): 새 블록 카드에서 막 배운 블록 타일에 "새것" 표시. 처음 넣으면 BlockEditor가 목록에서 뺀다(세션 동안만). 다시 만들 때도 다시 입힌다.
##   (D-193 검토) 표시 = 왼쪽 위 모서리의 작은 노란 별(`NewStar` — 겹쳐 그림 · 누름 없음 · 깜빡임 없음). 전에는 오른쪽 위 글자 띠가 블록 이름을 가렸다. 글 "새것"은 툴팁 앞에.

const CATEGORY_KEY_PREFIX: String = "core.editor.category."
const SCROLL_STEP: float = 76.0
## 힌트 빛남 1회 통통(UI_UX_SPEC §6.10 · §7.7 튀어 오름 꼴 — 위로 BUMP_PX 올라갔다 제자리, 합 BUMP_SEC)
const BUMP_PX: float = 8.0
const BUMP_SEC: float = 0.3
## 다시 보이게 하는 틀 수(막 만든 타일 — 배치 한 틀 + 스크롤 막대 범위 갱신 한 틀)
const REVEAL_FRAMES: int = 2
const LOCK_PX: float = 16.0             # Compact 자물쇠 배지(그림 — 둘레 4) · 그림 귀퉁이 밖으로 나가는 길이
const LOCK_OUT: float = 3.0
const NEW_KEY: String = "core.editor.new_block.ribbon"      # "새것"(새 블록 카드의 꼬리표와 같은 글)

var handler: Callable = Callable()
var key_handler: Callable = Callable()   # 키(초점이 여기일 때) → BlockEditor. 처리했으면 true
var tiles: Array[BlockView.Part] = []
var keyboard_index: int = -1
var reduce_motion: bool = false          # (P5-E2) 빛남 통통을 끄기(BlockEditor.set_reduce_motion이 넣는다)
var patterns: bool = false               # (P6-ED CR-AX-3) 설정 color_patterns — 타일 왼쪽에 카테고리 무늬 띠(BlockEditor가 넣고 다시 만든다)
var _glow_ids: PackedStringArray = PackedStringArray()
var _fresh_ids: PackedStringArray = PackedStringArray()
var _bump: Tween = null
var _m: BlockView.Metrics = null
var _header: HBoxContainer = null
var _scroll: ScrollContainer = null
var _list: VBoxContainer = null
var _title: BlockView.FitLabel = null
var _up: BlockView.Part = null
var _down: BlockView.Part = null
var _dimmed: bool = false
var _reveal_pending: Control = null       # (0.2.1 — CD-3) 배치가 끝난 뒤 다시 보이게 할 타일
var _reveal_frames: int = 0


func _init() -> void:
	name = "PaletteView"
	focus_mode = Control.FOCUS_ALL                 # Tab 정지점 하나(§5.11)
	mouse_filter = Control.MOUSE_FILTER_IGNORE     # 누름은 타일이 받는다(UX 검사기가 타일을 재게)
	clip_contents = true
	var col := VBoxContainer.new()
	col.name = "Column"
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.offset_left = 12.0
	col.offset_top = 8.0
	col.offset_right = -12.0
	col.offset_bottom = -8.0
	col.add_theme_constant_override(&"separation", 12)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(col)
	_header = HBoxContainer.new()
	_header.name = "Header"
	_header.custom_minimum_size = Vector2(0.0, 64.0)
	_header.add_theme_constant_override(&"separation", 12)
	_header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_header)
	_header.add_child(BlockView.icon_stone(BlockView.ICON_DIR + "blocks.svg", 32.0))
	_title = BlockView.fit_label("core.ui.palette.title")       # 말줄임 없이 85 %까지 줄임 → 그래도 넘치면 줄바꿈(§9.1)
	_title.name = "Title"
	_header.add_child(_title)
	_scroll = ScrollContainer.new()
	_scroll.name = "Scroll"
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.focus_mode = Control.FOCUS_NONE
	col.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.name = "Tiles"
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override(&"separation", 12)
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll.add_child(_list)
	var foot := HBoxContainer.new()
	foot.name = "Footer"
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(foot)
	# ▲는 머리줄이 아니라 ▼ 옆(아래 띠)에 — Compact 팔레트 200에서 머리줄에 ▲(64)까지 두면 제목 칸이 48 px만 남는다(메모 N-F-20)
	foot.add_theme_constant_override(&"separation", 12)
	_up = _scroll_button("up.svg", -1, "core.editor.tool.up")
	foot.add_child(_up)
	_down = _scroll_button("down.svg", 1, "core.editor.tool.down")
	foot.add_child(_down)


func _scroll_button(icon: String, dir: int, tip: String) -> BlockView.Part:
	var b := BlockView.Part.new(&"tool", &"tool")
	b.name = "ScrollUp" if dir < 0 else "ScrollDown"
	b.use_tokens(&"paper", &"line")
	b.min_size = Vector2(64.0, 64.0)
	b.set_pad(12.0, 6.0, 12.0, 12.0)
	b.tooltip_text = tip
	b.payload = dir
	b.handler = _on_scroll_button
	b.add_child(BlockView.icon_stone(BlockView.ICON_DIR + icon, 28.0))
	return b


func _on_scroll_button(part: Control, event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed \
			and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		part.accept_event()
		scroll_by(SCROLL_STEP * float(int((part as BlockView.Part).payload)))


## 머리줄 제목(시험·코치 마크)
func title_label() -> BlockView.FitLabel:
	return _title


## 타일이 보이게 스크롤(코치 마크 palette_block:<id> · 시험). (Core 0.2.1 — CD-3) 막 다시 만든 타일(블록을 넣을 때마다 build)은 아직 배치 전이라
## 자리가 틀려 ensure_control_visible이 듣지 않는다(엔진 주석 — 같은 틀에 더한 자식) → 지금 한 번 + 배치가 끝난 뒤 REVEAL_FRAMES 틀 동안 다시
func reveal_tile(t: Control) -> void:
	if t != null and _scroll.is_ancestor_of(t):
		_scroll.ensure_control_visible(t)
		_reveal_pending = t
		_reveal_frames = REVEAL_FRAMES
		set_process(true)


func _process(_delta: float) -> void:
	if _reveal_frames <= 0:
		set_process(false)
		return
	_reveal_frames -= 1
	var t: Control = _reveal_pending
	if t != null and is_instance_valid(t) and t.is_inside_tree() and _scroll.is_ancestor_of(t):
		_scroll.ensure_control_visible(t)
	if _reveal_frames <= 0:
		_reveal_pending = null
		set_process(false)


func scroll_by(px: float) -> void:
	_scroll.scroll_vertical = int(_scroll.scroll_vertical + px)


## 항목으로 타일을 다시 만든다. registry = 블록 모양·색·이름, program = 함수 그림 이름(부르기 타일)
func build(items: Array[PaletteItem], registry: BlockRegistry, program: ProgramModel, m: BlockView.Metrics) -> void:
	_m = m
	for c: Node in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	tiles.clear()
	var mine: Array[PaletteItem] = []
	var rest: Array[PaletteItem] = []
	for it: PaletteItem in items:
		if it.block_id == &"function_call" and it.is_dynamic:
			mine.append(it)
		else:
			rest.append(it)
	var cats: Array[StringName] = []
	for it: PaletteItem in rest:
		if not cats.has(it.category):
			cats.append(it.category)
	var show_heads: bool = cats.size() + (1 if not mine.is_empty() else 0) >= 2
	if not mine.is_empty():
		if show_heads:
			_list.add_child(_group_head("core.editor.functions.title", BlockView.ICON_DIR + "functions.svg"))
		for it: PaletteItem in mine:
			_list.add_child(_tile(it, registry, program))
	var last_cat: StringName = &""
	for it: PaletteItem in rest:
		if show_heads and it.category != last_cat:
			_list.add_child(_group_head(CATEGORY_KEY_PREFIX + String(it.category), ""))
			last_cat = it.category
		_list.add_child(_tile(it, registry, program))
	set_dimmed(_dimmed)
	_apply_glow()                                  # (P5-E2) 다시 만든 타일에도 지금 힌트 빛(넘기기·통통은 set_hint_glow 때만)
	_apply_fresh()                                 # (P6-ED) "새것" 별도
	if keyboard_index >= tiles.size():
		keyboard_index = tiles.size() - 1
	_refresh_keyboard()


# ------------------------------------------------------------------ (P5-E2) 힌트 2단계 빛남 — ARCHITECTURE §7.2 P5 블록

## 힌트 2단계 빛남(UI_UX_SPEC §6.10): block_ids의 타일(함수 부르기처럼 같은 블록 타일이 여럿이면 모두)에 accent 테두리 + 1회 통통,
## 첫 빛나는 타일이 스크롤 밖이면 보이게(배치가 끝난 뒤 — 다음 틀). 빈 목록 = 끔. 키보드 초점은 그대로
func set_hint_glow(block_ids: PackedStringArray) -> void:
	_glow_ids = block_ids.duplicate()
	_apply_glow()
	_stop_bump()
	if not _glow_ids.is_empty():
		_reveal_glow.call_deferred()


## 지금 빛나라고 받은 블록 id(시험·진단)
func hint_glow_ids() -> PackedStringArray:
	return _glow_ids.duplicate()


## 지금 빛나는 타일(그려지는 값 — Part.glow, 시험·진단)
func glowing_tiles() -> Array[BlockView.Part]:
	var out: Array[BlockView.Part] = []
	for t: BlockView.Part in tiles:
		if t.glow:
			out.append(t)
	return out


func _apply_glow() -> void:
	for t: BlockView.Part in tiles:
		var on: bool = _glow_ids.has(String(t.block_id))
		if t.glow != on:
			t.glow = on
			t.queue_redraw()


## 첫 빛나는 타일을 보이게 넘기고(스크롤 밖일 때만 움직인다 — ensure_control_visible) 한 번 통통(움직임 줄이기면 테두리만).
## 그림만 움직인다(offset_transform — 자리 · 누를 곳은 그대로): 자리를 직접 옮기면 튀는 동안 이웃과 12보다 붙고, 튀는 도중 다음 힌트가 오면 그 자리에 남았다
func _reveal_glow() -> void:
	var first: BlockView.Part = null
	for t: BlockView.Part in tiles:
		if t.glow and is_instance_valid(t):
			first = t
			break
	if first == null or not first.is_inside_tree():
		return
	_scroll.ensure_control_visible(first)
	if reduce_motion:
		return
	_bump = create_tween().set_parallel(true)
	for t: BlockView.Part in glowing_tiles():
		t.offset_transform_enabled = true
		t.offset_transform_visual_only = true
		_bump.tween_property(t, ^"offset_transform_position:y", -BUMP_PX, BUMP_SEC * 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_bump.tween_property(t, ^"offset_transform_position:y", 0.0, BUMP_SEC * 0.6).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT) \
				.set_delay(BUMP_SEC * 0.4)


## 튀던 것을 멈추고 제자리로
func _stop_bump() -> void:
	if _bump != null and _bump.is_valid():
		_bump.kill()
	_bump = null
	for t: BlockView.Part in tiles:
		if t.offset_transform_enabled:
			t.offset_transform_position = Vector2.ZERO


# ------------------------------------------------------------------ (P6-ED N-ED-07) "새것" 별

func set_fresh(block_ids: PackedStringArray) -> void:
	_fresh_ids = block_ids.duplicate()
	_apply_fresh()


## 지금 별을 단 블록 id(시험·진단)
func fresh_ids() -> PackedStringArray:
	return _fresh_ids.duplicate()


func _apply_fresh() -> void:
	for t: BlockView.Part in tiles:
		var on: bool = _fresh_ids.has(String(t.block_id))
		var star: Node = t.get_node_or_null(^"NewStar")
		if on and star == null:
			t.add_child(NewStar.new())
		elif not on and star != null:
			t.remove_child(star)
			star.queue_free()
		t.tooltip_text = _tip_of(t, on)


## 툴팁 글: 못 쓰는 까닭 또는 한 줄 설명(키 — 자동 번역). 새 블록이면 앞에 "새것"(지금 언어의 글 — 언어가 바뀌면 다시)
func _tip_of(t: BlockView.Part, fresh: bool) -> String:
	var key: String = String(t.get_meta(&"tip", ""))
	return "%s · %s" % [tr(NEW_KEY), tr(key)] if fresh and not key.is_empty() else key


## "새것" 별: 왼쪽 위 모서리(아이콘 돌의 빈 귀퉁이)에 걸친 노란 별 + 잉크 테두리 — 어느 타일 색에서도 갈리고 이름 칸에 닿지 않는다
class NewStar:
	extends Control
	const R: float = 11.0

	func _init() -> void:
		name = "NewStar"
		set_meta(&"overlay", true)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		position = Vector2(1.0, 0.0)
		size = Vector2(2.0 * R + 2.0, 2.0 * R + 2.0)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_THEME_CHANGED:
			queue_redraw()

	func _draw() -> void:
		BlockView.draw_star(self, size * 0.5 + Vector2(0.0, 1.0), R, BlockView.pal(self, &"brand_yellow"), BlockView.pal(self, &"ink"))


func _group_head(key: String, icon: String) -> Control:
	var h := HBoxContainer.new()
	h.name = "Group_" + key.get_slice(".", key.get_slice_count(".") - 1)
	h.custom_minimum_size = Vector2(0.0, 32.0)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override(&"separation", 6)
	if not icon.is_empty():
		h.add_child(BlockView.icon_stone(icon, 20.0))
	var l: BlockView.FitLabel = BlockView.fit_label(key, &"CaptionLabel", 0, 2)
	l.name = "Name"
	h.add_child(l)
	return h


func _tile(it: PaletteItem, registry: BlockRegistry, program: ProgramModel) -> BlockView.Part:
	var def: BlockDefinition = registry.get_block(it.block_id) if registry != null else null
	var cs: Array[Color] = BlockView.colors_of(def)
	var t := BlockView.Part.new(&"palette", &"tile")
	t.name = "Tile_" + String(it.block_id) + ("_" + str(it.preset_params.get("function_id", "")) if it.is_dynamic else "")
	t.block_id = it.block_id
	t.payload = it
	t.fill = cs[0]
	t.side = cs[1]
	t.handler = handler
	t.min_size = Vector2(176.0 if _m.compact else 248.0, 64.0)
	t.set_pad(8.0 if _m.compact else 10.0, 5.0, 8.0 if _m.compact else 10.0, 11.0)
	if patterns and def != null:                     # (P6-ED CR-AX-3) 무늬 띠 자리만큼 왼쪽 여백을 늘린다(띠 = 왼쪽 4 px 안쪽)
		t.pattern = BlockStyles.style_name(def.category, def.block_type)
		t.pad_l += ColorPatterns.BAND_WIDTH + 4.0
	t.gap = 6.0 if _m.compact else 8.0
	t.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var label_key: String = def.name_key if def != null else String(it.block_id)
	var icon: String = def.icon if def != null else ""
	if it.block_id == &"function_call" and it.is_dynamic:
		label_key = BlockView.function_label(program, str(it.preset_params.get("function_id", "")))
		icon = BlockView.preset_icon(label_key)
	var stone: BlockView.Part = BlockView.icon_stone(icon, 24.0 if _m.compact else _m.icon * 0.8)
	var left: Control = stone
	if _m.compact and it.remaining >= 0:
		left = VBoxContainer.new()
		left.name = "IconColumn"
		left.mouse_filter = Control.MOUSE_FILTER_IGNORE
		left.add_theme_constant_override(&"separation", 0)
		left.add_child(stone)
	t.add_child(left)
	# 이름 = 맞춤 라벨(§9.1 — 1줄 85 %까지, 안 되면 띄어쓰기에서 2줄, 말줄임 없음 — 타일이 팔레트보다 넓어지지 않게)
	var name_l: BlockView.FitLabel = BlockView.fit_label(label_key, &"MessageLabel", _m.font - (2 if _m.compact else 0), 2)
	name_l.name = "Name"
	name_l.set_ink(cs[2], true)                     # (P6-ED CR-AX-4) 블록 윗면 위 글 — 고대비 = 흰 이름판 위 검정
	t.add_child(name_l)
	if it.remaining >= 0:
		var count: Label = BlockView.plain_label("×%d" % it.remaining, cs[2], UiTokens.FONT_CAPTION, true)
		count.name = "Remaining"
		(left if _m.compact else t).add_child(count)
		count.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if not it.enabled:
		var lock: BlockView.Part = BlockView.icon_stone(BlockView.ICON_DIR + "lock.svg", LOCK_PX if _m.compact else 20.0)
		lock.name = "Lock"
		if _m.compact:
			lock.set_meta(&"overlay", true)              # 줄에 넣지 않고 그림의 오른쪽 위 귀퉁이에(왼쪽 위 = "새것" 별 · 아래 = ×n)
			lock.style = &"chip"                           # 테두리 있는 동그라미 — 그림 돌(흰 원)과 갈리게
			lock.use_tokens(&"paper", &"ink_soft")
			stone.add_child(lock)
			lock.size = lock.get_combined_minimum_size()
			lock.position = Vector2(stone.min_size.x - lock.size.x + LOCK_OUT, -LOCK_OUT)
		else:
			t.add_child(lock)
		t.set_meta(&"tip", it.disabled_reason_key if not it.disabled_reason_key.is_empty() else "core.ui.palette.limit_reached")
	elif def != null:
		t.set_meta(&"tip", def.description_key)
	t.tooltip_text = _tip_of(t, false)
	tiles.append(t)
	return t


## 실행 중 60 % 흐림(§6.6) · 한도 도달 70 % 흐림(§5.8)
func set_dimmed(on: bool) -> void:
	_dimmed = on
	for t: BlockView.Part in tiles:
		var it: PaletteItem = t.payload as PaletteItem
		var dim: bool = on or (it != null and not it.enabled)
		if dim != t.dim:                         # 바뀐 타일만 다시 그린다(P3-J2 — 실행 중 상태가 바뀔 때마다 불린다)
			t.dim = dim
			t.queue_redraw()


func find_tile(block_id: StringName, function_id: String = "") -> BlockView.Part:
	for t: BlockView.Part in tiles:
		var it: PaletteItem = t.payload as PaletteItem
		if it != null and it.block_id == block_id and (function_id.is_empty() or str(it.preset_params.get("function_id", "")) == function_id):
			return t
	return null


## 키보드(§5.11): ↑↓ = 고르기, 보이게 스크롤. (Core 0.2.2 — RB-01) **꺼진 타일도 고른다** — Enter = 이유 말풍선(마우스 누름과 같음 — 전에는 건너뛰어
## 「변수 만들기」 전 변수 타일의 "먼저 변수를 만들어 봐"를 키보드로는 볼 수 없었다)
func move_keyboard(dir: int) -> void:
	if tiles.is_empty():
		return
	var i: int = clampi(keyboard_index + dir, 0, tiles.size() - 1) if keyboard_index >= 0 else 0
	keyboard_index = i
	_refresh_keyboard()
	_scroll.ensure_control_visible(tiles[i])


func keyboard_tile() -> BlockView.Part:
	return tiles[keyboard_index] if keyboard_index >= 0 and keyboard_index < tiles.size() else null


func _refresh_keyboard() -> void:
	for i: int in range(tiles.size()):
		tiles[i].selected = i == keyboard_index and has_focus()
		tiles[i].queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_FOCUS_ENTER:
		if keyboard_index < 0 and not tiles.is_empty():
			keyboard_index = 0
		_refresh_keyboard()
		queue_redraw()
	elif what == NOTIFICATION_FOCUS_EXIT:
		_refresh_keyboard()
		queue_redraw()
	elif what == NOTIFICATION_TRANSLATION_CHANGED and not _fresh_ids.is_empty():
		_apply_fresh()


func scroll_rect() -> Rect2:
	return Rect2(_scroll.position + _scroll.get_parent_control().position, _scroll.size)


func _draw() -> void:
	var hc: bool = BlockView.is_high_contrast(self)              # (P6-ED CR-AX-4) 색 묶음 — 고대비 = 둘레 3 px 검정
	draw_style_box(BlockView.box(BlockView.pal(self, &"paper_warm"), BlockView.pal(self, &"border"), 24.0, 0.0, float(UiTokens.HC_BORDER) if hc else 2.0),
			Rect2(Vector2.ZERO, size))
	if has_focus():
		BlockView.outline(self, Rect2(Vector2.ZERO, size).grow(-2.0), BlockView.pal(self, &"ink"), 3.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventKey and key_handler.is_valid() and bool(key_handler.call(event)):
		accept_event()

