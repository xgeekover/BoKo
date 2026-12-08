class_name WorldRegistry
extends RefCounted
## 등록된(검증·의존성 통과) 월드 콘텐츠의 읽기 전용 색인(MODULE_SYSTEM §5.3). I/O 없음.
## 부팅 때 ModuleService만 register(), 이후 freeze() — freeze 뒤 register()는 거부된다.
## 진행 저장이 필요한 질의(잠금·별·완료)는 여기 두지 않는다 — WorldManager(application)가 저장과 합쳐 계산한다.
## get_cosmetic()·get_achievement() = P4(MODULE_SYSTEM §5.3 — N-D05). P4 단계 0(Queen D-074)에 반환 타입과 함께 시그니처 스텁을 더했다
##   (모듈 정의 파싱·색인 = P4-M, Q-P4-10 — 지금은 늘 null).

var _frozen: bool = false
var _worlds: Dictionary = {}            # StringName module_id → RegisteredWorld
var _sorted: Array[RegisteredWorld] = []
var _stages: Dictionary = {}            # StringName stage_id → StageDefinition
var _stage_world: Dictionary = {}       # stage_id → module_id
var _stage_index: Dictionary = {}       # stage_id → int (stage_list 안 위치)
var _missions: Dictionary = {}          # mission_id → MissionDefinition
var _mission_world: Dictionary = {}     # mission_id → module_id
var _stage_mission: Dictionary = {}     # stage_id → mission_id
var _npcs: Dictionary = {}              # npc_id → NpcDefinition
var _objectives: Dictionary = {}        # objective_id → LearningObjective
var _ns_owner: Dictionary = {}          # 모든 NsId → module_id (종류 무관 유일 — DATA_MODEL §2.3)
var _cosmetics: Dictionary = {}         # cosmetic_id → CosmeticDefinition(P4-M — 정의 해석이 되는 것만)
var _achievements: Dictionary = {}      # achievement_id → AchievementDefinition


# --- 등록 (ModuleService 전용) ---
## 같은 module_id·같은 NsId가 이미 있으면 실패하고 아무것도 바꾸지 않는다(원자적). freeze 뒤에도 실패.
## 실패 code: &"registry_frozen" | &"registry_bad_entry" | &"duplicate_module" | &"duplicate_ns_id"
func register(entry: RegisteredWorld) -> Result:
	if _frozen:
		return Result.failure_code(&"registry_frozen", "WorldRegistry is frozen; register() is only allowed during boot")
	if entry == null or entry.module_id == &"" or entry.manifest == null or entry.world == null:
		return Result.failure_code(&"registry_bad_entry", "entry needs module_id, manifest and world")
	if _worlds.has(entry.module_id):
		return Result.failure_code(&"duplicate_module", "module_id already registered", "", {"module_id": String(entry.module_id)})
	var stage_by_id: Dictionary = {}
	for s: StageDefinition in entry.stages:
		if s != null:
			stage_by_id[s.stage_id] = s
	# 넣기 전에 모두 확인(원자적)
	var ids: Array[StringName] = []
	for sid: StringName in entry.manifest.stage_list:
		ids.append(sid)
	for m: MissionDefinition in entry.world.missions:
		ids.append(m.mission_id)
	for n: NpcDefinition in entry.world.npcs:
		ids.append(n.npc_id)
	for o: LearningObjective in entry.world.learning_objectives:
		ids.append(o.objective_id)
	ids.append_array(entry.world.cosmetic_ids)
	ids.append_array(entry.world.achievement_ids)
	var local: Dictionary = {}
	for id: StringName in ids:
		if id == &"":
			continue
		if _ns_owner.has(id) or local.has(id):
			return Result.failure_code(&"duplicate_ns_id", "NsId already registered", "", {"id": String(id)})
		local[id] = true
	for sid: StringName in entry.manifest.stage_list:
		if not stage_by_id.has(sid):
			return Result.failure_code(&"registry_bad_entry", "stage definition missing for stage_list entry", "",
					{"stage_id": String(sid)})
	# 넣기
	_worlds[entry.module_id] = entry
	for id: StringName in local.keys():
		_ns_owner[id] = entry.module_id
	for i: int in range(entry.manifest.stage_list.size()):
		var sid2: StringName = entry.manifest.stage_list[i]
		_stages[sid2] = stage_by_id[sid2]
		_stage_world[sid2] = entry.module_id
		_stage_index[sid2] = i
	for m2: MissionDefinition in entry.world.missions:
		_missions[m2.mission_id] = m2
		_mission_world[m2.mission_id] = entry.module_id
		for st: StringName in m2.stage_ids:
			if not _stage_mission.has(st):
				_stage_mission[st] = m2.mission_id
	for n2: NpcDefinition in entry.world.npcs:
		_npcs[n2.npc_id] = n2
	for o2: LearningObjective in entry.world.learning_objectives:
		_objectives[o2.objective_id] = o2
	_index_definitions(entry.world)
	_resort()
	return Result.success(entry)


func freeze() -> void:
	_frozen = true


func is_frozen() -> bool:
	return _frozen


# --- 월드 ---
func has_world(world_id: StringName) -> bool:
	return _worlds.has(world_id)


func get_world(world_id: StringName) -> RegisteredWorld:
	return _worlds.get(world_id, null)


## 정렬: world.map.order 오름차순 → 같으면 module_id 사전순(DATA_MODEL §8.2)
func list_worlds(filter: WorldFilter = null) -> Array[RegisteredWorld]:
	var out: Array[RegisteredWorld] = []
	for w: RegisteredWorld in _sorted:
		if filter == null or filter.accepts(w):
			out.append(w)
	return out


func world_count() -> int:
	return _worlds.size()


# --- 스테이지·미션·NPC·학습 목표 ---
func get_stage(stage_id: StringName) -> StageDefinition:
	return _stages.get(stage_id, null)


## manifest.stage_list 순서
func list_stages(world_id: StringName) -> Array[StageDefinition]:
	var out: Array[StageDefinition] = []
	var w: RegisteredWorld = get_world(world_id)
	if w == null:
		return out
	for sid: StringName in w.manifest.stage_list:
		out.append(_stages[sid])
	return out


func get_stage_world_id(stage_id: StringName) -> StringName:
	return _stage_world.get(stage_id, &"")


## stage_list 안 위치(0부터) — 기본 잠금 규칙 "바로 앞 스테이지"용. 없으면 -1
func get_stage_index(stage_id: StringName) -> int:
	return _stage_index.get(stage_id, -1)


func get_mission(mission_id: StringName) -> MissionDefinition:
	return _missions.get(mission_id, null)


## world.json 순서
func list_missions(world_id: StringName) -> Array[MissionDefinition]:
	var out: Array[MissionDefinition] = []
	var w: RegisteredWorld = get_world(world_id)
	if w != null:
		out.append_array(w.world.missions)
	return out


func get_mission_for_stage(stage_id: StringName) -> MissionDefinition:
	if not _stage_mission.has(stage_id):
		return null
	return get_mission(_stage_mission[stage_id])


func get_npc(npc_id: StringName) -> NpcDefinition:
	return _npcs.get(npc_id, null)


func get_objective(objective_id: StringName) -> LearningObjective:
	return _objectives.get(objective_id, null)


func list_objectives(world_id: StringName) -> Array[LearningObjective]:
	var out: Array[LearningObjective] = []
	var w: RegisteredWorld = get_world(world_id)
	if w != null:
		out.append_array(w.world.learning_objectives)
	return out


## 모듈 꾸미기(world.json cosmetics). Core 꾸미기(cosmetics.json)는 P6 ProgressionService 몫. 없으면 null(P4-M — 색인은 register 때)
func get_cosmetic(cosmetic_id: StringName) -> CosmeticDefinition:
	return _cosmetics.get(cosmetic_id, null)


## 모듈 업적(world.json achievements — Q-P4-10). 없으면 null
func get_achievement(achievement_id: StringName) -> AchievementDefinition:
	return _achievements.get(achievement_id, null)


## (P4-M) world.json cosmetics·achievements 원본 → 정의 값 객체(from_dict — DATA_MODEL §11.2·§11.3, 구현 = 그 값 객체 소유자).
## 해석이 실패한 항목은 색인하지 않는다(검증 G2·G5가 이미 본 뒤라 정상 모듈에서는 모두 된다 — from_dict가 아직 스텁이면 비어 있다).
func _index_definitions(world: WorldDefinition) -> void:
	for d: Dictionary in world.definitions_of("cosmetics"):
		var r: Result = CosmeticDefinition.from_dict(d)
		if r.ok and r.value != null:
			var c: CosmeticDefinition = r.value
			_cosmetics[c.cosmetic_id] = c
	for d2: Dictionary in world.definitions_of("achievements"):
		var r2: Result = AchievementDefinition.from_dict(d2)
		if r2.ok and r2.value != null:
			var a: AchievementDefinition = r2.value
			_achievements[a.achievement_id] = a


# --- NsId 소유 ---
## 접두(module_id). 등록 여부와 무관. NsId가 아니면 &""
static func owner_of(ns_id: StringName) -> StringName:
	return StringName(Ids.namespace_of(String(ns_id)))


func is_registered_namespace(module_id: StringName) -> bool:
	return _worlds.has(module_id)


func _resort() -> void:
	_sorted.clear()
	for w: RegisteredWorld in _worlds.values():
		_sorted.append(w)
	_sorted.sort_custom(func(a: RegisteredWorld, b: RegisteredWorld) -> bool:
		if a.world.map_order != b.world.map_order:
			return a.world.map_order < b.world.map_order
		return String(a.module_id) < String(b.module_id))
