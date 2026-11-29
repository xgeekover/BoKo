class_name ModuleCandidate
extends RefCounted
## DependencyResolver 입력(값, MODULE_SYSTEM §5.4). 검증을 마친 모든 모듈 — 자기 오류가 있는 것도 "설치는 된" 것으로 본다.
## 위치 = domain/module(정본 표는 application/module이지만 domain의 DependencyResolver 시그니처가 이 타입을 쓴다 — N-D02).
var module_id: StringName = &""
var version: SemVer = null              # 못 읽었으면 null
var trust_level: StringName = &""       # 출처가 정한 실제 값
var dependencies: Array[ModuleDependency] = []
var has_own_errors: bool = false


static func make(p_module_id: StringName, p_version: SemVer, p_trust: StringName, p_deps: Array[ModuleDependency],
		p_has_errors: bool) -> ModuleCandidate:
	var c := ModuleCandidate.new()
	c.module_id = p_module_id
	c.version = p_version
	c.trust_level = p_trust
	c.dependencies = p_deps.duplicate()
	c.has_own_errors = p_has_errors
	return c
