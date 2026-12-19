extends Node
## BENCH-01 **실제 퍼즐 장면** + BENCH-09 퍼즐 3D 배치 A/B(PERFORMANCE_PLAN §7.1·§8 PT-AB) — P3-M.
## 벤치 실행기 `--bench=BENCH-01 --scene=res://tests/performance/bench/bench_puzzle.tscn` 또는 `--bench=BENCH-09 --layout=A|B`가 이 씬을 인스턴스한다.
##
## **실제(제품 길)**: 제품 셸(main.tscn + App.boot) · 제품 서비스(CompositionRoot.build — 프로필 bench, 저장 루트 user://bench/puzzle/ — MC-7, 아이 저장을
##   건드리지 않는다) · 모듈 탐색(ModuleService — 견본 모듈 `tests/performance/fixtures/modules/perf_worst`, 16×16 · 높이 0~9 · 엔티티 128, 메커닉 18종) ·
##   StageManager.open_stage · SceneManager PUZZLE 길(퍼즐 화면 CodingEditorScreen + BoardFrame SubViewport 안 PuzzleStage, 실제 절차 보코 리그) ·
##   ExecutionController·디버거·BoardSimulation · 화면의 실행 표시 당겨 쓰기(refresh_run_view — P3-H N-H05) · 설정 display.quality·gameplay.execution_speed 3.0.
## **제품 길과 다른 점(측정 때문 — 메모 PHASE3_NOTES_M)**:
##   ① 들어가는 길: GameManager T7(시험 씬 출발)은 debug·test 프로필 한정이라(C-4) 벤치는 StageManager.open_stage 뒤 SceneManager.request(Route.puzzle)를
##      직접 부른다(GameManager 흐름은 MAIN_MENU로 남는다 — 퍼즐 화면·PuzzleStage는 흐름을 보지 않는다, 일시정지 메뉴는 쓰지 않음).
##   ② 전환 연출 길이 0(SceneManager.transition_time_scale = 0 — 측정 창 밖), 시작 소개 건너뜀(skip_intro).
##   ③ 계측(P3-K 6b — CR-M1·CR-J1 반영): 제품 퍼즐이 스스로 잰다 — SceneManager에 실행기 표본기를 넣은 뒤 PUZZLE 길을 열면(args.perf_sampler)
##      PuzzleStage._process가 controller.tick 시간을 vm_sim, 화면 _process(step_run_view — 표시 시계 + 반영)가 refresh_run_view 시간을 editor로
##      더한다. 벤치는 두 _process를 **끄지 않는다**(P3-M 때는 끄고 직접 불렀다 — 그러면 강조 최소 표시 시간의 표시 시계가 흐르지 않는다, CR-J1).
##      벤치가 따로 세는 것은 프레임당 VM 단계 수(get_steps_executed 차이 — 실행기 _process가 트리에서 먼저 돌아 지난 프레임 tick 몫)뿐.
##   ④ 실행이 끝나면(명령 한도 300·실패) 다시 실행(「다시 실행」 단추 — 실행 중 상태를 측정 창 내내 유지). 다시 실행 수는 content_stats.reruns.
## **방식 B(비교용 Mock — PT-AB, 원문 §16-5·6 Mock 구분)**: `--layout=B` = 전체 화면 3D + 카메라 투영 오프셋, 코딩 패널이 위를 덮음.
##   같은 PuzzleStage(같은 BoardPresenter·보드·프로그램·조명)를 그대로 두고 ① 루트 뷰포트가 퍼즐 World3D(SubViewport의 own_world_3d)를 그리게 하고
##   SubViewport는 3D를 그리지 않게(disable_3d) ② 루트 뷰포트에 비교용 카메라 1개 — 매 프레임 퍼즐 카메라의 자리·방향을 따라가고 투영은 FRUSTUM(크기 = 퍼즐 카메라 시야 ×
##   화면 높이 ÷ 보드 사각형 높이, frustum_offset = 보드 사각형 가운데로) → 보드가 같은 사각형 자리에 같은 크기로 보인다 ③ 화면 배경·보드 사각형의
##   그림(TextureRect)을 숨겨 3D가 비쳐 보이게. 남는 차이: SubViewport는 크기 그대로 남지만 3D를 그리지 않는다(빈 화면 지우기만), 보드 위 표시
##   (BoardOverlay 경로·말풍선)는 퍼즐 카메라 투영으로 그려 B에서 어긋날 수 있다(성능 비교용 — 보이는 모양은 판정하지 않음).
##   B는 **임시 비교 코드**다 — 제품 코드가 아니고 제품에 들어가지 않는다(tests/performance/ 안, 벤치 빌드에만).
## **새 블록 카드(P7-K — Queen 결정 P7-O1 Q-O1-1, BUG-0090)**: 견본 스테이지 perf_worst.s01은 처음에 새 블록 카드(블록 21종 그림)를 띄운다. P3~P6 값은
##   모두 **카드가 열린 화면**이다(벤치가 닫지 않았다). 인수 card = open(기본 — 옛 값과 이어서 비교)|closed(측정 창 전에 카드를 아이와 같은 UI 길 —
##   「알았어!」 단추의 pressed — 로 닫는다: 본 블록 기록 → 편집기 welcome_blocks(팔레트로 날아가기 · "NEW" 리본) → start_tutorial). 어느 쪽이든 카드가
##   뜨도록 화면을 열기 전에 이 스테이지 팔레트 블록을 저장 ui_state.seen_blocks에서 뺀다(벤치 저장 루트 — 앞선 closed 실행이 남긴 기록 때문에 open
##   실행에서 카드가 사라지지 않게). 결과 content_stats.card · card_open_at_ready · card_close · seen_blocks_reset.
## 인수(실행기가 bench_prepare(args)로 넘김): layout = A(기본)|B · puzzle_mode = run(기본)|edit(실행 없이 편집만 — SV-2 30 Hz 구간) · card = open|closed ·
##   puzzle_program = worst(기본 — 300노드, BENCH-01 정의)|busy(명령 없는 무한 반복 — 프레임마다 frame_step_budget 200단계를 다 쓰는 최악 프레임,
##   Q-G2 "실제 퍼즐에서 예산 200의 프레임 비용" 측정용 · 측정 표에는 BENCH-01 값으로 쓰지 않는다) · quality(실행기 --quality) · measurement.
## 실행기와의 약속: bench_is_ready()가 true가 될 때까지 실행기는 측정(워밍업)을 시작하지 않는다 · bench_failed()가 비어 있지 않으면 ABORTED ·
##   bench_stats()는 결과 파일 content_stats에 들어간다.

const Programs := preload("res://tests/performance/bench/bench_puzzle_programs.gd")
const MAIN_SCENE: String = "res://presentation/app/main.tscn"
const MODULE_ROOT: String = "res://tests/performance/fixtures/modules"
const STAGE_ID: StringName = &"perf_worst.s01"
const SAVE_ROOT: String = "user://bench/puzzle/"
const RUN_SPEED: float = 3.0
const IDLE_MAX_MS: int = 30000
const LAYOUTS: Array[String] = ["A", "B"]
const MODES: Array[String] = ["run", "edit"]
const PROGRAMS: Array[String] = ["worst", "busy"]
const CARDS: Array[String] = ["open", "closed"]
## 카드가 뜨기를 · 닫히기를 기다리는 최대 프레임(약 4 s — 화면 _ready 다음 틀에 뜬다)
const CARD_WAIT_FRAMES: int = 240

var layout: String = "A"
var puzzle_mode: String = "run"
var puzzle_program: String = "worst"
var card: String = "open"
var services: AppServices = null
var main: Node = null
var screen: CodingEditorScreen = null
var stage: PuzzleStage = null
var reruns: int = 0

var _quality: StringName = QualityPresets.DEFAULT_QUALITY
var _ready_ok: bool = false
var _failed: String = ""
var _sampler: PerfSampler = null
var _registered: bool = false
var _b_camera: Camera3D = null
var _display: Dictionary = {}
var _steps_per_frame: Array[int] = []
var _sv_updates: int = 0
var _frames: int = 0
var _last_steps: int = 0
var _product_process: bool = false
var _b_check: Dictionary = {}
var _old_root_world: World3D = null
var _card_open_at_ready: bool = false
var _card_blocks: int = 0
var _card_close: Dictionary = {}
var _seen_reset: int = 0


func bench_prepare(args: Dictionary) -> void:
	layout = String(args.get("layout", "A")).to_upper()
	if not LAYOUTS.has(layout):
		_failed = "unknown layout %s" % layout
	puzzle_mode = String(args.get("puzzle_mode", "run")).to_lower()
	if not MODES.has(puzzle_mode):
		_failed = "unknown puzzle_mode %s" % puzzle_mode
	puzzle_program = String(args.get("puzzle_program", "worst")).to_lower()
	if not PROGRAMS.has(puzzle_program):
		_failed = "unknown puzzle_program %s" % puzzle_program
	card = String(args.get("card", "open")).to_lower()
	if not CARDS.has(card):
		_failed = "unknown card %s" % card
	_quality = QualityPresets.normalize(StringName(String(args.get("quality", String(QualityPresets.DEFAULT_QUALITY)))))


func bench_is_ready() -> bool:
	return _ready_ok


func bench_failed() -> String:
	return _failed


## 실행기가 결과를 쓴 뒤 끝내기 전에 부른다: 단일 인스턴스 잠금을 풀고(다음 실행이 10 s 뒤 "이미 켜져 있어"로 막히지 않게 — App.dispose_dev_services와
## 같은 순서) 셸 서비스를 정리한다(App.shutdown). 두 번 불러도 안전
func bench_cleanup() -> void:
	_ready_ok = false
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
	if _failed.is_empty():
		_setup.call_deferred()


func _setup() -> void:
	_display = {"mode": DisplayServer.window_get_mode(), "size": DisplayServer.window_get_size(),
			"vsync": DisplayServer.window_get_vsync_mode(), "max_fps": Engine.max_fps}
	var cfg := AppConfig.new()
	cfg.profile = &"bench"
	cfg.save_root = SAVE_ROOT
	cfg.enable_file_log = false
	cfg.module_roots = PackedStringArray([MODULE_ROOT])
	services = CompositionRoot.build(cfg, func(_code: int) -> void: pass)
	main = (load(MAIN_SCENE) as PackedScene).instantiate()
	main.set(&"auto_boot", false)
	add_child(main)
	var scenes: SceneManager = main.call(&"scene_manager")
	scenes.transition_time_scale = 0.0
	var app: Node = get_tree().root.get_node_or_null(^"App")
	if app == null:
		_fail("App autoload missing")
		return
	app.call(&"boot", main, services, &"release")         # 셸 프로필 release = 성능 오버레이·디버그 키 없음(측정 중 오버레이 없음 — §1.3)
	_restore_display()                                    # App.boot의 settings.apply_all이 창·vsync·max_fps를 설정 값으로 바꾼다 → 실행기 값으로
	if not await _idle():
		_fail("shell did not become idle after boot")
		return
	if String(app.call(&"get_boot_outcome")) != "started":
		_fail("boot outcome %s" % String(app.call(&"get_boot_outcome")))
		return
	services.settings.set_value(&"display", &"quality", String(_quality))
	services.settings.set_value(&"gameplay", &"execution_speed", RUN_SPEED)
	var opened: Result = services.stage_manager.open_stage(STAGE_ID)
	if not opened.ok:
		_fail("open_stage %s: %s" % [STAGE_ID, opened.error.code if opened.error != null else "?"])
		return
	var session: StageSession = opened.value
	var put: Result = set_program(session, Programs.busy_program() if puzzle_program == "busy" else Programs.worst_program())
	if not put.ok:
		_fail("program: %s" % put.error.message)
		return
	_seen_reset = _unsee_palette_blocks(session)          # 새 블록 카드가 늘 뜨게(open · closed 같은 출발 — 머리 주석)
	# ③ 실행기 표본기를 제품 길로(CR-M1): PUZZLE 콘텐츠·화면 args.perf_sampler → 제품 _process가 vm_sim·editor 구간을 잰다
	_sampler = get_parent().get(&"_sampler") as PerfSampler if get_parent() != null else null
	if _sampler != null:
		scenes.set_perf_sampler(_sampler)
	scenes.request(Route.puzzle(session))
	if not await _idle():
		_fail("puzzle route did not finish")
		return
	screen = (main.call(&"ui") as UIManager).get_top_screen() as CodingEditorScreen
	stage = scenes.get_current_content() as PuzzleStage
	if screen == null or stage == null or stage.get_controller() == null:
		_fail("puzzle screen/stage missing")
		return
	stage.get_camera_rig().skip_intro()
	_restore_display()
	_product_process = stage.is_processing() and screen.is_processing()    # ③ 제품 _process 그대로(끄지 않음 — CR-J1)
	if layout == "B":
		_make_layout_b()
	for i: int in range(3):
		await get_tree().process_frame
	if not await _settle_card():
		return
	if puzzle_mode == "run":
		_press_run()
	_ready_ok = true


## 실행기가 프레임마다(PerfSampler.frame() 뒤) 부른다. 실행기 _process가 트리에서 화면·PuzzleStage보다 먼저 돌므로, 여기서 본 VM 단계 수의 차이는
## 지난 프레임 제품 tick의 몫이다(PerfSampler.frame()이 닫은 지난 프레임의 vm_sim 구간과 같은 프레임)
func bench_animate(_t: float) -> void:
	if not _ready_ok:
		return
	if _sampler != null and not _registered and layout == "A":
		_registered = true
		_sampler.register_viewport("puzzle_board", screen.board_frame.get_board_viewport().get_viewport_rid())
	var c: ExecutionController = stage.get_controller()
	var vm: ProgramInterpreter = c.get(&"_vm") as ProgramInterpreter     # 읽기 전용 — 프레임당 VM 단계 수(기록)
	var now_steps: int = vm.get_steps_executed() if vm != null else 0
	var in_frame: int = now_steps - _last_steps if now_steps >= _last_steps else now_steps    # 다시 실행이면 새 VM(0부터)
	_last_steps = now_steps
	if _sampler != null and _sampler.is_measuring():
		_frames += 1
		_steps_per_frame.append(in_frame)
		var um: SubViewport.UpdateMode = screen.board_frame.get_update_mode()
		if um == SubViewport.UPDATE_ALWAYS or um == SubViewport.UPDATE_ONCE:
			_sv_updates += 1
	if layout == "B":
		_sync_b_camera()
	if puzzle_mode == "run" and _ended(c.get_state()):
		reruns += 1
		_press_run()
		_last_steps = 0


func bench_stats() -> Dictionary:
	var sorted: Array[int] = _steps_per_frame.duplicate()
	sorted.sort()
	var at_budget: int = 0
	var steps_total: int = 0
	var frames_with_steps: int = 0
	for s0: int in sorted:
		steps_total += s0
		frames_with_steps += 1 if s0 > 0 else 0
	var lim: ExecutionLimits = stage.get_controller().get(&"_limits") as ExecutionLimits if stage != null else null
	var budget: int = lim.frame_step_budget if lim != null else 200
	var cap_ms: float = lim.frame_time_cap_ms if lim != null else -1.0
	for s: int in sorted:
		if s >= budget:
			at_budget += 1
	var out: Dictionary = {"layout": layout, "layout_kind": "subviewport (product)" if layout == "A" else "fullscreen_3d (Mock — comparison only)",
			"puzzle_mode": puzzle_mode, "puzzle_program": puzzle_program, "stage_id": String(STAGE_ID),
			"program_nodes": Programs.node_count(Programs.busy_program() if puzzle_program == "busy" else Programs.worst_program()),
			"reruns": reruns, "frames_seen": _frames, "frame_step_budget": budget, "frame_time_cap_ms": cap_ms,
			"product_process": _product_process,
			"display_clock_ms": snappedf(float(screen.get(&"_display_ms")), 0.1) if screen != null else 0.0,
			"vm_steps_per_frame": {"p50": _pct(sorted, 0.5), "p95": _pct(sorted, 0.95), "max": sorted.back() if not sorted.is_empty() else 0,
				"frames_at_budget": at_budget, "total": steps_total, "frames_with_steps": frames_with_steps},
			"card": card, "card_open_at_ready": _card_open_at_ready, "card_blocks": _card_blocks, "card_close": _card_close,
			"seen_blocks_reset": _seen_reset,
			"failed": _failed}
	if stage != null and stage.get_controller() != null:
		var c: ExecutionController = stage.get_controller()
		var issues: Array = []
		for i: Variant in (c.get(&"_issues") as Array):
			if i is ValidationIssue:
				issues.append("%s:%s" % [(i as ValidationIssue).severity, (i as ValidationIssue).code])
		out["validation_issues"] = issues
		var vm: ProgramInterpreter = c.get(&"_vm") as ProgramInterpreter
		out["controller_state"] = String(ExecutionController.State.keys()[c.get_state()])
		out["vm_steps_this_run"] = vm.get_steps_executed() if vm != null else 0
		var rep: RunReport = c.get_last_report()
		out["last_run_ended_by"] = String(rep.ended_by) if rep != null else ""
		out["last_run_failure"] = String(rep.failure.code) if rep != null and rep.failure != null else ""
	if screen != null:
		out["subviewport_px"] = [screen.board_frame.get_render_size().x, screen.board_frame.get_render_size().y]
		out["board_rect"] = [screen.board_frame.size.x, screen.board_frame.size.y]
		out["subviewport_update_frames"] = _sv_updates
	if layout == "B":
		out["b_projection_check"] = _b_check
		out["subviewport_3d_disabled"] = true                  # B: SubViewport는 3D를 그리지 않는다(위 px는 빈 렌더 타깃 크기)
	return out


# ------------------------------------------------------------------------------------------------ 조립 도우미
## 편집 원본을 이 프로그램으로 — 편집 연산(EditOp.insert_node — 화면의 편집기와 같은 길, P3-H puzzle_screen_support.gd와 같은 방식)
static func set_program(session: StageSession, program: Dictionary) -> Result:
	var pm: ProgramModel = session.get_program()
	var parsed: Result = ProgramModel.from_dict(program)
	if not parsed.ok:
		return parsed
	var src: ProgramModel = parsed.value
	for old: ProgramNode in pm.get_main():
		pm.apply(EditOp.remove_node(old.node_id))
	# 같은 저장 루트로 다음 실행을 띄우면 StageManager가 지난 실행의 초안(변수 포함)을 되살린다 — 변수도 비우고 다시 선언한다(실행마다 같은 프로그램)
	for vd0: VariableDecl in pm.get_variables():
		var rv: Result = pm.apply(EditOp.remove_variable(vd0.variable_id))
		if not rv.ok:
			return rv
	# 변수 선언(편집 연산 declare_variable — 그림 이름 키 core.var.preset_*, 비어 있는 편집 원본이면 v1·v2… 순서로 생긴다)
	var labels: Array[String] = ["core.var.preset_a", "core.var.preset_b", "core.var.preset_c", "core.var.preset_d"]
	var k: int = 0
	for v: Variant in (program.get("variables", []) as Array):
		var vd: Dictionary = v
		var r0: Result = pm.apply(EditOp.declare_variable(labels[k % labels.size()], int(vd.get("initial", 0))))
		if not r0.ok:
			return r0
		k += 1
	var ids: Array[String] = []
	for vd1: VariableDecl in pm.get_variables():
		ids.append(vd1.variable_id)
	for v2: Variant in (program.get("variables", []) as Array):
		if not ids.has(String((v2 as Dictionary).get("variable_id", ""))):
			return Result.failure_code(&"bench_variable_mismatch", "declared %s, program needs %s" % [str(ids), str((v2 as Dictionary).get("variable_id"))])
	var i: int = 0
	for n: ProgramNode in src.get_main():
		var at := SlotAddress.new()
		at.parent_id = ""
		at.slot = &"main"
		at.index = i
		var r: Result = pm.apply(EditOp.insert_node(n.to_dict(), at))
		if not r.ok:
			return r
		i += 1
	return Result.success(pm)


## 이 스테이지 팔레트 블록을 저장 ui_state.seen_blocks에서 뺀다(벤치 저장 루트만 — MC-7) → 뺀 수
func _unsee_palette_blocks(session: StageSession) -> int:
	var palette: PaletteSpec = session.get_palette()
	var data: SaveData = services.save.get_data() if services != null and services.save != null else null
	if palette == null or data == null:
		return 0
	var raw: Variant = data.ui_state.get("seen_blocks", [])
	var seen: Array = (raw as Array).duplicate() if raw is Array else []
	var n: int = 0
	for block_id: StringName in palette.blocks:
		while seen.has(String(block_id)):
			seen.erase(String(block_id))
			n += 1
	if n > 0:
		data.ui_state["seen_blocks"] = seen
	return n


## 새 블록 카드: 뜨기를 기다리고(open · closed 모두 — card_open_at_ready), closed면 「알았어!」 단추로 닫은 뒤 겹창이 없어지기를 기다린다.
## 카드가 끝내 안 뜨면 기록만(closed = 이미 닫힌 화면). 닫았는데 남으면 실패(측정하지 않음)
func _settle_card() -> bool:
	var waited: int = 0
	while not is_instance_valid(screen.new_block_card) and waited < CARD_WAIT_FRAMES:
		await get_tree().process_frame
		waited += 1
	var shown: bool = is_instance_valid(screen.new_block_card)
	_card_blocks = screen.new_block_card.block_ids().size() if shown else 0
	_card_open_at_ready = shown
	if card != "closed" or not shown:
		_card_close = {"shown": shown, "frames_to_show": waited}
		return true
	var ok: Button = screen.new_block_card.ok_button()
	if ok == null:
		_fail("new block card has no ok button")
		return false
	ok.pressed.emit()                                     # 아이가 「알았어!」를 누른 것과 같은 길(NewBlockCard.close → closed → 편집기)
	var gone: int = 0
	while (is_instance_valid(screen.new_block_card) or screen.has_blocking_overlay()) and gone < CARD_WAIT_FRAMES:
		await get_tree().process_frame
		gone += 1
	_card_open_at_ready = is_instance_valid(screen.new_block_card)
	_card_close = {"shown": true, "frames_to_show": waited, "closed_by": "ok_button", "frames_to_close": gone,
			"overlay_after_close": screen.has_blocking_overlay()}
	if _card_open_at_ready:
		_fail("new block card did not close")
		return false
	return true


func _idle() -> bool:
	var t0: int = Time.get_ticks_msec()
	var scenes: SceneManager = main.call(&"scene_manager")
	while services.game.is_transitioning() or scenes.is_transitioning():
		await get_tree().process_frame
		if Time.get_ticks_msec() - t0 > IDLE_MAX_MS:
			return false
	for i: int in range(2):
		await get_tree().process_frame
	return true


func _restore_display() -> void:
	if _display.is_empty():
		return
	if DisplayServer.window_get_mode() != int(_display["mode"]):
		DisplayServer.window_set_mode(int(_display["mode"]))
	if int(_display["mode"]) == DisplayServer.WINDOW_MODE_WINDOWED and DisplayServer.window_get_size() != _display["size"]:
		DisplayServer.window_set_size(_display["size"])
	DisplayServer.window_set_vsync_mode(int(_display["vsync"]))
	Engine.max_fps = int(_display["max_fps"])


func _press_run() -> void:
	screen.control_bar.run_button.pressed.emit()


static func _ended(s: ExecutionController.State) -> bool:
	return s == ExecutionController.State.SUCCEEDED or s == ExecutionController.State.FAILED \
			or s == ExecutionController.State.STOPPED or s == ExecutionController.State.EXPLORED


func _fail(why: String) -> void:
	_failed = why
	print("BOKO_BENCH puzzle setup failed: %s" % why)


static func _pct(sorted: Array[int], p: float) -> int:
	if sorted.is_empty():
		return 0
	return sorted[clampi(ceili(p * sorted.size()) - 1, 0, sorted.size() - 1)]


# ------------------------------------------------------------------------------------------------ 방식 B(비교용 Mock)
func _make_layout_b() -> void:
	var frame: BoardFrame = screen.board_frame
	var sub: SubViewport = frame.get_board_viewport()
	# 투영 확인 준비(기록만): 바꾸기 전 A에서 보코가 보드 사각형 안 어디에 보이는가(SubViewport 투영 → 사각형 비율)
	var cam: Camera3D = stage.get_camera_rig().get_camera()
	var actor: Vector3 = stage.get_presenter().get_actor_view().global_position
	var sub_size: Vector2 = Vector2(sub.size)
	var r0: Rect2 = board_rect()
	var want: Vector2 = r0.position + cam.unproject_position(actor) / sub_size * r0.size
	# 루트 뷰포트가 퍼즐 World3D(SubViewport의 own_world_3d — PuzzleStage·조명·환경 그대로)를 그리게 하고, SubViewport는 3D를 그리지 않는다.
	# 루트의 옛 World3D는 참조를 쥐고 있는다 — 놓으면 바꾸는 도중 그 World3D가 먼저 풀려 엔진 오류 줄 "Parameter scenario is null"
	# (scenario_remove_viewport_visibility_mask — 4.7.2 실측)이 난다
	_old_root_world = get_viewport().find_world_3d()
	get_viewport().world_3d = sub.find_world_3d()
	sub.disable_3d = true                                  # 크기는 그대로(줄이면 보드 카메라가 정사각형에 맞춰 다시 물러나 B의 보드가 작아진다 — 실측)
	var tex: CanvasItem = frame.get_node_or_null(^"BoardTexture") as CanvasItem
	if tex != null:
		tex.visible = false
	frame.self_modulate = Color(1.0, 1.0, 1.0, 0.0)        # 보드 사각형 판(Panel 배경) 투명 — 위 표시는 그대로
	var bg: CanvasItem = screen.get_node_or_null(^"Background") as CanvasItem
	if bg != null:
		bg.visible = false
	_b_camera = Camera3D.new()
	_b_camera.name = "BenchFullscreenCameraMock"
	(main.call(&"content_root") as Node3D).add_child(_b_camera)
	_b_camera.make_current()
	_sync_b_camera()
	var got: Vector2 = _b_camera.unproject_position(actor)
	_b_check = {"actor_px_A_expected": [snappedf(want.x, 0.1), snappedf(want.y, 0.1)], "actor_px_B": [snappedf(got.x, 0.1), snappedf(got.y, 0.1)],
			"error_px": snappedf(want.distance_to(got), 0.1), "board_rect": [r0.position.x, r0.position.y, r0.size.x, r0.size.y],
			"root_visible": [get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y]}


## 보드 사각형 — 루트 뷰포트(캔버스 레이어 변환 포함) 좌표
func board_rect() -> Rect2:
	var frame: BoardFrame = screen.board_frame
	var xf: Transform2D = frame.get_global_transform_with_canvas()
	return Rect2(xf.origin, frame.size * xf.get_scale())


func _sync_b_camera() -> void:
	if _b_camera == null:
		return
	var cam: Camera3D = stage.get_camera_rig().get_camera()
	_b_camera.global_transform = cam.global_transform
	_b_camera.near = cam.near
	_b_camera.far = cam.far
	var vis: Rect2 = get_viewport().get_visible_rect()
	var r: Rect2 = board_rect()
	if r.size.y <= 0.0 or vis.size.y <= 0.0:
		return
	# 퍼즐 카메라(원근, 세로 시야 fov — KEEP_HEIGHT)가 보드 사각형 높이에 담던 각을 화면 높이로 늘리고, 시선(가운데)을 사각형 가운데로 옮긴다
	var size_b: float = 2.0 * cam.near * tan(deg_to_rad(cam.fov) * 0.5) * (vis.size.y / r.size.y)
	_b_camera.projection = Camera3D.PROJECTION_FRUSTUM
	_b_camera.size = size_b
	var c: Vector2 = r.get_center() - vis.get_center()
	_b_camera.frustum_offset = Vector2(-c.x, c.y) * (size_b / vis.size.y)
