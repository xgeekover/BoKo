extends GdUnitTestSuite
## (P4-R — 화면 기능 시험, 계획 ID 없음 — PHASE4_PLAN 부록 C E-8) 미션 패널 `mission_panel`(WF-07 · UI_UX_SPEC §5.8 U-UX-13) **상태**:
## offer(열림 — 시작 가능 · 처음 시작이면 MissionService.accept로 수락) · offer(잠김 — 시작 비활성 + 안내) · review(퍼즐 📜 — 계속하기 하나) ·
## 내용(NPC·미션 제목·"스테이지 n / 전체"·목표 칩·첫 성공 보상 미리보기(Core 표 / 스테이지 덮어쓰기)·최고 기록 별·"도전" 한 줄·배우는 것)이
## 실제 W1 데이터·진행에서 온다. 진행은 MissionService.accept·GameManager.enter_stage로만 바뀐다(R-19).
## **실물**: 셸(App.boot·UIManager·테마·Core 카탈로그·rewards.json)·실제 W1 모듈(ResModuleSource res://modules)·WorldRegistry·MissionService·
##   ProgressionService·SaveManager(InMemory 저장 — TestServices 대역)·MissionPanel.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const SCENE: String = "res://presentation/hud/mission_panel.tscn"
const LUMI: StringName = &"adventure_island.npc_lumi"
const BAU: StringName = &"adventure_island.npc_bau"
const M01: StringName = &"adventure_island.m01"
const S01: StringName = &"adventure_island.s01"
const S03: StringName = &"adventure_island.s03"
const S12: StringName = &"adventure_island.s12"

var _sh: ShellFixture = null
var _host: CanvasLayer = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	_host = CanvasLayer.new()
	_host.layer = 60
	add_child(_host)


func after_test() -> void:
	if is_instance_valid(_host):
		_host.queue_free()
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


func _open(args: Dictionary) -> MissionPanel:
	var node: MissionPanel = (load(SCENE) as PackedScene).instantiate() as MissionPanel
	node.setup(_sh.services, args)
	_host.add_child(node)
	await _sh.frames(2)
	return node


## 열린 미션(루미 m01 — 수락 전): 시작 가능 · 나중에 · 스테이지 1/2 · 목표 = 깃발 · 첫 성공 보상 = Core rewards.json first_clear(10·20) ·
## 도전 = par 블록 수 · 배우는 것 · 시작! = 수락(MissionService) → enter_stage(메인 메뉴에서는 GameManager가 거부 — 패널은 열린 채)
func test_offer_available_shows_mission_and_accepts_on_start() -> void:
	var offer: MissionOffer = _sh.services.missions.get_offer(LUMI)
	assert_str(String(offer.state)).is_equal("available")
	var panel: MissionPanel = await _open({"offer": offer, "mode": &"offer", "stage_id": &""})
	var shown: Dictionary = panel.get_shown()
	assert_str(String(shown["mode"])).is_equal("offer")
	assert_str(String(shown["state"])).is_equal("available")
	assert_str(String(shown["mission_id"])).is_equal(String(M01))
	assert_str(String(shown["stage_id"])).is_equal(String(S01))
	assert_array(shown["progress"] as Array).is_equal([1, 2])
	assert_array(shown["goals"] as Array).is_equal(["reach"])
	assert_dict(shown["preview"] as Dictionary).is_equal({"coins": 10, "xp": 20})
	assert_int(int(shown["best_stars"])).is_equal(0)
	assert_int(int(shown["challenge"])).is_equal(_sh.services.worlds.get_stage(S01).par_blocks())
	assert_array(shown["actions"] as Array).is_equal(["later", "start"])
	assert_bool(bool(shown["start_enabled"])).is_true()
	assert_int((shown["objectives"] as Array).size()).is_greater(0)
	assert_str((panel.find_child("MissionTitle", true, false) as Label).text).is_equal(String(offer.mission.title_key))
	assert_object(panel.find_child("Challenge", true, false)).is_not_null()
	# 시작! → 수락(처음) → enter_stage(메인 메뉴 = T7 거부 → 패널 그대로)
	(panel.find_child("Start", true, false) as Button).pressed.emit()
	await _sh.frames(1)
	assert_str(String(_sh.services.missions.mission_state(M01))).is_equal("accepted")
	assert_bool(is_instance_valid(panel) and panel.is_inside_tree()).is_true()


## (그림 다듬기 — D-193) 얼굴 = 그 미션 NPC의 3D 리그 초상(몸 색 · 액세서리 = world.json) · 이름표 = 잉크 글자가 읽히는 친구 색 · 닫으면 3D 장면도 사라진다
func test_portrait_shows_the_mission_npc_rig() -> void:
	var panel: MissionPanel = await _open({"offer": null, "mode": &"review", "stage_id": &"adventure_island.s06"})
	var face: PortraitView = panel.find_child("NpcFace", true, false) as PortraitView
	assert_object(face).is_not_null()
	var look: Dictionary = (_sh.services.worlds.get_npc(BAU).to_dict()["appearance"] as Dictionary)
	var rig: ProceduralNpcRig = face.get_rig() as ProceduralNpcRig
	assert_object(rig).override_failure_message("portrait has no rig").is_not_null()
	assert_str(rig.get_body_color().to_html(false)).is_equal(Color.html(String(look["body_color"])).to_html(false))
	assert_object(rig.get_cosmetic_node(&"accessory")).is_not_null()
	for rw: RegisteredWorld in _sh.services.worlds.list_worlds():
		for npc: NpcDefinition in rw.world.npcs:
			var c: Color = PortraitView.color_of(npc, Color.BLACK)
			assert_float(ColorPatterns.contrast_ratio(UiTokens.INK, PortraitView.tag_color(c))) \
					.override_failure_message("name tag of %s is hard to read" % npc.npc_id).is_greater_equal(4.5)
	var viewport: SubViewport = face.find_children("*", "SubViewport", true, false)[0] as SubViewport
	panel.handle_back()
	await _sh.frames(3)
	assert_bool(is_instance_valid(viewport)).override_failure_message("portrait scene outlived the panel").is_false()


## 잠긴 미션: 시작 비활성 + "아직 열리지 않았어." / 열린 미션이면 그 반대(상태가 단추에 그대로)
func test_locked_offer_disables_start() -> void:
	var offer := MissionOffer.new()
	offer.npc_id = BAU
	offer.mission = _sh.services.worlds.get_mission(&"adventure_island.m03")
	offer.state = &"locked"
	offer.next_stage_id = &""
	var panel: MissionPanel = await _open({"offer": offer, "mode": &"offer", "stage_id": &"adventure_island.s06"})
	var shown: Dictionary = panel.get_shown()
	assert_str(String(shown["state"])).is_equal("locked")
	assert_bool(bool(shown["start_enabled"])).is_false()
	assert_bool((panel.find_child("Start", true, false) as Button).disabled).is_true()
	assert_object(panel.find_child("Locked", true, false)).is_not_null()
	assert_array(shown["progress"] as Array).is_equal([1, 3])
	# 실제 MissionService의 바우 오퍼 상태가 무엇이든 단추가 그 상태를 따른다
	var real: MissionOffer = _sh.services.missions.get_offer(BAU)
	var p2: MissionPanel = await _open({"offer": real, "mode": &"offer", "stage_id": &""})
	assert_bool(bool(p2.get_shown()["start_enabled"])).is_equal(real.state != &"locked" and real.next_stage_id != &"")


## 다시 보기(퍼즐 📜): offer 없이 스테이지로 미션을 찾고 단추는 계속하기 하나(주 행동) · 닫기
func test_review_mode_has_one_continue_action() -> void:
	var panel: MissionPanel = await _open({"offer": null, "mode": &"review", "stage_id": S03})
	var shown: Dictionary = panel.get_shown()
	assert_str(String(shown["mode"])).is_equal("review")
	assert_str(String(shown["mission_id"])).is_equal("adventure_island.m02")
	assert_array(shown["progress"] as Array).is_equal([1, 3])
	assert_array(shown["actions"] as Array).is_equal(["continue"])
	assert_str(String(shown["primary"])).is_equal("Continue")
	assert_object(panel.find_child("Start", true, false)).is_null()
	assert_object(panel.find_child("Later", true, false)).is_null()


## 보상 미리보기: 도전 스테이지(s12 — 스테이지 rewards.first_clear 30·50) · 이미 깬 스테이지 = 미리보기 없음 + 최고 기록 별
func test_preview_follows_stage_rewards_and_progress() -> void:
	var p12: MissionPanel = await _open({"offer": null, "mode": &"review", "stage_id": S12})
	assert_dict(p12.get_shown()["preview"] as Dictionary).is_equal({"coins": 30, "xp": 50})
	var data: SaveData = _sh.services.save.get_data()
	data.stages[String(S01)] = {"completed": true, "best_stars": 2, "attempts": 1}
	var p1: MissionPanel = await _open({"offer": null, "mode": &"review", "stage_id": S01})
	assert_dict(p1.get_shown()["preview"] as Dictionary).is_empty()
	assert_int(int(p1.get_shown()["best_stars"])).is_equal(2)
	assert_object(p1.find_child("Coins", true, false)).is_null()


# ------------------------------------------------------------------ (P4-FP 단계 6) 그려진 값·실제 목적지·키보드 — R-β 변이 R13·R14·R15 · RB-08

## 최고 기록 줄의 별 아이콘(TextureRect) → [칠함, 테두리]
static func _best_icons(panel: MissionPanel) -> Array[int]:
	var filled: int = 0
	var outline: int = 0
	for c: Node in panel.find_child("Best", true, false).get_children():
		if c is TextureRect and (c as TextureRect).texture != null:
			var path: String = (c as TextureRect).texture.resource_path
			if path.ends_with("banner_star.svg"):
				filled += 1
			elif path.ends_with("star_outline.svg"):
				outline += 1
	return [filled, outline]


## R13 최고 기록 ★ = 칠한 별 그림 수가 저장 best_stars(2 → 칠함 2 · 테두리 1 / 0 → 0 · 3)
func test_r13_best_row_draws_best_stars() -> void:
	var data: SaveData = _sh.services.save.get_data()
	data.stages[String(S01)] = {"completed": true, "best_stars": 2, "attempts": 1}
	var p1: MissionPanel = await _open({"offer": null, "mode": &"review", "stage_id": S01})
	assert_array(_best_icons(p1)).override_failure_message("best 2 drew %s" % str(_best_icons(p1))).is_equal([2, 1])
	var p3: MissionPanel = await _open({"offer": null, "mode": &"review", "stage_id": S03})
	assert_array(_best_icons(p3)).is_equal([0, 3])


## R15 보상 미리보기의 그려진 글: 코인 칸 = "코인 +10" · XP 칸 = "XP +20"(Core rewards.json first_clear — 칸이 뒤바뀌지 않는다)
func test_r15_preview_draws_coins_and_xp_text() -> void:
	var panel: MissionPanel = await _open({"offer": _sh.services.missions.get_offer(LUMI), "mode": &"offer", "stage_id": &""})
	var row: Node = panel.find_child("Reward", true, false).find_child("RewardBox", false, false).find_child("Row", false, false)
	var coins: Label = row.find_child("Coins", false, false).find_children("*", "Label", true, false)[0] as Label
	var xp: Label = row.find_child("Xp", false, false).find_children("*", "Label", true, false)[0] as Label
	assert_str(coins.text).is_equal(tr("core.ui.reward.coins").format({"n": 10}))
	assert_str(xp.text).is_equal(tr("core.ui.reward.xp").format({"n": 20}))


## R14 「시작!」(실제 클릭) = 패널이 보여 준 스테이지로 — 오퍼의 다음 스테이지(s04)가 아닌 고른 s03(스테이지 선택에서 깬 스테이지 다시 하기 꼴).
## T7을 받는 흐름(WORLD_MAP)에서 UIManager 모달로 연다 → 열린 퍼즐의 stage_id == s03
func test_r14_start_enters_the_stage_the_panel_shows() -> void:
	var data: SaveData = _sh.services.save.get_data()
	for sid: String in ["adventure_island.s01", "adventure_island.s02", String(S03)]:
		data.stages[sid] = {"completed": true, "best_stars": 3, "attempts": 1}
	data.ui_state["seen_blocks"] = ["move_forward", "turn_left", "turn_right", "interact"]
	data.ui_state["seen_tips"] = ["step_mode"]
	assert_bool(_sh.services.game.open_world_map().ok).is_true()
	await _sh.idle()
	assert_int(_sh.services.game.get_state()).is_equal(GameState.Flow.WORLD_MAP)
	var offer := MissionOffer.new()
	offer.npc_id = BAU
	offer.mission = _sh.services.worlds.get_mission(&"adventure_island.m02")
	offer.state = &"accepted"
	offer.next_stage_id = &"adventure_island.s04"
	var panel: MissionPanel = _sh.ui().open_modal(&"mission_panel", {"offer": offer, "mode": &"offer", "stage_id": S03}) as MissionPanel
	assert_object(panel).is_not_null()
	await _sh.frames(2)
	assert_str(String(panel.get_shown()["stage_id"])).is_equal(String(S03))
	await _click(panel.find_child("Start", true, false) as Control)
	await _sh.idle()
	assert_int(_sh.services.game.get_state()).override_failure_message("start did not enter a puzzle").is_equal(GameState.Flow.PUZZLE)
	assert_str(String(_sh.services.stage_manager.get_session().stage.stage_id)).override_failure_message("start entered another stage").is_equal(String(S03))


## RB-08(= CR-FH-7 · D-088) 「시작!」이 비활성(잠긴 오퍼)이면 초점 = 「나중에」 · Tab(실제 키)으로 ✕·「나중에」에 닿고 Enter(실제 키) = 닫기
func test_rb08_locked_offer_focuses_later_and_tab_moves() -> void:
	var offer := MissionOffer.new()
	offer.npc_id = BAU
	offer.mission = _sh.services.worlds.get_mission(&"adventure_island.m03")
	offer.state = &"locked"
	offer.next_stage_id = &""
	var panel: MissionPanel = await _open({"offer": offer, "mode": &"offer", "stage_id": &"adventure_island.s06"})
	var later: Button = panel.find_child("Later", true, false) as Button
	var close: Button = panel.find_child("Close", true, false) as Button
	assert_bool((panel.find_child("Start", true, false) as Button).disabled).is_true()
	assert_object(get_viewport().gui_get_focus_owner()).override_failure_message("no focus with a disabled start").is_same(later)
	var seen: Dictionary = {}
	for i: int in range(4):
		await _key(KEY_TAB)
		var f: Control = get_viewport().gui_get_focus_owner()
		seen[f] = String(f.name) if f != null else "<none>"
	assert_bool(seen.has(close) and seen.has(later)).override_failure_message("Tab stops: %s" % str(seen.values())).is_true()
	for i2: int in range(4):                                                         # 「나중에」로 돌아와 Enter(실제 키) = 닫기
		if get_viewport().gui_get_focus_owner() == later:
			break
		await _key(KEY_TAB)
	assert_object(get_viewport().gui_get_focus_owner()).is_same(later)
	await _key(KEY_ENTER)
	await _sh.frames(2)
	assert_bool(is_instance_valid(panel) and panel.is_inside_tree()).override_failure_message("Enter on [later] did not close the panel").is_false()


func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		get_viewport().push_input(ev, true)
		await _sh.frames(1)
	await _sh.frames(2)


func _click(c: Control) -> void:
	var at: Vector2 = c.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
		await _sh.frames(1)
	await _sh.frames(3)


## (D-193) 작은 얼굴(힌트 카드 · 실패 패널 · 말풍선)의 초상은 움직임 줄이기를 스스로 따라가고, 숨은 동안에는 다시 그리지 않는다
func test_small_portrait_follows_reduce_motion_by_itself_and_rests_while_hidden() -> void:
	await _open({"offer": null, "mode": &"review", "stage_id": &"adventure_island.s06"})
	var s: AppServices = _sh.services
	var npc: NpcDefinition = s.worlds.get_npc(BAU)
	var holder: Control = auto_free(Control.new())
	add_child(holder)
	var badge := HintCard.NpcBadge.new(56.0)
	holder.add_child(badge)
	badge.set_npc(npc, s)
	var face: PortraitView = badge.portrait()
	assert_object(face.get_rig()).is_not_null()
	face.nudge()
	face._process(0.1)
	assert_float(face.get_rig().scale.y).is_greater(1.0)                     # 통통
	s.settings.set_value(&"accessibility", &"reduce_motion", true)           # 쓰는 쪽이 알려 주지 않아도
	assert_float(face.get_rig().scale.y).is_equal_approx(1.0, 0.0001)
	face.nudge()
	face._process(0.1)
	assert_float(face.get_rig().scale.y).is_equal_approx(1.0, 0.0001)
	# 숨은 동안: 다시 그리기를 걸지 않는다
	s.settings.set_value(&"accessibility", &"reduce_motion", false)
	var view: SubViewport = face.find_child("Viewport", false, false) as SubViewport
	holder.hide()
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	for k: int in range(20):
		face._process(0.1)
	assert_int(view.render_target_update_mode).is_equal(SubViewport.UPDATE_DISABLED)
	holder.show()
	assert_int(view.render_target_update_mode).is_equal(SubViewport.UPDATE_ONCE)


## (D-193) 보코의 초상 = 지금 입은 보코 리그. 자산이 없으면(대역 조립) 대신 그린 얼굴
func test_boko_portrait_wears_the_current_outfit() -> void:
	await _open({"offer": null, "mode": &"review", "stage_id": &"adventure_island.s06"})
	var badge: HintCard.NpcBadge = auto_free(HintCard.NpcBadge.new(88.0))
	add_child(badge)
	badge.set_boko(_sh.services)
	var rig: CharacterRig = badge.portrait().get_rig()
	assert_object(rig).is_not_null()
	assert_bool(rig is ProceduralRig and not rig is ProceduralNpcRig).is_true()
	assert_int(rig.get_socket(&"head").get_child_count()).override_failure_message("no hat").is_greater(0)
	# 갈아입음 알림을 받으면 저장된 장착을 다시 입는다(기본 = 탐험 모자 그대로)
	var change := ProgressChange.new()
	change.kind = &"cosmetic"
	_sh.services.events.progress_changed.emit(change)
	assert_int(rig.get_socket(&"head").get_child_count()).is_greater(0)
