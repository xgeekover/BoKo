class_name LoadoutResolver
extends RefCounted
## (P6-CS — Q-PB-15 "loadout_resolver 하나") 장착 꼴 → 리그 꾸미기 입력. 허브(탐험 보코)·퍼즐(보드 보코)·보코 상태(미리보기)가 **같은 함수**로
## 보코를 입힌다(ARCHITECTURE §5.14.10 PS-8 — 장착 반영 = ProgressionService.get_loadout() 하나).
## get_loadout() = slot → CosmeticDefinition | null(빈 칸 = 그 칸 기본 정의 — 모자 core.cos_hat_explorer · 몸 색 core.cos_color_coral).
## CharacterRig.apply_cosmetics(loadout)는 slot → **visual 사전**(DATA_MODEL §11.2 {kind, key, color, socket})을 받는다 — 정의 객체를 그대로 넘기면
## 리그가 읽지 못한다(ProceduralRig._visual_of는 사전만 본다). 그래서 이 도우미가 정의 → visual 복사본으로 바꾼다. null 칸은 넣지 않는다(리그 기본).
## describe(rig) = 리그에 지금 보이는 꾸미기(시험·진단 — IT-SL-13이 허브·퍼즐·다시 조립 뒤를 같은 꼴로 비교한다).

const SLOTS: Array[StringName] = [&"hat", &"outfit", &"body_color", &"accessory"]
const BODY_COLOR_KEY: String = "body_color"
## 리그가 꾸미기 노드에 붙이는 이름(ProceduralRig.apply_cosmetics — "Cosmetic_<slot>")
const NODE_PREFIX: String = "Cosmetic_"


## 장착 꼴(slot → CosmeticDefinition | null) → apply_cosmetics 입력(slot → visual 사전 복사본). 정의가 없거나 visual이 빈 칸은 빠진다
static func visuals_of(loadout: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for slot: StringName in SLOTS:
		var def: CosmeticDefinition = loadout.get(slot, null) as CosmeticDefinition
		if def != null and not def.visual.is_empty():
			out[slot] = def.visual.duplicate(true)
	return out


## 지금 진행의 장착 꼴 → apply_cosmetics 입력(진행이 없으면 {} = 리그 기본 모습)
static func visuals(progression: ProgressionService) -> Dictionary:
	if progression == null:
		return {}
	return visuals_of(progression.get_loadout())


## 리그에 지금 장착을 입힌다(허브·퍼즐·미리보기 공용 한 줄). 입혔으면 true
static func apply(rig: CharacterRig, progression: ProgressionService) -> bool:
	if rig == null or progression == null:
		return false
	rig.apply_cosmetics(visuals(progression))
	return true


## 리그에 지금 보이는 꾸미기(시험·진단): {"<slot>": {"attach": 붙은 자리 노드 이름, "faces": 메시 면 수} (그 칸 노드가 있을 때만),
## "body_color": 몸 색 html(리그가 get_body_color를 내면)}. 꾸미기 노드는 리그가 붙이는 이름 "Cosmetic_<slot>"으로 찾는다(구현 클래스 이름을 모른다)
static func describe(rig: Node) -> Dictionary:
	var out: Dictionary = {}
	if rig == null:
		return out
	for slot: StringName in SLOTS:
		var n: MeshInstance3D = rig.find_child(NODE_PREFIX + String(slot), true, false) as MeshInstance3D
		if n == null:
			continue
		var faces: int = int(n.mesh.get_faces().size() / 3.0) if n.mesh != null else 0
		out[String(slot)] = {"attach": String(n.get_parent().name) if n.get_parent() != null else "", "faces": faces}
	if rig.has_method(&"get_body_color"):
		out[BODY_COLOR_KEY] = (rig.call(&"get_body_color") as Color).to_html(false)
	return out
