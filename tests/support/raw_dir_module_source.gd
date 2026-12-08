extends ResModuleSource
## [테스트 도우미 — tests/support 전용, MODULE_SYSTEM §12.2] 가져오기 하지 않는 원본 트리(`tests/fixtures/modules_text/`·`docs/module-system/examples/` —
## `.gdignore`라 ResourceLoader가 모르는 폴더)를 읽는 모듈 출처: 나열·존재 = DirAccess·FileAccess, 읽기 = 제품 ResModuleSource.read_text 그대로
## (BOM 보존·크기 한도·루트 밖 거부 같음). 씬 검사(inspect_scene)는 제품 것 그대로(P4 — not_implemented).
## **class_name 없음**(쓰는 쪽은 preload): 같은 이름 `RawDirModuleSource`는 제품 도구(tools/module_validator — P4-M, TEST_PLAN §1.4 (가))의
## 이름이라 두 번 정의하면 R-10 위반이다. P4-M이 도구 클래스를 만들면 이 파일은 그것을 재사용하도록 바꾼다(MODULE_SYSTEM §12.2
## "tools의 것과 같은 구현 재사용" — PHASE4_NOTES_S 단계 1 기록). P4 단계 1(P4-S 척추) — 시그니처 + 단순 동작.
## 사용: `const RawDir := preload("res://tests/support/raw_dir_module_source.gd")` · `RawDir.new("res://tests/fixtures/modules_text/…")`


func _init(root: String, source_id: StringName = &"raw", trust_level: StringName = &"builtin") -> void:
	super._init(root, source_id, trust_level)


## 루트 바로 아래 디렉터리(숨김 제외), 이름순 — DirAccess(가져오기 여부와 무관)
func list_module_dirs() -> PackedStringArray:
	var out := PackedStringArray()
	for name_only: String in DirAccess.get_directories_at(get_root()):
		if not name_only.begins_with("."):
			out.append(get_root().path_join(name_only))
	out.sort()
	return out


## 가져오기 하지 않는 트리라 "자산 있음" = 파일이 있음(로드 없음)
func resource_exists(path: String) -> bool:
	return raw_file_exists(path)


## dir 아래 파일(숨김·.import·.uid 제외), extensions가 비면 전부. 이름순
func list_files(dir: String, extensions: PackedStringArray, recursive: bool) -> PackedStringArray:
	var out := PackedStringArray()
	var base: String = dir.trim_suffix("/")
	if not _inside(base.path_join("x")) or not DirAccess.dir_exists_absolute(base):
		return out   # 루트 밖·없는 폴더
	var exts := PackedStringArray()
	for e: String in extensions:
		exts.append(e.trim_prefix(".").to_lower())
	_walk(base, exts, recursive, out)
	out.sort()
	return out


func _walk(dir: String, exts: PackedStringArray, recursive: bool, out: PackedStringArray) -> void:
	for f: String in DirAccess.get_files_at(dir):
		if f.begins_with(".") or f.ends_with(".import") or f.ends_with(".uid"):
			continue
		if exts.is_empty() or exts.has(f.get_extension().to_lower()):
			out.append(dir.path_join(f))
	if recursive:
		for d: String in DirAccess.get_directories_at(dir):
			if not d.begins_with("."):
				_walk(dir.path_join(d), exts, recursive, out)
