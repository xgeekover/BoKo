extends GdUnitTestSuite
## IT-SL-13(TEST_PLAN §3 — P6) 장착 꾸미기가 탐험·퍼즐 보코 둘 다에 보이고 다시 조립해도 그대로(REQ-PROG-008 · REQ-SAVE-007 · ARCHITECTURE PS-8):
## 실제 FileSaveStorage(시험 루트 user://test/it_sl_13/)에 견본 저장(tests/fixtures/saves/v1/p6_old_level_reward_items.json — 코인 300 · 장식 깃발·등불
## 가짐 · 장착 없음)을 두고 셸 부팅 → 월드맵 👕 → 보코 상태 화면에서 **밀짚 모자를 사서 입고(80) · 라벤더 몸 색을 사서 고르고(60) · 깃발 장식을 입음**(화면
## 단추 — 구매 확인 상자 「사기」) → W1 허브(탐험) → s01 퍼즐 → 서비스 폐기 → 같은 루트로 다시 조립 → 허브 · 퍼즐.
## 판정: 허브 보코와 퍼즐 보코의 리그에 get_loadout() 슬롯마다 같은 꾸미기 노드(붙는 자리 · 면 수)와 몸 색 = 같은 장착을 입힌 기준 리그(RigFactory —
## LoadoutResolver.describe), 다시 조립 뒤에도 같음 + 저장 character.equipped 그대로.
## (P6-I0 — CR-CS-1 · CR-CS-2) 허브(`world_hub_controller.gd` _player_rig)·퍼즐(`puzzle_stage.gd` _build)이 리그를 만들 때 LoadoutResolver로 지금 장착을
##   입힌다 — 이 시험은 **제품 리그를 그대로** 잰다(단계 1b의 "P6 변형" — 시험이 apply를 대신 부르던 길 — 은 지웠다).
## (P6-I0 — CR-PR-3) 부팅이 불러온 직후 업적을 평가한다 → 견본(업적 기록 없음 · 10스테이지 완료)은 부팅 때 업적 보상 코인을 받는다. 시작 코인 =
##   300 + 부팅 때 새로 풀린 업적의 보상 코인 합(카탈로그 값 — _load_bonus). 그 뒤 값(사기 −80 −60)은 그 시작에서 센다.
## **실물**: FileSaveStorage · 셸 전부(ShellFixture — App.boot · SceneManager WORLD_MAP·HUB·PUZZLE · UIManager · 화면) · 실제 W1 모듈 · 허브 · 퍼즐 ·
##   ProgressionService(buy · equip) · 제품 ResourceManager · RigFactory · ProceduralRig. **대역**: FakeClock · FakePlatform · MemoryLogSink.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ROOT: String = "user://test/it_sl_13/"
const SAVE: String = "res://tests/fixtures/saves/v1/p6_old_level_reward_items.json"
const STRAW: StringName = &"core.cos_hat_straw"
const LAVENDER: StringName = &"core.cos_color_lavender"
const FLAG: StringName = &"core.cos_acc_flag"

var _clock: FakeClock
var _log: MemoryLogSink
var _p: P4Shell = null


func before_test() -> void:
	SubprocessRunner.fresh_dir("test/it_sl_13")
	_clock = FakeClock.new()
	_log = MemoryLogSink.new()


func after_test() -> void:
	if _p != null:
		await _p.close()
	_p = null
	assert_array(_log.unconsumed_errors()).override_failure_message(str(_log.unconsumed_errors())).is_empty()
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(ROOT))


func _shell() -> P4Shell:
	var p := P4Shell.new()
	await p.open(self, {"config": TestServices.default_config(ROOT), "clock": _clock, "platform": FakePlatform.new(),
			"save_storage": FileSaveStorage.new(ROOT, _clock.sleep_ms), "log": _log})
	return p


## 견본 저장을 시험 루트 PRIMARY로(부팅 전 — "이미 있던 저장 파일"). 첫 실행 화면을 건너뛰게 ui_state.tutorial_done만 더함
func _seed_disk() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	(d["ui_state"] as Dictionary)["tutorial_done"] = true
	var storage := FileSaveStorage.new(ROOT, _clock.sleep_ms)
	assert_int(storage.write_text_atomic(SaveManager.DOC, JSON.stringify(d, "  "), SaveStoragePort.FP_ABSENT)).is_equal(OK)


## 부팅 때 새로 풀린 업적(견본 achievements = {} → 지금 기록 전부)의 보상 코인 합 — 카탈로그(ProgressionService.get_achievement) 값
static func _load_bonus(s: AppServices) -> int:
	var seed_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	var before: Dictionary = seed_doc.get("achievements", {}) as Dictionary
	var sum: int = 0
	for k: Variant in s.save.get_data().achievements.keys():
		if before.has(k):
			continue
		var def: AchievementDefinition = s.progression.get_achievement(StringName(str(k)))
		if def != null:
			sum += int(def.reward.get("coins", 0))
	return sum


## 보코 상태 화면 단추로: 그 칸 → 그 타일 → (사야 하면) 확인 상자 「사기」
func _wear(cs: CharacterStatusScreen, slot: StringName, id: StringName) -> void:
	cs.select_slot(slot)
	await _p.sh.frames(2)
	var tile: Button = cs.get_tile(id)
	assert_object(tile).override_failure_message("no tile for %s" % id).is_not_null()
	tile.pressed.emit()
	await _p.sh.frames(2)
	if cs.is_confirm_open():
		cs.get_confirm_buy_button().pressed.emit()
		await _p.sh.frames(2)
	cs.finish_animation()


## 같은 장착을 입힌 기준 리그의 모습(LoadoutResolver.describe — 슬롯마다 붙는 자리 · 면 수 + 몸 색)
func _reference(s: AppServices) -> Dictionary:
	var ref: CharacterRig = RigFactory.from_assets(s.assets, null, s.logger).create(&"core.rig.boko", LoadoutResolver.visuals(s.progression))
	var out: Dictionary = LoadoutResolver.describe(ref)
	ref.free()
	return out


## 제품 리그 모습(셸이 만든 그대로 — 시험이 입히지 않는다). where = 실패 글의 자리
func _seen(rig: CharacterRig, want: Dictionary, where: String) -> Dictionary:
	var got: Dictionary = LoadoutResolver.describe(rig)
	if got != want:
		push_warning("IT-SL-13 %s rig differs: %s != %s" % [where, str(got), str(want)])
	return got


func _hub_rig() -> CharacterRig:
	return _p.hub().get_player().get_rig() if _p.hub() != null and _p.hub().get_player() != null else null


func _puzzle_rig() -> CharacterRig:
	return _p.presenter().get_actor_view().get_rig() if _p.presenter() != null else null


## @test-id IT-SL-13
func test_equipped_cosmetic_shown_in_explore_and_puzzle() -> void:
	_seed_disk()
	_p = await _shell()
	var start: int = 300 + _load_bonus(_p.services())
	assert_int(start).override_failure_message("boot unlocked no rewarded achievement for a 10-stage save (CR-PR-3)").is_greater(300)
	assert_int(_p.services().save.get_data().coins).is_equal(start)
	# 상점: 월드맵 👕 → 보코 상태(꾸미기)
	assert_bool(await _p.to_world_map()).override_failure_message(str(_p.transitions)).is_true()
	var map: WorldMapScreen = _p.sh.ui().get_top_screen() as WorldMapScreen
	map.get_character_button().pressed.emit()
	await _p.idle()
	var cs: CharacterStatusScreen = _p.sh.ui().get_top_screen() as CharacterStatusScreen
	assert_object(cs).is_not_null()
	await _wear(cs, &"hat", STRAW)
	await _wear(cs, &"body_color", LAVENDER)
	await _wear(cs, &"accessory", FLAG)
	var d: SaveData = _p.services().save.get_data()
	assert_int(d.coins).is_equal(start - 80 - 60)
	assert_array(d.cosmetics_owned).contains([String(STRAW), String(LAVENDER), String(FLAG)])
	var want_equipped: Dictionary = {"hat": String(STRAW), "outfit": null, "body_color": String(LAVENDER), "accessory": String(FLAG)}
	assert_dict(d.equipped).is_equal(want_equipped)
	var loadout: Dictionary = _p.services().progression.get_loadout()
	assert_str(String((loadout[&"hat"] as CosmeticDefinition).cosmetic_id)).is_equal(String(STRAW))
	assert_str(String((loadout[&"body_color"] as CosmeticDefinition).cosmetic_id)).is_equal(String(LAVENDER))
	assert_str(String((loadout[&"accessory"] as CosmeticDefinition).cosmetic_id)).is_equal(String(FLAG))
	assert_object(loadout[&"outfit"]).is_null()
	var want: Dictionary = _reference(_p.services())
	assert_dict(want).contains_keys(["hat", "accessory", "body_color"])
	assert_dict(want).not_contains_keys(["outfit"])
	var lavender: Color = LowPolyPalette.to_color((loadout[&"body_color"] as CosmeticDefinition).visual.get("color", null), Color.BLACK)
	assert_str(String(want["body_color"])).is_equal(lavender.to_html(false))
	assert_dict(LoadoutResolver.describe(cs.get_preview_rig())).is_equal(want)           # 보코 상태 미리보기도 같은 모습
	cs.get_back_button().pressed.emit()
	await _p.idle()
	# 탐험(W1 허브)
	assert_bool(await _p.enter_world(P4Shell.W1)).override_failure_message(str(_p.transitions)).is_true()
	assert_object(_hub_rig()).is_not_null()
	var hub_seen: Dictionary = _seen(_hub_rig(), want, "hub")
	assert_dict(hub_seen).is_equal(want)
	# 퍼즐(s01)
	_p.mark_stage_guides_seen(P4Shell.W1_S01)
	assert_bool(await _p.enter_stage(P4Shell.W1_S01)).override_failure_message(str(_p.transitions)).is_true()
	assert_object(_puzzle_rig()).is_not_null()
	var puzzle_seen: Dictionary = _seen(_puzzle_rig(), want, "puzzle")
	assert_dict(puzzle_seen).is_equal(want)
	assert_dict(puzzle_seen).is_equal(hub_seen)
	# 서비스 폐기 → 같은 루트로 다시 조립
	await _p.close()
	_p = null
	_p = await _shell()
	var d2: SaveData = _p.services().save.get_data()
	assert_dict(d2.equipped).is_equal(want_equipped)
	assert_int(d2.coins).is_equal(start - 80 - 60)
	var want2: Dictionary = _reference(_p.services())
	assert_dict(want2).is_equal(want)
	assert_bool(await _p.enter_world(P4Shell.W1)).override_failure_message(str(_p.transitions)).is_true()
	assert_dict(_seen(_hub_rig(), want2, "hub_after_reload")).is_equal(want)
	_p.mark_stage_guides_seen(P4Shell.W1_S01)
	assert_bool(await _p.enter_stage(P4Shell.W1_S01)).override_failure_message(str(_p.transitions)).is_true()
	assert_dict(_seen(_puzzle_rig(), want2, "puzzle_after_reload")).is_equal(want)
