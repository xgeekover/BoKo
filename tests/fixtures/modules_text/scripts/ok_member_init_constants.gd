# expect: ok
extends CutsceneHook
# RA-02 대조(P4-FS): 멤버 초기화식에 허용되는 상수 식 — 리터럴 · const 이름 · 값 타입 생성자(인수도 상수 식) · 그 연산 · 빈 Array/Dictionary 리터럴
const LIMIT: int = 4
const NAME: String = "boko"
var _n: int = LIMIT * 2 + 1
var _f: float = -1.5
var _s: String = NAME + "_x"
var _v: Vector3 = Vector3(1.0, LIMIT, -2.0)
var _c: Color = Color(1.0, 0.5, 0.25, 1.0)
var _list: Array[String] = ["a", NAME]
var _map: Dictionary = {"k": LIMIT}
var _facade: CutsceneFacade = null
var _flag: bool = not true


func play(cutscene: CutsceneFacade, _context: CutsceneContext) -> void:
	_facade = cutscene
	_n += _list.size() + _map.size()
	if _flag or _f > 0.0 or _s.is_empty() or _v.length() < 0.0 or _c == Color(0.0, 0.0, 0.0, 1.0):
		pass
	_facade.finish()
