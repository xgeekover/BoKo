class_name PatternBand
extends Control
## 색 보조 무늬 자리(UI_UX_SPEC §8 `accessibility.color_patterns` · §7.2 마지막 열 · REQ-UI-801 — P6-AX). 목표 칩·범례처럼 Control 안에 무늬를 끼울 때 쓴다
## (블록은 BlockView가 ColorPatterns.draw_band를 직접 부른다). **설정이 꺼져 있으면 숨는다**(visible = false — 자리도 비움). 입력을 받지 않는다
## (MOUSE_FILTER_IGNORE · 포커스 없음 — 꾸밈). 고대비면 띠 바깥 3 px 검정(테마 색 묶음 상수 `high_contrast`로 판정). 움직임 없음.

var style_name: StringName = &"":
	set(value):
		style_name = value
		queue_redraw()

var _services: AppServices = null


## 만들고 바로 잇는다 — style_name = BlockStyles 색 이름(카테고리 8 + sensor)
static func create(services: AppServices, p_style_name: StringName, min_size: Vector2 = ColorPatterns.CHIP_BAND_SIZE) -> PatternBand:
	var b := PatternBand.new()
	b.style_name = p_style_name
	b.custom_minimum_size = min_size
	b.bind(services)
	return b


func _init() -> void:
	name = "PatternBand"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = ColorPatterns.CHIP_BAND_SIZE
	visible = false


func bind(services: AppServices) -> void:
	_disconnect_events()
	_services = services
	if _services != null and _services.events != null:
		_services.events.settings_changed.connect(_on_settings_changed)
	refresh()


## 설정 accessibility.color_patterns가 켜져 있는가
func is_enabled() -> bool:
	if _services == null or _services.settings == null:
		return false
	return bool(_services.settings.get_settings().get_value("accessibility", "color_patterns"))


func refresh() -> void:
	visible = is_enabled()
	queue_redraw()


func _draw() -> void:
	var hc: bool = has_theme_constant(&"high_contrast", UiTokens.PALETTE_TYPE) and get_theme_constant(&"high_contrast", UiTokens.PALETTE_TYPE) == 1
	ColorPatterns.draw_band(self, Rect2(Vector2.ZERO, size), style_name, hc)


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED:
		queue_redraw()
	elif what == NOTIFICATION_PREDELETE:
		_disconnect_events()


func _on_settings_changed(section: StringName) -> void:
	if section == &"accessibility":
		refresh()


func _disconnect_events() -> void:
	if _services != null and _services.events != null and _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.disconnect(_on_settings_changed)
