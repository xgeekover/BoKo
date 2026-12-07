extends GdUnitTestSuite
## 자동 대리 점검 분석기의 파이썬 단위 시험(`tests/unit/tools/test_auto_playcheck_analysis.py` — 검출기 판별력·행 판정·오디오 분석)을
## C6 GdUnit 실행 안에서 돌린다 — 계획 표 밖 회귀 시험(ID 없음, Phase 2 수정 라운드 2 F-8 · PHASE2_NOTES_AUTO Q-AUTO-1).
## **실물**: 파이썬 표준 라이브러리 unittest를 하위 프로세스(`python3 -I -m unittest discover`)로 — 견본(합성 AVI·합성 프레임)은 그 시험
## 파일이 만든다. 판정 = 종료 코드 0 · "OK" · 돈 시험 수가 MIN_TESTS 아래로 줄지 않음(시험이 조용히 빠져도 잡는다).
## MIN_TESTS 이력: 18(P2-AUTO) → 20(P2 수정 라운드 2 — 실제로는 18로 남아 있었다) → **24**(P3 착수 묶음 Q-FX3-2 — cam_close 검출기 시험 4개).
## 파이썬 시험을 더하면 이 수도 올린다(내리지 않는다).

const PY_DIR := "tests/unit/tools"
const PY_PATTERN := "test_auto_playcheck*.py"
const MIN_TESTS: int = 24


func test_playcheck_analyzer_python_tests_pass() -> void:
	var start_dir: String = SubprocessRunner.repo_root().path_join(PY_DIR)
	var r: Dictionary = SubprocessRunner.run(PackedStringArray(["python3", "-I", "-m", "unittest", "discover", "-s", start_dir, "-p",
			PY_PATTERN]), 120)
	var out: String = String(r["output"])
	assert_int(int(r["exit"])).override_failure_message("python unittest exit %d:\n%s" % [int(r["exit"]), out.right(3000)]).is_equal(0)
	var rx := RegEx.create_from_string("Ran (\\d+) tests?")
	var m: RegExMatch = rx.search(out)
	assert_object(m).override_failure_message("no 'Ran N tests' line:\n%s" % out.right(2000)).is_not_null()
	if m != null:
		assert_int(int(m.get_string(1))).is_greater_equal(MIN_TESTS)
	assert_bool(SubprocessRunner.lines_with_prefix(out, "OK").size() > 0).override_failure_message("no OK line:\n%s" % out.right(2000)).is_true()
	assert_str(out).not_contains("FAILED")
