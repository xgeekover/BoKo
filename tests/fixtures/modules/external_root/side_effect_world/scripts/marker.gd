extends CutsceneHook
## external_root: 로드되면 _static_init이 엔진 메타 표지를 남긴다 — external 모듈은 어디서도 로드되면 안 된다(MT-087)


static func _static_init() -> void:
	Engine.set_meta(&"boko_fixture_side_effect", true)


func play(cutscene: CutsceneFacade, _context: CutsceneContext) -> void:
	cutscene.finish()
