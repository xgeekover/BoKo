extends GdUnitTestSuite
## 읽어 주기(REQ-UI-809 · ARCHITECTURE §5.8.1 SP-1~SP-5 · UI_UX_SPEC §1.6-4 · TEST_PLAN IT-LO-09 — P6-AX).
## **IT-LO-09 `test_read_aloud_fake_port`**: 시험 대역 포트 3경우(ko 음성 있음 / 음성 0 / `AppServices.speech = null`) × 미션 패널 「🔊」 누름 · ko → en
## 전환 뒤 누름 · 화면 닫기 · 창 포커스 잃음 → 음성 있음 = `speak(화면의 번역 문장, 로케일, 음량)` 1회 · en 전환 뒤 en 문장 · 닫기·포커스 잃음 = `stop()` ·
## 음성 0·null = 단추 숨김(`visible` false — 자리 비움) · 시험 동안 네트워크 노드 0.
## **P6 변형(단계 1a)**: 미션 패널에 🔊를 끼우는 것은 그 패널 소유자(ED — 변경 요청)라, 패널에 `SpeakButton`이 아직 없으면 **시험이 같은 위젯을 패널 머리 줄에
##   붙이고**(원천 = 패널의 실제 MissionTitle·Briefing 라벨) 표준 출력에 `IT-LO-09 P6 변형` 줄을 남긴다. 패널이 단추를 갖게 되면 그 단추를 그대로 잰다.
## **실물**: 셸(App.boot·UIManager·테마·Core 카탈로그)·실제 W1 모듈·MissionService·MissionPanel·SettingsService·LocalizationManager(ko·en 실제 카탈로그)·
##   SpeakButton. **대역**: FakeSpeechPort(운영체제 음성 대신 — 소리 0) · 셸 기본 TestServices(FakeClock·FakePlatform·InMemorySaveStorage).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")
const SCENE: String = "res://presentation/hud/mission_panel.tscn"
const LUMI: StringName = &"adventure_island.npc_lumi"
## 네트워크 노드·클래스(REQ-UI-809 — 클라우드 음성 금지)
const NETWORK_CLASSES: Array[String] = ["HTTPRequest", "HTTPClient", "StreamPeerTCP", "TCPServer", "PacketPeerUDP", "UDPServer", "WebSocketPeer",
		"WebSocketMultiplayerPeer", "WebRTCPeerConnection", "ENetConnection", "ENetMultiplayerPeer", "MultiplayerAPI"]
const SPEECH_SOURCES: Array[String] = ["res://core/infrastructure/platform/godot_speech_adapter.gd", "res://presentation/ui/widgets/speak_button.gd",
		"res://tests/support/fake_speech_port.gd"]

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
	_sh.services.localization.set_locale("ko")
	await _sh.close()
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


## @test-id IT-LO-09
func test_read_aloud_fake_port() -> void:
	var s: AppServices = _sh.services
	s.settings.set_value(&"accessibility", &"read_aloud", true)
	s.settings.set_value(&"audio", &"master", 0.5)
	s.settings.set_value(&"audio", &"voice", 0.6)
	# --- ① ko 음성 있음
	var fake: FakeSpeechPort = FakeSpeechPort.with_voices({"ko": ["ko.voice.a"], "en": ["en.voice.a"]})
	s.speech = fake
	var panel: MissionPanel = await _open_panel()
	var b: SpeakButton = _speak_button(panel)
	assert_bool(b.is_visible_in_tree()).override_failure_message("speak button hidden with ko voices").is_true()
	assert_float(b.size.y).is_greater_equal(float(UiTokens.TARGET_MIN))
	var brief_ko: String = _briefing_text(panel)
	b.pressed.emit()
	assert_int(fake.speak_calls.size()).is_equal(1)
	var first: Dictionary = fake.speak_calls[0]
	assert_str(String(first["locale"])).is_equal("ko")
	assert_float(float(first["volume"])).is_equal_approx(0.3, 0.0001)            # SP-5 voice × master
	assert_str(String(first["text"])).is_equal(b.spoken_text())
	assert_str(String(first["text"])).contains(brief_ko)                          # 화면의 번역 문장(키가 아니라)
	_assert_not_keys(String(first["text"]))
	# 읽는 중 다시 누름 = 멈춤(stop 1)
	assert_bool(b.is_speaking_here()).is_true()
	b.pressed.emit()
	assert_int(fake.stop_calls).is_equal(1)
	assert_bool(b.is_speaking_here()).is_false()
	# --- ko → en 전환 뒤 누름 = en 문장
	s.settings.set_locale("en")
	await _sh.frames(2)
	var brief_en: String = _briefing_text(panel)
	assert_str(brief_en).is_not_equal(brief_ko)
	b.pressed.emit()
	assert_int(fake.speak_calls.size()).is_equal(2)
	assert_str(String(fake.speak_calls[1]["locale"])).is_equal("en")
	assert_str(String(fake.speak_calls[1]["text"])).contains(brief_en)
	assert_str(String(fake.speak_calls[1]["text"])).not_contains(brief_ko)
	_assert_not_keys(String(fake.speak_calls[1]["text"]))
	# --- 창 포커스 잃음(audio.mute_when_unfocused 기본 켬) = stop
	var stops: int = fake.stop_calls
	panel.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_int(fake.stop_calls).is_equal(stops + 1)
	assert_bool(fake.is_speaking()).is_false()
	# --- 화면 닫기 = stop(읽는 중이던 것)
	b.pressed.emit()
	assert_int(fake.speak_calls.size()).is_equal(3)
	stops = fake.stop_calls
	panel.queue_free()
	await _sh.frames(2)
	assert_int(fake.stop_calls).is_equal(stops + 1)
	assert_bool(fake.is_speaking()).is_false()
	assert_int(fake.speak_calls.size()).is_equal(3)                              # 누를 때만 말한다(열기·전환은 말하지 않음)
	s.settings.set_locale("ko")
	await _sh.frames(1)
	# --- ② 음성 0 = 숨김(자리 비움)
	s.speech = FakeSpeechPort.with_voices({})
	var panel0: MissionPanel = await _open_panel()
	var b0: SpeakButton = _speak_button(panel0)
	assert_bool(b0.visible).override_failure_message("speak button shown with no voices").is_false()
	b0.pressed.emit()                                                              # 숨은 단추가 눌려도 말하지 않는다
	assert_int((s.speech as FakeSpeechPort).speak_calls.size()).is_equal(0)
	panel0.queue_free()
	await _sh.frames(1)
	# --- ③ AppServices.speech = null = 숨김(오류 0)
	s.speech = null
	var panel_null: MissionPanel = await _open_panel()
	var b_null: SpeakButton = _speak_button(panel_null)
	assert_bool(b_null.visible).override_failure_message("speak button shown without a speech port").is_false()
	b_null.pressed.emit()
	panel_null.queue_free()
	await _sh.frames(1)
	# --- 시험 동안 네트워크 노드 0 · 읽어 주기 코드에 네트워크 클래스 0
	for cls: String in NETWORK_CLASSES:
		assert_array(get_tree().root.find_children("*", cls, true, false)).override_failure_message("network node %s" % cls).is_empty()
	for src_path: String in SPEECH_SOURCES:
		var src: String = FileAccess.get_file_as_string(src_path)
		assert_str(src).is_not_empty()
		for cls2: String in NETWORK_CLASSES:
			assert_bool(src.contains(cls2 + ".new") or src.contains("extends " + cls2) or src.contains(": " + cls2)) \
					.override_failure_message("%s uses %s" % [src_path, cls2]).is_false()


## (계획 ID 없음 — 보조) 설정 read_aloud를 끄면 단추가 숨고 읽던 것을 멈춘다 · 켜면 다시 보인다(settings_changed). 포커스를 잃어도
## audio.mute_when_unfocused가 꺼져 있으면 계속 읽는다(SP-5).
func test_read_aloud_setting_and_unfocused_rule() -> void:
	var s: AppServices = _sh.services
	s.settings.set_value(&"accessibility", &"read_aloud", true)
	var fake: FakeSpeechPort = FakeSpeechPort.with_voices({"ko": ["ko.voice.a"]})
	s.speech = fake
	var panel: MissionPanel = await _open_panel()
	var b: SpeakButton = _speak_button(panel)
	assert_bool(b.visible).is_true()
	s.settings.set_value(&"audio", &"mute_when_unfocused", false)
	b.pressed.emit()
	panel.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_int(fake.stop_calls).is_equal(0)
	assert_bool(b.is_speaking_here()).is_true()
	s.settings.set_value(&"accessibility", &"read_aloud", false)
	assert_bool(b.visible).is_false()
	assert_int(fake.stop_calls).is_equal(1)
	s.settings.set_value(&"accessibility", &"read_aloud", true)
	assert_bool(b.visible).is_true()
	# 운영체제가 다 읽으면 단추 모양이 돌아온다(_process 확인)
	b.pressed.emit()
	assert_bool(b.is_speaking_here()).is_true()
	fake.finish()
	await _sh.frames(2)
	assert_bool(b.is_speaking_here()).is_false()
	# 기본(read_aloud 끔)으로 열면 숨김
	panel.queue_free()
	await _sh.frames(1)
	s.settings.set_value(&"accessibility", &"read_aloud", false)
	var panel2: MissionPanel = await _open_panel()
	assert_bool(_speak_button(panel2).visible).is_false()


## (계획 ID 없음 — 보조) 🔊 두 개: 둘째가 말하기를 시작하면 첫째는 읽는 중 표시를 끈다(포트가 앞의 읽기를 끊는다 — stop을 더 부르지 않음)
func test_second_speaker_takes_over() -> void:
	var s: AppServices = _sh.services
	s.settings.set_value(&"accessibility", &"read_aloud", true)
	var fake: FakeSpeechPort = FakeSpeechPort.with_voices({"ko": ["ko.voice.a"]})
	s.speech = fake
	var la: Label = UiBuild.label("core.settings.read_aloud.desc")
	var lb: Label = UiBuild.label("core.settings.high_contrast.desc")
	var row: HBoxContainer = UiBuild.hbox()
	_host.add_child(row)
	row.add_child(la)
	row.add_child(lb)
	var src1: Array[Control] = [la]
	var src2: Array[Control] = [lb]
	var b1: SpeakButton = SpeakButton.create(s, src1)
	var b2: SpeakButton = SpeakButton.create(s, src2)
	row.add_child(b1)
	row.add_child(b2)
	await _sh.frames(1)
	b1.pressed.emit()
	b2.pressed.emit()
	assert_bool(b1.is_speaking_here()).is_false()
	assert_bool(b2.is_speaking_here()).is_true()
	assert_int(fake.speak_calls.size()).is_equal(2)
	assert_str(String(fake.speak_calls[1]["text"])).is_equal(tr("core.settings.high_contrast.desc"))
	assert_int(fake.stop_calls).is_equal(0)
	row.queue_free()
	await _sh.frames(1)
	assert_int(fake.stop_calls).is_equal(1)                                        # 읽던 b2만 멈춤


# ------------------------------------------------------------------------------------------------ 도우미
func _open_panel() -> MissionPanel:
	var offer: MissionOffer = _sh.services.missions.get_offer(LUMI)
	var node: MissionPanel = (load(SCENE) as PackedScene).instantiate() as MissionPanel
	node.setup(_sh.services, {"offer": offer, "mode": &"offer", "stage_id": &""})
	_host.add_child(node)
	await _sh.frames(2)
	_ensure_button(node)
	await _sh.frames(2)
	return node


## 패널의 🔊(없으면 P6 변형 — 시험이 머리 줄에 같은 위젯을 붙인다)
func _ensure_button(panel: MissionPanel) -> void:
	if panel.find_child("SpeakButton", true, false) != null:
		return
	var header: Control = panel.find_child("Header", true, false) as Control
	assert_object(header).is_not_null()
	var sources: Array[Control] = []
	for n: String in ["MissionTitle", "Briefing"]:
		var c: Control = panel.find_child(n, true, false) as Control
		if c != null:
			sources.append(c)
	assert_int(sources.size()).is_greater(0)
	print("IT-LO-09 P6 변형: MissionPanel에 SpeakButton이 아직 없어 시험이 머리 줄에 붙였다(원천 %d — ED 변경 요청)" % sources.size())
	header.add_child(SpeakButton.create(_sh.services, sources))


func _speak_button(panel: MissionPanel) -> SpeakButton:
	var b: SpeakButton = panel.find_child("SpeakButton", true, false) as SpeakButton
	assert_object(b).is_not_null()
	return b


## 패널 설명(Briefing — 없으면 미션 제목)의 화면 글(번역 뒤)
func _briefing_text(panel: MissionPanel) -> String:
	var l: Label = panel.find_child("Briefing", true, false) as Label
	if l == null:
		l = panel.find_child("MissionTitle", true, false) as Label
	assert_object(l).is_not_null()
	var t: String = l.atr(l.text).strip_edges()
	assert_str(t).is_not_empty()
	assert_str(t).is_not_equal(l.text)                                             # 키가 아니라 번역된 글
	return t


## 읽은 글에 번역 키(점으로 이은 소문자 낱말 — 예: adventure_island.stage.s01.briefing)가 그대로 섞이지 않았다
func _assert_not_keys(text: String) -> void:
	var re := RegEx.create_from_string("\\b[a-z_]+(\\.[a-z0-9_]+){2,}\\b")
	assert_object(re.search(text)).override_failure_message("key-like text read aloud: %s" % text).is_null()
