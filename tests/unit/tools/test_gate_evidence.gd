extends GdUnitTestSuite
## 게이트 증거 고정(tools/ci/save_gate_evidence.py — TEST_PLAN §4.3·§4.4-4)과 "지난 게이트 뒤 사라진 계획 ID" 경고(§5.3 끝 —
## check_required_tests.py)의 연결 시험(수정 라운드 B-11). 계획 표 밖 회귀 시험이라 ID 태그가 없다.
## 입력: tests/fixtures/ci_selftest의 기록 견본(self_g1_*·self_12 — 판정기를 --replay로 돌려 verdict.json을 만든다)과 C8 견본(c8_control).

const FIXTURES := "res://tests/fixtures/ci_selftest"
const WORK := "test/gate_evidence"

var _tmp := ""


func before_test() -> void:
	_tmp = SubprocessRunner.fresh_dir(WORK)


func after_test() -> void:
	SubprocessRunner.remove_tree(_tmp)


func _py(script: String, args: Array[String]) -> Dictionary:
	var argv := PackedStringArray(["python3", "-I", SubprocessRunner.repo_root() + "/tools/ci/" + script])
	argv.append_array(PackedStringArray(args))
	return SubprocessRunner.run(argv, 120)


## 기록 견본 run/을 임시 폴더로 복사하고 판정기(--replay)로 verdict.json·summary.md를 만든다. planned = 함께 둘 계획 목록 파일.
func _gate_run(case_id: String, planned: String, repo_value: String = "") -> String:
	var run_dir := _tmp.path_join("runs").path_join(case_id)
	SubprocessRunner.copy_tree(ProjectSettings.globalize_path(FIXTURES + "/" + case_id + "/run"), run_dir)
	DirAccess.copy_absolute(planned, run_dir.path_join("planned_tests.json"))
	if repo_value != "":
		var run: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(run_dir.path_join("run.json")))
		run["repo"] = repo_value
		var f := FileAccess.open(run_dir.path_join("run.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify(run, " "))
		f.close()
	_py("judge_ci.py", [run_dir, "--replay"])
	assert_bool(FileAccess.file_exists(run_dir.path_join("verdict.json"))).is_true()
	return run_dir


func _prev_plan() -> String:
	# 계획 ID ZQ-T09가 아직 있던 목록(c8_removed_since_gate 견본의 직전 게이트 증거)
	return ProjectSettings.globalize_path(FIXTURES + "/c8_removed_since_gate/repo/docs/phase-reports/evidence/P1/20261101T000000Z-aaaaaaa-c8aa/planned_tests.json")


func test_saves_summary_artifacts_and_next_run_warns_on_removed_ids() -> void:
	var repo := _tmp.path_join("repo")
	SubprocessRunner.copy_tree(ProjectSettings.globalize_path(FIXTURES + "/c8_control/repo"), repo)
	SubprocessRunner.remove_tree(repo.path_join("docs"))
	var run_dir := _gate_run("self_g1_clean_gate", _prev_plan(), _tmp.path_join("runs"))
	var dest_root := repo.path_join("docs/phase-reports/evidence")
	var res := _py("save_gate_evidence.py", [run_dir, "--dest-root", dest_root])
	var out := String(res["output"])
	assert_str(out).override_failure_message(out).contains("GATE_EVIDENCE RESULT: SAVED")
	assert_int(int(res["exit"])).is_equal(0)
	var dest := dest_root.path_join("P1/selftest-self_g1_clean_gate")
	for n: String in ["run.json", "verdict.json", "summary.md", "required_tests.json", "planned_tests.json", "evidence.json"]:
		assert_bool(FileAccess.file_exists(dest.path_join(n))).override_failure_message("missing " + n).is_true()
	# 요약 산출물만: 로그·XML은 복사하지 않고 해시만
	assert_bool(DirAccess.dir_exists_absolute(dest.path_join("logs"))).is_false()
	assert_bool(DirAccess.dir_exists_absolute(dest.path_join("gdunit"))).is_false()
	var ev: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dest.path_join("evidence.json")))
	assert_str(String(ev["result"])).is_equal("PASS")
	assert_bool((ev["not_copied_sha256"] as Dictionary).has("gdunit/report_1/results.xml")).is_true()
	assert_str(String(ev["verdict_sha256"])).has_length(64)
	# 공개 저장소: 로컬 절대 경로를 지운다
	var copied_run := FileAccess.get_file_as_string(dest.path_join("run.json"))
	assert_str(copied_run).not_contains(_tmp)
	assert_str(copied_run).contains("<repo>")
	# 다음 실행: 그 증거의 계획 목록에 있던 ZQ-T09가 지금 계획에 없다 → 경고(판정은 그대로 PASS)
	var next_run := _tmp.path_join("next_run")
	SubprocessRunner.copy_tree(ProjectSettings.globalize_path(FIXTURES + "/c8_control/run"), next_run)
	DirAccess.remove_absolute(next_run.path_join("required_tests.json"))
	var chk := _py("check_required_tests.py", [next_run, "--phase", "1", "--repo", repo])
	var chk_out := String(chk["output"])
	assert_str(chk_out).override_failure_message(chk_out).contains("WARN removed_since_last_gate (vs docs/phase-reports/evidence/P1/selftest-self_g1_clean_gate/planned_tests.json): ZQ-T09")
	assert_str(chk_out).contains("REQUIRED_TESTS RESULT: PASS")
	var req: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(next_run.path_join("required_tests.json")))
	assert_array(req["removed_since_last_gate"] as Array).contains_exactly(["ZQ-T09"])


func test_refuses_overwrite_non_gate_and_unclean_runs() -> void:
	var dest_root := _tmp.path_join("evidence")
	var gate := _gate_run("self_g1_clean_gate", _prev_plan())
	assert_int(int(_py("save_gate_evidence.py", [gate, "--dest-root", dest_root])["exit"])).is_equal(0)
	var again := _py("save_gate_evidence.py", [gate, "--dest-root", dest_root])
	assert_str(String(again["output"])).contains("GATE_EVIDENCE RESULT: REFUSED already exists")
	assert_int(int(again["exit"])).is_not_equal(0)
	# --phase 0 일반 실행은 게이트 증거가 아니다
	var plain := _gate_run("self_12", _prev_plan())
	assert_str(String(_py("save_gate_evidence.py", [plain, "--dest-root", dest_root])["output"])).contains("REFUSED not a gate run")
	# dirty 게이트(G1 fail)는 거부, --allow-fail이면 실패 기록으로 남긴다
	var dirty := _gate_run("self_g1_dirty_gate", _prev_plan())
	assert_str(String(_py("save_gate_evidence.py", [dirty, "--dest-root", dest_root])["output"])).contains("REFUSED verdict=FAIL G1=fail")
	var kept := _py("save_gate_evidence.py", [dirty, "--dest-root", dest_root, "--allow-fail"])
	assert_int(int(kept["exit"])).is_equal(0)
	var ev: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dest_root.path_join("P1/selftest-self_g1_dirty_gate/evidence.json")))
	assert_str(String(ev["result"])).is_equal("FAIL")
	assert_bool(bool(ev["dirty"])).is_true()
