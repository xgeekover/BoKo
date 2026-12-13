extends GdUnitTestSuite
## (P6-PC — 화면 기능 시험, 계획 ID 없음) 보호자 공간 `parent_corner`(WF-11 2절 · UI_UX_SPEC 2.1절 · 10.2절)와 메인 메뉴 👪(WF-02):
## ① 입구 = 2초 꾹 누르기(마우스 · 키보드 Space) — 일찍 떼면 0부터 · 짧게 누름(`pressed`)은 아무 일 없음 · 시간원 = FakeClock
## ② 내용: 진행 요약(섬·스테이지·별·플레이 시간) · 아이가 배운 것(학습 목표 ✔/○ = learning_progress) · 섬 정보(오류 코드 없이) · 저장 위치 글(**사용자 이름 없이**)
## ③ 쉬어 가기 간격 선택 = 설정 `parental.break_reminder_min` 쓰기
## ④ 진행 처음부터 = 3초 꾹 → 확인 대화 상자(기본 포커스 = 취소 · Esc = 취소) → 확인이면 지우기 전 기록 보관(`slot_1.reset-<t>.json`) + 새 저장 + 토스트 +
##   메인 메뉴로(등록 뒤) · 메인 메뉴가 「시작하기」로 바뀜. 실행기가 없으면 위험 구역 숨김 · 메인 메뉴 밖에서 열면 누를 수 없음(까닭 한 줄)
## ⑤ 배치: ko·en·xx × 글자 보통·크게 × UI 배율 자동·1.5(Compact) × 고대비 끔·켬 — 화면 밖·겹침·글자 넘침 없음 · 누를 것 ≥ 64×64(넘겨서)
## ⑥ 메인 메뉴 👪: 등록돼 있을 때만 보이고, 누르면 `push(&"parent_corner", {})`(등록 전 = 시험 안 UIManager 대역 하위 클래스로 요청만 잰다)
## 등록(I0) 전에는 화면 씬을 직접 띄운다(push와 같은 호스트 UIManager/ScreenHost의 맨 위 자식 — 같은 테마). 등록 뒤엔 실제 push로 열고 뒤로 = pop까지 단언한다.
## **실물**: 셸(App.boot·UIManager·테마·Core 카탈로그 ko·en + 의사 로케일 xx)·W1~ 모듈·SaveManager·ProgressionService·SettingsService·
##   ParentCornerScreen·ParentHoldButton·확인 대화 상자·메인 메뉴. **대역**: TestServices(FakeClock·FakePlatform·InMemorySaveStorage).

const P4Shell = preload("res://tests/support/p4_shell.gd")
const Windowed = preload("res://tests/ui/test_puzzle_layout_windowed.gd")
const UiCheck = preload("res://tools/development/ui_check.gd")
const ScreenScene: PackedScene = preload("res://presentation/menus/parent/parent_corner_screen.tscn")
const MenuScene: PackedScene = preload("res://presentation/menus/main_menu/main_menu_screen.tscn")
const W1: StringName = &"adventure_island"
const LANGS: Array[String] = ["ko", "en", "xx"]
const TEXT_SIZES: Array[String] = ["normal", "large"]
const UI_SCALES: Array[float] = [0.0, 1.5]
const FAKE_USER: String = "someone"

var _p: P4Shell = null
var _direct: Control = null


## 메인 메뉴 👪 요청만 재는 UIManager 대역(트리에 붙이지 않는다) — 이름 접두는 R-17(대역 이름 = tests/support)에 걸리지 않게
class MenuUiProbe:
	extends UIManager

	var registered: bool = false
	var pushed: Array = []

	func has_screen(screen_id: StringName) -> bool:
		if screen_id == ParentCornerScreen.ID:
			return registered
		return super(screen_id)

	func push(screen_id: StringName, args: Dictionary = {}) -> Control:
		pushed.append([screen_id, args])
		return null


func before_test() -> void:
	_p = P4Shell.new()
	await _p.open(self)
	_direct = null


func after_test() -> void:
	var s: AppServices = _p.services()
	s.settings.set_value(&"accessibility", &"high_contrast", false)
	s.settings.set_value(&"accessibility", &"text_size", "normal")
	s.settings.set_value(&"display", &"ui_scale_auto", true)
	s.settings.set_value(&"parental", &"break_reminder_min", 0)
	s.localization.set_locale("ko")
	ParentCornerScreen.default_reset_executor = Callable()
	if _direct != null and is_instance_valid(_direct):
		_direct.queue_free()
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


# ------------------------------------------------------------------ 도우미

## 보호자 공간을 연다 — 등록돼 있으면 실제 push, 아니면 씬을 직접(UIManager 아래 맨 위 자식)
func _open() -> ParentCornerScreen:
	var ui: UIManager = _p.sh.ui()
	var scr: ParentCornerScreen = null
	if ui.has_screen(ParentCornerScreen.ID):
		scr = ui.push(ParentCornerScreen.ID, {}) as ParentCornerScreen
	else:
		scr = ScreenScene.instantiate() as ParentCornerScreen
		scr.setup(_p.services(), {})
		scr.bind_ui(ui)
		ui.get_node(^"ScreenHost").add_child(scr)   # push와 같은 곳(테마가 걸린 호스트) — 맨 위 자식
		_direct = scr
	await _p.sh.frames(2)
	return scr


func _fake() -> FakeClock:
	return _p.services().clock as FakeClock


func _mouse(at: Vector2, pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	ev.position = at
	ev.global_position = at
	get_viewport().push_input(ev, true)
	await _p.sh.frames(1)


func _key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	get_viewport().push_input(ev, true)
	await _p.sh.frames(1)


## 꾹 단추를 ms 동안 누른다(마우스 — 시계는 FakeClock으로 옮긴다). release = 떼기까지
func _hold(b: ParentHoldButton, ms: int, release: bool = true) -> void:
	var at: Vector2 = b.get_global_rect().get_center()
	await _mouse(at, true)
	assert_bool(b.is_holding()).override_failure_message("%s did not start holding" % b.name).is_true()
	_fake().advance(ms)
	b.poll()
	await _p.sh.frames(1)
	if release:
		await _mouse(at, false)


func _unlock(scr: ParentCornerScreen) -> void:
	await _hold(scr.find_child("GateHold", true, false) as ParentHoldButton, ParentCornerScreen.GATE_HOLD_MS)
	assert_bool(scr.is_unlocked()).is_true()
	await _p.sh.frames(2)


func _toast_key() -> String:
	var t: Control = _p.sh.ui().get_toast_node()
	if t == null:
		return ""
	for n: Node in t.find_children("*", "Label", true, false):
		if n is LocText:
			return (n as LocText).get_key()
	return ""


## 진행 한 줄(저장 SaveData를 직접 — test_menu_p4.put_stage와 같은 방법)
func _put_stage(stage_id: StringName, stars: int) -> void:
	_p.services().save.get_data().stages[String(stage_id)] = {"completed": true, "best_stars": stars, "attempts": 1}


# ------------------------------------------------------------------ ① 입구

func test_gate_mouse_hold_two_seconds_and_early_release_resets() -> void:
	var scr: ParentCornerScreen = await _open()
	var gate: ParentHoldButton = scr.find_child("GateHold", true, false) as ParentHoldButton
	assert_object(gate).is_not_null()
	assert_vector(gate.size).is_greater_equal(ParentCornerScreen.GATE_SIZE)
	assert_bool(gate.has_focus()).override_failure_message("gate is not the first focus").is_true()
	assert_bool((scr.find_child("Content", true, false) as Control).visible).is_false()
	# 일찍 떼면 0부터
	await _hold(gate, 1500)
	assert_bool(scr.is_unlocked()).is_false()
	assert_float(gate.get_progress()).is_equal(0.0)
	await _hold(gate, 1500, false)
	assert_float(gate.get_progress()).is_equal_approx(0.75, 0.001)
	assert_bool(scr.is_unlocked()).override_failure_message("earlier hold time carried over").is_false()
	_fake().advance(499)
	gate.poll()
	assert_bool(scr.is_unlocked()).is_false()
	_fake().advance(1)
	gate.poll()
	await _p.sh.frames(2)
	assert_bool(scr.is_unlocked()).is_true()
	await _mouse(gate.get_global_rect().get_center(), false)
	assert_bool((scr.find_child("Gate", true, false) as Control).visible).is_false()
	assert_bool((scr.find_child("Content", true, false) as Control).visible).is_true()
	assert_bool((scr.find_child("Back", true, false) as Button).has_focus()).is_true()


func test_gate_keyboard_hold_and_short_press_do_nothing_early() -> void:
	var scr: ParentCornerScreen = await _open()
	var gate: ParentHoldButton = scr.find_child("GateHold", true, false) as ParentHoldButton
	gate.pressed.emit()                         # 짧게 누름 신호(화면 순회 등)는 열지 않는다
	await _p.sh.frames(1)
	assert_bool(scr.is_unlocked()).is_false()
	gate.grab_focus()
	await _key(KEY_SPACE, true)
	assert_bool(gate.is_holding()).override_failure_message("Space did not start the hold").is_true()
	_fake().advance(1000)
	gate.poll()
	await _key(KEY_SPACE, false)                # 1초에 뗌 → 0
	assert_bool(scr.is_unlocked()).is_false()
	assert_float(gate.get_progress()).is_equal(0.0)
	await _key(KEY_ENTER, true)
	_fake().advance(ParentCornerScreen.GATE_HOLD_MS)
	gate.poll()
	await _p.sh.frames(1)
	assert_bool(scr.is_unlocked()).override_failure_message("Enter hold did not open the corner").is_true()
	await _key(KEY_ENTER, false)
	# 뒤로 = pop(등록 뒤 — 실제 스택) / 등록 전 = 처리함(true)
	var ui: UIManager = _p.sh.ui()
	if ui.has_screen(ParentCornerScreen.ID):
		assert_str(String(ui.top_screen_id())).is_equal(String(ParentCornerScreen.ID))
		assert_bool(ui.back()).is_true()
		await _p.sh.frames(2)
		assert_str(String(ui.top_screen_id())).is_equal("main_menu")
	else:
		assert_bool(scr.handle_back()).is_true()


# ------------------------------------------------------------------ ② 내용

func test_content_values_islands_and_save_path_without_user_name() -> void:
	var s: AppServices = _p.services()
	var fp: FakePlatform = s.platform as FakePlatform
	fp.user_data_dir_display = "/".join(PackedStringArray(["", "Users", FAKE_USER, "Library", "Application Support", "BoKo"]))
	var stages: Array[StageDefinition] = s.worlds.list_stages(W1)
	assert_int(stages.size()).is_greater(2)
	_put_stage(stages[0].stage_id, 3)
	_put_stage(stages[1].stage_id, 2)
	s.save.get_data().stats["play_time_sec"] = 3 * 3600 + 20 * 60 + 59
	var scr: ParentCornerScreen = await _open()
	await _unlock(scr)
	# 진행 요약 — 등록된 월드·스테이지를 시험이 따로 센다
	var worlds_total: int = 0
	var stages_total: int = 0
	for rw: RegisteredWorld in s.worlds.list_worlds():
		worlds_total += 1
		stages_total += rw.stages.size()
	var line: LocText = scr.find_child("SummaryLine", true, false) as LocText
	assert_dict(line.get_args()).is_equal({"worlds_done": 0, "worlds_total": worlds_total, "stages_done": 2, "stages_total": stages_total,
			"stars": s.progression.get_profile_summary().get("stars_total", 0), "play_time_sec": 12059})
	assert_int(int(line.get_args()["stars"])).is_equal(5)
	var play: LocText = scr.find_child("PlayTime", true, false) as LocText
	assert_dict(play.get_args()).is_equal({"hours": 3, "minutes": 20})
	assert_str(play.text).is_equal("플레이 시간 3시간 20분")
	# 아이가 배운 것 — 목표 줄 수 · ✔/○ = learning_progress
	var learned: Control = scr.find_child("Learned", true, false) as Control
	var rows: int = 0
	for rw2: RegisteredWorld in s.worlds.list_worlds():
		var progress: Dictionary = s.progression.learning_progress(rw2.module_id)
		for o: LearningObjective in s.worlds.list_objectives(rw2.module_id):
			rows += 1
			var row: Control = learned.find_child("Objective_" + String(o.objective_id).replace(".", "_"), true, false) as Control
			assert_object(row).override_failure_message("no row for %s" % o.objective_id).is_not_null()
			var p: Dictionary = progress.get(o.objective_id, {}) as Dictionary
			var done: bool = int(p.get("total", 0)) > 0 and int(p.get("completed", 0)) >= int(p.get("total", 0))
			assert_bool(bool(row.find_child("Mark", false, false).get(&"done"))).override_failure_message(String(o.objective_id)).is_equal(done)
	assert_int(rows).is_greater(0)
	assert_int(learned.find_children("Objective_*", "HBoxContainer", true, false).size()).is_equal(rows)
	# 섬 정보 — 보고서 요약(오류 코드 없음)
	var report: ModuleLoadReport = s.modules.get_report()
	var islands: LocText = scr.find_child("Islands", true, false) as LocText
	var bad: int = report.module_count() - report.count_status(&"loaded")
	assert_str(islands.get_key()).is_equal("core.parent.islands.all_ok" if bad == 0 else "core.parent.islands.some_bad")
	assert_int(int(islands.get_args()["count"])).is_equal(report.module_count())
	for v: Variant in islands.get_args().values():
		assert_int(typeof(v)).is_equal(TYPE_INT)     # 숫자만 — 모듈 ID·오류 코드 없음
	# 저장 위치 — 사용자 이름 없이(홈 = ~)
	var shown: String = scr.get_save_path_text()
	assert_str(shown).contains("~/Library/Application Support/BoKo/saves")
	assert_str(shown).not_contains(FAKE_USER)
	assert_str(shown).not_contains("Users")
	# OD-30 자리 · 약속 넷 · 함께 하는 방법
	assert_object(scr.find_child("Help", true, false)).is_not_null()
	assert_int(scr.find_child("Promise", true, false).find_children("Promise_*", "HBoxContainer", true, false).size()).is_equal(4)
	assert_object(scr.find_child("Howto", true, false)).is_not_null()


## 저장 위치 줄이기(순수 함수) — 홈·윈도 사용자 폴더의 이름을 지운다. 그 밖은 그대로
func test_save_path_display_hides_user_names() -> void:
	var mac: String = "/".join(PackedStringArray(["", "Users", FAKE_USER, "Library", "Application Support", "BoKo"]))
	assert_str(ParentCornerModel.save_dir_display(mac)).is_equal("~/Library/Application Support/BoKo/saves")
	var linux: String = "/".join(PackedStringArray(["", "home", FAKE_USER, ".local", "share", "BoKo"]))
	assert_str(ParentCornerModel.save_dir_display(linux)).is_equal("~/.local/share/BoKo/saves")
	var win: String = "\\".join(PackedStringArray(["C:", "Users", FAKE_USER, "AppData", "Roaming", "BoKo"]))
	assert_str(ParentCornerModel.save_dir_display(win)).is_equal("%APPDATA%\\BoKo\\saves")
	var win_other: String = "\\".join(PackedStringArray(["D:", "Users", FAKE_USER, "Games", "BoKo"]))
	assert_str(ParentCornerModel.save_dir_display(win_other)).is_equal("%USERPROFILE%\\Games\\BoKo\\saves")
	assert_str(ParentCornerModel.save_dir_display("user://")).is_equal("user://saves")
	assert_str(ParentCornerModel.save_dir_display("")).is_equal("")
	for p: String in [mac, linux, win, win_other]:
		assert_str(ParentCornerModel.save_dir_display(p)).not_contains(FAKE_USER)
	assert_dict(ParentCornerModel.play_time_parts(59)).is_equal({"hours": 0, "minutes": 0})
	assert_dict(ParentCornerModel.play_time_parts(7322)).is_equal({"hours": 2, "minutes": 2})
	assert_dict(ParentCornerModel.island_info(null)).is_equal({"key": "core.parent.islands.none", "args": {}})


# ------------------------------------------------------------------ ③ 쉬어 가기 간격

func test_break_interval_choice_writes_the_setting() -> void:
	var s: AppServices = _p.services()
	var scr: ParentCornerScreen = await _open()
	await _unlock(scr)
	var b30: Button = scr.find_child("Break_30", true, false) as Button
	assert_str(String((scr.find_child("Break_0", true, false) as Button).theme_type_variation)).is_equal("SelectedButton")
	b30.pressed.emit()
	assert_int(int(s.settings.get_settings().get_value("parental", "break_reminder_min"))).is_equal(30)
	assert_str(String(b30.theme_type_variation)).is_equal("SelectedButton")
	assert_str(String((scr.find_child("Break_0", true, false) as Button).theme_type_variation)).is_equal("SecondaryButton")
	(scr.find_child("Break_0", true, false) as Button).pressed.emit()
	assert_int(int(s.settings.get_settings().get_value("parental", "break_reminder_min"))).is_equal(0)
	for m: int in ParentCornerScreen.BREAK_CHOICES:
		var b: Button = scr.find_child("Break_%d" % m, true, false) as Button
		assert_int(b.focus_mode).is_equal(Control.FOCUS_ALL)


# ------------------------------------------------------------------ ④ 진행 처음부터

func test_erase_needs_hold_and_confirm_and_keeps_a_copy() -> void:
	var s: AppServices = _p.services()
	var ui: UIManager = _p.sh.ui()
	var stages: Array[StageDefinition] = s.worlds.list_stages(W1)
	_put_stage(stages[0].stage_id, 3)
	s.save.get_data().nickname = "Mina"
	assert_bool(s.game.has_save()).is_true()
	assert_int(s.save.save_now(&"test")).is_equal(OK)
	var storage: InMemorySaveStorage = s.save_storage as InMemorySaveStorage
	var menu: Control = ui.get_top_screen()
	assert_str(String(ui.top_screen_id())).is_equal("main_menu")
	var scr: ParentCornerScreen = await _open()
	scr.set_reset_executor(func(sv: AppServices) -> Result: return sv.save.reset_progress())
	await _unlock(scr)
	var erase: ParentHoldButton = scr.find_child("EraseHold", true, false) as ParentHoldButton
	assert_bool(erase.is_visible_in_tree()).is_true()
	assert_bool(erase.disabled).is_false()
	assert_int(erase.hold_ms).is_equal(3000)
	(scr.find_child("Content", true, false) as ScrollContainer).ensure_control_visible(erase)
	await _p.sh.frames(2)
	# 2.9초에 떼면 아무 일 없음
	await _hold(erase, 2900)
	assert_str(String(ui.top_screen_id())).is_not_equal("confirm")
	# 3초 꾹 → 확인 대화 상자(기본 포커스 = 취소) → Esc = 취소(지우지 않음, 포커스 = 꾹 단추)
	await _hold(erase, 3000)
	assert_str(String(ui.top_screen_id())).is_equal("confirm")
	var dialog: Control = ui.get_top_screen()
	assert_str((dialog.find_child("Title", true, false) as Label).text).is_equal("core.dialog.erase.title")
	assert_str((dialog.find_child("Body", true, false) as Label).text).is_equal("core.parent.erase.body")
	assert_bool((dialog.find_child("Cancel", true, false) as Button).has_focus()).is_true()
	assert_bool(ui.back()).is_true()
	await _p.sh.frames(2)
	assert_str(String(ui.top_screen_id())).is_not_equal("confirm")
	assert_bool(s.game.has_save()).override_failure_message("Esc erased the progress").is_true()
	assert_bool(erase.has_focus()).is_true()
	# 다시 3초 꾹 → 확인 → 지움
	var erased: Array[bool] = []
	scr.progress_erased.connect(func() -> void: erased.append(true))
	await _hold(erase, 3000)
	(ui.get_top_screen().find_child("Confirm", true, false) as Button).pressed.emit()
	await _p.sh.frames(2)
	assert_array(erased).is_equal([true])
	assert_bool(s.game.has_save()).is_false()
	assert_str(s.save.get_data().nickname).is_equal("")
	var copies: Array[String] = []
	for n: String in storage.file_names():
		if n.contains("slot_1.reset-"):
			copies.append(n)
	assert_int(copies.size()).override_failure_message(str(storage.file_names())).is_equal(1)
	assert_str(storage.get_file_text(copies[0])).contains("Mina")
	assert_str(_toast_key()).is_equal("core.ui.toast.erase_done")
	# 메인 메뉴로 — 「이어하기」→「시작하기」(등록 전에는 메인 메뉴가 다시 보이는 순간을 흉내)
	if ui.has_screen(ParentCornerScreen.ID):
		assert_str(String(ui.top_screen_id())).is_equal("main_menu")
	else:
		menu.visible = false
		menu.visible = true
	await _p.sh.frames(1)
	assert_object(menu.find_child("Continue", true, false)).is_null()
	assert_object(menu.find_child("Start", true, false)).is_not_null()
	var map_btn: Control = menu.find_child("WorldMap", true, false) as Control
	if map_btn != null:
		assert_bool(map_btn.visible).is_false()


func test_erase_hidden_without_executor_and_blocked_outside_the_main_menu() -> void:
	var s: AppServices = _p.services()
	var scr: ParentCornerScreen = await _open()
	scr.set_reset_executor(Callable())
	await _unlock(scr)
	assert_bool((scr.find_child("Danger", true, false) as Control).visible).override_failure_message("danger zone without an executor").is_false()
	scr.set_reset_executor(func(_sv: AppServices) -> Result: return Result.failure_code(&"save_unavailable"))
	assert_bool((scr.find_child("Danger", true, false) as Control).visible).is_true()
	assert_bool(scr.can_erase()).is_true()
	await _p.sh.frames(2)                       # 다시 보인 상자의 배치가 끝난 뒤 넘긴다
	# 실행기가 실패하면 토스트 · 그대로
	var erase: ParentHoldButton = scr.find_child("EraseHold", true, false) as ParentHoldButton
	(scr.find_child("Content", true, false) as ScrollContainer).ensure_control_visible(erase)
	await _p.sh.frames(2)
	await _hold(erase, 3000)
	(_p.sh.ui().get_top_screen().find_child("Confirm", true, false) as Button).pressed.emit()
	await _p.sh.frames(2)
	assert_str(_toast_key()).is_equal("core.ui.toast.erase_failed")
	if _direct != null:
		_direct.queue_free()
		_direct = null
	else:
		_p.sh.ui().pop()
	await _p.sh.frames(2)
	# 메인 메뉴 밖(월드맵)에서 열면 누를 수 없음 + 까닭 한 줄
	assert_bool(await _p.to_world_map()).is_true()
	var scr2: ParentCornerScreen = await _open()
	scr2.set_reset_executor(func(_sv: AppServices) -> Result: return Result.success(null))
	await _unlock(scr2)
	var erase2: ParentHoldButton = scr2.find_child("EraseHold", true, false) as ParentHoldButton
	assert_bool(erase2.disabled).is_true()
	assert_bool(scr2.can_erase()).is_false()
	var note: Label = scr2.find_child("EraseNote", true, false) as Label
	assert_bool(note.visible).is_true()
	assert_str(note.text).is_equal("core.parent.erase.from_menu")
	assert_int(s.game.get_state()).is_equal(GameState.Flow.WORLD_MAP)


# ------------------------------------------------------------------ ⑤ 배치

func test_layout_fits_languages_text_sizes_compact_and_contrast() -> void:
	var s: AppServices = _p.services()
	var ui: UIManager = _p.sh.ui()
	assert_bool(s.localization.register_pseudo_locale().ok).is_true()
	(s.platform as FakePlatform).user_data_dir_display = "/".join(PackedStringArray(["", "home", FAKE_USER, ".local", "share", "BoKo"]))
	var gate_scr: ParentCornerScreen = await _open()
	gate_scr.set_reset_executor(func(_sv: AppServices) -> Result: return Result.success(null))
	var problems: Array = []
	var combos: int = 0
	for unlocked: bool in [false, true]:
		if unlocked:
			await _unlock(gate_scr)
		for manual: float in UI_SCALES:
			s.settings.set_value(&"display", &"ui_scale_auto", manual == 0.0)
			if manual > 0.0:
				s.settings.set_value(&"display", &"ui_scale", manual)
			for text_size: String in TEXT_SIZES:
				s.settings.set_value(&"accessibility", &"text_size", text_size)
				for hc: bool in [false, true]:
					s.settings.set_value(&"accessibility", &"high_contrast", hc)
					for lang: String in LANGS:
						assert_bool(s.localization.set_locale(lang).ok).is_true()
						await _p.sh.frames(3)
						var view: Rect2 = ui.get_viewport().get_visible_rect()
						var where: String = "parent/%s:%s/%s/%s/%s/%s" % ["content" if unlocked else "gate", "auto" if manual == 0.0 else str(manual),
								ui.get_layout_mode(), lang, text_size, "hc" if hc else "normal"]
						problems.append_array(Array(Windowed.clip_problems(gate_scr, view, where)))
						problems.append_array(await _hit_problems(gate_scr, unlocked, where))
						combos += 1
	assert_int(combos).is_equal(48)
	assert_array(problems).override_failure_message("%d problems:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 20)))]) \
			.is_empty()


## 누를 것마다(넘기는 쪽은 보이게 넘긴 뒤) 보이는 히트 영역 ≥ 64×64
func _hit_problems(scr: Control, unlocked: bool, where: String) -> Array:
	var out: Array = []
	var scroll: ScrollContainer = scr.find_child("Content", true, false) as ScrollContainer
	var controls: Array[Control] = []
	for c: Node in scr.find_children("*", "BaseButton", true, false):
		if (c as Control).is_visible_in_tree():
			controls.append(c as Control)
	assert_int(controls.size()).is_greater_equal(2 if unlocked else 1)
	for c2: Control in controls:
		if unlocked and scroll.is_ancestor_of(c2):
			scroll.ensure_control_visible(c2)
			await _p.sh.frames(1)
		var one: Array[Control] = [c2]
		out.append_array(Array(UiCheck.min_size_problems(one, scr, where)))
	scroll.scroll_vertical = 0
	return out


# ------------------------------------------------------------------ ⑥ 메인 메뉴 👪

## 👪 = 등록돼 있을 때만 보이고, 누르면 push(&"parent_corner", {}) — UIManager 대역(요청만 기록)
func test_main_menu_parent_button_requests_the_parent_corner() -> void:
	var s: AppServices = _p.services()
	for registered: bool in [false, true]:
		var probe := MenuUiProbe.new()
		probe.registered = registered
		var menu: Control = MenuScene.instantiate() as Control
		menu.call(&"setup", s, {})
		menu.call(&"bind_ui", probe)
		var b: Button = menu.find_child("Parent", true, false) as Button
		assert_object(b).is_not_null()
		assert_bool(b.visible).is_equal(registered)
		assert_object(b.icon).is_not_null()
		assert_str(b.text).is_equal("core.ui.menu.parent")
		# WF-02 순서: … 설정 → 👪 → 끝내기
		var col: Node = b.get_parent()
		assert_int(b.get_index()).is_equal(col.find_child("Settings", false, false).get_index() + 1)
		assert_int(col.find_child("Quit", false, false).get_index()).is_equal(b.get_index() + 1)
		b.pressed.emit()
		assert_array(probe.pushed).is_equal([[ParentCornerScreen.ID, {}]])
		menu.free()
		probe.free()
	# 실제 셸 메인 메뉴: 보임 = 실제 등록 여부
	var real: Control = _p.sh.ui().get_top_screen()
	var rb: Button = real.find_child("Parent", true, false) as Button
	assert_object(rb).is_not_null()
	assert_bool(rb.visible).is_equal(_p.sh.ui().has_screen(ParentCornerScreen.ID))


## 👪가 보이는 메인 메뉴(등록 뒤 모습 — 시험이 보이게 켬)도 ko·en·xx × 글자 보통·크게 × 자동·1.5 × 고대비에서 화면 안 · 겹침·넘침 없음
func test_main_menu_with_the_parent_button_fits() -> void:
	var s: AppServices = _p.services()
	var ui: UIManager = _p.sh.ui()
	assert_bool(s.localization.register_pseudo_locale().ok).is_true()
	var menu: Control = ui.get_top_screen()
	var b: Button = menu.find_child("Parent", true, false) as Button
	b.visible = true
	var problems: Array = []
	var combos: int = 0
	for manual: float in UI_SCALES:
		s.settings.set_value(&"display", &"ui_scale_auto", manual == 0.0)
		if manual > 0.0:
			s.settings.set_value(&"display", &"ui_scale", manual)
		for text_size: String in TEXT_SIZES:
			s.settings.set_value(&"accessibility", &"text_size", text_size)
			for hc: bool in [false, true]:
				s.settings.set_value(&"accessibility", &"high_contrast", hc)
				for lang: String in LANGS:
					assert_bool(s.localization.set_locale(lang).ok).is_true()
					await _p.sh.frames(3)
					var where: String = "main_menu+parent/%s/%s/%s/%s" % ["auto" if manual == 0.0 else str(manual), lang, text_size, "hc" if hc else "normal"]
					problems.append_array(Array(Windowed.clip_problems(menu, ui.get_viewport().get_visible_rect(), where)))
					var one: Array[Control] = [b]
					problems.append_array(Array(UiCheck.min_size_problems(one, menu, where)))
					combos += 1
	assert_int(combos).is_equal(24)
	assert_array(problems).override_failure_message("%d problems:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 20)))]) \
			.is_empty()


## (CR-AX-4) 메인 메뉴 배경 3D 하늘 = 색 묶음 — 고대비면 흰색, 끄면 원래대로
func test_menu_backdrop_follows_high_contrast() -> void:
	var s: AppServices = _p.services()
	var backdrop: Node = null
	for n: Node in _p.sh.content_root().get_children():
		if n.has_method(&"sky_colors"):
			backdrop = n
	assert_object(backdrop).override_failure_message("main menu backdrop not found").is_not_null()
	assert_array(backdrop.call(&"sky_colors")).is_equal([UiTokens.SKY_TOP, UiTokens.SKY_BOTTOM])
	s.settings.set_value(&"accessibility", &"high_contrast", true)
	await _p.sh.frames(1)
	assert_array(backdrop.call(&"sky_colors")).is_equal([UiTokens.HC_SKY_TOP, UiTokens.HC_SKY_BOTTOM])
	s.settings.set_value(&"accessibility", &"high_contrast", false)
	await _p.sh.frames(1)
	assert_array(backdrop.call(&"sky_colors")).is_equal([UiTokens.SKY_TOP, UiTokens.SKY_BOTTOM])
