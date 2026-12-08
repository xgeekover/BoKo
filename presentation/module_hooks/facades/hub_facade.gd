@abstract
class_name HubFacade
extends RefCounted
## 허브 씬에 대한 제한된 창구(ARCHITECTURE §5.12.2 그대로 — 완성본, P4 단계 1 P4-S). 구현(HubFacadeImpl)은 presentation/hook_host/(P4-H).
## Node 참조를 돌려주지 않는다. 무효 뒤 모든 호출은 false/기본값. 사용량 상한(H-5): schedule 대기 32개·최소 간격 0.05 s, spawn_effect 동시 16개,
## show_bubble 대기열 8개, 자기 메서드가 아닌 Callable 거부 — 넘으면 그 호출만 무시(HOOK_FACADE_REJECTED 경고).
## 이 파사드에 **없는 것**(의도): 파일·저장·보상·진행·스테이지/보드·씬 전환·다른 모듈·Core 서비스·네트워크·Node 참조.
@abstract func is_valid() -> bool
@abstract func has_marker(marker: StringName) -> bool
@abstract func get_marker_position(marker: StringName) -> Vector3
@abstract func set_marker_visible(marker: StringName, visible: bool) -> bool
## 모듈 씬 안 AnimationPlayer(스크립트 없는 리소스)를 노드 이름·애니메이션 이름으로 재생
@abstract func play_scene_animation(player_node: StringName, animation: StringName) -> bool
## Core 효과 키(core.fx.*)만, 마커 위치에
@abstract func spawn_effect(effect_key: StringName, at_marker: StringName) -> bool
## Core 소리 키(core.sfx.*) 또는 이 모듈 assets/ 상대 경로
@abstract func play_sfx(sound_ref: StringName) -> bool
@abstract func show_bubble(speaker: StringName, loc_key: String, args: Dictionary = {}) -> bool
## Core 소유 타이머. 무효화 때 취소. callback은 이 훅 객체 자신의 메서드여야 한다(아니면 거부)
@abstract func schedule(seconds: float, callback: Callable) -> bool
