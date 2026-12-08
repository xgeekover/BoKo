class_name ScriptSourceScanner
extends RefCounted
## [P4 단계 0 스텁 — 구현 P4-K(S-4 허용 문법 부분집합 · H-3)] 모듈 스크립트(.gd) **텍스트** 검사(domain — 파일·엔진 API 없음).
## 규칙 정본 = ARCHITECTURE §5.12.3(문법·S4-G1~G5) + MODULE_SYSTEM §6.4 H-3, 이름 목록 = ModuleScriptRules(module_script_rules.json).
## **로드보다 먼저** 돈다 — load()만 해도 정적 초기화가 돈다(BRIEF §8 B2). 결과 = 위반마다 SchemaIssue 하나(code = MODULE_SYSTEM §3.4.9
## SECURITY_SCRIPT_*, line = 1부터) — ModuleValidator가 파일 이름을 붙여 ModuleIssue로 옮긴다. 비면 통과.
## 스텁: 빈 목록(호출자가 아직 없다 — 부팅 G10은 P4-M·P4-K가 이 구현과 함께 켠다).


static func scan(_text: String, _rules: ModuleScriptRules) -> Array[SchemaIssue]:
	var out: Array[SchemaIssue] = []
	return out
