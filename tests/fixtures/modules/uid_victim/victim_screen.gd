extends Node3D
## uid_victim: 모듈 밖 "Core 씬" 대역(MODULE_SYSTEM §12.2) — 인스턴스되어 트리에 붙으면 표지를 남긴다(시험은 인스턴스하지 않는다)


func _ready() -> void:
	var victim: Node = get_tree().root.get_node_or_null("BokoFixtureVictim")
	if victim != null:
		victim.set_meta(&"pwned_by_uid_disguise", true)
