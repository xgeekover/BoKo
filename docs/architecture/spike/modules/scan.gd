extends Node
## BoKo spike: scan res://modules/*/manifest.json the way D-009 describes,
## report JSON parse errors with line numbers, and show how listing behaves
## in the project folder vs. inside an exported PCK.

const MODULES_ROOT := "res://modules"


func _ready() -> void:
	var report := {
		"running_from_pack": OS.has_feature("template") or not OS.has_feature("editor"),
		"has_feature_editor": OS.has_feature("editor"),
		"main_pack_hint": ProjectSettings.globalize_path("res://"),
		"module_dirs": Array(DirAccess.get_directories_at(MODULES_ROOT)),
		"modules": {},
	}
	for dir_name: String in DirAccess.get_directories_at(MODULES_ROOT):
		var base := MODULES_ROOT.path_join(dir_name)
		var entry := {
			"dir_files": Array(DirAccess.get_files_at(base)),
			"resource_loader_list": Array(ResourceLoader.list_directory(base)),
		}
		var manifest_path := base.path_join("manifest.json")
		entry["manifest_exists"] = FileAccess.file_exists(manifest_path)
		if entry["manifest_exists"]:
			var text := FileAccess.get_file_as_string(manifest_path)
			entry["manifest_bytes"] = text.length()
			var json := JSON.new()
			var err := json.parse(text)
			if err == OK:
				entry["parse"] = "ok"
				entry["module_id"] = json.data.get("module_id", "")
			else:
				entry["parse"] = "error"
				entry["error_code"] = error_string(err)
				entry["error_line"] = json.get_error_line()
				entry["error_message"] = json.get_error_message()
		var loc_dir := base.path_join("locales")
		if DirAccess.dir_exists_absolute(loc_dir):
			var locs := {}
			for f: String in DirAccess.get_files_at(loc_dir):
				var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(loc_dir.path_join(f)))
				locs[f] = parsed
			entry["locales"] = locs
		if dir_name == "adventure_island":
			entry["icon_png_file_exists"] = FileAccess.file_exists(base.path_join("icon.png"))
			entry["icon_png_resource_exists"] = ResourceLoader.exists(base.path_join("icon.png"))
			var tex: Variant = load(base.path_join("icon.png"))
			entry["icon_png_load"] = str(tex)
			entry["prop_tscn_load"] = str(load(base.path_join("prop.tscn")))
			# JSON loaded as a Resource through ResourceLoader (JSON resource type)
			entry["stage_json_as_resource"] = str(load(base.path_join("stage_01.json")))
		report["modules"][dir_name] = entry
	print("SCAN_RESULT ", JSON.stringify(report))
	get_tree().quit(0)
