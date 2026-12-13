class_name ModuleService
extends RefCounted
## 발견 → 검증 → 의존성 해석 → 등록 → 보고(D-009, MODULE_SYSTEM §1.4·§5.1). 부팅에 한 번 discover_all(), 이후 조회만.
## 모듈 사이 영향은 두 가지뿐 — module_id 중복과 필수 의존 실패 전파(I-5). 모듈 단위로 전부 등록하거나 전혀 등록하지 않는다(I-3).
## 격리된 모듈도 기록은 남는다(보고·보호자 화면). 콘텐츠 오류는 WARN(정상 흐름 — ARCHITECTURE §8), Core 버그 신호만 ERROR.
signal report_updated(report: ModuleLoadReport)     # 부팅 1회 + 런타임 문제 추가 시. EventManager.module_report_ready로도 중계(EV-1)

var _sources: Array[ModuleSourcePort] = []
var _validator: ModuleValidator
var _worlds: WorldRegistry
var _localization: LocalizationManager
var _report_sink: ModuleReportSink
var _logger: BokoLog
var _clock: ClockPort
var _options: ModuleServiceOptions
var _records: Array[ModuleRecord] = []
var _by_id: Dictionary = {}            # module_id → 대표 기록(등록된 것 우선)
var _report: ModuleLoadReport = null
var _source_info: Array[Dictionary] = []
var _discovered: bool = false


## localization == null이면 번역 등록을 건너뛴다(단위 테스트). report_sink == null이면 보고 파일을 쓰지 않는다(held 인스턴스·테스트).
func _init(sources: Array[ModuleSourcePort], validator: ModuleValidator, worlds: WorldRegistry,
		localization: LocalizationManager, report_sink: ModuleReportSink, logger: BokoLog,
		clock: ClockPort, options: ModuleServiceOptions) -> void:
	_sources = sources.duplicate()
	_validator = validator
	_worlds = worlds
	_localization = localization
	_report_sink = report_sink
	_logger = logger
	_clock = clock
	_options = options if options != null else ModuleServiceOptions.new()


## MODULE_SYSTEM §1.4. 두 번째 호출은 아무것도 다시 하지 않고 첫 보고를 돌려준다(레지스트리는 이미 freeze).
func discover_all() -> ModuleLoadReport:
	if _discovered:
		_warn("discover_all called twice; returning the first report", {})
		return _report
	_discovered = true
	var started_ms: int = _clock.now_msec() if _clock != null else 0   # (P6-PR) module.discover_ms(MODULE_SYSTEM §11.1 — BUG-0063)
	var vopts: ValidationOptions = _options.validation if _options.validation != null else ValidationOptions.new()
	# (1) 소스별·모듈별 검증 — 모듈끼리 서로의 파일을 읽지 않는다(I-1)
	var listed: Array[Array] = []       # [source, dir]
	for source: ModuleSourcePort in _sources:
		if source == null:
			continue
		var dirs: PackedStringArray = source.list_module_dirs()
		_source_info.append({"source_id": String(source.get_source_id()), "root": source.get_root().trim_suffix("/"), "error": null})
		for dir: String in dirs:
			listed.append([source, dir])
	var validated: Dictionary = {}      # 검증한 dir → true
	for pair: Array in listed:
		if _accepts(String(pair[1])):
			_validate_one(pair, vopts, validated)
	if not _options.module_filter.is_empty() and _options.include_filter_dependencies:
		_include_dependencies(listed, vopts, validated)
	# (1b) 모듈 간 데이터 검사(MODULE_SYSTEM §5.2 validate_set — REF_UNLOCK_TARGET_MISSING: 부팅 = 경고, CLI --all 세트 = builtin 오류). P4-M
	_validator.validate_set(_records, vopts)
	# (2) 모듈 간 — module_id 중복(DATA_MODEL §2.3)
	_apply_module_id_uniqueness()
	# (3) 의존성 해석(§5.4)
	var reps: Dictionary = _representatives()
	var candidates: Array[ModuleCandidate] = []
	for id: StringName in reps.keys():
		var r: ModuleRecord = reps[id]
		var deps: Array[ModuleDependency] = []
		var ver: SemVer = null
		if r.manifest != null:
			deps = r.manifest.dependencies
			ver = r.manifest.module_version
		candidates.append(ModuleCandidate.make(id, ver, r.trust_level, deps, r.has_errors()))
	var core: SemVer = vopts.effective_core_version()
	var plan: ResolutionPlan = DependencyResolver.resolve(candidates, core)
	for id2: StringName in reps.keys():
		var rec: ModuleRecord = reps[id2]
		for si: SchemaIssue in plan.issues_of(id2):
			var issue: ModuleIssue
			if si.is_error():
				issue = ModuleIssue.error(si.code, ModuleValidator.MANIFEST_FILE, si.json_path, si.message, si.details)
			else:
				issue = ModuleIssue.warning(si.code, ModuleValidator.MANIFEST_FILE, si.json_path, si.message, si.details)
			issue.phase = vopts.issue_phase()
			rec.issues.append(issue)
		match plan.status_of(id2):
			DependencyResolver.STATUS_OK:
				rec.state = ModuleRecord.State.RESOLVED
			DependencyResolver.STATUS_DISABLED:
				rec.state = ModuleRecord.State.DISABLED_DEPENDENCY
			_:
				rec.state = ModuleRecord.State.QUARANTINED
	# (4) 등록 — 로드 순서대로, 모듈 단위 원자적
	var registered: Dictionary = {}
	var n: int = 0
	for id3: StringName in plan.order:
		var rec3: ModuleRecord = reps[id3]
		if _register_atomically(rec3, n + 1, registered, vopts):
			n += 1
			registered[id3] = true
	if _worlds != null:
		_worlds.freeze()
	for rec4: ModuleRecord in _records:
		rec4.sort_issues()
		if rec4.state == ModuleRecord.State.QUARANTINED or rec4.state == ModuleRecord.State.DISABLED_DEPENDENCY:
			_warn("module not loaded", {"module_id": String(rec4.module_id), "status": String(rec4.report_status()),
					"codes": _error_codes(rec4)})
	_rebuild_index()
	# (5) 보고
	_report = _build_report()
	_write_report()
	if _logger != null:
		_logger.info(&"module", "modules discovered", {"loaded": _report.count_status(&"loaded"),
				"quarantined": _report.count_status(&"quarantined"),
				"disabled_dependency": _report.count_status(&"disabled_dependency")})
		# (P6-PR — MODULE_SYSTEM §11.1 측정 지점 · D-106 · BUG-0063) 제품 계측 한 줄: 발견·검증·해석·등록 전체(보고서 쓰기 포함)의 단조 시계 밀리초
		var elapsed_ms: int = maxi(0, _clock.now_msec() - started_ms) if _clock != null else -1
		_logger.info(&"perf", "module.discover_ms", {"ms": elapsed_ms, "modules": _report.module_count(),
				"loaded": _report.count_status(&"loaded")})
	report_updated.emit(_report)
	return _report


func get_report() -> ModuleLoadReport:
	return _report


## 없으면 null(격리 모듈도 기록은 있다). 같은 id가 여럿이면 등록된 기록, 없으면 먼저 발견된 기록.
func get_record(module_id: StringName) -> ModuleRecord:
	return _by_id.get(module_id, null)


## 등록 순서 → 격리·비활성(module_id 순). status_filter 예: [&"quarantined", &"disabled_dependency"] (report_status 값)
func list_records(status_filter: PackedStringArray = PackedStringArray()) -> Array[ModuleRecord]:
	var ordered: Array[ModuleRecord] = _records.duplicate()
	ordered.sort_custom(func(a: ModuleRecord, b: ModuleRecord) -> bool:
		var ra: bool = a.is_registered()
		var rb: bool = b.is_registered()
		if ra != rb:
			return ra
		if ra:
			return a.load_order < b.load_order
		if a.module_id != b.module_id:
			return String(a.module_id) < String(b.module_id)
		return a.root < b.root)
	if status_filter.is_empty():
		return ordered
	var out: Array[ModuleRecord] = []
	for r: ModuleRecord in ordered:
		if status_filter.has(String(r.report_status())):
			out.append(r)
	return out


## registered(또는 active)이고 unavailable이 아님
func is_available(module_id: StringName) -> bool:
	var r: ModuleRecord = get_record(module_id)
	return r != null and (r.state == ModuleRecord.State.REGISTERED or r.state == ModuleRecord.State.ACTIVE)


## 런타임 문제 보고(월드 진입·훅 — phase는 issue 값 그대로). 보고를 다시 만들고 다시 쓴다.
## unavailable 표시까지 하려면 mark_unavailable도 부른다(MODULE_SYSTEM §5.1).
func report_runtime_issue(module_id: StringName, issue: ModuleIssue) -> void:
	var r: ModuleRecord = get_record(module_id)
	if r == null or issue == null:
		_warn("runtime issue for unknown module ignored", {"module_id": String(module_id)})
		return
	r.issues.append(issue)
	r.sort_issues()
	_report = _build_report()
	_write_report()
	report_updated.emit(_report)


## 이번 실행 동안만 unavailable(저장·레지스트리는 그대로 — MODULE_SYSTEM §4.2 I-7). 문제 기록은 report_runtime_issue가 한다.
func mark_unavailable(module_id: StringName, issue: ModuleIssue) -> void:
	var r: ModuleRecord = get_record(module_id)
	if r == null or not r.is_registered():
		_warn("mark_unavailable for a module that is not registered ignored", {"module_id": String(module_id)})
		return
	r.state = ModuleRecord.State.UNAVAILABLE
	_warn("world marked unavailable for this run", {"module_id": String(module_id),
			"code": String(issue.code) if issue != null else ""})


# ------------------------------------------------------------------------------------------------
func _accepts(dir: String) -> bool:
	if _options.module_filter.is_empty():
		return true
	return _options.module_filter.has(dir.trim_suffix("/").get_file())


func _validate_one(pair: Array, vopts: ValidationOptions, validated: Dictionary) -> void:
	var source: ModuleSourcePort = pair[0]
	var dir: String = pair[1]
	var key: String = String(source.get_source_id()) + "|" + dir
	if validated.has(key):
		return
	validated[key] = true
	var rec: ModuleRecord = _validator.validate_module(dir, source, vopts)
	_records.append(rec)


## 개발 런처 필터(§8.1): 필터한 모듈의 필수 의존 모듈을 디렉터리 이름으로 찾아 함께 검증 — 다른 디렉터리는 읽지 않는다.
func _include_dependencies(listed: Array[Array], vopts: ValidationOptions, validated: Dictionary) -> void:
	var guard: int = 0
	var changed: bool = true
	while changed and guard < 64:
		changed = false
		guard += 1
		var wanted: Dictionary = {}
		for rec: ModuleRecord in _records:
			if rec.manifest == null:
				continue
			for dep_id: StringName in rec.manifest.required_dependency_ids():
				wanted[String(dep_id)] = true
		for pair: Array in listed:
			var name: String = String(pair[1]).trim_suffix("/").get_file()
			var key: String = String((pair[0] as ModuleSourcePort).get_source_id()) + "|" + String(pair[1])
			if wanted.has(name) and not validated.has(key):
				_validate_one(pair, vopts, validated)
				changed = true


## ID_DUPLICATE_MODULE(DATA_MODEL §2.3): builtin끼리(또는 external끼리) 겹치면 모두, external이 builtin과 겹치면 external만.
## manifest를 못 읽은 기록도 디렉터리 이름(= ModuleRecord.module_id, MODULE_SYSTEM §5.1)으로 그룹에 넣는다 — builtin은
## MANIFEST_ID_DIR_MISMATCH로 디렉터리 이름 = module_id가 강제되므로 manifest가 깨져도 그 이름은 builtin의 것이다(검토 A-12:
## 안 그러면 같은 이름의 external이 그 월드 자리·진행 저장 키를 넘겨받는다). 이미 격리된 기록에 붙는 코드 하나가 늘 뿐이다.
func _apply_module_id_uniqueness() -> void:
	var groups: Dictionary = {}
	for rec: ModuleRecord in _records:
		if not groups.has(rec.module_id):
			groups[rec.module_id] = []
		(groups[rec.module_id] as Array).append(rec)
	for id: StringName in groups.keys():
		var list: Array = groups[id]
		if list.size() < 2:
			continue
		var builtin_count: int = 0
		for r: ModuleRecord in list:
			if r.trust_level == &"builtin":
				builtin_count += 1
		var external_count: int = list.size() - builtin_count
		for r2: ModuleRecord in list:
			if r2.trust_level == &"builtin":
				if builtin_count >= 2:
					_mark_duplicate(r2, list)
			elif builtin_count >= 1 or external_count >= 2:
				_mark_duplicate(r2, list)


func _mark_duplicate(rec: ModuleRecord, group: Array) -> void:
	var others: PackedStringArray = PackedStringArray()
	for o: ModuleRecord in group:
		if o != rec:
			others.append(o.root)
	var issue := ModuleIssue.error(&"ID_DUPLICATE_MODULE", ModuleValidator.MANIFEST_FILE, "$.module_id",
			"module_id \"%s\" also provided by %s" % [rec.module_id, ", ".join(others)],
			{"module_id": String(rec.module_id), "other_paths": others})
	issue.phase = _phase()
	rec.issues.append(issue)
	rec.state = ModuleRecord.State.QUARANTINED


## module_id → 해석에 넣을 대표 기록(같은 id가 여럿이면 자기 오류 없는 쪽, 다 있으면 먼저 발견된 쪽)
func _representatives() -> Dictionary:
	var reps: Dictionary = {}
	for rec: ModuleRecord in _records:
		var id: StringName = rec.module_id
		if not reps.has(id):
			reps[id] = rec
		else:
			var prev: ModuleRecord = reps[id]
			if prev.has_errors() and not rec.has_errors():
				reps[id] = rec
	return reps


## 번역 카탈로그 → WorldRegistry 순서로 등록하고, 실패하면 그 모듈만 되돌린다(I-3 — 레지스트리에는 해제가 없으므로 마지막에).
func _register_atomically(rec: ModuleRecord, load_order: int, registered: Dictionary, vopts: ValidationOptions) -> bool:
	# 등록 중 앞 모듈이 되돌려졌으면 그 모듈에 기대는 모듈도 올리지 않는다(DEP_FAILED 전파)
	if rec.manifest != null:
		for i: int in range(rec.manifest.dependencies.size()):
			var dep: ModuleDependency = rec.manifest.dependencies[i]
			if not dep.optional and not registered.has(dep.module_id):
				var di := ModuleIssue.error(&"DEP_FAILED", ModuleValidator.MANIFEST_FILE, "$.dependencies[%d]" % i,
						"required dependency \"%s\" is not available (quarantined)" % dep.module_id,
						{"module_id": String(dep.module_id), "status": "quarantined"})
				di.phase = vopts.issue_phase()
				rec.issues.append(di)
				rec.state = ModuleRecord.State.DISABLED_DEPENDENCY
				return false
	if _localization != null:
		var lr: Result = _localization.register_module_catalogs(rec)
		if not lr.ok:
			_fault(rec, "catalog registration rejected after validation passed",
					{"stage": "register_catalogs", "error_code": String(lr.error.code) if lr.error != null else ""})
			return false
	var entry := RegisteredWorld.new()
	entry.module_id = rec.module_id
	entry.manifest = rec.manifest
	entry.world = rec.world
	entry.root = rec.root
	entry.source_id = rec.source_id
	entry.trust_level = rec.trust_level
	entry.load_order = load_order
	for sid: StringName in rec.manifest.stage_list:
		if rec.stages.has(sid):
			entry.stages.append(rec.stages[sid])
	if _worlds != null:
		var wr: Result = _worlds.register(entry)
		if not wr.ok:
			if _localization != null:
				_localization.unregister_source(rec.module_id)
			var ri := ModuleIssue.error(&"ID_DUPLICATE_MODULE", ModuleValidator.MANIFEST_FILE, "$.module_id",
					"registry rejected module \"%s\" (%s)" % [rec.module_id, wr.error.code if wr.error != null else &""],
					{"module_id": String(rec.module_id), "registry_code": String(wr.error.code) if wr.error != null else ""})
			ri.phase = vopts.issue_phase()
			rec.issues.append(ri)
			rec.state = ModuleRecord.State.QUARANTINED
			if _logger != null:
				_logger.error(&"module", "registry rejected a resolved module (Core bug)",
						{"code": &"ID_DUPLICATE_MODULE", "module_id": String(rec.module_id)})
			return false
	rec.load_order = load_order
	rec.state = ModuleRecord.State.REGISTERED
	return true


## 검증을 통과했는데 등록 단계가 거부 — 검증기 빈틈(P1은 G9 로케일 규칙이 P4라 여기서 드러날 수 있다) 또는 Core 버그(N-D09).
func _fault(rec: ModuleRecord, message: String, details: Dictionary) -> void:
	var issue := ModuleIssue.error(&"CORE_VALIDATOR_FAULT", "", "$", message, details)
	issue.phase = _phase()
	rec.issues.append(issue)
	rec.state = ModuleRecord.State.QUARANTINED
	if _logger != null:
		var data: Dictionary = details.duplicate()
		data["code"] = &"CORE_VALIDATOR_FAULT"
		data["module_id"] = String(rec.module_id)
		_logger.error(&"module", message, data)


func _rebuild_index() -> void:
	_by_id.clear()
	for rec: ModuleRecord in _records:
		var id: StringName = rec.module_id
		if not _by_id.has(id) or (rec.is_registered() and not (_by_id[id] as ModuleRecord).is_registered()):
			_by_id[id] = rec


func _build_report() -> ModuleLoadReport:
	var vopts: ValidationOptions = _options.validation if _options.validation != null else ValidationOptions.new()
	var now: int = _clock.unix_now() if _clock != null else 0
	return ModuleLoadReport.from_records(_records, vopts.effective_core_version(), now, _source_info,
			vopts.profile_name(), _options.report_mode, _options.max_report_issues_per_module)


## 쓰기 실패는 로그만(게임 계속 — MODULE_SYSTEM §4.1). 정본의 "최대 1초에 1회로 묶음"은 P1에서 하지 않는다(N-D10).
func _write_report() -> void:
	if _report_sink == null or _report == null:
		return
	var err: Error = _report_sink.write(_report)
	if err != OK:
		_warn("module report write failed", {"error": err})


func _phase() -> StringName:
	var vopts: ValidationOptions = _options.validation if _options.validation != null else ValidationOptions.new()
	return vopts.issue_phase()


static func _error_codes(rec: ModuleRecord) -> PackedStringArray:
	var out := PackedStringArray()
	for i: ModuleIssue in rec.issues:
		if i.is_error() and not out.has(String(i.code)):
			out.append(String(i.code))
	return out


func _warn(message: String, data: Dictionary) -> void:
	if _logger != null:
		_logger.warn(&"module", message, data)
