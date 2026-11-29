class_name SaveLoadResult
extends RefCounted
## SaveManager.load_or_create()의 결과(ARCHITECTURE §5.14.7). 필드만.
var status: StringName = &""   # &"loaded" | &"recovered_tmp" | &"recovered_backup" | &"created_new" | &"created_after_corrupt" | &"read_only_newer" | &"unavailable"(열 수 없음 — 이번 실행 저장 안 함, D-048 C-2)
var migrated_from: int = 0     # 0 = 마이그레이션 없음, 아니면 원래 schema_version
var preserved: PackedStringArray = PackedStringArray()   # 보관한 파일 이름 — 경로 아님
var read_only: bool = false
var notice_key: String = ""    # 보호자용 안내 키(해요체, D-035). 없으면 ""
var errors: Array[BokoError] = []
