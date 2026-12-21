extends GdUnitTestSuite
## (P7-F — Phase 7 단계 6, 결함 회귀 · 계획 ID 없음) BUG-0101: 그 언어 운영체제 음성이 없어 설정 「보기 편하게」의 읽어 주기 줄이 숨은 뒤 게임을 켠 채 음성을
## 깔면(깔려면 앱을 떠난다) **앱 창이 포커스를 다시 얻은 뒤** 줄이 다시 나타나는가 — 그리고 BUG-0095(음성 목록 기억 — 운영체제 질의는 언어당 한 번)를 되돌리지
## 않는가(음성이 있던 목록은 포커스를 다시 얻어도 다시 묻지 않음).
## 고침 = 음성 어댑터가 앱 창(조립이 준 SceneTree root)의 focus_entered를 들어 "음성 없음"으로 기억한 언어만 잊는다 + 설정 화면이 그 탭을 보고 있으면 줄을
## 다시 판정(창 신호를 미뤄 받음). 고치기 전 코드(`ac7d1001`)에서는 ② 이후가 실패한다(메모 `PHASE7_NOTES_F.md` 3절).
## **실물**: 셸(App.boot · UIManager · 설정 화면 · SettingsService · LocalizationManager) · **제품 조립 길**(CompositionRoot — speech 키로 넣은 어댑터
##   하위 클래스도 `is GodotSpeechAdapter` 분기를 탄다 — 설정 버스 · 앱 창 구독) · GodotSpeechAdapter(기억 · 잊기 — 이 시험의 대상).
## **대역**: 운영체제 음성 질의 한 자리(`_voices`)만 바꿔 세는 하위 클래스(BUG-0095 시험과 같은 방식 — 소리 0 · 엔진 tts 호출 0). 앱 창 포커스 = headless라
##   운영체제 사건이 없으므로 root 창의 `focus_entered`를 시험이 낸다(운영체제가 창을 다시 앞으로 가져올 때 엔진이 내는 신호와 같은 신호).

const ShellFixture = preload("res://tests/integration/app/shell_fixture.gd")


## 운영체제 음성 질의만 바꾼 어댑터 — 기억 · 잊기 · 고르기는 실물 그대로. 말하기 · 멈추기는 소리를 내지 않는다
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
var _speech: CountingSpeech = null


func before_test() -> void:
	_speech = CountingSpeech.new()
	_sh = ShellFixture.new()
	await _sh.open(self, {"speech": _speech})


func after_test() -> void:
	var s: AppServices = _sh.services
	s.settings.set_locale("ko")
	await _sh.close()
	_speech = null
	assert_array(_sh.mem_log.unconsumed_errors()).override_failure_message(str(_sh.mem_log.unconsumed_errors())).is_empty()


## 앱 창이 포커스를 다시 얻음(운영체제 사건 대신 같은 엔진 신호 — 머리 주석) → 미룬 받기가 돌 때까지 두 틀
func _focus_back() -> void:
	get_tree().root.focus_entered.emit()
	await _sh.frames(2)


func _open_accessibility() -> Control:
	var st: Control = _sh.ui().push(&"settings", {})
	assert_object(st).override_failure_message("settings did not open").is_not_null()
	await _sh.frames(2)
	st.call(&"select_tab", &"accessibility")
	await _sh.frames(1)
	return st


static func _row_shown(st: Control) -> bool:
	var row: Control = st.find_child("Row_read_aloud", true, false) as Control
	return row != null and row.is_visible_in_tree()


func _assert_calls(want: Array[String], where: String) -> void:
	assert_array(Array(_speech.os_calls)).override_failure_message("OS voice list asked %d times %s - want %s (%s)" % [_speech.os_calls.size(),
			str(_speech.os_calls), str(want), where]).is_equal(want)


## @test-id BUG-0101
## ① ko 음성 없음 → 「보기 편하게」 줄 숨김(질의 1) ② 탭을 연 채 음성을 깔고 앱 창이 포커스를 다시 얻음 → 탭을 다시 열지 않아도 줄 나타남(질의 2) ③ 닫고 다시
## 열어도 보임 · 질의 그대로 ④ 음성이 있는 동안 포커스를 다시 얻어도 다시 묻지 않음(BUG-0095) ⑤ 음성을 지우고 돌아와도 그 언어는 기억(음성이 있던 목록 —
## 다시 묻지 않음, 알려진 한계 — 메모 3절) ⑥ 언어를 en(음성 없음)으로 → 줄 숨김(질의 3) → 그 언어 음성을 깔고 돌아와 탭을 다시 엶 → 보임(질의 4).
func test_read_aloud_row_comes_back_after_a_voice_is_installed() -> void:
	var s: AppServices = _sh.services
	assert_bool(s.speech == _speech).override_failure_message("the shell did not take the counting adapter").is_true()
	# ① 음성 없음
	var st: Control = await _open_accessibility()
	assert_bool(_row_shown(st)).override_failure_message("① the read-aloud row is shown without a voice").is_false()
	_assert_calls(["ko"], "①")
	# ② 탭을 연 채 운영체제 음성을 깔고(앱 밖) 돌아옴
	_speech.os_voices["ko"] = PackedStringArray(["ko.voice.a"])
	await _focus_back()
	assert_bool(_row_shown(st)).override_failure_message(
			"② the read-aloud row stayed hidden after installing a voice and coming back - BUG-0101").is_true()
	_assert_calls(["ko", "ko"], "② asked again once after coming back")
	# ③ 닫고 다시 열기
	_sh.ui().pop()
	await _sh.frames(2)
	st = await _open_accessibility()
	assert_bool(_row_shown(st)).override_failure_message("③ the row is hidden after reopening").is_true()
	_assert_calls(["ko", "ko"], "③ reopen uses the remembered list")
	# ④ 음성이 있는 동안 포커스를 다시 얻음 — 다시 묻지 않는다(BUG-0095)
	await _focus_back()
	_sh.ui().pop()
	await _sh.frames(2)
	st = await _open_accessibility()
	assert_bool(_row_shown(st)).is_true()
	_assert_calls(["ko", "ko"], "④ focus back with a voice must not ask the OS again (BUG-0095)")
	# ⑤ 음성을 지우고 돌아옴 — 음성이 있던 목록은 그대로(알려진 한계)
	_speech.os_voices.erase("ko")
	await _focus_back()
	_assert_calls(["ko", "ko"], "⑤ a list with voices is kept")
	_sh.ui().pop()
	await _sh.frames(2)
	# ⑥ 다른 언어(음성 없음) → 깔고 돌아옴 → 다시 엶
	assert_bool(s.settings.set_locale("en").ok).is_true()
	await _sh.frames(2)
	st = await _open_accessibility()
	assert_bool(_row_shown(st)).override_failure_message("⑥ the row is shown for en without an en voice").is_false()
	_assert_calls(["ko", "ko", "en"], "⑥ en")
	_sh.ui().pop()
	await _sh.frames(2)
	_speech.os_voices["en"] = PackedStringArray(["en.voice.a"])
	await _focus_back()
	st = await _open_accessibility()
	assert_bool(_row_shown(st)).override_failure_message("⑥ the en row stayed hidden after installing an en voice - BUG-0101").is_true()
	_assert_calls(["ko", "ko", "en", "en"], "⑥ en asked again once")
	_sh.ui().pop()
	await _sh.frames(2)


## (BUG-0101 짝 — 태그 없음) 제품 조립 그대로(`product_speech` — 실물 GodotSpeechAdapter): 앱 창(SceneTree root)의 focus_entered에 어댑터 구독이 하나
## 있고, 어댑터를 풀면 남지 않는다. 다시 이어도(watch_focus 두 번) 하나.
func test_composition_root_wires_the_adapter_to_the_app_window() -> void:
	var product: AppServices = TestServices.build({"product_speech": true})
	assert_bool(product.speech is GodotSpeechAdapter).is_true()
	var root: Window = get_tree().root
	assert_int(_subscriptions(root, product.speech)).override_failure_message("the product speech adapter does not listen to the app window focus").is_equal(1)
	(product.speech as GodotSpeechAdapter).watch_focus(root)
	assert_int(_subscriptions(root, product.speech)).override_failure_message("watching twice made two subscriptions").is_equal(1)
	(product.speech as GodotSpeechAdapter).unwatch_focus()
	assert_int(_subscriptions(root, product.speech)).is_equal(0)
	product.dispose()


static func _subscriptions(root: Window, target: Object) -> int:
	var n: int = 0
	for c: Dictionary in root.focus_entered.get_connections():
		var cb: Callable = c["callable"]
		if cb.get_object() == target:
			n += 1
	return n
