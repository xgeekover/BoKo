extends GdUnitTestSuite
## 모듈 파일 형식 JSON Schema 내보내기(MODULE_SYSTEM §9.2 `--export-schema` · §13.1 · §12.3 M군 MT-165 — 사용자 결정 OD-27 (c) D-093,
## Queen D-095 E-16). P5-V.
## MT-165 = 실제 CLI를 하위 프로세스로 두 번(외부 시간 제한 — SubprocessRunner) → ① 두 번 낸 4파일 바이트 같음 ② 저장소 사본
## `docs/module-system/schema/*.schema.json` = 다시 낸 결과(손 편집 0) ③ `res://modules`를 열거한 모든 모듈 + 예제 sky_garden의 문서가
## 그 스키마의 구조 규칙으로 위반 0(시험 안 최소 해석기 `json_schema_mini.gd`) ④ 머리 `$schema` = draft 2020-12.
## ID 없는 보조 시험: 스키마 필드 = 파서 KNOWN_KEYS("같은 규칙 표") · 정규식 = Ids·SchemaReader 판정(표본 대조) · 망가뜨린 문서를 그 자리에서
## 거부(판별력 — 해석기와 스키마가 실제로 판정한다).
## 실물: CLI(validate_modules.gd)·ModuleSchemaExport·파서 상수·모듈 파일. Mock 없음(최소 해석기 = 시험 도구 — 실제 JSON Schema 구현이 아님).

const Mini := preload("res://tests/module/json_schema_mini.gd")
const CLI: String = "res://tools/module_validator/validate_modules.gd"
const REPO_COPY: String = "res://docs/module-system/schema"
const MODULES_ROOT: String = "res://modules"
const EXAMPLE: String = "res://docs/module-system/examples/sky_garden"
const BASE: String = "res://tests/fixtures/modules/manifest_cases/sky_garden_min"
const DRAFT: String = "https://json-schema.org/draft/2020-12/schema"
const TMP: String = "test_schema_export"
const TIMEOUT_S: int = 120


func _cli(args: PackedStringArray) -> Dictionary:
	var argv := PackedStringArray([SubprocessRunner.godot_bin(), "--headless", "--path", SubprocessRunner.repo_root(), "--script", CLI,
			"--"])
	argv.append_array(args)
	return SubprocessRunner.run(argv, TIMEOUT_S)


static func _json(path: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null


## 모듈 루트 하나의 문서 → [[kind, 모듈 상대 경로, 문서]] (manifest의 world_file·stage_list·supported_locales를 따라)
static func _module_docs(root: String) -> Array[Array]:
	var out: Array[Array] = []
	var m: Variant = _json(root.path_join("manifest.json"))
	if typeof(m) != TYPE_DICTIONARY:
		out.append(["manifest", "manifest.json", null])
		return out
	var md: Dictionary = m
	out.append(["manifest", "manifest.json", md])
	var wf: String = str(md.get("world_file", "world.json"))
	out.append(["world", wf, _json(root.path_join(wf))])
	for sid: Variant in (md.get("stage_list", []) as Array):
		var rel: String = "stages/%s.json" % str(sid).get_slice(".", 1)
		out.append(["stage", rel, _json(root.path_join(rel))])
	for loc: Variant in (md.get("supported_locales", []) as Array):
		var rel2: String = "locales/%s.json" % str(loc)
		out.append(["locale", rel2, _json(root.path_join(rel2))])
	return out


## 사전 키가 모든 깊이에서 정렬돼 있는가(JSON.parse_string은 파일 순서를 지킨다)
static func _keys_sorted(v: Variant) -> bool:
	if typeof(v) == TYPE_DICTIONARY:
		var keys: Array = (v as Dictionary).keys()
		var sorted: Array = keys.duplicate()
		sorted.sort()
		if keys != sorted:
			return false
		for k: Variant in keys:
			if not _keys_sorted(v[k]):
				return false
	elif typeof(v) == TYPE_ARRAY:
		for item: Variant in (v as Array):
			if not _keys_sorted(item):
				return false
	return true


## ① 결정성 ② 저장소 사본 = 재생성 ③ 모든 모듈 + 예제 구조 통과 ④ draft 2020-12 머리
## @test-id MT-165
func test_export_schema_is_deterministic_and_matches_modules() -> void:
	var dirs := PackedStringArray([SubprocessRunner.fresh_dir(TMP + "_a"), SubprocessRunner.fresh_dir(TMP + "_b")])
	for d: String in dirs:
		var r: Dictionary = _cli(PackedStringArray(["--export-schema", d]))
		var out: String = r["output"]
		assert_int(int(r["exit"])).override_failure_message(out.right(1500)).is_equal(0)
		var markers: PackedStringArray = SubprocessRunner.lines_with_prefix(out, "MODULE_VALIDATOR RESULT:")
		assert_array(Array(markers)).has_size(1)
		assert_str(markers[0]).starts_with("MODULE_VALIDATOR RESULT: PASS")
	var schemas: Dictionary = {}
	for kind: String in ModuleSchemaExport.KINDS:
		var name: String = ModuleSchemaExport.file_name(kind)
		var ta: String = FileAccess.get_file_as_string(dirs[0].path_join(name))
		var tb: String = FileAccess.get_file_as_string(dirs[1].path_join(name))
		var repo: String = FileAccess.get_file_as_string(REPO_COPY.path_join(name))
		assert_int(ta.length()).override_failure_message("%s not written" % name).is_greater(100)
		assert_bool(ta == tb).override_failure_message("① %s differs between two exports" % name).is_true()
		assert_bool(repo == ta).override_failure_message("② %s: repository copy is stale — regenerate with " % name
				+ "validate_modules.gd -- --export-schema res://docs/module-system/schema (never edit by hand)").is_true()
		assert_bool(ta.contains("\r")).is_false()
		assert_bool(ta.ends_with("}\n") and not ta.ends_with("\n\n")).override_failure_message("%s: one trailing LF" % name).is_true()
		var doc: Variant = JSON.parse_string(ta)
		assert_int(typeof(doc)).is_equal(TYPE_DICTIONARY)
		assert_bool(_keys_sorted(doc)).override_failure_message("%s: keys not sorted" % name).is_true()
		assert_str(str((doc as Dictionary).get("$schema", ""))).is_equal(DRAFT)   # ④
		schemas[kind] = doc
	# ③ res://modules의 모든 모듈(열거 — P5 게이트 때 4개) + 예제 sky_garden
	var roots := PackedStringArray()
	for d2: String in DirAccess.get_directories_at(MODULES_ROOT):
		if not d2.begins_with("."):
			roots.append(MODULES_ROOT.path_join(d2))
	var n_modules: int = roots.size()
	assert_int(n_modules).is_greater_equal(1)
	roots.append(EXAMPLE)
	var problems := PackedStringArray()
	var n_docs: int = 0
	for root: String in roots:
		for entry: Array in _module_docs(root):
			n_docs += 1
			if entry[2] == null:
				problems.append("%s/%s: not readable JSON" % [root, entry[1]])
				continue
			for p: String in Mini.new(schemas[entry[0]]).validate(entry[2]):
				problems.append("%s/%s %s" % [root, entry[1], p])
	print("SCHEMA_CHECK modules=%d example=1 docs=%d violations=%d" % [n_modules, n_docs, problems.size()])
	assert_array(Array(problems)).override_failure_message("\n".join(problems.slice(0, 30))).is_empty()
	for d3: String in dirs:
		SubprocessRunner.remove_tree(d3)


## "같은 규칙 표" — 스키마의 필드 이름 = 각 파서의 알려진 키(새 필드를 파서에만 더하면 여기서 깨진다)
func test_schema_fields_follow_the_parser_key_lists() -> void:
	var m: Dictionary = ModuleSchemaExport.build("manifest")
	var w: Dictionary = ModuleSchemaExport.build("world")
	var s: Dictionary = ModuleSchemaExport.build("stage")
	var l: Dictionary = ModuleSchemaExport.build("locale")
	var wp: Dictionary = w["properties"]
	var hub: Dictionary = wp["hub"]["properties"]
	var pairs: Array = [
		["manifest", m["properties"], ModuleManifest.KNOWN_KEYS],
		["manifest.dependencies[]", m["properties"]["dependencies"]["items"]["properties"], ModuleDependency.KNOWN_KEYS],
		["manifest.scripts[]", m["properties"]["scripts"]["items"]["properties"], ModuleScriptDecl.KNOWN_KEYS],
		["world", wp, WorldDefinition.KNOWN_KEYS],
		["world.map", wp["map"]["properties"], WorldDefinition.MAP_KEYS],
		["world.theme", wp["theme"]["properties"], WorldDefinition.THEME_KEYS],
		["world.theme.palette", wp["theme"]["properties"]["palette"]["properties"], WorldDefinition.PALETTE_KEYS],
		["world.hub", hub, WorldDefinition.HUB_KEYS],
		["world.npcs[]", wp["npcs"]["items"]["properties"], NpcDefinition.KNOWN_KEYS],
		["world.missions[]", wp["missions"]["items"]["properties"], MissionDefinition.KNOWN_KEYS],
		["world.learning_objectives[]", wp["learning_objectives"]["items"]["properties"], LearningObjective.KNOWN_KEYS],
		["stage", s["properties"], StageDefinition.KNOWN_KEYS],
		["stage.solve_together", (s["properties"]["solve_together"]["anyOf"][0] as Dictionary)["properties"],
				StageDefinition.SOLVE_TOGETHER_KEYS],
		["stage.execution_limits", s["properties"]["execution_limits"]["properties"], ExecutionLimits.FIELDS.keys()],
		["stage.presentation", (s["properties"]["presentation"]["anyOf"][0] as Dictionary)["properties"],
				StageRules.PRESENTATION_KEYS],   # (P5-I0) fog_reveal · 모르는 키 경고 표와 같은 목록
		["locale", l["properties"], ModuleValidator.LOCALE_KEYS],
	]
	var problems := PackedStringArray()
	for pr: Array in pairs:
		var got: Array = (pr[1] as Dictionary).keys()
		got.sort()
		var want: Array = []
		for k: Variant in (pr[2] as Array):
			want.append(String(k))
		want.sort()
		if got != want:
			problems.append("%s: schema %s != parser %s" % [pr[0], got, want])
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()
	# 필수 = 파서가 "필수"로 읽는 것(머리 둘 + 표의 필수) — 스테이지는 REQUIRED_OBJECTS·REQUIRED_ARRAYS를 포함
	var req: Array = s["required"]
	for k2: String in StageDefinition.REQUIRED_OBJECTS + StageDefinition.REQUIRED_ARRAYS:
		assert_bool(req.has(k2)).override_failure_message("stage required lacks %s" % k2).is_true()


## 정규식 = 판정 함수(같은 규칙을 두 번 쓴 곳 — 표본 문자열로 대조). 스키마 쪽 = RegEx(+ maxLength·not 예약어)
func test_schema_patterns_agree_with_id_rules() -> void:
	var long_ns: String = "abc." + "x".repeat(69)   # 73자 — maxLength 72 넘음
	var rows: Array = [
		["module_id", ModuleSchemaExport.module_id_pattern(), func(t: String) -> bool: return Ids.is_module_id(t),
				["adventure_island", "abc", "ab", "a_b", "Abc", "1ab", "core", "dev", "a".repeat(32), "a".repeat(33), "ab-c"]],
		["ns_id", ModuleSchemaExport.ns_id_pattern(), func(t: String) -> bool: return Ids.is_ns_id(t),
				["abc.s01", "core.cos_x", "abc.S01", "abc.s01.x", "ab.s01", "abc._x", "abc.0x", "abc.", ".s01", long_ns,
				"dev.s01"]],
		["loc_key", ModuleSchemaExport.loc_key_pattern(), func(t: String) -> bool: return SchemaReader.is_loc_key(t),
				["a.b.c", "a.b", "a..c", "A.b.c", "a.b.c.d", "a.b.c-", "abc.stage.s01.title"]],
		["semver", ModuleSchemaExport.semver_pattern(), func(t: String) -> bool: return SemVer.parse(t) != null,
				["1.0.0", "0.0.0", "01.0.0", "1.0", "1.0.0-rc", "1.2.3.4", "1" + "0".repeat(17) + ".0.0", "1" + "0".repeat(18) + ".0.0"]],
		["color", ModuleSchemaExport.color_pattern(), func(t: String) -> bool: return SchemaReader.is_color(t),
				["#a0B1c2", "#abc", "a0b1c2", "#a0b1cg", "#a0b1c23"]],
		["marker", ModuleSchemaExport.marker_pattern(), func(t: String) -> bool: return SchemaReader.is_marker_name(t),
				["PlayerSpawn", "playerSpawn", "P", "Npc_A", "Npc1"]],
		["core_asset_key", ModuleSchemaExport.core_asset_key_pattern(), func(t: String) -> bool: return AssetKeyTable.is_asset_key(t),
				["core.rig.boko", "core.rig", "core.mesh.a.b", "core.Mesh.a", "kore.mesh.a", "core..a"]],
		["entity_id", ModuleSchemaExport.entity_id_pattern(), func(t: String) -> bool: return Ids.is_entity_id(t),
				["gem_1", "1gem", "_gem", "Gem", "a".repeat(32), "a".repeat(33)]],
		["core_id", ModuleSchemaExport.core_id_pattern(), func(t: String) -> bool: return Ids.is_core_id(t),
				["move_forward", "1move", "a", "Move"]],
		["node_id", ModuleSchemaExport.node_id_pattern(), func(t: String) -> bool: return Ids.is_node_id(t), ["n1", "n0", "n123456", "n1234567", "m1"]],
		["variable_id", ModuleSchemaExport.variable_id_pattern(), func(t: String) -> bool: return Ids.is_variable_id(t), ["v1", "v0", "v999", "v1000"]],
		["locale", ModuleSchemaExport.locale_pattern(), func(t: String) -> bool: return Ids.is_locale(t), ["ko", "en", "en_US", "en_us", "eng", "EN"]],
		["image asset", ModuleSchemaExport.asset_path_pattern(SchemaReader.IMAGE_EXTS), func(t: String) -> bool: return _is_image_ref(t),
				["assets/ui/t.png", "assets/ui/T.PNG", "x.webp", "/abs.png", "../x.png", "a/../b.png", "a//b.png", "./a.png",
				"a\\b.png", "c:/x.png", "assets/x.ogg", "core.mesh.png", "a/./b.png", "a/b.png/"]],
	]
	var problems := PackedStringArray()
	for row: Array in rows:
		var re := RegEx.new()
		assert_int(re.compile(String(row[1]))).is_equal(OK)
		var judge: Callable = row[2]
		for sample: Variant in (row[3] as Array):
			var t: String = sample
			var by_schema: bool = re.search(t) != null
			if row[0] == "module_id":
				by_schema = by_schema and not Ids.RESERVED_MODULE_IDS.has(t)
			if row[0] == "ns_id":
				by_schema = by_schema and t.length() <= Ids.NS_ID_MAX_LENGTH
			if by_schema != bool(judge.call(t)):
				problems.append("%s \"%s\": schema %s, rule %s" % [row[0], t, by_schema, judge.call(t)])
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()


## 검증기의 이미지 AssetRef 판정(SchemaReader.check_asset_ref — 모듈 상대 경로 + 확장자 대소문자 무관)
static func _is_image_ref(t: String) -> bool:
	return SchemaReader.classify_asset_ref(t) == &"module" and SchemaReader.IMAGE_EXTS.has(t.get_extension().to_lower())


## 판별력 — 기준 문서(sky_garden_min)는 위반 0, 한 곳만 망가뜨리면 그 자리에서 위반(필수·enum·pattern·if/then·anyOf·contains·not·
## additionalProperties false·minimum·propertyNames — 해석기와 스키마가 실제로 판정함을 보인다)
func test_schema_rejects_broken_documents() -> void:
	var base: Dictionary = {}
	for entry: Array in _module_docs(BASE):
		if not base.has(entry[0]):
			base[entry[0]] = entry[2]
	var schemas: Dictionary = {}
	for kind: String in ModuleSchemaExport.KINDS:
		schemas[kind] = JSON.parse_string(ModuleSchemaExport.to_text(ModuleSchemaExport.build(kind)))   # 파일과 같은 꼴(수 = float)
		var clean: PackedStringArray = Mini.new(schemas[kind]).validate(base[kind])
		assert_array(Array(clean)).override_failure_message("base %s: %s" % [kind, clean]).is_empty()
	var cases: Array = [
		["manifest", "module_version", "1.0", "$.module_version pattern"],
		["manifest", "module_id", "core", "$.module_id not"],
		["manifest", "supported_locales", ["ko"], "$.supported_locales contains"],
		["manifest", "stage_list", [], "$.stage_list minItems"],
		["manifest", "trust_level", "root", "$.trust_level enum"],
		["manifest", "scripts", [{"script_id": "a", "hook": "cutscene", "path": "hooks/a.gd"}], "$.scripts[0].path pattern"],
		["manifest", "thumbnail", "../x.png", "$.thumbnail pattern"],
		["world", "hub", null, "$ required hub"],
		["world", "completion", {"type": "stages_count"}, "$.completion required count"],
		["world", "completion", {"type": "all_stages", "finale": 1}, "$.completion.finale type"],
		["world", "hub", {"player_spawn": "PlayerSpawn", "state_props": [{"node": "MissionBoard"}]}, "$.hub.state_props[0] anyOf"],
		["world", "unlock", {"requires": [{"type": "stage_completed"}]}, "$.unlock.requires[0] required stage_id"],
		["stage", "kind", "boss", "$.kind enum"],
		["stage", "solve_together", {}, "$.solve_together anyOf"],
		["stage", "solve_together", {"npc_id": "npc_nova"}, "$.solve_together anyOf"],
		["stage", "execution_limits", {"frame_time_cap_ms": 2}, "$.execution_limits.frame_time_cap_ms additional property"],
		["stage", "goals", {"list": [{"type": "collect_count", "entity_type": "gem"}]}, "$.goals.list[0] required count"],
		["stage", "par", {"blocks": 0}, "$.par.blocks minimum"],
		["locale", "messages", {"sky_garden_min.world.name": ""}, "$.messages.sky_garden_min.world.name minLength"],
		["locale", "messages", {"bad key": "x"}, "$.messages.bad key(name) pattern"],
	]
	var problems := PackedStringArray()
	for c: Array in cases:
		var doc: Dictionary = (base[c[0]] as Dictionary).duplicate(true)
		if c[2] == null:
			doc.erase(c[1])
		else:
			doc[c[1]] = c[2]
		var got: PackedStringArray = Mini.new(schemas[c[0]]).validate(doc)
		var hit: bool = false
		for g: String in got:
			if g.begins_with(String(c[3])):
				hit = true
		if not hit:
			problems.append("%s.%s=%s: expected \"%s…\", got %s" % [c[0], c[1], JSON.stringify(c[2]), c[3], got])
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()
