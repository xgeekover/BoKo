extends SceneTree
## 앱 아이콘 만들기(P8-X — ADR-0027 결정 9, D-166 결정 10). 게임 안 보코 모습에서 그린다: 몸·얼굴판·눈·볼·입 = BokoParts의 치수와 곡면 함수,
## 색 = LowPolyPalette.BOKO_*, 모자 = LowPolyCosmetics.hat_explorer와 같은 치수, 바탕 = W1 하늘색(LowPolyPalette.DEFAULT_THEME).
## 외부 그림 · 글꼴 · 엔진 그림을 쓰지 않는다. 창 · GPU 없이(headless) CPU로 삼각형을 칠하므로 같은 엔진 판에서 다시 만들면 같은 바이트다(난수 없음).
## 게임 메시는 로우폴리(면 셰이딩)라 큰 아이콘에서 각이 보인다 → 같은 치수를 촘촘한 격자로 다시 만든다(치수가 게임과 어긋나면 FAIL — _check_against_game).
## 작은 크기(≤ 32 px)는 앞을 보는 얼굴만 크게 그리고 눈 · 입을 화소 격자에 맞춘다(SMALL 표).
##
## 실행: godot --headless --path . --script res://tools/release/icon/make_app_icon.gd -- [--out <폴더>] [--check]
##   만드는 것(기본 이 폴더): boko.ico(Windows 16~256) · boko.icns(macOS 16~1024) · boko_icon_1024.png(원본) · preview/*.png(사람이 보는 크기별 그림)
##   --check = 저장소에 있는 파일과 다시 만든 바이트를 견준다(파일을 쓰지 않음). 끝 줄 `APP_ICON RESULT: PASS|FAIL files=<n>` → quit(0 | 1).
##   + 게임 안에서 쓰는 두 장(Core 0.3.5 — Queen D-176, --out과 상관없이 GAME_DIR): boko_icon.png(창 아이콘 — project.godot config/icon) ·
##     boko_wave.png(바탕을 뺀 보코 — 엔진 부팅 그림과 부팅 스플래시). 이 둘은 assets/라 내보내기에 들어간다(대장 assets/THIRD_PARTY.md 자체 제작)
## 이 폴더는 .gdignore — 엔진이 가져오지 않고 .uid도 생기지 않으며 내보내기에 들어가지 않는다. 쓰는 곳 = export_presets.cfg application/icon 두 줄.

const DIR: String = "res://tools/release/icon"
const GAME_DIR: String = "res://assets/ui/brand"
const WAVE_SIZE: int = 512
const ICO_SIZES: Array[int] = [16, 24, 32, 48, 64, 128, 256]
## icns 칸 = [네 글자 형식, 화소 크기]. ic04 · ic05는 ARGB 압축 꼴, 나머지는 PNG(iconutil이 만드는 꼴과 같다).
const ICNS_ENTRIES: Array = [["ic04", 16], ["ic05", 32], ["ic11", 32], ["ic12", 64], ["ic07", 128], ["ic13", 256], ["ic08", 256],
		["ic14", 512], ["ic09", 512], ["ic10", 1024]]
const PREVIEW_SIZES: Array[int] = [16, 32, 256]
## 큰 모습(48 px부터) — 비스듬히 선 보코 + 흔드는 손. 똑바로 앞에서 보면 모자가 병뚜껑처럼 보여서 챙이 옆으로 나오게 돌린다.
## 등의 주머니 · 꼬리 깃발은 앞에서 거의 안 보이고(깃발 대만 연필처럼 보임) 아이콘을 어지럽혀 뺀다.
## yaw · pitch(도) · scale(타일 폭 = 1일 때 1 m 길이) · center(타일 안에서 몸 가운데 자리 0~1) · 눈 · 입 · 볼 배율
const LARGE: Dictionary = {"yaw": 17.0, "pitch": 13.0, "scale": 1.04, "center": Vector2(0.497, 0.59), "eye": 1.2, "mouth": 1.25, "line": 1.3, "cheek": 1.1}
const MEDIUM: Dictionary = {"yaw": 14.0, "pitch": 12.0, "scale": 1.08, "center": Vector2(0.497, 0.59), "eye": 1.32, "mouth": 1.35, "line": 1.8, "cheek": 1.1}
## 작은 모습(≤ 32 px) — 앞을 보는 얼굴만 크게, 눈 · 입을 화소 격자에 맞춘다(글꼴 힌팅처럼). 단위 = 그 크기의 화소.
## ppm(1 m = 몇 화소) · center(몸 가운데 x, y) · eyes[x0, y0, 폭, 높이](eye_e = 모서리 — 2 타원 ~ 20 네모) · mouth(꼭짓점, 굵기) · cheeks[가운데, 반지름] · glints[x0, y0, 폭]
const SMALL: Dictionary = {
	16: {"ppm": 22.7, "center": Vector2(8, 9.6), "eyes": [Rect2(5, 7, 2, 3), Rect2(9, 7, 2, 3)], "eye_e": 20.0,
		"mouth": [Vector2(5.5, 11.3), Vector2(6.6, 12.4), Vector2(9.4, 12.4), Vector2(10.5, 11.3)], "line": 1.0, "cheeks": [], "glints": []},
	24: {"ppm": 33.5, "center": Vector2(12, 14.2), "eyes": [Rect2(7, 10, 3, 5), Rect2(14, 10, 3, 5)], "eye_e": 4.0,
		"mouth": [Vector2(9.0, 16.4), Vector2(10.5, 17.6), Vector2(13.5, 17.6), Vector2(15.0, 16.4)], "line": 1.1,
		"cheeks": [Vector3(6.2, 16.5, 1.3), Vector3(17.8, 16.5, 1.3)], "glints": [Rect2(7, 10, 1.5, 1.5), Rect2(14, 10, 1.5, 1.5)]},
	32: {"ppm": 43.0, "center": Vector2(16, 18.8), "eyes": [Rect2(10, 14, 4, 6), Rect2(18, 14, 4, 6)], "eye_e": 3.0,
		"mouth": [Vector2(12.6, 21.6), Vector2(14.2, 23.2), Vector2(17.8, 23.2), Vector2(19.4, 21.6)], "line": 1.4,
		"cheeks": [Vector3(9.0, 21.8, 1.7), Vector3(23.0, 21.8, 1.7)], "glints": [Rect2(10.6, 14.8, 2, 2), Rect2(18.6, 14.8, 2, 2)]},
}
const SMALL_PITCH_DEG: float = 9.0
const LIGHT: Vector3 = Vector3(0.42, 0.74, -0.62)
const HIRES: int = 4096                          # 큰 크기(64~1024)는 한 번 그려 절반씩 줄인다
const SKY_FADE: float = 0.75                     # 아래로 갈수록 밝은 하늘색(1 = sky_bottom까지)
const WAVE_DEG: float = 152.0                    # 흔드는 팔(오른손) 각도 — 0 = 아래로
const HAT_RADII: Vector2 = Vector2(0.2, 0.19)    # LowPolyCosmetics.hat_explorer와 같은 값(어긋나면 _check_against_game이 FAIL)
const HAT_HEIGHT: float = 0.1
const BRIM: Vector3 = Vector3(0.34, 0.03, 0.14)
const BRIM_BACK_Z: float = -0.17

enum Surface { FLAT, BODY, UNLIT }

var _w: int = 0
var _view: Basis
var _scale: float = 1.0
var _origin: Vector2
var _depth: PackedFloat32Array
var _pixels: PackedInt32Array


func _init() -> void:
	quit(_main(OS.get_cmdline_user_args()))


func _main(args: PackedStringArray) -> int:
	var check: bool = args.has("--check")
	var out: String = DIR
	var at: int = args.find("--out")
	if at >= 0 and at + 1 < args.size():
		out = args[at + 1]
	if not _check_against_game():
		print("APP_ICON RESULT: FAIL files=0")
		return 1
	var files: Dictionary[String, PackedByteArray] = _build_files()
	var ok: int = 0
	for rel: String in files.keys():
		var target: String = rel if rel.begins_with("res://") else out.path_join(rel)
		var bytes: PackedByteArray = files[rel]
		if check:
			var same: bool = FileAccess.get_file_as_bytes(target) == bytes
			print("APP_ICON %s %s bytes=%d" % ["SAME" if same else "DIFFERENT", rel, bytes.size()])
			ok += 1 if same else 0
			continue
		DirAccess.make_dir_recursive_absolute(target.get_base_dir())
		var f: FileAccess = FileAccess.open(target, FileAccess.WRITE)
		if f == null:
			print("APP_ICON_ERROR cannot write %s" % rel)
			continue
		f.store_buffer(bytes)
		f.close()
		print("APP_ICON WROTE %s bytes=%d" % [rel, bytes.size()])
		ok += 1
	var pass_all: bool = ok == files.size()
	print("APP_ICON RESULT: %s files=%d" % ["PASS" if pass_all else "FAIL", ok])
	return 0 if pass_all else 1


## 촘촘하게 다시 만든 부품이 게임 메시와 같은 자리 · 크기인지(게임 보코가 바뀌면 아이콘을 다시 보게 한다). 게임 모자는 팔각기둥이라 둥근 모자보다 2.2 cm 안쪽이다 → 2.5 cm까지 허용.
func _check_against_game() -> bool:
	var ok: bool = true
	var pairs: Dictionary[String, Array] = {
		"body": [_bounds(_body()), _bounds(BokoParts.body())],
		"plate": [_bounds(_plate()), _bounds(BokoParts.face())],
		"hat": [_bounds(_hat()), _bounds(LowPolyCosmetics.hat_explorer())],
	}
	for part: String in pairs.keys():
		var mine: AABB = pairs[part][0]
		var game: AABB = pairs[part][1]
		if mine.position.distance_to(game.position) > 0.025 or mine.end.distance_to(game.end) > 0.025:
			print("APP_ICON_ERROR %s differs from the game model: icon %s game %s" % [part, mine, game])
			ok = false
	return ok


func _bounds(b: LowPolyMeshBuilder) -> AABB:
	var box := AABB(b._positions[0], Vector3.ZERO)
	for p: Vector3 in b._positions:
		box = box.expand(p)
	return box


# ---------------------------------------------------------------------------------------------- 파일

func _build_files() -> Dictionary[String, PackedByteArray]:
	var win: Dictionary[int, Image] = _render_set([16, 24, 32, 48, 64, 128, 256], false)
	var mac: Dictionary[int, Image] = _render_set([16, 32, 64, 128, 256, 512, 1024], true)
	var files: Dictionary[String, PackedByteArray] = {}
	files["boko.ico"] = _ico(win)
	files["boko.icns"] = _icns(mac)
	files["boko_icon_1024.png"] = mac[1024].save_png_to_buffer()
	for s: int in PREVIEW_SIZES:
		files["preview/windows_%d.png" % s] = win[s].save_png_to_buffer()
		files["preview/macos_%d.png" % s] = mac[s].save_png_to_buffer()
	files[GAME_DIR.path_join("boko_icon.png")] = win[256].save_png_to_buffer()
	files[GAME_DIR.path_join("boko_wave.png")] = _render_wave().save_png_to_buffer()
	return files


## 바탕을 뺀 보코(그린 자리만 불투명). 가장자리에는 하늘색이 조금 섞인다 — 같은 하늘색 위에만 놓으므로 테두리가 보이지 않는다.
func _render_wave() -> Image:
	var img: Image = _render(HIRES, HIRES, 1.0)
	var data: PackedByteArray = img.get_data()
	for i: int in range(_depth.size()):
		if _depth[i] <= -999.0:
			data[i * 4 + 3] = 0
	img = Image.create_from_data(HIRES, HIRES, false, Image.FORMAT_RGBA8, data)
	while img.get_width() > WAVE_SIZE:
		img.shrink_x2()
	return img


## 크기 → 그림. 64 px 이상은 같은 모습이라 HIRES 한 장을 절반씩 줄이고, 48 px 이하는 크기마다 따로 그린다.
func _render_set(sizes: Array[int], mac: bool) -> Dictionary[int, Image]:
	var out: Dictionary[int, Image] = {}
	var big: Image = _render(HIRES, HIRES, _tile_scale(HIRES, mac))
	for s: int in sizes:
		var img: Image = big.duplicate() as Image if s >= 64 else _render(s * 32, s, _tile_scale(s, mac))
		while img.get_width() > s:
			img.shrink_x2()
		out[s] = _cut_tile(img, _tile_scale(s, mac), mac)
	return out


## 타일(둥근 네모)이 그림에서 차지하는 비율. macOS = 애플 아이콘 격자(1024 안 824), 작은 크기는 화소가 모자라 조금 키운다. Windows = 꽉 채운다.
func _tile_scale(size: int, mac: bool) -> float:
	if not mac:
		return 1.0
	if size <= 16:
		return 14.0 / 16.0
	if size <= 32:
		return 28.0 / 32.0
	return 824.0 / 1024.0


## 둥근 네모 밖을 투명하게(가장자리 = 거리 함수로 부드럽게)
func _cut_tile(img: Image, tile: float, mac: bool) -> Image:
	img.convert(Image.FORMAT_RGBA8)
	var s: int = img.get_width()
	var half: float = s * tile * 0.5
	var radius: float = half * 2.0 * (0.225 if mac else 0.2)
	for y: int in range(s):
		for x: int in range(s):
			var q := Vector2(absf(x + 0.5 - s * 0.5), absf(y + 0.5 - s * 0.5)) - Vector2(half - radius, half - radius)
			var d: float = Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - radius
			var a: float = clampf(0.5 - d, 0.0, 1.0)
			if a < 1.0:
				var c: Color = img.get_pixel(x, y)
				c.a = a
				img.set_pixel(x, y, c if a > 0.0 else Color(0, 0, 0, 0))
	return img


## ICO: 256 = PNG, 나머지 = 32비트 BMP + 마스크(옛 프로그램도 읽는 표준 꼴)
func _ico(images: Dictionary[int, Image]) -> PackedByteArray:
	var blobs: Array[PackedByteArray] = []
	for s: int in ICO_SIZES:
		blobs.append(images[s].save_png_to_buffer() if s >= 256 else _bmp(images[s]))
	var out := StreamPeerBuffer.new()
	out.put_u16(0)
	out.put_u16(1)
	out.put_u16(ICO_SIZES.size())
	var offset: int = 6 + 16 * ICO_SIZES.size()
	for i: int in range(ICO_SIZES.size()):
		var side: int = ICO_SIZES[i] % 256             # 256은 0으로 적는다
		out.put_u8(side)
		out.put_u8(side)
		out.put_u16(0)
		out.put_u16(1)
		out.put_u16(32)
		out.put_u32(blobs[i].size())
		out.put_u32(offset)
		offset += blobs[i].size()
	for b: PackedByteArray in blobs:
		out.put_data(b)
	return out.data_array


func _bmp(img: Image) -> PackedByteArray:
	var s: int = img.get_width()
	var row: int = int(ceilf(s / 32.0)) * 4
	var out := StreamPeerBuffer.new()
	out.put_u32(40)
	out.put_32(s)
	out.put_32(s * 2)                                 # 색 + 마스크 높이
	out.put_u16(1)
	out.put_u16(32)
	out.put_u32(0)
	out.put_u32(s * s * 4 + row * s)
	for i: int in range(4):
		out.put_u32(0)
	for y: int in range(s - 1, -1, -1):
		for x: int in range(s):
			var c: Color = img.get_pixel(x, y)
			out.put_u8(c.b8)
			out.put_u8(c.g8)
			out.put_u8(c.r8)
			out.put_u8(c.a8)
	for y: int in range(s - 1, -1, -1):
		var bits := PackedByteArray()
		bits.resize(row)
		for x: int in range(s):
			if img.get_pixel(x, y).a8 == 0:
				bits[x >> 3] |= 0x80 >> (x & 7)
		out.put_data(bits)
	return out.data_array


func _icns(images: Dictionary[int, Image]) -> PackedByteArray:
	var body := PackedByteArray()
	for e: Array in ICNS_ENTRIES:
		var kind: String = e[0]
		var img: Image = images[int(e[1])]
		var data: PackedByteArray = _argb(img) if kind in ["ic04", "ic05"] else img.save_png_to_buffer()
		body.append_array(kind.to_ascii_buffer())
		body.append_array(_be32(data.size() + 8))
		body.append_array(data)
	var out: PackedByteArray = "icns".to_ascii_buffer()
	out.append_array(_be32(body.size() + 8))
	out.append_array(body)
	return out


func _be32(v: int) -> PackedByteArray:
	return PackedByteArray([(v >> 24) & 255, (v >> 16) & 255, (v >> 8) & 255, v & 255])


## icns 작은 칸: 'ARGB' + 채널(A · R · G · B)마다 압축(0~127 = 그대로 n+1개, 128~255 = 다음 한 바이트를 n−125번)
func _argb(img: Image) -> PackedByteArray:
	var out: PackedByteArray = "ARGB".to_ascii_buffer()
	var raw: PackedByteArray = img.get_data()          # RGBA8
	for ch: int in [3, 0, 1, 2]:
		var v := PackedByteArray()
		for i: int in range(ch, raw.size(), 4):
			v.append(raw[i])
		var i: int = 0
		while i < v.size():
			var run: int = 1
			while i + run < v.size() and run < 130 and v[i + run] == v[i]:
				run += 1
			if run >= 3:
				out.append(run + 125)
				out.append(v[i])
				i += run
				continue
			var start: int = i
			while i < v.size() and i - start < 128:
				if i + 2 < v.size() and v[i] == v[i + 1] and v[i] == v[i + 2]:
					break
				i += 1
			out.append(i - start - 1)
			out.append_array(v.slice(start, i))
	return out


# ---------------------------------------------------------------------------------------------- 보코 부품(게임 치수 · 촘촘한 격자)

func _body() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_BODY
	b.add_rounded_box(BokoParts.BODY_SIZE, Vector3(0.0, BokoParts.BODY_SIZE.y * 0.5, 0.0), BokoParts.BODY_ROUNDNESS, 128, 64)
	return b


## 얼굴판 — BokoParts.face와 같은 크기 · 곡면(plate_front_z), 모서리 호만 촘촘하게
func _plate() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_FACE
	var outline := PackedVector2Array()
	var corner: float = 0.12
	var hx: float = 0.44 * 0.5 - corner
	var hy: float = 0.32 * 0.5 - corner
	var centers: Array[Vector2] = [Vector2(hx, hy), Vector2(-hx, hy), Vector2(-hx, -hy), Vector2(hx, -hy)]
	for k: int in range(4):
		for s: int in range(17):
			var a: float = PI * 0.5 * (k + s / 16.0)
			outline.append(centers[k] + Vector2(cos(a), sin(a)) * corner)
	var rings: int = 14
	var n: int = outline.size()
	for r: int in range(rings):
		for i: int in range(n):
			var j: int = (i + 1) % n
			var q: Array = []
			for p: Vector2 in [outline[i] * (float(r) / rings), outline[i] * (float(r + 1) / rings), outline[j] * (float(r + 1) / rings),
					outline[j] * (float(r) / rings)]:
				q.append(Vector3(p.x, p.y + BokoParts.FACE_CENTER_Y, BokoParts.plate_front_z(p.x, p.y + BokoParts.FACE_CENTER_Y)))
			b.add_quad_facing(q, Vector3.FORWARD)
	for i: int in range(n):                            # 옆면(두께)
		var j: int = (i + 1) % n
		var side: Array = []
		for k: int in range(4):
			var p: Vector2 = outline[[i, j, j, i][k]] + Vector2(0.0, BokoParts.FACE_CENTER_Y)
			side.append(Vector3(p.x, p.y, BokoParts.plate_front_z(p.x, p.y) if k < 2 else BokoParts.body_front_z(p.x, p.y) + 0.015))
		b.add_quad_facing(side, Vector3(outline[i].x, outline[i].y, 0.0))
	return b


func _hat() -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var y0: float = LowPolyCosmetics.HAT_BASE_Y
	b.color = LowPolyPalette.BOKO_HAT
	b.add_cylinder(HAT_RADII.x, HAT_RADII.y, HAT_HEIGHT, 256, Vector3(0.0, y0, 0.0))
	b.color = LowPolyPalette.BOKO_BRIM
	LowPolyCosmetics.brim(b, BRIM.x, BRIM.z, BRIM.y, BRIM_BACK_Z, y0, 128)
	b.color = LowPolyPalette.BOKO_BRIM.darkened(0.1)
	b.add_cylinder(HAT_RADII.x + 0.005, HAT_RADII.x + 0.005, 0.025, 256, Vector3(0.0, y0 + 0.005, 0.0), false, false)
	return b


## 눈 · 볼 · 입(BokoParts와 같은 자리 · 색). look = LARGE · MEDIUM
func _features(look: Dictionary) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	var eye_scale: float = look["eye"]
	for side: float in [-1.0, 1.0]:
		var eye := Vector3(0.09 * side, 0.335, BokoParts.plate_front_z(0.09, 0.335) - 0.004)
		b.color = LowPolyPalette.BOKO_EYE
		b.add_sphere(Vector3(0.036, 0.052, 0.012) * eye_scale, 64, 32, eye)
		b.color = LowPolyPalette.WHITE_SOFT
		b.add_sphere(Vector3(0.015, 0.015, 0.004) * eye_scale, 40, 12, eye + Vector3(0.011, 0.02, -0.012) * eye_scale)
		b.color = LowPolyPalette.BOKO_CHEEK
		var cx: float = 0.15 * side
		_patch(b, Vector2(cx, 0.245), Vector2(0.032, 0.032) * float(look["cheek"]), 0.003)
	b.color = LowPolyPalette.BOKO_EYE                  # 웃는 입 = 게임 smile 점을 지나는 부드러운 띠(끝 둥글게)
	var half_w: float = 0.0065 * float(look["line"])
	for i: int in range(65):
		var t: float = lerpf(-1.0, 1.0, i / 64.0)
		_patch(b, Vector2(0.0, 0.232) + Vector2(0.042 * t, -0.012 + 0.024 * t * t) * float(look["mouth"]), Vector2(half_w, half_w), 0.006)
	return b


## 얼굴판 곡면에 붙은 타원 스티커(lift = 판에서 띄우는 길이)
func _patch(b: LowPolyMeshBuilder, at: Vector2, radii: Vector2, lift: float) -> void:
	var rim := PackedVector3Array()
	for i: int in range(32):
		var p: Vector2 = at + Vector2(cos(TAU * i / 32.0), sin(TAU * i / 32.0)) * radii
		rim.append(Vector3(p.x, p.y, BokoParts.plate_front_z(p.x, p.y) - lift))
	var mid := Vector3(at.x, at.y, BokoParts.plate_front_z(at.x, at.y) - lift)
	for i: int in range(32):
		b.add_triangle_facing(mid, rim[i], rim[(i + 1) % 32], Vector3.FORWARD)


## 팔(BokoParts.arm과 같은 크기) — deg = 어깨에서 돌린 각도
func _arm(side: float, deg: float) -> LowPolyMeshBuilder:
	var b := LowPolyMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_LIMB
	b.transform = Transform3D(Basis(Vector3.BACK, deg_to_rad(deg * side)), Vector3(BokoParts.SHOULDER.x * side, BokoParts.SHOULDER.y, 0.0))
	b.add_sphere(Vector3(0.05, 0.1, 0.05), 48, 32, Vector3(0.0, -0.08, 0.0))
	b.add_sphere(Vector3(0.068, 0.066, 0.064), 48, 32, Vector3(0.0, -0.18, -0.008))
	return b


# ---------------------------------------------------------------------------------------------- 칠하기(정사영 · 깊이 비교)

## w = 그릴 폭(크게 그려 줄인다), size = 끝 크기(모습을 고른다), tile = 타일 비율
func _render(w: int, size: int, tile: float) -> Image:
	_w = w
	_depth = PackedFloat32Array()
	_depth.resize(w * w)
	_depth.fill(-1000.0)
	_pixels = PackedInt32Array()
	var top: Color = Color(String(LowPolyPalette.DEFAULT_THEME["sky_top"]))
	var bottom: Color = Color(String(LowPolyPalette.DEFAULT_THEME["sky_bottom"]))
	for y: int in range(w):
		var row := PackedInt32Array()
		row.resize(w)
		row.fill(_pack(top.lerp(bottom, clampf(((y + 0.5) / w - 0.5) / tile + 0.5, 0.0, 1.0) * SKY_FADE)))
		_pixels.append_array(row)
	if SMALL.has(size):
		_render_small(SMALL[size], float(w) / size)
	else:
		_render_large(LARGE if size > 48 else MEDIUM, tile)
	return Image.create_from_data(w, w, false, Image.FORMAT_RGBA8, _pixels.to_byte_array())


func _render_large(look: Dictionary, tile: float) -> void:
	_view = Basis(Vector3.RIGHT, deg_to_rad(-float(look["pitch"]))) * Basis(Vector3.UP, deg_to_rad(float(look["yaw"])))
	_scale = float(look["scale"]) * tile * _w
	_origin = (Vector2(0.5, 0.5) + ((look["center"] as Vector2) - Vector2(0.5, 0.5)) * tile) * _w
	_paint(_body(), Transform3D.IDENTITY, Surface.BODY)
	_paint(_arm(1.0, WAVE_DEG), Transform3D.IDENTITY, Surface.FLAT)
	_paint(_arm(-1.0, 24.0), Transform3D.IDENTITY, Surface.FLAT)
	_paint(_plate(), Transform3D.IDENTITY, Surface.BODY)
	_paint(_features(look), Transform3D.IDENTITY, Surface.UNLIT)
	_paint(_hat(), Transform3D(Basis.IDENTITY, BokoParts.HEAD_SOCKET), Surface.FLAT)


## 작은 크기: 앞을 보는 몸 · 얼굴판 · 모자는 모델로, 눈 · 입 · 볼은 화소 격자에 맞춘 도형으로. k = 화소 하나의 크게 그린 폭
func _render_small(spec: Dictionary, k: float) -> void:
	_view = Basis(Vector3.RIGHT, deg_to_rad(-SMALL_PITCH_DEG))
	_scale = float(spec["ppm"]) * k
	_origin = (spec["center"] as Vector2) * k
	_paint(_body(), Transform3D.IDENTITY, Surface.BODY)
	_paint(_plate(), Transform3D.IDENTITY, Surface.BODY)
	_paint(_hat(), Transform3D(Basis.IDENTITY, BokoParts.HEAD_SOCKET), Surface.FLAT)
	for c: Vector3 in spec["cheeks"]:
		_dot(Vector2(c.x, c.y) * k, Vector2(c.z, c.z) * k, 2.0, LowPolyPalette.BOKO_CHEEK)
	for r: Rect2 in spec["eyes"]:
		_dot(r.get_center() * k, r.size * 0.5 * k, float(spec["eye_e"]), LowPolyPalette.BOKO_EYE)
	for r: Rect2 in spec["glints"]:
		_dot(r.get_center() * k, r.size * 0.5 * k, 2.0, LowPolyPalette.WHITE_SOFT)
	var line: Array = spec["mouth"]
	var half: float = float(spec["line"]) * 0.5 * k
	for i: int in range(line.size() - 1):
		var a: Vector2 = line[i]
		var b: Vector2 = line[i + 1]
		for t: int in range(33):
			_dot(a.lerp(b, t / 32.0) * k, Vector2(half, half), 2.0, LowPolyPalette.BOKO_EYE)


## 화면에 바로 칠하는 초타원(지수 e — 2 = 타원, 클수록 네모)
func _dot(at: Vector2, radii: Vector2, e: float, color: Color) -> void:
	var packed: int = _pack(color)
	for y: int in range(maxi(floori(at.y - radii.y), 0), mini(ceili(at.y + radii.y), _w)):
		var dy: float = absf(y + 0.5 - at.y) / radii.y
		if dy >= 1.0:
			continue
		var reach: float = radii.x * pow(1.0 - pow(dy, e), 1.0 / e)
		for x: int in range(maxi(ceili(at.x - reach - 0.5), 0), mini(ceili(at.x + reach - 0.5), _w)):
			_pixels[y * _w + x] = packed


func _pack(c: Color) -> int:
	return c.r8 | (c.g8 << 8) | (c.b8 << 16) | (255 << 24)


## 빛(1 = 원래 색). 모자 챙 아래 이마는 조금 어둡게(그늘)
func _light(n: Vector3, at: Vector3, surface: Surface) -> float:
	if surface == Surface.UNLIT:
		return 1.0
	var k: float = 0.86 + 0.2 * maxf(n.dot(LIGHT.normalized()), 0.0)
	if surface == Surface.BODY:
		var brim_y: float = BokoParts.HEAD_SOCKET.y + LowPolyCosmetics.HAT_BASE_Y
		k *= 1.0 - 0.14 * smoothstep(brim_y - 0.08, brim_y, at.y) * smoothstep(0.27, 0.12, absf(at.x)) * smoothstep(0.05, -0.05, at.z)
	return k


## 몸 · 얼굴판 = 초타원 곡면의 법선(매끈), 구 · 원기둥 = 촘촘한 격자의 면 법선
func _normal(p: Vector3, flat: Vector3, surface: Surface) -> Vector3:
	if surface != Surface.BODY:
		return flat
	var h: Vector3 = BokoParts.BODY_SIZE * 0.5
	var q := Vector3(p.x, p.y - h.y, p.z)
	var e: float = BokoParts.BODY_ROUNDNESS - 1.0
	var g := Vector3(signf(q.x) * pow(absf(q.x) / h.x, e) / h.x, signf(q.y) * pow(absf(q.y) / h.y, e) / h.y, signf(q.z) * pow(absf(q.z) / h.z, e) / h.z)
	return g.normalized() if g.length_squared() > 0.0 else flat


func _paint(b: LowPolyMeshBuilder, xform: Transform3D, surface: Surface) -> void:
	var middle: Vector3 = _view * Vector3(0.0, BokoParts.BODY_SIZE.y * 0.5, 0.0)
	for t: int in range(0, b._positions.size(), 3):
		var flat: Vector3 = (xform.basis * b._normals[t]).normalized()
		if (_view * flat).z >= 0.0:
			continue                                   # 뒷면(앞 = −Z에서 본다)
		var pts: Array[Vector3] = []
		var k: Array[float] = []
		for i: int in range(3):
			var p: Vector3 = xform * b._positions[t + i]
			var v: Vector3 = _view * p - middle
			pts.append(Vector3(_origin.x - v.x * _scale, _origin.y - v.y * _scale, -v.z))
			k.append(_light(_normal(p, flat, surface), p, surface))
		_fill(pts, k, b._colors[t])


func _fill(p: Array[Vector3], k: Array[float], color: Color) -> void:
	var a: Vector3 = p[0]
	var b: Vector3 = p[1]
	var c: Vector3 = p[2]
	var area: float = (b.x - a.x) * (c.y - a.y) - (c.x - a.x) * (b.y - a.y)
	if absf(area) < 1e-9:
		return
	var dzdx: float = ((b.z - a.z) * (c.y - a.y) - (c.z - a.z) * (b.y - a.y)) / area
	var dzdy: float = ((c.z - a.z) * (b.x - a.x) - (b.z - a.z) * (c.x - a.x)) / area
	var dkdx: float = ((k[1] - k[0]) * (c.y - a.y) - (k[2] - k[0]) * (b.y - a.y)) / area
	var dkdy: float = ((k[2] - k[0]) * (b.x - a.x) - (k[1] - k[0]) * (c.x - a.x)) / area
	var r: float = color.r * 255.0
	var g: float = color.g * 255.0
	var bl: float = color.b * 255.0
	for y: int in range(maxi(ceili(minf(a.y, minf(b.y, c.y)) - 0.5), 0), mini(ceili(maxf(a.y, maxf(b.y, c.y)) - 0.5), _w)):
		var yc: float = y + 0.5
		var lo: float = INF
		var hi: float = -INF
		for i: int in range(3):
			var s: Vector3 = p[i]
			var e: Vector3 = p[(i + 1) % 3]
			if (s.y <= yc) != (e.y <= yc):
				var x: float = s.x + (yc - s.y) / (e.y - s.y) * (e.x - s.x)
				lo = minf(lo, x)
				hi = maxf(hi, x)
		if lo > hi:
			continue
		var x0: int = maxi(ceili(lo - 0.5), 0)
		var z: float = a.z + (x0 + 0.5 - a.x) * dzdx + (yc - a.y) * dzdy
		var light: float = k[0] + (x0 + 0.5 - a.x) * dkdx + (yc - a.y) * dkdy
		var at: int = y * _w + x0
		for x: int in range(x0, mini(ceili(hi - 0.5), _w)):
			if z > _depth[at]:
				_depth[at] = z
				_pixels[at] = mini(int(r * light), 255) | (mini(int(g * light), 255) << 8) | (mini(int(bl * light), 255) << 16) | (255 << 24)
			z += dzdx
			light += dkdx
			at += 1
