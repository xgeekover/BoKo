extends Node
## Main 셸(main.tscn — 메인 씬, 앱 수명 동안 교체되지 않음, ARCHITECTURE §7.1). process_mode = ALWAYS(일시정지 중에도 돈다).
## - _ready → App.boot(self)(§6.1). 테스트는 auto_boot = false로 두고 App.boot(main, TestServices…)를 직접 부른다.
## - 프레임 구동(§5.14.0): 매 프레임 services.assets.poll()·services.stage_manager.poll()(초안 디바운스 — P3-G)·services.play_clock.poll()(P6-I0 —
##   플레이 시간 60초마다)·services.save.poll(), 5 s마다 platform.refresh_instance_lock() —
##   **잠금 결과가 acquired·acquired_stale일 때만**(held·unavailable이면 쥔 적이 없다 — N-B08). false면 WARN 1회 + 갱신 중지, 게임 계속(LK-7).
## - **트리 일시정지를 적용하는 유일한 코드**(GM-7·R-18): GameManager.overlay_changed(PAUSED, x)를 받아 같은 호출 안에서
##   get_tree().paused = x. 적용 기록(get_pause_log)은 ES-T12가 "켜고 끈 주체 = 한 곳"을 확인하는 데 쓴다.

const LOCK_REFRESH_MSEC: int = 5000

@export var auto_boot: bool = true

var _services: AppServices = null
var _lock_active: bool = false
var _lock_lost_warned: bool = false
var _next_refresh_msec: int = 0
var _pause_log: Array[bool] = []
var _guard: QualityGuard = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if auto_boot:
		# Autoload 이름 App은 --script 단독 로드(check_scripts.gd C2)에서 식별자로 풀리지 않는다 → 트리 경로로(presentation/app만 허용 — R-3)
		var app: Node = get_node_or_null(^"/root/App")
		if app != null:
			app.call(&"boot", self)


## App.boot()이 서비스를 넘긴다(1회).
func attach(services: AppServices) -> void:
	_services = services
	services.game.overlay_changed.connect(_on_overlay_changed)
	var status: StringName = services.instance_lock.status if services.instance_lock != null else &"unavailable"
	_lock_active = status == &"acquired" or status == &"acquired_stale"
	_lock_lost_warned = false
	_next_refresh_msec = services.clock.now_msec() + LOCK_REFRESH_MSEC
	services.events.settings_changed.connect(_on_settings_changed)
	_guard = QualityGuard.new()
	_guard.bind(services)
	add_child(_guard)


## (0.5.0 — D-194) 설정의 화질을 큰 화면(메뉴 · 월드맵 3D)에 적용한다 — 허브 · 퍼즐은 자기 장면이 빛 · 소품까지 함께 적용한다.
## 부르는 곳 = App.boot(설정을 읽은 직후) · 화면 설정이 바뀔 때
func apply_view_quality() -> void:
	if _services != null:
		QualityPresets.apply(QualityPresets.from_settings(_services.settings.get_settings()), null, get_viewport())


func quality_guard() -> QualityGuard:
	return _guard


func _on_settings_changed(section: StringName) -> void:
	if section == &"display":
		apply_view_quality()


## App.shutdown()(테스트 조립 해제) — 구독을 끊고 트리 일시정지를 푼다.
func detach() -> void:
	if _services != null and _services.game.overlay_changed.is_connected(_on_overlay_changed):
		_services.game.overlay_changed.disconnect(_on_overlay_changed)
	if _services != null and _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.disconnect(_on_settings_changed)
	if _guard != null:
		_guard.queue_free()
		_guard = null
	if get_tree() != null and get_tree().paused:
		_apply_pause(false)
	_services = null


func get_pause_log() -> Array[bool]:
	return _pause_log.duplicate()


func is_lock_heartbeat_active() -> bool:
	return _lock_active


func content_root() -> Node3D:
	return $ContentRoot


func ui() -> UIManager:
	return $UIRoot


func overlay_root() -> CanvasLayer:
	return $OverlayRoot


func debug_root() -> CanvasLayer:
	return $DebugRoot


func scene_manager() -> SceneManager:
	return $SceneManager


func input_manager() -> InputManager:
	return $InputManager


func audio_manager() -> AudioManager:
	return $AudioManager


func _process(_delta: float) -> void:
	if _services == null:
		return
	_services.assets.poll()
	_services.stage_manager.poll()   # 초안 디바운스(P3-G — save.poll 앞: 만기 초안이 같은 프레임의 저장 디바운스에 실린다)
	if _services.play_clock != null:
		_services.play_clock.poll()   # (P6-I0 CR-PR-4) 플레이 시간 60초마다(save.poll 앞 — 더한 값이 같은 프레임의 디바운스에 실린다)
	if _services.studio != null:
		_services.studio.poll()       # (0.4.0) 스튜디오 자동 저장 디바운스
	if _services.updates != null:
		_services.updates.poll()      # (0.6.0 — ADR-0033) 새 버전 받기 · 풀기가 끝났는지
	_services.save.poll()
	if _lock_active and _services.clock.now_msec() >= _next_refresh_msec:
		_next_refresh_msec = _services.clock.now_msec() + LOCK_REFRESH_MSEC
		if not _services.platform.refresh_instance_lock():
			_lock_active = false
			if not _lock_lost_warned:
				_lock_lost_warned = true
				_services.logger.warn(&"boot", "single-instance lock was lost — heartbeat stopped, game continues (LK-7)",
						{"code": "lock_lost"})


func _on_overlay_changed(overlay: GameState.Overlay, active: bool) -> void:
	if overlay == GameState.Overlay.PAUSED:
		_apply_pause(active)


func _apply_pause(active: bool) -> void:
	_pause_log.append(active)
	get_tree().paused = active
