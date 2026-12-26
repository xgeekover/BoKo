extends GdUnitTestSuite
## 놀이 친구(0.6.0 — ADR-0031): 한 컴퓨터에서 아이마다 자기 진행 · 스튜디오 · 설정. 아이의 기록이 **섞이거나 사라지지 않는가**를 본다.
## **실물**: 제품 조립(CompositionRoot) — ProfileService · SaveManager · SettingsService · StudioService · ProgressionService.
## **대역**: TestServices(FakeClock · InMemorySaveStorage + InMemoryStudioShelf — 파일 이름과 자리는 제품 규칙 SaveFileNames 그대로).

const P1: StringName = &"p1"
const P2: StringName = &"p2"

var _s: AppServices = null
var _disk: InMemorySaveStorage = null
var _clock: FakeClock = null


func before_test() -> void:
	_clock = FakeClock.new()
	_boot(null)


func after_test() -> void:
	_s.dispose()


## 앱을 켠 것과 같은 차례(App.boot): 설정 → 누구로 → 진행. disk = 앞 실행의 "디스크"(null = 새 컴퓨터)
func _boot(disk: InMemorySaveStorage, real_words: bool = false) -> void:
	_disk = disk if disk != null else InMemorySaveStorage.new(_clock)
	_disk.set_profile(P1)
	_s = TestServices.build({"clock": _clock, "save_storage": _disk, "real_catalogs": real_words})
	if real_words:
		_s.localization.load_core_catalogs()
	_s.settings.load_or_default()
	_s.settings.apply_all()
	_s.profiles.choose_at_boot()
	_s.save.load_or_create()


func _restart() -> void:
	_s.save.flush()
	_s.studio.flush()
	_s.dispose()
	_clock.advance(60000)
	_boot(_disk)


## 지금 친구로 조금 논다: 별명 · 코인
func _play(nick: String, coins: int) -> void:
	assert_bool(_s.progression.set_nickname(nick).ok).is_true()
	_s.save.get_data().coins = coins
	assert_int(_s.save.save_now(&"test")).is_equal(OK)
	_clock.advance(5000)


## 끝낸 스테이지 하나의 기록(DATA_MODEL 12.3절의 칸 모두)
static func _done(stars: int) -> Dictionary:
	return {"completed": true, "best_stars": stars, "best_blocks": 4, "best_commands": 6, "attempts": 1, "first_cleared_at": 1795834100,
			"gems_collected": [], "hints_used_max_level": 0}


func _snapshot(prefix: String) -> Dictionary:
	var out: Dictionary = {}
	for rel: String in _disk.file_names():
		if rel.begins_with(prefix) and (prefix != "" or not rel.begins_with(SaveFileNames.PROFILES_DIR)):
			out[rel] = _disk.get_file_text(rel)
	return out


func test_a_new_computer_has_no_friends_and_starts_in_the_old_place() -> void:
	assert_str(String(_s.profiles.current())).is_equal("p1")
	assert_int(_s.profiles.count()).is_equal(0)
	assert_array(_s.profiles.list_cards()).is_empty()
	assert_str(String(_s.profiles.next_free())).is_equal("p1")
	_play("하늘", 30)
	assert_bool(_disk.has_file("saves/slot_1.json")).is_true()                 # 0.5까지와 같은 자리
	assert_int(_s.profiles.count()).is_equal(1)


## 핵심: 둘이 번갈아 놀아도 서로의 것이 바뀌지 않는다 — 메모리로도 디스크 글자로도
func test_two_friends_never_touch_each_other() -> void:
	_play("하늘", 30)
	var first: Dictionary = _snapshot("")
	var r: Result = _s.profiles.start_new()
	assert_bool(r.ok).is_true()
	assert_str(String(r.value)).is_equal("p2")
	assert_str(_s.save.get_progress_view().get_nickname()).is_empty()          # 새 친구는 빈 기록
	assert_int(_s.save.get_progress_view().get_coins()).is_equal(0)
	_play("바다", 7)
	assert_dict(_snapshot("")).is_equal(first)                                   # 앞 친구의 파일은 한 글자도 안 바뀜
	assert_bool(_disk.has_file("profiles/p2/saves/slot_1.json")).is_true()
	assert_bool(_s.profiles.switch_to(P1).ok).is_true()
	assert_str(_s.save.get_progress_view().get_nickname()).is_equal("하늘")
	assert_int(_s.save.get_progress_view().get_coins()).is_equal(30)
	assert_bool(_s.profiles.switch_to(P2).ok).is_true()
	assert_str(_s.save.get_progress_view().get_nickname()).is_equal("바다")
	assert_int(_s.save.get_progress_view().get_coins()).is_equal(7)


## 저장하기 전의 고침(디바운스 중)도 바꾸기 전에 앞 친구의 파일로 — 새 친구 파일로 새지 않는다
func test_unsaved_progress_goes_to_the_right_friend() -> void:
	_play("하늘", 30)
	assert_bool(_s.profiles.start_new().ok).is_true()
	_play("바다", 7)
	_s.save.get_data().coins = 99
	_s.save.mark_dirty(&"test")
	assert_bool(_s.profiles.switch_to(P1).ok).is_true()
	_clock.advance(SaveManager.DEBOUNCE_MS + 1000)
	_s.save.poll()                                                               # 앞 친구의 디바운스가 남아 이 친구 파일을 쓰면 안 된다
	assert_int(_s.save.get_progress_view().get_coins()).is_equal(30)
	assert_bool(_s.profiles.switch_to(P2).ok).is_true()
	assert_int(_s.save.get_progress_view().get_coins()).is_equal(99)


## 앞 친구의 고침을 디스크에 못 쓰면 바꾸지 않는다(잃어버리지 않게)
func test_a_failed_save_keeps_the_current_friend() -> void:
	_play("하늘", 30)
	_s.profiles.start_new()
	_play("바다", 7)
	_s.save.get_data().coins = 55
	_s.save.mark_dirty(&"test")
	_disk.fail_next_write()
	var r: Result = _s.profiles.switch_to(P1)
	assert_bool(r.ok).is_false()
	assert_bool(r.has_error_code(&"profile_save_failed")).is_true()
	assert_str(String(_s.profiles.current())).is_equal("p2")
	assert_int(_s.save.get_progress_view().get_coins()).is_equal(55)
	assert_bool(_s.profiles.switch_to(P1).ok).is_true()                        # 다음 번에는 된다
	assert_bool(_s.profiles.switch_to(P2).ok).is_true()
	assert_int(_s.save.get_progress_view().get_coins()).is_equal(55)


## 새 친구를 만들다 그만두면 아무것도 남지 않는다 — 다시 켜면 앞 친구
func test_a_new_friend_who_never_plays_leaves_nothing() -> void:
	_play("하늘", 30)
	assert_bool(_s.profiles.start_new().ok).is_true()
	assert_dict(_snapshot(SaveFileNames.PROFILES_DIR)).is_empty()
	assert_int(_s.profiles.count()).is_equal(1)
	_restart()
	assert_str(String(_s.profiles.current())).is_equal("p1")
	assert_str(_s.save.get_progress_view().get_nickname()).is_equal("하늘")


## 아이 둘을 잇달아 만들 때: 첫 아이의 별명은 아직 디스크에 없다(저장은 30초까지 미룬다). 그 자리를 둘째에게 또 주면 두 아이가 한 기록을 쓴다
func test_two_new_friends_in_a_row_get_two_places() -> void:
	_play("하늘", 30)
	assert_str(String(_s.profiles.start_new().value)).is_equal("p2")
	assert_bool(_s.progression.set_nickname("미나").ok).is_true()                  # 저장하지 않고 바로
	assert_str(String(_s.profiles.start_new().value)).is_equal("p3")
	assert_str(_s.save.get_progress_view().get_nickname()).is_empty()
	assert_bool(_s.progression.set_nickname("준").ok).is_true()
	assert_int(_s.profiles.settle()).is_equal(OK)                                  # 고르는 화면이 열릴 때
	assert_array(_s.profiles.list_cards().map(func(c: ProfileCard) -> String: return c.nickname)).is_equal(["하늘", "미나", "준"])


func test_a_new_friend_is_not_made_while_the_last_one_cannot_be_saved() -> void:
	_play("하늘", 30)
	_s.profiles.start_new()
	_s.progression.set_nickname("미나")
	_disk.fail_next_write()
	var r: Result = _s.profiles.start_new()
	assert_bool(r.has_error_code(&"profile_save_failed")).is_true()
	assert_str(String(_s.profiles.current())).is_equal("p2")
	assert_str(_s.save.get_progress_view().get_nickname()).is_equal("미나")


## 설정을 한 번도 바꾸지 않은 아이도 제 언어와 소리를 지킨다 — 바로 앞에 논 아이의 것을 물려받지 않는다
func test_a_friend_who_changed_nothing_keeps_the_first_values() -> void:
	_play("하늘", 30)
	_s.settings.set_value(&"audio", &"music", 0.3)
	_s.profiles.start_new()
	_play("미나", 1)
	_s.settings.keep()                                                             # 첫 실행 화면이 끝날 때
	_s.profiles.start_new()
	_play("준", 2)
	_s.settings.set_value(&"audio", &"music", 0.9)
	_s.profiles.switch_to(P2)
	assert_float(float(_s.settings.get_settings().get_value("audio", "music"))).is_equal_approx(0.3, 0.001)
	_s.settings.set_value(&"audio", &"music", 0.5)
	_s.settings.keep()                                                             # 있는 파일은 그대로
	_restart()
	_s.profiles.switch_to(P2)
	assert_float(float(_s.settings.get_settings().get_value("audio", "music"))).is_equal_approx(0.5, 0.001)


## 만들다 그만둔 아이가 바꿔 놓은 소리를 다음 새 친구가 받지 않는다
func test_a_new_friend_does_not_read_what_an_abandoned_one_left() -> void:
	_play("하늘", 30)
	_s.settings.set_value(&"audio", &"music", 0.3)
	_s.profiles.start_new()
	_s.settings.set_value(&"audio", &"music", 0.9)                                 # p2의 설정 파일만 남고 저장은 없다
	_s.profiles.switch_to(P1)
	assert_str(String(_s.profiles.start_new().value)).is_equal("p2")
	assert_float(float(_s.settings.get_settings().get_value("audio", "music"))).is_equal_approx(0.3, 0.001)


func test_the_last_one_who_played_is_ready_at_the_next_start() -> void:
	_play("하늘", 30)
	_s.profiles.start_new()
	_play("바다", 7)
	_restart()
	assert_str(String(_s.profiles.current())).is_equal("p2")
	assert_str(_s.save.get_progress_view().get_nickname()).is_equal("바다")
	_s.profiles.switch_to(P1)
	_play("하늘", 31)
	_restart()
	assert_str(String(_s.profiles.current())).is_equal("p1")
	assert_int(_s.save.get_progress_view().get_coins()).is_equal(31)


## 언어 · 글씨 · 소리는 아이마다, 화면 · 보호자 설정은 컴퓨터에 하나. 새 친구는 언어와 소리 크기만 물려받는다
func test_each_friend_has_own_settings_but_the_computer_has_one() -> void:
	_play("하늘", 30)
	_s.settings.set_value(&"audio", &"music", 0.3)
	_s.settings.set_value(&"accessibility", &"text_size", "large")
	_s.settings.set_value(&"parental", &"break_reminder_min", 30)
	_s.profiles.start_new()
	var now: SettingsData = _s.settings.get_settings()
	assert_float(float(now.get_value("audio", "music"))).is_equal_approx(0.3, 0.001)
	assert_str(String(now.get_value("accessibility", "text_size"))).is_equal("normal")
	assert_int(int(now.get_value("parental", "break_reminder_min"))).is_equal(30)
	_play("바다", 7)
	_s.settings.set_value(&"audio", &"music", 0.9)
	_s.settings.set_value(&"display", &"ui_scale", 1.25)
	_s.settings.set_value(&"parental", &"break_reminder_min", 20)
	_s.profiles.switch_to(P1)
	now = _s.settings.get_settings()
	assert_float(float(now.get_value("audio", "music"))).is_equal_approx(0.3, 0.001)
	assert_str(String(now.get_value("accessibility", "text_size"))).is_equal("large")
	assert_float(float(now.get_value("display", "ui_scale"))).is_equal_approx(1.25, 0.001)
	assert_int(int(now.get_value("parental", "break_reminder_min"))).is_equal(20)
	_restart()                                                                   # 마지막으로 논 친구 = 바다 — 파일로도 같다
	now = _s.settings.get_settings()
	assert_str(String(_s.profiles.current())).is_equal("p2")
	assert_float(float(now.get_value("audio", "music"))).is_equal_approx(0.9, 0.001)
	assert_int(int(now.get_value("parental", "break_reminder_min"))).is_equal(20)
	var root: Dictionary = JSON.parse_string(_disk.get_file_text("settings.json"))
	assert_float(float((root["audio"] as Dictionary)["music"])).is_equal_approx(0.3, 0.001)      # 루트의 개인 절은 첫 친구의 것 그대로


func test_the_language_follows_the_friend() -> void:
	_s.dispose()
	_boot(null, true)
	_play("하늘", 30)
	assert_str(_s.localization.get_locale()).is_equal("ko")
	_s.profiles.start_new()
	assert_bool(_s.settings.set_locale("en").ok).is_true()
	_play("Sky", 1)
	_s.profiles.switch_to(P1)
	assert_str(_s.localization.get_locale()).is_equal("ko")
	_s.profiles.switch_to(P2)
	assert_str(_s.localization.get_locale()).is_equal("en")
	(_s.translation as GodotTranslationAdapter).clear()
	TranslationServer.set_locale("ko")


## 깨진 설정 파일 하나가 그 친구의 진행이나 다른 친구를 건드리지 않는다
func test_a_broken_settings_file_only_resets_that_friends_settings() -> void:
	_play("하늘", 30)
	_s.profiles.start_new()
	_play("바다", 7)
	_s.settings.set_value(&"accessibility", &"text_size", "large")
	_s.profiles.switch_to(P1)
	_disk.put_file("profiles/p2/settings.json", "{ not json")
	assert_bool(_s.profiles.switch_to(P2).ok).is_true()
	assert_str(String(_s.settings.get_settings().get_value("accessibility", "text_size"))).is_equal("normal")
	assert_str(_s.save.get_progress_view().get_nickname()).is_equal("바다")
	assert_int(_disk.count_files("profiles/p2/settings.corrupt-")).is_equal(1)


## 스튜디오 작품도 아이마다
func test_studio_stages_belong_to_one_friend() -> void:
	_play("하늘", 30)
	_put_stage("studio/st_0000000a.json")
	_s.studio.use_profile(P1)
	assert_int(_s.studio.count()).is_equal(1)
	_s.profiles.start_new()
	assert_int(_s.studio.count()).is_equal(0)
	_play("바다", 7)
	_put_stage("profiles/p2/studio/st_0000000b.json")
	_put_stage("profiles/p2/studio/st_0000000c.json")
	_s.studio.use_profile(P2)
	assert_int(_s.studio.count()).is_equal(2)
	_s.profiles.switch_to(P1)
	assert_int(_s.studio.count()).is_equal(1)


func _put_stage(rel: String) -> void:
	_disk.put_file(rel, "{}")


## 카드: 별명 · 별 · 옷은 그 친구의 저장에서(지금 친구를 바꾸지 않고)
func test_cards_show_each_friend_without_switching() -> void:
	_play("하늘", 30)
	_s.save.get_data().stages = {"adventure_island.s01": _done(3), "adventure_island.s02": _done(2)}
	_s.save.get_data().cosmetics_owned = ["core.cos_hat_straw"]
	_s.save.get_data().equipped["hat"] = "core.cos_hat_straw"
	assert_int(_s.save.save_now(&"test")).is_equal(OK)
	_s.profiles.start_new()
	_play("", 0)
	var cards: Array[ProfileCard] = _s.profiles.list_cards()
	assert_int(cards.size()).is_equal(2)
	assert_str(cards[0].nickname).is_equal("하늘")
	assert_int(cards[0].stars).is_equal(5)
	assert_int(cards[0].stages_done).is_equal(2)
	assert_str(String(cards[0].loadout.get("hat", ""))).is_equal("core.cos_hat_straw")
	assert_bool(cards[0].is_current).is_false()
	assert_str(cards[1].nickname).is_empty()
	assert_int(cards[1].number()).is_equal(2)
	assert_bool(cards[1].is_current).is_true()
	assert_str(String(_s.profiles.current())).is_equal("p2")


## 원본이 깨졌으면 백업으로 카드를 만든다 — 아이의 카드가 사라지지 않는다. 둘 다 깨졌으면 그래도 카드는 있다(고르면 SaveManager가 살려 본다)
func test_a_friend_with_a_broken_file_still_has_a_card() -> void:
	_play("하늘", 30)
	_s.profiles.start_new()
	_play("바다", 7)
	_play("바다", 8)
	_s.profiles.switch_to(P1)
	_disk.put_file("profiles/p2/saves/slot_1.json", "{ broken")
	assert_str(_s.profiles.card_of(P2).nickname).is_equal("바다")
	_disk.put_file("profiles/p2/saves/slot_1.json.bak", "{ broken too")
	assert_int(_s.profiles.count()).is_equal(2)
	assert_bool(_s.profiles.card_of(P2).readable).is_false()


func test_six_friends_fill_the_house() -> void:
	_play("1", 1)
	for i: int in range(2, 7):
		var r: Result = _s.profiles.start_new()
		assert_str(String(r.value)).is_equal("p%d" % i)
		_play(str(i), i)
	assert_bool(_s.profiles.can_add()).is_false()
	var full: Result = _s.profiles.start_new()
	assert_bool(full.has_error_code(&"profile_full")).is_true()
	assert_str(String(_s.profiles.current())).is_equal("p6")
	for i: int in range(1, 7):
		assert_int(_coins_of(StringName("p%d" % i))).is_equal(i)


func _coins_of(p: StringName) -> int:
	_s.profiles.switch_to(p)
	return _s.save.get_progress_view().get_coins()


## 보호자의 빼기: 지우지 않고 옮긴다 · 지금 친구는 못 뺀다 · 빈자리는 다시 쓴다
func test_removing_a_friend_keeps_the_files_and_frees_the_place() -> void:
	_play("하늘", 30)
	_s.profiles.start_new()
	_play("바다", 7)
	assert_bool(_s.profiles.remove(P2).has_error_code(&"profile_in_use")).is_true()
	assert_bool(_s.profiles.remove(&"p5").has_error_code(&"profile_unknown")).is_true()
	var kept: String = _disk.get_file_text("profiles/p2/saves/slot_1.json")
	_s.profiles.switch_to(P1)
	assert_bool(_s.profiles.remove(P2).ok).is_true()
	assert_int(_s.profiles.count()).is_equal(1)
	assert_int(_disk.count_files("profiles/p2/")).is_equal(0)
	var moved: String = ""
	for rel: String in _disk.file_names():
		if rel.begins_with("profiles/removed_p2_") and rel.ends_with("/saves/slot_1.json"):
			moved = _disk.get_file_text(rel)
	assert_str(moved).is_equal(kept)
	assert_str(String(_s.profiles.start_new().value)).is_equal("p2")
	assert_str(_s.save.get_progress_view().get_nickname()).is_empty()          # 뺀 친구의 기록이 새 친구에게 보이지 않는다


## 첫 친구(루트)를 빼도 컴퓨터의 설정은 남고, 그 자리에 온 새 친구는 앞 아이의 글씨 크기를 물려받지 않는다
func test_removing_the_first_friend_leaves_the_computer_settings() -> void:
	_play("하늘", 30)
	_s.settings.set_value(&"accessibility", &"text_size", "large")
	_s.settings.set_value(&"parental", &"break_reminder_min", 45)
	for i: int in range(2, 7):
		_s.profiles.start_new()
		_play(str(i), i)
	assert_bool(_s.profiles.remove(P1).ok).is_true()
	assert_bool(_disk.has_file("saves/slot_1.json")).is_false()
	assert_bool(_disk.has_file("settings.json")).is_true()
	assert_str(String(_s.profiles.start_new().value)).is_equal("p1")
	assert_str(String(_s.settings.get_settings().get_value("accessibility", "text_size"))).is_equal("normal")
	assert_int(int(_s.settings.get_settings().get_value("parental", "break_reminder_min"))).is_equal(45)
	assert_str(_s.save.get_progress_view().get_nickname()).is_empty()


## 로그에 별명이 남지 않는다(개인정보 최소화)
func test_nicknames_never_reach_the_log() -> void:
	var sink := MemoryLogSink.new()
	_s.dispose()
	_clock = FakeClock.new()
	_disk = InMemorySaveStorage.new(_clock)
	_s = TestServices.build({"clock": _clock, "save_storage": _disk, "log": sink})
	_s.settings.load_or_default()
	_s.profiles.choose_at_boot()
	_s.save.load_or_create()
	_play("비밀별명", 1)
	_s.profiles.start_new()
	_play("또다른별명", 2)
	_s.profiles.switch_to(P1)
	_s.profiles.remove(P2)
	assert_str(str(sink.entries)).not_contains("별명")


## 자리 이름 규칙: 문서 이름과 자리가 섞여 다른 친구의 파일을 가리키지 않는다
func test_places_and_removed_folder_rules() -> void:
	assert_str(SaveFileNames.base_of(&"slot_1", P1)).is_empty()
	assert_str(SaveFileNames.base_of(&"slot_1", P2)).is_equal("profiles/p2/")
	assert_str(SaveFileNames.base_of(&"settings", P2)).is_empty()
	assert_str(SaveFileNames.base_of(&"profile_settings", P2) + SaveFileNames.primary_name(&"profile_settings")).is_equal("profiles/p2/settings.json")
	for bad: StringName in [&"", &"p0", &"p7", &"../p2", &"P2", &"removed_p2_1"]:
		assert_bool(SaveFileNames.is_profile(bad)).override_failure_message(String(bad)).is_false()
	assert_array(Array(SaveFileNames.removed_victims(PackedStringArray(["removed_p2_10", "removed_p3_40", "removed_p2_30", "p2", "removed_p2_20", "removed_x_1", "notes"])))) \
			.is_equal(["removed_p2_10"])
