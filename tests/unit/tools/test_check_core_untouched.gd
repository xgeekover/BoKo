extends GdUnitTestSuite
## G-1 · G-1′ 변경 범위 판정 `tools/ci/check_core_untouched.sh`(MODULE_SYSTEM §10.3 · §12.3 MT-171, P5-T · P5-I2 RA-04).
## 임시 git 저장소(user:// — 격리 HOME, 시스템 설정 무시)에 견본 커밋을 만들고 도구를 하위 프로세스(외부 시간 제한 — SubprocessRunner)로 돈다.
## 견본: base = core/x.gd · docs/a.md · modules/adventure_island/manifest.json. 가지(모두 base에서): add_only(새 모듈만) · core_line(새 모듈 +
## core 한 줄) · mod_existing(기존 모듈만) · delete_mod(기존 모듈 삭제) · mod_plus_core(기존 모듈 + core 한 줄) · main에 add_only no-ff 병합 M.
## (P5-I2 RA-04) M 위에서: evil merge 셋(병합 커밋 안 core 편집 · 병합 커밋이 manifest 지움 · G-1′ 병합 커밋 안 docs 편집)과 그 짝(깨끗한 병합) ·
## first-parent 줄 — 선언된 G-1′ 병합 · 작업자 가지의 동기화 병합(main을 받음) / 같은 모듈 고침을 일반 커밋으로 · 동기화 병합이 modules/를
## 따로 고침 · 선언 안 된 커밋을 실어 온 동기화 병합(R-α `g1_evil_merge_demo.sh` 꼴 — 실행 중에 만드는 버리는 저장소).
## 목록 파일은 저장소 밖(_lists)에 둔다 — 저장소 안이면 뒤 커밋의 `git add -A`에 실린다.
## 실물: 도구 · git. 대역 없음.

const TOOL: String = "tools/ci/check_core_untouched.sh"
const TMP: String = "test_core_untouched"

var _repo: String = ""
var _lists: String = ""
var _env: Dictionary = {}


func before_test() -> void:
	# SubprocessRunner.remove_tree는 숨김(.git)을 지우지 못한다 — 같은 격리 HOME에서 다시 돌 때 옛 가지가 남지 않게 먼저 통째로 지운다
	_rm_rf(ProjectSettings.globalize_path("user://" + TMP))
	_repo = SubprocessRunner.fresh_dir(TMP)
	_lists = SubprocessRunner.fresh_dir(TMP + "_lists")
	var home: String = SubprocessRunner.fresh_dir(TMP + "_home")
	_env = {"HOME": home, "GIT_CONFIG_NOSYSTEM": "1", "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.invalid",
			"GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@example.invalid"}


func after_test() -> void:
	_rm_rf(_repo)
	SubprocessRunner.remove_tree(_lists)
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path("user://" + TMP + "_home"))


func _rm_rf(abs_dir: String) -> void:
	if abs_dir.is_empty() or not abs_dir.contains(TMP):
		return
	SubprocessRunner.run(PackedStringArray(["/bin/rm", "-rf", abs_dir]), 60)


func _git(args: Array) -> String:
	var argv := PackedStringArray(["git", "-C", _repo])
	for a: Variant in args:
		argv.append(String(a))
	var r: Dictionary = SubprocessRunner.run(argv, 60, _env)
	assert_int(int(r["exit"])).override_failure_message("git %s\n%s" % [str(args), r["output"]]).is_equal(0)
	return String(r["output"]).strip_edges()


func _put(rel: String, text: String) -> void:
	var p: String = _repo.path_join(rel)
	DirAccess.make_dir_recursive_absolute(p.get_base_dir())
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _commit(msg: String) -> String:
	_git(["add", "-A"])
	_git(["commit", "-q", "-m", msg])
	return _git(["rev-parse", "HEAD"])


func _branch(name: String, from: String) -> void:
	_git(["checkout", "-q", "-b", name, from])


## 도구 실행 → {exit, out, mark}(표식 줄은 정확히 하나여야 한다)
func _check(args: Array) -> Dictionary:
	var argv := PackedStringArray(["/bin/bash", SubprocessRunner.repo_root().path_join(TOOL), "--repo", _repo])
	for a: Variant in args:
		argv.append(String(a))
	var r: Dictionary = SubprocessRunner.run(argv, 60, _env)
	var out: String = r["output"]
	var marks: PackedStringArray = SubprocessRunner.lines_with_prefix(out, "CORE_UNTOUCHED RESULT:")
	assert_array(Array(marks)).override_failure_message(out).has_size(1)
	return {"exit": int(r["exit"]), "out": out, "mark": marks[0] if not marks.is_empty() else ""}


func _expect(res: Dictionary, pass_: bool, mode: String) -> void:
	var want: String = "CORE_UNTOUCHED RESULT: %s mode=%s " % ["PASS" if pass_ else "FAIL", mode]
	assert_str(String(res["mark"])).override_failure_message(String(res["out"])).starts_with(want)
	assert_int(int(res["exit"])).override_failure_message(String(res["out"])).is_equal(0 if pass_ else 1)
	if not pass_:
		assert_array(Array(SubprocessRunner.lines_with_prefix(String(res["out"]), "CORE_UNTOUCHED_VIOLATION "))).is_not_empty()


## 목록 모드(지금 체크아웃 = HEAD) → {exit, out, summary}(요약 줄은 정확히 하나)
func _list(name: String, since: String, merges: Array) -> Dictionary:
	var path: String = _lists.path_join(name + ".json")
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify({"since": since, "merges": merges}))
	f.close()
	var r: Dictionary = SubprocessRunner.run(PackedStringArray(["/bin/bash", SubprocessRunner.repo_root().path_join(TOOL), "--repo", _repo,
			"--list", path]), 120, _env)
	var out: String = r["output"]
	var summ: PackedStringArray = SubprocessRunner.lines_with_prefix(out, "CORE_UNTOUCHED_LIST RESULT:")
	assert_array(Array(summ)).override_failure_message(out).has_size(1)
	return {"exit": int(r["exit"]), "out": out, "summary": summ[0] if not summ.is_empty() else ""}


func _expect_list(res: Dictionary, summary: String) -> void:
	assert_str(String(res["summary"])).override_failure_message(String(res["out"])).is_equal(summary)
	assert_int(int(res["exit"])).override_failure_message(String(res["out"])).is_equal(0 if summary.contains(" RESULT: PASS ") else 1)


## G-1(모듈 추가): 모듈만 추가 PASS / core 한 줄 FAIL / 기존 모듈 수정 FAIL / 빈 diff FAIL ·
## G-1′(`--modify` — 같은 함수, 새 ID 아님): 기존 모듈만 고침 PASS / 새 모듈 추가 FAIL / 모듈 삭제 FAIL / core 한 줄 FAIL ·
## (+ `--merge M` = M^1 M^2 — no-ff 콘텐츠 병합 그대로 PASS, 병합이 아닌 커밋 FAIL)
## (+ P5-I2 RA-04 — 같은 함수, 새 ID 아님: `--merge`가 두 점 M^1..M도 봄 — 깨끗한 병합 PASS / 병합 커밋 안 core 편집 FAIL / 병합 커밋이
##  manifest 지움 FAIL / G-1′ 병합 커밋 안 docs 편집 FAIL · `--list` first-parent — 선언된 병합·동기화 병합 PASS / 일반 커밋 FAIL /
##  동기화 병합이 modules/를 따로 고침 FAIL / 선언 안 된 커밋을 실어 온 동기화 병합 FAIL)
## @test-id MT-171
func test_core_untouched_add_and_modify_modes() -> void:
	_git(["init", "-q", "-b", "main", "."])
	_put("core/x.gd", "extends RefCounted\n")
	_put("docs/a.md", "# a\n")
	_put("modules/adventure_island/manifest.json", "{\"module_id\": \"adventure_island\"}\n")
	var base: String = _commit("base")
	_branch("add_only", base)
	_put("modules/robo_factory/manifest.json", "{\"module_id\": \"robo_factory\"}\n")
	_put("modules/robo_factory/stages/s01.json", "{}\n")
	var add_only: String = _commit("add only")
	_branch("core_line", base)
	_put("modules/robo_factory/manifest.json", "{\"module_id\": \"robo_factory\"}\n")
	_put("core/x.gd", "extends RefCounted\n# one line\n")
	var core_line: String = _commit("module + core line")
	_branch("mod_existing", base)
	_put("modules/adventure_island/manifest.json", "{\"module_id\": \"adventure_island\", \"x\": 1}\n")
	var mod_existing: String = _commit("modify existing module")
	_branch("delete_mod", base)
	_git(["rm", "-q", "-r", "modules/adventure_island"])
	_put("docs/a.md", "# a\n")
	var delete_mod: String = _commit("delete module")
	_branch("mod_plus_core", base)
	_put("modules/adventure_island/manifest.json", "{\"module_id\": \"adventure_island\", \"x\": 2}\n")
	_put("core/x.gd", "extends RefCounted\n# one line\n")
	var mod_plus_core: String = _commit("modify existing module + core line")
	_git(["checkout", "-q", "main"])
	_git(["merge", "-q", "--no-ff", "-m", "merge content add_only", "add_only"])
	var merge: String = _git(["rev-parse", "HEAD"])
	# ---- G-1 (mode=add)
	var r: Dictionary = _check([base, add_only])
	_expect(r, true, "add")
	assert_str(String(r["mark"])).is_equal("CORE_UNTOUCHED RESULT: PASS mode=add changed=2 violations=0 modules_added=robo_factory")
	r = _check([base, core_line])
	_expect(r, false, "add")
	assert_str(String(r["out"])).contains("CORE_UNTOUCHED_VIOLATION core/x.gd outside_module_folder")
	_expect(_check([base, mod_existing]), false, "add")
	r = _check([base, base])
	_expect(r, false, "add")
	assert_str(String(r["mark"])).contains("changed=0")
	# ---- G-1′ (--modify)
	r = _check(["--modify", base, mod_existing])
	_expect(r, true, "modify")
	assert_str(String(r["mark"])).is_equal("CORE_UNTOUCHED RESULT: PASS mode=modify changed=1 violations=0 modules_modified=adventure_island")
	_expect(_check(["--modify", base, add_only]), false, "modify")
	r = _check(["--modify", base, delete_mod])
	_expect(r, false, "modify")
	assert_str(String(r["out"])).contains("module_deleted_or_manifest_removed")
	_expect(_check(["--modify", base, mod_plus_core]), false, "modify")
	_expect(_check(["--modify", base, base]), false, "modify")
	# ---- --merge M = M^1 M^2(no-ff 콘텐츠 병합) · 병합이 아닌 커밋
	r = _check(["--merge", merge])
	_expect(r, true, "add")
	assert_str(String(r["mark"])).contains("modules_added=robo_factory")
	assert_str(String(r["out"])).contains("CORE_UNTOUCHED_RANGES three_dot=2 two_dot=2 two_dot_only=0")
	_expect(_check(["--merge", base]), false, "add")
	# ---- --list(게이트 CU 단계): 선언된 병합마다 다시 판정 + since 뒤 새 모듈 폴더가 PASS인 add 병합에 모두 들어 있는가
	var decl_m: Dictionary = {"merge": merge, "mode": "add", "module": "robo_factory"}
	_expect_list(_list("one", base, [decl_m]),
			"CORE_UNTOUCHED_LIST RESULT: PASS merges=1 pass=1 fail=0 required=robo_factory uncovered=- undeclared=-")
	# 목록이 비면 FAIL — 그 병합 M도 선언 안 된 modules/ 변경으로 잡힌다(RA-04)
	_expect_list(_list("empty", base, []),
			"CORE_UNTOUCHED_LIST RESULT: FAIL merges=0 pass=0 fail=0 required=robo_factory uncovered=robo_factory undeclared=" + merge.substr(0, 12))
	# 사용법 오류 = 종료 2(표식 없음은 허용하지 않으므로 여기서는 종료 코드만)
	var usage: Dictionary = SubprocessRunner.run(PackedStringArray(["/bin/bash", SubprocessRunner.repo_root().path_join(TOOL), "--repo", _repo,
			"only_one_arg"]), 30, _env)
	assert_int(int(usage["exit"])).is_equal(2)
	_evil_merges(merge)
	_first_parent(base, merge, decl_m)


## RA-04 ① `--merge`의 두 점(M^1..M): 병합 커밋 자체가 바꾼 파일. 세 점만 보는 <base> <head> 판정은 같은 병합을 PASS로 낸다(틈의 재현).
func _evil_merges(merge: String) -> void:
	_branch("w3", merge)
	_put("modules/mystery_forest/manifest.json", "{\"module_id\": \"mystery_forest\"}\n")
	_commit("add mystery_forest")
	# (a) 콘텐츠 병합을 --no-commit으로 받아 core 한 줄을 고쳐 커밋
	_branch("main_evil", merge)
	_git(["merge", "-q", "--no-ff", "--no-commit", "w3"])
	_put("core/x.gd", "extends RefCounted\n# edited inside the merge commit\n")
	var evil: String = _commit("merge w3 with a core edit")
	var r: Dictionary = _check([_git(["rev-parse", evil + "^1"]), _git(["rev-parse", evil + "^2"])])
	_expect(r, true, "add")
	r = _check(["--merge", evil])
	_expect(r, false, "add")
	assert_str(String(r["out"])).contains("CORE_UNTOUCHED_RANGES three_dot=1 two_dot=2 two_dot_only=1")
	assert_str(String(r["out"])).contains("CORE_UNTOUCHED_VIOLATION core/x.gd outside_module_folder(merge_commit_only)")
	assert_str(String(r["mark"])).is_equal("CORE_UNTOUCHED RESULT: FAIL mode=add changed=2 violations=1 modules_added=mystery_forest")
	# (a 짝) 같은 가지를 깨끗하게 병합 = PASS
	_branch("main_clean", merge)
	_git(["merge", "-q", "--no-ff", "-m", "merge w3", "w3"])
	r = _check(["--merge", _git(["rev-parse", "HEAD"])])
	_expect(r, true, "add")
	assert_str(String(r["out"])).contains("two_dot_only=0")
	# (b) 병합 커밋이 새 모듈의 manifest를 지움(M^2에는 있고 M에는 없음)
	_branch("main_drop", merge)
	_git(["merge", "-q", "--no-ff", "--no-commit", "w3"])
	_git(["rm", "-q", "-f", "modules/mystery_forest/manifest.json"])
	_put("modules/mystery_forest/stages/s01.json", "{}\n")
	r = _check(["--merge", _commit("merge w3 but drop its manifest")])
	_expect(r, false, "add")
	assert_str(String(r["out"])).contains("CORE_UNTOUCHED_VIOLATION modules/mystery_forest/ new_module_without_manifest")
	# (c) G-1′(modify) 병합 커밋 안 docs 편집 / 짝 = 깨끗한 G-1′ 병합
	_branch("fix_evil", merge)
	_put("modules/adventure_island/manifest.json", "{\"module_id\": \"adventure_island\", \"fix\": 1}\n")
	_commit("fix adventure_island")
	_branch("main_fix_evil", merge)
	_git(["merge", "-q", "--no-ff", "--no-commit", "fix_evil"])
	_put("docs/a.md", "# a\nedited inside the merge commit\n")
	r = _check(["--modify", "--merge", _commit("merge fix with a docs edit")])
	_expect(r, false, "modify")
	assert_str(String(r["out"])).contains("CORE_UNTOUCHED_VIOLATION docs/a.md outside_module_folder(merge_commit_only)")
	_branch("main_fix_clean", merge)
	_git(["merge", "-q", "--no-ff", "-m", "merge fix", "fix_evil"])
	_expect(_check(["--modify", "--merge", _git(["rev-parse", "HEAD"])]), true, "modify")


## RA-04 ② `--list` first-parent: since 뒤 HEAD의 first-parent 커밋 중 modules/를 바꾼 것 = 선언된 병합뿐(동기화 병합은 실어 온 쪽이 깨끗할 때만)
func _first_parent(base: String, merge: String, decl_m: Dictionary) -> void:
	_git(["checkout", "-q", "main"])
	_branch("fix_ai", merge)
	_put("modules/adventure_island/manifest.json", "{\"module_id\": \"adventure_island\", \"x\": 3}\n")
	_commit("fix adventure_island data")
	_git(["checkout", "-q", "main"])
	_git(["merge", "-q", "--no-ff", "-m", "merge G-1' fix_ai", "fix_ai"])
	var mf: String = _git(["rev-parse", "HEAD"])
	_put("docs/b.md", "# b\n")
	var docs: String = _commit("docs only on main")
	var decl: Array = [decl_m, {"merge": mf, "mode": "modify", "module": "adventure_island", "reason": "fix"}]
	var ok_line: String = "CORE_UNTOUCHED_LIST RESULT: PASS merges=2 pass=2 fail=0 required=robo_factory uncovered=- undeclared=-"
	# 짝 PASS: main(선언된 add · modify 병합 + docs 커밋)
	var res: Dictionary = _list("main", base, decl)
	_expect_list(res, ok_line)
	assert_str(String(res["out"])).contains("touching_modules=2 declared=2 carried=0 undeclared=0")
	# 짝 FAIL: 같은 modify 병합을 선언하지 않음
	res = _list("main_undecl", base, [decl_m])
	_expect_list(res, "CORE_UNTOUCHED_LIST RESULT: FAIL merges=1 pass=1 fail=0 required=robo_factory uncovered=- undeclared=" + mf.substr(0, 12))
	assert_str(String(res["out"])).contains("undeclared_modules_change(merge_brings_undeclared_change ")
	# 짝 PASS: 작업자 가지가 main을 받아 옴(동기화 병합 — modules/ 나무 = main 쪽, main 줄은 깨끗)
	_branch("wk", merge)
	_put("tests/t.gd", "extends RefCounted\n")
	_commit("worker test")
	_git(["merge", "-q", "--no-ff", "-m", "sync main into wk", "main"])
	res = _list("wk", base, decl)
	_expect_list(res, ok_line)
	assert_str(String(res["out"])).contains("carried=1 undeclared=0")
	# FAIL: 같은 모듈 고침을 main 위 일반 커밋으로(G-1′ 없이)
	_branch("main_direct", docs)
	_put("modules/adventure_island/manifest.json", "{\"module_id\": \"adventure_island\", \"x\": 4}\n")
	var direct: String = _commit("direct module edit")
	res = _list("direct", base, decl)
	_expect_list(res, ok_line.replace("PASS merges", "FAIL merges").replace("undeclared=-", "undeclared=" + direct.substr(0, 12)))
	assert_str(String(res["out"])).contains("CORE_UNTOUCHED_VIOLATION %s undeclared_modules_change(direct_commit paths=1 " % direct.substr(0, 12))
	# FAIL: 동기화 병합이 modules/를 따로 고침(병합 커밋 안 편집)
	_branch("wk_evil", merge)
	_put("tests/u.gd", "extends RefCounted\n")
	_commit("worker test 2")
	_git(["merge", "-q", "--no-ff", "--no-commit", docs])
	_put("modules/robo_factory/stages/s01.json", "{\"edited\": true}\n")
	var sync_evil: String = _commit("sync main with a module edit")
	res = _list("wk_evil", base, decl)
	_expect_list(res, ok_line.replace("PASS merges", "FAIL merges").replace("undeclared=-", "undeclared=" + sync_evil.substr(0, 12)))
	assert_str(String(res["out"])).contains("undeclared_modules_change(merge_edits_modules ")
	# FAIL: 동기화 병합이 선언 안 된 일반 커밋(main_direct)을 실어 옴 — 실어 온 쪽 줄도 같은 규칙
	_branch("wk_carry", merge)
	_put("tests/v.gd", "extends RefCounted\n")
	_commit("worker test 3")
	_git(["merge", "-q", "--no-ff", "-m", "sync main_direct", "main_direct"])
	var sync_carry: String = _git(["rev-parse", "HEAD"])
	res = _list("wk_carry", base, decl)
	_expect_list(res, ok_line.replace("PASS merges", "FAIL merges").replace("undeclared=-", "undeclared=" + sync_carry.substr(0, 12)))
	assert_str(String(res["out"])).contains("undeclared_modules_change(merge_brings_undeclared_change ")
