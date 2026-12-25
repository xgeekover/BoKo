class_name WorldMapScreen
extends Control
## 월드 선택(월드맵) `world_map`(UI_UX_SPEC §2.1 #2 · WF-03 · Queen D-074 Q-P4-8) — P4-U 단계 3.
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3). args = {}(§5.14.3 WORLD_MAP 행).
## 데이터 = WorldMapModel.build(services)(WorldManager.list_world_cards + 레지스트리 + 진행 읽기). **등록된 월드만** 섬 이름표가 된다.
## 구성(WF-03): 위 막대(← 뒤로 · 제목 · ⭐ 별 합 · 🪙 코인 · 👕 보코 · ⚙ 설정 — 📖 배움 노트는 P6 다른 일꾼 몫이라 아직 없음) · 가운데 섬 이름표 줄(섬마다 버튼 —
##   이름·⭐ n/m·상태 표식, 한 쪽 최대 6개 — 넘으면 ◀▶) · 아래 선택한 섬 카드(이름·태그라인·별·진행 · 섬 설명 · 상태 줄 · [🎬 이야기 보기] [📋 스테이지]
##   [들어가기 ▶](주 행동)). (그림 다듬기 — D-193) 카드 = 왼쪽 월드 강조색 띠(AccentCard) · 큰 섬 그림 · 별 막대(StarBar) · 상태 줄은 단추 줄 왼쪽
##   (칸이 모자라면 위로 줄바꿈) — 카드가 낮아져 3D 섬이 더 크게 보인다. ⭐ · 🪙 = 흰 칩 하나.
## **섬 설명(P8-K — REQ-MOD-029 Must)**: 모듈 작가가 꼭 쓰는 manifest `description`(이 섬에서 무엇을 하나 — 한 줄 소개 = 구호와 다른 글)을 머리줄 아래 **제 줄**에
##   카드 폭 그대로 보인다: 태그라인 칸을 좁히지 않고, 상태 줄(잠김 조건 · 완료)보다 먼저 읽힌다. 잠긴 섬에도 보인다(다음에 가고 싶게). 쉬는 중 섬은 숨김.
## 카드 상태: 열림 · 잠김(남은 조건 최대 2줄 — WorldMapModel.unlock_line, 들어가기 비활성) · 완료(✓) · 쉬는 중(core.module.resting.* — SV-2,
##   들어가기 비활성) · 간주(열림과 같게 — 아이에게 차이 없음). "새 섬이 열렸어!" = 그 섬이 is_new일 때만(등록된 다음 월드가 있을 때만 생긴다).
## 흐름(R-19 — GameManager 흐름 요청·읽기 질의만): 들어가기 = enter_world(T6) · 스테이지 = UIManager.push(stage_select, {world_id}) ·
##   이야기 다시 보기 = GameManager의 다시 보기 흐름 요청(**`replay_world_intro(world_id)` — P4-G 변경 요청 CR-U1**: 없으면 버튼을 만들지 않는다,
##   목적지 없음 = 숨김) — 그 섬에 한 번 들어갔고(first_entered_at) 그 월드에 hub.intro_cutscene이 있을 때만 · ⚙ = T15 · ← / Esc = 월드맵 흐름이면
##   T12 back_to_main_menu, 아니면(다른 화면 위 push) UIManager가 pop.
##   **(P5-E1 — UI_UX_SPEC §2.4 다시 보기 · WF-03)** 🎬 = 처음 이야기(위 조건) · 마지막 이야기(완료 기록 ∧ completion.cutscene — `replay_world_complete`,
##   T6c). 둘 다 볼 수 있으면 🎬 바로 위 작은 고르기 칸 「처음 이야기」·「끝 이야기」(↑↓·Enter, Esc·칸 밖 누름 = 닫기), 하나면 바로 그것.
## **(P6-CS — 단계 1b)** 👕 「보코」 = UIManager.push(character_status, {tab: wardrobe})(WF-03 위 막대 · WF-12 — 꾸미기 탭으로 바로). 덮였다 다시
##   보이면(보코 상태에서 돌아옴) 별·코인 숫자를 다시 읽는다(산 만큼 줄어든 코인). "새 섬이 열렸어!" 줄이 처음 보일 때 `core.sfx.unlock_world` 한 번
##   (CR-SN-1 — 짝 그림 = 그 줄과 ⭐ 아이콘, 화면마다 한 번 · AudioManager를 모르므로 UIManager.request_sfx).
## **(P6-I0 — CR-LG-6)** 📖 「배움 노트」 = UIManager.push(learning_guide, {tab: blocks, stage_id: ""})(UI_UX_SPEC §2.1 들어오는 길 — 월드맵에서 연 노트는
##   이야기 다시 보기가 켜진다). UIManager 화면 표에 learning_guide가 있을 때만 보인다(bind_ui — 목적지 없음 = 숨김, D-061).
##   위 막대가 화면 폭을 넘으면(Compact 1280 × 큰 글자 · 긴 번역 — 의사 로캘 xx) 칸 사이를 좁힌 다음 📖 → 스튜디오 → ⚙ → 👕 → ← 순서로 글을 숨겨 아이콘만
##   (폭 64 · 툴팁 = 그 글), 그래도 넘치면 제목을 숨긴다(_fit_top_bar — 프로그램 영역 🔒 칩 Compact 아이콘만 선례). ko·en 보통 글자 Compact에서 👕는 글과
##   함께 보인다(📖 · 스튜디오 · 코인이 많으면 ⚙ = 아이콘만일 수 있음).
## **(0.4.0 — STUDIO.md 3절)** 「스튜디오」 = GameManager.open_studio(T19). 언제나 보인다 — 아직 안 열렸으면(StudioService.is_unlocked) 자물쇠가 붙고, 누르면
##   어느 미션을 끝내면 열리는지 토스트로 말한다.
## 3D(WorldMap3D — ContentRoot, 같은 폴더)와는 그룹으로 만난다: 쪽(page)이 바뀌면 show_islands, 선택이 바뀌면 select, 섬 클릭(island_pressed) = 선택.
##   3D가 없어도(시험·다른 화면 위 push) 화면은 그대로 쓸 수 있다.
## 키보드(P4-FH RB-07 — WF-03 "←→ 섬 선택, Enter 들어가기, Tab으로 상단 버튼" · UI_UX_SPEC §8 Tab = 영역 단위): 이름표 줄은 **Tab 정지점 하나**
##   (고른 섬 이름표만 FOCUS_ALL, 나머지는 FOCUS_CLICK — 마우스 누름은 그대로 초점·고르기) · 이름표에서 ←→ = 앞·다음 섬 고르기(초점이 따라감,
##   쪽이 넘으면 다음 쪽) · Tab = 이름표 → 카드 단추(이야기·스테이지·들어가기) → 위 막대(← · ⚙). 전에는 Tab이 다음 이름표로 가며 그 섬을 골라
##   고른 섬의 「스테이지」·「이야기 보기」에 키보드로 닿지 못했다.
## Compact(P4-FH CR-I2-6): 섬 카드가 이름표 줄 아래를 덮어 이름표 아래쪽이 눌리지 않았다(1280×720 — 카드 위 405~482 < 이름표 아래 502).
##   Compact에서는 이름표 줄(TAG_Y_COMPACT)·3D 섬 줄(ISLAND_Y_COMPACT — WorldMap3D.set_screen_y)을 올리고 카드의 위아래 여백·줄 간격을 줄인다.
## 긴 이름(P4-FH D-090 — 의사 로캘 xx가 모듈 문장도 만들자 Compact 이름표 이름이 3줄이 돼 2줄만 보였다, UX-A03·IT-LO-08 창 시험): **이름은 다 보인다**
##   (WF-03 "잠김이어도 이름 그대로 — 기대감", 말줄임 없음): 이름표 폭 = 칸 폭에 맞춰 넓힘(기본 ~ TAG_MAX_W) · 이름 글자 = AutoFit 줄바꿈 맞춤(2줄 안,
##   100 → 85 %) · Compact 한 쪽 섬 수 PAGE_SIZE_COMPACT(칸 폭 ≥ 256 — 정본 "한 쪽 최대 6개" 안) · 쉬는 중 섬 이름표 = 짧은 이름
##   `core.ui.map.resting_name`(카드에는 쉬는 중 제목·본문 전체). 카드 이름도 줄바꿈 맞춤(2줄, CARD_NAME_MAX_W 넘으면 줄바꿈 — xx 크게에서 카드가
##   화면 밖으로 넓어졌다). 그래도 카드가 이름표 줄까지 높아지면(쉬는 중 섬 + xx·큰 글자 등) 이름표 줄·3D 섬 줄을 그만큼 위로 올린다(_relayout_band —
##   위 막대 아래까지. 보통 카드에서는 움직이지 않는다).

const TAG_BAND: float = 0.8                         # = WorldMap3D.BAND(섬 줄과 이름표 줄이 같은 칸 나누기)
const TAG_Y: float = 0.60                           # 이름표 줄 위쪽 자리(화면 높이 비율 — 섬 줄 WorldMap3D.SCREEN_Y 바로 아래)
const TAG_Y_COMPACT: float = 0.45                   # (CR-I2-6) Compact 이름표 줄 — 720 높이에서 324~452(카드 위보다 위)
const ISLAND_Y_COMPACT: float = 0.35                # (CR-I2-6) Compact 3D 섬 줄(WorldMap3D.set_screen_y — 이름표 바로 위, 위 막대 아래)
const CARD_GAP_COMPACT: int = 12                    # (CR-I2-6) Compact 카드 줄 간격(Regular = GAP_M)
const CARD_PAD_COMPACT: int = 16                    # (CR-I2-6) Compact 카드 위·아래 안쪽 여백(Regular = 테마 CardPanel GAP_L)
const TAG_SIZE_REGULAR := Vector2(220.0, 136.0)
const TAG_SIZE_COMPACT := Vector2(156.0, 128.0)
const CARD_WIDTH_REGULAR: float = 1040.0
const CARD_WIDTH_COMPACT: float = 1184.0           # (D-090) Compact 카드 = 논리 1280 − 좌우 48(넓을수록 줄바꿈이 줄어 카드가 낮다 — 이름표 줄을 덮지 않게)
const TAGLINE_MIN_W: float = 240.0                  # (P4-I2 결함 D5) 섬 카드 태그라인 줄바꿈 칸 최소 폭
const STATUS_MAX_W: float = 420.0                   # (D-193) 상태 줄이 단추 옆에 설 때 바라는 폭의 상한(글이 짧으면 그만큼만) — 모자라면 단추 위 줄로
const CARD_ICON_SIZE := Vector2(80.0, 80.0)
const TAG_MAX_W: float = 300.0                      # (D-090) 이름표 폭 상한 — 칸이 넓으면(섬이 적으면) 이만큼까지 넓혀 이름을 2줄 안에
const PAGE_SIZE_COMPACT: int = 4                    # (D-090) Compact 한 쪽 섬 수(1280 논리 × 0.8 / 4 = 256 칸 — 정본 최대 6 안)
const NAME_LINES: int = 2                           # 이름표·카드 이름 최대 줄(넘치면 AutoFit이 글자를 줄인다)
const CARD_NAME_MAX_W: float = 300.0                # (D-090) 카드 이름 칸 상한 — 넘는 이름은 이 폭에서 줄바꿈(카드가 화면보다 넓어지지 않게)
const RESTING_TAG_KEY: String = "core.ui.map.resting_name"   # 쉬는 중(미등록) 섬 이름표의 짧은 이름
const ENTER_SIZE := Vector2(280.0, 88.0)            # WF-03 주 행동 280×88
const REPLAY_SIZE := Vector2(240.0, 64.0)
const STAGES_SIZE := Vector2(200.0, 64.0)
const TOP_BUTTON_SIZE := Vector2(160.0, 64.0)
const ICON_SIZE := Vector2(40.0, 40.0)
const ICON_DIR: String = "res://assets/ui/icons/ui/"
const REPLAY_METHOD: StringName = &"replay_world_intro"   # CR-U1(P4-G) — GameManager에 생기면 버튼이 나타난다
const REPLAY_COMPLETE_METHOD: StringName = &"replay_world_complete"   # (P5-E1) T6c — 마지막 이야기
## (P5-E1 — UI_UX_SPEC §2.4 다시 보기 · WF-03) 🎬 고르기 칸: 이야기 종류 → [노드 이름, 글 키, GameManager 메서드]
const STORY_CHOICES: Dictionary = {
	&"intro": ["Intro", "core.ui.map.story_intro", &"replay_world_intro"],
	&"complete": ["Complete", "core.ui.map.story_complete", &"replay_world_complete"],
}
const STORY_CHOICE_SIZE := Vector2(240.0, 64.0)
const CHARACTER_SCREEN: StringName = &"character_status"          # (P6-CS) 👕 목적지
const CHARACTER_TAB: StringName = &"wardrobe"
const CHARACTER_KEY: String = "core.ui.character"                  # (P6-I0 Q-EX-2 · CR-CS-6) 👕 글 = UI_UX_SPEC 「Character Status」 키 — 탐험 HUD 👕와 한 키
const GUIDE_SCREEN: StringName = &"learning_guide"               # (P6-I0 CR-LG-6) 📖 목적지
const GUIDE_TAB: StringName = &"blocks"
const STUDIO_KEY: String = "core.ui.studio"                       # (0.4.0 — STUDIO.md 3절) 스튜디오 들어가는 단추
const STUDIO_LOCKED_KEY: String = "core.ui.toast.studio_locked"
const STUDIO_LOCK_PX: float = 28.0
const UNLOCK_WORLD_SFX: StringName = &"core.sfx.unlock_world"     # (P6-CS — CR-SN-1) 새 섬 줄의 짝 소리

var _services: AppServices = null
var _ui: UIManager = null
var _entries: Array[WorldMapModel.Entry] = []
var _page: int = 0
var _selected: StringName = &""
var _focus_pick: StringName = &""          # 이번 입력에서 포커스가 막 고른 섬(그 틀 끝에 지움 — N-I2-08)
var _down_was_selected: bool = true        # 지금 누름이 시작될 때 그 섬이 이미 골라져 있었나(pressed만 오면 참)
var _tags: Dictionary = {}                 # world_id → Button
var _tag_row: HBoxContainer = null
var _tag_band: HBoxContainer = null
var _card_col: VBoxContainer = null
var _middle: Control = null
var _prev: Button = null
var _next: Button = null
var _back: Button = null
var _settings: Button = null
var _character: Button = null              # (P6-CS) 👕 보코
var _guide: Button = null                  # (P6-I0 CR-LG-6) 📖 배움 노트
var _studio: Button = null                 # (0.4.0) 스튜디오(📖와 👕 사이)
var _studio_lock: TextureRect = null       # 아직 안 열렸으면 단추 그림 모서리의 자물쇠
var _refit_pending: bool = false            # (P6-I0) 다음 틀 위 막대 맞춤이 걸려 있음
var _new_sfx: int = 0                      # (P6-CS) 새 섬 소리: 0 = 아직 · 1 = 낼 차례(UIManager를 받으면) · 2 = 냈음
var _stars_label: Label = null
var _coins_label: Label = null
var _card: AccentCard = null
var _card_name: Label = null
var _card_icon: TextureRect = null
var _island_icons: Dictionary = {}                    # (P8-M) world_id → 카드 머리 그림(한 번만 만든다)
var _card_tagline: Label = null
var _card_desc: Label = null               # 섬 설명(manifest description) — 머리줄 아래 제 줄
var _card_stars: Label = null
var _star_bar: StarBar = null
var _card_progress: LocText = null
var _status_box: VBoxContainer = null
var _replay: Button = null
var _stages: Button = null
var _enter: Button = null
var _map: WorldMap3D = null
var _compact: bool = false
var _band_shift: float = 0.0               # (D-090) 카드가 이름표 줄에 닿아 줄을 올린 만큼(화면 높이 비율 — 보통 0)
var _story_picker: Control = null          # (P5-E1) 🎬 고르기 칸(열려 있을 때만)
var _story_panel: PanelContainer = null
var _story_buttons: Dictionary = {}        # 이야기 종류 → Button


## args(SceneManager WORLD_MAP 행 = route.args): 보통 {}. T18 대체 경로(섬에 들어가다 실패 — MODULE_SYSTEM 아이 표 ③)는
## {notice_key, world_id} — 그 섬을 골라 두고 안내 문장을 토스트로 한 번(꾸중·오류 코드 없음)
func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	UiBuild.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE   # 빈 곳 클릭은 3D 섬으로(WorldMap3D._unhandled_input)
	_entries = WorldMapModel.build(services)
	_build_top_bar()
	_build_tag_band()
	_build_card()
	_selected = _default_selection()
	var want: StringName = StringName(String(args.get("world_id", "")))
	if want != &"" and _index_of(want) >= 0:
		_selected = want
	var notice: String = String(args.get("notice_key", ""))
	if not notice.is_empty() and services.events != null:
		services.events.toast_requested.emit(notice, {})
	_page = _page_of(_selected)
	_rebuild_tags()
	_refresh_card()


func bind_ui(ui: UIManager) -> void:
	_ui = ui
	if _guide != null:
		_guide.visible = ui.has_screen(GUIDE_SCREEN)
	ui.layout_mode_changed.connect(_on_layout_mode_changed)
	_on_layout_mode_changed(ui.get_layout_mode())
	if _new_sfx == 1:
		_announce_new_island()
	visibility_changed.connect(_on_visibility_changed)


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3)
		return
	_attach_map.call_deferred()
	_apply_card_style()
	resized.connect(_fit_top_bar)
	_fit_top_bar()
	var first: Button = _tags.get(_selected, null) as Button
	if first != null:
		first.grab_focus()
	elif _back != null:
		_back.grab_focus()


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and _card != null and is_inside_tree():
		_apply_card_style.call_deferred()
	if (what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_TRANSLATION_CHANGED) and _card != null and is_inside_tree():
		_fit_names.call_deferred()
		_fit_top_bar.call_deferred()
		_refit_top_bar_next_frame()


## (BUG-0089 — P7-I1) 화면 계약 선택 메서드(SceneManager 머리 주석 ③): 월드맵에 들어가는 덮개 아래에서 한 번 그려 둘 것 = 👕 보코 상태의 3D 미리보기
## (CharacterStatusScreen.make_preview_warmup — 같은 환경 · 리그 · 지금 장착). 월드맵 위에서 처음 열 때 리그 재질 셰이더를 컴파일하지 않게(그 키는
## SceneManager ShaderKeeper가 앱 수명 동안 쥔다). 👕 목적지가 없으면 null
func make_warmup() -> Node:
	if _ui == null or not _ui.has_screen(CHARACTER_SCREEN):
		return null
	return CharacterStatusScreen.make_preview_warmup(_services)


func teardown() -> void:
	if _map != null and is_instance_valid(_map) and _map.island_pressed.is_connected(_on_island_pressed):
		_map.island_pressed.disconnect(_on_island_pressed)
	_map = null


## ← · Esc(UI_UX_SPEC §2.3-3 "월드맵에서는 메인 메뉴로"): 월드맵 흐름이면 T12, 아니면(다른 화면 위에 push됨) false → UIManager가 pop
func handle_back() -> bool:
	if is_story_picker_open():
		close_story_picker()                 # (P5-E1) 고르기 칸이 열려 있으면 Esc = 닫기만
		return true
	if _services != null and _services.game.get_state() == GameState.Flow.WORLD_MAP:
		_services.game.back_to_main_menu()
		return true
	return false


# ------------------------------------------------------------------------------------------------ 시험·진단(공개 읽기)
func get_entries() -> Array[WorldMapModel.Entry]:
	return _entries.duplicate()


func get_selected() -> StringName:
	return _selected


func get_tag(world_id: StringName) -> Button:
	return _tags.get(world_id, null) as Button


## (CR-G1 — P4-G IT-MR-01) 지금 화면에 보이는 섬 카드(이름표)의 world_id — 왼쪽부터(지금 쪽만, 등록 월드만 + resting)
func get_card_world_ids() -> Array[StringName]:
	return _page_ids()


func get_tag_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for k: Variant in _tags.keys():
		out.append(StringName(k))
	return out


func get_enter_button() -> Button:
	return _enter


func get_stages_button() -> Button:
	return _stages


func get_replay_button() -> Button:
	return _replay


## 카드 상태 줄의 문장 키들(위에서부터 — 잠김 조건·쉬는 중·완료·새 섬)
func get_status_keys() -> PackedStringArray:
	var out := PackedStringArray()
	for n: Node in _status_box.find_children("*", "Label", true, false):
		var lt := n as LocText
		out.append(lt.get_key() if lt != null else (n as Label).text)
	return out


func get_page() -> int:
	return _page


## 섬 선택(이름표 누름·섬 클릭·←→와 같다). 같은 섬을 다시 고르면 아무것도 바꾸지 않는다
func select_world(world_id: StringName) -> void:
	if _index_of(world_id) < 0:
		return
	_selected = world_id
	var p: int = _page_of(world_id)
	if p != _page:
		_page = p
		_rebuild_tags()
	else:
		_paint_tags()
	_refresh_card()
	if _map != null and is_instance_valid(_map):
		_map.select(world_id)
	if _ui != null:
		_ui.replace_toast()                          # 떠 있는 알림이 새로 고른 섬의 보코를 가리지 않게


func press_enter() -> void:
	_on_enter()


# ------------------------------------------------------------------------------------------------ 만들기
func _build_top_bar() -> void:
	var bar: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	bar.name = "TopBar"
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = UiTokens.GAP_XL
	bar.offset_right = -UiTokens.GAP_XL
	bar.offset_top = UiTokens.GAP_XL   # ← 자리 = 설정·스테이지 선택과 같은 (48, 48)(UX-R02·UX-H02)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	_back = _icon_button("core.ui.back", "back", TOP_BUTTON_SIZE)
	_back.name = "Back"
	_back.pressed.connect(_on_back)
	bar.add_child(_back)
	var title: Label = UiBuild.label("core.ui.map.title", &"TitleLabel")
	title.name = "Title"
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(spacer)
	var summary: Dictionary = _services.progression.get_profile_summary() if _services.progression != null else {}
	var purse := PanelContainer.new()
	purse.name = "Purse"
	purse.theme_type_variation = &"ChipPanel"
	purse.mouse_filter = Control.MOUSE_FILTER_IGNORE
	purse.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var counters: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	counters.mouse_filter = Control.MOUSE_FILTER_IGNORE
	purse.add_child(counters)
	bar.add_child(purse)
	_stars_label = _counter(counters, "star", int(summary.get("stars_total", 0)), "Stars")
	_coins_label = _counter(counters, "coin", int(summary.get("coins", 0)), "Coins")
	_guide = _icon_button("core.ui.guide.title", "guide", TOP_BUTTON_SIZE)
	_guide.name = "Guide"
	_guide.visible = false   # 목적지가 있을 때만(bind_ui)
	_guide.pressed.connect(_on_guide)
	bar.add_child(_guide)
	_studio = _icon_button(STUDIO_KEY, "studio", TOP_BUTTON_SIZE)
	_studio.name = "Studio"
	_studio.pressed.connect(_on_studio)
	_studio.add_theme_constant_override(&"h_separation", UiTokens.GAP_S)      # 자물쇠가 글에 닿지 않게
	_studio_lock = _icon("lock")
	_studio_lock.name = "Lock"
	_studio_lock.custom_minimum_size = Vector2.ZERO
	_studio.add_child(_studio_lock)
	_studio.resized.connect(_place_studio_lock)
	_refresh_studio_lock()
	bar.add_child(_studio)
	_character = _icon_button(CHARACTER_KEY, "boko", TOP_BUTTON_SIZE)
	_character.name = "Character"
	_character.pressed.connect(_on_character)
	bar.add_child(_character)
	_settings = _icon_button("core.ui.menu.settings", "gear", TOP_BUTTON_SIZE)
	_settings.name = "Settings"
	_settings.pressed.connect(_on_settings)
	bar.add_child(_settings)


## 아이콘 + 숫자 칩(누를 수 없음 — 정보용)
func _counter(parent: Control, icon: String, value: int, node_name: String) -> Label:
	var chip: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	chip.name = node_name
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(_icon(icon))
	var l := Label.new()
	l.theme_type_variation = &"HeadingLabel"
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.text = str(value)
	chip.add_child(l)
	parent.add_child(chip)
	return l


func _build_tag_band() -> void:
	var band := HBoxContainer.new()
	_tag_band = band
	band.name = "TagBand"
	band.add_theme_constant_override("separation", UiTokens.GAP_M)
	band.anchor_left = 0.0
	band.anchor_right = 1.0
	band.anchor_top = TAG_Y
	band.anchor_bottom = TAG_Y
	band.offset_left = UiTokens.GAP_M
	band.offset_right = -UiTokens.GAP_M
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(band)
	_prev = _arrow("prev", "core.ui.map.prev")
	_prev.name = "Prev"
	_prev.pressed.connect(_on_page.bind(-1))
	band.add_child(_prev)
	_middle = Control.new()
	_middle.name = "Middle"
	_middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.add_child(_middle)
	_tag_row = HBoxContainer.new()
	_tag_row.name = "Tags"
	_tag_row.add_theme_constant_override("separation", 0)
	_tag_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_middle.add_child(_tag_row)
	_middle.resized.connect(_place_tag_row)
	resized.connect(_place_tag_row)
	_next = _arrow("next", "core.ui.map.next")
	_next.name = "Next"
	_next.pressed.connect(_on_page.bind(1))
	band.add_child(_next)


## 이름표 줄 = 화면 너비의 TAG_BAND 가운데(3D 섬 줄과 같은 칸) — 가운데 칸(_middle) 안에서 다시 맞춘다
func _place_tag_row() -> void:
	if _middle == null or _tag_row == null:
		return
	var w: float = size.x * TAG_BAND
	var left: float = global_position.x + (size.x - w) * 0.5 - _middle.global_position.x
	var x: float = clampf(left, 0.0, maxf(0.0, _middle.size.x - minf(w, _middle.size.x)))
	_tag_row.position = Vector2(x, 0.0)
	_tag_row.size = Vector2(minf(w, _middle.size.x), _tag_size().y)
	_fit_names()


## (D-090) 이름표 폭(칸 폭 − 간격, 기본 _tag_size().x ~ TAG_MAX_W) · 이름표·카드 이름 글자 맞춤. 배치·언어·글자 크기가 바뀔 때마다
func _fit_names() -> void:
	if _tag_row == null:
		return
	_fit_status()
	var tw: float = tag_width()
	for k: Variant in _tags.keys():
		var b: Button = _tags[k] as Button
		b.custom_minimum_size = Vector2(tw, _tag_size().y)
		var nl: Label = b.find_child("Name", true, false) as Label
		if nl != null:
			AutoFit.fit_wrapped_label(nl, tw - 2.0, NAME_LINES)
	if _card_name != null:
		_card_name.remove_theme_font_size_override(&"font_size")
		var full: float = AutoFit.text_width(_card_name, AutoFit.shown_text(_card_name), _card_name.get_theme_font_size(&"font_size"))
		var cw: float = minf(ceilf(full) + 2.0, CARD_NAME_MAX_W)
		_card_name.custom_minimum_size.x = cw
		AutoFit.fit_wrapped_label(_card_name, cw - 2.0, NAME_LINES)


## (D-193) 상태 줄 칸 폭 = 가장 긴 줄(그림 + 글)만큼, STATUS_MAX_W까지 — 단추 옆에 들어가면 한 줄로 서고, 모자라면 흐름 줄(Foot)이 단추를 아래로 내린다
func _fit_status() -> void:
	if _status_box == null or not is_inside_tree():
		return
	var want: float = 0.0
	for n: Node in _status_box.find_children("*", "Label", true, false):
		var l := n as Label
		want = maxf(want, AutoFit.text_width(l, AutoFit.shown_text(l), l.get_theme_font_size(&"font_size")) + ICON_SIZE.x + float(UiTokens.GAP_S) + 4.0)
	_status_box.custom_minimum_size.x = minf(want, STATUS_MAX_W)


## 이름표 폭: 지금 쪽 섬 수로 나눈 칸 폭(− 간격). 기본(_tag_size) 이상 · TAG_MAX_W 이하
func tag_width() -> float:
	var base: float = _tag_size().x
	var n: int = maxi(1, _page_ids().size())
	var row_w: float = size.x * TAG_BAND if size.x > 0.0 else 0.0
	if _middle != null and _middle.size.x > 0.0:
		row_w = minf(row_w, _middle.size.x)              # ◀▶가 보이면 가운데 칸이 더 좁다
	return clampf(row_w / float(n) - float(UiTokens.GAP_M), base, maxf(base, TAG_MAX_W))


## 한 쪽 섬 수: Regular = WorldMapModel.PAGE_SIZE(6) · Compact = PAGE_SIZE_COMPACT(4)
func page_size() -> int:
	return PAGE_SIZE_COMPACT if _compact else WorldMapModel.PAGE_SIZE


func _arrow(icon: String, tooltip_key: String) -> Button:
	var b := Button.new()
	b.theme_type_variation = &"IconButton"
	b.custom_minimum_size = Vector2(UiTokens.TARGET_MIN, UiTokens.TARGET_MIN)
	b.focus_mode = Control.FOCUS_ALL
	b.tooltip_text = tooltip_key
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if UiBuild.set_icon(b, icon, 40):
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return b


func _build_card() -> void:
	_card = AccentCard.new()
	_card.name = "Card"
	_card.theme_type_variation = &"CardPanel"
	_card.anchor_left = 0.5
	_card.anchor_right = 0.5
	_card.anchor_top = 1.0
	_card.anchor_bottom = 1.0
	_card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_card.offset_bottom = -UiTokens.GAP_L
	add_child(_card)
	_card.resized.connect(_relayout_band)
	resized.connect(_relayout_band)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	_card_col = col
	_card.add_child(col)
	# --- 머리: 섬 그림 | 이름 · 구호 / 설명 | 별 · 막대 · 스테이지
	var head: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	head.name = "Head"
	col.add_child(head)
	_card_icon = _icon("island")
	_card_icon.name = "IslandIcon"
	_card_icon.custom_minimum_size = CARD_ICON_SIZE
	_card_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(_card_icon)
	var words: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S / 2)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(words)
	var name_row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	words.add_child(name_row)
	_card_name = UiBuild.wrap_label("", &"HeadingLabel")
	_card_name.name = "Name"
	_card_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_card_name.max_lines_visible = NAME_LINES
	name_row.add_child(_card_name)
	_card_tagline = UiBuild.wrap_label("", &"ChipLabel")
	_card_tagline.name = "Tagline"
	_card_tagline.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card_tagline.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# (P4-I2 결함 D5) 줄바꿈 칸의 최소 폭 — 머리줄(이름·별·진행)이 길면(xx·큰 글자) 옆 칸이 16 px로 줄어 글자마다 줄이 바뀌고 카드가 화면 위로
	# 넘쳤다. 이 폭을 지키면 카드가 옆으로 넓어진다(가운데 기준 — Compact 1280 안). 아래 줄로 옮기면 카드가 높아져 Compact에서 이름표를 덮는다(메모)
	_card_tagline.custom_minimum_size.x = TAGLINE_MIN_W
	name_row.add_child(_card_tagline)
	_card_desc = UiBuild.wrap_label("", &"BodyLabel")
	_card_desc.name = "Description"
	words.add_child(_card_desc)
	var score: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S / 2)
	score.name = "Score"
	score.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(score)
	var star_line: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	star_line.alignment = BoxContainer.ALIGNMENT_CENTER
	score.add_child(star_line)
	star_line.add_child(_icon("star"))
	_card_stars = Label.new()
	_card_stars.name = "CardStars"
	_card_stars.theme_type_variation = &"HeadingLabel"
	_card_stars.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_card_stars.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	star_line.add_child(_card_stars)
	_star_bar = StarBar.new()
	_star_bar.name = "StarBar"
	score.add_child(_star_bar)
	_card_progress = UiBuild.loc_text("core.ui.status.map_progress", {"done": 0, "total": 0}, &"CaptionLabel")
	_card_progress.name = "Progress"
	_card_progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score.add_child(_card_progress)
	# --- 발: 상태 줄(왼쪽) + 단추(오른쪽) — 칸이 모자라면 단추가 다음 줄로
	var foot := HFlowContainer.new()
	foot.name = "Foot"
	foot.alignment = FlowContainer.ALIGNMENT_END
	foot.add_theme_constant_override(&"h_separation", UiTokens.GAP_L)
	foot.add_theme_constant_override(&"v_separation", UiTokens.GAP_S)
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(foot)
	_card.watch_footer(foot)
	_status_box = UiBuild.vbox(UiTokens.GAP_S)
	_status_box.name = "Status"
	_status_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_status_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(_status_box)
	var buttons: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	buttons.name = "Buttons"
	buttons.alignment = BoxContainer.ALIGNMENT_END
	foot.add_child(buttons)
	_replay = _icon_button("core.ui.map.replay_story", "story", REPLAY_SIZE)
	_replay.name = "Replay"
	_replay.pressed.connect(_on_replay)
	buttons.add_child(_replay)
	_stages = _icon_button("core.ui.map.stages", "list", STAGES_SIZE)
	_stages.name = "Stages"
	_stages.pressed.connect(_on_stages)
	buttons.add_child(_stages)
	_enter = _icon_button("core.ui.map.enter", "play", ENTER_SIZE, &"PrimaryButton")
	_enter.name = "Enter"
	_enter.pressed.connect(_on_enter)
	buttons.add_child(_enter)


func _rebuild_tags() -> void:
	for c: Node in _tag_row.get_children():
		_tag_row.remove_child(c)
		c.queue_free()
	_tags.clear()
	var ids: Array[StringName] = _page_ids()
	for id: StringName in ids:
		var e: WorldMapModel.Entry = _entries[_index_of(id)]
		var column := CenterContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tag: Button = _make_tag(e)
		column.add_child(tag)
		_tag_row.add_child(column)
		_tags[id] = tag
	var many: bool = _entries.size() > page_size()
	_prev.visible = many
	_next.visible = many
	_prev.disabled = _page <= 0
	_next.disabled = (_page + 1) * page_size() >= _entries.size()
	_paint_tags()
	_middle.custom_minimum_size.y = _tag_size().y
	_place_tag_row.call_deferred()
	if _map != null and is_instance_valid(_map):
		_map.show_islands(ids)


## 섬 이름표(버튼): 이름 · ⭐ n/m · 상태 표식(🔒 잠김 · ✓ 완료 · ☁ 쉬는 중) — 아이콘 + 글(색만으로 구분하지 않음)
func _make_tag(e: WorldMapModel.Entry) -> Button:
	var b := Button.new()
	b.name = "Tag_" + String(e.world_id)
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = _tag_size()
	b.pressed.connect(_on_tag_pressed.bind(e.world_id))
	b.button_down.connect(_on_tag_down.bind(e.world_id))
	b.focus_entered.connect(_on_tag_focused.bind(e.world_id))
	b.gui_input.connect(_on_tag_gui_input.bind(e.world_id))
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	UiBuild.full_rect(col)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(col)
	var name_label: Label = UiBuild.wrap_label(e.name_key if not e.name_key.is_empty() else RESTING_TAG_KEY, &"ChipLabel")
	name_label.name = "Name"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.max_lines_visible = NAME_LINES
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(name_label)
	var line: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mark: String = ""
	match e.state:
		&"locked":
			mark = "lock"
		&"completed":
			mark = "check"
		&"resting":
			mark = "cloud"
	if not mark.is_empty():
		var mi: TextureRect = _icon(mark)
		mi.name = "Mark"
		line.add_child(mi)
	line.add_child(_icon("star"))
	var stars := Label.new()
	stars.name = "Stars"
	stars.theme_type_variation = &"BodyLabel"
	stars.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	stars.text = "%d/%d" % [e.stars_earned, e.stars_total]
	stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(stars)
	col.add_child(line)
	return b


## 고른 섬 = SelectedButton + Tab 정지점(FOCUS_ALL), 나머지 = FOCUS_CLICK(마우스 누름으로만 초점 — RB-07)
func _paint_tags() -> void:
	for k: Variant in _tags.keys():
		var b: Button = _tags[k] as Button
		var on: bool = StringName(k) == _selected
		b.theme_type_variation = &"SelectedButton" if on else &"SecondaryButton"
		b.focus_mode = Control.FOCUS_ALL if on else Control.FOCUS_CLICK


func _refresh_card() -> void:
	close_story_picker()
	for c: Node in _status_box.get_children():
		_status_box.remove_child(c)
		c.queue_free()
	var i: int = _index_of(_selected)
	_card_icon.texture = _island_icon(_selected)
	if i < 0:
		_card_name.text = "core.ui.map.title"
		_card_tagline.text = ""
		_card_desc.visible = false
		_card_stars.text = "0/0"
		_star_bar.set_ratio(0.0)
		_status_box.visible = true
		_card_progress.visible = false
		_status_box.add_child(UiBuild.wrap_label("core.ui.notice.no_world", &"BodyLabel"))
		_replay.visible = false
		_stages.visible = false
		_enter.disabled = true
		return
	var e: WorldMapModel.Entry = _entries[i]
	_card_name.text = e.name_key if not e.name_key.is_empty() else RESTING_TAG_KEY   # 쉬는 중 제목·본문은 아래 상태 줄에(되풀이하지 않음)
	_fit_names()
	_card_tagline.text = e.tagline_key
	_card_desc.text = e.description_key
	_card_desc.visible = not e.description_key.is_empty()
	_card_stars.text = "%d/%d" % [e.stars_earned, e.stars_total]
	_star_bar.set_ratio(float(e.stars_earned) / float(maxi(1, e.stars_total)))
	_card.set_accent(e.accent)
	_card_progress.visible = e.state != &"resting"
	_card_progress.set_key("core.ui.status.map_progress", {"done": e.stages_done, "total": e.stages_total})
	if e.is_new:
		_status_box.add_child(_status_line("star", "core.ui.banner.new_island", {}))
		if _new_sfx == 0:
			_new_sfx = 1
			_announce_new_island()
	match e.state:
		&"locked":
			var shown: int = 0
			for cond: UnlockCondition in e.unmet:
				if shown >= WorldMapModel.MAX_UNLOCK_LINES:
					break
				var ul: Dictionary = WorldMapModel.unlock_line(cond, _services.worlds)
				_status_box.add_child(_status_line("lock", String(ul["key"]), ul["args"] as Dictionary, ul["key_args"] as PackedStringArray))
				shown += 1
			if shown == 0:
				_status_box.add_child(_status_line("lock", "core.ui.map.state.locked", {}))
		&"completed":
			_status_box.add_child(_status_line("check", "core.ui.map.state.completed", {}))
		&"resting":
			_status_box.add_child(_status_line("cloud", "core.module.resting.title", {}))
			_status_box.add_child(_status_line("", "core.module.resting.body", {"stars": e.stars_earned}))
	_status_box.visible = _status_box.get_child_count() > 0
	_fit_status()
	_replay.visible = not story_options_for(e).is_empty()
	_stages.visible = e.enterable()
	_enter.disabled = not e.enterable()


## (P8-M — WF-03 `map.icon`) 카드 머리의 그림 = 그 섬의 그림. 없거나 못 읽으면(쉬는 섬 포함) 예전 섬 그림
func _island_icon(world_id: StringName) -> Texture2D:
	if not _island_icons.has(world_id):
		var own: Texture2D = UiBuild.world_icon(_services, world_id, CARD_ICON_SIZE.x)
		_island_icons[world_id] = own if own != null else _tex("island")
	return _island_icons[world_id]


func _status_line(icon: String, key: String, args: Dictionary, key_args: PackedStringArray = PackedStringArray()) -> HBoxContainer:
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not icon.is_empty():
		row.add_child(_icon(icon))
	var t := LocText.new()
	t.theme_type_variation = &"BodyLabel"
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	t.set_key(key, args, key_args)
	row.add_child(t)
	return row


# ------------------------------------------------------------------------------------------------ 선택·쪽
## 기본 선택: 새 섬 → 들어갈 수 있고 아직 완료하지 않은 첫 섬 → 들어갈 수 있는 첫 섬 → 첫 섬
func _default_selection() -> StringName:
	for e: WorldMapModel.Entry in _entries:
		if e.is_new:
			return e.world_id
	for e: WorldMapModel.Entry in _entries:
		if e.state == &"open":
			return e.world_id
	for e: WorldMapModel.Entry in _entries:
		if e.enterable():
			return e.world_id
	return _entries[0].world_id if not _entries.is_empty() else &""


func _index_of(world_id: StringName) -> int:
	for i: int in range(_entries.size()):
		if _entries[i].world_id == world_id:
			return i
	return -1


func _page_of(world_id: StringName) -> int:
	var i: int = _index_of(world_id)
	return 0 if i < 0 else i / page_size()


func _page_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	var start: int = _page * page_size()
	for i: int in range(start, mini(start + page_size(), _entries.size())):
		out.append(_entries[i].world_id)
	return out


func _tag_size() -> Vector2:
	return TAG_SIZE_COMPACT if _compact else TAG_SIZE_REGULAR


# ------------------------------------------------------------------------------------------------ 3D
## WorldMap3D(ContentRoot — SceneManager가 이 화면 다음에 붙인다)를 찾아 잇는다. 없으면 3D 없이 쓴다
func _attach_map() -> void:
	if not is_inside_tree():
		return
	var n: Node = get_tree().get_first_node_in_group(WorldMap3D.GROUP)
	if n == null:
		await get_tree().process_frame
		if not is_inside_tree():
			return
		n = get_tree().get_first_node_in_group(WorldMap3D.GROUP)
	_map = n as WorldMap3D
	if _map == null:
		return
	if not _map.island_pressed.is_connected(_on_island_pressed):
		_map.island_pressed.connect(_on_island_pressed)
	_map.set_screen_y(island_row_y() - _band_shift)
	_map.show_islands(_page_ids())
	_map.select(_selected)


func get_map() -> WorldMap3D:
	return _map


# ------------------------------------------------------------------------------------------------ 입력
## 이름표 누름: 골라져 있던 섬 = 들어가기, 아니면 고르기(WF-03 "클릭 = 선택"). **마우스 누름은 포커스를 먼저 옮기고**(focus_entered → 고르기)
## 그다음 button_down·pressed가 온다 — 그 누름이 막 고른 섬이면 이번 누름은 "고르기"로만(P4-I2 N-I2-08: 전에는 안 골라진 이름표를 한 번
## 눌러도 곧바로 그 섬에 들어가 카드·「스테이지 목록」을 볼 틈이 없었다). 키보드(←→로 포커스 → 다른 틀의 Enter)·pressed만 오는 길은 그대로
func _on_tag_pressed(world_id: StringName) -> void:
	var was_selected: bool = _down_was_selected
	_down_was_selected = true
	if world_id == _selected:
		if not was_selected:
			return
		var i: int = _index_of(world_id)
		if i >= 0 and _entries[i].enterable():
			_on_enter()
		return
	select_world(world_id)


func _on_tag_down(world_id: StringName) -> void:
	_down_was_selected = world_id == _selected and _focus_pick != world_id


func _on_tag_focused(world_id: StringName) -> void:
	if world_id != _selected:
		select_world(world_id)
		_focus_pick = world_id
		_clear_focus_pick.call_deferred()


func _clear_focus_pick() -> void:
	_focus_pick = &""


## 이름표에서 ←→(ui_left·ui_right) = 앞·다음 섬 고르기 + 초점 따라감(쪽이 넘으면 다음 쪽 — select_world). 끝이면 그대로. 그 밖 키는 기본(↑↓ = 카드·위 막대)
func _on_tag_gui_input(event: InputEvent, world_id: StringName) -> void:
	var step: int = 0
	if event.is_action_pressed(&"ui_left", true):
		step = -1
	elif event.is_action_pressed(&"ui_right", true):
		step = 1
	if step == 0:
		return
	var tag: Button = _tags.get(world_id, null) as Button
	if tag != null:
		tag.accept_event()
	var i: int = _index_of(world_id) + step
	if i < 0 or i >= _entries.size():
		return
	var to: StringName = _entries[i].world_id
	select_world(to)
	var next_tag: Button = _tags.get(to, null) as Button
	if next_tag != null:
		next_tag.grab_focus()


func _on_island_pressed(world_id: StringName) -> void:
	select_world(world_id)
	var tag: Button = _tags.get(world_id, null) as Button
	if tag != null:
		tag.grab_focus()


func _on_page(delta: int) -> void:
	var last: int = maxi(0, (_entries.size() - 1) / page_size())
	var p: int = clampi(_page + delta, 0, last)
	if p == _page:
		return
	_page = p
	var ids: Array[StringName] = _page_ids()
	if not ids.is_empty():
		_selected = ids[0]
	_rebuild_tags()
	_refresh_card()
	if _map != null and is_instance_valid(_map):
		_map.select(_selected)


func _on_enter() -> void:
	var i: int = _index_of(_selected)
	if i < 0 or not _entries[i].enterable():
		return
	var r: Result = _services.game.enter_world(_selected)
	if not r.ok and r.has_error_code(&"world_unavailable"):
		_services.events.toast_requested.emit("core.module.resting.title", {})


func _on_stages() -> void:
	if _ui != null and _index_of(_selected) >= 0:
		_ui.push(&"stage_select", {"world_id": _selected})


## 🎬 이야기 보기: 볼 수 있는 이야기가 둘이면 고르기 칸(처음 이야기 · 마지막 이야기), 하나면 바로 그것(UI_UX_SPEC §2.4 다시 보기 행)
func _on_replay() -> void:
	var i: int = _index_of(_selected)
	if i < 0:
		return
	var opts: Array[StringName] = story_options_for(_entries[i])
	if opts.size() >= 2:
		open_story_picker(opts)
	elif opts.size() == 1:
		_play_story(opts[0])


## (P5-E1) 이 섬 카드에서 고를 수 있는 이야기(WorldMapModel.Entry.story_options 중 GameManager에 그 다시 보기 흐름이 있는 것만 — 목적지 없음 = 숨김)
func story_options_for(e: WorldMapModel.Entry) -> Array[StringName]:
	var out: Array[StringName] = []
	if e == null or _services == null or _services.game == null:
		return out
	for kind: StringName in e.story_options():
		if _services.game.has_method(StringName((STORY_CHOICES[kind] as Array)[2])):
			out.append(kind)
	return out


func is_story_picker_open() -> bool:
	return _story_picker != null and is_instance_valid(_story_picker)


## 고르기 칸의 단추(kind = &"intro" | &"complete" — 열려 있지 않으면 null)
func get_story_choice(kind: StringName) -> Button:
	return _story_buttons.get(kind, null) as Button if is_story_picker_open() else null


func get_story_panel() -> PanelContainer:
	return _story_panel if is_story_picker_open() else null


## 작은 고르기 칸(🎬 단추 바로 위 — 모달 아님, 이 화면 안): 단추 둘(↑↓·Enter — 초점이 칸 밖으로 나가지 않는다), Esc·칸 밖 누름 = 닫기
func open_story_picker(kinds: Array[StringName]) -> void:
	close_story_picker()
	var shield := Control.new()
	shield.name = "StoryPicker"
	UiBuild.full_rect(shield)
	shield.mouse_filter = Control.MOUSE_FILTER_STOP
	shield.gui_input.connect(_on_story_shield_input)
	add_child(shield)
	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.theme_type_variation = &"CardPanel"
	shield.add_child(panel)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	col.name = "Choices"
	panel.add_child(col)
	var made: Array[Button] = []
	for kind: StringName in kinds:
		var spec: Array = STORY_CHOICES[kind]
		var b: Button = _icon_button(String(spec[1]), "story", STORY_CHOICE_SIZE)
		b.name = String(spec[0])
		b.pressed.connect(_on_story_choice.bind(kind))
		col.add_child(b)
		_story_buttons[kind] = b
		made.append(b)
	for j: int in range(made.size()):   # 칸 안에서만 돈다(↑↓ · Tab)
		var prev_b: Button = made[(j - 1 + made.size()) % made.size()]
		var next_b: Button = made[(j + 1) % made.size()]
		made[j].focus_neighbor_top = made[j].get_path_to(prev_b)
		made[j].focus_neighbor_bottom = made[j].get_path_to(next_b)
		made[j].focus_neighbor_left = made[j].get_path_to(made[j])
		made[j].focus_neighbor_right = made[j].get_path_to(made[j])
		made[j].focus_previous = made[j].get_path_to(prev_b)
		made[j].focus_next = made[j].get_path_to(next_b)
	_story_picker = shield
	_story_panel = panel
	_place_story_panel.call_deferred()
	if not made.is_empty():
		made[0].grab_focus()


func close_story_picker() -> void:
	if not is_story_picker_open():
		_story_picker = null
		return
	var vp: Viewport = _story_picker.get_viewport() if _story_picker.is_inside_tree() else null
	var owner_c: Control = vp.gui_get_focus_owner() if vp != null else null
	var had_focus: bool = owner_c != null and _story_picker.is_ancestor_of(owner_c)
	remove_child(_story_picker)
	_story_picker.queue_free()
	_story_picker = null
	_story_panel = null
	_story_buttons.clear()
	if had_focus and _replay != null and _replay.is_visible_in_tree():
		_replay.grab_focus()


## 칸 자리 = 🎬 단추 바로 위(왼쪽 끝을 맞춤 — 화면 밖으로 나가면 안으로)
func _place_story_panel() -> void:
	if not is_story_picker_open() or _story_panel == null or _replay == null:
		return
	var sz: Vector2 = _story_panel.get_combined_minimum_size()
	_story_panel.size = sz
	var r: Rect2 = _replay.get_global_rect()
	var origin: Vector2 = _story_picker.get_global_rect().position
	var at := Vector2(r.position.x, r.position.y - sz.y - float(UiTokens.GAP_S)) - origin
	var area: Vector2 = _story_picker.size
	at.x = clampf(at.x, 0.0, maxf(0.0, area.x - sz.x))
	at.y = clampf(at.y, 0.0, maxf(0.0, area.y - sz.y))
	_story_panel.position = at


func _on_story_shield_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and is_story_picker_open() and not _story_panel.get_global_rect().has_point(mb.global_position):
		_story_picker.accept_event()
		close_story_picker.call_deferred()


func _on_story_choice(kind: StringName) -> void:
	close_story_picker()
	_play_story(kind)


func _play_story(kind: StringName) -> void:
	var method: StringName = StringName((STORY_CHOICES[kind] as Array)[2])
	if _services.game.has_method(method):
		_services.game.call(method, _selected)


## (P6-I0) 언어·테마가 바뀐 틀에서는 단추 글 폭이 아직 옛 값일 수 있다(실측: ko → en 전환 틀의 맞춤이 ko 폭으로 재어 en에서 ⚙가 화면 밖 —
## UX-H13) → 다음 틀에 한 번 더 맞춘다(여러 번 불려도 한 번)
func _refit_top_bar_next_frame() -> void:
	if _refit_pending or not is_inside_tree():
		return
	_refit_pending = true
	await get_tree().process_frame
	_refit_pending = false
	if is_inside_tree():
		_fit_top_bar()


## (P6-CS) 위 막대 맞춤: 처음엔 다 글 + 아이콘. 막대 최소 폭이 화면 폭(양옆 여백 뺀)을 넘으면 (0.4.0 — 스튜디오 단추로 단추가 다섯) 칸 사이를 24 → 16으로 좁히고,
## 그래도 넘치면 📖 → 스튜디오 → ⚙ → 👕 → ← 순서로 아이콘만(폭도 아이콘만큼, 툴팁 = 글), 그래도 넘치면 제목 숨김. ⚙가 👕보다 먼저 = 톱니는 글 없이도
## 알아보고, 영어 1280×720에서 코인 숫자가 길어도 👕 글이 남는다
func _fit_top_bar() -> void:
	var bar: Control = get_node_or_null(^"TopBar") as Control
	if bar == null or not is_inside_tree() or _character == null or _settings == null or _back == null or _guide == null or _studio == null:
		return
	var keys: Dictionary = {_guide: "core.ui.guide.title", _studio: STUDIO_KEY, _character: CHARACTER_KEY, _settings: "core.ui.menu.settings",
			_back: "core.ui.back"}
	for b: Variant in keys.keys():
		(b as Button).text = String(keys[b])
		(b as Button).tooltip_text = ""
		(b as Button).custom_minimum_size = TOP_BUTTON_SIZE
	var title: Control = bar.get_node_or_null(^"Title") as Control
	if title != null:
		title.visible = true
	bar.add_theme_constant_override(&"separation", UiTokens.GAP_L)
	_place_studio_lock.call_deferred()
	var avail: float = size.x - 2.0 * float(UiTokens.GAP_XL)
	if avail <= 0.0:
		return
	var too_wide := func() -> bool: return bar.get_combined_minimum_size().x > avail + 0.5
	if too_wide.call():
		bar.add_theme_constant_override(&"separation", UiTokens.GAP_M)
	for b2: Button in [_guide, _studio, _settings, _character, _back]:
		if b2.visible and too_wide.call():
			b2.tooltip_text = b2.text
			b2.text = ""
			b2.custom_minimum_size.x = float(UiTokens.TARGET_MIN)
	if title != null and too_wide.call():
		title.visible = false
	bar.set_anchor(SIDE_RIGHT, 1.0, true)                    # 앵커로 크기를 다시 잰다 — 줄이는 동안 넓어졌던 막대가 그 폭에 머물지 않게(실측: 오른쪽 끝이 15 px 밖)


## (0.4.0 — STUDIO.md 3절 · U-ST-1) 스튜디오: 열렸으면 내 스튜디오로(T19), 아니면 무엇을 끝내면 열리는지 말한다. 그 미션 = 첫 섬의 첫 미션(StudioService.is_unlocked가
## 보는 것) — 이름은 데이터에서 읽는다
func _on_studio() -> void:
	if _services.studio.is_unlocked():
		_services.game.open_studio()
		return
	UiMotion.shake(_studio, bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion")))
	if _ui == null or _ui.get_toast_keys().has(STUDIO_LOCKED_KEY):
		return
	for w: RegisteredWorld in _services.worlds.list_worlds():
		for m: MissionDefinition in _services.worlds.list_missions(w.module_id):
			_ui.show_toast(STUDIO_LOCKED_KEY, {"mission": tr(m.title_key)})
			return


func get_studio_button() -> Button:
	return _studio


func is_studio_locked() -> bool:
	return _studio_lock.visible


func _refresh_studio_lock() -> void:
	_studio_lock.visible = _services.studio == null or not _services.studio.is_unlocked()


## 자물쇠 자리 = 단추 그림의 오른쪽 아래 모서리(글이 있든 아이콘만이든)
func _place_studio_lock() -> void:
	if not is_inside_tree():
		return
	var icon_left: float = _studio.get_theme_stylebox(&"normal").get_margin(SIDE_LEFT)      # 단추 그림은 왼쪽 여백에서 시작한다
	_studio_lock.size = Vector2(STUDIO_LOCK_PX, STUDIO_LOCK_PX)
	_studio_lock.position = Vector2(icon_left + ICON_SIZE.x - STUDIO_LOCK_PX * 0.8, _studio.size.y * 0.5 + ICON_SIZE.y * 0.5 - STUDIO_LOCK_PX * 0.8)


## (P6-CS) 👕 보코 — 보코 상태 화면 꾸미기 탭(push — 돌아오면 이 화면 그대로)
func _on_character() -> void:
	if _ui != null:
		_ui.push(CHARACTER_SCREEN, {"tab": CHARACTER_TAB})


func get_character_button() -> Button:
	return _character


## (P6-I0 CR-LG-6) 📖 배움 노트 — 블록 사전 탭(push — 돌아오면 이 화면 그대로). 월드맵에서 연 노트 = 스테이지 없음(이야기 다시 보기 켜짐)
func _on_guide() -> void:
	if _ui != null and _ui.has_screen(GUIDE_SCREEN):
		_ui.push(GUIDE_SCREEN, {"tab": GUIDE_TAB, "stage_id": &""})


func get_guide_button() -> Button:
	return _guide


## (P6-CS — CR-SN-1) 새 섬 줄의 짝 소리(화면마다 한 번 — UIManager가 아직 없으면 bind_ui에서)
func _announce_new_island() -> void:
	if _ui == null or _new_sfx != 1:
		return
	_new_sfx = 2
	_ui.request_sfx(UNLOCK_WORLD_SFX)


## (P6-CS) 덮였다 다시 보이면 별·코인을 다시 읽는다(보코 상태에서 산 만큼 — 숫자 칩만)
func _on_visibility_changed() -> void:
	if not visible or _services == null or _services.progression == null:
		return
	_refresh_studio_lock()
	var summary: Dictionary = _services.progression.get_profile_summary()
	if _stars_label != null:
		_stars_label.text = str(int(summary.get("stars_total", 0)))
	if _coins_label != null:
		_coins_label.text = str(int(summary.get("coins", 0)))
	_fit_top_bar()                                # 숫자가 길어졌으면 막대를 다시 맞춘다


func _on_settings() -> void:
	_services.game.set_overlay(GameState.Overlay.SETTINGS, true)


func _on_back() -> void:
	if not handle_back() and _ui != null:
		_ui.pop()


func _on_layout_mode_changed(mode: UIManager.LayoutMode) -> void:
	var was_page_size: int = page_size()
	_compact = mode == UIManager.LayoutMode.COMPACT
	if page_size() != was_page_size and _tag_row != null:
		_page = _page_of(_selected)
		_rebuild_tags()
	_card.custom_minimum_size = Vector2(CARD_WIDTH_COMPACT if _compact else CARD_WIDTH_REGULAR, 0.0)
	_card_col.add_theme_constant_override(&"separation", CARD_GAP_COMPACT if _compact else UiTokens.GAP_M)
	_relayout_band()
	for k: Variant in _tags.keys():
		(_tags[k] as Button).custom_minimum_size = _tag_size()
	_middle.custom_minimum_size.y = _tag_size().y
	_place_tag_row.call_deferred()
	_apply_card_style()
	if _map != null and is_instance_valid(_map):
		_map.set_screen_y(island_row_y() - _band_shift)


## (D-090) 이름표 줄 자리 = tag_row_y(), 단 카드 위 끝 − 간격보다 아래로 내려가면 그만큼 올린다(위 막대 아래까지) — 3D 섬 줄도 같이(set_screen_y).
## 카드 크기·화면 크기가 바뀔 때마다(_card.resized · resized). 보통 카드는 닿지 않아 0
func _relayout_band() -> void:
	if _tag_band == null or _card == null:
		return
	var base: float = tag_row_y()
	var shift: float = 0.0
	var h: float = size.y
	if h > 0.0 and _card.size.y > 0.0:
		var tag_h: float = _tag_size().y
		var bottom_limit: float = _card.position.y - float(UiTokens.GAP_M)
		if base * h + tag_h > bottom_limit:
			var bar: Control = get_node_or_null(^"TopBar") as Control
			var min_top: float = bar.position.y + bar.size.y + float(UiTokens.GAP_M) if bar != null else 0.0
			shift = maxf(0.0, base - maxf(min_top, bottom_limit - tag_h) / h)
	_band_shift = shift
	_tag_band.anchor_top = base - shift
	_tag_band.anchor_bottom = base - shift
	if _map != null and is_instance_valid(_map):
		_map.set_screen_y(island_row_y() - shift)


## 지금 이름표 줄 위쪽 자리(화면 높이 비율 — 카드에 밀려 올라갔으면 그만큼 위)
func current_tag_row_y() -> float:
	return tag_row_y() - _band_shift


## (D-193 검토) 토스트 자리 = 카드 위 하늘(위 막대 바로 아래) — 카드의 「새 섬이 열렸어!」 · 「이야기 보기」를 덮지 않는다. 보코가 선 섬의 반대쪽부터
func get_toast_spots(toast: Vector2) -> PackedVector2Array:
	var bar: Control = get_node_or_null(^"TopBar") as Control
	var y: float = bar.position.y + bar.size.y + float(UiTokens.GAP_S) if bar != null else CalmPlace.BELOW_BAR
	var left := Vector2(CalmPlace.EDGE, y)
	var right := Vector2(size.x - CalmPlace.EDGE - toast.x, y)
	var page: Array[StringName] = _page_ids()
	var boko_on_left: bool = page.find(_selected) * 2 < page.size()           # 이름표 자리(배치)는 아직 안 정해졌을 수 있다 — 차례로 본다
	return PackedVector2Array([right, left]) if boko_on_left else PackedVector2Array([left, right])


## 화면 계약 선택 메서드 — 이야기 고르기 칸이 떠 있나(UIManager — 토스트 · 쉬어 가기 카드를 미룬다)
func has_blocking_overlay() -> bool:
	return is_story_picker_open()


## 이름표 줄 위쪽 자리(화면 높이 비율) — Compact는 카드 위로 올린다(CR-I2-6)
func tag_row_y() -> float:
	return TAG_Y_COMPACT if _compact else TAG_Y


## 3D 섬 줄 자리(화면 높이 비율 — WorldMap3D.set_screen_y). Regular = WorldMap3D.SCREEN_Y
func island_row_y() -> float:
	return ISLAND_Y_COMPACT if _compact else WorldMap3D.SCREEN_Y


## 카드 위·아래 안쪽 여백: Regular = 테마(CardPanel) 그대로, Compact = 테마 상자 사본의 위·아래만 CARD_PAD_COMPACT(트리 안에서만 — 테마 상속)
func _apply_card_style() -> void:
	if _card == null or not is_inside_tree():
		return
	_card.remove_theme_stylebox_override(&"panel")
	if not _compact:
		return
	var base: StyleBoxFlat = _card.get_theme_stylebox(&"panel") as StyleBoxFlat
	if base == null:
		return
	var sb: StyleBoxFlat = base.duplicate() as StyleBoxFlat
	var lip: float = maxf(0.0, base.content_margin_bottom - base.content_margin_top)   # 아래 입술 두께는 그대로
	sb.content_margin_top = CARD_PAD_COMPACT
	sb.content_margin_bottom = CARD_PAD_COMPACT + lip
	_card.add_theme_stylebox_override(&"panel", sb)


# ------------------------------------------------------------------------------------------------ 작은 도우미
func _icon_button(key: String, icon: String, min_size: Vector2, variation: StringName = &"SecondaryButton") -> Button:
	var b: Button = UiBuild.button(key, variation, min_size)
	UiBuild.set_icon(b, icon, 48 if min_size.y >= 88.0 else 40)
	return b


func _icon(icon: String) -> TextureRect:
	var r := TextureRect.new()
	r.texture = _tex(icon)
	r.custom_minimum_size = ICON_SIZE
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func _tex(icon: String) -> Texture2D:
	var path: String = ICON_DIR + icon + ".svg"
	return load(path) as Texture2D if ResourceLoader.exists(path) else null
