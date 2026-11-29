class_name ProgressChange
extends RefCounted
## EventManager.progress_changed 인수(값 객체, ARCHITECTURE §5.14.9).
var kind: StringName = &""       # &"stage" | &"mission" | &"world" | &"wallet" | &"xp" | &"cosmetic" | &"achievement"
var id: StringName = &""         # 바뀐 대상 NsId(wallet·xp는 &"")
var world_id: StringName = &""   # 화면 갱신 범위(없으면 &"")
