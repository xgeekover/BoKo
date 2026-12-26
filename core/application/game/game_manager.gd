class_name GameManager
extends RefCounted
## 게임 흐름 상태 기계(ARCHITECTURE §5.14.2 — **전이표 T1~T18·규칙 GM-1~GM-7이 정본**). 화면을 직접 바꾸지 않는다 —
## 주 화면 전환은 route_requested로 요청만 하고(SceneManager가 수행), SceneManager의 on_route_finished 보고를 받고서야 Flow가 바뀐다.
## 노드를 만지지 않는다(QD-11·R-18): 트리 일시정지 **상태의 소유자**는 여기지만 적용은 Main이 overlay_changed를 보고 한다(GM-7).
## 허용되지 않은 호출은 아무것도 바꾸지 않고 failure(&"bad_transition") + WARN, 전환 중이면 failure(&"transition_busy")(T17, §5.14.0).
## 생성자에서 stages.stage_evaluated를 구독한다(성공 → RESULT, T8).
## **P4-G(단계 3)**: HUB·WORLD_MAP 경로가 SceneManager에 생겼다(T3·T4·T5·T6·T11 목적지가 실제 화면). 더한 것 — T1d 시작 경로 `world_map`
## (MODULE_SYSTEM §8.1 문법) · 개발 잠금 무시 `dev_unlock_active()`(AppConfig.dev_unlock_all ∧ 디버그 빌드 — 월드 world_locked만, 스테이지는
## StageManager.allow_locked) · T18 HUB 실패의 REF_ENTRY_SCENE_FAILED details에 SceneManager 입구 검사 값(reason·missing·codes …).
## **P5-E1(Phase 5 단계 1a — 규칙 GM-8 · 전이표 T6c, UI_UX_SPEC §2.4 "월드 완료 흐름 · 엔딩")**: 대기 값(_pending_world_complete) =
##   ① 정함 T8(grant.world_completed가 있고 그 월드 world.json이 completion.cutscene 또는 completion.finale을 선언) ② 유지 T9·T14·T15 ③ 씀 T10·
##   T11(HUB·WORLD_MAP) — 다음 스테이지를 열지 않고 그 월드 허브 + Route args.world_complete {script_id, then}(쓰면 지운다) ④ 버림 T11(MAIN_MENU)·
##   T12·T16·T18·T7. 다시 보기(T6c replay_world_complete) = 허브 args {play_cutscene, cutscene_trigger: world_complete} — 대기 값과 무관.
##   "마지막 월드"는 데이터(completion.finale)로만 안다 — module_id를 쓰지 않는다(R-8).
## **P6-I0(단계 1.5 — CR-LG-5)**: 이야기 다시 보기(replay_world_intro · replay_world_complete)를 HUB에서도(허브 일시정지 위 포함) — 그 섬 허브로
##   다시 들어가 재생(WF-13 "섬에서 볼 수 있어"). 허브 → 허브 Route는 SceneManager가 허브를 새로 짓는다(같은 월드면 자원 범위 유지).
signal route_requested(route: Route)
signal state_changed(previous: GameState.Flow, current: GameState.Flow)
signal overlay_changed(overlay: GameState.Overlay, active: bool)   # PAUSED는 Main이 같은 호출 안에서 트리에 적용(GM-7)

## 흐름 요청 → 허용되는 현재 Flow(전이표 "현재 Flow" 열). T16 request_quit은 언제나(표 "전부").
const ALLOWED_FLOWS: Dictionary = {
	"start": [GameState.Flow.BOOT],                                                  # T1·T1d
	"report_boot_failure": [GameState.Flow.BOOT],                                    # T2
	"continue_game": [GameState.Flow.MAIN_MENU],                                     # T3
	"finish_first_run": [GameState.Flow.MAIN_MENU],                                  # T4
	"play_as": [GameState.Flow.MAIN_MENU],                                           # T21 놀이 친구 바꾸기(0.6.0 — ADR-0031)
	"open_world_map": [GameState.Flow.MAIN_MENU, GameState.Flow.HUB, GameState.Flow.STUDIO],   # T5(+ STUDIO — T19의 되돌아가기)
	"open_studio": [GameState.Flow.WORLD_MAP],                                       # T19
	"play_studio_stage": [GameState.Flow.STUDIO],                                    # T20
	"enter_world": [GameState.Flow.WORLD_MAP],                                       # T6
	"replay_world_intro": [GameState.Flow.WORLD_MAP, GameState.Flow.HUB],            # T6 꼴 — 이야기 다시 보기(P4-I1 CR-U1 · HUB = P6-I0 CR-LG-5)
	"replay_world_complete": [GameState.Flow.WORLD_MAP, GameState.Flow.HUB],         # T6c — 마지막 이야기 다시 보기(P5-E1 · HUB = P6-I0 CR-LG-5)
	"enter_stage": [GameState.Flow.WORLD_MAP, GameState.Flow.HUB],                   # T7 (+ 시험 씬 — C-4, _gate)
	"dismiss_result": [GameState.Flow.RESULT],                                       # T9
	"next_stage": [GameState.Flow.RESULT],                                           # T10
	"leave_stage": [GameState.Flow.PUZZLE, GameState.Flow.RESULT],                   # T11
	"back_to_main_menu": [GameState.Flow.WORLD_MAP, GameState.Flow.HUB],             # T12 (+ T13 시험 씬에서 돌아오기)
	"open_test_scene": [GameState.Flow.MAIN_MENU],                                   # T13
	"pause": [GameState.Flow.HUB, GameState.Flow.PUZZLE, GameState.Flow.RESULT],     # T14
	"settings": [GameState.Flow.MAIN_MENU, GameState.Flow.WORLD_MAP, GameState.Flow.HUB, GameState.Flow.PUZZLE,
			GameState.Flow.RESULT, GameState.Flow.STUDIO],                           # T15 (BOOT 밖 전부)
}
## T14: 일시정지 중 허용 흐름 호출 = T5·T11·T12(·T16) · (P6-I0 CR-LG-5) 이야기 다시 보기 T6·T6c 꼴(허브 일시정지 메뉴 위 배움 노트 🎬 —
## open_world_map처럼 PAUSED를 지우고 요청 — _request). 그 밖 흐름 요청은 bad_transition
const ALLOWED_WHILE_PAUSED: Array[String] = ["open_world_map", "leave_stage", "back_to_main_menu", "replay_world_intro", "replay_world_complete"]
## T13: 시험 씬은 디버그·test 프로필만(릴리스 = not_allowed)
const TEST_SCENE_PROFILES: Array[StringName] = [&"debug", &"test", &"dev_scene"]
const LEAVE_TARGETS: Array[Route.Kind] = [Route.Kind.HUB, Route.Kind.WORLD_MAP, Route.Kind.MAIN_MENU]
## GM-8 Route args 키·값(ARCHITECTURE §5.14.2 — 허브 WorldHubController가 읽는다)
const ARG_WORLD_COMPLETE: String = "world_complete"
const ARG_PLAY_CUTSCENE: String = "play_cutscene"
const ARG_CUTSCENE_TRIGGER: String = "cutscene_trigger"
const TRIGGER_WORLD_COMPLETE: StringName = &"world_complete"
const THEN_ENDING: StringName = &"ending"
const THEN_WORLD_MAP: StringName = &"world_map"

var _studio_back: Dictionary = {}          # (0.4.0) 스튜디오 퍼즐에서 돌아갈 Route.studio args
var _save: SaveManager
var _worlds: WorldManager
var _stages: StageManager
var _missions: MissionService
var _platform: PlatformPort
var _logger: BokoLog
var _config: AppConfig
var _profiles: ProfileService = null

var _flow: GameState.Flow = GameState.Flow.BOOT
var _overlays: Dictionary = {}          # GameState.Overlay → true
var _pending: Route = null              # 전환 중인 Route(GM-1·GM-2)
var _current_route: Route = null        # 마지막으로 끝난 전환
var _current_world: StringName = &""
var _current_anchor: StringName = &""
var _last_result: StageResult = null
var _last_grant: RewardGrant = null
var _quitting: bool = false
var _pending_world_complete: StringName = &""   # GM-8 대기 값(T8이 정하고 T10·T11이 쓴다)


func _init(save: SaveManager, worlds: WorldManager, stages: StageManager, missions: MissionService,
		platform: PlatformPort, logger: BokoLog, config: AppConfig) -> void:
	_save = save
	_worlds = worlds
	_stages = stages
	_missions = missions
	_platform = platform
	_logger = logger
	_config = config if config != null else AppConfig.new()
	if _stages != null:
		_stages.stage_evaluated.connect(_on_stage_evaluated)


# --- 조회 ---
func get_state() -> GameState.Flow:
	return _flow


func has_overlay(overlay: GameState.Overlay) -> bool:
	return _overlays.has(overlay)


## 전환 중이면 그 Route, 아니면 null
func get_pending_route() -> Route:
	return _pending


func is_transitioning() -> bool:
	return _pending != null


## 메인 메뉴 「이어하기」 표시 = SaveManager.has_progress()
func has_save() -> bool:
	return _save != null and _save.has_progress()


## 진행 기록 없음 ∧ ui_state.tutorial_done == false
func is_first_run() -> bool:
	if has_save():
		return false
	return not (_save != null and _save.get_progress_view().is_tutorial_done())


## HUB·PUZZLE·RESULT에서, 그 밖 &""
func get_current_world_id() -> StringName:
	if _flow == GameState.Flow.HUB or _flow == GameState.Flow.PUZZLE or _flow == GameState.Flow.RESULT:
		return _current_world
	return &""


## RESULT일 때 보상 화면이 읽는다(그 밖 null)
func get_last_result() -> StageResult:
	return _last_result if _flow == GameState.Flow.RESULT else null


func get_last_grant() -> RewardGrant:
	return _last_grant if _flow == GameState.Flow.RESULT else null


# --- 흐름 요청 ---
## T1 — App.boot()의 마지막(§6.1). T1d: 디버그 빌드만 AppConfig.start_route(&"hub" | &"stage:<id>"), 실패·릴리스 = T1
func start() -> void:
	if _gate("start") != null:
		return
	var route: Route = null
	if _config.start_route != &"":
		if _platform != null and _platform.is_debug_build():
			route = _start_route(String(_config.start_route))
		else:
			_warn("start_route ignored outside debug builds", {"start_route": String(_config.start_route)})
	if route == null:
		route = _menu_route(true)
	route.reason = &"start"
	_request(route)


## (0.6.0 — ADR-0031) 조립 루트가 넣는다(ProfileService는 저장 · 스튜디오 · 진행 서비스를 받으므로 이 관리자보다 나중에 만들어진다)
func set_profiles(profiles: ProfileService) -> void:
	_profiles = profiles


## T21 — 놀이 친구를 바꾸고 메인 메뉴를 새로 연다(그 친구의 이어하기 · 보코 · 언어로). profile &"" = 새 친구(별명 묻기부터).
## 실패 code: _gate의 것 + ProfileService.switch_to / start_new의 것(그때는 아무것도 바뀌지 않는다)
func play_as(profile: StringName) -> Result:
	var g: Result = _gate("play_as")
	if g != null:
		return g
	if _profiles == null:
		return Result.failure_code(&"profile_unknown", "no profile service")
	var r: Result = _profiles.start_new() if profile == &"" else _profiles.switch_to(profile)
	if not r.ok:
		return r
	_last_result = null
	_last_grant = null
	_drop_world_complete("play_as")
	var route: Route = _menu_route(false)
	route.reason = &"play_as"
	_request(route)
	return Result.success(r.value)


## 메인 메뉴 Route. ask = 켤 때: 친구가 둘 이상이면 "누가 놀까?"를 위에 띄운다
func _menu_route(ask: bool) -> Route:
	var args: Dictionary = {"first_run": is_first_run()}
	if ask and _profiles != null and _profiles.count() > 1:
		args["choose_profile"] = true
	return Route.main_menu(args)


## T2 — Core 데이터·Core 카탈로그 실패, 단일 인스턴스 held(§8 "프로그래밍 버그", LK-5)
func report_boot_failure(error: BokoError) -> void:
	if _gate("report_boot_failure") != null:
		return
	var e: BokoError = error if error != null else BokoError.make(&"boot_failed", "boot failure without an error")
	var route: Route = Route.boot_error(e)
	route.reason = &"boot_failure"
	if _logger != null:
		_logger.error(&"boot", "boot failure", {"code": e.code})
	_request(route)


## T3 — code: &"no_save". last_location.stage_id에 초안이 있고 열 수 있으면 퍼즐, 아니면 허브, 월드가 미등록·잠김이면 월드맵(SV-7)
func continue_game() -> Result:
	var g: Result = _gate("continue_game")
	if g != null:
		return g
	if not has_save():
		return Result.failure_code(&"no_save", "there is no saved progress to continue")
	var loc: Dictionary = _last_location()
	var route: Route = null
	if not loc.is_empty():
		var sid: StringName = loc["stage_id"]
		if sid != &"" and not _save.get_draft(sid).is_empty() and _stages != null and _stages.check_open(sid).ok \
				and _world_enterable(StringName(Ids.namespace_of(String(sid)))):
			var opened: Result = _stages.open_stage(sid)
			if opened.ok:
				route = Route.puzzle(opened.value)
				_current_anchor = loc["anchor"]   # 퍼즐을 떠나 허브로 돌아갈 자리(GM-5 기록도 이 값)
		if route == null and _world_enterable(loc["world_id"]):
			route = Route.hub(loc["world_id"], loc["anchor"])
	if route == null:
		route = Route.world_map()
	route.reason = &"continue"
	_request(route)
	return Result.success(route)


## T4 — code: &"no_world"(열린 월드 0 — 메인 메뉴 유지 + 안내)
func finish_first_run() -> Result:
	var g: Result = _gate("finish_first_run")
	if g != null:
		return g
	var wid: StringName = _worlds.get_first_world_id() if _worlds != null else &""
	if wid == &"":
		return Result.failure_code(&"no_world", "no world can be entered")
	var route: Route = Route.hub(wid)
	route.reason = &"first_run"
	_request(route)
	return Result.success(route)


## T5
func open_world_map() -> Result:
	var g: Result = _gate("open_world_map")
	if g != null:
		return g
	var route: Route = Route.world_map()
	route.reason = &"open_world_map"
	_request(route)
	return Result.success(route)


## T6 — code: WorldManager.check_enter의 값(world_unknown · world_locked · world_unavailable)
func enter_world(world_id: StringName, anchor: StringName = &"") -> Result:
	var g: Result = _gate("enter_world")
	if g != null:
		return g
	if _worlds == null:
		return Result.failure_code(&"world_unknown", "no world manager")
	var chk: Result = _world_check(world_id)
	if not chk.ok:
		_warn("enter_world rejected", {"world_id": String(world_id), "code": String(chk.error.code)})
		return chk
	var route: Route = Route.hub(world_id, anchor)
	route.reason = &"enter_world"
	_request(route)
	return Result.success(route)


## (보조 — P4-I1, P4-U CR-U1) 월드맵 「🎬 이야기 다시 보기」(UI_UX_SPEC §2.4 다시 보기 · WF-03): WORLD_MAP에서 T6과 같은 입구 검사 → 그 섬 허브 +
## route.args {"play_cutscene": world.json hub.intro_cutscene}(허브가 진행을 바꾸지 않고 그 컷신을 튼다 — P4-H CR-H2 ⑥). 첫 진입 기록은 남기지 않는다.
## code: T6의 값(world_unknown · world_locked · world_unavailable) · &"no_intro"(그 섬에 오프닝 컷신이 없음) · &"not_entered"(아직 들어간 적 없는 섬 —
## 처음 보는 오프닝은 첫 진입 흐름 몫이다)
func replay_world_intro(world_id: StringName) -> Result:
	var g: Result = _gate("replay_world_intro")
	if g != null:
		return g
	if _worlds == null:
		return Result.failure_code(&"world_unknown", "no world manager")
	var chk: Result = _world_check(world_id)
	if not chk.ok:
		_warn("replay_world_intro rejected", {"world_id": String(world_id), "code": String(chk.error.code)})
		return chk
	var w: RegisteredWorld = _worlds.check_enter(world_id).value as RegisteredWorld
	var script_id: StringName = w.world.hub_intro_cutscene if w != null and w.world != null else &""
	if script_id == &"":
		return Result.failure_code(&"no_intro", "this world has no intro cutscene", "", {"world_id": String(world_id)})
	if _save == null or _save.get_progress_view().get_world_record(world_id).get("first_entered_at", null) == null:
		return Result.failure_code(&"not_entered", "the intro is replayed only after the first entry", "", {"world_id": String(world_id)})
	var route: Route = Route.hub(world_id)
	route.args = {"play_cutscene": script_id}
	route.reason = &"replay_world_intro"
	_request(route)
	return Result.success(route)


## T7 — code: StageManager.check_open의 값(stage_unknown · stage_locked · world_unavailable). 전환 = tile_flip
## v0.9.5(Queen D-056 C-4 — P3-G 단계 3): 출발에 시험 씬(Flow = MAIN_MENU + 마지막 전환 TEST_SCENE)도 — profile ∈ TEST_SCENE_PROFILES만
## (T13과 같은 규칙), 그 밖 프로필의 시험 씬 = failure(&"not_allowed"). P3에는 월드맵·허브 화면이 없어 디버그 시험 씬의 「견본 퍼즐 열기」가
## 퍼즐로 가는 길이다.
func enter_stage(stage_id: StringName) -> Result:
	if _in_test_scene() and _pending == null and not _quitting and not TEST_SCENE_PROFILES.has(_config.profile):
		_warn("enter_stage from the test scene is not allowed in this profile", {"profile": String(_config.profile)})
		return Result.failure_code(&"not_allowed", "entering a stage from the test scene is only allowed in debug/test profiles")
	var g: Result = _gate("enter_stage")
	if g != null:
		return g
	if _stages == null:
		return Result.failure_code(&"stage_unknown", "no stage manager")
	var chk: Result = _stages.check_open(stage_id)
	if not chk.ok:
		_warn("enter_stage rejected", {"stage_id": String(stage_id), "code": String(chk.error.code)})
		return chk
	var wchk: Result = _runtime_world_check(stage_id)
	if not wchk.ok:
		return wchk
	var opened: Result = _stages.open_stage(stage_id)
	if not opened.ok:
		return opened
	var route: Route = Route.puzzle(opened.value)
	route.reason = &"enter_stage"
	_drop_world_complete("enter_stage")   # GM-8 ④ 버림(T7 — 다른 스테이지 열기)
	_request(route)
	return Result.success(route)


## T19(0.4.0 — ADR-0029) — 월드맵 「스튜디오」. 잠겼으면 부르지 않는다(StudioService.is_unlocked — 화면 몫)
func open_studio(args: Dictionary = {}) -> Result:
	var g: Result = _gate("open_studio")
	if g != null:
		return g
	var route: Route = Route.studio(args)
	route.reason = &"open_studio"
	_request(route)
	return Result.success(route)


## T20(0.4.0 — ADR-0029) — 스튜디오 스테이지를 퍼즐로(StudioService.playable_stage가 만든 것). 떠나면(T11) 언제나 스튜디오로 돌아온다:
## back_args = 그때의 Route.studio args
func play_studio_stage(stage: StageDefinition, title_args: Dictionary = {}, back_args: Dictionary = {}) -> Result:
	var g: Result = _gate("play_studio_stage")
	if g != null:
		return g
	var opened: Result = _stages.open_studio_stage(stage, title_args) if _stages != null \
			else Result.failure_code(&"stage_unknown", "no stage manager")
	if not opened.ok:
		return opened
	_studio_back = back_args.duplicate(true)
	var route: Route = Route.puzzle(opened.value)
	route.reason = &"play_studio_stage"
	_request(route)
	return Result.success(route)


## 스튜디오 퍼즐에서 돌아갈 자리를 바꾼다(완성한 뒤 = 고치기 화면 대신 목록)
func set_studio_back(args: Dictionary) -> void:
	_studio_back = args.duplicate(true)


## 지금(또는 막 닫힌) 퍼즐이 스튜디오 스테이지인가
func is_studio_play() -> bool:
	var session: StageSession = _stages.get_session() if _stages != null else null
	return session != null and session.is_studio


## T9 — 「다시 하기」: RESULT → PUZZLE(같은 세션, 씬 전환 없음 — GM-1 예외)
func dismiss_result() -> Result:
	var g: Result = _gate("dismiss_result")
	if g != null:
		return g
	_set_flow(GameState.Flow.PUZZLE)
	return Result.success(null)


## T10 — 같은 미션에 다음 스테이지가 있으면 close_stage(&"next") → open_stage → puzzle, 미션이 끝났으면 close_stage → hub + outro.
## 다음을 열 수 없으면 세션을 닫고 HUB(그 월드에 못 들어가면 WORLD_MAP)로 가며 **원인 코드를 그대로** 돌려준다(전이표 "다음이 잠김 →
## HUB로", N-D14 · F-03): check_open의 코드(stage_unknown · stage_locked · world_unavailable), 그리고 T7처럼 이번 실행 unavailable
## 월드는 WorldManager로 확인한 world_unavailable(F-16).
## **P4-A**: 다음 스테이지·미션 = MissionService.mission_for_stage·next_stage_in_mission(mission.stage_ids 순서), 미션 끝의 허브 도착 마커 =
## MissionService.hub_anchor_for_stage(미션 NPC의 world.json hub_anchor — GM-5 last_location.anchor). MissionService가 모르는 스테이지
## (미션 없음·레지스트리 없는 P1 조립)는 P1 규칙(같은 mission_id의 stage_list 다음 카드 · 마지막 허브 도착 마커) 그대로.
func next_stage() -> Result:
	var g: Result = _gate("next_stage")
	if g != null:
		return g
	if is_studio_play():
		return leave_stage()                      # 스튜디오에는 다음 스테이지가 없다
	var session: StageSession = _stages.get_session() if _stages != null else null
	var cur: StringName = session.stage.stage_id if session != null and session.stage != null else &""
	var mission: StringName = &""
	var next_id: StringName = &""
	var mission_def: MissionDefinition = _missions.mission_for_stage(cur) if _missions != null and cur != &"" else null
	if mission_def != null:
		mission = mission_def.mission_id
		next_id = _missions.next_stage_in_mission(cur)
	elif cur != &"" and _stages != null:
		var cards: Array[StageCard] = _stages.list_stage_cards(_current_world)
		var cur_index: int = -1
		for i: int in range(cards.size()):
			if cards[i].stage_id == cur:
				cur_index = i
				mission = cards[i].mission_id
		if mission != &"" and cur_index >= 0:
			for j: int in range(cur_index + 1, cards.size()):
				if cards[j].mission_id == mission:
					next_id = cards[j].stage_id
					break
	if _pending_world_complete != &"":
		return _write_world_complete_from_next(cur, mission, next_id, mission_def)
	if next_id != &"":
		var chk: Result = _stages.check_open(next_id)
		if chk.ok:
			chk = _runtime_world_check(next_id)
		if chk.ok:
			var opened: Result = _stages.open_stage(next_id)   # 열린 세션을 close_stage(&"next")로 먼저 닫는다
			if opened.ok:
				var pr: Route = Route.puzzle(opened.value)
				pr.reason = &"next_stage"
				_request(pr)
				return Result.success(pr)
			chk = opened
		_warn("next_stage could not open the next stage", {"stage_id": String(next_id),
				"code": String(chk.error.code) if chk.error != null else ""})
		_stages.close_stage(&"leave")
		_request(_hub_or_map(&"next_stage_locked", {}))
		return chk
	if _stages != null:
		_stages.close_stage(&"leave")
	if mission_def != null:
		var npc_anchor: StringName = _missions.hub_anchor_for_stage(cur)
		if npc_anchor != &"":
			_current_anchor = npc_anchor              # 미션 NPC 앞으로(T10 "hub(world, npc 마커)") — GM-5가 이 값을 기록
	var args: Dictionary = {"outro_mission": mission} if mission != &"" else {}
	var route: Route = _hub_or_map(&"mission_end", args)
	_request(route)
	return Result.success(route)


## T11 — to ∈ {HUB, WORLD_MAP, MAIN_MENU}. close_stage(&"leave") → 해당 Route. 허브 월드가 없으면 HUB 대신 WORLD_MAP
func leave_stage(to: Route.Kind = Route.Kind.HUB) -> Result:
	var g: Result = _gate("leave_stage")
	if g != null:
		return g
	if not LEAVE_TARGETS.has(to):
		_warn("leave_stage: target must be HUB, WORLD_MAP or MAIN_MENU", {"to": Route.kind_name(to)})
		return Result.failure_code(&"bad_transition", "leave_stage target must be HUB, WORLD_MAP or MAIN_MENU")
	var from_studio: bool = is_studio_play()
	if _stages != null:
		_stages.close_stage(&"leave")
	if from_studio and to != Route.Kind.MAIN_MENU:
		var back: Route = Route.studio(_studio_back)      # T11 — 스튜디오 스테이지는 섬 · 월드맵이 아니라 스튜디오로
		back.transition = &"tile_flip"
		back.reason = &"leave_stage"
		_request(back)
		return Result.success(back)
	var route: Route
	if _pending_world_complete != &"" and to != Route.Kind.MAIN_MENU:
		route = _world_complete_route(&"leave_stage", {})   # GM-8 ③ 씀(T11 HUB·WORLD_MAP — 미션 대사 없음)
	else:
		if to == Route.Kind.MAIN_MENU:
			_drop_world_complete("leave_stage_main_menu")   # GM-8 ④ 버림(다시 보기로 볼 수 있다)
		match to:
			Route.Kind.HUB:
				route = _hub_or_map(&"leave_stage", {})
			Route.Kind.WORLD_MAP:
				route = Route.world_map()
			_:
				route = Route.main_menu()
	route.reason = &"leave_stage"
	_request(route)
	return Result.success(route)


## T12 (+ T13 시험 씬에서 메인 메뉴로 돌아오기)
func back_to_main_menu() -> Result:
	var g: Result = _gate("back_to_main_menu")
	if g != null:
		return g
	var route: Route = Route.main_menu()
	route.reason = &"back_to_main_menu"
	_drop_world_complete("back_to_main_menu")   # GM-8 ④ 버림(T12)
	_request(route)
	return Result.success(route)


## T13 — 디버그·test 프로필만. 릴리스 = failure(&"not_allowed"). Phase 1 게이트 「기본 씬 전환」의 시험 씬(LK-T01)
func open_test_scene(scene_path: String) -> Result:
	var g: Result = _gate("open_test_scene")
	if g != null:
		return g
	if not TEST_SCENE_PROFILES.has(_config.profile):
		_warn("open_test_scene is not allowed in this profile", {"profile": String(_config.profile)})
		return Result.failure_code(&"not_allowed", "test scenes are only allowed in debug/test profiles")
	if scene_path.is_empty():
		return Result.failure_code(&"bad_transition", "test scene path is empty")
	var route: Route = Route.test_scene(scene_path)
	route.reason = &"test_scene"
	_request(route)
	return Result.success(route)


## T14(PAUSED — HUB·PUZZLE·RESULT)·T15(SETTINGS — BOOT 밖 전부). 같은 값이면 ok(신호 없음). 끄기는 언제나 허용.
func set_overlay(overlay: GameState.Overlay, active: bool) -> Result:
	if _quitting:
		return _reject("set_overlay", &"bad_transition")
	if _pending != null:
		return _reject("set_overlay", &"transition_busy")
	if has_overlay(overlay) == active:
		return Result.success(null)
	if active:
		var key: String = "pause" if overlay == GameState.Overlay.PAUSED else "settings"
		if not (ALLOWED_FLOWS[key] as Array).has(_flow) and not (overlay == GameState.Overlay.PAUSED and _in_test_scene()):
			return _reject("set_overlay", &"bad_transition")
		_overlays[overlay] = true
	else:
		_overlays.erase(overlay)
	overlay_changed.emit(overlay, active)
	return Result.success(null)


## T16 — 열린 세션 close_stage(&"quit") → (PAUSED 해제) → save.flush() → platform.release_instance_lock() → platform.request_quit(0).
## 저장 실패는 로그만 남기고 종료. 창 닫기 요청도 여기로(App). 두 번째 호출은 무시.
func request_quit() -> void:
	if _quitting:
		return
	_quitting = true
	_drop_world_complete("request_quit")   # GM-8 ④ 버림(T16 — 다시 켜면 다시 틀지 않는다, 다시 보기로)
	if _stages != null:
		_stages.close_stage(&"quit")
	_clear_pause()
	if _save != null:
		var err: Error = _save.flush()
		if err != OK:
			_warn("flush before quit failed; quitting anyway", {"error": err})
	if _platform != null:
		_platform.release_instance_lock()
		_platform.request_quit(0)


# --- SceneManager가 부른다 ---
## Flow 확정 + state_changed(GM-1). 대기 중인 Route가 아니면 무시. HUB·PUZZLE이면 위치 기록(GM-5)
func on_route_finished(route: Route) -> void:
	if route == null or route != _pending:
		_debug("on_route_finished ignored (not the pending route)", {"route": route.to_dict() if route != null else {}})
		return
	_pending = null
	_current_route = route
	match route.kind:
		Route.Kind.HUB:
			_current_world = route.world_id
			_current_anchor = route.anchor
			if _save != null:
				_save.set_last_location(route.world_id, route.anchor, &"")
		Route.Kind.PUZZLE:
			_current_world = route.world_id
			if _save != null and not (route.session != null and route.session.is_studio):   # 「이어하기」는 섬으로만(STUDIO.md S-5)
				_save.set_last_location(route.world_id, _current_anchor, route.stage_id)
		Route.Kind.TEST_SCENE:
			pass
		_:
			_current_world = &""
			_current_anchor = &""
	_set_flow(route.target_flow())


## T18 대체 경로. 대기 중인 Route가 아니면 무시.
## HUB 실패 → report_entry_failure + 안내 + world_map / PUZZLE 실패 → 세션 close + 이전 Flow의 Route /
## WORLD_MAP·MAIN_MENU 실패 → boot_error(e) / BOOT_ERROR 화면도 실패 → platform.request_quit(3) / TEST_SCENE 실패 → main_menu(N-D15)
func on_route_failed(route: Route, error: BokoError) -> void:
	if route == null or route != _pending:
		_debug("on_route_failed ignored (not the pending route)", {})
		return
	_pending = null
	var e: BokoError = error if error != null else BokoError.make(&"route_failed", "route failed without an error")
	_warn("route failed", {"route": route.to_dict(), "code": String(e.code)})
	_drop_world_complete("route_failed")   # GM-8 ④ 버림(T18)
	var fallback: Route = null
	match route.kind:
		Route.Kind.HUB:
			if _worlds != null:
				var details: Dictionary = e.args.duplicate(true) if e.args != null else {}
				details["reason"] = String(e.code)          # SceneManager 입구 검사 원인(marker_missing·scene_rules·probe_failed …)
				var issue := ModuleIssue.error(&"REF_ENTRY_SCENE_FAILED", "", "$",
						"entering world failed: %s" % String(e.code), details)
				_worlds.report_entry_failure(route.world_id, issue)
			fallback = Route.world_map()
			fallback.args = {"notice_key": "core.module.resting.title", "world_id": route.world_id}
		Route.Kind.PUZZLE:
			if _stages != null:
				_stages.close_stage(&"error")
			fallback = _route_for_flow(_flow)
		Route.Kind.BOOT_ERROR:
			if _platform != null:
				_platform.request_quit(3)
			return
		Route.Kind.TEST_SCENE:
			fallback = Route.main_menu()
		Route.Kind.STUDIO:
			fallback = Route.world_map()
		_:
			fallback = Route.boot_error(e)
	fallback.reason = &"fallback"
	_request(fallback)


# ------------------------------------------------------------------------------------------------
## 전이표 문지기: 허용이면 null, 아니면 failure(값을 바꾸지 않음) + WARN
func _gate(op: String) -> Result:
	if _quitting:
		return _reject(op, &"bad_transition")
	if _pending != null:
		return _reject(op, &"transition_busy")
	var allowed: Array = ALLOWED_FLOWS[op]
	var ok: bool = allowed.has(_flow)
	if op == "back_to_main_menu" and _in_test_scene():
		ok = true
	if op == "enter_stage" and _in_test_scene() and TEST_SCENE_PROFILES.has(_config.profile):
		ok = true                                                # T7 시험 씬 출발(C-4)
	if not ok:
		return _reject(op, &"bad_transition")
	if has_overlay(GameState.Overlay.PAUSED) and not ALLOWED_WHILE_PAUSED.has(op):
		return _reject(op, &"bad_transition")
	return null


func _reject(op: String, code: StringName) -> Result:
	_warn("flow request rejected", {"call": op, "flow": String(GameState.flow_name(_flow)), "code": code,
			"paused": has_overlay(GameState.Overlay.PAUSED)})
	return Result.failure_code(code, "%s is not allowed now (%s)" % [op, GameState.flow_name(_flow)], "",
			{"call": op, "flow": String(GameState.flow_name(_flow))})


## T14 떠나는 순서 ③④: PAUSED를 지우고(overlay_changed → Main이 같은 호출 안에서 트리 해제) 그다음 route_requested
func _request(route: Route) -> void:
	_clear_pause()
	_pending = route
	_debug("route requested", route.to_dict())
	route_requested.emit(route)


func _clear_pause() -> void:
	if has_overlay(GameState.Overlay.PAUSED):
		_overlays.erase(GameState.Overlay.PAUSED)
		overlay_changed.emit(GameState.Overlay.PAUSED, false)


func _set_flow(next: GameState.Flow) -> void:
	var prev: GameState.Flow = _flow
	_flow = next
	if next != GameState.Flow.RESULT:
		_last_result = null
		_last_grant = null
	if prev != next:
		state_changed.emit(prev, next)


func _in_test_scene() -> bool:
	return _flow == GameState.Flow.MAIN_MENU and _current_route != null and _current_route.kind == Route.Kind.TEST_SCENE


## progress.last_location(ProgressView — §5.14.7, F-06) → {world_id, anchor, stage_id}(StringName). world_id가 없거나 비면 {}.
func _last_location() -> Dictionary:
	if _save == null:
		return {}
	var l: Dictionary = _save.get_progress_view().get_last_location()
	var wid: Variant = l.get("world_id", "")
	if typeof(wid) != TYPE_STRING or String(wid).is_empty():
		return {}
	var anchor: Variant = l.get("anchor", "")
	var sid: Variant = l.get("stage_id", "")
	return {
		"world_id": StringName(wid),
		"anchor": StringName(anchor) if typeof(anchor) == TYPE_STRING else &"",
		"stage_id": StringName(sid) if typeof(sid) == TYPE_STRING else &"",
	}


## T7·T10: 런타임 unavailable(이번 실행 진입 실패)은 StageManager가 모른다 — WorldManager로 보충(N-D13, F-16). ok면 success(null)
func _runtime_world_check(stage_id: StringName) -> Result:
	var wid: StringName = StringName(Ids.namespace_of(String(stage_id)))
	if _worlds != null and _worlds.check_enter(wid).has_error_code(&"world_unavailable"):
		return Result.failure_code(&"world_unavailable", "stage's world failed to load in this run", "core.module.resting.title",
				{"world_id": String(wid)})
	return Result.success(null)


func _world_enterable(world_id: StringName) -> bool:
	return world_id != &"" and _worlds != null and _world_check(world_id).ok


## WorldManager.check_enter + 개발 잠금 무시(AppConfig.dev_unlock_all — 디버그 빌드의 개발 저장에서만, MODULE_SYSTEM §8.1 `--unlock-all`):
## world_locked만 통과시킨다(world_unknown·world_unavailable은 그대로). ok면 value = RegisteredWorld(check_enter와 같음)
func _world_check(world_id: StringName) -> Result:
	var chk: Result = _worlds.check_enter(world_id)
	if not chk.ok and chk.has_error_code(&"world_locked") and dev_unlock_active():
		_debug("world lock ignored (--unlock-all)", {"world_id": String(world_id)})
		return Result.success(null)
	return chk


## (P5-E1 — ARCHITECTURE §5.14.2 v0.9.15 전이표 T6c) 월드맵 「🎬 마지막 이야기」: WORLD_MAP에서 T6과 같은 입구 검사 → 그 섬 허브 +
## route.args {play_cutscene: world.json completion.cutscene, cutscene_trigger: &"world_complete"} · reason replay_world_complete. 허브는 진행을 바꾸지
## 않고 그 컷신을 틀고 그 허브에 머문다(끝 화면·월드맵 이동 없음 — UI_UX_SPEC §2.4 다시 보기). 대기 값(GM-8)과 무관.
## code: T6의 값(world_unknown · world_locked · world_unavailable) · &"no_complete_cutscene"(그 섬에 완료 컷신이 없음) · &"not_completed"(그 월드 완료
## 기록 없음 — 처음 보는 완료 컷신은 GM-8 흐름 몫). 거절이면 Route 없음
func replay_world_complete(world_id: StringName) -> Result:
	var g: Result = _gate("replay_world_complete")
	if g != null:
		return g
	if _worlds == null:
		return Result.failure_code(&"world_unknown", "no world manager")
	var chk: Result = _world_check(world_id)
	if not chk.ok:
		_warn("replay_world_complete rejected", {"world_id": String(world_id), "code": String(chk.error.code)})
		return chk
	var w: RegisteredWorld = _registered(world_id)
	var script_id: StringName = w.world.completion_cutscene if w != null and w.world != null else &""
	if script_id == &"":
		return Result.failure_code(&"no_complete_cutscene", "this world has no world complete cutscene", "", {"world_id": String(world_id)})
	if _save == null or not _save.get_progress_view().is_world_completed(world_id):
		return Result.failure_code(&"not_completed", "the world complete cutscene is replayed only after the world is completed", "",
				{"world_id": String(world_id)})
	var route: Route = Route.hub(world_id)
	route.args = {ARG_PLAY_CUTSCENE: script_id, ARG_CUTSCENE_TRIGGER: TRIGGER_WORLD_COMPLETE}
	route.reason = &"replay_world_complete"
	_request(route)
	return Result.success(route)


## (P5-E1 — 규칙 GM-8) T8이 정해 두고 아직 쓰지 않은 월드 완료 흐름의 world_id(없으면 &"") — 보상 화면 한 줄·시험·진단
func get_pending_world_complete() -> StringName:
	return _pending_world_complete


## GM-8 ① — 이 지급이 그 월드를 처음 완료했고 그 월드가 completion.cutscene·completion.finale 중 하나를 선언했으면 그 world_id, 아니면 &""
func _world_complete_target(grant: RewardGrant) -> StringName:
	if grant == null or grant.world_completed == &"":
		return &""
	var w: RegisteredWorld = _registered(grant.world_completed)
	if w == null or w.world == null:
		return &""
	if w.world.completion_cutscene == &"" and not w.world.completion_finale:
		return &""
	return grant.world_completed


## GM-8 Route args.world_complete 값 {script_id: completion.cutscene(없으면 &""), then: &"ending"(finale) | &"world_map"}
func _world_complete_value(world_id: StringName) -> Dictionary:
	var w: RegisteredWorld = _registered(world_id)
	var script_id: StringName = w.world.completion_cutscene if w != null and w.world != null else &""
	var finale: bool = w != null and w.world != null and w.world.completion_finale
	return {"script_id": script_id, "then": THEN_ENDING if finale else THEN_WORLD_MAP}


## GM-8 ③ 씀: 대기 중인 월드의 허브(tile_flip) + args.world_complete(+ extra — T10의 outro_mission) → 대기 값을 지운다.
## 그 월드에 지금 들어갈 수 없으면(이번 실행 진입 실패 등) 월드맵 — 흐름은 버린다(다시 보기로 볼 수 있다, DEBUG 1줄)
func _world_complete_route(reason: StringName, extra: Dictionary) -> Route:
	var wid: StringName = _pending_world_complete
	_pending_world_complete = &""
	var route: Route
	if _world_enterable(wid):
		route = Route.hub(wid, _current_anchor if wid == _current_world else &"")
		route.transition = &"tile_flip"
		route.args = extra.duplicate(true)
		route.args[ARG_WORLD_COMPLETE] = _world_complete_value(wid)
	else:
		_debug("world complete flow dropped (world cannot be entered)", {"world_id": String(wid)})
		route = Route.world_map()
	route.reason = reason
	return route


## T10 + GM-8 ③: 다음 스테이지를 열지 않는다 — close_stage(&"leave") → 그 월드 허브(미션이 끝났으면 그 NPC 마커 + outro_mission) + world_complete
func _write_world_complete_from_next(cur: StringName, mission: StringName, next_id: StringName,
		mission_def: MissionDefinition) -> Result:
	if _stages != null:
		_stages.close_stage(&"leave")
	var extra: Dictionary = {}
	if next_id == &"" and mission != &"":
		extra["outro_mission"] = mission
		if mission_def != null:
			var npc_anchor: StringName = _missions.hub_anchor_for_stage(cur)
			if npc_anchor != &"":
				_current_anchor = npc_anchor
	var route: Route = _world_complete_route(&"world_complete", extra)
	_request(route)
	return Result.success(route)


## GM-8 ④ 버림 — 대기 값이 있었으면 DEBUG 1줄(where = 부른 자리)
func _drop_world_complete(where: String) -> void:
	if _pending_world_complete == &"":
		return
	_debug("world complete flow dropped", {"world_id": String(_pending_world_complete), "at": where})
	_pending_world_complete = &""


## 등록된(지금 들어갈 수 있는) 월드 — check_enter의 값(없거나 못 들어가면 null)
func _registered(world_id: StringName) -> RegisteredWorld:
	if _worlds == null or world_id == &"":
		return null
	var r: Result = _worlds.check_enter(world_id)
	return r.value as RegisteredWorld if r.ok else null


## (보조 — P4-G) 개발 잠금 무시가 켜졌는가: AppConfig.dev_unlock_all ∧ 디버그 빌드(릴리스 = 늘 false — 조립 루트도 릴리스에서는 켜지 않는다)
func dev_unlock_active() -> bool:
	return _config.dev_unlock_all and _platform != null and _platform.is_debug_build()


## 퍼즐을 떠나 허브로: 지금 월드에 들어갈 수 없으면(미등록·단독 실행 등) 월드맵(T11). 허브↔퍼즐 = tile_flip
func _hub_or_map(reason: StringName, args: Dictionary) -> Route:
	var route: Route
	if _world_enterable(_current_world):
		route = Route.hub(_current_world, _current_anchor)
		route.transition = &"tile_flip"
	else:
		route = Route.world_map()
	route.args = args.duplicate(true)
	route.reason = reason
	return route


## T18 PUZZLE 실패의 "이전 Flow의 Route"
func _route_for_flow(flow: GameState.Flow) -> Route:
	match flow:
		GameState.Flow.HUB, GameState.Flow.PUZZLE, GameState.Flow.RESULT:
			return _hub_or_map(&"fallback", {})
		GameState.Flow.WORLD_MAP:
			return Route.world_map()
		GameState.Flow.STUDIO:
			return Route.studio(_studio_back)
	return Route.main_menu()


## T1d 시작 경로 해석 — 실패면 null(→ T1). MODULE_SYSTEM §8.1 문법 world_map | hub | stage:<stage_id>(P4-G: world_map 더함)
func _start_route(spec: String) -> Route:
	if spec == "world_map":
		return Route.world_map()
	if spec == "hub":
		if _worlds != null:
			for card: WorldCard in _worlds.list_world_cards():
				return Route.hub(card.world_id)
		_warn("start_route hub: no registered world", {})
		return null
	if spec.begins_with("stage:"):
		var sid: StringName = StringName(spec.substr(6))
		if _stages != null:
			var opened: Result = _stages.open_stage(sid)
			if opened.ok:
				var session: StageSession = opened.value
				_current_world = session.world_id
				return Route.puzzle(session)
			_warn("start_route stage could not be opened", {"stage_id": String(sid), "code": String(opened.error.code)})
		return null
	_warn("start_route not understood", {"start_route": spec})
	return null


## T8 — 성공한 평가면 PUZZLE → RESULT(Route 없음). 실패한 평가는 PUZZLE 그대로. 전환 중이면 무시
func _on_stage_evaluated(result: StageResult, grant: RewardGrant) -> void:
	if result == null or not result.success:
		return
	if _flow != GameState.Flow.PUZZLE or _pending != null:
		return
	_last_result = result
	_last_grant = grant
	var target: StringName = _world_complete_target(grant)
	if target != &"":
		_pending_world_complete = target                     # GM-8 ① 정함 — 다시 하기(T9) 뒤 다른 성공이 와도 덮어쓰지 않는다(빈 값이면 그대로)
		_debug("world complete flow pending", {"world_id": String(target)})
	var prev: GameState.Flow = _flow
	_flow = GameState.Flow.RESULT
	state_changed.emit(prev, _flow)


func _warn(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.warn(&"scene", message, data)


func _debug(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.debug(&"scene", message, data)
