extends GdUnitTestSuite
## (P5-I0 — Queen D-098 CR-C4-7, UI_UX_SPEC §8 "색만으로 구분하지 않음") 장치·컨베이어 켜짐/꺼짐이 **모양**으로도 갈린다 — P5에서 고친 기존 결함
## (P3~P4는 등 재질 색·밝기만 달랐다 — W1 장치도 같음). 계획 ID 없음. 실물: EntityView + ProceduralAssetLibrary(절차 생성기).
## 보는 것(그려진 값): 등 노드의 자리·크기 · 빛 고리 보임 · 등 재질. 끝 모습 = apply_state와 tween_state(움직임 있음·줄이기) 셋이 같다.

const TYPES: Array[StringName] = [&"device", &"conveyor"]

var _nodes: Array[Node] = []


func after_test() -> void:
	for n: Node in _nodes:
		if is_instance_valid(n):
			n.free()
	_nodes.clear()


func _view(type: StringName, state: String) -> EntityView:
	var ev := EntityView.new()
	var e: Dictionary = {"id": "e1", "type": String(type), "cell": [0, 0], "state": state}
	if type == &"conveyor":
		e["params"] = {"dir": "E"}
	ev.setup(e, ProceduralAssetLibrary.new())
	add_child(ev)
	_nodes.append(ev)
	return ev


## 켜짐·꺼짐 끝 모습이 색 말고도 다르다: 등 높이(윗끝)·크기·빛 고리. 색(재질)도 여전히 다르다(보조)
func test_on_and_off_differ_in_shape_not_only_colour() -> void:
	for type: StringName in TYPES:
		var off: Dictionary = _view(type, "off").lamp_drawn()
		var on: Dictionary = _view(type, "on").lamp_drawn()
		var why: String = String(type)
		assert_bool(bool(on["ring"])).override_failure_message("%s on: ring missing" % why).is_true()
		assert_bool(bool(off["ring"])).override_failure_message("%s off: ring drawn" % why).is_false()
		var off_top: float = (off["position"] as Vector3).y + 0.12 * (off["scale"] as Vector3).y        # 등 반구 반지름 0.12
		var on_top: float = (on["position"] as Vector3).y + 0.12 * (on["scale"] as Vector3).y
		assert_float(on_top - off_top).override_failure_message("%s: lamp top must rise when on (%.3f → %.3f)" % [why, off_top, on_top]) \
				.is_greater(0.05)
		assert_float((on["scale"] as Vector3).x / (off["scale"] as Vector3).x).override_failure_message("%s: lamp must grow" % why) \
				.is_greater(1.15)
		assert_bool(bool(on["lit"]) and not bool(off["lit"])).is_true()


## 상태가 바뀌는 연출(한 명령 = Tween 하나)의 끝 모습 = 즉시 배치(apply_state)와 같다 — 움직임 있음·움직임 줄이기 모두
func test_tween_ends_in_the_same_shape_as_apply_state() -> void:
	for type: StringName in TYPES:
		for reduce: bool in [false, true]:
			for pair: Array in [["off", "on"], ["on", "off"]]:
				var ev: EntityView = _view(type, String(pair[0]))
				ev.reduce_motion = reduce
				var tw: Tween = ev.create_tween()
				tw.set_parallel(true)
				ev.tween_state(tw, 0.0, 0.3, StringName(String(pair[1])))
				tw.custom_step(1.0)
				var want: Dictionary = _view(type, String(pair[1])).lamp_drawn()
				var got: Dictionary = ev.lamp_drawn()
				var why: String = "%s %s→%s reduce=%s" % [type, pair[0], pair[1], str(reduce)]
				assert_vector(got["position"] as Vector3).override_failure_message(why + " position").is_equal_approx(
						want["position"] as Vector3, Vector3.ONE * 0.001)
				assert_vector(got["scale"] as Vector3).override_failure_message(why + " scale").is_equal_approx(
						want["scale"] as Vector3, Vector3.ONE * 0.001)
				assert_bool(bool(got["ring"])).override_failure_message(why + " ring").is_equal(bool(want["ring"]))
				assert_bool(bool(got["lit"])).override_failure_message(why + " lit").is_equal(bool(want["lit"]))
