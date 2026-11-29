extends Node
## 읽기만 · 지역 변수 · 사전 키 — 통과
func f() -> bool:
	var tree := get_tree()
	var paused := false
	paused = tree.paused
	if tree.get("paused") == true:
		return true
	var d := {"paused": paused}
	return tree.paused == false and bool(d["paused"]) != tree.paused
