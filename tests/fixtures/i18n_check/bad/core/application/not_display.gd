extends RefCounted
# 표시 지점이 아닌 리터럴(로그·오류 메시지·ID·경로·JSON 키)은 위반이 아니다 — 이 파일의 기대 위반 1개(맨 아래 tr).

const PATH := "res://localization/ko/ui.json"
var _logger: Variant = null


func work(data: Dictionary) -> String:
	var code := &"save_write_failed"
	var message := "write failed for slot"
	var name_key: String = data.get("title_key", "core.ui.run")
	print("debug only: %s" % message)
	var err := {"code": code, "message": "Plain English for developers"}
	if err.is_empty():
		return PATH
	return name_key + tr("Save failed")
