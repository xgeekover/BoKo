class_name DragSource
extends RefCounted
## 끄는 대상(ProgramModel.drop_targets의 입력 — CODING_ENGINE v0.4.1 §3.4, Queen D-057 CR-3): 팔레트 블록 또는 프로그램 안 노드.

var block_id: StringName = &""        # 팔레트에서: 넣을 블록
var preset_params: Dictionary = {}    # 팔레트에서: PaletteItem.preset_params
var node_id: String = ""              # 프로그램 안 노드를 끌 때(비면 팔레트에서)


static func from_palette(item: PaletteItem) -> DragSource:
	var s := DragSource.new()
	if item != null:
		s.block_id = item.block_id
		s.preset_params = item.preset_params.duplicate(true)
	return s


static func from_node(p_node_id: String) -> DragSource:
	var s := DragSource.new()
	s.node_id = p_node_id
	return s
