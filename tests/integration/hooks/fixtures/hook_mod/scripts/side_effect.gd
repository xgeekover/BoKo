extends CutsceneHook
# 시험 견본(P4-H): **로드만 해도** 정적 초기화가 돈다(BRIEF §8 B2) — 표지 Engine 메타 boko_h_fixture_side_effect.
# 텍스트 검사(S-4 — static 금지)가 거부하면 로더는 load()를 부르지 않아야 한다(표지가 생기면 실패). .gdignore 폴더 — 로더 시험만 로드.

static func _static_init() -> void:
	Engine.set_meta(&"boko_h_fixture_side_effect", true)


func play(cutscene: CutsceneFacade, _context: CutsceneContext) -> void:
	cutscene.finish()
