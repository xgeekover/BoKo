class_name ModuleCodes
extends RefCounted
## 모듈 검증 코드 표(MODULE_SYSTEM §3.4 — 정본은 문서 표, 이 파일은 그 사본). 검증 코드 157개(§3.4.1~§3.4.10, F_* 공통 코드는
## 문서 종류 4개로 펼침) + 런타임 보고 코드 5개(§3.4.11). Core 카탈로그 전용 코드(§3.4.12)는 모듈 검증 코드가 아니라 넣지 않는다.
## 쓰는 곳: CLI 표식 줄 `checks`(MODULE_SYSTEM §9.3·§9.5 M6 — 이번 실행이 켠 검사 코드 수) · `--list-codes`(MT-164) ·
## 시험(문서 표 = 이 표 = 검증기 구현이 낼 수 있는 코드 — tests/module/test_isolation_report.gd). P4-M.
## 열: [코드, 심각도(E·W·W>E·E/W), 가장 이른 단계(B·B*·F — 문서 "단계" 열의 첫 값), 묶음]
## 묶음 PROBE = 로드 검사 포트(ModuleProbePort)가 있어야 내는 F 코드 7개(씬 로드·마커 4 · 스크립트 로드 3), F3 = 기준 해답 실행 9개,
## BUDGET = 자산 예산 F 경고 3개(크기 출처 ValidationOptions.asset_stats가 있어야 — N-M04).

const VALIDATION: Array = [
	["MANIFEST_BAD_FORMAT", "E", "B", &"G2"],
	["WORLD_BAD_FORMAT", "E", "B", &"G2"],
	["STAGE_BAD_FORMAT", "E", "B", &"G2"],
	["LOC_BAD_FORMAT", "E", "B", &"G2"],
	["MANIFEST_MISSING_FIELD", "E", "B", &"G2"],
	["WORLD_MISSING_FIELD", "E", "B", &"G2"],
	["STAGE_MISSING_FIELD", "E", "B", &"G2"],
	["LOC_MISSING_FIELD", "E", "B", &"G2"],
	["MANIFEST_WRONG_TYPE", "E", "B", &"G2"],
	["WORLD_WRONG_TYPE", "E", "B", &"G2"],
	["STAGE_WRONG_TYPE", "E", "B", &"G2"],
	["LOC_WRONG_TYPE", "E", "B", &"G2"],
	["MANIFEST_NOT_INTEGER", "E", "B", &"G2"],
	["WORLD_NOT_INTEGER", "E", "B", &"G2"],
	["STAGE_NOT_INTEGER", "E", "B", &"G2"],
	["LOC_NOT_INTEGER", "E", "B", &"G2"],
	["MANIFEST_BAD_VALUE", "E/W", "B", &"G2"],
	["WORLD_BAD_VALUE", "E/W", "B", &"G2"],
	["STAGE_BAD_VALUE", "E/W", "B", &"G2"],
	["LOC_BAD_VALUE", "E/W", "B", &"G2"],
	["MANIFEST_NULL_NOT_ALLOWED", "E", "B", &"G2"],
	["WORLD_NULL_NOT_ALLOWED", "E", "B", &"G2"],
	["STAGE_NULL_NOT_ALLOWED", "E", "B", &"G2"],
	["LOC_NULL_NOT_ALLOWED", "E", "B", &"G2"],
	["MANIFEST_UNKNOWN_FIELD", "W", "B", &"G2"],
	["WORLD_UNKNOWN_FIELD", "W", "B", &"G2"],
	["STAGE_UNKNOWN_FIELD", "W", "B", &"G2"],
	["LOC_UNKNOWN_FIELD", "W", "B", &"G2"],
	["MANIFEST_NOT_FOUND", "E", "B", &"G0G1"],
	["CORE_VALIDATOR_FAULT", "E", "B", &"G0G1"],
	["FILE_BAD_NAME", "E", "B", &"G0G1"],
	["FILE_CASE_CONFLICT", "E", "B", &"G0G1"],
	["FILE_UNEXPECTED", "W", "B", &"G0G1"],
	["FILE_ORPHAN_STAGE", "W", "B", &"G0G1"],
	["FILE_UNDECLARED_LOCALE", "W", "B", &"G0G1"],
	["SECURITY_FORBIDDEN_FILE_TYPE", "E", "B", &"G0G1"],
	["SIZE_TOO_MANY_FILES", "E", "B", &"G0G1"],
	["SIZE_FILE_TOO_LARGE", "E", "B", &"G0G1"],
	["JSON_BOM", "E", "B", &"G0G1"],
	["JSON_PARSE_ERROR", "E", "B", &"G0G1"],
	["JSON_NOT_OBJECT", "E", "B", &"G0G1"],
	["JSON_DUPLICATE_KEY", "E", "B*", &"G0G1"],
	["JSON_TRAILING_COMMA", "E", "B*", &"G0G1"],
	["JSON_NONSTANDARD_NUMBER", "E", "B*", &"G0G1"],
	["JSON_DEPTH_EXCEEDED", "E", "B*", &"G0G1"],
	["ID_BAD_MODULE_ID", "E", "B", &"G3G4"],
	["MANIFEST_ID_DIR_MISMATCH", "E", "B", &"G3G4"],
	["VERSION_SCHEMA_UNSUPPORTED", "E", "B", &"G3G4"],
	["VERSION_BAD_SEMVER", "E", "B", &"G3G4"],
	["VERSION_CORE_TOO_OLD", "E", "B", &"G3G4"],
	["VERSION_CORE_MAJOR_MISMATCH", "E", "B", &"G3G4"],
	["VERSION_FEATURE_TOO_NEW", "E", "B", &"G3G4"],
	["LOC_REQUIRED_LOCALE_MISSING", "E", "B", &"G3G4"],
	["SECURITY_TRUST_ESCALATION", "E", "B", &"G3G4"],
	["ID_BAD_NSID", "E", "B", &"G3G4"],
	["ID_FOREIGN_NAMESPACE", "E", "B", &"G3G4"],
	["ID_DUPLICATE_STAGE", "E", "B", &"G3G4"],
	["ID_STAGE_FILE_MISMATCH", "E", "B", &"G3G4"],
	["ID_DUPLICATE", "E", "B", &"G3G4"],
	["ID_DUPLICATE_MODULE", "E", "B", &"G3G4"],
	["REF_FILE_NOT_FOUND", "E", "B", &"G5"],
	["REF_RESOURCE_NOT_FOUND", "E", "B", &"G5"],
	["REF_BAD_ASSET_TYPE", "E", "B", &"G5"],
	["REF_UNKNOWN_CORE_ASSET_KEY", "E", "B", &"G5"],
	["REF_UNKNOWN_ID", "E", "B", &"G5"],
	["REF_UNDECLARED_DEPENDENCY", "E", "B", &"G5"],
	["REF_UNLOCK_TARGET_MISSING", "W>E", "B", &"G5"],
	["REF_SCENE_DEPENDENCY_MISSING", "E", "B", &"G5"],
	["REF_SCENE_LOAD_FAILED", "E", "F", &"PROBE"],
	["REF_MARKER_MISSING", "E", "F", &"PROBE"],
	["REF_MARKER_NOT_UNIQUE", "E", "F", &"PROBE"],
	["REF_MARKER_WRONG_TYPE", "E", "F", &"PROBE"],
	["REF_UNKNOWN_SCRIPT_ID", "E", "B", &"G5"],
	["REF_SCRIPT_HOOK_MISMATCH", "E", "B", &"G5"],
	["REF_UNUSED_SCRIPT", "W", "B", &"G5"],
	["WORLD_ID_MISMATCH", "E", "B", &"G6"],
	["WORLD_STAGE_IN_MULTIPLE_MISSIONS", "E", "B", &"G6"],
	["WORLD_MISSION_STAGE_MISMATCH", "E", "B", &"G6"],
	["WORLD_OBJECTIVE_UNUSED", "W", "B", &"G6"],
	["WORLD_CATEGORY_NOT_COVERED", "W", "B", &"G6"],
	["WORLD_UNREACHABLE_CONTENT", "E", "F", &"G6"],
	["STAGE_BOARD_SHAPE", "E", "B", &"G7"],
	["STAGE_UNKNOWN_LEGEND_CHAR", "E", "B", &"G7"],
	["STAGE_UNKNOWN_MECHANIC", "E", "B", &"G7"],
	["STAGE_CELL_OUT_OF_BOARD", "E", "B", &"G7"],
	["STAGE_ENTITY_TILE_NOT_ALLOWED", "E", "B", &"G7"],
	["STAGE_CELL_OCCUPIED", "E", "B", &"G7"],
	["STAGE_BAD_ENTITY_STATE", "E", "B", &"G7"],
	["STAGE_BAD_ENTITY_PARAM", "E", "B", &"G7"],
	["STAGE_BAD_LINK", "E", "B", &"G7"],
	["STAGE_ACTOR_START_INVALID", "E", "B", &"G7"],
	["STAGE_GOAL_INVALID", "E", "B", &"G7"],
	["STAGE_PALETTE_INVALID", "E", "B", &"G7"],
	["STAGE_PALETTE_INCONSISTENT", "W", "B", &"G7"],
	["STAGE_HINTS_INVALID", "E", "B", &"G7"],
	["STAGE_LIMITS_INVALID", "E", "B", &"G7"],
	["STAGE_RESOURCE_RULES_INVALID", "E", "B", &"G7"],
	["STAGE_PROGRAM_INVALID", "E", "B", &"G7"],
	["STAGE_NO_THREE_STAR_SOLUTION", "E", "B", &"G7"],
	["STAGE_GOALS_PRESATISFIED", "E", "B", &"G7"],
	["STAGE_TUTORIAL_INVALID", "E/W", "B", &"G7"],
	["STAGE_SOLUTION_FAILED", "E", "F", &"F3"],
	["STAGE_SOLUTION_UNEXPECTED_SUCCESS", "E", "F", &"F3"],
	["STAGE_SOLUTION_WRONG_FAILURE", "E", "F", &"F3"],
	["STAGE_SOLUTION_STARS_MISMATCH", "E", "F", &"F3"],
	["STAGE_SOLUTION_COUNT_MISMATCH", "E", "F", &"F3"],
	["STAGE_PAR_MISMATCH", "E", "F", &"F3"],
	["STAGE_PAR_LOOSE", "W", "F", &"F3"],
	["STAGE_SOLUTION_NONDETERMINISTIC", "E", "F", &"F3"],
	["STAGE_SOLUTION_FAULTED", "E", "F", &"F3"],
	["LOC_LOCALE_FILE_MISMATCH", "E", "B", &"G9"],
	["LOC_NAMESPACE_MISMATCH", "E", "B", &"G9"],
	["LOC_FOREIGN_KEY", "E", "B", &"G9"],
	["LOC_BAD_KEY", "E", "B", &"G9"],
	["LOC_EMPTY_MESSAGE", "E", "B", &"G9"],
	["LOC_MESSAGE_TOO_LONG", "E", "B", &"G9"],
	["LOC_BAD_PLACEHOLDER", "E", "B", &"G9"],
	["LOC_MISSING_KEY", "E/W", "B", &"G9"],
	["LOC_KEY_SET_MISMATCH", "E", "B", &"G9"],
	["LOC_PLACEHOLDER_MISMATCH", "E", "F", &"G9"],
	["LOC_URL_IN_TEXT", "W", "B*", &"G9"],
	["LOC_UNUSED_KEY", "W", "F", &"G9"],
	["LOC_PLURAL_PAIR_INCOMPLETE", "W", "F", &"G9"],
	["SECURITY_PATH_ESCAPE", "E", "B", &"G10"],
	["SECURITY_SCRIPT_IN_EXTERNAL", "E", "B", &"G10"],
	["SECURITY_UNDECLARED_SCRIPT", "E", "B", &"G10"],
	["SECURITY_SCRIPT_OUTSIDE_SCRIPTS_DIR", "E", "B", &"G10"],
	["SECURITY_UNKNOWN_HOOK", "E", "B", &"G10"],
	["SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER", "E", "B*", &"G10"],
	["SECURITY_SCRIPT_PARSE_ERROR", "E", "F", &"PROBE"],
	["SECURITY_SCRIPT_BAD_BASE", "E", "F", &"PROBE"],
	["SECURITY_SCRIPT_ABSTRACT", "E", "F", &"PROBE"],
	["SECURITY_SCENE_HAS_SCRIPT", "E", "B", &"G10"],
	["SECURITY_SCENE_EXTERNAL_DEPENDENCY", "E", "B", &"G10"],
	["SECURITY_SCENE_UID_MISMATCH", "E", "B", &"G10"],
	["SECURITY_SCENE_METHOD_TRACK", "E", "B*", &"G10"],
	["SECURITY_SCENE_EXPRESSION", "E", "B*", &"G10"],
	["SECURITY_SCENE_CONNECTION", "E", "B*", &"G10"],
	["SECURITY_SCENE_PATH_ESCAPE", "E", "B*", &"G10"],
	["SECURITY_SCENE_FORBIDDEN_TYPE", "E", "B*", &"G10"],
	["SECURITY_SCENE_FORBIDDEN_PROPERTY", "E", "B*", &"G10"],
	["SECURITY_EXTERNAL_BINARY_RESOURCE", "E", "B", &"G10"],
	["SECURITY_IMPORT_SCRIPT", "E", "F", &"G10"],
	["SIZE_TOO_MANY_STAGES", "E", "B", &"G10"],
	["SIZE_ASSET_LARGE", "W", "F", &"BUDGET"],
	["SIZE_MODULE_LARGE", "W", "F", &"BUDGET"],
	["SIZE_THUMBNAIL", "W", "F", &"BUDGET"],
	["DEP_MISSING", "E", "B", &"X"],
	["DEP_OPTIONAL_MISSING", "W", "B", &"X"],
	["DEP_VERSION_MISMATCH", "E", "B", &"X"],
	["DEP_OPTIONAL_MISMATCH", "W", "B", &"X"],
	["DEP_BAD_RANGE", "E", "B", &"X"],
	["DEP_SELF", "E", "B", &"X"],
	["DEP_DUPLICATE", "E", "B", &"X"],
	["DEP_CYCLE", "E", "B", &"X"],
	["DEP_TRUST_MISMATCH", "E", "B", &"X"],
	["DEP_FAILED", "E", "B", &"X"],
]

## §3.4.11 런타임 보고 코드(부팅 상태를 바꾸지 않는다)
const RUNTIME: Array[String] = [
	"REF_ENTRY_SCENE_FAILED",
	"HOOK_LOAD_FAILED",
	"HOOK_RUNTIME_ERROR",
	"HOOK_TIMEOUT",
	"HOOK_FACADE_REJECTED",
]

const CODE_COUNT: int = 157


## 검증 코드 이름 전부(표 순서)
static func validation_codes() -> PackedStringArray:
	var out := PackedStringArray()
	for row: Array in VALIDATION:
		out.append(String(row[0]))
	return out


static func is_validation_code(code: StringName) -> bool:
	for row: Array in VALIDATION:
		if String(row[0]) == String(code):
			return true
	return false


## 이번 실행이 켠 검사 코드 수(표식 줄 checks). 단계 B = 언제나 · B* = text_checks(FULL이면 언제나 — §3.5.4) ·
## F = FULL이고, 그중 F3 묶음은 solve일 때만, PROBE 묶음은 로드 검사 포트가 있을 때만, BUDGET 묶음은 크기 출처가 있을 때만.
static func count_checks(full: bool, text_checks: bool, solve: bool, probe: bool, budgets: bool) -> int:
	var n: int = 0
	for row: Array in VALIDATION:
		var st: String = row[2]
		var group: StringName = row[3]
		match st:
			"B":
				n += 1
			"B*":
				if full or text_checks:
					n += 1
			"F":
				if not full:
					continue
				if group == &"F3" and not solve:
					continue
				if group == &"PROBE" and not probe:
					continue
				if group == &"BUDGET" and not budgets:
					continue
				n += 1
			_:
				# 표 결함(단계 값) — 세지 않는다(시험이 표 모양을 본다)
				pass
	return n


## --list-codes 출력(MT-164): 검증 코드 157줄(`<code>\t<심각도>\t<단계>`) + 런타임 5줄(`<code>\tE\tR`)
static func list_lines() -> PackedStringArray:
	var out := PackedStringArray()
	for row: Array in VALIDATION:
		out.append("%s\t%s\t%s" % [row[0], row[1], row[2]])
	for code: String in RUNTIME:
		out.append("%s\t%s\tR" % [code, "W" if code == "HOOK_FACADE_REJECTED" else "E"])
	return out
