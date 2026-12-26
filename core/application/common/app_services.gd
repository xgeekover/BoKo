class_name AppServices
extends RefCounted
## 앱 수명 동안 하나(ARCHITECTURE §4.2). CompositionRoot가 채우고 App이 쥔다. 화면은 setup(services, args)로 받는다(§4.3).
## 포트·서비스를 **포트 타입으로** 담는 상자 — application 계층에 있으므로 infrastructure 타입을 모른다.
## 필드는 §4.2 그대로. 더한 것(P1-E, N-E02): dispose()·add_disposer() — 조립 해제(테스트·앱 종료)에 CompositionRoot가 맡긴
## 정리(엔진 오류 포착기 해제·로그 파일 닫기)를 부른다. 정리 Callable은 조립 루트만 넣는다.

# 포트 (구현은 CompositionRoot가 주입)
var clock: ClockPort
var platform: PlatformPort
var save_storage: SaveStoragePort
var module_sources: Array[ModuleSourcePort] = []
var module_probe: ModuleProbePort      # FULL·런타임 로드 검사(§5.13). 부팅 검증은 쓰지 않는다. P1 = null(N-D24)
var translation: TranslationPort
var assets: AssetLoaderPort
var core_data: CoreDataPort      # Core 소유 데이터·Core 번역 카탈로그 읽기(§5.14.8)
var speech: SpeechPort = null     # 읽어 주기(§5.8.1 — P6 단계 0 스텁 필드). null = 읽어 주기 없음(버튼 숨김). 조립은 P6-AX
var logger: BokoLog

# 도메인 레지스트리
var blocks: BlockRegistry
var mechanics: MechanicRegistry
var worlds: WorldRegistry
# Core 데이터 값 객체(P4 단계 1 — ARCHITECTURE §4.2): 표현 값 이름 목록(presets.json)·모듈 스크립트 규칙(module_script_rules.json).
# 조립 루트만 채운다(못 읽으면 빈 값 객체 + boot_errors)
var presets: PresentationPresets
var script_rules: ModuleScriptRules

# 애플리케이션 서비스
var events: EventManager
var settings: SettingsService
var save: SaveManager
var localization: LocalizationManager
var modules: ModuleService
var progression: ProgressionService
var missions: MissionService
var world_manager: WorldManager
var stage_manager: StageManager
var game: GameManager
var profiles: ProfileService = null # (0.6.0 — ADR-0031) 놀이 친구(한 컴퓨터에서 아이마다 자기 기록). 바꾸기는 GameManager.play_as로
var updates: UpdateService = null   # (0.6.0 — ADR-0033) 새 버전 알리기 · 바꾸기. 포트가 없는 조립(디버그 · 시험)에서는 is_supported() = false
var studio: StudioService = null   # (0.4.0 — ADR-0029) 스튜디오. 잠금을 못 얻은 실행(LK-5)에서는 읽고 쓰지 않는다
## (P6-I0 CR-PR-4) 플레이 시간 시계 하나(조립 루트가 만들어 GameManager 신호에 잇는다). 셸이 부른다: Main 매 프레임 poll · App 창 포커스 ·
## App 종료(T16 앞) flush. null = 시계 없음(옛 조립)
var play_clock: PlayTimeClock = null

# 조립 중 Core 데이터를 못 읽은 기록(Core 버그). 비어 있지 않으면 App.boot()가 GameManager.report_boot_failure()로 BOOT_ERROR
var boot_errors: Array[BokoError] = []
# 단일 인스턴스 잠금 결과(§5.8 LK). status == &"held"면 App.boot()는 LK-5 경로(저장·설정 I/O 0)
var instance_lock: InstanceLockResult

var _disposers: Array[Callable] = []
var _disposed: bool = false


## 조립 루트만 부른다 — dispose() 때 넣은 반대 순서로 한 번씩 부른다.
func add_disposer(disposer: Callable) -> void:
	_disposers.append(disposer)


## 조립 해제: 정리 Callable(반대 순서) → EventManager 연결 모두 끊기. 두 번 불러도 안전.
func dispose() -> void:
	if _disposed:
		return
	_disposed = true
	for i: int in range(_disposers.size() - 1, -1, -1):
		var d: Callable = _disposers[i]
		if d.is_valid():
			d.call()
	_disposers.clear()
	if events != null:
		events.dispose()


func is_disposed() -> bool:
	return _disposed
