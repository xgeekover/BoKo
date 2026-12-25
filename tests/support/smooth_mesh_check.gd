extends RefCounted
## (그림 다듬기 — D-193) 매끈한 메시 검사 도우미(캐릭터 · 꾸미기 시험이 함께 쓴다): 플랫 셰이딩 시험을 대신한다.
## wrong_normals = 길이가 1이 아니거나, 삼각형 앞면(Godot — 시계 방향)과 반대로 누운 법선 · 넓이 없는 삼각형 수 → 0이어야 그늘이 뒤집히지 않는다.
## smooth_share = 꼭짓점 법선이 서로 다른(= 이웃 면과 섞인) 삼각형 비율.


static func wrong_normals(arrays: Array) -> int:
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var bad: int = 0
	for i: int in range(0, v.size(), 3):
		var out: Vector3 = (v[i + 2] - v[i]).cross(v[i + 1] - v[i])            # 앞면 쪽
		var blend: Vector3 = n[i] + n[i + 1] + n[i + 2]
		var unit: bool = absf(n[i].length() - 1.0) < 0.02 and absf(n[i + 1].length() - 1.0) < 0.02 and absf(n[i + 2].length() - 1.0) < 0.02
		if not unit or out.length_squared() < 1e-18 or out.dot(blend) <= 0.0:
			bad += 1
	return bad


static func smooth_share(arrays: Array) -> float:
	var n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var smooth: int = 0
	for i: int in range(0, n.size(), 3):
		if not (n[i].is_equal_approx(n[i + 1]) and n[i].is_equal_approx(n[i + 2])):
			smooth += 1
	return float(smooth) / maxf(1.0, n.size() / 3.0)
