class_name EventManager
extends RefCounted
## [시그니처 골격 — 구현 P1-C] 교차 관심사 알림 전용 버스(ARCHITECTURE §4.4 표가 정본, §5.14.9, ADR-0009).
## 보내는 쪽은 `events.<신호>.emit(…)`. 새 신호 = §4.4·ADR-0009 개정.
signal locale_changed(locale: String)
signal settings_changed(section: StringName)
signal progress_changed(change: ProgressChange)
signal reward_granted(grant: RewardGrant)
signal achievement_unlocked(achievement_id: StringName)
signal module_report_ready(report: ModuleLoadReport)
signal save_failed(error: BokoError)
signal toast_requested(key: String, args: Dictionary)


func connection_count() -> int:    # 위 신호 8개의 연결 수 합 — LK-T03. [골격: P1-C 구현]
	return 0


func dispose() -> void:            # 앱 종료: 모든 연결 끊기. [골격: P1-C 구현]
	pass
