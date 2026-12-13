extends RefCounted
## 자산 대장 검사 — `asset_check.gd`가 뿌리에 대장 `assets/THIRD_PARTY.md`가 있을 때 부른다(CI C4 매 실행 · judge_ci.py T1).
## P6-F3: BUG-0087(RA-09 — 모듈 폴더 그림이 대장에 없고 PS-T08이 `addons/`·`assets/`만 봄) · BUG-0084(RA-04·RA-05 — 대장이 "빌드에 포함"이라
## 적은 라이선스 글이 내보낸 PCK에 없음). PS-T08(`tests/unit/tools/test_project_settings.gd`)은 `addons/**`·`assets/**`의 **모든 파일**을 보고,
## 이 검사는 **배포되는 모든 자산**(폴더를 가리지 않음 — `modules/**` 포함)과 **라이선스 글의 내보내기 포함**을 본다.
## 자립 스크립트(G-5): class_name을 쓰지도 참조하지도 않는다 — 쓰는 쪽은 preload. 글자·바이트로만 읽는다(load() 없음).
##
## 판정(위반 코드):
##   ASSET_NOT_IN_LEDGER  배포되는 자산 파일이 대장 서드파티 표 행(첫 칸 경로 — `/`로 끝나면 그 폴더 아래 전부)에도 "자체 제작" 표 접두어에도 없음.
##                        "배포됨" = **배포 프리셋**(`custom_features`에 `bench`가 없는 것 — windows · linux · macos) 중 하나라도
##                        `exclude_filter`로 빼지 않음(프리셋 파일이 없으면 모두 배포로 본다). 벤치 프리셋(로컬 측정 빌드 — 배포용 아님, P8)이
##                        싣는 `tests/performance/**` 견본은 제품 자산이 아니라 보지 않는다.
##                        "자산" = 우리 코드·데이터 확장자(DATA_EXTS) 밖의 모든 파일 — 모르는 꼴도 자산으로 본다(실패 쪽으로 닫힘).
##                        숨김 파일·숨김 폴더·`.gdignore` 폴더(엔진이 가져오지도 내보내지도 않음)는 보지 않는다.
##   LEDGER_ROW_DANGLING  대장 행이 아무것도 가리키지 않음(서드파티 행 = 그 파일·폴더 없음 · 자체 제작 접두어 = 그 아래 파일 0) — 낡은 줄.
##   LICENSE_NOT_EXPORTED 대장 서드파티 표의 라이선스 글 행(`.txt`)이 어떤 내보내기 프리셋(벤치 포함 — 만든 빌드는 모두)의 `include_filter`에 걸리지 않거나 `exclude_filter`에
##                        걸림 — `.txt`는 엔진 자원이 아니라 포함 목록에 있어야만 PCK에 들어간다(TECH_SPIKE_REPORT · OFL 제2조).
## 필터 맞춤 = 엔진 내보내기와 같게: 쉼표로 나눈 꼴마다 `String.matchn`(대소문자 무시, `*`는 `/`도 넘음)을 `res://` 뺀 경로·붙인 경로 둘에.

const LEDGER: String = "assets/THIRD_PARTY.md"
const PRESETS: String = "export_presets.cfg"
## 우리가 짠 코드·데이터·설정(대장 대상 아님). 나머지 확장자는 모두 자산.
const DATA_EXTS: Array[String] = ["gd", "tscn", "tres", "json", "gdshader", "gdshaderinc", "cfg", "godot", "md", "import", "uid", "remap"]
const LICENSE_EXTS: Array[String] = ["txt"]
## 이 기능 꼬리표가 있는 프리셋 = 벤치(배포 아님)
const BENCH_FEATURE: String = "bench"


## 검사 본체. base = 뿌리(끝 `/`). → {"violations": Array[Dictionary{file, line, code, detail}], "assets": 본 자산 수,
##   "licenses": 본 라이선스 글 수, "asset_files": 본 자산 경로들(PackedStringArray)}
static func check(base: String) -> Dictionary:
	var out: Dictionary = {"violations": [] as Array[Dictionary], "assets": 0, "licenses": 0, "asset_files": PackedStringArray()}
	var ledger: Dictionary = parse_ledger(FileAccess.get_file_as_string(base + LEDGER))
	var presets: Array[Dictionary] = []
	if FileAccess.file_exists(base + PRESETS):
		presets = parse_presets(FileAccess.get_file_as_string(base + PRESETS))
	var third: PackedStringArray = ledger["third_party"]
	var own: PackedStringArray = ledger["self_made"]
	var files := PackedStringArray()
	_collect(base, "", release_presets(presets), files)
	files.sort()
	out["asset_files"] = files
	out["assets"] = files.size()
	for f: String in files:
		if not covers(f, third, own):
			_add(out, f, "ASSET_NOT_IN_LEDGER", "shipped asset is not in %s (third-party row or self-made prefix)" % LEDGER)
	for p: String in third:
		var exists: bool = DirAccess.dir_exists_absolute(base + p) if p.ends_with("/") else FileAccess.file_exists(base + p)
		if not exists:
			_add(out, LEDGER, "LEDGER_ROW_DANGLING", "third-party row points at nothing: " + p)
	for p: String in own:
		if not _prefix_has_files(base, p):
			_add(out, LEDGER, "LEDGER_ROW_DANGLING", "self-made prefix matches no file: " + p)
	for p: String in license_rows(third):
		out["licenses"] = int(out["licenses"]) + 1
		for problem: String in license_export_problems(p, presets):
			_add(out, p, "LICENSE_NOT_EXPORTED", problem)
	return out


## 대장 글 → {"third_party": 첫 칸 경로들, "self_made": 첫 칸 접두어들}. 표 줄 = "| `경로` | …". "## 자체 제작" 앞 = 서드파티,
## 그 절 = 자체 제작, 다른 "## " 절(변경 이력)은 보지 않는다(PS-T08과 같은 읽기).
static func parse_ledger(text: String) -> Dictionary:
	var third := PackedStringArray()
	var own := PackedStringArray()
	var section := "third_party"
	for raw: String in text.split("\n"):
		var l := raw.strip_edges()
		if l.begins_with("## "):
			section = "self_made" if l.begins_with("## 자체 제작") else "other"
			continue
		if not l.begins_with("| `"):
			continue
		var end := l.find("`", 3)
		if end < 0:
			continue
		var cell := l.substr(3, end - 3)
		if section == "third_party":
			third.append(cell)
		elif section == "self_made":
			own.append(cell)
	return {"third_party": third, "self_made": own}


## export_presets.cfg 글 → [{name, include, exclude, features}] (프리셋 절 `[preset.N]`마다, `[preset.N.options]`는 건너뜀)
static func parse_presets(text: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var cfg := ConfigFile.new()
	if cfg.parse(text) != OK:
		return out
	for section: String in cfg.get_sections():
		if not section.begins_with("preset.") or section.ends_with(".options"):
			continue
		out.append({"name": String(cfg.get_value(section, "name", section)), "include": String(cfg.get_value(section, "include_filter", "")),
				"exclude": String(cfg.get_value(section, "exclude_filter", "")), "features": String(cfg.get_value(section, "custom_features", ""))})
	return out


## 배포 프리셋만(벤치 꼬리표 없음)
static func release_presets(presets: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for p: Dictionary in presets:
		var bench := false
		for feat: String in String(p.get("features", "")).split(",", false):
			if feat.strip_edges() == BENCH_FEATURE:
				bench = true
		if not bench:
			out.append(p)
	return out


## 엔진 내보내기와 같은 필터 맞춤(쉼표 목록 — 꼴마다 matchn, `res://` 뺀 경로와 붙인 경로 둘 다)
static func filter_hits(rel: String, filters: String) -> bool:
	for raw: String in filters.split(","):
		var f := raw.strip_edges()
		if f.is_empty():
			continue
		if rel.matchn(f) or ("res://" + rel).matchn(f):
			return true
	return false


## 대장 행(서드파티 경로 · 자체 제작 접두어)이 파일 하나를 덮는가
static func covers(file: String, third: PackedStringArray, own: PackedStringArray) -> bool:
	for p: String in third:
		if file == p or (p.ends_with("/") and file.begins_with(p)):
			return true
	for p: String in own:
		if file.begins_with(p):
			return true
	return false


## 서드파티 표에서 라이선스 글 행(`.txt` 파일 — 폴더 행은 아님)
static func license_rows(third: PackedStringArray) -> PackedStringArray:
	var out := PackedStringArray()
	for p: String in third:
		if not p.ends_with("/") and LICENSE_EXTS.has(p.get_extension().to_lower()):
			out.append(p)
	return out


## 라이선스 글 하나가 프리셋마다 내보내기에 들어가는가 → 문제 줄들(비면 모든 프리셋에 들어감). 프리셋이 하나도 없으면 문제 하나.
static func license_export_problems(rel: String, presets: Array[Dictionary]) -> PackedStringArray:
	var out := PackedStringArray()
	if presets.is_empty():
		out.append("no export preset (%s) — license text would not be exported" % PRESETS)
		return out
	for p: Dictionary in presets:
		if not filter_hits(rel, String(p["include"])):
			out.append("preset %s include_filter does not list it (non-resource files ship only through include_filter)" % String(p["name"]))
		elif filter_hits(rel, String(p["exclude"])):
			out.append("preset %s exclude_filter removes it" % String(p["name"]))
	return out


## 대장 대상 "자산" 파일인가(이름만 — 숨김 파일 아님 · 코드·데이터 확장자 아님)
static func is_asset(file_name: String) -> bool:
	if file_name.begins_with("."):
		return false
	return not DATA_EXTS.has(file_name.get_extension().to_lower())


## 배포되는가 — (배포) 프리셋 하나라도 빼지 않으면 배포(프리셋이 없으면 배포)
static func is_shipped(rel: String, presets: Array[Dictionary]) -> bool:
	if presets.is_empty():
		return true
	for p: Dictionary in presets:
		if not filter_hits(rel, String(p["exclude"])):
			return true
	return false


static func _collect(base: String, rel_dir: String, presets: Array[Dictionary], out: PackedStringArray) -> void:
	var dir := base + rel_dir
	for f: String in DirAccess.get_files_at(dir):
		var rel := rel_dir + f
		if is_asset(f) and is_shipped(rel, presets):
			out.append(rel)
	for d: String in DirAccess.get_directories_at(dir):
		if d.begins_with("."):
			continue
		var sub := rel_dir + d + "/"
		if FileAccess.file_exists(base + sub + ".gdignore") or _dir_excluded(sub, presets):
			continue
		_collect(base, sub, presets, out)


## 폴더 전체가 모든 프리셋에서 빠지는가(끝이 `*`인 꼴이 "폴더/"에 맞으면 그 아래 모든 경로에도 맞는다 — tests/* · tools/* · addons/gdUnit4/*)
static func _dir_excluded(rel_dir: String, presets: Array[Dictionary]) -> bool:
	if presets.is_empty():
		return false
	for p: Dictionary in presets:
		var hit := false
		for raw: String in String(p["exclude"]).split(","):
			var f := raw.strip_edges()
			if f.ends_with("*") and (rel_dir.matchn(f) or ("res://" + rel_dir).matchn(f)):
				hit = true
				break
		if not hit:
			return false
	return true


static func _prefix_has_files(base: String, prefix: String) -> bool:
	if FileAccess.file_exists(base + prefix):
		return true
	var dir := (base + prefix).get_base_dir() + "/"
	if not DirAccess.dir_exists_absolute(dir):
		return false
	var name_prefix := (base + prefix).get_file()
	for f: String in DirAccess.get_files_at(dir):
		if not f.begins_with(".") and not f.ends_with(".import") and not f.ends_with(".uid") and f.begins_with(name_prefix):
			return true
	for d: String in DirAccess.get_directories_at(dir):
		if not d.begins_with(".") and d.begins_with(name_prefix) and _has_any_file(dir + d + "/"):
			return true
	return false


static func _has_any_file(dir: String) -> bool:
	for f: String in DirAccess.get_files_at(dir):
		if not f.begins_with(".") and not f.ends_with(".import") and not f.ends_with(".uid"):
			return true
	for d: String in DirAccess.get_directories_at(dir):
		if not d.begins_with(".") and _has_any_file(dir + d + "/"):
			return true
	return false


static func _add(out: Dictionary, rel: String, code: String, detail: String) -> void:
	(out["violations"] as Array).append({"file": rel, "line": 0, "code": code, "detail": detail})
