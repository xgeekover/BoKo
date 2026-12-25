extends SceneTree
## 월드 2D 그림(P4-C `make_w1_icons.gd` → **P5-T 일반화**: 월드 인수). 모듈의 manifest·world.json이 가리키는 그림을 모두 그린다 —
## 썸네일 512×288(manifest `thumbnail`) · 월드 아이콘 256×256(world `map.icon`) · 업적 아이콘 128×128(`achievements[].icon`) ·
## 꾸미기 아이콘 128×128(`cosmetics[].icon` — 모양은 `visual.key`, 색은 `visual.color`). 외부 그림·글꼴 없이 단순 도형을 화소로
## 칠한다 — 같은 입력이면 같은 바이트(난수 없음). 색 = world.json `theme.palette`(sky_top · sky_bottom · tile_top · tile_side · accent)
## + 생성기 보조색 상수. 글자를 그리지 않는다(언어 무관 · i18n 대상 아님). 장면 무늬 = `--motif`(island · factory · forest · space —
## 월드 상징 소품의 단순 실루엣, GAME_DESIGN §9.8 독자 IP 지시: 둥근 머리·둘레 버섯·돛단 둥근 배). 기본 island.
## 회귀: `--module adventure_island`(기본 island)는 P4 W1 그림 4장과 **바이트가 같다**(옛 make_w1_icons.gd와 같은 그리기).
##
## (0.5.0 — D-197) 출시한 네 섬의 world_icon.png · ach_world_complete.png는 이제 3D 명소를 찍은 그림이다(tests/unit/presentation/procedural/preview/bake_world_icons.gd).
##   이 도구로 다시 그리면 옛 그림으로 덮인다 — 새 섬의 첫 그림과 thumbnail.png에만 쓴다.
## 실행: godot --headless --path . --script res://tools/development/content/make_world_icons.gd -- --module <id> [--root res://modules]
##         [--motif island|factory|forest|space] [--out <폴더>]
##   --out 기본 = 모듈 폴더(그림 경로는 manifest·world.json의 상대 경로 그대로) · 끝에 `WORLD_ICONS RESULT: PASS|FAIL module=<id> files=<n>`
##   → quit(0 | 1). 그린 뒤 `godot --headless --path . --import`로 옆 `.import`(무손실 compress/mode=0 — asset_check TX-2·TX-3)를 만든다.

const CLOUD := Color("#F4F7FB")
const WATER := Color("#3FB7E8")
const ROCK := Color("#A9A39B")
const WOOD := Color("#C98B4E")
const LEAF := Color("#5FBF4A")
const LEAF_DARK := Color("#3F8F32")
const GOLD_DARK := Color("#D99A1E")
const BOKO := Color("#FFFFFF")
const BOKO_EYE := Color("#2B3440")
const METAL := Color("#9AA7B4")
const METAL_DARK := Color("#6B7785")
const MUSHROOM_RED := Color("#E4572E")
const MUSHROOM_STEM := Color("#F3E9D2")
const STAR := Color("#FFF6C8")
const SAIL := Color("#F7F2E8")
const CLEAR := Color(0, 0, 0, 0)
const MOTIFS: Array[String] = ["island", "factory", "forest", "space"]

var SKY_TOP := Color("#5EC8FF")
var SKY_BOTTOM := Color("#DFF6FF")
var TILE_TOP := Color("#7CCB5B")
var TILE_SIDE := Color("#B5835A")
var ACCENT := Color("#FFC93C")
var _motif: String = "island"


func _init() -> void:
	var args: Dictionary = _parse_args(OS.get_cmdline_user_args())
	quit(_main(args))


func _main(args: Dictionary) -> int:
	var module_id: String = String(args.get("module", ""))
	if module_id.is_empty():
		print("WORLD_ICONS_ERROR usage: --module <id> [--root res://modules] [--motif island|factory|forest|space] [--out <dir>]")
		return 1
	var mod_dir: String = "%s/%s/" % [String(args.get("root", "res://modules")).trim_suffix("/"), module_id]
	var out: String = String(args.get("out", mod_dir))
	if not out.ends_with("/"):
		out += "/"
	_motif = String(args.get("motif", "island"))
	if not _motif in MOTIFS:
		print("WORLD_ICONS_ERROR unknown motif %s (one of %s)" % [_motif, ", ".join(MOTIFS)])
		return 1
	var man: Variant = _read_json(mod_dir + "manifest.json")
	if typeof(man) != TYPE_DICTIONARY:
		print("WORLD_ICONS_ERROR cannot read %smanifest.json" % mod_dir)
		return 1
	var world: Variant = _read_json(mod_dir + String((man as Dictionary).get("world_file", "world.json")))
	if typeof(world) != TYPE_DICTIONARY:
		print("WORLD_ICONS_ERROR cannot read world file of %s" % module_id)
		return 1
	var w: Dictionary = world
	var pal: Dictionary = (w.get("theme", {}) as Dictionary).get("palette", {})
	SKY_TOP = Color(String(pal.get("sky_top", "#5EC8FF")))
	SKY_BOTTOM = Color(String(pal.get("sky_bottom", "#DFF6FF")))
	TILE_TOP = Color(String(pal.get("tile_top", "#7CCB5B")))
	TILE_SIDE = Color(String(pal.get("tile_side", "#B5835A")))
	ACCENT = Color(String(pal.get("accent", "#FFC93C")))
	var jobs: Dictionary = {}
	var thumb: String = String((man as Dictionary).get("thumbnail", ""))
	if not thumb.is_empty():
		jobs[thumb] = _thumbnail()
	var icon: String = String((w.get("map", {}) as Dictionary).get("icon", ""))
	if not icon.is_empty():
		jobs[icon] = _world_icon()
	for a: Variant in w.get("achievements", []):
		var ap: String = String((a as Dictionary).get("icon", ""))
		if not ap.is_empty():
			jobs[ap] = _achievement()
	for c: Variant in w.get("cosmetics", []):
		var cd: Dictionary = c
		var cp: String = String(cd.get("icon", ""))
		if cp.is_empty():
			continue
		var vis: Dictionary = cd.get("visual", {}) if typeof(cd.get("visual", {})) == TYPE_DICTIONARY else {}
		jobs[cp] = _cosmetic(String(vis.get("key", "")), Color(String(vis.get("color", "#5FBF4A"))))
	var ok: int = 0
	for rel: String in jobs.keys():
		var path: String = out + rel
		DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		var img: Image = jobs[rel]
		if img.save_png(path) == OK:
			ok += 1
			print("WORLD_ICON %s %dx%d" % [rel, img.get_width(), img.get_height()])
		else:
			print("WORLD_ICONS_ERROR cannot save %s" % path)
	var pass_all: bool = ok == jobs.size() and ok > 0
	print("WORLD_ICONS RESULT: %s module=%s motif=%s files=%d" % ["PASS" if pass_all else "FAIL", module_id, _motif, ok])
	return 0 if pass_all else 1


# ---------------------------------------------------------------------------------------------- 그림
func _thumbnail() -> Image:
	var img := Image.create_empty(512, 288, false, Image.FORMAT_RGBA8)
	_vgradient(img, SKY_TOP, SKY_BOTTOM)
	if _motif == "space":
		_stars(img, 40)
	_island(img, Vector2(256, 168), 150.0, 46.0, 40.0)
	if _motif != "space":
		_cloud(img, Vector2(70, 250), 1.6)
		_cloud(img, Vector2(450, 252), 1.9)
		_cloud(img, Vector2(110, 70), 1.0)
		_cloud(img, Vector2(400, 60), 1.2)
	match _motif:
		"factory":
			_windmill(img, Vector2(176, 150), 64.0)
			_gear(img, Vector2(346, 142), 20.0, ACCENT.darkened(0.2))
			_lamp(img, Vector2(304, 168), 30.0)
			_boko(img, Vector2(244, 152), 22.0)
		"forest":
			_tree(img, Vector2(170, 150), 34.0)
			_tree(img, Vector2(352, 154), 28.0)
			_mushroom(img, Vector2(300, 170), 22.0)
			_firefly(img, Vector2(226, 112))
			_firefly(img, Vector2(392, 104))
			_boko(img, Vector2(250, 152), 22.0)
		"space":
			_planet(img, Vector2(420, 70), 30.0)
			_sail_ship(img, Vector2(326, 168), 50.0)
			_boko(img, Vector2(226, 152), 22.0)
		_:
			# 언덕 · 연못 · 바위 기둥 · 깃발 · 보코(W1 — P4 그림과 같은 바이트)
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
	match _motif:
		"factory":
			_windmill(img, Vector2(160, 128), 46.0)
		"forest":
			_tree(img, Vector2(162, 124), 24.0)
		"space":
			_planet(img, Vector2(176, 70), 20.0)
		_:
			_flag(img, Vector2(158, 130), 44.0)
	_boko(img, Vector2(108, 122), 18.0)
	if _motif == "space":
		_star(img, Vector2(70, 196), 12.0, 5.0, STAR)
		_star(img, Vector2(186, 200), 10.0, 4.0, STAR)
	else:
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


func _cosmetic(key: String, col: Color) -> Image:
	var img := Image.create_empty(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(CLEAR)
	match key:
		"core.mesh.hat_leaf":
			# 납작한 타원 잎 2장 + 앞쪽 줄기(GAME_DESIGN §7.5 잎사귀 모자 / Leaf Cap) — 색은 P4 그림 그대로(world.json color = LEAF)
			_rot_ellipse(img, Vector2(46, 70), Vector2(38, 16), deg_to_rad(-20.0), col)
			_rot_ellipse(img, Vector2(82, 70), Vector2(38, 16), deg_to_rad(20.0), col)
			_line(img, Vector2(28, 76), Vector2(62, 66), 2.5, LEAF_DARK)
			_line(img, Vector2(100, 76), Vector2(66, 66), 2.5, LEAF_DARK)
			_line(img, Vector2(64, 66), Vector2(64, 40), 4.0, WOOD)
			_disc(img, Vector2(64, 38), 5.0, LEAF_DARK)
		"core.mesh.hat_gear":
			# 반구 + 톱니 + 앞 바이저(§9.8 월드 모자)
			_gear(img, Vector2(64, 66), 34.0, col.darkened(0.15))
			_half_disc(img, Vector2(64, 74), 30.0, col)
			_rect(img, Rect2(30, 74, 68, 8), METAL_DARK)
		"core.mesh.hat_mushroom":
			# 반구 갓 + 흰 점 + 앞 짧은 챙
			_half_disc(img, Vector2(64, 78), 42.0, col)
			_disc(img, Vector2(48, 58), 6.0, Color.WHITE)
			_disc(img, Vector2(76, 50), 5.0, Color.WHITE)
			_disc(img, Vector2(86, 68), 4.0, Color.WHITE)
			_rect(img, Rect2(40, 78, 48, 6), MUSHROOM_STEM)
		"core.mesh.hat_bubble":
			# 투명 구(테두리) + 앞 안테나 별
			_disc_ring(img, Vector2(64, 70), 40.0, 5.0, col)
			_ellipse(img, Vector2(50, 54), Vector2(8, 5), Color(1, 1, 1, 0.8))
			_line(img, Vector2(64, 30), Vector2(64, 14), 3.0, METAL_DARK)
			_star(img, Vector2(64, 12), 10.0, 4.0, ACCENT)
		_:
			# 이름 없는 모자 = 둥근 캡 + 챙(색 = visual.color)
			_half_disc(img, Vector2(64, 76), 36.0, col)
			_rect(img, Rect2(28, 76, 72, 7), col.darkened(0.25))
	return img


# ---------------------------------------------------------------------------------------------- 무늬(월드 상징 실루엣)
func _windmill(img: Image, foot: Vector2, h: float) -> void:
	_rect(img, Rect2(foot.x - 4.0, foot.y - h, 8.0, h), METAL)
	var hub := Vector2(foot.x, foot.y - h)
	for k: int in range(4):
		var ang: float = deg_to_rad(20.0 + 90.0 * float(k))
		_line(img, hub, hub + Vector2(cos(ang), sin(ang)) * h * 0.55, 7.0, Color.WHITE)
	_disc(img, hub, 5.0, ACCENT)


func _gear(img: Image, c: Vector2, r: float, col: Color) -> void:
	for k: int in range(8):
		var ang: float = float(k) * PI / 4.0
		_disc(img, c + Vector2(cos(ang), sin(ang)) * r, r * 0.24, col)
	_disc(img, c, r, col)
	_disc(img, c, r * 0.35, col.darkened(0.3))


func _lamp(img: Image, foot: Vector2, h: float) -> void:
	_rect(img, Rect2(foot.x - 2.0, foot.y - h, 4.0, h), METAL_DARK)
	_disc(img, Vector2(foot.x, foot.y - h), 7.0, ACCENT)


func _tree(img: Image, foot: Vector2, r: float) -> void:
	_rect(img, Rect2(foot.x - 4.0, foot.y - r * 1.2, 8.0, r * 1.2), WOOD)
	_disc(img, Vector2(foot.x, foot.y - r * 1.5), r, LEAF_DARK)
	_disc(img, Vector2(foot.x - r * 0.3, foot.y - r * 1.7), r * 0.6, LEAF)


func _mushroom(img: Image, foot: Vector2, r: float) -> void:
	_rect(img, Rect2(foot.x - r * 0.25, foot.y - r * 0.9, r * 0.5, r * 0.9), MUSHROOM_STEM)
	_half_disc(img, Vector2(foot.x, foot.y - r * 0.8), r, MUSHROOM_RED)
	_disc(img, Vector2(foot.x - r * 0.35, foot.y - r * 1.25), r * 0.14, Color.WHITE)
	_disc(img, Vector2(foot.x + r * 0.3, foot.y - r * 1.4), r * 0.12, Color.WHITE)


func _firefly(img: Image, c: Vector2) -> void:
	_disc(img, c, 5.0, ACCENT.lightened(0.3))
	_disc(img, c, 2.5, Color.WHITE)


func _planet(img: Image, c: Vector2, r: float) -> void:
	_rot_ellipse(img, c, Vector2(r * 1.7, r * 0.35), deg_to_rad(-15.0), ACCENT)
	_disc(img, c, r, TILE_SIDE.lightened(0.2))
	_disc(img, c + Vector2(-r * 0.3, -r * 0.3), r * 0.3, TILE_SIDE.lightened(0.45))


func _sail_ship(img: Image, foot: Vector2, h: float) -> void:
	# 돛단 둥근 배(로켓 아님 — §9.8 독자 IP): 둥근 배 몸 + 돛대 + 삼각 돛
	_half_disc_down(img, foot, h * 0.5, WOOD)
	_rect(img, Rect2(foot.x - 1.5, foot.y - h, 3.0, h), WOOD.darkened(0.3))
	var pts := PackedVector2Array([Vector2(foot.x + 2.0, foot.y - h), Vector2(foot.x + 2.0, foot.y - 6.0), Vector2(foot.x + h * 0.55, foot.y - 6.0)])
	_poly(img, pts, SAIL)


func _stars(img: Image, n: int) -> void:
	# 결정적 자리(난수 없음 — 정수 해시)
	for k: int in range(n):
		var hx: int = (k * 2654435761 + 12345) % 1000003
		var hy: int = (k * 40503 * 7 + 98765) % 999983
		var x: float = float(hx % img.get_width())
		var y: float = float(hy % int(float(img.get_height()) * 0.55))
		_disc(img, Vector2(x, y), 1.5 + float(k % 3) * 0.6, STAR)


# ---------------------------------------------------------------------------------------------- 도형(P4 make_w1_icons.gd 그대로)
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


func _half_disc(img: Image, c: Vector2, r: float, col: Color) -> void:
	for y: int in range(int(c.y - r), int(c.y) + 1):
		for x: int in range(int(c.x - r), int(c.x + r) + 1):
			if Vector2(x + 0.5, y + 0.5).distance_to(c) <= r:
				_put(img, x, y, col)


func _half_disc_down(img: Image, c: Vector2, r: float, col: Color) -> void:
	for y: int in range(int(c.y), int(c.y + r) + 1):
		for x: int in range(int(c.x - r * 1.6), int(c.x + r * 1.6) + 1):
			var p := Vector2((x + 0.5 - c.x) / 1.6, y + 0.5 - c.y)
			if p.length() <= r:
				_put(img, x, y, col)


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


func _poly(img: Image, pts: PackedVector2Array, col: Color) -> void:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p: Vector2 in pts:
		lo = Vector2(minf(lo.x, p.x), minf(lo.y, p.y))
		hi = Vector2(maxf(hi.x, p.x), maxf(hi.y, p.y))
	for y: int in range(int(lo.y), int(hi.y) + 1):
		for x: int in range(int(lo.x), int(hi.x) + 1):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), pts):
				_put(img, x, y, col)


func _put(img: Image, x: int, y: int, col: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, col)


func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK:
		return null
	return j.data


func _parse_args(argv: PackedStringArray) -> Dictionary:
	var out: Dictionary = {}
	var i: int = 0
	while i < argv.size():
		var a: String = argv[i]
		if a.begins_with("--") and i + 1 < argv.size():
			out[a.substr(2)] = argv[i + 1]
			i += 2
		else:
			i += 1
	return out
