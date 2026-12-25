extends GdUnitTestSuite
## (D-193 검토) **꾸미기 목록 그림 = 입는 3D 물건.** 손으로 그린 버섯 모자 그림은 분홍 갓에 흰 점이었는데, 3D 모자는 닮을 위험 때문에(Core 0.2.2 — RB-08) 이끼 갓으로 바뀐 뒤였다.
## 이제 그림은 물건에서 굽는다(tests/unit/presentation/procedural/preview/bake_cosmetic_pictures.gd). 물건을 바꾸고 다시 굽지 않으면 여기서 실패한다 — 견주는 값 = 삼각형 수 · 상자 크기 · 평균 색.
## 실물: 카탈로그 · 모듈 world.json · RigFactory가 만든 꾸미기 메시 · PNG 파일. 대역 없음.

const Bake := preload("res://tests/unit/presentation/procedural/preview/bake_cosmetic_pictures.gd")
const HINT: String = "%s: %s — bake again (tests/unit/presentation/procedural/preview/bake_cosmetic_pictures.gd)"


func test_every_cosmetic_has_a_picture_of_the_real_item() -> void:
	var record: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Bake.RECORD)) as Dictionary
	var factory: RigFactory = RigFactory.from_key_table(Bake._key_table(), ProceduralAssetLibrary.new())
	var items: Array[Dictionary] = Bake.list_items()
	assert_int(items.size()).is_greater_equal(23)
	for item: Dictionary in items:
		var id: String = String(item["id"])
		var path: String = String(item["picture"])
		assert_bool(ResourceLoader.exists(path)).override_failure_message(HINT % [id, "no picture"]).is_true()
		assert_bool(record.has(id)).override_failure_message(HINT % [id, "never baked"]).is_true()
		if not record.has(id):
			continue
		var tex := load(path) as Texture2D
		assert_vector(tex.get_size()).is_equal(Vector2(128.0, 128.0))
		var rig := factory.create(&"core.rig.boko", {StringName(item["slot"]): item["visual"]}) as ProceduralRig
		var now: Array = Bake.fingerprint(rig, StringName(item["slot"]))
		rig.free()
		var baked: Array = (record[id] as Dictionary)["of"] as Array
		for k: int in range(now.size()):
			assert_float(float(now[k])).override_failure_message(HINT % [id, "the item changed (%s → %s)" % [baked, now]]).is_equal_approx(float(baked[k]), 0.02 if k > 0 else 0.5)


## 바탕이 비어 있고(원 표 위에 놓인다) 가장자리에 잉크 테두리가 있다 — 흰 바탕 · 고대비에서도 흰 헬멧이 보인다
func test_pictures_are_cut_out_with_an_ink_outline() -> void:
	for item: Dictionary in Bake.list_items():
		var img := Image.load_from_file(ProjectSettings.globalize_path(String(item["picture"])))
		assert_float(img.get_pixel(0, 0).a).is_equal(0.0)
		var ink: int = 0
		var edge: int = 0
		for y: int in range(img.get_height()):
			for x: int in range(img.get_width()):                    # 왼쪽에서 처음 만나는 짙은 칸 = 테두리
				var c: Color = img.get_pixel(x, y)
				if c.a > 0.95:
					edge += 1
					ink += 1 if c.get_luminance() < 0.35 else 0
					break
		assert_int(edge).override_failure_message("%s is empty" % item["id"]).is_greater(20)
		assert_float(float(ink) / float(edge)).override_failure_message("%s has no outline" % item["id"]).is_greater(0.9)
