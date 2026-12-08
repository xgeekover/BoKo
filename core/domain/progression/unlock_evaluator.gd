class_name UnlockEvaluator
extends RefCounted
## [P4 단계 0 스텁 — 구현 P4-A] UnlockSpec 평가(MODULE_SYSTEM §5.5 — 순수 정적 함수, 결정적).
## 규칙(U-DM-09, DATA_MODEL §8.4): 다른 모듈 대상이 부팅에서 등록되지 않았으면 충족 간주(assumed) — 단 저장에 그 대상의 기록이 있으면
## 기록으로 판정. 런타임 unavailable은 "없음"이 아니다. 남은 조건은 unmet(안내 문장 키 core.unlock.<type>).
## 스텁: 빈 UnlockStatus(unlocked = false) — 호출자가 아직 없다(WorldManager·StageManager는 P1 "언제나 열림" 판정 그대로).


static func evaluate(_spec: UnlockSpec, _context: UnlockContext) -> UnlockStatus:
	return UnlockStatus.new()
