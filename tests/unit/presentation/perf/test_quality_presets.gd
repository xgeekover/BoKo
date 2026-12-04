extends GdUnitTestSuite
## PB — 품질 프리셋 적용·그림자 정책(TEST_PLAN §3.13 PB-T06·PB-T04, PERFORMANCE_PLAN §6·§5.4·§5.5).
## **실물만**(대역 없음): QualityPresets를 실제 노드 트리(headless — 렌더 없이 속성 값만)에 적용하고, 그림자 정책의 정적 부분은
## scene_perf_check.gd를 견본·실제 프로젝트에 돌린다. 기대값은 PERFORMANCE_PLAN §6 표를 **이 파일에 따로 적은 것**이다
## (QualityPresets.TABLE을 읽어 비교하면 표를 잘못 옮겨도 통과하므로).

const SceneCheck = preload("res://tools/development/scene_perf_check.gd")
const FIX := "res://tests/fixtures/scene_perf_check/"

## PERFORMANCE_PLAN §6 표(+ §5.4 SH-3) — 문서에서 옮겨 적음
const EXPECTED: Dictionary = {
	&"low": {"shadow": false, "mode": -1, "dist": 0.0, "msaa": Viewport.MSAA_DISABLED, "scale": 0.75, "density": 60, "range": 40.0,
			"glow": false, "particles": 0.5, "blob": true, "puzzle_scale": 0.75, "puzzle_cap": 1.0, "edit_hz": 30},
	&"medium": {"shadow": true, "mode": DirectionalLight3D.SHADOW_ORTHOGONAL, "dist": 30.0, "msaa": Viewport.MSAA_2X, "scale": 1.0,
			"density": 100, "range": 60.0, "glow": false, "particles": 1.0, "blob": false, "puzzle_scale": 1.0, "puzzle_cap": 2.1,
			"edit_hz": 30},
	&"high": {"shadow": true, "mode": DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, "dist": 50.0, "msaa": Viewport.MSAA_4X,
			"scale": 1.0, "density": 100, "range": 80.0, "glow": true, "particles": 1.0, "blob": false, "puzzle_scale": 1.0,
			"puzzle_cap": 3.7, "edit_hz": 0},
}
const SHADOW_MAP: Dictionary = {&"medium": 2048, &"high": 4096}


## 시험 장면: 방향광 2개(주 = 그룹 boko_sun, 트리 순서는 둘째) · Omni·Spot(그림자 켠 채로 저장된 꼴) · WorldEnvironment · 카메라 환경 ·
## 소품 MultiMesh 100개(그룹 boko_prop) · 소품 MeshInstance3D · 보드 타일 MultiMesh 100개(그룹 없음 — 줄이면 안 됨) · 입자 · 발밑 그림자
func _scene() -> Node3D:
	var root: Node3D = auto_free(Node3D.new())
	root.name = "Hub"
	var fill := DirectionalLight3D.new()
	fill.name = "Fill"
	fill.shadow_enabled = true
	root.add_child(fill)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.add_to_group(QualityPresets.SUN_GROUP)
	root.add_child(sun)
	var omni := OmniLight3D.new()
	omni.name = "Lamp"
	omni.shadow_enabled = true
	root.add_child(omni)
	var spot := SpotLight3D.new()
	spot.name = "Spot"
	spot.shadow_enabled = true
	root.add_child(spot)
	var we := WorldEnvironment.new()
	we.name = "Env"
	we.environment = Environment.new()
	root.add_child(we)
	var cam := Camera3D.new()
	cam.name = "Cam"
	cam.environment = Environment.new()
	root.add_child(cam)
	root.add_child(_multimesh("Trees", true))
	root.add_child(_multimesh("Tiles", false))
	var rock := MeshInstance3D.new()
	rock.name = "Rock"
	rock.add_to_group(QualityPresets.PROP_GROUP)
	root.add_child(rock)
	var sparks := GPUParticles3D.new()
	sparks.name = "Sparks"
	root.add_child(sparks)
	var blob := MeshInstance3D.new()
	blob.name = "BlobShadow"
	blob.add_to_group(QualityPresets.BLOB_SHADOW_GROUP)
	root.add_child(blob)
	return root


func _multimesh(node_name: String, prop: bool) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = BoxMesh.new()
	mm.instance_count = 100
	mmi.multimesh = mm
	if prop:
		mmi.add_to_group(QualityPresets.PROP_GROUP)
	return mmi


func _shadow_casters_of(root: Node) -> Array:
	var out: Array = []
	for c: Dictionary in QualityPresets.shadow_casters(root):
		out.append("%s:%s" % [String(c["type"]), String(c["path"])])
	return out


## @test-id PB-T06
func test_quality_presets_apply() -> void:
	var vp: SubViewport = auto_free(SubViewport.new())
	add_child(vp)
	var root := _scene()
	# 높은 품질부터 내려가며(같은 장면에 연달아 적용해도 값이 표와 같아야 한다 — 밀도는 처음 개수 기준)
	for q: StringName in [&"high", &"medium", &"low", &"high"]:
		var e: Dictionary = EXPECTED[q]
		var rep := QualityPresets.apply(q, root, vp)
		assert_str(String(rep["quality"])).is_equal(String(q))
		# 뷰포트: MSAA·3D 해상도 배율
		assert_int(int(vp.msaa_3d)).override_failure_message("msaa %s" % q).is_equal(int(e["msaa"]))
		assert_float(vp.scaling_3d_scale).override_failure_message("scale %s" % q).is_equal_approx(float(e["scale"]), 0.0001)
		# 빛
		var sun := root.get_node("Sun") as DirectionalLight3D
		assert_bool(sun.shadow_enabled).override_failure_message("sun shadow %s" % q).is_equal(bool(e["shadow"]))
		if bool(e["shadow"]):
			assert_int(int(sun.directional_shadow_mode)).is_equal(int(e["mode"]))
			assert_float(sun.directional_shadow_max_distance).is_equal_approx(float(e["dist"]), 0.0001)
			assert_int(int(rep["shadow_map_size"])).is_equal(int(SHADOW_MAP[q]))
		# Environment: glow는 high만(§5.5)
		assert_bool((root.get_node("Env") as WorldEnvironment).environment.glow_enabled).is_equal(bool(e["glow"]))
		assert_bool((root.get_node("Cam") as Camera3D).environment.glow_enabled).is_equal(bool(e["glow"]))
		assert_int(int(rep["glow_environments"])).is_equal(2)
		# 소품 밀도·보이는 거리 — 그룹 없는 보드 타일은 그대로(-1 = 전부)
		assert_int((root.get_node("Trees") as MultiMeshInstance3D).multimesh.visible_instance_count).is_equal(int(e["density"]))
		assert_int((root.get_node("Tiles") as MultiMeshInstance3D).multimesh.visible_instance_count).is_equal(-1)
		assert_float((root.get_node("Trees") as GeometryInstance3D).visibility_range_end).is_equal_approx(float(e["range"]), 0.0001)
		assert_float((root.get_node("Rock") as GeometryInstance3D).visibility_range_end).is_equal_approx(float(e["range"]), 0.0001)
		assert_float((root.get_node("Tiles") as GeometryInstance3D).visibility_range_end).is_equal(0.0)
		assert_int(int(rep["props"])).is_equal(2)
		# 입자 양·발밑 원형 그림자(SH-4 — low에서만)
		assert_float((root.get_node("Sparks") as GPUParticles3D).amount_ratio).is_equal_approx(float(e["particles"]), 0.0001)
		assert_bool((root.get_node("BlobShadow") as Node3D).visible).is_equal(bool(e["blob"]))
		# 퍼즐 SubViewport 값(적용은 P3 퍼즐 화면 — 표 값만)
		var v := QualityPresets.values(q)
		assert_float(float(v["puzzle_render_scale"])).is_equal_approx(float(e["puzzle_scale"]), 0.0001)
		assert_float(float(v["puzzle_pixel_cap_mp"])).is_equal_approx(float(e["puzzle_cap"]), 0.0001)
		assert_int(int(v["puzzle_edit_update_hz"])).is_equal(int(e["edit_hz"]))
	# 디버그·벤치 인수 --quality=… · 모르는 값 → 기본 low(첫 실행 기본 F-9)
	assert_str(String(QualityPresets.quality_from_args(PackedStringArray(["--bench=BENCH-02", "--quality=high"])))).is_equal("high")
	assert_str(String(QualityPresets.quality_from_args(PackedStringArray(["--quality=ultra"])))).is_equal("low")
	assert_str(String(QualityPresets.quality_from_args(PackedStringArray([]), &"medium"))).is_equal("medium")
	assert_str(String(QualityPresets.normalize(&"nope"))).is_equal("low")
	assert_array(QualityPresets.QUALITIES).is_equal([&"low", &"medium", &"high"])
	# 그림자 지도 크기(§6 "2048" / "4096"): 엔진에 방향 그림자 아틀라스 크기를 읽는 함수가 없다(Godot 4.7.2 RenderingServer —
	# directional_shadow_atlas_set_size만, 실측) → 적용 기록(rep)만 보면 실제 적용 호출을 지워도 통과한다(수정 라운드 B-05 — 검토 변이 M2).
	# 그래서 ① 표 값을 문서 값과 대조하고 ② apply() 본문(주석 뺀 코드)이 그 표 값을 RenderingServer 적용 호출에 넘기는지 소스로 본다.
	# (주입 가능한 적용 지점으로 바꾸는 것은 quality_presets.gd 변경 — PHASE2_NOTES_FX2 Q-FX2-1)
	for q: StringName in SHADOW_MAP.keys():
		assert_int(int(QualityPresets.values(q)["shadow_map_size"])).is_equal(int(SHADOW_MAP[q]))
	assert_str(_shadow_atlas_call_problem(FileAccess.get_file_as_string("res://presentation/app/perf/quality_presets.gd"))).is_empty()
	# 판별력 확인(검사 함수 자체): 호출을 지운 꼴·고정 숫자를 넘기는 꼴·주석으로 막은 꼴은 문제로 잡는다
	var body := "static func apply(q: StringName) -> Dictionary:\n\tvar v: Dictionary = TABLE[q]\n\tif want_shadow:\n%s\n\treturn {}\n"
	assert_str(_shadow_atlas_call_problem(body % "\t\tpass")).is_not_empty()
	assert_str(_shadow_atlas_call_problem(body % "\t\tRenderingServer.directional_shadow_atlas_set_size(2048, true)")).is_not_empty()
	assert_str(_shadow_atlas_call_problem(body % "\t\t# RenderingServer.directional_shadow_atlas_set_size(int(v[\"shadow_map_size\"]), true)")).is_not_empty()
	assert_str(_shadow_atlas_call_problem(body % "\t\tRenderingServer.directional_shadow_atlas_set_size(int(v[\"shadow_map_size\"]), true)")).is_empty()
	assert_str(_shadow_atlas_call_problem(body % "\t\tvar size := int(v[\"shadow_map_size\"])\n\t\tRenderingServer.directional_shadow_atlas_set_size(size, true)")).is_empty()


## apply() 본문에서 RenderingServer.directional_shadow_atlas_set_size(…)가 표 값(shadow_map_size — 직접 또는 그 값을 담은 지역 변수)을
## 받는지. 문제가 없으면 "", 있으면 이유.
func _shadow_atlas_call_problem(source: String) -> String:
	var lines := source.split("\n")
	var start := -1
	for i: int in range(lines.size()):
		if lines[i].begins_with("static func apply("):
			start = i
			break
	if start < 0:
		return "no static func apply("
	var code: Array[String] = []
	for i: int in range(start + 1, lines.size()):
		var l: String = lines[i]
		if l.begins_with("func ") or l.begins_with("static func ") or l.begins_with("const ") or l.begins_with("var "):
			break
		var hash_at := l.find("#")
		code.append(l.substr(0, hash_at) if hash_at >= 0 else l)
	var call_re := RegEx.create_from_string("RenderingServer\\.directional_shadow_atlas_set_size\\(\\s*([^,)]+)")
	for l: String in code:
		var m := call_re.search(l)
		if m == null:
			continue
		var arg := m.get_string(1).strip_edges()
		if arg.contains("shadow_map_size"):
			return ""
		for other: String in code:
			if (other.contains("var " + arg) or other.contains(arg + " =")) and other.contains("shadow_map_size"):
				return ""
		return "atlas size argument '%s' does not come from shadow_map_size" % arg
	return "apply() does not call RenderingServer.directional_shadow_atlas_set_size"


## @test-id PB-T04
func test_shadow_policy() -> void:
	# ① 실행 중 정책(SH-1·SH-2): 품질마다 그림자를 켠 광원 ≤ 1이고 그것은 Directional뿐, Omni·Spot 그림자 0. low = 0개
	var root := _scene()
	for q: StringName in [&"low", &"medium", &"high"]:
		QualityPresets.apply(q, root, null)
		var casters := _shadow_casters_of(root)
		if q == &"low":
			assert_array(casters).override_failure_message("low %s" % str(casters)).is_empty()
		else:
			assert_array(casters).override_failure_message("%s %s" % [q, str(casters)]).is_equal(["DirectionalLight3D:Sun"])
		assert_bool((root.get_node("Lamp") as Light3D).shadow_enabled).is_false()
		assert_bool((root.get_node("Spot") as Light3D).shadow_enabled).is_false()
	# 주 방향광 그룹이 없으면 트리 순서 첫 DirectionalLight3D 하나만
	var plain: Node3D = auto_free(Node3D.new())
	var a := DirectionalLight3D.new()
	a.name = "A"
	var b := DirectionalLight3D.new()
	b.name = "B"
	b.shadow_enabled = true
	plain.add_child(a)
	plain.add_child(b)
	QualityPresets.apply(&"medium", plain, null)
	assert_array(_shadow_casters_of(plain)).is_equal(["DirectionalLight3D:A"])
	# ② 저장된 씬의 기본값은 low 정책(정적 — scene_perf_check): 위반 견본에서 Directional 저장 켬·인스턴스 덮어쓰기 켬·Omni·Spot을 잡는다
	var shadow_codes: Array = []
	for v: Dictionary in SceneCheck.run(FIX + "bad/")["violations"]:
		if String(v["code"]).begins_with("SHADOW_") or (String(v["code"]) == "GD_FORBIDDEN_SETTING"
				and String(v["detail"]).begins_with("shadow_enabled")):
			shadow_codes.append("%s:%d %s %s" % [String(v["file"]), int(v["line"]), String(v["code"]), String(v["detail"])])
	shadow_codes.sort()
	assert_array(shadow_codes).is_equal([
		"modules/demo_isle/scenes/hub.tscn:11 SHADOW_SAVED_ON (instance) LampPost",
		"presentation/explore/heavy_env.tscn:35 SHADOW_SAVED_ON DirectionalLight3D Sun",
		"presentation/explore/heavy_env.tscn:38 SHADOW_OMNI_SPOT OmniLight3D Lamp",
		"presentation/explore/heavy_env.tscn:41 SHADOW_OMNI_SPOT SpotLight3D Spot",
		"presentation/procedural/heavy_builder.gd:25 GD_FORBIDDEN_SETTING shadow_enabled = true (set_shadow)",
		"presentation/procedural/heavy_builder.gd:8 GD_FORBIDDEN_SETTING shadow_enabled = true",
	])
	# 통과 견본(그림자 false 저장·2D 빛 그림자)과 실제 프로젝트에는 그림자 위반 0
	for root_path: String in [FIX + "ok/", "res://"]:
		var hits: Array = []
		for v: Dictionary in SceneCheck.run(root_path)["violations"]:
			if String(v["code"]).begins_with("SHADOW_") or String(v["detail"]).begins_with("shadow_enabled"):
				hits.append(SceneCheck.format_violation(v))
		assert_array(hits).override_failure_message(root_path + " " + str(hits)).is_empty()
