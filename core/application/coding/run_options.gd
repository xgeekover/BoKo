class_name RunOptions
extends RefCounted
## 실행 옵션(ARCHITECTURE §5.11) — 값 객체(P3 구현: 목표 판정 방식 goal_evaluate = on_program_end | on_goals_met, CE §6.6 EC-G1·G4).
var goal_evaluate: StringName = &"on_program_end"
