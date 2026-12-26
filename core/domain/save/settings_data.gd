class_name SettingsData
extends RefCounted
## 설정 v1 (`boko.settings`, DATA_MODEL §12.4). SettingsService.get_settings()의 반환 타입.
## domain — JSON 텍스트 변환은 SettingsService(application). 진행 저장(SaveData)과 파일·실패가 분리돼 있다(M-8).
## 읽기는 관대하다: 형식(format)이 다르거나 객체가 아니면 실패(= 손상), 필드 하나가 틀리면 그 필드만 기본값 + 경고.
##   display.ui_scale 범위 밖은 기본값이 아니라 [1.0, 1.5]로 자른다(§12.4 — 예: v0.2 이전 0.75 → 1.0).
## 모르는 키는 최상위·절 안 모두 보존(R-5·M-8).

const FORMAT: String = "boko.settings"
const SUPPORTED_LOCALES: Array[String] = ["ko", "en"]
const LOCALE_KEY: String = "locale"
## 절 → 키 → 규칙. type: number(min·max) | int(min·max 또는 values) | bool | enum(values). default = §12.4 기본값.
const SCHEMA: Dictionary = {
	"audio": {
		"master": {"type": "number", "default": 0.8, "min": 0.0, "max": 1.0},
		"music": {"type": "number", "default": 0.6, "min": 0.0, "max": 1.0},
		"sfx": {"type": "number", "default": 0.8, "min": 0.0, "max": 1.0},
		"voice": {"type": "number", "default": 0.8, "min": 0.0, "max": 1.0},
		"mute_when_unfocused": {"type": "bool", "default": true},
	},
	"display": {
		"window_mode": {"type": "enum", "default": "windowed", "values": ["windowed", "fullscreen", "exclusive_fullscreen"]},
		"vsync": {"type": "bool", "default": true},
		"max_fps": {"type": "fps", "default": 60, "min": 30, "max": 240},
		"ui_scale_auto": {"type": "bool", "default": true},
		"ui_scale": {"type": "number", "default": 1.0, "min": 1.0, "max": 1.5, "clamp_on_read": true},
		"quality_auto": {"type": "bool", "default": true},      # (0.5.0 — D-194) 참 = 그래픽 칩을 보고 고름(QualityAdvisor), quality 값은 쓰지 않음
		"quality": {"type": "enum", "default": "low", "values": ["low", "medium", "high"]},
	},
	"accessibility": {
		"reduce_motion": {"type": "bool", "default": false},
		"text_size": {"type": "enum", "default": "normal", "values": ["normal", "large"]},
		"high_contrast": {"type": "bool", "default": false},
		"color_patterns": {"type": "bool", "default": false},
		"read_aloud": {"type": "bool", "default": false},
		"sticky_drag": {"type": "bool", "default": false},
	},
	"gameplay": {
		"execution_speed": {"type": "number", "default": 1.0, "min": 0.5, "max": 3.0},
		"show_step_numbers": {"type": "bool", "default": true},
		"auto_pause_on_focus_loss": {"type": "bool", "default": true},
		"offer_hints_after_failures": {"type": "int", "default": 2, "min": 0, "max": 5},
		"allow_camera_rotate": {"type": "bool", "default": false},
		"show_trail": {"type": "bool", "default": true},
	},
	"parental": {
		"break_reminder_min": {"type": "int", "default": 0, "values": [0, 20, 30, 45]},
		"check_updates": {"type": "bool", "default": true},     # (0.6.0 — ADR-0033) 켤 때 새 버전이 있는지 인터넷으로 확인
	},
}

var schema_version: int = CoreInfo.max_schema(FORMAT)
var locale: String = "en"
var _values: Dictionary = {}     # 절 → {키: 값}(알려진 키만)
var _unknown: Dictionary = {}    # "" = 최상위 모르는 키, 절 이름 = 그 절의 모르는 키


func _init() -> void:
	for section: String in SCHEMA.keys():
		var values: Dictionary = {}
		var rules: Dictionary = SCHEMA[section]
		for key: String in rules.keys():
			values[key] = (rules[key] as Dictionary)["default"]
		_values[section] = values


## OS 선호 로케일로 시작하는 기본값(§12.4 locale = OS가 ko면 ko, 아니면 en).
static func create_default(preferred_locale: String) -> SettingsData:
	var s := SettingsData.new()
	s.locale = normalize_locale(preferred_locale)
	return s


static func normalize_locale(preferred_locale: String) -> String:
	return "ko" if preferred_locale == "ko" else "en"


static func is_supported_locale(p_locale: String) -> bool:
	return SUPPORTED_LOCALES.has(p_locale)


## ok → value = SettingsData(+ 필드별 경고 Result.warnings, code &"setting_reset"·&"setting_clamped").
## 실패(code &"settings_invalid") = 최상위가 boko.settings 문서가 아님(format·schema_version) — 호출자는 손상으로 다룬다.
static func from_dict(d: Dictionary, preferred_locale: String = "en") -> Result:
	var head := DocFieldReader.new()
	var fmt: String = head.string_field(d, "format", "", true, "")
	if d.has("format") and typeof(d["format"]) == TYPE_STRING and fmt != FORMAT:
		head.add("format", "bad_value", "'%s' is not %s" % [fmt, FORMAT])
	var version: int = head.int_field(d, "schema_version", "", true, 0, 1, SaveData.INT_MAX)
	if not head.ok():
		return Result.failure(BokoError.make(&"settings_invalid", "not a settings document at '%s'" % head.first_field(),
				"", {"field": head.first_field(), "issues": head.issues}))
	var s := create_default(preferred_locale)
	s.schema_version = version
	var warnings: Array[BokoError] = []
	if d.has(LOCALE_KEY):
		var loc: Variant = d[LOCALE_KEY]
		if typeof(loc) == TYPE_STRING and is_supported_locale(loc):
			s.locale = loc
		else:
			warnings.append(_warn(&"setting_reset", LOCALE_KEY, "unsupported locale"))
	var top_unknown: Dictionary = {}
	for k: Variant in d.keys():
		if k == "format" or k == "schema_version" or k == LOCALE_KEY or SCHEMA.has(k):
			continue
		top_unknown[k] = DocFieldReader.normalize_ints(d[k])
	s._unknown[""] = top_unknown
	for section: String in SCHEMA.keys():
		if not d.has(section):
			continue
		var raw: Variant = d[section]
		if typeof(raw) != TYPE_DICTIONARY:
			warnings.append(_warn(&"setting_reset", section, "object expected"))
			continue
		var src: Dictionary = raw
		var rules: Dictionary = SCHEMA[section]
		var unknown: Dictionary = {}
		for key: Variant in src.keys():
			if not rules.has(key):
				unknown[key] = DocFieldReader.normalize_ints(src[key])
				continue
			var rule: Dictionary = rules[key]
			var checked := _check(rule, src[key])
			if checked.ok:
				(s._values[section] as Dictionary)[key] = checked.value
			elif bool(rule.get("clamp_on_read", false)) and (typeof(src[key]) == TYPE_FLOAT or typeof(src[key]) == TYPE_INT):
				var clamped: float = clamp(float(src[key]), float(rule["min"]), float(rule["max"]))
				(s._values[section] as Dictionary)[key] = clamped
				warnings.append(_warn(&"setting_clamped", "%s.%s" % [section, String(key)], "clamped to %s" % str(clamped)))
			else:
				warnings.append(_warn(&"setting_reset", "%s.%s" % [section, String(key)], checked.error.message))
		s._unknown[section] = unknown
	# (0.5.0 — D-194) 0.4.0까지의 설정에는 quality_auto가 없다: 아이가 고른 보통 · 높음은 지키고, 기본값이던 낮음은 자동으로
	var shown: Variant = d.get("display", null)
	if shown is Dictionary and not (shown as Dictionary).has("quality_auto") and String(s.get_value("display", "quality")) != "low":
		(s._values["display"] as Dictionary)["quality_auto"] = false
	var res := Result.success(s)
	for w: BokoError in warnings:
		res.add_warning(w)
	return res


func to_dict() -> Dictionary:
	var d: Dictionary = _unknown_at("")
	d["format"] = FORMAT
	d["schema_version"] = schema_version
	d[LOCALE_KEY] = locale
	for section: String in SCHEMA.keys():
		var out: Dictionary = _unknown_at(section)
		var values: Dictionary = _values[section]
		for key: String in values.keys():
			out[key] = values[key]
		d[section] = out
	return d


static func has_setting(section: String, key: String) -> bool:
	return SCHEMA.has(section) and (SCHEMA[section] as Dictionary).has(key)


## 값 하나 검사(SettingsService.set_value — ARCHITECTURE §5.14.8). ok → value = 정규화된 값(int 필드는 int, number는 float).
## 실패 code: &"setting_unknown"(모르는 절·키) | &"setting_out_of_range"(타입·범위·허용 값 밖).
static func validate_value(section: String, key: String, value: Variant) -> Result:
	if not has_setting(section, key):
		return Result.failure_code(&"setting_unknown", "unknown setting %s.%s" % [section, key], "",
				{"section": section, "key": key})
	var checked := _check((SCHEMA[section] as Dictionary)[key], value)
	if not checked.ok:
		checked.error.args = {"section": section, "key": key}
	return checked


func get_value(section: String, key: String) -> Variant:
	if not has_setting(section, key):
		return null
	return (_values[section] as Dictionary)[key]


## 검사를 거친 값만 넣는다(validate_value 다음). 모르는 키면 아무것도 하지 않고 false.
func set_value_checked(section: String, key: String, value: Variant) -> bool:
	var r := validate_value(section, key, value)
	if not r.ok:
		return false
	if ends_auto(section, key):
		(_values["display"] as Dictionary)["quality_auto"] = false
	(_values[section] as Dictionary)[key] = r.value
	return true


## (0.6.0 — ADR-0031) 다른 SettingsData의 값을 그대로 옮긴다(이미 검사된 값 — "자동" 화질을 끄지 않는다)
func copy_value(section: String, key: String, value: Variant) -> void:
	if has_setting(section, key):
		(_values[section] as Dictionary)[key] = value


## (0.5.0 — D-194) 이 값을 고르면 "자동"이 꺼지는가(화질을 직접 고름 — 같은 값을 골라도)
func ends_auto(section: String, key: String) -> bool:
	return section == "display" and key == "quality" and bool((_values["display"] as Dictionary)["quality_auto"])


func get_section(section: String) -> Dictionary:
	if not _values.has(section):
		return {}
	return (_values[section] as Dictionary).duplicate(true)


func duplicate_data() -> SettingsData:
	var r := from_dict(to_dict(), locale)
	return r.value if r.ok else SettingsData.new()


## 스키마 필드 경로 전부(개인정보 검사 SD-T07).
static func schema_field_paths() -> PackedStringArray:
	var out := PackedStringArray(["format", "schema_version", LOCALE_KEY])
	for section: String in SCHEMA.keys():
		for key: String in (SCHEMA[section] as Dictionary).keys():
			out.append("%s.%s" % [section, key])
	return out


# ---------------------------------------------------------------- 내부

func _unknown_at(place: String) -> Dictionary:
	var v: Variant = _unknown.get(place, {})
	if typeof(v) != TYPE_DICTIONARY:
		return {}
	return (v as Dictionary).duplicate(true)


static func _warn(code: StringName, field: String, detail: String) -> BokoError:
	return BokoError.make(code, "setting %s: %s" % [field, detail], "", {"field": field})


## 규칙 하나로 값 검사. ok → 정규화된 값. 실패 = setting_out_of_range.
static func _check(rule: Dictionary, value: Variant) -> Result:
	var t: int = typeof(value)
	match String(rule["type"]):
		"bool":
			if t == TYPE_BOOL:
				return Result.success(value)
		"number":
			if t == TYPE_FLOAT or t == TYPE_INT:
				var f: float = float(value)
				if f >= float(rule["min"]) and f <= float(rule["max"]):
					return Result.success(f)
		"int":
			if Ids.is_json_int(value):
				var i: int = Ids.to_json_int(value)
				if rule.has("values"):
					if (rule["values"] as Array).has(i):
						return Result.success(i)
				elif i >= int(rule["min"]) and i <= int(rule["max"]):
					return Result.success(i)
		"fps":   # 0(무제한) 또는 [min, max]
			if Ids.is_json_int(value):
				var fps: int = Ids.to_json_int(value)
				if fps == 0 or (fps >= int(rule["min"]) and fps <= int(rule["max"])):
					return Result.success(fps)
		"enum":
			if t == TYPE_STRING and (rule["values"] as Array).has(value):
				return Result.success(String(value))
	return Result.failure_code(&"setting_out_of_range", "value %s not allowed" % str(value))
