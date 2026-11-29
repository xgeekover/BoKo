class_name CompositionRoot
extends RefCounted
## 유일한 조립 지점(ARCHITECTURE §4.2 — 구체 클래스를 new() 하는 곳은 여기 하나). App(Autoload)만 부른다(계층 검사 R-2 예외 1건).
## 조립 순서(§4.2, 의존 순): clock, platform → **acquire_instance_lock(save_root)**(어떤 user:// 쓰기보다 먼저, LK-1) → logger
##   (held면 FileLogSink를 만들지 않는다 — LK-5) → save_storage, translation, core_data, assets, module_sources, module_probe → events
##   → blocks, mechanics → localization, settings, save → worlds, modules → progression, missions, world_manager, stage_manager → game.
## 생성자 주입만 쓴다(필드 대입은 여기서만). 넘겨받은 것(PHASE1_NOTES_D Q-D4): ① validation.is_debug_build = platform.is_debug_build()
##   ② module_filter·include_filter_dependencies ← AppConfig ③ FileModuleReportSink(save_root + logs/module_report.json), held면 null
##   ④ ModuleService.report_updated → EventManager.module_report_ready 중계 ⑤ ResourceManager instrument = profile ∈ {debug, test, bench}
##   ⑥ module_probe = null(P1 — N-D24). NOTES_B: GodotPlatformAdapter quit_handler 주입(N-B06).
## Core 데이터(§6.1 build 안 읽기): P1에 있는 파일만 읽는다 — assets/asset_keys.json(있는데 깨졌으면 boot_errors).
##   (asset_keys.json이 없으면 검증기에 null — Core 자산 키 대조 생략). blocks.json·mechanics.json·progression/*.json은 P3·P4 산출물(BlockRegistry·MechanicRegistry = P1 스텁)이라 읽지 않는다(N-E05).
##
## overrides(테스트 조립 — TestServices·통합 테스트만, 키 = AppServices 포트 이름): clock · platform · save_storage · translation ·
##   core_data · assets · module_sources(Array) · module_probe · log_sinks(Array[LogSinkPort] — 주면 콘솔 싱크 대신) ·
##   report_sink(키가 있으면 그 값 — null 포함) · install_engine_capture(bool). 제품 경로(App)는 overrides 없이 부른다.
## 로그 싱크(§4.2·§8, DT-12): profile != test → ConsoleLogSink(ERROR → push_error) / test → 넘겨받은 기록 전용 싱크만(MemoryLogSink는
##   tests/support — 조립 루트는 모른다). + config.enable_file_log ∧ 잠금 ≠ held → FileLogSink(<save_root>logs/).
## 엔진 오류 포착기(§5.10): profile != test(또는 install_engine_capture)면 logger 다음에 install, dispose 때 uninstall.

const CORE_ASSET_KEYS: String = "assets/asset_keys.json"
const INSTRUMENT_PROFILES: Array[StringName] = [&"debug", &"test", &"bench"]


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
	var min_level: BokoLog.Level = BokoLog.Level.INFO if cfg.profile == &"release" else BokoLog.Level.DEBUG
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
		s.assets = ResourceManager.new(asset_keys if asset_keys != null else AssetKeyTable.new(), s.logger,
				INSTRUMENT_PROFILES.has(cfg.profile))
	if overrides.has("module_sources"):
		for src: Variant in overrides["module_sources"]:
			s.module_sources.append(src as ModuleSourcePort)
	else:
		for root: String in cfg.module_roots:
			s.module_sources.append(ResModuleSource.new(root))
	s.module_probe = overrides.get("module_probe", null) as ModuleProbePort   # P1 = null(N-D24)
	# --- events → 레지스트리 → 서비스
	s.events = EventManager.new()
	s.blocks = BlockRegistry.new(CoreInfo.core_version())
	s.mechanics = MechanicRegistry.new()
	s.localization = LocalizationManager.new(s.translation, s.core_data, s.platform, s.events, s.logger)
	s.settings = SettingsService.new(s.save_storage, s.localization, s.platform, s.events, s.logger)
	s.save = SaveManager.new(s.save_storage, s.clock, s.events, s.logger)
	s.worlds = WorldRegistry.new()
	var options := ModuleServiceOptions.new()
	options.validation.is_debug_build = s.platform.is_debug_build()          # Q-D4 ①
	options.module_filter = cfg.module_filter.duplicate()                    # Q-D4 ②
	options.include_filter_dependencies = cfg.include_filter_dependencies
	var report_sink: ModuleReportSink = null
	if overrides.has("report_sink"):
		report_sink = overrides["report_sink"] as ModuleReportSink
	elif not held:
		report_sink = FileModuleReportSink.new(cfg.save_root + "logs/module_report.json")   # Q-D4 ③
	var validator := ModuleValidator.new(s.blocks, s.mechanics, asset_keys, s.module_probe, s.logger)
	s.modules = ModuleService.new(s.module_sources, validator, s.worlds, s.localization, report_sink, s.logger, s.clock, options)
	s.modules.report_updated.connect(s.events.module_report_ready.emit)      # Q-D4 ④ — 중계(EV-1: presentation은 이 버스만)
	s.progression = ProgressionService.new()   # P4 스텁(§5.14.1 "Phase 열" 규칙)
	s.missions = MissionService.new()          # P4 스텁
	s.world_manager = WorldManager.new(s.worlds, s.modules, s.save, s.assets, s.logger)
	s.stage_manager = StageManager.new(s.worlds, s.blocks, s.mechanics, s.save, s.progression, s.missions, s.events, s.clock, s.logger)
	s.game = GameManager.new(s.save, s.world_manager, s.stage_manager, s.missions, s.platform, s.logger, cfg)
	s.logger.info(&"boot", "services assembled", {"profile": String(cfg.profile), "lock": String(s.instance_lock.status),
			"file_log": file_sink != null, "boot_errors": s.boot_errors.size()})
	return s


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
			cfg.module_roots = PackedStringArray([a.substr(len("--module-root="))])
	if cfg.dev_save:
		cfg.save_root = "user://dev/"
	if cfg.dev_unlock_all and not cfg.dev_save:
		cfg.dev_unlock_all = false
		notes.append("--unlock-all is ignored without the developer save")
	return notes


## Core 자산 키 표(§6.1). **없으면 null**(P1 — 파일은 P2 산출물): 검증기는 null이면 Core 자산 키 대조를 건너뛴다(빈 표를 주면 모든
## core.* 참조가 "모르는 키"로 격리된다 — N-E05). ResourceManager에는 빈 표. 있는데 읽기·해석 실패 = Core 버그 → boot_errors.
static func _read_asset_keys(s: AppServices) -> AssetKeyTable:
	var rr: TextReadResult = s.core_data.read_core_data(CORE_ASSET_KEYS)
	if rr.status == &"not_found":
		s.logger.info(&"boot", "core asset key table not present — core key checks skipped", {"file": CORE_ASSET_KEYS})
		return null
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
