class_name SaveMigrator
extends SchemaMigrator
## 진행 저장(`boko.save`) 마이그레이션 사슬(DATA_MODEL §12.5 M-2, ADR-0007 결정 4).
## v1이 첫 버전이라 지금 제품 단계 함수는 없다(사슬 = 빈 사슬, current = CoreInfo.SUPPORTED_SCHEMAS 최대값).
## 새 버전을 낼 때: core/domain/save/migrations/save_v<N>_to_v<N+1>.gd에 순수 정적 함수를 두고 standard_steps()에 등록,
## CoreInfo 최대값을 올리고, tests/fixtures/saves/v<N>/ 견본을 영구히 남긴다(M-6 — SD-T11이 자동으로 줍는다).
## 테스트는 생성자에 테스트 전용 단계(예: v1→v2→v3)를 넘긴다(SD-T10·T16·T29).


func _init(p_current_version: int = CoreInfo.max_schema(SaveData.FORMAT), p_steps: Dictionary = {}) -> void:
	super(SaveData.FORMAT, p_current_version, p_steps, 1)


## 제품 사슬.
static func standard() -> SaveMigrator:
	return SaveMigrator.new(CoreInfo.max_schema(SaveData.FORMAT), standard_steps())


## 제품 단계 함수 표(버전 → Callable). v1뿐이라 비어 있다.
static func standard_steps() -> Dictionary:
	return {}
