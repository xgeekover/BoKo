class_name WorldCard
extends RefCounted
## 월드 선택 화면 읽기 모델(MODULE_SYSTEM §5.5, ARCHITECTURE §13.0 "P1 골격 실제 · P4 확장"). 필드만.
var world_id: StringName = &""
var display_name_key: String = ""     # 미등록이면 ""
var description_key: String = ""
var thumbnail_ref: String = ""        # AssetLoaderPort.resolve 결과, 미등록이면 Core 기본 그림
var state: StringName = &"locked"     # &"locked" | &"open" | &"completed" | &"resting"
var stars_earned: int = 0
var stars_total: int = 0
var unlock: UnlockStatus = null
