extends Control
## 일시정지 메뉴 `pause`(WF-10) — 계속하기 · **(퍼즐 — P3-G 단계 3) 「⟳ 다시 실행」「↺ 처음 자리로」 한 줄** · (목적지가 있을 때)
## 🏝 섬으로(퍼즐)·🗺 월드맵(허브) · 설정 · 메인 메뉴. 배움 노트·시작 지점으로·어른과 함께 상자는 P4(그 화면이 생길 때 — N-E11).
## **목적지 규칙(Queen D-061 — P3-H 단계 4)**: 떠나는 항목은 **목적지 화면이 있을 때만** 만든다 — SceneManager.has_destination(SCREEN_ROUTES).
##   섬으로 = GameManager.leave_stage(HUB)(허브에 못 들어가면 WORLD_MAP으로 가므로 HUB·WORLD_MAP 둘 다 있어야), 월드맵 = open_world_map()
##   (WORLD_MAP). P3에는 둘 다 없다 → 보이지 않는다(없는 목적지로 leave_stage를 부르면 T18 연쇄로 BOOT_ERROR·월드 unavailable — P3-G Q-G3).
##   P4가 SceneManager.SCREEN_ROUTES에 HUB·WORLD_MAP을 더하면 그대로 나타난다.
## OverlayRoot(ALWAYS)에 뜨므로 트리가 멈춰도 돈다.
## **P4 원형(P4-U 단계 3 — WF-10)**: ① (허브) 「🏠 출발점으로」(`core.ui.pause.respawn`) — 콘텐츠(허브 WorldHubController)의 respawn()을 부르고 닫는다.
##   콘텐츠는 UIManager.get_current_content()(SceneManager가 set_content_provider로 건다 — P4-G 변경 요청 CR-U2)로 찾고, 흐름이 HUB이고 그
##   콘텐츠에 respawn이 있을 때만 만든다(목적지 없음 = 숨김). ② (퍼즐) 「👪 어른과 함께」 상자(GAME_DESIGN §7.10 · OD-22 P4 몫): 이 스테이지에서
##   배우는 것 = 스테이지 learning.objectives 첫 목표의 description_key(월드 learning_objectives) · 물어볼 질문 = 힌트 1단계 문장(새 필드 없음).
##   보호자에게 하는 말이라 `core.parent.pause.*`(해요체 범주 — WF-10 키 `core.ui.pause.parent_box·learn·ask`는 버튼 글자 수 범주라 N-U02).
##   상자는 버튼 열 오른쪽(Compact 높이 720에서도 넘치지 않게). ③ 🏝 섬으로·🗺 월드맵 = 위 목적지 규칙 그대로(P4-G가 HUB·WORLD_MAP 경로를 더하면
##   나타난다). 📖 배움 노트 = 아래 P6 줄.
## **(P6-LG — WF-10 · UI_UX_SPEC §2.1 P6 새 화면)** 「📖 배움 노트」(`core.ui.guide`) = 섬으로/월드맵 뒤 · 설정 앞. 누르면 `ui.push(&"learning_guide",
##   {tab: &"blocks", stage_id: 퍼즐이면 그 스테이지 · 아니면 &""})` — 일시정지 위에 쌓인다(PAUSED는 그대로, 닫으면 이 메뉴로 돌아와 그 단추에 초점).
##   **화면 표에 그 화면이 있을 때만** 만든다(UIManager.has_screen — UI_UX_SPEC §4 "화면이 생길 때까지 누르면 아무 일 없는 버튼을 두지 않는다" ·
##   D-061 목적지 규칙과 같은 생각). 등록(UIManager.SCREENS 한 줄)은 I0 몫 — 메모 PHASE6_NOTES_LG 변경 요청.
## **(BUG-0113 — REQ-UI-012)** 단추마다 그림(WF-10): 계속하기 ▶ · 다시 실행 ⟳ · 처음 자리로 ↺ · 섬으로 🏝 · 월드맵 🗺 · 배움 노트 📖 · 설정 ⚙ ·
##   메인 메뉴 🏠. 허브의 「출발점으로」는 집 그림을 메인 메뉴와 나눠 쓰지 않게(한 메뉴에서 한 그림 = 한 뜻) 발판 위로 내려오는 화살표(`respawn`).
## 퍼즐 두 버튼(Flow = PUZZLE·RESULT이고 열린 세션에 컨트롤러가 있을 때만 — WF-10 "(퍼즐)"): 키는 P3-V 카탈로그(puzzle.json)의
##   `core.ui.restart`·`core.ui.reset`(QD-8 — 한 뜻 한 키, Queen 지시: ui.json에 따로 두지 않는다).
##   · 다시 실행 = 메뉴를 닫고(트리 재개) session.prepare() → 검증 오류가 없으면 controller.restart()(CE §6.3·§6.9 메뉴 행, started_by = restart).
##     실행 중·멈춤·끝 어느 상태든 같다. 편집 원본이 비었으면 비활성. 검증 오류면 실행하지 않는다(문제는 세션 prepared 신호로 화면이 보인다)
##   · 처음 자리로 = controller.reset() 후 메뉴 닫기(블록 그대로, 실행 안 함)
##   메뉴는 실행 제어만 부른다(R-19 — 흐름·저장 쓰기 없음). 트리는 만지지 않는다(R-18).
## 열고 닫는 것은 UIManager가 GameManager.overlay_changed(PAUSED)를 보고 한다(GM-7). 이 메뉴는 트리를 만지지 않는다(R-18).
## 떠나는 순서(T14, QD-11): ① 자기 오버레이를 닫는다 → ② GameManager 흐름 요청(PUZZLE·RESULT면 close_stage는 GameManager가) →
##   ③ GameManager가 PAUSED를 지우고 Main이 트리를 푼다 → ④ route_requested.

const CARD_WIDTH: float = 656.0
const PARENT_BOX_WIDTH: float = 400.0
const GUIDE_SCREEN: StringName = &"learning_guide"

var _services: AppServices = null
var _ui: UIManager = null
var _resume: Button = null
var _restart: Button = null
var _reset: Button = null
var _box: VBoxContainer = null
var _card: PanelContainer = null
var _fit_pending: bool = false
var _places: GridContainer = null    # 가는 곳(섬 · 월드맵 · 배움 노트 · 설정 · 메인 메뉴)
var _respawn: Button = null
var _parent_box: PanelContainer = null
var _settings: Button = null
var _guide: Button = null
var _focus_back: Button = null       # 위에 쌓인 화면이 닫혀 이 메뉴가 다시 보일 때 초점을 돌려줄 단추(배움 노트)


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
	UiBuild.full_rect(self)
	add_child(UiBuild.dim())
	var card := PanelContainer.new()
	card.theme_type_variation = &"ModalPanel"
	card.custom_minimum_size = Vector2(CARD_WIDTH, 0.0)
	_card = card
	var columns: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	columns.name = "Columns"
	card.add_child(columns)
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	box.name = "Buttons"
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(box)
	_box = box
	var title: Label = UiBuild.label("core.ui.pause.title", &"TitleLabel")
	title.name = "Title"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	_resume = UiBuild.button("core.ui.pause.resume", &"PrimaryButton", Vector2(UiTokens.PAUSE_BUTTON_W, UiTokens.PAUSE_PRIMARY_H))
	_resume.name = "Resume"
	UiBuild.set_icon(_resume, "continue", 48)
	_resume.pressed.connect(_on_resume)
	box.add_child(_resume)
	if _puzzle_controller() != null:
		box.add_child(_build_run_row())
	# (그림 다듬기) 가는 곳 넷 = 두 줄 두 칸(전에는 너비를 다 쓰는 긴 단추가 한 줄에 하나씩 여섯 줄)
	var half := Vector2(float(UiTokens.PAUSE_BUTTON_W - UiTokens.GAP_M) * 0.5, UiTokens.MENU_BUTTON_H)
	_places = GridContainer.new()
	_places.name = "Places"
	_places.columns = 2
	_places.add_theme_constant_override(&"h_separation", UiTokens.GAP_M)
	_places.add_theme_constant_override(&"v_separation", UiTokens.GAP_M)
	box.add_child(_places)
	for item: Dictionary in leave_items(_services):
		var leave: Button = UiBuild.button(String(item["key"]), &"SecondaryButton", half)
		leave.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		leave.name = String(item["name"])
		UiBuild.set_icon(leave, String(item["icon"]), 40)
		leave.pressed.connect(_on_leave.bind(StringName(item["action"])))
		_places.add_child(leave)
	var settings: Button = UiBuild.button("core.ui.menu.settings", &"SecondaryButton", half)
	settings.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings.name = "Settings"
	UiBuild.set_icon(settings, "gear", 40)
	settings.pressed.connect(_on_settings)
	_places.add_child(settings)
	_settings = settings
	var to_main: Button = UiBuild.button("core.ui.pause.to_main", &"SecondaryButton", half)
	to_main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	to_main.name = "ToMain"
	UiBuild.set_icon(to_main, "home", 40)
	to_main.pressed.connect(_on_to_main)
	_places.add_child(to_main)
	var session: StageSession = _puzzle_session()
	if session != null and not session.is_studio:
		_parent_box = _build_parent_box(session)
		if _parent_box != null:
			columns.add_child(_parent_box)
	add_child(UiBuild.centered(card))


func _notification(what: int) -> void:
	if (what == NOTIFICATION_RESIZED or what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_TRANSLATION_CHANGED) and _places != null:
		_queue_fit()


## 언어 · 글자 크기가 바뀐 틀에는 글 폭이 아직 옛 값일 수 있다 — 다음 틀에 한 번(이 메뉴는 트리가 멈춘 동안에도 틀이 돈다)
func _queue_fit() -> void:
	if _fit_pending or not is_inside_tree():
		return
	_fit_pending = true
	await get_tree().process_frame
	_fit_pending = false
	_fit_places()


## 두 칸으로 놓은 카드가 화면보다 넓으면(긴 번역 + 큰 글자 + 옆의 「어른과 함께」) 한 칸으로 — 전과 같은 한 줄 하나
func _fit_places() -> void:
	if not is_inside_tree():
		return
	_places.columns = 2
	if _card.get_combined_minimum_size().x > get_viewport_rect().size.x - 2.0 * UiTokens.GAP_L:
		_places.columns = 1


## 「⟳ 다시 실행」「↺ 처음 자리로」 한 줄 — 각 (560 − 16) / 2 = 272 × 80, 간격 16(WF-10)
func _build_run_row() -> HBoxContainer:
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	row.name = "RunRow"
	var half := Vector2(float(UiTokens.PAUSE_BUTTON_W - UiTokens.GAP_M) * 0.5, UiTokens.MENU_BUTTON_H)
	_restart = UiBuild.button("core.ui.restart", &"SecondaryButton", half)
	_restart.name = "Restart"
	UiBuild.set_icon(_restart, "restart", 40)
	_restart.pressed.connect(_on_restart)
	var program: ProgramModel = _puzzle_session().get_program()
	_restart.disabled = program == null or program.node_count() == 0
	row.add_child(_restart)
	_reset = UiBuild.button("core.ui.reset", &"SecondaryButton", half)
	_reset.name = "Reset"
	UiBuild.set_icon(_reset, "reset", 40)
	_reset.pressed.connect(_on_reset)
	row.add_child(_reset)
	return row


## 떠나는 항목(메인 메뉴 밖) — 목적지 화면이 있는 것만(D-061): [{name, key, icon, action}]. 흐름 = 퍼즐(PUZZLE·RESULT) → 섬으로,
## 허브 → 월드맵(WF-10 표 "퍼즐에서 / 허브에서")
static func leave_items(services: AppServices) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if services == null or services.game == null:
		return out
	var flow: GameState.Flow = services.game.get_state()
	if services.game.is_studio_play():                                # (0.4.0) 스튜디오 스테이지 → 스튜디오로(같은 leave_stage)
		out.append({"name": "ToStudio", "key": "core.ui.pause.to_studio", "icon": "studio", "action": &"to_hub"})
	elif (flow == GameState.Flow.PUZZLE or flow == GameState.Flow.RESULT) \
			and SceneManager.has_destination(Route.Kind.HUB) and SceneManager.has_destination(Route.Kind.WORLD_MAP):
		out.append({"name": "ToHub", "key": "core.ui.pause.to_hub", "icon": "island", "action": &"to_hub"})
	elif flow == GameState.Flow.HUB and SceneManager.has_destination(Route.Kind.WORLD_MAP):
		out.append({"name": "WorldMap", "key": "core.ui.menu.world_map", "icon": "map", "action": &"world_map"})
	return out


func bind_ui(ui: UIManager) -> void:
	_ui = ui
	if can_respawn(_services, ui) and _respawn == null:
		_respawn = UiBuild.button("core.ui.pause.respawn", &"SecondaryButton", Vector2(UiTokens.PAUSE_BUTTON_W, UiTokens.MENU_BUTTON_H))
		_respawn.name = "Respawn"
		UiBuild.set_icon(_respawn, "respawn", 40)
		_respawn.pressed.connect(_on_respawn)
		_box.add_child(_respawn)
		_box.move_child(_respawn, _resume.get_index() + 1)
	if can_open_guide(ui) and _guide == null:
		_guide = UiBuild.button("core.ui.guide", &"SecondaryButton", Vector2(float(UiTokens.PAUSE_BUTTON_W - UiTokens.GAP_M) * 0.5, UiTokens.MENU_BUTTON_H))
		_guide.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_guide.name = "Guide"
		UiBuild.set_icon(_guide, "guide", 40)
		_guide.pressed.connect(_on_guide)
		_places.add_child(_guide)
		_places.move_child(_guide, _settings.get_index())
		visibility_changed.connect(_on_visibility_changed)


## 「📖 배움 노트」를 보일까: 화면 표에 learning_guide가 있다(없으면 숨김 — 누르면 아무 일 없는 버튼을 두지 않는다)
static func can_open_guide(ui: UIManager) -> bool:
	return ui != null and ui.has_screen(GUIDE_SCREEN)


## 배움 노트 인수(UI_UX_SPEC §2.1 P6 새 화면 표): tab = blocks · stage_id = 퍼즐(PUZZLE·RESULT)에서 열린 세션의 스테이지, 그 밖 &""
static func guide_args(services: AppServices) -> Dictionary:
	var sid: StringName = &""
	if services != null and services.game != null and services.stage_manager != null:
		var flow: GameState.Flow = services.game.get_state()
		if flow == GameState.Flow.PUZZLE or flow == GameState.Flow.RESULT:
			var session: StageSession = services.stage_manager.get_session()
			if session != null and not session.is_closed() and session.stage != null and not session.is_studio:
				sid = session.stage.stage_id
	return {"tab": &"blocks", "stage_id": sid}


func get_guide_button() -> Button:
	return _guide


## 「📖 배움 노트」: 일시정지 위에 push(PAUSED 그대로 — 닫으면 이 메뉴가 다시 보인다)
func _on_guide() -> void:
	if not can_open_guide(_ui):
		return
	_focus_back = _guide
	_ui.push(GUIDE_SCREEN, guide_args(_services))


## 위에 쌓인 배움 노트가 닫혀 다시 보이면 그 단추로 초점을 돌린다(키보드로 연 자리에서 이어 가게)
func _on_visibility_changed() -> void:
	if visible and _focus_back != null and is_instance_valid(_focus_back) and is_inside_tree():
		var b: Button = _focus_back
		_focus_back = null
		b.grab_focus.call_deferred()


## 「🏠 출발점으로」를 보일까(WF-10 허브): 흐름 = HUB ∧ 지금 콘텐츠에 respawn()이 있다(UIManager 콘텐츠 알림 — 없으면 숨김)
static func can_respawn(services: AppServices, ui: UIManager) -> bool:
	if services == null or services.game == null or ui == null or services.game.get_state() != GameState.Flow.HUB:
		return false
	var content: Node = ui.get_current_content()
	return content != null and content.has_method(&"respawn")


## 퍼즐에서만: 「👪 어른과 함께」 상자 — 배우는 것(첫 학습 목표 설명) · 물어볼 질문(힌트 1단계). 둘 다 없으면 상자를 만들지 않는다
func _build_parent_box(session: StageSession) -> PanelContainer:
	var learn_key: String = parent_learn_key(_services, session)
	var ask_key: String = parent_ask_key(session)
	if learn_key.is_empty() and ask_key.is_empty():
		return null
	var panel := PanelContainer.new()
	panel.name = "ParentBox"
	panel.theme_type_variation = &"SlimPanel"
	panel.custom_minimum_size = Vector2(PARENT_BOX_WIDTH, 0.0)
	panel.size_flags_vertical = Control.SIZE_SHRINK_END
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	panel.add_child(col)
	var title: Label = UiBuild.label("core.parent.pause.title", &"HeadingLabel")
	title.name = "ParentTitle"
	col.add_child(title)
	if not learn_key.is_empty():
		col.add_child(_parent_line("Learn", "core.parent.pause.learn", "what", learn_key))
	if not ask_key.is_empty():
		col.add_child(_parent_line("Ask", "core.parent.pause.ask", "question", ask_key))
	return panel


func _parent_line(node_name: String, key: String, arg: String, value_key: String) -> LocText:
	var t := LocText.new()
	t.name = node_name
	t.theme_type_variation = &"CaptionLabel"
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size.x = PARENT_BOX_WIDTH - 2.0 * UiTokens.GAP_L
	t.set_key(key, {arg: value_key}, PackedStringArray([arg]))
	return t


## 배우는 것 = 스테이지 learning.objectives 첫 목표 → 월드 learning_objectives의 description_key(없으면 title_key, 그것도 없으면 "")
static func parent_learn_key(services: AppServices, session: StageSession) -> String:
	if session == null or session.stage == null or session.stage.learning_objectives.is_empty() or services == null or services.worlds == null:
		return ""
	var w: RegisteredWorld = services.worlds.get_world(session.world_id)
	if w == null or w.world == null:
		return ""
	var want: StringName = session.stage.learning_objectives[0]
	for o: LearningObjective in w.world.learning_objectives:
		if o.objective_id == want:
			return o.description_key if not o.description_key.is_empty() else o.title_key
	return ""


## 물어볼 질문 = 가장 낮은 단계 힌트의 text_key(GAME_DESIGN §7.10 — 새 필드 없음). 없으면 ""
static func parent_ask_key(session: StageSession) -> String:
	if session == null or session.stage == null:
		return ""
	var raw: Variant = session.stage.to_dict().get("hints", [])
	if typeof(raw) != TYPE_ARRAY:
		return ""
	var best: HintDefinition = null
	for item: Variant in (raw as Array):
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var r: Result = HintDefinition.from_dict(item)
		if r.ok and (best == null or (r.value as HintDefinition).level < best.level):
			best = r.value
	return best.text_key if best != null else ""


func get_parent_box() -> PanelContainer:
	return _parent_box


## 허브 「🏠 출발점으로」: 콘텐츠 respawn() → 메뉴 닫기(트리 재개 — T14)
func _on_respawn() -> void:
	var content: Node = _ui.get_current_content() if _ui != null else null
	if content != null and content.has_method(&"respawn"):
		content.call(&"respawn")
	_services.game.set_overlay(GameState.Overlay.PAUSED, false)


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3 — B-04)
		return
	_resume.grab_focus()
	_fit_places()


## Esc = 계속하기(토글 — WF-10)
func handle_back() -> bool:
	_on_resume()
	return true


func _on_resume() -> void:
	_services.game.set_overlay(GameState.Overlay.PAUSED, false)


## 다시 실행(WF-10): 메뉴를 닫고(트리 재개 — T14) → prepare → 오류 없으면 restart()
func _on_restart() -> void:
	var controller: ExecutionController = _puzzle_controller()
	var session: StageSession = _puzzle_session()
	_services.game.set_overlay(GameState.Overlay.PAUSED, false)
	if controller == null or session == null:
		return
	var issues: Array[ValidationIssue] = session.prepare()
	if ProgramValidator.has_errors(issues):
		return
	controller.restart()


## 처음 자리로(WF-10): reset() 후 메뉴 닫기
func _on_reset() -> void:
	var controller: ExecutionController = _puzzle_controller()
	if controller != null:
		controller.reset()
	_services.game.set_overlay(GameState.Overlay.PAUSED, false)


## 퍼즐(PUZZLE·RESULT)에서 열린 세션 — 그 밖 null
func _puzzle_session() -> StageSession:
	if _services == null or _services.game == null or _services.stage_manager == null:
		return null
	var flow: GameState.Flow = _services.game.get_state()
	if flow != GameState.Flow.PUZZLE and flow != GameState.Flow.RESULT:
		return null
	var session: StageSession = _services.stage_manager.get_session()
	return session if session != null and not session.is_closed() else null


func _puzzle_controller() -> ExecutionController:
	var session: StageSession = _puzzle_session()
	return session.get_controller() if session != null else null


func _on_settings() -> void:
	_services.game.set_overlay(GameState.Overlay.SETTINGS, true)


## 섬으로(T11 leave_stage(HUB)) · 월드맵(T5) — T14 떠나는 순서 ①(메뉴 닫기) 뒤 흐름 요청. 거부되면 메뉴를 다시 연다(_on_to_main과 같다)
func _on_leave(action: StringName) -> void:
	if _ui != null:
		_ui.close_modal(&"pause")
	var game: GameManager = _services.game
	var r: Result = game.leave_stage(Route.Kind.HUB) if action == &"to_hub" else game.open_world_map()
	if not r.ok and game.has_overlay(GameState.Overlay.PAUSED) and _ui != null:
		_ui.open_modal(&"pause", {})


func _on_to_main() -> void:
	if _ui != null:
		_ui.close_modal(&"pause")   # T14 ①
	var game: GameManager = _services.game
	var r: Result
	match game.get_state():
		GameState.Flow.PUZZLE, GameState.Flow.RESULT:
			r = game.leave_stage(Route.Kind.MAIN_MENU)
		_:
			r = game.back_to_main_menu()
	# 거부되면(전환 중 등) 일시정지가 그대로이므로 메뉴를 다시 연다 — 닫힌 메뉴 뒤 멈춘 화면에 갇히지 않게
	if not r.ok and game.has_overlay(GameState.Overlay.PAUSED) and _ui != null:
		_ui.open_modal(&"pause", {})
