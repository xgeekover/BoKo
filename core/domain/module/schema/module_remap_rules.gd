class_name ModuleRemapRules
extends RefCounted
## 엔진 경로 remap(`<p>.remap`) 판정 — 텍스트만(P4-FS — R-α RA-01·RA-03, Queen D-086 · MODULE_SYSTEM §3.6.1·§6.3). 파일 존재 확인·읽기는
## 호출자(ModuleScriptLoader · GodotModuleProbe)가 한다(이 계층은 파일을 열지 않는다).
## 엔진은 `load(p)` 때 `p.remap` 이 있으면 그 `path=` 의 **다른 파일**을 로드한다(_path_remap — 캐시 모드와 무관). 텍스트 검사기는 `p` 의 글을
## 읽으므로 둘이 갈라진다.
##   · 원본 트리(편집기·CI·개발 실행): `.remap` 이 있으면 언제나 문제 — 검사한 글 ≠ 로드할 글(C0b REMAP_FILE · G0 SECURITY_FORBIDDEN_FILE_TYPE와
##     같은 규칙의 런타임 겹 방어).
##   · 내보낸 빌드(PCK): 내보내기 도구가 쓴 꼴 그대로일 때만 받는다 — 파일 전체 = `[remap]` · 빈 줄 · `path="<대상>"` 한 줄(다른 키·두 번째
##     path 없음 — 엔진은 첫 path 를 쓰므로 꼴이 다르면 거부), 대상 = 스크립트 `x.gd` → 같은 폴더 `x.gdc`(script_export_mode 2) ·
##     씬·리소스 `x.tscn`/`x.tres` → `res://.godot/exported/<숫자>/export-<md5 32자>-x.scn|res`(실측 — 단계 6 `--export-pack` 목록).

const SCRIPT_EXT: String = "gd"
const EXPORTED_DIR: String = "res://.godot/exported/"
## 숨김 이름 규칙의 유일한 예외(Queen D-088 — Q-FS1): macOS Finder 폴더 메타데이터. **정확히 이 글자**인 파일(경로의 마지막 마디)만 조용히
## 건너뛴다(문제 0·경고 0) — 엔진에 이 이름을 불러올 로더가 없어(확장자 미인식) payload가 될 수 없다. 대소문자 변형·접두어(`._*` AppleDouble)·
## 이 이름의 폴더·`.gdignore`는 그대로 숨김(거부). `.remap` 규칙과 무관(그대로 거부). C0b(tools/ci/pre_import_check.py)도 같은 상수 — 대조 시험.
## 쓰는 곳 = 검증기 G0 · 원본 트리 나열(ResModuleSource) · 훅 로더 경로 · 프로브 로드 전 관문(모두 has_hidden_segment)
const IGNORED_OS_FILE: String = ".DS_Store"


## 모듈 루트 기준 경로에 숨김(점으로 시작) 마디가 있는가 — 마지막 마디가 정확히 IGNORED_OS_FILE 인 파일은 숨김으로 치지 않는다(D-088)
static func has_hidden_segment(rel: String) -> bool:
	var segs: PackedStringArray = rel.split("/")
	for i: int in range(segs.size()):
		if segs[i].begins_with(".") and not (i == segs.size() - 1 and segs[i] == IGNORED_OS_FILE):
			return true
	return false


## 조용히 건너뛰는 파일인가(마지막 마디 = IGNORED_OS_FILE 이고 그 위에 숨김 마디가 없음)
static func is_ignored_os_file(rel: String) -> bool:
	return rel.get_file() == IGNORED_OS_FILE and not has_hidden_segment(rel)


## 문제 설명(없으면 ""). path = 로드하려는 원래 경로, remap_text = `path + ".remap"` 파일의 글(호출자가 읽음 — 있을 때만 부른다)
static func problem(path: String, remap_text: String, exported_build: bool) -> String:
	if not exported_build:
		return "path remap next to %s (the engine would load another file than the one checked)" % path.get_file()
	var lines: PackedStringArray = remap_text.replace("\r\n", "\n").strip_edges().split("\n")
	if lines.size() != 3 or lines[0] != "[remap]" or lines[1] != "" or not lines[2].begins_with("path=\"") \
			or not lines[2].ends_with("\"") or lines[2].length() < 8:
		return "path remap of %s is not in the exporter's form" % path.get_file()
	var target: String = lines[2].substr(6, lines[2].length() - 7)
	if target.contains("\"") or not canonical_target(path, target):
		return "path remap of %s points to \"%s\" (not the exported form of this file)" % [path.get_file(), target]
	return ""


## 내보내기 도구가 이 경로에 쓰는 대상인가
static func canonical_target(path: String, target: String) -> bool:
	var ext: String = path.get_extension().to_lower()
	if ext == SCRIPT_EXT:
		return target == path.get_basename() + ".gdc"
	if ext != "tscn" and ext != "tres":
		return false
	if not target.begins_with(EXPORTED_DIR):
		return false
	var rest: PackedStringArray = target.substr(EXPORTED_DIR.length()).split("/")
	if rest.size() != 2 or rest[0].is_empty() or not rest[0].is_valid_int():
		return false
	var tail: String = "-%s.%s" % [path.get_file().get_basename(), "scn" if ext == "tscn" else "res"]
	var file: String = rest[1]
	if not file.begins_with("export-") or not file.ends_with(tail):
		return false
	var digest: String = file.substr("export-".length(), file.length() - "export-".length() - tail.length())
	return digest.length() == 32 and digest.is_valid_hex_number()
