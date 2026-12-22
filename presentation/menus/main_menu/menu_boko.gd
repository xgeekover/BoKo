class_name MenuBoko
extends Node3D
## (P8-G — BUG-0104 · REQ-BRAND-009) 메뉴 3D 배경(메인 메뉴 섬 · 월드맵)에 서는 보코 하나 — 앞이 +Z(카메라 쪽), 발바닥 = 원점.
## 리그 = RigFactory("core.rig.boko") + 지금 장착(LoadoutResolver — 허브 · 퍼즐 · 보코 상태와 같은 길, 저장이 없으면 기본 모습).
## 스스로 따라가는 것: 갈아입음(progress_changed cosmetic) · 움직임 줄이기(settings_changed accessibility → 두리번 · 꾸미기 움직임 멈춤) ·
##   아이 입력(누름 · 끌기 · 키 → 두리번 시계를 처음부터 — CharacterRig 계약). 숨쉬기 · 눈 깜빡임 · 두리번은 리그의 쉬는 자세 그대로.
## 자리 옮기기(월드맵 섬 사이 뛰기)는 쓰는 쪽이 이 노드를 움직인다 — 여기는 리그 상태(jump)와 발밑 그림자만 맡는다.

const RIG_KEY: StringName = &"core.rig.boko"
const RIG_NODE: StringName = &"BokoRig"
const JUMP: StringName = &"jump"

var _services: AppServices = null
var _rig: CharacterRig = null
var _shadows: Array[Node3D] = []          # 발밑 그림자(QualityPresets.BLOB_SHADOW_GROUP) — 뛰는 동안 숨긴다


static func make(services: AppServices, size: float) -> MenuBoko:
	var b := MenuBoko.new()
	b.name = "Boko"
	b.scale = Vector3.ONE * size
	b._build(services)
	return b


## 지금 리그(자산 관리자가 없으면 null)
func get_rig() -> CharacterRig:
	return _rig


## 저장된 장착을 다시 입힌다(진행을 지운 뒤처럼 cosmetic 알림 없이 장착이 바뀐 때 화면이 부른다)
func refresh_outfit() -> void:
	if _rig != null:
		LoadoutResolver.apply(_rig, _services.progression)


## 뛰어오름 — 리그 jump 동작을 seconds 길이에 맞춘다(호 · 이동은 쓰는 쪽)
func jump(seconds: float) -> void:
	if _rig == null:
		return
	show_shadow(false)                   # 그림자는 리그 발바닥에 붙어 있어 공중에 뜬다
	_rig.set_playback_speed(_rig.get_state_duration(JUMP) / maxf(seconds, 0.05))
	_rig.play_state(JUMP)


## 내려앉음 — 쉬는 자세로
func land() -> void:
	if _rig == null:
		return
	_rig.set_playback_speed(1.0)
	_rig.play_state(&"idle")
	show_shadow(true)


## 발밑 그림자 보이기 — 바닥이 움직이지 않는 곳(메인 메뉴 섬)은 끄고 바닥에 그려 둔다(반투명 재질 = 셰이더 하나 더)
func show_shadow(on: bool) -> void:
	for s: Node3D in _shadows:
		s.visible = on


func _build(services: AppServices) -> void:
	_services = services
	if services == null or services.assets == null:
		return
	_rig = RigFactory.from_assets(services.assets, null, services.logger).create(RIG_KEY, LoadoutResolver.visuals(services.progression))
	_rig.name = String(RIG_NODE)
	_rig.rotation.y = PI                  # 리그의 앞은 −Z
	add_child(_rig)
	for n: Node in _rig.find_children("*", "Node3D", true, false):
		if n.is_in_group(QualityPresets.BLOB_SHADOW_GROUP):
			_shadows.append(n as Node3D)
	_apply_motion()
	if services.events != null:
		services.events.settings_changed.connect(_on_settings_changed)
		services.events.progress_changed.connect(_on_progress_changed)


func _input(event: InputEvent) -> void:
	if _rig == null:
		return
	if (event is InputEventMouseButton or event is InputEventKey or event is InputEventJoypadButton or event is InputEventScreenTouch) \
			and event.is_pressed() and not event.is_echo():
		_rig.reset_idle_timer()


func _on_settings_changed(section: StringName) -> void:
	if section == &"accessibility":
		_apply_motion()


func _on_progress_changed(change: ProgressChange) -> void:
	if change != null and change.kind == &"cosmetic":
		refresh_outfit()


func _apply_motion() -> void:
	if _rig != null:
		_rig.set_reduce_motion(reduce_motion(_services))


## 움직임 줄이기(accessibility.reduce_motion) — 설정이 없으면 끔
static func reduce_motion(services: AppServices) -> bool:
	if services == null or services.settings == null:
		return false
	return bool(services.settings.get_settings().get_value("accessibility", "reduce_motion"))
