extends GdUnitTestSuite
## 콘텐츠 도구(P5-T — `tools/development/content/**`, 계획 ID 없음 — 회귀 시험): 콘텐츠 작업자(C2·C3·C4)가 기대는 변환·대조 도구가
## 조용히 망가지지 않게 본다. 하위 프로세스(외부 시간 제한 — SubprocessRunner)로 실제 도구를 돌린다. 입력 = user:// 임시 폴더에 시험이 쓴 작은 글.
##   ① sketch_to_stage.py: 월드 파일 범례 글자 격자 → 타일·엔티티(id 순번 · 컨베이어 방향 · 다리는 빈칸 위) · 시작(^>v<) · 키 이름 ·
##      par(없으면 par 해답 expect) · DSL → boko.program(node_id 앞순서 · next_node_seq) · 덮어쓰기 · 잘못된 글자 = FAIL
##   ② 그 결과를 **제품 StageDefinition.from_dict**로 읽을 수 있다(형식 회귀) · ③ compare_baseline.py: 같은 행 match · 다른 행 mismatch(종료 1)

const SKETCH: String = "tools/development/content/sketch_to_stage.py"
const BASELINE: String = "tools/development/content/compare_baseline.py"
const TMP: String = "test_content_tools"

var _dir: String = ""


func before_test() -> void:
	_dir = SubprocessRunner.fresh_dir(TMP)


func after_test() -> void:
	SubprocessRunner.remove_tree(_dir)


func _write(name: String, v: Variant) -> String:
	var p: String = _dir.path_join(name)
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(JSON.stringify(v))
	f.close()
	return p


func _py(args: Array) -> Dictionary:
	var argv := PackedStringArray(["python3", "-I"])
	for a: Variant in args:
		argv.append(String(a))
	return SubprocessRunner.run(argv, 60)


func test_sketch_to_stage_builds_engine_readable_stage() -> void:
	var sk: Dictionary = {"module_id": "demo_isle", "stages": [{
		"local_id": "s03", "mission": "m01", "objectives": ["obj_x"], "concepts": ["loops"], "level": 2,
		"board": ["__=__", ">s→dG"], "entity_overrides": {"switch_1": {"params": {"links": ["conveyor_1"]}}, "conveyor_1": {"state": "off"}},
		"goals": [{"type": "reach", "cell": [4, 1]}], "palette": ["move_forward", "interact", "repeat_times"], "max_blocks": 6,
		"hints": [{"level": 1, "highlight_cells": [[1, 1]]}],
		"solutions": [{"id": "par", "main": [["fwd"], ["interact"], ["repeat", 2, [["fwd", 1], ["interact"]]]],
				"expect": {"success": true, "stars": 3, "blocks_used": 5, "commands_executed": 7}}]}]}
	var out_dir: String = _dir.path_join("stages")
	var r: Dictionary = _py([SubprocessRunner.repo_root().path_join(SKETCH), _write("sk.json", sk), "--out", out_dir])
	assert_int(int(r["exit"])).override_failure_message(String(r["output"])).is_equal(0)
	assert_str(String(r["output"])).contains("SKETCH_TO_STAGE RESULT: PASS stages=1 written=1 problems=0")
	var st: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(out_dir.path_join("s03.json")))
	assert_str(String(st["stage_id"])).is_equal("demo_isle.s03")
	assert_str(String(st["mission_id"])).is_equal("demo_isle.m01")
	assert_str(String(st["title_key"])).is_equal("demo_isle.stage.s03.title")
	assert_array(st["board"]["tiles"] as Array).is_equal(["_____", "....G"])
	assert_dict((st["actor"] as Dictionary)["start"] as Dictionary).is_equal({"cell": [0.0, 1.0], "facing": "E"})
	var ents: Dictionary = {}
	for e: Variant in st["entities"]:
		ents[String((e as Dictionary)["id"])] = e
	assert_array(ents.keys()).contains_exactly_in_any_order(["bridge_1", "switch_1", "conveyor_1", "device_1"])
	assert_array((ents["bridge_1"] as Dictionary)["cell"] as Array).is_equal([2.0, 0.0])
	assert_str(String(((ents["conveyor_1"] as Dictionary)["params"] as Dictionary)["dir"])).is_equal("E")
	assert_str(String((ents["conveyor_1"] as Dictionary)["state"])).is_equal("off")
	assert_array(((ents["switch_1"] as Dictionary)["params"] as Dictionary)["links"] as Array).is_equal(["conveyor_1"])
	assert_dict(st["par"] as Dictionary).is_equal({"blocks": 5.0, "commands": 7.0})
	assert_str(String((st["hints"] as Array)[0]["text_key"])).is_equal("demo_isle.stage.s03.hint.1")
	var prog: Dictionary = (st["reference_solutions"] as Array)[0]["program"]
	assert_int(int(prog["next_node_seq"])).is_equal(6)
	var main: Array = prog["main"]
	assert_str(String(main[2]["block_id"])).is_equal("repeat_times")
	assert_str(String(main[2]["node_id"])).is_equal("n3")
	assert_str(String((main[2]["body"] as Array)[1]["node_id"])).is_equal("n5")
	# ② 제품 읽기(형식) — StageDefinition.from_dict가 받아 준다
	var sr: Result = StageDefinition.from_dict(st)
	assert_bool(sr.ok).override_failure_message(str(sr.error.message) if sr.error != null else "").is_true()
	# 잘못된 글자 · 엔티티 덮어쓰기 대상 없음 = FAIL(종료 1)
	var bad: Dictionary = sk.duplicate(true)
	((bad["stages"] as Array)[0] as Dictionary)["board"] = ["__=__", ">sXdG"]
	var rb: Dictionary = _py([SubprocessRunner.repo_root().path_join(SKETCH), _write("bad.json", bad), "--out", out_dir, "--check"])
	assert_int(int(rb["exit"])).is_equal(1)
	assert_str(String(rb["output"])).contains("unknown glyph")
	# --check: 같은 결과면 same
	var rc: Dictionary = _py([SubprocessRunner.repo_root().path_join(SKETCH), _dir.path_join("sk.json"), "--out", out_dir, "--check"])
	assert_str(String(rc["output"])).contains("SKETCH_STAGE s03 same")


func test_compare_baseline_matches_and_flags_mismatch() -> void:
	var base: String = _write("base.json", {"rows": [
		{"stage": "s01", "solution": "par", "success": true, "failure": null, "blocks": 3, "commands": 8, "final": [4, 1], "warnings": 0}]})
	var same: String = _write("eng.json", [{"module": "demo_isle", "stage": "s01", "solution": "par", "success": true, "failure": null,
			"blocks": 3, "commands": 8, "final": [4, 1], "warnings": 0, "warning_codes": []}])
	var r: Dictionary = _py([SubprocessRunner.repo_root().path_join(BASELINE), same, "--module", "demo_isle", "--baseline", base])
	assert_int(int(r["exit"])).override_failure_message(String(r["output"])).is_equal(0)
	assert_str(String(r["output"])).contains("BASELINE_COMPARE rows=1 match=1 mismatch=0 missing=0")
	var diff: String = _write("eng2.json", [{"module": "demo_isle", "stage": "s01", "solution": "par", "success": true, "failure": null,
			"blocks": 4, "commands": 8, "final": [4, 1], "warnings": 0, "warning_codes": []}])
	var r2: Dictionary = _py([SubprocessRunner.repo_root().path_join(BASELINE), diff, "--module", "demo_isle", "--baseline", base])
	assert_int(int(r2["exit"])).is_equal(1)
	assert_str(String(r2["output"])).contains("BASELINE_COMPARE rows=1 match=0 mismatch=1 missing=0")
