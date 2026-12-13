extends GdUnitTestSuite
## 꾸미기 사기·입기·벗기·장착 꼴 — RW-T20(TEST_PLAN §3.2 · ARCHITECTURE §5.14.10 PS-6·PS-7·PS-8 · DATA_MODEL §11 Core 카탈로그 꼴 · GAME_DESIGN §7.6). P6-PR.
## 조립 = TestServices(제품 CompositionRoot 그대로) + **실제 Core 데이터**(CoreDataLoader — core/data/progression/cosmetics.json·achievements.json·
##   rewards.json·xp_levels.json). 모듈 0개(Core 꾸미기만 — 모듈 꾸미기 합치기는 test_core_progression_catalog.gd).
## 대역(Mock): InMemorySaveStorage(쓰기 수·쓰기 실패 주입) · FakeClock · FakePlatform · FakeTranslation · FakeAssetLoader · MemoryLogSink.
## 진행 값(코인·XP)은 시험이 저장 메모리(SaveData)에 직접 넣는다 — 상점 규칙만 본다(코인을 버는 길은 RW-T01~T18).

const STRAW: StringName = &"core.cos_hat_straw"            # 상점 80 · 처음부터
const EXPLORER: StringName = &"core.cos_hat_explorer"      # 기본(default — 늘 가짐, 살 수 없음)
const CORAL: StringName = &"core.cos_color_coral"          # 기본 몸 색
const BOWTIE: StringName = &"core.cos_outfit_bowtie"       # 상점 80 · 잠김(XP 370 — W2 열림, 메모 N-PR)
const FLAG: StringName = &"core.cos_acc_flag"              # 보상(Lv 5) — 살 수 없음
const KITE: StringName = &"core.cos_acc_kite"              # 보상(Lv 15)
const CROWN: StringName = &"core.cos_hat_crown"            # 업적 보상 — 살 수 없음
const ELEMENT_KEYS: Array[String] = ["can_buy", "cosmetic_id", "equipped", "locked", "owned", "price_coins", "slot"]

var _clock: FakeClock = null
var _log: MemoryLogSink = null
var _storage: InMemorySaveStorage = null
var _s: AppServices = null
var _changes: Array[ProgressChange] = []


func before_test() -> void:
	_clock = FakeClock.new()
	_log = MemoryLogSink.new()
	_storage = InMemorySaveStorage.new(_clock)
	_changes.clear()


func after_test() -> void:
	if _s != null:
		_s.dispose()
		_s = null
	assert_array(_log.unconsumed_errors()).is_empty()


func _build(load_save: bool = true) -> AppServices:
	var s: AppServices = TestServices.build({"clock": _clock, "log": _log, "save_storage": _storage, "core_data": CoreDataLoader.new()})
	assert_array(s.boot_errors).is_empty()
	if load_save:
		s.save.load_or_create()
	s.events.progress_changed.connect(func(c: ProgressChange) -> void: _changes.append(c))
	return s


func _writes() -> int:
	return _storage.write_ops_for(SaveManager.DOC)


func _code(r: Result) -> String:
	return "ok" if r.ok else String(r.error.code)


func _kinds() -> Array[String]:
	var out: Array[String] = []
	for c: ProgressChange in _changes:
		out.append(String(c.kind))
	return out


func _loadout_ids() -> Dictionary:
	var out: Dictionary = {}
	var l: Dictionary = _s.progression.get_loadout()
	for slot: StringName in l.keys():
		var c: CosmeticDefinition = l[slot]
		out[String(slot)] = "" if c == null else String(c.cosmetic_id)
	return out


func _row(id: StringName) -> Dictionary:
	for e: Dictionary in _s.progression.list_cosmetics():
		if e["cosmetic_id"] == id:
			return e
	return {}


## @test-id RW-T20
func test_cosmetic_buy_equip_rules() -> void:
	_s = _build()
	var data: SaveData = _s.save.get_data()
	# 처음 장착 꼴 = 칸마다 기본(PS-8 · N-S-10): 모자 = 탐험 모자 · 몸 색 = 보코 코랄 · 옷·액세서리 = 없음
	assert_dict(_loadout_ids()).is_equal({"hat": String(EXPLORER), "outfit": "", "body_color": String(CORAL), "accessory": ""})
	# ① 코인 모자람 → not_enough_coins · 저장 0 · 코인 그대로
	var w0: int = _writes()
	var r: Result = _s.progression.buy_cosmetic(STRAW)
	assert_str(_code(r)).is_equal("not_enough_coins")
	assert_int(int(r.error.args["price"])).is_equal(80)
	assert_int(_writes()).is_equal(w0)
	assert_int(data.coins).is_equal(0)
	assert_bool(bool(_row(STRAW)["can_buy"])).is_false()
	# ② 코인 충분 → 성공 · 코인이 한 번 줄고 저장 1회(PS-7) · progress_changed wallet + cosmetic
	data.coins = 500
	assert_bool(bool(_row(STRAW)["can_buy"])).is_true()
	_changes.clear()
	r = _s.progression.buy_cosmetic(STRAW)
	assert_str(_code(r)).is_equal("ok")
	assert_int(int(r.value)).is_equal(420)
	assert_int(data.coins).is_equal(420)
	assert_int(_writes()).is_equal(w0 + 1)
	assert_bool(_s.save.get_progress_view().owns_cosmetic(STRAW)).is_true()
	assert_array(_kinds()).contains_exactly(["wallet", "cosmetic"])
	assert_bool(bool(_row(STRAW)["owned"])).is_true()
	# ③ 이미 가짐 → already_owned · 저장 0 · 코인 그대로
	r = _s.progression.buy_cosmetic(STRAW)
	assert_str(_code(r)).is_equal("already_owned")
	assert_int(_writes()).is_equal(w0 + 1)
	assert_int(data.coins).is_equal(420)
	# ④ 파는 물건 아님(기본 · 레벨 보상 · 업적 보상) → not_for_sale
	for id: StringName in [EXPLORER, FLAG, CROWN]:
		assert_str(_code(_s.progression.buy_cosmetic(id))).override_failure_message(String(id)).is_equal("not_for_sale")
		assert_int(int(_row(id)["price_coins"])).is_equal(-1)
		assert_bool(bool(_row(id)["can_buy"])).is_false()
	assert_int(_writes()).is_equal(w0 + 1)
	# ⑤ 잠김(XP 370 전) → cosmetic_locked · list_cosmetics locked = UnlockStatus · 코인 그대로. XP가 차면 산다
	assert_object(_row(BOWTIE)["locked"]).is_not_null()
	assert_bool(bool(_row(BOWTIE)["can_buy"])).is_false()
	assert_str(_code(_s.progression.buy_cosmetic(BOWTIE))).is_equal("cosmetic_locked")
	assert_int(_writes()).is_equal(w0 + 1)
	assert_int(data.coins).is_equal(420)
	data.xp_total = 370
	assert_object(_row(BOWTIE)["locked"]).is_null()
	assert_str(_code(_s.progression.buy_cosmetic(BOWTIE))).is_equal("ok")
	assert_int(data.coins).is_equal(340)
	assert_int(_writes()).is_equal(w0 + 2)
	# ⑥ 모르는 id → cosmetic_unknown
	assert_str(_code(_s.progression.buy_cosmetic(&"core.cos_no_such"))).is_equal("cosmetic_unknown")
	# ⑦ 안 가진 것 입기 → not_owned · 저장 0
	assert_str(_code(_s.progression.equip_cosmetic(KITE))).is_equal("not_owned")
	assert_int(_writes()).is_equal(w0 + 2)
	# ⑧ 입기 → 저장 1회 · 장착 꼴 · 목록 equipped
	_changes.clear()
	assert_str(_code(_s.progression.equip_cosmetic(STRAW))).is_equal("ok")
	assert_int(_writes()).is_equal(w0 + 3)
	assert_str(String(data.equipped["hat"])).is_equal(String(STRAW))
	assert_str(String(_loadout_ids()["hat"])).is_equal(String(STRAW))
	assert_bool(bool(_row(STRAW)["equipped"])).is_true()
	assert_bool(bool(_row(EXPLORER)["equipped"])).is_false()
	assert_array(_kinds()).contains_exactly(["cosmetic"])
	assert_str(_code(_s.progression.equip_cosmetic(STRAW))).is_equal("ok")          # 이미 입음 = 쓰기 없음
	assert_int(_writes()).is_equal(w0 + 3)
	assert_str(_code(_s.progression.equip_cosmetic(BOWTIE))).is_equal("ok")
	assert_str(String(_loadout_ids()["outfit"])).is_equal(String(BOWTIE))
	# ⑨ 벗기 → 그 칸 = null(저장) · 보이는 모습 = 기본 Core 꾸미기
	assert_str(_code(_s.progression.unequip_slot(&"hat"))).is_equal("ok")
	assert_object(data.equipped["hat"]).is_null()
	assert_str(String(_loadout_ids()["hat"])).is_equal(String(EXPLORER))
	assert_str(_code(_s.progression.unequip_slot(&"outfit"))).is_equal("ok")
	assert_str(String(_loadout_ids()["outfit"])).is_equal("")
	var w1: int = _writes()
	assert_str(_code(_s.progression.unequip_slot(&"outfit"))).is_equal("ok")         # 이미 빈 칸 = 쓰기 없음
	assert_str(_code(_s.progression.unequip_slot(&"cape"))).is_equal("bad_slot")
	assert_int(_writes()).is_equal(w1)
	# 기본 꾸미기는 늘 가진 것 — 입을 수 있다(= 그 칸 null: 저장 소유 목록에도 장착에도 id를 쓰지 않는다 — DATA_MODEL §12 equipped ⊂ owned)
	assert_str(_code(_s.progression.equip_cosmetic(STRAW))).is_equal("ok")
	assert_str(_code(_s.progression.equip_cosmetic(EXPLORER))).is_equal("ok")
	assert_object(data.equipped["hat"]).is_null()
	assert_str(String(_loadout_ids()["hat"])).is_equal(String(EXPLORER))
	assert_bool(data.cosmetics_owned.has(String(EXPLORER))).is_false()
	# ⑩ 게임 코인 밖의 값 0: 목록 원소 키가 정본 그대로(화폐·결제 칸 없음) · 가격은 코인 정수 또는 −1
	for e: Dictionary in _s.progression.list_cosmetics():
		var keys: Array = e.keys()
		keys.sort()
		assert_array(keys).is_equal(ELEMENT_KEYS)
		assert_int(typeof(e["price_coins"])).is_equal(TYPE_INT)
	# ⑪ 읽기 전용 저장(M-5 — 새 빌드가 쓴 저장) → save_read_only · 아무것도 안 바뀜 · 저장 0
	_s.dispose()
	_s = null
	_storage = InMemorySaveStorage.new(_clock)
	var newer := SaveData.create_default(_clock.unix_now())
	newer.schema_version = 99
	newer.coins = 500
	newer.cosmetics_owned = [String(STRAW)]
	_storage.put_text(SaveManager.DOC, SaveStoragePort.Copy.PRIMARY, JSON.stringify(newer.to_dict()))
	_s = _build()
	assert_bool(_s.save.is_read_only()).is_true()
	var ro: SaveData = _s.save.get_data()
	var before: Dictionary = ro.to_dict()
	var w2: int = _writes()
	assert_str(_code(_s.progression.buy_cosmetic(&"core.cos_color_ocean"))).is_equal("save_read_only")
	assert_str(_code(_s.progression.equip_cosmetic(STRAW))).is_equal("save_read_only")
	assert_str(_code(_s.progression.unequip_slot(&"hat"))).is_equal("save_read_only")
	assert_int(_writes()).is_equal(w2)
	assert_dict(ro.to_dict()).is_equal(before)


## 쓰기 실패(E-7 — 처음 생긴 코인 쓰는 길): 사기·입기가 save_now ≠ OK면 바꾼 것을 모두 되돌린다("돈만 빠짐" 없음). 정본 코드 표 밖 save_write_failed(N-PR)
func test_write_failure_rolls_back_purchase_and_equip() -> void:
	_s = _build()
	var data: SaveData = _s.save.get_data()
	data.coins = 100
	_changes.clear()
	_storage.fail_next_write()
	var r: Result = _s.progression.buy_cosmetic(STRAW)
	assert_str(_code(r)).is_equal("save_write_failed")
	assert_int(int(r.error.args["error"])).is_not_equal(OK)
	assert_int(data.coins).is_equal(100)
	assert_bool(data.cosmetics_owned.has(String(STRAW))).is_false()
	assert_array(_changes).is_empty()                                                  # 알림은 저장 뒤에만
	_log.consume_all_errors()
	r = _s.progression.buy_cosmetic(STRAW)                                             # 다시 하면 된다
	assert_str(_code(r)).is_equal("ok")
	assert_int(data.coins).is_equal(20)
	_storage.fail_next_write()
	assert_str(_code(_s.progression.equip_cosmetic(STRAW))).is_equal("save_write_failed")
	assert_object(data.equipped["hat"]).is_null()
	_log.consume_all_errors()


## 불러오기 전(SM-10) = save_unavailable — 사기·입기·벗기 모두, 업적 평가·플레이 시간은 아무것도 안 함(PS-6)
func test_unloaded_save_is_unavailable() -> void:
	_s = _build(false)
	assert_str(_code(_s.progression.buy_cosmetic(STRAW))).is_equal("save_unavailable")
	assert_str(_code(_s.progression.equip_cosmetic(EXPLORER))).is_equal("save_unavailable")
	assert_str(_code(_s.progression.unequip_slot(&"hat"))).is_equal("save_unavailable")
	assert_array(_s.progression.evaluate_achievements(&"load")).is_empty()
	_s.progression.add_play_time(30)
	assert_int(_writes()).is_equal(0)
	_log.consume_all_errors()


## 해석할 수 없는 장착 id(모듈이 빠짐)·다른 칸 정의 = 그 칸 기본 모습 — 저장 값은 그대로 둔다(PS-8 · 브리프 주의)
func test_unresolvable_equip_shows_default_and_keeps_data() -> void:
	_s = _build()
	var data: SaveData = _s.save.get_data()
	data.equipped["hat"] = "gone_world.cos_hat_x"
	data.equipped["accessory"] = String(STRAW)                                       # 모자를 액세서리 칸에(다른 칸 정의)
	assert_dict(_loadout_ids()).is_equal({"hat": String(EXPLORER), "outfit": "", "body_color": String(CORAL), "accessory": ""})
	assert_str(String(data.equipped["hat"])).is_equal("gone_world.cos_hat_x")
	assert_str(String(data.equipped["accessory"])).is_equal(String(STRAW))
