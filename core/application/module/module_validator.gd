class_name ModuleValidator
extends RefCounted
## 모듈 하나 검증(MODULE_SYSTEM §3 — 오류 코드 이름은 §3.4 표 그대로). 부팅·CLI·테스트가 같은 코드를 쓴다(P-1).
## 그룹(§3.2): G0 인벤토리 → G1 어휘 → G2·G3 manifest → G1·G2 world·stage·locale → G4 ID → G5 참조 → G6 월드 일관성 →
##   G7 스테이지 규칙(StageRules — domain) → G9 로컬라이즈 → G10 보안(S-2·S-4 ScriptSourceScanner · 씬 의존·SceneTextScanner · .import) →
##   (FULL) F1 씬 로드·마커(ModuleProbePort) · F2 훅 스크립트 로드(S-5·S-6) · F3 기준 해답(StageSolutionChecker) · F4 진행 도달성·로케일 심화·
##   자산 예산. Phase 1 = manifest·world 수준(P1-D N-D06), 나머지 = P4-M. 모듈 스크립트·씬은 로드하지 않는다(BOOT — BRIEF §8 B2):
##   로드는 FULL의 F1·F2에서 텍스트 보안 검사를 통과한 builtin만, 포트 뒤에서.
## 단락(P-5): manifest를 못 읽거나 신원이 틀리면 즉시 끝. BOOT는 오류가 난 그룹을 마친 뒤 멈춘다, FULL은 끝까지 모은다.
## 어휘 문제 상한(U-MS-19 — Queen Q-P4-13): 파일당 처음 200개 + "나머지 n개 생략" 경고 1줄(그 파일의 201번째 문제 코드, 심각도 warning).

const MANIFEST_FILE: String = "manifest.json"
const MAX_MANIFEST_BYTES: int = 262144     # 256 KiB (DATA_MODEL §1.5)
const MAX_WORLD_BYTES: int = 262144
const MAX_STAGE_BYTES: int = 524288        # 512 KiB
const MAX_LOCALE_BYTES: int = 1048576      # 1 MiB
const LOCALE_FORMAT: String = "boko.locale"
const LOCALE_KEYS: Array[String] = ["format", "schema_version", "locale", "namespace", "messages"]
const MAX_LEX_ISSUES_PER_FILE: int = 200   # U-MS-19
# --- G0 인벤토리(MODULE_SYSTEM §2.1) ---
const MAX_FILES: int = 4096
## 최상위 허용 파일 — 모두 파일 이름 규칙(FILE_BAD_NAME `^[a-z0-9_][a-z0-9_.-]*$`)에 맞는 소문자. third_party.md = 모듈 자산 대장(선택 — P6-I1, Queen D-120 Q-F3-1).
## (P7-O3 BUG-0088) 예전 목록의 대문자 `README.md` · `CREDITS.md` · `LICENSE.txt`는 이름 규칙 오류라 둘 수 없었다(허용 목록과 규칙이 서로 어긋남) → 소문자로. 대문자 이름은 지금처럼 오류
const TOP_FILES: Array[String] = ["manifest.json", "readme.md", "credits.md", "license.txt", "third_party.md"]
const DIR_EXTS: Dictionary = {
	"stages": ["json"],
	"scenes": ["tscn", "scn", "tres", "res"],
	"assets": ["png", "webp", "jpg", "jpeg", "svg", "glb", "gltf", "bin", "ogg", "wav", "mp3", "tres", "res"],
	"locales": ["json"],
	"scripts": ["gd"],
}
const SIDECAR_EXTS: Array[String] = ["import", "uid"]
## `remap`(P4-FS — RA-01, Queen D-086): 엔진은 load(p) 때 `p.remap` 의 path 로 **다른 파일**을 로드한다 — 원본 트리에서는 언제나 금지.
## (내보낸 빌드의 `.remap` 은 내보내기 도구가 만든 것이고 ResourceLoader.list_directory 가 원래 이름에 합쳐 보여 주므로 여기 오지 않는다.)
## 글꼴 아홉(P8-N · D-180 — PRD REQ-MOD-910 Must: 글꼴은 Core가 소유, 모듈에 있으면 거부): 전에는 FILE_UNEXPECTED 경고만 내고 적재됐다
const FORBIDDEN_EXTS: Array[String] = ["cs", "gdextension", "gdnlib", "dll", "so", "dylib", "framework", "exe", "app", "bat", "cmd",
		"sh", "ps1", "py", "js", "pck", "zip", "gdc", "gdshader", "gdshaderinc", "shader", "remap",
		"ttf", "otf", "woff", "woff2", "ttc", "otc", "pfb", "pfm", "fnt"]
const SCENE_FILE_EXTS: Array[String] = ["tscn", "scn", "tres", "res"]
const TEXT_SCENE_EXTS: Array[String] = ["tscn", "tres"]
const PROBE_SCENE_EXTS: Array[String] = ["tscn", "scn", "glb", "gltf"]
const SCRIPT_DEP_EXTS: Array[String] = ["gd", "gdc", "cs"]
const IMPORTED_ASSET_EXTS: Array[String] = ["png", "webp", "jpg", "jpeg", "svg", "glb", "gltf", "ogg", "wav", "mp3"]
# --- F4 자산 예산(값 = PERFORMANCE_PLAN — MODULE_SYSTEM §3.10) ---
const ASSET_BUDGET_BYTES: int = 8388608     # 8 MiB
const TEXTURE_BUDGET_PX: int = 2048
const MODULE_BUDGET_BYTES: int = 67108864   # 64 MiB
const THUMBNAIL_SIZE: Vector2i = Vector2i(512, 288)
const IMAGE_EXTS: Array[String] = ["png", "webp", "jpg", "jpeg", "svg"]
## 허브 상태 소품의 잠금 조건 필드(DATA_MODEL §8.2.2 — hidden_when = P5 선택 필드, v0.7.11). 대상 참조 검사(G5)·세트 검사가 같은 목록을 돈다
const STATE_PROP_CONDITIONS: Array[String] = ["visible_when", "hidden_when"]

var _blocks: BlockRegistry
var _mechanics: MechanicRegistry
var _asset_keys: AssetKeyTable
var _core_catalogs: CoreCatalogIndex
var _script_rules: ModuleScriptRules
var _probe: ModuleProbePort
var _solutions: StageSolutionChecker
var _logger: BokoLog


## 생성자 = MODULE_SYSTEM §5.2 계약 시그니처(P4 단계 0 — Queen D-074 계약 변경 AD-4).
## null 허용(그 대조를 건너뛴다 — Core 데이터 없이 도는 단위 시험): asset_keys(REF_UNKNOWN_CORE_ASSET_KEY·씬 의존 공개 Core 경로) ·
## core_catalogs(Core 번역 키·표현 값 목록·학습 분류 — CoreCatalogIndex) · script_rules(S-4·씬 텍스트 규칙·hook_bases) · blocks(팔레트·프로그램) ·
## probe(FULL F1·F2 — 없으면 그 묶음을 켜지 않는다) · solutions(FULL F3 — 없으면 F3 생략). mechanics가 없으면 G7을 건너뛴다.
func _init(blocks: BlockRegistry, mechanics: MechanicRegistry, asset_keys: AssetKeyTable,
		core_catalogs: CoreCatalogIndex, script_rules: ModuleScriptRules,
		probe: ModuleProbePort, solutions: StageSolutionChecker, logger: BokoLog) -> void:
	_blocks = blocks
	_mechanics = mechanics
	_asset_keys = asset_keys
	_core_catalogs = core_catalogs
	_script_rules = script_rules
	_probe = probe
	_solutions = solutions
	_logger = logger


## 모듈 하나 — 다른 모듈을 보지 않는다(I-1). 반환 기록의 state = VALIDATED(오류 0) 또는 QUARANTINED.
func validate_module(dir: String, source: ModuleSourcePort, options: ValidationOptions) -> ModuleRecord:
	var opts: ValidationOptions = options if options != null else ValidationOptions.new()
	var rec := ModuleRecord.new()
	var root: String = dir.trim_suffix("/")
	rec.root = root
	rec.dir_name = root.get_file()
	rec.module_id = StringName(rec.dir_name)
	rec.source_id = source.get_source_id()
	rec.trust_level = source.get_trust_level()
	var errors_before: int = _logger.engine_error_count() if _logger != null else 0
	var run := _Run.new(rec, source, opts)
	run.text_checks = opts.resolves_text_checks(rec.trust_level)
	_validate(run)
	# I-8: 검증 중 엔진 오류(검증기 자신의 런타임 오류)가 늘었으면 Core 버그로 격리. 로드 검사 포트(F1·F2)가 모듈 씬·스크립트를
	# 로드하며 낸 엔진 오류는 그 모듈의 문제(REF_SCENE_LOAD_FAILED·SECURITY_SCRIPT_PARSE_ERROR)라 빼고 센다.
	var errors_after: int = _logger.engine_error_count() if _logger != null else 0
	var fault_errors: int = errors_after - errors_before - run.expected_engine_errors
	if fault_errors > 0:
		run.add(&"error", &"CORE_VALIDATOR_FAULT", "", "$", "validator fault while checking this module (Core bug)",
				{"engine_errors": fault_errors})
		if _logger != null:
			_logger.error(&"module", "validator fault", {"code": &"CORE_VALIDATOR_FAULT", "module_dir": rec.dir_name})
	rec.state = ModuleRecord.State.QUARANTINED if rec.has_errors() else ModuleRecord.State.VALIDATED
	rec.sort_issues()
	return rec


## 모듈 간 데이터 검사(MODULE_SYSTEM §5.2 — 의존성 해석은 DependencyResolver). 지금 = REF_UNLOCK_TARGET_MISSING:
## 잠금 해제 조건(world·미션·스테이지·허브 상태 소품 visible_when·hidden_when·꾸미기·업적 unlock)이 가리키는 **다른 모듈**이
##   ① 이번 실행 기록에 없거나 자기 오류가 있으면(details.reason = not_loaded) → 충족으로 간주(§5.5)
##   ② (P5-V — 해금 사슬) 있는데 그 대상이 없거나(stage_id ∉ stage_list · mission_id ∉ missions — not_defined) 조건 수가 그 모듈로는
##      영영 닿지 않으면(world_stars_at_least > 별 3 × 스테이지 수 · stages_completed_in_world > 스테이지 수 · stage_stars_at_least > 3
##      — out_of_range) → 등록된 모듈이라 간주하지 않으므로(UnlockEvaluator) 그 조건은 **영영 안 열린다**(다음 섬이 막힌다)
## 둘 다 경고 / CLI --all 세트 검사(options.set_mode)에서 builtin 출처의 모듈이면 오류(출시 세트 안 오타 방지 — 같은 코드, W→E).
## ModuleService가 모듈별 검증 뒤·의존성 해석 전에 부른다(오류면 그 모듈은 격리). 같은 기록에 두 번 부르면 문제도 두 번 — 한 번만 부른다.
## "있다" = 이 호출 시작 때 오류 없는 기록(이 호출이 세트 오류로 격리한 기록도 그 호출 안에서는 있는 것으로 본다).
func validate_set(records: Array[ModuleRecord], options: ValidationOptions) -> void:
	var opts: ValidationOptions = options if options != null else ValidationOptions.new()
	var present: Dictionary = {}   # module_id → ModuleRecord(오류 없는 기록)
	for r: ModuleRecord in records:
		if r != null and r.manifest != null and not r.has_errors():
			present[String(r.module_id)] = r
	for rec: ModuleRecord in records:
		if rec == null or rec.manifest == null or rec.world == null:
			continue
		var as_error: bool = opts.set_mode and rec.trust_level == &"builtin"
		for ref: Dictionary in _unlock_targets(rec):
			var target: String = ref["module_id"]
			if target == String(rec.module_id):
				continue
			var det: Dictionary = {"id": ref["id"], "module_id": target, "set_mode": opts.set_mode}
			var msg: String = ""
			if not present.has(target):
				msg = "unlock condition targets \"%s\" which is not loaded; treated as satisfied" % ref["id"]
				det["reason"] = "not_loaded"
			else:
				var why: Dictionary = _target_problem(present[target], ref)
				if why.is_empty():
					continue
				det.merge(why)
				if why["reason"] == "not_defined":
					msg = "unlock condition targets \"%s\" which is not defined in module \"%s\"; it can never be met" % [
							ref["id"], target]
				else:
					msg = "unlock condition on \"%s\" needs %d but module \"%s\" allows at most %d; it can never be met" % [
							ref["id"], why["needed"], target, why["limit"]]
			var issue: ModuleIssue = ModuleIssue.error(&"REF_UNLOCK_TARGET_MISSING", ref["file"], ref["json_path"], msg, det) \
					if as_error else ModuleIssue.warning(&"REF_UNLOCK_TARGET_MISSING", ref["file"], ref["json_path"], msg, det)
			issue.phase = opts.issue_phase()
			rec.issues.append(issue)
			if as_error:
				rec.state = ModuleRecord.State.QUARANTINED
		rec.sort_issues()


## 있는 다른 모듈(target — 오류 없는 기록)에서 조건 하나가 영영 충족될 수 없는가 → {} = 문제없음 |
## {reason: "not_defined"} | {reason: "out_of_range", needed, limit}. 조건 꼴 오류는 그 모듈 검증(check_unlock_spec)이 이미 냈다.
static func _target_problem(target: ModuleRecord, ref: Dictionary) -> Dictionary:
	var key: String = ref["key"]
	var cond: Dictionary = ref["cond"]
	var t: String = str(cond.get("type", ""))
	var stages: int = target.manifest.stage_list.size()
	match key:
		"stage_id":
			if not target.manifest.stage_list.has(StringName(String(ref["id"]))):
				return {"reason": "not_defined", "kind": "stage"}
			if t == "stage_stars_at_least":
				return _over(cond, "stars", SaveData.BEST_STARS_MAX)
		"mission_id":
			if target.world.find_mission(StringName(String(ref["id"]))) == null:
				return {"reason": "not_defined", "kind": "mission"}
		"world_id":
			if t == "world_stars_at_least":
				return _over(cond, "stars", stages * SaveData.BEST_STARS_MAX)
			if t == "stages_completed_in_world":
				return _over(cond, "count", stages)
	return {}


static func _over(cond: Dictionary, param: String, limit: int) -> Dictionary:
	var v: Variant = cond.get(param, null)
	if not Ids.is_json_int(v) or Ids.to_json_int(v) <= limit:
		return {}
	return {"reason": "out_of_range", "param": param, "needed": Ids.to_json_int(v), "limit": limit}


# ------------------------------------------------------------------------------------------------
func _validate(run: _Run) -> void:
	var rec: ModuleRecord = run.rec
	# ---- G1 어휘(manifest) ----
	var manifest_path: String = run.path(MANIFEST_FILE)
	if not run.source.raw_file_exists(manifest_path):
		run.add(&"error", &"MANIFEST_NOT_FOUND", MANIFEST_FILE, "$", "manifest.json not found in module directory")
		return
	var md: Variant = _read_json(run, MANIFEST_FILE, MAX_MANIFEST_BYTES)
	if md == null:
		return
	# ---- G2·G3 manifest ----
	var si: Array[SchemaIssue] = []
	var manifest: ModuleManifest = ModuleManifest.parse(md, si)
	run.add_schema(si, MANIFEST_FILE)
	if manifest == null:
		return   # 신원 오류 — 나머지를 해석할 기준이 없다(P-5)
	rec.manifest = manifest
	rec.module_id = manifest.module_id
	rec.state = ModuleRecord.State.PARSED
	if String(manifest.module_id) != rec.dir_name:
		run.add(&"error", &"MANIFEST_ID_DIR_MISMATCH", MANIFEST_FILE, "$.module_id",
				"module_id \"%s\" does not match directory \"%s\"" % [manifest.module_id, rec.dir_name],
				{"module_id": String(manifest.module_id), "dir": rec.dir_name})
	_check_core_version(run, manifest)
	if manifest.trust_level == &"builtin" and rec.trust_level == &"external":
		run.add(&"error", &"SECURITY_TRUST_ESCALATION", MANIFEST_FILE, "$.trust_level",
				"declared trust \"builtin\" exceeds source trust \"external\"", {"declared": "builtin", "actual": "external"})
	if rec.trust_level != &"builtin" and not manifest.scripts.is_empty():
		run.add(&"error", &"SECURITY_SCRIPT_IN_EXTERNAL", MANIFEST_FILE, "$.scripts",
				"scripts are not allowed in external modules: %s" % manifest.scripts[0].path, {"count": manifest.scripts.size()})
	if run.should_stop():
		return
	# ---- G0 인벤토리(파일 나열 — manifest의 stage_list·supported_locales·scripts가 기준이라 manifest 뒤) ----
	_check_inventory(run, manifest)
	if run.should_stop():
		return
	# ---- G1 어휘(world·stages·locales) — 필수 파일 존재 포함 ----
	var world_d: Variant = null
	var world_path: String = run.path(manifest.world_file)
	if not run.source.raw_file_exists(world_path):
		run.add(&"error", &"REF_FILE_NOT_FOUND", MANIFEST_FILE, "$.world_file", "file not found: %s" % manifest.world_file,
				{"path": manifest.world_file})
	else:
		world_d = _read_json(run, manifest.world_file, MAX_WORLD_BYTES)
	var stage_docs: Dictionary = {}     # stage_id → Dictionary
	for i: int in range(manifest.stage_list.size()):
		var sid: StringName = manifest.stage_list[i]
		var rel: String = ModuleManifest.stage_file_of(sid)
		if not run.source.raw_file_exists(run.path(rel)):
			run.add(&"error", &"REF_FILE_NOT_FOUND", MANIFEST_FILE, "$.stage_list[%d]" % i, "file not found: %s" % rel,
					{"path": rel})
			continue
		var sd: Variant = _read_json(run, rel, MAX_STAGE_BYTES)
		if sd != null:
			stage_docs[sid] = sd
	var locale_docs: Dictionary = {}    # locale → Dictionary
	for i: int in range(manifest.supported_locales.size()):
		var loc: String = manifest.supported_locales[i]
		var rel_l: String = "locales/%s.json" % loc
		if not run.source.raw_file_exists(run.path(rel_l)):
			run.add(&"error", &"REF_FILE_NOT_FOUND", MANIFEST_FILE, "$.supported_locales[%d]" % i, "file not found: %s" % rel_l,
					{"path": rel_l})
			continue
		var ld: Variant = _read_json(run, rel_l, MAX_LOCALE_BYTES)
		if ld != null:
			locale_docs[loc] = ld
	if run.should_stop():
		return
	# ---- G2 world·stage·locale 스키마 ----
	var world: WorldDefinition = null
	if world_d != null:
		var wi: Array[SchemaIssue] = []
		world = WorldDefinition.parse(world_d, wi, String(manifest.module_id))
		run.add_schema(wi, manifest.world_file)
		rec.world = world
	var stages: Dictionary = {}         # stage_id → StageDefinition (stage_list 항목 기준)
	var declared_by: Dictionary = {}    # 문서가 선언한 stage_id → 파일
	for sid: StringName in manifest.stage_list:
		if not stage_docs.has(sid):
			continue
		var rel_s: String = ModuleManifest.stage_file_of(sid)
		var ssi: Array[SchemaIssue] = []
		var st: StageDefinition = StageDefinition.parse(stage_docs[sid], ssi, String(manifest.module_id))
		run.add_schema(ssi, rel_s)
		if st == null:
			continue
		if st.stage_id != &"" and st.stage_id != sid:
			run.add(&"error", &"ID_STAGE_FILE_MISMATCH", rel_s, "$.stage_id",
					"%s declares \"%s\", expected \"%s\"" % [rel_s, st.stage_id, sid], {"declared": String(st.stage_id),
					"expected": String(sid)})
		if st.stage_id != &"":
			if declared_by.has(st.stage_id):
				run.add(&"error", &"ID_DUPLICATE_STAGE", rel_s, "$.stage_id",
						"stage \"%s\" is listed/defined more than once" % st.stage_id,
						{"stage_id": String(st.stage_id), "other_file": declared_by[st.stage_id]})
			else:
				declared_by[st.stage_id] = rel_s
		stages[sid] = st
	for loc2: String in manifest.supported_locales:
		if locale_docs.has(loc2):
			var msgs: Variant = _parse_locale(run, locale_docs[loc2], loc2)
			if msgs != null:
				rec.catalogs[loc2] = msgs
	if run.should_stop():
		_store_stages(rec, manifest, stages)
		return
	# ---- G4 ID: 모듈 안 NsId 종류 무관 유일(DATA_MODEL §2.3) ----
	if world != null:
		_check_unique_ns_ids(run, manifest, world)
	if run.should_stop():
		_store_stages(rec, manifest, stages)
		return
	# ---- G5 참조 ----
	_check_resources(run, manifest, world)
	_check_stage_assets(run, manifest, stages)
	if world != null:
		_check_world_refs(run, manifest, world, stages)
		_check_condition_and_reward_refs(run, manifest, world, stages)
		_check_script_refs(run, manifest, world)
		_check_definitions(run, manifest, world)
	if run.should_stop():
		_store_stages(rec, manifest, stages)
		return
	# ---- G6 월드 일관성 ----
	if world != null:
		_check_missions(run, manifest, world, stages)
		_check_world_values(run, manifest, world, stages)
	if run.should_stop():
		_store_stages(rec, manifest, stages)
		return
	# ---- G7 스테이지 규칙·메커닉 ----
	_check_stage_rules(run, manifest, stages)
	if run.should_stop():
		_store_stages(rec, manifest, stages)
		return
	# ---- G9 로컬라이즈(Core 카탈로그 색인이 있을 때 — 조립 루트·CLI가 넣는다. 인수 null = P1 범위 그대로, 메모 N-M06) ----
	if _core_catalogs != null:
		_check_locales(run, manifest, world, stages)
	if run.should_stop():
		_store_stages(rec, manifest, stages)
		return
	# ---- G10 보안(스크립트 S-2·S-4 · 씬 의존·텍스트 규칙 · 가져오기 설정) ----
	_check_scripts_security(run, manifest)
	_check_scene_security(run)
	_store_stages(rec, manifest, stages)
	if run.should_stop() or not run.opts.is_full():
		return
	# ---- FULL: F1 씬 로드·마커 · F2 훅 스크립트 로드 · F3 기준 해답 · F4 ----
	# F1·F2는 로드한다(= 코드가 돌 수 있다) — G0이 숨김·`.remap`·금지 파일을 찾은 모듈은 로드하지 않는다(검사한 글 ≠ 로드할 글, RA-01)
	_check_imports(run)
	var may_load: bool = _probe != null and rec.trust_level == &"builtin" and not run.unsafe_inventory
	if run.opts.inspect_scenes and may_load:
		_probe_scenes(run, manifest, world, stages)
	if run.opts.probe_scripts and may_load:
		_probe_hook_scripts(run, manifest)
	if run.opts.solve and _solutions != null:
		_solve_stages(run, manifest, stages)
	if _core_catalogs != null:
		_check_locales_deep(run, manifest, world, stages)
	if world != null and not rec.has_errors():
		_check_reachability(run, manifest, world, stages)   # 기반 오류가 있으면 연쇄 판정이라 하지 않는다(N-M07)
	_check_budgets(run, manifest)


static func _store_stages(rec: ModuleRecord, manifest: ModuleManifest, stages: Dictionary) -> void:
	for sid: StringName in manifest.stage_list:
		if stages.has(sid):
			rec.stages[sid] = stages[sid]


func _check_core_version(run: _Run, manifest: ModuleManifest) -> void:
	if manifest.minimum_core_version == null:
		return
	var core: SemVer = run.opts.effective_core_version()
	var m: SemVer = manifest.minimum_core_version
	match SemVer.core_compatibility(core, m):
		&"too_old":
			run.add(&"error", &"VERSION_CORE_TOO_OLD", MANIFEST_FILE, "$.minimum_core_version",
					"requires Core >= %s, running %s" % [m, core], {"min": str(m), "core": str(core)})
		&"major_mismatch":
			run.add(&"error", &"VERSION_CORE_MAJOR_MISMATCH", MANIFEST_FILE, "$.minimum_core_version",
					"requires Core %d.x, running %s" % [m.major, core], {"min": str(m), "core": str(core)})


## 크기 → 읽기 → BOM → JSON.parse → (B*)어휘 → 최상위 객체 (MODULE_SYSTEM §3.5.2). 실패면 null(문제 기록).
func _read_json(run: _Run, rel: String, max_bytes: int) -> Variant:
	var r: TextReadResult = run.source.read_text(run.path(rel), max_bytes)
	match r.status:
		&"too_large":
			run.add(&"error", &"SIZE_FILE_TOO_LARGE", rel, "$", "%s is larger than the limit (limit %d)" % [rel, max_bytes],
					{"limit": max_bytes})
			return null
		&"not_found":
			run.add(&"error", &"REF_FILE_NOT_FOUND", rel, "$", "file not found: %s" % rel, {"path": rel})
			return null
		&"ok":
			pass
		_:
			run.add(&"error", &"REF_FILE_NOT_FOUND", rel, "$", "cannot read %s" % rel, {"path": rel, "status": String(r.status)})
			return null
	var text: String = r.text
	if text.length() > 0 and text.unicode_at(0) == 0xFEFF:
		run.add(&"error", &"JSON_BOM", rel, "$", "UTF-8 BOM is not allowed", {}, 1)
		return null
	var json := JSON.new()
	var err: Error = json.parse(text)
	if err != OK:
		var line: int = json.get_error_line() + 1   # Godot는 0부터(A1 실측)
		run.add(&"error", &"JSON_PARSE_ERROR", rel, "$", json.get_error_message(), {"line": line}, line)
		return null
	if run.opts.resolves_strict(run.rec.trust_level):
		var lex: Array[LexIssue] = StrictJsonScanner.scan(text.to_utf8_buffer())
		for k: int in range(mini(lex.size(), MAX_LEX_ISSUES_PER_FILE)):
			var li: LexIssue = lex[k]
			var msg: String = _lex_message(li)
			var det: Dictionary = {"detail": li.detail}
			if li.first_line > 0:
				det["first_line"] = li.first_line
			run.add(&"error", li.code, rel, li.json_path, msg, det, li.line)
		if lex.size() > MAX_LEX_ISSUES_PER_FILE:
			var rest: LexIssue = lex[MAX_LEX_ISSUES_PER_FILE]
			var omitted: int = lex.size() - MAX_LEX_ISSUES_PER_FILE
			run.add(&"warning", rest.code, rel, rest.json_path, "%d more lexical issues in %s omitted (first %d shown)" % [
					omitted, rel, MAX_LEX_ISSUES_PER_FILE], {"omitted": omitted, "limit": MAX_LEX_ISSUES_PER_FILE}, rest.line)
	var data: Variant = json.data
	if typeof(data) != TYPE_DICTIONARY:
		run.add(&"error", &"JSON_NOT_OBJECT", rel, "$", "top-level value must be an object")
		return null
	return data


static func _lex_message(li: LexIssue) -> String:
	match li.code:
		&"JSON_DUPLICATE_KEY":
			return "duplicate key \"%s\" (first at line %d)" % [li.detail, li.first_line]
		&"JSON_TRAILING_COMMA":
			return "trailing comma before \"%s\"" % li.detail
		&"JSON_NONSTANDARD_NUMBER":
			return "non-standard number literal \"%s\"" % li.detail
		&"JSON_DEPTH_EXCEEDED":
			return "nesting depth %s exceeds %d" % [li.detail, StrictJsonScanner.MAX_DEPTH]
		&"JSON_PARSE_ERROR":
			# 어휘 검사가 찾은 날 제어 문자 — Godot는 받아 주지만 표준 JSON이 거부(RFC 8259 §7·§2, PHASE1_NOTES_FX2 N-FX2-02)
			return "raw control character %s must be escaped (standard JSON rejects it)" % li.detail
	return String(li.code)


## boko.locale 머리·locale 일치·namespace(필수 — 자기 module_id만)·messages 객체(DATA_MODEL §3.3). 키 규칙·완전성(G9)은 P4 —
## 등록 때 LocalizationManager가 다시 본다.
func _parse_locale(run: _Run, d: Dictionary, locale: String) -> Variant:
	var rel: String = "locales/%s.json" % locale
	var li: Array[SchemaIssue] = []
	var r := SchemaReader.new("LOC", li)
	var ok: bool = r.check_header(d, LOCALE_FORMAT)
	var msgs: Variant = null
	if ok:
		var lv: Variant = r.read_string(d, "locale", "$", true)
		if lv != null and String(lv) != locale:
			r.add_error(&"LOC_LOCALE_FILE_MISMATCH", "$.locale", "file %s declares locale \"%s\"" % [rel, str(lv)],
					{"expected": locale, "actual": lv})
		var module_id: String = String(run.rec.module_id)
		var nv: Variant = r.read_string(d, "namespace", "$", true)
		if nv != null and String(nv) != module_id:
			r.add_error(&"LOC_NAMESPACE_MISMATCH", "$.namespace", "namespace must be \"%s\"" % module_id,
					{"module_id": module_id, "actual": nv})
		msgs = r.read_object(d, "messages", "$", true)
		r.warn_unknown(d, LOCALE_KEYS, "$")
	run.add_schema(li, rel)
	if SchemaIssue.count_errors(li) > 0:
		return null
	return msgs


func _check_unique_ns_ids(run: _Run, manifest: ModuleManifest, world: WorldDefinition) -> void:
	var seen: Dictionary = {}   # id → 종류
	var file: String = manifest.world_file
	for sid: StringName in manifest.stage_list:
		seen[sid] = "stage"
	var groups: Array = [
		["npc", "$.npcs[%d].npc_id", _ids_of_npcs(world)],
		["mission", "$.missions[%d].mission_id", _ids_of_missions(world)],
		["objective", "$.learning_objectives[%d].objective_id", _ids_of_objectives(world)],
		["cosmetic", "$.cosmetics[%d].cosmetic_id", world.cosmetic_ids],
		["achievement", "$.achievements[%d].achievement_id", world.achievement_ids],
	]
	for g: Array in groups:
		var kind: String = g[0]
		var fmt: String = g[1]
		var ids: Array = g[2]
		for i: int in range(ids.size()):
			var id: StringName = ids[i]
			if seen.has(id):
				run.add(&"error", &"ID_DUPLICATE", file, fmt % i, "duplicate id \"%s\" in module" % id,
						{"id": String(id), "scope": "module", "kinds": [seen[id], kind]})
			else:
				seen[id] = kind
	# (P6-PR — MODULE_SYSTEM §3.4.11 표) 허브 바람방울: collectible_id = 모듈 안 다른 NsId와 같으면 ID_DUPLICATE(종류 무관) ·
	# 한 월드 안 같은 marker 경로 둘 = ID_DUPLICATE(scope hub.collectibles.marker). json_path = 원소의 배열 자리
	var markers: Dictionary = {}   # marker → 처음 쓴 원소 자리
	for c: HubCollectible in world.hub_collectibles:
		var at: String = "$.hub.collectibles[%d]" % c.index
		if seen.has(c.collectible_id):
			run.add(&"error", &"ID_DUPLICATE", file, at + ".collectible_id", "duplicate id \"%s\" in module" % c.collectible_id,
					{"id": String(c.collectible_id), "scope": "module", "kinds": [seen[c.collectible_id], "collectible"]})
		else:
			seen[c.collectible_id] = "collectible"
		if markers.has(c.marker):
			run.add(&"error", &"ID_DUPLICATE", file, at + ".marker", "duplicate collectible marker \"%s\" in this world" % c.marker,
					{"id": c.marker, "scope": "hub.collectibles.marker", "first_index": markers[c.marker]})
		else:
			markers[c.marker] = c.index


static func _ids_of_npcs(world: WorldDefinition) -> Array:
	var out: Array = []
	for n: NpcDefinition in world.npcs:
		out.append(n.npc_id)
	return out


static func _ids_of_missions(world: WorldDefinition) -> Array:
	var out: Array = []
	for m: MissionDefinition in world.missions:
		out.append(m.mission_id)
	return out


static func _ids_of_objectives(world: WorldDefinition) -> Array:
	var out: Array = []
	for o: LearningObjective in world.learning_objectives:
		out.append(o.objective_id)
	return out


## 가져오기 자산 존재(resource_exists — 로드 없음, E-10). 경로 탈출은 스키마 단계에서 이미 걸러 빈 값이다.
func _check_resources(run: _Run, manifest: ModuleManifest, world: WorldDefinition) -> void:
	_resource(run, MANIFEST_FILE, "$.thumbnail", manifest.thumbnail)
	_resource(run, MANIFEST_FILE, "$.entry_scene", manifest.entry_scene)
	if world == null:
		return
	var wf: String = manifest.world_file
	_resource(run, wf, "$.map.icon", world.map_icon)
	if AssetKeyTable.is_asset_key(world.music):          # (P6-I0 BUG-0065) core.music.* = Core 자산 키 표에서 찾는다(파일 아님)
		_core_key(run, wf, "$.theme.music", world.music)
	else:
		_resource(run, wf, "$.theme.music", world.music)
	_resource(run, wf, "$.theme.ambience", world.ambience)
	for i: int in range(world.npcs.size()):
		var npc: NpcDefinition = world.npcs[i]
		_core_key(run, wf, "$.npcs[%d].rig" % i, npc.rig)
		_core_key(run, wf, "$.npcs[%d].appearance.accessory" % i, npc.accessory)


func _resource(run: _Run, file: String, json_path: String, rel: String) -> void:
	if rel == "":
		return
	if not run.source.resource_exists(run.path(rel)):
		run.add(&"error", &"REF_RESOURCE_NOT_FOUND", file, json_path, "resource not found: %s" % rel, {"path": rel})


func _core_key(run: _Run, file: String, json_path: String, key: String) -> void:
	if key == "" or _asset_keys == null:
		return
	if not _asset_keys.has_key(key):
		run.add(&"error", &"REF_UNKNOWN_CORE_ASSET_KEY", file, json_path, "unknown Core asset key \"%s\"" % key, {"key": key})


## 모듈 안 NsId 참조(REF_UNKNOWN_ID): 미션 npc_id·stage_ids, 스테이지 mission_id·solve_together.npc_id(P5)
func _check_world_refs(run: _Run, manifest: ModuleManifest, world: WorldDefinition, stages: Dictionary) -> void:
	var wf: String = manifest.world_file
	for i: int in range(world.missions.size()):
		var m: MissionDefinition = world.missions[i]
		if m.npc_id != &"" and world.find_npc(m.npc_id) == null:
			run.add(&"error", &"REF_UNKNOWN_ID", wf, "$.missions[%d].npc_id" % i, "npc \"%s\" is not defined in this module" % m.npc_id,
					{"kind": "npc", "id": String(m.npc_id)})
		for j: int in range(m.stage_ids.size()):
			var sid: StringName = m.stage_ids[j]
			if not manifest.stage_list.has(sid):
				run.add(&"error", &"REF_UNKNOWN_ID", wf, "$.missions[%d].stage_ids[%d]" % [i, j],
						"stage \"%s\" is not defined in this module" % sid, {"kind": "stage", "id": String(sid)})
	for sid2: StringName in manifest.stage_list:
		if not stages.has(sid2):
			continue
		var st: StageDefinition = stages[sid2]
		if st.mission_id != &"" and world.find_mission(st.mission_id) == null:
			run.add(&"error", &"REF_UNKNOWN_ID", ModuleManifest.stage_file_of(sid2), "$.mission_id",
					"mission \"%s\" is not defined in this module" % st.mission_id, {"kind": "mission", "id": String(st.mission_id)})
		# (P5-V) 함께 풀기 NPC(DATA_MODEL §7.8 SolveTogether) = 이 모듈 world.json npcs[] — 다른 모듈 NPC도 REF_UNKNOWN_ID(꼴 오류는 G2가 냈다)
		var helper: StringName = st.solve_together_npc()
		if helper != &"" and world.find_npc(helper) == null:
			run.add(&"error", &"REF_UNKNOWN_ID", ModuleManifest.stage_file_of(sid2), "$.solve_together.npc_id",
					"npc \"%s\" is not defined in this module" % helper, {"kind": "npc", "id": String(helper)})


## 잠금 해제 조건·학습 목표·보상 items의 NsId 참조(MODULE_SYSTEM §3.4.4, DATA_MODEL §8.4·§7.3·§7.10·§2.3 — 검토 A-08):
##   · 잠금 조건(world·미션·허브 state_props visible_when·hidden_when(P5)·스테이지 unlock)의 **자기 모듈** stage_id·mission_id = 정의돼 있어야 한다
##     (REF_UNKNOWN_ID). 다른 모듈 대상은 "충족 간주" 규칙(§5.5)이라 의존 선언도 존재 대조도 하지 않는다(REF_UNLOCK_TARGET_MISSING은 세트·런타임).
##   · 스테이지 learning.objectives = 이 모듈 world.json learning_objectives 안(§7.3 — 다른 모듈 것도 REF_UNKNOWN_ID).
##   · 보상 items(꾸미기 NsId): 자기 모듈 것 = world.json cosmetics 안(REF_UNKNOWN_ID), 다른 모듈 것 = 그 모듈을 dependencies에 선언
##     (REF_UNDECLARED_DEPENDENCY — 잠금 조건 밖 참조), core.* = Core 꾸미기(대조는 진행·보상과 함께 P4). items의 꼴(배열·NsId)도 여기서 본다.
##   P4로 남긴 것: 꾸미기·업적 정의 안의 unlock·reward·condition(그 내용 검증과 함께 — PHASE1_NOTES_FX2 N-FX2-04).
func _check_condition_and_reward_refs(run: _Run, manifest: ModuleManifest, world: WorldDefinition, stages: Dictionary) -> void:
	var wf: String = manifest.world_file
	var wi: Array[SchemaIssue] = []
	var wr := SchemaReader.new("WORLD", wi)
	_unlock_refs(run, manifest, world, wf, "$.unlock", world.unlock)
	var wc: Variant = wr.read_object(world.rewards, "world_complete", "$.rewards", false, true)
	if wc != null:
		_reward_item_refs(run, manifest, world, wr, wf, "$.rewards.world_complete", wc)
	for i: int in range(world.missions.size()):
		var m: MissionDefinition = world.missions[i]
		_unlock_refs(run, manifest, world, wf, "$.missions[%d].unlock" % i, m.unlock)
		_reward_item_refs(run, manifest, world, wr, wf, "$.missions[%d].rewards" % i, m.rewards)
	for i: int in range(world.state_props.size()):
		var prop: Variant = world.state_props[i]
		if typeof(prop) != TYPE_DICTIONARY:
			continue
		for cond_key: String in STATE_PROP_CONDITIONS:   # (P5-V) hidden_when = visible_when과 같은 대상 참조 검사(MODULE_SYSTEM §3.4 P5 표)
			if typeof((prop as Dictionary).get(cond_key, null)) == TYPE_DICTIONARY:
				_unlock_refs(run, manifest, world, wf, "$.hub.state_props[%d].%s" % [i, cond_key], (prop as Dictionary)[cond_key])
	for c: HubCollectible in world.hub_collectibles:   # (P6-PR) 바람방울 visible_when = StateProp visible_when과 같은 대상 참조 검사(§3.4.11 표)
		if not c.visible_when.is_empty():
			_unlock_refs(run, manifest, world, wf, "$.hub.collectibles[%d].visible_when" % c.index, c.visible_when)
	run.add_schema(wi, wf)
	var objectives: Dictionary = {}
	for o: LearningObjective in world.learning_objectives:
		objectives[o.objective_id] = true
	for sid: StringName in manifest.stage_list:
		if not stages.has(sid):
			continue
		var st: StageDefinition = stages[sid]
		var rel: String = ModuleManifest.stage_file_of(sid)
		_unlock_refs(run, manifest, world, rel, "$.unlock", st.unlock)
		for j: int in range(st.learning_objectives.size()):
			var oid: StringName = st.learning_objectives[j]
			if not objectives.has(oid):
				run.add(&"error", &"REF_UNKNOWN_ID", rel, "$.learning.objectives[%d]" % j,
						"objective \"%s\" is not defined in this module" % oid, {"kind": "objective", "id": String(oid)})
		var si: Array[SchemaIssue] = []
		var sr := SchemaReader.new("STAGE", si)
		var rw: Variant = sr.read_object(st.to_dict(), "rewards", "$", false, true)
		if rw != null:
			var fc: Variant = sr.read_object(rw, "first_clear", "$.rewards", false, true)
			if fc != null:
				_reward_item_refs(run, manifest, world, sr, rel, "$.rewards.first_clear", fc)
		run.add_schema(si, rel)


## UnlockSpec 하나의 자기 모듈 대상(형식 오류는 SchemaReader.check_unlock_spec가 이미 냈다 — 여기서는 꼴이 맞는 조건만 본다)
func _unlock_refs(run: _Run, manifest: ModuleManifest, world: WorldDefinition, file: String, at: String, spec: Dictionary) -> void:
	var req_v: Variant = spec.get("requires", null)
	if typeof(req_v) != TYPE_ARRAY:
		return
	var own: String = String(manifest.module_id)
	var req: Array = req_v
	for i: int in range(req.size()):
		if typeof(req[i]) != TYPE_DICTIONARY:
			continue
		var cond: Dictionary = req[i]
		for key: String in ["stage_id", "mission_id"]:
			var v: Variant = cond.get(key, null)
			if typeof(v) != TYPE_STRING or not Ids.is_ns_id(v) or Ids.namespace_of(v) != own:
				continue
			var id: StringName = StringName(v)
			var known: bool = manifest.stage_list.has(id) if key == "stage_id" else world.find_mission(id) != null
			if not known:
				var kind: String = "stage" if key == "stage_id" else "mission"
				run.add(&"error", &"REF_UNKNOWN_ID", file, "%s.requires[%d].%s" % [at, i, key],
						"%s \"%s\" is not defined in this module" % [kind, id], {"kind": kind, "id": String(id)})


## Reward.items(DATA_MODEL §7.10 — Array[NsId] 꾸미기). 꼴 오류는 r(그 파일 종류의 SchemaReader)에, 참조 오류는 run에.
func _reward_item_refs(run: _Run, manifest: ModuleManifest, world: WorldDefinition, r: SchemaReader, file: String, at: String,
		reward: Dictionary) -> void:
	var v: Variant = r.read_array(reward, "items", at, false)
	if v == null:
		return
	var items: Array = v
	var items_at: String = SchemaReader.key_path(at, "items")
	var own: String = String(manifest.module_id)
	for i: int in range(items.size()):
		var p: String = SchemaReader.index_path(items_at, i)
		var item: Variant = items[i]
		if typeof(item) != TYPE_STRING:
			r.wrong_type(p, "string", item)
			continue
		if not Ids.is_ns_id(item):
			r.add_error(&"ID_BAD_NSID", p, "\"%s\" is not a valid <module_id>.<local_id>" % str(item), {"value": item})
			continue
		var ns: String = Ids.namespace_of(item)
		if ns == own:
			if not world.cosmetic_ids.has(StringName(item)):
				run.add(&"error", &"REF_UNKNOWN_ID", file, p, "cosmetic \"%s\" is not defined in this module" % item,
						{"kind": "cosmetic", "id": String(item)})
		elif ns != Ids.CORE_NAMESPACE and not _declares_dependency(manifest, ns):
			run.add(&"error", &"REF_UNDECLARED_DEPENDENCY", file, p,
					"references \"%s\" of module \"%s\" without declaring a dependency" % [item, ns],
					{"id": String(item), "module_id": ns})


static func _declares_dependency(manifest: ModuleManifest, module_id: String) -> bool:
	for dep: ModuleDependency in manifest.dependencies:
		if String(dep.module_id) == module_id:
			return true
	return false


## S-7: world.json의 훅 참조가 선언된 script_id이고 hook 종류가 맞는가. 선언했지만 안 쓰는 스크립트 = 경고.
func _check_script_refs(run: _Run, manifest: ModuleManifest, world: WorldDefinition) -> void:
	var used: Dictionary = {}
	for ref: Dictionary in world.script_refs():
		var sid: StringName = ref["script_id"]
		var decl: ModuleScriptDecl = manifest.find_script(sid)
		if decl == null:
			run.add(&"error", &"REF_UNKNOWN_SCRIPT_ID", manifest.world_file, ref["json_path"],
					"script_id \"%s\" is not declared in manifest.scripts" % sid, {"script_id": String(sid)})
			continue
		used[sid] = true
		if String(decl.hook) != String(ref["hook"]):
			run.add(&"error", &"REF_SCRIPT_HOOK_MISMATCH", manifest.world_file, ref["json_path"],
					"%s needs hook \"%s\", \"%s\" is \"%s\"" % [ref["json_path"], ref["hook"], sid, decl.hook],
					{"expected": ref["hook"], "actual": String(decl.hook), "script_id": String(sid)})
	for i: int in range(manifest.scripts.size()):
		var d: ModuleScriptDecl = manifest.scripts[i]
		if not used.has(d.script_id):
			run.add(&"warning", &"REF_UNUSED_SCRIPT", MANIFEST_FILE, "$.scripts[%d]" % i,
					"script \"%s\" is declared but never referenced" % d.script_id, {"script_id": String(d.script_id)})


## G6: 한 스테이지는 미션 하나에만(WORLD_STAGE_IN_MULTIPLE_MISSIONS), 스테이지 mission_id ↔ missions[].stage_ids 일치.
func _check_missions(run: _Run, manifest: ModuleManifest, world: WorldDefinition, stages: Dictionary) -> void:
	var owner: Dictionary = {}   # stage_id → Array[mission_id]
	for m: MissionDefinition in world.missions:
		for sid: StringName in m.stage_ids:
			if not owner.has(sid):
				owner[sid] = []
			(owner[sid] as Array).append(String(m.mission_id))
	var keys: Array = owner.keys()
	keys.sort()
	for sid2: Variant in keys:
		var list: Array = owner[sid2]
		if list.size() > 1:
			run.add(&"error", &"WORLD_STAGE_IN_MULTIPLE_MISSIONS", manifest.world_file, "$.missions",
					"stage \"%s\" belongs to missions %s" % [sid2, str(list)], {"stage_id": String(sid2), "missions": list})
	for sid3: StringName in manifest.stage_list:
		if not stages.has(sid3):
			continue
		var st: StageDefinition = stages[sid3]
		var listed: Array = owner.get(sid3, [])
		var in_mission: String = listed[0] if listed.size() == 1 else ""
		var says: String = String(st.mission_id)
		if says != in_mission and listed.size() <= 1:
			if says == "" and in_mission == "":
				continue
			run.add(&"error", &"WORLD_MISSION_STAGE_MISMATCH", ModuleManifest.stage_file_of(sid3), "$.mission_id",
					"stage \"%s\" says mission \"%s\" but is listed in \"%s\"" % [sid3, says, in_mission],
					{"stage_id": String(sid3), "declared": says, "listed": in_mission})


# ================================================================================================ P4-M
# ---- G0 인벤토리(MODULE_SYSTEM §2.1·§3.4.2) ----
## 모듈 안 파일 목록(list_files — 로드 없음)에 이름 규칙·대소문자 충돌·금지 파일·자리 규칙·고아 스테이지·선언 안 한 로케일·S-1·S-2·
## external 바이너리·파일 수 상한. Godot 옆 파일(.import·.uid)은 원본 파일의 자리 규칙을 따른다.
## (P4-FS — RA-01·RA-09, Queen D-086) 숨김(점으로 시작 — 엔진 표지 `.gdignore` 포함) 마디는 더 이상 건너뛰지 않는다: 이름 규칙 위반
## FILE_BAD_NAME(오류)으로 적고 그 파일은 모듈 파일 목록(run.files)에서 뺀다. `.remap` = SECURITY_FORBIDDEN_FILE_TYPE(FORBIDDEN_EXTS).
## 둘 중 하나라도 있으면 FULL의 로드 검사(F1 씬·F2 훅 — 로드 = 코드 실행)를 하지 않는다(run.unsafe_inventory).
func _check_inventory(run: _Run, manifest: ModuleManifest) -> void:
	var listed: PackedStringArray = PackedStringArray()
	for abs_path: String in run.source.list_files(run.rec.root, PackedStringArray(), true):
		var rel: String = _rel(run, abs_path)
		if rel.is_empty() or ModuleRemapRules.is_ignored_os_file(rel):
			continue   # 정확히 `.DS_Store` 파일만 조용히 건너뜀(Queen D-088 — 엔진이 리소스로 알아보지 못하는 이름)
		listed.append(rel)
	listed.sort()
	# (Core 0.2.2 — RA-08 이전 Phase 결함) 심볼릭 링크(파일·폴더) = 오류 — 검사한 글과 로드되는 글이 따로 바뀔 수 있다(C0b `SYMLINK`와 같은 뜻을
	# 런타임 관문에도: 외부 모듈에는 C0b가 없다). 링크와 그 아래 파일은 모듈 파일 목록에서 빼고 로드 검사도 하지 않는다(run.unsafe_inventory)
	var links: PackedStringArray = PackedStringArray()
	for abs_link: String in run.source.list_links(run.rec.root):
		var lrel: String = _rel(run, abs_link)
		if lrel.is_empty():
			continue
		links.append(lrel)
		run.add(&"error", &"SECURITY_FORBIDDEN_FILE_TYPE", lrel, "$", "symbolic link: %s" % lrel, {"path": lrel, "what": "symlink"})
		run.unsafe_inventory = true
	if not links.is_empty():
		var kept: PackedStringArray = PackedStringArray()
		for rel1: String in listed:
			if not _under_any(rel1, links):
				kept.append(rel1)
		listed = kept
	var files: PackedStringArray = PackedStringArray()
	for rel0: String in listed:
		if not _has_hidden_segment(rel0):
			files.append(rel0)
	run.files = files
	if listed.size() > MAX_FILES:
		run.add(&"error", &"SIZE_TOO_MANY_FILES", "", "$", "module has %d files (limit %d)" % [listed.size(), MAX_FILES],
				{"count": listed.size(), "limit": MAX_FILES})
	var declared_scripts: Dictionary = {}
	for d: ModuleScriptDecl in manifest.scripts:
		declared_scripts[d.path] = true
	var bad_names: Dictionary = {}
	var lower_seen: Dictionary = {}   # "dir|lower" → 원래 이름
	var builtin: bool = run.rec.trust_level == &"builtin"
	for rel: String in listed:
		var segs: PackedStringArray = rel.split("/")
		var hidden: bool = _has_hidden_segment(rel)
		var prefix: String = ""
		for seg2: String in segs:
			var here: String = prefix + seg2
			if not _is_file_name(seg2) and not bad_names.has(here):
				bad_names[here] = true
				var details: Dictionary = {"name": seg2}
				if seg2.begins_with("."):
					details["hidden"] = true   # 숨김 이름 — 모든 검사기가 건너뛰던 자리(RA-09)
				run.add(&"error", &"FILE_BAD_NAME", here, "$", "file name \"%s\" must match ^[a-z0-9_][a-z0-9_.-]*$" % seg2, details)
			var lk: String = prefix + "|" + seg2.to_lower()
			if lower_seen.has(lk) and String(lower_seen[lk]) != seg2:
				var other: String = lower_seen[lk]
				if not bad_names.has("case|" + here):
					bad_names["case|" + here] = true
					run.add(&"error", &"FILE_CASE_CONFLICT", here, "$", "\"%s\" and \"%s\" differ only by letter case" % [other, seg2],
							{"a": other, "b": seg2})
			else:
				lower_seen[lk] = seg2
			prefix = here + "/"
		if hidden:
			run.unsafe_inventory = true
			continue   # 이름 위반으로 적었다 — 자리·종류 규칙은 모듈 파일(run.files)에만
		var ext: String = rel.get_extension().to_lower()
		var base_rel: String = rel.get_basename() if SIDECAR_EXTS.has(ext) else rel
		var base_ext: String = base_rel.get_extension().to_lower()
		var forbidden: bool = FORBIDDEN_EXTS.has(base_ext)
		for k: int in range(segs.size() - 1):
			if FORBIDDEN_EXTS.has(segs[k].get_extension().to_lower()):
				forbidden = true
		if forbidden:
			run.add(&"error", &"SECURITY_FORBIDDEN_FILE_TYPE", rel, "$", "forbidden file type: %s" % rel, {"path": rel})
			run.unsafe_inventory = true
			continue
		if base_ext == "gd":
			if not base_rel.begins_with(ModuleScriptDecl.SCRIPTS_DIR):
				if rel == base_rel:
					run.add(&"error", &"SECURITY_SCRIPT_OUTSIDE_SCRIPTS_DIR", rel, "$", "script %s must be under scripts/" % rel,
							{"path": rel})
				continue
			if rel == base_rel:
				if not builtin:
					run.add(&"error", &"SECURITY_SCRIPT_IN_EXTERNAL", rel, "$", "scripts are not allowed in external modules: %s" % rel,
							{"path": rel})
				elif not declared_scripts.has(rel):
					run.add(&"error", &"SECURITY_UNDECLARED_SCRIPT", rel, "$", "%s is not declared in manifest.scripts" % rel,
							{"path": rel})
			continue
		if not builtin and (base_ext == "scn" or base_ext == "res") and rel == base_rel:
			run.add(&"error", &"SECURITY_EXTERNAL_BINARY_RESOURCE", rel, "$",
					"binary resources are not allowed in external modules: %s" % rel, {"path": rel})
		if segs.size() == 1:
			if not TOP_FILES.has(rel) and rel != manifest.world_file:
				_unexpected(run, rel, "module root")
			continue
		var top: String = segs[0]
		if not DIR_EXTS.has(top):
			if not (segs.size() == 2 and top + "/" + segs[1] == manifest.world_file):
				_unexpected(run, rel, "module root")
			continue
		if not (DIR_EXTS[top] as Array).has(base_ext):
			_unexpected(run, rel, top)
			continue
		if rel != base_rel:
			continue   # 옆 파일 — 원본이 아래 규칙을 받는다
		if top == "stages" and segs.size() == 2:
			var sid: StringName = StringName("%s.%s" % [manifest.module_id, rel.get_file().get_basename()])
			if not manifest.stage_list.has(sid):
				run.add(&"warning", &"FILE_ORPHAN_STAGE", rel, "$", "%s is not listed in stage_list" % rel, {"path": rel})
		elif top == "locales" and segs.size() == 2:
			var loc: String = rel.get_file().get_basename()
			if not manifest.supported_locales.has(loc):
				run.add(&"warning", &"FILE_UNDECLARED_LOCALE", rel, "$", "locale file %s is not declared in supported_locales" % rel,
						{"path": rel, "locale": loc})


func _unexpected(run: _Run, rel: String, where: String) -> void:
	run.add(&"warning", &"FILE_UNEXPECTED", rel, "$", "\"%s\" is not allowed in %s and is ignored" % [rel, where],
			{"path": rel, "dir": where})


## rel이 links 중 하나이거나 그 아래(링크 폴더 안) — RA-08
static func _under_any(rel: String, links: PackedStringArray) -> bool:
	for l: String in links:
		if rel == l or rel.begins_with(l + "/"):
			return true
	return false


## 경로 마디 중 하나라도 점으로 시작(숨김 — `.gdignore`·`.payload.gd`·`.cache/…`) — 공유 한 줄 규칙(ModuleRemapRules, `.DS_Store` 파일만 예외 — D-088)
static func _has_hidden_segment(rel: String) -> bool:
	return ModuleRemapRules.has_hidden_segment(rel)


static func _is_file_name(name: String) -> bool:
	if name.is_empty():
		return false
	for i: int in range(name.length()):
		var c: String = name[i]
		var ok: bool = (c >= "a" and c <= "z") or (c >= "0" and c <= "9") or c == "_"
		if i > 0:
			ok = ok or c == "." or c == "-"
		if not ok:
			return false
	return true


## 출처가 준 경로 → 모듈 루트 기준(루트 밖이면 "")
static func _rel(run: _Run, abs_path: String) -> String:
	var head: String = run.rec.root + "/"
	return abs_path.substr(head.length()) if abs_path.begins_with(head) else ""


# ---- G5 보충: 스테이지 배경 씬·음악, 꾸미기·업적 정의 ----
func _check_stage_assets(run: _Run, manifest: ModuleManifest, stages: Dictionary) -> void:
	for sid: StringName in manifest.stage_list:
		if not stages.has(sid):
			continue
		var st: StageDefinition = stages[sid]
		var rel: String = ModuleManifest.stage_file_of(sid)
		var pres: Dictionary = st.presentation()
		var si: Array[SchemaIssue] = []
		var r := SchemaReader.new("STAGE", si)
		for key: String in ["backdrop_scene", "music"]:
			var v: Variant = pres.get(key, null)
			if v == null:
				continue
			var at: String = "$.presentation.%s" % key
			if typeof(v) != TYPE_STRING:
				r.wrong_type(at, "string", v)
				continue
			var exts: Array[String] = SchemaReader.SCENE_EXTS if key == "backdrop_scene" else SchemaReader.AUDIO_EXTS
			var ok: Variant = r.check_asset_ref(v, at, "presentation.%s" % key, exts)
			if ok != null:
				_resource(run, rel, at, String(ok))
		run.add_schema(si, rel)


## world.json cosmetics·achievements 항목(DATA_MODEL §11.2·§11.3): icon(가져오기 자산 — REF_RESOURCE_NOT_FOUND), 꾸미기 visual.key(kind scene),
## unlock(UnlockSpec 꼴·자기 모듈 대상). 정의 객체 해석은 CosmeticDefinition·AchievementDefinition(WorldRegistry 색인).
func _check_definitions(run: _Run, manifest: ModuleManifest, world: WorldDefinition) -> void:
	var wf: String = manifest.world_file
	var wi: Array[SchemaIssue] = []
	var r := SchemaReader.new("WORLD", wi)
	for kind: String in ["cosmetics", "achievements"]:
		var defs: Array[Dictionary] = world.definitions_of(kind)
		for i: int in range(defs.size()):
			var d: Dictionary = defs[i]
			var at: String = "$.%s[%d]" % [kind, i]
			var icon: Variant = d.get("icon", null)
			if typeof(icon) == TYPE_STRING:
				var ok: Variant = r.check_asset_ref(icon, at + ".icon", "%s.icon" % kind, SchemaReader.IMAGE_EXTS)
				if ok != null:
					_resource(run, wf, at + ".icon", String(ok))
			var vis: Variant = d.get("visual", null)
			if kind == "cosmetics" and typeof(vis) == TYPE_DICTIONARY and str((vis as Dictionary).get("kind", "")) == "scene":
				var key: Variant = (vis as Dictionary).get("key", null)
				if typeof(key) == TYPE_STRING:
					var ok2: Variant = r.check_asset_ref(key, at + ".visual.key", "cosmetics.visual.key", SchemaReader.SCENE_EXTS)
					if ok2 != null:
						_resource(run, wf, at + ".visual.key", String(ok2))
			var un: Variant = d.get("unlock", null)
			if typeof(un) == TYPE_DICTIONARY:
				r.check_unlock_spec(un, at + ".unlock")
				_unlock_refs(run, manifest, world, wf, at + ".unlock", un)
	run.add_schema(wi, wf)


# ---- G6 보충: 표현 값 목록·학습 분류·학습 목표 사용·허브 소품 ----
func _check_world_values(run: _Run, manifest: ModuleManifest, world: WorldDefinition, stages: Dictionary) -> void:
	var wf: String = manifest.world_file
	var presets: PresentationPresets = _core_catalogs.presets() if _core_catalogs != null else null
	if presets != null:
		if not presets.has_value(&"hub_camera", world.hub_camera_preset):
			run.add(&"error", &"WORLD_BAD_VALUE", wf, "$.hub.camera_preset", "camera_preset in presets.json hub_camera violated: %s"
					% world.hub_camera_preset, {"rule": "hub_camera", "value": world.hub_camera_preset})
		var ts: Variant = world.theme.get("tile_style", null)
		if typeof(ts) == TYPE_STRING and not presets.has_value(&"tile_style", ts):
			run.add(&"error", &"WORLD_BAD_VALUE", wf, "$.theme.tile_style", "tile_style in presets.json tile_style violated: %s" % ts,
					{"rule": "tile_style", "value": ts})
		if not world.map_anchor.is_empty() and not presets.has_value(&"map_anchor", world.map_anchor):
			run.add(&"warning", &"WORLD_BAD_VALUE", wf, "$.map.map_anchor",
					"map_anchor in presets.json map_anchor violated: %s (placed automatically)" % world.map_anchor,
					{"rule": "map_anchor", "value": world.map_anchor})
	for i: int in range(world.learning_objectives.size()):
		var ob: LearningObjective = world.learning_objectives[i]
		if _core_catalogs != null and not _core_catalogs.is_learning_category(String(ob.category)):
			run.add(&"error", &"WORLD_BAD_VALUE", wf, "$.learning_objectives[%d].category" % i,
					"learning category violated: %s" % ob.category, {"rule": "learning category", "value": String(ob.category)})
	# 학습 목표 사용·분류 덮개(경고)
	var used_obj: Dictionary = {}
	var covered: Dictionary = {}
	for sid: StringName in manifest.stage_list:
		if not stages.has(sid):
			continue
		var st: StageDefinition = stages[sid]
		for oid: StringName in st.learning_objectives:
			used_obj[oid] = true
		var lv: Variant = st.to_dict().get("learning", {})
		var concepts: Variant = (lv as Dictionary).get("concepts", []) if typeof(lv) == TYPE_DICTIONARY else []
		if typeof(concepts) != TYPE_ARRAY:
			continue
		for j: int in range((concepts as Array).size()):
			var c: String = str((concepts as Array)[j])
			covered[c] = true
			if not manifest.learning_categories.has(c):
				run.add(&"warning", &"WORLD_CATEGORY_NOT_COVERED", ModuleManifest.stage_file_of(sid), "$.learning.concepts[%d]" % j,
						"category \"%s\" is used by this stage but not declared in manifest learning_categories" % c,
						{"category": c, "stage_id": String(sid)})
	for i2: int in range(world.learning_objectives.size()):
		var ob2: LearningObjective = world.learning_objectives[i2]
		if not used_obj.has(ob2.objective_id):
			run.add(&"warning", &"WORLD_OBJECTIVE_UNUSED", wf, "$.learning_objectives[%d]" % i2,
					"learning objective \"%s\" is not used by any stage" % ob2.objective_id, {"id": String(ob2.objective_id)})
	for k: int in range(manifest.learning_categories.size()):
		var cat: String = manifest.learning_categories[k]
		if not covered.has(cat):
			run.add(&"warning", &"WORLD_CATEGORY_NOT_COVERED", MANIFEST_FILE, "$.learning_categories[%d]" % k,
					"category \"%s\" is declared but not covered" % cat, {"category": cat})
	# 허브 소품(DATA_MODEL §8.2.2 HubProp — Queen D-074 Q-P4-3): marker 이름 · asset = Core 자산 키
	for p: int in range(world.hub_props.size()):
		var at: String = "$.hub.props[%d]" % p
		var prop: Variant = world.hub_props[p]
		if typeof(prop) != TYPE_DICTIONARY:
			run.add(&"error", &"WORLD_WRONG_TYPE", wf, at, "expected object, got %s" % SchemaReader.json_type_name(prop))
			continue
		var marker: Variant = (prop as Dictionary).get("marker", null)
		if typeof(marker) != TYPE_STRING or not SchemaReader.is_marker_name(marker):
			run.add(&"error", &"WORLD_BAD_VALUE", wf, at + ".marker", "marker name violated: %s" % str(marker),
					{"rule": "marker name", "value": marker})
		var asset: Variant = (prop as Dictionary).get("asset", null)
		if typeof(asset) != TYPE_STRING or not AssetKeyTable.is_asset_key(asset):
			run.add(&"error", &"WORLD_BAD_VALUE", wf, at + ".asset", "Core asset key violated: %s" % str(asset),
					{"rule": "core asset key", "value": asset})
		else:
			_core_key(run, wf, at + ".asset", asset)


# ---- G7 ----
func _check_stage_rules(run: _Run, manifest: ModuleManifest, stages: Dictionary) -> void:
	if _mechanics == null:
		return
	var rules := StageRules.new(_mechanics, _blocks, _core_catalogs, manifest.minimum_core_version)
	for sid: StringName in manifest.stage_list:
		if not stages.has(sid):
			continue
		var list: Array[SchemaIssue] = rules.check(stages[sid])
		if SchemaIssue.count_errors(list) > 0:
			run.bad_stages[sid] = true
		run.add_schema(list, ModuleManifest.stage_file_of(sid))


# ---- G9 로컬라이즈(MODULE_SYSTEM §3.8) ----
## 참조 키 집합 R → 각 로케일 카탈로그(ko·en 오류, 그 밖 경고) · core.* = Core 카탈로그 · 카탈로그 항목 규칙(JsonCatalogLoader.check_messages —
## Core 카탈로그와 같은 함수) · ko ↔ en 키 집합 · URL(B*·F — builtin 경고 / external 오류) ·
## (P6-F2 BUG-0083) 글 안 태그 꼴·제어 문자 = LOC_BAD_VALUE(B — builtin 경고 / external 오류: 읽어 주기가 운영체제 음성에 넘기는 글).
func _check_locales(run: _Run, manifest: ModuleManifest, world: WorldDefinition, stages: Dictionary) -> void:
	var own: String = String(manifest.module_id)
	var external: bool = run.rec.trust_level != &"builtin"
	for loc: String in manifest.supported_locales:
		if not run.rec.catalogs.has(loc):
			continue
		var rel: String = "locales/%s.json" % loc
		var checked: Dictionary = JsonCatalogLoader.check_messages(run.rec.catalogs[loc], own, rel)
		for e: BokoError in checked["issues"]:
			var code: StringName = &"LOC_FOREIGN_KEY" if e.code == &"LOC_ASSET_KEY" else e.code
			if code == &"F_WRONG_TYPE":
				code = &"LOC_WRONG_TYPE"
			var key: String = str(e.args.get("key", ""))
			run.add(&"error", code, rel, _msg_path(key), e.message, {"key": key})
		for wm: BokoError in checked["warnings"]:
			if wm.code == &"LOC_BAD_VALUE":
				var key4: String = str(wm.args.get("key", ""))
				run.add(&"error" if external else &"warning", &"LOC_BAD_VALUE", rel, _msg_path(key4), wm.message,
						{"key": key4, "rule": "text_markup_or_control"})
		if run.text_checks:
			for w: BokoError in checked["warnings"]:
				if w.code != &"LOC_URL_IN_TEXT":
					continue
				var key2: String = str(w.args.get("key", ""))
				run.add(&"error" if external else &"warning", &"LOC_URL_IN_TEXT", rel, _msg_path(key2),
						"message \"%s\" contains a URL" % key2, {"key": key2})
	# ko ↔ en 키 집합(REQ-L10N-002)
	if run.rec.catalogs.has("ko") and run.rec.catalogs.has("en"):
		_key_set_mismatch(run, run.rec.catalogs["ko"], run.rec.catalogs["en"], "ko", "en")
	# 참조 키
	var refs: Dictionary = _referenced_keys(run, manifest, world, stages)
	var keys: Array = refs.keys()
	keys.sort()
	for k: Variant in keys:
		var key3: String = String(k)
		var where: Dictionary = refs[k]
		var ns: String = LocKey.namespace_of(key3)
		if ns == own:
			for loc2: String in manifest.supported_locales:
				if not run.rec.catalogs.has(loc2) or (run.rec.catalogs[loc2] as Dictionary).has(key3):
					continue
				var required: bool = Ids.REQUIRED_LOCALES.has(loc2)
				run.add(&"error" if required else &"warning", &"LOC_MISSING_KEY", where["file"], where["json_path"],
						"missing key %s in %s" % [key3, loc2], {"key": key3, "locale": loc2})
		elif ns == LocKey.CORE_NAMESPACE and _core_catalogs != null:
			for loc3: String in Ids.REQUIRED_LOCALES:
				if _core_catalogs.has_locale(loc3) and not _core_catalogs.has_key(loc3, key3):
					run.add(&"error", &"LOC_MISSING_KEY", where["file"], where["json_path"], "missing key %s in %s" % [key3, loc3],
							{"key": key3, "locale": loc3, "catalog": "core"})


func _key_set_mismatch(run: _Run, a: Dictionary, b: Dictionary, a_name: String, b_name: String) -> void:
	var all: Dictionary = {}
	for k: Variant in a.keys():
		all[String(k)] = true
	for k2: Variant in b.keys():
		all[String(k2)] = true
	var keys: Array = all.keys()
	keys.sort()
	for k3: Variant in keys:
		var key: String = String(k3)
		if not a.has(key):
			run.add(&"error", &"LOC_KEY_SET_MISMATCH", "locales/%s.json" % a_name, "$.messages",
					"key \"%s\" exists in %s but not in %s" % [key, b_name, a_name], {"key": key, "a": b_name, "b": a_name})
		elif not b.has(key):
			run.add(&"error", &"LOC_KEY_SET_MISMATCH", "locales/%s.json" % b_name, "$.messages",
					"key \"%s\" exists in %s but not in %s" % [key, a_name, b_name], {"key": key, "a": a_name, "b": b_name})


static func _msg_path(key: String) -> String:
	return "$.messages[\"%s\"]" % key if not key.is_empty() else "$.messages"


## R(MODULE_SYSTEM §3.8): manifest display_name·description + world·스테이지 문서 안 `*_key`(문자열)·`*_keys`(문자열 배열) 값 전부
## (tagline·NPC·미션·학습 목표·업적·꾸미기·제목·설명·성공·힌트·목표 라벨·튜토리얼·npc line_key·프리셋 변수·프로그램 label_key) +
## (F) builtin 훅 소스의 `<module_id>.` 문자열 리터럴. → key → {file, json_path}(처음 나온 자리)
func _referenced_keys(run: _Run, manifest: ModuleManifest, world: WorldDefinition, stages: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	_ref_key(out, manifest.display_name, MANIFEST_FILE, "$.display_name")
	_ref_key(out, manifest.description, MANIFEST_FILE, "$.description")
	if world != null:
		_walk_keys(out, world.to_dict(), manifest.world_file, "$")
	for sid: StringName in manifest.stage_list:
		if stages.has(sid):
			_walk_keys(out, (stages[sid] as StageDefinition).to_dict(), ModuleManifest.stage_file_of(sid), "$")
	for lit: Dictionary in run.hook_literals:
		_ref_key(out, String(lit["key"]), String(lit["file"]), "$")
	return out


static func _ref_key(out: Dictionary, key: String, file: String, json_path: String) -> void:
	if key.is_empty() or out.has(key):
		return
	out[key] = {"file": file, "json_path": json_path}


static func _walk_keys(out: Dictionary, v: Variant, file: String, at: String) -> void:
	if typeof(v) == TYPE_DICTIONARY:
		var d: Dictionary = v
		var keys: Array = d.keys()
		keys.sort()
		for k: Variant in keys:
			var name: String = String(k)
			var child: Variant = d[k]
			var p: String = SchemaReader.key_path(at, name)
			if name.ends_with("_key") and typeof(child) == TYPE_STRING:
				_ref_key(out, child, file, p)
			elif name.ends_with("_keys") and typeof(child) == TYPE_ARRAY:
				for i: int in range((child as Array).size()):
					if typeof((child as Array)[i]) == TYPE_STRING:
						_ref_key(out, (child as Array)[i], file, SchemaReader.index_path(p, i))
			else:
				_walk_keys(out, child, file, p)
	elif typeof(v) == TYPE_ARRAY:
		for i2: int in range((v as Array).size()):
			_walk_keys(out, (v as Array)[i2], file, SchemaReader.index_path(at, i2))


# ---- G10 보안 ----
## 스크립트(S-4 텍스트 — 로드 없음): 선언된 builtin 스크립트마다 ScriptSourceScanner(문법 부분집합·허용 식별자 — P4-K 구현). B*:
## external·디버그·FULL에서만(§3.5.4). (F) `<module_id>.` 문자열 리터럴을 G9 참조 키로 모은다.
func _check_scripts_security(run: _Run, manifest: ModuleManifest) -> void:
	if run.rec.trust_level != &"builtin" or not run.text_checks:
		return
	var rules: ModuleScriptRules = _script_rules if _script_rules != null else ModuleScriptRules.new()
	for d: ModuleScriptDecl in manifest.scripts:
		if d.path.is_empty() or not d.path.begins_with(ModuleScriptDecl.SCRIPTS_DIR):
			continue
		var rr: TextReadResult = run.source.read_text(run.path(d.path), MAX_STAGE_BYTES)
		if rr.status != &"ok":
			continue   # 없는 파일은 G5(REF_RESOURCE_NOT_FOUND·REF_FILE_NOT_FOUND)가 이미 본다
		var found: Array[SchemaIssue] = ScriptSourceScanner.scan(rr.text, rules)
		if SchemaIssue.count_errors(found) > 0:
			run.bad_scripts[d.path] = true
		for si: SchemaIssue in found:
			run.add(si.severity, si.code, d.path, si.json_path, si.message, si.details, si.line)
		if run.opts.is_full():
			for key: String in _module_literals(rr.text, String(manifest.module_id)):
				run.hook_literals.append({"key": key, "file": d.path})


## 소스 텍스트의 큰따옴표 문자열 중 `<module_id>.`로 시작하고 키 글자([a-z0-9_.])만으로 된 것(G9 참조 키 — §3.8 (F))
static func _module_literals(text: String, module_id: String) -> PackedStringArray:
	var out := PackedStringArray()
	var head: String = "\"" + module_id + "."
	var at: int = text.find(head)
	while at >= 0:
		var end: int = text.find("\"", at + 1)
		if end < 0:
			break
		var body: String = text.substr(at + 1, end - at - 1)
		if LocKey.is_valid(body) and not out.has(body):
			out.append(body)
		at = text.find(head, end + 1)
	return out


## 씬·리소스(§3.6.2 ①② — 로드 없음): ① 의존 목록(ModuleSourcePort.inspect_scene — uid를 먼저 푼 실제 대상, P4-K 구현) →
## SECURITY_SCENE_UID_MISMATCH·SECURITY_SCENE_HAS_SCRIPT·SECURITY_SCENE_EXTERNAL_DEPENDENCY·REF_SCENE_DEPENDENCY_MISSING(판정은 여기) ·
## ② 텍스트 규칙(SceneTextScanner — B*: external·디버그·FULL). inspect_scene이 못 했으면(오류) ①을 건너뛴다(그 출처의 몫 — 메모 N-M05).
func _check_scene_security(run: _Run) -> void:
	var rules: ModuleScriptRules = _script_rules if _script_rules != null else ModuleScriptRules.new()
	var public_core: PackedStringArray = _asset_keys.module_scene_dependency_paths() if _asset_keys != null else PackedStringArray()
	for rel: String in run.files:
		var ext: String = rel.get_extension().to_lower()
		if not SCENE_FILE_EXTS.has(ext):
			continue
		var path: String = run.path(rel)
		var before: int = run.rec.issues.size()
		var insp: SceneInspection = run.source.inspect_scene(path)
		if insp != null and insp.error == null:
			# 제품 출처(ResModuleSource — P4-K)는 의존 판정을 rule_issues(details.stage "B")로 이미 낸다 → 그대로 쓴다.
			# 판정 없이 사실(dependency_refs)만 주는 출처(시험 대역 등)면 같은 규칙으로 여기서 판정한다(N-M05).
			var source_judged: bool = false
			for ri0: ModuleIssue in insp.rule_issues:
				source_judged = source_judged or str(ri0.details.get("stage", "")) == "B"
			if not source_judged:
				_judge_dependencies(run, rel, insp, public_core)
			for ri: ModuleIssue in insp.rule_issues:
				if str(ri.details.get("stage", "")) == "B*" and not run.text_checks:
					continue   # 텍스트 규칙(B*)은 external·디버그·FULL에서만(§3.5.4)
				_add_unique(run, ri, rel)
		if run.text_checks and TEXT_SCENE_EXTS.has(ext):
			var rr: TextReadResult = run.source.read_text(path, MAX_LOCALE_BYTES)
			if rr.status == &"ok":
				for si: SchemaIssue in SceneTextScanner.scan(rel, rr.text, rules):
					_add_unique(run, ModuleIssue.error(si.code, rel, si.json_path, si.message, si.details) if si.is_error() \
							else ModuleIssue.warning(si.code, rel, si.json_path, si.message, si.details), rel, si.line)
		for k: int in range(before, run.rec.issues.size()):
			if run.rec.issues[k].is_error():
				run.bad_scenes[rel] = true


func _judge_dependencies(run: _Run, rel: String, insp: SceneInspection, public_core: PackedStringArray) -> void:
	var root: String = run.rec.root + "/"
	for ref: Dictionary in insp.dependency_refs:
		var uid: String = str(ref.get("uid", ""))
		var p: String = str(ref.get("path", ""))
		var resolved: String = str(ref.get("resolved", ""))
		var target: String = resolved if not resolved.is_empty() else p
		if p.begins_with("uid://"):
			run.add(&"error", &"SECURITY_SCENE_UID_MISMATCH", rel, "$", "%s: ext_resource \"%s\" has uid %s that %s" % [rel, p, p,
					"points to \"%s\"" % resolved if not resolved.is_empty() else "cannot be resolved"],
					{"uid": p, "path": p, "resolved": resolved, "form": "path_uid"})
		elif not uid.is_empty() and (resolved.is_empty() or resolved != p):
			run.add(&"error", &"SECURITY_SCENE_UID_MISMATCH", rel, "$", "%s: ext_resource \"%s\" has uid %s that %s" % [rel, p, uid,
					"points to \"%s\"" % resolved if not resolved.is_empty() else "cannot be resolved"],
					{"uid": uid, "path": p, "resolved": resolved})
		if target.is_empty():
			continue
		if SCRIPT_DEP_EXTS.has(target.get_extension().to_lower()):
			run.add(&"error", &"SECURITY_SCENE_HAS_SCRIPT", rel, "$", "%s references a script (%s)" % [rel, target],
					{"how": "dependency", "target": target})
			continue
		var inside: bool = target.begins_with(root) and not target.substr(root.length()).split("/").has("..")
		if not inside:
			if not public_core.has(target):
				run.add(&"error", &"SECURITY_SCENE_EXTERNAL_DEPENDENCY", rel, "$", "%s depends on \"%s\" outside the module" % [rel, target],
						{"dep": target})
			continue
		if not run.source.resource_exists(target) and not run.source.raw_file_exists(target):
			run.add(&"error", &"REF_SCENE_DEPENDENCY_MISSING", rel, "$", "%s depends on missing \"%s\"" % [rel, target], {"dep": target})


## 같은 (코드, 파일, json_path, 메시지)가 이미 있으면 더하지 않는다(inspect_scene·probe_scene·텍스트 검사가 같은 위반을 낼 수 있다)
func _add_unique(run: _Run, issue: ModuleIssue, rel: String, line: int = 0) -> void:
	var file: String = issue.file if not issue.file.is_empty() else rel
	for ex: ModuleIssue in run.rec.issues:
		if ex.code == issue.code and ex.file == file and ex.json_path == issue.json_path and ex.message == issue.message:
			return
	run.add(issue.severity, issue.code, file, issue.json_path, issue.message, issue.details, line if line > 0 else issue.line)


# ---- F: 가져오기 설정(§3.6.2 ③ — 텍스트만) ----
func _check_imports(run: _Run) -> void:
	for rel: String in run.files:
		if not IMPORTED_ASSET_EXTS.has(rel.get_extension().to_lower()):
			continue
		var imp: String = run.path(rel + ".import")
		if not run.source.raw_file_exists(imp):
			continue
		var rr: TextReadResult = run.source.read_text(imp, MAX_WORLD_BYTES)
		if rr.status != &"ok":
			continue
		var ln: int = 0
		for line: String in rr.text.split("\n"):
			ln += 1
			var t: String = line.strip_edges()
			var eq: int = t.find("=")
			if eq < 0:
				continue
			var k: String = t.substr(0, eq).strip_edges()
			var v: String = t.substr(eq + 1).strip_edges()
			var set_script: bool = (k == "import_script/path" and v != "\"\"" and not v.is_empty()) \
					or (k == "nodes/root_script" and v != "null" and v != "\"\"" and not v.is_empty())
			if set_script:
				run.add(&"error", &"SECURITY_IMPORT_SCRIPT", rel + ".import", "$", "%s.import sets an import script" % rel,
						{"key": k, "value": v}, ln)


# ---- F1 씬 로드·마커(§3.6.2 ④ — 텍스트 보안 검사를 통과한 builtin만) ----
func _probe_scenes(run: _Run, manifest: ModuleManifest, world: WorldDefinition, stages: Dictionary) -> void:
	var targets: PackedStringArray = PackedStringArray()
	if not manifest.entry_scene.is_empty():
		targets.append(manifest.entry_scene)
	for sid: StringName in manifest.stage_list:
		if stages.has(sid):
			var b: Variant = (stages[sid] as StageDefinition).presentation().get("backdrop_scene", null)
			if typeof(b) == TYPE_STRING and not targets.has(b):
				targets.append(b)
	for rel: String in run.files:
		if PROBE_SCENE_EXTS.has(rel.get_extension().to_lower()) and not targets.has(rel):
			targets.append(rel)
	for rel2: String in targets:
		if run.bad_scenes.has(rel2) or not run.files.has(rel2):
			continue
		var before: int = _logger.engine_error_count() if _logger != null else 0
		var insp: SceneInspection = _probe.probe_scene(run.path(rel2))
		var after: int = _logger.engine_error_count() if _logger != null else 0
		run.expected_engine_errors += maxi(0, after - before)
		if insp == null or not insp.ok:
			run.add(&"error", &"REF_SCENE_LOAD_FAILED", rel2, "$", "cannot load scene %s" % rel2,
					{"error": String(insp.error.code) if insp != null and insp.error != null else ""})
			continue
		for ri: ModuleIssue in insp.rule_issues:
			_add_unique(run, ri, rel2)
		if rel2 == manifest.entry_scene and world != null:
			_check_markers(run, manifest, world, rel2, insp)


func _check_markers(run: _Run, manifest: ModuleManifest, world: WorldDefinition, scene: String, insp: SceneInspection) -> void:
	var wanted: Array[Dictionary] = []
	if not world.hub_player_spawn.is_empty():
		wanted.append({"name": world.hub_player_spawn, "at": "$.hub.player_spawn", "type": "Marker3D"})
	if not world.hub_stage_board_anchor.is_empty():
		wanted.append({"name": world.hub_stage_board_anchor, "at": "$.hub.stage_board_anchor", "type": ""})
	for i: int in range(world.npcs.size()):
		var a: String = world.npcs[i].hub_anchor
		if not a.is_empty():
			wanted.append({"name": a, "at": "$.npcs[%d].hub_anchor" % i, "type": ""})
	for w: Dictionary in wanted:
		var name: String = w["name"]
		var hits: Array[int] = []
		for k: int in range(insp.node_paths.size()):
			if String(insp.node_paths[k]).get_file() == name:
				hits.append(k)
		if hits.is_empty():
			run.add(&"error", &"REF_MARKER_MISSING", manifest.world_file, w["at"], "marker \"%s\" not found in %s" % [name, scene],
					{"name": name, "scene": scene})
		elif hits.size() > 1:
			run.add(&"error", &"REF_MARKER_NOT_UNIQUE", manifest.world_file, w["at"], "marker \"%s\" appears %d times in %s" % [name,
					hits.size(), scene], {"name": name, "scene": scene, "count": hits.size()})
		elif not String(w["type"]).is_empty() and hits[0] < insp.node_types.size() \
				and String(insp.node_types[hits[0]]) != String(w["type"]):
			run.add(&"error", &"REF_MARKER_WRONG_TYPE", manifest.world_file, w["at"], "marker \"%s\" must be %s, got %s" % [name,
					w["type"], insp.node_types[hits[0]]], {"name": name, "expected": w["type"], "actual": insp.node_types[hits[0]]})
	_check_collectible_markers(run, manifest, world, scene, insp)


## (P6-PR — MODULE_SYSTEM §3.4.11 표 · DATA_MODEL §8.2.2) 바람방울 marker = 허브 씬 루트에서 본 **경로**(이름이 아니다 — 다른 묶음 아래
## 같은 이름 B1이 둘 있어도 된다). 그 경로 노드 없음 = REF_MARKER_MISSING · Node3D 계열 아님 = REF_MARKER_WRONG_TYPE(F).
## Node3D 계열 = 클래스 이름 Node3D 또는 "…3D"(Marker3D·MeshInstance3D·Area3D …) — application 층은 ClassDB를 쓰지 않는다(R-16).
## 타입이 빈 노드(인스턴스 씬 — 씬 상태가 타입을 적지 않는다)는 판정하지 않는다
func _check_collectible_markers(run: _Run, manifest: ModuleManifest, world: WorldDefinition, scene: String,
		insp: SceneInspection) -> void:
	for c: HubCollectible in world.hub_collectibles:
		var at: String = "$.hub.collectibles[%d].marker" % c.index
		var k: int = insp.node_paths.find(c.marker)
		if k < 0:
			run.add(&"error", &"REF_MARKER_MISSING", manifest.world_file, at, "marker \"%s\" not found in %s" % [c.marker, scene],
					{"name": c.marker, "scene": scene})
			continue
		var ty: String = String(insp.node_types[k]) if k < insp.node_types.size() else ""
		if not ty.is_empty() and not is_node3d_family(ty):
			run.add(&"error", &"REF_MARKER_WRONG_TYPE", manifest.world_file, at, "marker \"%s\" must be %s, got %s" % [c.marker,
					"Node3D", ty], {"name": c.marker, "expected": "Node3D", "actual": ty})


## 공개 보조(P6-PR — 런타임 허브 배치기도 같은 판정을 쓰게): 노드 클래스 이름이 Node3D 계열인가(이름 규칙 — ClassDB 없이)
static func is_node3d_family(type_name: String) -> bool:
	return type_name == "Node3D" or type_name.ends_with("3D")


# ---- F2 훅 스크립트 로드(S-5·S-6 — S-1~S-4를 통과한 builtin만) ----
func _probe_hook_scripts(run: _Run, manifest: ModuleManifest) -> void:
	var rules: ModuleScriptRules = _script_rules if _script_rules != null else ModuleScriptRules.new()
	for i: int in range(manifest.scripts.size()):
		var d: ModuleScriptDecl = manifest.scripts[i]
		if d.path.is_empty() or run.bad_scripts.has(d.path) or not run.files.has(d.path) or not run.text_checks:
			continue
		var at: String = "$"
		var base: String = rules.hook_base_path(d.hook)
		var before: int = _logger.engine_error_count() if _logger != null else 0
		var hp: HookScriptProbe = _probe.probe_hook_script(run.path(d.path), base)
		var after: int = _logger.engine_error_count() if _logger != null else 0
		run.expected_engine_errors += maxi(0, after - before)
		if hp == null or not hp.loaded:
			run.add(&"error", &"SECURITY_SCRIPT_PARSE_ERROR", d.path, at, "script %s failed to compile" % d.path,
					{"error": String(hp.error.code) if hp != null and hp.error != null else ""})
			continue
		if not hp.extends_base:
			run.add(&"error", &"SECURITY_SCRIPT_BAD_BASE", d.path, at, "%s must extend %s" % [d.path, base], {"base": base})
		if hp.is_abstract or not hp.can_instantiate:
			run.add(&"error", &"SECURITY_SCRIPT_ABSTRACT", d.path, at, "%s is abstract or not instantiable" % d.path,
					{"is_abstract": hp.is_abstract, "can_instantiate": hp.can_instantiate})


# ---- F3 기준 해답(§3.7) — G7 오류가 없는 스테이지만 ----
func _solve_stages(run: _Run, manifest: ModuleManifest, stages: Dictionary) -> void:
	for sid: StringName in manifest.stage_list:
		if not stages.has(sid) or run.bad_stages.has(sid):
			continue
		var found: Array[ModuleIssue] = _solutions.check(stages[sid])
		var bad: bool = false
		for issue: ModuleIssue in found:
			issue.phase = run.opts.issue_phase()
			run.rec.issues.append(issue)
			if issue.is_error():
				bad = true
		if not bad:
			run.rec.solved_stages.append(sid)


# ---- F4 로케일 심화(§3.8) ----
func _check_locales_deep(run: _Run, manifest: ModuleManifest, world: WorldDefinition, stages: Dictionary) -> void:
	var locs: PackedStringArray = PackedStringArray()
	for loc: String in manifest.supported_locales:
		if run.rec.catalogs.has(loc):
			locs.append(loc)
	if locs.is_empty():
		return
	var base_loc: String = "en" if locs.has("en") else locs[0]
	var base: Dictionary = run.rec.catalogs[base_loc]
	var keys: Array = base.keys()
	keys.sort()
	for k: Variant in keys:
		var key: String = String(k)
		var pb: PackedStringArray = LocKey.placeholders(str(base[k]))
		for loc2: String in locs:
			if loc2 == base_loc or not (run.rec.catalogs[loc2] as Dictionary).has(key):
				continue
			var po: PackedStringArray = LocKey.placeholders(str((run.rec.catalogs[loc2] as Dictionary)[key]))
			if po != pb:
				run.add(&"error", &"LOC_PLACEHOLDER_MISMATCH", "locales/%s.json" % loc2, _msg_path(key),
						"placeholders differ for \"%s\": %s vs %s" % [key, str(pb), str(po)], {"key": key, "a": base_loc, "b": loc2})
	var refs: Dictionary = _referenced_keys(run, manifest, world, stages)
	# 관례 키(데이터에서 참조하지 않지만 Core가 이름으로 찾는다): 새 블록 카드 맥락 문장 <module>.stage.<local>.new_block(Q-P4-17)
	for sid: StringName in manifest.stage_list:
		if Ids.is_ns_id(String(sid)):
			_ref_key(refs, "%s.stage.%s.new_block" % [manifest.module_id, Ids.split_ns_id(String(sid))[1]], "", "$")
	for k2: Variant in keys:
		var key2: String = String(k2)
		if not refs.has(key2):
			run.add(&"warning", &"LOC_UNUSED_KEY", "locales/%s.json" % base_loc, _msg_path(key2),
					"key \"%s\" is never referenced" % key2, {"key": key2})
		var pair: String = ""
		if key2.ends_with(".one"):
			pair = key2.trim_suffix(".one") + ".other"
		elif key2.ends_with(".other"):
			pair = key2.trim_suffix(".other") + ".one"
		if not pair.is_empty() and not base.has(pair):
			run.add(&"warning", &"LOC_PLURAL_PAIR_INCOMPLETE", "locales/%s.json" % base_loc, _msg_path(key2),
					"plural key \"%s\" lacks its pair" % key2, {"key": key2, "pair": pair})


# ---- F4 진행 도달성(WORLD_UNREACHABLE_CONTENT) ----
## 새 저장에서 시작해 열린 스테이지를 모두 3별로 깬다고 가정하고 잠금 해제를 되풀이 계산 — 끝까지 열리지 않는 스테이지·미션 = 오류.
## 판정은 자기 모듈 대상 조건만(다른 모듈·XP·전체 별 합은 충족으로 본다 — 모듈 하나로는 알 수 없다, I-1).
func _check_reachability(run: _Run, manifest: ModuleManifest, world: WorldDefinition, stages: Dictionary) -> void:
	var own: String = String(manifest.module_id)
	var done: Dictionary = {}        # 깬 스테이지
	var missions_done: Dictionary = {}
	var guard: int = 0
	var changed: bool = true
	while changed and guard < 256:
		changed = false
		guard += 1
		for i: int in range(manifest.stage_list.size()):
			var sid: StringName = manifest.stage_list[i]
			if done.has(sid) or not stages.has(sid):
				continue
			var st: StageDefinition = stages[sid]
			var open: bool = false
			if st.has_unlock:
				open = _spec_met(st.unlock, own, manifest, done, missions_done)
			else:
				open = i == 0 or done.has(manifest.stage_list[i - 1])
			var m: MissionDefinition = world.find_mission(st.mission_id) if st.mission_id != &"" else null
			if open and m != null and not m.unlock.is_empty():
				open = _spec_met(m.unlock, own, manifest, done, missions_done)
			if open:
				done[sid] = true
				changed = true
		for m2: MissionDefinition in world.missions:
			if missions_done.has(m2.mission_id):
				continue
			var all: bool = not m2.stage_ids.is_empty()
			for s2: StringName in m2.stage_ids:
				if not done.has(s2):
					all = false
			if all:
				missions_done[m2.mission_id] = true
				changed = true
	for j: int in range(manifest.stage_list.size()):
		var sid2: StringName = manifest.stage_list[j]
		if stages.has(sid2) and not done.has(sid2):
			run.add(&"error", &"WORLD_UNREACHABLE_CONTENT", ModuleManifest.stage_file_of(sid2), "$.unlock",
					"stage \"%s\" can never be unlocked" % sid2, {"kind": "stage", "id": String(sid2)})
	for k: int in range(world.missions.size()):
		var m3: MissionDefinition = world.missions[k]
		if not missions_done.has(m3.mission_id):
			run.add(&"error", &"WORLD_UNREACHABLE_CONTENT", manifest.world_file, "$.missions[%d]" % k,
					"mission \"%s\" can never be unlocked" % m3.mission_id, {"kind": "mission", "id": String(m3.mission_id)})


static func _spec_met(spec: Dictionary, own: String, manifest: ModuleManifest, done: Dictionary, missions_done: Dictionary) -> bool:
	if SchemaReader.is_always_open(spec):
		return true
	var req_v: Variant = spec.get("requires", [])
	if typeof(req_v) != TYPE_ARRAY:
		return true
	var any_mode: bool = str(spec.get("mode", "all")) == "any"
	var hit: int = 0
	for c: Variant in (req_v as Array):
		if typeof(c) == TYPE_DICTIONARY and _cond_met(c, own, manifest, done, missions_done):
			hit += 1
	return hit > 0 if any_mode else hit == (req_v as Array).size()


static func _cond_met(c: Dictionary, own: String, manifest: ModuleManifest, done: Dictionary, missions_done: Dictionary) -> bool:
	var t: String = str(c.get("type", ""))
	match t:
		"stage_completed", "stage_stars_at_least":
			var sid: String = str(c.get("stage_id", ""))
			return Ids.namespace_of(sid) != own or done.has(StringName(sid))
		"mission_completed":
			var mid: String = str(c.get("mission_id", ""))
			return Ids.namespace_of(mid) != own or missions_done.has(StringName(mid))
		"world_completed":
			return str(c.get("world_id", "")) != own or done.size() >= manifest.stage_list.size()
		"world_stars_at_least":
			return str(c.get("world_id", "")) != own or done.size() * 3 >= Ids.to_json_int(c.get("stars", 0))
		"stages_completed_in_world":
			return str(c.get("world_id", "")) != own or done.size() >= Ids.to_json_int(c.get("count", 0))
	return true   # always·stars_total_at_least·xp_at_least·모르는 종류 = 충족(모듈 밖 진행 — 알 수 없음)


# ---- F4 자산 예산(경고) ----
func _check_budgets(run: _Run, manifest: ModuleManifest) -> void:
	var stats: ModuleAssetStats = run.opts.asset_stats
	if stats == null:
		return
	var total: int = 0
	for rel: String in run.files:
		var size: int = stats.file_size(run.path(rel))
		if size < 0:
			continue
		total += size
		var ext: String = rel.get_extension().to_lower()
		if not rel.begins_with("assets/") or SIDECAR_EXTS.has(ext):
			continue
		if size > ASSET_BUDGET_BYTES:
			run.add(&"warning", &"SIZE_ASSET_LARGE", rel, "$", "%s is %d bytes (budget %d)" % [rel, size, ASSET_BUDGET_BYTES],
					{"size": size, "limit": ASSET_BUDGET_BYTES})
		elif IMAGE_EXTS.has(ext):
			var px: Vector2i = stats.image_size(run.path(rel))
			if px.x > TEXTURE_BUDGET_PX or px.y > TEXTURE_BUDGET_PX:
				run.add(&"warning", &"SIZE_ASSET_LARGE", rel, "$", "%s is %dx%d px (budget %d px)" % [rel, px.x, px.y, TEXTURE_BUDGET_PX],
						{"width": px.x, "height": px.y, "limit": TEXTURE_BUDGET_PX})
	if total > MODULE_BUDGET_BYTES:
		run.add(&"warning", &"SIZE_MODULE_LARGE", "", "$", "module is %d bytes (budget %d)" % [total, MODULE_BUDGET_BYTES],
				{"size": total, "limit": MODULE_BUDGET_BYTES})
	if not manifest.thumbnail.is_empty() and run.files.has(manifest.thumbnail):
		var t: Vector2i = stats.image_size(run.path(manifest.thumbnail))
		if t != Vector2i.ZERO and t != THUMBNAIL_SIZE:
			run.add(&"warning", &"SIZE_THUMBNAIL", manifest.thumbnail, "$", "thumbnail is %dx%d, recommended 512x288" % [t.x, t.y],
					{"width": t.x, "height": t.y})


# ---- 세트 검사 보조 ----
## 기록 하나의 잠금 조건이 가리키는 다른 모듈 대상 → [{module_id, id, file, json_path}]
static func _unlock_targets(rec: ModuleRecord) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var own: String = String(rec.module_id)
	var wf: String = rec.manifest.world_file
	_spec_targets(out, own, rec.world.unlock, wf, "$.unlock")
	for i: int in range(rec.world.missions.size()):
		_spec_targets(out, own, rec.world.missions[i].unlock, wf, "$.missions[%d].unlock" % i)
	for i2: int in range(rec.world.state_props.size()):
		var prop: Variant = rec.world.state_props[i2]
		if typeof(prop) != TYPE_DICTIONARY:
			continue
		for cond_key: String in STATE_PROP_CONDITIONS:   # (P5-V) hidden_when도 같은 잠금 조건(DATA_MODEL §8.2.2 v0.7.11)
			if typeof((prop as Dictionary).get(cond_key, null)) == TYPE_DICTIONARY:
				_spec_targets(out, own, (prop as Dictionary)[cond_key], wf, "$.hub.state_props[%d].%s" % [i2, cond_key])
	for c: HubCollectible in rec.world.hub_collectibles:   # (P6-PR) 바람방울 visible_when도 같은 잠금 조건(§3.4.11 표)
		if not c.visible_when.is_empty():
			_spec_targets(out, own, c.visible_when, wf, "$.hub.collectibles[%d].visible_when" % c.index)
	for kind: String in ["cosmetics", "achievements"]:
		var defs: Array[Dictionary] = rec.world.definitions_of(kind)
		for i3: int in range(defs.size()):
			if typeof(defs[i3].get("unlock", null)) == TYPE_DICTIONARY:
				_spec_targets(out, own, defs[i3]["unlock"], wf, "$.%s[%d].unlock" % [kind, i3])
	for sid: StringName in rec.manifest.stage_list:
		if rec.stages.has(sid):
			var st: StageDefinition = rec.stages[sid]
			_spec_targets(out, own, st.unlock, ModuleManifest.stage_file_of(sid), "$.unlock")
	return out


static func _spec_targets(out: Array[Dictionary], own: String, spec: Dictionary, file: String, at: String) -> void:
	var req_v: Variant = spec.get("requires", null)
	if typeof(req_v) != TYPE_ARRAY:
		return
	for i: int in range((req_v as Array).size()):
		var c: Variant = (req_v as Array)[i]
		if typeof(c) != TYPE_DICTIONARY:
			continue
		for key: String in ["stage_id", "mission_id", "world_id"]:
			var v: Variant = (c as Dictionary).get(key, null)
			if typeof(v) != TYPE_STRING:
				continue
			var target: String = String(v) if key == "world_id" else Ids.namespace_of(String(v))
			if target.is_empty() or target == own:
				continue
			out.append({"module_id": target, "id": String(v), "file": file, "key": key, "cond": c,
					"json_path": "%s.requires[%d].%s" % [at, i, key]})


# ------------------------------------------------------------------------------------------------
## 검증 한 번의 상태(모듈 하나). BOOT 단락 판정·문제 기록.
class _Run:
	extends RefCounted
	var rec: ModuleRecord
	var source: ModuleSourcePort
	var opts: ValidationOptions
	var text_checks: bool = false                    # B* 텍스트 검사 켬(ValidationOptions.resolves_text_checks)
	var files: PackedStringArray = PackedStringArray()   # G0 — 모듈 루트 기준 파일 경로(이름순)
	var bad_stages: Dictionary = {}                  # G7 오류가 있는 stage_id → true(F3 건너뜀)
	var bad_scenes: Dictionary = {}                  # G10 오류가 있는 씬 rel → true(F1 로드 안 함 — P-9)
	var bad_scripts: Dictionary = {}                 # S-4 오류가 있는 스크립트 rel → true(F2 로드 안 함)
	var unsafe_inventory: bool = false               # G0에 숨김·`.remap`·금지 파일 — F1·F2 로드 검사를 하지 않는다(RA-01, P4-FS)
	var hook_literals: Array[Dictionary] = []        # (F) 훅 소스의 <module_id>. 문자열 {key, file}
	var expected_engine_errors: int = 0              # F1·F2 로드 중 엔진 오류(모듈 문제 — I-8 계수에서 뺀다)

	func _init(p_rec: ModuleRecord, p_source: ModuleSourcePort, p_opts: ValidationOptions) -> void:
		rec = p_rec
		source = p_source
		opts = p_opts

	func path(rel: String) -> String:
		return rec.root.path_join(rel)

	func add(severity: StringName, code: StringName, file: String, json_path: String, message: String,
			details: Dictionary = {}, line: int = 0) -> void:
		var issue: ModuleIssue
		if severity == &"error":
			issue = ModuleIssue.error(code, file, json_path, message, details)
		else:
			issue = ModuleIssue.warning(code, file, json_path, message, details)
		issue.line = line
		issue.phase = opts.issue_phase()
		rec.issues.append(issue)

	func add_schema(list: Array[SchemaIssue], file: String) -> void:
		for s: SchemaIssue in list:
			add(s.severity, s.code, file, s.json_path, s.message, s.details, s.line)

	## BOOT: 오류가 난 그룹을 마쳤으면 멈춘다(P-5). FULL: 끝까지.
	func should_stop() -> bool:
		return opts.profile == ValidationOptions.Profile.BOOT and rec.has_errors()
