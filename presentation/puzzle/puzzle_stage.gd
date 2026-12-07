class_name PuzzleStage
extends Node3D
## [P3 단계 0 스텁 — 구현 P3-C·P3-G] 퍼즐 3D 씬 루트(ARCHITECTURE §7.2 — CodingEditorScreen의 BoardViewport 안, PAUSABLE §7.1).
## 씬 루트 계약(§4.3·§7.4 S5·§5.14.3 PUZZLE 행): SceneManager가 add_child 전에 setup(services, {session})을 부른다.
## PHASE3_PLAN "단계 0 계약 목록" 2의 `setup(stage, snapshot, rig, args)`는 이 정본 계약과 다르다 →
## PHASE3_NOTES_S "계약 변경 요청" CR-7(Queen 결정 전에는 정본 시그니처).

var _services: AppServices = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services


## 이 보드의 CommandPresenterPort 실구현(StageSession.bind_presenter에 넘긴다 — ARCHITECTURE §5.3·§5.14.5)
func get_adapter() -> BoardPresenterAdapter:
	return null


## 보드 카메라(§7.2 트리의 CameraRig)
func get_camera_rig() -> CameraController:
	return null
