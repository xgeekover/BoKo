class_name StageSelectScreen
extends Control
## 스테이지 선택 `stage_select`(UI_UX_SPEC §2.1 #3 · WF-05) — P4-U 단계 3. push 화면(월드맵 📋 · 허브 모험 게시판에서).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3). args = {world_id}(없으면 지금 월드 → 첫 월드 카드).
## 데이터 = StageManager.list_stage_cards(world_id)(잠금 = UnlockEvaluator.stage_status — P4-A) + **WorldManager.check_enter(world_id)**
##   (이번 실행 unavailable — Queen D-074 Q-P4-2 · ARCHITECTURE §5.14.10 PS-3: StageManager에 WorldManager 의존을 더하지 않으므로 화면이 함께 본다).
## 구성(WF-05): 위 막대(← 뒤로 · 섬 이름 · 제목 · ⭐ 합/최대) · 미션별 묶음(미션 제목 + 상태 배지(아이콘 + 글) · 스테이지 타일) · 아래 안내 줄.
## 타일(200×200, Compact 160×168): 번호 · 제목 · 별 3칸(★/☆ 아이콘) · 표식(🎓 튜토리얼 · 👑 도전 금테 · 🔒 잠김 · 「새로」 처음 하는 열린 타일).
##   열린 타일 누름 = 미션 패널 모달(`mission_panel` {offer = **그 타일 미션의 제안**, mode = &"offer", stage_id}) → 「시작!」은
##   미션 패널(P4-R)이 GameManager.enter_stage로. (P6-F1 BUG-0071 — WF-05 "스테이지 타일" 행 `mission_panel`(그 스테이지 offer)) 미션 NPC의 지금 제안
##   (MissionService.get_offer)이 타일 미션이면 그것, 아니면(끝낸 미션 — NPC는 다음 미션으로 넘어감 · 같은 NPC의 뒤 미션) 타일 미션의 제안을 같은 꼴로
##   (_offer_for — 상태 = MissionService.mission_state: 끝냈으면 completed = 다시 하기, 「시작!」이 다른 미션을 수락하지 않음). 잠긴 타일 누름 = 아무 일 없음 + 🔒 흔들림(움직임 줄이기면 깜빡) + 아래 안내 줄에 남은 조건
##   (꾸중 문구 없음 — WF-05). 섬에 지금 들어갈 수 없으면(world_unavailable) 모든 타일을 잠긴 것처럼 + 쉬는 중 안내.
## 주 행동 없음(WF-05 — 타일마다 같은 무게) → UX-A06 NO_PRIMARY 표에 근거와 함께. 흐름·저장 쓰기를 부르지 않는다(R-19).
## 긴 제목(P4-FH D-090 — 의사 로캘 xx 모듈 문장·큰 글자에서 타일 제목이 3줄이 돼 2줄만 보였다): 제목은 줄 수 제한 없이 다 보인다(말줄임 없음 — 캡션 22 px는
##   더 줄일 수 없다) · 타일 높이 = 기본(200 · Compact 168) 이상, 안 내용(번호·「도전」·제목·별)이 다 들어가는 높이(타일 밖으로 넘쳐 그려지지 않게 — _fit_tile).
##   보통 제목(ko ≤ 12 · en ≤ 28자)은 기본 높이 안 — 길어지는 것은 큰 글자·의사 로캘에서만.

const TILE_REGULAR := Vector2(200.0, 200.0)
const TILE_COMPACT := Vector2(160.0, 168.0)
const STAR_ICON_SIZE := Vector2(32.0, 32.0)
const MARK_ICON_SIZE := Vector2(36.0, 36.0)
const ICON_DIR: String = "res://assets/ui/icons/ui/"
const TOP_BUTTON_SIZE := Vector2(160.0, 64.0)

var _services: AppServices = null
var _ui: UIManager = null
var _world_id: StringName = &""
var _world_open: bool = false
var _cards: Array[StageCard] = []
var _tiles: Dictionary = {}               # stage_id → Button
var _groups: VBoxContainer = null
var _hint: LocText = null
var _back: Button = null
var _compact: bool = false


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_world_id = StringName(String(args.get("world_id", "")))
	if _world_id == &"" and services.game != null:
		_world_id = services.game.get_current_world_id()
	if _world_id == &"" and services.world_manager != null:
		var all: Array[WorldCard] = services.world_manager.list_world_cards()
		if not all.is_empty():
			_world_id = all[0].world_id
	UiBuild.full_rect(self)
	add_child(UiBuild.sky())
	var margin := MarginContainer.new()
	UiBuild.full_rect(margin)
	for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		margin.add_theme_constant_override(side, UiTokens.GAP_XL)
	add_child(margin)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	margin.add_child(col)
	col.add_child(_build_top_bar())
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	col.add_child(scroll)
	_groups = UiBuild.vbox(UiTokens.GAP_L)
	_groups.name = "Groups"
	_groups.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_groups)
	_hint = UiBuild.loc_text("", {}, &"BodyLabel")
	_hint.name = "Hint"
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_hint)
	refresh()


func bind_ui(ui: UIManager) -> void:
	_ui = ui
	ui.layout_mode_changed.connect(_on_layout_mode_changed)
	_on_layout_mode_changed(ui.get_layout_mode())


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):   # F6 단독 실행(§4.3-3)
		return
	for c: StageCard in _cards:
		if c.unlocked and _world_open and not c.completed:
			(_tiles[c.stage_id] as Button).grab_focus()
			return
	_back.grab_focus()


## ← · Esc: push 화면이라 UIManager가 pop(false를 돌려 맡긴다)
func handle_back() -> bool:
	return false


## 카드를 다시 읽어 다시 그린다(보상·진행이 바뀐 뒤 — 시험도 부른다)
func refresh() -> void:
	_cards = []
	_world_open = false
	if _services.stage_manager != null and _world_id != &"":
		_cards = _services.stage_manager.list_stage_cards(_world_id)
	if _services.world_manager != null and _world_id != &"":
		_world_open = _services.world_manager.check_enter(_world_id).ok
	_rebuild()


# ------------------------------------------------------------------------------------------------ 시험·진단(공개 읽기)
func get_world_id() -> StringName:
	return _world_id


func get_tile(stage_id: StringName) -> Button:
	return _tiles.get(stage_id, null) as Button


func get_tile_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for c: StageCard in _cards:
		out.append(c.stage_id)
	return out


## 타일에 들어갈 수 있는가 = StageManager 잠금(카드 unlocked) ∧ WorldManager.check_enter(이번 실행 진입 가능)
func is_enterable(stage_id: StringName) -> bool:
	var c: StageCard = _card(stage_id)
	return c != null and c.unlocked and _world_open


## 타일 별 칸 중 채운 별 수(그린 아이콘으로 센다 — 화면이 보이는 값)
func get_tile_stars(stage_id: StringName) -> int:
	var t: Button = get_tile(stage_id)
	if t == null:
		return -1
	var n: int = 0
	for s: Node in t.find_children("Star*", "TextureRect", true, false):
		if bool((s as TextureRect).get_meta(&"filled", false)):
			n += 1
	return n


## 타일 표식 이름들(lock · cap · crown · new)
func get_tile_marks(stage_id: StringName) -> PackedStringArray:
	var t: Button = get_tile(stage_id)
	var out := PackedStringArray()
	if t == null:
		return out
	for m: Node in t.find_children("Mark_*", "", true, false):
		out.append(String(m.name).trim_prefix("Mark_"))
	out.sort()
	return out


func get_hint_key() -> String:
	return _hint.get_key()


func press_tile(stage_id: StringName) -> void:
	_on_tile_pressed(stage_id)


# ------------------------------------------------------------------------------------------------ 만들기
func _build_top_bar() -> HBoxContainer:
	var bar: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	bar.name = "TopBar"
	_back = UiBuild.button("core.ui.back", &"SecondaryButton", TOP_BUTTON_SIZE)
	_back.name = "Back"
	UiBuild.set_icon(_back, "back")
	_back.pressed.connect(_on_back)
	bar.add_child(_back)
	var w: RegisteredWorld = _services.worlds.get_world(_world_id) if _services.worlds != null else null
	var world_name: Label = UiBuild.label(w.manifest.display_name if w != null else "", &"HeadingLabel")
	world_name.name = "WorldName"
	world_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(world_name)
	var title: Label = UiBuild.label("core.ui.stage.title", &"TitleLabel")
	title.name = "Title"
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(spacer)
	bar.add_child(_icon("star", MARK_ICON_SIZE))
	var total := Label.new()
	total.name = "StarTotal"
	total.theme_type_variation = &"HeadingLabel"
	total.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	total.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(total)
	return bar


func _rebuild() -> void:
	for c: Node in _groups.get_children():
		_groups.remove_child(c)
		c.queue_free()
	_tiles.clear()
	var total: Label = find_child("StarTotal", true, false) as Label
	var earned: int = 0
	for c: StageCard in _cards:
		earned += c.best_stars
	if total != null:
		total.text = "%d/%d" % [earned, 3 * _cards.size()]
	_hint.set_key("")
	if _cards.is_empty():
		_groups.add_child(UiBuild.wrap_label("core.ui.notice.no_world", &"BodyLabel"))
		return
	if not _world_open:
		_hint.set_key("core.module.resting.title")
	var w: RegisteredWorld = _services.worlds.get_world(_world_id) if _services.worlds != null else null
	var order: Array[StringName] = []
	var by_mission: Dictionary = {}
	for c: StageCard in _cards:
		if not by_mission.has(c.mission_id):
			by_mission[c.mission_id] = []
			order.append(c.mission_id)
		(by_mission[c.mission_id] as Array).append(c)
	for mid: StringName in order:
		_groups.add_child(_mission_group(mid, by_mission[mid] as Array, w))


## 미션 묶음: 머리(미션 제목 · 상태 배지 아이콘 + 글) + 타일 흐름
func _mission_group(mission_id: StringName, cards: Array, w: RegisteredWorld) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "Mission_" + (String(mission_id).replace(".", "_") if mission_id != &"" else "none")
	panel.theme_type_variation = &"CardPanel"
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	panel.add_child(col)
	if mission_id != &"":
		var head: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
		head.name = "Head"
		var m: MissionDefinition = w.world.find_mission(mission_id) if w != null and w.world != null else null
		var title: Label = UiBuild.label(m.title_key if m != null else String(mission_id), &"HeadingLabel")
		title.name = "MissionTitle"
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(title)
		var state: StringName = _services.missions.mission_state(mission_id) if _services.missions != null else &"locked"
		if state != &"none":
			var badge_icon: String = {&"locked": "lock", &"completed": "check", &"accepted": "play"}.get(state, "mission") as String
			head.add_child(_icon(badge_icon, MARK_ICON_SIZE))
			var badge: Label = UiBuild.label("core.ui.mission.state." + String(state), &"BodyLabel")
			badge.name = "MissionState"
			badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			head.add_child(badge)
		col.add_child(head)
	var flow := HFlowContainer.new()
	flow.name = "Tiles"
	flow.add_theme_constant_override("h_separation", UiTokens.GAP_M)
	flow.add_theme_constant_override("v_separation", UiTokens.GAP_M)
	col.add_child(flow)
	for c: Variant in cards:
		var card: StageCard = c as StageCard
		var tile: Button = _make_tile(card)
		flow.add_child(tile)
		_tiles[card.stage_id] = tile
	return panel


func _make_tile(c: StageCard) -> Button:
	var enterable: bool = c.unlocked and _world_open
	var b := Button.new()
	b.name = "Tile_" + String(c.stage_id).get_slice(".", 1)
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = TILE_COMPACT if _compact else TILE_REGULAR
	b.theme_type_variation = &"SelectedButton" if c.kind == &"challenge" and enterable else &"SecondaryButton"
	b.pressed.connect(_on_tile_pressed.bind(c.stage_id))
	b.focus_entered.connect(_on_tile_focused.bind(c.stage_id))
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	col.name = "Content"
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	UiBuild.full_rect(col)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(col)
	col.minimum_size_changed.connect(_fit_tile.bind(b))
	# (D-090) 번호 줄 = 흐름 칸 — 「도전」 글이 타일 폭보다 길면(en "Challenge" · xx) 다음 줄로(타일 밖으로 넘치지 않게, 높이는 _fit_tile)
	var top := HFlowContainer.new()
	top.name = "Top"
	top.alignment = FlowContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override(&"h_separation", UiTokens.GAP_S)
	top.add_theme_constant_override(&"v_separation", 0)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	if not enterable:
		top.add_child(_mark("lock"))
	elif c.kind == &"tutorial":
		top.add_child(_mark("cap"))
	elif c.kind == &"challenge":
		top.add_child(_mark("crown"))
	var number := Label.new()
	number.name = "Number"
	number.theme_type_variation = &"TitleLabel"
	number.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	number.text = str(c.number)
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(number)
	if c.kind == &"challenge":
		# (D-090) 「도전」 = 번호 아래 제 줄(줄바꿈 — 한 낱말이 타일 폭보다 길어도 타일 밖으로 넘치지 않게)
		var ch: Label = UiBuild.wrap_label("core.ui.stage.challenge", &"CaptionLabel")
		ch.name = "Challenge"
		ch.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(ch)
	var title: Label = UiBuild.wrap_label(c.title_key, &"CaptionLabel")
	title.name = "Title"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.max_lines_visible = -1                 # (D-090) 다 보인다 — 타일이 높이를 맞춘다
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(title)
	var stars: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	stars.name = "StarRow"
	stars.alignment = BoxContainer.ALIGNMENT_CENTER
	stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if enterable and not c.completed:
		var nw: Label = UiBuild.label("core.ui.stage.new", &"CaptionLabel")
		nw.name = "Mark_new"
		nw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stars.add_child(nw)
	else:
		for i: int in range(3):
			var filled: bool = i < c.best_stars
			var s: TextureRect = _icon("star" if filled else "star_outline", STAR_ICON_SIZE)
			s.name = "Star%d" % i
			s.set_meta(&"filled", filled)
			stars.add_child(s)
	col.add_child(stars)
	return b


## (D-090) 타일 높이 = 기본 크기 이상 + 안 내용(Content)의 최소 높이 — 언어·글자 크기·배치가 바뀌면 내용 최소 크기가 바뀌며 다시 불린다
func _fit_tile(b: Button) -> void:
	if b == null or not is_instance_valid(b):
		return
	var base: Vector2 = TILE_COMPACT if _compact else TILE_REGULAR
	var col: Control = b.get_node_or_null(^"Content") as Control
	var need: float = col.get_combined_minimum_size().y if col != null else 0.0
	var want := Vector2(base.x, maxf(base.y, ceilf(need)))
	if not b.custom_minimum_size.is_equal_approx(want):
		b.custom_minimum_size = want


func _mark(icon: String) -> TextureRect:
	var r: TextureRect = _icon(icon, MARK_ICON_SIZE)
	r.name = "Mark_" + icon
	return r


func _card(stage_id: StringName) -> StageCard:
	for c: StageCard in _cards:
		if c.stage_id == stage_id:
			return c
	return null


# ------------------------------------------------------------------------------------------------ 입력
func _on_tile_pressed(stage_id: StringName) -> void:
	var c: StageCard = _card(stage_id)
	if c == null:
		return
	if not (c.unlocked and _world_open):
		_show_lock_hint(c)
		UiMotion.shake(get_tile(stage_id), _reduce_motion())
		return
	if _ui == null:
		return
	var offer: MissionOffer = null
	if c.mission_id != &"" and _services.missions != null:
		offer = _offer_for(stage_id)
	_ui.open_modal(&"mission_panel", {"offer": offer, "mode": &"offer", "stage_id": stage_id})


## (P6-F1 BUG-0071) 타일 미션의 제안(머리 주석). NPC의 지금 제안이 같은 미션이면 그대로, 아니면 MissionService.get_offer와 같은 필드로
## (npc_id · mission · state = mission_state · next_stage_id = 이 타일 · locked면 unlock 없이 — 패널은 「시작!」을 끈다). 미션 없음 = null
func _offer_for(stage_id: StringName) -> MissionOffer:
	var ms: MissionService = _services.missions
	var m: MissionDefinition = ms.mission_for_stage(stage_id)
	if m == null:
		return null
	var npc_offer: MissionOffer = ms.get_offer(m.npc_id)
	if npc_offer.mission != null and npc_offer.mission.mission_id == m.mission_id:
		return npc_offer
	var o := MissionOffer.new()
	o.npc_id = m.npc_id
	o.mission = m
	o.state = ms.mission_state(m.mission_id)
	o.next_stage_id = stage_id
	return o


func _on_tile_focused(stage_id: StringName) -> void:
	var c: StageCard = _card(stage_id)
	if c != null and not (c.unlocked and _world_open):
		_show_lock_hint(c)
	elif _world_open:
		_hint.set_key("")


## 잠긴 타일의 남은 조건 한 줄(섬이 쉬는 중이면 그 안내)
func _show_lock_hint(c: StageCard) -> void:
	if not _world_open:
		_hint.set_key("core.module.resting.title")
		return
	if c.unlock != null and not c.unlock.unmet.is_empty():
		var ul: Dictionary = WorldMapModel.unlock_line(c.unlock.unmet[0], _services.worlds)
		_hint.set_key(String(ul["key"]), ul["args"] as Dictionary, ul["key_args"] as PackedStringArray)
	else:
		_hint.set_key("core.ui.map.state.locked")


func _on_back() -> void:
	if _ui != null:
		_ui.pop()


func _reduce_motion() -> bool:
	return _services != null and _services.settings != null \
			and bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))


func _on_layout_mode_changed(mode: UIManager.LayoutMode) -> void:
	var compact: bool = mode == UIManager.LayoutMode.COMPACT
	if compact == _compact:
		return
	_compact = compact
	for k: Variant in _tiles.keys():
		(_tiles[k] as Button).custom_minimum_size = TILE_COMPACT if _compact else TILE_REGULAR
		_fit_tile(_tiles[k] as Button)


func _icon(icon: String, sz: Vector2) -> TextureRect:
	var r := TextureRect.new()
	r.texture = _tex(icon)
	r.custom_minimum_size = sz
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func _tex(icon: String) -> Texture2D:
	var path: String = ICON_DIR + icon + ".svg"
	return load(path) as Texture2D if ResourceLoader.exists(path) else null
