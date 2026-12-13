class_name HubCollectible
extends RefCounted
## 허브 바람방울 하나(DATA_MODEL §8.2.2 HubCollectible — v0.7.15, Queen D-111 Q-PB-6·Q-PB-19) — P6-PR.
## WorldDefinition._parse_hub가 hub.collectibles[] 원소를 이것으로 읽는다 = 꼴 검사(MODULE_SYSTEM §3.4.11 표의 B 코드 — 새 코드 없음):
##   collectible_id 없음 = WORLD_MISSING_FIELD · NsId 아님 = ID_BAD_NSID · 남의 접두 = ID_FOREIGN_NAMESPACE
##   marker 없음 = WORLD_MISSING_FIELD · 경로 꼴 틀림 = WORLD_BAD_VALUE · coins 없음 = WORLD_MISSING_FIELD · 정수 아님 = WORLD_NOT_INTEGER ·
##   0~100 밖 = WORLD_BAD_VALUE · visible_when = UnlockSpec 공통 검사 · 모르는 키 = WORLD_UNKNOWN_FIELD 경고(x_ 제외).
## 모듈 안 NsId 중복·같은 월드 marker 중복(ID_DUPLICATE)·visible_when 대상 참조(REF_UNKNOWN_ID·REF_UNLOCK_TARGET_MISSING)·
## 씬 노드 존재·타입(REF_MARKER_MISSING·REF_MARKER_WRONG_TYPE — F)은 ModuleValidator가 본다.

const KEYS: Array[String] = ["collectible_id", "marker", "coins", "visible_when"]
const MAX_COUNT: int = 16                 # 배열 0~16(넘으면 WORLD_BAD_VALUE) — 월드마다 8개는 콘텐츠 규칙(GAME_DESIGN §7.9)
const COINS_MAX: int = 100
const MARKER_MAX_SEGMENTS: int = 4

var collectible_id: StringName = &""      # 이 모듈의 NsId — 저장 progress.worlds[id].hub_collectibles에 들어가는 값
var marker: String = ""                   # 허브 씬(entry_scene) 루트에서 본 노드 경로(`Bell01` · `WindBellSpots/B1`)
var coins: int = 0                        # 처음 주울 때 지갑에 더하는 코인(0~100)
var visible_when: Dictionary = {}         # UnlockSpec 원본 — {} = null(늘 보임)
var index: int = -1                       # hub.collectibles 안 자리(json_path `$.hub.collectibles[i]`)


## 허브 씬 루트에서 본 노드 경로: 마디 = 마커 이름 규칙 ^[A-Z][A-Za-z0-9]*$, `/`로 1~4마디. 앞 `/`·`..`·`.`·`%`는 마디 규칙에서 걸린다
static func is_marker_path(s: String) -> bool:
	if s.is_empty():
		return false
	var parts: PackedStringArray = s.split("/", true)
	if parts.size() > MARKER_MAX_SEGMENTS:
		return false
	for p: String in parts:
		if not SchemaReader.is_marker_name(p):
			return false
	return true


## 원소 하나(객체임은 부르는 쪽이 확인) → HubCollectible. 꼴 문제는 r에 적고, 읽을 수 있는 칸만 채운다(id·marker가 비면 쓰지 않는 원소)
static func parse(d: Dictionary, at: String, r: SchemaReader, module_id: String) -> HubCollectible:
	var c := HubCollectible.new()
	c.collectible_id = r.read_own_ns_id(d, "collectible_id", at, module_id)
	var mk: Variant = r.read_string(d, "marker", at, true)
	if mk != null:
		if is_marker_path(mk):
			c.marker = mk
		else:
			r.bad_value(SchemaReader.key_path(at, "marker"),
					"node path from the hub scene root: 1~%d segments ^[A-Z][A-Za-z0-9]*$ joined by /" % MARKER_MAX_SEGMENTS, mk)
	var co: Variant = r.read_int(d, "coins", at, true)
	if co != null:
		if int(co) < 0 or int(co) > COINS_MAX:
			r.bad_value(SchemaReader.key_path(at, "coins"), "integer 0..%d" % COINS_MAX, co)
		else:
			c.coins = int(co)
	var vw: Variant = r.read_object(d, "visible_when", at, false, true)
	if vw != null:
		c.visible_when = vw
		r.check_unlock_spec(vw, SchemaReader.key_path(at, "visible_when"))
	r.warn_unknown(d, KEYS, at)
	return c


func is_usable() -> bool:
	return collectible_id != &"" and not marker.is_empty()


func to_dict() -> Dictionary:
	return {"collectible_id": String(collectible_id), "marker": marker, "coins": coins,
			"visible_when": null if visible_when.is_empty() else visible_when.duplicate(true)}
