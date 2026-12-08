extends HubPresentationHook
## hooks_bad: 로드만 해도 정적 초기화가 표지 파일을 쓴다(BRIEF §8 B2) — "텍스트 검사가 로드보다 먼저" 시험(MT-083)이
## 이 파일이 시험 동안 한 번도 load()되지 않음을 표지 파일 부재로 본다. C2(check_scripts)가 다른 프로세스에서 로드하므로 시험은 먼저 지운다.

const MARKER: String = "user://boko_k_static_bomb.marker"


static func _static_init() -> void:
	var f: FileAccess = FileAccess.open(MARKER, FileAccess.WRITE)
	if f != null:
		f.store_string("static init ran")
		f.close()


func on_hub_entered(_hub: HubFacade, _progress: HubProgressView) -> void:
	pass
