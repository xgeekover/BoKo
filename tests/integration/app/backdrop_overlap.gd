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


## (P8-G — BUG-0104) 3D 배경에 선 대표 캐릭터 리그(없으면 null) — 구현 클래스를 모른 채 CharacterRig로 찾는다
static func find_rig(content: Node) -> CharacterRig:
	if content == null:
		return null
	for n: Node in content.find_children("*", "Node3D", true, false):
		if n is CharacterRig:
			return n as CharacterRig
	return null


## (P8-G) 리그가 화면에 그려지는 사각형(뷰포트 좌표) — 보이는 메시 AABB 꼭짓점 투영(발밑 그림자는 뺀다). 카메라 뒤 · 안 보이면 빈 Rect2
static func rig_rect(rig: CharacterRig) -> Rect2:
	var out := Rect2()
	if rig == null or not rig.is_visible_in_tree():
		return out
	var cam: Camera3D = rig.get_viewport().get_camera_3d()
	if cam == null:
		return out
	var first := true
	for n: Node in rig.find_children("*", "MeshInstance3D", true, false):
		var m := n as MeshInstance3D
		if not m.is_visible_in_tree() or m.is_in_group(QualityPresets.BLOB_SHADOW_GROUP):
			continue
		for k: int in range(8):
			var p: Vector3 = m.global_transform * m.get_aabb().get_endpoint(k)
			if cam.is_position_behind(p):
				return Rect2()
			var s: Vector2 = cam.unproject_position(p)
			out = Rect2(s, Vector2.ZERO) if first else out.expand(s)
			first = false
	return out


## (P8-G) 대표 캐릭터가 화면 안에 다 보이고, 크기가 화면 높이의 min_share 이상이며, 화면의 글자 · 단추 · 카드에 가리지 않는가 → 문제 줄
static func rig_problems(content: Node, screen: Node, where: String, min_share: float) -> Array[String]:
	var out: Array[String] = []
	var rig: CharacterRig = find_rig(content)
	if rig == null:
		out.append("%s: no Boko rig in the 3D backdrop" % where)
		return out
	var r: Rect2 = rig_rect(rig)
	var view: Rect2 = rig.get_viewport().get_visible_rect()
	if not r.has_area() or not view.encloses(r):
		out.append("%s: Boko %s is not inside the view %s" % [where, r, view])
	if r.size.y < view.size.y * min_share:
		out.append("%s: Boko is only %.0f px tall (view %.0f, needs %.0f%%)" % [where, r.size.y, view.size.y, min_share * 100.0])
	var ui: Dictionary = {}
	_collect_solid(screen, ui)
	for path: String in ui.keys():
		if (ui[path] as Rect2).grow(-1.0).intersects(r):
			out.append("%s: %s %s covers Boko %s" % [where, path, ui[path], r])
	return out


## 그려지는 컨트롤(글 있는 Label · 단추 · 판 · 그림)의 사각형 {경로: Rect2}
static func _collect_solid(n: Node, out: Dictionary) -> void:
	if n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
		return
	if n is Button or n is PanelContainer or n is TextureRect or (n is Label and not (n as Label).text.is_empty()):
		out[String(n.name) + "#" + str(out.size())] = (n as Control).get_global_rect()
	for ch: Node in n.get_children():
		_collect_solid(ch, out)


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
