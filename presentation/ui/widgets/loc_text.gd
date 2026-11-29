class_name LocText
extends Label
## 인수가 있는 문장 라벨(UI_UX_SPEC §9.2-2 — `key`·`args`를 보관하고 NOTIFICATION_TRANSLATION_CHANGED에서 다시 그린다).
## 화면 코드는 번역된 문장을 저장하지 않는다 — 이 라벨만 tr(key).format(args) 결과를 text에 넣고, 자동 번역은 끈다
## (이미 번역된 문장을 키로 다시 번역하지 않게).

var _key: String = ""
var _args: Dictionary = {}


func _init() -> void:
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED


func set_key(key: String, args: Dictionary = {}) -> void:
	_key = key
	_args = args.duplicate(true)
	_render()


func get_key() -> String:
	return _key


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_render()


func _render() -> void:
	if _key.is_empty():
		text = ""
		return
	text = tr(_key).format(_args)
