class_name StudioEditorScreen
extends Control
## 뼈대(0.4.0 단계 1 — 화면은 단계 2 · 3에서). 계약 = STUDIO.md 6.2절

var _services: AppServices = null
var _args: Dictionary = {}


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_args = args
