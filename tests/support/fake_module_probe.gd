class_name FakeModuleProbe
extends ModuleProbePort
## [테스트 대역 — tests/support 전용, ARCHITECTURE §4.5 · MODULE_SYSTEM §12.2] ModuleProbePort 가짜: probe_scene()·probe_hook_script()가 돌려줄
## SceneInspection·HookScriptProbe를 경로마다 주입한다. 아무것도 로드하지 않는다. 호출을 차례대로 기록한다(calls — {method, path, base_path}).
## 주입하지 않은 경로 = 기본 결과: 씬 ok = default_scene_ok(노드 없음), 훅 스크립트 = 통과(loaded·extends_base·can_instantiate true, 추상 아님).
## P4 단계 1(P4-S 척추) — 시그니처 + 단순 동작. 쓰는 곳: P4-M(F1·F2)·P4-K(로드 검사 흐름)·P4-T(오류 표 시험).

var scenes: Dictionary = {}          # path → SceneInspection
var hook_scripts: Dictionary = {}    # path → HookScriptProbe
var default_scene_ok: bool = true
var calls: Array[Dictionary] = []


func probe_scene(path: String) -> SceneInspection:
	calls.append({"method": &"probe_scene", "path": path, "base_path": ""})
	if scenes.has(path):
		return scenes[path]
	var s := SceneInspection.new()
	s.ok = default_scene_ok
	return s


func probe_hook_script(path: String, base_path: String) -> HookScriptProbe:
	calls.append({"method": &"probe_hook_script", "path": path, "base_path": base_path})
	if hook_scripts.has(path):
		return hook_scripts[path]
	var p := HookScriptProbe.new()
	p.loaded = true
	p.extends_base = true
	p.is_abstract = false
	p.can_instantiate = true
	return p


# --- 테스트 편의 ---
## 씬 결과 주입: node_names·node_types(같은 차례)·rule_issues 선택
func set_scene(path: String, ok: bool, node_names: PackedStringArray = PackedStringArray(),
		node_types: PackedStringArray = PackedStringArray(), rule_issues: Array[ModuleIssue] = []) -> SceneInspection:
	var s := SceneInspection.new()
	s.ok = ok
	s.node_names = node_names
	s.node_paths = node_names.duplicate()
	s.node_types = node_types
	s.rule_issues = rule_issues
	scenes[path] = s
	return s


## 훅 스크립트 결과 주입(S-5·S-6 실패 사례)
func set_hook_script(path: String, loaded: bool, extends_base: bool, is_abstract: bool = false,
		can_instantiate: bool = true) -> HookScriptProbe:
	var p := HookScriptProbe.new()
	p.loaded = loaded
	p.extends_base = extends_base
	p.is_abstract = is_abstract
	p.can_instantiate = can_instantiate
	hook_scripts[path] = p
	return p


## 그 메서드 호출 수
func count(method: StringName) -> int:
	var n: int = 0
	for c: Dictionary in calls:
		if c["method"] == method:
			n += 1
	return n
