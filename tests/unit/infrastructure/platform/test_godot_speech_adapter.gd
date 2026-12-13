extends GdUnitTestSuite
## GodotSpeechAdapter(SpeechPort 실물 — ARCHITECTURE §5.8.1 SP-1·SP-3·SP-4 · ADR-0025 · R-16 — P6-AX, 계획 ID 없음) · FakeSpeechPort(대역)가 같은 계약을 지키는지.
## headless(시험 기본)에서 볼 수 있는 것: 표시 서버에 TTS 기능이 없으면 **엔진 TTS를 부르지 않고** 빈 목록·false·멈춤 무동작·읽는 중 false(SP-1 —
## 오류·경고 0) · 프로젝트 설정 audio/general/text_to_speech 켜짐(SP-4) · 실제 음성 목록(창 모드·운영체제 음성)은 이 시험 밖(메모 — 사람·M4 확인).
## **실물**: GodotSpeechAdapter · ProjectSettings. **대역**: FakeSpeechPort(계약 비교용).

const ADAPTER_PATH: String = "res://core/infrastructure/platform/godot_speech_adapter.gd"


func test_project_enables_engine_tts() -> void:
	assert_bool(bool(ProjectSettings.get_setting("audio/general/text_to_speech", false))).is_true()


func test_adapter_without_tts_feature_is_silent() -> void:
	var a := GodotSpeechAdapter.new()
	assert_object(a).is_instanceof(SpeechPort)
	var has_tts: bool = DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH)
	assert_bool(a.is_available()).is_equal(has_tts)
	if has_tts:
		print("SPEECH adapter: this display server has TTS — the silent path is not exercised here (windowed run)")
		var ko: PackedStringArray = a.list_voices("ko")
		var sorted: PackedStringArray = ko.duplicate()
		sorted.sort()
		assert_array(Array(ko)).is_equal(Array(sorted))
		return
	assert_array(Array(a.list_voices("ko"))).is_empty()
	assert_array(Array(a.list_voices("en"))).is_empty()
	assert_bool(a.speak("안녕", "ko", 0.5)).is_false()
	a.stop()
	assert_bool(a.is_speaking()).is_false()


func test_adapter_rejects_blank_text_and_locale() -> void:
	var a := GodotSpeechAdapter.new()
	assert_bool(a.speak("   ", "ko", 1.0)).is_false()
	assert_array(Array(a.list_voices(""))).is_empty()
	assert_bool(a.speak("hello", "", 1.0)).is_false()


## R-16 · SP-3: 운영체제 음성 호출은 이 파일에만, 네트워크 클래스 0
func test_adapter_source_rules() -> void:
	var src: String = FileAccess.get_file_as_string(ADAPTER_PATH)
	assert_str(src).contains("DisplayServer.tts_speak")
	assert_str(src).contains("FEATURE_TEXT_TO_SPEECH")
	for cls: String in ["HTTPRequest", "HTTPClient", "StreamPeerTCP", "PacketPeerUDP", "WebSocketPeer", "TCPServer", "ENetConnection"]:
		assert_str(src).override_failure_message("adapter mentions %s" % cls).not_contains(cls)
	var widget: String = _code_only(FileAccess.get_file_as_string("res://presentation/ui/widgets/speak_button.gd"))
	assert_str(widget).is_not_empty()
	assert_str(widget).not_contains("DisplayServer.")
	assert_str(widget).not_contains("OS.")


## 주석을 뺀 코드(머리말 설명에 이름이 나와도 호출이 아니다)
static func _code_only(src: String) -> String:
	var out := PackedStringArray()
	var re := RegEx.create_from_string("\\s#.*$")
	for line: String in src.split("\n"):
		if line.strip_edges().begins_with("#"):
			continue
		out.append(re.sub(line, ""))
	return "\n".join(out)


func test_fake_port_keeps_the_contract() -> void:
	var f: FakeSpeechPort = FakeSpeechPort.with_voices({"ko": ["b.voice", "a.voice"]})
	assert_object(f).is_instanceof(SpeechPort)
	assert_array(Array(f.list_voices("ko"))).is_equal(["a.voice", "b.voice"])   # 정렬(계약)
	assert_array(Array(f.list_voices("en"))).is_empty()
	assert_bool(f.speak("", "ko", 1.0)).is_false()
	assert_bool(f.speak("hello", "en", 1.0)).is_false()
	assert_int(f.rejected_calls.size()).is_equal(2)
	assert_bool(f.speak("안녕", "ko", 0.25)).is_true()
	assert_bool(f.is_speaking()).is_true()
	assert_dict(f.speak_calls[0]).is_equal({"text": "안녕", "locale": "ko", "volume": 0.25})
	f.finish()
	assert_bool(f.is_speaking()).is_false()
	assert_int(f.stop_calls).is_equal(0)
	f.stop()
	assert_int(f.stop_calls).is_equal(1)
	f.clear_calls()
	assert_int(f.speak_calls.size() + f.rejected_calls.size() + f.stop_calls + f.list_calls.size()).is_equal(0)
