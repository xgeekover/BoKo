class_name FirstRunScreen
extends Control
## [P4 단계 0 스텁 — 구현 P4-U(단계 3)] 첫 실행(언어 → 별명) `first_run`(UI_UX_SPEC §2.1 #12 · §2.4 · WF-01).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3).
## args = {}. 별명은 ProgressionService.set_nickname으로만(OD-21 — 건너뛰기 기본). 끝 = GameManager.finish_first_run()(T4)
## **UIManager 화면 표·SceneManager 경로에 아직 등록하지 않는다**(등록 = 그 화면 소유자가 시험과 같은 커밋 — PHASE4_PLAN 단계 1·3).

var _services: AppServices = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
