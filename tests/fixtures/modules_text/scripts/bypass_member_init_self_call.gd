# expect: _outer @4
extends CutsceneHook
# RA-02(R-α 실측 1,841 ms): 멤버 초기화식은 new() 안에서 돈다 — HookHost 시간 상한(H-6)·오류 수(S-9) 밖. 상수 식만 받는다(P4-FS)
var _x: int = _outer()


func _outer() -> int:
	var total: int = 0
	for i: int in range(200):
		total += _inner()
	return total


func _inner() -> int:
	var s: int = 0
	for a: int in range(1000):
		for b: int in range(1000):
			s += 1
	return s


func play(cutscene: CutsceneFacade, _context: CutsceneContext) -> void:
	cutscene.finish()
