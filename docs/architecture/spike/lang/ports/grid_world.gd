class_name GridWorld
extends WorldPort
## Pure domain class (no Node). Typed containers.

enum Dir { N, E, S, W }

var _tiles: Dictionary[Vector2i, StringName] = {}
var walls: Array[Vector2i] = []
static var created_count: int = 0

func _init(size: Vector2i) -> void:
	created_count += 1
	for x in size.x:
		for z in size.y:
			_tiles[Vector2i(x, z)] = &"ground"

func is_blocked(cell: Vector2i) -> bool:
	return walls.has(cell) or not _tiles.has(cell)

func tile_at(cell: Vector2i) -> StringName:
	return _tiles.get(cell, &"void")

func set_tile(cell: Vector2i, t: StringName) -> void:
	_tiles[cell] = t
	cell_changed.emit(cell, t)

static func step(cell: Vector2i, d: Dir) -> Vector2i:
	match d:
		Dir.N: return cell + Vector2i(0, -1)
		Dir.E: return cell + Vector2i(1, 0)
		Dir.S: return cell + Vector2i(0, 1)
		_: return cell + Vector2i(-1, 0)
