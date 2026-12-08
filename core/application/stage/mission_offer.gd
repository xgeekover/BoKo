class_name MissionOffer
extends RefCounted
## [P4 단계 0 — 값 객체 필드(Queen D-074 단계 0 목록 3), 채우는 쪽 = MissionService.get_offer(P4-A)] NPC 하나가 지금 줄 미션의 읽기 모델 —
## 허브 대화 상자·미션 패널(WF-07 "미션·다음 스테이지·상태")이 이것만 받는다. 만든 뒤 고치지 않는다.

const STATES: Array[StringName] = [&"none", &"locked", &"available", &"accepted", &"completed"]

var npc_id: StringName = &""
var mission: MissionDefinition = null       # 줄 미션(없으면 null — 잡담만, state = none)
var state: StringName = &"none"             # STATES — DATA_MODEL §8.3 미션 상태 기계 + none
var next_stage_id: StringName = &""         # 「시작!」이 열 스테이지(진행 중이면 다음 미완료, 완료면 다시 할 첫 스테이지). 없으면 &""
var unlock: UnlockStatus = null             # state = locked일 때 남은 조건(안내) — 그 밖 null
