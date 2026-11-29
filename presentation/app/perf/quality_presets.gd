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
## 퍼즐 SubViewport 값(render_scale·물리 픽셀 상한·편집 중 갱신 Hz — §5.10 SV-1·SV-2)은 표 값만 준다(적용은 P3 퍼즐 화면 — PB-T10).
## 프레임 제한(vsync·max_fps)은 품질과 무관(§6 표 "〃") — 설정 서비스가 적용한다.

const QUALITIES: Array[StringName] = [&"low", &"medium", &"high"]
const DEFAULT_QUALITY: StringName = &"low"       # 첫 실행 기본(F-9)
const SUN_GROUP: StringName = &"boko_sun"         # 그림자를 맡는 주 방향광(선택 — 없으면 첫 DirectionalLight3D)
const PROP_GROUP: StringName = &"boko_prop"       # 허브 소품(밀도·보이는 거리 대상 — 보드 타일·지형은 넣지 않는다)
const BLOB_SHADOW_GROUP: StringName = &"boko_blob_shadow"   # 보코·NPC 발밑 원형 그림자(SH-4)
const META_FULL_COUNT: StringName = &"boko_full_instance_count"   # 밀도를 줄이기 전 인스턴스 수(다시 올릴 때 기준)
const QUALITY_ARG_PREFIX: String = "--quality="

## §6 표 그대로(+ §5.4 SH-3 그림자 모드·거리·지도 크기). shadow_mode: -1 = 끔
const TABLE: Dictionary = {
	&"low": {
		"shadow_lights": 0, "shadow_mode": -1, "shadow_max_distance": 0.0, "shadow_map_size": 2048,
		"msaa_3d": Viewport.MSAA_DISABLED, "scaling_3d_scale": 0.75,
		"puzzle_render_scale": 0.75, "puzzle_pixel_cap_mp": 1.0, "puzzle_edit_update_hz": 30,
		"prop_density": 0.6, "prop_visibility_range_end": 40.0, "glow": false, "particle_ratio": 0.5, "blob_shadow": true,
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


static func is_valid(quality: StringName) -> bool:
	return QUALITIES.has(quality)


## 모르는 값이면 low(첫 실행 기본 — 저사양 우선)
static func normalize(quality: StringName) -> StringName:
	return quality if is_valid(quality) else DEFAULT_QUALITY


static func values(quality: StringName) -> Dictionary:
	return (TABLE[normalize(quality)] as Dictionary).duplicate()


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
	var v: Dictionary = TABLE[q]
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
	for n: Node in nodes:
		if n is DirectionalLight3D:
			var d := n as DirectionalLight3D
			var on: bool = want_shadow and d == sun
			d.shadow_enabled = on
			if on:
				d.directional_shadow_mode = int(v["shadow_mode"]) as DirectionalLight3D.ShadowMode
				d.directional_shadow_max_distance = float(v["shadow_max_distance"])
				report["shadow_light"] = String(content_root.get_path_to(d))
				report["shadow_lights"] = int(report["shadow_lights"]) + 1
		elif n is OmniLight3D or n is SpotLight3D:
			(n as Light3D).shadow_enabled = false   # SH-2: 어떤 품질에서도 0
	if want_shadow:
		RenderingServer.directional_shadow_atlas_set_size(int(v["shadow_map_size"]), true)
		report["shadow_map_size"] = int(v["shadow_map_size"])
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
