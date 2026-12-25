class_name AutoFit
extends RefCounted
## 버튼·칩의 1줄 글자 맞춤(UI_UX_SPEC §9.1 `AutoFitLabel` — P3-V). 테마 글자 크기 100 %에서 85 %까지 2 px씩 줄여 1줄에 맞춘다.
## 85 %(아래로는 UX-R09 최소 22 px)에서도 넘치면 맞추지 못한 것으로 표시한다(meta &"autofit_ok" = false) — 말줄임(…)으로 숨기지 않는다.
## 화면 배치(제어 바·상단 바)는 needed_width()로 버튼 칸을 넓혀 85 % 글자가 들어가게 하고, 남는 칸(상태 칩·제목)이 줄어든다.
## 자동 번역 글자는 Node.atr()로 지금 언어의 문장을 잰다(키가 아니라 보이는 문장 — §9.2).

const META_OK: StringName = &"autofit_ok"
const META_SIZE: StringName = &"autofit_size"
const STEP_PX: int = 2
const KO_BREAK_AT_SPACES: String = "ko@lw=phrase"


## 그 컨트롤의 테마 글자 크기(덮어쓰기를 뺀 값)
static func base_size(c: Control) -> int:
	var had: bool = c.has_theme_font_size_override(&"font_size")
	var keep: int = c.get_theme_font_size(&"font_size") if had else 0
	if had:
		c.remove_theme_font_size_override(&"font_size")
	var base: int = c.get_theme_font_size(&"font_size")
	if had:
		c.add_theme_font_size_override(&"font_size", keep)
	return base


## 줄일 수 있는 가장 작은 크기 = 내림(85 %), 22 이상
static func min_size(base: int) -> int:
	return maxi(UiTokens.FONT_CAPTION, floori(float(base) * UiTokens.AUTOFIT_MIN_RATIO))


## 보이는 문장(자동 번역이면 지금 언어 — Node.atr)
static func shown_text(c: Control) -> String:
	var t: String = String(c.get(&"text"))
	return c.atr(t) if c.can_auto_translate() else t


static func text_width(c: Control, text: String, size: int) -> float:
	var font: Font = c.get_theme_font(&"font")
	if font == null or text.is_empty():
		return 0.0
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


## 버튼 안쪽에서 글자가 아닌 몫(스타일 좌우 여백 + 아이콘 + 아이콘·글자 간격)
static func chrome_width(b: Button) -> float:
	var box: StyleBox = b.get_theme_stylebox(&"normal")
	var w: float = box.get_margin(SIDE_LEFT) + box.get_margin(SIDE_RIGHT) if box != null else 0.0
	if b.icon != null:
		w += float(icon_width(b)) + float(b.get_theme_constant(&"h_separation"))
	return w


## 버튼 아이콘이 차지하는 너비(icon_max_width가 있으면 그 값까지)
static func icon_width(b: Button) -> int:
	if b.icon == null:
		return 0
	var max_w: int = b.get_theme_constant(&"icon_max_width")
	var w: int = b.icon.get_width()
	return mini(w, max_w) if max_w > 0 else w


## size 글자로 1줄에 넣는 데 필요한 버튼 너비
static func needed_width(b: Button, size: int) -> float:
	return chrome_width(b) + ceilf(text_width(b, shown_text(b), size))


## 85 % 글자로 넣는 데 필요한 너비(배치가 칸을 넓힐 때 — 이보다 좁으면 맞출 수 없다)
static func min_width(b: Button) -> float:
	return needed_width(b, min_size(base_size(b)))


## 지금 너비 b.size.x에 맞춘다. 맞으면 true. 고른 크기는 글자 크기 덮어쓰기(테마 크기면 덮어쓰기 없음)
static func fit_button(b: Button) -> bool:
	var base: int = base_size(b)
	var lo: int = min_size(base)
	var text: String = shown_text(b)
	var avail: float = b.size.x - chrome_width(b)
	var s: int = base
	var ok: bool = false
	while true:
		if text_width(b, text, s) <= avail + 0.5:
			ok = true
			break
		if s <= lo:
			break
		s = maxi(lo, s - STEP_PX)
	if s == base:
		b.remove_theme_font_size_override(&"font_size")
	else:
		b.add_theme_font_size_override(&"font_size", s)
	b.set_meta(META_OK, ok or text.is_empty())
	b.set_meta(META_SIZE, s)
	return ok or text.is_empty()


## 라벨(1줄) — width 안에 맞춘다. 라벨은 덮어쓰기 크기로만 줄인다
static func fit_label(l: Label, width: float) -> bool:
	var base: int = base_size(l)
	var lo: int = min_size(base)
	var text: String = shown_text(l)
	var s: int = base
	var ok: bool = false
	while true:
		if text_width(l, text, s) <= width + 0.5:
			ok = true
			break
		if s <= lo:
			break
		s = maxi(lo, s - STEP_PX)
	if s == base:
		l.remove_theme_font_size_override(&"font_size")
	else:
		l.add_theme_font_size_override(&"font_size", s)
	l.set_meta(META_OK, ok or text.is_empty())
	l.set_meta(META_SIZE, s)
	return ok or text.is_empty()


## (P4-FH D-090) 줄바꿈 라벨 — 너비 width에서 max_lines 줄 안에 들도록 테마 크기 100 %에서 85 %(≥ 22)까지 2 px씩 줄인다(1줄 맞춤과 같은 규칙).
## 줄 수 = 글꼴 여러 줄 크기(라벨과 같은 단어 끊기 — WORD_SMART)로 잰다(배치를 기다리지 않음). 맞으면 true, 85 %에서도 넘치면 false + meta autofit_ok = false.
## 말줄임으로 숨기지 않는다 — 넘치면 부르는 쪽이 칸을 넓히거나 줄을 늘린다
static func fit_wrapped_label(l: Label, width: float, max_lines: int) -> bool:
	var base: int = base_size(l)
	var lo: int = min_size(base)
	var text: String = shown_text(l)
	var s: int = base
	var ok: bool = false
	while true:
		if wrapped_lines(l, text, s, width) <= max_lines:
			ok = true
			break
		if s <= lo:
			break
		s = maxi(lo, s - STEP_PX)
	if s == base:
		l.remove_theme_font_size_override(&"font_size")
	else:
		l.add_theme_font_size_override(&"font_size", s)
	l.set_meta(META_OK, ok or text.is_empty())
	l.set_meta(META_SIZE, s)
	return ok or text.is_empty()


## 줄바꿈 규칙이 든 언어 표시(Control.language · TextParagraph). 엔진의 낱말 끊기(ICU)는 한글을 글자 사이에서도 끊는다("받았/어" · "눌/러 봐") — ICU의 구절 규칙(lw=phrase)을
## 고르면 띄어쓰기에서만 끊고, 한 낱말이 줄보다 길 때만 낱말 안에서 끊는다(WORD_SMART). 다른 언어는 "" = 엔진 기본(지금 언어).
## 출시 빌드에는 ICU 자료가 없어 엔진이 저절로 띄어쓰기에서만 끊는다 — 이것으로 개발 실행 · 시험 · 출시가 같은 모양이 된다
static func line_language() -> String:
	return KO_BREAK_AT_SPACES if TranslationServer.get_locale().begins_with("ko") else ""


## 글을 width 폭에서 size 크기로 줄바꿈하면 몇 줄인가(Label AUTOWRAP_WORD_SMART와 같은 끊기 깃발 · 같은 언어 규칙). 빈 글 = 0
static func wrapped_lines(c: Control, text: String, size: int, width: float) -> int:
	var font: Font = c.get_theme_font(&"font")
	if font == null or text.is_empty() or width <= 0.0:
		return 0
	var para := TextParagraph.new()
	para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	para.width = width
	para.add_string(text, font, size, line_language())
	return maxi(1, para.get_line_count())


## (P8-J · P8-M) 낱말 사이에서만 줄을 바꾼 글(엔진은 한글을 글자 사이에서도 끊는다 — "대장'이라 / 고"). 한 낱말이 폭보다 길면 그 낱말은 엔진 줄바꿈에 맡긴다
static func break_at_spaces(c: Control, line: String, width: float, size: int) -> String:
	var out: String = ""
	var row: String = ""
	for word: String in line.split(" ", false):
		var longer: String = word if row.is_empty() else row + " " + word
		if row.is_empty() or text_width(c, longer, size) <= width:
			row = longer
		else:
			out += row + "\n"
			row = word
	return out + row


## 라벨 n줄 높이(지금 글자 크기 — 덮어쓰기 포함). Godot Label과 같은 식: n × 글꼴 높이 + (n − 1) × line_spacing
static func label_height(l: Label, lines: int) -> float:
	var font: Font = l.get_theme_font(&"font")
	if font == null or lines <= 0:
		return 0.0
	var fs: int = l.get_theme_font_size(&"font_size")
	return float(lines) * font.get_height(fs) + float(lines - 1) * float(l.get_theme_constant(&"line_spacing"))


static func is_fit(c: Control) -> bool:
	return bool(c.get_meta(META_OK, true))
