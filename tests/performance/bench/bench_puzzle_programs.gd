extends RefCounted
## BENCH-01 프로그램(PERFORMANCE_PLAN §7.1 "프로그램 영역에 300노드 프로그램 표시, repeat_forever 실행") — bench_puzzle.gd·vm_profile.gd가 preload해서 쓴다.
## class_name 없음(전역 이름을 늘리지 않는다). 노드 수 = ExecutionLimits.MAX_NODES(300) 그대로.
## 모양: v1 = 0 · 무한 반복 { v1 += 1 · 만약 목표인가 { 점프 } · (앞이 막혔나 ? 오른쪽으로 돌기 : 앞으로 1칸) × 73 }
##   perf_worst 보드(tests/performance/fixtures/modules/perf_worst) 둘레(높이 0 — 컨베이어 연쇄·동전)를 시계 방향으로 돈다 — 낭떠러지·물·벽·높이 차는
##   "막혔나"가 참이라 떨어지지 않는다(실행이 실패로 끝나지 않음). v1이 매번 바뀌어 무한 반복 감지(같은 상태 다시)에 걸리지 않고, 명령 한도(300)에서 끝나면
##   벤치가 다시 실행한다. 반복 머리마다 무한 반복 열쇠(보드 전체 스냅숏 — 엔티티 128)·목표 확인이 돈다(실제 비용).

const UNITS: int = 73


static func worst_program() -> Dictionary:
	var body: Array = [_change_var("v1", 1), {"block_id": "if", "condition": {"block_id": "sense_goal"}, "then": [{"block_id": "jump"}]}]
	for i: int in range(UNITS):
		body.append({"block_id": "if_else", "condition": {"block_id": "sense_blocked"}, "then": [{"block_id": "turn_right"}],
				"else": [{"block_id": "move_forward", "params": {"steps": 1}}]})
	var main: Array = [{"block_id": "variable_set", "params": {"variable_id": "v1"}, "value": {"block_id": "value_number", "params": {"value": 0}}},
			{"block_id": "repeat_forever", "body": body}]
	var seq: Array[int] = [0]
	for n: Variant in main:
		_ids(n, seq)
	return {"format": "boko.program", "schema_version": 1, "next_node_seq": seq[0] + 1, "variables": [{"variable_id": "v1", "initial": 0}],
			"functions": [], "main": main}


## Q-G2 측정용: v1 = 0 · 무한 반복 { v1 += 1 } — 명령이 없어 프레임마다 frame_step_budget(200)을 다 쓴다(반복 머리마다 무한 반복 열쇠·
## 목표 확인 — 실제 보드 엔티티 128). 단계 한도(10000)에서 끝나면 벤치가 다시 실행한다. P3-H ES-T09 "끝나지 않는 반복"과 같은 꼴
static func busy_program() -> Dictionary:
	var main: Array = [{"block_id": "variable_set", "params": {"variable_id": "v1"}, "value": {"block_id": "value_number", "params": {"value": 0}}},
			{"block_id": "repeat_forever", "body": [_change_var("v1", 1)]}]
	var seq: Array[int] = [0]
	for n: Variant in main:
		_ids(n, seq)
	return {"format": "boko.program", "schema_version": 1, "next_node_seq": seq[0] + 1, "variables": [{"variable_id": "v1", "initial": 0}],
			"functions": [], "main": main}


static func node_count(program: Dictionary = {}) -> int:
	var p: Dictionary = program if not program.is_empty() else worst_program()
	return int(p["next_node_seq"]) - 1


static func _ids(n: Variant, seq: Array[int]) -> void:
	if typeof(n) != TYPE_DICTIONARY:
		return
	var d: Dictionary = n
	seq[0] += 1
	d["node_id"] = "n%d" % seq[0]
	for k: String in ["condition", "value", "left", "right", "operand"]:
		if d.has(k):
			_ids(d[k], seq)
	for k2: String in ["body", "then", "else"]:
		if d.has(k2):
			for c: Variant in (d[k2] as Array):
				_ids(c, seq)


static func _change_var(vid: String, v: int) -> Dictionary:
	return {"block_id": "variable_change", "params": {"variable_id": vid}, "value": {"block_id": "value_number", "params": {"value": v}}}
