class_name StarRater
extends RefCounted
## 별점(DATA_MODEL §7.7 공식 · GAME_DESIGN §7.2 값 — OD-19, D-072) — P4-A 구현(ST-T01~T10). 순수 정적 함수: 결정적, 입력을 바꾸지 않는다.
## 시그니처 = ARCHITECTURE §5.14.5(Queen D-057 CR-18). 입력 = result.success·blocks_used·commands_executed + stage.par·stars(StarRules).
##   ★   = 성공(D-026 "성공하면 최소 1")
##   ★★  = 성공 ∧ blocks_used ≤ par.blocks + two_star_block_slack ∧ (par.commands가 null ∨ two_star_command_slack이 null
##          ∨ commands_executed ≤ par.commands + two_star_command_slack)
##   ★★★ = 성공 ∧ blocks_used ≤ par.blocks ∧ (par.commands가 null ∨ commands_executed ≤ par.commands)
## StarRules 기본(없거나 꼴이 틀린 값) = two_star_block_slack 2 · two_star_command_slack null(ST-T10 — StageDefinition 접근자는 원본만, N-S05).
## 힌트·한 단계 실행·시도 횟수는 보지 않는다(별을 깎지 않는다 — D-026·D-038, ST-T08). 최고 기록 유지는 진행 반영(ProgressionService) 몫.

const DEFAULT_BLOCK_SLACK: int = 2


static func rate(stage: StageDefinition, result: StageResult) -> int:
	if result == null or not result.success:
		return 0
	if stage == null:
		return 1
	var par_blocks: int = stage.par_blocks()
	var par_commands: int = stage.par_commands()          # -1 = null(명령 수는 별에 안 씀)
	var rules: Dictionary = stage.star_rules()
	var block_slack: int = DEFAULT_BLOCK_SLACK
	var bs_v: Variant = rules.get("two_star_block_slack", null)
	if Ids.is_json_int(bs_v) and Ids.to_json_int(bs_v) >= 0:
		block_slack = Ids.to_json_int(bs_v)
	var command_slack: int = -1                            # -1 = null(∞)
	var cs_v: Variant = rules.get("two_star_command_slack", null)
	if Ids.is_json_int(cs_v) and Ids.to_json_int(cs_v) >= 0:
		command_slack = Ids.to_json_int(cs_v)
	var commands_in_par: bool = par_commands < 0 or result.commands_executed <= par_commands
	if result.blocks_used <= par_blocks and commands_in_par:
		return 3
	var commands_in_slack: bool = par_commands < 0 or command_slack < 0 \
			or result.commands_executed <= par_commands + command_slack
	if result.blocks_used <= par_blocks + block_slack and commands_in_slack:
		return 2
	return 1
