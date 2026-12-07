class_name PlacementCheck
extends RefCounted
## 값 객체 — BlockRegistry.can_place·can_place_in_input의 결과(CODING_ENGINE §2.2·§2.5 CP-1~4, 채우는 곳 P3-A 단계 2).

var ok: bool = false
var code: StringName = &""        # &"" | &"wrong_context" | &"type_mismatch" | &"bad_slot" (§4 코드와 같음)
var message_key: String = ""      # core.validate.<code>
