class_name GodotModuleProbe
extends ModuleProbePort
## [P4 단계 0 스텁 — 구현 P4-K] ModuleProbePort 실구현(ARCHITECTURE §5.13 — 포트 그대로). FULL 프로필(CLI·CI)·월드 진입만 쓴다 —
## 부팅은 부르지 않는다(로드 = 코드 실행, BRIEF §8 B2). 호출자 책임: builtin이고 텍스트 보안 검사를 통과한 대상.
## 구현 몫: probe_scene = 로드 + SceneState 재귀(방문 집합·깊이 8)·Animation API로 씬 규칙(§3.6.2a) / probe_hook_script = get_base_script()
## 사슬에 hook_bases 경로 · is_abstract · can_instantiate · Logger 오류 수. 조립 루트 주입은 단계 3(P4-G — 지금 AppServices.module_probe = null).
## 스텁: 실패 결과(error = not_implemented) — 통과로 보이지 않게.


func probe_scene(path: String) -> SceneInspection:
	var r := SceneInspection.new()
	r.ok = false
	r.error = BokoError.make(&"not_implemented", "GodotModuleProbe.probe_scene is implemented in Phase 4", "", {"path": path})
	return r


func probe_hook_script(path: String, base_path: String) -> HookScriptProbe:
	var r := HookScriptProbe.new()
	r.error = BokoError.make(&"not_implemented", "GodotModuleProbe.probe_hook_script is implemented in Phase 4", "",
			{"path": path, "base_path": base_path})
	return r
