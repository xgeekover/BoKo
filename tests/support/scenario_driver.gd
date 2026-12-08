class_name ScenarioDriver
extends RefCounted
## [테스트 조립 도우미 — tests/support 전용, TEST_PLAN §1.4 (나)·§3.14 · **시그니처만 — 구현 P4-I**(단계 4)] E2E 시나리오 대본:
## SCN-04(W1 처음부터 끝까지)·SCN-05(학습 목표)·창 짝 시험(AUTO-P4-01 겸 — E-4). 입력은 **공개 신호·공개 흐름 요청만**(GameManager 흐름 ·
## MissionService · 화면 의도 신호 — E-11: headless SCN-04도 SceneManager 실제 화면 전이를 지나간다). 서비스 내부·저장 파일을 직접 꾸미지 않는다(VR-2).
## 프레임을 넘기는 메서드는 구현에서 코루틴(await)이 된다 — 호출은 `await driver.x(…)`. 아래 시그니처는 P4 단계 1 제안이며 P4-I가 쓰면서
## 고칠 수 있다(대역 API — 정본 계약 아님, PHASE4_NOTES_S 단계 1 기록). 스텁 = 실패 값(false·null·&"").

var main: Node = null              # 셸 루트(main.tscn — App.boot 뒤)
var services: AppServices = null


func _init(p_main: Node, p_services: AppServices) -> void:
	main = p_main
	services = p_services


## 셸 흐름이 그 Route 종류에 도착(SceneManager 전환 끝 + 화면 setup)할 때까지 프레임을 넘긴다. 시간 초과 = false
func wait_route(_kind: Route.Kind, _max_frames: int = 600) -> bool:
	return false


## UIManager 맨 위 화면 ID(없으면 &"")
func top_screen() -> StringName:
	return &""


## 월드맵 → 그 섬(GameManager.enter_world — T6) → 허브 도착까지
func enter_world(_world_id: StringName, _anchor: StringName = &"") -> bool:
	return false


## 허브에서 NPC와 대화(상호작용 신호) → 미션 패널에 뜬 제안
func talk_to(_npc_id: StringName) -> MissionOffer:
	return null


## 미션 수락 → 스테이지 진입(퍼즐 화면 도착까지)
func start_mission_stage(_mission_id: StringName, _stage_id: StringName) -> bool:
	return false


## 열린 스테이지에서 기준 해답(solution_id — 비면 expect.stars = 3인 첫 해답)을 편집기에 넣고 실행 → 평가 결과(stage_evaluated)
func solve_current_stage(_solution_id: StringName = &"") -> StageResult:
	return null


## 보상 화면에서 「다음」(next = true) 또는 「섬으로」 → 다음 화면 도착까지
func finish_reward(_next: bool = true) -> bool:
	return false


## 시나리오 동안 BokoLog ERROR 줄 수(SCN-04 "BokoLog ERROR 0")
func errors_logged() -> int:
	return 0
