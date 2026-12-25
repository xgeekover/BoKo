class_name LowPolyPalette
extends RefCounted
## 절차 로우폴리 색 팔레트 — 월드 `theme.palette` 6색(DATA_MODEL §8.2.1: sky_top·sky_bottom·tile_top·tile_side·accent·fog)과
## 거기서 계산한 소품 색(나무잎·줄기·바위·꽃 …). 보코 색은 모든 월드 공통(GAME_DESIGN §9.2 마지막 줄)이라 상수.
## 재질은 셰이더 없이 StandardMaterial3D 하나를 공유한다(정점 색 = 알베도, 텍스처 없음 — PERFORMANCE_PLAN TX-1·MM-6).
## 예외 하나(PERFORMANCE_PLAN v0.5.5 — Queen D-098): 안개를 켠 퍼즐 보드의 안개 재질(BoardFog — Core 셰이더, 그 보드에만).
## 색 값은 Compatibility 렌더러에서 맞춘다(GAME_DESIGN §9.3) — 보정은 팔레트 값 자체로, 후처리 없음.

const ROLES: Array[StringName] = [&"sky_top", &"sky_bottom", &"tile_top", &"tile_side", &"accent", &"fog"]

## W1 모험섬 값(GAME_DESIGN §9.2) — theme.palette가 없거나 빠진 칸이 있을 때의 기본값
const DEFAULT_THEME: Dictionary = {
	"sky_top": "#5EC8FF", "sky_bottom": "#DFF6FF", "tile_top": "#7CCB5B",
	"tile_side": "#B5835A", "accent": "#FFC93C", "fog": "#E8F7FF",
}

## 무늬(tile_style)마다 그 섬다운 땅 색 — 다른 월드의 하늘에 떠 있는 먼 섬을 그 섬답게 칠할 때(dressed_as). 색 = GAME_DESIGN §9.2 네 월드의 tile_top · tile_side · accent
const STYLE_GROUNDS: Dictionary = {
	&"grass": {"tile_top": "#7CCB5B", "tile_side": "#B5835A", "accent": "#FFC93C"},
	&"metal": {"tile_top": "#9FB2C4", "tile_side": "#5B6C80", "accent": "#FF8C42"},
	&"forest": {"tile_top": "#5DB88A", "tile_side": "#7A5C8C", "accent": "#FFE66D"},
	&"space": {"tile_top": "#D3DCEB", "tile_side": "#7A86A8", "accent": "#4DF0FF"},
}

# 보코(공통, GAME_DESIGN §3.1·§9.2)
const BOKO_BODY: Color = Color("#FF7A59")
const BOKO_LIMB: Color = Color("#E8664A")
const BOKO_FACE: Color = Color("#FFF4E0")
const BOKO_EYE: Color = Color("#232340")
const BOKO_CHEEK: Color = Color("#FF9BB0")
const BOKO_HAT: Color = Color("#FFC83D")
const BOKO_BRIM: Color = Color("#F2A91E")
const BOKO_POUCH: Color = Color("#2BB3A3")
const BOKO_PATTERN: Color = Color("#FFE27A")
const BOKO_SHOE: Color = Color("#2F3A66")
const WHITE_SOFT: Color = Color("#F4F7FB")   # 넓은 면적에 순백 금지(GAME_DESIGN §9.3-4) — 구름·하이라이트
const SHADOW: Color = Color(0.0, 0.0, 0.0, 0.25)

var sky_top: Color
var sky_bottom: Color
var tile_top: Color
var tile_side: Color
var accent: Color
var fog: Color
## (P6-AR — DATA_MODEL §8.2.1 Theme.tile_style · presets.json tile_style) 퍼즐 땅 타일 윗면 무늬(grass · metal · forest · space — 색이 아니라
## 무늬라 theme.palette 밖의 값: PuzzleStage가 월드 theme.tile_style → 스테이지 theme_override.tile_style 순서로 넣는다). 기본 grass
var tile_style: StringName = &"grass"

var _vertex_material: StandardMaterial3D = null
var _shadow_material: StandardMaterial3D = null
var _contact_material: StandardMaterial3D = null


func _init(theme_palette: Dictionary = {}) -> void:
	sky_top = _pick(theme_palette, "sky_top")
	sky_bottom = _pick(theme_palette, "sky_bottom")
	tile_top = _pick(theme_palette, "tile_top")
	tile_side = _pick(theme_palette, "tile_side")
	accent = _pick(theme_palette, "accent")
	fog = _pick(theme_palette, "fog")


## theme.palette(값 = Color 또는 "#RRGGBB" 문자열)에서. 모르는 값·빠진 칸은 W1 기본값.
static func from_theme(theme_palette: Dictionary) -> LowPolyPalette:
	return LowPolyPalette.new(theme_palette)


## 이 하늘 아래 떠 있는 다른 섬: 땅 색 · 무늬 = style, 하늘 · 안개 = 이 팔레트 그대로. 재질은 이 팔레트와 하나를 함께 쓴다(MM-6). 모르는 무늬 = 자기 자신
func dressed_as(style: StringName) -> LowPolyPalette:
	if not STYLE_GROUNDS.has(style):
		return self
	var look := LowPolyPalette.new((STYLE_GROUNDS[style] as Dictionary).merged({"sky_top": sky_top, "sky_bottom": sky_bottom, "fog": fog}))
	look.tile_style = style
	look._vertex_material = vertex_material()
	return look


## "#RRGGBB"·"#RRGGBBAA"·Color → Color. 해석할 수 없으면 fallback.
static func to_color(value: Variant, fallback: Color) -> Color:
	if value is Color:
		return value
	if value is String or value is StringName:
		var text: String = String(value)
		if Color.html_is_valid(text):
			return Color.html(text)
	return fallback


# ---------------------------------------------------------------- 계산한 소품 색 (6색에서만 — 월드마다 분위기가 따라 바뀐다)

func grass() -> Color:
	return tile_top


## (D-193) 땅 얼룩 셋 — 짙은 풀 · 볕 드는 풀 · 가장자리 마른 풀. 같은 tile_top에서 색상만 조금 돌린다(월드마다 저절로 맞는다)
func grass_deep() -> Color:
	return _shift(tile_top.darkened(0.15), 0.012, -0.03)


func grass_sun() -> Color:
	return _shift(tile_top.lightened(0.04), -0.028, -0.02)


func grass_dry() -> Color:
	return tile_top.lerp(tile_side.lightened(0.45), 0.55)


## 색상(h)을 조금 돌리고 채도를 더한다 — 무채색에 가까운 바닥(공장 · 우주)은 거의 그대로
static func _shift(c: Color, hue: float, sat: float) -> Color:
	var k: float = clampf(c.s * 2.0, 0.0, 1.0)
	return Color.from_hsv(fposmod(c.h + hue * k, 1.0), clampf(c.s + sat * k, 0.0, 1.0), c.v)


func dirt() -> Color:
	return tile_side


func foliage() -> Color:
	return _shift(tile_top.darkened(0.16), 0.02, 0.05)


func foliage_light() -> Color:
	return _shift(tile_top.lightened(0.06), -0.03, 0.06)


## (D-193) 바늘잎 — 둥근 나무보다 짙고 푸르다(숲이 한 덩어리로 뭉치지 않게)
func foliage_pine() -> Color:
	return _shift(tile_top.darkened(0.30), 0.055, 0.02)


func trunk() -> Color:
	return tile_side.darkened(0.28)


func rock() -> Color:
	return tile_side.lerp(Color("#A7AEB8"), 0.62)


func rock_dark() -> Color:
	return rock().darkened(0.22)


func wood() -> Color:
	return tile_side.lightened(0.1)


func flower() -> Color:
	return accent


func wall() -> Color:
	return Color("#FFF1DA")


func roof() -> Color:
	return accent.lerp(Color("#E8664A"), 0.55)


func cloud() -> Color:
	return WHITE_SOFT


func path() -> Color:
	return tile_side.lightened(0.42).lerp(Color("#FFE9C4"), 0.22)


## (D-193) 길 가장자리(풀과 만나는 곳)
func path_edge() -> Color:
	return path().darkened(0.10).lerp(tile_top, 0.16)


# ---------------------------------------------------------------- 재질 (공유)

## 정점 색 재질 하나(모든 소품·부품이 공유). 플랫 셰이딩은 메시의 면 법선이 만든다.
func vertex_material() -> StandardMaterial3D:
	if _vertex_material == null:
		_vertex_material = make_vertex_material(Color.WHITE)
	return _vertex_material


## 알베도 색 × 정점 색 재질 — 색을 바꿀 수 있는 부품(보코 몸 body_color)은 정점 색을 흰색으로 만들고 이 재질의 albedo를 바꾼다
static func make_vertex_material(albedo: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_color = albedo
	m.roughness = 0.92
	m.metallic_specular = 0.2
	return m


## 블롭 그림자(반투명 검정, α 0.25 — GAME_DESIGN §3.1·§9.4)
func shadow_material() -> StandardMaterial3D:
	if _shadow_material == null:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = SHADOW
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.no_depth_test = false
		_shadow_material = m
	return _shadow_material


## (D-193) 접지 그림자 재질 — 정점 알파로 가장자리가 옅어진다
func contact_material() -> StandardMaterial3D:
	if _contact_material == null:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.vertex_color_use_as_albedo = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_contact_material = m
	return _contact_material


func to_dict() -> Dictionary:
	return {"sky_top": sky_top, "sky_bottom": sky_bottom, "tile_top": tile_top, "tile_side": tile_side,
			"accent": accent, "fog": fog}


static func _pick(theme_palette: Dictionary, role: String) -> Color:
	var fallback: Color = Color(String(DEFAULT_THEME[role]))
	return to_color(theme_palette.get(role, null), fallback)
