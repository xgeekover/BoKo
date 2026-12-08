class_name ScenarioDriver
extends RefCounted
## [테스트 조립 도우미 — tests/support 전용, TEST_PLAN §1.4 (나)·§3.14 — 구현 P4-I2(단계 4)] E2E 시나리오 대본: SCN-04(W1 처음부터 끝까지).
## **입력 = 공개 신호만**(E-11 · VR-2): 화면 단추의 `pressed` 신호(보이고 켜진 단추만 — 숨거나 꺼진 단추는 누르지 못함 = 막힘으로 기록),
## 게임 입력 의도(`InputManager.trigger` — 실제 키 입력과 같은 길: 잠금·문맥 포함), 편집 원본의 제품 편집 연산(EditOp — 블록 넣기).
## 흐름은 **GameManager 흐름 요청**(화면 단추가 부르는 그대로) + **SceneManager 실제 화면 전이**(P4 흐름 셸 — 실제 main.tscn·App.boot·
## UIManager·SceneManager WORLD_MAP·HUB·PUZZLE·실제 W1 모듈)를 지나간다. 서비스 내부·저장 문서를 직접 꾸미지 않는다.
## **사람 몸짓 대신 한 것(정직하게)**: 허브에서 NPC까지 **걷기** = 보코를 그 NPC 허브 앵커 앞(1.6 m — 허브가 미션 끝에 세우는 자리와 같은
## 계산)에 세우기(`PlayerController.place_at`) — 걷기·길 찾기는 탐험 시험(IT-·창 AUTO-P4-01)이 본다. 그 뒤 상호작용은 실제 입력 의도(interact).
## 블록 넣기 = 팔레트 끌기 대신 편집 연산(창 짝 시험 `tests/ui/test_w1_playthrough_windowed.gd`가 실제 GUI 끌기로 같은 길을 간다 — E-4).
## 막힘 판정 = 기다림마다 상한(벽시계) — 넘으면 `stuck`에 무엇을 기다렸는지·그때 흐름·맨 위 화면·허브 상태를 남기고 false.
## 쓰는 곳: tests/scenario/test_w1_playthrough.gd(SCN-04). 프레임을 넘기는 메서드는 코루틴 — `await driver.x(…)`.

const P4Shell := preload("res://tests/support/p4_shell.gd")
const Puzzle := preload("res://tests/integration/coding/puzzle_screen_support.gd")

const WAIT_MS: int = 20000
const CUTSCENE_MAX_MS: int = 75000       # 오프닝 컷신 상한(HookHost 60 s 상한 + 여유) — 넘으면 막힘
const RUN_MAX_MS: int = 90000            # 한 스테이지 실행(기본 배속) 상한
const FOCUS_MAX_MS: int = 5000
const NPC_STAND_OFF: float = WorldHubController.ANCHOR_STAND_OFF   # 허브가 미션 끝에 보코를 세우는 거리(같은 계산)
const PRESS_MAX: int = 60                # 대화 한 번에 누르는 「다음」 상한(줄 수 × 2 — 글자 다 보이기 + 넘기기)

var shell: P4Shell = null
var main: Node = null
var services: AppServices = null
## 여정 기록(사람이 읽는 줄 — 시험이 끝에 출력) · 기다림 실패 · 평가 결과 [stage_id, StageResult, RewardGrant]
var trace: PackedStringArray = PackedStringArray()
var stuck: PackedStringArray = PackedStringArray()
var evaluated: Array = []
var _offer: MissionOffer = null


func _init(p_shell: P4Shell) -> void:
	shell = p_shell
	main = shell.sh.main
	services = shell.services()
	services.stage_manager.stage_evaluated.connect(_on_evaluated)


# ================================================================================================ 읽기
## UIManager 맨 위 화면 ID(없으면 &"")
func top_screen() -> StringName:
	return shell.sh.ui().top_screen_id()


func top_node() -> Control:
	return shell.sh.ui().get_top_screen()


func flow() -> GameState.Flow:
	return services.game.get_state()


func hub() -> WorldHubController:
	return shell.hub()


## 시나리오 동안 BokoLog ERROR 줄 수(SCN-04 "BokoLog ERROR 0" — 소비하지 않은 ERROR)
func errors_logged() -> int:
	return shell.sh.mem_log.unconsumed_errors().size()


func where() -> String:
	var h: WorldHubController = hub()
	return "flow=%s top=%s route=%s busy=%s" % [GameState.Flow.keys()[flow()], String(top_screen()),
			Route.kind_name(shell.sh.scenes().get_current_route().kind) if shell.sh.scenes().get_current_route() != null else "-",
			String(h.get_busy()) if h != null else "-"]


func note(line: String) -> void:
	trace.append(line)


# ================================================================================================ 기다림
## record = false: 상한을 넘어도 막힘으로 적지 않는다(있으면 좋은 상태를 잠깐 기다릴 때)
func wait_until(cond: Callable, what: String, max_ms: int = WAIT_MS, record: bool = true) -> bool:
	var t0: int = Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - t0 > max_ms:
			if record:
				stuck.append("%s (waited %d ms; %s)" % [what, max_ms, where()])
			return false
		await shell.suite.get_tree().process_frame
	return true


## 전환(GameManager·SceneManager)이 끝날 때까지
func wait_idle(what: String) -> bool:
	return await wait_until(func() -> bool: return not services.game.is_transitioning() and not shell.sh.scenes().is_transitioning(),
			"idle after " + what)


## 셸 흐름이 그 Route 종류에 도착(전환 끝)할 때까지
func wait_route(kind: Route.Kind, what: String, max_ms: int = WAIT_MS) -> bool:
	return await wait_until(func() -> bool:
		var r: Route = shell.sh.scenes().get_current_route()
		return r != null and r.kind == kind and not shell.sh.scenes().is_transitioning() and not services.game.is_transitioning(),
		"route %s — %s" % [Route.kind_name(kind), what], max_ms)


func wait_top(screen_id: StringName, what: String, max_ms: int = WAIT_MS) -> bool:
	return await wait_until(func() -> bool: return top_screen() == screen_id, "screen %s — %s" % [String(screen_id), what], max_ms)


# ================================================================================================ 누르기(공개 신호)
## 보이고 켜진 단추의 pressed 신호(사람이 누를 수 있는 단추만). 못 누르면 stuck에 남기고 false
func press(b: BaseButton, what: String) -> bool:
	if b == null or not is_instance_valid(b):
		stuck.append("press %s: no button (%s)" % [what, where()])
		return false
	if not b.is_visible_in_tree() or b.disabled:
		stuck.append("press %s: %s is %s (%s)" % [what, String(b.name), "hidden" if not b.is_visible_in_tree() else "disabled", where()])
		return false
	b.pressed.emit()
	await shell.sh.frames(2)
	return true


## 노드 아래 이름으로 찾은 단추를 누른다
func press_named(root: Node, node_name: String, what: String) -> bool:
	var b: BaseButton = null
	if root != null:
		var found: Array[Node] = root.find_children(node_name, "BaseButton", true, false)   # 같은 이름의 카드(예: 보상 NewWorld 카드)를 건너뛴다
		b = found[0] as BaseButton if not found.is_empty() else null
	return await press(b, what)


# ================================================================================================ 첫 실행 → 허브
## 첫 실행 화면(언어 카드 → 「다음」 → 별명 「건너뛰기」 — OD-21 기본) → T4 첫 월드 허브 도착까지
func finish_first_run(locale: String = "ko") -> bool:
	if not await wait_top(&"first_run", "first run on a new save"):
		return false
	var fr: Control = top_node()
	if not await press_named(fr, "Locale_" + locale, "first run language"):
		return false
	if not await press_named(fr, "Next", "first run next"):
		return false
	if not await press_named(fr, "Skip", "first run nickname skip"):
		return false
	if not await wait_route(Route.Kind.HUB, "first run → first world hub"):
		return false
	note("first_run: locale=%s nickname skipped → hub %s" % [locale, String(shell.sh.scenes().get_current_route().world_id)])
	return true


## 허브가 조용해질 때까지: 컷신(끝까지 보거나 ⏭) · 대화(완료 대사 — 「다음」 끝까지) · 첫 방문 조작 카드 ✕. 허브가 idle이면 true
func settle_hub(skip_cutscene: bool = false) -> bool:
	if not await wait_until(func() -> bool: return hub() != null and hub().is_inside_tree(), "hub content"):
		return false
	await shell.sh.frames(3)                                   # 허브 진입 흐름 = 한 프레임 뒤(_start_entry_flow)
	var h: WorldHubController = hub()
	if h.get_busy() == &"cutscene":
		var t0: int = Time.get_ticks_msec()
		if skip_cutscene:
			var ov: Control = top_node()
			if not await press_named(ov, "Skip", "cutscene skip"):
				return false
		if not await wait_until(func() -> bool: return h.get_busy() != &"cutscene", "cutscene end", CUTSCENE_MAX_MS):
			return false
		note("hub: cutscene %s in %d ms" % ["skipped" if skip_cutscene else "played to the end", Time.get_ticks_msec() - t0])
		await shell.sh.frames(2)
	if h.get_busy() == &"dialogue":
		var n: int = await finish_dialogue("hub dialogue (outro)")
		if n < 0:
			return false
		note("hub: outro dialogue %d lines" % n)
	var hud: ExploreHud = h.get_ui_host()
	if hud != null and hud.is_controls_card_visible():
		if not await press_named(hud.find_child("Controls", true, false), "Close", "controls card close"):
			return false
		note("hub: controls card closed")
	return await wait_until(func() -> bool: return h.get_busy() == &"", "hub idle")


## 맨 위 대화 상자의 「다음」을 끝까지(글자 다 보이기 + 넘기기). 누른 줄 수(실패 = -1)
func finish_dialogue(what: String) -> int:
	if not await wait_top(&"dialogue", what):
		return -1
	var box: DialogueBox = top_node() as DialogueBox
	var lines: int = box.get_line_keys().size()
	var done: Array[bool] = [false]
	box.finished.connect(func(_skipped: bool) -> void: done[0] = true, CONNECT_ONE_SHOT)
	var presses: int = 0
	while not done[0]:
		if presses >= PRESS_MAX:
			stuck.append("%s: dialogue did not finish after %d presses (%s)" % [what, presses, where()])
			return -1
		if not await press(box.get_next_button(), what + " next"):
			return -1
		presses += 1
	await shell.sh.frames(2)
	return lines


# ================================================================================================ 허브 → NPC → 미션 패널
## NPC와 대화: (그 NPC 앞이 아니면 앵커 앞에 세움 — 걷기 대신) → 상호작용 의도(interact) → 새 미션이면 수락 대사 끝까지 → 미션 패널.
## 패널에 뜬 제안(없으면 null)
func talk_to(npc_id: StringName) -> MissionOffer:
	var h: WorldHubController = hub()
	if h == null or h.get_busy() != &"":
		stuck.append("talk_to %s: hub not idle (%s)" % [String(npc_id), where()])
		return null
	var player: PlayerController = h.get_player()
	var placed: bool = false
	# 미션 끝 도착 자리(그 NPC 앞)면 입력이 다시 켜진 뒤 물리 틀 몇 개 안에 대상이 잡힌다 — 잠깐 기다려 보고, 아니면 앞에 세운다
	await wait_until(func() -> bool: return player.get_focus_target_id() == npc_id, "", 500, false)
	if player.get_focus_target_id() != npc_id:
		var def: NpcDefinition = h.get_world_definition().find_npc(npc_id)
		var marker: Node3D = h.get_content().find_child(def.hub_anchor, true, false) as Node3D if def != null else null
		if marker == null:
			stuck.append("talk_to %s: no hub anchor marker" % String(npc_id))
			return null
		var fwd: Vector3 = -marker.global_basis.z
		fwd.y = 0.0
		fwd = fwd.normalized() if fwd.length_squared() > 1e-6 else Vector3.FORWARD
		player.place_at(marker.global_position + fwd * NPC_STAND_OFF, -fwd)
		placed = true
	if not await wait_until(func() -> bool: return player.get_focus_target_id() == npc_id, "focus on %s" % String(npc_id), FOCUS_MAX_MS):
		var npc: NpcView = h.get_npc(npc_id)
		stuck.append("focus detail: player=%s facing=%s focus=%s npc=%s input=%s explore=%s" % [str(player.global_position),
				str(player.get_facing()), String(player.get_focus_target_id()), str(npc.global_position) if npc != null else "-",
				player.is_input_enabled(), shell.sh.input().is_explore_active()])
		return null
	_offer = null
	h.mission_offer_ready.connect(_on_offer, CONNECT_ONE_SHOT)
	if not shell.sh.input().trigger(&"interact"):
		stuck.append("talk_to %s: interact intent refused (%s)" % [String(npc_id), where()])
		return null
	await shell.sh.frames(2)
	var lines: int = 0
	if top_screen() == &"dialogue":
		lines = await finish_dialogue("mission intro of " + String(npc_id))
		if lines < 0:
			return null
	if not await wait_top(&"mission_panel", "mission panel from " + String(npc_id)):
		return null
	if h.mission_offer_ready.is_connected(_on_offer):
		h.mission_offer_ready.disconnect(_on_offer)
	note("talk %s(%s): intro %d lines → mission panel %s (%s)" % [String(npc_id), "placed" if placed else "already in front", lines,
			String(_offer.mission.mission_id) if _offer != null and _offer.mission != null else "-",
			String(_offer.state) if _offer != null else "-"])
	return _offer


## 미션 패널 「시작!」(처음이면 MissionService.accept → GameManager.enter_stage) → 퍼즐 화면 도착까지. 그 스테이지가 열렸으면 true
func start_mission_stage(mission_id: StringName, stage_id: StringName) -> bool:
	var panel: Control = top_node()
	if top_screen() != &"mission_panel" or panel == null:
		stuck.append("start %s: no mission panel (%s)" % [String(stage_id), where()])
		return false
	var shown: Dictionary = panel.call(&"get_shown") as Dictionary
	if String(shown.get("mission_id", "")) != String(mission_id) or String(shown.get("stage_id", "")) != String(stage_id):
		stuck.append("start: panel shows %s/%s, expected %s/%s" % [shown.get("mission_id", ""), shown.get("stage_id", ""),
				String(mission_id), String(stage_id)])
		return false
	if not await press_named(panel, "Start", "mission panel start"):
		return false
	return await _arrive_puzzle(stage_id, "mission start")


func _arrive_puzzle(stage_id: StringName, what: String) -> bool:
	if not await wait_route(Route.Kind.PUZZLE, what):
		return false
	if not await wait_until(func() -> bool: return top_node() is CodingEditorScreen and shell.stage() != null, "puzzle screen " + what):
		return false
	shell.screen = top_node() as CodingEditorScreen
	var s: StageSession = shell.session()
	if s == null or s.stage == null or s.stage.stage_id != stage_id:
		stuck.append("%s: puzzle opened %s, expected %s" % [what, String(s.stage.stage_id) if s != null and s.stage != null else "-",
				String(stage_id)])
		return false
	return true


# ================================================================================================ 퍼즐 → 보상
## 지금 퍼즐에서: 안내(새 블록 카드 「좋아!」) → 기준 해답(expect.success ∧ stars)을 편집기에 넣고(편집 연산) → 튜토리얼이 말풍선 [다음]을
## 기다리면 누름 → 「실행」 → 성공 → 보상 모달까지. 평가 결과(StageResult — 실패면 null)
func solve_current_stage(stars: int = 3) -> StageResult:
	var sid: StringName = shell.session().stage.stage_id
	shell.stage().get_camera_rig().skip_intro()               # 아이의 첫 클릭 = 카메라 소개 건너뛰기(P4Shell.enter_stage와 같음)
	await shell.sh.frames(3)                                   # 안내 = 화면이 트리에 들어온 다음 틀(start_guides)
	var screen: CodingEditorScreen = shell.screen
	var card_blocks: PackedStringArray = PackedStringArray()
	if is_instance_valid(screen.new_block_card):
		card_blocks = screen.new_block_card.block_ids()
		if not await press(screen.new_block_card.ok_button(), "new block card ok"):
			return null
	var program: Dictionary = shell.reference_program(sid, stars)
	if program.is_empty():
		stuck.append("solve %s: no reference solution with %d stars" % [String(sid), stars])
		return null
	Puzzle.set_program(shell.session(), program)
	await shell.sh.frames(2)
	var tut_steps: int = 0
	while screen.tutorial.is_active() and screen.tutorial.waiting_for() == &"tap" and tut_steps < 8:
		if not await press(screen.coach.next_button(), "coach next"):
			return null
		tut_steps += 1
	var tutorial_on: bool = screen.tutorial.is_active()
	var n_before: int = evaluated.size()
	if not await press(screen.control_bar.run_button, "run " + String(sid)):
		return null
	if not await wait_until(func() -> bool: return shell.controller() != null \
			and P4Shell.END_STATES.has(shell.controller().get_state()), "run end " + String(sid), RUN_MAX_MS):
		return null
	var st: String = shell.state_name()
	if shell.controller().get_state() != ExecutionController.State.SUCCEEDED:
		stuck.append("solve %s: run ended %s" % [String(sid), st])
		return null
	if not await wait_top(&"reward", "reward after " + String(sid)):
		return null
	if evaluated.size() != n_before + 1:
		stuck.append("solve %s: stage_evaluated %d times" % [String(sid), evaluated.size() - n_before])
		return null
	var res: StageResult = evaluated[evaluated.size() - 1][1]
	var grant: RewardGrant = evaluated[evaluated.size() - 1][2]
	note("puzzle %s: card=%s tutorial=%s blocks=%d → %s stars=%d coins+%d xp+%d items=%s ach=%s" % [String(sid),
			",".join(card_blocks) if not card_blocks.is_empty() else "-", "on" if tutorial_on else "-", res.blocks_used, st, res.stars,
			grant.coins if grant != null else -1, grant.xp if grant != null else -1,
			",".join(grant.items) if grant != null else "", ",".join(grant.achievements) if grant != null else ""])
	return res


## 보상 화면의 단추 하나(action 비면 주 행동 — 아이가 누를 가장 큰 단추) → 다음 화면 도착(전환 끝)까지. 누른 동작(실패 = &"")
func finish_reward(action: StringName = &"") -> StringName:
	if top_screen() != &"reward":
		stuck.append("finish_reward: no reward screen (%s)" % where())
		return &""
	var rs: RewardScreen = top_node() as RewardScreen
	var shown: Dictionary = rs.get_shown()
	var act: StringName = action if action != &"" else StringName(String(shown.get("primary", "")))
	if not RewardScreen.BUTTONS.has(act):
		stuck.append("finish_reward: unknown action %s (shown %s)" % [String(act), str(shown)])
		return &""
	var bname: String = String((RewardScreen.BUTTONS[act] as Array)[0])
	if rs.find_children(bname, "BaseButton", true, false).is_empty():
		var names: PackedStringArray = PackedStringArray()
		for n: Node in rs.find_children("*", "BaseButton", true, false):
			names.append("%s(%s)" % [String(n.name), "visible" if (n as CanvasItem).is_visible_in_tree() else "hidden"])
		stuck.append("finish_reward: no %s button for %s — buttons %s · shown %s" % [bname, String(act), str(names), str(shown)])
		return &""
	if not await press_named(rs, bname, "reward " + String(act)):
		return &""
	if not await wait_idle("reward " + String(act)):
		return &""
	await shell.sh.frames(2)
	note("reward %s: %s → %s" % [String(shown.get("stage_id", "")) if shown.has("stage_id") else "", String(act),
			Route.kind_name(shell.sh.scenes().get_current_route().kind)])
	return act


## 미션의 다음 스테이지로(보상 「다음 단계」 = T10 같은 미션 다음 스테이지) — 퍼즐 도착까지
func next_stage_arrive(stage_id: StringName) -> bool:
	if await finish_reward(&"next") != &"next":
		return false
	return await _arrive_puzzle(stage_id, "reward next")


# ================================================================================================ 월드맵
func world_map_screen() -> WorldMapScreen:
	return top_node() as WorldMapScreen if top_screen() == &"world_map" else null


func world_card(world_id: StringName) -> WorldMapModel.Entry:
	var wm: WorldMapScreen = world_map_screen()
	if wm == null:
		return null
	for e: WorldMapModel.Entry in wm.get_entries():
		if e.world_id == world_id:
			return e
	return null


## 월드맵에서 그 섬 고르기(태그 누름) → 「들어가기」 → 허브 도착까지
func enter_world_from_map(world_id: StringName) -> bool:
	var wm: WorldMapScreen = world_map_screen()
	if wm == null:
		stuck.append("enter_world_from_map: not on the world map (%s)" % where())
		return false
	if not await press(wm.get_tag(world_id), "world map tag " + String(world_id)):
		return false
	if not await press(wm.get_enter_button(), "world map enter " + String(world_id)):
		return false
	return await wait_route(Route.Kind.HUB, "world map → hub " + String(world_id))


## 허브 HUD 🗺 → 월드맵 도착까지
func open_world_map_from_hub() -> bool:
	var h: WorldHubController = hub()
	var hud: ExploreHud = h.get_ui_host() if h != null else null
	if hud == null:
		stuck.append("open_world_map_from_hub: no hud (%s)" % where())
		return false
	if not await press(hud.get_world_map_button(), "hud world map"):
		return false
	return await wait_route(Route.Kind.WORLD_MAP, "hub → world map") and await wait_top(&"world_map", "world map screen")


func _on_evaluated(result: StageResult, grant: RewardGrant) -> void:
	evaluated.append([result.stage_id if result != null else &"", result, grant])


func _on_offer(offer: MissionOffer) -> void:
	_offer = offer
