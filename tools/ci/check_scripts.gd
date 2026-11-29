extends SceneTree
## C2 스크립트 전수 로드 (ADR-0002 V3·V10, TEST_PLAN §4.1). 자립 스크립트 — class_name을 쓰지도 참조하지도 않는다(G-5).
## res:// 아래 모든 .gd(addons/·숨김 폴더·`.gdignore`가 있는 폴더 제외)를 캐시 없이 로드하고, 네이티브 Logger 하위 클래스로
## 엔진·스크립트 오류(경고 제외)를 센다. `--check-only`·`--script`의 종료 코드는 파싱 오류에도 0이므로(TECH_SPIKE §2) 이 방식을 쓴다.
## 출력: `CHECK files=<N> errors=<M>` + 오류 목록, quit(0 | 1). 판정은 엔진 밖(judge_ci.py V3·V10)이 표식 줄로 한다.
## 사용: godot --headless --path . --script res://tools/ci/check_scripts.gd
## 스파이크 docs/architecture/spike/ci/check_scripts.gd 를 옮기고 `.gdignore` 폴더 제외·자기 자신 계수 포함(V10 일치)을 더했다.


class ErrCounter:
	extends Logger
	var errors: Array[String] = []
	var _mutex := Mutex.new()

	func _log_error(
		_function: String, file: String, line: int, code: String, rationale: String,
		_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]
	) -> void:
		if error_type == ERROR_TYPE_WARNING:
			return
		_mutex.lock()
		errors.append("%s:%d %s %s" % [file, line, code, rationale])
		_mutex.unlock()

	func _log_message(_message: String, _error: bool) -> void:
		pass


func collect(dir: String, out: Array[String]) -> void:
	if FileAccess.file_exists(dir.path_join(".gdignore")):
		return
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		if d.begins_with("."):
			continue
		if dir == "res://" and d == "addons":
			continue
		collect(dir.path_join(d), out)


func _init() -> void:
	var counter := ErrCounter.new()
	OS.add_logger(counter)
	var files: Array[String] = []
	collect("res://", files)
	files.sort()
	# 실행 중인 자기 자신을 CACHE_MODE_IGNORE로 다시 로드하면 4.7.2에서 "Internal script error! Opcode: 31" 뒤 멈춘다(P1-A 실측).
	# 자기 자신은 이미 컴파일돼 돌고 있으므로 로드만 건너뛰고 개수(files=N)에는 넣는다 — V10 바깥 계수와 같게.
	var self_path: String = (get_script() as Script).resource_path
	for f: String in files:
		if f == self_path:
			continue
		var s := ResourceLoader.load(f, "", ResourceLoader.CACHE_MODE_IGNORE) as GDScript
		if s == null:
			counter.errors.append("not loadable: " + f)
		elif not s.can_instantiate() and not s.is_abstract():
			counter.errors.append("not instantiable: " + f)
	OS.remove_logger(counter)
	for e: String in counter.errors:
		print("  ", e)
	print("CHECK files=%d errors=%d" % [files.size(), counter.errors.size()])
	quit(1 if counter.errors.size() > 0 else 0)
