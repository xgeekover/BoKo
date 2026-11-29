class_name InMemoryCoreData
extends CoreDataPort
## [테스트 대역 — tests/support 전용] CoreDataPort 대역(ARCHITECTURE §4.5): 경로 → 텍스트 사전. 카탈로그 누락·중복 키·읽기 실패 주입.
## 경로 꼴은 실물 CoreDataLoader와 같다: 카탈로그 = "res://localization/<locale>/<file>.json", Core 데이터 = "res://core/data/<rel>".
## list_*는 사전의 키에서 만든다(정렬). fail_read(path, status)로 읽기 결과를 바꾼다(&"io_error"·&"too_large"·&"not_found").

const LOC_ROOT: String = "res://localization/"
const DATA_ROOT: String = "res://core/data/"

var files: Dictionary = {}          # 전체 res:// 경로 → 텍스트
var forced_status: Dictionary = {}  # 경로 → StringName
var reads: PackedStringArray = PackedStringArray()   # 읽은 경로 기록(순서대로)


func _init(p_files: Dictionary = {}) -> void:
	files = p_files.duplicate()


## 편의: 카탈로그 한 파일(boko.locale 문서)을 넣는다. messages만 주면 머리 필드를 채운다.
func put_catalog(locale: String, file_name: String, messages: Dictionary, namespace_id: String = "core") -> String:
	var doc: Dictionary = {"format": "boko.locale", "schema_version": 1, "locale": locale, "namespace": namespace_id, "messages": messages}
	var path: String = LOC_ROOT + locale + "/" + file_name
	files[path] = JSON.stringify(doc, "  ")
	return path


func put_text(path: String, text: String) -> void:
	files[path] = text


func fail_read(path: String, status: StringName) -> void:
	forced_status[path] = status


func read_core_data(relative_path: String) -> TextReadResult:
	return _read(DATA_ROOT + relative_path)


func list_catalog_locales() -> PackedStringArray:
	var seen: Dictionary = {}
	for p: Variant in files.keys():
		var s: String = String(p)
		if s.begins_with(LOC_ROOT):
			var rest: String = s.substr(LOC_ROOT.length())
			var slash: int = rest.find("/")
			if slash > 0:
				seen[rest.substr(0, slash)] = true
	var out: PackedStringArray = PackedStringArray(seen.keys())
	out.sort()
	return out


func list_catalog_files(locale: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var prefix: String = LOC_ROOT + locale + "/"
	for p: Variant in files.keys():
		var s: String = String(p)
		if s.begins_with(prefix) and not s.substr(prefix.length()).contains("/") and s.ends_with(".json"):
			out.append(s)
	out.sort()
	return out


func read_catalog(path: String) -> TextReadResult:
	return _read(path)


func _read(path: String) -> TextReadResult:
	reads.append(path)
	var r := TextReadResult.new()
	if forced_status.has(path):
		r.status = forced_status[path]
		return r
	if not files.has(path):
		r.status = &"not_found"
		return r
	r.status = &"ok"
	r.text = String(files[path])
	return r
