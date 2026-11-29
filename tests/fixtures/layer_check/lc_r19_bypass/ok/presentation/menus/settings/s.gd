extends Node
## 허용된 쓰기(설정) · 비슷하지만 다른 이름 · 자기 메서드 — 통과
var services: Object
func f() -> void:
	services.settings.set_value(&"audio.master", 0.5)
	var label := "flushing"
	_flush_audio()
	print(label)
func _flush_audio() -> void:
	pass
