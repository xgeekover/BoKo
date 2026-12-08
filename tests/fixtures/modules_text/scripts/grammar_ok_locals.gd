# expect: ok
extends CutsceneHook

const STEPS: int = 4
const LINE_PREFIX: String = "hook_demo.cutscene.intro."


func play(cutscene: CutsceneFacade, context: CutsceneContext) -> void:
	var total: int = 0
	for i in range(STEPS):
		for j: int in range(1, 10, 3):
			total += i * j
	var label: String = _line_key(1)
	if context.trigger == &"world_intro":
		cutscene.show_line(&"lumi", label)
	elif total > 50 and context.mission_id != &"":
		cutscene.fade(true, 0.5)
	else:
		pass
	match total:
		0:
			cutscene.finish()
		54:
			cutscene.move_camera_to(&"Overlook", 1.0)
		_:
			cutscene.play_actor_state(&"boko", &"wave")
	var ratio: float = clamp(float(total) / 100.0, 0.0, 1.0)
	cutscene.move_actor_to(&"boko", &"Dock", lerp(0.5, 2.0, ratio))
	cutscene.schedule(1.0, _done)


func _line_key(n: int) -> String:
	return LINE_PREFIX + str(n)


func _done() -> void:
	pass
