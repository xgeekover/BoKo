@abstract
class_name ModuleScriptHook
extends RefCounted
## [P4 단계 0 — ARCHITECTURE §5.12.1 그대로(ModuleScriptLoader.instantiate 반환 타입이라 먼저 둔다). 나머지 훅 3종·파사드 3종·
## HubProgressView = 단계 1 P4-S 완성본] 모든 Optional Script의 뿌리. 모듈 스크립트는 이것을 직접 상속하지 않고 3종 중 하나를 상속한다.
## Core 호출 순서: new() → (종류별 메서드들) → Core가 참조를 놓음
@abstract func get_hook_kind() -> StringName   # 3종 기반 클래스가 구현(모듈 스크립트는 구현하지 않는다)
