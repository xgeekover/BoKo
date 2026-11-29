extends GdUnitTestSuite
## FileModuleReportSink — boko.module_report JSON 파일(MODULE_SYSTEM §4.1). 실물 파일 user://test/file_module_report_sink/(DT-5).
## 계획 ID 없음.

const DIR: String = "user://test/file_module_report_sink"


func after_test() -> void:
	for sub: String in ["logs", ""]:
		var d: String = DIR.path_join(sub) if sub != "" else DIR
		if DirAccess.dir_exists_absolute(d):
			for f: String in DirAccess.get_files_at(d):
				DirAccess.remove_absolute(d.path_join(f))
			DirAccess.remove_absolute(d)


func test_writes_report_json_and_creates_folder() -> void:
	var rec := ModuleRecord.new()
	rec.module_id = &"alpha_world"
	rec.root = "res://modules/alpha_world"
	rec.state = ModuleRecord.State.REGISTERED
	rec.load_order = 1
	var records: Array[ModuleRecord] = [rec]
	var report := ModuleLoadReport.from_records(records, SemVer.parse("0.1.0"), 42)
	var sink := FileModuleReportSink.new(DIR + "/logs/module_report.json")
	assert_int(sink.write(report)).is_equal(OK)
	var text: String = FileAccess.get_file_as_string(DIR + "/logs/module_report.json")
	var data: Variant = JSON.parse_string(text)
	assert_int(typeof(data)).is_equal(TYPE_DICTIONARY)
	var d: Dictionary = data
	assert_str(String(d["format"])).is_equal("boko.module_report")
	assert_str(String(((d["modules"] as Array)[0] as Dictionary)["status"])).is_equal("loaded")
	assert_str(String(((d["modules"] as Array)[0] as Dictionary)["path"])).is_equal("res://modules/alpha_world")   # 논리 경로만(D-011)
	assert_int(sink.write(null)).is_equal(ERR_INVALID_PARAMETER)
