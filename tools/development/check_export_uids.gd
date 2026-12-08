extends Node
## U-MS-18 실측 점검(MODULE_SYSTEM §14.1 U-MS-18 · §3.6.2 ① · TEST_PLAN MT-191 대조 견본 uid_ok — P4-I2): **내보낸 릴리스 빌드(PCK) 안에서**
## `ResourceUID`가 모듈 파일 uid를 아는지, 그 uid로 모듈 씬 의존을 푸는 부팅 ①(ResModuleSource.inspect_scene — B 단계, 로드 없음)이 오탐하지
## 않는지, 그리고 실제 릴리스 부팅(main.tscn · App.boot · 셸 프로필 release)이 W1 모듈을 격리하지 않는지 본다.
## 내보낸 빌드에는 tools/**가 들어가지 않으므로 이 스크립트는 **빌드 밖 파일**로 붙는다: 실행 파일 옆 override.cfg의 `[autoload]`가 이 파일의
## 절대 경로를 가리킨다(실행 셸 tools/development/check_export_uids.sh가 쓴다 — 공식 릴리스 템플릿은 --script·명령줄 씬 경로를 거부, P2-C N-C03).
## 시작 씬은 게임 그대로(main.tscn) — 진짜 릴리스 부팅이 이 점검과 함께 돈다.
## 설정(같은 override.cfg의 `[boko_uid_check]` 절 — 명령줄 인수를 읽지 않는다: 계층 규칙 R-16은 SceneTree 진입 도구만 OS 인수를 허용하고, 이 점검은
##   릴리스 템플릿에서 SceneTree 진입(--script)을 쓸 수 없다): list = 셸이 원본 트리에서 모은 uid 목록 JSON 절대 경로 · out = 결과 JSON 절대 경로 ·
##   boot_wait_s(기본 60)
##   목록 형식: {"entries": [{"set", "uid", "path", "source"(uid_file|import|header|ext_resource)}], "files": [{"set", "path"}],
##              "scenes": [{"set", "path", "source_root"}], "modules": [{"set", "module_id"}]}
## 판정(줄 `EXPORT_UID_CHECK RESULT: PASS|FAIL resolved=<a>/<b> …`): 모든 uid가 has_id ∧ get_id_path == 원본 경로 · 씬마다 inspect_scene의
##   B 단계 문제 0 · (부팅) 목록의 모듈이 등록됨(격리·사용 불가 아님). 목록에 있는데 PCK에 없는 파일·uid는 그대로 적는다(숨기지 않음).
## 이 파일은 개발 도구다(제품 코드 아님 — tools/**, 내보내기 제외). 하드코딩 모듈 ID 없음(목록이 준다).

const RULES_PATH: String = "res://core/data/modules/module_script_rules.json"
const SETTINGS: String = "boko_uid_check/"
const DEFAULT_BOOT_WAIT_S: float = 60.0

var _args: Dictionary = {}
var _report: Dictionary = {}
var _boot_deadline_msec: int = 0
var _waiting_boot: bool = false
var _done: bool = false


func _ready() -> void:
	for k: String in ["list", "out", "boot_wait_s"]:
		if ProjectSettings.has_setting(SETTINGS + k):
			_args[k] = ProjectSettings.get_setting(SETTINGS + k)
	var list_path := String(_args.get("list", ""))
	if list_path.is_empty() or not FileAccess.file_exists(list_path):
		_finish_now("FAIL", "uid_list_missing")
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(list_path))
	if not (parsed is Dictionary):
		_finish_now("FAIL", "uid_list_unreadable")
		return
	var spec: Dictionary = parsed
	_report = {"format": "boko.export_uid_check", "engine": Engine.get_version_info()["string"],
			"uids": check_uids(spec.get("entries", []) as Array), "files": check_files(spec.get("files", []) as Array),
			"scenes": check_scenes(spec.get("scenes", []) as Array)}
	_report["modules_expected"] = spec.get("modules", [])
	_boot_deadline_msec = Time.get_ticks_msec() + int(float(_args.get("boot_wait_s", DEFAULT_BOOT_WAIT_S)) * 1000.0)
	_waiting_boot = true


func _process(_delta: float) -> void:
	if not _waiting_boot or _done:
		return
	var app: Node = get_parent().get_node_or_null(^"App") if get_parent() != null else null   # Autoload 형제(App — 셸)
	var outcome: String = String(app.call(&"get_boot_outcome")) if app != null and app.has_method(&"get_boot_outcome") else ""
	if outcome.is_empty() and Time.get_ticks_msec() < _boot_deadline_msec:
		return
	_waiting_boot = false
	_report["boot"] = boot_report(app, outcome, _report.get("modules_expected", []) as Array)
	_finish()


## uid마다: text_to_id → has_id → get_id_path == 원본 경로(§3.6.2 ① 그대로의 질의)
static func check_uids(entries: Array) -> Dictionary:
	var rows: Array = []
	var info_rows: Array = []
	var ok_n: int = 0
	var total: int = 0
	for e: Variant in entries:
		var d: Dictionary = e
		var uid := String(d.get("uid", ""))
		var want := String(d.get("path", ""))
		var id: int = ResourceUID.text_to_id(uid)
		var known: bool = id != ResourceUID.INVALID_ID and ResourceUID.has_id(id)
		var got: String = ResourceUID.get_id_path(id) if known else ""
		var ok: bool = known and got == want
		var row: Dictionary = {"set": d.get("set", ""), "source": d.get("source", ""), "uid": uid, "path": want, "has_id": known,
				"resolved": got, "ok": ok, "exists": ResourceLoader.exists(want) or FileAccess.file_exists(want)}
		# info = 이 빌드에 들어가지 않은 파일의 uid(참고 — 내보내기가 uid 표를 통째로 넣는지 보는 용도, 판정에 넣지 않음)
		if bool(d.get("info", false)):
			info_rows.append(row)
			continue
		total += 1
		ok_n += 1 if ok else 0
		rows.append(row)
	return {"total": total, "resolved_ok": ok_n, "rows": rows, "info_rows": info_rows}


## 목록의 원본 파일마다: PCK 안에서 보이는가(ResourceLoader.exists — 리매핑·가져온 자원 포함 · FileAccess — JSON 등 그대로 들어간 파일)와
## 그 파일이 스스로 가진 uid(ResourceLoader.get_resource_uid)
static func check_files(files: Array) -> Dictionary:
	var rows: Array = []
	var seen: int = 0
	for f: Variant in files:
		var d: Dictionary = f
		var p := String(d.get("path", ""))
		var res_exists: bool = ResourceLoader.exists(p)
		var raw: bool = FileAccess.file_exists(p)
		var own: int = ResourceLoader.get_resource_uid(p) if res_exists else ResourceUID.INVALID_ID
		seen += 1 if (res_exists or raw) else 0
		rows.append({"set": d.get("set", ""), "path": p, "resource_exists": res_exists, "raw_file": raw,
				"own_uid": ResourceUID.id_to_text(own) if own != ResourceUID.INVALID_ID else ""})
	return {"total": files.size(), "present": seen, "rows": rows}


## 씬마다 부팅 ①(B — uid를 먼저 푼 의존 판정, 로드 없음): ResModuleSource(builtin).inspect_scene의 B 단계 문제
static func check_scenes(scenes: Array) -> Dictionary:
	var rules: ModuleScriptRules = null
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(RULES_PATH))
	if parsed is Dictionary:
		var r: Result = ModuleScriptRules.from_dict(parsed)
		if r.ok:
			rules = r.value
	var rows: Array = []
	var clean: int = 0
	for s: Variant in scenes:
		var d: Dictionary = s
		var src := ResModuleSource.new(String(d.get("source_root", "res://modules")), &"builtin", &"builtin")
		if rules != null:
			src.set_script_rules(rules)
		var insp: SceneInspection = src.inspect_scene(String(d.get("path", "")))
		var b_codes: Array = []
		var b_only: Array = []
		var other: Array = []
		for i: ModuleIssue in insp.rule_issues:
			var entry := "%s %s" % [String(i.code), str(i.details.get("how", i.details.get("dep", "")))]
			if String(i.details.get("stage", "")) == "B":
				b_codes.append(entry)
				b_only.append(String(i.code))
			else:
				other.append(entry)
		# 대조 견본(판별력 — MT-191 uid_disguise): expect_b_contains 코드가 **나와야** 통과. 그 밖 = B 단계 문제 0이어야 통과
		var expect := String(d.get("expect_b_contains", ""))
		var ok: bool = insp.ok and (b_only.has(expect) if not expect.is_empty() else b_codes.is_empty())
		clean += 1 if ok else 0
		rows.append({"set": d.get("set", ""), "path": d.get("path", ""), "read": insp.ok, "expect_b_contains": expect,
				"error": String(insp.error.code) if insp.error != null else "", "stage_b_issues": b_codes, "other_stage_issues": other,
				"dependency_refs": insp.dependency_refs, "ok": ok})
	return {"total": scenes.size(), "clean": clean, "rules_loaded": rules != null, "rows": rows}


## 진짜 릴리스 부팅 결과: 부팅 결과 · 모듈 보고(상태·문제 코드) — 목록의 모듈이 등록(ACTIVE·REGISTERED)인지
static func boot_report(app: Node, outcome: String, expected: Array) -> Dictionary:
	var out: Dictionary = {"outcome": outcome, "modules": [], "all_registered": false}
	if app == null or not app.has_method(&"get_services"):
		out["note"] = "App autoload missing"
		return out
	var services: AppServices = app.call(&"get_services") as AppServices
	if services == null or services.modules == null:
		out["note"] = "services not built"
		return out
	var all_ok: bool = not expected.is_empty()
	var mods: Array = []
	for rec: ModuleRecord in services.modules.list_records():
		var codes: Array = []
		for i: ModuleIssue in rec.issues:
			codes.append("%s%s" % [String(i.code), "" if i.is_error() else "(warn)"])
		mods.append({"module_id": String(rec.module_id), "state": String(ModuleRecord.State.keys()[rec.state]), "issues": codes,
				"root": rec.root})
	for e: Variant in expected:
		var mid := StringName(String((e as Dictionary).get("module_id", "")))
		var r: ModuleRecord = services.modules.get_record(mid)
		var good: bool = r != null and (r.state == ModuleRecord.State.ACTIVE or r.state == ModuleRecord.State.REGISTERED)
		all_ok = all_ok and good
	out["modules"] = mods
	out["all_registered"] = all_ok
	return out


func _finish() -> void:
	var u: Dictionary = _report.get("uids", {})
	var sc: Dictionary = _report.get("scenes", {})
	var fl: Dictionary = _report.get("files", {})
	var boot: Dictionary = _report.get("boot", {})
	var uid_pass: bool = int(u.get("resolved_ok", 0)) == int(u.get("total", -1))
	var scene_pass: bool = int(sc.get("clean", 0)) == int(sc.get("total", -1))
	var boot_pass: bool = String(boot.get("outcome", "")) == "started" and bool(boot.get("all_registered", false))
	var verdict: String = "PASS" if uid_pass and scene_pass and boot_pass else "FAIL"
	_report["verdict"] = verdict
	var unresolved: Array = []
	for row: Variant in (u.get("rows", []) as Array):
		if not bool((row as Dictionary)["ok"]):
			unresolved.append("%s(%s)" % [String((row as Dictionary)["uid"]), String((row as Dictionary)["path"])])
	_report["unresolved"] = unresolved
	var line: String = "EXPORT_UID_CHECK RESULT: %s resolved=%d/%d files_present=%d/%d scenes_clean=%d/%d boot=%s modules_registered=%s unresolved=%s" % [
			verdict, int(u.get("resolved_ok", 0)), int(u.get("total", 0)), int(fl.get("present", 0)), int(fl.get("total", 0)),
			int(sc.get("clean", 0)), int(sc.get("total", 0)), String(boot.get("outcome", "")), str(boot.get("all_registered", false)),
			",".join(PackedStringArray(unresolved)) if not unresolved.is_empty() else "-"]
	_write(line)
	print(line)
	_done = true
	get_tree().quit(0 if verdict == "PASS" else 1)


func _finish_now(verdict: String, reason: String) -> void:
	_done = true
	var line := "EXPORT_UID_CHECK RESULT: %s reason=%s" % [verdict, reason]
	_report["verdict"] = verdict
	_report["reason"] = reason
	_write(line)
	print(line)
	get_tree().quit(2)


func _write(line: String) -> void:
	var out_path := String(_args.get("out", ""))
	if out_path.is_empty():
		return
	_report["result_line"] = line
	var f := FileAccess.open(out_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_report, " ", false))
		f.close()
