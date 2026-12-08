extends GdUnitTestSuite
## (P4-FP 단계 6 — CR-FH-1 · Queen D-088, 계획 ID 없음) 보석 = 덤불·받침대 둥지에 박힌 결정 + 손 말풍선(P4-FH RB-14 · GAME_DESIGN R2-013 차별 요소).
## **보석을 주우면 결정과 손 말풍선만 날아가고 둥지(덤불·받침대)는 칸에 남는다** — 실제 셸 + 실제 W1 s03(보석 줍기) ★3 실행 뒤 **그려진 노드**(보이는 메시·
## 그 메시의 정점 색)로 본다. 처음 자리로(reset — sync_to)면 결정·말풍선이 돌아온다. 움직임 줄이기도 같은 끝 모양.
## **실물**: 셸 전부·W1 모듈·StageManager·ExecutionController·BoardPresenter·EntityView·ProceduralAssetLibrary(FH 생성기 piece_gem). **대역**: TestServices.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const W1: StringName = &"adventure_island"
const S03: StringName = &"adventure_island.s03"

var _p: P4Shell = null


func before_test() -> void:
	_p = P4Shell.new()
	await _p.open(self)
	_p.set_speed(3.0)


func after_test() -> void:
	_p.set_speed(1.0)
	_p.services().settings.set_value(&"accessibility", &"reduce_motion", false)
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


func _enter_s03() -> bool:
	var data: SaveData = _p.services().save.get_data()
	for sid: String in ["adventure_island.s01", "adventure_island.s02"]:
		data.stages[sid] = {"completed": true, "best_stars": 3, "attempts": 1}
	_p.services().progression.mark_world_entered(W1)
	_p.mark_stage_guides_seen(S03)
	if not _p.game().open_test_scene(ShellFixture.TEST_SCENE).ok:
		return false
	await _p.idle()
	return await _p.enter_stage(S03, _p.reference_program(S03))


func _gems() -> Array[EntityView]:
	var out: Array[EntityView] = []
	for n: Node in _p.presenter().find_children("Entity_*", "EntityView", true, false):
		if (n as EntityView).entity_type == &"gem":
			out.append(n as EntityView)
	return out


## 그 엔티티 아래 지금 보이는 메시의 정점 색 집합(그려지는 것)
static func _visible_colors(ev: EntityView) -> Array[Color]:
	var out: Array[Color] = []
	for n: Node in ev.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.name == "HighlightRing" or not mi.is_visible_in_tree() or mi.mesh == null:
			continue
		var cols: PackedColorArray = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		for c: Color in cols:
			if not out.any(func(o: Color) -> bool: return o.is_equal_approx(c)):
				out.append(c)
	return out


static func _has_color(cols: Array[Color], want: Color) -> bool:
	return cols.any(func(c: Color) -> bool: return absf(c.r - want.r) < 0.01 and absf(c.g - want.g) < 0.01 and absf(c.b - want.b) < 0.01)


## 주운 뒤: 엔티티는 보이고(둥지) · 그려진 색에 결정(GEM_COLOR 둘)·손 말풍선(HAND_CUE 셋) 없음 · 그 밖 색(둥지 — 월드 팔레트 잎·돌)은 있음
func _check_after_collect(where: String) -> void:
	var lifted: Array[Color] = [LowPolyPuzzle.GEM_COLOR, LowPolyPuzzle.GEM_COLOR.darkened(0.2), LowPolyPuzzle.HAND_CUE_EDGE,
			LowPolyPuzzle.HAND_CUE_BUBBLE, LowPolyPuzzle.HAND_CUE_HAND]
	for ev: EntityView in _gems():
		assert_bool(ev.collected).override_failure_message("%s %s was not collected" % [where, ev.entity_id]).is_true()
		var cols: Array[Color] = _visible_colors(ev)
		assert_bool(ev.is_visible_in_tree()).override_failure_message("%s %s: the whole gem vanished (nest too)" % [where, ev.entity_id]).is_true()
		assert_bool(cols.is_empty()).override_failure_message("%s %s: nothing drawn after collecting" % [where, ev.entity_id]).is_false()
		assert_bool(_has_color(cols, LowPolyPuzzle.GEM_COLOR)).override_failure_message("%s %s: the crystal is still drawn" % [where, ev.entity_id]).is_false()
		assert_bool(_has_color(cols, LowPolyPuzzle.HAND_CUE_HAND)).override_failure_message("%s %s: the hand cue is still drawn" % [where, ev.entity_id]).is_false()
		var nest: Array[Color] = cols.filter(func(c: Color) -> bool: return not _has_color(lifted, c))
		assert_bool(nest.is_empty()).override_failure_message("%s %s: the nest is not drawn (colors %s)" % [where, ev.entity_id, str(cols)]).is_false()


## ★3 실행으로 보석을 모두 주움 → 결정·손 말풍선 안 보임 · 둥지는 보임 / 처음 자리로 → 결정·손 말풍선 다시 보임
func test_cr_fh_1_collecting_a_gem_leaves_its_nest() -> void:
	assert_bool(await _enter_s03()).override_failure_message(str(_p.transitions)).is_true()
	var gems: Array[EntityView] = _gems()
	assert_int(gems.size()).override_failure_message("s03 has no gem").is_greater(0)
	for ev: EntityView in gems:
		var cols: Array[Color] = _visible_colors(ev)
		assert_bool(_has_color(cols, LowPolyPuzzle.GEM_COLOR) and _has_color(cols, LowPolyPuzzle.HAND_CUE_HAND)).is_true()
	_p.press_run()
	assert_bool(await _p.wait_state(ExecutionController.State.SUCCEEDED)).is_true()
	await _p.sh.frames(3)
	_check_after_collect("run")
	_p.controller().reset()
	await _p.sh.frames(3)
	for ev2: EntityView in _gems():
		var cols2: Array[Color] = _visible_colors(ev2)
		assert_bool(_has_color(cols2, LowPolyPuzzle.GEM_COLOR) and _has_color(cols2, LowPolyPuzzle.HAND_CUE_HAND)) \
				.override_failure_message("reset did not bring the crystal back (%s)" % ev2.entity_id).is_true()


## 움직임 줄이기(떠오르지 않고 박자 끝에 사라짐)도 끝 모양 같음 — 둥지는 남는다
func test_cr_fh_1_reduce_motion_leaves_the_nest_too() -> void:
	_p.services().settings.set_value(&"accessibility", &"reduce_motion", true)
	assert_bool(await _enter_s03()).is_true()
	_p.press_run()
	assert_bool(await _p.wait_state(ExecutionController.State.SUCCEEDED)).is_true()
	await _p.sh.frames(3)
	_check_after_collect("reduce_motion")
