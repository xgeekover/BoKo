extends SceneTree
## 릴리스 흐름 하네스의 대본 묶음 만들기(run_release_flow.sh) — 저장소의 대본 폴더와 ui_check.gd만 원문 그대로 담는다. 출시 패키지에는 들어가지 않는다.
## 사용: godot --headless --path . --script res://tools/release/make_flow_pack.gd -- <만들 pck>

const DIR: String = "res://tools/development/auto_playcheck"


func _init() -> void:
	var out: String = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else ""
	var pack := PCKPacker.new()
	var ok: bool = out != "" and pack.pck_start(out) == OK
	var count: int = 0
	var files: Array[String] = ["res://tools/development/ui_check.gd", "res://tools/development/ui_check.gd.uid"]
	for f: String in DirAccess.get_files_at(DIR):
		if f.ends_with(".gd") or f.ends_with(".gd.uid"):
			files.append(DIR.path_join(f))
	for f: String in files:
		ok = ok and pack.add_file(f, f) == OK
		count += 1
	ok = ok and pack.flush() == OK
	print("FLOW_PACK RESULT: %s files=%d" % ["PASS" if ok else "FAIL", count])
	quit(0 if ok else 1)
