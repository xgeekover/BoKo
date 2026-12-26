class_name ProfileCard
extends RefCounted
## 고르기 화면의 놀이 친구 카드 하나(0.6.0 — ADR-0031). ProfileService.list_cards()가 저장에서 만든다 — 카드만의 파일은 없다(저장과 어긋날 것이 없다).

var profile: StringName = &""
var nickname: String = ""                  # 없으면 "" — 화면이 "친구 n"으로 적는다
var stars: int = 0
var stages_done: int = 0
var loadout: Dictionary = {}               # slot(String) → cosmetic_id(입은 것만)
var last_played_unix: int = 0
var is_current: bool = false
var readable: bool = true                  # 거짓 = 저장 파일을 읽지 못함(고르면 SaveManager가 백업으로 되살려 본다)


## "친구 n"의 n
func number() -> int:
	return SaveFileNames.PROFILE_IDS.find(profile) + 1
