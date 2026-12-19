class_name ProceduralFx
extends RefCounted
## Core 효과 키 `core.fx.*`의 생성기(P4-W — ARCHITECTURE §5.12.2: HubFacade.spawn_effect(effect_key, at_marker)는 Core 효과 키만 받는다 ·
## 컷신·허브 연출 · 허브 props의 늘 도는 효과). 자산 키 source = "procedural:<효과>"(core/data/assets/asset_keys.json, kind = fx).
## 최소 4종: 반짝임(fx_sparkle) · 연기(fx_smoke) · 바람(fx_wind) · 흩어지는 블록(fx_block_scatter — 오프닝 "블록이 흩어지고").
## 모양: GPUParticles3D(Compatibility 지원 · 품질 입자 비율 amount_ratio = QualityPresets particle_ratio가 맞춘다) + 작은 로우폴리 조각 메시
##   (정점 색 흰색 — 입자 색 ParticleProcessMaterial.color가 곱해진다: 공유 정점 색 재질은 vertex_color_use_as_albedo = true).
##   크기 변화 = CurveTexture(32×1 수치 곡선 — 그림 텍스처 아님, PERFORMANCE_PLAN TX-1 대상 밖). 충돌·끌개 없음(§5.5).
## 입자 수: 효과 하나 ≤ MAX_PARTICLES_PER_EFFECT — 한 화면 입자 합계 ≤ 200(PERFORMANCE_PLAN §5.5)을 효과 4개가 함께 나와도 넘지 않게.
## loop = false(기본 — 한 번 터짐): 루트 아래 Timer가 duration_sec 뒤 루트를 지운다(부르는 쪽이 지우지 않아도 된다).
## loop = true(허브 props의 굴뚝 연기·정거장 반짝임처럼 늘 도는 효과): 계속 내보낸다(지우는 것은 부모 몫).
## 결정적: use_fixed_seed(같은 효과 = 같은 입자 — 화면 순회 기준 그림). 움직임 줄이기(reduce_motion)는 부르는 쪽이 효과를 건너뛴다(메모 N-W).
## (P5-WB — GAME_DESIGN §9.8 효과 3) 허브에 늘 도는 월드 효과: 반딧불(fx_fireflies — 숲 · 천천히 떠돌며 깜빡임) · 비눗방울(fx_bubbles — 공장
##   통풍구 입 LowPolyFactory.BUBBLE_VENT_MOUTH · 비스듬히 오르다 톡) · 별가루(fx_stardust — 별항구 · 천천히 내려앉으며 반짝임). 색 = 월드 파일
##   보조색(반딧불 · 별빛 — 월드 팔레트와 무관) · 비눗방울 = 흰빛을 하늘 위 색 쪽으로. 7종을 한꺼번에 터뜨려도 한 화면 200 이하(시험).
## (P6-AR — GAME_DESIGN §9.9 효과 2) 바람방울 반짝(fx_bell_glint — 줍기 전 바람방울 종 몸 둘레, 늘 돈다, 입자 ≤ 12) · 입기 반짝(fx_equip_twinkle —
##   꾸미기를 입을 때 보코 둘레 고리에서 솟는 반짝, 한 번, 입자 ≤ 24). 번쩍임 ≤ 3회/초(REQ-UI-804 — 입자마다 크기 곡선 봉우리 1개 · 수명 ≥ 1 s,
##   늘 도는 바람방울 반짝은 효과 전체 봉우리 수/초 = 입자 수 ÷ 수명 ≤ 3). **움직임 줄이기 = 멈춘 반짝 하나**(UI_UX_SPEC §7.7 "색종이·반짝이 →
##   정지 반짝이 그림"): build_still(입자 없이 반짝 조각 메시 하나 — 한 번 효과는 같은 시간 뒤 스스로 지워짐) · build_for(…, reduce_motion)가 고른다.
## (P7-O3 — 조사 PB C-2, 구현만) 같은 효과를 여러 번 붙이는 쪽(허브 바람방울 8개)이 **자원을 나눠 쓰게**: build · build_for · build_still의 마지막 인수
##   `shared`(부르는 쪽이 들고 있는 빈 Dictionary)를 주면 같은 (효과 · 모드 · 방출기 · 색 · 팔레트)의 ParticleProcessMaterial(크기 곡선 텍스처 포함) ·
##   조각 메시 · 멈춘 반짝 메시를 한 번만 만들고 다시 쓴다(방출기마다 새 재질을 만들지 않는다 — 값은 그대로라 그림이 같다). 주지 않으면 예전처럼 매번 새로.
##   보이는 상자(visibility_aabb — 엔진은 이 상자가 화면에 들 때만 입자를 처리 · 그린다): 효과마다 VISIBILITY_BOXES(없으면 예전 8 m 상자).
##   바람방울 반짝은 반짝이 닿는 곳(종 몸 둘레 + 오름 + 흔들림 여유)에 맞춘 상자라 화면 밖 방울은 처리 · 그리기를 멈춘다(예전 8 m 상자는 화면 밖 방울도 "보임").

const EFFECTS: Array[StringName] = [&"fx_sparkle", &"fx_smoke", &"fx_wind", &"fx_block_scatter", &"fx_fireflies", &"fx_bubbles",
		&"fx_stardust", &"fx_bell_glint", &"fx_equip_twinkle"]
const MAX_PARTICLES_PER_EFFECT: int = 48
const PIECE_TRIANGLE_LIMIT: int = 24
const FIXED_FPS: int = 30
const SEED: int = 20261208
const ROOT_PREFIX: String = "Fx_"
const META_EFFECT: StringName = &"boko_fx"
## 흩어지는 블록 색 = 코딩 블록 범주 색(BlockStyles — 퍼즐 편집기의 블록과 같은 색: 이동 · 행동 · 반복 · 조건)
const BLOCK_CATEGORIES: Array[StringName] = [&"motion", &"action", &"loop", &"condition"]

## 효과마다 수치: amount(한 번 / 늘) · lifetime(한 번 / 늘) · explosiveness(한 번 / 늘) · 조각 크기
const SPEC: Dictionary = {
	&"fx_sparkle": {"amount": [16, 8], "lifetime": [0.9, 1.4], "explosive": [0.9, 0.0], "piece": 0.07},
	&"fx_smoke": {"amount": [8, 6], "lifetime": [2.2, 2.4], "explosive": [0.3, 0.0], "piece": 0.22},
	&"fx_wind": {"amount": [10, 8], "lifetime": [1.2, 1.6], "explosive": [0.5, 0.0], "piece": 0.5},
	&"fx_block_scatter": {"amount": [5, 3], "lifetime": [1.5, 2.0], "explosive": [1.0, 0.0], "piece": 0.16},
	&"fx_fireflies": {"amount": [12, 14], "lifetime": [1.8, 3.2], "explosive": [0.6, 0.0], "piece": 0.05},
	&"fx_bubbles": {"amount": [10, 10], "lifetime": [1.6, 2.6], "explosive": [0.7, 0.0], "piece": 0.09},
	&"fx_stardust": {"amount": [16, 18], "lifetime": [1.4, 2.4], "explosive": [0.8, 0.0], "piece": 0.05},
	&"fx_bell_glint": {"amount": [6, 4], "lifetime": [1.2, 2.4], "explosive": [0.6, 0.0], "piece": 0.05},
	&"fx_equip_twinkle": {"amount": [20, 4], "lifetime": [1.0, 1.6], "explosive": [0.7, 0.0], "piece": 0.06},
}
## (P6-AR) 효과마다 입자 상한(GAME_DESIGN §9.9 — 표에 없는 효과는 MAX_PARTICLES_PER_EFFECT)
const PARTICLE_CAPS: Dictionary = {&"fx_bell_glint": 12, &"fx_equip_twinkle": 24}
## 보이는 상자 기본값(효과 루트 기준 — 표에 없는 효과)
const DEFAULT_VISIBILITY_BOX: AABB = AABB(Vector3(-4.0, -2.0, -4.0), Vector3(8.0, 8.0, 8.0))
## (P7-O3) 효과마다 보이는 상자. 바람방울 반짝 = 종 몸 가운데(LowPolyCollectibles.BELL_CENTER y −0.19) 둘레 반지름 0.2 구에서 나 0.15 m/s 이하로
##   2.4 s 오른다(≤ 0.36 m · 옆 30° ≤ 0.18 m · 조각 반 높이 0.08) → x · z ±0.41 · y −0.47 ~ +0.45에 흔들림(±0.12 rad — 입자는 세계 좌표에 남는다) ·
##   여유 0.25~0.3 m를 더한 1.4 × 1.5 × 1.4 m
const VISIBILITY_BOXES: Dictionary = {&"fx_bell_glint": AABB(Vector3(-0.7, -0.75, -0.7), Vector3(1.4, 1.5, 1.4))}
## 바람방울 반짝 · 입기 반짝 색(바람방울 종 몸 옅은 빛 · 보코 주머니 무늬 노랑)
const BELL_GLINT: Color = Color("#FFF6C2")
const EQUIP_TWINKLE: Color = Color("#FFE27A")
## 입기 반짝 고리(보코 둘레 — 반지름 · 높이 가운데)
const EQUIP_RING_RADIUS: float = 0.45
const EQUIP_RING_Y: float = 0.5
## 움직임 줄이기 정지 반짝 조각 이름
const STILL_NODE: String = "Still"
## 월드 효과 색(월드 파일 1.1절 보조색 — 반딧불 · 별빛)
const FIREFLY: Color = Color("#FFF3A3")
const STARDUST: Color = Color("#FFF6C2")


static func has_effect(gen: StringName) -> bool:
	return SPEC.has(gen)


## 그 효과의 입자 상한(GAME_DESIGN §9.9 — 바람방울 12 · 입기 24, 그 밖 MAX_PARTICLES_PER_EFFECT)
static func particle_cap(gen: StringName) -> int:
	return int(PARTICLE_CAPS.get(gen, MAX_PARTICLES_PER_EFFECT))


## (P6-AR) 움직임 줄이기면 멈춘 반짝 하나(build_still), 아니면 입자 효과(build) — 바람방울 · 입기 반짝을 붙이는 쪽(허브 배치기 · 꾸미기 미리보기)이 쓴다.
## shared = (P7-O3) 자원 나눠 쓰기 사전(머리 주석 — 부르는 쪽이 들고 있는 것. 비어 있으면 채운다)
static func build_for(gen: StringName, palette: LowPolyPalette, loop: bool, amount_ratio: float, reduce_motion: bool,
		shared: Variant = null) -> Node3D:
	if reduce_motion:
		return build_still(gen, palette, loop, shared)
	return build(gen, palette, loop, amount_ratio, shared)


## (P7-O3) 그 효과의 보이는 상자(효과 루트 기준 — VISIBILITY_BOXES, 없으면 DEFAULT_VISIBILITY_BOX)
static func visibility_box(gen: StringName) -> AABB:
	return VISIBILITY_BOXES.get(gen, DEFAULT_VISIBILITY_BOX) as AABB


## (P7-O3) 나눠 쓰는 자원 하나: shared(Dictionary)에 key가 있으면 그것, 없으면 make()로 만들어 넣는다. shared가 Dictionary가 아니면 매번 make()
static func _shared(shared: Variant, key: String, make: Callable) -> Resource:
	if not (shared is Dictionary):
		return make.call() as Resource
	var d: Dictionary = shared
	if not d.has(key):
		d[key] = make.call()
	return d[key] as Resource


## (P6-AR — UI_UX_SPEC §7.7 "색종이·반짝이 → 정지 반짝이 그림") 입자 없는 멈춘 반짝 하나: 루트 "Fx_<효과>"(메타 boko_fx = 효과 이름) 아래
## MeshInstance3D "Still"(네 갈래 반짝 판 — 효과 색 정점 색 · 공유 정점 색 재질) 하나. 자리 = 그 효과가 나는 곳 가운데(바람방울 = 종 몸 위 ·
## 입기 = 보코 머리 옆). 한 번 효과(loop = false)는 같은 시간(duration_sec) 뒤 스스로 지워진다. 모르는 효과 = null
static func build_still(gen: StringName, palette: LowPolyPalette = null, loop: bool = false, shared: Variant = null) -> Node3D:
	if not SPEC.has(gen):
		return null
	var p: LowPolyPalette = palette if palette != null else LowPolyPalette.new()
	var root := Node3D.new()
	root.name = ROOT_PREFIX + String(gen).trim_prefix("fx_")
	root.set_meta(META_EFFECT, gen)
	var mi := MeshInstance3D.new()
	mi.name = STILL_NODE
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.mesh = _shared(shared, "still|%s|%d" % [gen, p.get_instance_id()],
			func() -> Resource: return still_builder(gen, p).commit(p.vertex_material())) as Mesh
	mi.position = still_position(gen)
	root.add_child(mi)
	if not loop:
		var timer := Timer.new()
		timer.name = "Expire"
		timer.one_shot = true
		timer.autostart = true
		timer.wait_time = duration_sec(gen)
		timer.timeout.connect(root.queue_free)
		root.add_child(timer)
	return root


## 정지 반짝 조각(네 갈래 별 판 — 앞뒤 양면, 효과 색 정점 색)
static func still_builder(gen: StringName, p: LowPolyPalette) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var c: Color = _color_of(gen, p)
	if gen == &"fx_block_scatter":
		c = BlockStyles.CATEGORY_FILL[BLOCK_CATEGORIES[0]]
	b.color = c
	var s: float = float((SPEC[gen] as Dictionary)["piece"]) * 2.2
	var pts := PackedVector3Array()
	for i: int in range(8):
		var a: float = TAU * float(i) / 8.0 + PI * 0.5
		var r: float = s if i % 2 == 0 else s * 0.32
		pts.append(Vector3(cos(a) * r, sin(a) * r, 0.0))
	for i: int in range(8):
		var j: int = (i + 1) % 8
		b.add_triangle_facing(Vector3.ZERO, pts[i], pts[j], Vector3.FORWARD)
		b.add_triangle_facing(Vector3(0.0, 0.0, 0.004), pts[i] + Vector3(0.0, 0.0, 0.004), pts[j] + Vector3(0.0, 0.0, 0.004), Vector3.BACK)
	return b


## 정지 반짝 자리(효과 루트 기준)
static func still_position(gen: StringName) -> Vector3:
	match gen:
		&"fx_bell_glint":
			return LowPolyCollectibles.BELL_CENTER + Vector3(0.1, 0.12, -0.08)
		&"fx_equip_twinkle":
			return Vector3(EQUIP_RING_RADIUS * 0.7, EQUIP_RING_Y + 0.35, -0.1)
	return Vector3(0.0, 0.3, 0.0)


static func effects() -> Array[StringName]:
	return EFFECTS.duplicate()


## 한 번 터지는 효과가 스스로 지워질 때까지(초) — 가장 긴 입자 수명 + 여유 0.2 s. 모르는 효과 = 0
static func duration_sec(gen: StringName) -> float:
	if not SPEC.has(gen):
		return 0.0
	return float((SPEC[gen] as Dictionary)["lifetime"][0]) + 0.2


## 효과 노드(Node3D "Fx_<효과>" — 자식 GPUParticles3D 1개 이상, 메타 boko_fx = 효과 이름). 모르는 효과 = null.
## amount_ratio = 품질 입자 비율(0~1 — 트리에 붙은 뒤 QualityPresets.apply가 다시 맞출 수도 있다).
## shared = (P7-O3) 자원 나눠 쓰기 사전(머리 주석 — 없으면 방출기마다 새 재질 · 메시)
static func build(gen: StringName, palette: LowPolyPalette = null, loop: bool = false, amount_ratio: float = 1.0,
		shared: Variant = null) -> Node3D:
	if not SPEC.has(gen):
		return null
	var p: LowPolyPalette = palette if palette != null else LowPolyPalette.new()
	var root := Node3D.new()
	root.name = ROOT_PREFIX + String(gen).trim_prefix("fx_")
	root.set_meta(META_EFFECT, gen)
	var mode: int = 1 if loop else 0
	var spec: Dictionary = SPEC[gen]
	if gen == &"fx_block_scatter":
		for k: int in range(BLOCK_CATEGORIES.size()):
			var c: Color = BlockStyles.CATEGORY_FILL[BLOCK_CATEGORIES[k]]
			root.add_child(_emitter(gen, p, spec, mode, c, amount_ratio, k, shared))
	else:
		root.add_child(_emitter(gen, p, spec, mode, _color_of(gen, p), amount_ratio, 0, shared))
	if not loop:
		var timer := Timer.new()
		timer.name = "Expire"
		timer.one_shot = true
		timer.autostart = true
		timer.wait_time = duration_sec(gen)
		timer.timeout.connect(root.queue_free)
		root.add_child(timer)
	return root


## 효과 노드 아래 입자 수 합(amount — 비율 적용 전 상한). 성능 시험·한 화면 합계 확인용
static func particle_total(node: Node) -> int:
	var total: int = 0
	if node is GPUParticles3D:
		total += (node as GPUParticles3D).amount
	for c: Node in node.get_children():
		total += particle_total(c)
	return total


## 조각 메시 빌더(흰 정점 색 — 입자 색이 곱해진다). 시험이 삼각형 수를 본다
static func piece_builder(gen: StringName) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = Color.WHITE
	var s: float = float((SPEC.get(gen, {"piece": 0.1}) as Dictionary)["piece"])
	match gen:
		&"fx_sparkle":
			b.add_sphere(Vector3(s, s * 1.4, s), 4, 2, Vector3.ZERO)          # 세로로 긴 팔면체(반짝 마름모)
		&"fx_smoke":
			b.add_sphere(Vector3(s, s * 0.85, s), 6, 3, Vector3.ZERO)         # 뭉게 덩어리 24
		&"fx_wind":
			# 바람 줄(세로 Y로 긴 얇은 마름모 — 입자 Y축을 속도에 맞춘다), 양면
			var q: Array = [Vector3(0.0, -s * 0.5, 0.0), Vector3(0.035, 0.0, 0.0), Vector3(0.0, s * 0.5, 0.0), Vector3(-0.035, 0.0, 0.0)]
			b.add_quad_facing(q, Vector3.BACK)
			b.add_quad_facing(q, Vector3.FORWARD)
		&"fx_block_scatter":
			b.add_box(Vector3(s, s, s))
		&"fx_fireflies":
			b.add_sphere(Vector3(s, s, s), 5, 3, Vector3.ZERO)                # 작은 빛 구 20
		&"fx_bubbles":
			b.add_sphere(Vector3(s, s, s), 6, 3, Vector3.ZERO)                # 둥근 방울 24(불투명 — 흰빛)
		&"fx_stardust":
			b.add_sphere(Vector3(s * 0.7, s * 1.5, s * 0.7), 4, 2, Vector3.ZERO)   # 세로로 긴 작은 마름모(반짝)
		&"fx_bell_glint":
			b.add_sphere(Vector3(s * 0.6, s * 1.6, s * 0.6), 4, 2, Vector3.ZERO)   # 세로로 긴 반짝 마름모 8
		&"fx_equip_twinkle":
			b.add_sphere(Vector3(s * 0.7, s * 1.5, s * 0.7), 4, 2, Vector3.ZERO)   # 반짝 마름모 8
		_:
			b.add_box(Vector3(s, s, s))
	return b


static func _color_of(gen: StringName, p: LowPolyPalette) -> Color:
	match gen:
		&"fx_sparkle":
			return p.accent.lerp(Color.WHITE, 0.25)
		&"fx_smoke":
			return p.cloud().darkened(0.1)
		&"fx_wind":
			return LowPolyPalette.WHITE_SOFT
		&"fx_fireflies":
			return FIREFLY
		&"fx_bubbles":
			return LowPolyPalette.WHITE_SOFT.lerp(p.sky_top, 0.22)
		&"fx_stardust":
			return STARDUST
		&"fx_bell_glint":
			return BELL_GLINT
		&"fx_equip_twinkle":
			return EQUIP_TWINKLE
	return Color.WHITE


static func _emitter(gen: StringName, p: LowPolyPalette, spec: Dictionary, mode: int, color: Color, amount_ratio: float,
		index: int, shared: Variant = null) -> GPUParticles3D:
	var e := GPUParticles3D.new()
	e.name = "Emitter%d" % index
	e.amount = int((spec["amount"] as Array)[mode])
	e.lifetime = float((spec["lifetime"] as Array)[mode])
	e.explosiveness = float((spec["explosive"] as Array)[mode])
	e.one_shot = mode == 0
	e.emitting = true
	e.fixed_fps = FIXED_FPS
	e.use_fixed_seed = true
	e.seed = SEED + index * 7919
	e.amount_ratio = clampf(amount_ratio, 0.0, 1.0)
	e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	e.visibility_aabb = visibility_box(gen)
	e.draw_pass_1 = _shared(shared, "piece|%s|%d" % [gen, p.get_instance_id()],
			func() -> Resource: return piece_builder(gen).commit(p.vertex_material())) as Mesh
	e.process_material = _shared(shared, "process|%s|%s" % [gen, color.to_html()],
			func() -> Resource: return process_material(gen, color)) as ParticleProcessMaterial
	return e


## 효과 하나의 입자 처리 재질(색 · 나는 모양 · 속도 · 크기 곡선 — 효과마다 수치). (P7-O3) 나눠 쓰려고 방출기 만들기에서 떼어 냈다 — 값은 그대로
static func process_material(gen: StringName, color: Color) -> ParticleProcessMaterial:
	var m := ParticleProcessMaterial.new()
	m.color = color
	m.gravity = Vector3.ZERO
	match gen:
		&"fx_sparkle":
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
			m.emission_sphere_radius = 0.4
			m.direction = Vector3.UP
			m.spread = 60.0
			m.initial_velocity_min = 1.2
			m.initial_velocity_max = 2.2
			m.gravity = Vector3(0.0, -1.5, 0.0)
			m.damping_min = 1.0
			m.damping_max = 1.5
			m.particle_flag_rotate_y = true
			m.angular_velocity_min = 90.0
			m.angular_velocity_max = 220.0
			m.scale_curve = _curve([Vector2(0.0, 0.3), Vector2(0.2, 1.0), Vector2(1.0, 0.0)])
		&"fx_smoke":
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
			m.emission_sphere_radius = 0.25
			m.direction = Vector3.UP
			m.spread = 15.0
			m.initial_velocity_min = 0.5
			m.initial_velocity_max = 0.9
			m.gravity = Vector3(0.0, 0.15, 0.0)
			m.scale_min = 0.8
			m.scale_max = 1.3
			m.scale_curve = _curve([Vector2(0.0, 0.4), Vector2(0.3, 1.0), Vector2(1.0, 0.0)])
		&"fx_wind":
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
			m.emission_box_extents = Vector3(0.3, 0.6, 1.2)
			m.direction = Vector3.RIGHT
			m.spread = 10.0
			m.initial_velocity_min = 3.0
			m.initial_velocity_max = 4.5
			m.particle_flag_align_y = true
			m.scale_curve = _curve([Vector2(0.0, 0.0), Vector2(0.2, 1.0), Vector2(1.0, 0.0)])
		&"fx_block_scatter":
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
			m.emission_sphere_radius = 0.3
			m.direction = Vector3.UP
			m.spread = 70.0
			m.initial_velocity_min = 2.5
			m.initial_velocity_max = 4.0
			m.gravity = Vector3(0.0, -6.0, 0.0)
			m.particle_flag_rotate_y = true
			m.angular_velocity_min = 180.0
			m.angular_velocity_max = 360.0
			m.scale_curve = _curve([Vector2(0.0, 1.0), Vector2(0.7, 1.0), Vector2(1.0, 0.0)])
		&"fx_fireflies":
			# 넓은 상자 안에서 천천히 떠돌며 두 번 깜빡인다(크기 곡선 — 빛 구가 커졌다 작아졌다)
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
			m.emission_box_extents = Vector3(1.6, 0.7, 1.6)
			m.direction = Vector3.UP
			m.spread = 180.0
			m.initial_velocity_min = 0.15
			m.initial_velocity_max = 0.4
			m.gravity = Vector3(0.0, 0.02, 0.0)
			m.damping_min = 0.05
			m.damping_max = 0.15
			m.scale_curve = _curve([Vector2(0.0, 0.0), Vector2(0.15, 1.0), Vector2(0.4, 0.25), Vector2(0.6, 1.0), Vector2(0.8, 0.2),
					Vector2(1.0, 0.0)])
		&"fx_bubbles":
			# 입에서 비스듬히(+X) 오르며 조금 부풀다가 톡 — 공장 통풍구 구름 방울과 같은 쪽으로 밀린다
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
			m.emission_sphere_radius = 0.2
			m.direction = Vector3(0.25, 1.0, 0.0).normalized()
			m.spread = 18.0
			m.initial_velocity_min = 0.6
			m.initial_velocity_max = 1.0
			m.gravity = Vector3(0.15, 0.1, 0.0)
			m.scale_min = 0.6
			m.scale_max = 1.4
			m.scale_curve = _curve([Vector2(0.0, 0.3), Vector2(0.2, 1.0), Vector2(0.85, 1.0), Vector2(0.93, 1.25), Vector2(1.0, 0.0)])
		&"fx_stardust":
			# 넓게 퍼져 천천히 내려앉으며 돌고 반짝인다
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
			m.emission_box_extents = Vector3(2.0, 0.4, 2.0)
			m.direction = Vector3.DOWN
			m.spread = 25.0
			m.initial_velocity_min = 0.2
			m.initial_velocity_max = 0.45
			m.gravity = Vector3(0.0, -0.08, 0.0)
			m.particle_flag_rotate_y = true
			m.angular_velocity_min = 60.0
			m.angular_velocity_max = 140.0
			m.scale_curve = _curve([Vector2(0.0, 0.0), Vector2(0.1, 1.0), Vector2(0.35, 0.35), Vector2(0.6, 1.0), Vector2(1.0, 0.0)])
		&"fx_bell_glint":
			# 종 몸 둘레 작은 구 안에서 나 천천히 오르며 한 번 반짝(봉우리 1개 — 번쩍임 ≤ 3회/초)
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
			m.emission_sphere_radius = 0.2
			m.emission_shape_offset = LowPolyCollectibles.BELL_CENTER
			m.direction = Vector3.UP
			m.spread = 30.0
			m.initial_velocity_min = 0.05
			m.initial_velocity_max = 0.15
			m.particle_flag_rotate_y = true
			m.angular_velocity_min = 40.0
			m.angular_velocity_max = 90.0
			m.scale_curve = _curve([Vector2(0.0, 0.0), Vector2(0.5, 1.0), Vector2(1.0, 0.0)])
		&"fx_equip_twinkle":
			# 보코 둘레 고리(반지름 0.45, 높이 0.2~0.8)에서 솟으며 한 번 반짝 — 카메라 흔들림·큰 면적 번쩍임 없음
			m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
			m.emission_ring_axis = Vector3.UP
			m.emission_ring_radius = EQUIP_RING_RADIUS
			m.emission_ring_inner_radius = EQUIP_RING_RADIUS - 0.08
			m.emission_ring_height = 0.6
			m.emission_shape_offset = Vector3(0.0, EQUIP_RING_Y, 0.0)
			m.direction = Vector3.UP
			m.spread = 20.0
			m.initial_velocity_min = 0.3
			m.initial_velocity_max = 0.7
			m.damping_min = 0.3
			m.damping_max = 0.6
			m.particle_flag_rotate_y = true
			m.angular_velocity_min = 90.0
			m.angular_velocity_max = 180.0
			m.scale_curve = _curve([Vector2(0.0, 0.0), Vector2(0.35, 1.0), Vector2(1.0, 0.0)])
	return m


static func _curve(points: Array[Vector2]) -> CurveTexture:
	var c := Curve.new()
	for q: Vector2 in points:
		c.add_point(q)
	var t := CurveTexture.new()
	t.width = 32
	t.curve = c
	return t
