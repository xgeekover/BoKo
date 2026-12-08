extends CutsceneHook
# 시험 견본(P4-H — tests/integration/hooks): 바로 끝나는 컷신. .gdignore 폴더라 GdUnit·가져오기가 로드하지 않는다(로더 시험만 로드).

var played: int = 0


func play(cutscene: CutsceneFacade, _context: CutsceneContext) -> void:
	played += 1
	cutscene.finish()
