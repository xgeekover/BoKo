extends Control
# tools/** 는 검사 대상 밖(위반 0) — 개발 도구 화면.


func _ready() -> void:
	$Label.text = "Validator report"
