class_name CoachOverlay
extends Control
## [P4 단계 0 스텁 — 구현 P4-R(단계 3)] 코치 마크 `coach`(UI_UX_SPEC §2.1 #16 · §5.12 · WF-08 — 퍼즐 위 오버레이).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3).
## args = {stage_id}(Queen D-075 CR-S5 — 단계 목록은 StageDefinition.tutorial_steps(). 퍼즐 화면이 직접 띄우는 오버레이라 P4-R이 더할 수 있다).
## 튜토리얼이 실행 끝을 기다리는 동안은 실패 패널을 띄우지 않는다(Q-P4-16 — UI_UX_SPEC §5.12)
## **UIManager 화면 표·SceneManager 경로에 아직 등록하지 않는다**(등록 = 그 화면 소유자가 시험과 같은 커밋 — PHASE4_PLAN 단계 1·3).

var _services: AppServices = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
