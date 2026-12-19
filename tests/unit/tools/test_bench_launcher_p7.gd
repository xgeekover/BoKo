extends GdUnitTestSuite
## P7 측정 계획 — `run_matrix.sh --plan smoke|p7|soak|compat`(PERFORMANCE_PLAN v0.6.0 §2.4 · §7.1 · §7.3) · 결과 이름 · 끝 요약 줄 `RD_RESULT` ·
## summarize_bench.py의 P7 장면 키(실제 월드 허브 · 메뉴) · 드라이버 묶음 · 다시 그리기 계수 진단 표 · 실행기 인수 해석. 계획 표 밖 회귀 시험(ID 없음 — P7-K).
## **대역**: 실행 파일 = 이 시험이 쓰는 가짜 벤치 실행 파일(bash — 받은 인수를 적고, 격리 사용자 폴더에 BoKo_bench 폴더를 만들고, 결과 파일 하나와
##   실행기 끝 줄을 쓴다. Godot을 띄우지 않음) · 프로세스 목록 · CPU 사용률 = 런처의 시험 전용 주입(`--process-list-file` · `--cpu-override`).
## **실물**: 런처 · 행렬(bash 3.2) · summarize_bench.py · bench_runner.gd 정적 함수.

const MATRIX := "tests/performance/launcher/run_matrix.sh"
const LAUNCHER := "tests/performance/launcher/run_bench.sh"
const PUZZLE_SCENE := "res://tests/performance/bench/bench_puzzle.tscn"
const SUMMARIZE := "tools/development/summarize_bench.py"
const BenchRunner = preload("res://tests/performance/bench/bench_runner.gd")
const ROOT_REL := "test/bench_launcher_p7"
const QUIET: Array[String] = ["/bin/zsh", "sleep", "bash"]
const FAKE_EXE := """#!/bin/bash
# 가짜 벤치 실행 파일(시험 전용): 인수를 args.txt에, 사용자 폴더(격리 HOME) 안에 BoKo_bench 폴더(벤치 빌드 override.cfg — D-134)를, 결과 파일
# 하나와 실행기 끝 줄(… driver= userdir= [퍼즐만 card=<요청>:<open|shut>])을 쓴다. 옆에 fail_menu 파일이 있으면 BENCH-04는 FAILED(RD_RESULT check 시험),
# wrong_dir 파일이 있으면 사용자 폴더 BoKo(override가 안 먹은 빌드 — check userdir). 퍼즐 카드: --card=closed면 card_open_at_ready false
# (옆에 card_stuck 파일이 있으면 닫혀야 할 카드가 열린 채 — 요약 도구의 "카드 상태 다름" · RD_RESULT card=wrong 시험).
out=""; id=""; bench=""; drv="opengl3"; redraw=false; prev=""; card="open"
for a in "$@"; do
  case "$a" in --bench-out=*) out="${a#--bench-out=}" ;; --run-id=*) id="${a#--run-id=}" ;; --bench=*) bench="${a#--bench=}" ;;
    --redraw-counters) redraw=true ;; --card=*) card="${a#--card=}" ;; esac
  [ "$prev" = "--rendering-driver" ] && drv="$a"
  prev="$a"
done
printf '%s\\n' "$@" > "$out/args.txt"
ud=BoKo_bench; [ -f "$(dirname "$0")/wrong_dir" ] && ud=BoKo
case "$HOME" in *bench_launcher_p7*) mkdir -p "$HOME/Library/Application Support/$ud" "$HOME/.local/share/$ud" ;; esac   # 격리 폴더에서만
sleep 0.4
st=COMPLETED
[ "$bench" = "BENCH-04" ] && [ -f "$(dirname "$0")/fail_menu" ] && st=FAILED
cardopen=true; [ "$card" = "closed" ] && cardopen=false; [ -f "$(dirname "$0")/card_stuck" ] && cardopen=true
printf '{"format":"boko.perf_result","run_id":"%s","bench_id":"%s","result":"%s","frames":3,"frames_drawn":3,"window_s":1.0,"frame_ms":[16.6,16.7,16.8],"summary":{"fps_avg":60.0},"settings":{"quality":"low","resolution":"1280x720","render_scale":0.75,"vsync":true,"redraw_counters":%s},"device":{"os":"macOS","threads":8,"rendering_driver":"%s"},"build":{"git_commit":"unknown","git_dirty":null,"source":"none"},"gpu_timer_supported":false,"content_stats":{"card":"%s","card_open_at_ready":%s},"redraw_counters":{"window_s":1.0,"nodes_counted":2,"total_draw_per_s":4.0,"total_resized_per_s":1.0,"top":[{"path":"A","class":"Control","draw_per_s":3.0,"resized_per_s":1.0}],"top_resized":[{"path":"A","class":"Control","draw_per_s":3.0,"resized_per_s":1.0}]}}\\n' "$id" "$bench" "$st" "$redraw" "$drv" "$card" "$cardopen" > "$out/$id.json"
ct=""; case "$bench" in BENCH-01|BENCH-09) ct=" card=$card:$([ "$cardopen" = true ] && echo open || echo shut)" ;; esac
echo "BOKO_BENCH RESULT: $st bench=$bench rep=1 file=$id.json written=true frames=3 fps_avg=60.0 gpu_timer=unsupported drawn=3 driver=$drv userdir=$ud$ct"
"""
const BAD_LINES: Array[String] = ["unbound variable", "syntax error", "command not found", "integer expression expected", "Traceback", "ERROR:"]

var _root := ""


## 격리 HOME 안 숨은 폴더(.config · .local)는 SubprocessRunner.remove_tree가 못 지운다(DirAccess.get_directories_at = 숨은 폴더 뺌) —
## 남으면 다음 실행의 결과 이름이 -2 · -3 …이 되어 이름 단언이 틀린다. 그래서 rm -rf로 지운다(ROOT_REL 밑만).
func _wipe(dir_path: String) -> void:
	if dir_path.contains(ROOT_REL):
		OS.execute("/bin/rm", PackedStringArray(["-rf", dir_path]))


func before_test() -> void:
	_wipe(ProjectSettings.globalize_path("user://" + ROOT_REL))
	_root = SubprocessRunner.fresh_dir(ROOT_REL)


func after_test() -> void:
	_wipe(_root)


# ------------------------------------------------------------------------------------------------ 보조
func _write(file_path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(file_path.get_base_dir())
	var f := FileAccess.open(file_path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


## 가짜 실행 파일 + 옆 build_info.json(결과 이름의 commit7 출처 — 실행 파일 옆, §7.3)
func _fake_exe(dir_name: String) -> String:
	var p := _root.path_join(dir_name).path_join("BoKo_bench")
	_write(p, FAKE_EXE)
	OS.execute("/bin/chmod", PackedStringArray(["+x", p]))
	_write(p.get_base_dir().path_join("build_info.json"), "{\"format\": \"boko.build_info\", \"git_commit\": \"abcdef1234567890\", \"git_dirty\": false}\n")
	return p


func _calm() -> Array:
	var quiet := _root.path_join("quiet.txt")
	_write(quiet, "\n".join(PackedStringArray(QUIET)) + "\n")
	return ["--process-list-file", quiet, "--mc2-metric", "cpu", "--cpu-override", "2", "--pause-s", "0", "--mc-wait", "0"]


## 작업 폴더 cwd에서 행렬을 부른다(--out 없이 기본 결과 폴더 build/perf/<결과 이름>을 보려고) + 예상 밖 오류 줄 0
func _matrix_in(cwd: String, args: Array, timeout_s: int = 300) -> Dictionary:
	DirAccess.make_dir_recursive_absolute(cwd)
	var cmd := "cd '%s' && /bin/bash '%s'" % [cwd, SubprocessRunner.repo_root().path_join(MATRIX)]
	for a: Variant in args:
		cmd += " '%s'" % String(a).replace("'", "'\\''")
	var r := SubprocessRunner.run(PackedStringArray(["/bin/bash", "-c", cmd]), timeout_s)
	for bad: String in BAD_LINES:
		assert_str(String(r["output"])).override_failure_message("%s %s printed '%s':\n%s" % [MATRIX, str(args), bad, String(r["output"])]) \
				.not_contains(bad)
	return r


func _dry(args: Array) -> Array[PackedStringArray]:
	var r := _matrix_in(_root, ["--dry-run"] + args)
	assert_int(int(r["exit"])).override_failure_message(String(r["output"])).is_equal(0)
	var rows: Array[PackedStringArray] = []
	for line: String in String(r["output"]).split("\n"):
		var c := line.split("\t")
		if c.size() >= 9 and c[0].is_valid_int():
			rows.append(c)
	return rows


func _json(file_path: String) -> Dictionary:
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(file_path)) != OK or typeof(parser.data) != TYPE_DICTIONARY:
		return {}
	return parser.data


func _rd_line(output: String) -> String:
	for line: String in output.split("\n"):
		if line.begins_with("RD_RESULT: "):
			return line
	return ""


func _field(rd: String, key: String) -> String:
	for part: String in rd.split(" "):
		if part.begins_with(key + "="):
			return part.substr(key.length() + 1)
	return ""


## session 아래 runs/<stamp>/<run_id>/ 실행 폴더들(이름 순)
func _run_dirs(session: String) -> Array[String]:
	var found: Array[String] = []
	var runs := session.path_join("runs")
	if not DirAccess.dir_exists_absolute(runs):
		return found
	for stamp: String in DirAccess.get_directories_at(runs):
		for rid: String in DirAccess.get_directories_at(runs.path_join(stamp)):
			found.append(runs.path_join(stamp).path_join(rid))
	found.sort()
	return found


func _summarize(session: String) -> Dictionary:
	var out_dir := session + "_summary"
	var r := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root().path_join(SUMMARIZE), session, out_dir]), 60)
	assert_str(String(r["output"])).not_contains("Traceback")
	var s := _json(out_dir.path_join("summary.json"))
	s["_tables"] = FileAccess.get_file_as_string(out_dir.path_join("tables.md"))
	return s


# ------------------------------------------------------------------------------------------------ 계획 수 · 차례
## smoke 8(BENCH-01 카드 닫힘 1번 — D-134 Q-K-5) · p7 140(112 + 퍼즐 카드 닫힘 28 — Q-O1-1 · D-134 Q-K-4: ① BENCH-01 · ④ BENCH-09만) · soak 1 ·
## compat 14(§2.4 표). 옛 계획 수는 그대로(p2 146 · p3 192 · p4 5 · p5 66 · p6 25). p7은 이웃한 실행의 설정이 다르다(MC-4).
func test_p7_plans_have_the_contract_counts_and_old_plans_stay() -> void:
	var want := {"smoke": 8, "p7": 140, "soak": 1, "compat": 14, "p2": 146, "p3": 192, "p4": 5, "p5": 66, "p6": 25}
	for plan: String in want:
		assert_int(_dry(["--plan", plan]).size()).override_failure_message("plan " + plan).is_equal(int(want[plan]))
	var rows := _dry(["--plan", "p7"])
	var counts := {}
	var prev := ""
	var same := 0
	for c: PackedStringArray in rows:
		var key := "%s %s %s %s %s %s" % [c[1], c[3], c[4], c[5], c[6], c[7]]
		if key == prev:
			same += 1
		prev = key
		var cat := ""
		if c[1] == "BENCH-08boot_real":
			cat = "boot_" + c[6].get_slice("-", 2)
		elif c[1].begins_with("BENCH-09"):
			cat = "pt_ab"
		elif c[1].begins_with("BENCH-05transition_"):
			cat = "worlds"
		elif c[1].begins_with("BENCH-05p6_"):
			cat = "p6"
		elif c[5] == "1280x720":
			cat = "small_window"
		elif c[7] != "scale=quality":
			cat = "sweep"
		elif c[4] == "medium":
			cat = "medium_headroom"
		else:
			cat = c[3]
		counts[cat] = int(counts.get(cat, 0)) + 1
	assert_dict(counts).is_equal({"real_use": 25, "headroom": 15, "sweep": 12, "medium_headroom": 6, "pt_ab": 40, "worlds": 20,
			"boot_cold": 5, "boot_warm1": 5, "p6": 6, "small_window": 6})
	assert_int(same).is_equal(0)
	# 퍼즐 카드: ① BENCH-01(창 fs · low · 기본 배율) · ④ BENCH-09 줄마다 open 바로 뒤 같은 설정의 closed(종류 끝 _closed) — 28줄.
	# ② 스윕 · ③ medium · ⑧ 작은 창의 BENCH-01은 open만. --p7-cards open|closed = 112번, 잘못된 값은 거절
	var closed := 0
	for i: int in range(rows.size()):
		var c: PackedStringArray = rows[i]
		if c[1].ends_with("_closed"):
			closed += 1
			var twin := rows[i - 1]
			assert_str(twin[1] + "_closed").is_equal(c[1])
			for col: int in [2, 3, 4, 5, 6, 7]:
				assert_str(twin[col]).is_equal(c[col])
			assert_bool(c[1].begins_with("BENCH-09") or (c[5] == "fs" and c[4] == "low" and c[7] == "scale=quality")) \
					.override_failure_message("closed outside step 1/4: " + " ".join(c)).is_true()
		elif c[1].begins_with("BENCH-09") or (c[1].begins_with("BENCH-01") and c[5] == "fs" and c[4] == "low" and c[7] == "scale=quality"):
			assert_str(rows[i + 1][1]).is_equal(c[1] + "_closed")
		elif c[1].begins_with("BENCH-01"):
			assert_bool(rows[i + 1][1].ends_with("_closed")).override_failure_message("open-only row has a twin: " + " ".join(c)).is_false()
	assert_int(closed).is_equal(28)
	var smoke := _dry(["--plan", "smoke"])
	assert_str(smoke[1][1]).is_equal("BENCH-01puzzleA_run")
	assert_str(smoke[2][1]).is_equal("BENCH-01puzzleA_run_closed")
	assert_int(_dry(["--plan", "p7", "--p7-cards", "open"]).size()).is_equal(112)
	assert_int(_dry(["--plan", "p7", "--p7-cards", "closed"]).size()).is_equal(112)
	assert_int(int(_matrix_in(_root, ["--dry-run", "--plan", "p7", "--p7-cards", "half"])["exit"])).is_equal(2)
	# 냉 → 온은 같은 새 사용자 폴더(home_cold_r<r>), 그 밖은 공용 home. 허브는 실제 월드 허브(robo_factory), 창 fs = 태그 첫 조각 fs
	for c: PackedStringArray in rows:
		if c[1] == "BENCH-08boot_real":
			assert_str(c[8]).is_equal("home=home_cold_" + c[2])
		else:
			assert_str(c[8]).is_equal("home=home")
		assert_bool(c[1] == "BENCH-02hub").override_failure_message("old test hub in p7").is_false()
	assert_str(rows[4][1]).is_equal("BENCH-02hub_robo_factory")          # 0 · 1 = BENCH-01 실사용 open · closed, 2 · 3 = 여유 open · closed
	assert_str(rows[0][6]).is_equal("fs-low")
	# compat: 드라이버 번갈아(실사용 3씩) + 끝에 BENCH-08 온 1번씩, 태그 끝 angle | gl3
	var compat := _dry(["--plan", "compat"])
	var drivers: Array[String] = []
	for c: PackedStringArray in compat:
		assert_int(c.size()).is_equal(10)
		drivers.append(c[9])
	assert_str(drivers[0]).is_equal("driver=opengl3_angle")
	assert_str(drivers[2]).is_equal("driver=opengl3")
	assert_int(drivers.count("driver=opengl3_angle")).is_equal(7)
	assert_str(compat[0][6]).is_equal("fs-low-angle")
	assert_str(compat[13][1]).is_equal("BENCH-08boot_real")
	# 옛 계획 dry-run 줄은 9칸 그대로(드라이버 칸 없음)
	for c: PackedStringArray in _dry(["--plan", "p6"]):
		assert_int(c.size()).is_equal(9)
	# 잘못된 계획 · 길이 인수는 거절
	assert_int(int(_matrix_in(_root, ["--dry-run", "--plan", "p8"])["exit"])).is_equal(2)
	for bad: Array in [["--soak-s", "0"], ["--soak-laps", "0"], ["--soak-pass", "half"]]:
		assert_int(int(_matrix_in(_root, ["--dry-run", "--plan", "soak"] + bad)["exit"])).override_failure_message(str(bad)).is_equal(2)
	# soak: 바퀴(기본 — 종류 soak) · 44스테이지 메모리 패스(--soak-pass stages — 종류 soak_stages, PHASE7_NOTES_L 0절 · N-L07)
	assert_str(_dry(["--plan", "soak"])[0][1]).is_equal("BENCH-06soak")
	assert_str(_dry(["--plan", "soak", "--soak-pass", "stages"])[0][1]).is_equal("BENCH-06soak_stages")


# ------------------------------------------------------------------------------------------------ smoke 실제 흐름
## 결과 폴더 = build/perf/<YYYY-MM-DD>_<device_id>_P7_smoke_<commit7>(같은 날 다시 → -2) · 그 안 plan.json · summary.txt · rd_result.txt ·
## runs/… · 끝 줄 RD_RESULT(절대 경로 없음). 실패 · 계수기 · 요약 도구의 P7 장면 이름도 본다.
func test_smoke_session_name_folder_and_rd_result() -> void:
	var exe := _fake_exe("bin")
	var cwd := _root.path_join("work")
	var r := _matrix_in(cwd, ["--exe", exe, "--plan", "smoke", "--device-id", "TESTDEV"] + _calm())
	var out := String(r["output"])
	assert_int(int(r["exit"])).override_failure_message(out).is_equal(0)
	var name := "%s_TESTDEV_P7_smoke_abcdef1" % Time.get_date_string_from_system()
	var session := cwd.path_join("build/perf").path_join(name)
	for f: String in ["plan.json", "summary.txt", "rd_result.txt", "conditions_session.txt"]:
		assert_bool(FileAccess.file_exists(session.path_join(f))).override_failure_message(f + "\n" + out).is_true()
	assert_int(_run_dirs(session).size()).is_equal(8)
	var plan := _json(session.path_join("plan.json"))
	assert_str(String(plan["plan"])).is_equal("smoke")
	assert_str(String(plan["result_name"])).is_equal(name)
	assert_int((plan["runs"] as Array).size()).is_equal(8)
	assert_array(plan["puzzle_cards"] as Array).contains_exactly(["open", "closed"])
	var rd := _rd_line(out)
	assert_str(rd).is_equal(FileAccess.get_file_as_string(session.path_join("rd_result.txt")).strip_edges())
	assert_str(rd).not_contains("/")
	assert_str(rd).not_contains("\\")
	assert_str(_field(rd, "plan")).is_equal("smoke")
	assert_str(_field(rd, "name")).is_equal(name)
	for kv: Array in [["runs", "8"], ["completed", "8"], ["failed", "0"], ["skipped", "0"], ["timeout", "0"], ["missing", "0"],
			["driver", "opengl3"], ["gpu_timer", "no"], ["rss", "ok"], ["footprint", "ok"], ["drawn", "ok"], ["errors", "0"], ["home", "isolated"],
			["userdir", "BoKo_bench"], ["card", "ok"], ["zip", "-"], ["check", "ok"]]:
		assert_str(_field(rd, String(kv[0]))).override_failure_message(rd).is_equal(String(kv[1]))
	# 실행 인수: 실제 월드 허브 = --world=robo_factory, 메뉴 = BENCH-04, 창 fs = --fullscreen, 워밍업 1 s + 창 5 s
	var hub_args := ""
	for d: String in _run_dirs(session):
		if d.contains("BENCH-02hub_robo_factory"):
			hub_args = FileAccess.get_file_as_string(d.path_join("args.txt"))
	assert_str(hub_args).contains("--world=robo_factory")
	assert_str(hub_args).contains("--fullscreen")
	assert_str(hub_args).contains("--warmup=1")
	assert_str(hub_args).contains("--window=5")
	# 요약 도구: 실제 월드 허브 · 메뉴 이름, §10.2 메뉴 행 = 측정
	var s := _summarize(session)
	var tables := String(s["_tables"])
	assert_str(tables).contains("BENCH-02 허브(실제 월드 — robo_factory)")
	assert_str(tables).contains("BENCH-04 메뉴(실제)")
	assert_str(tables).contains("| BENCH-04 | 메뉴 | 측정(실제 장면)")
	# v0.6.1 footprint: 실행마다 footprint_peak_mib(가짜 실행 파일 = 첫 표본에서 읽힘), 메모리 표
	for run: Dictionary in s["runs"] as Array:
		if String(run["result"]) == "COMPLETED":
			assert_float(float(run.get("footprint_peak_mib", 0.0))).override_failure_message(String(run["run_id"])).is_greater(0.0)
	assert_str(tables).contains("| 장면 | 측정 | 창 | 품질 | render_scale | RSS 최대 MiB | footprint 최대 MiB | footprint 표본 있는 실행 |")
	# 같은 날 다시(BENCH-04 실패 + 계수기) → -2, failed 1, check=failed, 계수기 실행은 판정 표에서 빠지고 진단 표에만
	_write(exe.get_base_dir().path_join("fail_menu"), "1\n")
	var r2 := _matrix_in(cwd, ["--exe", exe, "--plan", "smoke", "--device-id", "TESTDEV", "--redraw-counters"] + _calm())
	var rd2 := _rd_line(String(r2["output"]))
	assert_str(_field(rd2, "name")).is_equal(name + "-2")
	assert_str(_field(rd2, "completed")).is_equal("7")
	assert_str(_field(rd2, "failed")).is_equal("1")
	assert_str(_field(rd2, "check")).is_equal("failed")
	var session2 := cwd.path_join("build/perf").path_join(name + "-2")
	for d: String in _run_dirs(session2):
		assert_str(d).ends_with("-redraw")
		assert_str(FileAccess.get_file_as_string(d.path_join("args.txt"))).contains("--redraw-counters")
	var s2 := _summarize(session2)
	assert_array(s2["configs"] as Array).is_empty()
	assert_int((s2["redraw_runs"] as Array).size()).is_equal(5)      # BENCH-00 · 01 열림 · 01 닫힘 · 02 · 03(04 실패 · 05 · 08은 이 표 밖)
	assert_str(String(s2["_tables"])).contains("다시 그리기 계수 (진단 전용")
	# 셋째(D-134): override가 안 먹은 빌드(사용자 폴더 BoKo) + 닫혀야 할 카드가 열린 채 → userdir=BoKo · card=wrong:1 · check에 userdir · card
	_write(exe.get_base_dir().path_join("wrong_dir"), "1\n")
	_write(exe.get_base_dir().path_join("card_stuck"), "1\n")
	var rd3 := _rd_line(String(_matrix_in(cwd, ["--exe", exe, "--plan", "smoke", "--device-id", "TESTDEV"] + _calm())["output"]))
	assert_str(_field(rd3, "name")).is_equal(name + "-3")
	assert_str(_field(rd3, "home")).override_failure_message(rd3).is_equal("isolated")      # 옛 이름(BoKo) 폴더도 격리로 셈
	assert_str(_field(rd3, "userdir")).is_equal("BoKo")
	assert_str(_field(rd3, "card")).is_equal("wrong:1")
	assert_str(_field(rd3, "check")).is_equal("failed,userdir,card")


# ------------------------------------------------------------------------------------------------ compat · soak 인수
## compat: 엔진 인수 --rendering-driver가 계획 줄대로, RD_RESULT driver = 실제로 쓴 드라이버들(compat은 opengl3 밖이어도 check에 driver 없음).
## 요약 도구는 드라이버로 설정을 가른다. soak(PHASE7_NOTES_L 0절): BENCH-06 + 실행기 인수 --soak-s=<초>(+ --soak-laps=<n>), 외부 시간 제한 = soak_s + 600 ·
## --soak-pass stages = 실행기 인수 --soak-pass=stages(종류 soak_stages · 시간 제한 4200).
func test_compat_and_soak_pass_driver_and_length_arguments() -> void:
	var exe := _fake_exe("bin")
	var out := _root.path_join("compat")
	var r := _matrix_in(_root, ["--exe", exe, "--plan", "compat", "--out", out] + _calm())
	assert_int(int(r["exit"])).override_failure_message(String(r["output"])).is_equal(0)
	var rd := _rd_line(String(r["output"]))
	assert_str(_field(rd, "runs")).is_equal("14")
	assert_str(_field(rd, "completed")).is_equal("14")
	assert_str(_field(rd, "driver")).is_equal("opengl3_angle,opengl3")
	assert_str(_field(rd, "check")).is_equal("ok")
	var angle := 0
	for d: String in _run_dirs(out):
		var a := FileAccess.get_file_as_string(d.path_join("args.txt"))
		if d.ends_with("-angle"):
			angle += 1
			assert_str(a).contains("--rendering-driver\nopengl3_angle\n")
		else:
			assert_str(a).contains("--rendering-driver\nopengl3\n")
		assert_str(FileAccess.get_file_as_string(d.path_join("run_env.json"))).contains("\"rendering_driver_arg\": \"opengl3")
	assert_int(angle).is_equal(7)
	var s := _summarize(out)
	assert_str(String(s["_tables"])).contains("[opengl3_angle]")
	# soak 60 s · 2바퀴(가짜 실행 파일이라 곧 끝난다)
	var so := _root.path_join("soak")
	var rs := _matrix_in(_root, ["--exe", exe, "--plan", "soak", "--soak-s", "60", "--soak-laps", "2", "--out", so] + _calm())
	assert_int(int(rs["exit"])).override_failure_message(String(rs["output"])).is_equal(0)
	var dirs := _run_dirs(so)
	assert_int(dirs.size()).is_equal(1)
	assert_str(dirs[0]).contains("BENCH-06soak-r1-real_use")
	var args := FileAccess.get_file_as_string(dirs[0].path_join("args.txt"))
	assert_str(args).contains("--bench=BENCH-06")
	assert_str(args).contains("\n--soak-s=60\n")
	assert_str(args).contains("\n--soak-laps=2\n")
	assert_str(args).not_contains("--soak-pass")
	var plan := _json(so.path_join("plan.json"))
	assert_int(int(plan["soak_s"])).is_equal(60)
	assert_int(int(plan["soak_laps"])).is_equal(2)
	assert_str(String(plan["soak_pass"])).is_equal("laps")
	assert_int(int(plan["timeout_s"])).is_equal(660)
	assert_str(_field(_rd_line(String(rs["output"])), "plan")).is_equal("soak")
	# 44스테이지 메모리 패스: --soak-pass=stages만 넘김(길이 인수 없음), 시간 제한 4200, 요약 도구 이름
	var sp := _root.path_join("soak_stages")
	var rp := _matrix_in(_root, ["--exe", exe, "--plan", "soak", "--soak-pass", "stages", "--out", sp] + _calm())
	assert_int(int(rp["exit"])).override_failure_message(String(rp["output"])).is_equal(0)
	var sdirs := _run_dirs(sp)
	assert_int(sdirs.size()).is_equal(1)
	assert_str(sdirs[0]).contains("BENCH-06soak_stages-r1-real_use")
	var sargs := FileAccess.get_file_as_string(sdirs[0].path_join("args.txt"))
	assert_str(sargs).contains("\n--soak-pass=stages\n")
	assert_str(sargs).not_contains("--soak-s=")
	var splan := _json(sp.path_join("plan.json"))
	assert_str(String(splan["soak_pass"])).is_equal("stages")
	assert_int(int(splan["timeout_s"])).is_equal(4200)
	assert_str(String(_summarize(sp)["_tables"])).contains("BENCH-06 44스테이지 메모리 패스")


# ------------------------------------------------------------------------------------------------ 실행기 인수
## --redraw-counters는 값 없는 깃발(= true), 그 밖의 --키=값은 '-'를 '_'로 바꿔 장면에 넘긴다(BENCH-06 길이 인수 등).
func test_runner_parses_redraw_flag_and_passes_scene_arguments() -> void:
	var a := BenchRunner.parse_args(PackedStringArray(["--bench=BENCH-06", "--redraw-counters", "--soak-s=5", "--soak-pass=stages"]))
	assert_bool(BenchRunner.is_redraw_run(a)).is_true()
	assert_str(String(a.get("soak_s", ""))).is_equal("5")
	assert_str(String(a.get("soak_pass", ""))).is_equal("stages")
	assert_bool(BenchRunner.is_redraw_run(BenchRunner.parse_args(PackedStringArray(["--bench=BENCH-01"])))).is_false()
	# 사용자 폴더 기록(D-134 Q-K-1): 이름 = 마지막 조각, 경로 앞부분은 ~ · %APPDATA%로(사용자 이름이 결과에 남지 않게), 그 밖은 그대로
	var home := OS.get_environment("HOME") if OS.get_name() != "Windows" else OS.get_environment("USERPROFILE")
	var info := BenchRunner.user_dir_info(home.path_join("Library/Application Support/BoKo_bench"))
	assert_dict(info).is_equal({"name": "BoKo_bench", "path": "~/Library/Application Support/BoKo_bench"})
	assert_dict(BenchRunner.user_dir_info("/opt/boko test/BoKo")).is_equal({"name": "BoKo", "path": "/opt/boko test/BoKo"})
	# 끝 줄 card 조각: 퍼즐 벤치(content_stats.card)만
	assert_str(BenchRunner.card_token({})).is_empty()
	assert_str(BenchRunner.card_token({"card": "closed", "card_open_at_ready": false})).is_equal(" card=closed:shut")
	assert_str(BenchRunner.card_token({"card": "open", "card_open_at_ready": true})).is_equal(" card=open:open")


# ------------------------------------------------------------------------------------------------ 퍼즐 카드(Queen 결정 P7-O1 Q-O1-1)
## run_bench.sh --card closed: 실행 이름 종류 끝 _closed · 실행기 인수 --card=closed(open이면 인수 없음 — 옛 실행 그대로) · 잘못된 값 거절.
## 요약 도구: 카드 닫힘은 다른 설정(장면 키 puzzle:A:run_closed — 이름 "· 카드 닫힘"), 카드 상태가 설정과 다른 실행은 점검 칸에.
func test_card_closed_runs_are_named_passed_and_summarized_apart() -> void:
	var exe := _fake_exe("cardbin")
	var out := _root.path_join("card")
	var base: Array = ["--exe", exe, "--out", out, "--scene", PUZZLE_SCENE, "--layout", "A", "--puzzle-mode", "run", "--mc-wait", "0"]
	var calm := _calm()
	for card: String in ["", "closed"]:
		var extra: Array = [] if card.is_empty() else ["--card", card]
		var r := SubprocessRunner.run(PackedStringArray(["/bin/bash", SubprocessRunner.repo_root().path_join(LAUNCHER), "--bench", "BENCH-01"]
				+ base + extra + calm), 120)
		assert_int(int(r["exit"])).override_failure_message(String(r["output"])).is_equal(0)
	var dirs := _run_dirs(out)
	if dirs.is_empty():                                         # run_bench.sh --out = <out>/<stamp>/<run_id>(runs 폴더 없음)
		for stamp: String in DirAccess.get_directories_at(out):
			for rid: String in DirAccess.get_directories_at(out.path_join(stamp)):
				dirs.append(out.path_join(stamp).path_join(rid))
	assert_int(dirs.size()).is_equal(2)
	var names := PackedStringArray()
	for d: String in dirs:
		names.append(d.get_file().get_slice("Z-", 1))
		var args_text := FileAccess.get_file_as_string(d.path_join("args.txt"))
		if d.get_file().contains("_closed"):
			assert_str(args_text).contains("--card=closed")
		else:
			assert_str(args_text).not_contains("--card")
	names.sort()
	assert_array(Array(names)).contains_exactly(["BENCH-01puzzleA_run-r1-real_use", "BENCH-01puzzleA_run_closed-r1-real_use"])
	var bad := SubprocessRunner.run(PackedStringArray(["/bin/bash", SubprocessRunner.repo_root().path_join(LAUNCHER), "--bench", "BENCH-01"]
			+ base + ["--card", "half"] + calm), 60)
	assert_int(int(bad["exit"])).is_equal(2)
	var s := _summarize(out)
	var scenes := PackedStringArray()
	for e: Dictionary in s["configs"] as Array:
		scenes.append(String(e["scene"]))
		assert_array(e["problems"] as Array).not_contains(["카드 상태 다름 1/1(닫힘이어야 함)"])
	scenes.sort()
	assert_array(Array(scenes)).contains_exactly(["puzzle:A:run", "puzzle:A:run_closed"])
	assert_str(String(s["_tables"])).contains("BENCH-01 퍼즐(실제) A 실행 중 · 카드 닫힘")
	# 닫혀야 할 카드가 열린 채(가짜 — card_stuck) → 점검 칸
	_write(exe.get_base_dir().path_join("card_stuck"), "1\n")
	var out2 := _root.path_join("card_stuck")
	var r2 := SubprocessRunner.run(PackedStringArray(["/bin/bash", SubprocessRunner.repo_root().path_join(LAUNCHER), "--bench", "BENCH-09", "--exe", exe,
			"--out", out2, "--layout", "B", "--puzzle-mode", "run", "--card", "closed", "--mc-wait", "0"] + calm), 120)
	assert_int(int(r2["exit"])).override_failure_message(String(r2["output"])).is_equal(0)
	var s2 := _summarize(out2)
	var e2: Dictionary = (s2["configs"] as Array)[0]
	assert_str(String(e2["scene"])).is_equal("puzzle:B:run_closed")
	assert_array(e2["problems"] as Array).contains(["카드 상태 다름 1/1(닫힘이어야 함)"])
