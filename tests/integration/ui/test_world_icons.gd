extends GdUnitTestSuite
## (P8-M — 계획 ID 없음 · Phase 8 단계 6 항목 M3, UI_UX_SPEC §4.1 "월드 아이콘" · WF-03 `map.icon` · DATA_MODEL §8.2) 섬의 그림은 **그 섬이 가진 그림**이다.
## 네 모듈이 그림을 갖고 있고 검증도 했지만, 월드맵 카드와 퍼즐 제목 줄은 모든 섬에 같은 그림을 썼다.
## ① 월드맵 카드 머리 · ② 퍼즐 제목 줄: 그려진 그림의 화소가 그 모듈의 파일(줄인 것)과 같고, 섬끼리 다르다 ③ 그림이 없거나 못 읽는 섬 = 예전 섬 그림(빈칸 0, 오류 0)
## **실물**: 셸 전부 · 실제 모듈 4 · WorldMapScreen · CodingEditorScreen · TopBar · ResourceManager. **대역**: TestServices.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const WORLDS: Array[String] = ["adventure_island", "robo_factory", "mystery_forest", "space_adventure"]

var _p: P4Shell = null


func before_test() -> void:
	_p = P4Shell.new()
	await _p.open(self, {}, ["res://modules"], JSON.stringify(preload("res://tools/development/auto_playcheck/p4_main.gd").worlds_done_data(1700000000, 4).to_dict()))
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()


func after_test() -> void:
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


## 그려진 그림이 그 모듈의 그림인가: 같은 크기로 줄인 파일과 화소 차이 평균(0 ~ 1)
func _difference(tex: Texture2D, world: String) -> float:
	var file: Image = Image.load_from_file(ProjectSettings.globalize_path("res://modules/%s/assets/ui/world_icon.png" % world))
	var got: Image = tex.get_image()
	got.convert(Image.FORMAT_RGBA8)
	file.convert(Image.FORMAT_RGBA8)
	file.resize(16, 16, Image.INTERPOLATE_LANCZOS)
	got.resize(16, 16, Image.INTERPOLATE_LANCZOS)
	var sum: float = 0.0
	for y: int in range(16):
		for x: int in range(16):
			var a: Color = got.get_pixel(x, y)
			var b: Color = file.get_pixel(x, y)
			sum += absf(a.r * a.a - b.r * b.a) + absf(a.g * a.a - b.g * b.a) + absf(a.b * a.a - b.b * b.a)
	return sum / (16.0 * 16.0 * 3.0)


func _assert_own_picture(icon: TextureRect, world: String, where: String) -> void:
	assert_bool(icon != null and icon.is_visible_in_tree()).override_failure_message("%s %s: no island picture" % [where, world]).is_true()
	for other: String in WORLDS:
		var d: float = _difference(icon.texture, other)
		if other == world:
			assert_float(d).override_failure_message("%s %s: not the island's own picture (%.3f)" % [where, world, d]).is_less(0.03)
		else:
			assert_float(d).override_failure_message("%s: %s looks like %s" % [where, world, other]).is_greater(0.05)


func test_the_world_map_card_shows_the_islands_own_picture() -> void:
	assert_bool(await _p.to_world_map()).is_true()
	var map := _p.sh.ui().get_top_screen() as WorldMapScreen
	for w: String in WORLDS:
		map.select_world(StringName(w))
		await _p.sh.frames(1)
		_assert_own_picture(map.find_child("Head", true, false).get_child(0) as TextureRect, w, "world map")


func test_the_puzzle_title_line_shows_the_islands_own_picture() -> void:
	for w: String in WORLDS:
		var sid := StringName(w + ".s02")
		_p.mark_stage_guides_seen(sid)
		assert_bool(await _p.enter_stage(sid)).is_true()
		_assert_own_picture(_p.screen.top_bar.find_child("WorldIcon", true, false) as TextureRect, w, "puzzle")
		_p.game().leave_stage(Route.Kind.MAIN_MENU)
		await _p.idle()
		assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
		await _p.idle()


func test_an_island_without_a_picture_keeps_the_old_one() -> void:
	var world: WorldDefinition = _p.services().worlds.get_world(&"robo_factory").world
	var manifest: ModuleManifest = _p.services().worlds.get_world(&"robo_factory").manifest
	var own: String = world.map_icon
	var thumbnail: String = manifest.thumbnail
	world.map_icon = "assets/ui/no_such_picture.png"
	assert_object(UiBuild.world_icon(_p.services(), &"robo_factory", 28.0)).is_null()
	assert_object(UiBuild.world_icon(_p.services(), &"no_such_island", 28.0)).is_null()
	assert_bool(await _p.to_world_map()).is_true()
	var map := _p.sh.ui().get_top_screen() as WorldMapScreen
	map.select_world(&"robo_factory")
	await _p.sh.frames(1)
	var icon: TextureRect = map.find_child("Head", true, false).get_child(0) as TextureRect
	assert_str(icon.texture.resource_path).is_equal("res://assets/ui/icons/ui/island.svg")
	world.map_icon = ""                                                                  # 적지 않은 섬 = 모듈 대표 그림(DATA_MODEL §8.2 기본값)
	assert_object(UiBuild.world_icon(_p.services(), &"robo_factory", 28.0)).is_not_null()
	manifest.thumbnail = ""
	assert_object(UiBuild.world_icon(_p.services(), &"robo_factory", 28.0)).is_null()
	world.map_icon = own
	manifest.thumbnail = thumbnail
