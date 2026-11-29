class_name StageCard
extends RefCounted
## 스테이지 선택 화면 읽기 모델(ARCHITECTURE §5.14.5, GAME_DESIGN WF-05). 필드만.
var stage_id: StringName = &""
var number: int = 0                  # manifest.stage_list 안 위치 + 1
var title_key: String = ""
var kind: StringName = &"normal"     # &"normal" | &"tutorial" | &"challenge"
var unlocked: bool = false
var unlock: UnlockStatus = null      # 잠긴 이유 안내(unmet 채우기는 P4)
var completed: bool = false
var best_stars: int = 0
var mission_id: StringName = &""     # 없으면 &""
var has_draft: bool = false
