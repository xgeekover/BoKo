class_name WorldDefinition
extends RefCounted
## `boko.world`(DATA_MODEL §8 — NPC·미션·학습 목표). v1은 모듈 하나 = 월드 하나라 world_id = module_id.
## Phase 1 범위(ARCHITECTURE §13 P1 "manifest·world 수준"): 필드 형식·enum·정수·ID 네임스페이스·UnlockSpec 꼴.
## 다른 파일을 함께 봐야 하는 판정(미션↔스테이지·참조 ID·스크립트 참조·자산 존재)은 ModuleValidator가 한다.
## achievements·cosmetics·rewards의 내용 검증은 P4(진행·보상) — 여기서는 원본을 보관하고 ID만 모은다.

const FORMAT: String = "boko.world"
const KNOWN_KEYS: Array[String] = ["format", "schema_version", "world_id", "tagline_key", "map", "unlock", "completion",
		"theme", "hub", "npcs", "missions", "learning_objectives", "achievements", "cosmetics", "rewards"]
const MAP_KEYS: Array[String] = ["order", "map_anchor", "icon"]
const THEME_KEYS: Array[String] = ["palette", "tile_style", "music", "ambience"]
## (P6-I0 BUG-0065) theme.music이 받는 Core 자산 키 종류(`core.music.<이름>` — 모듈 폴더에 음악 파일을 두지 않아도 된다)
const MUSIC_CORE_KIND: String = "music"
const PALETTE_KEYS: Array[String] = ["sky_top", "sky_bottom", "tile_top", "tile_side", "accent", "fog"]
const HUB_KEYS: Array[String] = ["player_spawn", "camera_preset", "stage_board_anchor", "presentation_hook",
		"intro_cutscene", "state_props", "props", "collectibles"]
const COMPLETION_TYPES: Array[String] = ["all_stages", "stages_count", "all_missions"]

var schema_version: int = 0
var world_id: StringName = &""
var tagline_key: String = ""
var map_order: int = 0
var map_anchor: String = ""
var map_icon: String = ""                  # 비면 manifest.thumbnail(DATA_MODEL §8.2)
var unlock: Dictionary = {}                # UnlockSpec 원본 — 평가는 P4(UnlockEvaluator). P1은 "비어 있으면 열림"만 판정
var completion: Dictionary = {"type": "all_stages"}
var theme: Dictionary = {}
var music: String = ""                     # theme.music AssetRef 또는 Core 자산 키 core.music.*(P6-I0 BUG-0065 — 없으면 "")
var ambience: String = ""
var hub_player_spawn: String = ""
var hub_camera_preset: String = "follow_default"
var hub_stage_board_anchor: String = ""
var hub_presentation_hook: StringName = &""
var hub_intro_cutscene: StringName = &""
var completion_cutscene: StringName = &""
## (P5 단계 0 — DATA_MODEL §8.2 v0.7.11 `completion.finale`) 이 월드 완료 = 이야기의 마지막(월드 완료 흐름이 컷신 뒤 끝 화면 — GameManager GM-8).
## 읽어 보관만(소비 = P5-E1). 없으면 false
var completion_finale: bool = false
var state_props: Array = []
## hub.props(DATA_MODEL §8.2.2 선택 필드 — Queen D-074 Q-P4-3 허브 데이터 규약): [{marker, asset, variant, collide}] 원본.
## P4 단계 0 = 배열 꼴만 읽어 보관(원소 규칙 — 마커 이름·Core 자산 키·변형 — 은 G7·P4-W 배치기 몫). 없으면 []
var hub_props: Array = []
## (P6-PR — DATA_MODEL §8.2.2 v0.7.15 `hub.collectibles`) 허브 바람방울 — 꼴이 맞아 id·marker를 읽은 원소만(파일 순서, index = 배열 자리).
## 없으면 [](그 월드에는 바람방울이 없다). 줍기·저장 = ProgressionService.pick_collectible
var hub_collectibles: Array[HubCollectible] = []
var npcs: Array[NpcDefinition] = []
var missions: Array[MissionDefinition] = []
var learning_objectives: Array[LearningObjective] = []
var achievement_ids: Array[StringName] = []
var cosmetic_ids: Array[StringName] = []
var rewards: Dictionary = {}
var _source: Dictionary = {}


## module_id = 이 월드를 담은 모듈(manifest.module_id) — world_id 대조·네임스페이스 판정 기준.
static func parse(d: Dictionary, issues: Array[SchemaIssue], module_id: String) -> WorldDefinition:
	var r := SchemaReader.new("WORLD", issues)
	if not r.check_header(d, FORMAT):
		return null
	var w := WorldDefinition.new()
	w._source = d.duplicate(true)
	w.schema_version = Ids.to_json_int(d["schema_version"])
	var wid: Variant = r.read_string(d, "world_id", "$", true)
	if wid != null:
		w.world_id = StringName(wid)
		if String(wid) != module_id:
			r.add_error(&"WORLD_ID_MISMATCH", "$.world_id", "world_id \"%s\" must equal module_id \"%s\"" % [wid, module_id],
					{"world_id": wid, "module_id": module_id})
	var tg: Variant = r.read_loc_key(d, "tagline_key", "$", false, true)
	if tg != null:
		w.tagline_key = tg
	_parse_map(d, w, r)
	var un: Variant = r.read_object(d, "unlock", "$", true)
	if un != null:
		w.unlock = un
		r.check_unlock_spec(un, "$.unlock")
	_parse_completion(d, w, r)
	_parse_theme(d, w, r)
	_parse_hub(d, w, r, module_id)
	var npcs_v: Variant = r.read_array(d, "npcs", "$", false)
	if npcs_v != null:
		var arr: Array = npcs_v
		for i: int in range(arr.size()):
			var at: String = SchemaReader.index_path("$.npcs", i)
			if typeof(arr[i]) != TYPE_DICTIONARY:
				r.wrong_type(at, "object", arr[i])
				continue
			var npc: NpcDefinition = NpcDefinition.parse(arr[i], at, r, module_id)
			if npc != null:
				w.npcs.append(npc)
	var ms_v: Variant = r.read_array(d, "missions", "$", true)
	if ms_v != null:
		var arr_m: Array = ms_v
		for i: int in range(arr_m.size()):
			var at_m: String = SchemaReader.index_path("$.missions", i)
			if typeof(arr_m[i]) != TYPE_DICTIONARY:
				r.wrong_type(at_m, "object", arr_m[i])
				continue
			var mi: MissionDefinition = MissionDefinition.parse(arr_m[i], at_m, r, module_id)
			if mi != null:
				w.missions.append(mi)
	var lo_v: Variant = r.read_array(d, "learning_objectives", "$", true)
	if lo_v != null:
		var arr_o: Array = lo_v
		if arr_o.is_empty():
			r.bad_value("$.learning_objectives", "at least 1 learning objective", "[]")
		for i: int in range(arr_o.size()):
			var at_o: String = SchemaReader.index_path("$.learning_objectives", i)
			if typeof(arr_o[i]) != TYPE_DICTIONARY:
				r.wrong_type(at_o, "object", arr_o[i])
				continue
			var ob: LearningObjective = LearningObjective.parse(arr_o[i], at_o, r, module_id)
			if ob != null:
				w.learning_objectives.append(ob)
	w.achievement_ids = _collect_ids(d, "achievements", "achievement_id", r, module_id)
	w.cosmetic_ids = _collect_ids(d, "cosmetics", "cosmetic_id", r, module_id)
	var rw: Variant = r.read_object(d, "rewards", "$", false)
	if rw != null:
		w.rewards = rw
	r.warn_unknown(d, KNOWN_KEYS, "$")
	return w


static func _parse_map(d: Dictionary, w: WorldDefinition, r: SchemaReader) -> void:
	var mp: Variant = r.read_object(d, "map", "$", true)
	if mp == null:
		return
	var m: Dictionary = mp
	var order: Variant = r.read_int(m, "order", "$.map", true)
	if order != null:
		w.map_order = order
	var anchor: Variant = r.read_string(m, "map_anchor", "$.map", false, "", true)
	if anchor != null:
		w.map_anchor = anchor
	var icon: Variant = r.read_string(m, "icon", "$.map", false, "")
	if icon != null and icon != "":
		var ok: Variant = r.check_asset_ref(icon, "$.map.icon", "map.icon", SchemaReader.IMAGE_EXTS)
		if ok != null:
			w.map_icon = ok
	r.warn_unknown(m, MAP_KEYS, "$.map")


static func _parse_completion(d: Dictionary, w: WorldDefinition, r: SchemaReader) -> void:
	var cp: Variant = r.read_object(d, "completion", "$", false)
	if cp == null:
		return
	var c: Dictionary = cp
	w.completion = c
	var t: Variant = r.read_string(c, "type", "$.completion", true)
	if t != null:
		if not COMPLETION_TYPES.has(t):
			r.bad_value("$.completion.type", "completion type in %s" % str(COMPLETION_TYPES), t)
		elif t == "stages_count":
			var cnt: Variant = r.read_int(c, "count", "$.completion", true)
			if cnt != null and int(cnt) < 1:
				r.bad_value("$.completion.count", "count >= 1", cnt)
	w.completion_cutscene = r.read_script_ref(c, "cutscene", "$.completion")
	var fin: Variant = r.read_bool(c, "finale", "$.completion", false, false)   # bool이 아니면 WORLD_WRONG_TYPE
	if fin != null:
		w.completion_finale = fin


static func _parse_theme(d: Dictionary, w: WorldDefinition, r: SchemaReader) -> void:
	var th: Variant = r.read_object(d, "theme", "$", true)
	if th == null:
		return
	var t: Dictionary = th
	w.theme = t
	var pal: Variant = r.read_object(t, "palette", "$.theme", true)
	if pal != null:
		var p: Dictionary = pal
		for key: String in PALETTE_KEYS:
			var col: Variant = r.read_string(p, key, "$.theme.palette", true)
			if col != null and not SchemaReader.is_color(col):
				r.bad_value(SchemaReader.key_path("$.theme.palette", key), "Color ^#[0-9a-fA-F]{6}$", col)
		r.warn_unknown(p, PALETTE_KEYS, "$.theme.palette")
	r.read_string(t, "tile_style", "$.theme", true)   # 값 목록(presets.json tile_style) 대조는 P4(presets 데이터)
	w.music = _opt_asset(t, "music", "$.theme", r, SchemaReader.AUDIO_EXTS, MUSIC_CORE_KIND)
	w.ambience = _opt_asset(t, "ambience", "$.theme", r, SchemaReader.AUDIO_EXTS)
	r.warn_unknown(t, THEME_KEYS, "$.theme")


static func _parse_hub(d: Dictionary, w: WorldDefinition, r: SchemaReader, module_id: String) -> void:
	var hb: Variant = r.read_object(d, "hub", "$", true)
	if hb == null:
		return
	var h: Dictionary = hb
	var ps: Variant = r.read_string(h, "player_spawn", "$.hub", true)
	if ps != null:
		if SchemaReader.is_marker_name(ps):
			w.hub_player_spawn = ps
		else:
			r.bad_value("$.hub.player_spawn", "marker name ^[A-Z][A-Za-z0-9]*$", ps)
	var cam: Variant = r.read_string(h, "camera_preset", "$.hub", false, "follow_default")
	if cam != null:
		w.hub_camera_preset = cam
	var sba: Variant = r.read_string(h, "stage_board_anchor", "$.hub", false, "", true)
	if sba != null and sba != "":
		if SchemaReader.is_marker_name(sba):
			w.hub_stage_board_anchor = sba
		else:
			r.bad_value("$.hub.stage_board_anchor", "marker name ^[A-Z][A-Za-z0-9]*$", sba)
	w.hub_presentation_hook = r.read_script_ref(h, "presentation_hook", "$.hub")
	w.hub_intro_cutscene = r.read_script_ref(h, "intro_cutscene", "$.hub")
	var sp: Variant = r.read_array(h, "state_props", "$.hub", false)
	if sp != null:
		var props: Array = sp
		for i: int in range(props.size()):
			var at: String = SchemaReader.index_path("$.hub.state_props", i)
			if typeof(props[i]) != TYPE_DICTIONARY:
				r.wrong_type(at, "object", props[i])
				continue
			var prop: Dictionary = props[i]
			var node_v: Variant = r.read_string(prop, "node", at, true)
			if node_v != null and not SchemaReader.is_marker_name(node_v):
				r.bad_value(SchemaReader.key_path(at, "node"), "marker name ^[A-Z][A-Za-z0-9]*$", node_v)
			# (P5 단계 0 — DATA_MODEL §8.2.2 v0.7.11) hidden_when(선택, null 허용): 충족이면 숨김. 보임 = visible_when 충족(없으면 참)
			# ∧ ¬hidden_when 충족(없으면 거짓). 둘 중 하나는 있어야 한다 — hidden_when이 없으면 visible_when 필수(옛 규칙·같은 코드 자리).
			# 여기는 꼴만(UnlockSpec 공통 검사) — 대상 참조 검사(REF_*)·허브 평가는 P5-V·P5-E1
			var has_hidden: bool = prop.get("hidden_when", null) != null
			var hw: Variant = r.read_object(prop, "hidden_when", at, false, true)
			if hw != null:
				r.check_unlock_spec(hw, SchemaReader.key_path(at, "hidden_when"))
			var vw: Variant = r.read_object(prop, "visible_when", at, not has_hidden)
			if vw != null:
				r.check_unlock_spec(vw, SchemaReader.key_path(at, "visible_when"))
		w.state_props = props
	var hp: Variant = r.read_array(h, "props", "$.hub", false)
	if hp != null:
		w.hub_props = hp
	_parse_collectibles(h, w, r, module_id)
	r.warn_unknown(h, HUB_KEYS, "$.hub")


## (P6-PR) hub.collectibles(MODULE_SYSTEM §3.4.11 표): 배열 아님 = WORLD_WRONG_TYPE · 16개 넘음 = WORLD_BAD_VALUE · 원소가 객체 아님 =
## WORLD_WRONG_TYPE · 원소 칸 = HubCollectible.parse. 중복·참조·씬 노드는 ModuleValidator
static func _parse_collectibles(h: Dictionary, w: WorldDefinition, r: SchemaReader, module_id: String) -> void:
	var hc: Variant = r.read_array(h, "collectibles", "$.hub", false)
	if hc == null:
		return
	var arr: Array = hc
	if arr.size() > HubCollectible.MAX_COUNT:
		r.bad_value("$.hub.collectibles", "at most %d collectibles" % HubCollectible.MAX_COUNT, arr.size())
	for i: int in range(arr.size()):
		var at: String = SchemaReader.index_path("$.hub.collectibles", i)
		if typeof(arr[i]) != TYPE_DICTIONARY:
			r.wrong_type(at, "object", arr[i])
			continue
		var c: HubCollectible = HubCollectible.parse(arr[i], at, r, module_id)
		c.index = i
		if c.is_usable():
			w.hub_collectibles.append(c)


## core_kind ≠ "" = 그 종류의 Core 자산 키도 받는다(P6-I0 BUG-0065 — theme.music = `core.music.*`, DATA_MODEL v0.7.15 §1.6 · GAME_DESIGN §9.9).
## 다른 종류의 Core 키(예: core.mesh.*)는 전처럼 WORLD_BAD_VALUE. 키가 표에 있는지는 ModuleValidator(REF_UNKNOWN_CORE_ASSET_KEY)가 본다
static func _opt_asset(d: Dictionary, key: String, prefix: String, r: SchemaReader, exts: Array[String], core_kind: String = "") -> String:
	var v: Variant = r.read_string(d, key, prefix, false, "", true)
	if v == null or v == "":
		return ""
	var allow_core: bool = core_kind != "" and AssetKeyTable.kind_of_key(v) == core_kind
	var ok: Variant = r.check_asset_ref(v, SchemaReader.key_path(prefix, key), key, exts, allow_core)
	return ok if ok != null else ""


## achievements·cosmetics 배열의 ID만 모은다(내용은 P4). 형식·네임스페이스는 여기서 확인.
static func _collect_ids(d: Dictionary, key: String, id_key: String, r: SchemaReader, module_id: String) -> Array[StringName]:
	var out: Array[StringName] = []
	var v: Variant = r.read_array(d, key, "$", false)
	if v == null:
		return out
	var arr: Array = v
	for i: int in range(arr.size()):
		var at: String = SchemaReader.index_path("$." + key, i)
		if typeof(arr[i]) != TYPE_DICTIONARY:
			r.wrong_type(at, "object", arr[i])
			continue
		var id: StringName = r.read_own_ns_id(arr[i], id_key, at, module_id)
		if id != &"":
			out.append(id)
	return out


## S-7 대상 필드의 Script Hook 참조 목록 — [{script_id, hook, json_path}] (DATA_MODEL §9.5)
func script_refs() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	_add_ref(out, hub_presentation_hook, "hub_presentation", "$.hub.presentation_hook")
	_add_ref(out, hub_intro_cutscene, "cutscene", "$.hub.intro_cutscene")
	_add_ref(out, completion_cutscene, "cutscene", "$.completion.cutscene")
	for i: int in range(missions.size()):
		_add_ref(out, missions[i].intro_cutscene, "cutscene", "$.missions[%d].intro_cutscene" % i)
		_add_ref(out, missions[i].outro_cutscene, "cutscene", "$.missions[%d].outro_cutscene" % i)
	for i: int in range(npcs.size()):
		_add_ref(out, npcs[i].dialogue_hook, "npc_dialogue", "$.npcs[%d].dialogue_hook" % i)
	return out


static func _add_ref(out: Array[Dictionary], sid: StringName, hook: String, path: String) -> void:
	if sid != &"":
		out.append({"script_id": sid, "hook": hook, "json_path": path})


## (P4-M) world.json `cosmetics`·`achievements` 원본 항목(깊은 사본, 객체만, 파일 순서) — 정의 해석은 CosmeticDefinition·
## AchievementDefinition.from_dict(WorldRegistry 색인 — MODULE_SYSTEM §5.3), 내용 검증은 ModuleValidator(G5·G9). kind = "cosmetics" | "achievements"
func definitions_of(kind: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var v: Variant = _source.get(kind, null)
	if typeof(v) != TYPE_ARRAY:
		return out
	for item: Variant in (v as Array):
		if typeof(item) == TYPE_DICTIONARY:
			out.append((item as Dictionary).duplicate(true))
	return out


func find_mission(mission_id: StringName) -> MissionDefinition:
	for m: MissionDefinition in missions:
		if m.mission_id == mission_id:
			return m
	return null


## (P6-PR) hub.collectibles 원소(없으면 null)
func find_collectible(collectible_id: StringName) -> HubCollectible:
	for c: HubCollectible in hub_collectibles:
		if c.collectible_id == collectible_id:
			return c
	return null


func find_npc(npc_id: StringName) -> NpcDefinition:
	for n: NpcDefinition in npcs:
		if n.npc_id == npc_id:
			return n
	return null


static func from_dict(d: Dictionary) -> Result:
	var issues: Array[SchemaIssue] = []
	var wid: Variant = d.get("world_id", "")
	var w: WorldDefinition = parse(d, issues, str(wid))
	return SchemaIssue.to_result(w, issues)


func to_dict() -> Dictionary:
	return _source.duplicate(true)
