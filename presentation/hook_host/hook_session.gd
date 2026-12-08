class_name HookSession
extends RefCounted
## HookHost가 훅 하나를 부르는 동안의 상태(P4-H — 정본에 없는 내부 값 객체, ARCHITECTURE §5.12.4 HookHost 구현 보조).
## 파사드 구현(HubFacadeImpl·CutsceneFacadeImpl·DialogueFacadeImpl)이 이것을 통해 HookHost에 예약·거부·효과를 맡긴다.
## valid == false가 되면(허브 떠남·컷신 끝·건너뛰기·훅 끔) 그 파사드의 모든 호출은 false/기본값이고 예약은 모두 취소된다.

const KIND_HUB: StringName = &"hub_presentation"
const KIND_CUTSCENE: StringName = &"cutscene"
const KIND_DIALOGUE: StringName = &"npc_dialogue"

var kind: StringName = &""
var script_id: StringName = &""
var module_id: StringName = &""
var module_root: String = ""
var hook: ModuleScriptHook = null          # 훅이 없으면(대체 연출) null
var facade: RefCounted = null
var valid: bool = true
var started_ms: int = 0                    # HookHost 시간(일시정지 뺀 시계) — 컷신 60 s 제한
var pending: int = 0                       # 이 세션의 예약 대기 수(H-5 상한 32)
var effects: Array[Node] = []              # spawn_effect로 만든 효과(살아 있는 수 = H-5 동시 16)
var bubbles: int = 0                       # show_bubble 대기열(H-5 상한 8)
var context: CutsceneContext = null
var fallback: bool = false                 # 컷신 대체(그림 카드 + 자막 키 차례 — Q-P4-9)
var fallback_keys: PackedStringArray = PackedStringArray()
var fallback_index: int = -1
var moved: Dictionary = {}                 # 컷신이 옮긴 배우 Node3D → 원래 Transform3D(끝나면 되돌린다)
var temp_actors: Array[Node] = []          # 컷신 동안만 Core가 만든 배우(core.rig.* — Q-P4-18)
var tweens: Array[Tween] = []              # 배우 이동 트윈(끝나면 멈춘다)
var world_id: StringName = &""
var npc_id: StringName = &""


func alive_effects() -> int:
	var n: int = 0
	var keep: Array[Node] = []
	for e: Node in effects:
		if is_instance_valid(e) and not e.is_queued_for_deletion():
			n += 1
			keep.append(e)
	effects = keep
	return n
