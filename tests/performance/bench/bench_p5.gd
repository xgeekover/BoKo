extends RefCounted
## P5 측정 공용 도우미(P5-M — PERFORMANCE_PLAN §7.1 BENCH-03·05·08 · §8 PT-01·PT-02·PT-04 · §10.1 P5 행). 벤치 장면 bench_worlds·bench_boot·
## bench_worldmap과 시험이 부른다(정적 함수만 — 상태 없음). 게임 코드는 고치지 않는다(Core 동결 — 제품 공개 API·저장 형식만 쓴다).
##
## **모듈 묶음**(--modules=<set> — 실행기 인수, 머리 주석은 bench_runner.gd):
##   · real      = res://modules(제품 4개 월드 — 제품 조립의 기본 루트 그대로)
##   · rehearsal = real + REHEARSAL_ROOT(리허설 모듈 `sky_garden`의 **복사본** — 원본 docs/module-system/examples/sky_garden/을 그대로 옮기고
##                 가져오기가 만든 .import만 더한 것. 벤치 빌드 프리셋이 tests/performance/*만 넣으므로 이 자리에 둔다. 원본과 같은지는
##                 tests/performance/test_p5_fixtures.gd가 본다). 이미 res://modules/sky_garden이 있으면(게이트 리허설 작업 트리) 루트를 더하지
##                 않는다 — 같은 module_id가 둘이면 둘 다 격리된다(DATA_MODEL §2.3)
##   · map       = real + MAP_ROOT(월드맵 견본 4개 perf_map_a~d — tests/performance/fixtures/gen_perf_map.py가 sky_garden에서 이름만 바꿔 만든다,
##                 BENCH-03 "섬 8개 = 4 + 견본 4")
## **벤치 저장**(seed_save): 실행마다 비운 벤치 저장 루트에, 제품 저장소(FileSaveStorage)로 "앞 월드를 모두 ★3으로 끝낸" 저장을 둔다 — 모든 스테이지·
##   월드가 열려 가장 큰·작은 보드로 바로 들어갈 수 있게(릴리스 템플릿 벤치 빌드는 --unlock-all이 듣지 않는다 — 디버그 빌드 전용). 끝낸 월드 =
##   그 월드의 미션 완료·스테이지 완료(★3, 기준 해답 블록·명령 수)·첫 진입 기록(오프닝 컷신은 이야기 시간이지 로딩이 아니다 — P4 bench_transition ①와
##   같은 까닭) · 본 블록 = 모든 팔레트 · 본 안내 = 모든 스테이지 튜토리얼 + 한 단계 말풍선. 견본 월드(map)는 열림만(끝내지 않음 — 새 섬).
##   자동 대리 점검의 worlds_done 저장(tools/development/auto_playcheck/p4_main.gd — 벤치 빌드에 없는 폴더라 부르지 않고 같은 꼴을 여기 다시 쓴다)과 같은 칸.

const REAL_ROOT: String = "res://modules"
const REHEARSAL_ROOT: String = "res://tests/performance/fixtures/rehearsal"
const MAP_ROOT: String = "res://tests/performance/fixtures/map_samples"
const REHEARSAL_ID: String = "sky_garden"
const SETS: PackedStringArray = ["real", "rehearsal", "map"]
const SHADER_CACHE_DIR: String = "user://shader_cache"
const STEP_TIP: String = "step_mode"               # = CodingEditorScreen.STEP_TIP_ID(벤치는 presentation 상수를 직접 쓴다 — 아래 seed_save)


## 모듈 묶음 → 모듈 루트 목록(머리 주석). 모르는 이름 = real
static func module_roots(set_name: String) -> PackedStringArray:
	var roots := PackedStringArray([REAL_ROOT])
	if set_name == "rehearsal":
		if not DirAccess.dir_exists_absolute(REAL_ROOT.path_join(REHEARSAL_ID)):
			roots.append(REHEARSAL_ROOT)
	elif set_name == "map":
		roots.append(MAP_ROOT)
	return roots


static func normalize_set(set_name: String) -> String:
	return set_name if SETS.has(set_name) else "real"


static func read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v as Dictionary if v is Dictionary else {}


## 루트들의 월드 모듈(content_kind world) → [{id, dir, order, world, manifest, root}] (map.order 순 — 같으면 id 순). 파일만 읽는다(로드 없음)
static func list_modules(roots: PackedStringArray) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for root: String in roots:
		if not DirAccess.dir_exists_absolute(root):
			continue
		for d: String in DirAccess.get_directories_at(root):
			var dir: String = root.path_join(d)
			var man: Dictionary = read_json(dir.path_join("manifest.json"))
			if String(man.get("content_kind", "")) != "world":
				continue
			var w: Dictionary = read_json(dir.path_join(String(man.get("world_file", "world.json"))))
			if w.is_empty():
				continue
			var mp: Dictionary = w.get("map", {}) as Dictionary if w.get("map", null) is Dictionary else {}
			out.append({"id": String(man.get("module_id", d)), "dir": dir, "order": int(mp.get("order", 0)), "world": w, "manifest": man,
					"root": root})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["order"]) < int(b["order"]) or (int(a["order"]) == int(b["order"]) and String(a["id"]) < String(b["id"])))
	return out


static func stage_json(mod: Dictionary, stage_id: String) -> Dictionary:
	var local: String = stage_id.get_slice(".", 1) if stage_id.contains(".") else stage_id
	return read_json(String(mod["dir"]).path_join("stages/%s.json" % local))


static func mission_stage_ids(mod: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for m: Variant in ((mod["world"] as Dictionary).get("missions", []) as Array):
		for s: Variant in ((m as Dictionary).get("stage_ids", []) as Array):
			out.append(String(s))
	return out


## ★3 성공 기준 해답의 expect(없으면 {})
static func reference_expect(stage: Dictionary) -> Dictionary:
	for sol: Variant in stage.get("reference_solutions", []):
		var ex: Dictionary = (sol as Dictionary).get("expect", {}) as Dictionary
		if bool(ex.get("success", false)) and int(ex.get("stars", 0)) == 3:
			return ex
	return {}


## 벤치 저장(머리 주석): 저장 루트에 저장 문서를 둔다(있던 것은 벤치가 먼저 비운다). done = 끝낸 월드 id 집합(그 밖 월드 = 열림만).
## tip_id = TutorialDirector.seen_id 꼴의 함수(stage_id → StringName) — 벤치 장면이 넘긴다(이 파일은 presentation 클래스를 모른 채 시험이 부를 수
## 있게). 반환 = 쓰기 결과(OK = 0)
static func seed_save(save_root: String, now_unix: int, mods: Array[Dictionary], done: Dictionary, tip_id: Callable) -> int:
	var d: SaveData = SaveData.create_default(now_unix)
	var seen: Dictionary = {}
	var tips: Dictionary = {STEP_TIP: true}
	for mod: Dictionary in mods:
		var wid: String = String(mod["id"])
		if not done.has(wid):
			d.worlds[wid] = {"unlocked": true, "completed": false, "completed_at": null, "first_entered_at": null}
			continue
		for m: Variant in ((mod["world"] as Dictionary).get("missions", []) as Array):
			var md: Dictionary = m as Dictionary
			d.missions[String(md.get("mission_id", ""))] = {"state": "completed", "accepted_at": now_unix, "completed_at": now_unix,
					"current_stage_id": null, "intro_seen": true}
			for sid: Variant in (md.get("stage_ids", []) as Array):
				var st: Dictionary = stage_json(mod, String(sid))
				var ex: Dictionary = reference_expect(st)
				d.stages[String(sid)] = {"completed": true, "best_stars": 3, "best_blocks": int(ex.get("blocks_used", 0)),
						"best_commands": int(ex.get("commands_executed", 0)), "attempts": 0, "first_cleared_at": now_unix,
						"gems_collected": [], "hints_used_max_level": 0}
				for b: Variant in ((st.get("palette", {}) as Dictionary).get("blocks", []) as Array):
					seen[String(b)] = true
				if tip_id.is_valid():
					tips[String(tip_id.call(StringName(String(sid))))] = true
		d.worlds[wid] = {"unlocked": true, "completed": true, "completed_at": now_unix, "first_entered_at": now_unix}
	d.ui_state = {"tutorial_done": true, "seen_blocks": seen.keys(), "seen_tips": tips.keys()}
	var storage := FileSaveStorage.new(save_root, SystemClock.delay_msec)
	return storage.write_text_atomic(SaveManager.DOC, JSON.stringify(d.to_dict(), "  "), SaveStoragePort.FP_ABSENT)


## 보드 칸 수(가로 × 세로) — StageDefinition 원본의 board.size
static func board_cells(st: StageDefinition) -> int:
	if st == null:
		return 0
	var b: Dictionary = st.to_dict().get("board", {}) as Dictionary
	var size: Array = b.get("size", []) as Array if b.get("size", null) is Array else []
	return int(size[0]) * int(size[1]) if size.size() >= 2 else 0


## 엔티티 수(스테이지 원본 최상위 entities)
static func entity_count(st: StageDefinition) -> int:
	if st == null:
		return 0
	var d: Dictionary = st.to_dict()
	return (d.get("entities", []) as Array).size() if d.get("entities", null) is Array else 0


## PT-02 "가장 큰 보드 1 + 가장 작은 1": 칸 수 최대(같으면 엔티티 많은 것, 그래도 같으면 앞 순서) · 칸 수 최소(같으면 앞 순서, 큰 것과 다르게).
## stages = 그 월드 스테이지(목록 순서) → {big, small, big_cells, small_cells}
static func pick_stages(stages: Array[StageDefinition]) -> Dictionary:
	var big: StageDefinition = null
	var small: StageDefinition = null
	for st: StageDefinition in stages:
		var c: int = board_cells(st)
		if big == null or c > board_cells(big) or (c == board_cells(big) and entity_count(st) > entity_count(big)):
			big = st
	for st2: StageDefinition in stages:
		if st2 == big:
			continue
		if small == null or board_cells(st2) < board_cells(small):
			small = st2
	return {"big": String(big.stage_id) if big != null else "", "small": String(small.stage_id) if small != null else "",
			"big_cells": board_cells(big), "small_cells": board_cells(small)}


## 지금 사용자 폴더의 셰이더 캐시 파일 수(MC-7 — 첫 컴파일 끊김을 읽을 때 캐시가 비어 있었나). 폴더가 없으면 0
static func shader_cache_files(path: String = SHADER_CACHE_DIR) -> int:
	var d: DirAccess = DirAccess.open(path)
	if d == null:
		return 0
	var n: int = d.get_files().size()
	for sub: String in d.get_directories():
		n += shader_cache_files(path.path_join(sub))
	return n


## 지도 순서(map.order)로 다음 월드(마지막이면 처음으로). ids = 등록된 월드 id(지도 순)
static func next_world(ids: Array[String], world: String) -> String:
	var i: int = ids.find(world)
	if i < 0 or ids.size() < 2:
		return ""
	return ids[(i + 1) % ids.size()]
