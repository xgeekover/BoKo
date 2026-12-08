class_name CutsceneContext
extends RefCounted
## 컷신 훅에 넘기는 읽기 전용 값(ARCHITECTURE §5.12.1 그대로 — 완성본, P4 단계 1 P4-S). 값만, 메서드 없음.
var cutscene_id: StringName = &""      # manifest scripts[].script_id
var trigger: StringName = &""          # &"world_intro" | &"mission_intro" | &"mission_outro" | &"world_complete"
var mission_id: StringName = &""       # 없으면 &""
