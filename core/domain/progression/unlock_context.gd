class_name UnlockContext
extends RefCounted
## [P4 단계 0 — 필드만(값 객체), 평가 = UnlockEvaluator(P4-A)] 잠금 평가 입력(MODULE_SYSTEM §5.5).
## progress = 저장 진행의 읽기 전용 보기(주인 없는 기록 포함 — SV-3), registry = 대상 모듈이 부팅에서 등록됐는지(U-DM-09 간주 규칙).

var progress: ProgressView = null
var registry: WorldRegistry = null
