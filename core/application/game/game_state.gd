class_name GameState
extends RefCounted
## 값 공간(enum)만 담는다(ARCHITECTURE §5.14.2). 현재 값은 GameManager가 쥔다. 상태마다 보이는 화면은 UI_UX_SPEC §2.3.
enum Flow { BOOT, MAIN_MENU, WORLD_MAP, HUB, PUZZLE, RESULT, STUDIO }
## 겹침 상태 — Flow와 독립이고 동시에 여럿 켜질 수 있다(일시정지 위에 설정).
enum Overlay { PAUSED, SETTINGS }

const _FLOW_NAMES: Array[StringName] = [&"boot", &"main_menu", &"world_map", &"hub", &"puzzle", &"result", &"studio"]
const _OVERLAY_NAMES: Array[StringName] = [&"paused", &"settings"]


## 로그·테스트 표시용(&"hub" 등)
static func flow_name(flow: Flow) -> StringName:
	var i: int = flow
	return _FLOW_NAMES[i] if i >= 0 and i < _FLOW_NAMES.size() else &"unknown"


## (P1-D 보충) 로그용
static func overlay_name(overlay: Overlay) -> StringName:
	var i: int = overlay
	return _OVERLAY_NAMES[i] if i >= 0 and i < _OVERLAY_NAMES.size() else &"unknown"
