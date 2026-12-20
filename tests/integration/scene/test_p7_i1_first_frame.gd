extends GdUnitTestSuite
## (P7-I1 — Phase 7 단계 3, 결함 회귀 · 계획 ID 없음) 덮개 연출이 있는 전환에서 새 장면의 무거운 첫 일이 **덮개 안**에서 끝나는가 — headless 대리 판별
## (시간 값이 아니라 "그 일을 어느 틀에 했나" — 틀 번호).
## BUG-0097 메인 메뉴 → 월드맵 첫 틀 ~100 ms(M4): 덮개 트윈이 끝나 covered가 된 **그 틀** 안에서 S2 ~ S5(월드맵 화면 · 3D 지도 짓기)를 하고 걷기 트윈까지
##   시작했다 → 그 틀은 시작할 때 덮개가 덜 덮인 틀이라 측정에서 덮개 밖으로 셌고, 그 틀 끝의 첫 그리기(처음 쓰는 재질 셰이더 컴파일)도 같은 틀이었고,
##   걷기 트윈의 첫 걸음이 그 긴 틀 시간을 한꺼번에 받았다(메모 `PHASE7_NOTES_I1.md` 2절 — 창 탐침 표).
## 판정(틀마다 process_frame 첫머리에서 본 상태 — 그 앞 틀이 끝난 모습): ① 새 화면이 생긴 틀 > 덮개가 다 덮인 틀(덮인 채 시작한 틀에서 짓는다)
##   ② 걷기 시작(덮개 수준 < 1)은 마지막 무거운 틀(짓기 · 미리 그리기) 뒤 보통 틀 하나를 지나서 ③ 처음 들어갈 때 보코 상태 미리 그리기(BUG-0089 —
##   SceneManager 머리 주석 ③)는 짓는 틀과 **다른** 틀 · 다 덮인 동안에만 있고 걷기 전에 떨어지며 전환이 끝나면 남지 않는다 ④ 이미 그린 키면(두 번째
##   들어가기) 미리 그리기 없이 ①②. 되돌아가는 메인 메뉴도 ①②.
## 변이: SceneManager `_try_leave`의 "덮개를 다 덮은 그 틀에서는 떠나지 않는다"를 빼면 ①에서, `_after_build`가 바로 `_finish`하게 되돌리면 ②에서,
##   미리 그리기를 S5와 같은 틀에 붙이게 되돌리면 ③에서 실패한다. 고치기 전 코드(3ba4a955)에서 ①②③ 모두 실패(메모 5절).
## 덮개 길이 = 제품 값(transition_time_scale 1 — 시험 셸 기본 0은 예전 차례 그대로, 다른 시험의 틀 가정이 바뀌지 않는다).
## **실물**: 셸(main.tscn + App.boot · SceneManager · LoadingOverlay · UIManager) · 실제 W1 모듈 · 월드맵 화면 · CharacterStatusScreen 미리보기(실제 리그 · 자산).
## **대역**: TestServices(ShellFixture 기본 — FakeClock · InMemorySaveStorage · MemoryLogSink).
## 고치기 전 코드에서도 같은 판정이 돌도록 제품의 새 공개 함수(SceneManager.get_warmup_log 등)를 쓰지 않고 노드 이름 · 덮개 수준만 본다.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
## CharacterStatusScreen.WARMUP_NAME(제품 상수를 쓰지 않는다 — 위 머리 주석 끝)
const WARMUP_NAME: String = "StatusPreviewWarmup"
const MAP_SCREEN: StringName = &"world_map"
const MENU_SCREEN: StringName = &"main_menu"
const MAP_GROUP: StringName = &"world_map_3d"
const WAIT_MAX_MS: int = 20000

var _sh: ShellFixture = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})


func after_test() -> void:
	_sh.scenes().transition_time_scale = 0.0
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


## SceneManager의 덮개(LoadingOverlay — 셸 오버레이 루트의 그 스크립트 노드)
func _cover() -> Control:
	for n: Node in _sh.main.find_children("*", "Control", true, false):
		var sc: Script = n.get_script() as Script
		if sc != null and sc.resource_path == SceneManager.LOADING_OVERLAY_SCRIPT:
			return n as Control
	return null


## 덮개 수준 0(걷힘) ~ 1(다 덮임): 모양 전환 = 진행, 페이드(움직임 줄이기 · none) = 불투명도
static func _level(cover: Control) -> float:
	if StringName(cover.call(&"get_transition")) != &"fade":
		return float(cover.call(&"get_progress"))
	return cover.modulate.a


## 전환 하나를 시작하고(start) 끝날 때까지 틀마다 첫머리 상태를 적는다 — {f, covered, level, screen, map3d, warm(미리 그리기 instance id · 없으면 0)}
func _record(start: Callable) -> Array[Dictionary]:
	var sm: SceneManager = _sh.scenes()
	var cover: Control = _cover()
	var out: Array[Dictionary] = []
	assert_object(cover).override_failure_message("loading overlay not found").is_not_null()
	if cover == null:
		return out
	var r: Result = start.call() as Result
	assert_bool(r != null and r.ok).override_failure_message("the route was refused: %s" % str(r)).is_true()
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < WAIT_MAX_MS:
		await get_tree().process_frame
		var w: Node = _sh.main.find_child(WARMUP_NAME, true, false)
		out.append({"f": Engine.get_process_frames(), "covered": bool(cover.call(&"is_covered")), "level": _level(cover),
				"screen": _sh.ui().top_screen_id(), "map3d": get_tree().get_first_node_in_group(MAP_GROUP) != null,
				"warm": w.get_instance_id() if w != null else 0})
		if not sm.is_transitioning():
			break
	assert_bool(sm.is_transitioning()).override_failure_message("the transition did not finish").is_false()
	return out


## 기록 → 틀 번호들: covered(처음 다 덮인 것을 본 틀) · built(새 화면을 본 틀 — S5는 화면 교체를 그 자리에서 한다) · map3d(3D 지도를 본 틀 — 화면이
## _ready에서 미뤄 붙인다) · lift(그 뒤 덮개 수준이 1 아래로 내려간 것을 본 틀) · warm(미리 그리기를 본 틀들) · warm_levels(그때 덮개 수준) · warm_ids
static func _marks(rec: Array[Dictionary], screen: StringName) -> Dictionary:
	var m: Dictionary = {"covered": -1, "built": -1, "map3d": -1, "lift": -1, "warm": [], "warm_levels": [], "warm_ids": {}}
	for e: Dictionary in rec:
		var f: int = int(e["f"])
		if int(m["covered"]) < 0 and bool(e["covered"]):
			m["covered"] = f
		if int(m["built"]) < 0 and StringName(e["screen"]) == screen:
			m["built"] = f
		if int(m["map3d"]) < 0 and bool(e["map3d"]):
			m["map3d"] = f
		if int(m["built"]) >= 0 and int(m["lift"]) < 0 and float(e["level"]) < 1.0:
			m["lift"] = f
		if int(e["warm"]) != 0:
			(m["warm"] as Array).append(f)
			(m["warm_levels"] as Array).append(float(e["level"]))
			(m["warm_ids"] as Dictionary)[int(e["warm"])] = true
	return m


## ①② 공통 단언 — 이름 = 실패 글에 붙일 전환 이름
func _assert_order(name: String, m: Dictionary) -> void:
	var c: int = int(m["covered"])
	var b: int = int(m["built"])
	var l: int = int(m["lift"])
	assert_bool(c >= 0 and b >= 0 and l >= 0).override_failure_message("%s: incomplete record %s" % [name, str(m)]).is_true()
	assert_bool(b > c).override_failure_message(
			"%s: the new screen was built in the frame the cover finished covering (built seen at %d, covered seen at %d) - BUG-0097"
			% [name, b, c]).is_true()
	var heavy: int = maxi(b, int(m["map3d"]))                  # 3D 지도(그 첫 그리기)도 무거운 틀
	for wf: Variant in m["warm"]:
		heavy = maxi(heavy, int(wf))
	assert_bool(l >= heavy + 2).override_failure_message(
			"%s: the cover started lifting right after the heavy frame (last heavy seen at %d, lift seen at %d - needs one normal frame between)"
			% [name, heavy, l]).is_true()


## @test-id BUG-0097
## 메인 메뉴 → 월드맵(덮개 제품 길이): ① 월드맵 화면 · 3D 지도는 덮개가 다 덮인 틀 **다음** 틀에 짓는다 ② 덮개는 마지막 무거운 틀 뒤 보통 틀 하나를 지나 걷기
## 시작 ③ 처음 들어갈 때 보코 상태 미리 그리기가 짓는 틀과 다른 틀 · 다 덮인 동안에만 있었고 걷기 전에 떨어졌으며 전환이 끝난 뒤 남지 않는다.
## → 메인 메뉴로(①②) → 다시 월드맵 ④(이미 그린 키 — 미리 그리기 없음, ①②).
func test_world_map_is_built_and_first_drawn_under_the_cover() -> void:
	var s: AppServices = _sh.services
	_sh.scenes().transition_time_scale = 1.0
	# 메인 메뉴 → 월드맵(처음)
	var rec: Array[Dictionary] = await _record(s.game.open_world_map)
	var m: Dictionary = _marks(rec, MAP_SCREEN)
	_assert_order("main->map", m)
	assert_int(int(m["map3d"])).override_failure_message("main->map: the 3D map never appeared").is_greater(0)
	var warm: Array = m["warm"]
	assert_int(warm.size()).override_failure_message("main->map: the status preview was not drawn under the cover (BUG-0089 warm-up) %s" % str(m)).is_greater(0)
	if not warm.is_empty():
		assert_bool(int(warm[0]) > int(m["built"])).override_failure_message(
				"main->map: the warm-up was drawn in the same frame as the world map's first draw (warm seen at %d, built seen at %d)"
				% [int(warm[0]), int(m["built"])]).is_true()
		for lv: Variant in m["warm_levels"]:
			assert_float(float(lv)).override_failure_message("main->map: the warm-up existed while the cover was not full").is_equal(1.0)
		assert_bool(int(warm[warm.size() - 1]) < int(m["lift"])).override_failure_message(
				"main->map: the warm-up was still there when the cover started lifting").is_true()
	await _sh.frames(2)
	assert_object(_sh.main.find_child(WARMUP_NAME, true, false)).override_failure_message("the warm-up stayed after the transition").is_null()
	for wid: Variant in (m["warm_ids"] as Dictionary).keys():
		assert_bool(is_instance_id_valid(int(wid))).override_failure_message("the warm-up node was not freed").is_false()
	# 월드맵 → 메인 메뉴
	var back: Dictionary = _marks(await _record(s.game.back_to_main_menu), MENU_SCREEN)
	_assert_order("map->main", back)
	assert_int((back["warm"] as Array).size()).override_failure_message("map->main drew a warm-up").is_equal(0)
	# 메인 메뉴 → 월드맵(두 번째 — 이 앱에서 이미 그린 키)
	var again: Dictionary = _marks(await _record(s.game.open_world_map), MAP_SCREEN)
	_assert_order("main->map again", again)
	assert_int((again["warm"] as Array).size()).override_failure_message(
			"main->map again: drew the warm-up again although its keys were already warmed").is_equal(0)
