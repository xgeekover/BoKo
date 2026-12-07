class_name ProgramChange
extends RefCounted
## ProgramModel.changed 신호의 값(CODING_ENGINE v0.4.1 §3.9, Queen D-057 CR-2). 채우는 곳 = ProgramModel.apply·undo·redo(P3-A).

var op: StringName = &""                                  # EditOp.kind, 되돌리기·다시하기면 &"undo" / &"redo"
var node_ids: PackedStringArray = PackedStringArray()     # 영향받은 node_id들
