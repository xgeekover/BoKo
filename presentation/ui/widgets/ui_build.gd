class_name UiBuild
extends RefCounted
## 화면 코드가 쓰는 작은 조립 도우미 — 색·크기 숫자는 UiTokens·Theme 타입 변형에서만 온다(UI_UX_SPEC §7.8).
## 글자는 언제나 **키**를 text에 둔다(자동 번역 — §9.2-1). 인수가 있는 문장은 LocText.
## (P6-AX) dim()·sky()는 테마 색 묶음(UiTokens.PALETTE_TYPE)을 따라간다 — 고대비면 모달 배경 = 검정 α 0.75(단색) · 메뉴 하늘 = 흰색(그라데이션 끔, §7.1).
##   테마가 없는 곳(시험이 홀로 띄운 화면)에서는 보통 토큰 값 그대로.


## 모달 배경(dim 토큰) — 테마가 바뀌면 색을 다시 읽는다
class ThemedDim:
	extends ColorRect

	func _init() -> void:
		color = UiTokens.DIM

	func _notification(what: int) -> void:
		if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_ENTER_TREE:
			if has_theme_color(&"dim", UiTokens.PALETTE_TYPE):
				color = get_theme_color(&"dim", UiTokens.PALETTE_TYPE)


## 메뉴 2D 하늘(sky.top → sky.bottom 세로 그라데이션) — 테마가 바뀌면 두 색을 다시 읽는다
class ThemedSky:
	extends TextureRect

	const CLOUDS: Array = [[0.24, 0.42, Color("#DCF1FF")], [0.19, 0.48, Color("#F2FAFF")]]   # [반지름(높이 비율), 아래로 내림(반지름 비율), 색(불투명 — 겹친 자리가 얼룩지지 않게)]

	var _gradient: Gradient = null

	func _init() -> void:
		_gradient = Gradient.new()
		_gradient.set_color(0, UiTokens.SKY_TOP)
		_gradient.set_color(1, UiTokens.SKY_BOTTOM)
		var tex := GradientTexture2D.new()
		tex.gradient = _gradient
		tex.fill_from = Vector2(0.5, 0.0)
		tex.fill_to = Vector2(0.5, 1.0)
		tex.width = 16
		tex.height = 256
		texture = tex

	func _notification(what: int) -> void:
		if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_ENTER_TREE:
			if has_theme_color(&"sky_top", UiTokens.PALETTE_TYPE):
				_gradient.set_color(0, get_theme_color(&"sky_top", UiTokens.PALETTE_TYPE))
				_gradient.set_color(1, get_theme_color(&"sky_bottom", UiTokens.PALETTE_TYPE))
				queue_redraw()

	## (그림 다듬기) 아래쪽의 옅은 구름 두 겹 — 빈 하늘색 판이 아니라 구름 위 화면으로. 고대비 = 없음(흰 하늘에 흰 구름이라 그리지 않는다)
	func _draw() -> void:
		if _gradient.get_color(0) == _gradient.get_color(1):
			return
		for layer: int in range(CLOUDS.size()):
			var r: float = size.y * float(CLOUDS[layer][0])
			draw_rect(Rect2(0.0, size.y - r * 0.2, size.x, r * 0.2), CLOUDS[layer][2])          # 구름 사이 틈으로 뒤 하늘이 비치지 않게
			var n: int = ceili(size.x / (r * 1.25)) + 2
			for i: int in range(n):
				var grow: float = 0.72 + 0.28 * absf(sin(float(i) * 2.1 + float(layer) * 1.3))
				draw_circle(Vector2(r * 1.25 * (float(i) - 0.4 * float(layer)), size.y + r * float(CLOUDS[layer][1])), r * grow, CLOUDS[layer][2], true, -1.0, true)

	## 지금 위·아래 색(시험·진단)
	func colors() -> Array[Color]:
		return [_gradient.get_color(0), _gradient.get_color(1)]


static func label(key: String, variation: StringName = &"BodyLabel") -> Label:
	var l := Label.new()
	l.text = key
	l.theme_type_variation = variation
	return l


static func wrap_label(key: String, variation: StringName = &"BodyLabel", width: float = 0.0) -> Label:
	var l: Label = label(key, variation)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if width > 0.0:
		l.custom_minimum_size.x = width
	return l


static func loc_text(key: String, args: Dictionary, variation: StringName = &"CaptionLabel") -> LocText:
	var l := LocText.new()
	l.theme_type_variation = variation
	l.set_key(key, args)
	return l


static func button(key: String, variation: StringName = &"SecondaryButton", min_size: Vector2 = Vector2.ZERO) -> Button:
	var b := Button.new()
	b.text = key
	b.theme_type_variation = variation
	b.custom_minimum_size = Vector2(maxf(min_size.x, float(UiTokens.TARGET_MIN)), maxf(min_size.y, float(UiTokens.TARGET_MIN)))
	b.focus_mode = Control.FOCUS_ALL
	return b


static func vbox(separation: int = UiTokens.GAP_M) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", separation)
	return v


static func hbox(separation: int = UiTokens.GAP_M) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", separation)
	return h


static func full_rect(c: Control) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c


## 모달 배경 50% 어둡게(UI_UX_SPEC §2.3-2) — 아래 화면 입력을 막는다. 고대비 = 검정 α 0.75(테마 색 묶음).
static func dim() -> ColorRect:
	var r := ThemedDim.new()
	full_rect(r)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	return r


## 메뉴 2D 하늘 그라데이션(sky.top → sky.bottom, §7.1). 고대비 = 흰색(그라데이션 끔 — 테마 색 묶음)
static func sky() -> TextureRect:
	var r := ThemedSky.new()
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	full_rect(r)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## 가운데 정렬 상자(모달 카드 등)
static func centered(child: Control) -> CenterContainer:
	var c := CenterContainer.new()
	full_rect(c)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(child)
	return c


## (P4-U) 버튼 아이콘(UI_UX_SPEC §1.5 아이콘 + 글 · UX-R07: 64 px 버튼 → 40, 88 px 버튼 → 48). 아이콘 SVG는 svg/scale 2.0(96 px)이라
## icon_max_width로 크기를 묶는다(묶지 않으면 버튼이 96 px 아이콘 높이로 커진다). 없는 아이콘이면 아무것도 하지 않는다. 붙였으면 true
## (BUG-0113) 이름에 폴더가 있으면(`editor/trash` · `cosmetics/hat_explorer`) assets/ui/icons/ 아래 그 폴더의 그림 — 같은 일에는 이미 있는 그림을 쓴다
## (한 그림 = 한 뜻). 모든 단추에 그림(REQ-UI-012 Must)은 tests/integration/ui/test_button_icons.gd가 화면을 돌며 지킨다.
const COSMETIC_PICTURES: String = "res://assets/ui/cosmetics/"
const CORE_COSMETIC_PREFIX: String = "core.cos_"
const ICON_ROOT: String = "res://assets/ui/icons/"
const UI_ICON_DIR: String = "res://assets/ui/icons/ui/"


static func set_icon(b: Button, icon_name: String, max_width: int = 40) -> bool:
	if b == null or icon_name.is_empty():
		return false
	var path: String = (ICON_ROOT if icon_name.contains("/") else UI_ICON_DIR) + icon_name + ".svg"
	if not ResourceLoader.exists(path):
		return false
	b.icon = load(path) as Texture2D
	b.add_theme_constant_override("icon_max_width", max_width)
	return true


## 꾸미기 · 업적 정의의 아이콘 → res:// 경로. Core 정의는 이미 res:// 그대로, **섬(모듈)이 가진 정의는 모듈 루트 기준 상대 경로**
## (`assets/ui/cos_hat_leaf.png` — DATA_MODEL §1.6)라 AssetLoaderPort로 푼다. 풀지 않고 쓰면 그림이 조용히 비었다(섬 완료 모자 · 배지).
static func def_icon_path(services: AppServices, def_id: StringName, ref: String) -> String:
	if ref.is_empty() or ref.begins_with("res://"):
		return ref
	if services == null or services.assets == null or services.worlds == null:
		return ""
	var w: RegisteredWorld = services.worlds.get_world(StringName(Ids.namespace_of(String(def_id))))
	return services.assets.resolve(ref, w.root) if w != null else ""


## (D-193 검토) 꾸미기 목록 그림(옷장 타일 · 보상 카드) = 입는 3D 물건을 그대로 찍은 PNG(tests/unit/presentation/procedural/preview/bake_cosmetic_pictures.gd) — 그림과 물건이 어긋나지 않는다.
## Core 꾸미기 = assets/ui/cosmetics/<이름>.png(없으면 카탈로그 아이콘), 모듈 꾸미기 = 그 모듈의 icon. 단추에 쓰는 작은 그림(칸 단추 등)은 전처럼 SVG 아이콘
static func cosmetic_picture_path(services: AppServices, def: CosmeticDefinition) -> String:
	var id: String = String(def.cosmetic_id)
	if id.begins_with(CORE_COSMETIC_PREFIX):
		var path: String = COSMETIC_PICTURES + id.trim_prefix(CORE_COSMETIC_PREFIX) + ".png"
		if ResourceLoader.exists(path):
			return path
	return def_icon_path(services, def.cosmetic_id, def.icon)


## (P8-M — UI_UX_SPEC §4.1 "월드 아이콘" · WF-03 `map.icon`) 그 섬의 그림(world.json `map.icon`, 없으면 manifest `thumbnail` — DATA_MODEL §8.2) — 모듈 상대 경로를
## def_icon_path와 같은 길(AssetLoaderPort)로 푼다. 그림(256)을 놓는 크기 px의 두 배로 미리 줄여 준다(그대로 28 ~ 48 px에 그리면 가장자리가 부서진다).
## 섬을 모르거나 그림이 없거나 못 읽으면 null — 부르는 쪽은 예전 섬 그림을 둔다. 부를 때마다 새로 만든다(섬이 바뀔 때만 부른다)
static func world_icon(services: AppServices, world_id: StringName, px: float) -> Texture2D:
	if services == null or services.assets == null or services.worlds == null:
		return null
	var w: RegisteredWorld = services.worlds.get_world(world_id)
	if w == null or w.manifest == null:
		return null
	var ref: String = w.world.map_icon if w.world != null and not w.world.map_icon.is_empty() else w.manifest.thumbnail
	var path: String = services.assets.resolve(ref, w.root) if not ref.is_empty() else ""
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var full: Texture2D = services.assets.load_now(path, &"core") as Texture2D
	var img: Image = full.get_image() if full != null else null
	if img == null or img.is_empty():
		return full
	if img.is_compressed() and img.decompress() != OK:
		return full
	var k: float = px * 2.0 / float(maxi(img.get_width(), img.get_height()))
	if k >= 1.0:
		return full
	img.resize(maxi(1, roundi(img.get_width() * k)), maxi(1, roundi(img.get_height() * k)), Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(img)
