extends RefCounted
## P4-M 모듈 시험 공용 도우미(tests/module 전용 — class_name 없음, 쓰는 쪽은 preload). **실물 Core 데이터**(CoreDataLoader —
## 블록·메커닉·자산 키·표현 값 목록·스크립트 규칙·Core 번역 카탈로그·학습 분류)로 게임·CLI와 같은 검증기를 조립한다(P-1).
## 대역을 쓰는 곳(FakeModuleProbe·FlakyHeadlessRunner·InMemoryModuleSource·ModuleFixturePatcher)은 각 시험이 고른다.

const CORE_BLOCKS: String = "blocks/blocks.json"
const CORE_MECHANICS: String = "mechanics/mechanics.json"
const CORE_ASSET_KEYS: String = "assets/asset_keys.json"
const CORE_PRESETS: String = "presentation/presets.json"
const CORE_SCRIPT_RULES: String = "modules/module_script_rules.json"


static func _obj(rel: String) -> Dictionary:
	var rr: TextReadResult = CoreDataLoader.new().read_core_data(rel)
	var v: Variant = JSON.parse_string(rr.text) if rr.status == &"ok" else null
	return v if typeof(v) == TYPE_DICTIONARY else {}


static func blocks() -> BlockRegistry:
	var b := BlockRegistry.new(CoreInfo.core_version())
	b.register_catalog(_obj(CORE_BLOCKS))
	b.freeze()
	return b


static func mechanics() -> MechanicRegistry:
	var m := MechanicRegistry.new()
	m.register_catalog(_obj(CORE_MECHANICS))
	m.freeze()
	return m


static func asset_keys() -> AssetKeyTable:
	return AssetKeyTable.from_dict(_obj(CORE_ASSET_KEYS)).value


static func presets() -> PresentationPresets:
	return PresentationPresets.from_dict(_obj(CORE_PRESETS)).value


static func script_rules() -> ModuleScriptRules:
	return ModuleScriptRules.from_dict(_obj(CORE_SCRIPT_RULES)).value


static func catalogs() -> CoreCatalogIndex:
	return CoreCatalogReader.read(CoreDataLoader.new(), presets())["index"]


## 제품 HeadlessRunner(runner = null) 또는 주입한 대역으로 F3 검사기
static func checker(b: BlockRegistry, m: MechanicRegistry, runner: HeadlessRunner = null) -> StageSolutionChecker:
	return StageSolutionChecker.new(b, m, ExecutionLimits.core_defaults(), runner if runner != null else HeadlessRunner.new(b, m))


## 실물 Core 데이터 검증기. probe·solutions는 고른다(null = 그 묶음 생략).
static func validator(probe: ModuleProbePort = null, with_solutions: bool = true, logger: BokoLog = null) -> ModuleValidator:
	var b: BlockRegistry = blocks()
	var m: MechanicRegistry = mechanics()
	return ModuleValidator.new(b, m, asset_keys(), catalogs(), script_rules(), probe, checker(b, m) if with_solutions else null, logger)


static func opts(full: bool = true) -> ValidationOptions:
	var o := ValidationOptions.new()
	o.profile = ValidationOptions.Profile.FULL if full else ValidationOptions.Profile.BOOT
	return o


## 기록의 문제를 "코드 파일 json_path" 줄로(부분 집합 비교 — MODULE_SYSTEM §12.1)
static func listing(rec: ModuleRecord) -> PackedStringArray:
	var out := PackedStringArray()
	for i: ModuleIssue in rec.issues:
		out.append("%s %s %s" % [i.code, i.file, i.json_path])
	return out


static func codes(rec: ModuleRecord, errors_only: bool = false) -> PackedStringArray:
	var out := PackedStringArray()
	for i: ModuleIssue in rec.issues:
		if not errors_only or i.is_error():
			out.append(String(i.code))
	return out


static func has_issue(issues: Array[ModuleIssue], code: String, file: String = "", json_path: String = "") -> bool:
	for i: ModuleIssue in issues:
		if String(i.code) == code and (file.is_empty() or i.file == file) and (json_path.is_empty() or i.json_path == json_path):
			return true
	return false


static func issue_lines(issues: Array[ModuleIssue]) -> PackedStringArray:
	var out := PackedStringArray()
	for i: ModuleIssue in issues:
		out.append("%s %s %s %s" % [i.severity, i.code, i.json_path, i.message])
	return out
