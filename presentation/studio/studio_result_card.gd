class_name StudioResultCard
extends StudioModal
## 해 본 결과 `studio_result`(STUDIO.md 3.5절 · 6.2절) — 완성한 스테이지를 푼 뒤: 별(보상 화면과 같은 별 · 기준 글 · 0.4 s 간격, 움직임 줄이기면 바로) · 블록과 걸음을
## 만든 풀이와 나란히 · 「다시 하기」 · 「스튜디오로」(주 행동). 코인 · XP · 다음 스테이지는 없다.
## StudioService.better_solution이 있으면(기준보다 짧게 풂) 별 기준을 바꿀지 묻는다 — 「바꾸기」 = adopt_better.

const CARD_W: float = 1040.0
const STAR_PX: float = 104.0
const STAR_PX_COMPACT: float = 80.0

var _result: StageResult = null
var _stage: StageDefinition = null
var _stars: Array[TextureRect] = []
var _criteria: Array[LocText] = []          # 별 아래 기준 글 셋
var _tween: Tween = null
var _pops: Array[Tween] = []
var _again: Button = null
var _to_studio: Button = null
var _better: PanelContainer = null
var _better_text: LocText = null
var _adopt: Button = null


func setup(services: AppServices, args: Dictionary) -> void:
	super.setup(services, args)
	_result = services.studio.last_result
	var session: StageSession = services.stage_manager.get_session() if services.stage_manager != null else null
	_stage = session.stage if session != null and session.is_studio else null


func modal_id() -> StringName:
	return &"studio_result"


func card_width() -> float:
	return CARD_W


func get_better_panel() -> Control:
	return _better


## 채워 보이는 별 수
func get_stars() -> int:
	return _stars.filter(func(s: TextureRect) -> bool: return bool(s.get_meta(&"filled"))).size()


func _fill() -> void:
	var title: Label = UiBuild.wrap_label("core.ui.reward.title", &"TitleLabel")
	title.name = "Heading"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(title)
	var doc: StudioDoc = _services.studio.current
	if doc != null:
		var name_: LocText = LocText.new()
		name_.name = "StageTitle"
		name_.theme_type_variation = &"HeadingLabel"
		name_.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		StudioUi.set_title(name_, doc.title_key(), doc.title_args())
		_content.add_child(name_)
	_content.add_child(_star_row())
	if _result != null and _stage != null:
		_content.add_child(_stat_row())
	if not _services.studio.better_solution.is_empty():
		_content.add_child(_better_row())
	_again = _button("Again", "core.studio.btn.play_again", "editor/retry", false, 240.0, retry)
	_to_studio = _button("ToStudio", "core.studio.btn.to_studio", "studio", true, 320.0, leave)
	_buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	_buttons.add_theme_constant_override(&"separation", UiTokens.GAP_L)
	_buttons.add_child(_again)
	_buttons.add_child(_to_studio)
	_play_in()


func _first_focus() -> Control:
	return _to_studio


func _star_row() -> Control:
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	row.name = "Stars"
	for i: int in range(3):
		var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.size_flags_stretch_ratio = 1.0
		var star: TextureRect = StudioUi.icon("ui/star_outline", STAR_PX_COMPACT if _compact else STAR_PX)
		star.name = "Star%d" % (i + 1)
		star.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		star.set_meta(&"filled", false)
		_stars.append(star)
		col.add_child(star)
		if _stage != null:
			var l: LocText = UiBuild.loc_text("", {}, &"CaptionLabel")
			l.name = "Criterion"
			_criteria.append(l)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			col.add_child(l)
		row.add_child(col)
	_show_criteria(_stage)
	return row


func _show_criteria(stage: StageDefinition) -> void:
	var criteria: Array[Dictionary] = RewardScreen.star_criteria(stage)
	for i: int in range(_criteria.size()):
		_criteria[i].set_key(String(criteria[i]["key"]), criteria[i]["args"] as Dictionary)


## 블록 · 걸음: 내 것과 만들 때의 것. 같거나 짧으면 ✓
func _stat_row() -> Control:
	var row := HFlowContainer.new()
	row.name = "Stats"
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"h_separation", UiTokens.GAP_XL)
	row.add_theme_constant_override(&"v_separation", UiTokens.GAP_S)
	row.add_child(_stat("Blocks", "core.studio.line.blocks", _result.blocks_used, _stage.par_blocks()))
	row.add_child(_stat("Steps", "core.studio.line.steps", _result.commands_executed, _stage.par_commands()))
	return row


func _stat(node_name: String, key: String, used: int, par: int) -> Control:
	var h: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	h.name = node_name
	if used <= par:
		h.add_child(StudioUi.icon("editor/check", 32.0))
	var l: LocText = UiBuild.loc_text(key, {"used": used, "par": par}, &"BodyLabel")
	l.name = "Text"
	h.add_child(l)
	return h


func _better_row() -> Control:
	_better = PanelContainer.new()
	_better.name = "Better"
	_better.theme_type_variation = &"HintPanel"
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	_better.add_child(row)
	row.add_child(StudioUi.icon("editor/sparkle", 48.0))
	_better_text = UiBuild.loc_text("core.studio.line.better", {}, &"BodyLabel")
	_better_text.name = "Text"
	_better_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_better_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_better_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(_better_text)
	_adopt = UiBuild.button("core.studio.btn.adopt", &"SecondaryButton", Vector2(184.0, 64.0))
	_adopt.name = "Adopt"
	_adopt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UiBuild.set_icon(_adopt, "star")
	_adopt.pressed.connect(_on_adopt)
	row.add_child(_adopt)
	return _better


func _on_adopt() -> void:
	var r: Result = _services.studio.adopt_better()
	if not r.ok:
		StudioUi.tell(_ui, StudioUi.fail_key(r))
	if not _services.studio.better_solution.is_empty():
		return                                             # 아직 바꾸지 못했다 — 다시 누를 수 있다
	_better_text.set_key("core.studio.line.adopted")
	var issues: Array[SchemaIssue] = []                     # 별 아래 글도 새 기준으로(풀던 스테이지에는 옛 기준이 들어 있다)
	_show_criteria(StageDefinition.parse(_services.studio.current.stage_dict(), issues, StudioStageBuilder.NAMESPACE))
	_to_studio.grab_focus()
	_adopt.visible = false


# ------------------------------------------------------------------------------------------------ 별 연출(보상 화면과 같은 박자)

func is_animating() -> bool:
	return _tween != null and _tween.is_running()


func finish_animation() -> void:
	if _tween != null:
		_tween.kill()
		_tween = null
	for tw: Tween in _pops:
		if tw != null and tw.is_valid():
			tw.kill()
	_pops.clear()
	for i: int in range(_stars.size()):
		_set_star(i, i < _star_count())
		_stars[i].scale = Vector2.ONE
		_stars[i].modulate.a = 1.0


func _star_count() -> int:
	return clampi(_result.stars, 0, 3) if _result != null else 0


func _play_in() -> void:
	if _reduce or _star_count() == 0:
		finish_animation()
		return
	_tween = create_tween()
	for i: int in range(_star_count()):
		_tween.tween_interval(RewardScreen.STAR_SEC)
		_tween.tween_callback(_pop_star.bind(i))


func _pop_star(i: int) -> void:
	_set_star(i, true)
	_pops.append(UiMotion.pop_in(_stars[i], _reduce))
	var audio := _args.get("audio", null) as AudioManager
	if audio != null:
		audio.play_sfx(RewardScreen.STAR_SFX)


func _set_star(i: int, filled: bool) -> void:
	_stars[i].texture = StudioUi.texture("ui/banner_star" if filled else "ui/star_outline")
	_stars[i].set_meta(&"filled", filled)
