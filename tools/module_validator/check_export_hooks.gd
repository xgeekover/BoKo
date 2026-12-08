extends Node
## RA-03 실측 점검(P4-FS — R-α RA-03 · Queen D-086 · MODULE_SYSTEM §3.6.1): **내보낸 릴리스 빌드(PCK — 모듈 스크립트 원문 없음, `.gdc` + 내보내기
## `.remap`)에서** 첫 월드의 오프닝 컷신 훅이 **실제 훅으로** 도는가(Core 대체 그림 카드가 아니라). U-MS-18 점검(tools/development/check_export_uids.gd)과
## 같은 길: 실행 파일 옆 override.cfg `[autoload]`가 이 파일의 절대 경로를 가리키고(내보내기에 tools/**가 없다 — 빌드 밖 파일), 시작 씬은 게임 그대로
## (main.tscn — 진짜 릴리스 부팅). 공식 릴리스 템플릿은 --script·명령줄 인수를 거부하므로 설정은 같은 override.cfg의 `[boko_hook_check]` 절:
##   out = 결과 JSON 절대 경로 · boot_wait_s(기본 60) · observe_s(기본 8 — 컷신 시작 뒤 지켜보는 시간)
## 하는 일: 부팅 결과 started 기다림 → 등록된 월드 중 hub.intro_cutscene 이 있는 첫 월드 → GameManager T5(월드맵) → T6(그 섬) → 허브의 HookHost가
##   컷신을 재생하는 동안 지켜봄 → 판정. 저장은 격리 HOME의 새 저장(첫 진입 = 오프닝).
## 판정(줄 `EXPORT_HOOK_CHECK RESULT: PASS|FAIL …`): 그 컷신 훅의 `play` 호출이 HookHost 호출 기록에 있고 · 대체 카드 경로가 아니며 · 그 훅이 꺼지지
##   않았다(HOOK_LOAD_FAILED·HOOK_RUNTIME_ERROR·HOOK_TIMEOUT 없음). 로더가 원문 없이(CI 보증) 로드한 경로·마지막 실패를 그대로 적는다.
## 개발 도구(제품 코드 아님 — tools/**, 내보내기 제외). 모듈 ID 하드코딩 없음(R-8 — 등록된 월드에서 고른다). 옛 빌드(고치기 전)에도 붙는다(has_method).

const SETTINGS: String = "boko_hook_check/"

var _args: Dictionary = {}
var _phase: int = 0
var _deadline_msec: int = 0
var _world_id: StringName = &""
var _script_id: StringName = &""
var _host: Node = null
var _report: Dictionary = {"format": "boko.export_hook_check"}
var _done: bool = false


func _ready() -> void:
	for k: String in ["out", "boot_wait_s", "observe_s"]:
		if ProjectSettings.has_setting(SETTINGS + k):
			_args[k] = ProjectSettings.get_setting(SETTINGS + k)
	_report["engine"] = Engine.get_version_info()["string"]
	_report["project_godot_present"] = FileAccess.file_exists("res://project.godot")
	_deadline_msec = Time.get_ticks_msec() + int(float(_args.get("boot_wait_s", 60.0)) * 1000.0)


func _process(_delta: float) -> void:
	if _done:
		return
	var app: Node = get_parent().get_node_or_null(^"App") if get_parent() != null else null
	match _phase:
		0:
			var outcome: String = String(app.call(&"get_boot_outcome")) if app != null and app.has_method(&"get_boot_outcome") else ""
			if outcome.is_empty():
				if Time.get_ticks_msec() > _deadline_msec:
					_finish("FAIL", "boot_timeout")
				return
			_report["boot"] = outcome
			if outcome != "started":
				_finish("FAIL", "boot_" + outcome)
				return
			var services: AppServices = app.call(&"get_services") as AppServices
			for rw: RegisteredWorld in services.worlds.list_worlds():
				if rw.world != null and rw.world.hub_intro_cutscene != &"":
					_world_id = rw.world.world_id
					_script_id = rw.world.hub_intro_cutscene
					break
			if _world_id == &"":
				_finish("FAIL", "no_world_with_intro_cutscene")
				return
			_report["world_id"] = String(_world_id)
			_report["script_id"] = String(_script_id)
			_phase = 1
			_deadline_msec = Time.get_ticks_msec() + 30000
		1:
			# 시작 전환(부팅 → 메인 메뉴)이 끝날 때까지 T5를 다시 청한다(전환 중 = transition_busy 거부)
			var services1: AppServices = app.call(&"get_services") as AppServices
			if services1.game.get_state() == GameState.Flow.WORLD_MAP:
				if services1.game.enter_world(_world_id).ok:
					_report["enter_world"] = true
					_phase = 2
					_deadline_msec = Time.get_ticks_msec() + 30000
			elif not bool(_report.get("open_world_map", false)):
				_report["open_world_map"] = services1.game.open_world_map().ok
			if _phase == 1 and Time.get_ticks_msec() > _deadline_msec:
				_finish("FAIL", "world_map_not_reached")
		2:
			var hosts: Array[Node] = get_parent().find_children("*", "HookHost", true, false)   # Autoload 부모 = 트리 뿌리(R-3)
			if not hosts.is_empty() and bool(hosts[0].call(&"is_cutscene_playing")):
				_host = hosts[0]
				_report["fallback_at_start"] = bool(_host.call(&"is_cutscene_fallback"))
				_phase = 3
				_deadline_msec = Time.get_ticks_msec() + int(float(_args.get("observe_s", 8.0)) * 1000.0)
			elif Time.get_ticks_msec() > _deadline_msec:
				_finish("FAIL", "cutscene_not_started")
		3:
			if Time.get_ticks_msec() < _deadline_msec:
				return
			_observe(app.call(&"get_services") as AppServices)


func _observe(services: AppServices) -> void:
	var calls: Array = []
	for c: Dictionary in (_host.call(&"get_call_log") as Array[Dictionary]):
		calls.append("%s.%s" % [String(c.get("script_id", "")), String(c.get("method", ""))])
	_report["hook_calls"] = calls
	_report["lines_shown"] = Array(_host.call(&"get_line_log") as PackedStringArray)
	_report["fallback_now"] = bool(_host.call(&"is_cutscene_fallback")) if bool(_host.call(&"is_cutscene_playing")) else false
	var loader: Object = _host.call(&"get_loader") as Object
	_report["loader_failure"] = loader.call(&"last_failure") if loader != null else {}
	_report["loader_loaded"] = Array(loader.call(&"get_loaded_paths")) if loader != null else []
	_report["loader_scanned"] = Array(loader.call(&"get_scanned_paths")) if loader != null else []
	_report["loader_ci_trusted"] = Array(loader.call(&"get_ci_trusted_paths")) if loader != null and loader.has_method(&"get_ci_trusted_paths") \
			else "n/a(old build)"
	var hook_issues: Array = []
	var rec: ModuleRecord = services.modules.get_record(_world_id)
	if rec != null:
		for i: ModuleIssue in rec.issues:
			if String(i.code).begins_with("HOOK_"):
				hook_issues.append("%s %s" % [String(i.code), i.message])
	_report["hook_issues"] = hook_issues
	var played: bool = calls.has("%s.play" % String(_script_id))
	var ok: bool = played and not bool(_report["fallback_at_start"]) and hook_issues.is_empty()
	_report["hook_played"] = played
	_finish("PASS" if ok else "FAIL", "hook_played" if ok else ("fallback_card" if bool(_report["fallback_at_start"]) else "hook_not_played"))


func _finish(verdict: String, reason: String) -> void:
	_done = true
	_report["verdict"] = verdict
	_report["reason"] = reason
	var line: String = "EXPORT_HOOK_CHECK RESULT: %s reason=%s world=%s script=%s fallback=%s calls=%s ci_trusted=%s loader_failure=%s" % [verdict,
			reason, String(_report.get("world_id", "-")), String(_report.get("script_id", "-")), str(_report.get("fallback_at_start", "-")),
			",".join(PackedStringArray(_report.get("hook_calls", []) as Array)), str(_report.get("loader_ci_trusted", "-")),
			str(_report.get("loader_failure", {}))]
	_report["line"] = line
	var out: String = String(_args.get("out", ""))
	if not out.is_empty():
		var f: FileAccess = FileAccess.open(out, FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify(_report, " ", false))
			f.close()
	print(line)
	get_tree().quit(0 if verdict == "PASS" else 1)
