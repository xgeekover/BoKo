extends Node
## 검토 B-07 우회 견본: 금지 메서드를 이름(문자열·&"…")이나 저장한 참조로 부름 — 받는 쪽 식과 무관하게 R-19(C-4)
var services: Object
func f() -> void:
	services.save.call(&"save_now", &"x")
	services.save.callv("put_draft", [&"a.s01", {}])
	var w := Callable(services.save, "put_draft")
	w.call(&"a.s01", {})
	var g: Callable = services.save.put_draft
	g.call(&"a.s01", {})
	services.game.flush.call()
	var name_of := &"open_stage"
	services.stage_manager.call(name_of, &"a.s01")
