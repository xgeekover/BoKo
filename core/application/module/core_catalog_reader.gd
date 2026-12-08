class_name CoreCatalogReader
extends RefCounted
## CoreCatalogIndex 만들기(MODULE_SYSTEM §5.2 v0.7.5 — P4-M). 부팅 조립 루트와 모듈 검증 CLI가 **같은 함수**로 만든다(P-1 패리티).
## 읽는 것: Core 번역 카탈로그(CoreDataPort.list_catalog_locales·list_catalog_files·read_catalog → JsonCatalogLoader.parse — 키만 모은다.
## 카탈로그 규칙(LC-1·LC-2) 판정은 LocalizationManager 몫이라 여기서는 읽힌 키만 쓴다) · 학습 분류 `learning/categories.json`
## (`{"categories": [...]}` — P4-S N-S17 꼴) · 표현 값 목록은 호출자가 이미 읽은 PresentationPresets를 받는다.
## 실패 = 그 칸을 비운다(색인은 늘 돌려준다 — 빈 칸 = 대조 생략, CoreCatalogIndex 머리). 무엇이 빠졌는지 problems에 적는다.

const CATEGORIES_FILE: String = "learning/categories.json"


## → {"index": CoreCatalogIndex, "problems": PackedStringArray}
static func read(core_data: CoreDataPort, presets: PresentationPresets) -> Dictionary:
	var problems := PackedStringArray()
	var per_locale: Dictionary = {}
	if core_data != null:
		var locales: PackedStringArray = core_data.list_catalog_locales()
		locales.sort()
		for loc: String in locales:
			if not Ids.is_locale(loc):
				continue
			var keys: Dictionary = {}
			for path: String in core_data.list_catalog_files(loc):
				var rr: TextReadResult = core_data.read_catalog(path)
				if rr == null or rr.status != &"ok":
					problems.append("catalog unreadable: %s" % path)
					continue
				var parsed: Result = JsonCatalogLoader.parse(rr.text, path, loc, LocKey.CORE_NAMESPACE, false)
				if not parsed.ok:
					problems.append("catalog invalid: %s" % path)
					continue
				var msgs: Dictionary = (parsed.value as Dictionary)["messages"]
				for k: Variant in msgs.keys():
					keys[String(k)] = true
			per_locale[loc] = keys
	else:
		problems.append("no core data port")
	var categories := PackedStringArray()
	if core_data != null:
		var cr: TextReadResult = core_data.read_core_data(CATEGORIES_FILE)
		if cr != null and cr.status == &"ok":
			var j := JSON.new()
			if j.parse(cr.text) == OK and typeof(j.data) == TYPE_DICTIONARY \
					and typeof((j.data as Dictionary).get("categories", null)) == TYPE_ARRAY:
				for c: Variant in (j.data as Dictionary)["categories"]:
					if typeof(c) == TYPE_STRING:
						categories.append(String(c))
			else:
				problems.append("categories invalid: %s" % CATEGORIES_FILE)
		else:
			problems.append("categories unreadable: %s" % CATEGORIES_FILE)
	if presets == null:
		problems.append("no presentation presets")
	return {"index": CoreCatalogIndex.make(per_locale, presets, categories), "problems": problems}
