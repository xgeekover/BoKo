extends GdUnitTestSuite
## P7-T CI 도구 자기 시험(계획 표 밖 — ID 태그 없음, 계획 합계 665 불변):
## ① 창 폴더(tests/ui/) BUG-* 태그의 R3 · R5를 W1 XML(gdunit_wnd)에서 찾기 — C8 견본 c8_windowed_bug(PASS) · c8_windowed_bug_headless_only(FAIL R3 · R5)
## ② E 게이트 최소판 check_required_tests.py --evidence — 견본 ev_p7_complete(COMPLETE) · ev_p7_partial(INCOMPLETE) + 명세 없는 Phase = NO_SPEC
## ③ run_windowed_gate.sh "다른 Godot · CI 프로세스 0" 확인 — 가짜 프로세스 목록(BOKO_PS_SNAPSHOT_JSON)으로: 다른 것 있음 → WAITING
##    reason=other_godot 종료 6 · 자기 · 조상 · 자손만 → others=0 · 못 읽음 → others_unknown 종료 6.
## 견본은 tests/fixtures/ci_selftest/(judge_ci.py --selftest가 매번 지금의 도구를 돌린다 — test_ci_selftest.gd의 전체 자기 검증도 같은 견본을 돈다).
## TEST_PLAN §5.6 v0.7.29 · 근거 docs/phase-reports/PHASE7_NOTES_T.md.

const FIXTURES := "res://tests/fixtures/ci_selftest"
const WORK := "test/ci_tools_p7"

var _tmp := ""


func before_test() -> void:
	_tmp = SubprocessRunner.fresh_dir(WORK)


func after_test() -> void:
	SubprocessRunner.remove_tree(_tmp)


func _replay(case_id: String) -> String:
	var res := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root() + "/tools/ci/judge_ci.py", "--selftest",
		ProjectSettings.globalize_path(FIXTURES), "--only", case_id]), 120)
	var out := String(res["output"])
	assert_str(out).override_failure_message("%s replay\n%s" % [case_id, out]).contains("CI_SELFTEST RESULT: PASS cases=1 mismatches=0")
	assert_int(int(res["exit"])).is_equal(0)
	return out


func _expected(case_id: String) -> Dictionary:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURES + "/" + case_id + "/expected.json"))
	return d


func test_windowed_bug_tags_are_found_in_w1_results() -> void:
	_replay("c8_windowed_bug")
	assert_str(String(_expected("c8_windowed_bug")["result"])).is_equal("PASS")
	var neg := _replay("c8_windowed_bug_headless_only")
	assert_str(neg).contains("failed=[R3,R5]")
	var want: Dictionary = _expected("c8_windowed_bug_headless_only")
	assert_array((want["contains"] as Dictionary)["not_executed"] as Array).contains_exactly(["BUG-9001(windowed)"])


func test_evidence_minimal_fixtures() -> void:
	_replay("ev_p7_complete")
	assert_str(String(_expected("ev_p7_complete")["result"])).is_equal("COMPLETE")
	_replay("ev_p7_partial")
	var want: Dictionary = _expected("ev_p7_partial")
	assert_str(String(want["result"])).is_equal("INCOMPLETE")
	# 서식만 베낀 성능 보고서는 일곱 칸이 모두 빠짐으로 나와야 한다(자리 표시 · 고를 값 나열을 칸으로 세지 않음)
	assert_int(((want["missing"] as Dictionary)["PERF-REPORT"] as Array).size()).is_equal(7)


func test_evidence_without_spec_is_not_complete() -> void:
	var out_file := _tmp.path_join("required_evidence.json")
	var res := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root() + "/tools/ci/check_required_tests.py",
		"--evidence", "--phase", "6", "--out", out_file]), 60)
	var out := String(res["output"])
	assert_str(out).override_failure_message(out).contains("REQUIRED_EVIDENCE RESULT: NO_SPEC phase=6")
	assert_int(int(res["exit"])).is_equal(1)
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(out_file))
	assert_str(String(doc["format"])).is_equal("boko.required_evidence")
	assert_str(String(doc["result"])).is_equal("NO_SPEC")


## 가짜 프로세스 목록: 자기(500) · 조상(caffeinate 300 · launchd 1) · 자손(파이썬 501 · ps 502) + 걸리면 안 되는 것(저장소 경로가 든 셸 ·
## run_ci.sh를 글로 읽는 grep · less · git) + more(걸려야 하는 것)
func _snapshot(name: String, more: Array) -> String:
	var procs: Array = [
		{"pid": 1, "ppid": 0, "comm": "/sbin/launchd", "args": "/sbin/launchd"},
		{"pid": 300, "ppid": 1, "comm": "/usr/bin/caffeinate", "args": "caffeinate -dimsu tools/development/run_windowed_gate.sh --phase 7"},
		{"pid": 500, "ppid": 300, "comm": "/bin/bash", "args": "/bin/bash tools/development/run_windowed_gate.sh --phase 7"},
		{"pid": 501, "ppid": 500, "comm": "/usr/bin/python3", "args": "python3 -I - 500"},
		{"pid": 502, "ppid": 501, "comm": "/bin/ps", "args": "ps -A -o pid=,args="},
		{"pid": 600, "ppid": 1, "comm": "/bin/zsh", "args": "/bin/zsh -c cd repo/Boko/.claude/worktrees/x && tools/ci/run_ci.sh --phase 6"},
		{"pid": 610, "ppid": 1, "comm": "/usr/bin/grep", "args": "grep -n run_ci.sh tools/ci/run_ci.sh"},
		{"pid": 620, "ppid": 1, "comm": "/usr/bin/less", "args": "less tools/ci/ci_pipeline.py"},
		{"pid": 630, "ppid": 1, "comm": "/usr/bin/git", "args": "git -C repo/Boko status"},
	]
	procs.append_array(more)
	var path := _tmp.path_join(name + ".json")
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify({"self_pid": 500, "processes": procs}))
	f.close()
	return path


func _gate_preflight(snapshot: String) -> Dictionary:
	var display := _tmp.path_join("display.json")
	if not FileAccess.file_exists(display):
		var f := FileAccess.open(display, FileAccess.WRITE)
		f.store_string(JSON.stringify({"SPDisplaysDataType": [{"spdisplays_ndrvs": [
			{"spdisplays_main": "spdisplays_yes", "_spdisplays_resolution": "2560 x 1440 @ 60.00Hz"}]}]}))
		f.close()
	return SubprocessRunner.run(PackedStringArray(["/bin/bash", SubprocessRunner.repo_root() + "/tools/development/run_windowed_gate.sh",
		"--preflight", "--allow-dirty", "--phase", "7"]), 60, {"BOKO_PS_SNAPSHOT_JSON": snapshot, "BOKO_DISPLAY_PROFILE_JSON": display})


func test_windowed_gate_waits_for_other_godot_and_ci() -> void:
	var busy := _snapshot("busy", [
		{"pid": 700, "ppid": 1, "comm": "/opt/homebrew/bin/godot", "args": "godot --headless --path . -s addons/gdUnit4/bin/GdUnitCmdTool.gd"},
		{"pid": 710, "ppid": 600, "comm": "/bin/bash", "args": "/bin/bash tools/ci/run_ci.sh --phase 6"},
		{"pid": 720, "ppid": 710, "comm": "/usr/bin/python3", "args": "/usr/bin/python3 -I tools/ci/ci_pipeline.py --phase 6"},
		{"pid": 730, "ppid": 1, "comm": "build/macos_bench_local/BoKo_bench", "args": "BoKo_bench --bench BENCH-02"},
	])
	var res := _gate_preflight(busy)
	var out := String(res["output"])
	assert_str(out).override_failure_message(out).contains("WINDOWED_GATE RESULT: WAITING reason=other_godot godot=2 ci=2 pids=700,710,720,730")
	assert_str(out).contains("WINDOWED_GATE OTHER pid=730 kind=godot name=boko_bench")
	assert_str(out).contains("WINDOWED_GATE OTHER pid=720 kind=ci name=ci_pipeline.py")
	assert_str(out).not_contains("pid=600")   # zsh -c 감싸개 · grep · less · git은 세지 않는다(자식 run_ci.sh가 걸린다)
	assert_int(int(res["exit"])).is_equal(6)
	# 조상(caffeinate · 부른 셸)에 run_windowed_gate.sh가 들어 있어도 자기 자신은 세지 않는다
	assert_str(out).not_contains("pid=500")
	assert_str(out).not_contains("pid=300")


func test_windowed_gate_counts_nothing_but_others() -> void:
	var res := _gate_preflight(_snapshot("quiet", []))
	var out := String(res["output"])
	assert_str(out).override_failure_message(out).contains("WINDOWED_GATE CHECK others=0")
	assert_str(out).not_contains("reason=other_godot")
	# 다음 확인(화면 잠금 · 모니터 — 가짜 2560×1440 · 트리 — --allow-dirty)으로 넘어간다: 화면이 풀려 있으면 READY 0, 잠겨 있으면 3
	assert_bool(int(res["exit"]) == 0 or int(res["exit"]) == 3).override_failure_message("exit %d\n%s" % [int(res["exit"]), out]).is_true()


func test_windowed_gate_unreadable_process_list_waits() -> void:
	var bad := _tmp.path_join("bad.json")
	var f := FileAccess.open(bad, FileAccess.WRITE)
	f.store_string("{not json")
	f.close()
	var res := _gate_preflight(bad)
	var out := String(res["output"])
	assert_str(out).override_failure_message(out).contains("WINDOWED_GATE RESULT: WAITING reason=others_unknown")
	assert_int(int(res["exit"])).is_equal(6)


## P7-J2(D-139 · D-143 — E 게이트 PT02): `pt02.json`(format boko.pt02_verdict — 게이트 값 overall · 표준 출력 PT02_OVERALL)도 다른 PT 항목과 같은 꼴로
## 찾는다(docs/release/perf 아래 재귀 · 경로에 _P7 · format). 행 = REQ-PROC-173(메모리 누수 확인 — PT-02 허브 노드 수 · orphan 정확 기준).
## 견본 ev_p7_complete = PRESENT · ev_p7_partial = NOT_RUN(위 재생 시험이 기대 파일과 대조), 여기서는 꼴이 틀린 · 경로에 _P7이 없는 경우를 직접 본다.
## 고치기 전: 항목이 없어 PT02 상태가 없다(재생 = MISMATCH "PT02=None")
func _ev_pt02(case_name: String, rel_dir: String, fmt: String) -> Dictionary:
	var repo := _tmp.path_join(case_name)
	if not rel_dir.is_empty():
		var d := repo.path_join(rel_dir)
		DirAccess.make_dir_recursive_absolute(d)
		var f := FileAccess.open(d.path_join("pt02.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify({"format": fmt, "overall": {"verdict": "MET", "devices": ["ref_dev"]}}))
		f.close()
	else:
		DirAccess.make_dir_recursive_absolute(repo.path_join("docs/release/perf"))
	var out_file := _tmp.path_join(case_name + "_evidence.json")
	var res := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root() + "/tools/ci/check_required_tests.py",
		"--evidence", "--phase", "7", "--repo", repo, "--out", out_file]), 60)
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(out_file))
	var item := {}
	for it: Variant in (doc["items"] as Array):
		if String((it as Dictionary)["id"]) == "PT02":
			item = it
	var row := {}
	for r: Variant in (doc["rows"] as Array):
		if String((r as Dictionary)["row"]) == "REQ-PROC-173":
			row = r
	return {"output": String(res["output"]), "item": item, "row": row}


func test_evidence_pt02_item() -> void:
	assert_str(String((_expected("ev_p7_complete")["items"] as Dictionary)["PT02"])).is_equal("PRESENT")
	assert_str(String((_expected("ev_p7_partial")["items"] as Dictionary)["PT02"])).is_equal("NOT_RUN")
	var ok := _ev_pt02("pt02_ok", "docs/release/perf/data/2026-12-20_M4-DEV_P7/2026-12-20_M4-DEV_P7_soak_abc1234-2", "boko.pt02_verdict")
	assert_str(String(ok["output"])).override_failure_message(String(ok["output"])).contains("EVIDENCE_ITEM PT02 PRESENT files=1")
	assert_str(JSON.stringify(ok["row"])).contains("PT02")
	var bad := _ev_pt02("pt02_fmt", "docs/release/perf/data/2026-12-20_M4-DEV_P7/x", "boko.pt05_verdict")
	assert_str(String((bad["item"] as Dictionary).get("status", ""))).is_equal("INCOMPLETE")
	assert_array((bad["item"] as Dictionary).get("missing_fields", []) as Array).contains_exactly(["format"])
	var no_p7 := _ev_pt02("pt02_nop7", "docs/release/perf/judge", "boko.pt02_verdict")      # 경로에 _P7 없음 — E 게이트 이름 규칙(P7-T C-T-3)
	assert_str(String((no_p7["item"] as Dictionary).get("status", ""))).is_equal("NOT_RUN")
	var none := _ev_pt02("pt02_none", "", "")
	assert_str(String((none["item"] as Dictionary).get("status", ""))).is_equal("NOT_RUN")
