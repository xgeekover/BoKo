extends SceneTree
## C3 계층 검사 CLI (ARCHITECTURE v0.7 §2.4). 자립 스크립트 — class_name을 쓰지도 참조하지도 않는다(G-5).
## 사용: godot --headless --path . --script res://tools/development/layer_check.gd -- \
##         --rules res://tools/development/layer_rules.json [--root res://] [--out <파일>]
## 출력: 위반마다 `LAYER_VIOLATION <file>:<line> <from>-><to> <rule> <symbol>`, 검사기 오류마다 `LAYER_CHECK_ERROR …`,
##       마지막 줄 `LAYER_CHECK RESULT: PASS|FAIL violations=<n> files=<m>` → quit(0 | 1).
## 판정은 감싸기 tools/ci/check_layers.sh(시간 제한 120 s·표식 줄)와 judge_ci.py L1이 한다.

const Core := preload("layer_check_core.gd")


func _init() -> void:
	var rules: String = "res://tools/development/layer_rules.json"
	var root: String = "res://"
	var out_path: String = ""
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var i: int = 0
	while i < args.size():
		var a: String = args[i]
		if a == "--rules" and i + 1 < args.size():
			rules = args[i + 1]
			i += 1
		elif a == "--root" and i + 1 < args.size():
			root = args[i + 1]
			i += 1
		elif a == "--out" and i + 1 < args.size():
			out_path = args[i + 1]
			i += 1
		i += 1
	var checker: RefCounted = Core.new()
	var res: Dictionary = checker.call("run", root, rules)
	var lines: PackedStringArray = PackedStringArray()
	for e: String in res["errors"]:
		lines.append("LAYER_CHECK_ERROR " + e)
	lines.append_array(res["lines"])
	lines.append(res["marker"])
	for l: String in lines:
		print(l)
	if out_path != "":
		var f := FileAccess.open(out_path, FileAccess.WRITE)
		if f != null:
			f.store_string("\n".join(lines) + "\n")
			f.close()
	quit(0 if res["result"] == "PASS" else 1)
