extends GdUnitTestSuite
## FileLogSink 동시 쓰기(수정 라운드 B-06 — ARCHITECTURE §5.10·§8): 엔진 오류 포착기(EngineErrorCapture)가 엔진이 부른 스레드에서,
## BokoLog가 메인 스레드에서 **같은 싱크**에 쓴다. 싱크가 Mutex로 줄 쓰기·크기 계산·회전·닫기를 묶어야 줄이 섞이거나 닫힌 핸들에
## 쓰지 않는다. 계획 표 밖 회귀 시험이라 ID 태그가 없다. **실물**: FileLogSink(user://test/log_sink_threads/ — DT-5), Thread 4개.

const DIR := "user://test/log_sink_threads/"
const THREADS: int = 4
const LINES_PER_THREAD: int = 400
const LINE_RE: String = "^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z INFO thr w(\\d)-(\\d{4}) x+$"


func before_test() -> void:
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(DIR))


func after_test() -> void:
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(DIR))


func _hammer(sink: FileLogSink, worker: int) -> void:
	for i: int in range(LINES_PER_THREAD):
		sink.write(BokoLog.Level.INFO, &"thr", "w%d-%04d %s" % [worker, i, "x".repeat(40)], {})


func _run_threads(sink: FileLogSink) -> void:
	var threads: Array[Thread] = []
	for w: int in range(THREADS):
		var t := Thread.new()
		t.start(_hammer.bind(sink, w))
		threads.append(t)
	# 메인 스레드도 같은 싱크에 쓴다(BokoLog 쪽)
	_hammer(sink, THREADS)
	for t: Thread in threads:
		t.wait_to_finish()
	sink.close()


func _all_lines(sink: FileLogSink, files: int) -> PackedStringArray:
	var out := PackedStringArray()
	for k: int in range(files):
		var p: String = sink.rotated_path(k)
		if not FileAccess.file_exists(p):
			continue
		for l: String in FileAccess.get_file_as_string(p).split("\n"):
			if not l.is_empty():
				out.append(l)
	return out


func test_concurrent_writes_keep_every_line_whole() -> void:
	var sink := FileLogSink.new(DIR, 64 * 1024 * 1024, 3)   # 회전 없음 — 모든 줄이 한 파일에
	_run_threads(sink)
	var re := RegEx.new()
	re.compile(LINE_RE)
	var lines := _all_lines(sink, 1)
	var seen: Dictionary = {}
	var broken: Array[String] = []
	for l: String in lines:
		var m: RegExMatch = re.search(l)
		if m == null:
			broken.append(l.substr(0, 120))
		else:
			seen["%s-%s" % [m.get_string(1), m.get_string(2)]] = true
	assert_array(broken).override_failure_message("interleaved/partial lines:\n" + "\n".join(broken.slice(0, 5))).is_empty()
	assert_int(lines.size()).is_equal((THREADS + 1) * LINES_PER_THREAD)
	assert_int(seen.size()).is_equal((THREADS + 1) * LINES_PER_THREAD)   # 빠진 줄·겹친 줄 없음


func test_concurrent_writes_while_rotating() -> void:
	var sink := FileLogSink.new(DIR, 2048, 3)   # 줄 ~80 B → 약 25줄마다 회전 — 회전(닫기·이름 바꾸기) 중 다른 스레드가 쓴다
	_run_threads(sink)
	var re := RegEx.new()
	re.compile(LINE_RE)
	var lines := _all_lines(sink, 3)
	assert_int(lines.size()).is_greater(0)
	for l: String in lines:
		assert_object(re.search(l)).override_failure_message("broken line: " + l.substr(0, 120)).is_not_null()
	for k: int in range(3):
		var p: String = sink.rotated_path(k)
		if FileAccess.file_exists(p):
			var size: int = FileAccess.get_file_as_bytes(p).size()
			assert_int(size).override_failure_message("%s size %d" % [p, size]).is_less_equal(2048 + 128)
