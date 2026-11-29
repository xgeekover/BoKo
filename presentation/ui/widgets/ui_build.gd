class_name UiBuild
extends RefCounted
## 화면 코드가 쓰는 작은 조립 도우미 — 색·크기 숫자는 UiTokens·Theme 타입 변형에서만 온다(UI_UX_SPEC §7.8).
## 글자는 언제나 **키**를 text에 둔다(자동 번역 — §9.2-1). 인수가 있는 문장은 LocText.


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


## 모달 배경 50% 어둡게(UI_UX_SPEC §2.3-2) — 아래 화면 입력을 막는다.
static func dim() -> ColorRect:
	var r := ColorRect.new()
	r.color = UiTokens.DIM
	full_rect(r)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	return r


## 메뉴 2D 하늘 그라데이션(sky.top → sky.bottom, §7.1)
static func sky() -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, UiTokens.SKY_TOP)
	g.set_color(1, UiTokens.SKY_BOTTOM)
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	tex.width = 16
	tex.height = 256
	var r := TextureRect.new()
	r.texture = tex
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
