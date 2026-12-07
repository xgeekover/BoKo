extends RefCounted
## [테스트 도우미 — class_name 없음, preload로 쓴다] 블록 편집기(BlockEditor)를 띄우고 **마우스·키 입력을 흉내** 낸다.
## 입력 = 실제 GUI 경로: InputEventMouseButton·InputEventMouseMotion·InputEventKey를 `Viewport.push_input(ev, true)`(뷰포트 좌표)로 넣는다 →
## 뷰포트가 누른 컨트롤(마우스 초점)·키 초점으로 보낸다 — 제품과 같은 `_gui_input` 길. 창이 실제 화면보다 작게 잡혀도(늘림 배율) 좌표가
## 맞도록 뷰포트(캔버스) 좌표를 쓴다. 쓰는 곳: SCN-03(창, tests/ui) · 편집기 단위 시험(headless).
## 실물: 실제 blocks.json 레지스트리 · ProgramModel(P3-A 편집 모델) · ThemeFactory 테마. 문장 카탈로그는 넣지 않는다(라벨 = 키 — 시험은 키를 본다).

const BLOCKS_PATH: String = "res://core/data/blocks/blocks.json"
const EDITOR_RECT := Rect2(1040.0, 104.0, 864.0, 848.0)      # UI_UX_SPEC §4.3 Regular: ProgramArea + 간격 + Palette

var suite: Node = null
var root: Control = null
var editor: BlockEditor = null
var registry: BlockRegistry = null
var program: ProgramModel = null
var palette: PaletteSpec = null
var services: AppServices = null          # locale을 주면 실제 Core 카탈로그(TestServices real_catalogs — 화면 문장·글자 폭)
var signals: Array[String] = []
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


func open(p_suite: Node, palette_dict: Dictionary, program_dict: Dictionary = {}, locale: String = "") -> void:
	suite = p_suite
	if not locale.is_empty():
		services = TestServices.build({"real_catalogs": true})
		services.localization.load_core_catalogs()
		services.localization.set_locale(locale)
	registry = load_registry()
	var pr: Result = PaletteSpec.from_dict(palette_dict)
	palette = pr.value
	if program_dict.is_empty():
		program = ProgramModel.empty()
	else:
		program = ProgramModel.from_dict(program_dict).value
	root = Control.new()
	root.name = "EditorTestRoot"
	root.theme = ThemeFactory.build()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	suite.add_child(root)
	editor = BlockEditor.new()
	editor.set_reduce_motion(false)
	root.add_child(editor)
	editor.position = EDITOR_RECT.position
	editor.size = EDITOR_RECT.size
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


## 누르고 8 px 안에서 떼기 = 탭(클릭)
func click(c: Control) -> void:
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
func tile(block_id: StringName, function_id: String = "") -> Control:
	return editor.palette_tile(block_id, function_id)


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
