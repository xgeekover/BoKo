class_name BlockEditor
extends Control
## 블록 편집기(P3-F — ARCHITECTURE §7.2 표현 경계 · UI_UX_SPEC §5 · CODING_ENGINE §3). 프로그램 영역(가운데 열)과 팔레트(오른쪽 끝 열)를
## **나란히** 둔다(D-055 OD-13 · §4.1). 편집은 모두 ProgramModel 편집 API(EditOp — CE §3.2)로만 하고 규칙을 다시 만들지 않는다:
##   어디에 놓을 수 있나 = ProgramModel.drop_targets(끌기 시작 때 한 번) · 가장 가까운 자리 = DropResolver(§5.3 수치) ·
##   탭 자리 = ProgramModel.tap_target(ED-CUR3) · 커서 = get_cursor/set_cursor(ED-CUR) · 블록 수 = count_blocks(registry) ·
##   팔레트 = BlockRegistry.build_palette(CE §2.6) · 되돌리기 = undo/redo(ED-U).
## 끌어다 놓기와 눌러서 넣기는 **같은 연산**(insert_node — §5.2, REQ-BLOCK-002). 놓을 수 없는 곳에 놓으면 연산을 만들지 않고 블록이
## 제자리로 돌아간다(ED-R2 — 떠 있는 블록 없음). 실행은 직접 부르지 않고 의도 신호만 낸다 — 화면 루트(CodingEditorScreen)가
## ExecutionController로 중계한다(REQ-BLOCK-040, §5.13). 시그니처 = ARCHITECTURE §7.2(Queen D-057 CR-10).
## 만들기: `BlockEditor.new()`(씬 없이 코드로 조립 — 화면이 사각형을 준다). 크기에 따라 Regular/Compact(§4.2 — 논리 너비 ≥ 1760 그리고
## 높이 ≥ 900이면 Regular)를 스스로 고르고 팔레트 너비 L(§4.2 표)을 정한다.

## (P3-J 단계 6) 실행 표시: 변수 띠 = show_variable_values(C6-6 — 실행 중·끝난 뒤에도 지금 값, IDLE에서 처음 값) · 한 단계 꼬리표는 한 단계 전용
##   (오른쪽 자리가 모자라면 그 블록 머리 **아래에 틈을 열어** 놓는다 — 다른 블록 머리·시작·제목을 가리지 않음, R-β B3) · 단위 진행 "2/3"·반복 꼬리
##   "2/3"·"2번째"·"∞ 5번째"·고른 분기 ✔/✘(note_run_step → flush_run_progress, UI_UX_SPEC §6.3) · 레일 번호는 설정 gameplay.show_step_numbers가
##   끄면 채운 점(B20). ⋯ → 「모두 지우기」(clear_requested → 화면이 확인 → clear_program: EditOp.composite 하나 — 되돌리기 1칸, C6-2).
##   기록하기 중 ▶ 해 보기 = 넣은 블록 그대로 실행(넣은 블록이 강조 — R-α A6).

## (P8-E — UI_UX_SPEC §5.6 · §6.2~§6.4) 실행을 따라가는 표시: ② 다음 블록 = show_next_step(점선 + "다음" · 판단 블록이면 "다음: 확인하기") · ③ 고르지 않은 몸통 =
##   note_run_step의 판단 기록(40 % · 고대비 빗금) · ④ 판단 까닭 = 블록을 고르면(누름 · ↑↓) condition_reason_requested → 화면 → show_condition_reason ·
##   ⑤ show_callers("⤵ 함수 실행 중") · ⑥ show_variable_values가 블록 · 알약의 "= 6"도 · ⑦ 자동 넘김 쉬기 = ProgramAreaView. 모두 값이 바뀔 때만 그린다.
##   **겹칠 때 차례**: 한 블록에 문장 꼬리표는 하나(눌러 연 까닭 > 한 단계 꼬리표 · 부르기 블록의 "함수 안이야"는 ⑤가 대신) · ②는 머리 위 왼쪽, ⑤ · ⑥은 머리 아래
##   오른쪽, 문장 꼬리표는 그 아래 — 서로 자리를 나눠 글을 가리지 않는다. 다시 실행 · 처음 자리로 · 고치기 = 모두 지움.

## (Core 0.2.1 — CD-2 기존 결함 · Queen D-101) **칩 = 탭 삽입 대상**: 숫자 칩을 고르면(누름 = 말풍선이 열림 · 키보드 Enter = 선택 블록의 첫 칩,
##   말풍선 안 Tab·Shift+Tab = 같은 문장의 다음·앞 칩) 삽입 커서가 그 입력 자리(`input:<이름>` — 미리 채운 value_number 칩이면 그 식 자리)로 간다
##   (CODING_ENGINE ED-CUR3 "커서가 가리키는 식 칸" · UI_UX_SPEC §5.2 "커서가 ◇·숫자 칸에 있을 때"). 그때 팔레트 값 블록을 누르면(키보드 Enter)
##   그 자리에 들어간다 — 끌기와 같은 insert_node(새 편집 연산 없음). 말풍선 = 안내 한 줄(그 자리에 넣을 값 블록이 팔레트에 있을 때) · 팔레트 누름은
##   말풍선을 닫고 그대로 타일로 간다. 힌트 3단계 유령의 식(칩 자리·식 칸)도 같은 길(유령 into → 커서 → 탭 추가).
## (Core 0.2.2 — Queen D-103 ③ · RA-03·RB-07 0.2.1이 만든 동작 변화 정리) **칩 삽입 대상은 그 칩이 "골라진 동안"만**: 칩을 열 때 그 전 커서를 기억하고
##   (_chip_prev), 값 블록을 넣지 않고 말풍선을 닫으면(Esc·Enter·프로그램 영역 다른 곳 누름) 커서는 그 자리로 돌아간다. 말풍선이 열린 채(또는 팔레트로
##   옮겨 간 동안 — _chip_armed: 팔레트 누름·말풍선 안 Shift+Tab) 값 블록 = 칩 자리 · 문장 블록 = 돌아간 자리에. 팔레트를 떠나면(초점·다른 곳 누름) 끝.
## (0.2.2 — RB-01) 프로그램 영역 머리줄 도구(기록하기·↶·↷·「변수 만들기」·⋯) = 화면 Tab 사슬의 정지점(header_tools — 프로그램 영역 다음) · Enter = 누름 ·
##   ⋯ 메뉴는 키보드로 열면 「모두 지우기」에 초점. (0.2.2 — RB-02) Enter = 선택 블록의 칩 차례 첫 칩(칸에 든 알약의 칩까지 — 칩이 없고 ◇ 칸에 알약만
##   있으면 그 알약 선택) · 말풍선·이름 고르기 안 Delete = 그 칩이 붙은 알약 빼기. (0.2.2 — RB-06) 칩을 고르면(누름·키) 그 칩이 넘김 칸 안에 보이게 넘긴다
##   (세로·가로) · 블록을 넣은 뒤에도 그 블록.
## 편집 → 초안 저장 디바운스(StageManager — UI_UX_SPEC §5.13)
signal program_changed()
signal run_requested()
signal step_requested()
signal stop_requested()
signal reset_requested()
signal restart_requested()
## "▶ 해 보기"(즉시 실행 — 블록 하나로 만든 프로그램, CODING_ENGINE IX-1)
signal instant_requested(program: ProgramModel)
## "● 기록하기" 토글(CODING_ENGINE §11.4)
signal record_toggled(enabled: bool)
## ⋯ → 「모두 지우기」를 고름(확인 대화 상자는 화면 루트 — UIManager. 확인되면 clear_program)
signal clear_requested()
## (P4-R) 편집기 소리 신호(GAME_DESIGN §10.2 — 화면의 EditorSfx가 소리 키로 바꾼다): pick 집기 · snap 끼움(탭 추가 포함) · reject 놓을 수 없음·한도 ·
## delete 빼기 · param 숫자 바꾸기 · undo 되돌리기·다시하기. 시각 반응이 언제나 함께 있다(소리 없이도 안다 — REQ-UI-806)
signal sfx_cue(kind: StringName)
## (P5-E2 — ARCHITECTURE §7.2 P5 블록 · UI_UX_SPEC §6.10 3단계) 차례인 유령 하나가 실제 블록으로 들어감(팔레트 탭 추가와 같은 Insert 1회 — ↶ 한 번에 되돌림)
signal ghost_placed(index: int)

## (P8-E ④ — UI_UX_SPEC §6.3) 실행 중 · 끝난 뒤 판단 블록(또는 그 안 조건 알약)을 골랐다 — 화면이 디버거의 마지막 판단을 show_condition_reason으로 돌려준다
signal condition_reason_requested(statement_id: String)

const REGULAR_MIN := Vector2(1760.0, 900.0)
const FLY_SEC: float = 0.25          # 탭 추가 — 팔레트에서 커서 자리까지 날아감(§5.2)
const RETURN_SEC: float = 0.2        # 놓을 곳이 없으면 제자리로(§5.3)
const SHRINK_SEC: float = 0.2        # 지우기 "뿅"(§5.7)
const SNAP_SEC: float = 0.08         # 끼워지는 움직임(§5.2)
const FLASH_SEC: float = 0.2         # 움직임 줄이기 = 자리만 반짝(§7.7)
const BUBBLE_SEC: float = 2.5
const LIMIT_CODES: Array[StringName] = [&"block_limit", &"max_blocks", &"function_limit"]
## core.editor.drop.<code> 문장이 있는 코드(CE §3.4 DT-1~8 + function_limit·bad_slot — coding.json, P3-E). 그 밖 연산 실패는 _refusal_key가 고른다
const DROP_CODES: Array[StringName] = [&"wrong_context", &"type_mismatch", &"too_deep", &"too_many_nodes", &"block_limit", &"max_blocks",
		&"into_itself", &"recursive_call", &"locked", &"edit_locked", &"function_limit", &"bad_slot"]
const WRAPPERS: Array[StringName] = [&"repeat_times", &"repeat_until", &"repeat_forever", &"if", &"if_else"]
## (0.2.1 — CD-2) 칩 말풍선 안내 한 줄(그 칩 자리에 넣을 수 있는 값 블록이 팔레트에 있을 때)
const CHIP_HINT_KEY: String = "core.editor.chip.tap_value"
## 탭으로 칩 자리에 넣는 값 블록 유형(숫자 value_number는 칩과 같아 안내에서 뺀다)
const CHIP_VALUE_TYPES: Array[StringName] = [&"value", &"operator"]

var program_area: ProgramAreaView = null
var palette_view: PaletteView = null
var popover: ParamPopover = null
var picker: NamePicker = null
var _program: ProgramModel = null
var _registry: BlockRegistry = null
var _palette: PaletteSpec = null
var _limits: ExecutionLimits = null
var _services: AppServices = null
var _m: BlockView.Metrics = BlockView.Metrics.of(false)
var _ctx: BlockView.Ctx = null
var _items: Array[PaletteItem] = []
var _locked: bool = false
var _reduce_motion: bool = false
var _record: bool = false
var _selected_id: String = ""
var _highlight_id: String = ""
var _run_counts: Dictionary = {}
# (P3-J2 — Queen D-067 K-Q3) 지난 _apply_marks가 그림에 반영한 값 — 다음 반영은 바뀐 머리·레일 목록만 다시 그린다
var _marks_ctx: BlockView.Ctx = null       # 반영한 블록 나무(다시 만들면 전체 반영)
var _marks_sel: String = ""
var _marks_hl: String = ""
var _marks_counts: Dictionary = {}
var _marks_numbers: bool = true
var _columns: HBoxContainer = null
var _layer: Control = null           # 끄는 유령·미리 보기·말풍선·도구 띠(맨 위)
var _toolbar: GridContainer = null
var _tools: Dictionary = {}          # action → Button
var _try: BlockView.Part = null
var _try_target: Variant = null      # PaletteItem 또는 node_id(String)
var _wrap_menu: PanelContainer = null
var _bubble: PanelContainer = null
var _bubble_text: LocText = null
var _bubble_button: Button = null
var _bubble_action: StringName = &""
var _bubble_t: float = 0.0
var _last_notice: String = ""
var _marker: DropMarker = null
var _press: Dictionary = {}
var _drag: Dictionary = {}
var _drag_geometry: Dictionary = {}   # 후보 key → {kind, rect, rail_x}(끌기 시작 때 배치, 이 노드 좌표)
var _cursor_dirty: int = 0
var _popover_session: int = 0
var _chip_open: Dictionary = {}       # (0.2.1 — CD-2) 지금 연 칩 {node_id, param, role} — Tab 차례·다시 만든 뒤 닫을지
var _chip_prev: SlotAddress = null    # (0.2.2 — D-103 ③) 칩을 열기 전 커서(null = 칩 고르기 중 아님) — 값 블록 없이 닫으면 여기로
var _chip_armed: bool = false         # (0.2.2 — D-103 ③) 말풍선은 닫혔지만 칩이 대상(팔레트로 옮겨 간 동안 — 누름·Shift+Tab)
var _chip_keep: bool = false          # (0.2.2) 다음 말풍선·이름 고르기 closed는 편집기가 직접 닫은 것(칩 사이 이동·팔레트로) — 대상을 건드리지 않음
var _start_picked: bool = false       # (0.2.2 — Q-F2-5) 키보드 ↑↓로 🚩 시작 발판을 고름(블록 선택 없음 · 커서 = main 처음)
var _var_chip_return: String = ""     # (P6-ED) 키보드로 이름 고르기를 연 변수 칩 id — 닫히면 초점을 그 칩으로
var _fresh: PackedStringArray = PackedStringArray()   # (P6-ED N-ED-07) "NEW" 리본 블록(처음 넣으면 빠짐 — 세션 동안만)
var _welcome_ghosts: Array[Control] = []   # (P6-ED) 팔레트로 날아가는 새 블록 그림
var _step_info: StepInfo = null      # show_step_info(P3-H) — 꼬리표 자리를 다시 만들기·스크롤 뒤 다시 잡는다
var _step_badge: PanelContainer = null
var _step_badge_icon: TextureRect = null
var _step_badge_text: LocText = null
var _badge_gap_view: BlockView = null    # 꼬리표 자리로 머리 아래 틈을 연 블록(R-β B3)
var _badge_mode: StringName = &""        # &"right"(머리 오른쪽) | &"gap"(머리 아래 틈) — 배치가 바뀌면 프레임마다 머리를 따라간다
var _more_menu: PanelContainer = null     # ⋯ 메뉴(「모두 지우기」)
var _show_numbers: bool = true            # 설정 gameplay.show_step_numbers(§6.3 — 끄면 채운 점)
var _patterns: bool = false               # (P6-ED CR-AX-3) 설정 accessibility.color_patterns(블록·타일 왼쪽 무늬 띠)
# 실행 표시(§6.3 — note_run_step이 적고 flush_run_progress가 그린다)
var _run_unit: Array = []                 # [node_id, k, n] — 지금 단위 명령 진행(없으면 [])
var _run_unit_shown: String = ""
var _run_loops: Dictionary = {}           # 반복 node_id → [보인 번째, 전체(−1 = 모름)]
var _run_branches: Dictionary = {}        # 판단 node_id → bool(마지막 판정)
var _run_dirty: bool = false
# (P8-E) 실행을 따라가는 표시
var _run_skips: Dictionary = {}           # 판단 node_id → 고르지 않은 몸통 슬롯 이름들(마지막 판단)
var _next_id: String = ""                 # 다음에 실행할 블록(show_next_step)
var _caller_ids: PackedStringArray = PackedStringArray()   # 부른 함수가 도는 중인 부르기 블록(show_callers)
var _run_values: Dictionary = {}          # variable_id → int(변수 띠와 같은 값 — 빈 사전 = 실행 값 없음)
var _value_views: Array[BlockView] = []   # 변수를 가리키는 블록 · 알약(다시 만들 때 모아 둔다 — 값이 바뀔 때 이것만 본다)
var _reason: ConditionExplanation = null  # 아이가 눌러 연 판단 까닭(꼬리표 하나를 한 단계 정보와 함께 쓴다 — 이것이 먼저)
var _reason_node: String = ""             # 그 까닭을 연 블록(같은 블록을 다시 누르면 닫는다)
var _reason_opening: bool = false         # (BUG-0122) 지금 막 여는 중 — 이때 한 번만 쉬는 중이어도 보이게 넘긴다
var _run_edited: bool = false             # 마지막 실행 뒤 프로그램을 고쳤다 — 지난 판단 까닭을 더 보이지 않는다
# (P8-L) 문제가 난 블록 — {id, own(그 블록 내용), parent, slot, before, after} · 실패는 + note(말풍선 [키, 인수, 그림]) · on(지금 보이나)
var _failure: Dictionary = {}             # 실패한 블록 하나(빈 사전 = 없음) — 다음 실행 · 처음 자리로까지
var _warned_blocks: Dictionary = {}       # 경고가 난 블록 node_id → 기록
var _lively_id: String = ""               # 1.04배 · 별 맥박이 붙은 블록(도는 동안의 지금 블록 — 움직임 줄이기면 "")
var _badge_id: String = ""                # 지금 꼬리표가 붙은 문장
var _badge_is_note: bool = false          # (P8-L) 그 꼬리표가 실패한 블록의 말풍선인가("여기서 끝났어")
# (P5-E2) 힌트 3단계 유령 블록(show_ghosts) — 유령마다 넣은 블록 node_id("" = 아직). ↶로 그 블록이 프로그램에서 사라지면 다시 "" → 차례로 돌아온다
var _ghosts: Array[Dictionary] = []
var _ghost_nodes: PackedStringArray = PackedStringArray()
var _ghost_memory: Array = []              # [유령 목록, 넣은 node_id] — 띠를 닫았다 같은 목록으로 다시 열 때 잇는다(bind에서 지움)


## 끄는 동안 자리 미리 보기(§5.2 "카테고리 색 50 % 점선 윤곽 + 레일 점") · 놓을 수 없는 자리(주황 + 이유 꼬리표)
class DropMarker:
	extends Control
	var kind: StringName = &""        # gap · socket · ""
	var ok: bool = true
	var color: Color = Color.WHITE
	var rect: Rect2 = Rect2()
	var rail_x: float = 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if kind == &"":
			return
		var edge: Color = Color(color, 0.9) if ok else BlockView.pal(self, &"oops_line")      # (P6-ED CR-AX-4) 색 묶음 — 고대비 윤곽선 #B34700
		var face: Color = Color(color, 0.25) if ok else Color(BlockView.pal(self, &"oops_orange"), 0.2)
		BlockView.draw_dashed_rect(self, rect, face, edge, 12.0, 3.0)
		if kind == &"gap":
			var c := Vector2(rail_x, rect.get_center().y)
			draw_circle(c, 12.0, face)
			draw_arc(c, 12.0, 0.0, TAU, 24, edge, 3.0, true)


func _init() -> void:
	name = "BlockEditor"
	mouse_filter = Control.MOUSE_FILTER_PASS
	_columns = HBoxContainer.new()
	_columns.name = "Columns"
	_columns.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_columns.add_theme_constant_override(&"separation", 16)
	_columns.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_columns)
	program_area = ProgramAreaView.new()
	program_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	program_area.handler = _on_part_input
	program_area.key_handler = _on_area_key
	program_area.header_action.connect(_on_header_action)
	program_area.variable_pressed.connect(_on_variable_pressed)
	program_area.get_scroll().get_v_scroll_bar().value_changed.connect(_on_scrolled)
	program_area.content().item_rect_changed.connect(_follow_step_badge)     # (P8-E) 넘긴 내용이 실제로 옮겨진 그 틀에 꼬리표도 — 한 틀 어긋나지 않게
	program_area.ghost_strip.ghost_pressed.connect(_on_ghost_pressed)
	_columns.add_child(program_area)
	palette_view = PaletteView.new()
	palette_view.handler = _on_part_input
	palette_view.key_handler = _on_area_key
	_columns.add_child(palette_view)
	_layer = Control.new()
	_layer.name = "Layer"
	_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_layer)
	_marker = DropMarker.new()
	_marker.name = "DropMarker"
	_marker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(_marker)
	_toolbar = _make_toolbar()
	_layer.add_child(_toolbar)
	_try = BlockView.Part.new(&"try", &"try")
	_try.name = "TryButton"
	_try.min_size = Vector2(48.0, 48.0)
	_try.set_pad(10.0, 8.0, 6.0, 8.0)
	_try.tooltip_text = "core.ui.instant.try"
	_try.handler = _on_part_input
	_try.add_to_group(BlockView.AUX_GROUP)
	var play := TextureRect.new()
	play.texture = BlockView.texture(BlockView.ICON_DIR + "try.svg")
	play.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	play.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	play.custom_minimum_size = Vector2(28.0, 28.0)
	play.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_try.add_child(play)
	_try.visible = false
	_layer.add_child(_try)
	_wrap_menu = _make_wrap_menu()
	_layer.add_child(_wrap_menu)
	_bubble = _make_bubble()
	_layer.add_child(_bubble)
	_step_badge = _make_step_badge()
	_layer.add_child(_step_badge)
	_more_menu = _make_more_menu()
	_layer.add_child(_more_menu)
	popover = ParamPopover.new()
	popover.value_changed.connect(_on_popover_value)
	popover.closed.connect(_on_popover_closed)
	popover.chip_step.connect(_on_chip_step)
	popover.remove_requested.connect(_on_chip_remove_requested)
	add_child(popover)
	picker = NamePicker.new()
	picker.picked.connect(_on_picked)
	picker.chip_step.connect(_on_chip_step)
	picker.remove_requested.connect(_on_chip_remove_requested)
	picker.closed.connect(_on_picker_closed)
	add_child(picker)
	resized.connect(_on_resized)


func _ready() -> void:
	palette_view.focus_next = palette_view.get_path_to(program_area)
	program_area.focus_previous = program_area.get_path_to(palette_view)
	palette_view.focus_exited.connect(_on_palette_focus_exited)
	_on_resized()


# =====================================================================================================================
# 정본 API(ARCHITECTURE §7.2)
# =====================================================================================================================

func bind(program: ProgramModel, registry: BlockRegistry, palette: PaletteSpec, limits: ExecutionLimits) -> void:
	if _program != null and _program.changed.is_connected(_on_program_changed):
		_program.changed.disconnect(_on_program_changed)
	_cancel_drag(false)
	_chip_prev = null                                 # (0.2.2) 다른 프로그램 — 칩 고르기 없음
	_start_picked = false
	_chip_armed = false
	_program = program
	_registry = registry
	_palette = palette
	_limits = limits
	_selected_id = ""
	_highlight_id = ""
	_run_counts = {}
	_failure = {}
	_warned_blocks = {}
	_clear_run_aids()
	_ghosts.clear()                                   # (P5-E2) 다른 프로그램·스테이지 — 유령 띠 없음
	_ghost_nodes = PackedStringArray()
	_ghost_memory = []
	program_area.ghost_strip.build([] as Array[Dictionary], null)
	if _program != null:
		_program.set_edit_context(registry, palette, limits)
		_program.set_read_only(_locked)
		_program.changed.connect(_on_program_changed)
	_rebuild()


## 실행 중 편집 잠금(CODING_ENGINE §3.5 — UI_UX_SPEC §6.6): 흰 베일 · 팔레트 흐림 · 🔒 칩. 끌기·칩·되돌리기를 누르면 "멈추고 고쳐 볼까?"
## + [멈추기](= stop_requested)
func set_locked(locked: bool) -> void:
	_locked = locked
	if _program != null:
		_program.set_read_only(locked)
	if locked:
		_cancel_drag(true)
		popover.close()
		picker.close()
		_end_chip(true)                               # (0.2.2 — D-103 ③) 실행 = 칩 고르기 끝(값 블록 없이 = 열기 전 자리)
		_wrap_menu.visible = false
		_more_menu.visible = false
		_try.visible = false
	program_area.set_locked(locked)
	if not locked:
		_cursor_dirty = maxi(_cursor_dirty, 2)         # (BUG-0121) 실행하는 동안 화면이 넘어가 숨긴 "▶ 여기" 띠를 다시 — 어디에 들어갈지 보이게
	_refresh_lively()
	palette_view.set_dimmed(locked)
	_update_toolbar()
	_refresh_history()


## 현재 실행 중인 블록 강조(UI_UX_SPEC §6.2 — 컨트롤러 node_entered의 node_id = statement_id, 세대 대조는 화면 루트). "" = 지움
func highlight(node_id: String) -> void:
	_highlight_id = node_id
	_apply_marks()
	_refresh_lively()
	if not node_id.is_empty() and _ctx != null and _ctx.views.has(node_id) and not program_area.is_follow_resting():
		program_area.ensure_visible((_ctx.views[node_id] as BlockView).head, _reduce_motion)


## 블록 배지: 마지막 실행 번호·횟수(UI_UX_SPEC §6.3 — ExecutionDebugger.get_block_run_counts(): node_id → {count, last_visible_index})
func show_run_counts(counts: Dictionary) -> void:
	_run_counts = counts.duplicate(true)
	_apply_marks()


## (ARCHITECTURE v0.9.8 §7.2 — Queen D-061 Q-F2, P3-H 연결) 한 단계 실행 중 블록 안 표시(UI_UX_SPEC §5.6·§6.3·§6.4):
## ① 지금 블록(info.statement_id) 옆 꼬리표 하나 — 판단이면 조건 설명(ExecutionDebugger 조건 설명 트리의 감지 근거 문장 — 감지 블록이
##   없으면 판단 전체(비교·논리) — + 그 문장의 예/아니요 ✔/✘ 그림, CE §9.3), 반복 머리면 "n번 중 i번째"·"계속 반복 i번째"(core.debug.loop.*), 함수 안이면 "함수 안이야"
## null = 지움(실행 시작·처음 자리로). 변수 띠 값은 show_variable_values(C6-6 — 모드와 상관없이 화면이 부른다).
## 꼬리표는 누를 수 없다(MOUSE_FILTER_IGNORE — 히트 영역 아님). 편집 연산 없음(실행 표시만).
func show_step_info(info: StepInfo) -> void:
	if info == null and _step_info == null:
		return
	if info == null or (_step_info != null and _step_info.visible_index != info.visible_index):
		_reason = null                                # 다음 단계로 갔다(또는 지움) — 눌러 연 까닭은 그 자리 꼬리표로 돌아간다
		_reason_node = ""
	_step_info = info
	_place_step_badge()


## (Queen D-065 C6-6) 변수 띠의 "= 값"을 지금 값으로(variable_id → int). 화면이 실행·한 단계 표시를 반영할 때마다 부르고 끝난 뒤에도 남긴다.
## 빈 사전 = 처음 값(IDLE — prepare·처음 자리로)
## (P8-E ⑥) 변수 블록·변수 알약에 걸친 "= 6"도 같은 값으로(빈 사전이면 숨김). 값이 그대로면 아무것도 다시 그리지 않는다
func show_variable_values(values: Dictionary) -> void:
	program_area.show_variable_values(values, true, _reduce_motion)
	if values == _run_values:
		return
	_run_values = values.duplicate()
	_apply_run_values()


func _apply_run_values() -> void:
	for view: BlockView in _value_views:
		if is_instance_valid(view):
			view.set_variable_value(_run_values.get(view.variable_id(), null))


## 지금 실행 중인 블록의 움직임(§6.2 — 머리 1.04배 · 별 점 맥박): 도는 동안(편집 잠금)만, 움직임 줄이기면 없음. 끝나면 원래 크기로 — 고칠 때 남지 않는다
func _refresh_lively(now: bool = false) -> void:
	var id: String = _highlight_id if _locked and not _reduce_motion else ""
	if id == _lively_id and not now:
		return
	var old: BlockView = block_view(_lively_id)
	var v: BlockView = block_view(id)
	var from: BlockView.RailList = old.get_parent() as BlockView.RailList if old != null else null
	var to: BlockView.RailList = v.get_parent() as BlockView.RailList if v != null else null
	if old != null and old != v:
		old.set_lively(false)
	if from != null and from != to:                    # 같은 목록 안에서 옮겨 가면 별은 그대로 두고 자리만 바뀐다
		from.set_pulsing(false)
	_lively_id = id
	if v != null:
		v.set_lively(true, now)
	if to != null:
		to.set_pulsing(true)


# ---- (P8-E) 실행을 따라가는 표시 ② 다음 블록 · ④ 판단 까닭 · ⑤ 함수 실행 중 ----

## ② 한 단계에서 멈춰 있을 때 다음에 실행할 블록(UI_UX_SPEC §6.4): 점선 테두리 + "다음"(판단 블록이면 "다음: 확인하기"). "" = 지움
func show_next_step(node_id: String) -> void:
	if node_id == _next_id:
		return
	var old: BlockView = block_view(_next_id)
	_next_id = node_id
	if is_instance_valid(old):
		old.set_next(false)
	var now: BlockView = block_view(node_id)
	if now != null:
		now.set_next(true)
		_keep_step_in_view()


## ⑤ 부른 함수가 도는 중인 부르기 블록들(StepInfo.callers — 함수 안의 함수면 둘 이상)에 "⤵ 함수 실행 중". 빈 목록 = 지움
func show_callers(ids: PackedStringArray) -> void:
	if ids == _caller_ids:
		return
	for id: String in _caller_ids:
		var old: BlockView = block_view(id)
		if old != null and not ids.has(id):
			old.set_calling(false)
	_caller_ids = ids.duplicate()
	for id: String in _caller_ids:
		var v: BlockView = block_view(id)
		if v != null:
			v.set_calling(true)


## ④ 판단 까닭을 그 블록 옆 꼬리표로(한 단계 꼬리표와 같은 자리 · 같은 문장). null = 닫기. 새 판단이 오면 화면이 다시 부른다
func show_condition_reason(c: ConditionExplanation) -> void:
	if c == _reason:
		return
	_reason_opening = _reason == null and c != null
	if _reason_opening:
		program_area.note_user_scroll()               # 까닭을 읽는 동안 자동 넘김이 바로 데려가지 않게(직접 넘긴 것과 같은 3초)
	_reason = c if c != null and not c.nodes.is_empty() else null
	if _reason == null:
		_reason_node = ""
		if not _locked:
			_step_info = null                            # (BUG-0124) 끝난 뒤에 닫으면 정말 닫힌다 — 마지막 한 단계의 꼬리표가 같은 문장으로 되돌아오지 않게
	_place_step_badge()
	_reason_opening = false


## ④ 지금 눌러 연 까닭의 판단 블록("" = 없음)
func condition_reason_id() -> String:
	return _reason.statement_id if _reason != null else ""


## 블록을 골랐을 때(누름 · 키보드 ↑↓): 판단 블록이거나 그 조건 알약이면 까닭을 부탁하고, 아니면 열린 까닭을 닫는다. 같은 블록을 다시 고르면 닫는다.
## 실행한 적이 없거나 실행 뒤 고쳤으면 아무 일도 하지 않는다(편집할 때의 누르기 그대로)
func _ask_reason(node_id: String) -> void:
	var again: bool = _reason != null and node_id == _reason_node
	if _reason != null:
		show_condition_reason(null)
	elif not _locked and _step_info != null and _badge_mode != &"" and not _badge_is_note:
		again = not node_id.is_empty() and _statement_id_of(node_id) == _badge_id      # (BUG-0124) 한 단계로 끝낸 뒤 남은 꼬리표 = 이미 열린 말풍선 — 그 블록 · 다른 블록 · Esc = 닫기
		_step_info = null
		_place_step_badge()
	if again or node_id.is_empty() or _run_edited or _program == null:
		return
	var id: String = _statement_id_of(node_id)
	var n: ProgramNode = _program.find_node(id) if not id.is_empty() else null
	if n == null or not BlockView.JUDGE_BLOCKS.has(n.block_id):
		return
	_reason_node = node_id
	condition_reason_requested.emit(id)


# ---- (P8-L) 어디가 문제였나 — 실패한 블록(BUG-0116 · UI_UX_SPEC §6.8-2) · 경고가 난 블록(BUG-0118 · §6.9) ----

## 종료 실패의 원인 블록(FailureExplanation.node_id)을 표시한다: 굵은 주황 테두리 + 주황 "!" + block_marker 움직임(흔들기 · 빛 · 테두리) + 보이게 넘기기, 그리고
## 두 코드는 옆에 말풍선(목표 미달 = "여기서 끝났어" · 값 범위 = 그 값). **눈에 띄는 블록은 하나** — 실행 중 강조(흰 테두리 · ▶ 별 점)는 지운다(실행이 끝났다).
## 다음 실행 · 처음 자리로까지 남는다(clear_run_progress). 다른 블록을 고쳐도 남고, 그 블록을 고치거나 빼거나 옮기면 사라진다(되돌리면 다시 — CODING_ENGINE §3.5).
## 표시할 블록이 없으면(내부 오류 · 해 보기의 팔레트 블록처럼 프로그램에 없는 블록) false — 아무것도 바꾸지 않는다
func show_failure(e: FailureExplanation) -> bool:
	if e == null or e.block_marker == &"" or block_view(e.node_id) == null or _program == null or _program.find_node(e.node_id) == null:
		return false
	_failure = _record_block(e.node_id)
	_failure["note"] = failure_note(e)
	highlight("")
	_apply_problem_marks()
	block_view(e.node_id).play_failure(e.block_marker, _reduce_motion)
	_place_step_badge()
	_show_problem(e.node_id)
	return true


## 실패한 블록 옆 말풍선 [키, 인수, 그림 경로](§6.8 표 "블록" 몫): 목표 미달 = "여기서 끝났어" · 값 범위 = "= 120". 그 밖 = [](까닭은 실패 패널이 말한다)
static func failure_note(e: FailureExplanation) -> Array:
	match e.code:
		&"goals_not_met":
			return ["core.editor.fail.ended", {}, "res://assets/ui/icons/ui/marker_goal.svg"]
		&"value_out_of_range":
			if e.message_args.has("value"):
				return ["core.editor.fail.value", {"value": e.message_args["value"]}, "res://assets/ui/icons/ui/marker_number.svg"]
	return []


## 지금 실패 표시가 보이는 블록("" = 없음 — 시험 · 진단)
func failed_node_id() -> String:
	return String(_failure["id"]) if bool(_failure.get("on", false)) else ""


## 비종료 경고가 난 블록에 작은 노란 "!"(§6.9). 다음 실행 · 처음 자리로 · 그 블록을 고칠 때까지
func add_warning(node_id: String) -> void:
	if _warned_blocks.has(node_id) or _program == null or _program.find_node(node_id) == null or block_view(node_id) == null:
		return
	_warned_blocks[node_id] = _record_block(node_id)
	block_view(node_id).set_warned(true)


## 「⚠ 살펴볼 것」을 누름(§6.9): 그 블록을 보이게 넘기고 반짝인다(그 사이 고쳤으면 아무 일도 안 함)
func flash_warning(node_id: String) -> void:
	var v: BlockView = block_view(node_id)
	if v == null or not _warned_blocks.has(node_id) or not _is_same_block(_warned_blocks[node_id]):
		return
	v.flash_warned(_reduce_motion)
	_show_problem(node_id)


## (시험 · 진단) 블록의 문제 표시 — BlockView.problem_marks
func problem_marks_of(node_id: String) -> Dictionary:
	var v: BlockView = block_view(node_id)
	return v.problem_marks() if v != null else {}


func _show_problem(node_id: String) -> void:
	var v: BlockView = block_view(node_id)
	var line: BlockView = block_view(_statement_id_of(node_id))          # 알약이면 그 문장 — 말풍선 틈은 문장 머리 아래에 열린다
	program_area.show_later(v.head, v.badge_rise(), line.badge_gap if line != null else 0.0, _reduce_motion)


## 그 블록이 지금 어떤 블록인가(고쳤는지 나중에 견준다): 자기 내용(안에 든 문장 목록은 다른 블록 — 뺀다) + 자리(부모 · 칸 · 앞뒤 이웃)
func _record_block(node_id: String) -> Dictionary:
	var at: SlotAddress = _program.address_of(node_id)
	var line: PackedStringArray = _siblings(at)
	var i: int = maxi(0, line.find(node_id))
	return {"id": node_id, "own": _own_text(node_id), "parent": at.parent_id, "slot": at.slot, "before": line.slice(0, i), "after": line.slice(i + 1)}


## 기록한 뒤 그 블록을 고치거나 빼거나 옮기지 않았는가. 옆에 블록을 넣거나 빼는 것은 옮긴 것이 아니다(남아 있는 이웃과의 앞뒤만 본다)
func _is_same_block(rec: Dictionary) -> bool:
	var id: String = rec["id"]
	var at: SlotAddress = _program.address_of(id) if _program != null else null
	if at == null or at.parent_id != rec["parent"] or at.slot != rec["slot"] or _own_text(id) != rec["own"]:
		return false
	var seen: bool = false
	for other: String in _siblings(at):
		if other == id:
			seen = true
		elif (rec["before" if seen else "after"] as PackedStringArray).has(other):
			return false
	return true


func _own_text(node_id: String) -> String:
	var d: Dictionary = _program.find_node(node_id).to_dict()
	for s: String in ProgramNode.LIST_SLOTS:
		d.erase(s)
	d.erase("ui")
	return JSON.stringify(d)


## 그 문장 목록의 블록 차례(식 칸이면 빈 목록)
func _siblings(at: SlotAddress) -> PackedStringArray:
	var out := PackedStringArray()
	if at.index < 0:
		return out
	var rl: BlockView.RailList = _find_list(at.parent_id, at.slot)
	if rl != null:
		for c: Control in rl.items:
			if c is BlockView:
				out.append((c as BlockView).node_id)
	return out


## 기록을 지금 블록 나무에 건다(처음 · 다시 만든 뒤 — 움직임 없이)
func _apply_problem_marks() -> void:
	if not _failure.is_empty():
		_failure["on"] = _is_same_block(_failure)                    # 바뀌는 것은 고칠 때뿐 — 여기(다시 만든 뒤)서 한 번만 견준다
		var bad: BlockView = block_view(String(_failure["id"]))
		if bad != null:
			bad.set_failed(bool(_failure["on"]))
	for id: Variant in _warned_blocks.keys():
		var v: BlockView = block_view(String(id))
		if v != null:
			v.set_warned(_is_same_block(_warned_blocks[id]))


func _clear_problem_marks() -> void:
	var old: Array = _warned_blocks.keys()
	var had_failure: bool = not _failure.is_empty()
	if had_failure:
		old.append(_failure["id"])
	_failure = {}
	_warned_blocks = {}
	for id: Variant in old:
		var v: BlockView = block_view(String(id))
		if v != null and is_instance_valid(v):
			v.set_failed(false)
			v.set_warned(false)
	if had_failure:
		_place_step_badge()                                          # "여기서 끝났어" 말풍선도 함께


func _clear_run_aids() -> void:
	show_next_step("")
	show_callers(PackedStringArray())
	show_condition_reason(null)
	_run_skips = {}
	if not _run_values.is_empty():
		_run_values = {}
		_apply_run_values()


## (시험·진단) 블록의 지금 따라가기 표시 — BlockView.run_aids
func run_aids_of(node_id: String) -> Dictionary:
	var v: BlockView = block_view(node_id)
	return v.run_aids() if v != null else {}


## (보조 — 실행 표시 §6.3) 실행 기록 한 줄을 적어 둔다(VM 단계마다 불릴 수 있어 값만 — 그리기는 flush_run_progress):
## 단위 명령 k/n(그 문장이 진행 중인 동안) · 반복 머리 번째(들어감 = i, 나감 = i − 1) · 판단(if·if_else·repeat_until 머리) 예/아니요
func note_run_step(e: TraceEntry) -> void:
	if e == null or e.kind == &"sense" or e.phase == &"expr":
		return
	var id: String = e.statement_id if not e.statement_id.is_empty() else e.node_id
	if e.kind == &"command":
		_run_unit = [id, e.unit_index, e.unit_count] if e.unit_count > 1 else []
	else:
		_run_unit = []
		if e.phase == &"loop_head":
			var shown: int = e.iteration - (1 if e.branch == &"exit" else 0)
			_run_loops[id] = [maxi(0, shown), e.iteration_total]
		if typeof(e.value) == TYPE_BOOL:
			_run_branches[id] = bool(e.value)
			_run_skips[id] = _skipped_slots(e)
	_run_dirty = true


## (P8-E ③) 그 판단에서 고르지 않은 몸통: 예 = "그렇지 않으면" 쪽 · 아니요 = "만약" 쪽 · 될 때까지 반복은 **한 번도 들어가지 않고** 끝났을 때만
## (돌고 나온 몸통은 실행한 몸통이다 — 흐리게 하면 레일 번호와 다른 말을 한다)
static func _skipped_slots(e: TraceEntry) -> PackedStringArray:
	match e.branch:
		&"then":
			return PackedStringArray(["else"])
		&"else", &"none":
			return PackedStringArray(["then"])
		&"exit":
			if e.iteration <= 1:
				return PackedStringArray(["body"])
	return PackedStringArray()


## (보조) 적어 둔 실행 표시를 블록 모습에 반영(프레임마다 한 번 — 화면 refresh_run_view)
func flush_run_progress() -> void:
	if not _run_dirty:
		return
	_run_dirty = false
	_apply_run_progress()


## (보조) 실행 표시 지우기(새 실행·처음 자리로) — 칩·꼬리·분기 배지를 처음 모습으로
func clear_run_progress() -> void:
	_run_unit = []
	_run_loops = {}
	_run_branches = {}
	_run_dirty = false
	_run_unit_shown = ""
	_run_edited = false
	_clear_problem_marks()
	_clear_run_aids()
	if _ctx == null:
		return
	for v: Variant in _ctx.views.values():
		if is_instance_valid(v):
			(v as BlockView).clear_run_marks()


## (보조 — 시험·진단) 블록의 지금 실행 표시: {unit: "2/3" | "", loop: "2/3" | "", branch: true | false | null}
func run_marks_of(node_id: String) -> Dictionary:
	var v: BlockView = block_view(node_id)
	return v.run_marks() if v != null else {}


func _apply_run_progress() -> void:
	if _ctx == null:
		return
	var unit_id: String = String(_run_unit[0]) if not _run_unit.is_empty() else ""
	if not _run_unit_shown.is_empty() and _run_unit_shown != unit_id and _ctx.views.has(_run_unit_shown):
		(_ctx.views[_run_unit_shown] as BlockView).set_unit_progress(0, 0)
	_run_unit_shown = unit_id
	if not unit_id.is_empty() and _ctx.views.has(unit_id):
		(_ctx.views[unit_id] as BlockView).set_unit_progress(int(_run_unit[1]), int(_run_unit[2]))
	for id: Variant in _run_loops.keys():
		if _ctx.views.has(id):
			var lp: Array = _run_loops[id]
			(_ctx.views[id] as BlockView).set_loop_progress(int(lp[0]), int(lp[1]))
	for id: Variant in _run_branches.keys():
		if _ctx.views.has(id):
			(_ctx.views[id] as BlockView).set_branch_result(bool(_run_branches[id]))
	for id: Variant in _run_skips.keys():
		if _ctx.views.has(id):
			(_ctx.views[id] as BlockView).set_skipped(_run_skips[id] as PackedStringArray)


## (보조 — C6-2) 「모두 지우기」: 고정 블록(시작·끝) 밖 최상위 노드를 main 문장 → 함수 정의 순으로 지우는 연산 묶음 **하나**(EditOp.composite —
## 새 연산 종류 없음). 전부 아니면 전무, 되돌리기 1칸. 잠긴 노드(starter 고정)는 남긴다. 이미 비었으면 아무것도 하지 않는다(기록 없음).
## 실행 중이면 다른 편집처럼 "멈추고 고쳐 볼까?". 돌려주는 값 = 지웠는가
func clear_program() -> bool:
	if _program == null:
		return false
	if _locked:
		_notice_locked(_rect_of(program_area))
		return false
	var ops: Array[EditOp] = []
	for n: ProgramNode in _program.get_main():
		if not n.locked:
			ops.append(EditOp.remove_node(n.node_id))
	for f: ProgramNode in _program.get_functions():
		if not f.locked:
			ops.append(EditOp.remove_function(f.node_id))
	if ops.is_empty():
		return false
	var before: int = block_count()
	var r: Result = _program.apply(EditOp.composite(ops))
	if not r.ok:
		_refuse_code(r.error.code, _rect_of(program_area))
		return false
	_selected_id = ""
	_after_remove(before, _rect_of(program_area))
	return true


## 지금 꼬리표 문장 키(시험·진단 — "" = 꼬리표 없음. 머리가 스크롤로 보이는 곳 밖이면 그리지 않지만 키는 남는다)
func step_badge_key() -> String:
	return _step_badge_text.get_key() if _badge_mode != &"" and not _badge_is_note else ""


## (P8-L) 지금 실패한 블록 옆 말풍선의 문장 키(시험 · 진단 — "" = 없음). 꼬리표와 같은 자리 · 같은 노드를 쓴다
func failure_note_key() -> String:
	return _step_badge_text.get_key() if _badge_mode != &"" and _badge_is_note else ""


func step_badge() -> Control:
	return _step_badge


# =====================================================================================================================
# 보조(정본에 없는 이름 — 메모 N-F-01): 설정 묶기 · 시험·코치 마크용 조회
# =====================================================================================================================

## 설정을 따라가게 묶는다(accessibility.reduce_motion — settings_changed에 다시). BoardFrame.bind_services와 같은 꼴
func bind_services(services: AppServices) -> void:
	_services = services
	if services != null and services.events != null and not services.events.settings_changed.is_connected(_on_settings_changed):
		services.events.settings_changed.connect(_on_settings_changed)
	_read_settings()


func set_reduce_motion(on: bool) -> void:
	_reduce_motion = on
	_refresh_lively()
	program_area.cursor.reduce_motion = on
	program_area.counter.reduce_motion = on
	popover.reduce_motion = on
	palette_view.reduce_motion = on                   # (P5-E2) 힌트 빛남 통통 끄기 — 테두리만


func get_program() -> ProgramModel:
	return _program


func is_compact() -> bool:
	return _m.compact


func is_locked() -> bool:
	return _locked


func is_recording() -> bool:
	return _record


func is_dragging() -> bool:
	return not _drag.is_empty()


func selected_node_id() -> String:
	return _selected_id


## 마지막으로 보인 안내 말풍선의 키(거절 이유 등) — 시험용
func last_notice_key() -> String:
	return _last_notice


func palette_tile(block_id: StringName, function_id: String = "") -> Control:
	return palette_view.find_tile(block_id, function_id)


func block_head(node_id: String) -> Control:
	if _ctx == null or not _ctx.views.has(node_id):
		return null
	return (_ctx.views[node_id] as BlockView).head


func block_view(node_id: String) -> BlockView:
	return _ctx.views.get(node_id, null) as BlockView if _ctx != null else null


## (Core 0.2.2 — RB-01) 프로그램 영역 머리줄 도구(화면 Tab 사슬 — 프로그램 영역 다음): 기록하기 · ↶ · ↷ · (P6-ED) 접기 · (P6-ED) 변수 칩들 ·
## 「변수 만들기」(있으면) · ⋯ · (P6-ED) ◀ · ▶(내용이 넓을 때만 보임).
## 보이는 것만 거르는 것은 화면 사슬(_usable). Enter·Space = 누름(ProgramAreaView._on_tool_input — ui_accept · 변수 칩 = 이름 고르기)
func header_tools() -> Array[Control]:
	var out: Array[Control] = []
	var cs: Array[Control] = [program_area.record_button, program_area.undo_button, program_area.redo_button, program_area.fold_button]
	cs.append_array(program_area.variable_chips())
	cs.append_array([program_area.variables_band.get_node_or_null(^"MakeVariable") as Control, program_area.more_button,
			program_area.scroll_left, program_area.scroll_right])
	for c: Control in cs:
		if c != null:
			out.append(c)
	return out


func _header_tool_has_focus(action: StringName) -> bool:
	for c: Control in header_tools():
		if c.has_focus() and c is BlockView.Part and StringName((c as BlockView.Part).payload) == action:
			return true
	return false


## 선택 도구 띠의 단추(remove · copy · wrap · unwrap)
func selection_tool(action: StringName) -> Control:
	return _tools.get(action, null) as Control


func try_button() -> Control:
	return _try


func trash_area() -> Control:
	return program_area.trash


## 실행 전 검증 문제 표시(UI_UX_SPEC §6.7 — 화면 루트가 prepare()/instant_run()의 목록을 넘긴다): 오류 블록(또는 빈 ◇ 칸)마다 주황
## 테두리, 말풍선은 **첫 오류 하나**에만(머리 "아직 준비가 덜 됐어"는 V의 실행 버튼 쪽 — 여기는 core.validate.<code> 한 문장).
## 경고(severity = warning)는 실행을 막지 않으므로 표시하지 않는다. 다음 편집(다시 만들기)에서 지워진다. 빈 목록 = 지우기
func show_issues(issues: Array[ValidationIssue]) -> void:
	if _ctx == null:
		return
	for p: Variant in _ctx.parts:
		if is_instance_valid(p):
			(p as BlockView.Part).flagged = false
			(p as BlockView.Part).queue_redraw()
	for v: Variant in _ctx.views.values():
		if is_instance_valid(v):
			(v as BlockView).head.flagged = false
			(v as BlockView).head.queue_redraw()
	var first: Control = null
	var first_issue: ValidationIssue = null
	for it: ValidationIssue in issues:
		if it.severity != &"error":
			continue
		var target: Control = null
		if not it.slot.is_empty() and not it.node_id.is_empty():
			target = _find_socket(it.node_id, StringName(it.slot))
		if target == null and not it.node_id.is_empty() and _ctx.views.has(it.node_id):
			target = (_ctx.views[it.node_id] as BlockView).head
		if target == null:
			continue
		(target as BlockView.Part).flagged = true
		target.queue_redraw()
		if first == null:
			first = target
			first_issue = it
	if first != null:
		program_area.ensure_visible(first, _reduce_motion)
		_show_bubble(first_issue.message_key, _rect_of(first), &"", BUBBLE_SEC * 2.0, NameArgs.localize(first_issue.message_args, _program))


## 블록 수(칩과 같은 수 — count_blocks)
func block_count() -> int:
	return _program.count_blocks(_registry) if _program != null else 0


# =====================================================================================================================
# (P5-E2) 힌트 3단계 유령 블록 — ARCHITECTURE §7.2 P5 블록 · UI_UX_SPEC §6.10 "2·3단계 보조 표시 계약"
# =====================================================================================================================

## "따라 넣기" 띠: ghosts = [{block_id, params, depth}](기준 해답 main 앞 n개 — 전위 순서, GhostStrip.prefix_of). 빈 목록 = 띠 없음.
## 같은 목록을 다시 받으면(💡로 같은 단계를 다시 엶) 넣은 표시는 지금 프로그램에 그 블록이 남아 있는 것만 이어진다
func show_ghosts(ghosts: Array[Dictionary]) -> void:
	if not _ghosts.is_empty():
		_ghost_memory = [_ghosts.duplicate(true), _ghost_nodes.duplicate()]
	var kept: PackedStringArray = PackedStringArray()
	if not ghosts.is_empty() and _ghost_memory.size() == 2 and ghosts == (_ghost_memory[0] as Array):
		kept = _ghost_memory[1] as PackedStringArray
	_ghosts = ghosts.duplicate(true)
	_ghost_nodes = PackedStringArray()
	_ghost_nodes.resize(_ghosts.size())
	for i: int in range(mini(kept.size(), _ghost_nodes.size())):
		_ghost_nodes[i] = kept[i]
	_build_ghost_strip()


## 띠를 닫는다(힌트 카드를 닫음 · 다른 단계 — 넣은 표시는 기억해 두었다가 같은 유령 목록이 다시 오면 잇는다)
func clear_ghosts() -> void:
	show_ghosts([] as Array[Dictionary])


## 유령 띠(조회 — 시험·코치 마크·화면 Tab 사슬)
func ghost_strip() -> Control:
	return program_area.ghost_strip


## 지금 받은 유령 목록(사본 — 시험·진단)
func ghosts() -> Array[Dictionary]:
	return _ghosts.duplicate(true)


## 차례인 유령 번호(−1 = 없음·모두 넣음)
func ghost_turn() -> int:
	return program_area.ghost_strip.turn() if not _ghosts.is_empty() else -1


## i번째 유령으로 넣은 블록의 node_id("" = 아직 — 시험·진단)
func ghost_node_id(i: int) -> String:
	return _ghost_nodes[i] if i >= 0 and i < _ghost_nodes.size() else ""


func _build_ghost_strip() -> void:
	var gctx := BlockView.Ctx.new()
	gctx.registry = _registry
	gctx.program = _program
	gctx.palette = _palette
	gctx.m = _m
	gctx.interactive = false
	program_area.ghost_strip.build(_ghosts, gctx)
	_sync_ghosts()


## 넣은 유령의 블록이 아직 프로그램에 있나(↶·빼기로 사라지면 그 유령이 다시 차례 후보) → 띠 표시
func _sync_ghosts() -> void:
	if _ghosts.is_empty():
		return
	var done: Array[bool] = []
	for i: int in range(_ghosts.size()):
		var id: String = _ghost_nodes[i] if i < _ghost_nodes.size() else ""
		if not id.is_empty() and (_program == null or _program.find_node(id) == null):
			_ghost_nodes[i] = ""
			id = ""
		done.append(not id.is_empty())
	program_area.ghost_strip.set_done(done)


## 유령 누름(띠 → 다음 틀): 그 블록의 팔레트 항목으로 **팔레트 탭 추가와 같은 길**(_tap_add — 잠금·한도·block_limits·삽입 커서 자리·거절 말풍선이
## 모두 같다) + 파라미터 = 해답 값. 넣었으면 ✓ 표시·다음 유령이 차례 · ghost_placed. 거절이면 유령은 그대로
func _on_ghost_pressed(index: int) -> void:
	if index < 0 or index >= _ghosts.size() or index != ghost_turn() or _program == null:
		return
	var g: Dictionary = _ghosts[index]
	var from: Control = program_area.ghost_strip.slot(index)
	var item: PaletteItem = _palette_item_for(g)
	if item == null:
		_refuse("core.editor.ghost.unavailable", _rect_of(from) if from != null else Rect2(), &"")
		return
	var params: Variant = g.get("params", {})
	_aim_ghost(g)
	var nid: String = _tap_add(item, from, params as Dictionary if params is Dictionary else {})
	if nid.is_empty():
		return
	_ghost_nodes[index] = nid
	_sync_ghosts()
	ghost_placed.emit(index)


## (Core 0.2.1 — CD-2) 식 유령(into = {ghost: 부모 유령 번호, slot: "input:<이름>" | 식 칸}): 부모 유령으로 넣은 블록이 프로그램에 있으면 커서를 그
## 자리로 — 칩 자리(미리 채운 숫자 포함)에 아이가 칩을 고르고 값 블록을 누르는 것과 같은 길. 부모가 없으면 커서 그대로(탭 추가 규칙)
func _aim_ghost(g: Dictionary) -> void:
	var into: Variant = g.get("into", null)
	if not (into is Dictionary) or _program == null:
		return
	var parent_index: int = int((into as Dictionary).get("ghost", -1))
	var parent_id: String = ghost_node_id(parent_index)
	if parent_id.is_empty() or _program.find_node(parent_id) == null:
		return
	_selected_id = ""
	_set_cursor(parent_id, StringName(String((into as Dictionary).get("slot", ""))), -1)


## 유령 블록의 팔레트 항목: 같은 block_id(함수 부르기는 같은 function_id 먼저) — 켜진 것 우선(꺼졌으면 그 항목 — 거절 이유 말풍선이 같게)
func _palette_item_for(g: Dictionary) -> PaletteItem:
	var bid := StringName(String(g.get("block_id", "")))
	var params: Variant = g.get("params", {})
	var fid: String = str((params as Dictionary).get("function_id", "")) if params is Dictionary else ""
	var any: PaletteItem = null
	for it: PaletteItem in _items:
		if it.block_id != bid:
			continue
		if not fid.is_empty() and str(it.preset_params.get("function_id", "")) == fid:
			return it
		if any == null or (not any.enabled and it.enabled):
			any = it
	return any


# =====================================================================================================================
# 다시 만들기
# =====================================================================================================================

func _on_resized() -> void:
	var vp: Vector2 = get_viewport_rect().size if is_inside_tree() else Vector2(1920.0, 1080.0)
	var compact: bool = vp.x < REGULAR_MIN.x or vp.y < REGULAR_MIN.y
	var w: float = vp.x
	var pal_w: float = clampf(roundf(0.156 * w), 200.0, 272.0) if compact else clampf(roundf(0.1417 * w), 272.0, 320.0)
	palette_view.custom_minimum_size = Vector2(pal_w, 0.0)
	_columns.add_theme_constant_override(&"separation", 12 if compact else 16)
	if compact != _m.compact:
		_m = BlockView.Metrics.of(compact)
		program_area.set_metrics(_m)
		_rebuild()
		if not _ghosts.is_empty():
			_build_ghost_strip()                         # (P5-E2) 유령 머리도 새 크기로
	_cursor_dirty = 2


func _rebuild() -> void:
	_cancel_drag(false)
	_try.visible = false
	if _program == null or _registry == null:
		return
	var flags := PaletteFlags.new()
	flags.debug_build = OS.is_debug_build()
	_items = _registry.build_palette(_palette, _program, flags) if _palette != null else []
	palette_view.build(_items, _registry, _program, _m)
	palette_view.set_dimmed(_locked)
	_ctx = BlockView.Ctx.new()
	_ctx.registry = _registry
	_ctx.program = _program
	_ctx.palette = _palette
	_ctx.m = _m
	_ctx.handler = _on_part_input
	_ctx.patterns = _patterns
	var show_fn: bool = _palette != null and _palette.has_block(&"function_define")
	program_area.rebuild(_program, _ctx, show_fn)
	_value_views.clear()
	for v: Variant in _ctx.views.values():
		if not (v as BlockView).variable_id().is_empty():
			_value_views.append(v as BlockView)
	program_area.cursor.reduce_motion = _reduce_motion
	program_area.set_counts(block_count(), _palette.max_blocks if _palette != null else null)
	program_area.set_variables(_program, _palette.max_variables if _palette != null else 0, true)
	program_area.set_record_available(true)
	program_area.set_record(_record)
	if not _selected_id.is_empty() and _program.find_node(_selected_id) == null:
		_selected_id = ""
	_refresh_history()
	_apply_marks()
	_run_unit_shown = ""
	_apply_run_progress()
	_reapply_run_aids()
	_update_toolbar()
	_sync_ghosts()                                    # (P5-E2) ↶·빼기로 사라진 유령 블록 → 그 유령이 다시 차례 후보
	if popover.is_open() and _chip_part(popover.node_id, popover.param) == null:
		_end_chip(false)                              # (0.2.2) 칩 자리에 식이 들어갔다 — 커서는 연산이 정한 자리(되돌리지 않음)
		popover.close()                               # (0.2.1 — CD-2) 칩 자리에 식이 들어갔다(칩이 사라짐) — 그 말풍선은 끝
	elif _chip_armed and not _chip_open.is_empty() and _chip_part(String(_chip_open["node_id"]), StringName(_chip_open["param"])) == null:
		_end_chip(false)                              # (0.2.2) 팔레트로 옮겨 간 동안 그 칩이 사라짐(되돌리기 등) — 커서는 연산이 정한 자리
	_cursor_dirty = 3
	_badge_gap_view = null
	_place_step_badge.call_deferred()                 # 다시 만든 머리 자리에(배치가 끝난 뒤)


## (P8-E) 블록 나무를 다시 만든 뒤(창 크기 · 무늬 설정이 실행 중에 바뀜) 따라가기 표시를 새 블록에 다시 건다
func _reapply_run_aids() -> void:
	_refresh_lively(true)
	if not _run_values.is_empty():
		program_area.show_variable_values(_run_values, false)       # 변수 띠도 새로 만들어졌다 — 블록 옆 값과 같은 값으로
		_apply_run_values()
	var next: BlockView = block_view(_next_id)
	if next != null:
		next.set_next(true)
	for id: String in _caller_ids:
		var v: BlockView = block_view(id)
		if v != null:
			v.set_calling(true)
	_apply_problem_marks()                                          # (P8-L) 고친 뒤 다시 만들었을 때도 여기서(그 블록을 고쳤으면 안 건다)


func _refresh_history() -> void:
	if _program == null:
		return
	program_area.set_history(_program.can_undo() and not _locked, _program.can_redo() and not _locked)


## 선택·강조·실행 번호를 모습에 반영(다시 만들지 않고)
## 블록 머리 선택·강조와 레일 점(실행 번호·횟수·지금 블록)을 그림에 반영한다. 모든 레일 목록이 같은 값(run_counts·highlight_id·show_numbers)을
## 읽게 하되, **다시 그리기는 바뀐 것만**(P3-J2 — Queen D-067 K-Q3): 선택·강조가 바뀐 머리, 실행 번호가 바뀌었거나 강조가 들어오고 나간 블록을 담은
## 레일 목록. 전에는 반영 때마다(실행 중 명령마다 2~3번) 머리 300개·레일 목록 150개를 모두 다시 그려 그 프레임이 10 ms를 넘었다
## (측정 기록 2026-12-08_M4-DEV_P3_frame_regression). 블록 나무를 다시 만들었거나 번호 설정이 바뀌면 전부.
func _apply_marks() -> void:
	if _ctx == null:
		return
	var st: BlockView.Part = program_area.start_tile
	if st != null and is_instance_valid(st) and st.selected != _start_picked:
		st.selected = _start_picked                   # (0.2.2 — Q-F2-5) 키보드로 고른 시작 발판 = 블록 선택과 같은 흰 테두리
		st.queue_redraw()
	if _marks_ctx != _ctx or _marks_numbers != _show_numbers:
		_apply_marks_all()
		return
	var dirty: Dictionary = {}                    # RailList → true
	for id: String in [_marks_sel, _selected_id, _marks_hl, _highlight_id]:
		var v: BlockView = _ctx.views.get(id, null) as BlockView if not id.is_empty() else null
		if v == null or not is_instance_valid(v):
			continue
		var sel: bool = id == _selected_id
		var hl: bool = id == _highlight_id
		if v.head.selected != sel or v.head.highlight != hl:
			v.head.selected = sel
			v.head.highlight = hl
			v.head.queue_redraw()
	if _marks_hl != _highlight_id:
		_mark_list_of(_marks_hl, dirty)
		_mark_list_of(_highlight_id, dirty)
	if _marks_counts != _run_counts:
		for id: Variant in _run_counts.keys():
			if _marks_counts.get(id, null) != _run_counts[id]:
				_mark_list_of(String(id), dirty)
		for id: Variant in _marks_counts.keys():
			if not _run_counts.has(id):
				_mark_list_of(String(id), dirty)
	for rl: Variant in _ctx.lists:
		var l: BlockView.RailList = rl as BlockView.RailList
		if is_instance_valid(l):
			l.run_counts = _run_counts
			l.highlight_id = _highlight_id
			l.show_numbers = _show_numbers
	for l2: Variant in dirty.keys():
		if is_instance_valid(l2):
			(l2 as BlockView.RailList).refresh()
	_remember_marks()


func _apply_marks_all() -> void:
	for id: Variant in _ctx.views.keys():
		var v: BlockView = _ctx.views[id] as BlockView
		if not is_instance_valid(v):
			continue
		v.head.selected = String(id) == _selected_id
		v.head.highlight = String(id) == _highlight_id
		v.head.queue_redraw()
	for rl: Variant in _ctx.lists:
		var l: BlockView.RailList = rl as BlockView.RailList
		if not is_instance_valid(l):
			continue
		l.run_counts = _run_counts
		l.highlight_id = _highlight_id
		l.show_numbers = _show_numbers
		l.refresh()
	_remember_marks()


func _remember_marks() -> void:
	_marks_ctx = _ctx
	_marks_sel = _selected_id
	_marks_hl = _highlight_id
	_marks_counts = _run_counts                  # show_run_counts가 사본으로 바꿔 넣는다(제자리 고침 없음 — 비교 기준으로 그대로 둔다)
	_marks_numbers = _show_numbers


## 블록 node_id를 담은 레일 목록을 dirty에(점·번호를 그 목록이 그린다)
func _mark_list_of(id: String, dirty: Dictionary) -> void:
	if id.is_empty() or _ctx == null:
		return
	var v: BlockView = _ctx.views.get(id, null) as BlockView
	if v == null or not is_instance_valid(v):
		return
	var l: BlockView.RailList = v.get_parent() as BlockView.RailList
	if l != null:
		dirty[l] = true


func _on_program_changed(_change: ProgramChange) -> void:
	_start_picked = false                             # (0.2.2 — Q-F2-5) 편집이 커서를 옮겼다 — 시작 발판 고름 끝
	if _bubble.visible and _bubble_action == &"undo":  # (BUG-0069) "n개를 뺐어 · 되돌리기"는 그 뺌만 가리킨다 — 다른 편집이 오면 되돌리기가 그 편집을 되돌리게 되니 닫는다
		_bubble.visible = false
		_bubble_action = &""
	_run_edited = true                                # (P8-E) 고친 프로그램에 지난 실행의 흐림 · 값 · 판단 까닭 · 한 단계 꼬리표를 남기지 않는다
	_step_info = null
	_clear_run_aids()
	_drop_used_fresh()
	_rebuild()
	program_changed.emit()


func _on_scrolled(_v: float) -> void:
	_cursor_dirty = maxi(_cursor_dirty, 1)            # 더 늦게 다시 놓기로 한 것(틈이 열리고 닫힘)을 앞당기지 않는다
	_try.visible = false
	_update_toolbar()
	if _step_badge != null and _badge_mode != &"":
		_follow_step_badge()


func _process(delta: float) -> void:
	if _badge_mode != &"":
		_follow_step_badge()
	if _cursor_dirty > 0:
		_cursor_dirty -= 1
		_place_cursor()
		_update_toolbar()
	if not _drag.is_empty():
		var speed: float = DropResolver.auto_scroll(_drag["pointer"], _program_rect())
		if speed != 0.0:
			program_area.scroll_by(speed * delta)
			_update_drag(_drag["pointer"])
	if _bubble.visible and _bubble_t > 0.0:
		_bubble_t -= delta
		if _bubble_t <= 0.0:
			_bubble.visible = false


# =====================================================================================================================
# 좌표 보조
# =====================================================================================================================

func _to_local(c: CanvasItem, p: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * (c.get_global_transform_with_canvas() * p)


func _rect_of(c: Control) -> Rect2:
	return Rect2(_to_local(c, Vector2.ZERO), c.size)


## 블록 머리의 **칸**(커진 그림이 아니라 배치 자리 — 이 노드 좌표) + 커진 몫(grow_margin): 꼬리표 · 도구 띠가 이것을 비켜 놓인다
func _head_rect(v: BlockView) -> Rect2:
	var m: Vector2 = v.grow_margin()
	return Rect2(_to_local(v, v.head.position), v.head.size).grow_individual(m.x, m.y, m.x, m.y)


## 프로그램 영역의 보이는 스크롤 사각형(이 노드 좌표) — DropResolver의 area
func _program_rect() -> Rect2:
	var sr: Rect2 = program_area.scroll_rect_local()
	return Rect2(_to_local(program_area, sr.position), sr.size)


# =====================================================================================================================
# 삽입 커서(ED-CUR — 모델이 정한 자리를 그린다)
# =====================================================================================================================

func _place_cursor() -> void:
	if _ctx == null or _program == null:
		return
	for p: Variant in _ctx.parts:
		var part: BlockView.Part = p as BlockView.Part
		if is_instance_valid(part) and part.cursor_on:
			part.cursor_on = false
			part.queue_redraw()
	var cur: InsertCursor = program_area.cursor
	if _locked:
		cur.hide_cursor()
		return
	var at: SlotAddress = _program.get_cursor()
	var content: Control = program_area.content()
	var kind: String = "list" if ["main", "functions", "body", "then", "else"].has(String(at.slot)) else "expr"
	if kind == "list":
		var rl: BlockView.RailList = _find_list(at.parent_id, at.slot)
		if rl == null:
			cur.hide_cursor()
			return
		var y: float = rl.cursor_y(clampi(at.index, 0, rl.block_count()))
		var p0: Vector2 = content.get_global_transform_with_canvas().affine_inverse() * (rl.get_global_transform_with_canvas()
				* Vector2(rl.rail_x(), y))
		var skip: float = 0.0                              # (P8-L) 바로 아래 블록의 "!" 배지를 띠가 가로지르지 않게 배지 오른쪽에서 시작한다
		if at.index >= 0 and at.index < rl.items.size() and rl.items[at.index] is BlockView:
			var below: float = (rl.items[at.index] as BlockView).badge_right()
			skip = below + 12.0 + 8.0 if below > 0.0 else 0.0
		cur.show_bar(p0 + Vector2(skip, 0.0), _m.min_w + 40.0 - skip)
	else:
		var part: BlockView.Part = _find_socket(at.parent_id, at.slot)
		if part == null:
			cur.hide_cursor()
			return
		part.cursor_on = true
		part.queue_redraw()
		var r := Rect2(content.get_global_transform_with_canvas().affine_inverse() * part.get_global_transform_with_canvas()
				* Vector2.ZERO, part.size)
		cur.show_tag_at(r)


func _find_list(parent_id: String, slot: StringName) -> BlockView.RailList:
	if _ctx == null:
		return null
	for rl: Variant in _ctx.lists:
		var l: BlockView.RailList = rl as BlockView.RailList
		if is_instance_valid(l) and l.parent_id == parent_id and l.slot == slot:
			return l
	return null


func _find_socket(parent_id: String, slot: StringName) -> BlockView.Part:
	for p: Variant in _ctx.parts:
		var part: BlockView.Part = p as BlockView.Part
		if is_instance_valid(part) and part.node_id == parent_id and part.slot == slot and part.slot != &"":
			return part
	return null


# =====================================================================================================================
# 입력 — 모든 Part(머리·칩·칸·빈 자리·시작/끝·팔레트 타일·해 보기)
# =====================================================================================================================

func _on_part_input(part: Control, event: InputEvent) -> void:
	var p: BlockView.Part = part as BlockView.Part
	if p == null:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		var at: Vector2 = _to_local(part, mb.position)
		if mb.button_index == MOUSE_BUTTON_LEFT:
			part.accept_event()
			if mb.pressed:
				_on_press(p, at)
			else:
				_on_release(p, at)
		elif mb.pressed and not _locked and p.role == &"chip" and (mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			part.accept_event()                       # (P8-E ⑦) 실행 중에는 받지 않는다 — 숫자는 못 바꾸니 칩 위에서 굴려도 프로그램 영역이 넘어가게
			_wheel_chip(p, 1 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _press.is_empty() or (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
			return
		part.accept_event()
		var at: Vector2 = _to_local(part, mm.position)
		if _drag.is_empty():
			if bool(_press.get("draggable", false)) and DropResolver.is_drag(_press["pos"], at):
				_start_drag(at)
		else:
			_update_drag(at)
	elif event.is_action_pressed(&"ui_accept") and (p.role == &"chip" or p.role == &"name_chip"):
		part.accept_event()
		_open_for_part(p)


func _on_press(p: BlockView.Part, at: Vector2) -> void:
	_more_menu.visible = false
	if _chip_armed and p.role != &"palette":
		_end_chip(true)                               # (0.2.2 — D-103 ③) 프로그램 영역 다른 곳 누름 = 닫기(열기 전 자리로)
	_press = {"part": p, "pos": at, "role": p.role, "draggable": p.role == &"palette" or p.role == &"head"}
	if p.role == &"palette":
		palette_view.grab_focus()
	elif p.role != &"try":
		program_area.grab_focus()


func _on_release(p: BlockView.Part, at: Vector2) -> void:
	if not _drag.is_empty():
		_finish_drag(at)
		_press = {}
		return
	if _press.is_empty() or _press["part"] != p:
		_press = {}
		return
	_press = {}
	if not Rect2(Vector2.ZERO, p.size).has_point(_to_part(p, at)):
		return
	match p.role:
		&"palette":
			_tap_add(p.payload as PaletteItem, p)
		&"head":
			_select(p.node_id)
		&"chip", &"name_chip":
			_open_for_part(p)
		&"socket":
			if p.get_child_count() > 0 and p.get_child(p.get_child_count() - 1) is BlockView:
				return
			_set_cursor(p.node_id, p.slot, -1)
		&"empty":
			_set_cursor(p.node_id, p.slot, 0)
		&"start":
			_select("")
			_set_cursor("", &"main", 0)
		&"end":
			_select("")
			_set_cursor("", &"main", _program.get_main().size() if _program != null else 0)
		&"try":
			_try_now()


func _to_part(p: Control, editor_point: Vector2) -> Vector2:
	return p.get_global_transform_with_canvas().affine_inverse() * (get_global_transform_with_canvas() * editor_point)


func _set_cursor(parent_id: String, slot: StringName, index: int) -> void:
	if _program == null:
		return
	var a := SlotAddress.new()
	a.parent_id = parent_id
	a.slot = slot
	a.index = index
	_program.set_cursor(a)
	_cursor_dirty = maxi(_cursor_dirty, 1)


## 블록 선택(§5.7) — 문장이면 커서는 그 블록 **바로 뒤**(§5.2 삽입 커서)
func _select(node_id: String) -> void:
	_start_picked = false
	_selected_id = node_id
	_wrap_menu.visible = false
	if not node_id.is_empty() and _program != null:
		var a: SlotAddress = _program.address_of(node_id)
		if a != null and a.index >= 0:
			_set_cursor(a.parent_id, a.slot, a.index + 1)
	_apply_marks()
	_ask_reason(node_id)
	_update_toolbar()


# =====================================================================================================================
# (b) 눌러서 넣기 — 삽입 커서 자리(ED-CUR3) · 같은 insert_node 연산
# =====================================================================================================================

## 돌려주는 값 = 넣은 문장 블록의 node_id(못 넣었거나 함수 정의면 "").
## (P5-E2) params = 덮어쓸 리터럴 파라미터(유령 = 해답 값 — 팔레트 항목 preset_params 위에). 나머지는 탭 추가와 한 글자도 다르지 않다
func _tap_add(item: PaletteItem, from: Control, params: Dictionary = {}) -> String:
	if item == null or _program == null:
		return ""
	if _locked:
		_notice_locked(_rect_of(from))
		return ""
	if not item.enabled:
		_refuse(item.disabled_reason_key, _rect_of(from), StringName(item.disabled_reason_key.get_slice(".", 3)))
		return ""
	var expr_item: bool = _is_expression_item(item)
	if _chip_prev != null and not expr_item:
		_end_chip(true)                               # (0.2.2 — D-103 ③) 문장 블록 = 칩 고르기를 닫고 칩을 열기 전 자리에
	if item.block_id == &"function_define":
		var r: Result = _program.apply(EditOp.define_function(""))
		if not r.ok:
			_refuse_code(r.error.code, _rect_of(from))
		return ""
	var at: SlotAddress = _program.tap_target(item.block_id, _selected_id)
	if at == null:
		_refuse("core.editor.tap.need_slot", _rect_of(from), &"")
		return ""
	if _chip_prev != null:
		_end_chip(false)                              # (0.2.2) 값 블록이 칩 자리(또는 그 문장의 맞는 칸)에 — 커서는 연산이 정한 자리(ED-CUR4)
	var from_rect: Rect2 = _rect_of(from)
	var template: Dictionary = _template(item)
	for k: Variant in params.keys():
		(template["params"] as Dictionary)[String(k)] = params[k]
	var r2: Result = _program.apply(EditOp.insert_node(template, at))
	if not r2.ok:
		_refuse_code(r2.error.code, from_rect)
		return ""
	_selected_id = ""
	_start_picked = false
	_apply_marks()
	_update_toolbar()
	_fly_in(String(r2.value), from_rect)
	_reveal_node(String(r2.value))                    # (0.2.2 — RB-06) 넣은 블록이 넘김 칸 안에 보이게
	return String(r2.value)


## 팔레트 항목이 식 블록(값·계산·감지·논리 — 칩·◇ 칸에 들어감)인가
func _is_expression_item(item: PaletteItem) -> bool:
	var d: BlockDefinition = _registry.get_block(item.block_id) if _registry != null and item != null else null
	return d != null and BlockView.is_expression_type(d.block_type)


func _template(item: PaletteItem) -> Dictionary:
	return {"block_id": String(item.block_id), "params": item.preset_params.duplicate(true)}


## 팔레트 항목 → 끄는 유령에 쓸 노드(칩에 기본값 — 실제 자동 채움은 모델이 한다)
func _template_node(item: PaletteItem) -> ProgramNode:
	var n := ProgramNode.new()
	n.block_id = item.block_id
	n.params = item.preset_params.duplicate(true)
	var d: BlockDefinition = _registry.get_block(item.block_id)
	if d != null:
		for ip: BlockDefinition.BlockInputParam in d.inputs:
			if ip.type == &"int" and not n.params.has(String(ip.name)):
				var rg: Vector2i = BlockView.input_range(d, ip.name, _palette)
				var dv: int = int(ip.default_value) if ip.default_value != null else rg.x
				n.params[String(ip.name)] = dv if dv >= rg.x and dv <= rg.y else rg.x
	return n


# =====================================================================================================================
# (a) 끌어다 놓기 — drop_targets 한 번 + DropResolver
# =====================================================================================================================

func _start_drag(at: Vector2) -> void:
	var p: BlockView.Part = _press["part"]
	var source: DragSource = null
	var ghost_node: ProgramNode = null
	var from_palette: bool = p.role == &"palette"
	var item: PaletteItem = null
	if _locked:
		_press = {}
		_notice_locked(_rect_of(p))
		return
	if _chip_prev != null:
		_end_chip(true)                               # (0.2.2 — D-103 ③) 끌기 = 놓는 자리가 정한다(칩 고르기는 끝 — 열기 전 자리로)
	if from_palette:
		item = p.payload as PaletteItem
		if item == null:
			return
		if not item.enabled:
			_press = {}
			_refuse(item.disabled_reason_key, _rect_of(p), StringName(item.disabled_reason_key.get_slice(".", 3)))
			return
		source = DragSource.from_palette(item)
		ghost_node = _template_node(item)
	else:
		var node: ProgramNode = _program.find_node(p.node_id)
		if node == null:
			return
		if node.locked:
			_press = {}
			_refuse("core.editor.drop.locked", _rect_of(p), &"")
			return
		source = DragSource.from_node(p.node_id)
		ghost_node = node
	_hide_transients()
	var targets: Array[DropTarget] = _program.drop_targets(source, _registry, _palette, _limits)
	var gctx := BlockView.Ctx.new()
	gctx.registry = _registry
	gctx.program = _program
	gctx.palette = _palette
	gctx.m = _m
	gctx.interactive = false
	var ghost: BlockView = BlockView.create(ghost_node, gctx)
	ghost.name = "Ghost"
	ghost.modulate = Color(1, 1, 1, 0.92)
	_layer.add_child(ghost)
	ghost.raise(_reduce_motion)                                   # (BUG-0131 — §6.14 "블록 집기") 들린 블록 = 큰 그림자 + 손 모양 커서(누른 조각이 끝까지 마우스를 쥔다)
	p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	sfx_cue.emit(&"pick")
	var origin: Rect2 = _rect_of(p) if from_palette else _rect_of(_ctx.views[p.node_id] as BlockView)
	var grab: Vector2 = (_press["pos"] as Vector2) - origin.position
	if from_palette:
		grab = Vector2(DropResolver.REF_OFFSET.x, 32.0)
	else:
		(_ctx.views[p.node_id] as BlockView).modulate = Color(1, 1, 1, 0.35)
		program_area.show_trash(true)
	var d: BlockDefinition = _registry.get_block(ghost_node.block_id)
	_drag = {
		"part": p, "source": source, "item": item, "node_id": source.node_id, "from_palette": from_palette, "ghost": ghost,
		"grab": grab, "origin": origin, "targets": targets, "cands": _collect_candidates(targets),
		"expr": d != null and BlockView.is_expression_type(d.block_type), "key": -1, "pointer": at,
		"scroll0": float(program_area.get_scroll().scroll_vertical), "color": BlockView.colors_of(d)[0],
	}
	_update_drag(at)


## 끌기 시작 때의 배치에서 잰 자리 후보(이 노드 좌표) — targets 색인이 key
func _collect_candidates(targets: Array[DropTarget]) -> Array[DropResolver.Candidate]:
	var out: Array[DropResolver.Candidate] = []
	var by_key: Dictionary = {}
	for i: int in range(targets.size()):
		var a: SlotAddress = targets[i].address
		by_key["%s|%s|%d" % [a.parent_id, String(a.slot), a.index]] = i
	_drag_geometry = {}
	for rl: Variant in _ctx.lists:
		var l: BlockView.RailList = rl as BlockView.RailList
		if not is_instance_valid(l) or not l.is_visible_in_tree():
			continue
		var n: int = l.block_count()
		var indent: float = _to_local(l, Vector2(l.pad_left, 0.0)).x
		for i: int in range(n + 1):
			var k: String = "%s|%s|%d" % [l.parent_id, String(l.slot), i]
			if not by_key.has(k):
				continue
			var y: float = _to_local(l, Vector2(0.0, l.gap_y(i))).y
			var c: DropResolver.Candidate = DropResolver.Candidate.gap(y, indent, int(by_key[k]), targets[by_key[k]].ok)
			out.append(c)
			var mw: float = clampf(_program_rect().end.x - indent - 12.0, 48.0, _m.min_w + 40.0)
			var mark := Rect2(indent, y - 8.0, mw, 16.0)
			if n == 0 and not l.items.is_empty():
				mark = _rect_of(l.items[0]).grow(2.0)          # (BUG-0107) 빈 자리 = 둘레 — 띠가 안내 글을 가로지르지 않게(자리 판정 y는 그대로)
			_drag_geometry[c.key] = {"kind": &"gap", "rect": mark, "rail_x": indent - 12.0}
	for pp: Variant in _ctx.parts:
		var part: BlockView.Part = pp as BlockView.Part
		if not is_instance_valid(part) or part.slot == &"" or not part.is_visible_in_tree():
			continue
		var k2: String = "%s|%s|-1" % [part.node_id, String(part.slot)]
		if not by_key.has(k2):
			continue
		var r: Rect2 = _rect_of(part)
		var c2: DropResolver.Candidate = DropResolver.Candidate.socket(r.get_center(), int(by_key[k2]), targets[by_key[k2]].ok)
		out.append(c2)
		_drag_geometry[c2.key] = {"kind": &"socket", "rect": r, "rail_x": 0.0}
	return out


func _update_drag(at: Vector2) -> void:
	_drag["pointer"] = at
	var ghost: BlockView = _drag["ghost"]
	ghost.position = at - (_drag["grab"] as Vector2)
	ghost.size = ghost.get_combined_minimum_size()
	var dy: float = float(program_area.get_scroll().scroll_vertical) - float(_drag["scroll0"])
	var shift := Vector2(0.0, dy)
	var ref: Vector2 = DropResolver.reference_point(ghost.position)
	var center: Vector2 = ghost.position + ghost.size * 0.5
	var area: Rect2 = _program_rect()
	area.position += shift
	var key: int = DropResolver.resolve(_drag["cands"], ref + shift, center + shift, area, _m.compact, bool(_drag["expr"]),
			int(_drag["key"]))
	var over_palette: bool = _rect_of(palette_view).has_point(at)
	var over_trash: bool = program_area.trash.visible and _rect_of(program_area.trash).has_point(at)
	if over_palette or over_trash:
		key = -1
	_drag["key"] = key
	program_area.trash.hover = over_trash
	program_area.trash.queue_redraw()
	_drag["over_delete"] = not bool(_drag["from_palette"]) and (over_palette or over_trash)
	ghost.head.flagged = false
	_marker.kind = &""
	if key >= 0:
		var t: DropTarget = (_drag["targets"] as Array)[key]
		var g: Dictionary = _drag_geometry[key]
		_marker.kind = g["kind"]
		_marker.ok = t.ok
		_marker.color = _drag["color"]
		_marker.rect = Rect2((g["rect"] as Rect2).position - shift, (g["rect"] as Rect2).size)
		_marker.rail_x = float(g["rail_x"])
		ghost.head.flagged = not t.ok
		if not t.ok:
			_show_bubble("core.editor.drop." + String(t.reason_code), Rect2(ghost.position, ghost.size), &"", 0.0)
		elif _bubble.visible and _bubble_action == &"":
			_bubble.visible = false
	elif _bubble.visible and _bubble_action == &"" and _bubble_t <= 0.0:
		_bubble.visible = false
	ghost.head.queue_redraw()
	_marker.queue_redraw()


func _finish_drag(at: Vector2) -> void:
	_update_drag(at)
	var d: Dictionary = _drag
	var ghost: BlockView = d["ghost"]
	_end_drag()                       # 연산 전에 끌기 상태를 비운다(연산 → changed → 다시 만들기가 유령을 지우지 않게)
	var key: int = int(d["key"])
	var from_palette: bool = bool(d["from_palette"])
	var node_id: String = String(d["node_id"])
	var done: bool = false
	var refusal: StringName = &""
	if bool(d.get("over_delete", false)) and not from_palette:
		var before: int = block_count()
		var r: Result = _remove(node_id)
		done = r.ok
		if done:
			_shrink_ghost(ghost)
			_after_remove(before, Rect2(ghost.position, ghost.size))
		else:
			refusal = r.error.code
	elif key >= 0:
		var t: DropTarget = (d["targets"] as Array)[key]
		if t.ok:
			var r2: Result
			if from_palette:
				r2 = _program.apply(EditOp.insert_node(_template(d["item"] as PaletteItem), t.address))
			else:
				r2 = _program.apply(EditOp.move_node(node_id, t.address))
			done = r2.ok
			if done:
				var placed: String = String(r2.value) if from_palette else node_id
				if not from_palette:
					var a: SlotAddress = _program.address_of(node_id)
					if a != null and a.index >= 0:
						_set_cursor(a.parent_id, a.slot, a.index + 1)
				ghost.queue_free()
				_snap(placed)
			else:
				refusal = r2.error.code
		else:
			refusal = t.reason_code
	if not done:
		_return_ghost(ghost, d["origin"])
		if refusal != &"":
			_refuse_code(refusal, Rect2(at - Vector2(40.0, 40.0), Vector2(80.0, 80.0)))


func _end_drag() -> void:
	if _drag.is_empty():
		return
	var node_id: String = String(_drag["node_id"])
	if not node_id.is_empty() and _ctx != null and _ctx.views.has(node_id) and is_instance_valid(_ctx.views[node_id]):
		(_ctx.views[node_id] as BlockView).modulate = Color.WHITE
	if is_instance_valid(_drag["part"]):
		(_drag["part"] as Control).mouse_default_cursor_shape = Control.CURSOR_ARROW
	program_area.show_trash(false)
	_marker.kind = &""
	_marker.queue_redraw()
	_drag = {}
	_drag_geometry = {}


## 끌기 취소(잠금·다시 만들기): 유령은 제자리로(animate) 또는 바로 지움
func _cancel_drag(animate: bool) -> void:
	if _drag.is_empty():
		_press = {}
		return
	var ghost: BlockView = _drag["ghost"]
	if animate:
		_return_ghost(ghost, _drag["origin"])
	elif is_instance_valid(ghost):
		ghost.queue_free()
	_end_drag()
	_press = {}


func _remove(node_id: String) -> Result:
	var n: ProgramNode = _program.find_node(node_id)
	if n != null and n.block_id == &"function_define":
		return _program.apply(EditOp.remove_function(node_id))
	return _program.apply(EditOp.remove_node(node_id))


## 2개 이상 빠지면 안내 "블록 n개를 뺐어 · ↶ 되돌리기"(§5.7)
func _after_remove(before: int, where: Rect2) -> void:
	if _selected_id != "" and _program.find_node(_selected_id) == null:
		_selected_id = ""
	var removed: int = before - block_count()
	if removed >= 1:
		sfx_cue.emit(&"delete")
	if removed >= 2:
		_show_bubble("core.ui.toast.removed", where, &"undo", BUBBLE_SEC * 1.6, {"count": removed})


# =====================================================================================================================
# 움직임(§7.7 — 움직임 줄이기면 자리만 반짝)
# =====================================================================================================================

func _fly_in(node_id: String, from: Rect2) -> void:
	var v: BlockView = block_view(node_id)
	if v == null:
		return
	sfx_cue.emit(&"snap")                                   # 탭으로 넣기도 끼움 소리(GAME_DESIGN §10.2 "탭 추가 포함")
	if _reduce_motion:
		_flash(v)
		_sparkle(v)
		return
	v.modulate = Color(1, 1, 1, 0.0)
	var gctx := BlockView.Ctx.new()
	gctx.registry = _registry
	gctx.program = _program
	gctx.palette = _palette
	gctx.m = _m
	gctx.interactive = false
	var node: ProgramNode = _program.find_node(node_id)
	if node == null:
		v.modulate = Color.WHITE
		return
	var ghost: BlockView = BlockView.create(node, gctx)
	ghost.name = "FlyGhost"
	_layer.add_child(ghost)
	ghost.position = from.position
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(ghost):
		return
	if not is_instance_valid(v):
		ghost.queue_free()
		return
	var to: Vector2 = _rect_of(v).position
	var t: Tween = ghost.create_tween()
	t.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(ghost, "position", to, FLY_SEC)
	await t.finished
	if is_instance_valid(ghost):
		ghost.queue_free()
	if is_instance_valid(v):
		v.modulate = Color.WHITE
		_flash(v)
		_sparkle(v)


func _flash(v: BlockView) -> void:
	if not is_instance_valid(v):
		return
	var t: Tween = v.create_tween()
	t.tween_property(v, "modulate", Color(1.25, 1.25, 1.25, 1.0), FLASH_SEC * 0.5)
	t.tween_property(v, "modulate", Color.WHITE, FLASH_SEC * 0.5)


## (BUG-0131 — §6.14 "블록 끼움") 끼운 블록의 레일 점 반짝(알약은 레일 점이 없다 — 칸 안에 끼워지는 움직임만)
func _sparkle(v: BlockView) -> void:
	var line: BlockView.RailList = v.get_parent() as BlockView.RailList
	if line != null:
		line.sparkle(v.node_id, _reduce_motion)


func _snap(node_id: String) -> void:
	var v: BlockView = block_view(node_id)
	if v == null:
		return
	sfx_cue.emit(&"snap")
	_sparkle(v)
	if _reduce_motion:
		_flash(v)
		return
	v.pivot_offset = Vector2(24.0, 32.0)
	v.scale = Vector2(1.06, 1.06)
	var t: Tween = v.create_tween()
	t.tween_property(v, "scale", Vector2.ONE, SNAP_SEC).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _return_ghost(ghost: BlockView, to: Rect2) -> void:
	if not is_instance_valid(ghost):
		return
	if _reduce_motion:
		ghost.queue_free()
		return
	var t: Tween = ghost.create_tween()
	t.tween_property(ghost, "position", to.position, RETURN_SEC).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_callback(ghost.queue_free)


func _shrink_ghost(ghost: BlockView) -> void:
	if not is_instance_valid(ghost):
		return
	if _reduce_motion:
		ghost.queue_free()
		return
	ghost.pivot_offset = ghost.size * 0.5
	var t: Tween = ghost.create_tween()
	t.tween_property(ghost, "scale", Vector2(0.05, 0.05), SHRINK_SEC).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_callback(ghost.queue_free)


# =====================================================================================================================
# 선택 도구 띠 [빼기][복사][감싸기][풀기](§5.7) · 감싸기 고르기
# =====================================================================================================================

func _make_toolbar() -> GridContainer:
	var bar := GridContainer.new()
	bar.name = "SelectionTools"
	bar.columns = 2                              # 2×2 — 프로그램 영역(576 / Compact 424) 폭 안에(메모 N-F)
	bar.add_theme_constant_override(&"h_separation", 12)
	bar.add_theme_constant_override(&"v_separation", 12)
	bar.visible = false
	for spec: Array in [[&"remove", "trash.svg", "core.editor.tool.remove"], [&"copy", "copy.svg", "core.editor.tool.copy"],
			[&"wrap", "wrap.svg", "core.editor.tool.wrap"], [&"unwrap", "unwrap.svg", "core.editor.tool.unwrap"]]:
		var b := Button.new()
		b.name = "Tool_" + String(spec[0])
		b.text = String(spec[2])
		b.icon = BlockView.texture(BlockView.ICON_DIR + String(spec[1]))
		b.expand_icon = false
		b.theme_type_variation = &"SecondaryButton"
		b.custom_minimum_size = Vector2(64.0, 64.0)
		b.add_theme_constant_override(&"icon_max_width", 32)
		b.focus_mode = Control.FOCUS_NONE          # 누른 뒤에도 키 초점은 프로그램 영역에(Delete·Ctrl+D가 계속 된다)
		b.pressed.connect(_on_tool.bind(StringName(spec[0])))
		bar.add_child(b)
		_tools[spec[0]] = b
	return bar


func _update_toolbar() -> void:
	if _toolbar == null:
		return
	var show: bool = not _selected_id.is_empty() and not _locked and _drag.is_empty() and _ctx != null and _ctx.views.has(_selected_id)
	if not show:
		_toolbar.visible = false
		return
	var v: BlockView = _ctx.views[_selected_id] as BlockView
	if not is_instance_valid(v) or not v.is_inside_tree():
		_toolbar.visible = false
		return
	var node: ProgramNode = _program.find_node(_selected_id)
	var statement: bool = v.is_statement()
	(_tools[&"copy"] as Control).visible = statement
	(_tools[&"wrap"] as Control).visible = statement and not _wrappers().is_empty()
	(_tools[&"unwrap"] as Control).visible = node != null and WRAPPERS.has(node.block_id)
	_toolbar.visible = true
	_toolbar.size = _toolbar.get_combined_minimum_size()
	var head: Rect2 = _head_rect(v)
	var area: Rect2 = _program_rect()
	var y: float = head.position.y - v.badge_rise() - _toolbar.size.y - 8.0      # (P8-L) "!" 배지 위로
	if y < area.position.y:
		y = head.end.y + 8.0 + v.badge_gap                # (P8-E) 머리 아래 틈에 꼬리표(판단 까닭)가 있으면 그 아래로
	var x: float = clampf(head.position.x, area.position.x, maxf(area.position.x, area.end.x - _toolbar.size.x))
	_toolbar.position = Vector2(x, y)
	_toolbar.visible = head.end.y > area.position.y and head.position.y < area.end.y


func _wrappers() -> Array[PaletteItem]:
	var out: Array[PaletteItem] = []
	for it: PaletteItem in _items:
		if WRAPPERS.has(it.block_id) and it.enabled:
			out.append(it)
	return out


func _on_tool(action: StringName) -> void:
	if _selected_id.is_empty() or _program == null:
		return
	if _locked:
		_notice_locked(_rect_of(_toolbar))
		return
	var where: Rect2 = _rect_of(_toolbar)
	match action:
		&"remove":
			_delete_selected()
		&"copy":
			var r: Result = _program.apply(EditOp.duplicate_node(_selected_id))
			if not r.ok:
				_refuse_code(r.error.code, where)
			else:
				_snap(String(r.value))
		&"wrap":
			var ws: Array[PaletteItem] = _wrappers()
			if ws.size() == 1:
				_wrap_with(ws[0].block_id)
			elif ws.size() > 1:
				_open_wrap_menu(ws)
		&"unwrap":
			var r2: Result = _program.apply(EditOp.unwrap(_selected_id))
			if not r2.ok:
				_refuse_code(r2.error.code, where)
			else:
				_selected_id = ""
				_apply_marks()
				_update_toolbar()


func _delete_selected() -> void:
	if _selected_id.is_empty():
		return
	var v: BlockView = block_view(_selected_id)
	var where: Rect2 = _rect_of(v) if v != null else _rect_of(program_area)
	var ghost: BlockView = null
	if v != null and not _reduce_motion:
		var gctx := BlockView.Ctx.new()
		gctx.registry = _registry
		gctx.program = _program
		gctx.palette = _palette
		gctx.m = _m
		gctx.interactive = false
		ghost = BlockView.create(_program.find_node(_selected_id), gctx)
		ghost.name = "RemoveGhost"
	var before: int = block_count()
	var r: Result = _remove(_selected_id)
	if not r.ok:
		if ghost != null:
			ghost.free()
		_refuse_code(r.error.code, where)
		return
	_selected_id = ""
	if ghost != null:
		_layer.add_child(ghost)
		ghost.position = where.position
		ghost.size = ghost.get_combined_minimum_size()
		_shrink_ghost(ghost)
	_after_remove(before, where)
	_apply_marks()
	_update_toolbar()


func _wrap_with(wrapper: StringName) -> void:
	_wrap_menu.visible = false
	var ids := PackedStringArray([_selected_id])
	var r: Result = _program.apply(EditOp.wrap(ids, wrapper))
	if not r.ok:
		_refuse_code(r.error.code, _rect_of(_toolbar))
		return
	_select(String(r.value))
	_snap(String(r.value))


func _make_wrap_menu() -> PanelContainer:
	var pc := PanelContainer.new()
	pc.name = "WrapMenu"
	pc.theme_type_variation = &"ModalPanel"
	pc.visible = false
	var v := VBoxContainer.new()
	v.add_theme_constant_override(&"separation", 12)
	pc.add_child(v)
	var t := Label.new()
	t.text = "core.editor.wrap.title"
	t.theme_type_variation = &"BodyLabel"
	v.add_child(t)
	var row := HBoxContainer.new()
	row.name = "Choices"
	row.add_theme_constant_override(&"separation", 12)
	v.add_child(row)
	return pc


func _open_wrap_menu(ws: Array[PaletteItem]) -> void:
	var row: HBoxContainer = _wrap_menu.get_child(0).get_node("Choices") as HBoxContainer
	for c: Node in row.get_children():
		row.remove_child(c)
		c.queue_free()
	for it: PaletteItem in ws:
		var d: BlockDefinition = _registry.get_block(it.block_id)
		var cs: Array[Color] = BlockView.colors_of(d)
		var b := BlockView.Part.new(&"tool", &"tile")
		b.name = "Wrap_" + String(it.block_id)
		b.fill = cs[0]
		b.side = cs[1]
		b.min_size = Vector2(64.0, 64.0)
		b.set_pad(10.0, 5.0, 12.0, 11.0)
		b.payload = it.block_id
		b.handler = _on_wrap_choice
		b.add_child(BlockView.icon_stone(d.icon if d != null else "", 32.0))
		b.add_child(BlockView.name_label(d.name_key if d != null else "", cs[2], UiTokens.FONT_CAPTION + 2, true))
		row.add_child(b)
	_wrap_menu.visible = true
	_wrap_menu.size = _wrap_menu.get_combined_minimum_size()
	var tb: Rect2 = _rect_of(_toolbar)
	_wrap_menu.position = Vector2(clampf(tb.position.x, 0.0, maxf(0.0, size.x - _wrap_menu.size.x)),
			clampf(tb.end.y + 8.0, 0.0, maxf(0.0, size.y - _wrap_menu.size.y)))


## ⋯ 메뉴(§5.7 — 항목 「모두 지우기」 하나): 누르면 clear_requested(확인 대화 상자는 화면 루트)
func _make_more_menu() -> PanelContainer:
	var pc := PanelContainer.new()
	pc.name = "MoreMenu"
	pc.theme_type_variation = &"ModalPanel"
	pc.visible = false
	var b := BlockView.Part.new(&"tool", &"tool")
	b.name = "ClearAll"
	b.use_tokens(&"paper", &"disabled_bg")
	b.min_size = Vector2(64.0, 64.0)
	b.set_pad(12.0, 4.0, 16.0, 10.0)
	b.payload = &"clear_all"
	b.handler = _on_more_choice
	b.add_child(BlockView.icon_stone(BlockView.ICON_DIR + "trash.svg", 32.0))
	b.add_child(BlockView.name_label("core.editor.menu.clear_all", UiTokens.INK, UiTokens.FONT_CAPTION + 2))
	b.focus_exited.connect(func() -> void: _more_menu.visible = false)   # (0.2.2) 키보드 초점이 떠나면 메뉴도 닫힌다
	pc.add_child(b)
	return pc


func _open_more_menu() -> void:
	if _more_menu.visible:
		_more_menu.visible = false
		return
	var by_key: bool = program_area.more_button != null and program_area.more_button.has_focus()
	_more_menu.visible = true
	_more_menu.size = _more_menu.get_combined_minimum_size()
	var at: Rect2 = _rect_of(program_area.more_button) if program_area.more_button != null else _rect_of(program_area)
	_more_menu.position = Vector2(clampf(at.end.x - _more_menu.size.x, 0.0, maxf(0.0, size.x - _more_menu.size.x)),
			clampf(at.end.y + 8.0, 0.0, maxf(0.0, size.y - _more_menu.size.y)))
	if by_key:
		(_more_menu.get_child(0) as Control).grab_focus()   # (0.2.2 — RB-01) 키보드로 열면 「모두 지우기」에 초점(Enter = 누름 · Esc = 닫기)


## ⋯ 메뉴(시험·진단) — 항목 「모두 지우기」 = 이름 ClearAll
func more_menu() -> Control:
	return _more_menu


func _on_more_choice(part: Control, event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):          # (0.2.2 — RB-01) Esc = 메뉴 닫고 ⋯로
		part.accept_event()
		_more_menu.visible = false
		if program_area.more_button != null:
			program_area.more_button.grab_focus()
		return
	var go: bool = event.is_action_pressed(&"ui_accept")
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT \
			and not (event as InputEventMouseButton).pressed:
		go = true
	if not go:
		return
	part.accept_event()
	_more_menu.visible = false
	clear_requested.emit()


func _on_wrap_choice(part: Control, event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT \
			and not (event as InputEventMouseButton).pressed:
		part.accept_event()
		_wrap_with(StringName((part as BlockView.Part).payload))


# =====================================================================================================================
# 숫자 칩 말풍선 · 이름 고르기
# =====================================================================================================================

func _open_for_part(p: BlockView.Part) -> void:
	if _locked:
		_notice_locked(_rect_of(p))
		return
	var owner_node: ProgramNode = _program.find_node(p.node_id) if _program != null else null
	if owner_node != null and owner_node.locked:
		_refuse("core.editor.drop.locked", _rect_of(p), &"locked")   # 잠긴 블록은 입력도 못 바꾼다(ED-R3)
		return
	if _chip_prev == null and _program != null:
		_chip_prev = _program.get_cursor()                        # (0.2.2 — D-103 ③) 칩 고르기 시작 — 값 블록 없이 닫으면 여기로(칩 사이 이동은 그대로 둔다)
	_chip_armed = false
	var anchor: Rect2 = _rect_of(p)
	anchor.position -= _reveal_chip(p)                            # (0.2.2 — RB-06) 고른 칩이 넘김 칸 안에 보이게 — 말풍선은 넘긴 뒤 자리에
	if p.role == &"chip":
		var info: Dictionary = p.payload
		_popover_session += 1
		_chip_open = {"node_id": p.node_id, "param": p.param, "role": p.role}
		var at: SlotAddress = _chip_slot(p)                       # (0.2.1 — CD-2) 칩 = 탭 삽입 대상(ED-CUR3 — 커서가 그 자리)
		if at != null:
			_set_cursor(at.parent_id, at.slot, -1)               # 선택은 그대로(도구 띠·키보드 ↑↓ — 커서만 칩으로)
		else:
			_restore_chip_prev()                                  # 식을 받지 않는 칩 = 삽입 대상 아님(커서 = 열기 전 자리)
		popover.open(anchor, Rect2(Vector2.ZERO, size), p.node_id, p.param, int(info["value"]), int(info["min"]),
				int(info["max"]), CHIP_HINT_KEY if at != null and _value_block_fits(at) else "", _rect_of(palette_view),
				_room_left())
	elif p.role == &"name_chip":
		_chip_open = {"node_id": p.node_id, "param": p.param, "role": p.role}
		_restore_chip_prev()                                      # 이름 칩 = 삽입 대상 아님(커서 = 열기 전 자리)
		_open_picker(p, anchor)


# ---- (Core 0.2.2 — Queen D-103 ③) 칩 삽입 대상의 수명 ----

# ------------------------------------------------------------------ (P6-ED N-ED-07) 새 블록 맞이: "NEW" 리본 · 팔레트로 날아가기

const WELCOME_FLY_SEC: float = 0.4

## 새 블록 카드를 닫은 뒤(화면이 부른다): 그 블록 타일에 "NEW" 리본(처음 넣을 때까지) + (움직임 있으면) 카드 블록 자리(from_rects: id → Rect2 전역)에서
## 타일로 WELCOME_FLY_SEC 동안 날아가는 그림. 움직임 줄이기 = 날지 않음(리본만)
func welcome_blocks(block_ids: PackedStringArray, from_rects: Dictionary, reduce_motion: bool) -> void:
	for id: String in block_ids:
		if not _fresh.has(id):
			_fresh.append(id)
	palette_view.set_fresh(_fresh)
	if reduce_motion or not is_inside_tree():
		return
	var first: Control = null
	for id: String in block_ids:
		var tile: Control = palette_tile(StringName(id))
		if tile == null or not from_rects.has(id):
			continue
		if first == null:
			first = tile
		_welcome_fly(StringName(id), from_rects[id] as Rect2)
	if first != null:
		palette_view.reveal_tile(first)


## 지금 날아가는 그림(시험·진단)
func fly_ghosts() -> Array[Control]:
	var out: Array[Control] = []
	for g: Control in _welcome_ghosts:
		if is_instance_valid(g) and g.is_inside_tree():
			out.append(g)
	return out


## "NEW" 리본 블록(시험·진단)
func fresh_blocks() -> PackedStringArray:
	return _fresh.duplicate()


func _welcome_fly(block_id: StringName, from: Rect2) -> void:
	var def: BlockDefinition = _registry.get_block(block_id) if _registry != null else null
	var cs: Array[Color] = BlockView.colors_of(def)
	var g := BlockView.Part.new(&"deco", &"tile")
	g.name = "FlyGhost_" + String(block_id)
	g.fill = cs[0]
	g.side = cs[1]
	g.top_level = true
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.z_index = 10
	if def != null:
		g.add_child(BlockView.icon_stone(def.icon, 24.0))
	add_child(g)
	g.global_position = from.position
	g.size = from.size
	_welcome_ghosts.append(g)
	var tw: Tween = g.create_tween()
	tw.tween_method(_welcome_step.bind(g, block_id, from), 0.0, 1.0, WELCOME_FLY_SEC).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.finished.connect(_welcome_land.bind(g))


## 한 걸음: 타일 자리를 매번 다시 본다(넘겨 보이게 하는 중·다시 만든 타일도 따라감). 타일이 사라졌으면 그 자리에서 내린다
func _welcome_step(t: float, g: Control, block_id: StringName, from: Rect2) -> void:
	var tile: Control = palette_tile(block_id)
	if not is_instance_valid(g) or tile == null or not tile.is_inside_tree():
		return
	var to: Rect2 = tile.get_global_rect()
	g.global_position = from.position.lerp(to.position, t)
	g.size = from.size.lerp(to.size, t)


func _welcome_land(g: Control) -> void:
	_welcome_ghosts.erase(g)
	if is_instance_valid(g):
		g.queue_free()


## 처음 넣은 블록은 리본을 뗀다(프로그램에 그 블록이 하나라도 있으면)
func _drop_used_fresh() -> void:
	if _fresh.is_empty() or _program == null:
		return
	var keep: PackedStringArray = PackedStringArray()
	for id: String in _fresh:
		if _program.count_block(StringName(id)) == 0:
			keep.append(id)
	if keep.size() != _fresh.size():
		_fresh = keep
		palette_view.set_fresh(_fresh)


## (P6-ED — R-1) 칩 말풍선이 편집기 왼쪽 밖(보드 위)으로 나갈 수 있는 폭 = 화면 왼쪽 끝 여백(12)까지 — 팔레트를 덮지 않으려고 비켜 뜰 때
func _room_left() -> float:
	if not is_inside_tree():
		return 0.0
	return maxf(0.0, get_global_rect().position.x - 12.0)


## 커서를 칩을 열기 전 자리로(고르기는 계속 — 이름 칩·식을 받지 않는 칩으로 옮겨 갔을 때)
func _restore_chip_prev() -> void:
	if _chip_prev != null and _program != null:
		_program.set_cursor(_chip_prev)
		_cursor_dirty = 1


## 칩 고르기를 끝낸다. revert = 커서를 칩을 열기 전 자리로(값 블록을 넣지 않고 닫음). 넣었으면 false(연산이 정한 자리 그대로)
func _end_chip(revert: bool) -> void:
	if _chip_prev == null:
		_chip_armed = false
		return
	var prev: SlotAddress = _chip_prev
	_chip_prev = null
	_chip_armed = false
	if not popover.is_open() and not picker.is_open():
		_chip_open = {}
	if revert and _program != null:
		_program.set_cursor(prev)
		_cursor_dirty = 1


## 칩 고르기 중인가(말풍선이 열렸거나 팔레트로 옮겨 간 동안 — 시험·진단)
func is_chip_target_alive() -> bool:
	return _chip_prev != null


## 말풍선 없이 칩이 대상인가(팔레트로 옮겨 간 동안 — 시험·진단)
func is_chip_armed() -> bool:
	return _chip_armed


func _on_palette_focus_exited() -> void:
	if _chip_armed:
		_check_palette_left.call_deferred()           # 타일 누름도 잠깐 초점을 타일로 옮긴다(FOCUS_CLICK) — 이 사건이 끝난 뒤 판단


## 팔레트를 떠났나(초점이 팔레트·그 안 조각 밖 — Tab 등) = 닫기 — 칩을 열기 전 자리로
func _check_palette_left() -> void:
	if not _chip_armed or not is_inside_tree():
		return
	var f: Control = get_viewport().gui_get_focus_owner()
	if f == null or not (f == palette_view or palette_view.is_ancestor_of(f)):
		_end_chip(true)


## (0.2.1 — CD-2) 숫자 칩의 탭 삽입 자리: 블록 입력 칩 = 그 노드의 `input:<이름>` · 미리 채운 value_number 칩 = 그 value_number가 놓인 식 자리
## (식 칸·입력 — 바꿔 끼우기). 문장 목록 안 value_number(없는 꼴)·입력이 식을 받지 않으면 null(커서 그대로)
func _chip_slot(p: BlockView.Part) -> SlotAddress:
	if p == null or _program == null or p.role != &"chip":
		return null
	var a := SlotAddress.new()
	if String(p.slot).begins_with("input:"):
		var owner_node: ProgramNode = _program.find_node(p.node_id)
		var d: BlockDefinition = _registry.get_block(owner_node.block_id) if owner_node != null and _registry != null else null
		var ip: BlockDefinition.BlockInputParam = BlockRegistry.find_input(d, p.param) if d != null else null
		if ip == null or not ip.accepts_expression:
			return null
		a.parent_id = p.node_id
		a.slot = p.slot
		a.index = -1
		return a
	var where: SlotAddress = _program.address_of(p.node_id)
	if where == null or where.parent_id.is_empty() or where.index >= 0:
		return null
	a.parent_id = where.parent_id
	a.slot = where.slot
	a.index = -1
	return a


## 그 자리에 팔레트의 값·계산 블록(숫자 블록 말고)이 하나라도 들어가는가(켜짐과 상관없이 — 꺼진 타일은 누르면 이유 말풍선) — 칩 말풍선 안내 한 줄
func _value_block_fits(at: SlotAddress) -> bool:
	if _registry == null or _program == null:
		return false
	var parent: ProgramNode = _program.find_node(at.parent_id)
	if parent == null:
		return false
	for it: PaletteItem in _items:
		var d: BlockDefinition = _registry.get_block(it.block_id)
		if d == null or it.block_id == &"value_number" or not CHIP_VALUE_TYPES.has(d.block_type):
			continue
		if _registry.can_place(it.block_id, parent.block_id, at.slot).code == &"":
			return true
	return false


## (Core 0.2.2 — RB-06 이전 Phase 결함) 고른 칩이 프로그램 영역 넘김 칸 안에 보이게(세로·가로 — 긴 프로그램에서 칩이 화면 밖·가로 넘김 뒤에 있었다)
func _reveal_chip(p: Control) -> Vector2:
	if p != null and is_instance_valid(p) and p.is_inside_tree() and program_area.get_scroll().is_ancestor_of(p):
		return program_area.reveal(p, _reduce_motion)
	return Vector2.ZERO


func _reveal_control(c: Control) -> void:
	program_area.reveal(c, _reduce_motion)


## 넣은 블록(문장이면 머리, 식이면 그 알약 머리)이 보이게 — 다시 만든 뒤라 배치가 끝난 다음 틀에
func _reveal_node(node_id: String) -> void:
	var v: BlockView = block_view(node_id)
	if v != null and v.head != null:
		program_area.reveal_later(v.head, _reduce_motion)


## 지금 프로그램 영역의 숫자 칩(node_id·입력 이름 — 없으면 null)
func _chip_part(node_id: String, param: StringName) -> BlockView.Part:
	if _ctx == null:
		return null
	for v: Variant in _ctx.parts:
		var part: BlockView.Part = v as BlockView.Part
		if is_instance_valid(part) and part.role == &"chip" and part.node_id == node_id and part.param == param:
			return part
	return null


## (0.2.1 — CD-2 · UI_UX_SPEC §5.11) 말풍선·이름 고르기 안 Tab(+1)·Shift+Tab(−1): 같은 문장의 칩 차례(머리 줄 — 식 칸 안 식의 칩 포함)에서
## 다음·앞 칩을 연다(끝에서 처음으로). 칩이 하나면 그대로
func _on_chip_step(dir: int) -> void:
	if _chip_open.is_empty() or _program == null:
		return
	if dir < 0:
		_chip_to_palette()                            # (0.2.2 — D-103 ③) Shift+Tab = 팔레트로(칩 대상 그대로 — 값 블록 Enter = 칩 자리)
		return
	var stmt: String = _statement_id_of(String(_chip_open["node_id"]))
	var ring: Array[BlockView.Part] = _chip_ring(stmt)
	if ring.size() <= 1:
		return
	var i: int = -1
	for k: int in range(ring.size()):
		if ring[k].node_id == String(_chip_open["node_id"]) and ring[k].param == StringName(_chip_open["param"]) \
				and ring[k].role == StringName(_chip_open["role"]):
			i = k
			break
	var next: BlockView.Part = ring[posmod(i + dir, ring.size()) if i >= 0 else 0]
	_close_bubbles_keeping_target()
	_open_for_part(next)


## 말풍선·이름 고르기를 닫되 칩 고르기는 그대로(칩 사이 이동·팔레트로 — closed 받는 쪽이 대상을 건드리지 않음)
func _close_bubbles_keeping_target() -> void:
	if popover.is_open():
		_chip_keep = true
		popover.close()
	if picker.is_open():
		_chip_keep = true
		picker.close()
	_chip_keep = false


## (0.2.2 — D-103 ③) 말풍선 → 팔레트(키보드 Shift+Tab): 숫자 칩(식 자리)이면 그 칩이 대상인 채로 팔레트에 초점(말풍선은 닫음 — 칩은 노란 점선·
## 꼬리표로 남는다), 이름 칩이면 대상이 아니라 칩 고르기를 닫고(열기 전 자리) 팔레트로
func _chip_to_palette() -> void:
	var p: BlockView.Part = _chip_part(String(_chip_open["node_id"]), StringName(_chip_open["param"])) \
			if StringName(_chip_open.get("role", &"")) == &"chip" else null
	var target: bool = p != null and _chip_slot(p) != null
	_close_bubbles_keeping_target()
	if target:
		_chip_armed = true
	else:
		_end_chip(true)
	palette_view.grab_focus()


## 문장 블록의 칩 차례(그려진 머리 줄 차례 — 숫자 칩·이름 칩, 식 칸 안 식 블록의 칩까지 · 몸통 안 문장은 뺀다)
func _chip_ring(statement_id: String) -> Array[BlockView.Part]:
	var out: Array[BlockView.Part] = []
	var v: BlockView = block_view(statement_id)
	if v != null and v.head != null:
		_collect_chips(v.head, out)
	return out


func _collect_chips(n: Node, out: Array[BlockView.Part]) -> void:
	for c: Node in n.get_children():
		var part: BlockView.Part = c as BlockView.Part
		if part == null:
			continue
		if part.role == &"chip" or part.role == &"name_chip":
			out.append(part)
		elif part.role == &"socket":
			for k: Node in part.get_children():
				if k is BlockView and (k as BlockView).head != null:
					_collect_chips((k as BlockView).head, out)


## 노드가 속한 문장(목록 안에 있는 가장 가까운 자신·조상 — 없으면 "")
func _statement_id_of(node_id: String) -> String:
	var id: String = node_id
	while not id.is_empty():
		var a: SlotAddress = _program.address_of(id)
		if a == null:
			return ""
		if a.index >= 0:
			return id
		id = a.parent_id
	return ""


## (Core 0.2.2 — RB-02 이전 Phase 결함) 말풍선·이름 고르기 안 Delete·Backspace = 그 칩이 붙은 **알약**(식 블록 — 칩 자리·◇ 칸에 든 값·계산·감지·논리)을
## 뺀다: 이름 칩 = 그 블록(변수 알약) · 숫자 칩 = 그 숫자를 담은 가장 가까운 알약(계산 안 숫자 → 그 계산). 칩 자리는 숫자(블록 기본값)로, ◇ 칸은 빈칸으로
## 돌아온다(빼기 = 선택 Delete와 같은 remove_node — 되돌리기 1칸). 문장에 바로 붙은 칩(숫자·이름)이면 아무 일 없음. 커서 = 칩을 열기 전 자리
func _on_chip_remove_requested() -> void:
	if _chip_open.is_empty() or _program == null:
		return
	if _locked:
		_notice_locked(_rect_of(program_area))
		return
	var pill: String = _pill_of(String(_chip_open["node_id"]))
	if pill.is_empty():
		return
	var v: BlockView = block_view(pill)
	var where: Rect2 = _rect_of(v) if v != null else _rect_of(program_area)
	_close_bubbles_keeping_target()
	_chip_open = {}
	_end_chip(true)
	var before: int = block_count()
	var r: Result = _remove(pill)
	if not r.ok:
		_refuse_code(r.error.code, where)
	else:
		_after_remove(before, where)
	program_area.grab_focus()


## node_id부터 위로: 식 자리에 놓인(목록 밖) 블록 중 숫자 블록(value_number — 칩 자체)이 아닌 첫 것. 문장에 닿으면 ""
func _pill_of(node_id: String) -> String:
	var id: String = node_id
	while not id.is_empty():
		var a: SlotAddress = _program.address_of(id)
		if a == null or a.index >= 0 or a.parent_id.is_empty():
			return ""                                  # 문장(목록 안)·루트 — 알약이 아니다
		var n: ProgramNode = _program.find_node(id)
		if n != null and n.block_id != &"value_number":
			return id
		id = a.parent_id
	return ""


func _wheel_chip(p: BlockView.Part, delta: int) -> void:
	if _locked or _program == null:
		return
	var info: Dictionary = p.payload
	var nv: int = clampi(int(info["value"]) + delta, int(info["min"]), int(info["max"]))
	if nv != int(info["value"]):
		_program.apply(EditOp.set_param(p.node_id, p.param, nv, "wheel:%s:%s" % [p.node_id, String(p.param)]))


func _on_popover_value(value: int) -> void:
	if _program == null:
		return
	var r: Result = _program.apply(EditOp.set_param(popover.node_id, popover.param, value,
			"popover:%d:%s:%s" % [_popover_session, popover.node_id, String(popover.param)]))
	if not r.ok:
		_refuse_code(r.error.code, popover.panel_rect())
	else:
		sfx_cue.emit(&"param")


func _on_popover_closed() -> void:
	if _chip_keep:
		return                                        # (0.2.2) 편집기가 칩 사이·팔레트로 옮기며 닫음 — 대상은 그쪽이 정한다
	if popover.last_close_reason == ParamPopover.CLOSE_PASS and _chip_prev != null:
		_chip_armed = true                            # (0.2.2 — D-103 ③) 팔레트 누름 = 닫기가 아니다 — 그 누름(타일)이 칩 자리에 넣는다
		return
	_chip_open = {}
	_end_chip(true)                                   # (0.2.2 — D-103 ③) 값 블록 없이 닫음(Esc·Enter·바깥) = 칩을 열기 전 자리로
	program_area.grab_focus()


func _on_picker_closed() -> void:
	if _chip_keep:
		return
	if StringName(_chip_open.get("role", &"")) == &"name_chip":
		_chip_open = {}
	_end_chip(true)
	if is_inside_tree() and not _var_chip_return.is_empty() and _focus_variable_chip():
		return                                        # (P6-ED) 변수 칩 키보드 이름 바꾸기 — Esc·바깥으로 닫아도 그 칩으로
	if is_inside_tree() and get_viewport().gui_get_focus_owner() == null:
		program_area.grab_focus()                     # (0.2.2) Esc·바깥으로 닫아도 키보드 초점이 프로그램 영역에 남게(전에는 초점 없음 — 다음 Esc가 일시정지로)


func _open_picker(p: BlockView.Part, anchor: Rect2) -> void:
	var options: Array[Dictionary] = []
	var title: String = ""
	var kind: StringName = &""
	match p.param:
		&"label_key":
			kind = &"function"
			title = "core.editor.picker.function"
			for k: String in ProgramModel.FUNC_LABELS:
				options.append({"value": k, "label_key": k})
		&"function_id":
			kind = &"call"
			title = "core.editor.picker.call"
			for f: ProgramNode in _program.get_functions():
				var fid: String = str(f.params.get("function_id", ""))
				options.append({"value": fid, "label_key": str(f.params.get("label_key", ""))})
		&"variable_id":
			kind = &"var_ref"
			title = "core.editor.picker.var_ref"
			for v: VariableDecl in _program.get_variables():
				options.append({"value": v.variable_id, "label_key": v.label_key})
	if options.is_empty():
		return
	picker.set_meta(&"target", {"kind": kind, "node_id": p.node_id, "param": p.param})
	picker.open(anchor, Rect2(Vector2.ZERO, size), kind, title, options, String(p.payload))


func _on_variable_pressed(variable_id: String, chip: Control) -> void:
	if _locked:
		_notice_locked(_rect_of(chip))
		return
	var options: Array[Dictionary] = []
	for k: String in BlockView.VAR_LABELS:
		options.append({"value": k, "label_key": k})
	var current: String = BlockView.variable_label(_program, variable_id)
	_var_chip_return = variable_id if chip.has_focus() else ""   # (P6-ED) 키보드로 열었으면 닫힌 뒤 초점을 그 변수 칩으로
	picker.set_meta(&"target", {"kind": &"variable", "node_id": variable_id, "param": &""})
	picker.open(_rect_of(chip), Rect2(Vector2.ZERO, size), &"variable", "core.editor.picker.variable", options, current)


func _on_picked(value: String) -> void:
	if _program == null or not picker.has_meta(&"target"):
		return
	var t: Dictionary = picker.get_meta(&"target")
	var r: Result
	if StringName(t["kind"]) == &"variable":
		r = _program.apply(EditOp.set_variable_label(String(t["node_id"]), value))
	else:
		r = _program.apply(EditOp.set_param(String(t["node_id"]), StringName(t["param"]), value))
	if not r.ok:
		_refuse_code(r.error.code, _rect_of(program_area))
	if not _focus_variable_chip():
		program_area.grab_focus()


## (P6-ED) 변수 칩에서 키보드로 연 이름 고르기가 닫히면 초점 = 그 변수 칩(띠를 다시 만들었으면 새 칩). 했으면 true
func _focus_variable_chip() -> bool:
	var id: String = _var_chip_return
	_var_chip_return = ""
	if id.is_empty():
		return false
	var c: Control = program_area.variables_band.get_node_or_null(NodePath("Var_" + id)) as Control
	if c == null or not c.is_visible_in_tree():
		return false
	c.grab_focus()
	return true


# =====================================================================================================================
# 머리줄 — 되돌리기 · 다시하기 · 기록하기 · 변수 만들기
# =====================================================================================================================

func _on_header_action(action: StringName) -> void:
	if _program == null:
		return
	_end_chip(true)                                   # (0.2.2 — D-103 ③) 머리줄 도구 = 프로그램 영역 다른 곳 — 칩 고르기 끝
	match action:
		&"undo", &"redo":
			if _locked:
				_notice_locked(_rect_of(program_area.undo_button))
				return
			var ok: bool = _program.undo() if action == &"undo" else _program.redo()
			if ok:
				_flash_changed()
		&"record":
			_record = not _record
			program_area.set_record(_record)
			record_toggled.emit(_record)
		&"more":
			if _locked:
				_notice_locked(_rect_of(program_area))
				return
			_open_more_menu()
		&"make_variable":
			if _locked:
				_notice_locked(_rect_of(program_area.variables_band))
				return
			var used: Dictionary = {}
			for v: VariableDecl in _program.get_variables():
				used[v.label_key] = true
			var label: String = ""
			for k: String in BlockView.VAR_LABELS:
				if not used.has(k):
					label = k
					break
			var had_focus: bool = _header_tool_has_focus(&"make_variable")
			var r: Result = _program.apply(EditOp.declare_variable(label, 0))
			if not r.ok:
				_refuse_code(r.error.code, _rect_of(program_area.variables_band))
			elif had_focus:
				# (0.2.2 — RB-01) 키보드로 눌렀으면 초점을 잃지 않게: 띠를 다시 만들었다 — 새 「변수 만들기」(남은 자리가 있으면), 없으면 프로그램 영역
				var mk: Control = program_area.variables_band.get_node_or_null(^"MakeVariable") as Control
				if mk != null:
					mk.grab_focus()
				else:
					program_area.grab_focus()


func _flash_changed() -> void:
	sfx_cue.emit(&"undo")
	if _ctx == null:
		return
	for v: Variant in _ctx.views.values():
		if is_instance_valid(v):
			_flash(v as BlockView)
			break


# =====================================================================================================================
# ▶ 해 보기(즉시 실행 — CE §11 IX-1) · ● 기록하기(§11.4)
# =====================================================================================================================

func _input(event: InputEvent) -> void:
	if _chip_armed and event is InputEventMouseButton and (event as InputEventMouseButton).pressed and is_visible_in_tree():
		# (0.2.2 — D-103 ③) 칩이 대상인 채 팔레트로 옮겨 간 동안 팔레트 밖 누름(머리줄 도구·변수 띠·제어 바·보드 …) = 닫기 — 열기 전 자리로
		if not palette_view.get_global_rect().has_point((event as InputEventMouseButton).global_position):
			_end_chip(true)
	if not (event is InputEventMouseMotion) or _locked or not _drag.is_empty() or _program == null or not is_visible_in_tree():
		return
	var at: Vector2 = get_global_transform_with_canvas().affine_inverse() * (event as InputEventMouseMotion).global_position
	_hover_try(at)


## 마우스를 올린 팔레트 타일·프로그램 문장 블록 끝에 "▶ 해 보기"(48×48). 실행 중 숨김(IX-R1)
func _hover_try(at: Vector2) -> void:
	if _try.visible and _rect_of(_try).grow(4.0).has_point(at):
		return
	var target: Variant = null
	var anchor := Rect2()
	for t: BlockView.Part in palette_view.tiles:
		if not is_instance_valid(t) or not t.is_visible_in_tree():
			continue
		var r: Rect2 = _rect_of(t)
		var it: PaletteItem = t.payload as PaletteItem
		if r.has_point(at) and it != null and it.enabled and _runnable(it.block_id) and _rect_of(palette_view).has_point(at):
			target = it
			anchor = Rect2(r.end.x - 56.0, r.position.y + (r.size.y - 6.0 - 48.0) * 0.5, 48.0, 48.0)
			break
	if target == null and _ctx != null and _program_rect().has_point(at):
		for id: Variant in _ctx.views.keys():
			var v: BlockView = _ctx.views[id] as BlockView
			if not is_instance_valid(v) or not v.is_statement() or not _runnable(v.block_id):
				continue
			var hr: Rect2 = _head_rect(v)
			if hr.has_point(at):
				target = String(id)
				anchor = Rect2(hr.end.x + 6.0, hr.position.y + (hr.size.y - 6.0 - 48.0) * 0.5, 48.0, 48.0)
	if target == null:
		_try.visible = false
		_try_target = null
		return
	_try_target = target
	_try.position = anchor.position
	_try.size = anchor.size
	_try.visible = true


func _runnable(block_id: StringName) -> bool:
	var d: BlockDefinition = _registry.get_block(block_id) if _registry != null else null
	return d != null and BlockRegistry.STATEMENT_TYPES.has(d.block_type)


## 해 보기를 누름 — 팔레트 블록이면 임시 ID(기록 중이면 커서 자리에 넣기도), 프로그램 블록이면 같은 node_id(강조되게)
func _try_now() -> void:
	if _locked or _try_target == null or _program == null:
		return
	var program: ProgramModel = null
	if _try_target is PaletteItem:
		var it: PaletteItem = _try_target as PaletteItem
		var added: String = ""
		if _record:
			var tile: Control = palette_view.find_tile(it.block_id, str(it.preset_params.get("function_id", "")))
			added = _tap_add(it, tile if tile != null else _try)
		# 기록 중이면 넣은 블록 그대로(같은 node_id — 넣은 블록이 강조된다, R-α A6 · CE §11.4), 아니면 임시 ID
		program = instant_program_for_node(added) if not added.is_empty() else instant_program_for_item(it)
	else:
		program = instant_program_for_node(String(_try_target))
	_try.visible = false
	if program != null:
		instant_requested.emit(program)


## IX-1: 블록 하나로 만든 프로그램 — 프로그램 안 블록(같은 node_id, 깊은 복사). 부르는 함수(와 그 함수가 부르는 함수)만 함께
func instant_program_for_node(node_id: String) -> ProgramModel:
	var d: Dictionary = _program.to_dict()
	var raw: Dictionary = _find_raw(d.get("main", []), node_id)
	if raw.is_empty():
		raw = _find_raw(d.get("functions", []), node_id)
	if raw.is_empty():
		return null
	d["main"] = [raw.duplicate(true)]
	d["functions"] = _reachable_functions(d, raw)
	var r: Result = ProgramModel.from_dict(d)
	return r.value as ProgramModel if r.ok else null


## IX-1: 팔레트 블록 — 임시 ID(이 프로그램의 next_node_seq부터 — 실제 블록과 겹치지 않음), 자동 채움은 모델(§3.6). max_blocks는 적용 안 함(IX-2)
func instant_program_for_item(item: PaletteItem) -> ProgramModel:
	var d: Dictionary = _program.to_dict()
	d["main"] = []
	var r: Result = ProgramModel.from_dict(d)
	if not r.ok:
		return null
	var m: ProgramModel = r.value
	m.set_edit_context(_registry, null, _limits)
	var at := SlotAddress.new()
	at.parent_id = ""
	at.slot = &"main"
	at.index = 0
	var ins: Result = m.apply(EditOp.insert_node(_template(item), at))
	if not ins.ok:
		return null
	var out: Dictionary = m.to_dict()
	out["functions"] = _reachable_functions(out, (out["main"] as Array)[0] as Dictionary)
	var r2: Result = ProgramModel.from_dict(out)
	return r2.value as ProgramModel if r2.ok else null


static func _find_raw(list: Variant, node_id: String) -> Dictionary:
	if typeof(list) != TYPE_ARRAY:
		return {}
	for n: Variant in (list as Array):
		if typeof(n) != TYPE_DICTIONARY:
			continue
		var nd: Dictionary = n
		if String(nd.get("node_id", "")) == node_id:
			return nd
		for k: String in ["body", "then", "else"]:
			var f: Dictionary = _find_raw(nd.get(k, null), node_id)
			if not f.is_empty():
				return f
		for k2: String in ["condition", "value", "left", "right", "operand"]:
			if typeof(nd.get(k2, null)) == TYPE_DICTIONARY:
				var f2: Dictionary = _find_raw([nd[k2]], node_id)
				if not f2.is_empty():
					return f2
		var params: Variant = nd.get("params", {})
		if typeof(params) == TYPE_DICTIONARY:
			for pv: Variant in (params as Dictionary).values():
				if typeof(pv) == TYPE_DICTIONARY:
					var f3: Dictionary = _find_raw([pv], node_id)
					if not f3.is_empty():
						return f3
	return {}


static func _calls_in(n: Variant, out: PackedStringArray) -> void:
	if typeof(n) == TYPE_ARRAY:
		for c: Variant in (n as Array):
			_calls_in(c, out)
		return
	if typeof(n) != TYPE_DICTIONARY:
		return
	var nd: Dictionary = n
	if String(nd.get("block_id", "")) == "function_call":
		var params: Variant = nd.get("params", {})
		if typeof(params) == TYPE_DICTIONARY:
			var fid: String = str((params as Dictionary).get("function_id", ""))
			if not fid.is_empty() and not out.has(fid):
				out.append(fid)
	for k: String in ["body", "then", "else", "condition", "value", "left", "right", "operand"]:
		_calls_in(nd.get(k, null), out)


static func _reachable_functions(d: Dictionary, root: Dictionary) -> Array:
	var want := PackedStringArray()
	_calls_in(root, want)
	var defs: Dictionary = {}
	for f: Variant in (d.get("functions", []) as Array):
		if typeof(f) == TYPE_DICTIONARY:
			var params: Variant = (f as Dictionary).get("params", {})
			if typeof(params) == TYPE_DICTIONARY:
				defs[str((params as Dictionary).get("function_id", ""))] = f
	var i: int = 0
	while i < want.size():
		if defs.has(want[i]):
			_calls_in(defs[want[i]], want)
		i += 1
	var out: Array = []
	for f: Variant in (d.get("functions", []) as Array):
		if typeof(f) == TYPE_DICTIONARY:
			var params2: Variant = (f as Dictionary).get("params", {})
			if typeof(params2) == TYPE_DICTIONARY and want.has(str((params2 as Dictionary).get("function_id", ""))):
				out.append((f as Dictionary).duplicate(true))
	return out


# =====================================================================================================================
# 키보드만으로 편집(§5.11) — 포커스 = 팔레트 또는 프로그램 영역(Tab으로 오감). 키는 거기서 여기로 올라온다
# =====================================================================================================================

## Godot 4의 키 입력은 초점 컨트롤에만 간다(부모로 올라가지 않음) — 팔레트·프로그램 영역이 key_handler로 넘긴다
func _on_area_key(event: InputEvent) -> bool:
	if not (event is InputEventKey) or not (event as InputEventKey).pressed or _program == null:
		return false
	return _handle_key(event as InputEventKey)


func _handle_key(k: InputEventKey) -> bool:
	if k.is_action_pressed(&"edit_undo", false, true) and not k.shift_pressed:
		_on_header_action(&"undo")
		return true
	if k.is_action_pressed(&"edit_redo", false, true):
		_on_header_action(&"redo")
		return true
	var in_palette: bool = palette_view.has_focus()
	var in_program: bool = program_area.has_focus()
	if in_palette:
		match k.keycode:
			KEY_UP:
				palette_view.move_keyboard(-1)
				return true
			KEY_DOWN:
				palette_view.move_keyboard(1)
				return true
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				var t: BlockView.Part = palette_view.keyboard_tile()
				if t != null:
					_tap_add(t.payload as PaletteItem, t)
				return true
		return false
	if not in_program:
		return false
	if k.is_action_pressed(&"edit_move_up", false, true):
		_move_selected(-1)
		return true
	if k.is_action_pressed(&"edit_move_down", false, true):
		_move_selected(1)
		return true
	if k.is_action_pressed(&"edit_duplicate", false, true):
		_on_tool(&"copy")
		return true
	if k.keycode == KEY_DELETE or k.keycode == KEY_BACKSPACE:
		if _locked:
			_notice_locked(_rect_of(program_area))
		else:
			_delete_selected()
		return true
	match k.keycode:
		KEY_UP:
			_select_step(-1)
			return true
		KEY_DOWN:
			_select_step(1)
			return true
		KEY_RIGHT:
			_step_into()
			return true
		KEY_LEFT:
			_step_out()
			return true
		KEY_ENTER, KEY_KP_ENTER:
			_open_first_chip()
			return true
		KEY_ESCAPE:
			if not _selected_id.is_empty() or _start_picked:
				_select("")
				_apply_marks()
				return true
	return false


## 문서 순서의 문장 블록(main → functions, 앞순서)
func _statement_order() -> PackedStringArray:
	var out := PackedStringArray()
	if _program == null:
		return out
	for n: ProgramNode in _program.get_main():
		_collect_statements(n, out)
	for n: ProgramNode in _program.get_functions():
		_collect_statements(n, out)
	return out


func _collect_statements(n: ProgramNode, out: PackedStringArray) -> void:
	out.append(n.node_id)
	for s: String in ProgramNode.LIST_SLOTS:
		for c: ProgramNode in n.get_list(s):
			_collect_statements(c, out)


## ↑↓ 정지점 = [🚩 시작 발판] + 문서 순서의 문장 블록. (Core 0.2.2 — Q-F2-5 important) 시작 발판을 고르면 블록 선택 없이 커서 = main 처음(빈 main ·
## 첫 블록 앞) — 전에는 키보드로 main 처음에 닿을 길이 없어, 함수를 먼저 만들고 그 몸통을 쌓으면(커서가 함수 몸통) 빈 main으로 돌아갈 수 없었다(막다른 곳).
## 빈 몸통(반복·만약·함수)은 그 블록을 고르고 →(그대로)
func _select_step(dir: int) -> void:
	var order: PackedStringArray = _statement_order()
	var i: int = 0 if _start_picked else (order.find(_selected_id) + 1 if not _selected_id.is_empty() and order.has(_selected_id) else -1)
	i = (mini(1, order.size()) if dir > 0 else order.size()) if i < 0 else clampi(i + dir, 0, order.size())
	if i == 0:
		_select_start()
		return
	program_area.note_user_scroll()                   # (P8-E ⑦) 키보드로 둘러보는 것도 직접 넘김 — 자동 넘김이 바로 되돌리지 않게
	_select(order[i - 1])
	if _ctx != null and _ctx.views.has(order[i - 1]):
		program_area.ensure_visible((_ctx.views[order[i - 1]] as BlockView).head, _reduce_motion)


## (0.2.2 — Q-F2-5) 키보드로 🚩 시작 발판 고르기 = 마우스로 시작 발판 누름과 같음(커서 = main 처음) + 고른 모습(흰 테두리)
func _select_start() -> void:
	_select("")
	_set_cursor("", &"main", 0)
	_start_picked = true
	_apply_marks()
	if program_area.start_tile != null:
		program_area.ensure_visible(program_area.start_tile, _reduce_motion)


## 키보드로 시작 발판을 골랐나(시험·진단)
func is_start_picked() -> bool:
	return _start_picked


## → = ㄷ자 몸통 안으로(커서 = 첫 몸통 처음, 안에 블록이 있으면 그 첫 블록 선택)
func _step_into() -> void:
	var n: ProgramNode = _program.find_node(_selected_id) if not _selected_id.is_empty() else null
	var d: BlockDefinition = _registry.get_block(n.block_id) if n != null else null
	if d == null:
		return
	for sd: BlockDefinition.BlockSlotDef in d.slots:
		if sd.kind == &"statements":
			var inner: Array[ProgramNode] = n.get_list(String(sd.name))
			if inner.is_empty():
				_selected_id = ""
				_apply_marks()
				_update_toolbar()
				_set_cursor(n.node_id, sd.name, 0)
			else:
				_select(inner[0].node_id)
			return


## ← = 밖으로(감싼 블록 선택 — 커서는 그 뒤)
func _step_out() -> void:
	if _selected_id.is_empty():
		var cur: SlotAddress = _program.get_cursor()
		if not cur.parent_id.is_empty():
			_select(cur.parent_id)
		return
	var a: SlotAddress = _program.address_of(_selected_id)
	if a != null and not a.parent_id.is_empty():
		_select(a.parent_id)


## Alt+↑/↓ — 같은 목록에서 한 칸(move_node — 같은 목록 안 index 보정은 모델)
func _move_selected(dir: int) -> void:
	if _selected_id.is_empty():
		return
	if _locked:
		_notice_locked(_rect_of(program_area))
		return
	var a: SlotAddress = _program.address_of(_selected_id)
	if a == null or a.index < 0:
		return
	var to := SlotAddress.new()
	to.parent_id = a.parent_id
	to.slot = a.slot
	to.index = a.index - 1 if dir < 0 else a.index + 2
	if to.index < 0:
		return
	var r: Result = _program.apply(EditOp.move_node(_selected_id, to))
	if not r.ok:
		_refuse_code(r.error.code, _rect_of(program_area))
	else:
		_select(_selected_id)


## Enter(프로그램 영역): 선택 블록의 칩 차례(머리 줄 — 칩 자리·◇ 칸에 든 알약의 칩까지, _chip_ring) 첫 칩을 연다. (Core 0.2.2 — RB-02 이전 Phase 결함)
## 전에는 그 블록에 **바로** 붙은 칩만 찾아, 칩 자리에 변수 알약이 들어간 문장(앞으로 가기 칸 수 = 변수)에서 Enter가 아무것도 열지 않았다 — 알약을
## 키보드로 빼거나 바꿀 길이 없었다. 칩이 하나도 없고 ◇ 칸에 알약만 있으면(만약 ◇ = 감지) 그 알약을 고른다(Delete = 빼기 · ← = 문장으로)
func _open_first_chip() -> void:
	if _selected_id.is_empty() or _ctx == null:
		return
	var ring: Array[BlockView.Part] = _chip_ring(_selected_id)
	if not ring.is_empty():
		_open_for_part(ring[0])
		return
	var pill: String = _first_pill(_selected_id)
	if not pill.is_empty():
		_selected_id = pill
		_wrap_menu.visible = false
		_apply_marks()
		_update_toolbar()
		var pv: BlockView = block_view(pill)
		if pv != null:
			_reveal_control(pv.head)


## 그 블록 머리 줄의 첫 식 칸(칩 자리·◇)에 든 알약 node_id(없으면 "")
func _first_pill(node_id: String) -> String:
	var v: BlockView = block_view(node_id)
	if v == null or v.head == null:
		return ""
	for c: Node in v.head.get_children():
		var part: BlockView.Part = c as BlockView.Part
		if part == null or part.role != &"socket":
			continue
		for k: Node in part.get_children():
			if k is BlockView and (k as BlockView).head != null:
				return (k as BlockView).head.node_id
	return ""


# =====================================================================================================================
# 안내 말풍선 — 거절 이유(core.editor.drop.<code> · 탭 거절) · 잠금("멈추고 고쳐 볼까?" + [멈추기]) · 여러 개 뺌(+ [되돌리기])
# =====================================================================================================================

func _make_bubble() -> PanelContainer:
	var pc := PanelContainer.new()
	pc.name = "Bubble"
	pc.theme_type_variation = &"ModalPanel"
	pc.visible = false
	pc.mouse_filter = Control.MOUSE_FILTER_STOP
	var h := HBoxContainer.new()
	h.add_theme_constant_override(&"separation", 12)
	pc.add_child(h)
	_bubble_text = LocText.new()
	_bubble_text.theme_type_variation = &"BodyLabel"
	_bubble_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_bubble_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bubble_text.custom_minimum_size = Vector2(200.0, 0.0)
	h.add_child(_bubble_text)
	_bubble_button = Button.new()
	_bubble_button.name = "BubbleAction"
	_bubble_button.theme_type_variation = &"SecondaryButton"
	_bubble_button.custom_minimum_size = Vector2(160.0, 64.0)
	_bubble_button.focus_mode = Control.FOCUS_NONE
	_bubble_button.pressed.connect(_on_bubble_button)
	h.add_child(_bubble_button)
	return pc


## 한 단계 꼬리표(show_step_info): [그림][문장] — 밝은 말풍선 바탕(UX-A05 대비 = 본문 글자 × 패널 바탕)
func _make_step_badge() -> PanelContainer:
	var pc := PanelContainer.new()
	pc.name = "StepBadge"
	pc.theme_type_variation = &"BubblePanel"
	pc.visible = false
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := HBoxContainer.new()
	h.add_theme_constant_override(&"separation", 8)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(h)
	_step_badge_icon = TextureRect.new()
	_step_badge_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_step_badge_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_step_badge_icon.custom_minimum_size = Vector2(28.0, 28.0)
	_step_badge_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(_step_badge_icon)
	_step_badge_text = LocText.new()
	_step_badge_text.name = "StepText"
	_step_badge_text.theme_type_variation = &"BodyLabel"
	_step_badge_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_step_badge_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_step_badge_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(_step_badge_text)
	return pc


## 지금 몇 번째 바퀴인가. (P8-E — 이전 결함) 반복 머리는 다 돌고 **나갈 때도** 한 번 더 들러 StepInfo.iteration이 전체 + 1이 된다 — 그대로 보이면
## "2번 중 3번째"라는 없는 바퀴가 나온다. 나가는 머리 = 마지막 바퀴(꼬리 "2/2"와 같은 규칙 — note_run_step)
static func round_of(info: StepInfo) -> int:
	return mini(info.iteration, info.iteration_total) if info.iteration_total > 0 else info.iteration


## 꼬리표 문장 고르기 → [키, 인수, 그림 경로]. 보일 것이 없으면 키 ""
static func step_badge_content(info: StepInfo) -> Array:
	if info == null or info.statement_id.is_empty():
		return ["", {}, ""]
	if info.condition != null and info.condition.statement_id == info.statement_id:
		var why: Array = condition_content(info.condition)
		if not String(why[0]).is_empty():
			return why
	if info.iteration > 0 and info.iteration_total != 0:
		if info.iteration_total < 0:
			return ["core.debug.loop.forever", {"n": info.iteration}, "res://assets/ui/icons/ui/marker_repeat.svg"]
		return ["core.debug.loop.times", {"n": info.iteration_total, "i": round_of(info)}, "res://assets/ui/icons/ui/marker_repeat.svg"]
	if info.call_stack.size() > 1:                       # call_stack = ["main", 함수…](VM get_call_stack) — main만이면 함수 안이 아니다
		return ["core.ui.step.in_function", {}, BlockView.ICON_DIR + "functions.svg"]
	return ["", {}, ""]


## 판단 설명 트리 → 아이가 읽는 한 문장 [키, 인수, 그림 경로](한 단계 꼬리표 · (P8-E ④) 눌러 연 까닭이 같이 쓴다). 보일 것이 없으면 키 ""
static func condition_content(c: ConditionExplanation) -> Array:
	if c == null or c.nodes.is_empty():
		return ["", {}, ""]
	var leaf: Dictionary = c.nodes[_evidence_at(c.nodes, 0)]
	var key: String = String(leaf.get("reason_key", ""))
	if key.is_empty():
		return ["", {}, ""]
	var args: Variant = leaf.get("args", {})
	var yes: bool = bool(leaf.get("value", c.value))                       # 그림 = 그 근거 문장의 예/아니요(문장과 같게)
	return [key, args if args is Dictionary else {}, BlockView.answer_icon(yes)]


## 그 판단이 **그렇게 나온 까닭**이 되는 노드(감지·비교)의 차례. nodes = 조건 식의 앞순서(ConditionExplanation). (P8-E — 이전 결함) 전에는 가장 깊은 감지를
## 언제나 골라서 "앞이 막혔나 **또는** 연료 < 3"이 연료 때문에 '예'일 때도 "앞 칸으로 갈 수 있어서 '아니요'"라고 했다. 이제:
##   그리고 = '아니요'면 아니요인 쪽 · 또는 = '예'면 예인 쪽 · 둘 다 까닭이면 감지가 있는 쪽(뒤 우선) · 반대로 = 안쪽 물음
static func _evidence_at(nodes: Array[Dictionary], i: int) -> int:
	var kind: String = String(nodes[i].get("block_id", ""))
	if i + 1 >= nodes.size():
		return i
	if kind == "logic_not":
		return _evidence_at(nodes, i + 1)
	if kind != "logic_and" and kind != "logic_or":
		return i
	var l: int = i + 1
	var r: int = _after_expr(nodes, l)
	if r >= nodes.size():
		return _evidence_at(nodes, l)
	var said: bool = bool(nodes[i].get("value", false))
	var left: int = _evidence_at(nodes, l)
	var right: int = _evidence_at(nodes, r)
	if bool(nodes[l].get("value", false)) != said:
		return right
	if bool(nodes[r].get("value", false)) != said:
		return left
	return right if String(nodes[right].get("block_id", "")).begins_with("sense_") else left


## 앞순서에서 i에서 시작하는 식 하나의 다음 차례
static func _after_expr(nodes: Array[Dictionary], i: int) -> int:
	var open: int = 1
	while open > 0 and i < nodes.size():
		var kind: String = String(nodes[i].get("block_id", ""))
		open += (2 if kind.begins_with("compare_") or kind.begins_with("op_") or kind == "logic_and" or kind == "logic_or" else
				(1 if kind == "logic_not" else 0)) - 1
		i += 1
	return i


## 꼬리표 자리(R-β B3 — 다른 블록 머리·「시작」·"내 코드"를 가리지 않는다): ① 그 머리 오른쪽(프로그램 영역 안, 남는 폭에 맞춰 줄바꿈 — 머리 줄 높이
## 안에 들어갈 때) ② 아니면 그 블록 머리 **아래에 틈을 열고**(BlockView.set_badge_gap — 아래 블록·몸통이 그만큼 내려간다) 그 틈에 놓는다
func _place_step_badge() -> void:
	if _step_badge == null:
		return
	var content: Array = condition_content(_reason) if _reason != null else step_badge_content(_step_info)
	_badge_id = _reason.statement_id if _reason != null else (_step_info.statement_id if _step_info != null else "")
	_badge_is_note = false
	if _reason == null and not _failure.is_empty():
		var failed: String = failed_node_id()                            # (P8-L) 실패한 블록 옆 말풍선 — 끝난 뒤에는 멈췄던 단계의 꼬리표보다 이것이 먼저
		if not failed.is_empty():
			var note: Array = _failure["note"]
			content = note if not note.is_empty() else ["", {}, ""]
			_badge_id = _statement_id_of(failed)
			_badge_is_note = true
	var key: String = content[0]
	if key == "core.ui.step.in_function" and _caller_ids.has(_badge_id):
		key = ""                                       # (P8-E ⑤) 부르기 블록에는 "⤵ 함수 실행 중"이 이미 같은 말을 한다 — 둘을 겹치지 않는다
	var view: BlockView = null
	if not key.is_empty() and _ctx != null and _ctx.views.has(_badge_id):
		view = _ctx.views[_badge_id] as BlockView
	if view == null or not is_instance_valid(view.head) or not view.head.is_visible_in_tree():
		_step_badge.visible = false
		_badge_mode = &""
		_set_badge_gap(null, 0.0)
		return
	_step_badge_text.set_key(key, NameArgs.localize(content[1] as Dictionary, _program))    # 변수 이름 인수 = 그림 이름(Q-L1)
	_step_badge_icon.texture = BlockView.texture(String(content[2]))
	var near: Rect2 = _head_rect(view)
	var area: Rect2 = _program_rect()
	# ① 오른쪽: 남는 폭(최소 160)에 맞춰 줄바꿈, 높이가 머리 줄 + 틈 안이면
	var room: float = area.end.x - near.end.x - 8.0 - 8.0
	if room >= 160.0 and not _badge_is_note:           # (P8-L) 실패 말풍선은 언제나 머리 아래 틈 — 끝난 뒤에는 "▶ 여기" 꼬리표가 머리 오른쪽 아래에 있다
		_size_step_badge(room)
		if _step_badge.size.y <= near.size.y + 8.0:
			_set_badge_gap(null, 0.0)
			_badge_mode = &"right"
			_follow_step_badge()
			return
	# ② 머리 아래 틈: 폭 = 프로그램 영역 안(머리 왼쪽부터)
	_size_step_badge(maxf(160.0, area.end.x - near.position.x - 8.0))
	_badge_mode = &"gap"
	var hang: float = view.tag_hang()                  # (P8-E) 머리 아래로 나온 꼬리표("= 6" · "함수 실행 중")를 비켜서
	_set_badge_gap(view, _step_badge.size.y + 10.0 + hang + view.grow_margin().y)     # 틈이 열린 뒤(컨테이너 정렬 — 다음 프레임) 머리 자리가 바뀌면 _process가 따라간다
	_keep_step_in_view()                               # 틈이 보이는 곳 아래로 나가면 올려 보인다(배치가 끝난 뒤)
	_follow_step_badge()


## 지금 꼬리표가 붙은 블록(+ 머리 아래 꼬리표 틈)과 "다음" 블록이 보이게 — 배치가 끝난 뒤에 한 번. (P8-E — 이전 결함) 전에는 그 자리에서 바로 넘겨서,
## 멀리 있는 블록(함수 몸통)으로 자동 넘김이 막 일어난 틀에는 **넘기기 전 자리**로 셈해 한 번 더 넘어갔다(움직임 줄이기에서 지금 블록이 화면 밖으로)
func _keep_step_in_view() -> void:
	var id: String = _badge_id if _badge_mode != &"" else _highlight_id
	if _reason != null and not _reason_opening:
		return                                          # (BUG-0122) 열어 둔 까닭의 문장이 새 판단으로 바뀐 것뿐 — 화면은 지금 도는 블록(highlight)이나 아이가 정한다
	if _reason == null and not failed_node_id().is_empty():
		return                                          # (BUG-0134) 실패한 블록은 결과가 정해질 때 한 번 보였다(show_later — §6.8-2). 그 뒤로는 아이가 보는 자리 그대로 — 고칠 때마다 되돌아가지 않는다
	var v: BlockView = block_view(id)
	var next: BlockView = block_view(_next_id)
	if v != null and v.head != null:
		program_area.follow_later(v.head, v.badge_gap, next.head if next != null else null, _reduce_motion, _reason_opening)


## 꼬리표 크기를 최대 폭 max_w 안에서 정한다: 글 한 줄 폭이 들어가면 한 줄, 아니면 그 폭에서 줄바꿈한 높이(글꼴로 바로 계산 —
## 자동 줄바꿈 라벨의 최소 높이가 컨테이너 정렬 전 옛 폭으로 계산되어 한 글자씩 꺾이지 않게)
func _size_step_badge(max_w: float) -> void:
	var box: StyleBox = _step_badge.get_theme_stylebox(&"panel")
	var ch: float = (box.get_margin(SIDE_LEFT) + box.get_margin(SIDE_RIGHT)) if box != null else 0.0
	var cv: float = (box.get_margin(SIDE_TOP) + box.get_margin(SIDE_BOTTOM)) if box != null else 0.0
	var icon_w: float = _step_badge_icon.custom_minimum_size.x + 8.0
	var font: Font = _step_badge_text.get_theme_font(&"font")
	var fs: int = _step_badge_text.get_theme_font_size(&"font_size")
	var text: String = _step_badge_text.text.replace("\n", " ")
	var tw: float = maxf(32.0, max_w - ch - icon_w)
	var th: float = 28.0
	if font != null:
		var one: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs)
		_step_badge_text.autowrap_mode = TextServer.AUTOWRAP_OFF
		if one.x + 4.0 <= tw:
			tw = ceilf(one.x + 4.0)
			th = font.get_height(fs)
		else:
			# (P8-E) 띄어쓰기에서만 줄을 바꾼다 — 엔진 줄바꿈은 한글 음절 사이에서 끊어 "'아/니요'"가 된다(FitLabel과 같은 규칙)
			var lines: PackedStringArray = _wrap_words(text, font, fs, tw)
			if lines.is_empty():                       # 낱말 하나가 폭보다 길다(긴 말 스트레스) — 엔진 줄바꿈
				_step_badge_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				th = font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, tw, fs, -1,
						TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE).y
			else:
				text = "\n".join(lines)
				tw = ceilf(font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs).x + 4.0)
				th = font.get_height(fs) * float(lines.size()) + float(_step_badge_text.get_theme_constant(&"line_spacing")) * float(lines.size() - 1)
	if _step_badge_text.text != text:
		_step_badge_text.text = text
	_step_badge_text.custom_minimum_size = Vector2(tw, ceilf(th))
	_step_badge_text.size = Vector2(tw, ceilf(th))
	_step_badge.size = Vector2(tw + icon_w + ch, maxf(th, _step_badge_icon.custom_minimum_size.y) + cv)


## 띄어쓰기에서만 나눈 줄들(폭 max_w 안). 낱말 하나가 폭을 넘으면 빈 목록
static func _wrap_words(text: String, font: Font, fs: int, max_w: float) -> PackedStringArray:
	var out := PackedStringArray()
	var line: String = ""
	for word: String in text.split(" ", false):
		if font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs).x > max_w:
			return PackedStringArray()
		var longer: String = word if line.is_empty() else line + " " + word
		if font.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs).x > max_w:
			out.append(line)
			line = word
		else:
			line = longer
	if not line.is_empty():
		out.append(line)
	return out


## (P8-L) 지금 말풍선이 문장이 아니라 **그 안의 값 알약**을 가리키는가(값 범위 실패 — "= 81000"). 그때는 문장 머리 왼쪽이 아니라 그 알약 바로 밑에 놓는다
func _note_on_pill() -> bool:
	return _badge_is_note and failed_node_id() != _badge_id and block_view(failed_node_id()) != null


## 꼬리표를 지금 머리 자리에 다시 놓는다(크기는 그대로). 머리가 프로그램 영역 보이는 곳 밖이면 그리지 않는다(꼬리표는 스크롤에 잘리지 않는
## 맨 위 층 — 보이는 곳 밖의 머리를 가리키며 팔레트·제어 바 위에 뜨지 않게). 문장 키는 그대로(step_badge_key)
func _follow_step_badge() -> void:
	if _badge_mode == &"" or _ctx == null or not _ctx.views.has(_badge_id):
		return
	var view: BlockView = _ctx.views[_badge_id] as BlockView
	if not is_instance_valid(view) or not is_instance_valid(view.head):
		return
	var near: Rect2 = _head_rect(view)
	var at := Vector2(near.end.x + 8.0, near.position.y + (near.size.y - _step_badge.size.y) * 0.5) if _badge_mode == &"right" \
			else Vector2(near.position.x + 4.0, near.end.y + 4.0 + view.tag_hang())
	if _note_on_pill():
		var seen: Rect2 = _program_rect()
		at.x = clampf(_head_rect(block_view(failed_node_id())).position.x, seen.position.x + 4.0, maxf(seen.position.x + 4.0, seen.end.x - _step_badge.size.x - 4.0))
	_step_badge.position = at
	_step_badge.visible = _program_rect().grow(1.0).encloses(Rect2(at, _step_badge.size))


## 꼬리표 틈을 그 블록에(다른 블록의 틈은 닫는다). 바뀌어서 다시 배치가 필요하면 true
func _set_badge_gap(view: BlockView, px: float) -> bool:
	var changed: bool = false
	if is_instance_valid(_badge_gap_view) and _badge_gap_view != view:
		changed = _badge_gap_view.set_badge_gap(0.0) or changed
	_badge_gap_view = view
	if view != null:
		changed = view.set_badge_gap(px) or changed
	if changed:
		_cursor_dirty = maxi(_cursor_dirty, 2)         # (BUG-0120) 아래 블록들이 그만큼 옮겨 간다 — "▶ 여기" 띠와 도구 띠도 배치가 끝난 뒤 따라가게
	return changed


func _show_bubble(key: String, near: Rect2, action: StringName, seconds: float, args: Dictionary = {}) -> void:
	_last_notice = key
	_bubble_text.set_key(key, args)
	_bubble_action = action
	_bubble_button.visible = action != &""
	match action:
		&"stop":
			_bubble_button.text = "core.editor.lock.stop"
			_bubble_button.icon = BlockView.texture(BlockView.ICON_DIR + "stop.svg")
		&"undo":
			_bubble_button.text = "core.ui.undo"
			_bubble_button.icon = BlockView.texture(BlockView.ICON_DIR + "undo.svg")
	_bubble.visible = true
	_bubble.size = _bubble.get_combined_minimum_size()
	var x: float = clampf(near.get_center().x - _bubble.size.x * 0.5, 0.0, maxf(0.0, size.x - _bubble.size.x))
	var y: float = near.position.y - _bubble.size.y - 8.0
	if y < 0.0:
		y = near.end.y + 8.0
	_bubble.position = Vector2(x, clampf(y, 0.0, maxf(0.0, size.y - _bubble.size.y)))
	_bubble_t = seconds


func _on_bubble_button() -> void:
	var a: StringName = _bubble_action
	_bubble.visible = false
	_bubble_action = &""
	if a == &"stop":
		stop_requested.emit()
	elif a == &"undo" and _program != null:
		if _program.undo():
			sfx_cue.emit(&"undo")


func _notice_locked(near: Rect2) -> void:
	_show_bubble("core.editor.drop.edit_locked", near, &"stop", BUBBLE_SEC * 1.6)


func _refuse(key: String, near: Rect2, code: StringName) -> void:
	sfx_cue.emit(&"reject")
	if key.is_empty():
		key = "core.ui.palette.limit_reached"
	_show_bubble(key, near, &"", BUBBLE_SEC)
	if LIMIT_CODES.has(code):
		program_area.counter.shake()


func _refuse_code(code: StringName, near: Rect2) -> void:
	if code == &"edit_locked":
		_notice_locked(near)
		return
	_refuse(_refusal_key(code), near, code)


## 연산 실패 코드 → 아이 문장 키(없는 키가 화면에 나오지 않게 — ProgramModel 연산별 코드 N-A-09)
static func _refusal_key(code: StringName) -> String:
	if DROP_CODES.has(code):
		return "core.editor.drop." + String(code)
	match code:
		&"variable_limit":
			return "core.editor.palette.variable_limit"
		&"function_in_use":
			return "core.editor.refuse.function_in_use"
		&"variable_in_use":
			return "core.editor.refuse.variable_in_use"
	return "core.editor.drop.wrong_context"


func _hide_transients() -> void:
	_try.visible = false
	_wrap_menu.visible = false
	_more_menu.visible = false
	_toolbar.visible = false
	if _bubble_action == &"":
		_bubble.visible = false


# =====================================================================================================================
# 설정
# =====================================================================================================================

func _read_settings() -> void:
	if _services == null or _services.settings == null or not _services.settings.is_loaded():
		return
	var s: SettingsData = _services.settings.get_settings()
	set_reduce_motion(bool(s.get_value("accessibility", "reduce_motion")))
	var numbers: Variant = s.get_value("gameplay", "show_step_numbers")
	set_show_step_numbers(bool(numbers) if typeof(numbers) == TYPE_BOOL else true)
	set_color_patterns(bool(s.get_value("accessibility", "color_patterns")))


## (P6-ED CR-AX-3) 색 보조 무늬(설정 accessibility.color_patterns — UI_UX_SPEC §8 · §7.2 마지막 열): 켜면 문장 블록 머리·팔레트 타일 왼쪽에 카테고리
## 무늬 띠(ColorPatterns.draw_band). 바뀌면 블록을 다시 만든다(목표 칩은 무늬 없음 — Queen Q-AX-1)
func set_color_patterns(on: bool) -> void:
	if on == _patterns:
		return
	_patterns = on
	palette_view.patterns = on
	_rebuild()


func color_patterns() -> bool:
	return _patterns


## (보조 — §6.3 B20) 레일 실행 번호 보이기(gameplay.show_step_numbers — 끄면 숫자 대신 채운 점)
func set_show_step_numbers(on: bool) -> void:
	_show_numbers = on
	_apply_marks()


func _on_settings_changed(section: StringName) -> void:
	if section == &"accessibility" or section == &"gameplay":
		_read_settings()


func _exit_tree() -> void:
	if _services != null and _services.events != null and _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.disconnect(_on_settings_changed)
