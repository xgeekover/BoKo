extends Node
## 릴리스 스모크 하네스(P8-P — TEST_PLAN 7.2절 SMOKE · D-166 결정 2): 출시 바이트를 바꾸지 않고 **실행 파일 옆 override.cfg의 `[autoload]`**로 붙는
## 빌드 밖 스크립트다(선례 tools/development/check_export_uids.gd — 공식 릴리스 템플릿은 --script를 받지 않는다). smoke_release.sh가 앱 **사본** 옆에
## override.cfg를 두었다가 끝나면 지운다. 출시 패키지에는 이 파일도 override.cfg도 없다(check_release_pck.py · package_release.py가 확인).
## 하는 일: 부팅이 끝나고 **메인 메뉴가 열리기를** 기다려(부팅 그림 동안은 state=BOOT) 엔진 안에서 본 상태를 한 줄로 적고, 사람이 창을 닫은 것과 같은 알림을 보내 **정상 종료 길**로 끝낸다.
## 표식 줄: `RELEASE_SMOKE_PROBE outcome=<started|held|failed|none> state=<흐름> debug=<true|false> active=<모듈 수> total=<모듈 수>`.
## 판정은 하지 않는다 — tools/release/judge_smoke.py가 이 줄과 게임 로그를 함께 본다.

const BOOT_WAIT_MS: int = 45000    # 이 안에 메인 메뉴가 안 열리면 본 상태 그대로 적는다 — 판정이 떨어뜨린다
const SETTLE_FRAMES: int = 60
const QUIT_WAIT_MS: int = 10000

var _started_msec: int = 0
var _frames_after: int = -1
var _closing_msec: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_started_msec = Time.get_ticks_msec()


func _process(_delta: float) -> void:
	var now: int = Time.get_ticks_msec()
	if _closing_msec > 0:
		if now - _closing_msec > QUIT_WAIT_MS:
			print("RELEASE_SMOKE_PROBE quit=stuck")
			get_tree().quit(9)
		return
	var app: Node = get_parent().get_node_or_null(^"App")   # Autoload 형제(앱 셸)
	var outcome: String = String(app.call(&"get_boot_outcome")) if app != null and app.has_method(&"get_boot_outcome") else ""
	if _frames_after < 0:
		var ready: bool = outcome == "held" or outcome == "failed" or (outcome == "started" and _state(app) == "MAIN_MENU")
		if not ready and now - _started_msec < BOOT_WAIT_MS:
			return
		_frames_after = 0
	_frames_after += 1
	if _frames_after < SETTLE_FRAMES:
		return
	print(_line(app, outcome))
	_closing_msec = now
	get_parent().propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)


func _services(app: Node) -> AppServices:
	return app.call(&"get_services") as AppServices if app != null and app.has_method(&"get_services") else null


func _state(app: Node) -> String:
	var services: AppServices = _services(app)
	return String(GameState.Flow.keys()[services.game.get_state()]) if services != null and services.game != null else "none"


func _line(app: Node, outcome: String) -> String:
	var debug: String = "unknown"
	var active: int = 0
	var total: int = 0
	var services: AppServices = _services(app)
	if services != null:
		if services.platform != null:
			debug = str(services.platform.is_debug_build())
		if services.modules != null:
			for rec: ModuleRecord in services.modules.list_records():
				total += 1
				if rec.state == ModuleRecord.State.ACTIVE or rec.state == ModuleRecord.State.REGISTERED:
					active += 1
	return "RELEASE_SMOKE_PROBE outcome=%s state=%s debug=%s active=%d total=%d" % [outcome if not outcome.is_empty() else "none", _state(app), debug, active, total]
