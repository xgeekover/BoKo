extends GdUnitTestSuite
## HookHost 런타임 보안 시험(MODULE_SYSTEM §12.3 G — MT-095·096·098·099, P4-H). S-9(오류 수)·H-6(호출 시간 50/500 ms)·H-5(파사드 사용량 상한)·
## 컷신 60 s 제한. **실물**: 제품 HookHost·HubFacadeImpl·CutsceneFacadeImpl·WorldHubController·W1 허브 씬(modules/adventure_island — 실제 모듈을
##   ResModuleSource로 등록)·TestServices 조립(real_catalogs·real_assets). **대역**: FakeClock(TestServices 기본 — 가짜 시계, 훅이 그 시계를 앞으로
##   돌려 "오래 걸린 호출"을 흉내), 엔진 오류 수 = BokoLog.set_engine_error_counter(이 suite의 셈 — 훅이 늘려 "런타임 오류"를 흉내. 진짜 스크립트
##   오류는 GdUnit이 시험 실패로 잡으므로 내지 않는다), 훅 = 이 파일 안 내부 클래스(HookFakeLoader가 script_id로 돌려준다 — 로더 자체 시험은
##   tests/integration/hooks/test_module_script_loader.gd), 레지스트리의 W1 manifest scripts·hub.presentation_hook은 시험이 메모리에서 바꾼다.

const W1: StringName = &"adventure_island"
const HUB_SCENE: String = "res://presentation/explore/world_hub.tscn"
const W1_HUB: String = "res://modules/adventure_island/scenes/hub.tscn"


class HookFakeLoader extends ModuleScriptLoader:
	var hooks: Dictionary = {}
	var created: Array[StringName] = []

	func instantiate(_module_root: String, trust_level: StringName, decl: ModuleScriptDecl, expected_hook: StringName) -> ModuleScriptHook:
		if trust_level != &"builtin" or decl == null or decl.hook != expected_hook or not hooks.has(decl.script_id):
			return null
		created.append(decl.script_id)
		return hooks[decl.script_id] as ModuleScriptHook


class CountingHubHook extends HubPresentationHook:
	var entered: int = 0
	var exiting: int = 0
	var progress_changed: int = 0
	var errors_to_raise: int = 0
	var suite: Object = null
	var advance_ms: int = 0
	var clock: FakeClock = null

	func on_hub_entered(_hub: HubFacade, _progress: HubProgressView) -> void:
		entered += 1
		if errors_to_raise > 0 and suite != null:
			suite.call(&"raise_engine_errors", errors_to_raise)
		if advance_ms > 0 and clock != null:
			clock.advance(advance_ms)

	func on_progress_changed(_hub: HubFacade, _progress: HubProgressView) -> void:
		progress_changed += 1

	func on_hub_exiting() -> void:
		exiting += 1


class GreedyHubHook extends HubPresentationHook:
	var results: Dictionary = {}
	var ticks: int = 0
	var other: RefCounted = RefCounted.new()

	func on_hub_entered(hub: HubFacade, _progress: HubProgressView) -> void:
		results["lambda"] = hub.schedule(1.0, func() -> void: ticks += 100)
		results["foreign"] = hub.schedule(1.0, other.get_reference_count)
		results["bound"] = hub.schedule(1.0, _tick_n.bind(1))
		results["too_soon"] = hub.schedule(0.01, _tick)
		var ok: int = 0
		for i: int in range(33):
			if hub.schedule(1.0, _tick):
				ok += 1
		results["accepted"] = ok
		results["thirty_third"] = hub.schedule(1.0, _tick)
		var fx_ok: int = 0
		for i: int in range(17):
			if hub.spawn_effect(&"core.fx.sparkle", &"Fountain"):
				fx_ok += 1
		results["effects"] = fx_ok
		results["fx_bad_key"] = hub.spawn_effect(&"core.mesh.fountain", &"Fountain")
		var bubbles: int = 0
		for i: int in range(9):
			if hub.show_bubble(&"adventure_island.npc_lumi", "adventure_island.npc.npc_lumi.idle.1"):
				bubbles += 1
		results["bubbles"] = bubbles
		results["foreign_key"] = hub.show_bubble(&"adventure_island.npc_lumi", "core.ui.ok")

	func _tick() -> void:
		ticks += 1

	func _tick_n(n: int) -> void:
		ticks += n * 1000


## RA-02(P4-FS): 훅 생성(로더 instantiate — 실제 로더는 그 안에서 load()·new()를 부르고, new()가 멤버 초기화식을 돌린다)이 오래 걸리거나
## 엔진 오류를 내는 것을 흉내 — 가짜 시계를 앞으로 돌리거나 이 suite의 오류 수를 늘린다
class SlowCreateLoader extends HookFakeLoader:
	var clock: FakeClock = null
	var advance_ms: Dictionary = {}       # script_id → ms
	var suite: Object = null
	var errors: Dictionary = {}           # script_id → 오류 수

	func instantiate(module_root: String, trust_level: StringName, decl: ModuleScriptDecl, expected_hook: StringName) -> ModuleScriptHook:
		if decl != null and clock != null:
			clock.advance(int(advance_ms.get(decl.script_id, 0)))
		if decl != null and suite != null and int(errors.get(decl.script_id, 0)) > 0:
			suite.call(&"raise_engine_errors", int(errors[decl.script_id]))
		return super(module_root, trust_level, decl, expected_hook)


## R28(P4-FS): 1 s 예약 하나를 거는 허브 훅 — 트리 일시정지 동안의 시간이 훅 시간에서 빠지는지 본다
class PauseProbeHook extends HubPresentationHook:
	var fired: int = 0
	var scheduled: bool = false

	func on_hub_entered(hub: HubFacade, _progress: HubProgressView) -> void:
		scheduled = hub.schedule(1.0, _tick)

	func _tick() -> void:
		fired += 1


class StuckCutscene extends CutsceneHook:
	var played: int = 0
	var late_calls: int = 0
	var facade: CutsceneFacade = null

	func play(cutscene: CutsceneFacade, _context: CutsceneContext) -> void:
		played += 1
		facade = cutscene
		cutscene.show_line(&"narrator", "adventure_island.cutscene.opening.1")
		cutscene.schedule(70.0, _late)

	func _late() -> void:
		late_calls += 1


var _clock: FakeClock = null
var _sink: MemoryLogSink = null
var _services: AppServices = null
var _engine_errors: int = 0
var _hubs: Array[Node] = []


func before_test() -> void:
	_clock = FakeClock.new()
	_sink = MemoryLogSink.new()
	_engine_errors = 0
	_services = TestServices.build({"real_catalogs": true, "real_assets": true, "clock": _clock, "log": _sink,
			"config": TestServices.default_config("user://test/hook_host/"),
			"module_sources": [ResModuleSource.new("res://modules")]})
	_services.logger.set_engine_error_counter(_error_count)
	_services.localization.load_core_catalogs()
	_services.settings.load_or_default()
	_services.modules.discover_all()
	_services.save.load_or_create()
	assert_bool(_services.worlds.has_world(W1)).override_failure_message("W1 not registered").is_true()


func after_test() -> void:
	get_tree().paused = false   # R28 시험이 단언 도중 끝나도 다음 시험이 멈춘 트리에서 돌지 않게
	for h: Node in _hubs:
		if is_instance_valid(h):
			if h.has_method("teardown"):
				h.call("teardown")
			h.queue_free()
	_hubs.clear()
	await get_tree().process_frame
	if _sink != null:
		assert_array(_sink.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(
				_sink.unconsumed_errors())).is_empty()
	if _services != null:
		(_services.translation as GodotTranslationAdapter).clear()   # DT-6
		_services.dispose()


func _error_count() -> int:
	return _engine_errors


## 훅이 부른다 — "엔진 오류가 났다"(Logger 오류 수 증가)를 흉내
func raise_engine_errors(n: int) -> void:
	_engine_errors += n


func _declare(script_id: StringName, hook: StringName) -> void:
	var rw: RegisteredWorld = _services.worlds.get_world(W1)
	var decl: ModuleScriptDecl = ModuleScriptDecl.from_dict({"script_id": String(script_id), "hook": String(hook),
			"path": "scripts/%s.gd" % String(script_id)}).value
	rw.manifest.scripts.append(decl)


func _host(loader: ModuleScriptLoader) -> HookHost:
	var host := HookHost.new()
	host.setup(_services, loader)
	add_child(host)
	_hubs.append(host)
	return host


func _hub(host: HookHost) -> WorldHubController:
	var hub: WorldHubController = (load(HUB_SCENE) as PackedScene).instantiate() as WorldHubController
	hub.setup(_services, {"world_id": W1, "hook_host": host, "content_scene": load(W1_HUB) as PackedScene})
	add_child(hub)
	_hubs.append(hub)
	return hub


func _bare_root() -> Node3D:
	var root := Node3D.new()
	root.name = "HubScene"
	for n: String in ["PlayerSpawn", "Fountain", "NpcLumi"]:
		var m := Marker3D.new()
		m.name = n
		root.add_child(m)
	add_child(root)
	_hubs.append(root)
	return root


## @test-id MT-095
func test_hook_runtime_error_disables_hook_for_the_run_and_hub_stays_normal() -> void:
	_services.progression.mark_world_entered(W1)   # 오프닝 컷신은 이 시험 대상이 아님
	var loader := HookFakeLoader.new()
	var broken := CountingHubHook.new()
	broken.suite = self
	broken.errors_to_raise = 2
	loader.hooks[&"broken_hub"] = broken
	_declare(&"broken_hub", &"hub_presentation")
	_services.worlds.get_world(W1).world.hub_presentation_hook = &"broken_hub"
	var host: HookHost = _host(loader)
	var hub: WorldHubController = _hub(host)
	await get_tree().process_frame
	# 훅은 한 번 불렸고, 오류 수가 늘어 HOOK_RUNTIME_ERROR — 그 훅만 꺼짐(모듈은 그대로 등록)
	assert_int(broken.entered).is_equal(1)
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"module", &"HOOK_RUNTIME_ERROR")).is_equal(1)
	assert_bool(host.is_script_disabled(W1, &"broken_hub")).is_true()
	assert_bool(_services.modules.is_available(W1)).is_true()
	var rec: ModuleRecord = _services.modules.get_record(W1)
	var codes: Array[StringName] = []
	for i: ModuleIssue in rec.issues:
		codes.append(i.code)
	assert_array(codes).contains([&"HOOK_RUNTIME_ERROR"])
	# 허브는 정상: 플레이어 · world.json NPC 3 · 게시판 · 정거장 · 소품
	assert_object(hub.get_player()).is_not_null()
	assert_int(hub.get_npc_ids().size()).is_equal(3)
	assert_object(hub.get_board()).is_not_null()
	assert_object(hub.get_gate()).is_not_null()
	assert_int(int(hub.get_props_report().get("placed", 0))).is_equal(28)
	# 이후 같은 실행: 허브를 떠났다 다시 들어와도 호출 0(on_hub_exiting도 부르지 않음 — 꺼진 훅)
	hub.teardown()
	assert_int(broken.exiting).is_equal(0)
	var hub2: WorldHubController = _hub(host)
	await get_tree().process_frame
	assert_int(broken.entered).is_equal(1)
	assert_int(loader.created.size()).is_equal(1)
	assert_object(hub2.get_player()).is_not_null()


## @test-id MT-096
func test_cutscene_without_finish_times_out_at_60s_and_flow_continues() -> void:
	var loader := HookFakeLoader.new()
	var stuck := StuckCutscene.new()
	loader.hooks[&"stuck"] = stuck
	_declare(&"stuck", &"cutscene")
	var host: HookHost = _host(loader)
	host.run_hub_entered(_services.worlds.get_world(W1).world, _bare_root())
	var finished: Array = []
	host.cutscene_finished.connect(func(sid: StringName, skipped: bool) -> void: finished.append([sid, skipped]))
	var ctx := CutsceneContext.new()
	ctx.trigger = &"world_intro"
	host.run_cutscene(_services.worlds.get_world(W1).world, &"stuck", ctx)
	assert_int(stuck.played).is_equal(1)
	assert_bool(host.is_cutscene_playing()).is_true()
	_clock.advance(59000)
	host.tick()
	assert_bool(host.is_cutscene_playing()).is_true()
	assert_array(finished).is_empty()
	_clock.advance(1000)
	host.tick()
	# 60 s — HOOK_TIMEOUT · 강제 종료 · cutscene_finished(id, false)로 흐름 계속
	assert_bool(host.is_cutscene_playing()).is_false()
	assert_array(finished).is_equal([[&"stuck", false]])
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"module", &"HOOK_TIMEOUT")).is_equal(1)
	assert_bool(host.is_script_disabled(W1, &"stuck")).is_true()
	# 예약(70 s)은 취소됐다 — 더 흘러도 부르지 않는다. 파사드는 무효
	_clock.advance(20000)
	host.tick()
	assert_int(stuck.late_calls).is_equal(0)
	assert_bool(stuck.facade.is_valid()).is_false()
	assert_bool(stuck.facade.show_line(&"narrator", "adventure_island.cutscene.opening.2")).is_false()


## @test-id MT-098
func test_facade_rejects_foreign_callables_and_33rd_schedule() -> void:
	_services.progression.mark_world_entered(W1)
	var loader := HookFakeLoader.new()
	var greedy := GreedyHubHook.new()
	loader.hooks[&"greedy"] = greedy
	_declare(&"greedy", &"hub_presentation")
	_services.worlds.get_world(W1).world.hub_presentation_hook = &"greedy"
	var host: HookHost = _host(loader)
	_hub(host)   # 실제 W1 허브 — 진입 때 on_hub_entered(마커 Fountain·NPC 루미가 있다)
	var r: Dictionary = greedy.results
	# 남의 Callable(람다·남의 객체·bind)·최소 간격 미만 거부
	assert_bool(bool(r["lambda"])).is_false()
	assert_bool(bool(r["foreign"])).is_false()
	assert_bool(bool(r["bound"])).is_false()
	assert_bool(bool(r["too_soon"])).is_false()
	# 예약 대기 32 상한 — 33번째부터 거부
	assert_int(int(r["accepted"])).is_equal(32)
	assert_bool(bool(r["thirty_third"])).is_false()
	# 효과 동시 16 · 말풍선 대기열 8 · core.fx.* 밖 키 · 이 모듈 밖 문장 키
	assert_int(int(r["effects"])).is_equal(16)
	assert_bool(bool(r["fx_bad_key"])).is_false()
	assert_int(int(r["bubbles"])).is_equal(8)
	assert_bool(bool(r["foreign_key"])).is_false()
	# 거부마다 HOOK_FACADE_REJECTED 경고(4 + 1 + 1 + 1 + 1 + 1 + 1 = 10)
	assert_int(_sink.consume(BokoLog.Level.WARN, &"module", &"HOOK_FACADE_REJECTED")).is_equal(10)
	# 받아들인 32개만 1 s 뒤 불린다(람다는 한 번도 안 불림 — ticks < 100)
	_clock.advance(1000)
	host.tick()
	assert_int(greedy.ticks).is_equal(32)
	assert_bool(host.is_script_disabled(W1, &"greedy")).is_false()


## @test-id MT-099
func test_hook_call_over_500ms_warns_then_disables_hook() -> void:
	var loader := HookFakeLoader.new()
	var slow := CountingHubHook.new()
	slow.clock = _clock
	slow.advance_ms = 600
	loader.hooks[&"slow_hub"] = slow
	var mild := CountingHubHook.new()
	mild.clock = _clock
	mild.advance_ms = 60
	loader.hooks[&"mild_hub"] = mild
	_declare(&"slow_hub", &"hub_presentation")
	_declare(&"mild_hub", &"hub_presentation")
	var world: WorldDefinition = _services.worlds.get_world(W1).world
	var host: HookHost = _host(loader)
	# 60 ms = 경고만(훅은 계속)
	world.hub_presentation_hook = &"mild_hub"
	host.run_hub_entered(world, _bare_root())
	assert_int(_sink.consume_message(BokoLog.Level.WARN, &"module", "hook call slow")).is_equal(1)
	assert_bool(host.is_script_disabled(W1, &"mild_hub")).is_false()
	host.release_all()
	assert_int(mild.exiting).is_equal(1)
	# 600 ms(가짜 시계) = 경고 후 끔(HOOK_TIMEOUT) — 이후 호출 0
	world.hub_presentation_hook = &"slow_hub"
	host.run_hub_entered(world, _bare_root())
	assert_int(slow.entered).is_equal(1)
	assert_int(_sink.consume_message(BokoLog.Level.WARN, &"module", "hook call slow")).is_equal(1)
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"module", &"HOOK_TIMEOUT")).is_equal(1)
	assert_bool(host.is_script_disabled(W1, &"slow_hub")).is_true()
	host.release_all()
	host.run_hub_entered(world, _bare_root())
	assert_int(slow.entered).is_equal(1)
	assert_int(slow.exiting).is_equal(0)
	var calls: Array[Dictionary] = host.get_call_log()
	assert_int(int(calls[calls.size() - 1]["ms"])).is_equal(600)


## RA-02(P4-FS — R-α 실측: 멤버 초기화식 1,841 ms 멈춤이 경고·HOOK_TIMEOUT 없이 지나감): 훅 **생성**(로더 instantiate — load()·new()·멤버
## 초기화식)도 훅 메서드와 같은 시간·오류 계측(H-6 50/500 ms · S-9) 안에서. 넘으면 그 훅을 이번 실행 동안 끄고 훅 메서드는 부르지 않는다.
## (같은 묶음의 S-4 규칙 "멤버 초기화식 = 상수 식만"은 tests/module/test_security.gd 의 bypass_member_init_* 견본)
func test_hook_creation_runs_inside_the_time_and_error_guard() -> void:
	_services.progression.mark_world_entered(W1)
	var loader := SlowCreateLoader.new()
	loader.clock = _clock
	loader.suite = self
	var slow := CountingHubHook.new()
	var broken := CountingHubHook.new()
	var mild := CountingHubHook.new()
	loader.hooks[&"slow_create"] = slow
	loader.hooks[&"broken_create"] = broken
	loader.hooks[&"mild_create"] = mild
	loader.advance_ms[&"slow_create"] = 600
	loader.advance_ms[&"mild_create"] = 60
	loader.errors[&"broken_create"] = 2
	for sid: StringName in [&"slow_create", &"broken_create", &"mild_create"]:
		_declare(sid, &"hub_presentation")
	var world: WorldDefinition = _services.worlds.get_world(W1).world
	var host: HookHost = _host(loader)
	# 생성에 600 ms(가짜 시계) → HOOK_TIMEOUT · 끔 · on_hub_entered 0
	world.hub_presentation_hook = &"slow_create"
	host.run_hub_entered(world, _bare_root())
	assert_int(slow.entered).override_failure_message("a hook that took 600 ms to create must not be called").is_equal(0)
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"module", &"HOOK_TIMEOUT")).is_equal(1)
	assert_bool(host.is_script_disabled(W1, &"slow_create")).is_true()
	_sink.consume_message(BokoLog.Level.WARN, &"module", "hook call slow")
	# 생성 중 엔진 오류 2 → HOOK_RUNTIME_ERROR · 끔
	world.hub_presentation_hook = &"broken_create"
	host.run_hub_entered(world, _bare_root())
	assert_int(broken.entered).is_equal(0)
	assert_int(_sink.consume(BokoLog.Level.ERROR, &"module", &"HOOK_RUNTIME_ERROR")).is_equal(1)
	assert_bool(host.is_script_disabled(W1, &"broken_create")).is_true()
	# 60 ms = 경고만(훅은 만들어지고 불린다)
	world.hub_presentation_hook = &"mild_create"
	host.run_hub_entered(world, _bare_root())
	assert_int(mild.entered).is_equal(1)
	assert_int(_sink.consume_message(BokoLog.Level.WARN, &"module", "hook call slow")).is_equal(1)
	assert_bool(host.is_script_disabled(W1, &"mild_create")).is_false()
	# 끈 훅은 다음 허브(새 HookHost — 실행 범위 상태)에서도 다시 만들지 않는다
	var made_before: int = loader.created.size()
	var host2: HookHost = _host(loader)
	world.hub_presentation_hook = &"slow_create"
	host2.run_hub_entered(world, _bare_root())
	assert_int(loader.created.size()).is_equal(made_before)
	assert_int(slow.entered).is_equal(0)
	assert_bool(_services.modules.is_available(W1)).override_failure_message("the module itself stays available").is_true()
	_sink.consume(BokoLog.Level.WARN, &"module")


## R28(R-β 변이 — P4-FS 몫, 살아남았던 것): HookHost 시간 = 시계 − 트리 일시정지 동안(NOTIFICATION_PAUSED/UNPAUSED — SceneTree.paused 쓰기와 같은
## 호출 안에서 동기). 실제 트리 일시정지 3 s(가짜 시계) 뒤 풀림 → get_hook_now_msec()가 3 s 늘지 않고, 1 s 예약은 일시정지 동안·풀린 직후 돌지
## 않으며, 일시정지 밖에서 남은 0.5 s가 흐른 뒤에야 돈다(일시정지 중 예약·컷신 60 s가 흐르지 않음 — MODULE_SYSTEM §6.2)
func test_tree_pause_time_is_not_hook_time() -> void:
	_services.progression.mark_world_entered(W1)
	var loader := HookFakeLoader.new()
	var hook := PauseProbeHook.new()
	loader.hooks[&"pause_hub"] = hook
	_declare(&"pause_hub", &"hub_presentation")
	var world: WorldDefinition = _services.worlds.get_world(W1).world
	world.hub_presentation_hook = &"pause_hub"
	var host: HookHost = _host(loader)
	host.run_hub_entered(world, _bare_root())
	assert_bool(hook.scheduled).is_true()
	_clock.advance(500)
	host.tick()
	assert_int(hook.fired).is_equal(0)
	var before: int = host.get_hook_now_msec()
	get_tree().paused = true
	_clock.advance(3000)
	host.tick()                                   # 일시정지 중(_process는 돌지 않지만 직접 불러도) 훅 시간은 멈춰 있다
	var during: int = host.get_hook_now_msec()
	get_tree().paused = false
	var after: int = host.get_hook_now_msec()
	assert_int(during).override_failure_message("hook time must stand still while the tree is paused").is_equal(before)
	assert_int(after).override_failure_message("the 3 s pause must not flow into hook time after unpausing").is_equal(before)
	assert_int(hook.fired).override_failure_message("a 1 s schedule must not fire during the pause").is_equal(0)
	host.tick()
	assert_int(hook.fired).override_failure_message("only 0.5 s of hook time has passed after unpausing").is_equal(0)
	_clock.advance(500)
	host.tick()
	assert_int(hook.fired).is_equal(1)
