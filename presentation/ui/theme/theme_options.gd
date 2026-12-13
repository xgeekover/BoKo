class_name ThemeOptions
extends RefCounted
## ThemeFactory.build()의 선택(UI_UX_SPEC §7.8 `theme_options.gd`): 글자 크기(`accessibility.text_size` — normal 1.0 · large 1.2, P3-V) ·
## 고대비(`accessibility.high_contrast` — §7.1 고대비 토큰 값, P6-AX). UI 배율은 Theme이 아니라 루트 Window.content_scale_factor(§4.2 — UIManager).

var text_scale: float = 1.0
var high_contrast: bool = false


static func for_text_size(text_size: String) -> ThemeOptions:
	var o := ThemeOptions.new()
	o.text_scale = UiTokens.TEXT_LARGE_SCALE if text_size == "large" else 1.0
	return o


## 설정 두 값(accessibility.text_size · accessibility.high_contrast)으로
static func for_settings(text_size: String, high_contrast: bool) -> ThemeOptions:
	var o: ThemeOptions = for_text_size(text_size)
	o.high_contrast = high_contrast
	return o


## §7.4 "large는 ×1.2 후 2 px 단위로 반올림"(normal은 그대로)
func font_size(base: int) -> int:
	if is_equal_approx(text_scale, 1.0):
		return base
	return roundi(float(base) * text_scale / 2.0) * 2


## 색 토큰 하나(UiTokens.palette 이름 — 예: &"ink") — 이 선택(고대비 여부)의 값
func color(token: StringName) -> Color:
	return UiTokens.palette(high_contrast).get(token, UiTokens.INK) as Color


## 같은 테마를 만드는 선택인가(UIManager가 같으면 테마를 다시 굽지 않는다)
func same_as(other: ThemeOptions) -> bool:
	return other != null and is_equal_approx(text_scale, other.text_scale) and high_contrast == other.high_contrast
