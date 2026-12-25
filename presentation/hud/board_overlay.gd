class_name BoardOverlay
extends Control
## 퍼즐 3D 위 UI(ARCHITECTURE §7.2 — BoardFrame 전체를 덮는 Control, P3-V). **모든 표시는 BoardFrame 사각형 안에만**(WF-08 공통 규칙 ·
## REQ-UI-021 — 코딩 영역을 가리지 않는다, UX-A08이 확인). 시그니처 = AR §7.2(Queen D-057 CR-11) + 보조(메모 N-V).
## 자리(겹치지 않게): 왼쪽 위 = 힌트 카드(§6.10) · 오른쪽 위 = 카메라 단추 세로 줄(🔍 위에서 보기, 설정이 켜면 ⟲ ⟳ — §4.7) ·
##   위/아래 가장자리 = 실패 패널(§6.8 — 실패 칸·보코의 반대쪽, 위면 카메라 줄 아래) · 아래 가운데 = 접힌 실패 칩 · 왼쪽 아래 = 보코 상태 칩(§6.4,
##   한 단계 정보) · 오른쪽 아래 = 박자 칩(§6.15 — 구름 발판 스테이지만) · 보코 머리 위 = 경고 말풍선(§6.9 — 버튼 없음, 배속에 맞춰 1.2 s 뒤
##   사라짐) · 가운데 = 성공·둘러보기 배너(§6.11·§5.9) · 아래(보코를 가리면 위) = 성공 말풍선(§6.11) · 맨 아래층 = 칸 표시(발자국 번호·실패 고리·힌트 별빛 —
##   OverlayMarks).
## 힌트 카드가 열리면 펼친 실패 패널은 칩으로 접힌다(둘이 왼쪽 위에서 겹치지 않게). 움직임 줄이기면 튀어 오름·맥박·색종이 대신 페이드·정지.
## (P3-J 단계 6) 실패 패널 높이 = min(필요, 상한, 줄 수 있는 높이) — 상한 WF-08 Regular 200 · Compact 176(U-UX-19 — R-β B5), 머리말·단추 줄 +
##   문장 첫 줄이 상한보다 크면(Compact·큰 글자·xx) 그만큼(단추·첫 줄은 늘 보임 — D-059 ②) · 해 보기(둘러보기) 실패는 같은 실패 횟수에 넣지 않는다(R-α A5) ·
##   구름 박자 구슬·4상태 예고는 OverlayMarks(set_cloud_beads·set_tick — B7) · 키보드 정지점 순서 focus_order()(화면 루트 Tab 사슬 — B1).
## (P5-E2 — 함께 풀기 UI_UX_SPEC §6.10 · ARCHITECTURE §7.2 P5 블록 — 스테이지 solve_together가 켜고 화면이 부른다):
##   show_together_offer(이름 키, 몸 색) = 지금 실패 패널의 맨 위 줄에 그 NPC의 권유 + 「같이 풀기」·「혼자 할래」(권유는 그 실패 패널 안에만 — 카드를
##   겹쳐 띄우지 않는다) → together_accepted / together_declined. 거절하면 왼쪽 위(힌트 카드 자리 — 카드가 닫혀 있을 때)에 작은 🤝 칩
##   「같이 풀기」(그 NPC 얼굴)가 남아 언제든 다시(누름 = together_accepted). set_hint_presenter = 힌트 카드 머리 = 그 NPC. set_together_active =
##   실패 패널 💡 → 「다음 힌트」. show_together_last = 마지막 힌트까지 봤음 줄 + ▶| 강조. 힌트를 **자동으로 열지 않는다**(여는 것은 화면 — 아이가
##   누른 것에만).
## (P8-H — §6.15) **구름 리듬 말풍선** pattern_bubble "2박자 있고 1박자 없어": 구름에 마우스를 올리거나 누르면 그 구름 위에, 벗어나면 닫힘. 키보드는 박자 칩이
##   Tab 정지점(구름이 있는 스테이지만) — 초점이 오면 첫 구름의 말풍선, Enter·←·→ = 다음·앞 구름(초점이 나가면 닫힘).
## (P8-H) **보드 붙이기** bind_board(PuzzleStage) = 부모 BoardFrame의 3D 호스트에 PuzzleStage가 들어올 때 스스로(화면 배선 없음): 보드 카메라의 맞춤·소개
##   끝 신호에 칸 표시를 다시 그린다 — 전에는 스테이지를 열면 카메라가 준비되기 전에 한 번 그린 뒤 다시 그릴 일이 없어 박자 구슬·⏳·연결 점선이
##   첫 실행까지 보이지 않았다(정본 "실행 전(IDLE)에도 보인다" — §6.15). 소개 카메라가 움직이는 동안은 그리지 않는다(OverlayMarks.set_hold).
## (P8-H — BUG-0103) show_goals(목표 번호들) = 그 목표가 가리키는 칸(BoardPresenter.goal_cells)을 반짝인다 — 목표 칩 누름이 부른다(TopBar.bind_stage).
## (P8-J — §6.11) **성공 말풍선** show_success(그 스테이지의 success_key, 말하는 이): 얼굴 + 이름 + 말 + ★. 초록 테두리(성공 배너와 같은 틀)로 아래 가장자리에(그동안 아래
##   칩은 숨김 — 실패 패널과 같은 규칙). 기뻐하는 보코를 가리게 되면 위로 가되 업적 토스트 자리 아래에. 말이 없는 스테이지 = 예전 배너 그대로.
##   말풍선·성공 배너·보드 아무 데나 누르면 닫히고 result_skip_requested(화면이 보상을 바로 연다).
## (P8-M — BUG-0117 · §6.14 "NPC 한마디") **NPC 말풍선** npc_bubble(NpcBubble): 붙인 보드의 표현기가 `npc_spoke`를 그리기 시작하면 스스로 그 NPC 머리 위에(화면 배선
##   없음 — 목소리 · 몸짓과 같은 때). 배속에 맞춰 1.2 s 뒤 사라지되, 보드가 멈춰 있으면 읽을 시간을 준다: 한 단계 모드 = 다음 단계까지 · **부탁하는 말로 끝난
##   실패** = 실패 패널이 있는 동안(다음 실행 · 처음 자리로까지 — 까닭을 말로 알려 주는 것이 그 말뿐이다). 다른 표시 · 보코를 덮지 않는 자리에만.
## (P8-M — BUG-0119 · §6.14) 붙은 보드의 다른 반응도 스스로 그린다: 처음 자리로 = 시작 칸의 작은 연기 · 코인 줍기 = 그 칸의 반짝(OverlayMarks) · 연료가 바닥남 = 보코 상태
##   칩의 연료 칸이 주황 테두리로 깜빡(1초에 2번, 3번 뒤 켜진 채 — 다음 실행 · 처음 자리로까지. 움직임 줄이기 = 깜빡이지 않고 켜진 채).
## (P8-M — BUG-0132 · §6.8 `goals_not_met` 줄) **못 이룬 목표**: 실패 패널이 뜨고 MISSED_AFTER_SEC 뒤(패널 → 남은 것 차례로 눈이 가게) 못 이룬 목표의 칸이 반짝이고(show_goals와
##   같은 고리 — 패널 · 힌트 카드에 가린 칸은 뺐다가 패널이 접힐 때 한 번) goals_missed(못 이룬 목표 번호들)로 상단 바의 그 칩이 흔들린다(TopBar.shake_goals). 이룬 목표는 건드리지 않는다. 다음 실행 ·
##   처음 자리로가 먼저 오면 하지 않는다. 튜토리얼이 실패를 숨긴 실행은 show_failure가 불리지 않으므로 아무것도 없다.
## (P8-M — BUG-0133 · §6.9) **경고 칸 테두리**: show_warning이 말풍선과 함께 그 경고의 칸(mark_cells)에 노란 네모를 두른다 — 실행 중에도, "⚠ n" 칩이 다시 보여 줄 때도. 말풍선과 같은
##   1.2 s ÷ 배속, 한 단계 모드에서는 다음 단계까지. 칸만 따로 부르려면 show_warning_cells(칸들).
## (D-193 검토) **카드가 뜨면 보드가 비킨다**: 힌트 카드 · 실패 패널이 떠 있는 동안 판 그림을 옮기고(모자라면 조금 줄여) 가리지 않은 자리에 다 보이게 한다(BoardRoom —
##   _make_room). 카드 · 패널의 자리나 시점이 바뀔 때만 다시 정한다 — 실행 중에는 그대로. 그래서 실패 패널은 언제나 아래 가장자리다(3D 판이 없을 때만 칸의 반대쪽).
## (0.5.0 검토) 실패한 뒤 **언제나 다 보여야 하는 것 = 어디서 잘못됐는지**(실패 고리와 그 그림 — 판 밖의 칸이어도). 떨어진 보코는 자리가 되면 함께 보인다(BoardRoom.solve).
##   보코가 그려지는 자리(_boko_circles — 실제 보코의 자리에서 잰 원들)는 칸 표시도 쓴다: 고리 · 구슬 · 번호가 보코를 덮지 않는다(OverlayMarks.set_body).

signal hint_requested()
signal try_step_requested()
signal hint_more_requested()
signal hint_closed()
signal camera_top_toggled(on: bool)
signal camera_rotate_requested(quarter_turns: int)
signal together_accepted()
signal together_declined()
signal goals_missed(goal_indices: PackedInt32Array)     # (P8-M — BUG-0132) 못 이룬 목표를 알릴 때 · 빈 목록 = 그만
signal result_skip_requested()             # (P8-J) 성공 말풍선·배너가 떠 있을 때 보드를 누름(§6.11-3 "또는 아무 곳 클릭")

const MARGIN: Dictionary = {"regular": 16, "compact": 12}
const BUTTON_PX: int = 64
const ICON_DIR: String = "res://assets/ui/icons/ui/"
const WARNING_W: Dictionary = {"regular": 280, "compact": 260}
const ACTOR_ITEMS: Array[String] = ["gem", "key", "package", "coin", "fuel_cell"]
const ACTOR_ICONS: Dictionary = {"gem": "gem", "key": "key", "package": "package", "coin": "star_outline", "fuel_cell": "fuel", "fuel": "fuel"}
## 실패 패널 높이 상한(WF-08 §2 · U-UX-19)
const FAILURE_MAX_H: Dictionary = {"regular": 200, "compact": 176}
const FAILURE_MAX_PART: float = 0.62
const PATTERN_KEY: String = "core.mechanic.timed_platform.pattern"
const PATTERN_MAX_W: float = 420.0         # (P8-H) 리듬 말풍선 글 너비 상한(넘으면 줄바꿈)
const SUCCESS_BANNER_KEY: String = "core.ui.success.header"
const BOKO_NAME_KEY: String = "core.ui.character"
const SUCCESS_FACE_PX: Dictionary = {"regular": 88, "compact": 64}
const NPC_SETTLE_SEC: float = 0.06          # 실패 패널이 제 높이를 찾는 시간(처음 배치는 한 틀 동안 크게 잰다) — 그 뒤에 NPC 말풍선 자리를 본다
const MISSED_ON_FOLD_SEC: float = 0.1       # 패널이 접힌 다음 — "⚠ n" 칩이 접고 바로 말풍선을 띄우면 그쪽이 먼저
const MISSED_AFTER_SEC: float = 0.6         # 실패 패널(200 ms 페이드)과 끝 칸 고리를 본 다음
const FUEL_BLINKS: int = 3
const FUEL_BLINK_SEC: float = 0.25          # 켜짐 · 꺼짐 각각(한 번 = 0.5 s — 1초 3회 안)
const BOKO_BODY: Array[Vector2] = [Vector2(0.08, 0.27), Vector2(0.3, 0.41), Vector2(0.52, 0.45), Vector2(0.72, 0.43)]      # (0.5.0) 보코의 그림 = 원들(발에서 높이 m, 반지름 m)
const BOKO_STEP: float = 0.1
const FALLEN_Y: float = -1.0                # 보코 발이 이보다 낮으면 판 아래로 떨어진 것(가장 낮은 타일 윗면 = 0)
const SUCCESS_TOP_Y: float = 140.0          # 말풍선이 위로 갈 때의 자리 — 성공과 함께 뜨는 업적 토스트(화면 위 가운데)가 말을 덮지 않게 그 아래

var marks: OverlayMarks = null
var failure_panel: FailurePanel = null
var failure_chip: Button = null
var hint_card: HintCard = null
var warning_bubble: PanelContainer = null
var npc_bubble: NpcBubble = null           # (P8-M) 보드 NPC의 말(§6.14)
var banner: PanelContainer = null
var success_bubble: PanelContainer = null  # (P8-J) 그 스테이지의 성공 말(§6.11)
var actor_chip: PanelContainer = null
var rhythm_chip: PanelContainer = null
var camera_top_button: Button = null
var camera_left_button: Button = null
var camera_right_button: Button = null
var pattern_bubble: PanelContainer = null  # (P8-H) 구름 리듬 말풍선(§6.15)
var together_chip: Button = null           # (P5-E2) 거절 뒤 🤝 「같이 풀기」 칩(그 NPC 얼굴 — 언제든 다시)

var _mode: String = "regular"
var _reduce_motion: bool = false
var _speed: float = 1.0
var _warning_text: LocText = null
var _warning_icon: TextureRect = null
var _banner_icon: TextureRect = null
var _banner_text: LocText = null
var _confetti: CPUParticles2D = null
var _success_face: HintCard.NpcBadge = null # 보코 얼굴(말하는 이 = 보코)
var _success_badge: HintCard.NpcBadge = null
var _success_name: LocText = null
var _success_text: LocText = null
var _success_star: TextureRect = null
var _actor_row: HBoxContainer = null
var _rhythm_number: Label = null
var _rhythm_enabled: bool = false
var _rotate_allowed: bool = false
var _failure_edge: StringName = &"bottom"
var _failure_edge_used: StringName = &"bottom"
var _fail_signature: String = ""
var _fail_repeat: int = 0
var _hint_preview_key: String = ""
var _warning_anchor: Variant = null
var _warning_tween: Tween = null
var _actor_cell: Variant = null
var _layout_queued: bool = false
var _together_key: String = ""             # (P5-E2) 함께 풀기 NPC 이름 키 · 몸 색(권유·칩·마지막 줄이 같은 NPC)
var _together_color: Color = Color.WHITE
var _together_chip_on: bool = false        # 칩을 보일 차례(거절함 — 힌트 카드가 열려 있으면 잠깐 숨김)
var _together_chip_face: HintCard.NpcBadge = null
var _speech_bound: bool = false             # (P6-ED 1b) 힌트 카드·실패 패널에 🔊 단추를 끼웠다
var _home_cell: Variant = null              # (P8-H) 보코 처음 칸(박자 0 = 아직 명령 0 → 보코는 이 칸)
var _board: PuzzleStage = null              # (P8-H) 지금 3D 호스트 안의 보드(목표 칸 · 카메라 신호)
var _pattern_text: LocText = null
var _pattern_cloud: String = ""             # 말풍선이 가리키는 구름 id("" = 닫힘)
var _services: AppServices = null           # (P8-M) NPC 이름 · 몸 색(월드 정의)
var _npc_on: bool = false                   # (P8-M) NPC가 말하는 중(자리가 없으면 켜진 채 잠깐 숨는다)
var _npc_cell: Vector2i = Vector2i.ZERO     # 말하는 NPC의 칸
var _npc_asks: bool = false                 # 부탁하는 말인가(고마움 말이 아님)
var _npc_due: bool = false                  # 1.2 s가 지났지만 보드가 멈춰 있어 남겨 둠
var _npc_waits: bool = false                # 실패 패널이 막 떠서 자리를 아직 다시 보지 않음(패널은 아직 투명하다)
var _npc_tween: Tween = null
var _fuel_out: bool = false                 # (P8-M) 연료가 바닥난 실행
var _fuel_lit: bool = false                 # 지금 연료 칸의 테두리를 그리는가
var _fuel_tween: Tween = null
var _warning_due: bool = false               # (P8-M) 말풍선의 시간이 지났지만 한 단계 모드라 남겨 둠
var _border_tween: Tween = null             # (P8-M — BUG-0133) 경고 칸 테두리가 사라질 때 · 시간이 지났지만 한 단계 모드라 남겨 둠
var _border_due: bool = false
var _missed_tween: Tween = null             # (P8-M — BUG-0132) 못 이룬 목표를 알리기까지의 기다림
var _missed_hidden: Array[Vector2i] = []    # 패널 · 힌트 카드에 가려 아직 반짝이지 못한 못 이룬 목표의 칸
var _missed_fold_tween: Tween = null
var _boko_drawn: Vector3 = Vector3.INF      # (0.5.0) 칸 표시를 마지막으로 그렸을 때의 보코 자리 · 지난 틀의 자리
var _boko_last: Vector3 = Vector3.INF
var _room: BoardRoom = BoardRoom.new()      # (D-193 검토) 카드를 비키는 보드 그림 — 지금 값 · 갈 값
var _room_now: Vector2 = BoardRoom.NONE
var _room_goal: Vector2 = BoardRoom.NONE
var _room_key: Array = []                   # 갈 값을 정한 조건(가린 자리 · 시점) — 같으면 다시 정하지 않는다
var _room_tween: Tween = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	clip_contents = true
	marks = OverlayMarks.new()
	marks.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(marks)
	actor_chip = _chip_panel("ActorChip")
	_actor_row = HBoxContainer.new()
	_actor_row.add_theme_constant_override("separation", UiTokens.GAP_S)
	_actor_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	actor_chip.add_child(_actor_row)
	actor_chip.draw.connect(_draw_fuel_alarm)
	_actor_row.sort_children.connect(actor_chip.queue_redraw)
	actor_chip.visible = false
	actor_chip.minimum_size_changed.connect(_queue_layout)
	add_child(actor_chip)
	rhythm_chip = _chip_panel("RhythmChip")
	rhythm_chip.custom_minimum_size = Vector2(BUTTON_PX, BUTTON_PX)     # (P8-J BUG-0112) 누르고 초점을 받는 칩 = 다른 단추와 같은 64(UX-R05 — 48은 편집기 보조 대상만)
	var rr := HBoxContainer.new()
	rr.add_theme_constant_override("separation", UiTokens.GAP_S)
	rr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rhythm_chip.add_child(rr)
	rr.add_child(_icon_rect("tick", 36))
	_rhythm_number = Label.new()
	_rhythm_number.theme_type_variation = &"NumberLabel"
	_rhythm_number.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_rhythm_number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_rhythm_number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rr.add_child(_rhythm_number)
	rhythm_chip.visible = false
	rhythm_chip.minimum_size_changed.connect(_queue_layout)
	rhythm_chip.focus_mode = Control.FOCUS_ALL                 # (P8-H) 구름 리듬 설명의 키보드 자리(§6.15 — 마우스는 구름에 올리면)
	rhythm_chip.mouse_filter = Control.MOUSE_FILTER_PASS
	rhythm_chip.focus_entered.connect(_on_rhythm_focus)
	rhythm_chip.focus_exited.connect(_on_rhythm_blur)
	rhythm_chip.gui_input.connect(_on_rhythm_input)
	rhythm_chip.draw.connect(_draw_rhythm_ring)
	add_child(rhythm_chip)
	warning_bubble = PanelContainer.new()
	warning_bubble.name = "WarningBubble"
	warning_bubble.theme_type_variation = &"WarningPanel"
	warning_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var wr := HBoxContainer.new()
	wr.add_theme_constant_override("separation", UiTokens.GAP_S)
	wr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	warning_bubble.add_child(wr)
	_warning_icon = _icon_rect("warn", 40)
	wr.add_child(_warning_icon)
	_warning_text = UiBuild.loc_text("", {}, &"BodyLabel")
	_warning_text.name = "Text"
	_warning_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_warning_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_warning_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wr.add_child(_warning_text)
	warning_bubble.visible = false
	warning_bubble.minimum_size_changed.connect(_queue_layout)
	add_child(warning_bubble)
	npc_bubble = NpcBubble.new()
	npc_bubble.visible = false
	npc_bubble.minimum_size_changed.connect(_queue_layout)
	add_child(npc_bubble)
	pattern_bubble = PanelContainer.new()
	pattern_bubble.name = "PatternBubble"
	pattern_bubble.theme_type_variation = &"BubblePanel"
	pattern_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pr := HBoxContainer.new()
	pr.add_theme_constant_override("separation", UiTokens.GAP_S)
	pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pattern_bubble.add_child(pr)
	pr.add_child(_icon_rect("tick", 32))
	_pattern_text = UiBuild.loc_text("", {}, &"BodyLabel")
	_pattern_text.name = "Text"
	_pattern_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pattern_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pattern_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pr.add_child(_pattern_text)
	pattern_bubble.visible = false
	pattern_bubble.minimum_size_changed.connect(_queue_layout)
	add_child(pattern_bubble)
	banner = PanelContainer.new()
	banner.name = "Banner"
	banner.theme_type_variation = &"BannerPanel"
	banner.mouse_filter = Control.MOUSE_FILTER_STOP
	banner.gui_input.connect(_on_banner_input)
	var br := HBoxContainer.new()
	br.add_theme_constant_override("separation", UiTokens.GAP_M)
	br.alignment = BoxContainer.ALIGNMENT_CENTER
	br.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(br)
	_banner_icon = _icon_rect("banner_star", 64)
	br.add_child(_banner_icon)
	_banner_text = UiBuild.loc_text("", {}, &"DisplayLabel")
	_banner_text.name = "Text"
	_banner_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_banner_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	br.add_child(_banner_text)
	banner.visible = false
	banner.minimum_size_changed.connect(_queue_layout)
	add_child(banner)
	_confetti = CPUParticles2D.new()
	_confetti.name = "Confetti"
	_confetti.emitting = false
	_confetti.one_shot = true
	_confetti.amount = 48
	_confetti.lifetime = UiTokens.CONFETTI_SEC - 0.5
	_confetti.explosiveness = 0.9
	_confetti.direction = Vector2(0.0, -1.0)
	_confetti.spread = 70.0
	_confetti.initial_velocity_min = 260.0
	_confetti.initial_velocity_max = 420.0
	_confetti.gravity = Vector2(0.0, 520.0)
	_confetti.scale_amount_min = 6.0
	_confetti.scale_amount_max = 10.0
	var ramp := Gradient.new()
	ramp.set_color(0, UiTokens.BRAND_YELLOW)
	ramp.set_color(1, UiTokens.GO_GREEN)
	_confetti.color_initial_ramp = ramp
	add_child(_confetti)
	_build_success_bubble()                                   # 색종이 위 — 말을 가리지 않게
	failure_panel = FailurePanel.new()
	failure_panel.visible = false
	failure_panel.hint_requested.connect(hint_requested.emit)
	failure_panel.try_step_requested.connect(try_step_requested.emit)
	failure_panel.folded.connect(fold_failure)
	failure_panel.minimum_size_changed.connect(_queue_layout)
	failure_panel.content_resized.connect(_queue_layout)
	failure_panel.together_accepted.connect(_on_together_accept)
	failure_panel.together_declined.connect(decline_together)
	add_child(failure_panel)
	failure_chip = UiBuild.button("", &"SecondaryButton")
	failure_chip.name = "FailureChip"
	failure_chip.icon = load(ICON_DIR + "status_oops.svg") as Texture2D
	failure_chip.add_theme_constant_override("icon_max_width", 40)
	failure_chip.visible = false
	failure_chip.pressed.connect(unfold_failure)
	add_child(failure_chip)
	hint_card = HintCard.new()
	hint_card.visible = false
	hint_card.more_requested.connect(hint_more_requested.emit)
	hint_card.closed.connect(_on_hint_closed)
	hint_card.minimum_size_changed.connect(_queue_layout)
	add_child(hint_card)
	together_chip = UiBuild.button("core.ui.together.accept", &"SecondaryButton")
	together_chip.name = "TogetherChip"
	together_chip.icon = load(ICON_DIR + "hint.svg") as Texture2D
	together_chip.add_theme_constant_override("icon_max_width", 40)
	together_chip.tooltip_text = "core.ui.together.accept"
	together_chip.visible = false
	together_chip.pressed.connect(_on_together_accept)
	_together_chip_face = HintCard.NpcBadge.new(28.0)
	_together_chip_face.position = Vector2(2.0, 2.0)          # 칩 왼쪽 위 모서리의 작은 얼굴(그 NPC 몸 색 — 💡 그림 위, 글은 가리지 않음)
	_together_chip_face.size = Vector2(28.0, 28.0)
	together_chip.add_child(_together_chip_face)
	add_child(together_chip)
	camera_top_button = _icon_button("CameraTop", "camera_top", "core.ui.camera.top")
	camera_top_button.toggle_mode = true
	camera_top_button.toggled.connect(camera_top_toggled.emit)
	camera_left_button = _icon_button("CameraLeft", "rotate_left", "core.ui.camera.rotate_left")
	camera_left_button.pressed.connect(camera_rotate_requested.emit.bind(-1))
	camera_right_button = _icon_button("CameraRight", "rotate_right", "core.ui.camera.rotate_right")
	camera_right_button.pressed.connect(camera_rotate_requested.emit.bind(1))
	set_camera_rotate_allowed(false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED or what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_TRANSLATION_CHANGED:
		_queue_layout()
		queue_redraw()
	elif what == NOTIFICATION_MOUSE_EXIT and not rhythm_chip.has_focus():
		hide_pattern()


func _enter_tree() -> void:
	var frame: BoardFrame = get_parent() as BoardFrame              # (P8-H) 보드가 들어오는 3D 호스트 — 화면 배선 없이 스스로 붙인다
	if frame == null:
		return
	var host: SubViewport = frame.get_board_viewport()
	if not host.child_entered_tree.is_connected(_on_host_child):
		host.child_entered_tree.connect(_on_host_child)
		host.child_exiting_tree.connect(_on_host_child_left)
		host.size_changed.connect(_reapply_room, CONNECT_DEFERRED)      # 카메라가 다시 맞추며 화각을 되돌린다
	for c: Node in host.get_children():
		_on_host_child(c)


## (P8-H) 구름에 마우스를 올림·누름 → 그 구름의 리듬 말풍선(터치 = 누름). 구름 밖이면 닫는다
func _gui_input(event: InputEvent) -> void:
	if is_success_shown() and _is_press(event):
		_skip_success()
		accept_event()
		return
	if not _rhythm_enabled:
		return
	var at: Vector2 = Vector2.INF
	if event is InputEventMouseMotion:
		at = (event as InputEventMouseMotion).position
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		at = (event as InputEventMouseButton).position
	if at == Vector2.INF:
		return
	var id: String = marks.cloud_at(at)
	if not id.is_empty():
		show_pattern(id)
	elif not rhythm_chip.has_focus():
		hide_pattern()


## 둥근 액자(§4.6 "3D가 둥근 액자 안 게임 창" — 모서리 r.l 24, 테두리 4 px): 3D 그림 위 네 모서리를 화면 바탕색으로 덮고 테두리를 그린다
func _draw() -> void:
	var r: float = float(UiTokens.RADIUS_L)
	var w: float = size.x
	var h: float = size.y
	if w < 2.0 * r or h < 2.0 * r:
		return
	for corner: Array in [[Vector2(0, 0), Vector2(r, r), PI], [Vector2(w, 0), Vector2(w - r, r), PI * 1.5],
			[Vector2(w, h), Vector2(w - r, h - r), 0.0], [Vector2(0, h), Vector2(r, h - r), PI * 0.5]]:
		var pts := PackedVector2Array([corner[0] as Vector2])
		var center: Vector2 = corner[1]
		var a0: float = corner[2]
		for i: int in range(9):
			var a: float = a0 + PI * 0.5 * float(i) / 8.0
			pts.append(center + Vector2(cos(a), sin(a)) * r)
		draw_colored_polygon(pts, BlockView.pal(self, &"sky_bottom"))     # (P6-ED CR-AX-4) 화면 바탕 = 색 묶음(고대비 = 흰색)
	var rim := StyleBoxFlat.new()
	rim.draw_center = false
	rim.set_corner_radius_all(UiTokens.RADIUS_L)
	rim.set_border_width_all(4)
	rim.border_color = BlockView.pal(self, &"border")                    #   테두리(고대비 = 검정)
	draw_style_box(rim, Rect2(Vector2.ZERO, size))


# ------------------------------------------------------------------ 정본 API(AR §7.2 — CR-11)

## 종료 실패 — 실패 패널(§6.8) + 칸 고리. 같은 code·같은 칸이 연속이면 몇 번째인지 센다(2회 = 짧은 한 줄, 3회 = 힌트 1단계 미리 보기).
## counts = false(해 보기 — 둘러보기 실패)면 연속 실패 횟수를 바꾸지 않고 처음 실패 모습으로 보인다(IX-4·IX-R2 — R-α A5)
func show_failure(explanation: FailureExplanation, counts: bool = true) -> void:
	if explanation == null:
		return
	var repeat: int = 1
	if counts:
		var sig: String = "%s|%s" % [String(explanation.code), str(explanation.mark_cells[0]) if not explanation.mark_cells.is_empty() else ""]
		_fail_repeat = _fail_repeat + 1 if sig == _fail_signature else 1
		_fail_signature = sig
		repeat = _fail_repeat
	_hide_warning()
	_hide_banners()
	marks.set_failure_rings(explanation.mark_cells, explanation.board_marker)
	failure_panel.set_layout_mode(_mode)
	failure_panel.show_explanation(explanation, repeat, _hint_preview_key)
	failure_chip.text = explanation.cheer_key if not explanation.cheer_key.is_empty() else "core.ui.status.failed"
	_failure_edge = &"bottom" if _room_camera() != null else _edge_away_from(explanation.mark_cells)
	if hint_card.visible:
		_failure_edge = &"bottom"
	failure_chip.visible = false
	failure_panel.visible = true
	_npc_waits = _npc_on
	_layout()
	UiMotion.panel_in(failure_panel, _reduce_motion)
	if _npc_waits:
		create_tween().tween_callback(_settle_npc).set_delay(NPC_SETTLE_SEC)
	_stop_missed()
	if explanation.code == FailureCodes.GOALS_NOT_MET:
		_missed_tween = create_tween()
		_missed_tween.tween_callback(_show_missed.bind(_missed_goals())).set_delay(MISSED_AFTER_SEC)


## 비종료 경고 — 보코 머리 위 짧은 말풍선(§6.9). 패널을 띄우지 않는다. 배속에 맞춰 1.2 s 뒤 사라진다(한 단계 모드 = 다음 단계까지 — P8-M)
func show_warning(explanation: FailureExplanation) -> void:
	if explanation == null:
		return
	_warning_text.set_key(explanation.message_key, explanation.message_args)
	var marker: String = ICON_DIR + "marker_" + String(explanation.board_marker) + ".svg"
	_warning_icon.texture = load(marker) as Texture2D if ResourceLoader.exists(marker) else load(ICON_DIR + "warn.svg") as Texture2D
	_warning_anchor = explanation.mark_cells[0] if not explanation.mark_cells.is_empty() else _actor_cell
	warning_bubble.modulate.a = 1.0
	warning_bubble.visible = true
	_layout()
	if _warning_tween != null and _warning_tween.is_valid():
		_warning_tween.kill()
	_warning_due = false
	_warning_tween = create_tween()
	_warning_tween.tween_callback(_on_warning_time).set_delay(UiTokens.WARNING_SEC / maxf(0.5, _speed))
	show_warning_cells(explanation.mark_cells)
	_kill_fold_glint()                          # 패널을 접자마자 온 경고("⚠ n" 칩) — 한 번에 하나만


## 1.2 s가 지났다: 한 단계 모드에서 멈춰 있으면 다음 단계까지 남기고(NPC의 말 · 칸 테두리와 같게), 아니면 사라진다
func _on_warning_time() -> void:
	if _board_state() == ExecutionController.State.PAUSED:
		_warning_due = true
	else:
		_warning_tween = UiMotion.fade_out_after(warning_bubble, 0.0)


## (P8-M — BUG-0133 · §6.9) 경고가 가리키는 칸에 노란 테두리(그 타일을 두른 네모). 1.2 s ÷ 배속 뒤 사라지고, 한 단계 모드에서는 다음 단계까지 남는다. 빈 목록 = 지움
func show_warning_cells(cells: Array[Vector2i]) -> void:
	if _border_tween != null and _border_tween.is_valid():
		_border_tween.kill()
	_border_tween = null
	_border_due = false
	marks.show_warning_cells(cells)
	if not cells.is_empty():
		_border_tween = create_tween()
		_border_tween.tween_callback(_on_border_time).set_delay(UiTokens.WARNING_SEC / maxf(0.5, _speed))


func _on_border_time() -> void:
	if _board_state() == ExecutionController.State.PAUSED:
		_border_due = true
	else:
		show_warning_cells([] as Array[Vector2i])


## 한 단계 정보(§6.4) 중 보드 몫: 보코 상태 칩(그 스테이지에 있는 것만 — 💎 n · 🔑 n · ⛽ n)·박자 칩(§6.15)
func show_step_info(info: StepInfo) -> void:
	if info == null:
		return
	var actor: Dictionary = info.actor
	if actor.has("cell"):
		_actor_cell = actor["cell"]                    # 박자와 함께 칸 표시에 넣는다(_show_moment — 발밑 ⏳)
	for c: Node in _actor_row.get_children():
		_actor_row.remove_child(c)
		c.queue_free()
	var counts: Dictionary = {}
	var inv: Variant = actor.get("inventory", {})
	if inv is Dictionary:
		for k: Variant in (inv as Dictionary).keys():
			counts[String(k)] = int((inv as Dictionary)[k])
	var res: Variant = actor.get("resources", {})
	if res is Dictionary:
		for k: Variant in (res as Dictionary).keys():
			counts[String(k)] = int((res as Dictionary)[k])
	var keys: Array = counts.keys()
	keys.sort()
	for k: Variant in keys:
		var icon: TextureRect = _icon_rect(String(ACTOR_ICONS.get(String(k), "package")), 32)
		icon.set_meta(&"kind", String(k))
		_actor_row.add_child(icon)
		var n := Label.new()
		n.theme_type_variation = &"NumberLabel"
		n.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		n.text = str(int(counts[k]))
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_actor_row.add_child(n)
	actor_chip.visible = not keys.is_empty()
	_show_moment(info.tick)
	_layout()


## 배너(성공 "해냈어!" — core.ui.success.header · 즉시 실행 "길을 찾았어!" — core.ui.banner.explore). 누르면 닫힌다.
## confetti = 성공 배너에 색종이(P6-ED 1b — 다시 보여 주기 끝 배너는 false: Queen Q-ED-1 "색종이 없음")
func show_banner(message_key: String, confetti: bool = true) -> void:
	_hide_warning()
	_hide_banners()
	var success: bool = message_key == SUCCESS_BANNER_KEY
	_banner_text.theme_type_variation = &"DisplayLabel" if success else &"HeadingLabel"
	_banner_text.set_key(message_key, {})
	_banner_icon.texture = load(ICON_DIR + ("banner_star.svg" if success else "status_explore.svg")) as Texture2D
	banner.visible = true
	_layout()
	UiMotion.pop_in(banner, _reduce_motion)
	if success and confetti:
		_throw_confetti(banner)


## (P6-ED) 지금 보이는 배너 문장 키(숨었으면 "" — 시험·진단)
func banner_key() -> String:
	return _banner_text.get_key() if banner.visible else ""


## (P8-J — §6.11-3) 성공 말풍선: line_key = 스테이지 success_key, 말하는 이 = NPC 이름 키 + 몸 색(빈 키 = 보코). 말이 없거나 이 언어에 문장이 없으면 예전 배너
func show_success(line_key: String, npc_name_key: String = "", npc_color: Color = Color.WHITE, npc: NpcDefinition = null) -> void:
	if line_key.is_empty() or tr(line_key) == line_key:
		show_banner(SUCCESS_BANNER_KEY)
		return
	_hide_warning()
	_hide_banners()
	var friend: bool = not npc_name_key.is_empty()
	_success_face.visible = not friend
	_success_badge.visible = friend
	_success_badge.set_color(npc_color)
	_success_badge.set_npc(npc, _services)
	if not friend:
		_success_face.set_boko(_services)
	_success_name.set_key(npc_name_key if friend else BOKO_NAME_KEY, {})
	_success_text.set_key(line_key, {})
	success_bubble.visible = true
	_layout()
	UiMotion.pop_in(success_bubble, _reduce_motion)
	_throw_confetti(success_bubble)


## (P8-J) 지금 보이는 성공 말 키 · 말하는 이 이름 키(숨었으면 "" — 시험·진단)
func success_key() -> String:
	return _success_text.get_key() if success_bubble.visible else ""


func success_speaker_key() -> String:
	return _success_name.get_key() if success_bubble.visible else ""


## 성공 말풍선이나 성공 배너가 떠 있는가
func is_success_shown() -> bool:
	return success_bubble.visible or banner_key() == SUCCESS_BANNER_KEY


## 새 실행·처음 자리로: 실패 패널·칩·경고·배너·칸 표시·보코 칩을 지운다(힌트 카드·카메라·박자 칩은 둔다)
func clear() -> void:
	failure_panel.visible = false
	failure_chip.visible = false
	_hide_banners()
	_hide_warning()
	hide_npc_line()
	_stop_fuel_alarm()
	_stop_missed()
	actor_chip.visible = false
	marks.clear_marks()
	_layout()


# ------------------------------------------------------------------ 보조(P3-V — 정본에 없는 이름, 메모 N-V)

func set_layout_mode(mode: String) -> void:
	_mode = "compact" if mode == "compact" else "regular"
	hint_card.set_layout_mode(_mode)
	failure_panel.set_layout_mode(_mode)
	_queue_layout()


func get_layout_mode() -> String:
	return _mode


func set_reduce_motion(on: bool) -> void:
	_reduce_motion = on
	marks.set_reduce_motion(on)


func set_speed(multiplier: float) -> void:
	_speed = multiplier


## 칸 → 오버레이 로컬 좌표(화면이 보드 카메라로 만든다)
func set_projector(projector: Callable) -> void:
	marks.set_projector(projector)


## 발자국 번호(§6.3 — ExecutionDebugger.get_path_cells())
func show_path(cells: Array[Vector2i]) -> void:
	marks.set_path(cells)


## 지금 보코 칸(경고 말풍선 자리 — 스냅숏 actor.cell). 화면은 스테이지를 열 때 처음 칸으로 부른다 → 박자 0의 보코 칸으로도 기억한다(P8-H)
func set_actor_cell(cell: Vector2i) -> void:
	_actor_cell = cell
	_home_cell = cell
	marks.set_moment(marks.get_tick(), _actor_cell)


## 힌트 카드(§6.10): level 단계 문장 + 보드 별빛 칸. 펼친 실패 패널은 접는다
func show_hint(level: int, max_level: int, text_key: String, highlight_cells: Array[Vector2i] = []) -> void:
	hint_card.show_hint(level, max_level, text_key)
	marks.set_hint_cells(highlight_cells)
	_missed_hidden.clear()                      # 힌트가 먼저 — 접히는 패널이 못 이룬 칸을 반짝이지 않게
	_kill_fold_glint()
	if failure_panel.visible:
		fold_failure()
	hint_card.visible = true
	_layout()
	UiMotion.panel_in(hint_card, _reduce_motion)


func hide_hint() -> void:
	hint_card.visible = false
	marks.set_hint_cells([])
	_layout()


# ------------------------------------------------------------------ (P5-E2) 함께 풀기 — ARCHITECTURE §7.2 P5 블록 · UI_UX_SPEC §6.10

## 지금 실패 패널 맨 위 줄에 그 NPC의 권유(이름 · 몸 색 얼굴 · core.ui.banner.together_offer) + 「같이 풀기」·「혼자 할래」. 패널이 접혀 있으면 편다.
## 한 세션에 한 번은 화면이 정한다(이 함수는 부르면 보인다)
func show_together_offer(npc_name_key: String, body_color: Color) -> void:
	_together_key = npc_name_key
	_together_color = body_color
	if failure_panel.get_explanation() == null:
		return
	failure_panel.show_together(&"offer", npc_name_key, body_color)
	if not failure_panel.visible:
		unfold_failure()
	_together_chip_on = false
	_layout()


## (D-193) 함께 풀기 친구의 3D 초상을 쓸 자리들(힌트 카드 머리 · 실패 패널 · 🤝 칩). null = 몸 색 원
func set_together_npc(npc: NpcDefinition) -> void:
	for face: HintCard.NpcBadge in [hint_card.badge(), failure_panel.together_face(), _together_chip_face]:
		face.set_npc(npc, _services)


## 힌트 카드 머리 = 그 NPC(이름 · 몸 색 얼굴). 빈 키 = 기본 안내 얼굴
func set_hint_presenter(npc_name_key: String, body_color: Color) -> void:
	hint_card.set_presenter(npc_name_key, body_color)
	_queue_layout()


## 아이가 「같이 풀기」를 고른 세션: 실패 패널 💡 = 「다음 힌트」(같은 동작) · 🤝 칩 없음
func set_together_active(on: bool) -> void:
	failure_panel.set_together_active(on)
	if on:
		_together_chip_on = false
	_layout()


## 마지막 힌트까지 봤음: 지금 실패 패널 맨 위 줄에 core.ui.banner.together_last + ▶| 한 단계씩 강조(패널이 접혀 있으면 접힌 그대로 — 펴면 보인다)
func show_together_last(npc_name_key: String, body_color: Color) -> void:
	_together_key = npc_name_key
	_together_color = body_color
	if failure_panel.get_explanation() != null:
		failure_panel.show_together(&"last", npc_name_key, body_color)
	_layout()


## 「혼자 할래」(단추 · Esc): 권유 줄을 닫고 🤝 칩을 남긴다(언제든 다시) → together_declined
func decline_together() -> void:
	if failure_panel.get_together_state() == &"offer":
		failure_panel.show_together(&"")
	show_together_chip(_together_key, _together_color)
	together_declined.emit()


## 🤝 칩(「같이 풀기」 — 그 NPC 얼굴)을 왼쪽 위에 둔다(힌트 카드가 열려 있으면 닫힐 때까지 숨김). 권유를 거절했거나 답하지 않고 다시 실패했을 때
func show_together_chip(npc_name_key: String, body_color: Color) -> void:
	_together_key = npc_name_key
	_together_color = body_color
	_together_chip_on = true
	_together_chip_face.set_color(body_color)
	_layout()


## 🤝 칩을 보일 차례인가(힌트 카드가 열려 있으면 그려지지는 않는다 — 시험·진단)
func is_together_chip_on() -> bool:
	return _together_chip_on


## 권유 줄이 보이는가(Esc = 혼자 할래 — 화면 handle_back)
func is_together_offer_shown() -> bool:
	return failure_panel.visible and failure_panel.get_together_state() == &"offer"


## 스테이지를 열 때: 권유·칩·힌트 카드 머리·「다음 힌트」를 처음으로
func reset_together() -> void:
	_together_key = ""
	_together_color = Color.WHITE
	_together_chip_on = false
	failure_panel.set_together_active(false)
	if failure_panel.get_together_state() != &"":
		failure_panel.show_together(&"")
	hint_card.set_presenter("", Color.WHITE)
	_layout()


func _on_together_accept() -> void:
	if failure_panel.get_together_state() == &"offer":
		failure_panel.show_together(&"")
	_together_chip_on = false
	_layout()
	together_accepted.emit()


## 같은 실패 3회째 패널에 미리 보일 힌트 1단계 문장 키(스테이지 hints[0].text_key — 없으면 빈 문자열)
func set_hint_preview_key(key: String) -> void:
	_hint_preview_key = key


## 스테이지가 열릴 때: 같은 실패 횟수를 0부터
func reset_failure_streak() -> void:
	_fail_signature = ""
	_fail_repeat = 0


func get_failure_repeat() -> int:
	return _fail_repeat


## 성공 색종이가 나오는 중인가(움직임 줄이기면 없음 — 시험·진단)
func is_confetti_playing() -> bool:
	return _confetti.emitting


## 박자 칩(§6.15 — 구름 발판이 있는 스테이지만): 지금 틱
func set_rhythm(enabled: bool, tick: int = 0) -> void:
	_rhythm_enabled = enabled
	rhythm_chip.visible = enabled
	set_tick(tick)
	_layout()


## 지금 박자(표현 기준 StepInfo.tick — IDLE = 0): 박자 칩 숫자 + 구름 구슬. 박자 0 = 아직 명령 0개라 보코는 처음 칸이다(P8-H — 지난 실행의
## 칸이 남아 아무도 없는 구름에서 발밑 ⏳가 튀지 않게)
func set_tick(tick: int) -> void:
	if tick == 0 and _home_cell is Vector2i:
		_actor_cell = _home_cell
	_show_moment(tick)


func _show_moment(tick: int) -> void:
	_rhythm_number.text = str(tick)
	marks.set_moment(tick, _actor_cell)


## 구름 발판 박자 구슬·4상태 예고(§6.15 — R-β B7): [{id, cell, params}] (화면이 스테이지 정의 + StageSession.cloud_params()로 만든다)
func set_cloud_beads(clouds: Array[Dictionary]) -> void:
	marks.set_cloud_beads(clouds)
	hide_pattern()


# ------------------------------------------------------------------ (P8-H) 구름 리듬 말풍선 · 목표 칸 반짝 · 보드 붙이기

## 그 구름의 리듬 "2박자 있고 1박자 없어"를 구름 위 말풍선으로(§6.15). 안개에 숨은 구름·모르는 id면 닫는다
func show_pattern(cloud_id: String) -> void:
	if cloud_id == _pattern_cloud and pattern_bubble.visible:
		return
	var args: Dictionary = marks.pattern_of(cloud_id)
	if args.is_empty():
		hide_pattern()
		return
	_pattern_cloud = cloud_id
	_pattern_text.set_key(PATTERN_KEY, args)
	pattern_bubble.visible = true
	_layout()


func hide_pattern() -> void:
	_pattern_cloud = ""
	pattern_bubble.visible = false


## 말풍선이 가리키는 구름 id("" = 닫힘)
func get_pattern_cloud() -> String:
	return _pattern_cloud


## 목표 번호들(스테이지 goals.list 차례)이 가리키는 칸을 반짝인다(§4.8 목표 칩 — BUG-0103). 자리가 없는 목표(연료 남기기)·다 채운 목표·안개에 숨은 칸은
## 반짝일 것이 없다 — 그때도 목표 칩이 문장 말풍선을 띄운다(TopBar)
func show_goals(goal_indices: PackedInt32Array) -> void:
	marks.show_goal_cells(_cells_of(goal_indices))


func _cells_of(goal_indices: PackedInt32Array) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var presenter: BoardPresenter = _board.get_presenter() if is_instance_valid(_board) else null
	if presenter != null:
		for i: int in goal_indices:
			for c: Vector2i in presenter.goal_cells(i):
				if not cells.has(c):
					cells.append(c)
	return cells


## (P8-M — BUG-0132) 끝난 실행이 못 이룬 목표 번호들(실행 보고서의 목표 판정 — 여기서 다시 판정하지 않는다)
func _missed_goals() -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	var controller: ExecutionController = _board.get_controller() if is_instance_valid(_board) else null
	var report: RunReport = controller.get_last_report() if controller != null else null
	if report != null:
		for g: Dictionary in report.goal_status:
			if not bool(g["satisfied"]):
				out.append(int(g["goal_index"]))
	return out


## 못 이룬 목표의 칸을 반짝이고 그 칩을 흔들게 한다. 패널 · 카드 뒤의 칸은 반짝이지 않는다(가려진 고리는 어디인지 알려 주지 못한다 — 칩만)
func _show_missed(goal_indices: PackedInt32Array) -> void:
	if goal_indices.is_empty():
		return
	_missed_hidden = _cells_of(goal_indices)
	_glint_clear_cells()
	goals_missed.emit(goal_indices)


## 아직 반짝이지 못한 못 이룬 칸 가운데 지금 가리지 않은 것만 반짝인다(칸마다 한 번)
func _glint_clear_cells() -> void:
	_apply_room(_room_goal)                     # 판이 아직 미끄러지는 중이면 다 비킨 자리로 본다
	var clear_now: Array[Vector2i] = _missed_hidden.filter(_is_cell_clear)
	_apply_room(_room_now)
	_missed_hidden = _missed_hidden.filter(func(c: Vector2i) -> bool: return not clear_now.has(c))
	marks.show_goal_cells(clear_now)


func _kill_fold_glint() -> void:
	if _missed_fold_tween != null and _missed_fold_tween.is_valid():
		_missed_fold_tween.kill()
	_missed_fold_tween = null


func _is_cell_clear(cell: Vector2i) -> bool:
	var p: Variant = marks.cell_point(cell)
	if p == null:
		return false
	var r: float = marks.goal_mark_reach(cell)
	var ring := Rect2((p as Vector2) - Vector2(r, r), Vector2(r, r) * 2.0)
	for c: Control in [failure_panel, failure_chip, hint_card]:
		if c.visible and ring.intersects(Rect2(c.position, c.size)):
			return false
	return true


func _stop_missed() -> void:
	if _missed_tween != null and _missed_tween.is_valid():
		_missed_tween.kill()
	_missed_tween = null
	_missed_hidden.clear()
	_kill_fold_glint()
	goals_missed.emit(PackedInt32Array())


## 3D 보드를 붙인다(부모 BoardFrame의 호스트에 들어올 때 스스로 부른다 — 시험은 직접 불러도 된다). 카메라 맞춤이 바뀌거나 소개가 끝나면 칸 표시를 다시 그린다
func bind_board(stage: PuzzleStage) -> void:
	if stage == null or stage.get_camera_rig() == null:
		return
	if _board != stage:
		_reset_room()
	_board = stage
	var cam: CameraController = stage.get_camera_rig()
	if not cam.board_fit_changed.is_connected(_on_projection_changed):
		cam.board_fit_changed.connect(_on_projection_changed)
		cam.board_intro_finished.connect(_on_projection_changed)
	marks.set_hold(cam.is_intro_playing)
	marks.set_corner_projector(_tile_corners)
	marks.set_body(_boko_circles)
	var presenter: BoardPresenter = stage.get_presenter()
	if presenter != null and not presenter.command_started.is_connected(_on_board_command):
		presenter.command_started.connect(_on_board_command)
		presenter.returned_to_start.connect(marks.puff)
	var controller: ExecutionController = stage.get_controller()
	if controller != null and not controller.state_changed.is_connected(_on_board_state):
		controller.state_changed.connect(_on_board_state)


func _on_host_child(node: Node) -> void:
	if node is PuzzleStage:
		bind_board(node as PuzzleStage)


func _on_host_child_left(node: Node) -> void:
	if node == _board:
		_board = null
		_reset_room()
		marks.set_hold(Callable())
		marks.set_corner_projector(Callable())
		marks.set_body(Callable())
		marks.show_goal_cells([] as Array[Vector2i])
		hide_pattern()
		hide_npc_line()
		_stop_fuel_alarm()
		marks.clear_bursts()


func _on_projection_changed() -> void:
	_room_key = []                                 # 시점이 바뀌었다 — 비킬 자리도 새로(이때는 미끄러지지 않고 바로)
	_kill(_room_tween)
	_room_now = _room_goal
	marks.queue_redraw()
	_queue_layout()                                # 칸에 붙은 말풍선 자리도 새 시점으로


# ------------------------------------------------------------------ (D-193 검토) 카드를 비키는 보드 그림

func _room_camera() -> Camera3D:
	if not is_instance_valid(_board) or not _board.is_inside_tree() or _board.get_camera_rig() == null:
		return null
	var cam: Camera3D = _board.get_camera_rig().get_camera()
	return cam if cam != null and cam.is_inside_tree() and _board.get_camera_rig().get_mode() == CameraController.Mode.BOARD else null


## 카드 · 패널이 자리를 잡은 뒤: 판이 비킬 값을 정하고 그리로 미끄러진다(움직임 줄이기 = 바로)
func _make_room() -> void:
	if _room_camera() == null:
		return
	var blocks: Array[Rect2] = _room_blocks()
	var key: Array = [size, blocks, marks.get_hint_cells() if hint_card.visible else []]
	if key == _room_key:
		return
	var cut: bool = _room_key.is_empty()
	_room_key = key
	var goal: Vector2 = BoardRoom.NONE
	if not blocks.is_empty():
		var cells: Array[Vector2i] = marks.get_hint_cells().duplicate()
		cells.append_array(marks.get_failure_rings())
		for c2: Variant in marks.get_path_numbers().keys():
			cells.append(c2 as Vector2i)
		if _actor_cell is Vector2i:
			cells.append(_actor_cell as Vector2i)
		_room.read(_board, size, cells, marks.get_failure_rings(), _boko_points())
		goal = _room.solve(size, blocks, _camera_corner())
	_go_room(goal, cut)


## 판을 덮는 것(카드 · 패널). 소개 카메라가 움직이는 동안은 비키지 않는다
func _room_blocks() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if not _board.get_camera_rig().is_intro_playing():
		for c: Control in [hint_card, failure_panel]:
			if c.visible:
				out.append(Rect2(c.position, c.size))
	return out


func _camera_corner() -> Rect2:
	var out := Rect2()
	for b: Button in [camera_top_button, camera_left_button, camera_right_button]:
		if b.visible:
			out = Rect2(b.position, b.size) if not out.has_area() else out.merge(Rect2(b.position, b.size))
	return out


## 실패 패널 옆에 친구의 말이 들어갈 자리가 없으면: 판을 가장 작게 해 보고, 그래도 없으면 판을 비키지 않은 채로 본다(까닭을 말로 알려 주는 것이 그 말뿐이다 — 판이 조금
## 가리더라도 말이 먼저). 어디에도 없으면 패널이 접힐 때까지 숨는다
func _find_room_for_words(bounds: Rect2) -> void:
	if _room_camera() == null or not failure_panel.visible:
		return
	for v: Vector2 in [_room.solve(size, _room_blocks(), _camera_corner(), BoardRoom.KEY_MIN), BoardRoom.NONE]:
		_apply_room(v)
		_layout_npc(bounds)
		if npc_bubble.visible:
			_go_room(v, false)
			return
	_apply_room(_room_goal)


func _go_room(goal: Vector2, cut: bool) -> void:
	if goal.is_equal_approx(_room_goal) and goal.is_equal_approx(_room_now):
		_apply_room(goal)
		return
	_room_goal = goal
	_kill(_room_tween)
	if _reduce_motion or cut:
		_slide_room(goal)
		return
	_room_tween = create_tween()
	_room_tween.tween_method(_slide_room, _room_now, goal, BoardRoom.SEC).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _slide_room(v: Vector2) -> void:
	_room_now = v
	_apply_room(v)
	marks.queue_redraw()
	var frame: BoardFrame = get_parent() as BoardFrame
	if frame != null:
		frame.request_redraw()


func _apply_room(v: Vector2) -> void:
	if _room_camera() != null and not _room.points.is_empty():
		_room.apply(_board.get_camera_rig(), v, size.y)


func _reapply_room() -> void:
	_apply_room(_room_now)


func _reset_room() -> void:
	_kill(_room_tween)
	_room = BoardRoom.new()
	_room_now = BoardRoom.NONE
	_room_goal = BoardRoom.NONE
	_room_key = []


static func _kill(tw: Tween) -> void:
	if tw != null and tw.is_valid():
		tw.kill()


## 카드가 떠서 판이 비킨 값(배율 · 옮긴 px — 시험·진단). NONE = 그대로
func get_board_room() -> Vector2:
	return _room_goal


# ------------------------------------------------------------------ (P8-M — BUG-0117 · 0119) 보드 사건 → 2D 반응

## 타일 윗면의 네 꼭짓점(오버레이 좌표) — 붙은 보드의 카메라로. 못 구하면 빈 배열
func _tile_corners(cell: Vector2i) -> PackedVector2Array:
	var out := PackedVector2Array()
	var frame: BoardFrame = get_parent() as BoardFrame
	var cam: Camera3D = _board.get_camera_rig().get_camera() if is_instance_valid(_board) and _board.is_inside_tree() else null
	if frame == null or cam == null or not cam.is_inside_tree():
		return out
	var view: BoardView = _board.get_presenter().get_board_view()
	var scale_to: Vector2 = size / Vector2(frame.get_board_viewport().size)
	var half: float = BoardView.CELL_SIZE * 0.5
	for off: Vector3 in [Vector3(-half, 0.0, -half), Vector3(half, 0.0, -half), Vector3(half, 0.0, half), Vector3(-half, 0.0, half)]:
		var world: Vector3 = view.to_global(view.cell_top(cell) + off)
		if cam.is_position_behind(world):
			return PackedVector2Array()
		out.append(cam.unproject_position(world) * scale_to)
	return out


## (0.5.0) 지금 보코가 그려지는 자리의 3D 점들(판 기준): 발에서 위로 BOKO_BODY의 높이마다. 숨었거나 모르면 빈 목록
func _boko_points() -> Array[Vector3]:
	var out: Array[Vector3] = []
	var actor: ActorView = _board.get_presenter().get_actor_view() if is_instance_valid(_board) and _board.is_inside_tree() and _board.get_presenter() != null else null
	if actor != null and actor.is_visible_in_tree():
		for part: Vector2 in BOKO_BODY:
			out.append(actor.position + Vector3.UP * part.x)
	return out


## (0.5.0) 보코가 그려지는 자리의 원들(오버레이 좌표). 구멍 아래로 떨어진 보코는 타일 **뒤**에 있으므로 칸 표시가 비킬 것이 없다 = 빈 목록
func _boko_circles() -> Array[Vector3]:
	var out: Array[Vector3] = []
	var frame: BoardFrame = get_parent() as BoardFrame
	var points: Array[Vector3] = _boko_points()
	if frame == null or points.is_empty() or points[0].y < FALLEN_Y:
		return out
	var cam: Camera3D = _board.get_camera_rig().get_camera()
	if cam == null or not cam.is_inside_tree():
		return out
	var view: BoardView = _board.get_presenter().get_board_view()
	var scale_to: Vector2 = size / Vector2(frame.get_board_viewport().size)
	var side: Vector3 = cam.global_transform.basis.x.normalized()
	for i: int in range(points.size()):
		var at: Vector3 = view.to_global(points[i])
		if cam.is_position_behind(at):
			return [] as Array[Vector3]
		var p: Vector2 = cam.unproject_position(at) * scale_to
		out.append(Vector3(p.x, p.y, p.distance_to(cam.unproject_position(at + side * BOKO_BODY[i].y) * scale_to)))
	return out


## (0.5.0) 보코가 걷는 동안 칸 표시(번호 · 구슬 · 고리)가 따라 비킨다: BOKO_STEP만큼 움직일 때마다와 멈춘 뒤 한 번만 다시 그린다(틀마다 그리지 않는다)
func _process(_delta: float) -> void:
	var points: Array[Vector3] = _boko_points()
	if points.is_empty():
		return
	var moved: float = points[0].distance_to(_boko_drawn)
	if moved > BOKO_STEP or (moved > 0.01 and points[0].is_equal_approx(_boko_last)):
		_boko_drawn = points[0]
		marks.queue_redraw()
	_boko_last = points[0]


## 보드가 명령 하나를 그리기 시작했다: NPC가 말함 = 말풍선 · 코인을 주움 = 반짝(그 코인이 떠오르는 때) · 연료가 바닥남 = 연료 칸 깜빡
func _on_board_command(events: Array[SimulationEvent], _generation: int, _command_seq: int) -> void:
	for e: SimulationEvent in events:
		if e == null:
			continue
		if e.type == SimulationEventTypes.NPC_SPOKE:
			show_npc_line(String(e.data.get("entity_id", "")), String(e.data.get("line_key", "")))
		elif e.type == SimulationEventTypes.OUT_OF_FUEL:
			_start_fuel_alarm()
		elif e.type == SimulationEventTypes.ITEM_COLLECTED and String(e.data.get("entity_type", "")) == "coin":
			_glint_coin(e, events)


func _glint_coin(e: SimulationEvent, events: Array[SimulationEvent]) -> void:
	var presenter: BoardPresenter = _board.get_presenter() if is_instance_valid(_board) else null
	var coin: EntityView = presenter.get_entity_view(String(e.data.get("entity_id", ""))) if presenter != null else null
	if coin == null or coin.fog_hidden:
		return
	for step: Dictionary in (BoardPresenter.plan(events)["steps"] as Array):
		if step["event"] == e:
			marks.glint(coin.cell, float(step["t"]) / maxf(0.01, presenter.get_speed()))
			return


func _start_fuel_alarm() -> void:
	_stop_fuel_alarm()
	_fuel_out = true
	_set_fuel_lit(true)
	if _reduce_motion:
		return
	_fuel_tween = create_tween()
	for i: int in range(FUEL_BLINKS - 1):
		_fuel_tween.tween_interval(FUEL_BLINK_SEC)
		_fuel_tween.tween_callback(_set_fuel_lit.bind(false))
		_fuel_tween.tween_interval(FUEL_BLINK_SEC)
		_fuel_tween.tween_callback(_set_fuel_lit.bind(true))


func _stop_fuel_alarm() -> void:
	if _fuel_tween != null and _fuel_tween.is_valid():
		_fuel_tween.kill()
	_fuel_tween = null
	_fuel_out = false
	_set_fuel_lit(false)


func _set_fuel_lit(on: bool) -> void:
	_fuel_lit = on
	actor_chip.queue_redraw()


## 연료가 바닥난 실행인가 · 지금 켜져 있는가(시험 · 진단)
func is_fuel_out() -> bool:
	return _fuel_out


func is_fuel_lit() -> bool:
	return _fuel_lit


## 연료 그림 + 숫자를 두르는 주황 테두리(칩 바탕 위 · 그림 아래)
func _draw_fuel_alarm() -> void:
	if not _fuel_lit:
		return
	for i: int in range(_actor_row.get_child_count() - 1):
		var icon: Control = _actor_row.get_child(i) as Control
		if String(icon.get_meta(&"kind", "")) != "fuel":
			continue
		var both: Rect2 = Rect2(icon.position, icon.size).merge(Rect2((_actor_row.get_child(i + 1) as Control).position, (_actor_row.get_child(i + 1) as Control).size))
		var ring := StyleBoxFlat.new()
		ring.bg_color = Color(BlockView.pal(self, &"oops_orange"), 0.35)
		ring.border_color = BlockView.pal(self, &"oops_line")
		ring.set_border_width_all(4)
		ring.set_corner_radius_all(UiTokens.RADIUS_M)
		actor_chip.draw_style_box(ring, Rect2(_actor_row.position + both.position, both.size).grow_individual(6.0, 2.0, 8.0, 2.0))


# ------------------------------------------------------------------ (P8-M — BUG-0117) NPC 말풍선

## 그 보드 NPC(엔티티 id)가 line_key를 말한다. 말이 없거나 이 언어에 문장이 없거나 안개에 숨었으면 아무것도 안 함
func show_npc_line(entity_id: String, line_key: String) -> void:
	hide_npc_line()
	var npc: EntityView = _board.get_presenter().get_entity_view(entity_id) if is_instance_valid(_board) and _board.get_presenter() != null else null
	if npc == null or npc.fog_hidden or line_key.is_empty() or tr(line_key) == line_key:
		return
	var def: NpcDefinition = _services.worlds.get_npc(npc.npc_id) if _services != null and _services.worlds != null and npc.npc_id != &"" else null
	var look: Variant = def.to_dict().get("appearance", null) if def != null else null
	npc_bubble.say(line_key, def.name_key if def != null else "", HintCard.body_color_of((look as Dictionary).get("body_color", null) if look is Dictionary else null), def, _services)
	_npc_cell = npc.cell
	_npc_asks = line_key != BoardSimulation.NPC_THANKS_KEY
	_npc_on = true
	_layout()
	UiMotion.pop_in(npc_bubble, _reduce_motion)
	_npc_tween = create_tween()
	_npc_tween.tween_interval(UiTokens.WARNING_SEC / maxf(0.5, _speed))
	_npc_tween.tween_callback(_on_npc_time)


func hide_npc_line() -> void:
	if _npc_tween != null and _npc_tween.is_valid():
		_npc_tween.kill()
	_npc_tween = null
	_npc_due = false
	_npc_on = false
	_npc_waits = false
	npc_bubble.visible = false


func _settle_npc() -> void:
	_npc_waits = false
	_layout()


## 1.2 s가 지났다: 보드가 멈춰 있으면(한 단계 사이 · 부탁하는 말로 끝난 실패) 남겨 두고, 아니면 사라진다
func _on_npc_time() -> void:
	var state: ExecutionController.State = _board_state()
	if state == ExecutionController.State.PAUSED or (_npc_asks and (failure_panel.visible or state == ExecutionController.State.FAILED)):
		_npc_due = true
		return
	_npc_tween = create_tween()
	_npc_tween.tween_property(npc_bubble, ^"modulate:a", 0.0, UiTokens.PANEL_CLOSE_SEC)
	_npc_tween.tween_callback(hide_npc_line)


## 다음 단계가 시작되면 앞 단계의 말은 사라진다 · 「계속」이나 「멈춤」이면 시간이 지난 말만. (BUG-0135) 「멈춤」 뒤에는 올 단계가 없어 고치는 동안 내내 남아
## 있었다. 아직 1.2 s가 안 된 말은 제 시간까지 둔다 — 부딪힌 것을 보고 바로 멈춘 아이가 까닭을 읽게
func _on_board_state(state: ExecutionController.State) -> void:
	var over: bool = state == ExecutionController.State.STEPPING
	var late: bool = state == ExecutionController.State.RUNNING or state == ExecutionController.State.STOPPED
	if over or (late and _npc_due):
		hide_npc_line()
	if over or (late and (_warning_due or _border_due)):
		_hide_warning()


func _board_state() -> ExecutionController.State:
	var c: ExecutionController = _board.get_controller() if is_instance_valid(_board) else null
	return c.get_state() if c != null else ExecutionController.State.IDLE


## 키보드: 박자 칩에 초점 = 첫 구름의 리듬
func _on_rhythm_focus() -> void:
	rhythm_chip.queue_redraw()
	_step_pattern(0)


func _on_rhythm_blur() -> void:
	rhythm_chip.queue_redraw()
	hide_pattern()


func _on_rhythm_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"ui_right"):
		_step_pattern(1)
	elif event.is_action_pressed(&"ui_left"):
		_step_pattern(-1)
	else:
		return
	rhythm_chip.accept_event()


## 지금 말풍선에서 by칸 옆 구름(보이는 구름만 — 안개 제외, 끝에서 처음으로). 닫혀 있으면 첫 구름
func _step_pattern(by: int) -> void:
	var ids: PackedStringArray = PackedStringArray()
	for cm: Dictionary in marks.cloud_marks():
		ids.append(String(cm["id"]))
	if ids.is_empty():
		hide_pattern()
		return
	var at: int = ids.find(_pattern_cloud)
	show_pattern(ids[0] if at < 0 else ids[posmod(at + by, ids.size())])


## 박자 칩의 포커스 링(PanelContainer는 엔진이 그리지 않는다 — 단추와 같은 테마 링, UI_UX_SPEC §7.1 focus)
func _draw_rhythm_ring() -> void:
	if rhythm_chip.has_focus():
		rhythm_chip.draw_style_box(rhythm_chip.get_theme_stylebox(&"focus", &"Button"), Rect2(Vector2.ZERO, rhythm_chip.size))


## (P6-ED 1b CR-AX-2) 서비스를 받으면 힌트 카드·실패 패널의 🔊 자리에 AX 단추를 끼운다(한 번 — BoardFrame.bind_services가 부른다)
func bind_services(services: AppServices) -> void:
	if services == null:
		return
	_services = services
	if _speech_bound:
		return
	_speech_bound = true
	hint_card.bind_speech(services)
	failure_panel.bind_speech(services)


## 키보드 정지점(화면 루트 Tab 사슬 — 보이는 것 거르기는 화면 몫): 카메라 단추 → 실패 패널(단추·넘친 몸통) → 접힌 칩 → 힌트 카드
func focus_order() -> Array[Control]:
	var out: Array[Control] = [camera_top_button, camera_left_button, camera_right_button]
	out.append(rhythm_chip)                     # (P8-H) 박자 칩(구름이 있는 스테이지만 보임) — 구름 리듬 설명
	out.append_array(failure_panel.focus_order())
	out.append(failure_chip)
	out.append(together_chip)                   # (P5-E2) 🤝 칩(거절 뒤 — 힌트 카드가 닫혀 있을 때만 보임)
	out.append_array(hint_card.focus_order())
	return out


## 보드 90° 돌려 보기 단추(설정 gameplay.allow_camera_rotate — §4.7, 기본 숨김)
func set_camera_rotate_allowed(allowed: bool) -> void:
	_rotate_allowed = allowed
	camera_left_button.visible = allowed
	camera_right_button.visible = allowed
	_queue_layout()


## 접기(✓ 고쳐 볼게 · 편집 시작 · 힌트 카드 열림) — 같은 가장자리 가운데의 작은 칩 "아깝다! ▾"
func fold_failure() -> void:
	if not failure_panel.visible:
		return
	failure_panel.visible = false
	failure_chip.visible = true
	_layout()
	if not _missed_hidden.is_empty():                # (P8-M — BUG-0132) 패널이 가렸던 못 이룬 칸을 이제 반짝인다
		_kill_fold_glint()
		_missed_fold_tween = create_tween()
		_missed_fold_tween.tween_callback(_glint_clear_cells).set_delay(MISSED_ON_FOLD_SEC)


func unfold_failure() -> void:
	if failure_panel.get_explanation() == null:
		return
	failure_chip.visible = false
	if hint_card.visible:
		_failure_edge = &"bottom"
	failure_panel.visible = true
	_layout()
	UiMotion.panel_in(failure_panel, _reduce_motion)


## 실패 패널 높이 상한(WF-08 Regular 200 · Compact 176 — U-UX-19). 글이 다 보이는 높이가 그보다 크면 그 높이(D-193 검토 — 글을 넘김 막대 뒤에 숨기지 않는다. 보드가
## 비켜 주므로 판을 가리지도 않는다). 그래도 보드의 FAILURE_MAX_PART는 넘지 않는다 — 글이 그보다 길면(의사 로케일) 몸통을 넘기되 원인 문장 첫 줄은 보인다(D-059 ②)
func failure_height_cap() -> float:
	var text: float = minf(failure_panel.height_with(failure_panel.min_body_height()), size.y * FAILURE_MAX_PART)
	return maxf(maxf(float(FAILURE_MAX_H[_mode]), text), failure_panel.height_with(failure_panel.first_line_height()))


## 실패 패널이 실제로 붙은 가장자리(&"top" | &"bottom" — 위에 안 들어가면 아래)
func get_failure_edge() -> StringName:
	return _failure_edge_used


## 보이는 표시가 모두 이 사각형 안에 있고 서로 겹치지 않는가(UX-A03·A08 — 시험). 문제 줄 목록(빈 = 통과)
func layout_problems() -> PackedStringArray:
	var out := PackedStringArray()
	var me := Rect2(Vector2.ZERO, size).grow(0.5)
	var shown: Array[Control] = []
	for c: Control in _shown_marks():
		if c.visible:
			shown.append(c)
			var r := Rect2(c.position, c.size)
			if not me.encloses(r):
				out.append("%s %s leaves the board frame %s" % [c.name, r, me])
			if c.get_combined_minimum_size().y > c.size.y + 0.5:
				out.append("%s content needs %.0f px height, has %.0f" % [c.name, c.get_combined_minimum_size().y, c.size.y])
	for i: int in range(shown.size()):
		for j: int in range(i + 1, shown.size()):
			var a: Control = shown[i]
			var b: Control = shown[j]
			if a == banner or b == banner or a == warning_bubble or b == warning_bubble or a == pattern_bubble or b == pattern_bubble:
				continue   # 잠깐 떠서 사라지는 배너·말풍선은 위에 겹쳐도 된다(누를 것을 가리지 않게 배너는 눌러 닫힘). 성공 말풍선은 겹치지 않게 놓는다
			if Rect2(a.position, a.size).grow(-0.5).intersects(Rect2(b.position, b.size).grow(-0.5)):
				out.append("%s overlaps %s" % [a.name, b.name])
	return out


## 보드 위에 뜨는 표시 전부(겹침을 보는 것)
func _shown_marks() -> Array[Control]:
	return [failure_panel, failure_chip, hint_card, warning_bubble, npc_bubble, pattern_bubble, banner, success_bubble, actor_chip, rhythm_chip,
			camera_top_button, camera_left_button, camera_right_button, together_chip]


# ------------------------------------------------------------------ 배치

func _queue_layout() -> void:
	if is_inside_tree() and not _layout_queued:
		_layout_queued = true
		_run_queued_layout.call_deferred()


func _run_queued_layout() -> void:
	_layout_queued = false
	_layout()


func _layout() -> void:
	var m: float = float(MARGIN[_mode])
	var b: float = float(BUTTON_PX)
	var w: float = size.x
	var h: float = size.y
	# 카메라 단추: 오른쪽 위 세로 줄
	var cy: float = m
	for cb: Button in [camera_top_button, camera_left_button, camera_right_button]:
		if cb.visible:
			cb.position = Vector2(w - m - b, cy)
			cb.size = Vector2(b, b)
			cy += b + float(UiTokens.GAP_S + 4)
	var cam_w: float = b + float(UiTokens.GAP_S + 4)
	# 힌트 카드: 왼쪽 위
	if hint_card.visible:
		var hw: float = minf(hint_card.card_width(), w - 2.0 * m - cam_w)
		hint_card.position = Vector2(m, m)
		hint_card.fit_width(hw)
		hint_card.size = Vector2(hw, 0.0)
		hint_card.size = Vector2(hw, minf(hint_card.get_combined_minimum_size().y, h - 2.0 * m))
	# (P5-E2) 🤝 칩: 힌트 카드 자리(왼쪽 위) — 카드가 닫혀 있을 때만. 위 가장자리 실패 패널은 카메라 줄 아래라 겹치지 않는다
	together_chip.visible = _together_chip_on and not hint_card.visible
	if together_chip.visible:
		var tw: float = minf(maxf(b * 2.0, together_chip.get_combined_minimum_size().x), w - 2.0 * m - cam_w)
		together_chip.size = Vector2(tw, b)
		together_chip.position = Vector2(m, m)
	# 실패 패널: 위(카메라 줄 아래) 또는 아래 가장자리, 너비 = 사각형 − 2m
	var bottom_used: float = h - m
	var chips_hidden: bool = false
	if failure_panel.visible:
		var pw: float = w - 2.0 * m
		failure_panel.size = Vector2(pw, failure_panel.size.y)
		var top_y: float = m + b + float(UiTokens.GAP_S + 4)        # 위 가장자리 = 카메라 단추 줄 아래
		var edge: StringName = _failure_edge
		var ph: float = 0.0
		# 넘치는 글은 넘김 막대 자리만큼 좁혀 잰다. 지금 꼴(넘침 · 아님)부터 재고 바뀔 때만 다른 꼴로 — 두 너비를 번갈아 재면 배치가 배치를 끝없이 부른다(BUG-0096 꼴)
		for bar: bool in ([true, false] if failure_panel.is_body_scrolling() else [false, true]):
			failure_panel.fit_width(pw, bar)
			var need: float = failure_panel.content_height()
			edge = _failure_edge
			if edge == &"top" and top_y + need > h - m:
				edge = &"bottom"                                    # 위에 안 들어가면 아래(가장자리 높이가 더 크다)
			var most: float = h - m - top_y                         # 어느 가장자리든 카메라 단추 줄을 덮지 않는다
			if edge == &"bottom" and hint_card.visible:
				most = minf(most, maxf(failure_panel.fixed_height(), h - m - hint_card.position.y - hint_card.size.y - float(UiTokens.GAP_S + 4)))     # 힌트 카드도
			ph = minf(minf(need, failure_height_cap()), most)       # 상한(머리말·단추 + 문장 한 줄은 늘 보이게 그보다 작지 않게)
			if bar == (ph < need - 0.5):
				failure_panel.set_body_fits(not bar)                # 모자라면 몸통만 넘긴다(머리말·버튼은 늘 보임 — D-059 ②)
				break
		failure_panel.size = Vector2(pw, ph)
		if edge == &"top":
			failure_panel.position = Vector2(m, top_y)
			chips_hidden = failure_panel.position.y + ph + float(UiTokens.GAP_S + 4) > h - m - b
		else:
			failure_panel.position = Vector2(m, h - m - ph)
			bottom_used = failure_panel.position.y - float(UiTokens.GAP_S + 4)
			chips_hidden = bottom_used - b < m + b                  # 패널이 거의 다 덮으면 아래 칩을 잠깐 숨김
		_failure_edge_used = edge
	_make_room()
	_apply_room(_room_goal)                                     # 아래 자리들은 판이 다 비킨 뒤의 칸 자리로 잡는다(끝에서 지금 값으로)
	if failure_chip.visible:
		var fw: float = maxf(b * 2.0, failure_chip.get_combined_minimum_size().x)
		failure_chip.size = Vector2(minf(fw, w - 2.0 * m), b)
		failure_chip.position = Vector2((w - failure_chip.size.x) * 0.5, h - m - b)
	if success_bubble.visible and _layout_success(w, h, m, cam_w):
		chips_hidden = true                                     # 아래 가장자리의 성공 말풍선 — 아래 칩을 잠깐 숨김
	# 아래 칩: 왼쪽 = 보코 상태, 오른쪽 = 박자(실패 패널이 아래면 그 위로)
	for chip: PanelContainer in [actor_chip, rhythm_chip]:
		chip.set_meta(&"hidden_by_panel", chips_hidden and (chip.visible or bool(chip.get_meta(&"hidden_by_panel", false))))
		if chip == rhythm_chip:
			chip.visible = _rhythm_enabled and not chips_hidden and bottom_used - b >= cy      # 같은 오른쪽 줄의 카메라 단추(cy = 그 아래 + 12)에 붙지 않게
		elif chips_hidden:
			chip.visible = false
		if not chip.visible:
			continue
		chip.size = chip.get_combined_minimum_size()
		var x: float = m if chip == actor_chip else w - m - chip.size.x
		chip.position = Vector2(x, bottom_used - chip.size.y)
	# 경고 말풍선: 그 칸(또는 보코) 위, 사각형 안으로 당김
	if warning_bubble.visible:
		var ww: float = clampf(float(WARNING_W[_mode]), 0.0, w - 2.0 * m)
		_set_wrap_width(_warning_text, ww - _panel_chrome(warning_bubble) - _warning_icon.custom_minimum_size.x - float(UiTokens.GAP_S))
		warning_bubble.size = Vector2(ww, 0.0)
		var need: Vector2 = warning_bubble.get_combined_minimum_size()
		if need.x > ww:
			ww = minf(need.x, w - 2.0 * m)
		warning_bubble.size = Vector2(ww, need.y)
		warning_bubble.size = Vector2(ww, warning_bubble.get_combined_minimum_size().y)
		var at := Vector2(w * 0.5, h * 0.35)
		if _warning_anchor is Vector2i:
			var p: Variant = marks.cell_point(_warning_anchor as Vector2i)
			if p != null:
				at = (p as Vector2) - Vector2(0.0, maxf(48.0, marks.cell_px(_warning_anchor as Vector2i) * 1.4))
		var pos := Vector2(at.x - warning_bubble.size.x * 0.5, at.y - warning_bubble.size.y)
		pos.x = clampf(pos.x, m, w - m - warning_bubble.size.x)
		pos.y = clampf(pos.y, m, h - m - warning_bubble.size.y)
		warning_bubble.position = pos
	# (P8-H) 구름 리듬 말풍선: 그 구름 위(한 줄이면 글 너비만큼 — 길면 PATTERN_MAX_W에서 줄바꿈), 사각형 안으로 당김
	if pattern_bubble.visible:
		var chrome: float = _panel_chrome(pattern_bubble) + 32.0 + float(UiTokens.GAP_S)
		var one: float = ceilf(AutoFit.text_width(_pattern_text, AutoFit.shown_text(_pattern_text), _pattern_text.get_theme_font_size(&"font_size"))) + 2.0
		_set_wrap_width(_pattern_text, minf(one, minf(PATTERN_MAX_W, w - 2.0 * m - chrome)))
		pattern_bubble.size = Vector2.ZERO
		pattern_bubble.size = pattern_bubble.get_combined_minimum_size()
		var pat := Vector2(w * 0.5, h * 0.35)
		for cm: Dictionary in marks.cloud_marks():
			var pp: Variant = marks.cell_point(cm["cell"]) if String(cm["id"]) == _pattern_cloud else null
			if pp != null:
				pat = (pp as Vector2) - Vector2(0.0, maxf(48.0, marks.cell_px(cm["cell"]) * 1.1))
		pattern_bubble.position = Vector2(clampf(pat.x - pattern_bubble.size.x * 0.5, m, maxf(m, w - m - pattern_bubble.size.x)),
				clampf(pat.y - pattern_bubble.size.y, m, maxf(m, h - m - pattern_bubble.size.y)))
	# 배너: 가운데
	if banner.visible:
		var bw: float = minf(w - 2.0 * m, maxf(w * 0.7, 320.0))
		_set_wrap_width(_banner_text, bw - _panel_chrome(banner) - _banner_icon.custom_minimum_size.x - float(UiTokens.GAP_M))
		banner.size = Vector2(bw, 0.0)
		banner.size = Vector2(bw, minf(banner.get_combined_minimum_size().y, h - 2.0 * m))
		banner.position = Vector2((w - bw) * 0.5, (h - banner.size.y) * 0.5)
		banner.pivot_offset = banner.size * 0.5        # 튀어 오름 중심 = 지금 크기의 가운데(크기가 정해진 뒤 다시)
	if _npc_on and not _npc_waits:                     # 맨 나중 — 다른 표시가 자리 잡은 뒤 빈 곳에
		var bounds := Rect2(m, m, w - 2.0 * m, h - 2.0 * m)
		_layout_npc(bounds)
		if not npc_bubble.visible:
			_find_room_for_words(bounds)
	_apply_room(_room_now)


## (P8-M) NPC 말풍선: 보코 · 그 NPC · 떠 있는 모든 표시를 비킨 자리. 그런 자리가 없으면 날 때까지 숨긴다(배치할 때마다 다시 본다)
func _layout_npc(bounds: Rect2) -> void:
	var p: Variant = marks.cell_point(_npc_cell)
	if p == null:
		npc_bubble.visible = false
		return
	var px: float = marks.cell_px(_npc_cell)
	var body := Rect2((p as Vector2) - Vector2(px * 0.4, px * 1.1), Vector2(px * 0.8, px * 1.45))
	var blocked: Array[Rect2] = [_boko_rect()]
	for c: Control in _shown_marks():
		if c.visible and c != npc_bubble:
			blocked.append(Rect2(c.position, c.size))
	npc_bubble.visible = npc_bubble.place(bounds, Vector2((p as Vector2).x, body.position.y), body, blocked, _mode)


## 성공 말풍선(§6.11) — 크기: 한 줄이면 글 너비만큼, 길면 낱말 사이에서 줄바꿈. 자리: 아래 가장자리. 보코를 가리면 위(SUCCESS_TOP_Y, 카메라 단추 줄 왼쪽).
## 힌트 카드(왼쪽 위)가 열려 있으면 언제나 아래. → 아래에 놓았는가
func _layout_success(w: float, h: float, m: float, cam_w: float) -> bool:
	var face: float = float(SUCCESS_FACE_PX[_mode])
	_success_face.custom_minimum_size = Vector2(face, face)
	_success_badge.custom_minimum_size = Vector2(face, face)
	_success_star.visible = _mode == "regular"
	_success_text.theme_type_variation = &"HeadingLabel" if _mode == "regular" else &"MessageLabel"
	_fit_success(w - 2.0 * m)
	var boko: Rect2 = _boko_rect()
	var low := Rect2(Vector2((w - success_bubble.size.x) * 0.5, h - m - success_bubble.size.y), success_bubble.size)
	var at: Rect2 = low
	if low.intersects(boko) and not hint_card.visible:
		_fit_success(w - 2.0 * m - cam_w)
		var y: float = clampf(boko.position.y - float(UiTokens.GAP_S) - success_bubble.size.y, m, SUCCESS_TOP_Y)      # 보코 머리가 더 위면 그만큼 올린다
		var high := Rect2(Vector2(m + (w - 2.0 * m - cam_w - success_bubble.size.x) * 0.5, y), success_bubble.size)
		if high.intersects(boko):
			_fit_success(w - 2.0 * m)                              # 어디에도 다 비킬 수 없다 — 아래
		else:
			at = high
	success_bubble.position = at.position
	success_bubble.pivot_offset = success_bubble.size * 0.5
	return at == low


## 말풍선을 너비 room 안에 맞춘다
func _fit_success(room: float) -> void:
	var text_w: float = room - _panel_chrome(success_bubble) - float(SUCCESS_FACE_PX[_mode]) - float(UiTokens.GAP_M)
	if _success_star.visible:
		text_w -= _success_star.custom_minimum_size.x + float(UiTokens.GAP_M)
	var line: String = tr(_success_text.get_key())
	var px: int = _success_text.get_theme_font_size(&"font_size")
	_success_text.text = AutoFit.break_at_spaces(_success_text, line, text_w, px)
	_set_wrap_width(_success_text, minf(ceilf(AutoFit.text_width(_success_text, line, px)) + 2.0, text_w))
	success_bubble.size = Vector2.ZERO
	success_bubble.size = success_bubble.get_combined_minimum_size()


## 보코 몸이 그려지는 자리(오버레이 좌표 — 칸 윗면 가운데에서 위로 한 칸 남짓). 모르면 빈 사각형
func _boko_rect() -> Rect2:
	var p: Variant = marks.cell_point(_actor_cell as Vector2i) if _actor_cell is Vector2i else null
	if p == null:
		return Rect2()
	var px: float = marks.cell_px(_actor_cell as Vector2i)
	return Rect2((p as Vector2) - Vector2(px * 0.35, px), Vector2(px * 0.7, px * 1.35))


## 줄바꿈 라벨의 너비를 미리 정한다(최소 높이가 컨테이너 정렬 전의 옛 너비로 계산돼 상자가 잠깐 커지지 않게)
func _set_wrap_width(l: Label, width: float) -> void:
	var tw: float = floorf(maxf(32.0, width))
	if absf(l.custom_minimum_size.x - tw) < 0.5:
		return                                   # 같으면 건드리지 않는다(최소 크기 알림 → 다시 배치 고리가 생기지 않게)
	l.custom_minimum_size = Vector2(tw, 0.0)
	l.size = Vector2(tw, l.size.y)
	l.update_minimum_size()                      # 라벨은 너비가 바뀌어도 앞 너비의 높이를 기억한다 — 처음 뜨는 상자가 한 프레임 크게 그려지지 않게


## 패널 스타일 좌우 안쪽 여백 합
func _panel_chrome(p: PanelContainer) -> float:
	var box: StyleBox = p.get_theme_stylebox(&"panel")
	return (box.get_margin(SIDE_LEFT) + box.get_margin(SIDE_RIGHT)) if box != null else 0.0


func _edge_away_from(cells: Array[Vector2i]) -> StringName:
	var ys: Array[float] = []
	for c: Vector2i in cells:
		var p: Variant = marks.cell_point(c)
		if p != null:
			ys.append((p as Vector2).y)
	if _actor_cell is Vector2i:
		var pa: Variant = marks.cell_point(_actor_cell as Vector2i)
		if pa != null:
			ys.append((pa as Vector2).y)
	if ys.is_empty():
		return &"bottom"
	var sum: float = 0.0
	for y: float in ys:
		sum += y
	return &"top" if sum / float(ys.size()) > size.y * 0.5 else &"bottom"


func _hide_warning() -> void:
	if _warning_tween != null and _warning_tween.is_valid():
		_warning_tween.kill()
	_warning_tween = null
	_warning_due = false
	warning_bubble.visible = false
	show_warning_cells([] as Array[Vector2i])


func _on_hint_closed() -> void:
	hide_hint()
	hint_closed.emit()


func _on_banner_input(event: InputEvent) -> void:
	if not _is_press(event):
		return
	if is_success_shown():
		_skip_success()
	else:
		_hide_banners()


## 성공 연출을 누름: 닫고 화면에 알린다(보상이 기다리면 바로 연다 — 보상이 이미 끝났으면 닫히기만)
func _skip_success() -> void:
	dismiss_success()
	result_skip_requested.emit()


## 성공 말풍선 · 배너를 거둔다(알리지 않음). (0.5.0) 보상 카드가 열릴 때도 — 카드에 반쯤 덮인 말이 남지 않게
func dismiss_success() -> void:
	if not is_success_shown():
		return
	_hide_banners()
	if bool(actor_chip.get_meta(&"hidden_by_panel", false)):
		actor_chip.visible = true                             # 말풍선이 잠깐 숨겼던 아래 칩을 되돌린다(박자 칩은 _layout이)
	_layout()


static func _is_press(event: InputEvent) -> bool:
	return event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT


func _hide_banners() -> void:
	banner.visible = false
	success_bubble.visible = false
	_confetti.emitting = false


## 색종이(움직임 줄이기 = 없음): 그 상자의 위쪽 가운데에서
func _throw_confetti(from: Control) -> void:
	if _reduce_motion:
		return
	_confetti.position = from.position + Vector2(from.size.x * 0.5, from.size.y * 0.3)
	_confetti.restart()
	_confetti.emitting = true


## (P8-J) 성공 말풍선: [얼굴] [이름 / 말] [★] — 얼굴 = 보코 또는 그 NPC의 3D 초상(힌트 카드와 같은 NpcBadge — 색만으로 알리지 않게 이름이 함께)
func _build_success_bubble() -> void:
	success_bubble = PanelContainer.new()
	success_bubble.name = "SuccessBubble"
	success_bubble.theme_type_variation = &"BannerPanel"
	success_bubble.mouse_filter = Control.MOUSE_FILTER_STOP
	success_bubble.gui_input.connect(_on_banner_input)
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	success_bubble.add_child(row)
	_success_face = HintCard.NpcBadge.new(88.0)
	_success_face.name = "Boko"
	_success_face.set_color(LowPolyPalette.BOKO_BODY)
	_success_face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_success_face)
	_success_badge = HintCard.NpcBadge.new(88.0)
	_success_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_success_badge)
	var col: VBoxContainer = UiBuild.vbox(0)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(col)
	_success_name = UiBuild.loc_text("", {}, &"CaptionLabel")
	_success_name.name = "Speaker"
	_success_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_success_name)
	_success_text = UiBuild.loc_text("", {}, &"HeadingLabel")
	_success_text.name = "Text"
	_success_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_success_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_success_text)
	_success_star = _icon_rect("banner_star", 56)
	_success_star.name = "Star"
	row.add_child(_success_star)
	success_bubble.visible = false
	success_bubble.minimum_size_changed.connect(_queue_layout)
	add_child(success_bubble)


func _chip_panel(node_name: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = node_name
	p.theme_type_variation = &"ChipPanel"
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


func _icon_rect(icon_name: String, px: int) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(ICON_DIR + icon_name + ".svg") as Texture2D
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(px, px)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _icon_button(node_name: String, icon_name: String, key: String) -> Button:
	var b: Button = UiBuild.button("", &"IconButton")
	b.name = node_name
	b.icon = load(ICON_DIR + icon_name + ".svg") as Texture2D
	b.tooltip_text = key
	b.add_theme_constant_override("icon_max_width", 40)
	add_child(b)
	return b
