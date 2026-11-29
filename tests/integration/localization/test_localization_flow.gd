extends GdUnitTestSuite
## I5 Localization 연동(TEST_PLAN §3.8) — P1-C 몫 IT-LO-05·07 + IT-LO-08 보조 검사(ID 없음 — 계획 ID는 실제 화면 창 모드 검사로, F-10). **실물**: LocalizationManager + GodotTranslationAdapter(TranslationServer
## 메인 도메인) + CoreDataLoader(실제 res://localization) + 동봉 글꼴. 대역: MemoryLogSink(로그 단언), StubPlatform(이 파일 안 내부 클래스 —
## 로케일 고정, P1-B FakePlatform을 만들지 않으려고). IT-LO-01·03·04·06은 P1-E(앱 부팅·화면 필요)가 이 파일에 더한다.
## DT-6: 테스트마다 로케일 ko로 시작, 등록한 Translation은 after_test에서 지운다.


class StubPlatform:
	extends PlatformPort
	func get_os_family() -> StringName: return &"other"
	func get_preferred_locale() -> String: return "ko"
	func is_debug_build() -> bool: return true
	func has_build_feature(_tag: StringName) -> bool: return false
	func get_user_args() -> PackedStringArray: return PackedStringArray()
	func apply_display(_window_mode: StringName, _vsync: bool, _max_fps: int) -> void: pass
	func get_user_data_dir_display() -> String: return "user://"
	func get_screen_scale() -> float: return 1.0
	func get_memory_usage_bytes() -> int: return 0
	func request_quit(_exit_code: int) -> void: pass
	func acquire_instance_lock(_root: String) -> InstanceLockResult: return InstanceLockResult.new()
	func refresh_instance_lock() -> bool: return true
	func release_instance_lock() -> void: pass


const JUA := "res://assets/fonts/Jua-Regular.ttf"
const PRE_REGULAR := "res://assets/fonts/Pretendard-Regular.otf"
## IT-LO-08 대체 배치(와이어프레임 상자 — **P1-E 실제 화면이 아니다**, N-C13). 첫 일치 규칙이 이긴다.
## [키 접두(끝이 "."이면 접두, 아니면 정확히), 역할, 글꼴, 크기 px, 글자 상자 폭 px, 최대 줄 수, 85% 축소 허용(UI_UX_SPEC §9.1 버튼·칩·탭)]
## 폭 근거: WF-02 메뉴 버튼 544(아이콘 40 + 여백 72 빼서 432) · 로고 상자 720 · WF-11 탭 280(→168)·언어 카드 400(→352) ·
## WF-14 확인 상자 720(본문 624)·버튼 280(→232)·토스트 640(→544)·로딩 640 · WF-10 일시정지 버튼 560(→448) · 크기 토큰 UI_UX_SPEC §7.4.
const BOXES: Array = [
	["core.brand.product_name", "title", "jua", 40, 720, 1, false],
	["core.brand.name", "title", "jua", 40, 720, 1, false],
	["core.brand.message", "message", "jua", 28, 720, 1, false],
	["core.brand.slogan", "slogan", "jua", 26, 1100, 1, false],
	["core.ui.menu.version", "caption", "pre", 22, 480, 1, false],
	["core.ui.menu.", "button", "jua", 26, 432, 1, true],
	["core.ui.toast.", "toast", "pre", 24, 544, 2, false],   # WF-14 §2 토스트 640×80 = 24 px × 1.45 줄 높이 2줄(N-C13 — §1.3 "1줄"과 어긋남)
	["core.ui.notice.boot_failed.retry", "button", "jua", 26, 232, 1, true],
	["core.ui.ok", "button", "jua", 26, 232, 1, true],
	["core.ui.back", "button", "jua", 26, 232, 1, true],
	["core.ui.close", "button", "jua", 26, 232, 1, true],
	["core.ui.undo", "button", "jua", 26, 232, 1, true],
	["core.ui.notice.", "notice", "pre", 24, 624, 4, false],
	["core.dialog.quit.title", "h2", "jua", 32, 624, 1, false],
	["core.dialog.quit.confirm", "button", "jua", 26, 232, 1, true],
	["core.dialog.quit.cancel", "button", "jua", 26, 232, 1, true],
	["core.dialog.", "body", "pre", 24, 624, 2, false],
	["core.settings.tab.", "tab", "jua", 26, 168, 1, true],
	["core.settings.language.desc", "caption", "pre", 22, 560, 2, false],
	["core.settings.language.", "card", "jua", 26, 352, 1, true],
	["core.settings.audio.", "label", "pre", 24, 240, 1, false],
	["core.settings.defaults", "button", "jua", 26, 232, 1, true],
	["core.ui.settings.title", "title", "jua", 40, 960, 1, false],
	["core.ui.pause.title", "title", "jua", 40, 960, 1, false],
	["core.ui.test_scene.title", "title", "jua", 40, 960, 1, false],
	["core.ui.pause.", "button", "jua", 26, 448, 1, true],
	["core.ui.loading", "body", "pre", 24, 640, 2, false],
	["core.parent.", "notice", "pre", 24, 624, 4, false],
	["", "body", "pre", 24, 960, 3, false],
]

var _sink: MemoryLogSink
var _adapter: GodotTranslationAdapter
var _events: EventManager
var _lm: LocalizationManager


func before_test() -> void:
	TranslationServer.set_locale("ko")
	_sink = MemoryLogSink.new()
	_adapter = GodotTranslationAdapter.new()
	_events = EventManager.new()
	var sinks: Array[LogSinkPort] = [_sink]
	_lm = LocalizationManager.new(_adapter, CoreDataLoader.new(), StubPlatform.new(), _events, BokoLog.new(sinks, BokoLog.Level.DEBUG))


func after_test() -> void:
	_adapter.clear()
	TranslationServer.set_locale("ko")
	_events.dispose()
	assert_array(_sink.unconsumed_errors()).override_failure_message(str(_sink.unconsumed_errors())).is_empty()


func _load() -> void:
	var r := _lm.load_core_catalogs()
	assert_bool(r.ok).override_failure_message(str(r.to_dict())).is_true()


## @test-id IT-LO-05
func test_fallback_order() -> void:
	_load()
	# 시험용 출처(모듈 꼴 이름)에 한쪽 로케일에만 있는 키를 넣는다 — 실제 Core 카탈로그는 키 집합이 같아(L10N-T01) 이런 키가 없다
	assert_bool(_lm.register_catalog(&"fallback_isle", "ko", {"fallback_isle.ui.ko_only": "한국어에만 있는 문장"}).ok).is_true()
	assert_bool(_lm.register_catalog(&"fallback_isle", "en", {"fallback_isle.ui.en_only": "Only in English"}).ok).is_true()
	# 현재(en)에 없음 → en에도 없음 → ko 문장
	assert_bool(_lm.set_locale("en").ok).is_true()
	assert_str(_lm.translate("fallback_isle.ui.ko_only")).is_equal("한국어에만 있는 문장")
	# 현재(ko)에 없음 → en 문장
	assert_bool(_lm.set_locale("ko").ok).is_true()
	assert_str(_lm.translate("fallback_isle.ui.en_only")).is_equal("Only in English")
	# 현재 로케일에 있으면 그것
	assert_str(_lm.translate("core.ui.menu.quit")).is_equal("끝내기")
	# 둘 다 없는 키 → 키 그대로 + 경고 로그(키마다 한 번)
	assert_int(_sink.count(BokoLog.Level.WARN, &"i18n")).is_equal(0)
	assert_str(_lm.translate("fallback_isle.ui.nowhere")).is_equal("fallback_isle.ui.nowhere")
	assert_str(_lm.translate("fallback_isle.ui.nowhere")).is_equal("fallback_isle.ui.nowhere")
	var warns := _sink.find(BokoLog.Level.WARN, &"i18n")
	assert_int(warns.size()).is_equal(1)
	assert_str(String((warns[0]["data"] as Dictionary)["key"])).is_equal("fallback_isle.ui.nowhere")
	# 기록: 엔진 자동 번역(Control·tr())의 대체는 internationalization/locale/fallback(= en) 하나뿐 — ko로는 가지 않는다
	assert_str(String(ProjectSettings.get_setting("internationalization/locale/fallback"))).is_equal("en")
	assert_str(TranslationServer.translate("fallback_isle.ui.en_only")).is_equal("Only in English")
	_lm.set_locale("en")
	assert_str(TranslationServer.translate("fallback_isle.ui.ko_only")).is_equal("fallback_isle.ui.ko_only")


## @test-id IT-LO-07
func test_core_catalog_completeness() -> void:
	_load()
	var ko: Dictionary = _lm.core_messages("ko")
	var en: Dictionary = _lm.core_messages("en")
	assert_int(ko.size()).is_greater(0)
	assert_array(ko.keys()).contains_exactly_in_any_order(en.keys())
	assert_array(Array(_adapter.loaded_locales())).contains(["en", "ko"])
	var problems := PackedStringArray()
	var ko_out: Dictionary = {}
	for loc: String in ["ko", "en"]:
		_lm.set_locale(loc)
		var src: Dictionary = ko if loc == "ko" else en
		for k: Variant in src.keys():
			var key := String(k)
			var shown := TranslationServer.translate(key)   # 등록 뒤 엔진 번역 경로(tr()·자동 번역과 같다)
			if shown == key:
				problems.append("%s: %s not translated" % [loc, key])
			elif shown != String(src[k]):
				problems.append("%s: %s = %s (expected %s)" % [loc, key, shown, String(src[k])])
			if loc == "ko":
				ko_out[key] = shown
			elif LocKey.placeholders(shown) != LocKey.placeholders(String(ko_out.get(key, ""))):
				problems.append("placeholders differ for %s" % key)
			if not _lm.has_key(key, loc):
				problems.append("%s: has_key false for %s" % [loc, key])
	assert_array(Array(problems)).override_failure_message("\n".join(problems)).is_empty()
	assert_array(Array(_lm.missing_keys(PackedStringArray(ko.keys()), "en"))).is_empty()


func _box_for(key: String) -> Array:
	for b: Array in BOXES:
		var p := String(b[0])
		if p.is_empty() or key == p or (p.ends_with(".") and key.begins_with(p)):
			return b
	return BOXES[BOXES.size() - 1]


## IT-LO-08 **보조 검사**(계획 ID 없음 — 수정 라운드 F-10, Queen D-046 Q-E6: ID는 실제 화면 검사 tests/ui/test_shell_windowed.gd
## test_pseudo_locale_xx_no_overflow로 옮겼다. 이 함수는 화면이 없는 키까지 와이어프레임 상자로 미리 재는 headless 보조로 남는다).
## 의사 로캘 `xx`(1.4배·악센트·【】)를 실제 TranslationServer로 켜고, Phase 1 키마다 와이어프레임 상자에 동봉 글꼴로 넣어 넘침을 잰다:
## 1줄 요소 = 글자 폭 ≤ 상자 폭(버튼·칩·탭은 85%까지 줄여서 — UI_UX_SPEC §9.1), 여러 줄 요소 = Label(자동 줄바꿈) 줄 수 ≤ 상자가 담는 줄 수.
## 같은 상자를 ko·en 실제 문장에도 잰다(대조). 모든 로케일에서 값이 같은 고정 문자열(제품명·핵심 메시지·언어 이름 — UI_UX_SPEC §9.3 L-5
## "안 바뀐 글자" 허용 목록)은 번역으로 길어지지 않으므로 xx에서도 원문 길이로 잰다(꺾쇠는 확인).
## **한계(N-C13)**: 상자는 와이어프레임 값으로 만든 대체 배치다. 화면 19종 × 해상도 × 배율의 UX-A03 기하 검사(P1-E 화면·창 모드)를
## 대신하지 않는다 — 실제 화면 순회는 IT-LO-08(창 모드)이 한다.
func test_pseudo_locale_wireframe_boxes_no_overflow() -> void:
	_load()
	assert_bool(_lm.register_pseudo_locale().ok).is_true()
	var jua := FontVariation.new()   # 제목·버튼 글꼴 + 대체(얕은 duplicate() 금지 — BRIEF §8)
	jua.base_font = load(JUA) as Font
	jua.fallbacks = [load(PRE_REGULAR) as Font]
	var pre := load(PRE_REGULAR) as Font
	var stage := Control.new()
	stage.size = Vector2(1920, 1080)
	add_child(stage)
	var ko: Dictionary = _lm.core_messages("ko")
	var en: Dictionary = _lm.core_messages("en")
	var labels: Array[Array] = []   # [key, label, box]
	for k: Variant in en.keys():
		var key := String(k)
		var box := _box_for(key)
		var label := Label.new()
		label.text = key   # 키를 넣고 엔진 자동 번역으로 보인다(ARCHITECTURE §5.7)
		label.add_theme_font_override("font", jua if String(box[2]) == "jua" else pre)
		label.add_theme_font_size_override("font_size", int(box[3]))
		label.custom_minimum_size = Vector2(float(box[4]), 0)
		label.size = Vector2(float(box[4]), 0)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if int(box[5]) > 1 else TextServer.AUTOWRAP_OFF
		stage.add_child(label)
		labels.append([key, label, box])
	var problems := PackedStringArray()
	var report := PackedStringArray()
	for loc: String in ["ko", "en", PseudoLocale.LOCALE]:
		assert_bool(_lm.set_locale(loc).ok).is_true()
		await get_tree().process_frame
		await get_tree().process_frame
		for item: Array in labels:
			var key := String(item[0])
			var label: Label = item[1]
			var box: Array = item[2]
			var shown := TranslationServer.translate(key)
			var invariant := String(ko.get(key, "")) == String(en[key])
			if loc == PseudoLocale.LOCALE:
				if not PseudoLocale.is_pseudo(shown):
					problems.append("%s: not pseudo-translated (%s)" % [key, shown])
					continue
				if shown.length() < ceili(String(en[key]).length() * PseudoLocale.EXPAND_RATIO):
					problems.append("%s: pseudo text shorter than 1.4x" % key)
			var font: Font = jua if String(box[2]) == "jua" else pre
			var width := float(box[4])
			if int(box[5]) == 1:
				var measured: String = String(en[key]) if loc == PseudoLocale.LOCALE and invariant else shown
				var px := int(box[3])
				var fit_px: int = floori(px * 0.85) if bool(box[6]) else px
				var w := font.get_string_size(measured, HORIZONTAL_ALIGNMENT_LEFT, -1, fit_px).x
				report.append("%s %s %s %.0f/%.0f@%d" % [loc, key, String(box[1]), w, width, fit_px])
				if w > width:
					problems.append("%s %s (%s): %.0f px > %.0f px at %d px — \"%s\"" % [loc, key, String(box[1]), w, width, fit_px, measured])
			else:
				var lines := label.get_line_count()
				report.append("%s %s %s %d/%d lines" % [loc, key, String(box[1]), lines, int(box[5])])
				if lines > int(box[5]):
					problems.append("%s %s (%s): %d lines > %d — \"%s\"" % [loc, key, String(box[1]), lines, int(box[5]), shown])
	stage.queue_free()
	assert_int(labels.size()).is_greater(30)
	assert_array(Array(problems)).override_failure_message("\n".join(problems) + "\n--\n" + "\n".join(report)).is_empty()
