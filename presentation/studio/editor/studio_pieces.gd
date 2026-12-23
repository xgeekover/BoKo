class_name StudioPieces
extends RefCounted
## 고치기 화면의 도구 표(STUDIO.md 2.2절 · ST-2 · ST-3): 탭 → 조각 차례 · 이름 키 · 대신 보일 그림. 무엇을 놓을 수 있는지(규칙)는 StudioBoard가 안다.
## 도구 이름 = 땅 5 · 물건 6 · 기계 6(StudioBoard의 이름 그대로) + 출발 · 높이기 · 낮추기 · 지우개 · 고르기(&"" — 아무 조각도 고르지 않음: 누르면 놓인 것을 본다).

const LOOK: StringName = &""
const START: StringName = &"start"
const RAISE: StringName = &"raise"
const LOWER: StringName = &"lower"
const ERASER: StringName = &"eraser"

const TABS: Array[StringName] = [&"land", &"items", &"machines"]
const TAB_ICONS: Dictionary = {&"land": "studio_land", &"items": "studio_items", &"machines": "studio_machines"}
## 게임 속 이름과 다르게 부르는 것(깃발 = 메커닉 「목표」 · 구멍 = 메커닉 「빈 곳」 — 아이는 빈 풀밭으로 읽고, 퍼즐도 구멍이라고 한다 · 구름 = 영어가 길다)
const OWN_NAMES: Dictionary = {&"goal": "core.studio.piece.goal", &"void": "core.studio.piece.void", &"start": "core.studio.piece.start", &"raise": "core.studio.piece.raise",
		&"lower": "core.studio.piece.lower", &"timed_platform": "core.studio.piece.cloud", &"eraser": "core.studio.btn.eraser"}
## 3D 그림(StudioPieceSheet)을 아직 그리지 않은 첫 순간과 그림을 그리지 못하는 실행(headless)에 보일 그림
const STAND_INS: Dictionary = {&"goal": "flag", &"start": "face", &"raise": "editor/up", &"lower": "editor/down", &"gem": "gem", &"coin": "coin",
		&"key": "key", &"package": "package", &"npc": "guide_face", &"device": "power", &"timed_platform": "cloud", &"conveyor": "marker_conveyor"}


static func in_tab(tab: StringName) -> Array[StringName]:
	match tab:
		&"items":
			return StudioBoard.ITEMS
		&"machines":
			return StudioBoard.MACHINES
	var out: Array[StringName] = StudioBoard.TILES.duplicate()
	out.append_array([START, RAISE, LOWER] as Array[StringName])
	return out


static func tab_of(piece: StringName) -> StringName:
	for tab: StringName in TABS:
		if in_tab(tab).has(piece):
			return tab
	return &""


static func name_key(piece: StringName) -> String:
	return String(OWN_NAMES.get(piece, "core.mechanic.%s.name" % piece))


static func stand_in(piece: StringName) -> String:
	return String(STAND_INS.get(piece, "studio_land" if StudioBoard.TILES.has(piece) else "studio_machines"))


## 3D 그림이 있는 조각인가(높이기 · 낮추기는 화살표 그림, 빈 곳은 점선 칸)
static func has_model(piece: StringName) -> bool:
	return piece != RAISE and piece != LOWER and piece != &"void"


## 잠금을 물어볼 이름(StudioService.can_use_piece · meet_world_key)
static func lock_of(piece: StringName) -> StringName:
	return RAISE if piece == LOWER else piece


## 끌어서 이어 칠할 수 있는 도구(땅 종류 · 높이기 · 낮추기 · 지우개). 물건 · 기계 · 출발은 한 번에 하나
static func paints(tool: StringName) -> bool:
	return StudioBoard.TILES.has(tool) or tool == RAISE or tool == LOWER or tool == ERASER


static func is_entity(tool: StringName) -> bool:
	return StudioBoard.ITEMS.has(tool) or StudioBoard.MACHINES.has(tool)
