extends SceneTree
## 모듈 검증 CLI(MODULE_SYSTEM §9 — P4-M). 게임과 **같은** ModuleService·ModuleValidator·DependencyResolver·StageSolutionChecker를
## 조립만 한다(P-1 — 부팅과 다른 것은 ValidationOptions뿐). `--import` 뒤에만 돈다(class_name — A1 G-5). 외부 타임아웃·판정은
## tools/ci/check_modules.sh(M1~M7 — judge_ci.py).
## 사용: godot --headless --path . --script res://tools/module_validator/validate_modules.gd -- [옵션]
##   --all(기본) | --module <dir>(여러 번) · --root <dir>(기본 res://modules) · --source res|raw · --trust builtin|external
##   --profile full|boot(기본 full) · --no-solve · --strict-lexical always|auto|never(기본 always) · --core-version X.Y.Z
##   --format text|json(기본 text) · --out <file> · --warnings-as-errors · --list-codes · (--baseline — P4 미지원, 사용법 오류)
##   --export-schema <dir>(P5-V — MT-165): manifest·world·stage·locale JSON Schema(draft 2020-12) 4파일을 <dir>에 쓰고 종료(검증 없음 —
##     ModuleSchemaExport, 결정적 출력. 저장소 사본 = `--export-schema res://docs/module-system/schema`로 다시 낸 것, 손 편집 0)
## 표식 줄(표준 출력 마지막 줄, 정확히 1회 — §9.3): `MODULE_VALIDATOR RESULT: PASS|FAIL modules=… loaded=… quarantined=… disabled=…
##   errors=… warnings=… stages_solved=… checks=…` 또는 `MODULE_VALIDATOR RESULT: ERROR reason=<code>`.
## 종료 코드(§9.4): 0 PASS · 1 FAIL · 2 사용법 · 3 내부 오류(Core 데이터 못 읽음 · CORE_VALIDATOR_FAULT).

const DEFAULT_ROOT: String = "res://modules"
const VALIDATOR_NAME: String = "boko.module_validator"

var _args: Dictionary = {}


func _initialize() -> void:
	quit(_main())


func _main() -> int:
	var parsed: Variant = _parse_args(OS.get_cmdline_user_args())
	if typeof(parsed) == TYPE_STRING:
		print("validate_modules: %s" % parsed)
		_marker_error("usage")
		return 2
	_args = parsed
	if not String(_args["export_schema"]).is_empty():
		return _export_schema(String(_args["export_schema"]))
	if bool(_args["list_codes"]):
		for line: String in ModuleCodes.list_lines():
			print(line)
		print("MODULE_VALIDATOR RESULT: PASS modules=0 loaded=0 quarantined=0 disabled=0 errors=0 warnings=0 stages_solved=0 checks=%d"
				% ModuleCodes.CODE_COUNT)
		return 0
	# --- Core 데이터(부팅 §6.1과 같은 파일 — 못 읽으면 Core 결함: 검증을 시작하지 않는다, §3.9)
	var core := CoreDataLoader.new()
	var problems := PackedStringArray()
	var blocks := BlockRegistry.new(CoreInfo.core_version())
	var bd: Variant = _read_obj(core, "blocks/blocks.json", problems)
	if bd != null:
		_check(blocks.register_catalog(bd), "blocks", problems)
	blocks.freeze()
	var mechanics := MechanicRegistry.new()
	var md: Variant = _read_obj(core, "mechanics/mechanics.json", problems)
	if md != null:
		_check(mechanics.register_catalog(md), "mechanics", problems)
	mechanics.freeze()
	var asset_keys: AssetKeyTable = null
	var ad: Variant = _read_obj(core, "assets/asset_keys.json", problems)
	if ad != null:
		asset_keys = _check(AssetKeyTable.from_dict(ad), "asset_keys", problems)
	var presets: PresentationPresets = null
	var pd: Variant = _read_obj(core, "presentation/presets.json", problems)
	if pd != null:
		presets = _check(PresentationPresets.from_dict(pd), "presets", problems)
	var rules: ModuleScriptRules = null
	var rd: Variant = _read_obj(core, "modules/module_script_rules.json", problems)
	if rd != null:
		rules = _check(ModuleScriptRules.from_dict(rd), "module_script_rules", problems)
	var cat: Dictionary = CoreCatalogReader.read(core, presets)
	problems.append_array(cat["problems"])
	if not problems.is_empty():
		for p: String in problems:
			print("validate_modules: core data problem: %s" % p)
		_marker_error("core_data_unreadable")
		return 3
	# --- 검증기 조립(부팅 조립 루트와 같은 인수 + FULL 전용 probe·solutions)
	var full: bool = String(_args["profile"]) == "full"
	var capture := EngineErrorCapture.new()
	capture.install()
	var sinks: Array[LogSinkPort] = []
	var logger := BokoLog.new(sinks, BokoLog.Level.ERROR)
	logger.set_engine_error_counter(capture.error_count)
	var probe: GodotModuleProbe = null
	if full:
		probe = GodotModuleProbe.new(rules, logger)   # 로드 전 S-4·씬 의존 닫힘 검사도 같은 규칙 파일(P4-K)
		probe.set_public_scene_dependencies(asset_keys.module_scene_dependency_paths())
	var checker: StageSolutionChecker = null
	if full and not bool(_args["no_solve"]):
		checker = StageSolutionChecker.new(blocks, mechanics, ExecutionLimits.core_defaults(), HeadlessRunner.new(blocks, mechanics))
	var validator := ModuleValidator.new(blocks, mechanics, asset_keys, cat["index"], rules, probe, checker, logger)
	var vopts := ValidationOptions.new()
	vopts.profile = ValidationOptions.Profile.FULL if full else ValidationOptions.Profile.BOOT
	vopts.strict_lexical = _strict_mode(String(_args["strict_lexical"]))
	vopts.is_debug_build = true   # CLI는 언제나 편집기(디버그) 실행 파일로 돈다(§9.1 — --import 뒤) — 부팅 B* 해석을 디버그 빌드와 같게
	vopts.solve = not bool(_args["no_solve"])
	vopts.set_mode = not bool(_args["single"])
	if not String(_args["core_version"]).is_empty():
		vopts.core_version = SemVer.parse(String(_args["core_version"]))
	if full:
		vopts.asset_stats = FileAssetStats.new()
	# --- 출처(--all = 루트 하나, --module = 그 부모 루트 + 디렉터리 이름 필터)
	var sources: Array[ModuleSourcePort] = []
	var roots: PackedStringArray = PackedStringArray()
	var filter := PackedStringArray()
	if bool(_args["single"]):
		for m: String in _args["modules"]:
			var dir: String = m.trim_suffix("/")
			if not roots.has(dir.get_base_dir()):
				roots.append(dir.get_base_dir())
			filter.append(dir.get_file())
	else:
		roots.append(String(_args["root"]).trim_suffix("/"))
	for root: String in roots:
		if not DirAccess.dir_exists_absolute(root):
			print("validate_modules: root not found: %s" % root)
			capture.uninstall()
			_marker_error("root_not_found")
			return 2
		var trust: StringName = StringName(String(_args["trust"])) if not String(_args["trust"]).is_empty() \
				else (&"builtin" if root == DEFAULT_ROOT else &"external")
		var source_id: StringName = &"builtin" if trust == &"builtin" else &"user"
		var src: ResModuleSource = RawDirModuleSource.new(root, source_id, trust) if String(_args["source"]) == "raw" \
				else ResModuleSource.new(root, source_id, trust)
		src.set_script_rules(rules)                                                    # 씬 텍스트 규칙(B*) — P4-K
		src.set_public_scene_dependencies(asset_keys.module_scene_dependency_paths())  # 공개 Core 경로(§2.1)
		sources.append(src)
	var sopts := ModuleServiceOptions.new()
	sopts.validation = vopts
	sopts.module_filter = filter
	sopts.report_mode = &"single" if bool(_args["single"]) else &"set"
	var service := ModuleService.new(sources, validator, WorldRegistry.new(), null, null, logger, null, sopts)
	var report: ModuleLoadReport = service.discover_all()
	capture.uninstall()
	return _emit(service, report, vopts, probe != null, sources)


# ------------------------------------------------------------------------------------------------ 출력
func _emit(service: ModuleService, report: ModuleLoadReport, vopts: ValidationOptions, has_probe: bool,
		sources: Array[ModuleSourcePort]) -> int:
	var records: Array[ModuleRecord] = service.list_records()
	var errors: int = 0
	var warnings: int = 0
	var solved: int = 0
	var fault: bool = false
	var lines := PackedStringArray()
	var width: int = 0
	for r: ModuleRecord in records:
		width = maxi(width, String(r.module_id).length() + 2)
	for r2: ModuleRecord in records:
		var e: int = 0
		var w: int = 0
		for i: ModuleIssue in r2.issues:
			if i.is_error():
				e += 1
			else:
				w += 1
			if i.code == &"CORE_VALIDATOR_FAULT":
				fault = true
		errors += e
		warnings += w
		solved += r2.solved_stages.size()
		var ver: String = str(r2.manifest.module_version) if r2.manifest != null and r2.manifest.module_version != null else "?"
		lines.append("%s %s %s %s errors=%d warnings=%d  stages_solved=%d" % [("[%s]" % r2.module_id).rpad(width),
				String(r2.report_status()).rpad(19), String(r2.trust_level).rpad(8), ver.rpad(7), e, w, r2.solved_stages.size()])
		for i2: ModuleIssue in r2.issues:
			var where: String = i2.file + (":%d" % i2.line if i2.line > 0 else "")
			lines.append("  %s  %s %s %s %s" % ["E" if i2.is_error() else "W", String(i2.code).rpad(34), where.rpad(28),
					i2.json_path.rpad(28), i2.message])
	var text_checks: bool = false
	for s: ModuleSourcePort in sources:
		text_checks = text_checks or vopts.resolves_text_checks(s.get_trust_level())
	var checks: int = ModuleCodes.count_checks(vopts.is_full(), text_checks, vopts.solve and vopts.is_full(), has_probe,
			vopts.asset_stats != null)
	var doc: Dictionary = report.to_dict()
	doc["generated_at"] = int(Time.get_unix_time_from_system())
	doc["validator"] = {"name": VALIDATOR_NAME, "version": CoreInfo.CORE_VERSION}
	var json_text: String = JSON.stringify(doc, "  ", false)
	var out_path: String = String(_args["out"])
	if not out_path.is_empty():
		var f: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
		if f == null:
			print("validate_modules: cannot write %s" % out_path)
			_marker_error("report_write_failed")
			return 3
		f.store_string(json_text + "\n")
		f.close()
	var roots := PackedStringArray()
	for s2: ModuleSourcePort in sources:
		roots.append(s2.get_root())
	if String(_args["format"]) == "json" and out_path.is_empty():
		print(json_text)
	else:
		print("BoKo module validator (Core %s, profile=%s, mode=%s, root=%s, strict_lexical=%s)" % [CoreInfo.CORE_VERSION,
				vopts.profile_name(), report.mode, ",".join(roots), String(_args["strict_lexical"])])
		for l: String in lines:
			print(l)
	var counts: String = "modules=%d loaded=%d quarantined=%d disabled=%d errors=%d warnings=%d stages_solved=%d checks=%d" % [
			report.module_count(), report.count_status(&"loaded"), report.count_status(&"quarantined"),
			report.count_status(&"disabled_dependency"), errors, warnings, solved, checks]
	if fault:
		print("MODULE_VALIDATOR RESULT: ERROR reason=core_validator_fault %s" % counts)
		return 3
	var failed: bool = errors > 0 or (bool(_args["warnings_as_errors"]) and warnings > 0)
	print("MODULE_VALIDATOR RESULT: %s %s" % ["FAIL" if failed else "PASS", counts])
	return 1 if failed else 0


## --export-schema: Core 데이터를 읽지 않는다(스키마 = 코드의 규칙 상수만 — ModuleSchemaExport 머리). 표식 줄 = PASS(모듈 0) 또는 ERROR
func _export_schema(dir: String) -> int:
	var problems := PackedStringArray()
	var written: PackedStringArray = ModuleSchemaExport.write_all(dir, problems)
	if written.is_empty():
		for p: String in problems:
			print("validate_modules: %s" % p)
		_marker_error("schema_write_failed")
		return 3
	for w: String in written:
		print("SCHEMA_EXPORT wrote %s" % w)
	print("MODULE_VALIDATOR RESULT: PASS modules=0 loaded=0 quarantined=0 disabled=0 errors=0 warnings=0 stages_solved=0 checks=0")
	return 0


func _marker_error(reason: String) -> void:
	print("MODULE_VALIDATOR RESULT: ERROR reason=%s" % reason)


# ------------------------------------------------------------------------------------------------ 인수
## 성공 = Dictionary, 사용법 오류 = 설명 문자열
func _parse_args(argv: PackedStringArray) -> Variant:
	var a: Dictionary = {"single": false, "modules": PackedStringArray(), "root": DEFAULT_ROOT, "source": "res", "trust": "",
			"profile": "full", "no_solve": false, "strict_lexical": "always", "core_version": "", "format": "text", "out": "",
			"warnings_as_errors": false, "list_codes": false, "export_schema": ""}
	var i: int = 0
	var saw_all: bool = false
	while i < argv.size():
		var k: String = argv[i]
		var needs_value: bool = ["--module", "--root", "--source", "--trust", "--profile", "--strict-lexical", "--core-version",
				"--format", "--out", "--baseline", "--export-schema"].has(k)
		if needs_value and i + 1 >= argv.size():
			return "missing value for %s" % k
		var v: String = argv[i + 1] if needs_value else ""
		match k:
			"--all":
				saw_all = true
			"--module":
				a["single"] = true
				var mods: PackedStringArray = a["modules"]
				mods.append(v)
				a["modules"] = mods   # PackedStringArray는 값 타입 — 다시 넣는다
			"--root":
				a["root"] = v
			"--source":
				if not ["res", "raw"].has(v):
					return "--source must be res|raw"
				a["source"] = v
			"--trust":
				if not ["builtin", "external"].has(v):
					return "--trust must be builtin|external"
				a["trust"] = v
			"--profile":
				if not ["full", "boot"].has(v):
					return "--profile must be full|boot"
				a["profile"] = v
			"--no-solve":
				a["no_solve"] = true
			"--strict-lexical":
				if not ["always", "auto", "never"].has(v):
					return "--strict-lexical must be always|auto|never"
				a["strict_lexical"] = v
			"--core-version":
				if SemVer.parse(v) == null:
					return "--core-version must be X.Y.Z"
				a["core_version"] = v
			"--format":
				if not ["text", "json"].has(v):
					return "--format must be text|json"
				a["format"] = v
			"--out":
				a["out"] = v
			"--warnings-as-errors":
				a["warnings_as_errors"] = true
			"--list-codes":
				a["list_codes"] = true
			"--export-schema":
				if v.is_empty() or v.begins_with("--"):
					return "--export-schema needs a directory"
				a["export_schema"] = v
			"--baseline":
				return "--baseline is not supported yet (stage_list baseline comparison is not in the report format — P4-M N-M08)"
			_:
				return "unknown option %s" % k
		i += 2 if needs_value else 1
	if saw_all and bool(a["single"]):
		return "--all and --module cannot be combined"
	if bool(a["single"]) and (a["modules"] as PackedStringArray).is_empty():
		return "--module needs a directory"
	return a


static func _strict_mode(v: String) -> ValidationOptions.StrictMode:
	match v:
		"auto":
			return ValidationOptions.StrictMode.AUTO
		"never":
			return ValidationOptions.StrictMode.NEVER
	return ValidationOptions.StrictMode.ALWAYS


# ------------------------------------------------------------------------------------------------ Core 데이터
static func _read_obj(core: CoreDataLoader, rel: String, problems: PackedStringArray) -> Variant:
	var rr: TextReadResult = core.read_core_data(rel)
	if rr.status != &"ok":
		problems.append("%s: %s" % [rel, rr.status])
		return null
	var j := JSON.new()
	if j.parse(rr.text) != OK or typeof(j.data) != TYPE_DICTIONARY:
		problems.append("%s: not a JSON object" % rel)
		return null
	return j.data


## Result → 성공 값(실패면 문제를 적고 null)
static func _check(r: Result, what: String, problems: PackedStringArray) -> Variant:
	if not r.ok:
		problems.append("%s: %s" % [what, r.error.message if r.error != null else "invalid core data"])
		return null
	return r.value
