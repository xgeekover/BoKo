extends GdUnitTestSuite
## PB — 씬·리소스 성능 정적 검사기 `tools/development/scene_perf_check.gd`(TEST_PLAN §3.13 PB-T03, PERFORMANCE_PLAN §5.5·§5.4).
## **실물만**(대역 없음): 같은 프로세스에서 검사 본체 run()을 견본·실제 프로젝트에 돌리고, C4와 같은 CLI를 하위 프로세스로 한 번 돌린다.
## 견본 `tests/fixtures/scene_perf_check/{bad,ok}/`(.gdignore — 엔진이 가져오지 않는다)로 검사기 자기 검증.

const SceneCheck = preload("res://tools/development/scene_perf_check.gd")
const FIX := "res://tests/fixtures/scene_perf_check/"


func _lines(report: Dictionary) -> Array:
	var out: Array = []
	for v: Dictionary in report["violations"]:
		out.append(SceneCheck.format_violation(v))
	out.sort()
	return out


func _expected(path: String) -> Array:
	var out: Array = []
	for l: String in FileAccess.get_file_as_string(path).split("\n"):
		if not l.strip_edges().is_empty():
			out.append(l)
	out.sort()
	return out


func _codes(report: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for v: Dictionary in report["violations"]:
		out[String(v["code"])] = int(out.get(String(v["code"]), 0)) + 1
	return out


## @test-id PB-T03
func test_no_forbidden_post_processing() -> void:
	# ① 위반 견본: 기대 목록과 정확히 같다 — Environment 6종·CameraAttributes 3종·금지 노드(VoxelGI·LightmapGI·ReflectionProbe·
	#    BackBufferCopy·입자 충돌/끌개)·화면 읽기 셰이더(.gdshader·씬 안 Shader code·.gd 문자열)·입자 충돌·입자 합 > 200·그림자(PB-T04와 공유)·
	#    .gd 리터럴 대입·세터(set_ssao_enabled(true)·set_shadow(true))·set("…", true)·ClassDB.instantiate("금지 노드")(수정 라운드 B-07) ·
	#    대상 밖: 주석·비교(==)·여러 줄 문자열 안의 가짜 머리 줄·tools/·.gdignore 폴더 /
	#    경고만: 바이너리(.scn·.res) — 모듈 밖 · 모듈 안(builtin — U-MS-20 경고, Queen D-082 CR-K2. 보안 규칙은 FULL 프로브가 본다)
	var bad := SceneCheck.run(FIX + "bad/")
	assert_array(_lines(bad)).is_equal(_expected(FIX + "expected_bad.txt"))
	assert_int(int(bad["files"])).is_equal(8)
	var warns: Array = []
	for w: Dictionary in bad["warnings"]:
		warns.append(SceneCheck.format_violation(w, "SCENE_PERF_WARNING"))
	assert_array(warns).is_equal(["SCENE_PERF_WARNING modules/demo_isle/scenes/hub_baked.scn:0 BINARY_SCENE_UNCHECKED builtin binary "
			+ ".scn in a module is not checked by scene_perf_check — save it as text (.tscn/.tres)",
			"SCENE_PERF_WARNING presentation/explore/sky_env.res:0 BINARY_SCENE_UNCHECKED binary .res is not "
			+ "checked by scene_perf_check — save it as text (.tscn/.tres)"])
	var codes := _codes(bad)
	assert_int(int(codes.get("ENV_FORBIDDEN", 0))).is_equal(8)
	assert_int(int(codes.get("CAMERA_ATTR_FORBIDDEN", 0))).is_equal(3)
	assert_int(int(codes.get("FORBIDDEN_NODE", 0))).is_equal(7)
	assert_int(int(codes.get("SCREEN_READ_SHADER", 0))).is_equal(3)
	assert_int(int(codes.get("PARTICLE_COLLISION", 0))).is_equal(1)
	assert_int(int(codes.get("PARTICLES_OVER_LIMIT", 0))).is_equal(1)
	assert_int(int(codes.get("GD_FORBIDDEN_SETTING", 0))).is_equal(9)
	assert_int(int(codes.get("GD_FORBIDDEN_NODE", 0))).is_equal(3)
	assert_int(int(codes.get("BINARY_SCENE_UNCHECKED", 0))).is_equal(0)
	# ② 통과 견본: 깊이 안개·톤매핑·노출 고정·false 저장·입자 합 ≤ 200(기본 amount 8 포함)·2D 빛 그림자·주석 안 금지 이름·식 대입
	var ok := SceneCheck.run(FIX + "ok/")
	assert_array(_lines(ok)).override_failure_message(str(_lines(ok))).is_empty()
	assert_array(ok["warnings"] as Array).is_empty()
	assert_int(int(ok["files"])).is_equal(4)
	# ③ 실제 프로젝트(Core·모듈·벤치 씬) 위반 0
	var real := SceneCheck.run("res://")
	assert_array(_lines(real)).override_failure_message("\n".join(PackedStringArray(_lines(real)))).is_empty()
	assert_int(int(real["files"])).is_greater(0)
	# ④ CLI(C4와 같은 실행): 표식 줄 한 번 + 종료 코드
	var cli := SubprocessRunner.run(PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", SubprocessRunner.repo_root(),
			"--script", "res://tools/development/scene_perf_check.gd", "--", "--root", FIX + "bad/"]), 120)
	var out := String(cli["output"])
	assert_int(int(cli["exit"])).override_failure_message(out).is_equal(1)
	assert_str(out).contains("SCENE_PERF_CHECK RESULT: FAIL violations=39 files=8 warnings=2")
	assert_str(out).contains("SCENE_PERF_WARNING presentation/explore/sky_env.res:0 BINARY_SCENE_UNCHECKED")
	assert_int(out.count("SCENE_PERF_CHECK RESULT:")).is_equal(1)
	assert_str(out).not_contains("ERROR:")   # 검사기는 글만 읽는다 — 엔진 ERROR 줄이 나오면 예상 밖(DT-12)
	var cli_ok := SubprocessRunner.run(PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", SubprocessRunner.repo_root(),
			"--script", "res://tools/development/scene_perf_check.gd", "--", "--root", FIX + "ok/"]), 120)
	assert_int(int(cli_ok["exit"])).override_failure_message(String(cli_ok["output"])).is_equal(0)
	assert_str(String(cli_ok["output"])).contains("SCENE_PERF_CHECK RESULT: PASS violations=0 files=4 warnings=0")
	assert_str(String(cli_ok["output"])).not_contains("ERROR:")


# 글 단위 규칙의 경계(계획 표 밖 회귀 — ID 없음): 여러 줄 문자열 건너뛰기, 섹션 타입별 속성, .gd 주석·문자열 처리
func test_scene_text_rules_edges() -> void:
	# 다른 리소스 타입의 같은 이름 속성은 세지 않는다(예: 가짜 타입의 glow_enabled)
	var other := SceneCheck.scan_scene("[gd_scene format=3]\n\n[sub_resource type=\"StandardMaterial3D\" id=\"m\"]\nglow_enabled = true\n")
	assert_array(other).is_empty()
	# 여러 줄 문자열 안의 머리처럼 생긴 줄은 머리가 아니다
	var ml := SceneCheck.scan_scene("[sub_resource type=\"Shader\" id=\"s\"]\ncode = \"a\n[node name=\\\"x\\\" type=\\\"VoxelGI\\\"]\nb\"\n")
	assert_array(ml).is_empty()
	# 입자 기본 amount 8 × 26 = 208 > 200
	var many := "[gd_scene format=3]\n\n[node name=\"R\" type=\"Node3D\"]\n"
	for i: int in range(26):
		many += "\n[node name=\"P%d\" type=\"CPUParticles3D\" parent=\".\"]\n" % i
	var over := SceneCheck.scan_scene(many)
	assert_int(over.size()).is_equal(1)
	assert_str(String(over[0]["code"])).is_equal("PARTICLES_OVER_LIMIT")
	# .gd: 문자열 안 # 는 주석 시작이 아니다 → 그 뒤 대입은 센다
	var gd := SceneCheck.scan_gd("func f(e: Environment) -> void:\n\tvar s := \"#\"; e.ssr_enabled = true\n")
	assert_int(gd.size()).is_equal(1)
	assert_str(String(gd[0]["detail"])).is_equal("ssr_enabled = true")
	# .gd 세터·set()·ClassDB(B-07): 한 줄에 여러 개 · 문자열 이름 따옴표 두 꼴 · StringName · false·식 값은 세지 않음
	var setters := SceneCheck.scan_gd("func f(e: Environment, l: Light3D) -> void:\n\te.set_ssr_enabled(true); l.set_shadow(true)\n"
			+ "\te.set('volumetric_fog_enabled', true)\n\te.set_indexed(&\"ssil_enabled\", true)\n\tvar g = ClassDB.instantiate(&'VoxelGI')\n"
			+ "\te.set_glow_enabled(false)\n\tl.set_shadow(flag)\n\te.set(\"glow_enabled\", flag)\n\tClassDB.instantiate(\"Node3D\")\n")
	var got: Array = []
	for v: Dictionary in setters:
		got.append("%d %s %s" % [int(v["line"]), String(v["code"]), String(v["detail"])])
	assert_array(got).is_equal(["2 GD_FORBIDDEN_SETTING ssr_enabled = true (set_ssr_enabled)",
			"2 GD_FORBIDDEN_SETTING shadow_enabled = true (set_shadow)", "3 GD_FORBIDDEN_SETTING volumetric_fog_enabled = true (set)",
			"4 GD_FORBIDDEN_SETTING ssil_enabled = true (set_indexed)", "5 GD_FORBIDDEN_NODE VoxelGI (ClassDB.instantiate)"])
	# 셰이더 주석 제거 뒤에도 줄 번호 유지
	var sh := SceneCheck.scan_shader("shader_type spatial;\n/* a\nb */\n// hint_depth_texture\nuniform sampler2D t : hint_depth_texture;\n")
	assert_int(sh.size()).is_equal(1)
	assert_int(int(sh[0]["line"])).is_equal(5)
