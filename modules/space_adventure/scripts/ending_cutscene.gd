extends CutsceneHook
# 별항구 엔딩 이야기 ending(space_adventure.md 2.4 — 6장면, 약 33 s). world.json completion.cutscene, trigger world_complete.
# 연출만 한다: 카메라·배우·자막·페이드. 시간 진행은 schedule 사슬로만(while·await 없음 — S-4). 끝나면 finish.
# 건너뛰면 Core가 이 파사드를 무효로 하고 예약을 지운다. 끝 화면(ending)·월드맵 이동은 Core 흐름(UI_UX_SPEC 2.4절)이 한다.

const LINE_SEC: float = 5.5
const NARRATOR: StringName = &"narrator"
const BOKO: StringName = &"boko"
const NOVA: StringName = &"space_adventure.npc_nova"
const TANGLY: StringName = &"space_adventure.npc_tangly"

var _cs: CutsceneFacade = null


func play(cutscene: CutsceneFacade, _context: CutsceneContext) -> void:
	_cs = cutscene
	_cs.fade(true, 0.0)
	_cs.move_camera_to(&"CamEndingDock", 0.0)
	_cs.move_actor_to(NOVA, &"NovaDockSpot", 0.0)
	_cs.move_actor_to(BOKO, &"BokoShipSpot", 0.0)
	_cs.fade(false, 1.2)
	_cs.show_line(NARRATOR, "space_adventure.cutscene.ending.1")
	_cs.schedule(LINE_SEC, _scene_two)


func _scene_two() -> void:
	_cs.move_camera_to(&"CamEndingNest", 1.5)
	_cs.move_actor_to(BOKO, &"BokoNestSpot", 2.0)
	_cs.move_actor_to(NOVA, &"NovaNestSpot", 1.2)                 # 배를 보던 노바도 탱글이 쪽으로 돌아선다
	_cs.move_actor_to(TANGLY, &"TanglyNestSpot", 2.0)
	_cs.play_actor_state(TANGLY, &"idle")
	_cs.show_line(TANGLY, "space_adventure.cutscene.ending.2")
	_cs.schedule(LINE_SEC, _scene_three)


func _scene_three() -> void:
	_cs.play_actor_state(BOKO, &"success")
	_cs.show_line(BOKO, "space_adventure.cutscene.ending.3")
	_cs.schedule(LINE_SEC, _scene_four)


func _scene_four() -> void:
	_cs.play_actor_state(TANGLY, &"jump")
	_cs.show_line(TANGLY, "space_adventure.cutscene.ending.4")
	_cs.schedule(LINE_SEC, _scene_five)


func _scene_five() -> void:
	_cs.fade(true, 0.3)
	_cs.schedule(0.4, _scene_five_sky)


func _scene_five_sky() -> void:
	_cs.move_camera_to(&"CamEndingSky", 0.0)
	_cs.fade(false, 0.6)
	_cs.show_line(NARRATOR, "space_adventure.cutscene.ending.5")
	_cs.schedule(LINE_SEC, _scene_six)


func _scene_six() -> void:
	_cs.fade(true, 0.3)
	_cs.schedule(0.4, _scene_six_far)


func _scene_six_far() -> void:
	_cs.move_camera_to(&"CamEndingFar", 0.0)
	_cs.move_actor_to(NOVA, &"NovaFarSpot", 0.0)
	_cs.move_actor_to(BOKO, &"BokoFarSpot", 0.0)
	_cs.move_actor_to(TANGLY, &"TanglyFarSpot", 0.0)
	_cs.fade(false, 0.6)
	_cs.play_actor_state(NOVA, &"success")
	_cs.show_line(NOVA, "space_adventure.cutscene.ending.6")
	_cs.schedule(LINE_SEC, _ending)


func _ending() -> void:
	_cs.fade(true, 0.6)
	_cs.schedule(0.7, _done)


func _done() -> void:
	_cs.finish()
