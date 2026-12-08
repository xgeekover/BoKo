class_name CosmeticDefinition
extends RefCounted
## [P4 단계 0 — 필드만(Queen D-074 Q-P4-10), 파싱·검증 = P4] 꾸미기 정의(DATA_MODEL §11.2). P4 = 정의 파싱·검증 + 모듈 정의분 지급 기록,
## Core 카탈로그(cosmetics.json — 23종)·상점·장착 = P6.

const SLOTS: Array[StringName] = [&"hat", &"outfit", &"body_color", &"accessory"]
const SOURCES: Array[StringName] = [&"shop", &"reward", &"achievement", &"default"]

var cosmetic_id: StringName = &""       # NsId(core. 또는 module)
var slot: StringName = &""              # SLOTS
var name_key: String = ""
var icon: String = ""                   # AssetRef
var visual: Dictionary = {}             # {kind: procedural|scene, key, color, socket} 원본
var price_coins: int = -1               # 게임 코인만(D-023). −1 = null(구매 불가 — 보상 전용)
var unlock: UnlockSpec = null           # 구매·장착 조건(null = 없음)
var source: StringName = &""            # SOURCES


static func from_dict(_d: Dictionary) -> Result:
	return Result.failure_code(&"not_implemented", "CosmeticDefinition.from_dict is implemented in Phase 4")


func to_dict() -> Dictionary:
	return {}
