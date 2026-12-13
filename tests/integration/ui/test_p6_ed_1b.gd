extends GdUnitTestSuite
## (P6-ED 단계 1b — 계획 ID 없음) AX·AR 위젯을 편집기·HUD에 잇는 것을 **실제 셸 퍼즐 화면 + 실제 모듈 + 실제 입력**으로 보고, 붙었다는 것만이 아니라
## **그려진 값**(Part가 _draw에서 쓴 바탕·윤곽·무늬 띠, 라벨 글자색·이름판, 격자 점 색, 말한 글)을 잰다.
##   ① CR-AX-2 🔊: 미션 패널 · 힌트 카드 · 실패 패널의 SpeakSlot에 AX SpeakButton — 설정 read_aloud 켬 + 음성 있음이면 보임 · **키보드(Tab → Enter)로**
##      누르면 그 패널에 그려진 번역 문장을 읽음 · 퍼즐 화면 Tab 사슬에 들어감 · 설정을 끄면 단추·자리가 숨고 사슬에서 빠짐.
##   ② CR-AX-3 색 무늬: 설정 color_patterns 켬 = 문장 블록 머리 · 팔레트 타일 왼쪽에 카테고리 무늬 띠가 **그려짐**(띠 사각형 · 무늬 이름 = 그 블록 색 이름) ·
##      띠가 글·아이콘과 겹치지 않음(타일 이름은 띠 오른쪽) · 식 블록(알약·육각) = 띠 없음 · 목표 칩 = 무늬 없음(Q-AX-1) · 끄면 사라짐.
##   ③ CR-AX-4 고대비: 설정 high_contrast 켬 = 블록 바탕은 카테고리 색 그대로 + 둘레 3 px 검정 · 블록 이름 = 흰 이름판 위 검정(흰 글자 반복 블록 포함) ·
##      칩 글 · 도구 단추 · 프로그램 영역 격자 · HUD 오버레이가 고대비 값 · 블록 크기는 그대로(판이 배치를 바꾸지 않음) · 끄면 돌아옴.
##   ④ AR NewBlockArt: 새 블록 카드 Demo 자리에 그 블록의 그림(동작 종류 · 범주 칩 색) · 리본 글 = 로캘 키(ko "새것" → en "NEW") · 둘이면 줄인 그림이
##      카드 안 · 움직임 있음 = 장면이 흐름, 줄이기 = 멈춘 한 장(STILL_PHASE).
## **실물**: 셸 전부 · 실제 W1·W4 모듈 · CodingEditorScreen · BlockEditor · PaletteView · BlockView · BoardOverlay · HintCard · FailurePanel · MissionPanel ·
##   NewBlockCard · NewBlockArt · SpeakButton · ThemeFactory(고대비 테마) · SettingsService. **대역**: TestServices(InMemory 저장 · FakeClock) ·
##   FakeSpeechPort(운영체제 음성 대신 — 소리 0, AppServices.speech 조립은 I0 CR-AX-1).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const WORLD: StringName = &"adventure_island"
const W1_S02: StringName = &"adventure_island.s02"
const W1_S04: StringName = &"adventure_island.s04"
const W4_S12: StringName = &"space_adventure.s12"
const WAIT_MAX_MS: int = 20000
const TAB_MAX: int = 48

var _sh: ShellFixture = null
var _screen: CodingEditorScreen = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	_sh.services.settings.set_value(&"gameplay", &"execution_speed", 3.0)


func after_test() -> void:
	NewBlockCard.demo_provider = Callable()
	var st: SettingsService = _sh.services.settings
	st.set_value(&"gameplay", &"execution_speed", 1.0)
	for k: StringName in [&"reduce_motion", &"read_aloud", &"color_patterns", &"high_contrast"]:
		st.set_value(&"accessibility", k, false)
	st.set_value(&"accessibility", &"text_size", "normal")
	_sh.services.localization.set_locale("ko")
	_sh.services.stage_manager.allow_locked = false
	var errs: Array[Dictionary] = _sh.mem_log.unconsumed_errors()
	await _sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


# ------------------------------------------------------------------ 도우미

func _enter(stage_id: StringName, seen_blocks: Array = []) -> bool:
	var seen: Array = seen_blocks
	if seen.is_empty():
		for d: BlockDefinition in _sh.services.blocks.get_all():
			seen.append(String(d.block_id))
	_sh.services.progression.mark_world_entered(WORLD)
	_sh.services.save.get_data().ui_state["seen_blocks"] = seen
	_sh.services.save.get_data().ui_state["seen_tips"] = ["tutorial:" + String(stage_id), "step_mode"]
	_sh.services.stage_manager.allow_locked = true
	var game: GameManager = _sh.services.game
	if not game.open_test_scene(ShellFixture.TEST_SCENE).ok:
		return false
	await _sh.idle()
	if not game.enter_stage(stage_id).ok:
		return false
	await _sh.idle()
	_screen = _sh.ui().get_top_screen() as CodingEditorScreen
	var stage: PuzzleStage = _sh.scenes().get_current_content() as PuzzleStage
	if _screen == null or stage == null:
		return false
	stage.get_camera_rig().skip_intro()
	await _sh.frames(3)
	return true


func _all_blocks_but(skip: Array) -> Array:
	var out: Array = []
	for d: BlockDefinition in _sh.services.blocks.get_all():
		if not skip.has(String(d.block_id)):
			out.append(String(d.block_id))
	return out


func _fill_par(stage_id: StringName) -> bool:
	var sol: Dictionary = {}
	for r: Variant in _sh.services.worlds.get_stage(stage_id).reference_solutions():
		if String((r as Dictionary).get("solution_id", "")) == "par":
			sol = (r as Dictionary)["program"]
	if sol.is_empty():
		return false
	var filled: Result = ProgramFill.fill(_screen.editor.get_program(), sol)
	await _sh.frames(4)
	return filled.ok


func _wait(cond: Callable) -> bool:
	var t0: int = Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - t0 > WAIT_MAX_MS:
			return false
		await get_tree().process_frame
	return true


func _click(c: Control) -> void:
	var at: Vector2 = c.get_global_rect().get_center()
	await _sh.frames(1)
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		ev.position = at
		ev.global_position = at
		get_viewport().push_input(ev, true)
		await _sh.frames(1)
	await _sh.frames(3)


func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		get_viewport().push_input(ev, true)
		await _sh.frames(1)
	await _sh.frames(2)


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


func _tab_to(want: Control) -> bool:
	for i: int in range(TAB_MAX):
		if _focus() == want:
			return true
		await _key(KEY_TAB)
	return _focus() == want


static func _find_script(n: Node, cls: String) -> Array[Node]:
	var out: Array[Node] = []
	if n.get_script() != null and (n.get_script() as Script).get_global_name() == cls:
		out.append(n)
	for c: Node in n.get_children():
		out.append_array(_find_script(c, cls))
	return out


func _heads() -> Array[BlockView]:
	var out: Array[BlockView] = []
	for v: Variant in _screen.editor._ctx.views.values():
		var bv: BlockView = v as BlockView
		if is_instance_valid(bv) and bv.head != null:
			out.append(bv)
	return out


func _first_head(category: StringName) -> BlockView:
	for bv: BlockView in _heads():
		if bv.category == category and not bv.is_expression():
			return bv
	return null


## 블록 머리 이름 라벨(블록 윗면 위 InkLabel — 칩 안 글은 빼고)
static func _name_label(bv: BlockView) -> BlockView.InkLabel:
	for c: Node in bv.head.get_children():
		if c is BlockView.InkLabel and (c as BlockView.InkLabel).on_block:
			return c as BlockView.InkLabel
	return null


func _setting(section: StringName, key: StringName, value: Variant) -> void:
	_sh.services.settings.set_value(section, key, value)
	await _sh.frames(4)


# ------------------------------------------------------------------ ① CR-AX-2 🔊

## W1 s04: 음성 있음(대역 포트) + 설정 read_aloud 켬 → 미션 · 힌트 · 실패 패널의 🔊 = AX SpeakButton이 보임 · **Tab으로 가서 Enter** = 그 패널에
## 그려진 번역 문장을 읽음(키가 아님) · 힌트·실패 단추는 퍼즐 화면 Tab 사슬에 있음 → 설정을 끄면 단추·자리가 숨고 사슬에서 빠짐
func test_speak_buttons_read_the_drawn_text_by_keyboard() -> void:
	var s: AppServices = _sh.services
	var fake: FakeSpeechPort = FakeSpeechPort.with_voices({"ko": ["ko.voice.a"], "en": ["en.voice.a"]})
	s.speech = fake
	assert_bool(await _enter(W1_S04)).override_failure_message("puzzle did not open").is_true()
	await _setting(&"accessibility", &"read_aloud", true)
	var st: StageDefinition = s.worlds.get_stage(W1_S04)
	# --- 미션 패널(📜): 단추 = 자리 안 SpeakButton · Tab → Enter = 미션 문장
	_screen.top_bar.mission_pressed.emit()
	await _sh.idle(3)
	var found: Array[Node] = _find_script(get_tree().root, "MissionPanel")
	assert_int(found.size()).override_failure_message("mission panel did not open").is_equal(1)
	var panel: MissionPanel = found[0] as MissionPanel
	var ms: SpeakSlot = panel.find_child("SpeakSlot", true, false) as SpeakSlot
	assert_object(ms).is_not_null()
	var mb: SpeakButton = ms.button() as SpeakButton
	assert_object(mb).override_failure_message("mission slot holds no SpeakButton").is_not_null()
	assert_bool(mb.is_visible_in_tree() and ms.visible).override_failure_message("mission 🔊 hidden with voices + read_aloud").is_true()
	assert_bool(panel.get_global_rect().encloses(mb.get_global_rect())).override_failure_message("🔊 %s outside panel %s" % [mb.get_global_rect(), panel.get_global_rect()]).is_true()
	assert_bool(await _tab_to(mb)).override_failure_message("mission 🔊 not reachable by Tab (focus %s)" % _focus()).is_true()
	await _key(KEY_ENTER)
	assert_int(fake.speak_calls.size()).override_failure_message("Enter on mission 🔊 did not speak").is_equal(1)
	assert_str(String(fake.speak_calls[0]["text"])).contains(TranslationServer.translate(st.briefing_key))
	assert_str(String(fake.speak_calls[0]["text"])).not_contains(st.briefing_key)
	await _key(KEY_ESCAPE)
	await _sh.idle(2)
	# --- 힌트 카드: 퍼즐 화면 Tab 사슬 → Enter = 힌트 문장
	var overlay: BoardOverlay = _screen.board_frame.get_overlay()
	await _click(_screen.control_bar.hint_button)
	assert_bool(overlay.hint_card.is_visible_in_tree()).is_true()
	var hb: SpeakButton = overlay.hint_card.speak_slot.button() as SpeakButton
	assert_object(hb).override_failure_message("hint slot holds no SpeakButton").is_not_null()
	assert_bool(hb.is_visible_in_tree()).is_true()
	assert_array(_screen.focus_chain()).contains([hb])
	assert_bool(await _tab_to(hb)).override_failure_message("hint 🔊 not reachable by Tab (focus %s)" % _focus()).is_true()
	await _key(KEY_ENTER)
	assert_int(fake.speak_calls.size()).is_equal(2)
	var hint_key: String = ""
	for h: Variant in st.to_dict().get("hints", []):
		if int((h as Dictionary).get("level", 0)) == 1:
			hint_key = String((h as Dictionary).get(CodingEditorScreen.HINT_KEY_FIELD, ""))
	assert_str(String(fake.speak_calls[1]["text"])).is_equal(TranslationServer.translate(hint_key))
	await _click(overlay.hint_card.close_button)
	# --- 실패 패널: 앞으로 한 번만 → 목표 미달 → Tab → Enter = 응원 + 실패 문장
	await _click(_screen.editor.palette_tile(&"move_forward"))
	await _click(_screen.control_bar.run_button)
	assert_bool(await _wait(func() -> bool: return overlay.failure_panel.visible)).override_failure_message("no failure panel").is_true()
	var fb: SpeakButton = overlay.failure_panel.speak_slot.button() as SpeakButton
	assert_object(fb).is_not_null()
	assert_bool(fb.is_visible_in_tree()).is_true()
	assert_array(overlay.layout_problems()).override_failure_message("failure panel with 🔊 does not fit: %s" % [overlay.layout_problems()]).is_empty()
	assert_bool(await _tab_to(fb)).override_failure_message("failure 🔊 not reachable by Tab (focus %s)" % _focus()).is_true()
	await _key(KEY_ENTER)
	assert_int(fake.speak_calls.size()).is_equal(3)
	var said: String = String(fake.speak_calls[2]["text"])
	for n: String in ["Cheer", "Message"]:
		var lab: Label = overlay.failure_panel.find_child(n, true, false) as Label
		assert_str(said).contains(lab.text)
	assert_str(said).not_contains("core.")
	# --- 설정 끔 = 숨김 · 자리 숨김 · 사슬에서 빠짐
	await _setting(&"accessibility", &"read_aloud", false)
	assert_bool(fb.visible or overlay.failure_panel.speak_slot.visible).override_failure_message("🔊 stays after read_aloud off").is_false()
	assert_bool(hb.visible or overlay.hint_card.speak_slot.visible).is_false()
	assert_array(_screen.focus_chain()).not_contains([fb, hb])


# ------------------------------------------------------------------ ② CR-AX-3 색 무늬

## W4 s12 기준 해답: 설정 color_patterns 끔 = 띠 없음 → 켬 = 문장 블록 머리(이동·반복·판단·함수·변수)와 팔레트 타일마다 왼쪽 띠가 그려짐(띠 사각형 ·
## 무늬 이름 = 그 블록 색 이름) · 타일 이름은 띠 오른쪽(겹침 없음 · 타일 안) · 식 블록 = 띠 없음 · 목표 칩 = PatternBand 없음 → 끔 = 다시 없음
func test_color_patterns_draw_a_band_on_blocks_and_tiles() -> void:
	assert_bool(await _enter(W4_S12)).override_failure_message("puzzle did not open").is_true()
	assert_bool(await _fill_par(W4_S12)).override_failure_message("fill failed").is_true()
	for bv: BlockView in _heads():
		assert_float(bv.head.drawn_band.size.x).override_failure_message("band drawn with patterns off: %s" % bv.block_id).is_equal(0.0)
	await _setting(&"accessibility", &"color_patterns", true)
	assert_bool(_screen.editor.color_patterns()).is_true()
	var cats: Dictionary = {}
	var exprs: int = 0
	for bv2: BlockView in _heads():
		var want: StringName = BlockStyles.style_name(bv2.def.category, bv2.def.block_type)
		if bv2.is_expression():
			exprs += 1
			assert_float(bv2.head.drawn_band.size.x).override_failure_message("expression %s got a band" % bv2.block_id).is_equal(0.0)
			continue
		assert_str(String(bv2.head.pattern)).is_equal(String(want))
		var band: Rect2 = bv2.head.drawn_band
		assert_float(band.size.x).override_failure_message("no band drawn on %s" % bv2.block_id).is_equal(ColorPatterns.BAND_WIDTH)
		assert_bool(Rect2(Vector2.ZERO, bv2.head.size).encloses(band)).override_failure_message("band %s outside head %s" % [band, bv2.head.size]).is_true()
		assert_bool(ColorPatterns.pattern_of(want) != &"").is_true()
		var first: Control = bv2.head.get_child(0) as Control
		assert_float(first.position.x).override_failure_message("%s content overlaps the band" % bv2.block_id).is_greater_equal(band.end.x)
		cats[String(bv2.category)] = true
	assert_array(cats.keys()).contains(["motion", "loop", "condition", "function", "variable"])
	assert_int(exprs).is_greater(0)
	var pv: PaletteView = _screen.editor.palette_view
	assert_bool(pv.tiles.is_empty()).is_false()
	for t: BlockView.Part in pv.tiles:
		var d: BlockDefinition = _sh.services.blocks.get_block(t.block_id)
		assert_str(String(t.pattern)).is_equal(String(BlockStyles.style_name(d.category, d.block_type)))
		assert_float(t.drawn_band.size.x).override_failure_message("tile %s has no band" % t.name).is_equal(ColorPatterns.BAND_WIDTH)
		var nm: Control = t.get_node(^"Name") as Control
		assert_float(nm.position.x).is_greater_equal(t.drawn_band.end.x)
		assert_float(nm.position.x + nm.size.x).override_failure_message("tile %s name overflows" % t.name).is_less_equal(t.size.x + 0.5)
	assert_array(_find_script(_screen.top_bar, "PatternBand")).override_failure_message("goal chips must have no pattern (Q-AX-1)").is_empty()
	# 글자 크게(Compact 1280×720 그대로): 띠 자리만큼 넓힌 여백에도 타일은 팔레트 폭 안 · 이름은 띠 오른쪽 · 타일 안
	await _setting(&"accessibility", &"text_size", "large")
	await _sh.frames(4)
	var list_r: Rect2 = pv.scroll_rect()
	for t3: BlockView.Part in pv.tiles:
		var nm3: Control = t3.get_node(^"Name") as Control
		assert_float(t3.size.x).override_failure_message("large text: tile %s wider (%.0f) than the palette (%.0f)" % [t3.name, t3.size.x, list_r.size.x]).is_less_equal(list_r.size.x)
		assert_float(nm3.position.x).is_greater_equal(t3.drawn_band.end.x)
		assert_float(nm3.position.x + nm3.size.x).is_less_equal(t3.size.x + 0.5)
	await _setting(&"accessibility", &"text_size", "normal")
	await _setting(&"accessibility", &"color_patterns", false)
	for bv3: BlockView in _heads():
		assert_float(bv3.head.drawn_band.size.x).is_equal(0.0)
	for t2: BlockView.Part in pv.tiles:
		assert_float(t2.drawn_band.size.x).is_equal(0.0)


# ------------------------------------------------------------------ ③ CR-AX-4 고대비

## W4 s12 기준 해답: 보통 = 둘레 없음 · 이름 = 카테고리 글자색(반복 = 흰 글자) · 판 없음 → 고대비 켬 = 블록 바탕은 카테고리 색 그대로 · 둘레 3 px 검정 ·
## 이름 = 흰 판 위 검정(반복·이동 모두) · 팔레트 타일 이름도 판 · 칩 글 검정 · 도구 단추 = 흰 바탕 + 검정 둘레 · 격자 점 = #595959 · 오버레이 색 묶음 =
## 고대비 값 · 블록 머리 크기 그대로 → 끔 = 원래 값
func test_high_contrast_reaches_blocks_and_editor_drawing() -> void:
	assert_bool(await _enter(W4_S12)).is_true()
	assert_bool(await _fill_par(W4_S12)).is_true()
	var loop_v: BlockView = _first_head(&"loop")
	var move_v: BlockView = _first_head(&"motion")
	assert_object(loop_v).is_not_null()
	assert_object(move_v).is_not_null()
	var loop_name: BlockView.InkLabel = _name_label(loop_v)
	var move_name: BlockView.InkLabel = _name_label(move_v)
	assert_object(loop_name).is_not_null()
	assert_object(move_name).is_not_null()
	var pa: ProgramAreaView = _screen.editor.program_area
	var undo: BlockView.Part = pa.undo_button as BlockView.Part
	assert_object(undo).is_not_null()
	var tile: BlockView.Part = _screen.editor.palette_view.tiles[0]
	var tile_name: BlockView.FitLabel = tile.get_node(^"Name") as BlockView.FitLabel
	var chip_label: Label = null
	for p: Variant in _screen.editor._ctx.parts:
		var part: BlockView.Part = p as BlockView.Part
		if is_instance_valid(part) and part.role == &"chip" and part.get_child_count() > 0:
			chip_label = part.get_child(0) as Label
			break
	assert_object(chip_label).is_not_null()
	var loop_size: Vector2 = loop_v.head.size
	# --- 보통
	assert_float(loop_v.head.drawn_edge.a).is_equal(0.0)
	assert_object(loop_v.head.drawn_face).is_equal(BlockStyles.fill_of(&"loop"))
	assert_object(loop_name.get_theme_color(&"font_color")).is_equal(BlockStyles.text_of(&"loop"))      # 흰 글자
	assert_bool(loop_name.is_plated()).is_false()
	assert_object(pa.grid_color()).is_equal(UiTokens.PROGRAM_GRID)
	assert_object((_screen.get_node(^"Background") as ColorRect).color).is_equal(UiTokens.SKY_BOTTOM)
	assert_object(undo.drawn_face).is_equal(UiTokens.PAPER)
	assert_object(undo.drawn_edge).is_equal(Color(0, 0, 0, 0))
	# --- 고대비 켬
	await _setting(&"accessibility", &"high_contrast", true)
	assert_bool(_sh.ui().is_high_contrast()).is_true()
	assert_bool(BlockView.is_high_contrast(loop_v)).override_failure_message("puzzle screen did not get the high-contrast theme").is_true()
	for bv: BlockView in [loop_v, move_v]:
		var cat: StringName = bv.category
		assert_object(bv.head.drawn_face).override_failure_message("%s fill changed under high contrast" % cat).is_equal(BlockStyles.fill_of(cat))
		assert_object(bv.head.drawn_edge).override_failure_message("%s has no 3 px black edge" % cat).is_equal(UiTokens.HC_INK)
	for l: BlockView.InkLabel in [loop_name, move_name]:
		assert_bool(l.is_plated()).override_failure_message("%s: no white name plate" % l.text).is_true()
		assert_object(l.get_theme_color(&"font_color")).is_equal(UiTokens.HC_INK)
		var plate: StyleBoxFlat = l.get_theme_stylebox(&"normal") as StyleBoxFlat
		assert_object(plate.bg_color).is_equal(UiTokens.HC_PAPER)
		assert_float(ColorPatterns.contrast_ratio(plate.bg_color, l.get_theme_color(&"font_color"))).is_greater_equal(7.0)
	assert_bool(tile_name.is_plated()).override_failure_message("palette tile name has no plate").is_true()
	assert_object(tile_name.get_theme_color(&"font_color")).is_equal(UiTokens.HC_INK)
	assert_object(chip_label.get_theme_color(&"font_color")).is_equal(UiTokens.HC_INK)
	assert_object(pa.grid_color()).is_equal(UiTokens.HC_PROGRAM_GRID)
	assert_object(undo.drawn_face).is_equal(UiTokens.HC_PAPER)
	assert_object(undo.drawn_edge).is_equal(UiTokens.HC_INK)
	assert_object(tile.drawn_edge).is_equal(UiTokens.HC_INK)
	var overlay: BoardOverlay = _screen.board_frame.get_overlay()
	assert_object(BlockView.pal(overlay, &"sky_bottom")).is_equal(UiTokens.HC_SKY_BOTTOM)
	assert_object((_screen.get_node(^"Background") as ColorRect).color).override_failure_message("puzzle background ignores high contrast").is_equal(UiTokens.HC_SKY_BOTTOM)
	assert_object(BlockView.pal(overlay.hint_card, &"ink")).is_equal(UiTokens.HC_INK)
	assert_object(loop_v.head.size).override_failure_message("name plate changed the block size").is_equal(loop_size)
	# --- 끔 = 원래대로
	await _setting(&"accessibility", &"high_contrast", false)
	assert_float(loop_v.head.drawn_edge.a).is_equal(0.0)
	assert_bool(loop_name.is_plated()).is_false()
	assert_object(loop_name.get_theme_color(&"font_color")).is_equal(BlockStyles.text_of(&"loop"))
	assert_object(pa.grid_color()).is_equal(UiTokens.PROGRAM_GRID)
	assert_object(undo.drawn_edge).is_equal(Color(0, 0, 0, 0))


# ------------------------------------------------------------------ ④ AR NewBlockArt

## W1 s02(새 블록 = 왼쪽·오른쪽 돌기): 제공자 대역 없이 실제 AR 그림 — 블록마다 NewBlockArt(동작 종류 turn · 범주 칩 색 = motion) · 리본 글 = ko "새것" ·
## 두 그림이라 192×120 칸(장면 0.6배) · 카드 안 · 움직임 있음 = 장면 흐름 → en으로 바꾸면 리본 "NEW" → 움직임 줄이기 카드(블록 하나 — 240×160 칸 ·
## 0.75배) = 멈춘 한 장
func test_new_block_card_shows_ar_art_with_localized_ribbon() -> void:
	assert_bool(await _enter(W1_S02, _all_blocks_but(["turn_left", "turn_right"]))).override_failure_message("puzzle did not open").is_true()
	var card: NewBlockCard = _screen.new_block_card
	assert_object(card).override_failure_message("new block card did not open").is_not_null()
	await _sh.frames(3)
	var arts: Array[NewBlockArt] = card.arts()
	assert_int(arts.size()).is_equal(2)
	var card_panel: Control = card.find_child("Card", true, false) as Control
	assert_object(card_panel).is_not_null()
	var box: Rect2 = card_panel.get_global_rect()
	for a: NewBlockArt in arts:
		assert_str(String(a.get_kind())).is_equal("turn")
		assert_object(a.get_chip_color()).is_equal(BlockStyles.fill_of(&"motion"))
		assert_str(a.get_ribbon_text()).is_equal("새것")
		assert_str(a.get_ribbon_text()).is_equal(TranslationServer.translate(NewBlockCard.RIBBON_KEY))
		assert_bool(a.get_reduce_motion()).is_false()
		assert_object(a.size).is_equal(NewBlockCard.DEMO_SIZE_MANY)                                   # 두 그림 = 192×120 칸
		assert_float(NewBlockArt.fit_transform(a.size).get_scale().x).is_equal_approx(0.6, 0.001)        # 그려진 장면 배율(AR fit_transform)
		assert_bool(a.is_visible_in_tree()).is_true()
		var ar: Rect2 = a.get_global_rect()
		assert_bool(box.grow(1.0).encloses(ar)).override_failure_message("art %s outside card %s" % [ar, box]).is_true()
	assert_bool(card.ok_button().get_global_rect().intersects(get_viewport().get_visible_rect())).is_true()
	var ph0: float = arts[0].get_phase()
	await _sh.frames(10)
	assert_float(arts[0].get_phase()).override_failure_message("art does not move without reduce_motion").is_not_equal(ph0)
	_sh.services.localization.set_locale("en")
	await _sh.frames(2)
	assert_str(arts[0].get_ribbon_text()).is_equal("NEW")
	_sh.services.localization.set_locale("ko")
	await _sh.frames(2)
	await _key(KEY_ENTER)
	# 움직임 줄이기 + 블록 하나
	await _setting(&"accessibility", &"reduce_motion", true)
	var one := NewBlockCard.new()
	one.setup(_sh.services, {"block_ids": ["repeat_times"], "stage_id": ""})
	add_child(one)
	await _sh.frames(3)
	var a1: Array[NewBlockArt] = one.arts()
	assert_int(a1.size()).is_equal(1)
	assert_bool(a1[0].get_reduce_motion()).is_true()
	assert_str(String(a1[0].get_kind())).is_equal("repeat")
	assert_object(a1[0].get_chip_color()).is_equal(BlockStyles.fill_of(&"loop"))
	assert_object(a1[0].size).is_equal(NewBlockCard.DEMO_SIZE)                                        # 블록 하나 = 240×160 칸
	assert_float(NewBlockArt.fit_transform(a1[0].size).get_scale().x).is_equal_approx(0.75, 0.001)
	await _sh.frames(10)
	assert_float(a1[0].get_phase()).override_failure_message("reduce_motion art is not a still picture").is_equal(NewBlockArt.STILL_PHASE)
	one.queue_free()
	await _sh.frames(1)
