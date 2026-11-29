class_name WorldManager
extends RefCounted
## 월드 쪽 읽기 질의(ARCHITECTURE §5.14.4, MODULE_SYSTEM §5.5): 콘텐츠(WorldRegistry) + 진행(저장)으로 월드 카드·잠금·진입 가능.
## 저장을 고치지 않는다(잠금 해제 기록은 ProgressionService — SV-4).
## **P1 골격**(§5.14.4 마지막 줄): list_world_cards(상태 open·locked, 별 수는 저장 값 그대로)·check_enter·get_entry_scene_path·
## get_first_world_id·report_entry_failure. 잠금 판정 = "언제나 열림" UnlockSpec(requires 비었거나 always뿐) 또는 저장의
## progress.worlds[id].unlocked(SV-4) — 그 밖 조건의 평가·unmet 안내·completed·resting 카드는 P4(UnlockEvaluator, N-D11).

var _registry: WorldRegistry
var _modules: ModuleService
var _save: SaveManager
var _assets: AssetLoaderPort
var _logger: BokoLog


func _init(registry: WorldRegistry, modules: ModuleService, save: SaveManager, assets: AssetLoaderPort, logger: BokoLog) -> void:
	_registry = registry
	_modules = modules
	_save = save
	_assets = assets
	_logger = logger


## 등록 월드(map.order → module_id 순, MODULE_SYSTEM §5.3). "resting" 카드(진행 기록 있는 미등록 월드)는 P4.
func list_world_cards() -> Array[WorldCard]:
	var out: Array[WorldCard] = []
	if _registry == null:
		return out
	var view: ProgressView = _progress()
	for w: RegisteredWorld in _registry.list_worlds():
		out.append(_card(w, view))
	return out


## 없으면 null. 필드 = MODULE_SYSTEM §5.5
func get_world_card(world_id: StringName) -> WorldCard:
	var w: RegisteredWorld = _registry.get_world(world_id) if _registry != null else null
	if w == null:
		return null
	return _card(w, _progress())


## P1: unlocked만 실제(위 머리 주석의 규칙). unmet·assumed 채우기는 P4.
func get_unlock_status(world_id: StringName) -> UnlockStatus:
	return _unlock(world_id, _progress())


func can_enter(world_id: StringName) -> bool:
	return check_enter(world_id).ok


## ok → value = RegisteredWorld. 실패 code: &"world_unknown"(미등록·격리) | &"world_locked" | &"world_unavailable"(이번 실행 진입 실패)
func check_enter(world_id: StringName) -> Result:
	var w: RegisteredWorld = _registry.get_world(world_id) if _registry != null else null
	if w == null:
		return Result.failure_code(&"world_unknown", "world is not registered", "", {"world_id": String(world_id)})
	if _modules != null and not _modules.is_available(world_id):
		return Result.failure_code(&"world_unavailable", "world failed to load in this run", "core.module.resting.title",
				{"world_id": String(world_id)})
	if not _unlock(world_id, _progress()).unlocked:
		return Result.failure_code(&"world_locked", "world is locked", "", {"world_id": String(world_id)})
	return Result.success(w)


## manifest.entry_scene → AssetLoaderPort.resolve(ref, root). 없으면 ""
func get_entry_scene_path(world_id: StringName) -> String:
	var w: RegisteredWorld = _registry.get_world(world_id) if _registry != null else null
	if w == null or w.manifest == null or _assets == null:
		return ""
	return _assets.resolve(w.manifest.entry_scene, w.root)


## 열린(진입 가능한) 월드 중 map.order 최소(T4). 없으면 &""
func get_first_world_id() -> StringName:
	if _registry == null:
		return &""
	for w: RegisteredWorld in _registry.list_worlds():
		if can_enter(w.module_id):
			return w.module_id
	return &""


## SceneManager 진입 실패(T18): ModuleService.report_runtime_issue(phase = entry) + mark_unavailable(이번 실행 동안)
func report_entry_failure(world_id: StringName, issue: ModuleIssue) -> void:
	var i: ModuleIssue = issue
	if i == null:
		i = ModuleIssue.error(&"REF_ENTRY_SCENE_FAILED", "", "$", "entering world failed: unknown", {"reason": "unknown"})
	i.phase = &"entry"
	if _modules != null:
		_modules.report_runtime_issue(world_id, i)
		_modules.mark_unavailable(world_id, i)
	if _logger != null:
		_logger.warn(&"module", "world entry failed", {"world_id": String(world_id), "code": String(i.code)})


# ------------------------------------------------------------------------------------------------
## 진행 읽기는 SaveManager.get_progress_view() 한 곳(§5.14.7 — F-06). 저장이 없으면 빈 진행.
func _progress() -> ProgressView:
	return _save.get_progress_view() if _save != null else ProgressView.new()


func _card(w: RegisteredWorld, view: ProgressView) -> WorldCard:
	var c := WorldCard.new()
	c.world_id = w.module_id
	c.display_name_key = w.manifest.display_name
	c.description_key = w.manifest.description
	c.thumbnail_ref = _assets.resolve(w.manifest.thumbnail, w.root) if _assets != null else ""
	c.unlock = _unlock(w.module_id, view)
	c.state = &"open" if c.unlock.unlocked else &"locked"
	var earned: int = 0
	for sid: StringName in w.manifest.stage_list:
		earned += clampi(view.get_stage_best_stars(sid), 0, 3)
	c.stars_earned = earned
	c.stars_total = 3 * w.manifest.stage_list.size()
	return c


func _unlock(world_id: StringName, view: ProgressView) -> UnlockStatus:
	var st := UnlockStatus.new()
	var w: RegisteredWorld = _registry.get_world(world_id) if _registry != null else null
	if w == null:
		return st
	st.unlocked = view.is_world_unlocked(world_id) or SchemaReader.is_always_open(w.world.unlock)
	return st
