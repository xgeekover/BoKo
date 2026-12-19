extends GdUnitTestSuite
## 긴 반복 누수(TEST_PLAN §3.9 **LK-T11** — v0.7.29 Queen D-127 Q-PA7-3 · PERFORMANCE_PLAN §8 PT-05 L-1 · L-2 · L-3 · L-6의 headless 정확 판정 몫, P7-L).
## headless. 지표 = Performance OBJECT_ORPHAN_NODE_COUNT · OBJECT_NODE_COUNT · OBJECT_RESOURCE_COUNT(§1.2) · EventManager.connection_count()(§4.4).
## **실물**: 시험 지원 P4Shell(tests/support/p4_shell.gd — 셸 전부 main.tscn + App.boot · 실제 SceneManager WORLD_MAP · HUB · PUZZLE 전환 · UIManager ·
##   제품 ResourceManager) + 실제 `res://modules` **출시 네 월드**(tests/module/content_rules.json `release_worlds` — 리허설 견본 sky_garden이 루트에
##   있어도 바퀴에 넣지 않는다). **대역**: TestServices(FakeClock · FakePlatform · InMemorySaveStorage · MemoryLogSink). 전환 연출 길이 0(ShellFixture —
##   같은 S1~S7 순서).
## **저장 = 네 월드가 열린 상태 — 공개 API로 만든 진행**(VR-2 — 저장 문서 · SaveData를 꾸미지 않는다): 시작 = 기존 견본 저장
##   `tests/fixtures/saves/v1/p4_w1_through_s10.json`(W1 s01~s10 — W2 열림) → 지도 순서로 다음 월드가 닫혀 있으면 앞 월드 스테이지를 목록 순서대로
##   **제품 흐름으로 푼다**(GameManager.enter_stage → 기준 해답(★3)을 편집 원본에 넣고 「실행」 → RESULT → leave_stage(HUB)) — 다음 월드가 열리면
##   멈춘다(world.json unlock: W3 ← W2 s09 · W4 ← W3 s09). 그 전에 제품이 남기는 같은 기록을 공개 서비스로 남긴다: 월드 첫 진입
##   (ProgressionService.mark_world_entered — 오프닝 컷신은 이 시험의 대상이 아니다) · 스테이지 안내 본 기록(P4Shell.mark_stage_guides_seen —
##   mark_seen, 안내 카드가 퍼즐 화면을 덮지 않게).
## **1바퀴** = 월드맵 → 월드 k 허브 → 첫 스테이지(목록 첫째) 진입 → 허브로 나옴 → 월드맵, 지도 순서 네 월드. **N = 8바퀴**. 검사점 = 바퀴 끝 월드맵
##   대기(전환 끝 + node_count · object_count가 20틀 같을 때까지, 상한 6 s — LK-T02 _settle과 같은 정착).
## 판정(끝에 한 번에 — 회차 안에서는 단언하지 않는다: GdUnit 단언 객체가 시험 함수가 끝날 때까지 남아 수를 바꾼다, LK-T02 N-G10):
##   1~2바퀴 = 예열(L-1만), 기준 = 3번째 바퀴 끝. **L-1** 모든 검사점 orphan_nodes = 0 · **L-2** 3~8바퀴 node_count = 기준 · **L-3** connection_count =
##   기준 · **L-6** resource_count = 기준 — 모두 정확 일치(허용 오차 0 — Q-S-10). object_count는 표에만 적는다(판정 아님). L-4 · L-5(메모리 기울기 ·
##   끝 − 기준)는 여기서 보지 않는다(실제 기기 2 h PT-05 — tools/performance/judge_perf.py pt05).

const P4Shell = preload("res://tests/support/p4_shell.gd")
const SAVE_S10: String = "res://tests/fixtures/saves/v1/p4_w1_through_s10.json"
const LAPS: int = 8
const WARMUP_LAPS: int = 2
const RUN_SPEED: float = 3.0
const RUN_MAX_MS: int = 60000
const SETTLE_FRAMES: int = 20
const SETTLE_MAX_MS: int = 6000

var _p: P4Shell = null


func after_test() -> void:
	if _p == null:
		return
	await _p.sh.close()
	assert_array(_p.sh.mem_log.unconsumed_errors()).override_failure_message(str(_p.sh.mem_log.unconsumed_errors())).is_empty()
	_p = null


## @test-id LK-T11
func test_long_transition_cycles_return_to_baseline(timeout: int = 600000) -> void:
	var t0: int = Time.get_ticks_msec()
	_p = P4Shell.new()
	await _p.open(self, {}, [P4Shell.W1_ROOT], FileAccess.get_file_as_string(SAVE_S10))
	_p.set_speed(RUN_SPEED)
	var order: Array[StringName] = _release_worlds_in_map_order()
	var problems: Array[String] = []
	if order.size() != TestModuleRoots.release_worlds().size():
		problems.append("release worlds registered %s, expected %s" % [order, TestModuleRoots.release_worlds()])
	problems.append_array(await _open_all_worlds(order))
	var prep_ms: int = Time.get_ticks_msec() - t0
	# 바퀴 — 값만 모은다
	var rows: Array[Dictionary] = []
	if problems.is_empty():
		for lap: int in range(1, LAPS + 1):
			var lap_problems: Array[String] = await _lap(order)
			for s: String in lap_problems:
				problems.append("lap %d: %s" % [lap, s])
			await _settle()
			rows.append({"lap": lap, "orphans": _mon(Performance.OBJECT_ORPHAN_NODE_COUNT), "nodes": _mon(Performance.OBJECT_NODE_COUNT),
					"conns": _p.services().events.connection_count(), "resources": _mon(Performance.OBJECT_RESOURCE_COUNT),
					"objects": _mon(Performance.OBJECT_COUNT), "flow": String(GameState.flow_name(_p.flow())),
					"at_map": _p.flow() == GameState.Flow.WORLD_MAP})
	var table: String = _table(rows)
	print("LK_T11 prep_ms=%d total_ms=%d worlds=%s\n%s" % [prep_ms, Time.get_ticks_msec() - t0, order, table])
	# 판정(끝에 한 번에)
	assert_array(problems).override_failure_message("\n".join(problems) + "\n" + table).is_empty()
	assert_int(rows.size()).override_failure_message("laps recorded %d of %d\n%s" % [rows.size(), LAPS, table]).is_equal(LAPS)
	if rows.size() < LAPS:
		return
	var base: Dictionary = rows[WARMUP_LAPS]
	var bad: Array[String] = []
	for r: Dictionary in rows:
		if int(r["orphans"]) != 0:
			bad.append("L-1 lap %d orphan_nodes %d != 0" % [int(r["lap"]), int(r["orphans"])])
		if not bool(r["at_map"]):
			bad.append("lap %d checkpoint flow %s (expected world_map)" % [int(r["lap"]), String(r["flow"])])
	for i: int in range(WARMUP_LAPS + 1, rows.size()):
		var r: Dictionary = rows[i]
		for pair: Array in [["L-2", "nodes", "node_count"], ["L-3", "conns", "connection_count"], ["L-6", "resources", "resource_count"]]:
			if int(r[pair[1]]) != int(base[pair[1]]):
				bad.append("%s lap %d %s %d != base(lap %d) %d" % [pair[0], int(r["lap"]), pair[2], int(r[pair[1]]), int(base["lap"]),
						int(base[pair[1]])])
	assert_array(bad).override_failure_message("\n".join(bad) + "\n" + table).is_empty()
	_p.sh.mem_log.consume(BokoLog.Level.WARN, &"scene")


# ------------------------------------------------------------------------------------------------ 진행 만들기(공개 API — 머리 주석)
func _release_worlds_in_map_order() -> Array[StringName]:
	var out: Array[StringName] = []
	var reg: WorldRegistry = _p.services().worlds
	for id: String in TestModuleRoots.release_worlds():
		if reg.has_world(StringName(id)):
			out.append(StringName(id))
	out.sort_custom(func(a: StringName, b: StringName) -> bool:
		return reg.get_world(a).world.map_order < reg.get_world(b).world.map_order)
	return out


## 지도 순서로 닫힌 월드가 있으면 앞 월드 스테이지를 목록 순서대로 풀어 연다. 문제 목록(비면 네 월드 모두 들어갈 수 있음)
func _open_all_worlds(order: Array[StringName]) -> Array[String]:
	var out: Array[String] = []
	var wm: WorldManager = _p.services().world_manager
	for k: int in range(order.size()):
		var target: StringName = order[k]
		if wm.can_enter(target):
			continue
		if k == 0:
			out.append("first world %s cannot be entered" % target)
			return out
		var prev: StringName = order[k - 1]
		_p.services().progression.mark_world_entered(prev)
		if not await _p.enter_world(prev):
			out.append("prep: could not enter %s (flow %s)" % [prev, GameState.flow_name(_p.flow())])
			return out
		for st: StageDefinition in _p.services().worlds.list_stages(prev):
			var why: String = await _solve(st.stage_id)
			if not why.is_empty():
				out.append("prep: " + why)
				return out
			if wm.can_enter(target):
				break
		if not wm.can_enter(target):
			out.append("prep: %s still locked after solving %s" % [target, prev])
			return out
	for w: StringName in order:
		_p.services().progression.mark_world_entered(w)
		var first: StageDefinition = _first_stage(w)
		if first != null:
			_p.mark_stage_guides_seen(first.stage_id)
	return out


## 지금 허브에서 스테이지 하나를 기준 해답(★3)으로 풀고 허브로 돌아온다. 문제 문장(비면 성공)
func _solve(stage_id: StringName) -> String:
	_p.mark_stage_guides_seen(stage_id)
	var program: Dictionary = _p.reference_program(stage_id)
	if program.is_empty():
		return "%s: no 3-star reference solution" % stage_id
	if not await _p.enter_stage(stage_id, program):
		return "%s: puzzle did not open (flow %s, top %s)" % [stage_id, GameState.flow_name(_p.flow()), String(_p.sh.ui().top_screen_id())]
	_p.press_run()
	var t0: int = Time.get_ticks_msec()
	while _p.flow() != GameState.Flow.RESULT:
		if Time.get_ticks_msec() - t0 > RUN_MAX_MS:
			return "%s: no result within %d ms (state %s)" % [stage_id, RUN_MAX_MS, _p.state_name()]
		await get_tree().process_frame
	if not _p.game().leave_stage(Route.Kind.HUB).ok:
		return "%s: leave_stage rejected" % stage_id
	await _p.idle()
	return ""


# ------------------------------------------------------------------------------------------------ 바퀴
func _lap(order: Array[StringName]) -> Array[String]:
	var out: Array[String] = []
	for w: StringName in order:
		if not await _p.enter_world(w):
			out.append("%s: hub not reached (flow %s)" % [w, GameState.flow_name(_p.flow())])
			return out
		var first: StageDefinition = _first_stage(w)
		if first == null:
			out.append("%s: no stage" % w)
			return out
		if not await _p.enter_stage(first.stage_id):
			out.append("%s: puzzle did not open (flow %s, top %s)" % [first.stage_id, GameState.flow_name(_p.flow()),
					String(_p.sh.ui().top_screen_id())])
			return out
		if not _p.game().leave_stage(Route.Kind.HUB).ok:
			out.append("%s: leave_stage rejected" % first.stage_id)
			return out
		await _p.idle()
		if _p.flow() != GameState.Flow.HUB:
			out.append("%s: back to hub failed (flow %s)" % [w, GameState.flow_name(_p.flow())])
			return out
		if not await _p.to_world_map():
			out.append("%s: world map not reached (flow %s)" % [w, GameState.flow_name(_p.flow())])
			return out
	return out


func _first_stage(world: StringName) -> StageDefinition:
	var stages: Array[StageDefinition] = _p.services().worlds.list_stages(world)
	return stages[0] if not stages.is_empty() else null


# ------------------------------------------------------------------------------------------------ 검사점
static func _mon(m: Performance.Monitor) -> int:
	return int(Performance.get_monitor(m))


## node_count · object_count가 연속 SETTLE_FRAMES틀 같을 때까지(벽시계 상한 SETTLE_MAX_MS — LK-T02 _settle과 같은 규칙)
func _settle() -> void:
	await _p.idle()
	var t0: int = Time.get_ticks_msec()
	var same: int = 0
	var last: Array[int] = [_mon(Performance.OBJECT_NODE_COUNT), _mon(Performance.OBJECT_COUNT)]
	while same < SETTLE_FRAMES and Time.get_ticks_msec() - t0 < SETTLE_MAX_MS:
		await get_tree().process_frame
		var now: Array[int] = [_mon(Performance.OBJECT_NODE_COUNT), _mon(Performance.OBJECT_COUNT)]
		same = same + 1 if now == last else 0
		last = now


static func _table(rows: Array[Dictionary]) -> String:
	var lines: PackedStringArray = PackedStringArray(["lap | orphans | nodes | conns | resources | objects | flow"])
	for r: Dictionary in rows:
		lines.append("%d | %d | %d | %d | %d | %d | %s" % [int(r["lap"]), int(r["orphans"]), int(r["nodes"]), int(r["conns"]),
				int(r["resources"]), int(r["objects"]), String(r["flow"])])
	return "\n".join(lines)
