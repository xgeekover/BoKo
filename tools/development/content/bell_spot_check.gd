extends SceneTree
## 바람방울 자리 점검(P6-C — 허브 수집품 `hub.collectibles`, DATA_MODEL v0.7.15 §8.2.2). **실제 셸**(project.godot 메인 씬 — App이 부팅)을
## 개발 인수 `--only-module=<id> --start=hub --dev-save --unlock-all`로 그 월드 허브까지 띄우고(배치기 hub.props가 붙인 충돌까지 다 선 뒤),
## world.json `hub.collectibles`의 마커마다 **물리 질의**로 본다. 게임 노드는 읽기만 한다(노드 경로 · 공개 메서드 · 공개 속성 — 자동 대리 점검과
## 같은 규칙, 계층 규칙 R-1·R-2: tools는 presentation 클래스 이름·경로를 쓰지 않는다 — 보코 몸은 보코 노드의 캡슐을 읽고, 점프·기울기는 정본 사본).
##
## 판정(정적 — 보코를 실제로 걷게 하지 않는다. 걸어서 줍는 실측은 P6-D 자동 대리 점검 「바람방울 32」 몫):
##   ① marker_found — 마커 경로가 허브 씬에 있고 Node3D 계열
##   ② bell_clear — 마커 자리(방울 고리)에 반지름 BELL_R 구가 보코 충돌 층(보코 collision_mask)과 겹치지 않음(벽·바위 속에 묻히지 않음)
##   ③ stand — 마커 아래 수평 PICK_H m 안에 **보코가 설 수 있는 면**(기울기 ≤ 보코 FLOOR_MAX_ANGLE_DEG · 보코 캡슐이 들어감)이 있고
##      마커 높이 − 그 면 높이가 [PICK_V_MIN, PICK_V_MAX](선 채로 손이 닿는 높이 — 줍기 거리 규칙은 P6-EX가 정한다: 메모 변경 요청)
##   ④ reachable — 그 면이 **보코 시작 자리에서 걸어서 닿는 면**: 0.5 m 칸 격자의 서는 면(칸마다 위에서 아래로 여러 층)을 마디로,
##      걷기(높이 차 ≤ STEP_HEIGHT, 가운데 캡슐 비었음) · 내려서기(낭떠러지 ≤ DROP_MAX) · 점프(오름 ≤ JUMP_UP · 수평 ≤ JUMP_H —
##      머리 위와 궤적 가운데 캡슐 비었음)를 가지로 한 넓이 우선 탐색. 낙하 한계(FallLimit) 아래 면은 뺀다.
##   ⑤ under — 마커 **바로 밑**(수평 UNDER_H m 안)의 걸어서 닿는 면에 서면 마커 − 발 높이가 PICK_V_MIN보다 작은 곳이 없음
##      (비탈·턱에 걸친 방울: 아이가 방울 밑으로 걸어가면 발이 높이 창 위로 올라 안 주워진다 — P6-I0 CQ-3. 줍기 규칙 = Core
##      허브 방울: 수평 ≤ 0.8 m · 마커 − 발 ∈ [0.3, 1.8] m). 마커보다 UNDER_ABOVE m 넘게 높은 면(다른 층 지붕 등)은 보지 않는다.
##   막힘 감시와 같은 몸(캡슐 반지름·키·STEP_HEIGHT) · 같은 충돌 층을 쓴다. 수치는 보수적으로(점프 1.1 m → 오름 0.9 m 등).
## 상태: `--state=initial`(빈 개발 저장 — 처음 들어간 허브: `visible_when`이 있는 방울은 "숨김"으로 건너뜀) ·
##   `--state=final`(map.order 모든 월드를 ★3으로 끝낸 개발 저장 — 허브 변화가 다 된 허브: 모든 방울을 본다).
##
## 실행(격리 HOME 권장 — 개발 저장 user://dev/를 쓴다):
##   godot --headless --path . --script res://tools/development/content/bell_spot_check.gd -- --module=<id> --state=initial|final \
##     --only-module=<id> --start=hub --dev-save --unlock-all [--no-deps] [--dump=<json 파일>] [--probe=x,z;x,z…] [--half=40]
##   (`--only-module` 등은 셸 조립 개발 인수 — 이 도구 인수와 같은 줄에 둔다. W2 이후 월드는 `--no-deps`가 필요할 수 있다)
## 출력: 방울마다 `BELL <json>` · `--probe` 칸마다 `BELL_PROBE <json>`(그 칸 서는 면 높이와 닿음) · 끝 줄
##   `BELL_SPOT RESULT: PASS|FAIL module=<id> state=<s> bells=<n> checked=<c> hidden=<h> problems=<p> nodes=<마디> reached=<닿은 마디>` → 0 | 1.
##   `--dump` = 닿는 마디 목록(x · y · z) JSON — 자리 고르기용.

const P4Main = preload("res://tools/development/auto_playcheck/p4_main.gd")
const DEV_SAVE_ROOT: String = "user://dev/"
const MODULES_ROOT: String = "res://modules"
const CELL: float = 0.5
const TOP_Y: float = 30.0
const BELL_R: float = 0.25
const PICK_H: float = 0.8           # m — 방울 마커에서 서는 면까지 수평
const PICK_V_MIN: float = 0.3       # m — 마커가 서는 면보다 이만큼 위
const PICK_V_MAX: float = 1.8       # m — 보코 키 1.2 + 팔 여유(점프 없이 선 채로)
const UNDER_H: float = 0.5          # m — "바로 밑"(이 안에서 선 자리는 모두 높이 창 아래쪽을 지켜야 한다)
const UNDER_ABOVE: float = 1.0      # m — 마커보다 이만큼 넘게 높은 면은 바로 밑으로 보지 않는다
const JUMP_UP: float = 0.9          # m — 점프 1.1 m보다 낮게
const JUMP_H: float = 1.5           # m — 점프로 건너는 수평(걷기 3 m/s × 체공) 보수
const DROP_MAX: float = 3.5         # m — 내려서기(낙하 복귀 한계보다 높은 면만 마디)
const WAIT_SEC: float = 90.0
const FLOOR_MAX_ANGLE_DEG: float = 46.0   # 정본 사본(GAME_DESIGN §4.1.2 — 이보다 가파르면 벽)

var _args: Dictionary = {}
var _main: Node = null
var _hub: Node3D = null
var _player: CharacterBody3D = null
var _content: Node3D = null
var _space: PhysicsDirectSpaceState3D = null
var _mask: int = 1
var _exclude: Array[RID] = []
var _radius: float = 0.3
var _center_y: float = 0.75
var _step: float = 0.3
var _floor_ny: float = 0.69
var _capsule: CapsuleShape3D = null
var _fall_y: float = -4.0
var _half: float = 40.0
var _n: int = 0
var _nodes: PackedVector3Array = PackedVector3Array()
var _cell_nodes: Dictionary = {}      # Vector2i → PackedInt32Array
var _reached: PackedByteArray = PackedByteArray()


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			var k: String = a.substr(2, a.find("=") - 2)
			_args[k] = a.substr(a.find("=") + 1)
	var module_id: String = String(_args.get("module", ""))
	var state: String = String(_args.get("state", "initial"))
	if module_id.is_empty() or not ["initial", "final"].has(state):
		print("BELL_SPOT RESULT: FAIL reason=bad_args module=%s state=%s" % [module_id, state])
		quit(2)
		return
	_half = float(String(_args.get("half", "40")))
	if state == "final":
		P4Main.seed_worlds_done(DEV_SAVE_ROOT, int(Time.get_unix_time_from_system()), 99)
	var main_path: String = String(ProjectSettings.get_setting("application/run/main_scene", ""))
	var packed: PackedScene = load(main_path) as PackedScene
	if packed == null:
		print("BELL_SPOT RESULT: FAIL reason=main_scene_not_loadable")
		quit(2)
		return
	_main = packed.instantiate()
	root.add_child(_main)
	current_scene = _main
	_run.call_deferred(module_id, state)


func _run(module_id: String, state: String) -> void:
	var ok: bool = await _wait_hub()
	if not ok:
		print("BELL_SPOT RESULT: FAIL reason=hub_not_entered module=%s state=%s" % [module_id, state])
		quit(1)
		return
	var world: Dictionary = _read_json("%s/%s/world.json" % [MODULES_ROOT, module_id])
	var bells: Array = ((world.get("hub", {}) as Dictionary).get("collectibles", []) as Array)
	_read_body()
	var fl: Node3D = _content.find_child("FallLimit", true, false) as Node3D
	_fall_y = fl.global_position.y if fl != null else _player.global_position.y - 4.0
	_build_nodes()
	var start: int = _nearest_node(_player.global_position, 1.0)
	_flood(start)
	var reached_count: int = 0
	for i: int in range(_reached.size()):
		reached_count += int(_reached[i])
	var problems: int = 0
	var checked: int = 0
	var hidden: int = 0
	for b: Variant in bells:
		var row: Dictionary = _check_bell(b as Dictionary, state)
		print("BELL " + JSON.stringify(row))
		if bool(row.get("hidden", false)):
			hidden += 1
			continue
		checked += 1
		if not (row["problems"] as Array).is_empty():
			problems += 1
	for spec: String in String(_args.get("probe", "")).split(";", false):
		var xz: PackedStringArray = spec.split(",")
		if xz.size() == 2:
			print("BELL_PROBE " + JSON.stringify(_probe(float(xz[0]), float(xz[1]))))
	if _args.has("dump"):
		var pts: Array = []
		for i: int in range(_nodes.size()):
			if _reached[i] == 1:
				var p: Vector3 = _nodes[i]
				pts.append([snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)])
		var f: FileAccess = FileAccess.open(String(_args["dump"]), FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify({"module": module_id, "state": state, "cell": CELL, "start": _vec(_player.global_position),
					"fall_y": _fall_y, "reached": pts}))
			f.close()
	var result: String = "PASS" if problems == 0 and start >= 0 else "FAIL"
	print("BELL_SPOT RESULT: %s module=%s state=%s bells=%d checked=%d hidden=%d problems=%d nodes=%d reached=%d" % [
			result, module_id, state, bells.size(), checked, hidden, problems, _nodes.size(), reached_count])
	quit(0 if result == "PASS" else 1)


# ================================================================================================ 허브 기다리기 · 몸
func _wait_hub() -> bool:
	var croot: Node = _main.call(&"content_root") as Node
	var input_mgr: Node = _main.call(&"input_manager") as Node
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(WAIT_SEC * 1000.0):
		await physics_frame
		_hub = null
		for c: Node in croot.get_children():
			if c is Node3D and c.has_method(&"get_player") and c.has_method(&"get_content"):
				_hub = c as Node3D
		if _hub == null or _hub.call(&"get_player") == null or _hub.call(&"get_content") == null:
			continue
		if input_mgr != null and not bool(input_mgr.call(&"is_explore_active")):
			continue
		_player = _hub.call(&"get_player") as CharacterBody3D
		_content = _hub.call(&"get_content") as Node3D
		for k: int in range(30):          # 배치기·허브 변화(충돌 켜고 끄기)가 다 선 뒤
			await physics_frame
		_space = _player.get_world_3d().direct_space_state
		return true
	return false


func _read_body() -> void:
	_mask = _player.collision_mask
	_exclude = [_player.get_rid()]
	# 보코 몸 = 보코 노드에 붙은 캡슐(CollisionShape3D)을 그대로 읽는다(크기 · 띄운 높이 — 막힘 감시·충돌과 같은 몸)
	for c: Node in _player.get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is CapsuleShape3D:
			_capsule = (c as CollisionShape3D).shape as CapsuleShape3D
			_center_y = (c as CollisionShape3D).position.y
			break
	if _capsule == null:
		_capsule = CapsuleShape3D.new()
		_capsule.radius = 0.3
		_capsule.height = 0.9
		_center_y = 0.75
	_radius = _capsule.radius
	_step = maxf(0.0, _center_y - _capsule.height * 0.5)
	_floor_ny = cos(deg_to_rad(FLOOR_MAX_ANGLE_DEG))


# ================================================================================================ 서는 면 격자
func _build_nodes() -> void:
	_n = int(round(_half * 2.0 / CELL))
	var rq := PhysicsRayQueryParameters3D.new()
	rq.collision_mask = _mask
	rq.exclude = _exclude
	rq.hit_back_faces = false
	for iz: int in range(_n):
		for ix: int in range(_n):
			var x: float = -_half + (float(ix) + 0.5) * CELL
			var z: float = -_half + (float(iz) + 0.5) * CELL
			var y: float = TOP_Y
			var ids := PackedInt32Array()
			for layer: int in range(6):
				rq.from = Vector3(x, y, z)
				rq.to = Vector3(x, _fall_y, z)
				var hit: Dictionary = _space.intersect_ray(rq)
				if hit.is_empty():
					break
				var p: Vector3 = hit["position"]
				var nrm: Vector3 = hit["normal"]
				if nrm.y >= _floor_ny and _body_clear(p):
					ids.append(_nodes.size())
					_nodes.append(p)
				y = p.y - 0.05
			if not ids.is_empty():
				_cell_nodes[Vector2i(ix, iz)] = ids
	_reached.resize(_nodes.size())
	_reached.fill(0)


func _cell_of(p: Vector3) -> Vector2i:
	return Vector2i(int(floor((p.x + _half) / CELL)), int(floor((p.z + _half) / CELL)))


func _body_clear(feet: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _capsule
	q.collision_mask = _mask
	q.exclude = _exclude
	q.margin = 0.02
	q.transform = Transform3D(Basis.IDENTITY, feet + Vector3(0.0, _center_y + 0.03, 0.0))
	return _space.intersect_shape(q, 1).is_empty()


func _flood(start: int) -> void:
	if start < 0:
		return
	var queue: Array[int] = [start]
	_reached[start] = 1
	var reach_cells: int = int(ceil(JUMP_H / CELL))
	while not queue.is_empty():
		var a: int = queue.pop_back()
		var pa: Vector3 = _nodes[a]
		var ca: Vector2i = _cell_of(pa)
		for dz: int in range(-reach_cells, reach_cells + 1):
			for dx: int in range(-reach_cells, reach_cells + 1):
				if dx == 0 and dz == 0:
					continue
				var ids: Variant = _cell_nodes.get(Vector2i(ca.x + dx, ca.y + dz))
				if ids == null:
					continue
				var adjacent: bool = absi(dx) <= 1 and absi(dz) <= 1
				for b: int in (ids as PackedInt32Array):
					if _reached[b] == 1:
						continue
					if _edge(pa, _nodes[b], adjacent):
						_reached[b] = 1
						queue.append(b)


func _edge(a: Vector3, b: Vector3, adjacent: bool) -> bool:
	var dy: float = b.y - a.y
	var dh: float = Vector2(b.x - a.x, b.z - a.z).length()
	var mid: Vector3 = (a + b) * 0.5
	if adjacent and absf(dy) <= _step:
		return _body_clear(Vector3(mid.x, maxf(a.y, b.y), mid.z))                       # 걷기
	if adjacent and dy < 0.0 and dy >= -DROP_MAX:
		return _body_clear(Vector3(b.x, a.y, b.z))                                      # 내려서기(앞으로 걸어 나가 떨어짐)
	if dy <= JUMP_UP and dh <= JUMP_H and dy >= -DROP_MAX:
		var apex: float = maxf(a.y, b.y) + 0.35
		return _body_clear(Vector3(a.x, a.y + minf(JUMP_UP, maxf(dy, 0.0) + 0.35), a.z)) \
				and _body_clear(Vector3(mid.x, apex, mid.z))                             # 점프
	return false


func _nearest_node(p: Vector3, max_dy: float) -> int:
	var best: int = -1
	var best_d: float = INF
	var c: Vector2i = _cell_of(p)
	for dz: int in range(-2, 3):
		for dx: int in range(-2, 3):
			var ids: Variant = _cell_nodes.get(Vector2i(c.x + dx, c.y + dz))
			if ids == null:
				continue
			for i: int in (ids as PackedInt32Array):
				var q: Vector3 = _nodes[i]
				if absf(q.y - p.y) > max_dy:
					continue
				var d: float = q.distance_to(p)
				if d < best_d:
					best_d = d
					best = i
	return best


# ================================================================================================ 방울 하나
func _check_bell(b: Dictionary, state: String) -> Dictionary:
	var marker: String = String(b.get("marker", ""))
	var row: Dictionary = {"id": b.get("collectible_id", ""), "marker": marker, "visible_when": b.get("visible_when") != null}
	var problems: Array = []
	row["problems"] = problems
	var node: Node = _content.get_node_or_null(NodePath(marker))
	if node == null or not (node is Node3D):
		problems.append("marker_missing" if node == null else "marker_not_node3d")
		return row
	var p: Vector3 = (node as Node3D).global_position
	row["pos"] = _vec(p)
	var q := PhysicsShapeQueryParameters3D.new()
	var sph := SphereShape3D.new()
	sph.radius = BELL_R
	q.shape = sph
	q.collision_mask = _mask
	q.exclude = _exclude
	q.transform = Transform3D(Basis.IDENTITY, p)
	if not _space.intersect_shape(q, 1).is_empty():
		problems.append("bell_buried")
	# 마커 아래 서는 면(수평 PICK_H 안 · 높이 창) 중 닿는 것
	var best: int = -1
	var best_any: int = -1
	var under_low: float = INF
	var c: Vector2i = _cell_of(p)
	var rc: int = int(ceil(PICK_H / CELL))
	for dz: int in range(-rc, rc + 1):
		for dx: int in range(-rc, rc + 1):
			var ids: Variant = _cell_nodes.get(Vector2i(c.x + dx, c.y + dz))
			if ids == null:
				continue
			for i: int in (ids as PackedInt32Array):
				var s: Vector3 = _nodes[i]
				var dv: float = p.y - s.y
				var dh: float = Vector2(s.x - p.x, s.z - p.z).length()
				if _reached[i] == 1 and dh <= UNDER_H and dv < PICK_V_MIN and dv > -UNDER_ABOVE:
					under_low = minf(under_low, dv)
				if dh > PICK_H or dv < PICK_V_MIN or dv > PICK_V_MAX:
					continue
				if best_any < 0 or absf(dv - 1.2) < absf(p.y - _nodes[best_any].y - 1.2):
					best_any = i
				if _reached[i] == 1 and (best < 0 or absf(dv - 1.2) < absf(p.y - _nodes[best].y - 1.2)):
					best = i
	if best_any < 0:
		problems.append("no_stand_surface")
	elif best < 0:
		problems.append("stand_not_reachable")
		row["stand"] = _vec(_nodes[best_any])
	else:
		row["stand"] = _vec(_nodes[best])
		row["height_above_stand"] = snappedf(p.y - _nodes[best].y, 0.01)
		row["reachable"] = true
	if under_low < INF:
		problems.append("under_too_low")
		row["under_min_rise"] = snappedf(under_low, 0.01)
	if state == "initial" and b.get("visible_when") != null:
		# 아직 숨은 방울: 판정하지 않고 "지금 걸어서 닿는가"만 참고로 적는다(안개·끊긴 다리가 막고 있으면 false)
		row["hidden"] = true
		row["reachable_now"] = bool(row.get("reachable", false))
		row.erase("reachable")
		problems.clear()
	return row


func _probe(x: float, z: float) -> Dictionary:
	var c: Vector2i = _cell_of(Vector3(x, 0.0, z))
	var out: Array = []
	for dz: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var ids: Variant = _cell_nodes.get(Vector2i(c.x + dx, c.y + dz))
			if ids == null:
				continue
			for i: int in (ids as PackedInt32Array):
				out.append({"p": _vec(_nodes[i]), "reached": _reached[i] == 1})
	return {"x": x, "z": z, "surfaces": out}


static func _vec(v: Vector3) -> Array:
	return [snappedf(v.x, 0.01), snappedf(v.y, 0.01), snappedf(v.z, 0.01)]


static func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v as Dictionary if v is Dictionary else {}
