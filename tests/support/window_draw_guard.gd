class_name WindowDrawGuard
extends RefCounted
## [테스트 도우미 — tests/support 전용] 창 모드 시험(W1 — `tests/ui/`)의 **그리기 지킴이**(P4-D — PLAN 부록 C E-14 ④, Queen D-069 후보).
## GdUnit 명령줄 도구는 시작할 때와 suite마다 창을 최소화한다(D-069) — 최소화된 창·잠긴 화면은 그리지 못한다. 그때 시험이 그림을 기다리면
## GdUnit 기본 한도(300 s)까지 멈춰 있다가 엉뚱한 줄로 실패했다. 이 도우미는:
##   ① `restore(tree)` — 창을 창 모드로 되살리고 앞으로 가져온 뒤 **몇 프레임 안에** `DisplayServer.window_can_draw()`가 참이 되는지 본다.
##      참이면 "" · 아니면 "창 실행 대기 — …" 이유 문자열(부르는 시험이 바로 실패로 낸다 — `stop`). headless면 곧바로 이유.
##   ② `post_draw(tree)` — `RenderingServer.frame_post_draw` 기다림에 **시간 상한**(그리면 true, 상한이면 false — 신호가 오면 그 자리에서 바로
##      돌아오므로 지연 측정(UX-A09)의 시각을 바꾸지 않는다).
##   ③ `stop(suite, problem)` — 이유가 있으면 `fail(이유)`를 내고 true(시험 몸통은 바로 return).
## 판정 기준은 `window_can_draw()` 하나다(정본 D-069 — 잠긴 화면에서 그 값이 참이면 지금처럼 돈다; 실제로 그린 프레임 수는 이유 줄에만 적는다).

const SETTLE_FRAMES: int = 30            # 되살린 뒤 window_can_draw()가 참이 되기를 기다리는 프레임(창 관리자가 되살리는 데 몇 프레임 걸린다)
const POST_DRAW_TIMEOUT_MS: int = 3000   # frame_post_draw 한 번 기다림의 상한(그리는 창은 16~33 ms마다 온다 — 부하가 높아도 넉넉히)
const WAIT_TAG: String = "창 실행 대기"


## 창을 창 모드로 되살리고 앞으로 가져온 뒤 frames 프레임 안에 그릴 수 있게 되는지 → "" | 이유("창 실행 대기 — …").
## can_draw = 그릴 수 있는지 묻는 함수(기본 DisplayServer.window_can_draw — 시험이 고장을 넣을 때만 바꾼다).
static func restore(tree: SceneTree, frames: int = SETTLE_FRAMES, can_draw: Callable = Callable()) -> String:
	var probe: Callable = can_draw if can_draw.is_valid() else func() -> bool: return DisplayServer.window_can_draw()
	if not can_draw.is_valid():
		if DisplayServer.get_name() == "headless":
			return "%s — headless display server (W1 must run with a real window: tools/ci/run_ci.sh --windowed)" % WAIT_TAG
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_move_to_foreground()
	var drawn0: int = Engine.get_frames_drawn()
	for i: int in range(maxi(1, frames)):
		await tree.process_frame
		if bool(probe.call()):
			return ""
	return "%s — the window cannot draw %d frames after restoring it (window_can_draw=false, frames drawn meanwhile %d; screen locked or window minimized?)" \
			% [WAIT_TAG, maxi(1, frames), Engine.get_frames_drawn() - drawn0]


## frame_post_draw 한 번 기다림(상한 timeout_ms) → 그렸으면 true, 상한이면 false
static func post_draw(tree: SceneTree, timeout_ms: int = POST_DRAW_TIMEOUT_MS) -> bool:
	return await wait_signal(tree, RenderingServer.frame_post_draw, timeout_ms)


## 신호 하나를 상한 시간까지 기다림 → 왔으면 true, 상한이면 false. 신호가 오면 그 콜백 안에서 바로 돌아온다(한 프레임 늦지 않음)
static func wait_signal(tree: SceneTree, sig: Signal, timeout_ms: int) -> bool:
	var w := _Waiter.new()
	sig.connect(w.on_signal, CONNECT_ONE_SHOT)
	var timer: SceneTreeTimer = tree.create_timer(float(timeout_ms) / 1000.0, true, false, true)
	timer.timeout.connect(w.on_timeout)
	var got: bool = await w.finished
	if sig.is_connected(w.on_signal):
		sig.disconnect(w.on_signal)
	if timer.timeout.is_connected(w.on_timeout):
		timer.timeout.disconnect(w.on_timeout)
	return got


## 이유가 있으면 suite에 실패로 내고 true(부르는 시험 몸통은 바로 return). 없으면 false
static func stop(suite: GdUnitTestSuite, problem: String) -> bool:
	if problem.is_empty():
		return false
	suite.fail(problem)
	return true


## 신호 또는 시간 상한 — 먼저 온 쪽 하나만 finished로 알린다(인수 없는 신호만 — frame_post_draw처럼)
class _Waiter:
	extends RefCounted
	signal finished(got: bool)
	var _done: bool = false

	func on_signal() -> void:
		_finish(true)

	func on_timeout() -> void:
		_finish(false)

	func _finish(got: bool) -> void:
		if _done:
			return
		_done = true
		finished.emit(got)
