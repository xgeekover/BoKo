class_name UiMotion
extends RefCounted
## 퍼즐 화면 UI 움직임(UI_UX_SPEC §7.7 모션 표 · UX-R17~R20 — P3-V). 모든 트윈은 노드에 묶는다(node.create_tween — ARCHITECTURE §6.4).
## reduce = settings accessibility.reduce_motion: 흔들림 → 테두리(밝기) 깜빡 2회 · 튀어 오름 → 페이드 150 ms · 패널 → 페이드 120 ms ·
## 맥박 → 정지(null). 번쩍임 1초 3회 초과 금지(UX-R19 — 깜빡 2회는 300 ms 동안 2번).

const META_HOME: StringName = &"ui_motion_home"
const CARD_FROM: float = 0.94


## 흔들림(오류 — §6.7 실행 버튼 3회 × 6 px, 300 ms). 움직임 줄이기면 밝기 깜빡 2회. 끝나면 제자리
static func shake(node: Control, reduce: bool) -> Tween:
	if node == null or not node.is_inside_tree():
		return null
	if reduce:
		return blink(node, UiTokens.BLINK_TIMES)
	var home: Vector2 = node.get_meta(META_HOME, node.position)
	node.set_meta(META_HOME, home)
	var tw: Tween = node.create_tween()
	var step: float = UiTokens.SHAKE_SEC / float(UiTokens.SHAKE_TIMES * 2)
	for i: int in range(UiTokens.SHAKE_TIMES):
		tw.tween_property(node, ^"position:x", home.x + UiTokens.SHAKE_PX, step)
		tw.tween_property(node, ^"position:x", home.x - UiTokens.SHAKE_PX, step)
	tw.tween_property(node, ^"position:x", home.x, 0.0)
	tw.tween_callback(node.remove_meta.bind(META_HOME))
	return tw


## 밝기 깜빡 n회(움직임 줄이기의 흔들림 대신 — 색 하나가 아니라 밝기만 바뀐다)
static func blink(node: CanvasItem, times: int) -> Tween:
	if node == null or not node.is_inside_tree():
		return null
	var tw: Tween = node.create_tween()
	var step: float = UiTokens.SHAKE_SEC / float(times * 2)
	for i: int in range(times):
		tw.tween_property(node, ^"modulate", Color(1.25, 1.25, 1.25, 1.0), step)
		tw.tween_property(node, ^"modulate", Color.WHITE, step)
	return tw


## 튀어 오름(배너·카드 — 300 ms out_back, 넘침 1.2). 움직임 줄이기면 페이드 150 ms(넘침 없음)
static func pop_in(node: Control, reduce: bool) -> Tween:
	if node == null or not node.is_inside_tree():
		return null
	node.pivot_offset = node.size * 0.5
	var tw: Tween = node.create_tween()
	if reduce:
		node.scale = Vector2.ONE
		node.modulate.a = 0.0
		tw.tween_property(node, ^"modulate:a", 1.0, UiTokens.POP_REDUCED_SEC)
		return tw
	node.modulate.a = 1.0
	node.scale = Vector2(0.6, 0.6)
	tw.tween_property(node, ^"scale", Vector2.ONE, UiTokens.POP_SEC).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return tw


## 패널 열림(200 ms out_cubic 페이드 + 살짝 올라옴). 움직임 줄이기면 페이드 120 ms만
static func panel_in(node: Control, reduce: bool) -> Tween:
	if node == null or not node.is_inside_tree():
		return null
	var tw: Tween = node.create_tween()
	node.modulate.a = 0.0
	if reduce:
		tw.tween_property(node, ^"modulate:a", 1.0, UiTokens.PANEL_REDUCED_SEC)
		return tw
	tw.tween_property(node, ^"modulate:a", 1.0, UiTokens.PANEL_OPEN_SEC).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	return tw


## (그림 다듬기 — D-193) 모달 카드 열림: 0.94배에서 살짝 넘치며 제 크기로. 그림만(offset_transform — 누를 곳 · 배치는 처음부터 제자리), 처음부터 불투명(여는 순간에도 글이 읽힌다).
## 움직임 줄이기면 바로 제 크기(null)
static func card_in(card: Control, reduce: bool) -> Tween:
	if reduce or card == null or not card.is_inside_tree():
		return null
	card.offset_transform_enabled = true
	card.offset_transform_visual_only = true
	card.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	card.offset_transform_scale = Vector2.ONE * CARD_FROM
	var tw: Tween = card.create_tween()
	tw.tween_property(card, ^"offset_transform_scale", Vector2.ONE, UiTokens.PANEL_OPEN_SEC).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return tw


## 숨쉬기·맥박(주기 1.2 s, 진폭 ≤ 4 % — 강조). 움직임 줄이기면 움직이지 않는다(null — 색·테두리만으로 강조)
static func pulse(node: Control, reduce: bool, loops: int = 0) -> Tween:
	if reduce or node == null or not node.is_inside_tree():
		return null
	node.pivot_offset = node.size * 0.5
	var tw: Tween = node.create_tween().set_loops(loops)
	var half: float = UiTokens.PULSE_PERIOD_SEC * 0.5
	tw.tween_property(node, ^"scale", Vector2.ONE * (1.0 + UiTokens.PULSE_AMPLITUDE), half).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(node, ^"scale", Vector2.ONE, half).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return tw


## 저절로 사라짐(경고 말풍선 — seconds 뒤 150 ms 페이드 후 숨김)
static func fade_out_after(node: CanvasItem, seconds: float) -> Tween:
	if node == null or not node.is_inside_tree():
		return null
	var tw: Tween = node.create_tween()
	tw.tween_interval(maxf(0.0, seconds))
	tw.tween_property(node, ^"modulate:a", 0.0, UiTokens.PANEL_CLOSE_SEC)
	tw.tween_callback(node.hide)
	return tw
