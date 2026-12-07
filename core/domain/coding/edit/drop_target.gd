class_name DropTarget
extends RefCounted
## [값 객체 — 채우는 곳 = ProgramModel.drop_targets(P3-A)] 끄는 동안 빛낼 자리 하나(CODING_ENGINE §3.4
## `DropTarget = {address: SlotAddress, mode: &"insert"|&"replace", ok: bool, reason_code: StringName}`).

var address: SlotAddress = null
var mode: StringName = &"insert"   # &"insert" | &"replace"
var ok: bool = false
var reason_code: StringName = &""  # DT-1~DT-8 실패 코드(core.editor.drop.<code>), ok면 &""
