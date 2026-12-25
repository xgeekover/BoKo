class_name QualityGuard
extends Node
## 느리면 화질을 한 단계 내린다(0.5.0 — D-194). Main의 자식 — 허브 · 퍼즐처럼 3D가 도는 동안만 본다.
##   · 자동일 때: 높음 → 보통 → 낮음 → 가벼운 낮음(QualityPresets.LITE). 아이가 직접 고른 보통 · 높음은 건드리지 않고, 직접 고른 낮음은 가벼운 낮음까지만.
##   · 판정: WINDOW_SEC 동안의 틀 시간 가운데값이 SLOW_MS를 넘는 창이 SLOW_WINDOWS번 잇따르면 내린다. 한 번의 멈칫(불러오기 · 창 옮기기)은 그 틀만 버린다.
##     **아주 느린 컴퓨터**(틀마다 HITCH_MS를 넘음)는 멈칫이 HITCH_SEC 안에 HITCHES_SLOW번 쌓이는 것으로 안다.
##   · 벤치 빌드(재는 도중에 화질이 바뀌지 않게)와 그래픽 칩이 없는 실행(창 없는 시험 — 틀 시간이 그리기와 상관없다)에서는 켜지 않는다.
##   · 다시 올리지 않는다(오르내리며 깜박이지 않게 — 다음에 켤 때 다시 고른다). 저장하지 않는다. 화면을 가린 창 · 일시정지 · 덮개 동안은 재지 않는다.
## 고른 결과 = QualityPresets.set_auto_quality → 설정 신호(settings_changed display)를 다시 보내 화면들이 스스로 다시 적용한다.

signal lowered(quality: StringName, lite: bool)

const WINDOW_SEC: float = 3.0
const SETTLE_SEC: float = 2.0             # 3D 화면이 바뀐 뒤 이만큼은 재지 않음(첫 그리기 · 셰이더)
const SLOW_MS: float = 26.0               # 가운데값이 38 FPS보다 느림
const SLOW_WINDOWS: int = 2
const HITCH_MS: float = 250.0             # 이보다 긴 틀은 멈칫 — 가운데값을 셀 때 버린다
const HITCHES_SLOW: int = 6               # 이만큼이 HITCH_SEC 안에 쌓이면 멈칫이 아니라 느린 것
const HITCH_SEC: float = 10.0
const WATCHED: Array[int] = [GameState.Flow.HUB, GameState.Flow.PUZZLE, GameState.Flow.WORLD_MAP, GameState.Flow.MAIN_MENU]
const MIN_TARGET_FPS: int = 40            # 설정이나 모니터가 이보다 느리게 묶여 있으면 재지 않는다

var _services: AppServices = null
var _samples := PackedFloat32Array()
var _elapsed: float = 0.0
var _settle: float = SETTLE_SEC
var _slow_windows: int = 0
var _hitches: int = 0
var _hitch_age: float = 0.0
var _refresh: float = 0.0                 # 모니터 주사율 — 화면이 바뀔 때만 묻는다(Windows에서는 물을 때마다 시스템을 부른다)
var _off: bool = false


func bind(services: AppServices) -> void:
	_services = services
	name = "QualityGuard"
	process_mode = Node.PROCESS_MODE_PAUSABLE
	services.game.state_changed.connect(_on_state_changed)
	_off = (services.platform != null and services.platform.has_build_feature(&"bench")) or RenderingServer.get_video_adapter_name().is_empty()


func _on_state_changed(_previous: GameState.Flow, _current: GameState.Flow) -> void:
	_refresh = _services.platform.get_refresh_rate() if _services.platform != null else 0.0
	_restart(SETTLE_SEC)


func _process(delta: float) -> void:
	feed(delta * 1000.0, _watching())


## 틀 하나(ms). 시험은 이것을 직접 부른다 → 내렸으면 true
func feed(frame_ms: float, watching: bool) -> bool:
	if not watching:
		_restart(SETTLE_SEC)
		return false
	_hitch_age += frame_ms / 1000.0
	if frame_ms > HITCH_MS:
		if _settle > 0.0 and _hitches == 0:
			_settle -= frame_ms / 1000.0          # 막 들어온 화면의 첫 그리기
			return false
		if _hitches == 0 or _hitch_age > HITCH_SEC:
			_hitches = 0
			_hitch_age = 0.0
		_hitches += 1
		if _hitches < HITCHES_SLOW:
			return false
		_restart(SETTLE_SEC)
		return _lower()
	_elapsed += frame_ms / 1000.0
	if _settle > 0.0:
		_settle -= frame_ms / 1000.0
		_elapsed = 0.0
		return false
	_samples.append(frame_ms)
	if _elapsed < WINDOW_SEC:
		return false
	_samples.sort()
	var middle: float = _samples[int(_samples.size() / 2.0)]
	_samples = PackedFloat32Array()
	_elapsed = 0.0
	_slow_windows = _slow_windows + 1 if middle > SLOW_MS else 0
	if _slow_windows < SLOW_WINDOWS:
		return false
	_restart(SETTLE_SEC)
	return _lower()


func _restart(settle: float) -> void:
	_samples = PackedFloat32Array()
	_elapsed = 0.0
	_settle = settle
	_slow_windows = 0
	_hitches = 0
	_hitch_age = 0.0


func _watching() -> bool:
	if _off or _services == null or not WATCHED.has(int(_services.game.get_state())) or (Engine.max_fps > 0 and Engine.max_fps < MIN_TARGET_FPS):
		return false
	var window: Window = get_window()
	if _refresh > 0.0 and _refresh < float(MIN_TARGET_FPS):
		return false
	return window != null and window.has_focus()


func _lower() -> bool:
	var s: SettingsData = _services.settings.get_settings()
	var now: StringName = QualityPresets.from_settings(s)
	var auto: bool = bool(s.get_value("display", "quality_auto"))
	if auto and now != &"low":
		QualityPresets.set_auto_quality(QualityAdvisor.step_down(now))
	elif now == &"low" and not QualityPresets.is_lite():
		QualityPresets.set_lite(true)
	else:
		return false
	var next: StringName = QualityPresets.from_settings(s)
	if _services.logger != null:
		_services.logger.info(&"perf", "slow frames — graphics quality lowered", {"from": String(now), "to": String(next), "lite": QualityPresets.is_lite()})
	lowered.emit(next, QualityPresets.is_lite())
	_services.events.settings_changed.emit(&"display")
	return true
