class_name AudioManager
extends Node
## 버스 음량·효과음 — ARCHITECTURE §5.15(Main 자식, process_mode = ALWAYS). **P2 기본**(음악 교차 페이드·SimulationEvent 소리 표 = P6):
## - 버스: Master(프로젝트 기본) + Music·Sfx·Voice(없으면 실행 중에 만들어 Master로 보낸다 — 버스 배치 파일 없이). settings audio.*
##   0~1 → dB, 0이면 그 버스 음소거(`events.settings_changed(&"audio")` 구독 — 메서드 Callable, D44-6).
## - 효과음 풀 8개(AudioStreamPlayer, Sfx 버스): play_sfx(ref)가 소리 참조(Core 키 `core.sfx.*` — 모듈 assets/ 상대 경로는 P4)를
##   AssetLoaderPort.resolve → load_now(core 범위 — 공용 효과음 §7.3)로 푼다. 풀이 차면 가장 오래 재생 중인 소리를 끊고 재생.
##   해석·로드 실패 = false + WARN(참조마다 한 번 — 소리 없이 진행).
## - UI 소리: play_ui(kind)(버튼 tap·뒤로 back·토스트 — 모두 `core.sfx.ui_tap`, UI_UX_SPEC 소리 절은 P6에 다듬기). 화면은 AudioManager를
##   모른다 → 트리에 들어오는 **모든 BaseButton의 pressed**를 여기서 받아 tap을 낸다(SceneTree.node_added — 셸 수명 동안 하나).
## - 미리 듣기(수정 라운드 B-03 — WF-11 §1): 설정 화면 손잡이 → UIManager.audio_preview_requested → preview_volume()이 **저장 전에**
##   그 버스에 건다. 저장된 값이 따라잡으면(settings_changed(&"audio")) 그 미리 듣기 항목을 지운다.
## - 효과음 표 SFX_TABLE(수정 라운드 2 F-6·F-7 — 정본 GAME_DESIGN §10.1 v0.4.1): 키마다 재생 음량(dB — 기본 설정 음량 Master·Sfx 0.8에서
##   피크 ≤ −6 dBFS가 되게, 자산 파일은 그대로) · 시작 위치(s — 자산 앞쪽 −40 dBFS 아래 구간이 20 ms를 넘으면 그만큼 건너뛴다).
##   값 = 소리 파일을 풀어 잰 피크(발소리는 무작위 음량 +1.5 dB 포함)로 정한 것 — 시험 test_sfx_levels가 파일로 다시 잰다. 표에 없는 키 = 0 dB·0 s.
## 기록(시험·진단): get_play_log()(재생 요청한 참조 — 최근 64개), played_count(ref).
signal music_changed(ref: StringName)
signal sfx_played(ref: StringName)

const MASTER_BUS: int = 0
const BUS_NAMES: Dictionary = {"music": &"Music", "sfx": &"Sfx", "voice": &"Voice"}   # settings audio.<키> → 버스 이름
const SFX_POOL_SIZE: int = 8
const UI_SOUNDS: Dictionary = {&"tap": &"core.sfx.ui_tap", &"back": &"core.sfx.ui_tap", &"toast": &"core.sfx.ui_tap"}
const PLAY_LOG_MAX: int = 64
## 키 → {"volume_db": 재생 음량, "start_sec": 시작 위치}. 출력 피크(기본 음량, 가장 큰 경우) 목표 ≈ −7 dBFS(정본 −6 dBFS보다 1 dB 여유 — Movie
## Maker 48 kHz 리샘플·무작위 음높이). 주석 = 자산 피크(dBFS) → 기본 음량 출력 피크
const SFX_TABLE: Dictionary = {
	&"core.sfx.foot_grass": {"volume_db": -4.0},     # 발소리 5개 최대 −0.93 + 무작위 +1.5 → −7.3
	&"core.sfx.jump": {"volume_db": -2.0, "start_sec": 0.10},   # −1.25 → −7.1 · phaseJump1.ogg 앞 약 111 ms가 −40 dBFS 아래(D-SND-1) → 0.10 s부터
	&"core.sfx.land": {"volume_db": -2.5},           # −0.96 → −7.3
	&"core.sfx.interact": {"volume_db": -3.0},       # −0.46 → −7.3
	&"core.sfx.ui_tap": {"volume_db": -2.0},         # −1.35 → −7.2
	&"core.sfx.success_1": {"volume_db": 0.0},       # −4.56 → −8.4
	&"core.sfx.success_2": {"volume_db": 0.0},       # −3.88 → −7.8
	&"core.sfx.success_3": {"volume_db": -2.5, "start_sec": 0.005},   # −0.80 → −7.2 · 앞 약 20 ms가 출력 −40 dBFS 언저리 → 5 ms 건너뜀
	&"core.sfx.fail": {"volume_db": 0.0},            # −5.58 → −9.5
	# (P4-R 단계 3) 편집기·보상 소리 — Kenney Interface Sounds(CC0). 출력 피크 = test_sfx_levels가 0 dB에서 잰 값 + 이 값
	&"core.sfx.block_pick": {"volume_db": -4.0},     # 0 dB에서 −3.45 → −7.45
	&"core.sfx.block_snap": {"volume_db": -2.5},     # −4.93 → −7.43
	&"core.sfx.block_reject": {"volume_db": -2.5},   # −4.77 → −7.27
	&"core.sfx.block_delete": {"volume_db": -2.5, "start_sec": 0.03},   # −4.80 → −7.30 · 이 음량에서 앞 약 42 ms가 출력 −40 dBFS 아래 → 30 ms 건너뜀
	&"core.sfx.param_change": {"volume_db": -2.0},   # −5.08 → −7.08
	&"core.sfx.rewind": {"volume_db": -2.5},         # −4.84 → −7.34
	&"core.sfx.star": {"volume_db": -2.5},           # −4.92 → −7.42
}

var _services: AppServices = null
var _applied_master: float = -1.0
var _applied: Dictionary = {}    # key(String) → 적용한 0~1
var _preview: Dictionary = {}    # key(String) → 0~1 — 저장되기 전 미리 듣기 값
var _pool: Array[AudioStreamPlayer] = []
var _started_msec: Dictionary = {}   # 풀 인덱스 → 재생 시작 ms(가장 오래된 것 끊기)
var _streams: Dictionary = {}    # ref(String) → AudioStream(해석 캐시 — 실패는 null)
var _warned: Dictionary = {}     # ref(String) → true
var _play_log: Array[StringName] = []
var _counts: Dictionary = {}     # ref(String) → int
var _buttons_hooked: bool = false


func setup(services: AppServices) -> void:
	_services = services
	_ensure_buses()
	_ensure_pool()
	if services != null and services.events != null and not services.events.settings_changed.is_connected(_on_settings_changed):
		services.events.settings_changed.connect(_on_settings_changed)
	apply_volumes(_audio_section())
	_hook_buttons()


## 0~1 → dB, 0이면 음소거. master → Master, music/sfx/voice → 그 버스(머리 주석).
func apply_volumes(audio: Dictionary) -> void:
	var master: float = clampf(float(audio.get("master", 0.8)), 0.0, 1.0)
	_applied_master = master
	_set_bus(MASTER_BUS, master)
	_applied["master"] = master
	for key: String in BUS_NAMES.keys():
		if not audio.has(key):
			continue
		var idx: int = AudioServer.get_bus_index(BUS_NAMES[key])
		if idx < 0:
			continue
		var v: float = clampf(float(audio[key]), 0.0, 1.0)
		_set_bus(idx, v)
		_applied[key] = v


func get_applied_master() -> float:
	return _applied_master


## 적용한 음량(0~1) — 키 master·music·sfx·voice. 없으면 -1
func get_applied_volume(key: String) -> float:
	return float(_applied.get(key, -1.0))


## 저장 전 미리 듣기(설정 화면 손잡이 — key = "master"·"music"·"sfx"·"voice", 0~1)
func preview_volume(key: StringName, value: float) -> void:
	_preview[String(key)] = clampf(value, 0.0, 1.0)
	apply_volumes(_merged())


## 효과음 하나. ref = Core 소리 키(core.sfx.*) 또는 res:// 경로. 성공 = 재생 시작 true, 해석 실패 = false + WARN(참조마다 한 번)
func play_sfx(ref: StringName) -> bool:
	var stream: AudioStream = _stream_for(String(ref))
	if stream == null:
		return false
	_ensure_pool()
	var slot: int = _free_slot()
	var player: AudioStreamPlayer = _pool[slot]
	player.stop()
	player.stream = stream
	player.volume_db = sfx_volume_db(ref)
	player.play(sfx_start_sec(ref))
	_started_msec[slot] = Time.get_ticks_msec()
	_record(ref)
	sfx_played.emit(ref)
	return true


## 효과음 표의 재생 음량(dB) — 표에 없으면 0
static func sfx_volume_db(ref: StringName) -> float:
	return float((SFX_TABLE.get(ref, {}) as Dictionary).get("volume_db", 0.0))


## 효과음 표의 시작 위치(s) — 표에 없으면 0
static func sfx_start_sec(ref: StringName) -> float:
	return float((SFX_TABLE.get(ref, {}) as Dictionary).get("start_sec", 0.0))


## 버튼·뒤로·토스트 소리(kind = &"tap" | &"back" | &"toast"). 모르는 kind = tap
func play_ui(kind: StringName) -> void:
	play_sfx(UI_SOUNDS.get(kind, UI_SOUNDS[&"tap"]) as StringName)


## SimulationEvent 종류 → 소리 키(대응 표는 UI_UX_SPEC 소리 절 — P6). P2는 아무것도 하지 않는다.
func play_for_events(_events: Array[SimulationEvent]) -> void:
	pass


## 음악(P6 — 지금은 신호만, 음악 자산 없음)
func play_music(ref: StringName, _fade_sec: float = 1.0) -> void:
	music_changed.emit(ref)


func stop_music(_fade_sec: float = 1.0) -> void:
	music_changed.emit(&"")


## audio.mute_when_unfocused(P6 — 설정 화면과 함께). P2 = Master 음소거만
func set_focus_muted(muted: bool) -> void:
	AudioServer.set_bus_mute(MASTER_BUS, muted or _applied_master <= 0.0)


func get_play_log() -> Array[StringName]:
	return _play_log.duplicate()


func played_count(ref: StringName) -> int:
	return int(_counts.get(String(ref), 0))


func clear_play_log() -> void:
	_play_log.clear()
	_counts.clear()


func get_pool_size() -> int:
	return _pool.size()


# ------------------------------------------------------------------------------------------------
func _stream_for(ref: String) -> AudioStream:
	if _streams.has(ref):
		return _streams[ref] as AudioStream
	var stream: AudioStream = null
	var path: String = ref
	if _services != null and _services.assets != null:
		if AssetKeyTable.is_asset_key(ref):
			path = _services.assets.resolve(ref, "")
		if path.begins_with("res://"):
			stream = _services.assets.load_now(path, AssetLoaderPort.SCOPE_CORE) as AudioStream
	if stream == null:
		if not _warned.has(ref):
			_warned[ref] = true
			if _services != null and _services.logger != null:
				_services.logger.warn(&"scene", "sound reference could not be played — continuing without it",
						{"code": "sfx_unresolved", "ref": ref})
		return null
	_streams[ref] = stream
	return stream


func _free_slot() -> int:
	var oldest: int = 0
	var oldest_ms: int = 9223372036854775807
	for i: int in range(_pool.size()):
		if not _pool[i].playing:
			return i
		var t: int = int(_started_msec.get(i, 0))
		if t < oldest_ms:
			oldest_ms = t
			oldest = i
	return oldest


func _ensure_pool() -> void:
	if not _pool.is_empty():
		return
	var bus: StringName = BUS_NAMES["sfx"] if AudioServer.get_bus_index(BUS_NAMES["sfx"]) >= 0 else &"Master"
	for i: int in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "Sfx%d" % i
		p.bus = bus
		add_child(p)
		_pool.append(p)


## Music·Sfx·Voice 버스가 없으면 만든다(실행 중 — AudioServer는 앱 하나에 하나라 이름으로 찾아 두 번 만들지 않는다)
func _ensure_buses() -> void:
	for key: String in BUS_NAMES.keys():
		var bus_name: StringName = BUS_NAMES[key]
		if AudioServer.get_bus_index(bus_name) >= 0:
			continue
		AudioServer.add_bus()
		var idx: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, &"Master")


func _set_bus(idx: int, value: float) -> void:
	AudioServer.set_bus_mute(idx, value <= 0.0)
	if value > 0.0:
		AudioServer.set_bus_volume_db(idx, linear_to_db(value))


func _record(ref: StringName) -> void:
	_play_log.append(ref)
	if _play_log.size() > PLAY_LOG_MAX:
		_play_log.remove_at(0)
	_counts[String(ref)] = int(_counts.get(String(ref), 0)) + 1


## 셸 수명 동안 한 번: 지금 셸(부모 — Main) 아래 있는 버튼 + 앞으로 트리에 들어오는 버튼의 pressed → tap(메서드 Callable — 버튼이 해제되면
## 엔진이 끊는다). 트리 뿌리는 보지 않는다(R-3 — /root 접근은 presentation/app만). 부팅 때 setup은 화면보다 먼저라 대부분 node_added로 잡힌다.
func _hook_buttons() -> void:
	if _buttons_hooked or not is_inside_tree():
		return
	_buttons_hooked = true
	get_tree().node_added.connect(_on_node_added)
	if get_parent() != null:
		_hook_existing(get_parent())


func _hook_existing(n: Node) -> void:
	_on_node_added(n)
	for c: Node in n.get_children():
		_hook_existing(c)


func _on_node_added(n: Node) -> void:
	var b := n as BaseButton
	if b != null and not b.pressed.is_connected(_on_button_pressed):
		b.pressed.connect(_on_button_pressed)


func _on_button_pressed() -> void:
	play_ui(&"tap")


func _exit_tree() -> void:
	if _buttons_hooked and get_tree() != null and get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.disconnect(_on_node_added)
	_buttons_hooked = false


func _on_settings_changed(section: StringName) -> void:
	if section == &"audio":
		var saved: Dictionary = _audio_section()
		for k: Variant in _preview.keys():
			if saved.has(k) and is_equal_approx(float(saved[k]), float(_preview[k])):
				_preview.erase(k)
		apply_volumes(_merged())


func _merged() -> Dictionary:
	var out: Dictionary = _audio_section()
	for k: Variant in _preview.keys():
		out[k] = _preview[k]
	return out


func _audio_section() -> Dictionary:
	if _services == null or _services.settings == null:
		return {}
	var s: SettingsData = _services.settings.get_settings()
	var out: Dictionary = {}
	for k: String in ["master", "music", "sfx", "voice"]:
		out[k] = s.get_value("audio", k)
	return out
