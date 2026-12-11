extends GdUnitTestSuite
## G-1 · G-1′ 변경 범위 판정 `tools/ci/check_core_untouched.sh`(MODULE_SYSTEM §10.3 · §12.3 MT-171, P5-T).
## 임시 git 저장소(user:// — 격리 HOME, 시스템 설정 무시)에 견본 커밋을 만들고 도구를 하위 프로세스(외부 시간 제한 — SubprocessRunner)로 돈다.
## 견본: base = core/x.gd · docs/a.md · modules/adventure_island/manifest.json. 가지(모두 base에서): add_only(새 모듈만) · core_line(새 모듈 +
## core 한 줄) · mod_existing(기존 모듈만) · delete_mod(기존 모듈 삭제) · mod_plus_core(기존 모듈 + core 한 줄) · main에 add_only no-ff 병합 M.
## 실물: 도구 · git. 대역 없음.

const TOOL: String = "tools/ci/check_core_untouched.sh"
const TMP: String = "test_core_untouched"

var _repo: String = ""
var _env: Dictionary = {}


func before_test() -> void:
	_repo = SubprocessRunner.fresh_dir(TMP)
	var home: String = SubprocessRunner.fresh_dir(TMP + "_home")
	_env = {"HOME": home, "GIT_CONFIG_NOSYSTEM": "1", "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.invalid",
			"GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@example.invalid"}


func after_test() -> void:
	SubprocessRunner.remove_tree(_repo)
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path("user://" + TMP + "_home"))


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


## G-1(모듈 추가): 모듈만 추가 PASS / core 한 줄 FAIL / 기존 모듈 수정 FAIL / 빈 diff FAIL ·
## G-1′(`--modify` — 같은 함수, 새 ID 아님): 기존 모듈만 고침 PASS / 새 모듈 추가 FAIL / 모듈 삭제 FAIL / core 한 줄 FAIL ·
## (+ `--merge M` = M^1 M^2 — no-ff 콘텐츠 병합 그대로 PASS, 병합이 아닌 커밋 FAIL)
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
	_expect(_check(["--merge", base]), false, "add")
	# ---- --list(게이트 CU 단계): 선언된 병합마다 다시 판정 + since 뒤 새 모듈 폴더가 PASS인 add 병합에 모두 들어 있는가
	_put("merges.json", JSON.stringify({"since": base, "merges": [{"merge": merge, "mode": "add", "module": "robo_factory"}]}))
	var lst: Dictionary = SubprocessRunner.run(PackedStringArray(["/bin/bash", SubprocessRunner.repo_root().path_join(TOOL), "--repo", _repo,
			"--list", _repo.path_join("merges.json")]), 120, _env)
	assert_array(Array(SubprocessRunner.lines_with_prefix(String(lst["output"]), "CORE_UNTOUCHED_LIST RESULT:"))).override_failure_message(
			String(lst["output"])).is_equal(["CORE_UNTOUCHED_LIST RESULT: PASS merges=1 pass=1 fail=0 required=robo_factory uncovered=-"])
	assert_int(int(lst["exit"])).is_equal(0)
	_put("merges.json", JSON.stringify({"since": base, "merges": []}))
	lst = SubprocessRunner.run(PackedStringArray(["/bin/bash", SubprocessRunner.repo_root().path_join(TOOL), "--repo", _repo,
			"--list", _repo.path_join("merges.json")]), 120, _env)
	assert_array(Array(SubprocessRunner.lines_with_prefix(String(lst["output"]), "CORE_UNTOUCHED_LIST RESULT:"))).override_failure_message(
			String(lst["output"])).is_equal(["CORE_UNTOUCHED_LIST RESULT: FAIL merges=0 pass=0 fail=0 required=robo_factory uncovered=robo_factory"])
	assert_int(int(lst["exit"])).is_equal(1)
	# 사용법 오류 = 종료 2(표식 없음은 허용하지 않으므로 여기서는 종료 코드만)
	var usage: Dictionary = SubprocessRunner.run(PackedStringArray(["/bin/bash", SubprocessRunner.repo_root().path_join(TOOL), "--repo", _repo,
			"only_one_arg"]), 30, _env)
	assert_int(int(usage["exit"])).is_equal(2)
