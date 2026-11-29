class_name LocalizationManager
extends RefCounted
## [시그니처 골격 — 구현 P1-C] 카탈로그 읽기·검증·등록(TranslationPort)과 로케일 전환(ARCHITECTURE §5.14.8).
## 문장을 만들지 않는다 — 키+인수(§5.7). 규칙 LC-1~LC-4.
signal locale_changed(locale: String)          # EventManager.locale_changed로도 중계

var _translation: TranslationPort
var _core_data: CoreDataPort
var _platform: PlatformPort
var _events: EventManager
var _logger: BokoLog


func _init(translation: TranslationPort, core_data: CoreDataPort, platform: PlatformPort,
		events: EventManager, logger: BokoLog) -> void:
	_translation = translation
	_core_data = core_data
	_platform = platform
	_events = events
	_logger = logger


## 부팅 1회: localization/<locale>/*.json 전부 → 검증(LC-1·LC-2) → add_catalog(&"core", locale, messages).
## ko·en 둘 다 있어야 ok. ok → value = PackedStringArray(등록한 로케일).
func load_core_catalogs() -> Result:
	return _not_implemented("load_core_catalogs")


func register_module_catalogs(_record: ModuleRecord) -> Result:
	return _not_implemented("register_module_catalogs")


func register_catalog(_source_id: StringName, _locale: String, _messages: Dictionary) -> Result:
	return _not_implemented("register_catalog")


func unregister_source(_source_id: StringName) -> void:
	pass


## 지원하지 않는 로케일 = failure(&"locale_unsupported"). 같은 값 = ok(신호 없음). 저장하지 않는다.
func set_locale(_locale: String) -> Result:
	return _not_implemented("set_locale")


func get_locale() -> String:
	return ""


func get_supported_locales() -> PackedStringArray:
	return PackedStringArray()


func resolve_initial_locale(_saved_locale: String) -> String:
	return ""


func translate(key: String, _args: Dictionary = {}) -> String:
	return key


func has_key(_key: String, _locale: String) -> bool:
	return false


func missing_keys(_keys: PackedStringArray, _locale: String) -> PackedStringArray:
	return PackedStringArray()


func _not_implemented(what: String) -> Result:
	return Result.failure_code(&"not_implemented", "LocalizationManager.%s is not implemented yet" % what)
