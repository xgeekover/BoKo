class_name FailureExplanation
extends RefCounted
## [P3 단계 0 스텁 — 값 객체, 채우는 곳 = P3-E ExecutionDebugger.explain·explain_validation] 화면용 실패·경고·검증 설명 모델
## (CODING_ENGINE §10.2). 실패 패널·경고 말풍선·검증 표시가 그대로 쓴다(UI_UX_SPEC §6.7~§6.9).

var code: StringName = &""
var terminal: bool = true
var cheer_key: String = ""
var message_key: String = ""            # FailureInfo.message_key(core.fail.<code> 또는 변형) / core.validate.<code>
var message_args: Dictionary = {}
var tip_key: String = ""                # FailureInfo.hint_key(core.fail.<code>.hint)
var node_id: String = ""
var mark_cells: Array[Vector2i] = []
var board_marker: StringName = &""
var block_marker: StringName = &""      # &"shake" | &"glow" | &"outline"
var suggest: Dictionary = {"try_step": false, "hint_level": 0}   # {try_step: bool, hint_level: int}
