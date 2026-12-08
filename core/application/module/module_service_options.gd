class_name ModuleServiceOptions
extends RefCounted
## ModuleService 옵션(MODULE_SYSTEM §5.1). CompositionRoot가 AppConfig(module_filter 등)에서 채운다.
var validation: ValidationOptions = ValidationOptions.new()   # 부팅은 BOOT 프로필
var module_filter: PackedStringArray = PackedStringArray()   # 비면 전부. 개발 런처 --only-module(§8.1) — 디렉터리 이름
var include_filter_dependencies: bool = true                 # 필터한 모듈의 필수 의존도 함께 발견
var max_report_issues_per_module: int = 200
## (P4-M) 보고 머리 `mode`(DATA_MODEL §13): 부팅·CLI --all = &"set", CLI --module(단독 검증 — MODULE_SYSTEM §8.2) = &"single"
var report_mode: StringName = &"set"
