class_name SceneManager
extends Node
## GameManager.route_requested의 유일한 수행자(ARCHITECTURE §5.14.3). ContentRoot 자식만 바꾸고 UIRoot 주 화면은 UIManager.replace()로.
## 전환 절차 정본 = §7.4 S1~S7(ADR-0024):
##   S1(request 안, 동기): load_generation++ · 입력 잠금 · 덮개 시작 · transition_started — 나머지는 call_deferred(SC-8).
##   S2(덮개가 다 덮인 뒤 + 다음 유휴 시점): 떠나는 콘텐츠 teardown()·queue_free · 범위 해제(스테이지·이전 월드).
##   S3·S4: 새 자원 요청(메뉴 = core load_now, 시험 씬 = stage request_async) → load_finished 수신(세대가 다르면 버림).
##   S5: 인스턴스 → root.setup(services, args) **먼저** → add_child · UIManager replace/clear.
##   S6(실패): 만들던 것 정리 → transition_failed → GameManager.on_route_failed(T18). 빈 화면으로 남지 않는다.
##   S7: 덮개 걷기 → 입력 풀기 → transition_finished → GameManager.on_route_finished(Flow 확정 — GM-1).
## **있는 Route**: MAIN_MENU · BOOT_ERROR · TEST_SCENE + **PUZZLE(P3-G 단계 3 — §5.14.3 PUZZLE 행·§7.4 S3·S5)**. WORLD_MAP(P4)·HUB(P4
##   world_hub)은 화면이 없어 S6 `screen_unavailable`로 실패 → T18 대체 경로(N-E09). 콘텐츠 인스턴스(Node)는 캐시하지 않는다(SC-2).
## PUZZLE: ContentRoot는 비움(D-037). S3 = core 씬 puzzle_stage.tscn을 stage 범위로 request_async(모듈 backdrop_scene은 P4). S5 =
##   UIManager.replace(&"coding_editor", {session}) → 화면 get_3d_host()(BoardFrame의 BoardViewport, own_world_3d) 안에 PuzzleStage —
##   setup(services, {session} + route.args + 셸 input·audio) **먼저** → add_child. 호스트가 없으면 S6 `puzzle_host_missing`. 현재 콘텐츠
##   (get_current_content) = 그 PuzzleStage — S2에서 teardown()·queue_free(화면은 다음 전환의 replace/clear가 해제).
## 구독은 메서드 Callable만(D44-6). get_tree().change_scene_*는 쓰지 않는다(SC-1·R-16).
## S5 args(P2-D — Queen Q-B1): TEST_SCENE(·앞으로 HUB) 콘텐츠 루트의 setup(services, args)에 **셸의 InputManager**(`args["input"]` — 허브가
##   자기 것을 따로 만들지 않게: 모달 UI_MODAL·전환 잠금이 탐험 입력을 막는다)와 **AudioManager**(`args["audio"]` — 탐험 효과음, set_audio로
##   받은 것)를 route.args 위에 얹어 넘긴다. 시험 씬처럼 모르는 키는 무시한다(setup은 필요한 키만 읽는다).
signal transition_started(route: Route, generation: int)
signal transition_finished(route: Route, generation: int)
signal transition_failed(route: Route, generation: int, error: BokoError)

const MENU_BACKDROP: String = "res://presentation/menus/main_menu/menu_backdrop.tscn"
const PUZZLE_STAGE: String = "res://presentation/puzzle/puzzle_stage.tscn"
const PUZZLE_SCREEN: StringName = &"coding_editor"
const SLOW_LOAD_WARN_MSEC: int = 10000
## 목적지 화면이 있는 Route 종류(S3·S5가 처리하는 것 — 그 밖은 S6 screen_unavailable). 화면이 생기는 Phase에 여기 더한다(P4 = WORLD_MAP·HUB).
## 일시정지 메뉴는 이 표로 "목적지 화면이 있는 항목만" 보인다(Queen D-061 — P3-H): 없는 목적지로 leave_stage를 부르면 T18 연쇄로
## BOOT_ERROR·월드 unavailable이 된다(P3-G Q-G3).
const SCREEN_ROUTES: Array[Route.Kind] = [Route.Kind.MAIN_MENU, Route.Kind.BOOT_ERROR, Route.Kind.TEST_SCENE, Route.Kind.PUZZLE]
const LOADING_OVERLAY_SCRIPT: String = "res://presentation/ui/overlays/loading_overlay.gd"

## 전환 연출 길이 배율(테스트는 0 — 연출 없이 같은 S1~S7 순서). 제품 = 1.0.
var transition_time_scale: float = 1.0

var _services: AppServices = null
var _content_root: Node3D = null
var _ui: UIManager = null
var _overlay_root: CanvasLayer = null
var _input: InputManager = null
var _audio: AudioManager = null
var _perf_sampler: PerfSampler = null
var _cover: Control = null

var _load_generation: int = 0
var _transitioning: bool = false
var _route: Route = null                 # 진행 중인 전환
var _current_route: Route = null         # 마지막으로 끝난 전환
var _current_content: Node = null
var _deferred_ready: bool = false        # S1 뒤 유휴 시점에 도달
var _covered: bool = false               # 덮개가 다 덮임
var _left: bool = false                  # S2를 했다
var _waiting: Dictionary = {}            # request_id → path (이번 세대)
var _wait_started_msec: int = 0
var _slow_warned: bool = false
var _finishing: bool = false             # S7 덮개 걷는 중


func setup(services: AppServices, content_root: Node3D, ui: UIManager, overlay_root: CanvasLayer, input: InputManager) -> void:
	_services = services
	_content_root = content_root
	_ui = ui
	_overlay_root = overlay_root
	_input = input
	services.game.route_requested.connect(request)
	transition_finished.connect(_report_finished)
	transition_failed.connect(_report_failed)
	services.assets.load_finished.connect(_on_load_finished)
	if ui != null:
		ui.back_unhandled.connect(_on_back_unhandled)
	var overlay_script: GDScript = load(LOADING_OVERLAY_SCRIPT) as GDScript
	_cover = overlay_script.new() as Control
	if ui != null:
		_cover.theme = ui.get_theme()
	overlay_root.add_child(_cover)
	_cover.connect(&"covered", _on_covered)
	_cover.connect(&"uncovered", _on_uncovered)


## 셸 AudioManager(App._attach_shell이 setup 뒤 1회 — §5.14.3 setup 시그니처는 그대로 두고 더한 보조). 콘텐츠 args["audio"]로 넘긴다.
func set_audio(audio: AudioManager) -> void:
	_audio = audio


## 디버그·벤치 성능 오버레이의 표본기(App이 오버레이를 붙였을 때만). 콘텐츠 args["perf_sampler"] — 허브가 플레이어 물리 시간을 넘긴다
func set_perf_sampler(sampler: PerfSampler) -> void:
	_perf_sampler = sampler


## S5에서 콘텐츠 루트 setup에 넘길 args(route.args + 셸 input·audio(+ 오버레이 표본기) — 머리 주석). 시험이 같은 값을 확인한다.
func content_args(route: Route) -> Dictionary:
	var out: Dictionary = route.args.duplicate() if route != null else {}
	if _input != null:
		out["input"] = _input
	if _audio != null:
		out["audio"] = _audio
	if _perf_sampler != null:
		out["perf_sampler"] = _perf_sampler
	return out


## 이 Route 종류로 갈 화면이 있는가(SCREEN_ROUTES) — 일시정지 메뉴 목적지 표시(D-061)
static func has_destination(kind: Route.Kind) -> bool:
	return SCREEN_ROUTES.has(kind)


## 새 전환을 시작하고 올린 load_generation을 돌려준다. 앞 전환이 아직 진행 중이면 그 결과는 버려진다(GM-2).
func request(route: Route) -> int:
	_load_generation += 1
	var gen: int = _load_generation
	_route = route
	_transitioning = true
	_deferred_ready = false
	_covered = false
	_left = false
	_finishing = false
	_waiting.clear()
	_slow_warned = false
	if _input != null:
		_input.set_locked(true, &"transition")
	_cover.move_to_front()
	_cover.call(&"cover", _duration(route))
	_debug("transition started", {"route": route.to_dict(), "generation": gen})
	transition_started.emit(route, gen)
	_continue.call_deferred(gen)
	return gen


func get_load_generation() -> int:
	return _load_generation


func is_transitioning() -> bool:
	return _transitioning


func get_current_route() -> Route:
	return _current_route


## ContentRoot의 현재 씬 루트(시험 씬·메뉴 배경). 없으면 null(LK-T01·T02)
func get_current_content() -> Node:
	if _current_content != null and is_instance_valid(_current_content):
		return _current_content
	return null


func _process(_delta: float) -> void:
	if not _transitioning or _waiting.is_empty() or _slow_warned or _services == null:
		return
	if _services.clock.now_msec() - _wait_started_msec >= SLOW_LOAD_WARN_MSEC:
		_slow_warned = true
		_services.logger.warn(&"scene", "scene load is taking longer than 10 s", {"route": _route.to_dict()})


# ------------------------------------------------------------------------------------------------ S2~S7
func _continue(gen: int) -> void:
	if gen != _load_generation:
		return
	_deferred_ready = true
	_try_leave(gen)


func _on_covered() -> void:
	_covered = true
	_try_leave(_load_generation)


func _try_leave(gen: int) -> void:
	if gen != _load_generation or not _transitioning or _left or not _deferred_ready or not _covered:
		return
	_left = true
	_leave_current(_route)                       # S2
	_request_assets(gen)                         # S3


## S2 — 떠나는 쪽 정리(새 자원을 요청하기 전에)
func _leave_current(next: Route) -> void:
	var content: Node = get_current_content()
	if content != null:
		if content.has_method("teardown"):
			content.call("teardown")
		if content.get_parent() != null:
			content.get_parent().remove_child(content)
		content.queue_free()
	_current_content = null
	var prev: Route = _current_route
	if prev == null:
		return
	if prev.kind == Route.Kind.TEST_SCENE or prev.kind == Route.Kind.PUZZLE:
		_services.assets.release_scope(AssetLoaderPort.SCOPE_STAGE)
	var prev_world: StringName = prev.world_id if prev.kind == Route.Kind.HUB or prev.kind == Route.Kind.PUZZLE else &""
	var next_world: StringName = next.world_id if next.kind == Route.Kind.HUB or next.kind == Route.Kind.PUZZLE else &""
	if prev_world != &"" and prev_world != next_world:
		_services.assets.release_scope(AssetLoaderPort.world_scope(prev_world))


## S3 — 새 자원 요청
func _request_assets(gen: int) -> void:
	var route: Route = _route
	match route.kind:
		Route.Kind.MAIN_MENU, Route.Kind.BOOT_ERROR:
			_build(gen)
		Route.Kind.TEST_SCENE:
			if route.scene_path.is_empty() or not ResourceLoader.exists(route.scene_path):
				_fail(gen, BokoError.make(&"scene_missing", "test scene not found", "", {"path": route.scene_path}))
				return
			_wait_started_msec = _services.clock.now_msec()
			var id: int = _services.assets.request_async(route.scene_path, AssetLoaderPort.SCOPE_STAGE)
			_waiting[id] = route.scene_path
		Route.Kind.PUZZLE:
			if route.session == null or route.session.is_closed():
				_fail(gen, BokoError.make(&"session_missing", "puzzle route has no open stage session", "",
						{"stage_id": String(route.stage_id)}))
				return
			_wait_started_msec = _services.clock.now_msec()
			var pid: int = _services.assets.request_async(PUZZLE_STAGE, AssetLoaderPort.SCOPE_STAGE)
			_waiting[pid] = PUZZLE_STAGE
		_:
			_fail(gen, BokoError.make(&"screen_unavailable", "this route has no screen yet (SCREEN_ROUTES)", "",
					{"route": Route.kind_name(route.kind)}))


## S4 — 세대가 다른 결과는 버린다
func _on_load_finished(request_id: int, path: String, ok: bool) -> void:
	if not _transitioning or not _waiting.has(request_id):
		return
	_waiting.erase(request_id)
	if not ok:
		_fail(_load_generation, BokoError.make(&"scene_load_failed", "scene could not be loaded", "", {"path": path}))
		return
	if _waiting.is_empty():
		_build(_load_generation)


## S5 — 검사 → 인스턴스 → setup(먼저) → add_child · UI
func _build(gen: int) -> void:
	if gen != _load_generation:
		return
	var route: Route = _route
	var content: Node = null
	match route.kind:
		Route.Kind.MAIN_MENU:
			content = _instance(_services.assets.load_now(MENU_BACKDROP, AssetLoaderPort.SCOPE_CORE), {})
			if content == null:
				_fail(gen, BokoError.make(&"scene_load_failed", "menu backdrop could not be loaded", "", {"path": MENU_BACKDROP}))
				return
			if _ui.replace(&"main_menu", route.args) == null:
				content.free()
				_fail(gen, BokoError.make(&"screen_missing", "main menu screen missing"))
				return
			if bool(route.args.get("first_run", false)) and _ui.has_screen(&"first_run"):
				_ui.push(&"first_run", {})   # first_run 화면은 P4(WF-01) — 그 전에는 메인 메뉴 그대로(N-E11)
		Route.Kind.BOOT_ERROR:
			if _ui.replace(&"boot_error", {"error": route.error}) == null:
				_fail(gen, BokoError.make(&"screen_missing", "boot error screen missing"))
				return
		Route.Kind.TEST_SCENE:
			content = _instance(_services.assets.get_loaded(route.scene_path), content_args(route))
			if content == null:
				_fail(gen, BokoError.make(&"scene_load_failed", "test scene could not be instantiated", "", {"path": route.scene_path}))
				return
			_ui.clear()
		Route.Kind.PUZZLE:
			if not _build_puzzle(gen, route):
				return
			_finish(gen)
			return
	if content != null:
		_content_root.add_child(content)
		_current_content = content
	_finish(gen)


## S5 PUZZLE — 화면 먼저(replace) → 그 화면의 3D 호스트 안에 PuzzleStage(setup 먼저 → add_child). 실패면 만든 것을 거두고 S6
func _build_puzzle(gen: int, route: Route) -> bool:
	var screen_args: Dictionary = {"session": route.session}
	if _perf_sampler != null:
		screen_args["perf_sampler"] = _perf_sampler           # 화면 반영 시간 = 스크립트 구간 editor(CR-M1)
	var screen: Control = _ui.replace(PUZZLE_SCREEN, screen_args)
	if screen == null:
		_fail(gen, BokoError.make(&"screen_missing", "puzzle screen missing", "", {"screen": String(PUZZLE_SCREEN)}))
		return false
	var editor: CodingEditorScreen = screen as CodingEditorScreen
	var host: SubViewport = editor.get_3d_host() if editor != null else null
	if host == null:
		_ui.clear()
		_fail(gen, BokoError.make(&"puzzle_host_missing", "puzzle screen has no 3D host", "", {"screen": String(PUZZLE_SCREEN)}))
		return false
	var args: Dictionary = content_args(route)
	args["session"] = route.session
	var stage: Node = _instance(_services.assets.get_loaded(PUZZLE_STAGE), args)
	if stage == null:
		_ui.clear()
		_fail(gen, BokoError.make(&"scene_load_failed", "puzzle stage could not be instantiated", "", {"path": PUZZLE_STAGE}))
		return false
	host.add_child(stage)
	_current_content = stage
	return true


func _instance(res: Resource, args: Dictionary) -> Node:
	var packed: PackedScene = res as PackedScene
	if packed == null:
		return null
	var node: Node = packed.instantiate()
	if node == null:
		return null
	if node.has_method("setup"):
		node.call("setup", _services, args)    # 트리에 붙이기 전(§4.3)
	return node


## S7 — 덮개 걷기 → (걷힌 뒤) 입력 풀기 → transition_finished
func _finish(gen: int) -> void:
	if gen != _load_generation:
		return
	_finishing = true
	_cover.call(&"uncover", _duration(_route))


func _on_uncovered() -> void:
	if not _transitioning or not _finishing:
		return
	var route: Route = _route
	var gen: int = _load_generation
	_transitioning = false
	_finishing = false
	_current_route = route
	_route = null
	if _input != null:
		_input.set_locked(false, &"transition")
	_debug("transition finished", {"route": route.to_dict(), "generation": gen})
	transition_finished.emit(route, gen)


## S6 — 만들던 것은 S2와 같은 순서로 정리(여기까지 붙인 것 없음) → 덮개를 걷고 → transition_failed(대체 Route는 GameManager가)
func _fail(gen: int, error: BokoError) -> void:
	if gen != _load_generation:
		return
	var route: Route = _route
	_transitioning = false
	_finishing = false
	_waiting.clear()
	_route = null
	if _input != null:
		_input.set_locked(false, &"transition")
	_cover.call(&"uncover", 0.0)
	_services.logger.warn(&"scene", "transition failed", {"route": route.to_dict(), "code": String(error.code)})
	transition_failed.emit(route, gen, error)


func _report_finished(route: Route, _generation: int) -> void:
	_services.game.on_route_finished(route)


func _report_failed(route: Route, _generation: int, error: BokoError) -> void:
	_services.game.on_route_failed(route, error)


## UIManager가 뒤로 규칙으로 처리할 것이 없을 때 — 콘텐츠(시험 씬 등)의 handle_back()으로
func _on_back_unhandled() -> void:
	var content: Node = get_current_content()
	if content != null and content.has_method("handle_back"):
		content.call("handle_back")


func _duration(route: Route) -> float:
	if route == null or transition_time_scale <= 0.0:
		return 0.0
	match route.transition:
		&"none":
			return 0.0
		&"tile_flip":
			return UiTokens.TILE_FLIP_SEC * 0.5 * transition_time_scale
	return UiTokens.WIPE_SEC * transition_time_scale


func _debug(message: String, data: Dictionary) -> void:
	if _services != null and _services.logger != null:
		_services.logger.debug(&"scene", message, data)
