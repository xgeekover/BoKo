extends RefCounted
## [자동 대리 점검 P6 — class_name 없음, preload로 쓴다] (P6-I0 — PHASE6_STEP15_BRIEF §3 19) 대리 점검이 셸 서비스에 끼우는 **도구 시계 · 도구 음성**.
## 게임 코드는 고치지 않는다 — 점검 도구가 실행 중 AppServices의 두 칸(clock · speech)을 이 대역으로 바꾼다(그 칸을 매번 읽는 쪽만 영향:
## 쉬어 가기 시계(BreakReminderClock — `_services.clock`을 poll마다 읽음) · 🔊 단추(SpeakButton — 붙을 때 `_services.speech`)).
## SkipClock = 실제 시계 + 건너뛴 시간(대본 걸음 time_skip — "쉬어 가기 20분"을 기다리지 않고). LogSpeech = 운영체제 음성 대신 읽을 문장을 적는다
## (창 실행에서 소리가 나지 않게 · 무엇을 읽으려 했는지 대조). 이름은 시험 대역 접두(Fake·Recording …)를 쓰지 않는다(그 접두 = tests/support 전용).


class SkipClock:
	extends ClockPort
	var base: ClockPort = null
	var skipped_ms: int = 0

	func _init(real: ClockPort) -> void:
		base = real

	func now_msec() -> int:
		return (base.now_msec() if base != null else Time.get_ticks_msec()) + skipped_ms

	func unix_now() -> int:
		return (base.unix_now() if base != null else int(Time.get_unix_time_from_system())) + skipped_ms / 1000

	func skip_minutes(minutes: float) -> void:
		skipped_ms += int(minutes * 60000.0)


class LogSpeech:
	extends SpeechPort
	var said: Array[Dictionary] = []          # {"text", "locale", "volume"}
	var _speaking: bool = false

	func list_voices(locale: String) -> PackedStringArray:
		return PackedStringArray(["playcheck." + locale]) if locale in ["ko", "en"] else PackedStringArray()

	func speak(text: String, locale: String, volume: float) -> bool:
		if text.strip_edges().is_empty():
			return false
		said.append({"text": text, "locale": locale, "volume": snappedf(volume, 0.01)})
		_speaking = false        # 바로 끝난 것으로(운영체제 음성 없음 — 단추가 「멈추기」 모양에 머물지 않게)
		return true

	func stop() -> void:
		_speaking = false

	func is_speaking() -> bool:
		return _speaking


## 셸 서비스(Object — AppServices)의 clock · speech를 도구 것으로. → {"clock": SkipClock, "speech": LogSpeech}(이미 끼웠으면 그것)
static func install(svc: Object) -> Dictionary:
	if svc == null:
		return {}
	var clock: Variant = svc.get(&"clock")
	var sc: SkipClock = clock as SkipClock if clock is SkipClock else SkipClock.new(clock as ClockPort)
	svc.set(&"clock", sc)
	var sp: Variant = svc.get(&"speech")
	var ls: LogSpeech = sp as LogSpeech if sp is LogSpeech else LogSpeech.new()
	svc.set(&"speech", ls)
	return {"clock": sc, "speech": ls}
