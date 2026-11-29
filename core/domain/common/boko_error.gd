class_name BokoError
extends RefCounted
## 오류 값 객체 (ARCHITECTURE §5.1, ADR-0028 결정 1).
## code = 문서에 적힌 값만(StringName), message = 개발자용 영어, user_message_key = 아이·보호자용 로컬라이즈 키.
## 로그·보고서에 닉네임·OS 절대 경로를 넣지 않는다(ADR-0028 결정 5) — 그 책임은 만드는 쪽에 있다.

var code: StringName = &""             # 예: &"save_corrupt", &"manifest_missing_field"
var message: String = ""               # 개발자용 영어 문장(로그)
var user_message_key: String = ""      # 아이·보호자에게 보일 로컬라이즈 키(없으면 "")
var args: Dictionary = {}              # 키 자리표시자 값
var cause: BokoError = null            # 원인 연결(없으면 null)


static func make(p_code: StringName, p_message: String, p_user_key: String = "", p_args: Dictionary = {}) -> BokoError:
	var e := BokoError.new()
	e.code = p_code
	e.message = p_message
	e.user_message_key = p_user_key
	e.args = p_args.duplicate(true)
	return e


## (P1-A 보충 — 정본 시그니처에 더한 편의 함수, PHASE1_NOTES N-03) 원인을 붙이고 자기 자신을 돌려준다.
func with_cause(p_cause: BokoError) -> BokoError:
	cause = p_cause
	return self


## 로그·테스트 비교용 직렬화(LG-T01이 개인정보 검사에 쓴다). cause는 재귀로 포함.
func to_dict() -> Dictionary:
	var d: Dictionary = {
		"code": String(code),
		"message": message,
		"user_message_key": user_message_key,
		"args": args.duplicate(true),
	}
	if cause != null:
		d["cause"] = cause.to_dict()
	return d


func _to_string() -> String:
	return "BokoError(%s: %s)" % [String(code), message]
