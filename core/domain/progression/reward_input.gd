class_name RewardInput
extends RefCounted
## [P4 단계 0 — 새 값 객체(Queen D-074 단계 0 목록 1), 필드만] RewardCalculator.calculate의 입력(ARCHITECTURE §6.5).
## §6.5 옛 4인수(result, previous_best, rewards, core_defaults)로는 DATA_MODEL §11.1 규칙 5(미션·월드 완료)·6(업적)·8(스테이지 코인
## 엔티티 기록)·9(끈기 — 이전 attempts·completed)·10(레벨 업 — 이전 XP·레벨 표)의 입력이 모자라 한 값 객체로 묶는다.
## 모두 읽기 전용 — 계산은 입력을 바꾸지 않는다(RW-T17). 만드는 곳 = 평가 사슬(StageOutcomeService — P4-A).

var stage: StageDefinition = null              # kind(도전 기본값)·stage_rewards()(덮어쓰기)·stage_id·mission_id
var result: StageResult = null                 # success·stars·coins_collected·attempt_id
var progress: ProgressView = null              # 이 결과를 반영하기 **전** 진행(이전 best_stars·attempts·completed·coins_collected·XP·보유 꾸미기·업적)
var table: RewardTable = null                  # Core 기본 보상(rewards.json)
var xp_table: XpTable = null                   # 레벨 표(xp_levels.json)
var mission: MissionDefinition = null          # 이 스테이지의 미션(없으면 null) — 규칙 5 미션 보너스
var world: RegisteredWorld = null              # 이 스테이지의 월드(stage_list·completion·rewards.world_complete) — 규칙 5 월드 보너스
var achievements: Array[AchievementDefinition] = []   # 새로 충족됐는지 볼 업적 정의(P4 = 모듈 정의분 — Q-P4-10) — 규칙 6
var registry: WorldRegistry = null             # 새로 열린 것(RewardGrant.unlocked)을 셀 콘텐츠 색인. null이면 unlocked는 빈 목록
