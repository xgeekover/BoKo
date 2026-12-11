class_name BoardFog
extends RefCounted
## (P5-P) 퍼즐 보드 안개 — `presentation.fog_radius`(DATA_MODEL §7.12 · UI_UX_SPEC §6.16 · ARCHITECTURE §7.2 `BoardPresenter.set_fog_radius`).
## **표현 전용**: 실행·감지·목표·실패 판정은 안개를 모른다(엔진·BoardSimulation 불변). 여기는 "어느 칸이 안개인가"(순수 계산)와 안개 타일 재질만.
##   · 안개 칸 = 보코 표현 기준 칸에서 맨해튼 거리 > r(r칸 경계는 칸 단위 계단 모양 그대로). r = 0 = 안개 없음.
##   · 타일 재질 = 정점 색 공유 재질(LowPolyPalette.make_vertex_material)과 같은 빛(roughness·specular·정점 색 변환)에 칸마다 안개 섞기 —
##     MultiMesh 인스턴스 사용자 값(INSTANCE_CUSTOM.r = 0 맑음 ~ 1 안개)이 그 칸 조각(타일·높이 기둥)의 색을 **안개 색조**로 바꾼다.
##     안개 색조 = 월드 `theme.palette.fog` × 면 음영(윗면 1 · 옆면 SIDE_SHADE) × 비스듬한 결(FOG_WAVE — 밝기 물결). 타일 종류 색(땅·목표·물·벽)은
##     안개 안에서 같아진다 — 목표 타일 색으로 목표 자리가 새지 않게(깃발·엔티티는 BoardPresenter가 숨김). 높이·벽·구멍·물 자리 **모양**은
##     메시 그대로라 보드 모양은 보인다(§6.16 "높이·구멍 윤곽은 보여"). 반투명 덧그림 없음(색 섞기 — 정렬·추가 draw call 없음).
##   · 접근성(UI_UX_SPEC §8 — 색만으로 구분하지 않음): 안개 칸 = 밝은 안개 색조(휘도 차) + **비스듬한 결 무늬**(모양) + 엔티티·깃발 없음.
##     결은 세계 좌표에 고정(시간에 따라 움직이지 않음 — 움직임 줄이기와 무관).
## 성능(P3 프레임 회귀 교훈 — PHASE3_NOTES_J2): 칸마다 노드·draw call을 늘리지 않는다 — 같은 MultiMesh(조각마다 하나)에 재질만 바꾸고
##   칸 값은 인스턴스 사용자 값으로. 안개가 없는 보드(r = 0)는 재질·MultiMesh를 건드리지 않는다(P3·P4 그대로).

## 안개 반지름 상한(DATA_MODEL §7.12 범위 1~16 — 범위 검사는 검증기 G7. 화면은 넘는 값을 상한으로 자른다)
const RADIUS_MAX: int = 16
## 옆면 음영(윗면 1에 대해) — 높이 단 경계가 안개 안에서도 읽히게
const SIDE_SHADE: float = 0.8
## 결 무늬 밝기 폭(1 − FOG_WAVE ~ 1)과 세기(세계 1 m당 물결 수 — 칸 하나에 2~3줄)
const FOG_WAVE: float = 0.14
const WAVE_PER_M: float = 2.5

const SHADER_CODE: String = """shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// (P5-P) 퍼즐 보드 안개 — presentation/puzzle/board_fog.gd. 정점 색 공유 재질(LowPolyPalette.make_vertex_material)과 같은 빛 +
// 인스턴스 사용자 값 r(0 맑음 ~ 1 안개)만큼 안개 색조로 섞는다.
uniform vec4 fog_color = vec4(0.91, 0.97, 1.0, 1.0);
uniform float roughness = 0.92;
uniform float specular = 0.2;
uniform float side_shade = 0.8;
uniform float wave_depth = 0.14;
uniform float wave_per_m = 2.5;

varying float v_fog;
varying vec3 v_world;
varying float v_up;

vec3 boko_srgb_to_linear(vec3 c) {
	return mix(pow((c + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)), c * (1.0 / 12.92), lessThan(c, vec3(0.04045)));
}

void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = boko_srgb_to_linear(COLOR.rgb);
	}
	v_fog = clamp(INSTANCE_CUSTOM.r, 0.0, 1.0);
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_up = NORMAL.y;
}

void fragment() {
	vec3 fogc = fog_color.rgb;
	if (!OUTPUT_IS_SRGB) {
		fogc = boko_srgb_to_linear(fogc);
	}
	float shade = v_up > 0.5 ? 1.0 : side_shade;
	float wave = 0.5 + 0.5 * sin((v_world.x - v_world.z) * 6.2831853 * wave_per_m);
	vec3 tone = fogc * shade * mix(1.0 - wave_depth, 1.0, wave);
	ALBEDO = mix(COLOR.rgb, tone, v_fog);
	ROUGHNESS = roughness;
	SPECULAR = specular;
}
"""

static var _shader: Shader = null


## 보드 size(가로 × 세로 칸) 안에서 center로부터 맨해튼 거리 > radius인 칸(행 우선 — z, x 순서). radius ≤ 0 = 빈 목록(안개 없음)
static func hidden_cells(board_size: Vector2i, center: Vector2i, radius: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if radius <= 0:
		return out
	for z: int in range(board_size.y):
		for x: int in range(board_size.x):
			var cell := Vector2i(x, z)
			if is_fogged(cell, center, radius):
				out.append(cell)
	return out


## 그 칸이 안개인가(맨해튼 거리 > radius). radius ≤ 0 = 언제나 false
static func is_fogged(cell: Vector2i, center: Vector2i, radius: int) -> bool:
	return radius > 0 and absi(cell.x - center.x) + absi(cell.y - center.y) > radius


## 스테이지 원본(StageDefinition.to_dict())의 presentation.fog_radius → 0~RADIUS_MAX(없음·null·정수가 아님 = 0 — StageDefinition.fog_radius()와 같은 읽기)
static func radius_of(stage: Dictionary) -> int:
	var pres: Variant = stage.get("presentation", null)
	if not (pres is Dictionary):
		return 0
	var v: Variant = (pres as Dictionary).get("fog_radius", null)
	if v == null or not Ids.is_json_int(v):
		return 0
	return clampi(Ids.to_json_int(v, 0), 0, RADIUS_MAX)


## (P5-I0 — Queen D-098 CR-C3-5) 스테이지 원본의 presentation.fog_reveal → 안개 안에서도 그리는 엔티티 id 집합(id → true).
## 없음·null·배열이 아님 = 빈 집합, 문자열이 아닌 원소는 건너뜀(StageDefinition.fog_reveal()과 같은 읽기). 타일은 안개 그대로 — 엔티티만
static func reveal_of(stage: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var pres: Variant = stage.get("presentation", null)
	if not (pres is Dictionary):
		return out
	var v: Variant = (pres as Dictionary).get("fog_reveal", null)
	if not (v is Array):
		return out
	for item: Variant in (v as Array):
		if typeof(item) == TYPE_STRING:
			out[String(item)] = true
	return out


## 안개 타일 재질(보드마다 하나 — 조각 MultiMesh들이 함께 쓴다). fog_color = 월드 palette.fog(sRGB 값 그대로 — 셰이더가 정점 색과 같게 바꾼다).
## base = 맑은 칸이 쓰는 정점 색 공유 재질(빛 값 roughness·specular를 그대로 옮긴다 — 맑은 칸 모습이 안개 없는 보드와 같게). 없으면 기본값
static func make_material(fog_color: Color, base: StandardMaterial3D = null) -> ShaderMaterial:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SHADER_CODE
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter(&"fog_color", fog_color)
	if base != null:
		m.set_shader_parameter(&"roughness", base.roughness)
		m.set_shader_parameter(&"specular", base.metallic_specular)
	m.set_shader_parameter(&"side_shade", SIDE_SHADE)
	m.set_shader_parameter(&"wave_depth", FOG_WAVE)
	m.set_shader_parameter(&"wave_per_m", WAVE_PER_M)
	return m
