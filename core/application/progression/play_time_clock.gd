class_name PlayTimeClock
extends RefCounted
## 플레이 시간 시계(DATA_MODEL §12.3 `stats.play_time_sec` — 브리프 "조립에서 시계 하나") — P6-PR.
## 흐르는 때 = 메인 메뉴 밖(Flow ∉ {BOOT, MAIN_MENU}) ∧ 창이 앞에 있음 ∧ 일시정지(Overlay PAUSED) 아님. 시각 = ClockPort.now_msec(단조).
## 쌓인 시간은 ProgressionService.add_play_time(정수 초 — 밀리초 나머지는 다음 번으로)으로만 더한다(쓰기 = mark_dirty, PS-6 읽기 전용이면 무시):
##   ① poll() — 60초 넘게 쌓였으면(정본 "60초마다") ② 멈출 때(메뉴로·일시정지·창 떠남 — 정본에 없는 더하기, 메모 N-PR: 셸이 poll을
##   부르기 전에도 시간이 남게) ③ flush() — 종료 때(정본 "종료 때").
## 조립 루트가 하나 만들어 GameManager.state_changed·overlay_changed에 잇는다(connect_to — 연결된 람다가 이 객체를 붙든다. 돌려준 Callable =
## 끊기 — 조립 해제(AppServices.add_disposer)가 부른다. 이 객체는 람다를 쥐지 않는다: 참조 순환 없음).
## poll()(Main 매 프레임)·flush()(App 종료 T16 앞)·on_focus_changed(App 창 알림)는 셸이 부른다(P6-I0 — AppServices.play_clock).

const FLUSH_INTERVAL_MS: int = 60000

var _progression: ProgressionService = null
var _clock: ClockPort = null
var _in_play: bool = false              # Flow가 메인 메뉴 밖
var _paused: bool = false
var _focused: bool = true
var _since_msec: int = -1               # 흐르기 시작한(또는 마지막으로 쌓은) now_msec, -1 = 멈춤
var _pending_ms: int = 0                # 아직 더하지 않은 밀리초


func _init(progression: ProgressionService, clock: ClockPort) -> void:
	_progression = progression
	_clock = clock


func is_running() -> bool:
	return _in_play and not _paused and _focused


## (P6-I0 — CR-PR-4 + CR-PC-3) **"세는 때" 규칙 한 곳**: 플레이 시간 시계와 쉬어 가기 시계(BreakReminderClock)가 같은 함수를 부른다.
## 센다 = 메인 메뉴 밖(Flow ∉ {BOOT, MAIN_MENU}) ∧ 일시정지(Overlay PAUSED) 아님 ∧ 창이 앞. 안 센다 = 메뉴 · 일시정지 · 창 떠남
static func counts(flow: GameState.Flow, paused: bool, focused: bool) -> bool:
	return flow != GameState.Flow.BOOT and flow != GameState.Flow.MAIN_MENU and not paused and focused


## 아직 더하지 않은 시간(밀리초 — 시험·디버그 보기)
func pending_msec() -> int:
	return _pending_ms + (_elapsed() if is_running() else 0)


## GameManager.state_changed(previous, current)
func on_flow_changed(_previous: GameState.Flow, current: GameState.Flow) -> void:
	_set_state(counts(current, false, true), _paused, _focused)


## GameManager.overlay_changed(overlay, active) — PAUSED만 본다(설정 겹침은 일시정지 위에서만 열리거나 메뉴에서 열린다)
func on_overlay_changed(overlay: GameState.Overlay, active: bool) -> void:
	if overlay == GameState.Overlay.PAUSED:
		_set_state(_in_play, active, _focused)


## 창 포커스(App이 NOTIFICATION_APPLICATION_FOCUS_IN·OUT으로 부른다)
func on_focus_changed(focused: bool) -> void:
	_set_state(_in_play, _paused, focused)


## Main 매 프레임 — 60초 넘게 쌓였으면 더한다
func poll() -> void:
	_accumulate()
	if _pending_ms >= FLUSH_INTERVAL_MS:
		_commit()


## 종료 때(T16 — save.flush 앞) — 쌓인 정수 초를 모두 더한다
func flush() -> void:
	_accumulate()
	_commit()


## GameManager 신호에 잇는다 → 끊는 Callable(두 번 불러도 안전). game이 null이면 아무것도 잇지 않고 빈 끊기
func connect_to(game: GameManager) -> Callable:
	if game == null:
		return func() -> void:
			pass
	var me: PlayTimeClock = self
	var on_flow := func(previous: GameState.Flow, current: GameState.Flow) -> void:
		me.on_flow_changed(previous, current)
	var on_overlay := func(overlay: GameState.Overlay, active: bool) -> void:
		me.on_overlay_changed(overlay, active)
	var flow_sig: Signal = game.state_changed
	var overlay_sig: Signal = game.overlay_changed
	flow_sig.connect(on_flow)
	overlay_sig.connect(on_overlay)
	return func() -> void:
		if flow_sig.is_connected(on_flow):
			flow_sig.disconnect(on_flow)
		if overlay_sig.is_connected(on_overlay):
			overlay_sig.disconnect(on_overlay)


# ------------------------------------------------------------------------------------------------
func _set_state(in_play: bool, paused: bool, focused: bool) -> void:
	var was: bool = is_running()
	_accumulate()
	_in_play = in_play
	_paused = paused
	_focused = focused
	var now_running: bool = is_running()
	if was and not now_running:
		_since_msec = -1
		_commit()
	elif not was and now_running:
		_since_msec = _now()


func _accumulate() -> void:
	if not is_running():
		return
	var now: int = _now()
	if _since_msec >= 0:
		_pending_ms += maxi(0, now - _since_msec)
	_since_msec = now


func _elapsed() -> int:
	return maxi(0, _now() - _since_msec) if _since_msec >= 0 else 0


func _commit() -> void:
	var sec: int = _pending_ms / 1000
	if sec <= 0:
		return
	_pending_ms -= sec * 1000
	if _progression != null:
		_progression.add_play_time(sec)


func _now() -> int:
	return _clock.now_msec() if _clock != null else 0
