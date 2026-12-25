extends GdUnitTestSuite
## (D-193 검토) 조각 타일의 그림: 네모난 하늘색 조각에 깃발이 잘려 있었다 → 바탕을 비우고 물건을 통째로 담는다. 실물 = StudioPieceSheet(판과 같은 3D 조각 · 편집 카메라).
## 대역 = TestServices. (그림의 화소는 창 없는 실행에서 볼 수 없다 — 잘라 내는 자리와 물건의 크기를 잰다)

const PX: float = 64.0


func test_pictures_are_cut_out_and_hold_the_whole_piece() -> void:
	var s: AppServices = TestServices.build({"real_catalogs": true, "real_assets": true, "config": TestServices.default_config("user://test/piece_pictures/")})
	s.settings.load_or_default()
	s.save.load_or_create()
	var sheet := StudioPieceSheet.new()
	sheet.setup(s)
	add_child(sheet)
	sheet.draw_at(PX)
	assert_bool(sheet.transparent_bg).is_true()
	assert_int((sheet._scene.get_node(^"World") as WorldEnvironment).environment.background_mode).is_equal(Environment.BG_CLEAR_COLOR)
	var checked: int = 0
	for i: int in range(sheet._order.size()):
		var piece: StringName = sheet._order[i]
		var cell := Vector3(float(StudioPieceSheet._cell_of(i).x), 0.0, float(StudioPieceSheet._cell_of(i).y))
		var region: Rect2 = (sheet.picture(piece) as AtlasTexture).region
		for n: Node in sheet._scene.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi.mesh == null or mi.mesh.get_aabb().size == Vector3.ZERO or not mi.is_visible_in_tree() or mi.is_in_group(QualityPresets.BLOB_SHADOW_GROUP) \
					or String(mi.name) == "FacingArrow":                      # 앞 칸을 가리키는 화살표는 조각이 아니다(그림에 넣지 않는다)
				continue
			var box: AABB = mi.global_transform * mi.get_aabb()
			var off: Vector3 = box.get_center() - cell
			if absf(off.x) > 0.8 or absf(off.z) > 0.8 or box.get_longest_axis_size() > 1.6:
				continue
			var shown := Rect2(sheet._projection.point(box.get_center()), Vector2.ZERO)
			for k: int in range(8):
				shown = shown.expand(sheet._projection.point(box.get_endpoint(k)))
			assert_float(shown.intersection(region).get_area() / maxf(shown.get_area(), 0.01)).override_failure_message("%s: %s is cut (%s outside %s)" % [piece,
					mi.get_path(), shown, region]).is_greater(0.93)
			checked += 1
	assert_int(checked).is_greater(12)
	sheet.free()
	(s.translation as GodotTranslationAdapter).clear()
	s.dispose()
