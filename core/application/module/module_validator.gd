class_name ModuleValidator
extends RefCounted
## 모듈 하나 검증(MODULE_SYSTEM §3 — 오류 코드 이름은 §3.4 표 그대로). 부팅·CLI·테스트가 같은 코드를 쓴다(P-1).
## **Phase 1 범위 = manifest·world 수준**(ARCHITECTURE §13 P1, PHASE1_NOTES_D N-D06):
##   G1 어휘(manifest·world·stages·locales: 크기 → BOM → parse → (B*)StrictJsonScanner → 객체)
##   G2·G3 manifest 스키마·신원·버전(minimum_core_version 호환·schema_version)·신뢰 상승, world·stage·locale 머리와 필드 형식
##   G4 ID(형식·네임스페이스·모듈 안 중복·stage_list 중복·파일 ↔ stage_id) · G5 필수 파일·자산 존재(포트 — 로드 없음)·
##   Core 자산 키·모듈 안 참조 ID(미션·스테이지·학습 목표·잠금 조건의 자기 모듈 대상·보상 items)·의존 선언 없는 다른 모듈 참조·
##   Script Hook 참조(S-7) · G6 미션 ↔ 스테이지
## P4: G0 인벤토리(파일 나열·이름·금지 파일), G7 스테이지 규칙·메커닉, G9 로케일 완전성, G10 씬·스크립트 보안(S-2·S-4·씬 규칙),
##   FULL의 F1~F4. 모듈 스크립트·씬은 로드하지 않는다(BRIEF §8 B2 — 로드 = 코드 실행).
## 단락(P-5): manifest를 못 읽거나 신원이 틀리면 즉시 끝. BOOT는 오류가 난 그룹을 마친 뒤 멈춘다, FULL은 끝까지 모은다.

const MANIFEST_FILE: String = "manifest.json"
const MAX_MANIFEST_BYTES: int = 262144     # 256 KiB (DATA_MODEL §1.5)
const MAX_WORLD_BYTES: int = 262144
const MAX_STAGE_BYTES: int = 524288        # 512 KiB
const MAX_LOCALE_BYTES: int = 1048576      # 1 MiB
const LOCALE_FORMAT: String = "boko.locale"
const LOCALE_KEYS: Array[String] = ["format", "schema_version", "locale", "namespace", "messages"]

var _blocks: BlockRegistry
var _mechanics: MechanicRegistry
var _asset_keys: AssetKeyTable
var _core_catalogs: CoreCatalogIndex
var _script_rules: ModuleScriptRules
var _probe: ModuleProbePort
var _solutions: StageSolutionChecker
var _logger: BokoLog


## 생성자 = MODULE_SYSTEM §5.2 계약 시그니처(P4 단계 0 — Queen D-074 계약 변경 AD-4. P1 N-D06의 5인수 꼴을 정본에 맞췄다).
## core_catalogs·script_rules·solutions는 아직 받아 두기만 한다 — G9·G10·FULL F3 검사는 P4-M(조립 루트는 단계 1까지 null을 넘긴다).
## blocks·mechanics·probe도 P4 검사용으로 받아 두기만 한다.
## asset_keys == null이면 Core 자산 키 대조(REF_UNKNOWN_CORE_ASSET_KEY)를 건너뛴다(Core 데이터 없이 도는 단위 테스트).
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
	_validate(run)
	# I-8: 검증 중 엔진 오류(검증기 자신의 런타임 오류)가 늘었으면 Core 버그로 격리
	var errors_after: int = _logger.engine_error_count() if _logger != null else 0
	if errors_after > errors_before:
		run.add(&"error", &"CORE_VALIDATOR_FAULT", "", "$", "validator fault while checking this module (Core bug)",
				{"engine_errors": errors_after - errors_before})
		if _logger != null:
			_logger.error(&"module", "validator fault", {"code": &"CORE_VALIDATOR_FAULT", "module_dir": rec.dir_name})
	rec.state = ModuleRecord.State.QUARANTINED if rec.has_errors() else ModuleRecord.State.VALIDATED
	rec.sort_issues()
	return rec


## CLI --all 세트 검사(REF_UNLOCK_TARGET_MISSING 격상 등) — P4~P5(모듈 CLI와 함께). Phase 1은 아무것도 하지 않는다.
func validate_set(_records: Array[ModuleRecord], _options: ValidationOptions) -> void:
	pass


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
	if world != null:
		_check_world_refs(run, manifest, world, stages)
		_check_condition_and_reward_refs(run, manifest, world, stages)
		_check_script_refs(run, manifest, world)
	if run.should_stop():
		_store_stages(rec, manifest, stages)
		return
	# ---- G6 월드 일관성 ----
	if world != null:
		_check_missions(run, manifest, world, stages)
	_store_stages(rec, manifest, stages)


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
		for li: LexIssue in StrictJsonScanner.scan(text.to_utf8_buffer()):
			var msg: String = _lex_message(li)
			var det: Dictionary = {"detail": li.detail}
			if li.first_line > 0:
				det["first_line"] = li.first_line
			run.add(&"error", li.code, rel, li.json_path, msg, det, li.line)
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


## 모듈 안 NsId 참조(REF_UNKNOWN_ID): 미션 npc_id·stage_ids, 스테이지 mission_id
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


## 잠금 해제 조건·학습 목표·보상 items의 NsId 참조(MODULE_SYSTEM §3.4.4, DATA_MODEL §8.4·§7.3·§7.10·§2.3 — 검토 A-08):
##   · 잠금 조건(world·미션·허브 state_props visible_when·스테이지 unlock)의 **자기 모듈** stage_id·mission_id = 정의돼 있어야 한다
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
		if typeof(prop) == TYPE_DICTIONARY and typeof((prop as Dictionary).get("visible_when", null)) == TYPE_DICTIONARY:
			_unlock_refs(run, manifest, world, wf, "$.hub.state_props[%d].visible_when" % i, (prop as Dictionary)["visible_when"])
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


# ------------------------------------------------------------------------------------------------
## 검증 한 번의 상태(모듈 하나). BOOT 단락 판정·문제 기록.
class _Run:
	extends RefCounted
	var rec: ModuleRecord
	var source: ModuleSourcePort
	var opts: ValidationOptions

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
