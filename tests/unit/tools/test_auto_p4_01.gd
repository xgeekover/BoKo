extends GdUnitTestSuite
## AUTO-P4-01 틀(자동 대리 점검 — MAN-P4-01 객관 몫, Queen D-052·D-073) `tools/development/auto_playcheck/p4_*.gd`·`analyze_p4_flow.py`의
## **검출기 판별력** — 계획 표 밖 회귀 시험(ID 없음), headless C6. 검출기마다 **일부러 넣은 고장**을 잡는지 보인다(못 잡으면 실패):
##   A. 판정 함수(정적): 누를 수 없음(없음·숨음·꺼짐·넓이 없음·화면 밖) · 가림 · 빈 그림(한 색 / 무늬) · 보이는 글 · 놓을 자리
##   B. 분석기(하위 프로세스 `python3 -I`, 손으로 만든 실행 폴더): 결과 줄 없음 = 크래시 · 종료 코드 134 = 크래시 · `[BoKo ERROR]`·`SCRIPT ERROR` 줄 ·
##      stuck·not_found·blank 사건 · 깨끗한 실행 PASS · **고장을 넣었는데 아무 검출기도 안 걸리면 caught=no**(판별력 없음 표시)
##   C. 끝에서 끝(실제 셸을 headless 하위 프로세스로 — 메인 메뉴 → 시험 씬 → 견본 퍼즐(engine_lab.s01) → 팔레트에서 블록 넷 끌어 놓기 →
##      실행 → 성공 배너 → Esc 일시정지 → 메인 메뉴): 깨끗한 실행 PASS + 고장 crash·log_error·stuck·not_found·covered·wrong_value 각각 그 검출기로 FAIL.
##   (P4-FT — Queen D-086 · 반박 검토 RB-13) ⑥ 값·목적지 검출기(mismatch): 판정 함수(보상 화면에 그려진 별·카드 글 · 기대 = 마지막 보상) ·
##      분석기 mismatch 사건 · 끝에서 끝 목적지 확인(견본 퍼즐 stage_id)과 그 관찰을 바꾼 고장 wrong_value.
##      빈 그림(blank)은 그림이 있는 **창 실행 몫**(headless는 그림 판정 안 함 — A의 판정 함수 시험이 판별력을 보인다).
##   (P5-RF) 대본 밖 입력 가르기(표식 메타 · 엔진 입력 device < 0) · PcInput 키가 엔진 길을 지나도 표식이 남음 · 분석기 창 밖 손길 기록·환경 간섭 의심.
##      점검 노드가 실제로 막는지는 실제 셸 시험 tests/integration/ui/test_reward_focus_loss.gd.
## **실물**: 실제 셸 전부(App.boot·UIManager·화면·견본 모듈 engine_lab — 개발 인수 --module-root)·실제 입력 길(Viewport.push_input).
## **대역 없음**(B의 실행 폴더는 분석기 입력 견본 — 손으로 만든 글).

const P4Flow = preload("res://tools/development/auto_playcheck/p4_flow.gd")
const PcInputScript = preload("res://tools/development/auto_playcheck/pc_input.gd")
const ANALYZER := "tools/development/auto_playcheck/analyze_p4_flow.py"
const ROOT_REL := "test/auto_p4_01"
const FIXTURE_ROOT := "res://tests/fixtures/modules/p3_engine"

var _root := ""
var _ui: Control = null


func before_test() -> void:
	_root = SubprocessRunner.fresh_dir(ROOT_REL)
	_ui = Control.new()
	_ui.size = Vector2(1280, 720)
	add_child(_ui)


func after_test() -> void:
	_ui.queue_free()
	await get_tree().process_frame
	SubprocessRunner.remove_tree(_root)


# ------------------------------------------------------------------------------------------------ A. 판정 함수
func test_target_problems_catch_each_unpressable_kind() -> void:
	var view := Rect2(0, 0, 1280, 720)
	var b := Button.new()
	b.name = "Go"
	_ui.add_child(b)
	b.position = Vector2(100, 100)
	b.size = Vector2(200, 80)
	await get_tree().process_frame
	assert_str(P4Flow.target_problem(b, view)).is_empty()
	assert_str(P4Flow.target_problem(null, view)).is_equal("missing")
	b.disabled = true
	assert_str(P4Flow.target_problem(b, view)).is_equal("disabled")
	b.disabled = false
	b.visible = false
	assert_str(P4Flow.target_problem(b, view)).is_equal("hidden")
	b.visible = true
	b.position = Vector2(1400, 100)
	assert_str(P4Flow.target_problem(b, view)).is_equal("outside")
	var z := Control.new()                                                # 넓이 없는 컨트롤(단추는 테마 최소 크기가 있어 0으로 못 만든다)
	_ui.add_child(z)
	z.position = Vector2(100, 100)
	z.size = Vector2.ZERO
	var why: String = P4Flow.target_problem(z, view)
	assert_str(why).override_failure_message("got [%s] size %s" % [why, str(z.size)]).is_equal("no_area")


func test_cover_problem_names_the_covering_control() -> void:
	var b := Button.new()
	b.name = "Run"
	var icon := TextureRect.new()
	icon.name = "Icon"
	b.add_child(icon)
	var cover := Control.new()
	cover.name = "Veil"
	_ui.add_child(b)
	_ui.add_child(cover)
	assert_str(P4Flow.cover_problem(b, b)).is_empty()
	assert_str(P4Flow.cover_problem(b, icon)).is_empty()                  # 자손이 받으면 그 단추가 받은 것
	assert_str(P4Flow.cover_problem(b, cover)).is_equal("covered by Veil")
	assert_str(P4Flow.cover_problem(b, null)).starts_with("covered by nothing")


## (P5-I2) 칩 말풍선의 지나가는 사각형: 마우스가 받개(Catcher) 위여도 누를 자리가 pass_rect 안이고 패널 밖이면 가려진 것이 아니다(제품 `_input`이
## 말풍선만 닫고 그 누름을 아래 타일로 보낸다 — 대본 칩 → 타일 길). 패널 위 · 사각형 밖 · 받개가 아닌 덮개 = 가려짐 그대로
func test_popover_pass_rect_is_not_a_cover_but_its_panel_is() -> void:
	var pop := ParamPopover.new()
	_ui.add_child(pop)
	var area := Rect2(Vector2.ZERO, Vector2(1280, 720))
	var palette := Rect2(Vector2(1080, 168), Vector2(184, 368))
	pop.open(Rect2(Vector2(1000, 520), Vector2(48, 40)), area, "n1", &"value", 3, 0, 9, "", palette)
	await get_tree().process_frame
	var catcher: Control = pop.find_child("Catcher", false, false) as Control
	var panel_g: Rect2 = Rect2(pop.global_position + pop.panel_rect().position, pop.panel_rect().size)
	assert_object(catcher).is_not_null()
	var in_pass: Vector2 = Vector2(1170, 200)
	assert_bool(palette.has_point(in_pass) and not panel_g.has_point(in_pass)).override_failure_message("panel %s" % panel_g).is_true()
	assert_bool(P4Flow.passes_through(catcher, in_pass)).is_true()
	assert_bool(P4Flow.passes_through(catcher, Vector2(400, 300))).is_false()              # 팔레트 밖 = 받개가 받음(닫기)
	var both: Rect2 = palette.intersection(panel_g)                                       # 팔레트 위에 뜬 패널(Compact W4 꼴) — 그 자리는 패널 몫
	assert_bool(both.has_area()).override_failure_message("panel %s does not float over the palette" % panel_g).is_true()
	assert_bool(P4Flow.passes_through(catcher, both.get_center())).override_failure_message("panel %s" % panel_g).is_false()
	var veil := Control.new()
	veil.name = "Veil"
	_ui.add_child(veil)
	assert_bool(P4Flow.passes_through(veil, in_pass)).is_false()
	pop.open(Rect2(Vector2(1000, 520), Vector2(48, 40)), area, "n1", &"value", 3, 0, 9)   # 지나가는 사각형 없음
	assert_bool(P4Flow.passes_through(catcher, in_pass)).is_false()


func test_blank_picture_detector_separates_one_colour_from_a_drawn_screen() -> void:
	var flat := Image.create(320, 180, false, Image.FORMAT_RGB8)
	flat.fill(Color(0.74, 0.88, 1.0))                                     # 하늘색만(배경만 — 아무것도 그리지 않음)
	assert_bool(P4Flow.is_blank(P4Flow.picture_stats(flat))).is_true()
	var drawn := flat.duplicate() as Image
	drawn.fill_rect(Rect2i(40, 40, 120, 60), Color(0.12, 0.16, 0.23))     # 글자·단추 한 덩이
	assert_bool(P4Flow.is_blank(P4Flow.picture_stats(drawn))).is_false()
	var noise := Image.create(320, 180, false, Image.FORMAT_RGB8)          # 아주 옅은 차이(압축 잡음 수준) — 여전히 빈 그림
	noise.fill(Color(0.5, 0.5, 0.5))
	noise.set_pixel(5, 5, Color(0.51, 0.51, 0.51))
	assert_bool(P4Flow.is_blank(P4Flow.picture_stats(noise))).is_true()


func test_visible_text_and_drop_point() -> void:
	var panel := PanelContainer.new()
	panel.name = "Banner"
	var l := Label.new()
	l.text = "성공!"
	panel.add_child(l)
	_ui.add_child(panel)
	panel.position = Vector2(10, 10)
	panel.size = Vector2(300, 100)
	await get_tree().process_frame
	assert_bool(P4Flow.has_text(panel, "성공!")).is_true()
	assert_bool(P4Flow.has_text(panel, "실패")).is_false()
	l.visible = false
	assert_bool(P4Flow.has_text(panel, "성공!")).override_failure_message("hidden text must not count").is_false()
	assert_vector(P4Flow.drop_point(panel, [40, -6])).is_equal(Vector2(50, 104))
	assert_vector(P4Flow.drop_point(panel, [900, 10])).is_equal(Vector2(160, 60))      # 대상보다 크면 가운데


## (P4-FT — RB-13 ⑥) 보상 카드 글 읽기: 보이는 카드(이름) 아래 "+" 든 글 — 숨은 카드·다른 이름·숫자 없는 글은 읽지 않는다
func test_reward_card_text_reads_only_the_visible_value_line() -> void:
	var top := VBoxContainer.new()
	_ui.add_child(top)
	for spec: Array in [["Coins", "코인 +40", true], ["Xp", "XP +35", false], ["Other", "코인 +99", true]]:
		var card := PanelContainer.new()
		card.name = String(spec[0])
		top.add_child(card)
		var box := VBoxContainer.new()
		card.add_child(box)
		var title := Label.new()
		title.text = "보상"
		box.add_child(title)
		var value := Label.new()
		value.text = String(spec[1])
		box.add_child(value)
		card.visible = bool(spec[2])
	await get_tree().process_frame
	assert_str(P4Flow.card_text(top, "Coins")).is_equal("코인 +40")
	assert_str(P4Flow.card_text(top, "Xp")).is_equal("")                       # 숨은 카드 = 없음(그려지지 않은 값)
	assert_str(P4Flow.card_text(top, "Persistence")).is_equal("")


## (P5-RF) 대본 입력과 대본 밖 입력 가르기: 표식 메타(대본 _push · PcInput) = 대본 · 엔진이 만든 입력(device < 0) = 대본 밖으로 치지 않음 ·
## 표식 없는 OS 입력 = 대본 밖(점검 노드가 먹는다). 기록 한 줄 = 키 이름 · 단추 · 자리
func test_outside_input_is_told_apart_from_script_input() -> void:
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	assert_bool(P4Flow.is_script_input(esc)).override_failure_message("an unmarked key is outside input").is_false()
	esc.set_meta(P4Flow.OWN_INPUT_META, true)
	assert_bool(P4Flow.is_script_input(esc)).is_true()
	var internal := InputEventMouseMotion.new()
	internal.device = -2                                                  # InputEvent DEVICE_ID_INTERNAL(엔진 hover 갱신)
	assert_bool(P4Flow.is_script_input(internal)).is_true()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(560.25, 900.0)
	assert_bool(P4Flow.is_script_input(click)).is_false()
	var cd: Dictionary = P4Flow.describe_input(click)
	assert_array(cd.keys()).contains_exactly_in_any_order(["kind", "pressed", "button", "x", "y"])
	assert_str(String(cd["kind"])).is_equal("mouse_button")
	assert_bool(bool(cd["pressed"])).is_true()
	assert_int(int(cd["button"])).is_equal(1)
	assert_float(float(cd["x"])).is_equal_approx(560.3, 0.001)                # 0.1 단위로 자른 자리(이진 소수 꼬리는 근사로)
	assert_float(float(cd["y"])).is_equal_approx(900.0, 0.001)
	var back := InputEventKey.new()
	back.keycode = KEY_BACKSPACE
	assert_dict(P4Flow.describe_input(back)).is_equal({"kind": "key", "pressed": false, "key": "Backspace", "echo": false})
	assert_str(String(P4Flow.OWN_INPUT_META)).is_equal(String(PcInputScript.OWN_INPUT_META))


## (2026-12-26) 같은 키로 다른 쪽에 가야 할 때 도구는 한 틱 뗐다가 다시 누른다. 게임은 누른 키가 바뀔 때만 기준 yaw를 새로 잡으므로(PlayerController._input_view_yaw — A-02),
## 떼지 않으면 도구가 아는 방향과 보코가 가는 방향이 어긋난다: 카메라가 17° → 62°로 돌아온 뒤 50° 꺾을 때 W+A를 그대로 눌러 옛 방향으로 2초 더 걷고 다리 옆으로 떨어졌다
func test_pc_input_lifts_the_keys_when_the_same_keys_must_mean_a_new_direction() -> void:
	var inp: RefCounted = PcInputScript.new()
	var game_keys: String = ""                  # 게임 쪽 흉내: 누른 키가 바뀐 틱의 카메라 yaw를 기준으로 잡는다
	var game_yaw: float = 0.0
	var worst: float = 0.0
	var lifted: int = 0
	for tick: int in range(120):
		var cam_yaw: float = deg_to_rad(lerpf(17.0, 62.0, minf(float(tick) / 40.0, 1.0)))     # 자동 정렬로 도는 카메라
		var want_deg: float = 62.0 if tick < 60 else 112.0                                        # 60틱째에 다음 길목 쪽으로 꺾는다
		var want: float = deg_to_rad(want_deg)
		inp.steer(Vector3(-sin(want), 0.0, -cos(want)), false, cam_yaw)
		var keys: String = inp.move_combo()
		if keys != game_keys:
			game_yaw = cam_yaw
			game_keys = keys
		if keys == "":
			lifted += 1
			continue
		var going: float = game_yaw - float(PcInputScript.SECTORS.find(keys)) * PI * 0.25
		worst = maxf(worst, absf(rad_to_deg(angle_difference(going, want))))
	inp.release_all()
	assert_float(worst).override_failure_message("Boko walks %.1f° away from where the script wants to go" % worst).is_less_equal(PcInputScript.KEEP_DEG + 0.5)
	assert_int(lifted).override_failure_message("keys were up for %d ticks" % lifted).is_between(1, 3)


## (P5-RF) PcInput(키 — Input.parse_input_event, 엔진 창 길)로 넣은 키는 노드 _input에 표식을 단 채 닿는다(대본 걷기 W·A·S·D를 점검 노드가 먹지 않는다)
func test_pc_input_keys_keep_the_script_mark_through_the_engine() -> void:
	var probe := _InputProbe.new()
	add_child(probe)
	var inp: RefCounted = PcInputScript.new()
	inp.call(&"key", "Q", true)
	inp.call(&"key", "Q", false)
	await get_tree().process_frame
	probe.queue_free()
	assert_int(probe.keys.size()).override_failure_message("PcInput keys did not reach _input").is_greater_equal(2)
	for marked: bool in probe.keys:
		assert_bool(marked).override_failure_message("a PcInput key lost the script mark on the way to _input").is_true()


class _InputProbe:
	extends Node
	var keys: Array[bool] = []

	func _input(event: InputEvent) -> void:
		if event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_Q:
			keys.append(P4Flow.is_script_input(event))


# ------------------------------------------------------------------------------------------------ B. 분석기
func _write(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


## 손으로 만든 실행 폴더 → 분석기 → {exit, last, summary}
func _analyze(run_name: String, stdout: String, events: Array, meta: Dictionary, code: int) -> Dictionary:
	var d := _root.path_join(run_name)
	_write(d.path_join("stdout.log"), stdout)
	var lines := PackedStringArray()
	for e: Variant in events:
		lines.append(JSON.stringify(e))
	_write(d.path_join("events.jsonl"), "\n".join(lines) + "\n")
	if not meta.is_empty():
		_write(d.path_join("meta.json"), JSON.stringify(meta))
	var r := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root().path_join(ANALYZER), d, "--exit", str(code)]), 60)
	var out := String(r["output"])
	assert_str(out).not_contains("Traceback")
	var last: PackedStringArray = SubprocessRunner.lines_with_prefix(out, "AUTO_P4_01_VERDICT RESULT:")
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(d.path_join("summary.json")))
	return {"exit": int(r["exit"]), "last": last[0] if not last.is_empty() else "", "summary": parsed if parsed is Dictionary else {}}


const OK_LINE := "AUTO_P4_01 RESULT: DONE plan=p3_shell steps=2/2 findings=0 fault=none\n"
const META_OK: Dictionary = {"plan": "p3_shell", "steps_done": 2, "steps_total": 2, "fault": ""}


func test_analyzer_passes_a_clean_run_and_catches_each_detector() -> void:
	var clean := _analyze("clean", OK_LINE, [{"type": "shot", "screen": "main_menu", "judged": true, "file": "shots/00.png"}], META_OK, 0)
	assert_int(int(clean["exit"])).override_failure_message(str(clean)).is_equal(0)
	assert_str(String(clean["last"])).starts_with("AUTO_P4_01_VERDICT RESULT: PASS crash=0 log_error=0 stuck=0 not_found=0 blank=0")
	# ① 크래시 — 결과 줄 없음 / 종료 코드 134
	var no_line := _analyze("no_line", "[BoKo INFO] boot\n", [], {}, 0)
	assert_str(String(no_line["last"])).contains("crash=1")
	var sig := _analyze("sig", OK_LINE, [], META_OK, 134)
	assert_str(String(sig["last"])).contains("crash=1")
	# ② BokoLog ERROR · 엔진 SCRIPT ERROR
	var err := _analyze("err", "ERROR: [BoKo ERROR] save: write failed {}\nSCRIPT ERROR: Invalid call\n" + OK_LINE, [], META_OK, 0)
	assert_str(String(err["last"])).contains("log_error=2")
	assert_str(String(err["last"])).starts_with("AUTO_P4_01_VERDICT RESULT: FAIL")
	# ③ ④ ⑤ 프로세스 안 검출기 사건
	var found := _analyze("found", OK_LINE.replace("findings=0", "findings=3"), [
			{"type": "finding", "detector": "stuck", "step": "run", "want": {"screen": "x"}},
			{"type": "finding", "detector": "not_found", "step": "open", "target": "OpenSample", "reason": "covered by Veil"},
			{"type": "finding", "detector": "blank", "step": "screen:main_menu", "screen": "main_menu"}], META_OK, 1)
	assert_str(String(found["last"])).contains("stuck=1 not_found=1 blank=1")
	# ⑥ 값·목적지(P4-FT — RB-13): 들어간 스테이지·그려진 보상 값이 기대와 다름
	var wrong := _analyze("wrong", OK_LINE.replace("findings=0", "findings=1"), [
			{"type": "finding", "detector": "mismatch", "step": "s04_start", "check": "stage", "want": "adventure_island.s04",
				"got": "adventure_island.s03"}], META_OK, 1)
	assert_str(String(wrong["last"])).starts_with("AUTO_P4_01_VERDICT RESULT: FAIL")
	assert_str(String(wrong["last"])).contains("mismatch=1")
	# 걸음이 끝까지 가지 않음 = FAIL(검출기 0이어도)
	var short := _analyze("short", OK_LINE, [], {"plan": "p3_shell", "steps_done": 1, "steps_total": 2, "fault": ""}, 0)
	assert_str(String(short["last"])).starts_with("AUTO_P4_01_VERDICT RESULT: FAIL")
	# 그림 없는 실행(headless) = 그림 판정 안 함(실패로도 통과로도 세지 않음 — 요약에 적음)
	assert_str(String((short["summary"] as Dictionary).get("picture", ""))).starts_with("판정 안 함")


## 고장을 넣었는데 그 검출기가 걸리지 않으면 caught=no — 판별력 없는 검출기를 통과로 세지 않게
func test_analyzer_marks_a_fault_that_no_detector_caught() -> void:
	var missed := _analyze("missed", OK_LINE, [{"type": "fault", "fault": "stuck"}], {"plan": "p3_shell", "steps_done": 2, "steps_total": 2,
			"fault": "stuck"}, 0)
	assert_str(String(missed["last"])).ends_with("fault=stuck caught=no")
	assert_bool(bool((missed["summary"] as Dictionary).get("fault_caught", true))).is_false()
	var hit := _analyze("hit", OK_LINE, [{"type": "fault", "fault": "covered"}, {"type": "finding", "detector": "not_found", "step": "s"}],
			{"plan": "p3_shell", "steps_done": 1, "steps_total": 2, "fault": "covered"}, 1)
	assert_str(String(hit["last"])).ends_with("fault=covered caught=yes")
	var wv := _analyze("wv", OK_LINE, [{"type": "fault", "fault": "wrong_value"}, {"type": "finding", "detector": "mismatch", "step": "s"}],
			{"plan": "p3_shell", "steps_done": 1, "steps_total": 2, "fault": "wrong_value"}, 1)
	assert_str(String(wv["last"])).ends_with("fault=wrong_value caught=yes")
	var wv_missed := _analyze("wv_missed", OK_LINE, [{"type": "fault", "fault": "wrong_value"}, {"type": "finding", "detector": "stuck", "step": "s"}],
			{"plan": "p3_shell", "steps_done": 1, "steps_total": 2, "fault": "wrong_value"}, 1)
	assert_str(String(wv_missed["last"])).ends_with("fault=wrong_value caught=no")         # 다른 검출기가 걸려도 ⑥이 아니면 못 잡은 것


## (P5-RF) 창 밖 손길 기록 — 판정은 그대로(⑥ 1 = FAIL) · 결과가 난 걸음에 포커스 변화·대본 밖 입력이 있으면 env_suspect_steps · summary.md
## "환경 간섭 의심" · ⑥ 줄에 그때 맨 위 화면. 손길이 다른 걸음에만 있으면 의심 걸음 없음
func test_analyzer_reports_outside_touches_and_suspects_the_step() -> void:
	var ev: Array = [
		{"type": "step", "id": "w1_s05_run", "do": "click"},
		{"type": "focus", "what": "app_out", "step": "w1_s05_run", "screen": "reward"},
		{"type": "step", "id": "w1_s06_run", "do": "click"},
		{"type": "focus", "what": "app_out", "step": "w1_s06_run", "screen": "reward"},
		{"type": "external_input", "kind": "key", "key": "Escape", "pressed": true, "step": "w1_s06_run", "blocked": true},
		{"type": "focus", "what": "app_in", "step": "w1_s06_run", "screen": "reward"},
		{"type": "finding", "detector": "mismatch", "step": "w1_s06_run", "check": "reward.stars", "want": 3, "got": 0, "screen": "coding_editor"}]
	var got := _analyze("env", OK_LINE.replace("findings=0", "findings=1"), ev,
			{"plan": "all_worlds", "steps_done": 1, "steps_total": 2, "fault": "", "external_inputs": 1, "external_moves": 7}, 1)
	assert_str(String(got["last"])).starts_with("AUTO_P4_01_VERDICT RESULT: FAIL")
	assert_str(String(got["last"])).contains("mismatch=1")
	var s: Dictionary = got["summary"]
	assert_array(s.get("env_suspect_steps", []) as Array).is_equal(["w1_s06_run"])
	assert_int(int(s.get("external_inputs", -1))).is_equal(1)
	assert_int(int(s.get("external_moves", -1))).is_equal(7)
	assert_int(int(s.get("focus_changes", -1))).is_equal(3)
	var md: String = FileAccess.get_file_as_string(_root.path_join("env").path_join("summary.md"))
	assert_str(md).contains("환경 간섭 의심")
	assert_str(md).contains("(맨 위 coding_editor)")
	var calm := _analyze("calm", OK_LINE.replace("findings=0", "findings=1"), [
		{"type": "focus", "what": "app_out", "step": "w1_s05_run"},
		{"type": "finding", "detector": "mismatch", "step": "w1_s06_run", "check": "reward.stars", "want": 3, "got": 0}],
		{"plan": "all_worlds", "steps_done": 1, "steps_total": 2, "fault": ""}, 1)
	assert_array((calm["summary"] as Dictionary).get("env_suspect_steps", [0]) as Array).is_empty()
	assert_str(FileAccess.get_file_as_string(_root.path_join("calm").path_join("summary.md"))).not_contains("환경 간섭 의심")


# ------------------------------------------------------------------------------------------------ C. 끝에서 끝(실제 셸, headless 하위 프로세스)
## 실제 셸 하나를 띄워 대본을 밟고 분석기까지 → 마지막 판정 줄
func _e2e(run_name: String, fault: String, fault_step: String = "") -> Dictionary:
	var d := _root.path_join(run_name)
	var home := _root.path_join(run_name + "_home")
	DirAccess.make_dir_recursive_absolute(d)
	DirAccess.make_dir_recursive_absolute(home.path_join("Library/Application Support/Godot"))
	var argv := PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", SubprocessRunner.repo_root(), "--script",
			"res://tools/development/auto_playcheck/p4_main.gd", "--", "--out=" + d, "--module-root=" + FIXTURE_ROOT])
	if fault != "":
		argv.append("--fault=" + fault)
	if fault_step != "":
		argv.append("--fault-step=" + fault_step)
	var r := SubprocessRunner.run(argv, 180, {"HOME": home, "XDG_DATA_HOME": home.path_join(".local/share"),
			"XDG_CONFIG_HOME": home.path_join(".config")})
	_write(d.path_join("stdout.log"), String(r["output"]))
	var a := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root().path_join(ANALYZER), d, "--exit",
			str(int(r["exit"]))]), 60)
	var last: PackedStringArray = SubprocessRunner.lines_with_prefix(String(a["output"]), "AUTO_P4_01_VERDICT RESULT:")
	return {"exit": int(r["exit"]), "verdict": last[0] if not last.is_empty() else "", "stdout": String(r["output"]), "dir": d}


## (P6-I0) 끝 코드 0 = 끝낼 때 abort 134가 없다(셸이 넣은 정적 실행기 람다 — BUG-0066)
## @test-id BUG-0066
func test_e2e_clean_run_walks_menu_to_puzzle_and_back() -> void:
	var got := _e2e("clean", "")
	assert_int(int(got["exit"])).override_failure_message(String(got["stdout"]).right(3000)).is_equal(0)
	assert_str(String(got["verdict"])).override_failure_message(String(got["stdout"]).right(3000)) \
		.starts_with("AUTO_P4_01_VERDICT RESULT: PASS crash=0 log_error=0 stuck=0 not_found=0 blank=0")
	assert_array(Array(SubprocessRunner.lines_with_prefix(String(got["stdout"]), "AUTO_P4_01 RESULT: DONE plan=p3_shell steps=11/11"))).has_size(1)
	var summary: Variant = JSON.parse_string(FileAccess.get_file_as_string(String(got["dir"]).path_join("summary.json")))
	assert_array((summary as Dictionary)["screens"] as Array).contains(["main_menu", "content:TestScene", "coding_editor", "pause"])


func test_e2e_each_injected_fault_is_caught_by_its_detector() -> void:
	var expect: Dictionary = {"crash": "crash=1", "log_error": "log_error=1", "stuck": "stuck=1", "not_found": "not_found=1",
			"covered": "not_found=1", "wrong_value": "mismatch=1"}
	for fault: String in ["crash", "log_error", "stuck", "not_found", "covered", "wrong_value"]:
		var got := _e2e("fault_" + fault, fault, "open_puzzle" if fault == "wrong_value" else "")   # ⑥은 값 확인이 있는 걸음(견본 퍼즐 목적지)
		var v := String(got["verdict"])
		assert_str(v).override_failure_message("%s: %s\n%s" % [fault, v, String(got["stdout"]).right(1500)]) \
			.starts_with("AUTO_P4_01_VERDICT RESULT: FAIL")
		assert_str(v).override_failure_message("%s: %s" % [fault, v]).contains(String(expect[fault]))
		assert_str(v).override_failure_message("%s: %s" % [fault, v]).ends_with("fault=%s caught=yes" % fault)
