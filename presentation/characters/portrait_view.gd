class_name PortraitView
extends Control
## 친구 초상(그림 다듬기 — D-193, UI_UX_SPEC WF-04 "얼굴 = NPC 리그 표정"): 둥근 틀 안에 그 NPC의 **진짜 3D 리그**(몸 색 · 액세서리 · 성격 —
## RigFactory.create_npc, 허브 · 퍼즐과 같은 길)를 작은 SubViewport로 그린다. 대화 상자 · 미션 패널 · 말풍선이 함께 쓴다.
## - 그림값이 싸게: 자기 3D 세계(own_world_3d) 하나 · SceneLook의 해와 주변광 · 그림자 없음 · 게임과 같은 정점 색 재질(셰이더를 새로 만들지 않는다).
##   평소 1초에 IDLE_HZ번만 다시 그리고(숨쉬기 · 눈 깜빡임), 표정이 바뀌거나 말을 시작하면 잠깐 매 틀. 움직임 줄이기 = 바뀔 때 한 번만.
## - 둥근 꼴: 원 다각형에 그림을 입힌다(셰이더 · 마스크 없음). 테두리 = 친구 색 + 잉크 선(고대비 = 검정 선을 따라감).
## - 리그를 만들 수 없으면(자산 없음 · 모르는 NPC) 몸 색 원 + 웃는 얼굴로 대신 그린다. 색만으로 알리지 않는다 — 쓰는 쪽이 이름을 곁에 둔다.
## - 표정 = set_emote(대화 표정 이름 8종 — ProceduralRig.EMOTE_FACES). 말 시작 = nudge()(살짝 통통 — 움직임 줄이기면 안 함).

const IDLE_HZ: float = 12.0
const AWAKE_SEC: float = 0.45            # 표정 · 말 시작 뒤 매 틀 그리는 시간
const HOP_SEC: float = 0.30
const TALK_SEC: float = 0.13            # 말할 때 입이 바뀌는 틈(1초에 네 번쯤 벌렸다 다문다)
const RENDER_SCALE: float = 2.0          # 그림 크기 = 칸 × 이 값(작은 글자 배율에서도 또렷하게)
const RENDER_MAX: int = 512
const FOV: float = 22.0
const YAW_DEG: float = 15.0              # 살짝 옆에서 — 코앞 정면보다 둥근 몸이 보인다
const PITCH_DEG: float = 5.0
const SEGMENTS: int = 56
const MIN_WINDOW: float = 0.60           # 한 화면에 담는 가장 작은 높이(m)
const SMALL_PX: float = 80.0             # 이보다 작은 초상(말풍선)은 얼굴만 크게
const SMALL_WINDOW: float = 0.46

var _services: AppServices = null
var _npc: NpcDefinition = null
var _is_boko: bool = false
var _still: bool = false                  # 늘 멈춘 그림(카드 여럿을 한 화면에 — 바뀔 때 한 번만 그린다)
var _visuals: Variant = null              # 정해진 옷(다른 놀이 친구의 보코 — null = 지금 입은 옷을 따라간다)
var _color: Color = UiTokens.SKY_TOP
var _emote: StringName = &"neutral"
var _reduce: bool = false
var _viewport: SubViewport = null
var _rig: CharacterRig = null
var _awake: float = 0.0
var _hop: float = -1.0
var _talking: bool = false
var _talk: float = 0.0
var _mouth_open: bool = false
var _tick: float = 0.0
var _mark: int = 0                       # 리그를 만든 때까지 그려진 틀 수
var _drawn: bool = false                 # 그림이 한 번이라도 그려졌나(그전에는 바탕색만)


## px = 한 변. npc가 null이면 color 원 + 웃는 얼굴
static func create(services: AppServices, npc: NpcDefinition, px: float, color: Color = UiTokens.SKY_TOP) -> PortraitView:
	var v := PortraitView.new()
	v._services = services
	v._npc = npc
	v._color = color_of(npc, color)
	v.custom_minimum_size = Vector2(px, px)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v


## 보코의 초상(지금 입은 꾸미기 — 갈아입으면 따라 갈아입는다). 테두리 = 보코 산호색
static func create_boko(services: AppServices, px: float) -> PortraitView:
	var v := PortraitView.create(services, null, px, LowPolyPalette.BOKO_BODY)
	v._is_boko = true
	return v


## (0.6.0 — ADR-0031) 다른 놀이 친구의 보코: loadout(ProgressionService.loadout_of의 꼴)대로 입고, 테두리 = 그 몸 색. 갈아입지 않는다
static func create_boko_wearing(services: AppServices, loadout: Dictionary, px: float) -> PortraitView:
	var v := PortraitView.create_boko(services, px)
	v._visuals = LoadoutResolver.visuals_of(loadout)
	v._still = true
	v._reduce = true
	var hex: String = str(((v._visuals as Dictionary).get(&"body_color", {}) as Dictionary).get("color", ""))
	if Color.html_is_valid(hex):
		v._color = Color.html(hex)
	return v


## NPC 몸 색(world.json appearance.body_color) — 없거나 틀리면 fallback
static func color_of(npc: NpcDefinition, fallback: Color) -> Color:
	if npc == null:
		return fallback
	var look: Variant = npc.to_dict().get("appearance", {})
	var hex: Variant = (look as Dictionary).get("body_color", null) if look is Dictionary else null
	return Color.html(hex) if hex is String and Color.html_is_valid(hex) else fallback


## 움직임 줄이기 — 숨쉬기 · 통통 없이 멈춘 그림(표정은 그대로 바뀐다)
func set_reduce_motion(on: bool) -> void:
	on = on or _still
	_reduce = on
	if on:
		_hop = -1.0
		set_talking(false)
		if _rig != null:
			_rig.position.y = 0.0
			_rig.scale = Vector3.ONE
	if _viewport != null:
		_viewport.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT
	_wake()


func set_emote(emote: StringName) -> void:
	_emote = emote
	if _rig is ProceduralRig:
		(_rig as ProceduralRig).set_emote(emote)
	_wake()


func get_emote() -> StringName:
	return _emote


func get_color() -> Color:
	return _color


## 지금 그려진 리그(시험 · 진단 — 대신 그린 얼굴이면 null)
func get_rig() -> CharacterRig:
	return _rig


## 말을 시작함 — 살짝 통통
func nudge() -> void:
	if not _reduce:
		_hop = 0.0
	_wake()


## 말하는 중(글자가 나타나는 동안) — 입을 벌렸다 다문다. 움직임 줄이기면 하지 않는다
func set_talking(on: bool) -> void:
	on = on and not _reduce
	if on == _talking:
		return
	_talking = on
	_talk = 0.0
	_mouth_open = false
	if not on and _rig is ProceduralRig:
		(_rig as ProceduralRig).set_emote(_emote)      # 표정의 입으로 돌아온다
	_wake()


func is_talking() -> bool:
	return _talking


func _ready() -> void:
	if _services != null and _services.settings != null and _services.settings.is_loaded():
		_reduce = _still or bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))
	if _services != null and _services.events != null:
		_services.events.settings_changed.connect(_on_settings_changed)
		if _is_boko and _visuals == null:
			_services.events.progress_changed.connect(_on_progress_changed)
	_build()
	_wake()


## 움직임 줄이기는 초상이 스스로 따라간다(쓰는 쪽이 알려 주지 않아도 — 힌트 카드 · 말풍선 · 실패 패널)
func _on_settings_changed(section: StringName) -> void:
	if section == &"accessibility":
		set_reduce_motion(bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion")))


func _on_progress_changed(change: ProgressChange) -> void:
	if change != null and change.kind == &"cosmetic" and _rig != null:
		LoadoutResolver.apply(_rig, _services.progression)
		_wake()


func _process(delta: float) -> void:
	if _viewport == null or not is_visible_in_tree():
		return                           # 숨은 초상은 그리지 않는다(다시 보이면 _wake)
	if not _drawn and Engine.get_frames_drawn() > _mark:
		_drawn = true                    # 첫 그림이 끝났다 → 틀에 입힌다
		queue_redraw()
	if _hop >= 0.0:
		_hop += delta
		var k: float = clampf(_hop / HOP_SEC, 0.0, 1.0)
		var s: float = sin(k * PI)
		_rig.position.y = 0.035 * s
		_rig.scale = Vector3(1.0 - 0.02 * s, 1.0 + 0.035 * s, 1.0 - 0.02 * s)
		if k >= 1.0:
			_hop = -1.0
	if _talking and _rig is ProceduralRig:
		_talk += delta
		if _talk >= TALK_SEC:
			_talk = 0.0
			_mouth_open = not _mouth_open
			(_rig as ProceduralRig).set_expression(&"big" if _mouth_open else &"smile")
			_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	_tick += delta
	_awake = maxf(0.0, _awake - delta)
	if _awake > 0.0 or (not _reduce and _tick >= 1.0 / IDLE_HZ):
		_tick = 0.0
		_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_RESIZED:
		queue_redraw()
	elif what == NOTIFICATION_VISIBILITY_CHANGED and is_node_ready() and is_visible_in_tree():
		_wake()


func _wake() -> void:
	_awake = AWAKE_SEC
	if _viewport != null:
		_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


func _build() -> void:
	if _viewport != null or (_npc == null and not _is_boko) or _services == null or _services.assets == null:
		return
	var library := ProceduralAssetLibrary.new()
	var factory: RigFactory = RigFactory.from_assets(_services.assets, library, _services.logger)
	var rig_key: String = String(MenuBoko.RIG_KEY)
	if not _is_boko:
		factory.set_npc_looks(RigFactory.npc_looks_from([_npc]))
		rig_key = String(factory.npc_look(_npc.npc_id).get("rig", ""))
	if not factory.has_builder(factory.resolve_source(rig_key)):
		return                           # 모르는 리그 — 대신 그린 얼굴
	var worn: Dictionary = _visuals if _visuals != null else LoadoutResolver.visuals(_services.progression)
	_rig = factory.create(MenuBoko.RIG_KEY, worn) if _is_boko else factory.create_npc(_npc.npc_id)
	_viewport = SubViewport.new()
	_viewport.name = "Viewport"
	_viewport.own_world_3d = true
	_viewport.msaa_3d = Viewport.MSAA_4X
	var side: int = clampi(int(ceilf(maxf(custom_minimum_size.x, size.x) * RENDER_SCALE)), 64, RENDER_MAX)
	_viewport.size = Vector2i(side, side)
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	_viewport.gui_disable_input = true
	_viewport.process_mode = Node.PROCESS_MODE_DISABLED if _reduce else Node.PROCESS_MODE_INHERIT
	var env := WorldEnvironment.new()
	env.environment = SceneLook.make_environment(library.palette, backdrop(_color))
	_viewport.add_child(env)
	var sun: DirectionalLight3D = SceneLook.make_sun()
	sun.remove_from_group(QualityPresets.SUN_GROUP)      # 게임 화면의 해가 아니다(화질이 그림자를 켜지 않게)
	_viewport.add_child(sun)
	_rig.rotation.y = PI                                 # 앞(−Z)이 카메라 · 해 쪽(+Z)을 본다
	_viewport.add_child(_rig)
	_rig.set_reduce_motion(true)
	if _rig is ProceduralRig:
		(_rig as ProceduralRig).set_emote(_emote)
	for n: Node in _rig.find_children("*", "Node3D", true, false):
		if n.is_in_group(QualityPresets.BLOB_SHADOW_GROUP):
			(n as Node3D).visible = false
	var cam := Camera3D.new()
	cam.name = "Camera"
	cam.fov = FOV
	_viewport.add_child(cam)
	_aim(cam)
	cam.current = true
	add_child(_viewport)
	_mark = Engine.get_frames_drawn()
	_keep_shaders()


## 이름표 바탕 = 친구 색을 잉크 글자가 또렷하게 읽힐 때까지 밝힌 것(대비 7 이상)
static func tag_color(c: Color) -> Color:
	var out: Color = c
	for k: int in range(12):
		if ColorPatterns.contrast_ratio(UiTokens.INK, out) >= 7.0:
			break
		out = out.lerp(Color.WHITE, 0.12)
	return out


## 이름표 상자(둥근 알약 — 친구 색). 고대비 = 흰 바탕 + 검정 테두리
static func tag_box(c: Color, high_contrast: bool) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = UiTokens.HC_PAPER if high_contrast else tag_color(c)
	b.set_corner_radius_all(UiTokens.RADIUS_L)
	b.set_border_width_all(UiTokens.HC_BORDER if high_contrast else UiTokens.BORDER)
	b.border_color = UiTokens.HC_INK if high_contrast else c.darkened(0.25)
	b.content_margin_left = UiTokens.GAP_M + 2
	b.content_margin_right = UiTokens.GAP_M + 2
	b.content_margin_top = 2
	b.content_margin_bottom = 4
	return b


## 그림 바탕 = 친구 색을 아주 옅게(크림에 섞음 — 순백 아님)
static func backdrop(c: Color) -> Color:
	return UiTokens.PAPER_CREAM.lerp(c.lightened(0.35), 0.38)


## 카메라: 얼굴 아래부터 머리 위 액세서리 끝까지 담는다(리그마다 키 · 모자가 다르다)
func _aim(cam: Camera3D) -> void:
	var box := AABB()
	var first: bool = true
	for n: Node in _rig.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or mi.mesh.get_surface_count() == 0:
			continue
		var xf := Transform3D.IDENTITY
		var shown: bool = true
		var cur: Node = mi
		while cur != null and cur != _rig:
			var n3 := cur as Node3D
			if n3 != null:
				shown = shown and n3.visible
				xf = n3.transform * xf
			cur = cur.get_parent()
		if not shown:
			continue
		var part: AABB = xf * mi.mesh.get_aabb()
		box = part if first else box.merge(part)
		first = false
	var face: Vector3 = _in_rig(_rig.get_socket(&"face"))
	var top: float = box.end.y + 0.03
	var low: float = maxf(box.position.y - 0.03, face.y - 0.27)
	var high: float = maxf(top - low, MIN_WINDOW)
	if custom_minimum_size.x < SMALL_PX:
		high = SMALL_WINDOW
		low = face.y - SMALL_WINDOW * 0.52
		top = low + high
	var aim := Vector3(0.0, (top + low) * 0.5, face.z * 0.45)
	var away: float = high * 0.5 / tan(deg_to_rad(FOV * 0.5)) + absf(face.z) * 0.6
	var dir: Vector3 = Basis(Vector3.UP, deg_to_rad(YAW_DEG)) * (Basis(Vector3.RIGHT, deg_to_rad(PITCH_DEG)) * Vector3.FORWARD)
	var turn := Basis(Vector3.UP, PI)
	cam.transform = Transform3D(Basis.looking_at(turn * -dir, Vector3.UP), turn * (aim + dir * away))


## 리그 안 노드의 자리(리그 기준)
func _in_rig(n: Node3D) -> Vector3:
	var xf := Transform3D.IDENTITY
	var cur: Node = n
	while cur != null and cur != _rig:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf.origin


## 재질 셰이더 키를 앱 수명 ShaderKeeper에 남긴다 — 패널을 닫았다 열 때 다시 컴파일하지 않게(BUG-0089 · 0094와 같은 길, 없으면 = 시험 단독 · 아무 일 없음)
func _keep_shaders() -> void:
	var sm: SceneManager = get_tree().get_first_node_in_group(SceneManager.GROUP) as SceneManager if is_inside_tree() else null
	if sm != null:
		sm.keep_shaders_from(_viewport)


func _draw() -> void:
	var r: float = minf(size.x, size.y) * 0.5 - 1.0
	if r <= 4.0:
		return
	var c: Vector2 = size * 0.5
	var ink: Color = get_theme_color(&"ink", UiTokens.PALETTE_TYPE) if has_theme_color(&"ink", UiTokens.PALETTE_TYPE) else UiTokens.INK
	var ring: float = maxf(3.0, r * 0.075)
	draw_circle(c, r, ink, true, -1.0, true)
	draw_circle(c, r - maxf(1.5, r * 0.025), _color, true, -1.0, true)
	var inner: float = r - ring - maxf(1.5, r * 0.025)
	draw_circle(c, inner, backdrop(_color), true, -1.0, true)
	if _viewport == null:
		_draw_token(c, inner, ink)
	elif _drawn:
		var pts := PackedVector2Array()
		var uvs := PackedVector2Array()
		for k: int in range(SEGMENTS):
			var d := Vector2.from_angle(TAU * float(k) / float(SEGMENTS))
			pts.append(c + d * inner)
			uvs.append(Vector2(0.5, 0.5) + d * 0.5)
		draw_colored_polygon(pts, Color.WHITE, uvs, _viewport.get_texture())
	draw_arc(c, inner, 0.0, TAU, SEGMENTS, _color.darkened(0.22), maxf(1.5, r * 0.02), true)


## 대신 그리는 얼굴(리그를 만들 수 없을 때): 몸 색 원 + 눈 + 웃는 입
func _draw_token(c: Vector2, r: float, ink: Color) -> void:
	draw_circle(c + Vector2(0.0, r * 0.12), r * 0.72, _color, true, -1.0, true)
	for sx: float in [-1.0, 1.0]:
		draw_circle(c + Vector2(sx * r * 0.24, r * 0.02), r * 0.085, ink, true, -1.0, true)
	draw_arc(c + Vector2(0.0, r * 0.16), r * 0.24, 0.35, PI - 0.35, 16, ink, maxf(2.0, r * 0.06), true)
