class_name PropCollision
extends RefCounted
## 보이는 절차 메시에서 충돌 모양 수치를 계산한다(Phase 2 수정 라운드 A-04 — "보이는 것 = 지나갈 수 없는 것", GAME_DESIGN §4.1.2 충돌 행).
## 플랫 셰이딩 로우폴리라 면은 꼭짓점 사이 평면이다 → 꼭짓점의 볼록 껍질·(변을 높이에서 자른 점까지 넣은) 최대 수평 반경이 보이는 모양을 덮는다.
##   · 볼록 껍질(바위처럼 땅에서 솟은 덩어리) — hull_points → ConvexPolygonShape3D
##   · 세로 원기둥(나무처럼 위가 넓은 것, 도는 것 — NPC) — footprint_radius → CylinderShape3D(도는 몸이 모서리로 밀지 않는다)
## 수치만 낸다 — 노드를 만들지 않는다(놓는 쪽이 층·이름을 정한다).

const SNAP: float = 0.001       # 중복 꼭짓점 합치기(플랫 셰이딩 — 면마다 꼭짓점이 따로)


## 메시 꼭짓점(xform 적용, 중복 제거) — ConvexPolygonShape3D.points에 그대로(엔진이 볼록 껍질을 만든다)
static func hull_points(mesh: Mesh, xform: Transform3D) -> PackedVector3Array:
	var seen: Dictionary = {}
	var out := PackedVector3Array()
	if mesh == null:
		return out
	for s: int in range(mesh.get_surface_count()):
		var verts: PackedVector3Array = mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
		for v: Vector3 in verts:
			var w: Vector3 = xform * v
			var key: Vector3 = w.snapped(Vector3.ONE * SNAP)
			if seen.has(key):
				continue
			seen[key] = true
			out.append(w)
	return out


## xform 원점을 지나는 세로축에서 보이는 면까지 가장 먼 수평 거리 — 높이(xform 원점 기준) y_from~y_to 안 꼭짓점 + 삼각형 변이 y_to·y_from을
## 가로지르는 점(꼭짓점이 그 높이 밖이어도 면이 그 높이 안으로 들어오는 부분 — 소나무 아랫가지 원뿔 등)
static func footprint_radius(mesh: Mesh, xform: Transform3D, y_from: float, y_to: float) -> float:
	return _radius_about(mesh, xform, xform.origin, y_from, y_to)


## center를 지나는 세로축 기준(높이도 center 기준)
static func _radius_about(mesh: Mesh, xform: Transform3D, center: Vector3, y_from: float, y_to: float) -> float:
	var r: float = 0.0
	if mesh == null:
		return r
	var o: Vector3 = center
	for s: int in range(mesh.get_surface_count()):
		var arrays: Array = mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var w := PackedVector3Array()
		w.resize(verts.size())
		for i: int in range(verts.size()):
			w[i] = xform * verts[i] - o
		for p: Vector3 in w:
			if p.y >= y_from and p.y <= y_to:
				r = maxf(r, Vector2(p.x, p.z).length())
		var tri_count: int = (idx.size() if not idx.is_empty() else w.size()) / 3
		for t: int in range(tri_count):
			for e: int in range(3):
				var a: Vector3 = w[idx[t * 3 + e]] if not idx.is_empty() else w[t * 3 + e]
				var b: Vector3 = w[idx[t * 3 + (e + 1) % 3]] if not idx.is_empty() else w[t * 3 + (e + 1) % 3]
				for cut: float in [y_from, y_to]:
					if (a.y - cut) * (b.y - cut) < 0.0:
						var k: float = (cut - a.y) / (b.y - a.y)
						var c: Vector3 = a.lerp(b, k)
						r = maxf(r, Vector2(c.x, c.z).length())
	return r


## 노드 아래 보이는 MeshInstance3D들(숨김·skip_group 제외)의 footprint_radius 최댓값 — 기준 = frame의 원점·세로축(frame 공간 높이 y_from~y_to).
## 트리 밖이어도 된다(변환은 부모를 따라 frame까지 곱한다). 리그 쉬는 자세의 몸·팔·다리·장식(효과 노드는 평소 숨김 — 빠진다)
static func meshes_footprint_radius(root: Node3D, frame: Node3D, y_from: float, y_to: float, skip_group: StringName = &"") -> float:
	var r: float = 0.0
	for n: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or (skip_group != &"" and mi.is_in_group(skip_group)):
			continue
		var xf := Transform3D.IDENTITY
		var shown: bool = true
		var cur: Node = mi
		while cur != null and cur != frame:
			var n3 := cur as Node3D
			if n3 != null:
				shown = shown and n3.visible
				xf = n3.transform * xf
			cur = cur.get_parent()
		if not shown or cur != frame:
			continue
		r = maxf(r, _radius_about(mi.mesh, xf, Vector3.ZERO, y_from, y_to))
	return r
