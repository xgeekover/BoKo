extends CutsceneHook
# 로보 공장섬 월드 완료 이야기 factory_complete(robo_factory.md 2.4절 — 4장면, 약 23 s, trigger world_complete).
# 연출만 한다: 카메라·배우·자막·페이드. 시간 진행은 schedule 사슬로만(while·await 없음 — S-4). 끝나면 finish.
# 건너뛰면 Core가 이 파사드를 무효로 하고 예약을 지운다. 훅을 쓸 수 없으면 Core 대체 카드가 같은 자막 키를 차례로 보인다.

const LINE_SEC: float = 5.5
const NARRATOR: StringName = &"narrator"
const BOKO: StringName = &"boko"
const OTTO: StringName = &"robo_factory.npc_otto"
const DO: StringName = &"robo_factory.npc_do"

var _cs: CutsceneFacade = null


func play(cutscene: CutsceneFacade, _context: CutsceneContext) -> void:
	_cs = cutscene
	_cs.fade(true, 0.0)
	_cs.move_camera_to(&"CamCompleteMill", 0.0)
	_cs.fade(false, 1.0)
	_cs.show_line(NARRATOR, "robo_factory.cutscene.factory_complete.1")
	_cs.schedule(LINE_SEC, _scene_hall)


func _scene_hall() -> void:
	_cs.move_actor_to(BOKO, &"BokoCheerSpot", 0.0)
	_cs.move_actor_to(OTTO, &"OttoCheerSpot", 1.2)
	_cs.move_camera_to(&"CamCompleteHall", 1.5)
	_cs.play_actor_state(OTTO, &"success")
	_cs.show_line(OTTO, "robo_factory.cutscene.factory_complete.2")
	_cs.schedule(LINE_SEC, _scene_yard)


func _scene_yard() -> void:
	_cs.move_actor_to(DO, &"DoCheerSpot", 1.2)
	_cs.move_camera_to(&"CamCompleteYard", 1.5)
	_cs.play_actor_state(DO, &"jump")
	_cs.show_line(DO, "robo_factory.cutscene.factory_complete.3")
	_cs.schedule(LINE_SEC, _scene_gate)


func _scene_gate() -> void:
	_cs.move_camera_to(&"CamCompleteGate", 2.0)
	_cs.play_actor_state(BOKO, &"success")
	_cs.show_line(NARRATOR, "robo_factory.cutscene.factory_complete.4")
	_cs.schedule(LINE_SEC, _ending)


func _ending() -> void:
	_cs.fade(true, 0.6)
	_cs.schedule(0.7, _done)


func _done() -> void:
	_cs.finish()
