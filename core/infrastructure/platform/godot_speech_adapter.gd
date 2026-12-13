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

const TTS_SETTING: String = "audio/general/text_to_speech"
## 한 번에 넘기는 글 상한(글자) — 화면 글 몇 개(이름 + 설명 + 도움말)를 잇는 크기보다 넉넉히
const MAX_TEXT_CHARS: int = 2000
## 글을 SSML(XML)로 해석할 수 있는 운영체제(엔진 문서 tts_speak — Windows · Linux(X11/Wayland)). BSD 계열은 Linux와 같은 길
const MARKUP_OS: Array[String] = ["Windows", "Linux", "FreeBSD", "NetBSD", "OpenBSD", "BSD"]
const _NAMED: Dictionary = {"amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'", "nbsp": " "}

var _available: bool = false
var _markup: bool = false


func _init() -> void:
	_available = DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH) and bool(ProjectSettings.get_setting(TTS_SETTING, false))
	_markup = uses_markup(OS.get_name())


## 이 기기·설정에서 운영체제 음성을 쓸 수 있는가(진단 — 포트 계약 밖)
func is_available() -> bool:
	return _available


func list_voices(locale: String) -> PackedStringArray:
	var out: PackedStringArray = _voices(locale).duplicate()
	out.sort()
	return out


func speak(text: String, locale: String, volume: float) -> bool:
	var said: String = speech_text(text, _markup)
	if said.strip_edges().is_empty():
		return false
	var voices: PackedStringArray = _voices(locale)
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


## 그 언어("ko" · "en")의 운영체제 음성 id — 운영체제가 준 차례 그대로(쓸 수 없거나 언어가 비면 빈 목록)
func _voices(locale: String) -> PackedStringArray:
	if not _available or locale.strip_edges().is_empty():
		return PackedStringArray()
	return DisplayServer.tts_get_voices_for_language(locale)
