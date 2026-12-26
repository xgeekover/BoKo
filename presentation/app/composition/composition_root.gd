class_name CompositionRoot
extends RefCounted
## 유일한 조립 지점(ARCHITECTURE §4.2 — 구체 클래스를 new() 하는 곳은 여기 하나). App(Autoload)만 부른다(계층 검사 R-2 예외 1건).
## 조립 순서(§4.2, 의존 순): clock, platform → **acquire_instance_lock(save_root)**(어떤 user:// 쓰기보다 먼저, LK-1) → logger
##   (held면 FileLogSink를 만들지 않는다 — LK-5) → save_storage, translation, core_data, assets, module_sources, module_probe → events
##   → blocks, mechanics → localization, settings, save → worlds, modules → progression, missions, world_manager, stage_manager → game.
## 생성자 주입만 쓴다(필드 대입은 여기서만). 넘겨받은 것(PHASE1_NOTES_D Q-D4): ① validation.is_debug_build = platform.is_debug_build()
##   ② module_filter·include_filter_dependencies ← AppConfig ③ FileModuleReportSink(save_root + logs/module_report.json), held면 null
##   ④ ModuleService.report_updated → EventManager.module_report_ready 중계 ⑤ ResourceManager instrument = profile ∈ {debug, test, bench}
##   ⑥ module_probe = GodotModuleProbe(rules, logger)(P4-G 단계 3 — P1은 null, N-D24) ⑦ 허브 훅 로더 = make_hook_loader()(App → SceneManager — P4-G)
##   ⑦′ ModuleValidator core_catalogs = CoreCatalogReader.read(...)["index"](D-082 — P4-M CR-M1)
##   ⑧ StageManager.allow_locked = dev_unlock_all ∧ 디버그 빌드(P4-G). NOTES_B: GodotPlatformAdapter quit_handler 주입(N-B06).
## Core 데이터(§6.1 build 안 읽기): 지금 있는 파일만 읽는다 — core/data/assets/asset_keys.json(P2 산출물 — CoreDataLoader → AssetKeyTable →
##   ResourceManager·ModuleValidator·RigFactory). **P2부터 없거나 깨졌으면 boot_errors**(Core 버그 — P1-E N-E05 제안, P2-D N-D02).
##   P3(척추): core/data/blocks/blocks.json → BlockRegistry.register_catalog → freeze(없음·깨짐·등록 실패 = boot_errors — 자산 키 표와 같은 규칙).
##   P3(P3-B): core/data/mechanics/mechanics.json → MechanicRegistry.register_catalog → freeze(같은 규칙).
##   P4 단계 1(P4-S): progression/rewards.json → RewardTable · progression/xp_levels.json → XpTable(ProgressionService 생성자 — D-075 CR-S1) ·
##   presentation/presets.json → AppServices.presets(PresentationPresets) · modules/module_script_rules.json → AppServices.script_rules
##   (ModuleScriptRules — ModuleValidator에도). 같은 규칙: 없음·읽기 실패·해석 실패 = boot_errors(빈 값 객체를 넣는다).
##   learning/categories.json은 아직 읽는 곳이 없다(모듈 검증 G7 — P4-M).
##   P6(P6-PR): progression/cosmetics.json·achievements.json → CoreProgressionCatalog → ProgressionService.set_core_catalog(같은 규칙 —
##   없음·깨짐 = boot_errors, 빈 카탈로그) · 플레이 시간 시계 PlayTimeClock 하나(GameManager 신호에 잇고 해제 때 끊는다 — DATA_MODEL §12.3).
##   (P6-I0) AppServices.speech = GodotSpeechAdapter(CR-AX-1 — (BUG-0095 · CR-O2-4) 설정 서비스를 만든 뒤 설정 버스에 잇는다: 읽어 주기 값이 바뀌면 음성 목록
##   기억을 비움 · (BUG-0101) 앱 창(SceneTree root)에 잇는다: 포커스를 다시 얻으면 "음성 없음" 기억을 잊음) · 시계 둘(플레이 시간 · 쉬어 가기)의 "세는 때" 규칙 = PlayGate 하나 —
##   AppServices.play_clock(Main poll · App 종료 flush · 창 포커스).
## 빌드 프로필(build_profile — App._make_config가 부른다): 기능 태그 bench = &"bench"(벤치 빌드는 릴리스 템플릿 + bench 태그 —
##   PERFORMANCE_PLAN §2.2, P2-C N-C04) · 디버그 빌드 = &"debug" · 그 밖 = &"release". OS 질의는 PlatformPort로만(R-12·forbidden_outside).
##
## overrides(테스트 조립 — TestServices·통합 테스트만, 키 = AppServices 포트 이름): clock · platform · save_storage · translation ·
##   core_data · assets · module_sources(Array) · module_probe · speech(P6-I0 — 키가 있으면 그 값, null 포함) · update_port(0.6.0) · log_sinks(Array[LogSinkPort] — 주면 콘솔 싱크 대신) ·
##   report_sink(키가 있으면 그 값 — null 포함) · install_engine_capture(bool). 제품 경로(App)는 overrides 없이 부른다.
## 로그 싱크(§4.2·§8, DT-12): profile != test → ConsoleLogSink(ERROR → push_error) / test → 넘겨받은 기록 전용 싱크만(MemoryLogSink는
##   tests/support — 조립 루트는 모른다). + config.enable_file_log ∧ 잠금 ≠ held → FileLogSink(<save_root>logs/).
## 엔진 오류 포착기(§5.10): profile != test(또는 install_engine_capture)면 logger 다음에 install, dispose 때 uninstall.

const CORE_ASSET_KEYS: String = "assets/asset_keys.json"
const CORE_BLOCKS: String = "blocks/blocks.json"
const CORE_MECHANICS: String = "mechanics/mechanics.json"
const CORE_REWARDS: String = "progression/rewards.json"
const CORE_XP_LEVELS: String = "progression/xp_levels.json"
const CORE_COSMETICS: String = "progression/cosmetics.json"
const CORE_ACHIEVEMENTS: String = "progression/achievements.json"
const CORE_PRESETS: String = "presentation/presets.json"
const CORE_SCRIPT_RULES: String = "modules/module_script_rules.json"
const CORE_UPDATE_FEED: String = "update/update_feed.json"
const INSTRUMENT_PROFILES: Array[StringName] = [&"debug", &"test", &"bench"]
## 로그 최소 수준 INFO인 프로필(그 밖 = DEBUG). 벤치 빌드는 릴리스 템플릿이라 릴리스와 같게(측정 중 디버그 줄 비용 없음)
const INFO_LOG_PROFILES: Array[StringName] = [&"release", &"bench"]


## 이 실행 파일의 빌드 프로필(App._make_config). platform을 주지 않으면 제품 플랫폼 어댑터로 묻는다(잠금·파일 I/O 없음 — 질의만).
static func build_profile(platform: PlatformPort = null) -> StringName:
	var p: PlatformPort = platform if platform != null else GodotPlatformAdapter.new()
	if p.has_build_feature(&"bench"):
		return &"bench"
	return &"debug" if p.is_debug_build() else &"release"


## 제품 조립. quit_handler = `func(code: int) -> void` — 씬 트리를 아는 App이 넘긴다(infrastructure는 트리에 닿지 않는다 — N-B06).
static func build(config: AppConfig, quit_handler: Callable = Callable(), overrides: Dictionary = {}) -> AppServices:
	var cfg: AppConfig = config if config != null else AppConfig.new()
	var s := AppServices.new()
	# --- clock, platform → 잠금(어떤 user:// 쓰기보다 먼저)
	s.clock = overrides.get("clock", null) as ClockPort
	if s.clock == null:
		s.clock = SystemClock.new()
	s.platform = overrides.get("platform", null) as PlatformPort
	if s.platform == null:
		s.platform = GodotPlatformAdapter.new(s.clock, quit_handler)
	# (P6-I0 CR-AX-1 = CR-PR-1) 읽어 주기 포트(§5.8.1) — 제품 = 운영체제 음성 어댑터(headless·기능 없음이면 빈 목록 → 🔊 숨김).
	# overrides에 키가 있으면 그 값(null 포함 — TestServices 기본 = null: 시험은 FakeSpeechPort를 넣거나 필드를 직접 바꾼다)
	if overrides.has("speech"):
		s.speech = overrides["speech"] as SpeechPort
	else:
		s.speech = GodotSpeechAdapter.new()
	var arg_notes: Array[String] = _apply_user_args(cfg, s.platform)
	s.instance_lock = s.platform.acquire_instance_lock(cfg.save_root)
	var held: bool = s.instance_lock != null and s.instance_lock.status == &"held"
	# --- logger(+ 엔진 오류 포착기)
	var capture: EngineErrorCapture = null
	if cfg.profile != &"test" or bool(overrides.get("install_engine_capture", false)):
		capture = EngineErrorCapture.new()
	var sinks: Array[LogSinkPort] = []
	if overrides.has("log_sinks"):
		for sink: Variant in overrides["log_sinks"]:
			sinks.append(sink as LogSinkPort)
	elif cfg.profile != &"test":
		sinks.append(ConsoleLogSink.new(capture))
	var file_sink: FileLogSink = null
	if cfg.enable_file_log and not held:
		file_sink = FileLogSink.new(cfg.save_root + "logs/")
		sinks.append(file_sink)
	var min_level: BokoLog.Level = BokoLog.Level.INFO if INFO_LOG_PROFILES.has(cfg.profile) else BokoLog.Level.DEBUG
	s.logger = BokoLog.new(sinks, min_level)
	if capture != null:
		capture.set_file_sink(file_sink)
		capture.install()
		s.logger.set_engine_error_counter(capture.error_count)
		s.add_disposer(capture.uninstall)
	if file_sink != null:
		s.add_disposer(file_sink.close)
	for note: String in arg_notes:
		s.logger.warn(&"boot", note, {"code": "dev_args_ignored"})
	# --- 포트
	s.save_storage = overrides.get("save_storage", null) as SaveStoragePort
	if s.save_storage == null:
		s.save_storage = FileSaveStorage.new(cfg.save_root, SystemClock.delay_msec)
	s.translation = overrides.get("translation", null) as TranslationPort
	if s.translation == null:
		s.translation = GodotTranslationAdapter.new(s.platform.is_debug_build())
	s.core_data = overrides.get("core_data", null) as CoreDataPort
	if s.core_data == null:
		s.core_data = CoreDataLoader.new()
	var asset_keys: AssetKeyTable = _read_asset_keys(s)
	s.assets = overrides.get("assets", null) as AssetLoaderPort
	if s.assets == null:
		s.assets = ResourceManager.new(asset_keys, s.logger, INSTRUMENT_PROFILES.has(cfg.profile))
	if overrides.has("module_sources"):
		for src: Variant in overrides["module_sources"]:
			s.module_sources.append(src as ModuleSourcePort)
	else:
		for root: String in cfg.module_roots:
			s.module_sources.append(ResModuleSource.new(root))
	# module_probe는 아래(모듈 스크립트 규칙을 읽은 뒤) — P4-G 단계 3
	# --- events → 레지스트리 → 서비스
	s.events = EventManager.new()
	s.blocks = BlockRegistry.new(CoreInfo.core_version())
	_register_blocks(s)
	s.mechanics = MechanicRegistry.new()
	_register_mechanics(s)
	s.localization = LocalizationManager.new(s.translation, s.core_data, s.platform, s.events, s.logger)
	s.settings = SettingsService.new(s.save_storage, s.localization, s.platform, s.events, s.logger)
	if s.speech is GodotSpeechAdapter:   # (BUG-0095 · CR-O2-4) 음성 어댑터의 음성 목록 기억 — 읽어 주기 값이 바뀌면 비운다(언어가 바뀔 때는 어댑터가 스스로)
		(s.speech as GodotSpeechAdapter).watch_settings(s.events, s.settings)
		var tree: SceneTree = Engine.get_main_loop() as SceneTree
		if tree != null:
			(s.speech as GodotSpeechAdapter).watch_focus(tree.root)   # (BUG-0101) 앱 창이 포커스를 다시 얻으면 "음성 없음" 기억을 잊음
	s.save = SaveManager.new(s.save_storage, s.clock, s.events, s.logger)
	s.worlds = WorldRegistry.new()
	_read_presentation_data(s)
	# P4-G(단계 3): 제품 = GodotModuleProbe(본문 P4-K — 생성자 (rules, logger), 관문 기본 켬 · 공개 Core 씬 의존 = asset_keys module_scene_dependency
	# — PHASE4_NOTES_K CR-K3). 월드 진입 입구 검사(SceneManager §7.4 S5)·FULL만 쓴다 — 부팅 검증은 부르지 않는다(로드 = 코드 실행, BRIEF §8 B2).
	# overrides에 키가 있으면 그 값(null 포함 — TestServices 기본 = null: 입구 검사는 SceneState 마커만)
	if overrides.has("module_probe"):
		s.module_probe = overrides["module_probe"] as ModuleProbePort
	else:
		var probe := GodotModuleProbe.new(s.script_rules, s.logger)
		probe.set_public_scene_dependencies(asset_keys.module_scene_dependency_paths())
		s.module_probe = probe
	var options := ModuleServiceOptions.new()
	options.validation.is_debug_build = s.platform.is_debug_build()          # Q-D4 ①
	options.module_filter = cfg.module_filter.duplicate()                    # Q-D4 ②
	options.include_filter_dependencies = cfg.include_filter_dependencies
	var report_sink: ModuleReportSink = null
	if overrides.has("report_sink"):
		report_sink = overrides["report_sink"] as ModuleReportSink
	elif not held:
		report_sink = FileModuleReportSink.new(cfg.save_root + "logs/module_report.json")   # Q-D4 ③
	# MODULE_SYSTEM §5.2 생성자(AD-4). script_rules = Core 규칙 파일(P4 단계 1). core_catalogs = CoreCatalogReader.read(core_data, presets)["index"]
	# (D-082 — P4-M CR-M1: CLI와 같은 함수 → 부팅에서도 G9 로케일 완전성·presets 대조가 돈다. 빠진 칸 = 그 대조 생략 — problems는 INFO 한 줄) ·
	# solutions = null(StageSolutionChecker는 FULL 프로필 전용 — 부팅 검증은 F3를 돌리지 않는다. CLI·CI 조립은 P4-M)
	var catalog: Dictionary = CoreCatalogReader.read(s.core_data, s.presets)
	if not (catalog["problems"] as PackedStringArray).is_empty():
		s.logger.info(&"boot", "core catalog index is partial", {"problems": (catalog["problems"] as PackedStringArray).size()})
	var validator := ModuleValidator.new(s.blocks, s.mechanics, asset_keys, catalog["index"] as CoreCatalogIndex, s.script_rules,
			s.module_probe, null, s.logger)
	s.modules = ModuleService.new(s.module_sources, validator, s.worlds, s.localization, report_sink, s.logger, s.clock, options)
	s.modules.report_updated.connect(s.events.module_report_ready.emit)      # Q-D4 ④ — 중계(EV-1: presentation은 이 버스만)
	# §5.14.10 생성자(구현 P4-A). 보상 표·레벨 표 = Core 데이터(P4 단계 1). MissionService 마지막 선택 인수 clock = 수락·완료 시각
	# (정본에 없는 더하기 — PHASE4_NOTES_A CR-A1)
	s.progression = ProgressionService.new(s.save, s.worlds, _read_reward_table(s), _read_xp_table(s), s.events, s.clock, s.logger)
	s.progression.set_core_catalog(_read_core_cosmetics(s), _read_core_achievements(s))   # (P6-PR) DATA_MODEL §11 Core 카탈로그
	s.missions = MissionService.new(s.worlds, s.save, s.events, s.logger, s.clock)
	s.world_manager = WorldManager.new(s.worlds, s.modules, s.save, s.assets, s.logger)
	s.stage_manager = StageManager.new(s.worlds, s.blocks, s.mechanics, s.save, s.progression, s.missions, s.events, s.clock, s.logger)
	s.stage_manager.allow_experimental = s.platform.is_debug_build()          # P3-G N-G08 — 실험 블록 검증 = 디버그 빌드(팔레트와 같게)
	# 개발 잠금 무시(MODULE_SYSTEM §8.1 `--unlock-all` — _apply_user_args가 디버그 빌드 ∧ 개발 저장에서만 켠다). 월드 쪽은 GameManager가 같은 값으로
	s.stage_manager.allow_locked = cfg.dev_unlock_all and s.platform.is_debug_build()
	s.game = GameManager.new(s.save, s.world_manager, s.stage_manager, s.missions, s.platform, s.logger, cfg)
	# (0.4.0 — ADR-0029) 스튜디오: 파일 = 같은 SaveStoragePort의 `st_…` 문서 + 선반(목록 · 버리기). 보상 · 진행과 닿지 않는다
	var shelf: StudioShelfPort = overrides.get("studio_shelf", null) as StudioShelfPort
	if shelf == null:
		shelf = FileStudioShelf.new(cfg.save_root)
	s.studio = StudioService.new(s.save_storage, shelf, s.save, s.worlds, s.stage_manager, s.blocks, s.mechanics, catalog["index"] as CoreCatalogIndex,
			s.clock, s.logger, not held)
	s.studio.allow_locked = cfg.dev_unlock_all and s.platform.is_debug_build()
	# (0.6.0 — ADR-0031) 놀이 친구: 저장 · 설정 · 스튜디오의 자리를 함께 바꾼다. 어느 친구로 시작할지는 App.boot(저장을 읽기 전)
	s.profiles = ProfileService.new(s.save_storage, s.settings, s.save, s.studio, s.progression, s.clock, s.logger)
	s.game.set_profiles(s.profiles)
	s.updates = UpdateService.new(_make_update_port(s, cfg, overrides, held), s.settings, s.platform, s.logger)
	s.add_disposer(s.updates.close)
	# (P6-PR — DATA_MODEL §12.3 stats.play_time_sec) 시계 하나: Flow·일시정지 신호로 흐르고 멈춘다(멈출 때 쌓인 초를 더한다).
	# (P6-I0 CR-PR-4) AppServices.play_clock — 60초마다 poll = Main · 종료 flush = App(T16 앞) · 창 포커스 = App
	var play_clock := PlayTimeClock.new(s.progression, s.clock)
	s.add_disposer(play_clock.connect_to(s.game))
	s.play_clock = play_clock
	s.logger.info(&"boot", "services assembled", {"profile": String(cfg.profile), "lock": String(s.instance_lock.status),
			"file_log": file_sink != null, "boot_errors": s.boot_errors.size()})
	return s


## (0.6.0 — ADR-0033) 인터넷을 쓰는 포트 — **배포판에서만** 만든다: 디버그 · 벤치 · 시험 · 두 번째로 켠 게임(잠금 held)은 null(확인도 알림도 없음).
static func _make_update_port(s: AppServices, cfg: AppConfig, overrides: Dictionary, held: bool) -> UpdatePort:
	if overrides.has("update_port"):
		return overrides["update_port"] as UpdatePort
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if cfg.profile != &"release" or held or tree == null:
		return null
	var feed: Variant = _read_core_object(s, CORE_UPDATE_FEED)
	return WebUpdateAdapter.new(feed as Dictionary, tree.root, s.platform, s.clock, s.logger) if feed != null else null


## (0.6.0 — ADR-0033) 이 실행이 "바꾸기 일"이면(풀어 둔 새 게임이 `-- --finish-update …`로 켜짐) 그 일을 시작하고, 매 프레임 부를 함수를 준다
## (true = 끝남 — App이 끈다). 보통 실행이면 빈 Callable. 잠금 · 저장 · 설정은 건드리지 않는다
static func start_update_finish() -> Callable:
	var args: PackedStringArray = GodotPlatformAdapter.new().get_user_args()
	if not UpdateFinishJob.wanted(args):
		return Callable()
	var job := UpdateFinishJob.new(args)
	job.start()
	return func() -> bool: return job.step()


## 허브 훅 로더(ARCHITECTURE §5.12.4 ModuleScriptLoader — 본문 P4-H, 시그니처 단계 0 그대로). AppServices는 application 계층이라 presentation
## 타입을 담지 못한다 → App이 셸을 붙일 때 이것을 SceneManager.set_hook_loader로 넘기고, SceneManager가 허브마다 HookHost(Node)를 이 로더로
## setup한다(P4-G 단계 3 — 메모 N-G04). 구체 클래스를 new() 하는 곳 = 조립 루트(§4.2).
static func make_hook_loader() -> ModuleScriptLoader:
	return ModuleScriptLoader.new()


## 개발 런처 인수(MODULE_SYSTEM §8.1 표 문법) → AppConfig. **디버그 빌드에서만**(릴리스 = 무시 + 경고 — 돌려준 문구를 logger가 생긴 뒤 WARN).
## test 프로필은 인수를 보지 않는다(테스트 조립이 AppConfig를 직접 정한다). save_root는 잠금보다 먼저 정해져야 하므로 여기서 적용한다.
static func _apply_user_args(cfg: AppConfig, platform: PlatformPort) -> Array[String]:
	var notes: Array[String] = []
	if cfg.profile == &"test":
		return notes
	var args: PackedStringArray = platform.get_user_args()
	var dev_args: PackedStringArray = PackedStringArray()
	for a: String in args:
		if a.begins_with("--only-module=") or a == "--no-deps" or a.begins_with("--start=") or a == "--dev-save" \
				or a == "--unlock-all" or a.begins_with("--module-root="):
			dev_args.append(a)
	if dev_args.is_empty():
		return notes
	if not platform.is_debug_build():
		notes.append("developer launch arguments are ignored in release builds")
		return notes
	var roots: PackedStringArray = PackedStringArray()   # --module-root= 여러 번 = 그 루트들(차례대로 — P4-I2 N-I2-07: W1 + 견본 W2 자동 점검)
	for a: String in dev_args:
		if a.begins_with("--only-module="):
			cfg.module_filter = a.substr(len("--only-module=")).split(",", false)
			cfg.dev_save = true
		elif a == "--no-deps":
			cfg.include_filter_dependencies = false
		elif a.begins_with("--start="):
			cfg.start_route = StringName(a.substr(len("--start=")))
		elif a == "--dev-save":
			cfg.dev_save = true
		elif a == "--unlock-all":
			cfg.dev_unlock_all = true
		elif a.begins_with("--module-root="):
			roots.append(a.substr(len("--module-root=")))
	if not roots.is_empty():
		cfg.module_roots = roots
	if cfg.dev_save:
		cfg.save_root = "user://dev/"
	if cfg.dev_unlock_all and not cfg.dev_save:
		cfg.dev_unlock_all = false
		notes.append("--unlock-all is ignored without the developer save")
	return notes


## Core 블록 카탈로그(§6.1, CODING_ENGINE §2.1 — P3 척추): 읽기·해석·등록 실패 = Core 버그 → boot_errors. 성공이든 실패든 freeze —
## 실행 중 블록 목록은 바뀌지 않는다(실패면 빈 레지스트리가 얼어 App.boot가 BOOT_ERROR로 보인다).
static func _register_blocks(s: AppServices) -> void:
	var rr: TextReadResult = s.core_data.read_core_data(CORE_BLOCKS)
	if rr.status != &"ok":
		var code: StringName = &"core_data_missing" if rr.status == &"not_found" else &"core_data_unreadable"
		s.boot_errors.append(BokoError.make(code, "core block catalog could not be read", "core.ui.notice.boot_failed",
				{"file": CORE_BLOCKS, "status": String(rr.status)}))
		s.blocks.freeze()
		return
	var j := JSON.new()
	if j.parse(rr.text) != OK or typeof(j.data) != TYPE_DICTIONARY:
		s.boot_errors.append(BokoError.make(&"core_data_invalid", "core block catalog is not a JSON object",
				"core.ui.notice.boot_failed", {"file": CORE_BLOCKS}))
		s.blocks.freeze()
		return
	var reg: Result = s.blocks.register_catalog(j.data)
	if not reg.ok:
		s.boot_errors.append(BokoError.make(&"core_data_invalid", reg.error.message, "core.ui.notice.boot_failed",
				{"file": CORE_BLOCKS, "code": String(reg.error.code)}))
	var no_icon: PackedStringArray = missing_block_icons(s.blocks)
	if not no_icon.is_empty():
		s.boot_errors.append(BokoError.make(&"core_data_invalid", "core block icon file is missing", "core.ui.notice.boot_failed",
				{"file": CORE_BLOCKS, "code": "block_def_invalid", "rule": "REG-04", "blocks": ", ".join(no_icon)}))
	s.blocks.freeze()


## REG-04(CODING_ENGINE §2.3 · REQ-BLOCK-030 Must): 블록 아이콘이 `res://`이고 그 리소스가 있다 — 아니면 부팅 오류(정본: Core 데이터 오류 = 개발 버그.
## 실제 blocks.json은 CI가 매번 보므로 출시 앱에 들어갈 수 없다). → 아이콘이 없는 블록 ID(카탈로그 순, 빈 = 통과).
## `ResourceLoader.exists` = 내보낸 게임에서도 맞는 길: 원본 `.svg`는 꾸러미에 없고 가져온 결과로만 있어 파일 검사(FileAccess)는 틀린다.
## 정의 층(BlockRegistry)은 파일을 모르고 CoreDataLoader는 조립한 경로를 못 쓴다(계층 규칙 R-11) → 파일을 아는 조립 루트가 등록 바로 뒤에 본다
static func missing_block_icons(blocks: BlockRegistry) -> PackedStringArray:
	var out := PackedStringArray()
	for def: BlockDefinition in blocks.get_all():
		if not def.icon.begins_with("res://") or not ResourceLoader.exists(def.icon):
			out.append(String(def.block_id))
	return out


## Core 메커닉 표(§6.1, DATA_MODEL §6 — P3-B): 블록 카탈로그와 같은 규칙 — 읽기·해석·등록 실패 = Core 버그 → boot_errors,
## 성공이든 실패든 freeze(실행 중 메커닉 표는 바뀌지 않는다).
static func _register_mechanics(s: AppServices) -> void:
	var rr: TextReadResult = s.core_data.read_core_data(CORE_MECHANICS)
	if rr.status != &"ok":
		var code: StringName = &"core_data_missing" if rr.status == &"not_found" else &"core_data_unreadable"
		s.boot_errors.append(BokoError.make(code, "core mechanic catalog could not be read", "core.ui.notice.boot_failed",
				{"file": CORE_MECHANICS, "status": String(rr.status)}))
		s.mechanics.freeze()
		return
	var j := JSON.new()
	if j.parse(rr.text) != OK or typeof(j.data) != TYPE_DICTIONARY:
		s.boot_errors.append(BokoError.make(&"core_data_invalid", "core mechanic catalog is not a JSON object",
				"core.ui.notice.boot_failed", {"file": CORE_MECHANICS}))
		s.mechanics.freeze()
		return
	var reg: Result = s.mechanics.register_catalog(j.data)
	if not reg.ok:
		s.boot_errors.append(BokoError.make(&"core_data_invalid", reg.error.message, "core.ui.notice.boot_failed",
				{"file": CORE_MECHANICS, "code": String(reg.error.code)}))
	s.mechanics.freeze()


## Core 데이터 JSON 객체 하나(P4 단계 1 공통 경로 — 자산 키·블록 표와 같은 규칙): 없음 = core_data_missing, 읽기 실패 = core_data_unreadable,
## JSON 객체가 아님 = core_data_invalid → boot_errors에 넣고 null. 성공이면 Dictionary.
static func _read_core_object(s: AppServices, rel: String) -> Variant:
	var rr: TextReadResult = s.core_data.read_core_data(rel)
	if rr.status != &"ok":
		var code: StringName = &"core_data_missing" if rr.status == &"not_found" else &"core_data_unreadable"
		s.boot_errors.append(BokoError.make(code, "core data could not be read", "core.ui.notice.boot_failed",
				{"file": rel, "status": String(rr.status)}))
		return null
	var j := JSON.new()
	if j.parse(rr.text) != OK or typeof(j.data) != TYPE_DICTIONARY:
		s.boot_errors.append(BokoError.make(&"core_data_invalid", "core data is not a JSON object", "core.ui.notice.boot_failed",
				{"file": rel}))
		return null
	return j.data


## 값 객체 해석 실패 = core_data_invalid(args.code = 값 객체의 오류 코드)
static func _parse_failed(s: AppServices, rel: String, r: Result) -> void:
	s.boot_errors.append(BokoError.make(&"core_data_invalid", r.error.message, "core.ui.notice.boot_failed",
			{"file": rel, "code": String(r.error.code)}))


## presets.json → s.presets · module_script_rules.json → s.script_rules(실패하면 빈 값 객체 — 조회는 빈 목록)
static func _read_presentation_data(s: AppServices) -> void:
	s.presets = PresentationPresets.new()
	var pd: Variant = _read_core_object(s, CORE_PRESETS)
	if pd != null:
		var pr: Result = PresentationPresets.from_dict(pd)
		if pr.ok:
			s.presets = pr.value
		else:
			_parse_failed(s, CORE_PRESETS, pr)
	s.script_rules = ModuleScriptRules.new()
	var rd: Variant = _read_core_object(s, CORE_SCRIPT_RULES)
	if rd != null:
		var rr: Result = ModuleScriptRules.from_dict(rd)
		if rr.ok:
			s.script_rules = rr.value
		else:
			_parse_failed(s, CORE_SCRIPT_RULES, rr)


static func _read_reward_table(s: AppServices) -> RewardTable:
	var d: Variant = _read_core_object(s, CORE_REWARDS)
	if d == null:
		return RewardTable.new()
	var r: Result = RewardTable.from_dict(d)
	if not r.ok:
		_parse_failed(s, CORE_REWARDS, r)
		return RewardTable.new()
	return r.value


## (P6-PR) Core 꾸미기 카탈로그(DATA_MODEL §11) — 없음·깨짐 = boot_errors(빈 목록)
static func _read_core_cosmetics(s: AppServices) -> Array[CosmeticDefinition]:
	var out: Array[CosmeticDefinition] = []
	var d: Variant = _read_core_object(s, CORE_COSMETICS)
	if d == null:
		return out
	var r: Result = CoreProgressionCatalog.parse_cosmetics(d)
	if not r.ok:
		_parse_failed(s, CORE_COSMETICS, r)
		return out
	out.assign(r.value)
	return out


## (P6-PR) Core 업적 카탈로그(DATA_MODEL §11) — 없음·깨짐 = boot_errors(빈 목록)
static func _read_core_achievements(s: AppServices) -> Array[AchievementDefinition]:
	var out: Array[AchievementDefinition] = []
	var d: Variant = _read_core_object(s, CORE_ACHIEVEMENTS)
	if d == null:
		return out
	var r: Result = CoreProgressionCatalog.parse_achievements(d)
	if not r.ok:
		_parse_failed(s, CORE_ACHIEVEMENTS, r)
		return out
	out.assign(r.value)
	return out


static func _read_xp_table(s: AppServices) -> XpTable:
	var d: Variant = _read_core_object(s, CORE_XP_LEVELS)
	if d == null:
		return XpTable.new()
	var r: Result = XpTable.from_dict(d)
	if not r.ok:
		_parse_failed(s, CORE_XP_LEVELS, r)
		return XpTable.new()
	return r.value


## Core 자산 키 표(§6.1). P2부터 Core와 함께 배포되는 파일이라 **없음·읽기 실패·해석 실패 = Core 버그 → boot_errors**(빈 표를 돌려준다 —
## App.boot가 BOOT_ERROR로 보인다). P1의 "없으면 null = 대조 생략"(N-E05)은 파일이 생겨 끝났다(P2-D N-D02). 읽은 표 = ResourceManager(RM-5
## resolve — RigFactory·AudioManager가 core.rig.*·core.sfx.*를 푼다)와 ModuleValidator(모듈의 core.* 참조 대조)에 같은 것을 넣는다.
static func _read_asset_keys(s: AppServices) -> AssetKeyTable:
	var rr: TextReadResult = s.core_data.read_core_data(CORE_ASSET_KEYS)
	if rr.status == &"not_found":
		s.boot_errors.append(BokoError.make(&"core_data_missing", "core asset key table is missing",
				"core.ui.notice.boot_failed", {"file": CORE_ASSET_KEYS}))
		return AssetKeyTable.new()
	if rr.status != &"ok":
		s.boot_errors.append(BokoError.make(&"core_data_unreadable", "core data could not be read",
				"core.ui.notice.boot_failed", {"file": CORE_ASSET_KEYS, "status": String(rr.status)}))
		return AssetKeyTable.new()
	var j := JSON.new()
	if j.parse(rr.text) != OK or typeof(j.data) != TYPE_DICTIONARY:
		s.boot_errors.append(BokoError.make(&"core_data_invalid", "core data is not a JSON object",
				"core.ui.notice.boot_failed", {"file": CORE_ASSET_KEYS}))
		return AssetKeyTable.new()
	var parsed: Result = AssetKeyTable.from_dict(j.data)
	if not parsed.ok:
		s.boot_errors.append(BokoError.make(&"core_data_invalid", parsed.error.message, "core.ui.notice.boot_failed",
				{"file": CORE_ASSET_KEYS, "code": String(parsed.error.code)}))
		return AssetKeyTable.new()
	return parsed.value
