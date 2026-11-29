extends Control
# i18n_check 자기 검증 견본 — 허용되는 표시 문자열만(위반 0).


func _ready() -> void:
	$Title.text = "core.ui.menu.start"
	$Run.tooltip_text = &"core.ui.menu.settings"
	$Empty.text = ""
	$Zero.text = "0"
	$Slash.text = "/"
	$Times.text = "×"
	$Fmt.text = "%d / %d" % [1, 3]
	$Pad.text = "%05.2f%%" % 1.5
	$Ratio.text = "{used}/{max}".format({"used": 1, "max": 5})
	$Stars.text = "★ ★ ★"
	$Arrow.text = "→"
	$Tr.text = tr("core.ui.notice.boot_failed").format({"path": "user://logs/boko.log"})
	$Dyn.text = some_variable_name()
	$Dialog.dialog_text = "core.dialog.quit.body"
	$Tabs.add_tab("core.settings.tab.sound")
	if $Run.text == "Run":
		pass
	var text_size := 24
	print(text_size)


func some_variable_name() -> String:
	return "core.ui.loading"
