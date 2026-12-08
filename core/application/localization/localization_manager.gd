class_name LocalizationManager
extends RefCounted
## 카탈로그 읽기·검증·등록(TranslationPort)과 로케일 전환(ARCHITECTURE §5.14.8, ADR-0008, D-012·D-034).
## 문장을 만들지 않는다 — 키+인수(§5.7). 규칙 LC-1~LC-4:
## - LC-1 Core 카탈로그 검사: 키 정규식·네임스페이스 `core`, 같은 키가 두 파일에 있으면 오류, 자산 키 접두 오류, 빈 값·2,000자 초과 오류
##   (+ 파일마다 어휘 검사 — 중복 키·끝 쉼표, JsonCatalogLoader).
## - LC-2 ko·en 키 집합·자리표시자 집합 비교 — 다르면 오류.
## - LC-3 등록 = 메인 TranslationDomain에 (source_id, locale)마다 Translation 하나. 대체 순서 현재 → en → ko → 키.
## - LC-4 로케일 전환은 실행·저장 데이터에 영향 없음. 저장하지 않는다(SettingsService.set_locale()이 이 메서드 뒤에 저장).
## locale_changed는 이 신호(application 안 구독자 전용)와 EventManager.locale_changed(presentation용 중계) 둘로 보낸다(EV-1).
## [P1-A 시그니처 골격을 P1-C가 구현. 계약 밖 보조 메서드: register_pseudo_locale()·is_pseudo_locale_registered()·core_messages() — N-C04]

signal locale_changed(locale: String)          # EventManager.locale_changed로도 중계

const CORE_SOURCE: StringName = &"core"
const FALLBACK_LOCALES: Array[String] = ["en", "ko"]   # 현재 로케일 다음 대체 순서(DATA_MODEL §3.1)
const DEFAULT_LOCALE: String = "en"                    # OS 언어가 ko·en이 아닐 때(DATA_MODEL §12.4)
const LOC_REQUIRED_LOCALE_MISSING: StringName = &"LOC_REQUIRED_LOCALE_MISSING"
const LOC_DUPLICATE_KEY: StringName = &"LOC_DUPLICATE_KEY"
const LOC_KEY_SET_MISMATCH: StringName = &"LOC_KEY_SET_MISMATCH"
const LOC_PLACEHOLDER_MISMATCH: StringName = &"LOC_PLACEHOLDER_MISMATCH"
const LOC_READ_FAILED: StringName = &"LOC_READ_FAILED"
const LOC_NO_FILES: StringName = &"LOC_NO_FILES"
const LOC_BAD_LOCALE: StringName = &"LOC_BAD_LOCALE"

var _translation: TranslationPort
var _core_data: CoreDataPort
var _platform: PlatformPort
var _events: EventManager
var _logger: BokoLog
## source_id → {locale → messages(복사본)} — 등록에 성공한 것만
var _sources: Dictionary = {}
## Core 파일에서 읽은 로케일(의사 로케일 제외) — get_supported_locales()
var _core_file_locales: PackedStringArray = PackedStringArray()
var _pseudo_registered: bool = false
## 경고를 이미 남긴 없는 키(같은 키로 로그가 넘치지 않게)
var _warned_missing: Dictionary = {}


func _init(translation: TranslationPort, core_data: CoreDataPort, platform: PlatformPort,
		events: EventManager, logger: BokoLog) -> void:
	_translation = translation
	_core_data = core_data
	_platform = platform
	_events = events
	_logger = logger


## 부팅 1회(§6.1): localization/<locale>/*.json 전부 → 검증(LC-1·LC-2) → add_catalog(&"core", locale, messages).
## ko·en 둘 다 있어야 ok. ok → value = PackedStringArray(등록한 로케일). 실패 = Core 버그 → GameManager.report_boot_failure.
## 실패여도 LC-1을 통과한 로케일은 등록한다 — 시작 오류 화면(boot_error)이 키 대신 문장을 보이게(N-C03).
## 실패 결과: error.code = &"core_catalog_invalid"(user_message_key "core.ui.notice.boot_failed"), value = Array[BokoError] 문제 전부.
func load_core_catalogs() -> Result:
	var issues: Array[BokoError] = []
	var per_locale: Dictionary = {}   # locale → messages(병합)
	var origin: Dictionary = {}       # locale → {key → file}
	var locales: PackedStringArray = _core_data.list_catalog_locales()
	locales.sort()
	for loc: String in locales:
		if not Ids.is_locale(loc):
			issues.append(JsonCatalogLoader.issue(LOC_BAD_LOCALE, "catalog folder \"%s\" is not a locale" % loc, "localization/" + loc))
			continue
		var files: PackedStringArray = _core_data.list_catalog_files(loc)
		files.sort()
		if files.is_empty():
			issues.append(JsonCatalogLoader.issue(LOC_NO_FILES, "no catalog files for locale \"%s\"" % loc, "localization/" + loc))
			continue
		var merged: Dictionary = {}
		var from_file: Dictionary = {}
		var locale_ok: bool = true
		for path: String in files:
			var read: TextReadResult = _core_data.read_catalog(path)
			if read == null or read.status != &"ok":
				issues.append(JsonCatalogLoader.issue(LOC_READ_FAILED, "cannot read catalog (%s)" % (
						"null" if read == null else String(read.status)), path))
				locale_ok = false
				continue
			var parsed: Result = JsonCatalogLoader.parse(read.text, path, loc, LocKey.CORE_NAMESPACE, true)
			for w: BokoError in parsed.warnings:
				_log_warn("core catalog warning", w)
			if not parsed.ok:
				var file_issues: Array = parsed.value
				for e: Variant in file_issues:
					issues.append(e as BokoError)
				locale_ok = false
				continue
			var msgs: Dictionary = (parsed.value as Dictionary)["messages"]
			for key: Variant in msgs.keys():
				if merged.has(key):
					issues.append(JsonCatalogLoader.issue(LOC_DUPLICATE_KEY, "key \"%s\" is defined in two files (%s)" % [
							String(key), String(from_file[key])], path, String(key)))
					locale_ok = false
				else:
					merged[key] = msgs[key]
					from_file[key] = path
		if locale_ok:
			per_locale[loc] = merged
			origin[loc] = from_file
	for req: String in Ids.REQUIRED_LOCALES:
		if not locales.has(req):
			issues.append(JsonCatalogLoader.issue(LOC_REQUIRED_LOCALE_MISSING, "Core catalog locale \"%s\" is missing" % req,
					"localization/" + req))
	# LC-2: 필수 로케일 쌍(ko·en)의 키 집합·자리표시자 집합
	if per_locale.has("ko") and per_locale.has("en"):
		issues.append_array(compare_catalogs(per_locale["ko"], per_locale["en"], "ko", "en"))
	# 등록 — LC-1을 통과한 로케일만, 출처 &"core"
	var registered: PackedStringArray = PackedStringArray()
	var reg_locales: Array = per_locale.keys()
	reg_locales.sort()
	for loc: Variant in reg_locales:
		var r: Result = register_catalog(CORE_SOURCE, String(loc), per_locale[loc])
		if r.ok:
			registered.append(String(loc))
		else:
			issues.append(r.error)
	_core_file_locales = registered.duplicate()
	if not issues.is_empty():
		for e: BokoError in issues:
			_log_error("core catalog invalid", e)
		var err := BokoError.make(&"core_catalog_invalid", "%d Core catalog issue(s); first: %s %s" % [issues.size(),
				String(issues[0].code), issues[0].message], "core.ui.notice.boot_failed").with_cause(issues[0])
		var fail := Result.failure(err)
		fail.value = issues
		return fail
	if _logger != null:
		_logger.info(&"i18n", "core catalogs registered", {"locales": registered, "keys": (per_locale["en"] as Dictionary).size()})
	return Result.success(registered)


## 두 로케일 카탈로그의 키 집합·자리표시자 집합 비교(LC-2, L10N-T01·T02). 문제 목록(비면 같음).
static func compare_catalogs(a: Dictionary, b: Dictionary, a_name: String, b_name: String) -> Array[BokoError]:
	var out: Array[BokoError] = []
	var keys: Dictionary = {}
	for k: Variant in a.keys():
		keys[k] = true
	for k: Variant in b.keys():
		keys[k] = true
	var all_keys: Array = keys.keys()
	all_keys.sort()
	for k: Variant in all_keys:
		var key: String = String(k)
		if not a.has(k):
			out.append(JsonCatalogLoader.issue(LOC_KEY_SET_MISMATCH, "key \"%s\" is in %s but not in %s" % [key, b_name, a_name],
					"localization/" + a_name, key))
			continue
		if not b.has(k):
			out.append(JsonCatalogLoader.issue(LOC_KEY_SET_MISMATCH, "key \"%s\" is in %s but not in %s" % [key, a_name, b_name],
					"localization/" + b_name, key))
			continue
		var pa: PackedStringArray = LocKey.placeholders(String(a[k]))
		var pb: PackedStringArray = LocKey.placeholders(String(b[k]))
		if pa != pb:
			out.append(JsonCatalogLoader.issue(LOC_PLACEHOLDER_MISMATCH, "placeholders differ for \"%s\": %s %s / %s %s" % [key, a_name,
					str(pa), b_name, str(pb)], "localization/" + b_name, key))
	return out


## 모듈 등록 단계(ModuleService, MODULE_SYSTEM §7.2). record.catalogs의 로케일마다 add_catalog(module_id, …).
## 모듈 하나는 모두 되거나 하나도 안 된다(한 로케일이라도 실패하면 그 모듈 출처를 지운다). ko·en 둘 다 필요.
## [P1에서는 모듈 소스 연결이 없다 — 실제 연결은 P4. 이 메서드는 테스트 대역(ModuleRecord 직접 생성)으로 검증]
func register_module_catalogs(record: ModuleRecord) -> Result:
	if record == null:
		return Result.failure_code(&"catalog_invalid", "register_module_catalogs(null)")
	var module_id: StringName = record.module_id
	if not Ids.is_module_id(String(module_id)):
		return Result.failure_code(&"catalog_invalid", "\"%s\" is not a module id" % String(module_id))
	for req: String in Ids.REQUIRED_LOCALES:
		if not record.catalogs.has(req):
			var e := JsonCatalogLoader.issue(LOC_REQUIRED_LOCALE_MISSING, "module catalog locale \"%s\" is missing" % req,
					"modules/%s/locales/%s.json" % [String(module_id), req])
			_log_error("module catalog rejected", e)
			return Result.failure(BokoError.make(&"catalog_invalid", e.message).with_cause(e))
	var locales: Array = record.catalogs.keys()
	locales.sort()
	var done: PackedStringArray = PackedStringArray()
	for loc: Variant in locales:
		var msgs: Variant = record.catalogs[loc]
		if typeof(msgs) != TYPE_DICTIONARY:
			unregister_source(module_id)
			return Result.failure_code(&"catalog_invalid", "catalog for %s/%s is not a dictionary" % [String(module_id), String(loc)])
		var r: Result = register_catalog(module_id, String(loc), msgs)
		if not r.ok:
			unregister_source(module_id)
			return r
		done.append(String(loc))
	if _pseudo_registered:
		_register_source_pseudo(module_id)          # CR-I2-2: 의사 로케일이 이미 있으면 이 모듈 문장도 xx로(L-4 "모든 값")
	return Result.success(done)


## 위 둘의 공통 경로(테스트도 쓴다). 키 규칙·네임스페이스를 다시 확인하고 하나라도 어기면 등록하지 않는다.
## source_id = &"core" → 네임스페이스 "core", 그 밖 = module_id. 같은 (source, locale)을 다시 넣으면 바꾼다.
## 실패: error.code = &"catalog_invalid", value = Array[BokoError] 문제 전부.
func register_catalog(source_id: StringName, locale: String, messages: Dictionary) -> Result:
	var ns: String = String(source_id)
	var file: String = "%s/%s" % [ns, locale]
	if not Ids.is_locale(locale):
		return Result.failure_code(&"catalog_invalid", "\"%s\" is not a locale" % locale)
	if source_id != CORE_SOURCE and not Ids.is_module_id(ns):
		return Result.failure_code(&"catalog_invalid", "\"%s\" is neither core nor a module id" % ns)
	var checked: Dictionary = JsonCatalogLoader.check_messages(messages, ns, file)
	var issues: Array[BokoError] = checked["issues"]
	if not issues.is_empty():
		for e: BokoError in issues:
			_log_error("catalog rejected", e)
		var err := BokoError.make(&"catalog_invalid", "%d issue(s) in %s; first: %s %s" % [issues.size(), file, String(issues[0].code),
				issues[0].message]).with_cause(issues[0])
		var fail := Result.failure(err)
		fail.value = issues
		return fail
	var copy: Dictionary = {}
	for k: Variant in messages.keys():
		copy[String(k)] = String(messages[k])
	_translation.add_catalog(source_id, locale, copy)
	if not _sources.has(source_id):
		_sources[source_id] = {}
	(_sources[source_id] as Dictionary)[locale] = copy
	return Result.success(copy.size())


func unregister_source(source_id: StringName) -> void:       # translation.remove_catalogs(source_id)
	_translation.remove_catalogs(source_id)
	_sources.erase(source_id)
	if source_id == CORE_SOURCE:
		_core_file_locales = PackedStringArray()
		_pseudo_registered = false


## 지원하지 않는 로케일 = failure(&"locale_unsupported"). 같은 값 = ok(신호 없음). 바뀌면 translation.set_locale → locale_changed.
## 저장하지 않는다 — 설정 저장은 SettingsService.set_locale()이 이 메서드를 부른 뒤 한다.
## 지원 = Core 카탈로그가 등록된 로케일(+ 등록했으면 의사 로케일 `xx`).
func set_locale(locale: String) -> Result:
	if not _core_registered_locales().has(locale):
		return Result.failure_code(&"locale_unsupported", "locale \"%s\" has no Core catalog" % locale)
	if _translation.get_locale() == locale:
		return Result.success(locale)
	_translation.set_locale(locale)
	if _logger != null:
		_logger.info(&"i18n", "locale changed", {"locale": locale})
	locale_changed.emit(locale)
	if _events != null:
		_events.locale_changed.emit(locale)
	return Result.success(locale)


func get_locale() -> String:
	return _translation.get_locale()


## Core 카탈로그가 있는 로케일(v1 ["ko", "en"]) — 필수 로케일 먼저, 나머지는 이름 순. 의사 로케일은 넣지 않는다.
func get_supported_locales() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for req: String in Ids.REQUIRED_LOCALES:
		if _core_file_locales.has(req):
			out.append(req)
	var rest: PackedStringArray = PackedStringArray()
	for loc: String in _core_file_locales:
		if not out.has(loc):
			rest.append(loc)
	rest.sort()
	out.append_array(rest)
	return out


## 설정 값 → 비거나 미지원이면 platform.get_preferred_locale() → "ko"·"en" 아니면 "en"(DATA_MODEL §12.4).
func resolve_initial_locale(saved_locale: String) -> String:
	var supported: PackedStringArray = get_supported_locales()
	if not saved_locale.is_empty() and supported.has(saved_locale):
		return saved_locale
	var preferred: String = _platform.get_preferred_locale() if _platform != null else ""
	if preferred == "ko" or preferred == "en":
		return preferred
	return DEFAULT_LOCALE


## application 쪽 문장(보고서 등). 화면은 tr()·auto_translate. 대체 순서 현재 → en → ko → 키 그대로(IT-LO-05)
## — 어느 로케일에도 없으면 키마다 한 번 WARN(&"i18n").
func translate(key: String, args: Dictionary = {}) -> String:
	if not _known_anywhere(key) and not _warned_missing.has(key):
		_warned_missing[key] = true
		if _logger != null:
			_logger.warn(&"i18n", "missing translation key", {"key": key, "locale": get_locale()})
	return _translation.translate(key, args)


func has_key(key: String, locale: String) -> bool:
	return _translation.has_key(key, locale)


## 검사·테스트용(L10N-T03): keys 중 locale에 없는 것(입력 순서 유지).
func missing_keys(keys: PackedStringArray, locale: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for k: String in keys:
		if not _translation.has_key(k, locale):
			out.append(k)
	return out


# --- 계약 밖 보조(N-C04) ---

## 의사 로케일 `xx`(UI_UX_SPEC §9.3 L-4 — 디버그 빌드·테스트만)를 Core en 문장으로 만들어 등록한다.
## 부르는 쪽(CompositionRoot·테스트)이 디버그 여부를 판단한다. load_core_catalogs() 뒤에만.
## (P4-FT — P4-I2 CR-I2-2) L-4 "모든 값": 이미 등록된 **모듈** 문장도 그 모듈 en으로 xx를 만든다(뒤에 등록되는 모듈은 register_module_catalogs가).
## 전에는 Core만 만들어 xx 화면의 모듈 문장(섬·NPC 이름 · 대사 · 미션 · 튜토리얼)이 en으로 대체되어 길이 대응 검사를 받지 않았다.
func register_pseudo_locale() -> Result:
	var core: Dictionary = _sources.get(CORE_SOURCE, {})
	if not core.has("en"):
		return Result.failure_code(&"catalog_invalid", "pseudo locale needs the Core en catalog first")
	var r: Result = register_catalog(CORE_SOURCE, PseudoLocale.LOCALE, PseudoLocale.build(core["en"]))
	if r.ok:
		_pseudo_registered = true
		for source_id: Variant in _sources.keys():
			if StringName(source_id) != CORE_SOURCE:
				_register_source_pseudo(StringName(source_id))
	return r


func is_pseudo_locale_registered() -> bool:
	return _pseudo_registered


## 모듈 출처 하나의 xx = 그 출처 en 문장의 PseudoLocale.build(Core xx와 같은 방법 — 키 그대로). en이 없으면 하지 않는다
func _register_source_pseudo(source_id: StringName) -> void:
	var en: Dictionary = (_sources.get(source_id, {}) as Dictionary).get("en", {}) as Dictionary
	if not en.is_empty():
		register_catalog(source_id, PseudoLocale.LOCALE, PseudoLocale.build(en))


## 등록된 Core 문장 복사본(locale → 없으면 빈 사전). 테스트·도구(글꼴 글자 범위 UX-A11 등)용.
func core_messages(locale: String) -> Dictionary:
	var core: Dictionary = _sources.get(CORE_SOURCE, {})
	return (core.get(locale, {}) as Dictionary).duplicate()


func _core_registered_locales() -> PackedStringArray:
	var core: Dictionary = _sources.get(CORE_SOURCE, {})
	var out: PackedStringArray = PackedStringArray()
	for loc: Variant in core.keys():
		out.append(String(loc))
	return out


func _known_anywhere(key: String) -> bool:
	var chain: PackedStringArray = PackedStringArray([get_locale()])
	for loc: String in FALLBACK_LOCALES:
		if not chain.has(loc):
			chain.append(loc)
	for loc: String in chain:
		if _translation.has_key(key, loc):
			return true
	return false


func _log_error(what: String, e: BokoError) -> void:
	if _logger != null:
		_logger.error(&"i18n", what, e.to_dict())


func _log_warn(what: String, e: BokoError) -> void:
	if _logger != null:
		_logger.warn(&"i18n", what, e.to_dict())
