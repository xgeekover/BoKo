extends GdUnitTestSuite
## (P6-LG — 화면 기능 시험, 계획 ID 없음) 배움 노트 `learning_guide`(WF-13 · UI_UX_SPEC §2.1 「P6 새 화면」)와 일시정지 「📖 배움 노트」(WF-10):
## ① 모델 = 데이터·진행에서 계산(본 블록 범주별 · 못 본 개수 · 예시 · 학습 목표 ✔/○ · 닿지 않은 섬 수 · 만난 분류 · 본 이야기 · 과정 도장 · 튜토리얼 열림)
## ② 그린 값: 탭마다 노드·글(키·인수) · 못 본 블록은 개수만 · 닿지 않은 섬·잠긴 튜토리얼 · 숫자·퍼센트 없음
## ③ 목적지: 🎬 보기 = GameManager replay_world_intro(대기 Route = HUB + play_cutscene) · 퍼즐에서 연 노트 = 비활성 + 안내 · 일시정지 📖 = push(&"learning_guide",
##   {tab: blocks, stage_id}) — PAUSED 그대로 · Esc/뒤로 = pop → 메뉴 단추로 초점
## ④ 키보드 길(Tab → 탭들 → 목록 카드 · Enter = 탭 고르기 · Shift+Tab → 뒤로 · Enter = 닫기) ⑤ 튜토리얼 다시 보기 = 단계 글 넘김 · **저장 쓰기 0**(seen_tips 그대로)
## ⑥ 움직임 줄이기 = 보코 그림 멈춤(설정이 바뀌면 따른다).
## **등록 전(N-LG-02)**: UIManager.SCREENS에 아직 없다(등록 = I0). 이 시험은 `GuideUi`(UIManager 하위 — 이 화면 한 줄만 더한 표로 `_instance`를
##   부른다 · has_screen 참)로 **제품 push/pop/back 길 그대로** 연다. 등록 뒤에도 그대로 돈다.
## **실물**: 제품 조립(TestServices → CompositionRoot) · 실제 모듈 4개(res://modules) · Core 카탈로그 · BlockRegistry · WorldRegistry · ProgressionService ·
##   GameManager · StageManager · UIManager · 일시정지 메뉴 · 화면. **대역**: TestServices 기본(FakeClock · InMemorySaveStorage — 쓰기 횟수를 센다 ·
##   MemoryLogSink) · 진행 기록은 시험이 SaveData를 직접 채운다(Rig.put_stage와 같은 방식 — 흐름 아님).

const W1: StringName = &"adventure_island"
const W2: StringName = &"robo_factory"
const GUIDE_ID: StringName = &"learning_guide"
const GUIDE_SCENE: String = "res://presentation/menus/learning_guide/learning_guide_screen.tscn"
const Screen = preload("res://presentation/menus/learning_guide/learning_guide_screen.gd")
const SEEN: Array[String] = ["move_forward", "turn_left", "repeat_times"]
const SAME_HELP_KEY: String = "test.guide.same_help"   # BUG-0068 시험이 만드는 "desc와 같은 문장" help 키(시험 번역만)


## 화면 표에 배움 노트 한 줄을 더한 UIManager(등록 전 시험용 — 나머지는 제품 그대로)
class GuideUi:
	extends UIManager

	func has_screen(screen_id: StringName) -> bool:
		return screen_id == &"learning_guide" or super.has_screen(screen_id)

	func _instance(screen_id: StringName, table: Dictionary, args: Dictionary) -> Control:
		if screen_id == &"learning_guide":
			return super._instance(screen_id, {&"learning_guide": "res://presentation/menus/learning_guide/learning_guide_screen.tscn"}, args)
		return super._instance(screen_id, table, args)


var _rig: Dictionary = {}


func after_test() -> void:
	if _rig.is_empty():
		return
	var s: AppServices = _rig["services"]
	s.settings.set_value(&"accessibility", &"reduce_motion", false)
	if s.stage_manager != null:
		s.stage_manager.close_stage()
	var errs: Array[Dictionary] = (_rig["log"] as MemoryLogSink).unconsumed_errors()
	var ui: UIManager = _rig["ui"]
	if is_instance_valid(ui):
		ui.clear()
	for n: Variant in _rig["nodes"]:
		if is_instance_valid(n):
			(n as Node).free()
	s.dispose()
	if s.translation is GodotTranslationAdapter:
		(s.translation as GodotTranslationAdapter).clear()
	TranslationServer.set_locale("ko")
	_rig = {}
	assert_array(errs).override_failure_message(str(errs)).is_empty()


## 실제 모듈 4개 + GuideUi(registered = false면 제품 UIManager 그대로)
func _open(registered: bool = true) -> Dictionary:
	var clock := FakeClock.new()
	var storage := InMemorySaveStorage.new(clock)
	var log_sink := MemoryLogSink.new()
	var s: AppServices = TestServices.build({"real_catalogs": true, "real_assets": true, "clock": clock, "save_storage": storage, "log": log_sink,
			"module_sources": TestModuleRoots.sources([TestModuleRoots.REAL_ROOT])})
	s.localization.load_core_catalogs()
	s.settings.load_or_default()
	s.settings.apply_all()
	s.modules.discover_all()
	s.save.load_or_create()
	var overlay := CanvasLayer.new()
	overlay.layer = 50
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(overlay)
	var ui: UIManager = GuideUi.new() if registered else UIManager.new()
	ui.layer = 10
	add_child(ui)
	ui.setup(s, null, overlay)
	_rig = {"services": s, "ui": ui, "storage": storage, "log": log_sink, "nodes": [ui, overlay]}
	return _rig


## 진행 기록(시험 준비 — 저장 SaveData를 직접 채운다): W1 첫 진입 · s01(도장 한 단계·힌트) · s02(고쳐서 성공) · s10(도장 없음) 완료 · 본 블록 3개
func _seed(s: AppServices, extra_tips: Array = []) -> void:
	var d: SaveData = s.save.get_data()
	d.worlds[String(W1)] = {"unlocked": true, "first_entered_at": 1795800000}
	d.stages["adventure_island.s01"] = {"completed": true, "best_stars": 3, "attempts": 2, "process_stamps": ["used_hint", "used_step"]}
	d.stages["adventure_island.s02"] = {"completed": true, "best_stars": 2, "attempts": 3, "process_stamps": ["fixed_after_failure"]}
	d.stages["adventure_island.s10"] = {"completed": true, "best_stars": 1, "attempts": 1}
	d.ui_state["seen_blocks"] = SEEN.duplicate()
	d.ui_state["seen_tips"] = ["step_mode"] + extra_tips


func _to_world_map(s: AppServices) -> void:
	s.game.start()
	_finish(s)
	s.game.open_world_map()
	_finish(s)


func _finish(s: AppServices) -> void:
	var r: Route = s.game.get_pending_route()
	if r != null:
		s.game.on_route_finished(r)


func _frames(n: int = 2) -> void:
	for i: int in range(n):
		await get_tree().process_frame


func _key(code: Key, shift: bool = false) -> void:
	for down: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.shift_pressed = shift
		ev.pressed = down
		get_viewport().push_input(ev)
		await get_tree().process_frame


func _focus_name() -> String:
	var f: Control = get_viewport().gui_get_focus_owner()
	return String(f.name) if f != null else "<none>"


func _snapshot(s: AppServices) -> String:
	return JSON.stringify(s.save.get_data().to_dict(), "", true)


func _push_guide(ui: UIManager, args: Dictionary = {}) -> Control:
	var node: Control = ui.push(GUIDE_ID, args)
	assert_object(node).override_failure_message("learning_guide did not open").is_not_null()
	await _frames(3)
	return node


func _find(root: Node, node_name: String) -> Node:
	return root.find_child(node_name, true, false)


# ================================================================================================ ① 모델
func test_model_reads_blocks_worlds_and_progress_from_data() -> void:
	var s: AppServices = _open()["services"]
	_seed(s)
	var before: String = _snapshot(s)
	# 블록: 본 것만 범주 차례(움직이기 → 반복) · 못 본 수 = 쓸 수 있는 블록 − 3
	var groups: Array[Dictionary] = LearningGuideModel.seen_block_groups(s)
	assert_array(groups.map(func(g: Dictionary) -> String: return String(g["category"]))).is_equal(["motion", "loop"])
	var motion: Array[BlockDefinition] = groups[0]["blocks"]
	assert_array(motion.map(func(d: BlockDefinition) -> String: return String(d.block_id))).is_equal(["move_forward", "turn_left"])
	var enabled: int = 0
	for d: BlockDefinition in s.blocks.get_all():
		if d.availability_enabled:
			enabled += 1
	assert_int(enabled).is_greater(SEEN.size())
	assert_int(LearningGuideModel.unseen_count(s)).is_equal(enabled - SEEN.size())
	# 예시: 반복 블록 = 본 명령(앞으로 가기) 하나를 몸통에 · 단순 명령 = 예시 없음 · 못 본 블록으로 만들지 않는다
	var ex: ProgramNode = LearningGuideModel.example_program(s, s.blocks.get_block(&"repeat_times"))
	assert_object(ex).is_not_null()
	assert_str(String(ex.block_id)).is_equal("repeat_times")
	assert_int(ex.body.size()).is_equal(1)
	assert_str(String(ex.body[0].block_id)).is_equal("move_forward")
	assert_object(LearningGuideModel.example_program(s, s.blocks.get_block(&"move_forward"))).is_null()
	var if_ex: ProgramNode = LearningGuideModel.example_program(s, s.blocks.get_block(&"if"))
	assert_object(if_ex).is_not_null()
	assert_object(if_ex.condition).override_failure_message("unseen sensor used in the example").is_null()
	assert_str(String(if_ex.then[0].block_id)).is_equal("move_forward")
	# 배운 것: 닿은 섬(W1)만 · s10만 가진 obj_wait = ✔ · 셋 중 하나만 끝낸 obj_move = ○
	var learned: Array[Dictionary] = LearningGuideModel.learned_worlds(s)
	assert_array(learned.map(func(w: Dictionary) -> String: return String(w["world_id"]))).is_equal([String(W1)])
	var done: Dictionary = {}
	for o: Dictionary in (learned[0]["objectives"] as Array[Dictionary]):
		done[String(o["objective_id"])] = bool(o["done"])
	assert_int(done.size()).is_equal(s.worlds.list_objectives(W1).size())
	assert_bool(done["adventure_island.obj_wait"]).is_true()
	assert_bool(done["adventure_island.obj_move"]).is_false()
	assert_bool(done["adventure_island.obj_challenge"]).is_false()
	assert_int(LearningGuideModel.unreached_world_count(s)).is_equal(s.worlds.list_worlds().size() - 1)
	# 분류 = Core 데이터 6개(파일 차례) · 만난 것 = 본 블록 개념(순서·반복) ∪ 끝낸 스테이지 목표(순서)
	assert_array(Array(LearningGuideModel.categories(s))).is_equal(["sequencing", "loops", "conditionals", "functions", "variables", "problem_solving"])
	assert_array(Array(LearningGuideModel.met_categories(s))).is_equal(["sequencing", "loops"])
	# 이야기: 들어가 본 W1의 첫 진입 이야기만(끝낸 섬 없음)
	var stories: Array[Dictionary] = LearningGuideModel.story_entries(s)
	assert_int(stories.size()).is_equal(1)
	assert_str(String(stories[0]["world_id"])).is_equal(String(W1))
	assert_str(String(stories[0]["kind"])).is_equal("intro")
	assert_str(String(stories[0]["method"])).is_equal("replay_world_intro")
	# 도장: STAMPS 차례(한 단계 → 고침 → 힌트) · 끝낸 스테이지만
	var journal: Array[Dictionary] = LearningGuideModel.journal_worlds(s)
	assert_int(journal.size()).is_equal(1)
	var stages: Array[Dictionary] = journal[0]["stages"]
	assert_array(stages.map(func(x: Dictionary) -> String: return String(x["stage_id"]))) \
			.is_equal(["adventure_island.s01", "adventure_island.s02", "adventure_island.s10"])
	assert_array(Array(stages[0]["stamps"] as PackedStringArray)).is_equal(["used_step", "used_hint"])
	assert_array(Array(stages[1]["stamps"] as PackedStringArray)).is_equal(["fixed_after_failure"])
	assert_array(Array(stages[2]["stamps"] as PackedStringArray)).is_empty()
	# 튜토리얼: 데이터에 튜토리얼이 있는 스테이지 전부 · 끝낸 W1 s01·s02 = 열림(단계 글) · W2 s01 = 잠김(글 없음)
	var tuts: Dictionary = {}
	for t: Dictionary in LearningGuideModel.tutorial_stages(s):
		tuts[String(t["stage_id"])] = t
	var want_tuts: Array[String] = []
	for w: RegisteredWorld in s.worlds.list_worlds():
		for st: StageDefinition in s.worlds.list_stages(w.module_id):
			if not st.tutorial_steps().is_empty():
				want_tuts.append(String(st.stage_id))
	assert_array(tuts.keys()).contains_exactly_in_any_order(want_tuts)
	assert_bool(bool(tuts["adventure_island.s01"]["open"])).is_true()
	assert_int((tuts["adventure_island.s01"]["steps"] as PackedStringArray).size()).is_equal(
			s.worlds.get_stage(&"adventure_island.s01").tutorial_steps().size())
	assert_bool(bool(tuts["robo_factory.s01"]["open"])).is_false()
	assert_int((tuts["robo_factory.s01"]["steps"] as PackedStringArray).size()).is_equal(0)
	# 본 튜토리얼 표시(seen_tips)만으로도 열린다
	s.save.get_data().ui_state["seen_tips"] = ["tutorial:robo_factory.s01"]
	for t2: Dictionary in LearningGuideModel.tutorial_stages(s):
		if String(t2["stage_id"]) == "robo_factory.s01":
			assert_bool(bool(t2["open"])).is_true()
	s.save.get_data().ui_state["seen_tips"] = ["step_mode"]
	# 탭 인수 정리 · 읽기만(저장 그대로)
	assert_str(String(LearningGuideModel.normalize_tab(&"journal"))).is_equal("journal")
	assert_str(String(LearningGuideModel.normalize_tab("nope"))).is_equal("blocks")
	assert_str(String(LearningGuideModel.normalize_tab(null))).is_equal("blocks")
	assert_str(_snapshot(s)).is_equal(before)


# ================================================================================================ ② 그린 값
func test_blocks_tab_draws_seen_blocks_count_and_detail() -> void:
	var rig: Dictionary = _open()
	var s: AppServices = rig["services"]
	_seed(s)
	var screen: Control = await _push_guide(rig["ui"], {})
	assert_str(String(screen.call(&"get_tab"))).is_equal("blocks")
	assert_bool((_find(screen, "Page_blocks") as Control).is_visible_in_tree()).is_true()
	assert_str(String((_find(screen, "Tab_blocks") as Button).theme_type_variation)).is_equal("SelectedButton")
	# 목록 = 본 블록 3개만(범주 머리 2개) — 못 본 블록 이름·카드는 없다
	var cards: Array[String] = []
	for c: Node in _find(screen, "BlockList").find_children("Block_*", "Button", true, false):
		cards.append(String(c.name))
	assert_array(cards).is_equal(["Block_move_forward", "Block_turn_left", "Block_repeat_times"])
	assert_str((_find(screen, "Block_repeat_times") as Button).text).is_equal("core.block.repeat_times.name")
	assert_object(_find(screen, "Cat_motion")).is_not_null()
	assert_object(_find(screen, "Cat_loop")).is_not_null()
	assert_object(_find(screen, "Cat_condition")).is_null()
	var unseen: LocText = _find(screen, "Unseen") as LocText
	assert_str(unseen.get_key()).is_equal("core.ui.status.guide_unseen")
	var n: int = LearningGuideModel.unseen_count(s)
	assert_str(unseen.text).is_equal(tr("core.ui.status.guide_unseen").format({"n": n}))
	assert_bool(unseen.text.contains(str(n))).is_true()
	# 상세 = 첫 본 블록 · 고르면 바뀐다(1.5배 실물 블록 · 이름 · desc · help · 예시 · 그림 · 개념)
	assert_str(String(screen.call(&"get_selected_block"))).is_equal("move_forward")
	assert_object(_find(screen, "Example")).is_null()                  # 단순 명령 = 예시 없음(N-LG-06)
	(_find(screen, "Block_repeat_times") as Button).pressed.emit()
	await _frames(2)
	assert_str(String(screen.call(&"get_selected_block"))).is_equal("repeat_times")
	assert_str(String((_find(screen, "Block_repeat_times") as Button).theme_type_variation)).is_equal("SelectedButton")
	assert_str(String((_find(screen, "Block_move_forward") as Button).theme_type_variation)).is_equal("SecondaryButton")
	var detail: Node = _find(screen, "Detail")
	var preview: Control = detail.find_child("Preview", false, false) as Control
	assert_object(preview).is_not_null()
	var view: BlockView = preview.get_child(0) as BlockView
	assert_str(String(view.block_id)).is_equal("repeat_times")
	assert_float(view.scale.x).is_equal(Screen.BLOCK_SCALE)
	assert_str((detail.find_child("BlockName", false, false) as Label).text).is_equal("core.block.repeat_times.name")
	assert_str((detail.find_child("BlockDesc", false, false) as Label).text).is_equal(s.blocks.get_block(&"repeat_times").description_key)
	var help_line: Label = detail.find_child("BlockHelp", false, false) as Label   # help = 「더 알아보기」 한 줄(desc와 다른 문장 — P6-I1 · Q-F2-2) → 보임
	assert_object(help_line).override_failure_message("repeat_times help line").is_not_null()
	assert_str(help_line.text).is_equal(s.blocks.get_block(&"repeat_times").help_key)
	var example: Control = detail.find_child("Example", false, false) as Control
	assert_object(example).is_not_null()
	assert_object(example.find_child("Block_move_forward", true, false)).override_failure_message("example body").is_not_null()
	assert_object(detail.find_child("Art", false, false)).is_instanceof(NewBlockArt)
	assert_object(detail.find_child("Concept_loops", true, false)).is_not_null()
	assert_object(detail.find_child("SpeakButton", false, false)).is_not_null()
	# 그림 조각은 누를 수 없다(초점·마우스 없음)
	for part: Node in preview.find_children("*", "Control", true, false):
		assert_int((part as Control).focus_mode).override_failure_message(String(part.name)).is_equal(Control.FOCUS_NONE)


## (P6-I0 대리 점검 CD-P6-03) 블록 help 문장이 desc와 같으면 「더 알아보기」 제목·글을 두지 않는다(같은 줄이 두 번 보이고 🔊가 두 번 읽던 것).
## 다르면 그대로 보인다. jump = 다름(카탈로그 값). 출시 카탈로그에는 이제 help = desc인 블록이 없다(P6-F2 · P6-I1 — 「더 알아보기」 한 줄) →
## "같은 문장" 꼴은 시험이 만든다: repeat_times의 help를 **다른 키 · desc와 같은 문장**(시험 번역 하나 — 어댑터 add_catalog, after_test의 clear가 지움)으로.
## @test-id BUG-0068
func test_block_detail_skips_more_when_help_repeats_desc() -> void:
	var rig: Dictionary = _open()
	var s: AppServices = rig["services"]
	_seed(s)
	(s.save.get_data().ui_state["seen_blocks"] as Array).append("jump")
	var jump: BlockDefinition = s.blocks.get_block(&"jump")
	var rep: BlockDefinition = s.blocks.get_block(&"repeat_times")
	assert_str(tr(jump.help_key)).is_not_equal(tr(jump.description_key))
	assert_object(s.translation).is_instanceof(GodotTranslationAdapter)
	(s.translation as GodotTranslationAdapter).add_catalog(&"test_same_help", TranslationServer.get_locale(), {SAME_HELP_KEY: tr(rep.description_key)})
	var real_help: String = rep.help_key
	rep.help_key = SAME_HELP_KEY
	assert_str(rep.help_key).is_not_equal(rep.description_key)
	assert_str(tr(rep.help_key)).is_equal(tr(rep.description_key))
	var screen: Control = await _push_guide(rig["ui"], {"tab": &"blocks"})
	(_find(screen, "Block_jump") as Button).pressed.emit()
	await _frames(2)
	var detail: Node = _find(screen, "Detail")
	assert_object(detail.find_child("MoreTitle", false, false)).is_not_null()
	assert_str((detail.find_child("BlockHelp", false, false) as Label).text).is_equal(jump.help_key)
	(_find(screen, "Block_repeat_times") as Button).pressed.emit()
	await _frames(2)
	assert_object(detail.find_child("MoreTitle", false, false)).override_failure_message("same sentence shown twice").is_null()
	assert_object(detail.find_child("BlockHelp", false, false)).is_null()
	assert_str((detail.find_child("BlockDesc", false, false) as Label).text).is_equal(rep.description_key)
	rep.help_key = real_help


func test_learned_journal_parents_and_tutorial_tabs_draw_progress() -> void:
	var rig: Dictionary = _open()
	var s: AppServices = rig["services"]
	_seed(s)
	var screen: Control = await _push_guide(rig["ui"], {"tab": &"learned"})
	assert_str(String(screen.call(&"get_tab"))).is_equal("learned")
	# 🎓 배운 것: W1 목표 줄 수 = 데이터 · ✔(아이콘 + 해냈어)/○(고리 + 아직) · 닿지 않은 섬은 이름 없이 한 줄
	var page: Control = _find(screen, "Page_learned") as Control
	assert_bool(page.is_visible_in_tree()).is_true()
	assert_object(_find(page, Screen.node_name_for("World_", String(W1)))).is_not_null()
	assert_object(_find(page, Screen.node_name_for("World_", String(W2)))).is_null()
	assert_int(page.find_children("Obj_*", "HBoxContainer", true, false).size()).is_equal(s.worlds.list_objectives(W1).size())
	var wait_row: Node = _find(page, Screen.node_name_for("Obj_", "adventure_island.obj_wait"))
	assert_object(wait_row.find_child("Mark", false, false)).is_instanceof(TextureRect)
	assert_str((wait_row.find_child("State", false, false) as Label).text).is_equal("core.ui.guide.done")
	assert_str((wait_row.find_child("ObjTitle", true, false) as Label).text).is_equal("adventure_island.obj.obj_wait.title")
	var move_row: Node = _find(page, Screen.node_name_for("Obj_", "adventure_island.obj_move"))
	assert_object(move_row.find_child("Mark", false, false)).is_instanceof(Screen.Ring)
	assert_str((move_row.find_child("State", false, false) as Label).text).is_equal("core.ui.guide.not_yet")
	assert_object(_find(page, "MoreIslands")).is_not_null()
	assert_object(_find(page, "Idea_sequencing")).is_not_null()
	assert_object(_find(page, "Idea_loops")).is_not_null()
	assert_object(_find(page, "Idea_functions")).is_null()
	_assert_no_scores(page)
	# 📒 탐험 일지: 이야기 1줄(W1 첫 이야기) · 도장 = 긍정만, 기록에 있는 것만 · 도장 없는 완료 = "끝까지 해냈어!"
	screen.call(&"select_tab", &"journal")
	await _frames(1)
	var journal: Control = _find(screen, "Page_journal") as Control
	assert_bool(journal.is_visible_in_tree()).is_true()
	assert_bool((_find(screen, "Page_learned") as Control).visible).is_false()
	var story: Node = _find(journal, Screen.node_name_for("Story_%s_" % String(W1), "intro"))
	assert_object(story).is_not_null()
	assert_str((story.find_child("Kind", false, false) as Label).text).is_equal("core.ui.map.story_intro")
	assert_int(journal.find_children("Story_*", "HBoxContainer", true, false).size()).is_equal(1)
	var s01: Node = _find(journal, Screen.node_name_for("Stage_", "adventure_island.s01"))
	assert_object(s01.find_child("Stamp_used_step", true, false)).is_not_null()
	assert_object(s01.find_child("Stamp_used_hint", true, false)).is_not_null()
	assert_object(s01.find_child("Stamp_fixed_after_failure", true, false)).is_null()
	var s02: Node = _find(journal, Screen.node_name_for("Stage_", "adventure_island.s02"))
	assert_object(s02.find_child("Stamp_fixed_after_failure", true, false)).is_not_null()
	var s10: Node = _find(journal, Screen.node_name_for("Stage_", "adventure_island.s10"))
	assert_str((s10.find_child("Done", true, false) as Label).text).is_equal("core.ui.status.guide_stage_done")
	assert_object(_find(journal, Screen.node_name_for("Stage_", "adventure_island.s03"))).is_null()   # 끝내지 않은 스테이지 = 없음
	_assert_no_scores(journal)
	# 👪 어른 설명: 분류 6개(데이터) · 만남 표시 · 질문 = 인수 키가 번역돼 들어감
	screen.call(&"select_tab", &"parents")
	await _frames(1)
	var parents: Control = _find(screen, "Page_parents") as Control
	assert_int(parents.find_children("Concept_*", "PanelContainer", true, false).size()).is_equal(6)
	assert_str((_find(parents, "Concept_loops").find_child("State", true, false) as Label).text).is_equal("core.parent.guide.met")
	assert_str((_find(parents, "Concept_functions").find_child("State", true, false) as Label).text).is_equal("core.parent.guide.not_met")
	assert_str((_find(parents, "Concept_functions").find_child("Parent", true, false) as Label).text).is_equal("core.learn.functions.parent")
	var q: LocText = _find(parents, "Concept_functions").find_child("Question", true, false) as LocText
	assert_str(q.get_key()).is_equal("core.parent.guide.ask")
	assert_str(q.text).is_equal(tr("core.parent.guide.ask").format({"question": tr("core.learn.functions.question")}))
	# 🔁 튜토리얼: 조작 안내 + 데이터의 튜토리얼 스테이지 · 끝낸 W1 = 열림 · W2 s01 = 잠김(🔒 · 비활성) + 안내 한 줄
	screen.call(&"select_tab", &"tutorial")
	await _frames(1)
	var tut: Control = _find(screen, "Page_tutorial") as Control
	assert_object(_find(tut, "Tut_controls")).is_not_null()
	assert_bool((_find(tut, Screen.node_name_for("Tut_", "adventure_island.s01")) as Button).disabled).is_false()
	assert_bool((_find(tut, Screen.node_name_for("Tut_", "adventure_island.s02")) as Button).disabled).is_false()
	var locked: Button = _find(tut, Screen.node_name_for("Tut_", "robo_factory.s01")) as Button
	assert_bool(locked.disabled).is_true()
	assert_str(locked.text).is_equal(s.worlds.get_stage(&"robo_factory.s01").title_key)
	assert_object(_find(tut, "TutorialLocked")).is_not_null()
	assert_str((_find(tut, "ReplayText") as Label).text).is_equal("core.ui.status.guide_pick_tutorial")


## 숫자 셈·퍼센트를 그리지 않는다(WF-13 "성적표처럼 보이지 않게" · F10 실패 횟수 없음)
func _assert_no_scores(page: Node) -> void:
	var rx := RegEx.create_from_string("\\d+\\s*/\\s*\\d+|%")
	for c: Node in page.find_children("*", "Label", true, false):
		var shown: String = (c as Label).text if (c is LocText) else tr((c as Label).text)
		assert_bool(rx.search(shown) == null).override_failure_message("score-like text: %s" % shown).is_true()


# ================================================================================================ ③ 목적지
func test_story_watch_requests_the_hub_replay_and_is_off_from_the_puzzle() -> void:
	var rig: Dictionary = _open()
	var s: AppServices = rig["services"]
	var ui: UIManager = rig["ui"]
	_seed(s)
	# 메인 메뉴에서 연 노트: 전이표가 막으므로 비활성 + 안내(지금 전이표 = 월드맵만 — N-LG-03)
	s.game.start()
	_finish(s)
	var screen: Control = await _push_guide(ui, {"tab": &"journal"})
	var watch: Button = _find(screen, "Watch") as Button
	assert_bool(watch.disabled).is_true()
	assert_str(watch.tooltip_text).is_equal(LearningGuideModel.story_hint_key("replay_world_intro"))
	assert_str((_find(screen, "StoryHint") as Label).text).is_equal(watch.tooltip_text)
	ui.clear()
	await _frames(1)
	# 월드맵에서 연 노트: 켜짐 → 누르면 GameManager T6 꼴(대기 Route = W1 허브 + 첫 이야기) · 진행은 그대로
	s.game.open_world_map()
	_finish(s)
	assert_int(s.game.get_state()).is_equal(GameState.Flow.WORLD_MAP)
	screen = await _push_guide(ui, {"tab": &"journal"})
	watch = _find(screen, "Watch") as Button
	assert_bool(watch.disabled).is_false()
	assert_object(_find(screen, "StoryHint")).is_null()
	var before: String = _snapshot(s)
	var writes: int = (rig["storage"] as InMemorySaveStorage).write_attempts
	watch.pressed.emit()
	var r: Route = s.game.get_pending_route()
	assert_object(r).is_not_null()
	assert_int(r.kind).is_equal(Route.Kind.HUB)
	assert_str(String(r.world_id)).is_equal(String(W1))
	assert_str(String(r.args.get("play_cutscene", ""))).is_equal(String(s.worlds.get_world(W1).world.hub_intro_cutscene))
	assert_str(String(r.reason)).is_equal("replay_world_intro")
	assert_str(_snapshot(s)).is_equal(before)
	assert_int((rig["storage"] as InMemorySaveStorage).write_attempts).is_equal(writes)
	_finish(s)
	ui.clear()
	# 퍼즐에서 연 노트(stage_id 있음): 늘 비활성(WF-13)
	s.game.open_world_map()
	_finish(s)
	screen = await _push_guide(ui, {"tab": &"journal", "stage_id": &"adventure_island.s01"})
	assert_str(String(screen.call(&"get_stage_id"))).is_equal("adventure_island.s01")
	watch = _find(screen, "Watch") as Button
	assert_bool(watch.disabled).is_true()
	assert_bool(LearningGuideModel.story_available(s, "replay_world_intro", true)).is_false()


func test_pause_guide_button_pushes_the_guide_over_pause_and_back_returns() -> void:
	# 등록 전(제품 UIManager — 화면 표에 없음): 단추 없음(누르면 아무 일 없는 버튼을 두지 않는다 — N-LG-02)
	var plain: Dictionary = _open(false)
	var ps: AppServices = plain["services"]
	_to_world_map(ps)
	assert_bool(ps.game.enter_world(W1).ok).is_true()
	_finish(ps)
	assert_bool(ps.game.set_overlay(GameState.Overlay.PAUSED, true).ok).is_true()
	await _frames(2)
	var plain_ui: UIManager = plain["ui"]
	assert_str(String(plain_ui.top_screen_id())).is_equal("pause")
	assert_bool(plain_ui.has_screen(GUIDE_ID)).is_equal(UIManager.SCREENS.has(GUIDE_ID))
	if not UIManager.SCREENS.has(GUIDE_ID):
		assert_object(_find(plain_ui.get_top_screen(), "Guide")).is_null()
	after_test()
	# 화면 표에 있으면: 섬으로/월드맵 뒤 · 설정 바로 앞 · 누르면 push(learning_guide, {tab: blocks, stage_id: ""}) — PAUSED 그대로
	var rig: Dictionary = _open()
	var s: AppServices = rig["services"]
	var ui: UIManager = rig["ui"]
	_seed(s)
	_to_world_map(s)
	assert_bool(s.game.enter_world(W1).ok).is_true()
	_finish(s)
	assert_int(s.game.get_state()).is_equal(GameState.Flow.HUB)
	assert_bool(s.game.set_overlay(GameState.Overlay.PAUSED, true).ok).is_true()
	await _frames(2)
	var menu: Control = ui.get_top_screen()
	assert_str(String(ui.top_screen_id())).is_equal("pause")
	var guide: Button = menu.call(&"get_guide_button") as Button
	assert_object(guide).is_not_null()
	assert_str(guide.text).is_equal("core.ui.guide")
	var settings: Button = _find(menu, "Settings") as Button
	assert_int(guide.get_index()).is_equal(settings.get_index() - 1)
	assert_object(guide.icon).is_not_null()
	guide.grab_focus()
	await _key(KEY_ENTER)
	await _frames(2)
	assert_str(String(ui.top_screen_id())).is_equal(String(GUIDE_ID))
	assert_array(Array(ui.get_stack_ids())).is_equal(["pause", String(GUIDE_ID)])
	assert_bool(s.game.has_overlay(GameState.Overlay.PAUSED)).is_true()
	assert_bool(menu.visible).is_false()
	var screen: Control = ui.get_top_screen()
	assert_str(String(screen.call(&"get_tab"))).is_equal("blocks")
	assert_str(String(screen.call(&"get_stage_id"))).is_equal("")
	assert_str(_focus_name()).is_equal("Tab_blocks")
	# Esc = UIManager 뒤로 규칙 → 이 화면은 처리하지 않음(false) → pop → 메뉴가 다시 보이고 📖 단추로 초점
	assert_bool(screen.call(&"handle_back")).is_false()
	assert_bool(ui.back()).is_true()
	await _frames(3)
	assert_str(String(ui.top_screen_id())).is_equal("pause")
	assert_bool(menu.visible).is_true()
	assert_bool(s.game.has_overlay(GameState.Overlay.PAUSED)).is_true()
	assert_str(_focus_name()).is_equal("Guide")
	# 퍼즐 일시정지: stage_id = 열린 세션의 스테이지
	assert_bool(s.game.set_overlay(GameState.Overlay.PAUSED, false).ok).is_true()
	assert_bool(s.game.enter_stage(&"adventure_island.s01").ok).is_true()
	_finish(s)
	assert_int(s.game.get_state()).is_equal(GameState.Flow.PUZZLE)
	var args: Dictionary = menu.get_script().call(&"guide_args", s)
	assert_str(String(args["tab"])).is_equal("blocks")
	assert_str(String(args["stage_id"])).is_equal("adventure_island.s01")


# ================================================================================================ ④ 키보드
func test_keyboard_tabs_lists_and_back() -> void:
	var rig: Dictionary = _open()
	var s: AppServices = rig["services"]
	var ui: UIManager = rig["ui"]
	_seed(s)
	s.game.start()
	_finish(s)
	var base: Control = ui.push(&"settings", {})       # 아래 화면(배움 노트가 닫히면 이것이 남는다)
	assert_object(base).is_not_null()
	var screen: Control = await _push_guide(ui, {})
	assert_str(_focus_name()).is_equal("Tab_blocks")    # 처음 초점 = 지금 탭
	# Tab: 탭 5개 차례 → 블록 쪽 목록 카드
	var path: Array[String] = [_focus_name()]
	for i: int in range(8):
		await _key(KEY_TAB)
		path.append(_focus_name())
		if path[-1].begins_with("Block_"):
			break
	assert_array(path.slice(0, 5)).is_equal(["Tab_blocks", "Tab_learned", "Tab_journal", "Tab_parents", "Tab_tutorial"])
	assert_str(path[-1]).is_equal("Block_move_forward")
	# 목록 카드에서 ↓ → 다음 카드 · Enter = 고르기
	await _key(KEY_DOWN)
	assert_str(_focus_name()).is_equal("Block_turn_left")
	await _key(KEY_ENTER)
	assert_str(String(screen.call(&"get_selected_block"))).is_equal("turn_left")
	# Shift+Tab으로 탭으로 돌아가 Enter = 그 탭(튜토리얼) → 그 쪽 카드로 Tab
	for i: int in range(8):
		if _focus_name().begins_with("Tab_"):
			break
		await _key(KEY_TAB, true)
	assert_str(_focus_name()).is_equal("Tab_tutorial")
	await _key(KEY_ENTER)
	assert_str(String(screen.call(&"get_tab"))).is_equal("tutorial")
	await _key(KEY_TAB)
	assert_str(_focus_name()).is_equal("Tut_controls")
	await _key(KEY_ENTER)
	assert_str(String((screen.call(&"get_replay") as Dictionary)["id"])).is_equal("controls")
	assert_str((_find(screen, "ReplayText") as Label).text).is_equal("core.ui.hub.controls")
	# 글만 있는 쪽(배운 것)은 넘기는 영역이 초점을 받는다
	screen.call(&"select_tab", &"learned")
	(_find(screen, "Tab_tutorial") as Button).grab_focus()             # 마지막 탭 다음 = 보이는 쪽
	await _key(KEY_TAB)
	assert_str(_focus_name()).is_equal("LearnedScroll")
	# 첫 탭에서 Shift+Tab = ← 뒤로 → Enter = 닫기(pop — 아래 화면이 남는다)
	(_find(screen, "Tab_blocks") as Button).grab_focus()
	await _key(KEY_TAB, true)
	assert_str(_focus_name()).is_equal("Back")
	await _key(KEY_ENTER)
	await _frames(2)
	assert_str(String(ui.top_screen_id())).is_equal("settings")
	assert_bool(is_instance_valid(screen) and screen.is_inside_tree()).is_false()


# ================================================================================================ ⑤ 다시 보기 · 저장
func test_tutorial_replay_pages_steps_and_never_writes_the_save() -> void:
	var rig: Dictionary = _open()
	var s: AppServices = rig["services"]
	var storage: InMemorySaveStorage = rig["storage"]
	_seed(s, ["tutorial:adventure_island.s01"])
	var tips_before: Array = (s.save.get_data().ui_state["seen_tips"] as Array).duplicate()
	var before: String = _snapshot(s)
	var writes: int = storage.write_attempts
	var screen: Control = await _push_guide(rig["ui"], {"tab": &"tutorial"})
	var steps: Array[Dictionary] = s.worlds.get_stage(&"adventure_island.s01").tutorial_steps()
	(_find(screen, Screen.node_name_for("Tut_", "adventure_island.s01")) as Button).pressed.emit()
	await _frames(1)
	var text: Label = _find(screen, "ReplayText") as Label
	var count: Label = _find(screen, "ReplayCount") as Label
	var prev: Button = _find(screen, "Prev") as Button
	var next: Button = _find(screen, "Next") as Button
	assert_str(text.text).is_equal(String(steps[0]["text_key"]))
	assert_str((_find(screen, "ReplayTitle") as Label).text).is_equal(s.worlds.get_stage(&"adventure_island.s01").title_key)
	assert_str(count.text).is_equal("1 / %d" % steps.size())
	assert_bool(prev.disabled).is_true()
	for i: int in range(1, steps.size()):
		next.pressed.emit()
		assert_str(text.text).is_equal(String(steps[i]["text_key"]))
	assert_bool(next.disabled).is_true()
	assert_str(count.text).is_equal("%d / %d" % [steps.size(), steps.size()])
	prev.pressed.emit()
	assert_str(text.text).is_equal(String(steps[steps.size() - 2]["text_key"]))
	# 잠긴 튜토리얼은 열리지 않는다
	screen.call(&"open_replay", &"robo_factory.s01")
	assert_str(String((screen.call(&"get_replay") as Dictionary)["id"])).is_equal("adventure_island.s01")
	# 다른 탭·블록 고르기까지 다 돌아도 저장은 그대로(seen_tips 지우지 않음 · 쓰기 0)
	for tab: StringName in LearningGuideModel.TABS:
		screen.call(&"select_tab", tab)
		await _frames(1)
	for id: String in SEEN:
		screen.call(&"select_block", StringName(id))
	await _frames(2)
	(rig["ui"] as UIManager).pop()
	await _frames(2)
	assert_array(s.save.get_data().ui_state["seen_tips"] as Array).is_equal(tips_before)
	assert_str(_snapshot(s)).is_equal(before)
	assert_int(storage.write_attempts).is_equal(writes)
	assert_int(s.save.flush()).is_equal(OK)                         # 더럽지 않으면 쓰지 않는다 → 쓰기 0이 그대로
	assert_int(storage.write_attempts).is_equal(writes)


# ================================================================================================ ⑥ 움직임 줄이기
func test_reduce_motion_stills_the_boko_picture_and_follows_the_setting() -> void:
	var rig: Dictionary = _open()
	var s: AppServices = rig["services"]
	_seed(s)
	s.settings.set_value(&"accessibility", &"reduce_motion", true)
	var screen: Control = await _push_guide(rig["ui"], {})
	var art: NewBlockArt = screen.call(&"get_art") as NewBlockArt
	assert_object(art).is_not_null()
	assert_bool(art.get_reduce_motion()).is_true()
	assert_bool(art.is_processing()).is_false()
	var phase: float = art.get_phase()
	await _frames(5)
	assert_float(art.get_phase()).is_equal(phase)
	s.settings.set_value(&"accessibility", &"reduce_motion", false)
	await _frames(1)
	assert_bool(art.get_reduce_motion()).is_false()
	assert_bool(art.is_processing()).is_true()
	# 새로 고른 블록의 그림도 설정을 따른다
	s.settings.set_value(&"accessibility", &"reduce_motion", true)
	screen.call(&"select_block", &"repeat_times")
	await _frames(1)
	assert_bool((screen.call(&"get_art") as NewBlockArt).get_reduce_motion()).is_true()
