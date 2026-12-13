extends GdUnitTestSuite
## (P6-CS — 화면 기능 시험, 계획 ID 없음) 보상 화면 🎬 「보여 주기」(CR-ED-6 · UI_UX_SPEC §6.12 — OD-15 c)와 업적 알림의 실제 흐름:
## ① W1 s01 기준 해답 실행 → 성공 → 보상 모달 → 🎬이 몸통 맨 아래 왼쪽에(200×72 이상, 단추 줄 actions 밖 · 주 행동 아님) → 누름 = 모달 닫힘 ·
##   흐름 RESULT → PUZZLE(dismiss_result — 다시 하기와 같은 길) · 퍼즐 화면 is_replaying · 같은 프로그램이 처음 보드에서 다시 움직임 → 끝나도 보상 모달이
##   다시 열리지 않고 코인·XP·시도 수 그대로(평가 없는 길) ② 거절: 이미 다시 보여 주는 중이면(start_replay = false) 🎬은 흐려지고 모달은 그대로
##   ③ 업적 알림: 첫 실행 업적(스테이지 밖 — StageManager → ProgressionService.record_run_started)은 토스트, 같은 평가 보상에 든 배지(보상 카드)는 토스트 없음.
## **실물**: 셸 전부(ShellFixture) · 실제 W1 모듈 · StageManager · 평가 사슬 · StageOutcomeService(reward_granted → achievement_unlocked) ·
##   ExecutionController.replay(ED) · CodingEditorScreen · RewardScreen · UIManager 토스트 큐. **대역**: TestServices 기본(FakeClock · InMemorySaveStorage …).

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const W1: StringName = &"adventure_island"
const S01: StringName = &"adventure_island.s01"

var _p: P4Shell = null
var _toasts: Array[Dictionary] = []        # 본 토스트 {kind, text} — 틀마다 기록


func before_test() -> void:
	_p = P4Shell.new()
	await _p.open(self)
	_p.set_speed(3.0)
	_toasts.clear()


func after_test() -> void:
	_p.set_speed(1.0)
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


## 지금 토스트를 기록(같은 노드는 한 번)
func _note_toast() -> void:
	var t: Control = _p.sh.ui().get_toast_node()
	if t == null:
		return
	var id: int = t.get_instance_id()
	for seen: Dictionary in _toasts:
		if int(seen["id"]) == id:
			return
	_toasts.append({"id": id, "kind": String(t.get_meta(&"toast_kind", &"")), "text": (t.call(&"get_text_label") as Label).text})


func _to_reward() -> RewardScreen:
	_p.services().progression.mark_world_entered(W1)
	_p.mark_stage_guides_seen(S01)
	if not _p.game().open_test_scene(ShellFixture.TEST_SCENE).ok:
		return null
	await _p.idle()
	if not await _p.enter_stage(S01, _p.reference_program(S01)):
		return null
	_p.press_run()
	if not await _p.wait_until(func() -> bool:
			_note_toast()
			return _p.sh.ui().top_screen_id() == &"reward"):
		return null
	await _p.sh.frames(2)
	return _p.sh.ui().get_top_screen() as RewardScreen


## ① 🎬 = 모달 닫고 같은 프로그램을 다시 보여 줌(평가·보상 없음) · ③ 실행 시작 업적 = 토스트, 보상 카드 배지 = 토스트 없음
func test_replay_button_closes_the_reward_and_replays_without_a_second_reward() -> void:
	var grants: Array[RewardGrant] = []
	_p.services().events.reward_granted.connect(func(g: RewardGrant) -> void: grants.append(g))
	var reward: RewardScreen = await _to_reward()
	assert_object(reward).override_failure_message("no reward modal (%s · %s)" % [_p.state_name(), str(_p.sh.ui().get_stack_ids())]).is_not_null()
	assert_object(_p.sh.ui().get_toast_node()).override_failure_message("a toast is over the reward screen").is_null()
	reward.finish_animation()
	var btn: Button = reward.get_replay_button()
	assert_object(btn).override_failure_message("🎬 missing although the puzzle screen is below").is_not_null()
	assert_bool(btn.is_visible_in_tree()).is_true()
	assert_str(btn.text).is_equal("core.ui.reward.replay")
	assert_str(btn.theme_type_variation).is_equal("SecondaryButton")
	assert_bool(btn.size.x >= 200.0 - 0.5 and btn.size.y >= 72.0 - 0.5).override_failure_message("🎬 %s < 200x72" % str(btn.size)).is_true()
	assert_object(reward.find_child("Buttons", true, false).find_child("Replay", true, false)).is_null()   # 단추 줄 밖(보조)
	assert_str(String(reward.get_shown()["replay"])).is_equal("shown")
	# ③ 업적: 보상 카드 배지(같은 평가)는 토스트가 없었다 · 실행 시작 업적(있으면)은 토스트였다
	assert_int(grants.size()).is_equal(1)
	var badge_texts: Array = []
	for aid: String in grants[0].achievements:
		badge_texts.append(tr("core.ui.toast.achievement").format({"name": tr(_p.services().progression.get_achievement(StringName(aid)).name_key)}))
	assert_array(badge_texts).override_failure_message("first clear gave no badge card — nothing to check").is_not_empty()
	for seen: Dictionary in _toasts:
		assert_array(badge_texts).override_failure_message("reward-card badge also toasted: %s" % seen["text"]).not_contains([seen["text"]])
	var view: ProgressView = _p.services().save.get_progress_view()
	assert_bool(view.has_achievement(&"core.ach_first_run")).is_true()                    # 첫 실행 업적 = 실행 시작에(스테이지 밖 — 보상 카드 아님)
	assert_bool(grants[0].achievements.has("core.ach_first_run")).is_false()
	var first_run: String = tr("core.ui.toast.achievement").format({"name": tr("core.ach.first_run.name")})
	assert_bool(_toasts.any(func(t: Dictionary) -> bool: return String(t["text"]) == first_run and String(t["kind"]) == "achievement")) \
			.override_failure_message("run-start badge was not toasted: %s" % str(_toasts)).is_true()
	# ① 누름
	var coins: int = view.get_coins()
	var xp: int = view.get_xp_total()
	var attempts: int = view.get_stage_attempts(S01)
	var editor: CodingEditorScreen = _p.screen
	btn.pressed.emit()
	await _p.sh.frames(2)
	assert_str(String(reward.get_shown()["replay"]) if is_instance_valid(reward) else "started").is_equal("started")
	assert_bool(_p.sh.ui().get_stack_ids().has("reward")).override_failure_message("reward modal still open").is_false()
	assert_int(_p.flow()).is_equal(GameState.Flow.PUZZLE)
	assert_bool(editor.is_replaying()).is_true()
	var finished: Array[RunReport] = []
	editor.replay_finished.connect(func(r: RunReport) -> void: finished.append(r))
	assert_bool(await _p.wait_until(func() -> bool: return not finished.is_empty())).override_failure_message(
			"replay never finished (%s)" % _p.state_name()).is_true()
	await _p.sh.frames(10)
	assert_str(String(finished[0].started_by)).is_equal(String(ExecutionController.REPLAY))
	assert_bool(_p.sh.ui().get_stack_ids().has("reward")).override_failure_message("replay reopened the reward screen").is_false()
	assert_int(grants.size()).is_equal(1)
	view = _p.services().save.get_progress_view()
	assert_int(view.get_coins()).is_equal(coins)
	assert_int(view.get_xp_total()).is_equal(xp)
	assert_int(view.get_stage_attempts(S01)).is_equal(attempts)
	assert_int(_p.flow()).is_equal(GameState.Flow.PUZZLE)


## ② 거절: 퍼즐 화면이 이미 다시 보여 주는 중이면 start_replay = false → 🎬 흐림 · 모달 그대로(흐름 RESULT 그대로)
func test_replay_refused_keeps_the_reward_and_dims_the_button() -> void:
	var reward: RewardScreen = await _to_reward()
	assert_object(reward).is_not_null()
	reward.finish_animation()
	var editor: CodingEditorScreen = _p.screen
	assert_bool(editor.start_replay()).is_true()                                        # 먼저 다시 보여 주기 시작(실행 중 → 다음 요청은 거절)
	await _p.sh.frames(2)
	reward.get_replay_button().pressed.emit()
	await _p.sh.frames(2)
	assert_bool(reward.get_replay_button().disabled).is_true()
	assert_str(String(reward.get_shown()["replay"])).is_equal("rejected")
	assert_str(String(_p.sh.ui().top_screen_id())).is_equal("reward")
	assert_int(_p.flow()).is_equal(GameState.Flow.RESULT)
