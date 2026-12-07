class_name ValidationContext
extends RefCounted
## ProgramValidator.validate의 문맥(CODING_ENGINE §4.1). for_stage = P3 척추(단계 1).

var palette: PaletteSpec = null          # null = 스테이지 문맥 없음(팔레트·개수 검사 생략)
var limits: ExecutionLimits = null       # 노드 수·깊이·함수·변수 상한(DATA_MODEL §1.5 — ExecutionLimits LIM-2 상수)
var allow_experimental: bool = false     # 디버그 빌드


## 스테이지 문맥: 팔레트 = PaletteSpec.from_dict(stage.palette) — 꼴이 틀리면 null(문맥 없음과 같음 — 팔레트 꼴 오류는
## 모듈 검증기가 따로 보고한다). limits = 호출자가 merge한 값(null이면 Core 기본).
static func for_stage(stage: StageDefinition, p_limits: ExecutionLimits) -> ValidationContext:
	var c := ValidationContext.new()
	c.limits = p_limits if p_limits != null else ExecutionLimits.core_defaults()
	if stage != null:
		var pr: Result = PaletteSpec.from_dict(stage.palette)
		c.palette = pr.value if pr.ok else null
	return c
