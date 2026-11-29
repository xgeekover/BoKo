class_name GridMath
extends RefCounted
## 격자 칸 계산 (D-025, DATA_MODEL §1.4). 칸 = Vector2i(x, z), 원점 [0, 0] = 북서쪽 모서리,
## 보드 크기 size = Vector2i(가로 칸 수, 세로 칸 수). 순수·결정적 함수만 둔다.


## facing 쪽으로 steps 칸(음수면 반대 방향).
static func step(cell: Vector2i, facing: Dir.Facing, steps: int = 1) -> Vector2i:
	return cell + Dir.delta(facing) * steps


static func in_bounds(cell: Vector2i, size: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < size.x and cell.y < size.y


static func manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


## 상하좌우로 맞닿은 칸인가(대각선 아님).
static func is_adjacent(a: Vector2i, b: Vector2i) -> bool:
	return manhattan(a, b) == 1


## a에서 b로 한 칸 가는 방향. 맞닿지 않았으면 Result.failure(&"not_adjacent").
static func facing_towards(a: Vector2i, b: Vector2i) -> Result:
	if not is_adjacent(a, b):
		return Result.failure(BokoError.make(&"not_adjacent", "cells are not orthogonally adjacent"))
	var d: Vector2i = b - a
	for f: Dir.Facing in [Dir.Facing.N, Dir.Facing.E, Dir.Facing.S, Dir.Facing.W]:
		if Dir.delta(f) == d:
			return Result.success(f)
	return Result.failure(BokoError.make(&"not_adjacent", "cells are not orthogonally adjacent"))


## 행 우선 번호(z * 가로 + x). 범위 밖이면 -1.
static func cell_index(cell: Vector2i, size: Vector2i) -> int:
	if not in_bounds(cell, size):
		return -1
	return cell.y * size.x + cell.x


static func index_to_cell(index: int, size: Vector2i) -> Vector2i:
	if size.x <= 0:
		return Vector2i(-1, -1)
	return Vector2i(posmod(index, size.x), floori(float(index) / float(size.x)))


## JSON `Cell` = [x, z] (int 2개 — DATA_MODEL §1.3). ok → value = Vector2i.
static func parse_cell(v: Variant) -> Result:
	if typeof(v) != TYPE_ARRAY:
		return Result.failure(BokoError.make(&"bad_cell", "cell must be an array [x, z]"))
	var arr: Array = v
	if arr.size() != 2 or not Ids.is_json_int(arr[0]) or not Ids.is_json_int(arr[1]):
		return Result.failure(BokoError.make(&"bad_cell", "cell must be [int, int]"))
	return Result.success(Vector2i(Ids.to_json_int(arr[0]), Ids.to_json_int(arr[1])))


static func cell_to_array(cell: Vector2i) -> Array:
	return [cell.x, cell.y]
