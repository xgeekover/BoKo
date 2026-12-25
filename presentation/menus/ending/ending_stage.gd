class_name EndingStage
extends Control
## 끝 화면의 무대(그림 다듬기 — D-193): 하늘 + 색종이 + 첫 화면과 같은 섬 위에서 기뻐하는 보코(저장된 꾸미기) + 양옆에 떠 있는 섬 배지들(등록된 월드의 그림 —
## 끝낸 섬 = ✓ · 아직인 섬 = 옅게). 섬 수 · 이름을 모른다(R-8) — 등록된 월드만큼 저절로 늘어선다. 글 없음 · 입력 없음(그리기만).
## 자리: 부르는 화면이 set_floor(y)로 카드 위 끝을 알려 주면 그 위 칸에 맞춘다(글이 길어 카드가 높아지면 무대가 줄어든다).
## 3D = SubViewport 하나(own_world_3d · 투명 바탕) — 여는 틀을 늘리지 않게 다음 틀에 만든다. 움직임 줄이기 = 쉬는 자세 · 색종이는 멈춘 조각만 · 배지도 멈춤.
## 고대비 = 흰 바탕(하늘 그라데이션 끔 — UiBuild.sky) · 색종이 조각 없음.

const BUILD_DELAY_FRAMES: int = 2
const BADGE_PX: Dictionary = {true: 84.0, false: 116.0}       # Compact? → 크기
const CHECK_SHARE: float = 0.40
const PIECES: int = 46
const PIECE_COLORS: Array[Color] = [LowPolyPalette.BOKO_BODY, Color("#FFC83D"), Color("#4FA8FF"), Color("#3DDC84"), Color("#7448E0"), Color("#FF6FA8")]
const CHEER_EVERY_SEC: float = 3.4
const CAM_PITCH_DEG: float = 11.0
const CAM_FOV: float = 24.0
const SEEN_LOW: float = -0.75                                 # 이 높이부터 위만 보인다(아래 뿌리는 카드 뒤)
const SEEN_HIGH: float = 3.15                                 # 뛰는 머리까지
const SEEN_WIDE: float = 6.7

var _services: AppServices = null
var _reduce: bool = false
var _compact: bool = false
var _floor: float = 360.0
var _box: SubViewportContainer = null
var _camera: Camera3D = null
var _boko: MenuBoko = null
var _badges: Array[Control] = []
var _homes: PackedVector2Array = PackedVector2Array()
var _poppers: Array[CPUParticles2D] = []
var _wait: int = BUILD_DELAY_FRAMES
var _time: float = 0.0
var _next_cheer: float = 0.0


static func make(services: AppServices, reduce: bool, compact: bool) -> EndingStage:
	var s := EndingStage.new()
	s.name = "Stage"
	s._services = services
	s._reduce = reduce
	s._compact = compact
	UiBuild.full_rect(s)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.add_child(UiBuild.sky())
	var pieces := Control.new()
	pieces.name = "Confetti"
	UiBuild.full_rect(pieces)
	pieces.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pieces.draw.connect(s._draw_pieces.bind(pieces))
	s.add_child(pieces)
	s._make_badges()
	return s


## 카드 위 끝(이 화면 좌표 y) — 그 위 칸에 무대를 맞춘다
func set_floor(y: float) -> void:
	if is_equal_approx(y, _floor):
		return
	_floor = y
	_place()


func get_boko() -> MenuBoko:
	return _boko


func _ready() -> void:
	resized.connect(_place)
	_place()


func _process(delta: float) -> void:
	if _wait > 0:
		_wait -= 1
		if _wait == 0:
			_build_scene()
			if not _reduce:
				_pop_confetti()
		return
	if _reduce:
		return
	_time += delta
	for i: int in range(_badges.size()):
		_badges[i].position.y = _homes[i].y + 7.0 * sin(_time * 1.5 + float(i) * 1.3)
	if _boko != null and _boko.get_rig() != null and _time >= _next_cheer:
		_next_cheer = _time + CHEER_EVERY_SEC
		_boko.get_rig().play_state(&"success")


# ------------------------------------------------------------------------------------------------ 만들기
func _build_scene() -> void:
	_box = SubViewportContainer.new()
	_box.name = "Viewport"
	_box.stretch = true
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.material = SceneLook.clear_backdrop_material()    # 유리 모자가 하늘과 바르게 섞이게
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X                          # 작은 화면 하나 — 가장자리를 다듬어도 싸다
	_box.add_child(vp)
	var sky := LowPolyPalette.new({"sky_top": UiTokens.SKY_TOP, "sky_bottom": UiTokens.SKY_BOTTOM})
	var env := WorldEnvironment.new()
	env.environment = SceneLook.make_environment(sky, Color.TRANSPARENT)
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	vp.add_child(env)
	vp.add_child(SceneLook.make_sun())
	_camera = Camera3D.new()
	_camera.fov = CAM_FOV
	_camera.current = true
	vp.add_child(_camera)
	var material: StandardMaterial3D = LowPolyPalette.make_vertex_material(Color.WHITE)
	for mesh: ArrayMesh in MenuIsland.build(LowPolyPalette.new({"sky_top": UiTokens.SKY_TOP}), material, 0.275 * MenuBackdrop.BOKO_SIZE):
		var part := MeshInstance3D.new()
		part.mesh = mesh
		vp.add_child(part)
	_boko = MenuBoko.make(_services, MenuBackdrop.BOKO_SIZE)
	_boko.show_shadow(false)
	vp.add_child(_boko)
	add_child(_box)
	move_child(_box, 2)                                     # 하늘 · 색종이 앞, 배지 뒤
	_place()


## 등록된 월드마다 배지 하나: 둥근 섬 그림 + 끝냈으면 ✓
func _make_badges() -> void:
	if _services == null or _services.worlds == null:
		return
	var view: ProgressView = _services.save.get_progress_view() if _services.save != null else ProgressView.new()
	var px: float = float(BADGE_PX[_compact])
	for w: RegisteredWorld in _services.worlds.list_worlds():
		var badge := Control.new()
		badge.name = "Badge%d" % (_badges.size() + 1)
		badge.size = Vector2(px, px)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pic: Texture2D = UiBuild.world_icon(_services, w.module_id, px)
		_picture(badge, pic if pic != null else load(UiBuild.UI_ICON_DIR + "island.svg") as Texture2D, Rect2(0.0, 0.0, px, px))
		if view.is_world_completed(w.module_id):
			var c: float = px * CHECK_SHARE
			_picture(badge, load(UiBuild.UI_ICON_DIR + "check.svg") as Texture2D, Rect2(px - c * 0.85, px - c * 0.85, c, c))
		else:
			badge.modulate = Color(1.0, 1.0, 1.0, 0.45)
		add_child(badge)
		_badges.append(badge)
		_homes.append(Vector2.ZERO)


static func _picture(parent: Control, tex: Texture2D, at: Rect2) -> void:
	var t := TextureRect.new()
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.position = at.position
	t.size = at.size
	parent.add_child(t)


# ------------------------------------------------------------------------------------------------ 자리
## 3D 칸 = 가운데(폭은 높이에 맞춤), 배지 = 양옆에 번갈아(가운데에 가까운 것부터, 엇갈린 높이)
func _place() -> void:
	if size.x <= 1.0:
		return
	var h: float = maxf(120.0, _floor + float(UiTokens.GAP_L))
	var w: float = minf(size.x, h * SEEN_WIDE / (SEEN_HIGH - SEEN_LOW) * 1.06)
	if _box != null:
		_box.position = Vector2((size.x - w) * 0.5, 0.0)
		_box.size = Vector2(w, h)
		var look := Basis(Vector3.RIGHT, deg_to_rad(-CAM_PITCH_DEG))
		var dist: float = (SEEN_HIGH - SEEN_LOW) * 0.5 / tan(deg_to_rad(CAM_FOV) * 0.5)
		_camera.transform = Transform3D(look, look * Vector3(0.0, 0.0, dist) + Vector3(0.0, (SEEN_HIGH + SEEN_LOW) * 0.5, 0.0))
	var px: float = float(BADGE_PX[_compact])
	for i: int in range(_badges.size()):
		var side: float = -1.0 if i % 2 == 0 else 1.0
		var j: int = i / 2
		var x: float = size.x * 0.5 + side * (w * 0.40 + px * (0.72 + 1.22 * float(j)))
		var y: float = h * (0.50 if j % 2 == 0 else 0.24)
		_homes[i] = Vector2(clampf(x, px * 0.6, size.x - px * 0.6), maxf(y, px * 0.6)) - Vector2(px, px) * 0.5
		_badges[i].position = _homes[i]
	queue_redraw()
	(get_node(^"Confetti") as Control).queue_redraw()


# ------------------------------------------------------------------------------------------------ 색종이
## 멈춘 색종이 조각(하늘 칸에 흩뿌림 — 자리는 정해져 있다)
func _draw_pieces(on: Control) -> void:
	if BlockView.is_high_contrast(self):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 60
	for k: int in range(PIECES):
		var at := Vector2((float(k) + rng.randf()) / float(PIECES) * size.x, rng.randf_range(0.03, 0.92) * maxf(_floor, 160.0))
		var big: float = rng.randf_range(7.0, 13.0)
		on.draw_set_transform(at, rng.randf() * TAU)
		var c := Color(PIECE_COLORS[k % PIECE_COLORS.size()], 0.85)
		if k % 3 == 0:
			on.draw_circle(Vector2.ZERO, big * 0.42, c)
		else:
			on.draw_rect(Rect2(-big * 0.5, -big * 0.28, big, big * 0.56), c)
	on.draw_set_transform(Vector2.ZERO)


## 열릴 때 한 번: 카드 양 끝에서 터지는 색종이(CONFETTI_SEC 안에 끝남 — UX-R20 움직임 줄이기면 부르지 않는다)
func _pop_confetti() -> void:
	for side: float in [-1.0, 1.0]:
		var p := CPUParticles2D.new()
		p.name = "PopperLeft" if side < 0.0 else "PopperRight"
		p.position = Vector2(size.x * (0.5 + side * 0.36), _floor + 20.0)
		p.one_shot = true
		p.amount = 44
		p.lifetime = UiTokens.CONFETTI_SEC - 0.3
		p.explosiveness = 0.92
		p.direction = Vector2(-side * 0.45, -1.0)
		p.spread = 26.0
		p.initial_velocity_min = 420.0
		p.initial_velocity_max = 760.0
		p.gravity = Vector2(0.0, 620.0)
		p.angular_velocity_min = -260.0
		p.angular_velocity_max = 260.0
		p.scale_amount_min = 7.0
		p.scale_amount_max = 12.0
		var ramp := Gradient.new()
		ramp.set_color(0, PIECE_COLORS[0])
		ramp.set_color(1, PIECE_COLORS[PIECE_COLORS.size() - 1])
		for k: int in range(1, PIECE_COLORS.size() - 1):
			ramp.add_point(float(k) / float(PIECE_COLORS.size() - 1), PIECE_COLORS[k])
		p.color_initial_ramp = ramp
		add_child(p)
		p.emitting = true
		_poppers.append(p)
