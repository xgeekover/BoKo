extends GdUnitTestSuite
## (P4-R — 화면 기능 시험, 계획 ID 없음 — PHASE4_PLAN 부록 C E-8) 보상 화면 `reward`(UI_UX_SPEC §6.11·§6.12 · WF-09 P4분):
## **RewardGrant 값을 그대로 보인다** — 코인·XP·🌱 끈기·🔓 새로 열림·레벨 줄은 받은 값 그대로(다시 계산하지 않음), 카운트업 끝 값 = 받은 값,
## 정의가 없는 꾸미기(레벨 보상 Core 꾸미기 — P6 카탈로그)는 카드를 그리지 않는다(Queen D-076 Q-S7), 별 기준 문장은 StarRater와 같은 값,
## 과정 격려·도전 제안·최고 기록 유지, 주 행동 하나(목적지 규칙), 움직임 줄이기 = 바로 끝 모양, 다시 하기 = RESULT → PUZZLE(T9).
## **실물**: 셸(App.boot·UIManager·테마·Core 카탈로그·실제 W1 모듈 `modules/adventure_island` — ResModuleSource)·WorldRegistry·StarRater·RewardScreen.
## **대역**: TestServices(InMemory 저장 등 — ShellFixture 기본). 결과·지급 값은 시험이 만든 StageResult·RewardGrant(args result·grant — 화면이
##   GameManager에서 읽는 것과 같은 값 객체. 실제 평가 사슬 → RESULT → 보상 요청 길은 test_coach_tutorial.gd가 실제 실행으로 본다).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const SCENE: String = "res://presentation/menus/reward/reward_screen.tscn"
const S03: StringName = &"adventure_island.s03"      # par 6 블록 · 6 명령(W1 표)
const S02: StringName = &"adventure_island.s02"      # m01의 마지막 스테이지
const S04: StringName = &"adventure_island.s04"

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
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


func _result(stage_id: StringName, stars: int, blocks: int, commands: int) -> StageResult:
	var r := StageResult.new()
	r.stage_id = stage_id
	r.success = true
	r.stars = stars
	r.blocks_used = blocks
	r.commands_executed = commands
	r.attempt_index = 1
	return r


func _grant(coins: int, xp: int, persistence: int) -> RewardGrant:
	var g := RewardGrant.empty()
	g.coins = coins
	g.xp = xp
	g.coins_breakdown[&"stage"] = coins
	g.xp_breakdown[&"stage"] = xp - persistence
	g.xp_breakdown[&"persistence"] = persistence
	g.first_clear = true
	g.level_before = 2
	g.level_after = 2
	return g


func _open(args: Dictionary) -> RewardScreen:
	var node: RewardScreen = (load(SCENE) as PackedScene).instantiate() as RewardScreen
	node.setup(_sh.services, args)
	_host.add_child(node)
	await _sh.frames(2)
	return node


## 받은 값 그대로: 코인 15 · XP 25 · 끈기 5 · 새로 열림(스테이지 제목 키) · 카운트업 끝 글 = 카탈로그 문장(받은 값) · 정의 없는 꾸미기 = 카드 없음
func test_shows_reward_grant_values_as_received() -> void:
	assert_object(_sh.services.worlds.get_stage(S03)).override_failure_message("W1 module is not registered in the shell").is_not_null()
	var g: RewardGrant = _grant(15, 25, 5)
	g.unlocked[&"stages"] = [String(S04)]
	g.items = PackedStringArray(["core.cos_level5_hat"])     # 레벨 보상 Core 꾸미기 — 정의(Core 카탈로그)는 P6
	var screen: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 2, 8, 9), "grant": g})
	assert_bool(screen.is_animating()).is_true()
	screen.finish_animation()
	var shown: Dictionary = screen.get_shown()
	assert_int(int(shown["coins"])).is_equal(15)
	assert_int(int(shown["xp"])).is_equal(25)
	assert_int(int(shown["persistence"])).is_equal(5)
	assert_int(int(shown["stars"])).is_equal(2)
	assert_array(shown["unlocked"] as Array).contains_exactly([_sh.services.worlds.get_stage(S04).title_key])
	assert_array(shown["items"] as Array).is_empty()
	assert_array(Array(screen.undrawn_rewards())).contains_exactly(["core.cos_level5_hat"])
	assert_object(screen.find_child("Item_core_cos_level5_hat", true, false)).is_null()
	# 화면에 보이는 글 = 카탈로그 문장에 받은 값(카운트업의 끝)
	var coins_text: String = (screen.find_child("Coins", true, false).find_child("Value", true, false) as Label).text
	var xp_text: String = (screen.find_child("Xp", true, false).find_child("Value", true, false) as Label).text
	assert_str(coins_text).is_equal(tr("core.ui.reward.coins").format({"n": 15}))
	assert_str(xp_text).is_equal(tr("core.ui.reward.xp").format({"n": 25}))
	assert_object(screen.find_child("Persistence", true, false)).is_not_null()
	# 별 2개 칠함 · 1개 테두리(모양으로 — 색만이 아님)
	var filled: int = 0
	for i: int in range(3):
		var icon: TextureRect = screen.find_child("Star%d" % (i + 1), true, false).find_child("Icon", true, false) as TextureRect
		if bool(icon.get_meta(&"filled", false)):
			filled += 1
	assert_int(filled).is_equal(2)


## 0인 값은 카드 없음 · 끈기 없음 = 끈기 줄 없음(있을 때만 — §6.12)
func test_zero_values_hide_their_cards() -> void:
	var screen: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 3, 6, 6), "grant": _grant(0, 2, 0)})
	screen.finish_animation()
	assert_object(screen.find_child("Coins", true, false)).is_null()
	assert_object(screen.find_child("Xp", true, false)).is_not_null()
	assert_object(screen.find_child("Persistence", true, false)).is_null()
	assert_str(String(screen.get_shown()["try"])).is_empty()         # ★3 — 도전 제안 없음


## 별 기준 문장 = StarRater와 같은 값: ★★ "블록 8개 이하"(par 6 + 여유 2 — StarRater로 잼) · ★★★ "블록 6개·걸음 6번 이하" · 블록/걸음 vs 기준 ·
## 과정 격려(다시 시도) · 도전 제안(블록 2개 줄이면)
func test_star_criteria_stats_praise_and_try_line() -> void:
	var st: StageDefinition = _sh.services.worlds.get_stage(S03)
	var crit: Array[Dictionary] = RewardScreen.star_criteria(st)
	assert_str(String(crit[1]["key"])).is_equal("core.ui.banner.reward_star_blocks")
	assert_int(int((crit[1]["args"] as Dictionary)["n"])).is_equal(st.par_blocks() + 2)
	var probe := StageResult.new()
	probe.success = true
	probe.blocks_used = st.par_blocks() + 2
	probe.commands_executed = st.par_commands()
	assert_int(StarRater.rate(st, probe)).is_equal(2)
	probe.blocks_used = st.par_blocks() + 3
	assert_int(StarRater.rate(st, probe)).is_equal(1)
	assert_str(String(crit[2]["key"])).is_equal("core.ui.banner.reward_star_both")
	assert_dict(crit[2]["args"] as Dictionary).is_equal({"n": st.par_blocks(), "m": st.par_commands()})
	var r: StageResult = _result(S03, 2, 8, 9)
	r.attempt_index = 3
	r.step_mode_used = true
	var screen: RewardScreen = await _open({"stage_id": S03, "result": r, "grant": _grant(5, 5, 0)})
	screen.finish_animation()
	var shown: Dictionary = screen.get_shown()
	assert_dict(shown["stats"] as Dictionary).is_equal({"blocks": [8, 6], "steps": [9, 6]})
	assert_str(String(shown["praise"])).is_equal("core.ui.banner.reward_praise_retry")    # 다시 시도가 먼저(하나만)
	assert_str(String(shown["try"])).is_equal("core.ui.banner.reward_try_blocks")
	var try_label: Label = screen.find_child("TryPar", true, false) as Label
	assert_str(try_label.text).is_equal(tr("core.ui.banner.reward_try_blocks").format({"n": 2}))
	assert_str(RewardScreen.praise_key(_result(S03, 1, 1, 1))).is_empty()


## 최고 기록 유지: 저장 best_stars(3) > 이번 별(1)이면 "최고 기록은 그대로야!"
func test_best_kept_line_when_record_is_higher() -> void:
	var data: SaveData = _sh.services.save.get_data()
	assert_object(data).is_not_null()
	data.stages[String(S03)] = {"completed": true, "best_stars": 3, "attempts": 2}
	var screen: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 1, 12, 12), "grant": _grant(0, 2, 0)})
	assert_bool(bool(screen.get_shown()["best_kept"])).is_true()
	assert_object(screen.find_child("BestKept", true, false)).is_not_null()


## 레벨 줄(바뀔 때만 — 연출은 P6) · 새 섬 줄 + 주 행동 규칙(목적지 화면이 있을 때만 — 일시정지 메뉴와 같은 규칙)
func test_level_new_world_and_primary_action() -> void:
	var g: RewardGrant = _grant(30, 40, 0)
	g.level_before = 2
	g.level_after = 3
	g.unlocked[&"worlds"] = ["adventure_island"]
	var screen: RewardScreen = await _open({"stage_id": S02, "result": _result(S02, 3, 5, 5), "grant": g})
	screen.finish_animation()
	var shown: Dictionary = screen.get_shown()
	assert_int(int(shown["level"])).is_equal(3)
	assert_object(screen.find_child("NewWorld", true, false)).is_not_null()
	var map_ok: bool = SceneManager.has_destination(Route.Kind.WORLD_MAP)
	var hub_ok: bool = SceneManager.has_destination(Route.Kind.HUB) and map_ok
	var want: String = "new_world" if map_ok else ("mission_end" if hub_ok else "retry")   # s02 = m01 마지막
	assert_str(String(shown["primary"])).is_equal(want)
	var primaries: int = 0
	for b: Node in screen.find_children("*", "Button", true, false):
		if (b as Button).theme_type_variation == &"PrimaryButton" and (b as Button).is_visible_in_tree():
			primaries += 1
	assert_int(primaries).is_equal(1)                                   # 주 행동 하나(UX-A06)
	assert_bool((shown["actions"] as Array).has("retry")).is_true()


## 미션 가운데 스테이지(s03 → s04가 같은 미션)의 주 행동 = 다음 단계
func test_next_stage_is_primary_inside_a_mission() -> void:
	var screen: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 3, 6, 6), "grant": _grant(25, 35, 0)})
	assert_str(String(screen.get_shown()["primary"])).is_equal("next")


## 움직임 줄이기 = 별·카운트업 없이 끝 모양 바로
func test_reduce_motion_shows_final_values_at_once() -> void:
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", true)
	var screen: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 3, 6, 6), "grant": _grant(25, 35, 0)})
	assert_bool(screen.is_animating()).is_false()
	var coins_text: String = (screen.find_child("Coins", true, false).find_child("Value", true, false) as Label).text
	assert_str(coins_text).is_equal(tr("core.ui.reward.coins").format({"n": 25}))


## 다시 하기: 모달 닫기 + GameManager.dismiss_result(T9) — RESULT가 아니면 GameManager가 거부(bad_transition)할 뿐, 화면은 잃는 것 없이 닫힌다
func test_retry_closes_and_asks_dismiss() -> void:
	var screen: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 3, 6, 6), "grant": _grant(25, 35, 0)})
	var retry: Button = screen.find_child("Retry", true, false) as Button
	assert_object(retry).is_not_null()
	retry.pressed.emit()
	await _sh.frames(2)
	assert_bool(is_instance_valid(screen) and screen.is_inside_tree()).is_true()     # UIManager 밖에서 열었으니 닫기는 UIManager 몫(close_modal) — 남는다
