extends GdUnitTestSuite
## 모든 스테이지 풀이 가능성(MODULE_SYSTEM §3.7 · TEST_PLAN §2.2 X2 — REQ-TEST-902, D-021). P4-M.
## `res://modules`를 **게임 부팅과 같은 길**(ModuleService · BOOT 검증 · 실물 Core 데이터)로 등록하고 WorldRegistry의 모든 스테이지를
## 열거해 같은 StageSolutionChecker.check()(제품 HeadlessRunner — 기준 해답 전부 · 2회 결정성)를 부른다 → 새 스테이지는 저절로 포함된다.
## 스테이지마다 표준 출력에 `SOLVE_CASE <stage_id> PASS|FAIL` 한 줄 — C7 `check_solvability.py`가 C6 로그에서 이 줄을 센다
## (Queen D-074 E-6: 매개변수 시험의 testcase 이름 `func:i (…)`가 V6·R3과 부딪혀, 판정기를 바꾸지 않고 줄로 셈한다). 함수는 하나(V6).
## 실물: Core 데이터·ModuleService·ResModuleSource·HeadlessRunner·BoardSimulation 전부(대역 0).

const Kit := preload("res://tests/module/module_test_kit.gd")
const MODULE_ROOT: String = "res://modules"


## @test-id MT-120, TP-SOLVE
func test_every_registered_stage_passes_its_reference_solutions() -> void:
	var b: BlockRegistry = Kit.blocks()
	var m: MechanicRegistry = Kit.mechanics()
	var validator := ModuleValidator.new(b, m, Kit.asset_keys(), Kit.catalogs(), Kit.script_rules(), null, null, null)
	var worlds := WorldRegistry.new()
	var sources: Array[ModuleSourcePort] = [ResModuleSource.new(MODULE_ROOT)]
	var service := ModuleService.new(sources, validator, worlds, null, null, null, null, ModuleServiceOptions.new())
	service.discover_all()
	var stage_list_total: int = 0
	for rec: ModuleRecord in service.list_records():
		if rec.manifest != null:
			stage_list_total += rec.manifest.stage_list.size()
	var checker: StageSolutionChecker = Kit.checker(b, m)
	var cases: int = 0
	var failures := PackedStringArray()
	for w: RegisteredWorld in worlds.list_worlds():
		for st: StageDefinition in worlds.list_stages(w.module_id):
			var errors := PackedStringArray()
			for issue: ModuleIssue in checker.check(st):
				if issue.is_error():
					errors.append("%s %s %s" % [issue.code, issue.json_path, issue.message])
			cases += 1
			print("SOLVE_CASE %s %s" % [st.stage_id, "PASS" if errors.is_empty() else "FAIL"])
			if not errors.is_empty():
				failures.append("%s: %s" % [st.stage_id, "; ".join(errors)])
	assert_array(Array(failures)).override_failure_message("reference solutions failed:\n%s" % "\n".join(failures)).is_empty()
	# 케이스 수 = 전체 스테이지 수(MT-120) — 등록되지 못한 모듈의 스테이지는 빠지므로 여기서 드러난다
	assert_int(cases).override_failure_message("solve cases %d != stage_list total %d (a module failed to register?)" % [
			cases, stage_list_total]).is_equal(stage_list_total)
