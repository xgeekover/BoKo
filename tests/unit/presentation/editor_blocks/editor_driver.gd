extends RefCounted
## [테스트 도우미 — class_name 없음, preload로 쓴다] 블록 편집기(BlockEditor)를 띄우고 **마우스·키 입력을 흉내** 낸다.
## 입력 = 실제 GUI 경로: InputEventMouseButton·InputEventMouseMotion·InputEventKey를 `Viewport.push_input(ev, true)`(뷰포트 좌표)로 넣는다 →
## 뷰포트가 누른 컨트롤(마우스 초점)·키 초점으로 보낸다 — 제품과 같은 `_gui_input` 길. 창이 실제 화면보다 작게 잡혀도(늘림 배율) 좌표가
## 맞도록 뷰포트(캔버스) 좌표를 쓴다. 쓰는 곳: SCN-03(창, tests/ui) · 편집기 단위 시험(headless).
## 실물: 실제 blocks.json 레지스트리 · ProgramModel(P3-A 편집 모델) · ThemeFactory 테마. 문장 카탈로그는 넣지 않는다(라벨 = 키 — 시험은 키를 본다).

const BLOCKS_PATH: String = "res://core/data/blocks/blocks.json"
const EDITOR_RECT := Rect2(1040.0, 104.0, 864.0, 848.0)      # UI_UX_SPEC §4.3 Regular: ProgramArea + 간격 + Palette
const EDITOR_RECT_COMPACT := Rect2(632.0, 84.0, 636.0, 536.0) # §4.4 1280×720(UI 배율 1.5 → 논리 1280×720) Compact
const LARGE_TEXT: float = 1.2                                  # §7.4 글자 크게(×1.2 후 2 px 단위 반올림 — P3-V ThemeOptions와 같은 식)

var suite: Node = null
var root: Control = null
var editor: BlockEditor = null
var registry: BlockRegistry = null
var program: ProgramModel = null
var palette: PaletteSpec = null
var services: AppServices = null          # locale을 주면 실제 Core 카탈로그(TestServices real_catalogs — 화면 문장·글자 폭)
var signals: Array[String] = []
var _old_scale: float = 1.0
var _scaled: bool = false
var instant_programs: Array[ProgramModel] = []


static func load_registry() -> BlockRegistry:
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(BLOCKS_PATH)) != OK:
		return null
	var reg := BlockRegistry.new(CoreInfo.core_version())
	if not reg.register_catalog(j.data).ok:
		return null
	reg.freeze()
	return reg


## locale = 실제 카탈로그(빈 = 라벨이 키) · "xx" = 의사 로케일(en에서 만든다) · large = 글자 크게 테마 · compact = 1280×720 창(UI 배율 1.5)
func open(p_suite: Node, palette_dict: Dictionary, program_dict: Dictionary = {}, locale: String = "", large: bool = false,
		compact: bool = false) -> void:
	suite = p_suite
	if not locale.is_empty():
		services = TestServices.build({"real_catalogs": true})
		services.localization.load_core_catalogs()
		if locale == "xx":
			services.localization.register_pseudo_locale()
		services.localization.set_locale(locale)
	if compact:
		_old_scale = suite.get_tree().root.content_scale_factor
		suite.get_tree().root.content_scale_factor = 1.5
		_scaled = true
	registry = load_registry()
	var pr: Result = PaletteSpec.from_dict(palette_dict)
	palette = pr.value
	if program_dict.is_empty():
		program = ProgramModel.empty()
	else:
		program = ProgramModel.from_dict(program_dict).value
	root = Control.new()
	root.name = "EditorTestRoot"
	root.theme = scaled_theme(LARGE_TEXT if large else 1.0)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	suite.add_child(root)
	editor = BlockEditor.new()
	editor.set_reduce_motion(false)
	root.add_child(editor)
	var rect: Rect2 = EDITOR_RECT_COMPACT if compact else EDITOR_RECT
	editor.position = rect.position
	editor.size = rect.size
	editor.bind(program, registry, palette, ExecutionLimits.core_defaults())
	for s: String in ["program_changed", "stop_requested", "run_requested"]:
		editor.connect(s, func() -> void: signals.append(s))
	editor.instant_requested.connect(func(p: ProgramModel) -> void: instant_programs.append(p))
	editor.record_toggled.connect(func(on: bool) -> void: signals.append("record_toggled:%s" % str(on)))
	await frames(6)


func close() -> void:
	if root != null and is_instance_valid(root):
		root.queue_free()
	await suite.get_tree().process_frame
	await suite.get_tree().process_frame
	if services != null:
		(services.translation as GodotTranslationAdapter).clear()   # DT-6
		services.dispose()
		services = null
	if _scaled:
		suite.get_tree().root.content_scale_factor = _old_scale
		_scaled = false


## 테마의 글자 크기를 모두 scale배(2 px 단위 반올림) — 글자 크게(accessibility.text_size = large)의 테마 쪽
static func scaled_theme(scale: float) -> Theme:
	var t: Theme = ThemeFactory.build()
	if is_equal_approx(scale, 1.0):
		return t
	t.default_font_size = roundi(float(t.default_font_size) * scale / 2.0) * 2
	for type: StringName in t.get_font_size_type_list():
		for n: StringName in t.get_font_size_list(type):
			t.set_font_size(n, type, roundi(float(t.get_font_size(n, type)) * scale / 2.0) * 2)
	return t


func frames(n: int) -> void:
	for i: int in range(n):
		await suite.get_tree().process_frame


func seconds(s: float) -> void:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(s * 1000.0):
		await suite.get_tree().process_frame


# ------------------------------------------------------------------------------------------------ 좌표
## 컨트롤 가운데(뷰포트 좌표)
func center_of(c: Control) -> Vector2:
	return c.get_global_rect().get_center()


## 컨트롤 안 한 점(왼쪽 위 + off)
func point_in(c: Control, off: Vector2) -> Vector2:
	return c.get_global_rect().position + off


# ------------------------------------------------------------------------------------------------ 마우스
func _push(ev: InputEvent) -> void:
	suite.get_viewport().push_input(ev, true)


func press(at: Vector2) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT
	ev.position = at
	ev.global_position = at
	_push(ev)


func move(at: Vector2, held: bool = true) -> void:
	var ev := InputEventMouseMotion.new()
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	ev.position = at
	ev.global_position = at
	_push(ev)


func release(at: Vector2) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = false
	ev.button_mask = 0
	ev.position = at
	ev.global_position = at
	_push(ev)


func wheel(at: Vector2, up: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
	ev.pressed = true
	ev.position = at
	ev.global_position = at
	_push(ev)


## 팔레트 타일 가운데(보이게 스크롤하고 한 프레임 기다린 뒤 — 끌기 시작점)
func tile_center(block_id: StringName, function_id: String = "") -> Vector2:
	tile(block_id, function_id)
	await frames(1)
	return center_of(editor.palette_tile(block_id, function_id))


## 누르고 8 px 안에서 떼기 = 탭(클릭)
func click(c: Control) -> void:
	await frames(1)                                    # 스크롤 반영(reveal_tile)
	var at: Vector2 = center_of(c)
	press(at)
	await frames(1)
	release(at)
	await frames(2)


## 누른 채 from → to로 steps번 나눠 끌고 놓기. 끌기 시작은 8 px 넘는 첫 움직임
func drag(from: Vector2, to: Vector2, steps: int = 10, hold_frames: int = 1) -> void:
	press(from)
	await frames(1)
	for i: int in range(1, steps + 1):
		move(from.lerp(to, float(i) / float(steps)))
		await frames(hold_frames)
	await frames(1)
	release(to)
	await frames(3)


## 끌기 놓기 직전까지(미리 보기·말풍선 확인용) — 놓기는 release(to)
func drag_hold(from: Vector2, to: Vector2, steps: int = 10) -> void:
	press(from)
	await frames(1)
	for i: int in range(1, steps + 1):
		move(from.lerp(to, float(i) / float(steps)))
		await frames(1)
	await frames(1)


# ------------------------------------------------------------------------------------------------ 키
func key(code: Key, ctrl_or_cmd: bool = false, shift: bool = false, alt: bool = false) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = true
	ev.command_or_control_autoremap = ctrl_or_cmd
	ev.shift_pressed = shift
	ev.alt_pressed = alt
	_push(ev)
	await frames(1)
	var up := ev.duplicate() as InputEventKey
	up.pressed = false
	_push(up)
	await frames(1)


# ------------------------------------------------------------------------------------------------ 편집기 자리
## 팔레트 타일(스크롤로 가려져 있으면 보이게 — 누르기 전에 한 프레임 기다리는 click·drag가 쓴다)
func tile(block_id: StringName, function_id: String = "") -> Control:
	var t: Control = editor.palette_tile(block_id, function_id)
	editor.palette_view.reveal_tile(t)
	return t


func head(node_id: String) -> Control:
	return editor.block_head(node_id)


## 프로그램 영역 main 목록 틈 i에 문장 블록을 놓으려면 끄는 점(팔레트에서 끌 때 = 기준점) — 틈 가로선 위 6 px, 블록 왼쪽 + 40
func main_gap_point(i: int) -> Vector2:
	var rl: BlockView.RailList = editor.program_area.main_list
	var y: float = rl.gap_y(i)
	return rl.get_global_transform_with_canvas() * Vector2(rl.pad_left + 40.0, y)


## 이름 목록 틈(부모·슬롯) i — 몸통 안에 놓을 때
func list_gap_point(parent_id: String, slot: StringName, i: int) -> Vector2:
	for rl: Variant in editor.program_area.content().find_children("List_*", "", true, false):
		var l: BlockView.RailList = rl as BlockView.RailList
		if l != null and l.parent_id == parent_id and l.slot == slot:
			return l.get_global_transform_with_canvas() * Vector2(l.pad_left + 40.0, l.gap_y(i))
	return Vector2.ZERO


## main의 block_id 목록(앞에서부터)
func main_ids() -> Array[String]:
	var out: Array[String] = []
	for n: ProgramNode in editor.get_program().get_main():
		out.append(String(n.block_id))
	return out


func body_ids(node_id: String, slot: String = "body") -> Array[String]:
	var out: Array[String] = []
	var n: ProgramNode = editor.get_program().find_node(node_id)
	if n == null:
		return out
	for c: ProgramNode in n.get_list(slot):
		out.append(String(c.block_id))
	return out
