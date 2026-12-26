class_name ExploreHud
extends Control
## 탐험 HUD `explore_hud`(UI_UX_SPEC §2.1 #14 · WF-04 §1 — P4-H 구현). 3D를 최대한 가리지 않게 화면 가장자리 띠만 쓴다.
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3). args = {world_id}.
## - 위 띠: ≡ 일시정지(64) · 섬 이름 칩 · 🪙 코인 · 🔔 바람방울 n/m(P6 — 그 월드에 방울이 있을 때만, 값이 바뀌면 튀어 오름 · 움직임 줄이기면 그대로) ·
##   [월드맵] 160×64(→ GameManager.open_world_map, T5) · [👕 보코] 144×64(P6 — `character_status {tab: wardrobe}` push. UIManager에 그 화면이
##   등록돼 있을 때만 보인다 — 화면 = P6-CS).
## - 미션 추적 카드 440×88(왼쪽 위): 진행 중 미션 제목 + 스테이지 {n}/{m}, 없으면 "! NPC를 찾아봐" — 누르면 길 안내(바닥 반짝이 길) 켜기/끄기.
## - 상호작용 말풍선: 가장 가까운 대상 위(보이는 조건 = 상호작용 조건 — PlayerController.focus_target_changed). NPC = 말하기, 물체 = 살펴보기.
##   (P4-FH RB-04) 말풍선 "E · 클릭 말하기"를 누르면(왼쪽 클릭) 그 대상과 상호작용 — WorldHubController.use_target(E와 같은 길).
## - (P4-FH RB-11) 진행 중 미션이 없을 때 추적 카드: 받을 새 미션(! — MissionService.npc_indicator new)이 있으면 "! 표시 친구를 찾아봐", 없으면
##   "게시판에서 스테이지를 골라 봐"(길 안내 목표도 게시판 — WorldHubController.guide_target). 진행 글 = 「스테이지 n / m」(아이 말 사전 — 한 단계 ≠ 스테이지).
## - (BUG-0152) 이 화면의 단추는 초점을 받지 않는다 — Space(점프) · Enter(말하기) · 화살표(걷기)가 단추도 누르거나 고르지 않게(_never_take_focus).
## - 조작 안내 카드 760×96(왼쪽 아래): 월드 첫 방문에만(허브가 show_controls_card) · ✕ 닫기.
##   (P6-F1 BUG-0079) 키보드 길: 카드가 떠 있으면 Esc(뒤로 규칙 — 맨 위 것부터)가 먼저 카드를 닫는다(handle_back), 그다음 Esc = 일시정지.
##   길 안내 켜기/끄기 키 = G(InputManager.GUIDE_TOGGLE — 허브가 받음) — 카드 둘째 줄 `core.ui.hub.controls_guide`(「G 길 안내」 — 첫 줄은
##   UX-A07 줄 상한 ko 30자가 차서 따로). (P8-K) 같은 둘째 줄 앞에 달리기 「Shift 누른 채 걸으면 달리기」 — 되는데 어디에도 안 적혀 있었다.
##   둘은 옆으로 나란히, 자리가 모자라면(긴 말 · 큰 글자) 다음 줄로.
## - 허브(WorldHubController)와는 그룹으로 서로 찾는다(HUD_GROUP·WorldHubController.HUB_GROUP — 어느 쪽이 먼저 트리에 붙어도 된다).
##   허브는 이 HUD를 통해 모달(대화·컷신·미션 패널)을 연다(open_overlay — UIManager). 컷신 동안 HUD 숨김, 끝나면 300 ms 페이드로 나타남.
## R-14 ②: 이 폴더(presentation/hud)는 세션·레지스트리의 그 이름(월드 꺼내기)을 쓰지 않는다 — 섬 이름은 WorldManager 카드로.

const HUD_GROUP: StringName = &"boko_explore_hud"
const ICON_DIR: String = "res://assets/ui/icons/ui/"
const BAND_HEIGHT: float = 88.0
const EDGE: float = 16.0
const TRACKER_SIZE := Vector2(440.0, 88.0)
const CONTROLS_SIZE := Vector2(720.0, 88.0)
const WORLD_MAP_SIZE := Vector2(160.0, 64.0)
const CHIP_ICON_PX: float = 34.0
const PROMPT_SIZE := Vector2(260.0, 64.0)
const PROMPT_HEAD_DROP: float = 0.62          # 말풍선 점에서 머리 가운데까지(m)
const PROMPT_ASIDE: float = 56.0              # 머리 옆에 놓을 때 띄우는 거리(적어도)
## 64 px 아이콘 단추(≡ · ✕)의 아이콘 너비 상한(UX-R07: 64 px 단추 → 40). UI 아이콘 SVG는 96 px로 가져오므로(svg/scale 2.0) 묶지 않으면
## 단추가 아이콘 높이로 커져 위 띠 밖(미션 추적 카드 자리)까지 내려온다(P4-I1 — UX-A02, CR-U6)
const ICON_BUTTON_ICON_PX: int = 40
const SHOW_FADE_SEC: float = 0.3
const KEY_FIND_NPC: String = "core.ui.hub.find_npc"
const KEY_FIND_BOARD: String = "core.ui.status.find_board"   # (P4-FH RB-11) 받을 새 미션(!)이 없을 때 — 길 안내 목표 = 게시판
const KEY_TALK: String = "core.ui.hub.talk"
const KEY_USE: String = "core.ui.hub.use"
const KEY_CONTROLS: String = "core.ui.hub.controls"
const KEY_CONTROLS_GUIDE: String = "core.ui.hub.controls_guide"   # (P6-F1 BUG-0079) 「G 길 안내」
const KEY_CONTROLS_RUN: String = "core.ui.status.controls_run"     # (P8-K — REQ-CHAR-003 · WF-04 「⇧ 달리기」) 글자 수 = 한 줄 안내 범주
const KEY_WORLD_MAP: String = "core.ui.hub.world_map"
const KEY_COINS: String = "core.ui.hub.coins"
const KEY_PROGRESS: String = "core.ui.hub.mission_progress"
const KEY_STORY_REPLAY: String = "core.ui.toast.story_replay"
const KEY_BELLS: String = "core.ui.hub.bells"                 # (P6-EX) 「방울 {count}」 — count = "n/m"
const KEY_BOKO: String = "core.ui.character"                  # (P6-EX · P6-I0 Q-EX-2) 👕 단추 글 = 「보코」(WF-04 정본 키 — 월드맵 👕와 한 키)
const BOKO_SIZE := Vector2(144.0, 64.0)
const BOKO_ICON: String = "res://assets/ui/icons/ui/boko.svg"     # 월드맵의 「보코」와 같은 그림(한 그림 = 한 뜻)
const CHARACTER_SCREEN: StringName = &"character_status"
const CHARACTER_TAB: StringName = &"wardrobe"
const POP_SEC: float = 0.25

var _services: AppServices = null
var _ui: UIManager = null
var _hub: WorldHubController = null
var _world_id: StringName = &""
var _pause: Button = null
var _world_chip: Label = null
var _world_picture: TextureRect = null
var _coins: LocText = null
var _world_map: Button = null
var _tracker: Button = null
var _tracker_title: Label = null
var _tracker_progress: LocText = null
var _controls: PanelContainer = null
var _prompt: PanelContainer = null
var _prompt_text: Label = null
var _focus_id: StringName = &""
var _show_tween: Tween = null
var _bell_chip: PanelContainer = null
var _bells: LocText = null
var _bell_count: String = ""
var _boko: Button = null
var _fit_pending: bool = false        # 다음 틀 위 띠 맞춤이 걸려 있음


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_world_id = StringName(String(args.get("world_id", "")))
	_build()
	refresh()


func bind_ui(ui: UIManager) -> void:
	_ui = ui
	refresh()


func _enter_tree() -> void:
	add_to_group(HUD_GROUP)
	if _services != null and _services.events != null and not _services.events.progress_changed.is_connected(_on_progress_changed):
		_services.events.progress_changed.connect(_on_progress_changed)


func _exit_tree() -> void:
	if _services != null and _services.events != null and _services.events.progress_changed.is_connected(_on_progress_changed):
		_services.events.progress_changed.disconnect(_on_progress_changed)
	if _hub != null and is_instance_valid(_hub):
		_hub.unbind_ui_host(self)
	_hub = null


func _ready() -> void:
	if _pause == null:
		_build()
	var hub: WorldHubController = get_tree().get_first_node_in_group(WorldHubController.HUB_GROUP) as WorldHubController
	if hub != null and _hub == null:
		hub.bind_ui_host(self)


## 허브가 부른다(bind_ui_host) — 이 HUD가 보여 줄 허브
func attach_hub(hub: WorldHubController) -> void:
	if _hub == hub:
		return
	_hub = hub
	if _world_id == &"" and hub != null:
		_world_id = hub.get_world_id()
	if hub != null:
		var player: PlayerController = hub.get_player()
		if player != null and not player.focus_target_changed.is_connected(_on_focus_changed):
			player.focus_target_changed.connect(_on_focus_changed)
	refresh()


func detach_hub(hub: WorldHubController) -> void:
	if _hub != hub:
		return
	if hub != null and is_instance_valid(hub):
		var player: PlayerController = hub.get_player()
		if player != null and player.focus_target_changed.is_connected(_on_focus_changed):
			player.focus_target_changed.disconnect(_on_focus_changed)
	_hub = null


## (P6-F1 BUG-0076) 화면 계약 선택 메서드 — 허브가 대화·컷신 중인가(UIManager 모달로 열었든 UIManager 없이 허브가 직접 그렸든 — get_busy).
## UIManager.is_overlay_open이 묻는다(쉬어 가기 카드 미룸)
func has_blocking_overlay() -> bool:
	return _hub != null and is_instance_valid(_hub) and _hub.get_busy() != &""


func get_hub() -> WorldHubController:
	return _hub


## (P6-F1 BUG-0079) 뒤로 규칙(UI_UX_SPEC §2.3-3 — 맨 위 것부터 닫기): 「조작 안내」 카드가 떠 있으면 Esc · Backspace가 ✕와 같이 카드를 닫는다.
## 없으면 false → UIManager.back_unhandled → 허브 handle_back(일시정지)
func handle_back() -> bool:
	if is_controls_card_visible():
		_on_controls_closed()
		return true
	return false


## 모달 열기(대화·컷신·미션 패널 — UIManager에 그 화면이 등록돼 있을 때만, 아니면 null → 허브가 대신 그린다)
func open_overlay(screen_id: StringName, args: Dictionary) -> Control:
	if _ui == null or not _ui.has_screen(screen_id):
		return null
	if UIManager.SCREENS.has(screen_id):
		return _ui.push(screen_id, args)
	return _ui.open_modal(screen_id, args)


func close_overlay(screen_id: StringName) -> void:
	if _ui == null:
		return
	_ui.close_modal(screen_id)


func show_toast(key: String) -> void:
	if _ui != null:
		_ui.show_toast(key)
	elif _services != null and _services.events != null:
		_services.events.toast_requested.emit(key, {})


## 컷신 동안 숨김 · 끝나면 300 ms 페이드(움직임 줄이기면 바로)
func set_hud_visible(on: bool) -> void:
	if _show_tween != null and _show_tween.is_valid():
		_show_tween.kill()
	if not on:
		visible = false
		return
	visible = true
	if _reduce_motion() or not is_inside_tree():
		modulate.a = 1.0
		return
	modulate.a = 0.0
	_show_tween = create_tween()
	_show_tween.tween_property(self, ^"modulate:a", 1.0, SHOW_FADE_SEC)


func show_controls_card() -> void:
	if _controls != null:
		_controls.visible = true


## 대화하는 동안 조작 안내 카드는 비운다(대화 상자 밑으로 끝이 삐져나왔다) — 끝나면 그대로 돌아온다
func set_talking(on: bool) -> void:
	if _controls != null:
		_controls.modulate.a = 0.0 if on else 1.0


func is_controls_card_visible() -> bool:
	return _controls != null and _controls.visible


func _notification(what: int) -> void:
	if (what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_TRANSLATION_CHANGED or what == NOTIFICATION_RESIZED) and _world_map != null:
		_queue_fit()


## (P8-K — BUG-0113 덤) 위 띠 맞춤: 단추에 그림이 생겨 긴 번역(의사 로캘 xx) × Compact에서 오른쪽 묶음이 섬 이름 칩을 더 덮었다(그림 전에도 겹침).
## 월드맵 위 막대와 같은 규칙(WF-03 "위 막대가 넘칠 때"): 다 들어가면 그림 + 글, 넘칠 때만 👕 → 🗺 차례로 그림만(풍선 도움말 = 그 글). ko · en은 큰 글자에서도 글 그대로
func fit_top_band() -> void:
	if _world_map == null or not is_inside_tree() or size.x <= 0.0:
		return
	var rows: Array = [[_boko, KEY_BOKO, BOKO_SIZE], [_world_map, KEY_WORLD_MAP, WORLD_MAP_SIZE]]
	for r: Array in rows:
		var full: Button = r[0]
		full.text = String(r[1])
		full.tooltip_text = ""
		full.custom_minimum_size = r[2] as Vector2
	_world_chip.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_world_chip.custom_minimum_size.x = 0.0
	var left: Control = _pause.get_parent() as Control
	var right: Control = _world_map.get_parent() as Control
	var room: float = size.x - 2.0 * EDGE - float(UiTokens.GAP_M)
	for r2: Array in rows:
		if left.get_combined_minimum_size().x + right.get_combined_minimum_size().x <= room + 0.5:
			return
		var b: Button = r2[0]
		if b.visible:
			b.text = ""
			b.tooltip_text = String(r2[1])
			b.custom_minimum_size = Vector2(float(UiTokens.TARGET_MIN), float(UiTokens.TARGET_MIN))
	var over: float = left.get_combined_minimum_size().x + right.get_combined_minimum_size().x - room
	if over > 0.0:                                                 # 그래도 넘치면 섬 이름 끝을 줄임표로(그 이름은 월드맵 · 섬 카드에 다 보인다)
		var w: float = _world_chip.get_combined_minimum_size().x
		_world_chip.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_world_chip.custom_minimum_size.x = maxf(float(UiTokens.TARGET_MIN), w - ceilf(over))


## 언어 · 테마가 바뀐 틀에는 글 폭이 아직 옛 값일 수 있어(WorldMapScreen._refit_top_bar_next_frame과 같은 까닭) 다음 틀에 한 번 맞춘다
func _queue_fit() -> void:
	if _fit_pending or not is_inside_tree():
		return
	_fit_pending = true
	await get_tree().process_frame
	_fit_pending = false
	if is_inside_tree():
		fit_top_band()


## 섬 이름·코인·미션 추적 카드 다시 그리기
func refresh() -> void:
	if _pause == null:
		return
	var name_key: String = ""
	if _services != null and _services.world_manager != null and _world_id != &"":
		var card: WorldCard = _services.world_manager.get_world_card(_world_id)
		if card != null:
			name_key = card.display_name_key
	_world_chip.text = name_key
	if _world_picture.texture == null:
		_world_picture.texture = UiBuild.world_icon(_services, _world_id, CHIP_ICON_PX)
		_indent(_world_chip, _world_picture.texture != null)
	var coins: int = 0
	if _services != null and _services.save != null:
		coins = _services.save.get_progress_view().get_coins()
	_coins.set_key(KEY_COINS, {"coins": coins})
	_refresh_bells()
	_boko.visible = _ui != null and _ui.has_screen(CHARACTER_SCREEN)
	fit_top_band()
	var track: Dictionary = tracked_mission()
	if track.is_empty():
		_tracker_title.text = KEY_FIND_NPC if _has_new_mission() else KEY_FIND_BOARD
		_tracker_progress.visible = false
	else:
		_tracker_title.text = String(track["title_key"])
		_tracker_progress.visible = true
		_tracker_progress.set_key(KEY_PROGRESS, {"n": int(track["done"]), "m": int(track["total"])})


## 진행 중(수락한) 미션 {mission_id, title_key, done, total} — 없으면 {}
func tracked_mission() -> Dictionary:
	if _services == null or _services.worlds == null or _services.missions == null or _world_id == &"":
		return {}
	var view: ProgressView = _services.save.get_progress_view() if _services.save != null else ProgressView.new()
	for m: MissionDefinition in _services.worlds.list_missions(_world_id):
		if _services.missions.mission_state(m.mission_id) != &"accepted":
			continue
		var done: int = 0
		for sid: StringName in m.stage_ids:
			if view.is_stage_completed(sid):
				done += 1
		return {"mission_id": m.mission_id, "title_key": m.title_key, "done": done, "total": m.stage_ids.size()}
	return {}


## (RB-11) 이 섬에 받을 새 미션(머리 위 !)을 가진 NPC가 있는가 — MissionService.npc_indicator(허브와 같은 값)
func _has_new_mission() -> bool:
	if _services == null or _services.worlds == null or _services.missions == null or _world_id == &"":
		return false
	for m: MissionDefinition in _services.worlds.list_missions(_world_id):
		if _services.missions.npc_indicator(m.npc_id) == &"new":
			return true
	return false


func get_tracker_button() -> Button:
	return _tracker


func get_world_map_button() -> Button:
	return _world_map


func get_pause_button() -> Button:
	return _pause


func get_boko_button() -> Button:
	return _boko


## 🔔 칩(그 월드에 방울이 없으면 숨김) — 시험·진단
func get_bell_chip() -> PanelContainer:
	return _bell_chip


## 바람방울 {n: 주운 수, m: 그 월드 전체} — ProgressionService.hub_collectibles(허브 없이도 같은 값)
func bell_counts() -> Vector2i:
	if _services == null or _services.progression == null or _world_id == &"":
		return Vector2i.ZERO
	var rows: Array[Dictionary] = _services.progression.hub_collectibles(_world_id)
	var n: int = 0
	for row: Dictionary in rows:
		if bool(row.get("collected", false)):
			n += 1
	return Vector2i(n, rows.size())


func _refresh_bells() -> void:
	var c: Vector2i = bell_counts()
	_bell_chip.visible = c.y > 0
	var text: String = "%d/%d" % [c.x, c.y]
	var changed: bool = _bell_count != "" and _bell_count != text
	_bell_count = text
	_bells.set_key(KEY_BELLS, {"count": text})
	if changed and _bell_chip.visible and is_inside_tree() and not _reduce_motion():
		_bell_chip.pivot_offset = _bell_chip.size * 0.5
		var tw: Tween = _bell_chip.create_tween()
		tw.tween_property(_bell_chip, ^"scale", Vector2.ONE * 1.2, POP_SEC * 0.4)
		tw.tween_property(_bell_chip, ^"scale", Vector2.ONE, POP_SEC * 0.6)


func get_prompt_target() -> StringName:
	return _focus_id if _prompt != null and _prompt.visible else &""


func _process(_delta: float) -> void:
	_place_prompt()


## 64×64 아이콘 단추(≡ · ✕) — 아이콘 너비 ICON_BUTTON_ICON_PX로 묶음(UX-R07)
func _icon_button(icon_file: String) -> Button:
	var b: Button = UiBuild.button("", &"IconButton", Vector2(float(UiTokens.TARGET_MIN), float(UiTokens.TARGET_MIN)))
	b.icon = load(ICON_DIR + icon_file) as Texture2D
	b.expand_icon = false
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_constant_override(&"icon_max_width", ICON_BUTTON_ICON_PX)
	return b


## 칩 속 그림(누를 수 없음)
static func _picture(tex: Texture2D, px: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.custom_minimum_size = Vector2(px, px)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## 칩 = [그림][글](그림 다듬기 — 전에는 글만이라 무엇의 수인지 읽어야 알았다). 글은 칩의 바로 아래 자식 그대로 두고(점검 도구 · 시험이 그 길로 읽는다) 왼쪽을 그림만큼 비운다
static func _fill_chip(chip: PanelContainer, picture: TextureRect, words: Label) -> void:
	picture.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	chip.add_child(picture)
	chip.add_child(words)
	_indent(words, picture.texture != null)


static func _indent(words: Label, on: bool) -> void:
	var room := StyleBoxEmpty.new()
	room.content_margin_left = CHIP_ICON_PX + float(UiTokens.GAP_S) if on else 0.0
	words.add_theme_stylebox_override(&"normal", room)


func _build() -> void:
	if _pause != null:
		return
	UiBuild.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# 위 띠 왼쪽: ≡ · 섬 이름
	var left: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	left.name = "TopLeft"
	left.position = Vector2(EDGE, (BAND_HEIGHT - float(UiTokens.TARGET_MIN)) * 0.5)
	_pause = _icon_button("pause.svg")
	_pause.name = "Pause"
	_pause.tooltip_text = "core.ui.hub.pause"
	_pause.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pause.pressed.connect(_on_pause_pressed)
	left.add_child(_pause)
	var chip := PanelContainer.new()
	chip.theme_type_variation = &"HudPanel"
	chip.custom_minimum_size = Vector2(0.0, float(UiTokens.TARGET_MIN))
	_world_chip = UiBuild.label("", &"ChipLabel")
	_world_chip.name = "WorldName"
	_world_chip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_world_picture = _picture(null, CHIP_ICON_PX)
	_fill_chip(chip, _world_picture, _world_chip)
	left.add_child(chip)
	add_child(left)
	# 위 띠 오른쪽: 코인 · 월드맵
	var right: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	right.name = "TopRight"
	right.anchor_left = 1.0
	right.anchor_right = 1.0
	right.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	right.offset_right = -EDGE
	right.offset_left = -EDGE
	right.offset_top = (BAND_HEIGHT - float(UiTokens.TARGET_MIN)) * 0.5
	var coin_chip := PanelContainer.new()
	coin_chip.theme_type_variation = &"HudPanel"
	coin_chip.custom_minimum_size = Vector2(0.0, float(UiTokens.TARGET_MIN))
	_coins = UiBuild.loc_text(KEY_COINS, {"coins": 0}, &"ChipLabel")
	_coins.name = "Coins"
	_coins.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_fill_chip(coin_chip, _picture(load(ICON_DIR + "coin.svg") as Texture2D, CHIP_ICON_PX), _coins)
	right.add_child(coin_chip)
	_bell_chip = PanelContainer.new()
	_bell_chip.name = "BellChip"
	_bell_chip.theme_type_variation = &"HudPanel"
	_bell_chip.custom_minimum_size = Vector2(0.0, float(UiTokens.TARGET_MIN))
	_bells = UiBuild.loc_text(KEY_BELLS, {"count": "0/0"}, &"ChipLabel")
	_bells.name = "Bells"
	_bells.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_fill_chip(_bell_chip, _picture(load(ICON_DIR + "bell.svg") as Texture2D, CHIP_ICON_PX), _bells)
	_bell_chip.visible = false
	right.add_child(_bell_chip)
	_world_map = UiBuild.button(KEY_WORLD_MAP, &"SecondaryButton", WORLD_MAP_SIZE)
	_world_map.name = "WorldMap"
	UiBuild.set_icon(_world_map, "map", ICON_BUTTON_ICON_PX)   # (BUG-0113) 메인 메뉴 「월드맵」과 같은 그림
	_world_map.pressed.connect(_on_world_map_pressed)
	right.add_child(_world_map)
	_boko = UiBuild.button(KEY_BOKO, &"SecondaryButton", BOKO_SIZE)
	_boko.name = "Boko"
	_boko.icon = load(BOKO_ICON) as Texture2D
	_boko.expand_icon = false
	_boko.add_theme_constant_override(&"icon_max_width", ICON_BUTTON_ICON_PX)
	_boko.pressed.connect(_on_boko_pressed)
	_boko.visible = false
	right.add_child(_boko)
	add_child(right)
	# 미션 추적 카드
	_tracker = Button.new()
	_tracker.name = "Tracker"
	_tracker.theme_type_variation = &"SecondaryButton"
	_tracker.position = Vector2(EDGE, BAND_HEIGHT + EDGE)
	_tracker.custom_minimum_size = TRACKER_SIZE
	_tracker.size = TRACKER_SIZE
	_tracker.clip_contents = true
	_tracker.pressed.connect(_on_tracker_pressed)
	# 안쪽 = [아이콘 48][제목 / 진행] — 단추 글자·아이콘을 쓰지 않고 칸을 나눠 겹치지 않게
	var inner: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.offset_left = UiTokens.GAP_M
	inner.offset_right = -UiTokens.GAP_M
	inner.offset_top = UiTokens.GAP_S
	inner.offset_bottom = -UiTokens.GAP_S - UiTokens.LIP * 0.5
	inner.add_child(RoundBadge.with_icon(load(ICON_DIR + "mission.svg") as Texture2D, 56.0, &"sunny", &"line_yellow", 0.6))
	var col: VBoxContainer = UiBuild.vbox(0)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	inner.add_child(col)
	_tracker_title = UiBuild.label(KEY_FIND_NPC, &"ChipLabel")
	_tracker_title.name = "Title"
	_tracker_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tracker_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	col.add_child(_tracker_title)
	_tracker_progress = UiBuild.loc_text(KEY_PROGRESS, {"n": 0, "m": 0}, &"CaptionLabel")
	_tracker_progress.name = "Progress"
	_tracker_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_tracker_progress)
	_tracker.add_child(inner)
	add_child(_tracker)
	# 조작 안내 카드(첫 방문)
	_controls = PanelContainer.new()
	_controls.name = "Controls"
	_controls.theme_type_variation = &"HudPanel"
	_controls.anchor_top = 1.0
	_controls.anchor_bottom = 1.0
	_controls.offset_left = EDGE
	_controls.offset_right = EDGE + CONTROLS_SIZE.x
	_controls.offset_top = -EDGE - CONTROLS_SIZE.y
	_controls.offset_bottom = -EDGE
	_controls.grow_vertical = Control.GROW_DIRECTION_BEGIN   # 내용이 커지면 위로(화면 밖으로 잘리지 않게)
	var crow: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	crow.add_child(RoundBadge.with_icon(load(ICON_DIR + "game.svg") as Texture2D, 56.0, &"sunny", &"line_yellow", 0.66))
	var ccol: VBoxContainer = UiBuild.vbox(0)
	ccol.name = "Lines"
	ccol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ccol.alignment = BoxContainer.ALIGNMENT_CENTER
	var ctext: Label = UiBuild.wrap_label(KEY_CONTROLS, &"BodyLabel")
	ctext.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ctext.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ccol.add_child(ctext)
	var more := HFlowContainer.new()
	more.name = "MoreKeys"
	more.mouse_filter = Control.MOUSE_FILTER_IGNORE
	more.add_theme_constant_override(&"h_separation", UiTokens.GAP_L)
	more.add_theme_constant_override(&"v_separation", 0)
	var rtext: Label = UiBuild.label(KEY_CONTROLS_RUN, &"BodyLabel")
	rtext.name = "RunKey"
	more.add_child(rtext)
	var gtext: Label = UiBuild.label(KEY_CONTROLS_GUIDE, &"BodyLabel")   # (BUG-0079) 길 안내 키
	gtext.name = "GuideKey"
	more.add_child(gtext)
	ccol.add_child(more)
	crow.add_child(ccol)
	var close: Button = _icon_button("close.svg")
	close.name = "Close"
	close.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close.tooltip_text = "core.ui.close"
	close.pressed.connect(_on_controls_closed)
	crow.add_child(close)
	_controls.add_child(crow)
	_controls.visible = false
	add_child(_controls)
	# 상호작용 말풍선(대상 위 — 화면 좌표로 따라감)
	_prompt = PanelContainer.new()
	_prompt.name = "Prompt"
	_prompt.theme_type_variation = &"BubblePanel"
	_prompt.mouse_filter = Control.MOUSE_FILTER_STOP                  # (RB-04) 말풍선 클릭 = 말 걸기
	_prompt.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_prompt.gui_input.connect(_on_prompt_input)
	_prompt.custom_minimum_size = PROMPT_SIZE
	_prompt_text = UiBuild.label(KEY_TALK, &"BodyLabel")
	_prompt_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_prompt.add_child(_prompt_text)
	_prompt.visible = false
	add_child(_prompt)
	_never_take_focus()


## (BUG-0152) 걷는 동안 키는 보코의 것이다: Space = 점프 · Enter = 말하기 · 화살표 = 걷기. 단추가 초점을 갖고 있으면 같은 키가 그 단추도 누른다
## (마우스로 ≡을 누른 뒤 메뉴를 닫으면 Space마다 일시정지가 다시 열렸다). 그래서 이 화면의 것은 초점을 받지 않는다 — 마우스는 그대로 되고,
## 키보드 길은 Esc(일시정지) · G(길 안내)다. 단추가 더 생겨도 지켜지게 하나하나가 아니라 여기서 한꺼번에 끈다.
func _never_take_focus() -> void:
	for n: Node in find_children("*", "Control", true, false):
		var c: Control = n as Control
		if c.focus_mode == Control.FOCUS_ALL or c.focus_mode == Control.FOCUS_CLICK:      # 글의 FOCUS_ACCESSIBILITY(화면 읽기 도구만)는 그대로
			c.focus_mode = Control.FOCUS_NONE


func _place_prompt() -> void:
	if _prompt == null:
		return
	if _focus_id == &"" or _hub == null or not is_instance_valid(_hub) or not visible:
		_prompt.visible = false
		return
	var p: Vector3 = _hub.get_target_bubble_position(_focus_id)
	var cam: Camera3D = _hub.get_viewport().get_camera_3d() if _hub.is_inside_tree() else null
	if cam == null or cam.is_position_behind(p):
		_prompt.visible = false
		return
	var screen: Vector2 = cam.unproject_position(p)   # 뷰포트 2D 좌표 = 이 HUD(전체 화면, 캔버스 층 변환 없음)의 좌표
	var head: Vector2 = cam.unproject_position(p + Vector3.DOWN * PROMPT_HEAD_DROP)
	_prompt.visible = true
	_prompt.position = prompt_spot(screen, head, _prompt.size, size, _prompt_obstacles())


## 말풍선이 덮거나 닿으면 안 되는 것: 위 막대의 칩 · 단추, 길 안내 카드, 조작 안내 카드
func _prompt_obstacles() -> Array[Rect2]:
	var out: Array[Rect2] = [Rect2(0.0, 0.0, size.x, BAND_HEIGHT)]
	for c: Control in [_tracker, _controls]:
		if c != null and c.is_visible_in_tree():
			out.append(c.get_global_rect().grow(float(UiTokens.GAP_S)))
	return out


## (D-193 검토) 말풍선 자리: 머리 위 → 머리 오른쪽 → 왼쪽 가운데 막는 것(blocked)과 겹치지 않는 첫 자리(모두 겹치면 가장 덜 겹치는 곳). 화면 밖으로 나가지 않는다.
## above = 머리 위 점, head = 머리 가운데(화면 좌표)
static func prompt_spot(above: Vector2, head: Vector2, sz: Vector2, view: Vector2, blocked: Array[Rect2]) -> Vector2:
	var aside: float = maxf(PROMPT_ASIDE, (head.y - above.y) * 0.8)
	var best := Vector2.ZERO
	var least: float = INF
	for at: Vector2 in [above - Vector2(sz.x * 0.5, sz.y + UiTokens.GAP_S), head + Vector2(aside, -sz.y * 0.5), head - Vector2(aside + sz.x, sz.y * 0.5)]:
		var spot := Vector2(clampf(at.x, EDGE, maxf(EDGE, view.x - EDGE - sz.x)), clampf(at.y, EDGE, maxf(EDGE, view.y - EDGE - sz.y)))
		var over: float = spot.distance_to(at) * 4.0                      # 화면 안으로 밀린 만큼도 나쁘다(머리에서 멀어진다)
		for r: Rect2 in blocked:
			over += Rect2(spot, sz).intersection(r).get_area()
		if over < least:
			least = over
			best = spot
		if over <= 0.0:
			break
	return best


func _on_focus_changed(target_id: StringName) -> void:
	_focus_id = target_id
	if _prompt_text != null:
		var is_npc: bool = _hub != null and _hub.get_npc(target_id) != null
		_prompt_text.text = KEY_TALK if is_npc else KEY_USE
	_place_prompt()


func _on_progress_changed(_change: ProgressChange) -> void:
	refresh()


## (RB-04) 말풍선 왼쪽 클릭 → 그 대상과 상호작용(허브가 거리·대화 중·모달을 판정)
func _on_prompt_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb == null or mb.button_index != MOUSE_BUTTON_LEFT or not mb.pressed:
		return
	_prompt.accept_event()
	if _hub != null and is_instance_valid(_hub) and _focus_id != &"":
		_hub.use_target(_focus_id)


func _on_pause_pressed() -> void:
	if _services != null and _services.game != null:
		_services.game.set_overlay(GameState.Overlay.PAUSED, true)


func _on_world_map_pressed() -> void:
	if _services != null and _services.game != null:
		_services.game.open_world_map()


## 👕 → 보코 상태(꾸미기 탭) — 허브 HUD 위에 push(UI_UX_SPEC §2.1 "P6 새 화면" 표)
func _on_boko_pressed() -> void:
	open_overlay(CHARACTER_SCREEN, {"tab": CHARACTER_TAB})


func _on_tracker_pressed() -> void:
	if _hub != null and is_instance_valid(_hub):
		_hub.toggle_guide()


func _on_controls_closed() -> void:
	_controls.visible = false


func _reduce_motion() -> bool:
	if _services == null or _services.settings == null:
		return false
	return bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))
