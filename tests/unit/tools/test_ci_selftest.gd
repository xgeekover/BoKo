extends GdUnitTestSuite
## SELF — CI 판정기 자기 검증, 기록 재생 방식 (TEST_PLAN §3.12·§4.5, REQ-TEST-901·REQ-PROC-115).
## 견본 tests/fixtures/ci_selftest/<id>/ = selftest_live.py가 실제 파이프라인을 임시 사본에서 돌려 기록한 산출물(run/)과 기대(expected.json).
## 각 테스트는 judge_ci.py --selftest --only <id>(엔진 밖 판정기, 하위 프로세스)를 돌려 기대 판정(PASS 1 · FAIL + 검사 ID)과 같은지 본다.
## 실제 실행 표(느림 — Phase 게이트마다)는 tools/ci/selftest_live.sh가 따로 만든다. (P5-T) `self_cu_*`·`self_pr_*`·`self_p5_*` = CU1·PR1(G-1·G-3).
## 수정 라운드(FX-3): `c8_*` 견본은 기록 재생이 아니라 매번 **지금의** check_required_tests.py(C8)를 견본 소스 트리에 돌린다(B-01),
## `self_w1_*` = W1 창 모드 판정(B-02), `self_g1_*` = 게이트 실행 깨끗한 트리 G1(C-5 — B-08), `self_v12_*` = PENDING 표식 줄 V12(Queen D-086 — RA-04).
## 계획 표 밖 견본은 expected.json self_id가 null.

const FIXTURES := "res://tests/fixtures/ci_selftest"


func _replay(case_id: String) -> String:
	var judge := SubprocessRunner.repo_root() + "/tools/ci/judge_ci.py"
	var res := SubprocessRunner.run(PackedStringArray(["python3", "-I", judge, "--selftest",
		ProjectSettings.globalize_path(FIXTURES), "--only", case_id]), 120)
	var out := String(res["output"])
	assert_str(out).override_failure_message("%s replay\n%s" % [case_id, out]).contains("CI_SELFTEST RESULT: PASS cases=1 mismatches=0")
	assert_int(int(res["exit"])).is_equal(0)
	return out


func _expected_result(case_id: String) -> String:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURES + "/" + case_id + "/expected.json"))
	return String(d["result"])


## @test-id SELF-01
func test_assert_failure_is_fail() -> void:
	_replay("self_01")
	assert_str(_expected_result("self_01")).is_equal("FAIL")


## @test-id SELF-02
func test_push_error_is_fail() -> void:
	_replay("self_02")


## @test-id SELF-03
func test_runtime_error_is_fail() -> void:
	_replay("self_03")


## @test-id SELF-04
func test_test_file_parse_error_is_fail() -> void:
	_replay("self_04")


## @test-id SELF-05
func test_skipped_import_is_fail() -> void:
	_replay("self_05")


## @test-id SELF-06
func test_infinite_loop_times_out() -> void:
	_replay("self_06")


## @test-id SELF-07
func test_stale_results_xml_is_fail() -> void:
	_replay("self_07")


## @test-id SELF-08
func test_missing_suite_and_fail_fast_are_fail() -> void:
	_replay("self_08a")
	_replay("self_08b")


## @test-id SELF-09
func test_broken_non_test_script_is_fail() -> void:
	_replay("self_09")


## @test-id SELF-10
func test_missing_and_typo_test_ids_are_fail() -> void:
	_replay("self_10a")
	_replay("self_10b")
	# 얼린 결과가 아니라 지금의 C8을 견본 트리에 실제로 돌린다(태그 삭제 → R1, 오타 → R2)
	_replay("c8_tag_removed")
	_replay("c8_typo")


## @test-id SELF-11
func test_push_error_setting_removed_is_fail() -> void:
	_replay("self_11")


## @test-id SELF-12
func test_control_run_is_pass() -> void:
	_replay("self_12")
	assert_str(_expected_result("self_12")).is_equal("PASS")


## @test-id SELF-13
func test_unconsumed_boko_log_error_is_fail() -> void:
	_replay("self_13")


## @test-id SELF-14
func test_pre_import_violation_stops_before_import() -> void:
	_replay("self_14")


func test_required_tests_checker_runs_live_on_sample_trees() -> void:
	# C8(check_required_tests.py)를 견본 트리에 매번 실행: 대조군 PASS · 중복·태그 위치 → R2 · XML 없음·실패·오류·건너뜀·미실행 → R3 ·
	# 창 모드 ID가 headless XML에만 → R3(windowed) · W1 XML의 창 모드 실패 → R3 · 지난 게이트 뒤 사라진 ID → 경고(판정 PASS)
	for case_id: String in ["c8_control", "c8_duplicate", "c8_misplaced_tag", "c8_no_xml", "c8_failed", "c8_error", "c8_skipped",
			"c8_not_executed", "c8_windowed_headless_only", "c8_windowed_failed", "c8_removed_since_gate"]:
		_replay(case_id)


func test_windowed_w1_verdict_fixtures() -> void:
	# W1(--windowed) 판정: 대조군 PASS · 창 모드 XML <failure> · W1은 돌았는데 XML 0개 · --windowed 요청인데 W1 단계 없음 → FAIL W1
	for case_id: String in ["self_w1_pass", "self_w1_fail", "self_w1_missing", "self_w1_notrun"]:
		_replay(case_id)


func test_w2_optional_step_verdict_fixtures() -> void:
	# (P4-D — E-7) W2(--w2 선택 — 화면 순회·기준 그림): 대조군 PASS · 그림 차이·기준 없음 = 경고만 PASS(자동 실패 아님) ·
	# 찍어야 할 그림 못 찍음 → FAIL W2 · --w2 요청인데 W2 단계 없음 → FAIL W2. W2 기록이 없는 기존 견본 판정은 그대로(전체 자기 검증이 본다)
	for case_id: String in ["self_w2_pass", "self_w2_review", "self_w2_fail", "self_w2_notrun"]:
		_replay(case_id)


func test_pending_marker_lines_fail_the_run() -> void:
	# (P4-FT — Queen D-086 · 반박 검토 RA-04) V12: C6(그리고 W1) 로그에 대문자 PENDING 표식 줄이 하나라도 있으면 FAIL — 시험 실패가 0이어도.
	# 대조군 = 소문자 pending(요약 줄 pending=0 · 엔진 문장)만 있는 로그 PASS · 표식 줄 하나(C6 · W1 각각) → FAIL V12.
	# 나머지 견본의 판정은 그대로다(V12가 더해져도 실패 목록 불변 — 전체 자기 검증 test_full_selftest_covers_every_fixture가 본다)
	for case_id: String in ["self_v12_pass", "self_v12_fail", "self_v12_w1_fail"]:
		_replay(case_id)
	for case_id: String in ["self_v12_fail", "self_v12_w1_fail"]:
		var want: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURES + "/" + case_id + "/expected.json"))
		assert_array(want["must_fail"] as Array).contains_exactly(["V12"])


func test_gate_run_requires_committed_clean_tree() -> void:
	# G1: --phase 1 + dirty / 커밋 없음 → FAIL G1 · --phase 0 + dirty → PASS(경고 G1) · --phase 1 + 깨끗한 커밋 → PASS
	for case_id: String in ["self_g1_dirty_gate", "self_g1_nocommit_gate", "self_g1_dirty_plain", "self_g1_clean_gate"]:
		_replay(case_id)


func test_full_selftest_covers_every_fixture() -> void:
	# 견본 폴더 전체를 한 번에(새 견본이 어느 테스트에도 묶이지 않고 놓이는 일을 막는다)
	var judge := SubprocessRunner.repo_root() + "/tools/ci/judge_ci.py"
	var res := SubprocessRunner.run(PackedStringArray(["python3", "-I", judge, "--selftest", ProjectSettings.globalize_path(FIXTURES)]), 240)
	var out := String(res["output"])
	var n := DirAccess.get_directories_at(FIXTURES).size()
	assert_str(out).override_failure_message("full selftest\n%s" % out).contains("CI_SELFTEST RESULT: PASS cases=%d mismatches=0" % n)
	assert_int(int(res["exit"])).is_equal(0)


func test_every_self_id_has_a_fixture() -> void:
	var ids := PackedStringArray()
	for d: String in DirAccess.get_directories_at(FIXTURES):
		var expected: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURES + "/" + d + "/expected.json"))
		if expected.get("self_id") == null:
			continue   # 계획 표 밖 견본(c8_*·self_w1_*·self_g1_* 일부) — 위의 이름 붙은 테스트가 돌린다
		if not ids.has(String(expected["self_id"])):
			ids.append(String(expected["self_id"]))
	ids.sort()
	var want := PackedStringArray()
	for k: int in range(1, 15):
		want.append("SELF-%02d" % k)
	assert_array(ids).contains_exactly(want)


## (ID 없음 — S-OBS, Queen D-065 Q17 (a), P3-K 6b) C4 계획 ID 추출기의 `name` = 이름 칸 첫 백틱 쌍 안 `test_…`만.
## 꼬리 표기 `(P3)`·`(창 모드)`·`(**조건부** …)`는 이름이 아니다(옛 꼴: "test_block_editor_drag_and_tap` (P3) (창 모드)").
## ID·합계·Phase·모드는 그대로여야 한다(R4 — 계획 합계 665: P5 단계 0이 MT-165 · 단계 3이 SCN-07 · P6 단계 0이 P6 기능 ID 6개 · P7 단계 0(P7-S)이 LK-T11(긴 반복 누수)을 더함 — Queen D-095 E-16 · Q-I-1 · D-111 · D-127 Q-PA7-3, TEST_PLAN §3.0).
func test_planned_test_names_are_the_first_backtick_pair() -> void:
	var out_dir := SubprocessRunner.fresh_dir("ci_selftest_planned_names")
	var out_file := out_dir.path_join("planned_tests.json")
	var res := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root() + "/tools/ci/extract_planned_tests.py",
		"--out", ProjectSettings.globalize_path(out_file)]), 60)
	var text := String(res["output"])
	assert_int(int(res["exit"])).override_failure_message(text).is_equal(0)
	assert_str(text).contains("PLANNED_TESTS RESULT: PASS total=665 r4=pass")
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(out_file))
	var by_id: Dictionary = {}
	var tails := PackedStringArray()
	for p: Variant in (doc["ids"] as Array):
		var d: Dictionary = p
		by_id[String(d["id"])] = d
		var name := String(d["name"])
		if name.contains("`") or name.contains(" ") or name.contains("("):
			tails.append("%s=%s" % [d["id"], name])
	assert_array(Array(tails)).override_failure_message("name tails:\n" + "\n".join(tails)).is_empty()
	assert_str(String((by_id["SCN-03"] as Dictionary)["name"])).is_equal("test_block_editor_drag_and_tap")
	assert_str(String((by_id["SCN-03"] as Dictionary)["mode"])).is_equal("windowed")      # 꼬리의 (창 모드) 표기는 모드로 남는다
	assert_int(int((by_id["SCN-03"] as Dictionary)["phase"])).is_equal(3)                  # 꼬리의 (P3) 표기는 Phase로 남는다
	assert_str(String((by_id["RW-T08"] as Dictionary)["name"])).is_equal("test_persistence_bonus_once")
	assert_str(String((by_id["LC-T16"] as Dictionary)["name"])).is_equal("")               # 이름 칸이 백틱 test_로 시작하지 않으면 빈 값(옛 꼴 그대로)
	SubprocessRunner.remove_tree(out_dir)


func test_p5_core_untouched_and_rehearsal_verdict_fixtures() -> void:
	# (P5-T — MODULE_SYSTEM §10.3) CU1(G-1·G-1′ 목록 — CU 단계) · PR1(G-3 플러그 리허설 — PR 단계): 대조군 PASS(병합 2 · 리허설 PASS) ·
	# 병합 하나가 tests/를 건드림 · 선언된 병합 0(공허 통과 금지) · 새 모듈이 어느 add 병합에도 없음 → CU1 / 리허설 diffs 2 ·
	# --rehearsal 요청인데 PR 단계 없음 → PR1 / --phase 5인데 두 단계 모두 없음 → CU1·PR1. 기존 견본 44개의 판정은 그대로(위 시험들).
	for case_id: String in ["self_p5_gate_pass", "self_cu_fail", "self_cu_empty", "self_cu_uncovered", "self_pr_fail", "self_pr_notrun",
			"self_p5_missing"]:
		_replay(case_id)
	assert_str(_expected_result("self_p5_gate_pass")).is_equal("PASS")
