extends GdUnitTestSuite
## (P6-CS — 화면 기능 시험, 계획 ID 없음) **업적 알림 대기열**(UI_UX_SPEC §6.14 · WF-14 §2 — 🏅 배지 아이콘 + "새 배지! {이름}", 같은 토스트 큐 · 동시 1개):
## ① 스테이지 밖 업적(events.achievement_unlocked만) = 토스트(글 = 그 업적 이름을 넣은 문장 · 아이콘 = 그 업적 아이콘 파일) ② 같은 평가의 보상(events.reward_granted
##   — StageOutcomeService가 먼저 보냄)에 든 배지 = 보상 화면 카드가 보이므로 토스트 건너뜀(§6.12 — 한 번만, 다음 알림은 토스트) ③ 모달이 떠 있는 동안
##   보통 토스트는 기다리고(떠 있던 업적도 거둬 맨 앞으로) 중요한 것(저장 실패 · 되돌리기)만 그대로, 모달이 닫히면 차례로 ④ (D-193 검토) 미션 패널 · 끝 화면 ·
##   컷신 · 화면이 스스로 띄운 겹창도 같다 ⑤ 월드맵의 토스트는 카드가 아니라 하늘에.
## **실물**: CompositionRoot 조립(TestServices) · 실제 Core 업적 카탈로그 · EventManager · UIManager(토스트 큐) · Toast · RewardScreen(모달) · 실제 W1 모듈.
## **대역**: TestServices 기본. 사건은 시험이 EventManager에 보낸다(만드는 쪽 = StageOutcomeService·ProgressionService — 그 순서는 test_reward_replay.gd가
##   실제 실행으로 본다).

const Rig = preload("res://tests/integration/ui/test_menu_p4.gd")
const S03: StringName = &"adventure_island.s03"
const BELLS_ALL: StringName = &"core.ach_bells_all"
const FIRST_CLEAR: StringName = &"core.ach_first_clear"
const STEP_5: StringName = &"core.ach_step_5"

var _rig: Dictionary = {}


func after_test() -> void:
	Rig.close_rig(_rig)
	_rig = {}


func _s() -> AppServices:
	return _rig["services"]


func _ui() -> UIManager:
	return _rig["ui"]


func _toast_text() -> String:
	var t: Control = _ui().get_toast_node()
	return (t.call(&"get_text_label") as Label).text if t != null else ""


func _toast_line(id: StringName) -> String:
	return tr("core.ui.toast.achievement").format({"name": tr(_s().progression.get_achievement(id).name_key)})


func _open_reward(achievements: Array) -> Control:
	var r := StageResult.new()
	r.stage_id = S03
	r.success = true
	r.stars = 3
	r.blocks_used = 6
	r.commands_executed = 6
	r.attempt_index = 1
	var g := RewardGrant.empty()
	g.coins = 10
	g.xp = 10
	g.level_before = 1
	g.level_after = 1
	g.achievements = PackedStringArray(achievements)
	var node: Control = _ui().open_modal(&"reward", {"stage_id": S03, "result": r, "grant": g})
	await Rig.frames(self, 3)
	return node


## ① 스테이지 밖 업적 → 토스트: 글 = "새 배지! {업적 이름}"(그 언어로) · 아이콘 = 그 업적 정의 아이콘 · 종류 표식 achievement
func test_achievement_outside_a_stage_shows_a_badge_toast() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	var def: AchievementDefinition = _s().progression.get_achievement(BELLS_ALL)
	assert_object(def).is_not_null()
	_s().events.achievement_unlocked.emit(BELLS_ALL)
	await Rig.frames(self, 2)
	var t: Control = _ui().get_toast_node()
	assert_object(t).override_failure_message("no toast for an achievement outside a stage").is_not_null()
	assert_str(_toast_text()).is_equal(_toast_line(BELLS_ALL))
	assert_bool(_toast_text().contains(tr(def.name_key))).is_true()
	var icon: TextureRect = t.call(&"get_icon") as TextureRect
	assert_object(icon).is_not_null()
	assert_str(icon.texture.resource_path).is_equal(def.icon)
	assert_str(String(t.get_meta(&"toast_kind"))).is_equal("achievement")
	# 언어를 바꾸면 이름도 그 언어로(번역된 이름을 저장하지 않음 — LocText key_args)
	_s().localization.set_locale("en")
	await Rig.frames(self, 2)
	assert_str(_toast_text()).is_equal(_toast_line(BELLS_ALL))
	_s().localization.set_locale("ko")


## ② 보상 화면 카드에 든 배지(같은 평가의 reward_granted가 먼저) = 토스트 없음 — 한 번만 건너뛰고, 그 뒤 같은 id 알림은 토스트
func test_badges_shown_on_the_reward_screen_skip_the_toast() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	var g := RewardGrant.empty()
	g.achievements = PackedStringArray([String(FIRST_CLEAR)])
	_s().events.reward_granted.emit(g)
	_s().events.achievement_unlocked.emit(FIRST_CLEAR)
	await Rig.frames(self, 2)
	assert_object(_ui().get_toast_node()).override_failure_message("a reward-card badge also got a toast").is_null()
	assert_int(_ui().get_toast_queue_size()).is_equal(0)
	_s().events.achievement_unlocked.emit(STEP_5)                                           # 보상에 없던 것 = 토스트
	await Rig.frames(self, 2)
	assert_str(_toast_text()).is_equal(_toast_line(STEP_5))
	_ui().get_toast_node().queue_free()
	await Rig.frames(self, 3)
	_s().events.achievement_unlocked.emit(FIRST_CLEAR)                                      # 건너뜀 표식은 한 번 쓰면 지워짐
	await Rig.frames(self, 2)
	assert_array(Array(_ui().get_toast_keys())).contains(["core.ui.toast.achievement"])


## ③ 보상 모달 동안: 떠 있던 업적 토스트는 거둬 큐 맨 앞(모달 위에 안 보임) · 새 업적 알림도 기다림 · 다른 토스트는 그대로 뜸 · 모달 닫힘 → 업적 토스트 차례로
func test_reward_modal_holds_achievement_toasts_until_it_closes() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	Rig.to_main_menu(_s())
	_ui().replace(&"main_menu", {})
	_s().events.achievement_unlocked.emit(BELLS_ALL)
	await Rig.frames(self, 2)
	assert_str(_toast_text()).is_equal(_toast_line(BELLS_ALL))
	await _open_reward([])
	assert_object(_ui().get_toast_node()).override_failure_message("achievement toast stayed over the reward screen").is_null()
	assert_array(Array(_ui().get_toast_keys())).is_equal(["core.ui.toast.achievement"])
	_s().events.achievement_unlocked.emit(STEP_5)
	await Rig.frames(self, 2)
	assert_object(_ui().get_toast_node()).is_null()
	assert_int(_ui().get_toast_queue_size()).is_equal(2)
	_ui().show_toast("core.ui.toast.cannot_save_now")                                       # 업적이 아닌 토스트는 모달 위에도 바로
	await Rig.frames(self, 2)
	assert_str(String(_ui().get_toast_node().get_meta(&"toast_key"))).is_equal("core.ui.toast.cannot_save_now")
	_ui().get_toast_node().queue_free()
	await Rig.frames(self, 3)
	assert_object(_ui().get_toast_node()).is_null()                                         # 남은 둘은 업적 — 계속 기다림
	_ui().close_modal(&"reward")
	await Rig.frames(self, 2)
	assert_str(_toast_text()).is_equal(_toast_line(BELLS_ALL))                              # 거둔 것이 먼저(처음부터 다시)
	_ui().get_toast_node().queue_free()
	await Rig.frames(self, 3)
	assert_str(_toast_text()).is_equal(_toast_line(STEP_5))
	assert_int(_ui().get_toast_queue_size()).is_equal(1)


## ④ 모달마다: 보통 토스트는 모달 위에 뜨지 않고 기다렸다가 닫힌 뒤 뜬다. 저장 실패는 바로 뜨고 누를 것을 덮지 않는다
func test_ordinary_toasts_wait_under_every_modal_and_save_errors_cover_no_button() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	Rig.to_main_menu(_s())
	_ui().replace(&"main_menu", {})
	var ctx := CutsceneContext.new()
	var modals: Dictionary = {
		&"mission_panel": {"stage_id": S03, "mode": &"puzzle"}, &"ending": {"world_id": &"adventure_island"}, &"pause": {},
		&"cutscene": {"world_id": &"adventure_island", "script_id": &"opening", "context": ctx},
		&"confirm": {"title_key": "core.ui.menu.quit_ask", "yes_key": "core.ui.yes", "no_key": "core.ui.no"}}
	for id: StringName in modals.keys():
		var modal: Control = _ui().open_modal(id, modals[id])
		assert_object(modal).override_failure_message(String(id)).is_not_null()
		await Rig.frames(self, 3)
		_s().events.toast_requested.emit("core.ui.toast.story_replay", {})
		_s().events.achievement_unlocked.emit(STEP_5)
		await Rig.frames(self, 2)
		assert_object(_ui().get_toast_node()).override_failure_message("%s: an ordinary toast covers the modal" % id).is_null()
		_ui().show_toast("core.ui.toast.save_failed", {}, UiTokens.TOAST_LONG_SEC)
		await Rig.frames(self, 3)
		var t: Control = _ui().get_toast_node()
		assert_object(t).override_failure_message("%s: the save error waits" % id).is_not_null()
		var mine := Rect2(t.position, t.size)
		for n: Node in modal.find_children("*", "BaseButton", true, false):
			var b := n as BaseButton
			if b.is_visible_in_tree():
				assert_bool(CalmPlace.shown_rect(b).intersects(mine.grow(-1.0))).override_failure_message("%s: toast %s covers %s %s" % [id, mine, b.name,
						CalmPlace.shown_rect(b)]).is_false()
		t.queue_free()
		await Rig.frames(self, 3)
		_ui().close_modal(id)
		await Rig.frames(self, 2)
		assert_str(String(_ui().get_toast_node().get_meta(&"toast_key"))).is_equal("core.ui.toast.story_replay")
		for left: int in range(2):
			_ui().get_toast_node().queue_free()
			await Rig.frames(self, 3)
		assert_int(_ui().get_toast_queue_size()).is_equal(0)


## ④ 화면이 스스로 띄운 겹창(새 블록 카드 · 이야기 고르기 · 스위치 카드 = has_blocking_overlay)도 모달과 같다 — 떠 있던 업적은 거두고, 닫히면 다시
class CardScreen:
	extends Control
	var card: bool = false

	func has_blocking_overlay() -> bool:
		return card


func test_a_card_the_screen_opened_itself_holds_toasts_too() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	var screen := CardScreen.new()
	(_ui()._stack as Array).append({"id": &"card_screen", "node": screen, "modal": false, "ctx": 0})
	_ui().add_child(screen)
	_s().events.achievement_unlocked.emit(STEP_5)
	await Rig.frames(self, 2)
	assert_object(_ui().get_toast_node()).is_not_null()
	screen.card = true
	_ui()._process(1.0)
	assert_object(_ui().get_toast_node()).override_failure_message("the badge toast stayed over the card").is_null()
	_ui()._process(1.0)
	assert_object(_ui().get_toast_node()).is_null()
	screen.card = false
	_ui()._process(1.0)
	assert_str(_toast_text()).is_equal(_toast_line(STEP_5))


## ⑤ 월드맵: 토스트는 위 막대 아래 하늘에 — 카드(새 섬 알림 · 이야기 보기) · 이름표 · 위 단추를 덮지 않는다
func test_world_map_toasts_float_in_the_sky_above_the_card() -> void:
	_rig = Rig.open_rig(self, ["w1"])
	Rig.to_world_map(_s())
	var map: WorldMapScreen = _ui().replace(&"world_map", {}) as WorldMapScreen
	await Rig.frames(self, 4)
	_s().events.toast_requested.emit("core.ui.toast.story_replay", {})
	await Rig.frames(self, 3)
	var t: Control = _ui().get_toast_node()
	var mine := Rect2(t.position, t.size)
	assert_float(mine.end.y).is_less(map.get_enter_button().get_global_rect().position.y - 100.0)
	for n: Node in map.find_children("*", "BaseButton", true, false):
		var b := n as BaseButton
		if b.is_visible_in_tree():
			assert_bool(b.get_global_rect().intersects(mine.grow(-1.0))).override_failure_message("toast %s covers %s %s" % [mine, b.name, b.get_global_rect()]).is_false()
