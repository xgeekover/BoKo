extends SceneTree
## 기준 해답 재대조 도구(P4-C 처음 — W1 첫날, **P5-T 일반화**: 월드 인수 · expect 대조 · 별 · 제품 F3 검사). 스테이지 폴더의 모든
## `reference_solutions`를 **제품 HeadlessRunner**로 돌려 성공 여부·실패 코드·blocks_used·commands_executed·별을 한 줄씩 적는다.
## 판정 규칙을 다시 만들지 않는다 — 게임과 같은 ExecutionLimits.merge → HeadlessRunner(ProgramValidator·ExecutionController·
## BoardSimulation) → StageEvaluator.evaluate → StarRater.rate 경로. 스테이지마다 모듈 검증 F3과 같은 StageSolutionChecker.check()
## (expect 대조 · 결정성 2회 · par 느슨함 STAGE_PAR_LOOSE)도 돌려 문제 코드를 적는다. 기준선 대조는 compare_baseline.py가 한다.
##
## 실행: godot --headless --path . --script res://tools/development/content/run_reference_solutions.gd -- \
##         [--module <id>[,<id>…]] [--root <모듈 루트>] [--stages <폴더>] [--out <파일>]
##   --module = <root>/<id>/stages/(root 기본 res://modules) · --stages = 폴더 하나(res:// 또는 절대 경로 — 스케치에서 막 만든 폴더 등) ·
##   둘 다 없으면 <root> 아래 모든 모듈 · --out 이 있으면 JSON 배열을 그 파일에 쓴다(compare_baseline.py 입력).
## 출력: 해답마다 `REFSOL <json>`(module · stage · solution · success · failure · blocks · commands · stars · expect_ok · expect_diff …),
##   스테이지마다 `REFSOL_CHECK <stage_id> errors=<n> warnings=<m> codes=<…>`,
##   끝에 `REFSOL_SUMMARY stages=<n> solutions=<m> errors=<k> expect_mismatch=<j> check_errors=<c>` → quit(0 | 1 — 하나라도 0이 아니면 1).

const BLOCKS_PATH: String = "res://core/data/blocks/blocks.json"
const MECHANICS_PATH: String = "res://core/data/mechanics/mechanics.json"
const DEFAULT_ROOT: String = "res://modules"


func _init() -> void:
	var args: Dictionary = _parse_args(OS.get_cmdline_user_args())
	var errors: int = 0
	var mismatches: int = 0
	var check_errors: int = 0
	var rows: Array = []
	var blocks: BlockRegistry = _load_blocks()
	var mechanics: MechanicRegistry = _load_mechanics()
	if blocks == null or mechanics == null:
		print("REFSOL_ERROR core registries unavailable")
		quit(1)
		return
	var runner := HeadlessRunner.new(blocks, mechanics)
	var checker := StageSolutionChecker.new(blocks, mechanics, ExecutionLimits.core_defaults(), runner)
	var dirs: Array[String] = _stage_dirs(args)
	if dirs.is_empty():
		print("REFSOL_ERROR no stage folder (use --module <id> or --stages <dir>)")
		quit(1)
		return
	var stage_count: int = 0
	for stages_dir: String in dirs:
		if DirAccess.open(stages_dir) == null:
			print("REFSOL_ERROR cannot open %s" % stages_dir)
			errors += 1
			continue
		for f: String in _stage_files(stages_dir):
			stage_count += 1
			var d: Variant = _read_json(stages_dir + f)
			if typeof(d) != TYPE_DICTIONARY:
				print("REFSOL_ERROR %s%s unreadable" % [stages_dir, f])
				errors += 1
				continue
			var sr: Result = StageDefinition.from_dict(d)
			if not sr.ok or sr.value == null:
				print("REFSOL_ERROR %s%s stage_invalid %s" % [stages_dir, f, sr.error.message if sr.error != null else ""])
				errors += 1
				continue
			var stage: StageDefinition = sr.value
			var lr: Result = ExecutionLimits.merge(ExecutionLimits.core_defaults(), stage.execution_limits)
			if not lr.ok:
				print("REFSOL_ERROR %s limits_invalid" % stage.stage_id)
				errors += 1
				continue
			var limits: ExecutionLimits = lr.value
			for sol: Dictionary in stage.reference_solutions():
				var row: Dictionary = _run_one(runner, stage, limits, sol)
				if row.has("error"):
					errors += 1
				elif not bool(row.get("expect_ok", false)):
					mismatches += 1
				rows.append(row)
			var n_err: int = 0
			var n_warn: int = 0
			var codes := PackedStringArray()
			for issue: ModuleIssue in checker.check(stage):
				if issue.is_error():
					n_err += 1
				else:
					n_warn += 1
				codes.append(String(issue.code))
			check_errors += n_err
			print("REFSOL_CHECK %s errors=%d warnings=%d codes=%s" % [stage.stage_id, n_err, n_warn, ",".join(codes) if not codes.is_empty() else "-"])
	for row: Dictionary in rows:
		print("REFSOL " + JSON.stringify(row, "", true))
	if args.has("out"):
		var out: FileAccess = FileAccess.open(String(args["out"]), FileAccess.WRITE)
		if out == null:
			print("REFSOL_ERROR cannot write %s" % String(args["out"]))
			errors += 1
		else:
			out.store_string(JSON.stringify(rows, "  ", true) + "\n")
			out.close()
	print("REFSOL_SUMMARY stages=%d solutions=%d errors=%d expect_mismatch=%d check_errors=%d" % [
			stage_count, rows.size(), errors, mismatches, check_errors])
	quit(0 if errors == 0 and mismatches == 0 and check_errors == 0 else 1)


func _run_one(runner: HeadlessRunner, stage: StageDefinition, limits: ExecutionLimits, sol: Dictionary) -> Dictionary:
	var sid: String = String(stage.stage_id)
	var row: Dictionary = {"module": sid.get_slice(".", 0), "stage": sid.get_slice(".", 1),
			"solution": String(sol.get("solution_id", "")), "expect": sol.get("expect", {})}
	var pv: Variant = sol.get("program", null)
	var pr: Result = ProgramModel.from_dict(pv) if typeof(pv) == TYPE_DICTIONARY else Result.failure_code(&"no_program", "")
	if not pr.ok:
		row["error"] = "program_unreadable"
		return row
	var report: RunReport = runner.run(stage, pr.value, limits)
	var res: StageResult = StageEvaluator.evaluate(stage, report, null)
	row["ended_by"] = String(report.ended_by)
	row["success"] = res.success if res != null else false
	row["failure"] = String(res.failure_code) if res != null and res.failure_code != &"" else null
	row["blocks"] = report.blocks_used
	row["commands"] = report.commands_executed
	row["steps"] = report.steps_executed
	row["stars"] = StarRater.rate(stage, res) if res != null else 0
	row["warnings"] = report.warnings.size()
	var wcodes: Array = []
	for w: FailureInfo in report.warnings:
		wcodes.append(String(w.code))
	row["warning_codes"] = wcodes
	if report.failure != null and not report.failure.details.is_empty():
		row["details"] = report.failure.details
	if report.final_snapshot != null:
		var c: Variant = report.final_snapshot.actor.get("cell", null)
		if c is Vector2i:
			row["final"] = [(c as Vector2i).x, (c as Vector2i).y]
		else:
			row["final"] = MsgCodec.to_json_value(c)
	var diffs: Array = _expect_diff(row)
	row["expect_ok"] = diffs.is_empty()
	row["expect_diff"] = diffs
	return row


## expect(DATA_MODEL §7.9)의 적힌 칸만 대조 — 적지 않은 칸(null 포함)은 보지 않는다
static func _expect_diff(row: Dictionary) -> Array:
	var out: Array = []
	var ex: Variant = row.get("expect", {})
	if typeof(ex) != TYPE_DICTIONARY:
		return ["expect_not_object"]
	var e: Dictionary = ex
	var pairs: Array = [["success", "success"], ["failure_code", "failure"], ["stars", "stars"], ["blocks_used", "blocks"],
			["commands_executed", "commands"]]
	for p: Array in pairs:
		var want: Variant = e.get(p[0], null)
		if want == null:
			continue
		var got: Variant = row.get(p[1], null)
		var same: bool
		if typeof(want) in [TYPE_INT, TYPE_FLOAT] and typeof(got) in [TYPE_INT, TYPE_FLOAT]:
			same = int(want) == int(got)
		else:
			same = str(want) == str(got)
		if not same:
			out.append("%s want=%s got=%s" % [p[0], str(want), str(got)])
	return out


func _stage_dirs(args: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if args.has("stages"):
		var s: String = String(args["stages"])
		out.append(s if s.ends_with("/") else s + "/")
		return out
	var root: String = String(args.get("root", DEFAULT_ROOT)).trim_suffix("/")
	var ids := PackedStringArray()
	if args.has("module"):
		ids = String(args["module"]).split(",", false)
	else:
		var da: DirAccess = DirAccess.open(root)
		if da != null:
			for d: String in da.get_directories():
				if not d.begins_with("."):
					ids.append(d)
		ids.sort()
	for id: String in ids:
		out.append("%s/%s/stages/" % [root, id.strip_edges()])
	return out


func _load_blocks() -> BlockRegistry:
	var d: Variant = _read_json(BLOCKS_PATH)
	if typeof(d) != TYPE_DICTIONARY:
		return null
	var reg := BlockRegistry.new(CoreInfo.core_version())
	if not reg.register_catalog(d).ok:
		return null
	reg.freeze()
	return reg


func _load_mechanics() -> MechanicRegistry:
	var d: Variant = _read_json(MECHANICS_PATH)
	if typeof(d) != TYPE_DICTIONARY:
		return null
	var reg := MechanicRegistry.new()
	if not reg.register_catalog(d).ok:
		return null
	reg.freeze()
	return reg


func _stage_files(dir: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var da: DirAccess = DirAccess.open(dir)
	if da == null:
		return out
	for name: String in da.get_files():
		if name.get_extension() == "json":
			out.append(name)
	out.sort()
	return out


func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK:
		return null
	return j.data


func _parse_args(argv: PackedStringArray) -> Dictionary:
	var out: Dictionary = {}
	var i: int = 0
	while i < argv.size():
		var a: String = argv[i]
		if a.begins_with("--") and i + 1 < argv.size():
			out[a.substr(2)] = argv[i + 1]
			i += 2
		else:
			i += 1
	return out
