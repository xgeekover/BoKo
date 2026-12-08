class_name CutsceneContext
extends RefCounted
## [P4 단계 0 — ARCHITECTURE §5.12.1 읽기 전용 값 그대로(HookHost.run_cutscene 인수 타입이라 먼저 둔다)] 값만, 메서드 없음.
var cutscene_id: StringName = &""      # manifest scripts[].script_id
var trigger: StringName = &""          # &"world_intro" | &"mission_intro" | &"mission_outro" | &"world_complete"
var mission_id: StringName = &""       # 없으면 &""
