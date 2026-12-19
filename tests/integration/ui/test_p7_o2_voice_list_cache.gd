extends GdUnitTestSuite
## BUG-0095 회귀(P7-O2 — Queen D-132): 운영체제 음성 목록은 음성 어댑터(GodotSpeechAdapter) **한 곳**이 언어별로 기억한다(포트 = 어댑터 하나).
## 읽어 주기를 켠 채 설정 「보기 편하게」 탭 열기 · 닫고 다시 열기 · 🔊 단추 여럿(미션 패널의 실제 단추 + 따로 만든 단추) · 다른 보기 설정 바꾸기
## (단추마다 다시 판정) · 패널 닫고 다시 열기를 거치는 동안 운영체제에 묻는 수 = **언어당 1**. 언어를 바꾸면 새 언어로 한 번, 돌아오면 다시 한 번
## (언어가 바뀌면 비운다). 고치기 전에는 단추마다 · 판정마다 · 설정 화면을 열 때마다 물었다(M4에서 한 번에 42 ~ 69 ms — 부하 중 · 참고).
## **실물**: 셸(App.boot · UIManager · 테마 · Core 카탈로그) · 실제 W1 모듈 · 설정 화면 · MissionPanel · SpeakButton · SettingsService · LocalizationManager ·
##   GodotSpeechAdapter(기억 · 고르기 — 이 시험의 대상). **대역**: 운영체제 음성 질의 한 자리(`_voices` — 어댑터가 운영체제에 묻는 유일한 곳)만 바꿔
##   세는 하위 클래스(소리 0 · 엔진 tts 호출 0 — headless 표시 서버에는 TTS가 없다).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const PANEL_SCENE: String = "res://presentation/hud/mission_panel.tscn"
const LUMI: StringName = &"adventure_island.npc_lumi"
const EXTRA_BUTTONS: int = 4


## 운영체제 음성 질의만 바꾼 어댑터 — 기억 · 언어 판정 · 고르기는 실물 그대로. 말하기 · 멈추기는 소리를 내지 않는다
class CountingSpeech extends GodotSpeechAdapter:
	var os_voices: Dictionary = {}
	var os_calls: PackedStringArray = PackedStringArray()

	func _voices(locale: String) -> PackedStringArray:
		os_calls.append(locale)
		return PackedStringArray(os_voices.get(locale, PackedStringArray()))

	func speak(_text: String, _locale: String, _volume: float) -> bool:
		return false

	func stop() -> void:
		pass

	func is_speaking() -> bool:
		return false


var _sh: ShellFixture = null
var _host: CanvasLayer = null


func before_test() -> void:
	_sh = ShellFixture.new()
	await _sh.open(self, {"module_sources": [ResModuleSource.new("res://modules")]})
	_host = CanvasLayer.new()
	_host.layer = 60
	add_child(_host)


func after_test() -> void:
	if is_instance_valid(_host):
		_host.queue_free()
	var s: AppServices = _sh.services
	s.settings.set_value(&"accessibility", &"read_aloud", false)
	s.settings.set_value(&"accessibility", &"high_contrast", false)
	s.settings.set_locale("ko")
	s.speech = null
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


## @test-id BUG-0095
func test_voice_list_is_asked_once_per_language_across_screens_and_buttons() -> void:
	var s: AppServices = _sh.services
	var ui: UIManager = _sh.ui()
	var speech := CountingSpeech.new()
	speech.os_voices = {"ko": PackedStringArray(["ko.voice.a"]), "en": PackedStringArray(["en.voice.a"])}
	s.speech = speech
	s.settings.set_value(&"accessibility", &"read_aloud", true)
	# ① 설정 「보기 편하게」 — 열고 닫고 다시 열기
	for i: int in range(2):
		await _settings_accessibility_round(ui, "ko #%d" % i)
	_assert_calls(speech, ["ko"], "settings opened twice")
	# ② 🔊 단추 여럿: 미션 패널(실제 단추) + 따로 만든 단추 넷
	var panel: MissionPanel = await _open_panel()
	var buttons: Array[SpeakButton] = [_speak_button(panel)]
	var box := VBoxContainer.new()
	_host.add_child(box)
	for i: int in range(EXTRA_BUTTONS):
		var l := Label.new()
		l.text = "core.ui.speak.tip"
		box.add_child(l)
		var b: SpeakButton = SpeakButton.create(s, [l])
		box.add_child(b)
		buttons.append(b)
	await _sh.frames(2)
	_assert_shown(buttons, true, "ko buttons")
	_assert_calls(speech, ["ko"], "five speak buttons")
	# ③ 다른 보기 설정을 바꿈(단추마다 다시 판정) · 패널을 닫고 다시 엶
	s.settings.set_value(&"accessibility", &"high_contrast", true)
	await _sh.frames(1)
	panel.queue_free()
	await _sh.frames(1)
	panel = await _open_panel()
	buttons[0] = _speak_button(panel)
	_assert_shown(buttons, true, "after reopen")
	await _settings_accessibility_round(ui, "ko again")
	_assert_calls(speech, ["ko"], "setting change · panel reopen · settings again")
	# ④ 언어를 바꾸면 그 언어로 한 번(단추 다섯 · 설정 화면이 모두 같은 기억을 쓴다)
	s.settings.set_locale("en")
	await _sh.frames(2)
	_assert_shown(buttons, true, "en buttons")
	await _settings_accessibility_round(ui, "en")
	_assert_calls(speech, ["ko", "en"], "after switching to en")
	# ⑤ 돌아오면 다시 한 번 — 언어가 바뀌면 비운다(그사이 운영체제 음성이 바뀌었을 수 있다)
	s.settings.set_locale("ko")
	await _sh.frames(2)
	_assert_shown(buttons, true, "ko buttons again")
	_assert_calls(speech, ["ko", "en", "ko"], "back to ko")


## (BUG-0095 짝 — 태그 없음: 결함 ID는 위 함수 하나에만) **제품 조립 길**: CompositionRoot가 음성 어댑터를 설정 버스에 잇는다(CR-O2-4).
## ① 제품 그대로 조립(`product_speech` — 음성 = GodotSpeechAdapter 실물): 설정 버스 settings_changed에 그 어댑터 구독이 하나 있다.
## ② 같은 조립 길에 운영체제 질의만 세는 하위 클래스를 넣음(조립의 `is GodotSpeechAdapter` 분기를 그대로 탄다): 설정을 읽고 한 번 물음 → 같은 언어 다시 = 0번 →
## 읽어 주기 켬 → 다시 물으면 운영체제 **1번** → 고대비(다른 보기 설정) = 0번 → 읽어 주기 끔 → 1번. 조립 줄을 빼면 ① 구독 0 · ② 읽어 주기 뒤 0번으로 실패(메모 9.6절).
func test_composition_root_wires_the_adapter_to_read_aloud_changes() -> void:
	var product: AppServices = TestServices.build({"product_speech": true})
	assert_bool(product.speech is GodotSpeechAdapter).is_true()
	var subscribed: int = 0
	for c: Dictionary in product.events.settings_changed.get_connections():
		var cb: Callable = c["callable"]
		if cb.get_object() == product.speech:
			subscribed += 1
	assert_int(subscribed).override_failure_message("the product speech adapter does not listen to settings_changed").is_equal(1)
	product.dispose()
	var speech := CountingSpeech.new()
	speech.os_voices = {"ko": PackedStringArray(["ko.voice.a"])}
	var s: AppServices = TestServices.build({"speech": speech})
	assert_object(s.speech).is_same(speech)
	s.settings.load_or_default()
	speech.list_voices("ko")
	speech.list_voices("ko")
	_assert_calls(speech, ["ko"], "built")
	assert_bool(s.settings.set_value(&"accessibility", &"read_aloud", true).ok).is_true()
	speech.list_voices("ko")
	speech.list_voices("ko")
	_assert_calls(speech, ["ko", "ko"], "read_aloud on")
	assert_bool(s.settings.set_value(&"accessibility", &"high_contrast", true).ok).is_true()
	speech.list_voices("ko")
	_assert_calls(speech, ["ko", "ko"], "high contrast")
	assert_bool(s.settings.set_value(&"accessibility", &"read_aloud", false).ok).is_true()
	speech.list_voices("ko")
	_assert_calls(speech, ["ko", "ko", "ko"], "read_aloud off")
	s.dispose()


## 설정을 열어 「보기 편하게」 탭을 보고(읽어 주기 줄이 보여야 한다) 닫는다
func _settings_accessibility_round(ui: UIManager, where: String) -> void:
	var st: Control = ui.push(&"settings", {})
	assert_object(st).override_failure_message("settings did not open (%s)" % where).is_not_null()
	await _sh.frames(2)
	st.call(&"select_tab", &"accessibility")
	await _sh.frames(1)
	var row: Control = st.find_child("Row_read_aloud", true, false) as Control
	assert_bool(row != null and row.is_visible_in_tree()).override_failure_message("read_aloud row hidden (%s)" % where).is_true()
	ui.pop()
	await _sh.frames(2)


func _assert_calls(speech: CountingSpeech, want: Array[String], where: String) -> void:
	assert_array(Array(speech.os_calls)).override_failure_message("OS voice list asked %d times %s — want %s (%s)" % [speech.os_calls.size(),
			str(speech.os_calls), str(want), where]).is_equal(want)


func _assert_shown(buttons: Array[SpeakButton], want: bool, where: String) -> void:
	for b: SpeakButton in buttons:
		assert_bool(b.is_visible_in_tree()).override_failure_message("speak button visible != %s (%s)" % [want, where]).is_equal(want)


func _open_panel() -> MissionPanel:
	var offer: MissionOffer = _sh.services.missions.get_offer(LUMI)
	var node: MissionPanel = (load(PANEL_SCENE) as PackedScene).instantiate() as MissionPanel
	node.setup(_sh.services, {"offer": offer, "mode": &"offer", "stage_id": &""})
	_host.add_child(node)
	await _sh.frames(2)
	return node


func _speak_button(panel: MissionPanel) -> SpeakButton:
	var b: SpeakButton = panel.find_child("SpeakButton", true, false) as SpeakButton
	assert_object(b).override_failure_message("mission panel has no speak button").is_not_null()
	return b
