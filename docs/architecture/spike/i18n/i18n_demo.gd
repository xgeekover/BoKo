extends Control
## BoKo spike (D-012): build Translation objects at runtime from JSON,
## register them in TranslationServer, switch locale, check tr().
## Headless: prints I18N lines and quits. Windowed: also saves screenshots
## (default font, Korean glyphs; one label with system fallback disabled).
##
## User args: --out=<abs path prefix>

var out_prefix: String = ""
var nofb_mode: String = "dup"  # dup | deepdup | none
var lines: PackedStringArray = []


func _log(s: String) -> void:
	lines.append(s)
	print("I18N ", s)


func _load_json_dict(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


func _make_translation(locale: String, entries: Dictionary) -> Translation:
	var t := Translation.new()
	t.locale = locale
	for k: String in entries:
		t.add_message(StringName(k), String(entries[k]))
	return t


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_prefix = a.trim_prefix("--out=")
		if a.begins_with("--nofb="):
			nofb_mode = a.trim_prefix("--nofb=")

	# 1) Core strings -> main domain
	for loc: String in ["ko", "en"]:
		var t := _make_translation(loc, _load_json_dict("res://localization/%s/core.json" % loc))
		TranslationServer.add_translation(t)
	# 2) Module strings -> main domain too (namespaced keys, D-012)
	for loc: String in ["ko", "en"]:
		var mt := _make_translation(loc, _load_json_dict("res://modules/adventure_island/locales/%s.json" % loc))
		TranslationServer.add_translation(mt)
	# 3) Module strings -> separate translation domain (4.4+ API), for isolation/unload
	var dom := TranslationServer.get_or_add_domain(&"adventure_island")
	for loc: String in ["ko", "en"]:
		dom.add_translation(_make_translation(loc, _load_json_dict("res://modules/adventure_island/locales/%s.json" % loc)))

	_log("loaded_locales=%s" % [TranslationServer.get_loaded_locales()])
	for loc: String in ["ko", "en", "ko_KR", "fr"]:
		TranslationServer.set_locale(loc)
		_log("locale=%s get_locale=%s run=%s step=%s greet=%s only_ko=%s missing=%s module_title=%s domain_title=%s" % [
			loc, TranslationServer.get_locale(), tr("core.ui.run"), tr("core.ui.step"),
			tr("core.greeting").format({"name": "보코"}), tr("core.only_ko"), tr("core.no_such_key"),
			tr("adventure_island.title"), dom.translate(&"adventure_island.title"),
		])
	# Unload a module's domain (world switch / module disable)
	TranslationServer.remove_domain(&"adventure_island")
	_log("after remove_domain has_domain=%s" % TranslationServer.has_domain(&"adventure_island"))

	var ff: Font = ThemeDB.fallback_font
	_log("fallback_font class=%s allow_system_fallback=%s" % [ff.get_class(), ff.get("allow_system_fallback")])

	if DisplayServer.get_name() == "headless" or out_prefix == "":
		get_tree().quit(0)
		return
	_build_ui()
	await _shot("ko")
	await _shot("en")
	get_tree().quit(0)


var _ko_label: Label
var _auto_label: Label
var _nofb_label: Label


func _build_ui() -> void:
	var vb := VBoxContainer.new()
	vb.position = Vector2(16, 16)
	add_child(vb)
	_auto_label = Label.new()
	_auto_label.text = "core.ui.run"  # auto-translated by Control (auto_translate_mode inherit)
	vb.add_child(_auto_label)
	_ko_label = Label.new()
	vb.add_child(_ko_label)
	_nofb_label = Label.new()
	if nofb_mode != "none":
		var nofb := (ThemeDB.fallback_font as FontFile).duplicate(nofb_mode == "deepdup") as FontFile
		if nofb_mode == "deepdup":
			nofb.clear_cache()  # do not share glyph cache textures with the default font
		nofb.allow_system_fallback = false
		_nofb_label.add_theme_font_override("font", nofb)
	vb.add_child(_nofb_label)
	var b := Button.new()
	b.text = "core.ui.step"
	b.custom_minimum_size = Vector2(160, 64)
	vb.add_child(b)


func _shot(loc: String) -> void:
	TranslationServer.set_locale(loc)
	_ko_label.text = "tr(): %s / %s — 가나다 보코 코딩 모험" % [tr("core.ui.run"), tr("core.greeting").format({"name": "Boko"})]
	_nofb_label.text = ("system fallback OFF(%s): 보코 코딩 모험 / Boko" % nofb_mode) if nofb_mode != "none" else "(no override label)"
	for i in 5:
		await get_tree().process_frame
	_log("auto_label(%s)=%s" % [loc, _auto_label.text])
	var img := get_viewport().get_texture().get_image()
	_log("screenshot %s err=%d" % [loc, img.save_png("%s_%s.png" % [out_prefix, loc])])
