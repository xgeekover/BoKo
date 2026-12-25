class_name HookHost
extends Node
## 허브·컷신·대화 화면이 모듈 훅을 부를 때 거치는 유일한 길(ARCHITECTURE §5.12.4 — 공개 시그니처 그대로, P4-H 구현).
## - 훅 생성 = ModuleScriptLoader(builtin · 선언 · 모듈 안 · **텍스트 검사 통과 뒤에만 load()**). 생성 실패 = HOOK_LOAD_FAILED 보고 +
##   그 script_id를 이번 실행 동안 다시 시도하지 않음(MODULE_SYSTEM §6.2). 모듈은 격리하지 않는다.
## - 호출마다(훅 메서드·예약 콜백) 전후 Logger 오류 수(BokoLog.engine_error_count) 비교 — 늘면 HOOK_RUNTIME_ERROR, 그 훅을 이번 실행 동안 끔(S-9).
##   ClockPort로 걸린 시간: 50 ms 초과 = 경고, 500 ms 초과 = 경고 후 HOOK_TIMEOUT으로 끔(H-6).
##   **훅 생성**(로더 instantiate — load()·new(), new()가 멤버 초기화식을 돌린다)도 같은 계측(P4-FS — R-α RA-02): 넘으면 그 훅을 쓰지 않고 끈다.
## - 파사드 사용량 상한(H-5): schedule 대기 32·최소 간격 0.05 s · spawn_effect 동시 16 · show_bubble 대기열 8 · 훅 자신의 메서드가 아닌 Callable
##   (람다·bind·남의 객체) 거부 → 그 호출만 무시 + HOOK_FACADE_REJECTED(경고).
## - 컷신: 제한 시간 60 s 안에 finish()가 없으면 HOOK_TIMEOUT · 강제 종료 · 흐름 계속. 건너뛰기는 언제나(skip_cutscene — 훅 on_skipped).
##   훅이 없거나(선언 없음·로드 실패) 실행 오류(S-9)면 **Core 기본 그림 카드 + 자막 키 차례**(`<module_id>.cutscene.<script_id>.1`부터 키가 없을
##   때까지 — Queen D-074 Q-P4-9, 실패 경로 전용). 끝나면 cutscene_finished(script_id, skipped) — 파사드 무효화 · 예약 취소 · 옮긴 배우 되돌림 ·
##   컷신 배우(core.rig.*) 지움 · 카메라 따라가기로.
## - 시간 = ClockPort 시계에서 트리 일시정지 동안을 뺀 값(NOTIFICATION_PAUSED/UNPAUSED) — 일시정지 중 예약·60 s 제한이 흐르지 않는다.
##   _process가 tick()을 부른다(시험은 FakeClock.advance 뒤 tick()을 직접).
## - 움직임 줄이기(accessibility.reduce_motion)면 한 번 터지는 효과(spawn_effect)를 건너뛴다(UX-R20 — P4-W N-W08). 카메라 컷은 CameraController가.
## - 퍼즐 모드에서는 아무것도 부르지 않는다(S-8·GM-6 — 이 노드는 허브 씬 안에만 있다).
## 더한 공개 보조(정본에 없는 이름 — 메모 기록): skip_cutscene · is_cutscene_playing · set_cutscene_view · set_dialogue_view ·
##   run_dialogue_finished · tick · is_script_disabled · get_line_log · get_call_log · get_hook_now_msec · get_create_log(P4-FS).

signal cutscene_finished(script_id: StringName, skipped: bool)

const LOG_CATEGORY: StringName = &"module"
const CUTSCENE_TIMEOUT_MS: int = 60000
const CALL_WARN_MS: int = 50
const CALL_DISABLE_MS: int = 500
const SCHEDULE_MAX_PENDING: int = 32
const SCHEDULE_MIN_SEC: float = 0.05
const EFFECT_MAX_ALIVE: int = 16
const BUBBLE_MAX_QUEUE: int = 8
const BUBBLE_SEC: float = 3.0
const FALLBACK_LINE_SEC: float = 5.0
const FALLBACK_MAX_LINES: int = 64
const ACTOR_BOKO: StringName = &"boko"
const ACTOR_NARRATOR: StringName = &"narrator"
const RIG_KEY_PREFIX: String = "core.rig."
const FX_KEY_PREFIX: String = "core.fx."
const SFX_KEY_PREFIX: String = "core.sfx."
const BOKO_NAME_KEY: String = "core.ui.hub.boko_name"
const CODE_LOAD_FAILED: StringName = &"HOOK_LOAD_FAILED"
const CODE_RUNTIME_ERROR: StringName = &"HOOK_RUNTIME_ERROR"
const CODE_TIMEOUT: StringName = &"HOOK_TIMEOUT"
const CODE_REJECTED: StringName = &"HOOK_FACADE_REJECTED"
## 실행 범위 상태(끈 훅 · 진행 스냅샷)를 AppServices 메타에 둔다 — SceneManager가 허브마다 HookHost를 새로 만들어도(P4-G CR-G2)
## "이번 실행 동안 다시 시도하지 않음"(MODULE_SYSTEM §6.2)·on_progress_changed 판단이 이어진다. services가 없으면 이 노드 안에만
const RUN_STATE_META: StringName = &"boko_hook_run_state"

var _services: AppServices = null
var _loader: ModuleScriptLoader = null
var _hub: WorldHubController = null       # 허브 컨트롤러(배우·카메라·마커) — run_hub_entered의 hub_root가 그것일 때
var _content: Node3D = null               # 마커를 찾는 허브 씬(모듈 entry_scene 인스턴스)
var _hub_session: HookSession = null
var _cutscene: HookSession = null
var _dialogue: HookSession = null
var _cutscene_view: CutsceneOverlay = null
var _dialogue_view: DialogueBox = null
var _hooks: Dictionary = {}               # "<module_id>/<script_id>" → ModuleScriptHook(월드에 있는 동안 재사용)
var _disabled: Dictionary = {}            # "<module_id>/<script_id>" → code(이번 실행 동안 다시 부르지 않음 — 실행 범위 상태, 아래)
var _timers: Array[Dictionary] = []       # {session, due, callable, core: bool, seq}
var _seq: int = 0
var _pause_offset: int = 0
var _paused_at: int = -1
var _last_progress: Dictionary = {}       # world_id → HubProgressView 사전(다음 진입 때 on_progress_changed 판단 — 실행 범위 상태)
var _released: bool = false
var _bubble_queue: Array[Dictionary] = []
var _bubble_node: Label3D = null
var _call_log: Array[Dictionary] = []     # {script_id, method, ms} — 시험·진단
var _create_log: Array[Dictionary] = []   # {script_id, ms, errors, created} — 훅 생성(로더 instantiate) 계측(RA-02)
var _line_log: PackedStringArray = PackedStringArray()   # 보인 자막 키(훅·대체 모두) — 시험·진단


func _init() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


func setup(services: AppServices, loader: ModuleScriptLoader) -> void:
	_services = services
	_bind_run_state()
	_loader = loader
	if _loader == null:
		_loader = ModuleScriptLoader.new()
	if _loader.get_rules() == null and services != null:
		_loader.set_rules(services.script_rules)
	if services != null:
		_loader.set_logger(services.logger)


func get_loader() -> ModuleScriptLoader:
	return _loader


func _process(_delta: float) -> void:
	tick()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		_paused_at = _clock_now()
	elif what == NOTIFICATION_UNPAUSED and _paused_at >= 0:
		_pause_offset += maxi(_clock_now() - _paused_at, 0)
		_paused_at = -1


# ------------------------------------------------------------------------------------------------ 허브
## 허브 씬이 트리에 붙고 마커 배치가 끝난 직후 1회(world.json hub.presentation_hook). hub_root = WorldHubController(또는 마커만 있는 허브 씬)
func run_hub_entered(world: WorldDefinition, hub_root: Node3D) -> void:
	_released = false
	_bind_hub(hub_root)
	if world == null:
		return
	var view: HubProgressView = _progress_view(world)
	var before: Variant = _last_progress.get(world.world_id, null)
	_last_progress[world.world_id] = _view_dict(view)
	if world.hub_presentation_hook == &"":
		return
	if _hub_session != null:
		_end_session(_hub_session)
	var session: HookSession = _open_session(world, world.hub_presentation_hook, HookSession.KIND_HUB)
	if session == null:
		return
	_hub_session = session
	session.facade = HubFacadeImpl.new(self, session)
	var hook: HubPresentationHook = session.hook as HubPresentationHook
	var facade: HubFacade = session.facade as HubFacade
	if not _guard(session, &"on_hub_entered", hook.on_hub_entered.bind(facade, view)):
		return
	if before != null and before != _last_progress[world.world_id]:
		_guard(session, &"on_progress_changed", hook.on_progress_changed.bind(facade, _progress_view(world)))


# ------------------------------------------------------------------------------------------------ 컷신
## 끝나면 cutscene_finished(script_id, skipped). 이미 재생 중이면 무시(경고)
func run_cutscene(world: WorldDefinition, script_id: StringName, context: CutsceneContext) -> void:
	if world == null or script_id == &"":
		cutscene_finished.emit(script_id, false)
		return
	if _cutscene != null:
		_warn("cutscene already playing — request ignored", {"script_id": String(script_id)})
		return
	var ctx: CutsceneContext = context if context != null else CutsceneContext.new()
	if ctx.cutscene_id == &"":
		ctx.cutscene_id = script_id
	var session: HookSession = _open_session(world, script_id, HookSession.KIND_CUTSCENE)
	if session == null:
		_start_fallback(world, script_id, ctx)
		return
	session.context = ctx
	session.started_ms = get_hook_now_msec()
	session.facade = CutsceneFacadeImpl.new(self, session)
	_cutscene = session
	var hook: CutsceneHook = session.hook as CutsceneHook
	if not _guard(session, &"play", hook.play.bind(session.facade as CutsceneFacade, ctx)):
		_switch_to_fallback(session)


## 아이가 건너뛰기(⏭·Esc)를 눌렀다 — 훅 on_skipped(그 전에 파사드 무효) → cutscene_finished(id, true)
func skip_cutscene() -> void:
	var s: HookSession = _cutscene
	if s == null:
		return
	s.valid = false
	_cancel_timers(s)
	if s.hook != null and not _is_disabled_session(s):
		var hook: CutsceneHook = s.hook as CutsceneHook
		_guard(s, &"on_skipped", hook.on_skipped)
	_finish_cutscene(s, true)


func is_cutscene_playing() -> bool:
	return _cutscene != null


## 지금 컷신이 대체(그림 카드) 경로인지
func is_cutscene_fallback() -> bool:
	return _cutscene != null and _cutscene.fallback


## 컷신 자막·페이드·그림 카드·건너뛰기를 그리는 오버레이(UIManager `cutscene` 화면 또는 허브가 만든 것). null이면 그리지 않고 흐름만
func set_cutscene_view(view: CutsceneOverlay) -> void:
	if _cutscene_view != null and is_instance_valid(_cutscene_view):
		if _cutscene_view.skip_requested.is_connected(skip_cutscene):
			_cutscene_view.skip_requested.disconnect(skip_cutscene)
		if _cutscene_view.advance_requested.is_connected(_on_view_advance):
			_cutscene_view.advance_requested.disconnect(_on_view_advance)
	_cutscene_view = view
	if view != null:
		view.skip_requested.connect(skip_cutscene)
		view.advance_requested.connect(_on_view_advance)


# ------------------------------------------------------------------------------------------------ 대화
## 대사 한 줄을 보여 주기 직전(world.json npcs[].dialogue_hook). 훅이 없으면 아무것도 하지 않는다(기본 말풍선)
func run_dialogue_line(world: WorldDefinition, npc: NpcDefinition, line_index: int, line_key: String) -> void:
	if world == null or npc == null or npc.dialogue_hook == &"":
		return
	if _dialogue == null or _dialogue.npc_id != npc.npc_id:
		if _dialogue != null:
			_end_session(_dialogue)
		_dialogue = _open_session(world, npc.dialogue_hook, HookSession.KIND_DIALOGUE)
		if _dialogue == null:
			return
		_dialogue.npc_id = npc.npc_id
		_dialogue.facade = DialogueFacadeImpl.new(self, _dialogue)
	var hook: NpcDialogueHook = _dialogue.hook as NpcDialogueHook
	_guard(_dialogue, &"on_line", hook.on_line.bind(_dialogue.facade as DialogueFacade, line_index, line_key))


## 대화가 끝났다(더한 보조 — NpcDialogueHook.on_dialogue_finished). 그 뒤 대화 파사드는 무효
func run_dialogue_finished(world: WorldDefinition, npc: NpcDefinition) -> void:
	if world == null or npc == null or _dialogue == null or _dialogue.npc_id != npc.npc_id:
		return
	var s: HookSession = _dialogue
	var hook: NpcDialogueHook = s.hook as NpcDialogueHook
	_guard(s, &"on_dialogue_finished", hook.on_dialogue_finished.bind(s.facade as DialogueFacade))
	_end_session(s)
	_dialogue = null


func set_dialogue_view(view: DialogueBox) -> void:
	_dialogue_view = view


# ------------------------------------------------------------------------------------------------ 정리·시간
## 씬을 떠날 때: 허브 훅 on_hub_exiting → 모든 파사드 무효화 · 예약 취소 · 훅 참조 해제 · 스크립트 캐시 비움(world 범위)
func release_all() -> void:
	if _released and _cutscene == null and _dialogue == null and _hub_session == null:
		return   # 두 번째부터는 아무것도 하지 않는다(허브 teardown과 SceneManager S2가 둘 다 부른다 — CR-G2)
	_released = true
	if _cutscene != null:
		_finish_cutscene(_cutscene, true)
	if _dialogue != null:
		_end_session(_dialogue)
		_dialogue = null
	if _hub_session != null:
		var s: HookSession = _hub_session
		_hub_session = null
		if s.valid and s.hook != null and not _is_disabled_session(s):
			var hook: HubPresentationHook = s.hook as HubPresentationHook
			s.valid = false
			_cancel_timers(s)
			_guard(s, &"on_hub_exiting", hook.on_hub_exiting)
		_end_session(s)
	_timers.clear()
	_bubble_queue.clear()
	if _bubble_node != null and is_instance_valid(_bubble_node):
		_bubble_node.queue_free()
	_bubble_node = null
	_hooks.clear()
	_cutscene_view = null
	_dialogue_view = null
	if _loader != null:
		_loader.clear_cache()
	_hub = null
	_content = null


## 예약(훅·Core)을 처리하고 컷신 60 s 제한을 본다. _process가 부른다(시험은 직접)
func tick() -> void:
	var now: int = get_hook_now_msec()
	if _cutscene != null and not _cutscene.fallback and _cutscene.valid and now - _cutscene.started_ms >= CUTSCENE_TIMEOUT_MS:
		var s: HookSession = _cutscene
		_disable(s, CODE_TIMEOUT, "cutscene \"%s\" did not finish within %ds" % [String(s.script_id), CUTSCENE_TIMEOUT_MS / 1000],
				{"seconds": CUTSCENE_TIMEOUT_MS / 1000})
		_finish_cutscene(s, false)
	var guard: int = 0
	while guard < 256:
		guard += 1
		var idx: int = _next_due(now)
		if idx < 0:
			break
		var t: Dictionary = _timers[idx]
		_timers.remove_at(idx)
		var s2: HookSession = t["session"] as HookSession
		if s2 != null:
			s2.pending = maxi(s2.pending - 1, 0)
		var cb: Callable = t["callable"]
		if bool(t["core"]):
			if cb.is_valid():
				cb.call()
		elif s2 != null and s2.valid and not _is_disabled_session(s2) and cb.is_valid():
			if not _guard(s2, StringName("schedule:" + String(cb.get_method())), cb) and s2 == _cutscene:
				_switch_to_fallback(s2)


## 일시정지를 뺀 HookHost 시간(ms)
func get_hook_now_msec() -> int:
	var now: int = _clock_now()
	if _paused_at >= 0:
		now = _paused_at
	return now - _pause_offset


func is_script_disabled(world_id: StringName, script_id: StringName) -> bool:
	return _disabled.has(_key(world_id, script_id))


## 훅 호출 기록 [{script_id, method, ms}]
func get_call_log() -> Array[Dictionary]:
	return _call_log.duplicate()


## 훅 생성 기록 [{script_id, ms, errors, created}] — 로더 instantiate(load·new·멤버 초기화식)를 시간·오류로 잰 것(RA-02)
func get_create_log() -> Array[Dictionary]:
	return _create_log.duplicate()


func get_line_log() -> PackedStringArray:
	return _line_log.duplicate()


# ------------------------------------------------------------------------------------------------ 파사드가 부르는 것(HookSession 단위)
func facade_reject(session: HookSession, method: StringName, reason: String) -> bool:
	var msg: String = "facade rejected %s: %s" % [String(method), reason]
	_log_warn(msg, {"code": String(CODE_REJECTED), "script_id": String(session.script_id) if session != null else "",
			"method": String(method), "reason": reason})
	return false


func facade_schedule(session: HookSession, method: StringName, seconds: float, callback: Callable) -> bool:
	if session.hook == null or not callback.is_valid() or callback.is_custom() or callback.get_object() != session.hook:
		return facade_reject(session, method, "callback must be a method of the hook itself")
	var m: StringName = callback.get_method()
	if m == &"" or not session.hook.has_method(m):
		return facade_reject(session, method, "callback must be a method of the hook itself")
	if is_nan(seconds) or seconds < SCHEDULE_MIN_SEC:
		return facade_reject(session, method, "interval below %.2fs" % SCHEDULE_MIN_SEC)
	if session.pending >= SCHEDULE_MAX_PENDING:
		return facade_reject(session, method, "more than %d pending callbacks" % SCHEDULE_MAX_PENDING)
	_add_timer(session, seconds, callback, false)
	return true


func facade_find_marker(marker: StringName) -> Node3D:
	if _content == null or not is_instance_valid(_content) or not SchemaReader.is_marker_name(String(marker)):
		return null
	if String(_content.name) == String(marker):
		return _content
	return _content.find_child(String(marker), true, false) as Node3D


func facade_play_scene_animation(session: HookSession, player_node: StringName, animation: StringName) -> bool:
	var n: Node = null
	if _content != null and is_instance_valid(_content) and SchemaReader.is_marker_name(String(player_node)):
		n = _content.find_child(String(player_node), true, false)
	var ap: AnimationPlayer = n as AnimationPlayer
	if ap == null or not ap.has_animation(animation):
		return facade_reject(session, &"play_scene_animation", "no AnimationPlayer %s with %s" % [String(player_node), String(animation)])
	ap.play(animation)
	return true


func facade_spawn_effect(session: HookSession, effect_key: StringName, at_marker: StringName) -> bool:
	var key: String = String(effect_key)
	if not key.begins_with(FX_KEY_PREFIX):
		return facade_reject(session, &"spawn_effect", "only core.fx.* keys")
	var m: Node3D = facade_find_marker(at_marker)
	if m == null:
		return facade_reject(session, &"spawn_effect", "unknown marker %s" % String(at_marker))
	var gen: StringName = _fx_generator(key)
	if gen == &"" or not ProceduralFx.has_effect(gen):
		return facade_reject(session, &"spawn_effect", "unknown effect %s" % key)
	if session.alive_effects() >= EFFECT_MAX_ALIVE:
		return facade_reject(session, &"spawn_effect", "more than %d effects at once" % EFFECT_MAX_ALIVE)
	if _reduce_motion():
		return true   # 움직임 줄이기: 한 번 터지는 효과는 건너뛴다(UX-R20 — 요청은 받아들인 것으로)
	var fx: Node3D = ProceduralFx.build(gen, null, false)
	fx.name = "HookFx%d" % _seq
	_seq += 1
	m.add_child(fx)
	session.effects.append(fx)
	return true


func facade_play_sfx(session: HookSession, sound_ref: StringName) -> bool:
	var ref: String = String(sound_ref)
	var audio: AudioManager = _hub.get_audio() if _hub != null else null
	var resolved: String = ""
	if ref.begins_with(SFX_KEY_PREFIX):
		resolved = ref
	elif ref.begins_with("assets/") and not ref.contains("..") and not ref.contains("://") and not ref.contains("\\") \
			and (ref.ends_with(".ogg") or ref.ends_with(".wav")):
		resolved = session.module_root.trim_suffix("/") + "/" + ref
	else:
		return facade_reject(session, &"play_sfx", "only core.sfx.* keys or this module's assets/ sounds")
	if audio == null:
		return false
	return audio.play_sfx(StringName(resolved))


func facade_show_bubble(session: HookSession, speaker: StringName, loc_key: String, args: Dictionary) -> bool:
	if not _own_key(session, loc_key):
		return facade_reject(session, &"show_bubble", "key outside this module")
	if _bubble_queue.size() >= BUBBLE_MAX_QUEUE:
		return facade_reject(session, &"show_bubble", "more than %d bubbles queued" % BUBBLE_MAX_QUEUE)
	var target: Node3D = _actor_node(session, speaker, false)
	if target == null:
		return facade_reject(session, &"show_bubble", "unknown speaker %s" % String(speaker))
	_bubble_queue.append({"target": target, "key": loc_key, "args": args.duplicate()})
	_line_log.append(loc_key)
	if _bubble_queue.size() == 1:
		_show_next_bubble()
	return true


func facade_move_camera(session: HookSession, marker: StringName, duration_sec: float) -> bool:
	var m: Node3D = facade_find_marker(marker)
	if m == null:
		return facade_reject(session, &"move_camera_to", "unknown marker %s" % String(marker))
	var cam: CameraController = _hub.get_camera_controller() if _hub != null else null
	if cam == null:
		return false
	var xf: Transform3D = m.global_transform if m.is_inside_tree() else m.transform
	cam.move_to(xf.origin, xf.origin - xf.basis.z.normalized(), maxf(duration_sec, 0.0))
	return true


func facade_actor_state(session: HookSession, actor: StringName, state: StringName) -> bool:
	if not CharacterRig.STATES.has(state):
		return facade_reject(session, &"play_actor_state", "unknown state %s" % String(state))
	var rig: CharacterRig = _actor_rig(session, actor)
	if rig == null:
		return facade_reject(session, &"play_actor_state", "unknown actor %s" % String(actor))
	rig.play_state(state, {})
	return true


func facade_move_actor(session: HookSession, actor: StringName, marker: StringName, duration_sec: float) -> bool:
	var m: Node3D = facade_find_marker(marker)
	if m == null:
		return facade_reject(session, &"move_actor_to", "unknown marker %s" % String(marker))
	var node: Node3D = _actor_node(session, actor, true)
	if node == null:
		return facade_reject(session, &"move_actor_to", "unknown actor %s" % String(actor))
	if not session.moved.has(node):
		session.moved[node] = node.global_transform if node.is_inside_tree() else node.transform
	var target: Transform3D = m.global_transform if m.is_inside_tree() else m.transform
	var dur: float = 0.0 if _reduce_motion() else maxf(duration_sec, 0.0)
	var rig: CharacterRig = _actor_rig(session, actor)
	if dur <= 0.0 or not node.is_inside_tree():
		node.global_transform = Transform3D(target.basis.orthonormalized(), target.origin) if node.is_inside_tree() else target
		return true
	var tw: Tween = node.create_tween()
	tw.tween_property(node, ^"global_position", target.origin, dur)
	node.global_basis = target.basis.orthonormalized()
	session.tweens.append(tw)
	if rig != null:
		rig.play_state(&"walk", {})
		tw.tween_callback(rig.play_state.bind(&"idle", {}))
	return true


func facade_show_line(session: HookSession, speaker: StringName, loc_key: String, args: Dictionary) -> bool:
	if not _own_key(session, loc_key):
		return facade_reject(session, &"show_line", "key outside this module")
	var name_key: String = _speaker_name_key(speaker)
	_line_log.append(loc_key)
	if _cutscene_view != null and is_instance_valid(_cutscene_view):
		_cutscene_view.show_line(name_key, loc_key, args, speaker)
	return true


func facade_fade(_session: HookSession, to_black: bool, duration_sec: float) -> bool:
	if _cutscene_view != null and is_instance_valid(_cutscene_view):
		_cutscene_view.fade(to_black, maxf(duration_sec, 0.0))
	return true


func facade_finish(session: HookSession) -> void:
	if session == _cutscene:
		_finish_cutscene(session, false)


func facade_set_emote(session: HookSession, actor: StringName, emote: StringName) -> bool:
	var known: bool = DialogueBox.EMOTES.has(emote)
	if _services != null and _services.presets != null and not _services.presets.names(&"emote").is_empty():
		known = _services.presets.has_value(&"emote", String(emote))
	var applied: StringName = emote if known else &"neutral"
	if _dialogue_view != null and is_instance_valid(_dialogue_view):
		_dialogue_view.set_emote(actor, applied)
	if not known:
		return facade_reject(session, &"set_emote", "unknown emote %s — neutral" % String(emote))
	return true


func facade_focus_camera(session: HookSession, actor: StringName) -> bool:
	var node: Node3D = _actor_node(session, actor, false)
	var cam: CameraController = _hub.get_camera_controller() if _hub != null else null
	if node == null:
		return facade_reject(session, &"focus_camera", "unknown actor %s" % String(actor))
	if cam == null or _hub.get_player() == null:
		return false
	cam.frame_two_shot(_hub.get_player(), node, 0.4)
	return true


# ------------------------------------------------------------------------------------------------ 내부: 세션·훅
func _bind_run_state() -> void:
	if _services == null:
		return
	if not _services.has_meta(RUN_STATE_META):
		_services.set_meta(RUN_STATE_META, {"disabled": {}, "progress": {}})
	var state: Dictionary = _services.get_meta(RUN_STATE_META) as Dictionary
	_disabled = state["disabled"] as Dictionary
	_last_progress = state["progress"] as Dictionary


func is_released() -> bool:
	return _released


func _bind_hub(hub_root: Node3D) -> void:
	_hub = hub_root as WorldHubController
	if _hub != null:
		_content = _hub.get_content()
	else:
		_content = hub_root


func _open_session(world: WorldDefinition, script_id: StringName, kind: StringName) -> HookSession:
	var rw: RegisteredWorld = _registered(world.world_id)
	var key: String = _key(world.world_id, script_id)
	if _disabled.has(key):
		return null
	if rw == null or rw.manifest == null:
		_report(world.world_id, script_id, CODE_LOAD_FAILED, "hook \"%s\" could not be created: world not registered" % String(script_id), {})
		_disabled[key] = CODE_LOAD_FAILED
		return null
	var hook: ModuleScriptHook = _hooks.get(key, null) as ModuleScriptHook
	if hook == null:
		var decl: ModuleScriptDecl = rw.manifest.find_script(script_id)
		# 생성(load()·new() — new()가 멤버 초기화식을 돌린다)도 훅 코드가 도는 자리다 → 훅 메서드와 같은 계측(H-6·S-9 — P4-FS RA-02)
		var errors_before: int = _error_count()
		var t0: int = _clock_now()
		hook = _loader.instantiate(rw.root, rw.trust_level, decl, kind) if _loader != null else null
		var ms: int = _clock_now() - t0
		var raised: int = _error_count() - errors_before
		_create_log.append({"script_id": String(script_id), "ms": ms, "errors": raised, "created": hook != null})
		if hook == null:
			var f: Dictionary = _loader.last_failure() if _loader != null else {}
			var reason: String = String(f.get("reason", "no loader" if _loader == null else "not declared"))
			if decl == null:
				reason = "no manifest scripts[] declaration"
			_report(world.world_id, script_id, CODE_LOAD_FAILED, "hook \"%s\" could not be created: %s" % [String(script_id), reason],
					{"reason": String(f.get("code", "")), "path": String(f.get("path", ""))})
			_disabled[key] = CODE_LOAD_FAILED
			return null
		if raised > 0:
			_report(world.world_id, script_id, CODE_RUNTIME_ERROR, "hook \"%s\" raised %d errors while being created" % [String(script_id),
					raised], {"method": "instantiate", "errors": raised})
			_disabled[key] = CODE_RUNTIME_ERROR
			return null
		if ms > CALL_WARN_MS:
			_log_warn("hook call slow", {"script_id": String(script_id), "method": "instantiate", "ms": ms})
		if ms > CALL_DISABLE_MS:
			_report(world.world_id, script_id, CODE_TIMEOUT, "hook \"%s\" took %d ms to be created (limit %d ms)" % [String(script_id), ms,
					CALL_DISABLE_MS], {"method": "instantiate", "ms": ms})
			_disabled[key] = CODE_TIMEOUT
			return null
		_hooks[key] = hook
	var s := HookSession.new()
	s.kind = kind
	s.script_id = script_id
	s.module_id = rw.module_id
	s.module_root = rw.root
	s.world_id = world.world_id
	s.hook = hook
	return s


## 훅 코드 한 번 실행(메서드·예약 콜백): 오류 수 비교(S-9) · 걸린 시간(H-6). 계속 써도 되면 true
func _guard(session: HookSession, method: StringName, call: Callable) -> bool:
	if session == null or _is_disabled_session(session):
		return false
	var before: int = _error_count()
	var t0: int = _clock_now()
	call.call()
	var ms: int = _clock_now() - t0
	var after: int = _error_count()
	_call_log.append({"script_id": String(session.script_id), "method": String(method), "ms": ms})
	if after > before:
		_disable(session, CODE_RUNTIME_ERROR, "hook \"%s\" raised %d errors in %s" % [String(session.script_id), after - before,
				String(method)], {"method": String(method), "errors": after - before})
		return false
	if ms > CALL_WARN_MS:
		_log_warn("hook call slow", {"script_id": String(session.script_id), "method": String(method), "ms": ms})
	if ms > CALL_DISABLE_MS:
		_disable(session, CODE_TIMEOUT, "hook \"%s\" took %d ms in %s (limit %d ms)" % [String(session.script_id), ms, String(method),
				CALL_DISABLE_MS], {"method": String(method), "ms": ms})
		return false
	return true


func _disable(session: HookSession, code: StringName, message: String, details: Dictionary) -> void:
	_disabled[_key(session.world_id, session.script_id)] = code
	_hooks.erase(_key(session.world_id, session.script_id))
	session.valid = false
	_cancel_timers(session)
	_report(session.world_id, session.script_id, code, message, details)


func _is_disabled_session(session: HookSession) -> bool:
	return session.hook != null and _disabled.has(_key(session.world_id, session.script_id))


## (0.4.0 — BUG-0142) 훅 → 파사드 → 세션 → 훅 고리를 끊는다: 모듈 스크립트가 파사드를 쥐고 있으면 참조 세기만으로는 풀리지 않는다. 훅 자체는 _hooks가
## 월드에 있는 동안 쥔다(훅 메서드 안에서 끝나도 훅이 사라지지 않음)
func _end_session(session: HookSession) -> void:
	session.valid = false
	_cancel_timers(session)
	session.facade = null
	session.hook = null


# ------------------------------------------------------------------------------------------------ 내부: 컷신 끝·대체
func _finish_cutscene(session: HookSession, skipped: bool) -> void:
	if session != _cutscene:
		return
	_cutscene = null
	session.valid = false
	_cancel_timers(session)
	_restore_actors(session)
	var cam: CameraController = _hub.get_camera_controller() if _hub != null else null
	if cam != null:
		cam.set_mode(CameraController.Mode.EXPLORE_FOLLOW)
	if _cutscene_view != null and is_instance_valid(_cutscene_view):
		_cutscene_view.show_card(false)
	session.facade = null
	session.hook = null                               # BUG-0142 — _end_session과 같은 까닭
	cutscene_finished.emit(session.script_id if session.context == null else session.context.cutscene_id, skipped)


func _start_fallback(world: WorldDefinition, script_id: StringName, ctx: CutsceneContext) -> void:
	var s := HookSession.new()
	s.kind = HookSession.KIND_CUTSCENE
	s.script_id = script_id
	s.world_id = world.world_id
	s.module_id = world.world_id
	s.context = ctx
	s.started_ms = get_hook_now_msec()
	_cutscene = s
	_begin_fallback(s)


## 훅이 도중에 실패했다(S-9) — 남은 연출을 그림 카드 + 자막 키 차례로(처음부터)
func _switch_to_fallback(session: HookSession) -> void:
	if session != _cutscene or session.fallback:
		return
	_restore_actors(session)
	var replacement := HookSession.new()
	replacement.kind = session.kind
	replacement.script_id = session.script_id
	replacement.world_id = session.world_id
	replacement.module_id = session.module_id
	replacement.context = session.context
	replacement.started_ms = get_hook_now_msec()
	_cutscene = replacement
	session.facade = null
	session.hook = null                               # BUG-0142 — 버려진 세션도 고리를 남기지 않게
	_begin_fallback(replacement)


func _begin_fallback(s: HookSession) -> void:
	s.fallback = true
	s.fallback_keys = fallback_keys(s.module_id, s.script_id)
	s.fallback_index = -1
	var cam: CameraController = _hub.get_camera_controller() if _hub != null else null
	if cam != null:
		cam.set_mode(CameraController.Mode.EXPLORE_FOLLOW)
	if _cutscene_view != null and is_instance_valid(_cutscene_view):
		_cutscene_view.fade(false, 0.0)
		_cutscene_view.show_card(true)
	_fallback_next(s)


## `<module_id>.cutscene.<script_id>.1`부터 키가 없을 때까지(지금 언어 카탈로그 — 없으면 빈 목록)
func fallback_keys(module_id: StringName, script_id: StringName) -> PackedStringArray:
	var out := PackedStringArray()
	var loc: LocalizationManager = _services.localization if _services != null else null
	if loc == null:
		return out
	var locale: String = loc.get_locale()
	for n: int in range(1, FALLBACK_MAX_LINES + 1):
		var key: String = "%s.cutscene.%s.%d" % [String(module_id), String(script_id), n]
		if not loc.has_key(key, locale):
			break
		out.append(key)
	return out


func _fallback_next(s: HookSession) -> void:
	if s != _cutscene:
		return
	_cancel_timers(s)
	s.fallback_index += 1
	if s.fallback_index >= s.fallback_keys.size():
		_finish_cutscene(s, false)
		return
	var key: String = s.fallback_keys[s.fallback_index]
	_line_log.append(key)
	if _cutscene_view != null and is_instance_valid(_cutscene_view):
		_cutscene_view.show_line("", key, {})
	_add_timer(s, FALLBACK_LINE_SEC, _fallback_next.bind(s), true)


## 대체 카드에서 클릭·Space·Enter: 글자가 다 나온 뒤면 다음 카드(훅 컷신은 장면 시간을 훅이 정한다 — 넘기지 않음)
func _on_view_advance() -> void:
	if _cutscene != null and _cutscene.fallback:
		_fallback_next(_cutscene)


# ------------------------------------------------------------------------------------------------ 내부: 배우
func _actor_node(session: HookSession, actor: StringName, create_temp: bool) -> Node3D:
	if _hub == null:
		return null
	if actor == ACTOR_BOKO:
		return _hub.get_player()
	var npc: NpcView = _hub.get_npc(actor)
	if npc != null:
		return npc
	var key: String = String(actor)
	if key.begins_with(RIG_KEY_PREFIX) and session != null and session.kind == HookSession.KIND_CUTSCENE:
		for t: Node in session.temp_actors:
			if is_instance_valid(t) and String(t.get_meta(&"boko_actor_key", "")) == key:
				return t as Node3D
		if not create_temp:
			return null
		var factory: RigFactory = _hub.get_rig_factory()
		if factory == null:
			return null
		var rig: CharacterRig = factory.create(actor, {})
		if rig == null:
			return null
		var holder := Node3D.new()
		holder.name = "CutsceneActor%d" % session.temp_actors.size()
		holder.set_meta(&"boko_actor_key", key)
		holder.add_child(rig)
		_hub.add_child(holder)
		var spawn: Node3D = facade_find_marker(StringName(_hub.get_world_definition().hub_player_spawn)) \
				if _hub.get_world_definition() != null else null
		if spawn != null:
			holder.global_position = spawn.global_position
		session.temp_actors.append(holder)
		return holder
	return null


func _actor_rig(session: HookSession, actor: StringName) -> CharacterRig:
	if _hub == null:
		return null
	if actor == ACTOR_BOKO:
		return _hub.get_player().get_rig() if _hub.get_player() != null else null
	var npc: NpcView = _hub.get_npc(actor)
	if npc != null:
		return npc.get_rig()
	var node: Node3D = _actor_node(session, actor, true)
	if node == null:
		return null
	for c: Node in node.get_children():
		if c is CharacterRig:
			return c as CharacterRig
	return null


func _restore_actors(session: HookSession) -> void:
	for tw: Tween in session.tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	session.tweens.clear()
	for n: Variant in session.moved.keys():
		var node: Node3D = n as Node3D
		if node == null or not is_instance_valid(node):
			continue
		var xf: Transform3D = session.moved[n]
		if node.is_inside_tree():
			node.global_transform = xf
		else:
			node.transform = xf
		if node is PlayerController:
			(node as PlayerController).place_at(xf.origin, -xf.basis.z)
	session.moved.clear()
	for t: Node in session.temp_actors:
		if is_instance_valid(t):
			t.queue_free()
	session.temp_actors.clear()
	if _hub != null:
		_hub.reset_actor_rigs()


func _speaker_name_key(speaker: StringName) -> String:
	if speaker == &"" or speaker == ACTOR_NARRATOR:
		return ""
	if speaker == ACTOR_BOKO:
		return BOKO_NAME_KEY
	var reg: WorldRegistry = _services.worlds if _services != null else null
	var npc: NpcDefinition = reg.get_npc(speaker) if reg != null else null
	return npc.name_key if npc != null else ""


# ------------------------------------------------------------------------------------------------ 내부: 말풍선
func _show_next_bubble() -> void:
	if _bubble_queue.is_empty():
		if _bubble_node != null and is_instance_valid(_bubble_node):
			_bubble_node.visible = false
		return
	var b: Dictionary = _bubble_queue[0]
	var target: Node3D = b["target"] as Node3D
	if target == null or not is_instance_valid(target) or not target.is_inside_tree():
		_bubble_queue.pop_front()
		_show_next_bubble()
		return
	if _bubble_node == null or not is_instance_valid(_bubble_node):
		_bubble_node = Label3D.new()
		_bubble_node.name = "HookBubble"
		_bubble_node.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_bubble_node.no_depth_test = true
		_bubble_node.fixed_size = true
		_bubble_node.pixel_size = 0.0008
		_bubble_node.font_size = 40
		_bubble_node.outline_size = 12
		add_child(_bubble_node)
	var pal: Dictionary = UiTokens.palette(_high_contrast())         # (P6-EX CR-AX-4) 직접 그리는 3D 글 = 테마 색 묶음 값
	_bubble_node.modulate = pal[&"ink"] as Color
	_bubble_node.outline_modulate = pal[&"paper"] as Color
	var text: String = String(b["key"])
	if _services != null and _services.localization != null:
		text = _services.localization.translate(text, b["args"] as Dictionary)
	_bubble_node.text = text
	_bubble_node.visible = true
	_bubble_node.global_position = target.global_position + Vector3.UP * NpcView.BUBBLE_HEIGHT
	_add_timer(null, BUBBLE_SEC, _bubble_done, true)


func _bubble_done() -> void:
	if not _bubble_queue.is_empty():
		_bubble_queue.pop_front()
	_show_next_bubble()


# ------------------------------------------------------------------------------------------------ 내부: 예약
func _add_timer(session: HookSession, seconds: float, callable: Callable, core: bool) -> void:
	var due: int = get_hook_now_msec() + int(round(seconds * 1000.0))
	_timers.append({"session": session, "due": due, "callable": callable, "core": core, "seq": _seq})
	_seq += 1
	if session != null and not core:
		session.pending += 1


func _cancel_timers(session: HookSession) -> void:
	var keep: Array[Dictionary] = []
	for t: Dictionary in _timers:
		if t["session"] == session:
			continue
		keep.append(t)
	_timers = keep
	session.pending = 0


func _next_due(now: int) -> int:
	var best: int = -1
	for i: int in range(_timers.size()):
		var t: Dictionary = _timers[i]
		if int(t["due"]) > now:
			continue
		if best < 0 or int(t["due"]) < int(_timers[best]["due"]) or (int(t["due"]) == int(_timers[best]["due"]) \
				and int(t["seq"]) < int(_timers[best]["seq"])):
			best = i
	return best


# ------------------------------------------------------------------------------------------------ 내부: 값·로그
func _progress_view(world: WorldDefinition) -> HubProgressView:
	var v := HubProgressView.new()
	v.world_id = world.world_id
	var pv: ProgressView = _services.save.get_progress_view() if _services != null and _services.save != null else null
	var rw: RegisteredWorld = _registered(world.world_id)
	v.stages_total = rw.stages.size() if rw != null else 0
	if pv == null:
		return v
	v.world_completed = pv.is_world_completed(world.world_id)
	v.stages_completed = pv.stages_completed_in_world(world.world_id)
	var done := PackedStringArray()
	for m: MissionDefinition in world.missions:
		if pv.is_mission_completed(m.mission_id):
			done.append(String(m.mission_id))
	v.missions_completed = done
	return v


static func _view_dict(v: HubProgressView) -> Dictionary:
	return {"world_completed": v.world_completed, "stages_completed": v.stages_completed, "stages_total": v.stages_total,
			"missions_completed": v.missions_completed}


func _registered(world_id: StringName) -> RegisteredWorld:
	if _services == null or _services.worlds == null:
		return null
	return _services.worlds.get_world(world_id)


func _own_key(session: HookSession, key: String) -> bool:
	return session != null and key.begins_with(String(session.module_id) + ".") and key.length() <= 128


func _fx_generator(key: String) -> StringName:
	var src: String = ""
	if _services != null and _services.assets != null:
		src = _services.assets.resolve(key, "")
	if src.begins_with("procedural:"):
		return StringName(src.substr("procedural:".length()))
	return StringName("fx_" + key.substr(FX_KEY_PREFIX.length())) if key.begins_with(FX_KEY_PREFIX) else &""


func _reduce_motion() -> bool:
	if _services == null or _services.settings == null:
		return false
	return bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))


func _clock_now() -> int:
	if _services != null and _services.clock != null:
		return _services.clock.now_msec()
	return Time.get_ticks_msec()


func _error_count() -> int:
	if _services != null and _services.logger != null:
		return _services.logger.engine_error_count()
	return 0


static func _key(world_id: StringName, script_id: StringName) -> String:
	return "%s/%s" % [String(world_id), String(script_id)]


func _report(world_id: StringName, script_id: StringName, code: StringName, message: String, details: Dictionary) -> void:
	var data: Dictionary = details.duplicate()
	data["code"] = String(code)
	data["script_id"] = String(script_id)
	data["world_id"] = String(world_id)
	if _services != null and _services.logger != null:
		_services.logger.error(LOG_CATEGORY, message, data)
	if _services != null and _services.modules != null:
		var issue: ModuleIssue = ModuleIssue.error(code, "", "$", message, details)
		issue.phase = &"runtime"
		_services.modules.report_runtime_issue(world_id, issue)


func _high_contrast() -> bool:
	if _services == null or _services.settings == null:
		return false
	return bool(_services.settings.get_settings().get_value("accessibility", "high_contrast"))


func _log_warn(message: String, data: Dictionary) -> void:
	if _services != null and _services.logger != null:
		_services.logger.warn(LOG_CATEGORY, message, data)


func _warn(message: String, data: Dictionary) -> void:
	_log_warn(message, data)
