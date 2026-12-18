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
## **(P6-D — PHASE6_STEP3_BRIEF §3 2 · P5 O-2) 데이터 구동 + P6 새 화면**: 기본 순회 끝에 P6 화면을 **실제 값**으로 연다(빈 `{}` 없음):
##   견본 스테이지(_sample_stage — 개발 인수 `--tour-world=<월드 id>`가 있으면 그 월드, 없으면 월드 카드 차례 첫 월드: 고정 월드 없음)를 기준 해답으로 풀어
##   **실제 보상**(GameManager RESULT → 퍼즐 화면이 여는 보상 — 그 판의 결과·지급) → 그 진행으로 보코 상태 네 탭(CharacterStatusScreen.TABS) ·
##   배움 노트 다섯 탭(LearningGuideModel.TABS, stage_id = 견본) · 🔊(읽어 주기 켬 → 블록 탭 SpeakButton) · 보호자 공간(관문 → pass_gate 내용) ·
##   쉬어 가기 카드(minutes = 설정 break_reminder_min, 꺼져 있으면 허용값 가운데 가장 작은 것) · 새 블록 카드(block_ids = 견본 팔레트 첫 블록) ·
##   끝 화면(world_id = completion.finale 월드 — 없으면 카드 차례 마지막) · (P6-I1) 설정 ℹ 정보 탭(접힘 · 라이선스 전문 펼침) · 열린 월드마다 허브 HUD(방울 칩 — T5 → T6).
##   W2: 보상 = 같은 견본을 기준 해답으로 푼 **실제 보상**(전에는 open_modal(reward, {}) — 빈 상태), 견본 = _sample_stage(위와 같은 규칙).
##   표식(headless 포함): `UI_TOUR OPENED <이름> <화면 id> <값>` · `UI_TOUR P6 SKIP <이름> <이유>` · headless는 그림 대신 `UI_TOUR SHOT_SKIPPED <이름> headless`
##   (MISSING 아님 — 열림 확인만, 결과 줄 headless=1).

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
	await _run_p6(game, ui)
	_finish()


func _finish() -> void:
	print("UI_TOUR RESULT: %s shots=%d missing=%s waiting=%s opened=%d headless=%d" % ["PASS" if _missing.is_empty() else "FAIL", _shots.size(),
			",".join(_missing) if not _missing.is_empty() else "none", ",".join(_waiting) if not _waiting.is_empty() else "none", _opened,
			1 if _headless() else 0])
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
		await _registered_screen(ui, &"world_map", loc)      # (P6-D) 보상 = _puzzle_states의 실제 보상(빈 상태 열기 없음)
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
		# (P6-D) 비우고 넣는다 — 그 스테이지 초안(앞 언어에서 푼 해답)이 되살아나 있어도 실패 프로그램만 남게
		_replace_main(session, ProgramModel.from_dict(FAIL_PROGRAM).value as ProgramModel)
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
		# (P6-D — P5 O-2) 보상 = 같은 견본을 기준 해답으로 다시 실행한 실제 결과(그 판의 별·코인·XP)
		if await _solve_to_reward(screen, session):
			await _settle_w2()
			await _shot("reward_" + loc)
		else:
			_missing.append("reward_%s(no_reward)" % loc)
			print("UI_TOUR W2 MISSING reward no_reward")
	game.leave_stage(Route.Kind.MAIN_MENU)
	await _wait_idle()
	await _settle_w2()


## 견본 스테이지 = 월드 카드 순서의 첫 월드(개발 인수 `--tour-world=<id>`가 있으면 그 월드)에서 첫 열린 스테이지(시험 씬 open_sample과 같은 규칙)
func _sample_stage() -> StringName:
	if _services.world_manager == null or _services.stage_manager == null:
		return &""
	var want: StringName = _arg_value("--tour-world=")
	for card: WorldCard in _services.world_manager.list_world_cards():
		if want != &"" and card.world_id != want:
			continue
		for sc: StageCard in _services.stage_manager.list_stage_cards(card.world_id):
			if sc.unlocked:
				return sc.stage_id
	return &""


func _arg_value(prefix: String) -> StringName:
	if _services.platform == null:
		return &""
	for a: String in _services.platform.get_user_args():
		if a.begins_with(prefix):
			return StringName(a.substr(prefix.length()))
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
	var img: Image = await _grab()
	if img == null:
		print("UI_TOUR SHOT_SKIPPED %s no_picture" % shot_name)
		return
	var path: String = _out.path_join(shot_name + ".png")
	if img.save_png(path) != OK:
		_missing.append(shot_name)
		return
	_shots.append(shot_name)
	print("UI_TOUR SHOT %s %dx%d" % [shot_name, img.get_width(), img.get_height()])



# ================================================================================================ P6 새 화면(P6-D — 머리 주석)
const REWARD_WAIT_SEC: float = 60.0
const HUB_WAIT_SEC: float = 60.0

var _opened: int = 0


## 그림을 얻지 못하는 실행인가(headless 더미 렌더러 — 첫 찍기 시도에서 정함). 표시 서버 이름을 묻지 않는다: presentation은 운영체제·표시 서버
## 싱글턴을 쓰지 않는다(R-16 — ARCHITECTURE §2.3). 창 실행에서 찍기가 실패하면 그림 파일이 없으니 W2 비교(ui_baseline — 기대 그림 수)가 잡는다
func _headless() -> bool:
	return _no_picture


var _no_picture: bool = false


## 그린 다음 프레임의 뷰포트 그림 — frame_post_draw를 30프레임까지 기다린다(더미 렌더러는 신호도 그림도 주지 않는다 → null, 이후 찍기는 묻지 않고 건너뜀)
func _grab() -> Image:
	if _no_picture:
		return null
	var got: Array[bool] = [false]
	var cb := func() -> void: got[0] = true
	RenderingServer.frame_post_draw.connect(cb, CONNECT_ONE_SHOT)
	for i: int in range(30):
		await get_tree().process_frame
		if got[0]:
			break
	if RenderingServer.frame_post_draw.is_connected(cb):
		RenderingServer.frame_post_draw.disconnect(cb)
	var img: Image = get_viewport().get_texture().get_image() if got[0] else null
	if img == null or img.is_empty():
		_no_picture = true
		return null
	return img


func _opened_line(what: String, id: StringName, value: String) -> void:
	_opened += 1
	print("UI_TOUR OPENED %s %s %s" % [what, id, value])


## 기준 해답(expect.success · 별 3 먼저 — 개발 인수 --dev-solve와 같은 고름)을 편집 연산으로 넣고 실행 단추 → 보상 화면이 맨 위에 올 때까지
func _solve_to_reward(screen: CodingEditorScreen, session: StageSession) -> bool:
	if screen == null or session == null or session.stage == null:
		return false
	var chosen: Dictionary = {}
	for sol: Dictionary in session.stage.reference_solutions():
		var expect: Dictionary = sol.get("expect", {}) as Dictionary
		if not bool(expect.get("success", false)):
			continue
		if chosen.is_empty() or int(expect.get("stars", 0)) == 3 and int((chosen.get("expect", {}) as Dictionary).get("stars", 0)) != 3:
			chosen = sol
	var parsed: Result = ProgramModel.from_dict(chosen.get("program", {}) as Dictionary)
	if chosen.is_empty() or not parsed.ok:
		return false
	var ui: UIManager = _main.call(&"ui")
	if screen.get_controller() != null and screen.get_controller().get_state() != ExecutionController.State.IDLE:
		screen.control_bar.reset_button.pressed.emit()    # 실패 뒤 = 「처음으로」(편집 상태로 — 아이가 누르는 단추와 같은 길)
		await _settle()
	_replace_main(session, parsed.value as ProgramModel)
	await _settle()
	screen.control_bar.run_button.pressed.emit()
	var waited: float = 0.0
	while ui.top_screen_id() != &"reward" and waited < REWARD_WAIT_SEC:
		await get_tree().process_frame
		waited += get_process_delta_time()
	return ui.top_screen_id() == &"reward"


## 세션 프로그램 main을 src의 main으로 바꾼다(편집 연산 — 지우기 → 차례로 넣기, 개발 인수 --dev-solve와 같은 길)
func _replace_main(session: StageSession, src: ProgramModel) -> void:
	var pm: ProgramModel = session.get_program()
	for old: ProgramNode in pm.get_main():
		pm.apply(EditOp.remove_node(old.node_id))
	var i: int = 0
	for n: ProgramNode in src.get_main():
		var at := SlotAddress.new()
		at.parent_id = ""
		at.slot = &"main"
		at.index = i
		pm.apply(EditOp.insert_node(n.to_dict(), at))
		i += 1


func _run_p6(game: GameManager, ui: UIManager) -> void:
	var sid: StringName = _sample_stage()
	if sid == &"":
		_missing.append("p6(no_sample_stage)")
		return
	_services.settings.set_value(&"accessibility", &"read_aloud", true)
	# ① 실제 보상(시험 씬 → 견본 스테이지 → 기준 해답 실행)
	if game.open_test_scene(TEST_SCENE_PATH).ok and await _wait_idle() and game.enter_stage(sid).ok and await _wait_idle():
		var screen: CodingEditorScreen = ui.get_top_screen() as CodingEditorScreen
		if await _solve_to_reward(screen, _services.stage_manager.get_session()):
			var shown: Dictionary = (ui.get_top_screen() as RewardScreen).get_shown() if ui.get_top_screen() is RewardScreen else {}
			_opened_line("p6_reward", &"reward", "stars=%d coins=%d xp=%d" % [int(shown.get("stars", 0)), int(shown.get("coins", 0)),
					int(shown.get("xp", 0))])
			await _settle()
			await _shot("p6_reward_ko")
		else:
			_missing.append("p6_reward(no_reward)")
		game.leave_stage(Route.Kind.MAIN_MENU)
		await _wait_idle()
	else:
		_missing.append("p6_reward(no_stage)")
	await _settle()
	# ② 모달: 쉬어 가기 · 새 블록 카드(「알았어!」로 닫기 = 본 블록 기록 — 배움 노트 블록 탭 · 🔊의 바탕) · 끝 화면
	await _modal(ui, &"break_reminder", {"minutes": _break_minutes()}, "p6_break_reminder_ko")
	var st: StageDefinition = _services.worlds.get_stage(sid) if _services.worlds != null else null
	var pal: Result = PaletteSpec.from_dict(st.palette) if st != null else null
	if pal != null and pal.ok and not (pal.value as PaletteSpec).blocks.is_empty():
		await _modal(ui, &"new_block_card", {"block_ids": [String((pal.value as PaletteSpec).blocks[0])], "stage_id": String(sid)}, "p6_new_block_card_ko", "Ok")
	else:
		_missing.append("p6_new_block_card(no_palette)")
	var fin: StringName = _finale_world()
	if fin != &"":
		await _modal(ui, &"ending", {"world_id": String(fin)}, "p6_ending_ko")
	else:
		_missing.append("p6_ending(no_world)")
	# ③ 보코 상태 네 탭 · 배움 노트 다섯 탭 + 🔊
	for tab: StringName in CharacterStatusScreen.TABS:
		await _pushed(ui, &"character_status", {"tab": tab}, "p6_cs_%s_ko" % tab, str(tab))
	for tab2: StringName in LearningGuideModel.TABS:
		var g: Control = await _pushed(ui, &"learning_guide", {"tab": tab2, "stage_id": sid}, "p6_guide_%s_ko" % tab2, "%s stage=%s" % [tab2, sid], false)
		if tab2 == LearningGuideModel.DEFAULT_TAB and g != null:
			var speak: BaseButton = g.find_child("SpeakButton", true, false) as BaseButton
			if speak != null:
				speak.pressed.emit()
				_opened_line("p6_speak", &"learning_guide", "SpeakButton")
				await _settle()
				await _shot("p6_guide_speak_ko")
			else:
				_missing.append("p6_speak(no_button)")
		if g != null:
			ui.pop()
			await _settle()
	# ④ 보호자 공간(관문 → 내용)
	var pc: ParentCornerScreen = await _pushed(ui, &"parent_corner", {}, "p6_parent_gate_ko", "gate", false) as ParentCornerScreen
	if pc != null:
		pc.pass_gate()
		_opened_line("p6_parent_content", &"parent_corner", "unlocked=%s" % pc.is_unlocked())
		await _settle()
		await _shot("p6_parent_content_ko")
		ui.pop()
		await _settle()
	# ⑤ 설정 ℹ 정보 탭 — 「만든 사람들」(접힘) · 라이선스 전문 펼침(BUG-0084 · P6-I1 요청 R-F3-6 — 사람이 글 잘림 · 포커스 링을 본다)
	var ss: Control = await _pushed(ui, &"settings", {}, "p6_settings_sound_ko", "sound", false)
	if ss != null:
		if ss.has_method(&"select_tab") and ss.has_method(&"set_licenses_shown"):
			ss.call(&"select_tab", &"info")
			_opened_line("p6_settings_info", &"settings", "info")
			await _settle()
			await _shot("p6_settings_info_ko")
			ss.call(&"set_licenses_shown", true)
			_opened_line("p6_settings_licenses", &"settings", "info licenses")
			await _settle()
			await _shot("p6_settings_licenses_ko")
		else:
			_missing.append("p6_settings_info(no_info_tab)")
		ui.pop()
		await _settle()
	# ⑥ 열린 월드마다 허브 HUD(방울 칩)
	await _hubs(game, ui)


## 화면 하나(push) → 열림 표식 · 찍기 → (pop_after면) 닫기. 연 화면(닫지 않았으면) 또는 null
func _pushed(ui: UIManager, id: StringName, args: Dictionary, shot_name: String, value: String, pop_after: bool = true) -> Control:
	if not ui.has_screen(id):
		_missing.append("%s(not_registered)" % shot_name)
		return null
	var node: Control = ui.push(id, args)
	if node == null:
		_missing.append("%s(did_not_open)" % shot_name)
		return null
	_opened_line(shot_name, id, value)
	await _settle()
	await _shot(shot_name)
	if pop_after:
		ui.pop()
		await _settle()
	return node


## 모달 하나 → 열림 표식 · 찍기 → 닫기(close_button = 그 모달의 단추 이름이면 그 단추를 눌러 — 제품 닫기 길, 아니면 close_modal)
func _modal(ui: UIManager, id: StringName, args: Dictionary, shot_name: String, close_button: String = "") -> void:
	if not ui.has_screen(id):
		_missing.append("%s(not_registered)" % shot_name)
		return
	var node: Control = ui.open_modal(id, args)
	if node == null:
		_missing.append("%s(did_not_open)" % shot_name)
		return
	_opened_line(shot_name, id, JSON.stringify(args))
	await _settle()
	await _shot(shot_name)
	var btn: BaseButton = node.find_child(close_button, true, false) as BaseButton if close_button != "" else null
	if btn != null:
		btn.pressed.emit()
	else:
		ui.close_modal(id)
	await _settle()


## 쉬어 가기 분 = 설정 parental.break_reminder_min(꺼짐 0이면 설정 표 허용값 가운데 0보다 큰 가장 작은 것)
func _break_minutes() -> int:
	var cur: int = int(_services.settings.get_settings().get_value("parental", "break_reminder_min")) if _services.settings.is_loaded() else 0
	if cur > 0:
		return cur
	var best: int = 0
	for v: Variant in (((SettingsData.SCHEMA["parental"] as Dictionary)["break_reminder_min"] as Dictionary).get("values", []) as Array):
		if int(v) > 0 and (best == 0 or int(v) < best):
			best = int(v)
	return best


## 끝 화면 월드 = completion.finale인 월드(없으면 월드 카드 차례 마지막)
func _finale_world() -> StringName:
	var last: StringName = &""
	if _services.world_manager == null:
		return last
	for card: WorldCard in _services.world_manager.list_world_cards():
		last = card.world_id
		var rw: RegisteredWorld = _services.worlds.get_world(card.world_id) if _services.worlds != null else null
		if rw != null and rw.world != null and rw.world.completion_finale:
			return card.world_id
	return last


## 열린(잠기지 않은) 월드마다: 월드맵(T5) → 허브(T6) → HUD 방울 칩 → 월드맵 … → 메인 메뉴(T12)
func _hubs(game: GameManager, ui: UIManager) -> void:
	if _services.world_manager == null or not game.open_world_map().ok or not await _wait_idle():
		_missing.append("p6_hub(no_world_map)")
		return
	for card: WorldCard in _services.world_manager.list_world_cards():
		if card.state == &"locked":
			print("UI_TOUR P6 SKIP p6_hub_%s locked" % card.world_id)
			continue
		if not game.enter_world(card.world_id).ok or not await _wait_idle():
			_missing.append("p6_hub_%s(did_not_enter)" % card.world_id)
			continue
		await _settle()
		var waited: float = 0.0                              # 처음 들어가면 오프닝 컷신이 먼저 — 「건너뛰기」(제품 단추)로 HUD까지
		while ui.top_screen_id() != &"explore_hud" and waited < HUB_WAIT_SEC:
			var top: Control = ui.get_top_screen()
			var skip: BaseButton = top.find_child("Skip", true, false) as BaseButton if top != null and ui.top_screen_id() == &"cutscene" else null
			if skip != null and skip.is_visible_in_tree():
				skip.pressed.emit()
			await _settle()
			waited += SETTLE_SEC
		var hud: Control = ui.get_top_screen()
		var bells: Label = hud.find_child("Bells", true, false) as Label if hud != null else null
		_opened_line("p6_hub_%s" % card.world_id, ui.top_screen_id(), "bells=%s" % (bells.text if bells != null else "<no chip>"))
		await _shot("p6_hub_%s_ko" % card.world_id)
		if not game.open_world_map().ok or not await _wait_idle():
			_missing.append("p6_hub_%s(no_way_back)" % card.world_id)
			return
	game.back_to_main_menu()
	await _wait_idle()
