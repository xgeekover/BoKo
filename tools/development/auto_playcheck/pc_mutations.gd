extends RefCounted
## [자동 대리 점검 — class_name 없음, preload로 쓴다] **검출기 판별력 — 일부러 넣은 고장**(PHASE2_AUTO_CHECK_BRIEF §3). 게임 코드는 고치지
## 않고 이 실행 안에서만 상태를 바꾼다(끝나면 되돌림). 고장 구간마다 pc_core.mutation = 이름 → frames.jsonl `mut` · events `mut`에 남고,
## analyze_playcheck.py가 "그 구간 안에서 기대한 검출기가 울렸는가"를 판정한다(못 울리면 그 검출기 결과는 쓰지 않는다). 고장 밖 구간은
## 아무 검출기도 울리지 않아야 한다(기준선 M0).
## 고장 목록(이름 → 기대 검출기):
##   M0_baseline → 없음 · M1_house_shape_off(집 벽 충돌 모양 끄고 걸어 들어감) → hv · M2_boko_in_house(집 안으로 옮김) → hv·pen ·
##   M2b_straddle_wall(벽에 반쯤 박음) → pen · M3_block_movement(보코 물리 처리 멈춤 + 이동 키) → stuck · M4_camera_in_wall → ci·cn ·
##   M5_boko_behind_camera → offscreen · M6_tree_mesh / M6b_rock_mesh(나무 줄기·바위 가장자리에 옮김) → vm · M6c_npc_mesh → nm ·
##   M7_teleport → teleport · M8_speed_spike(속도 25 m/s) → spike · M9_occlusion(카메라를 집 너머에 고정) → occlusion ·
##   M10_camera_snap(카메라 60° 한 틱) → cam_snap · M11_nan(기록 단계 NaN — 물리에 넣으면 엔진이 깨진다) → nan · M12_beyond_fence → fx ·
##   M13_boko_mesh_in_wall(보코를 집 벽면에 반쯤 박음 — 몸 가운데가 벽면 위) → bvis(F-9 기록 전용 측정 "보이는 메시 침투 깊이"의 판별력) ·
##   M14_camera_on_chest(카메라 컨트롤러를 멈추고 카메라를 보코 가슴 0.5 m 뒤에 — GAME_DESIGN §4.1.3 ②) → cam_close(P3 착수 묶음 Q-FX3-2)
## 공개 메서드 place_at(PlayerController)·노드 속성(set_physics_process·CollisionShape3D.disabled·Camera3D 변환)만 쓴다.

const PcCore = preload("res://tools/development/auto_playcheck/pc_core.gd")

const EXPECT: Dictionary = {
	"M0_baseline": [], "M1_house_shape_off": ["hv"], "M2_boko_in_house": ["hv", "pen"], "M2b_straddle_wall": ["pen"],
	"M3_block_movement": ["stuck"], "M4_camera_in_wall": ["ci", "cn"], "M5_boko_behind_camera": ["offscreen"],
	"M6_tree_mesh": ["vm"], "M6b_rock_mesh": ["vm"], "M6c_npc_mesh": ["nm"], "M7_teleport": ["teleport"], "M8_speed_spike": ["spike"],
	"M9_occlusion": ["occlusion", "occlusion_vis"], "M10_camera_snap": ["cam_snap"], "M11_nan": ["nan"], "M12_beyond_fence": ["fx"],
	"M13_boko_mesh_in_wall": ["bvis"], "M14_camera_on_chest": ["cam_close"],
}
const M14_CHEST_DISTANCE: float = 0.5   # 가슴(발밑 + 0.6 m)에서 카메라까지 — 정본 ② 1.0 m의 절반

var c: PcCore = null


func run(core: PcCore) -> void:
	c = core
	c.event({"type": "mutation_plan", "expect": EXPECT})
	var hmin: Vector3 = c.probe.house_min
	var hmax: Vector3 = c.probe.house_max
	var cz: float = (hmin.z + hmax.z) * 0.5
	var cx: float = (hmin.x + hmax.x) * 0.5
	# --- M0 기준선: 넓은 곳 걷기 2 s
	await c.go_to(Vector3(0.0, 0.0, 2.0), false, 30.0, 0.4)
	await _begin("M0_baseline")
	await c.hold_dir(Vector3(0.0, 0.0, -1.0), 2.0)
	await _end()
	await _clear()
	# --- M1 집 벽 충돌 모양 끄고 서쪽 면으로 걸어 들어감
	await c.go_to(Vector3(hmin.x - 2.0, 0.0, cz), false, 30.0, 0.3)
	await c.align_camera(-PI * 0.5, 3.0)
	var house_shape: CollisionShape3D = _shape_of(c.content.get_node_or_null(^"Terrain/House"))
	if house_shape != null:
		house_shape.set_deferred(&"disabled", true)
		await c.ticks(2)
		await _begin("M1_house_shape_off")
		c.stuck_watch = false
		c.input.press_combo("W", false, c.view_yaw())
		await c.until(func() -> bool: return c.pos().x > hmax.x + 0.9, 6.0)
		c.input.stop()
		await _end()
		house_shape.set_deferred(&"disabled", false)
		c.stuck_watch = true
		await _clear()
	else:
		c.event({"type": "mutation_skipped", "name": "M1_house_shape_off", "reason": "House collision shape not found"})
	# --- M2 집 안으로 옮김 · M2b 벽에 반쯤
	await _place_window("M2_boko_in_house", Vector3(cx, 0.0, cz), Vector3(hmin.x - 2.0, 0.0, cz))
	await _place_window("M2b_straddle_wall", Vector3(hmin.x + 0.12, 0.0, cz), Vector3(hmin.x - 2.0, 0.0, cz))
	# --- M13 보이는 메시 침투(F-9 기록 전용 측정의 판별력): 몸 가운데를 서쪽 벽면 위에(문 옆 — 몸 절반이 벽 속)
	await _place_window("M13_boko_mesh_in_wall", Vector3(hmin.x, 0.0, cz + 1.4), Vector3(hmin.x - 2.0, 0.0, cz + 1.4))
	# --- M3 보코 이동을 막기(물리 처리 멈춤) + 이동 키 → 끼임 감시 → 반대 키로도 못 빠짐
	await c.go_to(Vector3(0.0, 0.0, 2.0), false, 30.0, 0.4)
	await _begin("M3_block_movement")
	c.player.set_physics_process(false)
	c.reset_stuck_window()
	await c.hold_dir(Vector3(0.0, 0.0, -1.0), 4.8)
	c.player.set_physics_process(true)
	await _end()
	await _clear()
	# --- M4 카메라를 벽 속으로
	await c.go_to(Vector3(hmin.x - 2.5, 0.0, cz), false, 30.0, 0.4)
	await c.settle(0.5)
	c.cc.set_physics_process(false)
	await _begin("M4_camera_in_wall")
	c.camera.global_position = Vector3(cx, 1.5, cz)
	await c.ticks(8)
	await _end()
	c.cc.set_physics_process(true)
	await _clear()
	# --- M5 보코를 카메라 뒤로
	await c.go_to(Vector3(0.0, 0.0, -6.0), false, 30.0, 0.4)
	await c.align_camera(0.0, 3.0)
	await c.settle(0.5)
	c.cc.set_physics_process(false)
	await c.ticks(1)
	var cam: Transform3D = c.camera.global_transform
	var back: Vector3 = PcCore.flat(cam.basis.z).normalized()
	var behind := Vector3(cam.origin.x, 0.0, cam.origin.z) + back * 8.0
	await _begin("M5_boko_behind_camera")
	c.player.call(&"place_at", behind, -back)
	c.camera.global_transform = cam          # place_at이 카메라를 등 뒤로 바로 옮긴다(snap) — 고장 = 카메라는 그대로
	await c.ticks(8)
	await _end()
	c.cc.set_physics_process(true)
	c.player.call(&"place_at", Vector3(0.0, 0.0, -6.0), Vector3(0.0, 0.0, -1.0))
	await _clear()
	# --- M6 나무 줄기 · 바위 가장자리 · NPC 몸에 옮김(보이는 메시 검출기)
	var trees: Array = c.consts.get("TREES", [])
	if not trees.is_empty():
		var t0: Array = trees[trees.size() - 3]      # 동쪽 둥근 나무(17.2, 0.5) 근처 — 섬 안쪽
		var tp := Vector3(float(t0[2]), 0.0, float(t0[3]))
		await _place_window("M6_tree_mesh", tp + Vector3(-0.05, 0.0, 0.0), tp + PcCore.flat(-tp).normalized() * 3.0)
	var big: Array = c.consts.get("BIG_ROCKS", [])
	if not big.is_empty():
		var b0: Array = big[0]
		var bp := Vector3(float(b0[2]), 0.0, float(b0[3]))
		var rr: float = _rock_radius(bp)
		var inward: Vector3 = PcCore.flat(-bp).normalized()
		# 캡슐(발 위 0.33~1.17 m)이 바위 **윗면**에 걸치게: 발 = 바위 꼭대기 − 0.75 m(가운데가 윗면) — 메시 속에 통째로 들어가면 면과 닿지 않는다
		var top: float = _rock_top(bp)
		await _place_window("M6b_rock_mesh", bp + Vector3(0.0, maxf(top - 0.75, 0.0), 0.0), bp + inward * (rr + 2.5))
	for npc_id: String in c.probe.npc_ids:
		var npc: Node3D = c.npc_node(npc_id)
		if npc == null or npc.global_position.y > 0.9:
			continue
		var front: Vector3 = PcCore.dir_of(npc.rotation.y)
		await _place_window("M6c_npc_mesh", Vector3(npc.global_position.x, 0.0, npc.global_position.z) + front * 0.3,
				Vector3(npc.global_position.x, 0.0, npc.global_position.z) + front * 2.0)
		break
	# --- M7 순간 이동(복귀 아님)
	await c.go_to(Vector3(-2.0, 0.0, 2.0), false, 30.0, 0.4)
	await c.settle(0.5)
	await _begin("M7_teleport")
	c.player.call(&"place_at", Vector3(3.0, 0.0, 4.0), Vector3(0.0, 0.0, -1.0))
	await c.ticks(4)
	await _end()
	await _clear()
	# --- M8 속도 튐
	await c.go_to(Vector3(-6.0, 0.0, 3.0), false, 30.0, 0.4)
	await c.settle(0.5)
	await _begin("M8_speed_spike")
	c.player.velocity = Vector3(25.0, 0.0, 0.0)
	await c.ticks(30)
	await _end()
	await c.settle(1.5)
	await _clear()
	# --- M9 가림: 보코는 집 북쪽, 카메라를 집 남쪽에 고정(시선이 집을 지남) 1 s
	await c.go_to(Vector3(cx, 0.0, hmin.z - 1.6), false, 40.0, 0.4)
	await c.settle(0.5)
	c.cc.set_physics_process(false)
	await _begin("M9_occlusion")
	var eye := Vector3(cx, 1.6, hmax.z + 2.0)
	c.camera.global_transform = Transform3D(Basis.looking_at(c.pos() + Vector3.UP * 0.6 - eye, Vector3.UP), eye)
	await c.ticks(60)
	await _end()
	c.cc.set_physics_process(true)
	await _clear()
	# --- M10 카메라 한 틱 60° 돌림
	await c.go_to(Vector3(0.0, 0.0, 2.0), false, 30.0, 0.4)
	await c.settle(0.5)
	c.cc.set_physics_process(false)
	await c.ticks(2)
	await _begin("M10_camera_snap")
	var cxf: Transform3D = c.camera.global_transform
	c.camera.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(60.0)) * cxf.basis, cxf.origin)
	await c.ticks(3)
	await _end()
	c.cc.set_physics_process(true)
	await _clear()
	# --- M14 카메라를 가슴 0.5 m 뒤에(카메라 컨트롤러 멈춤 — 넓은 곳이라 충돌체와는 닿지 않는다: cam_close만의 판별력)
	await c.go_to(Vector3(0.0, 0.0, 2.0), false, 30.0, 0.4)
	await c.settle(0.5)
	c.cc.set_physics_process(false)
	await c.ticks(2)
	await _begin("M14_camera_on_chest")
	var chest: Vector3 = c.pos() + Vector3.UP * 0.6
	var behind14: Vector3 = PcCore.flat(c.camera.global_transform.basis.z).normalized()
	var eye14: Vector3 = chest + behind14 * M14_CHEST_DISTANCE
	c.camera.global_transform = Transform3D(Basis.looking_at(chest - eye14, Vector3.UP), eye14)
	await c.ticks(6)
	await _end()
	c.cc.set_physics_process(true)
	await c.settle(1.0)        # 되돌리는 구간(restore:) 안에서 카메라가 제자리로 돌아올 때까지 — 고장 밖 기준선에 섞이지 않게
	await _clear()
	# --- M11 NaN(기록 단계)
	await _begin("M11_nan")
	c.probe.inject_nan = true
	await c.ticks(2)
	c.probe.inject_nan = false
	await _end()
	await _clear()
	# --- M12 울타리 너머
	await _begin("M12_beyond_fence")
	c.player.call(&"place_at", Vector3(0.0, 0.3, -c.probe.island_half - 0.6), Vector3(0.0, 0.0, -1.0))
	await c.ticks(6)
	await _end()
	await c.until(func() -> bool: return int(c.counters["recoveries"]) > 0 and not c.is_recovering(), 6.0)
	await c.settle(1.0)
	await _clear()
	c.event({"type": "mutation_done"})


func _begin(mut_name: String) -> void:
	c.mutation = mut_name
	c.set_seg("mut:" + mut_name, "mut")
	c.event({"type": "mut", "phase": "start", "name": mut_name, "expect": EXPECT.get(mut_name, [])})
	await c.ticks(1)
	c.shot("mut_%s" % mut_name)


## 고장 구간 끝 → 되돌리는 구간("restore:<이름>" — 되돌릴 때의 순간 이동·카메라 복귀는 판정하지 않는다)
func _end() -> void:
	await c.ticks(2)
	c.event({"type": "mut", "phase": "end", "name": c.mutation})
	c.mutation = "restore:" + c.mutation
	c.set_seg("mut:restore", "")


func _clear() -> void:
	await c.ticks(8)
	c.mutation = ""
	c.set_seg("mut:between", "")


## 옮긴 자리에서 6틱 관찰 → 원래 자리로
func _place_window(mut_name: String, at: Vector3, back_to: Vector3) -> void:
	await c.go_to(back_to, false, 30.0, 0.5)
	await c.settle(0.5)
	c.stuck_watch = false
	await _begin(mut_name)
	# 옮긴 자리를 유지하려고 고장 구간 동안 보코 물리 처리를 멈춘다(멈추지 않으면 같은 틱 move_and_slide가 겹침을 밀어내 관찰 전에 빠진다 — 실측)
	c.player.call(&"place_at", at, PcCore.flat(at - back_to))
	c.player.set_physics_process(false)
	await c.ticks(6)
	await _end()
	c.player.set_physics_process(true)
	c.player.call(&"place_at", back_to, PcCore.flat(at - back_to))
	c.stuck_watch = true
	await _clear()


func _shape_of(body: Node) -> CollisionShape3D:
	if body == null:
		return null
	for ch: Node in body.get_children():
		if ch is CollisionShape3D:
			return ch as CollisionShape3D
	return null


## 그 자리 큰 바위 껍질의 가장 높은 점(y)
func _rock_top(at: Vector3) -> float:
	var decor: Node = c.content.get_node_or_null(^"Terrain/Decor")
	var top: float = 1.0
	var best_d: float = INF
	if decor == null:
		return top
	for n: Node in decor.get_children():
		if not String(n.name).begins_with("Rock"):
			continue
		var cs: CollisionShape3D = _shape_of(n)
		var hull: ConvexPolygonShape3D = (cs.shape as ConvexPolygonShape3D) if cs != null else null
		if hull == null or hull.points.is_empty():
			continue
		var ctr := Vector3.ZERO
		var hi: float = 0.0
		for q: Vector3 in hull.points:
			ctr += q
			hi = maxf(hi, q.y)
		ctr /= float(hull.points.size())
		var d: float = Vector2(ctr.x - at.x, ctr.z - at.z).length()
		if d < best_d:
			best_d = d
			top = hi
	return top


## 큰 바위의 충돌 껍질 수평 반지름(Terrain/Decor/Rock* 가운데 그 자리에 가장 가까운 것)
func _rock_radius(at: Vector3) -> float:
	var decor: Node = c.content.get_node_or_null(^"Terrain/Decor")
	var best: float = 0.8
	var best_d: float = INF
	if decor == null:
		return best
	for n: Node in decor.get_children():
		if not String(n.name).begins_with("Rock"):
			continue
		var cs: CollisionShape3D = _shape_of(n)
		var hull: ConvexPolygonShape3D = (cs.shape as ConvexPolygonShape3D) if cs != null else null
		if hull == null or hull.points.is_empty():
			continue
		var ctr := Vector3.ZERO
		for q: Vector3 in hull.points:
			ctr += q
		ctr /= float(hull.points.size())
		var d: float = Vector2(ctr.x - at.x, ctr.z - at.z).length()
		if d < best_d:
			best_d = d
			var rad: float = 0.0
			for q: Vector3 in hull.points:
				rad = maxf(rad, Vector2(q.x - ctr.x, q.z - ctr.z).length())
			best = rad
	return best
