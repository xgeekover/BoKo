extends GdUnitTestSuite
## 로그 싱크 실물 — FileLogSink(user://test/<suite>/ — DT-5), ConsoleLogSink(push_error는 assert_error로 감싸 소비 — DT-12 ④),
## EngineErrorCapture(네이티브 Logger, OS.add_logger). MemoryLogSink(대역)는 옮겨진 엔진 줄을 받는 쪽으로만 쓴다. 계획 ID 없음.

const DIR := "user://test/log_sinks/"

var _cap: EngineErrorCapture = null


func before_test() -> void:
	_wipe(DIR)


func after_test() -> void:
	if _cap != null:
		_cap.uninstall()
		_cap = null
	_wipe(DIR)


func _wipe(dir: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for f: String in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		_wipe(dir.path_join(d))
	DirAccess.remove_absolute(dir)


func _lines(path: String) -> PackedStringArray:
	var out := PackedStringArray()
	for l: String in FileAccess.get_file_as_string(path).split("\n"):
		if not l.is_empty():
			out.append(l)
	return out


func test_file_sink_opens_on_first_write_only() -> void:
	var sink := FileLogSink.new(DIR)
	assert_bool(DirAccess.dir_exists_absolute(DIR)).is_false()
	assert_str(sink.path()).is_equal(DIR + "boko.log")
	sink.write(BokoLog.Level.INFO, &"boot", "hello", {"k": 1})
	sink.write(BokoLog.Level.WARN, &"save", "multi\nline", {})
	sink.close()
	var lines := _lines(sink.path())
	assert_int(lines.size()).is_equal(2)
	assert_str(lines[0]).ends_with(" INFO boot hello {\"k\":1}")
	assert_str(lines[1]).ends_with(" WARN save multi line")
	assert_bool(lines[0].substr(0, 20).ends_with("Z")).is_true()   # UTC 시각 "YYYY-MM-DDTHH:MM:SSZ"


func test_file_sink_appends_and_rotates_three_files() -> void:
	var sink := FileLogSink.new(DIR, 256, 3)
	for i: int in range(12):
		sink.write(BokoLog.Level.INFO, &"perf", "line %02d %s" % [i, "x".repeat(60)], {})
	sink.close()
	assert_bool(FileAccess.file_exists(sink.rotated_path(0))).is_true()
	assert_bool(FileAccess.file_exists(sink.rotated_path(1))).is_true()
	assert_bool(FileAccess.file_exists(sink.rotated_path(2))).is_true()
	assert_bool(FileAccess.file_exists(DIR + "boko.3.log")).is_false()
	for k: int in range(3):
		var f := FileAccess.open(sink.rotated_path(k), FileAccess.READ)
		assert_int(f.get_length()).override_failure_message(sink.rotated_path(k)).is_less_equal(256)
		f.close()
	var last := _lines(sink.path())
	assert_str(last[last.size() - 1]).contains("line 11")
	# 다시 열면 이어 쓴다
	var again := FileLogSink.new(DIR, 256, 3)
	var before := _lines(again.path()).size()
	again.write(BokoLog.Level.INFO, &"boot", "z", {})
	again.close()
	assert_int(_lines(again.path()).size()).is_greater_equal(1)
	assert_bool(_lines(again.path()).size() == before + 1 or _lines(again.path()).size() == 1).is_true()


func test_format_line_is_deterministic() -> void:
	assert_str(FileLogSink.format_line(BokoLog.Level.ERROR, &"save", "write failed", {"code": "save_write_failed"}, "2026-01-01T00:00:00Z")) \
			.is_equal("2026-01-01T00:00:00Z ERROR save write failed {\"code\":\"save_write_failed\"}")
	assert_str(ConsoleLogSink.format_line(BokoLog.Level.INFO, &"boot", "ok", {})).is_equal("[BoKo INFO] boot: ok")


func test_console_sink_error_goes_to_push_error_and_is_not_counted() -> void:
	_cap = EngineErrorCapture.new()
	_cap.install()
	var sink := ConsoleLogSink.new(_cap)
	sink.write(BokoLog.Level.INFO, &"boot", "plain print line", {})
	await assert_error(func() -> void: sink.write(BokoLog.Level.ERROR, &"save", "disk full", {})) \
			.is_push_error("[BoKo ERROR] save: disk full")
	await assert_error(func() -> void: sink.write(BokoLog.Level.WARN, &"i18n", "missing key", {})) \
			.is_push_warning("[BoKo WARN] i18n: missing key")
	assert_int(_cap.error_count()).override_failure_message("BoKo's own push_error must not be counted (suppress_own)").is_equal(0)


func test_engine_error_capture_counts_errors_not_warnings() -> void:
	_cap = EngineErrorCapture.new()
	assert_bool(_cap is Logger).is_true()
	assert_bool(_cap.is_installed()).is_false()
	_cap.install()
	_cap.install()   # 두 번 불러도 한 번만 등록
	assert_bool(_cap.is_installed()).is_true()
	await assert_error(func() -> void: push_error("probe engine error")).is_push_error("probe engine error")
	await assert_error(func() -> void: push_warning("probe engine warning")).is_push_warning("probe engine warning")
	assert_int(_cap.error_count()).is_equal(1)
	_cap.suppress_own(true)
	await assert_error(func() -> void: push_error("suppressed one")).is_push_error("suppressed one")
	_cap.suppress_own(false)
	assert_int(_cap.error_count()).is_equal(1)
	_cap.uninstall()
	await assert_error(func() -> void: push_error("after uninstall")).is_push_error("after uninstall")
	assert_int(_cap.error_count()).is_equal(1)


func test_engine_lines_forwarded_redacted_and_boko_log_counter() -> void:
	_cap = EngineErrorCapture.new()
	var file_side := MemoryLogSink.new()
	_cap.set_file_sink(file_side)
	_cap.install()
	await assert_error(func() -> void: push_error("cannot open /Users/kim/Library/x.json")).is_push_error("cannot open /Users/kim/Library/x.json")
	await assert_error(func() -> void: push_warning("slow /home/lee/y")).is_push_warning("slow /home/lee/y")
	var errs := file_side.find(BokoLog.Level.ERROR, EngineErrorCapture.CATEGORY)
	assert_int(errs.size()).is_equal(1)
	assert_str(String(errs[0]["message"])).is_equal("cannot open <home>/Library/x.json")
	assert_str(String((errs[0]["data"] as Dictionary)["type"])).is_equal("error")
	var warns := file_side.find(BokoLog.Level.WARN, EngineErrorCapture.CATEGORY)
	assert_int(warns.size()).is_equal(1)
	assert_str(String(warns[0]["message"])).is_equal("slow <home>/y")
	assert_int(file_side.consume_all_errors()).is_equal(1)
	# BokoLog의 "Logger 오류 수"는 Callable로 연결된다(§5.10)
	var sinks: Array[LogSinkPort] = []
	var logger := BokoLog.new(sinks, BokoLog.Level.INFO)
	logger.set_engine_error_counter(_cap.error_count)
	assert_int(logger.engine_error_count()).is_equal(1)
