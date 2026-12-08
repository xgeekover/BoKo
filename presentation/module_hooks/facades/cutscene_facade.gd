@abstract
class_name CutsceneFacade
extends RefCounted
## 컷신에 대한 제한된 창구(ARCHITECTURE §5.12.2 그대로 — 완성본, P4 단계 1 P4-S). 구현(CutsceneFacadeImpl)은 presentation/hook_host/(P4-H).
## 무효 뒤(건너뛰기·끝·강제 종료) 모든 호출은 false/기본값. 사용량 상한 = HubFacade와 같다(H-5).
@abstract func is_valid() -> bool
@abstract func move_camera_to(marker: StringName, duration_sec: float) -> bool
## actor = &"boko" · npc_id · Core 리그 키 core.rig.*(Queen D-074 Q-P4-18 — world.json npcs에 없는 컷신 배우: 컷신 동안만 Core가 만들고
## 끝나면 지운다), state ∈ CharacterRig.STATES (ARCHITECTURE §9)
@abstract func play_actor_state(actor: StringName, state: StringName) -> bool
@abstract func move_actor_to(actor: StringName, marker: StringName, duration_sec: float) -> bool
@abstract func show_line(speaker: StringName, loc_key: String, args: Dictionary = {}) -> bool
@abstract func fade(to_black: bool, duration_sec: float) -> bool
@abstract func schedule(seconds: float, callback: Callable) -> bool
@abstract func finish() -> void
