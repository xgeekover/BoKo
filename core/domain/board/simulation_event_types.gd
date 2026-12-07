class_name SimulationEventTypes
extends RefCounted
## 시뮬레이션 이벤트 종류(DATA_MODEL §10.3 — 16개가 전부). 명령별 순서 정본 = CODING_ENGINE §8.8.

const ACTOR_MOVED: StringName = &"actor_moved"
const ACTOR_TURNED: StringName = &"actor_turned"
const ACTOR_JUMPED: StringName = &"actor_jumped"
const ACTOR_BLOCKED: StringName = &"actor_blocked"
const ACTOR_FELL: StringName = &"actor_fell"
const ACTOR_WAITED: StringName = &"actor_waited"
const ACTOR_CONVEYED: StringName = &"actor_conveyed"
const OUT_OF_FUEL: StringName = &"out_of_fuel"
const ITEM_COLLECTED: StringName = &"item_collected"
const ITEM_USED: StringName = &"item_used"
const ITEM_DELIVERED: StringName = &"item_delivered"
const ENTITY_STATE_CHANGED: StringName = &"entity_state_changed"
const INTERACTED_NOTHING: StringName = &"interacted_nothing"
const NPC_SPOKE: StringName = &"npc_spoke"
const RESOURCE_CHANGED: StringName = &"resource_changed"
const GOAL_PROGRESS: StringName = &"goal_progress"

const ALL: Array[StringName] = [&"actor_moved", &"actor_turned", &"actor_jumped", &"actor_blocked", &"actor_fell",
		&"actor_waited", &"actor_conveyed", &"out_of_fuel", &"item_collected", &"item_used", &"item_delivered",
		&"entity_state_changed", &"interacted_nothing", &"npc_spoke", &"resource_changed", &"goal_progress"]

## 종류별 필드 중 Cell인 것(to_dict = [x, z], from_dict = Vector2i)
const CELL_FIELDS: Array[String] = ["from", "to", "at", "into", "cell", "cell_checked"]


static func is_known(type: StringName) -> bool:
	return ALL.has(type)
