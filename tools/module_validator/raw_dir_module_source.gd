class_name RawDirModuleSource
extends ResModuleSource
## 모듈 검증 CLI의 `--source raw` 출처(MODULE_SYSTEM §9.1 — FileAccess·DirAccess 기반). `.gdignore` 폴더·`docs/module-system/examples/`처럼
## 가져오기 되지 않은 트리를 읽는다: 나열·존재 = DirAccess·FileAccess(가져오기 여부와 무관), 읽기 = 제품 ResModuleSource.read_text 그대로
## (BOM 보존·크기 한도·루트 밖 거부 같음). 자산 존재는 파일 존재로 대신한다(로드 없음). 씬 검사(inspect_scene)는 제품 것 그대로.
## tests/support/raw_dir_module_source.gd(P4-S 시험 도우미 — class_name 없음)와 같은 동작 — 둘 다 P4 동안 둔다(Queen D-076 Q-S8, 단계 6 합침).
## P4-M.


func _init(root: String, source_id: StringName = &"raw", trust_level: StringName = &"builtin") -> void:
	super._init(root, source_id, trust_level)


## 루트 바로 아래 디렉터리(숨김 제외), 이름순
func list_module_dirs() -> PackedStringArray:
	var out := PackedStringArray()
	if not DirAccess.dir_exists_absolute(get_root()):
		return out
	for name_only: String in DirAccess.get_directories_at(get_root()):
		if not name_only.begins_with("."):
			out.append(get_root().path_join(name_only))
	out.sort()
	return out


## 가져오기 하지 않는 트리라 "자산 있음" = 파일이 있음(로드 없음)
func resource_exists(path: String) -> bool:
	return raw_file_exists(path)


## dir 아래 파일(**숨김 포함** — P4-FS RA-09: 건너뛰면 검증기 G0가 못 본 파일을 엔진이 로드할 수 있다 · .import·.uid·.remap 옆 파일은
## 원본 트리에 있는 그대로), extensions가 비면 전부. 이름순 — 나열은 제품 ResModuleSource.raw_collect 와 같다
func list_files(dir: String, extensions: PackedStringArray, recursive: bool) -> PackedStringArray:
	var out := PackedStringArray()
	var base: String = dir.trim_suffix("/")
	if not _inside(base.path_join("x")) or not DirAccess.dir_exists_absolute(base):
		return out
	var exts := PackedStringArray()
	for e: String in extensions:
		exts.append(e.trim_prefix(".").to_lower())
	ResModuleSource.raw_collect(base, exts, recursive, out, 0)
	out.sort()
	return out
