class_name TopBar
extends Control
## 퍼즐 화면 상단 바(UI_UX_SPEC §4.3·§4.4·§4.8 — P3-V): ≡ 일시정지(아이콘만 허용 §1.5) · 제목 블록(스테이지 제목 + 미션 한 줄) ·
## 목표 칩(아이콘 + 진행 "{current}/{required}", 툴팁 core.goal.<type>.summary — R 112×64 최대 4 / C 96×64 최대 3, 넘치면 마지막 칩 "+n") ·
## 보상 미리보기(R 192 — 최고 별 ☆☆☆ · 첫 클리어 코인 🪙 +n, 누르면 미션 패널) · 📜 미션 · 📖 배움 노트(C는 core.ui.guide.short).
## 미션 패널(WF-07)·배움 노트(WF-13)는 아직 화면 표에 없다 → 그 화면이 UIManager에 생기기 전까지 버튼은 비활성(눌러도 아무 일 없는 버튼을 두지 않는다).
## 배치: 오른쪽 묶음(배움·미션·보상 자리)은 오른쪽 끝에서, 왼쪽은 ≡ → 제목 → 목표 칩. 버튼 글자가 85 %로도 안 들어가면 칸을 넓히고 제목이 줄어든다.
## (P3-J — Queen D-065 R-β B18) Compact에서 미션 줄이 말줄임(…)될 때만 제목 블록 전체가 누를 수 있는 단추(BriefingButton)가 되고, 한 번 누르면
##   제목 블록 아래에 미션 전문 팝오버(BriefingPopover — 줄바꿈, 다시 누르기·팝오버 누르기·바깥 누르기·Esc = 닫힘)가 열린다. 말줄임은 이때만 허용(§9.1·§4.4 예외).
## (P8-H — BUG-0103) 목표 칩을 누르면 ① 같은 팝오버가 칩 아래에 그 목표 문장으로 열리고(툴팁 글 — 키보드·터치에서도. "+n" 칩 = 묶인 목표 모두, 한 줄씩)
##   ② goal_chip_pressed(목표 번호들) → 보드의 그 칸이 반짝인다(BoardOverlay.show_goals). 전에는 신호를 듣는 곳이 없어 눌러도 아무 일이 없었다.
## (P8-H — §4.3·§4.8 보상 미리보기) bind_stage(서비스, 스테이지, 목표 칩이 부를 곳) = 화면이 스테이지를 열 때 한 줄. 별·코인 값과 "이미 깬 스테이지는 코인 없음"은
##   미션 패널과 같은 규칙(MissionPanel.first_clear_preview · ProgressView) — 진행이 바뀌면(첫 성공 뒤 「다시 하기」) 다시 읽는다. **미션 줄이 먼저다**:
##   보상 자리를 주면 미션 줄이 두 줄이 되거나 글자가 작아지거나 목표 칩이 줄어드는 조합(긴 말·큰 글자)에서는 미리보기를 그리지 않는다(미션 패널에 같은 값).
##   Compact = 언제나 숨김.
## (P8-J — §4.1 · §4.3 · WF-06 "섬 이름 · 3 제목") **섬 이름과 스테이지 번호** = 제목 줄 앞의 섬 그림(P8-M: 그 섬의 `map.icon`) + 이름, 그리고 제목과 같은 글자의 번호(스테이지 선택 타일의 번호와
##   같은 StageCard.number). 누르는 것이 아니라서 칩 모양이 아니다. 제목 줄에서 **제목이 지금 글자 크기 그대로 들어가고 남는 자리에만** 놓는다 — 번호가 먼저고
##   (짧고, 아이가 "3번"으로 찾는다) 섬 이름은 그다음. 안 들어가면 그리지 않는다. 그래서 미션 줄 · 목표 칩 · 제목 글자 · 보상 미리보기는 둘이 있으나 없으나 똑같다.
## (P8-M — BUG-0119 · §6.14 "목표 진행" · §6.11-1) **목표 칩의 반응**: 진행 숫자가 늘면 그 칩이 한 번 튀어 오른다(BUMP → 1, 300 ms). 마지막 목표가 채워져 목표가 모두 이뤄지면
##   칩이 왼쪽부터 150 ms 간격으로 ✔로 뒤집힌다(그림 = 체크, 숫자는 그대로). 다시 하나라도 풀리면(깃발에서 벗어남 · 처음 자리로) 바로 예전 그림. 움직임 줄이기 = 튀지 않고
##   흐렸다 또렷해짐(150 ms) · 뒤집지 않고 차례로 그림만 바뀜. 그림만 움직인다(offset_transform_visual_only) — 칩의 자리 · 누를 곳 64 px은 그대로.
## (P8-M — BUG-0132 · §6.8 `goals_not_met` 줄) shake_goals(목표 번호들): 못 이룬 목표의 칩("+n" 칩은 묶인 것 가운데 하나라도)이 좌우로 흔들린다(§7.7 — 3회 × 6 px, 300 ms). 움직임
##   줄이기 = 흔들지 않고 보드의 반짝과 같은 시간(OverlayMarks.GOAL_SEC) 동안 주황 테두리. 이룬 목표의 칩은 그대로.
## (0.5.0 검토) **목표 칩의 너비 = 그 칩이 가질 수 있는 가장 넓은 숫자**(widest_text — 0 ~ 채울 값 가운데, 칸은 ✔ 그림까지). 전에는 처음 글("0/20")로 칸을 잡아 달리는 동안 "18/20"이 "18/2"로 잘렸다.
##   칸 · 글자 크기를 처음부터 그 글로 정하므로 숫자가 자라도 이웃이 움직이지 않는다.
## (0.5.0 검토) **Compact 미션 줄도 다 보인다**: ① 정본 칸 516보다 길면 목표 칩 오른쪽의 빈자리만큼 제목 블록을 넓힌다(칩은 그만큼 오른쪽으로) ② 모자라면(영어 · 큰 글자의 긴 문장)
##   칩 · 미션 · 배움 단추의 그림을 작게(_slim — 글자는 그대로). 출시 스테이지 44개는 ko · en · 큰 글자 모두 여기까지로 한 줄이다. 말줄임 + 누르면 전문(B18)은 그래도 안 들어가는 글
##   (의사 로케일 · 새 모듈의 아주 긴 문장)에만 남는다.

signal pause_pressed()
signal mission_pressed()
signal guide_pressed()
## 그 칩이 뜻하는 목표 번호들(스테이지 goals.list 차례 — 보통 하나, "+n" 칩은 묶인 목표 모두)
signal goal_chip_pressed(goal_indices: PackedInt32Array)

const BAR_H: Dictionary = {"regular": 88, "compact": 72}
const ITEM_H: int = 64
const MARGIN: Dictionary = {"regular": 16, "compact": 12}
const GAP: Dictionary = {"regular": 16, "compact": 12}
const TITLE_MAX_W: Dictionary = {"regular": 760, "compact": 516}
const TITLE_MIN_W: int = 240
const CHIP_W: Dictionary = {"regular": 112, "compact": 96}
const CHIP_MAX: Dictionary = {"regular": 4, "compact": 3}
## 보상 미리보기 칸(R 192 — 최고 별·첫 클리어 코인, 코인이 없으면 내용 너비). Compact = 숨김(미션 패널에서 봄 — §4.4)
const REWARD_W: Dictionary = {"regular": 192, "compact": 0}
const REWARD_STAR_PX: int = 30
const REWARD_COIN_PX: int = 30
const MISSION_W: Dictionary = {"regular": 128, "compact": 104}
const GUIDE_W: Dictionary = {"regular": 168, "compact": 120}
const ICON_PX: int = 40
const GUIDE_KEYS: Dictionary = {"regular": "core.ui.guide", "compact": "core.ui.guide.short"}
const GOAL_ICONS: Dictionary = {
	&"reach": "flag", &"collect_all": "gem", &"collect_count": "gem", &"deliver": "package", &"activate_all": "power",
	&"entity_state": "toggle", &"resource_at_least": "fuel",
}
const EDITOR_HAND: String = "res://assets/ui/icons/editor/hand.svg"      # (0.4.0) 스튜디오 「판 고치기」 · 「스튜디오로」
const STUDIO_ICON: String = "res://assets/ui/icons/ui/studio.svg"
const GOAL_SUMMARY: Dictionary = {
	&"reach": "core.goal.reach.summary", &"collect_all": "core.goal.collect_all.summary",
	&"collect_count": "core.goal.collect_count.summary", &"deliver": "core.goal.deliver.summary",
	&"activate_all": "core.goal.activate_all.summary", &"entity_state": "core.goal.entity_state.summary",
	&"resource_at_least": "core.goal.resource_at_least.summary",
}
const ICON_DIR: String = "res://assets/ui/icons/ui/"
const COIN_ICON: String = "res://assets/ui/icons/editor/coin.svg"          # 미션 패널 보상 줄과 같은 그림
const POPOVER_MIN_W: float = 360.0
const WORLD_ICON_PX: float = 28.0          # 섬 이름 앞 그림
const WORLD_GAP: float = 14.0              # 섬 이름 ↔ 번호 · 제목
const BUMP: float = 1.16                   # 숫자가 늘 때 칩이 튀는 배율(이웃 칩과의 틈 안)
const FLIP_GAP_SEC: float = 0.15           # 칩과 칩 사이(§6.11-1)
const FLIP_SEC: float = 0.24               # 칩 하나가 뒤집히는 시간
const DONE_ICON: String = "check"
const META_OUTLINED: StringName = &"goal_outlined"
const NUMBER_GAP: float = 10.0             # 스테이지 번호 ↔ 제목
const CHIP_ICON_PX: int = ICON_PX - 8
const SLIM_ICON_PX: int = 28               # (0.5.0) 미션 줄 자리가 모자랄 때: 미션 · 배움 단추의 그림 · 목표 칩의 그림
const SLIM_CHIP_ICON_PX: int = 24
const SLIM_GAP: int = 4

var pause_button: Button = null
var briefing_button: Button = null         # 미션 줄이 말줄임일 때만 보임 — 누르면 전문 팝오버(B18)
var briefing_popover: PanelContainer = null
var mission_button: Button = null
var guide_button: Button = null
var title_block: Control = null
var reward_slot: Button = null             # 보상 미리보기 — 누르면 미션 패널(mission_pressed)

var _mode: String = "regular"
var _title: Label = null
var _title_key: String = ""
var _title_args: Dictionary = {}           # (0.4.0) 스튜디오 제목 낱말 키
var _world_icon: TextureRect = null        # (P8-J) 섬 이름(제목 줄 맨 앞)
var _world_name: Label = null
var _number: Label = null                  # (P8-J) 스테이지 번호(제목 바로 앞)
var _briefing: Label = null
var _chips_box: Control = null
var _chips: Array[Button] = []
var _goals: Array[Dictionary] = []         # {type, current, required, label_key}
var _done: bool = false                    # (P8-M) 목표가 모두 이뤄졌다
var _flipped: int = 0                      # ✔로 뒤집힌 칩 수(왼쪽부터)
var _flip_tween: Tween = null
var _outline_tween: Tween = null           # (P8-M) 못 이룬 목표의 테두리가 사라질 때(움직임 줄이기)
var _layout_ok: bool = true
var _slim: bool = false                    # (0.5.0) 그림을 작게 그리는 중인가(Compact · 긴 미션 줄)
var _popover_text: Label = null
var _popover_owner: Button = null          # 지금 팝오버를 연 단추(미션 줄 · 목표 칩)
var _popover_x: float = 0.0                # 그 단추의 왼쪽 끝(화면 안으로 당기기 전)
var _services: AppServices = null          # (P8-H) 보상 미리보기 값(bind_stage)
var _stage: StageDefinition = null
var _reward_row: HBoxContainer = null
var _reward_stars: Array[TextureRect] = []
var _reward_coin: TextureRect = null
var _reward_coins: Label = null
var _reward: Dictionary = {}               # {best: 0~3, coins: n(-1 = 그리지 않음)} — 빈 사전 = 스테이지를 모름


func _init() -> void:
	name = "TopBar"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	pause_button = UiBuild.button("", &"IconButton")
	pause_button.name = "Pause"
	pause_button.icon = _icon("pause")
	pause_button.tooltip_text = "core.ui.pause"
	pause_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_button.expand_icon = false
	pause_button.pressed.connect(pause_pressed.emit)
	add_child(pause_button)
	title_block = Control.new()                 # 두 줄을 직접 놓는다(줄 높이 계산이 컨테이너 정렬 시점에 기대지 않게)
	title_block.name = "TitleBlock"
	title_block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title_block)
	_title = UiBuild.label("", &"MessageLabel")
	_title.name = "Title"
	_title.clip_text = true
	title_block.add_child(_title)
	_world_icon = _reward_icon("WorldIcon", _icon("island"), int(WORLD_ICON_PX))
	_world_icon.visible = false
	title_block.add_child(_world_icon)
	_world_name = UiBuild.label("", &"CaptionLabel")
	_world_name.name = "WorldName"
	_world_name.visible = false
	_world_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_block.add_child(_world_name)
	_number = UiBuild.label("", &"MessageLabel")
	_number.name = "StageNumber"
	_number.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED            # 숫자만
	_number.visible = false
	_number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_block.add_child(_number)
	_briefing = UiBuild.label("", &"BodyLabel")
	_briefing.name = "Briefing"
	_briefing.clip_text = true
	title_block.add_child(_briefing)
	briefing_button = UiBuild.button("", &"")
	briefing_button.name = "BriefingButton"
	briefing_button.flat = true
	briefing_button.tooltip_text = "core.ui.mission"
	briefing_button.visible = false
	briefing_button.pressed.connect(toggle_briefing)
	add_child(briefing_button)
	briefing_popover = PanelContainer.new()
	briefing_popover.name = "BriefingPopover"
	briefing_popover.theme_type_variation = &"BubblePanel"
	briefing_popover.mouse_filter = Control.MOUSE_FILTER_STOP
	briefing_popover.visible = false
	briefing_popover.gui_input.connect(_on_popover_input)
	briefing_popover.minimum_size_changed.connect(_fit_popover, CONNECT_DEFERRED)
	_popover_text = UiBuild.label("", &"BodyLabel")
	_popover_text.name = "Text"
	_popover_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_popover_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	briefing_popover.add_child(_popover_text)
	add_child(briefing_popover)
	_chips_box = Control.new()
	_chips_box.name = "GoalChips"
	_chips_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_chips_box)
	_build_reward()
	mission_button = UiBuild.button("core.ui.mission", &"SecondaryButton")
	mission_button.name = "Mission"
	mission_button.icon = _icon("mission")
	mission_button.clip_text = true
	mission_button.pressed.connect(mission_pressed.emit)
	add_child(mission_button)
	guide_button = UiBuild.button("core.ui.guide", &"SecondaryButton")
	guide_button.name = "Guide"
	guide_button.icon = _icon("guide")
	guide_button.clip_text = true
	guide_button.pressed.connect(guide_pressed.emit)
	add_child(guide_button)
	_set_slim(false)
	pause_button.add_theme_constant_override("icon_max_width", ICON_PX)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_render_title()
		for i: int in range(_chips.size()):
			_render_chip(i)
		close_briefing()                        # 팝오버 문장은 연 순간의 언어 — 닫고 새 언어로 다시 열게
	if (what == NOTIFICATION_TRANSLATION_CHANGED or what == NOTIFICATION_THEME_CHANGED) and is_inside_tree():
		relayout.call_deferred()


## 스테이지 정보(제목·미션 한 줄 키 + 목표 목록 — StageDefinition.goals.list 원본, DATA_MODEL §7.5)
func set_stage(title_key: String, briefing_key: String, goals: Array[Dictionary]) -> void:
	_title_key = title_key
	_title_args = {}
	_render_title()
	_briefing.text = briefing_key
	_briefing.visible = not briefing_key.is_empty()
	_goals = goals.duplicate(true)
	_set_done(false)
	_rebuild_chips()
	if is_inside_tree():
		relayout()


## (0.4.0 — ADR-0029) 스튜디오 스테이지: 제목 = 낱말 두 개("{look} {place}" — 값은 글 키). 미션이 없으므로 그 자리는 돌아가는 단추다 — 풀어 보는 중 = 「판 고치기」,
## 해 보는 중 = 「스튜디오로」(막혔을 때 멈춤 메뉴를 찾아야만 나갈 수 있으면 아이가 갇힌다)
func set_studio(title_args: Dictionary, fixing: bool) -> void:
	_title_args = title_args.duplicate()
	_render_title()
	mission_button.text = "core.ui.studio_fix" if fixing else "core.ui.pause.to_studio"
	mission_button.icon = load(EDITOR_HAND if fixing else STUDIO_ICON) as Texture2D
	if is_inside_tree():
		relayout()


func _render_title() -> void:
	if _title_args.is_empty():
		_title.text = _title_key
		return
	var words: Dictionary = {}
	for k: String in _title_args.keys():
		words[k] = tr(String(_title_args[k]))
	_title.text = tr(_title_key).format(words)


## 목표 진행 갱신(goal_progress — P4 목표 칩 연결 · P3-H). 화면이 실행을 반영할 때마다 부른다 — 같은 값이면 아무것도 안 함
func set_goal_progress(index: int, current: int, required: int) -> void:
	if index < 0 or index >= _goals.size():
		return
	var before: int = int(_goals[index].get("current", 0))
	if before == current and int(_goals[index].get("required", 1)) == required:
		return
	_goals[index]["current"] = current
	_goals[index]["required"] = required
	_render_chip(index)
	if index < _chips.size() and is_inside_tree() and not _fit_chip(index):
		relayout()                               # 어림보다 긴 숫자(연료를 100 넘게 모음 …) — 숫자를 자르느니 칸을 넓힌다
	if current > before and index < _chips.size() and _is_run_shown():      # 처음 자리에서 값이 채워지는 것(연료 목표)은 이룬 것이 아니다
		_bump_chip(_chips[index])
	_set_done(_goals.all(func(g: Dictionary) -> bool: return int(g.get("current", 0)) >= int(g.get("required", 1))))


## 그 칩이 ✔로 뒤집혔는가(시험 · 진단)
func is_chip_done(i: int) -> bool:
	return i < _flipped


## (0.5.0) 그 목표의 진행 글이 가질 수 있는 가장 넓은 꼴: 지금 값이 0 ~ 채울 값(연료 남기기는 채울 값보다 많이 갖고 시작한다 — 두 자리까지)일 때. 숫자마다 너비가 다르므로("4"가 "1"보다
## 넓다) 칩 글꼴로 재서 고른다
func widest_text(goal: Dictionary) -> String:
	var required: int = int(goal.get("required", 1))
	var top: int = maxi(required, int(goal.get("current", 0)))
	if StringName(String(goal.get("type", ""))) == &"resource_at_least":
		top = maxi(top, 99)
	var wide: String = "0"
	if not _chips.is_empty():
		var px: int = AutoFit.base_size(_chips[0])
		for d: int in range(1, mini(top, 9) + 1):
			if AutoFit.text_width(_chips[0], str(d), px) > AutoFit.text_width(_chips[0], wide, px):
				wide = str(d)
	return tr("core.ui.goal.progress").format({"current": wide.repeat(str(top).length()), "required": required})


## 목표 칩 그림. 건네주기는 받을 물건의 그림(0.4.0 — 친구가 열쇠를 바라는데 소포 그림이면 아이가 엉뚱한 것을 찾는다). 섬은 모두 소포라 그대로
static func goal_icon_of(goal: Dictionary) -> String:
	var item: String = String(goal.get("item", ""))
	return item if item == "key" or item == "gem" else String(GOAL_ICONS.get(StringName(String(goal.get("type", ""))), "flag"))


func get_goal_chips() -> Array[Button]:
	return _chips.duplicate()


## (P8-H) 화면이 스테이지를 열 때(set_stage 뒤) 한 번: 보상 미리보기 값의 원천 + 목표 칩을 누르면 부를 곳(on_goal(목표 번호들: PackedInt32Array) —
## BoardOverlay.show_goals). 다시 부르면 그 스테이지로 바꾼다(같은 곳을 두 번 잇지 않는다)
func bind_stage(services: AppServices, stage: StageDefinition, on_goal: Callable = Callable()) -> void:
	_services = services
	_stage = stage
	_world_name.text = world_name_key(services, stage)
	var own: Texture2D = UiBuild.world_icon(services, services.worlds.get_stage_world_id(stage.stage_id), WORLD_ICON_PX) \
			if stage != null and services != null and services.worlds != null else null
	_world_icon.texture = own if own != null else _icon("island")          # (P8-M) 그 섬의 그림(없으면 예전 섬 그림)
	_number.text = stage_number_text(services, stage)
	if on_goal.is_valid() and not goal_chip_pressed.is_connected(on_goal):
		goal_chip_pressed.connect(on_goal)
	if services != null and services.events != null and not services.events.progress_changed.is_connected(_on_progress_changed):
		services.events.progress_changed.connect(_on_progress_changed)
	refresh_reward()


## (P8-H) 보상 미리보기 값을 다시 읽는다 — 최고 별 = 저장된 기록, 코인 = 첫 성공 보상(이미 깬 스테이지면 없음 — 미션 패널과 같은 규칙)
func refresh_reward() -> void:
	_reward = reward_of(_services, _stage)
	_render_reward()
	if is_inside_tree():
		relayout()


## 지금 보상 미리보기 값 {best, coins}(coins −1 = 코인 줄 없음 · 빈 사전 = 스테이지를 모름) — 보이는지는 reward_slot.visible
func get_reward() -> Dictionary:
	return _reward.duplicate()


## (P8-J) 그 스테이지가 있는 섬의 이름 키(탐험 HUD와 같은 월드 카드의 이름). 모르면 ""
static func world_name_key(services: AppServices, stage: StageDefinition) -> String:
	if stage == null or services == null or services.worlds == null or services.world_manager == null:
		return ""
	var id: StringName = services.worlds.get_stage_world_id(stage.stage_id)
	var card: WorldCard = services.world_manager.get_world_card(id) if id != &"" else null
	return card.display_name_key if card != null else ""


## (P8-J) 스테이지 번호 = 스테이지 선택 타일과 같은 값(StageManager의 카드 — 여기서 따로 세지 않는다). 모르면 ""
static func stage_number_text(services: AppServices, stage: StageDefinition) -> String:
	if stage == null or services == null or services.stage_manager == null:
		return ""
	var card: StageCard = services.stage_manager.get_stage_card(stage.stage_id)
	return str(card.number) if card != null else ""


## 미션 패널 보상 줄(MissionPanel._reward_row)과 같은 값·같은 규칙
static func reward_of(services: AppServices, stage: StageDefinition) -> Dictionary:
	if stage == null or services == null or Ids.namespace_of(String(stage.stage_id)) == StudioStageBuilder.NAMESPACE:
		return {}
	var out: Dictionary = {"best": 0, "coins": -1}
	var completed: bool = false
	if services.save != null:
		out["best"] = clampi(services.save.get_progress_view().get_stage_best_stars(stage.stage_id), 0, 3)
		completed = services.save.get_progress_view().is_stage_completed(stage.stage_id)
	if not completed:
		var preview: Dictionary = MissionPanel.first_clear_preview(services, stage)
		if not preview.is_empty():
			out["coins"] = int(preview.get("coins", 0))
	return out


## 키보드 정지점 순서(화면 루트 Tab 사슬 — §5.11): ≡ → (말줄임이면) 미션 줄 → 목표 칩 → (보이면) 보상 미리보기 → 미션 → 배움 노트
func focus_order() -> Array[Control]:
	var out: Array[Control] = [pause_button, briefing_button]
	for c: Button in _chips:
		out.append(c)
	out.append(reward_slot)
	out.append(mission_button)
	out.append(guide_button)
	return out


## 미션 줄이 말줄임(…)인가(Compact에서 다 안 들어갈 때만 — 그때 BriefingButton이 보인다)
func is_briefing_ellipsized() -> bool:
	return _briefing.visible and bool(_briefing.get_meta(&"ellipsis_by_design", false))


## 미션 전문 팝오버 열기/닫기(말줄임일 때만 열린다 — B18)
func toggle_briefing() -> void:
	if briefing_popover.visible and _popover_owner == briefing_button:
		close_briefing()
		return
	if not is_briefing_ellipsized():
		return
	var w: float = maxf(title_block.size.x, POPOVER_MIN_W)
	_open_popover(briefing_button, _briefing.text, w - 32.0, title_block.position.x)


## (P8-H — BUG-0103) 목표 칩 i를 누름: 칩 아래에 그 목표 문장(다시 누르면 닫힘) + 보드의 그 칸 반짝(goal_chip_pressed — 닫을 때도 다시 반짝인다)
func press_goal_chip(i: int) -> void:
	if i < 0 or i >= _chips.size():
		return
	var chip: Button = _chips[i]
	var indices: PackedInt32Array = chip_goals(i)
	if briefing_popover.visible and _popover_owner == chip:
		close_briefing()
	else:
		var lines: PackedStringArray = PackedStringArray()
		for g: int in indices:
			lines.append(goal_text(g))
		var text: String = "\n".join(lines)
		var need: float = 0.0
		for line: String in lines:
			need = maxf(need, ceilf(AutoFit.text_width(_popover_text, line, _popover_text.get_theme_font_size(&"font_size"))))
		_open_popover(chip, text, clampf(need + 2.0, 96.0, size.x * 0.5), _chips_box.position.x + chip.position.x)
	goal_chip_pressed.emit(indices)


## 칩 i가 뜻하는 목표 번호들("+n" 칩 = 자기 자리부터 끝까지)
func chip_goals(i: int) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	if i < 0 or i >= _chips.size():
		return out
	var last: int = _goals.size() - 1 if i == _chips.size() - 1 else i
	for g: int in range(i, last + 1):
		out.append(g)
	return out


## 목표 하나의 그려질 문장(칩 툴팁과 같은 글)
func goal_text(goal_index: int) -> String:
	if goal_index < 0 or goal_index >= _goals.size():
		return ""
	var goal: Dictionary = _goals[goal_index]
	return tr(summary_key_of(goal)).format(summary_args_of(goal))


func _open_popover(owner_button: Button, text: String, text_w: float, x: float) -> void:
	_popover_owner = owner_button
	_popover_text.text = text
	_popover_text.custom_minimum_size = Vector2(text_w, 0.0)
	briefing_popover.visible = true
	_popover_x = x
	_fit_popover()


## 팝오버를 내용 크기로(글 줄 수는 상자가 글 너비를 준 뒤에야 정해져 최소 크기가 한 번 더 바뀐다 — 그때 다시 부른다, 같은 프레임 안)
func _fit_popover() -> void:
	if not briefing_popover.visible:
		return
	briefing_popover.size = briefing_popover.get_combined_minimum_size()
	briefing_popover.position = Vector2(clampf(_popover_x, 0.0, maxf(0.0, size.x - briefing_popover.size.x)),
			title_block.position.y + title_block.size.y + 4.0)


## 열려 있으면 닫고 true(Esc — 화면 handle_back). 미션 줄·목표 칩 팝오버 공통
func close_briefing() -> bool:
	if not briefing_popover.visible:
		return false
	briefing_popover.visible = false
	_popover_owner = null
	return true


func _on_popover_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		briefing_popover.accept_event()
		close_briefing()


## 팝오버 바깥을 누르면 닫힌다(§4.4 "바깥 누르기·Esc로 닫힘" — 미션 줄 단추는 토글이 맡는다)
func _input(event: InputEvent) -> void:
	if not briefing_popover.visible or not (event is InputEventMouseButton) or not (event as InputEventMouseButton).pressed:
		return
	var at: Vector2 = (event as InputEventMouseButton).global_position
	var from: Button = _popover_owner if is_instance_valid(_popover_owner) else null
	if not briefing_popover.get_global_rect().has_point(at) and (from == null or not from.get_global_rect().has_point(at)):
		close_briefing()


## 미션 패널·배움 노트 화면이 있을 때만 누를 수 있다(P4·P6 — UIManager.has_screen)
func set_targets_available(mission: bool, guide: bool) -> void:
	mission_button.disabled = not mission
	reward_slot.disabled = not mission          # 같은 곳(미션 패널)을 연다
	guide_button.disabled = not guide


func apply_layout(mode: String, width: float) -> void:
	var m: String = "compact" if mode == "compact" else "regular"
	var changed: bool = m != _mode
	_mode = m
	if changed:
		_rebuild_chips()
	size = Vector2(width, float(BAR_H[_mode]))
	relayout()


func get_bar_height() -> int:
	return int(BAR_H[_mode])


func is_layout_ok() -> bool:
	return _layout_ok


func relayout() -> void:
	_layout_ok = true
	var m: float = float(MARGIN[_mode])
	var g: float = float(GAP[_mode])
	_set_slim(false)
	var y: float = (float(BAR_H[_mode]) - float(ITEM_H)) * 0.5
	var h: float = float(ITEM_H)
	guide_button.text = GUIDE_KEYS[_mode]
	_title.theme_type_variation = &"ChipLabel" if _mode == "compact" else &"MessageLabel"
	_briefing.theme_type_variation = &"CaptionLabel" if _mode == "compact" else &"BodyLabel"
	if _mode == "compact" and _briefing.visible and not _is_briefing_beside_chips():
		_set_slim(true)
	# 오른쪽 묶음
	var guide_w: float = maxf(float(GUIDE_W[_mode]), ceilf(AutoFit.min_width(guide_button)))
	var mission_w: float = maxf(float(MISSION_W[_mode]), ceilf(AutoFit.min_width(mission_button)))
	var x_right: float = size.x - m - guide_w
	_place(guide_button, x_right, y, guide_w, h)
	x_right -= g + mission_w
	_place(mission_button, x_right, y, mission_w, h)
	# 왼쪽: ≡ · 제목 · 목표 칩. 칩이 다 안 들어가면(en·xx·큰 글자) 칩 수를 줄이고 마지막 칩이 "+n"(§4.3 — 정본 규칙과 같은 꼴)
	_place(pause_button, m, y, h, h)
	var title_x: float = m + h + g
	var avail: float = x_right - g - title_x
	# 제목 블록이 바라는 너비 = 제목(85 %) — Regular는 미션 한 줄(85 %)도(Compact는 미션 줄 말줄임이 정본 그림 — WF-06 §3).
	#   정본 칸(R 760)보다 넓어야 하면(en·xx 긴 미션) 목표 칩을 줄여 그만큼 준다
	var title_need: float = ceilf(AutoFit.text_width(_title, AutoFit.shown_text(_title), AutoFit.min_size(AutoFit.base_size(_title))))
	if _mode == "regular" and _briefing.visible:
		title_need = maxf(title_need, ceilf(AutoFit.text_width(_briefing, AutoFit.shown_text(_briefing), AutoFit.min_size(AutoFit.base_size(_briefing)))))
	var title_cap: float = maxf(float(TITLE_MAX_W[_mode]), title_need)
	if _mode == "compact" and _briefing.visible:                                # (0.5.0) 미션 줄이 정본 칸보다 길면 칩 오른쪽 빈자리까지(칩 수는 줄이지 않는다)
		title_cap = maxf(title_cap, ceilf(AutoFit.text_width(_briefing, AutoFit.shown_text(_briefing), AutoFit.base_size(_briefing))) + 1.0)
	title_need = clampf(title_need, float(TITLE_MIN_W), title_cap)
	var want: int = mini(_goals.size(), int(CHIP_MAX[_mode]))
	var n: int = want
	# (P8-H) 보상 미리보기: 제목 · 미션 줄이 **지금 글자 크기 그대로** 한 줄이고 목표 칩도 다 들어갈 때만 — 글이 먼저다(값은 미션 패널에도 있다)
	var reward_w: float = _reward_width()
	reward_slot.visible = false
	if reward_w > 0.0:
		_set_chip_count(n)
		var chips_need: float = _chips_width() + (g if n > 0 else 0.0)
		var w0: float = minf(avail - chips_need, title_cap)                         # 미리보기가 없을 때 · 있을 때 제목 블록 너비
		var w1: float = minf(avail - chips_need - reward_w - g, title_cap)
		if w1 >= title_need - 0.5 and w1 >= minf(_title_full_width(), w0) - 0.5:
			reward_slot.visible = true
			x_right -= g + reward_w
			avail -= g + reward_w
			_place(reward_slot, x_right, y, reward_w, h)
	while true:
		_set_chip_count(n)
		var need: float = _chips_width() + g if n > 0 else 0.0
		if n <= 1 or title_need + need <= avail + 0.5:
			break
		n -= 1
	var chips_w: float = _chips_width()
	var title_w: float = minf(avail - (chips_w + g if n > 0 else 0.0), title_cap)
	if title_w < float(TITLE_MIN_W):
		_layout_ok = false
	title_w = maxf(title_w, float(TITLE_MIN_W))
	var bar_h: float = float(BAR_H[_mode])
	title_block.position = Vector2(title_x, 0.0)                # 제목 블록은 바 높이 전부(누를 수 없음 — 두 줄 미션이 들어갈 자리)
	title_block.size = Vector2(title_w, bar_h)
	var cx: float = title_x + title_w + g
	_chips_box.position = Vector2(cx, y)
	_chips_box.size = Vector2(chips_w, h)
	var chip_x: float = 0.0
	for i: int in range(n):
		_place(_chips[i], chip_x, 0.0, _chip_width(i), h)
		chip_x += _chips[i].size.x + g
	if n > 0 and cx + chips_w > x_right - g + 0.5:
		_layout_ok = false
	for b: Button in [mission_button, guide_button]:
		if not AutoFit.fit_button(b):
			_layout_ok = false
	for i: int in range(n):
		if not _fit_chip(i):
			_layout_ok = false
	if not _fit_title_block(title_w, bar_h):
		_layout_ok = false
	_place_title_lead(title_w)
	briefing_button.visible = is_briefing_ellipsized()          # 말줄임일 때만 누를 수 있는 미션 줄(B18)
	briefing_button.position = title_block.position + Vector2(0.0, y)
	briefing_button.size = Vector2(title_w, h)
	if not briefing_button.visible and _popover_owner == briefing_button:
		close_briefing()


# ------------------------------------------------------------------ 내부

## (P8-H) 보상 미리보기 단추: 별 셋(칠한 별 / 테두리 별 — 모양으로) + 🪙 +n. 칩과 같은 모양의 누를 수 있는 알약
func _build_reward() -> void:
	reward_slot = UiBuild.button("", &"ChipButton")
	reward_slot.name = "RewardPreview"
	reward_slot.tooltip_text = "core.ui.mission.reward"
	reward_slot.visible = false
	reward_slot.disabled = true
	reward_slot.pressed.connect(mission_pressed.emit)
	add_child(reward_slot)
	_reward_row = UiBuild.hbox(2)
	_reward_row.name = "Row"
	_reward_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_reward_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reward_slot.add_child(_reward_row)
	_reward_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_reward_row.offset_bottom = -float(UiTokens.LIP)                         # 단추 옆면(아래 턱)을 뺀 윗면 가운데
	for i: int in range(3):
		var star: TextureRect = _reward_icon("Star%d" % i, _icon("star_outline"), REWARD_STAR_PX)
		_reward_row.add_child(star)
		_reward_stars.append(star)
	_reward_coin = _reward_icon("Coin", load(COIN_ICON) as Texture2D, REWARD_COIN_PX)
	_reward_row.add_child(_reward_coin)
	_reward_coins = UiBuild.label("", &"ChipLabel")
	_reward_coins.name = "Coins"
	_reward_coins.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED        # 숫자만("+10")
	_reward_coins.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reward_row.add_child(_reward_coins)


func _reward_icon(node_name: String, texture: Texture2D, px: int) -> TextureRect:
	var t := TextureRect.new()
	t.name = node_name
	t.texture = texture
	t.custom_minimum_size = Vector2(float(px), float(px))
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _render_reward() -> void:
	var best: int = int(_reward.get("best", 0))
	for i: int in range(_reward_stars.size()):
		_reward_stars[i].texture = _icon("banner_star" if i < best else "star_outline")
	var coins: int = int(_reward.get("coins", -1))
	_reward_coin.visible = coins > 0
	_reward_coins.visible = coins > 0
	_reward_coins.text = "+%d" % coins if coins > 0 else ""


## 미리보기 칸 너비: 코인까지 = 정본 192(글자가 크면 내용만큼), 별만(이미 깬 스테이지) = 내용 너비. 0 = 자리 없음(Compact · 스테이지를 모름)
func _reward_width() -> float:
	if float(REWARD_W[_mode]) <= 0.0 or _reward.is_empty():
		return 0.0
	var box: StyleBox = reward_slot.get_theme_stylebox(&"normal")
	var pad: float = box.get_margin(SIDE_LEFT) + box.get_margin(SIDE_RIGHT) if box != null else 0.0
	var need: float = ceilf(_reward_row.get_combined_minimum_size().x + pad)
	return maxf(float(REWARD_W[_mode]), need) if _reward_coin.visible else maxf(need, float(UiTokens.TARGET_MIN))


## 제목 · 미션 한 줄을 테마 글자 크기(100 %) 그대로 넣는 너비
func _title_full_width() -> float:
	var out: float = AutoFit.text_width(_title, AutoFit.shown_text(_title), AutoFit.base_size(_title))
	if _briefing.visible:
		out = maxf(out, AutoFit.text_width(_briefing, AutoFit.shown_text(_briefing), AutoFit.base_size(_briefing)))
	return ceilf(out)


func _on_progress_changed(change: ProgressChange) -> void:
	if change != null and change.kind == &"stage" and _stage != null and change.id == _stage.stage_id:
		refresh_reward()


func _on_chip_blur(chip: Button) -> void:
	if briefing_popover.visible and _popover_owner == chip:
		close_briefing()


## 제목 블록(§4.3·§4.4 — 1줄 스테이지 제목 + 2줄 미션 한 줄): ① 제목·미션 모두 1줄(100 % → 85 %) ② 안 되면 미션을 두 줄로 줄바꿈(블록 높이 안,
## 제목도 85 %까지) ③ 그래도 안 되면 Compact는 미션 줄을 말줄임(…) + 누르면 전문(B18), Regular는 넘침(false).
func _fit_title_block(w: float, h: float) -> bool:
	_briefing.set_meta(&"ellipsis_by_design", false)
	_briefing.autowrap_mode = TextServer.AUTOWRAP_OFF
	_briefing.max_lines_visible = -1
	_briefing.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_briefing.clip_text = true
	var ok_title: bool = AutoFit.fit_label(_title, w)
	if not _briefing.visible:
		return _stack_title(w, h, 0) and ok_title
	var ok_brief: bool = AutoFit.fit_label(_briefing, w)
	if ok_brief and _shrink_to_height(h):
		return _stack_title(w, h, 1) and ok_title
	# ② 두 줄
	var text: String = AutoFit.shown_text(_briefing)
	var font: Font = _briefing.get_theme_font(&"font")
	var tb: int = AutoFit.base_size(_title)
	var t_lo: int = AutoFit.min_size(tb)
	var b_base: int = AutoFit.base_size(_briefing)
	var b_lo: int = AutoFit.min_size(b_base)
	var ts: int = _title.get_theme_font_size(&"font_size")
	while ts >= t_lo:
		_set_font_px(_title, tb, ts)
		var bs: int = b_base
		while bs >= b_lo and font != null:
			var wrapped: Vector2 = font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, w, bs, 3,
					TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND)
			var lines: int = roundi(wrapped.y / maxf(1.0, font.get_height(bs)))
			_set_font_px(_briefing, b_base, bs)
			if lines <= 2 and _line_h(_title, 1) + _line_h(_briefing, 2) <= h + 0.5:
				_briefing.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				_briefing.clip_text = false
				_briefing.max_lines_visible = 2
				_briefing.set_meta(AutoFit.META_OK, true)
				return _stack_title(w, h, 2) and ok_title
			if bs == b_lo:
				break
			bs = maxi(b_lo, bs - AutoFit.STEP_PX)
		if ts == t_lo:
			break
		ts = maxi(t_lo, ts - AutoFit.STEP_PX)
	# ③ Compact = 말줄임(정본 그림), Regular = 넘침
	AutoFit.fit_label(_title, w)
	AutoFit.fit_label(_briefing, w)
	var fits_h: bool = _shrink_to_height(h)
	if _mode == "compact" and not ok_brief:
		_briefing.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_briefing.set_meta(AutoFit.META_OK, true)
		_briefing.set_meta(&"ellipsis_by_design", true)
	_stack_title(w, h, 1)
	return false if _mode != "compact" else (fits_h and ok_title)


## (P8-J) 번호와 섬 이름을 제목 앞에(다 놓은 뒤 — 제목 글자 크기는 이미 정해졌다). 남는 자리를 번호가 먼저 쓰고 섬 이름이 그다음. 놓은 만큼 제목이 오른쪽으로 간다
func _place_title_lead(w: float) -> void:
	var y: float = _title.position.y
	var line_h: float = _title.size.y
	var px: int = _title.get_theme_font_size(&"font_size")
	var used: float = ceilf(AutoFit.text_width(_title, AutoFit.shown_text(_title), px))
	_number.theme_type_variation = _title.theme_type_variation                 # 제목과 같은 글자
	_set_font_px(_number, AutoFit.base_size(_title), px)
	var number_w: float = ceilf(AutoFit.text_width(_number, _number.text, px))
	_number.visible = number_w > 0.0 and number_w + NUMBER_GAP + used <= w
	if _number.visible:
		used += number_w + NUMBER_GAP
	var name_w: float = ceilf(AutoFit.text_width(_world_name, AutoFit.shown_text(_world_name), AutoFit.base_size(_world_name)))
	var name_x: float = WORLD_ICON_PX + 6.0
	var name_h: float = _line_h(_world_name, 1)
	_world_name.visible = name_w > 0.0 and name_x + name_w + WORLD_GAP + used <= w and name_h <= line_h + 0.5
	_world_icon.visible = _world_name.visible
	var x: float = 0.0
	if _world_name.visible:
		var icon_h: float = minf(WORLD_ICON_PX, line_h)
		_place(_world_icon, 0.0, y + (line_h - icon_h) * 0.5, WORLD_ICON_PX, icon_h)
		_place(_world_name, name_x, y + (line_h - name_h) * 0.5, name_w, name_h)
		x = name_x + name_w + WORLD_GAP
	if _number.visible:
		_place(_number, x, y, number_w, line_h)
		x += number_w + NUMBER_GAP
	_title.position.x = x
	_title.size.x = w - x


## 한 줄씩일 때 두 줄(제목·미션) 높이가 h 안에 들어갈 때까지 둘을 함께 85 %까지 2 px씩 줄인다
func _shrink_to_height(h: float) -> bool:
	var labels: Array[Label] = [_title, _briefing]
	for _i: int in range(12):
		if _line_h(_title, 1) + _line_h(_briefing, 1) <= h + 0.5:
			return true
		var shrunk: bool = false
		for l: Label in labels:
			var base: int = AutoFit.base_size(l)
			var cur: int = l.get_theme_font_size(&"font_size")
			var lo: int = AutoFit.min_size(base)
			if cur > lo:
				_set_font_px(l, base, maxi(lo, cur - AutoFit.STEP_PX))
				shrunk = true
		if not shrunk:
			return false
	return false


## 제목·미션 줄을 블록 안에 위에서부터(가운데 정렬) 놓는다. 블록 높이를 넘으면 false
func _stack_title(w: float, h: float, brief_lines: int) -> bool:
	var th: float = _line_h(_title, 1)
	var bh: float = _line_h(_briefing, brief_lines) if brief_lines > 0 else 0.0
	var top: float = maxf(0.0, (h - th - bh) * 0.5)
	_title.position = Vector2(0.0, top)
	_title.size = Vector2(w, th)
	if brief_lines > 0:
		_briefing.position = Vector2(0.0, top + th)
		_briefing.size = Vector2(w, bh)
	return th + bh <= h + 0.5


## 라벨 n줄 높이(Godot Label: n × 글꼴 높이 + (n − 1) × line_spacing)
func _line_h(l: Label, n: int) -> float:
	var font: Font = l.get_theme_font(&"font")
	if font == null or n <= 0:
		return 0.0
	var fs: int = l.get_theme_font_size(&"font_size")
	return float(n) * font.get_height(fs) + float(n - 1) * float(l.get_theme_constant(&"line_spacing"))


func _set_font_px(l: Label, base: int, s: int) -> void:
	if s == base:
		l.remove_theme_font_size_override(&"font_size")
	else:
		l.add_theme_font_size_override(&"font_size", s)


func _place(c: Control, x: float, y: float, w: float, h: float) -> void:
	c.position = Vector2(x, y)
	c.size = Vector2(w, h)


func _icon(icon_name: String) -> Texture2D:
	return load(ICON_DIR + icon_name + ".svg") as Texture2D


func _rebuild_chips() -> void:
	_set_chip_count(mini(_goals.size(), int(CHIP_MAX[_mode])), true)


## 보이는 칩 수(같으면 아무것도 안 함 — force면 다시 만든다)
func _set_chip_count(shown: int, force: bool = false) -> void:
	if shown == _chips.size() and not force:
		return
	for c: Button in _chips:
		_on_chip_blur(c)                         # 칩이 사라지면 그 칩의 팝오버도
		_chips_box.remove_child(c)
		c.queue_free()
	_chips.clear()
	for i: int in range(shown):
		var c: Button = UiBuild.button("", &"ChipButton")
		c.name = "Goal%d" % i
		c.clip_text = true
		c.add_theme_constant_override("icon_max_width", CHIP_ICON_PX)
		c.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		c.pressed.connect(press_goal_chip.bind(i))
		c.focus_exited.connect(_on_chip_blur.bind(c))
		c.draw.connect(_draw_chip_outline.bind(c))
		_chips_box.add_child(c)
		_chips.append(c)
	if _flip_tween != null and _flip_tween.is_valid():
		_flip_tween.kill()                       # 옛 칩의 뒤집기
	_flipped = _chips.size() if _done else 0
	for i: int in range(_chips.size()):          # 다 만든 뒤에("+n" 칩 판정이 칩 수를 본다)
		_render_chip(i)


## (P8-M) 모두 이뤄짐이 바뀜: 이뤄지면 왼쪽부터 차례로 뒤집고, 풀리면 바로 예전 그림
func _set_done(done: bool) -> void:
	if done == _done:
		return
	_done = done
	if _flip_tween != null and _flip_tween.is_valid():
		_flip_tween.kill()
	_flip_tween = null
	if not done or not is_inside_tree():
		_show_flipped(_chips.size() if done else 0)
		return
	_flip_tween = create_tween()
	_flip_tween.set_parallel(true)
	var still: bool = _is_motion_reduced()
	for i: int in range(_chips.size()):
		var at: float = FLIP_GAP_SEC * float(i)
		if still:
			_flip_tween.tween_callback(_show_flipped.bind(i + 1)).set_delay(at)
			continue
		var c: Button = _chips[i]
		_free_draw(c)
		_flip_tween.tween_property(c, ^"offset_transform_scale", Vector2(0.0, 1.0), FLIP_SEC * 0.4).set_delay(at).from(Vector2.ONE)
		_flip_tween.tween_callback(_show_flipped.bind(i + 1)).set_delay(at + FLIP_SEC * 0.4)
		_flip_tween.tween_property(c, ^"offset_transform_scale", Vector2.ONE, FLIP_SEC * 0.6).set_delay(at + FLIP_SEC * 0.4).from(Vector2(0.0, 1.0)) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _show_flipped(n: int) -> void:
	_flipped = n
	for i: int in range(_chips.size()):
		_chips[i].offset_transform_scale = Vector2.ONE if n == 0 else _chips[i].offset_transform_scale
		_render_chip(i)


## (P8-M) 숫자가 늘어난 칩 한 번 튀기(out_back). 움직임 줄이기 = 흐렸다 또렷하게
func _bump_chip(c: Button) -> void:
	if not c.is_inside_tree():
		return
	var tw: Tween = c.create_tween()
	if _is_motion_reduced():
		tw.tween_property(c, ^"modulate:a", 1.0, UiTokens.POP_REDUCED_SEC).from(0.35)
		return
	_free_draw(c)
	tw.tween_property(c, ^"offset_transform_scale", Vector2.ONE, UiTokens.POP_SEC).from(Vector2.ONE * BUMP).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## (P8-M — BUG-0132) 그 목표들의 칩을 흔든다. 빈 목록 = 하던 것을 그만둔다(다음 실행 · 처음 자리로)
func shake_goals(goal_indices: PackedInt32Array) -> void:
	_clear_outlines()
	var still: bool = _is_motion_reduced()
	for i: int in range(_chips.size()):
		var c: Button = _chips[i]
		if not Array(chip_goals(i)).any(func(g: int) -> bool: return goal_indices.has(g)):
			continue
		if still:
			c.set_meta(META_OUTLINED, true)
			c.queue_redraw()
			continue
		_free_draw(c)
		var tw: Tween = c.create_tween()
		for k: int in range(UiTokens.SHAKE_TIMES * 2 + 1):
			var x: float = 0.0 if k == UiTokens.SHAKE_TIMES * 2 else UiTokens.SHAKE_PX * (1.0 if k % 2 == 0 else -1.0)
			tw.tween_property(c, ^"offset_transform_position:x", x, UiTokens.SHAKE_SEC / float(UiTokens.SHAKE_TIMES * 2 + 1))
	if still and not goal_indices.is_empty():
		_outline_tween = create_tween()
		_outline_tween.tween_callback(_clear_outlines).set_delay(OverlayMarks.GOAL_SEC)


func _clear_outlines() -> void:
	if _outline_tween != null and _outline_tween.is_valid():
		_outline_tween.kill()
	_outline_tween = null
	for c: Button in _chips:
		if c.has_meta(META_OUTLINED):
			c.remove_meta(META_OUTLINED)
			c.queue_redraw()


## 그 칩에 "못 이룸" 테두리가 그려져 있는가(시험 · 진단)
func is_chip_outlined(i: int) -> bool:
	return i >= 0 and i < _chips.size() and _chips[i].has_meta(META_OUTLINED)


func _draw_chip_outline(c: Button) -> void:
	if not c.has_meta(META_OUTLINED):
		return
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.border_color = BlockView.pal(self, &"oops_line")
	ring.set_border_width_all(4)
	ring.set_corner_radius_all(UiTokens.RADIUS_M)
	c.draw_style_box(ring, Rect2(Vector2.ZERO, c.size))


## 그림만 움직이는 변환을 켠다(자리 · 누를 곳은 그대로)
static func _free_draw(c: Control) -> void:
	c.offset_transform_enabled = true
	c.offset_transform_visual_only = true
	c.offset_transform_pivot_ratio = Vector2(0.5, 0.5)


## 보드가 실행의 모습인가(처음 자리 = 아니다). 세션을 모르면 그렇다고 본다
func _is_run_shown() -> bool:
	var session: StageSession = _services.stage_manager.get_session() if _services != null and _services.stage_manager != null else null
	var controller: ExecutionController = session.get_controller() if session != null else null
	return controller == null or controller.get_state() != ExecutionController.State.IDLE


func _is_motion_reduced() -> bool:
	return _services != null and _services.settings != null and bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion"))


## (0.5.0) 칩 i의 가장 넓은 글("+n" 칩 = 그 글)
func _widest_of(i: int) -> String:
	return _chips[i].text if _is_more_chip(i) else widest_text(_goals[i])


func _is_more_chip(i: int) -> bool:
	return i == _chips.size() - 1 and _goals.size() > _chips.size()


## 칩에서 글자가 아닌 몫 — 그림은 언제나 있다고 본다("+n" 칩도 다 이루면 ✔가 붙는다)
func _chip_chrome(c: Button) -> float:
	var box: StyleBox = c.get_theme_stylebox(&"normal")
	var pad: float = box.get_margin(SIDE_LEFT) + box.get_margin(SIDE_RIGHT) if box != null else 0.0
	return pad + float(SLIM_CHIP_ICON_PX if _slim else CHIP_ICON_PX) + float(c.get_theme_constant(&"h_separation"))


## 칩 i의 너비 = 정본 칸, 가장 넓은 글이 85 % 글자로도 안 들어가면 그만큼. 그림을 작게 그릴 때는 글이 드는 만큼만(누를 곳 64 아래로는 안 간다)
func _chip_width(i: int) -> float:
	var c: Button = _chips[i]
	var need: float = ceilf(_chip_chrome(c) + AutoFit.text_width(c, _widest_of(i), AutoFit.min_size(AutoFit.base_size(c)))) + 1.0
	return maxf(float(ITEM_H if _slim else int(CHIP_W[_mode])), need)


## 지금 칩들이 차지하는 너비(사이 간격까지)
func _chips_width() -> float:
	var out: float = 0.0
	for i: int in range(_chips.size()):
		out += _chip_width(i) + (float(GAP[_mode]) if i > 0 else 0.0)
	return out


func _set_slim(on: bool) -> void:
	_slim = on
	for b: Button in [mission_button, guide_button]:
		b.add_theme_constant_override("icon_max_width", SLIM_ICON_PX if on else ICON_PX)
		b.add_theme_constant_override("h_separation", SLIM_GAP if on else UiTokens.GAP_S)
	for c: Button in _chips:
		c.add_theme_constant_override("icon_max_width", SLIM_CHIP_ICON_PX if on else CHIP_ICON_PX)


## Compact에서 목표 칩을 다 두고도 미션 줄이 한 줄(가장 작은 글자)로 들어가는가
func _is_briefing_beside_chips() -> bool:
	_set_chip_count(mini(_goals.size(), int(CHIP_MAX[_mode])))
	var right: float = maxf(float(GUIDE_W[_mode]), ceilf(AutoFit.min_width(guide_button))) + maxf(float(MISSION_W[_mode]), ceilf(AutoFit.min_width(mission_button)))
	var room: float = size.x - 2.0 * float(MARGIN[_mode]) - float(ITEM_H) - right - _chips_width() - float(GAP[_mode]) * (4.0 if not _chips.is_empty() else 3.0)
	return AutoFit.text_width(_briefing, AutoFit.shown_text(_briefing), AutoFit.min_size(AutoFit.base_size(_briefing))) <= room


## 칩의 글자 크기를 가장 넓은 글로 정한다 — 달리는 동안 숫자가 자라도 크기 · 칸이 그대로
func _fit_chip(i: int) -> bool:
	var c: Button = _chips[i]
	var base: int = AutoFit.base_size(c)
	var lo: int = AutoFit.min_size(base)
	var room: float = c.size.x - _chip_chrome(c)
	var px: int = base
	while px > lo and AutoFit.text_width(c, _widest_of(i), px) > room + 0.5:
		px = maxi(lo, px - AutoFit.STEP_PX)
	if px == base:
		c.remove_theme_font_size_override(&"font_size")
	else:
		c.add_theme_font_size_override(&"font_size", px)
	var ok: bool = AutoFit.text_width(c, _widest_of(i), px) <= room + 0.5
	c.set_meta(AutoFit.META_OK, ok)
	c.set_meta(AutoFit.META_SIZE, px)
	return ok


func _render_chip(i: int) -> void:
	if i < 0 or i >= _chips.size():
		return
	var c: Button = _chips[i]
	if _is_more_chip(i):
		c.icon = _icon(DONE_ICON) if is_chip_done(i) else null
		c.text = tr("core.ui.goal.more").format({"n": _goals.size() - _chips.size() + 1})
		c.tooltip_text = ""
		return
	var goal: Dictionary = _goals[i]
	c.icon = _icon(DONE_ICON) if is_chip_done(i) else _icon(goal_icon_of(goal))
	c.text = tr("core.ui.goal.progress").format({"current": int(goal.get("current", 0)), "required": int(goal.get("required", 1))})
	var args: Dictionary = summary_args_of(goal)
	# (P6-ED) 인수가 있는 Core 요약(resource_at_least 양)은 그려질 문장 그대로(칩은 자동 번역을 끈다 — 언어가 바뀌면 _notification이 다시 그린다)
	c.tooltip_text = summary_key_of(goal) if args.is_empty() else tr(summary_key_of(goal)).format(args)


## 목표 칩 요약 문장 키(DATA_MODEL §7.5 공통 선택 필드): 목표 label_key가 있으면 그것(모듈 문장 — Q-P5-9), 없으면 core.goal.<type>.summary.
## 미션 패널 목표 칩(MissionPanel._goals_row)과 같은 규칙(P5-I0 — CR-C2-2·C3-1·C4-1)
static func summary_key_of(goal: Dictionary) -> String:
	var lk: Variant = goal.get("label_key", null)
	if lk is String and not (lk as String).is_empty():
		return lk as String
	return String(GOAL_SUMMARY.get(StringName(String(goal.get("type", ""))), ""))


## (P6-ED — D-100 Q-CQ-2 "Core 요약이 양을 말하지 않음" · PHASE5_REPORT 미룸) Core 기본 요약 문장의 인수: `resource_at_least` = {amount}
## ("연료 {amount} 이상 남기기"). 모듈 label_key(모듈 문장 — 인수 없음)이거나 인수 없는 종류면 {}(키를 그대로 그린다 — 예전 그대로)
static func summary_args_of(goal: Dictionary) -> Dictionary:
	var lk: Variant = goal.get("label_key", null)
	if lk is String and not (lk as String).is_empty():
		return {}
	if StringName(String(goal.get("type", ""))) == &"resource_at_least":
		return {"amount": int(goal.get("amount", 0))}
	return {}
