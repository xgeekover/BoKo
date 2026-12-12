extends GdUnitTestSuite
## (P5-E1 — 흐름 시험, 계획 ID 없음) **월드 완료 흐름 · 끝 화면 · 다시 보기**(UI_UX_SPEC §2.4 "월드 완료 흐름 · 엔딩" · §2.1 #21 · §6.12 · WF-03 ·
## ARCHITECTURE GM-8·T6c): 실제 셸 + 시험 견본 월드(실제 W1 world.json completion만 바꿈 — s01 한 판 = 월드 완료) 실제 s01 ★3 실행 → 보상 화면 →
## **실제 입력**(Viewport.push_input 마우스·키)으로 단추를 누르고 **그려진 값 · 실제 목적지 · 키보드 길**을 본다:
##   ① 보상 화면 한 줄 "섬에 이야기가 기다려!"(그려진 글) · 「다음으로」 = 다음 스테이지가 아니라 그 섬 허브 → 완료 컷신(실제 훅, trigger world_complete) →
##     ⏭ 클릭 → 월드맵(실제 화면)
##   ② 훅 없음 = 대체 카드(그려진 자막 키 차례 · 클릭 넘기기) → finale = 끝 화면 `ending`(그려진 제목·별·섬 수) → 0.5 s 지킴이 → Enter = 월드맵
##   ③ 「다시 하기」 = 미룸 → 일시정지 「섬으로」(실제 클릭) = 흐름 이어짐
##   ④ 메인 메뉴 = 버림 → 월드맵 🎬 고르기 칸(처음 이야기 · 끝 이야기 — ↑↓·Esc·Enter 키보드 길) → 마지막 이야기 다시 보기(허브에 머묾)
##   ⑤ completion.cutscene·finale 선언이 없는 월드(W1과 같은 꼴) = 지금 흐름 그대로(한 줄 없음 · 섬으로 = 허브 · 컷신 없음)
## **실물**: 셸 전부(App.boot·SceneManager PUZZLE·HUB·WORLD_MAP·UIManager·InputManager)·W1 허브 씬·자산·오프닝 훅(디스크)·StageManager·평가 사슬·
##   RewardCalculator·GameManager·CodingEditorScreen·RewardScreen·탐험 HUD·WorldHubController·HookHost·CutsceneOverlay·EndingScreen·WorldMapScreen.
## **대역**: TestServices(InMemory 저장·FakeClock 등) · 모듈 출처 = 메모리(뿌리 res://modules — world.json completion·manifest 훅 선언·로캘 카드 키만 다름).

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Story := preload("res://tests/integration/ui/world_complete_support.gd")
const W1: StringName = &"adventure_island"
const S01: StringName = &"adventure_island.s01"
const OUTSIDE := Vector2(24.0, 24.0)

var _p: P4Shell = null
var _sh: ShellFixture = null          # (P5-I2 RB-04) 실제 4월드 셸 — 끝 화면 섬 수 시험만


func after_test() -> void:
	if _sh != null:
		var errs_sh: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
		await _sh.close()
		_sh = null
		assert_array(errs_sh).override_failure_message(str(errs_sh)).is_empty()
	if _p == null:
		return
	_p.set_speed(1.0)
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.sh.close()
	_p = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


# ------------------------------------------------------------------ 도우미

func _open(opts: Dictionary) -> void:
	_p = P4Shell.new()
	await _p.open(self, {"module_sources": [Story.source(opts)]})
	_p.set_speed(3.0)
	assert_bool(_p.services().worlds.has_world(W1)).is_true()


## 이 섬에 들어온 · s01 안내를 본 아이 → 시험 씬 → T7 s01(★3 기준 해답) → 실행 단추 실제 클릭 → 성공 → 보상 모달(연출 끝까지)
func _to_reward() -> RewardScreen:
	_p.services().progression.mark_world_entered(W1)
	_p.mark_stage_guides_seen(S01)
	if not _p.game().open_test_scene(ShellFixture.TEST_SCENE).ok:
		return null
	await _p.idle()
	if not await _p.enter_stage(S01, _p.reference_program(S01)):
		return null
	await _click(_p.screen.control_bar.run_button)
	if not await _p.wait_state(ExecutionController.State.SUCCEEDED):
		return null
	if not await _p.wait_until(func() -> bool: return _p.sh.ui().top_screen_id() == &"reward"):
		return null
	var reward: RewardScreen = _p.sh.ui().get_top_screen() as RewardScreen
	await _p.wait_until(func() -> bool: return reward.opened_for_sec() >= RewardScreen.SKIP_AFTER_SEC + 0.05)
	if reward.is_animating():
		await _click_at(OUTSIDE)
	await _p.wait_until(func() -> bool: return not reward.is_animating())
	return reward


func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		get_viewport().push_input(ev, true)
		await _p.sh.frames(1)
	await _p.sh.frames(2)


func _click(c: Control) -> void:
	await _click_at(c.get_global_rect().get_center())


func _click_at(at: Vector2) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
		await _p.sh.frames(1)
	await _p.sh.frames(3)


func _button(reward: RewardScreen, node_name: String) -> Button:
	return reward.find_child("Buttons", true, false).find_child(node_name, false, false) as Button


func _top() -> StringName:
	return _p.sh.ui().top_screen_id()


func _cutscene() -> CutsceneOverlay:
	return _p.sh.ui().get_top_screen() as CutsceneOverlay if _top() == &"cutscene" else null


func _wait_top(id: StringName) -> bool:
	return await _p.wait_until(func() -> bool: return _top() == id and not _p.sh.scenes().is_transitioning())


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


func _completed_view() -> bool:
	return _p.services().save.get_progress_view().is_world_completed(W1)


# ------------------------------------------------------------------ ① 실제 훅 · 다음으로 · ⏭ · 월드맵

## 보상 화면 그려진 한 줄(WorldStory — 글 = 번역된 문장) · 단추 셋 그대로(주 행동 = 다음으로) → 「다음으로」 실제 클릭 = 퍼즐 s02가 아니라 W1 허브 →
## 완료 컷신(맨 위 cutscene — 실제 훅 opening, trigger world_complete) → ⏭ 실제 클릭 → 토스트(다시 보기 안내) → 월드맵 화면
func test_next_goes_to_the_hub_story_then_skip_lands_on_the_world_map() -> void:
	await _open({"cutscene": "opening"})
	var reward: RewardScreen = await _to_reward()
	assert_object(reward).override_failure_message("reward did not open (flow %s)" % GameState.flow_name(_p.flow())).is_not_null()
	assert_bool(_completed_view()).is_true()                                          # 확정·저장은 이미(ENDING 진입 — ST-1)
	assert_str(String(_p.game().get_pending_world_complete())).is_equal(String(W1))
	var line: Control = reward.find_child("WorldStory", true, false) as Control
	assert_object(line).override_failure_message("the story line is not drawn").is_not_null()
	assert_bool(line.is_visible_in_tree()).is_true()
	var text: LocText = line.find_child("Text", false, false) as LocText
	assert_str(text.text).is_equal(tr("core.ui.banner.reward_world_story"))
	assert_str(text.text).is_equal("섬에 이야기가 기다려!")
	assert_array(reward.get_shown()["actions"] as Array).is_equal(["retry", "to_island", "next"])   # 단추 수·주 행동 그대로
	await _click(_button(reward, "Next"))
	await _p.idle()
	assert_int(_p.flow()).override_failure_message("next went to %s" % GameState.flow_name(_p.flow())).is_equal(GameState.Flow.HUB)
	assert_object(_p.session()).is_null()
	assert_str(String(_p.hub().get_world_id())).is_equal(String(W1))
	assert_bool(await _wait_top(&"cutscene")).override_failure_message("no cutscene on top (%s)" % _top()).is_true()
	var view: CutsceneOverlay = _cutscene()
	assert_str(String(view.get_script_id())).is_equal("opening")
	assert_str(String(view.get_context().trigger)).is_equal("world_complete")
	assert_bool(_p.hub().get_hook_host().is_cutscene_fallback()).is_false()
	await _click(view.get_skip_button())
	assert_bool(_p.sh.ui().get_toast_keys().has("core.ui.toast.story_replay")).is_true()
	await _p.idle()
	assert_bool(await _wait_top(&"world_map")).override_failure_message("after skip: top %s, flow %s" % [_top(),
			GameState.flow_name(_p.flow())]).is_true()
	assert_int(_p.flow()).is_equal(GameState.Flow.WORLD_MAP)
	assert_str(String(_p.game().get_pending_world_complete())).is_equal("")


# ------------------------------------------------------------------ ② 대체 카드 · 끝 화면 · 키보드

## 「섬으로」 실제 클릭 → 허브 → 대체 카드(그려진 카드·자막 키 1 → 클릭 넘기기 → 2) → 끝 화면(맨 위 ending — 그려진 제목·한 줄·별 3·섬 1 / 1) →
## 열리자마자 Enter = 아무것도 안 함(0.5 s 지킴이) → 그 뒤 Enter = 월드맵
func test_fallback_cards_then_the_ending_screen_then_enter_to_the_world_map() -> void:
	await _open({"cutscene": Story.CARD_SCRIPT, "finale": true})
	var reward: RewardScreen = await _to_reward()
	assert_object(reward).is_not_null()
	await _click(_button(reward, "ToIsland"))
	await _p.idle()
	assert_int(_p.flow()).is_equal(GameState.Flow.HUB)
	assert_bool(await _wait_top(&"cutscene")).is_true()
	var view: CutsceneOverlay = _cutscene()
	assert_bool(view.is_card_visible()).override_failure_message("fallback card not drawn").is_true()
	assert_str(view.get_line_key()).is_equal(Story.card_key(1))
	assert_int(_p.sh.mem_log.consume(BokoLog.Level.ERROR, &"module", &"HOOK_LOAD_FAILED")).is_equal(1)
	var center: Vector2 = get_viewport().get_visible_rect().get_center()
	await _click_at(center)                                       # 남은 글자 다 보이기
	await _click_at(center)                                       # 다음 카드
	assert_str(view.get_line_key()).is_equal(Story.card_key(2))
	await _click_at(center)
	await _click_at(center)                                       # 마지막 카드 다음 = 끝
	assert_bool(await _wait_top(&"ending")).override_failure_message("ending not on top (%s)" % _top()).is_true()
	var ending: EndingScreen = _p.sh.ui().get_top_screen() as EndingScreen
	assert_object(ending).is_not_null()
	var title: Label = ending.find_child("Title", true, false) as Label
	assert_str(tr(title.text)).is_equal("모험을 끝냈어!")
	assert_str(tr((ending.find_child("Line", true, false) as Label).text)).is_equal("새 섬이 나타나면 또 만나!")   # (P5-I2) Core 0.2.2 RB-09 문장
	var stars: LocText = ending.find_child("Stars", true, false).find_child("Value", false, false) as LocText
	var worlds: LocText = ending.find_child("Worlds", true, false).find_child("Value", false, false) as LocText
	assert_str(stars.text).is_equal("모은 별 3개")                       # s01 ★3 = 진행 전체 별 합
	assert_str(worlds.text).is_equal("끝낸 섬 1 / 1")                    # 등록된 섬 1(이 시험 셸)
	assert_dict(EndingScreen.totals(_p.services())).is_equal({"stars": 3, "worlds_done": 1, "worlds_total": 1})
	assert_object(_focus()).is_same(ending.get_map_button())
	assert_float(ending.opened_for_sec()).override_failure_message("the test came too late to see the guard").is_less(EndingScreen.SKIP_AFTER_SEC)
	await _key(KEY_ENTER)
	assert_str(String(_top())).override_failure_message("an early Enter acted").is_equal("ending")
	assert_int(_p.flow()).is_equal(GameState.Flow.HUB)
	await _p.wait_until(func() -> bool: return ending.accepts_input())
	await _key(KEY_ENTER)
	await _p.idle()
	assert_bool(await _wait_top(&"world_map")).override_failure_message("after Enter: top %s" % _top()).is_true()
	assert_int(_p.flow()).is_equal(GameState.Flow.WORLD_MAP)


## (P5-I2 RB-04) 끝 화면 "끝낸 섬 n / m" — 등록 섬 일부만 완료한 저장(실제 4월드 중 1번·3번 완료 = 2 / 4)에서 **그린** 글 · 셈.
## 전에는 빠른 시험이 등록 1개(1 / 1) 또는 모두 완료(4 / 4)만 봐서 "완료 안 한 섬도 셈"(E2 → 4 / 4)·"분모 = 분자"(E3 → 2 / 2) 변이가 지나갔다
## (SCN-07 10분 시나리오만 잡음). 기대 = 데이터에서 셈(등록 목록 · 이 시험이 완료 표시한 월드).
func test_ending_counts_only_completed_islands_over_all_registered() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	var worlds: Array[RegisteredWorld] = _sh.services.worlds.list_worlds()
	assert_int(worlds.size()).override_failure_message("needs ≥ 3 registered worlds").is_greater_equal(3)
	var data: SaveData = _sh.services.save.get_data()
	var done: Array[String] = [String(worlds[0].module_id), String(worlds[2].module_id)]   # 앞에서부터가 아닌 둘(차례 셈이 아님)
	var stars: int = 0
	for wid: String in done:
		for st: StageDefinition in _sh.services.worlds.list_stages(StringName(wid)):
			data.stages[String(st.stage_id)] = {"completed": true, "best_stars": 2, "attempts": 1}
			stars += 2
		data.worlds[wid] = {"completed": true}
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", true)
	var ending: EndingScreen = _sh.ui().open_modal(&"ending", {"world_id": StringName(done[1])}) as EndingScreen
	assert_object(ending).is_not_null()
	await _sh.frames(4)
	assert_dict(EndingScreen.totals(_sh.services)).is_equal({"stars": stars, "worlds_done": 2, "worlds_total": worlds.size()})
	var worlds_text: LocText = ending.find_child("Worlds", true, false).find_child("Value", false, false) as LocText
	assert_str(worlds_text.text).is_equal("끝낸 섬 2 / %d" % worlds.size())
	var stars_text: LocText = ending.find_child("Stars", true, false).find_child("Value", false, false) as LocText
	assert_str(stars_text.text).is_equal("모은 별 %d개" % stars)
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	_sh.ui().close_modal(&"ending")


## 끝 화면 Esc(지킴이 뒤) = 월드맵 · 바탕 클릭도 같은 길(지킴이 안에서는 아무것도 안 함)
func test_ending_escape_and_click_after_the_guard_go_to_the_world_map() -> void:
	await _open({"finale": true})                                  # 컷신 선언 없음 — 허브 도착 뒤 바로 끝 화면
	var reward: RewardScreen = await _to_reward()
	await _click(_button(reward, "ToIsland"))
	await _p.idle()
	assert_bool(await _wait_top(&"ending")).override_failure_message("ending not on top (%s)" % _top()).is_true()
	var ending: EndingScreen = _p.sh.ui().get_top_screen() as EndingScreen
	await _click_at(OUTSIDE)
	await _key(KEY_ESCAPE)
	assert_str(String(_top())).override_failure_message("input inside the guard acted").is_equal("ending")
	await _p.wait_until(func() -> bool: return ending.accepts_input())
	await _key(KEY_ESCAPE)
	await _p.idle()
	assert_bool(await _wait_top(&"world_map")).override_failure_message("after Esc: top %s" % _top()).is_true()


# ------------------------------------------------------------------ ③ 다시 하기 = 미룸

## 「↺ 다시 하기」 실제 클릭 = 퍼즐(대기 값 그대로) → Esc 일시정지 → 「섬으로」 실제 클릭 = 그 섬 허브 + 완료 컷신(흐름이 이어진다)
func test_retry_defers_and_pause_to_island_continues_the_flow() -> void:
	await _open({"cutscene": "opening"})
	var reward: RewardScreen = await _to_reward()
	await _click(_button(reward, "Retry"))
	assert_int(_p.flow()).is_equal(GameState.Flow.PUZZLE)
	assert_str(String(_top())).is_equal("coding_editor")
	assert_str(String(_p.game().get_pending_world_complete())).is_equal(String(W1))
	var pause: Control = await _p.open_pause()
	assert_object(pause).is_not_null()
	await _click(pause.find_child("ToHub", true, false) as Button)
	await _p.idle()
	assert_int(_p.flow()).is_equal(GameState.Flow.HUB)
	assert_bool(await _wait_top(&"cutscene")).override_failure_message("the deferred flow did not continue (%s)" % _top()).is_true()
	assert_str(String(_cutscene().get_context().trigger)).is_equal("world_complete")
	await _key(KEY_ESCAPE)                                         # Esc = 건너뛰기
	await _p.idle()
	assert_bool(await _wait_top(&"world_map")).is_true()


# ------------------------------------------------------------------ ④ 메인 메뉴 = 버림 · 🎬 고르기 칸

## 보상에서 메인 메뉴(T11 MAIN_MENU — 일시정지 「메인 메뉴」와 같은 요청) = 흐름 버림 → 월드맵(T5) → 🎬 실제 클릭 = 고르기 칸(처음 이야기·끝 이야기 —
## 그려진 단추 · 초점) → ↓·↑ = 칸 안에서만 · Esc = 칸만 닫힘(초점 🎬로) → 다시 열고 ↓ Enter = 마지막 이야기 다시 보기(허브 · trigger world_complete) →
## 건너뛰어도 허브에 머문다(끝 화면·월드맵 없음)
func test_main_menu_discards_then_the_world_map_story_picker_replays_the_last_story() -> void:
	await _open({"cutscene": "opening", "finale": true})
	var reward: RewardScreen = await _to_reward()
	assert_object(reward).is_not_null()
	assert_bool(_p.game().leave_stage(Route.Kind.MAIN_MENU).ok).is_true()
	await _p.idle()
	assert_int(_p.flow()).is_equal(GameState.Flow.MAIN_MENU)
	assert_str(String(_p.game().get_pending_world_complete())).is_equal("")
	assert_bool(await _p.to_world_map()).is_true()
	var map: WorldMapScreen = _p.sh.ui().get_top_screen() as WorldMapScreen
	assert_object(map).is_not_null()
	assert_str(String(map.get_selected())).is_equal(String(W1))
	var replay: Button = map.get_replay_button()
	assert_bool(replay.is_visible_in_tree()).is_true()
	await _click(replay)
	assert_bool(map.is_story_picker_open()).is_true()
	var intro: Button = map.get_story_choice(&"intro")
	var last: Button = map.get_story_choice(&"complete")
	assert_bool(intro.is_visible_in_tree() and last.is_visible_in_tree()).is_true()
	assert_str(tr(intro.text)).is_equal("처음 이야기")
	assert_str(tr(last.text)).is_equal("끝 이야기")
	assert_bool(map.get_story_panel().get_global_rect().end.y <= replay.get_global_rect().position.y).override_failure_message(
			"picker is not above the button").is_true()
	assert_object(_focus()).is_same(intro)
	await _key(KEY_DOWN)
	assert_object(_focus()).is_same(last)
	await _key(KEY_DOWN)
	assert_object(_focus()).override_failure_message("focus left the picker").is_same(intro)
	await _key(KEY_ESCAPE)
	assert_bool(map.is_story_picker_open()).is_false()
	assert_int(_p.flow()).override_failure_message("Esc left the world map").is_equal(GameState.Flow.WORLD_MAP)
	assert_object(_focus()).is_same(replay)
	await _key(KEY_ENTER)                                          # 🎬(초점) = 다시 고르기 칸
	assert_bool(map.is_story_picker_open()).is_true()
	await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	await _p.idle()
	assert_int(_p.flow()).is_equal(GameState.Flow.HUB)
	assert_bool(await _wait_top(&"cutscene")).is_true()
	var view: CutsceneOverlay = _cutscene()
	assert_str(String(view.get_script_id())).is_equal("opening")
	assert_str(String(view.get_context().trigger)).is_equal("world_complete")
	await _click(view.get_skip_button())
	await _p.idle()
	await _p.sh.frames(5)
	assert_int(_p.flow()).override_failure_message("replay must stay in the hub").is_equal(GameState.Flow.HUB)
	assert_str(String(_top())).is_equal("explore_hud")


## 완료 기록이 없는 섬 = 🎬 바로 처음 이야기(고르기 칸 없음 — 볼 수 있는 이야기가 하나)
func test_a_single_story_plays_without_the_picker() -> void:
	await _open({"cutscene": "opening"})
	_p.services().progression.mark_world_entered(W1)
	assert_bool(await _p.to_world_map()).is_true()
	var map: WorldMapScreen = _p.sh.ui().get_top_screen() as WorldMapScreen
	assert_bool(_completed_view()).is_false()
	# 실제 누름(누르기 → 한 틀 → 떼기). 떼는 그 자리에서(pressed 신호 = push_input 안) 본다 — 몇 틀 뒤면 전환이 월드맵 화면을 이미 지운다
	var at: Vector2 = map.get_replay_button().get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
		if pressed:
			await _p.sh.frames(1)
	assert_bool(map.is_story_picker_open()).override_failure_message("a single story opened the picker").is_false()
	assert_bool(_p.game().is_transitioning()).override_failure_message("the single story did not start").is_true()
	await _p.idle()
	assert_int(_p.flow()).is_equal(GameState.Flow.HUB)
	assert_bool(await _wait_top(&"cutscene")).is_true()
	assert_str(String(_cutscene().get_context().trigger)).is_equal("world_intro")
	await _key(KEY_ESCAPE)


# ------------------------------------------------------------------ ⑤ 선언 없는 월드 = 지금 흐름 그대로

## completion.cutscene·finale이 없는 월드(W1과 같은 꼴): 처음 완료여도 대기 값 없음 · 보상 한 줄 없음 · 「섬으로」 = 허브(컷신·끝 화면 없이 머묾)
func test_a_world_without_story_data_keeps_the_old_flow() -> void:
	await _open({})
	var reward: RewardScreen = await _to_reward()
	assert_object(reward).is_not_null()
	assert_bool(_completed_view()).is_true()
	assert_str(String(_p.game().get_pending_world_complete())).is_equal("")
	assert_object(reward.find_child("WorldStory", true, false)).is_null()
	assert_bool(bool(reward.get_shown()["world_story"])).is_false()
	await _click(_button(reward, "ToIsland"))
	await _p.idle()
	await _p.sh.frames(5)
	assert_int(_p.flow()).is_equal(GameState.Flow.HUB)
	assert_str(String(_top())).is_equal("explore_hud")
	assert_str(String(_p.hub().get_world_complete_stage())).is_equal("")
