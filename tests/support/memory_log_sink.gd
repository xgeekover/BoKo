class_name MemoryLogSink
extends LogSinkPort
## [테스트 대역 — tests/support 전용] 기록 전용 로그 싱크(ARCHITECTURE §4.5·§8, TEST_PLAN DT-12, ADR-0028 개정).
## test 프로필의 유일한 ERROR 경로 — push_error를 부르지 않는다. 의도된 오류는 테스트가 consume()으로 "소비"하고,
## after_test에서 unconsumed_errors()가 비어 있지 않으면 실패한다(예상 밖 오류를 놓치지 않게 — SELF-13).
## [P1-A가 SELF-13 견본 때문에 먼저 둔 최소 구현 — P1-C(로깅)가 이어받아 다듬는다. 같은 class_name을 새로 만들지 말 것(R-10)]

var entries: Array[Dictionary] = []


func write(level: int, category: StringName, message: String, data: Dictionary) -> void:
	entries.append({"level": level, "category": category, "message": message, "data": data.duplicate(true), "consumed": false})


## 조건에 맞는 아직 소비되지 않은 기록을 소비로 표시하고 그 수를 돌려준다. code = data["code"](없으면 무시).
func consume(level: int, category: StringName, code: StringName = &"") -> int:
	var n := 0
	for e: Dictionary in entries:
		if e["consumed"] or int(e["level"]) != level or StringName(e["category"]) != category:
			continue
		if code != &"" and StringName((e["data"] as Dictionary).get("code", &"")) != code:
			continue
		e["consumed"] = true
		n += 1
	return n


func unconsumed_errors() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e: Dictionary in entries:
		if not e["consumed"] and int(e["level"]) == BokoLog.Level.ERROR:
			out.append(e)
	return out


func clear() -> void:
	entries.clear()
