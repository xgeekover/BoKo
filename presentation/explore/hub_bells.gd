class_name HubBells
extends Node3D
## (P6-EX — GAME_DESIGN §4.1.5 · DATA_MODEL §8.2.2 HubCollectible · MODULE_SYSTEM §3.4.11 끝 "P6 새 선택 필드" 표) 허브 바람방울.
## 허브(WorldHubController)가 진입 때 하나 붙인다: setup(services, world_id, content, palette) → ProgressionService.hub_collectibles(world)
##   줄마다 마커(`marker` = 허브 씬 뿌리 기준 노드 경로)를 찾는다 — 없으면 **그 방울만 빼고** 모듈 보고서 issues[]에 런타임 문제
##   `REF_MARKER_MISSING`(Node3D가 아니면 `REF_MARKER_WRONG_TYPE`)을 덧붙인다. 월드는 그대로 연다(CR-PR-5 · N-S-05).
##   그리기 = 줍지 않았고 보임(visible_when 충족) — 모양 `core.mesh.wind_bell`(원점 = 고리 = 마커 자리) + 반짝 `core.fx.bell_glint`(같은 자리,
##   ProceduralFx.build_for — 움직임 줄이기면 멈춘 반짝 하나). 진행이 바뀌면(refresh) 다시 맞춘다(visible_when 충족 → 나타남).
## 줍기(Queen 결정 — 브리프 3.8): 보코 발(PlayerController 원점)과 마커의 **수평 거리 ≤ 0.8 m** 그리고 **마커 높이 − 발 높이 ∈ [0.3, 1.8] m**.
##   플레이어 입력이 켜진 동안(대화·컷신 아님)만 본다. 줍기 = ProgressionService.pick_collectible(저장 한 번 · 코인 · 보너스 · 업적 · 알림 = 서비스) →
##   ok면 방울이 사라지고(움직임 줄이기가 아니면 PICK_POP_SEC 동안 작아지며) 신호 bell_picked — 허브가 소리를 낸다(ExploreSfx.play_wind_bell —
##   화면 짝 = 방울이 사라짐 + HUD 🔔 수가 오름). 실패(읽기 전용 저장 등)면 방울은 그대로 두고, 그 자리를 벗어났다 다시 들어올 때까지 다시
##   묻지 않는다(매 프레임 시도·로그가 쌓이지 않게) — 신호 bell_refused(id, code).
## 흔들림: 천천히 좌우로(SWAY_HZ — 깜빡임 아님). 움직임 줄이기 = 흔들림·작아짐 없음.
## 모양·반짝 = 자산 키 표의 두 줄(core.mesh.wind_bell · core.fx.bell_glint — P6-AR 1b)이 가리키는 생성기만(P6-I0 CR-EX-3: 단계 1b의 `procedural:` 대체 길은
##   지웠다). 키가 풀리지 않으면 그 그림 없이(방울 줍기는 그대로) WARN 한 줄 `bell_asset_unresolved`.
## R-8: module_id 문자열이 없다(world_id·collectible_id·marker는 데이터에서 온다).
## (P7-O3 — 조사 PB C-2 구현만, '낮음'에서 끌지는 단계 3 — Q-PB-7) 반짝 비용 줄이기 — 그림 · 움직임 줄이기 대체는 그대로:
##   ① 재질 공유: 방울마다 반짝을 만들 때 자원 사전 `_fx_shared`를 넘겨 입자 처리 재질(크기 곡선 포함) · 조각 메시 · 멈춘 반짝 메시를 허브 하나에서
##      한 벌만 만든다(예전 = 방출기마다 새 ParticleProcessMaterial · 메시 · 곡선 텍스처). 허브가 사라지면 이 노드와 함께 풀린다(정적 캐시 아님).
##   ② 화면 밖이면 멈춤: 반짝의 보이는 상자 = ProceduralFx.visibility_box(fx_bell_glint)(반짝이 닿는 곳에 맞춤 — 예전 8 m 상자는 화면 밖 방울도
##      보인다고 셌다). 엔진은 보이는 상자가 화면에 들지 않는 입자를 처리하지도 그리지도 않는다.
##   ③ 비율 연결: set_fx_ratio가 **이미 붙은 반짝에도** 곧바로 입자 비율을 건다(예전 = 다음에 만드는 반짝만 — 지금 붙은 것은 허브의
##      QualityPresets.apply가 트리를 돌 때만 맞았다). 다시 만드는 반짝(움직임 줄이기 바뀜 · 새로 보이는 방울)도 지금 비율로 만든다.

signal bell_picked(collectible_id: StringName, value: Dictionary)
signal bell_refused(collectible_id: StringName, code: StringName)

const MESH_KEY: String = "core.mesh.wind_bell"
const GLINT_KEY: String = "core.fx.bell_glint"
const PICK_RADIUS: float = 0.8
const PICK_MIN_RISE: float = 0.3
const PICK_MAX_RISE: float = 1.8
const NODE_PREFIX: String = "WindBell_"
const META_COLLECTIBLE: StringName = &"boko_collectible"
const SWAY_HZ: float = 0.4
const SWAY_RAD: float = 0.12
const PICK_POP_SEC: float = 0.3
const CODE_MISSING: StringName = &"REF_MARKER_MISSING"
const CODE_WRONG_TYPE: StringName = &"REF_MARKER_WRONG_TYPE"
const WORLD_FILE: String = "world.json"
const LOG_CATEGORY: StringName = &"scene"

var _services: AppServices = null
var _world_id: StringName = &""
var _content: Node3D = null
var _palette: LowPolyPalette = null
var _resolve: Callable = Callable()
var _markers: Dictionary = {}        # collectible_id → Node3D(찾은 마커)
var _order: Array[StringName] = []   # 파일 순서(찾은 것만)
var _bells: Dictionary = {}          # collectible_id → Node3D(그린 방울)
var _armed: Dictionary = {}          # collectible_id → bool(이번에 들어오면 줍기를 묻는다)
var _skipped: Array[Dictionary] = [] # [{collectible_id, marker, code}]
var _reduce_motion: bool = false
var _fx_ratio: float = 1.0
var _fx_shared: Dictionary = {}      # (P7-O3 ①) ProceduralFx 자원 나눠 쓰기 사전(반짝 재질 · 조각 메시 · 멈춘 반짝 메시 — 이 허브 하나)
var _mesh: ArrayMesh = null
var _unresolved_warned: Dictionary = {}   # 자산 키 → true(풀리지 않음 WARN 한 번)
var _player: Node3D = null
var _clock: float = 0.0


## resolve_source = (Core 자산 키) -> source. 없으면 services.assets.resolve
func setup(services: AppServices, world_id: StringName, content: Node3D, palette: LowPolyPalette, reduce_motion: bool) -> void:
	_services = services
	_world_id = world_id
	_content = content
	_palette = palette if palette != null else LowPolyPalette.new()
	_reduce_motion = reduce_motion
	if services != null and services.assets != null:
		var assets: AssetLoaderPort = services.assets
		_resolve = func(key: String) -> String: return assets.resolve(key, "")
	_find_markers()
	refresh()


func set_player(player: Node3D) -> void:
	_player = player


## 움직임 줄이기가 바뀌면 반짝을 다시 만든다(입자 ↔ 멈춘 반짝)·흔들림을 멈춘다
func set_reduce_motion(on: bool) -> void:
	if _reduce_motion == on:
		return
	_reduce_motion = on
	for id: Variant in _bells.keys():
		var bell: Node3D = _bells[id] as Node3D
		bell.rotation = Vector3.ZERO
		_replace_glint(bell)


## 늘 도는 반짝의 입자 비율(품질 particle_ratio — 허브 apply_quality가 넘긴다). (P7-O3 ③) 이미 붙은 반짝에도 곧바로 건다
func set_fx_ratio(ratio: float) -> void:
	_fx_ratio = clampf(ratio, 0.0, 1.0)
	for id: Variant in _bells.keys():
		var glint: Node = (_bells[id] as Node3D).get_node_or_null(^"Glint")
		if glint == null:
			continue
		for e: Node in glint.find_children("*", "GPUParticles3D", true, false):
			(e as GPUParticles3D).amount_ratio = _fx_ratio


## 지금 입자 비율(시험 · 진단)
func get_fx_ratio() -> float:
	return _fx_ratio


## 진행에 맞춰 다시 그린다: 줍지 않았고 보이는 것 = 있음, 나머지 = 없음
func refresh() -> void:
	var want: Dictionary = {}
	for row: Dictionary in _rows():
		var id := StringName(String(row.get("collectible_id", "")))
		if _markers.has(id) and not bool(row.get("collected", false)) and bool(row.get("visible", false)):
			want[id] = true
	for id: Variant in _bells.keys():
		if not want.has(id):
			(_bells[id] as Node3D).queue_free()
			_bells.erase(id)
	for id: StringName in _order:
		if want.has(id) and not _bells.has(id):
			_bells[id] = _make_bell(id, _markers[id] as Node3D)
			_armed[id] = true


## 그려진(주울 수 있는) 방울 id — 파일 순서
func get_drawn_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in _order:
		if _bells.has(id):
			out.append(id)
	return out


func get_bell_node(collectible_id: StringName) -> Node3D:
	return _bells.get(collectible_id, null) as Node3D


func get_marker(collectible_id: StringName) -> Node3D:
	return _markers.get(collectible_id, null) as Node3D


## 마커가 없어 뺀 방울 [{collectible_id, marker, code}]
func get_skipped() -> Array[Dictionary]:
	return _skipped.duplicate()


## 줍기 판정(Queen 결정): 수평 ≤ PICK_RADIUS · 마커 높이 − 발 높이 ∈ [PICK_MIN_RISE, PICK_MAX_RISE]
static func in_pick_range(feet: Vector3, marker: Vector3) -> bool:
	var rise: float = marker.y - feet.y
	return Vector2(marker.x - feet.x, marker.z - feet.z).length() <= PICK_RADIUS and rise >= PICK_MIN_RISE and rise <= PICK_MAX_RISE


## 발 자리에서 주울 수 있는 방울을 줍는다(물리 프레임마다 — 시험은 직접 불러도 된다). 주운 id 목록
func check(feet: Vector3) -> Array[StringName]:
	var picked: Array[StringName] = []
	for id: StringName in get_drawn_ids():
		var marker: Node3D = _markers[id] as Node3D
		if not is_instance_valid(marker) or not marker.is_inside_tree():
			continue
		if not in_pick_range(feet, marker.global_position):
			_armed[id] = true
			continue
		if not bool(_armed.get(id, true)):
			continue
		_armed[id] = false
		if _pick(id):
			picked.append(id)
	return picked


func _physics_process(_delta: float) -> void:
	var pc := _player as PlayerController
	if pc == null or not is_instance_valid(pc) or not pc.is_inside_tree() or not pc.is_input_enabled() or pc.is_recovering():
		return
	check(pc.global_position)


func _process(delta: float) -> void:
	if _reduce_motion or _bells.is_empty():
		return
	_clock += delta
	var a: float = sin(_clock * TAU * SWAY_HZ) * SWAY_RAD
	for id: Variant in _bells.keys():
		var bell: Node3D = _bells[id] as Node3D
		if bell.has_meta(&"popping"):
			continue
		bell.rotation = Vector3(0.0, 0.0, a)


func _pick(id: StringName) -> bool:
	if _services == null or _services.progression == null:
		return false
	var r: Result = _services.progression.pick_collectible(_world_id, id)
	if not r.ok:
		var code: StringName = r.error.code if r.error != null else &""
		_log_info("wind bell not picked", {"collectible_id": String(id), "code": String(code)})
		bell_refused.emit(id, code)
		return false
	var bell: Node3D = _bells.get(id, null) as Node3D
	_bells.erase(id)
	_armed.erase(id)
	if bell != null:
		_vanish(bell)
	bell_picked.emit(id, r.value as Dictionary if r.value is Dictionary else {})
	return true


func _vanish(bell: Node3D) -> void:
	if _reduce_motion or not bell.is_inside_tree():
		bell.queue_free()
		return
	bell.set_meta(&"popping", true)
	var tw: Tween = bell.create_tween()
	tw.tween_property(bell, ^"scale", Vector3.ONE * 1.25, PICK_POP_SEC * 0.35)
	tw.tween_property(bell, ^"scale", Vector3.ONE * 0.05, PICK_POP_SEC * 0.65)
	tw.tween_callback(bell.queue_free)


func _rows() -> Array[Dictionary]:
	if _services == null or _services.progression == null or _world_id == &"":
		var none: Array[Dictionary] = []
		return none
	return _services.progression.hub_collectibles(_world_id)


## 진입 때 한 번: 마커 찾기 — 없음·Node3D 아님 = 그 방울만 빼고 런타임 문제 하나(월드는 연다)
func _find_markers() -> void:
	_markers.clear()
	_order.clear()
	_skipped.clear()
	var rows: Array[Dictionary] = _rows()
	for i: int in range(rows.size()):
		var id := StringName(String(rows[i].get("collectible_id", "")))
		var path: String = String(rows[i].get("marker", ""))
		var node: Node = _content.get_node_or_null(NodePath(path)) if _content != null and path != "" else null
		if node is Node3D:
			_markers[id] = node
			_order.append(id)
			continue
		_report(i, id, path, CODE_MISSING if node == null else CODE_WRONG_TYPE)


func _report(index: int, id: StringName, path: String, code: StringName) -> void:
	_skipped.append({"collectible_id": id, "marker": path, "code": code})
	var scene: String = _content.scene_file_path if _content != null else ""
	var message: String = "marker \"%s\" not found in %s" % [path, scene] if code == CODE_MISSING \
			else "marker \"%s\" is not a Node3D in %s" % [path, scene]
	var details: Dictionary = {"collectible_id": String(id), "marker": path}
	if _services != null and _services.logger != null:
		var data: Dictionary = details.duplicate()
		data["code"] = String(code)
		data["world_id"] = String(_world_id)
		_services.logger.warn(LOG_CATEGORY, "wind bell skipped — its marker is missing", data)
	if _services != null and _services.modules != null:
		var issue: ModuleIssue = ModuleIssue.error(code, WORLD_FILE, "$.hub.collectibles[%d].marker" % index, message, details)
		issue.phase = &"runtime"
		_services.modules.report_runtime_issue(_world_id, issue)


func _make_bell(id: StringName, marker: Node3D) -> Node3D:
	var bell := Node3D.new()
	bell.name = NODE_PREFIX + String(marker.name)
	bell.set_meta(META_COLLECTIBLE, id)
	add_child(bell)
	bell.global_position = marker.global_position
	var mi := MeshInstance3D.new()
	mi.name = "Bell"
	mi.mesh = _bell_mesh()
	bell.add_child(mi)
	_replace_glint(bell)
	return bell


func _bell_mesh() -> ArrayMesh:
	if _mesh != null:
		return _mesh
	var gen: StringName = _generator(MESH_KEY)
	if gen == &"":
		return null
	_mesh = ProceduralAssetLibrary.new(_palette).build_mesh(gen)
	return _mesh


func _replace_glint(bell: Node3D) -> void:
	var old: Node = bell.get_node_or_null(^"Glint")
	if old != null:
		bell.remove_child(old)
		old.queue_free()
	var gen: StringName = _generator(GLINT_KEY)
	var fx: Node3D = ProceduralFx.build_for(gen, _palette, true, _fx_ratio, _reduce_motion, _fx_shared) if gen != &"" else null
	if fx == null:
		return
	fx.name = "Glint"
	bell.add_child(fx)


## 자산 키 → 생성기 이름(키 표 source `procedural:<생성기>`). 풀리지 않으면 &"" + WARN 한 번
func _generator(key: String) -> StringName:
	var s: String = String(_resolve.call(key)) if _resolve.is_valid() else ""
	var gen: StringName = ProceduralAssetLibrary.generator_of(s) if s.begins_with(ProceduralAssetLibrary.PREFIX) else &""
	if gen == &"" and not _unresolved_warned.has(key):
		_unresolved_warned[key] = true
		if _services != null and _services.logger != null:
			_services.logger.warn(LOG_CATEGORY, "wind bell asset key did not resolve", {"code": "bell_asset_unresolved", "key": key,
					"source": s, "world_id": String(_world_id)})
	return gen


func _log_info(message: String, data: Dictionary) -> void:
	if _services != null and _services.logger != null:
		var d: Dictionary = data.duplicate()
		d["world_id"] = String(_world_id)
		_services.logger.info(LOG_CATEGORY, message, d)
