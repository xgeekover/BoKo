extends RefCounted
## [자동 대리 점검 P6 걸음 — class_name 없음, preload로 쓴다] (P6-I0 — PHASE6_STEP15_BRIEF §3 19 · 단계 1b 새 화면) p4_flow가 모르는 걸음을 여기서 밟는다
## (p4_flow._do가 넘긴다 — flow = 그 실행의 P4Flow: 입력·찾기·기대·결과 기록을 같이 쓴다). 게임 노드는 읽기만 한다(이름으로 찾기 · 공개 메서드 call ·
## 속성 읽기) — presentation 클래스 이름을 쓰지 않는다(R-1·R-2, p4_flow 머리와 같은 규칙).
## 걸음:
##   tool_setup  — 셸 서비스에 도구 시계(SkipClock)·도구 음성(LogSpeech)을 끼운다(p6_tools.gd) + 업적·진행 사건 세기 시작
##   seed_coins  — {"coins"}: (개발 반복 대본 p6_menu만) 저장 코인을 그 값으로 — 대리 점검 본 대본(p6_tour)은 쓰지 않는다(코인은 W1을 깨서 번다)
##   time_skip   — {"minutes"}: 도구 시계를 그만큼 앞으로(쉬어 가기 시계가 다음 poll에 본다) → expect
##   hold        — {"target", "hold_s"}: 마우스로 누른 채 hold_s초(실시간) → 뗌 → expect(보호자 공간 「어른이 2초 꾹」)
##   kbd_hold    — {"target", "key", "hold_s"}: Tab으로 대상에 초점(kbd_press와 같은 길) → 그 키를 누른 채 hold_s초 → 뗌 → expect
##   kbd_tag     — {"world"}: 월드맵 섬 이름표를 키보드로 — Tab으로 골라진 이름표(유일한 Tab 정지점 — RB-07)에 닿고 ←/→로 그 섬까지 → expect
##   walk_pick   — {"bell"}: 허브 보코를 W·A·S·D로 그 바람방울 마커 쪽으로(walk_to와 같은 걸음 규칙) — 그 방울이 그려진 목록에서 빠질 때까지(주움)
##   probe       — {"probe", "want"}: 값 확인(맞지 않으면 ⑥ mismatch) — progress · equipped · hat(리그 모자 모양 적기·같음·다름) · disabled ·
##                 voices · spoken · break_card · coins_mark · coins_gain · bells · label · achievement · guide_stage

const P6Tools = preload("res://tools/development/auto_playcheck/p6_tools.gd")
const PcInput = preload("res://tools/development/auto_playcheck/pc_input.gd")
const KINDS: PackedStringArray = ["tool_setup", "seed_coins", "time_skip", "hold", "kbd_hold", "kbd_tag", "walk_pick", "probe"]
const TAG_PREFIX: String = "Tag_"
const MAX_ARROWS: int = 12
const KBD_MAX_TABS: int = 60
const WALK_CHECK_MS: int = 1200
const WALK_MIN_PROGRESS: float = 0.25
const WALK_SIDESTEP_MS: int = 700
const WALK_MAX_SIDESTEPS: int = 10

var tools: Dictionary = {}               # {"clock": SkipClock, "speech": LogSpeech}
var achievements_seen: Array[String] = []
var levels_seen: int = 0
var marks: Dictionary = {}               # coins_mark 이름 → 그때 코인
var hat_marks: Dictionary = {}           # hat mark 이름 → 모자 메시 모양


static func handles(what: String) -> bool:
	return KINDS.has(what)


func run(flow: Object, step: Dictionary, timeout: float) -> bool:
	var sid: String = String(step.get("id", ""))
	match String(step.get("do", "")):
		"tool_setup":
			return _tool_setup(flow, sid)
		"seed_coins":
			var sv: Object = flow.call(&"services") as Object
			var data: Object = (sv.get(&"save") as Object).call(&"get_data") as Object if sv != null else null
			if data == null:
				return false
			data.set(&"coins", int(step.get("coins", 0)))
			flow.rec.event({"type": "seed", "step": sid, "coins": int(step.get("coins", 0))})
			return true
		"time_skip":
			var sc: Object = tools.get("clock", null) as Object
			if sc == null:
				flow.call(&"_finding", "stuck", sid, {"reason": "time_skip before tool_setup"})
				return false
			sc.call(&"skip_minutes", float(step.get("minutes", 0.0)))
			flow.rec.event({"type": "time_skip", "step": sid, "minutes": float(step.get("minutes", 0.0))})
			return await flow.expect(step.get("expect", {}) as Dictionary, timeout, sid)
		"hold":
			return await _hold(flow, step, timeout)
		"kbd_hold":
			return await _kbd_hold(flow, step, timeout)
		"kbd_tag":
			return await _kbd_tag(flow, step, timeout)
		"walk_pick":
			return await _walk_pick(flow, step, timeout)
		"probe":
			return await _probe(flow, step, timeout)
	return false


# ================================================================================================ 도구
func _tool_setup(flow: Object, sid: String) -> bool:
	var svc: Object = flow.call(&"services") as Object
	if svc == null:
		flow.call(&"_finding", "stuck", sid, {"reason": "no shell services"})
		return false
	tools = P6Tools.install(svc)
	var events: Object = svc.get(&"events") as Object
	if events != null:
		(events.get(&"achievement_unlocked") as Signal).connect(_on_achievement)
		(events.get(&"progress_changed") as Signal).connect(_on_progress)
	flow.rec.event({"type": "tool_setup", "step": sid, "clock": "SkipClock", "speech": "LogSpeech"})
	return true


func _on_achievement(id: StringName) -> void:
	achievements_seen.append(String(id))


func _on_progress(change: Object) -> void:
	if change != null and String(change.get(&"kind")) == "level":
		levels_seen += 1


# ================================================================================================ 누른 채
func _hold(flow: Object, step: Dictionary, timeout: float) -> bool:
	var sid: String = String(step.get("id", ""))
	var c: Control = await flow.locate(String(step.get("target", "")), sid)
	if c == null:
		return false
	var at: Vector2 = flow.call(&"press_point", c, []) as Vector2
	flow.move_to(at)
	await flow.frames(1)
	flow.button(at, true)
	await _real_wait(flow, float(step.get("hold_s", 2.3)))
	flow.button(at, false)
	await flow.frames(2)
	flow.rec.event({"type": "hold", "step": sid, "target": String(step.get("target", "")), "s": float(step.get("hold_s", 2.3))})
	return await flow.expect(step.get("expect", {}) as Dictionary, timeout, sid)


func _kbd_hold(flow: Object, step: Dictionary, timeout: float) -> bool:
	var sid: String = String(step.get("id", ""))
	var spec: String = String(step.get("target", ""))
	var c: Control = null
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 5000:
		c = flow.find_target(spec)
		if c != null and c.is_visible_in_tree():
			break
		await flow.tree.process_frame
	if c == null:
		flow.call(&"_finding", "not_found", sid, {"target": spec, "reason": "missing"})
		return false
	var tabs: int = 0
	while tabs < KBD_MAX_TABS:
		var owner: Control = flow.tree.root.gui_get_focus_owner()
		if owner != null and (owner == c or c.is_ancestor_of(owner)):
			break
		await flow.key("TAB")
		tabs += 1
	var focused: Control = flow.tree.root.gui_get_focus_owner()
	if focused == null or not (focused == c or c.is_ancestor_of(focused)):
		flow.call(&"_finding", "not_found", sid, {"target": spec, "reason": "keyboard: Tab never reached", "tabs": tabs})
		return false
	var inp := PcInput.new()
	var key_name: String = String(step.get("key", "SPACE"))
	inp.key(key_name, true)
	await _real_wait(flow, float(step.get("hold_s", 2.3)))
	inp.key(key_name, false)
	await flow.frames(2)
	flow.rec.event({"type": "kbd_hold", "step": sid, "target": spec, "key": key_name, "tabs": tabs, "s": float(step.get("hold_s", 2.3))})
	return await flow.expect(step.get("expect", {}) as Dictionary, timeout, sid)


func _kbd_tag(flow: Object, step: Dictionary, timeout: float) -> bool:
	var sid: String = String(step.get("id", ""))
	var want: String = TAG_PREFIX + String(step.get("world", ""))
	var tabs: int = 0
	while tabs < KBD_MAX_TABS and not _focus_name(flow).begins_with(TAG_PREFIX):
		await flow.key("TAB")
		tabs += 1
	if not _focus_name(flow).begins_with(TAG_PREFIX):
		flow.call(&"_finding", "not_found", sid, {"target": want, "reason": "keyboard: Tab never reached an island tag", "tabs": tabs})
		return false
	var arrows: int = 0
	for dir: String in ["LEFT", "RIGHT"]:
		var n: int = 0
		while _focus_name(flow) != want and n < MAX_ARROWS:
			await flow.key(dir)
			n += 1
			arrows += 1
		if _focus_name(flow) == want:
			break
	if _focus_name(flow) != want:
		flow.call(&"_finding", "not_found", sid, {"target": want, "reason": "keyboard: arrows never reached the tag", "focus": _focus_name(flow)})
		return false
	flow.rec.event({"type": "kbd_focus", "step": sid, "target": want, "tabs": tabs, "arrows": arrows})
	return await flow.expect(step.get("expect", {}) as Dictionary, timeout, sid)


func _focus_name(flow: Object) -> String:
	var owner: Control = flow.tree.root.gui_get_focus_owner()
	return String(owner.name) if owner != null else ""


func _real_wait(flow: Object, seconds: float) -> void:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(seconds * 1000.0):
		await flow.tree.process_frame


# ================================================================================================ 바람방울 줍기
func _walk_pick(flow: Object, step: Dictionary, timeout_s: float) -> bool:
	var sid: String = String(step.get("id", ""))
	var bell: StringName = StringName(String(step.get("bell", "")))
	var hub: Node = flow.call(&"hub_node") as Node
	var player: Node3D = hub.call(&"get_player") as Node3D if hub != null else null
	var cam: Node = hub.call(&"get_camera_controller") as Node if hub != null else null
	var bells: Node = hub.call(&"get_bells") as Node if hub != null and hub.has_method(&"get_bells") else null
	var marker: Node3D = bells.call(&"get_marker", bell) as Node3D if bells != null else null
	if player == null or cam == null or bells == null or marker == null:
		flow.call(&"_finding", "stuck", sid, {"reason": "no hub, player, camera, bells or bell marker", "bell": String(bell)})
		return false
	if not Array(bells.call(&"get_drawn_ids")).has(bell):
		flow.rec.event({"type": "walk_pick", "step": sid, "bell": String(bell), "ok": true, "note": "not drawn (already picked or hidden)"})
		return true
	var inp := PcInput.new()
	var t0: int = Time.get_ticks_msec()
	var start: Vector3 = player.global_position
	var last_check: int = t0
	var last_pos: Vector3 = start
	var sidesteps: int = 0
	var side_until: int = 0
	var side_dir: Vector3 = Vector3.ZERO
	var jumped: int = 0
	while Time.get_ticks_msec() - t0 < int(timeout_s * 1000.0):
		if not Array(bells.call(&"get_drawn_ids")).has(bell):
			inp.release_all()
			await flow.frames(6)
			flow.rec.event({"type": "walk_pick", "step": sid, "bell": String(bell), "ok": true, "ms": Time.get_ticks_msec() - t0,
				"sidesteps": sidesteps, "jumps": jumped})
			return true
		var to: Vector3 = marker.global_position - player.global_position
		var up: float = to.y
		to.y = 0.0
		var now: int = Time.get_ticks_msec()
		if now < side_until:
			inp.steer(side_dir, false, float(cam.call(&"get_view_yaw")))
		else:
			inp.steer(to, false, float(cam.call(&"get_view_yaw")))
		inp.guard()
		if to.length() < 1.2 and up > 1.0 and not inp.is_held("SPACE"):        # 높은 방울 = 그 밑에서 뛴다(사람과 같은 Space)
			inp.key("SPACE", true)
			jumped += 1
		elif inp.is_held("SPACE"):
			inp.key("SPACE", false)
		if now - last_check >= WALK_CHECK_MS:
			var moved: float = Vector2(player.global_position.x - last_pos.x, player.global_position.z - last_pos.z).length()
			if moved < WALK_MIN_PROGRESS and now >= side_until and to.length() > 0.6:
				sidesteps += 1
				if sidesteps > WALK_MAX_SIDESTEPS:
					break
				side_dir = to.cross(Vector3.UP) * (1.0 if sidesteps % 2 == 1 else -1.0)
				side_until = now + WALK_SIDESTEP_MS
			last_check = now
			last_pos = player.global_position
		await flow.tree.physics_frame
	inp.release_all()
	flow.call(&"_finding", "stuck", sid, {"reason": "bell never picked", "bell": String(bell), "sidesteps": sidesteps, "jumps": jumped,
		"at": [snappedf(player.global_position.x, 0.01), snappedf(player.global_position.y, 0.01), snappedf(player.global_position.z, 0.01)],
		"target": [snappedf(marker.global_position.x, 0.01), snappedf(marker.global_position.y, 0.01), snappedf(marker.global_position.z, 0.01)]})
	return false


# ================================================================================================ 값 확인(⑥ mismatch)
func _probe(flow: Object, step: Dictionary, timeout: float) -> bool:
	var sid: String = String(step.get("id", ""))
	if String(step.get("probe", "")) == "voices":
		await flow.capture()                 # 창이 그리는가를 먼저 정한다(can_capture — headless면 판정 없이 적기만)
	var t0: int = Time.get_ticks_msec()
	var got: Dictionary = {}
	while true:
		got = _observe(flow, step)
		if bool(got.get("ok", false)) or Time.get_ticks_msec() - t0 > int(timeout * 1000.0):
			break
		await flow.tree.process_frame
	if bool(got.get("ok", false)):
		var ev: Dictionary = {"type": "check", "step": sid, "ok": true, "probe": String(step.get("probe", ""))}
		ev.merge(got)
		flow.rec.event(ev)
		return true
	var f: Dictionary = {"check": "probe:" + String(step.get("probe", "")), "want": step.get("want", {}), "screen": flow.screen_key()}
	f.merge(got)
	flow.call(&"_finding", "mismatch", sid, f)
	return false


func _observe(flow: Object, step: Dictionary) -> Dictionary:
	var svc: Object = flow.call(&"services") as Object
	if svc == null:
		return {"ok": false, "got": "no services"}
	var want: Dictionary = step.get("want", {}) as Dictionary
	var save: Object = svc.get(&"save") as Object
	var data: Object = save.call(&"get_data") as Object if save != null else null
	var prog: Object = svc.get(&"progression") as Object
	match String(step.get("probe", "")):
		"progress":                       # {"achievements_at_least", "level_at_least", "events_at_least"}
			var ach: Dictionary = data.get(&"achievements") as Dictionary
			var lv: int = int((prog.call(&"level_progress") as Dictionary).get("level", 0)) if prog != null and prog.has_method(&"level_progress") else 0
			var ok: bool = ach.size() >= int(want.get("achievements_at_least", 0)) and lv >= int(want.get("level_at_least", 0)) \
					and achievements_seen.size() >= int(want.get("events_at_least", 0))
			return {"ok": ok, "achievements": ach.size(), "level": lv, "xp": int(data.get(&"xp_total")), "coins": int(data.get(&"coins")),
				"unlock_events": achievements_seen.size(), "level_events": levels_seen, "first_ids": achievements_seen.slice(0, 6)}
		"equipped":                       # {"slot", "id"}
			var eq: Dictionary = data.get(&"equipped") as Dictionary
			var cur: String = str(eq.get(String(want.get("slot", "")), ""))
			return {"ok": cur == String(want.get("id", "")), "got": cur}
		"hat":                            # {"where": status|hub|puzzle, "mark"|"same_as"|"differs_from": 이름} — 그 리그 모자 메시 모양(AABB 크기)
			var rig: Node = _rig(flow, String(want.get("where", "hub")))
			var node: Node = rig.call(&"get_cosmetic_node", &"hat") as Node if rig != null and rig.has_method(&"get_cosmetic_node") else null
			var mesh: Mesh = node.get(&"mesh") as Mesh if node != null else null
			if mesh == null:
				return {"ok": false, "got": "no hat mesh", "rig": String(rig.name) if rig != null else ""}
			var sig: String = "%s|%d" % [str(mesh.get_aabb().size.snapped(Vector3.ONE * 0.001)), mesh.get_surface_count()]
			if want.has("mark"):
				hat_marks[String(want["mark"])] = sig
				return {"ok": true, "hat": sig}
			if want.has("same_as"):
				return {"ok": sig == String(hat_marks.get(String(want["same_as"]), "")), "hat": sig,
					"want_hat": hat_marks.get(String(want["same_as"]), "")}
			return {"ok": sig != String(hat_marks.get(String(want.get("differs_from", "")), sig)), "hat": sig,
				"not_hat": hat_marks.get(String(want.get("differs_from", "")), "")}
		"disabled":                       # {"target", "disabled": bool}
			var c: Control = flow.find_target(String(want.get("target", "")))
			if not (c is BaseButton):
				return {"ok": false, "got": "no button"}
			return {"ok": (c as BaseButton).disabled == bool(want.get("disabled", true)), "disabled": (c as BaseButton).disabled}
		"spoken":                         # {"at_least"} — 도구 음성이 받은 문장 수
			var sp: Object = tools.get("speech", null) as Object
			var said: Array = sp.get(&"said") as Array if sp != null else []
			return {"ok": said.size() >= int(want.get("at_least", 1)), "said": said.size(),
				"last": (said[-1] as Dictionary).get("text", "") if not said.is_empty() else ""}
		"break_card":                     # {"showing": bool}
			var clock: Node = _break_clock(flow)
			if clock == null:
				return {"ok": false, "got": "no BreakReminderClock"}
			var showing: bool = bool(clock.call(&"is_card_showing"))
			return {"ok": showing == bool(want.get("showing", true)), "showing": showing, "elapsed_ms": int(clock.call(&"elapsed_msec")),
				"interval_min": int(clock.call(&"interval_minutes")), "opened": int(clock.call(&"opened_count"))}
		"coins_mark":                     # {"name"} — 지금 코인을 적어 둔다(늘 맞음)
			marks[String(want.get("name", "m"))] = int(data.get(&"coins"))
			return {"ok": true, "coins": int(data.get(&"coins"))}
		"coins_gain":                     # {"since", "at_least"}
			var gain: int = int(data.get(&"coins")) - int(marks.get(String(want.get("since", "m")), 0))
			return {"ok": gain >= int(want.get("at_least", 1)), "gain": gain}
		"bells":                          # {"world", "picked_at_least"} — 저장 progress.worlds[id].hub_collectibles
			var picked: PackedStringArray = (save.call(&"get_progress_view") as Object).call(&"get_hub_collectibles",
					StringName(String(want.get("world", "")))) as PackedStringArray
			return {"ok": picked.size() >= int(want.get("picked_at_least", 1)), "picked": picked.size()}
		"voices":                         # {"locale", "at_least"} — 셸이 조립한 읽어 주기 포트(도구 음성을 끼우기 전 — 브리프 3절 1 창 확인)
			var port: Object = svc.get(&"speech") as Object
			var n_voices: int = (port.call(&"list_voices", String(want.get("locale", "ko"))) as PackedStringArray).size() if port != null else -1
			var windowed: bool = bool(flow.get(&"can_capture"))      # headless = 운영체제 음성 없음 — 판정하지 않고 적기만
			return {"ok": n_voices >= int(want.get("at_least", 1)) or not windowed, "voices": n_voices, "judged": windowed,
				"port": (port.get_script() as Script).resource_path.get_file() if port != null and port.get_script() != null else ""}
		"label":                          # {"target", "contains"} — 그려진 글(보이는 Label·Button)
			var c2: Control = flow.find_target(String(want.get("target", "")))
			var txt: String = str(c2.get(&"text")) if c2 != null else "<none>"
			return {"ok": c2 != null and c2.is_visible_in_tree() and txt.contains(String(want.get("contains", ""))), "text": txt}
		"achievement":                    # {"id"} — 저장 achievements에 있다
			var got_ach: Dictionary = data.get(&"achievements") as Dictionary
			return {"ok": got_ach.has(String(want.get("id", ""))), "achievements": got_ach.size()}
		"guide_stage":                    # {"stage_id"} — 맨 위 배움 노트가 이 스테이지로 열렸다
			var top: Node = (flow.main.call(&"ui") as Node).call(&"get_top_screen") as Node
			var st: String = str(top.call(&"get_stage_id")) if top != null and top.has_method(&"get_stage_id") else "<none>"
			return {"ok": st == String(want.get("stage_id", "")), "got": st}
	return {"ok": false, "got": "unknown probe"}


func _rig(flow: Object, where: String) -> Node:
	if where == "hub":
		var hub: Node = flow.call(&"hub_node") as Node
		var pl: Node = hub.call(&"get_player") as Node if hub != null else null
		return pl.call(&"get_rig") as Node if pl != null else null
	if where == "status":                # 보코 상태 미리보기(SubViewport 안 「Boko」)
		var top: Node = (flow.main.call(&"ui") as Node).call(&"get_top_screen") as Node
		for n: Node in (top.find_children("Boko", "Node3D", true, false) if top != null else []):
			if n.has_method(&"get_cosmetic_node"):
				return n
		return null
	for n: Node in flow.main.find_children("*", "", true, false):
		if n.has_method(&"get_presenter") and n.has_method(&"note_input"):      # 퍼즐 무대(3D 호스트 안)
			var pr: Node = n.call(&"get_presenter") as Node
			var av: Object = pr.call(&"get_actor_view") as Object if pr != null else null
			return av.call(&"get_rig") as Node if av != null else null
	return null


func _break_clock(flow: Object) -> Node:
	var ui: Node = flow.main.call(&"ui") as Node
	if ui == null:
		return null
	for n: Node in ui.find_children("*", "", true, false):
		if n.has_method(&"is_card_showing") and n.has_method(&"opened_count"):
			return n
	return null
