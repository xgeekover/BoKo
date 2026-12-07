class_name PuzzleStage
extends Node3D
## [P3 단계 0 스텁 — 구현 P3-C·P3-G] 퍼즐 3D 씬 루트(ARCHITECTURE §7.2 — CodingEditorScreen의 BoardViewport 안, PAUSABLE §7.1).
## 씬 루트 계약(§4.3·§7.4 S5·§5.14.3 PUZZLE 행): SceneManager가 add_child 전에 setup(services, args)를 부른다.
## args = {session} + 선택 rig(CharacterRig — 시험이 RecordingRig를 넣는다). 4인수 꼴은 없다(Queen D-057 CR-7).

var _services: AppServices = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services


## 이 보드의 CommandPresenterPort 실구현(StageSession.bind_presenter에 넘긴다 — ARCHITECTURE §5.3·§5.14.5)
func get_adapter() -> BoardPresenterAdapter:
	return null


## 보드 카메라(§7.2 트리의 CameraRig)
func get_camera_rig() -> CameraController:
	return null
