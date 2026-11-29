extends Node
## 검토 B-07 우회 견본: 트리를 변수에 담거나 이름(문자열)으로 쓰는 일시정지 — 모두 R-18(C-4)
func f() -> void:
	var t := get_tree()
	t.paused = true
func g() -> void:
	get_tree().set(&"paused", true)
func h() -> void:
	var tree: SceneTree = get_tree()
	tree.set_deferred("paused", false)
	tree.call(&"set_pause", true)
	var c := Callable(tree, "set_pause")
	c.call(false)
	tree["paused"] = true
	self.get_tree().paused = not tree.paused
