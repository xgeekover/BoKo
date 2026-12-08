class_name CoreCatalogIndex
extends RefCounted
## 모듈 검증이 대조하는 Core 이름 목록 색인(ModuleValidator 생성자 인수 `core_catalogs` — MODULE_SYSTEM §5.2 계약, Queen D-075 CR-S3).
## P4-M이 필드·질의를 정해 MODULE_SYSTEM §5.2에 적었다(v0.7.5). 값 객체 — I/O 없음(읽기는 application CoreCatalogReader).
## 담는 것(MODULE_SYSTEM §3.1 P-4 "Core 카탈로그 키" + §3.6.3 표현 값 목록 + DATA_MODEL §8.5 학습 분류):
##   ① Core 번역 카탈로그의 키(로케일마다) — 모듈 데이터의 `core.*` 참조 대조(G9 LOC_MISSING_KEY — MT-137)
##   ② 표현 값 목록(PresentationPresets — presets.json) — camera_preset·tile_style·map_anchor·tutorial_targets 대조(G7·G6)
##   ③ 학습 분류 이름(core/data/learning/categories.json) — manifest learning_categories·스테이지 learning.concepts·목표 category 대조
## 빠진 칸(null·빈 목록)은 "모름" — 그 대조를 건너뛴다(Core 데이터 없이 도는 단위 시험. 부팅·CLI는 늘 채운다).

var _keys: Dictionary = {}                        # locale(String) → Dictionary(key → true)
var _presets: PresentationPresets = null
var _categories: PackedStringArray = PackedStringArray()


## messages_by_locale: locale → Dictionary(key → 문장) 또는 key 목록(Array/PackedStringArray). presets·categories는 없어도 된다.
static func make(messages_by_locale: Dictionary, p_presets: PresentationPresets = null,
		p_categories: PackedStringArray = PackedStringArray()) -> CoreCatalogIndex:
	var idx := CoreCatalogIndex.new()
	for loc: Variant in messages_by_locale.keys():
		var keyset: Dictionary = {}
		var v: Variant = messages_by_locale[loc]
		if typeof(v) == TYPE_DICTIONARY:
			for k: Variant in (v as Dictionary).keys():
				keyset[String(k)] = true
		elif typeof(v) == TYPE_ARRAY or typeof(v) == TYPE_PACKED_STRING_ARRAY:
			for k2: Variant in v:
				keyset[String(k2)] = true
		idx._keys[String(loc)] = keyset
	idx._presets = p_presets
	idx._categories = p_categories.duplicate()
	return idx


## Core 카탈로그가 있는 로케일(이름순)
func locales() -> PackedStringArray:
	var out := PackedStringArray()
	for loc: Variant in _keys.keys():
		out.append(String(loc))
	out.sort()
	return out


func has_locale(locale: String) -> bool:
	return _keys.has(locale)


## 그 로케일 Core 카탈로그에 키가 있는가(로케일 카탈로그가 없으면 false)
func has_key(locale: String, key: String) -> bool:
	return _keys.has(locale) and (_keys[locale] as Dictionary).has(key)


func key_count(locale: String) -> int:
	return (_keys[locale] as Dictionary).size() if _keys.has(locale) else 0


## 표현 값 목록(없으면 null — 대조 생략)
func presets() -> PresentationPresets:
	return _presets


## 학습 분류 이름 목록(categories.json 순서). 비면 "모름"
func learning_categories() -> PackedStringArray:
	return _categories.duplicate()


## 학습 분류 대조: 목록을 모르면 true(대조 생략), 알면 포함 여부
func is_learning_category(name: String) -> bool:
	return _categories.is_empty() or _categories.has(name)
