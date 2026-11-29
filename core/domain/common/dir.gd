class_name Dir
extends RefCounted
## 방향 (D-025, DATA_MODEL §1.3·§1.4): N = −Z(Godot 정면), E = +X, S = +Z, W = −X.
## turn_right = 위에서 볼 때 시계 방향 N→E→S→W→N, turn_left는 반대.
## 방향 벡터(x, z 증분): N=(0,−1), E=(1,0), S=(0,1), W=(−1,0). JSON 표기는 "N"·"E"·"S"·"W".

enum Facing { N = 0, E = 1, S = 2, W = 3 }

const CODES: Array[String] = ["N", "E", "S", "W"]


static func turn_right(d: Facing) -> Facing:
	match d:
		Facing.N:
			return Facing.E
		Facing.E:
			return Facing.S
		Facing.S:
			return Facing.W
		_:
			return Facing.N


static func turn_left(d: Facing) -> Facing:
	match d:
		Facing.N:
			return Facing.W
		Facing.W:
			return Facing.S
		Facing.S:
			return Facing.E
		_:
			return Facing.N


static func opposite(d: Facing) -> Facing:
	return turn_right(turn_right(d))


## (x, z) 증분.
static func delta(d: Facing) -> Vector2i:
	match d:
		Facing.N:
			return Vector2i(0, -1)
		Facing.E:
			return Vector2i(1, 0)
		Facing.S:
			return Vector2i(0, 1)
		_:
			return Vector2i(-1, 0)


static func to_code(d: Facing) -> String:
	match d:
		Facing.N:
			return "N"
		Facing.E:
			return "E"
		Facing.S:
			return "S"
		_:
			return "W"


static func is_code(code: String) -> bool:
	return CODES.has(code)


## "N"·"E"·"S"·"W" → Facing. 모르는 값이면 fallback(호출자는 먼저 is_code()로 검증한다).
static func from_code(code: String, fallback: Facing = Facing.N) -> Facing:
	match code:
		"N":
			return Facing.N
		"E":
			return Facing.E
		"S":
			return Facing.S
		"W":
			return Facing.W
		_:
			return fallback


## 두 방향 사이 시계 방향 90° 회전 수(0~3). turn_right를 그 수만큼 하면 from → to.
static func quarter_turns(from: Facing, to: Facing) -> int:
	return posmod(int(to) - int(from), 4)
