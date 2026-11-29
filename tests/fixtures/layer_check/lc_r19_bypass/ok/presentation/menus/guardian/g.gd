extends Node
## 보호자 공간의 reset_progress 예외 — 이름으로 불러도 통과
var services: Object
func f() -> void:
	services.progress.call(&"reset_progress")
