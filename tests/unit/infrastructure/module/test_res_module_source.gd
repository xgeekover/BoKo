extends GdUnitTestSuite
## ResModuleSource(ARCHITECTURE §5.5) — 실물 파일(고정 견본 tests/fixtures/modules/valid, user://test/res_module_source/).
## 대역 없음. 계획 ID 없음.

const ROOT: String = "res://tests/fixtures/modules/valid"
const TMP: String = "user://test/res_module_source"


func after_test() -> void:
	_rm_tree(TMP)


func _rm_tree(dir: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for f: String in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		_rm_tree(dir.path_join(d))
	DirAccess.remove_absolute(dir)


func test_lists_module_dirs_sorted() -> void:
	var src := ResModuleSource.new(ROOT)
	assert_str(String(src.get_source_id())).is_equal("builtin")
	assert_str(String(src.get_trust_level())).is_equal("builtin")
	assert_array(src.list_module_dirs()).contains_exactly([ROOT + "/alpha_world", ROOT + "/beta_world"])
	assert_array(ResModuleSource.new("res://tests/fixtures/modules/none_here").list_module_dirs()).is_empty()


func test_read_text_statuses() -> void:
	var src := ResModuleSource.new(ROOT)
	var ok: TextReadResult = src.read_text(ROOT + "/alpha_world/manifest.json", 262144)
	assert_str(String(ok.status)).is_equal("ok")
	assert_str(ok.text).contains("\"module_id\": \"alpha_world\"")
	assert_str(String(src.read_text(ROOT + "/alpha_world/manifest.json", 10).status)).is_equal("too_large")
	assert_str(String(src.read_text(ROOT + "/alpha_world/nope.json", 1000).status)).is_equal("not_found")
	# 루트 밖은 읽지 않는다
	assert_str(String(src.read_text("res://project.godot", 100000).status)).is_equal("not_found")
	assert_str(String(src.read_text(ROOT + "/alpha_world/../../../../project.godot", 100000).status)).is_equal("not_found")


func test_bom_is_kept_as_feff_so_the_validator_can_report_it() -> void:
	DirAccess.make_dir_recursive_absolute(TMP + "/bom_world")
	var f: FileAccess = FileAccess.open(TMP + "/bom_world/manifest.json", FileAccess.WRITE)
	f.store_buffer(PackedByteArray([0xEF, 0xBB, 0xBF, 0x7B, 0x7D]))
	f.close()
	var src := ResModuleSource.new(TMP, &"user", &"external")
	var r: TextReadResult = src.read_text(TMP + "/bom_world/manifest.json", 1000)
	assert_str(String(r.status)).is_equal("ok")
	assert_int(r.text.unicode_at(0)).is_equal(0xFEFF)
	assert_str(r.text.substr(1)).is_equal("{}")
	var rec: ModuleRecord = ModuleValidator.new(null, null, null, null, null, null, null, null).validate_module(TMP + "/bom_world", src,
			ValidationOptions.new())
	assert_str(String(rec.issues[0].code)).is_equal("JSON_BOM")


func test_exists_checks_do_not_escape_the_root() -> void:
	var src := ResModuleSource.new(ROOT)
	assert_bool(src.raw_file_exists(ROOT + "/alpha_world/world.json")).is_true()
	assert_bool(src.raw_file_exists(ROOT + "/alpha_world/stages/s09.json")).is_false()
	assert_bool(src.resource_exists(ROOT + "/alpha_world/scenes/hub.tscn")).is_true()
	assert_bool(src.resource_exists(ROOT + "/alpha_world/assets/ui/thumbnail.png")).is_true()
	assert_bool(src.resource_exists(ROOT + "/alpha_world/assets/ui/missing.png")).is_false()
	assert_bool(src.resource_exists("res://addons/gdUnit4/plugin.cfg")).is_false()
	assert_bool(src.raw_file_exists("res://project.godot")).is_false()


func test_list_files_filters_and_recurses() -> void:
	var src := ResModuleSource.new(ROOT)
	assert_array(src.list_files(ROOT + "/alpha_world/stages", PackedStringArray(["json"]), false)) \
			.contains_exactly([ROOT + "/alpha_world/stages/s01.json", ROOT + "/alpha_world/stages/s02.json"])
	var all: PackedStringArray = src.list_files(ROOT + "/alpha_world", PackedStringArray([".tscn", ".tres"]), true)
	assert_array(all).contains_exactly([ROOT + "/alpha_world/assets/materials/ground.tres", ROOT + "/alpha_world/scenes/hub.tscn"])
	assert_array(src.list_files("res://core", PackedStringArray(), true)).is_empty()


func test_inspect_scene_reads_text_without_loading() -> void:
	# P4-K 구현(MODULE_SYSTEM §3.6.2 ①·②): 의존 목록 + 텍스트 노드 — 로드 없음
	var path: String = ROOT + "/alpha_world/scenes/hub.tscn"
	var s: SceneInspection = ResModuleSource.new(ROOT).inspect_scene(path)
	assert_bool(s.ok).is_true()
	assert_array(Array(s.node_paths)).contains(["PlayerSpawn", "NpcPip"])
	assert_array(s.rule_issues).is_empty()
	assert_bool(ResourceLoader.has_cached(path)).is_false()
