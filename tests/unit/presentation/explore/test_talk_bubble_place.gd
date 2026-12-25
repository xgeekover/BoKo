extends GdUnitTestSuite
## (D-193 검토) 「E · 클릭 말하기」 말풍선의 자리: ① 친구마다 머리 바로 위(전에는 키와 상관없이 1.9 m — 머리에서 멀리 떨어져 떠 있었다) ② 위 막대 · 길 안내 카드를
## 덮거나 닿지 않고(겹치면 머리 옆으로) 화면 밖으로 나가지 않는다. 실물: 네 월드의 친구 정의 · RigFactory · NpcView · ExploreHud.prompt_spot. 대역: TestServices.

const VIEW := Vector2(1280.0, 720.0)
const SIZE := Vector2(260.0, 64.0)
const BAND := Rect2(0.0, 0.0, 1280.0, 88.0)
const TRACKER := Rect2(8.0, 96.0, 456.0, 104.0)


func test_every_friend_gets_the_bubble_right_above_the_head() -> void:
	var s: AppServices = TestServices.build({"real_catalogs": true, "real_assets": true, "config": TestServices.default_config("user://test/talk_bubble/"),
			"module_sources": [ResModuleSource.new("res://modules")]})
	s.localization.load_core_catalogs()
	s.settings.load_or_default()
	s.modules.discover_all()
	var friends: int = 0
	for w: RegisteredWorld in s.worlds.list_worlds():
		var factory: RigFactory = RigFactory.from_assets(s.assets, null, s.logger)
		factory.set_npc_looks(RigFactory.npc_looks_from(w.world.npcs))
		for def: NpcDefinition in w.world.npcs:
			var view := NpcView.new()
			view.npc_id = def.npc_id
			add_child(view)
			view.set_rig(factory.create_npc(def.npc_id))
			var top: float = 0.0
			for n: Node in view.get_rig().find_children("*", "MeshInstance3D", true, false):
				var mi := n as MeshInstance3D
				if mi.mesh != null and mi.is_visible_in_tree() and not mi.is_in_group(QualityPresets.BLOB_SHADOW_GROUP):
					top = maxf(top, (mi.global_transform * mi.get_aabb()).end.y)
			assert_float(top).override_failure_message(String(def.npc_id)).is_between(0.3, 2.0)
			assert_float(view.get_head_top()).override_failure_message(String(def.npc_id)).is_equal_approx(top, 0.08)
			assert_float(view.get_bubble_position().y - top).override_failure_message("%s: the bubble floats away from the head" % def.npc_id).is_between(0.05, 0.45)
			friends += 1
			view.free()
	assert_int(friends).is_greater_equal(10)
	(s.translation as GodotTranslationAdapter).clear()
	s.dispose()


func test_the_bubble_never_touches_the_top_bar_or_the_guide_card() -> void:
	var blocked: Array[Rect2] = [BAND, TRACKER]
	# 화면 한가운데 = 머리 위 그대로
	var mid: Vector2 = ExploreHud.prompt_spot(Vector2(640.0, 400.0), Vector2(640.0, 460.0), SIZE, VIEW, blocked)
	assert_vector(mid).is_equal(Vector2(510.0, 328.0))
	for head: Vector2 in [Vector2(480.0, 240.0), Vector2(300.0, 230.0), Vector2(120.0, 260.0), Vector2(900.0, 150.0), Vector2(1240.0, 300.0), Vector2(30.0, 420.0),
			Vector2(460.0, 190.0)]:
		var at: Vector2 = ExploreHud.prompt_spot(head, head + Vector2(0.0, 60.0), SIZE, VIEW, blocked)
		var mine := Rect2(at, SIZE)
		assert_bool(Rect2(Vector2.ZERO, VIEW).encloses(mine)).override_failure_message("%s → %s leaves the screen" % [head, mine]).is_true()
		for b: Rect2 in blocked:
			assert_bool(mine.intersects(b)).override_failure_message("head %s: bubble %s touches %s" % [head, mine, b]).is_false()
		assert_float(mine.get_center().distance_to(head)).override_failure_message("head %s: bubble %s is far away" % [head, mine]).is_less(300.0)
