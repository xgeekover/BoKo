extends GdUnitTestSuite
## (P6-CS — 화면 기능 시험, 계획 ID 없음 — PHASE4_PLAN 부록 C E-8 꼴) 보코 상태 `character_status`(UI_UX_SPEC §2.1 · WF-12) + 월드맵 👕 입구:
## ① 월드맵 👕 → 꾸미기 탭 · 위 막대 그린 값(코인 · 레벨 · 칭호 · 다음 레벨까지 XP = Core 레벨 표에서 시험이 따로 셈) · 타일 상태(쓰는 중 · 살 수 있음 ·
##   보상 전용(레벨 n · 숨은 배지) · 잠김(남은 조건 문장) · 가짐 · 벗기) ② 사기: 확인 상자(기본 초점 = 그만두기) → 사기 → 코인 줄어듦 · 저장(가짐 · 장착) ·
##   core.sfx.coin → core.sfx.equip(UIManager.sfx_requested — CR-SN-1) · 미리보기 리그 = 같은 꾸미기를 입힌 기준 리그 · 모자란 코인 = 확인 상자 없음
##   ③ 업적 탭(얻은 날짜 · 숨김 ??? · 아직 회색 = 테마 색 묶음 ink_disabled) ④ 모음 탭(보석 = 스테이지 보드 gem 엔티티 수를 시험이 따로 셈 ·
##   바람방울 · 보석 칸 → 스테이지 선택 push) ⑤ 나의 기록 ⑥ 읽기 전용 저장 = 아무것도 안 바뀌고 안내 토스트 ⑦ 닫으면 미리보기 SubViewport·리그 해제
##   ⑧ Compact 1280×720 · 1920×1080 · 1920×1080 ×1.25 × 글자 보통·크게 × ko·en·xx(의사 로캘) — 넘침 없음(탭 넷 · 확인 상자 · 월드맵 위 막대 👕).
## **실물**: CompositionRoot 조립(TestServices) · 실제 Core 카탈로그(꾸미기 19 · 업적 21 · 레벨 표) · 제품 ResourceManager(real_assets — asset_keys) ·
##   실제 W1 모듈(res://modules) · T 견본 바람방울 모듈(tests/fixtures/modules/p6_bells) · ProgressionService · UIManager · 화면 · RigFactory.
## **대역**: TestServices 기본(FakeClock · FakePlatform · InMemorySaveStorage · MemoryLogSink). 진행 값은 시험이 저장 SaveData에 직접 채운다
##   (test_menu_p4.gd Rig.put_stage와 같은 길 — 진행을 만드는 공개 경로를 대신하는 시험 준비). 흐름 = GameManager 공개 요청 + on_route_finished(Rig).

const Rig = preload("res://tests/integration/ui/test_menu_p4.gd")
const ScreenTour = preload("res://tests/integration/ui/screen_tour.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const SCREEN: StringName = &"character_status"
const W1: StringName = &"adventure_island"
const BELLS: StringName = &"sample_bells"
const T_EARNED: int = 1795834000
const XP_LEVELS: String = "res://core/data/progression/xp_levels.json"
const LAYOUTS: Array = [[Vector2i(1280, 720), 0.0], [Vector2i(1920, 1080), 0.0], [Vector2i(1920, 1080), 1.25]]
const LANGS: Array[String] = ["ko", "en", "xx"]

var _rig: Dictionary = {}


func after_test() -> void:
	if not _rig.is_empty():
		var ui: UIManager = _rig["ui"]
		if is_instance_valid(ui):
			(_rig["services"] as AppServices).settings.set_value(&"display", &"ui_scale_auto", true)
			ui.window_size_override = Vector2i.ZERO
			ui.recompute_scale()
			ui.apply_text_size("normal")
	Rig.close_rig(_rig)
	_rig = {}


# ================================================================================================ 조립
## Rig.open_rig와 같은 조립 + 제품 ResourceManager(미리보기 리그·꾸미기 메시) + 바람방울 견본 모듈. save_text = 부팅 전에 둘 저장(읽기 전용 시험)
func _open(save_text: String = "") -> void:
	var roots: Array = [Rig.W1_ROOT, TestModuleRoots.P6_BELLS_ROOT]
	var o: Dictionary = {"real_catalogs": true, "real_assets": true, "module_sources": TestModuleRoots.sources(roots),
			"module_filter": ["adventure_island", "sample_bells"]}
	if not save_text.is_empty():
		var clock := FakeClock.new()
		var storage := InMemorySaveStorage.new(clock)
		storage.put_text(SaveManager.DOC, SaveStoragePort.Copy.PRIMARY, save_text)
		o["clock"] = clock
		o["save_storage"] = storage
	var s: AppServices = TestServices.build(o)
	s.localization.load_core_catalogs()
	s.settings.load_or_default()
	s.settings.apply_all()
	s.modules.discover_all()
	s.save.load_or_create()
	var overlay := CanvasLayer.new()
	overlay.layer = 50
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(overlay)
	var ui := UIManager.new()
	ui.layer = 10
	add_child(ui)
	ui.setup(s, null, overlay)
	_rig = {"services": s, "ui": ui, "overlay": overlay, "nodes": [ui, overlay]}


func _s() -> AppServices:
	return _rig["services"]


func _ui() -> UIManager:
	return _rig["ui"]


## 시험 진행: 코인 300 · XP 760(Lv 10) · W1 s01~s10 ★3 · s12 ★2(보석 2) · s03 보석 1 · 가진 장식 깃발·등불 · 업적 첫 실행(날짜 T_EARNED)
func _seed() -> void:
	var s: AppServices = _s()
	var d: SaveData = s.save.get_data()
	d.coins = 300
	d.xp_total = 760
	d.cosmetics_owned = ["core.cos_acc_flag", "core.cos_acc_lantern"]
	for i: int in range(1, 11):
		Rig.put_stage(s, "adventure_island.s%02d" % i, 3)
	(d.stages["adventure_island.s03"] as Dictionary)["gems_collected"] = ["gem_1"]
	d.stages["adventure_island.s12"] = {"completed": true, "best_stars": 2, "attempts": 1, "gems_collected": ["gem_1", "gem_3"]}
	d.stats["gems_collected_total"] = 3
	d.achievements["core.ach_first_run"] = {"unlocked_at": T_EARNED}


func _push(args: Dictionary = {}) -> CharacterStatusScreen:
	var node: CharacterStatusScreen = _ui().push(SCREEN, args) as CharacterStatusScreen
	await Rig.frames(self, 3)
	return node


func _text(n: Node) -> String:
	var l := n as Label
	if l == null:
		return ""
	return l.atr(l.text) if l.can_auto_translate() else l.text


static func _texts(n: Node) -> Array:
	var out: Array = []
	for c: Node in n.find_children("*", "Label", true, false):
		var l := c as Label
		if l.is_visible_in_tree():
			out.append(l.atr(l.text) if l.can_auto_translate() else l.text)
	return out


## 시험이 따로 읽은 Core 레벨 표(화면 코드와 다른 길 — JSON 그대로): 그 레벨 → [그 레벨 xp_required, 다음 레벨 xp_required]
static func _xp_span(level: int) -> Array:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(XP_LEVELS))
	var rows: Array = d["levels"]
	return [int((rows[level - 1] as Dictionary)["xp_required"]), int((rows[level] as Dictionary)["xp_required"])]


## 시험이 따로 센 그 스테이지 보드의 보석 수(스테이지 JSON의 entities type gem — 화면의 gem_count와 다른 길)
static func _gems_in(stage_id: StringName) -> int:
	var file: String = "res://modules/adventure_island/stages/%s.json" % String(stage_id).get_slice(".", 1)
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(file))
	var n: int = 0
	for e: Variant in (d.get("entities", []) as Array):
		if String((e as Dictionary).get("type", "")) == "gem":
			n += 1
	return n


# ================================================================================================ 시험
## ① 월드맵 👕(위 막대 「보코」) → 보코 상태 꾸미기 탭. 위 막대 = 받은 값 · 타일 상태 = 카탈로그·진행 그대로(모자 · 장식 칸)
func test_world_map_character_button_opens_wardrobe_with_drawn_values() -> void:
	_open()
	_seed()
	Rig.to_world_map(_s())
	var map: WorldMapScreen = _ui().push(&"world_map", {}) as WorldMapScreen
	await Rig.frames(self, 2)
	var btn: Button = map.get_character_button()
	assert_object(btn).override_failure_message("world map has no 👕 button").is_not_null()
	assert_str(btn.text).is_equal("core.ui.character")   # (P6-I0 Q-EX-2) 👕 글 = WF-04·UI_UX_SPEC 키(탐험 HUD와 한 키)
	assert_object(btn.icon).is_not_null()
	assert_object(map.find_child("TopBar", true, false).find_child("Character", false, false)).is_same(btn)
	btn.pressed.emit()
	await Rig.frames(self, 3)
	var cs := _ui().get_top_screen() as CharacterStatusScreen
	assert_object(cs).override_failure_message("👕 did not open character_status: %s" % str(_ui().get_stack_ids())).is_not_null()
	assert_str(String(cs.get_tab())).is_equal("wardrobe")
	assert_str(cs.get_tab_button(&"wardrobe").theme_type_variation).is_equal("SelectedButton")
	var shown: Dictionary = cs.get_shown()
	var summary: Dictionary = _s().progression.get_profile_summary()
	var span: Array = _xp_span(10)
	assert_int(int(shown["coins"])).is_equal(300)
	assert_int(int(shown["level"])).is_equal(10)
	assert_str(String(shown["title_key"])).is_equal(String(summary["title_key"]))
	assert_str(String(shown["title_key"])).is_equal("core.ui.rank.island_mapper.title")
	assert_int(int(shown["xp_next"])).is_equal(int(span[1]) - 760)
	var bar: Node = cs.find_child("TopBar", true, false)
	assert_str((bar.find_child("Coins", true, false).find_child("Value", true, false) as Label).text).is_equal("300")
	assert_str((bar.find_child("Level", true, false).find_child("Value", true, false) as Label).text).is_equal(
			tr("core.ui.character.level").format({"n": 10}))
	var xp_bar: CharacterStatusScreen.XpBar = bar.find_child("XpBar", true, false) as CharacterStatusScreen.XpBar
	assert_float(xp_bar.ratio).is_equal_approx(float(760 - int(span[0])) / float(int(span[1]) - int(span[0])), 0.001)
	# 모자 칸: 기본 탐험 모자 = 쓰는 중(기본 꾸미기가 있는 칸엔 "벗기" 타일 없음) · 밀짚 80 · 선장 200(XP 715 넘음) = 살 수 있음 · 왕관 = 숨은 배지 보상
	var tiles: Dictionary = shown["tiles"]
	assert_str(String(tiles["core.cos_hat_explorer"])).is_equal("wearing")
	assert_str(String(tiles["core.cos_hat_straw"])).is_equal("buy")
	assert_str(String(tiles["core.cos_hat_captain"])).is_equal("buy")
	assert_str(String(tiles["core.cos_hat_crown"])).is_equal("reward_only")
	assert_object(cs.get_tile(CharacterStatusScreen.TAKE_OFF)).is_null()
	assert_str((cs.get_tile(&"core.cos_hat_straw").find_child("Price", true, false) as Label).text).is_equal("80")
	assert_str(_text(cs.get_tile(&"core.cos_hat_crown").find_child("RewardOnly", true, false))).is_equal(tr("core.ui.banner.shop_secret_reward"))
	assert_array(_texts(cs.get_tile(&"core.cos_hat_crown"))).not_contains([tr("core.ach.three_stars_all.name")])   # 숨은 업적 이름은 안 보임
	assert_array(_texts(cs.get_tile(&"core.cos_hat_explorer"))).contains([tr("core.ui.wardrobe.wearing")])
	assert_str(cs.get_tile(&"core.cos_hat_explorer").theme_type_variation).is_equal("SelectedButton")
	# 장식 칸: 벗기(비었음 = 골라짐) · 깃발·등불 가짐 · 연 = 레벨 15 보상 · 망토·바람개비 = 잠김(XP 1030 — 월드맵 카드와 같은 조건 문장)
	cs.select_slot(&"accessory")
	await Rig.frames(self, 2)
	tiles = cs.get_shown()["tiles"]
	assert_str(String(tiles[String(CharacterStatusScreen.TAKE_OFF)])).is_equal("wearing")
	assert_str(String(tiles["core.cos_acc_flag"])).is_equal("owned")
	assert_str(String(tiles["core.cos_acc_lantern"])).is_equal("owned")
	assert_str(String(tiles["core.cos_acc_kite"])).is_equal("reward_only")
	assert_str(String(tiles["core.cos_acc_cape"])).is_equal("locked")
	assert_str(String(tiles["core.cos_acc_pinwheel"])).is_equal("locked")
	assert_str(_text(cs.get_tile(&"core.cos_acc_kite").find_child("RewardOnly", true, false))).is_equal(
			tr("core.ui.banner.shop_level_reward").format({"n": 15}))
	var cape_line: LocText = cs.get_tile(&"core.cos_acc_cape").find_child("Locked", true, false) as LocText
	assert_str(cape_line.get_key()).is_equal("core.unlock.xp_at_least")
	assert_str(cape_line.text).is_not_empty()
	assert_bool(cape_line.text.contains("1030")).override_failure_message("cape line '%s'" % cape_line.text).is_true()
	assert_object(cs.get_tile(&"core.cos_acc_cape").find_child("Price", true, false)).is_null()                   # 잠긴 것엔 가격을 앞세우지 않음
	assert_array(_texts(cs.get_tile(&"core.cos_acc_flag"))).contains([tr("core.ui.wardrobe.owned"), tr("core.cos.acc_flag.name")])


## ② 사기(선장 모자 200): 확인 상자 기본 초점 = 그만두기 · 본문 = "코인 200개로 살까?" → 사기 → 코인 100 · 저장 가짐·장착 · 소리 coin → equip ·
## 반짝 1 · 미리보기 리그 = 같은 꾸미기 기준 리그. 그다음 옷 칸 별 조끼(150 > 100) = 모자람(50개 더) — 눌러도 확인 상자·소리 없음. 그만두기 = 안 삼
func test_buy_confirm_counts_coins_down_and_equips() -> void:
	_open()
	_seed()
	var sfx: Array = []
	_ui().sfx_requested.connect(func(ref: StringName) -> void: sfx.append(String(ref)))
	var cs: CharacterStatusScreen = await _push({"tab": &"wardrobe"})
	cs.get_tile(&"core.cos_hat_captain").pressed.emit()
	await Rig.frames(self, 2)
	assert_bool(cs.is_confirm_open()).is_true()
	assert_object(get_viewport().gui_get_focus_owner()).is_same(cs.get_confirm_cancel_button())
	var card: Node = cs.find_child("BuyConfirm", true, false)
	assert_str((card.find_child("Body", true, false) as Label).text).is_equal(tr("core.dialog.shop_buy.body").format({"coins": 200}))
	assert_array(_texts(card)).contains_exactly_in_any_order([tr("core.cos.hat_captain.name"), tr("core.dialog.shop_buy.body").format(
			{"coins": 200})])                                                          # 상자 글 = 이름 + 물음 하나(다른 권유 문구 없음 — REQ-SAFE-904)
	assert_str(cs.get_confirm_cancel_button().text).is_equal("core.dialog.shop_buy.cancel")
	assert_str(cs.get_confirm_buy_button().text).is_equal("core.dialog.shop_buy.confirm")
	assert_str(cs.get_confirm_cancel_button().theme_type_variation).is_equal("PrimaryButton")
	cs.get_confirm_buy_button().pressed.emit()
	await Rig.frames(self, 2)
	assert_bool(cs.is_confirm_open()).is_false()
	cs.finish_animation()
	var d: SaveData = _s().save.get_data()
	assert_int(d.coins).is_equal(100)
	assert_array(d.cosmetics_owned).contains(["core.cos_hat_captain"])
	assert_str(String(d.equipped["hat"])).is_equal("core.cos_hat_captain")
	assert_str((cs.find_child("TopBar", true, false).find_child("Coins", true, false).find_child("Value", true, false) as Label).text).is_equal("100")
	var shown: Dictionary = cs.get_shown()
	assert_int(int(shown["coins"])).is_equal(100)
	assert_str(String((shown["tiles"] as Dictionary)["core.cos_hat_captain"])).is_equal("wearing")
	assert_str(String((shown["tiles"] as Dictionary)["core.cos_hat_explorer"])).is_equal("owned")
	assert_array(shown["sfx"] as Array).contains_exactly(["core.sfx.coin", "core.sfx.equip"])
	assert_array(sfx).contains_exactly(["core.sfx.coin", "core.sfx.equip"])
	assert_int(int(shown["sparkles"])).is_equal(1)
	# 미리보기 = 같은 장착을 입힌 기준 리그(LoadoutResolver — 꾸미기 노드 붙는 자리·면 수·몸 색)
	var ref: CharacterRig = RigFactory.from_assets(_s().assets, null, _s().logger).create(&"core.rig.boko", LoadoutResolver.visuals(_s().progression))
	var want: Dictionary = LoadoutResolver.describe(ref)
	ref.free()
	assert_dict(want).contains_keys(["hat", "body_color"])
	assert_dict(LoadoutResolver.describe(cs.get_preview_rig())).is_equal(want)
	# 모자람: 옷 칸 별 조끼 150 > 100 → "50개 더 모으면 돼" · 흐림 · 눌러도 확인 상자 없음
	cs.select_slot(&"outfit")
	await Rig.frames(self, 2)
	assert_str(String((cs.get_shown()["tiles"] as Dictionary)["core.cos_outfit_star_vest"])).is_equal("need_more")
	var vest: Button = cs.get_tile(&"core.cos_outfit_star_vest")
	assert_str(_text(vest.find_child("NeedMore", true, false))).is_equal(tr("core.ui.banner.shop_need_more").format({"n": 50}))
	assert_float(vest.modulate.a).is_less(1.0)
	vest.pressed.emit()
	await Rig.frames(self, 2)
	assert_bool(cs.is_confirm_open()).is_false()
	assert_int(d.coins).is_equal(100)
	# 그만두기: 스카프 80 ≤ 100 → 확인 상자 → 그만두기 → 그대로
	cs.get_tile(&"core.cos_outfit_scarf").pressed.emit()
	await Rig.frames(self, 2)
	assert_bool(cs.is_confirm_open()).is_true()
	cs.get_confirm_cancel_button().pressed.emit()
	await Rig.frames(self, 2)
	assert_bool(cs.is_confirm_open()).is_false()
	assert_int(d.coins).is_equal(100)
	assert_array(d.cosmetics_owned).not_contains(["core.cos_outfit_scarf"])
	assert_array(sfx).contains_exactly(["core.sfx.coin", "core.sfx.equip"])
	assert_object(get_viewport().gui_get_focus_owner()).is_same(cs.get_tile(&"core.cos_outfit_scarf"))   # 초점이 그 타일로 돌아옴


## ② 가진 것 누름 = 바로 입기(소리 equip 한 번) · 벗기 = 칸 비움(옷·장식 칸)
func test_owned_tile_equips_and_take_off_empties_the_slot() -> void:
	_open()
	_seed()
	var cs: CharacterStatusScreen = await _push({"tab": &"wardrobe"})
	cs.select_slot(&"accessory")
	await Rig.frames(self, 2)
	cs.get_tile(&"core.cos_acc_flag").pressed.emit()
	await Rig.frames(self, 2)
	var d: SaveData = _s().save.get_data()
	assert_str(String(d.equipped["accessory"])).is_equal("core.cos_acc_flag")
	assert_str(String((cs.get_shown()["tiles"] as Dictionary)["core.cos_acc_flag"])).is_equal("wearing")
	assert_dict(LoadoutResolver.describe(cs.get_preview_rig())).contains_keys(["accessory"])
	cs.get_tile(CharacterStatusScreen.TAKE_OFF).pressed.emit()
	await Rig.frames(self, 2)
	assert_object(d.equipped["accessory"]).is_null()
	assert_dict(LoadoutResolver.describe(cs.get_preview_rig())).not_contains_keys(["accessory"])
	assert_array(cs.get_shown()["sfx"] as Array).contains_exactly(["core.sfx.equip", "core.sfx.equip"])


## ③ 업적 탭: 얻음(첫 실행 — 날짜) · 숨김(??? + "어떤 업적일까?" — 이름 안 보임) · 아직(조건 문장 · 아이콘 = 테마 ink_disabled) · 개수 줄 · 누름 = 말풍선(← 닫힘)
func test_achievements_tab_draws_earned_date_secret_and_not_yet() -> void:
	_open()
	_seed()
	var cs: CharacterStatusScreen = await _push({"tab": &"achievements"})
	var badges: Dictionary = cs.get_shown()["badges"]
	var total: int = _s().progression.all_achievements().size()
	assert_int(badges.size()).is_equal(total)
	assert_str(String(badges["core.ach_first_run"])).is_equal("earned")
	assert_str(String(badges["core.ach_three_stars_all"])).is_equal("secret")
	assert_str(String(badges["core.ach_first_clear"])).is_equal("not_yet")
	assert_str(_text(cs.find_child("Count", true, false))).is_equal(tr("core.ui.banner.badge_count").format({"n": 1, "total": total}))
	var dd: Dictionary = Time.get_date_dict_from_unix_time(T_EARNED)
	var date: String = "%04d.%02d.%02d" % [int(dd["year"]), int(dd["month"]), int(dd["day"])]
	var earned: Button = cs.get_badge(&"core.ach_first_run")
	assert_str(_text(earned.find_child("Earned", true, false))).is_equal(tr("core.ui.banner.badge_earned").format({"date": date}))
	assert_array(_texts(earned)).contains([tr("core.ach.first_run.name")])
	var secret: Button = cs.get_badge(&"core.ach_three_stars_all")
	assert_array(_texts(secret)).contains(["???", tr("core.ui.banner.badge_secret")])
	assert_array(_texts(secret)).not_contains([tr("core.ach.three_stars_all.name"), tr("core.ach.three_stars_all.desc")])
	var not_yet: Button = cs.get_badge(&"core.ach_first_clear")
	assert_array(_texts(not_yet)).contains([tr("core.ach.first_clear.name"), tr("core.ach.first_clear.desc")])
	var grey: TextureRect = not_yet.find_children("*", "TextureRect", true, false)[0] as TextureRect
	assert_bool(grey is CharacterStatusScreen.GreyIcon).is_true()
	assert_object(grey.texture).is_not_null()
	assert_str(grey.self_modulate.to_html()).is_equal(cs.get_theme_color(&"ink_disabled", UiTokens.PALETTE_TYPE).to_html())
	# 누름 = 말풍선(이름 + 설명 · 얻은 날) · ← = 말풍선만 닫음 · 다시 ← = 화면 닫기(false → UIManager pop)
	earned.pressed.emit()
	await Rig.frames(self, 2)
	assert_bool(cs.is_detail_open()).is_true()
	assert_str(tr(cs.get_detail_name_key())).is_equal(tr("core.ach.first_run.name"))
	assert_str(_text(cs.find_child("Detail", true, false).find_child("Body", true, false))).is_equal(
			tr("core.ui.banner.badge_earned_desc").format({"desc": tr("core.ach.first_run.desc"), "date": date}))
	secret.pressed.emit()
	await Rig.frames(self, 2)
	assert_str(cs.get_detail_name_key()).is_equal("core.ui.banner.badge_secret")
	assert_bool(cs.handle_back()).is_true()
	assert_bool(cs.is_detail_open()).is_false()
	assert_bool(cs.handle_back()).is_false()


## ④ 모음 탭: W1 보석 = 시험이 스테이지 JSON에서 센 수(모은 3) · 칸 글 "순번 · 모음/전체" · 바람방울(견본 — 하나 주움) · 보석 칸 → 스테이지 선택(그 섬)
func test_collection_tab_gems_bells_and_stage_select_destination() -> void:
	_open()
	_seed()
	var picks: Array[Dictionary] = _s().progression.hub_collectibles(BELLS)
	assert_bool(picks.is_empty()).override_failure_message("sample bells module has no wind bells").is_false()
	var first: StringName = &""
	for c: Dictionary in picks:
		if bool(c["visible"]):
			first = StringName(c["collectible_id"])
			break
	assert_bool(_s().progression.pick_collectible(BELLS, first).ok).is_true()
	var cs: CharacterStatusScreen = await _push({"tab": &"collection"})
	var w1_total: int = 0
	var stage_ids: Array[StringName] = _s().worlds.get_world(W1).manifest.stage_list
	for sid: StringName in stage_ids:
		w1_total += _gems_in(sid)
	assert_int(w1_total).is_greater(3)
	var shown: Dictionary = cs.get_shown()
	assert_array(shown["gems"][String(W1)] as Array).is_equal([3, w1_total])
	assert_array(shown["bells"][String(BELLS)] as Array).is_equal([1, picks.size()])
	var section: Node = cs.find_child("World_" + String(W1), true, false)
	assert_str(_text(section.find_child("GemLine", true, false).find_children("*", "Label", true, false)[0])).is_equal(
			tr("core.ui.banner.collection_gems").format({"n": 3, "total": w1_total}))
	var s12: StringName = &"adventure_island.s12"
	var cell: Button = cs.get_gem_cell(s12)
	assert_str(cell.text).is_equal("%d · %d/%d" % [stage_ids.find(s12) + 1, 2, _gems_in(s12)])
	assert_object(cs.get_gem_cell(&"adventure_island.s01")).is_null()                       # 보석 없는 스테이지는 칸 없음
	var dots: CharacterStatusScreen.BellDots = cs.find_child("World_" + String(BELLS), true, false).find_child("Dots", true, false) \
			as CharacterStatusScreen.BellDots
	assert_int(dots.found).is_equal(1)
	assert_int(dots.total).is_equal(picks.size())
	cell.pressed.emit()
	await Rig.frames(self, 3)
	assert_str(_ui().get_stack_ids()[-1]).is_equal("stage_select")
	assert_str(String(_ui().get_top_screen().get_meta(&"screen_id"))).is_equal("stage_select")


## ⑤ 나의 기록: 레벨·칭호·다음 레벨까지 · 코인 · 별(받은 합) · 해낸 스테이지 · 보석 · 바람방울(진행 값 그대로)
func test_record_tab_draws_progress_values() -> void:
	_open()
	_seed()
	var cs: CharacterStatusScreen = await _push({"tab": &"record"})
	var rec: Dictionary = cs.get_shown()["record"]
	var summary: Dictionary = _s().progression.get_profile_summary()
	assert_int(int(rec["coins"])).is_equal(300)
	assert_int(int(rec["stars"])).is_equal(32)                                 # s01~s10 ★3 + s12 ★2
	assert_int(int(summary["stars_total"])).is_equal(32)
	assert_int(int(rec["stages"])).is_equal(11)
	assert_int(int(rec["gems"])).is_equal(3)
	assert_int(int(rec["bells"])).is_equal(0)
	assert_str(_text(cs.find_child("Stars", true, false).find_children("*", "Label", true, false)[0])).is_equal(
			tr("core.ui.banner.character_stars").format({"n": 32}))
	assert_str(_text(cs.find_child("RankTitle", true, false))).is_equal(tr("core.ui.rank.island_mapper.title"))
	var span: Array = _xp_span(10)
	assert_str(_text(cs.find_child("XpNext", true, false))).is_equal(tr("core.ui.banner.character_xp_next").format({"n": int(span[1]) - 760}))


## ⑥ 읽기 전용 저장(더 새 버전 — M-5): 입기·사기를 눌러도 저장·장착·코인 그대로 + 안내 토스트 core.ui.toast.cannot_save_now(쓰기 실패 토스트 아님)
func test_read_only_save_changes_nothing_and_says_why() -> void:
	var data := SaveData.create_default(T_EARNED)
	data.schema_version = 99
	data.coins = 300
	data.cosmetics_owned = ["core.cos_acc_flag"]
	_open(JSON.stringify(data.to_dict()))
	assert_bool(_s().save.is_read_only()).is_true()
	var cs: CharacterStatusScreen = await _push({"tab": &"wardrobe"})
	cs.select_slot(&"accessory")
	await Rig.frames(self, 2)
	cs.get_tile(&"core.cos_acc_flag").pressed.emit()
	await Rig.frames(self, 2)
	assert_object(_s().save.get_data().equipped["accessory"]).is_null()
	assert_array(Array(_ui().get_toast_keys())).contains(["core.ui.toast.cannot_save_now"])
	assert_str(String(cs.get_shown()["last_refusal"])).is_equal("save_read_only")
	assert_int(int(cs.get_shown()["sparkles"])).is_equal(0)
	assert_array(cs.get_shown()["sfx"] as Array).is_empty()
	cs.select_slot(&"hat")
	await Rig.frames(self, 2)
	cs.get_tile(&"core.cos_hat_straw").pressed.emit()
	await Rig.frames(self, 2)
	cs.get_confirm_buy_button().pressed.emit()
	await Rig.frames(self, 2)
	assert_int(_s().save.get_data().coins).is_equal(300)
	assert_array(_s().save.get_data().cosmetics_owned).not_contains(["core.cos_hat_straw"])
	assert_array(Array(_ui().get_toast_keys())).not_contains(["core.ui.toast.save_failed"])


## @test-id BUG-0145
## (D-193 검토) 미리보기는 처음부터 **얼굴이 아이 쪽** — 전에는 등을 보인 채 열려 9초쯤 돌아야 얼굴이 나왔고, 움직임 줄이기면 영영 나오지 않았다.
## 5초를 흘려도 얼굴이 보이고, 돌려 놓은 뒤 옷을 입으면 다시 앞을 본다(움직임 줄이기 = 바로). 드래그는 그대로 돌린다
func test_preview_faces_the_child_from_the_first_frame() -> void:
	for still: bool in [false, true]:
		_open()
		_seed()
		_s().save.get_data().cosmetics_owned.append("core.cos_hat_captain")
		_s().settings.set_value(&"accessibility", &"reduce_motion", still)
		var cs: CharacterStatusScreen = await _push({})
		assert_float(_facing(cs)).override_failure_message("reduce_motion %s" % still).is_greater(0.75)
		for k: int in range(50):
			cs._process(0.1)
			assert_float(_facing(cs)).is_greater(0.7)
		var press := InputEventMouseButton.new()
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = true
		cs._on_preview_input(press)
		var move := InputEventMouseMotion.new()
		move.relative = Vector2(300.0, 0.0)
		cs._on_preview_input(move)
		press.pressed = false
		cs._on_preview_input(press)
		assert_float(_facing(cs)).is_less(0.0)                 # 아이가 등 쪽으로 돌렸다
		cs._process(0.5)
		assert_float(_facing(cs)).is_less(0.0)                 # 놓자마자 되돌아가지 않는다
		cs.get_tile(&"core.cos_hat_captain").pressed.emit()
		if not still:
			for k: int in range(20):
				cs._process(0.1)
		assert_float(_facing(cs)).is_greater(0.75)
		await after_test()


## 보코의 앞이 카메라를 보는 정도(1 = 똑바로 · 0 = 옆 · −1 = 등)
func _facing(cs: CharacterStatusScreen) -> float:
	var rig: Node3D = cs.get_preview_rig()
	var cam: Camera3D = cs.get_preview_viewport().get_camera_3d()
	var to_eye: Vector3 = cam.global_position - rig.global_position
	to_eye.y = 0.0
	return (-rig.global_basis.z).normalized().dot(to_eye.normalized())


## (그래픽 점검 0.5.0) 미리보기 그림은 화질과 상관없이 가장자리를 다듬고(메뉴의 보코 · 초상과 같은 4×), 알파가 곱해진 색으로 화면에 얹는다 —
## 전에는 계단이 지고, 우주 헬멧(반투명 구)이 잿빛 공으로 보였다
func test_preview_edges_are_smooth_and_glass_blends_with_the_backdrop() -> void:
	_open()
	_seed()
	Rig.to_world_map(_s())
	_ui().push(&"world_map", {})
	var cs: CharacterStatusScreen = await _push({"tab": "wardrobe"})
	var vp: SubViewport = cs.get_preview_viewport()
	assert_bool(vp.transparent_bg).is_true()
	for q: StringName in QualityPresets.QUALITIES:
		_s().settings.set_value(&"display", &"quality", String(q))
		assert_int(vp.msaa_3d).override_failure_message("quality %s" % q).is_equal(Viewport.MSAA_4X)
	var over := (vp.get_parent() as SubViewportContainer).material as CanvasItemMaterial
	assert_object(over).override_failure_message("a glass hat turns grey without premultiplied blending").is_not_null()
	assert_int(over.blend_mode).is_equal(CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA)


## ⑦ 닫으면 미리보기 해제: SubViewport(own_world_3d) · 리그가 트리에서 떨어져 해제된다(인스턴스 무효)
func test_preview_is_released_when_the_screen_closes() -> void:
	_open()
	_seed()
	Rig.to_world_map(_s())
	_ui().push(&"world_map", {})
	var cs: CharacterStatusScreen = await _push({})
	var vp: SubViewport = cs.get_preview_viewport()
	assert_object(vp).is_not_null()
	assert_bool(vp.own_world_3d).is_true()
	var rig: CharacterRig = cs.get_preview_rig()
	assert_object(rig).is_not_null()
	assert_bool(rig.is_inside_tree()).is_true()
	assert_bool(vp.get_camera_3d() != null).is_true()
	var vp_id: int = vp.get_instance_id()
	var rig_id: int = rig.get_instance_id()
	var cs_id: int = cs.get_instance_id()
	assert_bool(cs.get_back_button().is_visible_in_tree()).is_true()
	cs.get_back_button().pressed.emit()
	await Rig.frames(self, 3)
	assert_str(_ui().get_stack_ids()[-1]).is_equal("world_map")
	assert_bool(is_instance_id_valid(vp_id)).is_false()
	assert_bool(is_instance_id_valid(rig_id)).is_false()
	assert_bool(is_instance_id_valid(cs_id)).is_false()


## (CR-AX-4) 직접 그리는 색 = 테마 색 묶음 BokoPalette — 고대비를 켜면 아직 배지 회색 · XP 막대 채움이 고대비 값으로(다시 그림 — THEME_CHANGED)
func test_direct_drawn_colours_follow_high_contrast() -> void:
	_open()
	_seed()
	var cs: CharacterStatusScreen = await _push({"tab": &"achievements"})
	var grey: TextureRect = cs.get_badge(&"core.ach_first_clear").find_children("*", "TextureRect", true, false)[0] as TextureRect
	var bar: Control = cs.find_child("XpBar", true, false) as Control
	assert_str(grey.self_modulate.to_html()).is_equal(UiTokens.INK_DISABLED.to_html())
	assert_str((bar.call(&"_palette", &"brand_blue", Color.BLACK) as Color).to_html()).is_equal(UiTokens.BRAND_BLUE.to_html())
	_ui().apply_high_contrast(true)
	await Rig.frames(self, 2)
	assert_str(grey.self_modulate.to_html()).is_equal(UiTokens.HC_INK_DISABLED.to_html())
	assert_str((bar.call(&"_palette", &"brand_blue", Color.BLACK) as Color).to_html()).is_equal(UiTokens.HC_BRAND_BLUE.to_html())
	_ui().apply_high_contrast(false)
	await Rig.frames(self, 2)
	assert_str(grey.self_modulate.to_html()).is_equal(UiTokens.INK_DISABLED.to_html())


## ⑧ 넘침 없음: LAYOUTS × 글자 보통·크게 × ko·en·xx — 탭 넷(꾸미기는 모자·장식 칸)의 위 막대 · 탭 · 타일 · 줄 글이 화면·타일 안에 다 보이고, 구매 확인
## 상자도 화면 안. 월드맵 위 막대(👕 더함)도 화면 안(고치기 전: Compact xx에서 ⚙이 화면 밖 1086+277 > 1280 — 넘칠 때만 아이콘만, ko·en 보통 글자는 글 그대로)
func test_fits_compact_large_text_and_pseudo_locale() -> void:
	_open()
	_seed()
	Rig.to_world_map(_s())
	_ui().replace(&"main_menu", {})                     # 바탕(pop이 남기는 화면) — 월드맵·보코 상태는 조합마다 새로 push
	if not _s().localization.is_pseudo_locale_registered():
		assert_bool(_s().localization.register_pseudo_locale().ok).is_true()
	var problems := PackedStringArray()
	for layout: Array in LAYOUTS:
		var manual: float = float(layout[1])
		_s().settings.set_value(&"display", &"ui_scale_auto", manual == 0.0)
		if manual > 0.0:
			_s().settings.set_value(&"display", &"ui_scale", manual)
		_ui().window_size_override = layout[0] as Vector2i
		_ui().recompute_scale()
		await Rig.frames(self, 2)
		for text_size: String in ["normal", "large"]:
			_ui().apply_text_size(text_size)
			for lang: String in LANGS:
				_s().localization.set_locale(lang)
				var where: String = "%s@%s/%s/%s" % [str(layout[0]), str(layout[1]), text_size, lang]
				var map: WorldMapScreen = _ui().push(&"world_map", {}) as WorldMapScreen
				await Rig.frames(self, 3)
				var view: Rect2 = map.get_viewport_rect()
				if text_size == "normal" and lang != "xx" and map.get_character_button().text != "core.ui.character":
					problems.append("%s 👕 lost its text in a real language at normal size" % where)   # 아이콘만은 넘칠 때뿐
				if map.get_character_button().text.is_empty() and map.get_character_button().tooltip_text != "core.ui.character":
					problems.append("%s icon-only 👕 has no tooltip" % where)
				for c: Node in map.find_child("TopBar", true, false).get_children():
					var r: Rect2 = (c as Control).get_global_rect()
					if not view.grow(0.5).encloses(r):
						problems.append("%s world map top bar %s %s outside %s" % [where, c.name, str(r), str(view)])
				for st: Array in [[&"wardrobe", &"hat"], [&"wardrobe", &"accessory"], [&"record", &""], [&"achievements", &""], [&"collection", &""]]:
					var cs: CharacterStatusScreen = _ui().push(SCREEN, {"tab": st[0]}) as CharacterStatusScreen
					if st[1] != &"":
						cs.select_slot(st[1])
					await Rig.frames(self, 3)
					problems.append_array(_fit_problems(cs, "%s/%s/%s" % [where, String(st[0]), String(st[1])]))
					if st[1] == &"hat":
						cs.open_confirm(&"core.cos_hat_captain")
						await Rig.frames(self, 2)
						var card: Control = cs.find_child("BuyConfirm", true, false).find_child("Card", true, false) as Control
						if not view.grow(0.5).encloses(card.get_global_rect()):
							problems.append("%s confirm card %s outside %s" % [where, str(card.get_global_rect()), str(view)])
						problems.append_array(_inside(card, card.get_global_rect(), "%s confirm" % where))
						cs.close_confirm()
					_ui().pop()
				_ui().pop()
	_s().localization.set_locale("ko")
	assert_array(Array(problems)).override_failure_message("\n".join(problems.slice(0, 25))).is_empty()


## ⑨ 넘김 영역 아래 끝(UX-R05 · UX-H13): 실제 네 섬(UX-H 순회와 같은 셸) · Compact 1280×720 · 큰 글자에서, 화면을 연 **뒤** 언어를 바꿔도(en → ko —
## Content 높이는 같고 섹션 자리만 바뀜) 첫 화면 아래 끝이 누를 것을 64 px 미만으로 자르지 않는다. 고치기 전: ko에서 섬 2 보석 칸 넷이 37 px만 보임(EdgePad가
## Content 크기 바뀜에만 걸려 있었음). 탭 넷 모두.
## (P6-I0) 판별력은 콘텐츠와 무관하게: 옛 기준 경우("collection en→ko"에서 EdgePad가 켜져야 함)는 그때 네 섬 콘텐츠의 자리에 기댔다 — 단계 1.5 콘텐츠
## 미리 합치기(바람방울 · 보석 칸 바뀜)에서 그 경우가 더는 잘리지 않아 실패. → 언어 바꿈 순회는 "조각 0"만 재고, EdgePad가 실제로 일하는지는
## Content 맨 위 시험 틈을 8 px씩 키워 누를 것이 첫 화면 아래 끝을 지나가게 해서 잰다(_shift_sweep — 어느 틈에선가 켜지고 어느 틈에서도 조각 0)
func test_scroll_edge_never_leaves_a_sliver_after_a_language_switch() -> void:
	var sh: ShellFixture = await ScreenTour.open_shell(self)
	var ui: UIManager = sh.ui()
	sh.services.settings.set_value(&"accessibility", &"text_size", "large")
	ui.window_size_override = Vector2i(1280, 720)
	ui.recompute_scale()
	var problems := PackedStringArray()
	var guarded: Array[String] = []
	for tab: StringName in [&"collection", &"achievements", &"wardrobe", &"record"]:
		for order: Array in [["en", "ko"], ["ko", "en"]]:
			sh.services.settings.set_locale(String(order[0]))
			await sh.frames(3)
			var cs: CharacterStatusScreen = ui.push(SCREEN, {"tab": tab}) as CharacterStatusScreen
			await sh.frames(3)
			sh.services.settings.set_locale(String(order[1]))
			await sh.frames(3)
			var where: String = "%s %s→%s" % [tab, order[0], order[1]]
			problems.append_array(_sliver_problems(cs, where))
			if (cs.find_child("EdgePad", true, false) as Control).visible:
				guarded.append(where)
			ui.pop()
			await sh.frames(2)
	sh.services.settings.set_locale("ko")
	var shifted: Array = await _shift_sweep(sh, ui, &"collection")
	problems.append_array(shifted[1] as PackedStringArray)
	sh.services.settings.set_value(&"accessibility", &"text_size", "normal")
	ui.window_size_override = Vector2i.ZERO
	ui.recompute_scale()
	await sh.close()
	prints("CS_EDGE guarded=%s shift_guarded=%d" % [str(guarded), int(shifted[0])])
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()
	assert_int(int(shifted[0])).override_failure_message("EdgePad never engaged while a tile crossed the bottom edge").is_greater(0)


## Content 맨 위에 시험 틈(Control)을 0에서 넘김 영역 높이까지 8 px씩 키운다 — 누를 것마다 첫 화면 아래 끝을 한 번은 지나간다. → [EdgePad가 켜진 수, 조각 문제]
func _shift_sweep(sh: ShellFixture, ui: UIManager, tab: StringName) -> Array:
	var cs: CharacterStatusScreen = ui.push(SCREEN, {"tab": tab}) as CharacterStatusScreen
	await sh.frames(3)
	var content: Control = cs.find_child("Content", true, false) as Control
	var scroll: ScrollContainer = cs.find_child("Scroll", true, false) as ScrollContainer
	var pad: Control = cs.find_child("EdgePad", true, false) as Control
	var gap := Control.new()
	gap.name = "TestShift"
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(gap)
	content.move_child(gap, 0)
	var engaged: int = 0
	var out := PackedStringArray()
	var reach: int = int(scroll.size.y + (pad.size.y if pad.visible else 0.0)) + 8
	for h: int in range(0, reach, 8):
		gap.custom_minimum_size = Vector2(0.0, float(h))
		await sh.frames(3)
		out.append_array(_sliver_problems(cs, "%s shift %d" % [tab, h]))
		if pad.visible:
			engaged += 1
	ui.pop()
	await sh.frames(2)
	return [engaged, out]


## 넘김 영역(scroll 0)이 자른 누를 것: 보이는 부분이 있으면 가로·세로 64 이상(다 가려진 것은 넘겨서 봄 — 판정 밖)
static func _sliver_problems(cs: CharacterStatusScreen, where: String) -> PackedStringArray:
	var out := PackedStringArray()
	var scroll: ScrollContainer = cs.find_child("Scroll", true, false) as ScrollContainer
	if scroll.scroll_vertical != 0:
		out.append("%s scroll is not at the top (%d)" % [where, scroll.scroll_vertical])
	var sr: Rect2 = scroll.get_global_rect()
	for n: Node in cs.find_child("Content", true, false).find_children("*", "BaseButton", true, false):
		var b: BaseButton = n as BaseButton
		if not b.is_visible_in_tree():
			continue
		var seen: Rect2 = b.get_global_rect().intersection(sr)
		if seen.has_area() and (seen.size.y < float(UiTokens.TARGET_MIN) - 0.5 or seen.size.x < float(UiTokens.TARGET_MIN) - 0.5):
			out.append("%s %s shows only %s of %s" % [where, b.name, str(seen.size), str(b.size)])
	return out


## 화면 하나의 넘침: 위 막대 · 탭이 화면 안 · 내용(넘김 영역 안 — 세로는 넘겨 봄, 가로는 넘김 없음)의 타일·글이 넘김 영역 폭 안 · 타일 안 글이 타일 안
func _fit_problems(cs: CharacterStatusScreen, where: String) -> PackedStringArray:
	var out := PackedStringArray()
	var view: Rect2 = cs.get_viewport_rect()
	for path: String in ["TopBar", "Tabs", "Preview"]:
		var n: Control = cs.find_child(path, true, false) as Control
		var parts: Array[Node] = [n]
		parts.append_array(n.get_children())
		for c: Node in parts:
			var ctl := c as Control
			if ctl != null and ctl.is_visible_in_tree() and not view.grow(0.5).encloses(ctl.get_global_rect()):
				out.append("%s %s %s outside the screen %s" % [where, String(cs.get_path_to(ctl)), str(ctl.get_global_rect()), str(view)])
	var scroll: ScrollContainer = cs.find_child("Scroll", true, false) as ScrollContainer
	var sr: Rect2 = scroll.get_global_rect()
	if not view.grow(0.5).encloses(sr):
		out.append("%s scroll %s outside the screen" % [where, str(sr)])
	out.append_array(_sliver_problems(cs, where))
	for c: Node in cs.find_child("Content", true, false).find_children("*", "Control", true, false):
		var ctl := c as Control
		if not ctl.is_visible_in_tree():
			continue
		var r: Rect2 = ctl.get_global_rect()
		if r.has_area() and (r.position.x < sr.position.x - 0.5 or r.end.x > sr.end.x + 0.5):
			out.append("%s %s %s wider than the scroll area %s" % [where, String(cs.get_path_to(ctl)), str(r), str(sr)])
		if ctl is Button and (ctl.name.begins_with("Item_") or ctl.name.begins_with("Badge_") or ctl.name == "TakeOff"):
			out.append_array(_inside(ctl, r, "%s %s" % [where, ctl.name]))
		if ctl is Label and (ctl as Label).autowrap_mode != TextServer.AUTOWRAP_OFF \
				and (ctl as Label).get_visible_line_count() < (ctl as Label).get_line_count():
			out.append("%s %s shows %d of %d lines" % [where, String(cs.get_path_to(ctl)), (ctl as Label).get_visible_line_count(),
					(ctl as Label).get_line_count()])
	return out


## 판 안 넘침(test_fh_menus._inside_problems와 같은 규칙): 줄바꿈 글 숨은 줄 없음 · 보이는 Control 사각형이 판 안
static func _inside(root: Control, box: Rect2, where: String) -> PackedStringArray:
	var out := PackedStringArray()
	for c: Node in root.find_children("*", "Control", true, false):
		var ctl := c as Control
		if not ctl.is_visible_in_tree():
			continue
		if ctl is Label and (ctl as Label).autowrap_mode != TextServer.AUTOWRAP_OFF \
				and (ctl as Label).get_visible_line_count() < (ctl as Label).get_line_count():
			out.append("%s: %s shows %d of %d lines ('%s')" % [where, String(root.get_path_to(ctl)), (ctl as Label).get_visible_line_count(),
					(ctl as Label).get_line_count(), (ctl as Label).text])
		var r: Rect2 = ctl.get_global_rect()
		if r.has_area() and not box.grow(0.5).encloses(r):
			out.append("%s: %s %s spills out of %s" % [where, String(root.get_path_to(ctl)), str(r), str(box)])
	return out
