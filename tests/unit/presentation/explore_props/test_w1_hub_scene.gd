extends GdUnitTestSuite
## (P4-H — 계획 ID 없음) W1 허브 씬·world.json이 P4-W 배치 제안(w1_hub_proposal.json — PHASE4_NOTES_W §6)을 그대로 옮겼는지 + 모듈 씬 규칙
## (스크립트·groups=·연결 없음 — D-030) + 데이터가 가리키는 마커가 모두 씬에 있는지(npcs·props·state_props·게시판·생성 지점·오프닝 스크립트의 마커).
## **실물**: modules/adventure_island/scenes/hub.tscn·world.json·scripts/opening_cutscene.gd(텍스트로만 읽음 — 로드 안 함), 제안 JSON. 대역 없음.

const Proposal = preload("res://tests/unit/presentation/explore_props/hub_proposal_scene.gd")
const HUB: String = "res://modules/adventure_island/scenes/hub.tscn"
const WORLD: String = "res://modules/adventure_island/world.json"
const OPENING: String = "res://modules/adventure_island/scripts/opening_cutscene.gd"


func _world() -> Dictionary:
	var j := JSON.new()
	j.parse(FileAccess.get_file_as_string(WORLD))
	return j.data


func _scene() -> Node3D:
	return auto_free((load(HUB) as PackedScene).instantiate() as Node3D)


func _check(root: Node3D, d: Dictionary, parent_xf: Transform3D, bad: Array[String]) -> void:
	var node_name: String = String(d["name"])
	var n: Node3D = root.find_child(node_name, true, false) as Node3D
	if n == null:
		bad.append("missing " + node_name)
		return
	var p: Array = d.get("pos", [0, 0, 0])
	var s: float = float(d.get("scale", 1.0))
	var want := Transform3D(Basis(Vector3.UP, deg_to_rad(float(d.get("yaw", 0.0)))).scaled(Vector3.ONE * s),
			Vector3(float(p[0]), float(p[1]), float(p[2])))
	var got: Transform3D = n.transform
	if not got.origin.is_equal_approx(want.origin) or got.basis.x.distance_to(want.basis.x) > 1e-3 \
			or got.basis.z.distance_to(want.basis.z) > 1e-3 or absf(got.basis.get_scale().x - s) > 1e-3:
		bad.append("%s %s != %s" % [node_name, str(got), str(want)])
	for c: Variant in d.get("children", []):
		_check(root, c as Dictionary, parent_xf * want, bad)


func test_hub_scene_markers_match_the_p4w_proposal() -> void:
	var doc: Dictionary = Proposal.load_doc()
	var root: Node3D = _scene()
	var bad: Array[String] = []
	var count: Array[int] = [0]
	for m: Variant in doc["markers"]:
		_check(root, m as Dictionary, Transform3D.IDENTITY, bad)
		count[0] += 1
	assert_int(count[0]).is_equal(33)
	assert_array(bad).is_empty()
	assert_int((root.find_child("RecoveryPoints", true, false) as Node).get_child_count()).is_equal(7)


func test_hub_scene_text_has_only_markers_no_scripts_groups_or_connections() -> void:
	var text: String = FileAccess.get_file_as_string(HUB)
	assert_bool(text.contains("script")).is_false()
	assert_bool(text.contains("groups=")).is_false()
	assert_bool(text.contains("[connection")).is_false()
	assert_bool(text.contains("ext_resource")).is_false()
	var names: Dictionary = {}
	var re := RegEx.create_from_string("\\[node name=\"([^\"]+)\" type=\"([A-Za-z0-9]+)\"")
	for m: RegExMatch in re.search_all(text):
		var t: String = m.get_string(2)
		assert_bool(t == "Node3D" or t == "Marker3D").override_failure_message("type %s" % t).is_true()
		assert_bool(names.has(m.get_string(1))).override_failure_message("duplicate %s" % m.get_string(1)).is_false()
		names[m.get_string(1)] = true
		assert_bool(SchemaReader.is_marker_name(m.get_string(1))).is_true()
	assert_int(names.size()).is_greater(100)


func test_world_json_props_and_state_props_follow_the_proposal() -> void:
	var doc: Dictionary = Proposal.load_doc()
	var hub: Dictionary = _world()["hub"]
	assert_that(hub["props"]).is_equal(doc["props"])
	var nodes: Array[String] = []
	for sp: Variant in hub["state_props"]:
		nodes.append(String((sp as Dictionary)["node"]))
	assert_array(nodes).contains_exactly_in_any_order(Proposal.STATE_NODES)
	assert_bool((hub["state_props"] as Array).has(doc["state_props_add"][0])).is_true()
	assert_str(String(hub["intro_cutscene"])).is_equal("opening")


func test_every_marker_named_by_data_and_the_opening_script_exists() -> void:
	var w: Dictionary = _world()
	var hub: Dictionary = w["hub"]
	var root: Node3D = _scene()
	var want: Array[String] = [String(hub["player_spawn"]), String(hub["stage_board_anchor"]), WorldHubController.GATE_MARKER,
			"RecoveryPoints", "FallLimit"]
	for npc: Variant in w["npcs"]:
		want.append(String((npc as Dictionary)["hub_anchor"]))
	for p: Variant in hub["props"]:
		want.append(String((p as Dictionary)["marker"]))
	for sp: Variant in hub["state_props"]:
		want.append(String((sp as Dictionary)["node"]))
	var re := RegEx.create_from_string("&\"([A-Z][A-Za-z0-9]*)\"")
	var script_markers: int = 0
	for m: RegExMatch in re.search_all(FileAccess.get_file_as_string(OPENING)):
		want.append(m.get_string(1))
		script_markers += 1
	assert_int(script_markers).is_greater(5)
	var missing: Array[String] = []
	for n: String in want:
		if root.find_child(n, true, false) == null:
			missing.append(n)
	assert_array(missing).is_empty()
