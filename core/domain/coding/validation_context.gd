class_name ValidationContext
extends RefCounted
## [P3 단계 0 스텁 — for_stage 구현 = P3 단계 1(척추)] ProgramValidator.validate의 문맥(CODING_ENGINE §4.1).

var palette: PaletteSpec = null          # null = 스테이지 문맥 없음(팔레트·개수 검사 생략)
var limits: ExecutionLimits = null       # 노드 수·깊이·함수·변수 상한(DATA_MODEL §1.5)
var allow_experimental: bool = false     # 디버그 빌드


static func for_stage(_stage: StageDefinition, _limits: ExecutionLimits) -> ValidationContext:
	return null   # P3 단계 1
