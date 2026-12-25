class_name BoardPresenter
extends Node3D
## 보드 3D(ARCHITECTURE v0.9.6 §7.2 — BoardView·Entities·ActorView를 품고 이벤트를 애니메이션으로 따라간다). P3-C 단계 2.
## CommandPresenterPort는 RefCounted 어댑터 BoardPresenterAdapter가 이것을 감싸 구현한다(§4.5·§5.3, Queen D-057 CR-8).
## 결과는 BoardSimulation이 이미 정했다 — 이 노드는 보여 주기만 하고 판정하지 않는다(D-005). 그래서 표현이 늦거나 끊겨도 결과는 같다.
##
## 한 명령 = Tween 하나(평행 모드). 계획표 plan(events)가 이벤트마다 시작·길이(1배속 초)를 정한다:
##   · 보코 박자(차례로): moved·conveyed·blocked·waited 0.45 · jumped 0.50 · turned 0.30 · 상호작용 0.50(한 명령에 하나 —
##     item_used·item_delivered·npc_spoke·interacted_nothing·수집·entity_state_changed{interact}가 같은 박자를 나눈다) ·
##     actor_fell 1.2 · out_of_fuel 1.0(GAME_DESIGN §3.3 — fail 0.9~1.4)
##   · 오브젝트(박자와 함께, 시간을 더하지 않음): 구름 틱 변화 0.25 s를 명령 맨 앞에서 보코 동작과 동시에(UI_UX_SPEC §6.15 · CE §8.10),
##     link·enter 변화와 코인 반짝은 직전 박자 끝에 맞춰, 수집·상호작용 변화는 상호작용 박자 안
##   · LIM-T6 표현 계약(CODING_ENGINE §7.3): 완료 시각 ≤ InstantPresenter.present_nominal_ms(events) − 프레임 여유(①~③).
##     계획 합이 그보다 길면 전체를 같은 비율로 줄인다(scale) — 1배속에서 언제나 ①~③ 안에 완료.
## 완료(presentation_finished)는 Tween 마지막 콜백 1회. cancel_upto(g) = g 이하 Tween을 죽이고 완료를 보내지 않는다(포트 계약).
## 속도 = Tween.set_speed_scale + rig.set_playback_speed(다음 명령부터 — LIM-T5). 트리 일시정지 = Tween도 멈춘다(바운드 노드 PAUSABLE).
## (P3-J) 움직임 줄이기(set_reduce_motion — PuzzleStage가 설정을 읽어 넣는다): EntityView들이 튐·부풂 없이 즉시 바꾸고, 소개 반짝임은 크기 튐 대신
##   같은 박자 동안 고정 테두리 강조(발밑 고리 — UI_UX_SPEC §7.7, R-β ⑥). 소개 반짝임 진행 중 = is_sparkle_playing().
## (P5-P) 안개 set_fog_radius(r)(ARCHITECTURE §7.2 P5 블록 · UI_UX_SPEC §6.16 · DATA_MODEL §7.12 — **표현 전용**, 엔진·판정은 안개를 모른다):
##   build가 스테이지 원본 presentation.fog_radius로 켠다(BoardFog.radius_of — 화면 배선 없음). 표현 기준 칸 = 그려진 보코가 선 칸(_cell):
##   처음 자리·sync_to(처음 자리로·멈춤·되돌림·표현 시간 초과) = 즉시, 명령 연출이 끝날 때(완료 신호 바로 앞) = 그 명령의 끝 칸으로 다시.
##   맨해튼 거리 > r 칸 = 타일 안개 섞임 1(BoardView.set_cell_fog — 경계가 바뀐 칸만 FOG_FADE_SEC 엷어지고 짙어짐, 움직임 줄이기 = 즉시) +
##   엔티티 숨김(EntityView.set_fog_hidden) + 목표 깃발 숨김(BoardView.set_goal_flag_hidden) + 소개 반짝임에서 뺌. 안개 칸 목록이 바뀌면
##   fog_changed(칸 목록) — 보드 위 2D 칸 표시 중 엔티티에 붙은 것(구름 박자 구슬 — OverlayMarks.set_fog_cells)을 화면이 숨기게.
##   힌트 칸 고리·실패 고리·발자국·경고 말풍선·목표 칩은 안개 위에 그대로(§6.16 "안개 위에도 보이는 것" · DATA_MODEL §7.12).
##   r = 0 = 끔(재질·엔티티·깃발 모두 예전 그대로). 노드·MultiMesh·draw call을 칸마다 늘리지 않는다(같은 MultiMesh에 재질만 — BoardFog).
## (P5-I0 — Queen D-098 CR-C3-5) presentation.fog_reveal(엔티티 id 목록 — BoardFog.reveal_of): 그 엔티티는 안개 칸에 있어도 그린다
##   (타일은 안개 그대로 — 덫 스위치·연결된 다리를 처음부터 보이게). 깃발·나머지 엔티티는 안개 규칙 그대로. set_fog_reveal로 바꿀 수 있다.
## (P6-AR — GAME_DESIGN §3.3 "별 수에 따라 마지막 포즈만 다름") 성공 연출의 별 수: set_outcome_stars(n)(PuzzleStage가 StageManager.stage_evaluated
##   에서 — 평가가 present_outcome보다 먼저, 같은 호출 사슬 EC-END1) → 다음 play_outcome(성공)이 rig.play_state(&"success", {"stars": n})로 넘기고 지운다.
##   안 넣었으면 예전 그대로 {}. 움직임 줄이기는 보코 리그에도 넘긴다(꾸미기 움직임·두리번 멈춤, ★★★ 블록 불꽃 = 멈춘 반짝).
## (P8-H — UI_UX_SPEC §6.15) 표현 박자 _tick = 즉시 배치면 스냅숏 tick, 명령 하나마다 +1(시뮬레이션과 같은 규칙 — SIM-G1, 모든 명령). 구름 발판의
##   "곧 사라짐" = 지금 박자에 있고 다음 박자에 없음(TimedPlatformRule.is_solid만 — 규칙을 다시 만들지 않는다). 그 명령 동안 구름이 갈라져 엷어진다
##   (EntityView.tween_vanish_soon — 메시만 바꿈, 재질·draw call 그대로).
## (D-193 — 그림 다듬기) 판 둘레: Island(BoardIsland — 섬 뿌리 · 둘레 꾸밈, 메시 하나) · Shade(BoardShade — 층 그늘, 메시 하나) · Blobs(물건 발밑 그늘 — MultiMesh 하나).
##   scenery = &"full"(퍼즐 · 카드 그림) | &"plain"(뿌리만 — 고치기 화면: 칸을 고르는 판이라 둘레를 비운다) | &"none"(조각 그림표). build 앞에 정한다.
##   Shade · Blobs는 실시간 그림자가 없는 품질에서만 보인다(QualityPresets.BLOB_SHADOW_GROUP — 발밑 원형 그림자와 같은 규칙). 놀이 정보가 아니라 안개와 무관한
##   모양만 그린다: 안개에 숨은 물건 · 깃발 · 주운 물건의 발밑 그늘은 그리지 않는다(자리가 새지 않게).
## (P8-H — BUG-0103) goal_cells(목표 번호) = 그 목표가 가리키는 칸(지금 남은 것만 · 안개에 숨은 것은 뺀다) — 목표 칩을 누르면 보드 위 표시가 쓴다.

signal presentation_finished(generation: int, command_seq: int)
## (P3-G 단계 3) 명령 하나의 표현을 시작했다 — 받은 이벤트열 그대로(관찰용: IT-CE의 "이벤트 순서대로 표현"·화면 오버레이가 쓸 수 있다)
signal command_started(events: Array[SimulationEvent], generation: int, command_seq: int)
## (P5-P) 안개 칸 목록이 바뀌었다(행 우선 순서 — 빈 목록 = 안개 없음). 보드 위 칸 표시가 엔티티에 붙은 표시를 숨기는 데 쓴다(OverlayMarks.set_fog_cells)
signal fog_changed(hidden_cells: Array[Vector2i])
## (P8-M — BUG-0119, UI_UX_SPEC §6.14 "처음 자리로") 보코가 다른 자리(또는 다른 방향)에서 시작 칸으로 순간 이동했다 — 처음 자리로 · 다시 실행. 이미 처음 모습이면 보내지 않는다
signal returned_to_start(cell: Vector2i)

## 1배속 길이(초) — GAME_DESIGN §3.3
const WALK_SEC: float = 0.45
const JUMP_SEC: float = 0.50
const TURN_SEC: float = 0.30
const INTERACT_SEC: float = 0.50
const FALL_SEC: float = 1.2
const FUEL_SEC: float = 1.0
const CLOUD_SEC: float = 0.25          # 구름 발판 부풂/흩어짐(UI_UX_SPEC §6.15)
const CHANGE_SEC: float = 0.30         # 스위치·문·다리·장치 상태 바뀜
const COLLECT_SEC: float = 0.25        # 집은 물건이 떠올라 사라짐
const BUMP_REACH: float = 0.3          # 부딪힘: 앞 칸 쪽으로 칸의 30 %까지 갔다 돌아옴
const FALL_DEPTH: float = 3.0          # 구멍에 떨어질 때 내려가는 깊이(m)
const WATER_SINK: float = 0.6
const OUTCOME_FALLBACK_SEC: float = 1.2
const SPEED_MIN: float = 0.5
const SPEED_MAX: float = 3.0
## (P5-P) 안개 경계가 따라올 때 칸이 엷어지고 짙어지는 길이(UI_UX_SPEC §6.16 — 움직임 줄이기 = 즉시)
const FOG_FADE_SEC: float = 0.2
## (D-193) 깃대 발밑 그늘 [자리, 반지름]
const FLAG_BLOB: Array = [Vector3(0.28, 0.0, 0.28), 0.20]

## (D-193) 판 둘레를 얼마나 그리나: &"full" | &"plain" | &"none"
var scenery: StringName = &"full"

var _library: ProceduralAssetLibrary = null
var _board_view: BoardView = null
var _entities_root: Node3D = null
var _entities: Dictionary = {}        # id → EntityView
var _actor: ActorView = null
var _outcome_stars: int = -1         # (P6-AR) 다음 성공 연출의 별 수(-1 = 모름)
var _speed: float = 1.0
var _active: Array[Dictionary] = []   # {tween: Tween, g: int, seq: int}
# 논리 상태(마지막으로 계획한 명령이 끝났을 때의 자리) — 부딪힘·낙하의 출발점
var _cell: Vector2i = Vector2i.ZERO
var _h: int = 0
var _facing: String = "N"
## (P3-H — 시험·진단) 즉시 배치(sync_to)를 받은 횟수: 처음 자리·멈춤·처음 자리로·표현 시간 초과(EC-W1)가 부른다. ES-T11 "순간 이동 0"
var sync_calls: int = 0
var _reduce_motion: bool = false
var _sparkle: Tween = null
var _flag_rings: Array[MeshInstance3D] = []
# (P5-P) 안개
var _fog_radius: int = 0
var _fog_center: Vector2i = Vector2i.ZERO
var _fog_hidden: Dictionary = {}      # Vector2i → true(지금 안개 칸)
var _fog_tween: Tween = null
var _fog_from: Dictionary = {}        # 엷어지는 중인 칸 → 시작 섞임
var _fog_to: Dictionary = {}          # 엷어지는 중인 칸 → 끝 섞임
var _fog_reveal: Dictionary = {}      # (P5-I0) 엔티티 id → true(안개 안에서도 그림 — presentation.fog_reveal)
var _tick: int = 0                    # (P8-H) 표현 박자(마지막으로 계획한 명령까지)
var _clouds: Array[EntityView] = []   # (P8-H) 구름 발판만(박자마다 "곧 사라짐"을 본다)
var _cloud_params: Dictionary = {}    # (P8-H) 엔티티 id → 배치 params(period · solid_ticks · phase — 빠진 값은 규칙의 기본값)
var _goals: Array[Dictionary] = []    # (P8-H) 스테이지 goals.list 원본
# (D-193) 판 둘레
var _island: MeshInstance3D = null
var _shade: MeshInstance3D = null
var _blobs: MultiMeshInstance3D = null
var _scenery_key: String = ""         # 지난번 섬을 만든 판(타일 · 높이 · 무늬 · 꾸밈) — 물건만 바뀌면 다시 만들지 않는다


func _init() -> void:
	name = "BoardPresenter"
	_board_view = BoardView.new()
	_board_view.name = "BoardView"
	add_child(_board_view)
	_entities_root = Node3D.new()
	_entities_root.name = "Entities"
	add_child(_entities_root)
	_actor = ActorView.new()
	add_child(_actor)
	_island = _scenery_node(&"Island")
	_shade = _scenery_node(&"Shade")
	_shade.add_to_group(QualityPresets.BLOB_SHADOW_GROUP)
	_blobs = MultiMeshInstance3D.new()
	_blobs.name = "Blobs"
	_blobs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_blobs.add_to_group(QualityPresets.BLOB_SHADOW_GROUP)
	add_child(_blobs)


func _scenery_node(node_name: StringName) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


## stage = StageDefinition 원본(board·entities·actor), snapshot = 지금 보드(없으면 스테이지 시작 상태), rig = 보코 리그(주입).
## rig_factory = NPC 리그용(없으면 NPC 자리 비움). 방향 화살표 색 = 팔레트 accent. 다시 부르면 처음부터 다시 만든다.
func build(stage: Dictionary, snapshot: BoardSnapshot, rig: CharacterRig, library: ProceduralAssetLibrary,
		rig_factory: RigFactory = null) -> void:
	_library = library if library != null else ProceduralAssetLibrary.new()
	_board_view.build(stage.get("board", {}) if stage.get("board", null) is Dictionary else {}, _library)
	for c: Node in _entities_root.get_children():
		_entities_root.remove_child(c)
		c.free()
	_entities.clear()
	_clouds.clear()
	_cloud_params.clear()
	_goals = _goal_list(stage)
	var placements: Array = stage.get("entities", []) if stage.get("entities", null) is Array else []
	for p: Variant in placements:
		if not (p is Dictionary):
			continue
		var ev := EntityView.new()
		ev.reduce_motion = _reduce_motion
		ev.setup(p as Dictionary, _library, rig_factory)
		_entities_root.add_child(ev)
		ev.position = _board_view.cell_top(ev.cell)
		_entities[ev.entity_id] = ev
		if ev.entity_type == TimedPlatformRule.MECHANIC_ID:
			_clouds.append(ev)
			_cloud_params[ev.entity_id] = (p as Dictionary).get("params", {}) if (p as Dictionary).get("params", null) is Dictionary else {}
	_build_scenery(BoardFog.radius_of(stage) > 0)
	_actor.set_rig(rig)
	_actor.build_markers(_library, _library.palette.accent)
	_kill_fog_tween()                                         # (P5-P) 안개 = 스테이지 원본 presentation.fog_radius(0 = 없음 — 예전 그대로)
	_set_fog_list([] as Array[Vector2i])
	_fog_radius = BoardFog.radius_of(stage)
	_fog_reveal = BoardFog.reveal_of(stage)                   # (P5-I0) 안개 안에서도 그리는 엔티티
	if _fog_radius > 0:
		_board_view.enable_fog(_fog_color())
	sync_to(snapshot if snapshot != null and not snapshot.actor.is_empty() else start_snapshot(stage))   # 처음 자리 기준 안개도 여기서


## (D-193) 섬 뿌리 · 층 그늘 · 발밑 그늘. 섬은 판(타일 · 높이)이 그대로면 다시 만들지 않는다. foggy = 안개 스테이지(둘레를 수수하게)
func _build_scenery(foggy: bool) -> void:
	var size: Vector2i = _board_view.get_board_size()
	var key: PackedStringArray = PackedStringArray([str(size), String(scenery), str(foggy), String(_library.palette.tile_style), str(_library.get_instance_id())])
	for z: int in range(size.y):
		for x: int in range(size.x):
			key.append("%s%d" % [_board_view.get_tile(Vector2i(x, z)), _board_view.get_height(Vector2i(x, z))])
	var joined: String = "".join(key)
	if joined != _scenery_key:
		_scenery_key = joined
		_island.mesh = BoardIsland.build_mesh(_board_view, _library, scenery == &"full", not foggy) if scenery != &"none" else null
		_shade.mesh = BoardShade.static_mesh(_board_view, _library.palette)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = BoardShade.blob_mesh(_library.palette)
	mm.instance_count = _entities.size() + _board_view.get_goal_cells().size()
	_blobs.multimesh = mm


## 발밑 그늘을 지금 보이는 물건 · 깃발에 맞춘다(크기 0 = 없음)
func _refresh_blobs() -> void:
	var mm: MultiMesh = _blobs.multimesh
	if mm == null:
		return
	var i: int = 0
	for ev: EntityView in _entities.values():
		_set_blob(mm, i, ev.position, ev.blob_radius())
		i += 1
	for cell: Vector2i in _board_view.get_goal_cells():
		_set_blob(mm, i, _board_view.cell_top(cell) + (FLAG_BLOB[0] as Vector3), 0.0 if _board_view.is_goal_flag_hidden(cell) else float(FLAG_BLOB[1]))
		i += 1


static func _set_blob(mm: MultiMesh, i: int, at: Vector3, radius: float) -> void:
	mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(radius, 1.0 if radius > 0.0 else 0.0, radius)), at + Vector3(0.0, BoardShade.LIFT * 1.5, 0.0)))


func get_island() -> MeshInstance3D:
	return _island


func get_shade() -> MeshInstance3D:
	return _shade


func get_blobs() -> MultiMeshInstance3D:
	return _blobs


## 스테이지 시작 상태(액터 start·엔티티 기본 상태, tick 0) — 세계가 아직 없을 때(시험·미리보기)
static func start_snapshot(stage: Dictionary) -> BoardSnapshot:
	var s := BoardSnapshot.new()
	var actor: Dictionary = stage.get("actor", {}) if stage.get("actor", null) is Dictionary else {}
	var start: Dictionary = actor.get("start", {}) if actor.get("start", null) is Dictionary else {}
	var cell: Vector2i = EntityView.cell_of(start.get("cell", [0, 0]))
	s.actor = {"cell": cell, "h": 0, "facing": String(start.get("facing", "N")), "inventory": {}, "resources": {}}
	var board: Dictionary = stage.get("board", {}) if stage.get("board", null) is Dictionary else {}
	var hrows: Array = board.get("heights", []) if board.get("heights", null) is Array else []
	if cell.y >= 0 and cell.y < hrows.size():
		var row: String = String(hrows[cell.y])
		if cell.x >= 0 and cell.x < row.length() and row[cell.x].is_valid_int():
			s.actor["h"] = int(row[cell.x])
	var placements: Array = stage.get("entities", []) if stage.get("entities", null) is Array else []
	for p: Variant in placements:
		if p is Dictionary:
			var d: Dictionary = p
			var e: Dictionary = {"id": String(d.get("id", "")), "type": String(d.get("type", "")),
					"cell": EntityView.cell_of(d.get("cell", [0, 0])), "collected": false}
			if d.has("state"):
				e["state"] = String(d["state"])
			s.entities.append(e)
	return s


func get_board_view() -> BoardView:
	return _board_view


func get_actor_view() -> ActorView:
	return _actor


func get_entity_view(entity_id: String) -> EntityView:
	return _entities.get(entity_id, null)


func get_entity_count() -> int:
	return _entities.size()


## 지금 진행 중인 표현 수(시험·진단)
func get_active_count() -> int:
	_prune()
	return _active.size()


func get_speed() -> float:
	return _speed


## (P8-H) 지금 그리는 박자(마지막으로 계획한 명령까지 — 시험·진단)
func get_tick() -> int:
	return _tick


## (P8-H) 그 구름 발판이 tick 박자에 "곧 사라짐"인가 — 지금 있고 다음 박자에 없음(§6.15 4상태와 같은 규칙). 구름 발판이 아니면 false
func is_vanish_soon(entity_id: String, tick: int) -> bool:
	if not _cloud_params.has(entity_id):
		return false
	var params: Dictionary = _cloud_params[entity_id]
	return TimedPlatformRule.is_solid(params, tick) and not TimedPlatformRule.is_solid(params, tick + 1)


## (P8-H — BUG-0103) 목표 index(스테이지 goals.list 차례)가 가리키는 칸 — 목표 칩을 누르면 반짝일 자리(UI_UX_SPEC §4.8). 행 우선이 아니라 배치 차례.
##   도착 = 그 칸(cell이 null이면 모든 목표 칸) · 모으기 = **아직 안 주운** 것 · 건네기 = 받을 친구 · 켜기 = 아직 그 상태가 아닌 것 · 한 엔티티의 상태 = 그것.
##   연료 남기기처럼 자리가 없는 목표 · 다 채운 목표 = 빈 목록. 안개에 숨은 칸은 뺀다(소개 반짝임과 같은 규칙 — 자리가 새지 않게, §6.16 N-P08)
func goal_cells(index: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if index < 0 or index >= _goals.size():
		return out
	var goal: Dictionary = _goals[index]
	match String(goal.get("type", "")):
		"reach":
			var cells: Array[Vector2i] = _board_view.get_goal_cells()
			if goal.get("cell", null) != null:
				cells = [EntityView.cell_of(goal["cell"])]
			for c: Vector2i in cells:
				if not is_cell_fogged(c):
					out.append(c)
		"collect_all", "collect_count":
			_append_goal_entities(out, String(goal.get("entity_type", "")), func(ev: EntityView) -> bool: return not ev.collected)
		"activate_all":
			var want: StringName = StringName(String(goal.get("state", "on")))
			_append_goal_entities(out, String(goal.get("entity_type", "")), func(ev: EntityView) -> bool: return ev.state != want)
		"deliver", "entity_state":
			var id: String = String(goal.get("to_entity_id", goal.get("entity_id", "")))
			var target: EntityView = _entities.get(id, null)
			if target != null and not target.fog_hidden:
				out.append(target.cell)
	return out


func _append_goal_entities(out: Array[Vector2i], type: String, left: Callable) -> void:
	for ev: EntityView in _entities.values():
		if String(ev.entity_type) == type and not ev.fog_hidden and bool(left.call(ev)):
			out.append(ev.cell)


static func _goal_list(stage: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var goals: Variant = stage.get("goals", null)
	var list: Variant = (goals as Dictionary).get("list", null) if goals is Dictionary else null
	if list is Array:
		for g: Variant in (list as Array):
			out.append(g as Dictionary if g is Dictionary else {})
	return out


## 스테이지 시작 소개의 반짝임(GAME_DESIGN §4.2.2 · UI_UX_SPEC §4.7 — 목표 칸·아이템이 차례로 반짝): 목표 깃발 → 수집형·NPC 순서로
## total_sec 안에 하나씩 부풀었다 돌아온다. 결과·완료 신호와 무관(포트 표현이 아님 — sync_to가 멈추지 않는다). 반짝일 것 수를 돌려준다
func play_intro_sparkle(total_sec: float) -> int:
	var all_flags: Array = _board_view.get_instance_transforms(BoardView.GOAL_FLAG_PIECE)
	var flags: Array[int] = []                               # (P5-P) 안개 속 깃발·엔티티는 반짝이지 않는다(숨김 — 자리가 새지 않게)
	for fi: int in range(all_flags.size()):
		if not _board_view.is_flag_index_hidden(fi):
			flags.append(fi)
	var targets: Array[EntityView] = []
	for ev: EntityView in _entities.values():
		if EntityView.COLLECTIBLES.has(ev.entity_type) or ev.entity_type == &"npc":
			if not ev.collected and not ev.fog_hidden:
				targets.append(ev)
	var count: int = flags.size() + targets.size()
	if count == 0 or total_sec <= 0.0:
		return count
	var slot: float = total_sec / float(count)
	var pulse: float = minf(slot * 2.0, 0.4)
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	_sparkle = tw
	var layer: MultiMeshInstance3D = _board_view.get_layers().get(BoardView.GOAL_FLAG_PIECE, null)
	var k: int = 0
	for i: int in flags:
		if _reduce_motion:                                    # 크기 튐 없이 같은 시간 동안 고정 테두리(§7.7 — R-β ⑥)
			var ring: MeshInstance3D = _flag_ring(i, (all_flags[i] as Transform3D).origin)
			tw.tween_callback(_show_flag_ring.bind(ring, i, true)).set_delay(slot * float(k))
			tw.tween_callback(_show_flag_ring.bind(ring, i, false)).set_delay(slot * float(k) + pulse)
		elif layer != null:
			tw.tween_method(_pulse_flag_unless_fogged.bind(layer.multimesh, i, all_flags[i] as Transform3D), 0.0, 1.0, pulse) \
					.set_delay(slot * float(k))
		k += 1
	for ev: EntityView in targets:
		if _reduce_motion:
			ev.tween_highlight(tw, slot * float(k), pulse)
		else:
			ev.tween_react(tw, slot * float(k), pulse)
		k += 1
	return count


## 소개 반짝임이 아직 진행 중인가(화면이 그동안 매 프레임 그린다 — SV-2 ①)
func is_sparkle_playing() -> bool:
	return _sparkle != null and _sparkle.is_valid() and _sparkle.is_running()


## 소개 반짝임 Tween을 seconds만큼 앞당긴다(시험 보조 — advance와 같은 꼴)
func advance_sparkle(seconds: float) -> void:
	if _sparkle != null and _sparkle.is_valid():
		_sparkle.custom_step(seconds)


## 움직임 줄이기(UX-R20): 엔티티 상태 변화·소개 반짝임(다음 Tween부터)
func set_reduce_motion(on: bool) -> void:
	_reduce_motion = on
	for ev: EntityView in _entities.values():
		ev.reduce_motion = on
	var rig: CharacterRig = _actor.get_rig() if _actor != null else null
	if rig != null:                                          # (P6-I0) CharacterRig 계약 메서드(ARCHITECTURE v0.9.18 §9.1 — 기본 = 아무것도 안 함)
		rig.set_reduce_motion(on)
	if on and is_fog_fading():                               # (P5-P) 엷어지던 안개 경계 = 바로 끝 모습으로
		advance_fog(FOG_FADE_SEC)


func get_reduce_motion() -> bool:
	return _reduce_motion


## 깃발 i의 강조 고리(처음 부를 때 만든다)
func _flag_ring(i: int, at: Vector3) -> MeshInstance3D:
	while _flag_rings.size() <= i:
		var r: MeshInstance3D = EntityView.make_ring()
		add_child(r)
		_flag_rings.append(r)
	_flag_rings[i].position = at + Vector3(0.0, 0.04, 0.0)
	return _flag_rings[i]


## 깃발 강조 고리들(시험·진단)
func get_flag_rings() -> Array[MeshInstance3D]:
	return _flag_rings.duplicate()


static func _pulse_flag(t: float, mm: MultiMesh, index: int, base: Transform3D) -> void:
	var s: float = 1.0 + 0.35 * sin(PI * clampf(t, 0.0, 1.0))
	mm.set_instance_transform(index, Transform3D(base.basis.scaled(Vector3.ONE * s), base.origin))


## (P5-P) 반짝임 도중에 안개가 그 깃발을 덮으면 다시 그리지 않는다(숨김 변환 유지)
func _pulse_flag_unless_fogged(t: float, mm: MultiMesh, index: int, base: Transform3D) -> void:
	if not _board_view.is_flag_index_hidden(index):
		_pulse_flag(t, mm, index, base)


## (P5-P) 깃발 강조 고리 켜기·끄기 — 안개가 덮은 깃발의 고리는 켜지 않는다
func _show_flag_ring(ring: MeshInstance3D, index: int, on: bool) -> void:
	EntityView._set_visible(ring, on and not _board_view.is_flag_index_hidden(index))


# ------------------------------------------------------------------ 포트가 부르는 것(BoardPresenterAdapter)

func play_command(events: Array[SimulationEvent], generation: int, command_seq: int) -> void:
	var p: Dictionary = plan(events)
	var tw: Tween = _new_tween()
	_tick += 1
	var was_solid: Array[bool] = []
	for ev: EntityView in _clouds:
		was_solid.append(ev.state != &"gone")
		if not was_solid[-1]:
			ev.vanish_soon = is_vanish_soon(ev.entity_id, _tick)                  # 이 명령에서 생기는 구름 = 끝 크기를 tween_state가 이 값으로
	for step: Dictionary in p["steps"]:
		_schedule(tw, step)
	for i: int in range(_clouds.size()):
		var soon: bool = is_vanish_soon(_clouds[i].entity_id, _tick)
		if was_solid[i] and _clouds[i].state != &"gone" and soon != _clouds[i].vanish_soon:
			_clouds[i].tween_vanish_soon(tw, 0.0, float(p["total"]), soon)        # 있던 구름이 엷어진다 — 명령이 끝날 때 ⏳(2D)와 함께 끝 모습
	tw.tween_interval(float(p["total"]))
	tw.chain().tween_callback(_finish_command.bind(generation, command_seq, tw, _cell))   # _cell = 계획을 마친 뒤 = 이 명령의 끝 칸
	_active.append({"tween": tw, "g": generation, "seq": command_seq})
	command_started.emit(events, generation, command_seq)


## 성공·실패 연출(command_seq = −1로 완료) — LIM-T6 밖(ENDING은 시간 한도를 세지 않음 — LIM-T3)
func play_outcome(success: bool, failure: FailureInfo, generation: int) -> void:
	var tw: Tween = _new_tween()
	var rig: CharacterRig = _actor.get_rig()
	var state_name: StringName = &"success" if success else &"fail"
	var params: Dictionary = {} if success else {"kind": fail_kind(failure)}
	if success and _outcome_stars >= 0:
		params["stars"] = _outcome_stars
	_outcome_stars = -1
	var sec: float = OUTCOME_FALLBACK_SEC
	if rig != null:
		sec = maxf(rig.get_state_duration(state_name), 0.1)
		tw.tween_callback(rig.play_state.bind(state_name, params))
	tw.tween_interval(sec)
	tw.chain().tween_callback(_finish.bind(generation, -1, tw))
	_active.append({"tween": tw, "g": generation, "seq": -1})


## (P6-AR) 다음 성공 연출의 별 수(0~3 — 음수 = 모름: 예전 그대로 params {}). play_outcome이 한 번 쓰고 지운다
func set_outcome_stars(stars: int) -> void:
	_outcome_stars = stars


func get_outcome_stars() -> int:
	return _outcome_stars


## g 이하 세대의 진행 중 표현을 멈춘다 — 완료 신호 없음(ARCHITECTURE §5.3)
func cancel_upto(generation: int) -> void:
	var keep: Array[Dictionary] = []
	for a: Dictionary in _active:
		var tw: Tween = a["tween"]
		if int(a["g"]) <= generation:
			if tw != null and tw.is_valid():
				tw.kill()
		else:
			keep.append(a)
	_active = keep


## 애니메이션 없이 즉시 배치(Reset·취소 뒤·세션 시작). 진행 중 표현은 모두 멈춘다(완료 없음)
func sync_to(snapshot: BoardSnapshot) -> void:
	sync_calls += 1
	_kill_fog_tween()
	for a: Dictionary in _active:
		var tw: Tween = a["tween"]
		if tw != null and tw.is_valid():
			tw.kill()
	_active.clear()
	if snapshot == null:
		return
	var actor: Dictionary = snapshot.actor
	var was_at: Vector3 = _actor.position
	var was_facing: String = _facing
	_cell = EntityView.cell_of(actor.get("cell", Vector2i.ZERO))
	_h = int(actor.get("h", 0))
	_facing = String(actor.get("facing", "N"))
	_actor.place(BoardView.cell_to_local(_cell, _h), _facing)
	if snapshot.tick == 0 and is_inside_tree() and (was_facing != _facing or was_at.distance_to(_actor.position) > BoardView.CELL_SIZE * 0.1):
		returned_to_start.emit(_cell)
	var rig: CharacterRig = _actor.get_rig()
	if rig != null:
		rig.play_state(&"idle")
	for e: Variant in snapshot.entities:
		if not (e is Dictionary):
			continue
		var d: Dictionary = e
		var ev: EntityView = _entities.get(String(d.get("id", "")), null)
		if ev == null:
			continue
		var st: StringName = StringName(String(d.get("state", ev.state)))
		ev.apply_state(st, bool(d.get("collected", false)))
	_tick = snapshot.tick
	for ev: EntityView in _clouds:
		ev.set_vanish_soon(is_vanish_soon(ev.entity_id, _tick))
	_update_fog(_cell, true)                                  # (P5-P) 즉시 배치 = 안개도 즉시(처음 자리로 = 시작 칸 기준)
	_refresh_blobs()


func set_speed(multiplier: float) -> void:
	_speed = clampf(multiplier, SPEED_MIN, SPEED_MAX)
	var rig: CharacterRig = _actor.get_rig()
	if rig != null:
		rig.set_playback_speed(_speed)


## 시험 보조: 진행 중 Tween을 seconds(실제 초 — 속도 배율 적용 전)만큼 앞당긴다(트리 프레임 없이 결정적으로)
func advance(seconds: float) -> void:
	for a: Dictionary in _active.duplicate():
		var tw: Tween = a["tween"]
		if tw != null and tw.is_valid():
			tw.custom_step(seconds)
	_prune()
	advance_fog(seconds)


# ------------------------------------------------------------------ 계획표

## 이벤트 열 → {steps: Array[{t, d, kind, event}], total: 초, budget: 초(LIM-T6 ①~③), scale: 줄인 비율(≤ 1)} — 모두 1배속
static func plan(events: Array[SimulationEvent]) -> Dictionary:
	var steps: Array[Dictionary] = []
	var cursor: float = 0.0
	var beat_t: float = -1.0            # 마지막 보코 박자 시작
	var beat_d: float = 0.0
	var interact_t: float = -1.0        # 이 명령의 상호작용 박자 시작(하나만)
	for e: SimulationEvent in events:
		if e == null:
			continue
		match e.type:
			SimulationEventTypes.ACTOR_MOVED, SimulationEventTypes.ACTOR_CONVEYED, SimulationEventTypes.ACTOR_BLOCKED, SimulationEventTypes.ACTOR_WAITED:
				steps.append(_step(cursor, WALK_SEC, e.type, e))
				beat_t = cursor
				beat_d = WALK_SEC
				cursor += WALK_SEC
			SimulationEventTypes.ACTOR_JUMPED:
				steps.append(_step(cursor, JUMP_SEC, e.type, e))
				beat_t = cursor
				beat_d = JUMP_SEC
				cursor += JUMP_SEC
			SimulationEventTypes.ACTOR_TURNED:
				steps.append(_step(cursor, TURN_SEC, e.type, e))
				beat_t = cursor
				beat_d = TURN_SEC
				cursor += TURN_SEC
			SimulationEventTypes.ACTOR_FELL:
				steps.append(_step(cursor, FALL_SEC, e.type, e))
				beat_t = cursor
				beat_d = FALL_SEC
				cursor += FALL_SEC
			SimulationEventTypes.OUT_OF_FUEL:
				steps.append(_step(cursor, FUEL_SEC, e.type, e))
				beat_t = cursor
				beat_d = FUEL_SEC
				cursor += FUEL_SEC
			SimulationEventTypes.ITEM_USED, SimulationEventTypes.ITEM_DELIVERED, SimulationEventTypes.NPC_SPOKE, SimulationEventTypes.INTERACTED_NOTHING:
				if interact_t < 0.0:
					interact_t = cursor
					steps.append(_step(cursor, INTERACT_SEC, &"interact", e))
					beat_t = cursor
					beat_d = INTERACT_SEC
					cursor += INTERACT_SEC
				if e.type == SimulationEventTypes.NPC_SPOKE:              # 받기(item_delivered)는 NPC 상태 변화(served)가 보여 준다
					steps.append(_step(interact_t + 0.1, CHANGE_SEC, &"react", e))
			SimulationEventTypes.ITEM_COLLECTED:
				if String(e.data.get("entity_type", "")) == "coin" and beat_t >= 0.0:
					# 코인은 밟으면 자동(짧은 반짝) — 직전 박자 끝에 맞춘다(시간을 더하지 않음)
					steps.append(_step(maxf(beat_t, beat_t + beat_d - COLLECT_SEC), COLLECT_SEC, &"collect", e))
				else:
					if interact_t < 0.0:
						interact_t = cursor
						steps.append(_step(cursor, INTERACT_SEC, &"interact", e))
						beat_t = cursor
						beat_d = INTERACT_SEC
						cursor += INTERACT_SEC
					steps.append(_step(interact_t + 0.2, COLLECT_SEC, &"collect", e))
			SimulationEventTypes.ENTITY_STATE_CHANGED:
				var cause: String = String(e.data.get("cause", ""))
				if cause == "tick":
					steps.append(_step(cursor, CLOUD_SEC, &"state", e))         # 명령 맨 앞 — 보코 동작과 동시에
				elif cause == "interact":
					if interact_t < 0.0:
						interact_t = cursor
						steps.append(_step(cursor, INTERACT_SEC, &"interact", e))
						beat_t = cursor
						beat_d = INTERACT_SEC
						cursor += INTERACT_SEC
					steps.append(_step(interact_t + 0.15, CHANGE_SEC, &"state", e))
				elif beat_t >= 0.0:
					steps.append(_step(maxf(beat_t, beat_t + beat_d - CHANGE_SEC), CHANGE_SEC, &"state", e))
				else:
					steps.append(_step(cursor, CHANGE_SEC, &"state", e))
			_:
				pass                                                            # resource_changed·goal_progress = HUD
	var total: float = cursor
	for s: Dictionary in steps:
		total = maxf(total, float(s["t"]) + float(s["d"]))
	var budget: float = float(InstantPresenter.present_nominal_ms(events) - InstantPresenter.NOMINAL_FRAME_MS) / 1000.0
	var scale: float = 1.0
	if total > budget and total > 0.0:
		scale = budget / total
		for s: Dictionary in steps:
			s["t"] = float(s["t"]) * scale
			s["d"] = float(s["d"]) * scale
		total = budget
	return {"steps": steps, "total": total, "budget": budget, "scale": scale}


## 실패 연출 종류(CharacterRig fail params.kind — ARCHITECTURE §9.1 N-A05)
static func fail_kind(failure: FailureInfo) -> StringName:
	if failure == null:
		return &"other"
	match failure.code:
		FailureCodes.FELL_VOID:
			return &"vanish" if String(failure.message_args.get("cause", "")) == "vanish" else &"fall"
		FailureCodes.FELL_WATER:
			return &"water"
		FailureCodes.OUT_OF_FUEL:
			return &"fuel"
		FailureCodes.STEP_LIMIT, FailureCodes.COMMAND_LIMIT, FailureCodes.TIME_LIMIT, FailureCodes.CALL_DEPTH_LIMIT:
			return &"limit"
		FailureCodes.ENDLESS_LOOP, FailureCodes.CONVEYOR_LOOP:
			return &"loop"
	return &"other"


static func _step(t: float, d: float, kind: StringName, e: SimulationEvent) -> Dictionary:
	return {"t": t, "d": d, "kind": kind, "event": e}


# ------------------------------------------------------------------ 실행

func _new_tween() -> Tween:
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.set_speed_scale(_speed)
	return tw


## 명령 연출 끝: 안개를 그 명령의 끝 칸 기준으로 다시(§6.16 "명령 연출이 끝날 때마다") → 완료 신호
func _finish_command(generation: int, command_seq: int, tw: Tween, end_cell: Vector2i) -> void:
	_update_fog(end_cell, false)
	_refresh_blobs()
	_finish(generation, command_seq, tw)


func _finish(generation: int, command_seq: int, tw: Tween) -> void:
	for i: int in range(_active.size()):
		if _active[i]["tween"] == tw:
			_active.remove_at(i)
			break
	presentation_finished.emit(generation, command_seq)


func _prune() -> void:
	var keep: Array[Dictionary] = []
	for a: Dictionary in _active:
		var tw: Tween = a["tween"]
		if tw != null and tw.is_valid():
			keep.append(a)
	_active = keep


func _schedule(tw: Tween, step: Dictionary) -> void:
	var t: float = step["t"]
	var d: float = step["d"]
	var e: SimulationEvent = step["event"]
	var kind: StringName = step["kind"]
	var rig: CharacterRig = _actor.get_rig()
	match kind:
		SimulationEventTypes.ACTOR_MOVED, SimulationEventTypes.ACTOR_JUMPED, SimulationEventTypes.ACTOR_CONVEYED:
			var from_cell: Vector2i = _cell_field(e, "from", _cell)
			var to_cell: Vector2i = _cell_field(e, "to", _cell)
			var from_h: int = int(e.data.get("from_h", _h))
			var to_h: int = int(e.data.get("to_h", _board_view.get_height(to_cell)))
			if kind == SimulationEventTypes.ACTOR_CONVEYED:
				to_h = _board_view.get_height(to_cell)
				from_h = _board_view.get_height(from_cell)
			var state_name: StringName = &"walk"
			var params: Dictionary = {}
			if kind == SimulationEventTypes.ACTOR_JUMPED:
				state_name = &"jump"
				params = {"height_delta": to_h - from_h}
			elif kind == SimulationEventTypes.ACTOR_CONVEYED:
				state_name = &"idle"           # 미끄러짐(트윈), 리그는 idle(CE §8.10)
			if rig != null:
				tw.tween_callback(rig.play_state.bind(state_name, params)).set_delay(t)
			tw.tween_property(_actor, "position", BoardView.cell_to_local(to_cell, to_h), d) \
					.from(BoardView.cell_to_local(from_cell, from_h)).set_delay(t)
			if state_name == &"walk" and rig != null:
				tw.tween_callback(rig.play_state.bind(&"idle", {})).set_delay(t + d)
			_cell = to_cell
			_h = to_h
			if e.data.has("facing"):
				_facing = String(e.data["facing"])
		SimulationEventTypes.ACTOR_TURNED:
			var from_yaw: float = ActorView.facing_yaw(String(e.data.get("from_facing", _facing)))
			var to_facing: String = String(e.data.get("to_facing", _facing))
			var to_yaw: float = from_yaw + wrapf(ActorView.facing_yaw(to_facing) - from_yaw, -PI, PI)
			var turn: StringName = StringName(String(e.data.get("turn", "right")))
			if rig != null:
				tw.tween_callback(rig.play_state.bind(&"turn", {"direction": turn})).set_delay(t)
			tw.tween_property(_actor.get_body(), "rotation:y", to_yaw, d).from(from_yaw).set_delay(t)
			_actor.tween_turn_arc(tw, t, turn, from_yaw)
			_facing = to_facing
		SimulationEventTypes.ACTOR_BLOCKED:
			var here: Vector3 = BoardView.cell_to_local(_cell, _h)
			var at: Vector2i = _cell_field(e, "at", _cell + Dir.delta(Dir.from_code(_facing)))
			var dir3 := Vector3(float(at.x - _cell.x), 0.0, float(at.y - _cell.y)).normalized()
			var near: Vector3 = here + dir3 * (BoardView.CELL_SIZE * BUMP_REACH)
			if rig != null:
				tw.tween_callback(rig.play_state.bind(&"walk", {"bump": true})).set_delay(t)
				tw.tween_callback(rig.play_state.bind(&"idle", {})).set_delay(t + d)
			tw.tween_property(_actor, "position", near, d * 0.45).from(here).set_delay(t)
			tw.tween_property(_actor, "position", here, d * 0.55).from(near).set_delay(t + d * 0.45)
		SimulationEventTypes.ACTOR_WAITED:
			if rig != null:
				tw.tween_callback(rig.play_state.bind(&"idle", {})).set_delay(t)
		SimulationEventTypes.ACTOR_FELL:
			var into: Vector2i = _cell_field(e, "into", _cell)
			var hazard: String = String(e.data.get("hazard", "fall"))
			var by: String = String(e.data.get("by_command", "move"))
			var kind_param: StringName = &"vanish" if by == "vanish" else StringName(hazard)
			var here2: Vector3 = BoardView.cell_to_local(_cell, _h)
			var edge: Vector3 = BoardView.cell_to_local(into, _h)
			if rig != null:
				tw.tween_callback(rig.play_state.bind(&"fail", {"kind": kind_param})).set_delay(t)
			var step_d: float = 0.0 if into == _cell else d * 0.35
			if step_d > 0.0:
				tw.tween_property(_actor, "position", edge, step_d).from(here2).set_delay(t)
			var depth: float = WATER_SINK if hazard == "water" else FALL_DEPTH
			var base: Vector3 = edge if into != _cell else here2
			tw.tween_property(_actor, "position", base - Vector3(0.0, depth, 0.0), d - step_d).from(base) \
					.set_delay(t + step_d).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			_cell = into
		SimulationEventTypes.OUT_OF_FUEL:
			if rig != null:
				tw.tween_callback(rig.play_state.bind(&"fail", {"kind": &"fuel"})).set_delay(t)
		&"interact":
			var p: Dictionary = {}
			if e.type == SimulationEventTypes.INTERACTED_NOTHING:
				p = {"kind": &"nothing"}
			if rig != null:
				tw.tween_callback(rig.play_state.bind(&"interact", p)).set_delay(t)
		&"react":
			var target: EntityView = _entities.get(String(e.data.get("entity_id", "")), null)
			if target != null:
				target.tween_react(tw, t, d)
		&"collect":
			var got: EntityView = _entities.get(String(e.data.get("entity_id", "")), null)
			if got != null:
				got.tween_collect(tw, t, d)
		&"state":
			var ev: EntityView = _entities.get(String(e.data.get("entity_id", "")), null)
			if ev != null:
				ev.tween_state(tw, t, d, StringName(String(e.data.get("to_state", ev.state))))


static func _cell_field(e: SimulationEvent, key: String, fallback: Vector2i) -> Vector2i:
	var v: Variant = e.data.get(key, null)
	if v is Vector2i:
		return v
	if v is Array and (v as Array).size() == 2:
		return Vector2i(int((v as Array)[0]), int((v as Array)[1]))
	return fallback


# ------------------------------------------------------------------ (P5-P) 안개 — UI_UX_SPEC §6.16(표현 전용)

## 안개 반지름(ARCHITECTURE §7.2 P5 블록): 0 = 끔. 보코 표현 기준 칸에서 맨해튼 거리 > radius = 타일 흐림·엔티티·깃발 숨김.
## 범위 밖 값은 0~BoardFog.RADIUS_MAX로 자른다(범위 검사는 검증기 G7). 바꾸면 지금 칸 기준으로 즉시 다시 그린다
func set_fog_radius(radius: int) -> void:
	_fog_radius = clampi(radius, 0, BoardFog.RADIUS_MAX)
	if _fog_radius == 0:
		_kill_fog_tween()
		_board_view.disable_fog()
		for ev: EntityView in _entities.values():
			if ev.fog_hidden:
				ev.set_fog_hidden(false)
		_set_fog_list([] as Array[Vector2i])
		_refresh_blobs()
		return
	_board_view.enable_fog(_fog_color())
	_update_fog(_cell, true)
	_refresh_blobs()


func get_fog_radius() -> int:
	return _fog_radius


## (P5-I0) 안개 안에서도 그리는 엔티티 id(presentation.fog_reveal). 바꾸면 지금 칸 기준으로 즉시 다시 그린다(안개가 없으면 기억만)
func set_fog_reveal(entity_ids: Array[StringName]) -> void:
	_fog_reveal.clear()
	for id: StringName in entity_ids:
		_fog_reveal[String(id)] = true
	if _fog_radius > 0:
		_update_fog(_cell, true)
		_refresh_blobs()


## 안개 안에서도 그리는 엔티티 id(이름 순)
func get_fog_reveal() -> Array[StringName]:
	var keys: Array = _fog_reveal.keys()
	keys.sort()
	var out: Array[StringName] = []
	for k: Variant in keys:
		out.append(StringName(String(k)))
	return out


func is_fog_revealed(entity_id: String) -> bool:
	return _fog_reveal.has(entity_id)


## 안개를 계산한 표현 기준 칸(마지막으로 다시 그린 칸)
func get_fog_center() -> Vector2i:
	return _fog_center


## 그 칸이 지금 안개 칸인가(그린 상태 기준 — 안개 없음 = false)
func is_cell_fogged(cell: Vector2i) -> bool:
	return _fog_hidden.has(cell)


## 지금 안개 칸 목록(행 우선 — fog_changed가 보낸 것과 같은 값)
func get_fog_hidden_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c: Variant in _fog_hidden.keys():
		out.append(c as Vector2i)
	return out


## 경계가 엷어지고 짙어지는 중인가(FOG_FADE_SEC — 움직임 줄이기 = 언제나 false)
func is_fog_fading() -> bool:
	return _fog_tween != null and _fog_tween.is_valid() and _fog_tween.is_running()


## 시험 보조: 안개 경계 트윈을 seconds만큼 앞당긴다(advance가 함께 부른다 — 트리 프레임 없이 결정적으로)
func advance_fog(seconds: float) -> void:
	if _fog_tween != null and _fog_tween.is_valid():
		_fog_tween.custom_step(seconds)


func _fog_color() -> Color:
	return _library.palette.fog if _library != null else LowPolyPalette.new().fog


## 안개를 center 기준으로 다시: 엔티티·깃발은 즉시, 타일은 바뀐 칸만 FOG_FADE_SEC(instant·움직임 줄이기·트리 밖 = 즉시)
func _update_fog(center: Vector2i, instant: bool) -> void:
	_fog_center = center
	if _fog_radius <= 0:
		return
	var list: Array[Vector2i] = BoardFog.hidden_cells(_board_view.get_board_size(), center, _fog_radius)
	var hidden: Dictionary = {}
	for c: Vector2i in list:
		hidden[c] = true
	for ev: EntityView in _entities.values():
		var h: bool = BoardFog.is_fogged(ev.cell, center, _fog_radius) and not _fog_reveal.has(ev.entity_id)
		if h != ev.fog_hidden:
			ev.set_fog_hidden(h)
	for gc: Vector2i in _board_view.get_goal_cells():
		_board_view.set_goal_flag_hidden(gc, hidden.has(gc))
	for i: int in range(_flag_rings.size()):
		if _board_view.is_flag_index_hidden(i):
			_flag_rings[i].visible = false
	_kill_fog_tween()
	_fog_from.clear()
	_fog_to.clear()
	var size: Vector2i = _board_view.get_board_size()
	for z: int in range(size.y):
		for x: int in range(size.x):
			var cell := Vector2i(x, z)
			if _board_view.get_tile(cell) == BoardView.VOID_TILE:
				continue
			var target: float = 1.0 if hidden.has(cell) else 0.0
			var now: float = _board_view.get_cell_fog(cell)
			if not is_equal_approx(now, target):
				_fog_from[cell] = now
				_fog_to[cell] = target
	if instant or _reduce_motion or not is_inside_tree() or _fog_to.is_empty():
		_fog_step(1.0)
		_fog_from.clear()
		_fog_to.clear()
	else:
		_fog_tween = create_tween()
		_fog_tween.tween_method(_fog_step, 0.0, 1.0, FOG_FADE_SEC)
	_set_fog_list(list)


func _fog_step(t: float) -> void:
	for cell: Variant in _fog_to.keys():
		_board_view.set_cell_fog(cell as Vector2i, lerpf(float(_fog_from[cell]), float(_fog_to[cell]), t))


func _kill_fog_tween() -> void:
	if _fog_tween != null and _fog_tween.is_valid():
		_fog_tween.kill()
	_fog_tween = null


func _set_fog_list(list: Array[Vector2i]) -> void:
	var same: bool = list.size() == _fog_hidden.size()
	if same:
		for c: Vector2i in list:
			if not _fog_hidden.has(c):
				same = false
				break
	if same:
		return
	_fog_hidden.clear()
	for c2: Vector2i in list:
		_fog_hidden[c2] = true
	fog_changed.emit(list.duplicate())
