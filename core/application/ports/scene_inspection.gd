class_name SceneInspection
extends RefCounted
## 씬 검사 결과 — ModuleSourcePort.inspect_scene()(로드 없음)과 ModuleProbePort.probe_scene()(로드)이 같은 타입을 채운다
## (ARCHITECTURE §5.5, MODULE_SYSTEM §5.2).
var ok: bool = false
var node_names: PackedStringArray = PackedStringArray()
var node_paths: PackedStringArray = PackedStringArray()      # 씬 루트 기준 경로(마커 이름 유일성·위치 검사)
var node_types: PackedStringArray = PackedStringArray()      # node_paths와 같은 순서의 클래스 이름
var has_script: bool = false
var script_paths: PackedStringArray = PackedStringArray()
var dependencies: PackedStringArray = PackedStringArray()    # 실제 대상(uid를 먼저 푼 경로)
var dependency_refs: Array[Dictionary] = []                   # ext_resource마다 {"uid", "path", "resolved"}
var rule_issues: Array[ModuleIssue] = []                      # 씬 규칙(MODULE_SYSTEM §3.6.2a) 위반. 비면 통과
var error: BokoError = null
