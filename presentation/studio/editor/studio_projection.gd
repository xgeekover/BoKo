class_name StudioProjection
extends RefCounted
## 편집 카메라의 셈(STUDIO.md 1절 · 3.2절 — 정사영 · 정면(남쪽) · 60°). 순수 계산이라 그림이 없는 headless에서도 같은 값이다.
## 좌표 = 캔버스의 논리 px(3D SubViewport의 화소가 아니다 — 렌더 배율과 무관). 1 m = px. 세계 점 P의 자리 = origin + (P.x, P.z·sin60 − P.y·cos60) · px.
## 그래서 칸 하나의 윗면 = px × px·0.866인 사각형이고, 높이 h인 칸은 h·0.5·px만큼 위로 올라가 북쪽 칸을 그만큼 가린다.

const PITCH_DEG: float = 60.0
const SIN: float = 0.8660254037844386
const COS: float = 0.5
## 맨 윗줄(북쪽) 위로 솟는 것이 잘리지 않게 두는 몫(m, 화면 세로) — 2단 땅 위에 선 친구. 맨 아랫줄은 타일 옆면 한 단
const TOP_ROOM: float = 0.72
const BOTTOM_ROOM: float = BoardView.HEIGHT_STEP * COS
const CAMERA_DISTANCE: float = 20.0

var px: float = 64.0
var origin: Vector2 = Vector2.ZERO          # 칸 (0, 0)의 바닥(y = 0) 한가운데
var board_size: Vector2i = Vector2i.ONE
var tops: Dictionary = {}                   # Vector2i → 윗면 높이(m). 물 · 빈 곳은 0(뚫린 자리가 곧 그 칸)


## 판이 area 안에 다 들어가는 가장 큰 칸(1 m의 px)
static func fit_px(area: Vector2, size: Vector2i) -> float:
	return maxf(1.0, minf(area.x / float(size.x), area.y / (float(size.y) * SIN + TOP_ROOM + BOTTOM_ROOM)))


## 판의 화면 크기(위아래 몫 포함)
static func extent(size: Vector2i, at_px: float) -> Vector2:
	return Vector2(float(size.x), float(size.y) * SIN + TOP_ROOM + BOTTOM_ROOM) * at_px


## 판의 화면 사각형(extent)의 왼쪽 위를 at에 둔다
func place(at: Vector2, size: Vector2i, at_px: float) -> void:
	px = at_px
	board_size = size
	origin = at + Vector2(0.5, 0.5 * SIN + TOP_ROOM) * at_px


func read_tops(board: StudioBoard) -> void:
	tops.clear()
	board_size = board.get_size()
	for y: int in range(board_size.y):
		for x: int in range(board_size.x):
			var c := Vector2i(x, y)
			tops[c] = LowPolyPuzzle.WALL_RISE if board.tile_at(c) == &"wall" else float(board.height_at(c)) * BoardView.HEIGHT_STEP


func copy() -> StudioProjection:
	var p := StudioProjection.new()
	p.px = px
	p.origin = origin
	p.board_size = board_size
	p.tops = tops.duplicate()
	return p


func top_of(cell: Vector2i) -> float:
	return float(tops.get(cell, 0.0))


func point(world: Vector3) -> Vector2:
	return origin + Vector2(world.x, world.z * SIN - world.y * COS) * px


## 칸 윗면의 한가운데
func center_of(cell: Vector2i) -> Vector2:
	return point(Vector3(float(cell.x), top_of(cell), float(cell.y)))


func cell_px() -> Vector2:
	return Vector2(px, px * SIN)


## 칸 윗면의 사각형
func top_rect(cell: Vector2i) -> Rect2:
	return Rect2(center_of(cell) - cell_px() * 0.5, cell_px())


## 판 전체의 화면 사각형(윗면 + 아랫줄 옆면 + 위로 솟는 몫)
func board_rect() -> Rect2:
	return Rect2(origin - Vector2(0.5, 0.5 * SIN + TOP_ROOM) * px, extent(board_size, px))


## 누른 자리 → 보이는 윗면의 칸(없으면 null). 카메라에서 나간 선은 남쪽 위에서 북쪽 아래로 내려간다 → 같은 세로줄을 남쪽 칸부터 보며 처음 닿는 칸을 고른다.
## 솟은 칸의 앞면(남쪽 옆면)은 그 칸 자신의 자리이므로 그 칸이다. 맨 아랫줄의 땅 아래(y < 0 — 갈색 옆면)와 판 위 하늘은 없음
func pick(at: Vector2) -> Variant:
	var x: int = floori((at.x - origin.x) / px + 0.5)
	if x < 0 or x >= board_size.x:
		return null
	var v: float = (at.y - origin.y) / px
	for z: int in range(board_size.y - 1, -1, -1):
		var south: float = ((float(z) + 0.5) * SIN - v) / COS       # 칸의 남쪽 끝을 지날 때 선의 높이
		var north: float = ((float(z) - 0.5) * SIN - v) / COS
		if south < 0.0:
			return null
		if north <= top_of(Vector2i(x, z)):
			return Vector2i(x, z)
	return null


## 카메라 자리: 캔버스 사각형 view(3D 그림을 놓는 곳)의 한가운데가 카메라 한가운데가 되게
func camera_transform(view: Rect2) -> Transform3D:
	var at: Vector2 = (view.get_center() - origin) / px
	var basis := Basis(Vector3.RIGHT, -deg_to_rad(PITCH_DEG))
	return Transform3D(basis, basis.x * at.x - basis.y * at.y + basis.z * CAMERA_DISTANCE)


## 정사영 카메라의 세로 크기(m)
func camera_size(view: Rect2) -> float:
	return view.size.y / px
