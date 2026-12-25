extends GdUnitTestSuite
## (P4-R — 화면 기능 시험, 계획 ID 없음 — PHASE4_PLAN 부록 C E-8) 보상 화면 `reward`(UI_UX_SPEC §6.11·§6.12 · WF-09 P4분):
## **RewardGrant 값을 그대로 보인다** — 코인·XP·🌱 끈기·🔓 새로 열림·레벨 줄은 받은 값 그대로(다시 계산하지 않음), 카운트업 끝 값 = 받은 값,
## 정의가 없는 꾸미기는 카드를 그리지 않는다(Queen D-076 Q-S7 — **P6-CS CR-T-2**: Core 카탈로그가 생겨 레벨 보상 `core.cos_acc_flag`는 이제 그린다,
## 대조 = 어느 카탈로그에도 없는 id), 별 기준 문장은 StarRater와 같은 값,
## 과정 격려·도전 제안·최고 기록 유지, 주 행동 하나(목적지 규칙), 움직임 줄이기 = 바로 끝 모양, 다시 하기 = RESULT → PUZZLE(T9).
## **(P6-CS)** 레벨 업 배너(BannerPanel — ⬆ · "레벨 n!" · 새 칭호) + core.sfx.level_up 한 번(별 다음) · 코인 세기 시작 core.sfx.coin 한 번(움직임 줄이기도
##   한 번씩) · 🎬 단추는 아래 퍼즐 화면(start_replay)이 있을 때만(여기처럼 따로 띄운 보상 화면엔 없음 — 실제 흐름은 test_reward_replay.gd).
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


## 받은 값 그대로: 코인 15 · XP 25 · 끈기 5 · 새로 열림(스테이지 제목 키) · 카운트업 끝 글 = 카탈로그 문장(받은 값) · 레벨 5 보상 깃발(Core 카탈로그
## 실제 id — CR-T-2) = 카드(이름 · 그 꾸미기 아이콘)
func test_shows_reward_grant_values_as_received() -> void:
	assert_object(_sh.services.worlds.get_stage(S03)).override_failure_message("W1 module is not registered in the shell").is_not_null()
	var g: RewardGrant = _grant(15, 25, 5)
	g.unlocked[&"stages"] = [String(S04)]
	g.items = PackedStringArray(["core.cos_acc_flag"])       # 레벨 5 보상 Core 꾸미기(xp_levels.json — P6 Core 카탈로그 cosmetics.json에 정의)
	var screen: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 2, 8, 9), "grant": g})
	assert_bool(screen.is_animating()).is_true()
	screen.finish_animation()
	var shown: Dictionary = screen.get_shown()
	assert_int(int(shown["coins"])).is_equal(15)
	assert_int(int(shown["xp"])).is_equal(25)
	assert_int(int(shown["persistence"])).is_equal(5)
	assert_int(int(shown["stars"])).is_equal(2)
	assert_array(shown["unlocked"] as Array).contains_exactly([_sh.services.worlds.get_stage(S04).title_key])
	assert_array(shown["items"] as Array).contains_exactly(["core.cos_acc_flag"])
	assert_array(Array(screen.undrawn_rewards())).is_empty()
	var flag: Node = screen.find_child("Item_core_cos_acc_flag", true, false)
	assert_object(flag).override_failure_message("the Core level-5 flag card was not drawn (CR-T-2)").is_not_null()
	var flag_def: CosmeticDefinition = _sh.services.progression.get_cosmetic(&"core.cos_acc_flag")
	assert_array(_texts(flag)).contains([tr(flag_def.name_key)])
	var flag_icon: TextureRect = flag.find_children("*", "TextureRect", true, false)[0] as TextureRect
	assert_str(flag_icon.texture.resource_path).is_equal(UiBuild.cosmetic_picture_path(_sh.services, flag_def))      # (D-193 검토 — 옛 기대는 SVG 아이콘) 3D 물건 그대로의 그림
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


## 별 기준 문장 = StarRater와 같은 값: ★★ "블록 8개까지"(par 6 + 여유 2 — StarRater로 잼) · ★★★ "블록 6개·걸음 6번까지" · 블록/걸음 vs 기준 ·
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
	assert_object(screen.find_child("NewWorldNote", true, false)).is_not_null()                 # 새 섬 한 줄(CR-I2-3 — 단추와 다른 이름)
	for n: Node in screen.find_children("NewWorld", "", true, false):
		assert_bool(n is Button).override_failure_message("a non-button node is named NewWorld: %s" % n.get_class()).is_true()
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


## 미션 가운데 스테이지(s03 → s04가 같은 미션)의 주 행동 = 다음으로(다음 스테이지)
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


## (Core 0.2.2 — RA-06 이전 Phase 결함) 연출 중 건너뛰기(finish_animation — 연출 중 첫 Enter·클릭) = 끝 모양이고 **그대로 머문다** —
## 별마다 따로 도는 튀어 오름(UiMotion.pop_in)도 멈춰야 한다(끝 화면 CD-7과 같은 꼴). 전에는 건너뛴 뒤(is_animating 거짓)에도 별이 0.6 → 1로
## 0.3 s 더 자랐다(R-α 실측 `scale (0.608…)` → 6틀 `(0.610…)…(0.617…)`). 첫 별이 튀는 중에 끝내 결정적으로 본다
func test_skip_mid_pop_stays_settled() -> void:
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	var screen: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 3, 6, 6), "grant": _grant(15, 25, 0)})
	var star: TextureRect = screen.find_child("Star1", true, false).find_child("Icon", true, false) as TextureRect
	assert_object(star).is_not_null()
	var t0: int = Time.get_ticks_msec()
	while not _mid_pop(star) and Time.get_ticks_msec() - t0 < 3000:
		await get_tree().process_frame
	assert_bool(_mid_pop(star)).override_failure_message("first star never seen mid-pop: a=%s scale=%s" % [star.modulate.a, star.scale]).is_true()
	screen.finish_animation()
	assert_bool(screen.is_animating()).is_false()
	var icons: Array[TextureRect] = []
	for i: int in range(3):
		icons.append(screen.find_child("Star%d" % (i + 1), true, false).find_child("Icon", true, false) as TextureRect)
	var moved: Array[String] = []
	for f: int in range(7):
		for i: int in range(icons.size()):
			if not icons[i].scale.is_equal_approx(Vector2.ONE) or icons[i].modulate.a < 1.0:
				moved.append("frame %d star %d scale=%s a=%s" % [f, i + 1, icons[i].scale, icons[i].modulate.a])
		await get_tree().process_frame
	assert_array(moved).override_failure_message("stars moved after the skip: %s" % [moved]).is_empty()
	for i: int in range(3):
		assert_bool(bool(icons[i].get_meta(&"filled", false))).override_failure_message("star %d not filled" % (i + 1)).is_true()


static func _mid_pop(star: TextureRect) -> bool:
	return star.modulate.a >= 1.0 and not star.scale.is_equal_approx(Vector2.ONE) and not star.scale.is_equal_approx(Vector2(0.6, 0.6))


## 다시 하기: 모달 닫기 + GameManager.dismiss_result(T9) — RESULT가 아니면 GameManager가 거부(bad_transition)할 뿐, 화면은 잃는 것 없이 닫힌다
func test_retry_closes_and_asks_dismiss() -> void:
	var screen: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 3, 6, 6), "grant": _grant(25, 35, 0)})
	var retry: Button = screen.find_child("Retry", true, false) as Button
	assert_object(retry).is_not_null()
	retry.pressed.emit()
	await _sh.frames(2)
	assert_bool(is_instance_valid(screen) and screen.is_inside_tree()).is_true()     # UIManager 밖에서 열었으니 닫기는 UIManager 몫(close_modal) — 남는다


# ------------------------------------------------------------------ (P4-FP 단계 6) 그려진 값 — R-β 변이 R10·R11·R12·R30 · CR-I2-3

## 그 노드 아래 보이는 글 전부(그려지는 글 — 자동 번역 라벨은 번역한 글, LocText는 이미 번역해 넣은 글)
static func _texts(n: Node) -> Array:
	var out: Array = []
	var labels: Array[Node] = n.find_children("*", "Label", true, false)
	if n is Label:
		labels.append(n)
	for c: Node in labels:
		var l := c as Label
		if l.is_visible_in_tree():
			out.append(l.atr(l.text) if l.can_auto_translate() else l.text)
	return out


## R10 🌱 끈기 줄의 그려진 글 = 받은 끈기 값("끈기 +5") — XP 합계(+25)가 아니다
func test_r10_persistence_line_draws_the_persistence_value() -> void:
	var screen: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 2, 8, 9), "grant": _grant(15, 25, 5)})
	screen.finish_animation()
	var row: Node = screen.find_child("Persistence", true, false)
	assert_object(row).is_not_null()
	var texts: Array = _texts(row)
	assert_array(texts).override_failure_message("persistence row draws %s" % str(texts)).contains([tr("core.ui.reward.persist").format({"n": 5})])
	assert_bool(texts.has(tr("core.ui.reward.persist").format({"n": 25}))).is_false()


## R11 블록·걸음 = 기준이면 ✓ 그림(Stats/Blocks/Ok · Steps/Ok) · 기준 + 1이면 없음 — 글 "블록 6 / 기준 6"도 그 값
func test_r11_check_mark_at_par_and_not_above() -> void:
	var st: StageDefinition = _sh.services.worlds.get_stage(S03)
	var at_par: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 3, st.par_blocks(), st.par_commands()), "grant": _grant(5, 5, 0)})
	at_par.finish_animation()
	var blocks: Node = at_par.find_child("Stats", true, false).find_child("Blocks", false, false)
	assert_object(blocks.find_child("Ok", false, false)).override_failure_message("no ✓ when blocks == par").is_not_null()
	assert_object(at_par.find_child("Stats", true, false).find_child("Steps", false, false).find_child("Ok", false, false)).is_not_null()
	assert_array(_texts(blocks)).contains([tr("core.ui.banner.reward_blocks").format({"used": st.par_blocks(), "par": st.par_blocks()})])
	var over: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 2, st.par_blocks() + 1, st.par_commands() + 1), "grant": _grant(5, 5, 0)})
	over.finish_animation()
	assert_object(over.find_child("Stats", true, false).find_child("Blocks", false, false).find_child("Ok", false, false)).is_null()
	assert_object(over.find_child("Stats", true, false).find_child("Steps", false, false).find_child("Ok", false, false)).is_null()


## R12 레벨이 안 오르면(2 → 2) 레벨 줄을 그리지 않는다(노드·글 없음) · 오르면(2 → 3) "레벨 3!"
func test_r12_level_line_only_on_level_up() -> void:
	var same: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 3, 6, 6), "grant": _grant(15, 25, 0)})
	same.finish_animation()
	assert_object(same.find_child("Level", true, false)).override_failure_message("level line drawn without a level up").is_null()
	assert_bool(_texts(same).has(tr("core.ui.reward.level").format({"n": 2}))).is_false()
	var g: RewardGrant = _grant(15, 25, 0)
	g.level_after = 3
	var up: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 3, 6, 6), "grant": g})
	up.finish_animation()
	assert_object(up.find_child("Level", true, false)).is_not_null()
	assert_array(_texts(up.find_child("Level", true, false))).contains([tr("core.ui.reward.level").format({"n": 3})])


## R30 정의가 있는 꾸미기(W1 cos_hat_leaf — 모듈 카탈로그 · Core 깃발 — Core 카탈로그)는 카드를 그린다(이름 = 그 꾸미기 이름 문장) · 어느 카탈로그에도
## 없는 id는 안 그린다(대조 — 받은 id 그대로 undrawn_rewards)
func test_r30_defined_cosmetic_card_is_drawn() -> void:
	var leaf: StringName = &"adventure_island.cos_hat_leaf"
	var cd: CosmeticDefinition = _sh.services.worlds.get_cosmetic(leaf)
	assert_object(cd).override_failure_message("W1 cosmetic is not registered").is_not_null()
	var g: RewardGrant = _grant(15, 25, 0)
	g.items = PackedStringArray([String(leaf), "core.cos_acc_flag", "core.cos_not_in_any_catalog"])
	var screen: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 3, 6, 6), "grant": g})
	screen.finish_animation()
	var card: Node = screen.find_child("Item_adventure_island_cos_hat_leaf", true, false)
	assert_object(card).override_failure_message("a defined cosmetic was not drawn").is_not_null()
	assert_array(_texts(card)).contains([tr(cd.name_key)])
	assert_object(screen.find_child("Item_core_cos_acc_flag", true, false)).is_not_null()
	assert_object(screen.find_child("Item_core_cos_not_in_any_catalog", true, false)).is_null()
	assert_array(screen.get_shown()["items"] as Array).contains_exactly([String(leaf), "core.cos_acc_flag"])
	assert_array(Array(screen.undrawn_rewards())).contains_exactly(["core.cos_not_in_any_catalog"])


## (P6-CS) 레벨 업 연출: 배너(BannerPanel — ⬆ 아이콘 · "레벨 3!" · 새 칭호) · 소리 차례 = 별 다음 core.sfx.level_up 한 번 → 코인 세기 시작 core.sfx.coin 한 번
## (연출을 끝까지 기다림 — 건너뛰기 아님). 레벨이 안 오르면 레벨 소리 없음
func test_level_up_banner_and_sounds_in_order() -> void:
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	var g: RewardGrant = _grant(15, 25, 0)
	g.level_before = 4
	g.level_after = 5
	g.new_title_key = "core.ui.rank.little_explorer.title"
	var screen: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 3, 6, 6), "grant": g})
	var banner: PanelContainer = screen.find_child("Level", true, false) as PanelContainer
	assert_object(banner).is_not_null()
	assert_str(banner.theme_type_variation).is_equal("BannerPanel")
	assert_object((banner.find_child("Up", true, false) as TextureRect).texture).is_not_null()
	assert_array(_texts(banner)).contains_exactly([tr("core.ui.reward.level").format({"n": 5}), tr("core.ui.rank.little_explorer.title")])
	assert_array(screen.get_shown().get("sfx", []) as Array).is_empty()                  # 별보다 먼저 울리지 않음
	var t0: int = Time.get_ticks_msec()
	while screen.is_animating() and Time.get_ticks_msec() - t0 < 5000:
		await get_tree().process_frame
	assert_bool(screen.is_animating()).is_false()
	assert_array(screen.get_shown()["sfx"] as Array).contains_exactly(["core.sfx.level_up", "core.sfx.coin"])
	screen.finish_animation()                                                            # 끝난 뒤 건너뛰기 = 소리 다시 안 남
	assert_array(screen.get_shown()["sfx"] as Array).contains_exactly(["core.sfx.level_up", "core.sfx.coin"])
	var same: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 3, 6, 6), "grant": _grant(15, 25, 0)})
	same.finish_animation()
	assert_array(same.get_shown()["sfx"] as Array).contains_exactly(["core.sfx.coin"])


## (P6-CS) 움직임 줄이기: 연출 없이 끝 모양이어도 레벨 업·코인 소리는 한 번씩(짝 그림 = 배너 · 숫자) · 배너는 다 보임(크기 1)
func test_reduce_motion_still_announces_level_up_once() -> void:
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", true)
	var g: RewardGrant = _grant(15, 25, 0)
	g.level_after = 3
	var screen: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 2, 8, 9), "grant": g})
	assert_bool(screen.is_animating()).is_false()
	assert_array(screen.get_shown()["sfx"] as Array).contains_exactly(["core.sfx.level_up", "core.sfx.coin"])
	var banner: Control = screen.find_child("Level", true, false) as Control
	assert_float(banner.modulate.a).is_equal(1.0)
	assert_vector(banner.scale).is_equal(Vector2.ONE)


## (P6-CS — CR-ED-6) 🎬은 아래 퍼즐 화면(UIManager의 coding_editor — start_replay)이 있을 때만: 따로 띄운 보상 화면엔 없다(목적지 없음 = 숨김)
func test_no_replay_button_without_a_puzzle_screen_below() -> void:
	var screen: RewardScreen = await _open({"stage_id": S03, "result": _result(S03, 3, 6, 6), "grant": _grant(15, 25, 0)})
	assert_object(screen.get_replay_button()).is_null()
	assert_object(screen.find_child("Replay", true, false)).is_null()
	assert_str(String(screen.get_shown()["replay"])).is_equal("")


## (D-193 검토) 숫자를 세는 동안 카드가 움직이지 않는다 — 전에는 "코인 +0"이 "+266"으로 자라며 「새 배지」 카드를 잘린 다음 줄로 밀었다. 카드가 가장 많은 결과도
## 1280×720에서 넘기지 않고 다 보이고(ko · en), 레벨 배너는 제목 · 스테이지 이름과 겹치지 않는다(가운데끼리 한 줄)
func test_cards_stay_put_while_counting_and_all_fit_in_the_smallest_window() -> void:
	for lang: String in ["ko", "en"]:
		_sh.services.localization.set_locale(lang)
		var r: StageResult = _result(&"adventure_island.s10", 2, 12, 8)
		r.attempt_index = 3
		var g: RewardGrant = _grant(266, 185, 5)
		g.level_after = 5
		g.new_title_key = "core.ui.rank.little_explorer.title"
		g.unlocked[&"stages"] = ["adventure_island.s11"]
		g.unlocked[&"missions"] = ["adventure_island.m05"]
		g.unlocked[&"worlds"] = ["robo_factory"]
		g.items = PackedStringArray(["core.cos_acc_flag", "adventure_island.cos_hat_leaf"])
		g.achievements = PackedStringArray(["core.ach_first_clear", "adventure_island.ach_world_complete"])
		var screen := _sh.ui().open_modal(&"reward", {"stage_id": r.stage_id, "result": r, "grant": g}) as RewardScreen
		await _sh.frames(12)                                      # 촘촘한 배치까지 끝난 뒤 — 별이 아직 차는 중
		assert_bool(screen.is_animating()).is_true()
		var cards: Container = screen.find_child("Cards", true, false) as Container
		assert_int(cards.get_child_count()).is_equal(8)
		var before: Array = cards.get_children().map(func(c: Node) -> Rect2: return (c as Control).get_global_rect())
		var body: ScrollContainer = screen.find_child("Body", true, false) as ScrollContainer
		for c: Node in cards.get_children():
			assert_bool(body.get_global_rect().grow(1.0).encloses((c as Control).get_global_rect())).override_failure_message(
					"%s: card %s is cut" % [lang, c.name]).is_true()
			for l: Node in c.find_children("*", "Label", true, false):      # 글도 카드 안(두 줄이 된 이름이 아래로 밀려나지 않는다)
				assert_bool((c as Control).get_global_rect().grow(-4.0).encloses((l as Control).get_global_rect())).override_failure_message(
						"%s: text %s leaves card %s" % [lang, l.name, c.name]).is_true()
		var t0: int = Time.get_ticks_msec()
		while screen.is_animating() and Time.get_ticks_msec() - t0 < 5000:
			await get_tree().process_frame
			var now: Array = cards.get_children().map(func(c: Node) -> Rect2: return (c as Control).get_global_rect())
			assert_array(now).override_failure_message("%s: the cards moved while counting" % lang).is_equal(before)
			if now != before:
				break
		assert_str((screen.find_child("Coins", true, false).find_child("Value", true, false) as Label).text).is_equal(
				tr("core.ui.reward.coins").format({"n": 266}))
		var title: Rect2 = (screen.find_child("Title", true, false) as Control).get_global_rect()
		var stage: Rect2 = (screen.find_child("StageTitle", true, false) as Control).get_global_rect()
		var level: Rect2 = (screen.find_child("Level", true, false) as Control).get_global_rect()
		assert_bool(level.intersects(title) or level.intersects(stage)).is_false()
		assert_float(title.get_center().y).is_equal_approx(stage.get_center().y, 1.5)
		assert_float(title.get_center().y).is_equal_approx(level.get_center().y, 4.0)
		_sh.ui().close_modal(&"reward")
		await _sh.frames(2)
	_sh.services.localization.set_locale("ko")
