extends SceneTree
## 앱 아이콘 만들기(P8-X — ADR-0027 결정 9, D-166 결정 10 · 새 보코 D-193). 게임 안 보코 모습에서 그린다: 몸 = BokoParts.body를 촘촘하게 부른 것,
## 얼굴판 · 눈 · 입 · 팔 · 다리 · 신발 · 모자(LowPolyCosmetics.hat_explorer) = 같은 치수와 곡면 함수를 SmoothMeshBuilder로 촘촘하게 다시 만든 것,
## 색 = LowPolyPalette.BOKO_*, 바탕 = 첫 화면 하늘(UiTokens.SKY_*)과 구름.
## 외부 그림 · 글꼴 · 엔진 그림을 쓰지 않는다. 창 · GPU 없이(headless) CPU로 삼각형을 칠하므로 같은 엔진 판에서 다시 만들면 같은 바이트다(난수 없음).
## 게임 메시는 삼각형이 적어 큰 아이콘에서 윤곽이 각져 보인다 → 칸 수만 늘려 다시 만든다. 칸 수는 게임 것의 배수라 게임 메시의 꼭짓점이 모두 이쪽에도 있다
##   → _check_against_game이 부품마다 꼭짓점의 자리와 색을 견준다(게임 보코가 바뀌면 FAIL — 이 파일의 치수도 함께 고친다).
## 작은 크기(≤ 32 px)는 앞을 보는 얼굴만 크게 그리고 눈 · 입을 화소 격자에 맞춘다(SMALL 표).
##
## 실행: godot --headless --path . --script res://tools/release/icon/make_app_icon.gd -- [--out <폴더>] [--check]
##   만드는 것(기본 이 폴더): boko.ico(Windows 16~256) · boko.icns(macOS 16~1024) · boko_icon_1024.png(원본) · preview/*.png(사람이 보는 크기별 그림)
##   --check = 저장소에 있는 파일과 다시 만든 바이트를 견준다(파일을 쓰지 않음). 끝 줄 `APP_ICON RESULT: PASS|FAIL files=<n>` → quit(0 | 1).
##   + 게임 안에서 쓰는 두 장(Core 0.3.5 — Queen D-176, --out과 상관없이 GAME_DIR): boko_icon.png(창 아이콘 — project.godot config/icon) ·
##     boko_wave.png(바탕을 뺀 보코 온몸 — 엔진 부팅 그림 · 부팅 스플래시 · 로딩 화면). 이 둘은 assets/라 내보내기에 들어간다(대장 assets/THIRD_PARTY.md 자체 제작)
## 이 폴더는 .gdignore — 엔진이 가져오지 않고 .uid도 생기지 않으며 내보내기에 들어가지 않는다. 쓰는 곳 = export_presets.cfg application/icon 두 줄.

const DIR: String = "res://tools/release/icon"
const GAME_DIR: String = "res://assets/ui/brand"
const WAVE_SIZE: int = 512
const ICO_SIZES: Array[int] = [16, 24, 32, 48, 64, 128, 256]
## icns 칸 = [네 글자 형식, 화소 크기]. ic04 · ic05는 ARGB 압축 꼴, 나머지는 PNG(iconutil이 만드는 꼴과 같다).
const ICNS_ENTRIES: Array = [["ic04", 16], ["ic05", 32], ["ic11", 32], ["ic12", 64], ["ic07", 128], ["ic13", 256], ["ic08", 256],
		["ic14", 512], ["ic09", 512], ["ic10", 1024]]
const PREVIEW_SIZES: Array[int] = [16, 32, 256]
## 큰 모습(48 px부터) — 비스듬히 서서 손을 흔드는 보코. 발은 앞 구름에 가린다. 등의 주머니 · 꼬리 깃발은 앞에서 거의 안 보이고
## (깃발 대만 안테나처럼 보임) 아이콘을 어지럽혀 뺀다.
## yaw · pitch(도) · scale(타일 폭 = 1일 때 1 m 길이) · center(타일 안에서 몸 가운데 자리 0~1) · eye · mouth · line = 눈 · 입 · 입 굵기 배율(1 = 게임 그대로)
const LARGE: Dictionary = {"yaw": 15.0, "pitch": 11.0, "scale": 1.09, "center": Vector2(0.505, 0.585), "eye": 1.06, "mouth": 1.1, "line": 1.1}
const MEDIUM: Dictionary = {"yaw": 13.0, "pitch": 11.0, "scale": 1.12, "center": Vector2(0.505, 0.59), "eye": 1.2, "mouth": 1.3, "line": 1.6}
const WAVE: Dictionary = {"yaw": 15.0, "pitch": 10.0, "scale": 1.06, "center": Vector2(0.505, 0.485), "eye": 1.0, "mouth": 1.05, "line": 1.05}
## 작은 모습(≤ 32 px) — 앞을 보는 얼굴만 크게, 눈 · 입을 화소 격자에 맞춘다(글꼴 힌팅처럼). 단위 = 그 크기의 화소.
## ppm(1 m = 몇 화소) · center(몸 가운데 x, y) · eyes[x0, y0, 폭, 높이](eye_e = 모서리 — 2 타원 ~ 20 네모) · mouth(꼭짓점, 굵기) · cheeks[가운데, 반지름] · glints[x0, y0, 폭, 높이]
const SMALL: Dictionary = {
	16: {"ppm": 22.0, "center": Vector2(8, 9.5), "eyes": [Rect2(5, 6, 2, 3), Rect2(9, 6, 2, 3)], "eye_e": 20.0,
		"mouth": [Vector2(5.5, 10.5), Vector2(6.5, 11.5), Vector2(9.5, 11.5), Vector2(10.5, 10.5)], "line": 1.0, "cheeks": [], "glints": []},
	24: {"ppm": 33.0, "center": Vector2(12, 14.2), "eyes": [Rect2(7, 10, 3, 5), Rect2(14, 10, 3, 5)], "eye_e": 4.0,
		"mouth": [Vector2(9.5, 16.5), Vector2(10.5, 17.5), Vector2(13.5, 17.5), Vector2(14.5, 16.5)], "line": 1.1,
		"cheeks": [Vector3(6.5, 16.5, 1.2), Vector3(17.5, 16.5, 1.2)], "glints": [Rect2(8, 11, 1, 1), Rect2(15, 11, 1, 1)]},
	32: {"ppm": 43.0, "center": Vector2(16, 18.8), "eyes": [Rect2(10, 13, 4, 6), Rect2(18, 13, 4, 6)], "eye_e": 3.0,
		"mouth": [Vector2(12.75, 20.75), Vector2(14.25, 22.25), Vector2(17.75, 22.25), Vector2(19.25, 20.75)], "line": 1.5,
		"cheeks": [Vector3(9.0, 21.0, 1.7), Vector3(23.0, 21.0, 1.7)], "glints": [Rect2(11, 14, 2, 2), Rect2(19, 14, 2, 2)]},
}
const SMALL_PITCH_DEG: float = 7.0
const HIRES: int = 4096                          # 큰 크기(64~1024)는 한 번 그려 절반씩 줄인다
const WAVE_ARM: Vector2 = Vector2(156.0, -65.0)  # 흔드는 팔(오른손): 들어 올린 각도(0 = 아래로) · 손목을 돌린 각도(엄지가 머리 쪽으로)
const REST_ARM: Vector2 = Vector2(24.0, -35.0)   # 쉬는 팔(왼손)
## 구름(타일 기준 0~1): [가운데 x, y, 반지름]. BACK = 보코 뒤 · MID, FRONT = 발 앞. 한 줄은 한 덩어리로 보이게 같은 색으로 칠한다
const CLOUD_BACK: Array[Vector3] = [Vector3(0.02, 0.84, 0.13), Vector3(0.17, 0.83, 0.10), Vector3(0.80, 0.86, 0.10), Vector3(0.95, 0.80, 0.13)]
const CLOUD_MID: Array[Vector3] = [Vector3(0.05, 1.01, 0.16), Vector3(0.29, 1.06, 0.225), Vector3(0.46, 1.02, 0.15), Vector3(0.64, 1.08, 0.24), Vector3(0.93, 1.00, 0.17)]
const CLOUD_FRONT: Array[Vector3] = [Vector3(0.06, 1.12, 0.21), Vector3(0.24, 1.08, 0.12), Vector3(0.52, 1.13, 0.18), Vector3(0.72, 1.09, 0.12), Vector3(0.90, 1.12, 0.22)]
## 빛(몸 좌표 — +x = 그림의 왼쪽, −z = 보는 쪽): 왼쪽 위 앞에서 오는 해(LIT) + 보랏빛 그늘(SHADED — 얼굴판은 살굿빛)
const LIGHT: Vector3 = Vector3(0.46, 0.78, -0.52)
const LIT: Color = Color(1.05, 1.03, 1.0)
const SHADED: Color = Color(0.80, 0.70, 0.76)
const SHADED_FACE: Color = Color(0.96, 0.87, 0.80)
const FIT: float = 0.0015                        # 게임 꼭짓점과 이만큼까지 같은 자리로 본다(m)
const FIT_MOUTH: float = 0.0025                  # 입 = 7점 꺾은 줄을 49점 곡선으로 — 둥근 끝이 돌아간 만큼만 더 허용
const FIT_COLOR: float = 0.02

## 표면마다 다른 빛: FLAT = 그대로(눈 · 입), FACE = 얼굴판(그늘 옅게), SOFT = 몸 · 팔, HAT = 모자(윤기)
enum Surface { FLAT, FACE, SOFT, HAT }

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


## 촘촘하게 다시 만든 부품이 게임 메시와 같은지. ① 상자(자리 · 크기) ② 게임 메시의 꼭짓점마다 이쪽에도 같은 자리 · 같은 색의 꼭짓점이 있는지.
func _check_against_game() -> bool:
	var ok: bool = true
	var pairs: Dictionary[String, Array] = {
		"body": [_body(), BokoParts.body()], "face": [_face(), BokoParts.face()], "eye": [_eye(1.0), BokoParts.eye(1.0)],
		"mouth": [_mouth(1.0, 1.0), BokoParts.mouth(&"smile")], "arm": [_arm(), BokoParts.arm()], "leg": [_leg(), BokoParts.leg()],
		"shoe": [_shoe(), BokoParts.shoe()], "hat": [_hat(), LowPolyCosmetics.hat_explorer()],
	}
	for part: String in pairs.keys():
		var mine: LowPolyMeshBuilder = pairs[part][0]
		var game: LowPolyMeshBuilder = pairs[part][1]
		var a: AABB = _bounds(mine)
		var b: AABB = _bounds(game)
		if a.position.distance_to(b.position) > 0.012 or a.end.distance_to(b.end) > 0.012:
			print("APP_ICON_ERROR %s differs from the game model: icon %s game %s" % [part, a, b])
			ok = false
		var missing: int = _missing_vertices(mine, game, FIT_MOUTH if part == "mouth" else FIT)
		if missing > 0:
			print("APP_ICON_ERROR %s differs from the game model: %d of %d game vertices have no match (place or colour)" % [part, missing, game._positions.size()])
			ok = false
	return ok


func _bounds(b: LowPolyMeshBuilder) -> AABB:
	var box := AABB(b._positions[0], Vector3.ZERO)
	for p: Vector3 in b._positions:
		box = box.expand(p)
	return box


## 게임 꼭짓점 가운데 이쪽 메시에 짝이 없는 수(자리 fit · 색 FIT_COLOR 안). 한 칸 = fit인 격자에 담아 둘레 27칸만 본다
func _missing_vertices(mine: LowPolyMeshBuilder, game: LowPolyMeshBuilder, fit: float) -> int:
	var cells: Dictionary[Vector3i, PackedInt32Array] = {}
	for i: int in range(mine._positions.size()):
		var key := Vector3i((mine._positions[i] / fit).floor())
		if not cells.has(key):
			cells[key] = PackedInt32Array()
		cells[key].append(i)
	var missing: int = 0
	for g: int in range(game._positions.size()):
		if not _has_match(mine, cells, fit, game._positions[g], game._colors[g]):
			missing += 1
	return missing


func _has_match(mine: LowPolyMeshBuilder, cells: Dictionary[Vector3i, PackedInt32Array], fit: float, at: Vector3, color: Color) -> bool:
	var key := Vector3i((at / fit).floor())
	for n: int in range(27):
		for i: int in cells.get(key + Vector3i(n % 3 - 1, int(n / 3.0) % 3 - 1, int(n / 9.0) - 1), PackedInt32Array()):
			var c: Color = mine._colors[i]
			if mine._positions[i].distance_to(at) <= fit and maxf(absf(c.r - color.r), maxf(absf(c.g - color.g), absf(c.b - color.b))) <= FIT_COLOR:
				return true
	return false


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


## 바탕을 뺀 보코 온몸. 알파를 곱해 두고 줄였다가 되돌린다 — 가장자리에 바탕색이 섞이지 않아 어느 하늘색 위에 놓아도 테두리가 없다.
func _render_wave() -> Image:
	_begin(HIRES)
	_pixels.resize(HIRES * HIRES)                      # 0 = 투명
	_draw_boko(WAVE, 1.0, true)
	var img: Image = _finish()
	while img.get_width() > WAVE_SIZE:
		img.shrink_x2()
	var data: PackedByteArray = img.get_data()
	for i: int in range(0, data.size(), 4):
		var alpha: int = data[i + 3]
		if alpha > 0 and alpha < 255:
			for k: int in range(3):
				data[i + k] = mini(roundi(data[i + k] * 255.0 / alpha), 255)
	return Image.create_from_data(WAVE_SIZE, WAVE_SIZE, false, Image.FORMAT_RGBA8, data)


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


# ---------------------------------------------------------------------------------------------- 보코 부품(게임 치수 · 칸 수만 배수로)

## 점들을 지나는 부드러운 곡선: 점 사이를 steps칸으로(원래 점도 그대로 들어 있다). apex = 첫 점이 돌림 축 위(꼭대기가 뾰족해지지 않게 반대쪽 점을 둔다)
func _curve(points: PackedVector2Array, steps: int, apex: bool = false) -> PackedVector2Array:
	var n: int = points.size()
	var out := PackedVector2Array()
	for i: int in range(n - 1):
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var before: Vector2 = points[i - 1] if i > 0 else (Vector2(-b.x, b.y) if apex else a * 2.0 - b)
		var after: Vector2 = points[i + 2] if i + 2 < n else b * 2.0 - a
		var span: float = a.distance_to(b)
		for s: int in range(steps):
			out.append(a.cubic_interpolate_in_time(b, before, after, float(s) / steps, span, -before.distance_to(a), span + b.distance_to(after)))
	out.append(points[n - 1])
	return out


func _body() -> LowPolyMeshBuilder:
	return BokoParts.body(20 * 7, 11 * 8)


## 얼굴판 + 볼 — BokoParts.face와 같은 줄(가운데에서 비율, 몸에서 뜬 높이, 색 섞기)을 잘게 나눈다
func _face() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	var cream: Color = LowPolyPalette.BOKO_FACE
	var edge: Color = cream.darkened(0.07)
	var thick: float = BokoParts.PLATE_THICK
	var plate: PackedVector2Array = SmoothMeshBuilder.oval(BokoParts.FACE_HALF, 28 * 7, 2.7)
	var stops: Array[Vector3] = [Vector3(0.0, thick, 0.0), Vector3(0.52, thick, 0.0), Vector3(0.88, thick, 0.0), Vector3(0.975, thick * 0.8, 0.5),
			Vector3(1.0, thick * 0.35, 1.0), Vector3(1.0, -0.018, 1.0)]
	var rows: Array[PackedVector3Array] = []
	var colors := PackedColorArray()
	for i: int in range(stops.size() - 1):
		var steps: int = 10 if i < 2 else 4
		for s: int in range(steps + (1 if i == stops.size() - 2 else 0)):
			var k: Vector3 = stops[i].lerp(stops[i + 1], float(s) / steps)
			var row := PackedVector3Array()
			for q: Vector2 in plate:
				var at := Vector2(q.x * k.x, BokoParts.FACE_CENTER_Y + q.y * k.x)
				row.append(Vector3(at.x, at.y, BokoParts.body_front_z(at.x, at.y) - k.y))
			rows.append(row)
			colors.append(cream.lerp(edge, k.z))
	b.add_grid(rows, true, Vector3.FORWARD, colors)
	b.color = LowPolyPalette.BOKO_CHEEK
	for x: float in [-0.166, 0.166]:
		b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.044, 0.03), 12 * 5, 2.0, Vector2(x, 0.26)), 0.001, -1.0,
				PackedFloat32Array([0.2, 0.35, 0.5, 0.62, 0.72, 0.82, 0.92]), BokoParts._cheek_base, cream.lerp(LowPolyPalette.BOKO_CHEEK, 0.45))
	b.soften_normals(0, Vector3(0.0, 1.0, -0.15), 0.38)
	return b


## 눈 하나(원점 = 눈 가운데) — BokoParts.eye · eye_shape와 같은 꼴
func _eye(side: float, k: float = 1.0) -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	var half: Vector2 = BokoParts.EYE_HALF * k
	var turn: float = (BokoParts.plate_front_z(BokoParts.EYE_X + 0.03, BokoParts.EYE_Y) - BokoParts.plate_front_z(BokoParts.EYE_X - 0.03, BokoParts.EYE_Y)) / 0.06 * side
	b.color = LowPolyPalette.BOKO_EYE
	b.add_pillow(SmoothMeshBuilder.oval(half, 16 * 5, 2.2), half.x * 0.32, -1.0, PackedFloat32Array([0.15, 0.3, 0.45, 0.6, 0.72, 0.84, 0.93, 0.97]),
			func(q: Vector2) -> float: return q.x * turn)
	b.grade_height(0, -half.y, half.y * 0.25, Color(2.0, 2.1, 2.5), Color.WHITE)
	b.color = LowPolyPalette.WHITE_SOFT
	for spot: Vector3 in [Vector3(0.30, 0.38, 0.36), Vector3(-0.34, -0.40, 0.19)]:
		b.add_pillow(SmoothMeshBuilder.oval(Vector2(half.x, half.x * 1.12) * spot.z, 9 * 5, 2.0, Vector2(spot.x * half.x, spot.y * half.y)), 0.002, -1.0,
				PackedFloat32Array([0.6]), func(q: Vector2) -> float: return q.x * turn - half.x * 0.33 - 0.0012)
	return b


## 웃는 입(원점 = 입 가운데) — BokoParts.mouth(&"smile")와 같은 활꼴
func _mouth(k: float, line: float) -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_EYE
	b.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -0.004))
	b.add_tube(SmoothMeshBuilder.arc(Vector3(0.0, 0.016, 0.0) * k, Vector2(0.045, 0.029) * k, PI * 1.06, PI * 1.94, 6 * 8 + 1), PackedFloat32Array([0.0068 * line]), 4 * 5)
	return b


## 팔 하나(원점 = 어깨) — BokoParts.arm과 같은 꼴
func _arm() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = Color.WHITE
	b.add_lathe(_curve(PackedVector2Array([Vector2(0.0, 0.040), Vector2(0.038, 0.022), Vector2(0.049, -0.025), Vector2(0.044, -0.085), Vector2(0.036, -0.13)]), 8, true), 9 * 7)
	b.add_ball(Vector3(0.068, 0.068, 0.064), 10 * 7, 6 * 7, Vector3(0.0, -0.172, -0.004))
	b.add_ball(Vector3(0.024, 0.034, 0.025), 6 * 7, 4 * 7, Vector3(0.0, -0.150, -0.064))
	b.grade_height(0, -0.14, -0.10, Color.WHITE, Color(0.95, 0.94, 0.97))
	return b


func _leg() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = BokoParts.SHADE
	b.add_lathe(_curve(PackedVector2Array([Vector2(0.044, 0.085), Vector2(0.056, 0.03), Vector2(0.05, -0.11)]), 12), 8 * 8)
	return b


## 신발(원점 = 엉덩이) — BokoParts.shoe와 같은 층 · 색
func _shoe() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	var c := Vector3(0.0, -BokoParts.HIP_Y, -0.022)
	var navy: Color = LowPolyPalette.BOKO_SHOE
	_loft(b, [Vector4(0.092, 0.0, 0.0, 2.0), Vector4(0.084, 0.04, 0.048, 2.0), Vector4(0.058, 0.068, 0.084, 2.1), Vector4(0.022, 0.076, 0.098, 2.2)], c,
			[Color("#46548C"), Color("#414E86"), navy, navy.darkened(0.15)], true)
	var sole: Color = LowPolyPalette.BOKO_FACE.darkened(0.08)
	_loft(b, [Vector4(0.023, 0.074, 0.096, 2.2), Vector4(0.016, 0.083, 0.105, 2.2), Vector4(0.0, 0.08, 0.102, 2.2)], c, [sole, sole, sole], false)
	return b


## 층 사이를 부드럽게 나눈 add_loft(층마다 색). apex = 첫 층이 한 점
func _loft(b: SmoothMeshBuilder, levels: Array[Vector4], center: Vector3, colors: Array[Color], apex: bool) -> void:
	var fine: Array[Vector4] = []
	var tint := PackedColorArray()
	for i: int in range(levels.size() - 1):
		var a: Vector4 = levels[i]
		var e: Vector4 = levels[i + 1]
		var before: Vector4 = levels[i - 1] if i > 0 else (Vector4(e.x, -e.y, -e.z, e.w) if apex else a * 2.0 - e)
		var after: Vector4 = levels[i + 2] if i + 2 < levels.size() else e * 2.0 - a
		var span: float = a.distance_to(e)
		for s: int in range(8 + (1 if i == levels.size() - 2 else 0)):
			var t: float = s / 8.0
			fine.append(a.cubic_interpolate_in_time(e, before, after, t, span, -before.distance_to(a), span + e.distance_to(after)))
			tint.append(colors[i].lerp(colors[i + 1], t))
	b.add_loft(fine, 12 * 7, center, tint)


## 탐험 모자(원점 = 머리 소켓) — LowPolyCosmetics.hat_explorer와 같은 모자통 · 띠 · 챙 · 꼭지 · 배지
func _hat() -> LowPolyMeshBuilder:
	var b := SmoothMeshBuilder.new()
	b.color = LowPolyPalette.BOKO_HAT
	b.add_lathe(_curve(PackedVector2Array([Vector2(0.0, 0.070), Vector2(0.095, 0.062), Vector2(0.158, 0.034), Vector2(0.190, -0.018), Vector2(0.196, -0.066),
			Vector2(0.186, LowPolyCosmetics.HAT_SKIRT_Y)]), 10, true), 16 * 12)
	b.color = LowPolyPalette.BOKO_BRIM.lerp(Color("#9A4B1E"), 0.55)
	b.add_lathe(_curve(PackedVector2Array([Vector2(0.194, -0.022), Vector2(0.204, -0.032), Vector2(0.206, -0.066)]), 6), 16 * 12)
	b.add_lathe(PackedVector2Array([Vector2(0.182, -0.018), Vector2(0.194, -0.022)]), 16 * 12)    # 띠와 모자통 사이 틈을 막는다(게임에는 없음 — 크게 보면 하늘이 비친다)
	b.color = LowPolyPalette.BOKO_BRIM
	LowPolyCosmetics.cap_brim(b, 0.188, 0.222, 0.352, -0.074, 0.018, 1.45, 0.012, 0.018, 18 * 12)
	b.add_ball(Vector3(0.026, 0.016, 0.026), 8 * 6, 3 * 5, Vector3(0.0, 0.070, 0.0), 0.5)
	b.color = LowPolyPalette.BOKO_FACE
	b.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(8.0)), Vector3(0.0, -0.038, -0.205))
	b.add_pillow(SmoothMeshBuilder.oval(Vector2(0.026, 0.026), 8 * 7, 3.5), 0.009, -1.0, PackedFloat32Array([0.3, 0.5, 0.65, 0.8, 0.9, 0.96, 0.99]))
	b.transform = Transform3D.IDENTITY
	return b


# ---------------------------------------------------------------------------------------------- 칠하기(정사영 · 깊이 비교)

func _begin(w: int) -> void:
	_w = w
	_depth = PackedFloat32Array()
	_depth.resize(w * w)
	_depth.fill(-1000.0)
	_pixels = PackedInt32Array()


func _finish() -> Image:
	return Image.create_from_data(_w, _w, false, Image.FORMAT_RGBA8, _pixels.to_byte_array())


## w = 그릴 폭(크게 그려 줄인다), size = 끝 크기(모습을 고른다), tile = 타일 비율
func _render(w: int, size: int, tile: float) -> Image:
	_begin(w)
	_paint_sky(tile)
	if SMALL.has(size):
		_render_small(SMALL[size], float(w) / size)
	else:
		_paint_cloud(CLOUD_BACK, tile, Color.WHITE.lerp(UiTokens.SKY_TOP, 0.28), UiTokens.SKY_BOTTOM.lerp(UiTokens.SKY_TOP, 0.35))
		_draw_boko(LARGE if size > 48 else MEDIUM, tile, false)
		_paint_cloud(CLOUD_MID, tile, Color.WHITE.lerp(UiTokens.SKY_TOP, 0.16), UiTokens.SKY_BOTTOM.lerp(UiTokens.SKY_TOP, 0.55))
		_paint_cloud(CLOUD_FRONT, tile, Color.WHITE, Color.WHITE.lerp(UiTokens.SKY_TOP, 0.42))
	return _finish()


## 하늘: 위 = 섬 하늘색, 가운데 = 첫 화면 위쪽 하늘색, 아래 = 첫 화면 아래쪽 하늘색
func _paint_sky(tile: float) -> void:
	for y: int in range(_w):
		var row := PackedInt32Array()
		row.resize(_w)
		row.fill(_pack(_sky_at(((y + 0.5) / _w - 0.5) / tile + 0.5)))
		_pixels.append_array(row)


func _sky_at(v: float) -> Color:
	var top: Color = Color(String(LowPolyPalette.DEFAULT_THEME["sky_top"]))
	return top.lerp(UiTokens.SKY_TOP, smoothstep(-0.05, 0.5, v)).lerp(UiTokens.SKY_BOTTOM, 0.8 * smoothstep(0.35, 1.0, v))


## 뭉게구름 한 줄(원을 겹친 꼴). 색은 높이로만 정해 원이 겹친 자리가 드러나지 않는다: 맨 위 = top · 타일 바닥 = low
func _paint_cloud(puffs: Array[Vector3], tile: float, top: Color, low: Color) -> void:
	var crest: float = 1.0
	for p: Vector3 in puffs:
		crest = minf(crest, p.y - p.z)
	for p: Vector3 in puffs:
		var at: Vector2 = (Vector2(0.5, 0.5) + (Vector2(p.x, p.y) - Vector2(0.5, 0.5)) * tile) * _w
		var r: float = p.z * tile * _w
		for y: int in range(maxi(floori(at.y - r), 0), mini(ceili(at.y + r), _w)):
			var dy: float = (y + 0.5 - at.y) / r
			if absf(dy) >= 1.0:
				continue
			var reach: float = r * sqrt(1.0 - dy * dy)
			var packed: int = _pack(top.lerp(low, smoothstep(crest, 1.0, ((y + 0.5) / _w - 0.5) / tile + 0.5)))
			for x: int in range(maxi(ceili(at.x - reach - 0.5), 0), mini(ceili(at.x + reach - 0.5), _w)):
				_pixels[y * _w + x] = packed


## 손을 흔드는 보코. feet = 다리 · 신발까지
func _draw_boko(look: Dictionary, tile: float, feet: bool) -> void:
	_view = Basis(Vector3.RIGHT, deg_to_rad(-float(look["pitch"]))) * Basis(Vector3.UP, deg_to_rad(float(look["yaw"])))
	_scale = float(look["scale"]) * tile * _w
	_origin = (Vector2(0.5, 0.5) + ((look["center"] as Vector2) - Vector2(0.5, 0.5)) * tile) * _w
	_paint_head()
	for side: float in [-1.0, 1.0]:
		var pose: Vector2 = WAVE_ARM if side > 0.0 else REST_ARM
		var turn := Basis(Vector3.BACK, deg_to_rad(pose.x * side)) * Basis(Vector3.UP, deg_to_rad(pose.y))
		_paint(_arm(), Transform3D(turn, BokoParts.SHOULDER * Vector3(side, 1.0, 1.0)), Surface.SOFT, LowPolyPalette.BOKO_LIMB)
		var eye_at := Vector3(BokoParts.EYE_X * side, BokoParts.EYE_Y, BokoParts.plate_front_z(BokoParts.EYE_X, BokoParts.EYE_Y) - 0.001)
		_paint(_eye(side, float(look["eye"])), Transform3D(Basis.IDENTITY, eye_at), Surface.FLAT)
		if feet:
			var hip := Transform3D(Basis.IDENTITY, Vector3(BokoParts.LEG_X * side, BokoParts.HIP_Y - BokoParts.BODY_BOTTOM_Y, 0.0))
			_paint(_leg(), hip, Surface.SOFT, LowPolyPalette.BOKO_LIMB)
			_paint(_shoe(), hip, Surface.SOFT)
	var mouth_at := Vector3(0.0, BokoParts.MOUTH_Y, BokoParts.plate_front_z(0.0, BokoParts.MOUTH_Y) + 0.002)
	_paint(_mouth(float(look["mouth"]), float(look["line"])), Transform3D(Basis.IDENTITY, mouth_at), Surface.FLAT)


## 몸 · 얼굴판 · 모자(큰 모습과 작은 모습이 함께 쓴다)
func _paint_head() -> void:
	_paint(_body(), Transform3D.IDENTITY, Surface.SOFT, LowPolyPalette.BOKO_BODY)
	_paint(_face(), Transform3D.IDENTITY, Surface.FACE)
	_paint(_hat(), Transform3D(Basis.IDENTITY, BokoParts.HEAD_SOCKET), Surface.HAT)


## 작은 크기: 앞을 보는 몸 · 얼굴판 · 모자는 모델로, 눈 · 입 · 볼은 화소 격자에 맞춘 도형으로. k = 화소 하나의 크게 그린 폭
func _render_small(spec: Dictionary, k: float) -> void:
	_view = Basis(Vector3.RIGHT, deg_to_rad(-SMALL_PITCH_DEG))
	_scale = float(spec["ppm"]) * k
	_origin = (spec["center"] as Vector2) * k
	_paint_head()
	for c: Vector3 in spec["cheeks"]:
		_dot(Vector2(c.x, c.y) * k, Vector2(c.z, c.z) * k, 2.0, LowPolyPalette.BOKO_CHEEK)
	for r: Rect2 in spec["eyes"]:
		_dot(r.get_center() * k, r.size * 0.5 * k, float(spec["eye_e"]), LowPolyPalette.BOKO_EYE)
	for r: Rect2 in spec["glints"]:
		_dot(r.get_center() * k, r.size * 0.5 * k, 6.0, LowPolyPalette.WHITE_SOFT)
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


## 꼭짓점 하나의 색(0~255): 부드러운 해 + 보랏빛 그늘 + 하늘이 비친 가장자리 + 윤기. p · n = 몸 좌표
func _shade(c: Color, p: Vector3, n: Vector3, surface: Surface) -> Vector3:
	var out := Vector3(c.r, c.g, c.b)
	if surface != Surface.FLAT:
		var sun: Vector3 = LIGHT.normalized()
		var eye: Vector3 = _view.inverse() * Vector3.FORWARD
		var lit: float = smoothstep(-0.65, 0.95, n.dot(sun))
		if surface != Surface.HAT:
			lit *= 1.0 - 0.55 * _brim_shadow(p, sun)
		var tone: Color = (SHADED_FACE.lerp(Color.WHITE, lit)) if surface == Surface.FACE else SHADED.lerp(LIT, lit)
		out *= Vector3(tone.r, tone.g, tone.b)
		if surface != Surface.FACE:
			var edge: float = pow(1.0 - clampf(n.dot(eye), 0.0, 1.0), 3.0) * smoothstep(-0.3, 0.8, n.y)
			out = out.lerp(Vector3(1.0, 0.96, 0.92), (0.34 if surface == Surface.HAT else 0.22) * edge)
			var gloss: float = pow(maxf(n.dot((sun + eye).normalized()), 0.0), 40.0 if surface == Surface.HAT else 18.0)
			out = out.lerp(Vector3.ONE, (0.34 if surface == Surface.HAT else 0.14) * gloss)
	return (out * 255.0 + Vector3(0.5, 0.5, 0.5)).clamp(Vector3.ZERO, Vector3(255.4, 255.4, 255.4))


## 모자 챙이 드리운 그늘 0~1: 점에서 해 쪽으로 가서 챙 높이에서 만나는 자리가 챙 안쪽이면 1(가장자리는 번지게)
func _brim_shadow(p: Vector3, sun: Vector3) -> float:
	var y: float = BokoParts.HEAD_SOCKET.y - 0.074
	if p.y >= y:
		return 1.0
	var q: Vector3 = p + sun * ((y - p.y) / sun.y)
	var a: float = atan2(q.x, -q.z)
	var r: float = lerpf(0.222, 0.352, pow(maxf(cos(a), 0.0), 1.45))
	return smoothstep(r + 0.03, r - 0.03, Vector2(q.x, q.z).length())


## 메시 하나를 칠한다. base = 재질 색(정점 색에 곱한다)
func _paint(b: LowPolyMeshBuilder, xform: Transform3D, surface: Surface, base: Color = Color.WHITE) -> void:
	var middle: Vector3 = _view * Vector3(0.0, BokoParts.BODY_SIZE.y * 0.5, 0.0)
	for t: int in range(0, b._positions.size(), 3):
		var pts: Array[Vector3] = []
		for i: int in range(3):
			var v: Vector3 = _view * (xform * b._positions[t + i]) - middle
			pts.append(Vector3(_origin.x - v.x * _scale, _origin.y - v.y * _scale, -v.z))
		if (pts[1].x - pts[0].x) * (pts[2].y - pts[0].y) - (pts[2].x - pts[0].x) * (pts[1].y - pts[0].y) <= 1e-9:
			continue                                   # 뒷면(앞 = −Z에서 본다 — 앞면은 시계 방향) · 넓이 없음
		var cols: Array[Vector3] = []
		for i: int in range(3):
			cols.append(_shade(b._colors[t + i] * base, xform * b._positions[t + i], (xform.basis * b._normals[t + i]).normalized(), surface))
		_fill(pts, cols)


func _fill(p: Array[Vector3], k: Array[Vector3]) -> void:
	var a: Vector3 = p[0]
	var b: Vector3 = p[1]
	var c: Vector3 = p[2]
	var area: float = (b.x - a.x) * (c.y - a.y) - (c.x - a.x) * (b.y - a.y)
	var dzdx: float = ((b.z - a.z) * (c.y - a.y) - (c.z - a.z) * (b.y - a.y)) / area
	var dzdy: float = ((c.z - a.z) * (b.x - a.x) - (b.z - a.z) * (c.x - a.x)) / area
	var dkdx: Vector3 = ((k[1] - k[0]) * (c.y - a.y) - (k[2] - k[0]) * (b.y - a.y)) / area
	var dkdy: Vector3 = ((k[2] - k[0]) * (b.x - a.x) - (k[1] - k[0]) * (c.x - a.x)) / area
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
		var tone: Vector3 = k[0] + (x0 + 0.5 - a.x) * dkdx + (yc - a.y) * dkdy
		var at: int = y * _w + x0
		for x: int in range(x0, mini(ceili(hi - 0.5), _w)):
			if z > _depth[at]:
				_depth[at] = z
				_pixels[at] = int(tone.x) | (int(tone.y) << 8) | (int(tone.z) << 16) | (255 << 24)
			z += dzdx
			tone += dkdx
			at += 1
