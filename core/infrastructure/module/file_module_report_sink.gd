class_name FileModuleReportSink
extends ModuleReportSink
## `boko.module_report`를 JSON 파일로 쓴다(MODULE_SYSTEM §4.1 — 기본 `user://logs/module_report.json`, 진단용).
## 보고는 진행 데이터가 아니므로 원자적 쓰기까지 하지 않는다(덮어쓰기). 실패는 Error로만 알린다(ModuleService가 로그만 남김).
## 경로는 CompositionRoot가 AppConfig.save_root로 정한다(테스트는 user://test/<suite>/ — TEST_PLAN DT-5).

var _path: String


func _init(path: String = "user://logs/module_report.json") -> void:
	_path = path


func report_path() -> String:
	return _path


func write(report: ModuleLoadReport) -> Error:
	if report == null:
		return ERR_INVALID_PARAMETER
	var dir: String = _path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir):
		var mk: Error = DirAccess.make_dir_recursive_absolute(dir)
		if mk != OK:
			return mk
	var f: FileAccess = FileAccess.open(_path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(report.to_dict(), "  ", true) + "\n")
	var err: Error = f.get_error()
	f.close()
	return err
