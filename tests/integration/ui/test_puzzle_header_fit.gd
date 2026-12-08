extends GdUnitTestSuite
## (P4-R — 계획 ID 없음, Queen D-079 D-Q1 · UI_UX_SPEC §5.8·§4.4·§11.2 UX-A01·A03) 프로그램 영역 머리줄이 영역 안에 다 들어오는가 — **headless 배치 계산 몫**.
## 결함 D-Q1(P4-D N-D01): 의사 로케일 xx에서 블록 수 칩 글이 1.4배 길어져 머리줄을 넓히고 ↷가 프로그램 영역 밖으로 **다** 밀렸다(Compact 3창 +
##   1920 창 배율 1.25·1.5, 8상태 — 창 시험 test_puzzle_layout_windowed.gd 208줄). 제품 고침 = 머리줄 폭 상한(ProgramAreaView.fit_header) +
##   칩이 상한을 넘으면 🧩 + 숫자 꼴(BlockCounter.set_max_width). 창 시험은 그리기가 필요하지만(잠긴 화면 = "창 실행 대기"), 배치 계산은
##   그리기와 무관하다 — 그래서 같은 조합(C-11: 창 7 × UI 배율 3 × 언어 ko·en·xx × 글자 크기 2)을 headless로 화면 노드 크기만 바꿔 잰다
##   (test_puzzle_layout.gd run_matrix와 같은 방법).
## 판정(조합마다): ① 머리줄의 누를 것(기록하기·↶·↷)이 영역 사각형 안에 **다**(UX-A01 머리줄 단언 — test_screen_hit_areas.gd header_outside_area)
##   ② 넘겨 볼 수 없는 영역에 다 가려진 누를 것 0(ui_check.gd clipped_away_problems — 창 시험 결함 대기 줄과 같은 규칙) ③ 머리줄 최소 폭 ≤ 영역 안쪽 폭.
##   칩 상태 = 견본 그대로(한도 없음 "🧩 블록 n") · 한도 12에서 12/12(🔒 — 가장 넓은 글자 꼴) · 13/12("!") × 편집 잠금(실행 중 🔒 칩) 끔·켬.
## 변이(메모 PHASE4_NOTES_R §3): fit_header가 상한을 주지 않게 바꾸면 ① ② 가 xx 줄로 실패한다.
## **실물**: 셸(App.boot·UIManager·테마 교체·글꼴·Core 카탈로그·의사 로케일 xx)·CodingEditorScreen·BlockEditor·ProgramAreaView·BlockCounter·PuzzleStage.
## **대역**: TestServices(ShellFixture 기본)·RecordingRig·BoardFixtures 견본 스테이지(test_puzzle_layout.gd sample_session).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Layout = preload("res://tests/integration/ui/test_puzzle_layout.gd")
const HitAreas = preload("res://tests/integration/ui/test_screen_hit_areas.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
## 칩 상태: [used, max(null = 한도 없음)]
const COUNTS: Array = [[3, null], [12, 12], [13, 12]]

var _sh: ShellFixture = null


func after_test() -> void:
	if _sh != null:
		_sh.ui().apply_text_size("normal")
		_sh.services.localization.set_locale("ko")
		await _sh.close()
		assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()
		_sh = null


func _open() -> CodingEditorScreen:
	_sh = ShellFixture.new()
	await _sh.open(self)
	assert_bool(_sh.services.localization.register_pseudo_locale().ok).is_true()
	Layout.register_sample_catalogs(_sh.services)
	var screen: CodingEditorScreen = Layout.open_screen(_sh, Layout.sample_session())
	await _sh.frames(3)
	return screen


## 머리줄 문제 줄(빈 = 통과)
static func header_problems(screen: CodingEditorScreen, where: String) -> PackedStringArray:
	var out := PackedStringArray()
	out.append_array(PackedStringArray(HitAreas.header_outside_area(screen, where)))
	out.append_array(UiCheck.clipped_away_problems(screen, where))
	var area: ProgramAreaView = screen.editor.program_area
	var header: Control = area.get_node_or_null(^"Column/Header") as Control
	if header != null:
		var inner: float = area.size.x - 24.0
		var need: float = header.get_combined_minimum_size().x
		if need > inner + UiCheck.EPS:
			out.append("%s: program header needs %.0f px but the area gives %.0f px" % [where, need, inner])
	return out


## 조합 전부(창 7 × 배율 3 × 언어 3 × 글자 크기 2) × 칩 상태 3 × 잠금 2 — 머리줄이 영역 안에 다 들어온다
func test_program_header_fits_every_combination() -> void:
	var screen: CodingEditorScreen = await _open()
	var area: ProgramAreaView = screen.editor.program_area
	var problems: Array = []
	var numbers_only: Dictionary = {}          # 언어 → 숫자 꼴이 쓰인 조합 수
	var checked: Array[int] = [0]
	var visit := func(where: String, s: CodingEditorScreen, lang: String) -> void:
		for locked: bool in [false, true]:
			s.editor.set_locked(locked)
			for cnt: Array in COUNTS:
				area.set_counts(int(cnt[0]), cnt[1])
				await _sh.frames(1)
				var tag: String = "%s/%s/%d-%s" % [where, "locked" if locked else "open", int(cnt[0]), str(cnt[1])]
				problems.append_array(Array(header_problems(s, tag)))
				if area.counter.is_numbers_only():
					numbers_only[lang] = int(numbers_only.get(lang, 0)) + 1
				checked[0] += 1
		s.editor.set_locked(false)
	var n: int = await Layout.run_matrix(_sh, screen, ["ready"] as Array[String], visit)
	assert_int(n).is_equal(Layout.WINDOWS.size() * Layout.UI_SCALES.size() * Layout.LANGS.size() * Layout.TEXT_SIZES.size())
	assert_int(checked[0]).is_equal(n * COUNTS.size() * 2)
	print("HEADER_FIT checked=%d numbers_only=%s" % [checked[0], str(numbers_only)])
	Layout.report_problems(problems)
	assert_array(problems).override_failure_message(Layout.summary(problems)).is_empty()
	# 고침이 실제로 일했다: xx에서는 숫자 꼴이 쓰였다(상한이 없던 때 ↷가 밀린 바로 그 조합)
	assert_int(int(numbers_only.get("xx", 0))).override_failure_message("xx never needed the numbers-only chip — the cap did not bite").is_greater(0)


## 칩 꼴 고르기(단위): 상한 안이면 글자 꼴(아이에게 보이는 말), 넘으면 🧩 + 숫자 — 상한을 풀면 다시 글자 꼴. 숫자 꼴 폭은 상한 안
func test_counter_form_follows_the_cap() -> void:
	var screen: CodingEditorScreen = await _open()
	var c: BlockCounter = screen.editor.program_area.counter
	c.set_max_width(-1.0)
	c.set_counts(7, 12)
	await _sh.frames(1)
	assert_bool(c.is_numbers_only()).is_false()
	var full: float = c.text_form_width()
	c.set_max_width(full - 1.0)
	await _sh.frames(1)
	assert_bool(c.is_numbers_only()).is_true()
	assert_float(c.get_combined_minimum_size().x).is_less_equal(full - 1.0)
	c.set_max_width(full + 1.0)
	await _sh.frames(1)
	assert_bool(c.is_numbers_only()).is_false()
	# ko·en Compact 1280×720 기본(실행 전, 한도 있음) = 글자 꼴 그대로 — 고침은 넘칠 때만 바꾼다
	screen.set_anchors_preset(Control.PRESET_TOP_LEFT)
	screen.position = Vector2.ZERO
	screen.size = Layout.logical_size(Vector2i(1280, 720), 0.0)
	for lang: String in ["ko", "en"]:
		_sh.services.localization.set_locale(lang)
		c.set_counts(7, 12)
		await _sh.frames(2)
		assert_bool(c.is_numbers_only()).override_failure_message("%s Compact uses the numbers-only chip" % lang).is_false()
