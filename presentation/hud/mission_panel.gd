class_name MissionPanel
extends Control
## [P4 단계 0 스텁 — 구현 P4-R(단계 3)] 미션 패널 `mission_panel`(UI_UX_SPEC §2.1 #5 · WF-07 — 탐험·퍼즐 공용 모달).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3).
## args = {offer: MissionOffer, mode: &"offer" | &"review", stage_id: StringName}(offer = 허브·스테이지 선택의 「시작!」, review = 퍼즐 📜 다시 보기).
## 진행은 MissionService.accept·GameManager.enter_stage로만 바꾼다(R-19)
## **UIManager 화면 표·SceneManager 경로에 아직 등록하지 않는다**(등록 = 그 화면 소유자가 시험과 같은 커밋 — PHASE4_PLAN 단계 1·3).

var _services: AppServices = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
