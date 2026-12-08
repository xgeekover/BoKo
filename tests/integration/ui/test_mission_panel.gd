extends GdUnitTestSuite
## (P4-R — 화면 기능 시험, 계획 ID 없음 — PHASE4_PLAN 부록 C E-8) 미션 패널 `mission_panel`(WF-07 · UI_UX_SPEC §5.8 U-UX-13) **상태**:
## offer(열림 — 시작 가능 · 처음 시작이면 MissionService.accept로 수락) · offer(잠김 — 시작 비활성 + 안내) · review(퍼즐 📜 — 계속하기 하나) ·
## 내용(NPC·미션 제목·"스테이지 n / 전체"·목표 칩·첫 성공 보상 미리보기(Core 표 / 스테이지 덮어쓰기)·최고 기록 별·"도전" 한 줄·배우는 것)이
## 실제 W1 데이터·진행에서 온다. 진행은 MissionService.accept·GameManager.enter_stage로만 바뀐다(R-19).
## **실물**: 셸(App.boot·UIManager·테마·Core 카탈로그·rewards.json)·실제 W1 모듈(ResModuleSource res://modules)·WorldRegistry·MissionService·
##   ProgressionService·SaveManager(InMemory 저장 — TestServices 대역)·MissionPanel.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const SCENE: String = "res://presentation/hud/mission_panel.tscn"
const LUMI: StringName = &"adventure_island.npc_lumi"
const BAU: StringName = &"adventure_island.npc_bau"
const M01: StringName = &"adventure_island.m01"
const S01: StringName = &"adventure_island.s01"
const S03: StringName = &"adventure_island.s03"
const S12: StringName = &"adventure_island.s12"

var _sh: ShellFixture = null
var _host: CanvasLayer = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	_host = CanvasLayer.new()
	_host.layer = 60
	add_child(_host)


func after_test() -> void:
	if is_instance_valid(_host):
		_host.queue_free()
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


func _open(args: Dictionary) -> MissionPanel:
	var node: MissionPanel = (load(SCENE) as PackedScene).instantiate() as MissionPanel
	node.setup(_sh.services, args)
	_host.add_child(node)
	await _sh.frames(2)
	return node


## 열린 미션(루미 m01 — 수락 전): 시작 가능 · 나중에 · 스테이지 1/2 · 목표 = 깃발 · 첫 성공 보상 = Core rewards.json first_clear(10·20) ·
## 도전 = par 블록 수 · 배우는 것 · 시작! = 수락(MissionService) → enter_stage(메인 메뉴에서는 GameManager가 거부 — 패널은 열린 채)
func test_offer_available_shows_mission_and_accepts_on_start() -> void:
	var offer: MissionOffer = _sh.services.missions.get_offer(LUMI)
	assert_str(String(offer.state)).is_equal("available")
	var panel: MissionPanel = await _open({"offer": offer, "mode": &"offer", "stage_id": &""})
	var shown: Dictionary = panel.get_shown()
	assert_str(String(shown["mode"])).is_equal("offer")
	assert_str(String(shown["state"])).is_equal("available")
	assert_str(String(shown["mission_id"])).is_equal(String(M01))
	assert_str(String(shown["stage_id"])).is_equal(String(S01))
	assert_array(shown["progress"] as Array).is_equal([1, 2])
	assert_array(shown["goals"] as Array).is_equal(["reach"])
	assert_dict(shown["preview"] as Dictionary).is_equal({"coins": 10, "xp": 20})
	assert_int(int(shown["best_stars"])).is_equal(0)
	assert_int(int(shown["challenge"])).is_equal(_sh.services.worlds.get_stage(S01).par_blocks())
	assert_array(shown["actions"] as Array).is_equal(["later", "start"])
	assert_bool(bool(shown["start_enabled"])).is_true()
	assert_int((shown["objectives"] as Array).size()).is_greater(0)
	assert_str((panel.find_child("MissionTitle", true, false) as Label).text).is_equal(String(offer.mission.title_key))
	assert_object(panel.find_child("Challenge", true, false)).is_not_null()
	# 시작! → 수락(처음) → enter_stage(메인 메뉴 = T7 거부 → 패널 그대로)
	(panel.find_child("Start", true, false) as Button).pressed.emit()
	await _sh.frames(1)
	assert_str(String(_sh.services.missions.mission_state(M01))).is_equal("accepted")
	assert_bool(is_instance_valid(panel) and panel.is_inside_tree()).is_true()


## 잠긴 미션: 시작 비활성 + "아직 열리지 않았어." / 열린 미션이면 그 반대(상태가 단추에 그대로)
func test_locked_offer_disables_start() -> void:
	var offer := MissionOffer.new()
	offer.npc_id = BAU
	offer.mission = _sh.services.worlds.get_mission(&"adventure_island.m03")
	offer.state = &"locked"
	offer.next_stage_id = &""
	var panel: MissionPanel = await _open({"offer": offer, "mode": &"offer", "stage_id": &"adventure_island.s06"})
	var shown: Dictionary = panel.get_shown()
	assert_str(String(shown["state"])).is_equal("locked")
	assert_bool(bool(shown["start_enabled"])).is_false()
	assert_bool((panel.find_child("Start", true, false) as Button).disabled).is_true()
	assert_object(panel.find_child("Locked", true, false)).is_not_null()
	assert_array(shown["progress"] as Array).is_equal([1, 3])
	# 실제 MissionService의 바우 오퍼 상태가 무엇이든 단추가 그 상태를 따른다
	var real: MissionOffer = _sh.services.missions.get_offer(BAU)
	var p2: MissionPanel = await _open({"offer": real, "mode": &"offer", "stage_id": &""})
	assert_bool(bool(p2.get_shown()["start_enabled"])).is_equal(real.state != &"locked" and real.next_stage_id != &"")


## 다시 보기(퍼즐 📜): offer 없이 스테이지로 미션을 찾고 단추는 계속하기 하나(주 행동) · 닫기
func test_review_mode_has_one_continue_action() -> void:
	var panel: MissionPanel = await _open({"offer": null, "mode": &"review", "stage_id": S03})
	var shown: Dictionary = panel.get_shown()
	assert_str(String(shown["mode"])).is_equal("review")
	assert_str(String(shown["mission_id"])).is_equal("adventure_island.m02")
	assert_array(shown["progress"] as Array).is_equal([1, 3])
	assert_array(shown["actions"] as Array).is_equal(["continue"])
	assert_str(String(shown["primary"])).is_equal("Continue")
	assert_object(panel.find_child("Start", true, false)).is_null()
	assert_object(panel.find_child("Later", true, false)).is_null()


## 보상 미리보기: 도전 스테이지(s12 — 스테이지 rewards.first_clear 30·50) · 이미 깬 스테이지 = 미리보기 없음 + 최고 기록 별
func test_preview_follows_stage_rewards_and_progress() -> void:
	var p12: MissionPanel = await _open({"offer": null, "mode": &"review", "stage_id": S12})
	assert_dict(p12.get_shown()["preview"] as Dictionary).is_equal({"coins": 30, "xp": 50})
	var data: SaveData = _sh.services.save.get_data()
	data.stages[String(S01)] = {"completed": true, "best_stars": 2, "attempts": 1}
	var p1: MissionPanel = await _open({"offer": null, "mode": &"review", "stage_id": S01})
	assert_dict(p1.get_shown()["preview"] as Dictionary).is_empty()
	assert_int(int(p1.get_shown()["best_stars"])).is_equal(2)
	assert_object(p1.find_child("Coins", true, false)).is_null()
