extends Label
# presentation/app/debug/** 는 디버그·벤치 오버레이 — 검사 대상 밖(위반 0).


func _process(_delta: float) -> void:
	text = "FPS %d" % Engine.get_frames_per_second()
