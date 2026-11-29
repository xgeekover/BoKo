class_name EventManager
extends RefCounted
## 교차 관심사 알림 전용 버스(ARCHITECTURE §4.4 표가 정본, §5.14.9, ADR-0009). 보내는 쪽은 `events.<신호>.emit(…)`.
## 새 신호 = §4.4·ADR-0009 개정. 문자열 이름으로 아무 이벤트나 보내는 범용 emit은 두지 않는다.
##
## 구독 규칙(§4.4, REQ-ARCH-024 "씬 해제 뒤 남은 구독 0"):
## - Node는 자기 **메서드 Callable**로만 구독한다(`events.locale_changed.connect(_on_locale_changed)`) — 대상이 해제되면
##   엔진이 연결을 끊는다. **람다 구독 금지** — LK-T10 실측(4.7.2, tests/unit/application/event/test_event_manager.gd):
##   메서드 Callable·self를 쓰는 람다는 객체 해제 때 끊기지만, self를 쓰지 않는 람다·바깥에서 만든 람다(객체를 붙잡음)·
##   RefCounted 안 람다는 해제 뒤에도 **연결이 남는다**(붙잡은 객체가 해제된 람다를 부르면 엔진 오류) — PHASE1_NOTES_C N-C07.
## - RefCounted 구독자는 자기 dispose()에서 직접 끊는다.
## - EV-1: 중계되는 사실(locale_changed·settings_changed·save_failed·module_report_ready)의 원본 서비스 신호는
##   application 안 구독자 전용, presentation은 이 버스만 구독한다.
## - 인수는 값 객체 또는 복사본(받는 쪽이 고쳐도 보낸 쪽 상태가 바뀌지 않게) — 보내는 쪽 책임.

signal locale_changed(locale: String)
signal settings_changed(section: StringName)
signal progress_changed(change: ProgressChange)
signal reward_granted(grant: RewardGrant)
signal achievement_unlocked(achievement_id: StringName)
signal module_report_ready(report: ModuleLoadReport)
signal save_failed(error: BokoError)
signal toast_requested(key: String, args: Dictionary)

## §4.4 표의 신호 이름 — 이 목록 밖의 신호를 더하면 EM 테스트가 실패한다(새 신호 = 계약 변경).
const SIGNAL_NAMES: Array[StringName] = [&"locale_changed", &"settings_changed", &"progress_changed", &"reward_granted",
		&"achievement_unlocked", &"module_report_ready", &"save_failed", &"toast_requested"]


func _signals() -> Array[Signal]:
	return [locale_changed, settings_changed, progress_changed, reward_granted, achievement_unlocked, module_report_ready,
			save_failed, toast_requested]


## 위 신호 8개의 연결 수 합 — LK-T03 "화면을 열고 닫은 뒤 그대로".
func connection_count() -> int:
	var n: int = 0
	for s: Signal in _signals():
		n += s.get_connections().size()
	return n


## 신호별 연결 수(진단·테스트용 보조 — 계약 밖, N-C06). 키 = 신호 이름.
func connection_counts() -> Dictionary:
	var out: Dictionary = {}
	var sigs: Array[Signal] = _signals()
	for i: int in range(sigs.size()):
		out[SIGNAL_NAMES[i]] = sigs[i].get_connections().size()
	return out


## 앱 종료: 모든 연결 끊기. 두 번 불러도 안전.
func dispose() -> void:
	for s: Signal in _signals():
		for c: Dictionary in s.get_connections():
			var callable: Callable = c["callable"]
			if s.is_connected(callable):
				s.disconnect(callable)
