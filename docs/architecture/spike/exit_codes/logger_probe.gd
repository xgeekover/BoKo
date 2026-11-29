extends SceneTree
# Godot 4.5+ Logger API: intercept engine/script errors to decide exit code ourselves
class ErrCounter extends Logger:
	var errors: int = 0
	var lines: PackedStringArray = []
	func _log_error(function: String, file: String, line: int, code: String, rationale: String, editor_notify: bool, error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
		errors += 1
		lines.append("type=%d %s:%d %s | %s" % [error_type, file, line, code, rationale])
	func _log_message(message: String, error: bool) -> void:
		pass

var counter := ErrCounter.new()

func _bad() -> void:
	var n: Node = null
	n.get_name()

func _init() -> void:
	OS.add_logger(counter)
	push_error("pe1")
	push_warning("pw1")
	_bad()
	var dep = load("res://broken_dep.gd")
	var arr: Array[int] = [1, 2]
	var v: Variant = "str"
	# arr.append(v) would be a runtime type error
	arr.append(v)
	print("captured errors=", counter.errors)
	for l in counter.lines:
		print("  ", l)
	OS.remove_logger(counter)
	quit(1 if counter.errors > 0 else 0)
