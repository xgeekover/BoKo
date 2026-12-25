class_name GhostStrip
extends VBoxContainer
## 힌트 3단계 "따라 넣기" 띠(P5-E2 — UI_UX_SPEC §6.10 "2·3단계 보조 표시 계약" · ARCHITECTURE §7.2 P5 블록 BlockEditor.show_ghosts).
## 프로그램 영역 위쪽(머리줄·변수 띠 아래, 스크롤 내용 위)에 놓여 **아이 블록과 섞이지 않는다**. 유령 = 기준 해답 `main`의 앞 n개 블록(전위 순서 —
## DATA_MODEL §5.6 블록 수 집계 단위: 감싸는 블록 1개 + 안쪽은 다음 차례, 숫자 칩 value_number는 세지 않음 · 함수 정의 본문은 보이지 않음 —
## prefix_of). 모습 = 그 블록의 머리 한 줄(해답의 파라미터 값 그대로, ◇·몸통은 비움 — BlockView.create의 머리만), 40 % 투명 · 점선 테두리,
## 안쪽 블록은 한 단계 들여쓰기. **누를 수 있는 것은 차례인 유령 하나**(맨 앞부터 — 나머지는 더 흐리게 잠김), 넣은 유령은 ✓로 흐리게 남는다.
## 누름·Enter·Space = ghost_pressed(차례 번호) — 넣기(탭 추가와 같은 Insert 1회)는 BlockEditor가 한다(이 띠는 모델을 모른다).
## 키보드: 띠 = Tab 정지점 하나(focus_mode ALL — 화면 루트 Tab 사슬이 팔레트 다음에 둔다). 높이 = 유령 MAX_ROWS줄까지(넘치면 띠 안에서 세로로
## 넘기고 차례인 유령을 보이게) — 프로그램 영역(Compact 424 × 약 536)을 다 먹지 않게.
## (0.5.0 검토) 너비 = 띠가 놓인 자리를 넘지 않는다: 긴 머리(영어 "Set variable · Steps · ?")가 프로그램 영역을 통째로 넓혀 접기 · ⋯ · ▶ 단추와 테두리가 잘려 나갔다. 좁은 화면의 유령은
##   빈 칸("?")을 짧게 그리고, 그래도 길면 머리를 통째로 조금 줄여 그린다(칸 하나가 누를 곳이라 누르는 자리는 그대로). 넣음 ✓는 자리가 없으면 머리 끝에 겹친다.

signal ghost_pressed(index: int)

const ALPHA_TURN: float = 0.6        # 40 % 투명(§6.10)
const ALPHA_WAIT: float = 0.3        # 차례가 아닌 유령 — 흐리게 잠김
const ALPHA_DONE: float = 0.3        # 넣은 유령 — ✓로 흐리게
const MAX_ROWS: int = 2
const SOCKET_W: float = 56.0         # (0.5.0) 좁은 화면 유령의 빈 칸 너비("?" 하나)
const ICON_DIR: String = "res://assets/ui/icons/editor/"
const TITLE_KEY: String = "core.editor.ghost.title"
const TIP_KEY: String = "core.editor.ghost.tip"

var _title_row: HBoxContainer = null
var _scroll: ScrollContainer = null
var _list: VBoxContainer = null
var _slots: Array[Slot] = []
var _turn: int = -1
var _m: BlockView.Metrics = BlockView.Metrics.of(false)


## 유령 한 칸(머리 한 줄 + 들여쓰기 + ✓) — 점선 테두리는 이 칸이 그린다
class Slot:
	extends Container
	var index: int = 0
	var depth: int = 0
	var indent: float = 0.0
	var state: StringName = &"wait"          # turn · wait · done
	var head: Control = null
	var check: Control = null
	var strip: GhostStrip = null
	var _pressing: bool = false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_NONE         # 키보드는 띠 하나가 받는다(Tab 정지점 하나)

	## 가로는 바라지 않는다 — 머리가 길어도 띠(와 프로그램 영역)를 넓히지 않고 받은 폭에 맞춘다
	func _get_minimum_size() -> Vector2:
		var hs: Vector2 = head.get_combined_minimum_size() if head != null else Vector2.ZERO
		return Vector2(indent + 64.0, hs.y + 8.0)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_SORT_CHILDREN and head != null:
			var hs: Vector2 = head.get_combined_minimum_size()
			var k: float = clampf((size.x - indent - 8.0) / maxf(1.0, hs.x), 0.1, 1.0)
			fit_child_in_rect(head, Rect2(Vector2(indent + 4.0, 4.0 + hs.y * (1.0 - k) * 0.5), hs))
			head.scale = Vector2(k, k)                    # fit_child_in_rect가 1로 되돌린 뒤에
			if check != null:
				var cs: Vector2 = check.get_combined_minimum_size()
				fit_child_in_rect(check, Rect2(Vector2(minf(indent + 4.0 + hs.x * k + 8.0, size.x - 4.0 - cs.x), 4.0 + (hs.y - cs.y) * 0.5), cs))
			queue_redraw()

	## 머리가 그려지는 사각형(점선 테두리·시험)
	func head_rect() -> Rect2:
		return Rect2(head.position, head.size * head.scale) if head != null else Rect2()

	func _draw() -> void:
		var r: Rect2 = head_rect().grow(2.0)
		var edge: Color = BlockView.pal(self, &"brand_blue") if state == &"turn" else BlockView.pal(self, &"ink_soft")   # (P6-ED CR-AX-4) 색 묶음
		BlockView.draw_dashed_rect(self, r, Color(0, 0, 0, 0), edge, 14.0, 3.0 if state == &"turn" else 2.0)

	func _gui_input(event: InputEvent) -> void:
		if not (event is InputEventMouseButton) or (event as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
			return
		var mb := event as InputEventMouseButton
		accept_event()
		if mb.pressed:
			_pressing = true
			return
		var inside: bool = Rect2(Vector2.ZERO, size).has_point(mb.position)
		if _pressing and inside and state == &"turn" and strip != null:
			strip.press(index)
		_pressing = false


func _init() -> void:
	name = "GhostStrip"
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override(&"separation", 6)
	visible = false
	_title_row = HBoxContainer.new()
	_title_row.name = "TitleRow"
	_title_row.add_theme_constant_override(&"separation", 8)
	_title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_title_row)
	_title_row.add_child(BlockView.icon_stone(ICON_DIR + "here.svg", 24.0))
	var t: BlockView.FitLabel = BlockView.fit_label(TITLE_KEY, &"CaptionLabel")
	t.name = "Title"
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_row.add_child(t)
	_scroll = ScrollContainer.new()
	_scroll.name = "Scroll"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.focus_mode = Control.FOCUS_NONE
	_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	_scroll.clip_contents = true
	add_child(_scroll)
	_list = VBoxContainer.new()
	_list.name = "Ghosts"
	_list.add_theme_constant_override(&"separation", 12)          # 누를 것 사이 ≥ 12(UX-R06)
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_list)


## 유령 목록 → 칸을 다시 만든다(빈 목록 = 띠 숨김). ghosts = [{block_id, params, depth}], ctx = 모양 문맥(registry·program·palette·m — 입력 없음)
func build(ghosts: Array[Dictionary], ctx: BlockView.Ctx) -> void:
	for s: Slot in _slots:
		if is_instance_valid(s):
			_list.remove_child(s)
			s.queue_free()
	_slots.clear()
	_turn = -1
	if ctx != null and ctx.m != null:
		_m = ctx.m
	for i: int in range(ghosts.size()):
		var g: Dictionary = ghosts[i]
		var s := Slot.new()
		s.name = "Ghost_%d" % i
		s.index = i
		s.depth = maxi(0, int(g.get("depth", 0)))
		s.indent = float(s.depth) * _m.indent
		s.strip = self
		s.head = ghost_head(g, ctx)
		s.add_child(s.head)
		var ck: Control = BlockView.icon_stone(ICON_DIR + "check.svg", 24.0)
		ck.name = "Done"
		ck.visible = false
		s.check = ck
		s.add_child(ck)
		_list.add_child(s)
		_slots.append(s)
	visible = not _slots.is_empty()
	var done: Array[bool] = []
	done.resize(_slots.size())
	done.fill(false)
	set_done(done)


## 넣은 유령 표시(done[i] = 넣었나) → 차례 = 처음 넣지 않은 유령(없으면 −1)
func set_done(done: Array[bool]) -> void:
	_turn = -1
	for i: int in range(_slots.size()):
		var is_done: bool = i < done.size() and done[i]
		if not is_done and _turn < 0:
			_turn = i
		var st: StringName = &"done" if is_done else (&"turn" if i == _turn else &"wait")
		var s: Slot = _slots[i]
		s.state = st
		s.check.visible = is_done
		s.modulate = Color(1, 1, 1, ALPHA_TURN if st == &"turn" else (ALPHA_DONE if is_done else ALPHA_WAIT))
		s.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if st == &"turn" else Control.CURSOR_ARROW
		s.mouse_filter = Control.MOUSE_FILTER_STOP if st == &"turn" else Control.MOUSE_FILTER_IGNORE   # 누를 것 = 차례 하나뿐(잠긴 유령은 누름 대상이 아니다)
		s.tooltip_text = TIP_KEY if st == &"turn" else ""
		s.update_minimum_size()
		s.queue_sort()
		s.queue_redraw()
	_fit_height()
	if _turn >= 0:
		_reveal_turn.call_deferred()


## 차례인 유령 번호(−1 = 모두 넣음·띠 없음)
func turn() -> int:
	return _turn


func slot_count() -> int:
	return _slots.size()


## i번째 유령 칸(시험·코치 마크 — 없으면 null)
func slot(i: int) -> Control:
	return _slots[i] if i >= 0 and i < _slots.size() else null


## i번째 유령 칸의 상태(&"turn" · &"wait" · &"done" — 그려지는 값)
func slot_state(i: int) -> StringName:
	return _slots[i].state if i >= 0 and i < _slots.size() else &""


## 유령을 누름(차례인 것만 — 나머지는 잠김). 신호는 다음 틀에(누른 칸이 입력 처리 중에 다시 만들어지지 않게)
func press(index: int) -> void:
	if index < 0 or index != _turn:
		return
	ghost_pressed.emit.call_deferred(index)


## 띠 높이 = 유령 MAX_ROWS줄까지(넘치면 띠 안에서 넘긴다)
func _fit_height() -> void:
	var rows: int = mini(_slots.size(), MAX_ROWS)
	var h: float = 0.0
	for i: int in range(rows):
		h += _slots[i].get_combined_minimum_size().y
	h += float(maxi(0, rows - 1)) * float(_list.get_theme_constant(&"separation"))
	_scroll.custom_minimum_size = Vector2(0.0, h)


func _reveal_turn() -> void:
	if _turn >= 0 and _turn < _slots.size() and is_instance_valid(_slots[_turn]) and _slots[_turn].is_inside_tree():
		_scroll.ensure_control_visible(_slots[_turn])


func _gui_input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo \
			and (event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"ui_select")):
		accept_event()
		press(_turn)


func _notification(what: int) -> void:
	if what == NOTIFICATION_FOCUS_ENTER or what == NOTIFICATION_FOCUS_EXIT:
		queue_redraw()


func _draw() -> void:
	if has_focus():
		BlockView.outline(self, Rect2(Vector2.ZERO, size).grow(2.0), BlockView.pal(self, &"ink"), 3.0)


## 유령 하나의 모습 = 그 블록의 머리 한 줄(BlockView.create — 입력 없는 문맥 · 해답의 리터럴 파라미터, ◇·몸통은 비움). 몸통·꼬리는 버린다
static func ghost_head(g: Dictionary, ctx: BlockView.Ctx) -> Control:
	var n := ProgramNode.new()
	n.block_id = StringName(String(g.get("block_id", "")))
	var params: Variant = g.get("params", {})
	if params is Dictionary:
		for k: Variant in (params as Dictionary).keys():
			n.params[String(k)] = (params as Dictionary)[k]
	var gctx := BlockView.Ctx.new()
	gctx.registry = ctx.registry if ctx != null else null
	gctx.program = ctx.program if ctx != null else null
	gctx.palette = ctx.palette if ctx != null else null
	gctx.m = ctx.m if ctx != null and ctx.m != null else BlockView.Metrics.of(false)
	if gctx.m.compact:
		gctx.m = BlockView.Metrics.of(true)              # 사본 — 아이 블록의 치수는 그대로
		gctx.m.socket_round_w = SOCKET_W
		gctx.m.socket_hex_w = SOCKET_W + 16.0
	gctx.interactive = false
	var v: BlockView = BlockView.create(n, gctx)
	var head: BlockView.Part = v.head
	v.remove_child(head)
	_drop_block_refs(head)
	v.free()
	head.name = "Head"
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return head


static func _drop_block_refs(c: Node) -> void:
	if c is BlockView.Part:
		(c as BlockView.Part).block = null
	for k: Node in c.get_children():
		_drop_block_refs(k)


## 기준 해답 main의 앞 n개 블록(전위 순서 — ProgramModel 앞순서와 같은 자식 차례: 파라미터 식(이름 순) → 식 슬롯 → 문장 슬롯 · DATA_MODEL §5.6 단위:
## counts_as_block인 블록만 센다 — value_number는 세지 않고 그 값을 부모의 리터럴 파라미터로 보인다) → [{block_id, params(리터럴만), depth}].
## depth = 감싸는 블록 안 깊이(main = 0, 식 블록 = 그 블록 + 1). n ≤ 0이면 빈 목록.
## (Core 0.2.1 — CD-2) 식 블록 유령에는 into = {ghost: 부모 유령 번호, slot: "input:<이름>"(숫자 칩 자리) | 식 칸 이름}을 더한다 — 누르면 편집기가
## 커서를 그 자리로 옮기고 탭 추가(아이가 칩·칸을 고르고 값 블록을 누르는 것과 같은 길). 문장 블록 유령에는 없다
static func prefix_of(main: Array, n: int, registry: BlockRegistry) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if n <= 0:
		return out
	for node: Variant in main:
		_walk(node, 0, n, registry, out)
		if out.size() >= n:
			break
	return out


static func _walk(node: Variant, depth: int, n: int, registry: BlockRegistry, out: Array[Dictionary], into: Dictionary = {}) -> void:
	if out.size() >= n or typeof(node) != TYPE_DICTIONARY:
		return
	var d: Dictionary = node
	var bid: String = String(d.get("block_id", ""))
	if bid.is_empty():
		return
	var counts: bool = registry.counts_as_block(StringName(bid)) if registry != null else bid != "value_number"
	if not counts:
		return
	var g: Dictionary = {"block_id": bid, "params": literal_params(d), "depth": depth}
	if not into.is_empty():
		g["into"] = into.duplicate()
	out.append(g)
	var me: int = out.size() - 1
	var params: Variant = d.get("params", {})
	if params is Dictionary:
		var keys: Array = (params as Dictionary).keys()
		keys.sort()
		for k: Variant in keys:
			if typeof((params as Dictionary)[k]) == TYPE_DICTIONARY:
				_walk((params as Dictionary)[k], depth + 1, n, registry, out, {"ghost": me, "slot": "input:" + String(k)})
	for s: String in ProgramNode.EXPR_SLOTS:
		if typeof(d.get(s, null)) == TYPE_DICTIONARY:
			_walk(d[s], depth + 1, n, registry, out, {"ghost": me, "slot": s})
	for s: String in ProgramNode.LIST_SLOTS:
		var lv: Variant = d.get(s, null)
		if lv is Array:
			for c: Variant in (lv as Array):
				_walk(c, depth + 1, n, registry, out)


## 노드의 리터럴 파라미터(정수·참거짓·글) + 숫자 칩 식(value_number)은 그 값으로. 다른 식은 뺀다(◇ 칸 — 그 식 블록은 다음 유령)
static func literal_params(d: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var params: Variant = d.get("params", {})
	if not (params is Dictionary):
		return out
	for k: Variant in (params as Dictionary).keys():
		var v: Variant = (params as Dictionary)[k]
		match typeof(v):
			TYPE_INT, TYPE_BOOL, TYPE_STRING, TYPE_STRING_NAME:
				out[String(k)] = v
			TYPE_FLOAT:
				out[String(k)] = int(v) if is_equal_approx(float(v), roundf(float(v))) else v
			TYPE_DICTIONARY:
				var e: Dictionary = v
				if String(e.get("block_id", "")) == "value_number" and e.get("params", null) is Dictionary:
					var nv: Variant = (e["params"] as Dictionary).get("value", null)
					if typeof(nv) == TYPE_INT or typeof(nv) == TYPE_FLOAT:
						out[String(k)] = int(nv)
	return out
