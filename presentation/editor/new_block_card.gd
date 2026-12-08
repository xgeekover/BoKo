class_name NewBlockCard
extends Control
## [P4 단계 0 스텁 — 구현 P4-R(단계 3)] 새 블록 카드 `new_block_card`(UI_UX_SPEC §2.1 #16 · §5.9 · WF-08 — 퍼즐 위 모달).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3).
## args = 퍼즐 화면이 정한다(제안 {block_id, stage_id} — PHASE4_NOTES_S CR-S5). 문장 = 스테이지 맥락 키 <module>.stage.<local>.new_block이
## 있으면 그것, 없으면 Core 블록 description_key(DATA_MODEL §3.2 — Q-P4-17). 한 번만 = ProgressionService.mark_seen(&"block", id)
## **UIManager 화면 표·SceneManager 경로에 아직 등록하지 않는다**(등록 = 그 화면 소유자가 시험과 같은 커밋 — PHASE4_PLAN 단계 1·3).

var _services: AppServices = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
