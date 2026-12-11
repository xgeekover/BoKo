extends GdUnitTestSuite
## 모듈 검증 CLI — P5 몫(MODULE_SYSTEM §12.3 M군 MT-163 · MT-164, P5-T). 하위 프로세스(외부 시간 제한 tools/ci/to — SubprocessRunner)로
## 실제 CLI `tools/module_validator/validate_modules.gd`를 돈다. MT-160~162는 test_module_cli.gd(P4-M 앞당김).
## 실물: CLI · ModuleService · ModuleValidator · Core 데이터 · GodotModuleProbe · HeadlessRunner(FULL 기준 해답). 대역 없음.
## 견본: 예제 원본 `docs/module-system/examples/`(docs는 .gdignore — 가져오지 않은 트리라 `--source raw`) · 잘못된 예 3개는 README §2대로
## `sky_garden` 위에 그 파일만 덮어쓴 사본(user:// 임시 폴더) · 사본 `tests/fixtures/modules/rehearsal/sky_garden`(MS §10.3 · §12.2).
## (Queen Q-T1 — P5-T) 예제는 제작자가 베끼는 본보기라 글자 수 규칙을 지킨다: 예제 문장(world.description ko·en)·NPC 줄 키(`npc_poppy.board_line`)를
## 고쳤고(G-3 리허설 UX-A07), MT-163이 예제 문장 점검(`check_module_texts.py` — UI_UX_SPEC §1.3 범주)도 PASS인지 본다.

const CLI: String = "res://tools/module_validator/validate_modules.gd"
const EXAMPLES: String = "res://docs/module-system/examples"
const REHEARSAL_COPY: String = "res://tests/fixtures/modules/rehearsal/sky_garden"
const TMP: String = "test_module_cli_p5"
const TIMEOUT_S: int = 180
## MODULE_SYSTEM §13.3 표의 기대 코드(README §2 — B 단계 코드). invalid/02의 STAGE_SOLUTION_FAILED는 §13.3 "미실측"(엔진에서는 모르는
## 메커닉이 든 스테이지라 기준 해답을 돌리지 않는다 — 이 시험이 그 실측: 기대 목록에 넣지 않는다, 메모 PHASE5_NOTES_T).
const INVALID_EXPECT: Dictionary = {
	"01_manifest_lexical": ["JSON_TRAILING_COMMA", "JSON_DUPLICATE_KEY", "MANIFEST_MISSING_FIELD", "VERSION_BAD_SEMVER"],
	"02_stage_rules": ["STAGE_UNKNOWN_MECHANIC", "STAGE_CELL_OUT_OF_BOARD", "STAGE_NOT_INTEGER", "STAGE_PALETTE_INVALID",
			"STAGE_HINTS_INVALID", "STAGE_NO_THREE_STAR_SOLUTION"],
	"03_locale_and_hooks": ["WORLD_ID_MISMATCH", "REF_UNKNOWN_SCRIPT_ID", "LOC_FOREIGN_KEY", "LOC_MISSING_KEY", "LOC_KEY_SET_MISMATCH",
			"LOC_BAD_PLACEHOLDER", "LOC_URL_IN_TEXT"],
}
## builtin 기준 경고(§13.3 "LOC_URL_IN_TEXT는 builtin 기준 경고")
const WARNING_CODES: Array[String] = ["LOC_URL_IN_TEXT"]


func _cli(args: PackedStringArray) -> Dictionary:
	var argv := PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", SubprocessRunner.repo_root(), "--script", CLI, "--"])
	argv.append_array(args)
	return SubprocessRunner.run(argv, TIMEOUT_S)


static func _last_line(out: String) -> String:
	var lines: PackedStringArray = out.strip_edges().split("\n")
	return lines[lines.size() - 1].strip_edges() if not lines.is_empty() else ""


## 사람용 출력의 문제 줄(`  E  CODE …` / `  W  CODE …`) → {code: severity}
static func _issue_codes(out: String) -> Dictionary:
	var d: Dictionary = {}
	for l: String in out.split("\n"):
		var t: String = l.strip_edges()
		if t.begins_with("E  ") or t.begins_with("W  "):
			var parts: PackedStringArray = t.split(" ", false)
			if parts.size() >= 2:
				d[parts[1]] = parts[0]
	return d


## 폴더 아래 모든 파일의 상대 경로(정렬)
static func _files(root: String, rel: String = "") -> PackedStringArray:
	var out := PackedStringArray()
	var dir: String = root.path_join(rel) if not rel.is_empty() else root
	for f: String in DirAccess.get_files_at(dir):
		out.append(rel.path_join(f) if not rel.is_empty() else f)
	for d: String in DirAccess.get_directories_at(dir):
		out.append_array(_files(root, rel.path_join(d) if not rel.is_empty() else d))
	out.sort()
	return out


## `--source raw --trust builtin --module res://docs/module-system/examples/<예제>`(E-4) + 사본 동일성(E-5):
## sky_garden PASS(FULL — 기준 해답 엔진 실행, 경고 = REF_UNLOCK_TARGET_MISSING 하나: 단독 검사라 adventure_island가 없다 — §13.3) ·
## invalid/* = sky_garden에 그 파일을 덮어쓴 모듈이 §13.3 표의 코드로 실패 · rehearsal/sky_garden = 예제(예제 쪽 파일 목록 기준 바이트 동일,
## 사본 쪽에 더 있어도 되는 것은 Godot가 만든 `*.import`뿐)
## @test-id MT-163
func test_examples_validate_and_rehearsal_copy_is_identical() -> void:
	# ① 정상 예제
	var ok: Dictionary = _cli(PackedStringArray(["--source", "raw", "--trust", "builtin", "--module", EXAMPLES + "/sky_garden"]))
	var out: String = ok["output"]
	assert_int(int(ok["exit"])).override_failure_message(out.right(3000)).is_equal(0)
	assert_str(_last_line(out)).starts_with("MODULE_VALIDATOR RESULT: PASS modules=1 loaded=1 quarantined=0 disabled=0 errors=0 warnings=1")
	assert_str(_last_line(out)).contains("stages_solved=2")
	assert_dict(_issue_codes(out)).is_equal({"REF_UNLOCK_TARGET_MISSING": "W"})
	# ①′ 예제 문장이 글자 수 규칙 안(Q-T1 — 5번째 월드로 넣어도 UX-A07이 깨지지 않게)
	var texts: Dictionary = SubprocessRunner.run(PackedStringArray(["python3", "-I",
			SubprocessRunner.repo_root().path_join("tools/development/content/check_module_texts.py"),
			ProjectSettings.globalize_path(EXAMPLES + "/sky_garden")]), 60)
	assert_str(String(texts["output"])).contains("MODULE_TEXTS RESULT: PASS keys=24 violations=0")
	# ② 잘못된 예 3개 — 덮어쓴 사본(가져오지 않은 user:// 폴더 — 같은 raw 출처)
	var root: String = SubprocessRunner.fresh_dir(TMP)
	for case_id: String in INVALID_EXPECT.keys():
		var mod: String = root.path_join(case_id).path_join("sky_garden")
		SubprocessRunner.copy_tree(EXAMPLES + "/sky_garden", mod)
		SubprocessRunner.copy_tree(EXAMPLES + "/invalid/" + case_id, mod)
		var r: Dictionary = _cli(PackedStringArray(["--source", "raw", "--trust", "builtin", "--module", mod]))
		var rout: String = r["output"]
		assert_int(int(r["exit"])).override_failure_message("%s\n%s" % [case_id, rout.right(3000)]).is_equal(1)
		assert_str(_last_line(rout)).starts_with("MODULE_VALIDATOR RESULT: FAIL modules=1")
		var got: Dictionary = _issue_codes(rout)
		var missing := PackedStringArray()
		for code: String in INVALID_EXPECT[case_id]:
			if not got.has(code):
				missing.append(code)
			elif String(got[code]) != ("W" if code in WARNING_CODES else "E"):
				missing.append("%s(severity %s)" % [code, got[code]])
		assert_array(Array(missing)).override_failure_message("%s: §13.3 codes missing %s — got %s" % [case_id, str(missing), str(got)]).is_empty()
		print("MT163 %s expected=%d got=%s" % [case_id, (INVALID_EXPECT[case_id] as Array).size(), ",".join(PackedStringArray(got.keys()))])
	SubprocessRunner.remove_tree(root)
	# ③ 사본 동일성(E-5)
	var ex_files: PackedStringArray = _files(EXAMPLES + "/sky_garden")
	var copy_files: PackedStringArray = _files(REHEARSAL_COPY)
	assert_int(ex_files.size()).is_greater(5)
	var diffs := PackedStringArray()
	for f: String in ex_files:
		if not f in copy_files:
			diffs.append("missing in copy: " + f)
		elif FileAccess.get_file_as_bytes(EXAMPLES.path_join("sky_garden").path_join(f)) != FileAccess.get_file_as_bytes(REHEARSAL_COPY.path_join(f)):
			diffs.append("bytes differ: " + f)
	for f: String in copy_files:
		if not f in ex_files and not f.ends_with(".import"):
			diffs.append("extra in copy (only *.import allowed): " + f)
	assert_array(Array(diffs)).override_failure_message("\n".join(diffs)).is_empty()


## `--list-codes` → §3.4 검증 코드 157(가장 이른 단계 B 121 · B* 12 · F 24 — §3.4 개수 요약) + 런타임 코드 5(R — 월드 진입·훅) = 162줄,
## 코드 이름 중복 0, 꼴 `CODE\t<E|W|I — E/W·W>E 꼴 포함>\t<B|B*|F|R>`, 끝 줄 표식 checks=157(= M6 기준 MODULE_CODE_COUNT — judge_ci.py)
## @test-id MT-164
func test_list_codes_counts_validation_and_runtime_codes() -> void:
	var r: Dictionary = _cli(PackedStringArray(["--list-codes"]))
	var out: String = r["output"]
	assert_int(int(r["exit"])).override_failure_message(out.right(2000)).is_equal(0)
	var seen: Dictionary = {}
	var by_stage: Dictionary = {}
	var bad := PackedStringArray()
	var re := RegEx.create_from_string("^([A-Z][A-Z0-9_]+)\\t([EWI](?:[/>][EWI])?)\\t(B\\*|B|F|R)$")
	for l: String in out.split("\n"):
		var t: String = l.strip_edges()
		if not t.contains("\t"):
			continue
		var m: RegExMatch = re.search(t)
		if m == null:
			bad.append("bad line: " + t)
			continue
		if seen.has(m.get_string(1)):
			bad.append("duplicate: " + m.get_string(1))
		seen[m.get_string(1)] = true
		by_stage[m.get_string(3)] = int(by_stage.get(m.get_string(3), 0)) + 1
	assert_array(Array(bad)).override_failure_message("\n".join(bad)).is_empty()
	assert_int(seen.size()).is_equal(162)
	assert_int(int(by_stage.get("R", 0))).override_failure_message(str(by_stage)).is_equal(5)
	assert_int(int(by_stage.get("B", 0)) + int(by_stage.get("B*", 0)) + int(by_stage.get("F", 0))).is_equal(157)
	# MODULE_SYSTEM §3.4 개수 요약(가장 이른 단계): B 121 · B* 12 · F 24
	assert_dict(by_stage).is_equal({"B": 121, "B*": 12, "F": 24, "R": 5})
	for code: String in ["REF_ENTRY_SCENE_FAILED", "HOOK_LOAD_FAILED", "HOOK_RUNTIME_ERROR", "HOOK_TIMEOUT", "HOOK_FACADE_REJECTED"]:
		assert_bool(seen.has(code)).override_failure_message("runtime code %s" % code).is_true()
	assert_str(_last_line(out)).starts_with("MODULE_VALIDATOR RESULT: PASS")
	assert_str(_last_line(out)).contains("checks=157")
