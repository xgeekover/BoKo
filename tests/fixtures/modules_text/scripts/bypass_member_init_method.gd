# expect: BASE @5
extends CutsceneHook
# RA-02 변형(P4-FS): 값 타입 메서드 호출도 멤버 초기화식에서는 금지(상수 식만 — 리터럴 · const 이름 · 값 타입 생성자)
const BASE: String = "ab"
var _s: String = BASE.to_upper()


func play(cutscene: CutsceneFacade, _context: CutsceneContext) -> void:
	cutscene.finish()
