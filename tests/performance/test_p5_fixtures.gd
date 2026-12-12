extends GdUnitTestSuite
## P5-M 측정 견본·도우미 시험(계획 표 밖 — ID 없음). 성능 수치 확인이 아니다.
## ① 리허설 복사본(tests/performance/fixtures/rehearsal/sky_garden)이 원본 예제(docs/module-system/examples/sky_garden)와 바이트까지 같은가
##    (가져오기가 만든 .import만 다르다 — 벤치 빌드 프리셋은 tests/performance/*만 넣어 원본 자리를 쓸 수 없다, bench_p5.gd 머리 주석)
## ② 월드맵 견본 perf_map_a~d가 생성기(gen_perf_map.py — 실물, python3 -I 하위 프로세스)의 출력과 같은가(손으로 고치지 않았나)
## ③ 모듈 묶음(real · rehearsal · map)의 루트·월드 수·지도 순서, 지도 순서 다음 월드(마지막 → 처음)
## ④ 벤치 저장(seed_save — 제품 FileSaveStorage로 씀)이 끝낸 월드·★3 스테이지·견본 열림을 담고 제품 SaveData로 다시 읽히는가

const BenchP5 := preload("res://tests/performance/bench/bench_p5.gd")
const DOCS_SKY: String = "res://docs/module-system/examples/sky_garden"
const COPY_SKY: String = "res://tests/performance/fixtures/rehearsal/sky_garden"
const MAP_ROOT: String = "res://tests/performance/fixtures/map_samples"
const GEN: String = "tests/performance/fixtures/gen_perf_map.py"
const OUT_REL: String = "test/p5_fixtures"


static func _files(root: String, rel: String = "") -> PackedStringArray:
	var out := PackedStringArray()
	var dir: String = root.path_join(rel) if not rel.is_empty() else root
	for f: String in DirAccess.get_files_at(dir):
		if not f.ends_with(".import"):
			out.append(rel.path_join(f) if not rel.is_empty() else f)
	for d: String in DirAccess.get_directories_at(dir):
		out.append_array(_files(root, rel.path_join(d) if not rel.is_empty() else d))
	out.sort()
	return out


func _assert_same_tree(a: String, b: String) -> void:
	var fa: PackedStringArray = _files(a)
	assert_array(Array(fa)).is_equal(Array(_files(b)))
	for f: String in fa:
		var ba: PackedByteArray = FileAccess.get_file_as_bytes(a.path_join(f))
		var bb: PackedByteArray = FileAccess.get_file_as_bytes(b.path_join(f))
		assert_bool(ba == bb).override_failure_message("differs: %s" % f).is_true()


func test_rehearsal_copy_matches_docs_example() -> void:
	var docs_abs: String = ProjectSettings.globalize_path(DOCS_SKY)
	assert_bool(DirAccess.dir_exists_absolute(docs_abs)).is_true()
	_assert_same_tree(docs_abs, ProjectSettings.globalize_path(COPY_SKY))
	assert_bool(FileAccess.file_exists(COPY_SKY.path_join("assets/ui/thumbnail.png.import"))).is_true()   # 벤치 빌드에 썸네일이 들어간다


func test_map_samples_match_generator() -> void:
	var out_dir: String = SubprocessRunner.fresh_dir(OUT_REL)
	var argv := PackedStringArray(["python3", "-I", SubprocessRunner.repo_root().path_join(GEN), ProjectSettings.globalize_path(DOCS_SKY), out_dir])
	var r: Dictionary = SubprocessRunner.run(argv, 60)
	assert_int(int(r["exit"])).override_failure_message(String(r["output"])).is_equal(0)
	for letter: String in ["a", "b", "c", "d"]:
		var mid: String = "perf_map_" + letter
		_assert_same_tree(out_dir.path_join(mid), ProjectSettings.globalize_path(MAP_ROOT.path_join(mid)))
		assert_bool(FileAccess.file_exists(MAP_ROOT.path_join(mid).path_join("assets/ui/thumbnail.png.import"))).is_true()
	SubprocessRunner.remove_tree(out_dir)


## 실제 모듈 수는 res://modules를 읽어 정한다 — G-3 플러그 리허설(sky_garden을 modules/에 꽂음)에서도 같은 결과여야 한다(PR1 · P5-M N-5M-11)
func test_module_sets_and_map_order() -> void:
	var plugged: bool = DirAccess.dir_exists_absolute("res://modules/" + BenchP5.REHEARSAL_ID)
	assert_array(Array(BenchP5.module_roots("real"))).is_equal(["res://modules"])
	if plugged:                                      # 이미 꽂혀 있으면 리허설 복사본 루트를 더하지 않는다(같은 id 둘 = 둘 다 격리)
		assert_array(Array(BenchP5.module_roots("rehearsal"))).is_equal(["res://modules"])
	else:
		assert_array(Array(BenchP5.module_roots("rehearsal"))).is_equal(["res://modules", BenchP5.REHEARSAL_ROOT])
	assert_array(Array(BenchP5.module_roots("map"))).is_equal(["res://modules", BenchP5.MAP_ROOT])
	assert_str(BenchP5.normalize_set("nope")).is_equal("real")
	var real_ids: Array[String] = []
	for m0: Dictionary in BenchP5.list_modules(BenchP5.module_roots("real")):
		real_ids.append(String(m0["id"]))
	assert_array(real_ids.slice(0, 4)).is_equal(["adventure_island", "robo_factory", "mystery_forest", "space_adventure"])
	var ids: Array[String] = []
	for m: Dictionary in BenchP5.list_modules(BenchP5.module_roots("map")):
		ids.append(String(m["id"]))
	var want: Array[String] = real_ids.duplicate()
	want.append_array(["perf_map_a", "perf_map_b", "perf_map_c", "perf_map_d"])
	assert_array(ids).is_equal(want)
	var reh: Array[String] = []
	for m2: Dictionary in BenchP5.list_modules(BenchP5.module_roots("rehearsal")):
		reh.append(String(m2["id"]))
	assert_array(reh).is_equal(["adventure_island", "robo_factory", "mystery_forest", "space_adventure", "sky_garden"])
	assert_str(BenchP5.next_world(reh, "space_adventure")).is_equal("sky_garden")
	assert_str(BenchP5.next_world(reh, "sky_garden")).is_equal("adventure_island")
	var one: Array[String] = ["adventure_island"]
	assert_str(BenchP5.next_world(one, "adventure_island")).is_empty()


func test_seed_save_marks_done_worlds_and_reads_back() -> void:
	var root: String = "user://" + OUT_REL + "_save/"
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(root))
	var mods: Array[Dictionary] = BenchP5.list_modules(BenchP5.module_roots("map"))
	var done: Dictionary = {"adventure_island": true, "robo_factory": true, "mystery_forest": true, "space_adventure": true}
	var err: int = BenchP5.seed_save(root, 1_800_000_000, mods, done, func(sid: StringName) -> StringName: return StringName("tutorial:" + String(sid)))
	assert_int(err).is_equal(OK)
	var rr: StorageReadResult = FileSaveStorage.new(root).read_text(SaveManager.DOC)
	assert_str(String(rr.status)).is_equal("ok")
	var parsed: Result = SaveData.from_dict(JSON.parse_string(rr.text) as Dictionary)   # 제품 읽기 길(정규화)
	assert_bool(parsed.ok).override_failure_message(str(parsed.error)).is_true()
	var data: SaveData = parsed.value as SaveData
	assert_bool(bool((data.worlds["mystery_forest"] as Dictionary)["completed"])).is_true()
	assert_bool(bool((data.worlds["perf_map_a"] as Dictionary)["unlocked"])).is_true()
	assert_bool(bool((data.worlds["perf_map_a"] as Dictionary)["completed"])).is_false()
	assert_int(int((data.stages["robo_factory.s10"] as Dictionary)["best_stars"])).is_equal(3)
	assert_bool(data.stages.has("perf_map_a.s01")).is_false()
	assert_str(String((data.missions["space_adventure.m04"] as Dictionary)["state"])).is_equal("completed")
	assert_bool(bool(data.ui_state["tutorial_done"])).is_true()
	assert_bool((data.ui_state["seen_tips"] as Array).has("tutorial:adventure_island.s01")).is_true()
	SubprocessRunner.remove_tree(ProjectSettings.globalize_path(root))
