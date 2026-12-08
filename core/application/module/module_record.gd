class_name ModuleRecord
extends RefCounted
## 모듈 하나의 기록(MODULE_SYSTEM §5.1, ARCHITECTURE §13.0 "P1 실제 — manifest·world 수준").
## [P1-A가 필드를 두고 P1-D가 이어받는다 — report_status()의 상태 대응(§1.3 표)은 P1-D 몫]
enum State { DISCOVERED, PARSED, VALIDATED, RESOLVED, REGISTERED, ACTIVE, UNAVAILABLE, QUARANTINED, DISABLED_DEPENDENCY }
var module_id: StringName = &""       # manifest를 못 읽으면 디렉터리 이름
var dir_name: String = ""
var source_id: StringName = &""       # &"builtin" | &"user" | 테스트 소스 이름
var trust_level: StringName = &""     # 출처가 정한 실제 값
var root: String = ""                 # 논리 경로
var state: State = State.DISCOVERED
var manifest: ModuleManifest = null   # 못 읽으면 null
var world: WorldDefinition = null     # 못 읽으면 null
var stages: Dictionary = {}           # StringName stage_id → StageDefinition
var catalogs: Dictionary = {}         # String locale → Dictionary(messages)
var issues: Array[ModuleIssue] = []
var load_order: int = -1
## (P4-M) FULL F3에서 기준 해답 대조가 문제 없이 끝난 스테이지(stage_list 순서) — CLI 표식 줄 stages_solved(MODULE_SYSTEM §9.3·§9.5 M6)
var solved_stages: Array[StringName] = []


func has_errors() -> bool:
	for issue: ModuleIssue in issues:
		if issue.is_error():
			return true
	return false


## &"loaded" | &"quarantined" | &"disabled_dependency" (MODULE_SYSTEM §1.3 표).
## registered·active·unavailable = loaded(unavailable은 런타임 문제로 따로 보인다). 해석 전 상태(CLI 단독 검증)는
## 자기 오류가 있으면 quarantined, 없으면 loaded.
func report_status() -> StringName:
	match state:
		State.QUARANTINED:
			return &"quarantined"
		State.DISABLED_DEPENDENCY:
			return &"disabled_dependency"
		State.REGISTERED, State.ACTIVE, State.UNAVAILABLE:
			return &"loaded"   # 런타임 문제(REF_ENTRY_SCENE_FAILED 등)는 부팅 상태를 바꾸지 않는다(§3.4.11)
	return &"quarantined" if has_errors() else &"loaded"


func is_registered() -> bool:
	return state == State.REGISTERED or state == State.ACTIVE or state == State.UNAVAILABLE


## P-6 정렬(file → line → json_path → code) — 같은 입력 → 같은 보고 바이트(MODULE_SYSTEM §3.1)
func sort_issues() -> void:
	issues.sort_custom(func(a: ModuleIssue, b: ModuleIssue) -> bool:
		if a.file != b.file:
			return a.file < b.file
		if a.line != b.line:
			return a.line < b.line
		if a.json_path != b.json_path:
			return a.json_path < b.json_path
		return String(a.code) < String(b.code))
