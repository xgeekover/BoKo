extends GdUnitTestSuite
## (P6-AR — 계획 ID 없음) 꾸미기 Core 19 · 업적 Core 21 아이콘 SVG(UI_UX_SPEC §7.6 · DATA_MODEL §11 카탈로그 icon 경로 · GAME_DESIGN §7.5·§7.7 id 표):
## 자리 = res://assets/ui/icons/{cosmetics,achievements}/<name>.svg(자체 제작 접두 — THIRD_PARTY.md), 48 격자, 둥근 획 ≥ 2.5, 잉크 한 색 + 강조 한 색,
## 글자 없음(<text> 없음 — 번역 밖), 가져오기 svg/scale = 2.0(asset_check TX-2), 실제로 읽혀 48 × 2 = 96 px 그림이 된다.
## **실물**: 파일 · Image.load_svg_from_string · ResourceLoader. 대역 없음. 24 px 가독성·독창성 눈 확인 = 사람 확인 대기(메모 N-AR).

const COSMETICS: PackedStringArray = ["hat_explorer", "color_coral", "hat_straw", "color_lavender", "color_ocean", "outfit_scarf",
		"outfit_bowtie", "color_berry", "outfit_glasses", "hat_captain", "outfit_star_vest", "acc_cape", "acc_pinwheel", "acc_flag",
		"acc_lantern", "acc_kite", "color_gold", "hat_crown", "acc_tangly"]
const ACHIEVEMENTS: PackedStringArray = ["first_run", "first_clear", "first_three_star", "stages_10", "stages_30", "stars_60",
		"three_stars_20", "three_stars_all", "gems_10", "gems_all", "step_5", "retry_3", "retry_15", "no_hint_10", "block_repeat",
		"block_forever", "block_if_else", "block_function", "block_variable", "block_logic", "bells_all"]
const INK: String = "#1F2A44"


func test_core_cosmetic_and_achievement_icons_follow_the_icon_rules() -> void:
	assert_int(COSMETICS.size()).is_equal(19)
	assert_int(ACHIEVEMENTS.size()).is_equal(21)
	var all: Dictionary = {}
	for n: String in COSMETICS:
		all["res://assets/ui/icons/cosmetics/%s.svg" % n] = true
	for n2: String in ACHIEVEMENTS:
		all["res://assets/ui/icons/achievements/%s.svg" % n2] = true
	var stroke_re := RegEx.create_from_string("stroke-width=\"([0-9.]+)\"")
	var fill_re := RegEx.create_from_string("fill=\"(#[0-9A-Fa-f]{6})\"")
	for path: String in all.keys():
		assert_bool(FileAccess.file_exists(path)).override_failure_message("%s missing" % path).is_true()
		var text: String = FileAccess.get_file_as_string(path)
		assert_str(text).contains("viewBox=\"0 0 48 48\"")
		assert_str(text).contains("self-made, P6-AR")
		assert_bool(text.contains("<text")).override_failure_message("%s has text" % path).is_false()
		assert_bool(text.contains("<image")).override_failure_message("%s embeds a picture" % path).is_false()
		for m: RegExMatch in stroke_re.search_all(text):
			assert_float(m.get_string(1).to_float()).override_failure_message("%s thin stroke" % path).is_greater_equal(2.5)
		var accents: Dictionary = {}
		for m2: RegExMatch in fill_re.search_all(text):
			var c: String = m2.get_string(1).to_upper()
			if c != INK:
				accents[c] = true
		assert_int(accents.size()).override_failure_message("%s accents %s" % [path, accents.keys()]).is_less_equal(1)
		var img := Image.new()
		assert_int(img.load_svg_from_string(text, 2.0)).is_equal(OK)
		assert_int(img.get_width()).is_equal(96)
		assert_int(img.get_height()).is_equal(96)
		var cfg := ConfigFile.new()
		assert_int(cfg.load(path + ".import")).override_failure_message("%s.import missing" % path).is_equal(OK)
		assert_float(float(cfg.get_value("params", "svg/scale", 1.0))).is_equal(2.0)
		assert_int(int(cfg.get_value("params", "compress/mode", -1))).is_equal(0)
		assert_bool(ResourceLoader.exists(path)).is_true()
	# 폴더에 다른 파일이 없다(모듈 아이콘은 모듈 폴더 — R-8)
	for dir: String in ["res://assets/ui/icons/cosmetics/", "res://assets/ui/icons/achievements/"]:
		for f: String in DirAccess.get_files_at(dir):
			if f.ends_with(".svg"):
				assert_bool(all.has(dir + f)).override_failure_message("unexpected icon %s" % f).is_true()
