extends GdUnitTestSuite
## BokoLog 다듬기(P1-C) — 개인정보 2차 방어 redact()·수준 이름·싱크 분배. 실물 BokoLog + MemoryLogSink(대역). 계획 ID 없음.
## 1차 규칙은 호출자 책임(ADR-0028 결정 5: 경로는 user://·res://로만, 닉네임 금지)이고, 이 시험은 그 위의 안전망만 본다.


func test_redact_home_paths_on_three_os_shapes() -> void:
	assert_str(BokoLog.redact("open /Users/kim/Library/Application Support/BoKo/saves/slot_1.json failed")) \
			.is_equal("open <home>/Library/Application Support/BoKo/saves/slot_1.json failed")
	assert_str(BokoLog.redact("cfg /home/lee/.local/share/BoKo/settings.json")).is_equal("cfg <home>/.local/share/BoKo/settings.json")
	assert_str(BokoLog.redact("C:\\Users\\Park Ji\\AppData\\Roaming\\BoKo")).is_equal("<home>\\AppData\\Roaming\\BoKo")
	assert_str(BokoLog.redact("d:/users/choi/x")).is_equal("<home>/x")
	assert_str(BokoLog.redact("disk /Volumes/SampleDisk/work/x.gd:3")).is_equal("disk <volume>/work/x.gd:3")
	# 여러 번·따옴표 안
	assert_str(BokoLog.redact("'/Users/a/x' and \"/home/b\"")).is_equal("'<home>/x' and \"<home>\"")


func test_redact_keeps_virtual_paths_and_plain_text() -> void:
	for s: String in ["user://logs/boko.log", "res://localization/ko/ui.json", "보코가 웃어요", "", "users are happy", "C:relative"]:
		assert_str(BokoLog.redact(s)).is_equal(s)


func test_emit_redacts_message_and_nested_data() -> void:
	var sink := MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [sink]
	var logger := BokoLog.new(sinks, BokoLog.Level.DEBUG)
	logger.warn(&"save", "cannot open /Users/kim/x", {"path": "/home/kim/y", "list": ["C:\\Users\\kim\\z"], "inner": {"p": &"/Users/kim/q"},
			"n": 3})
	assert_int(sink.entries.size()).is_equal(1)
	var e: Dictionary = sink.entries[0]
	assert_str(String(e["message"])).is_equal("cannot open <home>/x")
	var data: Dictionary = e["data"]
	assert_str(String(data["path"])).is_equal("<home>/y")
	assert_str(String((data["list"] as Array)[0])).is_equal("<home>\\z")
	assert_str(String((data["inner"] as Dictionary)["p"])).is_equal("<home>/q")
	assert_int(int(data["n"])).is_equal(3)
	assert_int(sink.consume(BokoLog.Level.WARN, &"save")).is_equal(1)


func test_level_names_and_min_level() -> void:
	assert_str(BokoLog.level_name(BokoLog.Level.DEBUG)).is_equal("DEBUG")
	assert_str(BokoLog.level_name(BokoLog.Level.ERROR)).is_equal("ERROR")
	assert_str(BokoLog.level_name(9)).is_equal("LEVEL9")
	var sinks: Array[LogSinkPort] = []
	assert_int(BokoLog.new(sinks, BokoLog.Level.WARN).get_min_level()).is_equal(BokoLog.Level.WARN)


func test_dispatch_to_every_sink_and_null_safe() -> void:
	var s1 := MemoryLogSink.new()
	var s2 := MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [s1, null, s2]
	var logger := BokoLog.new(sinks, BokoLog.Level.INFO)
	logger.error(&"boot", "boom", {"code": &"x"})
	assert_int(s1.consume(BokoLog.Level.ERROR, &"boot", &"x")).is_equal(1)
	assert_int(s2.consume(BokoLog.Level.ERROR, &"boot", &"x")).is_equal(1)
	assert_array(s1.unconsumed_errors()).is_empty()
