class_name ExploreSfx
extends Node
## 탐험 효과음(P2-D — 허브가 셸 AudioManager를 받았을 때만 WorldHubController가 만든다). PlayerController의 신호·상태만 보고
## AudioManager.play_sfx(core.sfx.*)를 부른다 — 소리 파일·버스·풀은 AudioManager 몫, 이 노드는 "언제"만 정한다.
##   · 발소리(P6 — 그 월드 `theme.tile_style`: grass → `core.sfx.foot_grass`(AudioStreamRandomizer — 5개 중 무작위·음높이 ±) · metal → foot_metal ·
##     forest → foot_moss · space → foot_panel, 모르는 값 = foot_grass — AudioManager.current_foot_key(), GAME_DESIGN §10.2 v0.4.10):
##     바닥 위에서 **걸은 거리**가 보폭을 넘을 때마다 한 번.
##     보폭 = 걷기 WALK_STRIDE m ~ 달리기 RUN_STRIDE m(속도에 따라 섞음) → 간격 = 보폭 / 속도(걷기 3.0 m/s ≈ 0.30 s, 달리기 5.5 m/s ≈ 0.25 s).
##     느리게 걸으면 간격이 길어지고(최대 MAX_INTERVAL_SEC), 멈추면 소리가 없다. 착지 직후 AFTER_LAND_QUIET_SEC 동안은 쉰다(겹침 방지).
##   · 점프 `core.sfx.jump`(PlayerController.jumped) · 착지 `core.sfx.land`(landed — 아래 속도 ≥ LAND_MIN_FALL_SPEED만, 계단 한 단은 없음)
##   · 상호작용 `core.sfx.interact`(interacted — NPC·게시판)
##   · 구름 퐁(cloud_popped — 낙하 복귀, 수정 라운드 A-05) = `core.sfx.cloud_puff`(P6 — 키가 생겨 `core.sfx.land`에서 바꿈, GAME_DESIGN §10.2)
##   · (P6) 바람방울 줍기 = play_wind_bell() → `core.sfx.wind_bell`(줍기를 정하는 허브 쪽이 부른다 — 화면 짝 = 방울이 사라지고 HUD 수가 오름)
## 수치는 이 파일 상수 표 한 곳(정본 없음 — GAME_DESIGN §10 효과음 목록에 간격 규칙이 없다, 메모 N-D06). 일시정지 중에는 허브와 함께 멈춘다
## (부모 PAUSABLE). 낙하 복귀 중에는 소리 없음.

const FOOT: StringName = &"core.sfx.foot_grass"
const JUMP: StringName = &"core.sfx.jump"
const LAND: StringName = &"core.sfx.land"
const INTERACT: StringName = &"core.sfx.interact"
const CLOUD_POP: StringName = &"core.sfx.cloud_puff"
const WIND_BELL: StringName = &"core.sfx.wind_bell"
const WALK_STRIDE: float = 0.9          # m — 걷기 속도(3.0 m/s)에서 약 0.30 s 간격
const RUN_STRIDE: float = 1.4           # m — 달리기 속도(5.5 m/s)에서 약 0.25 s 간격
const MIN_STEP_SPEED: float = 0.4       # m/s 아래는 발소리 없음(제자리 회전·멈추기 직전)
const MAX_INTERVAL_SEC: float = 0.6     # 느린 걸음도 이보다 드물게 내지 않는다(보폭을 줄인다)
const LAND_MIN_FALL_SPEED: float = 2.0  # m/s — 이보다 살짝 닿은 착지는 소리 없음
const AFTER_LAND_QUIET_SEC: float = 0.15

var _player: PlayerController = null
var _audio: AudioManager = null
var _distance: float = 0.0
var _quiet: float = 0.0
var _last_pos: Vector3 = Vector3.ZERO
var _has_last: bool = false
var steps: int = 0                      # 진단·시험: 낸 발소리 수


func bind(player: PlayerController, audio: AudioManager) -> void:
	_player = player
	_audio = audio
	name = "ExploreSfx"
	if not player.jumped.is_connected(_on_jumped):
		player.jumped.connect(_on_jumped)
	if not player.landed.is_connected(_on_landed):
		player.landed.connect(_on_landed)
	if not player.interacted.is_connected(_on_interacted):
		player.interacted.connect(_on_interacted)
	if not player.cloud_popped.is_connected(_on_cloud_popped):
		player.cloud_popped.connect(_on_cloud_popped)
	_distance = WALK_STRIDE * 0.5     # 걷기 시작하고 반 보폭 뒤 첫 발소리
	_has_last = false


## 지금 월드의 발소리 키(AudioManager가 없으면 FOOT — 풀 기본)
func foot_key() -> StringName:
	return _audio.current_foot_key() if _audio != null else FOOT


## 바람방울 줍기 소리(P6 — 허브의 줍기 판정이 부른다). AudioManager가 없으면 아무것도 하지 않는다
func play_wind_bell() -> void:
	if _audio != null:
		_audio.play_sfx(WIND_BELL)


## 속도(m/s)에 맞춘 보폭(m) — 시험이 같은 식을 쓴다
static func stride_for(speed: float) -> float:
	var blend: float = clampf((speed - PlayerTuning.WALK_SPEED) / (PlayerTuning.RUN_SPEED - PlayerTuning.WALK_SPEED), 0.0, 1.0)
	var stride: float = lerpf(WALK_STRIDE, RUN_STRIDE, blend)
	return minf(stride, speed * MAX_INTERVAL_SEC) if speed > 0.0 else stride


## 속도에 맞춘 발소리 간격(초) — 보고서·점검표용
static func interval_for(speed: float) -> float:
	if speed < MIN_STEP_SPEED:
		return INF
	return stride_for(speed) / speed


func _physics_process(delta: float) -> void:
	if _player == null or _audio == null or not is_instance_valid(_player):
		return
	_quiet = maxf(_quiet - delta, 0.0)
	var pos: Vector3 = _player.global_position
	if not _has_last:
		_last_pos = pos
		_has_last = true
		return
	var step: float = Vector2(pos.x - _last_pos.x, pos.z - _last_pos.z).length()
	_last_pos = pos
	var speed: float = _player.get_horizontal_speed()
	if _player.is_recovering() or not _player.is_on_floor() or speed < MIN_STEP_SPEED or step > 2.0:
		# 공중·복귀·멈춤·순간 이동(place_at)에서는 거리를 모으지 않는다 — 다시 걷기 시작하면 반 보폭 뒤 첫 소리
		if speed < MIN_STEP_SPEED:
			_distance = WALK_STRIDE * 0.5
		return
	_distance += step
	var stride: float = stride_for(speed)
	if _distance >= stride:
		_distance = fmod(_distance, stride)
		if _quiet <= 0.0:
			steps += 1
			_audio.play_sfx(foot_key())


func _on_jumped() -> void:
	if _audio != null:
		_audio.play_sfx(JUMP)


func _on_landed(fall_speed: float) -> void:
	if _audio == null or fall_speed < LAND_MIN_FALL_SPEED:
		return
	_quiet = AFTER_LAND_QUIET_SEC
	_audio.play_sfx(LAND)


func _on_interacted(_target_id: StringName) -> void:
	if _audio != null:
		_audio.play_sfx(INTERACT)


func _on_cloud_popped() -> void:
	if _audio != null:
		_quiet = AFTER_LAND_QUIET_SEC
		_audio.play_sfx(CLOUD_POP)
