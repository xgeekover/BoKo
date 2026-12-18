extends GdUnitTestSuite
## (P6-F2 — 단계 6 브리프 §3-8 · Queen D-119 RB-08) 아이에게 보이는 배움 노트 글(Core 로캘 파일 — 데이터만 읽음, 대역 없음):
## ① 블록 help(배움 노트 「더 알아보기」)는 desc와 같은 문장이 아니다 — 같으면 화면이 「더 알아보기」를 숨겨(BUG-0068) 더 배울 것이 없다.
##    예외 없음(P6-I1 — repeat_times도 「더 알아보기」 한 줄, 배움 노트 시험은 같은 꼴을 스스로 만듦)
## ② 과정 도장 3종(core.ui.status.stamp_*) ko = 반말(「…요」로 끝나지 않음)
## ③ (P6-I1 · Queen D-120 Q-F2-2) 배움 노트에 보이는 블록 desc · help ko = 반말(「…요.」로 끝나는 문장 없음)

const PENDING_SAME: Array[String] = []


func _messages(loc: String, file: String) -> Dictionary:
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://localization/%s/%s" % [loc, file]))
	assert_int(typeof(doc)).is_equal(TYPE_DICTIONARY)
	return (doc as Dictionary).get("messages", {}) as Dictionary


func test_block_help_adds_something_beyond_the_desc() -> void:
	for loc: String in ["ko", "en"]:
		var m: Dictionary = _messages(loc, "blocks.json")
		var blocks: int = 0
		for k: Variant in m.keys():
			var key: String = String(k)
			if not key.begins_with("core.block.") or not key.ends_with(".desc"):
				continue
			var id: String = key.trim_prefix("core.block.").trim_suffix(".desc")
			var help: String = String(m.get("core.block.%s.help" % id, ""))
			assert_str(help).override_failure_message("%s %s has no help" % [loc, id]).is_not_empty()
			if not PENDING_SAME.has(id):
				assert_str(help).override_failure_message("%s %s help repeats the desc" % [loc, id]).is_not_equal(String(m[k]))
			blocks += 1
		assert_int(blocks).is_equal(30)


func test_process_stamps_speak_to_the_child() -> void:
	var m: Dictionary = _messages("ko", "guide.json")
	var stamps: int = 0
	for k: Variant in m.keys():
		if String(k).begins_with("core.ui.status.stamp_"):
			assert_bool(String(m[k]).strip_edges().ends_with("요")).override_failure_message("%s = %s" % [k, m[k]]).is_false()
			stamps += 1
	assert_int(stamps).is_equal(3)


func test_block_desc_and_help_speak_to_the_child() -> void:
	var m: Dictionary = _messages("ko", "blocks.json")
	var texts: int = 0
	for k: Variant in m.keys():
		var key: String = String(k)
		if not key.begins_with("core.block.") or not (key.ends_with(".desc") or key.ends_with(".help")):
			continue
		for sentence: String in String(m[k]).split(".", false):
			assert_bool(sentence.strip_edges().ends_with("요")).override_failure_message("%s = %s" % [key, m[k]]).is_false()
		texts += 1
	assert_int(texts).is_equal(60)
