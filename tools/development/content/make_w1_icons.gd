extends SceneTree
## W1 모험섬 2D 그림 4장(자체 제작 — P4-C, PHASE4_STEP2_BRIEF §4.1): 썸네일 512×288 · 월드 아이콘 256×256 · 업적 아이콘 128×128 ·
## 꾸미기 아이콘(잎사귀 모자) 128×128. 외부 그림·글꼴 없이 단순 도형(원·타원·사다리꼴·별)을 화소로 칠한다 — 같은 입력이면 같은 바이트
## (난수 없음). 색은 world.json `theme.palette`(adventure_island.md §1.1)와 보조색, 잎사귀 모자 #5FBF4A(world.json `cosmetics`).
## 글자를 그리지 않는다(언어 무관 · i18n 대상 아님).
##
## 실행: godot --headless --path . --script res://tools/development/content/make_w1_icons.gd -- [--out <폴더>]
##   --out 기본 res://modules/adventure_island/assets/ui/ · 끝에 `W1_ICONS RESULT: PASS|FAIL files=<n>` → quit(0 | 1).
## 그린 뒤 `godot --headless --path . --import`로 옆 `.import`(무손실 compress/mode=0 — asset_check TX-2·TX-3)를 만든다.

const DEFAULT_OUT: String = "res://modules/adventure_island/assets/ui/"
const SKY_TOP := Color("#5EC8FF")
const SKY_BOTTOM := Color("#DFF6FF")
const TILE_TOP := Color("#7CCB5B")
const TILE_SIDE := Color("#B5835A")
const ACCENT := Color("#FFC93C")
const CLOUD := Color("#F4F7FB")
const WATER := Color("#3FB7E8")
const ROCK := Color("#A9A39B")
const WOOD := Color("#C98B4E")
const LEAF := Color("#5FBF4A")
const LEAF_DARK := Color("#3F8F32")
const GOLD_DARK := Color("#D99A1E")
const BOKO := Color("#FFFFFF")
const BOKO_EYE := Color("#2B3440")
const CLEAR := Color(0, 0, 0, 0)


func _init() -> void:
	var out: String = DEFAULT_OUT
	var argv: PackedStringArray = OS.get_cmdline_user_args()
	var i: int = argv.find("--out")
	if i >= 0 and i + 1 < argv.size():
		out = argv[i + 1]
	if not out.ends_with("/"):
		out += "/"
	DirAccess.make_dir_recursive_absolute(out)
	var jobs: Dictionary = {"thumbnail.png": _thumbnail(), "world_icon.png": _world_icon(),
			"ach_world_complete.png": _achievement(), "cos_hat_leaf.png": _leaf_hat()}
	var ok: int = 0
	for name: String in jobs.keys():
		var img: Image = jobs[name]
		if img.save_png(out + name) == OK:
			ok += 1
		else:
			print("W1_ICONS_ERROR cannot save %s" % name)
	print("W1_ICONS RESULT: %s files=%d" % ["PASS" if ok == jobs.size() else "FAIL", ok])
	quit(0 if ok == jobs.size() else 1)


# ---------------------------------------------------------------------------------------------- 그림
func _thumbnail() -> Image:
	var img := Image.create_empty(512, 288, false, Image.FORMAT_RGBA8)
	_vgradient(img, SKY_TOP, SKY_BOTTOM)
	_island(img, Vector2(256, 168), 150.0, 46.0, 40.0)
	_cloud(img, Vector2(70, 250), 1.6)
	_cloud(img, Vector2(450, 252), 1.9)
	_cloud(img, Vector2(110, 70), 1.0)
	_cloud(img, Vector2(400, 60), 1.2)
	# 언덕 · 연못 · 바위 기둥 · 깃발 · 보코
	_ellipse(img, Vector2(196, 150), Vector2(46, 22), TILE_TOP.darkened(0.12))
	_ellipse(img, Vector2(310, 172), Vector2(30, 9), WATER)
	_rect(img, Rect2(356, 120, 16, 44), ROCK)
	_flag(img, Vector2(332, 160), 54.0)
	_boko(img, Vector2(240, 150), 22.0)
	return img


func _world_icon() -> Image:
	var img := Image.create_empty(256, 256, false, Image.FORMAT_RGBA8)
	img.fill(CLEAR)
	_disc(img, Vector2(128, 128), 124.0, SKY_BOTTOM)
	_disc_ring(img, Vector2(128, 128), 124.0, 6.0, SKY_TOP)
	_island(img, Vector2(128, 140), 84.0, 28.0, 30.0)
	_flag(img, Vector2(158, 130), 44.0)
	_boko(img, Vector2(108, 122), 18.0)
	_cloud(img, Vector2(70, 210), 0.9)
	_cloud(img, Vector2(186, 212), 1.0)
	return img


func _achievement() -> Image:
	var img := Image.create_empty(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(CLEAR)
	_disc(img, Vector2(64, 64), 60.0, GOLD_DARK)
	_disc(img, Vector2(64, 64), 52.0, ACCENT)
	_island(img, Vector2(64, 74), 34.0, 11.0, 12.0)
	_star(img, Vector2(64, 44), 20.0, 9.0, Color.WHITE)
	return img


func _leaf_hat() -> Image:
	var img := Image.create_empty(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(CLEAR)
	# 납작한 타원 잎 2장 + 앞쪽 줄기(GAME_DESIGN §7.5 잎사귀 모자 / Leaf Cap)
	_rot_ellipse(img, Vector2(46, 70), Vector2(38, 16), deg_to_rad(-20.0), LEAF)
	_rot_ellipse(img, Vector2(82, 70), Vector2(38, 16), deg_to_rad(20.0), LEAF)
	_line(img, Vector2(28, 76), Vector2(62, 66), 2.5, LEAF_DARK)
	_line(img, Vector2(100, 76), Vector2(66, 66), 2.5, LEAF_DARK)
	_line(img, Vector2(64, 66), Vector2(64, 40), 4.0, WOOD)
	_disc(img, Vector2(64, 38), 5.0, LEAF_DARK)
	return img


# ---------------------------------------------------------------------------------------------- 도형
func _island(img: Image, c: Vector2, half_w: float, top_h: float, side_h: float) -> void:
	# 흙 옆면(아래로 좁아지는 사다리꼴) 위에 잔디 윗면(타원)
	for y: int in range(int(c.y), int(c.y + top_h * 0.5 + side_h)):
		var t: float = float(y - c.y) / (top_h * 0.5 + side_h)
		var hw: float = half_w * (1.0 - 0.45 * t)
		_hspan(img, y, c.x - hw, c.x + hw, TILE_SIDE.darkened(0.15 * t))
	_ellipse(img, c, Vector2(half_w, top_h * 0.5), TILE_TOP)


func _boko(img: Image, c: Vector2, r: float) -> void:
	_disc(img, c, r, BOKO)
	_disc(img, c + Vector2(-r * 0.35, -r * 0.1), r * 0.14, BOKO_EYE)
	_disc(img, c + Vector2(r * 0.35, -r * 0.1), r * 0.14, BOKO_EYE)
	_ellipse(img, c + Vector2(0, r * 0.95), Vector2(r * 0.7, r * 0.25), BOKO.darkened(0.12))


func _flag(img: Image, foot: Vector2, h: float) -> void:
	_rect(img, Rect2(foot.x - 1.5, foot.y - h, 3.0, h), WOOD.darkened(0.2))
	for y: int in range(int(foot.y - h), int(foot.y - h * 0.55)):
		var t: float = float(y - (foot.y - h)) / (h * 0.45)
		_hspan(img, y, foot.x + 1.5, foot.x + 1.5 + h * 0.5 * (1.0 - absf(t - 0.5) * 0.6), ACCENT)


func _cloud(img: Image, c: Vector2, s: float) -> void:
	_disc(img, c, 22.0 * s, CLOUD)
	_disc(img, c + Vector2(-24, 6) * s, 16.0 * s, CLOUD)
	_disc(img, c + Vector2(24, 6) * s, 17.0 * s, CLOUD)


func _vgradient(img: Image, top: Color, bottom: Color) -> void:
	for y: int in range(img.get_height()):
		var col: Color = top.lerp(bottom, float(y) / float(img.get_height() - 1))
		for x: int in range(img.get_width()):
			img.set_pixel(x, y, col)


func _hspan(img: Image, y: int, x0: float, x1: float, col: Color) -> void:
	if y < 0 or y >= img.get_height():
		return
	for x: int in range(maxi(0, int(floor(x0))), mini(img.get_width(), int(ceil(x1)))):
		img.set_pixel(x, y, col)


func _rect(img: Image, r: Rect2, col: Color) -> void:
	for y: int in range(int(r.position.y), int(r.end.y)):
		_hspan(img, y, r.position.x, r.end.x, col)


func _disc(img: Image, c: Vector2, r: float, col: Color) -> void:
	_ellipse(img, c, Vector2(r, r), col)


func _disc_ring(img: Image, c: Vector2, r: float, w: float, col: Color) -> void:
	for y: int in range(int(c.y - r), int(c.y + r) + 1):
		for x: int in range(int(c.x - r), int(c.x + r) + 1):
			var d: float = Vector2(x + 0.5, y + 0.5).distance_to(c)
			if d <= r and d >= r - w:
				_put(img, x, y, col)


func _ellipse(img: Image, c: Vector2, rad: Vector2, col: Color) -> void:
	_rot_ellipse(img, c, rad, 0.0, col)


func _rot_ellipse(img: Image, c: Vector2, rad: Vector2, angle: float, col: Color) -> void:
	var m: float = maxf(rad.x, rad.y)
	var ca: float = cos(-angle)
	var sa: float = sin(-angle)
	for y: int in range(int(c.y - m) - 1, int(c.y + m) + 2):
		for x: int in range(int(c.x - m) - 1, int(c.x + m) + 2):
			var p: Vector2 = Vector2(x + 0.5, y + 0.5) - c
			var q := Vector2(p.x * ca - p.y * sa, p.x * sa + p.y * ca)
			if (q.x * q.x) / (rad.x * rad.x) + (q.y * q.y) / (rad.y * rad.y) <= 1.0:
				_put(img, x, y, col)


func _line(img: Image, a: Vector2, b: Vector2, w: float, col: Color) -> void:
	var lo := Vector2(minf(a.x, b.x) - w, minf(a.y, b.y) - w)
	var hi := Vector2(maxf(a.x, b.x) + w, maxf(a.y, b.y) + w)
	for y: int in range(int(lo.y), int(hi.y) + 1):
		for x: int in range(int(lo.x), int(hi.x) + 1):
			var p := Vector2(x + 0.5, y + 0.5)
			if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) <= w * 0.5:
				_put(img, x, y, col)


func _star(img: Image, c: Vector2, r_out: float, r_in: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for k: int in range(10):
		var ang: float = -PI / 2.0 + float(k) * PI / 5.0
		var rr: float = r_out if k % 2 == 0 else r_in
		pts.append(c + Vector2(cos(ang), sin(ang)) * rr)
	for y: int in range(int(c.y - r_out), int(c.y + r_out) + 1):
		for x: int in range(int(c.x - r_out), int(c.x + r_out) + 1):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), pts):
				_put(img, x, y, col)


func _put(img: Image, x: int, y: int, col: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, col)
