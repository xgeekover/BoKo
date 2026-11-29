class_name GodotTranslationAdapter
extends TranslationPort
## TranslationPort 실구현(ARCHITECTURE §5.7, ADR-0008, G-9): 카탈로그마다 `Translation` 객체를 만들어 TranslationServer
## **메인 도메인**에 등록한다. 별도 TranslationDomain은 쓰지 않는다(D-034 — 한 화면·한 문장 안에 Core와 모듈 문장이 섞인다).
## 출처(source_id)마다 따로 쥐므로 remove_catalogs(module_id)는 그 출처의 객체만 뺀다(MODULE_SYSTEM E-6).
## translate()의 대체 순서 = 현재 로케일(→ 언어 부분) → en → ko → 키(mark_missing이면 【key】 — 디버그 표시, N-C05).
## Control의 자동 번역(`tr()`)은 엔진의 대체 하나(internationalization/locale/fallback = en)만 쓴다 — ko 대체는 이 메서드에만 있다.
## TranslationServer는 프로세스 전역이다: 테스트는 after_test에서 remove_catalogs()/clear()로 지운다(TEST_PLAN DT-6).

const MISSING_OPEN: String = "【"
const MISSING_CLOSE: String = "】"
const FALLBACK_LOCALES: Array[String] = ["en", "ko"]

## source_id(StringName) → {locale(String) → Translation}. 넣은 순서 = 찾는 순서(Core가 먼저).
var _objects: Dictionary = {}
var _mark_missing: bool = false


func _init(mark_missing: bool = false) -> void:
	_mark_missing = mark_missing


func add_catalog(source_id: StringName, locale: String, messages: Dictionary) -> void:
	if not _objects.has(source_id):
		_objects[source_id] = {}
	var by_locale: Dictionary = _objects[source_id]
	if by_locale.has(locale):
		TranslationServer.remove_translation(by_locale[locale] as Translation)
	var t := Translation.new()
	t.locale = locale
	for k: Variant in messages.keys():
		t.add_message(StringName(String(k)), StringName(String(messages[k])))
	TranslationServer.add_translation(t)
	by_locale[locale] = t


func remove_catalogs(source_id: StringName) -> void:
	if not _objects.has(source_id):
		return
	var by_locale: Dictionary = _objects[source_id]
	for loc: Variant in by_locale.keys():
		TranslationServer.remove_translation(by_locale[loc] as Translation)
	_objects.erase(source_id)


func set_locale(locale: String) -> void:
	TranslationServer.set_locale(locale)


func get_locale() -> String:
	return TranslationServer.get_locale()


## 대체 순서: 현재 로케일 → en → ko → 키 그대로 (DATA_MODEL §3.1). args가 있으면 String.format()으로 `{name}`을 채운다.
func translate(key: String, args: Dictionary = {}) -> String:
	for loc: String in _chain():
		var msg: String = _lookup(key, loc)
		if not msg.is_empty():
			return msg.format(args) if not args.is_empty() else msg
	return MISSING_OPEN + key + MISSING_CLOSE if _mark_missing else key


func has_key(key: String, locale: String) -> bool:
	return not _lookup(key, locale).is_empty()


func loaded_locales() -> PackedStringArray:
	var seen: Dictionary = {}
	for src: Variant in _objects.keys():
		for loc: Variant in (_objects[src] as Dictionary).keys():
			seen[String(loc)] = true
	var out: PackedStringArray = PackedStringArray(seen.keys())
	out.sort()
	return out


## 이 어댑터가 넣은 Translation 객체를 모두 뺀다(테스트 정리·앱 종료용 보조).
func clear() -> void:
	for src: Variant in _objects.keys():
		var by_locale: Dictionary = _objects[src]
		for loc: Variant in by_locale.keys():
			TranslationServer.remove_translation(by_locale[loc] as Translation)
	_objects.clear()


func _lookup(key: String, locale: String) -> String:
	for src: Variant in _objects.keys():
		var by_locale: Dictionary = _objects[src]
		if by_locale.has(locale):
			var m: String = String((by_locale[locale] as Translation).get_message(StringName(key)))
			if not m.is_empty():
				return m
	return ""


func _chain() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var cur: String = get_locale()
	out.append(cur)
	var lang: String = cur.get_slice("_", 0)
	if not out.has(lang):
		out.append(lang)
	for loc: String in FALLBACK_LOCALES:
		if not out.has(loc):
			out.append(loc)
	return out
