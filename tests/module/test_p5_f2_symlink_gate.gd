extends GdUnitTestSuite
## (Core PATCH 0.2.2 — P5-F2, 계획 ID 없음 · R-α RA-08 이전 Phase 결함) 모듈 검증기 G0 인벤토리 = **심볼릭 링크(파일·폴더) = 오류**
## (`SECURITY_FORBIDDEN_FILE_TYPE` · `details.what = symlink` — MODULE_SYSTEM 2.1절·3.4.2절). 전에는 CI C0b(`pre_import_check.py` `SYMLINK`)만 막고
## 런타임 관문(부팅·FULL)은 링크 폴더 아래 파일을 `FILE_UNEXPECTED` **경고**로만 냈다(R-α 실측) — 외부 모듈(v1 이후)에는 C0b가 없다.
## 견본: 저장소에 링크 파일을 커밋하지 않는다 — 시험이 실행 중에 user:// 임시 폴더에 견본 모듈(`manifest_cases/sky_garden_min`)을 베끼고
## 링크(폴더 하나 · 파일 하나)를 만든 뒤 지운다. 비교 = 링크 없는 같은 사본의 결과(그 밖 문제는 같아야 한다 — 링크만의 차이).
## **실물**: ModuleValidator(제품 Core 데이터 — module_test_kit) · 출처 = 제품 RawDirModuleSource(CLI `--source raw` — ResModuleSource 원시 나열·
## list_links 그대로, 자산 존재만 파일 존재). Mock 없음.

const Kit := preload("res://tests/module/module_test_kit.gd")
const FX_MODULE: String = "res://tests/fixtures/modules/manifest_cases/sky_garden_min"
const ROOT: String = "user://boko_p5_f2_links"
const MID: String = "sky_garden_min"
const OUTSIDE: String = "user://boko_p5_f2_links_outside"


func before_test() -> void:
	_wipe()
	_copy_tree(FX_MODULE, ROOT.path_join(MID))
	DirAccess.make_dir_recursive_absolute(OUTSIDE)
	var f: FileAccess = FileAccess.open(OUTSIDE.path_join("payload.json"), FileAccess.WRITE)
	f.store_string("{}")
	f.close()


func after_test() -> void:
	_wipe()


func _wipe() -> void:
	for d: String in [ROOT, OUTSIDE]:
		_remove_tree(d)


## 링크는 따라가지 않고 지운다(링크 = 파일처럼 remove)
func _remove_tree(dir: String) -> void:
	var da: DirAccess = DirAccess.open(dir)
	if da == null:
		return
	da.include_hidden = true
	for f: String in da.get_files():
		da.remove(f)
	for d: String in da.get_directories():
		if da.is_link(d):
			da.remove(d)
		else:
			_remove_tree(dir.path_join(d))
	DirAccess.remove_absolute(dir)


func _copy_tree(from: String, to: String) -> void:
	DirAccess.make_dir_recursive_absolute(to)
	var da: DirAccess = DirAccess.open(from)
	for f: String in da.get_files():
		DirAccess.copy_absolute(from.path_join(f), to.path_join(f))
	for d: String in da.get_directories():
		_copy_tree(from.path_join(d), to.path_join(d))


func _validate(full: bool) -> ModuleRecord:
	var src := RawDirModuleSource.new(ROOT, &"builtin", &"builtin")
	var o: ValidationOptions = Kit.opts(full)
	o.solve = false
	return Kit.validator(null, false).validate_module(ROOT.path_join(MID), src, o)


func _link_issues(rec: ModuleRecord) -> Dictionary:
	var out: Dictionary = {}
	for i: ModuleIssue in rec.issues:
		if String(i.code) == "SECURITY_FORBIDDEN_FILE_TYPE" and String(i.details.get("what", "")) == "symlink":
			out[i.file] = i.is_error()
	return out


## 링크 폴더(assets/linked → 모듈 밖 폴더) · 링크 파일(locales/alias.json → ko.json) = 그 경로에 오류 하나씩 · 격리 ·
## 링크 아래 파일은 경고(FILE_UNEXPECTED)로도 나오지 않는다 · 링크 없는 같은 사본과 다른 문제는 이것뿐 · 부팅(BOOT)·FULL 둘 다
func test_symlinks_inside_a_module_are_errors() -> void:
	var base_boot: ModuleRecord = _validate(false)
	var base_full: ModuleRecord = _validate(true)
	assert_dict(_link_issues(base_full)).is_empty()
	var mdir: String = ProjectSettings.globalize_path(ROOT.path_join(MID))
	var da: DirAccess = DirAccess.open(ROOT.path_join(MID))
	assert_int(da.create_link(ProjectSettings.globalize_path(OUTSIDE), mdir.path_join("assets/linked"))).override_failure_message(
			"could not make a directory link").is_equal(OK)
	assert_int(da.create_link(mdir.path_join("locales/ko.json"), mdir.path_join("locales/alias.json"))).is_equal(OK)
	assert_bool(da.is_link("assets/linked")).is_true()
	var src := RawDirModuleSource.new(ROOT, &"builtin", &"builtin")
	assert_array(Array(src.list_links(ROOT.path_join(MID)))).is_equal([ROOT.path_join(MID).path_join("assets/linked"),
			ROOT.path_join(MID).path_join("locales/alias.json")])
	for pair: Array in [[false, base_boot], [true, base_full]]:
		var rec: ModuleRecord = _validate(bool(pair[0]))
		var tag: String = "FULL" if bool(pair[0]) else "BOOT"
		assert_dict(_link_issues(rec)).override_failure_message("%s %s" % [tag, Kit.listing(rec)]).is_equal(
				{"assets/linked": true, "locales/alias.json": true})
		assert_int(rec.state).override_failure_message("%s state %d" % [tag, rec.state]).is_equal(ModuleRecord.State.QUARANTINED)
		var extra: Array = []
		var before: PackedStringArray = Kit.listing(pair[1] as ModuleRecord)
		for line: String in Kit.listing(rec):
			if not before.has(line):
				extra.append(line)
		extra.sort()
		assert_array(extra).override_failure_message("%s other new issues: %s" % [tag, extra]).is_equal([
				"SECURITY_FORBIDDEN_FILE_TYPE assets/linked $", "SECURITY_FORBIDDEN_FILE_TYPE locales/alias.json $"])
		for i: ModuleIssue in rec.issues:
			assert_bool(i.file.begins_with("assets/linked/")).override_failure_message(
					"%s a file behind the link was still listed: %s %s" % [tag, i.code, i.file]).is_false()


## 출처 단위: 링크가 없으면 빈 목록 · 루트 밖 경로는 보지 않는다
func test_list_links_is_empty_without_links_and_outside_the_root() -> void:
	var src := RawDirModuleSource.new(ROOT, &"builtin", &"builtin")
	assert_array(Array(src.list_links(ROOT.path_join(MID)))).is_empty()
	assert_array(Array(src.list_links(OUTSIDE))).is_empty()
