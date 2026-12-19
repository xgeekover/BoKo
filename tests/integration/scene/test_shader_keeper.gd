extends GdUnitTestSuite
## BUG-0094(P7-LK) — 장면에 다시 들어올 때 재질 셰이더를 새로 만들지(= GL 프로그램을 다시 컴파일하지) 않는다. headless.
## **셰이더 RID 읽기**: Material.inspect_native_shader_code()는 그 재질의 셰이더 RID를 그룹 `_native_shader_source_visualizer`의
##   `_inspect_shader(rid)`로 미뤄 부른다(Godot 4.7 — 엔진 셰이더 시각화 길) → 이 시험의 수신 노드(ShaderProbe)가 그 그룹에 들어가 RID를 받는다.
##   더미 렌더러(headless)도 RenderingServer.shader_create RID를 내고, 같은 키의 마지막 재질이 풀리면 셰이더를 지우고 다음 재질에 새 RID를 준다(실측).
## **실물**: P4 흐름 셸(main.tscn + App.boot · SceneManager S2 → ShaderKeeper · 실제 W1 허브 · s01 퍼즐 — tests/support/p4_shell.gd) · ShaderKeeper.
## **대역**: TestServices(ShellFixture — FakeClock · InMemorySaveStorage · MemoryLogSink).

const P4Shell = preload("res://tests/support/p4_shell.gd")
const FILE_SHADER: String = "res://tests/fixtures/shaders/bug_0094_keep.gdshader"


class ShaderProbe:
	extends Node
	var got: Array[RID] = []

	func _inspect_shader(rid: RID) -> void:
		got.append(rid)


var _p: P4Shell = null
var _probe: ShaderProbe = null


func before_test() -> void:
	_probe = ShaderProbe.new()
	add_child(_probe)
	_probe.add_to_group(&"_native_shader_source_visualizer")


func after_test() -> void:
	if _p != null:
		var errors: Array = _p.sh.mem_log.unconsumed_errors()
		await _p.close()
		_p = null
		assert_array(errors).override_failure_message(str(errors)).is_empty()
	if is_instance_valid(_probe):
		_probe.remove_from_group(&"_native_shader_source_visualizer")
		_probe.queue_free()
	_probe = null


## 재질들의 셰이더 RID(같은 순서) — 미뤄진 그룹 호출은 부른 순서대로 온다
func _shader_rids(mats: Array[Material]) -> Array[RID]:
	_probe.got.clear()
	for m: Material in mats:
		m.inspect_native_shader_code()
	await get_tree().process_frame
	await get_tree().process_frame
	return _probe.got.duplicate()


## root 아래 BaseMaterial3D · ShaderMaterial(셰이더 있음) · ParticleProcessMaterial(GPUParticles3D 처리 재질) — 시험 쪽 독립 구현(제품 ShaderKeeper의 훑기를 쓰지 않는다)
static func _materials(root: Node) -> Array[Material]:
	var out: Array[Material] = []
	_collect(root, out)
	return out


static func _collect(root: Node, out: Array[Material]) -> void:
	if root == null:
		return
	var found: Array[Material] = []
	if root is GeometryInstance3D:
		found.append((root as GeometryInstance3D).material_override)
		found.append((root as GeometryInstance3D).material_overlay)
	if root is MeshInstance3D:
		var mi := root as MeshInstance3D
		if mi.mesh != null:
			for i: int in range(mi.mesh.get_surface_count()):
				found.append(mi.mesh.surface_get_material(i))
		for i: int in range(mi.get_surface_override_material_count()):
			found.append(mi.get_surface_override_material(i))
	if root is MultiMeshInstance3D and (root as MultiMeshInstance3D).multimesh != null and (root as MultiMeshInstance3D).multimesh.mesh != null:
		var mesh: Mesh = (root as MultiMeshInstance3D).multimesh.mesh
		for i: int in range(mesh.get_surface_count()):
			found.append(mesh.surface_get_material(i))
	if root is GPUParticles3D:
		found.append((root as GPUParticles3D).process_material)
	for m: Material in found:
		if (m is BaseMaterial3D or m is ParticleProcessMaterial or (m is ShaderMaterial and (m as ShaderMaterial).shader != null)) and not out.has(m):
			out.append(m)
	for c: Node in root.get_children(true):
		_collect(c, out)


func _settle() -> void:
	await _p.idle(3)
	for i: int in range(5):
		await get_tree().process_frame


## @test-id BUG-0094
## 실제 W1 허브 ↔ s01 퍼즐 두 바퀴(허브 · 퍼즐 화면은 떠날 때 풀고 돌아올 때 새로 만든다 — ADR-0024 결정 5): 두 번째 방문의 허브 · 퍼즐 보드 재질이 쓰는
## 셰이더 RID가 모두 첫 방문에 이미 있던 것이다(= 장면마다 셰이더를 새로 만들어 다시 컴파일하지 않는다 — macOS 호환 렌더러는 다시 컴파일한 프로그램마다
## Metal 함수 · 파이프라인을 남겨 soak 바퀴마다 phys_footprint +12 ~ 14 MB). 고치기 전(ShaderKeeper 없음)에는 허브에만 있는 키의 셰이더가 퍼즐로 갈 때
## 풀려 두 번째 허브에 새 RID가 나와 실패한다(확인함 — 새 셰이더 14). 파티클 처리 재질을 사본으로 쥐던 1차 수정도 허브 효과 재질 9개가 새 RID라
## 실패한다(확인함 — 메모 4절).
func test_scene_reentry_reuses_material_shaders() -> void:
	_p = P4Shell.new()
	await _p.open(self)
	assert_bool(await _p.enter_world(P4Shell.W1)).override_failure_message(str(_p.transitions)).is_true()
	await _settle()
	var hub1: Array[Material] = _materials(_p.hub())
	var hub1_rids: Array[RID] = await _shader_rids(hub1)
	assert_bool(await _p.enter_stage(P4Shell.W1_S01)).override_failure_message(str(_p.transitions)).is_true()
	await _settle()
	var puz1: Array[Material] = _materials(_p.stage())
	var puz1_rids: Array[RID] = await _shader_rids(puz1)
	hub1.clear()
	puz1.clear()
	assert_bool(_p.game().leave_stage(Route.Kind.HUB).ok).is_true()
	await _settle()
	var hub2: Array[Material] = _materials(_p.hub())
	var hub2_rids: Array[RID] = await _shader_rids(hub2)
	assert_bool(await _p.enter_stage(P4Shell.W1_S01)).override_failure_message(str(_p.transitions)).is_true()
	await _settle()
	var puz2: Array[Material] = _materials(_p.stage())
	var puz2_rids: Array[RID] = await _shader_rids(puz2)
	var first: Dictionary = {}
	for r: RID in hub1_rids + puz1_rids:
		first[r] = true
	var fresh: Array[String] = []
	for i: int in range(hub2_rids.size()):
		if not first.has(hub2_rids[i]):
			fresh.append("hub %s %s" % [hub2[i].get_class(), ShaderKeeper.signature(hub2[i]).left(80)])
	for i: int in range(puz2_rids.size()):
		if not first.has(puz2_rids[i]):
			fresh.append("puzzle %s %s" % [puz2[i].get_class(), ShaderKeeper.signature(puz2[i]).left(80)])
	print("BUG_0094 hub materials %d/%d · puzzle materials %d/%d · distinct shaders first %d · new on re-entry %d · keeper held %d" % [hub1_rids.size(),
			hub2_rids.size(), puz1_rids.size(), puz2_rids.size(), first.size(), fresh.size(), _p.sh.scenes().get_shader_keeper().held_count()])
	# 시험이 뜻이 있으려면 두 장면 모두 재질을 읽었어야 한다(RID를 못 받으면 아무것도 보지 않은 것)
	assert_int(hub2_rids.size()).override_failure_message("hub shader rids %d of %d materials" % [hub2_rids.size(), hub2.size()]).is_equal(hub2.size())
	assert_int(puz2_rids.size()).override_failure_message("puzzle shader rids %d of %d materials" % [puz2_rids.size(), puz2.size()]).is_equal(puz2.size())
	assert_int(hub2.size()).is_greater(0)
	assert_int(puz2.size()).is_greater(0)
	assert_array(fresh).override_failure_message("material shaders re-created on scene re-entry (%d):\n%s" % [fresh.size(), "\n".join(fresh)]).is_empty()
	_p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")


## ShaderKeeper 단위: 같은 설정 = 서명 하나(쥔 사본 하나) · 기능이 다르면 다른 서명 · 텍스처는 BaseMaterial3D 서명에 들지 않고 사본은 텍스처를 붙잡지 않음 ·
## 쥐면 원본이 풀려도 셰이더 RID가 남고(대조: 안 쥐면 새 RID) · 파일 셰이더만 쥔다 · retain_from이 메시 표면 · override · next_pass · 파티클 재질을 본다 ·
## 파티클 처리 재질은 원본을 쥐고(사본은 원본 셰이더를 잇지 못한다 — 실측) 같은 설정의 새 재질이 그 셰이더를 받는다
func test_keeper_holds_one_copy_per_shader_key() -> void:
	var k := ShaderKeeper.new()
	var tex := GradientTexture2D.new()
	var a := StandardMaterial3D.new()
	a.vertex_color_use_as_albedo = true
	a.albedo_texture = tex
	var b := StandardMaterial3D.new()
	b.vertex_color_use_as_albedo = true
	b.albedo_color = Color(0.2, 0.4, 0.6)
	var c := StandardMaterial3D.new()
	c.vertex_color_use_as_albedo = true
	c.emission_enabled = true
	assert_str(ShaderKeeper.signature(a)).is_equal(ShaderKeeper.signature(b))
	assert_str(ShaderKeeper.signature(a)).is_not_equal(ShaderKeeper.signature(c))
	assert_bool(k.retain(a)).is_true()
	assert_bool(k.retain(b)).is_false()
	assert_bool(k.retain(c)).is_true()
	assert_int(k.held_count()).is_equal(2)
	for r: Resource in k.held():
		assert_object((r as BaseMaterial3D).albedo_texture).is_null()
		assert_bool(r == a or r == b or r == c).is_false()
	assert_object(a.albedo_texture).is_same(tex)
	# 셰이더 RID: 쥔 키는 원본이 풀려도 남는다 · 안 쥔 키는 새로 만든다(이 조사 길이 판별하는지 대조)
	var kept_before: Array[RID] = await _shader_rids([a] as Array[Material])
	var d := StandardMaterial3D.new()
	d.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	d.cull_mode = BaseMaterial3D.CULL_FRONT
	var loose_before: Array[RID] = await _shader_rids([d] as Array[Material])
	a = null
	b = null
	d = null
	await get_tree().process_frame
	var a2 := StandardMaterial3D.new()
	a2.vertex_color_use_as_albedo = true
	var d2 := StandardMaterial3D.new()
	d2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	d2.cull_mode = BaseMaterial3D.CULL_FRONT
	var after: Array[RID] = await _shader_rids([a2, d2] as Array[Material])
	assert_int(after.size()).is_equal(2)
	assert_bool(after[0] == kept_before[0]).override_failure_message("kept key got a new shader").is_true()
	assert_bool(after[1] == loose_before[0]).override_failure_message("probe does not tell a re-created shader").is_false()
	# 셰이더 재질: 파일 셰이더는 그 Shader를 쥐고, 코드로 만든 Shader는 쥐지 않는다
	var fm := ShaderMaterial.new()
	fm.shader = load(FILE_SHADER) as Shader
	var cm := ShaderMaterial.new()
	cm.shader = Shader.new()
	cm.shader.code = "shader_type spatial;\nvoid fragment() { ALBEDO = vec3(1.0); }\n"
	assert_bool(k.retain(fm)).is_true()
	assert_bool(k.retain(cm)).is_false()
	assert_bool(k.held().has(fm.shader)).is_true()
	# retain_from: 메시 표면 · override · next_pass · 파티클 재질
	var root := Node3D.new()
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	var surf := StandardMaterial3D.new()
	surf.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var nxt := StandardMaterial3D.new()
	nxt.grow = true
	surf.next_pass = nxt
	box.material = surf
	mi.mesh = box
	var ovr := StandardMaterial3D.new()
	ovr.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mi.material_override = ovr
	root.add_child(mi)
	var gp := GPUParticles3D.new()
	var ppm := ParticleProcessMaterial.new()
	ppm.color_ramp = GradientTexture1D.new()
	gp.process_material = ppm
	root.add_child(gp)
	var before: int = k.held_count()
	assert_int(k.retain_from(root)).is_equal(4)
	assert_int(k.held_count()).is_equal(before + 4)
	assert_int(k.retain_from(root)).is_equal(0)
	assert_bool(k.has_signature(ppm)).is_true()
	var ppm_held: ParticleProcessMaterial = null
	for r: Resource in k.held():
		if r is ParticleProcessMaterial:
			ppm_held = r as ParticleProcessMaterial
	assert_object(ppm_held).is_same(ppm)   # 원본 그대로(바꾸지 않음 — 램프 텍스처도 그대로)
	assert_object(ppm_held.color_ramp).is_not_null()
	assert_int(k.over_cap_count()).is_equal(0)
	root.free()
	gp = null
	# 파티클 처리 재질(곡선 텍스처 있음 — 허브 효과 꼴): 쥔 키는 처음 재질이 풀려도 같은 셰이더 · 안 쥔 키는 새 셰이더(대조)
	var pk := ShaderKeeper.new()
	var pa := _fx_process_material(true)
	assert_bool(pk.retain(pa)).is_true()
	var pa_rid: Array[RID] = await _shader_rids([pa] as Array[Material])
	var la := _fx_process_material(false)
	var la_rid: Array[RID] = await _shader_rids([la] as Array[Material])
	pa = null
	la = null
	for i: int in range(3):
		await get_tree().process_frame
	var p_after: Array[RID] = await _shader_rids([_fx_process_material(true), _fx_process_material(false)] as Array[Material])
	assert_int(p_after.size()).is_equal(2)
	assert_bool(p_after[0] == pa_rid[0]).override_failure_message("kept particle key got a new shader").is_true()
	assert_bool(p_after[1] == la_rid[0]).override_failure_message("probe does not tell a re-created particle shader").is_false()


## 허브 반짝 효과 꼴의 파티클 처리 재질(curve = 크기 곡선 텍스처 있음 — 키가 다르다)
static func _fx_process_material(curve: bool) -> ParticleProcessMaterial:
	var m := ParticleProcessMaterial.new()
	m.gravity = Vector3.ZERO
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = 0.4
	m.direction = Vector3.UP
	m.spread = 60.0
	m.initial_velocity_min = 1.2
	m.initial_velocity_max = 2.2
	m.damping_min = 1.0
	if curve:
		var c := Curve.new()
		c.add_point(Vector2(0.0, 0.0))
		c.add_point(Vector2(0.4, 1.0))
		c.add_point(Vector2(1.0, 0.0))
		var t := CurveTexture.new()
		t.width = 32
		t.curve = c
		m.scale_curve = t
	else:
		m.particle_flag_rotate_y = true
		m.color_ramp = GradientTexture1D.new()
	return m
