# expect: max @4
extends CutsceneHook
# RA-02 변형(P4-FS): 허용 전역 함수라도 멤버 초기화식에서는 호출 금지(초기화식 = new() 안 — 상수 식만)
var _n: int = max(1, 2)


func play(cutscene: CutsceneFacade, _context: CutsceneContext) -> void:
	cutscene.finish()
