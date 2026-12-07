class_name MechanicDefinition
extends RefCounted
## 메커닉 정의(`boko.mechanics` 원소, DATA_MODEL §6.2) — P3-B. CycleSpec(§6.2 D-031)은 DATA_MODEL §14대로 같은 파일 안 클래스다
## (밖에서는 `MechanicDefinition.CycleSpec`). 하위 구조(MechanicProps·Interaction·OnEnter·Collect·Link)는 정본에 클래스 이름이 없어
## 원본 Dictionary로 두되, from_dict가 꼴·값을 검사한다(아래 규칙 MD-1~MD-12 — 위반 = `mechanic_def_invalid`, args {mechanic_id, rule}).
## 값의 **의미**는 BoardSimulation이 구현한다(CODING_ENGINE §8). 카탈로그 전체 규칙(교차 참조·중복)은 MechanicRegistry.register_catalog.
##
## MD-1 mechanic_id = CoreId · MD-2 kind ∈ {tile, entity} · MD-3 name_key = core.* LocKey · MD-4 since_core = SemVer ·
## MD-5 tile → properties 필수·states 없음 / entity → allowed_tiles 1개 이상 · MD-6 states 유일, 있으면 default_state ∈ states ·
## MD-7 properties·properties_by_state 값 = MechanicProps(키 ⊆ PROP_KEYS, 타입·hazard 값), properties_by_state 키 ⊆ states ·
## MD-8 params = [{name, type ∈ PARAM_TYPES, …}] 이름 유일 · MD-9 interaction {reach ∈ here|front, rules: [InteractionRule]} ·
## MD-10 on_enter {effect ∈ convey|add_resource|none} · collect {mode ∈ interact|enter, item, to ∈ inventory|resource} ·
## MD-11 link의 state_when_on/off ∈ states · MD-12 cycle → states = {state_on, state_off} 정확히 2개, 세 파라미터가 int params에 있음,
## interaction·link·collect·on_enter 없음(DATA_MODEL §6.2 cycle 행) · visual_key = LocKey 꼴(자산 키 — core.visual.*).

## DATA_MODEL §6.2 CycleSpec — 틱 t의 상태 = ((t + phase) mod period) < on 이면 state_on, 아니면 state_off
class CycleSpec:
	extends RefCounted
	var period_param: String = ""
	var on_param: String = ""
	var phase_param: String = ""
	var state_on: StringName = &""
	var state_off: StringName = &""

	func to_dict() -> Dictionary:
		return {"period_param": period_param, "on_param": on_param, "phase_param": phase_param,
				"state_on": String(state_on), "state_off": String(state_off)}

	## (보조 — P3-I 단계 6, R-α A11) 엔티티 params(메커닉 기본값 위에 배치 값) → TimedPlatformRule 입력 {period, solid_ticks, phase}
	## (TP-8 대응 — 이 정의의 *_param 이름으로 읽는다). BoardSimulation과 StageSession(한 단계 "다음 박자" 예고)이 같이 쓴다
	func rule_params(params: Dictionary) -> Dictionary:
		return {"period": params.get(period_param, 0), "solid_ticks": params.get(on_param, 0), "phase": params.get(phase_param, 0)}


const KINDS: Array[StringName] = [&"tile", &"entity"]
## MechanicProps 키와 기본값(DATA_MODEL §6.2 — 빠진 키는 이 값)
const PROP_DEFAULTS: Dictionary = {"passable": true, "hazard": "none", "sense_blocked": false, "sense_item": false,
		"sense_goal": false}
const HAZARDS: Array[String] = ["none", "fall", "water"]
## 메커닉 파라미터 타입 — InputParam(§4.4)의 int·bool·enum·text + 배치 파라미터용(N-B02): entity_list(같은 스테이지 엔티티 id 목록)·
## item_list(아이템 이름 목록 — values 안)·ns_id·loc_key
const PARAM_TYPES: Array[String] = ["int", "bool", "enum", "text", "entity_list", "item_list", "ns_id", "loc_key"]
const RULE_KEYS: Array[String] = ["when_state", "requires_param", "requires_inventory", "consume_inventory", "give_inventory",
		"set_state", "toggle_state", "deliver", "speak_key_param", "event"]
const ON_ENTER_EFFECTS: Array[String] = ["convey", "add_resource", "none"]
const COLLECT_MODES: Array[String] = ["interact", "enter"]
const COLLECT_TO: Array[String] = ["inventory", "resource"]
const KNOWN_KEYS: Array[String] = ["mechanic_id", "kind", "name_key", "since_core", "properties", "states", "default_state",
		"properties_by_state", "params", "interaction", "on_enter", "collect", "link", "cycle", "allowed_tiles",
		"counts_for_goals", "visual_key"]

var mechanic_id: StringName = &""
var kind: StringName = &""                     # &"tile" | &"entity"
var name_key: String = ""
var since_core: SemVer = null
var properties: Dictionary = {}                # MechanicProps
var states: Array[StringName] = []
var default_state: StringName = &""
var properties_by_state: Dictionary = {}       # state → MechanicProps
var params: Array = []                         # InputParam 형식(DATA_MODEL §4.4, accepts_expression 없음) 원본
var interaction: Variant = null                # Interaction 원본(Dictionary) 또는 null
var on_enter: Variant = null                   # OnEnter 원본 또는 null
var collect: Variant = null                    # Collect 원본 또는 null
var link: Variant = null                       # Link 원본 또는 null
var cycle: CycleSpec = null
var allowed_tiles: Array[StringName] = []
var counts_for_goals: Array[StringName] = []
var visual_key: String = ""


static func from_dict(d: Dictionary) -> Result:
	var mid: Variant = d.get("mechanic_id", null)
	var id_s: String = String(mid) if typeof(mid) == TYPE_STRING else ""
	if not Ids.is_core_id(id_s):
		return _bad(id_s, "MD-1", "mechanic_id must be a CoreId")
	var m := MechanicDefinition.new()
	m.mechanic_id = StringName(id_s)
	for k: Variant in d.keys():
		if not KNOWN_KEYS.has(String(k)):
			return _bad(id_s, "MD-1", "unknown field %s" % String(k))
	var kd: Variant = d.get("kind", null)
	if typeof(kd) != TYPE_STRING or not KINDS.has(StringName(kd)):
		return _bad(id_s, "MD-2", "kind must be tile or entity")
	m.kind = StringName(kd)
	var nk: Variant = d.get("name_key", null)
	if typeof(nk) != TYPE_STRING or not LocKey.is_valid(nk) or LocKey.namespace_of(nk) != "core":
		return _bad(id_s, "MD-3", "name_key must be a core.* key")
	m.name_key = nk
	var sc: Variant = d.get("since_core", null)
	m.since_core = SemVer.parse(sc) if typeof(sc) == TYPE_STRING else null
	if m.since_core == null:
		return _bad(id_s, "MD-4", "since_core must be a SemVer")
	var vk: Variant = d.get("visual_key", null)
	if typeof(vk) != TYPE_STRING or not LocKey.is_valid(vk):
		return _bad(id_s, "MD-12", "visual_key must be a core asset key")
	m.visual_key = vk
	# states · default_state (MD-6)
	var sv: Variant = d.get("states", [])
	if typeof(sv) != TYPE_ARRAY:
		return _bad(id_s, "MD-6", "states must be an array")
	for s: Variant in (sv as Array):
		if typeof(s) != TYPE_STRING or String(s).is_empty() or m.states.has(StringName(s)):
			return _bad(id_s, "MD-6", "states must be unique non-empty strings")
		m.states.append(StringName(s))
	if not m.states.is_empty():
		var ds: Variant = d.get("default_state", null)
		if typeof(ds) != TYPE_STRING or not m.states.has(StringName(ds)):
			return _bad(id_s, "MD-6", "default_state must be one of states")
		m.default_state = StringName(ds)
	elif d.has("default_state"):
		return _bad(id_s, "MD-6", "default_state without states")
	# properties (MD-5·MD-7)
	var pv: Variant = d.get("properties", null)
	if pv != null:
		var perr: String = _props_error(pv)
		if not perr.is_empty():
			return _bad(id_s, "MD-7", "properties: " + perr)
		m.properties = (pv as Dictionary).duplicate(true)
	if m.kind == &"tile":
		if pv == null:
			return _bad(id_s, "MD-5", "a tile needs properties")
		if not m.states.is_empty():
			return _bad(id_s, "MD-5", "a tile has no states")
	var pbs: Variant = d.get("properties_by_state", {})
	if typeof(pbs) != TYPE_DICTIONARY:
		return _bad(id_s, "MD-7", "properties_by_state must be an object")
	for st: Variant in (pbs as Dictionary).keys():
		if not m.states.has(StringName(String(st))):
			return _bad(id_s, "MD-7", "properties_by_state key %s is not a state" % String(st))
		var serr: String = _props_error((pbs as Dictionary)[st])
		if not serr.is_empty():
			return _bad(id_s, "MD-7", "properties_by_state.%s: %s" % [String(st), serr])
		m.properties_by_state[StringName(String(st))] = ((pbs as Dictionary)[st] as Dictionary).duplicate(true)
	# params (MD-8)
	var prv: Variant = d.get("params", [])
	if typeof(prv) != TYPE_ARRAY:
		return _bad(id_s, "MD-8", "params must be an array")
	var seen_params: Dictionary = {}
	for p: Variant in (prv as Array):
		if typeof(p) != TYPE_DICTIONARY:
			return _bad(id_s, "MD-8", "params must hold objects")
		var pn: Variant = (p as Dictionary).get("name", null)
		var pt: Variant = (p as Dictionary).get("type", null)
		if typeof(pn) != TYPE_STRING or not Ids.is_core_id(pn) or seen_params.has(pn):
			return _bad(id_s, "MD-8", "param names must be unique CoreIds")
		if typeof(pt) != TYPE_STRING or not PARAM_TYPES.has(String(pt)):
			return _bad(id_s, "MD-8", "param %s has an unknown type" % String(pn))
		if (pt == "enum" or pt == "item_list") and typeof((p as Dictionary).get("values", null)) != TYPE_ARRAY:
			return _bad(id_s, "MD-8", "param %s needs values" % String(pn))
		seen_params[pn] = String(pt)
		m.params.append((p as Dictionary).duplicate(true))
	# kind별 (MD-5)
	if m.kind == &"entity":
		var at: Variant = d.get("allowed_tiles", null)
		if typeof(at) != TYPE_ARRAY or (at as Array).is_empty():
			return _bad(id_s, "MD-5", "an entity needs allowed_tiles")
		for t: Variant in (at as Array):
			if typeof(t) != TYPE_STRING or not Ids.is_core_id(t):
				return _bad(id_s, "MD-5", "allowed_tiles must hold tile ids")
			m.allowed_tiles.append(StringName(t))
	elif d.has("allowed_tiles") or d.has("interaction") or d.has("collect") or d.has("on_enter") or d.has("link") \
			or d.has("cycle"):
		return _bad(id_s, "MD-5", "a tile has no entity behaviour")
	var cg: Variant = d.get("counts_for_goals", [])
	if typeof(cg) != TYPE_ARRAY:
		return _bad(id_s, "MD-5", "counts_for_goals must be an array")
	for g: Variant in (cg as Array):
		if typeof(g) != TYPE_STRING:
			return _bad(id_s, "MD-5", "counts_for_goals must hold goal types")
		m.counts_for_goals.append(StringName(g))
	# interaction (MD-9)
	var iv: Variant = d.get("interaction", null)
	if iv != null:
		var ierr: String = _interaction_error(iv, m.states, seen_params)
		if not ierr.is_empty():
			return _bad(id_s, "MD-9", ierr)
		m.interaction = (iv as Dictionary).duplicate(true)
	# on_enter · collect (MD-10)
	var ov: Variant = d.get("on_enter", null)
	if ov != null:
		if typeof(ov) != TYPE_DICTIONARY or not ON_ENTER_EFFECTS.has(String((ov as Dictionary).get("effect", ""))):
			return _bad(id_s, "MD-10", "on_enter.effect must be convey, add_resource or none")
		var ows: Variant = (ov as Dictionary).get("when_state", null)
		if ows != null and not m.states.has(StringName(String(ows))):
			return _bad(id_s, "MD-10", "on_enter.when_state must be a state")
		if (ov as Dictionary)["effect"] == "convey" and not seen_params.has((ov as Dictionary).get("direction_param", "")):
			return _bad(id_s, "MD-10", "on_enter convey needs direction_param")
		m.on_enter = (ov as Dictionary).duplicate(true)
	var cv: Variant = d.get("collect", null)
	if cv != null:
		if typeof(cv) != TYPE_DICTIONARY or not COLLECT_MODES.has(String((cv as Dictionary).get("mode", ""))) \
				or not COLLECT_TO.has(String((cv as Dictionary).get("to", ""))) \
				or typeof((cv as Dictionary).get("item", null)) != TYPE_STRING:
			return _bad(id_s, "MD-10", "collect needs mode (interact|enter), item and to (inventory|resource)")
		var ap: Variant = (cv as Dictionary).get("amount_param", null)
		if ap != null and not seen_params.has(ap):
			return _bad(id_s, "MD-10", "collect.amount_param must name a param")
		m.collect = (cv as Dictionary).duplicate(true)
	# link (MD-11)
	var lv: Variant = d.get("link", null)
	if lv != null:
		if typeof(lv) != TYPE_DICTIONARY:
			return _bad(id_s, "MD-11", "link must be an object")
		for key: String in ["state_when_on", "state_when_off"]:
			var ls: Variant = (lv as Dictionary).get(key, null)
			if ls != null and not m.states.has(StringName(String(ls))):
				return _bad(id_s, "MD-11", "link.%s must be a state" % key)
		if bool((lv as Dictionary).get("accepts_links", false)) and \
				((lv as Dictionary).get("state_when_on", null) == null or (lv as Dictionary).get("state_when_off", null) == null):
			return _bad(id_s, "MD-11", "accepts_links needs state_when_on and state_when_off")
		m.link = (lv as Dictionary).duplicate(true)
	# cycle (MD-12)
	var cyv: Variant = d.get("cycle", null)
	if cyv != null:
		if typeof(cyv) != TYPE_DICTIONARY:
			return _bad(id_s, "MD-12", "cycle must be an object")
		var cyd: Dictionary = cyv
		var spec := CycleSpec.new()
		spec.period_param = String(cyd.get("period_param", ""))
		spec.on_param = String(cyd.get("on_param", ""))
		spec.phase_param = String(cyd.get("phase_param", ""))
		spec.state_on = StringName(String(cyd.get("state_on", "")))
		spec.state_off = StringName(String(cyd.get("state_off", "")))
		for pname: String in [spec.period_param, spec.on_param, spec.phase_param]:
			if seen_params.get(pname, "") != "int":
				return _bad(id_s, "MD-12", "cycle parameter %s must be an int param" % pname)
		if m.states.size() != 2 or not m.states.has(spec.state_on) or not m.states.has(spec.state_off) \
				or spec.state_on == spec.state_off:
			return _bad(id_s, "MD-12", "cycle needs exactly the two states state_on and state_off")
		if m.interaction != null or m.link != null or m.collect != null or m.on_enter != null:
			return _bad(id_s, "MD-12", "cycle cannot be combined with interaction, link, collect or on_enter")
		m.cycle = spec
	return Result.success(m)


## 정규 사전(DATA_MODEL §6.2 꼴 — 비었거나 null인 선택 필드는 뺀다). from_dict(to_dict()) 왕복
func to_dict() -> Dictionary:
	var d: Dictionary = {"mechanic_id": String(mechanic_id), "kind": String(kind), "name_key": name_key,
			"since_core": str(since_core) if since_core != null else "", "visual_key": visual_key}
	if not properties.is_empty() or kind == &"tile":
		d["properties"] = properties.duplicate(true)
	if not states.is_empty():
		d["states"] = MsgCodec.to_json_value(states)
		d["default_state"] = String(default_state)
	if not properties_by_state.is_empty():
		d["properties_by_state"] = MsgCodec.to_json_value(properties_by_state)
	if not params.is_empty():
		d["params"] = params.duplicate(true)
	for pair: Array in [["interaction", interaction], ["on_enter", on_enter], ["collect", collect], ["link", link]]:
		if pair[1] != null:
			d[pair[0]] = (pair[1] as Dictionary).duplicate(true)
	if cycle != null:
		d["cycle"] = cycle.to_dict()
	if not allowed_tiles.is_empty():
		d["allowed_tiles"] = MsgCodec.to_json_value(allowed_tiles)
	if not counts_for_goals.is_empty():
		d["counts_for_goals"] = MsgCodec.to_json_value(counts_for_goals)
	return d


## 파라미터 기본값 사전(name → default). 스테이지 배치 params는 이것 위에 덮어쓴다(BoardSimulation.from_stage)
func param_defaults() -> Dictionary:
	var out: Dictionary = {}
	for p: Variant in params:
		var pd: Dictionary = p
		if pd.has("default"):
			out[String(pd["name"])] = MsgCodec.from_json_value(pd["default"])
	return out


func has_param(param_name: String) -> bool:
	for p: Variant in params:
		if String((p as Dictionary).get("name", "")) == param_name:
			return true
	return false


## 그 상태의 속성(MechanicProps 일부 — properties 위에 properties_by_state[state]). 타일 속성 위에 덮어쓰는 것은 호출자
func props_for_state(state: StringName) -> Dictionary:
	var out: Dictionary = properties.duplicate()
	if properties_by_state.has(state):
		out.merge(properties_by_state[state], true)
	return out


static func _props_error(v: Variant) -> String:
	if typeof(v) != TYPE_DICTIONARY:
		return "must be an object"
	for k: Variant in (v as Dictionary).keys():
		var key: String = String(k)
		if not PROP_DEFAULTS.has(key):
			return "unknown property " + key
		var val: Variant = (v as Dictionary)[k]
		if key == "hazard":
			if typeof(val) != TYPE_STRING or not HAZARDS.has(String(val)):
				return "hazard must be none, fall or water"
		elif typeof(val) != TYPE_BOOL:
			return key + " must be a bool"
	return ""


static func _interaction_error(v: Variant, p_states: Array[StringName], param_types: Dictionary) -> String:
	if typeof(v) != TYPE_DICTIONARY:
		return "interaction must be an object"
	var iv: Dictionary = v
	if not ["here", "front"].has(String(iv.get("reach", ""))):
		return "interaction.reach must be here or front"
	if typeof(iv.get("rules", null)) != TYPE_ARRAY:
		return "interaction.rules must be an array"
	for r: Variant in (iv["rules"] as Array):
		if typeof(r) != TYPE_DICTIONARY:
			return "interaction.rules must hold objects"
		for k: Variant in (r as Dictionary).keys():
			if not RULE_KEYS.has(String(k)):
				return "unknown interaction rule field " + String(k)
		for sk: String in ["when_state", "set_state"]:
			var sv: Variant = (r as Dictionary).get(sk, null)
			if sv != null and not p_states.has(StringName(String(sv))):
				return "rule %s must be a state" % sk
		var rp: Variant = (r as Dictionary).get("requires_param", {})
		if typeof(rp) != TYPE_DICTIONARY:
			return "requires_param must be an object"
		for pk: Variant in (rp as Dictionary).keys():
			if not param_types.has(String(pk)):
				return "requires_param names an unknown param " + String(pk)
		var skp: Variant = (r as Dictionary).get("speak_key_param", null)
		if skp != null and not param_types.has(String(skp)):
			return "speak_key_param must name a param"
		if bool((r as Dictionary).get("toggle_state", false)) and p_states.size() != 2:
			return "toggle_state needs exactly two states"
	return ""


static func _bad(id_s: String, rule: String, message: String) -> Result:
	return Result.failure_code(&"mechanic_def_invalid", "mechanic %s: %s" % [id_s, message], "",
			{"mechanic_id": id_s, "rule": rule})
