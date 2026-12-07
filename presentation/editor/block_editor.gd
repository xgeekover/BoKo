class_name BlockEditor
extends Control
## [P3 단계 0 스텁 — 구현 P3-F] 블록 편집기(ARCHITECTURE §3.2, UI_UX_SPEC §5). 편집 연산은 ProgramModel에 맡기고(§5.13 첫 두 줄 —
## 신호가 아니라 ProgramModel·BlockRegistry 호출), 실행은 직접 부르지 않고 의도 신호만 낸다 — 화면 루트(CodingEditorScreen)가
## ExecutionController로 중계한다(REQ-BLOCK-040, UI_UX_SPEC §5.13).
## 신호 이름 = UI_UX_SPEC §5.13 + PHASE3_PLAN(instant_requested·record_toggled — CODING_ENGINE §11 "▶ 해 보기"·§11.4 "● 기록하기").
## 인수 타입 중 정본에 없는 것(instant_requested·record_toggled·highlight·show_run_counts)은 PHASE3_NOTES_S "계약 변경 요청" CR-10.

## 편집 → 초안 저장 디바운스(StageManager — UI_UX_SPEC §5.13)
signal program_changed()
signal run_requested()
signal step_requested()
signal stop_requested()
signal reset_requested()
signal restart_requested()
## "▶ 해 보기"(즉시 실행 — 블록 하나로 만든 프로그램, CODING_ENGINE IX-1)
signal instant_requested(program: ProgramModel)
## "● 기록하기" 토글(CODING_ENGINE §11.4)
signal record_toggled(enabled: bool)


func bind(_program: ProgramModel, _registry: BlockRegistry, _palette: PaletteSpec, _limits: ExecutionLimits) -> void:
	pass


## 실행 중 편집 잠금(CODING_ENGINE §3.5 — UI_UX_SPEC §6.6)
func set_locked(_locked: bool) -> void:
	pass


## 현재 실행 중인 블록 강조(UI_UX_SPEC §6.2 — 컨트롤러 node_entered의 node_id = statement_id)
func highlight(_node_id: String) -> void:
	pass


## 블록 배지: 마지막 실행 번호·횟수(UI_UX_SPEC §6.3 — ExecutionDebugger.get_block_run_counts()의 값)
func show_run_counts(_counts: Dictionary) -> void:
	pass
