class_name NameArgs
extends RefCounted
## 설명 문장(실패·경고·검증·한 단계 판단)의 **이름 인수**를 아이가 읽는 이름으로 바꾼다(Queen Q-L1 — 단계 6, P3-J). 엔진은 인수에 내부 값
## (엔티티 종류 `gem`·엔티티 id·NPC id·변수 id `v1`·함수 id `f1`)을 넣는다 — 그대로 보이면 "gem"·"v1"이 화면에 나온다. 화면이 그리기 직전
## 이 함수 하나로 바꾼다(키 + 인수 원칙은 그대로 — 바뀐 값은 지금 언어의 이름 글):
##   · `item` = 메커닉 id(정본 — 목표·실패 문장 인수, 또는 스테이지 엔티티 id → 그 종류) → `core.mechanic.<id>.name`(보석·열쇠·소포 …)
##   · `npc` = 메커닉 id(npc)·엔티티 id → `core.mechanic.<id>.name`(친구), 그 값이 번역 키이거나 `<값>.name` 키가 있으면 그것, 아니면 친구
##   · `name` = 변수 id → 그 변수의 그림 이름(`core.var.preset_*` — 프로그램 variables.label) · 함수 id → `core.func.preset_*` ·
##     값이 번역 키면 그 키
## 모르는 값은 그대로 둔다(빈 글을 만들지 않는다). 이름 키는 Core 카탈로그(board·blocks — 엔진 소유)에 있는 것만 쓴다.

const NAME_ARGS: Array[String] = ["item", "npc", "name"]


## args의 이름 인수를 바꾼 사본(다른 인수는 그대로). program = 변수·함수 이름 표, stage = 스테이지 원본(엔티티 id → 종류)
static func localize(args: Dictionary, program: ProgramModel = null, stage: Dictionary = {}) -> Dictionary:
	var out: Dictionary = args.duplicate(true)
	for k: String in NAME_ARGS:
		if not out.has(k):
			continue
		var key: String = name_key(k, out[k], program, stage)
		if not key.is_empty():
			out[k] = String(TranslationServer.translate(key))
	return out


## 이름 인수 하나 → 그 이름의 번역 키("" = 바꿀 것 없음)
static func name_key(kind: String, value: Variant, program: ProgramModel = null, stage: Dictionary = {}) -> String:
	if value == null:
		return ""
	var v: String = str(value)
	if v.is_empty():
		return ""
	match kind:
		"item":
			var t: String = _entity_type(v, stage)
			var k: String = "core.mechanic.%s.name" % t
			return k if _known(k) else ""
		"npc":
			var nk: String = "core.mechanic.%s.name" % _entity_type(v, stage)   # 메커닉 id(정본 — npc) 또는 엔티티 id
			if _known(nk):
				return nk
			if _known(v):
				return v
			if _known(v + ".name"):
				return v + ".name"
			return "core.mechanic.npc.name"
		"name":
			if program != null:
				for d: VariableDecl in program.get_variables():
					if d.variable_id == v:
						if not d.label_key.is_empty():
							return d.label_key                  # 그림 이름(core.var.preset_*) 또는 스테이지 이름 키
						if not d.label.is_empty():
							return d.label                      # 사람이 붙인 이름(표시 전용 — 번역하면 그대로)
				var fk: String = BlockView.function_label(program, v)
				if not fk.is_empty():
					return fk
			return v if v.contains(".") and _known(v) else ""
	return ""


## 스테이지 엔티티 id면 그 종류, 아니면 값 그대로(이미 종류)
static func _entity_type(v: String, stage: Dictionary) -> String:
	var ents: Variant = stage.get("entities", [])
	if ents is Array:
		for e: Variant in ents:
			if e is Dictionary and String((e as Dictionary).get("id", "")) == v:
				return String((e as Dictionary).get("type", v))
	return v


## 지금 언어에 이 키의 문장이 있는가
static func _known(key: String) -> bool:
	return String(TranslationServer.translate(key)) != key
