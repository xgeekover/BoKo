extends RefCounted
## [테스트 도우미 — tests/support 전용, class_name 없음(preload)] P4-A 진행·평가 사슬 시험의 **견본 모듈 두 개**(InMemoryModuleSource).
##   · adventure_island(W1 대역) — 정본 표를 옮긴 **구조**: 스테이지 12(s01·s02 tutorial, s12 challenge) · 미션 5(m01 s01–s02 · m02 s03–s05 ·
##     m03 s06–s08 · m04 s09–s10 · m05 s11–s12, NPC 루미·바우·솔 — docs/game-design/worlds/adventure_island.md §2.2) · 미션 보상(20/30 ×4,
##     30/40) · world_complete 100/150 + adventure_island.cos_hat_leaf(§2 world.json) · 업적 adventure_island.ach_world_complete
##     (world_completed — GAME_DESIGN §7.7) · completion all_stages(GAME_DESIGN §7.1). **보드·par는 실제 W1이 아니다** — 스테이지마다
##     같은 한 줄 보드 `...G`(보코 (0,0) 동쪽, 깃발 (3,0), coin 하나 (1,0)) · par blocks 1 · commands 3. (P4-FT — RA-07) 흐름·레지스트리 시험
##     (IT-SM · RW-T09·T10·T16)은 이제 실제 W1(`real_sources`)으로 돈다 — 이 대역은 스테이지 한 장 단위 시험(`stage_doc` — RW 규칙 행 · ST)이 쓴다.
##   · sample_w2(W2 견본 — PHASE4_PLAN 부록 B-2 P4 변형, 원형 P5 · P5-T: 옛 id robo_factory): world.json unlock = GAME_DESIGN §7.1 그대로
##     `{type: stage_completed, stage_id: adventure_island.s10}`, map.order 2, 스테이지 2 · 미션 1.
## 해답 노드(ProgramBuilder 꼴): THREE_STAR(move_forward 3 — 블록 1·명령 3 = ★★★) · TWO_STAR(move 1 ×3 — 블록 3 ≤ par+2 = ★★) ·
## ONE_STAR(move 1 ×3 + 돌기 4 — 블록 7 = ★) · FAIL(move 1 — goals_not_met). 로케일 = 참조하는 키 전부(ko·en 같은 문장 — 내용 시험 아님).

const P := preload("res://tests/support/program_builder.gd")
const W1: String = "adventure_island"
## (P5-T) 메모리 W2 견본 id = sample_w2(옛 robo_factory — 실제 W2와 같은 id면 res://modules와 함께 실을 때 둘 다 격리, Queen D-096 Q-S8)
const W2: String = "sample_w2"
## 정본 표(adventure_island.md §2.2): mission_id 끝 → [npc local, stage locals, coins, xp]
const W1_MISSIONS: Array = [
	["m01", "npc_lumi", ["s01", "s02"], 20, 30],
	["m02", "npc_lumi", ["s03", "s04", "s05"], 20, 30],
	["m03", "npc_bau", ["s06", "s07", "s08"], 20, 30],
	["m04", "npc_sol", ["s09", "s10"], 20, 30],
	["m05", "npc_lumi", ["s11", "s12"], 30, 40],
]
const W1_NPCS: Dictionary = {"npc_lumi": "NpcLumi", "npc_bau": "NpcBau", "npc_sol": "NpcSol"}
const COIN_ID: String = "coin_1"


static func three_star() -> Array:
	return [P.move(3)]


static func two_star() -> Array:
	return [P.move(1), P.move(1), P.move(1)]


static func one_star() -> Array:
	return [P.move(1), P.move(1), P.move(1), P.left(), P.left(), P.right(), P.right()]


static func fail() -> Array:
	return [P.move(1)]


## W1 대역 + W2 견본(opts.with_w2 기본 true)
static func source(with_w2: bool = true) -> InMemoryModuleSource:
	var src := InMemoryModuleSource.new()
	add_w1(src)
	if with_w2:
		add_w2(src)
	return src


static func add_w1(src: InMemoryModuleSource) -> void:
	var keys: Dictionary = {}
	var stage_ids: Array = []
	for i: int in range(12):
		stage_ids.append("%s.s%02d" % [W1, i + 1])
	var npcs: Array = []
	for local: String in W1_NPCS.keys():
		var nid: String = "%s.%s" % [W1, local]
		npcs.append({"npc_id": nid, "name_key": _k(keys, "%s.npc.%s.name" % [W1, local]), "rig": "core.rig.npc_basic",
				"hub_anchor": W1_NPCS[local], "idle_line_keys": [_k(keys, "%s.npc.%s.idle.1" % [W1, local])]})
	var missions: Array = []
	var stage_mission: Dictionary = {}
	for row: Array in W1_MISSIONS:
		var mid: String = "%s.%s" % [W1, row[0]]
		var sids: Array = []
		for loc: String in row[2]:
			sids.append("%s.%s" % [W1, loc])
			stage_mission["%s.%s" % [W1, loc]] = mid
		missions.append({"mission_id": mid, "npc_id": "%s.%s" % [W1, row[1]],
				"title_key": _k(keys, "%s.mission.%s.title" % [W1, row[0]]),
				"intro_keys": [_k(keys, "%s.mission.%s.intro.1" % [W1, row[0]])],
				"outro_keys": [_k(keys, "%s.mission.%s.outro.1" % [W1, row[0]])],
				"stage_ids": sids, "unlock": null, "rewards": {"coins": row[3], "xp": row[4], "items": []}})
	var world: Dictionary = _world_doc(W1, 1, [], keys)
	world["npcs"] = npcs
	world["missions"] = missions
	world["achievements"] = [{"achievement_id": W1 + ".ach_world_complete", "name_key": _k(keys, W1 + ".ach.world_complete.name"),
			"description_key": _k(keys, W1 + ".ach.world_complete.desc"), "icon": "assets/ui/ach_world_complete.png",
			"hidden": false, "condition": {"type": "world_completed", "world_id": W1}, "reward": null}]
	world["cosmetics"] = [{"cosmetic_id": W1 + ".cos_hat_leaf", "slot": "hat", "name_key": _k(keys, W1 + ".cos.hat_leaf.name"),
			"icon": "assets/ui/cos_hat_leaf.png", "visual": {"kind": "procedural", "key": "core.mesh.hat_leaf", "color": "#5FBF4A"},
			"price_coins": null, "unlock": null, "source": "reward"}]
	world["rewards"] = {"world_complete": {"coins": 100, "xp": 150, "items": [W1 + ".cos_hat_leaf"]}}
	src.put_json(W1, "manifest.json", _manifest(W1, stage_ids, keys))
	src.put_json(W1, "world.json", world)
	for i2: int in range(stage_ids.size()):
		var sid: String = stage_ids[i2]
		var kind: String = "tutorial" if i2 < 2 else ("challenge" if i2 == 11 else "normal")
		src.put_json(W1, "stages/%s.json" % sid.split(".")[1], stage_doc(sid, stage_mission.get(sid, ""), kind, keys))
	_finish(src, W1, keys, ["assets/ui/ach_world_complete.png", "assets/ui/cos_hat_leaf.png"])


static func add_w2(src: InMemoryModuleSource) -> void:
	var keys: Dictionary = {}
	var stage_ids: Array = [W2 + ".s01", W2 + ".s02"]
	var world: Dictionary = _world_doc(W2, 2, [{"type": "stage_completed", "stage_id": W1 + ".s10"}], keys)
	world["npcs"] = [{"npc_id": W2 + ".npc_gear", "name_key": _k(keys, W2 + ".npc.npc_gear.name"), "rig": "core.rig.npc_basic",
			"hub_anchor": "NpcGear"}]
	world["missions"] = [{"mission_id": W2 + ".m01", "npc_id": W2 + ".npc_gear", "title_key": _k(keys, W2 + ".mission.m01.title"),
			"intro_keys": [_k(keys, W2 + ".mission.m01.intro.1")], "stage_ids": stage_ids}]
	src.put_json(W2, "manifest.json", _manifest(W2, stage_ids, keys))
	src.put_json(W2, "world.json", world)
	for sid: String in stage_ids:
		src.put_json(W2, "stages/%s.json" % sid.split(".")[1], stage_doc(sid, W2 + ".m01", "normal", keys))
	_finish(src, W2, keys, [])


## (P4-FT — Queen D-086 · 반박 검토 RA-07) **실제 W1**(`res://modules` — adventure_island) + 견본 W2(`tests/fixtures/modules/p4_w2` — sample_w2(P5-T — 옛 id robo_factory),
## 해금 = `stage_completed adventure_island.s10`, PHASE4_PLAN 부록 B-2 P4 변형) 모듈 출처. IT-SM-01~11 · RW-T09·T10·T16이 쓴다(위 W1 대역 대신)
const REAL_W1_ROOT: String = "res://modules"
const SAMPLE_W2_ROOT: String = TestModuleRoots.SAMPLE_W2_ROOT


## (P5-T) 견본 루트 규칙(TestModuleRoots.filter): 실제 W2(robo_factory)가 res://modules에 있으면 견본 루트를 빼고 실제 W2를 쓴다 —
## 그때 W2 id = real_w2()(지금의 W2). (P5-I) 실제 W2가 병합됐으니 견본 루트를 넘기지 않는다 — 출처 = 실제 res://modules(출시 4개)뿐
## (SAMPLE_W2_ROOT 상수는 견본 삭제 결정까지 남긴다 — PHASE5_NOTES_I 견본 정리 표)
static func real_sources() -> Array:
	return TestModuleRoots.sources([REAL_W1_ROOT])


## real_sources()의 W2 id(실제 robo_factory가 있으면 그것, 없으면 견본 sample_w2)
static func real_w2() -> StringName:
	return TestModuleRoots.w2_id()


## 견본 → 등록(제품 ModuleService.discover_all + ModuleValidator(Core 표 없이) — 번역 등록·보고 파일 없음).
## 반환 {"registry": WorldRegistry, "report": ModuleLoadReport, "log": MemoryLogSink}
static func boot(src: InMemoryModuleSource) -> Dictionary:
	return boot_sources([src])


## boot와 같은 길로 출처 여럿(실제 W1 ResModuleSource 등)을 등록
static func boot_sources(source_list: Array) -> Dictionary:
	var sink := MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [sink]
	var log_ := BokoLog.new(sinks, BokoLog.Level.DEBUG)
	var registry := WorldRegistry.new()
	var sources: Array[ModuleSourcePort] = []
	for s: Variant in source_list:
		sources.append(s as ModuleSourcePort)
	var validator := ModuleValidator.new(null, null, null, null, null, null, null, log_)
	var service := ModuleService.new(sources, validator, registry, null, null, log_, FakeClock.new(), null)
	var report: ModuleLoadReport = service.discover_all()
	return {"registry": registry, "report": report, "log": sink}


## 견본 스테이지(DATA_MODEL §7.2 — 실제 BoardSimulation·HeadlessRunner로 풀린다): 한 줄 `...G`, coin (1,0), 목표 reach(깃발), par 1·3
static func stage_doc(stage_id: String, mission_id: String, kind: String, keys: Dictionary) -> Dictionary:
	var parts: PackedStringArray = stage_id.split(".")
	var ns: String = parts[0]
	var local: String = parts[1]
	var d: Dictionary = {
		"format": "boko.stage", "schema_version": 1, "stage_id": stage_id, "kind": kind,
		"title_key": _k(keys, "%s.stage.%s.title" % [ns, local]), "briefing_key": _k(keys, "%s.stage.%s.briefing" % [ns, local]),
		"learning": {"objectives": [ns + ".obj_sequence"], "concepts": ["sequencing"], "level": 1},
		"board": {"size": [4, 1], "tiles": ["...G"]},
		"entities": [{"id": COIN_ID, "type": "coin", "cell": [1, 0]}],
		"actor": {"start": {"cell": [0, 0], "facing": "E"}, "inventory": {}, "resources": {}},
		"goals": {"mode": "all", "evaluate": "on_program_end", "list": [{"type": "reach"}]},
		"palette": {"blocks": ["move_forward", "turn_left", "turn_right", "jump"]},
		"par": {"blocks": 1, "commands": 3},
		"hints": [{"level": 1, "text_key": _k(keys, "%s.stage.%s.hint.1" % [ns, local])}],
		"reference_solutions": [{"solution_id": "par", "program": P.main(three_star()),
				"expect": {"success": true, "stars": 3, "blocks_used": 1, "commands_executed": 3}}],
	}
	if mission_id != "":
		d["mission_id"] = mission_id
	return d


# ------------------------------------------------------------------------------------------------
static func _manifest(module_id: String, stage_ids: Array, keys: Dictionary) -> Dictionary:
	return {"format": "boko.manifest", "schema_version": 1, "module_id": module_id, "module_version": "1.0.0",
			"minimum_core_version": "0.1.0", "display_name": _k(keys, module_id + ".world.name"),
			"description": _k(keys, module_id + ".world.description"), "thumbnail": "assets/ui/thumbnail.png",
			"entry_scene": "scenes/hub.tscn", "stage_list": stage_ids, "dependencies": [],
			"learning_categories": ["sequencing"], "supported_locales": ["ko", "en"]}


static func _world_doc(module_id: String, order: int, requires: Array, keys: Dictionary) -> Dictionary:
	return {"format": "boko.world", "schema_version": 1, "world_id": module_id, "map": {"order": order},
			"unlock": {"mode": "all", "requires": requires}, "completion": {"type": "all_stages"},
			"theme": {"palette": {"sky_top": "#8fd3ff", "sky_bottom": "#e9f8ff", "tile_top": "#7bd36a", "tile_side": "#b07d4f",
					"accent": "#ffcf4a", "fog": "#dff3ff"}, "tile_style": "grass", "music": null, "ambience": null},
			"hub": {"player_spawn": "PlayerSpawn"},
			"learning_objectives": [{"objective_id": module_id + ".obj_sequence", "category": "sequencing", "level": 1,
					"title_key": _k(keys, module_id + ".obj.obj_sequence.title"),
					"description_key": _k(keys, module_id + ".obj.obj_sequence.desc")}]}


static func _finish(src: InMemoryModuleSource, module_id: String, keys: Dictionary, extra_assets: Array) -> void:
	for loc: String in ["ko", "en"]:
		var messages: Dictionary = {}
		for k: Variant in keys.keys():
			messages[String(k)] = "%s (%s)" % [String(k).get_slice(".", 1), loc]
		src.put_json(module_id, "locales/%s.json" % loc, {"format": "boko.locale", "schema_version": 1, "locale": loc,
				"namespace": module_id, "messages": messages})
	src.put_resource(module_id, "assets/ui/thumbnail.png")
	src.put_resource(module_id, "scenes/hub.tscn")
	for a: Variant in extra_assets:
		src.put_resource(module_id, String(a))


static func _k(keys: Dictionary, key: String) -> String:
	keys[key] = true
	return key
