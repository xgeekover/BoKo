class_name NewBlockArt
extends Control
## (P6-AR — GAME_DESIGN §5.3 "새 블록 카드(움직이는 미리보기 1회)" · NewBlockCard 머리 주석 "보코가 그 동작을 하는 반복 그림 · NEW 리본 = P6 연출")
## 새 블록 카드 그림: 작은 2D 보코(옆모습 — 산호색 몸 · 얼굴판 · 눈 · 등 주머니)가 그 블록의 동작을 LOOP_SEC마다 되풀이하는 장면 +
## 블록 범주 색 칩 + 오른쪽 위 비스듬한 리본(글자 = 부르는 쪽이 넣는다 — set_ribbon_text, 번역 키는 카드 쪽 몫. 비면 띠만).
## 동작 종류(kind_of — 블록 id 이름 규칙): step(앞·뒤로 한 칸) · turn(왼·오른 돌기 — 머리 위 방향 화살이 90° 돈다) · jump(높은 칸으로 뛰어오름) ·
##   wait(점 3개가 차례로 찬다) · interact(손을 뻗어 보석을 들어 올림) · repeat(작은 걸음 3번 + 횟수 점) · sense(앞 칸을 보고 "?" 말풍선) ·
##   think(머리 위에 그 범주 색 블록이 둥실 — 함수·변수·수·논리).
## 깜빡임 없음(모든 변화는 부드러운 이동·크기 — UI_UX_SPEC §7.7). 움직임 줄이기 = 동작 한가운데 멈춘 그림 한 장(STILL_PHASE — 움직이는 방향 화살 그대로).
## 그리는 것만 한다(입력 없음 — mouse_filter IGNORE). 카드에 붙이는 일은 NewBlockCard 소유자(P6-ED) 몫 — 메모 PHASE6_NOTES_AR 변경 요청.
## (P6-I0 — CR-ED-7) 리본은 장면 배율과 따로 **노드 좌표**에 그린다: 글 = 테마 CaptionLabel 크기(≥ 22 px — 글자 크게면 커짐, UX-R09), 띠 길이 = 글 폭 +
##   여백(노드 안에 들어가는 만큼 — 넘으면 줄임표, 띠·글이 노드 밖으로 나가지 않음 — 긴 번역·의사 로캘 xx). 색 = 테마 색 묶음(윤곽 `ink` · 리본 글 `paper` ·
##   리본 띠 = 보통 산호 분홍 / 고대비 `danger` — 흰 글자 8.0). ribbon_layout() = 그 자리(시험·진단).

const LOOP_SEC: float = 2.4
const STILL_PHASE: float = 0.45
const ART_SIZE := Vector2(320.0, 200.0)
const TILE_W: float = 84.0
const TILE_H: float = 18.0
const BOKO_W: float = 52.0
const BOKO_H: float = 48.0
const GROUND := Color("#7CCB5B")
const GROUND_SIDE := Color("#A0703F")
const GEM := Color("#5AD7E8")
const RIBBON := Color("#FF5D73")
const RIBBON_MIN_FONT: int = 22      # (CR-ED-7) 리본 글 최소(테마 최소 글 크기 — UX-R09)
const RIBBON_PAD: float = 8.0
const RIBBON_MIN_LEN: float = 96.0    # 글이 짧아도 띠는 이만큼(모서리 리본 모양)
const KINDS: Array[StringName] = [&"step", &"turn", &"jump", &"wait", &"interact", &"repeat", &"sense", &"think"]

var _block_id: StringName = &""
var _kind: StringName = &"think"
var _sign: float = 1.0
var _chip: Color = Color("#4FA8FF")
var _ribbon_text: String = ""
var _reduce_motion: bool = false
var _phase: float = 0.0


func _init() -> void:
	custom_minimum_size = ART_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_process(not _reduce_motion)


## block_id = Core 블록 id(예 &"move_forward"). category = 블록 범주(칩 색 — BlockStyles, 비면 동작 종류에서 고름)
func setup(block_id: StringName, category: StringName = &"") -> void:
	_block_id = block_id
	_kind = kind_of(block_id)
	_sign = -1.0 if String(block_id).ends_with("_backward") or String(block_id).ends_with("_left") else 1.0
	var cat: StringName = category if category != &"" else default_category(_kind)
	_chip = BlockStyles.fill_of(cat)
	_phase = STILL_PHASE if _reduce_motion else 0.0
	queue_redraw()


## 리본 글자(번역된 "NEW" — 부르는 쪽이 tr 해서 넣는다)
func set_ribbon_text(text: String) -> void:
	_ribbon_text = text
	queue_redraw()


func get_ribbon_text() -> String:
	return _ribbon_text


## 움직임 줄이기: 켜면 멈춘 그림 한 장(동작 한가운데), 끄면 처음부터 다시 돈다
func set_reduce_motion(on: bool) -> void:
	_reduce_motion = on
	_phase = STILL_PHASE if on else 0.0
	set_process(not on)
	queue_redraw()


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


func _process(delta: float) -> void:
	_phase = fposmod(_phase + delta / LOOP_SEC, 1.0)
	queue_redraw()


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


func _draw() -> void:
	var fit: Transform2D = fit_transform(size)
	draw_set_transform_matrix(fit)
	var s: Vector2 = ART_SIZE                                            # 장면은 늘 ART_SIZE 좌표 — 노드 크기에 맞춰 같은 비율로 줄이고 가운데(fit_transform)
	var p: Dictionary = pose_at(_phase)
	var base := Vector2(s.x * 0.5 - TILE_W, s.y * 0.72)                 # 첫 칸 윗면 왼쪽 끝
	# 땅 칸 3개(jump는 둘째 칸이 한 단 높다)
	for i: int in range(3):
		var raised: float = TILE_H * 1.4 if _kind == &"jump" and i >= 1 else 0.0
		var r := Rect2(base + Vector2(TILE_W * float(i) - TILE_W * 0.5, -raised), Vector2(TILE_W - 4.0, TILE_H))
		draw_rect(Rect2(r.position + Vector2(0.0, TILE_H), Vector2(r.size.x, TILE_H * 0.8 + raised)), GROUND_SIDE)
		draw_rect(r, GROUND)
	# 동작 소품 — 보코 출발 칸: 뛰기·되풀이 = 첫 칸(앞으로 나아간다), 그 밖 = 가운데 칸
	var start := base + Vector2(0.0 if _kind == &"jump" or _kind == &"repeat" else TILE_W, 0.0)
	var foot := start + Vector2(float(p["x"]) * TILE_W, -float(p["lift"]) * TILE_H * 1.4)
	match _kind:
		&"interact":
			var gem_at := start + Vector2(TILE_W * 0.55, -TILE_H * 0.6 - float(p["prop"]) * 46.0)
			_diamond(gem_at, 12.0, GEM)
		&"wait":
			for i: int in range(3):
				var on: bool = float(p["prop"]) * 3.0 > float(i) + 0.5
				var c := Vector2(foot.x - 20.0 + 20.0 * float(i), foot.y - BOKO_H - 34.0)
				draw_circle(c, 6.0, _ink() if on else Color(_ink(), 0.25))
		&"repeat":
			for i: int in range(3):
				var filled: bool = float(p["prop"]) * 3.0 > float(i) + 0.5
				draw_circle(Vector2(s.x * 0.5 - 22.0 + 22.0 * float(i), s.y * 0.14), 7.0, _chip if filled else Color(_chip, 0.3))
		&"sense":
			draw_rect(Rect2(start + Vector2(TILE_W - 30.0, -40.0), Vector2(28.0, 40.0)), Color("#8A8FA3"))
			_bubble(foot + Vector2(BOKO_W * 0.4, -BOKO_H - 26.0), float(p["prop"]))
		&"think":
			var top := foot + Vector2(-16.0, -BOKO_H - 40.0 - 6.0 * float(p["prop"]))
			draw_rect(Rect2(top, Vector2(32.0, 20.0)), _chip)
			draw_rect(Rect2(top + Vector2(10.0, -5.0), Vector2(12.0, 6.0)), _chip)
	_boko(foot, float(p["squash"]))
	if _kind == &"turn":
		_arrow(foot + Vector2(0.0, -BOKO_H - 24.0), float(p["arrow"]))
	elif _kind == &"step" or _kind == &"jump" or _kind == &"repeat":
		if _reduce_motion:
			_arrow(foot + Vector2(0.0, -BOKO_H - 24.0), 0.0 if _sign > 0.0 else PI)
	_chip_tab(Vector2(14.0, 14.0))
	_ribbon(s)


## 보코 옆모습(앞 = +x): 둥근 몸 · 얼굴판 · 눈 두 개 · 등 주머니 · 탐험 모자 · 등 깃대. foot = 발바닥 가운데
func _boko(foot: Vector2, squash: float) -> void:
	var w: float = BOKO_W / sqrt(maxf(squash, 0.1))
	var h: float = BOKO_H * squash
	var body := Rect2(foot + Vector2(-w * 0.5, -h), Vector2(w, h * 0.86))
	var pole_base: Vector2 = body.position + Vector2(w * 0.12, h * 0.1)
	var pole_top: Vector2 = pole_base + Vector2(-h * 0.32, -h * 0.42)
	draw_line(pole_base, pole_top, _ink(), 2.5, true)                                                        # 등 깃대(뒤로 45°)
	draw_colored_polygon(PackedVector2Array([pole_top, pole_top + Vector2(-12.0, 3.0), pole_top + Vector2(-3.0, 9.0)]), LowPolyPalette.BOKO_POUCH)
	draw_rect(Rect2(foot + Vector2(-w * 0.3, -h * 0.16), Vector2(w * 0.18, h * 0.16)), LowPolyPalette.BOKO_LIMB)
	draw_rect(Rect2(foot + Vector2(w * 0.1, -h * 0.16), Vector2(w * 0.18, h * 0.16)), LowPolyPalette.BOKO_LIMB)
	_round_rect(body, 12.0, LowPolyPalette.BOKO_BODY)
	draw_rect(Rect2(body.position + Vector2(-8.0, h * 0.3), Vector2(10.0, h * 0.34)), LowPolyPalette.BOKO_POUCH)  # 등 주머니
	var plate := Rect2(body.position + Vector2(w * 0.42, h * 0.16), Vector2(w * 0.5, h * 0.4))
	_round_rect(plate, 7.0, LowPolyPalette.BOKO_FACE)
	draw_circle(plate.position + Vector2(plate.size.x * 0.3, plate.size.y * 0.42), 3.4, LowPolyPalette.BOKO_EYE)
	draw_circle(plate.position + Vector2(plate.size.x * 0.76, plate.size.y * 0.42), 3.4, LowPolyPalette.BOKO_EYE)
	draw_arc(plate.position + Vector2(plate.size.x * 0.55, plate.size.y * 0.62), 4.0, 0.3, PI - 0.3, 6, LowPolyPalette.BOKO_EYE, 2.0, true)
	var cap := Rect2(body.position + Vector2(w * 0.12, -h * 0.12), Vector2(w * 0.7, h * 0.2))         # 탐험 모자(기본 — 앞챙)
	_round_rect(cap, 6.0, LowPolyPalette.BOKO_HAT)
	draw_rect(Rect2(Vector2(cap.end.x - 4.0, cap.end.y - 5.0), Vector2(w * 0.24, 5.0)), LowPolyPalette.BOKO_BRIM)


func _round_rect(r: Rect2, radius: float, c: Color) -> void:
	var rr: float = minf(radius, minf(r.size.x, r.size.y) * 0.5)
	draw_rect(Rect2(r.position + Vector2(rr, 0.0), Vector2(r.size.x - rr * 2.0, r.size.y)), c)
	draw_rect(Rect2(r.position + Vector2(0.0, rr), Vector2(r.size.x, r.size.y - rr * 2.0)), c)
	for corner: Vector2 in [Vector2(rr, rr), Vector2(r.size.x - rr, rr), Vector2(rr, r.size.y - rr), Vector2(r.size.x - rr, r.size.y - rr)]:
		draw_circle(r.position + corner, rr, c)


func _diamond(c: Vector2, r: float, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(0.0, -r), c + Vector2(r * 0.8, 0.0), c + Vector2(0.0, r), c + Vector2(-r * 0.8, 0.0)]), col)


## 방향 화살(머리 위 — 위에서 본 바라보는 쪽: angle 0 = 앞 +x, 화면 좌표라 + = 시계 방향 = 오른쪽 돌기)
func _arrow(c: Vector2, angle: float) -> void:
	var d := Vector2.RIGHT.rotated(angle)
	var n := Vector2(-d.y, d.x)
	var tail: Vector2 = c - d * 16.0
	var tip: Vector2 = c + d * 16.0
	draw_line(tail, tip, _ink(), 5.0, true)
	draw_colored_polygon(PackedVector2Array([tip + d * 8.0, tip + n * 8.0, tip - n * 8.0]), _ink())


func _bubble(c: Vector2, grow: float) -> void:
	var r: float = 15.0 * clampf(grow * 1.5, 0.0, 1.0)
	if r <= 0.5:
		return
	draw_circle(c, r, Color.WHITE)
	draw_arc(c, r, 0.0, TAU, 20, _ink(), 2.5, true)
	if r > 8.0:                                    # 물음 모양(글자가 아닌 그림 — 굽은 획 + 짧은 줄 + 점)
		var k: float = r / 15.0
		draw_arc(c + Vector2(0.0, -4.0) * k, 5.0 * k, PI * 1.1, PI * 2.45, 10, _ink(), 2.5, true)
		draw_line(c + Vector2(1.5, 1.0) * k, c + Vector2(0.0, 4.0) * k, _ink(), 2.5, true)
		draw_circle(c + Vector2(0.0, 8.5) * k, 1.8 * k, _ink())


## 블록 범주 색 칩(왼쪽 위 — 블록 모양 꼭지)
func _chip_tab(at: Vector2) -> void:
	draw_rect(Rect2(at, Vector2(44.0, 24.0)), _chip)
	draw_rect(Rect2(at + Vector2(12.0, -6.0), Vector2(16.0, 7.0)), _chip)


## 오른쪽 위 비스듬한 띠 리본 + 글자(있을 때만)
func _ribbon(_scene: Vector2) -> void:
	var lay: Dictionary = ribbon_layout()
	draw_set_transform_matrix(Transform2D.IDENTITY)                 # 노드 좌표(장면 배율과 따로 — 글이 작아지지 않게)
	draw_colored_polygon(lay["band"] as PackedVector2Array, _ribbon_fill())
	var line: TextLine = lay["line"] as TextLine
	if line != null:
		draw_set_transform_matrix(Transform2D(PI * 0.25, lay["mid"] as Vector2))
		line.draw(get_canvas_item(), Vector2(-line.get_line_width() * 0.5, -line.get_size().y * 0.5), BlockView.pal(self, &"paper"))
	draw_set_transform_matrix(fit_transform(size))


## (CR-ED-7) 리본 자리(노드 좌표): {font_size, band: 띠 다각형, mid: 글 가운데, length: 띠 가운데 줄 길이, text_width: 그리는 글 폭(줄임표 뒤),
## trimmed: 글이 띠보다 길어 줄였나, line: TextLine | null(글 없음·글꼴 없음)}. 띠 = 오른쪽 위 모서리를 45°로 가로지르는 띠(가운데 줄 x − y = W − m)
func ribbon_layout() -> Dictionary:
	var area: Vector2 = size if size.x > 1.0 and size.y > 1.0 else ART_SIZE
	var fs: int = RIBBON_MIN_FONT
	if is_inside_tree() and has_theme_font_size(&"font_size", &"CaptionLabel"):
		fs = maxi(RIBBON_MIN_FONT, get_theme_font_size(&"font_size", &"CaptionLabel"))
	var f: Font = get_theme_default_font()
	var line: TextLine = null
	var text_w: float = 0.0
	if f != null and not _ribbon_text.is_empty():
		line = TextLine.new()
		line.add_string(_ribbon_text, f, fs)
		text_w = line.get_line_width()
	var thick: float = float(fs) + RIBBON_PAD
	var half: float = thick * 0.5 * sqrt(2.0)                       # 띠 가장자리 줄까지(x − y 값의 차)
	var max_len: float = maxf(0.0, (minf(area.x, area.y) - half) * sqrt(2.0))   # 안쪽 가장자리가 노드 오른쪽 변 안에서 끝나는 길이까지
	var length: float = minf(maxf(text_w + 2.0 * RIBBON_PAD, RIBBON_MIN_LEN), max_len)
	var trimmed: bool = false
	if line != null and text_w > length - 2.0 * RIBBON_PAD:
		line.width = maxf(1.0, length - 2.0 * RIBBON_PAD)
		line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		trimmed = true
		text_w = line.get_line_width()
	var m: float = length / sqrt(2.0)
	var c: float = area.x - m
	var c_in: float = c - half
	var c_out: float = minf(c + half, area.x)
	var band := PackedVector2Array([Vector2(maxf(0.0, c_in), 0.0), Vector2(c_out, 0.0), Vector2(area.x, area.x - c_out),
			Vector2(area.x, minf(area.y, area.x - c_in))])
	return {"font_size": fs, "band": band, "mid": Vector2(area.x - m * 0.5, m * 0.5), "length": length, "text_width": text_w,
			"trimmed": trimmed, "line": line, "thickness": thick}


func _ink() -> Color:
	return BlockView.pal(self, &"ink")


func _ribbon_fill() -> Color:
	return BlockView.pal(self, &"danger") if BlockView.is_high_contrast(self) else RIBBON


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		queue_redraw()


## 노드 크기 → 장면(ART_SIZE 좌표) 맞춤 변환: 같은 비율로 줄이거나 늘려 가운데(크기가 없으면 그대로). 카드 칸(예 240 × 160)에 그대로 넣을 수 있다 —
## 작게 쓰려면 custom_minimum_size를 부르는 쪽이 바꾼다(기본 ART_SIZE)
static func fit_transform(area: Vector2) -> Transform2D:
	if area.x <= 1.0 or area.y <= 1.0:
		return Transform2D.IDENTITY
	var k: float = minf(area.x / ART_SIZE.x, area.y / ART_SIZE.y)
	return Transform2D(0.0, Vector2(k, k), 0.0, (area - ART_SIZE * k) * 0.5)


static func _ease(x: float) -> float:
	return x * x * (3.0 - 2.0 * x)
