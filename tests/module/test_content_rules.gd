extends GdUnitTestSuite
## CT — 모듈별 콘텐츠 규칙(TEST_PLAN §3.15 · X15, P4-C). Core 검증기는 R-8(core·presentation 안 module_id 문자열 금지) 때문에 "W1 보드 ≤ 8×8"처럼
## 월드마다 다른 규칙을 볼 수 없다 → tests 계층(LC-T08 예외)이 본다. 규칙 값은 코드에 박지 않고 표 `content_rules.json`(module_id → 값)에서 읽고,
## 모듈은 `res://modules`를 **열거**한다(표에 없는 새 모듈 = 경고 1줄, 실패 아님). 모든 판정은 "본 것이 0개면 실패"로 공허 통과를 막는다.
## 파일만 읽는다(JSON) — 씬·스크립트를 load()하지 않는다.

const RULES_PATH: String = "res://tests/module/content_rules.json"
const MODULES_ROOT: String = "res://modules"
## (P5-I 원형 — VR-4, PHASE5_PLAN 부록 B) 표 = 출시 4개 월드 행(W2~W4 = 병합 뒤 시험 PR, TEST_PLAN §3.15 정책) · 다음 월드·해금 조건 스테이지는
## `res://modules`에서만 찾는다(P4 변형의 견본 대체 루트 — 견본 W2 `p4_w2/sample_w2` — 를 지웠다: 실제 모듈이 없으면 CT-T07이 실패한다).
## 시험마다 `CT_SEEN <ID> …` 한 줄(본 월드·스테이지·칸·비교 수 — 공허 통과가 아님을 로그로 남긴다, PHASE5_NOTES_I).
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
	print("CT_SEEN CT-T01 worlds=%d stages=%d bad=%d" % [_ruled_modules().size(), seen, bad.size()])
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
	print("CT_SEEN CT-T02 worlds=%d cells=%d bad=%d" % [_ruled_modules().size(), cells, bad.size()])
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
	print("CT_SEEN CT-T03 worlds=%d table=%d listed=%d bad=%d" % [_ruled_modules().size(), table_total, listed_total, bad.size()])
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
	print("CT_SEEN CT-T04 worlds=%d intro_stages=%d bad=%d" % [_ruled_modules().size(), seen, bad.size()])
	assert_int(seen).override_failure_message("본 도입·연습 스테이지 0").is_greater(0)
	assert_array(bad).override_failure_message(str(bad)).is_empty()


## @test-id CT-T05
## (P5-I0 — Queen D-098 CR-C4-2) "새 블록" = GAME_DESIGN §5.1 원칙 1 그대로: 블록 수에 안 세는 숫자 칩(`counts_as_block = false` —
## Core 블록 표 blocks.json, 지금 `value_number` 하나 — CE BD-3·BD-6)은 새 블록으로 세지 않는다. 표에서 읽어 고정 목록을 두지 않는다
func test_new_blocks_per_stage() -> void:
	var known: Dictionary = {}                     # 앞 월드·앞 스테이지 팔레트에 나온 블록(map.order 순)
	var introduced: int = 0
	var two_new: int = 0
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
			if fresh.size() == 2:
				two_new += 1
			if fresh.size() >= 3:
				bad.append("%s 새 블록 %d개 %s" % [sid, fresh.size(), str(fresh)])
			elif fresh.size() == 2 and String(reasons.get(sid, "")).strip_edges().is_empty():
				bad.append("%s 새 블록 2개 %s인데 표 two_new_blocks_reason 사유 없음" % [sid, str(fresh)])
			elif fresh.size() != 2 and reasons.has(sid):
				bad.append("%s 표에 2개 사유가 있는데 새 블록은 %d개" % [sid, fresh.size()])
	print("CT_SEEN CT-T05 worlds=%d introduced=%d two_new=%d chips=%s bad=%d" % [ruled.size(), introduced, two_new, str(chips.keys()), bad.size()])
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
	print("CT_SEEN CT-T06 worlds=%d goals_met_stages=%d bad=%d" % [_ruled_modules().size(), seen, bad.size()])
	assert_int(seen).override_failure_message("표 goals_met_stages로 본 스테이지 0").is_greater(0)
	assert_array(bad).override_failure_message(str(bad)).is_empty()


## @test-id CT-T07
## (P5-I 원형) 입력 = 실제 W1~W4 world.json(`res://modules` — 견본 대체 루트 없음). 표 행의 자기 해금(`unlock_rule`)과 다음 월드 해금
## (`next_world.unlock_rule`)을 world.json과 대조하고, 스테이지를 가리키는 조건이 도전 스테이지(`kind: challenge`)를 참조하지 않는지 그 스테이지
## 파일을 열어 본다(D-019). 표끼리도 맞는지: 행 A의 next_world = B이면 표 B의 unlock_rule = A의 next_world.unlock_rule(같은 사슬을 두 번 적었다).
func test_next_world_unlock_matches_table() -> void:
	var compared: int = 0
	var stage_refs: int = 0
	var next_pairs: int = 0
	var bad: Array[String] = []
	var ruled: Array[String] = _ruled_modules()
	for mid: String in ruled:
		var row: Dictionary = _row(mid)
		var pairs: Array = [[mid, _module_dirs()[mid], row.get("unlock_rule", null)]]
		var nxt: Variant = row.get("next_world", null)
		if nxt is Dictionary:
			var nid: String = String((nxt as Dictionary).get("world_id", ""))
			var ndir: String = _find_world_dir(nid)
			if ndir.is_empty():
				bad.append("%s: 다음 월드 %s를 res://modules에서 찾지 못함" % [mid, nid])
			else:
				pairs.append([nid, ndir, (nxt as Dictionary).get("unlock_rule", null)])
				next_pairs += 1
			if ruled.has(nid) and _row(nid).get("unlock_rule", null) != (nxt as Dictionary).get("unlock_rule", null):
				bad.append("표 %s.next_world.unlock_rule %s ≠ 표 %s.unlock_rule %s" % [mid, JSON.stringify((nxt as Dictionary).get("unlock_rule")),
						nid, JSON.stringify(_row(nid).get("unlock_rule"))])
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
	print("CT_SEEN CT-T07 worlds=%d compared=%d next_world=%d stage_refs=%d bad=%d" % [ruled.size(), compared, next_pairs, stage_refs, bad.size()])
	assert_int(compared).override_failure_message("대조한 해금 규칙 0").is_greater(0)
	assert_int(next_pairs).override_failure_message("다음 월드 대조 0 — 사슬을 보지 않았다").is_greater(0)
	assert_int(stage_refs).override_failure_message("스테이지를 가리키는 해금 조건 0 — 다음 월드 대조가 공허").is_greater(0)
	assert_array(bad).override_failure_message(str(bad)).is_empty()


## @test-id CT-T08
## (P5-I 원형) "출시 4개 월드가 모두 표에" = 표 `release_worlds`(출시 4개 — E-13)가 모두 표 행에 있고 `res://modules`에 있다 · 표 행 ⊆ 열거한 모듈 ·
## 표에 없는 모듈 = 경고 한 줄(G-3 리허설 다섯째 월드 — 실패 아님)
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
	var unruled: int = 0
	for m: Variant in mods.keys():
		if not rows.has(String(m)):
			unruled += 1
			print("CONTENT_RULES_WARNING 규칙 없음: %s (표 tests/module/content_rules.json에 행을 더한다)" % String(m))
	print("CT_SEEN CT-T08 rows=%d release=%d modules=%d unruled=%d bad=%d" % [rows.size(), release.size(), mods.size(), unruled, bad.size()])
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


## world_id → res://modules 안 모듈 폴더(원형 — 견본 대체 루트 없음). 못 찾으면 ""
func _find_world_dir(world_id: String) -> String:
	return String(_module_dirs().get(world_id, ""))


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
