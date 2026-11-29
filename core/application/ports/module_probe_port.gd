@abstract
class_name ModuleProbePort
extends RefCounted
## 로드가 필요한 모듈 검사 (ARCHITECTURE §5.13, MODULE_SYSTEM AP-4).
## 실구현: core/infrastructure/module/godot_module_probe.gd. FULL 프로필(CLI·CI)과 런타임(월드 진입 마커 확인)만 쓴다.
## 부팅(BOOT) 검증은 이 포트를 부르지 않는다 — 씬·스크립트는 load()만 해도 코드가 돈다(BRIEF §8 B2).
## 호출자 책임: 대상이 builtin이고 보안 검사(MODULE_SYSTEM §3.6 1~3단계)를 통과했다. external 경로면 즉시 실패를 돌려준다.

## 씬을 로드해 SceneState로 노드 경로·타입을 읽는다(마커 검사). 로드 중 Logger 오류가 늘면 ok = false.
## 같은 호출이 씬 규칙(MODULE_SYSTEM §3.6.2a)을 적용해 rule_issues를 채운다 — 인스턴스화하지 않는다(재귀 — 깊이 8).
@abstract func probe_scene(path: String) -> SceneInspection
## 스크립트를 로드해 훅 계약을 확인한다: get_base_script() 사슬에 base_path가 있는가, is_abstract(), can_instantiate().
@abstract func probe_hook_script(path: String, base_path: String) -> HookScriptProbe
