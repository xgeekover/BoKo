class_name NewBlockArt
extends Control
## (P6-AR — GAME_DESIGN §5.3 "새 블록 카드(움직이는 미리보기 1회)" · NewBlockCard 머리 주석 "보코가 그 동작을 하는 반복 그림 · NEW 리본 = P6 연출")
## 새 블록 카드 그림: 작은 2D 보코(옆모습 — 산호색 몸 · 얼굴판 · 눈 · 등 주머니)가 그 블록의 동작을 LOOP_SEC마다 되풀이하는 장면 +
##   블록 범주 색 테두리 + 오른쪽 위 꼬리표(글자 = 부르는 쪽이 넣는다 — set_ribbon_text, 번역 키는 카드 쪽 몫. 비면 꼬리표 없음).
## 동작 종류(kind_of — 블록 id 이름 규칙): step(앞·뒤로 한 칸) · turn(왼·오른 돌기 — 머리 위 방향 화살이 90° 돈다) · jump(높은 칸으로 뛰어오름) ·
##   wait(점 3개가 차례로 찬다) · interact(손을 뻗어 보석을 들어 올림) · repeat(작은 걸음 3번 + 횟수 점) · sense(앞 칸을 보고 "?" 말풍선) ·
##   think(머리 위에 그 범주 색 블록이 둥실 — 함수·변수·수·논리).
## 깜빡임 없음(모든 변화는 부드러운 이동·크기 — UI_UX_SPEC §7.7). 움직임 줄이기 = 동작 한가운데 멈춘 그림 한 장(STILL_PHASE — 움직이는 방향 화살 그대로).
## 그리는 것만 한다(입력 없음 — mouse_filter IGNORE). 카드에 붙이는 일은 NewBlockCard 소유자(P6-ED) 몫 — 메모 PHASE6_NOTES_AR 변경 요청.
## (그림 다듬기 — D-193) 그림이 액자에 든다: 하늘 · 구름 · 언덕 바탕 + 범주 색 테두리. 보코가 전보다 1.35배 크고 둥글다(얼굴판 · 볼 · 배낭 · 탐험 모자 · 깃발). 전에는 맨바닥에
##   작은 보코 + 뜻 모를 색 조각 + 모서리에서 잘린 비스듬한 리본이었다.
## (P6-I0 — CR-ED-7) 꼬리표는 장면 배율과 따로 **노드 좌표**에 그린다: 글 = 테마 CaptionLabel 크기(≥ 22 px — 글자 크게면 커짐, UX-R09), 길이 = 글 폭 +
##   여백(노드 안에 들어가는 만큼 — 넘으면 줄임표). 색 = 테마 색 묶음 `brand_blue` + `paper` 글(팔레트의 "NEW"와 같은 꼴 — 4.76). ribbon_layout() = 그 자리(시험·진단).
## **(P7-O1 — BUG-0090) 틀마다 다시 그리지 않는다**: 예전에는 `_process`가 틀마다 `queue_redraw` → 원 · 호 · 다각형 · 리본 글을 틀마다 새로 올렸다
##   (카드가 열린 퍼즐 화면 ×2.2 — 블록 21개). 이제 장면을 **층**으로 나눠 한 번 그리고, 움직임은 층의 **변환**(자리 · 돌림 · 크기)으로만 한다:
##   이 노드 = 땅 칸 · 감지 벽 · 기다림/되풀이 점(찬 점 수가 바뀔 때만 다시) · 층(안쪽 자식 — 장면 좌표 `_scene` 아래) `_prop` = 보석 · 생각 블록 ·
##   말풍선(말풍선 = 크기, "?" = r > 8일 때 보임) · `_actor` = 보코(발바닥 = 원점, 눌림 = SQUASH_STEP 눈금으로 그리고 나머지는 크기) · `_pointer` = 방향 화살(돌림) ·
##   맨 위 `_top` = 액자 테두리 + 꼬리표(노드 좌표). 그리는 순서 · 장면 값(pose_at)은 그대로. 움직임 줄이기 = 그 자세 그대로 그린 한 장(변환 없음).
## (D-193 검토) 오른쪽 위는 꼬리표 자리 — 횟수 점은 왼쪽 위, 말풍선 · 기다림 점은 보코 머리의 왼쪽 위, 보석은 꼬리표 아래까지만 떠오른다(전에는 꼬리표가 점을 가렸다. moving_rects).
##   다시 그리는 때: setup · 리본 글 · 움직임 줄이기 · 테마 · 크기 · 찬 점 수 · 층이 나타날 때뿐.

const LOOP_SEC: float = 2.4
const STILL_PHASE: float = 0.45
const ART_SIZE := Vector2(320.0, 200.0)
const TILE_W: float = 92.0
const TILE_H: float = 16.0
const TILE_SIDE: float = 18.0
const BOKO_W: float = 70.0
const BOKO_H: float = 66.0
const GROUND := Color("#7CCB5B")
const GROUND_LIGHT := Color("#A5DE7F")
const GROUND_SIDE := Color("#B07A48")
const HILL_FAR := Color("#CDEBD3")
const HILL_NEAR := Color("#B4E0B0")
const ROCK := Color("#A9B1C6")
const ROCK_LIGHT := Color("#C6CDDD")
const GEM := Color("#3CC8E0")
const FRAME_PX: float = 4.0
const FRAME_RADIUS: float = 18.0
const RIBBON_MIN_FONT: int = 22      # (CR-ED-7) 꼬리표 글 최소(테마 최소 글 크기 — UX-R09)
const RIBBON_PAD: float = 8.0
const RIBBON_INSET: float = 6.0      # 액자 모서리에서 안쪽으로
const KINDS: Array[StringName] = [&"step", &"turn", &"jump", &"wait", &"interact", &"repeat", &"sense", &"think"]
## (P7-O1) 보코 눌림을 다시 그리는 눈금 — 눈금 사이는 크기 변환(눌림 동작 한 번에 다시 그림 ≤ 10번 · 모양 차이 ≤ 1 %)
const SQUASH_STEP: float = 0.02

var _block_id: StringName = &""
var _kind: StringName = &"think"
var _sign: float = 1.0
var _chip: Color = Color("#4FA8FF")
var _ribbon_text: String = ""
var _reduce_motion: bool = false
var _phase: float = 0.0
# (P7-O1) 층 — 움직임은 변환으로만(위 머리 주석)
var _scene: Node2D = null          # 장면 좌표(ART_SIZE) → 노드 좌표 = fit_transform(size)
var _prop: Layer = null            # 움직이는 소품(보석 · 생각 블록 · 말풍선)
var _mark: Layer = null            #   말풍선 "?"(_prop 안 — r > 8일 때 보임)
var _actor: Layer = null           # 보코(발바닥 = 원점)
var _pointer: Layer = null         # 방향 화살(원점 · 돌림)
var _top: Layer = null             # 액자 테두리 + 꼬리표(맨 위)
var _actor_squash: float = 1.0     # 보코를 그린 눌림(움직임 = SQUASH_STEP 눈금 — 나머지는 크기 변환, 줄이기 = 그 자세 값 그대로)
var _dots_on: int = -1             # 이 노드에 그린 찬 점 수(기다림 · 되풀이 — 바뀔 때만 다시 그림)


## (P7-O1) 그리기 층 하나 — paint(이 층) 한 번 그리고 변환만 바꾼다
class Layer:
	extends Node2D
	var paint: Callable = Callable()

	func _draw() -> void:
		if paint.is_valid():
			paint.call(self)


func _init() -> void:
	custom_minimum_size = ART_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scene = Node2D.new()
	_scene.name = "Scene"
	add_child(_scene, false, Node.INTERNAL_MODE_FRONT)
	_prop = _layer(_scene, "Prop", _paint_prop)
	_mark = _layer(_prop, "Mark", _paint_mark)
	_actor = _layer(_scene, "Actor", _paint_actor)
	_pointer = _layer(_scene, "Pointer", _paint_pointer)
	_top = _layer(self, "Top", _paint_top)
	_apply_pose()


func _layer(parent: Node, layer_name: String, paint: Callable) -> Layer:
	var l := Layer.new()
	l.name = layer_name
	l.paint = paint
	parent.add_child(l, false, Node.INTERNAL_MODE_FRONT)
	return l


func _ready() -> void:
	set_process(not _reduce_motion)
	_scene.transform = fit_transform(size)


## block_id = Core 블록 id(예 &"move_forward"). category = 블록 범주(칩 색 — BlockStyles, 비면 동작 종류에서 고름)
func setup(block_id: StringName, category: StringName = &"") -> void:
	_block_id = block_id
	_kind = kind_of(block_id)
	_sign = -1.0 if String(block_id).ends_with("_backward") or String(block_id).ends_with("_left") else 1.0
	var cat: StringName = category if category != &"" else default_category(_kind)
	_chip = BlockStyles.fill_of(cat)
	_phase = STILL_PHASE if _reduce_motion else 0.0
	_redraw_all()


## 리본 글자(번역된 "NEW" — 부르는 쪽이 tr 해서 넣는다)
func set_ribbon_text(text: String) -> void:
	_ribbon_text = text
	_top.queue_redraw()


func get_ribbon_text() -> String:
	return _ribbon_text


## 움직임 줄이기: 켜면 멈춘 그림 한 장(동작 한가운데), 끄면 처음부터 다시 돈다
func set_reduce_motion(on: bool) -> void:
	_reduce_motion = on
	_phase = STILL_PHASE if on else 0.0
	set_process(not on)
	_redraw_all()


func get_reduce_motion() -> bool:
	return _reduce_motion


func get_kind() -> StringName:
	return _kind


func get_phase() -> float:
	return _phase


func get_chip_color() -> Color:
	return _chip


## 블록 id → 동작 종류(이름 규칙 — 모르는 id = think)
static func kind_of(block_id: StringName) -> StringName:
	var id: String = String(block_id)
	if id.begins_with("move_"):
		return &"step"
	if id.begins_with("turn_"):
		return &"turn"
	if id == "jump":
		return &"jump"
	if id == "wait":
		return &"wait"
	if id == "interact":
		return &"interact"
	if id.begins_with("repeat_"):
		return &"repeat"
	if id.begins_with("if") or id.begins_with("sense_"):
		return &"sense"
	return &"think"


## 동작 종류의 기본 칩 범주(BlockStyles.CATEGORY_FILL 이름)
static func default_category(kind: StringName) -> StringName:
	match kind:
		&"step", &"turn", &"jump":
			return &"motion"
		&"wait", &"interact":
			return &"action"
		&"repeat":
			return &"loop"
		&"sense":
			return &"condition"
	return &"function"


## (P7-O1) 시계만 민다 — 장면은 층 변환으로 따라간다(다시 그리지 않음, 찬 점 수가 바뀔 때만 이 노드를 다시)
func _process(delta: float) -> void:
	_phase = fposmod(_phase + delta / LOOP_SEC, 1.0)
	_apply_pose()


## 그 순간 장면 값(0 ≤ phase < 1 — 시험·진단): {x(칸 단위 보코 자리), lift(칸 높이 단위 위로), squash(1 = 그대로), arrow(라디안 — 머리 위 방향),
## prop(0~1 — 말풍선·보석·점·블록 진행)}. 한 주기 끝 = 처음과 같다(이음매 없음)
func pose_at(phase: float) -> Dictionary:
	var t: float = fposmod(phase, 1.0)
	var go: float = _ease(clampf((t - 0.15) / 0.5, 0.0, 1.0))           # 0.15~0.65 동작, 0.65~0.85 머묾, 0.85~1 돌아옴
	var back: float = _ease(clampf((t - 0.85) / 0.15, 0.0, 1.0))
	var k: float = go * (1.0 - back)
	var out: Dictionary = {"x": 0.0, "lift": 0.0, "squash": 1.0, "arrow": 0.0, "prop": 0.0}
	match _kind:
		&"step":
			out["x"] = _sign * k
			out["lift"] = 0.25 * sin(PI * go) * (1.0 - back)
		&"turn":
			out["arrow"] = _sign * PI * 0.5 * k                          # 화면 좌표(y 아래) — 오른쪽 돌기 = 시계 방향 = +
			out["squash"] = 1.0 - 0.08 * sin(PI * go)
		&"jump":
			out["x"] = k
			out["lift"] = k + 0.9 * sin(PI * go) * (1.0 - back)
			out["squash"] = 1.0 + 0.1 * sin(PI * go)
		&"wait":
			out["prop"] = k
		&"interact":
			out["prop"] = k
			out["squash"] = 1.0 + 0.04 * sin(PI * go)
		&"repeat":
			var steps: float = 3.0 * go
			out["x"] = (steps / 3.0) * (1.0 - back)
			out["lift"] = 0.18 * absf(sin(PI * steps)) * (1.0 - back)
			out["prop"] = k
		&"sense":
			out["prop"] = k
		_:
			out["prop"] = k
			out["lift"] = 0.06 * sin(TAU * t)
	return out


## 이 노드(맨 아래): 하늘 · 언덕 · 땅 칸 · 감지 벽 · 기다림/되풀이 점(찬 점 수 = _dots_on). 움직이는 것은 층(_prop · _actor · _pointer · _top)이 그린다
func _draw() -> void:
	var hc: bool = BlockView.is_high_contrast(self)
	var sky: StyleBoxFlat = BlockView.box(BlockView.pal(self, &"paper") if hc else UiTokens.SKY_TOP.lerp(Color.WHITE, 0.55), Color.WHITE, FRAME_RADIUS, 0.0)
	draw_style_box(sky, Rect2(Vector2.ZERO, size if size.x > 1.0 else ART_SIZE))
	draw_set_transform_matrix(fit_transform(size))                     # 장면은 늘 ART_SIZE 좌표 — 노드 크기에 맞춰 같은 비율로 줄이고 가운데(fit_transform)
	var base: Vector2 = _base_point()
	if not hc:
		for puff: Array in [[62.0, 46.0, 15.0], [82.0, 40.0, 20.0], [104.0, 48.0, 14.0], [236.0, 76.0, 12.0], [252.0, 70.0, 16.0], [270.0, 77.0, 11.0]]:
			draw_circle(Vector2(float(puff[0]), float(puff[1])), float(puff[2]), Color(1, 1, 1, 0.85), true, -1.0, true)
		draw_colored_polygon(_hill(110.0, 34.0, 0.4), HILL_FAR)
		draw_colored_polygon(_hill(128.0, 20.0, 2.1), HILL_NEAR)
	# 땅 칸 3개(jump는 둘째 칸이 한 단 높다): 흙 몸통 + 풀 윗면 + 볕 든 줄
	for i: int in range(3):
		var raised: float = TILE_H * 1.4 if _kind == &"jump" and i >= 1 else 0.0
		var r := Rect2(base + Vector2(TILE_W * float(i) - TILE_W * 0.5, -raised), Vector2(TILE_W - 5.0, TILE_H))
		draw_style_box(BlockView.box(GROUND_SIDE, GROUND_SIDE.darkened(0.16), 9.0, 5.0), Rect2(r.position, Vector2(r.size.x, TILE_H + TILE_SIDE + raised)))
		draw_style_box(BlockView.box(GROUND, GROUND.darkened(0.12), 8.0, 4.0), r)
		draw_style_box(BlockView.box(GROUND_LIGHT, GROUND_LIGHT, 2.0, 0.0), Rect2(r.position + Vector2(9.0, 3.0), Vector2(r.size.x - 18.0, 3.0)))
	var start: Vector2 = _start_point(base)
	match _kind:
		&"wait":                                                        # 보코가 제자리(x · lift = 0) — 발 = 출발점
			for i: int in range(3):
				_dot(_dot_at(i), _ink(), i < _dots_on)
		&"repeat":
			for i: int in range(3):
				_dot(_dot_at(i), _chip, i < _dots_on)
		&"sense":
			var wall := Rect2(start + Vector2(TILE_W - 40.0, -52.0), Vector2(44.0, 54.0))
			draw_style_box(BlockView.box(ROCK, ROCK.darkened(0.2), 9.0, 7.0), wall)
			draw_style_box(BlockView.box(ROCK_LIGHT, ROCK_LIGHT, 5.0, 0.0), Rect2(wall.position + Vector2(5.0, 5.0), Vector2(20.0, 12.0)))


## 점 i의 자리(장면 좌표): 되풀이 = 왼쪽 위 하늘 · 기다림 = 보코 머리의 왼쪽 위
func _dot_at(i: int) -> Vector2:
	if _kind == &"repeat":
		return Vector2(32.0 + 25.0 * float(i), 30.0)
	return _start_point(_base_point()) + Vector2(-78.0 + 26.0 * float(i), -BOKO_H - 34.0)


## 찬 점 · 빈 점(모양이 다르다 — 찬 원 / 속이 흰 고리)
func _dot(c: Vector2, tone: Color, full: bool) -> void:
	draw_circle(c, 9.0, tone, true, -1.0, true)
	if not full:
		draw_circle(c, 6.0, BlockView.pal(self, &"paper"), true, -1.0, true)


## 언덕 한 겹(장면 좌표 — 액자 안쪽 너비, 아래는 땅에 가려진다)
static func _hill(y: float, tall: float, shift: float) -> PackedVector2Array:
	var pts := PackedVector2Array([Vector2(4.0, 168.0)])
	for i: int in range(9):
		pts.append(Vector2(4.0 + 39.0 * float(i), y - tall * absf(sin(float(i) * 0.9 + shift))))
	pts.append(Vector2(ART_SIZE.x - 4.0, 168.0))
	return pts


## 첫 칸 윗면 왼쪽 끝(장면 좌표)
func _base_point() -> Vector2:
	return Vector2(ART_SIZE.x * 0.5 - TILE_W + 2.5, ART_SIZE.y * 0.76)


## 보코 출발 칸: 뛰기·되풀이 = 첫 칸(앞으로 나아간다), 그 밖 = 가운데 칸
func _start_point(base: Vector2) -> Vector2:
	return base + Vector2(0.0 if _kind == &"jump" or _kind == &"repeat" else TILE_W, 0.0)


## (P7-O1) 지금 시계(_phase)의 장면 값을 층 변환에 싣는다 — 다시 그리지 않는다. 찬 점 수가 바뀌면 이 노드만, 보코 눌림이 눈금을 넘으면(뛰기 · 돌기 ·
## 손 — 움직임 줄이기 켬 · 끔 포함) 보코 층만 다시 그린다. 층이 나타나면(보이기 켬) 엔진이 그 층을 한 번 그린다
func _apply_pose() -> void:
	var p: Dictionary = pose_at(_phase)
	var start: Vector2 = _start_point(_base_point())
	var foot := start + Vector2(float(p["x"]) * TILE_W, -float(p["lift"]) * TILE_H * 1.4)
	var prop: float = float(p["prop"])
	var dots: int = -1
	if _kind == &"wait" or _kind == &"repeat":
		dots = 0
		for i: int in range(3):
			if prop * 3.0 > float(i) + 0.5:
				dots += 1
	if dots != _dots_on:
		_dots_on = dots
		queue_redraw()
	# 보코: 발바닥 = 원점. 눌림(폭 = BOKO_W / √눌림 · 높이 = BOKO_H × 눌림) = 눈금 값으로 그린 그림 + 나머지 크기 변환
	var squash: float = maxf(float(p["squash"]), 0.1)
	var drawn: float = squash if _reduce_motion else maxf(snappedf(squash, SQUASH_STEP), 0.1)
	if not is_equal_approx(drawn, _actor_squash):
		_actor_squash = drawn
		_actor.queue_redraw()
	_actor.position = foot
	_actor.scale = Vector2(sqrt(drawn) / sqrt(squash), squash / drawn)
	# 소품
	match _kind:
		&"interact":
			_prop.visible = true
			_prop.position = start + Vector2(TILE_W * 0.62, -TILE_H * 1.1 - prop * 46.0)
		&"think":
			_prop.visible = true
			_prop.position = foot + Vector2(-24.0, -BOKO_H - 46.0 - 6.0 * prop)
		&"sense":
			var r: float = 15.0 * clampf(prop * 1.5, 0.0, 1.0)
			_prop.visible = r > 0.5
			_prop.position = foot + Vector2(2.0, -BOKO_H - 28.0)
			_prop.scale = Vector2.ONE * maxf(r, 0.5) / 15.0
			_mark.visible = r > 8.0                                      # 물음 모양은 말풍선이 어느 만큼 자란 뒤(예전 그대로)
		_:
			_prop.visible = false
	# 방향 화살: 돌기 = 장면 값으로 돌림 · 걷기 · 뛰기 · 되풀이 = 움직임 줄이기에서만(앞 = 0, 뒤 = π)
	var arrow_on: bool = _kind == &"turn" or (_reduce_motion and (_kind == &"step" or _kind == &"jump" or _kind == &"repeat"))
	_pointer.visible = arrow_on
	if arrow_on:
		_pointer.position = foot + Vector2(0.0, -BOKO_H - 30.0)
		_pointer.rotation = float(p["arrow"]) if _kind == &"turn" else (0.0 if _sign > 0.0 else PI)


func _redraw_all() -> void:
	_apply_pose()
	queue_redraw()
	for l: Layer in [_prop, _mark, _actor, _pointer, _top]:
		l.queue_redraw()


# ------------------------------------------------------------------ 층 그림(한 번 — 원점 기준, 움직임은 변환)

func _paint_prop(ci: CanvasItem) -> void:
	match _kind:
		&"interact":
			_diamond(ci, Vector2.ZERO, 17.0, GEM)
		&"think":                                                       # 머리 위에 둥실 뜬 그 묶음 색 블록(편집기 블록과 같은 꼴 — 옆면 있는 타일)
			ci.draw_style_box(BlockView.box(_chip, _chip.darkened(0.25), 8.0, 6.0, 2.0), Rect2(Vector2.ZERO, Vector2(48.0, 32.0)))
			ci.draw_circle(Vector2(14.0, 13.0), 6.0, Color(1, 1, 1, 0.92), true, -1.0, true)
			ci.draw_line(Vector2(25.0, 13.0), Vector2(39.0, 13.0), Color(1, 1, 1, 0.8), 4.0, true)
		&"sense":                                                       # 다 자란 말풍선(r 15) — 자라는 것은 크기 변환
			ci.draw_circle(Vector2.ZERO, 16.5, _ink(), true, -1.0, true)
			ci.draw_circle(Vector2.ZERO, 14.0, Color.WHITE, true, -1.0, true)


## 말풍선 "?"(글자가 아닌 그림 — 굽은 획 + 짧은 줄 + 점, 다 자란 크기)
func _paint_mark(ci: CanvasItem) -> void:
	if _kind != &"sense":
		return
	ci.draw_arc(Vector2(0.0, -4.0), 5.0, PI * 1.1, PI * 2.45, 10, _ink(), 2.5, true)
	ci.draw_line(Vector2(1.5, 1.0), Vector2(0.0, 4.0), _ink(), 2.5, true)
	ci.draw_circle(Vector2(0.0, 8.5), 1.8, _ink())


func _paint_actor(ci: CanvasItem) -> void:
	_boko(ci, Vector2.ZERO, _actor_squash)


func _paint_pointer(ci: CanvasItem) -> void:
	_arrow(ci, Vector2.ZERO, 0.0)


## 맨 위(노드 좌표): 범주 색 액자 테두리 + 꼬리표
func _paint_top(ci: CanvasItem) -> void:
	var area := Rect2(Vector2.ZERO, size if size.x > 1.0 else ART_SIZE)
	var hc: bool = BlockView.is_high_contrast(self)
	BlockView.outline(ci, area, _ink() if hc else _chip, FRAME_PX, FRAME_RADIUS)
	var lay: Dictionary = ribbon_layout()
	var line: TextLine = lay["line"] as TextLine
	if line == null:
		return
	var tag: Rect2 = lay["tag"]
	ci.draw_style_box(BlockView.box(BlockView.pal(self, &"brand_blue"), _ink(), 10.0, 0.0, 3.0 if hc else 0.0), tag)
	line.draw(ci.get_canvas_item(), tag.position + (tag.size - Vector2(line.get_line_width(), line.get_size().y)) * 0.5, BlockView.pal(self, &"paper"))


## 보코 옆모습(앞 = +x): 배낭 · 깃발 · 다리 · 둥근 몸 · 볕 · 얼굴판 · 눈 · 볼 · 웃는 입 · 팔 · 탐험 모자. foot = 발바닥 가운데
func _boko(ci: CanvasItem, foot: Vector2, squash: float) -> void:
	var w: float = BOKO_W / sqrt(maxf(squash, 0.1))
	var h: float = BOKO_H * squash
	var body := Rect2(foot + Vector2(-w * 0.5, -h), Vector2(w, h * 0.88))
	var line: Color = LowPolyPalette.BOKO_EYE
	var pole_base: Vector2 = body.position + Vector2(-w * 0.04, h * 0.30)
	var pole_top: Vector2 = pole_base + Vector2(-h * 0.10, -h * 0.52)
	ci.draw_line(pole_base, pole_top, line, 3.0, true)                                                     # 등 깃대
	ci.draw_colored_polygon(PackedVector2Array([pole_top, pole_top + Vector2(-19.0, 6.0), pole_top + Vector2(-2.5, 14.0)]), LowPolyPalette.BOKO_POUCH)
	_round_rect(ci, Rect2(body.position + Vector2(-w * 0.15, h * 0.26), Vector2(w * 0.34, h * 0.46)), 8.0, LowPolyPalette.BOKO_POUCH)          # 배낭
	_round_rect(ci, Rect2(body.position + Vector2(-w * 0.15, h * 0.26), Vector2(w * 0.34, h * 0.12)), 5.0, LowPolyPalette.BOKO_POUCH.darkened(0.18))
	for leg: float in [-0.27, 0.08]:
		_round_rect(ci, Rect2(foot + Vector2(w * leg, -h * 0.20), Vector2(w * 0.20, h * 0.20)), 5.0, LowPolyPalette.BOKO_SHOE)
	_round_rect(ci, body, 23.0, LowPolyPalette.BOKO_BODY.darkened(0.14))                                    # 아래쪽 그늘
	_round_rect(ci, Rect2(body.position, body.size - Vector2(0.0, h * 0.07)), 23.0, LowPolyPalette.BOKO_BODY)
	_round_rect(ci, Rect2(body.position + Vector2(w * 0.10, h * 0.20), Vector2(w * 0.10, h * 0.22)), 4.0, LowPolyPalette.BOKO_BODY.lightened(0.28))   # 볕
	var plate := Rect2(body.position + Vector2(w * 0.36, h * 0.22), Vector2(w * 0.60, h * 0.42))
	_round_rect(ci, plate, 13.0, LowPolyPalette.BOKO_FACE)
	for side: float in [0.30, 0.76]:
		var eye: Vector2 = plate.position + Vector2(plate.size.x * side, plate.size.y * 0.42)
		ci.draw_circle(eye, 4.4, LowPolyPalette.BOKO_EYE, true, -1.0, true)
		ci.draw_circle(eye + Vector2(1.3, -1.5), 1.5, Color.WHITE, true, -1.0, true)
	for cheek: float in [0.14, 0.90]:
		ci.draw_circle(plate.position + Vector2(plate.size.x * cheek, plate.size.y * 0.70), 3.2, LowPolyPalette.BOKO_CHEEK, true, -1.0, true)
	ci.draw_arc(plate.position + Vector2(plate.size.x * 0.53, plate.size.y * 0.60), 4.6, 0.35, PI - 0.35, 8, LowPolyPalette.BOKO_EYE, 2.4, true)
	_round_rect(ci, Rect2(body.position + Vector2(w * 0.24, h * 0.56), Vector2(w * 0.17, h * 0.24)), 6.0, LowPolyPalette.BOKO_LIMB)           # 팔
	var cap := Rect2(body.position + Vector2(w * 0.10, -h * 0.13), Vector2(w * 0.76, h * 0.27))             # 탐험 모자(앞챙)
	_round_rect(ci, cap, 12.0, LowPolyPalette.BOKO_HAT)
	_round_rect(ci, Rect2(Vector2(cap.position.x - 3.0, cap.end.y - 7.0), Vector2(w * 1.02, 8.0)), 4.0, LowPolyPalette.BOKO_BRIM)


func _round_rect(ci: CanvasItem, r: Rect2, radius: float, c: Color) -> void:
	ci.draw_style_box(BlockView.box(c, c, minf(radius, minf(r.size.x, r.size.y) * 0.5), 0.0), r)


## 보석: 밝은 윗면 + 두 면(볕 · 그늘)
func _diamond(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	var top := c + Vector2(0.0, -r)
	var low := c + Vector2(0.0, r)
	ci.draw_colored_polygon(PackedVector2Array([top, c + Vector2(r * 0.8, -r * 0.15), low, c + Vector2(-r * 0.8, -r * 0.15)]), col)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0.0, -r * 0.15), c + Vector2(r * 0.8, -r * 0.15), low]), col.darkened(0.2))
	ci.draw_colored_polygon(PackedVector2Array([top, c + Vector2(0.0, -r * 0.15), c + Vector2(-r * 0.8, -r * 0.15)]), col.lightened(0.45))


## 방향 화살(머리 위 — 위에서 본 바라보는 쪽: angle 0 = 앞 +x, 화면 좌표라 + = 시계 방향 = 오른쪽 돌기). 흰 테두리 + 묶음 색
func _arrow(ci: CanvasItem, c: Vector2, angle: float) -> void:
	var d := Vector2.RIGHT.rotated(angle)
	var n := Vector2(-d.y, d.x)
	for pass_no: int in range(2):
		var g: float = 3.0 if pass_no == 0 else 0.0
		var tone: Color = _ink() if pass_no == 0 else (BlockView.pal(self, &"brand_yellow"))
		ci.draw_colored_polygon(PackedVector2Array([c - d * (20.0 + g) + n * (5.0 + g), c + d * 2.0 + n * (5.0 + g), c + d * (2.0 - g) + n * (14.0 + g * 1.6),
				c + d * (22.0 + g * 1.5), c + d * (2.0 - g) - n * (14.0 + g * 1.6), c + d * 2.0 - n * (5.0 + g), c - d * (20.0 + g) - n * (5.0 + g)]), tone)


## (CR-ED-7) 꼬리표 자리(노드 좌표): {font_size, tag: 알약 사각형, text_width: 그리는 글 폭(줄임표 뒤), trimmed: 글이 자리보다 길어 줄였나, line: TextLine | null(글 없음)}.
## 오른쪽 위 안쪽 — 액자 밖으로 나가지 않는다
func ribbon_layout() -> Dictionary:
	var area: Vector2 = size if size.x > 1.0 and size.y > 1.0 else ART_SIZE
	var fs: int = RIBBON_MIN_FONT
	if is_inside_tree() and has_theme_font_size(&"font_size", &"CaptionLabel"):
		fs = maxi(RIBBON_MIN_FONT, get_theme_font_size(&"font_size", &"CaptionLabel"))
	var f: Font = get_theme_default_font()
	var line: TextLine = null
	var text_w: float = 0.0
	var trimmed: bool = false
	var room: float = maxf(1.0, area.x - 2.0 * (RIBBON_INSET + RIBBON_PAD))
	if f != null and not _ribbon_text.is_empty():
		line = TextLine.new()
		line.add_string(_ribbon_text, f, fs)
		text_w = line.get_line_width()
		if text_w > room:
			line.width = room
			line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			trimmed = true
			text_w = line.get_line_width()
	var tag_size := Vector2(text_w + 2.0 * RIBBON_PAD, float(fs) + 10.0)
	return {"font_size": fs, "tag": Rect2(Vector2(area.x - RIBBON_INSET - tag_size.x, RIBBON_INSET), tag_size), "text_width": text_w, "trimmed": trimmed, "line": line}


## 한 바퀴 동안 점 · 소품 · 화살이 지나는 자리(노드 좌표 — 꼬리표와 겹치지 않는지 시험이 본다)
func moving_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	var k: Transform2D = fit_transform(size)
	if _kind == &"repeat" or _kind == &"wait":
		for i: int in range(3):
			out.append(k * Rect2(_dot_at(i) - Vector2(9.0, 9.0), Vector2(18.0, 18.0)))
	var keep: float = _phase
	for step: int in range(24):
		_phase = float(step) / 24.0
		_apply_pose()
		if _prop.visible:
			var r: Rect2 = Rect2(0.0, 0.0, 48.0, 32.0) if _kind == &"think" else Rect2(-17.0, -17.0, 34.0, 34.0)
			out.append(k * Rect2(_prop.position + r.position * _prop.scale, r.size * _prop.scale))
		if _pointer.visible:
			out.append(k * (Transform2D(_pointer.rotation, _pointer.position) * Rect2(-23.0, -19.0, 50.0, 38.0)))
	_phase = keep
	_apply_pose()
	return out


func _ink() -> Color:
	return BlockView.pal(self, &"ink")


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		_redraw_all()                                                  # 색 묶음(고대비) · 리본 글 크기(글자 크게)
	elif what == NOTIFICATION_RESIZED:
		_scene.transform = fit_transform(size)                          # 층 = 장면 좌표 — 노드 크기를 따라감(이 노드는 엔진이 다시 그림)
		_top.queue_redraw()                                             # 리본 = 노드 좌표


## 노드 크기 → 장면(ART_SIZE 좌표) 맞춤 변환: 같은 비율로 줄이거나 늘려 가운데(크기가 없으면 그대로). 카드 칸(예 240 × 160)에 그대로 넣을 수 있다 —
## 작게 쓰려면 custom_minimum_size를 부르는 쪽이 바꾼다(기본 ART_SIZE)
static func fit_transform(area: Vector2) -> Transform2D:
	if area.x <= 1.0 or area.y <= 1.0:
		return Transform2D.IDENTITY
	var k: float = minf(area.x / ART_SIZE.x, area.y / ART_SIZE.y)
	return Transform2D(0.0, Vector2(k, k), 0.0, (area - ART_SIZE * k) * 0.5)


static func _ease(x: float) -> float:
	return x * x * (3.0 - 2.0 * x)
