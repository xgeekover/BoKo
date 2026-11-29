extends GdUnitTestSuite
## PB-T01 — 절차 생성기 출력 삼각형 수 ≤ PERFORMANCE_PLAN §5.2(값은 tests/performance/budgets.json에서 읽는다 — 이 파일에 숫자 없음).
## 대상: ProceduralAssetLibrary의 모든 메시 생성기(variant 여러 개) + RigFactory가 아는 모든 리그 source(보코·NPC, 꾸미기 장착 제외)
## + 보코 꾸미기 장착 합계. 실물 생성기만(대역 없음). TEST_PLAN §3.13 표의 파일 이름(test_perf_budgets.gd)과 위치가 다르다 — PHASE2_NOTES_A N-A01.

const BUDGETS: String = "res://tests/performance/budgets.json"
const VARIANTS: int = 3


## @test-id PB-T01
func test_procedural_mesh_triangle_budgets() -> void:
	var doc: Dictionary = _budgets()
	var limits: Dictionary = doc["triangles"]
	var by_gen: Dictionary = doc["generators"]
	var lib := ProceduralAssetLibrary.new()
	var checked: int = 0
	# ① 메시 생성기 — 모두 표에 분류가 있어야 한다(새 생성기가 예산을 피해 가지 못하게)
	for gen: StringName in lib.mesh_generators():
		assert_bool(by_gen.has(String(gen))).override_failure_message("generator %s has no budget row in budgets.json" % gen).is_true()
		if not by_gen.has(String(gen)):
			continue
		var limit: int = int(limits[String(by_gen[String(gen)])])
		for v: int in range(VARIANTS):
			var tris: int = LowPolyMeshBuilder.count_triangles(lib.build_mesh(gen, v))
			assert_int(tris).override_failure_message("%s#%d = %d triangles > %d (%s)" % [gen, v, tris, limit, by_gen[String(gen)]]) \
					.is_less_equal(limit)
			assert_int(tris).override_failure_message("%s#%d produced no triangles" % [gen, v]).is_greater(0)
			checked += 1
	# ② 리그(보코·NPC) — 꾸미기 노드(Cosmetic_*)를 뺀 모든 메시(숨긴 효과 포함)
	var factory := RigFactory.new(func(key: String) -> String: return "procedural:" + key, lib)
	for src: StringName in ProceduralAssetLibrary.RIG_SOURCES:
		assert_bool(by_gen.has(String(src))).override_failure_message("rig %s has no budget row" % src).is_true()
		if not by_gen.has(String(src)):
			continue
		var limit2: int = int(limits[String(by_gen[String(src)])])
		var rig: CharacterRig = factory.create(src)
		var tris2: int = _rig_triangles(rig, false)
		rig.free()
		assert_int(tris2).override_failure_message("rig %s = %d triangles > %d" % [src, tris2, limit2]).is_less_equal(limit2)
		assert_int(tris2).is_greater(0)
		checked += 1
	# ③ 보코 꾸미기 장착 합계(모자·옷·장신구를 다 입혔을 때 늘어난 삼각형 ≤ cosmetic_loadout_extra) — 조합마다
	var extra_limit: int = int(limits["cosmetic_loadout_extra"])
	var hats: Array[String] = []
	var others: Array[String] = []
	for gen2: StringName in lib.mesh_generators():
		if String(by_gen.get(String(gen2), "")) != "cosmetic_item":
			continue
		if ProceduralAssetLibrary.default_attach(gen2) == &"head":
			hats.append(String(gen2))
		else:
			others.append(String(gen2))
	for hat: String in hats:
		for other: String in others:
			var loadout: Dictionary = {&"hat": {"kind": "procedural", "key": hat}, &"outfit": {"kind": "procedural", "key": other},
					&"accessory": {"kind": "procedural", "key": others[0] if other != others[0] else others[1]}}
			var boko: CharacterRig = factory.create(&"boko", loadout)
			var extra: int = _rig_triangles(boko, true)
			boko.free()
			assert_int(extra).override_failure_message("loadout %s+%s = %d extra triangles > %d" % [hat, other, extra, extra_limit]) \
					.is_less_equal(extra_limit)
			checked += 1
	assert_int(checked).is_greater(0)


func _budgets() -> Dictionary:
	var j := JSON.new()
	var err: int = j.parse(FileAccess.get_file_as_string(BUDGETS))
	assert_int(err).override_failure_message("budgets.json parse error").is_equal(OK)
	var d: Dictionary = j.data
	assert_str(String(d.get("format", ""))).is_equal("boko.perf_budgets")
	return d


## cosmetic_only = false → 꾸미기 노드를 뺀 합 / true → 꾸미기 노드만의 합
static func _rig_triangles(node: Node, cosmetic_only: bool, inside_cosmetic: bool = false) -> int:
	var total: int = 0
	var is_cos: bool = inside_cosmetic or String(node.name).begins_with("Cosmetic_")
	if node is MeshInstance3D and is_cos == cosmetic_only:
		total += LowPolyMeshBuilder.count_triangles((node as MeshInstance3D).mesh)
	for c: Node in node.get_children():
		total += _rig_triangles(c, cosmetic_only, is_cos)
	return total
