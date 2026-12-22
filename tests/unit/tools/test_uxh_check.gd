extends GdUnitTestSuite
## AUTO-UXH 검출기 `tools/development/uxh_check.gd`(UX-H 객관 몫 — UI_UX_SPEC §11.1, Queen D-052·D-073) — 계획 표 밖 회귀 시험(ID 없음), headless C6.
## 검출기마다 **일부러 넣은 고장**을 잡는지(판별력)와 고장 없는 견본이 조용한지를 손으로 만든 나무·값으로 보인다:
##   H02 자리 어긋남(40 px) · 구역 밖 / H05 아무것도 안 바뀌는 행 · 숨은 노드만 바뀌는 행 / H07 회색조로 같은 두 색 + 같은 표지 /
##   H10 URL·결제·광고·계정·압박 낱말 · LinkButton · [url] / H13 큰 글자에서 넘겨 볼 수 없는 영역 밖으로 밀린 단추.
## 그리고 **지금 있는 실제 화면·글**에 한 번(실행 기록): H10 Core 카탈로그 전체 · H02·H13 실제 셸 화면 순회
## (screen_tour.gd — UIManager 화면 표 전부 + 퍼즐 4상태, Compact 1280×720 · ko·en).
## **(P4-I2 — P4-D CR-D3 · D-052) 실제 W1 실행**(파일 아래 "실제 W1 실행" 절 — ID 없음): H05 §6.14 피드백 표 행마다 · H07 실제 성공/실패/잠김 표지 ·
## H02·H10·H13 실제 W1 화면. 결과 = 표준 출력 `UXH …` 줄(행마다 PASS / FAIL / HUMAN = 사람 확인 요청).
## **(P4-FT — Queen D-086 · 반박 검토 RB-06)** H13의 고대비 조합은 고대비가 테마에 닿을 때만 판정한다(테마 색 서명이 같으면 `UXH H13 NOT_JUDGED`
## 줄 — 판정 불가, 통과로 세지 않음). **(P6-D — CR-AX-6)** P6 고대비 모드(UI_UX_SPEC §7.1 — P6-AX)가 테마에 닿아 이제 8조합 모두 판정된다
## (`contrast_live` 참 — NOT_JUDGED 0). 실제 화면 순회(screen_tour)는 P4-I2부터 실제 W1 흐름 + 견본 W2 데이터로 연다(RB-05 — 변이 R33·R34를 잡음).
## **(P6-D — 브리프 §3 4)** 실제 화면 순회 H13은 언어 ko·en·**xx**(의사 로캘) × 조합 8마다 **숫자 보고 줄** `UXH H13_NUM`(글자 대비 최소·미달 ·
## 글 잘림 · 포커스 링 두께·대비 최소·미달 — uxh_check `h13_numbers`)을 낸다. 판정 = 아래 시험 머리 주석.
## **실물**: 검출기 정적 함수 · 실제 셸(ShellFixture·P4Shell — App.boot·UIManager·SceneManager·화면·테마·Core 카탈로그·실제 W1 모듈·실제 실행 엔진).
## **대역**: 셸 기본 TestServices(FakeClock·FakePlatform·InMemorySaveStorage·MemoryLogSink) · 퍼즐 상태의 RecordingRig·BoardFixtures 견본(screen_tour.gd와
## 같음) · 잠긴 W1 스테이지 행의 RecordingRig(screen_tour와 같은 길) · 월드맵 잠김 카드 = 실제 W2~W4(P5-I — 견본 W2 루트를 뺐다, res://modules 출시 4개).

const Uxh = preload("res://tools/development/uxh_check.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const ScreenTour = preload("res://tests/integration/ui/screen_tour.gd")
## UX-R02 자리 이름표(노드 이름 → 자리) — 지금 화면: 설정 「← 뒤로」(Back) · 퍼즐 상단 ☰(Pause). 오른쪽 위 보조(가이드·설정 단추)는 그 화면이
## 생기면 이름을 더한다(지금 오른쪽 위 고정 단추 없음 — 메인 메뉴·일시정지의 「설정」은 목록 항목)
const SLOTS: Dictionary = {"Back": "top_left", "Pause": "top_left"}
## (P6-D) 실제 화면 순회 언어(xx = 의사 로캘 — 가장 긴 글, 글 잘림을 본다)
const LANGS: Array[String] = ["ko", "en", "xx"]
## (P6-D) 알려진 제품 결함 대기 줄(고칠 때 같은 커밋에서 지운다): 줄의 낱말이 **모두** 들어 있으면 실패 대신 `UXH H13 KNOWN_DEFECT` 보고 줄.
## 값 = 근거(결함 번호 — docs/phase-reports/PHASE6_NOTES_D.md "Core 결함")
## (P6-F1) CD-P6-11(BUG-0073) · CD-P6-12(BUG-0074) 줄을 고친 커밋에서 걷었다 — 지금 대기 결함 없음
const KNOWN_DEFECTS: Array[Dictionary] = []

var _root: Control = null


func before_test() -> void:
	_root = Control.new()
	_root.name = "Root"
	_root.size = Vector2(1920, 1080)
	add_child(_root)


func after_test() -> void:
	if is_instance_valid(_root):
		_root.queue_free()
	await _close_shell()
	await get_tree().process_frame


func _button(n: String, rect: Rect2, parent: Node = null) -> Button:
	var b := Button.new()
	b.name = n
	(parent if parent != null else _root).add_child(b)
	b.position = rect.position
	b.size = rect.size
	return b


# ------------------------------------------------------------------------------------------------ H02
func test_h02_catches_a_moved_back_button_and_one_outside_its_region() -> void:
	var same: Dictionary = {"settings": {"top_left": Rect2(24, 24, 64, 64)}, "coding_editor": {"top_left": Rect2(28, 20, 64, 64)}}
	assert_array(Array(Uxh.position_problems(same))).is_empty()
	var moved: Dictionary = same.duplicate(true)
	moved["world_map"] = {"top_left": Rect2(64, 24, 64, 64)}                  # 고장: 40 px 오른쪽
	var p := Uxh.position_problems(moved)
	assert_array(Array(p)).has_size(1)
	assert_str(p[0]).contains("top_left").contains("world_map")
	var views: Dictionary = {"settings": Vector2(1920, 1080), "coding_editor": Vector2(1920, 1080)}
	assert_array(Array(Uxh.slot_region_problems(same, views))).is_empty()
	var wrong: Dictionary = {"reward": {"top_left": Rect2(900, 500, 64, 64), "top_right": Rect2(20, 20, 64, 64)}}   # 고장: 가운데 · 왼쪽
	assert_array(Array(Uxh.slot_region_problems(wrong, {"reward": Vector2(1920, 1080)}))).has_size(2)
	# 이름표로 사각형 모으기(보이는 것만)
	_button("Back", Rect2(24, 24, 64, 64))
	var hidden := _button("Pause", Rect2(24, 24, 64, 64))
	hidden.visible = false
	await get_tree().process_frame
	var got: Dictionary = Uxh.role_rects(_root, SLOTS)
	assert_array(got.keys()).contains_exactly(["top_left"])


# ------------------------------------------------------------------------------------------------ H05
## 행 = 행동 전·뒤 서명 + 그 사이 다시 그린 수. 고장 = 누름에 아무 반응 없는 단추 · 숨은 노드만 바뀜. 반응 = 색 조절 · 직접 그리기
func test_h05_flags_rows_without_a_visual_reaction() -> void:
	var b := _button("Run", Rect2(100, 100, 200, 80))
	var hidden_lbl := Label.new()
	hidden_lbl.name = "Hidden"
	hidden_lbl.visible = false
	_root.add_child(hidden_lbl)
	var drawn := _Drawer.new()
	drawn.name = "Drawer"
	_root.add_child(drawn)
	drawn.size = Vector2(50, 50)
	await get_tree().process_frame
	await get_tree().process_frame
	var rows: Array = []
	# ① 고장: 아무것도 안 함
	rows.append(await _row("dead_button", func() -> void: pass))
	# ② 고장: 숨은 노드 글만 바뀜(보이지 않는 반응은 반응이 아니다)
	rows.append(await _row("hidden_only", func() -> void: hidden_lbl.text = "changed"))
	# ③ 반응: 색 조절(밝게)
	rows.append(await _row("hover_glow", func() -> void: b.modulate = Color(1.1, 1.1, 1.1)))
	# ④ 반응: 속성은 그대로 직접 그림만(눌림 옆면 같은 것)
	rows.append(await _row("pressed_side", func() -> void:
		drawn.pressed_look = true
		drawn.queue_redraw()))
	var p := Uxh.feedback_problems(rows)
	assert_array(Array(p)).contains_exactly_in_any_order([
		"UX-H05 dead_button: no visual reaction (no visible node changed or redrew)",
		"UX-H05 hidden_only: no visual reaction (no visible node changed or redrew)"])


## (P4-I2) 실제 화면용 보강의 판별력: ① reaction = 행동 없이도 바뀌는 것(idle — 깜빡이는 커서)을 뺀다 — 고장 = 그것만 바뀐 행(반응 아님) ·
## 반응 = 그 밖의 노드 ② DrawWatch가 관찰 나무의 뿌리 자신도 본다(단추 하나를 관찰) ③ visual_signature_3d — 움직인 3D 노드는 잡고, 숨은 노드는 넣지 않는다
func test_h05_reaction_root_redraw_and_3d_signature() -> void:
	var idle: Dictionary = {"changes": PackedStringArray(["~Cursor"]), "drawn": [11]}
	var r: Dictionary = Uxh.reaction(idle, {"changes": PackedStringArray(["~Cursor"]), "drawn": [11]})
	assert_array(Array(Uxh.feedback_problems([{"row": "noise_only", "changes": r["changes"], "redrawn": r["redrawn"]}]))).has_size(1)
	var r2: Dictionary = Uxh.reaction(idle, {"changes": PackedStringArray(["~Cursor", "+Ghost"]), "drawn": [11, 12]})
	assert_array(Array(r2["changes"] as PackedStringArray)).contains_exactly(["+Ghost"])
	assert_int(int(r2["redrawn"])).is_equal(1)
	assert_array(Array(Uxh.feedback_problems([{"row": "real", "changes": r2["changes"], "redrawn": r2["redrawn"]}]))).is_empty()
	var solo := _button("Solo", Rect2(10, 10, 100, 64))
	await get_tree().process_frame
	var w := Uxh.DrawWatch.new()
	w.start(solo)
	solo.queue_redraw()
	await get_tree().process_frame
	assert_int(w.stop()).is_greater(0)
	var world := Node3D.new()
	add_child(world)
	var mover := Node3D.new()
	mover.name = "Mover"
	world.add_child(mover)
	var ghost := Node3D.new()
	ghost.name = "Ghost"
	ghost.visible = false
	world.add_child(ghost)
	var before: Dictionary = Uxh.visual_signature_3d(world)
	assert_bool(before.has("Mover") and not before.has("Ghost")).is_true()
	ghost.position = Vector3(5, 0, 0)                                        # 숨은 노드만 움직임 = 반응 아님
	assert_array(Array(Uxh.visual_changes(before, Uxh.visual_signature_3d(world)))).is_empty()
	mover.position = Vector3(1, 0, 0)
	assert_array(Array(Uxh.visual_changes(before, Uxh.visual_signature_3d(world)))).contains_exactly(["~Mover"])
	world.queue_free()


func _row(row: String, act: Callable) -> Dictionary:
	await get_tree().process_frame
	var before: Dictionary = Uxh.visual_signature(_root)
	var w := Uxh.DrawWatch.new()
	w.start(_root)
	act.call()
	await get_tree().process_frame
	await get_tree().process_frame
	var redrawn: int = w.stop()
	return {"row": row, "changes": Uxh.visual_changes(before, Uxh.visual_signature(_root)), "redrawn": redrawn}


class _Drawer:
	extends Control
	var pressed_look: bool = false

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color.GRAY if pressed_look else Color.WHITE)


# ------------------------------------------------------------------------------------------------ H07
func test_h07_needs_luminance_or_a_distinct_non_colour_cue() -> void:
	assert_float(Uxh.lstar(Color.BLACK)).is_equal_approx(0.0, 0.01)
	assert_float(Uxh.lstar(Color.WHITE)).is_equal_approx(100.0, 0.01)
	var alike: Dictionary = {"success": Color("#3DDC84"), "failure": Color("#FFA24C")}      # 지금 토큰 GO_GREEN · OOPS_ORANGE — 회색조로 거의 같음
	var dl: float = absf(Uxh.lstar(alike["success"] as Color) - Uxh.lstar(alike["failure"] as Color))
	prints("UXH07 success/failure ΔL* = %.1f" % dl)
	# 고장: 색만으로 구분(표지 없음 / 같은 표지) → 잡힘
	assert_array(Array(Uxh.grayscale_problems("outcome", alike))).has_size(1)
	assert_array(Array(Uxh.grayscale_problems("outcome", alike, {"success": "star.svg", "failure": "star.svg"}))).has_size(1)
	# 다른 표지(UX-R21 — 아이콘)가 있으면 통과
	assert_array(Array(Uxh.grayscale_problems("outcome", alike, {"success": "banner_star.svg", "failure": "oops.svg"}))).is_empty()
	# 밝기가 충분히 다르면 표지 없이도 통과
	assert_array(Array(Uxh.grayscale_problems("lock", {"locked": Color("#5B6B80"), "open": Color("#FFFFFF")}))).is_empty()


# ------------------------------------------------------------------------------------------------ H10
func test_h10_catches_links_payment_ads_accounts_and_pressure() -> void:
	var bad: Dictionary = {"a": "자세한 건 https://boko.example 에서", "b": "www.example.org", "c": "보석 구매하기", "d": "Buy more coins",
		"e": "광고 보고 별 받기", "f": "Sign in to save", "g": "로그인", "h": "남은 기회 3번", "i": "Price: $2", "j": "QR 코드를 찍어요",
		"k": "Energy left", "l": "1,000원"}
	var p := Uxh.text_problems(bad)
	var caught: Dictionary = {}
	for line: String in p:
		caught[line.get_slice(" ", 1).trim_suffix(":")] = true
	for k: Variant in bad.keys():
		assert_bool(caught.has(String(k))).override_failure_message("not caught: %s (%s)" % [k, bad[k]]).is_true()
	# 보통 낱말은 걸리지 않는다
	var ok: Dictionary = {"a": "Add a block", "b": "Address the goal", "c": "블록을 추가해요", "d": "Load", "e": "Padding", "f": "Bad move",
		"g": "Leading", "h": "보석 3개를 모아요", "i": "Try again", "j": "Ready?"}
	assert_array(Array(Uxh.text_problems(ok))).is_empty()
	# 노드: LinkButton · [url] · 툴팁
	var link := LinkButton.new()
	link.name = "Site"
	link.text = "Visit"
	_root.add_child(link)
	var rt := RichTextLabel.new()
	rt.name = "Credits"
	rt.bbcode_enabled = true
	rt.text = "Made by [url=x]us[/url]"
	_root.add_child(rt)
	var tip := _button("Shop", Rect2(0, 0, 64, 64))
	tip.tooltip_text = "Purchase gems"
	await get_tree().process_frame
	var np := Uxh.node_problems(_root, "w")
	assert_bool(Array(np).any(func(l: String) -> bool: return l.contains("Site: LinkButton"))).is_true()
	assert_bool(Array(np).any(func(l: String) -> bool: return l.contains("Credits: [url]"))).is_true()
	assert_bool(Array(np).any(func(l: String) -> bool: return l.contains("Shop(tooltip): payment"))).is_true()


## (P6-I1 · Queen D-120 Q-F3-2) 라이선스 원문 Label(표지 메타)의 웹 주소는 예외 — 그 Label의 다른 범주 · 표지 없는 Label의 주소 · LinkButton은 그대로 잡힘.
## 변이: 예외를 모든 범주로 넓힘 → 원문 Label의 "Buy" 못 잡음 / 메타를 안 봄 → 원문 주소가 잡힘
func test_h10_licence_original_urls_are_exempt_only_from_the_url_rule() -> void:
	var orig := Label.new()
	orig.name = "LicenseText_x"
	orig.text = "This license is available at https://openfontlicense.org (scripts.sil.org/OFL)."
	orig.set_meta(Uxh.LICENSE_ORIGINAL_META, true)
	_root.add_child(orig)
	var orig_pay := Label.new()
	orig_pay.name = "LicenseText_pay"
	orig_pay.text = "Buy the full font at https://example.com"
	orig_pay.set_meta(Uxh.LICENSE_ORIGINAL_META, true)
	_root.add_child(orig_pay)
	var plain := Label.new()
	plain.name = "Plain"
	plain.text = "See https://example.com"
	_root.add_child(plain)
	var link := LinkButton.new()
	link.name = "LicenceLink"
	link.text = "OFL"
	link.set_meta(Uxh.LICENSE_ORIGINAL_META, true)
	_root.add_child(link)
	await get_tree().process_frame
	var np: Array = Array(Uxh.node_problems(_root, "w"))
	var has := func(part: String) -> bool: return np.any(func(l: String) -> bool: return l.contains(part))
	assert_bool(has.call("LicenseText_x: url")).override_failure_message(str(np)).is_false()
	assert_bool(has.call("LicenseText_x:")).override_failure_message(str(np)).is_false()
	assert_bool(has.call("LicenseText_pay: payment")).override_failure_message(str(np)).is_true()
	assert_bool(has.call("LicenseText_pay: url")).override_failure_message(str(np)).is_false()
	assert_bool(has.call("Plain: url")).override_failure_message(str(np)).is_true()
	assert_bool(has.call("LicenceLink: LinkButton")).override_failure_message(str(np)).is_true()


## 실제 글: Core 카탈로그 전체(모든 로케일 + 의사 로케일 xx — ui_check와 같은 목록)에 금지 표지 0
func test_h10_real_core_catalog_has_no_forbidden_text() -> void:
	var texts: Dictionary = UiCheck.core_catalog_texts(false)
	assert_int(texts.size()).is_greater(100)
	var p := Uxh.text_problems(texts)
	assert_array(Array(p)).override_failure_message("\n".join(p)).is_empty()


# ------------------------------------------------------------------------------------------------ H13
## 고장: 큰 글자에서 머리줄이 넓어져 넘겨 볼 수 없는 영역 밖으로 단추가 밀림 → 잡힘(보통 글자에서는 조용)
func test_h13_catches_a_button_pushed_out_by_large_text() -> void:
	var area := Control.new()
	area.name = "Area"
	area.clip_contents = true
	_root.add_child(area)
	area.size = Vector2(400, 200)
	var row := HBoxContainer.new()
	area.add_child(row)
	var label := Label.new()
	label.text = "Blocks 0"
	row.add_child(label)
	var b := Button.new()
	b.name = "Undo"
	b.custom_minimum_size = Vector2(64, 64)
	row.add_child(b)
	await get_tree().process_frame
	var view := Rect2(0, 0, 1920, 1080)
	assert_array(Array(Uxh.usable_problems(_root, view, "normal"))).is_empty()
	label.custom_minimum_size = Vector2(380, 0)                                 # 큰 글자에서 칩이 넓어짐(고장)
	await get_tree().process_frame
	var p := Uxh.usable_problems(_root, view, "large")
	assert_bool(Array(p).any(func(l: String) -> bool: return l.contains("Undo") and l.contains("UX-H13"))).override_failure_message(str(p)).is_true()
	assert_int(Uxh.COMBOS.size()).is_equal(8)


## (BUG-0115 판정 도구 몫 — 결함 태그는 test_first_run_screen.gd 별명 칸 시험 하나) 글자 대비 검사가 **글 칸**(LineEdit)도 잰다: 쓴 글과 빈 칸의 자리 글.
## 고장 = 엔진 기본 칸(60 % 검정 — 크림색 카드 위에서 회색으로 보임)은 두 글 모두 미달로 잡히고, 게임 테마(보통 · 고대비)는 조용하다
func test_h13_text_contrast_measures_text_fields() -> void:
	var card := PanelContainer.new()
	var cream := StyleBoxFlat.new()
	cream.bg_color = Color("fff6e3")
	card.add_theme_stylebox_override("panel", cream)
	_root.add_child(card)
	var field := LineEdit.new()
	field.name = "Nickname"
	field.placeholder_text = "Nickname"
	field.custom_minimum_size = Vector2(640, 80)
	card.add_child(field)
	for typed: String in ["", "Star"]:
		field.text = typed
		await get_tree().process_frame
		_root.theme = null
		await get_tree().process_frame
		var old: Dictionary = UiCheck.text_contrast(_root, "engine default", false)
		assert_int(int(old["n"])).is_equal(1)
		assert_int((old["below"] as PackedStringArray).size()).override_failure_message("typed=%s: %s" % [typed, old]).is_equal(1)
		for hc: bool in [false, true]:
			var options := ThemeOptions.new()
			options.high_contrast = hc
			_root.theme = ThemeFactory.build(options)
			await get_tree().process_frame
			var now: Dictionary = UiCheck.text_contrast(_root, "game theme", hc)
			assert_int(int(now["n"])).is_equal(1)
			assert_array(Array(now["below"] as PackedStringArray)).is_empty()


## (BUG-0077 판정 도구 몫 — 결함 태그는 test_p6_f1_focus_rings.gd 배움 노트 시험 하나: R2 "한 ID = 한 함수")
## (P6-F1 — R-β RB-04) H13 포커스 링이 **초점을 받는 넘기는 글 영역**(FOCUS_ALL ScrollContainer)도 센다: 고장 = 링 상자는 테마에 있어도
## draw_focus_border가 꺼져 엔진이 안 그림 → no_ring 줄 · 켜면 조용. 누를 것 셈(hit_controls — D-066 D3)은 그대로(넘김 영역은 누를 것이 아님).
## 변이: focus_scrolls가 빈 목록 → 고장 줄이 안 나와 실패
func test_h13_focus_ring_counts_focusable_scroll_areas() -> void:
	_root.theme = ThemeFactory.build()
	var card := PanelContainer.new()                                            # 링 바깥 바탕(카드 — 채운 상자)
	card.theme_type_variation = &"CardPanel"
	card.size = Vector2(500, 260)
	_root.add_child(card)
	var page := ScrollContainer.new()
	page.name = "PageScroll"
	page.focus_mode = Control.FOCUS_ALL
	page.custom_minimum_size = Vector2(400, 200)
	card.add_child(page)
	var text := Label.new()
	text.text = "a long page"
	page.add_child(text)
	var quiet := ScrollContainer.new()                                          # 초점을 받지 않는 넘김 영역 — 링 대상 아님
	quiet.name = "QuietScroll"
	quiet.position = Vector2(0, 400)
	quiet.size = Vector2(400, 200)
	_root.add_child(quiet)
	await get_tree().process_frame
	assert_bool(UiCheck.hit_controls(_root).has(page)).override_failure_message("scroll areas are not pressables (D-066 D3)").is_false()
	var bad: Dictionary = Uxh.focus_ring(_root, "page")
	assert_int(int(bad["scroll"])).is_equal(1)
	assert_int(int(bad["no_ring"])).is_equal(1)
	assert_bool(Array(bad["below"]).any(func(l: String) -> bool: return l.contains("PageScroll") and l.contains("draw_focus_border off"))) \
			.override_failure_message(str(bad["below"])).is_true()
	page.draw_focus_border = true                                                # 고침 = 엔진이 테마 ScrollContainer focus를 그림
	var ok: Dictionary = Uxh.focus_ring(_root, "page")
	assert_array(Array(ok["below"])).is_empty()
	assert_int(int(ok["n"])).is_equal(1)
	assert_float(float(ok["min_px"])).is_greater_equal(Uxh.FOCUS_RING_MIN_PX)
	assert_float(float(ok["min_cr"])).is_greater_equal(Uxh.FOCUS_RING_CONTRAST_MIN)


## (BUG-0074 판정 도구 몫 — 결함 태그는 test_p6_f1_focus_rings.gd 슬라이더 시험 하나: R2 "한 ID = 한 함수")
## (P6-F1 — CD-P6-12) 엔진이 focus 상자를 그리지 않는 종류(Godot 4.7 Slider)는 테마 상자가 있어도 링이 아니다 — 그리는 링 자식(FocusRing)이
## 붙어 있어야 센다. LineEdit는 테마 focus 상자(엔진이 그림)로 3:1 이상. 변이: ring_not_drawn이 늘 "" → 슬라이더 고장 줄이 안 나와 실패
func test_h13_focus_ring_needs_a_drawn_ring_for_sliders() -> void:
	_root.theme = ThemeFactory.build()
	var card := PanelContainer.new()
	card.theme_type_variation = &"ModalPanel"
	card.size = Vector2(600, 300)
	_root.add_child(card)
	var col := VBoxContainer.new()
	card.add_child(col)
	var field := LineEdit.new()
	field.name = "Nickname"
	field.custom_minimum_size = Vector2(400, 64)
	col.add_child(field)
	var slider := HSlider.new()
	slider.name = "Slider_master"
	slider.custom_minimum_size = Vector2(400, 64)
	col.add_child(slider)
	await get_tree().process_frame
	var bad: Dictionary = Uxh.focus_ring(_root, "settings")
	assert_int(int(bad["n"])).is_equal(2)
	assert_int(int(bad["no_ring"])).override_failure_message(str(bad["below"])).is_equal(1)
	assert_bool(Array(bad["below"]).any(func(l: String) -> bool: return l.contains("Slider_master") and l.contains("draws no focus box"))) \
			.override_failure_message(str(bad["below"])).is_true()
	var ring: FocusRing = FocusRing.attach(slider)                              # 고침 = 링 자식(UIManager가 호스트 아래 Slider에 붙임)
	await get_tree().process_frame
	var ok: Dictionary = Uxh.focus_ring(_root, "settings")
	assert_array(Array(ok["below"])).is_empty()
	assert_float(float(ok["min_cr"])).is_greater_equal(Uxh.FOCUS_RING_CONTRAST_MIN)
	assert_bool(ring.is_drawing()).is_false()
	slider.grab_focus()
	assert_bool(ring.is_drawing()).is_true()
	assert_object(FocusRing.attach(slider)).is_same(ring)                       # 두 번 붙이지 않음
	assert_int(slider.get_child_count()).is_equal(0)                            # 내부 자식 — 누를 것 세기·get_children에 안 나옴


## (P4-FT — Queen D-086 · 반박 검토 RB-06) 고대비가 테마에 닿지 않으면(같은 화면) 고대비 조합 4개는 판정 밖(NOT_JUDGED — 통과로 세지 않음),
## 닿으면(글자색·상자 바탕이 바뀜) 8개 모두 판정. 움직임·크기만 바뀐 것은 고대비 반응이 아니다
func test_h13_high_contrast_combos_are_not_judged_when_the_theme_ignores_them() -> void:
	var panel := PanelContainer.new()
	panel.name = "Panel"
	_root.add_child(panel)
	var label := Label.new()
	label.name = "Title"
	label.text = "Island"
	panel.add_child(label)
	await get_tree().process_frame
	var off: Dictionary = Uxh.contrast_signature(_root)
	assert_int(off.size()).is_greater_equal(3)                                  # 뿌리·상자·글
	# 고대비를 켰는데 테마가 그대로(지금 — P6 미구현): 같은 서명 → 판정 밖
	label.modulate = Color(1, 1, 1, 0.5)                                         # 움직임(투명도 트윈)은 고대비 반응이 아니다
	label.custom_minimum_size = Vector2(300, 0)                                  # 크기(큰 글자)도
	await get_tree().process_frame
	var same: Dictionary = Uxh.contrast_signature(_root)
	assert_bool(Uxh.contrast_applies(off, same)).is_false()
	assert_int(Uxh.judged_combos(false).size()).is_equal(4)
	assert_int(Uxh.not_judged_combos(false).size()).is_equal(4)
	for c: Dictionary in Uxh.judged_combos(false):
		assert_bool(bool(c["high_contrast"])).is_false()
	for c2: Dictionary in Uxh.not_judged_combos(false):
		assert_bool(bool(c2["high_contrast"])).is_true()
	assert_str(Uxh.HIGH_CONTRAST_NOT_JUDGED).contains("NOT_JUDGED")
	# 고대비가 생긴 테마(글자색·상자 바탕이 바뀜) → 판정 조합 8 · 판정 밖 0
	label.add_theme_color_override(&"font_color", Color.BLACK)
	var box := StyleBoxFlat.new()
	box.bg_color = Color.WHITE
	box.border_color = Color.BLACK
	panel.add_theme_stylebox_override(&"panel", box)
	await get_tree().process_frame
	var on: Dictionary = Uxh.contrast_signature(_root)
	assert_bool(Uxh.contrast_applies(off, on)).is_true()
	assert_int(Uxh.judged_combos(true).size()).is_equal(8)
	assert_int(Uxh.not_judged_combos(true).size()).is_equal(0)


# ------------------------------------------------------------------------------------------------ 실제 화면 순회(H02 · H13) — 실행 기록
## 지금 있는 화면(screen_tour — 실제 W1 흐름 + UIManager 표) × Compact 1280×720 × ko·en × 설정 조합. H02 = 조합 첫째에서 자리 모으기, H13 = 조합마다
## 쓸 수 있음. (P4-FT — RB-06) 고대비 조합은 고대비가 테마에 닿을 때만 판정한다 — 메인 메뉴의 테마 색 서명을 고대비 끔·켬으로 재서 같으면(지금 —
## 고대비 모드 = P6) 고대비 켬 조합 4개는 NOT_JUDGED 보고 줄(미구현 — 판정 불가, 통과로 세지 않음)
## (P6-D — 브리프 §3 4) + 언어 xx(의사 로캘 — 가장 긴 글) · 조합 × 언어마다 숫자 보고 줄 `UXH H13_NUM`(_add_numbers · _print_numbers). 판정(실패) =
## 고대비 켬 조합의 글자 대비 7:1 미달 · 포커스 링 없음·2 px 미만·바깥 바탕과 3:1 미만 · 글 잘림 — 머리 주석 숫자는 보고, 문턱 넘는 줄은 아래 끝 단언
func test_h02_h13_real_screens() -> void:
	var sh: ShellFixture = await ScreenTour.open_shell(self)
	var settings: SettingsService = sh.services.settings
	if not sh.services.localization.is_pseudo_locale_registered():
		assert_bool(sh.services.localization.register_pseudo_locale().ok).is_true()
	var nums: Dictionary = {}
	var per_screen: Dictionary = {}
	var views: Dictionary = {}
	var problems: Array = []
	var visits: Array[int] = [0]
	var sig_off: Dictionary = Uxh.contrast_signature(sh.ui().get_top_screen())
	settings.set_value(&"accessibility", &"high_contrast", true)
	await sh.frames(3)
	var contrast_live: bool = Uxh.contrast_applies(sig_off, Uxh.contrast_signature(sh.ui().get_top_screen()))
	settings.set_value(&"accessibility", &"high_contrast", false)
	await sh.frames(2)
	for skipped: Dictionary in Uxh.not_judged_combos(contrast_live):
		print("UXH H13 NOT_JUDGED [%s] %s" % [Uxh.combo_label(skipped), Uxh.HIGH_CONTRAST_NOT_JUDGED])
	for combo: Dictionary in Uxh.judged_combos(contrast_live):
		settings.set_value(&"accessibility", &"reduce_motion", bool(combo["reduce_motion"]))
		settings.set_value(&"accessibility", &"high_contrast", bool(combo["high_contrast"]))
		settings.set_value(&"accessibility", &"text_size", String(combo["text_size"]))
		await sh.frames(2)
		var label: String = Uxh.combo_label(combo)
		var first: bool = per_screen.is_empty()
		var tour := ScreenTour.new()
		var visit := func(where: String, root: Node, id: StringName) -> void:
			visits[0] += 1
			var view: Rect2 = sh.ui().get_viewport().get_visible_rect()
			problems.append_array(Array(Uxh.usable_problems(root, view, "%s [%s]" % [where, label])))
			_add_numbers(nums, "%s|%s" % [label, where.get_slice("/", 1)], Uxh.h13_numbers(root, "%s [%s]" % [where, label], bool(combo["high_contrast"])))
			if first and where.contains("/ko/"):
				var r: Dictionary = Uxh.role_rects(root, SLOTS)
				if not r.is_empty():
					per_screen["%s:%s" % [id, where.get_slice(":", 1)]] = r
					views["%s:%s" % [id, where.get_slice(":", 1)]] = view.size
		await tour.run(sh, visit, [Vector2i(1280, 720)] as Array[Vector2i], LANGS)
		assert_array(Array(tour.open_failures)).is_empty()
	settings.set_value(&"accessibility", &"reduce_motion", false)
	settings.set_value(&"accessibility", &"high_contrast", false)
	settings.set_value(&"accessibility", &"text_size", "normal")
	await sh.close()
	# H02: 구역(UX-R02 왼쪽 위·오른쪽 위) 밖 = 실패 · 같은 구역 안 화면끼리 자리 차이 = **사람 확인 요청 보고 줄**(H02 방법 = 사람이 나란히 비교 —
	# 도구는 차이를 재어 보여 준다. 첫 실행: 설정 ← (48, 48) · 퍼즐 ☰ (12, 4) — 메모 N-D)
	problems.append_array(Array(Uxh.slot_region_problems(per_screen, views)))
	problems = _without_known_defects(problems)
	for line: String in Uxh.position_problems(per_screen):
		print("UXH02_REPORT 사람 확인 요청 — %s" % line)
	prints("UXH_REAL visits=%d judged_combos=%d not_judged_combos=%d slots=%s" % [visits[0], Uxh.judged_combos(contrast_live).size(),
			Uxh.not_judged_combos(contrast_live).size(), str(per_screen.keys())])
	var num_problems: Array = _without_known_defects(Array(_print_numbers(nums)))
	print("UXH H13_NUM %s combos×langs=%d problems=%d" % ["PASS" if num_problems.is_empty() else "FAIL", nums.size(), num_problems.size()])
	for line: Variant in num_problems.slice(0, 30):
		print("UXH H13_NUM_PROBLEM " + String(line))
	assert_int(per_screen.size()).override_failure_message("no back/pause control was found on any screen").is_greater(0)
	assert_array(problems).override_failure_message("%d problems:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 40)))]).is_empty()
	assert_int(nums.size()).override_failure_message("H13 numbers: expected 8 combos × %d languages" % LANGS.size()).is_equal(Uxh.COMBOS.size() * LANGS.size())
	assert_array(num_problems).override_failure_message("UX-H13 numbers — %d problems:\n%s" % [num_problems.size(),
			"\n".join(PackedStringArray(num_problems.slice(0, 40)))]).is_empty()


## (P6-D) KNOWN_DEFECTS에 맞는 줄은 빼고 보고 줄로(결함 하나당 수와 첫 줄)
static func _without_known_defects(lines: Array) -> Array:
	var keep: Array = []
	var hits: Dictionary = {}
	for l: Variant in lines:
		var known: int = -1
		for i: int in range(KNOWN_DEFECTS.size()):
			var all_in: bool = true
			for w: Variant in (KNOWN_DEFECTS[i]["all"] as Array):
				if not String(l).contains(String(w)):
					all_in = false
					break
			if all_in:
				known = i
				break
		if known < 0:
			keep.append(l)
		else:
			if not hits.has(known):
				hits[known] = [0, String(l)]
			(hits[known] as Array)[0] = int((hits[known] as Array)[0]) + 1
	for k: Variant in hits.keys():
		print("UXH H13 KNOWN_DEFECT n=%d %s — first: %s" % [int((hits[k] as Array)[0]), String(KNOWN_DEFECTS[int(k)]["why"]), String((hits[k] as Array)[1])])
	return keep


## (P6-D) 조합 × 언어 열쇠마다 숫자 모으기(화면들 합: 대비 최소 · 미달 줄 · 잘림 줄 · 링 최소 두께·대비 · 링 미달·없음 · 바탕 모름)
static func _add_numbers(into: Dictionary, key: String, h: Dictionary) -> void:
	var acc: Dictionary = into.get(key, {"screens": 0, "text_n": 0, "text_min": INF, "text_min_at": "", "text_below": PackedStringArray(), "text_no_bg": 0,
		"clip": PackedStringArray(), "ring_n": 0, "ring_min_px": INF, "ring_min_cr": INF, "ring_min_at": "", "ring_below": PackedStringArray(),
		"ring_none": 0, "ring_no_bg": 0, "ring_drawn": 0}) as Dictionary
	var tc: Dictionary = h["contrast"] as Dictionary
	var fr: Dictionary = h["focus"] as Dictionary
	acc["screens"] = int(acc["screens"]) + 1
	acc["text_n"] = int(acc["text_n"]) + int(tc["n"])
	if int(tc["n"]) > 0 and float(tc["min"]) < float(acc["text_min"]):
		acc["text_min"] = float(tc["min"])
		acc["text_min_at"] = String(tc["min_detail"])
	var tb: PackedStringArray = acc["text_below"] as PackedStringArray   # 값 복사 — 늘린 뒤 다시 넣는다
	tb.append_array(tc["below"] as PackedStringArray)
	acc["text_below"] = tb
	acc["text_no_bg"] = int(acc["text_no_bg"]) + int(tc["no_bg"])
	var cl: PackedStringArray = acc["clip"] as PackedStringArray
	cl.append_array(h["clip"] as PackedStringArray)
	acc["clip"] = cl
	acc["ring_n"] = int(acc["ring_n"]) + int(fr["n"])
	if float(fr["min_px"]) > 0.0:
		acc["ring_min_px"] = minf(float(acc["ring_min_px"]), float(fr["min_px"]))
	if float(fr["min_cr"]) > 0.0 and float(fr["min_cr"]) < float(acc["ring_min_cr"]):
		acc["ring_min_cr"] = float(fr["min_cr"])
		acc["ring_min_at"] = String(fr["min_at"])
	var rb: PackedStringArray = acc["ring_below"] as PackedStringArray
	rb.append_array(fr["below"] as PackedStringArray)
	acc["ring_below"] = rb
	acc["ring_none"] = int(acc["ring_none"]) + int(fr["no_ring"])
	acc["ring_no_bg"] = int(acc["ring_no_bg"]) + int(fr["no_bg"])
	acc["ring_drawn"] = int(acc["ring_drawn"]) + int(fr["drawn"])
	into[key] = acc


## 보고 줄(조합 × 언어마다) → 판정 문제 줄(고대비 켬 조합의 대비 미달 · 포커스 링 미달·없음 · 잘림)
static func _print_numbers(nums: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	for key: String in nums.keys():
		var a: Dictionary = nums[key] as Dictionary
		print("UXH H13_NUM [%s] screens=%d text=%d text_min=%.2f@%s text_below=%d text_no_bg=%d clip=%d ring=%d ring_min_px=%s ring_min_cr=%s@%s ring_below=%d ring_none=%d ring_no_bg=%d ring_drawn=%d" % [
			key, int(a["screens"]), int(a["text_n"]), float(a["text_min"]) if float(a["text_min"]) != INF else 0.0, String(a["text_min_at"]),
			(a["text_below"] as PackedStringArray).size(), int(a["text_no_bg"]), (a["clip"] as PackedStringArray).size(), int(a["ring_n"]),
			str(a["ring_min_px"]) if float(a["ring_min_px"]) != INF else "-", ("%.2f" % float(a["ring_min_cr"])) if float(a["ring_min_cr"]) != INF else "-",
			String(a["ring_min_at"]), (a["ring_below"] as PackedStringArray).size(), int(a["ring_none"]), int(a["ring_no_bg"]), int(a["ring_drawn"])])
		if key.begins_with(Uxh.combo_label(Uxh.COMBOS[0])):        # 첫 조합(언어마다)만 보기 줄 — 미달 글 · 링(보고, 판정 아님)
			for sample: String in (a["text_below"] as PackedStringArray).slice(0, 4):
				print("UXH H13_NUM_SAMPLE text " + sample)
			for sample2: String in (a["ring_below"] as PackedStringArray).slice(0, 4):
				print("UXH H13_NUM_SAMPLE ring " + sample2)
		out.append_array(a["text_below"] as PackedStringArray)     # 글자 대비: 모든 조합(보통 4.5 · 큰 단추 글 3 · 고대비 7)
		out.append_array(a["ring_below"] as PackedStringArray)     # 포커스 링: 두께 ≥ 2 · 대비 ≥ 3 · 있음(알려진 결함은 KNOWN_DEFECTS)
		if not key.ends_with("|xx"):
			out.append_array(a["clip"] as PackedStringArray)       # 글 잘림: ko·en = 0. xx(의사 로캘 — 글 길이 늘림)는 보고만(번역 여유 자리 숫자)
	_print_kinds(nums)
	return out


## (P6-D) 문제 줄을 종류(text · ring_low · ring_none · clip) × 화면·컨트롤(해상도·언어·조합 · 자동 이름 번호 · 숫자 뺌)로 묶은 수 — 메모 숫자 줄
static func _print_kinds(nums: Dictionary) -> void:
	var kinds: Dictionary = {}
	var auto_name: RegEx = RegEx.create_from_string("@[A-Za-z0-9_]+@[0-9]+")
	var number: RegEx = RegEx.create_from_string("[0-9]+(\\.[0-9]+)?")
	for key: String in nums.keys():
		var a: Dictionary = nums[key] as Dictionary
		for kind0: String in ["text_below", "ring_below", "clip"]:
			for line: String in (a[kind0] as PackedStringArray):
				var head: String = line.get_slice("]: ", 0)
				var screen: String = head.get_slice(" [", 0).get_slice("/", 2).get_slice(":", 0)
				var sig: String = screen + " " + number.sub(auto_name.sub(line.substr(head.length() + 3), "@N", true), "#", true)
				var kind: String = "text" if kind0 == "text_below" else ("clip" if kind0 == "clip" else
						("ring_none" if line.contains("has no focus ring") else "ring_low"))
				var d: Dictionary = kinds.get(kind, {}) as Dictionary
				d[sig] = int(d.get(sig, 0)) + 1
				kinds[kind] = d
	for kind2: String in kinds.keys():
		var d2: Dictionary = kinds[kind2] as Dictionary
		var sigs: Array = d2.keys()
		sigs.sort_custom(func(x: Variant, y: Variant) -> bool: return int(d2[x]) > int(d2[y]))
		var total: int = 0
		for s0: Variant in sigs:
			total += int(d2[s0])
		print("UXH H13_NUM_KIND %s n=%d distinct=%d" % [kind2, total, sigs.size()])
		for s1: Variant in sigs.slice(0, 15):
			print("UXH H13_NUM_KIND %s %d× %s" % [kind2, int(d2[s1]), String(s1)])


# ================================================================================================ 실제 W1 실행(P4-I2 — P4-D CR-D3 · D-052, ID 없음)
## 실제 W1 화면에서 검출기를 한 번 돌린 **실행 기록**(판정 = 표준 출력 `UXH <ID> <행> PASS|FAIL|HUMAN …` 줄 + 끝 단언). 사람 몫(H03·H04·H12·이해·재미·톤)은
## 만들지 않는다. 화면 = 실제 셸(P4Shell — main.tscn·App.boot·SceneManager·실제 W1 모듈, 견본 W2 = 월드맵 잠김 카드) · 들어가는 길 = GameManager 흐름 요청 ·
## 화면 단추 · 실제 GUI 입력(Viewport.push_input — 편집기 끌기·놓기·누름).
##   H05 = UI_UX_SPEC §6.14 피드백 표의 **행마다** 그 사건을 일으켜 관찰 나무(그 행의 "시각 반응" 요소 — 단추·편집기·오버레이·3D 보드·보상 화면)의
##     캔버스 서명 + 3D 서명(visual_signature_3d) + 다시 그림(DrawWatch) 차이. 같은 나무를 행동 없이 같은 프레임 동안 먼저 지켜봐서(조용한가) 행동 없이도
##     바뀌는 나무면 판정하지 않고 HUMAN(사람 확인 요청). 사건을 일으키지 못했으면(전제 불충족) HUMAN.
##     W1 s01은 실제 흐름(월드맵 → 허브 → T7 퍼즐), 잠긴 스테이지(s03 목표 진행 · s05 경고 · s10 구름 발판 · s12 블록 한도)는 screen_tour와 같은 길
##     (UIManager.push coding_editor + 3D 호스트 안 PuzzleStage, 세션 = 실제 StageDefinition + attach_engine — 잠금 판정만 건너뜀, 저장을 꾸미지 않음).
##   H07 = 실제 표지: 퍼즐 성공 배너(★3 기준 해답 실제 실행) ↔ 실패 패널(실패 예시 해답 실제 실행) · 스테이지 선택 열림 타일 ↔ 잠김 타일 · 월드맵 열린 섬
##     이름표 ↔ 잠긴 섬 이름표(견본 W2 — s10 전 잠김). 색 = 그 노드 테마 상자 바탕색(StyleBoxFlat.bg_color × modulate), 다른 표지 = 그 아래 보이는
##     아이콘 그림 이름 집합.
##   H02·H10·H13 = 실제 W1 화면(월드맵 · 스테이지 선택 · 오프닝 컷신 · 허브 HUD · 퍼즐 s01 · 📜 미션 패널 · 보상 화면) × Compact 1280×720 × ko·en ×
##     설정 조합 8 + H10 모듈 문장(W1 ko·en + 견본 W2).

const P4Shell = preload("res://tests/support/p4_shell.gd")
const Puzzle = preload("res://tests/integration/coding/puzzle_screen_support.gd")
const Keys = preload("res://tests/integration/ui/test_puzzle_translation_keys.gd")
const P = preload("res://tests/support/program_builder.gd")
const W1_S03: StringName = &"adventure_island.s03"
const W1_S05: StringName = &"adventure_island.s05"
const W1_S10: StringName = &"adventure_island.s10"
const W1_S12: StringName = &"adventure_island.s12"
const SETTLE: int = 4                    # 행동 뒤(그리고 조용한가 볼 때) 기다리는 프레임
const POLL_MAX_MS: int = 20000
## UX-R02 자리 이름표(실제 W1 화면 — 월드맵 ⚙는 오른쪽 위 보조)
const REAL_SLOTS: Dictionary = {"Back": "top_left", "Pause": "top_left"}
const MAP_SLOTS: Dictionary = {"Back": "top_left", "Settings": "top_right"}

var _p: P4Shell = null
var _verdicts: PackedStringArray = PackedStringArray()
var _h13_judged: Array[int] = [0]                                  # (RB-06) H13 판정한 (화면 × 언어 × 조합) 수
var _h13_not_judged: PackedStringArray = PackedStringArray()       # (RB-06) 고대비가 닿지 않아 판정하지 않은 조합(미구현 — 판정 불가)


func _close_shell() -> void:
	if _p != null:
		await _p.close()
		_p = null


func _say(line: String) -> void:
	_verdicts.append(line)
	print("UXH " + line)


func _push_mouse(at: Vector2, kind: String, held: bool = false) -> void:
	var ev: InputEvent = null
	if kind == "move":
		var m := InputEventMouseMotion.new()
		m.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
		m.position = at
		m.global_position = at
		ev = m
	else:
		var b := InputEventMouseButton.new()
		b.button_index = MOUSE_BUTTON_LEFT
		b.pressed = kind == "down"
		b.button_mask = MOUSE_BUTTON_MASK_LEFT if kind == "down" else 0
		b.position = at
		b.global_position = at
		ev = b
	get_viewport().push_input(ev, true)


func _drag_to(from: Vector2, to: Vector2, steps: int = 8) -> void:
	for i: int in range(1, steps + 1):
		_push_mouse(from.lerp(to, float(i) / float(steps)), "move", true)
		await _p.sh.frames(1)


func _click(c: Control) -> void:
	var at: Vector2 = c.get_global_rect().get_center()
	_push_mouse(at, "down")
	await _p.sh.frames(1)
	_push_mouse(at, "up")
	await _p.sh.frames(2)


## 2D·3D 나무들의 서명(키 앞에 나무 번호)
static func _sig(roots2d: Array, roots3d: Array) -> Dictionary:
	var out: Dictionary = {}
	for i: int in range(roots2d.size()):
		var s: Dictionary = Uxh.visual_signature(roots2d[i] as Node)
		for k: Variant in s.keys():
			out["2d%d:%s" % [i, String(k)]] = s[k]
	for j: int in range(roots3d.size()):
		var s3: Dictionary = Uxh.visual_signature_3d(roots3d[j] as Node)
		for k3: Variant in s3.keys():
			out["3d%d:%s" % [j, String(k3)]] = s3[k3]
	return out


## 관찰 한 번: 서명 → 행동 → settle 프레임 → {changes, redrawn, drawn(다시 그린 인스턴스 ID)}
func _observe(roots2d: Array, roots3d: Array, act: Callable, settle: int = SETTLE) -> Dictionary:
	await _p.sh.frames(1)
	var before: Dictionary = _sig(roots2d, roots3d)
	var watches: Array = []
	for r: Variant in roots2d:
		var w := Uxh.DrawWatch.new()
		w.start(r as Node)
		watches.append(w)
	await act.call()
	await _p.sh.frames(settle)
	var drawn: Array = []
	for w2: Variant in watches:
		(w2 as Uxh.DrawWatch).stop()
		drawn.append_array((w2 as Uxh.DrawWatch).drawn_ids())
	return {"changes": Uxh.visual_changes(before, _sig(roots2d, roots3d)), "redrawn": drawn.size(), "drawn": drawn}


## 관찰(폴링): 서명 → 행동 → 행동 없이 바뀌는 것(idle)을 뺀 차이가 생길 때까지 프레임마다(상한 POLL_MAX_MS)
func _observe_until(roots2d: Array, roots3d: Array, act: Callable, idle: Dictionary) -> Dictionary:
	await _p.sh.frames(1)
	var before: Dictionary = _sig(roots2d, roots3d)
	await act.call()
	var t0: int = Time.get_ticks_msec()
	var changes := PackedStringArray()
	while Time.get_ticks_msec() - t0 < POLL_MAX_MS:
		await _p.sh.frames(1)
		changes = Uxh.visual_changes(before, _sig(roots2d, roots3d))
		if not (Uxh.reaction(idle, {"changes": changes, "drawn": []})["changes"] as PackedStringArray).is_empty():
			break
	return {"changes": changes, "redrawn": 0, "drawn": []}


## H05 한 행: 같은 나무를 같은 프레임 동안 행동 없이 먼저 지켜본 뒤(idle) 행동 → 반응 = 행동 차이 − idle 차이(Uxh.reaction).
## PASS = 반응 있음 · FAIL = 행동 뒤 아무것도 바뀌지·다시 그려지지 않음 · HUMAN = 사건을 일으키지 못함(pre 거짓) 또는 바뀐 것이 모두 행동 없이도 바뀌는
## 노드(구분 불가). pre = 사건이 실제로 일어났는지(행동 뒤 부름)
func _h05(row: String, roots2d: Array, roots3d: Array, act: Callable, pre: Callable = Callable(), poll: bool = false) -> void:
	var idle: Dictionary = await _observe(roots2d, roots3d, func() -> void: pass)
	var got: Dictionary = {}
	if poll:
		got = await _observe_until(roots2d, roots3d, act, idle)
	else:
		got = await _observe(roots2d, roots3d, act)
	var r: Dictionary = Uxh.reaction(idle, got)
	var raw: int = (got["changes"] as PackedStringArray).size() + int(got["redrawn"])
	var rc: PackedStringArray = r["changes"]
	var detail: String = "changes=%d redrawn=%d (idle noise: changes=%d redrawn=%d)" % [rc.size(), int(r["redrawn"]),
			(idle["changes"] as PackedStringArray).size(), int(idle["redrawn"])]
	if pre.is_valid() and not bool(pre.call()):
		_say("H05 %s HUMAN — 사건을 일으키지 못함(전제 불충족) %s" % [row, detail])
	elif Uxh.feedback_problems([{"row": row, "changes": rc, "redrawn": r["redrawn"]}]).is_empty():
		_say("H05 %s PASS %s first=%s" % [row, detail, (rc[0] if not rc.is_empty() else "(redraw)").left(80)])
	elif raw > 0:
		_say("H05 %s HUMAN — 바뀐 것이 모두 행동 없이도 바뀌는 노드(구분 불가) %s" % [row, detail])
	else:
		_say("H05 %s FAIL — 시각 반응 없음 %s" % [row, detail])


## 실제 셸로 W1 섬에 들어가 퍼즐(T7)까지 — 첫 진입 오프닝 컷신은 건너뛰기 단추로 넘긴다(컷신 자체는 H13 시험이 본다)
func _w1_s01(program: Dictionary = {}) -> bool:
	_p.mark_stage_guides_seen(P4Shell.W1_S01)
	if not await _p.enter_world(P4Shell.W1, &"NpcLumi"):
		return false
	await _skip_cutscene()
	return await _p.enter_stage(P4Shell.W1_S01, program)


func _skip_cutscene() -> void:
	for i: int in range(3):
		if _p.sh.ui().top_screen_id() != &"cutscene":
			return
		var skip: Button = _p.sh.ui().get_top_screen().call(&"get_skip_button") as Button
		if skip != null:
			skip.pressed.emit()
		await _p.sh.idle(4)


## 잠긴 W1 스테이지를 screen_tour와 같은 길로(실제 StageDefinition · 실제 엔진 · 실제 화면 — 잠금 판정만 건너뜀)
func _open_session(stage_id: StringName, program: Dictionary) -> CodingEditorScreen:
	_p.mark_stage_guides_seen(stage_id)          # (P4-FT — D-088 CR-FP2) 안내 = 본 기록만(Q-R1 되돌림): 이 행들은 안내 없는 퍼즐을 잰다
	var sv: AppServices = _p.services()
	var st: StageDefinition = sv.worlds.get_stage(stage_id)
	if st == null:
		return null
	var sim: Result = BoardSimulation.from_stage(st, sv.mechanics)
	var prog: ProgramModel = ProgramModel.from_dict(program).value if not program.is_empty() else ProgramModel.empty()
	var session := StageSession.new(st, sv.worlds.get_stage_world_id(stage_id), prog, sim.value if sim.ok else BoardSimulation.new(),
			AttemptInfo.new(), 1)
	session.attach_engine(sv.blocks, sv.mechanics, sv.clock, sv.logger)
	var screen := _p.sh.ui().push(&"coding_editor", {"session": session}) as CodingEditorScreen
	if screen == null:
		return null
	var stage := (load("res://presentation/puzzle/puzzle_stage.tscn") as PackedScene).instantiate() as PuzzleStage
	stage.setup(sv, {"session": session, "rig": RecordingRig.new()})
	screen.get_3d_host().add_child(stage)
	stage.get_camera_rig().skip_intro()
	await _p.sh.frames(3)
	return screen


func _close_session(screen: CodingEditorScreen) -> void:
	if screen != null and is_instance_valid(screen) and screen.get_controller() != null:
		screen.get_controller().close()
	_p.sh.ui().pop()
	await _p.sh.frames(2)


## 스테이지의 기준 해답(expect.success · stars — success=false면 첫 실패 예시)
func _solution(stage_id: StringName, success: bool) -> Dictionary:
	var st: StageDefinition = _p.services().worlds.get_stage(stage_id)
	for sol: Dictionary in st.reference_solutions():
		var e: Dictionary = sol.get("expect", {}) as Dictionary
		if bool(e.get("success", false)) == success and (not success or int(e.get("stars", 0)) == 3):
			return (sol.get("program", {}) as Dictionary).duplicate(true)
	return {}


static func _state_of(c: ExecutionController) -> String:
	return ExecutionController.State.keys()[c.get_state()] if c != null else "none"


func _wait_cond(cond: Callable, max_ms: int = POLL_MAX_MS) -> bool:
	var t0: int = Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - t0 > max_ms:
			return false
		await get_tree().process_frame
	return true


## §6.14 피드백 표 행마다(18행 — 버튼 행은 마우스 올림·누름 둘로) 실제 W1 화면에서
func test_uxh_real_w1_h05_feedback_rows() -> void:
	_verdicts.clear()
	_p = P4Shell.new()
	await _p.open(self)
	_p.set_speed(3.0)
	assert_bool(await _w1_s01()).override_failure_message("s01 puzzle: %s" % str(_p.transitions)).is_true()
	var screen: CodingEditorScreen = _p.screen
	var bar: ControlBar = screen.control_bar
	var editor: BlockEditor = screen.editor
	var area: ProgramAreaView = editor.program_area
	var overlay: BoardOverlay = screen.board_frame.get_overlay()
	Puzzle.set_program(_p.session(), P.main([]))
	await _p.sh.frames(3)
	var away: Vector2 = Vector2(4, 4)
	# 1·2 버튼 마우스 올림 / 누름(속도 단추 — 늘 켜짐)
	var sp: Button = bar.speed_button
	await _h05("버튼_마우스_올림", [sp], [], func() -> void: _push_mouse(sp.get_global_rect().get_center(), "move"))
	await _h05("버튼_누름", [sp], [], func() -> void: _push_mouse(sp.get_global_rect().get_center(), "down"))
	_push_mouse(away, "move", true)                                          # 단추 밖에서 떼기 = 누름 취소(속도 그대로)
	_push_mouse(away, "up")
	await _p.sh.frames(3)
	# 3·4·5 블록 집기 → 놓을 자리 미리 보기 → 끼움(팔레트 move_forward → main 틈 0)
	var tile: Control = editor.palette_tile(&"move_forward")
	editor.palette_view.reveal_tile(tile)
	await _p.sh.frames(1)
	var from: Vector2 = tile.get_global_rect().get_center()
	await _h05("블록_집기", [screen], [], func() -> void:
		_push_mouse(from, "down")
		await _p.sh.frames(1)
		await _drag_to(from, from + Vector2(-40, 0), 4), func() -> bool: return editor.is_dragging())
	var rl: BlockView.RailList = area.main_list
	var gap: Vector2 = rl.get_global_transform_with_canvas() * Vector2(rl.pad_left + 40.0, rl.gap_y(0))
	await _h05("놓을_자리_미리_보기", [area], [], func() -> void: await _drag_to(from + Vector2(-40, 0), gap, 6),
			func() -> bool: return editor.is_dragging())
	await _h05("블록_끼움", [area], [], func() -> void: _push_mouse(gap, "up"), func() -> bool: return editor.block_count() == 1)
	# 6 블록 빼기(머리를 팔레트로 끌어 놓기) · 7 되돌리기(↶ 누름)
	var main_nodes: Array[ProgramNode] = _p.session().get_program().get_main()
	var head: Control = editor.block_head(main_nodes[0].node_id if not main_nodes.is_empty() else "")
	if head != null:
		var h0: Vector2 = head.get_global_rect().get_center()
		var drop: Vector2 = editor.palette_view.get_global_rect().get_center()
		await _h05("블록_빼기", [area], [], func() -> void:
			_push_mouse(h0, "down")
			await _p.sh.frames(1)
			await _drag_to(h0, drop, 8)
			_push_mouse(drop, "up"), func() -> bool: return editor.block_count() == 0)
	else:
		_say("H05 블록_빼기 HUMAN — 끼운 블록 머리를 찾지 못함(앞 행 실패)")
	await _h05("되돌리기", [area], [], func() -> void: await _click(area.undo_button), func() -> bool: return editor.block_count() == 1)
	# 9 실행 시작 · 11 멈춤 · 11 처음 자리로(★3 기준 해답)
	Puzzle.set_program(_p.session(), _solution(P4Shell.W1_S01, true))
	_p.set_speed(0.5)
	await _p.sh.frames(3)
	await _h05("실행_시작", [bar, area], [], func() -> void: _p.press_run(),
			func() -> bool: return _p.controller().get_state() in [ExecutionController.State.RUNNING, ExecutionController.State.WAITING_PRESENTATION])
	await _p.wait_walking()
	await _h05("멈춤", [bar.status_chip], [], func() -> void: bar.stop_button.pressed.emit(),
			func() -> bool: return _p.controller().get_state() == ExecutionController.State.STOPPED)
	await _h05("처음_자리로", [], [_p.stage()], func() -> void: bar.reset_button.pressed.emit(),
			func() -> bool: return _p.controller().get_state() == ExecutionController.State.IDLE)
	# 10 한 단계(IDLE에서 「한 단계」 누름 — 단계 모드로 첫 명령). P4의 반응 = 상태 칩 "▶| 한 단계 · n번째" + 방금 실행한 블록 강조(§6.4 [P3]) —
	#    "다음" 꼬리표(점선 + core.ui.step.next)는 §6.4 [Core 0.3.5](자동 실행 그림에는 없음), 조건·반복·함수 꼬리표는 W1 팔레트에 그 블록이 없다
	var step_states: Array[ExecutionController.State] = [ExecutionController.State.PAUSED, ExecutionController.State.WAITING_PRESENTATION,
			ExecutionController.State.STEPPING]
	await _h05("한_단계", [editor, bar.status_chip], [], func() -> void:
		_p.press_step()
		await _wait_cond(func() -> bool: return _p.controller().get_state() == ExecutionController.State.PAUSED, 8000),
			func() -> bool: return step_states.has(_p.controller().get_state()))
	print("UXH_DIAG step state=%s status_chip_detail_key=%s badge_key=%s" % [_state_of(_p.controller()), bar.status_chip.find_child("StatusText", true,
			false).get(&"text") if bar.status_chip.find_child("StatusText", true, false) != null else "", editor.step_badge_key()])
	bar.stop_button.pressed.emit()
	await _p.sh.frames(2)
	bar.reset_button.pressed.emit()
	await _p.sh.frames(3)
	# 13 성공(배너 — ENDING 순간) · 17 별 채움/코인 카운트(보상 화면 — GameManager RESULT 뒤 배너 1.2 s에 실제로 열린다: 열리는 그 프레임부터 지켜본다)
	_p.set_speed(3.0)
	await _h05("성공", [overlay.banner], [], func() -> void:
		_p.press_run()
		await _wait_cond(func() -> bool: return overlay.banner.visible), func() -> bool: return overlay.banner.visible)
	var reward_open: bool = await _wait_cond(func() -> bool: return _p.sh.ui().top_screen_id() == &"reward", 15000)
	if reward_open:
		var rs: Control = _p.sh.ui().get_top_screen()
		var animating: bool = bool(rs.call(&"is_animating"))
		var before: Dictionary = Uxh.visual_signature(rs)
		await _wait_cond(func() -> bool: return not bool(rs.call(&"is_animating")), 6000)
		await _p.sh.frames(2)
		var ch: PackedStringArray = Uxh.visual_changes(before, Uxh.visual_signature(rs))
		if not animating:
			_say("H05 별_채움_코인_카운트 HUMAN — 보상 화면이 연출 없이 열림(전제 불충족) changes=%d" % ch.size())
		elif ch.is_empty():
			_say("H05 별_채움_코인_카운트 FAIL — 연출 동안 보상 화면에 시각 변화 없음")
		else:
			_say("H05 별_채움_코인_카운트 PASS changes=%d first=%s" % [ch.size(), ch[0].left(80)])
		rs.call(&"handle_back")
		await _p.sh.idle(3)
	else:
		_say("H05 별_채움_코인_카운트 HUMAN — 보상 화면이 열리지 않음(top=%s)" % _p.sh.ui().top_screen_id())
	# 14 실패(실패 예시 해답 — 실패 패널)
	bar.reset_button.pressed.emit()
	await _p.sh.frames(3)
	Puzzle.set_program(_p.session(), _solution(P4Shell.W1_S01, false))
	await _p.sh.frames(3)
	await _h05("실패", [overlay.failure_panel], [], func() -> void:
		_p.press_run()
		await _p.wait_end(), func() -> bool: return overlay.failure_panel.visible)
	# 잠긴 스테이지(screen_tour와 같은 길 — 새 셸의 메인 메뉴 위에 퍼즐 화면을 연다)
	await _close_shell()
	_p = P4Shell.new()
	await _p.open(self)
	await _h05_locked_stages()
	await _close_shell()
	_say("H05 업적 HUMAN — 업적 토스트는 P6(Q-P4-10 — P4 = 보상 화면 아이콘 카드만)")
	var fails: Array = Array(_verdicts).filter(func(l: String) -> bool: return l.contains(" FAIL"))
	print("UXH H05 rows=%d pass=%d fail=%d human=%d" % [_verdicts.size(), Array(_verdicts).filter(func(l: String) -> bool: return l.contains(" PASS")).size(),
			fails.size(), Array(_verdicts).filter(func(l: String) -> bool: return l.contains(" HUMAN")).size()])
	assert_array(fails).override_failure_message("\n".join(PackedStringArray(fails))).is_empty()


## H05 잠긴 W1 스테이지 행: 목표 진행(s03) · 경고(s05) · 구름 발판(s10) · 한도 도달·놓을 수 없음(s12)
func _h05_locked_stages() -> void:
	_p.set_speed(3.0)
	# 12 목표 진행 — s03 ★3(보석 줍기): 목표 칩 숫자
	var s3: CodingEditorScreen = await _open_session(W1_S03, _solution(W1_S03, true))
	if s3 == null:
		_say("H05 목표_진행 HUMAN — s03 화면을 열지 못함")
	else:
		var chips: Node = s3.top_bar.find_child("GoalChips", true, false)
		await _h05("목표_진행", [chips], [], func() -> void: s3.control_bar.run_button.pressed.emit(),
				func() -> bool: return s3.get_controller().get_state() != ExecutionController.State.IDLE, true)
		await _close_session(s3)
	# 15 경고 — s05: 두 칸 → 왼쪽(북) → 벽(#)에 막힘(비종료 경고 말풍선)
	var s5: CodingEditorScreen = await _open_session(W1_S05, P.main([P.move(2), P.left(), P.move(1)]))
	if s5 == null:
		_say("H05 경고 HUMAN — s05 화면을 열지 못함")
	else:
		var ov5: BoardOverlay = s5.board_frame.get_overlay()
		await _h05("경고", [ov5.warning_bubble], [], func() -> void: s5.control_bar.run_button.pressed.emit(),
				func() -> bool: return true, true)
		await _wait_cond(func() -> bool: return s5.get_controller().get_state() in [ExecutionController.State.FAILED,
				ExecutionController.State.SUCCEEDED, ExecutionController.State.STOPPED])
		print("UXH_DIAG s05 end=%s warning_chip=%s" % [_state_of(s5.get_controller()), s5.control_bar.warnings_button.visible])
		await _close_session(s5)
	# 16 구름 발판 — s10: 기다리기 4번(보코는 제자리, 박자마다 발판이 생기고 사라짐 — 3D)
	var s10: CodingEditorScreen = await _open_session(W1_S10, P.main([P.wait(), P.wait(), P.wait(), P.wait()]))
	if s10 == null:
		_say("H05 구름_발판 HUMAN — s10 화면을 열지 못함")
	else:
		var st10: PuzzleStage = s10.get_3d_host().get_child(0) as PuzzleStage
		await _h05("구름_발판_생김_사라짐", [], [st10], func() -> void: s10.control_bar.run_button.pressed.emit(),
				func() -> bool: return true, true)
		await _close_session(s10)
	# 8 한도 도달 · 5 놓을 수 없음 — s12 max_blocks 15: 15개 채운 뒤 탭(칩 흔들림 + 🔒) · 끌어 놓기(거절 말풍선 + 제자리)
	var fifteen: Array = []
	for i: int in range(15):
		fifteen.append(P.move(1))
	var s12: CodingEditorScreen = await _open_session(W1_S12, P.main(fifteen))
	if s12 == null:
		_say("H05 한도_도달 HUMAN — s12 화면을 열지 못함")
	else:
		var ed: BlockEditor = s12.editor
		var t12: Control = ed.palette_tile(&"move_forward")
		ed.palette_view.reveal_tile(t12)
		await _p.sh.frames(2)
		await _h05("한도_도달", [ed.program_area.counter], [], func() -> void: await _click(t12), func() -> bool: return ed.block_count() == 15)
		var f12: Vector2 = t12.get_global_rect().get_center()
		var rl12: BlockView.RailList = ed.program_area.main_list
		var g12: Vector2 = rl12.get_global_transform_with_canvas() * Vector2(rl12.pad_left + 40.0, rl12.gap_y(0))
		await _p.sh.frames(30)                                              # 앞 행 말풍선·흔들림이 가라앉게
		await _h05("놓을_수_없음", [ed], [], func() -> void:
			_push_mouse(f12, "down")
			await _p.sh.frames(1)
			await _drag_to(f12, g12, 8)
			_push_mouse(g12, "up"), func() -> bool: return ed.block_count() == 15 and String(ed.last_notice_key()) != "")
		await _close_session(s12)


# ------------------------------------------------------------------------------------------------ H07 실제 표지
## 노드의 바탕색(테마 상자 bg_color × modulate) — 버튼 = normal, 패널 = panel
static func _bg_of(c: Control) -> Color:
	var box_name: StringName = &"panel" if c is PanelContainer else &"normal"
	var sb: StyleBoxFlat = c.get_theme_stylebox(box_name) as StyleBoxFlat
	var col: Color = sb.bg_color if sb != null else Color(0, 0, 0, 0)
	return col * c.modulate


## 노드 아래 보이는 아이콘 그림 이름 집합(정렬, "|" 이음) — 다른 표지(UX-R21)
static func _icons_of(c: Node) -> String:
	var names: Dictionary = {}
	var nodes: Array[Node] = [c]
	nodes.append_array(c.find_children("*", "", true, false))
	for n: Node in nodes:
		if n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
			continue
		var tex: Texture2D = null
		if n is TextureRect:
			tex = (n as TextureRect).texture
		elif n is Button:
			tex = (n as Button).icon
		if tex != null and not tex.resource_path.is_empty():
			names[tex.resource_path.get_file()] = true
	var out: Array = names.keys()
	out.sort()
	return "|".join(PackedStringArray(out))


func _h07(group: String, a_name: String, a: Control, b_name: String, b: Control) -> void:
	if a == null or b == null:
		_say("H07 %s HUMAN — 표지 노드를 찾지 못함(%s=%s %s=%s)" % [group, a_name, str(a), b_name, str(b)])
		return
	var colors: Dictionary = {a_name: _bg_of(a), b_name: _bg_of(b)}
	var cues: Dictionary = {a_name: _icons_of(a), b_name: _icons_of(b)}
	var dl: float = absf(Uxh.lstar(colors[a_name] as Color) - Uxh.lstar(colors[b_name] as Color))
	var p: PackedStringArray = Uxh.grayscale_problems(group, colors, cues)
	var detail: String = "ΔL*=%.1f %s=%s[%s] %s=%s[%s]" % [dl, a_name, (colors[a_name] as Color).to_html(false), cues[a_name], b_name,
			(colors[b_name] as Color).to_html(false), cues[b_name]]
	if p.is_empty():
		_say("H07 %s PASS %s" % [group, detail])
	else:
		_say("H07 %s FAIL %s — %s" % [group, detail, p[0]])


func test_uxh_real_w1_h07_markers() -> void:
	_verdicts.clear()
	_p = P4Shell.new()
	await _p.open(self, {}, [P4Shell.W1_ROOT])
	assert_bool(await _p.to_world_map()).is_true()
	var map: Control = _p.sh.ui().get_top_screen()
	var states: Dictionary = {}
	for e: WorldMapModel.Entry in map.call(&"get_entries"):
		states[String(e.world_id)] = String(e.state)
	assert_str(String(states.get(String(P4Shell.w2()), ""))).override_failure_message(str(states)).is_equal("locked")
	_h07("world_map_open_selected_vs_locked", "open", map.call(&"get_tag", P4Shell.W1) as Control, "locked", map.call(&"get_tag", P4Shell.w2()) as Control)
	map.call(&"select_world", P4Shell.w2())
	await _p.sh.frames(3)
	_h07("world_map_open_vs_locked_selected", "open", map.call(&"get_tag", P4Shell.W1) as Control, "locked", map.call(&"get_tag", P4Shell.w2()) as Control)
	map.call(&"select_world", P4Shell.W1)
	await _p.sh.frames(2)
	(map.call(&"get_stages_button") as Button).pressed.emit()
	await _p.sh.idle(3)
	assert_str(String(_p.sh.ui().top_screen_id())).is_equal("stage_select")
	var sel: Control = _p.sh.ui().get_top_screen()
	_h07("stage_select_open_vs_locked", "open", sel.find_child("Tile_s01", true, false) as Control, "locked",
			sel.find_child("Tile_s02", true, false) as Control)
	_p.sh.ui().pop()
	await _p.sh.frames(2)
	# 성공 배너 ↔ 실패 패널(실제 W1 s01 실행)
	assert_bool(await _w1_s01(_solution(P4Shell.W1_S01, true))).is_true()
	_p.set_speed(3.0)
	var overlay: BoardOverlay = _p.screen.board_frame.get_overlay()
	_p.press_run()
	await _p.wait_end()
	var banner_ok: bool = overlay.banner.visible
	var banner_bg: Color = _bg_of(overlay.banner)
	var banner_icons: String = _icons_of(overlay.banner)
	if await _wait_cond(func() -> bool: return _p.sh.ui().top_screen_id() == &"reward", 6000):
		_p.sh.ui().get_top_screen().call(&"handle_back")
		await _p.sh.idle(3)
	_p.screen.control_bar.reset_button.pressed.emit()
	await _p.sh.frames(3)
	Puzzle.set_program(_p.session(), _solution(P4Shell.W1_S01, false))
	await _p.sh.frames(2)
	_p.press_run()
	await _p.wait_end()
	await _p.sh.frames(3)
	if not banner_ok or not overlay.failure_panel.visible:
		_say("H07 outcome_success_vs_failure HUMAN — 배너 %s · 실패 패널 %s(실행이 그 상태에 닿지 않음)" % [banner_ok, overlay.failure_panel.visible])
	else:
		var colors: Dictionary = {"success": banner_bg, "failure": _bg_of(overlay.failure_panel)}
		var cues: Dictionary = {"success": banner_icons, "failure": _icons_of(overlay.failure_panel)}
		var p: PackedStringArray = Uxh.grayscale_problems("outcome", colors, cues)
		var detail: String = "ΔL*=%.1f success=%s[%s] failure=%s[%s]" % [absf(Uxh.lstar(banner_bg) - Uxh.lstar(colors["failure"] as Color)),
				banner_bg.to_html(false), banner_icons, (colors["failure"] as Color).to_html(false), cues["failure"]]
		_say("H07 outcome_success_vs_failure %s %s%s" % ["PASS" if p.is_empty() else "FAIL", detail, "" if p.is_empty() else " — " + p[0]])
	await _close_shell()
	var fails: Array = Array(_verdicts).filter(func(l: String) -> bool: return l.contains(" FAIL"))
	assert_int(_verdicts.size()).is_equal(4)
	assert_array(fails).override_failure_message("\n".join(PackedStringArray(fails))).is_empty()


# ------------------------------------------------------------------------------------------------ H02 · H10 · H13 실제 W1 화면
## 지금 맨 위 화면을 Compact 1280×720 × ko·en × 설정 조합 8로 잰다: H13 쓸 수 있음(실패) · H10 노드(실패 — 조합 첫째) · H02 자리(조합 첫째·ko).
## (P4-FT — RB-06) 고대비 켬 조합은 같은 움직임·글자 크기의 고대비 끔 조합(COMBOS에서 앞에 온다)과 테마 색 서명이 같으면 판정하지 않고
## _h13_not_judged에 센다(NOT_JUDGED — 미구현, 통과로 세지 않음). 서명이 다르면(고대비가 생기면) 판정한다
func _judge_screen(id: String, slots: Dictionary, problems: Array, per_screen: Dictionary, views: Dictionary) -> void:
	var settings: SettingsService = _p.services().settings
	for loc: String in ["ko", "en"]:
		settings.set_locale(loc)
		await _p.sh.frames(2)
		var plain_sig: Dictionary = {}                     # "움직임|글자 크기" → 고대비 끔 테마 색 서명
		for ci: int in range(Uxh.COMBOS.size()):
			var combo: Dictionary = Uxh.COMBOS[ci]
			settings.set_value(&"accessibility", &"reduce_motion", bool(combo["reduce_motion"]))
			settings.set_value(&"accessibility", &"high_contrast", bool(combo["high_contrast"]))
			settings.set_value(&"accessibility", &"text_size", String(combo["text_size"]))
			await _p.sh.frames(3)
			var root: Control = _p.sh.ui().get_top_screen()
			var view: Rect2 = _p.sh.ui().get_viewport().get_visible_rect()
			var where: String = "%s/%s [%s]" % [id, loc, Uxh.combo_label(combo)]
			var pair_key: String = "%s|%s" % [str(combo["reduce_motion"]), String(combo["text_size"])]
			var sig: Dictionary = Uxh.contrast_signature(root)
			if not bool(combo["high_contrast"]):
				plain_sig[pair_key] = sig
			elif not Uxh.contrast_applies(plain_sig.get(pair_key, {}) as Dictionary, sig):
				_h13_not_judged.append(where)
				continue
			_h13_judged[0] += 1
			problems.append_array(Array(Uxh.usable_problems(root, view, where)))
			if ci == 0:
				problems.append_array(Array(Uxh.node_problems(root, "%s/%s" % [id, loc])))
				if loc == "ko":
					var r: Dictionary = Uxh.role_rects(root, slots)
					if not r.is_empty():
						per_screen[id] = r
						views[id] = view.size
	settings.set_value(&"accessibility", &"reduce_motion", false)
	settings.set_value(&"accessibility", &"high_contrast", false)
	settings.set_value(&"accessibility", &"text_size", "normal")
	settings.set_locale("ko")
	await _p.sh.frames(2)


func test_uxh_real_w1_h02_h10_h13() -> void:
	_verdicts.clear()
	_h13_judged[0] = 0
	_h13_not_judged.clear()
	_p = P4Shell.new()
	await _p.open(self, {}, [P4Shell.W1_ROOT])
	var problems: Array = []
	var per_screen: Dictionary = {}
	var views: Dictionary = {}
	var visited: PackedStringArray = PackedStringArray()
	assert_bool(await _p.to_world_map()).is_true()
	await _judge_screen("world_map", MAP_SLOTS, problems, per_screen, views)
	visited.append(String(_p.sh.ui().top_screen_id()))
	var map: Control = _p.sh.ui().get_top_screen()
	(map.call(&"get_stages_button") as Button).pressed.emit()
	await _p.sh.idle(3)
	await _judge_screen("stage_select", REAL_SLOTS, problems, per_screen, views)
	visited.append(String(_p.sh.ui().top_screen_id()))
	_p.sh.ui().pop()
	await _p.sh.frames(2)
	_p.mark_stage_guides_seen(P4Shell.W1_S01)
	assert_bool(await _p.enter_world(P4Shell.W1, &"NpcLumi")).override_failure_message(str(_p.transitions)).is_true()
	if _p.sh.ui().top_screen_id() == &"cutscene":
		await _judge_screen("cutscene", REAL_SLOTS, problems, per_screen, views)
		visited.append("cutscene")
		await _skip_cutscene()
	await _judge_screen("explore_hud", REAL_SLOTS, problems, per_screen, views)
	visited.append(String(_p.sh.ui().top_screen_id()))
	assert_bool(await _p.enter_stage(P4Shell.W1_S01, _solution(P4Shell.W1_S01, true))).is_true()
	await _judge_screen("coding_editor", REAL_SLOTS, problems, per_screen, views)
	visited.append(String(_p.sh.ui().top_screen_id()))
	_p.screen.top_bar.mission_button.pressed.emit()
	await _p.sh.frames(3)
	if _p.sh.ui().top_screen_id() == &"mission_panel":
		await _judge_screen("mission_panel", REAL_SLOTS, problems, per_screen, views)
		visited.append("mission_panel")
		_p.sh.ui().close_modal(&"mission_panel")
		await _p.sh.frames(3)
	_p.set_speed(3.0)
	_p.press_run()
	await _p.wait_end()
	if await _wait_cond(func() -> bool: return _p.sh.ui().top_screen_id() == &"reward", 6000):
		_p.sh.ui().get_top_screen().call(&"finish_animation")
		await _judge_screen("reward", REAL_SLOTS, problems, per_screen, views)
		visited.append("reward")
	await _close_shell()
	# H10 — 모듈 문장(실제 res://modules 전부 ko·en — 출시 4개, P5-I: 견본 W2 루트를 뺐다)
	var load_problems: Array = []
	var texts: Dictionary = {}
	for root: String in [P4Shell.W1_ROOT]:
		var mods: Dictionary = Keys.load_modules(root, load_problems)
		for mid: Variant in mods.keys():
			for loc2: Variant in (mods[mid] as Dictionary).keys():
				var msgs: Dictionary = (mods[mid] as Dictionary)[loc2]
				for k: Variant in msgs.keys():
					texts["%s:%s" % [String(loc2), String(k)]] = msgs[k]
	assert_array(load_problems).is_empty()
	var h10_text: PackedStringArray = Uxh.text_problems(texts)
	problems.append_array(Array(h10_text))
	# H02 — 구역 밖 = 실패 · 화면끼리 자리 차이 = 사람 확인 요청 보고 줄(H02 방법 = 나란히 비교)
	var region: PackedStringArray = Uxh.slot_region_problems(per_screen, views)
	problems.append_array(Array(region))
	var pos: PackedStringArray = Uxh.position_problems(per_screen)
	for line: String in pos:
		print("UXH H02 HUMAN 사람 확인 요청 — %s" % line)
	var h13: Array = problems.filter(func(l: String) -> bool: return l.begins_with("UX-H13"))
	var h10: Array = problems.filter(func(l: String) -> bool: return l.begins_with("UX-H10"))
	print("UXH H13 %s screens=%s judged=%d problems=%d not_judged=%d" % ["PASS" if h13.is_empty() else "FAIL", str(visited), _h13_judged[0],
			h13.size(), _h13_not_judged.size()])
	if not _h13_not_judged.is_empty():                                          # (RB-06) 고대비 조합 = 미구현 — 판정 불가(통과로 세지 않음)
		print("UXH H13 NOT_JUDGED combos=%d (%s …) %s" % [_h13_not_judged.size(), _h13_not_judged[0], Uxh.HIGH_CONTRAST_NOT_JUDGED])
	assert_int(_h13_judged[0]).is_greater_equal(visited.size() * 2 * Uxh.judged_combos(false).size())
	print("UXH H10 %s screens=%d module_texts=%d problems=%d" % ["PASS" if h10.is_empty() else "FAIL", visited.size(), texts.size(), h10.size()])
	print("UXH H02 %s slots=%s region_problems=%d position_diffs=%d(사람 확인 요청)" % ["PASS" if region.is_empty() else "FAIL", str(per_screen.keys()),
			region.size(), pos.size()])
	assert_int(visited.size()).is_greater_equal(6)
	assert_int(texts.size()).is_greater(100)
	assert_int(per_screen.size()).is_greater_equal(3)
	assert_array(problems).override_failure_message("%d problems:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 40)))]).is_empty()
