class_name PropScatter
extends RefCounted
## 반복 소품을 MultiMesh로 그리기(PERFORMANCE_PLAN §5.6 — Compatibility는 자동 배칭이 없다, 실측 draw call 1,176 → 32).
## MM-1 같은 메시+재질 반복 → MultiMesh · MM-4 공간 덩어리(기본 16 m × 16 m)마다 따로(덩어리 단위 절두체 컬링)
## MM-5 색만 다른 인스턴스는 재질 복제 없이 인스턴스 색 · MM-6 재질 하나 공유 · MM-7 먼 소품은 visibility_range_end.
## placement = {"generator": StringName, "variant": int(선택, 0), "transform": Transform3D, "color": Color(선택 — 곱하는 색),
##   "size": float(선택 — 크기 인수, ProceduralAssetLibrary.SIZED 생성기만. P4-W 허브 props)}

const DEFAULT_CHUNK: float = 16.0
const ONE_CHUNK: float = 0.0          # 나누지 않음 — 적은 물건(나눠도 늘 몇 덩어리가 보여 부름만 는다)


## placements → Node3D(자식 = MultiMeshInstance3D, 이름 "MM_<생성기>_v<variant>_<cx>_<cz>"). 모르는 생성기는 건너뛴다
static func build(library: ProceduralAssetLibrary, placements: Array[Dictionary], chunk_size: float = DEFAULT_CHUNK,
		visibility_end: float = 0.0) -> Node3D:
	var root := Node3D.new()
	root.name = "PropScatter"
	var groups: Dictionary = {}   # "gen|variant|cx|cz" → Array[Dictionary]
	for pl: Dictionary in placements:
		var gen: StringName = StringName(String(pl.get("generator", "")))
		if not library.has_mesh(gen):
			continue
		var variant: int = int(pl.get("variant", 0))
		var size: float = ProceduralAssetLibrary.clamp_size(gen, float(pl.get("size", 0.0)))
		var xf: Transform3D = pl.get("transform", Transform3D.IDENTITY)
		var cx: int = floori(xf.origin.x / chunk_size) if chunk_size > 0.0 else 0
		var cz: int = floori(xf.origin.z / chunk_size) if chunk_size > 0.0 else 0
		var gk: String = "%s|%d|%d|%d|%s" % [gen, variant, cx, cz, str(size)]
		if not groups.has(gk):
			groups[gk] = []
		(groups[gk] as Array).append(pl)
	var keys: Array = groups.keys()
	keys.sort()
	for gk: String in keys:
		var parts: PackedStringArray = gk.split("|")
		var items: Array = groups[gk]
		var gen2: StringName = StringName(parts[0])
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var colored: bool = false
		for it: Dictionary in items:
			if it.has("color"):
				colored = true
		mm.use_colors = colored
		mm.mesh = library.build_mesh_sized(gen2, int(parts[1]), float(parts[4]))
		mm.instance_count = items.size()
		for i: int in range(items.size()):
			var it2: Dictionary = items[i]
			mm.set_instance_transform(i, it2.get("transform", Transform3D.IDENTITY))
			if colored:
				mm.set_instance_color(i, LowPolyPalette.to_color(it2.get("color", null), Color.WHITE))
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "MM_%s_v%s_%s_%s" % [parts[0], parts[1], parts[2], parts[3]]
		if float(parts[4]) > 0.0:
			mmi.name = "%s_s%s" % [mmi.name, parts[4].replace(".", "p")]
		mmi.multimesh = mm
		if visibility_end > 0.0:
			mmi.visibility_range_end = visibility_end
		root.add_child(mmi)
	return root


## (D-193 — PERFORMANCE_PLAN §5.1 draw call 한도) placements를 **메시 하나로 굳힌다** — 모양이 여럿이라 MultiMesh로 묶이지 않는, 혼자 움직이지 않는 먼 꾸밈(곁섬과 그 위 나무).
## 재질마다 표면 하나. also = 함께 굳힐 메시 [{"mesh": Mesh, "spots": Array[Transform3D]}]. 배율은 세 축이 같아야 한다(법선). 정점이 늘 뿐 부름은 하나다
static func fuse(library: ProceduralAssetLibrary, placements: Array[Dictionary], also: Array[Dictionary] = []) -> MeshInstance3D:
	var parts: Array[Dictionary] = also.duplicate()
	for pl: Dictionary in placements:
		var gen: StringName = StringName(String(pl.get("generator", "")))
		if library.has_mesh(gen):
			parts.append({"mesh": library.build_mesh_sized(gen, int(pl.get("variant", 0)), ProceduralAssetLibrary.clamp_size(gen, float(pl.get("size", 0.0)))),
					"spots": [pl.get("transform", Transform3D.IDENTITY)] as Array[Transform3D]})
	var by_material: Dictionary = {}                     # Material → [정점, 법선, 색]
	for part: Dictionary in parts:
		var mesh: Mesh = part["mesh"]
		for s: int in range(mesh.get_surface_count()):
			var arrays: Array = mesh.surface_get_arrays(s)
			var mat: Material = mesh.surface_get_material(s)
			if not by_material.has(mat):
				by_material[mat] = [PackedVector3Array(), PackedVector3Array(), PackedColorArray()]
			var out: Array = by_material[mat]
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			var at: PackedVector3Array = out[0]
			var facing: PackedVector3Array = out[1]
			var paint: PackedColorArray = out[2]
			for xf: Transform3D in (part["spots"] as Array[Transform3D]):
				at.append_array(xf * verts)
				facing.append_array(Transform3D(xf.basis.orthonormalized(), Vector3.ZERO) * normals)
				paint.append_array(colors)
			by_material[mat] = [at, facing, paint]
	var mesh_out := ArrayMesh.new()
	for mat2: Material in by_material:
		var packed: Array = by_material[mat2]
		var surface: Array = []
		surface.resize(Mesh.ARRAY_MAX)
		surface[Mesh.ARRAY_VERTEX] = packed[0]
		surface[Mesh.ARRAY_NORMAL] = packed[1]
		surface[Mesh.ARRAY_COLOR] = packed[2]
		mesh_out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
		mesh_out.surface_set_material(mesh_out.get_surface_count() - 1, mat2)
	var node := MeshInstance3D.new()
	node.name = "Fused"
	node.mesh = mesh_out
	return node


## 결정적 흩뿌리기: 반지름 radius 원 안에 생성기별 개수 counts({생성기: 개수})를 놓는다.
## keep_clear = 비워 둘 원들(Vector3(x, z, 반지름) — 착륙 광장·NPC 자리·길). 같은 seed_value = 같은 배치
static func scatter_disc(counts: Dictionary, radius: float, seed_value: int, keep_clear: Array[Vector3] = [],
		variants: int = 3) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var out: Array[Dictionary] = []
	var gens: Array = counts.keys()
	gens.sort()
	for g: Variant in gens:
		var gen: StringName = StringName(String(g))
		var n: int = int(counts[g])
		var placed: int = 0
		var tries: int = 0
		while placed < n and tries < n * 30:
			tries += 1
			var r: float = radius * sqrt(rng.randf())
			var a: float = rng.randf() * TAU
			var p := Vector3(cos(a) * r, 0.0, sin(a) * r)
			var blocked: bool = false
			for c: Vector3 in keep_clear:
				if Vector2(p.x - c.x, p.z - c.y).length() < c.z:
					blocked = true
					break
			if blocked:
				continue
			var s: float = rng.randf_range(0.8, 1.25)
			var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s))
			out.append({"generator": gen, "variant": rng.randi_range(0, maxi(variants - 1, 0)), "transform": Transform3D(basis, p)})
			placed += 1
	return out


## 노드 아래 MultiMeshInstance3D·MeshInstance3D의 삼각형 합(인스턴스 수 곱함) — 측정·테스트 보조
static func count_triangles(root: Node) -> int:
	var total: int = 0
	for c: Node in root.get_children():
		if c is MultiMeshInstance3D:
			var mm: MultiMesh = (c as MultiMeshInstance3D).multimesh
			if mm != null:
				total += LowPolyMeshBuilder.count_triangles(mm.mesh) * mm.instance_count
		elif c is MeshInstance3D:
			total += LowPolyMeshBuilder.count_triangles((c as MeshInstance3D).mesh)
		total += count_triangles(c)
	return total
