extends RefCounted
## [테스트 도우미 — class_name 없음, preload로 쓴다] 실제 셸(main.tscn + Autoload App.boot)을 TestServices로 띄운다.
## 제품 부팅 경로(App.boot → §6.1 순서 → SceneManager S1~S7 → 메인 메뉴)를 그대로 돌고, 포트만 대역/테스트 루트다.
## 전환 연출 길이는 0(SceneManager.transition_time_scale = 0 — 같은 S1~S7 순서, 덮개 즉시).
## 쓰는 쪽: tests/integration/{app,scene,save,localization,logging}/·tests/ui/. 끝에 반드시 close().
## **기본 저장 = "첫 실행을 마친 저장"**(P4-I1 — Queen D-084 묶음 A): 화면 표에 `first_run`이 생겨(P4-U) 저장 없는 셸은 메인 메뉴 위에 첫 실행 화면을
##   띄운다(OD-21·WF-01 — 제품이 맞다). 셸 시험의 뜻은 "첫 실행을 마친 아이의 메인 메뉴"라, 부팅 전에 저장 문서 하나(진행 없음 + `ui_state.tutorial_done
##   = true` — GameManager.is_first_run()의 둘째 조건, DATA_MODEL §12.3)를 저장소에 둔다(진행이 없으니 「이어하기」 없음 — 메인 메뉴 모양은 예전 그대로).
##   넘긴 save_storage도 그 저장 문서가 없으면(PRIMARY·BACKUP·TEMP 모두) 같은 문서를 둔다 — 이미 있으면(견본·손상 저장·다시 조립) 손대지 않는다.
##   **첫 실행을 보는 시험만** overrides `"first_run": true`(빈 저장 — 제품 첫 실행 그대로). `"services"`를 넘기면 저장도 시험이 쥔다(건드리지 않음).

const MAIN_SCENE: String = "res://presentation/app/main.tscn"
## overrides 키 — true면 빈 저장(첫 실행 화면을 보는 시험)
const FIRST_RUN_KEY: String = "first_run"
const TEST_SCENE: String = "res://presentation/app/debug/test_scene.tscn"
## idle() 상한 = 벽시계(Q-D4 — P3-H): 프레임 수(옛 600)는 headless 프레임이 아주 빨라 다른 작업으로 CPU가 바쁠 때 부팅·씬 로딩(스레드)보다
## 먼저 닳았다(screen_tour.gd SETTLE_MAX_MS와 같은 실측). 기대는 그대로 — 넘으면 push_error(시험 실패)
const IDLE_MAX_MS: int = 30000

var suite: Node = null
var app: Node = null
var main: Node = null
var services: AppServices = null
var mem_log: MemoryLogSink = null


## overrides = TestServices.build() 키. 기본으로 real_catalogs·real_assets = true, log = 새 MemoryLogSink.
## + "window_size"(Vector2i — 셸 전용, 부팅 전에 UIManager.window_size_override로: headless 창은 1280×720 고정이라 다른 창 크기의
##   D-036 배율·레이아웃 모드를 보려면 이것으로 — IT-SL-02 B-12)
func open(p_suite: Node, overrides: Dictionary = {}, wait_menu: bool = true) -> void:
	suite = p_suite
	app = suite.get_tree().root.get_node_or_null(^"App")
	assert(app != null, "Autoload App must exist in the test tree")
	var o: Dictionary = overrides.duplicate()
	if not o.has("real_catalogs"):
		o["real_catalogs"] = true
	if not o.has("real_assets") and not o.has("assets"):
		o["real_assets"] = true
	mem_log = o.get("log", null) as MemoryLogSink
	if mem_log == null:
		mem_log = MemoryLogSink.new()
		o["log"] = mem_log
	services = o.get("services", null) as AppServices
	if services == null:
		if not bool(o.get(FIRST_RUN_KEY, false)):
			seed_first_run_done(o)
		o.erase(FIRST_RUN_KEY)
		services = TestServices.build(o)
	main = (load(MAIN_SCENE) as PackedScene).instantiate()
	main.set(&"auto_boot", false)
	if o.has("window_size"):
		(main.get_node(^"UIRoot") as UIManager).window_size_override = o["window_size"] as Vector2i
	suite.add_child(main)
	(main.call(&"scene_manager") as SceneManager).transition_time_scale = 0.0
	app.call(&"boot", main, services)
	if wait_menu:
		await idle()


## "첫 실행을 마친 저장" 문서(진행 없음 + ui_state.tutorial_done = true, 그 밖은 §12.3 기본값). extra_ui_state = ui_state에 더할 값
## (예: 본 블록·본 안내 — 시험 준비)
static func first_run_done_text(now_unix: int, extra_ui_state: Dictionary = {}) -> String:
	var d: SaveData = SaveData.create_default(now_unix)
	d.ui_state = {"tutorial_done": true}
	d.ui_state.merge(extra_ui_state, true)
	return JSON.stringify(d.to_dict(), "  ")


## overrides(TestServices 키)의 저장소에 "첫 실행을 마친 저장"을 둔다 — 저장소가 없으면 기본과 같은 InMemorySaveStorage(같은 시계)를 만들어 넣고,
## 그 저장소에 저장 문서(PRIMARY·BACKUP·TEMP)가 하나라도 있으면 아무것도 하지 않는다. 두었으면 true
static func seed_first_run_done(o: Dictionary) -> bool:
	var clock: ClockPort = o.get("clock", null) as ClockPort
	if clock == null:
		clock = FakeClock.new()
		o["clock"] = clock
	var storage: SaveStoragePort = o.get("save_storage", null) as SaveStoragePort
	if storage == null:
		storage = InMemorySaveStorage.new(clock)
		o["save_storage"] = storage
	var text: String = first_run_done_text(clock.unix_now())
	if storage is InMemorySaveStorage:
		var mem := storage as InMemorySaveStorage
		for copy: int in [SaveStoragePort.Copy.PRIMARY, SaveStoragePort.Copy.BACKUP, SaveStoragePort.Copy.TEMP]:
			if mem.has_file(SaveFileNames.copy_name(SaveManager.DOC, copy)):
				return false
		mem.put_text(SaveManager.DOC, SaveStoragePort.Copy.PRIMARY, text)   # "디스크"에 이미 있던 파일 — 저장소 기록(ops)에 남지 않음
		return true
	if storage.exists(SaveManager.DOC, SaveStoragePort.Copy.PRIMARY) or storage.exists(SaveManager.DOC, SaveStoragePort.Copy.BACKUP) \
			or storage.exists(SaveManager.DOC, SaveStoragePort.Copy.TEMP):
		return false
	return storage.write_text_atomic(SaveManager.DOC, text, SaveStoragePort.FP_ABSENT) == OK


## 전환이 끝나고(GameManager·SceneManager 모두) 지연 해제가 끝날 때까지 프레임을 돌린다.
func idle(extra_frames: int = 2) -> void:
	var t0: int = Time.get_ticks_msec()
	while services.game.is_transitioning() or scenes().is_transitioning():
		await suite.get_tree().process_frame
		if Time.get_ticks_msec() - t0 > IDLE_MAX_MS:
			push_error("shell did not become idle in %d ms" % IDLE_MAX_MS)
			return
	for i: int in range(extra_frames):
		await suite.get_tree().process_frame


func frames(count: int) -> void:
	for i: int in range(count):
		await suite.get_tree().process_frame


func ui() -> UIManager:
	return main.call(&"ui")


func scenes() -> SceneManager:
	return main.call(&"scene_manager")


func input() -> InputManager:
	return main.call(&"input_manager")


func content_root() -> Node3D:
	return main.call(&"content_root")


## 해제: App.shutdown(구독 끊기·트리 일시정지 해제·dispose) → 셸 노드 해제 → 번역 등록 지우기(DT-6)
func close() -> void:
	if app != null and app.call(&"get_services") == services:
		app.call(&"shutdown")
	elif services != null and not services.is_disposed():
		services.dispose()
	if main != null and is_instance_valid(main):
		main.queue_free()
	if services != null and services.translation is GodotTranslationAdapter:
		(services.translation as GodotTranslationAdapter).clear()
	TranslationServer.set_locale("ko")
	if suite != null and suite.is_inside_tree():
		await suite.get_tree().process_frame
		await suite.get_tree().process_frame


## 화면 안 보이는 Label·Button의 "보이는 글자"(자동 번역 적용 — Node.atr)
static func visible_texts(root: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	_collect(root, out)
	return out


static func _collect(n: Node, out: Array[Dictionary]) -> void:
	if n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
		return
	if n is Label or n is Button:
		var raw: String = n.get(&"text")
		if not raw.is_empty():
			var shown: String = raw if (n as Node).auto_translate_mode == Node.AUTO_TRANSLATE_MODE_DISABLED else (n as Node).atr(raw)
			var key: String = String(n.call(&"get_key")) if n.has_method(&"get_key") else raw   # LocText = 인수 문장의 키
			out.append({"path": String(n.get_path()), "raw": raw, "shown": shown, "key": key})
	for c: Node in n.get_children():
		_collect(c, out)
