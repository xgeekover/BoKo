class_name WorldMapScreen
extends Control
## [P4 단계 0 스텁 — 구현 P4-U(단계 3)] 월드 선택(월드맵) `world_map`(UI_UX_SPEC §2.1 #2 · WF-03).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3).
## args = {}(ARCHITECTURE §5.14.3 WORLD_MAP 행). 3D 절차 섬(메뉴 배경 자산 재사용)·**등록된 월드만** 그린다(미등록 자리 표시 없음 — Queen D-074 Q-P4-8).
## 데이터 = WorldManager.list_world_cards()
## **UIManager 화면 표·SceneManager 경로에 아직 등록하지 않는다**(등록 = 그 화면 소유자가 시험과 같은 커밋 — PHASE4_PLAN 단계 1·3).

var _services: AppServices = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
