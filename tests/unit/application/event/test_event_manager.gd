extends GdUnitTestSuite
## EventManager(ARCHITECTURE §4.4·§5.14.9, ADR-0009) — 신호 표·연결 수·dispose + LK-T10 람다 구독 실측.
## 실물 EventManager만 쓴다(대역 없음). LK-T10은 TEST_PLAN §3.9 표의 파일(tests/integration/scene/…)이 P1-E 소유라
## 이 파일에 둔다(PHASE1_NOTES_C N-C12).


class NodeSubscriber:
	extends Node
	var hits: int = 0

	func on_locale(_l: String) -> void:
		hits += 1

	func subscribe_method(events: EventManager) -> void:
		events.locale_changed.connect(on_locale)

	## 자기(self)를 쓰는 람다 — 람다는 이 객체에 묶인다
	func subscribe_lambda_using_self(events: EventManager) -> void:
		events.locale_changed.connect(func(_l: String) -> void: hits += 1)

	## 자기를 쓰지 않는 람다 — 이 객체에 묶이지 않는다
	func subscribe_lambda_not_using_self(events: EventManager) -> void:
		events.locale_changed.connect(func(_l: String) -> void: pass)


class RefSubscriber:
	extends RefCounted
	var hits: int = 0

	func subscribe_lambda_using_self(events: EventManager) -> void:
		events.locale_changed.connect(func(_l: String) -> void: hits += 1)


var _events: EventManager


func before_test() -> void:
	_events = EventManager.new()


func after_test() -> void:
	_events.dispose()


func test_signal_table_matches_architecture_4_4() -> void:
	var declared: Array = []
	for s: Dictionary in (_events.get_script() as Script).get_script_signal_list():
		declared.append(String(s["name"]))
	var expected: Array = []
	for n: StringName in EventManager.SIGNAL_NAMES:
		expected.append(String(n))
	assert_array(declared).contains_exactly_in_any_order(expected)
	assert_int(expected.size()).is_equal(8)
	# 범용 emit(name, data)는 없다(§4.4 금지 열)
	assert_bool(_events.has_method("emit")).is_false()
	assert_bool(_events.has_method("emit_event")).is_false()


func test_typed_payloads_reach_subscribers() -> void:
	var got: Array = []
	var on_save := func(e: BokoError) -> void: got.append(String(e.code))
	var on_toast := func(k: String, a: Dictionary) -> void: got.append("%s:%d" % [k, int(a["n"])])
	var on_progress := func(c: ProgressChange) -> void: got.append(String(c.kind))
	_events.save_failed.connect(on_save)
	_events.toast_requested.connect(on_toast)
	_events.progress_changed.connect(on_progress)
	_events.save_failed.emit(BokoError.make(&"save_write_failed", "disk full"))
	_events.toast_requested.emit("core.ui.toast.save_failed", {"n": 2})
	var change := ProgressChange.new()
	change.kind = &"stage"
	_events.progress_changed.emit(change)
	assert_array(got).is_equal(["save_write_failed", "core.ui.toast.save_failed:2", "stage"])


func test_connection_count_and_dispose() -> void:
	assert_int(_events.connection_count()).is_equal(0)
	var sub := NodeSubscriber.new()
	sub.subscribe_method(_events)
	var noop := func(_s: StringName) -> void: pass
	_events.settings_changed.connect(noop)
	assert_int(_events.connection_count()).is_equal(2)
	assert_int(int(_events.connection_counts()[&"locale_changed"])).is_equal(1)
	assert_int(int(_events.connection_counts()[&"settings_changed"])).is_equal(1)
	_events.dispose()
	assert_int(_events.connection_count()).is_equal(0)
	_events.dispose()   # 두 번 불러도 안전
	_events.locale_changed.emit("en")
	assert_int(sub.hits).is_equal(0)
	sub.free()


## @test-id LK-T10
## 실측(ARCHITECTURE §4.4 "람다 구독 금지 — 추정, Phase 1 테스트로 확인", U-AR-11). Godot 4.7.2 결과를 그대로 고정한다:
## (A) 메서드 Callable → 객체 해제 시 엔진이 끊음(0) (B) 그 객체 안에서 만든, self를 쓰는 람다 → 끊김(0)
## (C) 객체 안에서 만들었지만 self를 쓰지 않는 람다 → **남음**(1) (D) 바깥에서 만든 람다가 객체를 붙잡음 → **남음**(1, 부르면
## "Lambda capture … was freed" 오류) (E) RefCounted 안 람다 → 참조를 놓아도 **남음**(1).
## → 람다 구독은 해제 뒤에도 연결이 남을 수 있다 = "람다 구독 금지" 규칙의 근거(계층 검사 규칙 추가 여부는 Queen 결정 — N-C07).
func test_lambda_subscription_probe() -> void:
	var a := NodeSubscriber.new()
	a.subscribe_method(_events)
	assert_int(_events.connection_count()).is_equal(1)
	a.free()
	assert_int(_events.connection_count()).override_failure_message("(A) method callable").is_equal(0)

	var b := NodeSubscriber.new()
	b.subscribe_lambda_using_self(_events)
	assert_int(_events.connection_count()).is_equal(1)
	b.free()
	assert_int(_events.connection_count()).override_failure_message("(B) lambda using self").is_equal(0)

	var c := NodeSubscriber.new()
	c.subscribe_lambda_not_using_self(_events)
	c.free()
	assert_int(_events.connection_count()).override_failure_message("(C) lambda not using self").is_equal(1)
	_events.dispose()

	var d := NodeSubscriber.new()
	var captured: NodeSubscriber = d
	_events.locale_changed.connect(func(_l: String) -> void: captured.hits += 1)
	d.free()
	assert_int(_events.connection_count()).override_failure_message("(D) outside lambda capturing node").is_equal(1)
	_events.dispose()   # emit하지 않는다 — 부르면 엔진 오류(테스트 실패)가 난다

	var e := RefSubscriber.new()
	e.subscribe_lambda_using_self(_events)
	e = null
	assert_int(_events.connection_count()).override_failure_message("(E) RefCounted lambda").is_equal(1)
	_events.dispose()
	assert_int(_events.connection_count()).is_equal(0)
