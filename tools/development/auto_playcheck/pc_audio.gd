extends RefCounted
## [자동 대리 점검 — class_name 없음, preload로 쓴다] **효과음 대본**(PHASE2_AUTO_CHECK_BRIEF §2 소리 1~6 — PHASE2_MANUAL_CHECKS §6).
## 셸 런처가 Movie Maker 모드(`--write-movie <파일>.avi`)로 띄운다 — 오디오가 그린 프레임마다 정확히 1/60 s씩 섞여 AVI에 들어가므로
## 입력 틱(Engine.get_frames_drawn = 프레임 번호) ↔ 소리 샘플 위치를 맞출 수 있다. 분석 = analyze_playcheck.py(파이썬 표준 라이브러리 — AVI의
## PCM 덩어리 읽기 · 시작 순간 · 피크 dBFS · 클리핑 · 발소리 간격).
## 순서: 메인 메뉴에서 **맞춤 신호음**(이 도구가 Master 버스로 1 kHz 40 ms — 프레임 ↔ 샘플 정렬 확인용) → 「탐험 시험」 단추 클릭(단추 소리) →
##   걷기 3 s(발소리) → 달리기(발소리 간격) → 제자리 점프 3번(점프·착지) → 점프 턱 올라갔다 뛰어내리기(착지) → NPC에게 E(말 걸기) →
##   남쪽 가장자리에서 떨어지기(구름 퐁). 효과음 버스·음량은 **기본 설정 그대로**(새 HOME — 첫 실행).
## 고장 시험(mutate = true): Sfx 버스 +20 dB(클리핑 검출) · 첫 제자리 점프 소리를 재생 직후 멈춤(소리 하나 끄기 → "안 들림" 검출).

const PcCore = preload("res://tools/development/auto_playcheck/pc_core.gd")
const PcLog = preload("res://tools/development/auto_playcheck/pc_log.gd")

const BEEP_HZ: float = 1000.0
const BEEP_SEC: float = 0.04
const BEEP_DBFS: float = -12.0
const MUTATE_GAIN_DB: float = 20.0

var c: PcCore = null
var mutate: bool = false
var _mute_next_jump: bool = false
var _beep: AudioStreamPlayer = null


## 허브에 들어가기 전(메인 메뉴): 신호음 준비 · 효과음 기록 연결 · (고장 시험) Sfx +20 dB
func prelude(core: PcCore, p_mutate: bool) -> void:
	c = core
	mutate = p_mutate
	c.connect_audio_early()
	_beep = AudioStreamPlayer.new()
	_beep.name = "PlaycheckSyncBeep"
	_beep.bus = &"Master"
	_beep.stream = _make_beep()
	c.host.add_child(_beep)
	if mutate:
		var idx: int = AudioServer.get_bus_index(&"Sfx")
		if idx >= 0:
			AudioServer.set_bus_volume_db(idx, AudioServer.get_bus_volume_db(idx) + MUTATE_GAIN_DB)
		c.event({"type": "mut", "phase": "start", "name": "A1_sfx_plus_20db", "expect": ["clip"], "bus": idx})
		var am: Node = c.main.call(&"audio_manager") as Node
		if am != null:
			am.connect(&"sfx_played", _on_sfx_for_mute)
	# 메인 메뉴 단추가 보일 때까지 → 신호음
	for i: int in range(int(PcCore.TICK_HZ * 40.0)):
		var btn := c.main.find_child("ExploreTest", true, false) as Button
		if btn != null and btn.is_visible_in_tree():
			break
		await c.tree.physics_frame
	await c.seconds(0.6)
	_beep.play()
	c.event({"type": "beep", "hz": BEEP_HZ, "sec": BEEP_SEC, "dbfs": BEEP_DBFS})
	await c.seconds(0.8)


func run(core: PcCore) -> void:
	c = core
	var p0: Vector3 = c.pos()
	await c.seconds(1.0)
	# 1 발소리(걷기)
	c.set_seg("snd:walk", "snd-1")
	c.event({"type": "snd", "phase": "start", "sound": "walk"})
	await c.hold_combo("W", 3.0)
	c.event({"type": "snd", "phase": "end", "sound": "walk"})
	await c.settle(1.0)
	await c.seconds(1.0)
	# 2 발소리(달리기) — 뒤로 돌아 달린다
	c.set_seg("snd:run", "snd-2")
	c.event({"type": "snd", "phase": "start", "sound": "run"})
	await c.hold_combo("S", 0.3)
	await c.hold_combo("S", 2.2, true)
	c.event({"type": "snd", "phase": "end", "sound": "run"})
	await c.settle(1.0)
	await c.seconds(1.0)
	# 3·4 점프·착지(제자리 3번)
	c.set_seg("snd:jump", "snd-3")
	for k: int in range(3):
		_mute_next_jump = mutate and k == 0
		c.event({"type": "snd", "phase": "jump_press", "n": k, "muted_by_mutation": _mute_next_jump})
		await c.tap("SPACE", 4)
		await c.seconds(1.4)
	_mute_next_jump = false
	# 4 착지(턱에서 뛰어내리기)
	var lmin: Vector3 = c.const_v3("LEDGE_MIN", Vector3(4.0, 0.0, 10.0))
	var lmax: Vector3 = c.const_v3("LEDGE_MAX", Vector3(6.0, 1.0, 12.0))
	var mid_x: float = (lmin.x + lmax.x) * 0.5
	c.set_seg("snd:to_ledge", "")
	await c.go_to(Vector3(mid_x, 0.0, lmin.z - 2.4), false, 30.0, 0.3)
	await c.align_camera(PI, 2.0)
	await c.settle(0.6)
	await c.seconds(0.8)
	c.set_seg("snd:ledge", "snd-4")
	c.input.press_combo("W", false, c.view_yaw())
	var jumped: bool = false
	for t: int in range(150):
		if not jumped and c.pos().z >= lmin.z - c.probe.capsule_radius - 0.55:
			c.input.key("SPACE", true)
			jumped = true
		elif jumped and c.input.is_held("SPACE") and t % 5 == 0:
			c.input.key("SPACE", false)
		await c.tree.physics_frame
		if c.player.is_on_floor() and c.pos().y > lmax.y - 0.05:
			break
	c.input.stop()
	if c.input.is_held("SPACE"):
		c.input.key("SPACE", false)
	await c.settle(0.6)
	await c.seconds(0.8)
	c.event({"type": "snd", "phase": "ledge_top", "on_top": c.pos().y > lmax.y - 0.05})
	await c.hold_combo("W", 0.9)                  # 남쪽 끝으로 걸어 내려온다 → 1 m 착지
	await c.settle(0.6)
	await c.seconds(1.2)
	# 5 말 걸기
	c.set_seg("snd:to_npc", "")
	var npc_id: String = ""
	for id: String in c.probe.npc_ids:
		var n: Node3D = c.npc_node(id)
		if n != null and n.global_position.y < 0.9:
			npc_id = id
	if npc_id != "":
		var npc: Node3D = c.npc_node(npc_id)
		var front: Vector3 = PcCore.dir_of(npc.rotation.y)
		await c.go_to(Vector3(npc.global_position.x, 0.0, npc.global_position.z) + front * 1.25, false, 40.0, 0.25)
		await c.face(PcCore.flat(npc.global_position - c.pos()))
		await c.seconds(0.8)
		c.set_seg("snd:interact", "snd-5")
		c.event({"type": "snd", "phase": "interact_press", "focus": c.focus_id()})
		await c.tap("E", 4)
		await c.seconds(1.5)
	# 5a 구름 퐁(가장자리에서 떨어짐)
	c.set_seg("snd:to_edge", "")
	var half: float = c.probe.island_half
	await c.go_to(Vector3(2.0, 0.0, half - 2.5), false, 40.0, 0.3)
	await c.settle(0.6)
	await c.seconds(0.6)
	c.set_seg("snd:fall", "snd-5a")
	var rec0: int = int(c.counters["recoveries"])
	for t: int in range(60 * 5):
		c.steer(Vector3(0.0, 0.0, 1.0), false)
		await c.tree.physics_frame
		if int(c.counters["recoveries"]) > rec0:
			break
	c.input.stop()
	await c.seconds(2.5)
	c.set_seg("snd:end", "")
	c.event({"type": "snd", "phase": "done", "start_pos": PcLog.vec(p0)})
	if mutate:
		c.event({"type": "mut", "phase": "end", "name": "A1_sfx_plus_20db"})


## 고장 시험: 첫 점프 소리를 재생 직후 멈춘다(이번 틱에 막 시작한 플레이어 — 재생 위치가 가장 작은 것)
func _on_sfx_for_mute(ref: StringName) -> void:
	if not _mute_next_jump or String(ref) != "core.sfx.jump":
		return
	var am: Node = c.main.call(&"audio_manager") as Node
	var pick: AudioStreamPlayer = null
	var best: float = INF
	for ch: Node in am.get_children():
		var p := ch as AudioStreamPlayer
		if p != null and p.playing and p.get_playback_position() < best:
			best = p.get_playback_position()
			pick = p
	if pick != null:
		pick.stop()
	_mute_next_jump = false
	c.event({"type": "mut", "phase": "start", "name": "A2_jump_sound_off", "expect": ["missing"], "stopped": pick != null})


## 1 kHz 사인 40 ms(앞뒤 2 ms 페이드), 16비트 모노 48 kHz, BEEP_DBFS
static func _make_beep() -> AudioStreamWAV:
	var rate: int = 48000
	var n: int = int(BEEP_SEC * float(rate))
	var amp: float = db_to_linear(BEEP_DBFS) * 32767.0
	var data := PackedByteArray()
	data.resize(n * 2)
	var fade: int = int(0.002 * float(rate))
	for i: int in range(n):
		var env: float = 1.0
		if i < fade:
			env = float(i) / float(fade)
		elif i > n - fade:
			env = float(n - i) / float(fade)
		var v: int = int(round(sin(TAU * BEEP_HZ * float(i) / float(rate)) * amp * env))
		data.encode_s16(i * 2, v)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav
