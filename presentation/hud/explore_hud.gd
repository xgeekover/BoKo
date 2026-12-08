class_name ExploreHud
extends Control
## [P4 단계 0 스텁 — 구현 P4-H(단계 3)] 탐험 HUD `explore_hud`(UI_UX_SPEC §2.1 #14 · WF-04 — 화면 ID는 Route HUB와 겹치지 않게 Queen D-074 단계 0 목록 4로 `hub` → `explore_hud`).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3).
## args = {world_id}
## **UIManager 화면 표·SceneManager 경로에 아직 등록하지 않는다**(등록 = 그 화면 소유자가 시험과 같은 커밋 — PHASE4_PLAN 단계 1·3).

var _services: AppServices = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
