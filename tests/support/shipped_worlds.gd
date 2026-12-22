extends RefCounted
## 출시 섬 넷(BUG-0140 · 창 게이트 zybq PR1). **개수를 세는 시험은 이 목록으로 센다** — `modules/`에 섬을 하나 더 끼워도(CI PR 리허설의 sky_garden) 기존 시험 결과가
## 바뀌지 않아야 하기 때문이다(MODULE_SYSTEM §10.3 G-3). 모든 섬에 맞아야 하는 규칙은 끼운 섬에도 그대로 검사하고, 셈 · 실측 상한 · 출시 저장이 여는 섬만 여기로 좁힌다.

const IDS: Array[StringName] = [&"adventure_island", &"robo_factory", &"mystery_forest", &"space_adventure"]
const STAGES: int = 44


static func has(world_id: StringName) -> bool:
	return IDS.has(world_id)


## 스테이지 ID("<섬>.<스테이지>")가 출시 섬의 것인가
static func has_stage(stage_id: StringName) -> bool:
	return IDS.has(StringName(String(stage_id).get_slice(".", 0)))
