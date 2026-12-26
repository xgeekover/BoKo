extends GdUnitTestSuite
## P7-T CI 도구 자기 시험(계획 표 밖 — ID 태그 없음, 계획 합계 665 불변):
## ① 창 폴더(tests/ui/) BUG-* 태그의 R3 · R5를 W1 XML(gdunit_wnd)에서 찾기 — C8 견본 c8_windowed_bug(PASS) · c8_windowed_bug_headless_only(FAIL R3 · R5)
## ② E 게이트 최소판 check_required_tests.py --evidence — 견본 ev_p7_complete(COMPLETE) · ev_p7_partial(INCOMPLETE) + 명세 없는 Phase = NO_SPEC
## ③ run_windowed_gate.sh "다른 Godot · CI 프로세스 0" 확인 — 가짜 프로세스 목록(BOKO_PS_SNAPSHOT_JSON)으로: 다른 것 있음 → WAITING
##    reason=other_godot 종료 6 · 자기 · 조상 · 자손만 → others=0 · 못 읽음 → others_unknown 종료 6.
## ④ (P7-T2 — D-155 Q-I2-3) run_windowed_gate.sh 1b) 모니터 = 하나 · 정확히 2560×1440 — 가짜 모니터 정보(BOKO_DISPLAY_PROFILE_JSON) + 잠금 시험 값
##    (BOKO_SCREEN_LOCK_STATE — --preflight에서만)으로: 작거나 · 크거나 · 둘이면 WAITING reason=monitor 종료 5, 둘째가 꺼져 있으면 READY.
##    (D-158) --monitor <W>x<H> = 기대 크기만 바꿈(1920×1080 하나 READY · 2560×1440 · 둘 = WAITING) · 꼴이 틀리면 사용법 종료 2.
## ⑤ (P7-T2 — D-145 · D-155) check_path_length.py: 한도 안 PASS · 넘으면 WARN(종료 0) · git 밖 사본 = 폴더 훑기(build 뺌) · 목록 못 읽음 FAIL 종료 1 · 사용법 2.
## ⑥ (P7-T2) 판정 PL1: 기록 재생 견본 self_12에 C4_paths 단계를 심어 PASS → pass · WARN → warn(+ 경고 줄, 실패로 세지 않음) · 표식 없음 · 끝 줄 아님 · FAIL → fail.
## ⑦ (P7-T2 — D-157 Q-P-3) E 게이트 PT02 = format + overall.verdict(MET · NOT_MET · UNDECIDABLE · NO_DATA) — 없거나 값 밖이면 INCOMPLETE.
## ⑧ (P7-T2 — D-160) 판정 W2: 기록 재생 견본 self_w2_pass의 W2 로그를 `PASS_WITH_SKIPS … skipped=…`로 바꾸면 warn(+ 경고 줄 · 실패로 세지 않음) · 종료 ≠ 0이면 fail.
## 견본은 tests/fixtures/ci_selftest/(judge_ci.py --selftest가 매번 지금의 도구를 돌린다 — test_ci_selftest.gd의 전체 자기 검증도 같은 견본을 돈다).
## TEST_PLAN §5.6 v0.7.29 · 근거 docs/phase-reports/PHASE7_NOTES_T.md.

const FIXTURES := "res://tests/fixtures/ci_selftest"
const WORK := "test/ci_tools_p7"

var _tmp := ""
var _n_display := 0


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


## display = 가짜 모니터 정보(비면 2560×1440 하나) · lock_state = "" 실제 ioreg | "locked" | "unlocked"(시험 값 — --preflight에서만 쓰임)
func _gate_preflight(snapshot: String, display: Dictionary = {}, lock_state: String = "", extra: Array = []) -> Dictionary:
	_n_display += 1
	var display_file := _tmp.path_join("display_%d.json" % _n_display)
	var f := FileAccess.open(display_file, FileAccess.WRITE)
	f.store_string(JSON.stringify(display if not display.is_empty() else _displays([["2560 x 1440 @ 60.00Hz", true]])))
	f.close()
	var env := {"BOKO_PS_SNAPSHOT_JSON": snapshot, "BOKO_DISPLAY_PROFILE_JSON": display_file}
	if not lock_state.is_empty():
		env["BOKO_SCREEN_LOCK_STATE"] = lock_state
	var argv := PackedStringArray(["/bin/bash", SubprocessRunner.repo_root() + "/tools/development/run_windowed_gate.sh", "--preflight", "--allow-dirty", "--phase", "7"])
	for e: Variant in extra:
		argv.append(String(e))
	return SubprocessRunner.run(argv, 60, env)


## (P7-T2) 가짜 모니터 정보(system_profiler -json SPDisplaysDataType 꼴): screens = [[해상도 글, 주 모니터?, (켜짐? — 없으면 켜짐)], …]
func _displays(screens: Array) -> Dictionary:
	var ndrvs: Array = []
	for s: Variant in screens:
		var a := s as Array
		var d := {"_spdisplays_resolution": String(a[0]), "spdisplays_main": "spdisplays_yes" if bool(a[1]) else "spdisplays_no"}
		if a.size() > 2 and not bool(a[2]):
			d["spdisplays_online"] = "spdisplays_no"
		ndrvs.append(d)
	return {"SPDisplaysDataType": [{"spdisplays_ndrvs": ndrvs}]}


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
## (P7-T2 — D-157 Q-P-3) overall = pt02.json의 overall 칸(null이면 칸을 빼고 씀)
func _ev_pt02(case_name: String, rel_dir: String, fmt: String, overall: Variant = {"verdict": "MET", "devices": ["ref_dev"]}) -> Dictionary:
	var repo := _tmp.path_join(case_name)
	if not rel_dir.is_empty():
		var d := repo.path_join(rel_dir)
		DirAccess.make_dir_recursive_absolute(d)
		var doc := {"format": fmt}
		if overall != null:
			doc["overall"] = overall
		var f := FileAccess.open(d.path_join("pt02.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify(doc))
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
	# (P7-T2 — D-157 Q-P-3 · D-144 ④) 게이트 값 칸 overall.verdict 필수: 없으면 · 값이 넷 밖이면 INCOMPLETE(빠진 칸 = overall.verdict 하나), NO_DATA는 있음
	var where := "docs/release/perf/data/2026-12-20_M4-DEV_P7/2026-12-20_M4-DEV_P7_soak_abc1234-2"
	var no_overall := _ev_pt02("pt02_no_overall", where, "boko.pt02_verdict", null)
	assert_str(String((no_overall["item"] as Dictionary).get("status", ""))).override_failure_message(String(no_overall["output"])).is_equal("INCOMPLETE")
	assert_array((no_overall["item"] as Dictionary).get("missing_fields", []) as Array).contains_exactly(["overall.verdict"])
	assert_str(String(no_overall["output"])).contains("EVIDENCE_ITEM PT02 INCOMPLETE files=1 missing=overall.verdict")
	var odd := _ev_pt02("pt02_odd_verdict", where, "boko.pt02_verdict", {"verdict": "PASS", "devices": ["ref_dev"]})
	assert_array((odd["item"] as Dictionary).get("missing_fields", []) as Array).contains_exactly(["overall.verdict"])
	var flat := _ev_pt02("pt02_flat_overall", where, "boko.pt02_verdict", "MET")      # overall이 사전이 아님
	assert_array((flat["item"] as Dictionary).get("missing_fields", []) as Array).contains_exactly(["overall.verdict"])
	var no_data := _ev_pt02("pt02_no_data", where, "boko.pt02_verdict", {"verdict": "NO_DATA", "devices": []})
	assert_str(String((no_data["item"] as Dictionary).get("status", ""))).override_failure_message(String(no_data["output"])).is_equal("PRESENT")


## (P7-T2 — D-155 Q-I2-3) 게이트 모니터 조건 = 켜진 모니터 하나 · 주 모니터 논리 크기 정확히 2560×1440. 잠금은 시험 값 unlocked(화면이 잠긴 CI에서도 1b)까지 감).
func test_windowed_gate_monitor_must_be_single_2560x1440() -> void:
	if OS.get_name() != "macOS":
		return   # 1b)는 macOS만 본다(다른 OS = display=skipped(not macOS) — P8)
	var quiet := _snapshot("quiet", [])
	var cases: Array = [
		# [모니터들, 기대 종료 코드, 결과 줄에 들어 있어야 할 글]
		[[["2560 x 1440 @ 60.00Hz", true]], 0, "WINDOWED_GATE RESULT: READY phase=7 display=single 2560x1440(source=file) need=single 2560x1440(from=default)"],
		[[["1920 x 1080 @ 60.00Hz", true]], 5, "WINDOWED_GATE RESULT: WAITING reason=monitor main=1920x1080 displays=1 need=single 2560x1440 source=file need_from=default"],
		[[["3840 x 2160 @ 60.00Hz", true]], 5, "WINDOWED_GATE RESULT: WAITING reason=monitor main=3840x2160 displays=1"],
		[[["2560 x 1440 @ 60.00Hz", true], ["1920 x 1080 @ 60.00Hz", false]], 5, "WINDOWED_GATE RESULT: WAITING reason=monitor main=2560x1440 displays=2"],
		[[["2560 x 1440 @ 60.00Hz", true], ["1920 x 1080 @ 60.00Hz", false, false]], 0, "WINDOWED_GATE RESULT: READY phase=7 display=single 2560x1440"],
		[[["2560 x 1440 @ 60.00Hz", false]], 5, "WINDOWED_GATE RESULT: WAITING reason=display_unknown"],
	]
	for c: Variant in cases:
		var a := c as Array
		var res := _gate_preflight(quiet, _displays(a[0] as Array), "unlocked")
		var out := String(res["output"])
		assert_str(out).override_failure_message("%s\n%s" % [str(a[0]), out]).contains(String(a[2]))
		assert_int(int(res["exit"])).override_failure_message("%s exit\n%s" % [str(a[0]), out]).is_equal(int(a[1]))
	# (D-158) --monitor 1920x1080 = 기대 크기만 바뀜 — 하나는 그대로 요구 · 다른 크기도 그대로 기다림 · 꼴이 틀리면 사용법(종료 2)
	var opt := ["--monitor", "1920x1080"]
	var mon_cases: Array = [
		[[["1920 x 1080 @ 60.00Hz", true]], 0, "WINDOWED_GATE RESULT: READY phase=7 display=single 1920x1080(source=file) need=single 1920x1080(from=option)"],
		[[["2560 x 1440 @ 60.00Hz", true]], 5, "WINDOWED_GATE RESULT: WAITING reason=monitor main=2560x1440 displays=1 need=single 1920x1080 source=file need_from=option"],
		[[["1920 x 1080 @ 60.00Hz", true], ["1280 x 1024 @ 60.00Hz", false]], 5, "WINDOWED_GATE RESULT: WAITING reason=monitor main=1920x1080 displays=2 need=single 1920x1080"],
	]
	for c: Variant in mon_cases:
		var a := c as Array
		var res := _gate_preflight(quiet, _displays(a[0] as Array), "unlocked", opt)
		var out := String(res["output"])
		assert_str(out).override_failure_message("--monitor %s\n%s" % [str(a[0]), out]).contains(String(a[2]))
		assert_int(int(res["exit"])).override_failure_message("--monitor %s exit\n%s" % [str(a[0]), out]).is_equal(int(a[1]))
	for bad: Variant in ["1920", "x1080", "1920x", "1920x1080x2", "abcxdef"]:
		var res := _gate_preflight(quiet, {}, "unlocked", ["--monitor", bad])
		assert_int(int(res["exit"])).override_failure_message("--monitor %s\n%s" % [String(bad), String(res["output"])]).is_equal(2)
	# (D-204) --displays 2 = 켜진 모니터 수를 선언 — 주 모니터 크기는 똑같이 요구 · 한 대면 오히려 기다림 · 꼴이 틀리면 사용법(종료 2)
	var two := ["--displays", "2"]
	var both: Array = [["2560 x 1440 @ 60.00Hz", true], ["1920 x 1080 @ 60.00Hz", false]]
	for c: Variant in [
		[both, 0, "WINDOWED_GATE RESULT: READY phase=7 display=main-of-2 2560x1440(source=file) need=main-of-2 2560x1440(from=default)"],
		[[["2560 x 1440 @ 60.00Hz", true]], 5, "WINDOWED_GATE RESULT: WAITING reason=monitor main=2560x1440 displays=1 need=main-of-2 2560x1440"],
		[[["1920 x 1080 @ 60.00Hz", true], ["2560 x 1440 @ 60.00Hz", false]], 5, "WINDOWED_GATE RESULT: WAITING reason=monitor main=1920x1080 displays=2 need=main-of-2 2560x1440"],
	]:
		var a := c as Array
		var res := _gate_preflight(quiet, _displays(a[0] as Array), "unlocked", two)
		var out := String(res["output"])
		assert_str(out).override_failure_message("--displays 2 %s\n%s" % [str(a[0]), out]).contains(String(a[2]))
		assert_int(int(res["exit"])).override_failure_message("--displays 2 %s exit\n%s" % [str(a[0]), out]).is_equal(int(a[1]))
	for bad: Variant in ["0", "5", "two", ""]:
		var res := _gate_preflight(quiet, {}, "unlocked", ["--displays", bad])
		assert_int(int(res["exit"])).override_failure_message("--displays %s\n%s" % [String(bad), String(res["output"])]).is_equal(2)
	# 잠금 시험 값 locked = 1)에서 멈춤(모니터를 보기 전) — 시험 값이 실제로 읽히는지
	var locked := _gate_preflight(quiet, _displays([["1920 x 1080 @ 60.00Hz", true]]), "locked")
	assert_str(String(locked["output"])).override_failure_message(String(locked["output"])).contains("WINDOWED_GATE RESULT: WAITING reason=screen_locked")
	assert_int(int(locked["exit"])).is_equal(3)


## (D-204) 모니터 여럿을 선언한 게이트의 끝 확인: 창이 주 모니터에 있었는가 — 시험이 남긴 두 줄로. 없는 줄 · 작은 모니터의 크기 = no
func test_windowed_gate_checks_that_the_windows_were_on_the_main_monitor() -> void:
	var full := "UX_A03_WINDOWS { \"1280x720\": \"real\", \"fullscreen\": \"ok %s\", \"fs1280x720\": \"fs_scaled %s\" }\n"
	var tour := "[w2] screen=%s source=NSScreen.visibleFrame\n"
	var i: int = 0
	for c: Variant in [
		[full % ["2560x1440", "2560x1440"], tour % "2560x1332", 0, "windows_on_main=yes fullscreen=2560x1440 w2_screen=2560x1332"],
		[full % ["1920x1080", "1920x1080"], tour % "2560x1332", 1, "windows_on_main=no fullscreen=1920x1080"],
		[full % ["2560x1440", "2560x1440"], tour % "1920x1055", 1, "windows_on_main=no"],
		["", tour % "2560x1332", 1, "windows_on_main=no fullscreen=? "],
		[full % ["2560x1440", "2560x1440"], "", 1, "w2_screen=?"],
	]:
		var a := c as Array
		i += 1
		var run_dir := _tmp.path_join("displays_run_%d" % i)
		_write(run_dir.path_join("logs/W1_gdunit_wnd.log"), String(a[0]))
		_write(run_dir.path_join("logs/W2_ui_w2.log"), String(a[1]))
		var res := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root() + "/tools/development/gate_displays.py", run_dir, "2560", "1440"]), 60, {})
		var out := String(res["output"])
		assert_str(out).override_failure_message("case %d\n%s" % [i, out]).contains(String(a[3]))
		assert_int(int(res["exit"])).override_failure_message("case %d exit\n%s" % [i, out]).is_equal(int(a[2]))


## (D-210) macOS의 bash 3.2는 `$이름` 바로 뒤의 한글 첫 바이트까지 이름으로 읽는다(UTF-8 로캘 · set -u → unbound variable) — 중괄호로 이름을 닫는다
func test_shell_variables_are_closed_before_korean_text() -> void:
	var root := SubprocessRunner.repo_root()
	var listed := SubprocessRunner.run(PackedStringArray(["git", "-C", root, "ls-files", "*.sh"]), 30)
	var open_name := RegEx.create_from_string("(?m)^[^#\\n]*\\$[A-Za-z_][A-Za-z0-9_]*[^\\x00-\\x7F]")
	assert_bool(open_name.search("echo \"모니터 $N대\"") != null).is_true()
	assert_bool(open_name.search("echo \"모니터 ${N}대\"") == null).is_true()
	var files := String(listed["output"]).strip_edges().split("\n", false)
	assert_int(files.size()).is_greater(10)
	var found: Array[String] = []
	for f: String in files:
		for m: RegExMatch in open_name.search_all(FileAccess.get_file_as_string(root.path_join(f))):
			found.append("%s: %s" % [f, m.get_string()])
	assert_array(found).override_failure_message("\n".join(found)).is_empty()


## (D-210) 창 단계만 다시 돌리기 — 불합격한 실행 · 다른 커밋 · 없는 실행은 거절한다(실행을 통과로 바꾸는 길이 아니다)
func test_window_rerun_refuses_a_run_that_did_not_pass() -> void:
	var tool := SubprocessRunner.repo_root() + "/tools/development/rerun_gate_windows.py"
	var id := "test-rerun-%d" % OS.get_process_id()
	var run_dir := SubprocessRunner.repo_root().path_join("build/ci").path_join(id)
	var run := {"phase": 8, "windowed": true, "w2": true, "dirty": false, "commit": "0000000000000000000000000000000000000000"}
	_write(run_dir.path_join("run.json"), JSON.stringify(run))
	var outs: Array[String] = []
	for v: String in ["FAIL", "PASS"]:
		_write(run_dir.path_join("verdict.json"), JSON.stringify({"result": v}))
		var res := SubprocessRunner.run(PackedStringArray(["python3", "-I", tool, id, "--monitor", "1920x1080"]), 60, {})
		assert_int(int(res["exit"])).override_failure_message(String(res["output"])).is_equal(4)
		outs.append(String(res["output"]))
	for f: String in ["run.json", "verdict.json"]:
		DirAccess.remove_absolute(run_dir.path_join(f))
	DirAccess.remove_absolute(run_dir)
	assert_str(outs[0]).contains("WINDOW_RERUN RESULT: REFUSED").contains("verdict=FAIL")
	assert_str(outs[1]).contains("not the same clean commit")
	var none := SubprocessRunner.run(PackedStringArray(["python3", "-I", tool, id, "--monitor", "1920x1080"]), 60, {})
	assert_str(String(none["output"])).contains("verdict=missing")
	assert_int(int(SubprocessRunner.run(PackedStringArray(["python3", "-I", tool, id]), 60, {})["exit"])).is_equal(2)


func _write(file_path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(file_path.get_base_dir())
	var f := FileAccess.open(file_path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _path_length(repo: String, extra: Array = []) -> Dictionary:
	var argv := PackedStringArray(["python3", "-I", SubprocessRunner.repo_root() + "/tools/ci/check_path_length.py", "--repo", repo])
	for e: Variant in extra:
		argv.append(String(e))
	return SubprocessRunner.run(argv, 60)


## (P7-T2 — D-145 · D-155) C4_paths 도구 — 경로 글자 수(저장소 기준) · 경고 검사(넘어도 종료 0)
func test_path_length_check_marks_and_exit_codes() -> void:
	var repo := _tmp.path_join("paths_git")
	_write(repo.path_join("short.txt"), "a")                 # 9자
	_write(repo.path_join("aaaa/bbbb/cccc.txt"), "b")        # 18자
	var init := SubprocessRunner.run(PackedStringArray(["git", "-C", repo, "init", "-q"]), 30)
	assert_int(int(init["exit"])).override_failure_message(String(init["output"])).is_equal(0)
	var add := SubprocessRunner.run(PackedStringArray(["git", "-C", repo, "add", "short.txt", "aaaa/bbbb/cccc.txt"]), 30)
	assert_int(int(add["exit"])).override_failure_message(String(add["output"])).is_equal(0)
	_write(repo.path_join("untracked_file_with_a_much_longer_name.txt"), "c")   # 추적 안 함 — git 근거면 세지 않는다
	var ok := _path_length(repo, ["--max", "18"])
	assert_str(String(ok["output"])).override_failure_message(String(ok["output"])).contains(
			"PATH_LENGTH RESULT: PASS max=18 limit=18 over=0 files=2 clone_root_budget=240 source=git longest=aaaa/bbbb/cccc.txt")
	assert_int(int(ok["exit"])).is_equal(0)
	var warn := _path_length(repo, ["--max", "17", "--group-depth", "2"])
	var wout := String(warn["output"])
	assert_str(wout).override_failure_message(wout).contains("PATH_LENGTH_OVER 18 aaaa/bbbb/cccc.txt")
	assert_str(wout).contains("PATH_LENGTH_GROUP 1 18 aaaa/bbbb")
	assert_str(wout).contains("PATH_LENGTH RESULT: WARN max=18 limit=17 over=1 files=2 clone_root_budget=240 source=git")
	assert_int(int(warn["exit"])).is_equal(0)      # 경고 검사 — 넘어도 종료 0(V2 그대로 · 판정 PL1 = warn)
	# git 작업 트리 맨 위가 아니면(selftest_live.py의 .git 없는 사본) 폴더를 훑는다 — build · .godot · .git · __pycache__ 폴더는 뺀다
	var plain := _tmp.path_join("paths_plain")
	_write(plain.path_join("aaaa/bbbb/cccc.txt"), "b")
	_write(plain.path_join("build/a_much_longer_ignored_folder/name.txt"), "x")
	var walk := _path_length(plain)
	assert_str(String(walk["output"])).override_failure_message(String(walk["output"])).contains(
			"PATH_LENGTH RESULT: PASS max=18 limit=230 over=0 files=1 clone_root_budget=240 source=walk")
	var gone := _path_length(_tmp.path_join("no_such_dir"))
	assert_str(String(gone["output"])).contains("PATH_LENGTH RESULT: FAIL reason=list_failed")
	assert_int(int(gone["exit"])).is_equal(1)
	assert_int(int(_path_length(repo, ["--max", "0"])["exit"])).is_equal(2)
	assert_int(int(_path_length(repo, ["--max", "260"])["exit"])).is_equal(2)


## (P7-T2) PL1 견본: 기록 재생 견본 self_12/run(PASS)을 dst로 복사하고 C4_extract 뒤에 C4_paths 단계(종료 코드 code · 로그 text)를 심는다.
## 재생 문맥 mtimes에 새 로그를 C4_extract 로그와 같은 시각으로 넣는다(V9 신선도). code < 0 = 심지 않음(C4_paths가 없던 옛 실행).
const PL1_PLANT := """
import json, os, shutil, sys
src, dst, code, text = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4]
shutil.copytree(src, dst)
rp = os.path.join(dst, "run.json")
run = json.load(open(rp, encoding="utf-8"))
i = [s["id"] for s in run["stages"]].index("C4_extract")
st = dict(run["stages"][i], id="C4_paths", name="path_length", cmd=["python3", "-I", "<repo>/tools/ci/check_path_length.py", "--repo", "<repo>"], exit=code, log="logs/C4_paths.log")
_ = code >= 0 and run["stages"].insert(i + 1, st)
open(rp, "w", encoding="utf-8").write(json.dumps(run, indent=1))
_ = code >= 0 and open(os.path.join(dst, "logs", "C4_paths.log"), "w", encoding="utf-8").write(text)
cp = os.path.join(dst, "replay_context.json")
ctx = json.load(open(cp, encoding="utf-8"))
ctx["mtimes"]["logs/C4_paths.log"] = ctx["mtimes"]["logs/C4_extract.log"]
open(cp, "w", encoding="utf-8").write(json.dumps(ctx, indent=1))
"""


## → {"output", "pl1"(PL1 상태 — 없으면 ""), "verdict"(CI_VERDICT 줄)}
func _pl1(case_name: String, code: int, log_text: String) -> Dictionary:
	var dst := _tmp.path_join("pl1_" + case_name)
	# 스크립트는 파일로 넘긴다 — OS.execute(출력 읽기)는 인수를 큰따옴표로 감싼 명령 줄로 돌려 인수 속 큰따옴표가 깨진다
	var script_file := _tmp.path_join("pl1_plant.py")
	if not FileAccess.file_exists(script_file):
		_write(script_file, PL1_PLANT)
	var plant := SubprocessRunner.run(PackedStringArray(["python3", "-I", script_file,
		ProjectSettings.globalize_path(FIXTURES + "/self_12/run"), dst, str(code), log_text]), 60)
	assert_int(int(plant["exit"])).override_failure_message(String(plant["output"])).is_equal(0)
	var res := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root() + "/tools/ci/judge_ci.py", dst, "--replay"]), 120)
	var out := String(res["output"])
	var rx := RegEx.create_from_string("(?m)^PL1 +(\\S+) ")
	var m := rx.search(out)
	var vx := RegEx.create_from_string("(?m)^CI_VERDICT RESULT: .*$")
	var v := vx.search(out)
	return {"output": out, "pl1": m.get_string(1) if m != null else "", "verdict": v.get_string() if v != null else ""}


## (P7-T2 — D-145 · D-155) 판정 PL1 — C4_paths 마지막 줄 표식 하나로 pass | warn(실패로 세지 않음) | fail
func test_pl1_judges_path_length_marker() -> void:
	var warn_mark := "PATH_LENGTH RESULT: WARN max=255 limit=230 over=255 files=11356 clone_root_budget=3 source=git longest=docs/x.json"
	var old := _pl1("old_run", -1, "")
	assert_str(String(old["pl1"])).override_failure_message(String(old["output"])).is_equal("")      # 단계가 없던 실행 = 검사 없음
	assert_str(String(old["verdict"])).is_equal("CI_VERDICT RESULT: PASS failed_checks=0")
	var ok := _pl1("pass", 0, "PATH_LENGTH RESULT: PASS max=140 limit=230 over=0 files=11356 clone_root_budget=118 source=git longest=docs/y.md\n")
	assert_str(String(ok["pl1"])).override_failure_message(String(ok["output"])).is_equal("pass")
	assert_str(String(ok["verdict"])).is_equal("CI_VERDICT RESULT: PASS failed_checks=0")
	var warn := _pl1("warn", 0, "PATH_LENGTH_OVER 255 docs/x.json\n" + warn_mark + "\n")
	assert_str(String(warn["pl1"])).override_failure_message(String(warn["output"])).is_equal("warn")
	assert_str(String(warn["output"])).contains(
			"WARN PL1 tracked path max 255 > 230 chars (255 files) — Windows clone needs a folder ≤ 3 chars or core.longpaths (D-145)")
	assert_str(String(warn["verdict"])).is_equal("CI_VERDICT RESULT: PASS failed_checks=0")      # 경고는 실패로 세지 않는다
	var no_mark := _pl1("no_marker", 0, "PATH_LENGTH_OVER 255 docs/x.json\n")
	assert_str(String(no_mark["pl1"])).override_failure_message(String(no_mark["output"])).is_equal("fail")
	var not_last := _pl1("not_last", 0, warn_mark + "\nextra line\n")
	assert_str(String(not_last["pl1"])).override_failure_message(String(not_last["output"])).is_equal("fail")
	var failed := _pl1("fail_marker", 1, "PATH_LENGTH RESULT: FAIL reason=list_failed detail=x\n")
	assert_str(String(failed["pl1"])).override_failure_message(String(failed["output"])).is_equal("fail")
	assert_str(String(failed["output"])).contains("C4_paths:1")       # V2(C4 단계 종료 0)도 함께 실패
	assert_str(String(failed["verdict"])).is_equal("CI_VERDICT RESULT: FAIL failed_checks=2")


## (P7-T2 — D-160) 견본 run 폴더를 dst로 복사하고 단계 stage의 종료 코드 · 로그 글을 바꾼다
const STAGE_PLANT := """
import json, os, shutil, sys
src, dst, stage, code, text = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]), sys.argv[5]
shutil.copytree(src, dst)
rp = os.path.join(dst, "run.json")
run = json.load(open(rp, encoding="utf-8"))
st = [s for s in run["stages"] if s["id"] == stage][0]
st["exit"] = code
open(rp, "w", encoding="utf-8").write(json.dumps(run, indent=1))
open(os.path.join(dst, st["log"]), "w", encoding="utf-8").write(text)
"""


## → judge_ci.py --replay 출력(견본 fixture/run을 복사해 stage 로그 · 종료 코드를 바꾼 뒤)
func _judge_with_stage_log(fixture: String, case_name: String, stage: String, code: int, log_text: String) -> String:
	var script_file := _tmp.path_join("stage_plant.py")
	if not FileAccess.file_exists(script_file):
		_write(script_file, STAGE_PLANT)
	var dst := _tmp.path_join("stage_" + case_name)
	var plant := SubprocessRunner.run(PackedStringArray(["python3", "-I", script_file,
		ProjectSettings.globalize_path(FIXTURES + "/" + fixture + "/run"), dst, stage, str(code), log_text]), 60)
	assert_int(int(plant["exit"])).override_failure_message(String(plant["output"])).is_equal(0)
	return String(SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root() + "/tools/ci/judge_ci.py", dst, "--replay"]), 120)["output"])


## (P7-T2 — Queen D-160) W2 건너뜀(창 조건) = warn — 통과로 세지 않고 실패도 아님
func test_w2_skips_are_judged_warn_not_pass() -> void:
	var skip_log := "[w2] screen=1920x972 source=NSScreen.visibleFrame\n[w2] 1280x720 UI_TOUR RESULT: PASS shots=8 missing=none waiting=world_map,reward\n" \
			+ "W2_SKIP 1920x1080 got=1920x931 reason=window 1920x1080 does not fit the usable screen 1920x972 (title bar 40)\n" \
			+ "W2_RESULT: PASS_WITH_SKIPS shots=32 expected=32 review=0 candidates=0 waiting=world_map,reward missing=none skipped=1920x1080,2560x1080,1920x1200\n"
	var out := _judge_with_stage_log("self_w2_pass", "w2_skips", "W2", 0, skip_log)
	assert_str(out).override_failure_message(out).contains("W2   warn           W2_RESULT: PASS_WITH_SKIPS")
	assert_str(out).contains("WARN W2 건너뜀(창 조건 — 통과 아님, D-160) — 해상도 1920x1080,2560x1080,1920x1200")
	assert_str(out).contains("CI_VERDICT RESULT: PASS failed_checks=0")
	var bad_exit := _judge_with_stage_log("self_w2_pass", "w2_skips_exit1", "W2", 1, skip_log)
	assert_str(bad_exit).override_failure_message(bad_exit).contains("W2   fail")
	var plain := _judge_with_stage_log("self_w2_pass", "w2_plain", "W2", 0,
			"W2_RESULT: PASS shots=8 expected=8 review=0 candidates=0 waiting=world_map,reward missing=none skipped=none\n")
	assert_str(plain).override_failure_message(plain).contains("W2   pass")      # 건너뜀 없음 = 예전 그대로 pass
	assert_str(plain).not_contains("W2 건너뜀")
