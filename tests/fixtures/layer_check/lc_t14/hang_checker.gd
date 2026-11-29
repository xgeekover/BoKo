extends SceneTree
## LC-T14 견본: 진입 함수 런타임 오류 → 끝나지 않는 검사기(TECH_SPIKE §2 d1). check_layers.sh가 시간 초과·표식 없음으로 FAIL을 내야 한다.
func _init() -> void:
	var n: Object = null
	n.call("boom")
	print("LAYER_CHECK RESULT: PASS violations=0 files=0")
	quit(0)
