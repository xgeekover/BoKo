extends GdUnitTestSuite
## 씬 보안 흐름 — 인스턴스 재귀 검사(MODULE_SYSTEM §3.6.2 ④·⑤, AR3-101 ②). P4-K.
## 실물: GodotModuleProbe(로드 + SceneState 재귀) · 가져온 견본 tests/fixtures/modules/scenes_uid/nested_exec. 아무것도 인스턴스하지 않는다.
## 단계 2 범위: MT-192 ②(FULL 재귀 — 하위 씬 위반이 instance_path 와 함께) · ③(깊이 9 사슬 — 멈춤 없음).
## 단계 3에 더할 것(PHASE4_NOTES_K): MT-192 ①(release 부팅 → 월드 진입 재확인 R — SceneManager P4-G) · MT-080(HookHost P4-H) ·
## MT-188(월드 진입 재확인 — P4-G).

const NE: String = "res://tests/fixtures/modules/scenes_uid/nested_exec"

var _victim: Node3D


func before_test() -> void:
	_victim = Node3D.new()
	_victim.name = "BokoFixtureVictim"
	get_tree().root.add_child(_victim)


func after_test() -> void:
	for key: StringName in [&"pwned_by_method_track", &"pwned_by_expression"]:
		assert_bool(_victim.has_meta(key)).override_failure_message("victim marker %s" % key).is_false()
	_victim.free()


func _rules() -> ModuleScriptRules:
	return ModuleScriptRules.from_dict(JSON.parse_string(FileAccess.get_file_as_string("res://core/data/modules/module_script_rules.json"))).value


## @test-id MT-192
func test_instanced_sub_scenes_are_checked_recursively() -> void:
	var rules := _rules()
	var probe := GodotModuleProbe.new(rules)
	# ② 깨끗한 hub.tscn 이 인스턴스한 props/prop.tscn 의 method 트랙·/root 트랙 경로 → 바깥 씬 rule_issues 에 instance_path = PropA
	var hub_text: String = FileAccess.get_file_as_string(NE + "/scenes/hub.tscn")
	assert_array(SceneTextScanner.scan("scenes/hub.tscn", hub_text, rules)).override_failure_message("hub.tscn itself is clean").is_empty()
	var hub: SceneInspection = probe.probe_scene(NE + "/scenes/hub.tscn")
	assert_bool(hub.ok).is_true()
	var by_code: Dictionary = {}
	for i: ModuleIssue in hub.rule_issues:
		by_code[String(i.code)] = i
	for code: String in ["SECURITY_SCENE_METHOD_TRACK", "SECURITY_SCENE_PATH_ESCAPE"]:
		assert_bool(by_code.has(code)).override_failure_message("%s via instance" % code).is_true()
		if by_code.has(code):
			var mi: ModuleIssue = by_code[code]
			assert_str(String(mi.details.get("instance_path", ""))).is_equal("PropA")
			assert_str(String(mi.details.get("instance_of", ""))).is_equal(NE + "/scenes/props/prop.tscn")
	# ③ 인스턴스 사슬 깊이 9 → 깊이 8 을 넘는 곳에서 멈추고 SECURITY_SCENE_FORBIDDEN_PROPERTY(what = instance depth) — 검증기는 멈추지 않는다(I-8)
	var t0: int = Time.get_ticks_msec()
	var deep: SceneInspection = probe.probe_scene(NE + "/scenes/deep.tscn")
	assert_int(Time.get_ticks_msec() - t0).is_less(5000)
	var depth_issues: Array = deep.rule_issues.filter(func(i: ModuleIssue) -> bool:
			return String(i.code) == "SECURITY_SCENE_FORBIDDEN_PROPERTY" and String(i.details.get("what", "")) == "instance depth")
	assert_int(depth_issues.size()).is_equal(1)
	assert_int(String((depth_issues[0] as ModuleIssue).details.get("instance_path", "")).split("/").size()) \
			.is_equal(GodotModuleProbe.MAX_INSTANCE_DEPTH + 1)
	probe.dispose()
