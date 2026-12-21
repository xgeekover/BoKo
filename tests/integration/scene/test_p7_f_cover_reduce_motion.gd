extends GdUnitTestSuite
## (P7-F — Phase 7 단계 6, 결함 회귀 · 계획 ID 없음) BUG-0100: 움직임 줄이기(설정 `accessibility.reduce_motion` — UX-R20 · UI_UX_SPEC §7.7)가 장면 전환
## 덮개에 닿는가 — **셸 경로**(GameManager → SceneManager.request() → 제품 덮개 LoadingOverlay)로 본다. 덮개를 손으로 세우지 않는다(옛 `test_menu_p4`는
## 덮개에 set_transition을 바로 불러 이 길을 지나지 않았다).
## 판정 = **그린 모양**(틀마다 첫머리에서 본 덮개 — get_drawn_style · 진행 · 불투명도): 움직임 줄이기면 전환 내내 페이드(하늘색 판 + 불투명도)이고 모양 진행
##   (구름 띠 · 타일)이 한 번도 0을 넘지 않는다. 대조(같은 시험 안): 움직임 줄이기 끔이면 같은 길이 구름 닦기로 덮는다(판별력).
## 덮인 채 설정이 바뀌는 경우(짝 시험): 걷기부터 새 모양 — 구름으로 덮인 뒤 켜면 페이드로 걷고, 페이드로 덮인 뒤 끄면 그대로 페이드로 걷는다(덮개 규칙).
## 덮거나 걷는 **도중** 바뀌면 그 덮기는 시작한 모양으로 끝까지 그린다(덮개 단위 짝 시험 — 그리기 함수 호출 수).
## 고치기 전 코드(`ac7d1001`)에서 BUG-0100 시험은 "drawn styles [cloud_wipe, fade]"로 실패한다(메모 `PHASE7_NOTES_F.md` 2절).
## **실물**: 셸(main.tscn + App.boot · SceneManager · LoadingOverlay · UIManager) · 실제 W1 모듈(월드맵 · 허브 · 스테이지 s01) · SettingsService.
## **대역**: TestServices(ShellFixture 기본 — FakeClock · InMemorySaveStorage · MemoryLogSink). 덮개 길이 = 제품 값(transition_time_scale 1).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const OVERLAY_SCRIPT: String = "res://presentation/ui/overlays/loading_overlay.gd"
const W1: StringName = &"adventure_island"
const S01: StringName = &"adventure_island.s01"
const WAIT_MAX_MS: int = 30000


## 덮개 그리기 함수 호출을 세는 덮개(덮개 단위 짝 시험 — 제품 스크립트를 그대로 잇는다)
class CountingCover:
	extends "res://presentation/ui/overlays/loading_overlay.gd"
	var cloud_draws: int = 0
	var tile_draws: int = 0

	func _draw_cloud(area: Rect2) -> void:
		cloud_draws += 1
		super(area)

	func _draw_tiles(area: Rect2) -> void:
		tile_draws += 1
		super(area)


var _sh: ShellFixture = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})


func after_test() -> void:
	_sh.scenes().transition_time_scale = 0.0
	_sh.services.settings.set_value(&"accessibility", &"reduce_motion", false)
	if _sh.services.stage_manager != null:
		_sh.services.stage_manager.close_stage()
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


## SceneManager의 덮개(LoadingOverlay — 셸 오버레이 루트의 그 스크립트 노드)
func _cover() -> Control:
	for n: Node in _sh.main.find_children("*", "Control", true, false):
		var sc: Script = n.get_script() as Script
		if sc != null and sc.resource_path == OVERLAY_SCRIPT:
			return n as Control
	return null


## 덮개가 지금 그리는 모양 — get_drawn_style(고친 덮개). 고치기 전 덮개에도 같은 판정이 돌도록 없으면 하늘색 판이 보이면 fade, 아니면 get_transition
## (고치기 전 그리기는 그때그때 get_transition을 물었다)
static func _drawn(cover: Control) -> StringName:
	if cover.has_method(&"get_drawn_style"):
		return StringName(cover.call(&"get_drawn_style"))
	var fill: ColorRect = cover.get(&"_fill") as ColorRect
	return &"fade" if fill != null and fill.visible else StringName(cover.call(&"get_transition"))


func _set_reduce_motion(on: bool) -> void:
	assert_bool(_sh.services.settings.set_value(&"accessibility", &"reduce_motion", on).ok).is_true()


## 전환 하나를 시작하고(start — Result를 돌려주는 GameManager 호출) 끝날 때까지 틀마다 첫머리에서 덮개를 본다.
## 기록 = {visible, covered, style(get_transition), drawn(get_drawn_style), progress, alpha}. on_covered(있으면) = 처음 다 덮인 것을 본 틀에 한 번 부른다
func _record(start: Callable, on_covered: Callable = Callable()) -> Array[Dictionary]:
	var sm: SceneManager = _sh.scenes()
	var cover: Control = _cover()
	var out: Array[Dictionary] = []
	assert_object(cover).override_failure_message("loading overlay not found").is_not_null()
	if cover == null:
		return out
	var r: Result = start.call() as Result
	assert_bool(r != null and r.ok).override_failure_message("the route was refused: %s" % str(r)).is_true()
	var fired: bool = false
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < WAIT_MAX_MS:
		await get_tree().process_frame
		var e: Dictionary = {"visible": cover.visible, "covered": bool(cover.call(&"is_covered")),
				"style": StringName(cover.call(&"get_transition")), "drawn": _drawn(cover),
				"progress": float(cover.call(&"get_progress")), "alpha": cover.modulate.a, "after": fired}
		out.append(e)
		if bool(e["covered"]) and not fired and on_covered.is_valid():
			fired = true
			on_covered.call()
		if not sm.is_transitioning() and not cover.visible:
			break
	assert_bool(sm.is_transitioning()).override_failure_message("the transition did not finish").is_false()
	return out


## 기록 요약: drawn = 덮개가 보이는 틀에서 그린 모양들 · max_progress · max_alpha · covered(다 덮인 틀을 봄) · after_* = on_covered 뒤 틀만 —
## after_lift_drawn = 그 가운데 **걷는 틀**(불투명 < 1 또는 모양 진행 0 ~ 1 사이)에서 그린 모양 · after_partial_progress = 모양 진행이 0과 1 사이인 틀 수
## (다 덮인 채 기다리는 틀은 어느 모양이든 화면 전체 하늘색이라 걷기 판정에서 뺀다)
static func _summary(rec: Array[Dictionary]) -> Dictionary:
	var m: Dictionary = {"drawn": {}, "max_progress": 0.0, "max_alpha": 0.0, "covered": false, "frames": rec.size(),
			"after_lift_drawn": {}, "after_lift_frames": 0, "after_partial_progress": 0, "after_styles": {}}
	for e: Dictionary in rec:
		if bool(e["covered"]):
			m["covered"] = true
		if not bool(e["visible"]):
			continue
		(m["drawn"] as Dictionary)[String(e["drawn"])] = true
		m["max_progress"] = maxf(float(m["max_progress"]), float(e["progress"]))
		m["max_alpha"] = maxf(float(m["max_alpha"]), float(e["alpha"]))
		if not bool(e["after"]):
			continue
		(m["after_styles"] as Dictionary)[String(e["style"])] = true
		var p: float = float(e["progress"])
		var partial: bool = p > 0.0 and p < 1.0
		if partial:
			m["after_partial_progress"] = int(m["after_partial_progress"]) + 1
		if partial or float(e["alpha"]) < 1.0:
			(m["after_lift_drawn"] as Dictionary)[String(e["drawn"])] = true
			m["after_lift_frames"] = int(m["after_lift_frames"]) + 1
	return m


## 움직임 줄이기 전환 하나의 단언 — 덮개가 실제로 덮었고(불투명 1까지) 그린 모양은 페이드뿐 · 모양 진행 0
func _assert_fade(name: String, m: Dictionary) -> void:
	assert_bool(bool(m["covered"])).override_failure_message("%s: the cover never covered %s" % [name, str(m)]).is_true()
	assert_array((m["drawn"] as Dictionary).keys()).override_failure_message(
			"%s: reduce motion is on but the scene cover drew %s (UX-R20 wants a fade only) - BUG-0100" % [name, str((m["drawn"] as Dictionary).keys())]) \
			.contains_exactly(["fade"])
	assert_float(float(m["max_progress"])).override_failure_message(
			"%s: a wipe/tile progress was drawn (%s) under reduce motion - BUG-0100" % [name, str(m["max_progress"])]).is_equal(0.0)
	assert_float(float(m["max_alpha"])).override_failure_message("%s: the fade never reached full cover" % name).is_equal(1.0)


## @test-id BUG-0100
## 셸 경로: 움직임 줄이기 끔(대조) 메인 → 월드맵 = 구름 닦기를 그린다 → 메인으로 → 켬 → 메인 → 월드맵(cloud_wipe 길) · 월드맵 → 허브 · 허브 → 퍼즐
## (tile_flip 길) 모두 페이드만 그린다(모양 진행 0 · 불투명 1까지 덮음).
func test_reduce_motion_turns_every_scene_cover_into_a_fade() -> void:
	var s: AppServices = _sh.services
	_sh.scenes().transition_time_scale = 1.0
	# 대조: 움직임 줄이기 끔 — 같은 길이 구름으로 덮는다(이 시험의 판별력)
	_set_reduce_motion(false)
	var plain: Dictionary = _summary(await _record(s.game.open_world_map))
	assert_bool((plain["drawn"] as Dictionary).has("cloud_wipe")).override_failure_message(
			"control: main->map without reduce motion did not draw the cloud wipe %s" % str(plain)).is_true()
	assert_float(float(plain["max_progress"])).override_failure_message("control: no wipe progress").is_greater(0.0)
	await _sh.idle()
	await _record(s.game.back_to_main_menu)
	await _sh.idle()
	# 움직임 줄이기 켬
	_set_reduce_motion(true)
	_assert_fade("main->map", _summary(await _record(s.game.open_world_map)))
	await _sh.idle()
	_assert_fade("map->hub", _summary(await _record(s.game.enter_world.bind(W1))))
	await _sh.idle()
	assert_int(s.game.get_state()).is_equal(GameState.Flow.HUB)
	var to_puzzle: Array[Dictionary] = await _record(s.game.enter_stage.bind(S01))
	await _sh.idle()
	assert_int(s.game.get_state()).is_equal(GameState.Flow.PUZZLE)
	var cur: Route = _sh.scenes().get_current_route()
	assert_str(String(cur.transition)).override_failure_message("hub->puzzle is not the tile flip route").is_equal("tile_flip")
	_assert_fade("hub->puzzle", _summary(to_puzzle))


## (BUG-0100 짝 — 태그 없음) 덮인 채 설정이 바뀌면 걷기부터 새 모양:
## ① 끔으로 시작(구름으로 덮음) → 다 덮인 틀에 켬 → 덮개 모양 = fade · 걷기는 페이드(모양 진행이 1에서 0으로 바로 · 중간 값 0틀)
## ② 켬으로 시작(페이드로 덮음) → 다 덮인 틀에 끔 → 덮개 모양 = cloud_wipe로 돌아오지만 걷기는 페이드 그대로(페이드로 덮였으면 페이드 — 덮개 규칙).
func test_reduce_motion_changed_while_covered_applies_from_the_uncover() -> void:
	var s: AppServices = _sh.services
	_sh.scenes().transition_time_scale = 1.0
	_set_reduce_motion(false)
	var one: Dictionary = _summary(await _record(s.game.open_world_map, _set_reduce_motion.bind(true)))
	assert_bool((one["drawn"] as Dictionary).has("cloud_wipe")).override_failure_message("① did not cover with the cloud wipe %s" % str(one)).is_true()
	assert_array((one["after_styles"] as Dictionary).keys()).override_failure_message(
			"① turning reduce motion on while covered did not reach the cover %s - BUG-0100" % str(one)).contains_exactly(["fade"])
	assert_int(int(one["after_lift_frames"])).override_failure_message("① no uncover frame was seen %s" % str(one)).is_greater(0)
	assert_array((one["after_lift_drawn"] as Dictionary).keys()).override_failure_message(
			"① the uncover after turning reduce motion on was not a fade %s" % str(one)).contains_exactly(["fade"])
	assert_int(int(one["after_partial_progress"])).override_failure_message("① the uncover still drew the cloud band").is_equal(0)
	await _sh.idle()
	await _record(s.game.back_to_main_menu)
	await _sh.idle()
	_set_reduce_motion(true)
	var two: Dictionary = _summary(await _record(s.game.open_world_map, _set_reduce_motion.bind(false)))
	assert_array((two["after_styles"] as Dictionary).keys()).override_failure_message(
			"② turning reduce motion off while covered did not reach the cover %s" % str(two)).contains_exactly(["cloud_wipe"])
	_assert_fade("② (covered with a fade, uncovered with a fade)", two)


## (BUG-0100 짝 — 태그 없음, 덮개 단위) 덮는 **도중**에 움직임 줄이기가 켜져도 그 덮기는 시작한 모양(구름)으로 끝까지 그린다 — 고치기 전에는 그리기가
## 지금 모양(페이드)을 다시 물어 덮개가 보이지 않았다(구름 그리기 0번). 다음 걷기는 페이드.
func test_a_cover_in_progress_keeps_drawing_its_style() -> void:
	var cover := CountingCover.new()
	add_child(cover)
	await _sh.frames(1)
	cover.set_transition(&"cloud_wipe", false)
	cover.cover(0.5)
	var t0: int = Time.get_ticks_msec()
	while cover.get_progress() <= 0.05 and Time.get_ticks_msec() - t0 < 5000:
		await get_tree().process_frame
	assert_float(cover.get_progress()).override_failure_message("the wipe did not start").is_greater(0.0)
	cover.set_transition(&"cloud_wipe", true)                    # 덮는 도중 움직임 줄이기 켬
	assert_str(String(cover.get_transition())).is_equal("fade")
	var before: int = cover.cloud_draws
	await _sh.frames(3)
	assert_bool(cover.get_progress() < 1.0).override_failure_message("the wipe ended before the check - make the cover longer").is_true()
	assert_str(String(_drawn(cover))).is_equal("cloud_wipe")
	assert_int(cover.cloud_draws - before).override_failure_message(
			"the cover in progress stopped drawing its cloud band after reduce motion turned on (invisible cover)").is_greater(0)
	t0 = Time.get_ticks_msec()
	while not cover.is_covered() and Time.get_ticks_msec() - t0 < 5000:
		await get_tree().process_frame
	assert_bool(cover.is_covered()).is_true()
	var uncovered: Array[bool] = [false]
	cover.uncovered.connect(func() -> void: uncovered[0] = true)
	cover.uncover(0.3)
	await _sh.frames(2)
	assert_str(String(_drawn(cover))).override_failure_message("the next uncover is not a fade").is_equal("fade")
	assert_float(cover.get_progress()).is_equal(0.0)
	t0 = Time.get_ticks_msec()
	while not uncovered[0] and Time.get_ticks_msec() - t0 < 5000:
		await get_tree().process_frame
	assert_bool(uncovered[0]).is_true()
	cover.queue_free()
