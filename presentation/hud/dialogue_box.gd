class_name DialogueBox
extends Control
## [P4 단계 0 스텁 — 구현 P4-H(단계 3)] NPC 대화 상자 `dialogue`(UI_UX_SPEC §2.1 #15 · WF-04).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3).
## args = {npc_id, line_keys: PackedStringArray, mission_id}(mission_id 없으면 &"" — 잡담). 줄마다 HookHost.run_dialogue_line(대화 연출 훅 실사용은 P6 — Q-P4-6)
## **UIManager 화면 표·SceneManager 경로에 아직 등록하지 않는다**(등록 = 그 화면 소유자가 시험과 같은 커밋 — PHASE4_PLAN 단계 1·3).

var _services: AppServices = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
