# expect: ok
extends HubPresentationHook

const SPARK: StringName = &"core.fx.sparkle"

var _hub: HubFacade
var _ticks: int = 0


func on_hub_entered(hub: HubFacade, progress: HubProgressView) -> void:
	_hub = hub
	if hub.has_marker(&"MapTower"):
		hub.spawn_effect(SPARK, &"MapTower")
	hub.set_marker_visible(&"BrokenBridge", not progress.world_completed)
	hub.play_scene_animation(&"Windmill", &"spin")
	hub.play_sfx(&"core.sfx.chime")
	hub.show_bubble(&"lumi", "hook_demo.npc.lumi.hello", {"count": progress.stages_completed})
	var spawn: Vector3 = hub.get_marker_position(&"PlayerSpawn")
	if spawn.length() > 100.0:
		return
	hub.schedule(0.5, _on_tick)


func on_hub_exiting() -> void:
	_hub = null


func _on_tick() -> void:
	_ticks += 1
	if _hub != null and _hub.is_valid() and _ticks < 3:
		_hub.schedule(0.5, _on_tick)
