class_name CutsceneOverlay
extends Control
## [P4 단계 0 스텁 — 구현 P4-H(단계 3)] 컷신 자막·건너뛰기 띠 `cutscene`(UI_UX_SPEC §2.1 #20 · §2.4 · WF-01 §3).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3).
## args = {world_id, script_id, context: CutsceneContext}. 훅이 없거나 실패하면 Core 기본 그림 카드 + 자막 키 차례(Q-P4-9 — 실패 경로 전용)
## **UIManager 화면 표·SceneManager 경로에 아직 등록하지 않는다**(등록 = 그 화면 소유자가 시험과 같은 커밋 — PHASE4_PLAN 단계 1·3).

var _services: AppServices = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
