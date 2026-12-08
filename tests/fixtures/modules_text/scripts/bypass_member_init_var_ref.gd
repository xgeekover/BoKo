# expect: _a @5
extends CutsceneHook
# RA-02 변형(P4-FS): 다른 var 멤버를 읽는 초기화식도 상수 식이 아니다(const 이름만)
var _a: int = 1
var _b: int = _a + 1


func play(cutscene: CutsceneFacade, _context: CutsceneContext) -> void:
	cutscene.finish()
