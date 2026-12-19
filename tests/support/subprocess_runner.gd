class_name SubprocessRunner
extends RefCounted
## [테스트 도우미 — tests/support 전용] 하위 프로세스를 외부 시간 제한(tools/ci/to, perl) 안에서 돌린다.
## LC-T14·T31·T32(임시 프로젝트 --import), PS-T12(check_brand.sh), PS-T15(엔진 파일 로그), SELF(judge_ci.py)가 쓴다.
## macOS·Linux 전용(perl·/usr/bin/env). Windows 대응은 P8(run_ci.ps1과 함께).


static func repo_root() -> String:
	return ProjectSettings.globalize_path("res://").trim_suffix("/")


static func godot_bin() -> String:
	return OS.get_executable_path()


## → {"exit": int, "output": String}. env 값은 하위 프로세스 환경에 더한다(예: HOME 격리).
static func run(argv: PackedStringArray, timeout_s: int, env: Dictionary = {}) -> Dictionary:
	var args := PackedStringArray()
	for k: String in env.keys():
		args.append("%s=%s" % [k, String(env[k])])
	args.append("/usr/bin/perl")
	args.append(repo_root() + "/tools/ci/to")
	args.append(str(timeout_s))
	args.append_array(argv)
	var out: Array = []
	var code: int = OS.execute("/usr/bin/env", args, out, true)
	var text := ""
	for chunk: Variant in out:
		text += String(chunk)
	return {"exit": code, "output": text}


## user:// 아래 테스트 전용 폴더를 비우고 만든다(DT-5). 절대 경로를 돌려준다.
static func fresh_dir(user_rel: String) -> String:
	var dir_path := ProjectSettings.globalize_path("user://" + user_rel)
	remove_tree(dir_path)
	DirAccess.make_dir_recursive_absolute(dir_path)
	return dir_path


## 폴더 통째 지우기 — **숨은 파일 · 폴더 포함**(격리 HOME `.config` · `.local` 등 — P7-K 변경 요청 6: `get_files_at` · `get_directories_at`은
## 숨은 것을 빼서 폴더가 남았다). 링크는 따라가지 않고 링크만 지운다(링크 너머 폴더를 비우지 않게 — test_p5_f2_symlink_gate.gd와 같은 꼴).
static func remove_tree(dir_path: String) -> void:
	if not DirAccess.dir_exists_absolute(dir_path):
		return
	var da: DirAccess = DirAccess.open(dir_path)
	if da == null:
		return
	da.include_hidden = true
	for f: String in da.get_files():
		da.remove(f)
	for d: String in da.get_directories():
		if da.is_link(d):
			da.remove(d)
		else:
			remove_tree(dir_path.path_join(d))
	DirAccess.remove_absolute(dir_path)


## 폴더 통째 복사(숨김 파일 포함). src·dst는 절대 경로 또는 res://.
static func copy_tree(src: String, dst: String) -> void:
	DirAccess.make_dir_recursive_absolute(dst)
	for f: String in DirAccess.get_files_at(src):
		DirAccess.copy_absolute(src.path_join(f), dst.path_join(f))
	for d: String in DirAccess.get_directories_at(src):
		copy_tree(src.path_join(d), dst.path_join(d))


static func lines_with_prefix(text: String, prefix: String) -> PackedStringArray:
	var out := PackedStringArray()
	for l: String in text.split("\n"):
		var s := l.strip_edges()
		if s.begins_with(prefix):
			out.append(s)
	return out
