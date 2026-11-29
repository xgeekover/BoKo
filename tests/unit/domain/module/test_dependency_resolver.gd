extends GdUnitTestSuite
## DependencyResolver (MODULE_SYSTEM §5.4 — 선언·대상·순환·순서·전파). 계획 ID 없음(의존성 계획 케이스는 P4 모듈 그룹).

var _core: SemVer = SemVer.parse("0.1.0")


func _dep(id: String, min_v: String, max_v: String = "", optional: bool = false) -> ModuleDependency:
	var d := ModuleDependency.new()
	d.module_id = StringName(id)
	d.min_version = SemVer.parse(min_v)
	d.max_version_exclusive = SemVer.parse(max_v) if max_v != "" else null
	d.optional = optional
	return d


func _cand(id: String, version: String, deps: Array = [], trust: String = "builtin", own_errors: bool = false) -> ModuleCandidate:
	var typed: Array[ModuleDependency] = []
	for d: ModuleDependency in deps:
		typed.append(d)
	return ModuleCandidate.make(StringName(id), SemVer.parse(version), StringName(trust), typed, own_errors)


func _resolve(cands: Array) -> ResolutionPlan:
	var typed: Array[ModuleCandidate] = []
	for c: ModuleCandidate in cands:
		typed.append(c)
	return DependencyResolver.resolve(typed, _core)


func _codes(plan: ResolutionPlan, id: String) -> PackedStringArray:
	var out := PackedStringArray()
	for i: SchemaIssue in plan.issues_of(StringName(id)):
		out.append(String(i.code))
	return out


func test_missing_and_optional_missing() -> void:
	var plan := _resolve([_cand("a_mod", "1.0.0", [_dep("zz_mod", "1.0.0")]), _cand("b_mod", "1.0.0", [_dep("zz_mod", "1.0.0", "", true)])])
	assert_str(String(plan.status_of(&"a_mod"))).is_equal("quarantined")
	assert_array(_codes(plan, "a_mod")).contains_exactly(["DEP_MISSING"])
	assert_str(String(plan.status_of(&"b_mod"))).is_equal("ok")
	assert_array(_codes(plan, "b_mod")).contains_exactly(["DEP_OPTIONAL_MISSING"])
	assert_bool(plan.issues_of(&"b_mod")[0].is_error()).is_false()


func test_version_range_upper_bound_is_exclusive() -> void:
	for found: String in ["0.9.0", "2.0.0"]:
		var plan := _resolve([_cand("a_mod", "1.0.0", [_dep("b_mod", "1.0.0", "2.0.0")]), _cand("b_mod", found)])
		assert_array(_codes(plan, "a_mod")).override_failure_message(found).contains_exactly(["DEP_VERSION_MISMATCH"])
		assert_str(String(plan.status_of(&"a_mod"))).is_equal("quarantined")
	var ok_plan := _resolve([_cand("a_mod", "1.0.0", [_dep("b_mod", "1.0.0", "2.0.0")]), _cand("b_mod", "1.5.0")])
	assert_str(String(ok_plan.status_of(&"a_mod"))).is_equal("ok")
	assert_array(ok_plan.order).contains_exactly([&"b_mod", &"a_mod"])
	var opt := _resolve([_cand("a_mod", "1.0.0", [_dep("b_mod", "1.0.0", "2.0.0", true)]), _cand("b_mod", "3.0.0")])
	assert_array(_codes(opt, "a_mod")).contains_exactly(["DEP_OPTIONAL_MISMATCH"])
	assert_str(String(opt.status_of(&"a_mod"))).is_equal("ok")


func test_cycles_and_dependent_of_cycle() -> void:
	var plan := _resolve([
		_cand("a_mod", "1.0.0", [_dep("b_mod", "1.0.0")]), _cand("b_mod", "1.0.0", [_dep("a_mod", "1.0.0")]),
		_cand("c_mod", "1.0.0", [_dep("a_mod", "1.0.0")]),
		_cand("x_mod", "1.0.0", [_dep("y_mod", "1.0.0")]), _cand("y_mod", "1.0.0", [_dep("z_mod", "1.0.0")]),
		_cand("z_mod", "1.0.0", [_dep("x_mod", "1.0.0")]),
	])
	for id: String in ["a_mod", "b_mod", "x_mod", "y_mod", "z_mod"]:
		assert_array(_codes(plan, id)).override_failure_message(id).contains_exactly(["DEP_CYCLE"])
		assert_str(String(plan.status_of(StringName(id)))).is_equal("quarantined")
	assert_str(plan.issues_of(&"x_mod")[0].message).is_equal("dependency cycle: x_mod -> y_mod -> z_mod -> x_mod")
	assert_str(String(plan.status_of(&"c_mod"))).is_equal("disabled_dependency")
	assert_array(_codes(plan, "c_mod")).contains_exactly(["DEP_FAILED"])
	assert_array(plan.order).is_empty()


func test_self_duplicate_bad_range_trust() -> void:
	var plan := _resolve([
		_cand("a_mod", "1.0.0", [_dep("a_mod", "1.0.0")]),
		_cand("b_mod", "1.0.0", [_dep("e_mod", "1.0.0"), _dep("e_mod", "1.0.0")]),
		_cand("c_mod", "1.0.0", [_dep("e_mod", "2.0.0", "1.0.0")]),
		_cand("d_mod", "1.0.0", [_dep("e_mod", "1.0.0")]),
		_cand("e_mod", "1.0.0", [], "external"),
	])
	assert_array(_codes(plan, "a_mod")).contains_exactly(["DEP_SELF"])
	assert_array(_codes(plan, "b_mod")).contains(["DEP_DUPLICATE"])
	assert_array(_codes(plan, "c_mod")).contains_exactly(["DEP_BAD_RANGE"])
	assert_array(_codes(plan, "d_mod")).contains_exactly(["DEP_TRUST_MISMATCH"])
	for id: String in ["a_mod", "b_mod", "c_mod", "d_mod"]:
		assert_str(String(plan.status_of(StringName(id)))).is_equal("quarantined")
	assert_str(String(plan.status_of(&"e_mod"))).is_equal("ok")


func test_failure_propagates_along_required_chain() -> void:
	var plan := _resolve([
		_cand("a_mod", "1.0.0", [], "builtin", true),
		_cand("b_mod", "1.0.0", [_dep("a_mod", "1.0.0")]),
		_cand("c_mod", "1.0.0", [_dep("b_mod", "1.0.0")]),
		_cand("d_mod", "1.0.0", [_dep("a_mod", "1.0.0", "", true)]),
	])
	assert_str(String(plan.status_of(&"a_mod"))).is_equal("quarantined")
	assert_str(String(plan.status_of(&"b_mod"))).is_equal("disabled_dependency")
	assert_str(String(plan.status_of(&"c_mod"))).is_equal("disabled_dependency")
	assert_str(String(plan.issues_of(&"c_mod")[0].details["status"])).is_equal("disabled_dependency")
	assert_str(String(plan.status_of(&"d_mod"))).is_equal("ok")   # 선택 의존은 실패를 전파하지 않는다
	assert_array(plan.order).contains_exactly([&"d_mod"])


func test_topological_order_is_deterministic() -> void:
	var cands: Array = [_cand("f_mod", "1.0.0"), _cand("e_mod", "1.0.0"), _cand("d_mod", "1.0.0"),
			_cand("g_mod", "1.0.0", [_dep("d_mod", "1.0.0")])]
	var first := _resolve(cands)
	assert_array(first.order).contains_exactly([&"d_mod", &"e_mod", &"f_mod", &"g_mod"])
	var second := _resolve(cands)
	assert_array(second.order).contains_exactly(first.order)
	var later := _resolve([_cand("a_mod", "1.0.0", [_dep("z_mod", "1.0.0")]), _cand("z_mod", "1.0.0")])
	assert_array(later.order).contains_exactly([&"z_mod", &"a_mod"])   # 의존 대상 먼저
