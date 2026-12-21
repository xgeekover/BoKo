extends GdUnitTestSuite
## (P7-F — Phase 7 단계 6, R-β 5 · 계획 ID 없음) SceneManager 미리 그리기 `make_warmup()` **계약 방어**(브리프 3.1-3 · SceneManager 머리 주석 ③):
## ① 화면은 새로 만든 · 부모 없는 노드를 준다 → 소유가 SceneManager로(덮개 아래 붙였다가 해제) ② 위반(부모 있음 · 이미 해제된 노드를 다시 줌(같은 노드
##   재사용) · 노드 아님 · 이미 넘겨받은 노드를 다시 줌)이면 경고 + 건너뜀 — **해제하지 않는다**, 전환은 그대로 끝난다 ③ 셰이더 키는 그 노드가 **한 틀 실제로
##   그려진 뒤**에만 "데워짐" — 최소화 창처럼 그 틀이 안 그려지면 다음 들어갈 때 다시 그린다.
## 길: 실제 셸(SceneManager · 덮개 제품 길이) → GameManager 시험 씬(T13) → 콘텐츠 = 시험 도우미 `warmup_probe.tscn`(make_warmup이 mode대로 준다).
## "엔진이 그린 틀 수"는 headless라 늘 0이다 → SceneManager 시험 보조 `frames_drawn_source`로 최소화 창(그대로)과 그려진 틀(틀마다 +1)을 흉내 낸다.
## **실물**: 셸(main.tscn + App.boot · SceneManager · LoadingOverlay · ShaderKeeper). **대역**: TestServices(ShellFixture 기본) · 콘텐츠 = 시험 도우미 씬.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const Probe = preload("res://tests/integration/scene/warmup_probe.gd")
const PROBE_SCENE: String = "res://tests/integration/scene/warmup_probe.tscn"
const WAIT_MAX_MS: int = 20000

var _sh: ShellFixture = null
var _drawn: Array[int] = [5]          # 흉내 낸 "엔진이 그린 틀 수"(0이면 SceneManager가 headless로 본다 — 0이 아닌 값에서 시작)
var _drawing: bool = false            # true면 틀마다 +1(그려짐), false면 그대로(최소화 창)


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)
	_sh.scenes().transition_time_scale = 1.0
	_sh.scenes().set(&"frames_drawn_source", _frames_drawn)   # set — 고치기 전 SceneManager(속성 없음)에서도 시험이 돈다


func after_test() -> void:
	_sh.scenes().transition_time_scale = 0.0
	_sh.scenes().set(&"frames_drawn_source", Callable())
	Probe.reset(&"none")
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


func _frames_drawn() -> int:
	return _drawn[0]


## 시험 씬으로 한 번 들어가 전환이 끝날 때까지 틀을 돌린다 — 그동안 본 미리 그리기 노드 id들 · 마지막 기록 하나를 돌려준다
func _enter() -> Dictionary:
	var sm: SceneManager = _sh.scenes()
	var before: int = sm.get_warmup_log().size()
	assert_bool(_sh.services.game.open_test_scene(PROBE_SCENE).ok).override_failure_message("open_test_scene refused").is_true()
	var seen: Dictionary = {}
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < WAIT_MAX_MS:
		await get_tree().process_frame
		if _drawing:
			_drawn[0] += 1
		var w: Node = sm.find_child(Probe.WARMUP_NAME, true, false)
		if w != null:
			seen[w.get_instance_id()] = true
		if not sm.is_transitioning():
			break
	assert_bool(sm.is_transitioning()).override_failure_message("the transition did not finish").is_false()
	assert_bool(_sh.input().is_locked()).override_failure_message("input stayed locked after the transition").is_false()
	await _sh.frames(2)
	var wlog: Array[Dictionary] = sm.get_warmup_log()
	var entries: Array[Dictionary] = []
	for i: int in range(before, wlog.size()):
		entries.append(wlog[i])
	return {"seen": seen.keys(), "entries": entries, "content": sm.get_current_content()}


func _entry(rec: Dictionary) -> Dictionary:
	var e: Array = rec["entries"]
	assert_int(e.size()).override_failure_message("want one warm-up record, got %s" % str(e)).is_equal(1)
	return (e[0] as Dictionary) if e.size() == 1 else {}


func _assert_no_warmup_left(rec: Dictionary) -> void:
	assert_object(_sh.scenes().find_child(Probe.WARMUP_NAME, true, false)).override_failure_message("a warm-up node stayed under the scene manager").is_null()
	for id: Variant in rec["seen"]:
		assert_bool(is_instance_id_valid(int(id))).override_failure_message("a warm-up node was not freed").is_false()


## ① 계약대로 + ③ "한 틀 실제로 그려진 뒤에만 데워짐": 최소화 창(그린 틀 수 그대로)으로 들어감 → 붙였다 뗐지만 drawn = false(키 안 적음) → 다시 들어감 →
## 다시 붙임(재시도) · 이번엔 틀마다 그려짐 → drawn = true → 세 번째 = 이미 데운 키라 붙이지 않음. 매번 노드는 해제되고 남지 않는다.
func test_warmup_keys_count_as_warmed_only_after_a_drawn_frame() -> void:
	Probe.reset(&"fresh")
	_drawing = false
	var one: Dictionary = await _enter()
	var e1: Dictionary = _entry(one)
	assert_bool(bool(e1.get("attached", false))).override_failure_message("① the fresh warm-up was not attached %s" % str(e1)).is_true()
	assert_int((one["seen"] as Array).size()).override_failure_message("① the warm-up node was never under the cover").is_greater(0)
	assert_bool(bool(e1.get("drawn", true))).override_failure_message(
			"① no frame was drawn (minimised window) but the keys were marked warmed %s" % str(e1)).is_false()
	_assert_no_warmup_left(one)
	_drawing = true
	var two: Dictionary = await _enter()
	var e2: Dictionary = _entry(two)
	assert_bool(bool(e2.get("attached", false))).override_failure_message(
			"② the warm-up was not tried again after a frame that was not drawn %s" % str(e2)).is_true()
	assert_bool(bool(e2.get("drawn", false))).override_failure_message("② the drawn frame did not mark the keys warmed %s" % str(e2)).is_true()
	_assert_no_warmup_left(two)
	var three: Dictionary = await _enter()
	var e3: Dictionary = _entry(three)
	assert_bool(bool(e3.get("attached", true))).override_failure_message("③ drew the warm-up again although its keys were warmed %s" % str(e3)).is_false()
	assert_int((three["seen"] as Array).size()).is_equal(0)
	assert_str(String(e3.get("skipped", "?"))).is_equal("")
	assert_int(_sh.mem_log.find(BokoLog.Level.WARN, &"scene", &"warmup_contract").size()).override_failure_message(
			"a kept contract logged a warning").is_equal(0)


## ② 위반 — 부모 있는 노드(화면 자기 자식): 경고 + 건너뜀 · 그 노드는 해제되지 않고 제자리 · 전환은 끝남(입력 풀림). 경고는 원인마다 한 번.
func test_a_warmup_with_a_parent_is_skipped_not_freed() -> void:
	Probe.reset(&"has_parent")
	_drawing = true
	var rec: Dictionary = await _enter()
	var e: Dictionary = _entry(rec)
	assert_str(String(e.get("skipped", ""))).is_equal("has_parent")
	assert_bool(bool(e.get("attached", true))).is_false()
	var content: Node = rec["content"] as Node
	assert_object(content).is_not_null()
	var child: Node = content.call(&"get_own_child") as Node if content != null else null
	assert_bool(child != null and is_instance_valid(child)).override_failure_message("the screen's own node was freed by the scene manager").is_true()
	if child != null and is_instance_valid(child):
		assert_object(child.get_parent()).override_failure_message("the screen's own node was moved").is_same(content)
	assert_int(_sh.mem_log.consume(BokoLog.Level.WARN, &"scene", &"warmup_contract")).is_equal(1)
	var again: Dictionary = await _enter()
	assert_str(String(_entry(again).get("skipped", ""))).is_equal("has_parent")
	assert_int(_sh.mem_log.consume(BokoLog.Level.WARN, &"scene", &"warmup_contract")).override_failure_message("warned twice for the same cause").is_equal(0)


## ② 위반 — 같은 노드 재사용(화면이 첫 미리 그리기를 쥐고 다시 줌): 처음은 계약대로(붙였다 해제) → 두 번째는 이미 해제된 노드 = 경고 + 건너뜀(오류 없음) ·
## 노드 아님(자원) = 경고 + 건너뜀.
func test_a_reused_or_non_node_warmup_is_skipped() -> void:
	Probe.reset(&"cached")
	_drawing = true
	var first: Dictionary = await _enter()
	assert_bool(bool(_entry(first).get("attached", false))).is_true()
	_assert_no_warmup_left(first)
	Probe.calls = 0
	var second: Dictionary = await _enter()
	assert_str(String(_entry(second).get("skipped", ""))).override_failure_message("a freed (reused) warm-up was not refused").is_equal("freed")
	assert_int(Probe.calls).override_failure_message("make_warmup was not asked").is_greater(0)
	Probe.mode = &"not_a_node"
	var third: Dictionary = await _enter()
	assert_str(String(_entry(third).get("skipped", ""))).is_equal("not_a_node")
	assert_int(_sh.mem_log.consume(BokoLog.Level.WARN, &"scene", &"warmup_contract")).is_equal(2)


## ② 위반 — 이미 넘겨받은 노드를 (해제 전에) 다시 줌: 전환 길로는 생기지 않는다(넘겨받은 노드는 붙어 있어 has_parent거나 이미 해제됨) — 방어 판정만
## 직접 본다(SceneManager 안 함수 `_take_warmup`). 두 번째는 null · 노드는 해제되지 않음.
func test_the_same_live_node_given_twice_is_refused() -> void:
	var sm: SceneManager = _sh.scenes()
	var src := Node.new()
	add_child(src)
	var w: SubViewport = Probe.make_fresh()
	assert_object(sm.call(&"_take_warmup", src, w)).is_same(w)
	assert_object(sm.call(&"_take_warmup", src, w)).override_failure_message("the same node was taken twice").is_null()
	assert_bool(is_instance_valid(w)).is_true()
	var wlog: Array[Dictionary] = sm.get_warmup_log()
	assert_str(String((wlog[wlog.size() - 1] as Dictionary).get("skipped", ""))).is_equal("reused")
	assert_int(_sh.mem_log.consume(BokoLog.Level.WARN, &"scene", &"warmup_contract")).is_equal(1)
	w.free()
	src.queue_free()
