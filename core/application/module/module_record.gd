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


func has_errors() -> bool:
	for issue: ModuleIssue in issues:
		if issue.is_error():
			return true
	return false


## &"loaded" | &"quarantined" | &"disabled_dependency" (MODULE_SYSTEM §1.3 표). [골격: P1-D 구현 — 지금은 &""]
func report_status() -> StringName:
	return &""
