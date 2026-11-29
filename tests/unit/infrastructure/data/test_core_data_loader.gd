extends GdUnitTestSuite
## CoreDataLoader(CoreDataPort 실물, ARCHITECTURE §5.14.8) — 실제 res://localization 나열·읽기 + user://test/<suite>/ 견본 폴더(DT-5)로
## 크기·BOM·경로 안전 시험. 계획 ID 없음.

const ROOT := "user://test/core_data_loader/"


func before_test() -> void:
	_wipe(ROOT)
	DirAccess.make_dir_recursive_absolute(ROOT + "loc/ko")
	DirAccess.make_dir_recursive_absolute(ROOT + "loc/en/sub")
	DirAccess.make_dir_recursive_absolute(ROOT + "data/blocks")


func after_test() -> void:
	_wipe(ROOT)


func _wipe(dir: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for f: String in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		_wipe(dir.path_join(d))
	DirAccess.remove_absolute(dir)


func _write(path: String, bytes: PackedByteArray) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_buffer(bytes)
	f.close()


func test_real_project_catalogs_listed_and_read() -> void:
	var loader := CoreDataLoader.new()
	var locales := loader.list_catalog_locales()
	assert_array(Array(locales)).contains(["en", "ko"])
	var files := loader.list_catalog_files("ko")
	assert_array(Array(files)).contains(["res://localization/ko/brand.json", "res://localization/ko/ui.json"])
	for p: String in files:
		assert_str(p).starts_with("res://localization/ko/").ends_with(".json")
	var r := loader.read_catalog("res://localization/ko/brand.json")
	assert_str(String(r.status)).is_equal("ok")
	assert_str(r.text).contains("\"core.brand.product_name\"")


func test_lists_only_json_and_only_direct_children() -> void:
	_write(ROOT + "loc/ko/b.json", "{}".to_utf8_buffer())
	_write(ROOT + "loc/ko/a.json", "{}".to_utf8_buffer())
	_write(ROOT + "loc/ko/readme.txt", "x".to_utf8_buffer())
	_write(ROOT + "loc/en/sub/deep.json", "{}".to_utf8_buffer())
	var loader := CoreDataLoader.new(ROOT + "data", ROOT + "loc")
	assert_array(Array(loader.list_catalog_locales())).is_equal(["en", "ko"])
	assert_array(Array(loader.list_catalog_files("ko"))).is_equal([ROOT + "loc/ko/a.json", ROOT + "loc/ko/b.json"])
	assert_array(Array(loader.list_catalog_files("en"))).is_empty()
	assert_array(Array(loader.list_catalog_files("../ko"))).is_empty()
	assert_array(Array(loader.list_catalog_files("zz"))).is_empty()


func test_read_core_data_relative_and_unsafe_paths() -> void:
	_write(ROOT + "data/blocks/blocks.json", "{\"format\": \"boko.blocks\"}".to_utf8_buffer())
	var loader := CoreDataLoader.new(ROOT + "data/", ROOT + "loc/")
	var ok := loader.read_core_data("blocks/blocks.json")
	assert_str(String(ok.status)).is_equal("ok")
	assert_str(ok.text).contains("boko.blocks")
	for bad: String in ["", "/blocks/blocks.json", "../loc/ko/a.json", "blocks/../blocks/blocks.json", "blocks\\blocks.json",
			"res://core/data/blocks/blocks.json", "blocks//blocks.json"]:
		assert_str(String(loader.read_core_data(bad).status)).override_failure_message(bad).is_equal("not_found")
	assert_str(String(loader.read_core_data("blocks/none.json").status)).is_equal("not_found")
	# read_catalog는 카탈로그 루트 밖을 읽지 않는다
	assert_str(String(loader.read_catalog(ROOT + "data/blocks/blocks.json").status)).is_equal("not_found")
	assert_str(String(loader.read_catalog(ROOT + "loc/../data/blocks/blocks.json").status)).is_equal("not_found")


func test_size_limit_and_bom_kept_visible() -> void:
	var big := PackedByteArray()
	big.resize(CoreDataLoader.MAX_CATALOG_BYTES + 1)
	big.fill(32)
	_write(ROOT + "loc/ko/big.json", big)
	var bom := PackedByteArray([0xEF, 0xBB, 0xBF])
	bom.append_array("{\"a\": 1}".to_utf8_buffer())
	_write(ROOT + "loc/ko/bom.json", bom)
	var loader := CoreDataLoader.new(ROOT + "data", ROOT + "loc")
	assert_str(String(loader.read_catalog(ROOT + "loc/ko/big.json").status)).is_equal("too_large")
	var r := loader.read_catalog(ROOT + "loc/ko/bom.json")
	assert_str(String(r.status)).is_equal("ok")
	assert_int(r.text.unicode_at(0)).is_equal(0xFEFF)
	# 그래서 해석기가 거부한다
	var parsed := JsonCatalogLoader.parse(r.text, ROOT + "loc/ko/bom.json", "ko", "core")
	assert_str(String(((parsed.value as Array)[0] as BokoError).code)).is_equal("JSON_BOM")


func test_port_contract_shape() -> void:
	var loader := CoreDataLoader.new()
	assert_bool(loader is CoreDataPort).is_true()
	var missing := loader.read_catalog("res://localization/ko/none.json")
	assert_str(String(missing.status)).is_equal("not_found")
	assert_str(missing.text).is_empty()
