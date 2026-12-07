class_name OverlayMarks
extends Control
## BoardOverlay 아래층 그림(누를 수 없음 — P3-V): 보드 칸 위 2D 표시. 칸 → 오버레이 좌표는 화면이 준 투영(projector — 보드 카메라
## unproject_position을 BoardFrame 비율로, ARCHITECTURE §7.2)으로 구한다. 3D 비용 없음.
##   · 발자국 번호(§6.3 — 지나간 칸에 순번, 같은 칸을 다시 지나면 가장 최근 번호만): 흰 원 + 잉크 테두리 + 번호
##   · 실패 고리(§6.8 — mark_cells에 주황 고리(지름 0.9칸) + board_marker 아이콘): 고리 모양 + 아이콘 = 색만으로 구분하지 않음(§8)
##   · 힌트 별빛 고리(§6.10 highlight_cells): 점선 고리(실패 고리와 모양이 다름)
##   · (P3-J — R-β B7) 구름 발판 박자 구슬·4상태 예고(§6.15): 발판마다 칸 둘레에 period개 구슬(위에서 시계 방향 = 틱 순서, 구슬 j = 틱 mod period),
##     있음 = 꽉 찬 흰 원 · 없음 = 점선 빈 원(모양으로 구분 — 색 의존 없음), 지금 틱 구슬 = 노란 테두리, 다음 틱 구슬 = ▶. 상태(다음 틱 기준 예고) =
##     있음 · 곧 사라짐(점선 네모 + ⏳) · 없음(점선 구름 윤곽) · 곧 나타남(진한 윤곽). 규칙은 다시 만들지 않는다 — TimedPlatformRule.is_solid만
##     (지금 틱·다음 틱·구슬마다). 틱 = 디버거 StepInfo.tick(화면이 넣는다 — IDLE = 0).
## 투영이 없으면(3D 없는 시험·준비 전) 아무것도 그리지 않는다.

const ICON_DIR: String = "res://assets/ui/icons/ui/"
const NUMBER_R: float = 14.0
const RING_RATIO: float = 0.45            # 반지름 = 칸 한 변 × 0.45(지름 0.9칸)
const MIN_RING_R: float = 16.0

var _projector: Callable = Callable()     # func(cell: Vector2i) -> Vector2(오버레이 로컬). 못 구하면 Vector2(-1, -1) 같은 밖 좌표
var _path: Array[Dictionary] = []         # {cell, n}
var _rings: Array[Vector2i] = []
var _ring_icon: Texture2D = null
var _hint_cells: Array[Vector2i] = []
var _font: Font = null
var _clouds: Array[Dictionary] = []       # {id, cell, params} — 구름 발판(스테이지 정의 + StageSession.cloud_params())
var _tick: int = 0
var _hourglass: Texture2D = null
const MAX_BEADS: int = 8


func _init() -> void:
	name = "Marks"
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_font = get_theme_font(&"font", &"NumberLabel")


func set_projector(projector: Callable) -> void:
	_projector = projector
	queue_redraw()


func has_projector() -> bool:
	return _projector.is_valid()


## 지나간 길(ExecutionDebugger.get_path_cells() 순서) → 칸마다 가장 최근 순번
func set_path(cells: Array[Vector2i]) -> void:
	_path.clear()
	var last: Dictionary = {}
	for i: int in range(cells.size()):
		last[cells[i]] = i + 1
	for c: Variant in last.keys():
		_path.append({"cell": c as Vector2i, "n": int(last[c])})
	queue_redraw()


func get_path_numbers() -> Dictionary:
	var out: Dictionary = {}
	for p: Dictionary in _path:
		out[p["cell"]] = p["n"]
	return out


func set_failure_rings(cells: Array[Vector2i], marker: StringName) -> void:
	_rings = cells.duplicate()
	var path: String = ICON_DIR + "marker_" + String(marker) + ".svg"
	_ring_icon = load(path) as Texture2D if marker != &"" and ResourceLoader.exists(path) else null
	queue_redraw()


func get_failure_rings() -> Array[Vector2i]:
	return _rings.duplicate()


func set_hint_cells(cells: Array[Vector2i]) -> void:
	_hint_cells = cells.duplicate()
	queue_redraw()


## 구름 발판 목록(박자 구슬 — §6.15). 빈 목록 = 없음
func set_cloud_beads(clouds: Array[Dictionary]) -> void:
	_clouds = clouds.duplicate(true)
	queue_redraw()


## 지금 박자(BoardSnapshot.tick — 표현 기준 StepInfo.tick)
func set_tick(tick: int) -> void:
	if tick == _tick:
		return
	_tick = tick
	queue_redraw()


func get_tick() -> int:
	return _tick


## 4상태(다음 틱 기준 예고 — §6.15): &"solid" | &"vanishing"(지금 있고 다음 없음) | &"gone" | &"appearing"(지금 없고 다음 있음)
static func cloud_state(params: Dictionary, tick: int) -> StringName:
	var now: bool = TimedPlatformRule.is_solid(params, tick)
	var nxt: bool = TimedPlatformRule.is_solid(params, tick + 1)
	if now:
		return &"solid" if nxt else &"vanishing"
	return &"appearing" if nxt else &"gone"


## 구름마다 그릴 것(그리기와 시험이 같은 값): {id, cell, state, beads: [{solid, current, next}]} — 구슬 j = 틱 ≡ j (mod period)
func cloud_marks() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c: Dictionary in _clouds:
		var params: Dictionary = c.get("params", {})
		var pv: Variant = params.get("period", TimedPlatformRule.DEFAULT_PERIOD)
		var period: int = clampi(int(pv) if (typeof(pv) == TYPE_INT or typeof(pv) == TYPE_FLOAT) else TimedPlatformRule.DEFAULT_PERIOD, 1, MAX_BEADS)
		var beads: Array[Dictionary] = []
		for j: int in range(period):
			beads.append({"solid": TimedPlatformRule.is_solid(params, j), "current": posmod(_tick, period) == j,
					"next": posmod(_tick + 1, period) == j})
		out.append({"id": c.get("id", ""), "cell": c.get("cell", Vector2i.ZERO), "state": cloud_state(params, _tick), "beads": beads})
	return out


func clear_marks() -> void:
	_path.clear()
	_rings.clear()
	_ring_icon = null
	_hint_cells.clear()
	queue_redraw()


## 칸 가운데의 오버레이 좌표(투영 없음 = null)
func cell_point(cell: Vector2i) -> Variant:
	if not _projector.is_valid():
		return null
	var p: Variant = _projector.call(cell)
	return p as Vector2 if p is Vector2 else null


## 그 칸 한 변의 화면 길이(이웃 칸 가운데까지 — 원근 때문에 칸마다 다르다)
func cell_px(cell: Vector2i) -> float:
	var a: Variant = cell_point(cell)
	var b: Variant = cell_point(cell + Vector2i(1, 0))
	var c: Variant = cell_point(cell + Vector2i(0, 1))
	if a == null or b == null or c == null:
		return 0.0
	return minf((a as Vector2).distance_to(b as Vector2), (a as Vector2).distance_to(c as Vector2))


func _draw() -> void:
	if not _projector.is_valid():
		return
	_draw_clouds()
	for cell: Vector2i in _hint_cells:
		var p: Variant = cell_point(cell)
		if p != null:
			var r: float = maxf(MIN_RING_R, cell_px(cell) * RING_RATIO)
			_dashed_circle(p as Vector2, r, UiTokens.GLOW_STAR)
	for item: Dictionary in _path:
		var p2: Variant = cell_point(item["cell"] as Vector2i)
		if p2 == null:
			continue
		var at: Vector2 = p2 as Vector2
		draw_circle(at, NUMBER_R, UiTokens.PAPER)
		draw_arc(at, NUMBER_R, 0.0, TAU, 24, UiTokens.INK, 2.0, true)
		if _font != null:
			var txt: String = str(int(item["n"]))
			var fs: int = UiTokens.FONT_CAPTION
			var w: float = _font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			draw_string(_font, at + Vector2(-w * 0.5, fs * 0.35), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiTokens.INK)
	for cell2: Vector2i in _rings:
		var p3: Variant = cell_point(cell2)
		if p3 == null:
			continue
		var c: Vector2 = p3 as Vector2
		var rr: float = maxf(MIN_RING_R, cell_px(cell2) * RING_RATIO)
		draw_arc(c, rr + 2.0, 0.0, TAU, 40, UiTokens.PAPER, 8.0, true)
		draw_arc(c, rr, 0.0, TAU, 40, UiTokens.OOPS_ORANGE, 5.0, true)
		if _ring_icon != null:
			var s: float = 40.0
			draw_texture_rect(_ring_icon, Rect2(c + Vector2(rr * 0.6, -rr * 0.6 - s), Vector2(s, s)), false)


## 박자 구슬·4상태 예고(§6.15)
func _draw_clouds() -> void:
	for cm: Dictionary in cloud_marks():
		var cell: Vector2i = cm["cell"]
		var p: Variant = cell_point(cell)
		if p == null:
			continue
		var at: Vector2 = p as Vector2
		var px: float = maxf(32.0, cell_px(cell))
		var half: float = px * 0.42
		match StringName(cm["state"]):
			&"vanishing":
				_dashed_rect(Rect2(at - Vector2(half, half), Vector2(half, half) * 2.0), UiTokens.INK)
				if _hourglass == null:
					_hourglass = load(ICON_DIR + "marker_hourglass.svg") as Texture2D
				if _hourglass != null:
					draw_texture_rect(_hourglass, Rect2(at + Vector2(half * 0.3, -half - 26.0), Vector2(28.0, 28.0)), false)
			&"gone":
				_dashed_circle(at, half, Color(UiTokens.INK, 0.6))
			&"appearing":
				draw_arc(at, half, 0.0, TAU, 32, UiTokens.INK, 4.0, true)
		var beads: Array = cm["beads"]
		var n: int = beads.size()
		var ring: float = half + 4.0                                        # 칸 안쪽 둘레(이웃 구름 구슬과 겹치지 않게)
		for j: int in range(n):
			var b: Dictionary = beads[j]
			var ang: float = -PI * 0.5 + TAU * float(j) / float(n)          # 위에서 시계 방향(화면 y 아래 = 각 증가)
			var bp: Vector2 = at + Vector2(cos(ang), sin(ang)) * ring
			if bool(b["solid"]):
				draw_circle(bp, 7.0, UiTokens.PAPER)
				draw_arc(bp, 7.0, 0.0, TAU, 16, UiTokens.INK, 2.0, true)
			else:
				_dashed_circle_thin(bp, 7.0, UiTokens.INK)
			if bool(b["current"]):
				draw_arc(bp, 10.0, 0.0, TAU, 20, UiTokens.WARN_YELLOW, 4.0, true)
			if bool(b["next"]):
				var dir: Vector2 = Vector2(cos(ang), sin(ang))
				var tip: Vector2 = bp + dir * 18.0
				var side: Vector2 = Vector2(-dir.y, dir.x) * 6.0
				draw_colored_polygon(PackedVector2Array([tip, tip - dir * 10.0 + side, tip - dir * 10.0 - side]), UiTokens.INK)


func _dashed_rect(r: Rect2, color: Color) -> void:
	var pts: Array[Vector2] = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position]
	for i: int in range(4):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var n: int = 6
		for k: int in range(n):
			if k % 2 == 0:
				draw_line(a.lerp(b, float(k) / float(n)), a.lerp(b, float(k + 1) / float(n)), color, 3.0, true)


func _dashed_circle_thin(c: Vector2, r: float, color: Color) -> void:
	var n: int = 8
	for i: int in range(n):
		if i % 2 == 0:
			draw_arc(c, r, TAU * float(i) / float(n), TAU * float(i + 1) / float(n), 4, color, 2.0, true)


func _dashed_circle(c: Vector2, r: float, color: Color) -> void:
	var n: int = 16
	for i: int in range(n):
		if i % 2 == 0:
			draw_arc(c, r, TAU * float(i) / float(n), TAU * float(i + 1) / float(n), 6, color, 5.0, true)
