class_name RigFactory
extends RefCounted
## 리그 구현 고르기(ADR-0010 결정 5, ARCHITECTURE §9.2): `core.rig.*` 자산 키 → asset_keys의 source → 등록된 구현.
## 소비 코드(PlayerController·ActorView)는 `create(rig_id, cosmetics) -> CharacterRig`만 부르고 구현 클래스를 모른다.
## 구현을 바꾸는 길은 둘: ① 데이터 — asset_keys.json에서 키의 source를 바꾼다 ② 코드 — register_builder(source, 만들기 함수)로
## 새 구현(예: 향후 GltfCharacterRig, source = "res://…glb")을 등록한다. 어느 쪽이든 소비 코드는 그대로다(리그 교체 시험).
## 키 해석은 주입받는다: from_assets(AssetLoaderPort — ResourceManager.resolve, RM-5) 또는 from_key_table(AssetKeyTable).
## 자산 키 표를 실제로 읽어 넣는 조립(CompositionRoot)은 단계 2(P2-D).

## 모르는 키·모르는 source일 때 쓰는 대체 구현(게임은 계속 — BokoLog 경고 1줄, ADR-0028)
const FALLBACK_SOURCE: String = "procedural:npc_basic"
## (P4-W) 겉모습 표에 없는 NPC의 리그 키(create_npc)
const NPC_RIG_KEY: StringName = &"core.rig.npc_basic"

var _resolve: Callable          # (key: String) -> String(source)
var _library: ProceduralAssetLibrary
var _builders: Dictionary = {}  # source(String) → Callable() -> CharacterRig
var _logger: BokoLog = null     # 경고(범주 &"scene") — 없으면 last_warning에만
var _npc_looks: Dictionary = {}  # (P4-W) npc_id(String) → {"rig": String, "appearance": Dictionary}
var last_warning: String = ""


func _init(resolve_source: Callable, library: ProceduralAssetLibrary = null, logger: BokoLog = null) -> void:
	_resolve = resolve_source
	_library = library if library != null else ProceduralAssetLibrary.new()
	_logger = logger
	register_builder("procedural:boko", _make_boko)
	for gen: StringName in ProceduralAssetLibrary.RIG_SOURCES:
		var g: String = String(gen)
		if g.begins_with("npc_"):
			register_builder("procedural:" + g, _make_npc.bind(StringName(g.substr(4))))


## ResourceManager(AssetLoaderPort.resolve — Core 자산 키 → "procedural:<key>" | res://)로 키를 푼다
static func from_assets(assets: AssetLoaderPort, library: ProceduralAssetLibrary = null, logger: BokoLog = null) -> RigFactory:
	return RigFactory.new(func(key: String) -> String: return assets.resolve(key, "") if assets != null else "", library, logger)


## 자산 키 표(domain 값 객체)로 키를 푼다 — 미리보기·테스트·도구용
static func from_key_table(table: AssetKeyTable, library: ProceduralAssetLibrary = null, logger: BokoLog = null) -> RigFactory:
	return RigFactory.new(func(key: String) -> String: return table.get_source(key) if table != null else "", library, logger)


func library() -> ProceduralAssetLibrary:
	return _library


## 리그 구현 교체점: source 문자열(asset_keys의 source 값)에 만들기 함수(인수 없음, CharacterRig 반환)를 건다. 같은 source면 바꿔 낀다
func register_builder(source: String, builder: Callable) -> void:
	_builders[source] = builder


func has_builder(source: String) -> bool:
	return _builders.has(source)


func resolve_source(key: String) -> String:
	if not _resolve.is_valid():
		return ""
	return String(_resolve.call(key))


## rig_id(`core.rig.*`)로 리그를 만들고 꾸미기를 입힌다(CharacterRig.apply_cosmetics). 언제나 리그를 돌려준다(모르면 대체 + 경고)
func create(rig_id: StringName, cosmetics: Dictionary = {}) -> CharacterRig:
	last_warning = ""
	var source: String = resolve_source(String(rig_id))
	if not _builders.has(source):
		_warn("unknown rig '%s' (source '%s') — fallback %s" % [rig_id, source, FALLBACK_SOURCE], &"rig_unknown_key")
		source = FALLBACK_SOURCE
	var builder: Callable = _builders[source]
	var rig: CharacterRig = builder.call()
	if rig == null:
		_warn("builder for '%s' returned null — fallback %s" % [source, FALLBACK_SOURCE], &"rig_builder_null")
		rig = _make_npc(&"basic")
	if rig is ProceduralRig:
		# 팩토리 메서드가 아니라 해석 람다 자체를 넘긴다 — 팩토리가 먼저 해제돼도 리그의 꾸미기 해석은 산다
		(rig as ProceduralRig).configure(_library, _resolve, _logger)
	rig.apply_cosmetics(cosmetics)
	return rig


## (P4-W) 월드 NPC 겉모습 표(world.json `npcs[]` — DATA_MODEL §8.3 rig·appearance)를 건다 — 퍼즐 보드 NPC(EntityView)·허브 NPC가
## npc_id 하나로 같은 겉모습을 만든다(create_npc). 표를 거는 쪽 = 그 월드를 아는 화면(PuzzleStage·WorldHubController — npc_looks_from)
func set_npc_looks(looks: Dictionary) -> void:
	_npc_looks = looks.duplicate(true)


## npc_id의 겉모습({"rig", "appearance"}) — 표에 없으면 빈 사전
func npc_look(npc_id: StringName) -> Dictionary:
	return (_npc_looks.get(String(npc_id), {}) as Dictionary).duplicate(true)


## world.json NPC 정의(NpcDefinition 배열 — WorldDefinition.npcs) → 겉모습 표. 정의가 아닌 원소는 건너뛴다
static func npc_looks_from(npcs: Array) -> Dictionary:
	var out: Dictionary = {}
	for n: Variant in npcs:
		if not (n is NpcDefinition):
			continue
		var npc: NpcDefinition = n
		if npc.npc_id == &"":
			continue
		var appearance: Variant = npc.to_dict().get("appearance", {})
		out[String(npc.npc_id)] = {"rig": npc.rig if npc.rig != "" else String(NPC_RIG_KEY),
				"appearance": (appearance as Dictionary).duplicate(true) if appearance is Dictionary else {}}
	return out


## npc_id의 리그: 겉모습 표에 있으면 그 리그 키 + appearance(몸 색·액세서리 → loadout_from_appearance), 없으면 NPC_RIG_KEY 기본 모습
func create_npc(npc_id: StringName) -> CharacterRig:
	var look: Dictionary = npc_look(npc_id)
	var key := StringName(String(look.get("rig", NPC_RIG_KEY)))
	var appearance: Dictionary = look.get("appearance", {}) if look.get("appearance", null) is Dictionary else {}
	return create(key, loadout_from_appearance(appearance))


## NPC appearance(DATA_MODEL §8.3 — `body_color`: Color, `accessory`: Core 자산 키|null) → CharacterRig.apply_cosmetics 꼴
static func loadout_from_appearance(appearance: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var color: Variant = appearance.get("body_color", null)
	if color != null:
		out[&"body_color"] = {"kind": "procedural", "key": "", "color": color, "socket": null}
	var acc: Variant = appearance.get("accessory", null)
	if acc != null and String(acc) != "":
		out[&"accessory"] = {"kind": "procedural", "key": String(acc), "color": null, "socket": null}
	return out


func _warn(message: String, code: StringName) -> void:
	last_warning = message
	if _logger != null:
		_logger.warn(&"scene", "RigFactory: " + message, {"code": String(code)})


func _make_boko() -> CharacterRig:
	return ProceduralBokoRig.new()


func _make_npc(shape: StringName) -> CharacterRig:
	return ProceduralNpcRig.new(shape)
