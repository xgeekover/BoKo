class_name NewBlockCard
extends Control
## 새 블록 카드 `new_block_card`(UI_UX_SPEC §2.1 #16 · §5.9 · WF-08 §4 — 퍼즐 위 모달, 720×480). 구현 P4-R(단계 3).
## 화면 계약: setup(services, args)(ARCHITECTURE §4.3). args = {block_id, stage_id}(Queen D-075 CR-S5) — P4-R이 더한 선택 `block_ids`(Array —
##   한 스테이지에 새 블록이 둘 이상이면 카드 하나에 함께, 예 W1 s02 왼쪽·오른쪽 돌기). 퍼즐 화면이 직접 자식으로 띄운다(코치 마크와 같은 까닭 —
##   UIManager 모달로 열면 close_modal(&"new_block_card")로 닫는다).
## 문장(Queen D-074 Q-P4-17 · DATA_MODEL §3.2): 스테이지 맥락 선택 키 `<module>.stage.<local>.new_block`(stage_id = "<module>.<local>")가 있으면 그것 한 줄,
##   없으면 블록마다 Core `description_key`. 블록 그림 = 편집기와 같은 BlockView(실물 1.5배 — 누를 수 없음) + 이름.
## 닫기 = [알았어! ✓](주 행동) · Esc · 바깥 누름 없음(모달) → 블록마다 ProgressionService.mark_seen(&"block", id)(저장 ui_state.seen_blocks — 한 번만) →
##   closed(block_ids). 보코가 그 동작을 하는 반복 그림·팔레트로 날아가기·"NEW" 리본은 P6 연출 다듬기(메모 N-R — Q-P4-5 "P6 = 연출 다듬기").
## **(P6-ED N-ED-07 · 1b)** 블록마다 **그림 자리**(`Demo` — 블록 그림 아래): P6-AR `NewBlockArt`(presentation/procedural/new_block_art.gd — 보코가 그
##   블록 동작을 되풀이하는 2D 장면 + 범주 칩 + 오른쪽 위 리본). 카드가 setup(block_id, 색 이름) · 리본 글 = tr(core.editor.new_block.ribbon — 팔레트
##   타일 툴팁과 같은 키, 언어가 바뀌면 다시) · 움직임 줄이기면 set_reduce_motion(true)(멈춘 한 장). 칸 크기 = DEMO_SIZE(240×160 — 그림은 AR
##   fit_transform으로 같은 비율로 줄여 가운데), 블록이 둘 이상이면 DEMO_SIZE_MANY(몸통 넘김을 줄이려고). 제공자 파일 없이 카드가 직접 만든다(어댑터 = 카드 쪽).
##   시험·진단은 `demo_provider`(Callable — 그림 대신, null이면 자리 숨김)를 쓴다.
##   날아가기·팔레트의 "새것" 별은 닫은 뒤 편집기 몫(BlockEditor.welcome_blocks — preview_rects()가 출발 자리 · 별은 세션 동안만 — Queen Q-ED-2).
## **(P4-FP N-FP07)** 처음 보는 블록이 여럿이면(예: 견본 engine_lab s01 = 여섯, 새 저장) 블록 그림을 줄 흐름(HFlow)으로 놓고 몸통(블록·문장)만 세로로
##   넘겨 보게 해 「알았어!」가 늘 화면 안에 있다(보상 화면 N-R09·미션 패널과 같은 꼴 — 예전엔 Compact에서 「알았어!」가 y 983으로 화면 밖).
## **(D-193 검토)** 블록이 둘 · 셋이어도 넘기지 않고 다 보이게 짜임을 고른다(_arrange): 블록마다 그림을 옆 · 아래 가운데 낮은 쪽에, 그래도 넘치면 블록을 1.5 → 1.25 → 1배로.
##   출시 스테이지의 새 블록 묶음은 모두 한 화면에 든다(전에는 둘째 블록이 「알았어!」 위에서 잘렸다).

signal closed(block_ids: PackedStringArray)

const CARD_SIZE := Vector2(864.0, 440.0)     # (그림 다듬기) 720 → 864: 블록 하나면 블록과 보코 그림이 나란히 선다
const OK_SIZE := Vector2(280.0, 88.0)
const BLOCK_SCALES: Array[float] = [1.5, 1.25, 1.0]     # 앞에서부터 — 몸통에 다 들어가는 첫 배율
const ICON_EDITOR: String = "res://assets/ui/icons/editor/"
## (P6-ED 1b) 그림 꼬리표 글 키(팔레트 타일 툴팁과 같은 키 — ko "새것" · en "NEW")
const RIBBON_KEY: String = "core.editor.new_block.ribbon"
## (P6-ED 1b) 그림 칸 크기 — 블록 하나 = 240×160(0.75배), 둘 이상 = 192×120(0.6배 — 두 그림이 한 줄에). 그림은 칸에 맞춰 그린다(NewBlockArt.fit_transform)
const DEMO_SIZE := Vector2(240.0, 160.0)
const DEMO_SIZE_MANY := Vector2(192.0, 120.0)

## (시험·진단) 그림 대신 부를 Callable(block_id: StringName, reduce_motion: bool) -> Control(null = 그림 없음). 비어 있으면 NewBlockArt
static var demo_provider: Callable = Callable()

var _services: AppServices = null
var _ui: UIManager = null
var _stage_id: StringName = &""
var _block_ids: PackedStringArray = PackedStringArray()
var _sentence_keys: PackedStringArray = PackedStringArray()
var _ok: Button = null
var _closed: bool = false
var _card: PanelContainer = null
var _head: Control = null
var _body: ScrollContainer = null
var _reduce_motion: bool = false
var _demo_slots: Array[Control] = []
var _arts: Array[NewBlockArt] = []      # (1b) 카드에 붙인 AR 그림(리본 글을 언어가 바뀌면 다시 넣는다)
var _previews: Dictionary = {}        # block_id → 블록 그림 자리(Preview — 날아가기 출발)
var _pairs: Array[BoxContainer] = []    # 블록마다 [블록 | 보코 그림](차례 = block_ids)
var _scale: float = BLOCK_SCALES[0]
var _blocks: HFlowContainer = null


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_stage_id = StringName(String(args.get("stage_id", "")))
	if services != null and services.settings != null:
		_reduce_motion = bool(services.settings.get_settings().get_value("accessibility", "reduce_motion"))
	var ids: Variant = args.get("block_ids", null)
	if ids is Array or ids is PackedStringArray:
		for id: Variant in ids:
			_block_ids.append(String(id))
	elif String(args.get("block_id", "")) != "":
		_block_ids.append(String(args.get("block_id", "")))
	_build()


func bind_ui(ui: UIManager) -> void:
	_ui = ui


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):
		return
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _ok != null:
		_ok.grab_focus()
	_clamp_body.call_deferred()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_inside_tree():
		_clamp_body.call_deferred()
	elif what == NOTIFICATION_TRANSLATION_CHANGED:
		for a: NewBlockArt in _arts:
			if is_instance_valid(a):
				a.set_ribbon_text(tr(RIBBON_KEY))


## (N-FP07) 몸통 높이 = min(내용, 화면 − 위아래 여백 − 카드 테두리·여백 − 머리 − 「알았어!」 − 줄 사이) — 넘치면 몸통만 넘겨 본다
func _clamp_body() -> void:
	if _body == null or _card == null or not is_inside_tree():
		return
	var content: Control = _body.get_child(0) as Control
	var sb: StyleBox = _card.get_theme_stylebox(&"panel")
	var pad: float = sb.get_minimum_size().y if sb != null else 0.0
	var view: Vector2 = get_viewport_rect().size
	var avail: float = view.y - 2.0 * UiTokens.GAP_L - pad - _head.get_combined_minimum_size().y - OK_SIZE.y - 2.0 * float(UiTokens.GAP_M)
	_fit_sentences()
	_arrange(avail)
	_body.custom_minimum_size.y = maxf(0.0, minf(content.get_combined_minimum_size().y, avail))


## 문장 칸 = 글 너비만큼(카드 폭까지 — 넘으면 줄바꿈). 칸이 카드 폭을 다 차지하면 업적 알림이 그 빈 곳까지 피하느라 블록 그림 위로 더 자주 온다(CalmPlace)
func _fit_sentences() -> void:
	for n: Node in _body.find_children("Sentence", "Label", true, false):
		var l: Label = n as Label
		var w: float = minf(_content_width(), ceilf(AutoFit.text_width(l, AutoFit.shown_text(l), l.get_theme_font_size(&"font_size"))) + 2.0)
		if absf(l.custom_minimum_size.x - w) >= 0.5:
			l.custom_minimum_size.x = w


## 블록과 그림의 짜임: 배율마다(큰 것부터) 나란히 · 위아래를 재어 몸통 높이 avail에 드는 첫 짜임. 다 안 들면 가장 작은 배율의 낮은 쪽(그때만 넘긴다)
func _arrange(avail: float) -> void:
	if _pairs.is_empty():
		return
	var rest: float = _body.get_child(0).get_combined_minimum_size().y - _blocks.get_combined_minimum_size().y      # 묶음 아래의 문장
	for k: float in BLOCK_SCALES:
		var side: float = _flow_height(k, false)
		var stack: float = _flow_height(k, true)
		if minf(side, stack) + rest <= avail or k == BLOCK_SCALES[BLOCK_SCALES.size() - 1]:
			_set_look(k, stack < side)
			return


## 배율 k에서 블록 묶음이 줄 흐름으로 놓일 때의 높이. 나란히가 카드보다 넓은 블록은 위아래로 센다
func _flow_height(k: float, stacked: bool) -> float:
	var room: float = _content_width()
	var gap_x: float = float(_blocks.get_theme_constant(&"h_separation"))
	var gap_y: float = float(_blocks.get_theme_constant(&"v_separation"))
	var x: float = 0.0
	var row: float = 0.0
	var total: float = 0.0
	for i: int in range(_pairs.size()):
		var s: Vector2 = _pair_size(i, k, stacked or not _fits_beside(i, k))
		var desc: Control = _pairs[i].get_parent().get_node_or_null(^"Sentence") as Control
		if desc != null:
			s = Vector2(room, s.y + float(UiTokens.GAP_S) + desc.get_combined_minimum_size().y)
		if x > 0.0 and x + gap_x + s.x > room:
			total += row + gap_y
			x = 0.0
			row = 0.0
		x += s.x + (gap_x if x > 0.0 else 0.0)
		row = maxf(row, s.y)
	return total + row


func _pair_size(i: int, k: float, stacked: bool) -> Vector2:
	var v: Vector2 = _view_size(i) * k
	var art: Vector2 = _demo_slots[i].get_combined_minimum_size() if _demo_slots[i].visible else Vector2.ZERO
	var gap: float = float(_pairs[i].get_theme_constant(&"separation")) if art != Vector2.ZERO else 0.0
	return Vector2(maxf(v.x, art.x), v.y + gap + art.y) if stacked else Vector2(v.x + gap + art.x, maxf(v.y, art.y))


func _fits_beside(i: int, k: float) -> bool:
	return _pair_size(i, k, false).x <= _content_width()


func _view_size(i: int) -> Vector2:
	var holder: Control = _previews.get(_block_ids[i], null) as Control
	return (holder.get_child(0) as Control).get_combined_minimum_size() if holder != null else Vector2.ZERO


func _content_width() -> float:
	return CARD_SIZE.x - 2.0 * float(UiTokens.GAP_XL)


func _set_look(k: float, stacked: bool) -> void:
	_scale = k
	for i: int in range(_pairs.size()):
		var down: bool = stacked or not _fits_beside(i, k)
		if _pairs[i].vertical != down:
			_pairs[i].vertical = down
		var holder: Control = _previews.get(_block_ids[i], null) as Control
		if holder == null:
			continue
		var v: Control = holder.get_child(0) as Control
		if v.scale.x != k:
			v.scale = Vector2(k, k)
		var want: Vector2 = v.get_combined_minimum_size() * k
		if not holder.custom_minimum_size.is_equal_approx(want):
			holder.custom_minimum_size = want


## 지금 블록 그림 배율(시험·진단)
func block_scale() -> float:
	return _scale


func handle_back() -> bool:
	close()
	return true


func block_ids() -> PackedStringArray:
	return _block_ids


## 보인 문장 키(시험·진단 — 스테이지 키 하나 또는 블록마다 description_key)
func sentence_keys() -> PackedStringArray:
	return _sentence_keys


func ok_button() -> Button:
	return _ok


## (P6-ED) 블록마다 그림 자리(차례 = block_ids — 그림이 없으면 숨은 빈 자리)
func demo_slots() -> Array[Control]:
	return _demo_slots.duplicate()


## (P6-ED) 블록 그림 자리의 화면 사각형(block_id → Rect2 — 닫을 때 날아가기 출발). 트리 밖이면 빈 사전
func preview_rects() -> Dictionary:
	var out: Dictionary = {}
	for id: String in _previews.keys():
		var c: Control = _previews[id] as Control
		if is_instance_valid(c) and c.is_inside_tree():
			out[id] = c.get_global_rect()
	return out


## (P6-ED N-ED-07 · 1b) 새 블록 그림 — 시험 Callable이 있으면 그것, 없으면 AR NewBlockArt(setup(block_id, 색 이름) · 움직임 줄이기). 리본 글은 카드가 넣는다
static func demo_for(block_id: StringName, reduce_motion: bool, style_name: StringName = &"") -> Control:
	if demo_provider.is_valid():
		return demo_provider.call(block_id, reduce_motion) as Control
	var art := NewBlockArt.new()
	art.name = "NewBlockArt"
	art.set_reduce_motion(reduce_motion)
	art.setup(block_id, style_name)
	return art


## (1b) 카드에 붙은 AR 그림들(차례 = block_ids — 시험 Callable을 쓰면 빈 목록)
func arts() -> Array[NewBlockArt]:
	return _arts.duplicate()


## 스테이지 맥락 키 `<module>.stage.<local>.new_block`(stage_id가 "<module>.<local>" 꼴이 아니면 "")
static func stage_sentence_key(stage_id: StringName) -> String:
	var s: String = String(stage_id)
	var dot: int = s.find(".")
	if dot <= 0 or dot >= s.length() - 1:
		return ""
	return "%s.stage.%s.new_block" % [s.substr(0, dot), s.substr(dot + 1)]


## 키가 지금 언어(없으면 en·ko)에 있는가
static func key_known(services: AppServices, key: String) -> bool:
	if key.is_empty() or services == null or services.localization == null:
		return false
	var loc: LocalizationManager = services.localization
	for l: String in [loc.get_locale(), "en", "ko"]:
		if loc.has_key(key, l):
			return true
	return false


## 닫기: 본 블록 기록(한 번만) → closed
func close() -> void:
	if _closed:
		return
	_closed = true
	if _services != null and _services.progression != null:
		for id: String in _block_ids:
			_services.progression.mark_seen(&"block", StringName(id))
	closed.emit(_block_ids)
	if _ui != null:
		_ui.close_modal(&"new_block_card")
	elif get_parent() != null:
		queue_free()


func _build() -> void:
	name = "NewBlockCard"
	UiBuild.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(UiBuild.dim())
	var card := PanelContainer.new()
	card.name = "Card"
	card.theme_type_variation = &"ModalPanel"
	card.custom_minimum_size = CARD_SIZE
	_card = card
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	box.name = "Box"
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(box)
	var head: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(_icon(ICON_EDITOR + "sparkle.svg", 40.0))
	var title: Label = UiBuild.label("core.editor.new_block.title", &"TitleLabel")
	title.name = "Title"
	head.add_child(title)
	head.add_child(_icon(ICON_EDITOR + "sparkle.svg", 40.0))
	box.add_child(head)
	_head = head
	var stage_key: String = stage_sentence_key(_stage_id)
	var use_stage: bool = key_known(_services, stage_key)
	_body = ScrollContainer.new()                                  # (N-FP07) 블록·문장 = 몸통(넘치면 세로로 넘김) — 「알았어!」는 늘 보임
	_body.name = "Body"
	_body.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body.focus_mode = Control.FOCUS_NONE
	var content: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	content.name = "Content"
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.custom_minimum_size.x = _content_width()
	var blocks := HFlowContainer.new()                             # 블록 그림 줄 흐름(설명이 붙으면 한 줄에 하나)
	blocks.name = "Blocks"
	_blocks = blocks
	blocks.alignment = FlowContainer.ALIGNMENT_CENTER
	blocks.add_theme_constant_override(&"h_separation", UiTokens.GAP_L)
	blocks.add_theme_constant_override(&"v_separation", UiTokens.GAP_M)
	blocks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for id: String in _block_ids:
		blocks.add_child(_block_row(StringName(id), not use_stage))
	content.add_child(blocks)
	if use_stage:
		content.add_child(_sentence(stage_key))
		_sentence_keys.append(stage_key)
	content.minimum_size_changed.connect(_clamp_body, CONNECT_DEFERRED)   # 언어·글자 크기로 길이가 바뀌면 다시
	_body.add_child(content)
	box.add_child(_body)
	_ok = UiBuild.button("core.editor.new_block.ok", &"PrimaryButton", OK_SIZE)
	_ok.name = "Ok"
	_ok.icon = load(ICON_EDITOR + "check.svg") as Texture2D
	_ok.add_theme_constant_override(&"icon_max_width", 40)
	_ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_ok.pressed.connect(close)
	box.add_child(_ok)
	add_child(UiBuild.centered(card))


## 블록 하나: 편집기와 같은 블록 그림(1.5배, 누를 수 없음) + (스테이지 키가 없으면) 블록 설명 한 줄
func _block_row(block_id: StringName, with_desc: bool) -> Control:
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	col.name = "Block_" + String(block_id)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	var def: BlockDefinition = _services.blocks.get_block(block_id) if _services != null and _services.blocks != null else null
	var view: Control = _block_view(block_id, def)
	# (그림 다듬기) 블록 | 보코 그림. 나란히인가 위아래인가는 _arrange가 고른다(글꼴 · 언어로 블록 폭이 바뀌면 다시)
	var pair := BoxContainer.new()
	pair.name = "Pair"
	pair.alignment = BoxContainer.ALIGNMENT_CENTER
	pair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pair.add_theme_constant_override(&"separation", UiTokens.GAP_L)
	pair.vertical = _block_ids.size() > 1
	_pairs.append(pair)
	if view != null:
		view.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pair.add_child(view)
		_previews[String(block_id)] = view
	pair.add_child(_demo_slot(block_id, def))
	col.add_child(pair)
	if with_desc and def != null and not def.description_key.is_empty():
		col.add_child(_sentence(def.description_key))
		_sentence_keys.append(def.description_key)
	return col


func _block_view(block_id: StringName, def: BlockDefinition) -> Control:
	if def == null:
		return null
	var node := ProgramNode.new()
	node.block_id = block_id
	for ip: BlockDefinition.BlockInputParam in def.inputs:
		if ip.type == &"int" and ip.default_value != null:
			node.params[String(ip.name)] = int(ip.default_value)
	var ctx := BlockView.Ctx.new()
	ctx.registry = _services.blocks
	ctx.m = BlockView.Metrics.of(false)
	ctx.interactive = false
	ctx.patterns = _services.settings != null and bool(_services.settings.get_settings().get_value("accessibility", "color_patterns"))   # (1b CR-AX-3)
	var v: BlockView = BlockView.create(node, ctx)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.scale = Vector2(_scale, _scale)
	var holder := Control.new()                  # 확대한 그림의 자리(컨테이너는 scale을 모른다)
	holder.name = "Preview"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(v)
	var fit := func() -> void: holder.custom_minimum_size = v.get_combined_minimum_size() * _scale   # 테마 글꼴 · 언어가 닿으면 블록이 넓어진다
	fit.call()
	v.minimum_size_changed.connect(fit)
	holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return holder


## (P6-ED N-ED-07 · 1b) 그림 자리 — AR 그림(또는 시험 그림 — 누를 수 없음). 그림이 없으면 숨은 빈 자리. 블록이 여럿이면 칸을 줄인다(DEMO_SIZE_MANY)
func _demo_slot(block_id: StringName, def: BlockDefinition) -> Control:
	var slot := CenterContainer.new()
	slot.name = "Demo"
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var style: StringName = BlockStyles.style_name(def.category, def.block_type) if def != null else &""
	var art: Control = demo_for(block_id, _reduce_motion, style)
	if art != null:
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var nba: NewBlockArt = art as NewBlockArt
		if nba != null:
			nba.set_ribbon_text(tr(RIBBON_KEY))
			_arts.append(nba)
			nba.custom_minimum_size = DEMO_SIZE_MANY if _block_ids.size() > 1 else DEMO_SIZE
		slot.add_child(art)
	slot.visible = art != null
	_demo_slots.append(slot)
	return slot


func _sentence(key: String) -> Label:
	var l: Label = UiBuild.wrap_label(key, &"BodyLabel", CARD_SIZE.x - 2.0 * UiTokens.GAP_XL)
	l.name = "Sentence"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return l


func _icon(path: String, px: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(path) as Texture2D
	t.custom_minimum_size = Vector2(px, px)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t
