class_name StudioGoalsPage
extends Control
## 2단계 「목표 · 블록」(ST-4): 왼쪽 = 무엇을 하면 성공인지 넷, 오른쪽 = 쓸 수 있는 블록 묶음 다섯. 고를 수 있는지는 StudioBoard · StudioService가 안다.

signal said(key: String, args: Dictionary, key_args: PackedStringArray)
signal pack_changed()                      # 묶음을 바꿨다(화면이 "블록이 바뀌었어"로 말하게)

const GAP: float = 12.0
const HEAD_H: Dictionary = {"compact": 52.0, "regular": 72.0}
const ROW_MAX: float = 120.0
const GOALS: Dictionary = {
	&"flag": ["core.goal.reach.summary", "flag"], &"gem": ["core.studio.head.goal_gem", "gem"],
	&"device": ["core.goal.activate_all.summary", "power"], &"friend": ["core.goal.deliver.summary", "package"]}
const PACK_ICONS: Dictionary = {&"base": "blocks/move_forward", &"loop": "blocks/repeat_times", &"condition": "blocks/if",
		&"function": "blocks/function_define", &"variable": "blocks/variable_set"}

var _services: AppServices = null
var _ui: UIManager = null
var _doc: StudioDoc = null
var _cards: Array[Panel] = []
var _heads: Array[Label] = []
var _goal_rows: Dictionary = {}
var _pack_rows: Dictionary = {}


func setup(services: AppServices, doc: StudioDoc) -> void:
	name = "GoalsPage"
	_services = services
	_doc = doc
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for key: String in ["core.studio.head.win", "core.studio.head.blocks"]:
		var p := Panel.new()
		p.name = "Goals" if _cards.is_empty() else "Packs"
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(p)
		_cards.append(p)
		var h: Label = UiBuild.label(key, &"HeadingLabel")
		h.name = "Head"
		h.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		p.add_child(h)
		_heads.append(h)
	for goal: StringName in StudioBoard.GOALS:
		var row := StudioToggleRow.new()
		row.setup(goal, "Goal_%s" % goal, String((GOALS[goal] as Array)[0]), String((GOALS[goal] as Array)[1]))
		row.pressed.connect(_on_goal.bind(goal))
		_cards[0].add_child(row)
		_goal_rows[goal] = row
	for pack: StringName in StudioBoard.PACKS:
		var row2 := StudioToggleRow.new()
		row2.setup(pack, "Pack_%s" % pack, "core.studio.pack.%s" % pack, String(PACK_ICONS[pack]))
		row2.pressed.connect(_on_pack.bind(pack))
		_cards[1].add_child(row2)
		_pack_rows[pack] = row2
	refresh()


func bind_ui(ui: UIManager) -> void:
	_ui = ui


func goal_row(goal: StringName) -> StudioToggleRow:
	return _goal_rows.get(goal, null)


func pack_row(pack: StringName) -> StudioToggleRow:
	return _pack_rows.get(pack, null)


func refresh() -> void:
	var b: StudioBoard = _doc.board
	for goal: StringName in StudioBoard.GOALS:
		var row: StudioToggleRow = _goal_rows[goal]
		if b.can_pick_goal(goal):
			var n: int = b.count_tiles(&"goal") if goal == &"flag" else b.count_of(&"npc" if goal == &"friend" else goal)
			row.show_state(b.is_goal_on(goal), false, "core.studio.sub.friends" if goal == &"friend" else "core.studio.sub.count", {"n": n})
		elif goal == &"friend" and b.count_of(&"npc") > 0:
			row.show_state(false, true, "core.studio.sub.need_gift", {"item": StudioPieces.name_key(b.missing_gift())}, PackedStringArray(["item"]))
		else:
			row.show_state(false, true, "core.studio.sub.need_%s" % goal)
	for pack: StringName in StudioBoard.PACKS:
		_refresh_pack(pack)


func _refresh_pack(pack: StringName) -> void:
	var row: StudioToggleRow = _pack_rows[pack]
	var ids: Array[StringName] = _services.studio.pack_blocks(pack)
	if ids.is_empty() and pack != &"base":
		var world: String = _services.studio.meet_world_key(pack)
		row.show_blocks(PackedStringArray(), [] as Array[bool])
		if world.is_empty():
			row.show_state(false, true, "core.studio.line.meet_later")
		else:
			row.show_state(false, true, "core.studio.line.meet", {"world": world}, PackedStringArray(["world"]))
		return
	var icons := PackedStringArray()
	var used: Array[bool] = []
	for id: StringName in ids:
		icons.append(_services.blocks.get_block(id).icon)
		used.append(_doc.palette.has(String(id)))
	row.show_blocks(icons, used)
	row.show_state(_doc.board.is_pack_on(pack), false, "core.studio.sub.pack_%s" % pack)


func arrange(area: Rect2, mode: String) -> void:
	position = area.position
	size = area.size
	var w: float = (area.size.x - GAP) * 0.5
	var head: float = HEAD_H[mode]
	var row_h: float = minf(ROW_MAX, floorf((area.size.y - head - GAP - GAP * float(StudioBoard.PACKS.size() - 1)) / float(StudioBoard.PACKS.size())))
	for i: int in range(2):
		_cards[i].position = Vector2(float(i) * (w + GAP), 0.0)
		_cards[i].size = Vector2(w, area.size.y)
		_heads[i].position = Vector2(24.0, 0.0)
		_heads[i].size = Vector2(w - 48.0, head)
		AutoFit.fit_label(_heads[i], w - 48.0)
		var rows: Array = (_goal_rows if i == 0 else _pack_rows).values()
		for k: int in range(rows.size()):
			var row: StudioToggleRow = rows[k]
			row.set_compact(mode == "compact")
			row.position = Vector2(GAP, head + float(k) * (row_h + GAP))
			row.size = Vector2(w - GAP * 2.0, row_h)
			row.arrange()


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		for p: Panel in _cards:
			p.add_theme_stylebox_override("panel", get_theme_stylebox("panel", "CardPanel"))


func _on_goal(goal: StringName) -> void:
	_tell(_goal_rows[goal], _doc.board.set_goal(goal, not _doc.board.is_goal_on(goal)))


func _on_pack(pack: StringName) -> void:
	var row: StudioToggleRow = _pack_rows[pack]
	if row.is_blocked():
		StudioBoardPage.say_where_to_meet(_services, pack, said)
		_no(row)
		return
	var why: StringName = _doc.board.set_pack(pack, not _doc.board.is_pack_on(pack))
	if why == &"":
		pack_changed.emit()
	_tell(row, why)


## 다음에 할 일 한 줄: 목표가 하나도 없으면 고르라고, 아니면 풀어 볼 차례라고(풀이가 있으면 또 풀어도 된다고)
func say_next() -> void:
	var key: String = "core.studio.line.solve_next" if _doc.solution.is_empty() else "core.studio.line.solved"
	if _services.studio.problems().has(StudioService.NO_GOAL):
		key = "core.studio.problem.no_goal"
	said.emit(key, {}, PackedStringArray())


func _tell(row: StudioToggleRow, why: StringName) -> void:
	if why == &"":
		say_next()
		if _ui != null:
			_ui.request_sfx(&"core.sfx.param_change")
		return
	said.emit("core.studio.no.%s" % why, {}, PackedStringArray())
	_no(row)


func _no(row: StudioToggleRow) -> void:
	UiMotion.shake(row, bool(_services.settings.get_settings().get_value("accessibility", "reduce_motion")))
	if _ui != null:
		_ui.request_sfx(&"core.sfx.block_reject")
