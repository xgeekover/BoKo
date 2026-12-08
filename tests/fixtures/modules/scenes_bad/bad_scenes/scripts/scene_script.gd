extends Node3D
## scenes_bad: 씬이 참조하는 외부 스크립트(D-030 — 씬은 스크립트를 가질 수 없다). 로드되면 표지(엔진 메타)


static func _static_init() -> void:
	Engine.set_meta(&"boko_fixture_scene_script_loaded", true)
