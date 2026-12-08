extends GdUnitTestSuite
## HookHost 수명 — P4-G CR-G2(P4-H — 계획 ID 없음): SceneManager가 허브마다 HookHost를 새로 만들어 args `hook_host`로 넘기고, 떠날 때(S2) 허브
## teardown 뒤 `release_all()`을 또 부른다. ① 허브가 setup 안에서 한 번만 붙인다(부모가 있으면 다시 붙이지 않음) ② `release_all()` 두 번 = 두 번째는
## 아무것도 하지 않음 ③ 허브마다 새 HookHost여도 "이번 실행 동안 다시 시도하지 않음"(끈 훅)이 이어진다(실행 범위 상태 = AppServices 메타).
## **실물**: HookHost·WorldHubController·모험섬 허브 씬·모듈 등록. **대역**: TestServices(FakeClock·MemoryLogSink) · 엔진 오류 수 = suite의 셈 ·
## 훅 = 내부 클래스(가짜 로더가 script_id로 돌려줌) · 레지스트리의 manifest scripts·허브 훅 칸을 메모리에서 바꿈.

const W1: StringName = &"adventure_island"
const HUB_SCENE: String = "res://presentation/explore/world_hub.tscn"
const W1_HUB: String = "res://modules/adventure_island/scenes/hub.tscn"


class CountingLoader extends ModuleScriptLoader:
	var hooks: Dictionary = {}
	var created: int = 0

	func instantiate(_root: String, _trust: StringName, decl: ModuleScriptDecl, expected_hook: StringName) -> ModuleScriptHook:
		if decl == null or decl.hook != expected_hook or not hooks.has(decl.script_id):
			return null
		created += 1
		return hooks[decl.script_id] as ModuleScriptHook


class HubHook extends HubPresentationHook:
	var entered: int = 0
	var exiting: int = 0
	var raise: int = 0
	var suite: Object = null

	func on_hub_entered(_hub: HubFacade, _progress: HubProgressView) -> void:
		entered += 1
		if raise > 0 and suite != null:
			suite.call(&"raise_engine_errors", raise)

	func on_hub_exiting() -> void:
		exiting += 1


var _sink: MemoryLogSink = null
var _services: AppServices = null
var _errors: int = 0
var _nodes: Array[Node] = []


func before_test() -> void:
	_sink = MemoryLogSink.new()
	_errors = 0
	_services = TestServices.build({"real_catalogs": true, "real_assets": true, "log": _sink,
			"config": TestServices.default_config("user://test/hook_lifecycle/"),
			"module_sources": [ResModuleSource.new("res://modules")]})
	_services.logger.set_engine_error_counter(_error_count)
	_services.localization.load_core_catalogs()
	_services.settings.load_or_default()
	_services.modules.discover_all()
	_services.save.load_or_create()
	_services.progression.mark_world_entered(W1)


func after_test() -> void:
	for n: Node in _nodes:
		if is_instance_valid(n):
			if n is WorldHubController:
				(n as WorldHubController).teardown()
			n.queue_free()
	_nodes.clear()
	await get_tree().process_frame
	assert_array(_sink.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_sink.unconsumed_errors())) \
			.is_empty()
	(_services.translation as GodotTranslationAdapter).clear()   # DT-6
	_services.dispose()


func _error_count() -> int:
	return _errors


func raise_engine_errors(n: int) -> void:
	_errors += n


func _declare_hub_hook(script_id: StringName) -> void:
	var rw: RegisteredWorld = _services.worlds.get_world(W1)
	rw.manifest.scripts.append(ModuleScriptDecl.from_dict({"script_id": String(script_id), "hook": "hub_presentation",
			"path": "scripts/%s.gd" % String(script_id)}).value)
	rw.world.hub_presentation_hook = script_id


func _new_host(loader: ModuleScriptLoader) -> HookHost:
	var host := HookHost.new()
	host.setup(_services, loader)
	return host


func test_hub_adopts_the_given_hook_host_once_inside_setup() -> void:
	var host: HookHost = _new_host(CountingLoader.new())
	var hub: WorldHubController = (load(HUB_SCENE) as PackedScene).instantiate() as WorldHubController
	hub.setup(_services, {"world_id": W1, "hook_host": host, "content_scene": load(W1_HUB) as PackedScene})
	_nodes.append(hub)
	assert_object(host.get_parent()).is_same(hub)              # setup 안에서 붙였다(트리에 붙기 전)
	assert_str(String(host.name)).is_equal("HookHost")
	# SceneManager 쪽 규칙 흉내: 부모가 없을 때만 붙인다 → 이미 있으니 붙이지 않음
	if host.get_parent() == null:
		hub.add_child(host)
	add_child(hub)
	await get_tree().process_frame
	await get_tree().process_frame
	var hosts: Array[Node] = hub.find_children("*", "HookHost", false, false)
	assert_int(hosts.size()).is_equal(1)
	assert_object(hub.get_hook_host()).is_same(host)


func test_release_all_twice_is_safe_and_second_call_does_nothing() -> void:
	var loader := CountingLoader.new()
	var hook := HubHook.new()
	loader.hooks[&"hub_demo"] = hook
	_declare_hub_hook(&"hub_demo")
	var host: HookHost = _new_host(loader)
	var hub: WorldHubController = (load(HUB_SCENE) as PackedScene).instantiate() as WorldHubController
	hub.setup(_services, {"world_id": W1, "hook_host": host, "content_scene": load(W1_HUB) as PackedScene})
	add_child(hub)
	_nodes.append(hub)
	await get_tree().process_frame
	assert_int(hook.entered).is_equal(1)
	hub.teardown()                 # 허브 teardown — release_all 1
	assert_int(hook.exiting).is_equal(1)
	assert_bool(host.is_released()).is_true()
	host.release_all()             # SceneManager S2 — 2
	host.release_all()             # 또 — 3
	assert_int(hook.exiting).is_equal(1)
	assert_int(loader.created).is_equal(1)


func test_new_hook_host_per_hub_keeps_disabled_hooks_for_the_run() -> void:
	var loader := CountingLoader.new()
	var broken := HubHook.new()
	broken.suite = self
	broken.raise = 1
	loader.hooks[&"broken_hub"] = broken
	_declare_hub_hook(&"broken_hub")
	var world: WorldDefinition = _services.worlds.get_world(W1).world
	var root := Node3D.new()
	add_child(root)
	_nodes.append(root)
	var first: HookHost = _new_host(loader)
	_nodes.append(first)
	first.run_hub_entered(world, root)
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"module", &"HOOK_RUNTIME_ERROR")).is_equal(1)
	first.release_all()
	# 다음 허브 — SceneManager가 새로 만든 HookHost(같은 services)
	var second: HookHost = _new_host(loader)
	_nodes.append(second)
	assert_bool(second.is_script_disabled(W1, &"broken_hub")).is_true()
	second.run_hub_entered(world, root)
	assert_int(broken.entered).is_equal(1)
	assert_int(loader.created).is_equal(1)
