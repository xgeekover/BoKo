class_name ThemeOptions
extends RefCounted
## ThemeFactory.build()의 선택(UI_UX_SPEC §7.8 `theme_options.gd`). P3-V: 글자 크기(`accessibility.text_size` — normal 1.0 · large 1.2)만.
## 고대비(`accessibility.high_contrast` — §7.1 고대비 모드)는 P4(ThemeOptions 정본 항목이지만 아직 테마가 쓰지 않으므로 필드를 두지 않는다).
## UI 배율은 Theme이 아니라 루트 Window.content_scale_factor(§4.2 — UIManager).

var text_scale: float = 1.0


static func for_text_size(text_size: String) -> ThemeOptions:
	var o := ThemeOptions.new()
	o.text_scale = UiTokens.TEXT_LARGE_SCALE if text_size == "large" else 1.0
	return o


## §7.4 "large는 ×1.2 후 2 px 단위로 반올림"(normal은 그대로)
func font_size(base: int) -> int:
	if is_equal_approx(text_scale, 1.0):
		return base
	return roundi(float(base) * text_scale / 2.0) * 2
