extends GdUnitTestSuite
## PB — 자산 정적 검사기 `tools/development/asset_check.gd`(TEST_PLAN §3.13 PB-T02, PERFORMANCE_PLAN §5.3 TX-1~3·§5.2).
## **실물만**(대역 없음): 검사 본체 run()을 견본·실제 프로젝트에 같은 프로세스에서 돌리고, C4와 같은 CLI를 하위 프로세스로 한 번 돌린다.
## 견본 `tests/fixtures/asset_check/{bad,ok}/`(.gdignore — 그림의 `.import`는 손으로 쓴 가져오기 설정, 엔진이 가져오지 않는다).
## (P6-F3) 대장 몫 `asset_check_ledger.gd` 회귀: BUG-0087(배포 자산 전부 — `modules/**` 포함 — 대장 대조) · BUG-0084(라이선스 글이 모든 내보내기
## 프리셋에 실림 + 설정 ℹ 정보 탭이 빌드 안의 그 글을 보임). 대장 견본은 user:// 임시 폴더에 시험이 쓴다(실물 검사 본체 · 실제 셸 설정 화면).

const AssetCheck = preload("res://tools/development/asset_check.gd")
const Ledger = preload("res://tools/development/asset_check_ledger.gd")
const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const SettingsScreen = preload("res://presentation/menus/settings/settings_screen.gd")
const Uxh = preload("res://tools/development/uxh_check.gd")
const FIX := "res://tests/fixtures/asset_check/"
const TMP := "test_asset_check_ledger"
## 대장이 "게임 빌드에 포함"이라 적은 라이선스 글(RA-04 · RA-05) — 줄이 지워지면 검사가 조용히 줄어들지 않게 이름으로도 묶는다
const LICENSE_FILES: Array[String] = ["assets/fonts/Jua-OFL.txt", "assets/fonts/Pretendard-LICENSE.txt", "assets/audio/music/License.txt",
		"assets/audio/sfx/kenney_impact_sounds/License.txt", "assets/audio/sfx/kenney_interface_sounds/License.txt",
		"assets/audio/sfx/kenney_music_jingles/License.txt", "assets/audio/sfx/kenney_digital_audio/License.txt"]

var _dir: String = ""
var _sh: ShellFixture = null


func after_test() -> void:
	if _sh != null:
		await _sh.close()
		assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()
		_sh = null
	if not _dir.is_empty():
		SubprocessRunner.remove_tree(_dir)
		_dir = ""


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


## asset_check 분류 이름 → tests/performance/budgets.json `triangles` 키(두 곳이 PERFORMANCE_PLAN §5.2 같은 표를 다른 이름으로 옮겼다 —
## 예: prop_tree ↔ hub_tree). 분류가 더해지면 여기에도 한 줄(없으면 아래 시험이 실패한다).
const BUDGET_KEY_OF: Dictionary = {
	"cosmetic": "cosmetic_item", "boko": "boko", "npc": "npc", "world_map_island": "world_map_island", "hub_terrain": "hub_island_terrain",
	"board_tile": "board_tile", "entity_large": "puzzle_entity_large", "entity": "puzzle_entity", "prop_tree": "hub_tree",
	"prop_rock": "hub_rock", "prop_grass": "hub_grass_flower", "prop_fence": "hub_fence_segment", "prop_building": "hub_building",
}
## budgets.json에만 있는 키(파일 하나의 분류가 아님) — 이유
const BUDGET_ONLY: Dictionary = {"cosmetic_loadout_extra": "꾸미기 장착 합계(§5.2 '장착 합계') — 파일 하나가 아니라 보코 + 장착 묶음의 상한"}


# Q-1(PHASE3_PLAN 착수 묶음 — PHASE2_REPORT §8): 가져온 메시 상한(asset_check MESH_BUDGETS · 분류 없음 기본값)과 절차 생성 메시 상한
# (tests/performance/budgets.json — PB-T01)이 같은 §5.2 표의 같은 값인가. 이름이 다른 분류는 BUDGET_KEY_OF로 맞춘다(계획 표 밖, ID 없음).
func test_mesh_budgets_match_perf_budgets_json() -> void:
	var parser := JSON.new()
	assert_int(parser.parse(FileAccess.get_file_as_string("res://tests/performance/budgets.json"))).is_equal(OK)
	var tri: Dictionary = (parser.data as Dictionary)["triangles"]
	var problems: Array = []
	var classes: Dictionary = {}
	for row: Variant in AssetCheck.MESH_BUDGETS:
		var r: Array = row
		var cls := String(r[2])
		var limit: int = int(r[1])
		if classes.has(cls) and int(classes[cls]) != limit:
			problems.append("asset_check class %s has two limits %d / %d" % [cls, int(classes[cls]), limit])
		classes[cls] = limit
		if not BUDGET_KEY_OF.has(cls):
			problems.append("asset_check class %s has no budgets.json key in BUDGET_KEY_OF" % cls)
			continue
		var key := String(BUDGET_KEY_OF[cls])
		if not tri.has(key):
			problems.append("budgets.json triangles has no %s (asset_check %s)" % [key, cls])
		elif int(tri[key]) != limit:
			problems.append("%s: asset_check %d != budgets.json %s %d" % [cls, limit, key, int(tri[key])])
	# 분류 없음 기본값 = 허브 건물 상한(소품 최대 — asset_check 머리 주석)
	if int(tri.get("hub_building", -1)) != AssetCheck.MESH_DEFAULT_BUDGET:
		problems.append("MESH_DEFAULT_BUDGET %d != budgets.json hub_building %d" % [AssetCheck.MESH_DEFAULT_BUDGET, int(tri.get("hub_building", -1))])
	# budgets.json의 모든 키가 어느 분류에 대응하거나 이유가 있는 예외
	var mapped: Array = BUDGET_KEY_OF.values()
	for key: Variant in tri.keys():
		if not mapped.has(key) and not BUDGET_ONLY.has(key):
			problems.append("budgets.json triangles.%s has no asset_check class (add it to BUDGET_KEY_OF or BUDGET_ONLY)" % String(key))
	for cls: Variant in BUDGET_KEY_OF.keys():
		if not classes.has(cls):
			problems.append("BUDGET_KEY_OF has %s but asset_check has no such class" % String(cls))
	assert_int(classes.size()).is_equal(BUDGET_KEY_OF.size())
	assert_array(problems).override_failure_message("\n".join(problems)).is_empty()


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


# ------------------------------------------------------------------------------------------------ 대장(P6-F3)
## 견본 뿌리(절대 경로 + "/")에 글 파일 쓰기
func _put(rel: String, text: String) -> void:
	var path: String = _dir.path_join(rel)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _ledger_text(third: Array, own: Array) -> String:
	var t := "# 대장\n\n| 경로 | 이름 |\n|---|---|\n"
	for p: Variant in third:
		t += "| `%s` | x |\n" % String(p)
	t += "\n## 자체 제작\n\n| 경로 접두어 | 무엇 |\n|---|---|\n"
	for p: Variant in own:
		t += "| `%s` | x |\n" % String(p)
	return t + "\n## 변경 이력\n\n| `assets/history_only.png` | 표 밖 절 — 보지 않음 |\n"


func _presets_text(release_include: String, release_exclude: String) -> String:
	return ("[preset.0]\n\nname=\"linux\"\ncustom_features=\"\"\ninclude_filter=\"%s\"\nexclude_filter=\"%s\"\n\n[preset.0.options]\n\n" +
			"[preset.1]\n\nname=\"bench_linux\"\ncustom_features=\"bench\"\ninclude_filter=\"%s, tests/performance/*\"\n" +
			"exclude_filter=\"tests/unit/*, tools/*\"\n") % [release_include, release_exclude, release_include]


func _codes(report: Dictionary) -> Array:
	var out: Array = []
	for v: Dictionary in report["violations"]:
		out.append("%s %s" % [String(v["code"]), String(v["file"])])
	out.sort()
	return out


## @test-id BUG-0087
## RA-09: 모듈 폴더 그림 16개가 대장에 없었고 PS-T08은 `addons/`·`assets/`만 봤다. 이제 자산 검사(CI C4)가 배포되는 자산 전부(폴더 무관)를
## 대장과 맞춰 본다 — 대장에 없는 배포 자산 = 위반 · 아무것도 가리키지 않는 낡은 줄 = 위반. 변이(메모 F3 변이 표): 대장에서 모듈 그림 줄 하나를 지우면
## 실제 저장소 검사가 FAIL, 검사 범위를 `addons/`·`assets/`로 되돌리면 ①의 모듈 그림 위반이 사라져 이 시험이 실패한다.
func test_bug_0087_every_shipped_asset_is_in_the_ledger() -> void:
	_dir = SubprocessRunner.fresh_dir(TMP)
	var base: String = _dir + "/"
	_put("assets/fonts/a.ttf", "font")
	_put("assets/fonts/a-OFL.txt", "SIL OPEN FONT LICENSE")
	_put("assets/ui/icons/x.svg", "<svg/>")
	_put("assets/ui/icons/x.svg.import", "[remap]")
	_put("modules/demo/manifest.json", "{}")                         # 데이터 — 대장 대상 아님
	_put("modules/demo/scenes/hub.tscn", "[gd_scene]")
	_put("modules/demo/assets/ui/thumbnail.png", "png")               # 배포 자산 — 대장에 없음
	_put("modules/demo/assets/sound/theme.mp3", "mp3")                # 모르는 꼴도 자산(실패 쪽으로 닫힘)
	_put("tests/fixtures/pic.png", "png")                            # 배포 프리셋이 뺌(벤치는 tests/unit만 빼지만 배포 아님)
	_put("tools/icon.png", "png")
	_put("docs/.gdignore", "")
	_put("docs/shot.png", "png")                                     # .gdignore 폴더 — 엔진이 보지 않음
	_put(".hidden/secret.png", "png")
	_put("export_presets.cfg", _presets_text("assets/fonts/a-OFL.txt", "tests/*, tools/*"))
	_put("assets/THIRD_PARTY.md", _ledger_text(["assets/fonts/a.ttf", "assets/fonts/a-OFL.txt"], ["assets/THIRD_PARTY.md", "assets/ui/icons/"]))
	# ① 모듈 폴더 자산이 대장에 없으면 위반(전에는 PS-T08 범위 밖이라 아무도 몰랐다) — 데이터·뺀 폴더·숨김·.gdignore는 보지 않는다
	var r: Dictionary = Ledger.check(base)
	assert_array(_codes(r)).is_equal(["ASSET_NOT_IN_LEDGER modules/demo/assets/sound/theme.mp3",
			"ASSET_NOT_IN_LEDGER modules/demo/assets/ui/thumbnail.png"])
	assert_array(Array(r["asset_files"] as PackedStringArray)).is_equal(["assets/fonts/a-OFL.txt", "assets/fonts/a.ttf", "assets/ui/icons/x.svg",
			"modules/demo/assets/sound/theme.mp3", "modules/demo/assets/ui/thumbnail.png"])
	# ② 자체 제작 줄을 더하면 통과 · 낡은 줄(가리키는 것 없음)은 위반
	_put("assets/THIRD_PARTY.md", _ledger_text(["assets/fonts/a.ttf", "assets/fonts/a-OFL.txt", "assets/fonts/gone.ttf"],
			["assets/THIRD_PARTY.md", "assets/ui/icons/", "modules/demo/assets/", "assets/ui/icons/achievements/"]))
	r = Ledger.check(base)
	assert_array(_codes(r)).is_equal(["LEDGER_ROW_DANGLING assets/THIRD_PARTY.md", "LEDGER_ROW_DANGLING assets/THIRD_PARTY.md"])
	_put("assets/THIRD_PARTY.md", _ledger_text(["assets/fonts/a.ttf", "assets/fonts/a-OFL.txt"],
			["assets/THIRD_PARTY.md", "assets/ui/icons/", "modules/demo/assets/"]))
	assert_array(_codes(Ledger.check(base))).is_empty()
	# ③ CI C4와 같은 실행(asset_check.gd CLI): 대장이 있는 뿌리면 대장 몫도 돌고 끝 표식 줄에 센 수가 붙는다
	_put("modules/demo/assets/ui/world_icon.webp", "webp")
	var ledger_rows: String = FileAccess.get_file_as_string(base + "assets/THIRD_PARTY.md").replace("| `modules/demo/assets/` | x |\n", "")
	_put("assets/THIRD_PARTY.md", ledger_rows)
	var cli := SubprocessRunner.run(PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", SubprocessRunner.repo_root(),
			"--script", "res://tools/development/asset_check.gd", "--", "--root", base]), 120)
	var out := String(cli["output"])
	assert_int(int(cli["exit"])).override_failure_message(out).is_equal(1)
	assert_str(out).contains("ASSET_VIOLATION modules/demo/assets/ui/thumbnail.png ASSET_NOT_IN_LEDGER")
	assert_str(out).contains("ASSET_VIOLATION modules/demo/assets/ui/world_icon.webp ASSET_NOT_IN_LEDGER")
	assert_str(out).contains("ledger_assets=6 licenses=1")
	# ④ 실제 저장소: 위반 0 · 모듈 그림 16개(W1~W4 × 썸네일·월드 아이콘·업적·꾸미기)를 대장이 덮는다 · 대장 없는 견본 뿌리는 대장 몫을 돌지 않는다
	var real: Dictionary = Ledger.check("res://")
	assert_array(_codes(real)).override_failure_message("\n".join(PackedStringArray(_codes(real)))).is_empty()
	var module_assets: Array = []
	for f: String in real["asset_files"] as PackedStringArray:
		if f.begins_with("modules/"):
			module_assets.append(f)
	assert_int(module_assets.size()).override_failure_message(str(module_assets)).is_greater_equal(16)
	assert_array(module_assets).contains(["modules/adventure_island/assets/ui/thumbnail.png", "modules/space_adventure/assets/ui/cos_hat_bubble.png"])
	assert_int(int(AssetCheck.run(FIX + "bad/")["ledger_assets"])).is_equal(0)


## (P6-I1 — Queen D-120 Q-F3-1, 계획 ID 없음) 모듈 대장 `modules/<id>/third_party.md`(선택 — Core 대장과 같은 표 꼴, 첫 칸 = 모듈 폴더 기준):
## 모듈 자산은 Core 대장 **또는** 자기 모듈 대장에 있으면 통과 — 월드를 더할 때 Core 대장을 고치지 않는다(G-1). 다른 모듈 · 모듈 밖은 덮지 못하고(`..` 행 =
## LEDGER_ROW_DANGLING), 모듈 대장의 낡은 줄 · 라이선스 글 내보내기도 Core 대장처럼 본다. 실제 예제 sky_garden(G-3 리허설 다섯째 월드)은 자기 대장으로 통과.
## 변이: 모듈 대장을 읽지 않음 → ① 실패 / 모듈 폴더를 붙이지 않음(뿌리 기준) → ① 실패 / 다른 모듈 대장도 봄 → ② 실패
func test_module_ledger_covers_its_own_module_assets() -> void:
	_dir = SubprocessRunner.fresh_dir(TMP)
	var base: String = _dir + "/"
	_put("modules/demo/manifest.json", "{}")
	_put("modules/demo/assets/ui/thumbnail.png", "png")
	_put("modules/demo/assets/models/tree.glb", "glb")
	_put("modules/other/manifest.json", "{}")
	_put("modules/other/assets/ui/thumbnail.png", "png")
	_put("export_presets.cfg", _presets_text("", "tests/*, tools/*"))
	_put("assets/THIRD_PARTY.md", _ledger_text([], ["assets/THIRD_PARTY.md"]))
	assert_array(_codes(Ledger.check(base))).is_equal(["ASSET_NOT_IN_LEDGER modules/demo/assets/models/tree.glb",
			"ASSET_NOT_IN_LEDGER modules/demo/assets/ui/thumbnail.png", "ASSET_NOT_IN_LEDGER modules/other/assets/ui/thumbnail.png"])
	# ① demo의 대장(모듈 폴더 기준 경로): 서드파티 행 + 자체 제작 접두어 → demo 자산 통과, Core 대장은 그대로
	_put("modules/demo/third_party.md", _ledger_text(["assets/models/tree.glb"], ["assets/ui/"]))
	var r: Dictionary = Ledger.check(base)
	assert_int(int(r["module_ledgers"])).is_equal(1)
	# ② 다른 모듈(other)의 썸네일은 demo 대장이 덮지 못한다(같은 상대 경로여도)
	assert_array(_codes(r)).is_equal(["ASSET_NOT_IN_LEDGER modules/other/assets/ui/thumbnail.png"])
	# ③ 모듈 밖을 가리키는 행 · 낡은 줄 · 내보내지 않는 라이선스 글 = 그 모듈 대장의 위반(덮지도 않음)
	_put("modules/demo/third_party.md", _ledger_text(["assets/models/tree.glb", "../other/assets/ui/thumbnail.png", "assets/gone.ogg",
			"assets/LICENSE-pack.txt"], ["assets/ui/", "assets/nothing_here/"]))
	_put("modules/demo/assets/LICENSE-pack.txt", "license")
	r = Ledger.check(base)
	assert_array(_codes(r)).is_equal(["ASSET_NOT_IN_LEDGER modules/other/assets/ui/thumbnail.png",
			"LEDGER_ROW_DANGLING modules/demo/third_party.md", "LEDGER_ROW_DANGLING modules/demo/third_party.md",
			"LEDGER_ROW_DANGLING modules/demo/third_party.md", "LICENSE_NOT_EXPORTED modules/demo/assets/LICENSE-pack.txt",
			"LICENSE_NOT_EXPORTED modules/demo/assets/LICENSE-pack.txt"])
	assert_bool(Array(r["violations"]).any(func(v: Dictionary) -> bool: return String(v["detail"]).contains("../other/"))).is_true()
	# ④ other에도 자기 대장 → 0 · 대장 파일(.md)은 자산이 아님
	_put("modules/demo/third_party.md", _ledger_text(["assets/models/tree.glb"], ["assets/ui/"]))
	assert_int(DirAccess.remove_absolute(base + "modules/demo/assets/LICENSE-pack.txt")).is_equal(OK)
	_put("modules/other/third_party.md", _ledger_text([], ["assets/ui/thumbnail.png"]))
	r = Ledger.check(base)
	assert_array(_codes(r)).is_empty()
	assert_int(int(r["module_ledgers"])).is_equal(2)
	assert_bool((r["asset_files"] as PackedStringArray).has("modules/demo/third_party.md")).is_false()
	# ⑤ 실제 예제 sky_garden(리허설이 modules/에 꽂는 원본 그대로 — Core 대장에는 줄이 없다): 자기 대장으로 위반 0
	_dir = SubprocessRunner.fresh_dir(TMP)
	base = _dir + "/"
	_put("export_presets.cfg", FileAccess.get_file_as_string("res://export_presets.cfg"))
	_put("assets/THIRD_PARTY.md", _ledger_text([], ["assets/THIRD_PARTY.md"]))
	var ex: String = "res://docs/module-system/examples/sky_garden/"
	for rel: String in ["manifest.json", "third_party.md"]:
		_put("modules/sky_garden/" + rel, FileAccess.get_file_as_string(ex + rel))
	DirAccess.make_dir_recursive_absolute(base + "modules/sky_garden/assets/ui")
	assert_int(DirAccess.copy_absolute(ProjectSettings.globalize_path(ex + "assets/ui/thumbnail.png"),
			base + "modules/sky_garden/assets/ui/thumbnail.png")).is_equal(OK)
	r = Ledger.check(base)
	assert_array(_codes(r)).override_failure_message(str(_codes(r))).is_empty()
	assert_bool((r["asset_files"] as PackedStringArray).has("modules/sky_garden/assets/ui/thumbnail.png")).is_true()


## @test-id BUG-0084
## RA-04 · RA-05: 대장이 "게임 빌드에 포함"(OFL 제2조 — 글꼴과 함께 배포)이라 적은 라이선스 글이 내보낸 PCK에 0개였고(`.txt`는 엔진 자원이 아니라
## include_filter에 있어야만 실린다) 설정 정보 탭은 한 줄 안내뿐이었다. ① 대장의 라이선스 글 행 = 7개 모두가 **모든** 내보내기 프리셋 include_filter에
## 걸리고 exclude_filter에 걸리지 않는다(실제 내보내기 실측 = tools/development/asset_check_export.sh — 메모 F3). ② 실제 셸 설정 ℹ 정보 탭:
## 「만든 사람들」 줄(ko·en 키 있음) · 「전문 보기」를 누르면 글꼴 OFL 원문 두 개 = 빌드 안 그 파일 글 그대로(번역 끔) + 엔진 MIT 원문. 링크 없음(D-023).
## 변이: include_filter에서 Jua OFL을 빼면 ①, 정보 탭이 파일을 읽지 않으면 ②가 실패한다(메모 F3 변이 표).
func test_bug_0084_license_texts_ship_and_show_in_the_info_tab() -> void:
	# ① 내보내기 포함 — 대장 행 · 프리셋 파일 둘 다 실물
	var ledger: Dictionary = Ledger.parse_ledger(FileAccess.get_file_as_string("res://assets/THIRD_PARTY.md"))
	var rows: PackedStringArray = Ledger.license_rows(ledger["third_party"] as PackedStringArray)
	assert_array(Array(rows)).contains_exactly_in_any_order(LICENSE_FILES)
	var presets_text: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	var presets: Array[Dictionary] = Ledger.parse_presets(presets_text)
	assert_int(presets.size()).is_equal(6)
	var problems := PackedStringArray()
	for rel: String in rows:
		assert_bool(FileAccess.file_exists("res://" + rel)).override_failure_message(rel).is_true()
		problems.append_array(Ledger.license_export_problems(rel, presets))
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()
	# 판별력: 한 프리셋에서 이름을 빼거나 · 폴더를 통째로 빼면 그 프리셋 문제가 나온다
	var cut: Array[Dictionary] = Ledger.parse_presets(presets_text.replace("assets/fonts/Jua-OFL.txt, ", ""))
	assert_str("\n".join(Ledger.license_export_problems("assets/fonts/Jua-OFL.txt", cut))).contains(
			"preset linux include_filter does not list it")
	var dropped: Array[Dictionary] = Ledger.parse_presets(presets_text.replace("exclude_filter=\"tests/*", "exclude_filter=\"assets/fonts/*, tests/*"))
	assert_str("\n".join(Ledger.license_export_problems("assets/fonts/Jua-OFL.txt", dropped))).contains("preset macos exclude_filter removes it")
	# ② 설정 정보 탭(실제 셸)
	_sh = ShellFixture.new()
	await _sh.open(self)
	var screen: Control = await _open_info_tab()
	var page: ScrollContainer = screen.find_child("Page_info", true, false) as ScrollContainer
	assert_bool(page.is_visible_in_tree()).is_true()
	for k: String in SettingsScreen.CREDIT_KEYS:
		var line: Label = screen.find_child("Credit_" + k.trim_suffix(".desc").replace(".", "_"), true, false) as Label
		assert_object(line).override_failure_message("credit line " + k).is_not_null()
		assert_str(line.text).is_equal("core.settings.info." + k)
		assert_bool(line.is_visible_in_tree()).is_true()
	for key: String in ["core.settings.info.credits", "core.settings.info.licenses", "core.settings.info.licenses.desc",
			"core.settings.info.licenses.show", "core.settings.info.licenses.hide", "core.settings.info.license.title",
			"core.settings.info.credit.jua.desc", "core.settings.info.credit.pretendard.desc", "core.settings.info.credit.sfx.desc",
			"core.settings.info.credit.music.desc", "core.settings.info.credit.music_loop.desc", "core.settings.info.credit.self.desc",
			"core.settings.info.credit.engine.desc"]:
		for loc: String in ["ko", "en"]:
			assert_bool(_sh.services.localization.has_key(key, loc)).override_failure_message("%s missing in %s" % [key, loc]).is_true()
	var show: Button = screen.call(&"get_licenses_button") as Button
	var box: Control = screen.find_child("Licenses", true, false) as Control
	assert_bool(box.visible).is_false()                                  # 처음엔 접힘(원문은 누를 때 만든다)
	assert_str(show.text).is_equal("core.settings.info.licenses.show")
	show.pressed.emit()
	await _sh.frames(2)
	assert_bool(box.is_visible_in_tree()).is_true()
	assert_str(show.text).is_equal("core.settings.info.licenses.hide")
	for id: String in ["jua", "pretendard"]:
		var body: Label = screen.find_child("LicenseText_" + id, true, false) as Label
		var file: String = "res://assets/fonts/Jua-OFL.txt" if id == "jua" else "res://assets/fonts/Pretendard-LICENSE.txt"
		assert_str(body.text).is_equal(FileAccess.get_file_as_string(file).strip_edges(false, true))
		assert_str(body.text).contains("SIL OPEN FONT LICENSE Version 1.1")
		assert_int(body.auto_translate_mode).is_equal(Node.AUTO_TRANSLATE_MODE_DISABLED)
		assert_bool(body.is_visible_in_tree()).is_true()
	assert_str((screen.find_child("LicenseText_pretendard", true, false) as Label).text).contains("Reserved Font Name Pretendard")
	var engine: Label = screen.find_child("LicenseText_godot", true, false) as Label
	assert_str(engine.text).is_equal(Engine.get_license_text().strip_edges(false, true))
	assert_str(engine.text).contains("Godot Engine contributors")
	assert_int(page.find_children("*", "LinkButton", true, false).size() + page.find_children("*", "RichTextLabel", true, false).size()).is_equal(0)
	# (P6-I1 · Queen D-120 Q-F3-2) 원문 Label = 표지 메타 → UX-H10 웹 주소 범주만 예외: 펼친 쪽의 H10 줄에 웹 주소 줄 0(원문 안 주소가 있으니 표지가
	# 없으면 잡힌다 — 변이). 다른 범주 줄(OFL 원문의 "advertise" = ad 범주)은 이 시험이 판정하지 않는다 — Queen 결정 요청(PHASE6_NOTES_I1)
	for id2: String in ["jua", "pretendard", "godot"]:
		var orig: Label = screen.find_child("LicenseText_" + id2, true, false) as Label
		assert_bool(bool(orig.get_meta(Uxh.LICENSE_ORIGINAL_META, false))).override_failure_message("licence original mark " + id2).is_true()
	assert_bool(Uxh.text_problems({"jua": (screen.find_child("LicenseText_jua", true, false) as Label).text}).size() > 0).is_true()
	var h10: Array = Array(Uxh.node_problems(page, "info"))
	assert_array(h10.filter(func(l: String) -> bool: return l.contains(": url '"))).override_failure_message(str(h10)).is_empty()
	show.pressed.emit()                                                  # 다시 누르면 접힘
	assert_bool(box.visible).is_false()


## (P6-F3 BUG-0084 — 계획 ID 없음) 정보 탭은 키보드로 닿고 넘어간다: 탭 단추에서 Tab → 쪽(InfoScroll, 포커스 테두리) → 「전문 보기」 · Enter로 펼침 ·
## 쪽에 초점이 있으면 ↓·PageDown/PageUp으로 넘기고, 단추에 초점이 있어도 PageDown은 쪽을 넘긴다(실제 키 — Viewport.push_input).
func test_info_tab_is_keyboard_reachable_and_scrolls() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self)
	var screen: Control = await _open_info_tab()
	var page: ScrollContainer = screen.find_child("Page_info", true, false) as ScrollContainer
	var show: Button = screen.call(&"get_licenses_button") as Button
	assert_int(page.focus_mode).is_equal(Control.FOCUS_ALL)
	assert_bool(page.draw_focus_border).is_true()
	(screen.find_child("Tab_info", true, false) as Button).grab_focus()
	await _key(KEY_TAB)
	assert_object(get_viewport().gui_get_focus_owner()).is_same(page)
	await _key(KEY_TAB)
	assert_object(get_viewport().gui_get_focus_owner()).is_same(show)
	await _key(KEY_ENTER)
	await _sh.frames(3)
	assert_bool((screen.find_child("Licenses", true, false) as Control).is_visible_in_tree()).is_true()
	var bar: VScrollBar = page.get_v_scroll_bar()
	assert_float(bar.max_value - bar.page).override_failure_message("info page does not scroll").is_greater(500.0)
	var before: int = page.scroll_vertical
	await _key(KEY_PAGEDOWN)                                             # 초점 = 단추 — PageDown은 쪽이 받는다(아무도 받지 않은 키)
	assert_int(page.scroll_vertical).is_greater(before)
	assert_object(get_viewport().gui_get_focus_owner()).is_same(show)
	page.grab_focus()
	var at: int = page.scroll_vertical
	await _key(KEY_DOWN)
	assert_int(page.scroll_vertical).is_equal(at + 64)
	await _key(KEY_PAGEDOWN)
	var low: int = page.scroll_vertical
	assert_int(low).is_greater(at + 64)
	await _key(KEY_PAGEUP)
	assert_int(page.scroll_vertical).is_less(low)
	assert_object(get_viewport().gui_get_focus_owner()).is_same(page)
	page.scroll_vertical = 0                                              # 맨 위에서 ↑ = 넘기지 않음(키를 놓아 준다)
	await _key(KEY_UP)
	assert_int(page.scroll_vertical).is_equal(0)


func _open_info_tab() -> Control:
	assert_bool(_sh.services.game.set_overlay(GameState.Overlay.SETTINGS, true).ok).is_true()
	await _sh.idle(2)
	assert_str(String(_sh.ui().top_screen_id())).is_equal("settings")
	var screen: Control = _sh.ui().get_top_screen()
	screen.call(&"select_tab", &"info")
	await _sh.frames(3)
	return screen


## 실제 키 한 번(누름 + 뗌) — 뷰포트 입력 길(초점 컨트롤 gui_input → 부모로 올라감 → 못 받으면 ui_* 초점 이동)
func _key(code: Key) -> void:
	for down: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = down
		get_viewport().push_input(ev)
		await get_tree().process_frame
	await get_tree().process_frame

