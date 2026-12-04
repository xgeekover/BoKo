extends GdUnitTestSuite
## 측정 실행 도구 — 런처 `tests/performance/launcher/run_bench.sh` · 측정 행렬 `run_matrix.sh` · 벤치 실행기의 빌드 출처 ·
## `tools/development/build_windows_bench.sh --step build-info`(PERFORMANCE_PLAN §3.1 MC-1·MC-2·MC-6 · §3.2 · §10.2) — 계획 표 밖 회귀 시험
## (ID 없음 — Phase 2 수정 라운드 B-08·B-09·B-10·Queen E-7·N-D13).
## **대역**: 실행 파일 = 이 시험이 쓰는 가짜 벤치 실행 파일(bash — 받은 인수를 적고 결과 파일 하나를 쓴다, Godot을 띄우지 않음) ·
##   프로세스 목록·load average = 런처의 시험 전용 주입(`--process-list-file`·`--load-override` — 이 컴퓨터의 다른 작업과 무관하게).
## **실물**: 런처·행렬(bash 3.2) · summarize_bench.py · build_windows_bench.sh build-info 단계 · bench_runner.gd 정적 함수 ·
##   `--check-conditions`의 실제 `ps`(이 시험을 돌리는 Godot 자신이 실행 파일로 잡히는지).

const LAUNCHER := "tests/performance/launcher/run_bench.sh"
const MATRIX := "tests/performance/launcher/run_matrix.sh"
const BUILD := "tools/development/build_windows_bench.sh"
const SUMMARIZE := "tools/development/summarize_bench.py"
const BenchRunner = preload("res://tests/performance/bench/bench_runner.gd")
const ROOT_REL := "test/bench_launcher"
const QUIET: Array[String] = ["/bin/zsh", "/usr/bin/perl", "/Volumes/work/Boko/build/helper_tool", "  /Users/me/Boko/tools/ci/to", "sleep", "bash"]
const GODOTS: Array[String] = ["/Applications/Godot.app/Contents/MacOS/Godot", "/opt/homebrew/bin/godot",
		"/Users/me/Boko/build/macos_bench_local/BoKo_bench"]
const FAKE_EXE := """#!/bin/bash
# 가짜 벤치 실행 파일(시험 전용): 받은 인수를 args.txt에 적고 boko.perf_result 하나를 쓴 뒤 끝난다
out=""; id=""
for a in "$@"; do case "$a" in --bench-out=*) out="${a#--bench-out=}" ;; --run-id=*) id="${a#--run-id=}" ;; esac; done
printf '%s\\n' "$@" > "$out/args.txt"
printf '{"format":"boko.perf_result","run_id":"%s","bench_id":"X","result":"COMPLETED","frames":3,"window_s":1.0,"frame_ms":[16.6,16.7,16.8],"summary":{"fps_avg":60.0},"settings":{"quality":"low","resolution":"1280x720","render_scale":1.0,"vsync":true},"device":{"os":"macOS","threads":8},"build":{"git_commit":"unknown","git_dirty":null,"source":"none"},"gpu_timer_supported":false}\\n' "$id" > "$out/$id.json"
echo "BOKO_BENCH RESULT: COMPLETED bench=X rep=1 file=$id.json"
"""

var _root := ""


func before_test() -> void:
	_root = SubprocessRunner.fresh_dir(ROOT_REL)


func after_test() -> void:
	SubprocessRunner.remove_tree(_root)


# ------------------------------------------------------------------------------------------------ 보조
func _write(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _list(file_name: String, names: Array[String]) -> String:
	var p := _root.path_join(file_name)
	_write(p, "\n".join(PackedStringArray(names)) + "\n")
	return p


func _fake_exe(dir_name: String) -> String:
	var p := _root.path_join(dir_name).path_join("BoKo_bench")
	_write(p, FAKE_EXE)
	OS.execute("/bin/chmod", PackedStringArray(["+x", p]))
	return p


## 셸 스크립트 실행 + 예상 밖 오류 줄 0(DT-12 — 하위 프로세스는 출력으로 본다: bash 3.2 set -u·문법·없는 명령·파이썬 예외)
func _sh(script: String, args: Array, timeout_s: int = 120) -> Dictionary:
	var argv := PackedStringArray(["/bin/bash", SubprocessRunner.repo_root().path_join(script)])
	for a: Variant in args:
		argv.append(String(a))
	var r := SubprocessRunner.run(argv, timeout_s)
	var out := String(r["output"])
	for bad: String in ["unbound variable", "syntax error", "command not found", "integer expression expected", "Traceback", "ERROR:"]:
		assert_str(out).override_failure_message("%s %s printed '%s':\n%s" % [script, str(args), bad, out]).not_contains(bad)
	return r


func _json(path: String) -> Dictionary:
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK or typeof(parser.data) != TYPE_DICTIONARY:
		return {}
	return parser.data


func _json_text(text: String) -> Dictionary:
	var i := text.find("{")
	var parser := JSON.new()
	if i < 0 or parser.parse(text.substr(i)) != OK or typeof(parser.data) != TYPE_DICTIONARY:
		return {}
	return parser.data


## out 아래 <stamp>/<run_id>/ 실행 폴더들(이름 순)
func _run_dirs(out: String) -> Array[String]:
	var found: Array[String] = []
	if not DirAccess.dir_exists_absolute(out):
		return found
	for stamp: String in DirAccess.get_directories_at(out):
		for rid: String in DirAccess.get_directories_at(out.path_join(stamp)):
			found.append(out.path_join(stamp).path_join(rid))
	found.sort()
	return found


func _summarize(session: String) -> Dictionary:
	var out_dir := session + "_summary"
	var r := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root().path_join(SUMMARIZE), session, out_dir]), 60)
	assert_str(String(r["output"])).not_contains("Traceback")
	var s := _json(out_dir.path_join("summary.json"))
	s["_tables"] = FileAccess.get_file_as_string(out_dir.path_join("tables.md"))
	return s


# ------------------------------------------------------------------------------------------------ N-D13 · MC-1
# MC-1은 다른 Godot·BoKo **실행 파일**만 센다 — 명령줄에 저장소 경로(…/Boko/…)가 든 셸·perl·도구는 세지 않는다(N-D13).
func test_mc1_counts_only_godot_and_boko_executables() -> void:
	var quiet := _json_text(String(_sh(LAUNCHER, ["--check-conditions", "--process-list-file", _list("quiet.txt", QUIET),
			"--load-override", "0.3"])["output"]))
	assert_int(int(quiet.get("other_godot_processes", -1))).override_failure_message(str(quiet)).is_equal(0)
	assert_str(String(quiet.get("process_count_method", ""))).is_equal("executable_name")
	assert_bool(bool(quiet.get("mc1_ok", false))).is_true()
	var busy_names: Array[String] = QUIET.duplicate()
	busy_names.append_array(GODOTS)
	var busy := _json_text(String(_sh(LAUNCHER, ["--check-conditions", "--process-list-file", _list("busy.txt", busy_names),
			"--load-override", "0.3"])["output"]))
	assert_int(int(busy.get("other_godot_processes", -1))).is_equal(3)
	assert_bool(bool(busy.get("mc1_ok", true))).is_false()
	# 실제 ps: 이 시험을 돌리는 Godot 자신이 실행 파일 이름으로 잡힌다(0이면 ps 경로가 망가진 것)
	var live := _json_text(String(_sh(LAUNCHER, ["--check-conditions"])["output"]))
	assert_int(int(live.get("other_godot_processes", 0))).override_failure_message(str(live)).is_greater_equal(1)


# ------------------------------------------------------------------------------------------------ E-7 · B-10
# MC-1이 기다려도 안 맞으면 측정을 시작하지 않는다(skipped.json · 실행 파일을 부르지 않음 · 요약이 SKIPPED로 셈).
func test_mc1_failure_waits_then_does_not_start_the_run() -> void:
	var exe := _fake_exe("bin")
	var out := _root.path_join("s_mc1")
	var busy_names: Array[String] = QUIET.duplicate()
	busy_names.append(GODOTS[0])
	var r := _sh(LAUNCHER, ["--exe", exe, "--out", out, "--bench", "BENCH-00", "--tag", "1280-low", "--process-list-file",
			_list("busy1.txt", busy_names), "--load-override", "0.3", "--mc-wait", "2", "--mc-poll", "1"])
	assert_int(int(r["exit"])).override_failure_message(String(r["output"])).is_equal(0)
	assert_str(String(r["output"])).contains("SKIPPED")
	var dirs := _run_dirs(out)
	assert_int(dirs.size()).is_equal(1)
	assert_bool(FileAccess.file_exists(dirs[0].path_join("skipped.json"))).is_true()
	assert_bool(FileAccess.file_exists(dirs[0].path_join("args.txt"))).override_failure_message("exe was started").is_false()
	var cond := _json(dirs[0].path_join("conditions.json"))
	assert_bool(bool(cond["mc1_ok"])).is_false()
	assert_int(int(cond["mc_waited_s"])).is_greater_equal(2)
	var s := _summarize(out)
	assert_int(int(((s["checks"] as Dictionary)["mc1"] as Dictionary)["skipped"])).is_equal(1)


# MC-2(부하)가 기다려도 안 맞으면 측정하되 "부하 통제 실패"를 결과에 남기고, 요약은 그 설정을 판정 무효로 센다.
func test_mc2_waits_then_marks_load_control_failed() -> void:
	var exe := _fake_exe("bin")
	var quiet := _list("quiet.txt", QUIET)
	var out := _root.path_join("s_mc2")
	var hot := _sh(LAUNCHER, ["--exe", exe, "--out", out, "--bench", "BENCH-00", "--rep", "1", "--tag", "1280-low",
			"--process-list-file", quiet, "--load-override", "3.5", "--mc-wait", "2", "--mc-poll", "1"])
	assert_str(String(hot["output"])).contains("LOAD_CONTROL_FAILED")
	var calm := _sh(LAUNCHER, ["--exe", exe, "--out", out, "--bench", "BENCH-00", "--rep", "2", "--tag", "1280-low",
			"--process-list-file", quiet, "--load-override", "0.4", "--mc-wait", "0"])
	assert_str(String(calm["output"])).contains("mc2=ok")
	var dirs := _run_dirs(out)
	assert_int(dirs.size()).is_equal(2)
	var c1 := _json(dirs[0].path_join("conditions.json"))
	var c2 := _json(dirs[1].path_join("conditions.json"))
	if float(c1["load_avg_1m_before"]) < 1.0:   # 같은 초에 만들어져 이름 순이 바뀐 경우
		var tmp := c1
		c1 = c2
		c2 = tmp
	assert_bool(FileAccess.file_exists(dirs[0].path_join("args.txt")) and FileAccess.file_exists(dirs[1].path_join("args.txt"))).is_true()
	assert_bool(bool(c1["load_control_failed"])).is_true()
	assert_bool(bool(c1["load_ok"])).is_false()
	assert_int(int(c1["mc_waited_s"])).is_greater_equal(2)
	assert_bool(bool(c2["load_control_failed"])).is_false()
	assert_bool(bool(c2["mc1_ok"])).is_true()
	var s := _summarize(out)
	var mc2: Dictionary = (s["checks"] as Dictionary)["mc2"]
	assert_int(int(mc2["failed"])).is_equal(1)
	assert_int(int(mc2["ok"])).is_equal(1)
	assert_str(String(s["_tables"])).contains("부하 통제 실패")


# ------------------------------------------------------------------------------------------------ B-08
# 측정 빌드의 커밋·dirty는 손으로 넘기지 않는다: 빌드 스크립트가 build_info.json에 쓰고, 벤치 실행기가 실행 파일 옆에서 그것을 읽는다.
# 인수가 없고 build_info.json도 없으면 "unknown"/null(깨끗하다고 적지 않는다). 런처는 build_info.json을 결과 폴더에 복사만 한다.
func test_build_provenance_is_recorded_not_typed() -> void:
	# ① 벤치 실행기(정적 함수)
	assert_dict(BenchRunner.build_provenance({}, {})).is_equal({"git_commit": "unknown", "git_dirty": null, "source": "none", "pck_sha256": ""})
	var info := {"git_commit": "1a2b3c4", "git_dirty": false, "files": [{"name": "BoKo_bench.exe", "sha256": "aa"},
			{"name": "BoKo_bench.pck", "sha256": "bb"}]}
	assert_dict(BenchRunner.build_provenance({}, info)).is_equal({"git_commit": "1a2b3c4", "git_dirty": false, "source": "build_info.json",
			"pck_sha256": "bb"})
	assert_dict(BenchRunner.build_provenance({"build_commit": "f00d123", "build_dirty": "true"}, info)).is_equal(
			{"git_commit": "f00d123", "git_dirty": true, "source": "args", "pck_sha256": "bb"})
	assert_dict(BenchRunner.build_provenance({"build_commit": "f00d123"}, {})).is_equal(
			{"git_commit": "f00d123", "git_dirty": null, "source": "args", "pck_sha256": ""})
	assert_dict(BenchRunner.read_build_info(_root.path_join("nope/build_info.json"))).is_empty()
	# ② 빌드 스크립트 build-info 단계: 지금 저장소의 커밋·dirty, 파일별 SHA-256
	var exe := _fake_exe("benchbuild")
	var pck := exe.get_base_dir().path_join("BoKo_bench.pck")
	_write(pck, "pck bytes")
	var b := _sh(BUILD, ["--step", "build-info", "--out-dir", exe.get_base_dir(), "--preset", "bench_macos"])
	assert_str(String(b["output"])).contains("WINDOWS_BENCH_BUILD RESULT: PASS build_info_written")
	var bi := _json(exe.get_base_dir().path_join("build_info.json"))
	var head := SubprocessRunner.run(PackedStringArray(["/usr/bin/git", "-C", SubprocessRunner.repo_root(), "rev-parse", "--short=7", "HEAD"]), 30)
	assert_str(String(bi.get("git_commit", ""))).is_equal(String(head["output"]).strip_edges())
	assert_int(typeof(bi.get("git_dirty"))).is_equal(TYPE_BOOL)
	var pck_sha := ""
	for f: Dictionary in (bi.get("files", []) as Array):
		if String(f["name"]) == "BoKo_bench.pck":
			pck_sha = String(f["sha256"])
	assert_str(pck_sha).is_equal(FileAccess.get_sha256(pck))
	assert_str(String(BenchRunner.read_build_info(exe.get_base_dir().path_join("build_info.json")).get("git_commit", ""))).is_equal(
			String(bi["git_commit"]))
	# ③ 런처: build_info.json이 옆에 있으면 결과 폴더에 복사하고 커밋·dirty 인수를 넘기지 않는다(실행기가 읽는다)
	var quiet := _list("quiet.txt", QUIET)
	var out1 := _root.path_join("s_build1")
	_sh(LAUNCHER, ["--exe", exe, "--out", out1, "--bench", "BENCH-00", "--process-list-file", quiet, "--load-override", "0.2", "--mc-wait", "0"])
	var d1 := _run_dirs(out1)
	assert_int(d1.size()).is_equal(1)
	var args1 := FileAccess.get_file_as_string(d1[0].path_join("args.txt"))
	assert_str(args1).not_contains("--build-commit")
	assert_str(args1).not_contains("--build-dirty")
	assert_bool(FileAccess.file_exists(d1[0].get_base_dir().path_join("build_info.json"))).is_true()
	assert_str(String(_json(d1[0].get_base_dir().path_join("device.json")).get("build_source", ""))).is_equal("build_info.json")
	# ④ 인수를 주면 그 값(출처 args) · 아무것도 없으면 인수 없음(실행기가 unknown으로 적는다 — 옛 런처는 --build-dirty=false를 넘겼다)
	var out2 := _root.path_join("s_build2")
	_sh(LAUNCHER, ["--exe", exe, "--out", out2, "--bench", "BENCH-00", "--commit", "abc1234", "--dirty", "true", "--process-list-file", quiet,
			"--load-override", "0.2", "--mc-wait", "0"])
	var args2 := FileAccess.get_file_as_string(_run_dirs(out2)[0].path_join("args.txt"))
	assert_str(args2).contains("--build-commit=abc1234")
	assert_str(args2).contains("--build-dirty=true")
	var bare := _fake_exe("barebin")
	var out3 := _root.path_join("s_build3")
	_sh(LAUNCHER, ["--exe", bare, "--out", out3, "--bench", "BENCH-00", "--process-list-file", quiet, "--load-override", "0.2", "--mc-wait", "0"])
	var d3 := _run_dirs(out3)
	var args3 := FileAccess.get_file_as_string(d3[0].path_join("args.txt"))
	assert_str(args3).not_contains("--build-commit")
	assert_str(args3).not_contains("--build-dirty")
	assert_str(String(_json(d3[0].get_base_dir().path_join("device.json")).get("build_source", ""))).is_equal("none")


# ------------------------------------------------------------------------------------------------ B-01 · B-09
# 저장소 안 계획이 계약 반복 수(§3.2 실사용 5 · PT-06 여유 3 · 스윕 3 · §1.2 냉/온 각 5)를 지키고 설정을 번갈아 돈다(MC-4).
# 측정 행렬은 git 안 스크립트(run_matrix.sh)이고 plan.json을 남긴다 — 줄인 반복은 요약이 "반복 수 미달"로 드러낸다. 이어 쓰기는 다시 돌지 않는다.
func test_plans_meet_contract_repetitions_and_live_in_the_repository() -> void:
	var exe := _fake_exe("bin")
	var quiet := _list("quiet.txt", QUIET)
	# ① run_bench.sh --plan full = (BENCH-00·허브·BENCH-01·BENCH-02 대리) × 5 + 허브 여유 3 → 반복 수 미달 없음
	var full := _root.path_join("s_full")
	var r := _sh(LAUNCHER, ["--exe", exe, "--out", full, "--plan", "full", "--pause-s", "0", "--process-list-file", quiet,
			"--load-override", "0.2", "--mc-wait", "0"], 300)
	assert_int(int(r["exit"])).override_failure_message(String(r["output"])).is_equal(0)
	assert_int(_run_dirs(full).size()).is_equal(23)
	var sf := _summarize(full)
	assert_array((sf["checks"] as Dictionary)["reps_short"] as Array).is_empty()
	# ② run_matrix.sh 계획(dry-run): 146회 = 냉 5 · 온 5 · 실사용 100 · 여유 30 · 스윕 6, 이웃한 실행은 설정이 다르다
	var dry := _sh(MATRIX, ["--dry-run"])
	var counts := {"cold": 0, "warm1": 0, "real_use": 0, "headroom": 0, "sweep": 0}
	var prev := ""
	var same_neighbours := 0
	var rows := 0
	var hub_headroom_without_scale := 0
	for line: String in String(dry["output"]).split("\n"):
		var c := line.split("\t")
		if c.size() < 9:
			continue
		rows += 1
		var key := "%s %s %s %s" % [c[1], c[3], c[6], c[7]]
		if key == prev:
			same_neighbours += 1
		prev = key
		if c[6].ends_with("-cold"):
			counts["cold"] = int(counts["cold"]) + 1
		elif c[6].ends_with("-warm1"):
			counts["warm1"] = int(counts["warm1"]) + 1
		elif c[3] == "real_use":
			counts["real_use"] = int(counts["real_use"]) + 1
		elif c[7] == "scale=0.75" or c[7] == "scale=0.5":
			counts["sweep"] = int(counts["sweep"]) + 1
		else:
			counts["headroom"] = int(counts["headroom"]) + 1
			# 허브 여유 측정은 배율 1.0을 명시한다(low 품질 기본 배율 0.75가 스윕 기준점이 되지 않게)
			if c[1] == "BENCH-02hub" and c[7] != "scale=1.0":
				hub_headroom_without_scale += 1
	assert_int(rows).is_equal(146)
	assert_dict(counts).is_equal({"cold": 5, "warm1": 5, "real_use": 100, "headroom": 30, "sweep": 6})
	assert_int(same_neighbours).is_equal(0)
	assert_int(hub_headroom_without_scale).is_equal(0)
	assert_str(String(dry["output"])).contains("\"runs_planned\": 146")
	# ③ 줄인 행렬을 실제로 돌림 → plan.json · 반복 수 미달 표시 · §10.2 미측정 행 · 이어 쓰기(--resume)는 이미 있는 실행을 다시 돌지 않는다
	var m := _root.path_join("matrix")
	var small: Array = ["--exe", exe, "--out", m, "--reps-real", "1", "--reps-headroom", "1", "--reps-sweep", "1", "--reps-coldwarm", "1",
			"--windows", "1280x720", "--qualities", "low", "--pause-s", "0", "--mc-wait", "0", "--process-list-file", quiet, "--load-override", "0.2"]
	var mr := _sh(MATRIX, small, 300)
	assert_int(int(mr["exit"])).override_failure_message(String(mr["output"])).is_equal(0)
	assert_str(String(mr["output"])).contains("planned 11 · ran 11 · already done 0")
	var plan := _json(m.path_join("plan.json"))
	assert_int(int((plan["reps"] as Dictionary)["real_use"])).is_equal(1)
	assert_int(_run_dirs(m.path_join("runs")).size()).is_equal(11)
	var sm := _summarize(m)
	assert_int(int(((sm["checks"] as Dictionary)["plan"] as Dictionary)["runs_planned"])).is_equal(11)
	assert_int(((sm["checks"] as Dictionary)["reps_short"] as Array).size()).is_greater(0)
	assert_str(String(sm["_tables"])).contains("반복 수 미달")
	assert_str(String(sm["_tables"])).contains("| BENCH-03 | 월드맵 | **미측정**")
	assert_str(String(sm["_tables"])).contains("| BENCH-04 | 메뉴 | **미측정**")
	var again: Array = small.duplicate()
	again[again.find("--out")] = "--resume"
	var rr := _sh(MATRIX, again, 300)
	assert_str(String(rr["output"])).contains("planned 11 · ran 0 · already done 11")
	assert_int(_run_dirs(m.path_join("runs")).size()).is_equal(11)
