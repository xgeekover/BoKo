extends RefCounted
# 시험 견본(P4-H): 훅 기반 클래스를 상속하지 않음(S-5 → 로더 bad_base / HOOK_LOAD_FAILED).


func get_hook_kind() -> StringName:
	return &"cutscene"
