extends RefCounted
## [P4-T 시험 도우미 — tests 전용, class_name 없음(쓰는 쪽은 preload)] MODULE_SYSTEM §12.3 B~F군 오류 표 시험의 **표 구동기**.
## 기준 견본 = `manifest_cases/sky_garden_min`(docs 예제 sky_garden에서 이름만 바꾼 최소 정상 모듈 — 스테이지 2·허브 씬·썸네일·ko/en,
## 다른 모듈 대상 잠금 없음, 선택 필드 trust_level 없음). 사례 하나 = 기준을 InMemoryModuleSource에 복사(ModuleFixturePatcher.load_base)
## + 패치(§12.2 패치 표 — RFC 6902 add/remove/replace·raw_text는 ModuleFixturePatcher 그대로) + 이 도우미의 보충 op 두 개:
##   {op: "delete", file}                 — 파일 부재(§12.2 resources_missing "패치로 못 만드는 부재"를 메모리 사본에서 지운다)
##   {op: "text_replace", file, find, replace} — 원본 텍스트 한 곳만 바꾸기(줄 번호가 뜻을 갖는 어휘 사례: 쉼표 빠짐·중복 키)
## 그다음 제품 ModuleValidator(runner "validate" — 모듈 하나) 또는 제품 ModuleService.discover_all(runner "boot" — 여러 모듈·
## 의존성·module_id 중복)을 돌리고 기대를 대조한다(§12.1 판정: 문제는 (코드·파일·json_path…) **부분 집합**, 상태는 언제나 정확히).
## 표 파일 꼴: {"table", "cases": [사례…]}. 사례 키 —
##   case_id(MT-0xx) · label · runner("validate" 기본 | "boot") · options{profile full(validate 기본)|boot(boot 기본), core_version,
##   debug(기본 true), solve·inspect_scenes·probe_scripts(기본 false — F1~F3는 이 표의 대상이 아니다), future_mechanic} ·
##   sources[{name, trust}](기본 [builtin]) · 모듈 하나면 사례 자체가, 여럿이면 modules[]가 모듈 명세:
##     {id(기본 sky_garden_min — 다르면 모든 텍스트의 sky_garden_min을 id로 바꾼다), dir(기본 id), source, file(op 기본 파일), patch[],
##      inspect_scenes{rel: 씬 검사 결과 — ModuleSourcePort.inspect_scene 대역}, probe_scenes{rel: ModuleProbePort.probe_scene 대역}}
##   expect — validate: {status, issues[{code, file, json_path, line, severity, message_contains, details}], warnings, errors, exact}
##            boot: {modules{"<dir>" 또는 "<source>:<dir>": 위와 같은 꼴}, order[module_id…]} · repeat(같은 입력 N번 — 결과 동일)
##   **pending**: "검증기 대기"(브리프 — 제품 검증기가 아직 정본 기대 코드를 내지 않는 사례). 견본은 만들고 검증기도 돌리지만 기대 대조를
##   실패로 세지 않고 `MT_TABLE … PENDING` 줄과 요약 줄의 pending 수로 남긴다. P4-M 병합 뒤 Queen이 표에서 이 키를 지운다.
##   pending 사례가 이미 기대대로 나오면 `PENDING_NOW_MATCHES` 줄(표시를 지울 때가 됐다는 신호).
## Mock: InMemoryModuleSource(파일 → 사전), FakeModuleProbe(씬 로드 결과 주입). 실물: 제품 ModuleValidator·ModuleService·
##   DependencyResolver·WorldRegistry·Core 데이터(blocks·mechanics·asset_keys·module_script_rules — CoreDataLoader로 실제 파일).

const Support := preload("res://tests/unit/application/game/flow_test_support.gd")
const BASE_DIR: String = "res://tests/fixtures/modules/manifest_cases/sky_garden_min"
const BASE_ROOT: String = "res://tests/fixtures/modules/manifest_cases"
const BASE_ID: String = "sky_garden_min"
const FUTURE_MECHANIC_ID: String = "fixture_future_gem"
## 기준 허브 씬(scenes/hub.tscn)의 실제 노드 — FakeModuleProbe 기본 결과(F1이 켜져도 기준은 통과하게)
const BASE_HUB_NODES: Array = [[".", "Node3D"], ["Ground", "MeshInstance3D"], ["PlayerSpawn", "Marker3D"],
		["NpcPoppy", "Marker3D"], ["MissionBoard", "Marker3D"]]
const BASE_HUB_ROOT_NAME: String = "SkyGardenHub"

static var _core: Dictionary = {}


# ------------------------------------------------------------------------------------------------
## first..last(같은 접두·3자리) — tools/ci/check_required_tests.py expand()와 같은 펼침
static func id_range(prefix: String, first: int, last: int) -> PackedStringArray:
	var out := PackedStringArray()
	for n: int in range(first, last + 1):
		out.append("%s%03d" % [prefix, n])
	return out


## 표 하나를 돌린다. ids = 이 표가 덮어야 하는 계획 ID(시험 함수의 범위 태그와 같게). 반환:
## {"failures": PackedStringArray, "pending": PackedStringArray, "cases": int, "matched": int, "pending_now_matching": int}
static func run_table(path: String, ids: PackedStringArray) -> Dictionary:
	var out: Dictionary = {"failures": PackedStringArray(), "pending": PackedStringArray(), "cases": 0, "matched": 0,
			"pending_now_matching": 0}
	var failures: PackedStringArray = out["failures"]
	var pending: PackedStringArray = out["pending"]
	var table: Dictionary = _read_json_file(path)
	var name_: String = str(table.get("table", path.get_file()))
	if table.is_empty() or typeof(table.get("cases", null)) != TYPE_ARRAY:
		failures.append("%s: not a case table" % path)
		return out
	# 0. 기준 견본은 정상이어야 한다(모든 사례가 "한 곳만 바꾼 것"이라는 전제) — 메모리 사본·실제 파일(ResModuleSource) 둘 다
	failures.append_array(check_base())
	# 1. 표가 범위의 ID를 빠짐없이, 범위 밖 ID 없이 덮는가
	var cases: Array = table["cases"]
	var seen: Dictionary = {}
	for c: Variant in cases:
		var cid: String = str((c as Dictionary).get("case_id", "")) if typeof(c) == TYPE_DICTIONARY else ""
		if not ids.has(cid):
			failures.append("%s: case_id \"%s\" is outside %s..%s" % [name_, cid, ids[0], ids[ids.size() - 1]])
		seen[cid] = true
	for id: String in ids:
		if not seen.has(id):
			failures.append("%s: no case for %s" % [name_, id])
	# 2. 사례마다
	for c2: Variant in cases:
		if typeof(c2) != TYPE_DICTIONARY:
			continue
		var case: Dictionary = c2
		out["cases"] = int(out["cases"]) + 1
		var tag: String = "%s[%s]" % [case.get("case_id", "?"), case.get("label", "")]
		var res: Dictionary = run_case(case)
		var problems: PackedStringArray = res["problems"]
		if str(res["error"]) != "":
			failures.append("%s %s: fixture error — %s" % [name_, tag, res["error"]])   # 대기 사례도 견본은 만들어져야 한다
			continue
		if case.has("pending"):
			var line: String = "MT_TABLE %s case=%s PENDING(%s) expected=%s actual=%s" % [name_, tag, case["pending"],
					_describe_expect(case.get("expect", {})), res["actual"]]
			pending.append(line)
			print(line)
			if problems.is_empty():
				out["pending_now_matching"] = int(out["pending_now_matching"]) + 1
				print("MT_TABLE %s case=%s PENDING_NOW_MATCHES — remove the pending mark" % [name_, tag])
			continue
		if problems.is_empty():
			out["matched"] = int(out["matched"]) + 1
		else:
			for p: String in problems:
				failures.append("%s %s: %s | actual=%s" % [name_, tag, p, res["actual"]])
	print("MT_TABLE_SUMMARY table=%s ids=%d cases=%d matched=%d pending=%d pending_now_matching=%d failures=%d" % [name_,
			ids.size(), out["cases"], out["matched"], pending.size(), out["pending_now_matching"], failures.size()])
	return out


## 기준 견본(수정 없음)을 FULL로 검증 — 문제 0이어야 한다. 메모리 사본(표가 쓰는 경로)과 실제 파일(제품 ResModuleSource) 둘 다.
static func check_base() -> PackedStringArray:
	var out := PackedStringArray()
	var mem: InMemoryModuleSource = ModuleFixturePatcher.load_base(BASE_DIR)
	var opts: ValidationOptions = build_options({}, "full")
	var probe := FakeModuleProbe.new()
	_seed_probe(probe, mem, BASE_ID)
	var rec_mem: ModuleRecord = make_validator({}, probe).validate_module(mem.path_of(BASE_ID, ""), mem, opts)
	var rec_res: ModuleRecord = make_validator({}, probe).validate_module(BASE_ROOT.path_join(BASE_ID),
			ResModuleSource.new(BASE_ROOT), opts)
	for pair: Array in [["memory", rec_mem], ["res", rec_res]]:
		var rec: ModuleRecord = pair[1]
		if not rec.issues.is_empty() or rec.report_status() != &"loaded":
			out.append("base %s (%s): expected loaded with 0 issues, got %s %s" % [BASE_ID, pair[0], rec.report_status(),
					describe_issues(rec.issues)])
	return out


## 사례 하나 → {"error": String(견본을 못 만듦), "problems": PackedStringArray(기대와 다른 점), "actual": String(요약)}
static func run_case(case: Dictionary) -> Dictionary:
	var runner: String = str(case.get("runner", "validate"))
	var repeat: int = int(case.get("repeat", 1))
	var first_sig: String = ""
	var last: Dictionary = {}
	for i: int in range(maxi(repeat, 1)):
		last = _run_once(case, runner)
		if str(last["error"]) != "":
			return last
		if i == 0:
			first_sig = str(last["actual"])
		elif str(last["actual"]) != first_sig:
			(last["problems"] as PackedStringArray).append("run %d differs from run 1: %s vs %s" % [i + 1, last["actual"], first_sig])
	return last


static func _run_once(case: Dictionary, runner: String) -> Dictionary:
	var res: Dictionary = {"error": "", "problems": PackedStringArray(), "actual": ""}
	var built: Dictionary = build_sources(case)
	if str(built["error"]) != "":
		res["error"] = built["error"]
		return res
	var probe: FakeModuleProbe = built["probe"]
	var expect: Dictionary = case.get("expect", {})
	var problems: PackedStringArray = res["problems"]
	if runner == "validate":
		var spec: Dictionary = (built["modules"] as Array)[0]
		var src: InMemoryModuleSource = spec["source"]
		var rec: ModuleRecord = make_validator(case.get("options", {}), probe).validate_module(
				src.path_of(str(spec["dir"]), ""), src, build_options(case, "full"))
		res["actual"] = "%s %s" % [rec.report_status(), describe_issues(rec.issues)]
		problems.append_array(match_record(rec, expect, ""))
		return res
	if runner != "boot":
		res["error"] = "unknown runner \"%s\"" % runner
		return res
	var typed: Array[ModuleSourcePort] = []
	for s: InMemoryModuleSource in built["sources"]:
		typed.append(s)
	var log_: BokoLog = Support.tracked_logger()
	var sopts := ModuleServiceOptions.new()
	sopts.validation = build_options(case, "boot")
	var service := ModuleService.new(typed, make_validator(case.get("options", {}), probe, log_), WorldRegistry.new(), null, null,
			log_, null, sopts)
	service.discover_all()
	var records: Array[ModuleRecord] = service.list_records()
	var order := PackedStringArray()
	var parts := PackedStringArray()
	for r: ModuleRecord in records:
		if r.is_registered():
			order.append(String(r.module_id))
		parts.append("%s:%s=%s %s" % [r.source_id, r.dir_name, r.report_status(), describe_issues(r.issues)])
	res["actual"] = "order=%s %s" % [str(order), " | ".join(parts)]
	var want_mods: Dictionary = expect.get("modules", {})
	for key: Variant in want_mods.keys():
		var rec2: ModuleRecord = _find_record(records, str(key))
		if rec2 == null:
			problems.append("no record for %s" % key)
			continue
		problems.append_array(match_record(rec2, want_mods[key], str(key) + ": "))
	if expect.has("order"):
		var want_order := PackedStringArray()
		for m: Variant in (expect["order"] as Array):
			want_order.append(str(m))
		if order != want_order:
			problems.append("registration order %s, expected %s" % [str(order), str(want_order)])
	return res


static func _find_record(records: Array[ModuleRecord], key: String) -> ModuleRecord:
	var source: String = ""
	var dir: String = key
	if key.contains(":"):
		source = key.get_slice(":", 0)
		dir = key.get_slice(":", 1)
	var found: ModuleRecord = null
	for r: ModuleRecord in records:
		if r.dir_name == dir and (source == "" or String(r.source_id) == source):
			if found != null:
				return null   # 모호한 열쇠 — 표가 "<source>:<dir>"로 적어야 한다
			found = r
	return found


# ------------------------------------------------------------------------------------------------
## 사례의 출처·모듈을 메모리에 만든다 → {"error", "sources": Array, "modules": Array[{source, dir}], "probe": FakeModuleProbe}
static func build_sources(case: Dictionary) -> Dictionary:
	var out: Dictionary = {"error": "", "sources": [], "modules": [], "probe": FakeModuleProbe.new()}
	var by_name: Dictionary = {}
	var specs: Array = case.get("sources", [{"name": "builtin", "trust": "builtin"}])
	for s: Variant in specs:
		var sd: Dictionary = s
		var name_: String = str(sd.get("name", "builtin"))
		var src := InMemoryModuleSource.new(StringName(name_), StringName(str(sd.get("trust", "builtin"))), "mem://" + name_)
		by_name[name_] = src
		(out["sources"] as Array).append(src)
	var first_source: String = str((specs[0] as Dictionary).get("name", "builtin"))
	var modules: Array = case.get("modules", [case])
	for m: Variant in modules:
		var md: Dictionary = m
		var src_name: String = str(md.get("source", first_source))
		if not by_name.has(src_name):
			out["error"] = "unknown source \"%s\"" % src_name
			return out
		var src2: InMemoryModuleSource = by_name[src_name]
		var id: String = str(md.get("id", BASE_ID))
		var dir: String = str(md.get("dir", id))
		ModuleFixturePatcher.load_base(BASE_DIR, dir, src2)
		if id != BASE_ID:
			_rename(src2, dir, id)
		var err: String = _apply_ops(src2, dir, md.get("patch", []), str(md.get("file", "")))
		if err != "":
			out["error"] = "%s/%s: %s" % [src_name, dir, err]
			return out
		_seed_probe(out["probe"], src2, dir)
		var ins: Dictionary = md.get("inspect_scenes", {})
		for rel: Variant in ins.keys():
			src2.scene_inspections[src2.path_of(dir, str(rel))] = _inspection(ins[rel], src2, dir)
		var pr: Dictionary = md.get("probe_scenes", {})
		for rel2: Variant in pr.keys():
			(out["probe"] as FakeModuleProbe).scenes[src2.path_of(dir, str(rel2))] = _inspection(pr[rel2], src2, dir)
		(out["modules"] as Array).append({"source": src2, "dir": dir})
	return out


## 모든 텍스트 파일의 sky_garden_min → id (의존성 사례의 mod_a·mod_b… — 같은 기준에서 다른 module_id 모듈을 만든다)
static func _rename(src: InMemoryModuleSource, dir: String, id: String) -> void:
	var prefix: String = src.path_of(dir, "")
	for p: Variant in src.files.keys():
		if str(p).begins_with(prefix):
			src.files[p] = str(src.files[p]).replace(BASE_ID, id)


static func _apply_ops(src: InMemoryModuleSource, dir: String, ops: Array, default_file: String) -> String:
	for i: int in range(ops.size()):
		if typeof(ops[i]) != TYPE_DICTIONARY:
			return "patch[%d] is not an object" % i
		var op: Dictionary = (ops[i] as Dictionary).duplicate(true)
		if not op.has("file"):
			op["file"] = default_file
		var file: String = str(op["file"])
		var path: String = src.path_of(dir, file)
		match str(op.get("op", "")):
			"delete":
				if not src.files.has(path) and not src.resources.has(path):
					return "patch[%d] delete: %s is not in the fixture" % [i, file]
				src.remove(dir, file)
			"text_replace":
				if not src.files.has(path):
					return "patch[%d] text_replace: %s is not in the fixture" % [i, file]
				var text: String = src.files[path]
				var find: String = str(op.get("find", ""))
				if find.is_empty() or text.count(find) != 1:
					return "patch[%d] text_replace: \"%s\" occurs %d times in %s (need exactly 1)" % [i, find.c_escape(),
							text.count(find) if not find.is_empty() else 0, file]
				src.files[path] = text.replace(find, str(op.get("replace", "")))
			_:
				var r: Result = ModuleFixturePatcher.apply(src, dir, [op])
				if not r.ok:
					return "patch[%d] %s: %s %s" % [i, op.get("op", ""), r.error.message, str(r.error.args)]
	return ""


## 씬 검사 결과 대역: {"ok", "nodes": [[경로, 타입]…], "root_name", "dependencies": [모듈 상대 경로…]}
static func _inspection(v: Variant, src: InMemoryModuleSource, dir: String) -> SceneInspection:
	var d: Dictionary = v if typeof(v) == TYPE_DICTIONARY else {}
	var s := SceneInspection.new()
	s.ok = bool(d.get("ok", true))
	var root_name: String = str(d.get("root_name", BASE_HUB_ROOT_NAME))
	for n: Variant in d.get("nodes", []):
		var pair: Array = n
		var p: String = str(pair[0])
		s.node_paths.append(p)
		s.node_names.append(root_name if p == "." else p.get_file())
		s.node_types.append(str(pair[1]))
	for dep: Variant in d.get("dependencies", []):
		var full: String = src.path_of(dir, str(dep))
		s.dependencies.append(full)
		s.dependency_refs.append({"uid": "", "path": full, "resolved": full})
	return s


## FakeModuleProbe 기본: 그 모듈의 허브 씬 = 기준의 실제 노드(F1이 켜져도 정상 모듈은 통과)
static func _seed_probe(probe: FakeModuleProbe, src: InMemoryModuleSource, dir: String) -> void:
	probe.scenes[src.path_of(dir, "scenes/hub.tscn")] = _inspection({"nodes": BASE_HUB_NODES}, src, dir)


# ------------------------------------------------------------------------------------------------
## 제품 ModuleValidator — Core 레지스트리는 실제 Core 데이터(CoreDataLoader). options.future_mechanic = 시험용 메커닉 하나를 더한
## MechanicRegistry(MT-064 — since_core 0.2.0인 가짜 엔티티 fixture_future_gem, 원본 gem 정의 복사).
static func make_validator(options: Dictionary, probe: ModuleProbePort, logger: BokoLog = null) -> ModuleValidator:
	var core: Dictionary = _core_parts()
	var mechanics: MechanicRegistry = core["mechanics"]
	if bool(options.get("future_mechanic", false)):
		mechanics = _future_mechanics()
	var log_: BokoLog = logger if logger != null else Support.tracked_logger()
	return ModuleValidator.new(core["blocks"], mechanics, core["asset_keys"], null, core["script_rules"], probe, null, log_)


static func build_options(case: Dictionary, default_profile: String) -> ValidationOptions:
	var od: Dictionary = case.get("options", {})
	var o := ValidationOptions.new()
	o.profile = ValidationOptions.Profile.FULL if str(od.get("profile", default_profile)) == "full" \
			else ValidationOptions.Profile.BOOT
	o.is_debug_build = bool(od.get("debug", true))
	if od.has("core_version"):
		o.core_version = SemVer.parse(str(od["core_version"]))
	o.solve = bool(od.get("solve", false))
	o.inspect_scenes = bool(od.get("inspect_scenes", false))
	o.probe_scripts = bool(od.get("probe_scripts", false))
	return o


static func _core_parts() -> Dictionary:
	if not _core.is_empty():
		return _core
	var loader := CoreDataLoader.new()
	var blocks := BlockRegistry.new(CoreInfo.core_version())
	blocks.register_catalog(_core_json(loader, "blocks/blocks.json"))
	blocks.freeze()
	var mechanics := MechanicRegistry.new()
	mechanics.register_catalog(_core_json(loader, "mechanics/mechanics.json"))
	mechanics.freeze()
	var keys: Result = AssetKeyTable.from_dict(_core_json(loader, "assets/asset_keys.json"))
	var rules: Result = ModuleScriptRules.from_dict(_core_json(loader, "modules/module_script_rules.json"))
	_core = {"blocks": blocks, "mechanics": mechanics, "asset_keys": keys.value if keys.ok else null,
			"script_rules": rules.value if rules.ok else null}
	return _core


static func _future_mechanics() -> MechanicRegistry:
	var loader := CoreDataLoader.new()
	var catalog: Dictionary = _core_json(loader, "mechanics/mechanics.json")
	var reg := MechanicRegistry.new()
	reg.register_catalog(catalog)
	for e: Variant in catalog.get("entities", []):
		var ed: Dictionary = e
		if str(ed.get("mechanic_id", "")) == "gem":
			var fd: Dictionary = ed.duplicate(true)
			fd["mechanic_id"] = FUTURE_MECHANIC_ID
			fd["since_core"] = "0.2.0"
			var def: Result = MechanicDefinition.from_dict(fd)
			if def.ok:
				reg.register(def.value)
	reg.freeze()
	return reg


static func _core_json(loader: CoreDataLoader, rel: String) -> Dictionary:
	var r: TextReadResult = loader.read_core_data(rel)
	if r.status != &"ok":
		return {}
	var j := JSON.new()
	if j.parse(r.text) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return {}
	return j.data


static func _read_json_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK or typeof(j.data) != TYPE_DICTIONARY:
		return {}
	return j.data


# ------------------------------------------------------------------------------------------------
## 기대 대조(§12.1): status 정확히 · issues 부분 집합(적힌 키만 비교) · warnings·errors 개수(적혔을 때) · exact(실제 문제가 모두 기대 안)
static func match_record(rec: ModuleRecord, expect: Dictionary, prefix: String) -> PackedStringArray:
	var out := PackedStringArray()
	if expect.has("status") and String(rec.report_status()) != str(expect["status"]):
		out.append("%sstatus %s, expected %s" % [prefix, rec.report_status(), expect["status"]])
	var wants: Array = expect.get("issues", [])
	for w: Variant in wants:
		if not _has_issue(rec.issues, w):
			out.append("%smissing issue %s" % [prefix, JSON.stringify(w)])
	var n_err: int = 0
	var n_warn: int = 0
	for i: ModuleIssue in rec.issues:
		if i.is_error():
			n_err += 1
		else:
			n_warn += 1
	if expect.has("errors") and n_err != int(expect["errors"]):
		out.append("%s%d errors, expected %d" % [prefix, n_err, int(expect["errors"])])
	if expect.has("warnings") and n_warn != int(expect["warnings"]):
		out.append("%s%d warnings, expected %d" % [prefix, n_warn, int(expect["warnings"])])
	if bool(expect.get("exact", false)):
		for i2: ModuleIssue in rec.issues:
			var hit: bool = false
			for w2: Variant in wants:
				if _issue_matches(i2, w2):
					hit = true
					break
			if not hit:
				out.append("%sunexpected issue %s %s %s (exact)" % [prefix, i2.code, i2.file, i2.json_path])
	return out


static func _has_issue(issues: Array[ModuleIssue], want: Variant) -> bool:
	for i: ModuleIssue in issues:
		if _issue_matches(i, want):
			return true
	return false


static func _issue_matches(i: ModuleIssue, want: Variant) -> bool:
	if typeof(want) != TYPE_DICTIONARY:
		return false
	var w: Dictionary = want
	if w.has("code") and String(i.code) != str(w["code"]):
		return false
	if w.has("file") and i.file != str(w["file"]):
		return false
	if w.has("json_path") and i.json_path != str(w["json_path"]):
		return false
	if w.has("line") and i.line != int(w["line"]):
		return false
	if w.has("severity") and String(i.severity) != str(w["severity"]):
		return false
	if w.has("message_contains") and not i.message.contains(str(w["message_contains"])):
		return false
	var wd: Dictionary = w.get("details", {})
	for k: Variant in wd.keys():
		if not i.details.has(k) or not _same_value(i.details[k], wd[k]):
			return false
	return true


## JSON 숫자는 Godot에서 float(5.0) — 정수 값과 같게 본다. 그 밖은 글자로 비교
static func _same_value(actual: Variant, want: Variant) -> bool:
	var nums: Array[int] = [TYPE_INT, TYPE_FLOAT]
	if nums.has(typeof(actual)) and nums.has(typeof(want)):
		return is_equal_approx(float(actual), float(want))
	return str(actual) == str(want)


static func describe_issues(issues: Array[ModuleIssue]) -> String:
	var parts := PackedStringArray()
	for i: ModuleIssue in issues:
		var s: String = "%s%s %s %s" % ["" if i.is_error() else "W:", i.code, i.file, i.json_path]
		if i.line > 0:
			s += " L%d" % i.line
		parts.append(s)
	return "[" + ", ".join(parts) + "]"


static func _describe_expect(expect: Dictionary) -> String:
	if expect.has("modules"):
		var parts := PackedStringArray()
		var mods: Dictionary = expect["modules"]
		for k: Variant in mods.keys():
			parts.append("%s=%s" % [k, _describe_expect(mods[k])])
		return "{" + "; ".join(parts) + "}"
	var codes := PackedStringArray()
	for w: Variant in expect.get("issues", []):
		if typeof(w) == TYPE_DICTIONARY:
			codes.append("%s %s %s" % [(w as Dictionary).get("code", "?"), (w as Dictionary).get("file", ""),
					(w as Dictionary).get("json_path", "")])
	return "%s [%s]" % [expect.get("status", "?"), ", ".join(codes)]
