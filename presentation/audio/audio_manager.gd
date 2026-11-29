class_name AudioManager
extends Node
## 버스 음량(settings audio.*) — ARCHITECTURE §5.15(Main 자식, process_mode = ALWAYS). **P1 최소**: 설정 화면의 음량을 Master 버스에
## 적용(`events.settings_changed(&"audio")` 구독 — 메서드 Callable, D44-6). 음악 교차 페이드·효과음 풀·소리 키 해석은 P2(N-E12).
## P1 프로젝트에는 Master 버스 하나뿐이라 music·sfx·voice 값은 저장만 되고 아직 적용할 버스가 없다.
signal music_changed(ref: StringName)

const MASTER_BUS: int = 0

var _services: AppServices = null
var _applied_master: float = -1.0


func setup(services: AppServices) -> void:
	_services = services
	if not services.events.settings_changed.is_connected(_on_settings_changed):
		services.events.settings_changed.connect(_on_settings_changed)
	apply_volumes(_audio_section())


## 0~1 → dB, 0이면 음소거. P1 = Master만(위 머리 주석).
func apply_volumes(audio: Dictionary) -> void:
	var master: float = clampf(float(audio.get("master", 0.8)), 0.0, 1.0)
	_applied_master = master
	AudioServer.set_bus_mute(MASTER_BUS, master <= 0.0)
	if master > 0.0:
		AudioServer.set_bus_volume_db(MASTER_BUS, linear_to_db(master))


func get_applied_master() -> float:
	return _applied_master


func _on_settings_changed(section: StringName) -> void:
	if section == &"audio":
		apply_volumes(_audio_section())


func _audio_section() -> Dictionary:
	if _services == null or _services.settings == null:
		return {}
	var s: SettingsData = _services.settings.get_settings()
	var out: Dictionary = {}
	for k: String in ["master", "music", "sfx", "voice"]:
		out[k] = s.get_value("audio", k)
	return out
