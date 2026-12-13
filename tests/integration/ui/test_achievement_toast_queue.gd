extends GdUnitTestSuite
## (P6-CS — 화면 기능 시험, 계획 ID 없음) **업적 알림 대기열**(UI_UX_SPEC §6.14 · WF-14 §2 — 🏅 배지 아이콘 + "새 배지! {이름}", 같은 토스트 큐 · 동시 1개):
## ① 스테이지 밖 업적(events.achievement_unlocked만) = 토스트(글 = 그 업적 이름을 넣은 문장 · 아이콘 = 그 업적 아이콘 파일) ② 같은 평가의 보상(events.reward_granted
##   — StageOutcomeService가 먼저 보냄)에 든 배지 = 보상 화면 카드가 보이므로 토스트 건너뜀(§6.12 — 한 번만, 다음 알림은 토스트) ③ 보상 모달이 떠 있는 동안
##   업적 토스트는 기다리고(떠 있던 것도 거둬 맨 앞으로 — 보상 화면 배지와 겹치지 않게) 다른 토스트는 그대로, 모달이 닫히면 차례로.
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
