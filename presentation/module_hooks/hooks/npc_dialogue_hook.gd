@abstract
class_name NpcDialogueHook
extends ModuleScriptHook
## NPC 대화 연출 훅(ARCHITECTURE §5.12.1 그대로 — 완성본, P4 단계 1 P4-S). world.json `npcs[].dialogue_hook`이 가리키는 모듈 스크립트가 상속한다.
## 대사 순서·내용(키)은 데이터(world.json)가 정하고, 훅은 표정·카메라·동작만 바꾼다. 실사용은 P6(Queen D-074 Q-P4-6) — P4는 견본 모듈로 시험.


func get_hook_kind() -> StringName:
	return &"npc_dialogue"


## 대사 한 줄을 보여 주기 직전.
@abstract func on_line(dialogue: DialogueFacade, line_index: int, line_key: String) -> void


func on_dialogue_finished(_dialogue: DialogueFacade) -> void:
	pass
