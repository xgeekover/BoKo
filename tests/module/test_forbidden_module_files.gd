extends GdUnitTestSuite
## (P8-N N1 — 계획 ID 없음, 회귀 시험) 모듈이 들고 오면 안 되는 파일 = 오류 → 격리(PRD REQ-MOD-910 Must · MODULE_SYSTEM 2.1절).
## 전에는 글꼴이 `FILE_UNEXPECTED` **경고**라 글꼴이 든 모듈이 그대로 적재됐다(R-γ 2차). MT-092는 다섯 종류만 본다 — 여기는 종류마다 하나씩.
## 아래 목록은 정본 2.1절 · PRD MOD-910 행을 보고 **손으로** 적었다(제품 상수 `ModuleValidator.FORBIDDEN_EXTS`를 읽지 않는다 — 읽으면
## 상수에서 지운 종류를 시험도 같이 잊는다).
## Mock: InMemoryModuleSource · FakeModuleProbe(module_case_runner). 실물: ModuleValidator · ModuleService · WorldRegistry · Core 데이터,
## 디스크 시험은 제품 RawDirModuleSource(원시 나열 — 가져오기 옆 파일 `.import` 포함)와 이 게임의 진짜 글꼴 파일.

const Runner := preload("res://tests/module/module_case_runner.gd")
const Table := preload("res://tests/fixtures/modules/manifest_cases/module_case_table.gd")
const Kit := preload("res://tests/module/module_test_kit.gd")

const FONTS: Array[String] = ["ttf", "otf", "woff", "woff2", "ttc", "otc", "pfb", "pfm", "fnt"]
const NATIVE: Array[String] = ["gdextension", "gdnlib", "dll", "so", "dylib", "cs"]
const SCRIPT_OR_PACK: Array[String] = ["gdc", "pck", "zip", "remap", "gdshader", "gdshaderinc", "shader"]
const PROGRAMS: Array[String] = ["exe", "bat", "cmd", "sh", "ps1", "py", "js"]
const FOLDERS: Array[String] = ["framework", "app"]   # 폴더로 오는 종류 — 안의 파일 이름은 멀쩡하다
## 글꼴이 놓일 만한 자리: 허용 폴더 안 · 그 아래 폴더 · 다른 허용 폴더 · 최상위 · 목록 밖 폴더
const FONT_PLACES: Array[String] = ["assets/title.%s", "assets/ui/fonts/title.%s", "scenes/title.%s", "title.%s", "fonts/title.%s"]

const FX_MODULE: String = "res://tests/fixtures/modules/manifest_cases/sky_garden_min"
const MID: String = "sky_garden_min"
const ROOT: String = "user://boko_p8n_forbidden_files"
const REAL_FONT: String = "res://assets/fonts/Jua-Regular.ttf"


func after_test() -> void:
	_remove_tree(ROOT)


static func _all_files() -> Array[String]:
	var out: Array[String] = []
	for group: Array in [FONTS, NATIVE, SCRIPT_OR_PACK, PROGRAMS]:
		for ext: String in group:
			out.append("assets/thing.%s" % ext)
	for ext: String in FOLDERS:
		out.append("assets/thing.%s/part" % ext)
	return out


static func _case(files: Array[String], external: bool, profile: String) -> Dictionary:
	var patch: Array = []
	for f: String in files:
		patch.append({"op": "raw_text", "file": f, "text": "x"})
	var c: Dictionary = {"case_id": "P8N-N1", "label": ",".join(files), "options": {"solve": false, "profile": profile},
			"patch": patch, "expect": {}}
	if external:
		c["sources"] = [{"name": "user", "trust": "external"}]
	return c


## 이 파일에 대해 나온 문제 = "심각도 코드" 줄
static func _about(rec: ModuleRecord, file: String) -> Array[String]:
	var out: Array[String] = []
	for i: ModuleIssue in rec.issues:
		if i.file == file:
			out.append("%s %s" % ["error" if i.is_error() else "warning", i.code])
	return out


## 종류마다 그 파일 **하나만** 더한 모듈 → 그 파일에 금지 오류 하나(경고 `FILE_UNEXPECTED`가 아님) · 격리. 하나씩 하는 까닭: 여럿을 한꺼번에
## 넣으면 한 종류가 새어도 다른 종류 때문에 격리되어 드러나지 않는다. 기준 모듈(더한 것 없음)은 같은 조건에서 문제 없이 적재된다.
func test_each_forbidden_file_type_alone_quarantines_the_module() -> void:
	for profile: String in ["boot", "full"]:
		var none: Array[String] = []
		var base: Dictionary = Runner.run_case(_case(none, false, profile))
		assert_str(str(base["error"])).is_empty()
		assert_str(str(base["actual"])).override_failure_message("base %s → %s" % [profile, base["actual"]]).starts_with("loaded")
		for f: String in _all_files():
			var one: Array[String] = [f]
			var r: Dictionary = Runner.run_case(_case(one, false, profile))
			var rec: ModuleRecord = r["record"]
			var tag: String = "%s %s → %s" % [profile, f, r["actual"]]
			assert_array(_about(rec, f)).override_failure_message(tag).is_equal(["error SECURITY_FORBIDDEN_FILE_TYPE"])
			assert_int(rec.state).override_failure_message(tag).is_equal(ModuleRecord.State.QUARANTINED)


## 글꼴은 어디에 있어도 · 대문자 확장자여도 · 외부 모듈이어도 오류
func test_a_font_is_an_error_wherever_it_lies() -> void:
	for external: bool in [false, true]:
		for ext: String in FONTS:
			var files: Array[String] = []
			for place: String in FONT_PLACES:
				files.append(place % ext)
			files.append("assets/loud.%s" % ext.to_upper())
			var r: Dictionary = Runner.run_case(_case(files, external, "boot"))
			var rec: ModuleRecord = r["record"]
			for f: String in files:
				assert_bool(_about(rec, f).has("error SECURITY_FORBIDDEN_FILE_TYPE")).override_failure_message(
						"external=%s %s → %s" % [external, f, r["actual"]]).is_true()


## 부팅 길(ModuleService.discover_all): 글꼴이 든 모듈은 섬으로 등록되지 않고, 옆 모듈은 그대로 등록된다
func test_a_module_with_a_font_is_not_registered_but_its_neighbour_is() -> void:
	for ext: String in FONTS:
		var built: Dictionary = Table.build_sources({"case_id": "P8N-N1", "runner": "boot", "modules": [
				{"id": MID, "patch": [{"op": "raw_text", "file": "assets/title.%s" % ext, "text": "x"}]},
				{"id": "sky_garden_two"}]})
		assert_str(str(built["error"])).is_empty()
		var sources: Array[ModuleSourcePort] = []
		for spec: Dictionary in built["modules"]:
			if not sources.has(spec["source"]):
				sources.append(spec["source"])
		var worlds := WorldRegistry.new()
		var loc := LocalizationManager.new(GodotTranslationAdapter.new(false), null, null, null, null)
		var o := ModuleServiceOptions.new()
		var svc := ModuleService.new(sources, Kit.validator(null, false), worlds, loc, null, null, null, o)
		svc.discover_all()
		var seen: String = "%s: %s" % [ext, _statuses(svc)]
		assert_bool(svc.is_available(&"sky_garden_two")).override_failure_message(seen).is_true()
		assert_bool(svc.is_available(StringName(MID))).override_failure_message(seen).is_false()
		assert_bool(worlds.has_world(StringName(MID))).override_failure_message(seen).is_false()
		assert_bool(worlds.has_world(&"sky_garden_two")).override_failure_message(seen).is_true()


## 진짜 글꼴 파일 + Godot가 옆에 만드는 `.import`를 디스크의 모듈 사본에 넣음(사람이 새 모듈을 만들 때의 모습) → 두 파일 다 오류 · 격리
func test_a_real_font_file_with_its_import_sidecar_on_disk() -> void:
	_copy_tree(FX_MODULE, ROOT.path_join(MID))
	assert_array(Array(Kit.codes(_validate_disk(), true))).override_failure_message("the copy itself must be clean").is_empty()
	var dir: String = ROOT.path_join(MID).path_join("assets/fonts")
	DirAccess.make_dir_recursive_absolute(dir)
	assert_int(DirAccess.copy_absolute(REAL_FONT, dir.path_join("jua.ttf"))).is_equal(OK)
	assert_int(DirAccess.copy_absolute(REAL_FONT + ".import", dir.path_join("jua.ttf.import"))).is_equal(OK)
	var rec: ModuleRecord = _validate_disk()
	for f: String in ["assets/fonts/jua.ttf", "assets/fonts/jua.ttf.import"]:
		assert_array(_about(rec, f)).override_failure_message("%s → %s" % [f, Kit.listing(rec)]).is_equal(["error SECURITY_FORBIDDEN_FILE_TYPE"])
	assert_int(rec.state).is_equal(ModuleRecord.State.QUARANTINED)


static func _statuses(svc: ModuleService) -> String:
	var out := PackedStringArray()
	for r: ModuleRecord in svc.list_records():
		out.append("%s=%s %s" % [r.dir_name, r.report_status(), Kit.codes(r)])
	return " · ".join(out)


func _validate_disk() -> ModuleRecord:
	var o: ValidationOptions = Kit.opts(false)
	o.solve = false
	return Kit.validator(null, false).validate_module(ROOT.path_join(MID), RawDirModuleSource.new(ROOT, &"builtin", &"builtin"), o)


static func _copy_tree(from: String, to: String) -> void:
	DirAccess.make_dir_recursive_absolute(to)
	var da: DirAccess = DirAccess.open(from)
	for f: String in da.get_files():
		DirAccess.copy_absolute(from.path_join(f), to.path_join(f))
	for d: String in da.get_directories():
		_copy_tree(from.path_join(d), to.path_join(d))


static func _remove_tree(dir: String) -> void:
	var da: DirAccess = DirAccess.open(dir)
	if da == null:
		return
	for f: String in da.get_files():
		da.remove(f)
	for d: String in da.get_directories():
		_remove_tree(dir.path_join(d))
	DirAccess.remove_absolute(dir)
