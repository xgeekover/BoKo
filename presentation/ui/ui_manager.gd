class_name UIManager
extends CanvasLayer
## Main/UIRoot(CanvasLayer 10)의 스크립트(ARCHITECTURE §5.15, P1) — 화면 스택·모달·토스트·UI 배율(D-036)·레이아웃 모드.
## 화면 ID → 씬 경로 = UI_UX_SPEC §2.1(아래 SCREENS·MODALS — 지금 있는 화면만(P3: + coding_editor). 없는 ID = null + WARN).
## 스택 규칙(UI_UX_SPEC §2.3): replace = 주 흐름(SceneManager만), push = 되돌아올 화면(설정), 모달은 OverlayRoot(CanvasLayer 50) —
##   모달이 떠 있을 때 push한 화면은 모달 위(OverlayRoot)에 쌓는다(일시정지 → 설정). 아래 항목은 숨긴다(가려진 화면은 그리지 않음).
## 겹침 상태(§5.14.2 GM-7·T15): GameManager.overlay_changed를 직접 구독(중계되지 않는 신호 — EV-1) — PAUSED → 일시정지 메뉴 열기·닫기,
##   SETTINGS → 설정 push·제거. 트리 일시정지 적용은 Main만 한다(R-18).
## 알림: EventManager.toast_requested·save_failed → 토스트 큐(동시 1개, 2.5 s — 저장 실패는 10 s). 구독은 메서드 Callable만(D44-6).
## 글자 크기(P3-V): settings accessibility.text_size(normal·large ×1.2 — UI_UX_SPEC §7.4·§8) → ThemeFactory.build(ThemeOptions)로 새 테마를
##   만들어 세 호스트에 바꿔 건다(§7.8 "접근성 설정이 바뀌면 새 Theme으로 교체"). theme_changed 신호로 화면이 다시 배치한다.
## **고대비(P6-AX — UI_UX_SPEC §7.1 고대비 토큰 값 · Q-PB-11)**: settings accessibility.high_contrast도 같은 길 — ThemeOptions.for_settings(글자 크기,
##   고대비)로 굽고 세 호스트(2D — 화면·모달·토스트)에만 건다. **3D 장면(허브·퍼즐 보드·하늘)·퍼즐 안개는 바꾸지 않는다**(이 관리자는 2D 호스트 밖을
##   건드리지 않는다 — 안개는 학습 장치). 직접 그리는 화면은 테마 색 묶음 `BokoPalette`(UiTokens.PALETTE_TYPE)를 읽는다(ThemeFactory 머리말).
## 화면 계약: 루트 Control에 `setup(services, args)`(트리에 붙이기 **전** — §4.3), 선택 `bind_ui(ui)`·`handle_back() -> bool`·`teardown()`.
enum LayoutMode { REGULAR, COMPACT }
signal screen_changed(top_screen_id: StringName)
signal layout_mode_changed(mode: LayoutMode)
signal ui_scale_changed(scale: float)
signal theme_changed(theme: Theme)
signal back_unhandled()   # 뒤로 규칙 끝까지 처리할 것이 없음 — SceneManager가 콘텐츠(시험 씬 등)의 handle_back()으로 넘긴다
## 음량 미리 듣기(WF-11 §1 "즉시 반영" — 수정 라운드 B-03): 설정 화면이 손잡이를 움직이는 즉시 보낸다(저장은 화면이 500 ms 디바운스).
## App이 AudioManager.preview_volume에 잇는다(화면은 AudioManager를 모른다).
signal audio_preview_requested(key: StringName, value: float)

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
	&"explore_hud": "res://presentation/hud/explore_hud.tscn",                         # P4 #14 WF-04(H) · args {world_id} — P4-H
}
const MODALS: Dictionary = {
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
}
## 되돌리기 토스트(WF-11 §1 — 언어를 바꾸면 5초 동안 「↶ 되돌리기」, UI_UX_SPEC §9.2-5)
const UNDO_TOAST_SEC: float = 5.0
const TOAST_SCENE: String = "res://presentation/ui/overlays/toast.tscn"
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
var _toasts: Array[Dictionary] = []       # {key, args, seconds, action_key, action}
var _content_provider: Callable = Callable()   # SceneManager가 건다(set_content_provider) — 지금 콘텐츠 루트(허브 등)
var _toast_node: Control = null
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
	_rescale_timer = Timer.new()
	_rescale_timer.one_shot = true
	_rescale_timer.wait_time = RESCALE_DEBOUNCE_SEC
	_rescale_timer.timeout.connect(recompute_scale)
	add_child(_rescale_timer)
	var w: Window = get_window()
	if w != null:
		_original_scale = w.content_scale_factor
		w.size_changed.connect(_on_window_resized)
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
func open_modal(screen_id: StringName, args: Dictionary = {}) -> Control:
	var node: Control = _instance(screen_id, MODALS, args)
	if node == null:
		return null
	_overlay_host.add_child(node)
	var ctx: int = _input.push_context(InputManager.Context.UI_MODAL, node) if _input != null else 0
	_stack.append({"id": screen_id, "node": node, "modal": true, "ctx": ctx})
	_emit_top()
	return node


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
	while _stack.size() > index:
		var e: Dictionary = _stack.pop_back()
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


## (P4-U — CR-G1 · PERFORMANCE_PLAN OFF-1 · TEST_PLAN LK-T07) 위에 push로 덮인 화면은 숨기고 **처리도 멈춘다**(process_mode = DISABLED →
## can_process() == false — 애니메이션·_process·타이머 정지). 원래 process_mode는 스택 항목에 두었다가 다시 드러날 때 되돌린다.
## 모달이 위에 뜬 화면은 덮인 것이 아니다(어둡게 보이고 — 보상 모달 아래 퍼즐 3D처럼 — 계속 돈다).
func _hide_top() -> void:
	if _stack.is_empty():
		return
	var e: Dictionary = _stack[_stack.size() - 1]
	var top: Control = e["node"]
	if is_instance_valid(top):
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


func _show_next_toast() -> void:
	if _toasts.is_empty():
		_toast_node = null
		return
	var item: Dictionary = _toasts.pop_front()
	var packed: PackedScene = load(TOAST_SCENE) as PackedScene
	var node: Control = packed.instantiate() as Control
	node.call("setup", String(item["key"]), item["args"], float(item["seconds"]))
	if not String(item.get("action_key", "")).is_empty():
		node.call("set_action", String(item["action_key"]), item["action"] as Callable)
	node.set_meta(&"toast_key", String(item["key"]))
	node.tree_exited.connect(_on_toast_gone)
	_toast_node = node
	_toast_host.add_child(node)


func _on_toast_gone() -> void:
	_toast_node = null
	if is_inside_tree():
		_show_next_toast.call_deferred()


func _on_action(action: StringName) -> void:
	if action != &"ui_back" and action != &"pause":
		return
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
