class_name UIManager
extends CanvasLayer
## Main/UIRoot(CanvasLayer 10)의 스크립트(ARCHITECTURE §5.15, P1) — 화면 스택·모달·토스트·UI 배율(D-036)·레이아웃 모드.
## 화면 ID → 씬 경로 = UI_UX_SPEC §2.1(아래 SCREENS·MODALS — 지금 있는 화면만(P3: + coding_editor). 없는 ID = null + WARN).
## 스택 규칙(UI_UX_SPEC §2.3): replace = 주 흐름(SceneManager만), push = 되돌아올 화면(설정), 모달은 OverlayRoot(CanvasLayer 50) —
##   모달이 떠 있을 때 push한 화면은 모달 위(OverlayRoot)에 쌓는다(일시정지 → 설정). 아래 항목은 숨긴다(가려진 화면은 그리지 않음).
## 겹침 상태(§5.14.2 GM-7·T15): GameManager.overlay_changed를 직접 구독(중계되지 않는 신호 — EV-1) — PAUSED → 일시정지 메뉴 열기·닫기,
##   SETTINGS → 설정 push·제거. 트리 일시정지 적용은 Main만 한다(R-18).
## **포커스 링(P6-F1 BUG-0074)**: 호스트 아래로 들어온 Slider(엔진이 focus 상자를 그리지 않음)에 FocusRing을 붙인다(_on_node_added). **마우스 올림(P8-M BUG-0119)**: 같은 길로 모든 단추에 HoverGrow(그림만 1.03배) · 모든 라벨에 한글 띄어쓰기 줄바꿈(D-193 검토).
## 알림: EventManager.toast_requested·save_failed → 토스트 큐(동시 1개, 2.5 s — 저장 실패는 10 s). 구독은 메서드 Callable만(D44-6).
## 글자 크기(P3-V): settings accessibility.text_size(normal·large ×1.2 — UI_UX_SPEC §7.4·§8) → ThemeFactory.build(ThemeOptions)로 새 테마를
##   만들어 세 호스트에 바꿔 건다(§7.8 "접근성 설정이 바뀌면 새 Theme으로 교체"). theme_changed 신호로 화면이 다시 배치한다.
## **고대비(P6-AX — UI_UX_SPEC §7.1 고대비 토큰 값 · Q-PB-11)**: settings accessibility.high_contrast도 같은 길 — ThemeOptions.for_settings(글자 크기,
##   고대비)로 굽고 세 호스트(2D — 화면·모달·토스트)에만 건다. **3D 장면(허브·퍼즐 보드·하늘)·퍼즐 안개는 바꾸지 않는다**(이 관리자는 2D 호스트 밖을
##   건드리지 않는다 — 안개는 학습 장치). 직접 그리는 화면은 테마 색 묶음 `BokoPalette`(UiTokens.PALETTE_TYPE)를 읽는다(ThemeFactory 머리말).
## 화면 계약: 루트 Control에 `setup(services, args)`(트리에 붙이기 **전** — §4.3), 선택 `bind_ui(ui)`·`handle_back() -> bool`·`teardown()` ·
##   (P6-F1) `has_blocking_overlay() -> bool`(화면이 자식으로 띄운 겹창이 떠 있나 — is_overlay_open).
## **P6(P6-CS 1b)**: + 화면 `character_status`(UI_UX_SPEC §2.1 · WF-12 — push, args {tab}) — 등록은 이 하나만(LG·PC 화면 줄은 I0).
##   **업적 알림 대기열**(UI_UX_SPEC §6.14 · WF-14 §2 — 🏅 배지 아이콘 + "새 배지! {이름}"): events.achievement_unlocked → 토스트 큐(같은 큐 — 동시 1개).
##   보상 화면이 카드로 보일 업적(같은 평가의 events.reward_granted — StageOutcomeService가 reward_granted를 **먼저** 보낸다)은 토스트를 건너뛴다(§6.12
##   "업적·꾸미기 카드가 있으면 토스트 생략"). **모달 · 겹창(새 블록 카드 · 코치 · 컷신 …)이 맨 위에 떠 있는 동안 보통 토스트는 미뤘다가 닫히면 띄운다**(D-193 검토 —
##   떠 있던 업적 토스트도 거둬 맨 앞으로). 중요한 것(저장 실패 · 되돌리기 — _is_important)만 그 위에도 바로, 단추를 덮지 않는 자리에. 업적 소리는 AudioManager가 같은 사건으로 낸다(CR-SN-1 — 여기서 다시 내지 않는다).
##   **sfx_requested**(CR-SN-1): AudioManager를 모르는 화면(월드맵·보코 상태)이 짝 그림과 함께 내는 효과음 요청 — 셸(App)이 AudioManager.play_sfx에
##   잇는다(audio_preview_requested와 같은 길, 변경 요청 CR-CS-3 → I0).
##   **Backspace ≠ 뒤로(모달 — Q-PB-13)**: Backspace도 `ui_back`이지만(ADR-0026) 맨 위가 모달이면 Backspace로 온 뒤로는 버린다(편집기에서 블록을 지우던
##   손이 보상 모달을 닫지 않게 — D-107 참고 줄). Esc는 그대로 뒤로. 화면 안 대화 상자(보코 상태 구매 확인)는 is_backspace_back()으로 같은 규칙.
enum LayoutMode { REGULAR, COMPACT }
signal screen_changed(top_screen_id: StringName)
signal layout_mode_changed(mode: LayoutMode)
signal ui_scale_changed(scale: float)
signal theme_changed(theme: Theme)
signal back_unhandled()   # 뒤로 규칙 끝까지 처리할 것이 없음 — SceneManager가 콘텐츠(시험 씬 등)의 handle_back()으로 넘긴다
## 음량 미리 듣기(WF-11 §1 "즉시 반영" — 수정 라운드 B-03): 설정 화면이 손잡이를 움직이는 즉시 보낸다(저장은 화면이 500 ms 디바운스).
## App이 AudioManager.preview_volume에 잇는다(화면은 AudioManager를 모른다).
signal audio_preview_requested(key: StringName, value: float)
## (P6-CS — CR-SN-1) 화면 짝이 있는 효과음 요청(레벨 업·새 섬·입기·코인 — AudioManager를 모르는 화면이 request_sfx로). App이 AudioManager.play_sfx에 잇는다
signal sfx_requested(ref: StringName)

## **P4(P4-U 단계 3 — PHASE4_STEP3_BRIEF §3.2)**: 새 화면 10종을 단계 0 스텁 경로 그대로 올렸다(PHASE4_NOTES_S §3 표 — 화면 ID·args 불변).
##   레이어(UI_UX_SPEC §2.1): S(화면) = world_map · stage_select · first_run · **explore_hud**(H — 허브 HUD. HUB 진입 = `replace(&"explore_hud",
##   {world_id})`: 스택을 비우고 HUD 하나 — ARCHITECTURE §5.14.3 HUB 행 "clear() + HUD"와 같은 결과. 그 위에 일시정지 모달·설정 push가 쌓인다),
##   O(모달 — OverlayRoot) = mission_panel · reward · dialogue · cutscene · coach · new_block_card. 내용은 각 소유자(H·R) — 이 표는 경로만.
## **P5(P5-E1)**: + 모달 `ending`(UI_UX_SPEC §2.1 #21 — 끝 화면, 허브가 월드 완료 흐름 끝에 탐험 HUD를 거쳐 연다 · args {world_id}).
const SCREENS: Dictionary = {
	&"boot": "res://presentation/menus/boot/boot_splash.tscn",
	&"main_menu": "res://presentation/menus/main_menu/main_menu_screen.tscn",
	&"settings": "res://presentation/menus/settings/settings_screen.tscn",
	&"boot_error": "res://presentation/menus/boot/boot_error_screen.tscn",
	&"coding_editor": "res://presentation/editor/coding_editor_screen.tscn",   # P3 — UI_UX_SPEC §2.1 #4(퍼즐 화면, args {session})
	&"world_map": "res://presentation/menus/world_map/world_map_screen.tscn",          # P4 #2 WF-03 · args {}
	&"stage_select": "res://presentation/menus/stage_select/stage_select_screen.tscn", # P4 #3 WF-05 · args {world_id} — push
	&"first_run": "res://presentation/menus/first_run/first_run_screen.tscn",          # P4 #12 WF-01 · args {} — 메인 메뉴 위 push(SceneManager)
	&"profile_select": "res://presentation/menus/profile/profile_select_screen.tscn",  # 0.6.0 ADR-0031 · args {at_start} — 메인 메뉴 위 push(「누가 놀까?」)
	&"explore_hud": "res://presentation/hud/explore_hud.tscn",                         # P4 #14 WF-04(H) · args {world_id} — P4-H
	&"character_status": "res://presentation/menus/character_status/character_status_screen.tscn",   # P6 WF-12 · args {tab} — push(P6-CS)
	&"learning_guide": "res://presentation/menus/learning_guide/learning_guide_screen.tscn",   # P6 #10 WF-13 · args {tab, stage_id} — push(P6-LG · 등록 P6-I0)
	&"parent_corner": "res://presentation/menus/parent/parent_corner_screen.tscn",             # P6 #17 WF-11 §2 · args {} — push(P6-PC · 등록 P6-I0)
	&"update": "res://presentation/menus/update/update_screen.tscn",           # 0.6.0 ADR-0033 · args {gate_passed} — 메인 메뉴 · 보호자 공간 위 push
	&"studio": "res://presentation/studio/studio_list_screen.tscn",            # 0.4.0 ST-1 · args {studio_id, open} — Route STUDIO
	&"studio_editor": "res://presentation/studio/studio_editor_screen.tscn",   # 0.4.0 ST-2 ~ 4 · args {} — 목록 위 push(StudioService.current)
}
const MODALS: Dictionary = {
	&"studio_name": "res://presentation/studio/studio_name_card.tscn",         # 0.4.0 ST-6 · args {} — 풀어 보기 성공 뒤
	&"studio_result": "res://presentation/studio/studio_result_card.tscn",     # 0.4.0 · args {} — 완성한 스테이지를 해 본 뒤
	&"pause": "res://presentation/menus/pause/pause_menu.tscn",
	&"notice": "res://presentation/ui/overlays/notice_dialog.tscn",
	&"confirm": "res://presentation/ui/overlays/confirm_dialog.tscn",
	&"mission_panel": "res://presentation/hud/mission_panel.tscn",            # P4 #5 WF-07 · args {offer, mode, stage_id} — P4-R
	&"reward": "res://presentation/menus/reward/reward_screen.tscn",           # P4 #7 WF-09 · args {stage_id} — P4-R
	&"dialogue": "res://presentation/hud/dialogue_box.tscn",                   # P4 #15 WF-04 · args {npc_id, line_keys, mission_id} — P4-H
	&"cutscene": "res://presentation/hud/cutscene_overlay.tscn",               # P4 #20 WF-01 §3 · args {world_id, script_id, context} — P4-H
	# 코치 마크·새 블록 카드는 퍼즐 화면이 자식 오버레이로 띄운다(P4-R N-R05) — 여기 등록은 열거(UX-A 순회·누수 시험)용(Queen CR-R4)
	&"coach": "res://presentation/ui/overlays/coach_overlay.tscn",             # P4 #16 WF-08 · args {stage_id} — P4-R
	&"new_block_card": "res://presentation/editor/new_block_card.tscn",        # P4 #16 WF-08 · args {block_id, stage_id} — P4-R
	&"ending": "res://presentation/menus/ending/ending_screen.tscn",           # P5 #21 §2.4 월드 완료 흐름 · args {world_id} — P5-E1
	&"break_reminder": "res://presentation/ui/overlays/break_reminder.tscn",   # P6 #18 WF-14 §5 · args {minutes} — P6-PC(등록 P6-I0 — 시계 = BreakReminderClock)
}
## 되돌리기 토스트(WF-11 §1 — 언어를 바꾸면 5초 동안 「↶ 되돌리기」, UI_UX_SPEC §9.2-5)
const UNDO_TOAST_SEC: float = 5.0
const TOAST_SCENE: String = "res://presentation/ui/overlays/toast.tscn"
## (P6-CS) 업적 알림 문장(토스트 범주 24/52자 — {name} = 업적 이름 키) · 그 토스트 종류 · 보상 모달 ID(업적 토스트를 미루는 동안)
const ACHIEVEMENT_TOAST_KEY: String = "core.ui.toast.achievement"
const TOAST_KIND_ACHIEVEMENT: StringName = &"achievement"
## 모달 위에도 바로 보여야 하는 알림(저장 · 지우기 실패). 되돌리기(action)와 오래 띄우는 것(TOAST_LONG_SEC)도 중요하다
const IMPORTANT_TOASTS: Array[String] = ["core.ui.toast.save_failed", "core.ui.toast.cannot_save_now", "core.ui.toast.erase_failed"]
const TOAST_FRESH_MSEC: int = 600             # 뜬 지 이보다 짧은데 모달이 열리면 아직 못 읽었다 — 닫힌 뒤 다시(더 오래 떴으면 그만)
const TOAST_CHECK_SEC: float = 0.15           # 화면이 스스로 띄운 겹창(새 블록 카드 등)을 살피는 틈
const REWARD_MODAL: StringName = &"reward"
const BASE_SIZE := Vector2(1920.0, 1080.0)       # D-017 기준 해상도
const REGULAR_MIN := Vector2(1760.0, 900.0)      # UI_UX_SPEC §4.2-5
const SCALE_MIN: float = 1.0                     # D-036 하한
const SCALE_MAX: float = 1.5
const RESCALE_DEBOUNCE_SEC: float = 0.1

var _services: AppServices = null
var _input: InputManager = null
var _overlay_root: CanvasLayer = null
var _theme: Theme = null
var _text_size: String = "normal"
var _high_contrast: bool = false
var _screen_host: Control = null
var _overlay_host: Control = null
var _toast_host: Control = null
var _stack: Array[Dictionary] = []        # {id: StringName, node: Control, modal: bool, ctx: int}
var _toasts: Array[Dictionary] = []       # {key, args, seconds, action_key, action, (P6) kind, icon, key_args}
var _content_provider: Callable = Callable()   # SceneManager가 건다(set_content_provider) — 지금 콘텐츠 루트(허브 등)
var _toast_node: Control = null
var _toast_item: Dictionary = {}          # (P6-CS) 지금 보이는 토스트의 큐 항목(모달이 열리면 거둬 다시 넣는다)
var _toast_since: int = 0                 # 그 토스트가 뜬 때(msec)
var _toast_check: float = 0.0
var _reward_badges: Dictionary = {}       # (P6-CS) 보상 화면이 카드로 보일 업적 id → true(그 업적 알림 토스트 건너뜀 — 한 번 쓰면 지운다)
var _back_key_frame: int = -1             # (P6-CS — Q-PB-13) 이 프레임의 ui_back이 Backspace에서 왔는가(그 프레임 번호, 아니면 −1)
var _scale: float = 1.0
var _mode: LayoutMode = LayoutMode.REGULAR
var _original_scale: float = -1.0
var _rescale_timer: Timer = null
## 시험·개발 보조(SceneManager.transition_time_scale과 같은 종류): 0이 아니면 배율·레이아웃 모드를 이 창 크기로 계산한다.
## headless 창은 엔진이 크기를 되돌려(실측 720×450 → 1280×720 고정) 1920×1080 창을 흉내 낼 수 없다 — IT-SL-02(B-12)가 쓴다.
var window_size_override: Vector2i = Vector2i.ZERO


func setup(services: AppServices, input: InputManager, overlay_root: CanvasLayer) -> void:
	_services = services
	_input = input
	_overlay_root = overlay_root
	_text_size = _read_text_size()
	_high_contrast = _read_high_contrast()
	_theme = ThemeFactory.build(get_theme_options())
	_screen_host = _make_host("ScreenHost", self)
	_overlay_host = _make_host("ModalHost", overlay_root)
	_toast_host = _make_host("ToastHost", overlay_root)
	if _input != null and not _input.action_triggered.is_connected(_on_action):
		_input.action_triggered.connect(_on_action)
	services.game.overlay_changed.connect(_on_overlay_changed)
	services.events.toast_requested.connect(_on_toast_requested)
	services.events.save_failed.connect(_on_save_failed)
	services.events.settings_changed.connect(_on_settings_changed)
	services.events.reward_granted.connect(_on_reward_granted)
	services.events.achievement_unlocked.connect(_on_achievement_unlocked)
	_rescale_timer = Timer.new()
	_rescale_timer.one_shot = true
	_rescale_timer.wait_time = RESCALE_DEBOUNCE_SEC
	_rescale_timer.timeout.connect(recompute_scale)
	add_child(_rescale_timer)
	var w: Window = get_window()
	if w != null:
		_original_scale = w.content_scale_factor
		w.size_changed.connect(_on_window_resized)
	if is_inside_tree() and not get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.connect(_on_node_added)   # (P6-F1 BUG-0074) 호스트 아래 Slider에 포커스 링(FocusRing)
	recompute_scale()


func get_theme() -> Theme:
	return _theme


## 지금 글자 크기("normal" | "large")
func get_text_size() -> String:
	return _text_size


## 지금 고대비인가(설정 accessibility.high_contrast — §7.1)
func is_high_contrast() -> bool:
	return _high_contrast


## 지금 테마를 만든 선택(글자 크기 · 고대비) — 직접 그리는 화면이 색을 고를 때(ThemeOptions.color)
func get_theme_options() -> ThemeOptions:
	return ThemeOptions.for_settings(_text_size, _high_contrast)


## 글자 크기 테마 교체(설정 accessibility.text_size가 바뀌었을 때 — 시험은 직접 부를 수 있다). 같은 값이면 아무것도 하지 않는다
func apply_text_size(text_size: String) -> void:
	_apply_theme("large" if text_size == "large" else "normal", _high_contrast)


## (P6-AX) 고대비 테마 교체(설정 accessibility.high_contrast가 바뀌었을 때 — 시험은 직접 부를 수 있다). 같은 값이면 아무것도 하지 않는다
func apply_high_contrast(on: bool) -> void:
	_apply_theme(_text_size, on)


func _apply_theme(text_size: String, high_contrast: bool) -> void:
	if text_size == _text_size and high_contrast == _high_contrast and _theme != null:
		return
	_text_size = text_size
	_high_contrast = high_contrast
	_theme = ThemeFactory.build(get_theme_options())
	for host: Control in [_screen_host, _overlay_host, _toast_host]:
		if host != null:
			host.theme = _theme
	theme_changed.emit(_theme)


## 스택을 비우고 하나 — 주 흐름(SceneManager만 부른다)
func replace(screen_id: StringName, args: Dictionary = {}) -> Control:
	_remove_from(0)
	_apply_theme(_normalized_text_size(), _read_high_contrast())   # 설정 불러오기(부팅) 뒤 첫 주 화면에서 저장된 글자 크기·고대비를 따라간다(같으면 아무것도 안 함)
	var node: Control = _instance(screen_id, SCREENS, args)
	if node == null:
		return null
	_screen_host.add_child(node)
	_stack.append({"id": screen_id, "node": node, "modal": false, "ctx": 0})
	_emit_top()
	return node


## 되돌아올 화면(설정·…). 모달이 떠 있으면 모달 위(OverlayRoot)에 쌓는다.
func push(screen_id: StringName, args: Dictionary = {}) -> Control:
	var node: Control = _instance(screen_id, SCREENS, args)
	if node == null:
		return null
	var over_modal: bool = _has_modal()
	_hide_top()
	(_overlay_host if over_modal else _screen_host).add_child(node)
	_stack.append({"id": screen_id, "node": node, "modal": false, "ctx": 0})
	_emit_top()
	return node


## 맨 위 push 화면 하나를 닫는다(바탕 화면은 남긴다).
func pop() -> void:
	if _stack.size() <= 1 or bool(_stack[_stack.size() - 1]["modal"]):
		return
	_remove_from(_stack.size() - 1)
	_emit_top()


## 한 번에 하나(+ 확인 상자 1 — UI_UX_SPEC §2.3-2). InputManager에 UI_MODAL을 push한다.
## (P6-F1 BUG-0075 — R-β RB-01) 열 때 아래 화면의 키보드 초점 주인을 그 모달 항목에 적어 두고(모달이 _ready에서 초점을 가져가기 **전**),
##   모달이 닫히면(_remove_from) 돌려준다 — push/pop의 CD-P6-02(_hide_top · _restore_focus)와 같은 꼴. 그 사이 다른 것이 초점을 잡았으면(연 쪽이 스스로
##   돌려줌 등) 덮어쓰지 않는다. 전에는 끝내기·기본값 확인 상자 「그만두기」 · 쉬어 가기 「계속하기」 뒤 초점이 없어 Tab이 아무 데도 가지 않았다.
func open_modal(screen_id: StringName, args: Dictionary = {}) -> Control:
	var node: Control = _instance(screen_id, MODALS, args)
	if node == null:
		return null
	var below: Control = _focus_owner()
	_overlay_host.add_child(node)
	var ctx: int = _input.push_context(InputManager.Context.UI_MODAL, node) if _input != null else 0
	var entry: Dictionary = {"id": screen_id, "node": node, "modal": true, "ctx": ctx}
	if below != null and not node.is_ancestor_of(below):
		entry["below_focus"] = weakref(below)
	_stack.append(entry)
	_card_in(node)
	_hold_toast()
	_emit_top()
	return node


## (그림 다듬기) 모달 카드(테마 ModalPanel)가 살짝 작은 데서 제 크기로 열린다 — 카드가 스스로 움직이는 화면(쉬어 가기 = scale)은 건드리지 않는다
func _card_in(modal: Control) -> void:
	for n: Node in modal.find_children("*", "PanelContainer", true, false):
		var card := n as PanelContainer
		if card.theme_type_variation == &"ModalPanel":
			if card.scale == Vector2.ONE and card.is_visible_in_tree():
				UiMotion.card_in(card, _read_reduce_motion())
			return


## 맨 위 모달(screen_id를 주면 그 모달)과 그 위에 쌓인 것을 닫는다.
func close_modal(screen_id: StringName = &"") -> void:
	for i: int in range(_stack.size() - 1, -1, -1):
		var e: Dictionary = _stack[i]
		if bool(e["modal"]) and (screen_id == &"" or StringName(e["id"]) == screen_id):
			_remove_from(i)
			_emit_top()
			return


## 토스트 큐 — 동시 1개, 기본 2.5 s(UI_UX_SPEC §2.3-4).
func show_toast(key: String, args: Dictionary = {}, seconds: float = UiTokens.TOAST_SEC) -> void:
	if key.is_empty():
		return
	_toasts.append({"key": key, "args": args.duplicate(true), "seconds": seconds, "action_key": "", "action": Callable()})
	if _toast_node == null:
		_show_next_toast()


## (P4 — WF-11 §1·UI_UX_SPEC §9.2-5) 누를 것이 하나 있는 토스트: 글 + 「action_key」 버튼(≥ 64). 누르면 action을 한 번 부르고 토스트를 닫는다.
## 같은 큐(동시 1개). 기다리던 다른 토스트보다 **먼저** 띄운다 — 되돌리기는 바로 그때 보여야 뜻이 있다(지금 떠 있는 토스트는 닫는다).
func show_action_toast(key: String, args: Dictionary, action_key: String, action: Callable, seconds: float = UNDO_TOAST_SEC) -> void:
	if key.is_empty():
		return
	_toasts.push_front({"key": key, "args": args.duplicate(true), "seconds": seconds, "action_key": action_key, "action": action})
	if _toast_node != null and is_instance_valid(_toast_node):
		_toast_node.queue_free()   # tree_exited → _on_toast_gone → 다음(= 이 토스트)
	else:
		_show_next_toast()


## (P6-CS) 업적 알림 토스트(🏅 배지 아이콘 + "새 배지! {이름}") — 같은 큐. 보상 모달이 떠 있으면 닫힐 때까지 기다린다(_show_next_toast)
func show_achievement_toast(achievement_id: StringName) -> void:
	var def: AchievementDefinition = _services.progression.get_achievement(achievement_id) \
			if _services != null and _services.progression != null else null
	if def == null:
		_warn("achievement toast for an unknown achievement", {"achievement_id": String(achievement_id)})
		return
	_toasts.append({"key": ACHIEVEMENT_TOAST_KEY, "args": {"name": def.name_key}, "seconds": UiTokens.TOAST_SEC, "action_key": "",
			"action": Callable(), "kind": TOAST_KIND_ACHIEVEMENT, "icon": UiBuild.def_icon_path(_services, achievement_id, def.icon), "key_args": PackedStringArray(["name"]),
			"id": String(achievement_id)})
	if _toast_node == null:
		_show_next_toast()


## (P6-CS — CR-SN-1) 화면 짝이 있는 효과음 요청(AudioManager를 모르는 화면용 — sfx_requested)
func request_sfx(ref: StringName) -> void:
	if ref != &"":
		sfx_requested.emit(ref)


## (P6-F1 BUG-0076 — R-β RB-02·RB-03) 겹창이 떠 있나: 스택의 모달(MODALS — 보상·대화·미션 패널·컷신·일시정지·확인 상자…) **또는 스택 밖 겹창** —
##   보이는 스택 화면이 화면 계약 선택 메서드 `has_blocking_overlay() -> bool`로 알린다(퍼즐 화면 = 자식 오버레이인 새 블록 카드·코치 말풍선 ·
##   탐험 HUD = 허브가 UIManager 없이 직접 그린 대화·컷신 · 보코 상태 = 화면 안 사기 확인 상자). UIManager는 화면 종류를 모른다(이름 없는 묻기 — 층 규칙).
##   쉬어 가기 시계(BreakReminderClock)가 "다른 모달이 떠 있으면 닫힐 때까지 미룸"(UI_UX_SPEC 2.1절 `break_reminder` 행)을 이것으로 본다.
func is_overlay_open() -> bool:
	for e: Dictionary in _stack:
		if bool(e["modal"]):
			return true
		var node: Control = e["node"]
		if is_instance_valid(node) and node.is_visible_in_tree() and node.has_method(&"has_blocking_overlay") \
				and bool(node.call(&"has_blocking_overlay")):
			return true
	return false


## (P6-CS) 스택에서 그 ID의 화면·모달 노드(위에서부터 첫 것 — 없으면 null). 보상 화면 🎬이 아래 퍼즐 화면(start_replay)을 찾을 때
func get_screen(screen_id: StringName) -> Control:
	var i: int = _index_of(screen_id)
	if i < 0:
		return null
	var node: Control = _stack[i]["node"]
	return node if is_instance_valid(node) else null


## (P6-CS — Q-PB-13) 지금 처리 중인 뒤로(ui_back)가 Backspace에서 왔는가 — 화면 안 대화 상자(보코 상태 구매 확인 등)가 Backspace로 닫히지 않게 본다
func is_backspace_back() -> bool:
	return _back_key_frame == Engine.get_process_frames()


## 지금 보이는 토스트 노드(시험·진단 — 없으면 null)
func get_toast_node() -> Control:
	return _toast_node if _toast_node != null and is_instance_valid(_toast_node) else null


## (P4) 지금 콘텐츠 루트를 알려 줄 함수 — SceneManager가 setup에서 한 번 건다(`func() -> Node` — SceneManager.get_current_content).
## 일시정지 메뉴 「🏠 시작 지점으로」(WF-10 허브)가 콘텐츠의 respawn()을 부를 때 쓴다. 걸리지 않았으면 get_current_content() = null →
## 그 항목은 보이지 않는다(목적지 없음 = 숨김, D-061 규칙과 같은 생각).
func set_content_provider(provider: Callable) -> void:
	_content_provider = provider


func get_current_content() -> Node:
	if not _content_provider.is_valid():
		return null
	var v: Variant = _content_provider.call()
	return v as Node if v is Node and is_instance_valid(v) else null


## 뒤로 규칙(UI_UX_SPEC §2.3-3): 맨 위 모달 → push 화면 → 바탕 화면의 handle_back(). 처리했으면 true.
func back() -> bool:
	if _stack.is_empty():
		return false
	var top: Dictionary = _stack[_stack.size() - 1]
	var node: Control = top["node"]
	if node.has_method("handle_back") and bool(node.call("handle_back")):
		return true
	if bool(top["modal"]):
		close_modal()
		return true
	if _stack.size() > 1:
		pop()
		return true
	return false


## 스택·모달 모두 닫기(HUB 진입·시험 씬)
func clear() -> void:
	_remove_from(0)
	_emit_top()


func top_screen_id() -> StringName:
	if _stack.is_empty():
		return &""
	return StringName(_stack[_stack.size() - 1]["id"])


## 바탕부터 위로(모달 포함)
func get_stack_ids() -> PackedStringArray:
	var out := PackedStringArray()
	for e: Dictionary in _stack:
		out.append(String(e["id"]))
	return out


func get_top_screen() -> Control:
	if _stack.is_empty():
		return null
	return _stack[_stack.size() - 1]["node"]


func has_screen(screen_id: StringName) -> bool:
	return SCREENS.has(screen_id) or MODALS.has(screen_id)


func get_layout_mode() -> LayoutMode:
	return _mode


func get_ui_scale() -> float:
	return _scale


func get_toast_queue_size() -> int:
	return _toasts.size() + (1 if _toast_node != null else 0)


## 지금 보이는 토스트 + 기다리는 토스트의 키(시험·진단용 — 순서대로)
func get_toast_keys() -> PackedStringArray:
	var out := PackedStringArray()
	if _toast_node != null and is_instance_valid(_toast_node):
		out.append(String(_toast_node.get_meta(&"toast_key", "")))
	for item: Dictionary in _toasts:
		out.append(String(item["key"]))
	return out


## 음량 미리 듣기(위 신호) — 설정 화면이 부른다. key = "master"·"music"·"sfx"·"voice", value 0~1.
func preview_audio(key: StringName, value: float) -> void:
	audio_preview_requested.emit(key, clampf(value, 0.0, 1.0))


## 종료(T16) 직전: 스택 화면마다 선택 메서드 flush_pending()(디바운스로 기다리는 설정 저장 등)을 부른다 — App이 request_quit 전에.
func flush_pending() -> void:
	for e: Dictionary in _stack:
		var node: Control = e["node"]
		if is_instance_valid(node) and node.has_method("flush_pending"):
			node.call("flush_pending")


## D-036 자동 배율(창 크기만으로) — clamp(1 / min(창W/1920, 창H/1080), 1.0, 1.5)
static func auto_scale_for(window_size: Vector2) -> float:
	if window_size.x <= 0.0 or window_size.y <= 0.0:
		return SCALE_MIN
	return clampf(1.0 / minf(window_size.x / BASE_SIZE.x, window_size.y / BASE_SIZE.y), SCALE_MIN, SCALE_MAX)


## D-036(UI_UX_SPEC §4.2): 자동 = clamp(1 / min(창W/1920, 창H/1080), 1.0, 1.5), 수동 = max(자동, display.ui_scale).
## 루트 Window.content_scale_factor에 건다. 레이아웃 모드 = 논리 ≥ 1760×900 → Regular.
func recompute_scale() -> void:
	var w: Window = get_window()
	if w == null:
		return
	var size := Vector2(window_size_override) if window_size_override != Vector2i.ZERO else Vector2(w.size)
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var base: float = minf(size.x / BASE_SIZE.x, size.y / BASE_SIZE.y)
	var auto_scale: float = auto_scale_for(size)
	var target: float = auto_scale
	if _services != null and _services.settings != null:
		var s: SettingsData = _services.settings.get_settings()
		if not bool(s.get_value("display", "ui_scale_auto")):
			target = maxf(auto_scale, clampf(float(s.get_value("display", "ui_scale")), SCALE_MIN, SCALE_MAX))
	var logical: Vector2 = size / (base * target)
	var mode: LayoutMode = LayoutMode.REGULAR if logical.x >= REGULAR_MIN.x and logical.y >= REGULAR_MIN.y else LayoutMode.COMPACT
	if not is_equal_approx(w.content_scale_factor, target):
		w.content_scale_factor = target
	if not is_equal_approx(_scale, target):
		_scale = target
		ui_scale_changed.emit(target)
	_scale = target
	if mode != _mode:
		_mode = mode
		layout_mode_changed.emit(mode)


func _exit_tree() -> void:
	var w: Window = get_window()
	if w != null and _original_scale > 0.0:
		w.content_scale_factor = _original_scale
	if get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.disconnect(_on_node_added)


## (P6-F1 BUG-0074 — CD-P6-12) 2D 호스트(화면·모달) 아래로 들어온 컨트롤 가운데 엔진이 포커스 상자를 그리지 않는 종류(Slider)에 링을 붙인다 —
## 화면 코드(설정 소리 슬라이더 등)는 모른다. 들어오는 중에는 자식을 더하지 않고 다음 틀에(call_deferred).
## (P8-M BUG-0119) 모든 단추에 마우스 올림 반응(HoverGrow — §6.14)도 여기서
func _on_node_added(node: Node) -> void:
	var c: Control = node as Control
	if c is Label and _under_hosts(c):
		(c as Label).language = AutoFit.line_language()
		return
	if c == null or not (c is BaseButton or FocusRing.needs_ring(c)):
		return
	if not ((_screen_host != null and _screen_host.is_ancestor_of(c)) or (_overlay_host != null and _overlay_host.is_ancestor_of(c))):
		return
	if c is BaseButton:
		HoverGrow.attach(c as BaseButton, _read_reduce_motion)
	else:
		_attach_focus_ring.call_deferred(c)


func _under_hosts(c: Control) -> bool:
	for host: Control in [_screen_host, _overlay_host, _toast_host]:
		if host != null and host.is_ancestor_of(c):
			return true
	return false


## (D-193 검토) 한글은 띄어쓰기에서만 줄을 바꾼다(AutoFit.line_language) — 언어가 바뀌면 떠 있는 라벨도 그 언어의 규칙으로
func _notification(what: int) -> void:
	if what != NOTIFICATION_TRANSLATION_CHANGED or _screen_host == null:
		return
	for host: Control in [_screen_host, _overlay_host, _toast_host]:
		for l: Node in host.find_children("*", "Label", true, false):
			(l as Label).language = AutoFit.line_language()


func _attach_focus_ring(c: Control) -> void:
	if is_instance_valid(c) and c.is_inside_tree():
		FocusRing.attach(c)


# ------------------------------------------------------------------------------------------------
func _make_host(host_name: String, parent: Node) -> Control:
	var c := Control.new()
	c.name = host_name
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.theme = _theme
	parent.add_child(c)
	return c


func _instance(screen_id: StringName, table: Dictionary, args: Dictionary) -> Control:
	if not table.has(screen_id):
		_warn("screen is not available in this phase", {"screen": String(screen_id)})
		return null
	var packed: PackedScene = load(String(table[screen_id])) as PackedScene
	if packed == null:
		_warn("screen scene could not be loaded", {"screen": String(screen_id)})
		return null
	var node: Control = packed.instantiate() as Control
	if node == null:
		return null
	node.set_meta(&"screen_id", screen_id)
	if node.has_method("setup"):
		node.call("setup", _services, args)   # 트리에 붙이기 전(§4.3)
	if node.has_method("bind_ui"):
		node.call("bind_ui", self)
	return node


func _remove_from(index: int) -> void:
	var below_ref: WeakRef = null      # (BUG-0075) 닫히는 모달 가운데 가장 아래 것이 열릴 때 적어 둔 아래 화면 초점
	while _stack.size() > index:
		var e: Dictionary = _stack.pop_back()
		if bool(e["modal"]) and e.has("below_focus"):
			below_ref = e["below_focus"] as WeakRef
		var node: Control = e["node"]
		if int(e["ctx"]) != 0 and _input != null:
			_input.pop_context(int(e["ctx"]))
		if is_instance_valid(node):
			if node.has_method("teardown"):
				node.call("teardown")
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.queue_free()
	if not _stack.is_empty():
		_reveal(_stack[_stack.size() - 1])
	_give_focus_back(below_ref)
	if _toast_node == null and not _toasts.is_empty() and is_inside_tree():
		_show_next_toast()   # 모달이 닫혔으면 미뤄 둔 토스트를 띄운다


## (P4-U — CR-G1 · PERFORMANCE_PLAN OFF-1 · TEST_PLAN LK-T07) 위에 push로 덮인 화면은 숨기고 **처리도 멈춘다**(process_mode = DISABLED →
## can_process() == false — 애니메이션·_process·타이머 정지). 원래 process_mode는 스택 항목에 두었다가 다시 드러날 때 되돌린다.
## 모달이 위에 뜬 화면은 덮인 것이 아니다(어둡게 보이고 — 보상 모달 아래 퍼즐 3D처럼 — 계속 돈다).
## (P6-I0 CD-P6-02) 덮을 때 그 화면 안의 키보드 포커스를 적어 두었다가(숨기면 Godot가 포커스를 놓는다) 다시 드러낼 때 돌려준다 —
## 📖·👕·⚙ 등으로 push했다가 돌아오면 포커스가 없어 Tab이 아무 데도 닿지 않던 것(키보드만 대리 점검에서 찾음).
func _hide_top() -> void:
	if _stack.is_empty():
		return
	var e: Dictionary = _stack[_stack.size() - 1]
	var top: Control = e["node"]
	if is_instance_valid(top):
		var vp: Viewport = top.get_viewport()
		var owner_c: Control = vp.gui_get_focus_owner() if vp != null else null
		if owner_c != null and top.is_ancestor_of(owner_c):
			e["focus"] = weakref(owner_c)
		top.visible = false
		if not e.has("pm"):
			e["pm"] = top.process_mode
		top.process_mode = Node.PROCESS_MODE_DISABLED


## 덮였던 화면을 다시 드러낸다(보이기 + 처리 재개 — 원래 process_mode)
func _reveal(e: Dictionary) -> void:
	var node: Control = e["node"]
	if not is_instance_valid(node):
		return
	node.visible = true
	if e.has("pm"):
		node.process_mode = int(e["pm"]) as Node.ProcessMode
		e.erase("pm")
	_restore_focus(e)


## 덮을 때 적어 둔 포커스를 돌려준다 — 그 사이 다른 것이 포커스를 잡았거나(화면이 스스로 돌려줌 등) 그 컨트롤이 사라졌·숨었으면 그대로 둔다
func _restore_focus(e: Dictionary) -> void:
	var ref: WeakRef = e.get("focus", null) as WeakRef
	e.erase("focus")
	_give_focus_back(ref)


## (CD-P6-02 · BUG-0075 공통) 적어 둔 초점 주인에게 초점을 돌려준다 — 지금 초점 주인이 있거나(연 쪽·화면이 스스로 잡음) 그 컨트롤이 트리를 떠났·숨었·
## 초점을 받지 않으면 그대로 둔다
func _give_focus_back(ref: WeakRef) -> void:
	var c: Control = ref.get_ref() as Control if ref != null else null
	var vp: Viewport = get_viewport()
	if c == null or vp == null or vp.gui_get_focus_owner() != null or not c.is_inside_tree() or not c.is_visible_in_tree() \
			or c.focus_mode == Control.FOCUS_NONE:
		return
	c.grab_focus()


## 지금 키보드 초점 주인(없으면 null)
func _focus_owner() -> Control:
	var vp: Viewport = get_viewport() if is_inside_tree() else null
	return vp.gui_get_focus_owner() if vp != null else null


func _has_modal() -> bool:
	for e: Dictionary in _stack:
		if bool(e["modal"]):
			return true
	return false


func _index_of(screen_id: StringName) -> int:
	for i: int in range(_stack.size() - 1, -1, -1):
		if StringName(_stack[i]["id"]) == screen_id:
			return i
	return -1


func _emit_top() -> void:
	screen_changed.emit(top_screen_id())
	replace_toast()   # 화면이 바뀌면 떠 있는 알림도 그 화면의 빈 곳으로


## 떠 있는 토스트의 자리를 다시 고른다(화면이 바뀌었거나, 화면이 비켜 달라고 할 때)
func replace_toast() -> void:
	if _toast_node != null and is_instance_valid(_toast_node) and _toast_node.is_inside_tree():
		_toast_node.call("_place_soon")


## 보통 토스트가 기다려야 하나: 맨 위가 모달이거나, 맨 위 화면이 스스로 겹창을 띄웠다(has_blocking_overlay). 모달 위에 push한 화면(일시정지 → 설정)은 아니다
func _toasts_wait() -> bool:
	if _stack.is_empty():
		return false
	var top: Dictionary = _stack[_stack.size() - 1]
	var node: Control = top["node"] as Control
	return bool(top["modal"]) or (is_instance_valid(node) and node.has_method(&"has_blocking_overlay") and bool(node.call(&"has_blocking_overlay")))


static func _is_important(item: Dictionary) -> bool:
	return not String(item.get("action_key", "")).is_empty() or float(item.get("seconds", 0.0)) >= UiTokens.TOAST_LONG_SEC \
			or IMPORTANT_TOASTS.has(String(item.get("key", "")))


## 화면이 스스로 겹창을 열고 닫는 것은 신호가 없다 — 토스트가 있을 때만 가끔 살핀다
func _process(delta: float) -> void:
	_toast_check += delta
	if _toast_check < TOAST_CHECK_SEC or (_toasts.is_empty() and _toast_node == null):
		return
	_toast_check = 0.0
	if _toast_node != null:
		if _toasts_wait():
			_hold_toast()
	elif not _toasts_wait():
		_show_next_toast()


## 다음 토스트(큐 맨 앞부터 — 모달 · 겹창이 떠 있으면 중요한 것만, 나머지는 큐에 남긴다)
func _show_next_toast() -> void:
	var at: int = -1
	var wait: bool = _toasts_wait()
	for i: int in range(_toasts.size()):
		if not wait or _is_important(_toasts[i]):
			at = i
			break
	if at < 0:
		_toast_node = null
		_toast_item = {}
		return
	var item: Dictionary = _toasts.pop_at(at)
	var packed: PackedScene = load(TOAST_SCENE) as PackedScene
	var node: Control = packed.instantiate() as Control
	node.call("setup", String(item["key"]), item["args"], float(item["seconds"]),
			item.get("key_args", PackedStringArray()) as PackedStringArray)
	if not String(item.get("icon", "")).is_empty():
		node.call("set_icon", String(item["icon"]))
	if not String(item.get("action_key", "")).is_empty():
		node.call("set_action", String(item["action_key"]), item["action"] as Callable)
	node.call("set_place", get_top_screen, _read_reduce_motion())
	node.set_meta(&"toast_key", String(item["key"]))
	node.set_meta(&"toast_kind", StringName(item.get("kind", &"")))
	node.tree_exited.connect(_on_toast_gone)
	_toast_node = node
	_toast_item = item
	_toast_since = Time.get_ticks_msec()
	_toast_host.add_child(node)


func _on_toast_gone() -> void:
	_toast_node = null
	_toast_item = {}
	if is_inside_tree():
		_show_next_toast.call_deferred()


## 모달 · 겹창이 열렸다 — 떠 있는 보통 토스트를 거둔다. 업적과 방금 뜬 것은 큐 맨 앞에 다시(닫힌 뒤 처음부터), 이미 읽을 만큼 뜬 것은 그만
func _hold_toast() -> void:
	if _toast_node == null or not is_instance_valid(_toast_node) or _is_important(_toast_item):
		return
	if StringName(_toast_item.get("kind", &"")) == TOAST_KIND_ACHIEVEMENT or Time.get_ticks_msec() - _toast_since < TOAST_FRESH_MSEC:
		_toasts.push_front(_toast_item)
	var node: Control = _toast_node
	node.tree_exited.disconnect(_on_toast_gone)
	_toast_node = null
	_toast_item = {}
	if node.get_parent() != null:
		node.get_parent().remove_child(node)
	node.queue_free()
	_show_next_toast()   # 기다리던 중요한 토스트가 있으면 그것


func _on_reward_granted(grant: RewardGrant) -> void:
	if grant == null:
		return
	for id: String in grant.achievements:
		_reward_badges[StringName(id)] = true


## 업적 알림: 같은 평가의 보상 화면이 그 배지를 카드로 보이면 건너뛴다(§6.12), 아니면(스테이지 밖 — 실행 시작·바람방울·불러오기) 토스트
func _on_achievement_unlocked(achievement_id: StringName) -> void:
	if _reward_badges.has(achievement_id):
		_reward_badges.erase(achievement_id)
		return
	show_achievement_toast(achievement_id)


## (Q-PB-13) Backspace로 온 뒤로를 표시한다 — 단축키 단계(_shortcut_input)는 GUI 다음·InputManager(_unhandled_input)보다 먼저라 같은 프레임의
## _on_action이 안다(GUI — 글 칸 등 — 가 먹은 Backspace는 뒤로도 아니다). 입력은 먹지 않는다
func _shortcut_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and (k.keycode == KEY_BACKSPACE or k.physical_keycode == KEY_BACKSPACE):
		_back_key_frame = Engine.get_process_frames()


func _on_action(action: StringName) -> void:
	if action != &"ui_back" and action != &"pause":
		return
	if action == &"ui_back" and is_backspace_back() and not _stack.is_empty() and bool(_stack[_stack.size() - 1]["modal"]):
		return   # (Q-PB-13) 모달에서 Backspace ≠ 뒤로(Esc만)
	if not back():
		back_unhandled.emit()


func _on_overlay_changed(overlay: GameState.Overlay, active: bool) -> void:
	if overlay == GameState.Overlay.PAUSED:
		if active and _index_of(&"pause") < 0:
			open_modal(&"pause", {})
		elif not active and _index_of(&"pause") >= 0:
			close_modal(&"pause")
	elif overlay == GameState.Overlay.SETTINGS:
		var i: int = _index_of(&"settings")
		if active and i < 0:
			push(&"settings", {})
		elif not active and i >= 0:
			_remove_from(i)
			_emit_top()


func _on_toast_requested(key: String, args: Dictionary) -> void:
	show_toast(key, args)


func _on_save_failed(error: BokoError) -> void:
	if error != null:
		show_toast(error.user_message_key, {}, UiTokens.TOAST_LONG_SEC)


func _on_settings_changed(section: StringName) -> void:
	if section == &"display":
		recompute_scale()
	elif section == &"accessibility":
		_apply_theme(_normalized_text_size(), _read_high_contrast())


func _read_text_size() -> String:
	if _services == null or _services.settings == null:
		return "normal"
	return String(_services.settings.get_settings().get_value("accessibility", "text_size"))


func _normalized_text_size() -> String:
	return "large" if _read_text_size() == "large" else "normal"


func _read_reduce_motion() -> bool:
	if _services == null or _services.settings == null:
		return false
	return bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))


func _read_high_contrast() -> bool:
	if _services == null or _services.settings == null:
		return false
	return bool(_services.settings.get_settings().get_value("accessibility", "high_contrast"))


func _on_window_resized() -> void:
	if _rescale_timer != null and _rescale_timer.is_inside_tree():
		_rescale_timer.start()


func _warn(message: String, data: Dictionary) -> void:
	if _services != null and _services.logger != null:
		_services.logger.warn(&"scene", message, data)
