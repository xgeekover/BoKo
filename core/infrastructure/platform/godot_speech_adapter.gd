class_name GodotSpeechAdapter
extends SpeechPort
## SpeechPort 실구현(ARCHITECTURE §5.8.1 SP-1~SP-5 · ADR-0025 · REQ-UI-809 — P6-AX). **운영체제 음성(`DisplayServer.tts_*`)은 이 폴더 안에서만**(R-16).
## 네트워크 0(SP-3): 운영체제 안 음성만 쓴다 — HTTP·소켓 클래스를 쓰지 않는다(클라우드 음성 금지).
## 쓸 수 있는가 = 표시 서버가 TTS 기능을 가졌고(`FEATURE_TEXT_TO_SPEECH` — headless 표시 서버는 없음) 프로젝트 설정 `audio/general/text_to_speech`가
##   켜져 있을 때(SP-4 — 꺼져 있으면 엔진이 tts_* 호출마다 오류를 낸다). 쓸 수 없으면 목록 = 빈 목록(→ 🔊 단추·설정 항목 숨김, 오류 아님 — SP-1) ·
##   말하기 = false · 멈추기 = 아무 일 없음 · 읽는 중 = false. 엔진 TTS를 한 번도 부르지 않는다(경고·오류 0 — headless 시험·CI).
## 음성 고르기: 그 언어의 운영체제 음성 목록 **첫째**(운영체제가 준 차례 — 보통 기본 음성이 앞). list_voices는 정렬한 사본(계약 — 결정적 비교).
## 음량: 0.0~1.0 → 엔진 0~100(SP-5 — 운영체제 음성은 오디오 버스를 거치지 않는다). 높이·빠르기 = 엔진 기본 1.0.
## (P6-F2 BUG-0083 · RA-03) 보낼 글 = speech_text(): 화면 글의 표시 꼴(엔티티 `&amp;`… · 태그 `<…>` · 제어 문자 · 양방향 제어)을 풀거나 지우고
##   길이를 자른다. 엔진 문서 "Windows·Linux는 글이 SSML일 수 있다" → 그 운영체제에서는 남은 `& < >`를 XML 글자로 바꿔 넘긴다(태그로 읽히지 않게).
##   macOS(AVSpeechUtterance — 평문)는 바꾸지 않는다. 실제 운영체제 음성이 어떻게 읽는지는 창/실기기 확인 몫.
## (Core 다음 PATCH BUG-0095 — P7-O2) **음성 목록 기억**: 운영체제 음성 목록은 한 번 묻는 데 수십 ms다(M4 42 ~ 69 ms — 부하 중 · 참고). 이 어댑터가 언어별로
##   기억하고(list_voices · speak 모두) 🔊 단추 · 설정 화면은 그때마다 포트에 물어도 운영체제에는 언어당 한 번만 간다. 비우는 때: ① **언어가 바뀔 때** —
##   전과 다른 언어를 물으면 기억을 비우고 그 언어로 새로 묻는다(돌아온 언어도 다시 묻는다 — 그사이 음성을 깔거나 지웠을 수 있다) ② **읽어 주기 설정이
##   바뀔 때** — watch_settings(조립이 부른다)로 설정 버스를 들으면 accessibility.read_aloud 값이 바뀔 때 비운다 ③ forget_voices(). 운영체제에 묻는 자리는
##   _voices 하나다(시험이 이 자리만 바꿔 묻는 수를 센다).
## (Core 0.3.4 BUG-0101 — P7-F) **"음성 없음"은 앱 창이 포커스를 다시 얻으면 잊는다**: 그 언어 음성이 없어 빈 목록을 기억한 뒤 운영체제 음성을 깔면(깔려면 앱을
##   떠나야 한다) 돌아온 뒤 처음 물을 때 운영체제에 다시 묻는다 — 설정 「보기 편하게」의 읽어 주기 줄 · 🔊 단추가 다시 나타난다. 음성이 있던 목록은 그대로 둔다
##   (BUG-0095 — 돌아올 때마다 느린 질의를 하지 않는다). watch_focus(조립이 앱 창을 준다) · forget_missing_voices().

const TTS_SETTING: String = "audio/general/text_to_speech"
## 한 번에 넘기는 글 상한(글자) — 화면 글 몇 개(이름 + 설명 + 도움말)를 잇는 크기보다 넉넉히
const MAX_TEXT_CHARS: int = 2000
## 글을 SSML(XML)로 해석할 수 있는 운영체제(엔진 문서 tts_speak — Windows · Linux(X11/Wayland)). BSD 계열은 Linux와 같은 길
const MARKUP_OS: Array[String] = ["Windows", "Linux", "FreeBSD", "NetBSD", "OpenBSD", "BSD"]
const _NAMED: Dictionary = {"amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'", "nbsp": " "}

var _available: bool = false
var _markup: bool = false
var _known: Dictionary = {}              # (BUG-0095) 언어 → 운영체제 음성 id(운영체제가 준 차례) — 지금 언어 것만(언어가 바뀌면 비움)
var _known_locale: String = ""           # 기억이 어느 언어 것인가
var _events: EventManager = null         # watch_settings로 듣는 설정 버스(없으면 읽어 주기 설정 변화로는 비우지 않음)
var _settings: SettingsService = null
var _read_aloud_seen: bool = false        # 마지막으로 본 accessibility.read_aloud
var _focus_window: Window = null          # (BUG-0101) watch_focus로 듣는 앱 창(포커스를 다시 얻으면 "음성 없음" 기억을 잊음)


func _init() -> void:
	_available = DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH) and bool(ProjectSettings.get_setting(TTS_SETTING, false))
	_markup = uses_markup(OS.get_name())


## 이 기기·설정에서 운영체제 음성을 쓸 수 있는가(진단 — 포트 계약 밖)
func is_available() -> bool:
	return _available


func list_voices(locale: String) -> PackedStringArray:
	var out: PackedStringArray = _known_voices(locale).duplicate()
	out.sort()
	return out


func speak(text: String, locale: String, volume: float) -> bool:
	var said: String = speech_text(text, _markup)
	if said.strip_edges().is_empty():
		return false
	var voices: PackedStringArray = _known_voices(locale)
	if voices.is_empty():
		return false
	var vol: int = clampi(roundi(clampf(volume, 0.0, 1.0) * 100.0), 0, 100)
	DisplayServer.tts_speak(said, voices[0], vol, 1.0, 1.0, 0, true)   # interrupt = 읽던 것을 끊고 새로(겹쳐 읽지 않음)
	return true


## (BUG-0083) 운영체제 이름(OS.get_name())이 글을 SSML로 해석할 수 있는 쪽인가
static func uses_markup(os_name: String) -> bool:
	return MARKUP_OS.has(os_name)


## (BUG-0083) 운영체제 음성에 넘길 글(순수 함수 — 시험이 직접 부른다). 차례:
## ① 엔티티 풀기 한 번(`&amp; &lt; &gt; &quot; &apos; &nbsp;` · `&#N;` · `&#xH;` — 푼 결과를 다시 풀지 않는다) ② 태그 꼴 `<이름…>`·`</…>`·`<!…>`·`<?…>` 지움
## (풀어서 생긴 태그 포함 — 글 속 「작다(<)」 같은 홑 글자는 남김) ③ 줄바꿈(\n — 화면 글 사이 쉼)은 남기고 \t·\r = 빈칸, 그 밖 제어 문자
## (U+0000–U+001F · U+007F · U+0080–U+009F) · 양방향 제어(U+202A–U+202E · U+2066–U+2069)는 지움 ④ 빈칸 겹침 하나로 · 앞뒤 공백 자름 ·
## MAX_TEXT_CHARS 상한 ⑤ markup = true면 남은 `&`·`<`·`>`를 `&amp;`·`&lt;`·`&gt;`로(SSML이 태그·엔티티로 읽지 않게)
static func speech_text(text: String, markup: bool) -> String:
	var t: String = _strip_tags(_decode_entities(text))
	var out := PackedStringArray()
	var last_space: bool = false
	for i: int in range(t.length()):
		var c: int = t.unicode_at(i)
		var ch: String = t.substr(i, 1)
		if c == 9 or c == 13 or c == 32:
			ch = " "
		elif c == 10:
			ch = "\n"
		elif c < 32 or (c >= 127 and c <= 159) or (c >= 0x202A and c <= 0x202E) or (c >= 0x2066 and c <= 0x2069):
			continue
		if ch == " ":
			if last_space:
				continue
			last_space = true
		else:
			last_space = false
		out.append(ch)
	var plain: String = "".join(out).strip_edges()
	if plain.length() > MAX_TEXT_CHARS:
		plain = plain.substr(0, MAX_TEXT_CHARS).strip_edges()
	if not markup:
		return plain
	return plain.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


static func _decode_entities(text: String) -> String:
	if not text.contains("&"):
		return text
	var out := PackedStringArray()
	var i: int = 0
	var n: int = text.length()
	while i < n:
		var c: String = text.substr(i, 1)
		if c == "&":
			var semi: int = text.find(";", i + 1)
			if semi > i + 1 and semi - i <= 12:
				var decoded: String = _entity(text.substr(i + 1, semi - i - 1))
				if not decoded.is_empty():
					out.append(decoded)
					i = semi + 1
					continue
		out.append(c)
		i += 1
	return "".join(out)


static func _entity(ent: String) -> String:
	if _NAMED.has(ent):
		return String(_NAMED[ent])
	if not ent.begins_with("#") or ent.length() < 2:
		return ""
	var digits: String = ent.substr(1)
	var code: int = -1
	if digits.begins_with("x") or digits.begins_with("X"):
		var hex: String = digits.substr(1)
		if not hex.is_empty() and hex.is_valid_hex_number(false):
			code = hex.hex_to_int()
	elif digits.is_valid_int():
		code = digits.to_int()
	if code <= 0 or code > 0x10FFFF or (code >= 0xD800 and code <= 0xDFFF):
		return ""
	return String.chr(code)


## 태그 꼴 지움: `<` 다음에 (`/`·`!`·`?` 하나) + 영문자로 시작하거나 `<!-`(주석)이고, 다음 `<` 전에 `>`로 닫히는 것 — 자리에 빈칸 하나
static func _strip_tags(text: String) -> String:
	if not text.contains("<"):
		return text
	var out := PackedStringArray()
	var i: int = 0
	var n: int = text.length()
	while i < n:
		if text.unicode_at(i) == 60:
			var j: int = i + 1
			var bang: bool = j < n and text.unicode_at(j) == 33
			if j < n and [47, 33, 63].has(text.unicode_at(j)):
				j += 1
			if j < n and (_is_letter(text.unicode_at(j)) or (bang and text.unicode_at(j) == 45)):
				var close: int = text.find(">", j)
				var reopen: int = text.find("<", j)
				if close >= 0 and (reopen < 0 or close < reopen):
					out.append(" ")
					i = close + 1
					continue
		out.append(text.substr(i, 1))
		i += 1
	return "".join(out)


static func _is_letter(c: int) -> bool:
	return (c >= 65 and c <= 90) or (c >= 97 and c <= 122)


func stop() -> void:
	if _available and DisplayServer.tts_is_speaking():
		DisplayServer.tts_stop()


func is_speaking() -> bool:
	return _available and DisplayServer.tts_is_speaking()


## (BUG-0095) 기억을 비운다 — 다음에 물을 때 운영체제에 다시 묻는다
func forget_voices() -> void:
	_known.clear()
	_known_locale = ""


## (BUG-0095) 설정 버스를 듣는다(조립 — CompositionRoot가 설정 서비스를 만든 뒤 부른다): accessibility.read_aloud 값이 바뀌면 기억을 비운다.
## 다시 부르면 앞의 구독은 끊는다. 메서드 Callable 구독(람다 금지 — EventManager §4.4). RefCounted라 끊기는 unwatch_settings · 앱 종료 때 버스 dispose
func watch_settings(events: EventManager, settings: SettingsService) -> void:
	unwatch_settings()
	if events == null or settings == null:
		return
	_events = events
	_settings = settings
	_read_aloud_seen = _read_aloud_on()
	_events.settings_changed.connect(_on_settings_changed)


func unwatch_settings() -> void:
	if _events != null and _events.settings_changed.is_connected(_on_settings_changed):
		_events.settings_changed.disconnect(_on_settings_changed)
	_events = null
	_settings = null


## (BUG-0101) "음성 없음"(빈 목록)으로 기억한 언어만 잊는다 — 다음에 물을 때 운영체제에 다시 묻는다. 음성이 있던 목록은 그대로(BUG-0095)
func forget_missing_voices() -> void:
	for loc: Variant in _known.keys():
		if PackedStringArray(_known[loc]).is_empty():
			_known.erase(loc)


## (BUG-0101) 앱 창을 듣는다(조립 — CompositionRoot가 앱 창을 준다): 창이 포커스를 다시 얻으면 forget_missing_voices(). 다시 부르면 앞 구독은 끊는다.
## 메서드 Callable 구독(람다 금지). 어댑터가 풀리면 엔진이 구독을 지운다
func watch_focus(window: Window) -> void:
	unwatch_focus()
	if window == null:
		return
	_focus_window = window
	window.focus_entered.connect(_on_focus_entered)


func unwatch_focus() -> void:
	if _focus_window != null and is_instance_valid(_focus_window) and _focus_window.focus_entered.is_connected(_on_focus_entered):
		_focus_window.focus_entered.disconnect(_on_focus_entered)
	_focus_window = null


func _on_focus_entered() -> void:
	forget_missing_voices()


func _on_settings_changed(section: StringName) -> void:
	if section != &"accessibility":
		return
	var on: bool = _read_aloud_on()
	if on != _read_aloud_seen:
		_read_aloud_seen = on
		forget_voices()


func _read_aloud_on() -> bool:
	return _settings != null and bool(_settings.get_settings().get_value("accessibility", "read_aloud"))


## (BUG-0095) 기억한 음성 목록 — 지금 기억과 다른 언어면 비우고 새로 묻는다(언어당 한 번)
func _known_voices(locale: String) -> PackedStringArray:
	if locale != _known_locale:
		_known.clear()
		_known_locale = locale
	if not _known.has(locale):
		_known[locale] = _voices(locale)
	return PackedStringArray(_known[locale])


## 그 언어("ko" · "en")의 운영체제 음성 id — 운영체제가 준 차례 그대로(쓸 수 없거나 언어가 비면 빈 목록). **운영체제에 묻는 유일한 자리**(BUG-0095 —
## 부르는 쪽은 _known_voices)
func _voices(locale: String) -> PackedStringArray:
	if not _available or locale.strip_edges().is_empty():
		return PackedStringArray()
	return DisplayServer.tts_get_voices_for_language(locale)
