extends GdUnitTestSuite
## P8-T CI 도구 자기 시험(계획 표 밖 — ID 태그 없음, 계획 합계 665 불변):
## ① E 게이트 Phase 8(check_required_tests.py --evidence --phase 8 — TEST_PLAN §5.6 v0.7.35): 견본 폴더 재생(ev_p8_* · ev_p7_scn06_old_commit) +
##    견본 ev_p8_complete의 사본에서 **한 곳만 틀리게** 고친 경우마다 그 항목이 INCOMPLETE · 빠진 칸 이름이 맞는지(해시 1자 · 커밋 1자 · 제목 줄 · 판 · run_id …).
## ② 판정 불가 기록: "됨" 항목만 · 실제 기록이 먼저 · 틀린 기록은 세지 않음 · basis=undecidable로 따로 보임(통과가 아니다 — ADR-0023).
## ③ Phase 7은 이 저장소의 실제 기록으로 COMPLETE 그대로 · 출력에 basis 없음(D-163 ⑤ 커밋 대조를 넣은 뒤에도).
## ④ 시간 한도(TEST_PLAN §4.1 "P8 첫 CI 변경"): 게이트 run hvvs 실측 × 5 이상 · C6 = run_tests.sh 기본 = PR 안쪽 tests · PR 단계 ≥ 안쪽 한도 합.
## ⑤ 명세의 구멍 여섯(Queen 결정): 결과가 판정 불가인 실제 기록 · 게이트 커밋을 정하는 run · 기록 자신의 커밋 칸 · 릴리스 노트 해시 · 게이트 run_id 칸 · manifest 결말. 규칙마다 견본이 있고,
##    **일부러 망가뜨린 검사기**(그 규칙만 뺀 사본)에 그 견본을 돌리면 자기 시험이 실패하는지도 매번 본다.
## ⑥ 이름표만 먼저(`--tags` — D-206): 같은 이름표 둘 · 시험이 아닌 줄 위의 이름표 · 이름표 없는 고친 결함을 시험을 돌리지 않고 잡는다. 창 게이트가 시작할 때 부른다.
## 견본은 tests/fixtures/ci_selftest/. 근거 docs/phase-reports/PHASE8_NOTES_T.md.

const FIXTURES := "res://tests/fixtures/ci_selftest"
const WORK := "test/ci_tools_p8"
const EV := "docs/phase-reports/evidence/P8/"
const REL := "docs/release/0.3.4/"
const RUN_ID := "20261223T010203Z-1234567-qwer"
const OLD_RUN_ID := "20261222T010203Z-abcdef1-asdf"
const SUMS := REL + "BoKo-0.3.4-SHA256SUMS.txt"
const UND_REHEARSAL := EV + "UNDECIDABLE_MAN-P8-03_2026-12-23.md"

var _tmp := ""
var _n := 0


func before_test() -> void:
	_tmp = SubprocessRunner.fresh_dir(WORK)
	_n = 0


func after_test() -> void:
	SubprocessRunner.remove_tree(_tmp)


func test_evidence_p8_fixtures() -> void:
	for case_id: String in ["ev_p8_complete", "ev_p8_partial", "ev_p8_undecidable", "ev_p8_other_commit", "ev_p8_undecidable_not_allowed", "ev_p8_no_gate",
			"ev_p8_record_undecidable", "ev_p8_failed_record", "ev_p8_gate_failed", "ev_p8_commit_in_remark", "ev_p8_notes_wrong_hash", "ev_p8_run_id_in_history",
			"ev_p8_manifest_failed", "ev_p7_scn06_old_commit"]:
		var res := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root() + "/tools/ci/judge_ci.py", "--selftest",
			ProjectSettings.globalize_path(FIXTURES), "--only", case_id]), 120)
		assert_str(String(res["output"])).override_failure_message("%s replay\n%s" % [case_id, res["output"]]) \
				.contains("CI_SELFTEST RESULT: PASS cases=1 mismatches=0")
		assert_int(int(res["exit"])).is_equal(0)


## 견본 저장소(기본 = ev_p8_complete)의 사본
func _repo(from: String = "ev_p8_complete") -> String:
	_n += 1
	var repo := _tmp.path_join("repo_%d" % _n)
	SubprocessRunner.copy_tree(ProjectSettings.globalize_path(FIXTURES + "/" + from + "/repo"), repo)
	return repo


func _write(repo: String, rel: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(repo.path_join(rel).get_base_dir())
	var f := FileAccess.open(repo.path_join(rel), FileAccess.WRITE)
	f.store_string(text)
	f.close()


## 파일 하나의 글 한 곳을 바꾼다 — 바꿀 글이 없으면 시험이 틀린 것(조용히 넘기지 않는다)
func _edit(repo: String, rel: String, from: String, to: String) -> void:
	var text := FileAccess.get_file_as_string(repo.path_join(rel))
	assert_int(text.count(from)).override_failure_message("%s: %d x '%s'" % [rel, text.count(from), from]).is_greater(0)
	_write(repo, rel, text.replace(from, to))


func _evidence(repo: String, phase: String = "8") -> Dictionary:
	var out_file := _tmp.path_join("evidence.json")
	var res := SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root() + "/tools/ci/check_required_tests.py",
		"--evidence", "--phase", phase, "--repo", repo, "--out", out_file]), 60)
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(out_file))
	var items := {}
	for it: Variant in (doc["items"] as Array):
		items[String((it as Dictionary)["id"])] = it
	return {"output": String(res["output"]), "exit": int(res["exit"]), "doc": doc, "items": items}


func _assert_incomplete(repo: String, item: String, missing: Array, what: String) -> void:
	var r := _evidence(repo)
	var it := (r["items"] as Dictionary)[item] as Dictionary
	assert_str(String(it["status"])).override_failure_message("%s: %s\n%s" % [what, item, r["output"]]).is_equal("INCOMPLETE")
	assert_array(it["missing_fields"] as Array).override_failure_message("%s: %s\n%s" % [what, item, r["output"]]).contains_exactly_in_any_order(missing)
	assert_str(String((r["doc"] as Dictionary)["result"])).is_equal("INCOMPLETE")
	assert_int(int(r["exit"])).is_equal(1)


func test_evidence_p8_rejects_one_wrong_place() -> void:
	var sums := FileAccess.get_file_as_string(FIXTURES + "/ev_p8_complete/repo/" + SUMS)
	var hash1 := sums.left(64)
	var wrong := hash1.left(63) + ("0" if hash1.right(1) != "0" else "1")   # 16진 한 자만 다름
	var gate := "1234567def5678abc1234def5678abc1234def56"
	var gate_wrong := gate.left(39) + "7"
	var ko := "docs/release/INSTALL_ko.md"
	var notes := REL + "RELEASE_NOTES.md"
	var manifest := REL + "release_manifest.json"
	for c: Array in [
		# [무엇, 파일, 바꿀 글, 바꾼 글, 항목, 빠진 칸]
		["hash digit in SHA256SUMS", SUMS, hash1, wrong, "SHA256SUMS", ["manifest_match"]],
		["hash digit in the manifest", manifest, hash1, wrong, "SHA256SUMS", ["manifest_match"]],
		["package name", SUMS, "macos-universal", "macos-arm64", "SHA256SUMS", ["manifest_match"]],
		["one space", SUMS, "  BoKo-0.3.4-linux", " BoKo-0.3.4-linux", "SHA256SUMS", ["lines"]],
		["fourth line", SUMS, hash1, wrong + "  extra.zip\n" + hash1, "SHA256SUMS", ["lines"]],
		["commit digit in the manifest", manifest, gate, gate_wrong, "RELEASE-MANIFEST", ["commit_match"]],
		["short commit in the manifest", manifest, gate, "1234567", "RELEASE-MANIFEST", ["commit"]],
		["other version in the manifest", manifest, "\"core_version\": \"0.3.4\"", "\"core_version\": \"0.3.5\"", "RELEASE-MANIFEST", ["core_version"]],
		["no FULL line", manifest, "MODULE_VALIDATOR RESULT: PASS", "ok", "RELEASE-MANIFEST", ["module_full"]],
		["PCK check commit", EV + "PCK-CHECK_2026-12-23.json", "1234567", "1234568", "PCK-CHECK", ["commit_match"]],
		["PCK check format", EV + "PCK-CHECK_2026-12-23.json", "boko.release_pck_check", "boko.other", "PCK-CHECK", ["format"]],
		["commit digit in a record", EV + "SMOKE_macos_2026-12-23.md", gate, gate_wrong, "SMOKE-MACOS", ["commit_match"]],
		["result cells left empty", EV + "MAN-P8-03_2026-12-23.md", "| 통과 |", "| |", "MAN-P8-03", ["result"]],
		["notes of another version", notes, "| 판 | 0.3.4(", "| 판 | 0.3.5(", "RELEASE-NOTES", ["version"]],
		["no known-issues heading", notes, "## 알려진 문제", "알려진 문제", "RELEASE-NOTES", ["known_issues"]],
		["another gate run", notes, RUN_ID, OLD_RUN_ID, "RELEASE-NOTES", ["run_id_match"]],
		["hash digit in the notes", notes, hash1, wrong, "RELEASE-NOTES", ["manifest_match"]],
		["hash of another package", notes, "| Linux 파일 SHA-256 |", "| 맥 파일 SHA-256 다시 |", "RELEASE-NOTES", ["manifest_match"]],
		["hash without a package", notes, "| Linux 파일 SHA-256 |", "| 파일 SHA-256 |", "RELEASE-NOTES", ["manifest_match"]],
		["one package hash missing", notes, hash1, "(비어 있음)", "RELEASE-NOTES", ["sha256"]],
		["PCK check undecidable", EV + "PCK-CHECK_2026-12-23.json", "\"PASS\"", "\"판정 불가\"", "PCK-CHECK", ["result_undecidable"]],
		["no commit row, gate commit in a remark", EV + "SMOKE_macos_2026-12-23.md", "| 빌드 | 커밋", "| 비고 | 게이트 커밋", "SMOKE-MACOS", ["build", "commit_match"]],
		["report of another run", "docs/phase-reports/PHASE8_REPORT.md", RUN_ID, OLD_RUN_ID, "PHASE-REPORT", ["run_id_match"]],
		["report names an earlier round first", "docs/phase-reports/PHASE8_REPORT.md", "실행**: `", "실행**: `" + OLD_RUN_ID + "` 다음 `", "PHASE-REPORT", ["run_id_match"]],
		["another gate run, the right one in a remark", notes, "| 게이트 실행 | `" + RUN_ID + "` |", "| 게이트 실행 | `" + OLD_RUN_ID + "` |\n| 비고 | 다음 회차 `" + RUN_ID + "` |",
				"RELEASE-NOTES", ["run_id_match"]],
		["two fields disagree", notes, "| 판 | 0.3.4(", "| gate_run | `" + OLD_RUN_ID + "` |\n| 판 | 0.3.4(", "RELEASE-NOTES", ["run_id_match"]],
		["run only in the text", notes, "| 게이트 실행 |", "| 시험 기록 |", "RELEASE-NOTES", ["gate_run"]],
		["no Windows heading", ko, "## Windows", "Windows", "INSTALL-KO", ["heading_windows"]],
		["heading only inside a code fence", ko, "## macOS", "```\n## macOS\n```", "INSTALL-KO", ["heading_macos"]],
	]:
		var repo := _repo()
		_edit(repo, String(c[1]), String(c[2]), String(c[3]))
		_assert_incomplete(repo, String(c[4]), c[5] as Array, String(c[0]))


func test_evidence_p8_gate_run_and_version_folder() -> void:
	# 마지막 게이트 run이 창 실행이 아니면(완전하지 않음) 그 앞의 완전한 run이 게이트 커밋을 정한다 → 새 커밋의 기록은 맞지 않는다
	var repo := _repo()
	_edit(repo, EV + RUN_ID + "/run.json", "\"windowed\": true", "\"windowed\": false")
	var r := _evidence(repo)
	assert_str(String(((r["doc"] as Dictionary)["gate"] as Dictionary)["run_id"])).is_equal(OLD_RUN_ID)
	assert_array((((r["items"] as Dictionary)["AUTO-P8-01-MACOS"]) as Dictionary)["missing_fields"] as Array).contains_exactly(["commit_match"])
	# 마지막 run이 FAIL · 더러운 트리 · 다른 Phase여도 같다 — 게이트 커밋은 앞의 PASS run
	for c: Array in [["/verdict.json", "\"PASS\"", "\"FAIL\"", "verdict_fail"], ["/run.json", "\"dirty\": false", "\"dirty\": true", "dirty"],
			["/run.json", "\"phase\": 8", "\"phase\": 7", "phase"], ["/run.json", "\"dirty\": false,", "", "dirty"]]:
		repo = _repo()
		_edit(repo, EV + RUN_ID + String(c[0]), String(c[1]), String(c[2]))
		r = _evidence(repo)
		assert_str(String(((r["doc"] as Dictionary)["gate"] as Dictionary)["run_id"])).override_failure_message(str(c)).is_equal(OLD_RUN_ID)
		assert_str(String((r["doc"] as Dictionary)["result"])).is_equal("INCOMPLETE")
		# 앞의 run까지 그러면 게이트가 없다 — GATE-RUN 줄이 까닭을 말한다
		_edit(repo, EV + OLD_RUN_ID + String(c[0]), String(c[1]), String(c[2]))
		_assert_incomplete(repo, "GATE-RUN", [c[3]], str(c))
	# run_id 꼴이 아닌 폴더(그림 모음 등)는 게이트 run이 아니다
	repo = _repo()
	SubprocessRunner.copy_tree(repo.path_join(EV + OLD_RUN_ID), repo.path_join(EV + "z_shots"))
	r = _evidence(repo)
	assert_str(String(((r["doc"] as Dictionary)["gate"] as Dictionary)["run_id"])).is_equal(RUN_ID)
	assert_str(String((r["doc"] as Dictionary)["result"])).override_failure_message(String(r["output"])).is_equal("COMPLETE")
	assert_str(String(r["output"])).contains("EVIDENCE_ITEM GATE-RUN PRESENT files=2 missing=- path=%s%s " % [EV, RUN_ID])   # 대조에 쓴 run이 보인다
	# 지난 판 폴더의 짝(체크섬 = manifest)이 이번 판의 빠진 체크섬을 채우지 못한다
	SubprocessRunner.copy_tree(repo.path_join("docs/release/0.3.4"), repo.path_join("docs/release/0.3.3"))
	DirAccess.rename_absolute(repo.path_join("docs/release/0.3.3/BoKo-0.3.4-SHA256SUMS.txt"), repo.path_join("docs/release/0.3.3/BoKo-0.3.3-SHA256SUMS.txt"))
	_edit(repo, "docs/release/0.3.3/release_manifest.json", "1234567def5678", "abcdef1def5678")
	DirAccess.remove_absolute(repo.path_join(SUMS))
	_assert_incomplete(repo, "SHA256SUMS", ["commit_match"], "checksums of an older version folder")


## ev_p8_complete의 MAN-P8-03을 실제 기록 대신 판정 불가 기록(견본 ev_p8_undecidable의 것)으로
func _undecidable_repo() -> String:
	var repo := _repo()
	DirAccess.remove_absolute(repo.path_join(EV + "MAN-P8-03_2026-12-23.md"))
	_write(repo, UND_REHEARSAL, FileAccess.get_file_as_string(FIXTURES + "/ev_p8_undecidable/repo/" + UND_REHEARSAL))
	return repo


func test_undecidable_record_rules() -> void:
	var r := _evidence(_undecidable_repo())
	assert_str(String(r["output"])).override_failure_message(String(r["output"])).contains(
			"EVIDENCE_ITEM MAN-P8-03 PRESENT files=1 missing=- path=%s (있음) basis=undecidable" % UND_REHEARSAL)
	assert_str(String(r["output"])).contains("REQUIRED_EVIDENCE RESULT: COMPLETE phase=8 items=20 present=20 incomplete=0 not_run=0")
	assert_int(int(((r["doc"] as Dictionary)["counts"] as Dictionary)["undecidable"])).is_equal(1)
	# 틀린 판정 불가 기록은 세지 않는다
	for c: Array in [
		["other item", "| 항목 | MAN-P8-03 |", "| 항목 | MAN-P8-02-LINUX |", ["item_match"]],
		["no item", "| 항목 | MAN-P8-03 |\n", "", ["item"]],
		["result is a pass", "| 결과 | 판정 불가 |", "| 결과 | 통과 |", ["result"]],
		["result only in the reason", "| 결과 | 판정 불가 |", "| 사유 2 | 결과: 판정 불가 |", ["result"]],
		["two results", "| 결과 | 판정 불가 |", "| 결과 | 판정 불가 |\n| 결과 | 통과 |", ["result"]],
		["no decision id", "| D-165 |", "| U-P8-4 |", ["decision"]],
		["commit digit", "1234567def5678abc1234def5678abc1234def56", "1234567def5678abc1234def5678abc1234def57", ["commit_match"]],
		["short digits-only commit", "1234567def5678abc1234def5678abc1234def56", "1234567", ["build"]],
		["placeholder commit", "`1234567def5678abc1234def5678abc1234def56`", "<게이트 커밋 40자>", ["build"]],
		["no date", "| 일시 | 2026-12-23 |", "| 일시 | YYYY-MM-DD |", ["datetime"]],
		["no executor", "| 실행자 | 기록 작업자 |", "| 실행자 | |", ["executor"]],
	]:
		var repo := _undecidable_repo()
		_edit(repo, UND_REHEARSAL, String(c[1]), String(c[2]))
		_assert_incomplete(repo, "MAN-P8-03", c[3] as Array, String(c[0]))


func test_real_record_wins_over_undecidable() -> void:
	var und := FileAccess.get_file_as_string(FIXTURES + "/ev_p8_undecidable/repo/" + UND_REHEARSAL)
	var repo := _repo()
	_write(repo, UND_REHEARSAL, und)
	var it := (_evidence(repo)["items"] as Dictionary)["MAN-P8-03"] as Dictionary
	assert_str(String(it["basis"])).is_equal("record")
	# 실제 기록이 지난 커밋 것이면 판정 불가 기록을 본다(그 기록이 근거로 앞에 보인다)
	_edit(repo, EV + "MAN-P8-03_2026-12-23.md", "1234567def5678", "abcdef1def5678")
	it = (_evidence(repo)["items"] as Dictionary)["MAN-P8-03"] as Dictionary
	assert_str(String(it["status"])).is_equal("PRESENT")
	assert_str(String(it["basis"])).is_equal("undecidable")
	assert_str(String(((it["files"] as Array)[0] as Dictionary)["path"])).is_equal(UND_REHEARSAL)


## 기록의 결말: 항목 줄 · JSON에 outcome으로 보인다. 있음 ≠ 통과. 결말이 아닌 것(판정 불가 · 아마 됨 · 해당 없음뿐)은 실제 기록이 아니다
func test_record_outcome_is_visible() -> void:
	var smoke := EV + "SMOKE_macos_2026-12-23.md"
	for c: Array in [
		# [결과 칸, 결말(빈 글 = INCOMPLETE), 빠진 칸]
		["통과", "PASS", ""], ["RELEASE_SMOKE RESULT: PASS modules=4 failed=0 errors=0", "PASS", ""], ["**PASS** (3/3 — 종료 코드 · failures · errors)", "PASS", ""],
		["문제 0건", "PASS", ""], ["PASS — 통과로 세지 않음(D-052)", "PASS", ""],
		["FAIL", "FAIL", ""], ["RELEASE_SMOKE RESULT: FAIL reason=no_boot_line", "FAIL", ""], ["실패", "FAIL", ""], ["불통과", "FAIL", ""], ["통과하지 못함", "FAIL", ""],
		["PASS 3 · FAIL 1", "FAIL", ""], ["PASS 9 · FAIL 0/3", "FAIL", ""], ["종료 코드 1", "FAIL", ""], ["통과, failures=2", "FAIL", ""], ["문제 2건", "PROBLEM", ""],
		["판정 불가", "", "result_undecidable"], ["판정 불가 — 통과로 봄", "", "result_undecidable"], ["UNDECIDABLE", "", "result_undecidable"],
		["아마 됨", "", "result"], ["해당 없음", "", "result"], ["통과로 세지 않음", "", "result"], ["통과 / 문제 n건", "", "result"], ["<통과 / 문제 n건>", "", "result"],
	]:
		var repo := _repo()
		DirAccess.remove_absolute(repo.path_join(EV + "SMOKE_macos_2026-12-22.md"))
		_edit(repo, smoke, "| 결과 | PASS(종료 코드 0) |", "| 결과 | %s |" % c[0])
		if String(c[1]).is_empty():
			_assert_incomplete(repo, "SMOKE-MACOS", [c[2]], String(c[0]))
			continue
		var r := _evidence(repo)
		assert_str(String(((r["items"] as Dictionary)["SMOKE-MACOS"] as Dictionary)["outcome"])).override_failure_message("%s\n%s" % [c[0], r["output"]]).is_equal(String(c[1]))
		assert_str(String(r["output"])).contains("path=%s (있음) basis=record outcome=%s" % [smoke, c[1]])
	# 같은 커밋의 FAIL 기록은 다음 날 PASS 기록에 가려지지 않는다
	var two := _repo()
	_write(two, EV + "SMOKE_macos_2026-12-24.md", FileAccess.get_file_as_string(two.path_join(smoke)))
	_edit(two, smoke, "PASS(종료 코드 0)", "FAIL(종료 코드 1)")
	assert_str(String(_evidence(two)["output"])).contains("EVIDENCE_ITEM SMOKE-MACOS PRESENT files=3 missing=- path=%s (있음) basis=record outcome=FAIL" % smoke)
	# 결과 줄이 없는 양식(§7.1): 결과 열의 한 칸이라도 비면 미실행 · 판정 불가면 판정 불가
	var form := EV + "MAN-P8-02_macos_2026-12-23.md"
	for c2: Array in [["| 문제[하] |", "| |", "result"], ["| 문제[하] |", "| 판정 불가 |", "result_undecidable"]]:
		var repo2 := _repo()
		_edit(repo2, form, String(c2[0]), String(c2[1]))
		_assert_incomplete(repo2, "MAN-P8-02-MACOS", [c2[2]], str(c2))


## manifest의 결말: 내보내기 종료 · 로그 오류 · PCK 대조 · 모듈 FULL 가운데 하나라도 어긋나면 outcome=FAIL(있음 ≠ 통과). repack_same_hash는 값만 보인다
func test_manifest_outcome_is_visible() -> void:
	var manifest := REL + "release_manifest.json"
	for c: Array in [
		# [무엇, 바꿀 글, 바꾼 글, 결말, repack 값]
		["as is", "\"macos\"", "\"macos\"", "PASS", "windows:true,linux:true,macos:true"],
		["export failed", "\"export_exit\": 0", "\"export_exit\": 1", "FAIL", "windows:true,linux:true,macos:true"],
		["errors in the log", "\"log_errors\": 0", "\"log_errors\": 3", "FAIL", "windows:true,linux:true,macos:true"],
		["PCK check failed", "\"pck_check\": \"PASS", "\"pck_check\": \"FAIL", "FAIL", "windows:true,linux:true,macos:true"],
		["PCK check without a verdict", "\"pck_check\": \"PASS ", "\"pck_check\": \"", "FAIL", "windows:true,linux:true,macos:true"],
		["module check failed", "MODULE_VALIDATOR RESULT: PASS", "MODULE_VALIDATOR RESULT: FAIL", "FAIL", "windows:true,linux:true,macos:true"],
		["repack differs", "\"repack_same_hash\": true", "\"repack_same_hash\": false", "PASS", "windows:false,linux:false,macos:false"],
	]:
		var repo := _repo()
		_edit(repo, manifest, String(c[1]), String(c[2]))
		assert_str(String(_evidence(repo)["output"])).override_failure_message("%s\n%s" % [c[0], _evidence(repo)["output"]]).contains(
				"EVIDENCE_ITEM RELEASE-MANIFEST PRESENT files=1 missing=- path=%s (있음) basis=record outcome=%s repack_same_hash=%s\n" % [manifest, c[3], c[4]])


## 규칙 하나만 뺀 검사기 사본에 그 견본을 돌리면 자기 시험이 실패해야 한다 — 견본이 그 규칙을 실제로 지키는지(판별력)
func test_broken_checkers_are_caught_by_fixtures() -> void:
	var src := SubprocessRunner.repo_root() + "/tools/ci/"
	var checker := FileAccess.get_file_as_string(src + "check_required_tests.py")
	_write(_tmp, "judge_ci.py", FileAccess.get_file_as_string(src + "judge_ci.py"))
	for c: Array in [
		# [뺀 규칙, 원래 글, 망가뜨린 글, 잡아야 할 견본]
		["1 undecidable result counts as a record", "if outcome in (None, \"UNDECIDABLE\"):", "if outcome is None:", "ev_p8_record_undecidable"],
		["1 outcome not shown", "\" outcome=\" + it[\"outcome\"] if it.get(\"outcome\") else \"\"", "\"\"", "ev_p8_failed_record"],
		["2 failed run sets the gate commit", "(\"verdict_fail\", verdict[\"result\"] == \"PASS\")", "(\"verdict_fail\", True)", "ev_p8_gate_failed"],
		["3 commit from any line", "values = ev_record_values(lines, EV_COMMIT_LABEL)", "values = lines", "ev_p8_commit_in_remark"],
		["3 one matching commit in the row is enough", "commits and all(gate", "commits and any(gate", "ev_p8_commit_in_remark"],
		["4 notes hashes not compared", "                wrong = True", "                found.add(names[0] if names else \"\")", "ev_p8_notes_wrong_hash"],
		["5 run_id from any line", "found = [EV_RUN_ID.search(v) for v in ev_record_values(lines, EV_GATE_RUN_LABEL)]", "found = [EV_RUN_ID.search(v) for v in lines if v[:1] != \"#\"]",
				"ev_p8_run_id_in_history"],
		["5 a later run_id in the field counts", "found = [EV_RUN_ID.search(v) for v in ev_record_values(lines, EV_GATE_RUN_LABEL)]",
				"found = [m for v in ev_record_values(lines, EV_GATE_RUN_LABEL) for m in EV_RUN_ID.finditer(v)]", "ev_p8_complete"],
		["5 one matching field is enough", "== {gate[\"run_id\"]} else", "& {gate[\"run_id\"]} else", "ev_p8_run_id_in_history"],
		["6 manifest outcome ignored", "return \"PASS\" if ok else \"FAIL\"", "return \"PASS\"", "ev_p8_manifest_failed"],
		["6 repack value not printed", "\" repack_same_hash=\" + repack if repack else \"\"", "\"\"", "ev_p8_manifest_failed"],
		["commit not matched", "commits and all(gate[\"commit\"].startswith(c) for c in commits)", "commits", "ev_p7_scn06_old_commit"],
		["undecidable allowed everywhere", "elif item.get(\"undecidable\") and undecidable_root:", "elif undecidable_root:", "ev_p8_undecidable_not_allowed"],
		["undecidable shown as a record", "basis = \"undecidable\"", "basis = \"record\"", "ev_p8_undecidable"],
		["run_id not matched", "return [] if set(ev_gate_runs(ev_lines(full) or [])) == {gate[\"run_id\"]} else [\"run_id_match\"]", "return []", "ev_p8_other_commit"],
	]:
		assert_int(checker.count(String(c[1]))).override_failure_message("%s: %d x '%s'" % [c[0], checker.count(String(c[1])), c[1]]).is_equal(1)
		for broken: bool in [false, true]:
			_write(_tmp, "check_required_tests.py", checker.replace(String(c[1]), String(c[2])) if broken else checker)
			var res := SubprocessRunner.run(PackedStringArray(["python3", "-I", _tmp.path_join("judge_ci.py"), "--selftest",
				ProjectSettings.globalize_path(FIXTURES), "--only", String(c[3])]), 120)
			var want := "FAIL cases=1 mismatches=1" if broken else "PASS cases=1 mismatches=0"
			assert_str(String(res["output"])).override_failure_message("%s broken=%s\n%s" % [c[0], broken, res["output"]]).contains("CI_SELFTEST RESULT: " + want)


## D-163 ⑤ — SCN06-3RUN에 커밋 대조를 넣은 뒤에도 승인된 Phase 7 기록은 COMPLETE 그대로, 출력 꼴도 그대로(basis · undecidable 없음)
func test_phase7_records_stay_complete() -> void:
	var r := _evidence(SubprocessRunner.repo_root(), "7")
	assert_str(String(r["output"])).override_failure_message(String(r["output"])).contains(
			"REQUIRED_EVIDENCE RESULT: COMPLETE phase=7 items=10 present=10 incomplete=0 not_run=0")
	assert_str(String(r["output"])).not_contains("basis")
	assert_bool(((r["doc"] as Dictionary)["counts"] as Dictionary).has("undecidable")).is_false()
	assert_bool((((r["items"] as Dictionary)["SCN06-3RUN"]) as Dictionary).has("basis")).is_false()
	# 게이트 커밋 규칙(PASS run만)은 Phase 7에도 같다
	var repo := _repo("ev_p7_complete")
	_edit(repo, "docs/phase-reports/evidence/P7/20261221T010203Z-abc1234-qwer/verdict.json", "\"PASS\"", "\"FAIL\"")
	var p7 := _evidence(repo, "7")["items"] as Dictionary
	assert_array((p7["GATE-RUN"] as Dictionary)["missing_fields"] as Array).contains_exactly(["verdict_fail"])
	assert_array((p7["SCN06-3RUN"] as Dictionary)["missing_fields"] as Array).contains_exactly(["gate_commit"])
	# 게이트 run_id 칸 규칙도 — 보고서의 그 칸이 다른 run이면 PHASE7_REPORT도 불완전
	repo = _repo("ev_p7_complete")
	_edit(repo, "docs/phase-reports/PHASE7_REPORT.md", "20261221T010203Z-abc1234-qwer", "20261221T000000Z-abc1234-asdf")
	p7 = _evidence(repo, "7")["items"] as Dictionary
	assert_array((p7["PHASE-REPORT"] as Dictionary)["missing_fields"] as Array).contains_exactly(["run_id_match"])
	# 게이트 전 커밋(100e797)의 기록은 있되 맞는 것으로 세지 않는다
	for f: Variant in ((((r["items"] as Dictionary)["SCN06-3RUN"]) as Dictionary)["files"] as Array):
		var d := f as Dictionary
		assert_array(d["missing"] as Array).override_failure_message(str(d)).is_equal([] if String(d["path"]).contains("142844Z") else ["commit_match"])


# ================================================================================================ 시간 한도(TEST_PLAN §4.1)
func _limit(file: String, pattern: String) -> int:
	var re := RegEx.create_from_string(pattern)
	var m := re.search_all(FileAccess.get_file_as_string("res://" + file))
	assert_int(m.size()).override_failure_message("%s: %d x %s" % [file, m.size(), pattern]).is_equal(1)
	return m[0].get_string(1).to_int() if m.size() == 1 else 0


func test_time_limits_follow_measurements() -> void:
	var c6 := _limit("tools/ci/ci_pipeline.py", "\"C6\": (\\d+),")
	var w1 := _limit("tools/ci/ci_pipeline.py", "\"W1\": (\\d+),")
	var pr := _limit("tools/ci/ci_pipeline.py", "\"PR\": (\\d+)\\}")
	var inner := _limit("tools/ci/plug_rehearsal.py", "\"tests\": (\\d+),")
	var git := _limit("tools/ci/plug_rehearsal.py", "\"git\": (\\d+)\\}")
	assert_int(_limit("tools/ci/run_tests.sh", "(?m)^TIMEOUT=(\\d+)$")).is_equal(c6)
	assert_int(inner).is_equal(c6)
	# PR 단계 = 작업 트리 만들기 · git status · 정리(git 셋) + 가져오기 전 검사 + 가져오기 + 모듈 + 시험 이상(TEST_PLAN §4.1 PR 행)
	assert_int(pr).is_greater_equal(git * 3 + _limit("tools/ci/plug_rehearsal.py", "\"pre_import\": (\\d+),")
			+ _limit("tools/ci/plug_rehearsal.py", "\"import\": (\\d+),") + _limit("tools/ci/plug_rehearsal.py", "\"modules\": (\\d+),") + inner)
	# 게이트 run hvvs(D-162) · zybq(D-182) 실측 × 5(TEST_PLAN §4.1 표) — 이보다 작게 잡지 않는다(Queen Q-S8-1)
	assert_int(w1).is_greater_equal(6810)
	assert_int(inner).is_greater_equal(20106)
	assert_int(_limit("tests/ui/test_puzzle_layout_windowed.gd", "func test_no_clipping_or_overlap_matrix\\(timeout := (\\d+)\\)")).is_greater_equal(4132 * 1000)
	assert_int(_limit("tests/scenario/test_w2_w4_playthrough.gd", "func test_w2_w4_full_autoplay\\(timeout: int = (\\d+)\\)")).is_greater_equal(2782 * 1000)
	var kill := _limit("tests/integration/save/test_kill_mid_session.gd", "func test_kill_mid_session_recovers\\(timeout: int = (\\d+)\\)")
	var harness := _limit("tests/integration/save/test_kill_mid_session.gd", "SubprocessRunner\\.run\\(argv, (\\d+)\\)")
	assert_int(harness).is_greater_equal(699)          # 하네스 하위 프로세스 한도가 먼저 걸린다 — 함수 한도만 올리면 규칙이 지켜지지 않는다
	assert_int(kill).is_greater(harness * 1000)


# ================================================================================================ 이름표만 먼저(D-206)
const PLAN_DOCS: PackedStringArray = ["docs/coding-system/CODING_ENGINE.md", "docs/game-design/UI_UX_SPEC.md", "docs/module-system/MODULE_SYSTEM.md", "docs/quality/TEST_PLAN.md"]


func _tags(repo: String, phase: String = "0") -> Dictionary:
	return SubprocessRunner.run(PackedStringArray(["python3", "-I", SubprocessRunner.repo_root() + "/tools/ci/check_required_tests.py", "--tags", "--phase", phase, "--repo", repo]), 60)


## 0.5.1 게이트 2회차: 시험 2,476개가 모두 통과하고도 세 시간 뒤 "BUG-0152 이름표 셋" 하나로 떨어졌다. 같은 실수를 시작하기 전에 잡는다
func test_tags_are_checked_without_running_the_tests() -> void:
	var repo := _tmp.path_join("tags")
	for d: String in PLAN_DOCS:
		_write(repo, d, FileAccess.get_file_as_string(SubprocessRunner.repo_root() + "/" + d))
	var head := "extends GdUnitTestSuite\n\n\n"
	_write(repo, "tests/unit/test_x.gd", head + "## @test-id BUG-9001\nfunc test_a() -> void:\n\tpass\n")
	_write(repo, "docs/quality/defects/BUG-9001.md", "| 상태 | `수정됨` |\n")
	var ok := _tags(repo)
	assert_str(String(ok["output"])).contains("TEST_TAGS RESULT: PASS phase=0")
	assert_int(int(ok["exit"])).is_equal(0)
	_write(repo, "tests/unit/test_y.gd", head + "## @test-id BUG-9001\nfunc test_b() -> void:\n\tpass\n\n\n## @test-id BUG-9002\nvar x := 0\n")
	_write(repo, "docs/quality/defects/BUG-9003.md", "| 상태 | `검증됨` |\n")
	var bad := _tags(repo)
	assert_int(int(bad["exit"])).is_equal(1)
	for line: String in ["duplicate_ids: BUG-9001", "tests/unit/test_y.gd:9 tag BUG-9002 is not directly above func test_", "fixed_bugs_without_tag: BUG-9003", "TEST_TAGS RESULT: FAIL phase=0"]:
		assert_str(String(bad["output"])).contains(line)
	# 계획에 있는데 시험이 없는 ID도(Phase 8 요구 집합)
	assert_str(String(_tags(repo, "8")["output"])).contains("missing_in_source: ")
