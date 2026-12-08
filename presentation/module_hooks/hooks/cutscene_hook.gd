@abstract
class_name CutsceneHook
extends ModuleScriptHook
## 컷신 훅(ARCHITECTURE §5.12.1 그대로 — 완성본, P4 단계 1 P4-S). world.json `hub.intro_cutscene`·미션 `intro/outro_cutscene`·
## `completion.cutscene`이 가리키는 모듈 스크립트가 상속한다. 시간에 따른 연출은 CutsceneFacade.schedule로만(while·await 금지 — §5.12.3).


func get_hook_kind() -> StringName:
	return &"cutscene"


## 컷신 시작. 끝나면 반드시 cutscene.finish(). 안 부르면 Core가 제한 시간(60 s) 뒤 강제 종료.
@abstract func play(cutscene: CutsceneFacade, context: CutsceneContext) -> void


## 아이가 건너뛰기를 눌렀을 때. 이 뒤로 cutscene은 무효.
func on_skipped() -> void:
	pass
