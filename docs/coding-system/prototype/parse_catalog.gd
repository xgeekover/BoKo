extends SceneTree
func _initialize() -> void:
	var path := OS.get_environment("BOKO_REPO").path_join("docs/coding-system/blocks.catalog.json")  # BOKO_REPO = 저장소 루트
	var txt := FileAccess.get_file_as_string(path)
	var j := JSON.new()
	var err := j.parse(txt)
	if err != OK:
		print("CATALOG_PARSE FAIL line=%d %s" % [j.get_error_line() + 1, j.get_error_message()])
		quit(1)
		return
	var d: Dictionary = j.data
	var blocks: Array = d.blocks
	var non_int := 0
	for b in blocks:
		for i in b.inputs:
			for k in ["default", "min", "max", "max_length"]:
				if i.has(k) and (i[k] is float) and i[k] != floorf(i[k]):
					non_int += 1
	print("CATALOG_PARSE OK format=%s schema=%s blocks=%d fractional_ints=%d" % [d.format, d.schema_version, blocks.size(), non_int])
	quit(0)
