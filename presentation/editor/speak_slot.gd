class_name SpeakSlot
extends HBoxContainer
## (P6-ED — 브리프 3.6절 "🔊 끼우기(미션 · 힌트 · 실패)") **읽어 주기 단추를 끼울 자리** — 단추 자체(`presentation/ui/widgets/speak_button.gd`)는
## P6-AX 몫. 끼우기 전에는 **비어 있고 숨어 있다**(크기 0 · 누름 없음 — 화면이 예전과 같다).
## (1b — CR-AX-2) 패널이 서비스를 받으면 `slot.mount(SpeakButton.create(services, [그 패널의 글 라벨]))` — MissionPanel(setup) · HintCard·FailurePanel
##   (`bind_speech` ← BoardOverlay.bind_services ← BoardFrame.bind_services). 단추가 읽는 글 = 그 라벨들의 **화면 글**(SP-2 — 단추 몫, 줄바꿈으로 잇는다) ·
##   `slot.spoken_text()` = 같은 라벨의 한 줄 이음(진단). 단추를 숨길지(포트 없음 · 설정 read_aloud 꺼짐 · 음성 0개 — SP-1)는 단추 몫이고, 자리는 끼운
##   단추가 보일 때만 보인다(`_sync_visible`).
## 자리를 가진 패널: MissionPanel(머리 — 미션 한 줄) · HintCard(머리 — 힌트 문장) · FailurePanel(위 — 응원 + 실패 문장).

var _source: Callable = Callable()


func _init(source: Callable = Callable()) -> void:
	name = "SpeakSlot"
	_source = source
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	add_theme_constant_override(&"separation", 0)


## 읽을 문장(그 패널에 지금 그려진 번역 문장 — 줄이 여럿이면 한 칸 띄어 잇는다). 원천이 없으면 ""
func spoken_text() -> String:
	if not _source.is_valid():
		return ""
	return String(_source.call()).strip_edges()


## 단추 끼우기(AX 위젯 — 한 번). 끼운 단추가 보이면 자리도 보인다
func mount(button: Control) -> void:
	if button == null:
		return
	for c: Node in get_children():
		remove_child(c)
		c.queue_free()
	add_child(button)
	button.visibility_changed.connect(_sync_visible)
	_sync_visible()


## 끼운 단추가 있는가(시험·진단)
func is_mounted() -> bool:
	return get_child_count() > 0


## 끼운 단추(없으면 null — 화면 Tab 사슬이 쓴다, 보이는 것 거르기는 화면 몫)
func button() -> Control:
	return get_child(0) as Control if get_child_count() > 0 else null


func _sync_visible() -> void:
	var on: bool = false
	for c: Node in get_children():
		if c is Control and (c as Control).visible:
			on = true
	visible = on


## 그려진 라벨들의 글을 한 줄로(보이는 것만 · 자동 번역 라벨은 번역해서)
static func join_drawn(labels: Array) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for n: Variant in labels:
		var l: Label = n as Label
		if l == null or not l.is_visible_in_tree() or l.text.strip_edges().is_empty():
			continue
		parts.append(l.atr(l.text).strip_edges())         # atr = 자동 번역이 꺼진 라벨(LocText — 이미 번역됨)은 그대로
	return " ".join(parts)
