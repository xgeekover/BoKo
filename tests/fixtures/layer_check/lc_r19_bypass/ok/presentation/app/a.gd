extends Node
## presentation/app/ 예외(셸) — 같은 꼴 통과
var services: Object
func f() -> void:
	services.save.call(&"save_now", &"x")
	var g: Callable = services.save.put_draft
	g.call(&"a.s01", {})
