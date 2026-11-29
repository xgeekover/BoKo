extends Node3D
## 시험 씬(ARCHITECTURE §5.14.2 T13 — Phase 1 게이트 「기본 씬 전환」, LK-T01·ES-T12). 디버그·test 프로필에서만 열린다
## (GameManager.open_test_scene — 릴리스 = not_allowed). ContentRoot(PAUSABLE) 자식 — 트리 일시정지 동안 멈춰야 하는 콘텐츠의 본보기:
## 도는 상자(_process로 돌고 processed_frames를 센다)와 2D 안내(자기 CanvasLayer 1 — UIRoot 10보다 아래).
## 이 씬은 트리를 만지지 않는다(R-18): 「잠깐 쉬기」 = GameManager.set_overlay(PAUSED, true) → Main이 트리를 멈춘다(GM-7).
## 돌아가기 = back_to_main_menu()(T13 "돌아올 때"). Esc(UIManager가 처리할 것이 없을 때 SceneManager가 넘김) = 잠깐 쉬기.

var _services: AppServices = null
var _spinner: MeshInstance3D = null
var _pause_button: Button = null
var processed_frames: int = 0


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = UiTokens.SKY_BOTTOM
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = UiTokens.PAPER
	e.ambient_light_energy = 0.5
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45.0, 40.0, 0.0)
	add_child(sun)
	var cam := Camera3D.new()
	var eye := Vector3(0.0, 3.5, 6.0)
	cam.transform = Transform3D(Basis.looking_at(Vector3(0.0, 0.5, 0.0) - eye, Vector3.UP), eye)
	add_child(cam)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(8.0, 8.0)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color("#7BD389")
	plane.material = gmat
	ground.mesh = plane
	add_child(ground)
	_spinner = MeshInstance3D.new()
	_spinner.name = "Spinner"
	var box := BoxMesh.new()
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = UiTokens.BRAND_YELLOW
	box.material = bmat
	_spinner.mesh = box
	_spinner.position = Vector3(0.0, 0.8, 0.0)
	add_child(_spinner)
	add_child(_build_ui())


func _process(delta: float) -> void:
	processed_frames += 1
	if _spinner != null:
		_spinner.rotate_y(delta)


func handle_back() -> bool:
	_on_pause()
	return true


func _build_ui() -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.name = "TestSceneUI"
	layer.layer = 1
	var root := Control.new()
	UiBuild.full_rect(root)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = ThemeFactory.build()   # 자기 CanvasLayer라 UIRoot의 Theme을 물려받지 못한다
	layer.add_child(root)
	var margin := MarginContainer.new()
	UiBuild.full_rect(margin)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		margin.add_theme_constant_override(side, UiTokens.GAP_XL)
	root.add_child(margin)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(col)
	var title: Label = UiBuild.label("core.ui.test_scene.title", &"TitleLabel")
	title.name = "Title"
	col.add_child(title)
	col.add_child(UiBuild.label("core.ui.test_scene.hint", &"BodyLabel"))
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	col.add_child(row)
	_pause_button = UiBuild.button("core.ui.pause.title", &"PrimaryButton", Vector2(280.0, 80.0))
	_pause_button.name = "Pause"
	_pause_button.pressed.connect(_on_pause)
	row.add_child(_pause_button)
	var back: Button = UiBuild.button("core.ui.pause.to_main", &"SecondaryButton", Vector2(280.0, 80.0))
	back.name = "ToMain"
	back.pressed.connect(_on_to_main)
	row.add_child(back)
	return layer


func _on_pause() -> void:
	_services.game.set_overlay(GameState.Overlay.PAUSED, true)


func _on_to_main() -> void:
	_services.game.back_to_main_menu()
