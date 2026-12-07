extends GdUnitTestSuite
## 영역 제목(팔레트 "블록" `core.ui.palette.title` · 프로그램 "내 코드" `core.ui.program.title`)이 잘리지 않는다 — UI_UX_SPEC §9.1(말줄임 금지,
## 1줄은 85 %까지 줄여 맞춤). 계획 ID 없음(P3-F — P3-V UX-A03이 창에서 찾은 잘림의 headless 대응 확인, Queen 후속 지시).
## 행렬: 언어 ko·en·xx(의사 로케일 — en에서 만듦) × 글자 normal·large(테마 ×1.2) × 1920×1080(Regular) · 1280×720(UI 배율 1.5 → Compact).
## 판정(P3-V UX-A03 `text_overflow`와 같은 기준): 1줄(clip) 라벨 = 보이는 문장 폭 ≤ 라벨 폭, 줄바꿈 라벨 = 보이는 줄 ≥ 전체 줄. + 말줄임 없음 ·
## 글자 ≥ 테마 크기의 85 %(≥ 22) · 제목이 자기 영역 사각형 안. ko·en은 모든 크기에서 **1줄**이어야 한다(줄바꿈은 xx 길이 스트레스용 마지막 수단).
## 실물: BlockEditor·실제 ko/en 카탈로그 + 의사 로케일 xx(LocalizationManager) · ThemeFactory(large = 글자 크기 ×1.2 — P3-V ThemeOptions와 같은 식).

const D := preload("res://tests/unit/presentation/editor_blocks/editor_driver.gd")
const PALETTE: Dictionary = {"blocks": ["move_forward", "turn_right", "jump", "repeat_times", "if", "sense_blocked"]}
const EPS: float = 0.5

var _d: D = null


func after_test() -> void:
	if _d != null:
		await _d.close()
		_d = null


## 맞춤 라벨 하나의 문제 줄(P3-V UX-A03 `text_overflow`와 같은 기준 + 85 % 하한·말줄임 없음·영역 안)
## scrolled = 스크롤 안 항목(팔레트 타일·묶음 머리) — 세로는 스크롤로 가려질 수 있으니 가로만 본다
func _problems(l: BlockView.FitLabel, area: Control, where: String, max_lines_ok: int, scrolled: bool = false) -> PackedStringArray:
	var out := PackedStringArray()
	if l == null or not l.is_visible_in_tree():
		out.append("%s: label missing or hidden" % where)
		return out
	var px: int = l.get_theme_font_size(&"font_size")
	if l.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING:
		out.append("%s: ellipsis/trim enabled" % where)
	if px < l.min_size(l.base_size()):
		out.append("%s: font %d < 85 %% of %d" % [where, px, l.base_size()])
	if l.autowrap_mode == TextServer.AUTOWRAP_OFF:
		if l.shown_width() > l.size.x + EPS:                   # 1줄(clip) = 글 폭 ≤ 칸 폭 · 띄어쓰기 2줄 = 긴 줄 ≤ 칸 폭
			out.append("%s: text %.0f > %.0f px (%s, %d px)" % [where, l.shown_width(), l.size.x, l.text.replace("\n", "⏎"), px])
		if l.text.split("\n").size() > max_lines_ok:
			out.append("%s: %d lines (allowed %d) — %s" % [where, l.text.split("\n").size(), max_lines_ok, l.text.replace("\n", "⏎")])
	else:
		if max_lines_ok < 9:
			out.append("%s: falls back to word wrap (%s) — ko/en must fit without it" % [where, l.text])
		if l.get_visible_line_count() < l.get_line_count():
			out.append("%s: shows %d of %d lines" % [where, l.get_visible_line_count(), l.get_line_count()])
	var ar: Rect2 = area.get_global_rect().grow(EPS)
	var lr: Rect2 = l.get_global_rect()
	var inside: bool = (lr.position.x >= ar.position.x and lr.end.x <= ar.end.x) if scrolled else ar.encloses(lr)
	if not inside:
		out.append("%s: %s outside its area %s" % [where, lr, area.get_global_rect()])
	return out


func _check(compact: bool) -> void:
	var problems: Array = []
	var widths: Array[String] = []
	for loc: String in ["ko", "en", "xx"]:
		for large: bool in [false, true]:
			_d = D.new()
			await _d.open(self, PALETTE, {}, loc, large, compact)
			await _d.frames(6)
			assert_bool(_d.editor.is_compact()).override_failure_message("layout mode").is_equal(compact)
			var where: String = "%s/%s/%s" % ["1280x720" if compact else "1920x1080", loc, "large" if large else "normal"]
			var ed: BlockEditor = _d.editor
			var stress: bool = loc == "xx"                     # 의사 로케일: 줄바꿈(마지막 수단)도 허용 — 단 잘림·영역 밖은 안 됨
			var pal: BlockView.FitLabel = ed.palette_view.title_label()
			var prog: BlockView.FitLabel = ed.program_area.title_label()
			problems.append_array(Array(_problems(pal, ed.palette_view, where + " palette title", 9 if stress else 1)))
			problems.append_array(Array(_problems(prog, ed.program_area, where + " program title", 9 if stress else 1)))
			for t: BlockView.Part in ed.palette_view.tiles:          # 타일 이름(Compact 2줄 허용 §9.1) — 타일이 팔레트보다 넓어지지 않게
				var nm: BlockView.FitLabel = t.find_child("Name", false, false) as BlockView.FitLabel
				problems.append_array(Array(_problems(nm, t, "%s tile %s" % [where, String(t.block_id)], 9 if stress else (2 if compact else 1),
						true)))
				var tr_: Rect2 = t.get_global_rect()
				var pr: Rect2 = ed.palette_view.get_global_rect()
				if tr_.position.x < pr.position.x - EPS or tr_.end.x > pr.end.x + EPS:
					problems.append("%s tile %s %s wider than the palette %s" % [where, String(t.block_id), tr_, pr])
			for g: Node in ed.palette_view.find_children("Group_*", "", true, false):
				var gl: BlockView.FitLabel = (g as Node).find_child("Name", false, false) as BlockView.FitLabel
				problems.append_array(Array(_problems(gl, ed.palette_view, "%s %s" % [where, g.name], 9 if stress else 2, true)))
			for a: Control in [ed.palette_view, ed.program_area]:
				if not ed.get_global_rect().grow(EPS).encloses(a.get_global_rect()):
					problems.append("%s: %s %s outside the editor %s" % [where, a.name, a.get_global_rect(), ed.get_global_rect()])
			widths.append("%s palette %.0f/%.0f@%d(%d) program %.0f/%.0f@%d(%d)" % [where, pal.shown_width(), pal.size.x,
					pal.get_theme_font_size(&"font_size"), pal.lines_used, prog.shown_width(), prog.size.x,
					prog.get_theme_font_size(&"font_size"), prog.lines_used])
			await _d.close()
			_d = null
	print("TITLE_FIT ", " | ".join(widths))
	assert_array(problems).override_failure_message("\n".join(PackedStringArray(problems))).is_empty()


## 1920×1080(Regular — 팔레트 272) — ko·en·xx × normal·large
func test_titles_fit_regular_1920x1080() -> void:
	await _check(false)


## 1280×720(UI 배율 1.5 → 논리 1280×720, Compact — 팔레트 200: P3-V UX-A03이 en 75 > 48 px로 잡은 곳)
func test_titles_fit_compact_1280x720() -> void:
	await _check(true)
