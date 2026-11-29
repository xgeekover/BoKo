extends GdUnitTestSuite
## BokoLog (ARCHITECTURE §5.10 — 이름 BokoLog, AR3-205). P1-A 최소 구현 확인. 계획 ID 없음.


class CollectSink:
	extends LogSinkPort
	var entries: Array[Dictionary] = []

	func write(level: int, category: StringName, message: String, data: Dictionary) -> void:
		entries.append({"level": level, "category": category, "message": message, "data": data})


func test_level_filter_and_dispatch() -> void:
	var sink := CollectSink.new()
	var sinks: Array[LogSinkPort] = [sink]
	var log_ := BokoLog.new(sinks, BokoLog.Level.INFO)
	log_.debug(&"boot", "hidden")
	log_.info(&"boot", "shown", {"n": 1})
	log_.warn(&"save", "w")
	log_.error(&"module", "e")
	assert_int(sink.entries.size()).is_equal(3)
	assert_int(sink.entries[0]["level"]).is_equal(BokoLog.Level.INFO)
	assert_str(String(sink.entries[0]["category"])).is_equal("boot")
	assert_int((sink.entries[0]["data"] as Dictionary)["n"]).is_equal(1)
	assert_int(sink.entries[2]["level"]).is_equal(BokoLog.Level.ERROR)


func test_engine_error_counter() -> void:
	var sinks: Array[LogSinkPort] = []
	var log_ := BokoLog.new(sinks, BokoLog.Level.DEBUG)
	assert_int(log_.engine_error_count()).is_equal(0)
	log_.set_engine_error_counter(func() -> int: return 7)
	assert_int(log_.engine_error_count()).is_equal(7)


func test_native_logger_name_is_not_shadowed() -> void:
	# AR3-205: BoKo 로거 이름은 네이티브 클래스와 겹치지 않는다
	assert_bool(ClassDB.class_exists("Logger")).is_true()
	assert_bool(ClassDB.class_exists("BokoLog")).is_false()
