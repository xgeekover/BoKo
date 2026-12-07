class_name PlacementCheck
extends RefCounted
## [P3 단계 0 스텁 — 값 객체, 구현 P3-A] BlockRegistry.can_place·can_place_in_input의 결과(CODING_ENGINE §2.2·§2.5).

var ok: bool = false
var code: StringName = &""        # &"" | &"wrong_context" | &"type_mismatch" | &"bad_slot" (§4 코드와 같음)
var message_key: String = ""      # core.validate.<code>
