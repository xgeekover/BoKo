class_name BoardOverlay
extends Control
## [P3 단계 0 스텁 — 구현 P3-V] 퍼즐 3D 위 UI(ARCHITECTURE §7.2 — BoardFrame 전체를 덮는 Control): 실패 패널(UI_UX_SPEC §6.8)·
## 경고 말풍선(§6.9)·한 단계 정보(§6.4)·성공·둘러보기 배너(§6.11·§5.9)·힌트 카드·카메라 버튼·발자국·박자 칩.
## 시그니처 = ARCHITECTURE v0.9.6 §7.2(Queen D-057 CR-11).


## 종료 실패 — 실패 패널(UI_UX_SPEC §6.8)
func show_failure(_explanation: FailureExplanation) -> void:
	pass


## 비종료 경고 — 보드 위 짧은 말풍선(UI_UX_SPEC §6.9, D-032)
func show_warning(_explanation: FailureExplanation) -> void:
	pass


## 한 단계 실행 정보(UI_UX_SPEC §6.4, CODING_ENGINE §9.4)
func show_step_info(_info: StepInfo) -> void:
	pass


## 배너(성공 "해냈어!"·즉시 실행 "길을 찾았어!")
func show_banner(_message_key: String) -> void:
	pass


func clear() -> void:
	pass
