class_name FocusRing
extends Control
## (P6-F1 BUG-0074 — CD-P6-12) 엔진이 포커스 상자를 그리지 않는 Tab 정지점에 붙는 링: 부모가 키보드 초점을 가지면 부모 테마의 `focus` 상자
## (ThemeFactory — UI_UX_SPEC §7.1 `focus`, 단추와 같은 링)를 부모 사각형에 그린다. Godot 4.7 Slider(HSlider)는 테마 항목에 focus가 없어
## (slider · grabber_area · grabber_area_highlight뿐 — 엔진 실측) 초점이 와도 링이 없었다(설정 「소리」 슬라이더 4개 · 실행 속도).
## 붙이는 곳 = UIManager(2D 호스트 — 화면·모달 — 아래 트리에 들어온 Slider마다 한 번, 화면 코드는 모른다). 내부 자식(INTERNAL_MODE_BACK —
## get_children()·누를 것 세기에 안 나옴) · 마우스·초점을 받지 않는다. UX-H13(uxh_check.focus_ring)은 Slider에 이 링이 붙어 있어야 링으로 센다.

const NODE_NAME: String = "FocusRing"


## 엔진이 포커스 상자를 그리지 않는 종류인가(지금 = Slider)
static func needs_ring(c: Control) -> bool:
	return c is Slider


## c에 링을 하나 붙인다(이미 있으면 그것) — 돌려준 노드 = 시험·진단
static func attach(c: Control) -> FocusRing:
	var have: FocusRing = of(c)
	if have != null:
		return have
	var r := FocusRing.new()
	r.name = NODE_NAME
	c.add_child(r, false, Node.INTERNAL_MODE_BACK)
	return r


## c에 붙은 링(없으면 null)
static func of(c: Control) -> FocusRing:
	for n: Node in c.get_children(true):
		if n is FocusRing:
			return n as FocusRing
	return null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var p: Control = get_parent_control()
	if p != null:
		p.focus_entered.connect(queue_redraw)
		p.focus_exited.connect(queue_redraw)


## 지금 링을 그리는가(부모가 초점을 가짐 ∧ 테마 focus 상자 있음) — 시험·진단
func is_drawing() -> bool:
	var p: Control = get_parent_control()
	return p != null and p.has_focus() and p.has_theme_stylebox(&"focus")


func _draw() -> void:
	if is_drawing():
		draw_style_box(get_parent_control().get_theme_stylebox(&"focus"), Rect2(Vector2.ZERO, size))
