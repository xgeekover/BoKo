class_name CharacterStatusScreen
extends Control
## 보코 상태 `character_status`(UI_UX_SPEC §2.1 · WF-12 — 나의 기록 · 꾸미기(옷장·상점) · 업적 · 모음) — P6-CS(단계 1b). push 화면(월드맵 👕 · 탐험 HUD 👕).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3). args = {tab}(record|wardrobe|achievements|collection, 없으면 wardrobe)
##   + 선택 audio: AudioManager(있으면 그것으로 소리, 없으면 UIManager.request_sfx — CR-SN-1).
## 데이터 = ProgressionService(get_profile_summary · list_cosmetics · get_loadout · all_achievements · hub_collectibles) + 진행 읽기(ProgressView) +
##   WorldRegistry(섬·스테이지 이름·보석 엔티티) + 레벨 진행·레벨 보상 질의(ProgressionService.level_progress · reward_level_of) · 업적 얻은 날
##   (ProgressView.get_achievement_unlocked_at) — P6-I0 CR-CS-4·5: 화면이 Core 레벨 표·저장 데이터를 직접 읽지 않는다(옛 N-CS-05·11).
##   쓰기는 ProgressionService 공개 API만(buy_cosmetic · equip_cosmetic · unequip_slot — PS-6·PS-7). 흐름 요청 없음(R-19) — 보석 칸은 스테이지 선택 push.
## 구성(WF-12): 위 막대(← 뒤로 · 보코 · 🪙 코인 · Lv n + XP 막대) · 왼쪽 3D 미리보기(SubViewport own_world_3d — 퍼즐과 같은 방식, ADR-0020 · **얼굴이
##   아이 쪽**(살짝 옆 — FRONT_YAW)에서 좌우로 조금 살랑 · 드래그로 돌림(놓고 조금 있으면 앞으로 돌아온다) · 입으면 앞을 본다(등에 다는 것은 등을 먼저 한 번) · 움직임 줄이기 = 앞을 본 채 멈춤) · 오른쪽 탭 4(높이 72) + 탭 내용(세로로 넘김).
##   꾸미기: 칸 고르기 4(64) + "벗기" 타일 + 아이템 타일(160×176): 쓰는 중 ✓ / 가짐 / 🪙 가격(살 수 있음) / 🪙 가격 흐림 + "n개 더 모으면 돼" / 🔒 남은 조건 /
##   보상 전용(레벨·배지·모험 — 어디서 받는지). 가진 것 누름 = 바로 입기(미리보기 반짝 + core.sfx.equip). 살 수 있는 것 누름 = 화면 안 확인 상자
##   "코인 n개로 살까?"[그만두기(기본 초점 — 안전한 쪽)][사기] → 코인 숫자 줄어듦(core.sfx.coin) + 바로 입기. 못 사는 것 누름 = 흔들림(움직임 줄이기 = 깜빡)만 —
##   상점으로 끄는 팝업 없음(REQ-SAFE-904: 돈·할인·"지금만!" 문구·타이머 없음).
##   업적: 배지 타일(160×200) 얻음(색 + 날짜) / 아직(회색 + 조건 한 줄) / 숨김("???" + "어떤 업적일까?"). 누름 = 아래 설명 말풍선.
##   모음: 섬마다 보석(스테이지 칸 × 모은 수 — 누르면 그 섬 스테이지 선택 push) + 바람방울 칸(찾음 = 채운 원, 아직 = 테두리 — 모양으로도 갈린다).
##   나의 기록: 별명 · 레벨 + 칭호 · XP 막대(다음 레벨까지) · 코인 · 별 · 해낸 스테이지 · 보석 · 바람방울.
## 읽기 전용·저장 불가(PS-6) = 아무것도 바뀌지 않고 안내 토스트 core.ui.toast.cannot_save_now. 저장 쓰기 실패 = SaveManager가 save_failed 토스트(여기서 겹쳐 띄우지 않음).
## 키보드: Tab·화살표로 탭 → 칸 → 타일, Enter = 누름. 확인 상자·말풍선이 열려 있으면 Esc = 닫기만, **Backspace는 닫지 않는다(Q-PB-13)**, 확인 상자 동안 아래는 초점 없음.
## 색: 직접 그리는 것(XP 막대 · 바람방울 칸 · 아직 배지 회색)은 테마 색 묶음 BokoPalette(UiTokens.PALETTE_TYPE — 고대비를 따라감, CR-AX-4). 3D 미리보기는
##   고대비 밖(Q-PB-11). 닫히면(teardown) 미리보기 SubViewport·리그를 트리에서 떼어 해제한다.
## (Core 다음 PATCH BUG-0089) 3D 미리보기(SubViewport · 빛 · 환경 · 리그)는 **연 틀에 만들지 않고 다음 틀에** 만든다(PREVIEW_DELAY_FRAMES — 자리 카드는
##   연 틀부터 같은 크기라 배치가 바뀌지 않는다). 연 틀 = 2D 화면만. 다음 틀 전에 입기가 일어나면(반짝 = 소리 core.sfx.equip의 화면 짝) 그때 바로 만든다.
##   ADR-0024 "닫으면 해제"는 그대로 — 다시 열면 다시 만든다.
## (BUG-0089 남은 몫 — P7-I1 · Queen D-143 리그 미리 데우기) 월드맵 위에서 열 때마다 미리보기 첫 그리기 틀이 160 ~ 214 ms였던 까닭 = 리그 재질(셰이더 키 2)이
##   닫을 때 모두 풀려 셰이더가 지워지고, 열 때마다 새로 컴파일(GL 프로그램 · macOS Metal 변환)했다(BUG-0094와 같은 길 — 허브 위는 허브 리그가 키를 살려 둠).
##   ① 미리보기를 만들 때 · 장착이 바뀔 때 그 재질의 셰이더 키를 앱 수명 ShaderKeeper(SceneManager.keep_shaders_from — 그룹으로 찾음)에 남긴다 →
##      닫아도 셰이더와 미리보기 환경에서 만든 변형이 남아 다시 열 때 컴파일하지 않는다.
##   ② 처음 여는 것: 월드맵 화면의 make_warmup()이 make_preview_warmup(같은 build_preview_viewport — 같은 환경 · 빛 · 리그 · 지금 장착 · 움직임 줄이기,
##      크기만 작게)을 주고, SceneManager가 월드맵에 들어가는 덮개 아래에서 한 번 그려 키를 남긴 뒤 해제한다(노드는 남지 않음).

const TABS: Array[StringName] = [&"record", &"wardrobe", &"achievements", &"collection"]
const DEFAULT_TAB: StringName = &"wardrobe"
const TAB_KEYS: Dictionary = {&"record": "core.ui.tab.record", &"wardrobe": "core.ui.tab.wardrobe",
		&"achievements": "core.ui.tab.achievements", &"collection": "core.ui.tab.collection"}
const TAB_ICONS: Dictionary = {&"record": "res://assets/ui/icons/ui/star.svg", &"wardrobe": "res://assets/ui/icons/ui/hanger.svg",
		&"achievements": "res://assets/ui/icons/editor/badge.svg", &"collection": "res://assets/ui/icons/ui/gem.svg"}
const SLOTS: Array[StringName] = [&"hat", &"outfit", &"body_color", &"accessory"]
const SLOT_KEYS: Dictionary = {&"hat": "core.ui.wardrobe.hat", &"outfit": "core.ui.wardrobe.outfit",
		&"body_color": "core.ui.wardrobe.body_color", &"accessory": "core.ui.wardrobe.accessory"}
## (BUG-0113) 칸 그림 = 그 칸을 대표하는 꾸미기 그림(WF-12 🎩 👕 🎨 🎀) — UiBuild.set_icon 이름
const SLOT_ICONS: Dictionary = {&"hat": "cosmetics/hat_explorer", &"outfit": "cosmetics/outfit_star_vest",
		&"body_color": "cosmetics/color_ocean", &"accessory": "cosmetics/acc_pinwheel"}
const TAKE_OFF: StringName = &"take_off"
const ICON_UI: String = "res://assets/ui/icons/ui/"
const ICON_EDITOR: String = "res://assets/ui/icons/editor/"
const TOP_BUTTON_SIZE := Vector2(160.0, 64.0)
const TAB_SIZE := Vector2(160.0, 72.0)
const CHIP_SIZE := Vector2(120.0, 64.0)
const TILE_SIZE := Vector2(160.0, 176.0)
const BADGE_SIZE := Vector2(160.0, 200.0)
const GEM_CELL_SIZE := Vector2(136.0, 64.0)
const PREVIEW_REGULAR := Vector2(560.0, 800.0)
const PREVIEW_COMPACT := Vector2(360.0, 480.0)
const CONFIRM_SIZE := Vector2(720.0, 400.0)
const TILE_PAD_Y: float = 14.0
const TILE_WIDER: float = 48.0                # 넓은 배치(Regular)의 타일은 이만큼 더 넓게 센다(한 줄 5칸)
const TILE_ICON_PX: float = 88.0               # 동그란 표(RoundBadge) 지름 — 그림은 그 안 0.68
const BADGE_ICON_PX: float = 92.0
const ICON_IN_BADGE: float = 0.68
const PICTURE_IN_BADGE: float = 0.84           # 꾸미기 그림(3D 물건 그대로)은 아이콘보다 크게
const XP_BAR_TOP := Vector2(180.0, 22.0)
const XP_BAR_RECORD := Vector2(480.0, 32.0)
const DIM_ALPHA: float = 0.78                 # 코인이 모자란 타일 "흐림"(투명도만 — 색은 테마)
const COUNT_SEC: float = 0.6                  # 코인 숫자 줄어듦(보상 카운트업과 같은 길이)
const FRONT_YAW: float = -PI + 0.38           # 미리보기의 앞(리그 앞 = −Z, 카메라는 +Z) — 꾸미기 타일 쪽으로 살짝 옆이라야 둥근 몸이 보인다
const BACK_YAW: float = -0.62                 # 등에 다는 것(망토 · 날개)을 입은 순간 보여 주는 쪽
const SWAY_RAD: float = 0.30                  # 앞을 본 채 좌우로 살랑이는 폭
const SWAY_SEC: float = 7.0
const TURN_RATE: float = 3.2                  # 1/s — 앞으로 돌아오는 빠르기(감쇠)
const BACK_SEC: float = 1.6                   # 등을 보여 주는 시간
const DRAG_REST_SEC: float = 4.0              # 손을 뗀 뒤 이만큼은 아이가 돌린 그대로
const DRAG_RAD_PER_PX: float = 0.01
const RIG_KEY: StringName = &"core.rig.boko"
const SFX_EQUIP: StringName = &"core.sfx.equip"
const SFX_COIN: StringName = &"core.sfx.coin"
const EQUIP_FX: StringName = &"fx_equip_twinkle"
const READ_ONLY_TOAST: String = "core.ui.toast.cannot_save_now"
const BLOCKED_CODES: Array[StringName] = [&"save_read_only", &"save_unavailable"]
## 미리보기 카메라(보코 키 ≈ 0.9 m — 몸 전체가 판 안에)
const CAM_EYE := Vector3(0.0, 0.62, 2.7)
const CAM_TARGET := Vector3(0.0, 0.45, 0.0)
const CAM_FOV: float = 28.0                   # 너비 기준(KEEP_WIDTH)
## (BUG-0089) 미리보기를 만드는 _process 차례 — 1번째 = 연 틀(입력 · 흐름 처리 안에서 열렸으면 그 틀의 _process)이라 건너뛰고 2번째(다음 틀)에 만든다
const PREVIEW_DELAY_FRAMES: int = 2
## (BUG-0089 — P7-I1) 덮개 아래 미리 그리기(make_preview_warmup) — 셰이더 변형은 렌더 타깃 크기와 무관해서 작게(64 × 64 RGBA8 + 깊이 ≈ 32 KB, 한 틀만)
const WARMUP_NAME: String = "StatusPreviewWarmup"
const WARMUP_SIZE := Vector2i(64, 64)


## 직접 그리는 XP 막대(둥근 홈 disabled_bg + 채움 brand_blue + 볕 줄 — 테두리 = 보통 옅은 줄 · 고대비 잉크. BokoPalette, 고대비를 따라감)
class XpBar:
	extends Control
	var ratio: float = 0.0

	func set_ratio(r: float) -> void:
		ratio = clampf(r, 0.0, 1.0)
		queue_redraw()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_THEME_CHANGED:
			queue_redraw()

	func _draw() -> void:
		var hc: bool = BlockView.is_high_contrast(self)
		var rad: float = size.y * 0.5
		var px: float = 3.0 if hc else 2.0
		draw_style_box(BlockView.box(_palette(&"paper", UiTokens.PAPER) if not hc else _palette(&"disabled_bg", UiTokens.DISABLED_BG), _palette(&"line", UiTokens.LINE), rad, 0.0, px),
				Rect2(Vector2.ZERO, size))
		if ratio > 0.0:
			var inner := Rect2(Vector2(px + 1.0, px + 1.0), size - Vector2.ONE * 2.0 * (px + 1.0))
			var fill := Rect2(inner.position, Vector2(maxf(inner.size.y, inner.size.x * ratio), inner.size.y))
			var tone: Color = _palette(&"brand_blue", UiTokens.BRAND_BLUE)
			draw_style_box(BlockView.box(tone, tone, inner.size.y * 0.5, 0.0), fill)
			if not hc and fill.size.x > inner.size.y * 1.6:
				draw_style_box(BlockView.box(Color(1, 1, 1, 0.35), Color.WHITE, 2.0, 0.0), Rect2(fill.position + Vector2(rad * 0.7, 3.0), Vector2(fill.size.x - rad * 1.4, 3.0)))

	func _palette(token: StringName, fallback: Color) -> Color:
		return get_theme_color(token, UiTokens.PALETTE_TYPE) if has_theme_color(token, UiTokens.PALETTE_TYPE) else fallback


## (그림 다듬기 — D-193) 미리보기 무대(투명한 3D 뒤): 하늘 · 해 · 언덕 · 보코가 서는 동그란 발판. 고대비 = 흰 바탕만
class PreviewStage:
	extends Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _notification(what: int) -> void:
		if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_RESIZED:
			queue_redraw()

	func _draw() -> void:
		if BlockView.is_high_contrast(self):
			return
		var r := Rect2(Vector2.ZERO, size)
		draw_style_box(BlockView.box(Color("#CBEBFF"), Color.WHITE, 16.0, 0.0), r)
		draw_circle(size * Vector2(0.5, 0.44), minf(size.x, size.y) * 0.42, Color(1, 1, 1, 0.35), true, -1.0, true)
		draw_circle(size * Vector2(0.5, 0.44), minf(size.x, size.y) * 0.31, Color(1, 1, 1, 0.45), true, -1.0, true)
		var foot: float = foot_y(size)
		var floor_y: float = foot - size.x * 0.10
		var ground: StyleBoxFlat = BlockView.box(Color("#A9DC93"), Color.WHITE, 0.0, 0.0)
		ground.corner_radius_bottom_left = 16
		ground.corner_radius_bottom_right = 16
		draw_style_box(ground, Rect2(0.0, floor_y, size.x, size.y - floor_y))
		draw_set_transform(Vector2(size.x * 0.5, foot), 0.0, Vector2(1.0, 0.27))       # 납작한 원 = 발판
		var rad: float = size.x * 0.40
		draw_circle(Vector2(0.0, rad * 0.16), rad, Color("#D9A25F"), true, -1.0, true)
		draw_circle(Vector2.ZERO, rad, Color("#FFE3A8"), true, -1.0, true)
		draw_circle(Vector2.ZERO, rad * 0.78, Color("#FFEFC9"), true, -1.0, true)
		draw_set_transform(Vector2.ZERO)

	## 보코 발(세계 원점)이 그려지는 높이 — 미리보기 카메라(CAM_*, 너비 기준)로 계산한다
	static func foot_y(area: Vector2) -> float:
		var down: float = atan2(CAM_EYE.y, CAM_EYE.z) - atan2(CAM_EYE.y - CAM_TARGET.y, CAM_EYE.z)
		return area.y * 0.5 + area.x * 0.5 * tan(down) / tan(deg_to_rad(CAM_FOV * 0.5))


## 직접 그리는 바람방울 칸(찾음 = 채운 원 brand_yellow + ink 테두리 · 아직 = ink_soft 테두리만 — 색만이 아니라 모양으로도 갈린다)
class BellDots:
	extends Control
	const DOT_PX: float = 28.0
	const GAP_PX: float = 12.0
	var found: int = 0
	var total: int = 0

	func set_counts(p_found: int, p_total: int) -> void:
		found = maxi(0, p_found)
		total = maxi(0, p_total)
		custom_minimum_size = Vector2(float(total) * DOT_PX + float(maxi(0, total - 1)) * GAP_PX, DOT_PX)
		queue_redraw()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_THEME_CHANGED:
			queue_redraw()

	func _draw() -> void:
		var fill: Color = _palette(&"brand_yellow", UiTokens.BRAND_YELLOW)
		var line: Color = _palette(&"ink", UiTokens.INK)
		var empty: Color = _palette(&"ink_soft", UiTokens.INK_SOFT)
		var rad: float = DOT_PX * 0.5 - 2.0
		for i: int in range(total):
			var c := Vector2(float(i) * (DOT_PX + GAP_PX) + DOT_PX * 0.5, DOT_PX * 0.5)
			if i < found:
				draw_circle(c, rad, fill)
				draw_arc(c, rad, 0.0, TAU, 24, line, 2.0)
			else:
				draw_arc(c, rad, 0.0, TAU, 24, empty, 2.0)

	func _palette(token: StringName, fallback: Color) -> Color:
		return get_theme_color(token, UiTokens.PALETTE_TYPE) if has_theme_color(token, UiTokens.PALETTE_TYPE) else fallback


## 글만큼만 넓은 줄바꿈 글(most를 넘으면 줄을 바꾼다) — 옆 그림과 붙어 가운데 서게. 글꼴 · 글자 크기 · 언어가 바뀌면 폭을 다시 잰다
class SnugLabel:
	extends Label
	var most: float = 0.0

	func _notification(what: int) -> void:
		if (what == NOTIFICATION_ENTER_TREE or what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_TRANSLATION_CHANGED) and is_inside_tree():
			var w: float = get_theme_font(&"font").get_string_size(tr(text), HORIZONTAL_ALIGNMENT_LEFT, -1.0, get_theme_font_size(&"font_size")).x
			custom_minimum_size.x = minf(most, ceilf(w) + 2.0)


## 아직 얻지 않은 배지 아이콘 = 테마 색 묶음의 흐린 잉크로 물들인 회색(BokoPalette ink_disabled — 고대비를 따라감)
class GreyIcon:
	extends TextureRect

	func _notification(what: int) -> void:
		if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_ENTER_TREE:
			if has_theme_color(&"ink_disabled", UiTokens.PALETTE_TYPE):
				self_modulate = get_theme_color(&"ink_disabled", UiTokens.PALETTE_TYPE)


var _services: AppServices = null
var _ui: UIManager = null
var _audio: AudioManager = null
var _tab: StringName = DEFAULT_TAB
var _slot: StringName = &"hat"
var _reduce: bool = false
var _compact: bool = false
var _built: bool = false
var _main: VBoxContainer = null
var _back: Button = null
var _coins_label: Label = null
var _level_text: LocText = null
var _top_xp: XpBar = null
var _tab_buttons: Dictionary = {}          # tab → Button
var _scroll: ScrollContainer = null
var _content: VBoxContainer = null
var _edge_pad: Control = null                   # 넘김 영역 아래 여백 — 첫 화면 아래 끝이 누를 것을 64 미만으로 자르지 않게(_guard_scroll_edge)
var _edge_queued: bool = false
var _preview_panel: PanelContainer = null
var _viewport_box: SubViewportContainer = null
var _viewport: SubViewport = null
var _pivot: Node3D = null
var _rig: CharacterRig = null
var _preview_wait: int = 0                      # (BUG-0089) > 0 = 미리보기를 아직 안 만듦(남은 _process 수) · 0 = 만듦 · -1 = 해제됨(다시 만들지 않음)
var _dragging: bool = false
var _sway: float = 0.0
var _hold: float = 0.0                          # > 0 = 지금 쪽을 그대로 두는 남은 시간(아이가 돌린 뒤 · 등을 보여 주는 동안)
var _hold_yaw: float = FRONT_YAW
var _slot_buttons: Dictionary = {}         # slot → Button
var _tiles: Dictionary = {}                # cosmetic_id(또는 TAKE_OFF) → Button
var _badges: Dictionary = {}               # achievement_id → Button
var _gem_cells: Dictionary = {}            # stage_id → Button
var _detail: PanelContainer = null
var _detail_name: Label = null
var _detail_body: LocText = null
var _confirm: Control = null
var _confirm_id: StringName = &""
var _confirm_cancel: Button = null
var _confirm_buy: Button = null
var _coins_shown: int = 0
var _coin_tween: Tween = null
var _shown: Dictionary = {}                # 시험·진단: 보인 값


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_audio = args.get("audio", null) as AudioManager
	var want := StringName(String(args.get("tab", "")))
	_tab = want if TABS.has(want) else DEFAULT_TAB
	if services != null and services.settings != null and services.settings.is_loaded():
		_reduce = bool(services.settings.get_settings().get_value("accessibility", "reduce_motion"))
	_shown = {"sfx": [], "sparkles": 0}
	_build()


func bind_ui(ui: UIManager) -> void:
	_ui = ui
	ui.layout_mode_changed.connect(_on_layout_mode_changed)
	_on_layout_mode_changed(ui.get_layout_mode())


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3)
		return
	var first: Button = _tab_buttons.get(_tab, null) as Button
	if first != null:
		first.grab_focus()


func _exit_tree() -> void:
	release_preview()


func teardown() -> void:
	release_preview()


## ← · Esc: 확인 상자·말풍선이 열려 있으면 닫기만(Backspace는 닫지 않음 — Q-PB-13), 아니면 false → UIManager가 pop
func handle_back() -> bool:
	if is_confirm_open() or is_detail_open():
		if _ui != null and _ui.is_backspace_back():
			return true                       # 모달 같은 상자에서 Backspace ≠ 뒤로(아무 일 없음)
		if is_confirm_open():
			close_confirm()
		else:
			close_detail()
		return true
	return false


func _process(delta: float) -> void:
	if _preview_wait > 0:
		_preview_wait -= 1
		if _preview_wait == 0:
			_build_preview_scene()
		return
	if _pivot != null and not _reduce and not _dragging and is_visible_in_tree():
		_turn_preview(delta)


## 앞을 본 채 살랑. 아이가 돌렸거나 등을 보여 주는 동안은 그쪽을 잠깐 지킨다
func _turn_preview(delta: float) -> void:
	var want: float = _hold_yaw
	if _hold > 0.0:
		_hold -= delta
	else:
		_sway = fmod(_sway + delta * TAU / SWAY_SEC, TAU)
		want = FRONT_YAW + sin(_sway) * SWAY_RAD
	_pivot.rotation.y = lerp_angle(_pivot.rotation.y, want, 1.0 - exp(-TURN_RATE * delta))


## 입고 벗은 뒤: 앞을 본다. 등에 다는 것이면 등을 먼저 한 번 보여 주고 돌아온다(움직임 줄이기 = 바로 앞)
func _face_child(back_first: bool) -> void:
	_sway = 0.0
	_hold = BACK_SEC if back_first else 0.0
	_hold_yaw = BACK_YAW
	if _reduce and _pivot != null:
		_pivot.rotation.y = FRONT_YAW


# ================================================================================================ 공개(시험·진단)

## 지금 보인 값: tab · slot · coins · level · title_key · xp_next · tiles(id → 상태) · badges(id → 상태) · gems·bells(섬 → [모음, 전체]) ·
## sfx(낸 효과음 차례) · sparkles(입기 반짝 수) · confirm(열린 구매 확인 id)
func get_shown() -> Dictionary:
	return _shown.duplicate(true)


func get_tab() -> StringName:
	return _tab


func get_slot() -> StringName:
	return _slot


func get_tab_button(tab: StringName) -> Button:
	return _tab_buttons.get(tab, null) as Button


func get_slot_button(slot: StringName) -> Button:
	return _slot_buttons.get(slot, null) as Button


func get_tile(cosmetic_id: StringName) -> Button:
	return _tiles.get(cosmetic_id, null) as Button


func get_badge(achievement_id: StringName) -> Button:
	return _badges.get(achievement_id, null) as Button


func get_gem_cell(stage_id: StringName) -> Button:
	return _gem_cells.get(stage_id, null) as Button


func get_back_button() -> Button:
	return _back


## 미리보기 SubViewport(시험 · 진단 — (BUG-0089) 아직 안 만들었으면 지금 만든다. 닫힌 뒤 = null)
func get_preview_viewport() -> SubViewport:
	_ensure_preview()
	return _viewport


## 미리보기 리그(시험 · 진단 — 아직 안 만들었으면 지금 만든다. 닫힌 뒤 = null)
func get_preview_rig() -> CharacterRig:
	_ensure_preview()
	return _rig


func is_confirm_open() -> bool:
	return _confirm != null and is_instance_valid(_confirm)


## (P6-F1 BUG-0076) 화면 계약 선택 메서드 — 화면 안 사기 확인 상자가 떠 있나(UIManager.is_overlay_open — 쉬어 가기 카드 미룸)
func has_blocking_overlay() -> bool:
	return is_confirm_open()


func get_confirm_buy_button() -> Button:
	return _confirm_buy if is_confirm_open() else null


func get_confirm_cancel_button() -> Button:
	return _confirm_cancel if is_confirm_open() else null


func is_detail_open() -> bool:
	return _detail != null and is_instance_valid(_detail) and _detail.visible


## 말풍선에 지금 보이는 업적 이름 키(닫혀 있으면 "")
func get_detail_name_key() -> String:
	return _detail_name.text if is_detail_open() else ""


func select_tab(tab: StringName) -> void:
	if not TABS.has(tab):
		return
	_tab = tab
	_rebuild_content()
	_paint_tabs()


func select_slot(slot: StringName) -> void:
	if not SLOTS.has(slot):
		return
	_slot = slot
	if _tab == &"wardrobe":
		_rebuild_content()


## 코인 숫자 줄어듦을 바로 끝낸다(시험)
func finish_animation() -> void:
	if _coin_tween != null and _coin_tween.is_valid():
		_coin_tween.kill()
	_coin_tween = null
	_set_coins_text(_coins_now())


## 3D 미리보기 해제(닫을 때 — teardown·_exit_tree). 다시 부르면 아무것도 하지 않는다. 아직 안 만들었으면 만들지 않게 막는다
func release_preview() -> void:
	_preview_wait = -1
	if _viewport_box != null and is_instance_valid(_viewport_box):
		if _viewport_box.get_parent() != null:
			_viewport_box.get_parent().remove_child(_viewport_box)
		_viewport_box.queue_free()
	_viewport_box = null
	_viewport = null
	_pivot = null
	_rig = null
	set_process(false)


# ================================================================================================ 조립

func _build() -> void:
	if _built:
		return
	_built = true
	name = "CharacterStatusScreen"
	UiBuild.full_rect(self)
	add_child(UiBuild.sky())
	var margin := MarginContainer.new()
	margin.name = "Margin"
	UiBuild.full_rect(margin)
	for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		margin.add_theme_constant_override(side, UiTokens.GAP_XL)
	add_child(margin)
	_main = UiBuild.vbox(UiTokens.GAP_L)
	_main.name = "Main"
	margin.add_child(_main)
	_main.add_child(_build_top_bar())
	var body: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	body.name = "Body"
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_main.add_child(body)
	body.add_child(_build_preview())
	var right: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	right.name = "Right"
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(right)
	right.add_child(_build_tabs())
	_scroll = ScrollContainer.new()
	_scroll.name = "Scroll"
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	right.add_child(_scroll)
	_content = UiBuild.vbox(UiTokens.GAP_M)
	_content.name = "Content"
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_content)
	_edge_pad = Control.new()
	_edge_pad.name = "EdgePad"
	_edge_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_edge_pad.visible = false
	right.add_child(_edge_pad)
	right.resized.connect(_queue_edge_guard)
	_content.resized.connect(_queue_edge_guard)
	_content.resized.connect(_refit_tiles)
	_content.sort_children.connect(_queue_edge_guard)        # 크기는 같고 안 자리만 바뀜(언어를 바꾸면 섹션 높이가 서로 바뀜 — UX-H13 ko 큰 글자)
	_refresh_top()
	_rebuild_content()
	_paint_tabs()


func _build_top_bar() -> Control:
	var bar: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	bar.name = "TopBar"
	_back = UiBuild.button("core.ui.back", &"SecondaryButton", TOP_BUTTON_SIZE)
	_back.name = "Back"
	UiBuild.set_icon(_back, "back", 40)
	_back.pressed.connect(_on_back)
	bar.add_child(_back)
	var title: Label = UiBuild.label("core.ui.character.title", &"TitleLabel")
	title.name = "Title"
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(spacer)
	var coins: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	coins.name = "Coins"
	coins.add_child(_icon(ICON_UI + "coin.svg", 40.0))
	_coins_label = _number_label(&"HeadingLabel")
	_coins_label.name = "Value"
	coins.add_child(_coins_label)
	bar.add_child(_chip_of(coins))
	var level: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	level.name = "Level"
	_level_text = UiBuild.loc_text("core.ui.character.level", {"n": 0}, &"HeadingLabel")
	_level_text.name = "Value"
	_level_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	level.add_child(_level_text)
	_top_xp = XpBar.new()
	_top_xp.name = "XpBar"
	_top_xp.custom_minimum_size = XP_BAR_TOP
	_top_xp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_top_xp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	level.add_child(_top_xp)
	bar.add_child(_chip_of(level))
	return bar


## 위 막대의 상태 칩(코인 · 레벨) — 단추 높이 64에 맞춘 알약
func _chip_of(inside: Control) -> PanelContainer:
	var chip := PanelContainer.new()
	chip.theme_type_variation = &"ChipPanel"
	chip.custom_minimum_size.y = TOP_BUTTON_SIZE.y
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(inside)
	return chip


## 3D 미리보기 자리(카드 — 연 틀에 만든다. 안의 3D는 다음 틀 _build_preview_scene — BUG-0089)
func _build_preview() -> Control:
	_preview_panel = PanelContainer.new()
	_preview_panel.name = "Preview"
	_preview_panel.theme_type_variation = &"SlimPanel"
	_preview_panel.custom_minimum_size = Vector2(PREVIEW_REGULAR.x, 0.0)
	_preview_panel.add_child(PreviewStage.new())
	_preview_wait = PREVIEW_DELAY_FRAMES
	return _preview_panel


## (BUG-0089) 아직 안 만든 미리보기를 지금 만든다(다음 틀을 기다리지 않음 — 입기 반짝 · 시험 · 진단). 이미 만들었거나 해제됐으면 아무 일 없음
func _ensure_preview() -> void:
	if _preview_wait > 0:
		_preview_wait = 0
		_build_preview_scene()


## 3D 미리보기(WF-12 — 퍼즐과 같은 방식 SubViewport own_world_3d): 카메라 · 해 · 환경 · 돌림 축(Pivot) 아래 보코 리그(LoadoutResolver로 입힘 — 만드는
## 순간의 장착). 자리 카드 안에 넣는다(SubViewportContainer stretch — 최소 크기가 없어 카드 크기가 바뀌지 않는다)
func _build_preview_scene() -> void:
	if _preview_panel == null or not is_instance_valid(_preview_panel) or _viewport_box != null:
		return
	_viewport_box = SubViewportContainer.new()
	_viewport_box.name = "Viewport"
	_viewport_box.stretch = true
	_viewport_box.material = SceneLook.clear_backdrop_material()      # 유리 모자 · 가장자리가 바탕과 바르게 섞이게
	_viewport_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_viewport_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_viewport_box.gui_input.connect(_on_preview_input)
	_preview_panel.add_child(_viewport_box)
	_viewport = build_preview_viewport(_services, _reduce)
	_viewport_box.add_child(_viewport)
	_pivot = _viewport.get_node_or_null(^"Pivot") as Node3D
	_rig = _pivot.get_node_or_null(^"Boko") as CharacterRig if _pivot != null else null
	_keep_preview_shaders()


## (BUG-0089 — P7-I1) 3D 미리보기 SubViewport(own_world_3d · 투명 바탕 · 환경 · 해 Sun · 카메라 Camera · 돌림 축 Pivot 아래 리그 Pivot/Boko — 지금 장착 ·
## 움직임 줄이기). 화면(_build_preview_scene)과 덮개 아래 미리 그리기(make_preview_warmup)가 같은 것을 쓴다 — 같은 환경 · 빛이라야 같은 셰이더 변형을
## 그려 둔다(허브 리그만으로는 미리보기 첫 틀에 변형 컴파일이 남았다 — 메모 PHASE7_NOTES_I1.md). services가 없으면 리그 없이
static func build_preview_viewport(services: AppServices, reduce_motion: bool) -> SubViewport:
	var vp := SubViewport.new()
	vp.name = "SubViewport"
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X                            # 작은 그림 하나 — 화질과 상관없이 가장자리를 다듬는다(초상 · 끝 화면과 같은 값)
	vp.size = Vector2i(PREVIEW_REGULAR)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	var p := LowPolyPalette.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = SceneLook.ambient_color(p)         # (그림 다듬기) 허브 · 퍼즐과 같은 빛
	e.ambient_light_energy = SceneLook.AMBIENT_ENERGY
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.environment = e
	vp.add_child(env)
	var sun: DirectionalLight3D = SceneLook.make_sun()
	sun.remove_from_group(QualityPresets.SUN_GROUP)          # 작은 그림 — 그림자를 켜지 않는다(전과 같음)
	vp.add_child(sun)
	var cam := Camera3D.new()
	cam.name = "Camera"
	cam.keep_aspect = Camera3D.KEEP_WIDTH                    # 좁은 카드에서도 팔 · 깃발이 옆에서 잘리지 않게(너비 기준)
	cam.fov = CAM_FOV
	cam.transform = Transform3D(Basis.looking_at(CAM_TARGET - CAM_EYE, Vector3.UP), CAM_EYE)
	cam.current = true
	vp.add_child(cam)
	var pivot := Node3D.new()
	pivot.name = "Pivot"
	pivot.rotation.y = FRONT_YAW                             # 처음부터 얼굴이 아이 쪽
	vp.add_child(pivot)
	var rig: CharacterRig = _make_rig(services)
	if rig != null:
		rig.name = "Boko"
		pivot.add_child(rig)
		rig.set_reduce_motion(reduce_motion)                 # (P6-I0) CharacterRig 계약 메서드(ARCHITECTURE v0.9.18 §9.1)
	return vp


## (BUG-0089 — P7-I1) 덮개 아래에서 한 번 그릴 미리보기(SceneManager 미리 그리기 — 월드맵 화면 make_warmup): build_preview_viewport와 같고 크기만
## WARMUP_SIZE · 한 번만 그림(UPDATE_ONCE). 움직임 줄이기 = 지금 설정(꾸미기 움직임 표면이 같게). 그린 뒤 SceneManager가 키를 남기고 해제한다
static func make_preview_warmup(services: AppServices) -> SubViewport:
	var reduce: bool = false
	if services != null and services.settings != null and services.settings.is_loaded():
		reduce = bool(services.settings.get_settings().get_value("accessibility", "reduce_motion"))
	var vp: SubViewport = build_preview_viewport(services, reduce)
	vp.name = WARMUP_NAME
	vp.size = WARMUP_SIZE
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	return vp


static func _make_rig(services: AppServices) -> CharacterRig:
	if services == null or services.assets == null:
		return null
	var factory: RigFactory = RigFactory.from_assets(services.assets, null, services.logger)
	return factory.create(RIG_KEY, LoadoutResolver.visuals(services.progression))


## (BUG-0089 — P7-I1 머리 주석 ①) 미리보기 재질의 셰이더 키를 앱 수명 ShaderKeeper에 남긴다(SceneManager — 그룹으로 찾음, 없으면 = 시험 단독 · 아무 일 없음)
func _keep_preview_shaders() -> void:
	if _viewport == null or not is_instance_valid(_viewport) or not is_inside_tree():
		return
	var sm: SceneManager = get_tree().get_first_node_in_group(SceneManager.GROUP) as SceneManager
	if sm != null:
		sm.keep_shaders_from(_viewport)


func _build_tabs() -> Control:
	var row := HFlowContainer.new()
	row.name = "Tabs"
	row.add_theme_constant_override(&"h_separation", UiTokens.GAP_M)
	row.add_theme_constant_override(&"v_separation", UiTokens.GAP_M)
	for t: StringName in TABS:
		var b: Button = UiBuild.button(String(TAB_KEYS[t]), &"SecondaryButton", TAB_SIZE)
		b.name = "Tab_" + String(t)
		_set_icon_path(b, String(TAB_ICONS[t]), 40)
		b.pressed.connect(select_tab.bind(t))
		row.add_child(b)
		_tab_buttons[t] = b
	return row


func _paint_tabs() -> void:
	for t: StringName in TABS:
		var b: Button = _tab_buttons[t]
		b.theme_type_variation = &"SelectedButton" if t == _tab else &"SecondaryButton"
	_shown["tab"] = String(_tab)


func _refresh_top() -> void:
	var summary: Dictionary = _summary()
	_coins_shown = int(summary.get("coins", 0))
	_set_coins_text(_coins_shown)
	var level: int = int(summary.get("level", 0))
	_level_text.set_key("core.ui.character.level", {"n": level})
	var prog: Dictionary = _level_progress(int(summary.get("xp_total", 0)), level)
	_top_xp.set_ratio(float(prog["ratio"]))
	_shown["coins"] = _coins_shown
	_shown["level"] = level
	_shown["title_key"] = String(summary.get("title_key", ""))
	_shown["xp_next"] = int(prog["next"])


func _clear_content() -> void:
	for c: Node in _content.get_children():
		_content.remove_child(c)
		c.queue_free()
	_tiles.clear()
	_slot_buttons.clear()
	_badges.clear()
	_gem_cells.clear()
	_detail = null
	_detail_name = null
	_detail_body = null


func _rebuild_content() -> void:
	if _content == null:
		return
	var keep: NodePath = _content_focus_path()
	_clear_content()
	match _tab:
		&"record":
			_build_record()
		&"wardrobe":
			_build_wardrobe()
		&"achievements":
			_build_achievements()
		&"collection":
			_build_collection()
	if _scroll != null:
		_scroll.scroll_vertical = 0
	_queue_edge_guard()
	_give_content_focus_back(keep)


## (P6-F1 BUG-0072) 다시 그리기 전 초점이 내용 칸(칸 단추 · 타일 · 배지 · 보석 칸) 안이었으면 그 자리(내용 칸 기준 경로 — 다시 만들어도 이름이 같다)
func _content_focus_path() -> NodePath:
	var vp: Viewport = get_viewport() if is_inside_tree() else null
	var f: Control = vp.gui_get_focus_owner() if vp != null else null
	if f == null or not _content.is_ancestor_of(f):
		return NodePath()
	return _content.get_path_to(f)


## (P6-F1 BUG-0072) 다시 만든 같은 자리에 초점(키보드만 쓰는 아이가 칸 단추 Enter · 입기 · 벗기 뒤 길을 잃지 않게 — 지운 단추와 함께 초점이 사라졌었다).
## 같은 자리가 없으면 지금 칸 단추(꾸미기) · 그것도 없으면 그대로. 다른 데(탭 · 확인 상자)에 초점이 있었으면 아무 일 없음
func _give_content_focus_back(keep: NodePath) -> void:
	if keep.is_empty():
		return
	var vp: Viewport = get_viewport() if is_inside_tree() else null
	if vp == null or (vp.gui_get_focus_owner() != null and vp.gui_get_focus_owner().is_inside_tree()):
		return
	var c: Control = _content.get_node_or_null(keep) as Control
	if c == null and _slot_buttons.has(_slot):
		c = _slot_buttons[_slot] as Control
	if c != null and c.is_visible_in_tree() and c.focus_mode != Control.FOCUS_NONE:
		c.grab_focus()


## (UX-R05 · UX-H13) 넘김 영역 첫 화면(scroll 0)의 아래 끝이 누를 것(타일 · 배지 · 보석 칸)을 가로질러 64 px 미만만 보이게 자르면, 아래 끝을 그 컨트롤 위
## 틈으로 올린다(EdgePad 여백) — 그 컨트롤은 다 가려지고 넘기면 보인다(follow_focus · 휠). 판정은 Content 안 자리로 하므로 넘긴 위치와 무관하고, 여백을 바꿔도
## 다시 재면 같은 값(되먹임 없음). 넘기는 동안의 잘림은 그대로(아이가 넘기는 중). 다시 재는 때 = 오른쪽 열 크기 · Content 크기 · Content 다시 놓기(sort_children).
func _queue_edge_guard() -> void:
	if _edge_queued or _scroll == null:
		return
	_edge_queued = true
	_guard_scroll_edge.call_deferred()


func _guard_scroll_edge() -> void:
	_edge_queued = false
	if _scroll == null or _edge_pad == null or not is_instance_valid(_content) or not is_inside_tree():
		return
	var right: Control = _scroll.get_parent() as Control
	var full_h: float = right.size.y - _scroll.position.y     # 여백이 없을 때 넘김 영역 높이
	var sep: float = float(right.get_theme_constant(&"separation", &"VBoxContainer"))
	var top0: float = _content.get_global_rect().position.y
	var edge: float = full_h
	for _pass: int in range(3):
		var moved: bool = false
		for n: Node in _content.find_children("*", "BaseButton", true, false):
			var b: BaseButton = n as BaseButton
			if not b.is_visible_in_tree():
				continue
			var y: float = b.get_global_rect().position.y - top0
			var bottom: float = y + b.size.y
			if y < edge and bottom > edge and edge - y < float(UiTokens.TARGET_MIN):
				edge = maxf(0.0, y - 2.0)
				moved = true
		if not moved:
			break
	var cut: float = full_h - edge
	if cut <= 0.5 or edge < float(UiTokens.TARGET_MIN):
		_edge_pad.visible = false
		_edge_pad.custom_minimum_size = Vector2.ZERO
		return
	_edge_pad.custom_minimum_size = Vector2(0.0, maxf(0.0, cut - sep))
	_edge_pad.visible = true


# ------------------------------------------------------------------------------------------------ 나의 기록

func _build_record() -> void:
	var summary: Dictionary = _summary()
	var view: ProgressView = _view()
	var nick: String = String(summary.get("nickname", ""))
	if not nick.is_empty():
		var n := Label.new()
		n.name = "Nickname"
		n.theme_type_variation = &"HeadingLabel"
		n.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		n.text = nick
		_content.add_child(n)
	var lv_card := PanelContainer.new()
	lv_card.name = "LevelCard"
	lv_card.theme_type_variation = &"SlimPanel"
	_content.add_child(lv_card)
	var lv_box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	lv_card.add_child(lv_box)
	var lv_row := HFlowContainer.new()
	lv_row.name = "LevelRow"
	lv_row.add_theme_constant_override(&"h_separation", UiTokens.GAP_M)
	var level: int = int(summary.get("level", 0))
	lv_row.add_child(UiBuild.loc_text("core.ui.character.level", {"n": level}, &"TitleLabel"))
	var title_key: String = String(summary.get("title_key", ""))
	if not title_key.is_empty():
		var t: Label = UiBuild.label(title_key, &"HeadingLabel")
		t.name = "RankTitle"
		t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lv_row.add_child(t)
	lv_box.add_child(lv_row)
	var prog: Dictionary = _level_progress(int(summary.get("xp_total", 0)), level)
	var bar := XpBar.new()
	bar.name = "RecordXp"
	bar.custom_minimum_size = XP_BAR_RECORD
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.set_ratio(float(prog["ratio"]))
	lv_box.add_child(bar)
	if int(prog["next"]) > 0:
		lv_box.add_child(_line("XpNext", "core.ui.banner.character_xp_next", {"n": int(prog["next"])}))
	else:
		lv_box.add_child(_line("XpNext", "core.ui.banner.character_xp_max", {}))
	var stages_done: int = 0
	for sid: String in view.get_stage_ids():
		if view.is_stage_completed(StringName(sid)):
			stages_done += 1
	var rows: Array = [
		["Coins", ICON_UI + "coin.svg", "core.ui.banner.character_coins", int(summary.get("coins", 0))],
		["Stars", ICON_UI + "star.svg", "core.ui.banner.character_stars", int(summary.get("stars_total", 0))],
		["Stages", ICON_UI + "flag.svg", "core.ui.banner.character_stages", stages_done],
		["Gems", ICON_UI + "gem.svg", "core.ui.banner.character_gems", view.get_stat(&"gems_collected_total")],
		["Bells", ICON_UI + "bell.svg", "core.ui.banner.character_bells", view.get_stat(&"hub_collectibles_total")],
	]
	var record: Dictionary = {}
	var grid := GridContainer.new()                              # 기록 칸 두 열(그림 + 글)
	grid.name = "Records"
	grid.columns = 2
	grid.add_theme_constant_override(&"h_separation", UiTokens.GAP_M)
	grid.add_theme_constant_override(&"v_separation", UiTokens.GAP_M)
	_content.add_child(grid)
	for r: Array in rows:
		var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
		row.name = String(r[0])
		row.add_child(RoundBadge.with_icon(_texture(String(r[1])), 48.0, &"sunny", &"line_yellow", 0.66))
		var l: LocText = UiBuild.loc_text(String(r[2]), {"n": int(r[3])}, &"BodyLabel")
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var cell := PanelContainer.new()
		cell.theme_type_variation = &"SlimPanel"
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_child(row)
		grid.add_child(cell)
		record[String(r[0]).to_lower()] = int(r[3])
	_shown["record"] = record


# ------------------------------------------------------------------------------------------------ 꾸미기

func _build_wardrobe() -> void:
	var chips := HFlowContainer.new()
	chips.name = "Slots"
	chips.add_theme_constant_override(&"h_separation", UiTokens.GAP_M)
	chips.add_theme_constant_override(&"v_separation", UiTokens.GAP_M)
	for s: StringName in SLOTS:
		var b: Button = UiBuild.button(String(SLOT_KEYS[s]), &"SelectedButton" if s == _slot else &"SecondaryButton", CHIP_SIZE)
		b.name = "Slot_" + String(s)
		UiBuild.set_icon(b, String(SLOT_ICONS[s]), 40)
		b.pressed.connect(select_slot.bind(s))
		chips.add_child(b)
		_slot_buttons[s] = b
	_content.add_child(chips)
	var grid := HFlowContainer.new()
	grid.name = "Tiles"
	grid.add_theme_constant_override(&"h_separation", UiTokens.GAP_M)
	grid.add_theme_constant_override(&"v_separation", UiTokens.GAP_M)
	_content.add_child(grid)
	var states: Dictionary = {}
	var coins: int = _coins_now()
	var items: Array[Dictionary] = _services.progression.list_cosmetics(_slot) if _services != null and _services.progression != null \
			else ([] as Array[Dictionary])
	# 기본 꾸미기가 있는 칸(모자·몸 색)은 그 타일이 곧 "벗기"(입으면 칸이 비고 기본이 보인다 — PS) · 없는 칸(옷·장식)만 "벗기" 타일(비었으면 골라짐)
	var has_default: bool = false
	var worn_any: bool = false
	for item0: Dictionary in items:
		var d0: CosmeticDefinition = _services.progression.get_cosmetic(StringName(item0["cosmetic_id"]))
		if d0 != null and d0.source == &"default":
			has_default = true
		if bool(item0.get("equipped", false)):
			worn_any = true
	if not has_default:
		grid.add_child(_take_off_tile(not worn_any))
		states[String(TAKE_OFF)] = "wearing" if not worn_any else "owned"
	for item: Dictionary in items:
		var id := StringName(item["cosmetic_id"])
		var def: CosmeticDefinition = _services.progression.get_cosmetic(id)
		if def == null:
			continue
		var st: String = _tile_state(item, def, coins)
		states[String(id)] = st
		grid.add_child(_item_tile(def, item, st, coins))
	_shown["slot"] = String(_slot)
	_shown["tiles"] = states


## 타일 상태: wearing · owned · buy · need_more · locked · reward_only
static func _tile_state(item: Dictionary, def: CosmeticDefinition, coins: int) -> String:
	if bool(item.get("equipped", false)):
		return "wearing"
	if bool(item.get("owned", false)):
		return "owned"
	if item.get("locked", null) != null:
		return "locked"
	if def.price_coins < 0:
		return "reward_only"
	return "buy" if coins >= def.price_coins else "need_more"


func _tile_button(node_name: String) -> Button:
	var b: Button = UiBuild.button("", &"SecondaryButton", TILE_SIZE)
	b.name = node_name
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	box.name = "Box"
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiBuild.full_rect(box)
	box.offset_left = UiTokens.GAP_S
	box.offset_right = -UiTokens.GAP_S
	box.offset_top = TILE_PAD_Y
	box.offset_bottom = -TILE_PAD_Y
	b.add_child(box)
	box.minimum_size_changed.connect(_fit_tile.bind(b))      # 너비 · 언어 · 글자 크기로 줄 수가 바뀌면 높이도
	return b


## "벗기" 타일(옷·장식 칸) — 칸이 비어 있으면 골라진 모양(SelectedButton + ✓ — 색만이 아니라 표식으로도)
func _take_off_tile(selected: bool) -> Control:
	var b: Button = _tile_button("TakeOff")
	b.set_meta(&"tile_state", "wearing" if selected else "owned")
	var box: VBoxContainer = b.get_node(^"Box")
	box.add_child(RoundBadge.with_icon(_texture(ICON_UI + "close.svg"), TILE_ICON_PX, &"paper_sky", &"line", 0.5))
	box.add_child(_tile_text("core.ui.wardrobe.take_off", &"BodyLabel"))
	if selected:
		b.theme_type_variation = &"SelectedButton"
		box.add_child(_icon(ICON_UI + "check.svg", 28.0))
	b.pressed.connect(_on_take_off)
	_tiles[TAKE_OFF] = b
	_fit_tile.call_deferred(b)
	return b


func _item_tile(def: CosmeticDefinition, item: Dictionary, st: String, coins: int) -> Control:
	var b: Button = _tile_button("Item_" + String(def.cosmetic_id).replace(".", "_"))
	b.set_meta(&"tile_state", st)
	var box: VBoxContainer = b.get_node(^"Box")
	if st == "locked" or st == "reward_only":
		b.theme_type_variation = &"LockedButton"
	box.add_child(RoundBadge.with_icon(_texture(UiBuild.cosmetic_picture_path(_services, def)), TILE_ICON_PX, &"paper" if st == "wearing" else &"paper_sky",
			&"line_yellow" if st == "wearing" else &"line", PICTURE_IN_BADGE))
	box.add_child(_tile_text(def.name_key, &"BodyLabel"))
	var state_row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	state_row.name = "State"
	state_row.alignment = BoxContainer.ALIGNMENT_CENTER
	state_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(state_row)
	match st:
		"wearing":
			b.theme_type_variation = &"SelectedButton"
			state_row.add_child(_icon(ICON_UI + "check.svg", 28.0))
			state_row.add_child(_state_text("core.ui.wardrobe.wearing", 28.0))
		"owned":
			state_row.add_child(_state_text("core.ui.wardrobe.owned", 0.0))
		"buy", "need_more":
			state_row.add_child(_icon(ICON_UI + "coin.svg", 28.0))
			var price: Label = _number_label(&"CaptionLabel")
			price.name = "Price"
			price.text = str(def.price_coins)
			state_row.add_child(price)
			if st == "need_more":
				b.modulate.a = DIM_ALPHA
				var more: LocText = UiBuild.loc_text("core.ui.banner.shop_need_more", {"n": def.price_coins - coins}, &"CaptionLabel")
				more.name = "NeedMore"
				_wrap_center(more)
				box.add_child(more)
		"locked":
			state_row.add_child(_icon(ICON_UI + "lock.svg", 28.0))
			var line: Dictionary = _unlock_line(item.get("locked", null) as UnlockStatus)
			var why: LocText = UiBuild.loc_text("", {}, &"CaptionLabel")
			why.name = "Locked"
			why.set_key(String(line["key"]), line["args"] as Dictionary, line["key_args"] as PackedStringArray)
			_wrap_center(why)
			box.add_child(why)
		"reward_only":
			var r: Dictionary = _reward_line(def)
			var how: LocText = UiBuild.loc_text("", {}, &"CaptionLabel")
			how.name = "RewardOnly"
			how.set_key(String(r["key"]), r["args"] as Dictionary, r["key_args"] as PackedStringArray)
			_wrap_center(how)
			box.add_child(how)
	b.pressed.connect(_on_tile.bind(def.cosmetic_id))
	_tiles[def.cosmetic_id] = b
	_fit_tile.call_deferred(b)
	return b


func _tile_text(key: String, variation: StringName) -> Label:
	var l: Label = UiBuild.label(key, variation)
	_wrap_center(l)
	return l


## 상태 줄 글(아이콘 옆 — 글만큼만, 길면 아이콘 폭만큼 좁게 줄바꿈)
func _state_text(key: String, icon_px: float) -> Label:
	var l := SnugLabel.new()
	l.text = key
	l.theme_type_variation = &"CaptionLabel"
	_wrap_center(l)
	l.most = TILE_SIZE.x - 2.0 * UiTokens.GAP_S - (icon_px + UiTokens.GAP_S if icon_px > 0.0 else 0.0)
	return l


func _wrap_center(l: Label) -> void:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = TILE_SIZE.x - 2.0 * UiTokens.GAP_S
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE


## 타일 높이 = 기본 이상, 안 내용(아이콘·이름·상태 — 큰 글자·긴 번역)이 다 들어가는 높이(타일 밖으로 넘쳐 그려지지 않게 — 스테이지 선택 _fit_tile과 같은 꼴)
func _fit_tile(b: Button) -> void:
	if not is_instance_valid(b):
		return
	var box: Control = b.get_node_or_null(^"Box") as Control
	if box == null:
		return
	var need: float = box.get_combined_minimum_size().y + 2.0 * TILE_PAD_Y
	var base: Vector2 = BADGE_SIZE if b.has_meta(&"badge") else TILE_SIZE
	b.custom_minimum_size = Vector2(_tile_width(base.x if _compact else base.x + TILE_WIDER), maxf(base.y, need))


## (그림 다듬기) 타일 너비: 한 줄에 들어가는 만큼 세워 줄 너비를 다 쓴다(기본 이상 — 전에는 오른쪽이 비었다)
func _tile_width(base: float) -> float:
	var room: float = _content.size.x if _content != null else 0.0
	if room < base:
		return base
	var n: float = floorf((room + UiTokens.GAP_M) / (base + UiTokens.GAP_M))
	return floorf((room - UiTokens.GAP_M * (n - 1.0)) / n)


## 오른쪽 열 너비가 바뀌면 모든 타일 · 배지 너비를 다시 맞춘다
func _refit_tiles() -> void:
	for d: Dictionary in [_tiles, _badges]:
		for k: Variant in d.keys():
			_fit_tile(d[k] as Button)


func _on_tile(cosmetic_id: StringName) -> void:
	var b: Button = get_tile(cosmetic_id)
	var st: String = String(b.get_meta(&"tile_state", "")) if b != null else ""
	match st:
		"owned":
			_equip(cosmetic_id)
		"buy":
			open_confirm(cosmetic_id)
		"wearing":
			pass                                          # 이미 입었다 — 아무 일 없음
		_:
			if b != null:
				UiMotion.shake(b, _reduce)                # 못 사는 것·잠긴 것 = 흔들림만(팝업 없음 — REQ-SAFE-904)


func _on_take_off() -> void:
	if _services == null or _services.progression == null:
		return
	var r: Result = _services.progression.unequip_slot(_slot)
	if _blocked(r):
		return
	_after_loadout_change()


func _equip(cosmetic_id: StringName) -> bool:
	var r: Result = _services.progression.equip_cosmetic(cosmetic_id)
	if _blocked(r):
		return false
	var def: CosmeticDefinition = _services.progression.get_cosmetic(cosmetic_id)
	_after_loadout_change(def != null and def.slot == &"accessory" and (def.visual.get("socket") == null or def.visual.get("socket") == "back"))
	return true


## 결과가 막혔으면(읽기 전용·저장 불가 — PS-6) 안내 토스트 · 그 밖 실패는 경고 로그(쓰기 실패 토스트는 SaveManager). 실패면 true
func _blocked(r: Result) -> bool:
	if r == null or r.ok:
		return false
	var code: StringName = r.error.code if r.error != null else &""
	if BLOCKED_CODES.has(code):
		if _ui != null:
			_ui.show_toast(READ_ONLY_TOAST)
	elif _services != null and _services.logger != null and code != &"save_write_failed":
		_services.logger.warn(&"ui", "wardrobe action was refused", {"code": String(code)})
	_shown["last_refusal"] = String(code)
	_rebuild_content()
	return true


func _after_loadout_change(on_back: bool = false) -> void:
	_ensure_preview()                                   # (BUG-0089) 다음 틀 전에 입었어도 반짝(소리의 화면 짝)이 빠지지 않게
	if _rig != null:
		LoadoutResolver.apply(_rig, _services.progression)
		_sparkle()
		_keep_preview_shaders()                         # (BUG-0089 ①) 새로 입은 꾸미기(유리 · 발광 표면 등)의 셰이더 키도 남긴다
	_face_child(on_back)
	_play_sfx(SFX_EQUIP)
	_rebuild_content()


## 입기 반짝(AR — fx_equip_twinkle를 보코 발밑에, 움직임 줄이기 = 멈춘 반짝 하나) — 소리 core.sfx.equip의 짝 그림
func _sparkle() -> void:
	if _pivot == null:
		return
	var fx: Node3D = ProceduralFx.build_for(EQUIP_FX, LowPolyPalette.new(), false, 1.0, _reduce)
	if fx != null:
		_pivot.add_child(fx)
	_shown["sparkles"] = int(_shown.get("sparkles", 0)) + 1


## 남은 조건 첫 줄(WorldMapModel.unlock_line — 월드맵 카드와 같은 문장 · core.unlock.*)
func _unlock_line(st: UnlockStatus) -> Dictionary:
	if st == null or st.unmet.is_empty():
		return {"key": "core.unlock.always", "args": {}, "key_args": PackedStringArray()}
	return WorldMapModel.unlock_line(st.unmet[0], _services.worlds if _services != null else null)


## 보상 전용 꾸미기가 어디서 오는지: 레벨 보상(Core 레벨 표) → "레벨 n이 되면 받아" · 업적 보상 → "「이름」 배지로 받아"(숨은 업적은 이름을 숨김) ·
## 그 밖(월드 보상 등) → "모험을 하다 보면 받아"
func _reward_line(def: CosmeticDefinition) -> Dictionary:
	if _services != null and _services.progression != null:
		var view: ProgressView = _view()
		for a: AchievementDefinition in _services.progression.all_achievements():
			var items: Variant = a.reward.get("items", [])
			if typeof(items) == TYPE_ARRAY and (items as Array).has(String(def.cosmetic_id)):
				if a.hidden and not view.has_achievement(a.achievement_id):
					return {"key": "core.ui.banner.shop_secret_reward", "args": {}, "key_args": PackedStringArray()}
				return {"key": "core.ui.banner.shop_badge_reward", "args": {"name": a.name_key}, "key_args": PackedStringArray(["name"])}
	var lv: int = _services.progression.reward_level_of(def.cosmetic_id) if _services != null and _services.progression != null else 0
	if lv > 0:
		return {"key": "core.ui.banner.shop_level_reward", "args": {"n": lv}, "key_args": PackedStringArray()}
	return {"key": "core.ui.banner.shop_adventure_reward", "args": {}, "key_args": PackedStringArray()}


# ------------------------------------------------------------------------------------------------ 구매 확인(화면 안 상자 — 등록 화면은 character_status 하나)

func open_confirm(cosmetic_id: StringName) -> void:
	close_confirm()
	var def: CosmeticDefinition = _services.progression.get_cosmetic(cosmetic_id) if _services != null else null
	if def == null:
		return
	_confirm_id = cosmetic_id
	_confirm = Control.new()
	_confirm.name = "BuyConfirm"
	UiBuild.full_rect(_confirm)
	_confirm.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm.add_child(UiBuild.dim())
	var card := PanelContainer.new()
	card.name = "Card"
	card.theme_type_variation = &"ModalPanel"
	card.custom_minimum_size = Vector2(minf(CONFIRM_SIZE.x, get_viewport_rect().size.x - 2.0 * UiTokens.GAP_L) if is_inside_tree() \
			else CONFIRM_SIZE.x, 0.0)
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(box)
	var head: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(RoundBadge.with_icon(_texture(UiBuild.cosmetic_picture_path(_services, def)), TILE_ICON_PX, &"sunny", &"line_yellow", PICTURE_IN_BADGE))
	var name_l: Label = UiBuild.label(def.name_key, &"HeadingLabel")
	name_l.name = "Title"
	name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(name_l)
	box.add_child(head)
	var ask: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	ask.alignment = BoxContainer.ALIGNMENT_CENTER
	ask.add_child(_icon(ICON_UI + "coin.svg", 40.0))
	var body: LocText = UiBuild.loc_text("core.dialog.shop_buy.body", {"coins": def.price_coins}, &"BodyLabel")
	body.name = "Body"
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = _short_width(body, minf(CONFIRM_SIZE.x - 3.0 * UiTokens.GAP_XL, 480.0))   # 짧은 글은 글만큼 — 코인 그림이 글 바로 옆에
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ask.add_child(body)
	box.add_child(ask)
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var btn_size := Vector2(UiTokens.DIALOG_BUTTON_W, UiTokens.DIALOG_BUTTON_H)
	_confirm_cancel = UiBuild.button("core.dialog.shop_buy.cancel", &"PrimaryButton", btn_size)
	_confirm_cancel.name = "Cancel"
	UiBuild.set_icon(_confirm_cancel, "back", 40)   # (BUG-0113) 확인 상자의 취소와 같은 그림(하던 곳으로)
	_confirm_cancel.pressed.connect(close_confirm)
	row.add_child(_confirm_cancel)
	_confirm_buy = UiBuild.button("core.dialog.shop_buy.confirm", &"SecondaryButton", btn_size)
	_confirm_buy.name = "Buy"
	UiBuild.set_icon(_confirm_buy, "coin", 40)
	_confirm_buy.pressed.connect(_on_confirm_buy)
	row.add_child(_confirm_buy)
	box.add_child(row)
	_confirm.add_child(UiBuild.centered(card))
	add_child(_confirm)
	_main.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED   # 상자 동안 아래 화면은 초점 없음(Tab이 상자 밖으로 새지 않게)
	_shown["confirm"] = String(cosmetic_id)
	if is_inside_tree():
		_confirm_cancel.grab_focus()                  # 기본 초점 = 안전한 쪽(Enter로 사지 않게 — WF-14 §3)


func close_confirm() -> void:
	var back_to: StringName = _confirm_id
	if is_confirm_open():
		remove_child(_confirm)
		_confirm.queue_free()
	_confirm = null
	_confirm_cancel = null
	_confirm_buy = null
	_confirm_id = &""
	_shown["confirm"] = ""
	if _main != null:
		_main.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	var tile: Button = get_tile(back_to) if back_to != &"" else null
	if tile != null and tile.is_inside_tree():
		tile.grab_focus()


func _on_confirm_buy() -> void:
	var id: StringName = _confirm_id
	if id == &"" or _services == null or _services.progression == null:
		close_confirm()
		return
	var before: int = _coins_shown
	var r: Result = _services.progression.buy_cosmetic(id)
	close_confirm()
	if _blocked(r):
		return
	_count_coins(before, int(r.value))
	_equip(id)
	var tile: Button = get_tile(id)
	if tile != null:
		tile.grab_focus()


## 코인 숫자 줄어듦(600 ms — 움직임 줄이기 = 바로) + core.sfx.coin 한 번(짝 그림 = 숫자가 바뀜)
func _count_coins(from: int, to: int) -> void:
	_play_sfx(SFX_COIN)
	_shown["coins"] = to
	if _coin_tween != null and _coin_tween.is_valid():
		_coin_tween.kill()
	if _reduce or not is_inside_tree():
		_set_coins_text(to)
		return
	_coin_tween = create_tween()
	_coin_tween.tween_method(_set_coins_float, float(from), float(to), COUNT_SEC)


func _set_coins_float(v: float) -> void:
	_set_coins_text(int(roundf(v)))


func _set_coins_text(n: int) -> void:
	_coins_shown = n
	if _coins_label != null:
		_coins_label.text = str(n)


# ------------------------------------------------------------------------------------------------ 업적

func _build_achievements() -> void:
	var view: ProgressView = _view()
	var defs: Array[AchievementDefinition] = _services.progression.all_achievements() if _services != null and _services.progression != null \
			else ([] as Array[AchievementDefinition])
	var earned: int = 0
	for a: AchievementDefinition in defs:
		if view.has_achievement(a.achievement_id):
			earned += 1
	_content.add_child(_line("Count", "core.ui.banner.badge_count", {"n": earned, "total": defs.size()}))
	_detail = PanelContainer.new()
	_detail.name = "Detail"
	_detail.theme_type_variation = &"BubblePanel"
	_detail.visible = false
	var dbox: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	_detail.add_child(dbox)
	_detail_name = UiBuild.label("", &"HeadingLabel")
	_detail_name.name = "Name"
	dbox.add_child(_detail_name)
	_detail_body = UiBuild.loc_text("", {}, &"BodyLabel")
	_detail_body.name = "Body"
	_detail_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dbox.add_child(_detail_body)
	_content.add_child(_detail)
	var grid := HFlowContainer.new()
	grid.name = "Badges"
	grid.add_theme_constant_override(&"h_separation", UiTokens.GAP_M)
	grid.add_theme_constant_override(&"v_separation", UiTokens.GAP_M)
	_content.add_child(grid)
	var states: Dictionary = {}
	for a: AchievementDefinition in defs:
		var st: String = "earned" if view.has_achievement(a.achievement_id) else ("secret" if a.hidden else "not_yet")
		states[String(a.achievement_id)] = st
		grid.add_child(_badge_tile(a, st))
	_shown["badges"] = states


func _badge_tile(a: AchievementDefinition, st: String) -> Control:
	var b: Button = _tile_button("Badge_" + String(a.achievement_id).replace(".", "_"))
	b.set_meta(&"badge", st)
	b.custom_minimum_size = BADGE_SIZE
	var box: VBoxContainer = b.get_node(^"Box")
	if st != "earned":
		b.theme_type_variation = &"LockedButton"
	if st == "secret":
		box.add_child(RoundBadge.with_icon(_texture(ICON_UI + "lock.svg"), BADGE_ICON_PX, &"disabled_bg", &"line", 0.5))
		var q := Label.new()
		q.text = "???"
		q.theme_type_variation = &"HeadingLabel"
		q.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		_wrap_center(q)
		box.add_child(q)
		box.add_child(_tile_text("core.ui.banner.badge_secret", &"CaptionLabel"))
	else:
		var icon: TextureRect = GreyIcon.new() if st == "not_yet" else TextureRect.new()
		icon.texture = _texture(UiBuild.def_icon_path(_services, a.achievement_id, a.icon))
		box.add_child(RoundBadge.with_node(icon, BADGE_ICON_PX, &"sunny" if st == "earned" else &"disabled_bg", &"line_yellow" if st == "earned" else &"line", ICON_IN_BADGE))
		box.add_child(_tile_text(a.name_key, &"BodyLabel"))
		if st == "earned":
			var when: LocText = UiBuild.loc_text("core.ui.banner.badge_earned", {"date": _earned_date(a.achievement_id)}, &"CaptionLabel")
			when.name = "Earned"
			_wrap_center(when)
			box.add_child(when)
		else:
			box.add_child(_tile_text(a.description_key, &"CaptionLabel"))
	b.pressed.connect(_on_badge.bind(a.achievement_id))
	_badges[a.achievement_id] = b
	_fit_tile.call_deferred(b)
	return b


func _on_badge(achievement_id: StringName) -> void:
	var a: AchievementDefinition = _services.progression.get_achievement(achievement_id)
	if a == null or _detail == null:
		return
	var b: Button = get_badge(achievement_id)
	var st: String = String(b.get_meta(&"badge", "")) if b != null else ""
	if st == "secret":
		_detail_name.text = "core.ui.banner.badge_secret"
		_detail_body.set_key("core.ui.banner.badge_secret_hint", {})
	else:
		_detail_name.text = a.name_key
		if st == "earned":
			_detail_body.set_key("core.ui.banner.badge_earned_desc", {"desc": a.description_key, "date": _earned_date(achievement_id)},
					PackedStringArray(["desc"]))
		else:
			_detail_body.set_key(a.description_key, {})
	_detail.visible = true
	_shown["detail"] = String(achievement_id)


func close_detail() -> void:
	var was: String = String(_shown.get("detail", ""))
	if _detail != null and is_instance_valid(_detail):
		_detail.visible = false
	_shown["detail"] = ""
	var b: Button = get_badge(StringName(was)) if not was.is_empty() else null
	if b != null:
		b.grab_focus()


## 얻은 날(저장 achievements[id].unlocked_at — 읽기만) → "2026.12.13"(숫자만 — 두 언어 같은 꼴). 없으면 ""
func _earned_date(achievement_id: StringName) -> String:
	var at: int = _view().get_achievement_unlocked_at(achievement_id)
	if at <= 0:
		return ""
	var d: Dictionary = Time.get_date_dict_from_unix_time(at)
	return "%04d.%02d.%02d" % [int(d["year"]), int(d["month"]), int(d["day"])]


# ------------------------------------------------------------------------------------------------ 모음

func _build_collection() -> void:
	var view: ProgressView = _view()
	var gems: Dictionary = {}
	var bells: Dictionary = {}
	if _services == null or _services.worlds == null:
		return
	for w: RegisteredWorld in _services.worlds.list_worlds():
		var wid: StringName = w.module_id
		var section_card := PanelContainer.new()
		section_card.name = "World_" + String(wid)
		section_card.theme_type_variation = &"SlimPanel"
		var section: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
		section_card.add_child(section)
		var head_row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
		var picture: Texture2D = UiBuild.world_icon(_services, wid, 48.0)
		if picture != null:
			head_row.add_child(RoundBadge.with_icon(picture, 48.0, &"paper", &"line", 0.86))
		var head: Label = UiBuild.label(w.manifest.display_name if w.manifest != null else String(wid), &"MessageLabel")
		head.name = "Name"
		head.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		head_row.add_child(head)
		section.add_child(head_row)
		var got: int = 0
		var total: int = 0
		var cells := HFlowContainer.new()
		cells.name = "Gems"
		cells.add_theme_constant_override(&"h_separation", UiTokens.GAP_M)
		cells.add_theme_constant_override(&"v_separation", UiTokens.GAP_M)
		var stages: Array[StageDefinition] = _services.worlds.list_stages(wid)
		for i: int in range(stages.size()):
			var st: StageDefinition = stages[i]
			var n: int = gem_count(st)
			if n <= 0:
				continue
			var have: int = mini(n, _list_size(view.get_stage_record(st.stage_id).get("gems_collected", null)))
			got += have
			total += n
			cells.add_child(_gem_cell(wid, st.stage_id, i + 1, have, n))
		var gem_line: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
		gem_line.name = "GemLine"
		gem_line.add_child(_icon(ICON_UI + "gem.svg", 32.0))
		if total > 0:
			gem_line.add_child(UiBuild.loc_text("core.ui.banner.collection_gems", {"n": got, "total": total}, &"BodyLabel"))
		else:
			gem_line.add_child(UiBuild.loc_text("core.ui.banner.collection_no_gems", {}, &"BodyLabel"))
		section.add_child(gem_line)
		if total > 0:
			section.add_child(cells)
		else:
			cells.free()
		gems[String(wid)] = [got, total]
		var bell_list: Array[Dictionary] = _services.progression.hub_collectibles(wid) if _services.progression != null \
				else ([] as Array[Dictionary])
		var found: int = 0
		for c: Dictionary in bell_list:
			if bool(c.get("collected", false)):
				found += 1
		if not bell_list.is_empty():
			var bell_row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
			bell_row.name = "Bells"
			bell_row.add_child(_icon(ICON_UI + "bell.svg", 32.0))
			bell_row.add_child(UiBuild.loc_text("core.ui.banner.collection_bells", {"n": found, "total": bell_list.size()}, &"BodyLabel"))
			var dots := BellDots.new()
			dots.name = "Dots"
			dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dots.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			dots.set_counts(found, bell_list.size())
			bell_row.add_child(dots)
			section.add_child(bell_row)
		bells[String(wid)] = [found, bell_list.size()]
		_content.add_child(section_card)
	_shown["gems"] = gems
	_shown["bells"] = bells


static func _list_size(v: Variant) -> int:
	if typeof(v) == TYPE_ARRAY:
		return (v as Array).size()
	if typeof(v) == TYPE_PACKED_STRING_ARRAY:
		return (v as PackedStringArray).size()
	return 0


## 그 스테이지 보드의 보석 엔티티 수(type gem — StageEvaluator가 gems_collected로 세는 것과 같은 엔티티)
static func gem_count(stage: StageDefinition) -> int:
	if stage == null:
		return 0
	var n: int = 0
	var ents: Variant = stage.to_dict().get("entities", [])
	if typeof(ents) != TYPE_ARRAY:
		return 0
	for e: Variant in (ents as Array):
		if typeof(e) == TYPE_DICTIONARY and String((e as Dictionary).get("type", "")) == "gem":
			n += 1
	return n


func _gem_cell(world_id: StringName, stage_id: StringName, index: int, have: int, total: int) -> Button:
	var b: Button = UiBuild.button("", &"SecondaryButton", GEM_CELL_SIZE)
	b.name = "Gem_" + String(stage_id).replace(".", "_")
	b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	b.text = "%d · %d/%d" % [index, have, total]
	_set_icon_path(b, ICON_UI + "gem.svg", 32)
	b.pressed.connect(_on_gem_cell.bind(world_id))
	_gem_cells[stage_id] = b
	return b


## 보석 칸 = 그 섬 스테이지 선택으로(WF-12 "스테이지 선택 경유" — push, 흐름 요청은 스테이지 선택·미션 패널 몫)
func _on_gem_cell(world_id: StringName) -> void:
	if _ui != null:
		_ui.push(&"stage_select", {"world_id": world_id})


# ================================================================================================ 작은 도우미

func _summary() -> Dictionary:
	if _services == null or _services.progression == null:
		return {}
	return _services.progression.get_profile_summary()


func _coins_now() -> int:
	return int(_summary().get("coins", 0))


func _view() -> ProgressView:
	return _services.save.get_progress_view() if _services != null and _services.save != null else ProgressView.new()


## 다음 레벨까지: {ratio: 이번 레벨 안 진행(0~1), next: 남은 XP(최대 레벨 = 0)} — ProgressionService.level_progress(P6-I0 CR-CS-4)
func _level_progress(_xp_total: int, _level: int) -> Dictionary:
	if _services == null or _services.progression == null:
		return {"ratio": 0.0, "next": 0}
	var p: Dictionary = _services.progression.level_progress()
	return {"ratio": float(p.get("ratio", 0.0)), "next": int(p.get("remaining", 0))}


func _play_sfx(ref: StringName) -> void:
	(_shown["sfx"] as Array).append(String(ref))
	if _audio != null:
		_audio.play_sfx(ref)
	elif _ui != null:
		_ui.request_sfx(ref)


func _line(node_name: String, key: String, args: Dictionary) -> LocText:
	var l: LocText = UiBuild.loc_text(key, args, &"BodyLabel")
	l.name = node_name
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _number_label(variation: StringName) -> Label:
	var l := Label.new()
	l.theme_type_variation = variation
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func _texture(path: String) -> Texture2D:
	return load(path) as Texture2D if not path.is_empty() and ResourceLoader.exists(path) else null


## 한 줄에 들어가면 그 글 폭(이 화면 테마 글꼴), 아니면 most
func _short_width(l: Label, most: float) -> float:
	var words: String = tr(l.text) if l.auto_translate_mode != Node.AUTO_TRANSLATE_MODE_DISABLED else l.text
	var f: Font = get_theme_font(&"font", l.theme_type_variation)
	var px: int = get_theme_font_size(&"font_size", l.theme_type_variation)
	return minf(most, ceilf(f.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, px).x) + 10.0) if f != null else most


func _icon(path: String, px: float) -> TextureRect:
	var t := TextureRect.new()
	_icon_into(t, path, px)
	return t


func _icon_into(t: TextureRect, path: String, px: float) -> void:
	t.texture = load(path) as Texture2D if not path.is_empty() and ResourceLoader.exists(path) else null
	t.custom_minimum_size = Vector2(px, px)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _set_icon_path(b: Button, path: String, max_width: int) -> void:
	if not ResourceLoader.exists(path):
		return
	b.icon = load(path) as Texture2D
	b.add_theme_constant_override("icon_max_width", max_width)


func _on_preview_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.button_index == MOUSE_BUTTON_LEFT:
		_dragging = mb.pressed
		_hold = DRAG_REST_SEC
		_hold_yaw = _pivot.rotation.y if _pivot != null else FRONT_YAW
		return
	var mm := event as InputEventMouseMotion
	if mm != null and _dragging and _pivot != null:
		_pivot.rotation.y = wrapf(_pivot.rotation.y + mm.relative.x * DRAG_RAD_PER_PX, -PI, PI)


func _on_back() -> void:
	if not handle_back() and _ui != null:
		_ui.pop()


func _on_layout_mode_changed(mode: UIManager.LayoutMode) -> void:
	_compact = mode == UIManager.LayoutMode.COMPACT
	_refit_tiles.call_deferred()
	var size_now: Vector2 = PREVIEW_COMPACT if _compact else PREVIEW_REGULAR
	if _preview_panel != null:
		_preview_panel.custom_minimum_size = Vector2(size_now.x, 0.0)
	var margin: MarginContainer = get_node_or_null(^"Margin") as MarginContainer
	if margin != null:
		var m: int = UiTokens.GAP_L if _compact else UiTokens.GAP_XL
		for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
			margin.add_theme_constant_override(side, m)
