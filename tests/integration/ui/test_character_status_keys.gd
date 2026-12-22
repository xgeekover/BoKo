extends GdUnitTestSuite
## (P6-CS — 화면 기능 시험, 계획 ID 없음) 보코 상태의 **키보드 길**과 **모달에서 Backspace ≠ 뒤로(Q-PB-13)** — 실제 셸의 InputManager(ui_back = Esc ·
## Backspace, ADR-0026)를 지나는 진짜 키(Viewport.push_input):
## ① 월드맵 👕 → 첫 초점 = 꾸미기 탭 → Tab만으로 밀짚 모자 타일 → Enter = 구매 확인(초점 그만두기) → Backspace = 아무 일 없음(상자 그대로 · 화면 그대로) →
##   Esc = 상자만 닫힘(초점이 타일로) → Enter → →(사기) → Enter = 삼(코인 시작 − 80 · 장착) → Esc = 월드맵으로(코인 칩도 그 값으로 다시 읽음).
##   (P6-I0 — CR-PR-3) 시작 코인 = 견본 300 + 부팅 때(불러온 직후) 새로 풀린 업적의 보상 코인 합(카탈로그 값 — IT-SL-13과 같은 셈)
## ② 모달(확인 상자 confirm)에서 Backspace = 닫히지 않음 · Esc = 닫힘 / 모달이 아닌 push 화면(보코 상태)에서는 Backspace도 뒤로(그대로).
## ③ (P7-R — BUG-0058) 보상 화면(실제 스테이지 성공 뒤 GameManager RESULT가 연 모달 &"reward")에서 Backspace = 아무 일 없음 · Esc = 보상만 닫고 퍼즐로.
## **실물**: 셸 전부(ShellFixture — main.tscn + App.boot · SceneManager · UIManager · InputManager · 테마) · 실제 W1 모듈 · ProgressionService · 화면.
## **대역**: TestServices 기본(FakeClock · FakePlatform · InMemorySaveStorage · MemoryLogSink). 저장 = 견본 tests/fixtures/saves/v1/p6_old_level_reward_items.json
##   (부팅 전에 PRIMARY로 — 코인 300 · XP 760 · W1 s01~s10 · 장식 깃발·등불 — P6-T 견본).

const P4Shell = preload("res://tests/support/p4_shell.gd")
const SAVE: String = "res://tests/fixtures/saves/v1/p6_old_level_reward_items.json"
const STRAW: StringName = &"core.cos_hat_straw"
const TAB_LIMIT: int = 40

var _p: P4Shell = null


func after_test() -> void:
	if _p != null:
		await _p.close()
		assert_array(_p.sh.mem_log.unconsumed_errors()).override_failure_message(str(_p.sh.mem_log.unconsumed_errors())).is_empty()
	_p = null


func _open() -> void:
	_p = P4Shell.new()
	await _p.open(self, {}, [P4Shell.W1_ROOT], FileAccess.get_file_as_string(SAVE))


func _key(code: Key) -> void:
	for down: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = down
		get_viewport().push_input(ev)
		await get_tree().process_frame
	await get_tree().process_frame


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


func _top_id() -> String:
	var ids: PackedStringArray = _p.sh.ui().get_stack_ids()
	return ids[-1] if not ids.is_empty() else ""


## 부팅 때 새로 풀린 업적(견본 achievements = {})의 보상 코인 합(카탈로그)
static func _load_bonus(s: AppServices) -> int:
	var sum: int = 0
	var before: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(SAVE)) as Dictionary).get("achievements", {}) as Dictionary
	for k: Variant in s.save.get_data().achievements.keys():
		var def: AchievementDefinition = s.progression.get_achievement(StringName(str(k)))
		if not before.has(k) and def != null:
			sum += int(def.reward.get("coins", 0))
	return sum


## ① Tab · Enter · Backspace · Esc만으로 사기 — 상자 안 Backspace는 아무 일 없음, Esc는 상자만, 다시 Esc는 화면을 닫음
func test_keyboard_path_buys_and_backspace_never_closes_the_box() -> void:
	await _open()
	var start: int = _p.services().save.get_data().coins
	assert_int(start).is_equal(300 + _load_bonus(_p.services()))
	assert_bool(await _p.to_world_map()).is_true()
	var map: WorldMapScreen = _p.sh.ui().get_top_screen() as WorldMapScreen
	assert_object(map).override_failure_message("not on the world map: %s" % str(_p.sh.ui().get_stack_ids())).is_not_null()
	map.get_character_button().grab_focus()
	await _key(KEY_ENTER)
	await _p.idle()
	var cs := _p.sh.ui().get_top_screen() as CharacterStatusScreen
	assert_object(cs).override_failure_message("Enter on 👕 did not open character_status: %s" % _top_id()).is_not_null()
	assert_object(_focus()).is_same(cs.get_tab_button(&"wardrobe"))
	var steps: int = 0
	while _focus() != cs.get_tile(STRAW) and steps < TAB_LIMIT:
		await _key(KEY_TAB)
		steps += 1
	assert_object(_focus()).override_failure_message("Tab never reached the straw hat tile (at %s)" % (str(_focus().name) if _focus() else "<none>")) \
			.is_same(cs.get_tile(STRAW))
	await _key(KEY_ENTER)
	assert_bool(cs.is_confirm_open()).is_true()
	assert_object(_focus()).is_same(cs.get_confirm_cancel_button())                     # 기본 초점 = 안전한 쪽
	# Tab이 상자 밖(아래 화면)으로 새지 않는다
	for i: int in range(4):
		await _key(KEY_TAB)
		assert_bool(_focus() == cs.get_confirm_cancel_button() or _focus() == cs.get_confirm_buy_button()) \
				.override_failure_message("focus left the buy box: %s" % (str(_focus().name) if _focus() else "<none>")).is_true()
	cs.get_confirm_cancel_button().grab_focus()
	await _key(KEY_BACKSPACE)
	assert_bool(cs.is_confirm_open()).override_failure_message("Backspace closed the buy box (Q-PB-13)").is_true()
	assert_str(_top_id()).is_equal("character_status")
	await _key(KEY_ESCAPE)
	assert_bool(cs.is_confirm_open()).is_false()
	assert_str(_top_id()).is_equal("character_status")
	assert_object(_focus()).is_same(cs.get_tile(STRAW))
	await _key(KEY_ENTER)
	assert_bool(cs.is_confirm_open()).is_true()
	await _key(KEY_RIGHT)
	assert_object(_focus()).is_same(cs.get_confirm_buy_button())
	await _key(KEY_ENTER)
	cs.finish_animation()
	var d: SaveData = _p.services().save.get_data()
	assert_int(d.coins).is_equal(start - 80)
	assert_str(String(d.equipped["hat"])).is_equal(String(STRAW))
	assert_object(_focus()).is_same(cs.get_tile(STRAW))
	await _key(KEY_ESCAPE)
	await _p.idle()
	assert_str(_top_id()).is_equal("world_map")
	assert_str((map.find_child("TopBar", true, false).find_child("Coins", true, false).find_children("*", "Label", true, false)[0] as Label).text) \
			.is_equal(str(start - 80))


## ② 모달(confirm)에서 Backspace = 그대로, Esc = 닫힘 · 모달이 아닌 push 화면에서는 Backspace = 뒤로
func test_backspace_is_not_back_on_a_modal_but_still_back_on_a_screen() -> void:
	await _open()
	assert_bool(await _p.to_world_map()).is_true()
	var ui: UIManager = _p.sh.ui()
	ui.open_modal(&"confirm", {"title_key": "core.dialog.quit.title", "body_key": "core.dialog.quit.body",
			"confirm_key": "core.dialog.quit.confirm", "cancel_key": "core.dialog.quit.cancel"})
	await _p.idle()
	assert_str(_top_id()).is_equal("confirm")
	await _key(KEY_BACKSPACE)
	await _p.idle()
	assert_str(_top_id()).override_failure_message("Backspace closed a modal (Q-PB-13)").is_equal("confirm")
	assert_bool(ui.is_backspace_back()).is_false()                                    # 그 프레임만의 표식
	await _key(KEY_ESCAPE)
	await _p.idle()
	assert_str(_top_id()).is_equal("world_map")
	ui.push(&"character_status", {"tab": &"record"})
	await _p.idle()
	assert_str(_top_id()).is_equal("character_status")
	await _key(KEY_BACKSPACE)
	await _p.idle()
	assert_str(_top_id()).override_failure_message("Backspace must still go back on a pushed screen").is_equal("world_map")


## @test-id BUG-0058
## (P7-R — INDEX BUG-0058 줄 · 근거 PHASE5_REPORT 4.5절 · PHASE6_NOTES_CS N-CS-09) **보상 화면에서 Backspace는 Esc처럼 닫지 않는다**: 새 저장에서
## 월드맵 → 실제 W1 s01(★3 기준 해답) 실행 → 평가 사슬 → GameManager RESULT가 연 보상 모달(&"reward") → 진짜 Backspace(Viewport.push_input →
## InputManager ui_back) → 맨 위 reward 그대로 · Flow RESULT · 그 성공의 보상 기록(get_last_grant) 그대로. 짝(같은 길이 살아 있음 — 뒤로가 다 막힌 것이
## 아님): 진짜 Esc = 보상만 닫고 퍼즐로(RewardScreen.handle_back → dismiss_result T9, RESULT → PUZZLE).
## 변이(메모 PHASE7_NOTES_R 5절): UIManager 모달 Backspace 규칙(_on_action의 버림 줄)을 지우면 Backspace가 보상을 닫아 첫 단언에서 실패한다
func test_backspace_does_not_close_the_reward_modal() -> void:
	_p = P4Shell.new()
	await _p.open(self)                                                                 # 새 저장(첫 실행을 마친 저장) — s01 = 첫 성공
	var s01: StringName = P4Shell.W1_S01
	_p.mark_stage_guides_seen(s01)                                                      # 새 블록 카드 · 튜토리얼이 보상보다 위에 오지 않게
	assert_bool(await _p.to_world_map()).is_true()
	assert_bool(await _p.enter_stage(s01, _p.reference_program(s01))).override_failure_message(str(_p.transitions)).is_true()
	_p.set_speed(3.0)
	_p.press_run()
	assert_bool(await _p.wait_until(func() -> bool: return _p.sh.ui().top_screen_id() == &"reward")).override_failure_message(
			"no reward after the ★3 run (top %s, flow %s, controller %s)" % [_top_id(), GameState.flow_name(_p.flow()), _p.state_name()]).is_true()
	assert_bool(UIManager.MODALS.has(&"reward")).is_true()                             # 보상 화면 = 모달(규칙이 거는 자리)
	var reward := _p.sh.ui().get_top_screen() as RewardScreen
	assert_object(reward).is_not_null()
	reward.finish_animation()
	await _p.idle()
	var grant: RewardGrant = _p.game().get_last_grant()
	assert_object(grant).is_not_null()
	await _key(KEY_BACKSPACE)
	await _p.idle()
	assert_str(_top_id()).override_failure_message("Backspace closed the reward like Esc (BUG-0058)").is_equal("reward")
	assert_int(_p.flow()).override_failure_message("flow left RESULT: %s" % GameState.flow_name(_p.flow())).is_equal(GameState.Flow.RESULT)
	assert_object(_p.game().get_last_grant()).is_same(grant)
	assert_object(_p.sh.ui().get_top_screen()).is_same(reward)
	await _p.wait_until(func() -> bool: return reward.opened_for_sec() >= RewardScreen.SKIP_AFTER_SEC + 0.05)     # (BUG-0127) 열리자마자의 Esc는 먹는다
	await _key(KEY_ESCAPE)
	await _p.idle()
	assert_str(_top_id()).override_failure_message("Esc must still close the reward").is_equal("coding_editor")
	assert_int(_p.flow()).is_equal(GameState.Flow.PUZZLE)


func _focus_name() -> String:
	return str(_focus().name) if _focus() != null else "<none>"


## Tab만으로 target까지(못 닿으면 실패)
func _tab_to(target: Control, what: String) -> void:
	var steps: int = 0
	while _focus() != target and steps < TAB_LIMIT:
		await _key(KEY_TAB)
		steps += 1
	assert_object(_focus()).override_failure_message("Tab never reached %s (at %s)" % [what, _focus_name()]).is_same(target)


## @test-id BUG-0072
## (P6-F1) 꾸미기 탭 키보드 길에서 다시 그린 뒤에도 초점이 같은 자리에: 칸 단추(Slot_accessory) Enter → 새 칸 단추 · 가진 장식(깃발) Enter = 입기 →
## 새 깃발 타일 · 「벗기」 Enter → 새 「벗기」 타일. 그 뒤 Tab이 이어서 움직인다(초점 주인 있음).
## 변이: 다시 그린 뒤 초점 돌려주기 끔 → 칸 단추 Enter 뒤 초점 <none>(p6_full_kbd kf_slot_focus ④와 같은 꼴)
func test_wardrobe_keeps_the_keyboard_focus_after_a_redraw() -> void:
	await _open()
	assert_bool(await _p.to_world_map()).is_true()
	var map: WorldMapScreen = _p.sh.ui().get_top_screen() as WorldMapScreen
	map.get_character_button().grab_focus()
	await _key(KEY_ENTER)
	await _p.idle()
	var cs := _p.sh.ui().get_top_screen() as CharacterStatusScreen
	assert_object(cs).is_not_null()
	assert_object(_focus()).is_same(cs.get_tab_button(&"wardrobe"))
	# ① 칸 단추
	var old_slot: Button = cs.get_slot_button(&"accessory")
	await _tab_to(old_slot, "Slot_accessory")
	await _key(KEY_ENTER)
	assert_str(String(cs.get_slot())).is_equal("accessory")
	assert_object(_focus()).override_failure_message("focus after Slot_accessory Enter: %s" % _focus_name()).is_same(cs.get_slot_button(&"accessory"))
	assert_object(cs.get_slot_button(&"accessory")).is_not_same(old_slot)          # 정말 다시 만든 단추
	# ② 가진 장식 입기
	var flag: StringName = &"core.cos_acc_flag"
	await _tab_to(cs.get_tile(flag), "flag tile")
	await _key(KEY_ENTER)
	assert_str(String(_p.services().save.get_data().equipped.get("accessory", ""))).is_equal(String(flag))
	assert_object(_focus()).override_failure_message("focus after equipping: %s" % _focus_name()).is_same(cs.get_tile(flag))
	# ③ 벗기
	var take_off: Button = cs.get_tile(CharacterStatusScreen.TAKE_OFF)
	assert_object(take_off).is_not_null()
	take_off.grab_focus()
	await _key(KEY_ENTER)
	assert_object(_p.services().save.get_data().equipped.get("accessory", null)).is_null()
	assert_object(_focus()).override_failure_message("focus after take off: %s" % _focus_name()).is_same(cs.get_tile(CharacterStatusScreen.TAKE_OFF))
	await _key(KEY_TAB)
	assert_object(_focus()).override_failure_message("Tab after take off went nowhere").is_not_null()
