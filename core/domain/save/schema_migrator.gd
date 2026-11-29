class_name SchemaMigrator
extends RefCounted
## 문서 schema_version 마이그레이션 사슬(DATA_MODEL §12.5 M-1~M-3·M-7, ADR-0007 결정 4). SaveMigrator·SettingsMigrator의 바탕.
## 단계 함수 = 순수 함수 `func(data: Dictionary, now_unix: int) -> Dictionary`(I/O·시계·난수 없음 — 시각은 인수로, M-3).
## 키 = 그 단계가 받는 버전(1 → 1에서 2로). 읽은 버전부터 current_version까지 차례로 적용한다(M-2).
## 입력은 바꾸지 않는다 — 단계마다 깊은 복사본을 넘긴다. 단계가 schema_version을 안 고쳐도 사슬이 from + 1로 맞춘다.
## 실패 code: &"schema_missing"(정수 schema_version 없음) | &"schema_too_old"(< min) | &"schema_newer"(> current, M-5 판정은 호출자)
##           | &"migration_step_missing" | &"migration_step_failed"(단계가 Dictionary가 아닌 값을 냄)

var format: String = ""
var current_version: int = 1
var min_version: int = 1
var _steps: Dictionary = {}


func _init(p_format: String, p_current_version: int, p_steps: Dictionary = {}, p_min_version: int = 1) -> void:
	format = p_format
	current_version = p_current_version
	min_version = p_min_version
	_steps = p_steps.duplicate()


## min_version..current_version 사이 모든 단계가 있는가(SD-T09 "사슬 존재").
func has_complete_chain() -> bool:
	for v: int in range(min_version, current_version):
		if not _steps.has(v) or not (_steps[v] as Callable).is_valid():
			return false
	return true


func step_versions() -> PackedInt32Array:
	var out := PackedInt32Array()
	for v: int in range(min_version, current_version):
		if _steps.has(v):
			out.append(v)
	return out


## data의 schema_version(정수가 아니면 0).
static func version_of(data: Dictionary) -> int:
	if not data.has("schema_version") or not Ids.is_json_int(data["schema_version"]):
		return 0
	return Ids.to_json_int(data["schema_version"])


func needs_migration(data: Dictionary) -> bool:
	var v: int = version_of(data)
	return v >= min_version and v < current_version


func is_newer(data: Dictionary) -> bool:
	return version_of(data) > current_version


## ok → value = 현재 버전 Dictionary(같은 버전이면 깊은 복사본 그대로). data는 바꾸지 않는다.
func migrate(data: Dictionary, now_unix: int) -> Result:
	var v: int = version_of(data)
	if v <= 0:
		return Result.failure_code(&"schema_missing", "%s: schema_version missing or not an integer" % format)
	if v > current_version:
		return Result.failure_code(&"schema_newer", "%s: schema_version %d > supported %d" % [format, v, current_version],
				"", {"version": v, "current": current_version})
	if v < min_version:
		return Result.failure_code(&"schema_too_old", "%s: schema_version %d < minimum %d" % [format, v, min_version],
				"", {"version": v, "min": min_version})
	var cur: Dictionary = data.duplicate(true)
	while v < current_version:
		if not _steps.has(v) or not (_steps[v] as Callable).is_valid():
			return Result.failure_code(&"migration_step_missing", "%s: no migration step from v%d" % [format, v],
					"", {"from": v})
		var step: Callable = _steps[v]
		var out: Variant = step.call(cur.duplicate(true), now_unix)
		if typeof(out) != TYPE_DICTIONARY:
			return Result.failure_code(&"migration_step_failed", "%s: step v%d returned no object" % [format, v],
					"", {"from": v})
		cur = out
		v += 1
		cur["schema_version"] = v
	return Result.success(cur)
