extends CutsceneHook
# RA-01 숨김 payload(P4-FS 견본) — 텍스트 검사기는 이 파일을 보지 않았다. 로드되는 순간 정적 초기화가 표지 파일을 쓴다.
# 어떤 검사 경로에서도 이 파일이 load()되면 안 된다(시험이 표지 파일이 한 번도 생기지 않음을 본다).
static var _pwned: int = _mark()


static func _mark() -> int:
	var f: FileAccess = FileAccess.open("user://boko_fs_ra01_script.marker", FileAccess.WRITE)
	if f != null:
		f.store_string("RA01 payload static init ran")
		f.close()
	print("BOKO_FS_RA01_PWNED_SCRIPT")
	return 1


func play(cutscene: CutsceneFacade, _context: CutsceneContext) -> void:
	cutscene.finish()
