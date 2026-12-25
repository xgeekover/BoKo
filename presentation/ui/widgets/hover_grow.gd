class_name HoverGrow
extends RefCounted
## 단추에 마우스를 올리면 **그림만** 1.03배(UI_UX_SPEC §6.14 "버튼 마우스 올림" — P8-M, BUG-0119). 밝아지는 것은 테마 hover 상자가 이미 한다.
## 크기 · 자리 · 누를 곳은 그대로다(offset_transform_visual_only — 이웃 단추를 밀지 않고 배치도 다시 하지 않는다). 매 프레임 일 없음 — 올리고 내릴 때 트윈 하나.
## 커지지 않는 때: 못 누르는 단추 · 바탕이 없는 단추(flat — 보이는 것이 없다) · 움직임 줄이기(밝아지기만) · 커지면 가장자리가 잘리는 자리(넘김 칸 등 잘라 그리는 상자의 끝).
## (그림 다듬기 — D-193) 누르는 동안 0.97배로 살짝 줄었다가 돌아온다(마우스 · 키보드 같은 길 — button_down · button_up. 움직임 줄이기면 없음: 테마의 눌린 상자만).
## 붙이는 곳 = UIManager(호스트 아래로 들어오는 모든 BaseButton — 화면 코드는 모른다).

const GROW: float = 1.03
const PRESS: float = 0.97
const META: StringName = &"hover_grow"
const META_TWEEN: StringName = &"hover_grow_tween"


## b에 한 번만 붙인다. reduce = 지금 움직임 줄이기인가(func() -> bool — 올릴 때마다 묻는다)
static func attach(b: BaseButton, reduce: Callable) -> void:
	if b == null or b.has_meta(META):
		return
	b.set_meta(META, true)
	b.mouse_entered.connect(_on_enter.bind(b, reduce))
	b.mouse_exited.connect(_on_exit.bind(b))
	b.button_down.connect(_on_down.bind(b, reduce))
	b.button_up.connect(_on_up.bind(b))


## 지금 그림 배율(시험 · 진단)
static func shown_scale(b: Control) -> float:
	return b.offset_transform_scale.x if b.offset_transform_enabled else 1.0


## 커진 그림의 자리(전역 — 시험이 잘림 · 겹침을 본다)
static func grown_rect(b: Control) -> Rect2:
	var r: Rect2 = b.get_global_rect()
	return Rect2(r.get_center() - r.size * GROW * 0.5, r.size * GROW)


static func can_grow(b: BaseButton) -> bool:
	return not b.disabled and not (b is Button and (b as Button).flat) and not _would_be_cut(b)


## 커진 그림이 잘라 그리는 조상(clip_contents — 넘김 칸 포함)의 밖으로 나가는가
static func _would_be_cut(b: Control) -> bool:
	var grown: Rect2 = grown_rect(b)
	var n: Node = b.get_parent()
	while n is Control:
		var c := n as Control
		if c.clip_contents and not c.get_global_rect().grow(0.5).encloses(grown):
			return true
		n = n.get_parent()
	return false


static func _on_enter(b: BaseButton, reduce: Callable) -> void:
	if bool(reduce.call()) or not can_grow(b):
		return
	_ready_to_scale(b)
	_to(b, GROW)


static func _on_down(b: BaseButton, reduce: Callable) -> void:
	if bool(reduce.call()) or b.disabled or (b is Button and (b as Button).flat):
		return
	_ready_to_scale(b)
	_to(b, PRESS)


static func _on_up(b: BaseButton) -> void:
	if b.offset_transform_enabled and b.has_meta(META_TWEEN):
		_to(b, GROW if b.is_hovered() and can_grow(b) else 1.0)


static func _on_exit(b: BaseButton) -> void:
	if b.offset_transform_enabled and b.has_meta(META_TWEEN):
		_to(b, 1.0)


static func _ready_to_scale(b: BaseButton) -> void:
	b.offset_transform_enabled = true
	b.offset_transform_visual_only = true
	b.offset_transform_pivot_ratio = Vector2(0.5, 0.5)


static func _to(b: BaseButton, scale: float) -> void:
	if b.has_meta(META_TWEEN):
		(b.get_meta(META_TWEEN) as Tween).kill()
	if not b.is_inside_tree():
		b.offset_transform_scale = Vector2.ONE * scale
		return
	var tw: Tween = b.create_tween()
	b.set_meta(META_TWEEN, tw)
	tw.tween_property(b, ^"offset_transform_scale", Vector2.ONE * scale, UiTokens.PRESS_SEC).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
