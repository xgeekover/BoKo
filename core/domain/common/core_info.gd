class_name CoreInfo
extends RefCounted
## Core 버전·지원 스키마 (ARCHITECTURE §12, D-022). CORE_VERSION은 project.godot `application/config/version`과
## 같아야 한다(PS-T05가 확인).

const CORE_VERSION := "0.6.0"
## 문서 종류별 읽을 수 있는 [최소, 최대] schema_version
const SUPPORTED_SCHEMAS: Dictionary = {
	"boko.manifest": [1, 1], "boko.world": [1, 1], "boko.stage": [1, 1], "boko.program": [1, 1],
	"boko.locale": [1, 1], "boko.blocks": [1, 1], "boko.mechanics": [1, 1], "boko.progression": [1, 1],
	"boko.learning": [1, 1], "boko.asset_keys": [1, 1], "boko.save": [1, 1], "boko.settings": [1, 1],
	"boko.module_report": [1, 1], "boko.module_script_rules": [1, 1], "boko.presets": [1, 1],
	"boko.instance_lock": [1, 1],   # v0.5 — 단일 인스턴스 잠금(§5.8 LK)
	"boko.studio_stage": [1, 1],    # Core 0.4.0 — 스튜디오 스테이지(ADR-0029)
	"boko.update_feed": [1, 1],     # Core 0.6.0 — 새 버전을 확인하는 곳(ADR-0033)
}


## (P1-A 보충) CORE_VERSION을 SemVer로.
static func core_version() -> SemVer:
	return SemVer.parse(CORE_VERSION)


## (P1-A 보충) format을 아는가.
static func knows_format(format: String) -> bool:
	return SUPPORTED_SCHEMAS.has(format)


## (P1-A 보충) 그 문서 종류의 schema_version이 지원 범위 안인가. 모르는 format이면 false.
static func supports_schema(format: String, schema_version: int) -> bool:
	if not SUPPORTED_SCHEMAS.has(format):
		return false
	var span: Array = SUPPORTED_SCHEMAS[format]
	var lo: int = span[0]
	var hi: int = span[1]
	return schema_version >= lo and schema_version <= hi


static func max_schema(format: String) -> int:
	if not SUPPORTED_SCHEMAS.has(format):
		return 0
	var span: Array = SUPPORTED_SCHEMAS[format]
	return span[1]
