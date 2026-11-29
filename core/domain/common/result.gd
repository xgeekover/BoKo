class_name Result
extends RefCounted
## 값이 있는 요청의 결과 (ARCHITECTURE §5.1, §5.14.0 "오류" 행, ADR-0028 결정 1).
## 실패는 예외·push_error가 아니라 이 반환값으로 알린다.

var ok: bool = false
var value: Variant = null
var error: BokoError = null
var warnings: Array[BokoError] = []


static func success(p_value: Variant = null) -> Result:
	var r := Result.new()
	r.ok = true
	r.value = p_value
	return r


static func failure(p_error: BokoError) -> Result:
	var r := Result.new()
	r.ok = false
	if p_error == null:
		r.error = BokoError.make(&"internal_error", "Result.failure() called without an error")
	else:
		r.error = p_error
	return r


## (P1-A 보충 — PHASE1_NOTES N-03) 정본 문서의 줄임 표기 `Result.failure(&"code")`를 타입 안전하게 쓰는 편의 함수.
## `failure(p_error: BokoError)` 시그니처는 그대로 두고 더하기만 했다.
static func failure_code(p_code: StringName, p_message: String = "", p_user_key: String = "", p_args: Dictionary = {}) -> Result:
	return failure(BokoError.make(p_code, p_message, p_user_key, p_args))


## 경고를 덧붙이고 자기 자신을 돌려준다(연쇄 호출용).
func add_warning(p_warning: BokoError) -> Result:
	if p_warning != null:
		warnings.append(p_warning)
	return self


## 실패이고 코드가 같은가(테스트·호출자 분기용).
func has_error_code(p_code: StringName) -> bool:
	return not ok and error != null and error.code == p_code


func to_dict() -> Dictionary:
	var w: Array = []
	for item: BokoError in warnings:
		w.append(item.to_dict())
	var d: Dictionary = {"ok": ok, "warnings": w}
	if error != null:
		d["error"] = error.to_dict()
	return d
