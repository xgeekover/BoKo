extends Node
## BENCH-06 `soak` — 장시간 실행(PERFORMANCE_PLAN §7.1 BENCH-06 대본 · 검사점 · §8 PT-05 · §7.2 결과 칸 `soak` — P7-L, Phase 7 단계 1).
## 벤치 실행기 `--bench=BENCH-06`이 이 씬을 인스턴스한다(실행기 연결 = P7-K — 진입 꼴은 `docs/phase-reports/PHASE7_NOTES_L.md` 0절).
## K 연결 전에는 `--bench=BENCH-02 --scene=res://tests/performance/bench/bench_soak.tscn`으로도 돈다(시험 운전 전용 — 결과 bench_id가 BENCH-02로 찍힌다).
##
## **실제(제품 길)**: bench_worlds.gd와 같은 제품 셸(main.tscn + App.boot, 셸 프로필 release) · 제품 서비스(CompositionRoot.build — 프로필 bench, 저장 루트
##   user://bench/soak/ 시작 때 비움 — MC-7) · 실제 출시 월드 모듈(res://modules) · GameManager 흐름 요청만(T5 open_world_map · T6 enter_world ·
##   T7 enter_stage · T11 leave_stage) · SceneManager 실제 전환(전환 연출 길이 = 제품 1.0) · 기준 해답을 3배속으로 실제 표현과 함께 실행 → 보상(RESULT).
## **1바퀴**(§7.1 v0.6.0): 월드맵 → 지도 순서 네 월드마다 [허브 → 미션 수락(MissionService.accept — 이미 끝낸 미션이면 그대로 ok) → 그 월드의
##   **고정 스테이지 1개**(첫 미션의 첫 스테이지) 진입 → (첫 월드에서) Run/Stop/Reset 50회 묶음 → 기준 해답 실행(3배속 · 실제 표현) → 보상 → 허브
##   → (첫 월드에서) 일시정지 메뉴 열고 닫기 한 번 → 월드맵] → 언어 ko → en → ko 한 번 → **검사점**. 스테이지를 바퀴마다 바꾸지 않는다(바퀴 끝 상태가
##   같아야 L-2 정확 판정이 선다).
## **검사점** = 바퀴 끝 월드맵 대기(전환 끝 + 2 s, 그 뒤 node_count · object_count가 20틀 같을 때까지 최대 3 s 더): node_count · object_count ·
##   resource_count · orphan_nodes · static_mib · video_mib · EventManager 연결 수 합 · 로그 셈(ERROR · 경고 · presentation_timeout · HOOK_ — 이 장면이
##   OS.add_logger로 붙인 셈 전용 Logger, 제품 조립은 건드리지 않음) · rss_mib(ps · tasklist — bench_transition.rss_mib, 못 읽으면 null) + 표식
##   `BOKO_MARK soak_checkpoint lap=<n>`(런처 rss.csv와 맞춤용). 검사점마다 `<bench_out>/soak_checkpoints.jsonl`에 바로 한 줄 덧붙인다(크래시가 나도 앞 검사점이 남게).
## **44스테이지 메모리 패스**(`--soak-pass=stages` — PT-02 "모든 스테이지(44개)를 한 번씩 거쳐 잰 메모리 변화", soak 바퀴와 **다른 실행 1회**, P7-L 결정):
##   월드마다 허브 첫 검사점 → 스테이지 목록 차례로 진입 · 기준 해답 · 허브 검사점(node_count − 허브 첫 값 · orphan · resource · RSS) → 월드맵. 줄은
##   `<bench_out>/soak_stage_pass.jsonl`, 결과 칸 soak.mode = "stages" · soak.stage_pass[] · content_stats.cycle = "soak_stage_pass"(판정 도구 pt03 · pt05는 이 실행을 뺀다).
## 길이: `--soak-s=<초>`(기본 7200) · `--soak-laps=<n>`(기본 20 — 시간이 끝나도 이 바퀴까지, 상한 soak_s + 540 s · 다음 바퀴가 상한을 넘을 듯하면 시작하지 않음).
##   이 두 인수는 실행기 parse_args를 거치지 않고 이 장면이 명령줄에서 직접 읽는다(`--` 뒤 사용자 인수 · 앞 엔진 인수 둘 다 — 실행기를 고치지 않아도 된다).
## **제품 길과 다른 점(측정 때문 — 숨기지 않는다)**: ① 저장 = bench_p5.seed_save(모든 월드를 끝낸 저장 — bench_worlds와 같음: 오프닝 컷신 · 안내 카드 없이
##   같은 상태를 되풀이) ② NPC 대화 · 미션 창 대신 MissionService.accept + enter_stage를 직접 ③ 퍼즐 카메라 소개 건너뜀 ④ 보상 화면의 「섬으로」 대신
##   leave_stage(HUB)를 직접 ⑤ 일시정지 메뉴는 아이의 Esc와 같은 InputManager 액션(ui_back)으로 열고 닫는다(월드맵에는 일시정지 메뉴가 없어 첫 월드 허브에서).
## 실행기와의 약속(bench_runner.gd): bench_is_ready()가 참이 될 때까지 측정을 시작하지 않는다(상한 bench_ready_max_s) · bench_failed() ·
##   bench_soak() → 결과 `soak`(K 연결) · bench_stats() → content_stats · bench_marks() → 결과 marks 앞에 · bench_cleanup().

const BenchTransition := preload("res://tests/performance/bench/bench_transition.gd")
const BenchP5 := preload("res://tests/performance/bench/bench_p5.gd")
const MAIN_SCENE: String = "res://presentation/app/main.tscn"
const SAVE_ROOT: String = "user://bench/soak/"
const DEFAULT_OUT: String = "user://bench/results/"
const CHECKPOINT_FILE: String = "soak_checkpoints.jsonl"
const STAGE_PASS_FILE: String = "soak_stage_pass.jsonl"
const STAGE_PASS_MAX_S: float = 3600.0   # 44스테이지 패스 상한(스테이지 하나 ≈ 진입 + 기준 해답 3배속 + 허브 ≈ 15 s 미만 — 넉넉히)
const DEFAULT_SOAK_S: float = 7200.0     # §8 PT-05 2시간
const DEFAULT_LAPS_MIN: int = 20         # §8 PT-05 최소 20바퀴
const TAIL_S: float = 540.0              # 20바퀴가 안 될 때 더 도는 상한(런처 외부 시간 제한 soak_s + 600 s 안)
const BOOT_MARGIN_S: float = 180.0
const RUN_SPEED: float = 3.0
const STEP_MAX_MS: int = 30000
const RUN_MAX_MS: int = 120000
const RSR_ROUNDS: int = 50               # Run/Stop/Reset 묶음(§7.1)
const RSR_WAIT_MS: int = 3000
const HUB_IDLE_MS: int = 1000
const CHECKPOINT_WAIT_MS: int = 2000     # 전환 끝 + 2 s(§7.1)
const STABLE_FRAMES: int = 20
const STABLE_MAX_MS: int = 3000
const LOCALE_A: String = "ko"
const LOCALE_B: String = "en"


## 기준 해답 프로그램 전체(main · functions · variables)를 편집 원본에 채운다 — `tests/support/program_fill.gd`(ProgramFill)의 **사본**.
## 벤치 빌드는 tests/support를 빼고 내보내므로(export_presets bench_* exclude) 여기 둔다. BenchPuzzle.set_program은 main만 넣어 함수를 쓰는 W4 스테이지
## (s02 ~ s04 · s12)를 못 푼다 — 44스테이지 패스(P7-L)가 이 몫을 쓴다. 규칙은 원본 머리 주석 그대로(편집 연산 EditOp만, 잠긴 것은 그대로).
class SoakFill:
	extends RefCounted

	static func fill(pm: ProgramModel, program: Dictionary) -> Result:
		var parsed: Result = ProgramModel.from_dict(program)
		if not parsed.ok:
			return parsed
		var src: ProgramModel = parsed.value
		var fmap: Dictionary = {}     # 기준 해답 function_id → 편집 원본 function_id
		var vmap: Dictionary = {}     # 기준 해답 variable_id → 편집 원본 variable_id
		# (1) 잠기지 않은 main 노드 지우기
		var locked_main: Dictionary = {}
		for old: ProgramNode in pm.get_main():
			if old.locked:
				locked_main[old.node_id] = true
				continue
			var rr: Result = pm.apply(EditOp.remove_node(old.node_id))
			if not rr.ok:
				return _why(rr, "remove main node %s" % old.node_id)
		# (2) 변수
		for vd: VariableDecl in src.get_variables():
			var have: VariableDecl = _var(pm, vd.variable_id)
			if have != null:
				vmap[vd.variable_id] = vd.variable_id
				if have.initial != vd.initial:
					var ri: Result = pm.apply(EditOp.set_variable_initial(vd.variable_id, vd.initial))
					if not ri.ok:
						return _why(ri, "set initial of %s" % vd.variable_id)
				continue
			var rv: Result = pm.apply(EditOp.declare_variable(vd.label_key, vd.initial))
			if not rv.ok:
				return _why(rv, "declare variable %s" % vd.variable_id)
			vmap[vd.variable_id] = String(rv.value)
		# (3) 함수
		for fn: ProgramNode in src.get_functions():
			var fid: String = String(fn.params.get("function_id", ""))
			var have_fn: ProgramNode = _fn(pm, fid)
			if have_fn != null:
				fmap[fid] = fid
				if have_fn.locked:
					continue
				for old_b: ProgramNode in have_fn.body.duplicate():
					var rb: Result = pm.apply(EditOp.remove_node(old_b.node_id))
					if not rb.ok:
						return _why(rb, "clear body of %s" % fid)
				var rf0: Result = _fill_body(pm, have_fn.node_id, fn, fmap, vmap)
				if not rf0.ok:
					return rf0
				continue
			var before := PackedStringArray()
			for f0: ProgramNode in pm.get_functions():
				before.append(String(f0.params.get("function_id", "")))
			var rd: Result = pm.apply(EditOp.define_function(String(fn.params.get("label_key", ""))))
			if not rd.ok:
				return _why(rd, "define function %s" % fid)
			var made: ProgramNode = pm.find_node(String(rd.value))
			if made == null:
				return Result.failure_code(&"fill_function_missing", "defined function node %s not found" % str(rd.value))
			fmap[fid] = String(made.params.get("function_id", ""))
			var rf: Result = _fill_body(pm, made.node_id, fn, fmap, vmap)
			if not rf.ok:
				return rf
		# (4) main
		var i: int = 0
		for n: ProgramNode in src.get_main():
			if locked_main.has(n.node_id):
				i += 1
				continue
			var at := SlotAddress.new()
			at.parent_id = ""
			at.slot = &"main"
			at.index = i
			var r: Result = pm.apply(EditOp.insert_node(_remap(n.to_dict(), fmap, vmap), at))
			if not r.ok:
				return _why(r, "insert main[%d] %s" % [i, n.block_id])
			i += 1
		return Result.success(pm)


	static func _fill_body(pm: ProgramModel, fn_node_id: String, fn: ProgramNode, fmap: Dictionary, vmap: Dictionary) -> Result:
		var i: int = 0
		for b: ProgramNode in fn.body:
			var at := SlotAddress.new()
			at.parent_id = fn_node_id
			at.slot = &"body"
			at.index = i
			var r: Result = pm.apply(EditOp.insert_node(_remap(b.to_dict(), fmap, vmap), at))
			if not r.ok:
				return _why(r, "insert body[%d] %s of %s" % [i, b.block_id, String(fn.params.get("function_id", ""))])
			i += 1
		return Result.success(null)


	## 노드 사전(부분 트리)의 params.function_id·variable_id를 표에 따라 바꾼 사본(잠금 표시는 뺀다 — 아이가 넣는 블록)
	static func _remap(d: Dictionary, fmap: Dictionary, vmap: Dictionary) -> Dictionary:
		var out: Dictionary = {}
		for k: Variant in d.keys():
			var key: String = String(k)
			var v: Variant = d[k]
			if key == "locked":
				continue
			if key == "params" and v is Dictionary:
				var p: Dictionary = {}
				for pk: Variant in (v as Dictionary).keys():
					var pv: Variant = (v as Dictionary)[pk]
					if String(pk) == "function_id" and fmap.has(String(pv)):
						p[pk] = fmap[String(pv)]
					elif String(pk) == "variable_id" and vmap.has(String(pv)):
						p[pk] = vmap[String(pv)]
					elif pv is Dictionary:
						p[pk] = _remap(pv as Dictionary, fmap, vmap)
					else:
						p[pk] = pv
				out[key] = p
			elif v is Dictionary:
				out[key] = _remap(v as Dictionary, fmap, vmap)
			elif v is Array:
				var arr: Array = []
				for e: Variant in v as Array:
					arr.append(_remap(e as Dictionary, fmap, vmap) if e is Dictionary else e)
				out[key] = arr
			else:
				out[key] = v
		return out


	static func _var(pm: ProgramModel, variable_id: String) -> VariableDecl:
		for v: VariableDecl in pm.get_variables():
			if v.variable_id == variable_id:
				return v
		return null


	static func _fn(pm: ProgramModel, function_id: String) -> ProgramNode:
		for f: ProgramNode in pm.get_functions():
			if String(f.params.get("function_id", "")) == function_id:
				return f
		return null


	static func _why(r: Result, what: String) -> Result:
		var code: StringName = r.error.code if r.error != null else &"fill_failed"
		return Result.failure_code(code, "%s: %s" % [what, r.error.message if r.error != null else ""])


## 엔진 로그 셈(검사점 error_lines 등) — 제품 조립(ConsoleLogSink · EngineErrorCapture)은 그대로 두고 따로 붙는다. 여러 스레드에서 불린다
class SoakLogCounter:
	extends Logger
	const TYPE_WARNING: int = 1
	var _m: Mutex = Mutex.new()
	var _errors: int = 0
	var _warnings: int = 0
	var _ptimeouts: int = 0
	var _hooks: int = 0

	func _log_error(_function: String, _file: String, _line: int, code: String, rationale: String, _editor_notify: bool,
			error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		var text: String = rationale if not rationale.is_empty() else code
		_m.lock()
		if error_type == TYPE_WARNING:
			_warnings += 1
		else:
			_errors += 1
		if text.contains("HOOK_"):
			_hooks += 1
		if text.contains("presentation_timeout"):
			_ptimeouts += 1
		_m.unlock()

	func _log_message(_message: String, _error: bool) -> void:
		pass

	func snapshot() -> Dictionary:
		_m.lock()
		var d: Dictionary = {"error_lines": _errors, "warn_lines": _warnings, "presentation_timeouts": _ptimeouts, "hook_errors": _hooks}
		_m.unlock()
		return d


var services: AppServices = null
var main: Node = null
var scenes: SceneManager = null

var _quality: StringName = QualityPresets.DEFAULT_QUALITY
var _out_dir: String = DEFAULT_OUT
var _soak_s: float = DEFAULT_SOAK_S
var _laps_min: int = DEFAULT_LAPS_MIN
var _pass: String = ""                   # "" = soak 바퀴(기본) · "stages" = 44스테이지 메모리 패스(PT-02 — 머리 주석)
var _stage_rows: Array[Dictionary] = []
var _ready_ok: bool = false
var _failed: String = ""
var _stopped: String = ""
var _marks: Array[Dictionary] = []
var _display: Dictionary = {}
var _route_error: String = ""
var _order: Array[String] = []
var _stages: Dictionary = {}             # world → 고정 스테이지 id
var _missions: Dictionary = {}           # world → 그 스테이지의 미션 id
var _checkpoints: Array[Dictionary] = []
var _counter: SoakLogCounter = null
var _soak_t0_usec: int = 0
var _duration_s: float = 0.0
var _boot_ms: float = -1.0
var _rsr: Dictionary = {"rounds": 0, "run_ok": 0, "stop_ok": 0, "reset_ok": 0}
var _reference_runs: Dictionary = {}     # "RESULT …" 등 마지막 상태별 횟수
var _pause: Dictionary = {"opened": 0, "closed": 0, "failed": 0}
var _locale_switches: int = 0
var _accept_fail: int = 0


func bench_prepare(args: Dictionary) -> void:
	_quality = QualityPresets.normalize(StringName(String(args.get("quality", String(QualityPresets.DEFAULT_QUALITY)))))
	_out_dir = String(args.get("bench_out", DEFAULT_OUT))
	var own: Dictionary = parse_soak_args(OS.get_cmdline_args() + OS.get_cmdline_user_args())
	_soak_s = float(own.get("soak_s", DEFAULT_SOAK_S))
	_laps_min = int(own.get("soak_laps", DEFAULT_LAPS_MIN))
	_pass = String(own.get("pass", ""))


func bench_is_ready() -> bool:
	return _ready_ok


func bench_failed() -> String:
	return _failed


func bench_ready_max_s() -> float:
	if _pass == "stages":
		return STAGE_PASS_MAX_S + BOOT_MARGIN_S
	return _soak_s + TAIL_S + BOOT_MARGIN_S


func bench_marks() -> Array[Dictionary]:
	return _marks.duplicate(true)


## 결과 최상위 칸 `soak`(§7.2 ② — 실행기가 싣는다, P7-K)
func bench_soak() -> Dictionary:
	var out: Dictionary = {"format": "boko.soak", "mode": "stages" if _pass == "stages" else "laps", "laps": _checkpoints.size(),
			"duration_s": snappedf(_duration_s, 0.1), "soak_s_requested": _soak_s, "laps_min": _laps_min,
			"stopped": _stopped if not _stopped.is_empty() else ("failed" if not _failed.is_empty() else "running"),
			"world_order": _order.duplicate(), "stages": _stages.duplicate(), "checkpoint_file": CHECKPOINT_FILE,
			"checkpoints": _checkpoints.duplicate(true)}
	if _pass == "stages":
		out["stage_pass_file"] = STAGE_PASS_FILE
		out["stage_pass"] = _stage_rows.duplicate(true)
	return out


func bench_stats() -> Dictionary:
	return {"cycle": "soak_stage_pass" if _pass == "stages" else "soak", "stage_pass_rows": _stage_rows.size(), "laps": _checkpoints.size(), "duration_s": snappedf(_duration_s, 0.1), "soak_s_requested": _soak_s,
			"laps_min": _laps_min, "stopped": _stopped, "world_order": _order.duplicate(), "stages": _stages.duplicate(),
			"run_stop_reset": _rsr.duplicate(), "reference_runs": _reference_runs.duplicate(), "pause_menu": _pause.duplicate(),
			"locale_switches": _locale_switches, "mission_accept_failures": _accept_fail, "boot_ms": _boot_ms,
			"transition_time_scale": scenes.transition_time_scale if scenes != null else -1.0, "failed": _failed}


func bench_cleanup() -> void:
	_ready_ok = false
	if _counter != null:
		OS.remove_logger(_counter)
		_counter = null
	if services == null:
		return
	var s: AppServices = services
	services = null
	var status: StringName = s.instance_lock.status if s.instance_lock != null else &"unavailable"
	if status == &"acquired" or status == &"acquired_stale":
		s.platform.release_instance_lock()
	var app: Node = get_tree().root.get_node_or_null(^"App") if get_tree() != null else null
	if app != null and app.has_method(&"shutdown") and app.call(&"get_services") == s:
		app.call(&"shutdown")
	else:
		s.dispose()


func _exit_tree() -> void:
	bench_cleanup()


func _ready() -> void:
	_run_soak.call_deferred()


## `--soak-s=<초>` · `--soak-laps=<n>` · `--soak-pass=stages` → {soak_s, soak_laps, pass}(없거나 0 이하 = 빠짐 — 기본값, 같은 키가 여럿이면 뒤의 것).
## 모르는 인수는 무시.
## 엔진 인수(`--` 앞)와 사용자 인수(`--` 뒤)를 함께 본다 — K 연결 전 run_bench.sh는 사용자 인수를 더할 칸이 없어 시험 운전은 --window-args에 싣는다
static func parse_soak_args(args: PackedStringArray) -> Dictionary:
	var out: Dictionary = {}
	for a: String in args:
		if a.begins_with("--soak-s="):
			var v: float = float(a.substr(9))
			if v > 0.0:
				out["soak_s"] = v
		elif a.begins_with("--soak-laps="):
			var n: int = int(a.substr(12))
			if n > 0:
				out["soak_laps"] = n
		elif a == "--soak-pass=stages":
			out["pass"] = "stages"
	return out


# ------------------------------------------------------------------------------------------------ 대본
func _run_soak() -> void:
	var c0: int = Time.get_ticks_usec()
	_display = {"mode": DisplayServer.window_get_mode(), "size": DisplayServer.window_get_size(),
			"vsync": DisplayServer.window_get_vsync_mode(), "max_fps": Engine.max_fps}
	_counter = SoakLogCounter.new()
	OS.add_logger(_counter)
	_reset_file(STAGE_PASS_FILE if _pass == "stages" else CHECKPOINT_FILE)
	BenchTransition.clear_dir(SAVE_ROOT)
	var roots: PackedStringArray = BenchP5.module_roots("real")
	var mods: Array[Dictionary] = BenchP5.list_modules(roots)
	var done: Dictionary = {}
	for m: Dictionary in mods:
		done[String(m["id"])] = true
	var wrote: int = BenchP5.seed_save(SAVE_ROOT, int(Time.get_unix_time_from_system()), mods, done,
			func(sid: StringName) -> StringName: return TutorialDirector.seen_id(sid))
	if wrote != OK:
		_fail("bench save could not be written (%d)" % wrote)
		return
	var cfg := AppConfig.new()
	cfg.profile = &"bench"
	cfg.save_root = SAVE_ROOT
	cfg.enable_file_log = false
	cfg.module_roots = roots
	services = CompositionRoot.build(cfg, func(_code: int) -> void: pass)
	main = (load(MAIN_SCENE) as PackedScene).instantiate()
	main.set(&"auto_boot", false)
	add_child(main)
	scenes = main.call(&"scene_manager")
	scenes.transition_failed.connect(_on_transition_failed)
	var app: Node = get_tree().root.get_node_or_null(^"App")
	if app == null:
		_fail("App autoload missing")
		return
	app.call(&"boot", main, services, &"release")
	_restore_display()
	if not await _settle():
		_fail("shell did not become idle after boot")
		return
	_boot_ms = snappedf(float(Time.get_ticks_usec() - c0) / 1000.0, 0.1)
	if String(app.call(&"get_boot_outcome")) != "started":
		_fail("boot outcome %s" % String(app.call(&"get_boot_outcome")))
		return
	for rw: RegisteredWorld in services.worlds.list_worlds():
		_order.append(String(rw.world.world_id))
	_order.sort_custom(func(a: String, b: String) -> bool:
		return services.worlds.get_world(StringName(a)).world.map_order < services.worlds.get_world(StringName(b)).world.map_order)
	for wid: String in _order:
		var w: WorldDefinition = services.worlds.get_world(StringName(wid)).world
		if w.missions.is_empty() or w.missions[0].stage_ids.is_empty():
			_fail("world %s has no first mission stage" % wid)
			return
		_stages[wid] = String(w.missions[0].stage_ids[0])
		_missions[wid] = String(w.missions[0].mission_id)
	if _order.is_empty():
		_fail("no world registered")
		return
	services.settings.set_value(&"display", &"quality", String(_quality))
	services.settings.set_value(&"gameplay", &"execution_speed", RUN_SPEED)
	services.settings.set_locale(LOCALE_A)
	_restore_display()
	if not await _go(func() -> Result: return services.game.open_world_map(), _map_idle, "world map after boot"):
		return
	_soak_t0_usec = Time.get_ticks_usec()
	if _pass == "stages":
		_mark("soak_start", {"pass": "stages", "worlds": _order.size()})
		var ok: bool = await _stage_pass()
		_duration_s = float(Time.get_ticks_usec() - _soak_t0_usec) / 1000000.0
		_stopped = "stage_pass" if ok else "failed"
		_mark("soak_end", {"pass": "stages", "rows": _stage_rows.size(), "stopped": _stopped, "duration_s": int(_duration_s)})
		if ok:
			_restore_display()
			_ready_ok = true
		return
	_mark("soak_start", {"soak_s": int(_soak_s), "laps_min": _laps_min, "worlds": _order.size()})
	var last_lap_s: float = 0.0
	var lap_no: int = 0
	while true:
		lap_no += 1
		var l0: int = Time.get_ticks_usec()
		if not await _lap():
			_stopped = "failed"
			break
		last_lap_s = float(Time.get_ticks_usec() - l0) / 1000000.0
		await _checkpoint(lap_no, last_lap_s * 1000.0)
		var elapsed: float = float(Time.get_ticks_usec() - _soak_t0_usec) / 1000000.0
		var cap: float = _soak_s + TAIL_S
		if elapsed >= _soak_s and lap_no >= _laps_min:
			_stopped = "done"
			break
		if elapsed + last_lap_s * 1.2 > cap:
			_stopped = "done" if (elapsed >= _soak_s and lap_no >= _laps_min) else "time_cap"
			break
	_duration_s = float(Time.get_ticks_usec() - _soak_t0_usec) / 1000000.0
	_mark("soak_end", {"laps": _checkpoints.size(), "stopped": _stopped, "duration_s": int(_duration_s)})
	if _stopped == "failed":
		return
	_restore_display()
	_ready_ok = true


## 한 바퀴(머리 주석) — 끝나면 월드맵. 막히면 _fail 하고 false
func _lap() -> bool:
	for i: int in range(_order.size()):
		var wid: StringName = StringName(_order[i])
		var sid: StringName = StringName(String(_stages[_order[i]]))
		if not await _go(func() -> Result: return services.game.enter_world(wid), _hub_interactive.bind(wid), "enter %s" % wid):
			return false
		await _wait_ms(HUB_IDLE_MS)
		if not services.missions.accept(StringName(String(_missions[_order[i]]))).ok:
			_accept_fail += 1
		if not await _go(func() -> Result: return services.game.enter_stage(sid), _puzzle_interactive.bind(sid), "stage %s" % sid):
			return false
		if i == 0:
			await _run_stop_reset(sid)
		await _run_reference(sid)
		if not await _go(func() -> Result: return services.game.leave_stage(Route.Kind.HUB), _hub_interactive.bind(wid), "back to %s hub" % wid):
			return false
		if i == 0:
			await _pause_once()
		await _wait_ms(HUB_IDLE_MS)
		if not await _go(func() -> Result: return services.game.open_world_map(), _map_idle, "world map from %s" % wid):
			return false
	# 언어 ko → en → ko 한 번(설정 서비스 — 화면이 locale_changed로 글을 다시 단다)
	services.settings.set_locale(LOCALE_B)
	await _frames(10)
	services.settings.set_locale(LOCALE_A)
	await _frames(10)
	_locale_switches += 2
	return true


## 흐름 요청 하나 → 도착 조건이 참이 될 때까지(STEP_MAX_MS). 막히면 _fail
func _go(request: Callable, arrived: Callable, what: String) -> bool:
	_route_error = ""
	var res: Result = request.call()
	if not res.ok:
		_fail("%s: request rejected (%s)" % [what, String(res.error.code) if res.error != null else "?"])
		return false
	var deadline: int = Time.get_ticks_msec() + STEP_MAX_MS
	while not bool(arrived.call()):
		if not _route_error.is_empty():
			_fail("%s: %s" % [what, _route_error])
			return false
		if Time.get_ticks_msec() > deadline:
			_fail("%s: not reached within %d ms (flow %s, top %s)" % [what, STEP_MAX_MS, GameState.flow_name(services.game.get_state()),
					String((main.call(&"ui") as UIManager).top_screen_id())])
			return false
		await get_tree().process_frame
	await get_tree().process_frame
	return true


## Run/Stop/Reset 50회 묶음(§7.1 — 첫 월드 퍼즐): 기준 해답을 넣고 「실행」 → 실행 중이 되면 「멈춤」 → 멈추면 「처음으로」. 버튼이 꺼져 있으면 누르지 않는다
func _run_stop_reset(sid: StringName) -> void:
	var ui: UIManager = main.call(&"ui")
	var screen: CodingEditorScreen = ui.get_top_screen() as CodingEditorScreen
	var stage: PuzzleStage = scenes.get_current_content() as PuzzleStage
	if screen == null or stage == null:
		return
	stage.get_camera_rig().skip_intro()
	var program: Dictionary = BenchTransition.reference_program(services.worlds.get_stage(sid))
	if program.is_empty() or not SoakFill.fill(services.stage_manager.get_session().get_program(), program).ok:
		return
	await _frames(2)
	var bar: ControlBar = screen.control_bar
	for k: int in range(RSR_ROUNDS):
		_rsr["rounds"] = int(_rsr["rounds"]) + 1
		if not bar.run_button.disabled:
			bar.run_button.pressed.emit()
		if await _until(func() -> bool: return _running(screen), RSR_WAIT_MS):
			_rsr["run_ok"] = int(_rsr["run_ok"]) + 1
		if not bar.stop_button.disabled:
			bar.stop_button.pressed.emit()
		if await _until(func() -> bool: return not _running(screen), RSR_WAIT_MS):
			_rsr["stop_ok"] = int(_rsr["stop_ok"]) + 1
		await _frames(2)
		if not bar.reset_button.disabled:
			bar.reset_button.pressed.emit()
			_rsr["reset_ok"] = int(_rsr["reset_ok"]) + 1
		await _frames(2)
		if k % 10 == 9:
			await get_tree().process_frame


func _running(screen: CodingEditorScreen) -> bool:
	var c: ExecutionController = screen.get_controller() if is_instance_valid(screen) else null
	if c == null:
		return false
	var st: ExecutionController.State = c.get_state()
	return st == ExecutionController.State.RUNNING or st == ExecutionController.State.WAITING_PRESENTATION \
			or st == ExecutionController.State.STEPPING or st == ExecutionController.State.PAUSED


## 기준 해답(★3)을 3배속으로 실행 → 보상(RESULT)까지(bench_worlds._run_reference와 같은 꼴). 마지막 상태를 세고 돌려준다
func _run_reference(sid: StringName) -> String:
	var ui: UIManager = main.call(&"ui")
	var screen: CodingEditorScreen = ui.get_top_screen() as CodingEditorScreen
	var stage: PuzzleStage = scenes.get_current_content() as PuzzleStage
	var key: String = ""
	if screen == null or stage == null:
		key = "no puzzle screen"
	else:
		stage.get_camera_rig().skip_intro()
		var program: Dictionary = BenchTransition.reference_program(services.worlds.get_stage(sid))
		if program.is_empty():
			key = "no reference solution"
		elif not SoakFill.fill(services.stage_manager.get_session().get_program(), program).ok:
			key = "program rejected"
		else:
			await _frames(2)
			screen.control_bar.run_button.pressed.emit()
			var t0: int = Time.get_ticks_msec()
			while Time.get_ticks_msec() - t0 < RUN_MAX_MS:
				if services.game.get_state() == GameState.Flow.RESULT:
					key = "RESULT"
					break
				var c: ExecutionController = screen.get_controller() if is_instance_valid(screen) else null
				if c != null and c.get_state() == ExecutionController.State.FAILED:
					key = "FAILED"
					break
				await get_tree().process_frame
			if key.is_empty():
				key = "timeout"
			await _frames(10)
	_reference_runs[key] = int(_reference_runs.get(key, 0)) + 1
	return key


## 일시정지 메뉴 열고 닫기 한 번(허브 — 아이의 Esc = InputManager ui_back)
func _pause_once() -> void:
	var ui: UIManager = main.call(&"ui")
	var input: InputManager = main.call(&"input_manager")
	input.trigger(&"ui_back")
	if not await _until(func() -> bool: return ui.top_screen_id() == &"pause", 3000):
		_pause["failed"] = int(_pause["failed"]) + 1
		return
	_pause["opened"] = int(_pause["opened"]) + 1
	await _frames(5)
	input.trigger(&"ui_back")
	if await _until(func() -> bool: return ui.top_screen_id() != &"pause" and not get_tree().paused, 3000):
		_pause["closed"] = int(_pause["closed"]) + 1
	else:
		_pause["failed"] = int(_pause["failed"]) + 1


# ------------------------------------------------------------------------------------------------ 검사점
func _checkpoint(lap_no: int, lap_ms: float) -> void:
	await _wait_ms(CHECKPOINT_WAIT_MS)
	var t0: int = Time.get_ticks_msec()
	var same: int = await _stabilize()
	var cp: Dictionary = {"format": "boko.soak_checkpoint", "lap": lap_no, "t_ms": Time.get_ticks_msec(),
			"wall_s": snappedf(float(Time.get_ticks_usec() - _soak_t0_usec) / 1000000.0, 0.01), "lap_ms": snappedf(lap_ms, 0.1),
			"node_count": _count(Performance.OBJECT_NODE_COUNT), "object_count": _count(Performance.OBJECT_COUNT),
			"resource_count": _count(Performance.OBJECT_RESOURCE_COUNT), "orphan_nodes": _count(Performance.OBJECT_ORPHAN_NODE_COUNT),
			"static_mib": snappedf(float(Performance.get_monitor(Performance.MEMORY_STATIC)) / 1048576.0, 0.01),
			"video_mib": snappedf(float(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)) / 1048576.0, 0.01),
			"rss_mib": BenchTransition.rss_mib(), "event_connections": services.events.connection_count(),
			"stable_wait_ms": Time.get_ticks_msec() - t0, "stable": same >= STABLE_FRAMES,
			"locale": services.localization.get_locale() if services.localization != null else ""}
	cp.merge(_counter.snapshot() if _counter != null else {}, true)
	_checkpoints.append(cp)
	_append_line(CHECKPOINT_FILE, cp)
	_mark("soak_checkpoint", {"lap": lap_no, "nodes": cp["node_count"], "orphans": cp["orphan_nodes"], "conns": cp["event_connections"],
			"resources": cp["resource_count"], "static_mib": cp["static_mib"]})


static func _count(monitor: Performance.Monitor) -> int:
	return int(Performance.get_monitor(monitor))


## node_count · object_count가 STABLE_FRAMES틀 같을 때까지(상한 STABLE_MAX_MS) → 같았던 틀 수
func _stabilize() -> int:
	var t0: int = Time.get_ticks_msec()
	var same: int = 0
	var last: Array[int] = [_count(Performance.OBJECT_NODE_COUNT), _count(Performance.OBJECT_COUNT)]
	while same < STABLE_FRAMES and Time.get_ticks_msec() - t0 < STABLE_MAX_MS:
		await get_tree().process_frame
		var now: Array[int] = [_count(Performance.OBJECT_NODE_COUNT), _count(Performance.OBJECT_COUNT)]
		same = same + 1 if now == last else 0
		last = now
	return same


func _reset_file(file_name: String) -> void:
	DirAccess.make_dir_recursive_absolute(_out_dir)
	var f: FileAccess = FileAccess.open(_out_dir.path_join(file_name), FileAccess.WRITE)
	if f != null:
		f.close()


func _append_line(file_name: String, row: Dictionary) -> void:
	var path: String = _out_dir.path_join(file_name)
	var f: FileAccess = FileAccess.open(path, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return
	f.seek_end()
	f.store_line(JSON.stringify(row, "", false))
	f.close()


# ------------------------------------------------------------------------------------------------ 44스테이지 메모리 패스(PT-02 — --soak-pass=stages)
## 한 번만: 월드맵 → 지도 순서 월드마다 [허브(첫 검사점 hub_first) → 스테이지 목록 차례로 진입 → 기준 해답 → 허브(검사점 hub_after_stage — 허브 첫 값과
## node_count 차) → … → 월드맵]. 검사점은 soak_stage_pass.jsonl에 바로 덧붙인다. PT-02 정확 기준(허브로 돌아온 node_count = 같은 허브 첫 진입 값 ·
## orphan 0)의 자료 — 판정은 측정 기록(P7-M)
func _stage_pass() -> bool:
	await _wait_ms(CHECKPOINT_WAIT_MS)
	await _stage_row("map_start", "", "", "", -1)
	for wid_s: String in _order:
		var wid: StringName = StringName(wid_s)
		if not await _go(func() -> Result: return services.game.enter_world(wid), _hub_interactive.bind(wid), "enter %s" % wid):
			return false
		await _wait_ms(HUB_IDLE_MS)
		var first: Dictionary = await _stage_row("hub_first", wid_s, "", "", -1)
		for st: StageDefinition in services.worlds.list_stages(wid):
			var sid: StringName = st.stage_id
			if not await _go(func() -> Result: return services.game.enter_stage(sid), _puzzle_interactive.bind(sid), "stage %s" % sid):
				return false
			var run: String = await _run_reference(sid)
			if not await _go(func() -> Result: return services.game.leave_stage(Route.Kind.HUB), _hub_interactive.bind(wid),
					"back to %s hub" % wid):
				return false
			await _wait_ms(HUB_IDLE_MS)
			await _stage_row("hub_after_stage", wid_s, String(sid), run, int(first["node_count"]))
		if not await _go(func() -> Result: return services.game.open_world_map(), _map_idle, "world map from %s" % wid):
			return false
	await _wait_ms(CHECKPOINT_WAIT_MS)
	await _stage_row("map_end", "", "", "", -1)
	return true


func _stage_row(kind: String, world: String, stage: String, run: String, hub_first_nodes: int) -> Dictionary:
	var same: int = await _stabilize()
	var nodes: int = _count(Performance.OBJECT_NODE_COUNT)
	var row: Dictionary = {"format": "boko.soak_stage_row", "i": _stage_rows.size(), "kind": kind, "world": world, "stage": stage, "run": run,
			"t_ms": Time.get_ticks_msec(), "node_count": nodes, "object_count": _count(Performance.OBJECT_COUNT),
			"resource_count": _count(Performance.OBJECT_RESOURCE_COUNT), "orphan_nodes": _count(Performance.OBJECT_ORPHAN_NODE_COUNT),
			"static_mib": snappedf(float(Performance.get_monitor(Performance.MEMORY_STATIC)) / 1048576.0, 0.01),
			"video_mib": snappedf(float(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)) / 1048576.0, 0.01),
			"rss_mib": BenchTransition.rss_mib(), "event_connections": services.events.connection_count(), "stable": same >= STABLE_FRAMES,
			"node_delta_vs_hub_first": nodes - hub_first_nodes if hub_first_nodes >= 0 else null}
	_stage_rows.append(row)
	_append_line(STAGE_PASS_FILE, row)
	_mark("soak_stage", {"kind": kind, "stage": stage if not stage.is_empty() else world, "nodes": nodes, "orphans": row["orphan_nodes"],
			"rss_mib": row["rss_mib"]})
	return row


# ------------------------------------------------------------------------------------------------ 도착 조건(bench_worlds와 같은 정의)
func _hub_interactive(world: StringName) -> bool:
	if scenes.is_transitioning() or services.game.is_transitioning() or services.game.get_state() != GameState.Flow.HUB:
		return false
	if services.game.get_current_world_id() != world:
		return false
	var hub: WorldHubController = scenes.get_current_content() as WorldHubController
	if hub == null or hub.get_player() == null:
		return false
	return hub.get_player().is_input_enabled() or hub.get_busy() != &""


func _puzzle_interactive(stage: StringName) -> bool:
	if scenes.is_transitioning() or services.game.is_transitioning() or services.game.get_state() != GameState.Flow.PUZZLE:
		return false
	var session: StageSession = services.stage_manager.get_session()
	if session == null or session.stage == null or session.stage.stage_id != stage:
		return false
	var ui: UIManager = main.call(&"ui")
	return ui.top_screen_id() == &"coding_editor" and ui.get_top_screen() is CodingEditorScreen


func _map_idle() -> bool:
	if scenes.is_transitioning() or services.game.is_transitioning() or services.game.get_state() != GameState.Flow.WORLD_MAP:
		return false
	return (main.call(&"ui") as UIManager).top_screen_id() == &"world_map"


# ------------------------------------------------------------------------------------------------
func _on_transition_failed(route: Route, _gen: int, error: BokoError) -> void:
	_route_error = "transition failed %s: %s" % [Route.kind_name(route.kind), String(error.code) if error != null else "?"]


func _mark(mark_name: String, args: Dictionary) -> void:
	var t: int = Time.get_ticks_msec()
	_marks.append({"name": mark_name, "t_ms": t, "args": args.duplicate()})
	var kv: PackedStringArray = PackedStringArray()
	for k: Variant in args.keys():
		kv.append("%s=%s" % [String(k), str(args[k])])
	print("BOKO_MARK %s t=%d %s" % [mark_name, t, " ".join(kv)])


func _settle() -> bool:
	var t0: int = Time.get_ticks_msec()
	while services.game.is_transitioning() or scenes.is_transitioning():
		await get_tree().process_frame
		if Time.get_ticks_msec() - t0 > STEP_MAX_MS:
			return false
	await _frames(2)
	return true


func _until(cond: Callable, max_ms: int) -> bool:
	var t0: int = Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - t0 > max_ms:
			return false
		await get_tree().process_frame
	return true


func _frames(n: int) -> void:
	for i: int in range(n):
		await get_tree().process_frame


func _wait_ms(ms: int) -> void:
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await get_tree().process_frame


func _restore_display() -> void:
	if _display.is_empty():
		return
	if DisplayServer.window_get_mode() != int(_display["mode"]):
		DisplayServer.window_set_mode(int(_display["mode"]))
	if int(_display["mode"]) == DisplayServer.WINDOW_MODE_WINDOWED and DisplayServer.window_get_size() != _display["size"]:
		DisplayServer.window_set_size(_display["size"])
	DisplayServer.window_set_vsync_mode(int(_display["vsync"]))
	Engine.max_fps = int(_display["max_fps"])


func _fail(why: String) -> void:
	if _failed.is_empty():
		_failed = why
	print("BOKO_BENCH soak failed: %s" % why)
