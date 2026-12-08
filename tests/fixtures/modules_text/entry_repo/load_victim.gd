extends RefCounted
# RA-06 표지(P4-FS 견본) — 진입 씬 entry_exec/scenes/hub.tscn 의 값 Resource("…")가 씬 로드 때 이 스크립트를 로드한다(E-K1).
# 정적 초기화가 표지 파일을 쓴다 — 허브 입구 관문이 진입 씬 load()보다 먼저면 한 번도 생기지 않는다.
static var _marked: int = _mark()


static func _mark() -> int:
	var f: FileAccess = FileAccess.open("user://boko_fs_ra06_entry.marker", FileAccess.WRITE)
	if f != null:
		f.store_string("RA06 entry scene was loaded before the gate")
		f.close()
	print("BOKO_FS_RA06_ENTRY_LOADED")
	return 1
