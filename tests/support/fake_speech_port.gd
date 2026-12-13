class_name FakeSpeechPort
extends SpeechPort
## [테스트 대역 — tests/support 전용] SpeechPort 대역(ARCHITECTURE §5.8.1 "시험 대역" · TEST_PLAN IT-LO-09 — P6-AX가 실물 어댑터와 함께 만든다).
## 로케일별 음성 목록을 주입하고 모든 호출을 기록한다. 실제 운영체제 음성은 내지 않는다(소리 0 · 네트워크 0).
## 읽는 중 상태: speak가 true를 돌려주면 읽는 중이 되고, stop() 또는 finish()(운영체제가 다 읽은 것 흉내)로 끝난다.

## 로케일("ko" · "en" …) → 음성 id 목록. 없는 로케일 = 음성 0
var voices: Dictionary = {}
var speaking: bool = false

## 기록
var list_calls: PackedStringArray = PackedStringArray()   # list_voices에 받은 로케일(차례대로)
var speak_calls: Array[Dictionary] = []                   # 받아들인 말하기 {text, locale, volume}(음성 없음·빈 문장은 rejected_calls)
var rejected_calls: Array[Dictionary] = []                # false로 돌려준 말하기 {text, locale, volume}
var stop_calls: int = 0                                   # stop() 부른 수(읽는 것이 없었어도 센다)


## 음성 주입 꼴: {"ko": ["ko.voice.a"], "en": ["en.voice.a"]}
static func with_voices(by_locale: Dictionary) -> FakeSpeechPort:
	var f := FakeSpeechPort.new()
	for loc: Variant in by_locale.keys():
		f.voices[String(loc)] = PackedStringArray(by_locale[loc])
	return f


func list_voices(locale: String) -> PackedStringArray:
	list_calls.append(locale)
	var out: PackedStringArray = PackedStringArray(voices.get(locale, PackedStringArray())).duplicate()
	out.sort()
	return out


func speak(text: String, locale: String, volume: float) -> bool:
	var entry: Dictionary = {"text": text, "locale": locale, "volume": volume}
	if text.strip_edges().is_empty() or PackedStringArray(voices.get(locale, PackedStringArray())).is_empty():
		rejected_calls.append(entry)
		return false
	speak_calls.append(entry)
	speaking = true
	return true


func stop() -> void:
	stop_calls += 1
	speaking = false


func is_speaking() -> bool:
	return speaking


## 운영체제가 다 읽은 것 흉내(stop을 세지 않는다)
func finish() -> void:
	speaking = false


func clear_calls() -> void:
	list_calls.clear()
	speak_calls.clear()
	rejected_calls.clear()
	stop_calls = 0
