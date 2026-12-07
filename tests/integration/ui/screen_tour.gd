extends RefCounted
## [테스트 도우미 — class_name 없음, preload로 쓴다] headless UX-A 화면 순회(UI_UX_SPEC §11.2 "위치" — Queen D-056 C-2): 실제 셸(ShellFixture —
## App.boot · UIManager · 실제 테마·글꼴·Core 카탈로그)을 띄우고 **UIManager 화면 표**(`UIManager.SCREENS` · `UIManager.MODALS`)를 그대로 열거해
## 화면·상태마다 visit(where, root)를 부른다 — 표에 화면이 더해지면(P3 coding_editor · P4 월드맵 …) 아무것도 고치지 않아도 순회에 들어온다.
## 창 크기 = `UIManager.window_size_override`(headless 창은 1280×720 고정 — 이 값으로 D-036 배율·레이아웃 모드를 계산, canvas_items 늘이기라
## 1920×1080 덮어쓰기에서도 논리 화면은 1920×1080). 상태는 STATES 표(인수·열린 뒤 부를 공개 메서드). 표에 없는 화면 = 인수 없이 한 상태.
## root = 그 상태의 맨 위 화면 노드(모달이면 모달 — 아래 화면은 자기 차례에 잰다) · 토스트 상태는 OverlayRoot/ToastHost.

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
## Regular(배율 1.0 · 논리 1920×1080) · Compact(1280×720 — 배율 1.5, D-036)
const SIZES: Array[Vector2i] = [Vector2i(1920, 1080), Vector2i(1280, 720)]
const LOCALES: Array[String] = ["ko", "en"]
const SETTLE_FRAMES: int = 3

const SETTLE_MAX_MS: int = 30000

var visited: PackedStringArray = PackedStringArray()        # "<화면>:<상태>" (크기·언어 첫 바퀴에서 한 번씩)
var open_failures: PackedStringArray = PackedStringArray()  # 열지 못한 화면


## 셸을 띄우고 메인 메뉴까지 기다린다 — 벽시계 상한(SETTLE_MAX_MS). ShellFixture.idle()의 600프레임 상한은 headless 프레임이 아주 빨라
## 다른 작업으로 CPU가 바쁠 때 부팅 로딩(스레드)보다 먼저 닳는다(실측). 끝나지 않으면 null이 아니라 실패를 시험이 단언한다.
static func open_shell(suite: Node) -> ShellFixture:
	var sh := ShellFixture.new()
	await sh.open(suite, {}, false)
	var t0: int = Time.get_ticks_msec()
	while sh.services.game.is_transitioning() or sh.scenes().is_transitioning():
		if Time.get_ticks_msec() - t0 > SETTLE_MAX_MS:
			push_warning("screen_tour: shell did not reach the main menu in %d ms" % SETTLE_MAX_MS)
			break
		await suite.get_tree().process_frame
	await sh.frames(2)
	return sh


## 화면 ID → 상태들. "args" = UIManager에 넘길 인수, "call" = [메서드, 인수…](연 뒤 화면 노드에 — 공개 메서드만).
## 표에 없는 화면은 [{"state": "default", "args": {}}] — 인수가 꼭 필요한 새 화면은 여기에 한 줄 더한다(열지 못하면 순회가 실패로 알린다).
static func states_of(screen_id: StringName) -> Array[Dictionary]:
	match screen_id:
		&"boot_error":
			return [{"state": "boot_failed", "args": {"error": BokoError.make(&"core_catalog_invalid", "ux-a tour", "core.ui.notice.boot_failed")}},
					{"state": "already_running", "args": {"error": BokoError.make(&"already_running", "ux-a tour", "core.ui.notice.already_running")}}]
		&"settings":
			return [{"state": "sound", "args": {}}, {"state": "language", "args": {}, "call": [&"select_tab", &"language"]}]
		&"notice":
			return [{"state": "read_only", "args": {"key": "core.ui.notice.read_only"}}]
		&"confirm":
			return [{"state": "quit", "args": {"title_key": "core.dialog.quit.title", "body_key": "core.dialog.quit.body",
					"confirm_key": "core.dialog.quit.confirm", "cancel_key": "core.dialog.quit.cancel"}}]
	return [{"state": "default", "args": {}}]


## 표 순서를 고정(사전 키 순서에 기대지 않게)
static func screen_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: Variant in UIManager.SCREENS.keys():
		out.append(StringName(id))
	out.sort()
	return out


static func modal_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: Variant in UIManager.MODALS.keys():
		out.append(StringName(id))
	out.sort()
	return out


## 모든 크기 × 언어 × 화면 × 상태. visit = func(where: String, root: Node, screen_id: StringName) -> void(await 가능)
func run(sh: ShellFixture, visit: Callable, sizes: Array[Vector2i] = SIZES, locales: Array[String] = LOCALES) -> void:
	var ui: UIManager = sh.ui()
	var first := true
	for size: Vector2i in sizes:
		ui.window_size_override = size
		ui.recompute_scale()
		await sh.frames(SETTLE_FRAMES)
		for loc: String in locales:
			sh.services.settings.set_locale(loc)
			await sh.frames(SETTLE_FRAMES)
			var tag := "%dx%d/%s" % [size.x, size.y, loc]
			for id: StringName in screen_ids():
				for st: Dictionary in states_of(id):
					var node: Control = ui.push(id, st["args"] as Dictionary)
					if node == null:
						open_failures.append("%s/%s:%s" % [tag, id, st["state"]])
						continue
					await _after_open(sh, node, st)
					await visit.call("%s/%s:%s" % [tag, id, st["state"]], ui.get_top_screen(), id)
					if first:
						visited.append("%s:%s" % [id, st["state"]])
					ui.pop()
					await sh.frames(1)
			for id: StringName in modal_ids():
				for st: Dictionary in states_of(id):
					var node: Control = ui.open_modal(id, st["args"] as Dictionary)
					if node == null:
						open_failures.append("%s/%s:%s" % [tag, id, st["state"]])
						continue
					await _after_open(sh, node, st)
					await visit.call("%s/%s:%s" % [tag, id, st["state"]], ui.get_top_screen(), id)
					if first:
						visited.append("%s:%s" % [id, st["state"]])
					ui.close_modal(id)
					await sh.frames(1)
			# 토스트(UIManager.TOAST_SCENE — 화면 표 밖의 알림 층)
			ui.show_toast("core.ui.toast.save_failed", {}, 0.5)
			await sh.frames(SETTLE_FRAMES)
			var toast_host: Node = (sh.main.call(&"overlay_root") as Node).get_node_or_null(^"ToastHost")
			if toast_host != null:
				await visit.call("%s/toast:save_failed" % tag, toast_host, &"toast")
				if first:
					visited.append("toast:save_failed")
			first = false
	ui.window_size_override = Vector2i.ZERO
	ui.recompute_scale()
	sh.services.settings.set_locale("ko")
	await sh.frames(2)


func _after_open(sh: ShellFixture, node: Control, st: Dictionary) -> void:
	if st.has("call"):
		var c: Array = st["call"]
		node.callv(StringName(c[0]), c.slice(1))
	await sh.frames(SETTLE_FRAMES)


## 표의 모든 화면·모달이 적어도 한 상태로 열렸는지(자동 포함이 실제로 일어났는지) — 빠진 ID 목록
func not_visited() -> PackedStringArray:
	var out := PackedStringArray()
	var ids: Array[StringName] = screen_ids()
	ids.append_array(modal_ids())
	for id: StringName in ids:
		var seen := false
		for v: String in visited:
			if v.begins_with(String(id) + ":"):
				seen = true
				break
		if not seen:
			out.append(String(id))
	return out
