class_name PresentationPresets
extends RefCounted
## 표현 값 목록(`boko.presets` — DATA_MODEL §7.12, 클래스 위치 §14 "domain/common 값 객체"). **이름 목록**이다(Queen D-074 Q-P4-12):
## 각 이름의 수치(카메라 거리·각도 등)는 코드 상수 표(예: CameraTuning.BOARD_PRESETS)에 두고, 이름 집합이 이 파일과 같은지를 시험이 대조한다.
## 읽기(JSON 텍스트 → Dictionary)는 CoreDataLoader(조립 루트) — 이 클래스는 Dictionary만 검증·조회한다. P4 단계 1(P4-S 척추).
## 쓰는 곳: 모듈 검증(카메라 프리셋·tile_style·map_anchor·tutorial_targets 값 대조 — P4-M), DialogueFacade emote(P4-H), 코치 마크(P4-R).

const FORMAT: String = "boko.presets"
const KINDS: Array[StringName] = [&"board_camera", &"hub_camera", &"tile_style", &"emote", &"map_anchor", &"tutorial_targets"]

var _lists: Dictionary = {}   # StringName kind → PackedStringArray(파일 순서)


## 실패 code: &"presets_bad_format" | &"presets_bad_schema" | &"presets_bad_value"(args.kind)
static func from_dict(d: Dictionary) -> Result:
	if d.get("format", null) != FORMAT:
		return Result.failure(BokoError.make(&"presets_bad_format", "format must be \"boko.presets\""))
	var sv: Variant = d.get("schema_version", null)
	if not Ids.is_json_int(sv) or not CoreInfo.supports_schema(FORMAT, Ids.to_json_int(sv)):
		return Result.failure(BokoError.make(&"presets_bad_schema", "unsupported schema_version"))
	var p := PresentationPresets.new()
	for kind: StringName in KINDS:
		var v: Variant = d.get(String(kind), null)
		if typeof(v) != TYPE_ARRAY or (v as Array).is_empty():
			return _bad(kind, "must be a non-empty array of names")
		var names := PackedStringArray()
		for item: Variant in (v as Array):
			if typeof(item) != TYPE_STRING or (item as String).is_empty() or names.has(item):
				return _bad(kind, "names must be unique non-empty strings")
			names.append(item)
		p._lists[kind] = names
	return Result.success(p)


func to_dict() -> Dictionary:
	var d: Dictionary = {"format": FORMAT, "schema_version": CoreInfo.max_schema(FORMAT)}
	for kind: StringName in KINDS:
		d[String(kind)] = Array(names(kind))
	return d


## 그 종류의 이름 목록(파일 순서). 모르는 종류 = 빈 목록
func names(kind: StringName) -> PackedStringArray:
	return (_lists.get(kind, PackedStringArray()) as PackedStringArray).duplicate()


## 값이 목록에 있는가. tutorial_targets의 `*` 마디는 그 자리의 아무 ID(빈 값 아님)와 맞는다(UI_UX_SPEC §5.12 — `palette_block:*`).
func has_value(kind: StringName, value: String) -> bool:
	for pattern: String in names(kind):
		if _matches(pattern, value):
			return true
	return false


static func _matches(pattern: String, value: String) -> bool:
	if not pattern.contains("*"):
		return pattern == value
	var ps: PackedStringArray = pattern.split(":", true)
	var vs: PackedStringArray = value.split(":", true)
	if ps.size() != vs.size():
		return false
	for i: int in range(ps.size()):
		if ps[i] == "*":
			if vs[i].is_empty():
				return false
		elif ps[i] != vs[i]:
			return false
	return true


static func _bad(kind: StringName, message: String) -> Result:
	return Result.failure(BokoError.make(&"presets_bad_value", "%s %s" % [String(kind), message], "", {"kind": String(kind)}))
