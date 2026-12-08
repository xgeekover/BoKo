class_name HookHost
extends Node
## [P4 단계 0 스텁 — 구현 P4-H] 허브·컷신·대화 화면이 모듈 훅을 부를 때 거치는 유일한 길(ARCHITECTURE §5.12.4 — 시그니처 그대로).
## 오류 수 비교(S-9)·호출 시간(H-6 50/500 ms)·파사드 사용량 상한(H-5)·컷신 60 s·무효화를 맡는다. 퍼즐 모드에서는 아무것도 부르지 않는다(S-8).
## 컷신 훅이 없거나 실패하면 Core 기본 그림 카드 + 자막 키 차례(<module_id>.cutscene.<script_id>.1 …) — 실패 경로 전용(Queen D-074 Q-P4-9).
## 스텁: 아무것도 부르지 않는다(cutscene_finished도 내지 않음 — 호출자가 아직 없다. 허브 연결은 단계 3 P4-H).

signal cutscene_finished(script_id: StringName, skipped: bool)

var _services: AppServices = null
var _loader: ModuleScriptLoader = null


func setup(services: AppServices, loader: ModuleScriptLoader) -> void:
	_services = services
	_loader = loader


## 허브 씬이 트리에 붙고 마커 배치가 끝난 직후 1회(world.json hub.presentation_hook)
func run_hub_entered(_world: WorldDefinition, _hub_root: Node3D) -> void:
	pass


## 끝나면 cutscene_finished(script_id, skipped)
func run_cutscene(_world: WorldDefinition, _script_id: StringName, _context: CutsceneContext) -> void:
	pass


## 대사 한 줄을 보여 주기 직전(world.json npcs[].dialogue_hook)
func run_dialogue_line(_world: WorldDefinition, _npc: NpcDefinition, _line_index: int, _line_key: String) -> void:
	pass


## 씬을 떠날 때: 훅 정리·파사드 무효화·예약 취소
func release_all() -> void:
	pass
