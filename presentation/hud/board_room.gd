class_name BoardRoom
extends RefCounted
## 보드 그림 비키기(D-193 검토 — UI_UX_SPEC §6.8 · §6.10): 힌트 카드나 실패 패널이 떠 있는 동안 보드 카메라의 그림을 **옮기고(위아래) 필요하면 조금 줄여**
## 판이 가리지 않은 자리에 다 보이게 한다. 카드가 말하는 칸(보석 · 스위치 · 다리 · 깃발 · 보코)이 그 카드에 가려지던 것을 고친다.
## 카메라의 자리 · 방향(CameraController의 맞춤)은 건드리지 않는다 — Camera3D의 그림 밀기(v_offset)와 화각만 쓴다. 칸 표시(OverlayMarks)는 같은 카메라로 투영하므로
## 저절로 따라온다. 언제 부르고 언제 되돌리는지는 BoardOverlay(카드가 뜨고 닫힐 때만 — 실행 중에는 스스로 움직이지 않는다).
## 값 = Vector2(배율 ≤ 1, 아래로 옮기는 px — 판 가운데 깊이에서). NONE = 그대로.

const NONE: Vector2 = Vector2(1.0, 0.0)
const SEC: float = 0.22                   # 비키고 돌아오는 시간(움직임 줄이기 = 바로)
const ALL_MIN: float = 0.74               # 판 전체를 담을 때 줄이는 한도 — 더 줄여야 하면 중요한 칸만 담는다
const KEY_MIN: float = 0.58
const STEP: float = 0.02
const GAP: float = 10.0                   # 카드와 칸 사이
const EDGE: float = 8.0                   # 보드 액자와 칸 사이
const FOOT: float = 20.0                  # 액자 아래쪽 — 타일의 옆면이 조금은 보이게
const TALL: float = 1.15                  # 칸 위에 선 것의 키(m — 보코 · 친구 · 보석의 손 표지 · 깃발)

var points: Array[Vector3] = []           # 그대로 그릴 때의 자리(x, y px)와 카메라 앞 거리(z)
var key_points: Array[Vector3] = []       #   그 가운데 중요한 칸
var _depth: float = 1.0                   # 판 가운데 깊이(점들의 평균)


## 지금 판의 점들을 모은다. cells = 중요한 칸(목표 · 힌트 별빛 · 지나온 길 …) — 엔티티와 깃발 · 보코 칸은 스스로 더한다
func read(stage: PuzzleStage, frame: Vector2, cells: Array[Vector2i]) -> void:
	points.clear()
	key_points.clear()
	var cam: CameraController = stage.get_camera_rig()
	var presenter: BoardPresenter = stage.get_presenter()
	var view: BoardView = presenter.get_board_view()
	var from_view: Transform3D = (cam.get_parent() as Node3D).global_transform.affine_inverse() * view.global_transform
	var xform: Transform3D = cam.get_board_xform()
	var put := func(at: Vector3, important: bool) -> void:
		var n: Vector3 = cam.board_ndc(from_view * at, xform)
		if n.z <= 0.0:
			return
		var p := Vector3((n.x + 1.0) * 0.5 * frame.x, (1.0 - n.y) * 0.5 * frame.y, n.z)
		points.append(p)
		if important:
			key_points.append(p)
	var tall: Dictionary = {}                          # 위에 선 것이 있는 칸
	var marked: Dictionary = {}
	for c: Vector2i in cells:
		marked[c] = true
	for n: Node in presenter.find_children("Entity_*", "", true, false):
		var e: EntityView = n as EntityView
		if e != null and not e.fog_hidden:
			tall[e.cell] = true
	for g: Vector2i in view.get_goal_cells():
		if not presenter.is_cell_fogged(g):
			tall[g] = true
	var half: float = BoardView.CELL_SIZE * 0.5
	var size: Vector2i = view.get_board_size()
	for z: int in range(size.y):
		for x: int in range(size.x):
			var cell := Vector2i(x, z)
			var key: bool = tall.has(cell) or marked.has(cell)
			var tile: StringName = view.get_tile(cell)
			if tile == BoardView.VOID_TILE and not key:
				continue
			var top: Vector3 = view.cell_top(cell) + (Vector3.UP * LowPolyPuzzle.WALL_RISE if tile == &"wall" else Vector3.ZERO)
			for off: Vector3 in [Vector3(-half, 0.0, -half), Vector3(half, 0.0, -half), Vector3(half, 0.0, half), Vector3(-half, 0.0, half)]:
				put.call(top + off, key)
			if key:
				put.call(top + Vector3.UP * TALL, true)
	_depth = 1.0
	if not points.is_empty():
		_depth = 0.0
		for p: Vector3 in points:
			_depth += p.z / float(points.size())


## 덮는 사각형들(blocks — 카드 · 패널, corner — 카메라 단추 줄: 중요한 칸만 비킨다)을 비켜 판을 담는 가장 작은 움직임.
## most = 이 배율부터 본다(1 = 되도록 줄이지 않는다)
func solve(frame: Vector2, blocks: Array[Rect2], corner: Rect2, most: float = 1.0) -> Vector2:
	if points.is_empty() or blocks.is_empty():
		return NONE
	var s: float = most
	while s >= KEY_MIN - 0.001:
		var span: Vector2 = _span(key_points, frame, blocks + [corner], s)
		if s >= ALL_MIN - 0.001:
			var all: Vector2 = _span(points, frame, blocks, s)
			span = Vector2(maxf(span.x, all.x), minf(span.y, all.y))
		if span.x <= span.y:
			return Vector2(s, clampf(0.0, span.x, span.y))
		s -= STEP
	var last: Vector2 = _span(key_points, frame, blocks, KEY_MIN)      # 다 담을 수 없다 — 가운데로(위아래로 똑같이 걸친다)
	return Vector2(KEY_MIN, (last.x + last.y) * 0.5) if last.x > -INF and last.y < INF else Vector2(KEY_MIN, 0.0)


## 배율 s에서 pts가 모두 보이는 옮김의 범위 [최소, 최대](px, 판 가운데 깊이 기준 — 가까운 칸은 더 많이 움직인다)
func _span(pts: Array[Vector3], frame: Vector2, blocks: Array, s: float) -> Vector2:
	var out := Vector2(-INF, INF)
	var c: Vector2 = frame * 0.5
	for p: Vector3 in pts:
		var x: float = c.x + (p.x - c.x) * s
		var y: float = c.y + (p.y - c.y) * s
		var top: float = EDGE
		var low: float = frame.y - FOOT
		for b: Rect2 in blocks:
			if x < b.position.x - GAP or x > b.end.x + GAP or not b.has_area():
				continue
			if b.get_center().y < c.y:
				top = maxf(top, b.end.y + GAP)
			else:
				low = minf(low, b.position.y - GAP)
		var k: float = _depth / p.z
		out.x = maxf(out.x, (top - y) / k)
		out.y = minf(out.y, (low - y) / k)
	return out


## 카메라에 v(배율 · 옮김)를 건다 — 바탕 화각은 언제나 지금 시점(프리셋)의 것
func apply(rig: CameraController, v: Vector2, frame_h: float) -> void:
	var cam: Camera3D = rig.get_camera()
	var half: float = tan(deg_to_rad(float((CameraTuning.BOARD_PRESETS[rig.get_board_preset()] as Array)[2])) * 0.5) / maxf(v.x, 0.1)
	cam.fov = rad_to_deg(2.0 * atan(half))
	cam.v_offset = 2.0 * v.y / maxf(frame_h, 1.0) * _depth * half
