extends GdUnitTestSuite
## CT — 모듈별 콘텐츠 규칙(TEST_PLAN §3.15 · X15, P4-C). Core 검증기는 R-8(core·presentation 안 module_id 문자열 금지) 때문에 "W1 보드 ≤ 8×8"처럼
## 월드마다 다른 규칙을 볼 수 없다 → tests 계층(LC-T08 예외)이 본다. 규칙 값은 코드에 박지 않고 표 `content_rules.json`(module_id → 값)에서 읽고,
## 모듈은 `res://modules`를 **열거**한다(표에 없는 새 모듈 = 경고 1줄, 실패 아님). 모든 판정은 "본 것이 0개면 실패"로 공허 통과를 막는다.
## 파일만 읽는다(JSON) — 씬·스크립트를 load()하지 않는다.

const RULES_PATH: String = "res://tests/module/content_rules.json"
const MODULES_ROOT: String = "res://modules"
## P4 변형 — 원형은 P5(PHASE4_PLAN 부록 B-2): 다음 월드가 아직 `res://modules`에 없으면 그 월드를 대신하는 견본 루트에서 찾는다
## (TestModuleRoots.STAND_INS — 견본 W2 `p4_w2/sample_w2`가 실제 `robo_factory`를 대신한다, P5-T: 견본 id 분리 Queen D-096 Q-S8).
## P5에 실제 모듈이 생기면 열거한 모듈이 먼저다(같은 판정이 저절로 원형이 된다).
const STAGE_REF_TYPES: Array[String] = ["stage_completed", "stage_stars_at_least"]


# ================================================================================================ CT
## @test-id CT-T01
func test_board_size_per_world() -> void:
	var seen: int = 0
	var bad: Array[String] = []
	for mid: String in _ruled_modules():
		var row: Dictionary = _row(mid)
		var lo: Array = row["board_min"]
		var hi: Array = row["board_max"]
		for sid: String in _stage_list(mid):
			var st: Dictionary = _stage(_module_dirs()[mid], sid)
			var sz: Array = (st.get("board", {}) as Dictionary).get("size", [0, 0])
			var w: int = int(sz[0])
			var d: int = int(sz[1])
			seen += 1
			if w < int(lo[0]) or d < int(lo[1]) or w > int(hi[0]) or d > int(hi[1]):
				bad.append("%s %d×%d (허용 %d×%d ~ %d×%d)" % [sid, w, d, int(lo[0]), int(lo[1]), int(hi[0]), int(hi[1])])
	assert_int(seen).override_failure_message("본 스테이지 0 — 표·모듈 열거 확인").is_greater(0)
	assert_array(bad).override_failure_message("보드 크기 범위 밖: %s" % str(bad)).is_empty()


## @test-id CT-T02
func test_height_range_per_world() -> void:
	var cells: int = 0
	var bad: Array[String] = []
	for mid: String in _ruled_modules():
		var row: Dictionary = _row(mid)
		var lo: int = int(row["height_min"])
		var hi: int = int(row["height_max"])
		for sid: String in _stage_list(mid):
			var board: Dictionary = _stage(_module_dirs()[mid], sid).get("board", {})
			var sz: Array = board.get("size", [0, 0])
			var rows: Variant = board.get("heights", null)
			for z: int in range(int(sz[1])):
				for x: int in range(int(sz[0])):
					var h: int = 0
					if rows is Array and z < (rows as Array).size():
						var line: String = String((rows as Array)[z])
						h = line.substr(x, 1).to_int() if x < line.length() else 0
					cells += 1
					if h < lo or h > hi:
						bad.append("%s [%d,%d] h=%d (허용 %d~%d)" % [sid, x, z, h, lo, hi])
	assert_int(cells).override_failure_message("본 칸 0").is_greater(0)
	assert_array(bad).override_failure_message("높이 범위 밖: %s" % str(bad)).is_empty()


## @test-id CT-T03
func test_stage_count_per_world() -> void:
	var table_total: int = 0
	var listed_total: int = 0
	var bad: Array[String] = []
	for mid: String in _ruled_modules():
		var want: int = int(_row(mid)["stage_count"])
		var got: int = _stage_list(mid).size()
		table_total += want
		listed_total += got
		if got != want:
			bad.append("%s stage_list %d ≠ 표 %d" % [mid, got, want])
	assert_int(table_total).override_failure_message("표의 스테이지 수 합 0").is_greater(0)
	assert_array(bad).override_failure_message(str(bad)).is_empty()
	assert_int(listed_total).override_failure_message("stage_list 합 ≠ 표 합(C7 S1 스테이지 수와 같은 값)").is_equal(table_total)


## @test-id CT-T04
func test_intro_stage_has_block_slack() -> void:
	var seen: int = 0
	var bad: Array[String] = []
	for mid: String in _ruled_modules():
		var listed: Array[String] = _stage_list(mid)
		var intro: Array = _row(mid).get("intro_stages", [])
		assert_array(intro).override_failure_message("%s: 표 intro_stages가 비었다" % mid).is_not_empty()
		for v: Variant in intro:
			var sid: String = String(v)
			if not listed.has(sid):
				bad.append("%s: 표의 도입·연습 스테이지가 stage_list에 없다" % sid)
				continue
			var st: Dictionary = _stage(_module_dirs()[mid], sid)
			seen += 1
			var mb: Variant = (st.get("palette", {}) as Dictionary).get("max_blocks", null)
			if mb == null:
				continue                                                              # max_blocks 없음 = 통과(§3.15)
			var par: int = int((st.get("par", {}) as Dictionary).get("blocks", 0))
			if int(mb) < par + 2:
				bad.append("%s max_blocks %d < par %d + 2" % [sid, int(mb), par])
	assert_int(seen).override_failure_message("본 도입·연습 스테이지 0").is_greater(0)
	assert_array(bad).override_failure_message(str(bad)).is_empty()


## @test-id CT-T05
## (P5-I0 — Queen D-098 CR-C4-2) "새 블록" = GAME_DESIGN §5.1 원칙 1 그대로: 블록 수에 안 세는 숫자 칩(`counts_as_block = false` —
## Core 블록 표 blocks.json, 지금 `value_number` 하나 — CE BD-3·BD-6)은 새 블록으로 세지 않는다. 표에서 읽어 고정 목록을 두지 않는다
func test_new_blocks_per_stage() -> void:
	var known: Dictionary = {}                     # 앞 월드·앞 스테이지 팔레트에 나온 블록(map.order 순)
	var introduced: int = 0
	var bad: Array[String] = []
	var ruled: Array[String] = _ruled_modules()
	var chips: Dictionary = _non_counting_blocks()
	assert_bool(chips.has("value_number")).override_failure_message("Core 블록 표에서 숫자 칩(counts_as_block = false)을 읽지 못함") \
			.is_true()
	for mid: String in _modules_by_order():
		var reasons: Dictionary = _row(mid).get("two_new_blocks_reason", {}) if ruled.has(mid) else {}
		for sid: String in _stage_list(mid):
			var blocks: Array = (_stage(_module_dirs()[mid], sid).get("palette", {}) as Dictionary).get("blocks", [])
			var fresh: Array[String] = []
			for b: Variant in blocks:
				if not known.has(String(b)) and not chips.has(String(b)):
					fresh.append(String(b))
			for b2: String in fresh:
				known[b2] = true
			if not ruled.has(mid):
				continue
			introduced += fresh.size()
			if fresh.size() >= 3:
				bad.append("%s 새 블록 %d개 %s" % [sid, fresh.size(), str(fresh)])
			elif fresh.size() == 2 and String(reasons.get(sid, "")).strip_edges().is_empty():
				bad.append("%s 새 블록 2개 %s인데 표 two_new_blocks_reason 사유 없음" % [sid, str(fresh)])
			elif fresh.size() != 2 and reasons.has(sid):
				bad.append("%s 표에 2개 사유가 있는데 새 블록은 %d개" % [sid, fresh.size()])
	assert_int(introduced).override_failure_message("새로 나온 블록 0 — 팔레트를 읽지 못함").is_greater(0)
	assert_array(bad).override_failure_message(str(bad)).is_empty()


## Core 블록 표(core/data/blocks/blocks.json)에서 counts_as_block = false인 블록 id(블록 수에 안 세는 칩)
func _non_counting_blocks() -> Dictionary:
	var out: Dictionary = {}
	var f: FileAccess = FileAccess.open("res://core/data/blocks/blocks.json", FileAccess.READ)
	if f == null:
		return out
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		return out
	for b: Variant in (parsed as Dictionary).get("blocks", []):
		if b is Dictionary and not bool((b as Dictionary).get("counts_as_block", true)):
			out[String((b as Dictionary).get("block_id", ""))] = true
	return out


## @test-id CT-T06
func test_first_stages_end_on_goals_met() -> void:
	var seen: int = 0
	var bad: Array[String] = []
	for mid: String in _ruled_modules():
		var listed: Array[String] = _stage_list(mid)
		for v: Variant in _row(mid).get("goals_met_stages", []):
			var sid: String = String(v)
			if not listed.has(sid):
				bad.append("%s: stage_list에 없다" % sid)
				continue
			seen += 1
			var ev: String = String((_stage(_module_dirs()[mid], sid).get("goals", {}) as Dictionary).get("evaluate", ""))
			if ev != "on_goals_met":
				bad.append("%s goals.evaluate = \"%s\"" % [sid, ev])
	assert_int(seen).override_failure_message("표 goals_met_stages로 본 스테이지 0").is_greater(0)
	assert_array(bad).override_failure_message(str(bad)).is_empty()


## @test-id CT-T07
## P4 변형 — 원형은 P5: 다음 월드(W2 robo_factory)가 아직 없으면 견본 `tests/fixtures/modules/p4_w2/sample_w2`(world.json 해금 = GAME_DESIGN §7.1 그대로 — P5-T).
## 표 행의 자기 해금(`unlock_rule`)과 다음 월드 해금(`next_world.unlock_rule`)을 world.json과 대조하고, 스테이지를 가리키는 조건이
## 도전 스테이지(`kind: challenge`)를 참조하지 않는지 그 스테이지 파일을 열어 본다(D-019).
func test_next_world_unlock_matches_table() -> void:
	var compared: int = 0
	var stage_refs: int = 0
	var bad: Array[String] = []
	for mid: String in _ruled_modules():
		var row: Dictionary = _row(mid)
		var pairs: Array = [[mid, _module_dirs()[mid], row.get("unlock_rule", null)]]
		var nxt: Variant = row.get("next_world", null)
		if nxt is Dictionary:
			var nid: String = String((nxt as Dictionary).get("world_id", ""))
			var ndir: String = _find_world_dir(nid)
			if ndir.is_empty():
				bad.append("%s: 다음 월드 %s를 res://modules·P4 견본 어디서도 찾지 못함" % [mid, nid])
			else:
				pairs.append([nid, ndir, (nxt as Dictionary).get("unlock_rule", null)])
		for p: Array in pairs:
			var wid: String = String(p[0])
			var unlock: Variant = _world(String(p[1])).get("unlock", null)
			if not (p[2] is Dictionary):
				bad.append("%s: 표에 unlock_rule 없음" % wid)
				continue
			compared += 1
			if not (unlock is Dictionary) or (unlock as Dictionary) != (p[2] as Dictionary):
				bad.append("%s world.json unlock %s ≠ 표 %s" % [wid, JSON.stringify(unlock), JSON.stringify(p[2])])
				continue
			for c: Variant in (unlock as Dictionary).get("requires", []):
				var cd: Dictionary = c
				if not STAGE_REF_TYPES.has(String(cd.get("type", ""))):
					continue
				var ref: String = String(cd.get("stage_id", ""))
				var rdir: String = _find_world_dir(ref.get_slice(".", 0))
				if rdir.is_empty():
					bad.append("%s: 해금 조건 스테이지 %s의 모듈을 찾지 못함" % [wid, ref])
					continue
				stage_refs += 1
				var kind: String = String(_stage(rdir, ref).get("kind", "normal"))
				if kind == "challenge":
					bad.append("%s: 해금 조건이 도전 스테이지 %s를 참조" % [wid, ref])
	assert_int(compared).override_failure_message("대조한 해금 규칙 0").is_greater(0)
	assert_int(stage_refs).override_failure_message("스테이지를 가리키는 해금 조건 0 — 다음 월드 대조가 공허").is_greater(0)
	assert_array(bad).override_failure_message(str(bad)).is_empty()


## @test-id CT-T08
## P4 변형 — 원형은 P5: "출시 4개 월드가 모두 표에" 부분은 표 `release_worlds`(P4 = W1 하나)로 본다. 원형(4개)은 P5가 표와 함께 늘린다.
func test_content_rules_table_covers_modules() -> void:
	var rules: Dictionary = _rules()
	var rows: Dictionary = rules.get("worlds", {})
	var mods: Dictionary = _module_dirs()
	var release: Array = rules.get("release_worlds", [])
	assert_dict(rows).override_failure_message("표 worlds 비었음").is_not_empty()
	assert_array(release).override_failure_message("표 release_worlds 비었음").is_not_empty()
	var bad: Array[String] = []
	for k: Variant in rows.keys():
		if not mods.has(String(k)):
			bad.append("표의 %s가 res://modules에 없다" % String(k))
	for r: Variant in release:
		if not rows.has(String(r)):
			bad.append("출시 월드 %s가 표에 없다" % String(r))
		if not mods.has(String(r)):
			bad.append("출시 월드 %s가 res://modules에 없다" % String(r))
	for m: Variant in mods.keys():
		if not rows.has(String(m)):
			print("CONTENT_RULES_WARNING 규칙 없음: %s (표 tests/module/content_rules.json에 행을 더한다)" % String(m))
	assert_array(bad).override_failure_message(str(bad)).is_empty()


# ================================================================================================ 도우미
func _rules() -> Dictionary:
	var d: Variant = _read_json(RULES_PATH)
	assert_bool(d is Dictionary).override_failure_message("읽지 못함: " + RULES_PATH).is_true()
	return d if d is Dictionary else {}


func _row(module_id: String) -> Dictionary:
	return (_rules().get("worlds", {}) as Dictionary).get(module_id, {})


## res://modules 아래 manifest.json이 있는 폴더 → {module_id: 폴더 경로}
func _module_dirs() -> Dictionary:
	var out: Dictionary = {}
	for dn: String in DirAccess.get_directories_at(MODULES_ROOT):
		var dir: String = MODULES_ROOT.path_join(dn)
		if FileAccess.file_exists(dir.path_join("manifest.json")):
			out[dn] = dir
	return out


## 표에도 있고 res://modules에도 있는 모듈(정렬)
func _ruled_modules() -> Array[String]:
	var rows: Dictionary = _rules().get("worlds", {})
	var out: Array[String] = []
	for k: Variant in _module_dirs().keys():
		if rows.has(String(k)):
			out.append(String(k))
	out.sort()
	assert_array(out).override_failure_message("표와 res://modules에 함께 있는 모듈 0").is_not_empty()
	return out


## 열거한 모듈을 world.json map.order 순(같으면 module_id 사전순 — DATA_MODEL §8.2)
func _modules_by_order() -> Array[String]:
	var dirs: Dictionary = _module_dirs()
	var keyed: Array = []
	for k: Variant in dirs.keys():
		var order: int = int((_world(String(dirs[k])).get("map", {}) as Dictionary).get("order", 0))
		keyed.append([order, String(k)])
	keyed.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and String(a[1]) < String(b[1])))
	var out: Array[String] = []
	for e: Array in keyed:
		out.append(String(e[1]))
	return out


## world_id → 모듈 폴더: res://modules가 먼저, 없으면 P4 견본 루트(P4 변형). 못 찾으면 ""
func _find_world_dir(world_id: String) -> String:
	var dirs: Dictionary = _module_dirs()
	if dirs.has(world_id):
		return String(dirs[world_id])
	for root: Variant in TestModuleRoots.STAND_INS.keys():
		if String(TestModuleRoots.STAND_INS[root]) != world_id:
			continue
		for dn: String in DirAccess.get_directories_at(String(root)):
			var dir: String = String(root).path_join(dn)
			if FileAccess.file_exists(dir.path_join("manifest.json")):
				return dir
	return ""


func _manifest(dir: String) -> Dictionary:
	var d: Variant = _read_json(dir.path_join("manifest.json"))
	return d if d is Dictionary else {}


func _world(dir: String) -> Dictionary:
	var d: Variant = _read_json(dir.path_join(String(_manifest(dir).get("world_file", "world.json"))))
	return d if d is Dictionary else {}


func _stage_list(module_id: String) -> Array[String]:
	var out: Array[String] = []
	for v: Variant in _manifest(String(_module_dirs()[module_id])).get("stage_list", []):
		out.append(String(v))
	return out


## stage_id(`<module>.<local>`) → stages/<local>.json 사전. 없으면 실패 + {}
func _stage(dir: String, stage_id: String) -> Dictionary:
	var path: String = dir.path_join("stages").path_join(stage_id.get_slice(".", 1) + ".json")
	var d: Variant = _read_json(path)
	assert_bool(d is Dictionary).override_failure_message("스테이지 파일을 읽지 못함: " + path).is_true()
	return d if d is Dictionary else {}


func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK:
		return null
	return j.data
