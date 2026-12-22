extends Control
## 부팅 스플래시 `boot`(WF-01 §1 — P1 최소): 하늘 그라데이션 + 브랜드 이름 + 핵심 메시지 + 슬로건 + 버전(REQ-BRAND-007·008).
## 영어 슬로건은 미정(OD-20·Q-12) — WF-01대로 en 화면에서는 슬로건 줄을 숨긴다(N-C16). 로고 = 보코 그림(`assets/ui/brand/boko_wave.png` —
## `tools/release/icon/make_app_icon.gd`가 게임 속 보코 모습에서 만듦) + 이름 글자(Core 0.3.5 — Queen D-176). 엔진 부팅 그림(project.godot boot_splash)도 같은 그림이라 이어져 보인다. 진행 막대(1 s 넘을 때)·최소 0.8 s 표시는 P1에서 하지 않는다.

const FACE: Texture2D = preload("res://assets/ui/brand/boko_wave.png")
const FACE_PX: float = 240.0                # WF-01 1절 "보코 얼굴 로고 240×240"

var _services: AppServices = null
var _slogan: Label = null


func setup(services: AppServices, _args: Dictionary) -> void:
	_services = services
	UiBuild.full_rect(self)
	add_child(UiBuild.sky())
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_L)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	var face := TextureRect.new()
	face.name = "Face"
	face.texture = FACE
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.custom_minimum_size = Vector2(FACE_PX, FACE_PX)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(face)
	var logo: Label = UiBuild.label("core.brand.name", &"DisplayLabel")
	logo.name = "Logo"
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(logo)
	var message: Label = UiBuild.label("core.brand.message", &"MessageLabel")
	message.name = "Message"
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(message)
	_slogan = UiBuild.label("core.brand.slogan", &"MessageLabel")
	_slogan.name = "Slogan"
	_slogan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_slogan)
	add_child(UiBuild.centered(box))
	var version: LocText = UiBuild.loc_text("core.ui.menu.version", {"version": CoreInfo.CORE_VERSION})
	version.name = "Version"
	version.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	version.offset_left = -240.0
	version.offset_top = -56.0
	version.offset_right = -float(UiTokens.GAP_L)
	version.offset_bottom = -float(UiTokens.GAP_M)
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(version)


func _ready() -> void:
	if _services == null:
		DevSceneFallback.ensure(self)   # F6 단독 실행(§4.3-3 — B-04)


