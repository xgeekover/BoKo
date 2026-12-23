class_name Route
extends RefCounted
## 주 화면 전환 요청 하나(ARCHITECTURE §5.14.2 — 값 객체, 만든 뒤 고치지 않는다). GameManager가 만들고 SceneManager가 해석한다(§7.4).
## 모달(보상·일시정지·설정·대화·컷신 자막)은 Route가 아니다 — 규칙 GM-3.
enum Kind { MAIN_MENU, WORLD_MAP, HUB, PUZZLE, BOOT_ERROR, TEST_SCENE, STUDIO }
var kind: Kind
var world_id: StringName = &""            # HUB·PUZZLE
var anchor: StringName = &""              # HUB 도착 마커(last_location.anchor). 비면 world.json hub.player_spawn
var stage_id: StringName = &""            # PUZZLE
var session: StageSession = null          # PUZZLE — StageManager.open_stage()가 이미 만든 세션
var transition: StringName = &"cloud_wipe"   # &"cloud_wipe" | &"tile_flip"(허브↔퍼즐) | &"none" — UI_UX_SPEC §2.2
var args: Dictionary = {}                 # 화면 setup(services, args)에 그대로(예: {"first_run": true}, {"outro_mission": &"…"})
var error: BokoError = null               # BOOT_ERROR
var scene_path: String = ""               # TEST_SCENE만(디버그·test 프로필). 그 밖 Kind에서는 무시
var reason: StringName = &""              # 로그용 — &"continue" | &"enter_world" | &"leave_stage" | &"fallback" …

const _KIND_NAMES: Array[String] = ["main_menu", "world_map", "hub", "puzzle", "boot_error", "test_scene", "studio"]


static func _make(p_kind: Kind) -> Route:
	var r := Route.new()
	r.kind = p_kind
	return r


static func main_menu(p_args: Dictionary = {}) -> Route:
	var r: Route = _make(Kind.MAIN_MENU)
	r.args = p_args.duplicate(true)
	return r


static func world_map() -> Route:
	return _make(Kind.WORLD_MAP)


static func hub(p_world_id: StringName, p_anchor: StringName = &"") -> Route:
	var r: Route = _make(Kind.HUB)
	r.world_id = p_world_id
	r.anchor = p_anchor
	return r


## 허브↔퍼즐 전환 연출 = tile_flip(UI_UX_SPEC §2.2, T7)
static func puzzle(p_session: StageSession) -> Route:
	var r: Route = _make(Kind.PUZZLE)
	r.session = p_session
	r.transition = &"tile_flip"
	if p_session != null:
		r.world_id = p_session.world_id
		if p_session.stage != null:
			r.stage_id = p_session.stage.stage_id
	return r


## (0.4.0) 스튜디오(목록 · 고치기 화면은 그 위 push). args = {studio_id, open: &"list" | &"editor"}
static func studio(p_args: Dictionary = {}) -> Route:
	var r: Route = _make(Kind.STUDIO)
	r.args = p_args.duplicate(true)
	return r


static func boot_error(p_error: BokoError) -> Route:
	var r: Route = _make(Kind.BOOT_ERROR)
	r.error = p_error
	r.transition = &"none"
	return r


static func test_scene(p_scene_path: String) -> Route:
	var r: Route = _make(Kind.TEST_SCENE)
	r.scene_path = p_scene_path
	return r


## 전환이 끝나면 될 Flow (BOOT_ERROR → BOOT, TEST_SCENE → MAIN_MENU 유지)
func target_flow() -> GameState.Flow:
	match kind:
		Kind.MAIN_MENU:
			return GameState.Flow.MAIN_MENU
		Kind.WORLD_MAP:
			return GameState.Flow.WORLD_MAP
		Kind.HUB:
			return GameState.Flow.HUB
		Kind.PUZZLE:
			return GameState.Flow.PUZZLE
		Kind.BOOT_ERROR:
			return GameState.Flow.BOOT
		Kind.STUDIO:
			return GameState.Flow.STUDIO
	return GameState.Flow.MAIN_MENU


static func kind_name(p_kind: Kind) -> String:
	var i: int = p_kind
	return _KIND_NAMES[i] if i >= 0 and i < _KIND_NAMES.size() else "unknown"


## 로그·테스트 비교용(session 대신 stage_id)
func to_dict() -> Dictionary:
	var d: Dictionary = {
		"kind": kind_name(kind),
		"world_id": String(world_id),
		"anchor": String(anchor),
		"stage_id": String(stage_id),
		"transition": String(transition),
		"args": args.duplicate(true),
		"scene_path": scene_path,
		"reason": String(reason),
	}
	if error != null:
		d["error"] = error.to_dict()
	return d
