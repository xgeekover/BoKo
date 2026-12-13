class_name GodotSpeechAdapter
extends SpeechPort
## SpeechPort 실구현(ARCHITECTURE §5.8.1 SP-1~SP-5 · ADR-0025 · REQ-UI-809 — P6-AX). **운영체제 음성(`DisplayServer.tts_*`)은 이 폴더 안에서만**(R-16).
## 네트워크 0(SP-3): 운영체제 안 음성만 쓴다 — HTTP·소켓 클래스를 쓰지 않는다(클라우드 음성 금지).
## 쓸 수 있는가 = 표시 서버가 TTS 기능을 가졌고(`FEATURE_TEXT_TO_SPEECH` — headless 표시 서버는 없음) 프로젝트 설정 `audio/general/text_to_speech`가
##   켜져 있을 때(SP-4 — 꺼져 있으면 엔진이 tts_* 호출마다 오류를 낸다). 쓸 수 없으면 목록 = 빈 목록(→ 🔊 단추·설정 항목 숨김, 오류 아님 — SP-1) ·
##   말하기 = false · 멈추기 = 아무 일 없음 · 읽는 중 = false. 엔진 TTS를 한 번도 부르지 않는다(경고·오류 0 — headless 시험·CI).
## 음성 고르기: 그 언어의 운영체제 음성 목록 **첫째**(운영체제가 준 차례 — 보통 기본 음성이 앞). list_voices는 정렬한 사본(계약 — 결정적 비교).
## 음량: 0.0~1.0 → 엔진 0~100(SP-5 — 운영체제 음성은 오디오 버스를 거치지 않는다). 높이·빠르기 = 엔진 기본 1.0.

const TTS_SETTING: String = "audio/general/text_to_speech"

var _available: bool = false


func _init() -> void:
	_available = DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH) and bool(ProjectSettings.get_setting(TTS_SETTING, false))


## 이 기기·설정에서 운영체제 음성을 쓸 수 있는가(진단 — 포트 계약 밖)
func is_available() -> bool:
	return _available


func list_voices(locale: String) -> PackedStringArray:
	var out: PackedStringArray = _voices(locale).duplicate()
	out.sort()
	return out


func speak(text: String, locale: String, volume: float) -> bool:
	if text.strip_edges().is_empty():
		return false
	var voices: PackedStringArray = _voices(locale)
	if voices.is_empty():
		return false
	var vol: int = clampi(roundi(clampf(volume, 0.0, 1.0) * 100.0), 0, 100)
	DisplayServer.tts_speak(text, voices[0], vol, 1.0, 1.0, 0, true)   # interrupt = 읽던 것을 끊고 새로(겹쳐 읽지 않음)
	return true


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
