@abstract
class_name ModuleSourcePort
extends RefCounted
## 모듈 파일 출처 (ARCHITECTURE §5.5).
## builtin: ResModuleSource("res://modules"), 향후 external: UserModuleSource("user://modules")

@abstract func get_source_id() -> StringName         # &"builtin" | &"user"
@abstract func get_trust_level() -> StringName       # &"builtin" | &"external"  (D-008)
@abstract func get_root() -> String                   # 이 소스의 루트(예: "res://modules") — 모듈 보고 `sources[].root`(v0.9.1, D-046·D-048 C-6)
@abstract func list_module_dirs() -> PackedStringArray   # 예: ["res://modules/adventure_island"]
@abstract func read_text(path: String, max_bytes: int) -> TextReadResult
## 원시 파일(JSON 등 가져오기 하지 않는 파일)
@abstract func raw_file_exists(path: String) -> bool
## 가져오기된 자산(png·glb·tscn·ogg) — 내보내기 빌드에서도 맞게 ResourceLoader.exists 기반
@abstract func resource_exists(path: String) -> bool
## 디렉터리 나열. 내보낸 빌드 = ResourceLoader.list_directory()(원래 이름을 줌 — A1 실측). 원본 트리(개발·CI) = 숨김·`.remap` 파일까지
## 원시 나열 — 모듈 원본의 `.remap`·숨김 파일을 거부하려면 보여야 한다(Queen D-086 RA-01·RA-09, ARCHITECTURE §5.5 v0.9.14).
@abstract func list_files(dir: String, extensions: PackedStringArray, recursive: bool) -> PackedStringArray
## (Core 0.2.2 — RA-08 이전 Phase 결함) dir 아래 심볼릭 링크(파일·폴더 — 따라가지 않는다)의 경로, 이름순. 검증기 G0가 링크마다
## SECURITY_FORBIDDEN_FILE_TYPE(`details.what = symlink`)를 낸다 — 링크는 검사한 글과 로드되는 글이 따로 바뀔 수 있는 우회 자리다(C0b만 막던 것을
## 런타임 관문에도 — 외부 모듈 대비). 링크를 만들 수 없는 출처(내보낸 PCK·메모리 출처)는 빈 목록 = 이 기본 구현. 링크를 만들 수 있는 출처
## (원본 트리·향후 `user://modules`)는 반드시 구현한다(MODULE_SYSTEM 2.1절)
func list_links(_dir: String) -> PackedStringArray:
	return PackedStringArray()


## 씬의 노드 이름과 스크립트 참조 여부(마커 검사·보안 검사). external은 로드 전 텍스트 검사. 로드하지 않는다.
@abstract func inspect_scene(path: String) -> SceneInspection
