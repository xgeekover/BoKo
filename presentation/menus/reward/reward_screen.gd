class_name RewardScreen
extends Control
## [P4 단계 0 스텁 — 구현 P4-R(단계 3)] 보상 화면 `reward`(UI_UX_SPEC §2.1 #7 · §6.12 · WF-09 — 모달).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3).
## args = {stage_id}. 값은 GameManager.get_last_result()·get_last_grant()(RESULT일 때 — ARCHITECTURE §5.14.2)를 그대로 보인다(다시 계산하지 않음)
## **UIManager 화면 표·SceneManager 경로에 아직 등록하지 않는다**(등록 = 그 화면 소유자가 시험과 같은 커밋 — PHASE4_PLAN 단계 1·3).

var _services: AppServices = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
