class_name MemoryLogSink
extends LogSinkPort
## [테스트 대역 — tests/support 전용] 기록 전용 로그 싱크(ARCHITECTURE §4.5·§8, TEST_PLAN DT-12, ADR-0028 개정).
## test 프로필의 유일한 ERROR 경로 — push_error를 부르지 않는다. 의도된 오류는 테스트가 consume()으로 "소비"하고,
## after_test에서 unconsumed_errors()가 비어 있지 않으면 실패한다(예상 밖 오류를 놓치지 않게 — SELF-13).
## [P1-A가 SELF-13 견본 때문에 먼저 둔 최소 구현을 P1-C가 이어받음 — 기존 API(entries·consume·unconsumed_errors·clear) 유지]
## 기록 꼴: {"level": int, "category": StringName, "message": String, "data": Dictionary(깊은 복사), "consumed": bool}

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


## 메시지에 글자가 들어 있는 기록을 소비한다(code가 없는 기록용).
func consume_message(level: int, category: StringName, contains: String) -> int:
	var n := 0
	for e: Dictionary in entries:
		if e["consumed"] or int(e["level"]) != level or StringName(e["category"]) != category:
			continue
		if not String(e["message"]).contains(contains):
			continue
		e["consumed"] = true
		n += 1
	return n


## 소비 여부와 상관없이 수를 센다. category = &""면 모든 범주.
func count(level: int, category: StringName = &"") -> int:
	var n := 0
	for e: Dictionary in entries:
		if int(e["level"]) == level and (category == &"" or StringName(e["category"]) == category):
			n += 1
	return n


## 조건에 맞는 기록(소비 여부 무관, 복사 아님 — 읽기만).
func find(level: int, category: StringName, code: StringName = &"") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e: Dictionary in entries:
		if int(e["level"]) != level or StringName(e["category"]) != category:
			continue
		if code != &"" and StringName((e["data"] as Dictionary).get("code", &"")) != code:
			continue
		out.append(e)
	return out


func unconsumed_errors() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e: Dictionary in entries:
		if not e["consumed"] and int(e["level"]) == BokoLog.Level.ERROR:
			out.append(e)
	return out


## 모든 ERROR를 소비한다(오류 경로만 시험하는 테스트가 개수를 따로 단언한 뒤 정리용) — 소비한 수.
func consume_all_errors() -> int:
	var n := 0
	for e: Dictionary in entries:
		if not e["consumed"] and int(e["level"]) == BokoLog.Level.ERROR:
			e["consumed"] = true
			n += 1
	return n


func clear() -> void:
	entries.clear()
