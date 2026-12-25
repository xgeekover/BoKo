class_name OverlayMarks
extends Control
## BoardOverlay 아래층 그림(누를 수 없음 — P3-V): 보드 칸 위 2D 표시. 칸 → 오버레이 좌표는 화면이 준 투영(projector — 보드 카메라
## unproject_position을 BoardFrame 비율로, ARCHITECTURE §7.2)으로 구한다. 3D 비용 없음.
##   · 발자국 번호(§6.3 — 지나간 칸에 순번, 같은 칸을 다시 지나면 가장 최근 번호만): (P7 — Queen D-142, 사용자 결정) **원판 없이 숫자만** —
##     22 px 숫자(caption — 최소 글자 UX-R09 그대로) + 종이색 테두리 NUMBER_OUTLINE px, 불투명도 NUMBER_ALPHA(고대비 = 1.0). 예전 흰 원판(지름 28)
##     + 잉크 테두리는 칸을 가려 보드 그림을 해친다는 사용자 의견으로 뺐다
##   · 실패 고리(§6.8 — mark_cells에 주황 고리(지름 0.9칸) + board_marker 아이콘): 고리 모양 + 아이콘 = 색만으로 구분하지 않음(§8)
##   · 힌트 별빛 고리(§6.10 highlight_cells): 점선 고리(실패 고리와 모양이 다름)
##   · (P3-J — R-β B7) 구름 발판 박자 구슬·4상태 예고(§6.15): 발판마다 칸 둘레에 period개 구슬(위에서 시계 방향 = 틱 순서, 구슬 j = 틱 mod period),
##     있음 = 꽉 찬 흰 원 · 없음 = 점선 빈 원(모양으로 구분 — 색 의존 없음), 지금 틱 구슬 = 노란 테두리, 다음 틱 구슬 = ▶. 상태(다음 틱 기준 예고) =
##     있음 · 곧 사라짐(점선 네모 + ⏳) · 없음(점선 구름 윤곽) · 곧 나타남(진한 윤곽). 규칙은 다시 만들지 않는다 — TimedPlatformRule.is_solid만
##     (지금 틱·다음 틱·구슬마다). 틱 = 디버거 StepInfo.tick(화면이 넣는다 — IDLE = 0).
## (P5-P — 안개 UI_UX_SPEC §6.16 · DATA_MODEL §7.12) set_fog_cells(안개 칸) = **엔티티에 붙은 칸 표시**(구름 박자 구슬·4상태 예고 — 그 칸의 구름
##   발판 엔티티가 안개에 숨으면 함께)를 그리지 않는다. 안내·실패 원인 표시(힌트 별빛 고리 · 실패 고리·아이콘 · 발자국 번호)는 정본대로 안개 **위에**
##   그대로 그린다("안개 위에도 보이는 것"). 안개 칸 = BoardPresenter.fog_changed(화면이 잇는다).
##   (P5-I0 — Queen D-098 CR-C3-5) set_fog_reveal(엔티티 id) = presentation.fog_reveal — 그 엔티티는 안개 칸이어도 보이므로 그 표시도 그린다.
##   · (P5-I0 — Queen D-098 Q-C3-2 ① · CR-C4-7, UI_UX_SPEC §6.17) 연결 표시 set_links: 스위치(링크를 보내는 엔티티) → 받는 엔티티(다리·문·장치·
##     컨베이어)마다 **점선 + 받는 쪽 끝 화살촉**(모양 — 색만으로 구분하지 않음 §8). 맨 아래 층(구름 그림과 같은 묶음 — draw call 늘지 않음).
##     두 끝 중 하나라도 안개에 숨은 엔티티면 그 연결은 그리지 않는다(자리가 새지 않게 — 둘 다 보이면 그림).
## 투영이 없으면(3D 없는 시험·준비 전) 아무것도 그리지 않는다.
## (P3-J2 — Queen D-067 K-Q3) 그리기 = **CanvasBatch 삼각형 묶음**(층마다 명령 하나): 발자국·구슬·고리를 하나씩 draw_circle·draw_arc로 그리면
##   모양마다 draw call 하나라 실행 중 화면 draw call이 수백 개 늘었다(측정 기록 2026-12-08_M4-DEV_P3_frame_regression). 모양·색·층 순서는 그대로 —
##   구름 그림 → ⏳ 아이콘 → 힌트 별빛 → 발자국 번호(테두리 → 숫자) → 실패 고리 → 고리 아이콘. 같은 길을 다시 받으면 다시 그리지 않는다(set_path).
## (P8-H — §6.15) 보코가 **선** 구름이 곧 사라지면 그 ⏳는 칸 모서리가 아니라 **발밑**(구슬 사이, 가장 아래쪽)에 종이색 동그라미를 깔고 크게 그리며,
##   그 순간 한 번 통통 튄다(BOUNCE_SEC — 움직임 줄이기 = 같은 자리에 멈춘 표시). 박자와 보코 칸은 set_moment가 함께 받는다(따로 받으면 한쪽만 바뀐
##   사이에 엉뚱한 구름에서 튄다).
## (P8-H — BUG-0103 · §4.8 목표 칩) 목표 칸 반짝 show_goal_cells: 잉크 테두리를 두른 별빛 고리 + 네 귀퉁이 별(GOAL_SEC 동안 두 번 커졌다 작아짐, 1초에
##   3번 넘게 깜빡이지 않음 — UX-R19). 움직임 줄이기 = 같은 시간 동안 멈춘 고리(§4.7 소개 강조와 같은 규칙). 힌트 고리(점선)·실패 고리(주황 + 아이콘)와
##   모양이 다르다.
## (P8-M — BUG-0119 · §6.14) **짧은 터짐** 둘: 처음 자리로 돌아온 보코 발밑의 작은 연기 puff(칸) · 코인을 주운 칸의 반짝 glint(칸, 기다림 초). 2D 그림이라 3D 비용이 없고
##   (색종이와 같은 까닭 — §6.11) 도는 동안만 다시 그린다. 움직임 줄이기 = 같은 시간 동안 멈춘 그림(§7.7 "색종이·반짝이 → 정지 반짝이 그림").
## (P8-M — BUG-0133 · §6.9) **경고 칸 테두리** show_warning_cells: 그 타일의 네 변을 따라 두른 **네모**(노랑 + 잉크 바깥 선). 실패 고리(주황 원 + 그림) · 목표 반짝(원 + 별 넷) ·
##   힌트(점선 원) · 구름 예고(점선 네모)와 모양이 다르다. 나타날 때 한 번 커졌다 앉고(WARN_POP_SEC — 움직임 줄이기 = 처음부터 제 크기) 그 뒤는 멈춰 있다. 언제 지우는지는 BoardOverlay.
## (0.5.0 검토) **보코를 덮지 않는다**: 표시는 3D 그림 위에 그려지므로 보코 발밑의 고리 · 구슬 · 번호가 얼굴과 몸을 가렸다. set_body(보코가 그려지는 자리를 돌려주는 함수 — 원 몇 개)를 받아
##   ① 고리 · 점선 네모는 보코와 겹치는 곳만 끊는다(보코 뒤로 지나가는 것처럼 — 발 앞쪽 반원은 남는다) ② 박자 구슬은 보코에 닿으면 보코 반대쪽(제 구름이면 발 아래) 반원으로 모인다
##   (차례 = 여전히 시계 방향, 크기 · 모양 그대로) ③ 발자국 번호는 칸 가운데가 막히면 비어 있는 귀퉁이로 비킨다 ④ 실패 고리의 그림은 보코 옆으로. 보코가 없는 칸은 예전 그대로다.
## (P8-H) set_hold(소개 카메라가 움직이는 중인가) = 참인 동안 아무것도 그리지 않는다(칸 자리가 프레임마다 바뀐다 — 끝나면 BoardOverlay가 다시 그리게 한다).

const ICON_DIR: String = "res://assets/ui/icons/ui/"
const NUMBER_ALPHA: float = 0.55         # (D-142) 발자국 번호 불투명도 — 고대비에서는 1.0(path_number_alpha)
const NUMBER_OUTLINE: int = 4            # (D-142) 발자국 번호 종이색 테두리 굵기(px) — 어느 칸 색 위에서도 숫자가 읽히게
const RING_RATIO: float = 0.45            # 반지름 = 칸 한 변 × 0.45(지름 0.9칸)
const MIN_RING_R: float = 16.0
const RING_ICON: float = 40.0             # 실패 고리 옆 그림(까닭)
const RING_BAND: float = 6.0              # 실패 고리의 바깥 반 두께(종이 띠까지)
const ARC_STEPS: int = 48                 # (0.5.0) 보코에 막힌 고리를 끊는 눈금(한 바퀴)
const ARC_HALF: float = 1.35              # 막힌 구슬이 모이는 반원의 반쪽(라디안 — 약 77도)
const BEAD_R: float = 10.0
## (0.5.0) 번호가 비켜 설 자리(칸 가운데에서) — 앞 묶음부터, 묶음 안에서는 다른 번호 칸에서 먼 쪽. 발 앞이 먼저다(옆 · 뒤에는 방향 화살표와 이웃 칸이 있다)
const NUMBER_SPOTS: Array[Array] = [[Vector2(-1, 1), Vector2(1, 1)], [Vector2(0, 1)], [Vector2(-1, 0), Vector2(1, 0)], [Vector2(-1, -1), Vector2(1, -1)]]

var _projector: Callable = Callable()     # func(cell: Vector2i) -> Vector2(오버레이 로컬). 못 구하면 Vector2(-1, -1) 같은 밖 좌표
var _path: Array[Dictionary] = []         # {cell, n}
var _path_cells: Array[Vector2i] = []     # 지난 set_path 입력(같으면 다시 그리지 않음)
var _ink: Color = UiTokens.INK          # (P6-ED CR-AX-4) 지금 그리기의 잉크·종이(색 묶음)
var _paper: Color = UiTokens.PAPER
var _batch: CanvasBatch = CanvasBatch.new()
var _rings: Array[Vector2i] = []
var _ring_icon: Texture2D = null
var _hint_cells: Array[Vector2i] = []
var _font: Font = null
var _drawn_numbers: int = 0                # (D-142 시험) 지난 _draw가 그린 발자국 번호 수(테두리 + 숫자 한 쌍 = 1)
var _clouds: Array[Dictionary] = []       # {id, cell, params} — 구름 발판(스테이지 정의 + StageSession.cloud_params())
var _tick: int = 0
var _hourglass: Texture2D = null
var _fog: Dictionary = {}                 # (P5-P) Vector2i → true — 안개 칸(엔티티에 붙은 표시를 그리지 않음)
var _reveal: Dictionary = {}              # (P5-I0) 엔티티 id → true — 안개 칸이어도 보이는 엔티티(presentation.fog_reveal)
var _links: Array[Dictionary] = []        # (P5-I0) {from_id, from_cell, to_id, to_cell} — 스위치 → 받는 엔티티 연결
const LINK_DASH: float = 14.0             # 연결 점선 한 칸(화면 px) — 빈칸도 같은 길이
const LINK_W: float = 5.0
const LINK_END_GAP: float = 0.32          # 칸 한 변 대비 끝에서 비우는 길이(엔티티 그림을 덮지 않게)
const MAX_BEADS: int = 8
const BOUNCE_SEC: float = 0.7             # (P8-H) 발밑 ⏳ 통통 한 번(큰 튐 + 작은 튐)
const BOUNCE_PX: float = 18.0
const FEET_R: float = 19.0                # 발밑 ⏳ 동그라미 반지름
const GOAL_SEC: float = 1.8               # (P8-H) 목표 칸 반짝 길이
const GOAL_PULSES: float = 2.0
const GOAL_SWELL: float = 0.14            # 고리가 커졌다 작아지는 폭
const WARN_POP_SEC: float = 0.25          # (P8-M) 경고 칸 테두리가 앉는 시간 · 처음 크기
const WARN_POP: float = 1.22
const WARN_LINE: float = 6.0              # 노란 띠 두께(잉크 띠는 +5)
const PUFF_SEC: float = 0.55              # (P8-M) 연기 · 코인 반짝 길이
const GLINT_SEC: float = 0.45
const PUFFS: int = 7
var _hold: Callable = Callable()          # (P8-H) func() -> bool — 참이면 그리지 않음(소개 카메라)
var _reduce_motion: bool = false
var _actor_cell: Variant = null           # (P8-H) 보코가 선 칸(표현 기준 — null = 모름)
var _bounce: float = 1.0                  # 발밑 ⏳ 튐 진행 0~1(1 = 멈춤)
var _bounce_key: String = ""              # 이미 튄 순간(칸 · 박자 — 같은 순간에 두 번 튀지 않게)
var _bounce_tween: Tween = null
var _goal_cells: Array[Vector2i] = []     # (P8-H) 반짝이는 목표 칸(끝나면 빈다)
var _goal_t: float = 0.0
var _goal_tween: Tween = null
var _warn_cells: Array[Vector2i] = []     # (P8-M — BUG-0133) 경고가 가리키는 칸
var _warn_scale: float = 1.0
var _warn_tween: Tween = null
var _corners: Callable = Callable()       # func(cell: Vector2i) -> PackedVector2Array(타일 윗면 네 꼭짓점 — 못 구하면 빈 배열)
var _bursts: Array[Burst] = []            # (P8-M) 도는 중인 연기 · 반짝
var _body: Callable = Callable()          # (0.5.0) func() -> Array[Vector3] — 보코가 그려지는 자리: 원(x, y, 반지름) 몇 개. 모르면 빈 목록
var _boko: Array[Vector3] = []            # 지금 그리기의 그 값
var _taken: Array[Rect2] = []             # 지금 그리기에서 번호가 비켜야 하는 것(구슬 · ⏳ · 고리 그림)
var _drawn: Array[Dictionary] = []        # (시험 · 진단) 지난 _draw의 {kind: number·bead·hourglass·ring_icon·ring, cell, rect | points}
var _drawn_clouds: int = 0                # (P8-H 시험) 지난 _draw가 그린 구름 표시 수


## (P8-M) 연기 · 반짝 하나
class Burst:
	extends RefCounted
	var kind: StringName = &""             # &"puff" | &"glint"
	var cell: Vector2i = Vector2i.ZERO
	var t: float = 0.0
	var on: bool = false                   # 기다림이 끝나 그리는 중
	var tween: Tween = null


func _init() -> void:
	name = "Marks"
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_font = get_theme_font(&"font", &"NumberLabel")


func set_projector(projector: Callable) -> void:
	_projector = projector
	queue_redraw()


func has_projector() -> bool:
	return _projector.is_valid()


## (P8-H) 그리지 않을 때를 묻는 함수(func() -> bool — 소개 카메라가 움직이는 중). 빈 Callable = 언제나 그린다
func set_hold(hold: Callable) -> void:
	_hold = hold
	queue_redraw()


func is_held() -> bool:
	return _hold.is_valid() and bool(_hold.call())


## (P8-H) 움직임 줄이기: 발밑 ⏳ · 목표 칸 반짝이 움직이지 않는다(진행 중이던 것도 멈춘 모습으로)
func set_reduce_motion(on: bool) -> void:
	_reduce_motion = on
	if on:
		_kill(_bounce_tween)
		_bounce = 1.0
		queue_redraw()


## 지나간 길(ExecutionDebugger.get_path_cells() 순서) → 칸마다 가장 최근 순번
func set_path(cells: Array[Vector2i]) -> void:
	if cells == _path_cells:                  # 화면은 반영 때마다 부른다 — 길이 같으면 그대로(다시 그리기 없음)
		return
	_path_cells = cells.duplicate()
	_path.clear()
	var last: Dictionary = {}
	for i: int in range(cells.size()):
		last[cells[i]] = i + 1
	for c: Variant in last.keys():
		_path.append({"cell": c as Vector2i, "n": int(last[c])})
	queue_redraw()


func get_path_numbers() -> Dictionary:
	var out: Dictionary = {}
	for p: Dictionary in _path:
		out[p["cell"]] = p["n"]
	return out


func set_failure_rings(cells: Array[Vector2i], marker: StringName) -> void:
	_rings = cells.duplicate()
	var path: String = ICON_DIR + "marker_" + String(marker) + ".svg"
	_ring_icon = load(path) as Texture2D if marker != &"" and ResourceLoader.exists(path) else null
	queue_redraw()


func get_failure_rings() -> Array[Vector2i]:
	return _rings.duplicate()


func set_hint_cells(cells: Array[Vector2i]) -> void:
	_hint_cells = cells.duplicate()
	queue_redraw()


## 힌트 별빛 고리 칸(그리는 목록 — 안개와 무관, 안개 위에 그린다)
func get_hint_cells() -> Array[Vector2i]:
	return _hint_cells.duplicate()


## 구름 발판 목록(박자 구슬 — §6.15). 빈 목록 = 없음
func set_cloud_beads(clouds: Array[Dictionary]) -> void:
	_clouds = clouds.duplicate(true)
	queue_redraw()


## (P5-P) 안개 칸(BoardPresenter.fog_changed 값 — 빈 목록 = 안개 없음). 그 칸의 구름 박자 구슬·예고를 그리지 않는다(cloud_marks에서 뺌)
func set_fog_cells(cells: Array[Vector2i]) -> void:
	var next: Dictionary = {}
	for c: Vector2i in cells:
		next[c] = true
	if next == _fog:
		return
	_fog = next
	queue_redraw()


func get_fog_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c: Variant in _fog.keys():
		out.append(c as Vector2i)
	return out


## (P5-I0) 안개 안에서도 보이는 엔티티 id(BoardPresenter.get_fog_reveal 값 — 화면이 넣는다)
func set_fog_reveal(entity_ids: Array[StringName]) -> void:
	var next: Dictionary = {}
	for id: StringName in entity_ids:
		next[String(id)] = true
	if next == _reveal:
		return
	_reveal = next
	queue_redraw()


## 엔티티(id·칸)가 지금 안개에 숨었는가(안개 칸 ∧ fog_reveal 아님)
func is_entity_fogged(entity_id: String, cell: Vector2i) -> bool:
	return _fog.has(cell) and not _reveal.has(entity_id)


## (P5-I0) 연결 표시 목록 {from_id, from_cell, to_id, to_cell}(스테이지 정의 — 화면이 넣는다). 빈 목록 = 없음
func set_links(links: Array[Dictionary]) -> void:
	_links = links.duplicate(true)
	queue_redraw()


## 그릴 연결(그리기와 시험이 같은 값): 두 끝이 모두 보이는 것만 — {from_id, from_cell, to_id, to_cell}. (D-193 검토) 여러 칸짜리 다리(이어진 다리 칸들)는
## 다리마다 화살 하나 — 스위치에 가장 가까운 칸으로(전에는 칸마다 그려 두 화살이 겹쳤다)
func link_marks() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for l: Dictionary in _links:
		var fc: Vector2i = l.get("from_cell", Vector2i(-1, -1))
		var tc: Vector2i = l.get("to_cell", Vector2i(-1, -1))
		if is_entity_fogged(String(l.get("from_id", "")), fc) or is_entity_fogged(String(l.get("to_id", "")), tc):
			continue
		var near: int = -1
		for i: int in range(out.size()):
			if _same_bridge(out[i], l):
				near = i
				break
		if near < 0:
			var mine: Dictionary = l.duplicate()
			mine["span"] = [tc] as Array[Vector2i]
			out.append(mine)
			continue
		(out[near]["span"] as Array[Vector2i]).append(tc)
		if Vector2(tc - fc).length() < Vector2((out[near]["to_cell"] as Vector2i) - fc).length():
			out[near]["to_id"] = l["to_id"]
			out[near]["to_cell"] = tc
	return out


## l의 받는 칸이 이미 그릴 연결 drawn의 다리(span — 이어진 칸들)에 붙어 있는가
static func _same_bridge(drawn: Dictionary, l: Dictionary) -> bool:
	if String(l.get("to_type", "")) != "bridge" or String(drawn.get("to_type", "")) != "bridge" or drawn.get("from_id") != l.get("from_id"):
		return false
	for c: Vector2i in drawn["span"]:
		var d: Vector2i = ((l.get("to_cell", Vector2i(-1, -1)) as Vector2i) - c).abs()
		if d.x + d.y == 1:
			return true
	return false


## 지금 박자(BoardSnapshot.tick — 표현 기준 StepInfo.tick). 보코 칸은 그대로
func set_tick(tick: int) -> void:
	set_moment(tick, _actor_cell)


## (P8-H) 한 순간 = 박자 + 보코가 선 칸(Vector2i, 모르면 null). 보코가 선 구름이 막 "곧 사라짐"이 되면 발밑 ⏳가 한 번 통통 튄다
func set_moment(tick: int, actor_cell: Variant) -> void:
	if tick == _tick and actor_cell == _actor_cell:
		return
	_tick = tick
	_actor_cell = actor_cell
	queue_redraw()
	if not is_actor_warned():
		_bounce_key = ""
		return
	var key: String = "%s@%d" % [_actor_cell, _tick]
	if key == _bounce_key:
		return
	_bounce_key = key
	_kill(_bounce_tween)
	_bounce = 1.0
	if _reduce_motion or not is_inside_tree():
		return
	_bounce = 0.0
	_bounce_tween = create_tween()
	_bounce_tween.tween_method(_set_bounce, 0.0, 1.0, BOUNCE_SEC)


## (P8-H) 보코가 선 구름이 곧 사라지는가(발밑 ⏳를 그리는 조건 — 그리기와 시험이 같은 값)
func is_actor_warned() -> bool:
	for cm: Dictionary in cloud_marks():
		if _actor_cell == cm["cell"] and StringName(cm["state"]) == &"vanishing":
			return true
	return false


## (P8-H 시험) 발밑 ⏳가 튀는 중인가 · 지금 위로 뜬 높이(px)
func is_bouncing() -> bool:
	return _bounce_tween != null and _bounce_tween.is_valid() and _bounce_tween.is_running()


func bounce_height() -> float:
	return bounce_height_at(_bounce)


## 통통: 큰 튐(0~0.6) + 작은 튐(0.6~1), 양 끝 = 0
static func bounce_height_at(t: float) -> float:
	if t <= 0.0 or t >= 1.0:
		return 0.0
	return BOUNCE_PX * sin(PI * t / 0.6) if t < 0.6 else BOUNCE_PX * 0.4 * sin(PI * (t - 0.6) / 0.4)


func _set_bounce(t: float) -> void:
	_bounce = t
	queue_redraw()


## (P8-H — BUG-0103) 목표 칸 반짝(§4.8 목표 칩 "해당 칸 반짝임"): GOAL_SEC 뒤 저절로 사라진다. 다시 부르면 처음부터, 빈 목록 = 지움
func show_goal_cells(cells: Array[Vector2i]) -> void:
	_kill(_goal_tween)
	_goal_cells = cells.duplicate()
	_goal_t = 0.0
	queue_redraw()
	if _goal_cells.is_empty() or not is_inside_tree():
		return
	_goal_tween = create_tween()
	if _reduce_motion:
		_goal_tween.tween_interval(GOAL_SEC)
	else:
		_goal_tween.tween_method(_set_goal_t, 0.0, 1.0, GOAL_SEC)
	_goal_tween.tween_callback(_end_goal)


## (P8-H) 지금 반짝이는 목표 칸(그리는 목록 — 끝나면 빈 목록)
func get_goal_cells() -> Array[Vector2i]:
	return _goal_cells.duplicate()


## (P8-H 시험) 목표 고리 크기 비율 — 움직임 줄이기면 언제나 1
func goal_ring_scale() -> float:
	return 1.0 if _reduce_motion else 1.0 + GOAL_SWELL * sin(TAU * GOAL_PULSES * _goal_t)


## (P8-M — BUG-0132) 그 칸의 목표 표시(고리 · 네 귀퉁이 별)가 가장 클 때 가운데에서 가로 · 세로로 닿는 거리
func goal_mark_reach(cell: Vector2i) -> float:
	var r: float = maxf(MIN_RING_R, cell_px(cell) * RING_RATIO) * (1.0 + GOAL_SWELL)
	return maxf(r + 5.0, (r + 12.0) * sqrt(0.5) + 15.0)


func _set_goal_t(t: float) -> void:
	_goal_t = t
	queue_redraw()


func _end_goal() -> void:
	_goal_cells.clear()
	queue_redraw()


## (P8-M — BUG-0133) 타일 윗면의 네 꼭짓점을 오버레이 좌표로 바꾸는 함수(BoardOverlay가 붙은 보드의 카메라로 — 빈 Callable = 칸 크기의 네모로 대신)
func set_corner_projector(corners: Callable) -> void:
	_corners = corners
	queue_redraw()


## (0.5.0) 보코가 그려지는 자리(오버레이 좌표의 원 몇 개 — BoardOverlay가 붙은 보드의 실제 보코로 잰다). 빈 Callable = 모름(아무것도 비키지 않는다)
func set_body(body: Callable) -> void:
	_body = body
	queue_redraw()


## 지난 그리기에서 그린 번호 · 구슬 · 고리의 자리(시험 · 진단)
func drawn_marks(kind: StringName = &"") -> Array[Dictionary]:
	return _drawn.filter(func(d: Dictionary) -> bool: return kind == &"" or d["kind"] == kind)


## 경고가 가리키는 칸에 노란 테두리(빈 목록 = 지움)
func show_warning_cells(cells: Array[Vector2i]) -> void:
	_kill(_warn_tween)
	_warn_cells = cells.duplicate()
	_warn_scale = 1.0
	queue_redraw()
	if _warn_cells.is_empty() or _reduce_motion or not is_inside_tree():
		return
	_warn_scale = WARN_POP
	_warn_tween = create_tween()
	_warn_tween.tween_method(_set_warn_scale, WARN_POP, 1.0, WARN_POP_SEC).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func get_warning_cells() -> Array[Vector2i]:
	return _warn_cells.duplicate()


## 지금 테두리 크기 비율(시험 · 진단)
func warning_border_scale() -> float:
	return _warn_scale


## 그 칸 윗면의 네 꼭짓점(차례대로 한 바퀴). 보드가 없으면 칸 크기의 네모, 자리를 모르면 빈 배열
func warning_quad(cell: Vector2i) -> PackedVector2Array:
	var quad: PackedVector2Array = _corners.call(cell) as PackedVector2Array if _corners.is_valid() else PackedVector2Array()
	var p: Variant = cell_point(cell)
	if quad.size() == 4 or p == null:
		return quad
	var h: float = maxf(16.0, cell_px(cell) * 0.5)
	return PackedVector2Array([(p as Vector2) + Vector2(-h, -h), (p as Vector2) + Vector2(h, -h), (p as Vector2) + Vector2(h, h), (p as Vector2) + Vector2(-h, h)])


func _set_warn_scale(k: float) -> void:
	_warn_scale = k
	queue_redraw()


## (P8-M) 보코 발밑의 작은 연기 한 번
func puff(cell: Vector2i) -> void:
	_burst(&"puff", cell, PUFF_SEC, 0.0)


## (P8-M) 코인을 주운 칸의 반짝 한 번(delay초 뒤 — 코인이 떠오르는 때)
func glint(cell: Vector2i, delay: float = 0.0) -> void:
	_burst(&"glint", cell, GLINT_SEC, delay)


## 지금 그리는 연기 · 반짝의 칸(시험 · 진단)
func burst_cells(kind: StringName) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for b: Burst in _bursts:
		if b.kind == kind and b.on:
			out.append(b.cell)
	return out


func _burst(kind: StringName, cell: Vector2i, sec: float, delay: float) -> void:
	if not is_inside_tree():
		return
	var b := Burst.new()
	b.kind = kind
	b.cell = cell
	b.t = 0.45 if _reduce_motion else 0.0
	_bursts.append(b)
	b.tween = create_tween()
	if delay > 0.0:
		b.tween.tween_interval(delay)
	b.tween.tween_callback(_start_burst.bind(b))
	if _reduce_motion:
		b.tween.tween_interval(sec)
	else:
		b.tween.tween_method(_set_burst_t.bind(b), 0.0, 1.0, sec)
	b.tween.tween_callback(_end_burst.bind(b))


func _start_burst(b: Burst) -> void:
	b.on = true
	queue_redraw()


func _set_burst_t(t: float, b: Burst) -> void:
	b.t = t
	queue_redraw()


func _end_burst(b: Burst) -> void:
	_bursts.erase(b)
	queue_redraw()


## kind만(빈 이름 = 모두) 멈추고 지운다
func clear_bursts(kind: StringName = &"") -> void:
	for b: Burst in _bursts.duplicate():
		if kind == &"" or b.kind == kind:
			_kill(b.tween)
			_end_burst(b)


static func _kill(tw: Tween) -> void:
	if tw != null and tw.is_valid():
		tw.kill()


func get_tick() -> int:
	return _tick


## 4상태(다음 틱 기준 예고 — §6.15): &"solid" | &"vanishing"(지금 있고 다음 없음) | &"gone" | &"appearing"(지금 없고 다음 있음)
static func cloud_state(params: Dictionary, tick: int) -> StringName:
	var now: bool = TimedPlatformRule.is_solid(params, tick)
	var nxt: bool = TimedPlatformRule.is_solid(params, tick + 1)
	if now:
		return &"solid" if nxt else &"vanishing"
	return &"appearing" if nxt else &"gone"


## 구름마다 그릴 것(그리기와 시험이 같은 값): {id, cell, state, beads: [{solid, current, next}]} — 구슬 j = 틱 ≡ j (mod period).
## (P5-P) 안개 칸의 구름은 빠진다(엔티티와 함께 숨음)
func cloud_marks() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c: Dictionary in _clouds:
		if is_entity_fogged(String(c.get("id", "")), c.get("cell", Vector2i(-1, -1))):
			continue
		var params: Dictionary = c.get("params", {})
		var period: int = _period_of(params)
		var beads: Array[Dictionary] = []
		for j: int in range(period):
			beads.append({"solid": TimedPlatformRule.is_solid(params, j), "current": posmod(_tick, period) == j,
					"next": posmod(_tick + 1, period) == j})
		out.append({"id": c.get("id", ""), "cell": c.get("cell", Vector2i.ZERO), "state": cloud_state(params, _tick), "beads": beads})
	return out


static func _period_of(params: Dictionary) -> int:
	var pv: Variant = params.get("period", TimedPlatformRule.DEFAULT_PERIOD)
	return clampi(int(pv) if (typeof(pv) == TYPE_INT or typeof(pv) == TYPE_FLOAT) else TimedPlatformRule.DEFAULT_PERIOD, 1, MAX_BEADS)


## (P8-H — §6.15 툴팁) 그 구름의 리듬 {solid: 있는 박자 수, gap: 없는 박자 수} — 한 바퀴의 구슬을 센다(규칙 = TimedPlatformRule.is_solid만).
## 구름이 없거나 안개에 숨었으면 {}
func pattern_of(cloud_id: String) -> Dictionary:
	for cm: Dictionary in cloud_marks():
		if String(cm["id"]) == cloud_id:
			var on: int = 0
			for bd: Dictionary in cm["beads"]:
				on += 1 if bool(bd["solid"]) else 0
			return {"solid": on, "gap": (cm["beads"] as Array).size() - on}
	return {}


## (P8-H) 오버레이 좌표 at이 가리키는 구름 id("" = 없음 · 안개에 숨은 구름은 못 찾음). 칸 윗면 가운데와 그 조금 아래(3D 구름 그림)까지 —
## 아이 손으로도 짚이게 반지름은 구슬 고리만큼
func cloud_at(at: Vector2) -> String:
	for cm: Dictionary in cloud_marks():
		var p: Variant = cell_point(cm["cell"])
		if p == null:
			continue
		var px: float = maxf(32.0, cell_px(cm["cell"]))
		if (at - (p as Vector2) - Vector2(0.0, px * 0.12)).length() <= px * 0.62:
			return String(cm["id"])
	return ""


func clear_marks() -> void:
	show_goal_cells([] as Array[Vector2i])
	show_warning_cells([] as Array[Vector2i])
	clear_bursts(&"glint")                         # 연기는 남긴다 — 처음 자리로 돌아온 바로 그때 부른다
	_path.clear()
	_path_cells.clear()
	_rings.clear()
	_ring_icon = null
	_hint_cells.clear()
	queue_redraw()


## 칸 가운데의 오버레이 좌표(투영 없음 = null)
func cell_point(cell: Vector2i) -> Variant:
	if not _projector.is_valid():
		return null
	var p: Variant = _projector.call(cell)
	return p as Vector2 if p is Vector2 else null


## (D-142) 발자국 번호 불투명도 — 보통 NUMBER_ALPHA, 고대비 테마면 1.0(대비를 낮추지 않음 — §8)
func path_number_alpha() -> float:
	return 1.0 if BlockView.is_high_contrast(self) else NUMBER_ALPHA


## (P8-H 시험) 지난 그리기에서 그린 구름 표시(박자 구슬·예고) 수 — 0 = 화면에 없음
func drawn_cloud_count() -> int:
	return _drawn_clouds


## (D-142 시험) 지난 그리기에서 그린 발자국 번호 수
func drawn_path_number_count() -> int:
	return _drawn_numbers


## 그 칸 한 변의 화면 길이(이웃 칸 가운데까지 — 원근 때문에 칸마다 다르다)
func cell_px(cell: Vector2i) -> float:
	var a: Variant = cell_point(cell)
	var b: Variant = cell_point(cell + Vector2i(1, 0))
	var c: Variant = cell_point(cell + Vector2i(0, 1))
	if a == null or b == null or c == null:
		return 0.0
	return minf((a as Vector2).distance_to(b as Vector2), (a as Vector2).distance_to(c as Vector2))


func _draw() -> void:
	_drawn_clouds = 0
	_drawn.clear()
	_taken.clear()
	if not _projector.is_valid() or is_held():
		return
	_ink = BlockView.pal(self, &"ink")                # (P6-ED CR-AX-4) 색 묶음(고대비를 따라감) — 이 그리기 동안 쓴다
	_paper = BlockView.pal(self, &"paper")
	_boko.assign(_body.call() as Array if _body.is_valid() else [])
	var b: CanvasBatch = _batch
	b.clear()
	var icons: Array = []                          # [텍스처, 사각형] — 구름 ⏳(구름 그림 위)
	_draw_links(b)                                 # (P5-I0) 맨 아래 층 — 구름 그림과 같은 묶음
	_draw_clouds(b, icons)
	b.draw_into(self)
	for ic: Array in icons:
		draw_texture_rect(ic[0] as Texture2D, ic[1] as Rect2, false)
	_draw_warning_cells(b)
	_draw_goal_cells(b)
	_draw_bursts(b)
	b.draw_into(self)
	for cell: Vector2i in _hint_cells:
		var p: Variant = cell_point(cell)
		if p != null:
			_dashed_ring(b, p as Vector2, ring_radius(cell), 5.0, BlockView.pal(self, &"glow_star"))
	b.draw_into(self)
	for ring: Vector2i in _rings:                  # 고리의 그림 자리는 번호보다 먼저 정한다(번호가 비킨다)
		if _ring_icon != null and cell_point(ring) != null:
			_note(&"ring_icon", ring, ring_icon_rect(ring), true)
	var texts: Array = []                          # [자리, 글] — 발자국 번호(원판 없음 — D-142)
	var fs: int = UiTokens.FONT_CAPTION
	if _font != null:
		for item: Dictionary in _path:
			var p2: Variant = cell_point(item["cell"] as Vector2i)
			if p2 == null:
				continue
			var txt: String = str(int(item["n"]))
			var w: float = _font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var at: Vector2 = _number_spot(p2 as Vector2, item["cell"] as Vector2i, Vector2(w, fs * 0.75))
			_note(&"number", item["cell"] as Vector2i, Rect2(at - Vector2(w, fs * 0.75) * 0.5, Vector2(w, fs * 0.75)), false)
			texts.append([at + Vector2(-w * 0.5, fs * 0.35), txt])
	var na: float = path_number_alpha()
	for t: Array in texts:                         # 테두리를 모두 먼저 — 이웃 번호의 테두리가 숫자를 덮지 않게
		draw_string_outline(_font, t[0] as Vector2, String(t[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, NUMBER_OUTLINE, Color(_paper, na))
	for t: Array in texts:
		draw_string(_font, t[0] as Vector2, String(t[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(_ink, na))
	_drawn_numbers = texts.size()
	var ring_icons: Array = []
	for cell2: Vector2i in _rings:
		var p3: Variant = cell_point(cell2)
		if p3 == null:
			continue
		var c: Vector2 = p3 as Vector2
		var rr: float = _open_radius(c, ring_radius(cell2))
		_ring(b, c, rr + 2.0, 8.0, _paper)
		_ring(b, c, rr, 5.0, BlockView.pal(self, &"oops_line"), cell2)
		if _ring_icon != null:
			ring_icons.append(ring_icon_rect(cell2))
	b.draw_into(self)
	for rect: Rect2 in ring_icons:
		draw_texture_rect(_ring_icon, rect, false)


func _note(kind: StringName, cell: Vector2i, rect: Rect2, take: bool) -> void:
	_drawn.append({"kind": kind, "cell": cell, "rect": rect})
	if take:
		_taken.append(rect)


## 그 칸의 실패 · 힌트 고리 반지름
func ring_radius(cell: Vector2i) -> float:
	return maxf(MIN_RING_R, cell_px(cell) * RING_RATIO)


## (0.5.0) 실패 고리 옆 그림의 자리 — 고리 오른쪽 위. 보코가 그 자리에 서 있으면 보코의 오른쪽 옆으로. 지나온 칸의 번호를 덮게 되면 왼쪽 위
func ring_icon_rect(cell: Vector2i) -> Rect2:
	var c: Vector2 = cell_point(cell) as Vector2
	var rr: float = ring_radius(cell)
	var first := Rect2()
	for side: float in [1.0, -1.0]:
		var mid: Vector2 = c + Vector2(side * (rr * 0.6 + RING_ICON * 0.5), -rr * 0.6 - RING_ICON * 0.5)
		for k: Vector3 in _boko:
			if _hits_boko(Rect2(mid - Vector2(RING_ICON, RING_ICON) * 0.5, Vector2(RING_ICON, RING_ICON))):
				mid.x = maxf(mid.x, k.x + k.z + RING_ICON * 0.5) if side > 0.0 else minf(mid.x, k.x - k.z - RING_ICON * 0.5)
		var out := Rect2(mid - Vector2(RING_ICON, RING_ICON) * 0.5, Vector2(RING_ICON, RING_ICON))
		if side > 0.0:
			first = out
		if not _covers_number(out, cell) and Rect2(Vector2.ZERO, size).encloses(out):
			return out
	return first


## 이 사각형이 (cell이 아닌) 지나온 칸의 번호를 덮는가
func _covers_number(r: Rect2, cell: Vector2i) -> bool:
	for item: Dictionary in _path:
		var p: Variant = cell_point(item["cell"] as Vector2i)
		if item["cell"] != cell and p != null and r.grow(-4.0).has_point(p as Vector2):
			return true
	return false


## 점 p(둘레 grow px)가 보코의 그림에 닿는가
func _on_boko(p: Vector2, grow: float) -> bool:
	for k: Vector3 in _boko:
		if p.distance_to(Vector2(k.x, k.y)) < k.z + grow:
			return true
	return false


func _hits_boko(r: Rect2) -> bool:
	for k: Vector3 in _boko:
		if Vector2(k.x, k.y).distance_to(Vector2(k.x, k.y).clamp(r.position, r.end)) < k.z:
			return true
	return false


## (0.5.0) 고리(반지름 r · 두께 width) — 보코와 겹치는 눈금은 뺀 호들로. cell을 주면 그린 점을 적어 둔다(시험)
func _ring(b: CanvasBatch, c: Vector2, r: float, width: float, color: Color, cell: Vector2i = Vector2i(-1, -1)) -> void:
	var points := PackedVector2Array()
	var open: Array[bool] = []
	var all_open: bool = true
	for i: int in range(ARC_STEPS):
		var mid: Vector2 = c + Vector2.from_angle(TAU * (float(i) + 0.5) / float(ARC_STEPS)) * r
		open.append(not _on_boko(mid, width * 0.5))
		all_open = all_open and open[i]
		if open[i]:
			points.append(mid)
	if cell != Vector2i(-1, -1):
		_drawn.append({"kind": &"ring", "cell": cell, "points": points})
	if all_open:
		b.put(CanvasBatch.band(r, 0.0, TAU, 40, width, true), c, color)
		return
	for i: int in range(ARC_STEPS):                    # 열린 눈금이 이어진 만큼을 호 하나로
		if not open[i] or open[(i + ARC_STEPS - 1) % ARC_STEPS]:
			continue
		var n: int = 0
		while open[(i + n) % ARC_STEPS]:
			n += 1
		b.put(CanvasBatch.band(r, TAU * float(i) / float(ARC_STEPS), TAU * float(i + n) / float(ARC_STEPS), n + 1, width, true), c, color)


## (0.5.0) 고리의 3분의 1 넘게 남는 반지름 — 위에서 내려다보는 시점에서는 보코의 몸이 칸을 거의 덮어 제 크기의 고리가 다 끊긴다. 그때만 보코 둘레로 조금 키운다
func _open_radius(c: Vector2, r: float) -> float:
	var out: float = r
	for _i: int in range(5):
		var open: int = 0
		for i: int in range(ARC_STEPS):
			open += 0 if _on_boko(c + Vector2.from_angle(TAU * (float(i) + 0.5) / float(ARC_STEPS)) * out, RING_BAND) else 1
		if open * 3 >= ARC_STEPS:
			return out
		out *= 1.1
	return out


## (0.5.0) 점선 고리 — 보코와 겹치는 토막은 뺀다
func _dashed_ring(b: CanvasBatch, c: Vector2, r: float, width: float, color: Color) -> void:
	if _boko.is_empty():
		b.put(CanvasBatch.dashed(r, 16, 6, width), c, color)
		return
	for i: int in range(0, 16, 2):
		var a0: float = TAU * float(i) / 16.0
		var a1: float = TAU * float(i + 1) / 16.0
		if not _on_boko(c + Vector2.from_angle((a0 + a1) * 0.5) * r, width * 0.5):
			b.put(CanvasBatch.band(r, a0, a1, 6, width, true), c, color)


## (0.5.0) 발자국 번호의 가운데 — 칸 가운데. 보코 · 구슬 · 고리 그림에 막히면 비어 있는 첫 자리(NUMBER_SPOTS). 가까운 자리가 모두 막히면(구름 위 — 구슬이 둘러섰다) 구슬 바깥, 발 바로 아래부터.
## 어디도 없으면 칸 가운데
func _number_spot(center: Vector2, cell: Vector2i, box: Vector2) -> Vector2:
	if _is_free(Rect2(center - box * 0.5, box)):
		return center
	var near: float = ring_radius(cell) + RING_BAND
	for away: float in [near, near + BEAD_R * 1.6]:
		var groups: Array = NUMBER_SPOTS if away == near else [NUMBER_SPOTS[1], NUMBER_SPOTS[0], NUMBER_SPOTS[2], NUMBER_SPOTS[3]]
		for group: Array in groups:
			var best: Vector2 = Vector2.INF
			var most: float = -INF
			for spot: Vector2 in group:
				var at: Vector2 = center + spot.normalized() * away + spot * box * 0.5
				var gap: float = _gap_to_numbers(at, cell)
				if _is_free(Rect2(at - box * 0.5, box)) and gap > most:
					most = gap
					best = at
			if best != Vector2.INF:
				return best
	return center


## 다른 번호 칸의 가운데까지 가장 가까운 거리
func _gap_to_numbers(at: Vector2, cell: Vector2i) -> float:
	var out: float = 1e6
	for item: Dictionary in _path:
		var p: Variant = cell_point(item["cell"] as Vector2i)
		if item["cell"] != cell and p != null:
			out = minf(out, at.distance_to(p as Vector2))
	return out


func _is_free(r: Rect2) -> bool:
	return not _hits_boko(r.grow(1.0)) and not _taken.any(func(t: Rect2) -> bool: return t.intersects(r.grow(1.0)))


## (0.5.0) 구슬 n개의 자리(at에서 본 방향 · 거리): 위에서 시계 방향 한 바퀴(반지름 ring). 하나라도 보코에 닿으면 보코 반대쪽 반원에 시계 방향으로 — 닿지 않을 때까지 조금씩 넓힌다
func bead_layout(at: Vector2, n: int, ring: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var blocked: bool = false
	for j: int in range(n):
		out.append(Vector2.from_angle(-PI * 0.5 + TAU * float(j) / float(n)) * ring)          # 화면 y 아래 = 각 증가
		blocked = blocked or _on_boko(at + out[j], BEAD_R)
	if not blocked:
		return out
	var away := Vector2.ZERO                                              # 보코(원들의 가운데)에서 멀어지는 쪽
	for k: Vector3 in _boko:
		away += at - Vector2(k.x, k.y)
	var mid: float = away.angle() if away.length() > 1.0 else PI * 0.5
	var r: float = maxf(ring, 2.0 * BEAD_R * float(n - 1) / (2.0 * ARC_HALF))
	for _i: int in range(10):
		blocked = false
		for j: int in range(n):
			out[j] = Vector2.from_angle(mid + (0.0 if n == 1 else lerpf(-ARC_HALF, ARC_HALF, float(j) / float(n - 1)))) * r
			blocked = blocked or _on_boko(at + out[j], BEAD_R)
		if not blocked:
			break
		r *= 1.08
	return out


## 박자 구슬·4상태 예고(§6.15) — 모양은 묶음 b에, ⏳ 아이콘은 icons에(묶음 뒤에 그린다)
func _draw_clouds(b: CanvasBatch, icons: Array) -> void:
	if _clouds.is_empty():
		return
	var bead_face: Array = CanvasBatch.disc(7.0)
	var bead_edge: Array = CanvasBatch.band(7.0, 0.0, TAU, 16, 2.0, true)
	var bead_none: Array = CanvasBatch.dashed(7.0, 8, 4, 2.0)
	var bead_now: Array = CanvasBatch.band(10.0, 0.0, TAU, 20, 4.0, true)
	for cm: Dictionary in cloud_marks():
		var cell: Vector2i = cm["cell"]
		var p: Variant = cell_point(cell)
		if p == null:
			continue
		var at: Vector2 = p as Vector2
		var px: float = maxf(32.0, cell_px(cell))
		var half: float = px * 0.42
		var stood: bool = _actor_cell == cell and StringName(cm["state"]) == &"vanishing"
		_drawn_clouds += 1
		match StringName(cm["state"]):
			&"vanishing":
				_dashed_rect(b, Rect2(at - Vector2(half, half), Vector2(half, half) * 2.0), _ink)
				if _hourglass == null:
					_hourglass = load(ICON_DIR + "marker_hourglass.svg") as Texture2D
				if _hourglass != null and not stood:
					icons.append([_hourglass, Rect2(at + Vector2(half * 0.3, -half - 26.0), Vector2(28.0, 28.0))])
			&"gone":
				_dashed_ring(b, at, snappedf(half, 0.5), 5.0, Color(_ink, 0.6))
			&"appearing":
				_ring(b, at, snappedf(half, 0.5), 4.0, _ink)
		var beads: Array = cm["beads"]
		var n: int = beads.size()
		var ring: float = half + 4.0                                        # 칸 안쪽 둘레(이웃 구름 구슬과 겹치지 않게)
		var spots: PackedVector2Array = bead_layout(at, n, ring)
		for j: int in range(n):
			var bd: Dictionary = beads[j]
			var bp: Vector2 = at + spots[j]
			_note(&"bead", cell, Rect2(bp - Vector2(BEAD_R, BEAD_R), Vector2(BEAD_R, BEAD_R) * 2.0), true)
			if bool(bd["solid"]):
				b.put(bead_face, bp, _paper)
				b.put(bead_edge, bp, _ink)
			else:
				b.put(bead_none, bp, _ink)
			if bool(bd["current"]):
				b.put(bead_now, bp, BlockView.pal(self, &"warn_yellow"))
			if bool(bd["next"]):
				var dir: Vector2 = spots[j].normalized()
				var tip: Vector2 = bp + dir * 18.0
				var side: Vector2 = Vector2(-dir.y, dir.x) * 6.0
				b.triangle(tip, tip - dir * 10.0 + side, tip - dir * 10.0 - side, _ink)
		if stood and _hourglass != null:                                     # (P8-H) 보코 발밑의 ⏳ — 구슬 위에(맨 나중에) 동그라미째 그린다
			var fp: Vector2 = at + feet_spot(spots) - Vector2(0.0, bounce_height())
			_note(&"hourglass", cell, Rect2(at + feet_spot(spots) - Vector2(FEET_R, FEET_R), Vector2(FEET_R, FEET_R) * 2.0), true)
			b.put(CanvasBatch.disc(FEET_R, 32, true), fp, _paper)
			b.put(CanvasBatch.band(FEET_R, 0.0, TAU, 32, 3.0, true), fp, _ink)
			icons.append([_hourglass, Rect2(fp - Vector2(14.0, 14.0), Vector2(28.0, 28.0))])


## (P8-H) 발밑 ⏳의 자리(칸 가운데에서): 이웃한 두 구슬의 가운데 가운데 바로 아래에 가장 가까운 것, 구슬 바깥으로(구슬 · ▶를 덮지 않게). 구슬 = bead_layout
static func feet_spot(beads: PackedVector2Array) -> Vector2:
	var best: float = PI * 0.5
	var off: float = INF
	for j: int in range(beads.size()):
		var a: Vector2 = beads[j]
		var z: Vector2 = beads[(j + 1) % beads.size()]
		var gap: float = wrapf(z.angle() - a.angle(), 0.0, TAU) if beads.size() > 1 else TAU
		var mid: float = a.angle() + gap * 0.5
		var d: float = absf(wrapf(mid - PI * 0.5, -PI, PI))
		if d < off - 0.001:
			off = d
			best = mid
	return Vector2.from_angle(best) * ((beads[0].length() if not beads.is_empty() else 0.0) + FEET_R)


## (P8-H — BUG-0103) 목표 칸 반짝: 별빛 고리(잉크 테두리 — 어느 칸 색 위에서도) + 네 귀퉁이의 네 갈래 별
func _draw_goal_cells(b: CanvasBatch) -> void:
	if _goal_cells.is_empty():
		return
	var glow: Color = BlockView.pal(self, &"glow_star")
	var k: float = goal_ring_scale()
	for cell: Vector2i in _goal_cells:
		var p: Variant = cell_point(cell)
		if p == null:
			continue
		var at: Vector2 = p as Vector2
		var r: float = roundf(maxf(MIN_RING_R, cell_px(cell) * RING_RATIO) * k)       # 1 px 단위(틀 캐시가 프레임마다 늘지 않게)
		b.put(CanvasBatch.band(r, 0.0, TAU, 40, 10.0, true), at, _ink)
		b.put(CanvasBatch.band(r, 0.0, TAU, 40, 5.0, true), at, glow)
		for i: int in range(4):
			var a: float = PI * 0.25 + PI * 0.5 * float(i)
			var c: Vector2 = at + Vector2(cos(a), sin(a)) * (r + 12.0)
			_draw_star(b, c, 13.0 * (k if i % 2 == 0 else 2.0 - k), glow)              # 마주 보는 별끼리 번갈아


## (P8-M — BUG-0133) 경고 칸: 타일 윗면을 따라 잉크 띠 위에 노란 띠. 이음매는 동그랗게
func _draw_warning_cells(b: CanvasBatch) -> void:
	for cell: Vector2i in _warn_cells:
		var quad: PackedVector2Array = warning_quad(cell)
		if quad.size() != 4:
			continue
		var mid: Vector2 = (quad[0] + quad[1] + quad[2] + quad[3]) * 0.25
		for i: int in range(4):
			quad[i] = mid + (quad[i] - mid) * _warn_scale
		for band: Array in [[WARN_LINE + 5.0, _ink], [WARN_LINE, BlockView.pal(self, &"warn_yellow")]]:
			b.closed_outline(quad, band[1] as Color, float(band[0]), true)
			for q: Vector2 in quad:
				b.put(CanvasBatch.disc(float(band[0]) * 0.5, 16, true), q, band[1] as Color)


## 네 갈래 별(잉크 테두리)
func _draw_star(b: CanvasBatch, c: Vector2, r: float, fill: Color) -> void:
	var pts := PackedVector2Array()
	for v: int in range(8):
		pts.append(c + Vector2.from_angle(PI * 0.25 * float(v) - PI * 0.5) * (r if v % 2 == 0 else r * 0.36))
	b.closed_outline(pts, _ink, clampf(r * 0.38, 2.0, 5.0), true)
	b.fan(c, pts, fill)


## (P8-M) 연기 = 발밑에서 옆으로 퍼지며 옅어지는 동그란 덩이 · 반짝 = 코인 위로 솟는 별 셋
func _draw_bursts(b: CanvasBatch) -> void:
	for burst: Burst in _bursts:
		var p: Variant = cell_point(burst.cell) if burst.on else null
		if p == null:
			continue
		var px: float = maxf(48.0, cell_px(burst.cell))              # 작은 보드(칸 24 ~ 40 px)에서도 보이는 크기
		var t: float = burst.t
		if burst.kind == &"glint":
			for i: int in range(3):
				var ti: float = clampf(t * 1.4 - 0.2 * float(i), 0.0, 1.0)
				var r: float = px * [0.3, 0.21, 0.21][i] * sin(PI * ti)
				if r > 2.0:
					_draw_star(b, (p as Vector2) + Vector2([0.0, -0.46, 0.48][i], [-0.62, -0.3, -0.36][i] - 0.2 * ti) * px, r, BlockView.pal(self, &"glow_star"))
			continue
		var spread: float = 1.0 - (1.0 - t) * (1.0 - t)
		var alpha: float = 1.0 - t * t
		for i: int in range(PUFFS):
			var a: float = TAU * (float(i) + 0.25) / float(PUFFS)
			var at: Vector2 = (p as Vector2) + Vector2(cos(a), sin(a) * 0.55) * px * (0.22 + 0.34 * spread) - Vector2(0.0, px * 0.16 * spread)
			var pr: float = roundf(px * (0.19 if i % 2 == 0 else 0.14) * (1.0 - 0.3 * t))          # 1 px 단위(틀 캐시)
			b.put(CanvasBatch.band(pr, 0.0, TAU, 24, 3.0, true), at, Color(_ink, alpha * (1.0 if BlockView.is_high_contrast(self) else 0.3)))
			b.put(CanvasBatch.disc(pr, 24, true), at, Color(_paper, alpha * 0.95))


## (P5-I0) 연결 표시: 보내는 칸 → 받는 칸 점선(흰 밑줄 위 잉크 점선) + 받는 쪽 끝 화살촉. 끝은 칸 한 변 × LINK_END_GAP만큼 비운다
func _draw_links(b: CanvasBatch) -> void:
	for l: Dictionary in link_marks():
		var pa: Variant = cell_point(l["from_cell"] as Vector2i)
		var pb: Variant = cell_point(l["to_cell"] as Vector2i)
		if pa == null or pb == null:
			continue
		var a: Vector2 = pa as Vector2
		var e: Vector2 = pb as Vector2
		var length: float = a.distance_to(e)
		if length < 1.0:
			continue
		var dir: Vector2 = (e - a) / length
		var gap_a: float = maxf(12.0, cell_px(l["from_cell"] as Vector2i) * LINK_END_GAP)
		var gap_e: float = maxf(12.0, cell_px(l["to_cell"] as Vector2i) * LINK_END_GAP)
		if length <= gap_a + gap_e + LINK_DASH:
			continue
		var s0: Vector2 = a + dir * gap_a
		var s1: Vector2 = e - dir * gap_e
		var run: float = s0.distance_to(s1)
		var t: float = 0.0
		while t < run:
			var t1: float = minf(run, t + LINK_DASH)
			b.line(s0 + dir * t, s0 + dir * t1, _paper, LINK_W + 4.0, true)
			b.line(s0 + dir * t, s0 + dir * t1, _ink, LINK_W, true)
			t += LINK_DASH * 2.0
		var side: Vector2 = Vector2(-dir.y, dir.x) * 9.0
		b.triangle(s1 + dir * 4.0, s1 - dir * 14.0 + side, s1 - dir * 14.0 - side, _ink)


func _dashed_rect(b: CanvasBatch, r: Rect2, color: Color) -> void:
	var pts: Array[Vector2] = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position]
	for i: int in range(4):
		var a: Vector2 = pts[i]
		var e: Vector2 = pts[i + 1]
		var n: int = 6
		for k: int in range(n):
			if k % 2 == 0 and not _on_boko(a.lerp(e, (float(k) + 0.5) / float(n)), 2.0):
				b.line(a.lerp(e, float(k) / float(n)), a.lerp(e, float(k + 1) / float(n)), color, 3.0, true)
