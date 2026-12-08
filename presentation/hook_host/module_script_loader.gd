class_name ModuleScriptLoader
extends RefCounted
## [P4 단계 0 스텁 — 구현 P4-H] 훅 스크립트 생성(ARCHITECTURE §5.12.4 — 시그니처 그대로). trust_level != &"builtin"이면 load()를 부르지 않고 null.
## 성공 시 expected_hook 종류의 훅 인스턴스. 검사(첫 생성 때): load → is_abstract() == false · can_instantiate() · get_base_script() 사슬에
## module_script_rules.json hook_bases 경로(S-5·S-6). 실패 = null(HOOK_LOAD_FAILED는 HookHost가 보고 — 그 훅만 끈다, 모듈은 격리하지 않음).
## 스텁: 늘 null(= 훅 없음 → HookHost 기본 연출).


func instantiate(_module_root: String, _trust_level: StringName, _decl: ModuleScriptDecl,
		_expected_hook: StringName) -> ModuleScriptHook:
	return null
