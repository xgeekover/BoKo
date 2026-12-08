@abstract
class_name DialogueFacade
extends RefCounted
## NPC 대화 연출에 대한 제한된 창구(ARCHITECTURE §5.12.2 그대로 — 완성본, P4 단계 1 P4-S). 구현(DialogueFacadeImpl)은 presentation/hook_host/(P4-H).
@abstract func is_valid() -> bool
## emote 목록 = core/data/presentation/presets.json "emote"(DATA_MODEL §7.12 — WF-04의 8종). 모르는 값은 neutral + 경고.
## sad·worried는 아이의 실패에 반응해 쓰지 않는다(D-026).
@abstract func set_emote(actor: StringName, emote: StringName) -> bool
@abstract func focus_camera(actor: StringName) -> bool
@abstract func play_actor_state(actor: StringName, state: StringName) -> bool
