extends GdUnitTestSuite
## (P5-E2 — 계획 ID 없음) 힌트 2·3단계 편집기 몫(UI_UX_SPEC §6.10 "2·3단계 보조 표시 계약" · ARCHITECTURE §7.2 P5 블록):
##   ① GhostStrip.prefix_of = 기준 해답 main 앞 n개 블록(전위 순서 · 블록 수 집계 단위 — 감싸는 블록 1 + 안쪽은 다음 차례, value_number 안 셈,
##      함수 정의 본문 안 보임). 셈은 ProgramModel.count_blocks와 같은 단위인지 **실제 모델로** 대조한다.
##   ② 유령 머리 = 그 블록 머리 한 줄(해답 파라미터 값이 **그려진 글**로 보임 · 몸통 없음).
##   ③ 유령 누름(실제 마우스 — Viewport.push_input) = 팔레트 탭 추가와 같은 Insert 1회: 차례인 유령만 · 삽입 커서 자리 · 해답 값 · ↶(실제 누름)
##      한 번에 되돌림 → 그 유령이 다시 차례 · 감싸는 블록 다음 유령은 몸통 안(커서 규칙) · 거절(블록 수 한도·잠금)은 탭과 같은 말풍선, 유령 그대로.
##   ④ 키보드: 띠에 초점 → Enter·Space = 차례인 유령 넣기.
##   ⑤ 팔레트 빛남(PaletteView.set_hint_glow): 그 타일만 Part.glow(그리는 값) · 스크롤 밖이면 보이게 넘김 · 초점 그대로 · 편집(다시 만들기) 뒤에도 유지 ·
##      한도로 흐려진 타일에도 · 빈 목록 = 끔.
## 실물: BlockEditor·GhostStrip·PaletteView·ProgramAreaView·BlockView + 실제 blocks.json 레지스트리 + ProgramModel(편집 모델). 대역 없음(라벨 = 키).

const D := preload("res://tests/unit/presentation/editor_blocks/editor_driver.gd")
const PALETTE: Dictionary = {"blocks": ["move_forward", "turn_left", "turn_right", "jump", "repeat_times", "if", "sense_blocked"]}
## 컴팩트 팔레트가 넘치게(14 블록) — 맨 끝 타일 빛남이 스크롤을 움직이는지
const LONG_PALETTE: Dictionary = {"blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait", "interact",
		"repeat_times", "repeat_until", "repeat_forever", "if", "if_else", "sense_blocked", "sense_goal"]}

var _d: D = null


func before_test() -> void:
	_d = D.new()


func after_test() -> void:
	if _d != null and _d.suite != null:
		await _d.close()
	_d = null


static func _mv(steps: Variant) -> Dictionary:
	return {"block_id": "move_forward", "params": {"steps": steps}}


## 중첩 해답: repeat_times(count = 숫자 칩 3) { move_forward 2 · if(sense_blocked) { turn_right } } · jump
static func _nested_main() -> Array:
	return [
		{"block_id": "repeat_times", "params": {"count": {"block_id": "value_number", "params": {"value": 3}}},
			"body": [_mv(2), {"block_id": "if", "condition": {"block_id": "sense_blocked"}, "then": [{"block_id": "turn_right"}]}]},
		{"block_id": "jump"},
	]


static func _ids(ghosts: Array[Dictionary]) -> Array[String]:
	var out: Array[String] = []
	for g: Dictionary in ghosts:
		out.append("%s@%d" % [String(g["block_id"]), int(g["depth"])])
	return out


## 그 컨트롤 아래 모든 Label 글(그려지는 값)
static func _texts(c: Node) -> Array[String]:
	var out: Array[String] = []
	if c is Label:
		out.append((c as Label).text)
	for k: Node in c.get_children():
		out.append_array(_texts(k))
	return out


func _strip() -> GhostStrip:
	return _d.editor.ghost_strip() as GhostStrip


# ------------------------------------------------------------------ ① 앞 n개 = 블록 수 집계 단위 · 전위 순서

func test_prefix_is_preorder_in_block_count_units() -> void:
	var reg: BlockRegistry = D.load_registry()
	var main: Array = _nested_main()
	var all: Array[Dictionary] = GhostStrip.prefix_of(main, 99, reg)
	assert_array(_ids(all)).is_equal(["repeat_times@0", "move_forward@1", "if@1", "sense_blocked@2", "turn_right@2", "jump@0"])
	# 같은 단위: 유령 전부의 수 = 실제 편집 모델의 count_blocks(value_number 안 셈 — DATA_MODEL §5.6)
	var pm: ProgramModel = ProgramModel.from_dict({"format": "boko.program", "schema_version": 1, "next_node_seq": 1,
			"variables": [], "functions": [], "main": main}).value
	assert_int(all.size()).is_equal(pm.count_blocks(reg))
	# 숫자 칩 = 부모의 리터럴 파라미터로(◇가 아니라 "3")
	assert_dict(all[0]["params"] as Dictionary).is_equal({"count": 3})
	assert_dict(all[1]["params"] as Dictionary).is_equal({"steps": 2})
	# 앞 n개만(정답 전체가 아니다)
	assert_array(_ids(GhostStrip.prefix_of(main, 2, reg))).is_equal(["repeat_times@0", "move_forward@1"])
	assert_array(GhostStrip.prefix_of(main, 0, reg)).is_empty()


func test_prefix_hides_function_bodies() -> void:
	var reg: BlockRegistry = D.load_registry()
	var main: Array = [{"block_id": "function_call", "params": {"function_id": "f1"}}, {"block_id": "jump"}]
	var got: Array[Dictionary] = GhostStrip.prefix_of(main, 5, reg)
	assert_array(_ids(got)).is_equal(["function_call@0", "jump@0"])
	assert_dict(got[0]["params"] as Dictionary).is_equal({"function_id": "f1"})


# ------------------------------------------------------------------ ② 유령 머리 = 해답 값이 그려진 한 줄

func test_ghost_heads_show_solution_values_without_body() -> void:
	await _d.open(self, PALETTE)
	var ghosts: Array[Dictionary] = [{"block_id": "move_forward", "params": {"steps": 4}, "depth": 0},
			{"block_id": "repeat_times", "params": {"count": 7}, "depth": 0}, {"block_id": "jump", "params": {}, "depth": 1}]
	_d.editor.show_ghosts(ghosts)
	await _d.frames(3)
	var s: GhostStrip = _strip()
	assert_bool(s.is_visible_in_tree()).is_true()
	assert_int(s.slot_count()).is_equal(3)
	assert_bool(_texts(s.slot(0)).has("4")).override_failure_message("move 4 shows %s" % str(_texts(s.slot(0)))).is_true()
	assert_bool(_texts(s.slot(1)).has("7")).override_failure_message("repeat 7 shows %s" % str(_texts(s.slot(1)))).is_true()
	assert_int(s.slot(1).find_children("List_*", "", true, false).size()).override_failure_message("ghost draws a body").is_equal(0)
	# 들여쓰기: 안쪽(depth 1) 머리가 바깥보다 오른쪽
	var x0: float = (s.slot(0) as GhostStrip.Slot).head_rect().position.x
	var x2: float = (s.slot(2) as GhostStrip.Slot).head_rect().position.x
	assert_float(x2).is_greater(x0 + 20.0)
	# 차례 = 맨 앞 하나(40 % 투명), 나머지 = 더 흐린 잠김
	assert_str(String(s.slot_state(0))).is_equal("turn")
	assert_str(String(s.slot_state(1))).is_equal("wait")
	assert_float(s.slot(0).modulate.a).is_equal_approx(GhostStrip.ALPHA_TURN, 0.001)
	assert_float(s.slot(1).modulate.a).is_less(s.slot(0).modulate.a)
	# 띠는 아이 블록과 섞이지 않는다 — 프로그램 스크롤 내용 밖
	assert_bool(_d.editor.program_area.content().is_ancestor_of(s)).is_false()
	_d.editor.clear_ghosts()
	await _d.frames(1)
	assert_bool(s.visible).is_false()


# ------------------------------------------------------------------ ③ 누름 = 탭 추가와 같은 Insert 1회 · ↶ 한 번에

func test_click_turn_ghost_inserts_at_cursor_and_undo_reverts_one_step() -> void:
	await _d.open(self, PALETTE)
	await _d.click(_d.tile(&"turn_left"))
	var placed: Array[int] = []
	_d.editor.ghost_placed.connect(func(i: int) -> void: placed.append(i))
	_d.editor.show_ghosts([{"block_id": "move_forward", "params": {"steps": 3}, "depth": 0},
			{"block_id": "turn_right", "params": {}, "depth": 0}] as Array[Dictionary])
	await _d.frames(3)
	var before: Array = _d.editor.get_program().to_dict().get("main", []) as Array
	# 차례가 아닌 유령(둘째)을 누르면 아무 일도 없다
	await _d.click(_strip().slot(1))
	await _d.frames(1)
	assert_array(_d.editor.get_program().to_dict().get("main", []) as Array).is_equal(before)
	assert_array(placed).is_empty()
	# 차례(첫째) = 커서 자리(main 끝)에 해답 값 그대로
	await _d.click(_strip().slot(0))
	await _d.frames(2)
	assert_array(_d.main_ids()).is_equal(["turn_left", "move_forward"])
	assert_int(int(_d.editor.get_program().get_main()[1].params.get("steps", -1))).is_equal(3)
	assert_array(placed).is_equal([0])
	assert_str(String(_strip().slot_state(0))).is_equal("done")
	assert_str(String(_strip().slot_state(1))).is_equal("turn")
	assert_bool((_strip().slot(0) as GhostStrip.Slot).check.visible).is_true()
	await _d.click(_strip().slot(1))
	await _d.frames(2)
	assert_array(_d.main_ids()).is_equal(["turn_left", "move_forward", "turn_right"])
	assert_int(_strip().turn()).is_equal(-1)
	# ↶(실제 누름) 한 번 = 마지막 유령 하나만 빠지고 그 유령이 다시 차례
	await _d.click(_d.editor.program_area.undo_button)
	await _d.frames(2)
	assert_array(_d.main_ids()).is_equal(["turn_left", "move_forward"])
	assert_int(_strip().turn()).is_equal(1)
	await _d.click(_d.editor.program_area.undo_button)
	await _d.frames(2)
	assert_array(_d.editor.get_program().to_dict().get("main", []) as Array).override_failure_message("two undos = before the ghosts").is_equal(before)
	assert_int(_strip().turn()).is_equal(0)


## 감싸는 유령을 넣으면 커서는 몸통 안 → 다음(안쪽) 유령이 그 안에 들어간다. 같은 차례를 팔레트 탭 + 숫자 바꾸기로 하면 같은 모양(같은 연산)
func test_wrapper_ghost_then_inner_ghost_goes_into_body() -> void:
	await _d.open(self, PALETTE)
	_d.editor.show_ghosts([{"block_id": "repeat_times", "params": {"count": 3}, "depth": 0},
			{"block_id": "move_forward", "params": {"steps": 2}, "depth": 1}] as Array[Dictionary])
	await _d.frames(3)
	await _d.click(_strip().slot(0))
	await _d.frames(2)
	await _d.click(_strip().slot(1))
	await _d.frames(2)
	var main: Array[ProgramNode] = _d.editor.get_program().get_main()
	assert_int(main.size()).is_equal(1)
	assert_str(String(main[0].block_id)).is_equal("repeat_times")
	assert_int(int(main[0].params.get("count", -1))).is_equal(3)
	assert_array(_d.body_ids(main[0].node_id)).is_equal(["move_forward"])
	assert_int(int(main[0].body[0].params.get("steps", -1))).is_equal(2)
	# 탭 추가로 같은 차례 → 같은 나무 모양(블록 종류·자리) — 다른 점은 해답 값뿐
	var ghost_shape: Array = _shape(_d.editor.get_program().to_dict().get("main", []) as Array)
	await _d.close()
	_d = D.new()
	await _d.open(self, PALETTE)
	await _d.click(_d.tile(&"repeat_times"))
	await _d.click(_d.tile(&"move_forward"))
	assert_array(_shape(_d.editor.get_program().to_dict().get("main", []) as Array)).is_equal(ghost_shape)


static func _shape(list: Array) -> Array:
	var out: Array = []
	for n: Variant in list:
		var d: Dictionary = n
		out.append([String(d.get("block_id", "")), _shape(d.get("body", []) as Array)])
	return out


## 거절(블록 수 한도) = 팔레트 탭과 같은 이유 말풍선 · 프로그램 그대로 · 유령은 차례 그대로. 잠금(실행 중)도 탭과 같은 안내
func test_refusals_match_palette_tap() -> void:
	var pal: Dictionary = PALETTE.duplicate(true)
	pal["max_blocks"] = 1
	await _d.open(self, pal)
	await _d.click(_d.tile(&"jump"))
	await _d.click(_d.tile(&"turn_left"))                 # 한도 — 탭 거절
	var tap_notice: String = _d.editor.last_notice_key()
	assert_str(tap_notice).is_not_empty()
	var before: Dictionary = _d.editor.get_program().to_dict()
	_d.editor.show_ghosts([{"block_id": "turn_left", "params": {}, "depth": 0}] as Array[Dictionary])
	await _d.frames(3)
	await _d.click(_strip().slot(0))
	await _d.frames(2)
	assert_dict(_d.editor.get_program().to_dict()).is_equal(before)
	assert_str(_d.editor.last_notice_key()).is_equal(tap_notice)
	assert_int(_strip().turn()).is_equal(0)
	await _d.close()
	_d = D.new()
	await _d.open(self, PALETTE)
	_d.editor.show_ghosts([{"block_id": "jump", "params": {}, "depth": 0}] as Array[Dictionary])
	_d.editor.set_locked(true)
	await _d.frames(3)
	await _d.click(_d.tile(&"jump"))
	var lock_notice: String = _d.editor.last_notice_key()
	await _d.click(_strip().slot(0))
	await _d.frames(2)
	assert_array(_d.main_ids()).is_empty()
	assert_str(_d.editor.last_notice_key()).is_equal(lock_notice)


# ------------------------------------------------------------------ ④ 키보드: 띠 = 정지점 하나 · Enter·Space

func test_keyboard_enter_and_space_insert_the_turn_ghost() -> void:
	await _d.open(self, PALETTE)
	_d.editor.show_ghosts([_g("jump"), _g("turn_right")])
	await _d.frames(3)
	var s: GhostStrip = _strip()
	assert_int(s.focus_mode).is_equal(Control.FOCUS_ALL)
	s.grab_focus()
	await _d.frames(1)
	await _d.key(KEY_ENTER)
	await _d.frames(2)
	assert_array(_d.main_ids()).is_equal(["jump"])
	await _d.key(KEY_SPACE)
	await _d.frames(2)
	assert_array(_d.main_ids()).is_equal(["jump", "turn_right"])
	await _d.key(KEY_ENTER)                                 # 모두 넣음 — 더 없음
	await _d.frames(2)
	assert_array(_d.main_ids()).is_equal(["jump", "turn_right"])


static func _g(block_id: String) -> Dictionary:
	return {"block_id": block_id, "params": {}, "depth": 0}


# ------------------------------------------------------------------ ⑤ 팔레트 빛남

func test_palette_glow_marks_only_those_tiles_and_scrolls_into_view() -> void:
	await _d.open(self, LONG_PALETTE, {}, "", false, true)     # Compact — 14 타일이 넘친다
	var pv: PaletteView = _d.editor.palette_view
	var scroll: ScrollContainer = pv.find_child("Scroll", true, false) as ScrollContainer
	scroll.scroll_vertical = 0
	pv.grab_focus()
	await _d.frames(2)
	var last: Control = _d.editor.palette_tile(&"sense_goal")
	assert_bool(scroll.get_global_rect().encloses(last.get_global_rect())).override_failure_message("precondition: last tile starts hidden").is_false()
	pv.set_hint_glow(PackedStringArray(["sense_goal", "move_forward"]))
	await _d.frames(3)
	var lit: Array[String] = []
	for t: BlockView.Part in pv.glowing_tiles():
		lit.append(String(t.block_id))
	lit.sort()
	assert_array(lit).is_equal(["move_forward", "sense_goal"])
	assert_int(scroll.scroll_vertical).override_failure_message("first glowing tile (move_forward — palette order) is visible — no scroll").is_equal(0)
	pv.set_hint_glow(PackedStringArray(["sense_goal"]))
	await _d.frames(3)
	assert_int(scroll.scroll_vertical).override_failure_message("glow did not scroll the hidden tile into view").is_greater(0)
	assert_bool(scroll.get_global_rect().grow(1.0).encloses((_d.editor.palette_tile(&"sense_goal") as Control).get_global_rect())).is_true()
	assert_object(_d.suite.get_viewport().gui_get_focus_owner()).override_failure_message("glow moved keyboard focus").is_same(pv)
	# 편집(팔레트 다시 만들기) 뒤에도 빛은 그대로
	await _d.click(_d.tile(&"move_forward"))
	await _d.frames(2)
	assert_bool((_d.editor.palette_tile(&"sense_goal") as BlockView.Part).glow).is_true()
	assert_bool((_d.editor.palette_tile(&"move_forward") as BlockView.Part).glow).is_false()
	pv.set_hint_glow(PackedStringArray())
	await _d.frames(1)
	assert_array(pv.glowing_tiles()).is_empty()


## 한도로 흐려진 타일도 빛은 보인다(dim과 glow가 함께 — 이유 툴팁 그대로)
func test_glow_shows_on_a_dimmed_tile() -> void:
	var pal: Dictionary = PALETTE.duplicate(true)
	pal["max_blocks"] = 1
	await _d.open(self, pal)
	await _d.click(_d.tile(&"jump"))
	_d.editor.palette_view.set_hint_glow(PackedStringArray(["turn_right"]))
	await _d.frames(2)
	var t: BlockView.Part = _d.editor.palette_tile(&"turn_right") as BlockView.Part
	assert_bool(t.dim).is_true()
	assert_bool(t.glow).is_true()
	assert_str(t.tooltip_text).is_not_empty()
