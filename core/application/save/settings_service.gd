class_name SettingsService
extends RefCounted
## settings.json(`boko.settings`, DATA_MODEL §12.4)의 읽기·검증·저장·적용(ARCHITECTURE §5.14.8).
## 진행 저장(SaveManager)과 파일·실패가 분리돼 있다(M-8) — 이 서비스는 &"settings" 문서만 만진다(slot_1 읽기·쓰기 0).
## 불러오기: PRIMARY → (PRIMARY가 **없을 때만** TEMP — 5단계 중단 흔적, §5.4 표) → 없음·손상 = 기본값.
##   손상(파싱 실패·형식 아님)이면 settings.corrupt-<그 파일 수정 시각>.json으로 보관하고 기본값(SD-T13·IT-SL-06) — BACKUP으로
##   내려가지 않는다(설정은 기본값이 안전, 정본 "없음·손상 = 기본값"). 필드 하나가 틀리면 그 필드만 기본값(+ WARN).
##   더 새 버전(M-5·M-8) = 읽기 전용 — 메모리에서만 바꾸고 파일은 쓰지 않는다.
##   **열 수 없음(io_error) ≠ 손상**(수정 라운드 C-2 — 검토 A-06): 읽으려던 설정 파일(PRIMARY, PRIMARY가 없으면 TEMP)이 있는데 열리지
##   않으면 기본값을 메모리에서만 쓰고 이번 실행엔 설정 파일을 쓰지 않는다(보관·되살리기 쓰기·set_value 저장 0) + WARN 1회
##   (settings_unavailable — Result 경고에도 같은 code). 다음 실행에 다시 열리면 원래 값 그대로.
## 쓰기 = write_text_atomic(&"settings", text, FP_UNCHECKED) — 설정은 단일 인스턴스 잠금(LK)만 쓴다(SM-7).
## load_or_default() 전(잠금 held — LK-5 포함)에는 쓰지 않는다(SM-10과 같은 규칙): set_value·set_locale = failure(&"not_loaded").
## 이 서비스에는 시계가 없다(§5.14.8 생성자) → 보관 이름·마이그레이션 시각 = 읽은 파일의 수정 시각(StorageReadResult.modified_unix).
## 언어: set_locale은 LocalizationManager.set_locale()이 성공한 뒤에만 저장한다(LocalizationManager = P1-C 구현).
signal changed(section: StringName)            # EventManager.settings_changed로도 중계
const DOC: StringName = &"settings"
const LOG_CATEGORY: StringName = &"save"
const LOCALE_SECTION: StringName = &"locale"
## (0.6.0 — ADR-0031) 놀이 친구마다 자기 설정(언어 · 소리 · 보기 편하게 · 놀이). 컴퓨터 하나에 하나인 절(화면 · 보호자)은 누가 놀든 루트 settings.json의 것.
const DEVICE_SECTIONS: Array[String] = ["display", "parental"]
## 새 친구가 물려받는 절 — 부모가 맞춰 둔 소리 크기(언어도). 그 밖은 기본값
const INHERITED_SECTIONS: Array[String] = ["audio"]

var _storage: SaveStoragePort
var _localization: LocalizationManager
var _platform: PlatformPort
var _events: EventManager
var _logger: BokoLog
var _migrator: SettingsMigrator
var _data: SettingsData = null
var _loaded: bool = false
var _read_only: bool = false
var _doc: StringName = DOC                     # 지금 _data의 파일(첫 친구 = settings, 다른 친구 = profile_settings)
var _device: SettingsData = null              # 다른 친구가 노는 동안의 루트 설정(첫 친구면 null — _data가 곧 루트)
var _device_read_only: bool = false           # 그동안 루트 설정의 상태(돌아오면 되돌린다)
var _device_unavailable: bool = false
var _unavailable: bool = false   # C-2 — 설정 파일을 열 수 없어 이번 실행엔 쓰지 않는다(is_read_only()와 따로 — M-5 안내와 섞지 않게)


## migrator: 생략하면 제품 사슬. 테스트 전용 단계를 넣을 때만 준다(§5.14.8 시그니처 + 선택 인수).
func _init(storage: SaveStoragePort, localization: LocalizationManager, platform: PlatformPort,
		events: EventManager, logger: BokoLog, migrator: SettingsMigrator = null) -> void:
	_storage = storage
	_localization = localization
	_platform = platform
	_events = events
	_logger = logger
	_migrator = migrator if migrator != null else SettingsMigrator.standard()


## ok → value = SettingsData. 없음·손상 = 기본값(+ 손상본 보관), 진행 저장 영향 0. 언제나 ok(경고는 Result.warnings).
func load_or_default() -> Result:
	if _loaded:
		return Result.success(_data)
	var preferred: String = _preferred_locale()
	var source: SaveStoragePort.Copy = SaveStoragePort.Copy.PRIMARY
	var rr: StorageReadResult = _storage.read_text(DOC, SaveStoragePort.Copy.PRIMARY)
	if rr.status == &"not_found":
		var tmp: StorageReadResult = _storage.read_text(DOC, SaveStoragePort.Copy.TEMP)
		if tmp.status == &"ok" or tmp.status == &"io_error":
			rr = tmp
			source = SaveStoragePort.Copy.TEMP
	var warnings: Array[BokoError] = []
	var heal: bool = false
	if rr.status == &"io_error":
		# C-2: 손상이 아니다 — 보관(복사도 같은 이유로 실패)·기본값 다시 쓰기를 하지 않는다. 이번 실행은 메모리에서만.
		_unavailable = true
		_data = SettingsData.create_default(preferred)
		var label: String = "temp" if source == SaveStoragePort.Copy.TEMP else "primary"
		warnings.append(BokoError.make(&"settings_unavailable", "settings file could not be opened", "", {"copy": label}))
		_warn("settings file could not be opened — defaults in memory, this run will not write settings",
				{"code": "settings_unavailable", "copy": label})
	elif rr.status == &"not_found":
		_data = SettingsData.create_default(preferred)
		_info("settings not found — defaults", {"locale": _data.locale})
	else:
		var parsed: Result = _parse(rr, preferred)
		if not parsed.ok:
			warnings.append(parsed.error)
			_warn("settings unreadable — defaults (progress save untouched)", {"code": String(parsed.error.code)})
			var suffix: String = "corrupt-%d" % rr.modified_unix
			var perr: Error = _storage.preserve_copy(DOC, source, suffix)
			if perr != OK:
				_warn("could not preserve the unreadable settings file", {"code": "settings_preserve_failed", "error": perr})
			_data = SettingsData.create_default(preferred)
			heal = true
		else:
			var info: Dictionary = parsed.value
			_data = info["data"]
			for w: BokoError in parsed.warnings:
				warnings.append(w)
				_warn("settings value reset", {"code": String(w.code), "field": String(w.args.get("field", ""))})
			if bool(info["newer"]):
				_read_only = true
				_warn("settings written by a newer version — read-only", {"code": "settings_newer"})
			elif int(info["from_version"]) > 0:
				var pm: Error = _storage.preserve_copy(DOC, source, "v%d.premigrate.bak" % int(info["from_version"]))
				if pm != OK:
					_warn("could not preserve settings before migration", {"code": "settings_preserve_failed", "error": pm})
				heal = true
			elif source == SaveStoragePort.Copy.TEMP:
				heal = true
	_loaded = true
	if heal and not _read_only and not _unavailable:
		_persist()
	var res := Result.success(_data)
	for w: BokoError in warnings:
		res.add_warning(w)
	return res


## (0.6.0 — ADR-0031) 놀이 친구를 바꾼다(SaveStoragePort.set_profile을 부른 뒤). 그 친구의 설정을 읽고, 화면 · 보호자 절은 컴퓨터의 값으로 덮는다.
## 설정 파일이 없는 친구 = 언어와 소리만 물려받은 기본값(파일은 처음 바꿀 때 생긴다). fresh = 새 친구가 p1의 빈자리를 씀: 루트에 남은 앞 아이의 개인 절을 지운다.
## 값이 바뀐 절마다 changed. 돌려주는 값 = 지금 설정
func use_profile(profile: StringName, fresh: bool = false) -> SettingsData:
	if not _loaded:
		load_or_default()
	var before: SettingsData = _data.duplicate_data()
	var root: SettingsData = _data if _device == null else _device
	if _device == null:
		_device_read_only = _read_only
		_device_unavailable = _unavailable
	if profile == SaveFileNames.FIRST_PROFILE:
		_device = null
		_doc = DOC
		_data = root
		_read_only = _device_read_only
		_unavailable = _device_unavailable
		if fresh:
			_start_fresh(_data, before)
			_persist()
	else:
		_device = root
		_doc = SaveFileNames.PROFILE_SETTINGS_DOC
		_read_only = false
		_unavailable = false
		_data = null
		var rr: StorageReadResult = null
		for copy: SaveStoragePort.Copy in [SaveStoragePort.Copy.PRIMARY, SaveStoragePort.Copy.TEMP, SaveStoragePort.Copy.BACKUP]:
			if not fresh:                                        # 새 친구: 만들다 그만둔 아이가 남긴 설정을 읽지 않는다
				rr = _storage.read_text(_doc, copy)
			if rr != null and rr.status != &"not_found":
				break
		if rr != null and rr.status != &"not_found":
			var parsed: Result = _parse(rr, before.locale)
			if parsed.ok:
				_data = (parsed.value as Dictionary)["data"]
				_read_only = bool((parsed.value as Dictionary)["newer"])
			else:
				_warn("profile settings unreadable — defaults (progress save untouched)", {"code": String(parsed.error.code)})
				if rr.status == &"io_error":
					_unavailable = true
				else:
					_storage.preserve_copy(_doc, SaveStoragePort.Copy.PRIMARY, "corrupt-%d" % rr.modified_unix)
		if _data == null:
			_data = SettingsData.create_default(before.locale)
			_start_fresh(_data, before)
		_copy_sections(root, _data, DEVICE_SECTIONS)
	apply_all()
	if before.locale != _data.locale:
		_emit_changed(LOCALE_SECTION)
	for section: String in SettingsData.SCHEMA.keys():
		if before.get_section(section) != _data.get_section(section):
			_emit_changed(StringName(section))
	return _data


## 첫 실행 화면이 끝날 때: 이 친구의 설정 파일이 없으면 지금 값으로 만든다 — 없는 채로 두면 바꿀 때마다 바로 앞에 논 아이의 언어와 소리를 물려받는다
func keep() -> void:
	if _loaded and not _read_only and not _unavailable and not _storage.exists(_doc):
		_persist()


## 새 친구의 처음 값: 개인 절 = 기본값, 소리와 언어 = 지금 듣던 것 그대로
func _start_fresh(target: SettingsData, from: SettingsData) -> void:
	var defaults := SettingsData.create_default(from.locale)
	target.locale = from.locale
	for section: String in SettingsData.SCHEMA.keys():
		if not DEVICE_SECTIONS.has(section):
			_copy_sections(from if INHERITED_SECTIONS.has(section) else defaults, target, [section])


static func _copy_sections(from: SettingsData, to: SettingsData, sections: Array) -> void:
	for section: String in sections:
		var values: Dictionary = from.get_section(section)
		for key: String in values.keys():
			to.copy_value(section, key, values[key])


## 불러오기 전에는 기본값(OS 로케일) — 파일 I/O 없음.
func get_settings() -> SettingsData:
	if _data == null:
		return SettingsData.create_default(_preferred_locale())
	return _data


func is_loaded() -> bool:
	return _loaded


func is_read_only() -> bool:
	return _read_only


## DATA_MODEL §12.4 검증(범위 밖 = failure(&"setting_out_of_range"), 모르는 키 = &"setting_unknown") → 즉시 원자적 저장 → changed(section).
## 같은 값이면 쓰지 않고 신호도 없다. 쓰기가 실패해도 값은 메모리에 적용되고 ok + 경고(settings_write_failed).
func set_value(section: StringName, key: StringName, value: Variant) -> Result:
	if not _loaded:
		_warn("set_value before load_or_default — ignored", {"code": "not_loaded"})
		return Result.failure_code(&"not_loaded", "settings are not loaded yet")
	var checked: Result = SettingsData.validate_value(String(section), String(key), value)
	if not checked.ok:
		return checked
	var current: Variant = _data.get_value(String(section), String(key))
	if typeof(current) == typeof(checked.value) and current == checked.value and not _data.ends_auto(String(section), String(key)):
		return Result.success(checked.value)
	_data.set_value_checked(String(section), String(key), checked.value)
	var res := Result.success(checked.value)
	var err: Error = OK
	if _device != null and DEVICE_SECTIONS.has(String(section)):          # 컴퓨터의 것은 루트에 — 다음에 누가 놀아도 같다
		_copy_sections(_data, _device, [String(section)])
		err = OK if _device_read_only or _device_unavailable else _write(DOC, _device)
	else:
		err = _persist()
	if err != OK:
		res.add_warning(BokoError.make(&"settings_write_failed", "settings write failed (error %d)" % err, "", {"error": err}))
	_emit_changed(section)
	return res


## localization.set_locale() 성공 뒤 저장(WF-01 언어 카드). 실패면 저장하지 않고 그 실패를 그대로 돌려준다.
func set_locale(locale: String) -> Result:
	if not _loaded:
		_warn("set_locale before load_or_default — ignored", {"code": "not_loaded"})
		return Result.failure_code(&"not_loaded", "settings are not loaded yet")
	if _localization == null:
		return Result.failure_code(&"localization_unavailable", "no LocalizationManager")
	var r: Result = _localization.set_locale(locale)
	if not r.ok:
		return r
	if _data.locale == locale:
		return Result.success(locale)
	_data.locale = locale
	var res := Result.success(locale)
	var err: Error = _persist()
	if err != OK:
		res.add_warning(BokoError.make(&"settings_write_failed", "settings write failed (error %d)" % err, "", {"error": err}))
	_emit_changed(LOCALE_SECTION)
	return res


## 부팅 1회: 로케일(resolve_initial_locale → set_locale) + platform.apply_display(). 소리·UI 배율은 AudioManager·UIManager가 changed로.
func apply_all() -> void:
	var s: SettingsData = get_settings()
	if _localization != null:
		var initial: String = _localization.resolve_initial_locale(s.locale)
		if initial == "":
			initial = s.locale
		var r: Result = _localization.set_locale(initial)
		if not r.ok:
			_warn("apply_all: locale not applied", {"code": String(r.error.code), "locale": initial})
	if _platform != null:
		_platform.apply_display(StringName(String(s.get_value("display", "window_mode"))),
				bool(s.get_value("display", "vsync")), int(s.get_value("display", "max_fps")))


# ---------------------------------------------------------------- 내부

## ok → value = {"data": SettingsData, "newer": bool, "from_version": int}. 실패 = 손상(settings_corrupt·settings_invalid…).
func _parse(rr: StorageReadResult, preferred: String) -> Result:
	if rr.status == &"too_large":
		return Result.failure_code(&"settings_too_large", "settings file too large")
	if rr.status != &"ok":
		return Result.failure_code(&"settings_io_error", "settings file could not be read")
	var j := JSON.new()
	if j.parse(rr.text) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return Result.failure_code(&"settings_corrupt", "settings file is not a JSON object")
	var raw: Dictionary = j.data
	if String(raw.get("format", "")) != SettingsData.FORMAT:
		return Result.failure_code(&"settings_invalid", "format is not %s" % SettingsData.FORMAT)
	var version: int = SchemaMigrator.version_of(raw)
	var newer: bool = version > _migrator.current_version
	var from_version: int = 0
	if not newer and version < _migrator.current_version:
		var m: Result = _migrator.migrate(raw, rr.modified_unix)
		if not m.ok:
			return Result.failure(m.error)
		raw = m.value
		from_version = version
	var parsed: Result = SettingsData.from_dict(raw, preferred)
	if not parsed.ok:
		return parsed
	var out := Result.success({"data": parsed.value, "newer": newer, "from_version": from_version})
	for w: BokoError in parsed.warnings:
		out.add_warning(w)
	return out


func _persist() -> Error:
	if _read_only or _unavailable:
		return OK
	return _write(_doc, _data)


func _write(doc: StringName, data: SettingsData) -> Error:
	var err: Error = _storage.write_text_atomic(doc, JSON.stringify(data.to_dict(), "  "), SaveStoragePort.FP_UNCHECKED)
	if err != OK:
		_warn("settings write failed", {"code": "settings_write_failed", "error": err})
	return err


func _emit_changed(section: StringName) -> void:
	changed.emit(section)
	if _events != null:
		_events.settings_changed.emit(section)


func _preferred_locale() -> String:
	if _platform == null:
		return "en"
	return SettingsData.normalize_locale(_platform.get_preferred_locale())


func _info(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.info(LOG_CATEGORY, message, data)


func _warn(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.warn(LOG_CATEGORY, message, data)
