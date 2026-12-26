extends Node
## Autoload `App` — 유일한 Autoload(D-029, ARCHITECTURE §4.1). `class_name`을 붙이지 않는다(Autoload 이름과 겹침).
## (1) CompositionRoot를 불러 AppServices를 만들고 쥔다 — presentation → composition 참조의 유일한 예외(R-2, layer_rules exceptions)
## (2) boot(main) — 부팅 순서(§6.1) + 단일 인스턴스 잠금 결과 처리(§5.8 LK-5·LK-6)
## (3) 디버그 빌드 씬 단독 실행(F6)용 dev_services()(§4.3-3 — 화면 루트가 DevSceneFallback으로 부른다, 잠금 하트비트·해제 포함)
## (4) 창 닫기 요청(NOTIFICATION_WM_CLOSE_REQUEST, auto_accept_quit = false) → game.request_quit()(T16 — flush 후 종료, SM-9)
## (5) (P6-I0) 셸 잇기: UIManager.sfx_requested → AudioManager.play_sfx(CR-CS-3) · 쉬어 가기 시계 BreakReminderClock.attach(CR-PC-3) ·
##   보호자 공간 진행 지우기 실행기 주입(CR-PC-1 안 A — R-19 예외 폴더 presentation/app/ 한 줄) · 창 포커스 → 플레이 시간 시계(CR-PR-4) ·
##   저장을 불러온 직후 업적 평가 한 번(CR-PR-3 — ProgressionService.evaluate_achievements_after_load) ·
##   끝낼 때 소리를 먼저 멈추고 ≥ 100 ms 뒤 종료(CR-SN-4 — 실제 출력이 있을 때만, App._quit) · T16 앞 플레이 시간 flush.
## 하지 않는 일: _ready()에서 I/O를 하지 않는다(테스트 실행 때 Autoload가 떠도 아무 파일도 건드리지 않게). 게임 규칙·화면 로직 없음.
## 부팅 순서(§6.1): 조립(잠금이 맨 앞) → 셸 노드 setup → [held면 LK-5: Core 카탈로그만 읽고 OS 로케일 → report_boot_failure(already_running) → 끝]
##   → Core 카탈로그 → 설정 load_or_default → apply_all → (boot_errors·카탈로그 실패 → report_boot_failure) → 모듈 discover_all
##   → 저장 load_or_create(안내 키 보관 — D44-1) → (progression.reconcile = P4) → game.start().
## 불러오기 안내(D44-1): SaveLoadResult.notice_key를 보관했다가 **메인 메뉴가 처음 열린 뒤 한 번** notice 대화 상자로 보여 준다.
## 디버그 빌드 개발 인수(App 몫 — 조립 인수는 CompositionRoot): `--auto-quit=<초>`(그 시간 뒤 T16 — 다중 인스턴스 하네스 IT-SL-11·12),
##   `--ui-tour --out=<절대 폴더>`(P1 화면 순회 스크린샷 → 끝나면 T16 — W2 ui_tour의 P1 최소판, N-E15),
##   `--save-probe`(수정 라운드 B-10 — 정상 부팅 직후와 `--auto-quit`의 T16 직전에 진행 저장 save_now를 한 번씩 부르고 결과를 INFO
##   `dev save probe {"code":"dev_save_probe","result":<Error>,"tag":"boot|quit"}`로 남긴다: P1에는 진행을 바꾸는 공개 경로가 없어
##   하네스가 "잠금 회수 뒤에도 실제로 저장된다"를 볼 길이 이것뿐. presentation/app — R-19 예외 안),
##   `--dev-solve[=quit]`(P4-G — 개발용 월드 런처·kill 하네스 IT-SL-10: 퍼즐 화면이 열리면 그 스테이지의 기준 해답(성공·별 3 첫 것)을 편집 연산으로
##   넣고 화면의 실행 단추를 누른다(제품 길 그대로). `=quit`이면 그 실행이 끝난 뒤(결과 연출까지) T16. 표식 INFO `dev solve` {code dev_solve,
##   stage_id, solution_id | ended_by}). 릴리스 = 무시 + WARN.
##   `--dev-edit`(P6-I0 CR-T-1 — kill 하네스 draft 지점): `--dev-solve`와 같은 길로 기준 해답 블록을 편집 연산으로 넣되 **실행하지 않는다**(초안이
##   더러워져 퍼즐 화면 디바운스 저장을 탄다). 표식 INFO `dev edit` {code dev_edit, stage_id, solution_id, blocks}. `--dev-solve`와 함께 주면 `--dev-solve`가 이긴다.

## D-017 최소 창 크기 — project.godot에 최소 크기 설정이 없어(Godot 4.7.2 ProjectSettings 확인) 여기서 적용한다(PHASE1_NOTES N-07).
const MIN_WINDOW_SIZE := Vector2i(1280, 720)
const UI_TOUR_SCRIPT: String = "res://presentation/app/debug/ui_tour.gd"
const DEV_LOCK_REFRESH_MSEC: int = 5000
## (P6-I0 CR-SN-4) 소리를 멈춘 뒤 종료까지 기다리는 시간 — 멈춘 지 ~50 ms 안에 끝나면 엔진이 재생 객체를 풀지 못한다(N-SN-16 실측: 50·100 ms 뒤 종료 = 0/3)
const QUIT_SOUND_SETTLE_SEC: float = 0.15

## F6 단독 실행 저장 위치(§4.3-3 user://dev/). 시험은 user://test/… 로 바꿔 부른다(DT-5).
var dev_save_root: String = "user://dev/"

var _services: AppServices = null
var _main: Node = null
var _dev_services: AppServices = null
var _dev_lock_active: bool = false
var _dev_next_refresh_msec: int = 0
var _pending_notice: String = ""
var _boot_outcome: StringName = &""
var _save_probe: bool = false
var _overlay: PerfOverlay = null
var _updates_started: bool = false     # (0.6.0 — ADR-0033) 새 버전 확인은 켠 뒤 한 번
var _dev_solve: String = ""            # "" 끔 | "run" | "quit"(--dev-solve[=quit]) | "edit"(--dev-edit — 넣기만, 실행 없음)
var _dev_solve_session: StageSession = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)   # F6 단독 실행(dev_services)의 잠금 하트비트만 — 평소 하트비트는 Main
	var window: Window = get_window()
	if window != null:
		window.min_size = MIN_WINDOW_SIZE


## F6 단독 실행의 잠금 하트비트(Main이 없으므로 여기서 — LK-2·LK-3: 5 s마다, 실패면 멈춤)
func _process(_delta: float) -> void:
	if _dev_services == null or not _dev_lock_active:
		set_process(false)
		return
	if _dev_services.clock.now_msec() >= _dev_next_refresh_msec:
		_dev_next_refresh_msec = _dev_services.clock.now_msec() + DEV_LOCK_REFRESH_MSEC
		if not _dev_services.platform.refresh_instance_lock():
			_dev_lock_active = false
			_dev_services.logger.warn(&"boot", "dev scene lock was lost — heartbeat stopped", {"code": "lock_lost"})


## 부팅 1회. services를 주면(테스트 — TestServices) 조립을 건너뛴다. 이미 부팅했으면 아무것도 하지 않는다(WARN).
## 셸 프로필(디버그 성능 오버레이·디버그 키 반응을 붙일지 — PB-T09·E-6): 제품 경로(services 없음) = 이 실행 파일의 빌드 프로필(_make_config),
## services를 주면 profile 인수(기본 test). profile 인수는 시험이 release·debug·bench 프로필의 셸 조립을 볼 때만 준다(제품 경로는 무시).
func boot(main: Node, services: AppServices = null, profile: StringName = &"") -> void:
	if _services != null:
		_services.logger.warn(&"boot", "App.boot called twice — ignored", {})
		return
	if services == null:
		var finish: Callable = CompositionRoot.start_update_finish()
		if finish.is_valid():
			_finish_update(main, finish)
			return
	var s: AppServices = services
	var shell_profile: StringName = profile if profile != &"" else &"test"   # 테스트 조립(TestServices — 기본 profile test)
	if s == null:
		var cfg: AppConfig = _make_config()
		shell_profile = cfg.profile
		s = CompositionRoot.build(cfg, _quit)
	_services = s
	_main = main
	_boot_outcome = &""
	_pending_notice = ""
	_updates_started = false
	get_tree().auto_accept_quit = false   # 창 닫기는 T16으로(§4.1 (4))
	_attach_shell(main, s)
	_attach_debug_overlay(main, shell_profile)
	s.game.state_changed.connect(_on_state_changed)
	var ui: UIManager = main.call(&"ui")
	ui.replace(&"boot", {})
	# --- 단일 인스턴스 잠금(LK-5·LK-6)
	var status: StringName = s.instance_lock.status if s.instance_lock != null else &"unavailable"
	if status == &"held":
		_boot_held(s)
		return
	if status == &"acquired_stale":
		s.logger.warn(&"boot", "stale single-instance lock reclaimed", {"code": "lock_stale"})
	elif status == &"unavailable":
		var why: String = String(s.instance_lock.error.code) if s.instance_lock != null and s.instance_lock.error != null else ""
		s.logger.warn(&"boot", "single-instance lock unavailable — continuing without a lock (LK-6)",
				{"code": "lock_unavailable", "reason": why})
	# --- Core 카탈로그 → 설정
	var catalogs: Result = s.localization.load_core_catalogs()
	s.settings.load_or_default()
	s.settings.apply_all()
	if main.has_method(&"apply_view_quality"):
		main.call(&"apply_view_quality")
	ui.recompute_scale()
	if not catalogs.ok:
		_boot_failed(s, catalogs.error)
		return
	if not s.boot_errors.is_empty():
		_boot_failed(s, s.boot_errors[0])
		return
	# --- 모듈 → 저장 → 시작
	s.modules.discover_all()
	if s.profiles != null:
		s.profiles.choose_at_boot()                    # (0.6.0 — ADR-0031) 마지막으로 논 친구의 자리 — 저장을 읽기 전에
	var loaded: SaveLoadResult = s.save.load_or_create()
	_pending_notice = loaded.notice_key
	if s.progression != null:
		s.progression.evaluate_achievements_after_load()   # (P6-I0 CR-PR-3) 옛 저장이 이미 채운 업적 = 지금 한 번(저장 · 알림 — 메인 메뉴 전)
	_boot_outcome = &"started"
	s.logger.info(&"boot", "boot finished — starting", {"save": String(loaded.status), "notice": _pending_notice != ""})
	s.game.start()
	_start_dev_tools(s)


func get_services() -> AppServices:
	return _services


## &"" = 부팅 전, &"started" = 정상, &"held" = 두 번째 실행(LK-5), &"failed" = BOOT_ERROR
func get_boot_outcome() -> StringName:
	return _boot_outcome


## 디버그 빌드 씬 단독 실행(F6)용 — profile dev_scene, 저장 user://dev/(§4.3-3). 릴리스 빌드 = null(호출자가 메인 메뉴로 돌아간다).
## 화면 루트의 _ready()가 setup 없이 떴을 때 DevSceneFallback.ensure()가 부른다(수정 라운드 B-04). 잠금을 잡았으면 여기서 하트비트를
## 돌리고(5 s), 창 닫기(NOTIFICATION_WM_CLOSE_REQUEST)·dispose_dev_services()에서 푼다 — 다음 F6 실행이 held로 거부되지 않게.
func dev_services() -> AppServices:
	if not OS.is_debug_build():
		return null
	if _dev_services == null:
		var cfg := AppConfig.new()
		cfg.profile = &"dev_scene"
		cfg.save_root = dev_save_root
		cfg.dev_save = true
		_dev_services = CompositionRoot.build(cfg, _quit)
		var status: StringName = _dev_services.instance_lock.status if _dev_services.instance_lock != null else &"unavailable"
		_dev_services.localization.load_core_catalogs()
		if status != &"held":
			_dev_services.settings.load_or_default()
			_dev_services.settings.apply_all()
			_dev_services.save.load_or_create()
		else:
			_dev_services.localization.set_locale(_dev_services.localization.resolve_initial_locale(""))
			_dev_services.logger.warn(&"boot", "dev scene: another BoKo holds the dev lock — settings and saves are not read or written",
					{"code": "already_running"})
		_dev_lock_active = status == &"acquired" or status == &"acquired_stale"
		_dev_next_refresh_msec = _dev_services.clock.now_msec() + DEV_LOCK_REFRESH_MSEC
		set_process(_dev_lock_active)
	return _dev_services


## F6 서비스 해제: 잠금 해제(쥐었을 때만) → dispose. 창 닫기와 시험이 부른다. 두 번 불러도 안전.
func dispose_dev_services() -> void:
	if _dev_services == null:
		return
	var s: AppServices = _dev_services
	_dev_services = null
	var status: StringName = s.instance_lock.status if s.instance_lock != null else &"unavailable"
	if status == &"acquired" or status == &"acquired_stale":
		s.platform.release_instance_lock()
	_dev_lock_active = false
	set_process(false)
	s.dispose()


## 테스트 조립 해제(제품 경로는 부르지 않는다 — 앱 종료가 객체를 버린다): 셸 구독 끊기 → 트리 일시정지 해제 → services.dispose().
func shutdown() -> void:
	if _services == null:
		return
	var s: AppServices = _services
	if s.game.state_changed.is_connected(_on_state_changed):
		s.game.state_changed.disconnect(_on_state_changed)
	if s.game.state_changed.is_connected(_on_dev_solve_state):
		s.game.state_changed.disconnect(_on_dev_solve_state)
	_dev_solve = ""
	_dev_solve_session = null
	ParentCornerScreen.default_reset_executor = Callable()   # 이 셸이 넣은 실행기(_attach_shell)를 거둔다 — 다음 조립·시험에 남지 않게
	if _main != null and is_instance_valid(_main) and _main.has_method(&"detach"):
		_main.call(&"detach")
	if get_tree() != null:
		get_tree().auto_accept_quit = true
	s.dispose()
	_services = null
	_main = null
	_overlay = null
	_pending_notice = ""
	_boot_outcome = &""


## (P6-I0 — CD-P6-01) 끝낼 때(트리에서 나감 — get_tree().quit 어느 길이든) 정적 값에 넣은 실행기 람다를 거둔다. 남기면 엔진이 스크립트를 내리는
## 차례에 람다가 가리키는 함수가 먼저 사라져 프로세스가 abort(종료 코드 134 · "recursive_mutex lock failed")로 끝난다(shutdown을 거치지 않는 길 — 도구 셸)
func _exit_tree() -> void:
	ParentCornerScreen.default_reset_executor = Callable()


func _notification(what: int) -> void:
	if (what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_IN) and _services != null \
			and _services.play_clock != null:
		_services.play_clock.on_focus_changed(what == NOTIFICATION_APPLICATION_FOCUS_IN)   # (P6-I0 CR-PR-4) 창 떠남 = 플레이 시간 멈춤
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _services != null:
		_services.logger.info(&"boot", "window close requested — quitting through T16", {})
		_quit_through_t16()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST and _dev_services != null:
		dispose_dev_services()   # F6 단독 실행: 잠금을 풀고 끝낸다(auto_accept_quit 기본값 — 부팅하지 않았다)


# ------------------------------------------------------------------------------------------------
## 제품 조립 설정. 프로필 = 이 실행 파일의 빌드(CompositionRoot.build_profile — 기능 태그 bench = 벤치 빌드(P2-C N-C04 → P2-D),
## 디버그 빌드 = debug, 그 밖 = release). 벤치 빌드의 HANDOFF(--bench 없이 연 보통 게임)도 profile bench로 조립된다.
func _make_config() -> AppConfig:
	var cfg := AppConfig.new()
	cfg.profile = CompositionRoot.build_profile()
	return cfg


func _attach_shell(main: Node, s: AppServices) -> void:
	var input: InputManager = main.call(&"input_manager")
	var ui: UIManager = main.call(&"ui")
	var overlay: CanvasLayer = main.call(&"overlay_root")
	input.setup(s)
	ui.setup(s, input, overlay)
	var scenes: SceneManager = main.call(&"scene_manager")
	scenes.setup(s, main.call(&"content_root"), ui, overlay, input)
	var audio: AudioManager = main.call(&"audio_manager")
	audio.setup(s)
	if not ui.audio_preview_requested.is_connected(audio.preview_volume):
		ui.audio_preview_requested.connect(audio.preview_volume)   # 설정 화면 음량 미리 듣기(B-03)
	if not ui.sfx_requested.is_connected(audio.play_sfx):
		ui.sfx_requested.connect(audio.play_sfx)   # (P6-I0 CR-CS-3) AudioManager를 모르는 화면(월드맵 새 섬 · 보코 상태 코인·입기)의 효과음
	var rest: BreakReminderClock = BreakReminderClock.attach(ui, s)
	if s.profiles != null and rest != null:
		s.profiles.switched.connect(rest.on_profile_switched)   # (0.6.0 — ADR-0031) 다른 아이가 앉으면 쉬어 가기 시간을 처음부터
	# ↑ (P6-I0 CR-PC-3) 쉬어 가기 시계(UI_UX_SPEC §2.1 break_reminder — 세는 때 = PlayTimeClock.counts)
	# (P6-I0 CR-PC-1 안 A · Q-PC-1) 보호자 공간 진행 지우기 실행기 — R-19가 진행 지우기를 presentation/app/(이 폴더)에만 허용한다.
	# 화면은 실행기가 있을 때만 위험 구역을 보이고, 메인 메뉴 위 · 쓰기 가능한 저장일 때만 꾹 단추를 켠다(N-PC-06)
	ParentCornerScreen.default_reset_executor = func(sv: AppServices) -> Result: return sv.save.reset_progress()
	if s.profiles != null:
		s.profiles.switched.connect(_on_friend_switched)
		scenes.transition_finished.connect(_on_transition_finished)
	if s.updates != null:
		s.updates.restart_requested.connect(_quit_through_t16)   # (0.6.0 — ADR-0033) 저장하고 끈다 — 새 게임이 기다리고 있다
	scenes.set_audio(audio)   # 허브(시험 씬) args["audio"] — 탐험 효과음(P2-D, Q-B1과 같은 길)
	scenes.set_hook_loader(CompositionRoot.make_hook_loader())   # 허브마다 HookHost(P4-G — 조립 루트가 만든 로더, R-2 예외 = 이 파일)
	main.call(&"attach", s)


## 성능 오버레이(PERFORMANCE_PLAN T-10 — PB-T09): 디버그·벤치 프로필만 DebugRoot 자식으로(릴리스·test = 만들지 않음). F3로 켜고 끈다.
## F3 처리는 한 곳 = 셸 InputManager(N-C05): InputManager가 `_unhandled_input`에서 debug_overlay를 먼저 받아 처리됨으로 표시하므로(트리
## 순서상 오버레이보다 먼저 — 실측: 오버레이가 직접 읽으면 F3가 닿지 않았다) 오버레이는 키를 읽지 않고(handle_toggle_input = false)
## InputManager.action_triggered(&"debug_overlay")에 toggle()을 잇는다(P2-D N-D15).
## 디버그 키 반응(InputManager.debug_reactions)은 **오버레이가 붙은 프로필에서만** 켠다 — release·test는 언제나 끈다(Queen E-6: InputManager
## 기본값 OS.is_debug_build()에 맡기지 않는다 — 시험 실행·디버그 템플릿에서도 프로필이 정한다).
func _attach_debug_overlay(main: Node, profile: StringName) -> void:
	var input: InputManager = main.call(&"input_manager")
	var overlay: PerfOverlay = PerfOverlay.create_if_allowed(profile)
	input.debug_reactions = overlay != null   # 벤치 빌드(릴리스 템플릿 — OS.is_debug_build() false)에서도 F3 반응(ADR-0026 정정 줄: 디버그·벤치 빌드)
	if overlay == null:
		return
	overlay.handle_toggle_input = false
	var debug_root: CanvasLayer = main.call(&"debug_root")
	debug_root.add_child(overlay)
	_overlay = overlay
	if not input.action_triggered.is_connected(_on_shell_action):
		input.action_triggered.connect(_on_shell_action)
	var scenes: SceneManager = main.call(&"scene_manager")
	scenes.set_perf_sampler(overlay.sampler())   # 허브 플레이어 물리 시간 → 오버레이 "스크립트(플레이어)" 행


func _on_shell_action(action: StringName) -> void:
	if action == &"debug_overlay" and _overlay != null and is_instance_valid(_overlay):
		_overlay.toggle()


## 붙인 성능 오버레이(디버그·벤치 프로필 — 없으면 null). 시험·진단용
func get_debug_overlay() -> PerfOverlay:
	return _overlay if _overlay != null and is_instance_valid(_overlay) else null


## LK-5: 저장·설정 파일을 읽지도 쓰지도 않는다. Core 카탈로그만 읽고 로케일 = OS 언어 → BOOT_ERROR "보코가 이미 켜져 있어!"
func _boot_held(s: AppServices) -> void:
	_boot_outcome = &"held"
	s.localization.load_core_catalogs()
	s.localization.set_locale(s.localization.resolve_initial_locale(""))
	s.logger.info(&"boot", "another BoKo is already running — showing the already-running screen",
			{"code": "already_running", "holder_started_unix": s.instance_lock.holder_started_unix})
	s.game.report_boot_failure(BokoError.make(&"already_running", "another instance holds the single-instance lock",
			"core.ui.notice.already_running"))
	_start_dev_tools(s)


func _boot_failed(s: AppServices, error: BokoError) -> void:
	_boot_outcome = &"failed"
	s.game.report_boot_failure(error)
	_start_dev_tools(s)


## D44-1: 메인 메뉴가 처음 열린 뒤 불러오기 안내를 한 번
func _on_state_changed(_previous: GameState.Flow, current: GameState.Flow) -> void:
	if current == GameState.Flow.MAIN_MENU and _main != null:
		_start_updates()
	if current == GameState.Flow.MAIN_MENU:
		_show_load_notice()


## (0.6.0) 다른 친구의 저장을 읽은 결과도 알린다(되살림 · 새로 시작 · 저장 못 함). 메인 메뉴 → 메인 메뉴라 state_changed가 없다 — 새 메뉴가 열린 뒤에
func _on_friend_switched(_profile: StringName) -> void:
	var loaded: SaveLoadResult = _services.save.get_load_result() if _services != null else null
	_pending_notice = loaded.notice_key if loaded != null else ""


func _on_transition_finished(route: Route, _generation: int) -> void:
	if route != null and route.kind == Route.Kind.MAIN_MENU:
		_show_load_notice()


func _show_load_notice() -> void:
	if _pending_notice.is_empty() or _main == null:
		return
	var key: String = _pending_notice
	_pending_notice = ""
	var ui: UIManager = _main.call(&"ui")
	ui.open_modal(&"notice", {"key": key})


## (0.6.0 — ADR-0033) 메인 메뉴가 처음 열린 뒤 한 번: 지난 바꾸기의 뒤를 치우고 결과를 알린 다음, 새 버전을 확인한다(켜져 있으면 — 뒤에서, 기다리지 않는다)
func _start_updates() -> void:
	if _updates_started or _services == null or _services.updates == null:
		return
	_updates_started = true
	var last: StringName = _services.updates.on_started()
	if last != &"":
		(_main.call(&"ui") as UIManager).show_toast("core.ui.toast.updated" if last == &"updated" else "core.ui.toast.update_failed")


## (0.6.0 — ADR-0033) 바꾸기 일만 하는 실행: 게임을 조립하지 않는다(저장 · 설정 · 잠금 0). 그림 하나를 보이고, 끝나면 새 게임이 켜진 뒤 꺼진다.
## 글이 없는 까닭: 언어를 알려면 설정을 읽어야 한다. 몇 초면 끝난다
func _finish_update(main: Node, step: Callable) -> void:
	get_tree().auto_accept_quit = false                 # 바꾸는 도중에 창을 닫아도 끝까지 한다
	var layer := CanvasLayer.new()
	layer.name = "Updating"
	main.add_child(layer)
	layer.add_child(UiBuild.sky())
	var face := TextureRect.new()
	face.texture = load("res://assets/ui/brand/boko_wave.png") as Texture2D
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	UiBuild.full_rect(face)
	layer.add_child(face)
	while not bool(step.call()):
		await get_tree().process_frame
	get_tree().quit()


## 디버그 빌드 개발 인수(머리 주석). 릴리스 = 무시 + WARN.
func _start_dev_tools(s: AppServices) -> void:
	var args: PackedStringArray = s.platform.get_user_args()
	var auto_quit: float = -1.0
	var tour_out: String = ""
	var tour: bool = false
	var probe: bool = false
	var solve: String = ""
	for a: String in args:
		if a.begins_with("--auto-quit="):
			auto_quit = float(a.substr(len("--auto-quit=")))
		elif a == "--ui-tour":
			tour = true
		elif a.begins_with("--out="):
			tour_out = a.substr(len("--out="))
		elif a == "--save-probe":
			probe = true
		elif a == "--dev-solve":
			solve = "run"
		elif a == "--dev-solve=quit":
			solve = "quit"
		elif a == "--dev-edit" and solve.is_empty():
			solve = "edit"
	if auto_quit < 0.0 and not tour and not probe and solve.is_empty():
		return
	if not s.platform.is_debug_build():
		s.logger.warn(&"boot", "developer arguments are ignored in release builds", {"code": "dev_args_ignored"})
		return
	_save_probe = probe and _boot_outcome == &"started"
	if _save_probe:
		_run_save_probe(s, "boot")
	if not solve.is_empty() and _boot_outcome == &"started":
		_dev_solve = solve
		if not s.game.state_changed.is_connected(_on_dev_solve_state):
			s.game.state_changed.connect(_on_dev_solve_state)
		if s.game.get_state() == GameState.Flow.PUZZLE:
			_dev_solve_now.call_deferred()
	if tour:
		var tour_script: GDScript = load(UI_TOUR_SCRIPT) as GDScript
		var node: Node = tour_script.new() as Node
		node.call(&"configure", s, _main, tour_out)
		var debug_root: CanvasLayer = _main.call(&"debug_root")
		debug_root.add_child(node)
	elif auto_quit >= 0.0:
		var t: SceneTreeTimer = get_tree().create_timer(auto_quit, true)
		t.timeout.connect(_on_auto_quit)


func _on_auto_quit() -> void:
	if _services != null:
		if _save_probe:
			_run_save_probe(_services, "quit")
		_services.logger.info(&"boot", "auto-quit (developer argument) — quitting through T16", {})
		_quit_through_t16()


func _on_dev_solve_state(_previous: GameState.Flow, current: GameState.Flow) -> void:
	if current == GameState.Flow.PUZZLE and _dev_solve_session == null and not _dev_solve.is_empty():
		_dev_solve_now.call_deferred()


## `--dev-solve`(디버그 — 머리 주석): 열린 세션의 기준 해답(expect.success ∧ stars 3 — 없으면 성공하는 첫 것)을 편집 연산으로 넣고 실행 단추를 누른다
func _dev_solve_now() -> void:
	if _services == null or _main == null or _dev_solve_session != null:
		return
	var session: StageSession = _services.stage_manager.get_session()
	var screen: CodingEditorScreen = (_main.call(&"ui") as UIManager).get_top_screen() as CodingEditorScreen
	if session == null or session.stage == null or screen == null:
		_services.logger.warn(&"boot", "dev solve: no open puzzle screen", {"code": "dev_solve"})
		return
	var chosen: Dictionary = {}
	for sol: Dictionary in session.stage.reference_solutions():
		var expect: Dictionary = sol.get("expect", {}) as Dictionary
		if not bool(expect.get("success", false)):
			continue
		if chosen.is_empty() or int(expect.get("stars", 0)) == 3 and int((chosen.get("expect", {}) as Dictionary).get("stars", 0)) != 3:
			chosen = sol
	if chosen.is_empty():
		_services.logger.warn(&"boot", "dev solve: stage has no successful reference solution",
				{"code": "dev_solve", "stage_id": String(session.stage.stage_id)})
		return
	var parsed: Result = ProgramModel.from_dict(chosen.get("program", {}) as Dictionary)
	if not parsed.ok:
		_services.logger.warn(&"boot", "dev solve: reference program does not parse", {"code": "dev_solve"})
		return
	_dev_solve_session = session
	var pm: ProgramModel = session.get_program()
	for old: ProgramNode in pm.get_main():
		pm.apply(EditOp.remove_node(old.node_id))
	var i: int = 0
	for n: ProgramNode in (parsed.value as ProgramModel).get_main():
		var at := SlotAddress.new()
		at.parent_id = ""
		at.slot = &"main"
		at.index = i
		pm.apply(EditOp.insert_node(n.to_dict(), at))
		i += 1
	if _dev_solve == "edit":
		# (P6-I0 CR-T-1) 넣기만 — 실행하지 않는다. 편집 연산이 세션 초안을 더럽혀 퍼즐 화면의 디바운스 저장을 탄다(kill 하네스 draft 지점)
		_services.logger.info(&"boot", "dev edit", {"code": "dev_edit", "stage_id": String(session.stage.stage_id),
				"solution_id": String(chosen.get("solution_id", "")), "blocks": i})
		return
	session.run_finished.connect(_on_dev_solve_finished)
	_services.logger.info(&"boot", "dev solve", {"code": "dev_solve", "stage_id": String(session.stage.stage_id),
			"solution_id": String(chosen.get("solution_id", ""))})
	screen.control_bar.run_button.pressed.emit()   # 아이가 누르는 실행 단추와 같은 길(화면 → prepare → 컨트롤러)


func _on_dev_solve_finished(report: RunReport) -> void:
	if _services == null:
		return
	_services.logger.info(&"boot", "dev solve finished", {"code": "dev_solve", "ended_by": String(report.ended_by) if report != null else ""})
	if _dev_solve == "quit":
		_quit_through_t16.call_deferred()


## `--save-probe`(디버그): 진행 저장을 지금 한 번 — 결과 코드를 INFO 표식으로(하네스 B-10이 읽는다)
func _run_save_probe(s: AppServices, tag: String) -> void:
	var err: Error = s.save.save_now(StringName("dev_probe_" + tag))
	s.logger.info(&"boot", "dev save probe", {"code": "dev_save_probe", "tag": tag, "result": err,
			"conflict": s.save.has_conflict()})


## T16 앞에 열린 화면이 기다리던 저장(설정 화면 500 ms 디바운스 등)을 먼저 끝낸다 — request_quit은 잠금을 풀고 끝내므로
## 그 뒤에는 쓰지 않는다(B-03 ③).
func _quit_through_t16() -> void:
	if _main != null and is_instance_valid(_main):
		var ui: UIManager = _main.call(&"ui")
		if ui != null:
			ui.flush_pending()
	if _services.play_clock != null:
		_services.play_clock.flush()   # (P6-I0 CR-PR-4) 쌓인 플레이 시간을 T16의 save.flush 앞에
	if _services.updates != null:
		_services.updates.close()      # (0.6.0) 받던 것은 버린다
	if _services.studio != null:
		_services.studio.flush()       # (0.4.0) 스튜디오 자동 저장
	_services.game.request_quit()


## GodotPlatformAdapter quit_handler(N-B06) — infrastructure는 트리에 닿지 않으므로 App이 넘긴다.
## (P6-I0 CR-SN-4) 실제 소리 출력이 있으면 소리를 먼저 모두 멈추고 QUIT_SOUND_SETTLE_SEC 뒤 끝낸다(출력 없음 = Dummy 드라이버 · 셸 없음 = 바로)
func _quit(code: int) -> void:
	stop_sound_then(func() -> void: get_tree().quit(code))


## 끝내기 앞 소리 정리(CR-SN-4): AudioManager가 실제로 소리를 낼 수 있으면 stop_all_sound → QUIT_SOUND_SETTLE_SEC(실시간 — 일시정지·시간 배율 무시) 뒤 done.
## 출력이 없거나 셸이 없으면 done을 바로 부른다. 공개 = 시험이 done 대신 기록 Callable을 넣어 차례를 본다(프로세스를 끝내지 않고)
func stop_sound_then(done: Callable) -> void:
	var audio: AudioManager = null
	if _main != null and is_instance_valid(_main):
		audio = _main.call(&"audio_manager") as AudioManager
	if audio == null or not audio.is_output_enabled():
		done.call()
		return
	audio.stop_all_sound()
	var t: SceneTreeTimer = get_tree().create_timer(QUIT_SOUND_SETTLE_SEC, true, false, true)
	t.timeout.connect(done)
