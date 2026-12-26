extends SceneTree
## 새 버전을 묻는 곳이 실제로 답하는지(ADR-0033) — 게임이 쓰는 WebUpdateAdapter로 진짜 GitHub에 한 번 묻는다. 사람이 부르는 점검이고, 자동 시험에는 넣지 않는다(인터넷을 쓴다).
## 사용: godot --headless --path . --script res://tools/release/check_update_feed.gd
## 마지막 줄: `UPDATE_FEED RESULT: PASS|FAIL releases=<수> newest=<버전|-> signed=<yes|no|->`

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var feed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://core/data/update/update_feed.json"))
	var sinks: Array[LogSinkPort] = [ConsoleLogSink.new(null)]
	var port := WebUpdateAdapter.new(feed, root, GodotPlatformAdapter.new(), SystemClock.new(), BokoLog.new(sinks, BokoLog.Level.INFO))
	var got: Array = []
	port.text_ready.connect(func(_url: String, ok: bool, text: String) -> void: got.append([ok, text]))
	port.fetch_text(port.releases_url(), UpdateService.LIST_MAX_BYTES)
	while got.is_empty():
		await process_frame
	var list: Variant = JSON.parse_string(String((got[0] as Array)[1])) if bool((got[0] as Array)[0]) else null
	var count: int = (list as Array).size() if typeof(list) == TYPE_ARRAY else -1
	var newest: String = UpdateDocs.newest_version(list, SemVer.make(0, 0, 0))
	var signed: String = "-"
	if newest != "":
		port.fetch_text(port.file_url(newest, UpdateDocs.manifest_name(newest)), UpdateService.MANIFEST_MAX_BYTES)
		while got.size() < 2:
			await process_frame
		var e: Dictionary = UpdateDocs.read_envelope(String((got[1] as Array)[1]))
		signed = "yes" if not e.is_empty() and port.is_signed(String(e["payload"]), String(e["signature"])) else "no"
	port.close()
	var ok: bool = count > 0 and signed != "no"
	print("UPDATE_FEED RESULT: %s releases=%d newest=%s signed=%s" % ["PASS" if ok else "FAIL", count, newest if newest != "" else "-", signed])
	quit(0 if ok else 1)
