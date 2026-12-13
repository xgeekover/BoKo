extends GdUnitTestSuite
## (P6-F1 — Phase 6 단계 6 수정, Core 0.3.1 PATCH · 계획 ID 없음 — 결함 회귀) BUG-0073(CD-P6-11 · Queen D-118 Q-D-2): Compact 1280 퍼즐 제어 바가
## 의사 로캘 xx(UI_UX_SPEC L-4 — 글 40 % 길게) · 큰 글자에서도 화면 안에 — 넘치면 마지막 단계(줄임표)에서 단추 칸을 정본 쪽으로 되돌리고 글 끝을 …로.
## 상태 칩은 최소 너비 이상 · 모든 단추가 바 안(0 ≤ x · 오른쪽 끝 ≤ 1280 − 여백) · 단추 사이 16 px 그대로. ko 보통 글자는 이 단계를 쓰지 않는다(맞춤 그대로).
## **실물**: ControlBar · ThemeFactory(글자 크기 1.25배 — 편집기 시험 도우미 scaled_theme) · Core 번역 카탈로그 + 의사 로캘 등록(LocalizationService).
## **대역**: TestServices(real_catalogs) — 편집기 시험 도우미(editor_driver.gd).

const D := preload("res://tests/unit/presentation/editor_blocks/editor_driver.gd")
const PALETTE: Dictionary = {"blocks": ["move_forward", "turn_right"]}
const WIDTH: float = 1280.0
const STATES: Array[ControlBar.UiState] = [ControlBar.UiState.READY, ControlBar.UiState.RUNNING, ControlBar.UiState.STEP_MODE,
		ControlBar.UiState.STEP_BUSY, ControlBar.UiState.ENDING, ControlBar.UiState.STOPPED, ControlBar.UiState.FAILED,
		ControlBar.UiState.SUCCEEDED, ControlBar.UiState.EXPLORED]

var _d: D = null


func before_test() -> void:
	_d = D.new()


func after_test() -> void:
	if _d.suite != null:
		await _d.close()
	_d = null


func _bar() -> ControlBar:
	var bar := ControlBar.new()
	_d.root.add_child(bar)
	bar.apply_layout("compact", WIDTH)
	return bar


## 바 안의 누를 것(보이는 단추)이 모두 0..WIDTH 안 · 이웃 단추 사이 ≥ 16 — 문제 줄
static func _outside(bar: ControlBar, where: String) -> PackedStringArray:
	var out := PackedStringArray()
	var row: Array[Control] = []
	for b: Button in [bar.run_button, bar.step_button, bar.stop_button, bar.reset_button, bar.speed_button]:
		row.append(b)
	row.append(bar.status_chip)
	if bar.warnings_button.visible:
		row.append(bar.warnings_button)
	row.append(bar.hint_button)
	for i: int in range(row.size()):
		var c: Control = row[i]
		var r := Rect2(c.position, c.size)
		if r.position.x < -0.5 or r.end.x > WIDTH + 0.5:
			out.append("%s: %s [%.0f..%.0f] leaves the %d px bar" % [where, c.name, r.position.x, r.end.x, int(WIDTH)])
		if i > 0:
			var prev: Control = row[i - 1]
			var gap: float = c.position.x - (prev.position.x + prev.size.x)
			if gap < float(ControlBar.GAP) - 0.5:
				out.append("%s: gap %s→%s %.0f < %d" % [where, prev.name, c.name, gap, ControlBar.GAP])
	if bar.status_chip.size.x < float(ControlBar.CHIP_MIN["compact"]) - 0.5:
		out.append("%s: status chip %.0f < %d" % [where, bar.status_chip.size.x, int(ControlBar.CHIP_MIN["compact"])])
	return out


## @test-id BUG-0073
## xx · 큰 글자 · Compact 1280: 상태 9개 모두 바 안(옛 「힌트」 오른쪽 끝 1296) · 줄임표 단계를 씀 · 잘린 단추는 줄임표.
## 변이: 줄임표 단계 끔(넓힌 칸 그대로) → 「힌트」가 1280 밖
func test_compact_bar_stays_on_screen_with_long_text_and_large_letters() -> void:
	await _d.open(self, PALETTE, {}, "xx", true, false)
	var bar: ControlBar = _bar()
	await _d.frames(2)
	var problems := PackedStringArray()
	var squeezed: int = 0
	for st: ControlBar.UiState in STATES:
		bar.show_state(st)
		bar.relayout()
		await _d.frames(1)
		problems.append_array(_outside(bar, "xx/large/%s" % ControlBar.UiState.keys()[st]))
		if bar.is_squeezed():
			squeezed += 1
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()
	assert_int(squeezed).override_failure_message("xx · large never needed the ellipsis step — the test lost its case").is_greater(0)
	assert_int(bar.hint_button.text_overrun_behavior).is_equal(TextServer.OVERRUN_TRIM_ELLIPSIS)
	assert_bool(bar.hint_button.clip_text).is_true()
	bar.queue_free()


## (BUG-0073 짝 — 결함 태그는 위 xx 시험 하나: R2 "한 ID = 한 함수")
## ko 보통 글자 Compact 1280 = 줄임표 단계 없음 · 맞춤 그대로(is_layout_ok) · 바 안
func test_compact_bar_in_korean_keeps_full_labels() -> void:
	await _d.open(self, PALETTE, {}, "ko", false, false)
	var bar: ControlBar = _bar()
	await _d.frames(2)
	for st: ControlBar.UiState in STATES:
		bar.show_state(st)
		bar.relayout()
		await _d.frames(1)
		var where: String = "ko/normal/%s" % ControlBar.UiState.keys()[st]
		assert_bool(bar.is_squeezed()).override_failure_message(where + " used the ellipsis step").is_false()
		assert_bool(bar.is_layout_ok()).override_failure_message(where + " labels do not fit").is_true()
		assert_array(Array(_outside(bar, where))).is_empty()
	bar.queue_free()
