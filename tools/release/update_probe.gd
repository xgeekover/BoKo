extends Node
## 스스로 바뀌기 점검 대본(ADR-0033 — update_windows_test.py): 게임 폴더의 override.cfg `[autoload]`로 붙는 빌드 밖 스크립트(flow_probe.gd와 같은 길).
## 게임 바이트는 그대로다. 사람이 누를 자리만 대신한다: 새 버전이 나오면 표식(동전 · 음악 크기)을 저장하고 시작을 누른다. 바뀐 게임에서도 같은 폴더라 다시 붙어
## 결과를 적고 끈다. 설정 = `[boko_update]` out(결과 파일) · old(처음 버전).

const LIMIT_MS: int = 120000
const SETTLE_MS: int = 4000
const COINS: int = 4321
const MUSIC: float = 0.35

var _out: String = ""
var _old: String = ""
var _t0: int = 0
var _pressed: bool = false
var _ready_ms: int = 0
var _done: bool = false


func _ready() -> void:
	_out = String(ProjectSettings.get_setting("boko_update/out", ""))
	_old = String(ProjectSettings.get_setting("boko_update/old", ""))
	_t0 = Time.get_ticks_msec()


func _process(_delta: float) -> void:
	if _done:
		return
	var app: Node = get_parent().get_node_or_null(^"App")
	var s: Object = app.call(&"get_services") if app != null else null
	if Time.get_ticks_msec() - _t0 > LIMIT_MS:
		_write(s, "timeout")
		get_tree().quit(1)
		return
	if s == null or s.get(&"updates") == null or String(app.call(&"get_boot_outcome")) != "started":
		return
	var u: Object = s.get(&"updates")
	if String(u.call(&"current_version")) != _old:
		if _ready_ms == 0:
			_ready_ms = Time.get_ticks_msec()
		elif Time.get_ticks_msec() - _ready_ms > SETTLE_MS:        # 뒤치우기까지 본 다음
			_write(s, "new")
			(s.get(&"game") as Object).call(&"request_quit")
		return
	if _last(u) == "failed":          # 바꾸기가 안 돼 되돌아온 옛 게임 — 다시 누르지 않는다
		if _ready_ms == 0:
			_ready_ms = Time.get_ticks_msec()
		elif Time.get_ticks_msec() - _ready_ms > SETTLE_MS:
			_write(s, "came_back")
			(s.get(&"game") as Object).call(&"request_quit")
		return
	var stage: int = int(u.call(&"stage"))
	if stage == 3 and not _pressed:                                # OFFER
		_pressed = true
		_mark(s)
		if not bool(u.call(&"start")):
			_write(s, "blocked:" + String(u.call(&"block_reason")))
			(s.get(&"game") as Object).call(&"request_quit")
	elif stage == 3 and String(u.call(&"last_error")) != "":       # 안 됐다 — 이 게임이 그대로 돈다
		_write(s, "error:" + String(u.call(&"last_error")))
		(s.get(&"game") as Object).call(&"request_quit")
	elif stage == 2:                                               # NONE
		_write(s, "none:" + String(u.call(&"last_error")))
		(s.get(&"game") as Object).call(&"request_quit")


## 게임이 알고 있는 지난 바꾸기의 결말: updated · failed · 빈 글
func _last(u: Object) -> String:
	return String((u.get(&"_port") as Object).call(&"last_result"))


func _mark(s: Object) -> void:
	var save: Object = s.get(&"save")
	(save.call(&"get_data") as Object).set(&"coins", COINS)
	save.call(&"save_now", &"update_probe")
	(s.get(&"settings") as Object).call(&"set_value", &"audio", &"music", MUSIC)


func _write(s: Object, what: String) -> void:
	_done = true
	var d: Dictionary = {"what": what, "ms": Time.get_ticks_msec() - _t0}
	if s != null and s.get(&"updates") != null:
		var u: Object = s.get(&"updates")
		d["version"] = String(u.call(&"current_version"))
		d["last"] = _last(u)
		var data: Object = (s.get(&"save") as Object).call(&"get_data")
		d["coins"] = int(data.get(&"coins")) if data != null else -1
		d["music"] = float(((s.get(&"settings") as Object).call(&"get_settings") as Object).call(&"get_value", "audio", "music"))
	var f: FileAccess = FileAccess.open(_out, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(d))
		f.close()
