extends GdUnitTestSuite
## (Core PATCH 0.2.1 — P5-F1 · CD-1 기존 결함, 계획 ID 없음) 스테이지를 열 때 팔레트 `preset_variables`가 프로그램에 선언된다
## (StageManager._restore_program — 빈 프로그램 = ProgramModel.empty(preset_variables), CODING_ENGINE §3.9 · DATA_MODEL §7.6 프리셋 규칙 줄):
##   ① 초안·시작 프로그램이 없으면 빈 프로그램에 프리셋(이름·처음 값 그대로) ② 초안에 같은 variable_id 선언이 없으면 끝에 더함 — 아이 블록·순서 그대로
##   ③ 같은 id 선언이 있으면 그 선언 그대로(옛 초안 호환 — 아이 것을 덮지 않는다) ④ 시작 프로그램도 ②와 같다 ⑤ 열기만 하고 닫으면 초안을 쓰지 않는다
##   (더한 선언은 편집이 아니다) ⑥ 프리셋 변수는 지울 수 없다(편집 문맥 — ED-VAR locked).
## 실제 셸 경로(그려진 변수 띠·켜진 변수 타일·W4 s05를 누르기만으로 풀기)는 tests/integration/ui/test_p5_f1_chip_tap_target.gd.
## 대역: InMemoryModuleSource(Mock 모듈) · flow_test_support StubSave.

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const PRESET: Dictionary = {"variable_id": "v1", "label_key": "core.var.fuel", "initial": 3}

var _registry: WorldRegistry
var _save: Support.StubSave
var _sm: StageManager


func before_test() -> void:
	var src := InMemoryModuleSource.new()
	src.add_module("alpha_world", {"stages": 2})
	for local: String in ["s01", "s02"]:
		var st: Dictionary = src.get_json("alpha_world", "stages/%s.json" % local)
		st["palette"] = {"blocks": ["move_forward", "variable_set", "value_variable", "value_number"], "preset_variables": [PRESET]}
		if local == "s02":
			st["starter_program"] = _program([{"node_id": "n1", "block_id": "move_forward", "locked": true}], [], 2)
		src.put_json("alpha_world", "stages/%s.json" % local, st)
	var b: Dictionary = Support.boot([src])
	_registry = b["registry"]
	_save = Support.StubSave.new()
	_save.data = {"progress": {"stages": {"alpha_world.s01": {"completed": true}}}}
	_sm = StageManager.new(_registry, null, null, _save, null, null, null, null, Support.tracked_logger())


func after_test() -> void:
	Support.assert_no_unexpected_errors(self)


static func _program(main: Array, variables: Array, seq: int) -> Dictionary:
	return {"format": "boko.program", "schema_version": 1, "next_node_seq": seq, "variables": variables, "functions": [], "main": main}


static func _vars(p: ProgramModel) -> Array:
	var out: Array = []
	for v: VariableDecl in p.get_variables():
		out.append(v.to_dict())
	return out


## ① 초안·시작 프로그램 없음 → 빈 프로그램 = 프리셋 선언(이름·처음 값 그대로)
func test_empty_program_declares_palette_presets() -> void:
	var s: StageSession = _sm.open_stage(&"alpha_world.s01").value
	assert_array(_vars(s.get_program())).is_equal([PRESET])
	assert_dict(s.get_program().to_dict()).is_equal(ProgramModel.empty([VariableDecl.from_dict(PRESET).value] as Array[VariableDecl]).to_dict())
	assert_int(s.get_program().get_main().size()).is_equal(0)


## ② 초안에 프리셋 선언이 없으면 끝에 더한다 — 아이 블록·아이가 만든 변수(v2)·next_node_seq 그대로
func test_draft_without_preset_gets_it_appended() -> void:
	var mine: Dictionary = {"variable_id": "v2", "label_key": "core.var.preset_a", "initial": 0}
	var main: Array = [{"node_id": "n4", "block_id": "move_forward", "params": {"steps": 2}}]
	_save.drafts[&"alpha_world.s01"] = _program(main, [mine], 5)
	var p: ProgramModel = (_sm.open_stage(&"alpha_world.s01").value as StageSession).get_program()
	assert_array(_vars(p)).is_equal([mine, PRESET])
	var d: Dictionary = p.to_dict()
	assert_array(d["main"] as Array).is_equal(main)
	assert_int(int(d["next_node_seq"])).is_equal(5)


## ③ 같은 variable_id 선언이 있으면 그대로(아이 것 — 처음 값·이름을 덮지 않는다)
func test_draft_with_same_id_is_kept_as_is() -> void:
	var old: Dictionary = {"variable_id": "v1", "label_key": "core.var.preset_b", "initial": 0}
	_save.drafts[&"alpha_world.s01"] = _program([], [old], 1)
	var p: ProgramModel = (_sm.open_stage(&"alpha_world.s01").value as StageSession).get_program()
	assert_array(_vars(p)).is_equal([old])


## ④ 시작 프로그램(잠긴 블록)에도 같은 규칙 — 잠김·블록 그대로 + 프리셋
func test_starter_program_gets_presets() -> void:
	var p: ProgramModel = (_sm.open_stage(&"alpha_world.s02").value as StageSession).get_program()
	assert_array(_vars(p)).is_equal([PRESET])
	assert_int(p.get_main().size()).is_equal(1)
	assert_bool(p.get_main()[0].locked).is_true()


## ⑤ 열고 아무것도 안 바꾸고 닫으면 초안을 쓰지 않는다(더한 선언은 편집 기록이 아니다) — 옛 초안도 그대로 둔다
func test_opening_and_leaving_writes_no_draft() -> void:
	_sm.open_stage(&"alpha_world.s01")
	_sm.close_stage(&"leave")
	assert_array(_save.calls).is_empty()
	var old: Dictionary = _program([], [], 1)
	_save.drafts[&"alpha_world.s01"] = old.duplicate(true)
	_sm.open_stage(&"alpha_world.s01")
	_sm.close_stage(&"leave")
	assert_array(_save.calls).is_empty()
	assert_dict(_save.drafts[&"alpha_world.s01"]).is_equal(old)


## ⑥ 편집 문맥(팔레트)을 주면 프리셋 변수는 지울 수 없다(CODING_ENGINE ED-VAR — locked), 아이가 만든 변수는 지울 수 있다
func test_preset_variable_is_locked_in_the_editor_context() -> void:
	var s: StageSession = _sm.open_stage(&"alpha_world.s01").value
	var p: ProgramModel = s.get_program()
	p.set_edit_context(null, s.get_palette(), null)
	assert_bool(p.apply(EditOp.remove_variable("v1")).has_error_code(&"locked")).is_true()
	var made: Result = p.apply(EditOp.declare_variable("core.var.preset_a", 0))
	assert_bool(made.ok).is_true()
	assert_bool(p.apply(EditOp.remove_variable(String(made.value))).ok).is_true()


## 순수 함수: 원본을 바꾸지 않고, variables가 배열이 아니면 손대지 않는다(꼴 오류는 검증기 몫)
func test_with_preset_variables_is_pure() -> void:
	var presets: Array[VariableDecl] = [VariableDecl.from_dict(PRESET).value]
	var src: Dictionary = _program([], [], 1)
	var out: Dictionary = StageManager.with_preset_variables(src, presets)
	assert_array(src["variables"] as Array).is_empty()
	assert_array(out["variables"] as Array).is_equal([PRESET])
	var odd: Dictionary = {"format": "boko.program", "variables": "nope"}
	assert_dict(StageManager.with_preset_variables(odd, presets)).is_equal(odd)
	assert_dict(StageManager.with_preset_variables(src, [] as Array[VariableDecl])).is_equal(src)
