class_name HubProgressView
extends RefCounted
## 허브 훅에 넘기는 읽기 전용 진행 값(ARCHITECTURE §5.12.1 그대로 — 완성본, P4 단계 1 P4-S). 값만, 메서드 없음.
## 채우는 쪽 = HookHost(P4-H)가 ProgressionService·MissionService 질의로 만든 사본 — 훅이 고쳐도 진행에 영향이 없다.
var world_id: StringName = &""
var world_completed: bool = false
var stages_completed: int = 0
var stages_total: int = 0
var missions_completed: PackedStringArray = PackedStringArray()
