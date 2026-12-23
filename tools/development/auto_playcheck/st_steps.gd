extends RefCounted
## [자동 대리 점검 — 스튜디오 걸음. class_name 없음, preload로 쓴다] 대본 st_plans.gd의 걸음 종류. 게임은 읽기만 하고(판 · 목록 · 저장), 손은 모두 마우스 입력이다
## (st_clear만 예외 — 하던 블록을 편집 연산으로 비운다: 해답을 처음부터 조립하는 대본이 같은 화면에서 시작하게).
##   st_cell  = 판의 칸 하나를 누른다(cell · want는 st_check와 같음 · expect)      st_drag = 칸에서 칸까지 끌어 칠한다(from · to · want)
##   st_check = want {tile: [칸, 땅] · tile2 · entity: [칸, 물건] · link: [스위치 칸, 받는 칸] · solved: 풀이가 있나 · count · ready: 완성 수 · stars: 첫 카드 별 ·
##              shown_title: 첫 카드의 이름이 화면에 그려져 있나}
##   st_mark · st_same = 섬 진행을 적어 두고(user://st_progress.json — 다시 켠 게임도 읽는다) 나중에 같은지 본다. 놀이 시간 · 저장 시각 칸만 뺀다(STUDIO.md S-5)
##   st_rest  = 사람이 화면을 읽는 만큼 기다린다

const KINDS: PackedStringArray = ["st_cell", "st_drag", "st_check", "st_mark", "st_same", "st_rest", "st_clear"]
const MARK_FILE: String = "user://st_progress.json"
const CANVAS: String = "BoardPage/Canvas"


static func handles(what: String) -> bool:
	return KINDS.has(what)


static func run(flow: Object, step: Dictionary, timeout: float) -> bool:
	var sid: String = String(step.get("id", ""))
	match String(step.get("do", "")):
		"st_rest":
			await _wait(flow, float(step.get("seconds", 1.0)))
			return true
		"st_cell":
			var c: Control = await flow.locate(CANVAS, sid, _at(flow, step["cell"]))
			if c == null:
				return false
			await flow.click(c, _at(flow, step["cell"]))
			return await _want(flow, step, timeout) and await flow.expect(step.get("expect", {}) as Dictionary, timeout, sid)
		"st_drag":
			var canvas: Control = await flow.locate(CANVAS, sid, _at(flow, step["from"]))
			if canvas == null:
				return false
			await flow.drag(_point(flow, step["from"]), _point(flow, step["to"]))
			return await _want(flow, step, timeout)
		"st_check":
			return await _want(flow, step, timeout)
		"st_clear":
			var session: Object = ((flow.call(&"services") as Object).get(&"stage_manager") as Object).call(&"get_session") as Object
			var program: Object = session.call(&"get_program")
			for n: Object in program.call(&"get_main"):
				program.call(&"apply", EditOp.remove_node(n.get(&"node_id")))
			await flow.frames(6)
			return int(program.call(&"node_count")) == 0
		"st_mark":
			var f: FileAccess = FileAccess.open(MARK_FILE, FileAccess.WRITE)
			f.store_string(_progress(flow))
			f.close()
			return true
		"st_same":
			var before: String = FileAccess.get_file_as_string(MARK_FILE)
			var now: String = _progress(flow)
			if before != now or before.is_empty():
				flow.call(&"_finding", "mismatch", sid, {"check": "island_progress", "before": before.left(1500), "now": now.left(1500)})
				return false
			flow.rec.event({"type": "check", "step": sid, "ok": true, "probe": "island_progress", "bytes": now.length()})
			return true
	return false


static func _wait(flow: Object, seconds: float) -> void:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(seconds * 1000.0):
		await flow.tree.process_frame


## 칸 윗면 한가운데(화면 좌표)
static func _point(flow: Object, cell: Array) -> Vector2:
	var canvas: Control = flow.find_target(CANVAS)
	canvas.call(&"settle")
	var r: Rect2 = (canvas.call(&"get_projection") as Object).call(&"top_rect", _cell(cell))
	return canvas.get_global_transform_with_canvas() * r.get_center()


## 대본 몸통의 누를 자리 꼴([x, y] — 그 컨트롤 안쪽 자리)
static func _at(flow: Object, cell: Array) -> Array:
	var canvas: Control = flow.find_target(CANVAS)
	if canvas == null:
		return []
	var p: Vector2 = canvas.get_global_transform_with_canvas().affine_inverse() * _point(flow, cell)
	return [p.x, p.y]


static func _progress(flow: Object) -> String:
	var data: Object = ((flow.call(&"services") as Object).get(&"save") as Object).call(&"get_data") as Object
	var d: Dictionary = (data.call(&"to_dict") as Dictionary).duplicate(true)
	(d.get("stats", {}) as Dictionary).erase("play_time_sec")
	d.erase("updated_at")
	return JSON.stringify(JSON.parse_string(JSON.stringify(d)), "", true)          # 파일에서 읽은 수(실수)와 메모리의 수(정수)가 같은 글자가 되게


static func _want(flow: Object, step: Dictionary, timeout: float) -> bool:
	var want: Dictionary = step.get("want", {})
	if want.is_empty():
		return true
	var sid: String = String(step.get("id", ""))
	var t0: int = Time.get_ticks_msec()
	var bad: PackedStringArray = _differences(flow, want)
	while not bad.is_empty() and Time.get_ticks_msec() - t0 < int(timeout * 1000.0):
		await flow.tree.process_frame
		bad = _differences(flow, want)
	if not bad.is_empty():
		flow.call(&"_finding", "mismatch", sid, {"check": "studio", "want": want, "different": ", ".join(bad), "screen": flow.screen_key()})
		return false
	flow.rec.event({"type": "check", "step": sid, "ok": true, "probe": "studio", "want": want})
	return true


static func _differences(flow: Object, want: Dictionary) -> PackedStringArray:
	var bad := PackedStringArray()
	var studio: Object = (flow.call(&"services") as Object).get(&"studio") as Object
	var doc: Object = studio.get(&"current") as Object
	var board: Object = doc.get(&"board") as Object if doc != null else null
	for key: String in want.keys():
		var v: Variant = want[key]
		var got: Variant = null
		match key:
			"tile", "tile2":
				got = String(board.call(&"tile_at", _cell(v[0]))) if board != null else ""
				v = v[1]
			"entity":
				got = String((board.call(&"entity_at", _cell(v[0])) as Dictionary).get("type", "")) if board != null else ""
				v = v[1]
			"link":
				got = board != null and (board.call(&"links_of", _cell(v[0])) as Array).has(_cell(v[1]))
				v = true
			"solved":
				got = doc != null and not (doc.get(&"solution") as Dictionary).is_empty()
			_:
				got = _shelf_value(flow, studio, key)
		if str(got) != str(v):
			bad.append("%s=%s" % [key, str(got)])
	return bad


static func _shelf_value(flow: Object, studio: Object, key: String) -> Variant:
	var entries: Array = studio.call(&"list_entries")
	match key:
		"count":
			return entries.size()
		"ready":
			return entries.filter(func(e: Object) -> bool: return bool(e.get(&"ready"))).size()
		"stars":
			return int((entries[0] as Object).get(&"best_stars")) if not entries.is_empty() else -1
		"shown_title":
			return _title_is_drawn(flow, entries[0]) if not entries.is_empty() else false
	return null


static func _title_is_drawn(flow: Object, e: Object) -> bool:
	var card: Control = flow.find_target("Card_" + String(e.get(&"studio_id")))
	var l: Label = card.find_child("Title", true, false) as Label if card != null else null
	if l == null or not l.is_visible_in_tree() or l.text.is_empty() or l.text.contains("core."):
		return false
	var root: Window = (flow.tree as SceneTree).root
	for word: Variant in (e.get(&"title_args") as Dictionary).values():            # 고른 두 낱말이 모두 그려져 있나
		if not l.text.contains(root.tr(String(word))):
			return false
	return true


static func _cell(v: Array) -> Vector2i:
	return Vector2i(int(v[0]), int(v[1]))
