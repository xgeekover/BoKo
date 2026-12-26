extends GdUnitTestSuite
## SaveData · SettingsData (DATA_MODEL §12.2~§12.4, TEST_PLAN §3.3 SD-T01~T08). domain — 대역 없음(순수 값 객체).

const EXAMPLE_PATH := "res://tests/fixtures/saves/v1/example_full.json"
const NEW_DEFAULT_PATH := "res://tests/fixtures/saves/v1/new_default.json"
const T0 := 1795833600
## DATA_MODEL §12.4 예시 그대로
const SETTINGS_EXAMPLE := """{
  "format": "boko.settings",
  "schema_version": 1,
  "locale": "ko",
  "audio": { "master": 0.8, "music": 0.6, "sfx": 0.8, "voice": 0.8, "mute_when_unfocused": true },
  "display": { "window_mode": "windowed", "vsync": true, "max_fps": 60, "ui_scale_auto": true, "ui_scale": 1.0, "quality_auto": true, "quality": "low" },
  "accessibility": { "reduce_motion": false, "text_size": "normal", "high_contrast": false,
                     "color_patterns": false, "read_aloud": false, "sticky_drag": false },
  "gameplay": { "execution_speed": 1.0, "show_step_numbers": true, "auto_pause_on_focus_loss": true, "offer_hints_after_failures": 2,
                "allow_camera_rotate": false, "show_trail": true },
  "parental": { "break_reminder_min": 0, "check_updates": true }
}"""


static func _read_json(path: String) -> Dictionary:
	var text := FileAccess.get_file_as_string(path)
	var j := JSON.new()
	assert(j.parse(text) == OK)
	return j.data


## JSON 파싱 결과의 정수 값 float → int(깊게) — SaveData의 모든 숫자 필드는 정수다.
static func _ints(v: Variant) -> Variant:
	return DocFieldReader.normalize_ints(v)


func _assert_same(actual: Variant, expected: Variant, label: String) -> void:
	assert_bool(actual == expected).override_failure_message("%s differs:\n actual   %s\n expected %s" % [
			label, JSON.stringify(actual, "", true), JSON.stringify(expected, "", true)]).is_true()


func _issue_codes(r: Result) -> Dictionary:
	var out := {}
	for item: Variant in r.error.args.get("issues", []):
		var d: Dictionary = item
		out[String(d["field"])] = String(d["code"])
	return out


## @test-id SD-T01
func test_new_save_has_required_defaults() -> void:
	var s := SaveData.create_default(T0)
	var d := s.to_dict()
	assert_str(d["format"]).is_equal("boko.save")
	assert_int(d["schema_version"]).is_equal(1)
	assert_str(d["slot_id"]).is_equal("slot_1")
	assert_str(d["core_version"]).is_equal(CoreInfo.CORE_VERSION)
	assert_int(d["created_at"]).is_equal(T0)
	assert_int(d["updated_at"]).is_equal(T0)
	assert_str((d["profile"] as Dictionary)["nickname"]).is_equal("")
	var character: Dictionary = d["character"]
	assert_str(character["rig_id"]).is_equal("core.rig.boko")
	_assert_same(character["equipped"], {"hat": null, "outfit": null, "body_color": null, "accessory": null}, "equipped")
	assert_int((d["wallet"] as Dictionary)["coins"]).is_equal(0)
	assert_int(d["xp_total"]).is_equal(0)
	_assert_same((d["inventory"] as Dictionary)["cosmetics_owned"], [], "cosmetics_owned")
	var progress: Dictionary = d["progress"]
	_assert_same(progress["worlds"], {}, "worlds")
	_assert_same(progress["stages"], {}, "stages")
	_assert_same(progress["missions"], {}, "missions")
	assert_that(progress["last_location"]).is_null()
	for key: String in ["drafts", "achievements", "stats", "ui_state"]:
		_assert_same(d[key], {}, key)
	# 필수 최상위 키 전부 + 고정 견본(tests/fixtures/saves/v1/new_default.json)과 같은 문서
	for key: String in SaveData.TOP_KEYS:
		assert_bool(d.has(key)).override_failure_message("missing " + key).is_true()
	_assert_same(d, _ints(_read_json(NEW_DEFAULT_PATH)), "default vs fixture")
	# 기본값 문서는 검증을 통과한다
	assert_bool(SaveData.from_dict(d).ok).is_true()
	assert_array(s.validate()).is_empty()


## @test-id SD-T02
func test_round_trip_seven_items() -> void:
	var raw := _read_json(EXAMPLE_PATH)
	var r := SaveData.from_dict(raw)
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	var s: SaveData = r.value
	var d := s.to_dict()
	_assert_same(d, _ints(raw), "from_dict → to_dict")
	# 텍스트 왕복도 같다(JSON.stringify → parse → from_dict → to_dict)
	var j := JSON.new()
	assert_int(j.parse(JSON.stringify(d, "  "))).is_equal(OK)
	_assert_same((SaveData.from_dict(j.data).value as SaveData).to_dict(), d, "text round trip")
	# 원문 §11.1 7항목(플레이어 설정은 settings.json — SD-T03)
	var progress: Dictionary = d["progress"]
	# ② 완료한 월드
	var world: Dictionary = (progress["worlds"] as Dictionary)["adventure_island"]
	assert_bool(world["unlocked"]).is_true()
	assert_bool(world["completed"]).is_false()
	assert_int(world["first_entered_at"]).is_equal(1795833700)
	assert_str(world["module_version_seen"]).is_equal("1.0.0")
	# ③ 완료한 스테이지(최고 기록)
	var stage: Dictionary = (progress["stages"] as Dictionary)["adventure_island.s01"]
	assert_bool(stage["completed"]).is_true()
	assert_int(stage["best_stars"]).is_equal(3)
	assert_int(stage["best_blocks"]).is_equal(4)
	assert_int(stage["best_commands"]).is_equal(6)
	assert_int(stage["attempts"]).is_equal(3)
	assert_int(stage["first_cleared_at"]).is_equal(1795834000)
	assert_int(stage["hints_used_max_level"]).is_equal(1)
	_assert_same(stage["process_stamps"], ["fixed_after_failure"], "process_stamps")
	# ④ 획득 보상(코인·꾸미기·업적·수집 아이템)
	assert_int((d["wallet"] as Dictionary)["coins"]).is_equal(120)
	_assert_same((d["inventory"] as Dictionary)["cosmetics_owned"], ["core.cos_color_sky", "adventure_island.cos_hat_leaf"], "owned")
	assert_int(((d["achievements"] as Dictionary)["core.ach_first_run"] as Dictionary)["unlocked_at"]).is_equal(1795833900)
	_assert_same(stage["gems_collected"], ["gem_1"], "gems")
	_assert_same(stage["coins_collected"], ["coin_1"], "coins_collected")
	# ⑤ 경험치
	assert_int(d["xp_total"]).is_equal(340)
	# ⑥ 캐릭터 설정
	var character: Dictionary = d["character"]
	assert_str(character["rig_id"]).is_equal("core.rig.boko")
	assert_str((character["equipped"] as Dictionary)["hat"]).is_equal("adventure_island.cos_hat_leaf")
	assert_str((character["equipped"] as Dictionary)["body_color"]).is_equal("core.cos_color_sky")
	assert_that((character["equipped"] as Dictionary)["outfit"]).is_null()
	assert_str((d["profile"] as Dictionary)["nickname"]).is_equal("보코친구")
	# ⑦ 진행 중인 미션(+ 재개 위치 + 초안)
	var mission: Dictionary = (progress["missions"] as Dictionary)["adventure_island.m01"]
	assert_str(mission["state"]).is_equal("accepted")
	assert_str(mission["current_stage_id"]).is_equal("adventure_island.s02")
	assert_bool(mission["intro_seen"]).is_true()
	_assert_same(progress["last_location"], {"world_id": "adventure_island", "anchor": "NpcPip"}, "last_location")
	var draft: Dictionary = (d["drafts"] as Dictionary)["adventure_island.s02"]
	assert_int(draft["saved_at"]).is_equal(1795837100)
	var program: Dictionary = draft["program"]
	assert_int((program["main"] as Array).size()).is_equal(2)
	assert_int((((program["main"] as Array)[0] as Dictionary)["params"] as Dictionary)["steps"]).is_equal(2)
	# 통계·화면 상태
	assert_int((d["stats"] as Dictionary)["runs_total"]).is_equal(12)
	_assert_same((d["stats"] as Dictionary)["blocks_succeeded_with"], ["move_forward", "turn_left"], "stats list")
	assert_bool((d["ui_state"] as Dictionary)["tutorial_done"]).is_false()


## @test-id SD-T03
func test_settings_round_trip() -> void:
	var j := JSON.new()
	assert_int(j.parse(SETTINGS_EXAMPLE)).is_equal(OK)
	var r := SettingsData.from_dict(j.data, "en")
	assert_bool(r.ok).is_true()
	assert_array(r.warnings).is_empty()
	var s: SettingsData = r.value
	var expected := {
		"format": "boko.settings", "schema_version": 1, "locale": "ko",
		"audio": {"master": 0.8, "music": 0.6, "sfx": 0.8, "voice": 0.8, "mute_when_unfocused": true},
		"display": {"window_mode": "windowed", "vsync": true, "max_fps": 60, "ui_scale_auto": true, "ui_scale": 1.0, "quality_auto": true, "quality": "low"},
		"accessibility": {"reduce_motion": false, "text_size": "normal", "high_contrast": false,
				"color_patterns": false, "read_aloud": false, "sticky_drag": false},
		"gameplay": {"execution_speed": 1.0, "show_step_numbers": true, "auto_pause_on_focus_loss": true,
				"offer_hints_after_failures": 2, "allow_camera_rotate": false, "show_trail": true},
		"parental": {"break_reminder_min": 0, "check_updates": true},
	}
	_assert_same(s.to_dict(), expected, "settings round trip")
	# 정수 필드는 int, 실수 필드는 float로 나온다(JSON은 모두 float로 읽힌다)
	assert_int(typeof(s.get_value("display", "max_fps"))).is_equal(TYPE_INT)
	assert_int(typeof(s.get_value("display", "ui_scale"))).is_equal(TYPE_FLOAT)
	# 기본값 문서 = 예시(locale만 OS 선호를 따름) — 예시는 §12.4 기본값 그대로다
	var defaults := SettingsData.create_default("ko").to_dict()
	_assert_same(defaults, expected, "defaults == example")
	assert_str(SettingsData.create_default("fr").locale).is_equal("en")
	# 텍스트 왕복
	assert_int(j.parse(JSON.stringify(s.to_dict()))).is_equal(OK)
	_assert_same((SettingsData.from_dict(j.data).value as SettingsData).to_dict(), expected, "settings text round trip")


## @test-id SD-T04
func test_unknown_keys_preserved() -> void:
	var raw := _read_json(EXAMPLE_PATH)
	raw["x_future_top"] = {"a": 1, "list": [1, 2, "three"], "deep": {"flag": true}}
	raw["future_scalar"] = "keep me"
	(raw["profile"] as Dictionary)["avatar_hint"] = "star"
	(raw["character"] as Dictionary)["pose"] = "wave"
	((raw["character"] as Dictionary)["equipped"] as Dictionary)["cape"] = null   # 앞으로 생길 장착 칸
	(raw["wallet"] as Dictionary)["gems"] = 5
	(raw["inventory"] as Dictionary)["stickers"] = ["s1"]
	(raw["progress"] as Dictionary)["future_map"] = {"k": [1, {"z": 2}]}
	(((raw["progress"] as Dictionary)["worlds"] as Dictionary)["adventure_island"] as Dictionary)["x_note"] = "n"
	(((raw["progress"] as Dictionary)["stages"] as Dictionary)["adventure_island.s01"] as Dictionary)["secret_flag"] = true
	(((raw["progress"] as Dictionary)["missions"] as Dictionary)["adventure_island.m01"] as Dictionary)["x_step"] = 2
	((raw["progress"] as Dictionary)["last_location"] as Dictionary)["facing"] = "N"
	((raw["drafts"] as Dictionary)["adventure_island.s02"] as Dictionary)["editor_zoom"] = 1.5
	((raw["achievements"] as Dictionary)["core.ach_first_run"] as Dictionary)["seen"] = true
	(raw["ui_state"] as Dictionary)["future_list"] = ["a", "b"]
	var r := SaveData.from_dict(raw)
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	var d := (r.value as SaveData).to_dict()
	_assert_same(d, _ints(raw), "unknown keys round trip")
	assert_float((((d["drafts"] as Dictionary)["adventure_island.s02"] as Dictionary)["editor_zoom"])).is_equal(1.5)
	# 설정도 최상위·절 안 모르는 키 보존
	var j := JSON.new()
	assert_int(j.parse(SETTINGS_EXAMPLE)).is_equal(OK)
	var sraw: Dictionary = j.data
	sraw["x_top"] = {"n": 1}
	(sraw["audio"] as Dictionary)["spatial"] = true
	var sd := (SettingsData.from_dict(sraw).value as SettingsData).to_dict()
	_assert_same(sd["x_top"], {"n": 1}, "settings top unknown")
	assert_bool((sd["audio"] as Dictionary)["spatial"]).is_true()


## @test-id SD-T05
func test_missing_module_entries_preserved() -> void:
	# ghost_world는 설치되지 않은 모듈 — SaveData는 레지스트리를 보지 않으므로 그대로 남아야 한다(§12.3 보존 규칙, SV-1)
	var raw := _read_json(EXAMPLE_PATH)
	var progress: Dictionary = raw["progress"]
	(progress["worlds"] as Dictionary)["ghost_world"] = {"unlocked": true, "completed": true, "completed_at": 1795830000,
			"first_entered_at": 1795820000}
	(progress["stages"] as Dictionary)["ghost_world.s01"] = {"completed": true, "best_stars": 2, "best_blocks": 7,
			"best_commands": null, "attempts": 1, "first_cleared_at": 1795821000, "gems_collected": [], "hints_used_max_level": 0}
	(progress["missions"] as Dictionary)["ghost_world.m01"] = {"state": "completed", "accepted_at": 1795820100,
			"completed_at": 1795821000, "current_stage_id": null, "intro_seen": true}
	(raw["drafts"] as Dictionary)["ghost_world.s02"] = {"saved_at": 1795821500, "program": {"format": "boko.program",
			"schema_version": 1, "next_node_seq": 2, "variables": [], "functions": [],
			"main": [{"node_id": "n1", "block_id": "jump"}]}}
	((raw["inventory"] as Dictionary)["cosmetics_owned"] as Array).append("ghost_world.cos_cape")
	((raw["character"] as Dictionary)["equipped"] as Dictionary)["accessory"] = "ghost_world.cos_cape"
	(raw["achievements"] as Dictionary)["ghost_world.ach_spooky"] = {"unlocked_at": 1795821000}
	var r := SaveData.from_dict(raw)
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()
	var s: SaveData = r.value
	_assert_same(s.to_dict(), _ints(raw), "orphan records round trip")
	# 읽기 보기도 주인 없는 기록을 센다(별이 줄어 보이지 않게 — SV-3)
	var view := ProgressView.new(s)
	assert_int(view.total_stars()).is_equal(3 + 2)
	assert_int(view.stars_in_world(&"ghost_world")).is_equal(2)
	assert_bool(view.is_world_completed(&"ghost_world")).is_true()
	assert_bool(view.is_mission_completed(&"ghost_world.m01")).is_true()
	assert_bool(view.owns_cosmetic(&"ghost_world.cos_cape")).is_true()
	assert_str(view.get_equipped(&"accessory")).is_equal("ghost_world.cos_cape")
	assert_bool(view.has_draft(&"ghost_world.s02")).is_true()
	assert_bool(view.has_achievement(&"ghost_world.ach_spooky")).is_true()


## @test-id SD-T06
func test_validation_rejects_bad_values() -> void:
	var cases: Array = [
		["wallet.coins", "out_of_range", func(d: Dictionary) -> void: (d["wallet"] as Dictionary)["coins"] = -1],
		["wallet.coins", "out_of_range", func(d: Dictionary) -> void: (d["wallet"] as Dictionary)["coins"] = 10000000],
		["progress.stages.adventure_island.s01.best_stars", "out_of_range",
			func(d: Dictionary) -> void: (((d["progress"] as Dictionary)["stages"] as Dictionary)["adventure_island.s01"] as Dictionary)["best_stars"] = 4],
		["profile.nickname", "too_long", func(d: Dictionary) -> void: (d["profile"] as Dictionary)["nickname"] = "가나다라마바사아자차카타파"],
		["inventory.cosmetics_owned", "duplicate",
			func(d: Dictionary) -> void: ((d["inventory"] as Dictionary)["cosmetics_owned"] as Array).append("core.cos_color_sky")],
		["character.equipped.outfit", "not_owned",
			func(d: Dictionary) -> void: ((d["character"] as Dictionary)["equipped"] as Dictionary)["outfit"] = "adventure_island.cos_vest"],
	]
	for c: Array in cases:
		var raw := _read_json(EXAMPLE_PATH)
		(c[2] as Callable).call(raw)
		var r := SaveData.from_dict(raw)
		assert_bool(r.ok).override_failure_message("expected failure for " + String(c[0])).is_false()
		assert_str(String(r.error.code)).is_equal("save_invalid")
		var codes := _issue_codes(r)
		assert_bool(codes.has(c[0])).override_failure_message("issue field %s not in %s" % [c[0], str(codes)]).is_true()
		assert_str(codes.get(c[0], "")).is_equal(String(c[1]))
	# 경계값은 통과: coins 0 · 9,999,999, best_stars 0 · 3, 닉네임 12자
	var ok_raw := _read_json(EXAMPLE_PATH)
	(ok_raw["wallet"] as Dictionary)["coins"] = 9999999
	(ok_raw["profile"] as Dictionary)["nickname"] = "가나다라마바사아자차카타"
	assert_bool(SaveData.from_dict(ok_raw).ok).is_true()
	(ok_raw["wallet"] as Dictionary)["coins"] = 0
	(((ok_raw["progress"] as Dictionary)["stages"] as Dictionary)["adventure_island.s01"] as Dictionary)["best_stars"] = 0
	assert_bool(SaveData.from_dict(ok_raw).ok).is_true()
	# 형식·필수 필드
	var bad_format := _read_json(EXAMPLE_PATH)
	bad_format["format"] = "boko.settings"
	assert_str(_issue_codes(SaveData.from_dict(bad_format)).get("format", "")).is_equal("bad_value")
	var missing := _read_json(EXAMPLE_PATH)
	missing.erase("wallet")
	assert_str(_issue_codes(SaveData.from_dict(missing)).get("wallet", "")).is_equal("missing_field")
	# 설정 값 하나 검사(set_value 경로)
	assert_bool(SettingsData.validate_value("audio", "master", 1.5).has_error_code(&"setting_out_of_range")).is_true()
	assert_bool(SettingsData.validate_value("display", "max_fps", 20).has_error_code(&"setting_out_of_range")).is_true()
	assert_bool(SettingsData.validate_value("display", "max_fps", 0).ok).is_true()
	assert_bool(SettingsData.validate_value("parental", "break_reminder_min", 25).has_error_code(&"setting_out_of_range")).is_true()
	assert_bool(SettingsData.validate_value("display", "nope", 1).has_error_code(&"setting_unknown")).is_true()
	assert_bool(SettingsData.validate_value("nope", "master", 1).has_error_code(&"setting_unknown")).is_true()


## @test-id SD-T07
func test_no_personal_data_fields() -> void:
	# 개인 항목 허용 목록 = profile.nickname 하나(D-011, REQ-SAFE-905·001). 실명·나이·연락처·위치(지리)·학교 등은 0.
	const FORBIDDEN := ["real_name", "realname", "full_name", "first_name", "last_name", "family_name", "birth", "age",
			"email", "mail", "phone", "tel", "address", "addr", "school", "grade", "gps", "latitude", "longitude", "geo",
			"contact", "gender", "sex", "ip", "device_id", "account", "password", "city", "country", "photo", "face_id"]
	var paths := SaveData.schema_field_paths()
	paths.append_array(SettingsData.schema_field_paths())
	for path: String in paths:
		var tokens := PackedStringArray()
		for seg: String in path.split("."):
			tokens.append(seg)
			tokens.append_array(seg.split("_"))
		for word: String in FORBIDDEN:
			assert_bool(tokens.has(word)).override_failure_message("personal-data-like field: %s (%s)" % [path, word]).is_false()
	var personal: Array = []
	for path: String in SaveData.schema_field_paths():
		if path.begins_with("profile."):
			personal.append(path)
	_assert_same(personal, ["profile.nickname"], "profile fields")
	# 목록이 실제 문서와 어긋나지 않는다: 예시 문서의 모든 필드 경로가 스키마 목록에 있다(레코드 ID는 *)
	var known := {}
	for p: String in paths:
		known[p] = true
	for leaf: String in _leaf_paths(_ints(_read_json(EXAMPLE_PATH)), ""):
		assert_bool(known.has(leaf)).override_failure_message("field not in schema list: " + leaf).is_true()
	for leaf: String in _leaf_paths(SettingsData.create_default("ko").to_dict(), ""):
		assert_bool(known.has(leaf)).override_failure_message("settings field not in schema list: " + leaf).is_true()


## 문서의 잎 경로(레코드 사전 아래 키는 *, 초안 program·목록은 잎으로).
func _leaf_paths(v: Variant, path: String) -> PackedStringArray:
	const RECORD_MAPS := ["progress.worlds", "progress.stages", "progress.missions", "drafts", "achievements", "stats"]
	var out := PackedStringArray()
	if typeof(v) != TYPE_DICTIONARY or path.ends_with(".program") or (path == "progress.last_location" and v == null):
		out.append(path)
		return out
	var d: Dictionary = v
	if d.is_empty():
		return out
	for k: Variant in d.keys():
		var seg: String = "*" if RECORD_MAPS.has(path) else String(k)
		var child: String = seg if path == "" else path + "." + seg
		if path == "stats":
			out.append(child)
			continue
		out.append_array(_leaf_paths(d[k], child))
	return out


## @test-id SD-T08
func test_integers_from_json_floats() -> void:
	var text := FileAccess.get_file_as_string(EXAMPLE_PATH)
	var j := JSON.new()
	assert_int(j.parse(text)).is_equal(OK)
	var raw: Dictionary = j.data
	# Godot JSON은 정수를 float로 준다(DATA_MODEL F-1)
	assert_int(typeof((raw["wallet"] as Dictionary)["coins"])).is_equal(TYPE_FLOAT)
	var s: SaveData = SaveData.from_dict(raw).value
	assert_int(typeof(s.coins)).is_equal(TYPE_INT)
	assert_int(s.coins).is_equal(120)
	var d := s.to_dict()
	var stage: Dictionary = ((d["progress"] as Dictionary)["stages"] as Dictionary)["adventure_island.s01"]
	for key: String in ["best_stars", "best_blocks", "best_commands", "attempts", "first_cleared_at", "hints_used_max_level"]:
		assert_int(typeof(stage[key])).override_failure_message(key).is_equal(TYPE_INT)
	for key: String in ["schema_version", "created_at", "updated_at", "xp_total"]:
		assert_int(typeof(d[key])).override_failure_message(key).is_equal(TYPE_INT)
	assert_int(typeof((d["stats"] as Dictionary)["play_time_sec"])).is_equal(TYPE_INT)
	var program: Dictionary = ((d["drafts"] as Dictionary)["adventure_island.s02"] as Dictionary)["program"]
	assert_int(typeof(program["next_node_seq"])).is_equal(TYPE_INT)
	assert_int(typeof((((program["main"] as Array)[0] as Dictionary)["params"] as Dictionary)["steps"])).is_equal(TYPE_INT)
	# 소수는 오류(정수 필드)
	var cases: Array = [
		["wallet.coins", func(x: Dictionary) -> void: (x["wallet"] as Dictionary)["coins"] = 1.5],
		["xp_total", func(x: Dictionary) -> void: x["xp_total"] = 2.25],
		["progress.stages.adventure_island.s01.best_stars",
			func(x: Dictionary) -> void: (((x["progress"] as Dictionary)["stages"] as Dictionary)["adventure_island.s01"] as Dictionary)["best_stars"] = 2.5],
		["created_at", func(x: Dictionary) -> void: x["created_at"] = 1795833600.5],
	]
	for c: Array in cases:
		var bad: Dictionary = raw.duplicate(true)
		(c[1] as Callable).call(bad)
		var r := SaveData.from_dict(bad)
		assert_bool(r.ok).override_failure_message("1.5-like value accepted at " + String(c[0])).is_false()
		assert_str(_issue_codes(r).get(c[0], "")).is_equal("bad_type")
	# (P6-F2 BUG-0085) stats.<키>는 선택 키 — 소수는 정수로 받지 않는다: 그 키만 버리고 경고(저장 나머지는 받음)
	var bad_stat: Dictionary = raw.duplicate(true)
	(bad_stat["stats"] as Dictionary)["runs_total"] = 0.5
	var rs := SaveData.from_dict(bad_stat)
	assert_bool(rs.ok).override_failure_message(str(rs.to_dict())).is_true()
	assert_bool((rs.value as SaveData).stats.has("runs_total")).override_failure_message("0.5 accepted at stats.runs_total").is_false()
	assert_int(rs.warnings.size()).is_equal(1)
	assert_str(String(rs.warnings[0].code)).is_equal(String(SaveData.OPTIONAL_REPAIRED))
	assert_str(String(rs.warnings[0].args.get("field", ""))).is_equal("stats.runs_total")
	# 설정: 정수 필드에 소수 → 그 필드만 기본값(관대한 읽기) + 경고
	var sj := JSON.new()
	assert_int(sj.parse(SETTINGS_EXAMPLE)).is_equal(OK)
	var sraw: Dictionary = sj.data
	(sraw["display"] as Dictionary)["max_fps"] = 59.5
	var sr := SettingsData.from_dict(sraw)
	assert_bool(sr.ok).is_true()
	assert_int((sr.value as SettingsData).get_value("display", "max_fps")).is_equal(60)
	assert_int(sr.warnings.size()).is_equal(1)


## (P6-F2 — BUG-0085 · RA-06) 선택 키 하나가 틀려도 저장 전체를 버리지 않는다 — 그 키만 버리거나 고쳐 읽고 경고(save_optional_repaired) 하나씩.
## 검토 재현표의 꼴 그대로(바람방울 중복·문자열 아님·null · stats 목록 자리에 글 · play_time_sec −1·12.5·1e19·2^53−10) + 같은 꼴의 옛 선택 키.
## 옛 필수 규칙(장착 미보유 · 코인 음수)은 그대로 save_invalid(SD-T06) — 여기서도 한 번 더 확인.
## @test-id BUG-0085
func test_broken_optional_key_drops_only_that_key() -> void:
	var w: String = "progress.worlds.adventure_island"
	var st: String = "progress.stages.adventure_island.s01"
	# [망가뜨리기, 경고 field, 읽은 뒤 확인(SaveData → bool)]
	var cases: Array = [
		[func(d: Dictionary) -> void: _world(d)["hub_collectibles"] = ["adventure_island.bell_01", "adventure_island.bell_01"],
			w + ".hub_collectibles", func(s: SaveData) -> bool: return s.worlds["adventure_island"]["hub_collectibles"] == ["adventure_island.bell_01"]],
		[func(d: Dictionary) -> void: _world(d)["hub_collectibles"] = ["adventure_island.bell_02", 7, null],
			w + ".hub_collectibles", func(s: SaveData) -> bool: return s.worlds["adventure_island"]["hub_collectibles"] == ["adventure_island.bell_02"]],
		[func(d: Dictionary) -> void: _world(d)["hub_collectibles"] = null,
			w + ".hub_collectibles", func(s: SaveData) -> bool: return not (s.worlds["adventure_island"] as Dictionary).has("hub_collectibles")],
		[func(d: Dictionary) -> void: _world(d)["hub_collectibles_bonus"] = "yes",
			w + ".hub_collectibles_bonus", func(s: SaveData) -> bool: return not (s.worlds["adventure_island"] as Dictionary).has("hub_collectibles_bonus")],
		[func(d: Dictionary) -> void: _world(d)["module_version_seen"] = "one",
			w + ".module_version_seen", func(s: SaveData) -> bool: return not (s.worlds["adventure_island"] as Dictionary).has("module_version_seen")],
		[func(d: Dictionary) -> void: _stage(d)["process_stamps"] = ["used_hint", "magic", "used_hint"],
			st + ".process_stamps", func(s: SaveData) -> bool: return s.stages["adventure_island.s01"]["process_stamps"] == ["used_hint"]],
		[func(d: Dictionary) -> void: _stage(d)["coins_collected"] = "coin_1",
			st + ".coins_collected", func(s: SaveData) -> bool: return not (s.stages["adventure_island.s01"] as Dictionary).has("coins_collected")],
		[func(d: Dictionary) -> void: (d["stats"] as Dictionary)["blocks_succeeded_with"] = "move_forward",
			"stats.blocks_succeeded_with", func(s: SaveData) -> bool: return not s.stats.has("blocks_succeeded_with")],
		[func(d: Dictionary) -> void: (d["stats"] as Dictionary)["play_time_sec"] = -1,
			"stats.play_time_sec", func(s: SaveData) -> bool: return not s.stats.has("play_time_sec")],
		[func(d: Dictionary) -> void: (d["stats"] as Dictionary)["play_time_sec"] = 12.5,
			"stats.play_time_sec", func(s: SaveData) -> bool: return not s.stats.has("play_time_sec")],
		[func(d: Dictionary) -> void: (d["stats"] as Dictionary)["play_time_sec"] = 1e19,
			"stats.play_time_sec", func(s: SaveData) -> bool: return s.stats["play_time_sec"] == SaveData.INT_MAX],
		[func(d: Dictionary) -> void: (d["stats"] as Dictionary)["play_time_sec"] = 9007199254740982,
			"stats.play_time_sec", func(s: SaveData) -> bool: return s.stats["play_time_sec"] == SaveData.INT_MAX],
		[func(d: Dictionary) -> void: (d["stats"] as Dictionary)["hub_collectibles_total"] = {"n": 3},
			"stats.hub_collectibles_total", func(s: SaveData) -> bool: return not s.stats.has("hub_collectibles_total")],
	]
	for c: Array in cases:
		var raw := _read_json(EXAMPLE_PATH)
		(c[0] as Callable).call(raw)
		var r := SaveData.from_dict(raw)
		var field: String = c[1]
		assert_bool(r.ok).override_failure_message("whole save rejected for a broken optional key %s: %s" % [field, str(r.to_dict())]).is_true()
		if not r.ok:
			continue
		var s: SaveData = r.value
		assert_int(r.warnings.size()).override_failure_message(field + " " + str(r.to_dict())).is_equal(1)
		assert_str(String(r.warnings[0].code)).is_equal(String(SaveData.OPTIONAL_REPAIRED))
		assert_str(String(r.warnings[0].args.get("field", ""))).is_equal(field)
		assert_bool((c[2] as Callable).call(s)).override_failure_message("repaired value wrong at " + field).is_true()
		# 나머지는 그대로 — 지갑 · 스테이지 · 다른 통계 · 업적
		assert_int(s.coins).is_equal(120)
		assert_int(int(s.stages["adventure_island.s01"]["best_stars"])).is_equal(3)
		assert_int(int(s.stats["runs_total"])).is_equal(12)
		# 고쳐 읽은 꼴은 다시 검사해도 깨끗하다(쓰기 전 검증이 막지 않음) · 다시 읽어도 경고 없음
		assert_array(s.validate()).is_empty()
		assert_int(SaveData.from_dict(s.to_dict()).warnings.size()).override_failure_message(field).is_equal(0)
	# 옛 필수 규칙은 그대로 오류 — 선택 키 관대함이 넓어지지 않았다
	var bad_coins := _read_json(EXAMPLE_PATH)
	(bad_coins["wallet"] as Dictionary)["coins"] = -1
	assert_str(String(SaveData.from_dict(bad_coins).error.code)).is_equal("save_invalid")
	var bad_equip := _read_json(EXAMPLE_PATH)
	((bad_equip["character"] as Dictionary)["equipped"] as Dictionary)["outfit"] = "adventure_island.cos_vest"
	assert_str(String(SaveData.from_dict(bad_equip).error.code)).is_equal("save_invalid")


static func _world(d: Dictionary) -> Dictionary:
	return ((d["progress"] as Dictionary)["worlds"] as Dictionary)["adventure_island"]


static func _stage(d: Dictionary) -> Dictionary:
	return ((d["progress"] as Dictionary)["stages"] as Dictionary)["adventure_island.s01"]
