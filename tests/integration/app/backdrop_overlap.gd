extends RefCounted
## [테스트 도우미 — class_name 없음, preload로 쓴다] 메인 메뉴 3D 배경(섬)과 메뉴 글자·단추가 화면에서 겹치는지 잰다(수정 라운드 F-08).
## 섬 = 배경 씬의 "Island"(MultiMesh 타일 + 받침 MeshInstance3D) AABB 꼭짓점 8개를 배경 카메라로 투영한 사각형(뷰포트 좌표).
## 글자·단추 = 맨 위 화면의 보이는 Label·Button·PanelContainer(로고 상자)의 전역 사각형(같은 뷰포트 좌표). 쓰는 쪽: 셸 시험(headless·창 모드).


## 배경 섬이 화면에 그려지는 사각형(뷰포트 좌표). 배경·카메라·섬이 없으면 빈 Rect2.
static func island_rect(backdrop: Node) -> Rect2:
	if backdrop == null:
		return Rect2()
	var cam: Camera3D = backdrop.get_node_or_null(^"Camera") as Camera3D
	var island: VisualInstance3D = backdrop.find_child("Island", true, false) as VisualInstance3D
	if cam == null or island == null:
		return Rect2()
	var parts: Array[VisualInstance3D] = [island]
	for c: Node in island.get_children():
		if c is VisualInstance3D:
			parts.append(c as VisualInstance3D)
	var out := Rect2()
	var first := true
	for v: VisualInstance3D in parts:
		var box: AABB = v.get_aabb()
		for k: int in range(8):
			var p: Vector3 = v.global_transform * box.get_endpoint(k)
			var s: Vector2 = cam.unproject_position(p)
			if first:
				out = Rect2(s, Vector2.ZERO)
				first = false
			else:
				out = out.expand(s)
	return out


## 화면의 보이는 글자·단추·로고 상자 사각형 {name: Rect2}
static func text_rects(screen: Node) -> Dictionary:
	var out: Dictionary = {}
	_collect(screen, out)
	return out


static func _collect(n: Node, out: Dictionary) -> void:
	if n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
		return
	if n is Label or n is Button or (n is PanelContainer and n.name == "Logo"):
		var c: Control = n as Control
		if not (c is Label and (c as Label).text.is_empty()):
			out[String(n.name)] = c.get_global_rect()
	for ch: Node in n.get_children():
		_collect(ch, out)


## 겹침 목록("이름 rect ∩ island rect"). 글자 사각형은 1 px 줄여서 잰다(맞닿음은 겹침 아님).
static func overlaps(backdrop: Node, screen: Node, where: String) -> Array[String]:
	var isl: Rect2 = island_rect(backdrop)
	var out: Array[String] = []
	if isl.size == Vector2.ZERO:
		out.append("%s: no island/camera in the backdrop" % where)
		return out
	var rects: Dictionary = text_rects(screen)
	for name: String in rects.keys():
		var r: Rect2 = (rects[name] as Rect2).grow(-1.0)
		if r.intersects(isl):
			out.append("%s: %s %s overlaps island %s" % [where, name, r, isl])
	return out
