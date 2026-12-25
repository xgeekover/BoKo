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
##   walk_pick   — {"bell", "via"?: [{"marker", "offset": [dx, dz], "near"?: m}]}: 허브 보코를 W·A·S·D(+ 막히면 Space 뛰기 · 옆걸음)로 길목을 거쳐 그 바람방울
##                 마커 쪽으로 — 그 방울이 그려진 목록에서 빠질 때까지(주움 = 제품 판정)
##                 섬 밖으로 떨어져 돌아오면 첫 길목부터 다시 걷고, 떨어진 수를 `falls`로 적는다(숨기지 않는다)
##   probe       — {"probe", "want"}: 값 확인(맞지 않으면 ⑥ mismatch) — progress · equipped · hat(리그 모자 모양 적기·같음·다름) · disabled ·
##                 voices · spoken · break_card · coins_mark · coins_gain · bells · label · achievement · guide_stage ·
##                 (P6-D) notices(업적 알림이 **그려졌는가** — 풀린 업적 수 ≤ 보상 화면에 그린 배지 + 업적 토스트, 레벨 업 배너 수)
##   kbd_tile    — (P6-D 키보드만) {"block"}: Tab으로 팔레트(PaletteView)에 초점 → ↓/↑로 그 블록 타일까지(팔레트의 키보드 고름) → Enter(커서 자리에 넣기) → expect
## (P6-D) **그려진 알림 지켜보기**: tool_setup 뒤 6틀마다 맨 위 화면이 보상(공개 get_shown)이면 그린 레벨 업(level > 0)·배지 id를, 지금 토스트가 업적 토스트면
##   (UIManager.get_toast_node · 메타 toast_kind)를 그 노드마다 한 번 센다 — 서비스 사건(achievement_unlocked · level)과 대조해 "알림과 저장 둘 다"를 본다

const P6Tools = preload("res://tools/development/auto_playcheck/p6_tools.gd")
const PcInput = preload("res://tools/development/auto_playcheck/pc_input.gd")
const BokoSep = preload("res://tools/development/auto_playcheck/boko_sep.gd")
const KINDS: PackedStringArray = ["tool_setup", "seed_coins", "time_skip", "hold", "kbd_hold", "kbd_tag", "walk_pick", "probe", "kbd_tile", "boko_sep"]
const PALETTE: String = "PaletteView"
const KBD_MAX_ARROWS: int = 80
const WATCH_EVERY: int = 6
const TOAST_KIND_ACHIEVEMENT: String = "achievement"
const REWARD_SCREEN: String = "reward"
const FOCUS_LOST_REASON: String = "keyboard: focus lost after the key press (no focus owner — Tab and arrows go nowhere)"
const TAG_PREFIX: String = "Tag_"
const MAX_ARROWS: int = 12
const KBD_MAX_TABS: int = 60
const WALK_CHECK_MS: int = 1200
const WALK_MIN_PROGRESS: float = 0.25
const WALK_SIDESTEP_MS: int = 700
const WALK_MAX_STALLS: int = 18
const PICK_NEAR: float = 0.5             # 줍는 수평 거리(0.8 m — DATA_MODEL §8.2.2) 안쪽으로 넉넉히
const PICK_UP_MIN: float = 0.3           # 이보다 낮으면(발 위 0.3 m 아래) 줍지 않는다(DATA_MODEL §8.2.2 높이 창)
const PICK_UP_MAX: float = 1.7           # 방울이 이만큼보다 높으면 밑에서 뛴다(줍는 높이 창 0.3~1.8 m)
const CIRCLE_R: float = 0.7             # 줍는 수평 거리 0.8 m 안
const CIRCLE_NEAR: float = 0.2
const CIRCLE_STEPS: int = 12
const CIRCLE_STEP_MS: int = 2500
const RAISED_UP: float = 1.45           # 마커가 서는 면 위 약 1.3 m(콘텐츠 N-C02) — 이보다 높으면 방울이 바위·분수 같은 높은 면 위
const RAISED_NEAR: float = 2.0
const JUMP_HOLD_MS: int = 250
const JUMP_GAP_MS: int = 600
const VIA_NEAR: float = 0.7

var tools: Dictionary = {}               # {"clock": SkipClock, "speech": LogSpeech}
var achievements_seen: Array[String] = []
var levels_seen: int = 0
var marks: Dictionary = {}               # coins_mark 이름 → 그때 코인
var hat_marks: Dictionary = {}           # hat mark 이름 → 모자 메시 모양
var drawn_badges: Dictionary = {}        # (P6-D) 보상 화면에 그린 배지 id → true
var level_banners: int = 0               # (P6-D) 레벨 업 배너를 그린 보상 화면 수
var level_drawn: Array[int] = []         # (P6-D) 그 배너의 레벨 값
var achievement_toasts: int = 0          # (P6-D) 그려진 업적 토스트 수(노드마다 한 번)
var _seen_rewards: Dictionary = {}       # 보상 화면 노드 id → true(한 번만 센다)
var _seen_toasts: Dictionary = {}
var _watch_tick: int = 0
var _flow: Object = null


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
		"kbd_tile":
			return await _kbd_tile(flow, step, timeout)
		"boko_sep":                                          # (P6-D BUG-0064) 그 자리 보코 ↔ 타일 화면 분리 실측(boko_sep.gd)
			return await BokoSep.measure(flow, step, _rig(flow, String(step.get("where", ""))) as Node3D)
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
	_flow = flow
	if not flow.tree.process_frame.is_connected(_watch):
		flow.tree.process_frame.connect(_watch)
	flow.rec.event({"type": "tool_setup", "step": sid, "clock": "SkipClock", "speech": "LogSpeech"})
	return true


## 끝낼 때 대본 몸통과 서로 붙잡은 고리를 푼다(RefCounted 고리 — 풀지 않으면 대본이 끝난 뒤에도 남아 엔진 종료 줄에 섞인다, BUG-0141)
func release() -> void:
	if _flow != null:
		var tree: SceneTree = _flow.get(&"tree") as SceneTree
		if tree != null and tree.process_frame.is_connected(_watch):
			tree.process_frame.disconnect(_watch)
	_flow = null
	tools.clear()


## (P6-D) 그려진 알림 — 보상 화면(get_shown — 그린 값)의 레벨 업 배너·배지 · 업적 토스트(머리 주석)
func _watch() -> void:
	_watch_tick += 1
	if _watch_tick % WATCH_EVERY != 0 or _flow == null or _flow.main == null:
		return
	var ui: Node = _flow.main.call(&"ui") as Node
	if ui == null:
		return
	var top: Node = ui.call(&"get_top_screen") as Node
	if top != null and String(ui.call(&"top_screen_id")) == REWARD_SCREEN and top.has_method(&"get_shown"):
		var shown: Dictionary = top.call(&"get_shown") as Dictionary
		for b: Variant in (shown.get("badges", []) as Array):
			if not drawn_badges.has(String(b)):
				drawn_badges[String(b)] = true
				_flow.rec.event({"type": "notice", "what": "badge", "id": String(b)})
		var key: int = top.get_instance_id()
		if int(shown.get("level", 0)) > 0 and not _seen_rewards.has(key):
			_seen_rewards[key] = true
			level_banners += 1
			level_drawn.append(int(shown.get("level", 0)))
			_flow.rec.event({"type": "notice", "what": "level_banner", "level": int(shown.get("level", 0))})
	var toast: Control = ui.call(&"get_toast_node") as Control
	if toast != null and toast.is_visible_in_tree() and String(toast.get_meta(&"toast_kind", "")) == TOAST_KIND_ACHIEVEMENT:
		var tid: int = toast.get_instance_id()
		if not _seen_toasts.has(tid):
			_seen_toasts[tid] = true
			achievement_toasts += 1
			var txt: PackedStringArray = PackedStringArray()
			for l: Node in toast.find_children("*", "Label", true, false):
				if (l as Label).is_visible_in_tree() and not String((l as Label).text).strip_edges().is_empty():
					txt.append(String((l as Label).text).strip_edges())
			_flow.rec.event({"type": "notice", "what": "achievement_toast", "text": " | ".join(txt)})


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


## (P6-D 키보드만) 팔레트에 Tab으로 초점 → ↓/↑로 그 블록 타일 → Enter. 블록 = 팔레트 키보드 고름(keyboard_tile)의 payload.block_id
func _kbd_tile(flow: Object, step: Dictionary, timeout: float) -> bool:
	var sid: String = String(step.get("id", ""))
	var want: String = String(step.get("block", ""))
	var pal: Control = flow.find_target(PALETTE)
	if pal == null or not pal.is_visible_in_tree():
		flow.call(&"_finding", "not_found", sid, {"target": PALETTE, "reason": "missing"})
		return false
	var tabs: int = 0
	while tabs < KBD_MAX_TABS and flow.tree.root.gui_get_focus_owner() != pal:
		await flow.key("TAB")
		tabs += 1
	if flow.tree.root.gui_get_focus_owner() != pal:
		flow.call(&"_finding", "not_found", sid, {"target": PALETTE, "reason": "keyboard: Tab never reached the palette", "tabs": tabs})
		return false
	var arrows: int = 0
	for dir: String in ["DOWN", "UP"]:
		var n: int = 0
		while _kbd_block(pal) != want and n < KBD_MAX_ARROWS:
			var before: String = _kbd_block(pal)
			await flow.key(dir)
			n += 1
			arrows += 1
			if _kbd_block(pal) == before and n > 1:
				break                        # 끝에 닿음 — 반대쪽으로
		if _kbd_block(pal) == want:
			break
	if _kbd_block(pal) != want:
		flow.call(&"_finding", "not_found", sid, {"target": "tile:" + want, "reason": "keyboard: arrows never reached the tile",
			"at": _kbd_block(pal)})
		return false
	flow.rec.event({"type": "kbd_focus", "step": sid, "target": "tile:" + want, "tabs": tabs, "arrows": arrows})
	await flow.key("ENTER")
	return await flow.expect(step.get("expect", {}) as Dictionary, timeout, sid)


static func _kbd_block(pal: Control) -> String:
	var t: Object = pal.call(&"keyboard_tile") as Object
	var it: Object = t.get(&"payload") as Object if t != null else null
	return String(it.get(&"block_id")) if it != null else ""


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
	var content: Node = hub.call(&"get_content") as Node
	var trail: Array = []                    # 0.5초마다 [x, y, z](못 주웠을 때 기록 — 떨어짐·막힘 자리). 길목을 걷는 동안도 적는다
	var trail_at: int = 0
	var falls0: int = int(player.get(&"recoveries"))
	var via: Array = step.get("via", []) as Array   # 길목(다리 머리 등 — 허브 마커 + 수평 옮김) — 곧장 가면 물가에 막히는 방울
	var vi: int = 0
	var fell: int = falls0
	while vi < via.size():
		var vd: Dictionary = via[vi] as Dictionary
		vi += 1
		var vm: Node3D = content.find_child(String(vd.get("marker", "")), true, false) as Node3D if content != null else null
		if vm == null:
			flow.call(&"_finding", "stuck", sid, {"reason": "no via marker", "marker": String(vd.get("marker", ""))})
			return false
		var off: Array = vd.get("offset", [0.0, 0.0]) as Array
		var near: float = float(vd.get("near", VIA_NEAR))            # 다리 입구처럼 좁은 곳은 더 가까이 맞춘다
		var at: Vector3 = vm.global_position + Vector3(float(off[0]), 0.0, float(off[1]))
		var v_check: int = Time.get_ticks_msec()
		var v_pos: Vector3 = player.global_position
		var v_side_until: int = 0
		var v_side: Vector3 = Vector3.ZERO
		var v_n: int = 0
		while Time.get_ticks_msec() - t0 < int(timeout_s * 1000.0):
			var d: Vector3 = at - player.global_position
			d.y = 0.0
			if d.length() < near:
				break
			if int(player.get(&"recoveries")) != fell:                # 섬 밖으로 떨어져 돌아왔다 — 사람처럼 첫 길목부터 다시(돌아온 자리에서 곧장 가면 또 떨어진다)
				fell = int(player.get(&"recoveries"))
				vi = 0
				break
			var vnow: int = Time.get_ticks_msec()
			if vnow >= trail_at:
				trail_at = vnow + 500
				trail.append([snappedf(player.global_position.x, 0.1), snappedf(player.global_position.y, 0.1), snappedf(player.global_position.z, 0.1)])
			inp.steer(v_side if vnow < v_side_until else d, false, float(cam.call(&"get_view_yaw")))
			inp.guard()
			if vnow - v_check >= WALK_CHECK_MS:
				if Vector2(player.global_position.x - v_pos.x, player.global_position.z - v_pos.z).length() < WALK_MIN_PROGRESS and vnow >= v_side_until:
					v_n += 1
					v_side = d.cross(Vector3.UP) * (1.0 if v_n % 2 == 1 else -1.0)
					v_side_until = vnow + WALK_SIDESTEP_MS
				v_check = vnow
				v_pos = player.global_position
			await flow.tree.physics_frame
	var last_check: int = Time.get_ticks_msec()
	var last_pos: Vector3 = player.global_position
	var stalls: int = 0
	var sidesteps: int = 0
	var side_until: int = 0
	var side_dir: Vector3 = Vector3.ZERO
	var jumps: int = 0
	var release_at: int = 0
	var circling: bool = false
	var circle_angle: float = 0.0
	var circle_next: int = 0
	var circle_tries: int = 0
	var low_under: int = 0                   # 방울 바로 밑에서 너무 낮아 비켜선 수(언덕 위 방울 — 대리 점검 표에 적음)
	while Time.get_ticks_msec() - t0 < int(timeout_s * 1000.0):
		if Time.get_ticks_msec() >= trail_at:
			trail_at = Time.get_ticks_msec() + 500
			trail.append([snappedf(player.global_position.x, 0.1), snappedf(player.global_position.y, 0.1), snappedf(player.global_position.z, 0.1)])
		if not Array(bells.call(&"get_drawn_ids")).has(bell):
			inp.release_all()
			await flow.frames(6)
			flow.rec.event({"type": "walk_pick", "step": sid, "bell": String(bell), "ok": true, "ms": Time.get_ticks_msec() - t0,
				"sidesteps": sidesteps, "jumps": jumps, "low_under": low_under,
				"circle_tries": circle_tries, "falls": int(player.get(&"recoveries")) - falls0})
			return true
		var to: Vector3 = marker.global_position - player.global_position
		var up: float = to.y
		to.y = 0.0
		var now: int = Time.get_ticks_msec()
		var yaw: float = float(cam.call(&"get_view_yaw"))
		if circling:                        # 방울 둘레(반지름 CIRCLE_R)를 한 칸씩 돌며 서 본다 — 언덕 비탈 밑 방울(사람도 둘레를 걷는다)
			var spot: Vector3 = marker.global_position + Vector3(cos(circle_angle), 0.0, sin(circle_angle)) * CIRCLE_R
			var go: Vector3 = spot - player.global_position
			go.y = 0.0
			if go.length() < CIRCLE_NEAR or now >= circle_next:
				circle_angle += TAU / CIRCLE_STEPS
				circle_next = now + CIRCLE_STEP_MS
				circle_tries += 1
			inp.steer(go, false, yaw)
		elif now < side_until:
			inp.steer(side_dir, false, yaw)
		elif to.length() > PICK_NEAR:
			inp.steer(to, false, yaw)
		else:
			inp.stop()                      # 방울 밑 — 서서 높이만 맞춘다(뛰기)
		inp.guard()
		if inp.is_held("SPACE") and now >= release_at:
			inp.key("SPACE", false)
		var ready_jump: bool = not inp.is_held("SPACE") and now >= release_at + JUMP_GAP_MS
		var want_jump: bool = ready_jump and ((to.length() <= PICK_NEAR and up > PICK_UP_MAX)
				or (to.length() <= RAISED_NEAR and up > RAISED_UP))      # 바위·분수 위 방울: 다가가며 뛰어 올라선다(가장자리에서 걸어 떨어지지 않게)
		if now - last_check >= WALK_CHECK_MS:
			var moved: float = Vector2(player.global_position.x - last_pos.x, player.global_position.z - last_pos.z).length()
			if to.length() <= PICK_NEAR and up < PICK_UP_MIN and not circling:
				low_under += 1                                     # 방울 바로 밑인데 너무 낮음(언덕 위 — 높이 창 0.3 m 아래) = 둘레를 돌며 낮은 자리 찾기
				circling = true
				circle_angle = atan2(-to.z, -to.x)
				circle_next = now + CIRCLE_STEP_MS
			elif circling:
				pass
			elif moved < WALK_MIN_PROGRESS and now >= side_until and to.length() > PICK_NEAR:
				stalls += 1
				if up > PICK_UP_MAX and stalls % 3 != 0:
					want_jump = not inp.is_held("SPACE")         # 땅에서 닿지 않는 높이(분수 위 등) 앞에서 막힘 = 뛰어 오르기(사람과 같은 Space)
				else:
					sidesteps += 1                                 # 돌아가기 — 번갈아 왼·오른쪽, 갈수록 길게(큰 바위·상자 더미)
					side_dir = to.cross(Vector3.UP) * (1.0 if sidesteps % 2 == 1 else -1.0)
					side_until = now + WALK_SIDESTEP_MS * (1 + sidesteps / 2)
				if stalls > WALK_MAX_STALLS:
					break
			last_check = now
			last_pos = player.global_position
		if want_jump:
			inp.key("SPACE", true)
			release_at = now + JUMP_HOLD_MS
			jumps += 1
		await flow.tree.physics_frame
	inp.release_all()
	flow.call(&"_finding", "stuck", sid, {"reason": "bell never picked", "bell": String(bell), "sidesteps": sidesteps, "jumps": jumps,
		"at": [snappedf(player.global_position.x, 0.01), snappedf(player.global_position.y, 0.01), snappedf(player.global_position.z, 0.01)],
		"target": [snappedf(marker.global_position.x, 0.01), snappedf(marker.global_position.y, 0.01), snappedf(marker.global_position.z, 0.01)],
		"falls": int(player.get(&"recoveries")) - falls0, "trail": trail.slice(0, 80), "trail_end": trail.slice(maxi(80, trail.size() - 40))})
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
	if String(step.get("probe", "")) == "focus":     # (P6-D) 초점이 사라짐 = 키보드 길 없음(④ — Tab·화살표가 아무 데도 못 감)
		f["reason"] = FOCUS_LOST_REASON
		flow.call(&"_finding", "not_found", sid, f)
		return false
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
		"reward_idle":                    # (P6-D) {} — 보상 화면 연출이 끝났는가(키보드: 연출 중 첫 Enter = 연출 끝내기 — 제품 RB-10 규칙)
			var ui2: Node = flow.main.call(&"ui") as Node
			var rw: Node = ui2.call(&"get_top_screen") as Node if ui2 != null else null
			var anim: bool = rw != null and rw.has_method(&"is_animating") and bool(rw.call(&"is_animating"))
			return {"ok": rw != null and String(ui2.call(&"top_screen_id")) == REWARD_SCREEN and not anim, "animating": anim}
		"focus":                          # (P6-D) {"owner": true} — 키보드 초점 주인이 있고 화면에 보이는가(앞 걸음 키 누름 뒤)
			var fo: Control = flow.tree.root.gui_get_focus_owner()
			var has: bool = fo != null and fo.is_visible_in_tree()
			return {"ok": has == bool(want.get("owner", true)), "focus": String(fo.name) if fo != null else ""}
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
		"coins_gain":                     # {"since", "at_least" | "at_most"} — (P6-D) at_most = 값을 치렀다(예: 사기 = −가격 이하)
			var gain: int = int(data.get(&"coins")) - int(marks.get(String(want.get("since", "m")), 0))
			if want.has("at_most"):
				return {"ok": gain <= int(want["at_most"]), "gain": gain}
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
		"notices":                        # (P6-D) {"unlocks_drawn": true, "level_banners_at_least"} — 업적 알림·레벨 업이 화면에 그려졌다
			var drawn: int = drawn_badges.size() + achievement_toasts
			var ok_n: bool = level_banners >= int(want.get("level_banners_at_least", 0)) \
					and (not bool(want.get("unlocks_drawn", false)) or drawn >= achievements_seen.size())
			return {"ok": ok_n, "unlock_events": achievements_seen.size(), "badges_drawn": drawn_badges.size(),
				"achievement_toasts": achievement_toasts, "level_events": levels_seen, "level_banners": level_banners,
				"levels_drawn": level_drawn.slice(0, 12)}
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
