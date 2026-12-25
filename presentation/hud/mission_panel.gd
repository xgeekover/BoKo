class_name MissionPanel
extends Control
## 미션 패널 `mission_panel`(UI_UX_SPEC §2.1 #5 · WF-07 — 탐험·퍼즐 공용 모달). 구현 P4-R(단계 3).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3).
## args = {offer: MissionOffer, mode: &"offer" | &"review", stage_id: StringName}(offer = 허브 대화 뒤·스테이지 선택의 「시작!」, review = 퍼즐 📜 다시 보기).
##   stage_id가 비면 offer.next_stage_id. offer가 없으면(퍼즐 📜) 그 스테이지의 미션(WorldRegistry.get_mission_for_stage)으로 그린다.
## 진행은 MissionService.accept·GameManager.enter_stage로만 바꾼다(R-19 — 저장·세션을 직접 만지지 않는다).
## (P6-I0 — CR-EX-1 · Q-EX-1) args "start_mission"(Callable `(mission_id, stage_id) -> bool` — 허브 WorldHubController.start_mission)이 있으면 「시작!」은
##   그것을 부른다(수락 → 처음 받은 미션이면 mission_intro 컷신 → 스테이지 — MODULE_SYSTEM §6.2 "미션 수락 직후"). 참이면 닫는다(허브가 컷신을 틀며 먼저
##   닫았어도 무해). 없으면(스테이지 선택 · 퍼즐 📜) 예전 길 그대로(처음이면 accept → enter_stage).
## 내용(WF-07): NPC 얼굴(그 NPC의 3D 리그 초상 — PortraitView, 틀 = 친구 색, D-193) · NPC 이름표 · 미션 제목 · "스테이지 n / 전체"(mission.stage_ids 안 위치) ·
##   스테이지 설명(briefing) · 할 일 = 목표 칩(아이콘 + 목표 label_key 또는 core.goal.<type>.summary — 누를 수 없음) · 보상 = 첫 성공 기본 보상 행
##   (아직 못 깬 스테이지만 — 🪙·✨, 스테이지 rewards.first_clear가 있으면 그 칸, 없으면 Core rewards.json 행 그대로: 도전 스테이지는 challenge 행 —
##   더하지 않는다, 메모 N-R) + 최고 기록 ★(칠한 별/테두리 별 — 모양으로) · "도전: 블록 n개 이하로 별 셋!"(n = par.blocks — U-UX-13, §5.8) ·
##   배우는 것 = learning.objectives 제목(최대 2).
## 단추: offer = [나중에](닫기) · [시작! ▶](주 행동 — 처음이면 MissionService.accept(mission) → GameManager.enter_stage(stage)). 잠긴 미션
##   (state locked)은 시작 비활성 + "아직 열리지 않았어." · review = [계속하기 ▶] 하나(닫기 — 실행 일시정지는 퍼즐 화면이 열 때 걸고, 자동 재개하지
##   않는다 §6.13). 오른쪽 위 ✕(아이콘만 허용 목록 — 닫기) · Esc = 닫기. 초점 = 주 행동, 「시작!」이 비활성이면 「나중에」(P4-FP RB-08 — FH 몫 지적,
##   파일 소유가 FP라 FP가 고침).

const MODAL_W: float = 1040.0
const FACE_PX: float = 176.0
const GOAL_CHIP: Vector2 = Vector2(236.0, 76.0)
const CHIP_TEXT_W: float = 152.0                  # 목표 칩 글 너비(글이 길면 낱말 사이에서 두 줄이 되게 _fit_chips가 고른다)
const CHIP_TEXT_MAX: float = 210.0
const HEAD_W: float = 150.0                       # 절 머리(할 일 · 보상 · 배우는 것) 칸 — 내용은 그 오른쪽에 줄 맞춤(긴 언어면 가장 긴 머리에 맞춘다)
const START_SIZE: Vector2 = Vector2(320.0, 88.0)
const LATER_SIZE: Vector2 = Vector2(200.0, 80.0)
const MAX_OBJECTIVES: int = 2
const ICON_UI: String = "res://assets/ui/icons/ui/"
const ICON_EDITOR: String = "res://assets/ui/icons/editor/"
const REWARDS_PATH: String = "progression/rewards.json"

var _services: AppServices = null
var _ui: UIManager = null
var _offer: MissionOffer = null
var _start_mission: Callable = Callable()   # (P6-I0 CR-EX-1) 허브가 넘긴 미션 시작(수락 → 시작 컷신 → 스테이지)
var _mode: StringName = &"offer"
var _stage_id: StringName = &""
var _stage: StageDefinition = null
var _mission: MissionDefinition = null
var _primary: Button = null
var _shown: Dictionary = {}
## (P4-I2 — w1ui (a)) 화면 높이 안전망(보상 화면 N-R09와 같은 꼴): 몸통만 세로로 넘기고 단추 줄은 늘 보인다.
## (Core 0.2.1 — CD-6 기존 결함, P5-I CD-I-1) 넘기는 몸통 = 머리·할 일까지. 보상·배우는 것은 몸통 밖(단추 줄 위)에 늘 보인다 — 전에는 넷이 한 몸통이라
## 목표 칩이 여럿·길면(Compact 1280×720 · xx · 큰 글자 — W2 s06 · W3 s03·s05·s07·s09·s10 · W4 s11) 보상 줄이 카드 아래로 밀려 넘겨야만 보였다
## (UX-A08 — 보상 줄은 카드·화면 안). 차례(WF-07: 머리 · 할 일 · 보상 · 배우는 것 · 단추)는 그대로
var _card: PanelContainer = null
var _body: ScrollContainer = null
var _fixed: Control = null
var _buttons: Control = null
var _face: PortraitView = null
var _tag: PanelContainer = null
var _heads: Array[Label] = []
var _rules: Array[ColorRect] = []
var _chip_labels: Array[Label] = []


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_offer = args.get("offer", null) as MissionOffer
	_mode = StringName(String(args.get("mode", "offer")))
	if _mode != &"review":
		_mode = &"offer"
	_stage_id = StringName(String(args.get("stage_id", "")))
	var sm: Variant = args.get("start_mission", null)
	_start_mission = sm as Callable if sm is Callable else Callable()
	if _stage_id == &"" and _offer != null:
		_stage_id = _offer.next_stage_id
	var reg: WorldRegistry = services.worlds if services != null else null
	if reg != null and _stage_id != &"":
		_stage = reg.get_stage(_stage_id)
	_mission = _offer.mission if _offer != null else null
	if _mission == null and reg != null and _stage_id != &"":
		_mission = reg.get_mission_for_stage(_stage_id)
	_build()


func bind_ui(ui: UIManager) -> void:
	_ui = ui


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):
		return
	if _primary != null and not _primary.disabled:
		_primary.grab_focus()
	else:
		var later: Button = find_child("Later", true, false) as Button   # (P4-FP RB-08) 「시작!」이 비활성(잠김·다음 없음)이면 「나중에」에 초점 — Tab·Enter가 일한다
		if later != null:
			later.grab_focus()
	_clamp_body.call_deferred()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_inside_tree():
		_clamp_body.call_deferred()            # 창 크기·UI 배율이 바뀌면 다시(글 길이·글자 크기는 몸통 최소 크기 신호로)
	elif what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_ENTER_TREE:
		_paint()
		_align_heads.call_deferred()
		_fit_chips.call_deferred()
	elif what == NOTIFICATION_TRANSLATION_CHANGED:
		_align_heads.call_deferred()
		_fit_chips.call_deferred()


func handle_back() -> bool:
	_close()
	return true


## 지금 보인 것(시험·진단): mode · state · mission_id · stage_id · progress [n, total] · goals(목표 종류) · preview {coins, xp}(없으면 {}) ·
## best_stars · challenge(par 블록 수, 없으면 -1) · objectives(제목 키) · actions(단추 이름) · primary · start_enabled
func get_shown() -> Dictionary:
	return _shown.duplicate(true)


# ------------------------------------------------------------------ 조립

func _build() -> void:
	name = "MissionPanel"
	UiBuild.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(UiBuild.dim())
	var card := PanelContainer.new()
	card.name = "Card"
	card.theme_type_variation = &"ModalPanel"
	card.custom_minimum_size = Vector2(MODAL_W, 0.0)
	_card = card
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	box.name = "Box"
	card.add_child(box)
	_body = ScrollContainer.new()
	_body.name = "Body"
	_body.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body.focus_mode = Control.FOCUS_NONE
	box.add_child(_body)
	var content: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	content.name = "Content"
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_child(content)
	content.add_child(_header())
	content.add_child(_rule())
	content.add_child(_section("core.ui.mission.todo", _goals_row(), "Todo"))
	content.minimum_size_changed.connect(_clamp_body, CONNECT_DEFERRED)      # 언어·글자 크기로 몸통 길이가 바뀌면 다시
	var fixed: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)                 # (0.2.1 — CD-6) 늘 보이는 칸: 보상 · 배우는 것
	fixed.name = "Fixed"
	_fixed = fixed
	fixed.add_child(_rule())
	fixed.add_child(_section("core.ui.mission.reward", _reward_row(), "Reward"))
	var learn: Control = _learn_row()
	if learn != null:
		fixed.add_child(_rule())
		fixed.add_child(_section("core.ui.mission.learn", learn, "Learn"))
	var gap := Control.new()                                                # 단추 줄 위 숨 쉴 틈
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fixed.add_child(gap)
	fixed.minimum_size_changed.connect(_clamp_body, CONNECT_DEFERRED)
	box.add_child(fixed)
	_buttons = _buttons_row()
	box.add_child(_buttons)
	add_child(UiBuild.centered(card))
	_shown["mode"] = String(_mode)
	_shown["state"] = String(_offer.state) if _offer != null else ""
	_shown["mission_id"] = String(_mission.mission_id) if _mission != null else ""
	_shown["stage_id"] = String(_stage_id)


## 몸통 높이 = min(내용, 화면 − 위아래 여백 GAP_L − 카드 테두리·여백 − 늘 보이는 칸(보상·배우는 것) − 단추 줄 − 줄 사이) — 넘치면 몸통(머리·할 일)만
## 넘겨 본다(카드가 화면 안 · 보상 줄은 늘 보임)
func _clamp_body() -> void:
	if _body == null or _card == null or not is_inside_tree():
		return
	var content: Control = _body.get_child(0) as Control
	var view: Vector2 = get_viewport_rect().size
	var sb: StyleBox = _card.get_theme_stylebox(&"panel")
	var pad: float = sb.get_minimum_size().y if sb != null else 0.0
	var fixed_h: float = _fixed.get_combined_minimum_size().y + float(UiTokens.GAP_M) if _fixed != null else 0.0
	var avail: float = view.y - 2.0 * UiTokens.GAP_L - pad - fixed_h - _buttons.get_combined_minimum_size().y - float(UiTokens.GAP_M)
	_body.custom_minimum_size.y = maxf(0.0, minf(content.get_combined_minimum_size().y, avail))


func _header() -> Control:
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	row.name = "Header"
	var npc: NpcDefinition = _npc()
	_face = PortraitView.create(_services, npc, FACE_PX)
	_face.name = "NpcFace"
	_face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_face.set_reduce_motion(_reduce_motion())
	row.add_child(_face)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	var top: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	top.name = "Who"
	col.add_child(top)
	if npc != null and not npc.name_key.is_empty():
		_tag = PanelContainer.new()
		_tag.name = "NameTag"
		_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var who: Label = UiBuild.label(npc.name_key, &"ChipLabel")
		who.name = "NpcName"
		_tag.add_child(who)
		top.add_child(_tag)
	var title: Label = UiBuild.label(_mission.title_key if _mission != null else (_stage.title_key if _stage != null else ""), &"TitleLabel")
	title.name = "MissionTitle"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(title)
	var prog: Array = _progress()
	_shown["progress"] = prog
	if not prog.is_empty():
		var p: LocText = UiBuild.loc_text("core.ui.banner.mission_progress", {"n": int(prog[0]), "total": int(prog[1])}, &"CaptionLabel")
		p.name = "Progress"
		p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(p)
	top.visible = top.get_child_count() > 0
	if _stage != null and not _stage.briefing_key.is_empty():
		var brief: Label = UiBuild.wrap_label(_stage.briefing_key, &"BodyLabel")
		brief.name = "Briefing"
		col.add_child(brief)
	row.add_child(col)
	var said: Array[Label] = []                                            # (P6-ED N-ED-08) 🔊 자리 — 읽을 문장 = 미션 제목 + 한 줄(그려진 번역)
	for n: String in ["MissionTitle", "Briefing"]:
		var l: Label = col.get_node_or_null(NodePath(n)) as Label
		if l != null:
			said.append(l)
	var slot := SpeakSlot.new(func() -> String: return SpeakSlot.join_drawn(said))
	row.add_child(slot)
	if _services != null:                                                  # (P6-ED 1b CR-AX-2) AX 🔊 단추 — 원천 = 미션 제목 + 한 줄(화면 글)
		var src: Array[Control] = []
		for l: Label in said:
			src.append(l)
		slot.mount(SpeakButton.create(_services, src))
	var close: Button = UiBuild.button("", &"IconButton", Vector2(64.0, 64.0))
	close.name = "Close"
	close.icon = load(ICON_UI + "close.svg") as Texture2D
	close.expand_icon = true
	close.tooltip_text = "core.ui.close"
	close.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	close.pressed.connect(_close)
	row.add_child(close)
	return row


## 한 절 = [머리 | 내용] 한 줄 — 머리 칸 너비를 맞춰 내용이 한 줄로 선다(세로 자리를 아껴 작은 창에서도 할 일이 잘리지 않게)
func _section(head_key: String, body: Control, node_name: String) -> Control:
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	row.name = node_name
	var head: Label = UiBuild.label(head_key, &"MessageLabel")
	head.name = "Head"
	head.custom_minimum_size.x = HEAD_W
	head.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.minimum_size_changed.connect(_align_heads, CONNECT_DEFERRED)
	_heads.append(head)
	row.add_child(head)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(body)
	return row


## 절 머리 칸을 가장 긴 머리 글에 맞춘다(언어 · 글자 크기가 바뀌면 다시)
func _align_heads() -> void:
	var w: float = HEAD_W
	for h: Label in _heads:
		var px: int = h.get_theme_font_size(&"font_size")
		w = maxf(w, ceilf(h.get_theme_font(&"font").get_string_size(tr(h.text), HORIZONTAL_ALIGNMENT_LEFT, -1.0, px).x) + 2.0)
	for h: Label in _heads:
		if not is_equal_approx(h.custom_minimum_size.x, w):
			h.custom_minimum_size.x = w


## 목표 칩 글: 한 줄이면 그 너비, 길면 **낱말 사이에서** 가장 고르게 두 줄로 나뉘는 너비(엔진은 한글을 글자 사이에서도 끊는다 — "건네주 / 기").
## 엔진은 줄 끝 빈칸까지 너비에 넣으므로 첫 줄은 빈칸을 더해 잰다. 두 줄로도 길면(긴 언어) 기본 너비에서 엔진 줄바꿈
func _fit_chips() -> void:
	for l: Label in _chip_labels:
		var px: int = l.get_theme_font_size(&"font_size")
		var line: String = AutoFit.shown_text(l)
		var w: float = ceilf(AutoFit.text_width(l, line, px)) + 2.0
		if w > CHIP_TEXT_W:
			var words: PackedStringArray = line.split(" ", false)
			var best: float = INF
			for k: int in range(1, words.size()):
				var head: String = " ".join(words.slice(0, k)) + " "
				var need: float = maxf(AutoFit.text_width(l, head, px), AutoFit.text_width(l, " ".join(words.slice(k)), px))
				if AutoFit.text_width(l, head + words[k].left(1), px) > need + 2.0:     # 첫 줄에 자리가 남으면 다음 낱말의 첫 글자가 끌려 올라온다
					best = minf(best, need)
			if best <= CHIP_TEXT_MAX:
				w = ceilf(best) + 2.0
			elif w > CHIP_TEXT_MAX:
				w = CHIP_TEXT_W
		if not is_equal_approx(l.custom_minimum_size.x, w):
			l.custom_minimum_size.x = w


## 절 사이 옅은 줄
func _rule() -> Control:
	var line := ColorRect.new()
	line.name = "Rule"
	line.custom_minimum_size.y = float(UiTokens.BORDER)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.color = UiTokens.BORDER_SOFT
	_rules.append(line)
	return line


## 테마 색(고대비)에 맞춰 이름표 · 줄 · 카드 테두리를 칠한다 — 카드 테두리 = 친구 색
func _paint() -> void:
	if _card == null:
		return
	var hc: bool = BlockView.is_high_contrast(self)
	var c: Color = _face.get_color()
	for r: ColorRect in _rules:
		r.color = BlockView.pal(self, &"border")
	if _tag != null:
		_tag.add_theme_stylebox_override(&"panel", PortraitView.tag_box(c, hc))
	var frame := get_theme_stylebox(&"panel", &"ModalPanel") as StyleBoxFlat
	if hc or frame == null or _npc() == null:
		_card.remove_theme_stylebox_override(&"panel")
		return
	frame = frame.duplicate() as StyleBoxFlat
	frame.border_color = c.darkened(0.06)
	frame.set_border_width_all(4)
	frame.border_width_bottom = UiTokens.LIP + 2
	_card.add_theme_stylebox_override(&"panel", frame)


func _reduce_motion() -> bool:
	if _services == null or _services.settings == null or not _services.settings.is_loaded():
		return false
	return bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))


## 목표 칩(아이콘 48 + 글 — 누를 수 없음): 목표 label_key가 있으면 그것, 없으면 core.goal.<type>.summary
func _goals_row() -> Control:
	var row := HFlowContainer.new()
	row.name = "Goals"
	row.add_theme_constant_override(&"h_separation", UiTokens.GAP_M)
	row.add_theme_constant_override(&"v_separation", UiTokens.GAP_S)
	var types: Array = []
	if _stage != null:
		var goal_list: Variant = (_stage.goals as Dictionary).get("list", [])
		if goal_list is Array:
			for g: Variant in goal_list:
				if not (g is Dictionary):
					continue
				var type: StringName = StringName(String((g as Dictionary).get("type", "")))
				types.append(String(type))
				var key: String = TopBar.summary_key_of(g as Dictionary)
				row.add_child(_chip("Goal%d" % (types.size() - 1), ICON_UI + String(TopBar.GOAL_ICONS.get(type, "flag")) + ".svg", key,
						TopBar.summary_args_of(g as Dictionary)))
	_shown["goals"] = types
	return row


## (P6-ED) args가 있으면(Core 요약 resource_at_least 양) 글 = LocText(키 + 인수 — 언어가 바뀌면 다시), 없으면 예전처럼 키 라벨
func _chip(node_name: String, icon: String, key: String, args: Dictionary = {}) -> Control:
	var chip := PanelContainer.new()
	chip.name = node_name
	chip.theme_type_variation = &"ChipPanel"
	chip.custom_minimum_size = GOAL_CHIP
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(_icon(icon, 44.0))
	var l: Label = UiBuild.label(key, &"BodyLabel") if args.is_empty() else UiBuild.loc_text(key, args, &"BodyLabel")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = CHIP_TEXT_W
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_chip_labels.append(l)
	h.add_child(l)
	chip.add_child(h)
	return chip


## 보상 줄: (아직 못 깬 스테이지면) 첫 성공 보상 🪙·✨ + 최고 기록 별 3 + "도전" 한 줄
func _reward_row() -> Control:
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	col.name = "RewardBox"
	var row: HFlowContainer = _flow()                                       # 긴 언어 · 큰 글자면 다음 줄로 넘어간다(카드 밖으로 나가지 않게)
	row.name = "Row"
	var best: int = 0
	if _services != null and _services.save != null and _stage_id != &"":
		best = _services.save.get_progress_view().get_stage_best_stars(_stage_id)
	_shown["best_stars"] = best
	var preview: Dictionary = {}
	var completed: bool = _services != null and _services.save != null and _stage_id != &"" \
			and _services.save.get_progress_view().is_stage_completed(_stage_id)
	if not completed and _stage != null:
		preview = first_clear_preview(_services, _stage)
	_shown["preview"] = preview
	if not preview.is_empty():
		row.add_child(_amount("Coins", ICON_EDITOR + "coin.svg", "core.ui.reward.coins", int(preview.get("coins", 0))))
		row.add_child(_amount("Xp", ICON_EDITOR + "sparkle.svg", "core.ui.reward.xp", int(preview.get("xp", 0))))
	var stars: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	stars.name = "Best"
	stars.add_child(UiBuild.label("core.ui.mission.best", &"CaptionLabel"))
	for i: int in range(3):
		stars.add_child(_icon(ICON_UI + ("banner_star.svg" if i < best else "star_outline.svg"), 40.0))
	row.add_child(stars)
	col.add_child(row)
	var par_b: int = _stage.par_blocks() if _stage != null else -1
	_shown["challenge"] = par_b
	if par_b > 0:
		var ch: LocText = UiBuild.loc_text("core.ui.banner.mission_challenge", {"n": par_b}, &"BodyLabel")
		ch.name = "Challenge"
		ch.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART                 # (0.2.1 — CD-6) 긴 언어에서도 카드 안 폭(ModalPanel 좌우 여백 = GAP_XL)
		ch.custom_minimum_size.x = MODAL_W - 2.0 * UiTokens.GAP_XL - HEAD_W * 2.0
		col.add_child(ch)
	return col


func _flow() -> HFlowContainer:
	var f := HFlowContainer.new()
	f.add_theme_constant_override(&"h_separation", UiTokens.GAP_L)
	f.add_theme_constant_override(&"v_separation", UiTokens.GAP_S)
	return f


func _amount(node_name: String, icon: String, key: String, value: int) -> Control:
	var h: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	h.name = node_name
	h.add_child(_icon(icon, 40.0))
	h.add_child(UiBuild.loc_text(key, {"n": value}, &"BodyLabel"))
	return h


## 첫 성공 기본 보상 행 {coins, xp}(보상 화면이 실제로 주는 값은 RewardCalculator — 이것은 미리보기 한 줄): 스테이지 rewards.first_clear의 칸이
## 있으면 그 칸, 없으면 Core rewards.json의 first_clear(도전 스테이지 = first_clear_challenge). 별 보너스는 더하지 않는다. 못 읽으면 {}
static func first_clear_preview(services: AppServices, stage: StageDefinition) -> Dictionary:
	if stage == null:
		return {}
	var row: Dictionary = {}
	if services != null and services.core_data != null:
		var read: TextReadResult = services.core_data.read_core_data(REWARDS_PATH)
		if read != null and read.status == &"ok":
			var parsed: Variant = JSON.parse_string(read.text)
			if parsed is Dictionary:
				var r: Result = RewardTable.from_dict(parsed as Dictionary)
				if r.ok:
					var table: RewardTable = r.value
					row = (table.first_clear_challenge if stage.kind == &"challenge" else table.first_clear).duplicate()
	var over: Variant = stage.stage_rewards().get("first_clear", null)
	if over is Dictionary:
		for k: String in ["coins", "xp"]:
			if (over as Dictionary).has(k):
				row[k] = (over as Dictionary)[k]
	if not row.has("coins") and not row.has("xp"):
		return {}
	return {"coins": int(row.get("coins", 0)), "xp": int(row.get("xp", 0))}


## 배우는 것: learning.objectives 제목(최대 2)
func _learn_row() -> Control:
	var keys: Array = []
	if _stage != null and _services != null and _services.worlds != null:
		for id: StringName in _stage.learning_objectives:
			var obj: LearningObjective = _services.worlds.get_objective(id)
			if obj != null and not obj.title_key.is_empty():
				keys.append(obj.title_key)
			if keys.size() >= MAX_OBJECTIVES:
				break
	_shown["objectives"] = keys
	if keys.is_empty():
		return null
	var row: HFlowContainer = _flow()
	row.name = "Objectives"
	for k: Variant in keys:
		row.add_child(UiBuild.label(String(k), &"BodyLabel"))
	return row


func _buttons_row() -> Control:
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_XL)
	row.name = "Buttons"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var actions: Array = []
	if _mode == &"review":
		var cont: Button = _button("Continue", "core.ui.continue", "continue.svg", ICON_UI, true)
		cont.pressed.connect(_close)
		row.add_child(cont)
		_primary = cont
		actions.append("continue")
	else:
		var locked: bool = _offer != null and _offer.state == &"locked"
		if locked:
			var note: LocText = UiBuild.loc_text("core.ui.banner.mission_locked", {}, &"BodyLabel")
			note.name = "Locked"
			row.add_child(note)
		var later: Button = _button("Later", "core.ui.mission.later", "back.svg", ICON_UI, false)   # (BUG-0113) 하던 곳으로
		later.pressed.connect(_close)
		row.add_child(later)
		var start: Button = _button("Start", "core.ui.mission.start", "next.svg", ICON_EDITOR, true)
		start.disabled = locked or _stage_id == &""
		start.pressed.connect(_on_start)
		row.add_child(start)
		_primary = start
		actions.append_array(["later", "start"])
	_shown["actions"] = actions
	_shown["primary"] = String(_primary.name)
	_shown["start_enabled"] = _mode == &"offer" and not _primary.disabled
	return row


func _button(node_name: String, key: String, icon: String, icon_dir: String, primary: bool) -> Button:
	var b: Button = UiBuild.button(key, &"PrimaryButton" if primary else &"SecondaryButton", START_SIZE if primary else LATER_SIZE)
	b.name = node_name
	if not icon.is_empty():
		b.icon = load(icon_dir + icon) as Texture2D
		b.add_theme_constant_override(&"icon_max_width", 40)
		b.add_theme_constant_override(&"h_separation", UiTokens.GAP_S)
	return b


# ------------------------------------------------------------------ 동작

## 시작!: 처음(available)이면 MissionService.accept → GameManager.enter_stage(T7). 진입이 받아들여지면 닫는다(전환이 화면을 바꾼다)
func _on_start() -> void:
	if _services == null or _services.game == null or _stage_id == &"":
		return
	if _start_mission.is_valid() and _mission != null:
		if bool(_start_mission.call(_mission.mission_id, _stage_id)):
			_close()
		return
	if _offer != null and _offer.state == &"available" and _mission != null and _services.missions != null:
		var acc: Result = _services.missions.accept(_mission.mission_id)
		if not acc.ok:
			return
	var r: Result = _services.game.enter_stage(_stage_id)
	if r.ok:
		_close()


func _close() -> void:
	if _ui != null:
		_ui.close_modal(&"mission_panel")
	elif get_parent() != null:
		queue_free()


# ------------------------------------------------------------------ 보조

func _npc() -> NpcDefinition:
	if _mission == null or _services == null or _services.worlds == null:
		return null
	return _services.worlds.get_npc(_mission.npc_id)


## [n, total] — 이 스테이지가 미션의 몇 번째인가(없으면 [])
func _progress() -> Array:
	if _mission == null or _stage_id == &"":
		return []
	var i: int = _mission.stage_ids.find(_stage_id)
	return [] if i < 0 else [i + 1, _mission.stage_ids.size()]


func _icon(path: String, px: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(path) as Texture2D
	t.custom_minimum_size = Vector2(px, px)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t
