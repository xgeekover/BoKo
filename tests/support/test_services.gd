class_name TestServices
extends RefCounted
## [테스트 도우미 — tests/support 전용] 가짜로 채운 AppServices(ARCHITECTURE §4.5 표 "전체" 행, TEST_PLAN §1.4 (나)).
## 조립은 **제품 CompositionRoot.build()를 그대로** 쓴다 — 포트만 대역으로 바꿔 넘기므로 서비스 생성 순서·중계 연결(Q-D4 ④)·
## 잠금 결과에 따른 싱크 구성(LK-5)이 제품과 같다. 보고서에는 "TestServices(아래 기본 대역 + overrides)"로 적는다.
##
## 기본 대역: FakeClock · FakePlatform(잠금 acquired, 로케일 ko, 디버그 빌드) · InMemorySaveStorage · FakeTranslation ·
##   InMemoryCoreData(빈 — Core 카탈로그 없음) · FakeAssetLoader · 모듈 출처 0개 · speech = null(P6-I0 — 시험은 "speech" 키로 FakeSpeechPort) · MemoryLogSink(test 프로필의 유일한 ERROR 경로 — DT-12) ·
##   report_sink = null(보고 파일 쓰기 0). AppConfig: profile test · save_root user://test/services/ · enable_file_log false · seed 20261128.
## overrides: (P6-I0) "product_speech": true = speech 키를 넘기지 않음(제품 조립 GodotSpeechAdapter 그대로) · CompositionRoot.build()의 키(clock·platform·save_storage·translation·core_data·assets·module_sources·module_probe·speech·
##   (P5-T) module_filter(Array — AppConfig.module_filter, 제품 --only-module과 같은 길) ·
##   log_sinks·report_sink·install_engine_capture) + "config"(AppConfig) · "log"(MemoryLogSink — log_sinks를 [이것]으로) ·
##   "real_catalogs"(true면 core_data = CoreDataLoader(실제 res://localization), translation = GodotTranslationAdapter — 화면 문장 시험용) ·
##   "real_assets"(true면 assets = 제품 ResourceManager(instrument) — 씬을 실제로 불러오는 셸 시험용).
## 조립한 뒤 서비스의 대역은 AppServices 필드를 포트 타입에서 캐스팅해 쓴다(예: `services.platform as FakePlatform`).
## 해제: 테스트 끝에 services.dispose()(EventManager 연결 끊기 · 포착기 해제). DT-6: real_catalogs면 GodotTranslationAdapter.clear()도.

const DEFAULT_ROOT: String = "user://test/services/"
const SEED: int = 20261128


static func default_config(save_root: String = DEFAULT_ROOT) -> AppConfig:
	var c := AppConfig.new()
	c.profile = &"test"
	c.save_root = save_root
	c.enable_file_log = false
	c.random_seed = SEED
	c.module_roots = PackedStringArray()
	return c


static func build(overrides: Dictionary = {}) -> AppServices:
	var cfg: AppConfig = overrides.get("config", null) as AppConfig
	if cfg == null:
		cfg = default_config()
	if overrides.has("module_filter"):
		# (P5-T) 실제 모듈 루트(res://modules)에 월드가 여럿일 때 시험이 고른 월드만 발견·등록(제품 --only-module과 같은 길 — Q-D4 ②)
		cfg.module_filter = PackedStringArray(overrides["module_filter"])
	var parts: Dictionary = {}
	var clock: ClockPort = overrides.get("clock", null) as ClockPort
	if clock == null:
		clock = FakeClock.new()
	parts["clock"] = clock
	parts["platform"] = overrides.get("platform", FakePlatform.new())
	parts["save_storage"] = overrides.get("save_storage", InMemorySaveStorage.new(clock))
	if bool(overrides.get("real_catalogs", false)):
		parts["translation"] = overrides.get("translation", GodotTranslationAdapter.new())
		parts["core_data"] = overrides.get("core_data", CoreDataLoader.new())
	else:
		parts["translation"] = overrides.get("translation", FakeTranslation.new())
		parts["core_data"] = overrides.get("core_data", InMemoryCoreData.new())
	if not bool(overrides.get("real_assets", false)):   # real_assets = 제품 ResourceManager(씬을 실제로 불러오는 셸 시험)
		parts["assets"] = overrides.get("assets", FakeAssetLoader.new())
	parts["module_sources"] = overrides.get("module_sources", [])
	parts["module_probe"] = overrides.get("module_probe", null)
	if not bool(overrides.get("product_speech", false)):
		parts["speech"] = overrides.get("speech", null)   # (P6-I0) 기본 = 읽어 주기 없음(결정적) — 제품 조립은 GodotSpeechAdapter
	parts["update_port"] = overrides.get("update_port", null)   # (0.6.0) 기본 = 새 버전 확인 없음 — 시험은 인터넷에 나가지 않는다
	var mem_log: Variant = overrides.get("log", null)
	if overrides.has("log_sinks"):
		parts["log_sinks"] = overrides["log_sinks"]
	elif mem_log != null:
		parts["log_sinks"] = [mem_log]
	else:
		parts["log_sinks"] = [MemoryLogSink.new()]
	if overrides.has("studio_shelf"):
		parts["studio_shelf"] = overrides["studio_shelf"]
	elif parts["save_storage"] is InMemorySaveStorage:
		parts["studio_shelf"] = InMemoryStudioShelf.new(parts["save_storage"] as InMemorySaveStorage)   # (0.4.0) 스튜디오 파일도 같은 메모리 저장소
	parts["report_sink"] = overrides.get("report_sink", null)
	if overrides.has("install_engine_capture"):
		parts["install_engine_capture"] = overrides["install_engine_capture"]
	return CompositionRoot.build(cfg, Callable(), parts)
