class_name StageSelectScreen
extends Control
## [P4 단계 0 스텁 — 구현 P4-U(단계 3)] 스테이지 선택 `stage_select`(UI_UX_SPEC §2.1 #3 · WF-05).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3).
## args = {world_id}. 데이터 = StageManager.list_stage_cards(world_id) + WorldManager.check_enter(런타임 unavailable — Q-P4-2: StageManager에 WorldManager 의존을 더하지 않는다)
## **UIManager 화면 표·SceneManager 경로에 아직 등록하지 않는다**(등록 = 그 화면 소유자가 시험과 같은 커밋 — PHASE4_PLAN 단계 1·3).

var _services: AppServices = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
