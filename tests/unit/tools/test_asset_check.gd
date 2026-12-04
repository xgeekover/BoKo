extends GdUnitTestSuite
## PB — 자산 정적 검사기 `tools/development/asset_check.gd`(TEST_PLAN §3.13 PB-T02, PERFORMANCE_PLAN §5.3 TX-1~3·§5.2).
## **실물만**(대역 없음): 검사 본체 run()을 견본·실제 프로젝트에 같은 프로세스에서 돌리고, C4와 같은 CLI를 하위 프로세스로 한 번 돌린다.
## 견본 `tests/fixtures/asset_check/{bad,ok}/`(.gdignore — 그림의 `.import`는 손으로 쓴 가져오기 설정, 엔진이 가져오지 않는다).

const AssetCheck = preload("res://tools/development/asset_check.gd")
const FIX := "res://tests/fixtures/asset_check/"


func _lines(report: Dictionary, kind: String, prefix: String) -> Array:
	var out: Array = []
	for v: Dictionary in report[kind]:
		out.append(AssetCheck.format_line(prefix, v))
	out.sort()
	return out


func _expected(path: String) -> Array:
	var out: Array = []
	for l: String in FileAccess.get_file_as_string(path).split("\n"):
		if not l.strip_edges().is_empty():
			out.append(l)
	out.sort()
	return out


func _info(report: Dictionary, rel: String) -> Dictionary:
	for t: Dictionary in report["texture_info"]:
		if String(t["file"]) == rel:
			return t
	return {}


## @test-id PB-T02
func test_texture_sizes_within_budget() -> void:
	# ① 위반 견본: 기대 목록과 정확히 같다 — TX-1(512 초과·밉맵 없음·VRAM 압축 아님) · TX-2(1024/아틀라스 2048 초과·무손실 아님·SVG 배율)
	#    · TX-3(썸네일 512×288 초과) · .import 없음 · 풀 수 없는 그림 · 프로젝트 ETC2/ASTC 끔 · 메시 상한(§5.2 — glTF·GLB·OBJ·ArrayMesh)
	#    / 대상 밖: .gdignore 폴더·tools/ / fbx·바이너리 .res·.scn은 경고만(머리 주석과 같게 — 수정 라운드 B-07)
	var bad := AssetCheck.run(FIX + "bad/")
	assert_array(_lines(bad, "violations", "ASSET_VIOLATION")).is_equal(_expected(FIX + "expected_bad.txt"))
	assert_array(_lines(bad, "warnings", "ASSET_WARNING")).is_equal([
			"ASSET_WARNING assets/models/legacy_rock.fbx MESH_NOT_PARSED fbx is not parsed by asset_check (budget not checked)",
			"ASSET_WARNING assets/models/rock_baked.res MESH_NOT_PARSED res is not parsed by asset_check (budget not checked)",
			"ASSET_WARNING modules/demo_isle/scenes/hub_baked.scn MESH_NOT_PARSED scn is not parsed by asset_check (budget not checked)"])
	assert_int(int(bad["textures"])).is_equal(8)
	assert_dict(_info(bad, "assets/materials/big_albedo.png")).is_equal({"file": "assets/materials/big_albedo.png", "category": "3d",
			"width": 1024, "height": 1024})
	assert_str(String(_info(bad, "assets/ui/icons/blocks/move_forward.svg")["category"])).is_equal("ui")
	assert_str(String(_info(bad, "modules/demo_isle/assets/ui/thumbnail.png")["category"])).is_equal("thumbnail")
	# ② 통과 견본: 상한 안·size_limit 반영(1024 → 512)·SVG 배율 2.0(64 → 128)·아틀라스 2048·썸네일 512×288(작은 썸네일은 경고만)
	var ok := AssetCheck.run(FIX + "ok/")
	assert_array(_lines(ok, "violations", "ASSET_VIOLATION")).override_failure_message(str(_lines(ok, "violations", "V"))).is_empty()
	assert_array(_lines(ok, "warnings", "ASSET_WARNING")).is_equal(
			["ASSET_WARNING modules/demo_isle/assets/ui/thumbnail_small.png THUMBNAIL_SIZE 256x144, recommended 512x288"])
	assert_int(int(_info(ok, "assets/materials/big_but_limited.png")["width"])).is_equal(512)
	assert_int(int(_info(ok, "assets/ui/icons/blocks/move_forward.svg")["width"])).is_equal(128)
	assert_int(int(ok["textures"])).is_equal(7)
	# ③ 실제 프로젝트 위반 0(Core 자산·모듈·벤치 — 지금은 텍스처 0개여도 뿌리 project.godot 검사는 돈다)
	var real := AssetCheck.run("res://")
	assert_array(_lines(real, "violations", "ASSET_VIOLATION")).override_failure_message(
			"\n".join(PackedStringArray(_lines(real, "violations", "ASSET_VIOLATION")))).is_empty()
	assert_int(int(real["files"])).is_greater(0)
	# ④ CLI(C4와 같은 실행): 표식 줄 한 번 + 종료 코드
	var cli := SubprocessRunner.run(PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", SubprocessRunner.repo_root(),
			"--script", "res://tools/development/asset_check.gd", "--", "--root", FIX + "bad/"]), 120)
	var out := String(cli["output"])
	assert_int(int(cli["exit"])).override_failure_message(out).is_equal(1)
	assert_str(out).contains("ASSET_CHECK RESULT: FAIL violations=17 files=16 textures=8 meshes=5 warnings=3")
	assert_int(out.count("ASSET_CHECK RESULT:")).is_equal(1)
	assert_str(out).not_contains("ERROR:")   # 깨진 그림은 디코더에 넘기기 전에 거른다
	var cli_ok := SubprocessRunner.run(PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", SubprocessRunner.repo_root(),
			"--script", "res://tools/development/asset_check.gd", "--", "--root", FIX + "ok/"]), 120)
	assert_int(int(cli_ok["exit"])).override_failure_message(String(cli_ok["output"])).is_equal(0)
	assert_str(String(cli_ok["output"])).contains("ASSET_CHECK RESULT: PASS violations=0")
	assert_str(String(cli_ok["output"])).not_contains("ERROR:")   # 예상 밖 엔진 ERROR 줄(DT-12)


# 메시 분류·삼각형 세기(계획 표 밖 — §5.2 표 옮김 확인, ID 없음)
func test_imported_mesh_triangle_budgets() -> void:
	assert_array(AssetCheck.mesh_budget("assets/characters/boko/boko_body.glb")).is_equal(["boko", 3000])
	assert_array(AssetCheck.mesh_budget("modules/x/assets/cosmetics/boko_hat.glb")).is_equal(["cosmetic", 600])
	assert_array(AssetCheck.mesh_budget("modules/x/assets/models/npc_poppy.glb")).is_equal(["npc", 2000])
	assert_array(AssetCheck.mesh_budget("modules/x/assets/models/trees.glb")).is_equal(["prop_tree", 300])
	assert_array(AssetCheck.mesh_budget("modules/x/assets/models/rock-big.obj")).is_equal(["prop_rock", 150])
	assert_array(AssetCheck.mesh_budget("modules/x/assets/models/flower_bed.glb")).is_equal(["prop_grass", 50])
	assert_array(AssetCheck.mesh_budget("modules/x/assets/models/fence.glb")).is_equal(["prop_fence", 80])
	assert_array(AssetCheck.mesh_budget("modules/x/assets/models/house_a.glb")).is_equal(["prop_building", 2500])
	assert_array(AssetCheck.mesh_budget("modules/x/assets/models/world_map_isle.glb")).is_equal(["world_map_island", 8000])
	assert_array(AssetCheck.mesh_budget("modules/x/assets/models/island_terrain.glb")).is_equal(["hub_terrain", 40000])
	assert_array(AssetCheck.mesh_budget("modules/x/assets/models/board_tile_grass.glb")).is_equal(["board_tile", 60])
	assert_array(AssetCheck.mesh_budget("modules/x/assets/models/door_red.glb")).is_equal(["entity_large", 800])
	assert_array(AssetCheck.mesh_budget("modules/x/assets/models/entity_gem.glb")).is_equal(["entity", 400])
	assert_array(AssetCheck.mesh_budget("modules/x/assets/models/statue.glb")).is_equal(["unclassified", 2500])
	# 낱말 경계: "textile"은 tile이 아니다
	assert_array(AssetCheck.mesh_budget("modules/x/assets/models/textile.glb")).is_equal(["unclassified", 2500])
	# glTF: 인덱스 있음(count/3) · 인덱스 없음(POSITION) · 띠(n−2) · 선(0) · 깨짐(-1)
	var doc := {"accessors": [{"count": 36}, {"count": 24}, {"count": 10}, {"count": 8}],
			"meshes": [{"primitives": [{"attributes": {"POSITION": 1}, "indices": 0}]}, {"primitives": [{"attributes": {"POSITION": 1}}]},
					{"primitives": [{"attributes": {"POSITION": 2}, "mode": 5}]}, {"primitives": [{"attributes": {"POSITION": 3}, "mode": 1}]}]}
	assert_int(AssetCheck.gltf_triangles(JSON.stringify(doc))).is_equal(12 + 8 + 8 + 0)
	assert_int(AssetCheck.gltf_triangles("not json")).is_equal(-1)
	assert_int(AssetCheck.gltf_triangles(JSON.stringify({"meshes": [{"primitives": [{"indices": 9}]}]}))).is_equal(-1)
	# OBJ: 사각형 = 2, 오각형 = 3
	assert_int(AssetCheck.obj_triangles("v 0 0 0\nf 1 2 3 4\nf 1 2 3 4 5\n# f 1 2 3\n")).is_equal(5)
	# ArrayMesh(엔진이 저장한 꼴): 상자 = 12
	var box := FileAccess.get_file_as_string(FIX + "ok/presentation/procedural/box_mesh.tres")
	assert_int(AssetCheck.array_mesh_triangles(box)).is_equal(12)
	assert_int(AssetCheck.array_mesh_triangles("_surfaces = []")).is_equal(-1)
