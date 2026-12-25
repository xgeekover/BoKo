extends GdUnitTestSuite
## (0.5.0 그림 다듬기 — 두 번째 검토, 계획 ID 없음) 보상 화면의 자리: **출시 콘텐츠에서 실제로 나올 수 있는 가장 큰 보상**이 1280×720에서 넘기지 않고 다 보이는가.
## 가장 큰 보상은 지어내지 않고 센다 — 출시 스테이지 44개를 차례로 깨는 아이 스물(별 · 다시 하기 · 힌트를 씨앗대로 섞음)을 진행 서비스 · 보상 계산으로 돌려 카드가 가장 많은 결과들을 고른다.
## 그래도 넘칠 만큼 큰(지어낸) 보상은: 카드 줄이 실처럼 잘리지 않고 "더 있음" 화살표가 보이며, 끝까지 넘기면 사라진다.
## **실물**: 셸 전부 · 출시 모듈 넷 · ProgressionService · RewardCalculator · 퍼즐 화면 위의 보상 화면(🎬 단추 포함). **대역**: TestServices.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Shipped = preload("res://tests/support/shipped_worlds.gd")      # 섬을 하나 더 끼워도 셈이 바뀌지 않게(G-3)
const LAST: StringName = &"space_adventure.s12"
const TEXTS: Array = [["ko", "normal"], ["en", "normal"], ["ko", "large"], ["en", "large"]]
const PLAYS: int = 20
const FITS: int = 8                  # 마지막 스테이지를 모두 별 셋으로 끝낸 아이의 카드 수. 아홉은 "다시 해서 성공 15번째"가 바로 그 판에 겹칠 때뿐이다

var _p: P4Shell = null


func after_test() -> void:
	if _p == null:
		return
	_p.sh.ui().apply_text_size("normal")
	_p.services().localization.set_locale("ko")
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.close()
	_p = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


func _open() -> void:
	_p = P4Shell.new()
	await _p.open(self, {"window_size": Vector2i(1280, 720)}, ["res://modules"],
			JSON.stringify(preload("res://tools/development/auto_playcheck/p4_main.gd").worlds_done_data(1700000000, 4).to_dict()))
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	_p.mark_stage_guides_seen(LAST)
	assert_bool(await _p.enter_stage(LAST)).is_true()


## 프로그램 안의 블록 종류
static func _blocks_in(v: Variant, out: Dictionary) -> Dictionary:
	if v is Dictionary:
		if (v as Dictionary).has("block_id"):
			out[String((v as Dictionary)["block_id"])] = true
		for k: Variant in (v as Dictionary).keys():
			_blocks_in((v as Dictionary)[k], out)
	elif v is Array:
		for x: Variant in v:
			_blocks_in(x, out)
	return out


## 아이 스물의 놀이에서 나온 보상 가운데 카드가 가장 많은 것들 [{result, grant, cards}] — 저장은 놀이마다 비우고 끝에 되돌린다
func _biggest() -> Array[Dictionary]:
	var s: AppServices = _p.services()
	var d: SaveData = s.save.get_data()
	var keep: Dictionary = {}
	for f: String in ["stages", "worlds", "missions", "achievements", "stats", "cosmetics_owned", "coins", "xp_total"]:
		keep[f] = d.get(f)
	var stages: Array[StageDefinition] = []
	for w: RegisteredWorld in s.worlds.list_worlds():
		if Shipped.has(w.module_id):
			stages.append_array(s.worlds.list_stages(w.module_id))
	assert_int(stages.size()).is_equal(Shipped.STAGES)
	var all: Array[Dictionary] = []
	var rng := RandomNumberGenerator.new()
	for play: int in range(PLAYS):
		rng.seed = play
		for f: String in ["stages", "worlds", "missions", "achievements", "stats"]:
			d.set(f, {})
		d.cosmetics_owned = []
		d.coins = 0
		d.xp_total = 0
		var three: float = [1.0, 0.8, 0.5, 0.0][play % 4]
		for st: StageDefinition in stages:
			var r := StageResult.new()
			r.stage_id = st.stage_id
			r.success = true
			r.stars = 3 if rng.randf() < three else rng.randi_range(1, 2)
			r.blocks_used = st.par_blocks() + (0 if r.stars == 3 else 3)
			r.commands_executed = maxi(0, st.par_commands())
			r.fixed_after_failure = rng.randf() < 0.3
			r.attempt_index = 2 if r.fixed_after_failure else 1
			r.hints_used_max_level = 1 if rng.randf() < 0.2 else 0
			r.blocks_used_ids = PackedStringArray(_blocks_in(st.reference_solutions(), {}).keys())
			for e: Dictionary in st.to_dict().get("entities", []):
				if e["type"] == "gem":
					r.gems_collected.append(String(e["id"]))
				elif e["type"] == "coin":
					r.coins_collected.append(String(e["id"]))
			if r.fixed_after_failure:
				s.progression.record_attempt(st, r)
			var g: RewardGrant = RewardCalculator.calculate(s.progression.reward_input(st, r))
			s.progression.apply_success(st, r, g)
			s.missions.on_stage_completed(st.stage_id)
			var opened: int = 0
			for k: Variant in g.unlocked.keys():
				g.unlocked[k] = (g.unlocked[k] as Array).filter(func(id: Variant) -> bool: return Shipped.has_stage(StringName(String(id))))      # 끼운 섬이 열리는 카드는 세지 않는다(G-3)
				opened += (g.unlocked[k] as Array).size()
			all.append({"result": r, "grant": g, "cards": 2 + mini(opened, 2) + g.items.size() + g.achievements.size()})
	for f: String in keep.keys():
		d.set(f, keep[f])
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["cards"] > b["cards"])
	var out: Array[Dictionary] = []
	var seen: Dictionary = {}
	for one: Dictionary in all:
		var key: String = "%s %s %s" % [(one["result"] as StageResult).stage_id, (one["grant"] as RewardGrant).items, (one["grant"] as RewardGrant).achievements]
		if not seen.has(key) and out.size() < 14:
			seen[key] = true
			out.append(one)
	return out


func _show(r: StageResult, g: RewardGrant, text: Array) -> RewardScreen:
	_p.sh.ui().apply_text_size(text[1])
	_p.services().localization.set_locale(text[0])
	await _p.sh.frames(2)
	var record: Dictionary = _p.services().save.get_data().stages.get(String(r.stage_id), {})
	record["best_stars"] = r.stars                                                             # 지금 막 낸 기록
	if g.world_completed != &"":
		_p.game().set("_pending_world_complete", g.world_completed)                       # 처음 끝낸 섬 = "이야기가 기다려" 한 줄이 더 있다
	var screen := _p.sh.ui().open_modal(&"reward", {"stage_id": r.stage_id, "result": r, "grant": g}) as RewardScreen
	await _p.sh.frames(16)                                                                     # 촘촘한 배치가 끝날 때까지
	return screen


func _hide() -> void:
	_p.sh.ui().close_modal(&"reward")
	_p.game().set("_pending_world_complete", &"")
	await _p.sh.frames(2)


func test_the_biggest_real_reward_needs_no_scrolling(timeout := 300000) -> void:
	await _open()
	var rewards: Array[Dictionary] = _biggest()
	var most: int = 0
	var problems: Array = []
	for one: Dictionary in rewards:
		most = maxi(most, int(one["cards"]))
		if int(one["cards"]) > FITS:                                                          # 겹친 우연(아래 시험의 규칙이 맡는다)
			continue
		for t: Array in TEXTS:
			var screen: RewardScreen = await _show(one["result"], one["grant"], t)
			var where: String = "%s %s (%d cards)" % [(one["result"] as StageResult).stage_id, t, one["cards"]]
			assert_object(screen.get_replay_button()).is_not_null()
			var body: ScrollContainer = screen.find_child("Body", true, false) as ScrollContainer
			if body.get_v_scroll_bar().visible:
				problems.append("%s: scrolls %.0f px" % [where, body.get_v_scroll_bar().max_value - body.get_v_scroll_bar().page])
			var cards: Array[Node] = screen.find_child("Cards", true, false).get_children()
			if cards.size() != int(one["cards"]):
				problems.append("%s: %d cards are drawn" % [where, cards.size()])
			for c: Node in cards + [screen.find_child("StarStage", true, false), screen.find_child("How", true, false)]:
				if not body.get_global_rect().grow(1.0).encloses((c as Control).get_global_rect()):
					problems.append("%s: %s %s leaves the card %s" % [where, c.name, (c as Control).get_global_rect(), body.get_global_rect()])
			for l: Node in body.find_children("*", "Label", true, false):
				var box: Control = l.get_parent() as Control
				if (l as Control).is_visible_in_tree() and not box.get_global_rect().grow(1.5).encloses((l as Control).get_global_rect()):
					problems.append("%s: the text '%s' leaves its box" % [where, (l as Label).text])
			for b: Node in screen.find_child("Buttons", true, false).get_children():
				if not screen.get_viewport_rect().encloses((b as Control).get_global_rect()):
					problems.append("%s: %s is off the screen" % [where, b.name])
			await _hide()
	assert_int(most).override_failure_message("the biggest real reward shrank to %d cards — is the content still the same?" % most).is_greater_equal(FITS)
	assert_array(problems).override_failure_message("%d:\n%s" % [problems.size(), "\n".join(PackedStringArray(problems.slice(0, 30)))]).is_empty()


## 지어낸 큰 보상(섬 · 미션 · 단계가 함께 열리고 격려가 넷): 넘치지만 가늘게 잘린 카드 줄이 없고 화살표가 아래에 더 있다고 알린다
func test_a_reward_that_is_too_big_says_there_is_more() -> void:
	await _open()
	var overflowed: int = 0
	for t: Array in TEXTS:
		var r := StageResult.new()
		r.stage_id = &"adventure_island.s10"
		r.success = true
		r.stars = 2
		r.blocks_used = 12
		r.commands_executed = 40
		r.attempt_index = 3
		var g := RewardGrant.empty()
		g.coins = 266
		g.xp = 185
		g.level_before = 4
		g.level_after = 5
		g.new_title_key = "core.ui.rank.little_explorer.title"
		g.xp_breakdown[&"persistence"] = 5
		g.unlocked[&"stages"] = ["adventure_island.s11"]
		g.unlocked[&"worlds"] = ["robo_factory"]
		g.unlocked[&"missions"] = ["adventure_island.m05"]
		g.items = PackedStringArray(["core.cos_acc_flag", "adventure_island.cos_hat_leaf", "core.cos_hat_crown", "core.cos_acc_tangly"])
		g.achievements = PackedStringArray(["core.ach_first_clear", "adventure_island.ach_world_complete", "core.ach_gems_all", "core.ach_retry_3"])
		g.world_completed = &"adventure_island"
		var screen: RewardScreen = await _show(r, g, t)
		var body: ScrollContainer = screen.find_child("Body", true, false) as ScrollContainer
		var bar: VScrollBar = body.get_v_scroll_bar()
		if bar.visible:
			overflowed += 1
			var more: Control = body.find_child("MoreBelow", true, false) as Control
			assert_object(more).is_not_null()
			assert_bool(more.is_visible_in_tree()).override_failure_message("%s: nothing says there is more" % [t]).is_true()
			for c: Node in screen.find_child("Cards", true, false).get_children():
				var card: Rect2 = (c as Control).get_global_rect()
				var shown: float = clampf(body.get_global_rect().end.y - card.position.y, 0.0, card.size.y) / card.size.y
				assert_bool(shown <= 0.0 or shown >= 0.44).override_failure_message("%s: only %.0f %% of %s is shown" % [t, shown * 100.0, c.name]).is_true()
			bar.value = bar.max_value
			await _p.sh.frames(2)
			assert_bool(more.visible).override_failure_message("%s: the arrow stays at the end" % [t]).is_false()
		await _hide()
	assert_int(overflowed).override_failure_message("nothing overflowed — make the reward bigger").is_greater(0)
