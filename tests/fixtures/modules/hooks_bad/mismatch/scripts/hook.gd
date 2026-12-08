extends CutsceneHook
## hooks_bad: S-4는 통과하지만 hub_presentation 자리에 선언하면 S-5 실패(참조 불일치 — MT-084)


func play(cutscene: CutsceneFacade, _context: CutsceneContext) -> void:
	cutscene.finish()
