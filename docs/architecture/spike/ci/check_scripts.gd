extends SceneTree
## CI gate candidate (spike): load every .gd under res:// (except addons/ and hidden dirs)
## and count engine/script errors through a Logger. quit(1) if any error.
## Needed because `--check-only` and plain `--script` runs exit 0 on parse errors (Godot 4.7.2).
## Usage: godot --headless --path . --script res://tools/ci/check_scripts.gd


class ErrCounter:
	extends Logger
	var errors: Array[String] = []

	func _log_error(
		_function: String, file: String, line: int, code: String, rationale: String,
		_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]
	) -> void:
		if error_type != ERROR_TYPE_WARNING:
			errors.append("%s:%d %s %s" % [file, line, code, rationale])

	func _log_message(_message: String, _error: bool) -> void:
		pass


func _collect(dir: String, out: Array[String]) -> void:
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		if d != "addons" and not d.begins_with("."):
			_collect(dir.path_join(d), out)


func _init() -> void:
	var counter := ErrCounter.new()
	OS.add_logger(counter)
	var self_path: String = (get_script() as Script).resource_path
	var files: Array[String] = []
	_collect("res://", files)
	files.erase(self_path)
	for f in files:
		var s := ResourceLoader.load(f, "", ResourceLoader.CACHE_MODE_IGNORE) as GDScript
		if s == null or (not s.can_instantiate() and not s.is_abstract()):
			counter.errors.append("not instantiable: " + f)
	OS.remove_logger(counter)
	print("CHECK files=%d errors=%d" % [files.size(), counter.errors.size()])
	for e in counter.errors:
		print("  ", e)
	quit(1 if counter.errors.size() > 0 else 0)
