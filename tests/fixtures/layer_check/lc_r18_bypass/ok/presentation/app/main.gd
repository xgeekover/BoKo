extends Node
## 적용은 Main만(R-18) — 같은 꼴이 모두 통과
func f() -> void:
	var t := get_tree()
	t.paused = true
	get_tree().set(&"paused", true)
	t.set_deferred("paused", false)
	t.call(&"set_pause", true)
	t["paused"] = false
