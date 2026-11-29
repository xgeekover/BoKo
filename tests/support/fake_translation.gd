class_name FakeTranslation
extends TranslationPort
## [테스트 대역 — tests/support 전용] TranslationPort 대역(ARCHITECTURE §4.5): TranslationServer를 건드리지 않는다.
## - translate()는 **키를 그대로** 돌려준다(대체 순서·문장 없음) — 문장이 필요한 시험은 실물 GodotTranslationAdapter를 쓴다.
## - has_key()·loaded_locales()는 넣은 카탈로그를 그대로 반영한다(LocalizationManager의 누락 판정을 시험할 수 있게).
## - 모든 호출을 calls에 기록한다: {"op": StringName, "source": …, "locale": …, "key": …, "count": …}.

var calls: Array[Dictionary] = []
## source_id → {locale → messages(복사본)}
var catalogs: Dictionary = {}
var locale: String = "ko"


func add_catalog(source_id: StringName, p_locale: String, messages: Dictionary) -> void:
	calls.append({"op": &"add_catalog", "source": source_id, "locale": p_locale, "count": messages.size()})
	if not catalogs.has(source_id):
		catalogs[source_id] = {}
	(catalogs[source_id] as Dictionary)[p_locale] = messages.duplicate(true)


func remove_catalogs(source_id: StringName) -> void:
	calls.append({"op": &"remove_catalogs", "source": source_id})
	catalogs.erase(source_id)


func set_locale(p_locale: String) -> void:
	calls.append({"op": &"set_locale", "locale": p_locale})
	locale = p_locale


func get_locale() -> String:
	return locale


func translate(key: String, _args: Dictionary = {}) -> String:
	calls.append({"op": &"translate", "key": key})
	return key


func has_key(key: String, p_locale: String) -> bool:
	for src: Variant in catalogs.keys():
		var by_locale: Dictionary = catalogs[src]
		if by_locale.has(p_locale) and (by_locale[p_locale] as Dictionary).has(key):
			return true
	return false


func loaded_locales() -> PackedStringArray:
	var seen: Dictionary = {}
	for src: Variant in catalogs.keys():
		for loc: Variant in (catalogs[src] as Dictionary).keys():
			seen[String(loc)] = true
	var out: PackedStringArray = PackedStringArray(seen.keys())
	out.sort()
	return out


## 기록된 호출 중 op가 같은 것의 수.
func count_calls(op: StringName) -> int:
	var n: int = 0
	for c: Dictionary in calls:
		if StringName(c["op"]) == op:
			n += 1
	return n
