extends GdUnitTestSuite
## (P5-I0 — Queen D-095 Q-P5-9 · D-098 CR-C2-2·C3-1·C4-1) 목표 칩 `label_key`(DATA_MODEL §7.5 공통 선택 필드 — 기본 요약 core.goal.<type>.summary 대신)가
## 실제 화면에 그려진다: 퍼즐 상단 목표 칩(툴팁 — UX-R12 문장 대신 아이콘 칩) · 📜 미션 패널 목표 칩(글). 키 꼴 = <module>.stage.<local>.goal.<name>
## (글자 수 범주 goal_label 30/64 — text_limits.json · UI_UX_SPEC §1.3 목표 요약 행). label_key 없는 목표는 예전 그대로(판별 대조).
## 입력: 실제 W1을 InMemoryModuleSource로 옮기고 s01 목표 하나에 label_key + ko·en 문장만 더한 사본(ModuleFixturePatcher — 파일 복사 없음).
## 실물: 셸(App.boot·UIManager·SceneManager·LocalizationManager) · ModuleService(부팅 검증 G9 — 문장 키·글자 수) · CodingEditorScreen · TopBar · MissionPanel.

const P4Shell = preload("res://tests/support/p4_shell.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const W1_DIR: String = "res://modules/adventure_island"
const S01: StringName = &"adventure_island.s01"
const LABEL: String = "adventure_island.stage.s01.goal.flag"
const KO: String = "깃발에 닿기"
const EN: String = "Touch the flag"

var _p: P4Shell = null


func after_test() -> void:
	if _p == null:
		return
	var errs: Array[Dictionary] = _p.sh.mem_log.unconsumed_errors()
	await _p.close()
	_p = null
	assert_array(errs).override_failure_message(str(errs)).is_empty()


static func _source(with_label: bool) -> InMemoryModuleSource:
	var patches: Array = []
	if with_label:
		patches.append({"op": "add", "file": "stages/s01.json", "path": "/goals/list/0/label_key", "value": LABEL})
		patches.append({"op": "add", "file": "locales/ko.json", "path": "/messages/" + LABEL, "value": KO})
		patches.append({"op": "add", "file": "locales/en.json", "path": "/messages/" + LABEL, "value": EN})
	return ModuleFixturePatcher.patched(W1_DIR, patches)


func _enter(with_label: bool) -> void:
	_p = P4Shell.new()
	await _p.open(self, {"module_sources": [_source(with_label)]})
	assert_bool(_p.services().worlds.has_world(&"adventure_island")).override_failure_message("patched W1 not registered").is_true()
	_p.services().progression.mark_world_entered(&"adventure_island")
	_p.mark_stage_guides_seen(S01)
	assert_bool(_p.game().open_test_scene(ShellFixture.TEST_SCENE).ok).is_true()
	await _p.idle()
	assert_bool(await _p.enter_stage(S01, {})).is_true()


func _mission_goal_label() -> Label:
	_p.screen.top_bar.mission_pressed.emit()
	await _p.idle(3)
	var panel: MissionPanel = _find_panel(get_tree().root)
	assert_object(panel).override_failure_message("mission panel did not open").is_not_null()
	var chip: Node = panel.find_child("Goal0", true, false)
	assert_object(chip).override_failure_message("mission panel goal chip missing").is_not_null()
	var labels: Array[Node] = chip.find_children("*", "Label", true, false)
	assert_int(labels.size()).is_greater(0)
	return labels[0] as Label


static func _find_panel(n: Node) -> MissionPanel:
	if n is MissionPanel and n.is_inside_tree():
		return n as MissionPanel
	for c: Node in n.get_children():
		var found: MissionPanel = _find_panel(c)
		if found != null:
			return found
	return null


## label_key 있음: 상단 칩 툴팁 = 그 키(그려질 문장 = 모듈 문장 — 카탈로그 번역) · 미션 패널 칩 글 = 그 키
func test_goal_label_key_is_drawn_on_goal_chips() -> void:
	await _enter(true)
	var chips: Array[Button] = _p.screen.top_bar.get_goal_chips()
	assert_int(chips.size()).is_equal(1)
	assert_str(chips[0].tooltip_text).is_equal(LABEL)
	assert_array([KO, EN]).override_failure_message("label sentence not in the catalog: %s" % TranslationServer.translate(LABEL)) \
			.contains([String(TranslationServer.translate(LABEL))])
	var l: Label = await _mission_goal_label()
	assert_str(l.text).is_equal(LABEL)
	assert_array([KO, EN]).override_failure_message("drawn goal text = %s" % l.atr(l.text)).contains([l.atr(l.text)])


## label_key 없음(실제 W1 그대로) = Core 기본 요약 키(예전 그대로)
func test_goal_without_label_key_keeps_the_core_summary() -> void:
	await _enter(false)
	var chips: Array[Button] = _p.screen.top_bar.get_goal_chips()
	assert_str(chips[0].tooltip_text).is_equal("core.goal.reach.summary")
	var l: Label = await _mission_goal_label()
	assert_str(l.text).is_equal("core.goal.reach.summary")
