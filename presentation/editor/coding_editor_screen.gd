class_name CodingEditorScreen
extends Control
## [P3 단계 0 스텁 — 구현 P3-V(배치·제어 바)·P3-H(연결)] 퍼즐 화면 `coding_editor`(UI_UX_SPEC §2.1 #4·§4, ARCHITECTURE §7.2, D-037).
## 화면 계약(UIManager): setup(services, args) — args = {session}(ARCHITECTURE §5.14.3 PUZZLE 행). SceneManager는 퍼즐 3D(PuzzleStage)를
## get_3d_host()(= BoardFrame 안 BoardViewport, own_world_3d) 안에 인스턴스한다(§6.2).

var _services: AppServices = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services


## 퍼즐 3D를 품는 SubViewport(BoardFrame의 BoardViewport)
func get_3d_host() -> SubViewport:
	return null
