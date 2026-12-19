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


## (P7-O2 — BUG-0095 짝, 태그 없음: 결함 ID는 화면 시험 하나에만) 음성 목록 기억: 같은 언어 = 운영체제에 한 번 · 다른 언어를 물으면 비우고 새로(돌아온 언어도
## 다시) · forget_voices = 다시 묻기 · watch_settings = 읽어 주기 값이 바뀔 때만 비움(다른 보기 설정은 그대로) · unwatch = 구독 0. 정렬 사본(계약)은 그대로.
## **대역**: 운영체제 질의 한 자리(_voices)만 바꾼 하위 클래스 · TestServices(실제 EventManager · SettingsService).
func test_adapter_remembers_the_voice_list_per_language() -> void:
	var a := CountingAdapter.new()
	a.os_voices = {"ko": PackedStringArray(["ko.b", "ko.a"]), "en": PackedStringArray(["en.a"])}
	for i: int in range(3):
		assert_array(Array(a.list_voices("ko"))).is_equal(["ko.a", "ko.b"])
	assert_array(Array(a.os_calls)).is_equal(["ko"])
	assert_array(Array(a.list_voices("en"))).is_equal(["en.a"])
	assert_array(Array(a.list_voices("en"))).is_equal(["en.a"])
	assert_array(Array(a.list_voices("ko"))).is_equal(["ko.a", "ko.b"])
	assert_array(Array(a.os_calls)).is_equal(["ko", "en", "ko"])
	a.forget_voices()
	a.list_voices("ko")
	assert_array(Array(a.os_calls)).is_equal(["ko", "en", "ko", "ko"])
	var s: AppServices = TestServices.build()
	s.settings.load_or_default()
	var before: int = s.events.connection_count()
	a.watch_settings(s.events, s.settings)
	a.watch_settings(s.events, s.settings)                                  # 다시 불러도 구독 하나
	assert_int(s.events.connection_count()).is_equal(before + 1)
	assert_bool(s.settings.set_value(&"accessibility", &"high_contrast", true).ok).is_true()   # 다른 보기 설정 → 그대로
	a.list_voices("ko")
	assert_int(a.os_calls.size()).is_equal(4)
	s.settings.set_value(&"accessibility", &"read_aloud", true)             # 읽어 주기 켬 → 비움
	a.list_voices("ko")
	a.list_voices("ko")
	assert_int(a.os_calls.size()).is_equal(5)
	s.settings.set_value(&"accessibility", &"read_aloud", false)            # 끔 → 비움
	a.list_voices("ko")
	assert_int(a.os_calls.size()).is_equal(6)
	a.unwatch_settings()
	assert_int(s.events.connection_count()).is_equal(before)
	s.settings.set_value(&"accessibility", &"read_aloud", true)
	a.list_voices("ko")
	assert_int(a.os_calls.size()).is_equal(6)
	s.dispose()


## 운영체제 질의 한 자리만 바꾼 어댑터(기억 · 정렬은 실물)
class CountingAdapter extends GodotSpeechAdapter:
	var os_voices: Dictionary = {}
	var os_calls: PackedStringArray = PackedStringArray()

	func _voices(locale: String) -> PackedStringArray:
		os_calls.append(locale)
		return PackedStringArray(os_voices.get(locale, PackedStringArray()))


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


## (P6-F2 — BUG-0083 · RA-03) 운영체제 음성에 넘길 글(speech_text — 순수 함수): 표시 꼴을 풀거나 지우고, SSML로 읽을 수 있는 운영체제
## (Windows · Linux)에서는 남은 & < >를 XML 글자로. 검토가 찾은 출시 글 꼴(「Island Tour & Treasure Quest」 · 「작다(<)」 · 「크기 > 4」)과
## 외부 모듈이 넣을 수 있는 태그(<silence …/> · <volume …>)·제어 문자·양방향 제어. 실제 운영체제가 읽는 소리는 창/실기기 확인 몫.
## @test-id BUG-0083
func test_speech_text_strips_display_forms_before_the_engine() -> void:
	# 운영체제 고르기: SSML로 읽을 수 있는 쪽만
	assert_bool(GodotSpeechAdapter.uses_markup("Windows")).is_true()
	assert_bool(GodotSpeechAdapter.uses_markup("Linux")).is_true()
	assert_bool(GodotSpeechAdapter.uses_markup("macOS")).is_false()
	# 평문 운영체제(macOS): 엔티티는 풀고 홑 글자는 남김
	assert_str(GodotSpeechAdapter.speech_text("Island Tour &amp; Treasure Quest", false)).is_equal("Island Tour & Treasure Quest")
	assert_str(GodotSpeechAdapter.speech_text("작다(<)", false)).is_equal("작다(<)")
	assert_str(GodotSpeechAdapter.speech_text("크기 &gt; 4 &#51060;&#xBA74;", false)).is_equal("크기 > 4 이면")
	assert_str(GodotSpeechAdapter.speech_text("&amp;lt;b&amp;gt;", false)).is_equal("&lt;b&gt;")          # 한 번만 푼다
	assert_str(GodotSpeechAdapter.speech_text("&bogus; &#0; &#xD800; & ;", false)).is_equal("&bogus; &#0; &#xD800; & ;")
	# 태그 꼴은 지움(푼 뒤 생긴 태그 포함) — 소리 크기·빠르기·긴 쉼을 바꾸지 못한다
	assert_str(GodotSpeechAdapter.speech_text("안녕<silence msec=\"60000\"/>보코", false)).is_equal("안녕 보코")
	assert_str(GodotSpeechAdapter.speech_text("<volume level=\"100\"><rate speed=\"10\">빨리</rate></volume>", false)).is_equal("빨리")
	assert_str(GodotSpeechAdapter.speech_text("&lt;silence msec=\"60000\"/&gt;끝", false)).is_equal("끝")
	assert_str(GodotSpeechAdapter.speech_text("<!-- x -->a <?xml v?>b </p>c", false)).is_equal("a b c")
	assert_str(GodotSpeechAdapter.speech_text("a < b > c", false)).is_equal("a < b > c")                 # 태그 꼴 아님
	# 제어 문자: 줄바꿈(화면 글 사이 쉼)은 남김 · 탭·CR = 빈칸 · 그 밖과 양방향 제어는 지움 · 빈칸 겹침 하나로
	var ctrl: String = "a\u0007b\tc\r\nd\u202Ee\u2066f\u0085g\u007F  h"
	assert_str(GodotSpeechAdapter.speech_text(ctrl, false)).is_equal("ab c \ndefg h")
	assert_str(GodotSpeechAdapter.speech_text("미션 제목\n브리핑", false)).is_equal("미션 제목\n브리핑")
	# 길이 상한 · 빈 글
	var long: String = "가".repeat(GodotSpeechAdapter.MAX_TEXT_CHARS + 50)
	assert_int(GodotSpeechAdapter.speech_text(long, false).length()).is_equal(GodotSpeechAdapter.MAX_TEXT_CHARS)
	assert_str(GodotSpeechAdapter.speech_text("<b></b> \u0001 ", false)).is_empty()
	# SSML 운영체제(Windows · Linux): 지운 뒤 남은 & < >는 XML 글자로 — 태그·엔티티로 읽히지 않는다
	assert_str(GodotSpeechAdapter.speech_text("Island Tour & Treasure Quest", true)).is_equal("Island Tour &amp; Treasure Quest")
	assert_str(GodotSpeechAdapter.speech_text("작다(<) · 크기 > 4", true)).is_equal("작다(&lt;) · 크기 &gt; 4")
	assert_str(GodotSpeechAdapter.speech_text("&lt;silence msec=\"1\"/&gt;끝 &amp;", true)).is_equal("끝 &amp;")
	# 빈 글이 되면 말하지 않는다(엔진을 부르지 않음 — headless는 어차피 음성 없음)
	assert_bool(GodotSpeechAdapter.new().speak("<b></b>", "ko", 1.0)).is_false()
