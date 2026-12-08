class_name EditorSfx
extends Node
## 편집기 효과음(P4-R 단계 3 — GAME_DESIGN §10.2 · UI_UX_SPEC §6.14 표 "소리 키"): BlockEditor.sfx_cue(종류)만 보고 셸 AudioManager.play_sfx(core.sfx.*)를
## 부른다 — 소리 파일·버스·풀·음량 표는 AudioManager 몫, 이 노드는 "언제"만(ExploreSfx와 같은 꼴). AudioManager가 없으면(시험·F6) 소리 없이 기록만.
## 종류 → 키(GAME_DESIGN §10.2 이름 — UI_UX_SPEC §6.14의 soft_bonk·poof·rewind는 같은 뜻의 다른 이름, 정본 동기화 요청 메모 N-R):
##   pick 블록 집기 · snap 블록 끼움(탭 추가 포함) · reject 놓을 수 없음·한도 · delete 블록 빼기 · param 숫자 칩 바꾸기 · undo 되돌리기·다시하기.
## 모든 소리는 시각 반응과 함께 나온다(소리를 꺼도 화면만으로 알 수 있다 — REQ-UI-806).

const KEYS: Dictionary = {
	&"pick": &"core.sfx.block_pick",
	&"snap": &"core.sfx.block_snap",
	&"reject": &"core.sfx.block_reject",
	&"delete": &"core.sfx.block_delete",
	&"param": &"core.sfx.param_change",
	&"undo": &"core.sfx.rewind",
}
const LOG_MAX: int = 64

var _editor: BlockEditor = null
var _audio: AudioManager = null
var _log: Array[StringName] = []


func _init() -> void:
	name = "EditorSfx"


func bind(editor: BlockEditor) -> void:
	_editor = editor
	if editor != null and not editor.sfx_cue.is_connected(_on_cue):
		editor.sfx_cue.connect(_on_cue)


func set_audio(audio: AudioManager) -> void:
	_audio = audio


## 낸(또는 낼) 소리 키 기록(시험·진단 — 최근 64개)
func get_log() -> Array[StringName]:
	return _log.duplicate()


func _on_cue(kind: StringName) -> void:
	var key: StringName = KEYS.get(kind, &"")
	if key == &"":
		return
	_log.append(key)
	if _log.size() > LOG_MAX:
		_log.remove_at(0)
	if _audio != null:
		_audio.play_sfx(key)
