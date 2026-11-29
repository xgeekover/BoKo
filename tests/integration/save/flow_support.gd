extends RefCounted
## [테스트 도우미 — class_name 없음, preload] 화면 없이 서비스만으로 부팅·흐름을 도는 P1 변형 실행 도우미(D-045).
## - boot(s): App.boot의 화면 밖 단계(§6.1)를 같은 순서로 — Core 카탈로그 → 설정 load_or_default·apply_all → 모듈 discover_all →
##   저장 load_or_create. (셸 부팅 자체는 tests/integration/app/shell_fixture.gd가 실제 App.boot로 시험한다.)
## - 흐름: HUB·WORLD_MAP·PUZZLE 화면(world_hub·world_map·coding_editor)은 P3·P4라 SceneManager가 아직 만들 수 없다 →
##   이 도우미가 **SceneManager 자리에서** GameManager.on_route_finished(route)를 부른다(공개 API — §5.14.2 "SceneManager가 부른다").
##   그래서 GameManager·StageManager·SaveManager의 흐름·저장 경로(GM-1·GM-4·GM-5·T3·T5~T7·T11·T16)는 제품 코드 그대로 돈다.
## 고정 견본 모듈 = tests/fixtures/modules/valid(alpha_world·beta_world — P1-D). W1(adventure_island)은 P4.

const FIXTURE_MODULES: String = "res://tests/fixtures/modules/valid"
const DRAFT: Dictionary = {"format": "boko.program", "schema_version": 1, "next_node_seq": 3, "variables": [], "functions": [],
		"main": [{"node_id": 1, "block": "move_forward"}, {"node_id": 2, "block": "turn_right"}]}

var game: GameManager = null
var routes: Array[Route] = []


static func services_for(root: String, clock: FakeClock, mem_log: MemoryLogSink, extra: Dictionary = {}) -> AppServices:
	var o: Dictionary = extra.duplicate()
	o["config"] = TestServices.default_config(root)
	o["clock"] = clock
	o["save_storage"] = FileSaveStorage.new(root, clock.sleep_ms)
	o["module_sources"] = [ResModuleSource.new(FIXTURE_MODULES)]
	o["real_catalogs"] = true
	o["log"] = mem_log
	if not o.has("platform"):
		var p := FakePlatform.new()
		p.preferred_locale = "ko"
		o["platform"] = p
	return TestServices.build(o)


## §6.1 화면 밖 단계(같은 순서)
static func boot(s: AppServices) -> SaveLoadResult:
	s.localization.load_core_catalogs()
	s.settings.load_or_default()
	s.settings.apply_all()
	s.modules.discover_all()
	return s.save.load_or_create()


## SceneManager 자리: 요청된 Route를 곧바로 "전환 끝"으로 보고한다(메서드 Callable 구독).
func attach(p_game: GameManager) -> void:
	game = p_game
	game.route_requested.connect(_on_route_requested)


func _on_route_requested(route: Route) -> void:
	routes.append(route)
	game.on_route_finished(route)


static func dispose(s: AppServices) -> void:
	s.dispose()
	if s.translation is GodotTranslationAdapter:
		(s.translation as GodotTranslationAdapter).clear()
	TranslationServer.set_locale("ko")
