class_name SpeakButton
extends Button
## 「🔊 읽어 줘」 단추(UI_UX_SPEC §1.6-4 · ARCHITECTURE §5.8.1 SP-1~SP-5 · REQ-UI-809 · TEST_PLAN IT-LO-09 — P6-AX). 미션·힌트·실패 패널 옆에 끼운다
## (끼우는 자리 = 그 패널 소유자 — 단계 1 ED, 늦으면 I0). 운영체제 음성은 포트(`AppServices.speech`)로만 — `DisplayServer.*`를 부르지 않는다(R-16).
## **보이는 조건(SP-1 · D-110 · U-UX-14)**: 포트가 있고(null 아님) · 설정 `accessibility.read_aloud`가 켜져 있고(기본 꺼짐) · 지금 로케일의 음성이 1개 이상.
##   아니면 `visible = false`(컨테이너 안 자리도 비움 — 오류 아님). 설정·로케일이 바뀌면 다시 판정한다(EventManager settings_changed · locale_changed ·
##   NOTIFICATION_TRANSLATION_CHANGED). (BUG-0095) 판정마다 포트에 음성 목록을 물어도 운영체제에는 언어당 한 번만 간다 — 음성 어댑터가 기억한다
##   (단추는 따로 기억하지 않는다 — 기억은 어댑터 한 곳).
## **읽는 글(SP-2)**: 원천 라벨(sources)의 **화면 글 그대로** — 자동 번역 라벨이면 `atr(text)`(번역 뒤), LocText처럼 자동 번역을 끈 라벨이면 text(자리표시자를
##   채운 뒤). 보이지 않는 원천은 건너뛰고 줄바꿈으로 잇는다. 키·코드·경로를 읽지 않는다.
## **누름**: 읽는 중이 아니면 speak(글, 지금 로케일, 음량 = audio.voice × audio.master — SP-5) 1회, 읽는 중이면(이 단추가 시작한 것) stop()(단추 모양 ■ —
##   아이콘만 바뀐다, 글은 그대로라 줄 폭이 흔들리지 않음). 다른 🔊가 말하기를 시작하면 이 단추는 읽는 중 표시를 끈다(포트가 끊어 읽으므로 stop 없음).
## **멈춤**: 화면을 떠날 때(트리에서 빠짐) · 창 포커스를 잃을 때(설정 `audio.mute_when_unfocused`가 켜져 있으면 — SP-5) · 설정 read_aloud를 끌 때 —
##   이 단추가 시작한 읽기만 stop()한다(남의 읽기·읽는 것이 없으면 부르지 않음).
## 움직임 없음(reduce_motion 무관) · 키보드 = 보통 단추(Tab 포커스 · Enter/Space). 아이콘 + 글(§1.5 — 🔊는 아이콘만 허용 목록에 없음).

const GROUP: StringName = &"boko_speak_button"
const TEXT_KEY: String = "core.ui.speak"
const TIP_SPEAK_KEY: String = "core.ui.speak.tip"
const TIP_STOP_KEY: String = "core.ui.speak.stop"
const ICON_SPEAK: String = "sound"
const ICON_STOP: String = "stop"
const ICON_PX: int = 40

var _services: AppServices = null
var _sources: Array[Control] = []
var _speaking_here: bool = false


## 만들고 바로 잇는다(화면 코드 한 줄 — 예: `row.add_child(SpeakButton.create(services, [briefing_label]))`)
static func create(services: AppServices, sources: Array[Control]) -> SpeakButton:
	var b := SpeakButton.new()
	b.bind(services, sources)
	return b


func _init() -> void:
	name = "SpeakButton"
	text = TEXT_KEY
	theme_type_variation = &"SecondaryButton"
	custom_minimum_size = Vector2(float(UiTokens.TARGET_MIN), float(UiTokens.TARGET_MIN))
	focus_mode = Control.FOCUS_ALL
	tooltip_text = TIP_SPEAK_KEY
	UiBuild.set_icon(self, ICON_SPEAK, ICON_PX)
	add_to_group(GROUP)
	visible = false
	set_process(false)
	pressed.connect(_on_pressed)


## 서비스·원천 라벨을 잇는다(다시 불러도 된다 — 앞의 구독은 끊는다)
func bind(services: AppServices, sources: Array[Control]) -> void:
	_disconnect_events()
	_services = services
	_sources = sources.duplicate()
	if _services != null and _services.events != null:
		_services.events.settings_changed.connect(_on_settings_changed)
		_services.events.locale_changed.connect(_on_locale_changed)
	refresh()


## 원천 라벨만 바꾼다(패널이 글 칸을 다시 만들 때)
func set_sources(sources: Array[Control]) -> void:
	_sources = sources.duplicate()


## 읽어 주기를 쓸 수 있는가(SP-1): 포트 있음 · 설정 read_aloud 켬 · 지금 로케일 음성 ≥ 1
func is_available() -> bool:
	if _services == null or _services.speech == null or _services.settings == null or _services.localization == null:
		return false
	if not bool(_services.settings.get_settings().get_value("accessibility", "read_aloud")):
		return false
	return not _services.speech.list_voices(_services.localization.get_locale()).is_empty()


## 보이기 다시 판정(쓸 수 없게 되면 이 단추가 시작한 읽기를 멈춘다)
func refresh() -> void:
	var ok: bool = is_available()
	if not ok and _speaking_here:
		_stop_here()
	visible = ok


## 읽을 글(SP-2) — 보이는 원천의 화면 글(번역 뒤)을 줄바꿈으로 잇는다
func spoken_text() -> String:
	var parts := PackedStringArray()
	for c: Control in _sources:
		if c == null or not is_instance_valid(c):
			continue
		if c.is_inside_tree() and not c.is_visible_in_tree():
			continue
		var t: String = _screen_text(c).strip_edges()
		if not t.is_empty():
			parts.append(t)
	return "\n".join(parts)


## 이 단추가 시작한 읽기가 아직 이어지는가(단추 모양 ■)
func is_speaking_here() -> bool:
	return _speaking_here


## 다른 🔊가 말하기를 시작했다(같은 무리 — call_group). 포트가 앞의 읽기를 끊으므로 표시만 끈다
func note_other_speaker(other: SpeakButton) -> void:
	if other != self and _speaking_here:
		_speaking_here = false
		_update_look()
		set_process(false)


func _on_pressed() -> void:
	if _services == null or _services.speech == null:
		return
	if _speaking_here and _services.speech.is_speaking():
		_stop_here()
		return
	var t: String = spoken_text()
	if t.is_empty() or not is_available():
		return
	if is_inside_tree():
		get_tree().call_group(GROUP, &"note_other_speaker", self)
	if _services.speech.speak(t, _services.localization.get_locale(), _volume()):
		_speaking_here = true
		_update_look()
		set_process(true)


func _process(_delta: float) -> void:
	if not _speaking_here:
		set_process(false)
		return
	if _services == null or _services.speech == null or not _services.speech.is_speaking():
		_speaking_here = false     # 운영체제가 다 읽었다
		_update_look()
		set_process(false)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_EXIT_TREE:
			if _speaking_here:
				_stop_here()
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			if _speaking_here and _mute_when_unfocused():
				_stop_here()
		NOTIFICATION_TRANSLATION_CHANGED:
			if _services != null:
				refresh()
		NOTIFICATION_PREDELETE:
			_disconnect_events()


func _on_settings_changed(section: StringName) -> void:
	if section == &"accessibility" or section == &"locale":
		refresh()


func _on_locale_changed(_locale: String) -> void:
	refresh()


func _stop_here() -> void:
	_speaking_here = false
	if _services != null and _services.speech != null:
		_services.speech.stop()
	_update_look()
	set_process(false)


func _update_look() -> void:
	UiBuild.set_icon(self, ICON_STOP if _speaking_here else ICON_SPEAK, ICON_PX)
	tooltip_text = TIP_STOP_KEY if _speaking_here else TIP_SPEAK_KEY


## 음량(SP-5) = audio.voice × audio.master(0~1)
func _volume() -> float:
	var s: SettingsData = _services.settings.get_settings()
	return clampf(float(s.get_value("audio", "voice")) * float(s.get_value("audio", "master")), 0.0, 1.0)


func _mute_when_unfocused() -> bool:
	if _services == null or _services.settings == null:
		return true
	return bool(_services.settings.get_settings().get_value("audio", "mute_when_unfocused"))


## 원천 하나의 화면 글: 자동 번역이면 번역 뒤(atr — 노드의 자동 번역 상태를 따른다), RichTextLabel은 꾸밈 글을 뺀 글
static func _screen_text(c: Control) -> String:
	if c is RichTextLabel:
		return (c as RichTextLabel).get_parsed_text()
	if c is Label:
		var l: Label = c
		return l.atr(l.text)
	if c is Button:
		var b: Button = c
		return b.atr(b.text)
	return ""


func _disconnect_events() -> void:
	if _services == null or _services.events == null:
		return
	if _services.events.settings_changed.is_connected(_on_settings_changed):
		_services.events.settings_changed.disconnect(_on_settings_changed)
	if _services.events.locale_changed.is_connected(_on_locale_changed):
		_services.events.locale_changed.disconnect(_on_locale_changed)
