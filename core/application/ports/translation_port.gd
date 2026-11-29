@abstract
class_name TranslationPort
extends RefCounted
## 번역 (ARCHITECTURE §5.7, D-012, ADR-0008).
## 실구현: GodotTranslationAdapter — 카탈로그마다 Translation 객체를 만들어 TranslationServer 메인 도메인에 등록(G-9).
## 별도 TranslationDomain은 쓰지 않는다(D-034). source_id: &"core" 또는 module_id.
## 모듈을 빼면 remove_catalogs(module_id) = 그 출처의 Translation 객체만 제거.

@abstract func add_catalog(source_id: StringName, locale: String, messages: Dictionary) -> void
@abstract func remove_catalogs(source_id: StringName) -> void
@abstract func set_locale(locale: String) -> void
@abstract func get_locale() -> String
## 대체 순서: 현재 로케일 → en → ko → 키 그대로 (DATA_MODEL §3.1)
@abstract func translate(key: String, args: Dictionary = {}) -> String
@abstract func has_key(key: String, locale: String) -> bool
@abstract func loaded_locales() -> PackedStringArray
