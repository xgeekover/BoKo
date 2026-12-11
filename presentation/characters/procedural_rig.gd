@abstract
class_name ProceduralRig
extends CharacterRig
## 절차 리그 공통 몸체(ADR-0010 결정 3·5 — "트윈 기반 절차 애니메이션"). ProceduralBokoRig·ProceduralNpcRig는 모델(부품)만 다르게 만든다.
## 규칙(ARCHITECTURE §9.1): **제자리 애니메이션만** — 리그 루트(self)의 위치·방향은 바꾸지 않는다. 움직이는 것은 안쪽 부품뿐이고
## 한 번 재생 상태가 끝나면 모든 부품이 쉬는 자세로 돌아온다(루트 모션 없음). 이동·방향 전환은 리그 밖(물리·트윈)이 한다.
## 반복 상태(idle·walk·run): 위상 트윈 2개(숨쉬기 1.6 s, 걸음 1주기)가 위상을 돌리고 자세는 locomotion 혼합 가중치로 계산한다.
## 한 번 재생(turn·jump·interact·success·fail): 상태마다 평행 트윈(키프레임 = 지연 + 길이) 하나, 길이 = get_state_duration(state).
## 끝나면 state_finished(state). 다른 상태가 끼어들어 끊긴 한 번 재생도 state_finished를 보낸다(다음 프레임 — 기다리는 쪽이 멈추지 않게).

const DURATIONS: Dictionary = {
	&"idle": 1.6, &"walk": 0.45, &"run": 0.3, &"turn": 0.3,
	&"jump": 0.5, &"interact": 0.5, &"success": 1.2, &"fail": 1.2,
}   # 1.0배속 기준(GAME_DESIGN §3.3 — fail은 종류와 무관하게 1.2 s, N-A 메모)
const LOOP_STATES: Array[StringName] = [&"idle", &"walk", &"run"]
const ONE_SHOT_STATES: Array[StringName] = [&"turn", &"jump", &"interact", &"success", &"fail"]
const SOCKETS: Array[StringName] = [&"head", &"back", &"hand_r", &"face"]
const SLOT_DEFAULT_ATTACH: Dictionary = {&"hat": &"head", &"outfit": &"body", &"accessory": &"back"}
const COSMETIC_SLOTS: Array[StringName] = [&"hat", &"outfit", &"accessory"]
const MIN_SPEED: float = 0.05
const MAX_SPEED: float = 16.0
const EXPRESSIONS: Array[StringName] = [&"smile", &"big", &"surprised", &"puzzled"]
## 발밑 원형 그림자(SH-4) 그룹 — QualityPresets.BLOB_SHADOW_GROUP과 같은 값(low에서만 보이고 medium·high는 실제 그림자 — P2-C N-C06, P2-D 연결)
const BLOB_SHADOW_GROUP: StringName = &"boko_blob_shadow"

## 메시 생성기·캐시(RigFactory가 공유 인스턴스를 넣는다 — 없으면 처음 쓸 때 만든다)
var library: ProceduralAssetLibrary = null
## Core 자산 키 → source 문자열("procedural:<생성기>" | "res://…" | ""). RigFactory가 넣는다(asset_keys — DATA_MODEL §1.6)
var source_resolver: Callable = Callable()
## 경고 기록(ADR-0028 — BokoLog, 범주 &"scene"). 없으면 last_warning에만 남긴다(push_warning 안 씀 — 테스트 프로필 규칙 DT-12)
var logger: BokoLog = null
var last_warning: String = ""

# ---- 부품(하위 클래스가 _build_model에서 채운다 — 없으면 null)
var _model: Node3D = null        # 수직 오프셋(점프 호·가라앉기) — 그림자는 이 밖
var _body: Node3D = null         # 몸 피벗(바닥) — 찌그러짐·기울임·회전
var _arm_l: Node3D = null
var _arm_r: Node3D = null
var _leg_l: Node3D = null
var _leg_r: Node3D = null
var _eye_l: Node3D = null
var _eye_r: Node3D = null
var _flag: Node3D = null         # 깃발 천(펄럭임 축)
var _flag_pole: Node3D = null    # 깃발 대 피벗(달릴 때 더 눕는다)
var _lid: Node3D = null          # 주머니 덮개(경첩)
var _mouth: MeshInstance3D = null
var _shadow: Node3D = null
var _outfit_anchor: Node3D = null
var _fx: Dictionary = {}         # StringName → Node3D(평소 숨김)
var _sockets: Dictionary = {}    # StringName → Node3D
var _mouth_meshes: Dictionary = {}   # StringName → Mesh
var _body_material: StandardMaterial3D = null
var _limb_material: StandardMaterial3D = null

# ---- 상태
var _built: bool = false
var _loop_state: StringName = &"idle"
var _locomotion: float = 0.0
var _speed: float = 1.0
var _oneshot: Tween = null
var _oneshot_state: StringName = &""
var _oneshot_silent: bool = false
var _gait: Tween = null
var _breath: Tween = null
var _blink: Tween = null
var _fx_tween: Tween = null
var _gait_phase: float = 0.0
var _breath_phase: float = 0.0
var _breath_cycles: int = 0
var _pending_state: StringName = &""
var _pending_params: Dictionary = {}
var _loadout: Dictionary = {}
var _cosmetic_nodes: Dictionary = {}   # slot → Node3D
var _rest_p: Dictionary = {}
var _rest_r: Dictionary = {}
var _rest_s: Dictionary = {}


## 하위 클래스: 부품 노드를 만들고 위 필드·_sockets·재질을 채운다(트리 밖에서도 불린다 — 트윈 금지)
@abstract func _build_model() -> void
## 기본 몸 색(꾸미기 body_color가 없을 때)
@abstract func _default_body_color() -> Color
## 기본 모자(hat 칸이 비었을 때) — 없으면 null
@abstract func _default_hat_mesh() -> Mesh


## RigFactory가 부른다: 생성기 공유·자산 키 해석기 주입 후 모델을 만든다
func configure(p_library: ProceduralAssetLibrary, p_source_resolver: Callable = Callable(), p_logger: BokoLog = null) -> void:
	library = p_library
	source_resolver = p_source_resolver
	logger = p_logger
	_ensure_built()


func _ready() -> void:
	_ensure_built()
	_start_loops()
	if _pending_state != &"":
		var s: StringName = _pending_state
		var prm: Dictionary = _pending_params
		_pending_state = &""
		_pending_params = {}
		play_state(s, prm)


# ================================================================ CharacterRig 계약

func play_state(state: StringName, params: Dictionary = {}) -> void:
	_ensure_built()
	if not STATES.has(state):
		_warn("CharacterRig.play_state: unknown state '%s' (ignored)" % state, &"rig_unknown_state")
		return
	if not is_inside_tree():
		if LOOP_STATES.has(state):
			_set_loop_state(state)
		_pending_state = state
		_pending_params = params.duplicate()
		return
	if LOOP_STATES.has(state):
		_interrupt_oneshot()
		_set_loop_state(state)
		_restart_gait()
		if state == &"walk" and bool(params.get("bump", false)):
			_start_oneshot(&"walk", params, true)
		return
	_start_oneshot(state, params, false)


func get_state_duration(state: StringName) -> float:
	return float(DURATIONS.get(state, 0.0))


func set_locomotion(speed_ratio: float) -> void:
	_locomotion = clampf(speed_ratio, 0.0, 2.0)
	if _locomotion < 0.05:
		_loop_state = &"idle"
	elif _locomotion <= 1.0:
		_loop_state = &"walk"
	else:
		_loop_state = &"run"
	_update_speed_scales()


func set_playback_speed(multiplier: float) -> void:
	_speed = clampf(absf(multiplier), MIN_SPEED, MAX_SPEED)
	_update_speed_scales()


func apply_cosmetics(loadout: Dictionary) -> void:
	_ensure_built()
	_loadout = loadout.duplicate(true)
	for slot: StringName in _cosmetic_nodes.keys():
		var old: Node = _cosmetic_nodes[slot]
		if is_instance_valid(old):
			old.get_parent().remove_child(old)
			old.free()
	_cosmetic_nodes.clear()
	var body_color: Color = _default_body_color()
	var v_color: Dictionary = _visual_of(_loadout, &"body_color")
	if not v_color.is_empty():
		body_color = LowPolyPalette.to_color(v_color.get("color", null), body_color)
	_apply_body_color(body_color)
	for slot: StringName in COSMETIC_SLOTS:
		var v: Dictionary = _visual_of(_loadout, slot)
		var mesh: Mesh = null
		var attach: StringName = SLOT_DEFAULT_ATTACH[slot]
		if not v.is_empty():
			var resolved: Dictionary = _resolve_visual(v)
			mesh = resolved.get("mesh", null)
			if mesh == null:
				_warn("CharacterRig.apply_cosmetics: slot '%s' visual could not be built (key '%s')" % [slot, v.get("key", "")],
						&"cosmetic_unbuildable")
			else:
				attach = _attach_for(v, StringName(resolved.get("generator", &"")), slot)
		if mesh == null and slot == &"hat":
			mesh = _default_hat_mesh()
			attach = &"head"
		if mesh == null:
			continue
		var parent: Node3D = _attach_point(attach)
		if parent == null:
			continue
		var mi := MeshInstance3D.new()
		mi.name = "Cosmetic_%s" % slot
		mi.mesh = mesh
		if not v.is_empty() and v.get("color", null) != null:
			_tint_opaque_surfaces(mi, LowPolyPalette.make_vertex_material(LowPolyPalette.to_color(v.get("color", null), Color.WHITE)))
		parent.add_child(mi)
		_cosmetic_nodes[slot] = mi


func get_socket(socket: StringName) -> Node3D:
	_ensure_built()
	return _sockets.get(socket, null)


## (P5-I0 — Queen D-098 CR-WB1) 꾸미기 색 = **불투명 표면만** 물들인다(표면별 덮어쓰기). 반투명 표면(우주 헬멧 유리 구 — ProceduralAssetLibrary
## _add_glass_surface, 재질 투명도 켜짐)은 제 재질 그대로 — 예전 material_override는 모든 표면을 덮어 유리가 불투명해졌다
static func _tint_opaque_surfaces(mi: MeshInstance3D, tint: Material) -> void:
	if mi.mesh == null:
		return
	for s: int in range(mi.mesh.get_surface_count()):
		var own: Material = mi.mesh.surface_get_material(s)
		if own is BaseMaterial3D and (own as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			continue
		mi.set_surface_override_material(s, tint)


# ================================================================ 보조 공개(계약 밖 — 소비 코드는 쓰지 않는다. 테스트·디버그 미리보기용)

## 지금 보이는 상태(한 번 재생 중이면 그 상태, 아니면 반복 상태)
func get_current_state() -> StringName:
	if _oneshot != null and not _oneshot_silent:
		return _oneshot_state
	return _loop_state


func get_locomotion() -> float:
	return _locomotion


func get_playback_speed() -> float:
	return _speed


func is_playing_one_shot() -> bool:
	return _oneshot != null and not _oneshot_silent


## 꾸미기로 붙은 노드(slot → MeshInstance3D)
func get_cosmetic_node(slot: StringName) -> Node3D:
	return _cosmetic_nodes.get(slot, null)


func get_body_color() -> Color:
	_ensure_built()
	return _body_material.albedo_color if _body_material != null else Color.WHITE


## 표정 바꾸기(입 메시) — 상태 연출이 쓰고, 미리보기에서도 쓴다
func set_expression(expression: StringName) -> void:
	_ensure_built()
	if _mouth == null:
		return
	var m: Mesh = _mouth_meshes.get(expression, _mouth_meshes.get(&"smile", null))
	if m != null:
		_mouth.mesh = m


## 자세를 즉시 계산해 적용(위상 지정) — 스크린샷용
func pose_at(gait_phase: float, breath_phase: float) -> void:
	_gait_phase = fposmod(gait_phase, 1.0)
	_breath_phase = fposmod(breath_phase, 1.0)
	_apply_loop_pose()


func _warn(message: String, code: StringName) -> void:
	last_warning = message
	if logger != null:
		logger.warn(&"scene", message, {"code": String(code)})


# ================================================================ 만들기·쉬는 자세

func _ensure_built() -> void:
	if _built:
		return
	_built = true
	if library == null:
		library = ProceduralAssetLibrary.new()
	_build_model()
	if _shadow != null:
		_shadow.add_to_group(BLOB_SHADOW_GROUP)
	_capture_rest()
	apply_cosmetics(_loadout)


func _animated_nodes() -> Array[Node3D]:
	var out: Array[Node3D] = []
	for n: Node3D in [_model, _body, _arm_l, _arm_r, _leg_l, _leg_r, _eye_l, _eye_r, _flag, _flag_pole, _lid, _shadow]:
		if n != null:
			out.append(n)
	for s: StringName in _sockets.keys():
		var sn: Node3D = _sockets[s]
		if sn != null and not out.has(sn):
			out.append(sn)
	for f: StringName in _fx.keys():
		var fn: Node3D = _fx[f]
		if fn != null:
			out.append(fn)
	return out


func _capture_rest() -> void:
	for n: Node3D in _animated_nodes():
		_rest_p[n] = n.position
		_rest_r[n] = n.rotation
		_rest_s[n] = n.scale


func _reset_pose() -> void:
	for n: Node3D in _animated_nodes():
		n.position = _rest_p.get(n, n.position)
		n.rotation = _rest_r.get(n, n.rotation)
		n.scale = _rest_s.get(n, n.scale)
	var fx_running: bool = _fx_tween != null and _fx_tween.is_valid() and _fx_tween.is_running()
	for f: StringName in _fx.keys():
		if f == &"stars" and fx_running:
			continue   # 부딪힘 별은 0.6 s 따로 돈다(walk 한 주기보다 길다)
		var fn: Node3D = _fx[f]
		fn.visible = false


func _rp(n: Node3D) -> Vector3:
	return _rest_p.get(n, Vector3.ZERO)


func _rr(n: Node3D) -> Vector3:
	return _rest_r.get(n, Vector3.ZERO)


func _rs(n: Node3D) -> Vector3:
	return _rest_s.get(n, Vector3.ONE)


## 부품 노드 + 메시 붙이기 도우미(하위 클래스가 쓴다)
func _node(parent: Node3D, node_name: String, at: Vector3 = Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.name = node_name
	n.position = at
	parent.add_child(n)
	return n


func _mesh(parent: Node3D, node_name: String, b: LowPolyMeshBuilder, material: Material, at: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = b.commit()
	mi.material_override = material
	mi.position = at
	parent.add_child(mi)
	return mi


func _fx_node(parent: Node3D, fx_name: StringName, b: LowPolyMeshBuilder, at: Vector3) -> void:
	var mi: MeshInstance3D = _mesh(parent, "Fx_%s" % fx_name, b, library.material(), at)
	mi.visible = false
	_fx[fx_name] = mi


func _apply_body_color(c: Color) -> void:
	if _body_material != null:
		_body_material.albedo_color = c
	if _limb_material != null:
		_limb_material.albedo_color = LowPolyPalette.BOKO_LIMB if c.is_equal_approx(LowPolyPalette.BOKO_BODY) else c.darkened(0.09)


# ================================================================ 꾸미기 해석

static func _visual_of(loadout: Dictionary, slot: StringName) -> Dictionary:
	var v: Variant = loadout.get(slot, loadout.get(String(slot), null))
	if typeof(v) != TYPE_DICTIONARY:
		return {}
	var d: Dictionary = v
	var inner: Variant = d.get("visual", null)
	if typeof(inner) == TYPE_DICTIONARY:
		return inner
	return d


## visual → {"mesh": Mesh|null, "generator": StringName}. kind = procedural만(scene은 ResourceManager 연결 — P2-D)
func _resolve_visual(v: Dictionary) -> Dictionary:
	var kind: String = String(v.get("kind", "procedural"))
	var key: String = String(v.get("key", ""))
	if kind != "procedural" or key.is_empty():
		return {}
	var source: String = ""
	if source_resolver.is_valid():
		source = String(source_resolver.call(key))
	var gen: StringName = ProceduralAssetLibrary.generator_of(source)
	if gen == &"" or not library.has_mesh(gen):
		return {}
	return {"mesh": library.build_mesh(gen), "generator": gen}


func _attach_for(v: Dictionary, generator: StringName, slot: StringName) -> StringName:
	var s: Variant = v.get("socket", null)
	if s != null and SOCKETS.has(StringName(String(s))):
		return StringName(String(s))
	var by_gen: StringName = ProceduralAssetLibrary.default_attach(generator)
	if by_gen != &"":
		return by_gen
	return SLOT_DEFAULT_ATTACH[slot]


func _attach_point(where: StringName) -> Node3D:
	if where == &"body":
		return _outfit_anchor if _outfit_anchor != null else _body
	return _sockets.get(where, null)


# ================================================================ 반복 상태(위상 트윈)

func _set_loop_state(state: StringName) -> void:
	match state:
		&"walk":
			set_locomotion(1.0)
		&"run":
			set_locomotion(2.0)
		_:
			set_locomotion(0.0)


func _start_loops() -> void:
	if _breath == null or not _breath.is_valid():
		_breath = create_tween().set_loops()
		_breath.tween_method(_on_breath, 0.0, 1.0, get_state_duration(&"idle"))
	_restart_gait()
	_update_speed_scales()


func _restart_gait() -> void:
	if not is_inside_tree():
		return
	if _gait != null and _gait.is_valid():
		_gait.kill()
	_gait_phase = 0.0
	_gait = create_tween().set_loops()
	_gait.tween_method(_on_gait, 0.0, 1.0, 1.0)
	_update_speed_scales()


func _gait_period() -> float:
	var walk: float = get_state_duration(&"walk")
	if _locomotion <= 1.0:
		return walk / lerpf(0.55, 1.0, clampf(_locomotion, 0.0, 1.0))
	return lerpf(walk, get_state_duration(&"run"), clampf(_locomotion - 1.0, 0.0, 1.0))


func _update_speed_scales() -> void:
	if _gait != null and _gait.is_valid():
		_gait.set_speed_scale(_speed / maxf(_gait_period(), 0.01))
	if _breath != null and _breath.is_valid():
		_breath.set_speed_scale(_speed)
	if _oneshot != null and _oneshot.is_valid():
		_oneshot.set_speed_scale(_speed)
	if _fx_tween != null and _fx_tween.is_valid():
		_fx_tween.set_speed_scale(_speed)


func _on_gait(p: float) -> void:
	_gait_phase = p
	_apply_loop_pose()


func _on_breath(p: float) -> void:
	if p < _breath_phase:
		_breath_cycles += 1
		if _breath_cycles % 2 == 0:
			_do_blink()
	_breath_phase = p
	_apply_loop_pose()


func _apply_loop_pose() -> void:
	if _oneshot != null or _body == null:
		return
	var r: float = _locomotion
	var w_move: float = clampf(r, 0.0, 1.0)
	var w_run: float = clampf(r - 1.0, 0.0, 1.0)
	var w_walk: float = w_move * (1.0 - w_run)
	var w_idle: float = 1.0 - w_move
	var g: float = TAU * _gait_phase
	var breath: float = 0.5 - 0.5 * cos(TAU * _breath_phase)
	var bob: float = absf(sin(g)) * (0.05 * w_walk + 0.07 * w_run)
	_body.position = _rp(_body) + Vector3(0.0, bob, 0.0)
	_body.rotation = _rr(_body) + Vector3(deg_to_rad(-3.0 * w_walk - 12.0 * w_run), 0.0,
			deg_to_rad(6.0 * w_walk + 3.0 * w_run) * sin(g))
	_body.scale = _rs(_body) * Vector3(1.0 - 0.01 * breath * w_idle, 1.0 + 0.03 * breath * w_idle, 1.0 - 0.01 * breath * w_idle)
	var leg_swing: float = deg_to_rad(25.0 * w_walk + 40.0 * w_run) * sin(g)
	if _leg_l != null:
		_leg_l.rotation = _rr(_leg_l) + Vector3(leg_swing, 0.0, 0.0)
	if _leg_r != null:
		_leg_r.rotation = _rr(_leg_r) + Vector3(-leg_swing, 0.0, 0.0)
	var arm_back: float = deg_to_rad(-40.0 * w_run)
	var arm_idle: float = deg_to_rad(3.0) * breath * w_idle
	if _arm_l != null:
		_arm_l.rotation = _rr(_arm_l) + Vector3(-leg_swing * 0.9 + arm_back, 0.0, -arm_idle)
	if _arm_r != null:
		_arm_r.rotation = _rr(_arm_r) + Vector3(leg_swing * 0.9 + arm_back, 0.0, arm_idle)
	if _flag != null:
		var wave: float = deg_to_rad(8.0) * sin(TAU * _breath_phase) * w_idle + deg_to_rad(22.0) * sin(2.0 * g) * w_move
		_flag.rotation = _rr(_flag) + Vector3(0.0, wave, 0.0)
	if _flag_pole != null:
		_flag_pole.rotation = _rr(_flag_pole) + Vector3(deg_to_rad(30.0) * w_run, 0.0, 0.0)


func _do_blink() -> void:
	if _eye_l == null or _eye_r == null or not is_inside_tree() or _oneshot != null:
		return
	if _blink != null and _blink.is_valid():
		_blink.kill()
	_blink = create_tween().set_parallel(true)
	_blink.set_speed_scale(_speed)
	for e: Node3D in [_eye_l, _eye_r]:
		var s: Vector3 = _rs(e)
		_blink.tween_property(e, "scale", Vector3(s.x, s.y * 0.12, s.z), 0.06)
		_blink.tween_property(e, "scale", s, 0.08).set_delay(0.06)


# ================================================================ 한 번 재생(평행 트윈 + 키프레임)

func _interrupt_oneshot() -> void:
	if _oneshot == null:
		return
	var s: StringName = _oneshot_state
	var silent: bool = _oneshot_silent
	if _oneshot.is_valid():
		_oneshot.kill()
	_oneshot = null
	_oneshot_state = &""
	_oneshot_silent = false
	_reset_pose()
	set_expression(&"smile")
	if not silent:
		call_deferred(&"_emit_finished_deferred", s)


## 끊긴 한 번 재생의 끝 알림 — 다음 프레임(리그가 그 사이 해제되면 엔진이 이 호출을 버린다)
func _emit_finished_deferred(state: StringName) -> void:
	state_finished.emit(state)


func _start_oneshot(state: StringName, params: Dictionary, silent: bool) -> void:
	_interrupt_oneshot()
	if _blink != null and _blink.is_valid():
		_blink.kill()
	_reset_pose()
	set_expression(&"smile")
	var t: Tween = create_tween().set_parallel(true)
	t.set_speed_scale(_speed)
	_oneshot = t
	_oneshot_state = state
	_oneshot_silent = silent
	var d: float = get_state_duration(state)
	match state:
		&"turn":
			_seq_turn(t, d, params)
		&"jump":
			_seq_jump(t, d, params)
		&"interact":
			_seq_interact(t, d, params)
		&"success":
			_seq_success(t, d)
		&"fail":
			_seq_fail(t, d, params)
		&"walk":
			_seq_bump(t, d)
	t.tween_interval(d)
	t.finished.connect(_on_oneshot_finished.bind(t, state))


func _on_oneshot_finished(t: Tween, state: StringName) -> void:
	if t != _oneshot:
		return
	var silent: bool = _oneshot_silent
	_oneshot = null
	_oneshot_state = &""
	_oneshot_silent = false
	_reset_pose()
	set_expression(&"smile")
	_apply_loop_pose()
	if not silent:
		state_finished.emit(state)


## 키프레임: at초 뒤에 dur초 동안 node.prop → value(평행 트윈 안)
func _k(t: Tween, node: Node3D, prop: String, value: Variant, at: float, dur: float,
		trans: Tween.TransitionType = Tween.TRANS_SINE, easing: Tween.EaseType = Tween.EASE_IN_OUT) -> void:
	if node == null:
		return
	t.tween_property(node, prop, value, maxf(dur, 0.001)).set_delay(maxf(at, 0.0)).set_trans(trans).set_ease(easing)


func _at(t: Tween, at: float, cb: Callable) -> void:
	t.tween_callback(cb).set_delay(maxf(at, 0.0))


func _fx_show(t: Tween, fx_name: StringName, from_t: float, until_t: float, grow: float) -> void:
	var n: Node3D = _fx.get(fx_name, null)
	if n == null:
		return
	_at(t, from_t, _fx_set.bind(fx_name, true))
	n.scale = _rs(n) * 0.01
	_k(t, n, "scale", _rs(n), from_t, grow, Tween.TRANS_BACK, Tween.EASE_OUT)
	_at(t, until_t, _fx_set.bind(fx_name, false))


func _fx_set(fx_name: StringName, on: bool) -> void:
	var n: Node3D = _fx.get(fx_name, null)
	if n != null:
		n.visible = on


func _scale_k(t: Tween, node: Node3D, mul: Vector3, at: float, dur: float, easing: Tween.EaseType = Tween.EASE_IN_OUT) -> void:
	if node == null:
		return
	_k(t, node, "scale", _rs(node) * mul, at, dur, Tween.TRANS_SINE, easing)


func _arms_z(t: Tween, deg_out: float, at: float, dur: float) -> void:
	if _arm_l != null:
		_k(t, _arm_l, "rotation:z", _rr(_arm_l).z - deg_to_rad(deg_out), at, dur)
	if _arm_r != null:
		_k(t, _arm_r, "rotation:z", _rr(_arm_r).z + deg_to_rad(deg_out), at, dur)


func _arms_x(t: Tween, deg_fwd: float, at: float, dur: float) -> void:
	if _arm_l != null:
		_k(t, _arm_l, "rotation:x", _rr(_arm_l).x + deg_to_rad(deg_fwd), at, dur)
	if _arm_r != null:
		_k(t, _arm_r, "rotation:x", _rr(_arm_r).x + deg_to_rad(deg_fwd), at, dur)


## turn 0.30 s: 살짝 뛰며(0.12 m) 회전 방향으로 기울고 착지 찌그러짐(y 0.92). 실제 방향 전환은 리그 밖이 한다
func _seq_turn(t: Tween, d: float, params: Dictionary) -> void:
	var right: bool = StringName(String(params.get("direction", "right"))) != &"left"
	var s: float = -1.0 if right else 1.0   # 위에서 볼 때 시계 방향(오른쪽) = −Y 회전
	_scale_k(t, _body, Vector3(1.05, 0.94, 1.05), 0.0, 0.2 * d)
	_scale_k(t, _body, Vector3(0.97, 1.05, 0.97), 0.2 * d, 0.3 * d)
	_scale_k(t, _body, Vector3(1.06, 0.92, 1.06), 0.75 * d, 0.1 * d)
	_scale_k(t, _body, Vector3.ONE, 0.85 * d, 0.15 * d)
	_k(t, _model, "position:y", _rp(_model).y + 0.12, 0.2 * d, 0.3 * d, Tween.TRANS_QUAD, Tween.EASE_OUT)
	_k(t, _model, "position:y", _rp(_model).y, 0.5 * d, 0.25 * d, Tween.TRANS_QUAD, Tween.EASE_IN)
	_k(t, _body, "rotation:z", _rr(_body).z + deg_to_rad(8.0) * s, 0.15 * d, 0.3 * d)
	_k(t, _body, "rotation:z", _rr(_body).z, 0.55 * d, 0.3 * d)
	_k(t, _body, "rotation:y", _rr(_body).y + deg_to_rad(12.0) * s, 0.1 * d, 0.35 * d)
	_k(t, _body, "rotation:y", _rr(_body).y, 0.5 * d, 0.35 * d)
	_arms_z(t, 25.0, 0.2 * d, 0.25 * d)
	_arms_z(t, 0.0, 0.6 * d, 0.25 * d)


## jump 0.50 s: 준비 찌그러짐 → 늘어나며 → 두 팔 들고 "야호" → 착지 찌그러짐.
## params에 height_delta(칸 높이 단 수)가 있으면(퍼즐) 몸에 포물선(정점 0.4 m + 0.25 m × 오르는 단)을 더한다.
## 없으면(탐험 — 물리가 몸을 띄운다) 제자리 동작만.
func _seq_jump(t: Tween, d: float, params: Dictionary) -> void:
	_scale_k(t, _body, Vector3(1.1, 0.85, 1.1), 0.0, 0.16 * d, Tween.EASE_OUT)
	_scale_k(t, _body, Vector3(0.93, 1.1, 0.93), 0.16 * d, 0.14 * d)
	_scale_k(t, _body, Vector3.ONE, 0.3 * d, 0.2 * d)
	_scale_k(t, _body, Vector3(1.12, 0.86, 1.12), 0.86 * d, 0.06 * d)
	_scale_k(t, _body, Vector3.ONE, 0.92 * d, 0.08 * d)
	if params.has("height_delta"):
		var apex: float = 0.4 + 0.25 * maxf(float(params.get("height_delta", 0)), 0.0)
		_k(t, _model, "position:y", _rp(_model).y + apex, 0.16 * d, 0.38 * d, Tween.TRANS_QUAD, Tween.EASE_OUT)
		_k(t, _model, "position:y", _rp(_model).y, 0.54 * d, 0.32 * d, Tween.TRANS_QUAD, Tween.EASE_IN)
		_scale_k(t, _shadow, Vector3(0.65, 1.0, 0.65), 0.16 * d, 0.38 * d)
		_scale_k(t, _shadow, Vector3.ONE, 0.54 * d, 0.32 * d)
	_arms_x(t, -20.0, 0.0, 0.16 * d)
	_arms_x(t, 0.0, 0.2 * d, 0.2 * d)
	_arms_z(t, 125.0, 0.2 * d, 0.2 * d)
	_arms_z(t, 0.0, 0.8 * d, 0.2 * d)
	if _leg_l != null:
		_k(t, _leg_l, "rotation:x", _rr(_leg_l).x + deg_to_rad(18.0), 0.2 * d, 0.2 * d)
		_k(t, _leg_l, "rotation:x", _rr(_leg_l).x, 0.7 * d, 0.2 * d)
	if _leg_r != null:
		_k(t, _leg_r, "rotation:x", _rr(_leg_r).x - deg_to_rad(12.0), 0.2 * d, 0.2 * d)
		_k(t, _leg_r, "rotation:x", _rr(_leg_r).x, 0.7 * d, 0.2 * d)
	_at(t, 0.16 * d, set_expression.bind(&"big"))
	_at(t, 0.92 * d, set_expression.bind(&"smile"))


## interact 0.50 s: 앞으로 기울이며 팔을 뻗고 주머니 덮개가 열리며 반짝. kind = &"nothing"이면 두 팔 벌리고 갸웃 + "?" 구름
func _seq_interact(t: Tween, d: float, params: Dictionary) -> void:
	if StringName(String(params.get("kind", ""))) == &"nothing":
		_arms_z(t, 70.0, 0.0, 0.25 * d)
		_arms_z(t, 0.0, 0.7 * d, 0.3 * d)
		_k(t, _body, "rotation:z", _rr(_body).z + deg_to_rad(12.0), 0.15 * d, 0.2 * d)
		_k(t, _body, "rotation:z", _rr(_body).z, 0.65 * d, 0.3 * d)
		_at(t, 0.0, set_expression.bind(&"puzzled"))
		_fx_show(t, &"question", 0.1 * d, 0.95 * d, 0.2 * d)
		return
	_k(t, _body, "rotation:x", _rr(_body).x - deg_to_rad(15.0), 0.0, 0.3 * d)
	_k(t, _body, "rotation:x", _rr(_body).x, 0.65 * d, 0.35 * d)
	_arms_x(t, 75.0, 0.0, 0.3 * d)
	_arms_x(t, 0.0, 0.65 * d, 0.35 * d)
	if _lid != null:
		_k(t, _lid, "rotation:x", _rr(_lid).x + deg_to_rad(70.0), 0.1 * d, 0.2 * d, Tween.TRANS_BACK, Tween.EASE_OUT)
		_k(t, _lid, "rotation:x", _rr(_lid).x, 0.7 * d, 0.25 * d)
	_fx_show(t, &"sparkle", 0.2 * d, 0.85 * d, 0.15 * d)
	_at(t, 0.2 * d, set_expression.bind(&"big"))


## success 1.2 s: 두 번 콩콩 만세 → 360° 빙글 → 모자가 톡 튀었다 착지 → 손 흔들기
func _seq_success(t: Tween, d: float) -> void:
	_at(t, 0.0, set_expression.bind(&"big"))
	for hop: float in [0.0, 0.22]:
		_k(t, _model, "position:y", _rp(_model).y + 0.22, hop * d, 0.11 * d, Tween.TRANS_QUAD, Tween.EASE_OUT)
		_k(t, _model, "position:y", _rp(_model).y, (hop + 0.11) * d, 0.11 * d, Tween.TRANS_QUAD, Tween.EASE_IN)
		_scale_k(t, _body, Vector3(1.1, 0.88, 1.1), (hop + 0.2) * d, 0.02 * d)
	_scale_k(t, _body, Vector3.ONE, 0.44 * d, 0.06 * d)
	_arms_z(t, 125.0, 0.0, 0.1 * d)
	_arms_z(t, 80.0, 0.45 * d, 0.06 * d)
	_k(t, _body, "rotation:y", _rr(_body).y + TAU, 0.45 * d, 0.3 * d)
	var head: Node3D = _sockets.get(&"head", null)
	if head != null:
		_k(t, head, "position:y", _rp(head).y + 0.16, 0.76 * d, 0.07 * d, Tween.TRANS_QUAD, Tween.EASE_OUT)
		_k(t, head, "position:y", _rp(head).y, 0.83 * d, 0.08 * d, Tween.TRANS_BOUNCE, Tween.EASE_OUT)
	if _arm_l != null:
		_k(t, _arm_l, "rotation:z", _rr(_arm_l).z, 0.76 * d, 0.08 * d)
	if _arm_r != null:
		_k(t, _arm_r, "rotation:z", _rr(_arm_r).z + deg_to_rad(130.0), 0.76 * d, 0.06 * d)
		var wave: Array[float] = [25.0, -25.0, 25.0, 0.0]
		for i: int in range(4):
			_k(t, _arm_r, "rotation:x", _rr(_arm_r).x + deg_to_rad(wave[i]), (0.84 + 0.04 * float(i)) * d, 0.04 * d)
		_k(t, _arm_r, "rotation:z", _rr(_arm_r).z, 0.93 * d, 0.07 * d)
	_fx_show(t, &"sparkle", 0.76 * d, 0.98 * d, 0.1 * d)


## fail 1.2 s(GAME_DESIGN §3.4 — 울거나 아파하지 않는다). params.kind: fall·void(구름 퐁) · water · fuel · limit(어지러움) · 그 밖(두리번 + 머리 긁기)
func _seq_fail(t: Tween, d: float, params: Dictionary) -> void:
	var kind: StringName = StringName(String(params.get("kind", "")))
	match kind:
		&"fall", &"void", &"vanish":
			_at(t, 0.0, set_expression.bind(&"surprised"))
			for i: int in range(4):
				var a: float = 100.0 if i % 2 == 0 else 160.0
				_arms_z(t, a, 0.1 * float(i) * d, 0.1 * d)
				var w: float = [14.0, -14.0, 10.0, 0.0][i]
				_k(t, _body, "rotation:z", _rr(_body).z + deg_to_rad(w), 0.1 * float(i) * d, 0.1 * d)
			_arms_z(t, 0.0, 0.45 * d, 0.15 * d)
			_k(t, _model, "position:y", _rp(_model).y - 0.35, 0.4 * d, 0.22 * d, Tween.TRANS_QUAD, Tween.EASE_IN)
			_scale_k(t, _body, Vector3(0.75, 0.75, 0.75), 0.4 * d, 0.22 * d)
			_fx_show(t, &"puff", 0.55 * d, 0.95 * d, 0.1 * d)
			_k(t, _model, "position:y", _rp(_model).y + 0.12, 0.62 * d, 0.14 * d, Tween.TRANS_QUAD, Tween.EASE_OUT)
			_k(t, _model, "position:y", _rp(_model).y, 0.76 * d, 0.16 * d, Tween.TRANS_QUAD, Tween.EASE_IN)
			_scale_k(t, _body, Vector3.ONE, 0.62 * d, 0.18 * d)
			_at(t, 0.7 * d, set_expression.bind(&"big"))
		&"water":
			_at(t, 0.0, set_expression.bind(&"surprised"))
			_k(t, _model, "position:y", _rp(_model).y - 0.22, 0.0, 0.2 * d, Tween.TRANS_QUAD, Tween.EASE_IN)
			_k(t, _model, "position:y", _rp(_model).y, 0.25 * d, 0.25 * d, Tween.TRANS_QUAD, Tween.EASE_OUT)
			_scale_k(t, _body, Vector3(1.05, 0.9, 1.05), 0.0, 0.2 * d)
			_scale_k(t, _body, Vector3.ONE, 0.25 * d, 0.2 * d)
			_fx_show(t, &"droplets", 0.2 * d, 0.9 * d, 0.1 * d)
			var shake: Array[float] = [10.0, -10.0, 10.0, -10.0]
			for i: int in range(4):
				_k(t, _body, "rotation:z", _rr(_body).z + deg_to_rad(shake[i]), (0.5 + 0.08 * float(i)) * d, 0.08 * d)
			_k(t, _body, "rotation:z", _rr(_body).z, 0.82 * d, 0.1 * d)
			_at(t, 0.85 * d, set_expression.bind(&"big"))
		&"fuel":
			_at(t, 0.0, set_expression.bind(&"surprised"))
			_fx_show(t, &"smoke", 0.0, 0.7 * d, 0.15 * d)
			_k(t, _model, "position:y", _rp(_model).y + 0.12, 0.15 * d, 0.35 * d, Tween.TRANS_SINE, Tween.EASE_OUT)
			_k(t, _model, "position:y", _rp(_model).y, 0.6 * d, 0.35 * d, Tween.TRANS_SINE, Tween.EASE_IN)
			_arms_z(t, 20.0, 0.1 * d, 0.3 * d)
			_arms_z(t, 0.0, 0.7 * d, 0.25 * d)
			_at(t, 0.5 * d, set_expression.bind(&"puzzled"))
		&"limit", &"step_limit", &"loop":
			_k(t, _body, "rotation:y", _rr(_body).y + TAU * 2.0, 0.0, 0.5 * d, Tween.TRANS_QUAD, Tween.EASE_IN_OUT)
			_scale_k(t, _body, Vector3(1.08, 0.82, 1.08), 0.5 * d, 0.1 * d)
			_k(t, _model, "position:y", _rp(_model).y - 0.05, 0.5 * d, 0.1 * d)
			var wob: Array[float] = [10.0, -10.0, 6.0]
			for i: int in range(3):
				_k(t, _body, "rotation:z", _rr(_body).z + deg_to_rad(wob[i]), (0.62 + 0.1 * float(i)) * d, 0.1 * d)
			_k(t, _body, "rotation:z", _rr(_body).z, 0.9 * d, 0.1 * d)
			_scale_k(t, _body, Vector3.ONE, 0.88 * d, 0.12 * d)
			_k(t, _model, "position:y", _rp(_model).y, 0.88 * d, 0.12 * d)
			_at(t, 0.5 * d, set_expression.bind(&"puzzled"))
		_:
			_at(t, 0.0, set_expression.bind(&"puzzled"))
			_k(t, _body, "rotation:y", _rr(_body).y + deg_to_rad(25.0), 0.0, 0.15 * d)
			_k(t, _body, "rotation:y", _rr(_body).y - deg_to_rad(25.0), 0.18 * d, 0.2 * d)
			_k(t, _body, "rotation:y", _rr(_body).y, 0.4 * d, 0.1 * d)
			if _arm_r != null:
				_k(t, _arm_r, "rotation:z", _rr(_arm_r).z + deg_to_rad(140.0), 0.5 * d, 0.1 * d)
				var scratch: Array[float] = [15.0, -15.0, 15.0, 0.0]
				for i: int in range(4):
					_k(t, _arm_r, "rotation:x", _rr(_arm_r).x + deg_to_rad(scratch[i]), (0.6 + 0.07 * float(i)) * d, 0.07 * d)
				_k(t, _arm_r, "rotation:z", _rr(_arm_r).z, 0.9 * d, 0.1 * d)
			_k(t, _body, "rotation:z", _rr(_body).z + deg_to_rad(8.0), 0.5 * d, 0.1 * d)
			_k(t, _body, "rotation:z", _rr(_body).z, 0.9 * d, 0.1 * d)
			_at(t, 0.85 * d, set_expression.bind(&"big"))


## walk + bump(경고 — 계속 실행): 제자리에서 "콩" 뒤로 젖혀지고 찌그러짐 + 머리 위 별 3개 0.6 s. state_finished를 보내지 않는다(반복 상태)
func _seq_bump(t: Tween, d: float) -> void:
	_k(t, _body, "rotation:x", _rr(_body).x + deg_to_rad(16.0), 0.0, 0.2 * d, Tween.TRANS_QUAD, Tween.EASE_OUT)
	_k(t, _body, "rotation:x", _rr(_body).x, 0.45 * d, 0.55 * d)
	_scale_k(t, _body, Vector3(1.1, 0.9, 1.1), 0.0, 0.15 * d)
	_scale_k(t, _body, Vector3.ONE, 0.3 * d, 0.4 * d)
	_at(t, 0.0, set_expression.bind(&"surprised"))
	_at(t, 0.8 * d, set_expression.bind(&"smile"))
	var stars: Node3D = _fx.get(&"stars", null)
	if stars == null:
		return
	if _fx_tween != null and _fx_tween.is_valid():
		_fx_tween.kill()
	stars.visible = true
	stars.rotation = _rr(stars)
	_fx_tween = create_tween()
	_fx_tween.set_speed_scale(_speed)
	_fx_tween.tween_property(stars, "rotation:y", _rr(stars).y + TAU, 0.6)
	_fx_tween.tween_callback(_fx_set.bind(&"stars", false))
