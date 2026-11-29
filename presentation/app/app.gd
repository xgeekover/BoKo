extends Node
## Autoload `App` — 유일한 Autoload(D-029, ARCHITECTURE §4.1). `class_name`을 붙이지 않는다(Autoload 이름과 겹침).
## [P1-A 최소 자리표시] 조립(CompositionRoot.build → AppServices)·boot(main)·dev_services()·창 닫기 → game.request_quit()은
## P1-E(단계 2)가 채운다. 규칙: _ready()에서 I/O를 하지 않는다(테스트 실행 때 Autoload가 떠도 파일을 건드리지 않게).

## D-017 최소 창 크기 — project.godot에 최소 크기 설정이 없어(Godot 4.7.2 ProjectSettings 확인) 여기서 적용한다(PHASE1_NOTES N-07).
const MIN_WINDOW_SIZE := Vector2i(1280, 720)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var window: Window = get_window()
	if window != null:
		window.min_size = MIN_WINDOW_SIZE
