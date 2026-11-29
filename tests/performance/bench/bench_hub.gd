extends Node3D
## BENCH-02 **실제 장면** — 조립된 시험 허브(P2-D). 벤치 실행기 `--bench=BENCH-02 --scene=res://tests/performance/bench/bench_hub.tscn`이
## 이 씬을 인스턴스하고 bench_prepare(args) → 트리에 붙이기 → QualityPresets.apply(실행기) → 매 프레임 bench_animate(t)를 부른다.
## 내용: `presentation/explore/test_hub/test_hub.tscn`(충돌 지형 + P2-A 절차 소품 MultiMesh + 보코·NPC 2 절차 리그 — RigFactory가
##   Core 자산 키 표로 만든다) · 카메라 따라가기 · 이 허브 전용 InputManager(셸·App 서비스 없음 — 벤치 빌드는 저장·잠금·설정을 쓰지 않는다).
##   **효과음 없음**(셸 AudioManager가 없다 — 보고서에 적는다).
## 대본: 보코가 섬을 한 바퀴 도는 고정 경로(WAYPOINTS — 구조물·나무를 피한 길)를 달리고(Shift) 2.5 s마다 점프한다. 입력은 제품과 같은
##   InputMap 액션(Input.action_press 세기 · jump는 InputEventAction) → InputManager → PlayerController(물리)·CameraController.
##   경로는 "보코 위치 → 다음 점" 방향으로 정해지므로 물리 틱(60 Hz 고정)마다 같은 결과(결정적 — 프레임 속도와 무관한 경로).

const HUB_SCENE: String = "res://presentation/explore/test_hub/test_hub.tscn"
const KEYS_FILE: String = "res://core/data/assets/asset_keys.json"
const WAYPOINTS: Array[Vector3] = [Vector3(0.0, 0.0, -11.0), Vector3(14.5, 0.0, -11.0), Vector3(14.5, 0.0, 15.0),
		Vector3(-9.0, 0.0, 15.0), Vector3(-9.0, 0.0, 2.0), Vector3(0.0, 0.0, 8.0)]
const ARRIVE_RADIUS: float = 1.2
const JUMP_PERIOD_S: float = 2.5
const MOVE_ACTIONS: Array[StringName] = [&"walk_forward", &"walk_back", &"walk_left", &"walk_right"]

var hub: WorldHubController = null
var input: InputManager = null
var laps: int = 0
var _target: int = 0
var _next_jump_t: float = -INF
var _jump_release: bool = false
var _timed: bool = false


func bench_prepare(_args: Dictionary) -> void:
	input = InputManager.new()
	input.name = "BenchHubInput"
	add_child(input)
	var factory: RigFactory = RigFactory.from_key_table(_read_keys())
	hub = (load(HUB_SCENE) as PackedScene).instantiate() as WorldHubController
	hub.setup(null, {"input": input, "rig_factory": factory})
	add_child(hub)


## t = 측정 창 시작 뒤 경과 초(워밍업 중 음수). 워밍업부터 움직여 측정 창은 이미 달리는 상태에서 시작한다
func bench_animate(t: float) -> void:
	if hub == null or hub.get_player() == null:
		return
	if not _timed:
		_timed = true
		# 벤치 실행기(부모)의 표본기 — 플레이어 물리 처리 시간을 player_ms 계측 구간으로(PERFORMANCE_PLAN §1.2 cpu_script_ms)
		var sampler: PerfSampler = get_parent().get(&"_sampler") as PerfSampler if get_parent() != null else null
		hub.set_perf_sampler(sampler)
	if _jump_release:
		Input.parse_input_event(_jump_event(false))
		_jump_release = false
	var p: PlayerController = hub.get_player()
	var at: Vector3 = p.global_position
	var goal: Vector3 = WAYPOINTS[_target]
	var to := Vector3(goal.x - at.x, 0.0, goal.z - at.z)
	if to.length() <= ARRIVE_RADIUS:
		_target = (_target + 1) % WAYPOINTS.size()
		if _target == 0:
			laps += 1
		goal = WAYPOINTS[_target]
		to = Vector3(goal.x - at.x, 0.0, goal.z - at.z)
	_steer(to)
	if _next_jump_t == -INF:
		_next_jump_t = t + JUMP_PERIOD_S
	elif t >= _next_jump_t:
		_next_jump_t += JUMP_PERIOD_S
		Input.parse_input_event(_jump_event(true))
		_jump_release = true


func _exit_tree() -> void:
	for a: StringName in MOVE_ACTIONS:
		Input.action_release(a)
	Input.action_release(&"run")


func _steer(world_dir: Vector3) -> void:
	if world_dir.length_squared() < 1e-6:
		return
	var local: Vector3 = world_dir.normalized().rotated(Vector3.UP, -hub.get_camera_controller().get_view_yaw())
	_press(&"walk_right", maxf(local.x, 0.0))
	_press(&"walk_left", maxf(-local.x, 0.0))
	_press(&"walk_back", maxf(local.z, 0.0))
	_press(&"walk_forward", maxf(-local.z, 0.0))
	_press(&"run", 1.0)


func _press(action: StringName, strength: float) -> void:
	if strength > 0.01:
		Input.action_press(action, clampf(strength, 0.0, 1.0))
	else:
		Input.action_release(action)


static func _jump_event(pressed: bool) -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = &"jump"
	ev.pressed = pressed
	ev.strength = 1.0 if pressed else 0.0
	return ev


static func _read_keys() -> AssetKeyTable:
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(KEYS_FILE)) != OK:
		return AssetKeyTable.new()
	var r: Result = AssetKeyTable.from_dict(j.data)
	return r.value as AssetKeyTable if r.ok else AssetKeyTable.new()
