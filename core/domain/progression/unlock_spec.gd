class_name UnlockSpec
extends RefCounted
## 잠금 해제 조건 묶음(DATA_MODEL §8.4) — 월드·스테이지·미션·꾸미기·허브 소품(StateProp.visible_when) 공용. requires가 비면 항상 열림.
## P4 단계 1(P4-S 척추) = from_dict·to_dict 실제(꼴 = SchemaReader.check_unlock_spec과 같은 규칙: mode 기본 all, requires 필수 배열).
## 평가 = UnlockEvaluator(P4-A). 모듈 문서 클래스는 원본 Dictionary를 보관한다(WorldDefinition.unlock·StageDefinition.unlock·
## MissionDefinition.unlock) — 읽는 쪽이 from_dict로 바꾼다. "unlock 없음"(null·{})은 from_dict 대상이 아니다(그 자리의 기본 규칙).

const MODES: Array[StringName] = [&"all", &"any"]

var mode: StringName = &"all"                 # &"all" | &"any"
var requires: Array[UnlockCondition] = []     # 비면 항상 열림


## 실패 code: &"unlock_spec_invalid"(args.field) | UnlockCondition.from_dict의 &"unlock_condition_invalid"(args.index 더함)
static func from_dict(d: Dictionary) -> Result:
	var m_v: Variant = d.get("mode", "all")
	if typeof(m_v) != TYPE_STRING or not MODES.has(StringName(m_v)):
		return Result.failure(BokoError.make(&"unlock_spec_invalid", "mode must be all or any", "", {"field": "mode"}))
	var r_v: Variant = d.get("requires", null)
	if typeof(r_v) != TYPE_ARRAY:
		return Result.failure(BokoError.make(&"unlock_spec_invalid", "requires must be an array", "", {"field": "requires"}))
	var s := UnlockSpec.new()
	s.mode = StringName(m_v)
	var src: Array = r_v
	for i: int in range(src.size()):
		if typeof(src[i]) != TYPE_DICTIONARY:
			return Result.failure(BokoError.make(&"unlock_spec_invalid", "requires[%d] must be an object" % i, "",
					{"field": "requires", "index": i}))
		var cr: Result = UnlockCondition.from_dict(src[i])
		if not cr.ok:
			var e: BokoError = cr.error
			e.args["index"] = i
			return Result.failure(e)
		s.requires.append(cr.value)
	return Result.success(s)


func to_dict() -> Dictionary:
	var req: Array = []
	for c: UnlockCondition in requires:
		req.append(c.to_dict())
	return {"mode": String(mode), "requires": req}


## 공개 보조(정본에 없는 이름 — 단계 1 기록 요청): "언제나 열림" 꼴인가(requires 비었음, 또는 조건이 모두 always — any면 always 하나로 충분).
## SchemaReader.is_always_open(원본 Dictionary)과 같은 규칙
func is_always_open() -> bool:
	if requires.is_empty():
		return true
	var n_always: int = 0
	for c: UnlockCondition in requires:
		if c.type == &"always":
			n_always += 1
	return n_always == requires.size() or (mode == &"any" and n_always > 0)
