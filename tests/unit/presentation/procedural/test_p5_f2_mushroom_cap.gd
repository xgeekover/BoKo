extends GdUnitTestSuite
## (Core PATCH 0.2.2 — P5-F2, 계획 ID 없음 · R-β RB-08 · Queen D-103 ⑤ · Q-F2-4 월드 모자도) 포리·소리 버섯 갓 `core.mesh.acc_mushroom_cap` = **흰 점 없는 숲섬 고유 무늬**
## (GAME_DESIGN 9.8절 행): 정점 색에 흰 점(WHITE_SOFT)·0.2.0 분홍 갓(LowPolyForest.MUSHROOM)이 없다 · 갓 = 숲 이끼(tile_top) · 줄 둘 = 숲 안개(fog)
## 고리 · 꼭지 = 숲 반딧불(accent) · 테 = 숲 흙(tile_side) — 줄은 갓 겉면을 감는다(갓 높이 사이 두 높이) · 크기는 0.2.0과 같은 자리(폭 0.8 · 아래 끝
## −0.12 — 기존 시험 test_npc_accessories_hats_fx의 "머리에 얹힘 · 눈 위" 단언이 그대로 본다). 실물만(ProceduralAssetLibrary).

const COLOR_TOL: float = 0.012


func _colors(mesh: ArrayMesh) -> PackedColorArray:
	var out := PackedColorArray()
	for s: int in range(mesh.get_surface_count()):
		out.append_array(mesh.surface_get_arrays(s)[Mesh.ARRAY_COLOR] as PackedColorArray)
	return out


func _count(mesh: ArrayMesh, colour: Color) -> int:
	var n: int = 0
	for k: Color in _colors(mesh):
		if absf(k.r - colour.r) <= COLOR_TOL and absf(k.g - colour.g) <= COLOR_TOL and absf(k.b - colour.b) <= COLOR_TOL:
			n += 1
	return n


func _box(mesh: ArrayMesh, colour: Color) -> AABB:
	var arrays: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var c: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var box := AABB()
	var first: bool = true
	for i: int in range(v.size()):
		if absf(c[i].r - colour.r) <= COLOR_TOL and absf(c[i].g - colour.g) <= COLOR_TOL and absf(c[i].b - colour.b) <= COLOR_TOL:
			if first:
				box = AABB(v[i], Vector3.ZERO)
				first = false
			else:
				box = box.expand(v[i])
	return box


func test_mushroom_cap_has_no_white_spots_and_uses_forest_colours() -> void:
	var mesh: ArrayMesh = ProceduralAssetLibrary.new().build_mesh(&"acc_mushroom_cap")
	assert_object(mesh).is_not_null()
	assert_int(_count(mesh, LowPolyPalette.WHITE_SOFT)).override_failure_message("white spots are back").is_equal(0)
	assert_int(_count(mesh, LowPolyForest.MUSHROOM)).override_failure_message("the 0.2.0 pink cap colour is back").is_equal(0)
	# 숲 팔레트(모듈 mystery_forest world.json theme.palette — 짝 문서 1.1절과 같은 값)
	assert_str(LowPolyCosmetics.CAP_MOSS.to_html(false)).is_equal("5db88a")
	assert_str(LowPolyCosmetics.CAP_EARTH.to_html(false)).is_equal("7a5c8c")
	assert_str(LowPolyCosmetics.CAP_FOG.to_html(false)).is_equal("dcd3f7")
	assert_str(LowPolyCosmetics.CAP_FIREFLY.to_html(false)).is_equal("ffe66d")
	for col: Color in [LowPolyCosmetics.CAP_MOSS, LowPolyCosmetics.CAP_EARTH, LowPolyCosmetics.CAP_FOG, LowPolyCosmetics.CAP_FIREFLY]:
		assert_int(_count(mesh, col)).override_failure_message("colour %s missing" % col.to_html(false)).is_greater(0)
	# 갓(이끼)이 가장 넓은 면 — 0.2.0 자리 그대로(폭 0.8, 아래 끝 −0.12 근처, 높이 ≤ 0.35)
	var all: AABB = mesh.get_aabb()
	assert_float(all.size.x).is_between(0.78, 0.86)
	assert_float(all.position.y).is_between(-0.125, -0.115)
	assert_float(all.end.y).is_less_equal(0.35)
	var moss: AABB = _box(mesh, LowPolyCosmetics.CAP_MOSS)
	assert_float(moss.size.x).is_greater(0.75)
	# 줄 둘 = 갓 겉면을 감는 고리: 줄 색 정점은 갓 높이 안(테 위 · 꼭대기 아래)에 있고 폭은 갓보다 좁다(위쪽 줄이 더 좁다)
	var fog: AABB = _box(mesh, LowPolyCosmetics.CAP_FOG)
	assert_float(fog.position.y).is_greater(moss.position.y)
	assert_float(fog.end.y).is_less(moss.end.y + 0.03)
	assert_float(fog.size.x).is_less_equal(moss.size.x + 0.05)
	# 꼭지(반딧불) = 맨 위
	var tip: AABB = _box(mesh, LowPolyCosmetics.CAP_FIREFLY)
	assert_float(tip.get_center().y).is_greater(moss.end.y - 0.02)
	assert_float(absf(tip.get_center().x)).is_less(0.01)


## (Core 0.2.2 — Queen Q-F2-4) 월드 모자 `core.mesh.hat_mushroom`(W3 완료 보상)도 같은 계열: 흰 점 · 0.2.0 분홍 없음 · 이끼 갓 · 흙 테 · 안개 줄 · 반딧불
## 꼭지(맨 위) · 크림 챙은 그대로(앞 요소 — 모자 규칙은 test_npc_accessories_hats_fx가 본다) · 줄은 갓 높이 안
func test_world_mushroom_hat_has_no_white_spots_and_uses_forest_colours() -> void:
	var mesh: ArrayMesh = ProceduralAssetLibrary.new().build_mesh(&"hat_mushroom")
	assert_object(mesh).is_not_null()
	assert_int(_count(mesh, LowPolyPalette.WHITE_SOFT)).override_failure_message("white spots are back on the hat").is_equal(0)
	assert_int(_count(mesh, LowPolyForest.MUSHROOM)).override_failure_message("the 0.2.0 pink hat colour is back").is_equal(0)
	for col: Color in [LowPolyCosmetics.CAP_MOSS, LowPolyCosmetics.CAP_EARTH, LowPolyCosmetics.CAP_FOG, LowPolyCosmetics.CAP_FIREFLY,
			LowPolyCosmetics.CREAM]:
		assert_int(_count(mesh, col)).override_failure_message("hat colour %s missing" % col.to_html(false)).is_greater(0)
	var moss: AABB = _box(mesh, LowPolyCosmetics.CAP_MOSS)
	var fog: AABB = _box(mesh, LowPolyCosmetics.CAP_FOG)
	assert_float(fog.position.y).is_greater(moss.position.y)
	assert_float(fog.end.y).is_less(moss.end.y)
	var tip: AABB = _box(mesh, LowPolyCosmetics.CAP_FIREFLY)
	assert_float(tip.get_center().y).is_greater(moss.end.y - 0.02)
	var brim: AABB = _box(mesh, LowPolyCosmetics.CREAM)
	assert_float(brim.position.z).override_failure_message("the cream brim should stick out at the front").is_less(-0.26)
