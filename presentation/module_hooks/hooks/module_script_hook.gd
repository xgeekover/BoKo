@abstract
class_name ModuleScriptHook
extends RefCounted
## Script Hook 뿌리(ARCHITECTURE §5.12.1 그대로 — 완성본, P4 단계 1 P4-S). 모든 Optional Script의 뿌리. 모듈 스크립트는 이것을 직접 상속하지 않고
## 아래 3종(HubPresentationHook·CutsceneHook·NpcDialogueHook) 중 하나를 상속한다. Core 호출 순서: new() → (종류별 메서드들) → Core가 참조를 놓음.
## 계층 module_hooks — module_hooks만 참조한다(ARCHITECTURE §2.4 R-9). 모듈 스크립트 규칙 = module_script_rules.json(S-4).
@abstract func get_hook_kind() -> StringName   # 3종 기반 클래스가 구현(모듈 스크립트는 구현하지 않는다)
