extends CutsceneHook
# 모험섬 오프닝 이야기 opening(adventure_island.md 2.4 — 6장면, 약 34 s). 연출만 한다: 카메라·배우·자막·페이드.
# 시간 진행은 schedule 사슬로만(while·await 없음 — S-4). 끝나면 finish. 건너뛰면 Core가 이 파사드를 무효로 하고 예약을 지운다.

const LINE_SEC: float = 5.5
const NARRATOR: StringName = &"narrator"
const BOKO: StringName = &"boko"
const LUMI: StringName = &"adventure_island.npc_lumi"
const TANGLY: StringName = &"core.rig.tangly"

var _cs: CutsceneFacade = null


func play(cutscene: CutsceneFacade, _context: CutsceneContext) -> void:
	_cs = cutscene
	_cs.fade(true, 0.0)
	_cs.move_camera_to(&"CamOpeningSky", 0.0)
	_cs.fade(false, 1.2)
	_cs.show_line(NARRATOR, "adventure_island.cutscene.opening.1")
	_cs.schedule(LINE_SEC, _scene_two)


func _scene_two() -> void:
	_cs.move_actor_to(TANGLY, &"TanglySpot", 0.0)
	_cs.move_camera_to(&"CamOpeningTangly", 1.5)
	_cs.play_actor_state(TANGLY, &"jump")
	_cs.show_line(NARRATOR, "adventure_island.cutscene.opening.2")
	_cs.schedule(LINE_SEC, _scene_three)


func _scene_three() -> void:
	_cs.move_camera_to(&"CamOpeningGate", 1.5)
	_cs.move_actor_to(TANGLY, &"TanglyAway", 3.0)
	_cs.show_line(NARRATOR, "adventure_island.cutscene.opening.3")
	_cs.schedule(LINE_SEC, _scene_four)


func _scene_four() -> void:
	_cs.fade(true, 0.4)
	_cs.schedule(0.5, _scene_four_morning)


func _scene_four_morning() -> void:
	_cs.move_camera_to(&"CamOpeningPlaza", 0.0)
	_cs.fade(false, 0.6)
	_cs.play_actor_state(BOKO, &"interact")
	_cs.show_line(NARRATOR, "adventure_island.cutscene.opening.4")
	_cs.schedule(5.0, _scene_five)


func _scene_five() -> void:
	_cs.play_actor_state(BOKO, &"success")
	_cs.move_actor_to(LUMI, &"LumiGreetSpot", 2.5)
	_cs.move_camera_to(&"CamOpeningMeet", 1.2)
	_cs.show_line(LUMI, "adventure_island.cutscene.opening.5")
	_cs.schedule(LINE_SEC, _scene_six)


func _scene_six() -> void:
	_cs.play_actor_state(LUMI, &"interact")
	_cs.show_line(LUMI, "adventure_island.cutscene.opening.6")
	_cs.schedule(LINE_SEC, _ending)


func _ending() -> void:
	_cs.fade(true, 0.6)
	_cs.schedule(0.7, _done)


func _done() -> void:
	_cs.finish()
