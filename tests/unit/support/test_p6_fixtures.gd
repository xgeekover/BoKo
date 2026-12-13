extends GdUnitTestSuite
## P6-T 단계 1a 견본 확인(계획 표 밖 — ID 없음). 견본이 **제품이 실제로 읽는 꼴**인지 제품 코드로 읽어 본다(눈으로 보지 않음 — 브리프 §3.1).
## ① `tests/fixtures/saves/v1/p6_optional_fields.json`(0.3.0이 쓴 v1 — DATA_MODEL v0.7.15 §12.3 새 선택 키 셋): SaveData.from_dict ok · validate 0 ·
##    키 값 · **바이트 왕복**(to_dict → JSON.stringify(d, "  ") = 파일 바이트 — SaveManager._write_primary와 같은 직렬화, R-5 "옛 빌드가 새 키를 지우지 않음"
##    + M-6) · 실제 불러오기·쓰기 길(SaveManager + 저장 대역 → `loaded` → save_now → 쓴 문서 = 견본, 시계가 쓰는 updated_at·core_version만 다름).
## ② `p6_old_level_reward_items.json`(0.2.x가 쓴 옛 저장 — 꾸미기 = 레벨 보상 id만, 정의 없이 지급 기록 Queen D-076 Q-S7): ①과 같은 읽기 +
##    꾸미기 목록 = 제품 XpTable(core/data/progression/xp_levels.json)로 그 XP의 레벨까지 `reward.items`를 모은 것 · 장착 0.
## ③ `tests/fixtures/modules/p6_bells/sample_bells`(바람방울 견본 모듈): CLI `--profile full`과 같은 조립(제품 GodotModuleProbe F1·F2 · 기준 해답 검사기 F3 ·
##    Core 카탈로그)으로 `loaded` · 오류 0 · 스테이지 모두 풀림 · 허용 경고 = 지금 Core(0.2.2)가 모르는 `$.hub.collectibles`의 WORLD_UNKNOWN_FIELD 하나뿐
##    (MODULE_SYSTEM v0.7.18 3.4.11절 끝 표 마지막 줄 — P6-PR가 읽기를 넣으면 사라진다) · 제품 프로브 SceneInspection으로 바람방울 마커 **경로**가 모두
##    허브 씬에 있고 Node3D 계열 · 원소 꼴(DATA_MODEL §8.2.2 — 지금 제품 검증기가 이 필드를 안 보므로 시험이 정본 규칙으로 직접 센다) ·
##    실제 출시 모듈과 같이 부팅해도 둘 다 등록(TestModuleRoots 규칙).
## Mock: InMemorySaveStorage · FakeClock · MemoryLogSink(①② 저장 길). 실물: SaveData · SaveManager · XpTable · ModuleValidator · GodotModuleProbe ·
##   StageSolutionChecker(HeadlessRunner) · ModuleService · WorldRegistry · ResModuleSource · Core 데이터.

const Kit := preload("res://tests/module/module_test_kit.gd")
const P6_SAVE: String = "res://tests/fixtures/saves/v1/p6_optional_fields.json"
const OLD_SAVE: String = "res://tests/fixtures/saves/v1/p6_old_level_reward_items.json"
const XP_LEVELS: String = "res://core/data/progression/xp_levels.json"
const BELLS_DIR: String = "sample_bells"
const T0: int = 1795900000
## DATA_MODEL §8.2.2 HubCollectible 마커 경로 — 마디 `^[A-Z][A-Za-z0-9]*$`, `/`로 1~4마디
const MARKER_PATH_RE: String = "^[A-Z][A-Za-z0-9]*(/[A-Z][A-Za-z0-9]*){0,3}$"
const COLLECTIBLES_MAX: int = 16
const COINS_MAX: int = 100

var _sink: MemoryLogSink


func after_test() -> void:
	if _sink != null:
		assert_array(_sink.unconsumed_errors()).override_failure_message("unconsumed BokoLog ERROR: %s" % str(_sink.unconsumed_errors())).is_empty()
	_sink = null


static func _text(path: String) -> String:
	return FileAccess.get_file_as_string(path)


static func _dict(text: String) -> Dictionary:
	var v: Variant = JSON.parse_string(text)
	return v if typeof(v) == TYPE_DICTIONARY else {}


func _read(path: String) -> SaveData:
	var r: Result = SaveData.from_dict(_dict(_text(path)))
	assert_bool(r.ok).override_failure_message("%s: %s" % [path, str(r.to_dict())]).is_true()
	assert_array(r.warnings).override_failure_message("%s warnings" % path).is_empty()
	var data: SaveData = r.value as SaveData
	assert_array(data.validate()).override_failure_message("%s validate" % path).is_empty()
	return data


## 바이트 왕복: 제품이 디스크에 쓰는 직렬화(SaveManager._write_primary — JSON.stringify(to_dict(), "  "))가 파일 바이트와 같다
func _assert_byte_round_trip(path: String, data: SaveData) -> void:
	var written: String = JSON.stringify(data.to_dict(), "  ")
	assert_bool(written == _text(path)).override_failure_message("%s: product serialization differs from the fixture bytes" % path).is_true()


## 실제 불러오기·쓰기 길: PRIMARY에 견본 → load_or_create = loaded(복구·새로 만듦·마이그레이션 아님) → save_now → 쓴 문서 = 견본(시계 칸 제외)
func _load_and_write(path: String) -> SaveManager:
	var clock := FakeClock.new(T0)
	var storage := InMemorySaveStorage.new(clock)
	storage.put_text(SaveManager.DOC, SaveStoragePort.Copy.PRIMARY, _text(path))
	_sink = MemoryLogSink.new()
	var sinks: Array[LogSinkPort] = [_sink]
	var sm := SaveManager.new(storage, clock, EventManager.new(), BokoLog.new(sinks, BokoLog.Level.DEBUG))
	var lr: SaveLoadResult = sm.load_or_create()
	assert_str(String(lr.status)).override_failure_message(path).is_equal("loaded")
	assert_int(lr.migrated_from).is_equal(0)
	assert_array(lr.errors).is_empty()
	assert_bool(lr.read_only).is_false()
	assert_int(sm.save_now(&"fixture_check")).is_equal(OK)
	var after: Dictionary = _dict(storage.get_text(SaveManager.DOC))
	var before: Dictionary = _dict(_text(path))
	assert_int(int(after.get("updated_at", 0))).is_equal(T0)
	for clock_key: String in ["updated_at", "core_version"]:   # 쓰기마다 시계·이 빌드 버전으로 바뀌는 칸(SaveManager._write_primary)
		after.erase(clock_key)
		before.erase(clock_key)
	assert_bool(after == before).override_failure_message("%s: written save differs\n after  %s\n before %s" % [path,
			JSON.stringify(after), JSON.stringify(before)]).is_true()
	return sm


func test_p6_optional_fields_fixture_is_read_and_kept() -> void:
	var data: SaveData = _read(P6_SAVE)
	assert_int(data.schema_version).is_equal(1)          # M-1: 선택 필드 추가는 v1 그대로
	assert_str(data.core_version).is_equal("0.3.0")     # 0.3.0 빌드가 쓴 저장(R-5 장면)
	var w1: Dictionary = data.worlds["adventure_island"]
	var w2: Dictionary = data.worlds["robo_factory"]
	assert_array(w1["hub_collectibles"] as Array).is_equal(["adventure_island.bell_01", "adventure_island.bell_02"])
	assert_array(w2["hub_collectibles"] as Array).is_equal(["robo_factory.bell_03"])
	# stats.hub_collectibles_total = 모든 월드의 처음 주운 바람방울 수(DATA_MODEL §11.3) — 견본 안에서 맞는다
	var picked: int = 0
	for wid: Variant in data.worlds.keys():
		picked += ((data.worlds[wid] as Dictionary).get("hub_collectibles", []) as Array).size()
	assert_int(int(data.stats["hub_collectibles_total"])).is_equal(picked)
	assert_int(int(data.stats["play_time_sec"])).is_equal(3600)
	assert_bool(data.drafts.has("adventure_island.s11")).is_true()
	_assert_byte_round_trip(P6_SAVE, data)
	var sm: SaveManager = _load_and_write(P6_SAVE)
	var pv: ProgressView = sm.get_progress_view()
	assert_int(pv.get_stat(&"hub_collectibles_total")).is_equal(3)
	assert_int(pv.get_stat(&"play_time_sec")).is_equal(3600)
	assert_array(pv.get_world_record(&"robo_factory").get("hub_collectibles", []) as Array).is_equal(["robo_factory.bell_03"])
	assert_bool(pv.has_draft(&"adventure_island.s11")).is_true()


func test_old_level_reward_items_fixture_matches_xp_levels() -> void:
	var data: SaveData = _read(OLD_SAVE)
	var table_r: Result = XpTable.from_dict(_dict(_text(XP_LEVELS)))
	assert_bool(table_r.ok).is_true()
	var table: XpTable = table_r.value as XpTable
	var level: int = table.level_for(data.xp_total)
	assert_int(level).is_equal(10)
	var want: Array = []
	for lv: int in range(1, level + 1):
		for item: Variant in (table.reward_for(lv).get("items", []) as Array):
			want.append(String(item))
	assert_array(want).is_not_empty()
	assert_array(data.cosmetics_owned).is_equal(want)        # 레벨 보상 id만, 그 순서(지급 순)
	for item: Variant in data.cosmetics_owned:
		assert_str(String(item)).starts_with("core.cos_")     # Core 꾸미기(DATA_MODEL §11 — 정의는 P6 카탈로그가 들어오며 생긴다)
	for slot: Variant in data.equipped.keys():
		assert_object(data.equipped[slot]).override_failure_message("equipped.%s" % slot).is_null()
	assert_bool(data.worlds["adventure_island"].has("hub_collectibles")).is_false()   # 옛 빌드 저장 — 새 키 없음
	assert_bool(data.stats.has("hub_collectibles_total")).is_false()
	_assert_byte_round_trip(OLD_SAVE, data)
	var sm: SaveManager = _load_and_write(OLD_SAVE)
	var pv: ProgressView = sm.get_progress_view()
	assert_array(Array(pv.get_cosmetics_owned())).is_equal(want)
	assert_int(pv.get_stat(&"hub_collectibles_total")).is_equal(0)   # 없는 선택 필드 = 기본값(DATA_MODEL §12.3)


## 제품 FULL 검증(CLI `--all --profile full`과 같은 조립 — tests/module/test_module_loading.gd MT-002와 같다)
func test_bell_sample_module_validates_full_with_product_validator() -> void:
	var b: BlockRegistry = Kit.blocks()
	var m: MechanicRegistry = Kit.mechanics()
	var keys: AssetKeyTable = Kit.asset_keys()
	var rules: ModuleScriptRules = Kit.script_rules()
	var probe := GodotModuleProbe.new(rules, null)
	probe.set_public_scene_dependencies(keys.module_scene_dependency_paths())
	var validator := ModuleValidator.new(b, m, keys, Kit.catalogs(), rules, probe, Kit.checker(b, m), null)
	var src := ResModuleSource.new(TestModuleRoots.P6_BELLS_ROOT, &"builtin", &"builtin")
	src.set_script_rules(rules)
	src.set_public_scene_dependencies(keys.module_scene_dependency_paths())
	var opts: ValidationOptions = Kit.opts(true)
	opts.is_debug_build = true
	opts.asset_stats = FileAssetStats.new()
	var rec: ModuleRecord = validator.validate_module(TestModuleRoots.P6_BELLS_ROOT.path_join(BELLS_DIR), src, opts)
	var listing: PackedStringArray = Kit.issue_lines(rec.issues)
	assert_str(String(rec.module_id)).is_equal(String(TestModuleRoots.SAMPLE_BELLS))
	assert_bool(rec.has_errors()).override_failure_message("\n".join(listing)).is_false()
	assert_array(Array(rec.solved_stages)).override_failure_message("\n".join(listing)).is_equal(Array(rec.manifest.stage_list))
	for i: ModuleIssue in rec.issues:
		# 허용 경고 하나: Core 0.2.x가 `hub.collectibles`를 모름(R-5) — P6-PR 읽기가 들어오면 이 경고도 없어야 한다
		var allowed: bool = String(i.code) == "WORLD_UNKNOWN_FIELD" and i.json_path == "$.hub.collectibles"
		assert_bool(allowed).override_failure_message("unexpected issue: %s %s %s %s" % [i.severity, i.code, i.json_path, i.message]).is_true()
	# 바람방울 마커 경로 — 제품 프로브(로드 + SceneState)가 본 허브 씬 노드 경로·타입
	var world: Dictionary = _dict(_text(TestModuleRoots.P6_BELLS_ROOT.path_join(BELLS_DIR).path_join("world.json")))
	var insp: SceneInspection = probe.probe_scene(TestModuleRoots.P6_BELLS_ROOT.path_join(BELLS_DIR).path_join(rec.manifest.entry_scene))
	assert_bool(insp != null and insp.ok).is_true()
	var bells: Array = (world["hub"] as Dictionary)["collectibles"]
	for bell: Variant in bells:
		var marker: String = String((bell as Dictionary)["marker"])
		var at: int = Array(insp.node_paths).find(marker)
		assert_int(at).override_failure_message("marker path %s not in hub scene %s" % [marker, str(insp.node_paths)]).is_greater_equal(0)
		assert_bool(ClassDB.is_parent_class(insp.node_types[at], &"Node3D")).override_failure_message(
				"%s is %s" % [marker, insp.node_types[at]]).is_true()
	probe.dispose()


## 원소 꼴(DATA_MODEL v0.7.15 §8.2.2 HubCollectible · GAME_DESIGN §7.4·§7.9) — 지금 제품 검증기가 이 필드를 보지 않으므로 정본 규칙을 직접 센다
func test_bell_sample_module_collectibles_follow_the_contract() -> void:
	var root: String = TestModuleRoots.P6_BELLS_ROOT.path_join(BELLS_DIR)
	var manifest: Dictionary = _dict(_text(root.path_join("manifest.json")))
	var world: Dictionary = _dict(_text(root.path_join("world.json")))
	var mid: String = String(manifest["module_id"])
	assert_str(mid).is_equal(String(TestModuleRoots.SAMPLE_BELLS))
	var bells: Array = (world["hub"] as Dictionary)["collectibles"]
	assert_int(bells.size()).is_equal(8)                     # 월드마다 8개(콘텐츠 규칙 GAME_DESIGN §7.9) — 검증 상한 16 안
	assert_int(bells.size()).is_less_equal(COLLECTIBLES_MAX)
	var re := RegEx.create_from_string(MARKER_PATH_RE)
	var ids: Dictionary = {}
	var markers: Dictionary = {}
	var leaf_names: Dictionary = {}
	var gated: int = 0
	for v: Variant in bells:
		var bell: Dictionary = v
		for k: Variant in bell.keys():
			assert_bool(String(k) in ["collectible_id", "marker", "coins", "visible_when"]).override_failure_message(str(k)).is_true()
		var cid: String = String(bell["collectible_id"])
		assert_str(cid).starts_with(mid + ".")              # ID_FOREIGN_NAMESPACE 아님
		assert_bool(ids.has(cid)).is_false()                 # ID_DUPLICATE 아님
		ids[cid] = true
		var marker: String = String(bell["marker"])
		assert_object(re.search(marker)).override_failure_message(marker).is_not_null()   # WORLD_BAD_VALUE 아님
		assert_bool(markers.has(marker)).is_false()
		markers[marker] = true
		leaf_names[marker.get_file()] = int(leaf_names.get(marker.get_file(), 0)) + 1
		assert_float(float(bell["coins"])).is_equal(float(int(bell["coins"])))   # 정수(WORLD_NOT_INTEGER 아님)
		assert_int(int(bell["coins"])).is_equal(5)          # GAME_DESIGN §7.4 값
		assert_bool(int(bell["coins"]) >= 0 and int(bell["coins"]) <= COINS_MAX).is_true()
		if bell.has("visible_when"):
			gated += 1
			for req: Variant in ((bell["visible_when"] as Dictionary)["requires"] as Array):
				assert_bool(String((req as Dictionary).get("stage_id", "")) in (manifest["stage_list"] as Array)).is_true()
	assert_int(gated).is_equal(1)
	assert_int(int(leaf_names.get("B1", 0))).is_equal(2)   # 같은 이름 B1이 다른 경로 둘(MT-048 "문제 0" 경우)
	var depths: Array = []
	for mk: Variant in markers.keys():
		depths.append(String(mk).split("/").size())
	assert_bool(1 in depths and 2 in depths and 3 in depths).is_true()   # 최상위 · 묶음 · 3마디 경로가 모두 있다


## 실제 출시 루트와 같이 부팅(BOOT 조립 — 해답 검사 없음): 견본이 실제 월드를 밀어내지 않고 둘 다 등록, 지도 순서 맨 뒤
func test_bell_sample_module_boots_next_to_real_modules() -> void:
	var roots: Array[String] = TestModuleRoots.filter([TestModuleRoots.REAL_ROOT, TestModuleRoots.P6_BELLS_ROOT])
	assert_bool(TestModuleRoots.P6_BELLS_ROOT in roots).is_true()
	var sources: Array[ModuleSourcePort] = []
	for s: Variant in TestModuleRoots.sources(roots):
		sources.append(s as ModuleSourcePort)
	var worlds := WorldRegistry.new()
	var svc := ModuleService.new(sources, Kit.validator(null, false), worlds, null, null, null, null, ModuleServiceOptions.new())
	svc.discover_all()
	var rec: ModuleRecord = svc.get_record(TestModuleRoots.SAMPLE_BELLS)
	assert_object(rec).is_not_null()
	assert_str(String(rec.report_status())).override_failure_message(str(Kit.listing(rec))).is_equal("loaded")
	var want: PackedStringArray = TestModuleRoots.ids_of(roots)
	assert_int(worlds.world_count()).is_equal(want.size())
	for rid: String in TestModuleRoots.release_worlds():
		assert_str(String(svc.get_record(StringName(rid)).report_status())).is_equal("loaded")
	var order: Array[String] = []
	for rw: RegisteredWorld in worlds.list_worlds():   # 정렬 = map.order → module_id(DATA_MODEL §8.2)
		order.append(String(rw.module_id))
	assert_str(order[order.size() - 1]).is_equal(String(TestModuleRoots.SAMPLE_BELLS))
