extends RefCounted
## [자동 대리 점검 — class_name 없음, preload로 쓴다] **대본 행**(PHASE2_AUTO_CHECK_BRIEF §2 — PHASE2_MANUAL_CHECKS §4 MAN-P2-02 · §5 MAN-P2-03).
## 모든 움직임은 키·마우스 이벤트(pc_input.gd). 구간 이름 = "<행>:<무엇>"(frames.jsonl seg) — 겹침·부피·울타리·화면·카메라 검출기는
## analyze_playcheck.py가 이 구간별로 센다. 여기서는 대본이 그 자리에서 잴 수 있는 값(도달 높이·밀어 붙은 거리·복귀 시간 등)을 check로 남긴다.
## 시험 허브 수치는 실행 중 허브 노드 스크립트 상수(pc_core.consts — HOUSE_MIN·DECK_MAX·RAMP_X …)에서 읽는다.

const PcCore = preload("res://tools/development/auto_playcheck/pc_core.gd")
const PcLog = preload("res://tools/development/auto_playcheck/pc_log.gd")

const ROWS: Array[String] = ["02-12a", "02-1", "02-2", "02-3", "02-10", "02-11", "02-8", "02-9", "03-2", "02-6", "02-7", "02-13", "02-4",
		"03-4", "03-5", "03-6", "03-7", "02-12"]
const NORTH := Vector3(0.0, 0.0, -1.0)
const SOUTH := Vector3(0.0, 0.0, 1.0)
const EAST := Vector3(1.0, 0.0, 0.0)
const WEST := Vector3(-1.0, 0.0, 0.0)
const STAND_FROM_FENCE: float = 1.6       # 울타리 밀기 선 자리(울타리 안쪽 면에서 m)

var c: PcCore = null


func run(core: PcCore, only: String) -> void:
	c = core
	for row: String in ROWS:
		if only != "" and not only.split(",").has(row):
			continue
		c.event({"type": "row", "phase": "start", "row": row})
		match row:
			"02-1":
				await fence_row("02-1", true)
			"02-2":
				await fence_row("02-2", false)
			"02-3":
				await house_row()
			"02-4":
				await trees_row()
			"02-6":
				await fall_row("02-6", "south")
			"02-7":
				await fall_row("02-7", "west")
			"02-8":
				await ramp_row()
			"02-9":
				await stairs_row()
			"02-10":
				await gap_row()
			"02-11":
				await ledge_row()
			"02-12":
				await npc_row()
			"02-12a":
				await sidestep_row()
			"02-13":
				await fence_jump_row()
			"03-2":
				await deck_jump_row()
			"03-4":
				await house_occlusion_row()
			"03-5":
				await tree_occlusion_row()
			"03-6":
				await sharp_turn_row()
			"03-7":
				await camera_control_row()
		c.input.release_all()
		await c.settle(1.0)
		c.event({"type": "row", "phase": "end", "row": row})


# ================================================================================================ 02-1 · 02-2 울타리
## 북쪽(z = −ISLAND_HALF 안쪽) 또는 동쪽(x = +ISLAND_HALF 안쪽) 울타리 5칸 — 칸마다 곧게 걷기 3 s · 달리기 3 s · 비스듬히 걷기 3 s · 비스듬히 달리기 3 s
func fence_row(row: String, north: bool) -> void:
	var half: float = c.probe.island_half
	var thick: float = c.const_f("FENCE_THICKNESS", 0.15)
	var seg_len: float = c.const_f("FENCE_SEGMENT", 8.0)
	var face: float = half - thick                       # 울타리 안쪽 면(북 z = −face · 동 x = +face)
	var cam_yaw: float = 0.0 if north else -PI * 0.5      # 카메라가 울타리를 보게(W = 울타리 쪽)
	for i: int in range(5):
		var a0: float = -half + seg_len * float(i)
		var along: float = _free_along_fence(a0 + 0.5, a0 + seg_len - 0.5, north, face)
		var stand: Vector3 = Vector3(along, 0.0, -(face - STAND_FROM_FENCE)) if north else Vector3(face - STAND_FROM_FENCE, 0.0, along)
		var label: String = ("FenceNorth%d" if north else "FenceEast%d") % (i + 1)
		for mode: Array in [["walk", "W", false], ["run", "W", true], ["oblique_walk", "WA", false], ["oblique_run", "WD", true]]:
			if not await c.go_to(stand, false, 30.0, 0.3):
				c.check(row, "%s_%s_reach" % [label, mode[0]], PcLog.vec(c.pos()), false, "stand point reached")
				continue
			await c.align_camera(cam_yaw, 3.0)
			c.set_seg("%s:%s:%s" % [row, label, mode[0]], row)
			var closest: float = INF
			c.input.press_combo(String(mode[1]), bool(mode[2]), c.view_yaw())
			for t: int in range(180):
				await c.tree.physics_frame
				var p: Vector3 = c.pos()
				closest = minf(closest, (face - absf(p.z)) if north else (face - p.x))
			await c.resolve_suspect()
			c.input.stop()
			var limit: float = c.probe.capsule_radius + 0.12
			c.check(row, "%s_%s_pushed" % [label, mode[0]], snappedf(closest, 0.001), closest <= limit,
					"closest centre-to-face <= %.2f m (really pushed)" % limit)
			if String(mode[0]) == "walk":
				c.shot("%s_%s_push" % [row, label])
			c.set_seg("%s:move" % row, "")


## 울타리를 따라 [a0, a1] 안에서 선 자리(울타리 앞 STAND_FROM_FENCE m)부터 울타리까지 길이 빈 곳(가운데에 가까운 것 — 나무에 반쯤 가린 칸은
## 빈 틈을 찾는다). 없으면 가운데
func _free_along_fence(a0: float, a1: float, north: bool, face: float) -> float:
	var mid: float = (a0 + a1) * 0.5
	var best: float = mid
	var best_d: float = INF
	var a: float = a0
	while a <= a1 + 0.001:
		if _clear_strip(a, north, face) and absf(a - mid) < best_d:
			best_d = absf(a - mid)
			best = a
		a += 0.25
	return best


func _clear_strip(a: float, north: bool, face: float) -> bool:
	for k: float in [0.65, 1.0, STAND_FROM_FENCE]:
		var pt: Vector3 = Vector3(a, 0.0, -(face - k)) if north else Vector3(face - k, 0.0, a)
		if not c.nav.is_walkable(pt):
			return false
	return true


# ================================================================================================ 02-3 집 벽
func house_row() -> void:
	var hmin: Vector3 = c.probe.house_min
	var hmax: Vector3 = c.probe.house_max
	var cx: float = (hmin.x + hmax.x) * 0.5
	var cz: float = (hmin.z + hmax.z) * 0.5
	var r: float = c.probe.capsule_radius
	# [이름, 선 자리, 카메라 yaw(W = 벽 쪽), 벽 면까지 거리 함수 키]
	var faces: Array = [
		["west", Vector3(hmin.x - 2.0, 0.0, cz), -PI * 0.5, "x-"], ["east", Vector3(hmax.x + 2.0, 0.0, cz), PI * 0.5, "x+"],
		["north", Vector3(cx, 0.0, hmin.z - 2.0), PI, "z-"], ["south", Vector3(cx, 0.0, hmax.z + 2.0), 0.0, "z+"],
		["corner_nw", Vector3(hmin.x - 1.5, 0.0, hmin.z - 1.5), PcCore.yaw_of(Vector3(1.0, 0.0, 1.0)), "c"],
		["corner_ne", Vector3(hmax.x + 1.5, 0.0, hmin.z - 1.5), PcCore.yaw_of(Vector3(-1.0, 0.0, 1.0)), "c"],
		["corner_sw", Vector3(hmin.x - 1.5, 0.0, hmax.z + 1.5), PcCore.yaw_of(Vector3(1.0, 0.0, -1.0)), "c"],
		["corner_se", Vector3(hmax.x + 1.5, 0.0, hmax.z + 1.5), PcCore.yaw_of(Vector3(-1.0, 0.0, -1.0)), "c"],
	]
	for f: Array in faces:
		for run: bool in [false, true]:
			var mode: String = "run" if run else "walk"
			if not await c.go_to(f[1], false, 30.0, 0.3):
				c.check("02-3", "%s_%s_reach" % [f[0], mode], PcLog.vec(c.pos()), false, "stand point reached")
				continue
			await c.align_camera(float(f[2]), 3.0)
			c.set_seg("02-3:%s:%s" % [f[0], mode], "02-3")
			var closest: float = INF
			c.input.press_combo("W", run, c.view_yaw())
			for t: int in range(180):
				await c.tree.physics_frame
				closest = minf(closest, _house_gap(c.pos(), hmin, hmax))
			await c.resolve_suspect()
			c.input.stop()
			c.check("02-3", "%s_%s_pushed" % [f[0], mode], snappedf(closest, 0.001), closest <= r + 0.12,
					"closest centre-to-wall <= %.2f m (really pushed)" % (r + 0.12))
			if not run:
				c.shot("02-3_house_%s" % f[0])
			c.set_seg("02-3:move", "")


## 보코 중심에서 집 상자 바깥 면까지 수평 거리(안이면 음수)
static func _house_gap(p: Vector3, hmin: Vector3, hmax: Vector3) -> float:
	var dx: float = maxf(hmin.x - p.x, p.x - hmax.x)
	var dz: float = maxf(hmin.z - p.z, p.z - hmax.z)
	if dx <= 0.0 and dz <= 0.0:
		return maxf(dx, dz)
	return Vector2(maxf(dx, 0.0), maxf(dz, 0.0)).length()


# ================================================================================================ 02-4 나무·바위 8방향
## 나무 10(충돌 원기둥 — 이름 Tree*) · 큰 바위 2(+ 곁 작은 바위 — 덩어리 하나로) — 8방향 선 자리에서 그쪽으로 걷기 2 s(1 s에 점프 — 아랫가지·잎에
## 머리) · 짝수 방향은 달리기 1.5 s를 더한다. 선 자리가 섬 밖·막힘이면 그 방향은 건너뛴다(기록)
func trees_row() -> void:
	var objects: Array[Dictionary] = _solid_objects()
	var listed: Array = []
	for o: Dictionary in objects:
		listed.append({"name": o["name"], "pos": PcLog.vec(o["pos"]), "radius": snappedf(float(o["radius"]), 0.001)})
	c.event({"type": "info", "what": "solid_objects", "objects": listed})
	for o: Dictionary in objects:
		var centre: Vector3 = o["pos"]
		var touched_any: bool = false
		for k: int in range(8):
			var ang: float = float(k) * PI * 0.25
			var dir := Vector3(sin(ang), 0.0, -cos(ang))      # k = 0 북, 1 북동 …
			var tag: String = "%s:dir%d" % [o["name"], k]
			# 선 자리: 물체 겉면에서 2.2 → 1.6 → 1.1 m 가운데 다닐 수 있는 첫 곳(울타리·가장자리·옆 나무에 막힌 방향은 건너뜀 — 사람도 못 민다)
			var stand := Vector3.INF
			for gap: float in [2.2, 1.6, 1.1]:
				var cand: Vector3 = centre + dir * (float(o["radius"]) + gap)
				if c.nav.is_walkable(cand) and not c.probe.ray_blocked(cand + Vector3.UP * 0.8, centre + dir * (float(o["radius"]) + 0.3) + Vector3.UP * 0.8):
					stand = cand
					break
			if stand == Vector3.INF:
				c.event({"type": "skip", "row": "02-4", "what": tag, "reason": "no free stand point (fence, open edge or another object in that direction)"})
				continue
			if not await c.go_to(stand, false, 25.0, 0.35):
				c.event({"type": "skip", "row": "02-4", "what": tag, "reason": "stand point not reached"})
				continue
			c.set_seg("02-4:%s:walk" % tag, "02-4")
			var closest: float = INF
			for t: int in range(120):
				c.steer(PcCore.flat(centre - c.pos()), false)
				if t == 60:
					c.input.key("SPACE", true)
				elif t == 64:
					c.input.key("SPACE", false)
				await c.tree.physics_frame
				closest = minf(closest, PcCore.flat(centre - c.pos()).length())
			await c.resolve_suspect()
			c.input.stop()
			if k % 2 == 0:
				await c.walk_straight(stand, false, 4.0, 0.4)
				c.set_seg("02-4:%s:run" % tag, "02-4")
				for t: int in range(90):
					c.steer(PcCore.flat(centre - c.pos()), true)
					await c.tree.physics_frame
					closest = minf(closest, PcCore.flat(centre - c.pos()).length())
				await c.resolve_suspect()
				c.input.stop()
			var limit: float = float(o["radius"]) + c.probe.capsule_radius + 0.25
			var touched: bool = closest <= limit
			touched_any = touched_any or touched
			c.event({"type": "measure", "row": "02-4", "what": "%s_touched" % tag, "value": snappedf(closest, 0.001), "touched": touched,
					"limit": snappedf(limit, 0.001)})
			if k == 0 or k == 4:
				c.shot("02-4_%s" % tag)
			c.set_seg("02-4:move", "")
		c.check("02-4", "%s_touched_from_some_direction" % o["name"], touched_any, touched_any, "at least one push reached the object")


## 허브 꾸밈의 지나갈 수 없는 소품 몸(Terrain/Decor/Tree*·Rock*) — 큰 바위 둘레의 작은 바위는 큰 바위 덩어리로 묶는다
func _solid_objects() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var decor: Node = c.content.get_node_or_null(^"Terrain/Decor")
	if decor == null:
		return out
	var big: Array = c.consts.get("BIG_ROCKS", [])
	var rocks: Array[Dictionary] = []
	for n: Node in decor.get_children():
		var body := n as StaticBody3D
		if body == null:
			continue
		var nm: String = String(body.name)
		var shape_node: CollisionShape3D = null
		for ch: Node in body.get_children():
			if ch is CollisionShape3D:
				shape_node = ch as CollisionShape3D
		if shape_node == null:
			continue
		if nm.begins_with("Tree"):
			var cyl := shape_node.shape as CylinderShape3D
			out.append({"name": nm, "pos": Vector3(body.global_position.x, 0.0, body.global_position.z), "radius": cyl.radius if cyl != null else 0.5})
		elif nm.begins_with("Rock"):
			var hull := shape_node.shape as ConvexPolygonShape3D
			var ctr := Vector3.ZERO
			var rad: float = 0.0
			if hull != null and hull.points.size() > 0:
				for q: Vector3 in hull.points:
					ctr += q
				ctr /= float(hull.points.size())
				for q: Vector3 in hull.points:
					rad = maxf(rad, Vector2(q.x - ctr.x, q.z - ctr.z).length())
			rocks.append({"name": nm, "pos": Vector3(ctr.x, 0.0, ctr.z), "radius": rad})
	for b: Variant in big:
		var arr: Array = b
		var bp := Vector3(float(arr[2]), 0.0, float(arr[3]))
		var rad2: float = 0.0
		for rk: Dictionary in rocks:
			var rp: Vector3 = rk["pos"]
			if rp.distance_to(bp) < 1.6:
				rad2 = maxf(rad2, rp.distance_to(bp) + float(rk["radius"]))
		out.append({"name": "BigRock@(%.1f,%.1f)" % [bp.x, bp.z], "pos": bp, "radius": maxf(rad2, 0.8)})
	return out


# ================================================================================================ 02-6 · 02-7 낙하 복귀(+ 03-3 떨어질 때 카메라)
func fall_row(row: String, side: String) -> void:
	var half: float = c.probe.island_half
	var stand: Vector3 = Vector3(2.0, 0.0, half - 2.5) if side == "south" else Vector3(-(half - 2.5), 0.0, 2.0)
	var out_dir: Vector3 = SOUTH if side == "south" else WEST
	for attempt: int in range(2):
		var run: bool = attempt == 1
		if not await c.go_to(stand, false, 40.0, 0.3):
			c.check(row, "stand_reached", PcLog.vec(c.pos()), false, "stand point reached")
			return
		await c.settle(1.0)
		await c.seconds(0.4)        # 안전 지점(바닥 0.25 s 이상)으로 기억되게
		var expected: Vector3 = _expected_recovery(c.pos())
		var mode: String = "run" if run else "walk"
		c.set_seg("%s:%s:fall" % [row, mode], row)
		var rec0: int = int(c.counters["recoveries"])
		var fall_limit: float = float(c.player.call(&"get_fall_limit"))
		var t_leave: int = -1
		var t_below: int = -1
		var t_rec: int = -1
		var t_control: int = -1
		var cloud_frames: int = 0
		var cloud_onscreen: int = 0
		var fail_seen: bool = false
		var cam_min_y: float = INF
		var cam_behind_err: float = -1.0
		var rec_pos: Vector3 = Vector3.ZERO
		var shots_taken: Dictionary = {}
		var t0: int = c.tick
		while c.tick - t0 < 60 * 7:
			# 바깥으로 계속 누른다 — 복귀 뒤 구름 퐁 동안 입력을 받지 않아야 하고, 받기 시작하는 틱 = 조작 회복
			if t_control >= 0:
				c.input.stop()
			elif t_rec >= 0:
				c.steer(PcCore.dir_of(c.player.rotation.y), false)
			else:
				c.steer(out_dir, run)
			await c.tree.physics_frame
			var p: Vector3 = c.pos()
			if t_leave < 0 and not c.player.is_on_floor() and p.y < -0.05:
				t_leave = c.tick
			if t_below < 0 and p.y < fall_limit:
				t_below = c.tick
			if t_leave >= 0 and t_rec < 0:
				cam_min_y = minf(cam_min_y, c.camera.global_position.y)
				if not shots_taken.has("falling") and c.tick - t_leave >= 20:
					shots_taken["falling"] = c.shot("%s_%s_falling" % [row, mode])
			if t_rec < 0 and int(c.counters["recoveries"]) > rec0:
				t_rec = c.tick
				rec_pos = p
			if t_rec >= 0:
				var cloud := c.player.get_node_or_null(^"CloudPuff") as Node3D
				if cloud != null and cloud.visible:
					cloud_frames += 1
					var cp: Vector3 = cloud.global_position
					if not c.camera.is_position_behind(cp):
						var sp: Vector2 = c.camera.unproject_position(cp)
						var size: Vector2 = c.camera.get_viewport().get_visible_rect().size
						if sp.x >= 0.0 and sp.y >= 0.0 and sp.x <= size.x and sp.y <= size.y:
							cloud_onscreen += 1
				if c.rig_state() == "fail":
					fail_seen = true
				if c.tick - t_rec == 2:
					cam_behind_err = absf(rad_to_deg(angle_difference(c.view_yaw(), c.player.rotation.y)))
				if not shots_taken.has("pop") and c.tick - t_rec == 9:
					shots_taken["pop"] = c.shot("%s_%s_cloud_pop" % [row, mode])
				if not shots_taken.has("pop2") and c.tick - t_rec == 30:
					shots_taken["pop2"] = c.shot("%s_%s_cloud_full" % [row, mode])
				if t_control < 0 and Vector2(p.x - rec_pos.x, p.z - rec_pos.z).length() > 0.02:
					t_control = c.tick
					shots_taken["control"] = c.shot("%s_%s_control_back" % [row, mode])
			if t_control >= 0 and c.tick - t_control > 30:
				break
		c.input.stop()
		var hz: float = PcCore.TICK_HZ
		var d_below: float = float(t_rec - t_below) / hz if t_rec >= 0 and t_below >= 0 else -1.0
		var d_leave: float = float(t_rec - t_leave) / hz if t_rec >= 0 and t_leave >= 0 else -1.0
		var d_control: float = float(t_control - t_rec) / hz if t_control >= 0 and t_rec >= 0 else -1.0
		var rp_err: float = Vector2(rec_pos.x - expected.x, rec_pos.z - expected.z).length() if t_rec >= 0 else -1.0
		c.check(row, "%s_recovered" % mode, t_rec >= 0, t_rec >= 0, "fell_and_recovered within 7 s")
		c.check(row, "%s_delay_from_fall_limit_s" % mode, snappedf(d_below, 0.001), absf(d_below - PcCore.FALL_RECOVER_SEC) <= 0.05,
				"GAME_DESIGN 4.1.2: 1.0 s after leaving the island (fall limit y=%.1f) +-0.05 s" % fall_limit)
		c.check(row, "%s_delay_from_edge_s" % mode, snappedf(d_leave, 0.001), d_leave > 0.0, "observation: edge -> cloud (manual check says about 1 s)",
				"includes free fall to the fall limit")
		c.check(row, "%s_recovery_point_error_m" % mode, snappedf(rp_err, 0.001), rp_err >= 0.0 and rp_err <= 0.05,
				"nearest hub recovery point to last safe position (%s)" % str(PcLog.vec(expected)))
		c.check(row, "%s_cloud_visible_frames" % mode, cloud_frames, cloud_frames >= 30, "CloudPuff visible >= 0.5 s after recovery")
		c.check(row, "%s_cloud_on_screen_frames" % mode, cloud_onscreen, cloud_onscreen >= 30, "CloudPuff inside the view")
		c.check(row, "%s_rig_fail_state" % mode, fail_seen, fail_seen, "rig state fail {kind: fall} during the puff")
		c.check(row, "%s_control_back_s" % mode, snappedf(d_control, 0.001),
				d_control >= PcCore.CLOUD_POP_SEC - 0.05 and d_control <= PcCore.CLOUD_POP_SEC + 0.2,
				"control returns about 1.0 s after recovery (GAME_DESIGN 4.1.2 cloud puff ~1.0 s; key held toward facing, +0.2 s)")
		c.check("03-3", "%s_%s_camera_min_y" % [row, mode], snappedf(cam_min_y, 0.001), cam_min_y > 0.5,
				"camera does not fall with Boko (stays above the island top)")
		c.check("03-3", "%s_%s_camera_behind_after_recovery_deg" % [row, mode], snappedf(cam_behind_err, 0.01),
				cam_behind_err >= 0.0 and cam_behind_err <= 5.0, "camera snaps behind Boko right after recovery (<= 5 deg)")
		c.check(row, "%s_no_progress_loss" % mode, int(c.counters["recoveries"]) - rec0,
				int(c.counters["recoveries"]) - rec0 == 1 and not c.tree.paused and bool(c.input_mgr.call(&"is_explore_active")),
				"one recovery, game not paused, explore input still active (test hub has no progress state)")
		c.set_seg("%s:after" % row, "")
		await c.seconds(0.5)


func _expected_recovery(last_safe: Vector3) -> Vector3:
	var group: Node = c.content.find_child("RecoveryPoints", true, false)
	var best := Vector3.ZERO
	var best_d: float = INF
	if group == null:
		return best
	for m: Node in group.get_children():
		var n3 := m as Node3D
		if n3 == null:
			continue
		var d: float = Vector2(n3.global_position.x - last_safe.x, n3.global_position.z - last_safe.z).length()
		if d < best_d:
			best_d = d
			best = n3.global_position
	return best


# ================================================================================================ 02-8 경사
func ramp_row() -> void:
	var rx: Vector2 = c.const_v2("RAMP_X", Vector2(-14.0, -11.0))
	var rz: Vector2 = c.const_v2("RAMP_Z", Vector2(-6.0, -2.3))
	var top: float = c.const_v3("DECK_MAX", Vector3(-6.0, 1.5, -6.0)).y
	var mid_x: float = (rx.x + rx.y) * 0.5
	var bottom := Vector3(mid_x, 0.0, rz.y + 1.6)
	for run: bool in [false, true]:
		var mode: String = "run" if run else "walk"
		await c.go_to(bottom, false, 40.0, 0.3)
		await c.align_camera(0.0, 3.0)
		c.set_seg("02-8:%s_up" % mode, "02-8")
		var up: Dictionary = await _hold_until("W", run, func() -> bool: return c.pos().z < rz.x - 0.8, 6.0, rz)
		c.check("02-8", "%s_up_top_height" % mode, snappedf(float(up["max_y"]), 0.001), float(up["max_y"]) >= top - 0.05,
				"reaches the deck top %.2f m" % top)
		c.check("02-8", "%s_up_min_speed_on_ramp" % mode, snappedf(float(up["min_speed"]), 0.001),
				float(up["min_speed"]) >= 0.8 * (PcCore.RUN_SPEED if run else PcCore.WALK_SPEED), "no slowdown/stall on the 22 deg ramp (>= 80 %)")
		if not run:
			c.shot("02-8_ramp_top")
		# 내려가다 경사 가운데에서 멈춤 → 1.5 s 미끄러짐
		await c.align_camera(PI, 3.0)
		c.set_seg("02-8:%s_down" % mode, "02-8")
		var mid_z: float = (rz.x + rz.y) * 0.5
		var down1: Dictionary = await _hold_until("W", run, func() -> bool: return c.pos().z > mid_z, 4.0, rz)
		c.input.stop()
		await c.until(func() -> bool: return c.hspeed() < 0.02, 1.0)
		c.set_seg("02-8:%s_stop_on_ramp" % mode, "02-8")
		var held_at: Vector3 = c.pos()
		await c.seconds(1.5)
		var drift: float = c.pos().distance_to(held_at)
		c.check("02-8", "%s_stop_on_ramp_drift_m" % mode, snappedf(drift, 0.0001), drift <= 0.03 and held_at.y > 0.2,
				"standing still on the ramp for 1.5 s: no sliding (<= 0.03 m)", "stopped at y=%.2f" % held_at.y)
		if not run:
			c.shot("02-8_stopped_on_ramp")
		c.set_seg("02-8:%s_down" % mode, "02-8")
		var down2: Dictionary = await _hold_until("W", run, func() -> bool: return c.pos().z > rz.y + 0.8, 4.0, rz)
		c.check("02-8", "%s_down_bottom" % mode, snappedf(c.pos().y, 0.001), absf(c.pos().y) < 0.05 and bool(down2["arrived"]),
				"walks back down to the ground")
		c.check("02-8", "%s_down_min_speed_on_ramp" % mode, snappedf(minf(float(down1["min_speed"]), float(down2["min_speed"])), 0.001),
				minf(float(down1["min_speed"]), float(down2["min_speed"])) >= 0.5, "no stall while going down (>= 0.5 m/s)")
		c.set_seg("02-8:move", "")


## 키를 누른 채 조건까지 — 최고 높이·경사 구간(z가 rz 사이) 안의 최저 수평 속도(시작 0.3 s 가속은 뺀다)
func _hold_until(combo: String, run: bool, cond: Callable, max_s: float, zone_z: Vector2, zone_x: Vector2 = Vector2.ZERO) -> Dictionary:
	var max_y: float = -INF
	var min_speed: float = INF
	var stall: int = 0
	var worst_stall: int = 0
	c.input.press_combo(combo, run, c.view_yaw())
	var arrived: bool = false
	for t: int in range(roundi(max_s * PcCore.TICK_HZ)):
		if bool(cond.call()):
			arrived = true
			break
		await c.tree.physics_frame
		var p: Vector3 = c.pos()
		max_y = maxf(max_y, p.y)
		var in_zone: bool
		if zone_x != Vector2.ZERO:
			in_zone = p.x > minf(zone_x.x, zone_x.y) and p.x < maxf(zone_x.x, zone_x.y)
		else:
			in_zone = p.z > minf(zone_z.x, zone_z.y) and p.z < maxf(zone_z.x, zone_z.y)
		if t > 18 and in_zone:
			var hs: float = c.hspeed()
			min_speed = minf(min_speed, hs)
			stall = stall + 1 if hs < 1.0 else 0
			worst_stall = maxi(worst_stall, stall)
	await c.resolve_suspect()
	c.input.stop()
	return {"max_y": max_y, "min_speed": min_speed if min_speed < INF else -1.0, "arrived": arrived, "worst_stall_ticks": worst_stall}


# ================================================================================================ 02-9 계단
func stairs_row() -> void:
	var dmax: Vector3 = c.const_v3("DECK_MAX", Vector3(-6.0, 1.5, -6.0))
	var sz: Vector2 = c.const_v2("STAIR_Z", Vector2(-12.0, -8.0))
	var steps: int = int(c.const_f("STAIR_STEPS", 5.0))
	var depth: float = c.const_f("STAIR_DEPTH", 0.5)
	var mid_z: float = (sz.x + sz.y) * 0.5
	var foot_x: float = dmax.x + depth * float(steps)
	var zone := Vector2(dmax.x, foot_x)
	for run: bool in [false, true]:
		var mode: String = "run" if run else "walk"
		await c.go_to(Vector3(foot_x + 1.4, 0.0, mid_z), false, 40.0, 0.25)
		await c.align_camera(PI * 0.5, 2.0)            # 서쪽(계단 위쪽)을 본다
		c.set_seg("02-9:%s_up" % mode, "02-9")
		var up: Dictionary = await _hold_until("W", run, func() -> bool: return c.pos().x < dmax.x - 0.6, 5.0, Vector2.ZERO, zone)
		c.check("02-9", "%s_up_top_height" % mode, snappedf(float(up["max_y"]), 0.001), float(up["max_y"]) >= dmax.y - 0.05,
				"climbs 5 steps to %.2f m" % dmax.y)
		c.check("02-9", "%s_up_longest_stall_s" % mode, snappedf(float(up["worst_stall_ticks"]) / PcCore.TICK_HZ, 0.001),
				int(up["worst_stall_ticks"]) <= 6, "never stuck on a step (speed < 1 m/s for <= 0.1 s)")
		if not run:
			c.shot("02-9_stairs_top")
		await c.align_camera(-PI * 0.5, 2.0)
		c.set_seg("02-9:%s_down" % mode, "02-9")
		var down: Dictionary = await _hold_until("W", run, func() -> bool: return c.pos().x > foot_x + 0.8, 5.0, Vector2.ZERO, zone)
		c.check("02-9", "%s_down_bottom" % mode, snappedf(c.pos().y, 0.001), absf(c.pos().y) < 0.05 and bool(down["arrived"]),
				"walks down to the ground")
		c.check("02-9", "%s_down_longest_stall_s" % mode, snappedf(float(down["worst_stall_ticks"]) / PcCore.TICK_HZ, 0.001),
				int(down["worst_stall_ticks"]) <= 6, "never stuck on a step going down")
		c.set_seg("02-9:move", "")


# ================================================================================================ 02-10 좁은 틈
func gap_row() -> void:
	var gx: Vector2 = c.const_v2("GAP_X", Vector2(10.0, 10.8))
	var gz: Vector2 = c.const_v2("GAP_Z", Vector2(10.0, 11.5))
	var mid_x: float = (gx.x + gx.y) * 0.5
	var north_pt := Vector3(mid_x, 0.0, gz.x - 1.6)
	var south_pt := Vector3(mid_x, 0.0, gz.y + 1.6)
	for run: bool in [false, true]:
		var mode: String = "run" if run else "walk"
		await c.go_to(north_pt, false, 40.0, 0.3)
		await _fine_position(north_pt, 0.06)
		await c.align_camera(PI, 1.5)
		c.set_seg("02-10:%s_southward" % mode, "02-10")
		var a: Dictionary = await _hold_until("W", run, func() -> bool: return c.pos().z > gz.y + 0.9, 5.0, gz)
		c.check("02-10", "%s_south_passed" % mode, snappedf(c.pos().z, 0.001), bool(a["arrived"]), "passes the 0.8 m gap southward")
		if not run:
			c.shot("02-10_gap_passed")
		await _fine_position(south_pt, 0.06)
		await c.align_camera(0.0, 1.5)
		c.set_seg("02-10:%s_northward" % mode, "02-10")
		var b: Dictionary = await _hold_until("W", run, func() -> bool: return c.pos().z < gz.x - 0.9, 5.0, gz)
		c.check("02-10", "%s_north_passed" % mode, snappedf(c.pos().z, 0.001), bool(b["arrived"]), "passes the gap northward")
		c.set_seg("02-10:move", "")


## 키를 짧게 톡톡 눌러 목표 가까이(거리 tol 안). 방향이 크게 바뀌면 제자리 회전이 먼저라 느리지만 사람이 하는 방법과 같다
func _fine_position(target: Vector3, tol: float, max_s: float = 6.0) -> bool:
	var limit: int = c.tick + roundi(max_s * PcCore.TICK_HZ)
	while c.tick < limit:
		var d: Vector3 = PcCore.flat(target - c.pos())
		if d.length() <= tol:
			c.input.stop()
			return true
		c.steer(d, false)
		await c.ticks(2 if d.length() < 0.25 else 4)
		c.input.stop()
		await c.ticks(8)
	return false


# ================================================================================================ 02-11 점프 턱
func ledge_row() -> void:
	var lmin: Vector3 = c.const_v3("LEDGE_MIN", Vector3(4.0, 0.0, 10.0))
	var lmax: Vector3 = c.const_v3("LEDGE_MAX", Vector3(6.0, 1.0, 12.0))
	var mid_x: float = (lmin.x + lmax.x) * 0.5
	var success: int = 0
	var attempts: Array = []
	for lead: float in [0.55, 0.8, 0.35]:
		await c.go_to(Vector3(mid_x, 0.0, lmin.z - 2.4), false, 40.0, 0.3)
		await c.align_camera(PI, 2.0)          # 남쪽(턱 쪽)을 본다
		c.set_seg("02-11:jump_lead_%.2f" % lead, "02-11")
		c.input.press_combo("W", false, c.view_yaw())
		var jumped: bool = false
		var max_y: float = 0.0
		var on_top: bool = false
		for t: int in range(150):
			var p: Vector3 = c.pos()
			if not jumped and p.z >= lmin.z - c.probe.capsule_radius - lead:
				c.input.key("SPACE", true)
				jumped = true
			elif jumped and c.input.is_held("SPACE") and t % 5 == 0:
				c.input.key("SPACE", false)
			await c.tree.physics_frame
			p = c.pos()
			max_y = maxf(max_y, p.y)
			if c.player.is_on_floor() and p.y > lmax.y - 0.05 and p.z > lmin.z and p.z < lmax.z:
				on_top = true
				break
		c.input.stop()
		if c.input.is_held("SPACE"):
			c.input.key("SPACE", false)
		await c.settle(0.6)
		var ok: bool = on_top and c.player.is_on_floor() and c.pos().y > lmax.y - 0.05
		attempts.append({"lead": lead, "on_top": ok, "max_y": snappedf(max_y, 0.001)})
		if ok:
			success += 1
			c.shot("02-11_on_ledge_lead_%.2f" % lead)
			# 남쪽으로 걸어 내려오기(착지)
			c.set_seg("02-11:step_off", "02-11")
			await c.hold_dir(SOUTH, 1.2)
			await c.settle(0.8)
		c.set_seg("02-11:move", "")
	c.check("02-11", "jump_onto_ledge_successes", success, success >= 1, "stands on the 1.0 m ledge after a jump (any of 3 tries)",
			str(attempts))


# ================================================================================================ 02-12a 옆걸음
func sidestep_row() -> void:
	await c.go_to(Vector3(0.0, 0.0, 4.0), false, 30.0, 0.3)
	await c.align_camera(0.0, 1.5)
	await c.settle(1.0)
	for combo: String in ["D", "A"]:
		var m: Dictionary = await _measure_combo(combo, 5.0, "02-12a:%s_only" % combo)
		var lateral: float = float(m["max_off_line"])
		var dist: float = float(m["distance"])
		c.check("02-12a", "%s_only_path_off_straight_m" % combo, snappedf(lateral, 0.001), lateral <= maxf(0.3, 0.02 * dist),
				"straight sideways (max distance from the start-end line <= 2 %% of %.1f m, at least 0.3 m)" % dist)
		c.check("02-12a", "%s_only_direction_error_deg" % combo, snappedf(float(m["dir_err_deg"]), 0.01), float(m["dir_err_deg"]) <= 5.0,
				"moves along the camera's %s (<= 5 deg)" % ("right" if combo == "D" else "left"))
		c.check("02-12a", "%s_only_camera_yaw_change_deg" % combo, snappedf(float(m["cam_yaw_change_deg"]), 0.01),
				float(m["cam_yaw_change_deg"]) <= 2.0, "camera does not turn while side-stepping (<= 2 deg)")
		c.shot("02-12a_%s_end" % combo)
		await c.settle(1.0)
	await c.go_to(Vector3(8.0, 0.0, c.probe.island_half - 2.0), false, 40.0, 0.3)
	await c.align_camera(0.0, 1.5)
	await c.settle(1.0)
	var w: Dictionary = await _measure_combo("WA", 5.0, "02-12a:WA")
	c.check("02-12a", "WA_path_off_straight_m", snappedf(float(w["max_off_line"]), 0.001), float(w["max_off_line"]) <= maxf(0.3, 0.02 * float(w["distance"])),
			"diagonal walk stays straight")
	c.check("02-12a", "WA_camera_turn_start_s", snappedf(float(w["turn_start_s"]), 0.001),
			float(w["turn_start_s"]) >= PcCore.CAM_ALIGN_DELAY_SEC - 0.1 and float(w["turn_start_s"]) <= PcCore.CAM_ALIGN_DELAY_SEC + 0.6,
			"camera starts turning behind after the 1.5 s align delay (GAME_DESIGN 4.1.3)")
	c.check("02-12a", "WA_camera_settled_s", snappedf(float(w["settle_s"]), 0.001), float(w["settle_s"]) > 0.0 and float(w["settle_s"]) <= 5.0,
			"camera ends behind Boko and stops (|camera - facing| <= 3 deg, still) within the 5 s", "manual check: 'turns behind 1-2 s later and stops'")
	c.shot("02-12a_WA_end")


## 키 조합을 s초 — 경로 직선성·방향 오차·카메라 yaw 변화·(비스듬히) 카메라 정렬 시각
func _measure_combo(combo: String, s: float, label: String) -> Dictionary:
	c.set_seg(label, "02-12a")
	var start: Vector3 = c.pos()
	var yaw0: float = c.view_yaw()
	var sector: int = ["W", "WD", "D", "SD", "S", "SA", "A", "WA"].find(combo)
	var want_dir: Vector3 = PcCore.dir_of(yaw0 - float(sector) * PI * 0.25)
	var pts: Array[Vector3] = []
	var yaws: Array[float] = []
	var facings: Array[float] = []
	c.input.press_combo(combo, false, yaw0)
	for t: int in range(roundi(s * PcCore.TICK_HZ)):
		await c.tree.physics_frame
		pts.append(c.pos())
		yaws.append(c.view_yaw())
		facings.append(c.player.rotation.y)
	c.input.stop()
	var end: Vector3 = pts[pts.size() - 1]
	var chord: Vector3 = PcCore.flat(end - start)
	var dist: float = chord.length()
	var max_off: float = 0.0
	if dist > 0.01:
		var u: Vector3 = chord / dist
		for q: Vector3 in pts:
			var rel: Vector3 = PcCore.flat(q - start)
			max_off = maxf(max_off, (rel - u * rel.dot(u)).length())
	var dir_err: float = rad_to_deg(chord.normalized().angle_to(want_dir)) if dist > 0.01 else 180.0
	var max_change: float = 0.0
	var turn_start: float = -1.0
	var settle_at: float = -1.0
	for i: int in range(yaws.size()):
		var ch: float = absf(rad_to_deg(angle_difference(yaw0, yaws[i])))
		max_change = maxf(max_change, ch)
		if turn_start < 0.0 and ch > 1.0:
			turn_start = float(i + 1) / PcCore.TICK_HZ
	for i: int in range(10, yaws.size()):
		var behind: float = absf(rad_to_deg(angle_difference(yaws[i], facings[i])))
		var still: float = absf(rad_to_deg(angle_difference(yaws[i - 10], yaws[i])))
		if behind <= 3.0 and still <= 0.3 and turn_start > 0.0:
			settle_at = float(i + 1) / PcCore.TICK_HZ
			break
	var m: Dictionary = {"distance": dist, "max_off_line": max_off, "dir_err_deg": dir_err, "cam_yaw_change_deg": max_change,
			"turn_start_s": turn_start, "settle_s": settle_at}
	c.event({"type": "measure", "seg": label, "values": m})
	return m


# ================================================================================================ 02-13 울타리 넘기(넘지 못함)
## 정본 GAME_DESIGN §4.1.2 v0.4.1(Queen D-053): **울타리는 넘을 수 없는 경계**(Phase 2 수정 라운드 2 — 예전 이 행은 "관찰"이었고 1.0 m 울타리를
## 점프로 넘었다). 북쪽·동쪽 울타리 앞에서 걷기·달리기로 다가가 0.6·0.9 m 앞에서 Space → 울타리 바깥 평면을 넘지 않고(fx·fx_jump 0) 섬 안에 남는다
## (낙하 복귀 없음). 정말 뛰었는지도 본다(발 최고 높이 > 0.9 m).
func fence_jump_row() -> void:
	var half: float = c.probe.island_half
	var face: float = half - c.const_f("FENCE_THICKNESS", 0.15)
	for north: bool in [true, false]:
		var side: String = "north" if north else "east"
		for run: bool in [false, true]:
			var mode: String = "run" if run else "walk"
			var back: float = 3.0 if not run else 5.0
			var stand: Vector3 = Vector3(-3.0, 0.0, -(face - back)) if north else Vector3(face - back, 0.0, 3.0)
			await c.go_to(stand, false, 30.0, 0.3)
			await c.align_camera(0.0 if north else -PI * 0.5, 2.0)
			c.set_seg("02-13:%s_%s_jump" % [side, mode], "02-13")
			var rec0: int = int(c.counters["recoveries"])
			var lead: float = 0.9 if run else 0.6
			var jumped: bool = false
			var max_y: float = 0.0
			var beyond: float = -INF                     # 울타리 바깥 평면 너머로 간 가장 먼 거리(m — 음수 = 안쪽)
			c.input.press_combo("W", run, c.view_yaw())
			for t: int in range(60 * 4):
				var p: Vector3 = c.pos()
				var into: float = -p.z if north else p.x
				if not jumped and into >= face - c.probe.capsule_radius - lead:
					c.input.key("SPACE", true)
					jumped = true
				elif jumped and c.input.is_held("SPACE") and t % 6 == 0:
					c.input.key("SPACE", false)
				await c.tree.physics_frame
				var q: Vector3 = c.pos()
				max_y = maxf(max_y, q.y)
				beyond = maxf(beyond, (-q.z if north else q.x) - half)
				if int(c.counters["recoveries"]) > rec0:
					break
			c.input.stop()
			if c.input.is_held("SPACE"):
				c.input.key("SPACE", false)
			var crossed: bool = beyond > 0.0
			var recovered: bool = int(c.counters["recoveries"]) > rec0
			c.check("02-13", "%s_%s_jump_blocked" % [side, mode], not crossed, jumped and max_y > 0.9 and not crossed,
					"jumped (foot > 0.9 m) and did not cross the fence plane (D-053: the fence cannot be jumped over)",
					"max foot height %.2f m, furthest beyond fence plane %.2f m, jumped=%s" % [max_y, beyond, jumped])
			c.check("02-13", "%s_%s_stayed_on_island" % [side, mode], not recovered, not recovered, "no fall recovery after the jump")
			c.shot("02-13_%s_%s_after" % [side, mode])
			if recovered:
				await c.until(func() -> bool: return not c.is_recovering(), 3.0)
			c.set_seg("02-13:move", "")


# ================================================================================================ 03-2 전망대 위 점프
func deck_jump_row() -> void:
	var dmin: Vector3 = c.const_v3("DECK_MIN", Vector3(-14.0, 0.0, -14.0))
	var dmax: Vector3 = c.const_v3("DECK_MAX", Vector3(-6.0, 1.5, -6.0))
	var spot := Vector3(dmin.x + 2.5, 0.0, dmax.z - 2.0)
	await c.go_deck(spot)
	c.check("03-2", "on_deck_for_jumps", snappedf(c.pos().y, 0.001), c.on_deck(), "Boko stands on the 1.5 m deck")
	c.set_seg("03-2:deck_jumps", "03-2")
	for k: int in range(3):
		await c.tap("SPACE", 4)
		await c.seconds(0.9)
	c.shot("03-2_deck_after_jumps")
	c.set_seg("03-2:deck_walk_jumps", "03-2")
	await c.hold_dir(EAST, 0.7, false, 0.3)
	await c.hold_dir(SOUTH, 0.4, false, 0.2)
	await c.hold_dir(WEST, 0.6, true, 0.3)
	c.check("03-2", "still_on_deck_after_walk_jumps", snappedf(c.pos().y, 0.001), c.on_deck(), "walk/run jumps stayed on the deck")
	c.set_seg("03-2:leave_deck", "03-2")
	await c.leave_deck()
	c.set_seg("03-2:move", "")


# ================================================================================================ 02-12 두 NPC 상호작용(봇도 하지만 대본에서 한 번 더 확실히)
func npc_row() -> void:
	for npc_id: String in c.probe.npc_ids:
		var npc: Node3D = c.npc_node(npc_id)
		if npc == null:
			continue
		var front: Vector3 = PcCore.dir_of(npc.rotation.y)
		var stand: Vector3 = npc.global_position + front * 1.25
		var before: int = int((c.counters["npc_interacted"] as Dictionary).get(npc_id, 0))
		if npc.global_position.y > 0.9:
			await c.go_deck(Vector3(stand.x, 0.0, stand.z))
		else:
			await c.go_to(Vector3(stand.x, 0.0, stand.z), false, 40.0, 0.25)
		c.set_seg("02-12:npc_%s" % npc_id, "02-12")
		# NPC 몸에 바짝 붙었다가(몸·팔 메시 속으로 들어가는지 nm 검출기) 선 자리로 돌아와 E
		var opened: bool = await c.bump_and_talk(npc_id, stand)
		if not opened:
			opened = await c.bump_and_talk(npc_id, stand)        # 한 번 더(사람도 다시 누른다) — 기록에 두 번 남는다
		var after: int = int((c.counters["npc_interacted"] as Dictionary).get(npc_id, 0))
		c.check("02-12", "npc_%s_interacted" % npc_id, after - before, after > before,
				"E opens the NPC response (npc_interacted, NPC turns, rig interact — dialogue UI is P4)", "focus before E = '%s'" % c.focus_id())
		c.shot("02-12_npc_%s" % npc_id)
		# NPC 몸을 8방향에서 1.5 s씩 밀기(0.75 s에 점프) — 보코 캡슐이 NPC 몸·팔 메시 속으로 들어가는지(nm)·NPC 충돌체와 겹치는지(pen)
		var on_deck_npc: bool = npc.global_position.y > 0.9
		for k: int in range(8):
			var ang: float = float(k) * PI * 0.25
			var dir := Vector3(sin(ang), 0.0, -cos(ang))
			var st: Vector3 = Vector3(npc.global_position.x, 0.0, npc.global_position.z) + dir * 1.6
			if not on_deck_npc and not c.nav.is_walkable(st):
				c.event({"type": "skip", "row": "02-12", "what": "%s:push%d" % [npc_id, k], "reason": "stand point blocked"})
				continue
			if on_deck_npc:
				await c.walk_straight(st, false, 6.0, 0.3)
			else:
				await c.go_to(st, false, 25.0, 0.3)
			c.stuck_watch = false
			c.set_seg("02-12:npc_%s:push%d" % [npc_id, k], "02-12")
			for t: int in range(90):
				c.steer(PcCore.flat(npc.global_position - c.pos()), false)
				if t == 45:
					c.input.key("SPACE", true)
				elif t == 49:
					c.input.key("SPACE", false)
				await c.tree.physics_frame
			c.input.stop()
			c.stuck_watch = true
			c.reset_stuck_window()
			if k == 0:
				c.shot("02-12_npc_%s_push" % npc_id)
			c.set_seg("02-12:move", "")
		if on_deck_npc:
			await c.leave_deck()
		c.set_seg("02-12:move", "")


# ================================================================================================ 03-4 집에 가림
func house_occlusion_row() -> void:
	var hmin: Vector3 = c.probe.house_min
	var hmax: Vector3 = c.probe.house_max
	var cx: float = (hmin.x + hmax.x) * 0.5
	var cz: float = (hmin.z + hmax.z) * 0.5
	var r: float = c.probe.capsule_radius
	# (가) 집 뒤(북쪽)에 서서 카메라가 남쪽(집 너머)에 오게
	await c.go_to(Vector3(cx, 0.0, hmin.z - 1.6), false, 40.0, 0.3)
	await c.align_camera(0.0, 3.0)
	c.set_seg("03-4:behind_house", "03-4")
	await c.seconds(3.0)
	c.shot("03-4_behind_house")
	c.set_seg("03-4:behind_house_touch", "03-4")
	await c.hold_dir(SOUTH, 1.5)                   # 벽에 등을 붙인다(카메라 쪽 = 남쪽으로 걸어 벽에 닿음)
	await c.seconds(3.0)
	c.check("03-4", "behind_house_touching_wall", snappedf(hmin.z - c.pos().z, 0.001), hmin.z - c.pos().z <= r + 0.1,
			"Boko stands against the north wall")
	c.shot("03-4_behind_house_touch")
	c.set_seg("03-4:behind_house_orbit_Q", "03-4")
	await _hold_key("Q", 3.6)
	c.set_seg("03-4:behind_house_orbit_R", "03-4")
	await _hold_key("R", 3.6)
	c.shot("03-4_behind_house_after_orbit")
	# (나) 집 벽을 따라 한 바퀴(걷기·달리기)
	var corners: Array[Vector3] = [Vector3(hmin.x - 1.1, 0.0, hmin.z - 1.1), Vector3(hmax.x + 1.1, 0.0, hmin.z - 1.1),
			Vector3(hmax.x + 1.1, 0.0, hmax.z + 1.1), Vector3(hmin.x - 1.1, 0.0, hmax.z + 1.1)]
	for run: bool in [false, true]:
		await c.go_to(corners[0], false, 40.0, 0.3)
		c.set_seg("03-4:house_loop_%s" % ("run" if run else "walk"), "03-4")
		for k: int in range(1, 5):
			await c.walk_straight(corners[k % 4], run, 8.0, 0.4)
		c.set_seg("03-4:move", "")
	c.shot("03-4_house_loop_end")
	# (다) 문(서쪽 면)에 등을 대고 Q·R 한 바퀴
	await c.go_to(Vector3(hmin.x - 1.8, 0.0, cz), false, 40.0, 0.25)
	await c.align_camera(-PI * 0.5, 3.0)
	await c.hold_combo("W", 1.2)                  # 문에 닿을 때까지 동쪽으로
	await c.settle(0.5)
	await c.face(WEST)                             # 제자리 회전 — 등이 문
	c.check("03-4", "back_to_door_distance", snappedf(hmin.x - c.pos().x, 0.001), hmin.x - c.pos().x <= r + 0.15,
			"Boko stands with the back at the door (west face)")
	c.set_seg("03-4:door_orbit_Q", "03-4")
	await _hold_key("Q", 3.6)
	c.shot("03-4_door_orbit_Q_end")
	c.set_seg("03-4:door_orbit_R", "03-4")
	await _hold_key("R", 3.6)
	c.shot("03-4_door_orbit_R_end")
	c.set_seg("03-4:move", "")


## 키를 누른 동안(+ 놓은 뒤 0.4 s) 카메라 yaw 변화를 틱마다 쌓아 돌려준다(°)
func _hold_key_turn(key_name: String, s: float) -> float:
	var total: float = 0.0
	var last: float = c.view_yaw()
	c.input.key(key_name, true)
	for t: int in range(roundi((s + 0.4) * PcCore.TICK_HZ)):
		if t == roundi(s * PcCore.TICK_HZ):
			c.input.key(key_name, false)
		await c.tree.physics_frame
		var now: float = c.view_yaw()
		total += rad_to_deg(angle_difference(last, now))
		last = now
	return total


func _hold_key(key_name: String, s: float) -> void:
	c.input.key(key_name, true)
	await c.seconds(s)
	c.input.key(key_name, false)
	await c.seconds(0.4)


# ================================================================================================ 03-5 나무에 가림
func tree_occlusion_row() -> void:
	var routes: Array = [
		["west_trees", [Vector3(-12.0, 0.0, 1.5), Vector3(-15.6, 0.0, -2.5), Vector3(-15.6, 0.0, -9.5), Vector3(-15.0, 0.0, -2.0)]],
		["east_trees", [Vector3(13.5, 0.0, -11.0), Vector3(15.2, 0.0, -6.0), Vector3(15.2, 0.0, -2.0), Vector3(14.8, 0.0, 3.0), Vector3(13.5, 0.0, 6.5)]],
		["southeast_trees", [Vector3(12.5, 0.0, 14.5), Vector3(15.0, 0.0, 15.2), Vector3(14.0, 0.0, 17.8), Vector3(12.0, 0.0, 16.0)]],
		["northwest_trees", [Vector3(-12.5, 0.0, -15.5), Vector3(-15.0, 0.0, -15.8), Vector3(-15.8, 0.0, -14.4), Vector3(-12.8, 0.0, -16.8)]],
	]
	for rt: Array in routes:
		for run: bool in [false, true]:
			var pts: Array = rt[1]
			await c.go_to(pts[0], false, 40.0, 0.4)
			c.set_seg("03-5:%s_%s" % [rt[0], "run" if run else "walk"], "03-5")
			for k: int in range(1, pts.size()):
				await c.go_to(pts[k], run, 15.0, 0.4)
			c.set_seg("03-5:move", "")
		c.shot("03-5_%s" % rt[0])
	# 나무 사이에 서서 카메라를 나무 쪽으로 — 한 바퀴
	await c.go_to(Vector3(15.2, 0.0, -6.0), false, 40.0, 0.35)
	await c.align_camera(PI * 0.5, 3.0)
	c.set_seg("03-5:tree_camera_hold", "03-5")
	await c.seconds(2.0)
	c.shot("03-5_tree_camera_hold")
	c.set_seg("03-5:tree_camera_orbit", "03-5")
	await _hold_key("Q", 3.6)
	c.set_seg("03-5:move", "")


# ================================================================================================ 03-6 급회전(대리 지표)
func sharp_turn_row() -> void:
	await c.go_to(Vector3(0.0, 0.0, 6.0), false, 30.0, 0.3)
	await c.align_camera(0.0, 2.0)
	c.set_seg("03-6:AD_alternate", "03-6")
	for k: int in range(14):
		await c.hold_combo("A" if k % 2 == 0 else "D", 0.15)
	await c.settle(0.6)
	c.set_seg("03-6:stop_S_turn", "03-6")
	for k: int in range(3):
		await c.tap("S", 3)
		await c.seconds(0.6)
		await c.tap("W", 3)
		await c.seconds(0.6)
	await c.go_to(Vector3(0.0, 0.0, 7.0), false, 30.0, 0.3)
	await c.align_camera(0.0, 2.0)
	c.set_seg("03-6:run_zigzag", "03-6")
	for step: Array in [["W", 0.9], ["WD", 0.5], ["WA", 0.5], ["D", 0.4], ["A", 0.4], ["S", 0.7], ["W", 0.6], ["SD", 0.4], ["WA", 0.5]]:
		c.input.press_combo(String(step[0]), true, c.view_yaw())
		await c.seconds(float(step[1]))
	c.input.stop()
	await c.settle(0.8)
	c.set_seg("03-6:move", "")


# ================================================================================================ 03-7 카메라 직접 돌리기
func camera_control_row() -> void:
	await c.go_to(Vector3(0.0, 0.0, 2.0), false, 30.0, 0.3)
	await c.settle(0.6)
	var y0: float = c.view_yaw()
	c.set_seg("03-7:Q_hold", "03-7")
	var dq: float = await _hold_key_turn("Q", 2.0)
	c.check("03-7", "Q_turns_left_deg", snappedf(dq, 0.1), dq > 120.0, "Q held 2 s turns the camera (yaw +, accumulated) by > 120 deg")
	c.set_seg("03-7:R_hold", "03-7")
	var dr: float = await _hold_key_turn("R", 2.0)
	c.check("03-7", "R_turns_right_deg", snappedf(dr, 0.1), dr < -120.0, "R held 2 s turns the camera (yaw -, accumulated) by > 120 deg")
	var centre := Vector2(640.0, 360.0)
	var vp_size: Vector2 = c.host.get_viewport().get_visible_rect().size
	centre = vp_size * 0.5
	for sgn: float in [1.0, -1.0]:
		y0 = c.view_yaw()
		c.set_seg("03-7:drag_%s" % ("right" if sgn > 0.0 else "left"), "03-7")
		c.input.drag_begin(centre)
		for t: int in range(60):
			c.input.drag_step(10.0 * sgn)
			await c.tree.physics_frame
		c.input.drag_end()
		await c.seconds(0.5)
		c.input.mouse_move(centre)
		var dd: float = rad_to_deg(angle_difference(y0, c.view_yaw()))
		c.check("03-7", "drag_%s_deg" % ("right" if sgn > 0.0 else "left"), snappedf(dd, 0.1), dd * sgn < -20.0,
				"right-button drag turns the camera (drag right = yaw -)")
	c.set_seg("03-7:wheel_in", "03-7")
	for k: int in range(8):
		c.input.wheel(true)
		await c.ticks(6)
	await c.seconds(1.0)
	var zin: float = float(c.cc.call(&"get_zoom"))
	c.check("03-7", "wheel_in_zoom_m", snappedf(zin, 0.01), absf(zin - 5.0) < 0.01, "wheel up zooms in to the 5 m limit")
	c.shot("03-7_zoom_in")
	c.set_seg("03-7:wheel_out", "03-7")
	for k: int in range(14):
		c.input.wheel(false)
		await c.ticks(6)
	await c.seconds(1.5)
	var zout: float = float(c.cc.call(&"get_zoom"))
	c.check("03-7", "wheel_out_zoom_m", snappedf(zout, 0.01), absf(zout - 10.0) < 0.01, "wheel down zooms out to the 10 m limit")
	c.shot("03-7_zoom_out")
	c.set_seg("03-7:wheel_back", "03-7")
	for k: int in range(6):
		c.input.wheel(true)
		await c.ticks(6)
	await c.seconds(1.0)
	c.set_seg("03-7:move", "")


# ================================================================================================ fixed-fps 확인(실시간 실행과 같은 대본)
func fps_check_with(core: PcCore) -> void:
	c = core
	await fps_check()


func fps_check() -> void:
	c.set_seg("fps:walk", "fps")
	c.input.press_combo("W", false, c.view_yaw())
	await c.seconds(3.0)
	c.set_seg("fps:run", "fps")
	c.input.press_combo("W", true, c.view_yaw())
	await c.seconds(2.0)
	c.input.stop()
	c.set_seg("fps:stop", "fps")
	await c.seconds(0.5)
	c.set_seg("fps:jump", "fps")
	await c.tap("SPACE", 4)
	await c.seconds(1.2)
	c.event({"type": "fps_final", "pos": PcLog.vec(c.pos(), 0.000001)})
	c.set_seg("fps:end", "fps")
