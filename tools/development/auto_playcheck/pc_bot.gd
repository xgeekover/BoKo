extends RefCounted
## [자동 대리 점검 — class_name 없음, preload로 쓴다] **무작위 봇**(PHASE2_AUTO_CHECK_BRIEF §2 02-5·12 — 씨앗 ≥ 3 × 게임 시간 10분).
## 걷기·달리기·점프·옆걸음·카메라(Q·R·오른쪽 끌기·휠)·E를 섞고, 끼이기 쉬운 자리(구석·나무 사이·계단 옆·좁은 틈 안·집 모서리·NPC 몸·
## 울타리·가장자리·턱·바위·경사·전망대)로 **치우쳐** 간다: 자리를 무게대로 고르고(RandomNumberGenerator — 씨앗 고정) → 길 찾기로 가며
## 가끔 점프·카메라 → 도착하면 RUB_MIN~RUB_MAX 초 비비기(그 자리 쪽으로 무작위 각도로 밀기·옆걸음·뒤돌기·점프·카메라·E·멈춤).
## 끼임 = pc_core 감시(이동 키 2 s 내내 수평 0.05 m 미만) → escape_probe(반대 키 2 s, 못 빠지면 끼임 + 스크린샷). 60 s마다 스크린샷.
## 모든 입력은 키·마우스 이벤트(pc_input.gd).

const PcCore = preload("res://tools/development/auto_playcheck/pc_core.gd")
const PcInput = preload("res://tools/development/auto_playcheck/pc_input.gd")

const RUB_MIN: float = 3.0
const RUB_MAX: float = 7.0
const SHOT_EVERY_TICKS: int = 3600

var c: PcCore = null
var rng := RandomNumberGenerator.new()
var spots: Array[Dictionary] = []
var visits: Dictionary = {}
var _next_shot: int = 0
var _seed_value: int = 0


func run(core: PcCore, seed_value: int, minutes: float) -> void:
	c = core
	_seed_value = seed_value
	rng.seed = seed_value
	_build_spots()
	c.event({"type": "bot_start", "seed": seed_value, "minutes": minutes, "spots": spots.size()})
	var end_tick: int = c.tick + roundi(minutes * 60.0 * PcCore.TICK_HZ)
	_next_shot = c.tick + SHOT_EVERY_TICKS
	# 두 NPC를 먼저(씨앗마다 순서가 다르다) — 02-12 "두 NPC 모두 E"
	var npc_spots: Array[Dictionary] = []
	for s: Dictionary in spots:
		if String(s.get("npc", "")) != "":
			npc_spots.append(s)
	if rng.randf() < 0.5:
		npc_spots.reverse()
	var queue: Array[Dictionary] = npc_spots.duplicate()
	while c.tick < end_tick:
		var spot: Dictionary = queue.pop_front() if not queue.is_empty() else _pick()
		await _visit(spot, end_tick)
	c.input.release_all()
	c.shot("bot_seed%d_end" % seed_value)
	c.event({"type": "bot_end", "seed": seed_value, "visits": visits})


func _visit(spot: Dictionary, end_tick: int) -> void:
	var nm: String = String(spot["name"])
	visits[nm] = int(visits.get(nm, 0)) + 1
	c.set_seg("bot:%s:travel" % nm, "02-5")
	var run: bool = rng.randf() < 0.5
	var stand: Vector3 = _resolve(spot["stand"])
	if bool(spot.get("deck", false)):
		await c.go_deck(stand, run)
	else:
		await c.go_to(stand, run, 35.0, 0.5, _travel_extras)
	_maybe_shot()
	if c.tick >= end_tick:
		return
	c.set_seg("bot:%s:rub" % nm, "02-5")
	var npc_id: String = String(spot.get("npc", ""))
	if npc_id != "":
		await _talk(npc_id)
	await _rub(spot, rng.randf_range(RUB_MIN, RUB_MAX), end_tick)
	c.input.release_all()
	_maybe_shot()


## 길 위에서 가끔: 점프 · 카메라 톡 · 휠
func _travel_extras() -> void:
	var r: float = rng.randf()
	if r < 1.0 / 150.0 and not c.input.is_held("SPACE"):
		c.input.key("SPACE", true)
	elif c.input.is_held("SPACE") and rng.randf() < 0.3:
		c.input.key("SPACE", false)
	elif r < 1.0 / 150.0 + 1.0 / 400.0:
		var k: String = "Q" if rng.randf() < 0.5 else "R"
		c.input.key(k, true)
		c.input.key(k, false)
	elif r < 1.0 / 150.0 + 1.0 / 400.0 + 1.0 / 900.0:
		c.input.wheel(rng.randf() < 0.5)


func _talk(npc_id: String) -> void:
	var npc: Node3D = c.npc_node(npc_id)
	if npc == null:
		return
	var before: int = int((c.counters["npc_interacted"] as Dictionary).get(npc_id, 0))
	await c.hold_dir(PcCore.flat(npc.global_position - c.pos()), 0.6)     # 몸에 닿게
	await c.settle(0.4)
	await c.face(PcCore.flat(npc.global_position - c.pos()))
	await c.tap("E", 4)
	await c.seconds(0.6)
	var after: int = int((c.counters["npc_interacted"] as Dictionary).get(npc_id, 0))
	c.event({"type": "bot_talk", "npc": npc_id, "opened": after > before, "focus": c.focus_id()})


func _rub(spot: Dictionary, s: float, end_tick: int) -> void:
	var limit: int = mini(c.tick + roundi(s * PcCore.TICK_HZ), end_tick)
	var push_to: Vector3 = _resolve(spot["push"])
	while c.tick < limit:
		var a: float = rng.randf()
		var dur: int = rng.randi_range(12, 72)
		if a < 0.45:
			var off: float = deg_to_rad(rng.randf_range(-60.0, 60.0))
			var run: bool = rng.randf() < 0.3
			await _push_for(PcCore.flat(push_to - c.pos()).rotated(Vector3.UP, off), run, dur)
		elif a < 0.55:
			var combo: String = ["W", "WD", "D", "SD", "S", "SA", "A", "WA", "A", "D"][rng.randi_range(0, 9)]
			c.input.press_combo(combo, rng.randf() < 0.3, c.view_yaw())
			await _wait_watch(dur)
		elif a < 0.67:
			c.input.key("SPACE", true)
			await _wait_watch(4)
			c.input.key("SPACE", false)
			await _wait_watch(dur)
		elif a < 0.77:
			await _camera_action()
		elif a < 0.83:
			await c.tap("E", 3)
		elif a < 0.93:
			c.input.stop()
			await _wait_watch(rng.randi_range(12, 36))
		else:
			var opp: String = PcInput.opposite(c.input.move_combo()) if c.input.move_combo() != "" else "S"
			c.input.press_combo(opp, false, c.view_yaw())
			await _wait_watch(dur)
		_maybe_shot()
	c.input.stop()


func _push_for(dir: Vector3, run: bool, ticks_n: int) -> void:
	for t: int in range(ticks_n):
		if c.stuck_suspect and not c.probing:
			await c.escape_probe()
		c.steer(dir, run)
		await c.tree.physics_frame


func _wait_watch(ticks_n: int) -> void:
	for t: int in range(ticks_n):
		if c.stuck_suspect and not c.probing:
			await c.escape_probe()
		await c.tree.physics_frame


func _camera_action() -> void:
	var r: float = rng.randf()
	if r < 0.45:
		var k: String = "Q" if rng.randf() < 0.5 else "R"
		c.input.key(k, true)
		await _wait_watch(rng.randi_range(12, 54))
		c.input.key(k, false)
	elif r < 0.8:
		var centre: Vector2 = c.host.get_viewport().get_visible_rect().size * 0.5
		var px: float = rng.randf_range(4.0, 15.0) * (1.0 if rng.randf() < 0.5 else -1.0)
		c.input.drag_begin(centre)
		for t: int in range(rng.randi_range(18, 48)):
			c.input.drag_step(px)
			await c.tree.physics_frame
		c.input.drag_end()
		c.input.mouse_move(centre)
	else:
		var up: bool = rng.randf() < 0.5
		for k: int in range(rng.randi_range(1, 3)):
			c.input.wheel(up)
			await c.ticks(4)


func _maybe_shot() -> void:
	if c.tick >= _next_shot:
		_next_shot += SHOT_EVERY_TICKS
		c.shot("bot_seed%d_t%04ds" % [_seed_value, roundi(float(c.tick) / PcCore.TICK_HZ)])


## 무게대로 자리 하나
func _pick() -> Dictionary:
	var total: float = 0.0
	for s: Dictionary in spots:
		total += float(s["w"])
	var r: float = rng.randf() * total
	for s: Dictionary in spots:
		r -= float(s["w"])
		if r <= 0.0:
			return s
	return spots[spots.size() - 1]


## 자리 값: Vector3 또는 [x0, z0, x1, z1](고를 때마다 그 선분 위 무작위 점 — 울타리·가장자리)
func _resolve(v: Variant) -> Vector3:
	if v is Vector3:
		return v
	var a: Array = v
	var t: float = rng.randf()
	return Vector3(lerpf(float(a[0]), float(a[2]), t), 0.0, lerpf(float(a[1]), float(a[3]), t))


func _build_spots() -> void:
	spots.clear()
	var half: float = c.probe.island_half
	var hmin: Vector3 = c.probe.house_min
	var hmax: Vector3 = c.probe.house_max
	var dmax: Vector3 = c.const_v3("DECK_MAX", Vector3(-6.0, 1.5, -6.0))
	var dmin: Vector3 = c.const_v3("DECK_MIN", Vector3(-14.0, 0.0, -14.0))
	var sz: Vector2 = c.const_v2("STAIR_Z", Vector2(-12.0, -8.0))
	var steps_x: float = dmax.x + c.const_f("STAIR_DEPTH", 0.5) * c.const_f("STAIR_STEPS", 5.0)
	var gx: Vector2 = c.const_v2("GAP_X", Vector2(10.0, 10.8))
	var gz: Vector2 = c.const_v2("GAP_Z", Vector2(10.0, 11.5))
	var lmin: Vector3 = c.const_v3("LEDGE_MIN", Vector3(4.0, 0.0, 10.0))
	var lmax: Vector3 = c.const_v3("LEDGE_MAX", Vector3(6.0, 1.0, 12.0))
	var rx: Vector2 = c.const_v2("RAMP_X", Vector2(-14.0, -11.0))
	var rz: Vector2 = c.const_v2("RAMP_Z", Vector2(-6.0, -2.3))
	var board: Vector3 = c.const_v3("BOARD_POS", Vector3(-4.0, 0.0, 6.0))
	var f: float = half - 0.8
	_add("corner_ne", Vector3(f - 0.6, 0.0, -f + 0.6), Vector3(half + 1.0, 0.0, -half - 1.0), 2.0)
	_add("corner_nw", Vector3(-f + 1.0, 0.0, -f + 0.6), Vector3(-half - 1.0, 0.0, -half - 1.0), 2.0)
	_add("corner_se", Vector3(f - 0.6, 0.0, f - 1.0), Vector3(half + 1.0, 0.0, half + 1.0), 1.0)
	_add("corner_sw", Vector3(-f + 1.0, 0.0, f - 1.0), Vector3(-half - 1.0, 0.0, half + 1.0), 1.0)
	var trees: Array = c.consts.get("TREES", [])
	for i: int in range(trees.size()):
		for j: int in range(i + 1, trees.size()):
			var ti: Array = trees[i]
			var tj: Array = trees[j]
			var pi_v := Vector3(float(ti[2]), 0.0, float(ti[3]))
			var pj_v := Vector3(float(tj[2]), 0.0, float(tj[3]))
			if pi_v.distance_to(pj_v) < 5.0:
				_add("trees_%d_%d" % [i, j], (pi_v + pj_v) * 0.5, pi_v if rng.randf() < 0.5 else pj_v, 2.0)
	var mz: float = (sz.x + sz.y) * 0.5
	_add("stairs_side_north", Vector3((dmax.x + steps_x) * 0.5, 0.0, sz.y + 0.7), Vector3((dmax.x + steps_x) * 0.5, 0.0, sz.y - 0.5), 2.0)
	_add("stairs_side_south", Vector3((dmax.x + steps_x) * 0.5, 0.0, sz.x - 0.7), Vector3((dmax.x + steps_x) * 0.5, 0.0, sz.x + 0.5), 2.0)
	_add("stairs_front", Vector3(steps_x + 1.0, 0.0, mz), Vector3(dmax.x, 0.0, mz), 1.5)
	_add("deck_corner_se", Vector3(dmax.x + 0.8, 0.0, dmax.z + 0.8), Vector3(dmax.x, 0.0, dmax.z), 2.0)
	_add("gap_inside", Vector3((gx.x + gx.y) * 0.5, 0.0, gz.x - 1.4), Vector3((gx.x + gx.y) * 0.5, 0.0, (gz.x + gz.y) * 0.5), 3.0)
	_add("gap_far_side", Vector3((gx.x + gx.y) * 0.5, 0.0, gz.y + 1.4), Vector3((gx.x + gx.y) * 0.5, 0.0, (gz.x + gz.y) * 0.5), 1.5)
	for corner: Vector3 in [Vector3(hmin.x, 0.0, hmin.z), Vector3(hmax.x, 0.0, hmin.z), Vector3(hmin.x, 0.0, hmax.z), Vector3(hmax.x, 0.0, hmax.z)]:
		var out := Vector3(signf(corner.x - (hmin.x + hmax.x) * 0.5), 0.0, signf(corner.z - (hmin.z + hmax.z) * 0.5))
		_add("house_corner_%d_%d" % [roundi(corner.x), roundi(corner.z)], corner + out * 0.9, corner, 2.0)
	for npc_id: String in c.probe.npc_ids:
		var npc: Node3D = c.npc_node(npc_id)
		if npc == null:
			continue
		var front: Vector3 = PcCore.dir_of(npc.rotation.y)
		var st: Vector3 = npc.global_position + front * 1.3
		var e: Dictionary = _add("npc_%s" % npc_id, Vector3(st.x, 0.0, st.z), Vector3(npc.global_position.x, 0.0, npc.global_position.z), 3.0)
		e["npc"] = npc_id
		e["deck"] = npc.global_position.y > 0.9
	_add("fence_north", [-f + 2.0, -f + 0.4, f - 2.0, -f + 0.4], [-f + 2.0, -half - 1.0, f - 2.0, -half - 1.0], 1.5)
	_add("fence_east", [f - 0.4, -f + 2.0, f - 0.4, f - 2.0], [half + 1.0, -f + 2.0, half + 1.0, f - 2.0], 1.5)
	_add("edge_south", [-f + 2.0, f - 1.0, f - 3.0, f - 1.0], [-f + 2.0, half + 2.0, f - 3.0, half + 2.0], 1.0)
	_add("edge_west", [-f + 1.0, -f + 3.0, -f + 1.0, f - 2.0], [-half - 2.0, -f + 3.0, -half - 2.0, f - 2.0], 1.0)
	_add("ledge", Vector3((lmin.x + lmax.x) * 0.5, 0.0, lmin.z - 1.6), Vector3((lmin.x + lmax.x) * 0.5, 0.0, (lmin.z + lmax.z) * 0.5), 1.5)
	_add("board", board + Vector3(0.0, 0.0, 1.3), board, 1.0)
	var big: Array = c.consts.get("BIG_ROCKS", [])
	for b: Variant in big:
		var arr: Array = b
		var bp := Vector3(float(arr[2]), 0.0, float(arr[3]))
		var toward_centre: Vector3 = PcCore.flat(-bp).normalized()
		_add("rock_%d_%d" % [roundi(bp.x), roundi(bp.z)], bp + toward_centre * 2.4, bp, 1.5)
	_add("ramp", Vector3((rx.x + rx.y) * 0.5, 0.0, rz.y + 1.2), Vector3((rx.x + rx.y) * 0.5, 0.0, rz.x - 1.0), 1.5)
	var deck_spot := Vector3((dmin.x + dmax.x) * 0.5, 0.0, (dmin.z + dmax.z) * 0.5 + 1.5)
	var d2: Dictionary = _add("deck_top", deck_spot, Vector3(dmin.x - 1.0, 0.0, deck_spot.z), 1.5)
	d2["deck"] = true
	_add("open_field", [-6.0, -2.0, 4.0, 4.0], [-8.0, -4.0, 6.0, 6.0], 1.0)


func _add(spot_name: String, stand: Variant, push: Variant, w: float) -> Dictionary:
	var e: Dictionary = {"name": spot_name, "stand": stand, "push": push, "w": w}
	spots.append(e)
	return e
