extends RefCounted
## [테스트 도우미 — class_name 없음, preload로 쓴다] 실제 셸(main.tscn + Autoload App.boot)을 TestServices로 띄운다.
## 제품 부팅 경로(App.boot → §6.1 순서 → SceneManager S1~S7 → 메인 메뉴)를 그대로 돌고, 포트만 대역/테스트 루트다.
## 전환 연출 길이는 0(SceneManager.transition_time_scale = 0 — 같은 S1~S7 순서, 덮개 즉시).
## 쓰는 쪽: tests/integration/{app,scene,save,localization,logging}/·tests/ui/. 끝에 반드시 close().

const MAIN_SCENE: String = "res://presentation/app/main.tscn"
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
