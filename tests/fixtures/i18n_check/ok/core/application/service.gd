extends RefCounted
# 키+인수만 넘기는 application 코드(위반 0) — ADR-0008 결정 5.


func failure_key() -> Dictionary:
	return {"user_message_key": "core.ui.toast.save_failed", "args": {}, "message": "save write failed (developer text)"}
