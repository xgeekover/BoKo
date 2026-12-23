extends RefCounted
## [자동 대리 점검 — class_name 없음, preload로 쓴다] **이 도구가 기대는 게임 쪽 이름 목록**(Phase 2 Q-AUTO-2 → Queen D-053 · P3 착수 묶음).
## 계층 규칙(R-1·R-2 — tools는 presentation 클래스·경로를 쓸 수 없다, N-AUTO-01) 때문에 도구는 게임 노드를 이름·공개 메서드·신호·스크립트 상수로만
## (덕 타이핑) 읽는다. 그 이름은 도구 쪽에 이 목록으로 둔다(게임 쪽 "점검용 계약"을 따로 만들지 않는다 — D-053).
## 지키는 시험 = `tests/unit/tools/test_playcheck_contract.gd`(headless, 매 CI):
##   ① 완전성 — pc_*.gd·playcheck_*.gd의 `call(&"…")`·`has_method`·`connect(&"…")`·`has_signal`·`get_node_or_null(^"…")`·`find_child("…")`·
##      `consts.get("…")`·`const_v3/v2/f("…")`·이름 앞 `begins_with("…")`가 모두 이 목록에 있다(도구에 새 이름을 쓰면 여기에도 적어야 한다)
##   ② 존재 — 실제 셸(디버그 빌드 메인 메뉴 → 「탐험 시험」과 같은 T13 길)로 연 시험 허브에 이 이름들이 실제로 있다(게임 쪽 이름이 바뀌면
##      자동 점검을 돌리기 전에 CI가 먼저 깨진다 — 자동 점검은 창 모드·약 8분이라 매번 돌리지 않는다).

## 메인 메뉴(디버그 빌드)에서 마우스로 누르는 「탐험 시험」 단추 이름(find_child)
const MAIN_MENU_BUTTON: String = "ExploreTest"
## 시험 허브 콘텐츠 아래 노드 경로(get_node_or_null) — 값 = 기대하는 노드 종류
const CONTENT_PATHS: Dictionary = {
	"Terrain/House": "CollisionObject3D", "Terrain/Decor": "Node3D",
}
## Terrain/Decor 아래 노드 경로 — 값 = 기대하는 노드 종류
const DECOR_PATHS: Dictionary = {
	"TreesAndRocks": "Node3D", "HouseTrim": "MeshInstance3D",
}
## 플레이어(PlayerController) 아래 노드 경로 — 값 = 기대하는 노드 종류
const PLAYER_PATHS: Dictionary = {
	"Body": "CollisionShape3D", "CloudPuff": "Node3D",
}
## (P4-FT — RB-13 ⑥ 값 검출기) 트리 루트 아래 노드 경로 — App 자동 로드(공개 get_services — 셸 서비스를 이름으로 읽는다)
const ROOT_PATHS: Dictionary = {
	"App": "Node",
}
## 콘텐츠 아래 find_child 이름
const CONTENT_FIND: Array[String] = ["RecoveryPoints"]
## (스튜디오 걸음 st_steps.gd) 목록 카드 아래 find_child 이름 — 이름 글(StudioCard)
const STUDIO_FIND: Array[String] = ["Title"]
## Terrain/Decor 아래 지나갈 수 없는 소품 몸 이름 앞(StaticBody3D — Tree<n> 원기둥 · Rock<n> 볼록 껍질)
const DECOR_BODY_PREFIXES: Array[String] = ["Tree", "Rock"]
## TreesAndRocks 아래 MultiMesh 이름 = "MM_<생성기>_v<변형>"(pc_probe.gen_of) — 생성기 이름 앞이 이 둘 중 하나. pc_probe는 "tree"로 시작하지
## 않으면 바위로 보므로 "rock"은 도구 글에 나오지 않는다(IMPLIED_NAMES) — 그래서 존재 시험은 모든 MultiMesh가 둘 중 하나로 시작하는지 본다
const SOLID_GENERATOR_PREFIXES: Array[String] = ["tree", "rock"]
## 도구가 글로 쓰지 않고 "그 밖"으로 기대는 이름(완전성 시험의 "쓰지 않는 줄" 검사에서 뺀다)
const IMPLIED_NAMES: Array[String] = ["rock"]
## 시험 허브 콘텐츠 스크립트 상수(get_script_constant_map — 지형 수치)
const CONTENT_CONSTANTS: Array[String] = [
	"HOUSE_MIN", "HOUSE_MAX", "ISLAND_HALF", "TREES", "BIG_ROCKS", "BOARD_POS", "DECK_MIN", "DECK_MAX", "LEDGE_MIN", "LEDGE_MAX",
	"GAP_X", "GAP_Z", "RAMP_X", "RAMP_Z", "STAIR_Z", "STAIR_STEPS", "STAIR_DEPTH", "FENCE_SEGMENT", "FENCE_THICKNESS",
]
## 공개 메서드(대상 → 이름들). main = 셸 Main 노드 · hub = 콘텐츠 루트(WorldHubController) · player · camera(카메라 컨트롤러) ·
## input(셸 InputManager) · npc(NpcView) · rig(CharacterRig — 플레이어·NPC 리그) · driver = 이 도구 자신(playcheck_driver.gd) ·
## (P4-D AUTO-P4-01 — p4_flow.gd) ui = 셸 UIManager · scenes = 셸 SceneManager ·
## (P4-FT ⑥ 값 검출기 — RB-13) app = App 자동 로드 · game = GameManager · stage_manager = StageManager(셸 서비스의 같은 이름 속성)
## (P5-I2 — 칩 → 말풍선 → 타일 길) popover = 편집기 칩 말풍선(ParamPopover — 받개 Catcher의 부모): 지나가는 사각형 · 패널 사각형(가림 판정)
## (P6-I0 — p6_steps.gd 대리 점검 P6) flow = 도구 자신(p4_flow.gd) · p6_tools = 도구 자신(p6_tools.gd SkipClock) · hub_p6 = 허브 바람방울 ·
## bells = 허브 바람방울 노드 · boko_rig = 보코 리그 꾸미기 노드 · save = 셸 저장(SaveManager) · progress_view = 저장 진행 보기 ·
## progression = ProgressionService · break_clock = 쉬어 가기 시계 · speech = 셸 읽어 주기 포트 · guide = 배움 노트 화면 ·
## puzzle_stage = 퍼즐 3D 무대 · presenter = 보드 표현기(보코 리그는 actor view의 get_rig) ·
## (P6-D — p6_steps 그려진 알림 · 키보드 해답) ui.get_toast_node = 지금 토스트 · reward = 보상 화면(get_shown — 그린 값 · is_animating — 연출 중) ·
## palette = 편집기 팔레트
## (스튜디오 걸음 — st_steps.gd) studio = StudioService · studio_board = 판 자료 · studio_canvas = 편집 판 그림 · studio_projection = 칸 ↔ 화면 자리 ·
## session = 퍼즐 세션 · program = 하던 블록 · save_data = 저장 자료(섬 진행이 그대로인지)
## (keyboard_tile — 키보드 고름) · (BUG-0064 실측 boko_sep.gd) boko_rig.apply_cosmetics·get_body_color = 몸 색 바꿔 입히기·읽기
const METHODS: Dictionary = {
	"main": ["input_manager", "audio_manager", "content_root", "ui", "scene_manager"],
	"ui": ["top_screen_id", "get_top_screen", "get_toast_node"],
	"scenes": ["is_transitioning"],
	"app": ["get_services"],
	"game": ["get_last_grant"],
	"stage_manager": ["get_session"],
	"hub": ["get_player", "get_camera_controller", "get_content", "get_npc", "get_npc_ids"],
	"player": ["place_at", "is_recovering", "is_cloud_popping", "get_rig", "get_focus_target_id", "get_fall_limit"],
	"camera": ["get_camera", "get_view_yaw", "get_pitch", "get_distance", "get_zoom", "is_holding", "is_turning_by_hand"],
	"input": ["is_explore_active", "is_locked"],
	"npc": ["get_rig", "get_body_radius"],
	"rig": ["get_current_state"],
	"driver": ["configure"],
	"popover": ["pass_rect", "panel_rect"],
	"flow": ["services", "_finding", "press_point", "hub_node"],
	"p6_tools": ["skip_minutes"],
	"hub_p6": ["get_bells"],
	"bells": ["get_marker", "get_drawn_ids"],
	"boko_rig": ["get_cosmetic_node", "apply_cosmetics", "get_body_color"],
	"save": ["get_data", "get_progress_view"],
	"progress_view": ["get_hub_collectibles"],
	"progression": ["level_progress"],
	"break_clock": ["is_card_showing", "elapsed_msec", "interval_minutes", "opened_count"],
	"speech": ["list_voices"],
	"guide": ["get_stage_id"],
	"puzzle_stage": ["get_presenter", "note_input"],
	"presenter": ["get_actor_view"],
	"reward": ["get_shown", "is_animating"],
	"palette": ["keyboard_tile"],
	"studio": ["list_entries"],
	"studio_board": ["tile_at", "entity_at", "links_of"],
	"studio_canvas": ["settle", "get_projection"],
	"studio_projection": ["top_rect"],
	"session": ["get_program"],
	"program": ["get_main", "apply", "node_count"],
	"save_data": ["to_dict"],
}
## (P6-D BUG-0064 실측 boko_sep.gd) 보코 리그 바로 아래 자식 이름 — 바닥 그림자(숨겨서 그림자 몫을 잰다). 리그 스크립트 procedural_boko_rig.gd가 만든다
const RIG_NODES: Array[String] = ["BlobShadow"]
## 신호(대상 → 이름들) · audio = 셸 AudioManager
const SIGNALS: Dictionary = {
	"player": ["jumped", "landed", "interacted", "fell_and_recovered", "unstuck", "cloud_popped", "focus_target_changed"],
	"hub": ["npc_interacted", "object_interacted"],
	"audio": ["sfx_played"],
}


## 목록의 모든 메서드 이름(완전성 시험용)
static func all_methods() -> PackedStringArray:
	var out := PackedStringArray()
	for k: Variant in METHODS.keys():
		for m: Variant in (METHODS[k] as Array):
			if not out.has(String(m)):
				out.append(String(m))
	return out


static func all_signals() -> PackedStringArray:
	var out := PackedStringArray()
	for k: Variant in SIGNALS.keys():
		for s: Variant in (SIGNALS[k] as Array):
			if not out.has(String(s)):
				out.append(String(s))
	return out


## 목록의 모든 노드 경로(get_node_or_null에 쓰는 글 — CONTENT·DECOR·PLAYER·ROOT 경로)
static func all_paths() -> PackedStringArray:
	var out := PackedStringArray()
	for d: Dictionary in [CONTENT_PATHS, DECOR_PATHS, PLAYER_PATHS, ROOT_PATHS]:
		for p: Variant in d.keys():
			out.append(String(p))
	return out
