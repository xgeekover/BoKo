class_name QualityPresets
extends RefCounted
## 품질 프리셋 low·medium·high 적용(PERFORMANCE_PLAN §6 표 · §5.4 그림자 정책 SH-1~SH-5 — TEST_PLAN PB-T04·PB-T06).
## 값의 정본 = PERFORMANCE_PLAN §6(`settings.display.quality` — DATA_MODEL §12.4). 이 파일은 그 표를 옮긴 것이다(바꿀 때 문서 먼저).
## 선택 UI는 만들지 않는다(설정 화면 소유) — 여기는 적용 함수와 디버그·벤치 인수(`--quality=low|medium|high`) 해석만.
##
## apply(quality, content_root, viewport)가 하는 일:
##   · 뷰포트: scaling_3d_scale(허브·메뉴 3D 해상도 배율) · msaa_3d
##   · 빛(SH-1~SH-3): 그림자를 만드는 광원은 장면당 최대 1개 = **주 DirectionalLight3D**(그룹 SUN_GROUP이 있으면 그것, 없으면 트리 순서 첫
##     DirectionalLight3D). low = 0개. Omni·Spot 그림자는 어떤 품질에서도 끔(SH-2). 그림자 지도 크기 = RenderingServer 방향 그림자 아틀라스.
##   · Environment(WorldEnvironment·Camera3D.environment): glow = high만 켬(§5.5 — low·medium 금지)
##   · 소품(그룹 PROP_GROUP의 MultiMeshInstance3D·GeometryInstance3D): 밀도(visible_instance_count 비율) · 보이는 거리(visibility_range_end)
##   · 입자(GPUParticles3D.amount_ratio): 입자 양 비율
##   · 발밑 원형 그림자(SH-4): 그룹 BLOB_SHADOW_GROUP 노드의 visible = low에서만 true
##   · **Compatibility 색 맞추기(수정 라운드 V-1 — Queen D-051 E-4)**: gl_compatibility는 그림자를 켠 광원을 덧그리기 패스로 따로 그리고
##     패스마다 sRGB로 바꾼 뒤 더한다(실측 — 땅 한 점: 환경광만 sRGB (95,167,110) + 햇빛만 (104,170,104) = 그림자 켬 (199,255,214),
##     맞는 값 sRGB(선형 합) = (138,230,148) = low). 그래서 그림자를 켤 때 주 방향광 색을 채널마다 줄여 **위를 보는 면(땅)**이 low와 같은 색이
##     되게 한다: sRGB(ρ·a) + sRGB(ρ·k·s·NL) = sRGB(ρ·(a + s·NL))를 반사율 ρ = SUN_MATCH_ALBEDO에서 푼 k(a = 환경광 선형 색 × 세기,
##     s = 햇빛 선형 색 × 세기, NL = 위 방향과 햇빛 방향 코사인). 다른 반사율·면 방향은 대략 맞는다(검증 표 PHASE2_NOTES_FX1 N-FX1-07).
##     그림자를 끄면 원래 색으로 되돌린다(메타 META_SUN_COLOR). 다른 렌더러(Forward+·Mobile)는 맞추지 않는다.
##   · 그림자 가장자리: 부드러운 그림자 필터(SHADOW_FILTER — 계단 줄이기), 바이어스 SHADOW_BIAS·SHADOW_NORMAL_BIAS(acne), PSSM 첫 분할 SHADOW_SPLIT_1
## 퍼즐 SubViewport 값(render_scale·물리 픽셀 상한·편집 중 갱신 Hz — §5.10 SV-1·SV-2)은 표 값만 준다(적용은 P3 퍼즐 화면 — PB-T10).
## 프레임 제한(vsync·max_fps)은 품질과 무관(§6 표 "〃") — 설정 서비스가 적용한다.

const QUALITIES: Array[StringName] = [&"low", &"medium", &"high"]
const DEFAULT_QUALITY: StringName = &"low"       # 모르는 값 · 그래픽 칩을 모를 때(첫 실행 기본은 자동 — D-194)
const SUN_GROUP: StringName = &"boko_sun"         # 그림자를 맡는 주 방향광(선택 — 없으면 첫 DirectionalLight3D)
const PROP_GROUP: StringName = &"boko_prop"       # 허브 소품(밀도·보이는 거리 대상 — 보드 타일·지형은 넣지 않는다)
const BLOB_SHADOW_GROUP: StringName = &"boko_blob_shadow"   # 보코·NPC 발밑 원형 그림자(SH-4)
const META_FULL_COUNT: StringName = &"boko_full_instance_count"   # 밀도를 줄이기 전 인스턴스 수(다시 올릴 때 기준)
const QUALITY_ARG_PREFIX: String = "--quality="
const META_SUN_COLOR: StringName = &"boko_sun_color_unmatched"      # 색 맞추기 전 주 방향광 색(되돌릴 때)
const SUN_MATCH_ALBEDO: float = 0.5          # 색 맞추기 기준 반사율(0.3~0.7에서 땅·벽·돌·주황 오차 ≤ 7/255 — N-FX1-07 표)
## 그림자 필터·바이어스·분할(표 §6 밖 — 정본에 없는 값, 수정 라운드 V-1 — 실제 창 비교 PHASE2_NOTES_FX1 N-FX1-08):
##   필터 = 부드러운 그림자 높음(가장자리 계단이 가장 덜 보인다 — 낮음·중간은 집 그림자 가장자리 계단이 남았다, 광원 shadow_blur는 Compatibility에서
##   차이 없음) · medium(정사영 30 m) 바이어스 = 0.2 · 법선 2.0(엔진 기본 0.1 · 1.0은 벽에 등을 대고 위에서 내려다볼 때 옅은 줄무늬 —
##   N-FX1-08, 보코 그림자는 붙어 있음) · high(PSSM 2분할 50 m)는 그 값에서도 땅에 줄무늬 acne → 0.3 · 법선 3.0(보코 그림자는 붙어 있음),
##   첫 분할을 50 m의 40 %(기본 10 %)까지 넓혀 가까운 그림자 해상도를 올린다. 값 정본 = PERFORMANCE_PLAN §5.4(Queen D-056 C-16 — 주석만 고침)
const SHADOW_FILTER: Dictionary = {&"medium": RenderingServer.SHADOW_QUALITY_SOFT_HIGH, &"high": RenderingServer.SHADOW_QUALITY_SOFT_HIGH}
const SHADOW_BIAS: Dictionary = {&"medium": 0.2, &"high": 0.3}
const SHADOW_NORMAL_BIAS: Dictionary = {&"medium": 2.0, &"high": 3.0}
const SHADOW_SPLIT_1: float = 0.4

## §6 표 그대로(+ §5.4 SH-3 그림자 모드·거리·지도 크기). shadow_mode: -1 = 끔
const TABLE: Dictionary = {
	&"low": {
		"shadow_lights": 0, "shadow_mode": -1, "shadow_max_distance": 0.0, "shadow_map_size": 2048,
		"msaa_3d": Viewport.MSAA_2X, "scaling_3d_scale": 1.0,
		"puzzle_render_scale": 1.0, "puzzle_pixel_cap_mp": 1.6, "puzzle_edit_update_hz": 30,
		"prop_density": 0.75, "prop_visibility_range_end": 40.0, "glow": false, "particle_ratio": 0.5, "blob_shadow": true,
	},
	&"medium": {
		"shadow_lights": 1, "shadow_mode": DirectionalLight3D.SHADOW_ORTHOGONAL, "shadow_max_distance": 30.0, "shadow_map_size": 2048,
		"msaa_3d": Viewport.MSAA_2X, "scaling_3d_scale": 1.0,
		"puzzle_render_scale": 1.0, "puzzle_pixel_cap_mp": 2.1, "puzzle_edit_update_hz": 30,
		"prop_density": 1.0, "prop_visibility_range_end": 60.0, "glow": false, "particle_ratio": 1.0, "blob_shadow": false,
	},
	&"high": {
		"shadow_lights": 1, "shadow_mode": DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, "shadow_max_distance": 50.0,
		"shadow_map_size": 4096,
		"msaa_3d": Viewport.MSAA_4X, "scaling_3d_scale": 1.0,
		"puzzle_render_scale": 1.0, "puzzle_pixel_cap_mp": 3.7, "puzzle_edit_update_hz": 0,   # 0 = 매 프레임
		"prop_density": 1.0, "prop_visibility_range_end": 80.0, "glow": true, "particle_ratio": 1.0, "blob_shadow": false,
	},
}


## (D-194) 느린 컴퓨터의 마지막 단계 — 낮음에서도 느리면 QualityGuard가 켠다: 가장자리 다듬기 없음 · 퍼즐 그림 작게 · 풀과 꽃 줄임.
## 허브 3D 배율(scaling_3d_scale)은 줄이지 않는다 — 0.75가 1.0보다 느렸다(저사양 PC 허브 p50 7.0 대 4.6 ms · M4 378 대 830 FPS)
const LITE: Dictionary = {"msaa_3d": Viewport.MSAA_DISABLED, "puzzle_render_scale": 0.75, "puzzle_pixel_cap_mp": 1.0, "prop_density": 0.6}

static var _lite: bool = false
static var _auto: StringName = &""


static func set_lite(on: bool) -> void:
	_lite = on


static func is_lite() -> bool:
	return _lite


## (D-194) 자동이 고른 화질(이 실행 동안 한 번 — 그래픽 칩 이름으로, QualityAdvisor). 창 없는 실행(칩 이름 없음) = low
static func auto_quality() -> StringName:
	if _auto == &"":
		_auto = QualityAdvisor.recommend(RenderingServer.get_video_adapter_name())
	return _auto


## 자동의 답을 바꾼다(QualityGuard가 한 단계 내릴 때 · 시험). &"" = 다시 고르기
static func set_auto_quality(quality: StringName) -> void:
	_auto = quality


## 설정 → 지금 쓸 화질: quality_auto면 자동, 아니면 고른 값. 설정이 없으면 DEFAULT_QUALITY
static func from_settings(settings: SettingsData) -> StringName:
	if settings == null:
		return DEFAULT_QUALITY
	if bool(settings.get_value("display", "quality_auto")):
		return auto_quality()
	return normalize(StringName(String(settings.get_value("display", "quality"))))


static func is_valid(quality: StringName) -> bool:
	return QUALITIES.has(quality)


## 모르는 값이면 low(첫 실행 기본 — 저사양 우선)
static func normalize(quality: StringName) -> StringName:
	return quality if is_valid(quality) else DEFAULT_QUALITY


static func values(quality: StringName) -> Dictionary:
	var v: Dictionary = (TABLE[normalize(quality)] as Dictionary).duplicate()
	if _lite and normalize(quality) == &"low":
		v.merge(LITE, true)
	return v


## 디버그·벤치 인수 `--quality=low|medium|high`(PlatformPort.get_user_args()의 "--" 뒤 인수). 없거나 모르는 값이면 fallback.
static func quality_from_args(args: PackedStringArray, fallback: StringName = DEFAULT_QUALITY) -> StringName:
	for a: String in args:
		if a.begins_with(QUALITY_ARG_PREFIX):
			var q := StringName(a.substr(QUALITY_ARG_PREFIX.length()).strip_edges().to_lower())
			if is_valid(q):
				return q
	return fallback


## 장면 + 뷰포트에 적용. 돌려주는 값 = 적용 기록(테스트·벤치 결과 settings 칸): {quality, shadow_light (경로 또는 ""), shadow_lights,
## msaa_3d, scaling_3d_scale, glow_environments, props, particles, blob_shadows}
static func apply(quality: StringName, content_root: Node, viewport: Viewport = null) -> Dictionary:
	var q: StringName = normalize(quality)
	var v: Dictionary = values(q)
	var report: Dictionary = {"quality": String(q), "shadow_light": "", "shadow_lights": 0, "glow_environments": 0, "props": 0,
			"particles": 0, "blob_shadows": 0}
	if viewport != null:
		viewport.msaa_3d = v["msaa_3d"] as Viewport.MSAA
		viewport.scaling_3d_scale = float(v["scaling_3d_scale"])
		report["msaa_3d"] = int(viewport.msaa_3d)
		report["scaling_3d_scale"] = viewport.scaling_3d_scale
	if content_root == null:
		return report
	var nodes: Array[Node] = []
	_collect(content_root, nodes)
	# --- 빛(SH-1~SH-3)
	var sun: DirectionalLight3D = _primary_sun(nodes)
	var want_shadow: bool = int(v["shadow_lights"]) > 0
	var scene_env: Environment = _first_environment(nodes)
	for n: Node in nodes:
		if n is DirectionalLight3D:
			var d := n as DirectionalLight3D
			var on: bool = want_shadow and d == sun
			d.shadow_enabled = on
			if on:
				d.directional_shadow_mode = int(v["shadow_mode"]) as DirectionalLight3D.ShadowMode
				d.directional_shadow_max_distance = float(v["shadow_max_distance"])
				d.shadow_bias = float(SHADOW_BIAS.get(q, 0.1))
				d.shadow_normal_bias = float(SHADOW_NORMAL_BIAS.get(q, 1.0))
				d.directional_shadow_split_1 = SHADOW_SPLIT_1
				report["shadow_light"] = String(content_root.get_path_to(d))
				report["shadow_lights"] = int(report["shadow_lights"]) + 1
			_match_sun_color(d, scene_env if on and compatibility_renderer() else null)
		elif n is OmniLight3D or n is SpotLight3D:
			(n as Light3D).shadow_enabled = false   # SH-2: 어떤 품질에서도 0
	if want_shadow:
		RenderingServer.directional_shadow_atlas_set_size(int(v["shadow_map_size"]), true)
		RenderingServer.directional_soft_shadow_filter_set_quality(SHADOW_FILTER.get(q, RenderingServer.SHADOW_QUALITY_SOFT_HIGH))
		report["shadow_map_size"] = int(v["shadow_map_size"])
		report["sun_color_matched"] = sun != null and sun.has_meta(META_SUN_COLOR) and sun.light_color != sun.get_meta(META_SUN_COLOR)
	# --- Environment(glow — §5.5: high만)
	for n: Node in nodes:
		var env: Environment = null
		if n is WorldEnvironment:
			env = (n as WorldEnvironment).environment
		elif n is Camera3D:
			env = (n as Camera3D).environment
		if env != null:
			env.glow_enabled = bool(v["glow"])
			report["glow_environments"] = int(report["glow_environments"]) + 1
	# --- 소품 밀도·보이는 거리, 입자 양, 발밑 그림자
	for n: Node in nodes:
		if n.is_in_group(PROP_GROUP):
			if n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null:
				_apply_density((n as MultiMeshInstance3D).multimesh, float(v["prop_density"]))
			if n is GeometryInstance3D:
				(n as GeometryInstance3D).visibility_range_end = float(v["prop_visibility_range_end"])
			report["props"] = int(report["props"]) + 1
		if n is GPUParticles3D:
			(n as GPUParticles3D).amount_ratio = float(v["particle_ratio"])
			report["particles"] = int(report["particles"]) + 1
		if n.is_in_group(BLOB_SHADOW_GROUP) and n is Node3D:
			(n as Node3D).visible = bool(v["blob_shadow"])
			report["blob_shadows"] = int(report["blob_shadows"]) + 1
	return report


## 장면 안에서 그림자를 켠 광원 목록(검사·테스트용) — [{path, type}]
static func shadow_casters(content_root: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var nodes: Array[Node] = []
	_collect(content_root, nodes)
	for n: Node in nodes:
		if n is Light3D and (n as Light3D).shadow_enabled:
			out.append({"path": String(content_root.get_path_to(n)), "type": n.get_class()})
	return out


## 지금 렌더러가 gl_compatibility인가(headless·더미면 프로젝트 설정 값)
static func compatibility_renderer() -> bool:
	var method: String = RenderingServer.get_current_rendering_method()
	if method.is_empty() or method == "dummy":
		method = String(ProjectSettings.get_setting("rendering/renderer/rendering_method", "gl_compatibility"))
	return method == "gl_compatibility"


## 색 맞추기 배율(채널 하나): sRGB(ρ·a) + sRGB(ρ·k·s) = sRGB(ρ·(a + s))를 k로 푼 값(s = 햇빛 × NL, 선형). s ≤ 0이면 1
static func sun_match_scale(ambient_lin: float, sun_lin: float, albedo: float = SUN_MATCH_ALBEDO) -> float:
	if sun_lin <= 1e-6:
		return 1.0
	var want: float = _to_srgb(albedo * (ambient_lin + sun_lin)) - _to_srgb(albedo * ambient_lin)
	return clampf(_to_linear(want) / albedo / sun_lin, 0.0, 1.0)


## env = null이면 원래 색으로(맞춘 적이 있으면). 아니면 원래 색 기준으로 채널마다 sun_match_scale
static func _match_sun_color(sun: DirectionalLight3D, env: Environment) -> void:
	if env == null:
		if sun.has_meta(META_SUN_COLOR):
			sun.light_color = sun.get_meta(META_SUN_COLOR)
			sun.remove_meta(META_SUN_COLOR)
		return
	if not sun.has_meta(META_SUN_COLOR):
		sun.set_meta(META_SUN_COLOR, sun.light_color)
	var base: Color = sun.get_meta(META_SUN_COLOR)
	var amb := Color(0, 0, 0)
	if env.ambient_light_source == Environment.AMBIENT_SOURCE_COLOR or env.ambient_light_source == Environment.AMBIENT_SOURCE_BG:
		var ac: Color = env.ambient_light_color if env.ambient_light_source == Environment.AMBIENT_SOURCE_COLOR else env.background_color
		amb = ac.srgb_to_linear() * env.ambient_light_energy
	var nl: float = clampf(sun.global_basis.z.y if sun.is_inside_tree() else sun.basis.z.y, 0.0, 1.0)
	var sl: Color = base.srgb_to_linear()
	var e: float = sun.light_energy * nl
	var k := Color(sun_match_scale(amb.r, sl.r * e), sun_match_scale(amb.g, sl.g * e), sun_match_scale(amb.b, sl.b * e))
	sun.light_color = Color(sl.r * k.r, sl.g * k.g, sl.b * k.b).linear_to_srgb()


static func _to_srgb(x: float) -> float:
	return x * 12.92 if x <= 0.0031308 else 1.055 * pow(x, 1.0 / 2.4) - 0.055


static func _to_linear(c: float) -> float:
	return c / 12.92 if c <= 0.04045 else pow((c + 0.055) / 1.055, 2.4)


static func _first_environment(nodes: Array[Node]) -> Environment:
	for n: Node in nodes:
		if n is WorldEnvironment and (n as WorldEnvironment).environment != null:
			return (n as WorldEnvironment).environment
	return null


# ------------------------------------------------------------------------------------------------
static func _collect(n: Node, out: Array[Node]) -> void:
	out.append(n)
	for c: Node in n.get_children():
		_collect(c, out)


static func _primary_sun(nodes: Array[Node]) -> DirectionalLight3D:
	var first: DirectionalLight3D = null
	for n: Node in nodes:
		if n is DirectionalLight3D:
			if n.is_in_group(SUN_GROUP):
				return n as DirectionalLight3D
			if first == null:
				first = n as DirectionalLight3D
	return first


## 밀도: 처음 본 instance_count를 메타에 기억해 두고 그 비율만큼 보이게 한다(다시 올릴 때도 같은 기준). -1(전부)을 쓰지 않는다.
static func _apply_density(mm: MultiMesh, ratio: float) -> void:
	if not mm.has_meta(META_FULL_COUNT):
		mm.set_meta(META_FULL_COUNT, mm.instance_count)
	var full: int = int(mm.get_meta(META_FULL_COUNT))
	mm.visible_instance_count = clampi(int(ceil(float(full) * ratio)), 0, full)
