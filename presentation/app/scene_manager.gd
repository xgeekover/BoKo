class_name SceneManager
extends Node
## GameManager.route_requested의 유일한 수행자(ARCHITECTURE §5.14.3). ContentRoot 자식만 바꾸고 UIRoot 주 화면은 UIManager.replace()로.
## 전환 절차 정본 = §7.4 S1~S7(ADR-0024):
##   S1(request 안, 동기): load_generation++ · 입력 잠금 · 덮개 시작 · transition_started — 나머지는 call_deferred(SC-8).
##   S2(덮개가 다 덮인 뒤 + 다음 유휴 시점): 떠나는 콘텐츠 teardown()·(허브면 HookHost.release_all)·queue_free · 범위 해제(스테이지·이전 월드).
##     teardown **앞**에 떠나는 콘텐츠 · UIRoot의 재질 셰이더를 ShaderKeeper에 남긴다(BUG-0094 — 같은 셰이더를 장면마다 다시 컴파일하지 않게,
##     키마다 재질 하나(BaseMaterial3D = 텍스처 없는 사본 · 파티클 처리 재질 = 원본) · 앱 수명. 노드 인스턴스는 그대로 캐시하지 않는다 — SC-2).
##   S3·S4: 새 자원 요청(메뉴·월드맵 = core load_now, 시험 씬 = stage request_async, 허브 = 모듈 entry_scene world:<id> + world_hub core)
##   → load_finished 수신(세대가 다르면 버림).
##   S5: (모듈 씬이면 입구 검사) → 인스턴스 → root.setup(services, args) **먼저** → add_child · UIManager replace/clear.
##   S6(실패): 만들던 것 정리(이번에 새로 쥔 범위 포함) → transition_failed → GameManager.on_route_failed(T18). 빈 화면으로 남지 않는다.
##   S7: 덮개 걷기 → 입력 풀기 → transition_finished → GameManager.on_route_finished(Flow 확정 — GM-1).
## **(BUG-0097 · BUG-0089 — P7-I1) 덮개 연출이 있는 전환(_duration > 0 — 제품)의 틀 차례**: 새 장면의 무거운 일(S2~S5 · 첫 그리기 = 처음 쓰는 재질
##   셰이더 컴파일)을 **덮인 채 시작한 틀**에서 하고, 그 첫 그리기가 덮개 아래에서 끝난 뒤에 걷는다.
##   ① 덮개가 다 덮인 틀(덮개 트윈 끝 → covered)에서는 S2를 하지 않는다 — 그 틀은 다 덮인 덮개를 바로 그리고, S2는 다음 틀(_process → call_deferred,
##      그 틀의 _process들이 모두 돈 뒤)에. 전에는 덮개를 다 덮은 그 틀 안에서 메인 → 월드맵 S2~S5(M4 탐침 31 ~ 80 ms) + 첫 그리기(처음 75 ms)를 해,
##      틀 시작 때 덮개가 아직 덜 덮였던 그 틀이 100 ms를 넘었다(BUG-0097 — 측정은 덮개 밖으로 셈).
##   ② 마지막 무거운 틀(S5를 마친 틀 = 그 끝에 새 장면 첫 그리기 · ③을 붙인 틀)을 지나고 보통 틀 하나 더 덮어 둔 뒤 걷는다
##      (UNCOVER_AFTER_BUILD_FRAMES) — 걷기 트윈의 첫 걸음이 긴 틀의 시간을 한꺼번에 받아 덮개가 한 번에 크게 열리지 않게.
##   ③ 미리 그리기(화면 계약 선택 메서드 `make_warmup() -> Node` — 새 콘텐츠 · 맨 위 화면이 가지면): S5 **다음 틀**에(새 장면 첫 그리기와 한 틀에
##      겹치지 않게) 그 노드(보통 own_world_3d SubViewport · UPDATE_ONCE)를 이 노드 아래 붙여 덮개 아래에서 한 번 그리고, 그 재질의 셰이더 키를
##      ShaderKeeper에 남긴 뒤 다음 틀에 떼어 해제한다(노드는 캐시하지 않음 — ADR-0024 결정 5). 이 앱에서 이미 미리 그린 키뿐이면 그리지 않고 바로 해제(틀을
##      더 쓰지 않음). 예: 월드맵 화면 = 👕 보코 상태 3D 미리보기(BUG-0089).
##      (Core 0.3.4 — 단계 5 R-β 5 · 단계 6 P7-F) **make_warmup 계약**: 화면은 **새로 만든 · 부모 없는(트리 밖) 노드**를 돌려주고(없으면 null) 소유는 이
##      SceneManager로 넘어온다(덮개 아래 붙였다가 해제). 위반 — 부모가 있음 · 트리 안 · 이미 넘겨받은 노드를 다시 줌 · 해제된 객체 · 노드 아님 — 이면 경고
##      (원인마다 한 번)하고 **건너뛴다(해제하지 않는다 — 그 노드는 아직 화면 것)**. 셰이더 키는 그 노드가 **한 틀 실제로 그려진 뒤**에만 "데워짐"으로 적는다
##      (붙인 뒤 엔진이 그린 틀 수가 늘었나 — Engine.get_frames_drawn). 창이 최소화돼 그 틀이 안 그려지면 적지 않아 다음 들어갈 때 다시 그린다. 그린 틀이
##      하나도 없는 실행(headless — 그리기 · 셰이더 컴파일 자체가 없다)은 붙였다 뗀 것을 그린 것으로 본다(다시 해도 얻는 것이 없음).
##   ④ (Core 0.3.4 — BUG-0098 · BUG-0099, P7-F) **메뉴 화면 미리 읽기**: 앱에서 처음 덮개 연출이 있는 전환(부팅 → 메인 메뉴)의 ③ 차례에 한 번,
##      처음 열 때 멈칫하던 메뉴 화면(WARM_SCREENS — ⚙ 설정 · 📖 배움 노트 · 👕 보코 상태)의 씬을 core 범위(앱 수명)로 **스레드 로딩**(request_async)
##      한다. 처음 여는 틀의 대부분이 그 씬 · 스크립트를 디스크에서 읽고 컴파일하는 일이었다(headless M4 탐침: 배움 노트 load 38 ms · 설정 22 ms —
##      메모 PHASE7_NOTES_F.md 5절). 노드는 만들지 않는다(RM-6 — 연 화면은 닫으면 해제 그대로, ADR-0024). 틀을 더 쓰지 않는다(기다리지 않음).
##   덮개 연출이 없으면(길이 0 — 시험 셸 · none) 예전 그대로(같은 틀 S2 · 바로 걷기 · 미리 그리기 · 미리 읽기 없음 — 덮개가 없어 숨길 곳이 없다).
## (BUG-0089) GROUP — 화면이 자기 재질 셰이더 키를 남길 때 이 노드를 찾는 길(keep_shaders_from — 보코 상태 미리보기).
## **있는 Route**: MAIN_MENU · BOOT_ERROR · TEST_SCENE · PUZZLE(P3-G) + **WORLD_MAP · HUB(P4-G 단계 3 — §5.14.3 표·§7.3·§7.4)**. 콘텐츠
##   인스턴스(Node)는 캐시하지 않는다(SC-2).
## PUZZLE: ContentRoot는 비움(D-037). S3 = core 씬 puzzle_stage.tscn을 stage 범위로 request_async(모듈 backdrop_scene은 P6). S5 =
##   UIManager.replace(&"coding_editor", {session}) → 화면 get_3d_host()(BoardFrame의 BoardViewport, own_world_3d) 안에 PuzzleStage —
##   setup(services, {session} + route.args + 셸 input·audio) **먼저** → add_child. 호스트가 없으면 S6 `puzzle_host_missing`. 현재 콘텐츠
##   (get_current_content) = 그 PuzzleStage — S2에서 teardown()·queue_free(화면은 다음 전환의 replace/clear가 해제).
## WORLD_MAP(P4): ContentRoot = 월드맵 3D(`WORLD_MAP_3D` — 화면 소유자 P4-U가 만들면 그것, 없으면 메뉴 배경 자산 재사용 — Q-P4-8), core 범위.
##   UIRoot = replace(&"world_map", route.args)(T18 대체 경로의 {notice_key, world_id}가 여기로). 화면 표에 `world_map`이 아직 없으면(화면 등록 =
##   P4-U, 같은 날 병합) clear() + WARN `screen_unregistered` — 전환은 끝난다(T18 대체 경로 끝이 BOOT_ERROR로 번지지 않게. 메모 N-G03).
## HUB(P4): S3 **앞** = 입구 관문(P4-FS — R-α RA-06, check_hub_entry_before_load): AppServices.module_probe가 있으면 probe_scene(path) — 프로브의
##   로드 전 관문(숨김·`.remap`·의존 닫힘 텍스트)을 지난 뒤에만 로드 → ok·rule_issues(§3.6.2 ④⑤). 걸리면 S6(진입 씬은 요청조차 하지 않는다).
##   S3 = 모듈 `entry_scene`(WorldManager.get_entry_scene_path — world:<id> 범위) + `world_hub.tscn`(core) 함께 request_async. S5 =
##   **입구 검사**(MODULE_SYSTEM §11.2 ③ — 인스턴스 전에, check_hub_entry — 프로브는 이미 돌았으므로 마커만): 로드된 PackedScene의 SceneState로
##   **마커 확인**(hub.player_spawn·stage_board_anchor·npcs[].hub_anchor — 있음·하나뿐).
##   실패 = S6(BokoError code = 원인 — GameManager T18이 REF_ENTRY_SCENE_FAILED details.reason으로 보고) → world_hub 인스턴스 + **HookHost**
##   (이 허브 전용 Node — 조립 루트가 준 ModuleScriptLoader로 setup, 이름 "HookHost") → root.setup(services, content_args + {world_id, anchor,
##   world: WorldDefinition, hook_host, content_scene: entry PackedScene}) 먼저 → (setup이 HookHost를 붙이지 않았으면 여기서 허브 루트 자식으로 —
##   §7.2) → ContentRoot add_child → UIRoot = replace(&"explore_hud", {world_id})(화면 표에 없으면 clear() — 위와 같은 규칙).
## 전환 연출(UI_UX_SPEC §2.2): route.transition(cloud_wipe·tile_flip 0.8 s·none)을 덮개에 알린다(덮개가 set_transition을 가지면 — 그림은
##   덮개 소유자 P4-U). 길이 = _duration.
##   (Core 0.3.4 BUG-0100) **움직임 줄이기**(설정 `accessibility.reduce_motion` — UX-R20 · UI_UX_SPEC §7.7)도 함께 넘긴다(`set_transition(kind, reduce_motion)`
##   → 덮개 = 페이드). 전에는 kind만 넘겨 덮개가 늘 구름 닦기 · 타일 넘김이었다(P4부터). 덮인 채(전환 중) 그 설정이 바뀌면 덮개에 다시 알린다 — 걷기부터
##   새 모양(덮개 규칙: 모양으로 덮였으면 모양으로, 페이드로 덮였으면 페이드로 걷고, 움직임 줄이기가 켜지면 페이드로 걷는다).
## 구독은 메서드 Callable만(D44-6). get_tree().change_scene_*는 쓰지 않는다(SC-1·R-16).
## S5 args(P2-D — Queen Q-B1): TEST_SCENE·HUB 콘텐츠 루트의 setup(services, args)에 **셸의 InputManager**(`args["input"]` — 허브가
##   자기 것을 따로 만들지 않게: 모달 UI_MODAL·전환 잠금이 탐험 입력을 막는다)와 **AudioManager**(`args["audio"]` — 탐험 효과음, set_audio로
##   받은 것)를 route.args 위에 얹어 넘긴다. 시험 씬처럼 모르는 키는 무시한다(setup은 필요한 키만 읽는다).
signal transition_started(route: Route, generation: int)
signal transition_finished(route: Route, generation: int)
signal transition_failed(route: Route, generation: int, error: BokoError)

const MENU_BACKDROP: String = "res://presentation/menus/main_menu/menu_backdrop.tscn"
const PUZZLE_STAGE: String = "res://presentation/puzzle/puzzle_stage.tscn"
const PUZZLE_SCREEN: StringName = &"coding_editor"
const WORLD_HUB: String = "res://presentation/explore/world_hub.tscn"
## 월드맵 3D 배경(ARCHITECTURE §5.14.3 경로 제안 — 화면 소유자 P4-U). 파일이 없으면 메뉴 배경(MENU_BACKDROP)을 다시 쓴다(Q-P4-8)
const WORLD_MAP_3D: String = "res://presentation/menus/world_map/world_map_3d.tscn"
const WORLD_MAP_SCREEN: StringName = &"world_map"
const HUB_HUD_SCREEN: StringName = &"explore_hud"
const STUDIO_SCREEN: StringName = &"studio"       # (0.4.0 — ADR-0029) 내 스튜디오 목록. 고치기 화면은 목록이 그 위에 push
const HOOK_HOST_NAME: String = "HookHost"
const SLOW_LOAD_WARN_MSEC: int = 10000
## 목적지 화면이 있는 Route 종류(S3·S5가 처리하는 것 — 그 밖은 S6 screen_unavailable). 화면이 생기는 Phase에 여기 더한다(P4 = WORLD_MAP·HUB).
## 일시정지 메뉴는 이 표로 "목적지 화면이 있는 항목만" 보인다(Queen D-061 — P3-H): 없는 목적지로 leave_stage를 부르면 T18 연쇄로
## BOOT_ERROR·월드 unavailable이 된다(P3-G Q-G3).
## P4-G 단계 3: + WORLD_MAP · HUB(그래서 일시정지 메뉴에 「섬으로」·「월드맵」이 저절로 나타난다 — PauseMenu.leave_items).
const SCREEN_ROUTES: Array[Route.Kind] = [Route.Kind.MAIN_MENU, Route.Kind.BOOT_ERROR, Route.Kind.TEST_SCENE, Route.Kind.PUZZLE,
		Route.Kind.WORLD_MAP, Route.Kind.HUB, Route.Kind.STUDIO]
const LOADING_OVERLAY_SCRIPT: String = "res://presentation/ui/overlays/loading_overlay.gd"
## (BUG-0089) 화면 · 콘텐츠가 SceneManager를 찾는 그룹(keep_shaders_from)
const GROUP: StringName = &"boko_scene_manager"
## (BUG-0097) S5를 마친 틀부터 걷기를 시작하는 틀까지(2 = 마친 틀의 첫 그리기 + 그다음 보통 틀 하나)
const UNCOVER_AFTER_BUILD_FRAMES: int = 2
## (BUG-0089) 화면 계약 선택 메서드 — 덮개 아래에서 한 번 그려 둘 노드를 준다(없으면 null)
const WARMUP_METHOD: StringName = &"make_warmup"
## (BUG-0089) 미리 그리기 기록(get_warmup_log)은 최근 이만큼만(긴 실행에서 쌓이지 않게)
const WARMUP_LOG_MAX: int = 16
## (R-β 5) 넘겨받은 미리 그리기 노드 id를 이만큼 기억한다(같은 노드를 다시 주는 계약 위반 판별)
const WARMUP_TAKEN_MAX: int = 32
## (BUG-0098 · BUG-0099 — 머리 주석 ④) 미리 읽을 메뉴 화면 id(UIManager.SCREENS 키 — 경로는 화면 표에서). 탐험 · 퍼즐 위에서 여는 화면
const WARM_SCREENS: Array[StringName] = [&"settings", &"learning_guide", &"character_status"]

## 전환 연출 길이 배율(테스트는 0 — 연출 없이 같은 S1~S7 순서). 제품 = 1.0.
var transition_time_scale: float = 1.0
## (R-β 5) 시험 보조 — 미리 그리기가 그려졌나를 볼 "엔진이 그린 틀 수"를 주는 Callable(-> int). 비면 Engine.get_frames_drawn()(제품). headless 시험이
## 최소화 창(그 틀이 안 그려짐)과 그려진 틀을 흉내 낸다
var frames_drawn_source: Callable = Callable()

var _services: AppServices = null
var _content_root: Node3D = null
var _ui: UIManager = null
var _overlay_root: CanvasLayer = null
var _input: InputManager = null
var _audio: AudioManager = null
var _perf_sampler: PerfSampler = null
var _hook_loader: ModuleScriptLoader = null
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
var _hub_entry: String = ""              # HUB 전환 — 이번에 요청한 모듈 entry_scene 경로
var _requested_scope: StringName = &""   # 이번 전환이 새로 쥔 범위(S6에서 놓는다 — world:<id>·stage)
var _unregistered_warned: Dictionary = {}   # 화면 ID → true(화면 표에 없음 WARN은 한 번)
var _shader_keeper: ShaderKeeper = ShaderKeeper.new()   # (BUG-0094) 재질 셰이더 살려 두기 — 앱 수명
var _keeper_cap_warned: bool = false
# (BUG-0097 · BUG-0089) 덮개 연출이 있는 전환의 틀 차례(머리 주석 ①②③) — Engine.get_process_frames 기준
var _covered_frame: int = -1             # 덮개가 다 덮인 틀(그 틀에서는 S2를 하지 않는다)
var _leave_queued: bool = false          # 다음 틀 S2를 걸었다
var _holding: bool = false               # S5를 마치고 첫 그리기를 기다리며 덮어 두는 중
var _built_frame: int = -1               # S5를 마친 틀
var _heavy_frame: int = -1               # 마지막 무거운 틀(S5 · 미리 그리기를 붙인 틀) — 그 뒤 보통 틀 하나를 지나 걷는다
var _warm_pending: bool = false          # S5 다음 틀에 미리 그리기를 붙일 차례
var _warmups: Array[Node] = []           # 덮개 아래에서 그리는 중인 미리 그리기 노드(다음 틀에 해제)
var _warmed_keys: Dictionary = {}        # 이 앱에서 미리 그린(그 틀이 실제로 그려진) 셰이더 키(ShaderKeeper.key_of) → true
var _warmup_log: Array[Dictionary] = []  # 시험 · 진단: 미리 그리기마다 {name, frame, keys, attached, drawn, skipped} — 최근 WARMUP_LOG_MAX개
var _warm_open: Array[Dictionary] = []   # (R-β 5) 붙인 미리 그리기마다 {entry(기록), keys} — 뗄 때 그려졌으면 키를 데워짐으로
var _warm_drawn_mark: int = -1           # (R-β 5) 붙일 때 엔진이 그린 틀 수
var _warm_taken: Array[int] = []         # (R-β 5) 넘겨받은 미리 그리기 노드 id(최근 WARMUP_TAKEN_MAX개)
var _warm_warned: Dictionary = {}        # (R-β 5) 계약 위반 경고를 낸 "화면 스크립트|원인" → true(한 번만)
var _screens_warm: PackedStringArray = PackedStringArray()   # (BUG-0098 · 0099 ④) 미리 읽기를 요청한 화면 씬 경로(앱에서 한 번 — 비면 아직)


func setup(services: AppServices, content_root: Node3D, ui: UIManager, overlay_root: CanvasLayer, input: InputManager) -> void:
	_services = services
	_content_root = content_root
	_ui = ui
	_overlay_root = overlay_root
	_input = input
	add_to_group(GROUP)
	services.game.route_requested.connect(request)
	transition_finished.connect(_report_finished)
	transition_failed.connect(_report_failed)
	services.assets.load_finished.connect(_on_load_finished)
	if services.events != null:
		services.events.settings_changed.connect(_on_settings_changed)   # (BUG-0100) 덮인 채 움직임 줄이기가 바뀌면 덮개에 다시 알림
	if ui != null:
		ui.back_unhandled.connect(_on_back_unhandled)
		# (P4-I1 — P4-U CR-U2) UIManager 콘텐츠 알림: 화면이 지금 콘텐츠 루트를 물을 길(허브 일시정지 「🏠 출발점으로」 = 콘텐츠 respawn() — WF-10).
		# 구독이 아니라 질의 함수 하나(메서드 Callable — 이 SceneManager가 살아 있는 동안만 유효, 셸이 함께 해제)
		ui.set_content_provider(get_current_content)
	var overlay_script: GDScript = load(LOADING_OVERLAY_SCRIPT) as GDScript
	_cover = overlay_script.new() as Control
	if ui != null:
		_cover.theme = ui.get_theme()
	overlay_root.add_child(_cover)
	_cover.connect(&"covered", _on_covered)
	_cover.connect(&"uncovered", _on_uncovered)


## 허브 훅 로더(App이 setup 뒤 1회 — 조립 루트 CompositionRoot.make_hook_loader(): ARCHITECTURE §5.12.4 ModuleScriptLoader, 본문 P4-H).
## HUB 전환마다 새 HookHost(이 허브 전용 Node)를 이 로더로 setup한다. 주지 않았으면 HookHost.setup(services, null)
func set_hook_loader(loader: ModuleScriptLoader) -> void:
	_hook_loader = loader


func get_hook_loader() -> ModuleScriptLoader:
	return _hook_loader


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
	_covered_frame = -1
	_leave_queued = false
	_holding = false
	_built_frame = -1
	_heavy_frame = -1
	_warm_pending = false
	_drop_warmups()
	if _input != null:
		_input.set_locked(true, &"transition")
	_hub_entry = ""
	_requested_scope = &""
	_cover.move_to_front()
	_tell_cover_style(route)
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


## (BUG-0094) 재질 셰이더 살려 두기(시험 · 진단)
func get_shader_keeper() -> ShaderKeeper:
	return _shader_keeper


## (BUG-0089) 화면이 닫히기 전에(또는 재질을 만든 뒤) 자기 재질의 셰이더 키를 앱 수명 ShaderKeeper에 남긴다(S2 _keep_shaders와 같은 keeper · 같은 규칙 —
## 키마다 재질 하나). 새로 쥔 키 수
func keep_shaders_from(root: Node) -> int:
	var added: int = _shader_keeper.retain_from(root)
	_warn_keeper_cap()
	return added


## (BUG-0089) 시험 · 진단 — 미리 그리기 기록 {name, frame(받은 틀), keys(셰이더 키 수), attached(덮개 아래 붙였나 — 새 키가 없으면 false),
## drawn(붙인 틀이 실제로 그려져 키를 데워짐으로 적었나 — 떼기 전에는 false), skipped(계약 위반 원인 — "has_parent" · "in_tree" · "reused" · "freed" ·
## "not_a_node", 지켰으면 "")}
func get_warmup_log() -> Array[Dictionary]:
	return _warmup_log.duplicate(true)


## (BUG-0097) 시험 · 진단 — 지금 S5를 마치고 첫 그리기를 기다리며 덮어 두는 중인가
func is_holding_cover() -> bool:
	return _holding


## ContentRoot의 현재 씬 루트(시험 씬·메뉴 배경). 없으면 null(LK-T01·T02)
func get_current_content() -> Node:
	if _current_content != null and is_instance_valid(_current_content):
		return _current_content
	return null


func _process(_delta: float) -> void:
	if not _transitioning:
		return
	_step_cover_frames()
	if _waiting.is_empty() or _slow_warned or _services == null:
		return
	if _services.clock.now_msec() - _wait_started_msec >= SLOW_LOAD_WARN_MSEC:
		_slow_warned = true
		_services.logger.warn(&"scene", "scene load is taking longer than 10 s", {"route": _route.to_dict()})


## (BUG-0097 · BUG-0089) 덮개 연출이 있는 전환의 틀 차례(머리 주석 ①②③) — 틀마다(_process, 일시정지 중에도 — main ALWAYS)
func _step_cover_frames() -> void:
	if _route == null or not _animated():
		return
	var now: int = Engine.get_process_frames()
	if _covered and _deferred_ready and not _left and not _leave_queued and now > _covered_frame:
		_leave_queued = true
		_try_leave.call_deferred(_load_generation)       # ① 이 틀의 _process들이 모두 돈 뒤(덮인 채 시작한 틀)
	if not _holding or now <= _heavy_frame:
		return
	_drop_warmups()                                      # ③ 미리 그리기는 붙인 틀 끝에 그려졌다
	if _warm_pending:
		_warm_pending = false
		_warm_screens()                                  # ④ 앱에서 한 번 — 스레드 로딩이라 이 틀을 늘리지 않는다
		if _start_warmups() > 0:
			_heavy_frame = now                           # ③ 새 장면 첫 그리기와 다른 틀에서 그린다(한 틀에 두 컴파일이 겹치지 않게)
			return
	if now >= _heavy_frame + UNCOVER_AFTER_BUILD_FRAMES:
		_holding = false
		_finish(_load_generation)                        # ② 마지막 무거운 틀(첫 그리기 · 미리 그리기) 뒤 보통 틀 하나를 지나 걷는다


## 덮개 연출이 있는 전환인가(길이 > 0 — 제품). 시험 셸(배율 0) · none = false(예전 틀 차례 그대로)
func _animated() -> bool:
	return _duration(_route) > 0.0


# ------------------------------------------------------------------------------------------------ S2~S7
func _continue(gen: int) -> void:
	if gen != _load_generation:
		return
	_deferred_ready = true
	_try_leave(gen)


func _on_covered() -> void:
	_covered = true
	_covered_frame = Engine.get_process_frames()
	_try_leave(_load_generation)


func _try_leave(gen: int) -> void:
	if gen != _load_generation or not _transitioning or _left or not _deferred_ready or not _covered:
		return
	if _animated() and Engine.get_process_frames() <= _covered_frame:
		return                                           # (BUG-0097 ①) 덮개를 다 덮은 그 틀에서는 떠나지 않는다 — 다음 틀(_step_cover_frames)
	_left = true
	_leave_current(_route)                       # S2
	_request_assets(gen)                         # S3


## S2 — 떠나는 쪽 정리(새 자원을 요청하기 전에)
func _leave_current(next: Route) -> void:
	var content: Node = get_current_content()
	_keep_shaders(content)
	if content != null:
		if content.has_method("teardown"):
			content.call("teardown")
		var hook_host: HookHost = content.get_node_or_null(NodePath(HOOK_HOST_NAME)) as HookHost
		if hook_host != null:
			hook_host.release_all()                  # S2 ① — 허브 루트의 teardown이 이미 불렀어도 다시(두 번 불러도 안전해야 — 메모 N-G05)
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


## (BUG-0094) 떠나는 콘텐츠 · UIRoot(퍼즐 보드는 화면 안 SubViewport) 재질의 셰이더 키를 남긴다 — teardown · queue_free 앞
func _keep_shaders(content: Node) -> void:
	_shader_keeper.retain_from(content)
	_shader_keeper.retain_from(_ui)
	_warn_keeper_cap()


func _warn_keeper_cap() -> void:
	if _shader_keeper.over_cap_count() > 0 and not _keeper_cap_warned and _services != null and _services.logger != null:
		_keeper_cap_warned = true
		_services.logger.warn(&"scene", "shader keeper is full - later material shaders may be recompiled on every scene entry",
				{"held": _shader_keeper.held_count(), "cap": ShaderKeeper.MAX_HELD})


## S3 — 새 자원 요청
func _request_assets(gen: int) -> void:
	var route: Route = _route
	match route.kind:
		Route.Kind.MAIN_MENU, Route.Kind.BOOT_ERROR, Route.Kind.WORLD_MAP, Route.Kind.STUDIO:
			_build(gen)
		Route.Kind.HUB:
			_request_hub(gen, route)
		Route.Kind.TEST_SCENE:
			if route.scene_path.is_empty() or not ResourceLoader.exists(route.scene_path):
				_fail(gen, BokoError.make(&"scene_missing", "test scene not found", "", {"path": route.scene_path}))
				return
			_wait_started_msec = _services.clock.now_msec()
			_requested_scope = AssetLoaderPort.SCOPE_STAGE
			var id: int = _services.assets.request_async(route.scene_path, AssetLoaderPort.SCOPE_STAGE)
			_waiting[id] = route.scene_path
		Route.Kind.PUZZLE:
			if route.session == null or route.session.is_closed():
				_fail(gen, BokoError.make(&"session_missing", "puzzle route has no open stage session", "",
						{"stage_id": String(route.stage_id)}))
				return
			_wait_started_msec = _services.clock.now_msec()
			_requested_scope = AssetLoaderPort.SCOPE_STAGE
			var pid: int = _services.assets.request_async(PUZZLE_STAGE, AssetLoaderPort.SCOPE_STAGE)
			_waiting[pid] = PUZZLE_STAGE
		_:
			_fail(gen, BokoError.make(&"screen_unavailable", "this route has no screen yet (SCREEN_ROUTES)", "",
					{"route": Route.kind_name(route.kind)}))


## S3 HUB — 모듈 entry_scene(world:<id>)과 world_hub.tscn(core)을 함께 요청. 월드 미등록·entry_scene 경로 없음 = S6
func _request_hub(gen: int, route: Route) -> void:
	var w: RegisteredWorld = _services.worlds.get_world(route.world_id) if _services.worlds != null else null
	if w == null or w.world == null:
		_fail(gen, BokoError.make(&"world_unknown", "hub route for a world that is not registered", "",
				{"world_id": String(route.world_id)}))
		return
	var entry: String = _services.world_manager.get_entry_scene_path(route.world_id) if _services.world_manager != null else ""
	if entry.is_empty():
		_fail(gen, BokoError.make(&"entry_scene_missing", "world has no entry scene path", "", {"world_id": String(route.world_id)}))
		return
	_hub_entry = entry
	# 입구 관문(텍스트 관문 + 프로브)은 진입 씬 load()보다 **먼저**(P4-FS — R-α RA-06): 프로브는 자기 텍스트 관문을 지난 뒤에만 로드하고,
	# 걸리면 자원 관리자는 그 씬을 요청조차 하지 않는다(로드 때 도는 코드 — E-K1 — 가 런타임 입구에서도 막힌다). 마커 확인은 S5
	var gate: BokoError = check_hub_entry_before_load(entry, _services.module_probe)
	if gate != null:
		_fail(gen, gate)
		return
	_requested_scope = AssetLoaderPort.world_scope(route.world_id)
	_wait_started_msec = _services.clock.now_msec()
	var eid: int = _services.assets.request_async(entry, _requested_scope)
	_waiting[eid] = entry
	var hid: int = _services.assets.request_async(WORLD_HUB, AssetLoaderPort.SCOPE_CORE)
	_waiting[hid] = WORLD_HUB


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
			elif bool(route.args.get("choose_profile", false)) and _ui.has_screen(&"profile_select"):
				_ui.push(&"profile_select", {"at_start": true})   # (0.6.0 — ADR-0031) 친구가 둘 이상이면 켤 때 "누가 놀까?"
		Route.Kind.BOOT_ERROR:
			if _ui.replace(&"boot_error", {"error": route.error}) == null:
				_fail(gen, BokoError.make(&"screen_missing", "boot error screen missing"))
				return
		Route.Kind.WORLD_MAP:
			var backdrop: String = WORLD_MAP_3D if ResourceLoader.exists(WORLD_MAP_3D) else MENU_BACKDROP
			content = _instance(_services.assets.load_now(backdrop, AssetLoaderPort.SCOPE_CORE), {})
			if content == null:
				_fail(gen, BokoError.make(&"scene_load_failed", "world map backdrop could not be loaded", "", {"path": backdrop}))
				return
			if not _show_screen(WORLD_MAP_SCREEN, route.args):
				content.free()
				_fail(gen, BokoError.make(&"screen_missing", "world map screen could not be opened", "",
						{"screen": String(WORLD_MAP_SCREEN)}))
				return
		Route.Kind.STUDIO:
			if not _show_screen(STUDIO_SCREEN, route.args):
				_fail(gen, BokoError.make(&"screen_missing", "studio screen could not be opened", "", {"screen": String(STUDIO_SCREEN)}))
				return
		Route.Kind.HUB:
			if not _build_hub(gen, route):
				return
			_after_build(gen)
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
			_after_build(gen)
			return
	if content != null:
		_content_root.add_child(content)
		_current_content = content
	_after_build(gen)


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


## S5 HUB — 입구 검사(인스턴스 전) → world_hub + HookHost → setup(먼저) → ContentRoot → UI. 실패면 만든 것을 거두고 S6
func _build_hub(gen: int, route: Route) -> bool:
	var w: RegisteredWorld = _services.worlds.get_world(route.world_id) if _services.worlds != null else null
	var entry: PackedScene = _services.assets.get_loaded(_hub_entry) as PackedScene
	var hub_scene: PackedScene = _services.assets.get_loaded(WORLD_HUB) as PackedScene
	if w == null or w.world == null:
		_fail(gen, BokoError.make(&"world_unknown", "hub world is not registered", "", {"world_id": String(route.world_id)}))
		return false
	if entry == null or hub_scene == null:
		_fail(gen, BokoError.make(&"scene_load_failed", "hub scenes are not loaded", "",
				{"path": _hub_entry if entry == null else WORLD_HUB}))
		return false
	var problem: BokoError = check_hub_entry(w.world, _hub_entry, entry, null)   # 프로브는 S3 앞에서 이미 돌았다(RA-06) — 여기선 마커만
	if problem != null:
		_fail(gen, problem)
		return false
	var hub: Node = hub_scene.instantiate()
	if hub == null:
		_fail(gen, BokoError.make(&"scene_load_failed", "world hub could not be instantiated", "", {"path": WORLD_HUB}))
		return false
	var hook_host := HookHost.new()
	hook_host.name = HOOK_HOST_NAME
	hook_host.setup(_services, _hook_loader)
	var args: Dictionary = content_args(route)
	args["world_id"] = route.world_id
	args["anchor"] = route.anchor
	args["world"] = w.world
	args["hook_host"] = hook_host
	args["content_scene"] = entry
	if hub.has_method("setup"):
		hub.call("setup", _services, args)       # 트리에 붙이기 전(§4.3)
	if hook_host.get_parent() == null:
		hub.add_child(hook_host)                   # §7.2 WorldHub/HookHost — 허브 루트가 붙이지 않았으면 여기서(같은 수명)
	_content_root.add_child(hub)
	_current_content = hub
	if not _show_screen(HUB_HUD_SCREEN, {"world_id": route.world_id}):
		_leave_current(route)
		_fail(gen, BokoError.make(&"screen_missing", "explore HUD could not be opened", "", {"screen": String(HUB_HUD_SCREEN)}))
		return false
	return true


## 모듈 허브 입구 검사(MODULE_SYSTEM §11.2 ③ — 인스턴스 전, 싸다). 통과 = null. 실패 = BokoError(code = 원인, args.path·missing·…).
## probe(있으면 — 제품 = GodotModuleProbe, 본문 P4-K): ok == false → probe_failed · rule_issues → scene_rules(씬의 실행 가능한 데이터 — §3.6.2 ⑤ ·
## args.codes = 위반 코드 차례, 인스턴스된 하위 씬의 위반이 있으면 첫 그 위반의 args.instance_path·instance_of — P4-K CR-K8).
## 마커(DATA_MODEL §8.2.2): 로드된 PackedScene의 SceneState에서 hub.player_spawn(비면 "PlayerSpawn")·stage_board_anchor·npcs[].hub_anchor 이름이
## 있고(marker_missing) 하나뿐(marker_not_unique — E-5: 부모가 다르면 같은 이름 허용) — 인스턴스하지 않는다. 시험도 부른다(정적).
static func check_hub_entry(world: WorldDefinition, path: String, packed: PackedScene, probe: ModuleProbePort) -> BokoError:
	var gate: BokoError = check_hub_entry_before_load(path, probe)
	if gate != null:
		return gate
	var counts: Dictionary = {}
	var state: SceneState = packed.get_state() if packed != null else null
	if state != null:
		for i: int in range(state.get_node_count()):
			var n: String = String(state.get_node_name(i))
			counts[n] = int(counts.get(n, 0)) + 1
	var required: Array[String] = []
	required.append(world.hub_player_spawn if not world.hub_player_spawn.is_empty() else "PlayerSpawn")
	if not world.hub_stage_board_anchor.is_empty() and not required.has(world.hub_stage_board_anchor):
		required.append(world.hub_stage_board_anchor)
	for npc: NpcDefinition in world.npcs:
		if npc != null and not String(npc.hub_anchor).is_empty() and not required.has(String(npc.hub_anchor)):
			required.append(String(npc.hub_anchor))
	var missing: Array[String] = []
	var repeated: Array[String] = []
	for m: String in required:
		var c: int = int(counts.get(m, 0))
		if c == 0:
			missing.append(m)
		elif c > 1:
			repeated.append(m)
	if not missing.is_empty():
		return BokoError.make(&"marker_missing", "hub scene lacks markers", "", {"path": path, "missing": missing})
	if not repeated.is_empty():
		return BokoError.make(&"marker_not_unique", "hub scene repeats markers", "", {"path": path, "repeated": repeated})
	return null


## 허브 입구 관문 — **진입 씬을 자원 관리자가 로드하기 전**(S3 앞, P4-FS RA-06). probe(제품 = GodotModuleProbe)가 자기 로드 전 관문(모듈 안
## 숨김·`.remap` · 의존 닫힘 텍스트의 로드 위험 — MODULE_SYSTEM §3.6.2 ④)을 지난 뒤에만 로드해 SceneState 규칙(⑤)까지 본다. 통과 = null.
## ok == false → probe_failed(args.probe_code) · rule_issues → scene_rules(args.codes = 위반 코드 차례, 인스턴스된 하위 씬의 위반이 있으면 첫 그
## 위반의 args.instance_path·instance_of — P4-K CR-K8). probe == null(시험 셸 기본)이면 통과(마커는 S5에서 늘 본다)
static func check_hub_entry_before_load(path: String, probe: ModuleProbePort) -> BokoError:
	if probe == null:
		return null
	var insp: SceneInspection = probe.probe_scene(path)
	if insp == null or not insp.ok:
		var why: String = String(insp.error.code) if insp != null and insp.error != null else ""
		return BokoError.make(&"probe_failed", "module probe rejected the hub scene", "", {"path": path, "probe_code": why})
	if not insp.rule_issues.is_empty():
		var codes: Array[String] = []
		var args: Dictionary = {"path": path, "codes": codes}
		for i: ModuleIssue in insp.rule_issues:
			codes.append(String(i.code))
			# (P4-I1 — P4-K CR-K8) 인스턴스된 하위 씬 안의 위반이면 그 자리(프로브 details — MT-192 ①): 첫 그런 위반의 instance_path·instance_of를
			# 함께 옮긴다 → GameManager T18이 args를 그대로 REF_ENTRY_SCENE_FAILED details로
			var ip: String = String(i.details.get("instance_path", "")) if i.details != null else ""
			if not ip.is_empty() and not args.has("instance_path"):
				args["instance_path"] = ip
				args["instance_of"] = String(i.details.get("instance_of", ""))
		return BokoError.make(&"scene_rules", "hub scene breaks the scene rules", "", args)
	return null


## 주 화면 하나를 연다. 화면 표에 그 ID가 없으면(화면 소유자가 아직 등록하지 않음) clear() + WARN 한 번 → true(전환은 끝난다 — N-G03).
## 표에 있는데 열지 못하면 false(S6)
func _show_screen(screen_id: StringName, args: Dictionary) -> bool:
	if not _ui.has_screen(screen_id):
		_ui.clear()
		if not _unregistered_warned.has(screen_id):
			_unregistered_warned[screen_id] = true
			_services.logger.warn(&"scene", "screen is not registered yet - the route shows its 3D content only",
					{"screen": String(screen_id), "code": "screen_unregistered"})
		return true
	return _ui.replace(screen_id, args) != null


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


## S5 끝(BUG-0097 · BUG-0089 — 머리 주석 ②③): 덮개 연출이 있으면 미리 그리기를 붙이고 이 틀(새 장면 첫 그리기)을 지난 뒤까지 덮어 둔다
## (_step_cover_frames가 걷는다). 덮개 연출이 없으면 바로 S7
func _after_build(gen: int) -> void:
	if gen != _load_generation:
		return
	if not _animated():
		_finish(gen)
		return
	_built_frame = Engine.get_process_frames()
	_heavy_frame = _built_frame
	_warm_pending = true
	_holding = true


## (BUG-0089 ③) 새 콘텐츠 · 맨 위 화면의 make_warmup() 노드를 덮개 아래에서 한 번 그린다 — 그 재질의 셰이더 키를 ShaderKeeper에 남기고(앱 수명),
## 이 앱에서 이미 미리 그린 키뿐이면 그리지 않고 바로 해제. 계약을 어긴 노드는 경고하고 건너뛴다(머리 주석 ③ 계약). 붙인(이 틀에 그릴) 수
func _start_warmups() -> int:
	var sources: Array[Node] = [get_current_content()]
	if _ui != null:
		sources.append(_ui.get_screen(_ui.top_screen_id()))
	for src: Node in sources:
		if src == null or not is_instance_valid(src) or not src.has_method(WARMUP_METHOD):
			continue
		var w: Node = _take_warmup(src, src.call(WARMUP_METHOD))
		if w == null:
			continue
		var keys: PackedStringArray = ShaderKeeper.keys_under(w)
		var fresh: bool = false
		for k: String in keys:
			fresh = fresh or not _warmed_keys.has(k)
		var entry: Dictionary = _log_warmup(String(w.name), keys.size(), fresh, "")
		if not fresh:
			w.free()
			continue
		if _warmups.is_empty():
			_warm_drawn_mark = _frames_drawn()
		add_child(w)
		keep_shaders_from(w)
		_warmups.append(w)
		_warm_open.append({"entry": entry, "keys": keys})
	return _warmups.size()


## (BUG-0098 · BUG-0099 — 머리 주석 ④) 메뉴 화면 씬을 core 범위로 스레드 로딩 요청(앱에서 한 번). 결과는 기다리지 않는다 — 다 읽기 전에 그 화면을
## 열면 UIManager의 load가 같은 로딩을 이어받는다(예전과 같은 비용). 화면 표에 없거나 파일이 없는 id는 건너뛴다
func _warm_screens() -> void:
	if not _screens_warm.is_empty() or _services == null or _services.assets == null:
		return
	for id: StringName in WARM_SCREENS:
		var path: String = String(UIManager.SCREENS.get(id, ""))
		if path.is_empty() or not ResourceLoader.exists(path):
			continue
		_screens_warm.append(path)
		_services.assets.request_async(path, AssetLoaderPort.SCOPE_CORE)
	if _screens_warm.is_empty():
		_screens_warm.append("")                          # 읽을 것이 없어도 다시 묻지 않는다


## 시험 · 진단 — 미리 읽기를 요청한 메뉴 화면 씬 경로(머리 주석 ④ — 아직이면 빈 것)
func get_warmed_screens() -> PackedStringArray:
	var out := PackedStringArray()
	for p: String in _screens_warm:
		if not p.is_empty():
			out.append(p)
	return out


## (R-β 5) make_warmup이 준 값을 계약대로 넘겨받는다 — 새로 만든 · 부모 없는 노드면 그 노드(소유가 이 SceneManager로), null이면 null(미리 그리기 없음),
## 위반이면 경고(화면 스크립트 · 원인마다 한 번) + 기록 skipped + null — **해제하지 않는다**(그 노드는 아직 화면 것)
func _take_warmup(src: Node, got: Variant) -> Node:
	if typeof(got) == TYPE_NIL:
		return null
	var why: String = ""
	var w: Node = null
	if typeof(got) != TYPE_OBJECT:
		why = "not_a_node"
	elif not is_instance_valid(got):
		why = "freed"
	else:
		w = got as Node
		if w == null:
			why = "not_a_node"
		elif w.get_parent() != null:
			why = "has_parent"
		elif w.is_inside_tree():
			why = "in_tree"
		elif _warm_taken.has(w.get_instance_id()):
			why = "reused"
	if why.is_empty():
		_warm_taken.append(w.get_instance_id())
		if _warm_taken.size() > WARMUP_TAKEN_MAX:
			_warm_taken.pop_front()
		return w
	_log_warmup(String(w.name) if w != null else "", 0, false, why)
	var scr: Script = src.get_script() as Script
	var who: String = scr.resource_path if scr != null else String(src.name)
	if not _warm_warned.has(who + "|" + why) and _services != null and _services.logger != null:
		_warm_warned[who + "|" + why] = true
		_services.logger.warn(&"scene", "make_warmup broke its contract (a new node without a parent) - skipped, not freed",
				{"code": "warmup_contract", "reason": why, "screen": who})
	return null


func _log_warmup(node_name: String, key_count: int, attached: bool, skipped: String) -> Dictionary:
	var entry: Dictionary = {"name": node_name, "frame": Engine.get_process_frames(), "keys": key_count, "attached": attached, "drawn": false,
			"skipped": skipped}
	_warmup_log.append(entry)
	if _warmup_log.size() > WARMUP_LOG_MAX:
		_warmup_log.pop_front()
	return entry


## 미리 그리기 노드를 뗀다(그린 뒤 · 새 전환 · 실패) — 셰이더 재질은 ShaderKeeper가 쥐고 있다. (R-β 5) 붙인 뒤 엔진이 한 틀이라도 그렸으면 그 키를
## "데워짐"으로 적는다 — 안 그려졌으면(최소화 창) 적지 않아 다음 들어갈 때 다시 그린다
func _drop_warmups() -> void:
	if _warmups.is_empty():
		return
	var drawn: bool = _warmup_drawn()
	for w: Node in _warmups:
		if is_instance_valid(w):
			if w.get_parent() != null:
				w.get_parent().remove_child(w)
			w.queue_free()
	_warmups.clear()
	for o: Dictionary in _warm_open:
		(o["entry"] as Dictionary)["drawn"] = drawn
		if drawn:
			for k: String in (o["keys"] as PackedStringArray):
				_warmed_keys[k] = true
	_warm_open.clear()


## (R-β 5) 엔진이 그린 틀 수(시험 보조 frames_drawn_source가 있으면 그 값)
func _frames_drawn() -> int:
	if frames_drawn_source.is_valid():
		return int(frames_drawn_source.call())
	return Engine.get_frames_drawn()


## (R-β 5) 미리 그리기를 붙인 뒤 한 틀이 실제로 그려졌나. 그린 틀이 하나도 없는 실행(headless)은 그린 것으로 본다(머리 주석 ③)
func _warmup_drawn() -> bool:
	var now: int = _frames_drawn()
	return now > _warm_drawn_mark or now == 0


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
	_holding = false
	_warm_pending = false
	_drop_warmups()
	_waiting.clear()
	_route = null
	_release_requested(route)
	if _input != null:
		_input.set_locked(false, &"transition")
	_cover.call(&"uncover", 0.0)
	_services.logger.warn(&"scene", "transition failed", {"route": route.to_dict(), "code": String(error.code)})
	transition_failed.emit(route, gen, error)


## S6 정리: 이번 전환이 새로 쥔 범위를 놓는다 — 지금(마지막으로 끝난) 화면이 쓰는 범위면 남긴다(같은 월드 허브↔퍼즐 · 퍼즐·시험 씬의 stage)
func _release_requested(route: Route) -> void:
	if _requested_scope == &"" or _services == null or _services.assets == null:
		return
	var scope: StringName = _requested_scope
	_requested_scope = &""
	var cur: Route = _current_route
	if scope == AssetLoaderPort.SCOPE_STAGE:
		if cur == null or (cur.kind != Route.Kind.PUZZLE and cur.kind != Route.Kind.TEST_SCENE):
			_services.assets.release_scope(scope)
		return
	var cur_world: StringName = cur.world_id if cur != null and (cur.kind == Route.Kind.HUB or cur.kind == Route.Kind.PUZZLE) else &""
	if route != null and cur_world != route.world_id:
		_services.assets.release_scope(scope)


func _report_finished(route: Route, _generation: int) -> void:
	_services.game.on_route_finished(route)


func _report_failed(route: Route, _generation: int, error: BokoError) -> void:
	_services.game.on_route_failed(route, error)


## UIManager가 뒤로 규칙으로 처리할 것이 없을 때 — 콘텐츠(시험 씬 등)의 handle_back()으로
func _on_back_unhandled() -> void:
	var content: Node = get_current_content()
	if content != null and content.has_method("handle_back"):
		content.call("handle_back")


## (BUG-0100) 덮개에 이 전환의 모양 + 움직임 줄이기를 알린다(그림 = 덮개 — 움직임 줄이기면 페이드)
func _tell_cover_style(route: Route) -> void:
	if route != null and _cover != null and _cover.has_method(&"set_transition"):
		_cover.call(&"set_transition", route.transition, _reduce_motion())


## (BUG-0100) 설정 accessibility.reduce_motion(UX-R20). 설정 서비스가 없거나 아직 읽지 않았으면 false(기본값)
func _reduce_motion() -> bool:
	if _services == null or _services.settings == null or not _services.settings.is_loaded():
		return false
	return bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))


## (BUG-0100) 덮인 채(전환 중) 보기 설정이 바뀌면 덮개에 다시 알린다 — 걷기부터 새 모양. 전환 밖이면 다음 request()가 알린다
func _on_settings_changed(section: StringName) -> void:
	if section == &"accessibility" and _transitioning:
		_tell_cover_style(_route)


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
