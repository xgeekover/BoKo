class_name UpdateDocs
extends RefCounted
## 업데이트 글 읽기(ADR-0033) — 순수 함수만. 인터넷에서 온 글은 **모두 의심하고** 읽는다: 꼴이 조금이라도 다르면 "새 버전 없음"이다.
## ① 공개 목록(GitHub `releases` 배열) → 가장 새 버전 번호(newest_version). 여기서 믿는 것은 번호뿐이다 — 주소 · 크기 · 해시는 쓰지 않는다.
## ② 업데이트 목록 `BoKo-<버전>-update.json` = {"payload": "<JSON 글>", "signature": "<base64>"}. 서명을 확인한 payload에서만 꾸러미 이름 · 크기 ·
##    sha256 · 새로워진 것을 읽는다(read_offer). 목록 안의 버전이 ①의 번호와 같고 지금 버전보다 새것이어야 한다(옛 목록을 다시 내밀어 되돌리지 못하게).

const TAG_PREFIX: String = "core-v"
const FORMAT: String = "boko.update"
const SCHEMA: int = 1
const PACKAGE_SUFFIX: Dictionary = {&"windows": "windows-x86_64.zip", &"macos": "macos-universal.dmg", &"linux": "linux-x86_64.tar.gz"}
const MAX_PACKAGE_BYTES: int = 400 * 1024 * 1024
const MAX_NOTES: int = 3
const NOTE_MAX: int = 60


static func manifest_name(version: String) -> String:
	return "BoKo-%s-update.json" % version


static func package_name(version: String, os_family: StringName) -> String:
	return "BoKo-%s-%s" % [version, PACKAGE_SUFFIX[os_family]] if PACKAGE_SUFFIX.has(os_family) else ""


## 지금보다 새 버전 가운데 가장 새것("" = 없음). 초안과 업데이트 목록이 붙지 않은 공개(0.5까지)는 건너뛴다. 시험판(prerelease)은 넣는다 — BoKo의 공개는 모두 시험판이다
static func newest_version(releases: Variant, current: SemVer) -> String:
	var best: SemVer = current
	var found: bool = false
	if typeof(releases) != TYPE_ARRAY or current == null:
		return ""
	for r: Variant in releases as Array:
		if typeof(r) != TYPE_DICTIONARY or not _is_public(r as Dictionary):
			continue
		var tag: Variant = (r as Dictionary).get("tag_name", "")
		if typeof(tag) != TYPE_STRING or not String(tag).begins_with(TAG_PREFIX):
			continue
		var v: SemVer = SemVer.parse(String(tag).trim_prefix(TAG_PREFIX))
		if v == null or v.compare(best) <= 0 or not _has_asset(r as Dictionary, manifest_name(str(v))):
			continue
		best = v
		found = true
	return str(best) if found else ""


static func _has_asset(release: Dictionary, file_name: String) -> bool:
	var assets: Variant = release.get("assets", [])
	if typeof(assets) != TYPE_ARRAY:
		return false
	for a: Variant in assets as Array:
		if typeof(a) == TYPE_DICTIONARY and _is_text((a as Dictionary).get("name", null), file_name):
			return true
	return false


## 겉봉 {payload, signature}. 꼴이 다르면 {}
static func read_envelope(text: String) -> Dictionary:
	var d: Variant = _object(text)
	if typeof(d) != TYPE_DICTIONARY:
		return {}
	var e: Dictionary = d
	if typeof(e.get("payload", null)) != TYPE_STRING or typeof(e.get("signature", null)) != TYPE_STRING:
		return {}
	return {"payload": e["payload"], "signature": e["signature"]}


## 서명을 확인한 payload → UpdateOffer. 실패 code = &"update_list_invalid"
static func read_offer(payload: String, version: String, current: SemVer, os_family: StringName) -> Result:
	var v: Variant = _object(payload)
	if typeof(v) != TYPE_DICTIONARY:
		return _bad("not an object")
	var d: Dictionary = v
	if not _is_text(d.get("format", null), FORMAT) or not _is_int(d.get("schema_version", null), SCHEMA, SCHEMA):
		return _bad("format")
	var named: SemVer = SemVer.parse(String(d["version"])) if typeof(d.get("version", null)) == TYPE_STRING else null
	if named == null or str(named) != version or current == null or named.compare(current) <= 0:
		return _bad("version")
	var o := UpdateOffer.new()
	o.version = version
	var packages: Variant = d.get("packages", null)
	if typeof(packages) != TYPE_DICTIONARY:
		return _bad("packages")
	var p: Variant = (packages as Dictionary).get(String(os_family), null)
	if typeof(p) == TYPE_DICTIONARY:
		var row: Dictionary = p
		var sha: Variant = row.get("sha256", null)
		if not _is_text(row.get("name", null), package_name(version, os_family)) or not _is_int(row.get("size", null), 1, MAX_PACKAGE_BYTES) \
				or typeof(sha) != TYPE_STRING or String(sha).length() != 64 or not String(sha).is_valid_hex_number():
			return _bad("package")
		o.file_name = row["name"]
		o.size = int(row["size"])
		o.sha256 = String(sha).to_lower()
	o.notes = _notes(d.get("notes", {}))
	return Result.success(o)


## 새로워진 것: 언어마다 MAX_NOTES줄, 한 줄 NOTE_MAX자 — 넘치면 자른다(화면이 넘치지 않게)
static func _notes(raw: Variant) -> Dictionary:
	var out: Dictionary = {}
	if typeof(raw) != TYPE_DICTIONARY:
		return out
	for locale: String in SettingsData.SUPPORTED_LOCALES:
		var lines: Array[String] = []
		var src: Variant = (raw as Dictionary).get(locale, [])
		if typeof(src) == TYPE_ARRAY:
			for line: Variant in (src as Array).slice(0, MAX_NOTES):
				if typeof(line) == TYPE_STRING and String(line).strip_edges() != "":
					lines.append(String(line).strip_edges().replace("\n", " ").left(NOTE_MAX))
		if not lines.is_empty():
			out[locale] = lines
	return out


static func _object(text: String) -> Variant:
	var j := JSON.new()
	return j.data if j.parse(text) == OK else null


## 남이 보낸 값은 종류부터 본다 — 다른 종류를 ==로 견주면 엔진 오류다(5 == "core")
static func _is_text(v: Variant, want: String) -> bool:
	return typeof(v) == TYPE_STRING and String(v) == want


## 초안이 아니다. draft 칸이 참 · 거짓이 아니면 모르는 꼴이니 건너뛴다
static func _is_public(release: Dictionary) -> bool:
	var draft: Variant = release.get("draft", false)
	return typeof(draft) == TYPE_BOOL and not bool(draft)


static func _is_int(v: Variant, low: int, high: int) -> bool:
	if typeof(v) != TYPE_INT and typeof(v) != TYPE_FLOAT:
		return false
	return float(v) == floor(float(v)) and float(v) >= float(low) and float(v) <= float(high)


static func _bad(what: String) -> Result:
	return Result.failure_code(&"update_list_invalid", "update list: " + what)
