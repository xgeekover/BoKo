extends Control
# i18n_check 자기 검증 견본 — 하드코딩 표시 문자열(위반). 기대 목록 = ../../../expected_bad.txt
# 이 주석 안의 text = "주석은 보지 않는다" 는 위반이 아니다.

@onready var title_label: Label = $Title
@onready var run_button: Button = $Run


func _ready() -> void:
	title_label.text = "시작하기"
	run_button.text = "Run"
	run_button.tooltip_text = 'Back'
	$Name.placeholder_text = "별명"
	$Dialog.dialog_text = "정말 끝낼까?"
	$Dialog.ok_button_text = "OK"
	get_window().title = "BoKo"
	$Label.set_text("Hello")
	$Options.add_item("Option A")
	$Options.set_item_text(0, "Option B")
	$Tabs.add_tab("Blocks")
	$Tabs.set_tab_title(1, "기록")
	$Rich.append_text("[b]Bold text[/b]")
	$Rich.add_text("plain words")
	$Info.text = tr("Hello there")
	$Count.text = "Score: {n}".format({"n": 3})
	$Mixed.text = "core.ui.run" + " now"
	$Multi.text = (
		"first line"
		+ "core.ui.stop"
	)
	run_button.text += "!!" + "more"
	$Label3D.text = "Sky"
	$Id.text = &"not_display_id"
