extends GdUnitTestSuite
## CODING_ENGINE §13.2 ProgramModel — PM-T01~T26(P3-A): 편집 연산(EditOp 14종)·되돌리기·드롭 대상·삽입 커서·자동 채움·초안 복구.
## 실물: 실제 blocks.json 레지스트리 · DATA_MODEL §5.1·§5.4 예시(tests/fixtures/programs). 대역: ProgramBuilder(입력 AST 도우미).

const P := preload("res://tests/support/program_builder.gd")   # ProgramBuilder — class_name은 상수 식이 아니라 preload
const BLOCKS_PATH: String = "res://core/data/blocks/blocks.json"
const DM_5_1: String = "res://tests/fixtures/programs/dm_5_1_example.json"
const DM_5_4: String = "res://tests/fixtures/programs/dm_5_4_functions_variables.json"

var _reg: BlockRegistry = null


func before() -> void:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(BLOCKS_PATH))).is_equal(OK)
	_reg = BlockRegistry.new(CoreInfo.core_version())
	assert_bool(_reg.register_catalog(j.data).ok).is_true()
	_reg.freeze()


func after() -> void:
	_reg = null


func _json(path: String) -> Dictionary:
	var j := JSON.new()
	assert_int(j.parse(FileAccess.get_file_as_string(path))).override_failure_message(path).is_equal(OK)
	return j.data


## 편집 문맥(레지스트리 + 선택 팔레트)이 붙은 모델
func _model(d: Dictionary, palette: Dictionary = {}) -> ProgramModel:
	var m: ProgramModel = P.program(d)
	assert_object(m).is_not_null()
	m.set_edit_context(_reg, _palette(palette) if not palette.is_empty() else null, ExecutionLimits.core_defaults())
	return m


func _empty() -> ProgramModel:
	var m: ProgramModel = ProgramModel.empty()
	m.set_edit_context(_reg, null, ExecutionLimits.core_defaults())
	return m


func _palette(d: Dictionary) -> PaletteSpec:
	var r: Result = PaletteSpec.from_dict(d)
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	return r.value


static func _at(parent_id: String, slot: String, index: int) -> SlotAddress:
	var a := SlotAddress.new()
	a.parent_id = parent_id
	a.slot = StringName(slot)
	a.index = index
	return a


static func _ins(block_id: String, at: SlotAddress, params: Dictionary = {}) -> EditOp:
	var t: Dictionary = {"block_id": block_id}
	if not params.is_empty():
		t["params"] = params
	return EditOp.insert_node(t, at)


func _ok(m: ProgramModel, op: EditOp) -> Variant:
	var r: Result = m.apply(op)
	assert_bool(r.ok).override_failure_message("%s %s" % [String(op.kind), str(r.to_dict())]).is_true()
	return r.value


func _fails(m: ProgramModel, op: EditOp, code: String) -> Result:
	var before: String = JSON.stringify(m.to_dict(), "", true)
	var r: Result = m.apply(op)
	assert_bool(r.ok).override_failure_message("%s should fail with %s" % [String(op.kind), code]).is_false()
	assert_str(String(r.error.code) if r.error != null else "").is_equal(code)
	assert_str(JSON.stringify(m.to_dict(), "", true)).override_failure_message("unchanged after %s" % code).is_equal(before)
	return r


static func _main_ids(m: ProgramModel) -> Array[String]:
	var out: Array[String] = []
	for n: ProgramNode in m.get_main():
		out.append(n.node_id)
	return out


static func _addr(a: SlotAddress) -> String:
	return "%s/%s/%d" % [a.parent_id, String(a.slot), a.index] if a != null else "null"


static func _canon(d: Variant) -> String:
	return JSON.stringify(d, "", true)


## @test-id PM-T01
func test_spec_example_round_trip() -> void:
	var src: Dictionary = _json(DM_5_1)
	var r: Result = ProgramModel.from_dict(src)
	assert_bool(r.ok).is_true()
	assert_array(r.warnings).is_empty()
	var m: ProgramModel = r.value
	assert_dict(m.to_dict()).is_equal(src)
	assert_str(_canon(m.to_dict())).is_equal(_canon(src))
	assert_int(m.node_count()).is_equal(5)
	assert_str(_addr(m.address_of("n5"))).is_equal("n4/body/0")


## @test-id PM-T02
func test_functions_variables_round_trip() -> void:
	var src: Dictionary = _json(DM_5_4)
	var r: Result = ProgramModel.from_dict(src)
	assert_bool(r.ok).is_true()
	var m: ProgramModel = r.value
	assert_dict(m.to_dict()).is_equal(src)
	assert_int(m.get_functions().size()).is_equal(1)
	assert_int(m.get_variables().size()).is_equal(1)
	assert_str(m.get_variables()[0].label_key).is_equal("core.var.fuel")
	assert_str(String(m.find_node("n11").block_id)).is_equal("value_variable")
	assert_str(_addr(m.address_of("n11"))).is_equal("n10/input:count/-1")
	# 왕복한 모델을 다시 왕복해도 같다
	assert_dict((ProgramModel.from_dict(m.to_dict()).value as ProgramModel).to_dict()).is_equal(src)


## @test-id PM-T03
func test_insert_assigns_sequential_ids() -> void:
	var m: ProgramModel = _empty()
	var got: Array[String] = []
	for b: String in ["move_forward", "turn_right", "jump"]:
		got.append(String(_ok(m, _ins(b, m.get_cursor()))))
	assert_array(got).is_equal(["n1", "n2", "n3"])
	assert_array(_main_ids(m)).is_equal(["n1", "n2", "n3"])
	assert_int(int(m.to_dict()["next_node_seq"])).is_equal(4)
	assert_int(int(m.to_dict()["main"][0]["params"]["steps"])).is_equal(1)     # 숫자 칸 = 블록 기본값(§3.6)


## @test-id PM-T04
func test_ids_never_reused_after_delete() -> void:
	var m: ProgramModel = _empty()
	_ok(m, _ins("move_forward", _at("", "main", 0)))
	_ok(m, _ins("jump", _at("", "main", 1)))
	_ok(m, EditOp.remove_node("n2"))
	assert_array(_main_ids(m)).is_equal(["n1"])
	assert_str(String(_ok(m, _ins("wait", _at("", "main", 1))))).is_equal("n3")
	assert_int(int(m.to_dict()["next_node_seq"])).is_equal(4)


## @test-id PM-T05
func test_undo_insert_keeps_seq() -> void:
	var m: ProgramModel = _empty()
	assert_str(String(_ok(m, _ins("move_forward", _at("", "main", 0))))).is_equal("n1")
	assert_bool(m.undo()).is_true()
	assert_int(m.node_count()).is_equal(0)
	assert_int(int(m.to_dict()["next_node_seq"])).is_equal(2)                 # 줄지 않는다(ED-R1·ED-U3)
	assert_str(String(_ok(m, _ins("move_forward", _at("", "main", 0))))).is_equal("n2")
	assert_int(int(m.to_dict()["next_node_seq"])).is_equal(3)
	assert_bool(m.can_redo()).is_false()                                        # 새 연산이 다시하기를 비움(ED-U1)
	# (P3-I 단계 6 — R-β B16) 다시하기 뒤에도 되돌리기가 된다(redo가 되돌리기 스택에 다시 올린다)
	assert_bool(m.undo()).is_true()
	assert_int(m.node_count()).is_equal(0)
	assert_bool(m.redo()).is_true()
	assert_int(m.node_count()).is_equal(1)
	assert_bool(m.can_undo()).is_true()
	assert_bool(m.undo()).is_true()
	assert_int(m.node_count()).is_equal(0)
	assert_bool(m.redo()).is_true()
	# 깊이 100(ED-U1): 연산 105개 뒤 되돌리기는 100번까지만 — 가장 오래된 5개(와 앞의 n2)는 남는다
	for i: int in range(105):
		_ok(m, _ins("turn_left", _at("", "main", 0)))
	var undone: int = 0
	while m.undo():
		undone += 1
	assert_int(undone).is_equal(ProgramModel.UNDO_LIMIT)
	assert_int(ProgramModel.UNDO_LIMIT).is_equal(100)
	assert_int(m.node_count()).is_equal(6)


## @test-id PM-T06
func test_undo_delete_restores_same_ids() -> void:
	var m: ProgramModel = _model(P.main([P.move(2), P.right(), P.jump(), P.repeat(3, [P.move(1)])]))
	var before: Dictionary = m.to_dict()
	assert_str(_addr(m.address_of("n5"))).is_equal("n4/body/0")
	_ok(m, EditOp.remove_node("n4"))
	assert_object(m.find_node("n4")).is_null()
	assert_object(m.find_node("n5")).is_null()
	assert_int(m.node_count()).is_equal(3)
	assert_bool(m.undo()).is_true()
	assert_str(_canon(m.to_dict())).is_equal(_canon(before))
	assert_str(_addr(m.address_of("n4"))).is_equal("/main/3")
	assert_str(_addr(m.address_of("n5"))).is_equal("n4/body/0")
	assert_bool(m.redo()).is_true()                                             # 다시하기 = 같은 삭제
	assert_object(m.find_node("n4")).is_null()


## @test-id PM-T07
func test_move_preserves_subtree_ids() -> void:
	# main: n1 if(n2 sense_item){n3 move} · functions: n4 define f1 {n5 jump}
	var m: ProgramModel = _model(P.main([P.if_(P.item(), [P.move(1)])], [P.define("f1", [P.jump()])]))
	var count: int = m.node_count()
	_ok(m, EditOp.move_node("n1", _at("n4", "body", 1)))
	assert_int(m.get_main().size()).is_equal(0)
	assert_int(m.node_count()).is_equal(count)
	assert_str(_addr(m.address_of("n1"))).is_equal("n4/body/1")
	assert_str(_addr(m.address_of("n2"))).is_equal("n1/condition/-1")
	assert_str(_addr(m.address_of("n3"))).is_equal("n1/then/0")
	assert_str(_addr(m.address_of("n5"))).is_equal("n4/body/0")
	assert_int(int(m.to_dict()["next_node_seq"])).is_equal(6)                 # 옮기기는 ID를 새로 주지 않는다


## @test-id PM-T08
func test_move_within_list_index_adjust() -> void:
	var m: ProgramModel = _model(P.main([P.move(1), P.left(), P.jump()]))     # [a=n1, b=n2, c=n3]
	_ok(m, EditOp.move_node("n1", _at("", "main", 3)))
	assert_array(_main_ids(m)).is_equal(["n2", "n3", "n1"])
	_ok(m, EditOp.move_node("n1", _at("", "main", 0)))
	assert_array(_main_ids(m)).is_equal(["n1", "n2", "n3"])
	_ok(m, EditOp.move_node("n1", _at("", "main", 2)))                       # 틈 2 = b와 c 사이
	assert_array(_main_ids(m)).is_equal(["n2", "n1", "n3"])


## @test-id PM-T09
func test_move_into_own_subtree_rejected() -> void:
	var m: ProgramModel = _model(P.main([P.repeat(2, [P.move(1)]), P.jump()]))   # n1 repeat{n2 move} · n3 jump
	_fails(m, EditOp.move_node("n1", _at("n1", "body", 0)), "into_itself")
	_fails(m, EditOp.move_node("n1", _at("n1", "body", 1)), "into_itself")
	assert_bool(m.can_undo()).is_false()
	_ok(m, EditOp.move_node("n3", _at("n1", "body", 1)))                     # 남의 안쪽은 된다


## @test-id PM-T10
func test_wrap_contiguous_into_repeat() -> void:
	var m: ProgramModel = _model(P.main([P.move(1), P.left(), P.jump()]))
	var before: Dictionary = m.to_dict()
	assert_int(m.count_blocks(_reg)).is_equal(3)
	var wid: String = String(_ok(m, EditOp.wrap(PackedStringArray(["n1", "n2"]), &"repeat_times")))
	assert_str(wid).is_equal("n4")
	assert_array(_main_ids(m)).is_equal(["n4", "n3"])
	assert_str(String(m.find_node("n4").block_id)).is_equal("repeat_times")
	assert_str(_addr(m.address_of("n1"))).is_equal("n4/body/0")
	assert_str(_addr(m.address_of("n2"))).is_equal("n4/body/1")
	assert_int(m.count_blocks(_reg)).is_equal(4)
	assert_bool(m.undo()).is_true()
	assert_str(_canon(m.to_dict()["main"])).is_equal(_canon(before["main"]))
	assert_int(m.count_blocks(_reg)).is_equal(3)


## @test-id PM-T11
func test_wrap_non_contiguous_rejected() -> void:
	var m: ProgramModel = _model(P.main([P.move(1), P.left(), P.jump()]))
	_fails(m, EditOp.wrap(PackedStringArray(["n1", "n3"]), &"repeat_times"), "not_contiguous")
	assert_bool(m.can_undo()).is_false()
	assert_array(_main_ids(m)).is_equal(["n1", "n2", "n3"])


## @test-id PM-T12
func test_unwrap_if_else_splices() -> void:
	# n1 if_else(n2 sense_blocked){n3 move}{n4 turn_left}
	var m: ProgramModel = _model(P.main([P.if_else(P.blocked(), [P.move(1)], [P.left()])]))
	var before: Dictionary = m.to_dict()
	_ok(m, EditOp.unwrap("n1"))
	assert_array(_main_ids(m)).is_equal(["n3", "n4"])
	assert_object(m.find_node("n1")).is_null()
	assert_object(m.find_node("n2")).is_null()                                 # 조건 식은 지운다
	assert_bool(m.undo()).is_true()
	assert_str(_canon(m.to_dict())).is_equal(_canon(before))
	assert_str(_addr(m.address_of("n2"))).is_equal("n1/condition/-1")
	_fails(m, EditOp.unwrap("n3"), "not_wrapper")


## @test-id PM-T13
func test_set_param_coalesces_in_interaction() -> void:
	var m: ProgramModel = _model(P.main([P.move(1)]))
	for v: int in [2, 3, 4, 5, 6]:
		_ok(m, EditOp.set_param("n1", &"steps", v, "n1steps"))
	assert_int(int(m.find_node("n1").params["steps"])).is_equal(6)
	assert_bool(m.undo()).is_true()
	assert_int(int(m.find_node("n1").params["steps"])).is_equal(1)            # 처음 값
	assert_bool(m.can_undo()).is_false()                                        # 항목 1개였다
	# 다른 열쇠·열쇠 없음은 각자 1칸
	_ok(m, EditOp.set_param("n1", &"steps", 2, "a"))
	_ok(m, EditOp.set_param("n1", &"steps", 3, "b"))
	_ok(m, EditOp.set_param("n1", &"steps", 4))
	assert_bool(m.undo()).is_true()
	assert_int(int(m.find_node("n1").params["steps"])).is_equal(3)
	# 범위 밖 값은 만들지 않는다(ED-SET 사전 조건)
	_fails(m, EditOp.set_param("n1", &"steps", 10), "param_out_of_range")


## @test-id PM-T14
func test_insert_into_occupied_expression_replaces() -> void:
	var m: ProgramModel = _model(P.main([P.if_(P.item(), [P.move(1)])]))      # n1 if(n2 sense_item){n3}
	var nid: String = String(_ok(m, _ins("sense_goal", _at("n1", "condition", -1))))
	assert_str(nid).is_equal("n4")
	assert_str(String(m.find_node("n1").condition.block_id)).is_equal("sense_goal")
	assert_object(m.find_node("n2")).is_null()
	assert_bool(m.undo()).is_true()
	assert_str(String(m.find_node("n1").condition.block_id)).is_equal("sense_item")
	assert_str(m.find_node("n1").condition.node_id).is_equal("n2")


## @test-id PM-T15
func test_autofill_number_slots() -> void:
	var m: ProgramModel = _empty()
	var set_id: String = String(_ok(m, _ins("variable_set", _at("", "main", 0), {"variable_id": "v1"})))
	var setter: ProgramNode = m.find_node(set_id)
	assert_str(String(setter.value.block_id)).is_equal("value_number")
	assert_int(int(setter.value.params["value"])).is_equal(0)
	assert_int(m.count_blocks(_reg)).is_equal(1)                                # 숫자 칸은 안 센다
	var add_id: String = String(_ok(m, _ins("op_add", _at(set_id, "value", -1))))
	var add: ProgramNode = m.find_node(add_id)
	assert_str(String(add.left.block_id)).is_equal("value_number")
	assert_int(int(add.left.params["value"])).is_equal(1)
	assert_int(int(add.right.params["value"])).is_equal(1)
	assert_int(m.count_blocks(_reg)).is_equal(2)
	var chg_id: String = String(_ok(m, _ins("variable_change", _at("", "main", 1), {"variable_id": "v1"})))
	assert_int(int(m.find_node(chg_id).value.params["value"])).is_equal(1)
	_fails(m, _ins("compare_less", _at("", "main", 2)), "wrong_context")      # 식 블록은 문장 자리에 못 간다
	var if_id: String = String(_ok(m, _ins("if", _at("", "main", 2))))
	assert_object(m.find_node(if_id).condition).is_null()                       # 조건 칸은 비워 둔다
	var cmp_id: String = String(_ok(m, _ins("compare_less", _at(if_id, "condition", -1))))
	assert_int(int(m.find_node(cmp_id).left.params["value"])).is_equal(0)
	assert_int(int(m.find_node(cmp_id).right.params["value"])).is_equal(0)


## @test-id PM-T16
func test_count_blocks_rules() -> void:
	var m: ProgramModel = _model(P.main([P.move(P.var_("v1")), P.set_var("v1", P.add(1, 2))], [], ["v1"]))
	assert_int(m.node_count()).is_equal(6)
	assert_int(m.count_blocks(_reg)).is_equal(4)                                # move·value_variable·variable_set·op_add
	assert_int(m.count_block(&"value_number")).is_equal(2)


## @test-id PM-T17
func test_max_blocks_blocks_insert_not_move() -> void:
	var m: ProgramModel = _model(P.main([P.move(1), P.left()]),
			{"blocks": ["move_forward", "turn_left", "repeat_times", "value_number"], "max_blocks": 2})
	_fails(m, _ins("move_forward", _at("", "main", 2)), "max_blocks")
	_fails(m, EditOp.duplicate_node("n1"), "max_blocks")
	_fails(m, EditOp.wrap(PackedStringArray(["n1"]), &"repeat_times"), "max_blocks")
	_ok(m, EditOp.move_node("n1", _at("", "main", 2)))
	assert_array(_main_ids(m)).is_equal(["n2", "n1"])
	_ok(m, EditOp.set_param("n1", &"steps", 3))                               # 입력 변경도 개수를 바꾸지 않는다
	_ok(m, EditOp.remove_node("n2"))
	_ok(m, _ins("turn_left", _at("", "main", 1)))                              # 하나 빼면 다시 넣을 수 있다


## @test-id PM-T18
func test_read_only_rejects_edits_and_undo() -> void:
	var m: ProgramModel = _empty()
	_ok(m, _ins("move_forward", _at("", "main", 0)))
	_ok(m, _ins("jump", _at("", "main", 1)))
	assert_bool(m.undo()).is_true()                                             # 되돌리기·다시하기 둘 다 있는 상태
	var before: String = _canon(m.to_dict())
	m.set_read_only(true)
	var r: Result = m.apply(_ins("wait", _at("", "main", 0)))
	assert_bool(r.has_error_code(&"edit_locked")).is_true()
	assert_bool(m.can_apply(_ins("wait", _at("", "main", 0))).has_error_code(&"edit_locked")).is_true()
	assert_bool(m.undo()).is_false()
	assert_bool(m.redo()).is_false()
	assert_bool(m.can_undo() or m.can_redo()).is_false()
	assert_str(_canon(m.to_dict())).is_equal(before)
	m.set_read_only(false)
	assert_bool(m.redo()).is_true()
	assert_array(_main_ids(m)).is_equal(["n1", "n2"])


## @test-id PM-T19
func test_locked_node_rules() -> void:
	var d: Dictionary = P.main([P.until(P.goal(), []), P.move(1)])            # n1 until(n2 goal){} · n3 move
	for n: Dictionary in [d["main"][0], d["main"][0]["condition"], d["main"][1]]:
		n["locked"] = true
	var m: ProgramModel = _model(d)
	_fails(m, EditOp.move_node("n1", _at("", "main", 2)), "locked")
	_fails(m, EditOp.remove_node("n1"), "locked")
	_fails(m, EditOp.unwrap("n1"), "locked")
	_fails(m, EditOp.set_param("n3", &"steps", 2), "locked")
	_fails(m, _ins("sense_blocked", _at("n1", "condition", -1)), "locked")    # 잠긴 식 바꿔 끼우기(DT-7)
	var inner: String = String(_ok(m, _ins("jump", _at("n1", "body", 0))))    # 잠긴 블록의 몸체는 채운다(ED-R3)
	assert_str(_addr(m.address_of(inner))).is_equal("n1/body/0")
	_ok(m, EditOp.remove_node(inner))


## @test-id PM-T20
func test_duplicate_gets_new_ids() -> void:
	var m: ProgramModel = _model(P.main([P.repeat(2, [P.move(1), P.left()])]))   # n1 repeat{n2, n3}
	var original: String = _canon(m.to_dict()["main"][0])
	var copy: String = String(_ok(m, EditOp.duplicate_node("n1")))
	assert_str(copy).is_equal("n4")
	assert_array(_main_ids(m)).is_equal(["n1", "n4"])
	assert_str(_addr(m.address_of("n5"))).is_equal("n4/body/0")
	assert_str(_addr(m.address_of("n6"))).is_equal("n4/body/1")
	assert_str(_canon(m.to_dict()["main"][0])).is_equal(original)
	assert_int(m.count_blocks(_reg)).is_equal(6)
	assert_int(int(m.to_dict()["next_node_seq"])).is_equal(7)


## @test-id PM-T21
func test_variable_remove_rules() -> void:
	var presets: Array[VariableDecl] = [VariableDecl.make("v1", "core.var.fuel", 3)]
	var m: ProgramModel = ProgramModel.empty(presets)
	m.set_edit_context(_reg, null, null)
	var vid: String = String(_ok(m, EditOp.declare_variable("core.var.preset_a", 0)))
	assert_str(vid).is_equal("v2")
	var user: String = String(_ok(m, _ins("variable_set", _at("", "main", 0), {"variable_id": "v2"})))
	var r: Result = _fails(m, EditOp.remove_variable("v2"), "variable_in_use")
	assert_array(r.error.args["node_ids"]).is_equal([user])
	_fails(m, EditOp.remove_variable("v1"), "locked")                          # 스테이지 프리셋 변수
	_fails(m, EditOp.set_variable_label("v1", "core.var.preset_b"), "locked")
	_ok(m, EditOp.remove_node(user))
	_ok(m, EditOp.remove_variable("v2"))
	assert_int(m.get_variables().size()).is_equal(1)
	assert_bool(m.undo()).is_true()
	assert_str(m.get_variables()[1].variable_id).is_equal("v2")


## @test-id PM-T22
func test_function_remove_in_use_rejected() -> void:
	# main: n1 call f1 · functions: n2 define f1 {n3 jump}
	var m: ProgramModel = _model(P.main([P.call_fn("f1")], [P.define("f1", [P.jump()])]))
	var r: Result = _fails(m, EditOp.remove_function("n2"), "function_in_use")
	assert_array(r.error.args["node_ids"]).is_equal(["n1"])
	_fails(m, EditOp.remove_node("n2"), "function_in_use")
	_ok(m, EditOp.remove_node("n1"))
	_ok(m, EditOp.remove_function("n2"))
	assert_int(m.get_functions().size()).is_equal(0)


## @test-id PM-T23
func test_draft_repair_next_node_seq() -> void:
	var d: Dictionary = P.main([{"node_id": "n5", "block_id": "jump"}])
	d["next_node_seq"] = 2
	var r: Result = ProgramModel.from_dict(d)
	assert_bool(r.ok).is_true()
	assert_int(r.warnings.size()).is_equal(1)
	assert_str(String(r.warnings[0].code)).is_equal("program_seq_repaired")
	var m: ProgramModel = r.value
	assert_int(int(m.to_dict()["next_node_seq"])).is_equal(6)
	assert_str(String(m.find_node("n5").block_id)).is_equal("jump")             # 아이 데이터는 그대로
	# 고칠 것이 없으면 경고 없음
	d["next_node_seq"] = 6
	assert_array(ProgramModel.from_dict(d).warnings).is_empty()


## @test-id PM-T24
func test_drop_targets_boolean_only() -> void:
	var d: Dictionary = P.main([{"block_id": "if", "then": []}, P.move(1)])  # n1 if(◇){} · n2 move
	var m: ProgramModel = P.program(d)
	var item := PaletteItem.new()
	item.block_id = &"sense_blocked"
	item.category = &"condition"
	var targets: Array[DropTarget] = m.drop_targets(DragSource.from_palette(item), _reg, null, ExecutionLimits.core_defaults())
	var good: Array[String] = []
	var reasons: Dictionary = {}
	for t: DropTarget in targets:
		var key: String = _addr(t.address)
		reasons[key] = String(t.reason_code)
		if t.ok:
			good.append(key)
	assert_array(good).is_equal(["n1/condition/-1"])
	assert_str(String(reasons["/main/0"])).is_equal("wrong_context")
	assert_str(String(reasons["n2/input:steps/-1"])).is_equal("type_mismatch")
	assert_str(String(reasons["n1/then/0"])).is_equal("wrong_context")
	# 숫자 블록은 거꾸로 숫자 칸만
	var num := PaletteItem.new()
	num.block_id = &"value_number"
	var good_num: Array[String] = []
	for t: DropTarget in m.drop_targets(DragSource.from_palette(num), _reg, null, null):
		if t.ok:
			good_num.append(_addr(t.address))
	assert_array(good_num).is_equal(["n2/input:steps/-1"])


## @test-id PM-T25
func test_drop_recursive_call_rejected() -> void:
	var call_f1 := PaletteItem.new()
	call_f1.block_id = &"function_call"
	call_f1.preset_params = {"function_id": "f1"}
	# ① f1 몸체에 call f1(직접)
	var m1: ProgramModel = P.program(P.main([], [P.define("f1", [])]))          # n1 define f1
	var r1: Dictionary = _reasons(m1.drop_targets(DragSource.from_palette(call_f1), _reg, null, null))
	assert_str(String(r1["n1/body/0"])).is_equal("recursive_call")
	assert_str(String(r1["/main/0"])).is_equal("")
	# ② f1 → f2 있을 때 f2 몸체에 call f1(간접 고리)
	var m2: ProgramModel = P.program(P.main([], [P.define("f1", [P.call_fn("f2")]), P.define("f2", [])]))   # n1 f1{n2 call f2} · n3 f2
	var r2: Dictionary = _reasons(m2.drop_targets(DragSource.from_palette(call_f1), _reg, null, null))
	assert_str(String(r2["n3/body/0"])).is_equal("recursive_call")
	assert_str(String(r2["n1/body/0"])).is_equal("recursive_call")
	assert_str(String(r2["/main/0"])).is_equal("")
	# apply도 같은 판정(편집기가 막은 것을 모델이 다시 막는다)
	m2.set_edit_context(_reg, null, null)
	_fails(m2, EditOp.insert_node({"block_id": "function_call", "params": {"function_id": "f1"}}, _at("n3", "body", 0)), "recursive_call")
	_ok(m2, EditOp.insert_node({"block_id": "function_call", "params": {"function_id": "f2"}}, _at("", "main", 0)))


func _reasons(targets: Array[DropTarget]) -> Dictionary:
	var out: Dictionary = {}
	for t: DropTarget in targets:
		out[_addr(t.address)] = String(t.reason_code)
	return out


## @test-id PM-T26
func test_tap_cursor_flow() -> void:
	var m: ProgramModel = _empty()
	assert_str(_addr(m.get_cursor())).is_equal("/main/0")
	_ok(m, _ins("if", m.tap_target(&"if")))
	assert_str(_addr(m.get_cursor())).is_equal("n1/condition/-1")              # ED-CUR2: 빈 필수 식 칸
	_ok(m, _ins("sense_blocked", m.tap_target(&"sense_blocked")))
	assert_str(_addr(m.get_cursor())).is_equal("n1/then/0")                    # ED-CUR4 → 감싸는 블록 안
	_ok(m, _ins("move_forward", m.tap_target(&"move_forward")))
	assert_str(_addr(m.get_cursor())).is_equal("n1/then/1")                    # 넣은 문장 바로 뒤
	# 드래그로 같은 것을 만들면 to_dict가 같다(같은 연산)
	var drag: ProgramModel = _empty()
	_ok(drag, _ins("if", _at("", "main", 0)))
	_ok(drag, _ins("sense_blocked", _at("n1", "condition", -1)))
	_ok(drag, _ins("move_forward", _at("n1", "then", 0)))
	assert_str(_canon(m.to_dict())).is_equal(_canon(drag.to_dict()))
	assert_str(String(m.find_node("n1").condition.block_id)).is_equal("sense_blocked")
	assert_str(String(m.find_node("n1").then[0].block_id)).is_equal("move_forward")
	# ED-CUR5: 커서 자리가 지워지면 지운 자리의 틈으로
	_ok(m, EditOp.remove_node("n1"))
	assert_str(_addr(m.get_cursor())).is_equal("/main/0")


# --- 계획 ID 없는 확인 시험(ED-CUR3 tap_target — 정본 규칙, PM-T26이 다루지 않는 식 블록 탭 경로) ---

func test_tap_target_expression_search() -> void:
	# main: n1 if(◇){} · n2 move — 커서 = main 끝(틈 2)
	var m: ProgramModel = _model(P.main([{"block_id": "if", "then": []}, P.move(1)]))
	assert_str(_addr(m.get_cursor())).is_equal("/main/2")
	# 커서 바로 앞 블록(move)에는 빈 예/아니요 칸이 없다 → 거절
	assert_object(m.tap_target(&"sense_goal")).is_null()
	# 선택된 블록(if)의 첫 빈 호환 식 칸
	assert_str(_addr(m.tap_target(&"sense_goal", "n1"))).is_equal("n1/condition/-1")
	# 커서를 if 바로 뒤(틈 1)로 → 바로 앞 블록 = if
	m.set_cursor(_at("", "main", 1))
	assert_str(_addr(m.tap_target(&"sense_goal"))).is_equal("n1/condition/-1")
	# 숫자 블록은 조건 칸에 못 간다
	assert_object(m.tap_target(&"value_number")).is_null()
	# 문장 블록은 커서 틈 그대로
	assert_str(_addr(m.tap_target(&"jump"))).is_equal("/main/1")
	# 커서가 식 칸이면 문장 블록은 그 문장 뒤(감싸는 블록이면 첫 문장 슬롯 안)
	m.set_cursor(_at("n1", "condition", -1))
	assert_str(_addr(m.tap_target(&"jump"))).is_equal("n1/then/0")
	# 없는 자리로 커서를 옮기면 main 끝
	m.set_cursor(_at("n99", "body", 0))
	assert_str(_addr(m.get_cursor())).is_equal("/main/2")
