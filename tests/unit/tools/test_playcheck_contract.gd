extends GdUnitTestSuite
## 자동 대리 점검 도구(tools/development/auto_playcheck/)가 기대는 게임 쪽 이름 — 도구 쪽 목록 `pc_contract.gd`(Phase 2 Q-AUTO-2 → Queen D-053,
## P3 착수 묶음). 계획 표 밖 회귀 시험(ID 없음). 이름이 바뀌면 창 모드 자동 점검(약 8분)을 돌리기 전에 매 CI에서 먼저 깨진다.
## ① 완전성: 도구 스크립트가 덕 타이핑으로 쓰는 이름(메서드·신호·노드 경로·find_child·스크립트 상수·이름 앞)이 모두 목록에 있고, 목록의 이름은 모두
##   도구가 쓴다(남는 줄 없음). ② 존재: 실제 셸을 띄워 도구와 같은 길(디버그 빌드 메인 메뉴 「탐험 시험」 → T13 시험 허브, 허브 = ContentRoot에서
##   get_player를 가진 Node3D)로 연 허브·플레이어·카메라·NPC·리그·셸 InputManager·AudioManager에 그 이름이 실제로 있다.
## **실물**: 셸 전부(App.boot·SceneManager·UIManager·메인 메뉴·InputManager·AudioManager) · 조립된 시험 허브(절차 리그·NPC·지형) · 도구 스크립트 글.
## **대역**: TestServices(FakeClock·FakePlatform(디버그 빌드)·InMemorySaveStorage·MemoryLogSink — ShellFixture 기본).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const PcContract = preload("res://tools/development/auto_playcheck/pc_contract.gd")
const PcProbe = preload("res://tools/development/auto_playcheck/pc_probe.gd")
const TOOL_DIR := "res://tools/development/auto_playcheck/"
const CONTRACT_FILE := "pc_contract.gd"
const ROOT := "user://test/playcheck_contract/"
const SETTLE_MAX_MS: int = 30000
## (P6-I0) 대리 점검 P6가 기대는 제품 이름 중 화면을 열어야 생기는 것 → 그 스크립트(정적 확인)
const P6_SCRIPTS: Dictionary = {
	"bells": "res://presentation/explore/hub_bells.gd",
	"boko_rig": "res://presentation/characters/procedural_rig.gd",
	"progress_view": "res://core/domain/save/progress_view.gd",
	"break_clock": "res://presentation/ui/overlays/break_reminder_clock.gd",
	"speech": "res://core/infrastructure/platform/godot_speech_adapter.gd",
	"guide": "res://presentation/menus/learning_guide/learning_guide_screen.gd",
	"puzzle_stage": "res://presentation/puzzle/puzzle_stage.gd",
	"presenter": "res://presentation/puzzle/board_presenter.gd",
	"reward": "res://presentation/menus/reward/reward_screen.gd",      # (P6-F1 — CR-D-1) 보상 화면 get_shown · is_animating
	"palette": "res://presentation/editor/palette_view.gd",            # (P6-F1 — CR-D-1) 팔레트 keyboard_tile
	"studio": "res://core/application/studio/studio_service.gd",       # (스튜디오 걸음 st_steps.gd)
	"studio_board": "res://core/domain/studio/studio_board.gd",
	"studio_canvas": "res://presentation/studio/editor/studio_canvas.gd",
	"studio_projection": "res://presentation/studio/editor/studio_projection.gd",
	"session": "res://core/application/stage/stage_session.gd",
	"program": "res://core/domain/coding/program_model.gd",
	"save_data": "res://core/domain/save/save_data.gd",
}


## 도구 스크립트(목록 파일 제외)에서 정규식 첫 묶음을 모은다 → {이름: "파일:줄"}
func _scan(pattern: String) -> Dictionary:
	var rx := RegEx.create_from_string(pattern)
	var out: Dictionary = {}
	for f: String in DirAccess.get_files_at(TOOL_DIR):
		if f.get_extension() != "gd" or f == CONTRACT_FILE:
			continue
		var lines := FileAccess.get_file_as_string(TOOL_DIR + f).split("\n")
		for i: int in range(lines.size()):
			for m: RegExMatch in rx.search_all(lines[i]):
				if not out.has(m.get_string(1)):
					out[m.get_string(1)] = "%s:%d" % [f, i + 1]
	return out


func _check_listed(found: Dictionary, listed: PackedStringArray, what: String, problems: Array) -> void:
	for n: Variant in found.keys():
		if not listed.has(String(n)):
			problems.append("%s '%s' used at %s is not in pc_contract.gd" % [what, n, found[n]])
	for n: String in listed:
		if not found.has(n) and not PcContract.IMPLIED_NAMES.has(n):
			problems.append("%s '%s' is listed in pc_contract.gd but the tool does not use it" % [what, n])


func test_tool_uses_only_listed_names() -> void:
	var problems: Array = []
	var methods := _scan("(?:call|has_method)\\(&\"([a-z_0-9]+)\"")
	var signals := _scan("(?:connect|has_signal|is_connected)\\(&\"([a-z_0-9]+)\"")
	var paths := _scan("get_node_or_null\\(\\^\"([^\"]+)\"\\)")
	var finds := _scan("find_child\\(\"([^\"]+)\"")
	var consts := _scan("(?:consts\\.get|const_v3|const_v2|const_f)\\(\"([A-Z_0-9]+)\"")
	var prefixes := _scan("begins_with\\(\"([A-Za-z]+)\"\\)")
	assert_int(methods.size()).override_failure_message("scan found too few methods: %s" % str(methods)).is_greater_equal(25)
	_check_listed(methods, PcContract.all_methods(), "method", problems)
	_check_listed(signals, PcContract.all_signals(), "signal", problems)
	_check_listed(paths, PcContract.all_paths(), "node path", problems)
	var find_names := PackedStringArray(PcContract.CONTENT_FIND)
	find_names.append(PcContract.MAIN_MENU_BUTTON)
	find_names.append_array(PackedStringArray(PcContract.STUDIO_FIND))
	_check_listed(finds, find_names, "find_child name", problems)
	_check_listed(consts, PackedStringArray(PcContract.CONTENT_CONSTANTS), "content constant", problems)
	var pre := PackedStringArray(PcContract.DECOR_BODY_PREFIXES)
	pre.append_array(PackedStringArray(PcContract.SOLID_GENERATOR_PREFIXES))
	_check_listed(prefixes, pre, "name prefix", problems)
	# 도구 자신의 메서드(playcheck_main → driver.configure)는 도구 스크립트에 있다
	for m: Variant in (PcContract.METHODS["driver"] as Array):
		assert_bool(_script_has_method(TOOL_DIR + "playcheck_driver.gd", String(m))).override_failure_message(String(m)).is_true()
	# (P6-I0) p6_steps → p4_flow 도구 자신 · p6_tools SkipClock(안쪽 클래스)
	for m: Variant in (PcContract.METHODS["flow"] as Array):
		assert_bool(_script_has_method(TOOL_DIR + "p4_flow.gd", String(m))).override_failure_message("p4_flow " + String(m)).is_true()
	var skip_clock: Script = (load(TOOL_DIR + "p6_tools.gd") as Script).get_script_constant_map().get("SkipClock") as Script
	assert_object(skip_clock).override_failure_message("p6_tools.gd has no SkipClock").is_not_null()
	for m: Variant in (PcContract.METHODS["p6_tools"] as Array):
		assert_bool(skip_clock != null and _methods_of(skip_clock).has(String(m))).override_failure_message("SkipClock " + String(m)).is_true()
	# (P6-I0) 화면을 열어야 생기는 제품 객체 = 그 스크립트에 이름이 있다(셸에서 여는 것은 아래 시험 ②)
	for key: String in P6_SCRIPTS.keys():
		for m: Variant in (PcContract.METHODS[key] as Array):
			assert_bool(_script_has_method(String(P6_SCRIPTS[key]), String(m))).override_failure_message("%s %s" % [P6_SCRIPTS[key], m]).is_true()
	# (스튜디오 걸음) 목록 카드에 이름 글이 그 이름으로 있다
	var card: StudioCard = StudioCard.make(StudioEntry.new())
	for n: String in PcContract.STUDIO_FIND:
		assert_object(card.find_child(n, true, false) as Label).override_failure_message("StudioCard has no label " + n).is_not_null()
	card.free()
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()


func _script_has_method(path: String, method: String) -> bool:
	return _methods_of(load(path) as Script).has(method)


func _methods_of(script: Script) -> PackedStringArray:
	var out := PackedStringArray()
	for d: Dictionary in script.get_script_method_list():
		out.append(String(d["name"]))
	return out


func _expect_api(obj: Object, key: String, what: String, problems: Array) -> void:
	if obj == null:
		problems.append("%s: object missing" % what)
		return
	for m: Variant in (PcContract.METHODS.get(key, []) as Array):
		if not obj.has_method(StringName(m)):
			problems.append("%s has no method %s" % [what, m])
	for s: Variant in (PcContract.SIGNALS.get(key, []) as Array):
		if not obj.has_signal(StringName(s)):
			problems.append("%s has no signal %s" % [what, s])


func _expect_paths(base: Node, paths: Dictionary, what: String, problems: Array) -> void:
	for p: Variant in paths.keys():
		var n: Node = base.get_node_or_null(NodePath(String(p)))
		if n == null:
			problems.append("%s has no node %s" % [what, p])
		elif not n.is_class(String(paths[p])):
			problems.append("%s/%s is %s, not %s" % [what, p, n.get_class(), paths[p]])


## 전환이 끝날 때까지(벽시계 상한 — 허브 불러오기는 스레드 로딩이라 headless의 빠른 프레임 수로 재면 들쭉날쭉하다: 실측 약 1,500프레임 ·
## ShellFixture.idle()의 600프레임 상한을 넘을 수 있다). 끝났으면 true.
func _settle(sh: ShellFixture, max_ms: int = SETTLE_MAX_MS) -> bool:
	var t0: int = Time.get_ticks_msec()
	while sh.services.game.is_transitioning() or sh.scenes().is_transitioning():
		if Time.get_ticks_msec() - t0 > max_ms:
			return false
		await get_tree().process_frame
	await sh.frames(2)
	return true


func test_listed_names_exist_in_the_hub_opened_like_the_tool() -> void:
	var sh := ShellFixture.new()
	await sh.open(self, {"config": TestServices.default_config(ROOT)}, false)
	assert_bool(await _settle(sh)).override_failure_message("shell did not reach the main menu").is_true()
	var problems: Array = []
	var main: Node = sh.main
	_expect_api(main, "main", "Main", problems)
	_expect_api(main.call(&"input_manager") as Object, "input", "InputManager", problems)
	_expect_api(main.call(&"audio_manager") as Object, "audio", "AudioManager", problems)
	_expect_api(main.call(&"ui") as Object, "ui", "UIManager", problems)                   # (P4-D) AUTO-P4-01 화면 열쇠
	_expect_api(main.call(&"scene_manager") as Object, "scenes", "SceneManager", problems)   # (P4-D) AUTO-P4-01 전환 막힘
	# (P4-FT — RB-13) AUTO-P4-01 ⑥ 값 검출기: 루트의 App 자동 로드(get_services) → 셸 서비스의 game·stage_manager 속성
	_expect_paths(get_tree().root, PcContract.ROOT_PATHS, "root", problems)
	var app: Node = get_tree().root.get_node_or_null(NodePath("App"))
	_expect_api(app, "app", "App", problems)
	var svc: Object = app.call(&"get_services") as Object if app != null and app.has_method(&"get_services") else null
	assert_object(svc).override_failure_message("App.get_services() is null in the shell").is_not_null()
	if svc != null:
		_expect_api(svc.get(&"game") as Object, "game", "GameManager (services.game)", problems)
		_expect_api(svc.get(&"stage_manager") as Object, "stage_manager", "StageManager (services.stage_manager)", problems)
		_expect_api(svc.get(&"save") as Object, "save", "SaveManager (services.save)", problems)              # (P6-I0) p6_steps 확인
		_expect_api(svc.get(&"progression") as Object, "progression", "ProgressionService (services.progression)", problems)
	# (P5-I2) 편집기 칩 말풍선 — p4_flow 가림 판정(passes_through)이 받개(Catcher)의 부모에서 부른다
	var pop := ParamPopover.new()
	_expect_api(pop, "popover", "ParamPopover", problems)
	assert_object(pop.find_child("Catcher", false, false)).override_failure_message("ParamPopover has no Catcher child").is_not_null()
	pop.free()
	# 메인 메뉴(디버그 빌드)의 「탐험 시험」 — 도구가 find_child로 찾아 누른다
	var btn := main.find_child(PcContract.MAIN_MENU_BUTTON, true, false) as Button
	assert_object(btn).override_failure_message("main menu has no %s button" % PcContract.MAIN_MENU_BUTTON).is_not_null()
	if btn == null:
		await sh.close()
		return
	assert_bool(btn.is_visible_in_tree()).is_true()
	btn.pressed.emit()
	assert_bool(await _settle(sh)).override_failure_message("hub transition did not finish").is_true()
	# 허브 = ContentRoot 자식 중 get_player를 가진 Node3D(pc_core.enter_hub와 같은 찾기)
	var hub: Node3D = null
	for c: Node in (main.call(&"content_root") as Node).get_children():
		if c.has_method(&"get_player") and c is Node3D:
			hub = c as Node3D
	assert_object(hub).override_failure_message("no hub content after pressing %s" % PcContract.MAIN_MENU_BUTTON).is_not_null()
	if hub != null:
		_expect_api(hub, "hub", "hub", problems)
		_expect_api(hub, "hub_p6", "hub (P6 bells)", problems)
		var player := hub.call(&"get_player") as Node
		_expect_api(player, "player", "player", problems)
		if player != null:
			_expect_paths(player, PcContract.PLAYER_PATHS, "player", problems)
			_expect_api(player.call(&"get_rig") as Object, "rig", "player rig", problems)
			_expect_api(player.call(&"get_rig") as Object, "boko_rig", "player rig (P6 cosmetics)", problems)
		_expect_api(hub.call(&"get_camera_controller") as Object, "camera", "camera controller", problems)
		var content := hub.call(&"get_content") as Node
		if content == null:
			problems.append("hub.get_content() is null")
		else:
			_expect_paths(content, PcContract.CONTENT_PATHS, "content", problems)
			for n: String in PcContract.CONTENT_FIND:
				if content.find_child(n, true, false) == null:
					problems.append("content has no %s (find_child)" % n)
			var consts: Dictionary = (content.get_script() as Script).get_script_constant_map() if content.get_script() != null else {}
			for k: String in PcContract.CONTENT_CONSTANTS:
				if not consts.has(k):
					problems.append("content script has no constant %s" % k)
			var decor: Node = content.get_node_or_null(^"Terrain/Decor")
			if decor != null:
				_expect_paths(decor, PcContract.DECOR_PATHS, "Terrain/Decor", problems)
				for prefix: String in PcContract.DECOR_BODY_PREFIXES:
					var bodies := 0
					for ch: Node in decor.get_children():
						if ch is StaticBody3D and String(ch.name).begins_with(prefix):
							bodies += 1
					if bodies == 0:
						problems.append("Terrain/Decor has no StaticBody3D named %s*" % prefix)
				var solids: Node = decor.get_node_or_null(^"TreesAndRocks")
				if solids != null:
					var gens: Dictionary = {}
					for ch: Node in solids.get_children():
						if ch is MultiMeshInstance3D:
							var gen: String = PcProbe.gen_of(String(ch.name))
							var known := false
							for gp: String in PcContract.SOLID_GENERATOR_PREFIXES:
								if gen.begins_with(gp):
									gens[gp] = true
									known = true
							if not known:
								problems.append("TreesAndRocks/%s: generator '%s' is neither tree* nor rock* (pc_probe would call it a rock)" % [ch.name, gen])
					for gp: String in PcContract.SOLID_GENERATOR_PREFIXES:
						if not gens.has(gp):
							problems.append("TreesAndRocks has no MultiMesh for a %s* generator (MM_<generator>_v<n>)" % gp)
		var ids: Array = hub.call(&"get_npc_ids") if hub.has_method(&"get_npc_ids") else []
		assert_int(ids.size()).override_failure_message("hub has no NPC").is_greater_equal(2)
		for id: Variant in ids:
			var npc := hub.call(&"get_npc", id) as Object
			_expect_api(npc, "npc", "npc %s" % String(id), problems)
			if npc != null:
				_expect_api(npc.call(&"get_rig") as Object, "rig", "npc %s rig" % String(id), problems)
	assert_bool(sh.services.game.back_to_main_menu().ok).is_true()
	assert_bool(await _settle(sh)).override_failure_message("back to the main menu did not finish").is_true()
	await sh.close()
	assert_array(sh.mem_log.unconsumed_errors()).override_failure_message(str(sh.mem_log.unconsumed_errors())).is_empty()
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()
