class_name RewardCalculator
extends RefCounted
## [P4 단계 0 스텁 — 구현 P4-A(RW-T01~T18)] 보상 계산(DATA_MODEL §11.1 규칙 1~10 — 결정적·순수 정적 함수, 입력을 바꾸지 않는다).
## 시그니처 = ARCHITECTURE §6.5(Queen D-074 단계 0 목록 1 — RewardInput 하나). 값 = GAME_DESIGN §7.4·§7.3(RewardTable·XpTable).
## 스텁은 null(빈 RewardGrant를 돌려주면 "실패 = 보상 0" 시험이 구현 없이 통과해 보일 수 있어서) — 호출자가 아직 없다.


static func calculate(_input: RewardInput) -> RewardGrant:
	return null
