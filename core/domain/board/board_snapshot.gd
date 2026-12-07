class_name BoardSnapshot
extends RefCounted
## 보드 상태 사진(DATA_MODEL §10.5). ProgramWorldPort·CommandPresenterPort 시그니처에 나온다. to_dict/from_dict·정규 직렬화 = P3 척추.
## 완전성 계약: 다음 동작을 정하는 보드 상태를 빠짐없이 담는다(AR3-020) — BoardSimulation에 동작에 영향을 주는 필드를 더하면 여기도 더한다.
## 메모리 꼴: actor = {cell: Vector2i, h: int, facing: String, inventory: {item: int}, resources: {res: int}},
##   entities = [{id, type, cell: Vector2i, state, collected: bool, received: [item]}], tick: int. to_dict는 Cell을 [x, z]로 바꾼다.

var actor: Dictionary = {}       # cell, h, facing, inventory, resources
var entities: Array = []         # [{id, type, cell, state, collected, received}]
var tick: int = 0


func to_dict() -> Dictionary:
	return {"actor": MsgCodec.to_json_value(actor), "entities": MsgCodec.to_json_value(entities), "tick": tick}


static func from_dict(d: Dictionary) -> Result:
	if typeof(d.get("actor", null)) != TYPE_DICTIONARY or typeof(d.get("entities", null)) != TYPE_ARRAY \
			or not Ids.is_json_int(d.get("tick", null)):
		return Result.failure_code(&"bad_value", "BoardSnapshot needs actor(object), entities(array), tick(int)", "",
				{"field": "actor|entities|tick"})
	var s := BoardSnapshot.new()
	var a: Dictionary = MsgCodec.from_json_value(d["actor"])
	if a.has("cell"):
		var c: Variant = MsgCodec.cell_from_json(a["cell"])
		if c != null:
			a["cell"] = c
	s.actor = a
	for item: Variant in (d["entities"] as Array):
		if typeof(item) != TYPE_DICTIONARY:
			return Result.failure_code(&"bad_value", "BoardSnapshot.entities must hold objects", "", {"field": "entities"})
		var e: Dictionary = MsgCodec.from_json_value(item)
		if e.has("cell"):
			var ec: Variant = MsgCodec.cell_from_json(e["cell"])
			if ec != null:
				e["cell"] = ec
		s.entities.append(e)
	s.tick = Ids.to_json_int(d["tick"])
	return Result.success(s)


## 정규 직렬화(키 정렬·정수 그대로) — 두 스냅숏의 같음 = 이 문자열의 같음(DATA_MODEL §10 비교 규칙)
func canonical_string() -> String:
	return MsgCodec.canonical(to_dict())


## 무한 반복 감지 열쇠의 보드 부분(DATA_MODEL §6.3 TP-7, ARCHITECTURE §5.2 v0.5 정의): to_dict()에서 tick만 tick mod L로 바꾼
## 정규 직렬화 — 별도 직렬화를 만들지 않는다. cycle_lcm = TimedPlatformRule.cycle_lcm(stage)(구름 발판이 없으면 1).
## BoardSimulation.state_key()는 이것을 그대로 돌려준다.
func state_key(cycle_lcm: int) -> String:
	var d: Dictionary = to_dict()
	d["tick"] = posmod(tick, maxi(1, cycle_lcm))
	return MsgCodec.canonical(d)
