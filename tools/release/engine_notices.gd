extends SceneTree
## 엔진이 스스로 내놓는 저작권 · 라이선스 정보를 JSON으로 적는다(ADR-0027 결정 8 — 패키지 고지 글의 엔진 몫, P8-P).
## Engine.get_license_text() · get_copyright_info() · get_license_info()만 옮긴다 — 글을 고치거나 고르지 않는다(고르기 · 빠짐 검사는 make_notices.py).
## 사용: godot --headless --path <프로젝트> --script res://tools/release/engine_notices.gd -- --out <JSON 절대 경로>
## 끝 줄: `ENGINE_NOTICES RESULT: PASS|FAIL …`. 개발 도구 — tools/*라 내보낸 게임에 들어가지 않는다(check_release_pck.py가 확인).


func _init() -> void:
	var out: String = ""
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var i: int = args.find("--out")
	if i >= 0 and i + 1 < args.size():
		out = args[i + 1]
	if out.is_empty():
		print("ENGINE_NOTICES RESULT: FAIL usage")
		quit(2)
		return
	var data: Dictionary = {
		"format": "boko.engine_notices",
		"engine": Engine.get_version_info()["string"],
		"license_text": Engine.get_license_text(),
		"copyright_info": Engine.get_copyright_info(),
		"license_info": Engine.get_license_info(),
	}
	var f := FileAccess.open(out, FileAccess.WRITE)
	if f == null:
		print("ENGINE_NOTICES RESULT: FAIL cannot_write")
		quit(1)
		return
	f.store_string(JSON.stringify(data, " ", true))
	f.close()
	print("ENGINE_NOTICES RESULT: PASS components=%d licenses=%d" % [(data["copyright_info"] as Array).size(), (data["license_info"] as Dictionary).size()])
	quit(0)
