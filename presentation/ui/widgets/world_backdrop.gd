class_name WorldBackdrop
extends Control
## (그림 다듬기 — D-193) 섬의 색으로 칠한 메뉴 배경: 옅게 푼 그 섬 하늘 + 해 + 면이 보이는 언덕 세 겹(world.json theme.palette — sky_top · sky_bottom · tile_top · accent).
## 글자가 그 위에 바로 놓이므로 하늘은 흰색을 많이 섞는다(가장 어두운 우주도 ink 대비 ≥ 7). 고대비 = 흰 바탕만. 그림자 · 움직임 없음 — 크기 · 테마가 바뀔 때만 다시 그린다.

const SKY_WHITE: float = 0.62          # 하늘 색에 섞는 흰색
const STEP: float = 128.0              # 언덕 꼭짓점 간격
const HILLS: Array = [[0.30, 0.62], [0.21, 0.36], [0.11, 0.12]]   # [높이(화면 비율), 하늘 색으로 물러남]

var _top: Color = UiTokens.SKY_TOP
var _bottom: Color = UiTokens.SKY_BOTTOM
var _land: Color = UiTokens.GO_GREEN
var _accent: Color = UiTokens.BRAND_YELLOW


static func create(world: RegisteredWorld) -> WorldBackdrop:
	var b := WorldBackdrop.new()
	b.name = "Backdrop"
	UiBuild.full_rect(b)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pal: Dictionary = {}
	if world != null and world.world != null and world.world.theme.get("palette", null) is Dictionary:
		pal = world.world.theme["palette"]
	if not pal.is_empty():
		b._top = _read(pal, "sky_top", UiTokens.SKY_TOP).lerp(Color.WHITE, SKY_WHITE * 0.8)
		b._bottom = _read(pal, "sky_bottom", UiTokens.SKY_BOTTOM).lerp(Color.WHITE, SKY_WHITE)
		b._land = _read(pal, "tile_top", UiTokens.GO_GREEN)
		b._accent = _read(pal, "accent", UiTokens.BRAND_YELLOW)
	return b


static func _read(pal: Dictionary, key: String, fallback: Color) -> Color:
	var v: Variant = pal.get(key, null)
	return Color(String(v)) if v is String and Color.html_is_valid(String(v)) else fallback


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	if has_theme_constant(&"high_contrast", UiTokens.PALETTE_TYPE) and get_theme_constant(&"high_contrast", UiTokens.PALETTE_TYPE) == 1:
		draw_rect(Rect2(Vector2.ZERO, size), UiTokens.HC_SKY_TOP)
		return
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0.0), size, Vector2(0.0, size.y)]), PackedColorArray([_top, _top, _bottom, _bottom]))
	var sun := Vector2(size.x * 0.84, size.y * 0.30)
	for ring: Array in [[0.30, 0.10], [0.21, 0.14], [0.13, 0.30]]:
		draw_circle(sun, size.y * float(ring[0]), Color(_accent.lerp(Color.WHITE, 0.35), float(ring[1])), true, -1.0, true)
	for layer: int in range(HILLS.size()):
		_draw_hills(layer, size.y * float(HILLS[layer][0]), _land.lerp(_bottom, float(HILLS[layer][1])))


## 언덕 한 겹: 꼭짓점마다 높이가 다른 면들 — 해(오른쪽)를 보는 면은 밝게
func _draw_hills(layer: int, height: float, tone: Color) -> void:
	var n: int = ceili(size.x / STEP) + 2
	var shift: float = -STEP * (0.35 * float(layer))
	var last := Vector2(shift, size.y - height * _bump(layer, 0))
	for i: int in range(1, n + 1):
		var at := Vector2(shift + STEP * float(i), size.y - height * _bump(layer, i))
		var face: Color = tone.lightened(0.10) if at.y > last.y else tone.darkened(0.05)
		draw_colored_polygon(PackedVector2Array([last, at, Vector2(at.x, size.y + 1.0), Vector2(last.x, size.y + 1.0)]), face)
		last = at


static func _bump(layer: int, i: int) -> float:
	return 0.55 + 0.45 * absf(sin(float(i) * 1.7 + float(layer) * 2.3))
