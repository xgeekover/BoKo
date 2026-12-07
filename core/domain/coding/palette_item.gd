class_name PaletteItem
extends RefCounted
## [P3 단계 0 스텁 — 값 객체, 구현 P3-A] 화면에 보일 팔레트 항목 하나(CODING_ENGINE §2.2·§2.6, BlockRegistry.build_palette).

var block_id: StringName = &""
var category: StringName = &""
var preset_params: Dictionary = {}    # 예: function_call → {"function_id": "f1"}
var enabled: bool = false             # false면 회색 + 이유
var disabled_reason_key: String = ""  # core.editor.palette.<reason>
var remaining: int = -1               # block_limits 남은 개수, -1 = 제한 없음
var is_dynamic: bool = false          # 프로그램 내용에 따라 생긴 항목(함수 부르기 등)
