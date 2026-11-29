class_name JsonCatalogLoader
extends RefCounted
## 번역 카탈로그 문서(`boko.locale`, DATA_MODEL §3.3)의 텍스트 → 검증된 messages.
## Godot `JSON`은 끝 쉼표·중복 키·앞자리 0 숫자를 오류 없이 받고 중복 키는 뒤 값으로 조용히 덮는다(BRIEF §8 B2·F-4·F-5)
## → 파싱과 별도로 어휘 검사를 한다(DATA_MODEL §1.2 R-2·R-6, MODULE_SYSTEM §3.5와 같은 코드 이름).
## 파일을 읽지 않는다 — 텍스트는 CoreDataPort(Core)·ModuleSourcePort(모듈)가 준다. 그래서 application에 둔다
## (ARCHITECTURE §10.1 표는 infrastructure/localization이지만 LocalizationManager가 불러야 한다 — PHASE1_NOTES_C N-C01).
##
## parse() 결과: ok → value = {"locale": String, "namespace": String, "messages": Dictionary(String → String)},
##   warnings = 비치명 문제(LOC_URL_IN_TEXT·F_UNKNOWN_FIELD).
## 실패 → error = catalog_invalid(첫 문제를 cause로), value = Array[BokoError] 문제 전부(code = 문제 코드, args = file·key·line).

const FORMAT: String = "boko.locale"
const MAX_DEPTH: int = 64
const MAX_FILE_CHARS: int = 1048576   # 로케일 파일 1 MiB(§1.5) — 글자 수로 근사(바이트 검사는 읽는 쪽)
const KNOWN_FIELDS: Array[String] = ["format", "schema_version", "locale", "namespace", "messages"]

## 문제 코드(MODULE_SYSTEM §3.4 이름 그대로 + Core 전용 LOC_ASSET_KEY·LOC_DUPLICATE_KEY — N-C02)
const JSON_BOM: StringName = &"JSON_BOM"
const JSON_PARSE_ERROR: StringName = &"JSON_PARSE_ERROR"
const JSON_DUPLICATE_KEY: StringName = &"JSON_DUPLICATE_KEY"
const JSON_TRAILING_COMMA: StringName = &"JSON_TRAILING_COMMA"
const JSON_NONSTANDARD_NUMBER: StringName = &"JSON_NONSTANDARD_NUMBER"
const JSON_DEPTH_EXCEEDED: StringName = &"JSON_DEPTH_EXCEEDED"
const JSON_NOT_OBJECT: StringName = &"JSON_NOT_OBJECT"
const SIZE_FILE_TOO_LARGE: StringName = &"SIZE_FILE_TOO_LARGE"
const F_BAD_FORMAT: StringName = &"F_BAD_FORMAT"
const F_MISSING_FIELD: StringName = &"F_MISSING_FIELD"
const F_WRONG_TYPE: StringName = &"F_WRONG_TYPE"
const F_NOT_INTEGER: StringName = &"F_NOT_INTEGER"
const F_UNKNOWN_FIELD: StringName = &"F_UNKNOWN_FIELD"
const VERSION_SCHEMA_UNSUPPORTED: StringName = &"VERSION_SCHEMA_UNSUPPORTED"
const LOC_LOCALE_FILE_MISMATCH: StringName = &"LOC_LOCALE_FILE_MISMATCH"
const LOC_NAMESPACE_MISMATCH: StringName = &"LOC_NAMESPACE_MISMATCH"
const LOC_BAD_KEY: StringName = &"LOC_BAD_KEY"
const LOC_FOREIGN_KEY: StringName = &"LOC_FOREIGN_KEY"
const LOC_ASSET_KEY: StringName = &"LOC_ASSET_KEY"
const LOC_EMPTY_MESSAGE: StringName = &"LOC_EMPTY_MESSAGE"
const LOC_MESSAGE_TOO_LONG: StringName = &"LOC_MESSAGE_TOO_LONG"
const LOC_BAD_PLACEHOLDER: StringName = &"LOC_BAD_PLACEHOLDER"
const LOC_URL_IN_TEXT: StringName = &"LOC_URL_IN_TEXT"


static func issue(code: StringName, message: String, file: String, key: String = "", line: int = 0) -> BokoError:
	var args: Dictionary = {"file": file}
	if not key.is_empty():
		args["key"] = key
	if line > 0:
		args["line"] = line
	return BokoError.make(code, message, "", args)


## 텍스트 하나를 검사·변환한다. expected_locale = 경로가 말하는 로케일, expected_namespace = "core" 또는 module_id.
## strict_lexical = false는 릴리스 builtin 부팅 생략용(D-034) — Core 부팅은 언제나 true로 부른다.
static func parse(text: String, file: String, expected_locale: String, expected_namespace: String,
		strict_lexical: bool = true) -> Result:
	var issues: Array[BokoError] = []
	var warnings: Array[BokoError] = []
	if text.length() > MAX_FILE_CHARS:
		issues.append(issue(SIZE_FILE_TOO_LARGE, "catalog has %d chars (limit %d)" % [text.length(), MAX_FILE_CHARS], file))
		return _fail(issues, file)
	if text.begins_with(String.chr(0xFEFF)):
		issues.append(issue(JSON_BOM, "UTF-8 BOM is not allowed", file, "", 1))
		return _fail(issues, file)
	var json := JSON.new()
	var err: Error = json.parse(text)
	if err != OK:
		issues.append(issue(JSON_PARSE_ERROR, "JSON parse error: %s" % json.get_error_message(), file, "", json.get_error_line() + 1))
		return _fail(issues, file)
	if strict_lexical:
		issues.append_array(lexical_issues(text, file))
	var data: Variant = json.data
	if typeof(data) != TYPE_DICTIONARY:
		issues.append(issue(JSON_NOT_OBJECT, "top level must be an object", file))
		return _fail(issues, file)
	var doc: Dictionary = data
	for field: Variant in doc.keys():
		var f: String = String(field)
		if not KNOWN_FIELDS.has(f) and not f.begins_with("x_") and f != "note":
			warnings.append(issue(F_UNKNOWN_FIELD, "unknown field \"%s\" ignored" % f, file, f))
	# format · schema_version
	if not doc.has("format"):
		issues.append(issue(F_MISSING_FIELD, "required field missing: format", file, "format"))
	elif typeof(doc["format"]) != TYPE_STRING or String(doc["format"]) != FORMAT:
		issues.append(issue(F_BAD_FORMAT, "format must be \"%s\", got \"%s\"" % [FORMAT, str(doc["format"])], file, "format"))
	if not doc.has("schema_version"):
		issues.append(issue(F_MISSING_FIELD, "required field missing: schema_version", file, "schema_version"))
	elif not Ids.is_json_int(doc["schema_version"]):
		issues.append(issue(F_NOT_INTEGER, "schema_version must be an integer", file, "schema_version"))
	elif not CoreInfo.supports_schema(FORMAT, Ids.to_json_int(doc["schema_version"])):
		issues.append(issue(VERSION_SCHEMA_UNSUPPORTED, "%s schema_version %s not supported" % [FORMAT, str(doc["schema_version"])],
				file, "schema_version"))
	# locale · namespace
	var locale: String = ""
	if not doc.has("locale"):
		issues.append(issue(F_MISSING_FIELD, "required field missing: locale", file, "locale"))
	elif typeof(doc["locale"]) != TYPE_STRING or not Ids.is_locale(String(doc["locale"])):
		issues.append(issue(F_WRONG_TYPE, "locale must be a locale string", file, "locale"))
	else:
		locale = String(doc["locale"])
		if not expected_locale.is_empty() and locale != expected_locale:
			issues.append(issue(LOC_LOCALE_FILE_MISMATCH, "locale \"%s\" does not match file location \"%s\"" % [locale, expected_locale],
					file, "locale"))
	var ns: String = ""
	if not doc.has("namespace"):
		issues.append(issue(F_MISSING_FIELD, "required field missing: namespace", file, "namespace"))
	elif typeof(doc["namespace"]) != TYPE_STRING:
		issues.append(issue(F_WRONG_TYPE, "namespace must be a string", file, "namespace"))
	else:
		ns = String(doc["namespace"])
		if ns != expected_namespace:
			issues.append(issue(LOC_NAMESPACE_MISMATCH, "namespace must be \"%s\"" % expected_namespace, file, "namespace"))
	# messages
	var messages: Dictionary = {}
	if not doc.has("messages"):
		issues.append(issue(F_MISSING_FIELD, "required field missing: messages", file, "messages"))
	elif typeof(doc["messages"]) != TYPE_DICTIONARY:
		issues.append(issue(F_WRONG_TYPE, "messages must be an object", file, "messages"))
	else:
		var raw: Dictionary = doc["messages"]
		var entry: Dictionary = check_messages(raw, expected_namespace, file)
		var entry_issues: Array[BokoError] = entry["issues"]
		var entry_warnings: Array[BokoError] = entry["warnings"]
		issues.append_array(entry_issues)
		warnings.append_array(entry_warnings)
		for k: Variant in raw.keys():
			if typeof(raw[k]) == TYPE_STRING:
				messages[String(k)] = String(raw[k])
	if not issues.is_empty():
		return _fail(issues, file)
	var r := Result.success({"locale": locale, "namespace": ns, "messages": messages})
	for w: BokoError in warnings:
		r.add_warning(w)
	return r


## 이미 Dictionary가 된 messages의 키·값 규칙(LC-1의 항목 부분) — register_catalog()와 모듈 경로가 같이 쓴다.
## → {"issues": Array[BokoError], "warnings": Array[BokoError]}
static func check_messages(messages: Dictionary, expected_namespace: String, file: String) -> Dictionary:
	var issues: Array[BokoError] = []
	var warnings: Array[BokoError] = []
	var keys: Array = messages.keys()
	keys.sort()
	for k: Variant in keys:
		var key: String = String(k)
		var value: Variant = messages[k]
		for code: String in LocKey.check_entry(key, value, expected_namespace):
			match code:
				"key_invalid":
					issues.append(issue(LOC_BAD_KEY, "\"%s\" is not a valid localization key" % key, file, key))
				"namespace_mismatch":
					issues.append(issue(LOC_FOREIGN_KEY, "key \"%s\" is outside namespace \"%s\"" % [key, expected_namespace], file, key))
				"asset_key":
					issues.append(issue(LOC_ASSET_KEY, "key \"%s\" uses a reserved asset-key prefix" % key, file, key))
				"value_not_string":
					issues.append(issue(F_WRONG_TYPE, "message for \"%s\" must be a string" % key, file, key))
				"value_empty":
					issues.append(issue(LOC_EMPTY_MESSAGE, "message for \"%s\" is empty" % key, file, key))
				"value_too_long":
					issues.append(issue(LOC_MESSAGE_TOO_LONG, "message for \"%s\" has %d chars (limit %d)" % [key, String(value).length(),
							LocKey.MAX_VALUE_LENGTH], file, key))
				"numeric_placeholder":
					issues.append(issue(LOC_BAD_PLACEHOLDER, "invalid numeric placeholder in \"%s\"" % key, file, key))
		if typeof(value) == TYPE_STRING and LocKey.has_url(String(value)):
			warnings.append(issue(LOC_URL_IN_TEXT, "message \"%s\" contains a URL" % key, file, key))
	return {"issues": issues, "warnings": warnings}


## 어휘 검사: 문법이 맞는 JSON 텍스트에서 Godot가 놓치는 것(중복 키·끝 쉼표·앞자리 0 숫자·깊이 초과)만 찾는다.
## 중복 키는 객체마다 따로 보고, 이스케이프가 있는 키는 풀어서 비교한다("a"와 "a"도 중복).
static func lexical_issues(text: String, file: String) -> Array[BokoError]:
	var out: Array[BokoError] = []
	var frames: Array[Dictionary] = []   # {"obj": bool, "keys": Dictionary(키 → 줄), "want_key": bool, "after_comma": bool}
	var line: int = 1
	var i: int = 0
	var n: int = text.length()
	while i < n:
		var c: int = text.unicode_at(i)
		if c == 10:
			line += 1
			i += 1
			continue
		if c == 32 or c == 9 or c == 13:
			i += 1
			continue
		if c == 34:   # 문자열
			var start_line: int = line
			var j: int = i + 1
			var has_escape: bool = false
			while j < n:
				var d: int = text.unicode_at(j)
				if d == 92:
					has_escape = true
					j += 2
					continue
				if d == 34:
					break
				if d == 10:
					line += 1
				j += 1
			var raw: String = text.substr(i + 1, j - i - 1)
			if not frames.is_empty():
				var top: Dictionary = frames[frames.size() - 1]
				top["after_comma"] = false
				if bool(top["obj"]) and bool(top["want_key"]):
					var key: String = _unescape(raw) if has_escape else raw
					var seen: Dictionary = top["keys"]
					if seen.has(key):
						out.append(issue(JSON_DUPLICATE_KEY, "duplicate key \"%s\" (first at line %d)" % [key, int(seen[key])], file, key,
								start_line))
					else:
						seen[key] = start_line
					top["want_key"] = false
			i = j + 1
			continue
		if c == 123 or c == 91:   # { [
			if frames.size() >= MAX_DEPTH:
				out.append(issue(JSON_DEPTH_EXCEEDED, "nesting deeper than %d" % MAX_DEPTH, file, "", line))
				return out
			if not frames.is_empty():
				frames[frames.size() - 1]["after_comma"] = false
			frames.append({"obj": c == 123, "keys": {}, "want_key": c == 123, "after_comma": false})
			i += 1
			continue
		if c == 125 or c == 93:   # } ]
			if not frames.is_empty():
				var closing: Dictionary = frames.pop_back()
				if bool(closing["after_comma"]):
					out.append(issue(JSON_TRAILING_COMMA, "trailing comma before \"%s\"" % String.chr(c), file, "", line))
			i += 1
			continue
		if c == 44:   # ,
			if not frames.is_empty():
				var cur: Dictionary = frames[frames.size() - 1]
				cur["after_comma"] = true
				if bool(cur["obj"]):
					cur["want_key"] = true
			i += 1
			continue
		if c == 45 or (c >= 48 and c <= 57):   # 숫자
			var k: int = i
			while k < n:
				var e: int = text.unicode_at(k)
				if (e >= 48 and e <= 57) or e == 45 or e == 43 or e == 46 or e == 101 or e == 69:
					k += 1
				else:
					break
			var token: String = text.substr(i, k - i)
			var digits: String = token.substr(1) if token.begins_with("-") else token
			if digits.length() >= 2 and digits.unicode_at(0) == 48 and digits.unicode_at(1) >= 48 and digits.unicode_at(1) <= 57:
				out.append(issue(JSON_NONSTANDARD_NUMBER, "number with leading zero: %s" % token, file, "", line))
			if not frames.is_empty():
				frames[frames.size() - 1]["after_comma"] = false
			i = k
			continue
		# 그 밖 토큰(: true false null) — 끝 쉼표 판정만 끈다
		if c != 58 and not frames.is_empty():
			frames[frames.size() - 1]["after_comma"] = false
		i += 1
	return out


static func _unescape(raw: String) -> String:
	var out: String = ""
	var i: int = 0
	var n: int = raw.length()
	while i < n:
		var ch: String = raw[i]
		if ch != "\\" or i + 1 >= n:
			out += ch
			i += 1
			continue
		var e: String = raw[i + 1]
		match e:
			"n":
				out += "\n"
			"t":
				out += "\t"
			"r":
				out += "\r"
			"b":
				out += String.chr(8)
			"f":
				out += String.chr(12)
			"u":
				if i + 5 < n and raw.substr(i + 2, 4).is_valid_hex_number():
					out += String.chr(raw.substr(i + 2, 4).hex_to_int())
					i += 6
					continue
				out += e
			_:
				out += e
		i += 2
	return out


static func _fail(issues: Array[BokoError], file: String) -> Result:
	var first: BokoError = issues[0]
	var e := BokoError.make(&"catalog_invalid", "%d issue(s) in %s; first: %s %s" % [issues.size(), file, String(first.code),
			first.message]).with_cause(first)
	var r := Result.failure(e)
	r.value = issues
	return r
