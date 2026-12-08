class_name SceneTextScanner
extends RefCounted
## [P4 단계 0 스텁 — 구현 P4-K] 모듈 씬·리소스(.tscn·.tres) **텍스트** 검사(domain — MODULE_SYSTEM §3.6.2 ②, 허용 목록 §3.6.2a).
## 규칙 = ModuleScriptRules.scene_rules. path = 모듈 루트 기준 파일 경로(문제의 위치·씬 밖 NodePath 판정용).
## 결과 = 위반마다 SchemaIssue 하나(code = SECURITY_SCENE_*·SECURITY_IMPORT_SCRIPT 등 §3.4.9). FULL·월드 진입의 GodotModuleProbe.probe_scene과
## 같은 씬에서 같은 문제를 내야 한다(패리티 MT-187). 스텁: 빈 목록.


static func scan(_path: String, _text: String, _rules: ModuleScriptRules) -> Array[SchemaIssue]:
	var out: Array[SchemaIssue] = []
	return out
