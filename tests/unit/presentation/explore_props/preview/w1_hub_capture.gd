extends SceneTree
## [개발용 화면 확인 — 테스트 suite 아님, 게임 빌드에 안 들어감(tests/**)] P4-H: 실제 모험섬 모듈 허브(WorldHubController + 탐험 HUD)와 오프닝 컷신을
## 실제 창(Compatibility 렌더러)으로 그려 build/evidence/P4/hub_h/*.png로 저장한다(사람 확인 대기 — 아트·연출 리뷰). 창 모드로만 의미가 있다.
## 실행: godot --path . --resolution 1280x720 -s res://tests/unit/presentation/explore_props/preview/w1_hub_capture.gd
## 장면: 오프닝 6장면(가짜 시계로 장면 시작까지 흘리고 실제 프레임으로 카메라 이동을 기다림) → 끝난 뒤 허브(HUD·루미 !·길 안내) →
##   루미 대화 상자 → 모든 미션을 끝낸 진행으로 다시 들어온 허브(허브 변화 — 위에서). 조립 = TestServices(실제 카탈로그·자산·모듈, 가짜 시계·메모리 저장).

const OUT_DIR: String = "res://build/evidence/P4/hub_h"
const SIZE: Vector2i = Vector2i(1280, 720)
const W1: StringName = &"adventure_island"
const HUB_SCENE: String = "res://presentation/explore/world_hub.tscn"
const W1_HUB: String = "res://modules/adventure_island/scenes/hub.tscn"
const HUD_SCENE: String = "res://presentation/hud/explore_hud.tscn"
## 오프닝 장면 시작 시각(ms — opening_cutscene.gd 사슬: 5.5 · 5.5 · 5.5 · 0.5 · 5.0 · 5.5)
const SCENE_MS: Array[int] = [0, 5500, 11000, 17000, 22000, 27500]

var _services: AppServices = null
var _clock: FakeClock = null
var _hub: WorldHubController = null
var _hud: ExploreHud = null
var _layer: CanvasLayer = null
var _steps: Array[Callable] = []
var _wait: float = -1.0
var _spent: int = 0
var _name: String = ""


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	root.size = SIZE
	_clock = FakeClock.new()
	_services = TestServices.build({"real_catalogs": true, "real_assets": true, "clock": _clock,
			"config": TestServices.default_config("user://dev/w1_hub_capture/"),
			"module_sources": [ResModuleSource.new("res://modules")]})
	_services.localization.load_core_catalogs()
	_services.settings.load_or_default()
	_services.settings.set_value(&"display", &"quality", &"high")
	_services.modules.discover_all()
	_services.save.load_or_create()
	_services.localization.set_locale("ko")
	_layer = CanvasLayer.new()
	_layer.layer = 10
	root.add_child.call_deferred(_layer)
	_open_hub()
	_steps.append(_settle)
	for i: int in range(SCENE_MS.size()):
		_steps.append(_scene.bind(i))
	_steps.append(_after_opening)
	_steps.append(_dialogue)
	_steps.append(_changed_hub)
	_steps.append(_changed_hub_wide)


func _open_hub() -> void:
	_hub = (load(HUB_SCENE) as PackedScene).instantiate() as WorldHubController
	_hub.setup(_services, {"world_id": W1, "content_scene": load(W1_HUB) as PackedScene})
	root.add_child.call_deferred(_hub)
	_hud = (load(HUD_SCENE) as PackedScene).instantiate() as ExploreHud
	_hud.setup(_services, {"world_id": W1})
	_hud.theme = ThemeFactory.build(ThemeOptions.for_text_size("normal"))   # UIManager 없이 — 같은 Theme 공장
	_layer.add_child.call_deferred(_hud)


func _process(delta: float) -> bool:
	if _wait >= 0.0:
		_wait -= delta
		if _wait < 0.0:
			_shot()
		return false
	if _steps.is_empty():
		return true
	var step: Callable = _steps.pop_front()
	step.call()
	return false


func _shot() -> void:
	if _name == "":
		return
	var img: Image = root.get_texture().get_image()
	img.save_png(OUT_DIR + "/" + _name + ".png")
	print("shot ", _name)


## 실제 시간(초)만큼 기다린 뒤 찍는다(카메라 이동·타자 효과·페이드가 실제 시간으로 돈다)
func _go(shot_name: String, seconds: float) -> void:
	_name = shot_name
	_wait = seconds


func _advance_to(ms: int) -> void:
	var host: HookHost = _hub.get_hook_host()
	while _spent < ms:
		_clock.advance(250)
		_spent += 250
		host.tick()


func _settle() -> void:
	_go("", 0.5)


func _scene(i: int) -> void:
	_advance_to(SCENE_MS[i] + 50)
	_go("opening_%d" % (i + 1), 3.2)


func _after_opening() -> void:
	_hub.get_hook_host().skip_cutscene()
	_go("hub_after_opening", 1.0)


func _dialogue() -> void:
	_hub.hide_guide()
	_hub.talk_to(&"adventure_island.npc_lumi")
	_go("dialogue_lumi", 2.5)


func _changed_hub() -> void:
	var data: SaveData = _services.save.get_data()
	for m: String in ["m01", "m02", "m03", "m04", "m05"]:
		data.missions["adventure_island." + m] = {"state": "completed"}
	data.stages["adventure_island.s10"] = {"completed": true}
	_hub.teardown()
	_hub.queue_free()
	_hud.queue_free()
	_open_hub()
	_go("hub_changed_spawn", 1.5)


func _changed_hub_wide() -> void:
	var cam: CameraController = _hub.get_camera_controller()
	cam.move_to(Vector3(-6.0, 26.0, 30.0), Vector3(-4.0, 0.0, -6.0), 0.0)
	_go("hub_changed_wide", 1.0)
