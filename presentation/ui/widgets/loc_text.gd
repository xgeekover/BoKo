class_name LocText
extends Label
## 인수가 있는 문장 라벨(UI_UX_SPEC §9.2-2 — `key`·`args`를 보관하고 NOTIFICATION_TRANSLATION_CHANGED에서 다시 그린다).
## 화면 코드는 번역된 문장을 저장하지 않는다 — 이 라벨만 tr(key).format(args) 결과를 text에 넣고, 자동 번역은 끈다
## (이미 번역된 문장을 키로 다시 번역하지 않게).
## (P4-U) key_arg_names: 값이 **번역 키**인 인수 이름(섬 이름·스테이지 제목 등 — 잠금 해제 조건 문장). 그릴 때마다 그 값도 tr()로 바꾼다 —
##   언어를 바꾸면 이름도 새 언어로(번역된 이름을 저장하지 않는다).

var _key: String = ""
var _args: Dictionary = {}
var _key_arg_names: PackedStringArray = PackedStringArray()


func _init() -> void:
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED


func set_key(key: String, args: Dictionary = {}, key_arg_names: PackedStringArray = PackedStringArray()) -> void:
	_key = key
	_args = args.duplicate(true)
	_key_arg_names = key_arg_names
	_render()


func get_key() -> String:
	return _key


func get_args() -> Dictionary:
	return _args.duplicate(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_render()


func _render() -> void:
	if _key.is_empty():
		text = ""
		return
	var args: Dictionary = _args
	if not _key_arg_names.is_empty():
		args = _args.duplicate()
		for n: String in _key_arg_names:
			if args.has(n):
				args[n] = tr(String(args[n]))
	text = tr(_key).format(args)
