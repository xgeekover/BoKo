extends SceneTree
## 기준 해답 재대조 도구(P4-C — PHASE4_STEP2_BRIEF §4.1 "첫날"): 스테이지 폴더의 모든 `reference_solutions`를 **제품 HeadlessRunner**로
## 돌려 성공 여부·실패 코드·blocks_used·commands_executed를 한 줄씩 적는다. 판정 규칙을 다시 만들지 않는다 — 게임과 같은
## ExecutionLimits.merge → HeadlessRunner(ProgramValidator·ExecutionController·BoardSimulation) → StageEvaluator.evaluate 경로.
## 별(stars)은 적지 않는다(StarRater = P4-A). 대조는 compare_baseline.py가 Phase 0 기준선(verify.json)과 한다.
##
## 실행: godot --headless --path . --script res://tools/development/content/run_reference_solutions.gd -- [--stages <폴더>] [--out <파일>]
##   --stages 기본 res://modules/adventure_island/stages/ (res:// 또는 절대 경로) · --out 이 있으면 JSON 배열을 그 파일에 쓴다.
## 출력: 해답마다 `REFSOL <json>` 한 줄, 끝에 `REFSOL_SUMMARY stages=<n> solutions=<m> errors=<k>` → quit(0 | 1 — 읽기·파싱 실패가 있으면 1).

const BLOCKS_PATH: String = "res://core/data/blocks/blocks.json"
const MECHANICS_PATH: String = "res://core/data/mechanics/mechanics.json"
const DEFAULT_STAGES: String = "res://modules/adventure_island/stages/"


func _init() -> void:
	var args: Dictionary = _parse_args(OS.get_cmdline_user_args())
	var stages_dir: String = String(args.get("stages", DEFAULT_STAGES))
	if not stages_dir.ends_with("/"):
		stages_dir += "/"
	var errors: int = 0
	var rows: Array = []
	var blocks: BlockRegistry = _load_blocks()
	var mechanics: MechanicRegistry = _load_mechanics()
	if blocks == null or mechanics == null:
		print("REFSOL_ERROR core registries unavailable")
		quit(1)
		return
	var runner := HeadlessRunner.new(blocks, mechanics)
	var files: PackedStringArray = _stage_files(stages_dir)
	for f: String in files:
		var d: Variant = _read_json(stages_dir + f)
		if typeof(d) != TYPE_DICTIONARY:
			print("REFSOL_ERROR %s unreadable" % f)
			errors += 1
			continue
		var sr: Result = StageDefinition.from_dict(d)
		if not sr.ok or sr.value == null:
			print("REFSOL_ERROR %s stage_invalid %s" % [f, sr.error.message if sr.error != null else ""])
			errors += 1
			continue
		var stage: StageDefinition = sr.value
		var lr: Result = ExecutionLimits.merge(ExecutionLimits.core_defaults(), stage.execution_limits)
		if not lr.ok:
			print("REFSOL_ERROR %s limits_invalid" % f)
			errors += 1
			continue
		var limits: ExecutionLimits = lr.value
		for sol: Dictionary in stage.reference_solutions():
			rows.append(_run_one(runner, stage, limits, sol))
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
	print("REFSOL_SUMMARY stages=%d solutions=%d errors=%d" % [files.size(), rows.size(), errors])
	quit(0 if errors == 0 else 1)


func _run_one(runner: HeadlessRunner, stage: StageDefinition, limits: ExecutionLimits, sol: Dictionary) -> Dictionary:
	var row: Dictionary = {"stage": String(stage.stage_id).get_slice(".", 1), "solution": String(sol.get("solution_id", "")),
			"expect": sol.get("expect", {})}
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
	return row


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
