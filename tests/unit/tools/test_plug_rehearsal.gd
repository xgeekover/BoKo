extends GdUnitTestSuite
## G-3 플러그 리허설 **비교기** 시험(MODULE_SYSTEM §10.3 G-3 · §12.3 MT-170 — Queen D-095 E-6: 시험 안에서 전체 시험을 다시 돌리지 않는다, P5-T).
## `tools/ci/plug_rehearsal.py compare`를 하위 프로세스(외부 시간 제한 — SubprocessRunner)로 돌려 작은 입력 쌍(전·후 모듈 보고서 ·
## GdUnit XML · 작업 트리 상태 줄)을 판정한다. **실제 리허설 = 게이트 실행의 리허설 단계**(ci_pipeline.py `--rehearsal` — 표식 줄을 C9 PR1이 판정).
## 입력은 user:// 임시 폴더에 시험이 쓴다(손으로 만든 글 — 대역 아님: 비교기가 읽는 파일 꼴 그대로).

const TOOL: String = "tools/ci/plug_rehearsal.py"
const TMP: String = "test_plug_rehearsal"
const MOD: String = "sky_garden"

var _dir: String = ""


func before_test() -> void:
	_dir = SubprocessRunner.fresh_dir(TMP)


func after_test() -> void:
	SubprocessRunner.remove_tree(_dir)


static func _module(id: String, order: int, version: String = "1.0.0", issues: Array = []) -> Dictionary:
	return {"module_id": id, "source": "builtin", "path": "res://modules/" + id, "trust_level": "builtin", "module_version": version,
			"status": "loaded", "load_order": order, "issues_truncated": false, "issues": issues}


static func _report(mods: Array) -> Dictionary:
	return {"format": "boko.module_report", "schema_version": 1, "core_version": "0.2.0", "generated_at": 1, "profile": "full",
			"mode": "set", "sources": [], "modules": mods, "validator": {"name": "boko.module_validator", "version": "0.2.0"}}


## cases = [[classname, name, "pass"|"failure"|"error"|"skipped"]]
static func _xml(cases: Array) -> String:
	var s := "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<testsuites>\n<testsuite name=\"s\" tests=\"%d\" timestamp=\"2026-12-11T00:00:00\">\n" % cases.size()
	for c: Array in cases:
		var body := ""
		match String(c[2]):
			"failure":
				body = "<failure message=\"x\">x</failure>"
			"error":
				body = "<error message=\"x\">x</error>"
			"skipped":
				body = "<skipped/>"
		s += "<testcase classname=\"%s\" name=\"%s\" time=\"0.1\">%s</testcase>\n" % [c[0], c[1], body]
	return s + "</testsuite>\n</testsuites>\n"


func _write(name: String, text: String) -> String:
	var p: String = _dir.path_join(name)
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(text)
	f.close()
	return p


const BEFORE_CASES: Array = [["tests.a", "test_one", "pass"], ["tests.a", "test_two", "pass"], ["tests.b", "test_known_bad", "failure"]]
const STATUS_OK: String = "?? modules/sky_garden/manifest.json\n?? modules/sky_garden/assets/ui/thumbnail.png.import\n"


## 기준 입력 쌍(PASS): 기존 둘(load_order만 바뀜 — 허용) + 리허설 모듈 하나 · 기존 testcase 결과 그대로(실패였던 것도 그대로 실패) + 새 케이스 하나 ·
## 작업 트리 = modules/sky_garden/ 아래만. over = 바꿀 칸 {after_mods, after_cases, status, before_cases}
func _compare(over: Dictionary = {}) -> Dictionary:
	var before_mods: Array = [_module("adventure_island", 1), _module("robo_factory", 2)]
	var after_mods: Array = over.get("after_mods", [_module("adventure_island", 1), _module("robo_factory", 3), _module(MOD, 2, "0.1.0")])
	var bcases: Array = over.get("before_cases", BEFORE_CASES)
	var acases: Array = over.get("after_cases", BEFORE_CASES + [["tests.c", "test_new_world_case", "pass"]])
	var argv := PackedStringArray(["python3", "-I", SubprocessRunner.repo_root().path_join(TOOL), "compare",
			"--before-report", _write("before.json", JSON.stringify(_report(before_mods))),
			"--after-report", _write("after.json", JSON.stringify(_report(after_mods))),
			"--before-xml", _write("before.xml", _xml(bcases)), "--after-xml", _write("after.xml", _xml(acases)),
			"--status", _write("status.txt", String(over.get("status", STATUS_OK))), "--module-id", MOD])
	var r: Dictionary = SubprocessRunner.run(argv, 60)
	var out: String = r["output"]
	var marks: PackedStringArray = SubprocessRunner.lines_with_prefix(out, "PLUG_REHEARSAL RESULT:")
	assert_array(Array(marks)).override_failure_message(out).has_size(1)
	return {"exit": int(r["exit"]), "out": out, "mark": marks[0] if not marks.is_empty() else "",
			"diffs": SubprocessRunner.lines_with_prefix(out, "PLUG_REHEARSAL_DIFF ")}


func _expect_fail(res: Dictionary, kind: String) -> void:
	assert_int(int(res["exit"])).override_failure_message(String(res["out"])).is_equal(1)
	assert_str(String(res["mark"])).starts_with("PLUG_REHEARSAL RESULT: FAIL")
	var kinds := PackedStringArray()
	for d: String in (res["diffs"] as PackedStringArray):
		kinds.append(d.split(" ")[1])
	assert_array(Array(kinds)).override_failure_message(String(res["out"])).contains([kind])
	assert_bool((res["mark"] as String).contains("diffs=0")).is_false()


## 같은 결과 + 월드 +1 = PASS / 기존 모듈 보고 항목 하나 다름 = FAIL / 월드 수가 +1이 아님 = FAIL / 기존 testcase 결과 하나 다름 = FAIL /
## 작업 트리에 modules/sky_garden/ 밖 변경 = FAIL (+ 같은 함수: 기존 testcase 사라짐 · 전 입력 비어 있음 · 리허설 모듈이 격리됨 = FAIL)
## @test-id MT-170
func test_rehearsal_comparator_judges_small_input_pairs() -> void:
	var ok: Dictionary = _compare()
	assert_int(int(ok["exit"])).override_failure_message(String(ok["out"])).is_equal(0)
	assert_str(String(ok["mark"])).is_equal("PLUG_REHEARSAL RESULT: PASS worlds_before=2 worlds_after=3 diffs=0")
	assert_array(Array(ok["diffs"] as PackedStringArray)).is_empty()
	assert_str(String(ok["out"])).contains("new_cases=1")
	# 기존 모듈 보고 항목 하나 다름(robo_factory에 경고가 생김)
	_expect_fail(_compare({"after_mods": [_module("adventure_island", 1),
			_module("robo_factory", 3, "1.0.0", [{"code": "REF_UNLOCK_TARGET_MISSING", "severity": "warning"}]), _module(MOD, 2, "0.1.0")]}), "report")
	# 월드 수가 +1이 아님(리허설 모듈 없음 · 둘 더)
	_expect_fail(_compare({"after_mods": [_module("adventure_island", 1), _module("robo_factory", 2)]}), "worlds")
	_expect_fail(_compare({"after_mods": [_module("adventure_island", 1), _module("robo_factory", 2), _module(MOD, 3), _module("extra_isle", 4)]}),
			"worlds")
	# 리허설 모듈이 격리됨(수는 +1이어도 loaded가 아님)
	var q: Dictionary = _module(MOD, 3)
	q["status"] = "quarantined"
	_expect_fail(_compare({"after_mods": [_module("adventure_island", 1), _module("robo_factory", 2), q]}), "worlds")
	# 기존 testcase 결과 하나 다름 · 사라짐
	_expect_fail(_compare({"after_cases": [["tests.a", "test_one", "pass"], ["tests.a", "test_two", "failure"], ["tests.b", "test_known_bad", "failure"]]}),
			"testcase")
	_expect_fail(_compare({"after_cases": [["tests.a", "test_one", "pass"], ["tests.b", "test_known_bad", "failure"]]}), "testcase")
	# 작업 트리에 modules/sky_garden/ 밖 변경 · 리허설 폴더 변경이 하나도 없음
	_expect_fail(_compare({"status": STATUS_OK + " M core/domain/common/core_info.gd\n"}), "worktree")
	_expect_fail(_compare({"status": " M tests/module/content_rules.json\n"}), "worktree")
	# 공허 통과 금지: 전 XML에 testcase 0
	_expect_fail(_compare({"before_cases": [], "after_cases": [["tests.c", "test_new_world_case", "pass"]]}), "empty_before")
