extends GdUnitTestSuite
## (P8-G) BUG-0104 — 메인 메뉴와 월드맵에 대표 캐릭터 보코가 없었다(REQ-BRAND-009 Must "메인 메뉴 · 월드맵 · 퍼즐에 늘 보임" — WF-02 · UI_UX_SPEC 2.3절).
## 재는 것: 실제 셸로 연 화면의 ContentRoot 3D에 리그가 있고 · 카메라에 다 들어오고 · 알아볼 크기이고 · UI가 가리지 않으며 · 저장된 꾸미기를 입고 ·
##   월드맵에서는 고른 섬을 따라가되 잠긴 섬에는 서지 않는다. 움직임 줄이기 = 옮겨 가는 움직임 · 구름 흐름 없음.
## 고치기 전 코드에서도 같은 판정이 돌도록 새 제품 이름(MenuBoko 등)을 형으로 쓰지 않고 CharacterRig · 노드 위치 · call()로만 본다.
## **실물**: 셸(main.tscn + App.boot · SceneManager · UIManager) · 실제 네 월드 모듈 · 리그 · 자산 키. **대역**: TestServices(ShellFixture 기본).
## 그림(색 · 자세 · 겹쳐 그림)은 여기서 보지 못한다 — 창 그림은 메모 PHASE8_NOTES_G.

const ShellFixture := preload("res://tests/integration/app/shell_fixture.gd")
const Overlap := preload("res://tests/integration/app/backdrop_overlap.gd")
const P4Main := preload("res://tools/development/auto_playcheck/p4_main.gd")
const BACKDROP: String = "res://presentation/menus/main_menu/menu_backdrop.tscn"
const WINDOWS: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1920, 1080)]
const MENU_SHARE: float = 0.15                    # 보코 키 / 화면 높이 — 메인 메뉴(주인공 — 큰 글자 Compact가 가장 작다) · 월드맵
const MAP_SHARE: float = 0.08
const OUTFIT: Dictionary = {"hat": "core.cos_hat_captain", "body_color": "core.cos_color_ocean", "accessory": "core.cos_acc_cape"}
const LAND_MAX_MS: int = 4000

var _sh: ShellFixture = null


func after_test() -> void:
	if _sh != null:
		await _sh.close()
		assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()
		_sh = null


## worlds < 0 = 새 게임(진행 없음), 그 밖 = 앞의 worlds개 월드를 끝낸 저장(다음 월드는 열림). outfit = 입고 있는 꾸미기
func _open(worlds: int, outfit: Dictionary = {}, debug_build: bool = true) -> void:
	var platform := FakePlatform.new()
	platform.debug_build = debug_build
	var clock := FakeClock.new()
	var o: Dictionary = {"clock": clock, "platform": platform, "module_sources": [ResModuleSource.new("res://modules")]}
	if worlds >= 0:
		var d: SaveData = P4Main.worlds_done_data(clock.unix_now(), worlds)
		for slot: String in outfit.keys():
			d.cosmetics_owned.append(outfit[slot])
			d.equipped[slot] = outfit[slot]
		var storage := InMemorySaveStorage.new(clock)
		storage.put_text(SaveManager.DOC, SaveStoragePort.Copy.PRIMARY, JSON.stringify(d.to_dict(), "  "))
		o["save_storage"] = storage
	_sh = ShellFixture.new()
	await _sh.open(self, o)


func _set_window(size: Vector2i) -> void:
	_sh.ui().window_size_override = size
	_sh.ui().recompute_scale()
	await _sh.frames(4)


func _content() -> Node:
	return _sh.scenes().get_current_content()


func _map_screen() -> WorldMapScreen:
	return _sh.ui().get_top_screen() as WorldMapScreen


func _open_map() -> void:
	assert_bool(_sh.services.game.open_world_map().ok).is_true()
	await _sh.idle(4)


func _island(id: StringName) -> Node3D:
	return _content().find_child("Island_" + String(id), true, false) as Node3D


## 리그 발바닥이 그 섬 위(가로 · 앞뒤 = 섬 반폭 안, 높이 = 타일 윗면 근처)에 있는가
func _stands_on(id: StringName) -> bool:
	var rig: CharacterRig = Overlap.find_rig(_content())
	var island: Node3D = _island(id)
	if rig == null or island == null:
		return false
	var p: Vector3 = island.to_local(rig.global_position)
	return absf(p.x) < 2.4 and absf(p.z) < 2.4 and p.y > -0.05 and p.y < 0.3


## 보코가 그 섬에 내려앉을 때까지(상한 LAND_MAX_MS) → 내려앉았으면 true
func _wait_stands_on(id: StringName) -> bool:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < LAND_MAX_MS:
		await get_tree().process_frame
		if _stands_on(id):
			return true
	return false


## @test-id BUG-0104
## 결함 하나 = 시험 하나(TEST_PLAN R2 — 같은 번호를 여러 시험에 달지 않는다): 두 화면에 보코가 있고 · 가려지지 않고 · 월드맵에서는 고른 섬을 따라간다
func test_boko_is_on_the_main_menu_and_the_world_map() -> void:
	var problems: Array[String] = await _main_menu_problems()
	problems.append_array(await _world_map_problems())
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()


## 메인 메뉴: 새 게임 · 꾸민 저장 × 디버그 · 릴리스 단추 × 창 둘(Compact · Regular) × ko · en · 큰 글자 — 보코가 섬 위에 다 보이고 UI에 가리지 않는다
func _main_menu_problems() -> Array[String]:
	var problems: Array[String] = []
	for worlds: int in [-1, 1]:
		for debug_build: bool in [true, false]:
			await _open(worlds, OUTFIT, debug_build)
			for window: Vector2i in WINDOWS:
				await _set_window(window)
				for look: Array in [["ko", "normal"], ["en", "normal"], ["ko", "large"]]:
					_sh.services.settings.set_locale(look[0])
					_sh.ui().apply_text_size(look[1])
					await _sh.frames(4)
					var where: String = "%s/%s/%dx%d/%s" % ["new" if worlds < 0 else "saved", "debug" if debug_build else "release", window.x,
							window.y, "-".join(look)]
					problems.append_array(Overlap.rig_problems(_content(), _sh.ui().get_top_screen(), where, MENU_SHARE))
					problems.append_array(Overlap.overlaps(_content(), _sh.ui().get_top_screen(), where))
					var rig: CharacterRig = Overlap.find_rig(_content())
					if rig != null:
						var island: Rect2 = Overlap.island_rect(_content())
						if not island.has_point(rig.get_viewport().get_camera_3d().unproject_position(rig.global_position)):
							problems.append("%s: Boko's feet are not on the island" % where)
			await _sh.close()
			_sh = null
	return problems


## 메인 메뉴 · 월드맵 보코 = 저장된 꾸미기(새 게임 · 진행을 지운 뒤면 기본 모습). 월드맵 위 보코 상태에서 갈아입으면 지도의 보코도 바로 갈아입는다
func test_boko_wears_the_saved_outfit_on_both_screens() -> void:
	await _open(1, OUTFIT)
	var expect: Dictionary = _described(OUTFIT)
	assert_dict(LoadoutResolver.describe(Overlap.find_rig(_content()))).is_equal(expect)
	assert_bool(_sh.services.save.reset_progress().ok).is_true()                    # 보호자 공간에서 진행을 지우고 메뉴로 돌아옴
	_sh.ui().push(&"parent_corner", {})
	await _sh.frames(2)
	_sh.ui().pop()
	await _sh.frames(2)
	assert_dict(LoadoutResolver.describe(Overlap.find_rig(_content()))).is_equal(_described({}))
	await _sh.close()
	await _open(1, OUTFIT)
	await _open_map()
	assert_dict(LoadoutResolver.describe(Overlap.find_rig(_content()))).is_equal(expect)
	assert_bool(_sh.services.progression.unequip_slot(&"hat").ok).is_true()
	await _sh.frames(1)
	assert_dict(LoadoutResolver.describe(Overlap.find_rig(_content()))).is_equal(_described({"body_color": OUTFIT["body_color"],
			"accessory": OUTFIT["accessory"]}))
	await _sh.close()
	await _open(-1)
	assert_dict(LoadoutResolver.describe(Overlap.find_rig(_content()))).is_equal(_described({}))


## 꾸미기 id들을 입은 리그의 모습(LoadoutResolver.describe) — 카탈로그 정의로 리그를 따로 만들어 읽는다
func _described(outfit: Dictionary) -> Dictionary:
	var visuals: Dictionary = {}
	for c: Variant in (JSON.parse_string(FileAccess.get_file_as_string("res://core/data/progression/cosmetics.json")) as Dictionary)["cosmetics"]:
		var def: Dictionary = c
		if outfit.values().has(def["cosmetic_id"]):
			visuals[StringName(def["slot"])] = def["visual"]
	var rig: CharacterRig = RigFactory.from_assets(_sh.services.assets).create(&"core.rig.boko", visuals)
	var out: Dictionary = LoadoutResolver.describe(rig)
	rig.free()
	return out


## 월드맵: 새 게임(첫 섬만 열림) · 한 섬을 끝낸 저장 × 창 둘 — 보코가 고른 섬 위에 서고, 다른 열린 섬을 고르면 건너가고, 잠긴 섬을 고르면 마지막 섬에 남는다.
## 어느 자리에서도 다 보이고 위 막대 · 이름표 · 카드가 가리지 않는다
func _world_map_problems() -> Array[String]:
	var problems: Array[String] = []
	for worlds: int in [-1, 1, 4]:
		await _open(worlds)
		if worlds < 0:
			_sh.services.game.finish_first_run()          # 새 게임의 월드맵 = 첫 허브를 거쳐 간다(메뉴의 🗺는 저장이 있을 때만)
			await _sh.idle()
		await _open_map()
		for window: Vector2i in WINDOWS if worlds < 4 else [WINDOWS[1]] as Array[Vector2i]:
			await _set_window(window)
			var last_open: StringName = _map_screen().get_selected()
			var ids: Array[StringName] = _map_screen().get_card_world_ids()
			var order: Array[StringName] = ids.duplicate()
			if worlds == 4:
				order.append(ids[0])                       # 끝에서 끝으로도
			for id: StringName in order:
				_map_screen().select_world(id)
				var locked: bool = _map_screen().get_enter_button().disabled
				if not locked:
					last_open = id
				var where: String = "worlds=%d/%dx%d/select %s%s" % [worlds, window.x, window.y, id, " (locked)" if locked else ""]
				if not await _wait_stands_on(last_open):
					problems.append("%s: Boko is not standing on %s" % [where, last_open])
				await _wait_ms(300)                            # 섬이 떠오르고 보코가 돌아선 뒤
				if not _stands_on(last_open):
					problems.append("%s: Boko left %s" % [where, last_open])
				problems.append_array(Overlap.rig_problems(_content(), _map_screen(), where, MAP_SHARE))
		await _sh.close()
		_sh = null
	return problems


## 옮겨 가는 움직임: 보통 = 두 섬 사이 공중을 지난다 · 움직임 줄이기 = 다음 틀에 이미 새 섬 위(공중 0), 메인 메뉴 구름은 멈춘다(보통 = 흐른다)
func test_boko_hops_and_clouds_drift_only_without_reduced_motion() -> void:
	await _open(1)
	var motion: Dictionary = {}
	for reduced: bool in [false, true]:
		_sh.services.settings.set_value(&"accessibility", &"reduce_motion", reduced)
		await _sh.frames(2)
		var before: Array = _cloud_places()
		await _wait_ms(200)
		motion[reduced] = before != _cloud_places()
		assert_int(before.size()).override_failure_message("no clouds behind the main menu island").is_greater(2)
	assert_bool(motion[false]).override_failure_message("the clouds do not drift").is_true()
	assert_bool(motion[true]).override_failure_message("the clouds still drift with reduced motion on").is_false()
	await _open_map()
	var ids: Array[StringName] = _map_screen().get_card_world_ids()
	for reduced: bool in [false, true]:
		_sh.services.settings.set_value(&"accessibility", &"reduce_motion", reduced)
		_map_screen().select_world(ids[0])
		assert_bool(await _wait_stands_on(ids[0])).override_failure_message("Boko is not on the first island").is_true()
		await _wait_ms(400)
		_map_screen().select_world(ids[1])
		var airborne: int = 0
		var t0: int = Time.get_ticks_msec()
		while not _stands_on(ids[1]) and Time.get_ticks_msec() - t0 < LAND_MAX_MS:
			await get_tree().process_frame
			var rig: CharacterRig = Overlap.find_rig(_content())
			airborne += int(rig != null and rig.global_position.y > _island(ids[1]).global_position.y + 0.8)
		assert_bool(_stands_on(ids[1])).is_true()
		if reduced:
			assert_int(airborne).override_failure_message("Boko still hops with reduced motion on").is_equal(0)
		else:
			assert_int(airborne).override_failure_message("Boko did not hop to the next island").is_greater(0)


## 구름 자리(배경의 진단 함수 — headless 렌더 서버는 MultiMesh 자리를 돌려주지 않는다). 구름이 없는 배경이면 빈 것
func _cloud_places() -> Array:
	return Array(_content().call(&"cloud_places") as PackedFloat32Array) if _content().has_method(&"cloud_places") else []


## 고른 쪽(◀▶)에 갈 수 있는 섬이 하나도 없어도 보코는 보인다 — 섬 사이 구름을 타고 있고, 돌아오면 다시 섬 위에 선다
func test_boko_waits_on_a_cloud_when_no_open_island_is_on_the_page() -> void:
	await _open(-1)
	_sh.services.game.finish_first_run()
	await _sh.idle()
	await _open_map()
	var map: WorldMap3D = _map_screen().get_map()
	var ids: Array[StringName] = _map_screen().get_card_world_ids()
	map.show_islands([ids[2], ids[3]] as Array[StringName])
	map.select(ids[2])
	await _wait_ms(400)
	assert_bool(map.call(&"is_on_perch")).is_true()
	assert_bool((map.find_child("Perch", true, false) as Node3D).visible).is_true()
	var rect: Rect2 = Overlap.rig_rect(Overlap.find_rig(map))
	assert_bool(rect.has_area() and get_viewport().get_visible_rect().encloses(rect)).override_failure_message("Boko %s is out of view" % rect).is_true()
	map.show_islands(ids)
	map.select(ids[0])
	await _sh.frames(2)
	assert_bool(map.call(&"is_on_perch")).is_false()
	assert_bool(_stands_on(ids[0])).is_true()


## 어느 화면 비율(넓은 21:9 · 32:9 · 4:3)에서도 섬과 보코가 메뉴가 준 빈 칸 안에 들어간다 — 배경만 그 크기 SubViewport에서(headless 창은 16:9 고정)
func test_backdrop_fits_the_given_free_area_on_any_aspect() -> void:
	await _open(-1)
	var problems: Array[String] = []
	for size: Vector2i in [Vector2i(2560, 1080), Vector2i(3840, 1080), Vector2i(1440, 1080), Vector2i(1280, 720)]:
		var vp := SubViewport.new()
		vp.size = size
		vp.own_world_3d = true
		add_child(vp)
		var back := (load(BACKDROP) as PackedScene).instantiate() as Node3D
		back.call(&"setup", _sh.services, {})
		vp.add_child(back)
		(back.find_child("Camera", true, false) as Camera3D).make_current()
		for free: Rect2 in [Rect2(48, 327, 688, 318), Rect2(size.x * 0.05, size.y * 0.36, size.x * 0.5, size.y * 0.5), Rect2(60, 400, 300, 500)]:
			back.call(&"set_stage_rect", free)
			var where: String = "%dx%d %s" % [size.x, size.y, free]
			var boko: Rect2 = Overlap.rig_rect(Overlap.find_rig(back))
			for r: Rect2 in [boko, Overlap.island_rect(back)]:
				if not r.has_area() or not free.encloses(r):
					problems.append("%s: %s spills out" % [where, r])
			if absf(boko.get_center().x - free.get_center().x) > free.size.x * 0.1:
				problems.append("%s: Boko %s is not centred" % [where, boko])
		vp.queue_free()
	await _sh.frames(2)
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()


## 메인 메뉴 3D = 앱이 처음 그리는 장면이라 보이는 것이 모두 셰이더 키 하나를 쓴다(하나 더 = 첫 틀에 컴파일 하나 더 — M4 약 50 ms, 메모 PHASE8_NOTES_G
## 4절 · BUG-0102). MultiMesh도 두지 않는다(같은 키의 다른 변형)
func test_menu_backdrop_first_frame_uses_one_shader() -> void:
	await _open(1, OUTFIT)
	var keys: Dictionary = {}
	for n: Node in _content().find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		if g.is_visible_in_tree():
			assert_bool(g is MeshInstance3D).override_failure_message("%s is not a plain mesh" % g.get_path()).is_true()
			for k: String in ShaderKeeper.keys_under(g):
				keys[k] = String(g.name)
	assert_int(keys.size()).override_failure_message("shader keys on the first screen: %s" % str(keys)).is_equal(1)


func _wait_ms(ms: int) -> void:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await get_tree().process_frame
