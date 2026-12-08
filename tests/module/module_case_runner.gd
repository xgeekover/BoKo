extends RefCounted
## P4-M 모듈 표 시험 구동기(tests/module 전용 — class_name 없음, preload). P4-T 표 구동기(`manifest_cases/module_case_table.gd`)의
## 견본 만들기(`build_sources` — 기준 `manifest_cases/sky_garden_min` 메모리 사본 + 패치·delete·text_replace + 씬 검사·probe 대역)와
## 기대 대조(`match_record` — (코드·파일·json_path…) 부분 집합, 상태는 정확히)를 그대로 쓰고, 검증기만 **실물 Core 데이터 전부**
## (Core 카탈로그 색인 = G9·표현 값 목록 · 제품 StageSolutionChecker = F3)로 바꾼다 — G9·F3·F4 사례(MT-110~118·130~137·140~149·157)용.
## 표 꼴 = P4-T 표와 같고 options에 기본값만 다르다: profile full · solve true · inspect_scenes true · probe_scripts false · debug true.
## pending = "외부 전제 대기"(남의 미병합 구현 — 예: StarRater P4-A). 대조 실패를 실패로 세지 않고 줄로 남긴다(P4-T 꼴 그대로).

const Table := preload("res://tests/fixtures/modules/manifest_cases/module_case_table.gd")
const Kit := preload("res://tests/module/module_test_kit.gd")


## 표 하나를 돌린다 → {"failures", "pending", "cases", "matched"}. ids의 ID마다 사례가 하나 이상 있어야 한다.
static func run_table(path: String, ids: PackedStringArray) -> Dictionary:
	var out: Dictionary = {"failures": PackedStringArray(), "pending": PackedStringArray(), "cases": 0, "matched": 0}
	var failures: PackedStringArray = out["failures"]
	var pending: PackedStringArray = out["pending"]
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(doc) != TYPE_DICTIONARY or typeof((doc as Dictionary).get("cases", null)) != TYPE_ARRAY:
		failures.append("%s: not a case table" % path)
		return out
	var name_: String = str((doc as Dictionary).get("table", path.get_file()))
	var seen: Dictionary = {}
	for c: Variant in (doc as Dictionary)["cases"]:
		var case: Dictionary = c
		var cid: String = str(case.get("case_id", "?"))
		seen[cid] = true
		out["cases"] = int(out["cases"]) + 1
		var tag: String = "%s[%s]" % [cid, str(case.get("label", ""))]
		var res: Dictionary = run_case(case)
		var problems: PackedStringArray = res["problems"]
		if str(res["error"]) != "":
			failures.append("%s %s: %s" % [name_, tag, res["error"]])
			continue
		if case.has("pending"):
			if problems.is_empty():
				print("MT_TABLE %s case=%s PENDING_NOW_MATCHES — remove the pending mark" % [name_, tag])
			else:
				var line: String = "MT_TABLE %s case=%s PENDING(%s) %s actual=%s" % [name_, tag, case["pending"], "; ".join(problems),
						res["actual"]]
				print(line)
				pending.append(line)
			continue
		if problems.is_empty():
			out["matched"] = int(out["matched"]) + 1
		else:
			failures.append("%s %s: %s | actual=%s" % [name_, tag, "; ".join(problems), res["actual"]])
	for id: String in ids:
		if not seen.has(id):
			failures.append("%s: no case for %s" % [name_, id])
	print("MT_TABLE_SUMMARY table=%s ids=%d cases=%d matched=%d pending=%d failures=%d" % [name_, ids.size(), out["cases"],
			out["matched"], pending.size(), failures.size()])
	return out


## 사례 하나(runner "validate" — 모듈 하나) → {"error", "problems", "actual", "record"}
static func run_case(case: Dictionary) -> Dictionary:
	var res: Dictionary = {"error": "", "problems": PackedStringArray(), "actual": "", "record": null}
	var built: Dictionary = Table.build_sources(case)
	if str(built["error"]) != "":
		res["error"] = built["error"]
		return res
	var spec: Dictionary = (built["modules"] as Array)[0]
	var src: InMemoryModuleSource = spec["source"]
	var od: Dictionary = case.get("options", {})
	var probe: FakeModuleProbe = built["probe"]
	var validator: ModuleValidator = Kit.validator(probe, bool(od.get("solve", true)))
	var rec: ModuleRecord = validator.validate_module(src.path_of(str(spec["dir"]), ""), src, options(od))
	res["record"] = rec
	res["actual"] = "%s %s" % [rec.report_status(), Table.describe_issues(rec.issues)]
	res["problems"] = Table.match_record(rec, case.get("expect", {}), "")   # PackedStringArray는 값 타입 — 통째로 넣는다
	return res


static func options(od: Dictionary) -> ValidationOptions:
	var o := ValidationOptions.new()
	o.profile = ValidationOptions.Profile.FULL if str(od.get("profile", "full")) == "full" else ValidationOptions.Profile.BOOT
	o.is_debug_build = bool(od.get("debug", true))
	if od.has("core_version"):
		o.core_version = SemVer.parse(str(od["core_version"]))
	o.solve = bool(od.get("solve", true))
	o.inspect_scenes = bool(od.get("inspect_scenes", true))
	o.probe_scripts = bool(od.get("probe_scripts", false))
	return o


static func id_range(prefix: String, first: int, last: int) -> PackedStringArray:
	return Table.id_range(prefix, first, last)
