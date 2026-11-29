class_name SettingsMigrator
extends SchemaMigrator
## 설정(`boko.settings`) 마이그레이션 사슬(DATA_MODEL §12.5 M-8 — 저장과 같은 규칙). v1뿐이라 제품 단계 함수는 없다.


func _init(p_current_version: int = CoreInfo.max_schema(SettingsData.FORMAT), p_steps: Dictionary = {}) -> void:
	super(SettingsData.FORMAT, p_current_version, p_steps, 1)


static func standard() -> SettingsMigrator:
	return SettingsMigrator.new(CoreInfo.max_schema(SettingsData.FORMAT), {})
