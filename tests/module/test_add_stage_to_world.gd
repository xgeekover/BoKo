extends GdUnitTestSuite
## **이미 있는 월드에 스테이지 하나 더하기 = Core 고침 0**(REQ-ARCH-010 Must "기존 월드에 스테이지 JSON을 추가하면 Core diff 0으로 스테이지가 나타난다(모듈
## 테스트)" — P8-K). 플러그 리허설(G-3)은 **새 월드**만 보아서 이 경우의 시험이 없었다.
## **하는 일**: 출시 모듈 넷(`res://modules`)을 실행 중에 임시 폴더(user://)로 베끼고, 모험섬 사본에 스테이지 13을 더한다. 저장소의 모듈은 건드리지 않고 사본도 커밋하지
##   않는다. 스테이지 13 = s12의 판 · 목표 · 기준 해답을 그대로 쓰고 ID · 글 키만 새것.
## **콘텐츠 작가가 고치는 파일 5개**(EDITS — 이 시험이 하나씩 빼 보고 정말 필요한지 확인한다): 새 `stages/s13.json` · `manifest.json` `stage_list` ·
##   `world.json` 그 미션의 `stage_ids` · `locales/ko.json` · `locales/en.json`(제목 · 한 줄 · 성공 말 · 힌트).
## 실물: 제품 조립(CompositionRoot) · ModuleService(부팅 검증 그대로) · ModuleValidator FULL(기준 해답 대조까지) · StageManager · 스테이지 고르기 화면 · HeadlessRunner ·
##   실제 Core 데이터 — **Core는 한 줄도 바꾸지 않는다**. 출처 = 제품 도구 RawDirModuleSource(가져오기 하지 않은 폴더). 대역: TestServices 기본(시계 · 저장소).

const Kit := preload("res://tests/module/module_test_kit.gd")
const ShellFixture := preload("res://tests/integration/app/shell_fixture.gd")
const P := preload("res://tests/support/program_builder.gd")
const Shipped = preload("res://tests/support/shipped_worlds.gd")
const REAL_ROOT: String = "res://modules"
const ROOT: String = "user://test/add_stage/modules"
const W1: String = "adventure_island"
const FROM: String = "adventure_island.s12"
const NEW: String = "adventure_island.s13"
const MISSION: String = "adventure_island.m05"
## 예전 저장(Core 0.3.0이 쓴 v1) — 모험섬 s01~s10 · 미션 넷을 끝낸 아이
const OLD_SAVE: String = "res://tests/fixtures/saves/v1/p6_w1_m01_m04_by_flow.json"
const TEXTS: Dictionary = {
	"ko": {"title": "보물섬 다시 한번", "briefing": "보석 3개를 한 번 더 모아 볼까?", "success": "또 해냈어! 이제 길을 다 외웠네.",
		"hint.1": "가장 먼 보석부터 주우면 어때?", "hint.2": "막다른 곳에서는 '뒤로 가기'가 짧아.", "hint.3": "처음 네 블록이야. 나머지 길은?"},
	"en": {"title": "Treasure Island Again", "briefing": "Can you collect the three gems once more?", "success": "You did it again! You know the way by heart.",
		"hint.1": "Try the farthest gem first.", "hint.2": "At a dead end, 'Move back' is shorter.", "hint.3": "Here are four blocks. What about the rest?"},
}
const EDITS: PackedStringArray = ["stages/s13.json", "manifest.json", "world.json", "locales/ko.json", "locales/en.json"]


func before_test() -> void:
	_wipe(ROOT)
	_copy(REAL_ROOT, ROOT)


func after_test() -> void:
	_wipe(ROOT)


# ------------------------------------------------------------------------------------------------ 작가가 하는 일

## 모험섬 사본에 스테이지 13을 더한다. skip = 빼먹은 파일(필요한지 보는 시험) · stage_id = s13.json 안에 적는 ID(잘못 적은 경우를 보는 시험)
func _add_stage(skip: String = "", stage_id: String = NEW) -> void:
	var dir: String = ROOT.path_join(W1)
	if skip != "stages/s13.json":
		var text: String = FileAccess.get_file_as_string(dir.path_join("stages/s12.json"))
		text = text.replace("\"stage_id\": \"%s\"" % FROM, "\"stage_id\": \"%s\"" % stage_id).replace("adventure_island.stage.s12.", "adventure_island.stage.s13.")
		_write(dir.path_join("stages/s13.json"), text)
	if skip != "manifest.json":
		_after(dir.path_join("manifest.json"), "\"%s\"" % FROM, ",\n    \"%s\"" % NEW)
	if skip != "world.json":
		_after(dir.path_join("world.json"), "\"%s\"" % FROM, ", \"%s\"" % NEW)
	for loc: String in TEXTS.keys():
		if skip == "locales/%s.json" % loc:
			continue
		var lines := PackedStringArray()
		for k: String in (TEXTS[loc] as Dictionary).keys():
			lines.append("    \"adventure_island.stage.s13.%s\": %s," % [k, JSON.stringify((TEXTS[loc] as Dictionary)[k])])
		_before(dir.path_join("locales/%s.json" % loc), "    \"adventure_island.stage.s12.title\"", "\n".join(lines) + "\n")


func _after(path: String, anchor: String, add: String) -> void:
	var t: String = FileAccess.get_file_as_string(path)
	assert_int(t.count(anchor)).override_failure_message("%s: %s is there %d times" % [path, anchor, t.count(anchor)]).is_equal(1)
	_write(path, t.replace(anchor, anchor + add))


func _before(path: String, anchor: String, add: String) -> void:
	var t: String = FileAccess.get_file_as_string(path)
	assert_int(t.count(anchor)).override_failure_message("%s: %s is there %d times" % [path, anchor, t.count(anchor)]).is_equal(1)
	_write(path, t.replace(anchor, add + anchor))


func _write(path: String, text: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _copy(from: String, to: String) -> void:
	DirAccess.make_dir_recursive_absolute(to)
	for f: String in DirAccess.get_files_at(from):
		DirAccess.copy_absolute(from.path_join(f), to.path_join(f))
	for d: String in DirAccess.get_directories_at(from):
		_copy(from.path_join(d), to.path_join(d))


func _wipe(dir: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for f: String in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		_wipe(dir.path_join(d))
	DirAccess.remove_absolute(dir)


# ------------------------------------------------------------------------------------------------ 제품으로 읽기

static func _source() -> RawDirModuleSource:
	return RawDirModuleSource.new(ROOT, &"builtin", &"builtin")


## CLI `--profile full`과 같은 검증(기준 해답 대조 포함). 씬 로드 검사(F1 · F2)만 생략 — 가져오기 하지 않은 폴더라 씬을 올릴 수 없고, 씬은 고치지 않았다
func _validate(module_id: String) -> ModuleRecord:
	return Kit.validator(null, true).validate_module(ROOT.path_join(module_id), _source(), Kit.opts(true))


## 제품 조립 → 모듈 등록 → 저장 읽기
func _boot(save_text: String) -> AppServices:
	var clock := FakeClock.new()
	var storage := InMemorySaveStorage.new(clock)
	storage.put_text(SaveManager.DOC, SaveStoragePort.Copy.PRIMARY, save_text)
	var s: AppServices = TestServices.build({"core_data": CoreDataLoader.new(), "clock": clock, "save_storage": storage, "module_sources": [_source()]})
	assert_array(s.boot_errors).override_failure_message(str(s.boot_errors)).is_empty()
	s.modules.discover_all()
	s.save.load_or_create()
	assert_bool(s.save.is_loaded()).is_true()
	return s


## 모험섬을 끝까지 한 아이의 저장(예전 저장 + s11 · s12 · 미션 다섯 · 월드 완료)
static func _finished_save() -> String:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OLD_SAVE))
	var progress: Dictionary = d["progress"]
	for sid: String in ["adventure_island.s11", FROM]:
		progress["stages"][sid] = (progress["stages"]["adventure_island.s10"] as Dictionary).duplicate(true)
	progress["missions"][MISSION] = (progress["missions"]["adventure_island.m04"] as Dictionary).duplicate(true)
	progress["worlds"][W1]["completed"] = true
	progress["worlds"][W1]["completed_at"] = progress["worlds"][W1]["first_entered_at"]
	return JSON.stringify(d)


## 월드 · 스테이지 정의와 기준 해답 실행 결과를 글로(다르면 어디가 다른지 보이게 스테이지마다 하나)
func _picture(s: AppServices) -> Dictionary:
	var out: Dictionary = {}
	var runner := HeadlessRunner.new(s.blocks, s.mechanics)
	for w: RegisteredWorld in s.worlds.list_worlds():
		for st: StageDefinition in s.worlds.list_stages(w.module_id):
			var runs := PackedStringArray([JSON.stringify(st.to_dict(), "", true)])
			for sol: Dictionary in st.reference_solutions():
				runs.append(JSON.stringify(runner.run(st, P.program(sol["program"]), ExecutionLimits.core_defaults()).to_dict(), "", true))
			out[String(st.stage_id)] = "\n".join(runs)
	return out


static func _cards(s: AppServices, world_id: String) -> Array:
	return s.stage_manager.list_stage_cards(StringName(world_id)).map(func(c: StageCard) -> String:
		return "%d %s open=%s done=%s stars=%d" % [c.number, c.stage_id, c.unlocked, c.completed, c.best_stars])


static func _errors(rec: ModuleRecord) -> PackedStringArray:
	return Kit.issue_lines(rec.issues.filter(func(i: ModuleIssue) -> bool: return i.is_error()))


# ------------------------------------------------------------------------------------------------ 시험

## 더하기만 하면 나타난다: 검증 오류 0(기준 해답까지 풀림) · 13개 차례대로 새것이 끝 · 앞 스테이지를 깨야 열림(모듈 자신의 규칙 unlock null = 앞 스테이지) ·
## 해답이 성공 · 나머지 12개와 다른 세 섬은 정의도 실행 결과도 그대로 · 예전 저장의 진행 그대로
func test_a_stage_added_to_an_existing_world_appears_without_core_changes() -> void:
	var old_save: String = FileAccess.get_file_as_string(OLD_SAVE)
	var before: AppServices = _boot(old_save)
	assert_int(before.worlds.list_stages(StringName(W1)).size()).is_equal(12)
	var before_picture: Dictionary = _picture(before)
	var before_cards: Array = _cards(before, W1)
	var before_save: String = JSON.stringify(before.save.get_data().to_dict(), "", true)
	var before_worlds: Array = before.worlds.list_worlds().map(func(w: RegisteredWorld) -> String: return String(w.module_id))
	before.dispose()

	_add_stage()
	var rec: ModuleRecord = _validate(W1)
	assert_array(Array(_errors(rec))).override_failure_message("\n".join(_errors(rec))).is_empty()
	assert_array(rec.solved_stages.map(func(x: StringName) -> String: return String(x))).contains([NEW])
	assert_int(rec.solved_stages.size()).is_equal(13)

	var s: AppServices = _boot(old_save)
	assert_array(s.worlds.list_worlds().map(func(w: RegisteredWorld) -> String: return String(w.module_id))).is_equal(before_worlds)
	assert_array(before_worlds).contains(Array(Shipped.IDS).map(func(x: StringName) -> String: return String(x)))
	var ids: Array = s.worlds.list_stages(StringName(W1)).map(func(st: StageDefinition) -> String: return String(st.stage_id))
	var want: Array = range(1, 14).map(func(n: int) -> String: return "adventure_island.s%02d" % n)
	assert_array(ids).is_equal(want)
	var cards: Array = _cards(s, W1)
	assert_array(cards.slice(0, 12)).is_equal(before_cards)
	assert_str(cards[12]).is_equal("13 %s open=false done=false stars=0" % NEW)      # s12를 아직 안 깬 아이 — 잠김
	var unmet: Array[UnlockCondition] = s.stage_manager.get_stage_card(StringName(NEW)).unlock.unmet
	assert_int(unmet.size()).is_equal(1)
	assert_str(String(unmet[0].params["stage_id"])).is_equal(FROM)
	assert_bool(s.stage_manager.check_open(StringName(NEW)).has_error_code(&"stage_locked")).is_true()

	var after_picture: Dictionary = _picture(s)
	assert_int(after_picture.size()).is_equal(before_picture.size() + 1)
	var changed := PackedStringArray()
	for k: String in before_picture.keys():
		if after_picture.get(k, "") != before_picture[k]:
			changed.append(k)
	assert_array(Array(changed)).override_failure_message("changed by the new stage: %s" % str(changed)).is_empty()
	assert_str(JSON.stringify(s.save.get_data().to_dict(), "", true)).is_equal(before_save)

	var stage: StageDefinition = s.worlds.get_stage(StringName(NEW))
	var solved: int = 0
	for sol: Dictionary in stage.reference_solutions():
		if bool((sol["expect"] as Dictionary)["success"]):
			var rep: RunReport = HeadlessRunner.new(s.blocks, s.mechanics).run(stage, P.program(sol["program"]), ExecutionLimits.core_defaults())
			assert_str(String(rep.ended_by)).override_failure_message("%s: %s" % [sol["solution_id"], str(rep.to_dict())]).is_equal("finished")
			assert_object(rep.failure).is_null()
			solved += 1
	assert_int(solved).is_greater(0)
	s.dispose()


## 섬을 이미 끝낸 아이: 새 스테이지가 바로 열리고(앞 스테이지를 깼으니) 열 수 있다 · 끝낸 기록 · 별 · 코인 · 다른 섬 열림은 그대로
func test_a_child_who_finished_the_world_can_open_the_new_stage() -> void:
	var before: AppServices = _boot(_finished_save())
	var kept: String = JSON.stringify(before.save.get_data().to_dict(), "", true)
	var states: Array = before.world_manager.list_world_cards().map(func(c: WorldCard) -> String: return "%s %s %d" % [c.world_id, c.state, c.stars_earned])
	before.dispose()
	_add_stage()
	var s: AppServices = _boot(_finished_save())
	assert_str(JSON.stringify(s.save.get_data().to_dict(), "", true)).is_equal(kept)
	assert_array(s.world_manager.list_world_cards().map(func(c: WorldCard) -> String: return "%s %s %d" % [c.world_id, c.state, c.stars_earned])).is_equal(states)
	assert_str(String(states[0])).starts_with("adventure_island completed")
	assert_int(s.world_manager.get_world_card(StringName(W1)).stars_total).is_equal(39)
	var card: StageCard = s.stage_manager.get_stage_card(StringName(NEW))
	assert_bool(card.unlocked).is_true()
	var opened: Result = s.stage_manager.open_stage(StringName(NEW))
	assert_bool(opened.ok).override_failure_message(str(opened.to_dict())).is_true()
	assert_str(String((opened.value as StageSession).stage.title_key)).is_equal("adventure_island.stage.s13.title")
	s.stage_manager.close_stage()
	s.dispose()


## 아이가 보는 화면: 실제 셸의 스테이지 고르기에 타일 13개가 차례대로 있고, 새 타일의 글이 두 언어로 나온다
func test_the_stage_select_screen_lists_the_new_stage() -> void:
	_add_stage()
	var sh := ShellFixture.new()
	await sh.open(self, {"module_sources": [_source()]})
	var screen := sh.ui().push(&"stage_select", {"world_id": StringName(W1)}) as StageSelectScreen
	await sh.frames(3)
	assert_array(screen.get_tile_ids().map(func(x: StringName) -> String: return String(x))).is_equal(
			range(1, 14).map(func(n: int) -> String: return "adventure_island.s%02d" % n))
	assert_bool(screen.is_enterable(StringName(NEW))).is_false()                       # 새 저장 — 첫 스테이지만 열림
	for loc: String in TEXTS.keys():
		assert_bool(sh.services.settings.set_locale(loc).ok).is_true()
		await sh.frames(2)
		var title: String = String((TEXTS[loc] as Dictionary)["title"])
		var shown: Array = screen.get_tile(StringName(NEW)).find_children("*", "Label", true, false).map(func(l: Node) -> String: return l.tr((l as Label).text))
		assert_array(shown).override_failure_message("%s tile shows %s" % [loc, str(shown)]).contains([title])
	sh.services.settings.set_locale("ko")
	var errs: Array[Dictionary] = sh.mem_log.unconsumed_errors()
	await sh.close()
	assert_array(errs).override_failure_message(str(errs)).is_empty()


## 다섯 파일이 모두 필요하고(하나를 빼먹으면 검증이 알려 준다) 그 밖은 필요 없다(다섯만으로 위 시험이 통과한다)
func test_the_validator_names_a_forgotten_file() -> void:
	for forgotten: String in EDITS:
		_wipe(ROOT)
		_copy(REAL_ROOT, ROOT)
		_add_stage(forgotten)
		var rec: ModuleRecord = _validate(W1)
		var lines: PackedStringArray = _errors(rec)
		print("ADD_STAGE without %s -> %s" % [forgotten, str(lines).left(300)])
		assert_array(Array(lines)).override_failure_message("nothing was reported when %s was forgotten: %s" % [forgotten, str(Kit.issue_lines(rec.issues))]).is_not_empty()


## 잘못 적은 ID: 검증기가 그 파일을 가리키고, 모험섬만 쉬고(진행 기록은 남음) 다른 세 섬은 오류 없이 그대로 열린다
func test_a_broken_id_is_reported_and_the_other_worlds_stay() -> void:
	var healthy: AppServices = _boot(FileAccess.get_file_as_string(OLD_SAVE))
	var others: Array = healthy.worlds.list_worlds().map(func(w: RegisteredWorld) -> String: return String(w.module_id))
	healthy.dispose()
	others.erase(W1)
	assert_array(others).contains(["robo_factory", "mystery_forest", "space_adventure"])
	for broken: String in ["adventure_island.S 13", "robo_factory.s13", FROM]:       # 꼴이 틀림 · 남의 이름 · 있는 스테이지와 같음
		_wipe(ROOT)
		_copy(REAL_ROOT, ROOT)
		_add_stage("", broken)
		var rec: ModuleRecord = _validate(W1)
		var lines := PackedStringArray()
		var pointed: bool = false
		for i: ModuleIssue in rec.issues:
			if i.is_error():
				lines.append("%s %s %s %s" % [i.code, i.file, i.json_path, i.message])
				pointed = pointed or i.file.ends_with("s13.json")
		print("ADD_STAGE id '%s' -> %s" % [broken, str(lines).left(300)])
		assert_bool(pointed).override_failure_message("'%s': no error points at stages/s13.json: %s" % [broken, str(lines)]).is_true()
		var s: AppServices = _boot(FileAccess.get_file_as_string(OLD_SAVE))
		assert_array(s.worlds.list_worlds().map(func(w: RegisteredWorld) -> String: return String(w.module_id))) \
				.override_failure_message("'%s'" % broken).is_equal(others)
		assert_str(String(s.modules.get_record(StringName(W1)).report_status())).is_equal("quarantined")
		for other: String in others:
			assert_bool(s.modules.get_record(StringName(other)).has_errors()).override_failure_message("'%s' broke %s" % [broken, other]).is_false()
			assert_int(s.stage_manager.list_stage_cards(StringName(other)).size()).is_greater(9 if Shipped.has(StringName(other)) else 0)
		assert_bool(s.save.get_progress_view().is_stage_completed(&"adventure_island.s10")).is_true()
		assert_str(String(s.world_manager.get_world_card(StringName(W1)).state)).is_equal("resting")
		s.dispose()
