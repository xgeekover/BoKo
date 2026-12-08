extends RefCounted
## [자동 대리 점검 AUTO-P4-01 몸통 — class_name 없음, preload로 쓴다] MAN-P4-01(사람 1회 수동 플레이)의 **객관 몫**(Queen D-052·D-073 ·
## PHASE4_PLAN 부록 C · PHASE4_STEP2_BRIEF §4.3): 실제 셸(project.godot 메인 씬 → App.boot → 메인 메뉴)을 띄운 프로세스 안에서 **대본(plan)** 의
## 걸음을 사람과 같은 입력 길로 밟는다 — 마우스 누름·끌기·뗌과 키를 `Viewport.push_input`(SCN-03과 같은 길 — 뷰포트 좌표)으로만 넣는다.
## 게임 노드는 읽기만 한다(이름으로 찾기·공개 메서드 call·속성 읽기). 계층 규칙(ARCHITECTURE R-1·R-2): tools는 presentation 클래스 이름을
## 쓰지 않는다 — 화면은 Main 공개 메서드(`ui`·`content_root`·`scene_manager`)를 이름으로 불러 얻는다.
## **검출기**(걸음마다 · 실행 전체) — 판정은 `analyze_p4_flow.py`가 events.jsonl·stdout.log·종료 코드로 한 번에:
##   ① 크래시: 마지막 줄 `AUTO_P4_01 RESULT:`이 없거나 종료 코드가 0·1이 아님(분석기)
##   ② BokoLog ERROR: 표준 출력·오류의 `[BoKo ERROR]` 줄 · 엔진 `SCRIPT ERROR` 줄(분석기)
##   ③ 전환 막힘(`stuck`): 행동 뒤 기대(화면 ID·보이는 노드·개수)가 상한 안에 오지 않거나 전환이 끝나지 않음
##   ④ 누를 것 못 찾음(`not_found`): 이름이 맞는 보이는 컨트롤이 없음 · 숨음 · 꺼짐 · 넓이 없음 · 화면 밖 · **가림**(가운데로 마우스를
##      옮긴 뒤 `Viewport.gui_get_hovered_control()`이 그 컨트롤(또는 자손)이 아님)
##   ⑤ 화면별 그림(`shot`): 새 화면 열쇠마다 한 장 — 그림이 없거나(창이 그리지 못함) 거의 한 색이면 `blank`(창 실행에서만 판정 — headless는
##      "그림 판정 안 함" 표시)
## **일부러 넣은 고장**(`--fault=`): crash · log_error · stuck · not_found · covered · blank — 그 검출기가 잡는지 보는 고장 시험
##   (`tests/unit/tools/test_auto_p4_01.gd`). 고장 구간은 events.jsonl에 `fault` 사건으로 남는다(분석기가 기대 검출기와 대조).

const PcLog = preload("res://tools/development/auto_playcheck/pc_log.gd")

const STEP_TIMEOUT_S: float = 20.0
const LOCATE_WAIT_MS: int = 5000
const SETTLE_FRAMES: int = 6
const DRAG_STEPS: int = 12
## 빈 그림 판정: 격자 표본(GRID × GRID)의 휘도 최대 − 최소가 이보다 작으면 "거의 한 색"(배경만 — 화면이 그려지지 않음)
const BLANK_RANGE_MAX: float = 0.03
const GRID: int = 24
const FAULTS: PackedStringArray = ["", "crash", "log_error", "stuck", "not_found", "covered", "blank"]
## 고장마다 그것을 잡아야 하는 검출기(분석기와 같은 표 — 고장 시험이 대조)
const FAULT_DETECTOR: Dictionary = {"crash": "crash", "log_error": "log_error", "stuck": "stuck", "not_found": "not_found",
		"covered": "not_found", "blank": "blank"}

var tree: SceneTree = null
var main: Node = null
var rec := PcLog.new()
var fault: String = ""
var fault_step: String = ""              # 고장을 넣을 걸음 id(대본 표의 "fault_at"이 있는 걸음 — 없으면 첫 클릭 걸음)
var can_capture: bool = true             # 그림을 얻을 수 있는가(첫 시도에서 정함 — headless = false)
var findings: Array[Dictionary] = []     # 이 프로세스 안 검출기 결과(stuck · not_found · blank)
var steps_done: int = 0
var screens: Dictionary = {}             # 화면 열쇠 → 그림 파일(상대 경로) 또는 ""(그림 없음)
var _cover: Control = null


# ================================================================================================ 대본 실행
## 대본(걸음 배열)을 처음부터 끝까지. 검출기가 하나라도 걸리면 그 걸음에서 멈춘다(뒤 걸음은 앞 화면에 기대므로). → 끝까지 갔는가
func run_plan(steps: Array) -> bool:
	for s: Variant in steps:
		var step: Dictionary = s
		var sid: String = String(step.get("id", "step%d" % steps_done))
		rec.event({"type": "step", "id": sid, "do": String(step.get("do", ""))})
		if fault != "" and _fault_here(step):
			await _inject_before(step)
		var ok: bool = await _do(step)
		if ok:
			await _visit_screen()
		if not ok:
			rec.event({"type": "step_end", "id": sid, "ok": false})
			return false
		rec.event({"type": "step_end", "id": sid, "ok": true})
		steps_done += 1
	return true


func _fault_here(step: Dictionary) -> bool:
	if fault_step != "":
		return String(step.get("id", "")) == fault_step
	return bool(step.get("fault_at", false))


func _do(step: Dictionary) -> bool:
	var what: String = String(step.get("do", ""))
	var timeout: float = float(step.get("timeout_s", STEP_TIMEOUT_S))
	match what:
		"wait":
			return await expect(step.get("expect", {}) as Dictionary, timeout, String(step.get("id", "")))
		"click":
			var c: Control = await locate(String(step.get("target", "")), String(step.get("id", "")))
			if c == null:
				return false
			await click(c)
			return await expect(step.get("expect", {}) as Dictionary, timeout, String(step.get("id", "")))
		"drag":
			var from: Control = await locate(String(step.get("target", "")), String(step.get("id", "")))
			if from == null:
				return false
			var to: Control = find_target(String(step.get("to", "")))
			if to == null:
				_finding("not_found", String(step.get("id", "")), {"target": String(step.get("to", "")), "reason": "missing"})
				return false
			await drag(center_of(from), drop_point(to, step.get("to_offset", [60, 140]) as Array))
			return await expect(step.get("expect", {}) as Dictionary, timeout, String(step.get("id", "")))
		"key":
			await key(String(step.get("key", "")))
			return await expect(step.get("expect", {}) as Dictionary, timeout, String(step.get("id", "")))
	rec.event({"type": "fatal", "reason": "unknown_step", "do": what})
	return false


# ================================================================================================ 화면 · 대상
## 지금 화면 열쇠: UIManager 맨 위 화면 ID, 없으면 콘텐츠 루트 첫 자식 이름("content:<이름>")
func screen_key() -> String:
	var ui: Node = main.call(&"ui") as Node
	if ui != null:
		var top: String = String(ui.call(&"top_screen_id"))
		if top != "":
			return top
	var content: Node = main.call(&"content_root") as Node
	if content != null:
		for c: Node in content.get_children():
			return "content:" + String(c.name)
	return "none"


func transitioning() -> bool:
	var sm: Node = main.call(&"scene_manager") as Node
	return sm != null and bool(sm.call(&"is_transitioning"))


## 이름 경로 조각(예 "OpenSample" · "ControlBar/Run")으로 **보이는** Control 하나(main 아래 전체 — 화면·콘텐츠 CanvasLayer 포함). 없으면 null
func find_target(spec: String) -> Control:
	if spec == "" or main == null:
		return null
	var leaf: String = spec.get_file()
	var best: Control = null
	for n: Node in main.find_children(leaf, "Control", true, false):
		var path: String = String(main.get_path_to(n))
		if not (path == spec or path.ends_with("/" + spec)):
			continue
		var c: Control = n as Control
		if c.is_visible_in_tree():
			return c
		if best == null:
			best = c
	return best


## 걸음의 대상 찾기 + 누를 수 있는지(④). 못 누르면 not_found 결과를 남기고 null
func locate(spec: String, step_id: String) -> Control:
	var c: Control = null
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < LOCATE_WAIT_MS:   # 화면이 막 열려 대상이 아직 없을 수 있다 — 상한 안에 보이면 된다
		c = find_target(spec)
		if c != null and c.is_visible_in_tree():
			break
		await tree.process_frame
	var vp: Viewport = tree.root
	var why: String = target_problem(c, vp.get_visible_rect())
	if why == "":
		move_to(center_of(c))
		await tree.process_frame
		var hovered: Control = vp.gui_get_hovered_control()
		why = cover_problem(c, hovered)
	if why != "":
		_finding("not_found", step_id, {"target": spec, "reason": why})
		return null
	return c


## 누를 수 없는 이유("" = 누를 수 있음). view = 뷰포트 보이는 사각형
static func target_problem(c: Control, view: Rect2) -> String:
	if c == null:
		return "missing"
	if not c.is_visible_in_tree():
		return "hidden"
	if c is BaseButton and (c as BaseButton).disabled:
		return "disabled"
	var r: Rect2 = Rect2(c.get_global_transform_with_canvas().origin, c.size)
	if not r.has_area():
		return "no_area"
	if not view.encloses(Rect2(r.get_center(), Vector2.ONE)):
		return "outside"
	return ""


## 가운데로 옮긴 마우스가 닿은 컨트롤이 대상(또는 그 자손)이 아니면 "covered by <이름>"
static func cover_problem(c: Control, hovered: Control) -> String:
	if hovered == null:
		return "covered by nothing (mouse reaches no control)"
	if hovered == c or c.is_ancestor_of(hovered):
		return ""
	return "covered by %s" % String(hovered.name)


static func center_of(c: Control) -> Vector2:
	return c.get_global_transform_with_canvas() * (c.size * 0.5)


## 놓을 자리: 대상 컨트롤 왼쪽 위 + 오프셋(음수 = 오른쪽·아래 끝에서 안쪽으로; 대상보다 크면 가운데)
static func drop_point(c: Control, offset: Array) -> Vector2:
	var off := Vector2(float(offset[0]) if offset.size() > 0 else 60.0, float(offset[1]) if offset.size() > 1 else 140.0)
	if off.x < 0.0:
		off.x = c.size.x + off.x
	if off.y < 0.0:
		off.y = c.size.y + off.y
	if off.x < 0.0 or off.y < 0.0 or off.x > c.size.x or off.y > c.size.y:
		off = c.size * 0.5
	return c.get_global_transform_with_canvas() * off


# ================================================================================================ 기대(③ 전환 막힘)
## 기대 = {"screen": id} · {"visible": 이름 조각} · {"count": {"under": 이름 조각, "name": 이름, "n": 수, "exact": bool}} ·
## {"text": {"under": 이름 조각, "key": 번역 키}}(그 아래 보이는 글 = 번역된 글) (여럿이면 모두). 상한 안에 오지 않거나
## 전환이 끝나지 않으면 stuck 결과
func expect(want: Dictionary, timeout_s: float, step_id: String) -> bool:
	if want.is_empty():
		await frames(SETTLE_FRAMES)
		return true
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(timeout_s * 1000.0):
		if not transitioning() and expectation_met(want):
			await frames(SETTLE_FRAMES)
			return true
		await tree.process_frame
	_finding("stuck", step_id, {"want": want, "screen": screen_key(), "transitioning": transitioning(),
			"waited_s": snappedf(float(Time.get_ticks_msec() - t0) / 1000.0, 0.01)})
	return false


func expectation_met(want: Dictionary) -> bool:
	if want.has("screen") and screen_key() != String(want["screen"]):
		return false
	if want.has("visible"):
		var v: Control = find_target(String(want["visible"]))
		if v == null or not v.is_visible_in_tree():
			return false
	if want.has("count"):
		var spec: Dictionary = want["count"]
		var under: Control = find_target(String(spec.get("under", "")))
		if under == null:
			return false
		var got: int = count_named(under, String(spec.get("name", "")))
		if got < int(spec.get("n", 1)) or (bool(spec.get("exact", false)) and got != int(spec.get("n", 1))):
			return false
	if want.has("text"):
		var tspec: Dictionary = want["text"]
		var holder: Control = find_target(String(tspec.get("under", "")))
		if holder == null or not holder.is_visible_in_tree() or not has_text(holder, tree.root.tr(String(tspec.get("key", "")))):
			return false
	return true


## 그 아래 보이는 Label·RichTextLabel·Button 중 글이 want인 것이 있는가(번역된 글 — 화면이 보여 주는 것 그대로)
static func has_text(root: Node, want: String) -> bool:
	if want == "":
		return false
	for n: Node in root.find_children("*", "", true, false):
		if (n is Label or n is RichTextLabel or n is Button) and (n as CanvasItem).is_visible_in_tree():
			if String(n.get(&"text")).strip_edges() == want.strip_edges():
				return true
	return false


static func count_named(root: Node, node_name: String) -> int:
	return root.find_children(node_name, "", true, false).size()


# ================================================================================================ 입력(사람과 같은 길 — Viewport.push_input, 뷰포트 좌표)
func _push(ev: InputEvent) -> void:
	tree.root.push_input(ev, true)


func move_to(at: Vector2, held: bool = false) -> void:
	var ev := InputEventMouseMotion.new()
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	ev.position = at
	ev.global_position = at
	_push(ev)


func button(at: Vector2, down: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = down
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	ev.position = at
	ev.global_position = at
	_push(ev)
	rec.event({"type": "mouse", "down": down, "x": snappedf(at.x, 0.1), "y": snappedf(at.y, 0.1)})


func click(c: Control) -> void:
	var at: Vector2 = center_of(c)
	move_to(at)
	await frames(1)
	if fault == "stuck" and _stuck_armed:
		rec.event({"type": "fault", "fault": "stuck", "note": "click swallowed (button does nothing)"})
		_stuck_armed = false
		return
	button(at, true)
	await frames(2)
	button(at, false)
	await frames(2)


func drag(from: Vector2, to: Vector2) -> void:
	move_to(from)
	await frames(1)
	button(from, true)
	await frames(1)
	for i: int in range(1, DRAG_STEPS + 1):
		move_to(from.lerp(to, float(i) / float(DRAG_STEPS)), true)
		await frames(1)
	await frames(1)
	button(to, false)
	await frames(3)


const KEYS: Dictionary = {"ESCAPE": KEY_ESCAPE, "ENTER": KEY_ENTER, "SPACE": KEY_SPACE, "TAB": KEY_TAB, "F5": KEY_F5}


func key(key_name: String) -> void:
	var code: Key = KEYS.get(key_name, KEY_NONE)
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = true
	_push(ev)
	await frames(1)
	var up := ev.duplicate() as InputEventKey
	up.pressed = false
	_push(up)
	await frames(2)
	rec.event({"type": "key", "key": key_name})


func frames(n: int) -> void:
	for i: int in range(n):
		await tree.process_frame


# ================================================================================================ ⑤ 화면별 그림
## 새 화면 열쇠면 한 장 — 그림 통계로 빈 그림 판정(창 실행에서만)
func _visit_screen() -> void:
	var k: String = screen_key()
	if screens.has(k):
		return
	await frames(2)
	var img: Image = await capture()
	var rel: String = ""
	if img == null:
		screens[k] = ""
		rec.event({"type": "shot", "screen": k, "file": "", "judged": false, "note": "no picture (headless or the window cannot draw)"})
		return
	if fault == "blank" and _blank_armed:
		img = Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGB8)
		img.fill(Color(0.2, 0.2, 0.2))
		rec.event({"type": "fault", "fault": "blank", "note": "picture replaced by one colour (window drew nothing)"})
		_blank_armed = false
	var stats: Dictionary = picture_stats(img)
	rel = "shots/%02d_%s.png" % [screens.size(), safe_name(k)]
	img.save_png(rec.out_dir.path_join(rel))
	screens[k] = rel
	rec.event({"type": "shot", "screen": k, "file": rel, "judged": true, "lum_range": stats["range"], "lum_mean": stats["mean"]})
	if is_blank(stats):
		_finding("blank", "screen:" + k, {"screen": k, "file": rel, "lum_range": stats["range"]})


## 그린 다음 프레임의 뷰포트 그림(얻지 못하면 null — headless·그리지 못하는 창)
func capture() -> Image:
	if not can_capture:
		return null
	var got: Array[bool] = [false]
	var cb := func() -> void: got[0] = true
	RenderingServer.frame_post_draw.connect(cb, CONNECT_ONE_SHOT)
	for i: int in range(30):
		await tree.process_frame
		if got[0]:
			break
	if RenderingServer.frame_post_draw.is_connected(cb):
		RenderingServer.frame_post_draw.disconnect(cb)
	var img: Image = tree.root.get_texture().get_image() if got[0] else null
	if img == null or img.is_empty():
		can_capture = false
		return null
	return img


## 격자 표본 휘도 → {"range": 최대−최소, "mean": 평균}
static func picture_stats(img: Image) -> Dictionary:
	var lo: float = INF
	var hi: float = -INF
	var sum: float = 0.0
	var n: int = 0
	for gy: int in range(GRID):
		for gx: int in range(GRID):
			var px: int = clampi(int((float(gx) + 0.5) / float(GRID) * float(img.get_width())), 0, img.get_width() - 1)
			var py: int = clampi(int((float(gy) + 0.5) / float(GRID) * float(img.get_height())), 0, img.get_height() - 1)
			var l: float = img.get_pixel(px, py).get_luminance()
			lo = minf(lo, l)
			hi = maxf(hi, l)
			sum += l
			n += 1
	return {"range": snappedf(hi - lo, 0.0001), "mean": snappedf(sum / float(maxi(1, n)), 0.0001)}


static func is_blank(stats: Dictionary) -> bool:
	return float(stats.get("range", 0.0)) < BLANK_RANGE_MAX


static func safe_name(s: String) -> String:
	var out: String = s.to_lower()
	for ch: String in [" ", "/", ":", "(", ")", ",", "#", "@", "."]:
		out = out.replace(ch, "_")
	return out.left(40)


# ================================================================================================ 고장 넣기
var _stuck_armed: bool = false
var _blank_armed: bool = false


func _inject_before(step: Dictionary) -> void:
	var sid: String = String(step.get("id", ""))
	match fault:
		"crash":
			rec.event({"type": "fault", "fault": "crash", "step": sid, "note": "process ends abruptly without the result line"})
			rec.close()
			tree.quit(134)                       # 결과 줄 없이 끝 — 크래시와 같은 모습(분석기 ①)
			await frames(600)                    # quit 뒤 더 걷지 않게
		"log_error":
			rec.event({"type": "fault", "fault": "log_error", "step": sid})
			push_error("[BoKo ERROR] auto_p4_01: injected fault (log_error) — same line form as ConsoleLogSink")
		"stuck":
			_stuck_armed = true                  # 이 걸음의 클릭을 삼킨다 — 아무 일도 하지 않는 단추(③)
		"not_found":
			var c: Control = find_target(String(step.get("target", "")))
			if c != null:
				c.visible = false                # 대상이 사라짐(④ hidden/missing)
			rec.event({"type": "fault", "fault": "not_found", "step": sid, "target": String(step.get("target", ""))})
		"covered":
			_cover = Control.new()               # 대상 위를 덮는 투명 판(마우스를 막음 — ④ covered)
			_cover.name = "AutoP4FaultCover"
			_cover.mouse_filter = Control.MOUSE_FILTER_STOP
			_cover.set_anchors_preset(Control.PRESET_FULL_RECT)
			var layer := CanvasLayer.new()
			layer.layer = 120
			layer.name = "AutoP4FaultLayer"
			layer.add_child(_cover)
			tree.root.add_child(layer)
			await frames(2)
			rec.event({"type": "fault", "fault": "covered", "step": sid})
		"blank":
			_blank_armed = true


func _finding(detector: String, step_id: String, data: Dictionary) -> void:
	var f: Dictionary = {"type": "finding", "detector": detector, "step": step_id}
	f.merge(data)
	findings.append(f)
	rec.event(f)


func meta() -> Dictionary:
	return {"format": "boko.auto_p4_01", "fault": fault, "steps_done": steps_done, "screens": screens, "findings": findings,
		"can_capture": can_capture}
