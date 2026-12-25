class_name BoardShade
extends RefCounted
## (그림 다듬기 — D-193) 판 위의 부드러운 그늘 — 실시간 그림자를 끈 품질(낮음)에서도 높이와 "붙어 있음"이 보이게.
##   · 층 그늘(static_mesh) = 옆 칸이 더 높으면(높이 단 · 벽) 낮은 칸의 그 변을 따라 옅어지는 띠. 해가 왼쪽 앞에서 비추므로 오른쪽 · 뒤쪽 칸의 띠가 더 넓고 짙다
##     (SceneLook.SUN_DIRECTION). 판마다 메시 하나.
##   · 발밑 그늘(blob_mesh) = 서 있거나 떠 있는 물건 밑의 둥근 그늘. BoardPresenter가 MultiMesh 하나로 그린다(물건 수와 상관없이 draw call 1).
## 재질 = 팔레트의 접지 그림자(정점 알파). 색은 검정이 아니라 푸른 그늘.

const LIFT: float = 0.010                          # 윗면 무늬(PATTERN_LIFT × 3)보다 위
const INK: Color = Color(0.08, 0.10, 0.26)
const SIDE_ALPHA: float = 0.20
const CAST_ALPHA: float = 0.34
const BLOB_ALPHA: float = 0.34


## 층 그늘 메시(그늘이 없으면 null)
static func static_mesh(view: BoardView, p: LowPolyPalette) -> ArrayMesh:
	var pos := PackedVector3Array()
	var col := PackedColorArray()
	var size: Vector2i = view.get_board_size()
	for z: int in range(size.y):
		for x: int in range(size.x):
			var c := Vector2i(x, z)
			var kind: StringName = view.get_tile(c)
			if kind == BoardView.VOID_TILE or kind == &"wall":
				continue
			var here: float = view.cell_top(c).y - (LowPolyPuzzle.WATER_DROP if kind == &"water" else 0.0)
			for side: Vector2i in [Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT, Vector2i.UP]:
				var n: Vector2i = c + side
				var what: StringName = view.get_tile(n)
				if what == BoardView.VOID_TILE:
					continue
				var rise: float = view.cell_top(n).y + (LowPolyPuzzle.WALL_RISE if what == &"wall" else 0.0) - here
				if rise < 0.12:
					continue
				var cast: bool = side == Vector2i.LEFT or side == Vector2i.DOWN          # 해 쪽 이웃이 높다 → 그림자가 이 칸으로
				_strip(pos, col, view.cell_top(c) * Vector3(1, 0, 1) + Vector3(0.0, here + LIFT, 0.0), side, clampf(rise * (0.62 if cast else 0.30), 0.10, 0.62 if cast else 0.22),
						CAST_ALPHA if cast else SIDE_ALPHA)
	return _commit(pos, col, p)


## 칸의 side 변에서 안쪽으로 wide만큼 옅어지는 띠
static func _strip(pos: PackedVector3Array, col: PackedColorArray, at: Vector3, side: Vector2i, wide: float, alpha: float) -> void:
	var out := Vector3(float(side.x), 0.0, float(side.y))
	var along := Vector3(-out.z, 0.0, out.x) * (LowPolyPuzzle.TILE_SIZE * 0.5 - 0.02)
	var edge: Vector3 = at + out * (LowPolyPuzzle.TILE_SIZE * 0.5 - 0.02)
	var inner: Vector3 = edge - out * wide
	var dark := Color(INK, alpha)
	var clear := Color(INK, 0.0)
	pos.append_array(PackedVector3Array([edge - along, inner - along * 0.94, edge + along, edge + along, inner - along * 0.94, inner + along * 0.94]))
	col.append_array(PackedColorArray([dark, clear, dark, dark, clear, clear]))


## 발밑 그늘 하나(반지름 1 — 가운데 짙고 가장자리 0)
static func blob_mesh(p: LowPolyPalette) -> ArrayMesh:
	var pos := PackedVector3Array()
	var col := PackedColorArray()
	const N: int = 14
	var dark := Color(INK, BLOB_ALPHA)
	var soft := Color(INK, BLOB_ALPHA * 0.72)
	var clear := Color(INK, 0.0)
	for i: int in range(N):
		var a := Vector3(cos(TAU * float(i) / float(N)), 0.0, sin(TAU * float(i) / float(N)))
		var b := Vector3(cos(TAU * float(i + 1) / float(N)), 0.0, sin(TAU * float(i + 1) / float(N)))
		pos.append_array(PackedVector3Array([Vector3.ZERO, a * 0.62, b * 0.62, a * 0.62, a, b * 0.62, b * 0.62, a, b]))
		col.append_array(PackedColorArray([dark, soft, soft, soft, clear, soft, soft, clear, clear]))
	return _commit(pos, col, p)


static func _commit(pos: PackedVector3Array, col: PackedColorArray, p: LowPolyPalette) -> ArrayMesh:
	if pos.is_empty():
		return null
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pos
	arrays[Mesh.ARRAY_COLOR] = col
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, p.contact_material())
	return mesh
