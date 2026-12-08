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

signal closed(block_ids: PackedStringArray)

const CARD_SIZE := Vector2(720.0, 480.0)
const OK_SIZE := Vector2(280.0, 88.0)
const BLOCK_SCALE: float = 1.5
const ICON_EDITOR: String = "res://assets/ui/icons/editor/"

var _services: AppServices = null
var _ui: UIManager = null
var _stage_id: StringName = &""
var _block_ids: PackedStringArray = PackedStringArray()
var _sentence_keys: PackedStringArray = PackedStringArray()
var _ok: Button = null
var _closed: bool = false


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_stage_id = StringName(String(args.get("stage_id", "")))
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
	var stage_key: String = stage_sentence_key(_stage_id)
	var use_stage: bool = key_known(_services, stage_key)
	for id: String in _block_ids:
		box.add_child(_block_row(StringName(id), not use_stage))
	if use_stage:
		box.add_child(_sentence(stage_key))
		_sentence_keys.append(stage_key)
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
	if view != null:
		col.add_child(view)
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
	var v: BlockView = BlockView.create(node, ctx)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.scale = Vector2(BLOCK_SCALE, BLOCK_SCALE)
	var holder := Control.new()                  # 확대한 그림의 자리(컨테이너는 scale을 모른다)
	holder.name = "Preview"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(v)
	holder.custom_minimum_size = v.get_combined_minimum_size() * BLOCK_SCALE
	holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return holder


func _sentence(key: String) -> Label:
	var l: Label = UiBuild.wrap_label(key, &"BodyLabel", CARD_SIZE.x - 2.0 * UiTokens.GAP_XL)
	l.name = "Sentence"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _icon(path: String, px: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(path) as Texture2D
	t.custom_minimum_size = Vector2(px, px)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t
