extends Node
## 화면 순회 스크린샷 — W2 `ui_tour`(TEST_PLAN §4.1 W2 · UI_UX_SPEC §11.2)의 **Phase 1 최소판**(N-E15). 디버그 빌드 + `--ui-tour --out=<절대 폴더>`.
## 실제 앱 부팅 경로 그대로(App.boot → 메인 메뉴) 띄운 창에서 Phase 1 화면을 공개 경로로만 돌며 찍는다:
##   메인 메뉴 ko·en(SettingsService.set_locale) → 설정 en·ko(T15 set_overlay) → 시험 씬(T13 open_test_scene) → (일시정지 — T14가 받아 주면)
##   → 메인 메뉴(T12) → T16 request_quit. 부팅이 BOOT_ERROR(held·실패)면 그 화면 하나만 찍고 끝낸다.
## 표준 출력 표식: `UI_TOUR SHOT <이름> <폭>x<높이>` · 마지막 `UI_TOUR RESULT: PASS|FAIL shots=<n> missing=<…>`.
## 흐름·저장을 직접 부르지 않는다(R-19) — GameManager 흐름 요청·SettingsService.set_locale만.
## **W2 모드(P4-D — PLAN 부록 C E-7, UI_UX_SPEC §11.2 "해상도 스크린샷 비교")**: 개발 인수에 `--w2`가 더 있으면 대표 화면 6(메인 · 월드맵 · 퍼즐 준비 ·
##   퍼즐 실패 · 보상 · 설정) × 언어 ko·en을 이 창 크기(런처 tools/development/ui_w2.sh가 해상도마다 `--resolution`으로 따로 띄운다)에서 찍어
##   `<out>/<화면>_<언어>.png`로 둔다. 결정적으로: 고정 난수(seed) · `reduce_motion=true` · 퍼즐 카메라 소개 건너뜀(고정) · 찍기 전 같은 시간 기다림.
##   월드맵·보상은 **UIManager 화면 표에 등록되면 자동으로** 들어온다(그 전에는 `UI_TOUR W2 WAITING <화면> not_registered` 줄 — 실패 아님).
##   퍼즐 = 시험 씬 출발 견본 스테이지(개발 인수 `--module-root=…/p3_engine` — 등록 월드가 생기면 그 첫 스테이지), 실패 = 앞으로 한 칸만 놓고 실행.
##   표식: `UI_TOUR SHOT <이름> <폭>x<높이>` · `UI_TOUR W2 WAITING|MISSING <화면> <이유>` · 마지막 `UI_TOUR RESULT: PASS|FAIL shots=<n> missing=<…>
##   waiting=<…>`(MISSING이 있으면 FAIL — 열 수 있어야 할 화면을 못 연 것). 비교·기준 그림은 tools/development/ui_baseline.gd.

const TEST_SCENE_PATH: String = "res://presentation/app/debug/test_scene.tscn"
const SETTLE_SEC: float = 0.8
const STEP_TIMEOUT_SEC: float = 20.0

var _services: AppServices = null
var _main: Node = null
var _out: String = ""
var _shots: PackedStringArray = PackedStringArray()
var _missing: PackedStringArray = PackedStringArray()


func configure(services: AppServices, main: Node, out_dir: String) -> void:
	_services = services
	_main = main
	_out = out_dir
	name = "UiTour"


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	if _out.is_empty():
		print("UI_TOUR RESULT: FAIL shots=0 missing=out_dir")
		_services.game.request_quit()
		return
	DirAccess.make_dir_recursive_absolute(_out)
	var game: GameManager = _services.game
	if not await _wait_idle():
		_finish()
		return
	if game.get_state() == GameState.Flow.BOOT:
		await _shot("boot_error")
		_finish()
		return
	var ui: UIManager = _main.call(&"ui")
	ui.close_modal(&"notice")   # 불러오기 안내(D44-1)가 떠 있으면 닫고 찍는다
	# (P4-U) 첫 실행(저장 없음)이면 메인 메뉴 위에 first_run이 떠 있다 — 한 장 찍고 닫는다(W2 대표 화면은 메인 메뉴부터 — 목록 불변)
	var w2: bool = _services.platform != null and _services.platform.get_user_args().has("--w2")
	if ui.top_screen_id() == &"first_run":
		if not w2:
			await _settle()
			await _shot("first_run_ko")
		ui.pop()
	if w2:
		await _run_w2(game, ui)
		_finish()
		return
	for loc: String in ["ko", "en"]:
		_services.settings.set_locale(loc)
		await _settle()
		await _shot("main_menu_" + loc)
	game.set_overlay(GameState.Overlay.SETTINGS, true)
	await _settle()
	await _shot("settings_en")
	_services.settings.set_locale("ko")
	await _settle()
	await _shot("settings_ko")
	game.set_overlay(GameState.Overlay.SETTINGS, false)
	await _settle()
	var r: Result = game.open_test_scene(TEST_SCENE_PATH)
	if r.ok and await _wait_idle():
		await _settle()
		await _shot("test_scene_ko")
		if game.set_overlay(GameState.Overlay.PAUSED, true).ok:
			await _settle()
			await _shot("pause_ko")
		else:
			_missing.append("pause_ko(T14 rejects PAUSED in the test scene — Q-E1)")
		var back: Result = game.back_to_main_menu()
		if back.ok:
			await _wait_idle()
	else:
		_missing.append("test_scene_ko")
	_finish()


func _finish() -> void:
	print("UI_TOUR RESULT: %s shots=%d missing=%s waiting=%s" % ["PASS" if _missing.is_empty() else "FAIL", _shots.size(),
			",".join(_missing) if not _missing.is_empty() else "none", ",".join(_waiting) if not _waiting.is_empty() else "none"])
	_services.game.request_quit()


# ================================================================================================ W2 — 대표 화면 6 × 언어 2(이 창 크기)
## 대표 화면(UI_UX_SPEC §11.2 — 순서 고정). 월드맵·보상은 화면 표에 등록되면 들어온다
const W2_SCREENS: PackedStringArray = ["main_menu", "world_map", "puzzle_ready", "puzzle_failed", "reward", "settings"]
const W2_LOCALES: PackedStringArray = ["ko", "en"]
const W2_SEED: int = 20261208
const W2_SETTLE_SEC: float = 1.2
const W2_FAIL_WAIT_SEC: float = 20.0
const FAIL_PROGRAM: Dictionary = {"format": "boko.program", "schema_version": 1, "next_node_seq": 2, "variables": [], "functions": [],
		"main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}}]}

var _waiting: PackedStringArray = PackedStringArray()


func _run_w2(game: GameManager, ui: UIManager) -> void:
	seed(W2_SEED)
	_services.settings.set_value(&"accessibility", &"reduce_motion", true)
	for loc: String in W2_LOCALES:
		_services.settings.set_locale(loc)
		await _settle_w2()
		await _shot("main_menu_" + loc)
		for id: String in ["world_map", "reward"]:
			await _registered_screen(ui, StringName(id), loc)
		game.set_overlay(GameState.Overlay.SETTINGS, true)
		await _settle_w2()
		await _shot("settings_" + loc)
		game.set_overlay(GameState.Overlay.SETTINGS, false)
		await _settle_w2()
		await _puzzle_states(game, ui, loc)
	_services.settings.set_locale("ko")


## 화면 표에 있으면 직접 열어 찍고(인수 없이 — 보상은 마지막 결과가 없으면 빈 상태) 닫는다. 없으면 기다림 줄.
## (P4-U) 월드맵은 월드맵 경로(SceneManager WORLD_MAP — P4-G)가 있으면 실제 흐름(T5 open_world_map → 3D 섬 + 화면)으로 찍고 T12로 돌아온다
func _registered_screen(ui: UIManager, id: StringName, loc: String) -> void:
	if id == &"world_map" and SceneManager.has_destination(Route.Kind.WORLD_MAP) and _services.game.open_world_map().ok:
		if await _wait_idle():
			await _settle_w2()
			await _shot("%s_%s" % [id, loc])
		_services.game.back_to_main_menu()
		await _wait_idle()
		await _settle_w2()
		return
	if not ui.has_screen(id):
		if loc == W2_LOCALES[0]:
			_waiting.append(String(id))
			print("UI_TOUR W2 WAITING %s not_registered" % id)
		return
	var is_modal: bool = UIManager.MODALS.has(id)
	var node: Control = ui.open_modal(id, {}) if is_modal else ui.push(id, {})
	if node == null:
		_missing.append("%s_%s" % [id, loc])
		print("UI_TOUR W2 MISSING %s did_not_open" % id)
		return
	await _settle_w2()
	await _shot("%s_%s" % [id, loc])
	if is_modal:
		ui.close_modal(id)
	else:
		ui.pop()
	await _settle_w2()


## 퍼즐 준비 · 실패(시험 씬 출발 견본 스테이지 — T7). 스테이지가 없으면 MISSING
func _puzzle_states(game: GameManager, ui: UIManager, loc: String) -> void:
	var r: Result = game.open_test_scene(TEST_SCENE_PATH)
	if not r.ok or not await _wait_idle():
		_missing.append("puzzle_ready_%s(test_scene)" % loc)
		return
	var sid: StringName = _sample_stage()
	if sid == &"" or not game.enter_stage(sid).ok or not await _wait_idle():
		_missing.append("puzzle_ready_%s(no_stage — run with --module-root)" % loc)
		print("UI_TOUR W2 MISSING puzzle no_stage")
		game.back_to_main_menu()
		await _wait_idle()
		return
	var screen: CodingEditorScreen = ui.get_top_screen() as CodingEditorScreen
	var scenes: SceneManager = _main.call(&"scene_manager")
	var stage: PuzzleStage = scenes.get_current_content() as PuzzleStage
	if stage != null:
		stage.get_camera_rig().skip_intro()                  # 카메라 고정(소개 비행 없음)
	await _settle_w2()
	await _shot("puzzle_ready_" + loc)
	# 실패: 앞으로 한 칸만 놓고 실행 → 목표 못 감(종료 평가)
	var session: StageSession = _services.stage_manager.get_session()
	if screen != null and session != null:
		var src: ProgramModel = ProgramModel.from_dict(FAIL_PROGRAM).value
		var i: int = 0
		for n: ProgramNode in src.get_main():
			var at := SlotAddress.new()
			at.parent_id = ""
			at.slot = &"main"
			at.index = i
			session.get_program().apply(EditOp.insert_node(n.to_dict(), at))
			i += 1
		await _settle()
		screen.control_bar.run_button.pressed.emit()
		var waited: float = 0.0
		while screen.get_controller() != null and screen.get_controller().get_state() != ExecutionController.State.FAILED \
				and waited < W2_FAIL_WAIT_SEC:
			await get_tree().process_frame
			waited += get_process_delta_time()
		if screen.get_controller() != null and screen.get_controller().get_state() == ExecutionController.State.FAILED:
			await _settle_w2()
			await _shot("puzzle_failed_" + loc)
		else:
			_missing.append("puzzle_failed_%s(not_failed)" % loc)
	game.leave_stage(Route.Kind.MAIN_MENU)
	await _wait_idle()
	await _settle_w2()


## 견본 스테이지 = 월드 카드 순서의 첫 월드에서 첫 열린 스테이지(시험 씬 open_sample과 같은 규칙)
func _sample_stage() -> StringName:
	if _services.world_manager == null or _services.stage_manager == null:
		return &""
	for card: WorldCard in _services.world_manager.list_world_cards():
		for sc: StageCard in _services.stage_manager.list_stage_cards(card.world_id):
			if sc.unlocked:
				return sc.stage_id
	return &""


func _settle_w2() -> void:
	await get_tree().create_timer(W2_SETTLE_SEC, true).timeout


## 전환이 끝날 때까지(최대 STEP_TIMEOUT_SEC)
func _wait_idle() -> bool:
	var waited: float = 0.0
	var scenes: SceneManager = _main.call(&"scene_manager")
	while _services.game.is_transitioning() or scenes.is_transitioning():
		await get_tree().process_frame
		waited += get_process_delta_time()
		if waited > STEP_TIMEOUT_SEC:
			_missing.append("timeout")
			return false
	return true


func _settle() -> void:
	await get_tree().create_timer(SETTLE_SEC, true).timeout


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = _out.path_join(shot_name + ".png")
	if img == null or img.save_png(path) != OK:
		_missing.append(shot_name)
		return
	_shots.append(shot_name)
	print("UI_TOUR SHOT %s %dx%d" % [shot_name, img.get_width(), img.get_height()])
