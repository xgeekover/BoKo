extends GdUnitTestSuite
## (P6-F2 BUG-0083 보조 — 회귀 표지는 읽어 주기 어댑터 쪽) 모듈 글 안 태그 꼴 · 제어 문자 = LOC_BAD_VALUE(MODULE_SYSTEM §3.4 기존 코드 —
## 새 코드 없음, M6 수 157 그대로): 외부 모듈 = 오류(격리) · builtin = 경고(그대로 불러옴). 홑 글자 「<」·「>」·「&」는 통과.
## 구동 = tests/module/module_case_runner.gd(기준 manifest_cases/sky_garden_min + 패치 → 제품 ModuleValidator FULL · 실물 Core 데이터).
## Mock: InMemoryModuleSource·FakeModuleProbe. 실물: 검증기·JsonCatalogLoader 규칙·LocKey.

const Runner := preload("res://tests/module/module_case_runner.gd")
const HINT_KEY: String = "sky_garden_min.stage.s01.hint.1"
const BASE_EN: String = "res://tests/fixtures/modules/manifest_cases/sky_garden_min/locales/en.json"


## 원본 en.json 글에서 그 힌트 값 한 곳만 바꾼다(text_replace — 제어 문자는 JSON 이스케이프 \uXXXX로 써서 파일이 올바른 JSON이게)
func _case(value: String, external: bool) -> Dictionary:
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BASE_EN))
	var orig: String = String((doc["messages"] as Dictionary)[HINT_KEY])
	var c: Dictionary = {"case_id": "F2-0083", "label": value.c_escape(), "options": {"solve": false},
			"patch": [{"op": "text_replace", "file": "locales/en.json", "find": JSON.stringify(orig), "replace": _json_string(value)}], "expect": {}}
	if external:
		c["sources"] = [{"name": "user", "trust": "external"}]
	return c


## JSON 문자열 글(따옴표 포함) — 따옴표·역슬래시 · U+0020 밑 · U+007F~U+009F · 양방향 제어는 \uXXXX
static func _json_string(v: String) -> String:
	var out := PackedStringArray(["\""])
	for i: int in range(v.length()):
		var c: int = v.unicode_at(i)
		if c == 34 or c == 92:
			out.append("\\" + v.substr(i, 1))
		elif c < 32 or (c >= 127 and c <= 159) or (c >= 0x202A and c <= 0x202E) or (c >= 0x2066 and c <= 0x2069):
			out.append("\\u%04x" % c)
		else:
			out.append(v.substr(i, 1))
	out.append("\"")
	return "".join(out)


func _bad_value(rec: ModuleRecord) -> Array[ModuleIssue]:
	var out: Array[ModuleIssue] = []
	for i: ModuleIssue in rec.issues:
		if i.code == &"LOC_BAD_VALUE":
			out.append(i)
	return out


func test_markup_and_control_chars_in_module_text() -> void:
	for v: String in ["<silence msec=\"60000\"/>Go", "Go <volume level=\"100\">now</volume>", "Go\u0007 now", "Go\nnow", "Go \u202Enow"]:
		var ext: Dictionary = Runner.run_case(_case(v, true))
		assert_str(str(ext["error"])).is_empty()
		var rec: ModuleRecord = ext["record"]
		var bad: Array[ModuleIssue] = _bad_value(rec)
		assert_int(bad.size()).override_failure_message("external %s → %s" % [v.c_escape(), ext["actual"]]).is_equal(1)
		if bad.size() == 1:
			assert_bool(bad[0].is_error()).is_true()
			assert_str(bad[0].file).is_equal("locales/en.json")
		assert_bool(rec.has_errors()).is_true()
		var bi: Dictionary = Runner.run_case(_case(v, false))
		var brec: ModuleRecord = bi["record"]
		var bbad: Array[ModuleIssue] = _bad_value(brec)
		assert_int(bbad.size()).override_failure_message("builtin %s → %s" % [v.c_escape(), bi["actual"]]).is_equal(1)
		if bbad.size() == 1:
			assert_bool(bbad[0].is_error()).is_false()
		assert_bool(brec.has_errors()).override_failure_message(str(bi["actual"])).is_false()
	# 출시 글에 있는 홑 글자 꼴은 통과(외부여도)
	for ok: String in ["Pori & Sori's Fork", "size > 4 then", "less (<)", "a < b > c"]:
		var r: Dictionary = Runner.run_case(_case(ok, true))
		var orec: ModuleRecord = r["record"]
		assert_int(_bad_value(orec).size()).override_failure_message("%s → %s" % [ok, r["actual"]]).is_equal(0)
		assert_bool(orec.has_errors()).override_failure_message(str(r["actual"])).is_false()
