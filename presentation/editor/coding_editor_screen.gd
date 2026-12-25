class_name CodingEditorScreen
extends Control
## 퍼즐 화면 `coding_editor`(UI_UX_SPEC §2.1 #4·§4·§6, WF-06, ARCHITECTURE §7.2, D-037 — P3-V 단계 3).
## 화면 계약(UIManager): setup(services, args) — args = {session}(ARCHITECTURE §5.14.3 PUZZLE 행). SceneManager는 퍼즐 3D(PuzzleStage)를
## get_3d_host()(= BoardFrame 안 BoardViewport, own_world_3d) 안에 인스턴스한다(§6.2).
## 배치(§4.2 — D-055 OD-13 "나란히"): 논리 너비 ≥ 1760 그리고 높이 ≥ 900 → Regular, 아니면 Compact. TopBar · BoardFrame(3D) · ProgramArea + Palette
##   (BlockEditor 한 칸 — P3-F) · ControlBar. 수치는 compute_layout()(§4.2 표의 식 그대로) — 화면 크기·UI 배율·글자 크기가 바뀌면 즉시 다시(애니메이션 없음).
##   비가림(REQ-UI-021): BoardFrame ∩ (ProgramArea ∪ Palette ∪ TopBar ∪ ControlBar) = ∅ 이 식에서 구조로 성립한다(UX-A08이 확인).
## 실행 연결(§5.13·§6): 버튼·편집기 의도 → ExecutionController(prepare → run/step/restart …) · 컨트롤러·디버거 신호 → 제어 바 상태 표(§6.1)·
##   블록 강조(세대 대조 — §6.2)·블록 실행 횟수·발자국(§6.3)·한 단계 정보(§6.4)·실패 패널(§6.8)·경고(§6.9)·둘러보기 배너. 컨트롤러는
##   session.get_controller()(P3-G가 bind_presenter로 만든다) 또는 bind_controller()(조립 P3-H)로 받는다 — 없으면 화면만 그린다.
## **조립(P3-H 단계 4)**: SceneManager는 화면을 먼저 만들고(replace) 그 3D 호스트에 PuzzleStage를 넣는다 — PuzzleStage.setup이
##   session.bind_presenter로 컨트롤러를 만들므로 화면 _ready 때는 아직 없다. 그래서 호스트(BoardViewport)에 PuzzleStage가 들어오는 순간
##   (child_entered_tree) 그 컨트롤러·세션 디버거로 bind_controller하고, 나가면 푼다. 검증은 한 길: 화면의 Run·Step 앞 prepare도
##   session.prepare()로 하고 그 결과는 세션 prepared 신호(일시정지 메뉴 「다시 실행」과 같은 길 — P3-G N-G05)로 검증 표시(§6.7)한다.
##   한 단계 정보는 오버레이·제어 바에 더해 편집기 BlockEditor.show_step_info(AR v0.9.8 — D-061 Q-F2)로 블록 옆 꼬리표·변수 값.
##   실행 일시정지 중계(메뉴·포커스)는 여기 없다 — PuzzleStage 한 곳(D-061).
## 단축키 F1·F5~F8(ControlBar — InputMap program_*)는 이 화면이 UI 맨 위일 때만. Esc = 일시정지(handle_back). 움직임 줄이기 = settings
##   accessibility.reduce_motion → 제어 바·오버레이·BoardFrame(SV-2)·카메라 소개(P3-C)가 따른다.
## (P3-J 단계 6) **월드 포트를 받지 않는다**(R-14 강화 — Queen D-065 C6-7): 목표 칩 = ExecutionDebugger.get_goal_status()(표현 기준 — C6-1),
##   박자·보코 칩 = 디버거 StepInfo, 구름 박자 파라미터 = StageSession.cloud_params(), 처음 보코 칸 = 스테이지 정의(actor.start).
##   IDLE(prepare·처음 자리로)이면 실행 표시를 모두 지우고(「살펴볼 것 n」·명령 수 포함 — R-α A2) 그동안은 디버거를 당겨 그리지 않는다.
##   해 보기 시작에도 같은 초기화(A4). 실행 시각화(D-065 이번 범위 — UI_UX_SPEC §6.2~§6.4): 강조는 보이는 단계마다 **최소 250 ms ÷ 배속**
##   (표시 전용 — VM은 기다리지 않는다: 강조 대기열은 [아직 못 보인 첫 단계, 마지막 단계] 둘까지) · 변수 띠는 실행 중·끝난 뒤에도 지금 값(C6-6) ·
##   단위 진행 "2/3"·반복 꼬리 "2/3"·"2번째"·"∞ 5번째"·고른 분기 ✔/✘(실행 기록 trace_appended → 편집기 표시 — 프레임마다 한 번 반영).
## (P8-E) 실행을 따라가는 표시(§5.6 · §6.2~§6.4): 다음 블록 = 컨트롤러 get_next_statement_id(멈춰 있고 강조가 따라잡았을 때만) · 부른 블록 = StepInfo.callers(도는 동안만) ·
##   판단 까닭 = 편집기 condition_reason_requested → 디버거 get_condition_explanation. 이 화면은 이어 주기만 하고 순서를 스스로 계산하지 않는다.
## 키보드(§5.11 Tab 순서 — R-β B1): 화면 루트가 Tab·Shift+Tab 사슬을 정한다(상단 바 → 팔레트 → 프로그램 → 제어 바 → 보드 위 단추·실패 패널 → 처음으로).
## 「모두 지우기」(REQ-UI-811 — C6-2): 편집기 ⋯ → 확인 대화 상자(UIManager confirm) → 편집기가 EditOp.composite 하나로 지운다(되돌리기 1칸).
## 성능 계측(CR-M1): args.perf_sampler가 있으면 프레임 반영 시간 = 스크립트 구간 editor(PERFORMANCE_PLAN §1.2).
## **(P4-R 단계 3) 퍼즐 위 P4**(PHASE4_STEP3_BRIEF §3.3):
##   · 안내 셋(아래 새 블록 카드·튜토리얼·한 단계 첫 말풍선)은 **본 기록(seen_blocks·seen_tips)만**으로 띄운다 — 섬 첫 진입 기록과 무관
##     (Q-R1 되돌림 — Queen D-086 · P4-FP RB-03).
##   · (P4-FP RB-01·02) 코치 마크 키보드: Tab 사슬 맨 앞 = 코치 [다음]·「건너뛰기」(구멍으로 막고 있으면 + 구멍 대상의 키보드 자리만) · Esc = 코치 닫기
##     (새 블록 카드 다음, 일시정지 앞) · 한 단계 첫 말풍선 「건너뛰기」 = 닫기. 카드·코치가 닫히면 초점을 팔레트(한 단계 말풍선은 한 단계 단추)로.
##   · 새 블록 카드(§5.9 · Q-P4-17): 화면이 트리에 들어온 뒤 팔레트 블록 중 저장 ui_state.seen_blocks에 없는 것 → NewBlockCard(이 화면 자식 — 모달) ·
##     닫으면 mark_seen(&"block") → 튜토리얼.
##   · 튜토리얼(§5.12 · Q-P4-5): 스테이지 tutorial[]이 있고 seen_tips에 "tutorial:<stage_id>"가 없으면 TutorialDirector + CoachOverlay(이 화면 자식 —
##     구멍 안 대상을 아이가 직접 누른다). 사건 = 블록 수 증가(block_added) · 실행 시작 · 실행 끝 · 성공. **Q-P4-16**: 실행 끝을 기다리는 단계면
##     그 실행이 실패로 끝나도 실패 패널을 띄우지 않는다. 대상 해석 = coach_target(§5.12 표 — CoachOverlay.TARGETS와 같은 이름).
##   · 한 단계 첫 코치 말풍선(§6.4 [P4]): 처음 한 단계로 멈추면 한 번 "한 단계를 누를 때마다…"(seen_tips "step_mode").
##   · 📜 미션 다시 보기: mission_panel {offer: null, mode: review, stage_id} — 실행 중이면 user 이유로 멈춘다(자동 재개 안 함 §6.13).
##   · 실행 끝 → 보상(§6.11): 성공 실행의 연출이 끝나면(run_finished) BANNER_SEC 뒤 GameManager가 RESULT면 reward {stage_id, audio} 모달.
##     지연 = 화면 자식 Timer `RewardDelay`(CR-I1-1 — 화면이 떠나면 함께 사라지고 teardown에서 멈춘다, 해제된 화면을 부르지 않는다).
##   · 두 모달 요청은 overlay_requested 신호로도 알린다(화면 표 등록은 P4-U — 등록 전에도 요청은 보인다, 시험).
##   · 편집기 소리(GAME_DESIGN §10.2): 3D 호스트의 PuzzleStage가 받은 셸 AudioManager로 EditorSfx(블록 집기·끼움·거절·빼기·숫자·되돌리기).
## **(P5-E2) 힌트 2·3단계 · 함께 풀기**(UI_UX_SPEC §6.10 "2·3단계 보조 표시 계약"·"함께 풀기" · ARCHITECTURE §7.2 P5 블록 · DATA_MODEL §7.8):
##   · 💡로 연 단계의 보조 표시 = **지금 단계의 필드만**(Q-S12): highlight_cells(칸 별빛 — 예전 그대로) · highlight_blocks → 팔레트 빛남
##     (PaletteView.set_hint_glow) · reveal_solution_prefix(3단계만, ≤ ⌊par.blocks/2⌋ — 화면도 한 번 더 자른다) → 첫 성공 기준 해답 main 앞 n개
##     유령(BlockEditor.show_ghosts — 누름 = 팔레트 탭 추가와 같은 Insert 1회). 힌트 카드를 닫으면(✕ · Esc) 모두 지운다 — 💡로 다시 열면 그 단계 표시를 다시.
##   · 함께 풀기 = 스테이지 solve_together.npc_id(데이터 — module_id를 쓰지 않는다, R-8)가 있을 때만. **실패 횟수 = 저장 시도 기록**(Q-S5):
##     progress.stages[id].attempts(첫 성공 전까지 — 평가 사슬이 run_concluded 안에서 이미 셌다, 앱을 다시 켜도 이어짐)가 TOGETHER_AFTER_FAILURES
##     이상인 종료 실패 직후 그 NPC(world.json name_key · appearance.body_color)가 권한다 — 한 세션에 한 번. 「같이 풀기」 = 아직 안 본 가장 낮은 단계를
##     바로 연다(아이가 고른 것) + 힌트 카드 머리 = 그 NPC + 그 뒤 실패 패널 💡 = 「다음 힌트」 · 마지막 단계까지 봤으면 together_last 줄 + ▶| 강조.
##     「혼자 할래」(·Esc) = 🤝 칩이 남는다(누르면 같이 풀기). **정답은 공개하지 않는다**(유령 상한 그대로 · 힌트를 자동으로 열지 않는다).

## §4.2 표(논리 px) — m 바깥 여백 · g 영역 사이 · T TopBar · B ControlBar · P Program 너비 식 · L Palette 너비 식
const LAYOUT: Dictionary = {
	"regular": {"m": 16, "g": 16, "T": 88, "B": 112, "p_ratio": 0.30, "p_min": 576, "p_max": 720, "l_ratio": 0.1417, "l_min": 272, "l_max": 320},
	"compact": {"m": 12, "g": 12, "T": 72, "B": 88, "p_ratio": 0.33, "p_min": 424, "p_max": 576, "l_ratio": 0.156, "l_min": 200, "l_max": 272},
}
const BLOCK_EDITOR_SCENE: String = "res://presentation/editor/block_editor.tscn"
const HINT_KEY_FIELD: String = "text_key"
## 강조 최소 표시(§6.2 — 1배속 250 ms, 0.5배속 500 ms, 2배속 125 ms). 표시 전용(CE "VM을 기다리게 하지 않는다")
const HIGHLIGHT_MIN_MS: float = 250.0
const CLOUD_TYPE: String = "timed_platform"
## 「모두 지우기」 확인 대화 상자 문장(WF-14 confirm — core.dialog.<id>.*)
## (P4-R) 화면이 띄워 달라고 한 모달(mission_panel · reward) — UIManager 표에 있으면 실제로 연다
signal overlay_requested(screen_id: StringName, args: Dictionary)
signal replay_finished(report: RunReport)   # (P6-ED N-ED-09) 다시 보여 주기가 끝남(목표 충족 · 실패 · 멈춤 — report.started_by = replay)

const COACH_SCENE: String = "res://presentation/ui/overlays/coach_overlay.tscn"
const NEW_BLOCK_SCENE: String = "res://presentation/editor/new_block_card.tscn"
const STEP_TIP_ID: StringName = &"step_mode"
const CLEAR_DIALOG: Dictionary = {"title_key": "core.dialog.clear_all.title", "body_key": "core.dialog.clear_all.body",
		"confirm_key": "core.dialog.clear_all.confirm", "cancel_key": "core.dialog.clear_all.cancel"}
## (P5-E2) 함께 풀기를 권하는 실패 횟수(저장 시도 기록 — DATA_MODEL §7.8 "3 = Core 상수", 데이터 필드 아님)
const TOGETHER_AFTER_FAILURES: int = 3
## 유령 블록을 보이는 힌트 단계(DATA_MODEL §7.8 reveal_solution_prefix — level 3만)
const GHOST_LEVEL: int = 3
## (P6-I0 CR-LG-4) 📖 배움 노트 — UIManager SCREENS(push) · 퍼즐에서 열면 블록 사전 탭 + 이 스테이지
const GUIDE_SCREEN: StringName = &"learning_guide"
const GUIDE_TAB: StringName = &"blocks"

var top_bar: TopBar = null
var board_frame: BoardFrame = null
var editor: BlockEditor = null
var control_bar: ControlBar = null

var _services: AppServices = null
var _session: StageSession = null
var _ui: UIManager = null
var _controller: ExecutionController = null
var _debugger: ExecutionDebugger = null
var _layout: Dictionary = {}
var _background: ColorRect = null
var _bands: Bands = null
var _reduce_motion: bool = false
var _state: ExecutionController.State = ExecutionController.State.IDLE
var _stepping_busy: bool = false
var _counter: int = 0
var _warnings: Array[FailureExplanation] = []
var _hints: Array[Dictionary] = []
var _hint_level: int = 0
var _top_view: bool = false
var _is_top: bool = true
var _ending_success: bool = false
var _program_empty: bool = true
var _shown_warning: FailureInfo = null   # 마지막으로 말풍선을 띄운 경고(StepInfo.last_warning — 같은 경고를 두 번 띄우지 않게)
var _run_view_dirty: bool = false        # 디버거·컨트롤러가 바뀜 → 다음 프레임에 한 번 반영(refresh_run_view)
var _highlight_pending: bool = false
var _hl_queue: PackedStringArray = PackedStringArray()   # 아직 보이지 않은 강조 — [첫 단계, 마지막 단계] 둘까지(§6.2 최소 표시)
var _hl_queue_cmd: Array[bool] = []      # 그 단계가 명령 단위인가(명령은 표현 동안 보이므로 최소 시간을 걸지 않는다)
var _hl_shown: String = ""
var _hl_shown_cmd: bool = false
var _last_step_cmd: bool = false         # 마지막 실행 기록(보이는 단계)이 명령 단위였나 — node_entered 직전에 trace_appended가 온다
var _hl_shown_at: float = -1.0           # 지금 강조를 보이기 시작한 표시 시각(_display_ms)
var _display_ms: float = 0.0             # 화면 표시 시계(프레임 delta 누적 — 표시 전용, step_run_view)
var _perf: PerfSampler = null
var _stage_node: PuzzleStage = null      # 호스트 안 PuzzleStage(들어오고 나갈 때 — 소개 중 매 프레임 그리기)
var _stage_dict: Dictionary = {}         # 스테이지 원본(설명 문장 이름 인수 — 엔티티 id → 종류, Q-L1)
var _live: bool = false
# (P4-R) 퍼즐 위 P4
var coach: CoachOverlay = null
var tutorial: TutorialDirector = null
var new_block_card: NewBlockCard = null
var sfx: EditorSfx = null
var _audio: AudioManager = null
var _guides_started: bool = false
var _last_block_count: int = 0
var _step_tip_open: bool = false
var _reward_generation: int = -1          # 보상을 이미 요청한 실행 세대(같은 실행에서 두 번 열지 않음)
## (P4-FP CR-I1-1 — Queen D-087) 성공 배너 → 보상 지연 = **화면 자식 Timer**(화면이 떠나면 함께 사라진다 — 예전 SceneTree 타이머는 화면이 해제된 뒤에도
## 1.2 s 동안 트리에 남아 누수 시험 LK-T02의 object_count를 흔들었다). 세대 = 그 성공 실행의 세대
var _reward_delay: Timer = null
var _reward_delay_gen: int = -1
## (P8-L BUG-0128 · 0129) 성공이 확정됐는데 그 보상 화면을 아직 못 봤다. **성공 하나 = 보상 화면 하나** — 이 동안의 실행 · 한 단계 · 해 보기 · 다시 실행은 보상부터 보인다
var _reward_due: bool = false
const REWARD_WAIT_SEC: float = 0.2    # 이 화면이 일시정지 메뉴 · 미션 패널에 덮여 있으면 이만큼씩 기다렸다가 다시 본다
var _replaying: bool = false          # (P6-ED N-ED-09) 다시 보여 주기 중
# (P5-E2) 함께 풀기(그 세션 — 스테이지를 열 때 처음으로)
var _together_offered: bool = false       # 이 세션에 권했다(한 번만)
var _together_on: bool = false            # 아이가 「같이 풀기」를 골랐다


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_session = args.get("session", null) as StageSession
	_perf = args.get("perf_sampler", null) as PerfSampler
	_build()
	if board_frame != null and services != null:
		board_frame.bind_services(services)
		editor.bind_services(services)
	_read_settings()
	_load_stage()


func _ready() -> void:
	_build()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _services != null and _services.events != null and not _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.connect(_on_settings_changed)
	apply_layout()
	if _controller == null and _session != null and _session.get_controller() != null:
		bind_controller(_session.get_controller(), _session.get_debugger())
	_refresh_bar()
	_update_shortcuts()
	if not _guides_started:
		_guides_started = true
		start_guides.call_deferred()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED or what == NOTIFICATION_THEME_CHANGED:
		if is_inside_tree():
			apply_layout()
	if (what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_ENTER_TREE) and _background != null:
		_bands.queue_redraw()
		_background.color = BlockView.pal(self, &"sky_bottom")     # (P6-ED 1b CR-AX-4) 바탕 = 색 묶음(고대비 = 흰색 — 오버레이 모서리와 같은 색)


## 퍼즐 3D를 품는 SubViewport(BoardFrame의 BoardViewport)
func get_3d_host() -> SubViewport:
	_build()
	return board_frame.get_board_viewport()


# ------------------------------------------------------------------ 배치(§4.2~§4.5)

## 논리 화면 크기 → 영역 사각형(§4.2 식): {mode, top_bar, board, program, palette, editor, control_bar}
static func compute_layout(view: Vector2) -> Dictionary:
	var regular: bool = view.x >= UiTokens.PUZZLE_REGULAR_MIN.x and view.y >= UiTokens.PUZZLE_REGULAR_MIN.y
	var mode: String = "regular" if regular else "compact"
	var t: Dictionary = LAYOUT[mode]
	var w: float = view.x
	var h: float = view.y
	var m: float = float(t["m"])
	var g: float = float(t["g"])
	var top: float = float(t["T"])
	var bar: float = float(t["B"])
	var p: float = clampf(roundf(float(t["p_ratio"]) * w), float(t["p_min"]), float(t["p_max"]))
	var l: float = clampf(roundf(float(t["l_ratio"]) * w), float(t["l_min"]), float(t["l_max"]))
	var v: float = maxf(0.0, w - 2.0 * m - 2.0 * g - p - l)      # 크기 0(트리에 붙기 전 첫 크기 알림)에서도 음수 사각형을 만들지 않는다
	var hh: float = maxf(0.0, h - top - bar - 2.0 * m)
	var board := Rect2(m, top + m, v, hh)
	var program := Rect2(m + v + g, top + m, p, hh)
	var palette := Rect2(m + v + g + p + g, top + m, l, hh)
	return {
		"mode": mode, "view": Rect2(Vector2.ZERO, view),
		"top_bar": Rect2(0.0, 0.0, w, top), "control_bar": Rect2(0.0, maxf(0.0, h - bar), w, bar),
		"board": board, "program": program, "palette": palette, "editor": program.merge(palette),
	}


## 지금 배치(시험·진단 — compute_layout(size)의 값)
func get_layout() -> Dictionary:
	return _layout.duplicate()


func get_layout_mode() -> String:
	return String(_layout.get("mode", "regular"))


func apply_layout() -> void:
	_build()
	_layout = compute_layout(size)
	var mode: String = _layout["mode"]
	_background.position = Vector2.ZERO
	_background.size = size
	_bands.size = size
	_bands.queue_redraw()
	top_bar.position = Vector2.ZERO
	top_bar.apply_layout(mode, size.x)
	var bar_rect: Rect2 = _layout["control_bar"]
	control_bar.position = bar_rect.position
	control_bar.apply_layout(mode, size.x)
	var board: Rect2 = _layout["board"]
	board_frame.position = board.position
	board_frame.size = board.size
	var ed: Rect2 = _layout["editor"]
	editor.position = ed.position                   # 편집기 안 두 열(P·L)은 편집기(P3-F)가 같은 §4.2 식으로 스스로 나눈다
	editor.size = ed.size
	board_frame.get_overlay().set_layout_mode(mode)


## 배치가 칸 안에 다 들어갔는가(제어 바·상단 바 글자 맞춤 · 오버레이 표시) — 문제 줄(빈 = 통과, UX-A03·A08 시험)
func layout_problems() -> PackedStringArray:
	var out := PackedStringArray()
	if not top_bar.is_layout_ok():
		out.append("TopBar: text or chips do not fit (%s)" % get_layout_mode())
	if not control_bar.is_layout_ok():
		out.append("ControlBar: a label does not fit or the status chip is too narrow (%s)" % get_layout_mode())
	out.append_array(board_frame.get_overlay().layout_problems())
	return out


# ------------------------------------------------------------------ 연결(실행 엔진 — §5.13·§6)

## 컨트롤러·디버거 연결(session이 이미 가졌으면 _ready에서 저절로 — 조립 P3-H는 bind_presenter 뒤 이것을 부른다)
func bind_controller(controller: ExecutionController, debugger: ExecutionDebugger) -> void:
	_unbind_controller()
	_controller = controller
	_debugger = debugger
	if _controller != null:
		_controller.state_changed.connect(_on_state_changed)
		_controller.node_entered.connect(_on_node_entered)
		_controller.run_started.connect(_on_run_started)
		_controller.run_concluded.connect(_on_run_concluded)
		_controller.run_finished.connect(_on_run_finished)
		_controller.exploration_goals_reached.connect(_on_exploration_goals)
		_controller.set_speed(control_bar.get_speed())
		_state = _controller.get_state()
	if _debugger != null:
		_debugger.trace_appended.connect(_on_trace_appended)
		# step_info_changed는 구독하지 않는다 — 구독하면 디버거가 VM 단계마다 StepInfo(월드 스냅숏 복사 포함)를 만든다(프레임당 최대
		# frame_step_budget번). 화면은 프레임마다 한 번 get_step_info()를 당겨 쓴다(refresh_run_view — ES-T09 화면 반응, P3-H N-H)
	if _session != null and not _session.prepared.is_connected(_on_prepared):
		_session.prepared.connect(_on_prepared)
	if editor != null and _controller != null:
		editor.set_locked(_controller.is_editing_locked())
	_refresh_bar()


func get_controller() -> ExecutionController:
	return _controller


## 한 단계 정보(§6.4): 상태 칩 2줄(진행 · 방금 일어난 일 또는 다음 박자 예고) + 보드 몫(보코 상태 칩·박자 칩)
func show_step_info(info: StepInfo) -> void:
	if info == null:
		return
	board_frame.get_overlay().show_step_info(info)
	_note_warning(info)
	var detail: String = rhythm_key(info)
	var args: Dictionary = {}
	if detail.is_empty() and not info.last_events.is_empty():
		var ev: SimulationEvent = _headline_event(info.last_events)
		if ev != null:
			detail = "core.ui.event." + String(ev.type)
	if detail.is_empty() and info.iteration_total > 0:
		detail = "core.ui.step.iteration"
		args = {"n": BlockEditor.round_of(info), "total": info.iteration_total}
	elif detail.is_empty() and info.call_stack.size() > 1:      # call_stack = ["main", 함수…] — main만이면 함수 안이 아니다
		detail = "core.ui.step.in_function"
	if _in_step_mode():
		control_bar.set_detail(detail, args)
		editor.show_step_info(info)             # 블록 옆 꼬리표(AR v0.9.8 — 한 단계일 때만). 변수 띠는 모드와 상관없이(C6-6 — refresh_run_view)
	elif _is_run_live():
		editor.show_step_info(null)             # (P8-E — 이전 결함) 「계속」으로 자동 실행에 들어가면 멈췄던 단계의 꼬리표("3번 중 1번째")가 낡은 채 남지 않게


## 다음 박자 예고 키(§6.15) — **바뀔 때만**(BUG-0106: 전에는 다음 박자 상태만 보고 이미 있는 구름에도 "구름이 생겨"라고 했다). 없던 구름이 생김 = next_appear ·
## 있던 구름이 사라져 다음 박자에 하나도 없음 = next_vanish("구름 없음"). 그대로이거나 구름마다 달라 한 줄로 말하면 틀리는 때 = ""(방금 일어난 일을 보인다 —
## 구름마다의 예고는 보드 구슬 · 점선이 한다)
static func rhythm_key(info: StepInfo) -> String:
	var appears: bool = false
	var vanishes: bool = false
	var any_next: bool = false
	for id: Variant in info.next_tick_cloud.keys():
		var now: bool = bool(info.tick_cloud.get(id, false))
		var next: bool = bool(info.next_tick_cloud[id])
		appears = appears or (next and not now)
		vanishes = vanishes or (now and not next)
		any_next = any_next or next
	if appears and not vanishes:
		return "core.ui.rhythm.next_appear"
	return "core.ui.rhythm.next_vanish" if vanishes and not any_next else ""


## 비종료 경고 "앗!"(§6.9): 명령 결과의 경고는 디버거 on_outcome → step_info_changed(StepInfo.last_warning)로 온다 — trace_appended는
## 명령 단위가 시작될 때(결과 전)라 경고를 아직 모른다(P3-H 조립에서 찾음). 같은 경고 객체는 다음 단계에도 남아 있으므로 새 객체일 때만 띄운다
func _note_warning(info: StepInfo) -> void:
	if info.last_warning == null:
		_shown_warning = null
		return
	if info.last_warning == _shown_warning or _debugger == null:
		return
	_shown_warning = info.last_warning
	var e: FailureExplanation = explain_failure(info.last_warning)
	_warnings.append(e)
	board_frame.get_overlay().show_warning(e)
	editor.add_warning(e.node_id)                             # (BUG-0118) 그 블록에도 노란 "!"(§6.9 표 "블록" 열)


## 한 단계 모드인가(멈춤 = 한 단계 사이 · 한 단계 실행 중 · 한 단계의 표현 대기)
func _in_step_mode() -> bool:
	return _state == ExecutionController.State.PAUSED or _state == ExecutionController.State.STEPPING \
			or (_state == ExecutionController.State.WAITING_PRESENTATION and _stepping_busy)


# ------------------------------------------------------------------ 내부: 조립

## (그림 다듬기 — D-193) 위 막대 · 제어 바 바탕 띠: 위 = 따뜻한 종이, 아래 = 한 단계 진한 하늘 — 단추가 놓인 자리가 가운데 작업 칸과 갈린다.
## 가운데 바탕(sky.bottom)은 그대로 둔다(보드 액자 모서리 색과 같아야 한다). 고대비 = 흰 띠 + 검정 줄
class Bands:
	extends Control
	var screen: CodingEditorScreen = null

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if screen == null or screen._layout.is_empty():
			return
		var hc: bool = BlockView.is_high_contrast(self)
		var px: float = float(UiTokens.HC_BORDER) if hc else 2.0
		var top: Rect2 = screen._layout["top_bar"]
		var bar: Rect2 = screen._layout["control_bar"]
		draw_rect(top, BlockView.pal(self, &"paper_warm"))
		draw_rect(Rect2(0.0, top.end.y - px, top.size.x, px), BlockView.pal(self, &"border"))
		draw_rect(bar, UiTokens.HC_PAPER if hc else UiTokens.BAR_BG)
		draw_rect(Rect2(0.0, bar.position.y, bar.size.x, px), BlockView.pal(self, &"border"))


func _build() -> void:
	if top_bar != null:
		return
	name = "CodingEditorScreen"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_background = ColorRect.new()
	_background.name = "Background"
	_background.color = UiTokens.SKY_BOTTOM
	_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_background)
	_bands = Bands.new()
	_bands.name = "Bands"
	_bands.screen = self
	add_child(_bands)
	board_frame = BoardFrame.new()
	add_child(board_frame)
	editor = _make_editor()
	editor.name = "BlockEditor"
	add_child(editor)
	top_bar = TopBar.new()
	add_child(top_bar)
	control_bar = ControlBar.new()
	add_child(control_bar)
	# 의도 신호
	top_bar.pause_pressed.connect(_on_pause)
	top_bar.mission_pressed.connect(_open_target.bind(&"mission_panel"))
	top_bar.guide_pressed.connect(_open_target.bind(GUIDE_SCREEN))
	control_bar.run_pressed.connect(_on_run_intent)
	control_bar.step_pressed.connect(_on_step)
	control_bar.stop_pressed.connect(_on_stop_intent)
	control_bar.reset_pressed.connect(_on_reset)
	control_bar.speed_changed.connect(_on_speed)
	control_bar.hint_pressed.connect(_on_hint)
	control_bar.warnings_pressed.connect(_on_warnings)
	var overlay: BoardOverlay = board_frame.get_overlay()
	overlay.hint_requested.connect(_on_hint)
	overlay.hint_more_requested.connect(_on_hint)
	overlay.try_step_requested.connect(_on_step)
	overlay.hint_closed.connect(_clear_hint_aids)                 # (P5-E2) 보조 표시 수명 = 힌트 카드가 열린 동안
	overlay.together_accepted.connect(_on_together_accepted)
	overlay.together_declined.connect(_on_together_declined)
	overlay.camera_top_toggled.connect(_on_camera_top)
	overlay.camera_rotate_requested.connect(_on_camera_rotate)
	overlay.result_skip_requested.connect(skip_to_reward)
	overlay.goals_missed.connect(top_bar.shake_goals)             # (P8-M — BUG-0132) 못 이룬 목표의 칩이 흔들린다
	overlay.set_projector(_project_cell)
	editor.run_requested.connect(_on_run_intent.bind(&"run"))
	editor.step_requested.connect(_on_step)
	editor.stop_requested.connect(_on_stop_intent.bind(&"stop"))
	editor.reset_requested.connect(_on_reset)
	editor.restart_requested.connect(_on_run_intent.bind(&"restart"))
	editor.instant_requested.connect(_on_instant)
	editor.program_changed.connect(_on_program_changed)
	editor.clear_requested.connect(_on_clear_requested)
	editor.condition_reason_requested.connect(_on_reason_requested)      # (P8-E ④)
	top_bar.set_targets_available(false, false)
	var host: SubViewport = board_frame.get_board_viewport()
	host.child_entered_tree.connect(_on_host_child_entered)
	host.child_exiting_tree.connect(_on_host_child_exiting)
	coach = _make_coach()
	add_child(coach)
	coach.set_skip_zones(_coach_skip_zones)              # (P4-I2 결함 D1) ⏭ 건너뛰기 안전 구역
	coach.set_focus_provider(_coach_focus_for)           # (P4-FP RB-01) 구멍 대상의 키보드 자리
	coach.set_bubble_zone(_coach_bubble_zone)            # (P4-FP RB-09) 대상 없는 말풍선 자리
	coach.next_pressed.connect(_on_coach_next)
	coach.skip_pressed.connect(_on_coach_skip)           # (P4-FP RB-02) 한 단계 첫 말풍선의 「건너뛰기」(튜토리얼은 TutorialDirector가 받는다)
	tutorial = TutorialDirector.new()
	add_child(tutorial)
	tutorial.finished.connect(_on_tutorial_finished)
	sfx = EditorSfx.new()
	add_child(sfx)
	sfx.bind(editor)
	_reward_delay = Timer.new()
	_reward_delay.name = "RewardDelay"
	_reward_delay.one_shot = true
	_reward_delay.timeout.connect(_on_reward_delay)
	add_child(_reward_delay)


## 블록 편집기(P3-F): 씬이 있으면 씬, 없으면 스크립트 노드
func _make_editor() -> BlockEditor:
	if ResourceLoader.exists(BLOCK_EDITOR_SCENE):
		var packed: PackedScene = load(BLOCK_EDITOR_SCENE) as PackedScene
		var node: BlockEditor = packed.instantiate() as BlockEditor if packed != null else null
		if node != null:
			return node
	return BlockEditor.new()


func _load_stage() -> void:
	var overlay: BoardOverlay = board_frame.get_overlay()
	overlay.reset_failure_streak()
	_together_offered = false                                     # (P5-E2) 함께 풀기·보조 표시 = 세션마다 처음으로
	_together_on = false
	overlay.reset_together()
	_clear_hint_aids()
	if _session == null or _session.stage == null:
		top_bar.set_stage("", "", [] as Array[Dictionary])
		_update_program_empty()
		return
	var st: StageDefinition = _session.stage
	var d: Dictionary = st.to_dict()
	_stage_dict = d
	var goals: Array[Dictionary] = []
	var goal_list: Variant = (st.goals as Dictionary).get("list", [])
	if goal_list is Array:
		for g: Variant in goal_list:
			if g is Dictionary:
				goals.append({"type": String((g as Dictionary).get("type", "")), "current": 0,
						"required": _goal_required(g as Dictionary, d),
						"item": String((g as Dictionary).get("item", "")),
						"label_key": String((g as Dictionary).get("label_key", "")) if (g as Dictionary).get("label_key", null) is String else "",
						"amount": int((g as Dictionary).get("amount", 0))})    # (P6-ED) Core 요약 resource_at_least 양(TopBar.summary_args_of)
	top_bar.set_stage(st.title_key, st.briefing_key, goals)
	top_bar.bind_stage(_services, st, overlay.show_goals)
	if _session.is_studio:
		top_bar.set_studio(_session.title_args, _services.studio == null or _services.studio.play_mode != StudioService.PLAY)
	_hints.clear()
	var hs: Variant = d.get("hints", [])
	if hs is Array:
		for hint: Variant in hs:
			if hint is Dictionary:
				_hints.append(hint as Dictionary)
	_hints.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("level", 0)) < int(b.get("level", 0)))
	_hint_level = _session.get_hint_level()
	control_bar.set_hint_dots(_hint_level, _hints.size())
	overlay.set_hint_preview_key(String(_hints[0].get(HINT_KEY_FIELD, "")) if not _hints.is_empty() else "")
	# 구름 발판 박자(§6.15): 칸 = 스테이지 정의, 파라미터 = 세션 cloud_params()(메커닉 기본값 + 배치 params — 시뮬레이션과 같은 대응).
	# 처음 보코 칸 = 스테이지 actor.start(월드 포트를 받지 않는다 — C6-7). 박자 = 0(처음 자리)
	var clouds: Array[Dictionary] = _cloud_beads(d, _session.cloud_params())
	var start: Variant = d.get("actor", {})
	if start is Dictionary and (start as Dictionary).get("start", null) is Dictionary:
		var cell: Variant = MsgCodec.cell_from_json(((start as Dictionary)["start"] as Dictionary).get("cell", null))
		if cell is Vector2i:
			overlay.set_actor_cell(cell as Vector2i)
	overlay.set_rhythm(not clouds.is_empty(), 0)
	overlay.set_cloud_beads(clouds)
	overlay.marks.set_links(link_marks_of(d))                     # (P5-I0) 스위치 → 받는 엔티티 연결(모양 — §6.17)
	var palette: PaletteSpec = _session.get_palette()
	var limits: ExecutionLimits = _session.get_limits()
	if palette != null and limits != null and _services != null:
		editor.bind(_session.get_program(), _services.blocks, palette, limits)
	_update_program_empty()


## (P5-I0 — Queen D-098 Q-C3-2 ① · UI_UX_SPEC §6.17) 스테이지 정의의 연결 — 엔티티 params.links(스위치가 보냄)마다 {from_id, from_cell, to_id, to_cell, to_type}.
## 받는 쪽이 보드에 없는 연결은 뺀다(검증기 STAGE_BAD_LINK가 막는 꼴 — 화면은 오류를 내지 않는다). 순서 = entities 순서 · links 순서
static func link_marks_of(stage: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var ents: Variant = stage.get("entities", [])
	if not (ents is Array):
		return out
	var cells: Dictionary = {}
	var types: Dictionary = {}
	for e: Variant in ents:
		if e is Dictionary:
			types[String((e as Dictionary).get("id", ""))] = String((e as Dictionary).get("type", ""))
			var c: Variant = MsgCodec.cell_from_json((e as Dictionary).get("cell", null))
			if c is Vector2i:
				cells[String((e as Dictionary).get("id", ""))] = c
	for e: Variant in ents:
		if not (e is Dictionary):
			continue
		var params: Variant = (e as Dictionary).get("params", null)
		if not (params is Dictionary) or not ((params as Dictionary).get("links", null) is Array):
			continue
		var from_id: String = String((e as Dictionary).get("id", ""))
		if not cells.has(from_id):
			continue
		for target: Variant in ((params as Dictionary)["links"] as Array):
			var to_id: String = String(target)
			if cells.has(to_id):
				out.append({"from_id": from_id, "from_cell": cells[from_id], "to_id": to_id, "to_cell": cells[to_id], "to_type": types[to_id]})
	return out


## 구름 발판마다 {id, cell, params}(박자 구슬·4상태 예고 — §6.15). params = StageSession.cloud_params()의 그 엔티티 값
static func _cloud_beads(stage: Dictionary, params_by_id: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var ents: Variant = stage.get("entities", [])
	if not (ents is Array):
		return out
	for e: Variant in ents:
		if not (e is Dictionary) or String((e as Dictionary).get("type", "")) != CLOUD_TYPE:
			continue
		var id: String = String((e as Dictionary).get("id", ""))
		var cell: Variant = MsgCodec.cell_from_json((e as Dictionary).get("cell", null))
		if cell is Vector2i and params_by_id.has(id):
			out.append({"id": id, "cell": cell, "params": params_by_id[id]})
	return out


## 목표 칩의 "필요한 수"(DATA_MODEL §7.5): 개수 목표는 파라미터·보드 오브젝트 수, 나머지는 1
static func _goal_required(goal: Dictionary, stage: Dictionary) -> int:
	match String(goal.get("type", "")):
		"collect_count":
			return maxi(1, int(goal.get("count", 1)))
		"resource_at_least":
			return maxi(1, int(goal.get("amount", 1)))
		"collect_all", "activate_all":
			var want: String = String(goal.get("entity_type", ""))
			var n: int = 0
			var ents: Variant = stage.get("entities", [])
			if ents is Array:
				for e: Variant in ents:
					if e is Dictionary and String((e as Dictionary).get("type", "")) == want:
						n += 1
			return maxi(1, n)
	return 1


func _read_settings() -> void:
	if _services == null or _services.settings == null:
		return
	var s: SettingsData = _services.settings.get_settings()
	_reduce_motion = bool(s.get_value("accessibility", "reduce_motion"))
	control_bar.set_reduce_motion(_reduce_motion)
	var overlay: BoardOverlay = board_frame.get_overlay()
	overlay.set_reduce_motion(_reduce_motion)
	overlay.set_camera_rotate_allowed(bool(s.get_value("gameplay", "allow_camera_rotate")))
	var speed: float = float(s.get_value("gameplay", "execution_speed"))
	control_bar.set_speed(speed)
	overlay.set_speed(control_bar.get_speed())


func _on_settings_changed(section: StringName) -> void:
	if section == &"accessibility" or section == &"gameplay":
		_read_settings()


func bind_ui(ui: UIManager) -> void:
	_ui = ui
	if not ui.screen_changed.is_connected(_on_ui_top_changed):
		ui.screen_changed.connect(_on_ui_top_changed)
	if not ui.theme_changed.is_connected(_on_theme_changed):
		ui.theme_changed.connect(_on_theme_changed)
	_refresh_targets()


## (P6-I0 CR-LG-4) 📜·📖 켜기: 목적지가 화면 표에 있을 때 · 📖은 편집 중만(UI_UX_SPEC §2.1 — 실행·한 단계 중 = 편집 잠김이면 비활성)
func _refresh_targets() -> void:
	if _ui == null:
		return
	var editing: bool = _controller == null or not _controller.is_editing_locked()
	var studio: bool = _session != null and _session.is_studio           # 그 자리의 단추 = 돌아가기(언제나 누를 수 있다)
	top_bar.set_targets_available(_ui.has_screen(&"mission_panel") or studio, _ui.has_screen(GUIDE_SCREEN) and editing)


func teardown() -> void:
	_reward_due = false
	if _reward_delay != null:
		_reward_delay.stop()                                           # (CR-I1-1) 떠나는 화면은 보상을 부르지 않는다
	_unbind_controller()
	if _ui != null:
		if _ui.screen_changed.is_connected(_on_ui_top_changed):
			_ui.screen_changed.disconnect(_on_ui_top_changed)
		if _ui.theme_changed.is_connected(_on_theme_changed):
			_ui.theme_changed.disconnect(_on_theme_changed)
	if _services != null and _services.events != null and _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.disconnect(_on_settings_changed)


## Esc(UI_UX_SPEC §2.3 — 맨 위 덮개부터): 새 블록 카드 → 코치 마크(튜토리얼 건너뛰기 · 한 단계 첫 말풍선 닫기 — P4-FP RB-01) → 미션 전문 팝오버 →
## 힌트 카드 닫기 → (P5-E2) 함께 풀기 권유 = 혼자 할래, 아니면 일시정지 메뉴
func handle_back() -> bool:
	if is_instance_valid(new_block_card):
		new_block_card.close()
		return true
	if tutorial.is_active():
		tutorial.skip()
		return true
	if _step_tip_open:
		_close_step_tip()
		return true
	var overlay: BoardOverlay = board_frame.get_overlay()
	if top_bar.close_briefing():                       # 미션 전문 팝오버(B18)
		return true
	if overlay.hint_card.visible:
		overlay.hide_hint()
		_clear_hint_aids()                                # (P5-E2) 빛남·유령도 카드와 함께
		return true
	if overlay.is_together_offer_shown():                 # (P5-E2) 함께 풀기 권유 = 「혼자 할래」(🤝 칩이 남는다)
		overlay.decline_together()
		return true
	_on_pause()
	return true


func _unbind_controller() -> void:
	if _controller != null:
		for pair: Array in [[_controller.state_changed, _on_state_changed], [_controller.node_entered, _on_node_entered],
				[_controller.run_started, _on_run_started], [_controller.run_concluded, _on_run_concluded],
				[_controller.run_finished, _on_run_finished], [_controller.exploration_goals_reached, _on_exploration_goals]]:
			var sig: Signal = pair[0]
			if sig.is_connected(pair[1] as Callable):
				sig.disconnect(pair[1] as Callable)
	if _debugger != null:
		if _debugger.trace_appended.is_connected(_on_trace_appended):
			_debugger.trace_appended.disconnect(_on_trace_appended)
		if _debugger.step_info_changed.is_connected(show_step_info):
			_debugger.step_info_changed.disconnect(show_step_info)
	_run_view_dirty = false
	_highlight_pending = false
	if _session != null and _session.prepared.is_connected(_on_prepared):
		_session.prepared.disconnect(_on_prepared)
	_controller = null
	_debugger = null


# ------------------------------------------------------------------ 내부: 의도 → 컨트롤러

## prepare(검증·보드 처음으로). 오류가 있으면 검증 표시(§6.7)하고 false. 언제나 session.prepare() 한 길 — 표시는 세션 prepared 신호
## (_on_prepared)가 한다(일시정지 메뉴 「다시 실행」과 같은 길). 세션 것이 아닌 컨트롤러는 준비하지 않는다(화면은 월드 포트를 받지 않는다 — C6-7)
func _prepare() -> bool:
	if _controller == null or _session == null or _session.get_controller() != _controller:
		return false
	return not ProgramValidator.has_errors(_session.prepare())


## 세션 prepare의 검증 결과(§6.7): 오류면 실행 버튼 흔들림·상태 칩·편집기 오류 표시, 아니면 지난 표시 지우기
func _on_prepared(issues: Array[ValidationIssue]) -> void:
	if ProgramValidator.has_errors(issues):
		_show_validation(issues)
	else:
		editor.show_issues([] as Array[ValidationIssue])


func _on_run_intent(intent: StringName) -> void:
	if _controller == null or _show_reward_first():
		return
	editor.program_area.end_follow_rest()              # (P8-E ⑦) 실행 · 계속 = 지금 블록을 따라가 보자
	if intent == &"continue":
		_controller.run()
		return
	if not _prepare():
		return
	if intent == &"restart":
		_controller.restart()
	else:
		_controller.run()


func _on_step() -> void:
	if _controller == null or _show_reward_first():
		return
	editor.program_area.end_follow_rest()              # (P8-E ⑦) 한 단계를 누름 = 이번 블록을 보여 줘
	match _controller.get_state():
		ExecutionController.State.RUNNING, ExecutionController.State.PAUSED, ExecutionController.State.WAITING_PRESENTATION:
			_controller.step()
		_:
			if _prepare():
				_controller.step()


func _on_stop_intent(_intent: StringName) -> void:
	if _controller != null:
		_controller.stop()                   # ENDING이면 컨트롤러가 연출 건너뛰기(EC-END2 — §6.1 결과 연출 행)


func _on_reset() -> void:
	if _controller != null:
		_controller.reset()
	board_frame.get_overlay().clear()
	_clear_run_marks()
	_show_reward_first()                         # (BUG-0129) 보드는 처음 자리로 — 받은 별은 지금 보인다


## 지난 실행 표시 지우기(편집기 강조·실행 번호·한 단계 꼬리표·변수 값·단위/반복/분기 표시) — 새 실행 시작·처음 자리로
func _clear_run_marks() -> void:
	_drop_highlight()
	editor.show_run_counts({})
	editor.show_step_info(null)
	editor.show_variable_values({})
	editor.clear_run_progress()


## 실행 표시를 처음으로(명령 수·경고 묶음·「살펴볼 것 n」·결과·보드 표시·편집기 표시) — 새 실행 시작·해 보기 시작(A4)·IDLE(A2)
func _reset_run_display() -> void:
	_counter = 0
	_warnings.clear()
	_shown_warning = null
	_ending_success = false
	control_bar.set_counter(0)
	control_bar.set_warning_count(0)
	board_frame.get_overlay().clear()
	editor.program_area.end_follow_rest()            # (BUG-0125) 새로 시작하는 모든 길(실행 · 해 보기 · 다시 보여 주기 · 일시정지 메뉴의 다시 실행) = 다시 따라간다
	_clear_run_marks()


## ▶ 해 보기(CE §11 IX-1): 해 보기는 실행 시작 신호를 내지 않으므로(N-E10) 여기서 먼저 지난 표시를 지운다(R-α A4 — "실행 중 · 2번째"·배너가 남지 않게)
func _on_instant(program: ProgramModel) -> void:
	if _controller == null or program == null or _show_reward_first():
		return
	_reset_run_display()
	var issues: Array[ValidationIssue] = _controller.instant_run(program)
	if ProgramValidator.has_errors(issues):
		_show_validation(issues)


func _on_speed(multiplier: float) -> void:
	if _controller != null:
		_controller.set_speed(multiplier)
	board_frame.get_overlay().set_speed(multiplier)
	if _services != null and _services.settings != null:
		_services.settings.set_value(&"gameplay", &"execution_speed", multiplier)


func _on_pause() -> void:
	if _services != null and _services.game != null:
		_services.game.set_overlay(GameState.Overlay.PAUSED, true)


func _open_target(screen_id: StringName) -> void:
	if screen_id == &"mission_panel":
		open_mission_review()
		return
	if _ui == null or not _ui.has_screen(screen_id):
		return
	if screen_id == GUIDE_SCREEN:
		# (P6-I0 CR-LG-4) 배움 노트 = SCREENS(push — 돌아오면 이 화면 그대로). 퍼즐에서 연 노트 = 이 스테이지(이야기 다시 보기 끔 — WF-13) · 편집 중만
		if _controller != null and _controller.is_editing_locked():
			return
		_ui.push(GUIDE_SCREEN, {"tab": GUIDE_TAB, "stage_id": _stage_id()})
		return
	_ui.open_modal(screen_id, {"session": _session})     # 실행 일시정지 중계는 PuzzleStage가 맡는다(P3-G — 두 곳에서 하지 않음)


## 📜 미션 다시 보기(WF-07 review — §6.13): 실행 중이면 user 이유로 멈춘다(닫아도 자동 재개 안 함 — 아이가 「계속」을 누른다)
func open_mission_review() -> void:
	if _session != null and _session.is_studio:                         # (0.4.0) 그 자리 = 「판 고치기」 · 「스튜디오로」. 하던 블록은 StudioService가 남긴다
		_services.game.leave_stage()
		return
	var args: Dictionary = {"offer": null, "mode": &"review", "stage_id": _stage_id()}
	overlay_requested.emit(&"mission_panel", args)
	if _ui == null or not _ui.has_screen(&"mission_panel"):
		return
	if _controller != null and (_state == ExecutionController.State.RUNNING or _state == ExecutionController.State.STEPPING):
		_controller.pause(&"user")
	_ui.open_modal(&"mission_panel", args)


## 💡 힌트(§6.10): 다음 단계 열기(세션이 단계를 기록 — hints_used_max_level). 더 없으면 지금 단계를 다시 보인다
func _on_hint() -> void:
	if _hints.is_empty():
		return
	var level: int = _hint_level
	if _session != null:
		var r: Result = _session.request_hint()
		if r.ok:
			level = _session.get_hint_level()
	if level <= 0:
		return
	_hint_level = level
	var hint: Dictionary = _hints[clampi(level, 1, _hints.size()) - 1]
	var cells: Array[Vector2i] = []
	var hc: Variant = hint.get("highlight_cells", [])
	if hc is Array:
		for c: Variant in hc:
			if c is Array and (c as Array).size() == 2:
				cells.append(Vector2i(int((c as Array)[0]), int((c as Array)[1])))
	board_frame.get_overlay().show_hint(level, _hints.size(), String(hint.get(HINT_KEY_FIELD, "")), cells)
	control_bar.set_hint_dots(level, _hints.size())
	control_bar.glow_hint(false)
	_show_hint_aids(hint, level)


# ------------------------------------------------------------------ (P5-E2) 힌트 2·3단계 보조 표시 · 함께 풀기

## 지금 연 단계의 보조 표시만(Q-S12 — 앞 단계 것은 지운다): highlight_blocks → 팔레트 빛남(팔레트에 있는 것만) · reveal_solution_prefix → 유령 띠
func _show_hint_aids(hint: Dictionary, level: int) -> void:
	var glow := PackedStringArray()
	var palette: PaletteSpec = _session.get_palette() if _session != null else null
	var hb: Variant = hint.get("highlight_blocks", [])
	if hb is Array:
		for b: Variant in (hb as Array):
			var id: String = String(b)
			if not id.is_empty() and not glow.has(id) and (palette == null or palette.has_block(StringName(id))):
				glow.append(id)
	editor.palette_view.set_hint_glow(glow)
	editor.show_ghosts(hint_ghosts(hint, level))


## 힌트 카드를 닫음(✕ · Esc) · 스테이지를 엶 — 빛남·유령을 지운다
func _clear_hint_aids() -> void:
	editor.palette_view.set_hint_glow(PackedStringArray())
	editor.clear_ghosts()


## 그 단계의 유령 목록(3단계 · n > 0일 때만): 첫 성공 기준 해답(expect.success — 없으면 첫 해답) main의 앞 n개(GhostStrip.prefix_of).
## n은 화면에서도 ⌊par.blocks / 2⌋로 자른다(정답 전체를 보이지 않는다 — REQ-PROG-018 · 원문 §8, 검증기 상한과 같은 값)
func hint_ghosts(hint: Dictionary, level: int) -> Array[Dictionary]:
	var none: Array[Dictionary] = []
	if level != GHOST_LEVEL or _session == null or _session.stage == null:
		return none
	var n: int = Ids.to_json_int(hint.get("reveal_solution_prefix", 0), 0)
	n = mini(n, floori(float(_session.stage.par_blocks()) / 2.0))
	if n <= 0:
		return none
	var sols: Array[Dictionary] = _session.stage.reference_solutions()
	var chosen: Dictionary = {}
	for sol: Dictionary in sols:
		var e: Variant = sol.get("expect", null)
		if e is Dictionary and bool((e as Dictionary).get("success", false)):
			chosen = sol
			break
	if chosen.is_empty() and not sols.is_empty():
		chosen = sols[0]
	var prog: Variant = chosen.get("program", {})
	var main: Variant = (prog as Dictionary).get("main", []) if prog is Dictionary else []
	return GhostStrip.prefix_of(main as Array if main is Array else [], n, _services.blocks if _services != null else null)


## 그 스테이지의 함께 풀기 NPC(solve_together.npc_id → WorldRegistry) — 없으면 null
func _together_npc() -> NpcDefinition:
	if _session == null or _session.stage == null or _services == null or _services.worlds == null:
		return null
	var id: StringName = _session.stage.solve_together_npc()
	return _services.worlds.get_npc(id) if id != &"" else null


static func _npc_color(npc: NpcDefinition) -> Color:
	var ap: Variant = npc.to_dict().get("appearance", null)
	return HintCard.body_color_of((ap as Dictionary).get("body_color", null) if ap is Dictionary else null)


## 함께 풀기 실패 횟수 = 저장 시도 기록(progress.stages[id].attempts — 첫 성공 전까지, 성공했으면 0). 앱을 다시 켜도 이어진다(Q-S5)
func together_failures() -> int:
	if _services == null or _services.save == null or _session == null or _session.stage == null:
		return 0
	var view: ProgressView = _services.save.get_progress_view()
	var sid: StringName = _session.stage.stage_id
	return 0 if view.is_stage_completed(sid) else view.get_stage_attempts(sid)


## 평가된 종료 실패 직후(실패 패널이 이미 떴다): 권유(세션에 한 번 — 실패 횟수 ≥ 3) · 같이 푸는 중이면 마지막 단계 줄
func _after_terminal_failure() -> void:
	var npc: NpcDefinition = _together_npc()
	if npc == null or _hints.is_empty():
		return
	var overlay: BoardOverlay = board_frame.get_overlay()
	overlay.set_together_npc(npc)
	if _together_on:
		if _hint_level >= _hints.size():
			overlay.show_together_last(npc.name_key, _npc_color(npc))
		return
	if _together_offered:
		overlay.show_together_chip(npc.name_key, _npc_color(npc))     # 권유는 세션에 한 번 — 거절·지나침 뒤에는 🤝 칩으로 언제든
		return
	if together_failures() < TOGETHER_AFTER_FAILURES:
		return
	_together_offered = true
	overlay.show_together_offer(npc.name_key, _npc_color(npc))


## 「🤝 같이 풀기」(권유 단추 · 칩): 아이가 고른 것 → 힌트 카드 머리 = 그 NPC, 💡 = 「다음 힌트」, 아직 안 본 가장 낮은 단계를 바로 연다
func _on_together_accepted() -> void:
	var npc: NpcDefinition = _together_npc()
	if npc == null:
		return
	_together_on = true
	_together_offered = true
	var overlay: BoardOverlay = board_frame.get_overlay()
	overlay.set_together_npc(npc)
	overlay.set_hint_presenter(npc.name_key, _npc_color(npc))
	overlay.set_together_active(true)
	_on_hint()
	if not _hints.is_empty() and _hint_level >= _hints.size():
		overlay.show_together_last(npc.name_key, _npc_color(npc))


func _on_together_declined() -> void:
	_together_offered = true


## 함께 풀기 상태(시험·진단): {offered, accepted}
func together_state() -> Dictionary:
	return {"offered": _together_offered, "accepted": _together_on}


## "⚠ 살펴볼 것 n"(§6.9): 묶은 경고를 보드 위 말풍선으로 차례로 다시 보인다(첫 경고부터). (BUG-0118) 그 블록과 칸도 함께 반짝인다 — 어느 블록이 어디서 그랬는지
func _on_warnings() -> void:
	if _warnings.is_empty():
		return
	var e: FailureExplanation = _warnings.pop_front()
	_warnings.push_back(e)
	board_frame.get_overlay().fold_failure()                 # 실패 패널이 보코 머리 위 말풍선과 그 칸을 덮는다 — 칩으로 접어 두면 다시 펼칠 수 있다
	board_frame.get_overlay().show_warning(e)                # 그 칸의 노란 테두리도 여기서(BUG-0133)
	editor.flash_warning(e.node_id)


func _on_camera_top(on: bool) -> void:
	_top_view = on
	var stage: PuzzleStage = _puzzle_stage()
	if stage == null:
		return
	var cam: CameraController = stage.get_camera_rig()
	var preset: StringName = &"top_down" if on else _stage_preset()
	cam.frame_board(preset, stage.get_presenter().get_board_view().get_board_size())
	board_frame.request_redraw()
	board_frame.get_overlay().marks.queue_redraw()        # 칸 표시 자리 = 새 시점(같은 길이면 set_path가 다시 그리지 않는다 — P3-J2)


func _on_camera_rotate(quarter_turns: int) -> void:
	var stage: PuzzleStage = _puzzle_stage()
	if stage != null:
		stage.get_camera_rig().rotate_board(quarter_turns)
		board_frame.request_redraw()
	board_frame.get_overlay().marks.queue_redraw()


func _stage_preset() -> StringName:
	if _session != null and _session.stage != null:
		var pres: Variant = _session.stage.to_dict().get("presentation", null)
		if pres is Dictionary and (pres as Dictionary).has("camera_preset"):
			return StringName(String((pres as Dictionary)["camera_preset"]))
	return CameraTuning.BOARD_DEFAULT_PRESET


func _on_program_changed() -> void:
	var n: int = editor.block_count()
	if n > _last_block_count:
		tutorial.notify(&"block_added")
	_last_block_count = n
	_update_program_empty()
	board_frame.get_overlay().fold_failure()         # 아이가 고치기 시작하면 실패 패널은 칩으로(§6.8)
	_refresh_bar()


func _update_program_empty() -> void:
	var empty: bool = true
	if _session != null and _session.get_program() != null and _services != null and _services.blocks != null:
		empty = _session.get_program().count_blocks(_services.blocks) == 0
	_program_empty = empty


# ------------------------------------------------------------------ 내부: 컨트롤러·디버거 신호 → 화면

func _on_state_changed(state: ExecutionController.State) -> void:
	_run_view_dirty = true
	if state == ExecutionController.State.IDLE:        # 보드가 처음 자리로(prepare·처음 자리로 — 일시정지 메뉴 포함): 지난 실행 표시를 지운다
		_reset_run_display()                           # 「살펴볼 것 n」·명령 수도(R-α A2)
		board_frame.get_overlay().set_tick(0)
		_update_goals()
	if state == ExecutionController.State.STEPPING:
		_stepping_busy = true
		_maybe_step_tip()
	elif state == ExecutionController.State.RUNNING or state == ExecutionController.State.PAUSED:
		_stepping_busy = false
	_state = state
	if editor != null:
		editor.set_locked(_controller != null and _controller.is_editing_locked())
	_refresh_bar()
	_refresh_targets()


func _refresh_bar() -> void:
	var ui_state: ControlBar.UiState = ControlBar.ui_state_of(_state, _stepping_busy)
	control_bar.show_state(ui_state, _program_empty, _ending_success)
	control_bar.set_counter(_counter)
	var running: bool = [ExecutionController.State.RUNNING, ExecutionController.State.STEPPING,
			ExecutionController.State.WAITING_PRESENTATION, ExecutionController.State.ENDING].has(_state)
	board_frame.set_render_state(&"suspended" if not _is_top else (&"running" if running else &"editing"))


## 현재 실행 중인 블록 강조(§6.2): 지금 세대가 아니면 버린다(CE §9.1 — 세대 대조는 화면 루트). 강조 대기열 = [아직 못 보인 첫 단계, 마지막 단계]
## — 한 프레임에 보이는 단계가 여럿이어도(명령 없는 판단 → 명령) 판단 블록이 최소 시간 동안 보이고, VM은 기다리지 않는다(뒤처진 중간 단계는 버림)
func _on_node_entered(node_id: String, generation: int) -> void:
	if _controller == null or generation != _controller.get_generation():
		return
	if _hl_queue.size() >= 2:
		_hl_queue[_hl_queue.size() - 1] = node_id
		_hl_queue_cmd[_hl_queue_cmd.size() - 1] = _last_step_cmd
	elif _hl_queue.is_empty() or _hl_queue[_hl_queue.size() - 1] != node_id:
		_hl_queue.append(node_id)
		_hl_queue_cmd.append(_last_step_cmd)
	_highlight_pending = true
	_run_view_dirty = true


func _process(delta: float) -> void:
	step_run_view(delta)


## 표시 한 프레임(_process 몫 — 결정적 시험은 트리 프레임 없이 이것을 부른다): 표시 시계를 delta초 흘리고 필요하면 반영(refresh_run_view).
## 퍼즐 시작 소개(카메라·반짝임) 동안은 BoardFrame이 매 프레임 그린다(SV-2 ① — R-β B22)
func step_run_view(delta: float) -> void:
	_display_ms += maxf(0.0, delta) * 1000.0
	var live: bool = is_instance_valid(_stage_node) and _stage_node.is_intro_playing()
	if live != _live:
		_live = live
		board_frame.set_live(live)
	if _run_view_dirty or _highlight_pending:
		if _perf != null:
			var t0: int = _perf.now_usec()
			refresh_run_view()
			_perf.add_script_usec(&"editor", _perf.now_usec() - t0)
		else:
			refresh_run_view()


## (P3-H) 실행 표시 반영 — 프레임마다 한 번(step_run_view): 블록 강조(대기열 — 최소 표시 시간) + 실행 표시(발자국·실행 번호·단위/반복/분기)
## + 한 단계 정보(디버거 get_step_info — 보코 칩·박자·경고 "앗!"·한 단계 줄·편집기 꼬리표) + 변수 띠(C6-6) + 목표 칩.
## IDLE(처음 자리)에서는 디버거를 당겨 그리지 않는다 — 처음 자리 = 지난 실행 표시 없음(R-α A2 불변식)
func refresh_run_view() -> void:
	if _highlight_pending:
		_advance_highlight()
	if _run_view_dirty:
		_run_view_dirty = false
		if _debugger != null and _state != ExecutionController.State.IDLE:
			var info: StepInfo = _debugger.get_step_info()
			board_frame.get_overlay().show_path(_debugger.get_path_cells())
			editor.show_run_counts(_debugger.get_block_run_counts())
			editor.show_variable_values(info.variables)
			editor.flush_run_progress()
			editor.show_callers(info.callers if _is_run_live() else PackedStringArray())      # (P8-E ⑤) 끝났으면 "실행 중"이 아니다
			show_step_info(info)
			if not editor.condition_reason_id().is_empty():                      # (P8-E ④) 열어 둔 까닭 = 그 블록의 마지막 판단
				editor.show_condition_reason(_debugger.get_condition_explanation(editor.condition_reason_id()))
		_update_goals()
	# (P8-E ②) 다음 블록 = 멈춰 있고 강조가 따라잡았을 때만(그 밖에는 컨트롤러가 "" — 아직 모르는 다음을 가리키지 않는다)
	editor.show_next_step(_controller.get_next_statement_id() if _controller != null and _hl_queue.is_empty() else "")


## 프로그램이 아직 도는 중인가(결과 연출 · 끝난 뒤 = 아니다)
func _is_run_live() -> bool:
	return _controller != null and _controller.is_editing_locked() and _state != ExecutionController.State.ENDING


## (P8-E ④) 판단 블록을 골랐다 — 이번 실행에서 판단한 적이 있으면 그 까닭(CE §9.3 문장 그대로)을 편집기가 보인다
func _on_reason_requested(statement_id: String) -> void:
	if _debugger != null and _state != ExecutionController.State.IDLE:
		editor.show_condition_reason(_debugger.get_condition_explanation(statement_id))


## 강조 대기열 한 칸 앞으로: 지금 강조가 **명령 없는 단계**이고 최소 시간(250 ms ÷ 배속)을 아직 못 채웠으면 기다리고, 아니면 다음 것을 보인다
## (명령 단계는 표현 동안 이미 보였다 — VM이 다음으로 갔으면 바로 넘긴다. 그래서 강조는 VM보다 최대 한 번의 최소 시간만 늦다).
## 한 단계 모드(누를 때마다 보이는 단계 하나)에서는 기다리지 않는다
func _advance_highlight() -> void:
	if _hl_queue.is_empty():
		_highlight_pending = false
		return
	var hold: float = HIGHLIGHT_MIN_MS / maxf(0.1, control_bar.get_speed())
	if not _hl_shown.is_empty() and not _hl_shown_cmd and not _in_step_mode() and _hl_shown_at >= 0.0 \
			and _display_ms - _hl_shown_at < hold:
		return                                              # 한 단계 모드는 누를 때마다 하나 — 기다리지 않는다
	_hl_shown = _hl_queue[0]
	_hl_shown_cmd = _hl_queue_cmd[0]
	_hl_queue.remove_at(0)
	_hl_queue_cmd.remove_at(0)
	_hl_shown_at = _display_ms
	editor.highlight(_hl_shown)
	_highlight_pending = not _hl_queue.is_empty()


## (BUG-0116) 실행 중 강조를 끝낸다 — 아직 못 보인 단계도 버린다(뒤늦은 강조가 실패한 블록에서 눈을 떼게 하지 않게)
func _drop_highlight() -> void:
	_hl_queue.clear()
	_hl_queue_cmd.clear()
	_highlight_pending = false
	_hl_shown = ""
	_hl_shown_cmd = false
	_hl_shown_at = -1.0
	editor.highlight("")


## 지금 강조된 블록(시험·진단 — "" = 없음)
func get_highlighted_node() -> String:
	return _hl_shown


## 상단 바 목표 칩 = 표현까지 끝난 상태의 목표 진행(ExecutionDebugger.get_goal_status() — C6-1. IDLE = 처음 보드 값,
## 해 보기는 갱신하지 않는다 — 칩은 실행 전 값). 화면은 월드 포트를 받지 않는다(C6-7)
func _update_goals() -> void:
	if _debugger == null:
		return
	for g: GoalStatus in _debugger.get_goal_status():
		if g != null:
			top_bar.set_goal_progress(g.goal_index, g.current, g.required)


func _on_run_started(_generation: int, _started_by: StringName) -> void:
	if _is_reward_pending():                              # (BUG-0129) 일시정지 메뉴의 「다시 실행」은 이 화면을 거치지 않고 컨트롤러를 바로 부른다
		_cancel_run_for_reward.call_deferred()             # 컨트롤러가 실행을 시작하는 중이다 — 첫 걸음을 떼기 전, 이 부름이 끝난 바로 뒤에 물린다
		return
	_reset_run_display()
	tutorial.notify(&"run_started")


func _on_trace_appended(entry: TraceEntry) -> void:
	if entry == null:
		return
	_run_view_dirty = true                               # 발자국·블록 실행 번호·한 단계 정보는 프레임마다 한 번(refresh_run_view)
	if entry.kind != &"sense" and entry.phase != &"expr":
		_last_step_cmd = entry.kind == &"command"          # 곧 올 node_entered의 종류(강조 최소 시간은 명령 없는 단계만)
	editor.note_run_step(entry)                          # 단위 진행·반복 꼬리·고른 분기(값만 적어 둠 — 그리기는 프레임마다 한 번)
	if entry.kind == &"command":
		_counter += 1
		control_bar.set_counter(_counter)                 # 경고 말풍선은 결과가 온 뒤 _note_warning(이 신호 때는 결과 전)


## 결과 확정(ENDING 진입 — §6.1 결과 연출): 종료 실패면 실패 패널·고리, 성공이면 배너. 경고 수는 "살펴볼 것" 칩(§6.9)
func _on_run_concluded(report: RunReport) -> void:
	if report == null:
		return
	# 즉시 실행(exploration)은 성공이 아니다(IX-R2 — 둘러보기 배너는 exploration_goals_reached). 종료 실패는 보통 실패와 같은 길(IX-R3·R6)
	_ending_success = not report.exploration and (report.ended_by == &"goals_met" or (report.ended_by == &"finished" and report.failure == null))
	var overlay: BoardOverlay = board_frame.get_overlay()
	if report.failure != null and report.failure.terminal and _debugger != null and not report.exploration and tutorial.suppresses_failure():
		pass                                      # Q-P4-16: 튜토리얼이 이 실행의 끝을 기다린다 — 실패 패널 대신 코치 마크가 다음을 안내한다
	elif report.failure != null and report.failure.terminal and _debugger != null:
		refresh_run_view()                                # 실행 번호 · 마지막 경고까지 그린 뒤에 실패를 얹는다(이 프레임의 표시는 아직 앞 명령)
		var why: FailureExplanation = explain_failure(report.failure)
		overlay.show_failure(why, not report.exploration)   # 해 보기 실패는 연속 실패에 세지 않음(R-α A5 — IX-4·IX-R2)
		if editor.show_failure(why):                      # (BUG-0116 — §6.8-2) 보드 · 블록 · 패널 세 곳에 동시에. 실행이 끝났으니 "지금 블록" 강조는 지운다
			_drop_highlight()
		_play_result(false)
		if not report.exploration:
			_after_terminal_failure()                     # (P5-E2) 함께 풀기 권유·마지막 단계 줄(평가 사슬이 시도를 이미 셌다 — 같은 run_concluded 안, 먼저 연결)
		var offer: int = 2
		if _services != null and _services.settings != null:
			offer = int(_services.settings.get_settings().get_value("gameplay", "offer_hints_after_failures"))
		control_bar.glow_hint(not report.exploration and not _hints.is_empty() and offer > 0 and overlay.get_failure_repeat() >= offer)
	elif _ending_success:
		_reward_due = _services != null and _services.game != null and _services.game.get_state() == GameState.Flow.RESULT
		refresh_run_view()                                # 말풍선은 보코 반대쪽 — 끝 칸을 먼저 알린다(이 프레임의 표시는 아직 앞 명령)
		show_success_line()
		_play_result(true)
		tutorial.notify(&"stage_succeeded")
	_refresh_bar()


## (P8-J — §6.11-3) 그 스테이지의 성공 말을 보인다(말이 없으면 "해냈어!" 배너 — BoardOverlay)
func show_success_line() -> void:
	var overlay: BoardOverlay = board_frame.get_overlay()
	var line: String = _session.stage.success_key if _session != null and _session.stage != null else ""
	var npc: NpcDefinition = success_speaker()
	if npc == null:
		overlay.show_success(line)
	else:
		overlay.show_success(line, npc.name_key, _npc_color(npc), npc)


## 성공 말을 하는 이(§6.11 "보코/NPC"): 그 스테이지 미션을 준 NPC. null = 보코 — 미션이 없거나, 말 속에 그 NPC 이름이 나올 때("바우가 엄지척" — 바우가
## 제 얘기를 남처럼 하게 된다)
func success_speaker() -> NpcDefinition:
	if _session == null or _session.stage == null or _services == null or _services.worlds == null:
		return null
	var mission: MissionDefinition = _services.worlds.get_mission_for_stage(_session.stage.stage_id)
	var npc: NpcDefinition = _services.worlds.get_npc(mission.npc_id) if mission != null else null
	return null if npc == null or mentions_name(tr(_session.stage.success_key), tr(npc.name_key)) else npc


## 문장에 그 이름이 낱말로 나오는가: 앞이 글자가 아니고, 뒤도 글자가 아니거나 한글 조사("바우가")일 때. 한 글자 이름("도")은 낱말이 똑같을 때만("않아도"가 아니게)
static func mentions_name(line: String, name_text: String) -> bool:
	var at: int = line.find(name_text) if not name_text.is_empty() else -1
	while at >= 0:
		var before: String = line.substr(at - 1, 1) if at > 0 else ""
		var after: String = line.substr(at + name_text.length(), 1)
		if not _is_letter(before) and (not _is_letter(after) or (name_text.length() > 1 and _is_hangul(after))):
			return true
		at = line.find(name_text, at + 1)
	return false


static func _is_letter(c: String) -> bool:
	return c.to_lower() != c.to_upper() or _is_hangul(c)


static func _is_hangul(c: String) -> bool:
	return not c.is_empty() and c.unicode_at(0) >= 0xAC00 and c.unicode_at(0) <= 0xD7A3


## (BUG-0111 — §6.14) 결과 소리: 실패 패널·성공 말풍선이 뜬 그때만(튜토리얼이 실패 패널을 숨긴 실행 · 둘러보기 성공 · 멈춤 = 소리 없음). 별 수 = 보코의 마지막
## 포즈가 쓰는 같은 값(평가가 이 신호보다 먼저 넣는다 — PuzzleStage)
func _play_result(success: bool) -> void:
	var stage: PuzzleStage = _puzzle_stage()
	if _audio != null and stage != null:
		_audio.play_result(success, stage.get_presenter().get_outcome_stars(), stage.get_presenter())


func _on_run_finished(report: RunReport) -> void:
	if report == null:
		return
	if report.started_by == ExecutionController.REPLAY:
		_replaying = false
		replay_finished.emit(report)                                    # (P6-ED) 보상 화면(CS)이 이어서 할 일
	control_bar.set_warning_count(report.warnings.size() if not report.exploration else 0)
	for w: FailureInfo in report.warnings:
		editor.add_warning(w.node_id)                                    # (BUG-0118) 한 프레임에 경고가 둘이어도 빠짐없이
	if not report.exploration:
		tutorial.notify(&"run_finished")
	var success: bool = not report.exploration and (report.ended_by == &"goals_met" or (report.ended_by == &"finished" and report.failure == null))
	if success and is_inside_tree() and _controller != null:
		_reward_delay_gen = _controller.get_generation()
		_reward_delay.start(UiTokens.BANNER_SEC)                       # §6.11 — 배너 1.2 s 뒤 보상(화면 자식 Timer — CR-I1-1)


## (P8-J — §6.11-3 "또는 아무 곳 클릭") 성공 말풍선이 떠 있을 때 보드를 누름: 남은 연출·1.2 s를 건너뛰고 보상을 바로 연다. 보상이 기다리지 않으면 아무것도 안 함
func skip_to_reward() -> void:
	if _controller != null and _ending_success and _controller.get_state() == ExecutionController.State.ENDING:
		_controller.stop()                                             # 연출 건너뛰기(EC-END2) → run_finished가 보상 지연을 건다
	if _reward_delay != null and not _reward_delay.is_stopped():
		_reward_delay.stop()
		_on_reward_delay()


## 보상을 열 때가 됐다. (BUG-0128) 이 화면이 겹창(일시정지 메뉴 · 미션 패널)에 덮여 있으면 풀릴 때까지 조금씩 기다린다 — 메뉴 위에 뜬 보상은 단추가 죽어 있고,
## 닫아도 결과가 남아 다음 실행이 앞 결과의 별을 보였다. (배움 노트는 push라 이 화면의 처리가 멈춘다 — Timer가 화면과 같은 process_mode를 따르므로 함께 기다린다)
func _on_reward_delay() -> void:
	if _is_covered():
		_reward_delay.start(REWARD_WAIT_SEC)
		return
	request_reward(_reward_delay_gen)


func _is_covered() -> bool:
	if _services != null and _services.game != null and (_services.game.has_overlay(GameState.Overlay.PAUSED) or _services.game.has_overlay(GameState.Overlay.SETTINGS)):
		return true
	return _ui != null and _ui.get_top_screen() != self


## 성공했는데 아직 보상을 못 봤는가(결과 연출 중 · 1.2 s 기다리는 동안 · 덮여서 기다리는 동안)
func _is_reward_pending() -> bool:
	return _reward_due and _services != null and _services.game != null and _services.game.get_state() == GameState.Flow.RESULT


## (BUG-0129) 보상이 기다리면 그것부터 보인다. true = 지금 누른 것은 하지 않는다(보상 화면의 「다시 하기」로 이어 간다)
func _show_reward_first() -> bool:
	if not _is_reward_pending():
		return false
	skip_to_reward()
	return true


func _cancel_run_for_reward() -> void:
	if _controller == null or not _is_reward_pending():
		return
	_controller.reset()                                                # 보드는 처음 자리로(고른 것은 "처음부터 다시"였다) — 블록은 그대로
	_show_reward_first()


## 보상 지연 Timer(시험·진단 — 화면 자식, 화면과 함께 해제)
func reward_delay_timer() -> Timer:
	return _reward_delay


## 보상 화면(§6.11·§6.12): GameManager가 RESULT(성공 평가 — T8)일 때만, 실행 세대마다 한 번. args = {stage_id, audio}
func request_reward(generation: int = -1) -> void:
	if _services == null or _services.game == null or _services.game.get_state() != GameState.Flow.RESULT:
		return
	if generation >= 0 and generation == _reward_generation:
		return
	_reward_generation = generation
	_reward_due = false
	var args: Dictionary = {"stage_id": _stage_id()}
	if _audio != null:
		args["audio"] = _audio
	var modal: StringName = &"reward"
	if _session != null and _session.is_studio:                         # (0.4.0 — ADR-0029) 풀어 보기 = 이름 카드 · 해 보기 = 별 카드
		modal = &"studio_name" if _services.studio != null and _services.studio.play_mode == StudioService.PROVE else &"studio_result"
	overlay_requested.emit(modal, args)
	if _ui != null and _ui.has_screen(modal):
		board_frame.get_overlay().dismiss_success()                     # 카드 뒤에 반쯤 가린 말이 남지 않게(§6.11-3)
		_ui.open_modal(modal, args)


func _on_exploration_goals(generation: int) -> void:
	if _controller != null and generation == _controller.get_generation():
		var rep: RunReport = _controller.get_last_report()           # (P6-ED) 다시 보여 주기 끝 = 다른 배너(길을 찾은 것이 아니다)
		var replay: bool = rep != null and rep.started_by == ExecutionController.REPLAY
		board_frame.get_overlay().show_banner(REPLAY_BANNER if replay else "core.ui.banner.explore", false)   # (1b Q-ED-1) 다시 보여 주기 = 색종이 없음


# ------------------------------------------------------------------ (P6-ED N-ED-09 — OD-15 c) 다시 보여 주기

const REPLAY_BANNER: String = "core.ui.success.header"     # UI_UX_SPEC §6.12 "🎬" 줄 — 보상 화면 없이 "해냈어!" 배너만

## 다시 보여 주기(OD-15 c — 보상 화면 🎬 단추가 부른다: P6-CS 몫): 지금 프로그램을 **처음 보드에서** 보통 빠르기로 다시 움직인다. 즉시 실행과 같은
## 평가 없는 길(ExecutionController.replay — exploration): 평가·보상·통계·시도 기록 없음 · 끝(목표 충족) = "해냈어!" 배너만(§6.12 — 보상 화면 없음).
## 실행·연출 중이거나 성공 배너 → 보상 사이(보상 지연)면 거절(false). 검증 오류면 보통 검증 표시 + false
func start_replay() -> bool:
	if _controller == null or _session == null or _session.get_program() == null:
		return false
	if _reward_delay != null and not _reward_delay.is_stopped():
		return false
	if _controller.is_editing_locked() or _controller.get_state() == ExecutionController.State.CLOSED:
		return false
	_reset_run_display()
	var issues: Array[ValidationIssue] = _controller.replay(_session.get_program())
	if ProgramValidator.has_errors(issues):
		_show_validation(issues)
		return false
	_replaying = _controller.get_state() == ExecutionController.State.RUNNING
	return _replaying


## 다시 보여 주기 중인가(끝 · 멈춤 · 처음으로에서 false)
func is_replaying() -> bool:
	return _replaying


## 실패·경고 설명(디버거 explain) — 이름 인수(item·npc·name)를 아이가 읽는 이름으로(Q-L1 — NameArgs, 화면이 그리기 전 한 곳)
func explain_failure(failure: FailureInfo) -> FailureExplanation:
	var e: FailureExplanation = _debugger.explain(failure)
	e.message_args = NameArgs.localize(e.message_args, _session.get_program() if _session != null else null, _stage_dict)
	return e


## 검증 실패(§6.7): 실행 버튼 흔들림 + 상태 칩 "아직 준비가 덜 됐어"(core.validate.cheer) + 편집기의 오류 테두리·첫 오류 말풍선(BlockEditor.show_issues — P3-F)
func _show_validation(issues: Array[ValidationIssue]) -> void:
	control_bar.shake_run()
	control_bar.show_status_key("core.validate.cheer")
	editor.show_issues(issues)


func _headline_event(events: Array[SimulationEvent]) -> SimulationEvent:
	# 아이에게 가장 뜻있는 일 하나(움직임·돌기보다 줍기·쓰기·막힘 — 뒤에서부터)
	var plain: Array[StringName] = [&"actor_moved", &"actor_turned", &"goal_progress", &"resource_changed"]
	for i: int in range(events.size() - 1, -1, -1):
		if not plain.has(events[i].type):
			return events[i]
	return events[events.size() - 1] if not events.is_empty() else null


# ------------------------------------------------------------------ 내부: UI 스택·테마·투영

func _on_ui_top_changed(_top_id: StringName) -> void:
	_is_top = _ui == null or _ui.get_top_screen() == self
	_update_shortcuts()
	_refresh_bar()


func _update_shortcuts() -> void:
	control_bar.set_shortcuts_active(_is_top and is_visible_in_tree() and not is_instance_valid(new_block_card))


func _on_theme_changed(_theme: Theme) -> void:
	if is_inside_tree():
		apply_layout.call_deferred()


## 3D 호스트에 PuzzleStage가 들어옴(SceneManager S5 — setup에서 세션 컨트롤러가 이미 만들어졌다) → 그 컨트롤러로 연결
func _on_host_child_entered(node: Node) -> void:
	if not (node is PuzzleStage):
		return
	_stage_node = node as PuzzleStage
	_audio = (node as PuzzleStage).get_audio()
	sfx.set_audio(_audio)
	_bind_fog((node as PuzzleStage).get_presenter())       # (P5-I0 CR-P1) 안개 칸 → 엔티티에 붙은 칸 표시 숨김
	if _session == null:
		return
	var c: ExecutionController = (node as PuzzleStage).get_controller()
	if c != null and c != _controller:
		bind_controller(c, _session.get_debugger())        # 속도 = 제어 바(= 설정 gameplay.execution_speed — bind_controller가 넣는다)


## PuzzleStage가 나감(S2 — 떠나기) → 그 컨트롤러 구독을 푼다(세션·컨트롤러 닫기는 GameManager — GM-4)
func _on_host_child_exiting(node: Node) -> void:
	if node is PuzzleStage:
		_unbind_fog((node as PuzzleStage).get_presenter())
	if node == _stage_node:
		_stage_node = null
	if node is PuzzleStage and (node as PuzzleStage).get_controller() == _controller and _controller != null:
		_unbind_controller()


## (P5-I0 CR-P1) 보드 안개 칸 → 보드 위 칸 표시(OverlayMarks.set_fog_cells — 엔티티에 붙은 구름 박자 구슬·예고만 숨김, UI_UX_SPEC §6.16).
## PuzzleStage는 호스트에 들어오기 전에 build가 끝나 첫 fog_changed는 이미 지나갔다 → 처음 값 = get_fog_hidden_cells()
func _bind_fog(presenter: BoardPresenter) -> void:
	if presenter == null:
		return
	var marks: OverlayMarks = board_frame.get_overlay().marks
	if not presenter.fog_changed.is_connected(marks.set_fog_cells):
		presenter.fog_changed.connect(marks.set_fog_cells)
	marks.set_fog_reveal(presenter.get_fog_reveal())
	marks.set_fog_cells(presenter.get_fog_hidden_cells())


func _unbind_fog(presenter: BoardPresenter) -> void:
	if presenter == null:
		return
	var marks: OverlayMarks = board_frame.get_overlay().marks
	if presenter.fog_changed.is_connected(marks.set_fog_cells):
		presenter.fog_changed.disconnect(marks.set_fog_cells)
	marks.set_fog_cells([] as Array[Vector2i])
	marks.set_fog_reveal([] as Array[StringName])


# ------------------------------------------------------------------ 「모두 지우기」(REQ-UI-811 — C6-2)

## 편집기 ⋯ → 「모두 지우기」: 확인 대화 상자(기본 = 그대로 두기). 확인하면 편집기가 EditOp.composite 하나로 지운다(되돌리기 1칸)
func _on_clear_requested() -> void:
	if _ui == null or not _ui.has_screen(&"confirm"):
		return
	var dialog: Control = _ui.open_modal(&"confirm", CLEAR_DIALOG)
	if dialog != null:
		dialog.connect(&"confirmed", _on_clear_confirmed)


func _on_clear_confirmed() -> void:
	editor.clear_program()
	editor.program_area.grab_focus()                    # (0.2.2 — RB-01) 키보드로 지웠으면 초점을 프로그램 영역에(⋯ 단추는 다시 만들어졌다)


# ------------------------------------------------------------------ 키보드 Tab 사슬(§5.11 — R-β B1)

## Tab·Shift+Tab 정지점 순서: 상단 바 → 팔레트 → ((P5-E2) "따라 넣기" 띠) → 프로그램 → ((0.2.2 — RB-01) 프로그램 머리줄 도구) → 제어 바 → 보드 위(카메라·실패 패널(함께 풀기 단추 포함)·칩·
## 🤝 칩·힌트 카드) → 처음으로.
## 보이고·누를 수 있는(비활성 아님) 것만. **(P4-FP RB-01) 코치 마크가 보이면 맨 앞 = [다음]·「건너뛰기」**, 구멍으로 바깥을 막고 있으면(마우스로도
## 구멍 대상만 누를 수 있다) 그 뒤는 구멍 대상의 키보드 자리 하나뿐(없으면 코치 단추만) — 말풍선만이면 평소 사슬이 뒤에 이어진다
func focus_chain() -> Array[Control]:
	var all: Array[Control] = []
	if coach != null and coach.is_showing():
		all.append_array(coach.keyboard_stops())
		if coach.is_dimming():
			var f: Control = coach.target_focus()
			if f != null:
				all.append(f)
			for a: Control in coach.pass_controls():          # 기다리는 사건의 단추(작은 구멍 — 예: 실행)
				var af: Control = _coach_focus_for(a)
				if af != null:
					all.append(af)
			return _usable(all)
	all.append_array(top_bar.focus_order())
	all.append(editor.palette_view)
	all.append(editor.ghost_strip())                     # (P5-E2) "따라 넣기" 띠 = 정지점 하나(보일 때만 — 프로그램 영역 안이라 그 앞에 둔다)
	all.append(editor.program_area)
	all.append_array(editor.header_tools())               # (Core 0.2.2 — RB-01) 머리줄 도구: 기록하기 · ↶ · ↷ · 「변수 만들기」 · ⋯(Enter = 누름)
	all.append_array(control_bar.focus_order())
	all.append_array(board_frame.get_overlay().focus_order())
	return _usable(all)


static func _usable(all: Array[Control]) -> Array[Control]:
	var out: Array[Control] = []
	for c: Control in all:
		if c != null and c.is_visible_in_tree() and c.focus_mode != Control.FOCUS_NONE \
				and not (c is BaseButton and (c as BaseButton).disabled) and not out.has(c):
			out.append(c)
	return out


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not (event as InputEventKey).pressed or not _is_top or not is_visible_in_tree():
		return
	var forward: bool = event.is_action_pressed(&"ui_focus_next", false, true)
	var backward: bool = event.is_action_pressed(&"ui_focus_prev", false, true)
	if not forward and not backward:
		return
	if editor.popover.visible or editor.picker.visible:
		return                                              # 팝오버·이름 고르기 안에서는 그쪽 규칙
	var chain: Array[Control] = focus_chain()
	if chain.is_empty():
		return
	var owner_c: Control = get_viewport().gui_get_focus_owner()
	var at: int = -1
	if owner_c != null:
		at = chain.find(owner_c)                          # (0.2.2) 정지점 자신 먼저 — 머리줄 도구는 프로그램 영역 안에 있다(조상으로 먼저 잡으면 제자리)
		for i: int in range(chain.size()):
			if at >= 0:
				break
			if chain[i].is_ancestor_of(owner_c):
				at = i
		if at < 0 and not is_ancestor_of(owner_c):
			return                                          # 이 화면 밖(모달 등)의 초점
	var next: int = 0
	if at < 0:
		next = 0 if forward else chain.size() - 1
	else:
		next = (at + (1 if forward else -1) + chain.size()) % chain.size()
	chain[next].grab_focus()
	get_viewport().set_input_as_handled()


func _puzzle_stage() -> PuzzleStage:
	var host: SubViewport = board_frame.get_board_viewport()
	for c: Node in host.get_children():
		if c is PuzzleStage:
			return c as PuzzleStage
	return null


## 칸 → BoardOverlay 로컬 좌표(보드 카메라 unproject → SubViewport 픽셀 → BoardFrame 비율 — ARCHITECTURE §7.2). 못 구하면 null
func _project_cell(cell: Vector2i) -> Variant:
	var stage: PuzzleStage = _puzzle_stage()
	if stage == null or not stage.is_inside_tree():
		return null
	var cam: Camera3D = stage.get_camera_rig().get_camera()
	var view: BoardView = stage.get_presenter().get_board_view()
	if cam == null or view == null or not cam.is_inside_tree():
		return null
	var world: Vector3 = view.to_global(view.cell_top(cell))
	if cam.is_position_behind(world):
		return null
	var px: Vector2 = cam.unproject_position(world)
	var vp: Vector2 = Vector2(board_frame.get_board_viewport().size)
	if vp.x <= 0.0 or vp.y <= 0.0:
		return null
	return px / vp * board_frame.get_overlay().size


# ------------------------------------------------------------------ (P4-R 단계 3) 새 블록 카드 · 튜토리얼 · 한 단계 첫 말풍선

func _make_coach() -> CoachOverlay:
	var c: CoachOverlay = null
	if ResourceLoader.exists(COACH_SCENE):
		var packed: PackedScene = load(COACH_SCENE) as PackedScene
		c = packed.instantiate() as CoachOverlay if packed != null else null
	if c == null:
		c = CoachOverlay.new()
	c.setup(_services, {"stage_id": _stage_id()})
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c


## (P4-I2 결함 D1) 코치 ⏭ 건너뛰기의 안전 구역(화면 좌표 = 코치 좌표 — 코치는 화면 전체를 덮는다), 선호 순:
## ① 팔레트 머리 띠(타일 목록 위 — WF-08 "오른쪽 위", Compact에서도 프로그램 영역 머리줄 ↶↷와 떨어진다) ② 보드 위 띠(카메라 단추 열 왼쪽 —
## 대상이 팔레트 쪽이라 ①이 구멍에 닿을 때). 구역 안에는 누를 것이 없다 — 코치가 그 안에서 구멍과 떨어진 자리를 고른다(coach_overlay.gd)
func _coach_skip_zones() -> Array[Rect2]:
	var gap: float = CoachOverlay.SKIP_CLEAR
	var origin: Vector2 = get_global_rect().position
	var pal: Rect2 = editor.palette_view.get_global_rect()
	pal.position -= origin
	var left: float = editor.program_area.get_global_rect().end.x - origin.x      # 프로그램 영역 오른쪽 끝(머리줄 ↷는 그 안쪽 12 — 간격 ≥ 12)
	var board: Rect2 = _layout.get("board", Rect2())
	var cam: Rect2 = board_frame.get_overlay().camera_top_button.get_global_rect()
	cam.position -= origin
	return [Rect2(left, pal.position.y, pal.end.x - left, editor.palette_view.scroll_rect().position.y - gap),
			Rect2(board.position, Vector2(cam.position.x - gap - board.position.x, cam.end.y - board.position.y))]


## (P4-FP RB-09) 대상 없는 코치 말풍선 구역(화면 좌표 = 코치 좌표): 편집기 열(프로그램 + 팔레트)의 오른쪽 아래 — 보드(보코 길)를 덮지 않고 프로그램
## 영역 가운데(실행 강조)도 가리지 않는다(첫 실행 동안 보이는 s01 t4 — P3 B2 "실행 중 정보 안 보임" 꼴을 피한다). 제어 바(실행·멈춤)는 구역 밖
func _coach_bubble_zone() -> Rect2:
	return _layout.get("editor", Rect2(Vector2.ZERO, size))


## (P4-FP RB-01) 코치 구멍 대상의 키보드 초점 자리: 팔레트 타일 → 그 타일을 고른 팔레트(Enter = 넣기 §5.11) · 팔레트 · 프로그램 영역 안 → 프로그램 영역 ·
## 초점을 받는 단추(실행·한 단계 …) → 그 단추. 그 밖(보드·블록 수 칩 등) = null(코치는 「건너뛰기」에 초점)
func _coach_focus_for(target: Control) -> Control:
	if target == null or not is_instance_valid(target):
		return null
	var pal: PaletteView = editor.palette_view
	if target == pal:
		return pal
	if pal.is_ancestor_of(target):
		var i: int = pal.tiles.find(target)
		if i >= 0 and pal.keyboard_index != i:
			pal.keyboard_index = i
			pal.move_keyboard(0)                      # 고른 타일 표시·보이게 넘기기(같은 자리)
		return pal
	if target == editor.program_area or editor.program_area.is_ancestor_of(target):
		return editor.program_area
	if target is BaseButton and target.focus_mode != Control.FOCUS_NONE:
		return target
	return null


func _stage_id() -> StringName:
	return _session.stage.stage_id if _session != null and _session.stage != null else &""


## 이 스테이지에서 처음 보는 블록(팔레트 순서 — 저장 ui_state.seen_blocks에 없는 것)
func unseen_blocks() -> PackedStringArray:
	var out := PackedStringArray()
	if _session == null or _services == null or _services.save == null:
		return out
	var palette: PaletteSpec = _session.get_palette()
	if palette == null:
		return out
	var seen: Variant = _services.save.get_progress_view().get_ui_state().get("seen_blocks", [])
	for block_id: StringName in palette.blocks:
		var id: String = String(block_id)
		if not out.has(id) and not (seen is Array and (seen as Array).has(id)):
			out.append(id)
	return out


## 안내(새 블록 카드·튜토리얼·한 단계 첫 말풍선)를 띄울 수 있는가: 스테이지 세션과 저장 문서가 있으면 — **무엇을 띄울지는 본 기록만**
## (ui_state.seen_blocks · seen_tips — 아래 unseen_blocks·_tip_seen). **Q-R1 되돌림(Queen D-086 · RB-03)**: 섬 첫 진입 기록(first_entered_at)과 무관 —
## 월드맵 📋로 허브를 거치지 않고 처음 들어온 섬의 퍼즐에도 안내가 뜬다. 안내를 보지 않아야 하는 시험은 본 기록을 준비한다(시험 셸 기본 저장은 그대로)
func guides_allowed() -> bool:
	return _session != null and _session.stage != null and not _session.is_studio and _services != null and _services.save != null \
			and _services.save.get_data() != null                 # (0.4.0) 스튜디오에서는 안내도 본 기록도 없음 — 섬에서 처음 만나게


## 화면이 트리에 들어온 뒤 한 번(_ready → 다음 틀): 새 블록 카드 → (닫으면) 튜토리얼
func start_guides() -> void:
	if not guides_allowed():
		return
	_last_block_count = editor.block_count()
	var fresh: PackedStringArray = unseen_blocks()
	if not fresh.is_empty():
		_open_new_block_card(fresh)
		return
	start_tutorial()


func _open_new_block_card(block_ids: PackedStringArray) -> void:
	var card: NewBlockCard = null
	if ResourceLoader.exists(NEW_BLOCK_SCENE):
		var packed: PackedScene = load(NEW_BLOCK_SCENE) as PackedScene
		card = packed.instantiate() as NewBlockCard if packed != null else null
	if card == null:
		card = NewBlockCard.new()
	card.setup(_services, {"block_id": block_ids[0], "block_ids": Array(block_ids), "stage_id": _stage_id()})
	card.closed.connect(_on_new_block_closed)
	new_block_card = card
	add_child(card)
	_update_shortcuts()


func _on_new_block_closed(ids: PackedStringArray) -> void:
	var from: Dictionary = new_block_card.preview_rects() if is_instance_valid(new_block_card) else {}
	new_block_card = null
	editor.welcome_blocks(ids, from, _reduce_motion)     # (P6-ED N-ED-07) "새것" 별 · 팔레트로 날아가기(움직임 줄이기 = 별만)
	_update_shortcuts()
	start_tutorial()
	_keep_focus(editor.palette_view)                     # (RB-01) 카드 「알았어!」에 있던 초점이 사라졌으면(튜토리얼이 초점을 주지 않았으면) 팔레트로


## (RB-01) 초점이 없거나(닫혀 사라진 단추에 있었음) 숨은 코치 안이면 fallback으로 — 키보드만 쓰는 아이가 길을 잃지 않게
func _keep_focus(fallback: Control) -> void:
	if not is_inside_tree() or fallback == null or not fallback.is_visible_in_tree():
		return
	var f: Control = get_viewport().gui_get_focus_owner()
	if f == null or (coach.is_ancestor_of(f) and not coach.is_showing()):
		fallback.grab_focus()


## 스테이지 tutorial[]이 있고 아직 안 봤으면 시작(한 번만 — GAME_DESIGN §8.3 ①). 시작했으면 true
func start_tutorial() -> bool:
	if not guides_allowed() or tutorial.is_active():
		return false
	var steps: Array[Dictionary] = _session.stage.tutorial_steps()
	if steps.is_empty() or _tip_seen(TutorialDirector.seen_id(_stage_id())):
		return false
	coach.set_reduce_motion(_reduce_motion)
	return tutorial.start(steps, coach, coach_target, _mark_tutorial_cells)


func _on_tutorial_finished(_skipped: bool) -> void:
	if _services != null and _services.progression != null:
		_services.progression.mark_seen(&"tip", TutorialDirector.seen_id(_stage_id()))
	_keep_focus(editor.palette_view)


func _mark_tutorial_cells(cells: Array[Vector2i]) -> void:
	board_frame.get_overlay().marks.set_hint_cells(cells)


func _tip_seen(id: StringName) -> bool:
	if _services == null or _services.save == null:
		return false
	var tips: Variant = _services.save.get_progress_view().get_ui_state().get("seen_tips", [])
	return tips is Array and (tips as Array).has(String(id))


## 한 단계 첫 코치 말풍선(§6.4 [P4] — 처음 한 번, 튜토리얼 중이 아닐 때): 제어 바 한 단계 단추 둘레 + [다음]
func _maybe_step_tip() -> void:
	if not guides_allowed() or tutorial.is_active() or _step_tip_open or _tip_seen(STEP_TIP_ID):
		return
	_step_tip_open = true
	coach.set_reduce_motion(_reduce_motion)
	coach.show_step("core.editor.coach.step_first", control_bar.step_button, true, func() -> Control: return control_bar.step_button)
	if _services != null and _services.progression != null:
		_services.progression.mark_seen(&"tip", STEP_TIP_ID)


func _on_coach_next() -> void:
	if _step_tip_open and not tutorial.is_active():
		_close_step_tip()


## (P4-FP RB-02) 「⏭ 건너뛰기」: 튜토리얼이면 TutorialDirector가 받는다(start 때 연결), 한 단계 첫 말풍선이면 [다음]과 같게 닫는다
func _on_coach_skip() -> void:
	if _step_tip_open and not tutorial.is_active():
		_close_step_tip()


## 한 단계 첫 말풍선 닫기(기록은 띄울 때 남겼다) — 초점은 한 단계 단추로(키보드로 이어서 한 단계)
func _close_step_tip() -> void:
	_step_tip_open = false
	coach.hide_coach()
	_keep_focus(control_bar.step_button)


## (P6-F1 BUG-0076) 화면 계약 선택 메서드 — 이 화면이 자식으로 띄운 겹창(새 블록 카드 · 코치 말풍선 — 튜토리얼·한 단계 첫 말풍선)이 떠 있나.
## UIManager.is_overlay_open이 묻는다(쉬어 가기 카드는 이것이 닫힐 때까지 미룸 — R-β RB-02)
func has_blocking_overlay() -> bool:
	return is_instance_valid(new_block_card) or (coach != null and is_instance_valid(coach) and coach.is_showing())


func is_step_tip_open() -> bool:
	return _step_tip_open


## 코치 마크 대상(UI_UX_SPEC §5.12 표 — CoachOverlay.TARGETS와 같은 이름). 모르는 값·화면에 없는 대상 = null(말풍선만)
func coach_target(target: String) -> Control:
	var parts: PackedStringArray = target.split(":")
	var head: String = parts[0]
	var arg: String = parts[1] if parts.size() > 1 else ""
	var area: ProgramAreaView = editor.program_area
	match head:
		"palette":
			return editor.palette_view
		"palette_block":
			# (Core 0.2.1 — CD-3 기존 결함) 넘김 영역 밖 타일이면 보이게 넘긴 뒤 돌려준다 — 전에는 구멍이 팔레트 밖 자리(제어 바 💡 위)에 뚫렸다(W2 s01 t3)
			var tile: Control = editor.palette_tile(StringName(arg))
			editor.palette_view.reveal_tile(tile)
			return tile
		"program_area":
			return area
		"program_start":
			return area.start_tile
		"program_end":
			return area.end_tile
		"insert_cursor":
			return area.cursor
		"program_node", "param_chip":
			return editor.block_head(arg)
		"block_counter":
			return area.counter
		"undo_button":
			return area.undo_button
		"trash":
			return area.trash
		"run_button":
			return control_bar.run_button
		"step_button":
			return control_bar.step_button
		"stop_button":
			return control_bar.stop_button
		"reset_button":
			return control_bar.reset_button
		"speed_toggle":
			return control_bar.speed_button
		"hint_button":
			return control_bar.hint_button
		"mission_button":
			return top_bar.mission_button
		"guide_button":
			return top_bar.guide_button
		"goal_chips":
			return top_bar.get_node_or_null(^"GoalChips") as Control
		"pause_button":
			return top_bar.pause_button
		"board", "board_actor":
			return board_frame
		"camera_buttons":
			return board_frame.get_overlay().camera_top_button
	return null
