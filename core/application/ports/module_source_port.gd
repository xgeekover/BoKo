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
## 디렉터리 나열. 구현은 ResourceLoader.list_directory()(원래 이름을 줌 — A1 실측). DirAccess 금지(내보낸 빌드에서 .import/.remap 이름).
@abstract func list_files(dir: String, extensions: PackedStringArray, recursive: bool) -> PackedStringArray
## 씬의 노드 이름과 스크립트 참조 여부(마커 검사·보안 검사). external은 로드 전 텍스트 검사. 로드하지 않는다.
@abstract func inspect_scene(path: String) -> SceneInspection
