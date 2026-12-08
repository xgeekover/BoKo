class_name CosmeticDefinition
extends RefCounted
## 꾸미기 정의(DATA_MODEL §11.2 — Queen D-074 Q-P4-10). P4 = 정의 읽기 + 모듈 정의분 지급 기록, Core 카탈로그(cosmetics.json — 23종)·상점·장착 = P6.
## P4-A(단계 2) = from_dict·to_dict 실제 — 꼴만 본다(Core 자산 키 존재·아이콘 존재·키 완전성은 모듈 검증 G7·G9 — P4-M).
## WorldRegistry.get_cosmetic(P4-M)이 world.json cosmetics[] 원소를 이것으로 읽는다. unlock = RewardGrant.unlocked.cosmetics(RewardCalculator).

const SLOTS: Array[StringName] = [&"hat", &"outfit", &"body_color", &"accessory"]
const SOURCES: Array[StringName] = [&"shop", &"reward", &"achievement", &"default"]
const VISUAL_KINDS: Array[String] = ["procedural", "scene"]
const SOCKETS: Array[String] = ["head", "back", "hand_r", "face"]

var cosmetic_id: StringName = &""       # NsId(core. 또는 module)
var slot: StringName = &""              # SLOTS
var name_key: String = ""
var icon: String = ""                   # AssetRef
var visual: Dictionary = {}             # {kind: procedural|scene, key, color, socket} 원본
var price_coins: int = -1               # 게임 코인만(D-023). −1 = null(구매 불가 — 보상 전용)
var unlock: UnlockSpec = null           # 구매·장착 조건(null = 없음)
var source: StringName = &""            # SOURCES


## 실패 code: &"cosmetic_invalid"(args.field) | UnlockSpec.from_dict의 코드
static func from_dict(d: Dictionary) -> Result:
	var c := CosmeticDefinition.new()
	var id_v: Variant = d.get("cosmetic_id", null)
	if typeof(id_v) != TYPE_STRING or not Ids.is_ns_id(id_v):
		return _bad("cosmetic_id", "must be a NsId")
	c.cosmetic_id = StringName(id_v)
	var slot_v: Variant = d.get("slot", null)
	if typeof(slot_v) != TYPE_STRING or not SLOTS.has(StringName(slot_v)):
		return _bad("slot", "must be one of hat, outfit, body_color, accessory")
	c.slot = StringName(slot_v)
	var nk: Variant = d.get("name_key", null)
	if typeof(nk) != TYPE_STRING or not SchemaReader.is_loc_key(nk):
		return _bad("name_key", "must be a localization key")
	c.name_key = nk
	var icon_v: Variant = d.get("icon", null)
	if typeof(icon_v) != TYPE_STRING or (icon_v as String).is_empty():
		return _bad("icon", "must be an asset reference")
	c.icon = icon_v
	var vis_v: Variant = d.get("visual", null)
	if typeof(vis_v) != TYPE_DICTIONARY:
		return _bad("visual", "must be an object")
	var vis: Dictionary = vis_v
	if typeof(vis.get("kind", null)) != TYPE_STRING or not VISUAL_KINDS.has(vis["kind"]):
		return _bad("visual.kind", "must be procedural or scene")
	if typeof(vis.get("key", null)) != TYPE_STRING or (vis["key"] as String).is_empty():
		return _bad("visual.key", "must be an asset key or reference")
	var col: Variant = vis.get("color", null)
	if col != null and (typeof(col) != TYPE_STRING or not SchemaReader.is_color(col)):
		return _bad("visual.color", "must be a color or null")
	var sock: Variant = vis.get("socket", null)
	if sock != null and (typeof(sock) != TYPE_STRING or not SOCKETS.has(sock)):
		return _bad("visual.socket", "must be head, back, hand_r, face or null")
	c.visual = vis.duplicate(true)
	var price: Variant = d.get("price_coins", null)
	if price != null:
		if not Ids.is_json_int(price) or Ids.to_json_int(price) < 0:
			return _bad("price_coins", "must be an integer >= 0 or null")
		c.price_coins = Ids.to_json_int(price)
	var un: Variant = d.get("unlock", null)
	if un != null:
		if typeof(un) != TYPE_DICTIONARY:
			return _bad("unlock", "must be an UnlockSpec or null")
		var ur: Result = UnlockSpec.from_dict(un)
		if not ur.ok:
			return ur
		c.unlock = ur.value
	var src_v: Variant = d.get("source", null)
	if typeof(src_v) != TYPE_STRING or not SOURCES.has(StringName(src_v)):
		return _bad("source", "must be one of shop, reward, achievement, default")
	c.source = StringName(src_v)
	return Result.success(c)


func to_dict() -> Dictionary:
	return {"cosmetic_id": String(cosmetic_id), "slot": String(slot), "name_key": name_key, "icon": icon,
			"visual": visual.duplicate(true), "price_coins": null if price_coins < 0 else price_coins,
			"unlock": null if unlock == null else unlock.to_dict(), "source": String(source)}


static func _bad(field: String, message: String) -> Result:
	return Result.failure(BokoError.make(&"cosmetic_invalid", "%s %s" % [field, message], "", {"field": field}))
