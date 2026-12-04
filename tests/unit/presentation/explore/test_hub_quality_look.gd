extends GdUnitTestSuite
## 시험 허브 품질 적용의 색·그림자 설정(Phase 2 수정 라운드 V-1·V-2 회귀 — headless 판, 계획 ID 없음. 실제 화면 색은 창 모드
## `tests/ui/test_explore_visuals.gd`). Compatibility는 그림자를 켠 광원을 따로 그려 sRGB로 더한다(실측 N-D10 — 이 suite는 그 합성 식으로
## 위를 보는 땅의 화면 색을 계산해 low와 비교한다): medium·high에서 sRGB(ρ·a) + sRGB(ρ·k·s·NL)가 low의 sRGB(ρ·(a + s·NL))와 채널마다
## 8/255 안(반사율 = 허브 풀·흙·돌·벽 색 — 기준 반사율 0.5에서만 정확, 다른 반사율은 sRGB 곡선이 거듭제곱에서 벗어난 만큼), low로 돌아가면 원래 햇빛 색. 그림자 필터·바이어스, 풀·꽃 그림자 없음, 구름 바다 = 빛 받지 않는 연한 하늘빛 넓은 판.
## **실물**: 시험 허브 씬(WorldHubController 조명·환경·QualityPresets). **대역**: FakeRig.

const Driver = preload("res://tests/unit/presentation/explore/explore_driver.gd")
const ALBEDOS: Array[Color] = [Color("#7BD389"), Color("#B98A5A"), Color("#A8B5C0"), Color("#F2E8CF"), Color("#9CCB86")]

var _d: Driver = null


func before_test() -> void:
	_d = Driver.new()
	await _d.open(self)


func after_test() -> void:
	await _d.close()
	_d = null


func _sun() -> DirectionalLight3D:
	return _d.hub.find_children("*", "DirectionalLight3D", true, false)[0] as DirectionalLight3D


func _env() -> Environment:
	return (_d.hub.find_children("*", "WorldEnvironment", true, false)[0] as WorldEnvironment).environment


static func _srgb(x: float) -> float:
	x = maxf(x, 0.0)
	return (x * 12.92 if x <= 0.0031308 else 1.055 * pow(x, 1.0 / 2.4) - 0.055) * 255.0


## 위를 보는 면의 화면 색(0~255) — shadowed = 그림자 광원을 덧그리기로 따로 더함(Compatibility), 아니면 한 패스
func _ground(albedo: Color, sun_color: Color, shadowed: bool) -> Vector3:
	var env: Environment = _env()
	var sun: DirectionalLight3D = _sun()
	var amb: Color = env.ambient_light_color.srgb_to_linear() * env.ambient_light_energy
	var nl: float = sun.global_basis.z.y
	var s: Color = sun_color.srgb_to_linear() * sun.light_energy * nl
	var a: Color = albedo.srgb_to_linear()
	var out := Vector3.ZERO
	for i: int in range(3):
		var base: float = a[i] * amb[i]
		var lit: float = a[i] * s[i]
		out[i] = minf(_srgb(base) + _srgb(lit), 255.0) if shadowed else minf(_srgb(base + lit), 255.0)
	return out


func test_shadowed_qualities_match_low_ground_colour_and_low_restores_the_sun() -> void:
	assert_bool(QualityPresets.compatibility_renderer()).is_true()         # 프로젝트 렌더러 = Compatibility(ADR-0010)
	var sun: DirectionalLight3D = _sun()
	_d.hub.apply_quality(&"low")
	var original: Color = sun.light_color
	for q: StringName in [&"medium", &"high"]:
		var report: Dictionary = _d.hub.apply_quality(q)
		assert_bool(sun.shadow_enabled).is_true()
		assert_bool(bool(report.get("sun_color_matched", false))).override_failure_message("%s: sun colour not matched" % q).is_true()
		for alb: Color in ALBEDOS:
			var want: Vector3 = _ground(alb, original, false)
			var got: Vector3 = _ground(alb, sun.light_color, true)
			var diff: float = (want - got).abs()[(want - got).abs().max_axis_index()]
			assert_float(diff).override_failure_message("%s albedo %s: screen %s vs low %s" % [q, alb.to_html(false), str(got), str(want)]) \
					.is_less_equal(8.0)
	_d.hub.apply_quality(&"low")
	assert_bool(sun.shadow_enabled).is_false()
	assert_bool(sun.light_color.is_equal_approx(original)).is_true()


func test_shadow_filter_bias_and_split_per_quality() -> void:
	var sun: DirectionalLight3D = _sun()
	for q: StringName in [&"medium", &"high"]:
		_d.hub.apply_quality(q)
		assert_float(sun.shadow_bias).is_equal_approx(float(QualityPresets.SHADOW_BIAS[q]), 1e-4)
		assert_float(sun.shadow_normal_bias).is_equal_approx(float(QualityPresets.SHADOW_NORMAL_BIAS[q]), 1e-4)
		assert_int(int(QualityPresets.SHADOW_FILTER[q])).is_equal(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	assert_float(sun.directional_shadow_split_1).is_equal_approx(QualityPresets.SHADOW_SPLIT_1, 1e-4)


func test_ground_cover_casts_no_shadow_and_cloud_sea_is_a_wide_unlit_sky_tint() -> void:
	var props: Array[Node] = get_tree().get_nodes_in_group(QualityPresets.PROP_GROUP)
	assert_int(props.size()).is_greater(0)
	for n: Node in props:
		assert_int((n as GeometryInstance3D).cast_shadow).is_equal(GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	var sea: Node = _d.hub.find_child("CloudSea", true, false)
	assert_object(sea).is_not_null()
	var mi := sea.get_child(0) as MeshInstance3D
	var box := mi.mesh as BoxMesh
	var mat := box.material as StandardMaterial3D
	assert_int(mat.shading_mode).is_equal(BaseMaterial3D.SHADING_MODE_UNSHADED)
	assert_float(box.size.x).is_greater_equal(2000.0)
	assert_float(minf(minf(mat.albedo_color.r8, mat.albedo_color.g8), mat.albedo_color.b8)).is_less_equal(238.0)
