extends GdUnitTestSuite
## 개인정보 검사기(tools/development/privacy_scan.gd — LG-T01이 실제 로그에 쓸 것) 자기 검증.
## 견본 = fixtures/privacy_sample.log(합성 — 닉네임·OS 절대 경로 3종·사용자 이름·user:// 실제 경로 꼴을 심은 줄 + 깨끗한 줄).
## 견본의 "/Users/fixture_user" 등은 꾸민 값이다(실제 컴퓨터 경로·이름 아님).
## TEST_PLAN §3.10 표의 파일(tests/integration/logging/test_log_privacy.gd)은 LG-T01(P1-E)과 함께 P1-E 소유라 이 위치에 둔다(N-C12).

const PrivacyScan = preload("res://tools/development/privacy_scan.gd")
const SAMPLE := "res://tests/unit/infrastructure/logging/fixtures/privacy_sample.log"
const TERMS := {"nicknames": ["테스트보코닉"], "usernames": ["fixture_user"], "absolute_paths": ["/custom/data/BoKo"]}


func _pairs(findings: Array[Dictionary]) -> Array:
	var out: Array = []
	for f: Dictionary in findings:
		out.append("%d:%s" % [int(f["line"]), String(f["kind"])])
	out.sort()
	return out


## @test-id LG-T02
func test_privacy_scanner_selftest() -> void:
	var findings := PrivacyScan.scan_file(SAMPLE, TERMS)
	# 심은 줄(2~6·14)을 모두, 그리고 그것만 찾는다 — 깨끗한 줄(1·7~13: user://·res://·<home> 치환·낱말 "users"·"home"·
	# 사용자 이름이 더 긴 낱말의 일부)은 통과
	var expected: Array = ["2:nickname", "3:abs_path", "3:username", "4:abs_path", "4:username", "5:abs_path", "5:username", "6:username",
			"14:abs_path"]
	expected.sort()
	assert_array(_pairs(findings)).override_failure_message(PrivacyScan.describe(findings)).is_equal(expected)
	# 아무것도 안 잡는 검사기가 아님: 줄마다 따로 돌려도 같은 판정
	var lines := FileAccess.get_file_as_string(SAMPLE).split("\n")
	for clean_line: int in [1, 7, 8, 9, 10, 11, 12, 13]:
		assert_array(PrivacyScan.scan_text(lines[clean_line - 1], TERMS)).override_failure_message("line %d" % clean_line).is_empty()
	# 윈도 경로는 드라이브 글자까지 보고한다
	var win := PrivacyScan.scan_text(lines[4], {})
	assert_int(win.size()).is_equal(1)
	assert_str(String(win[0]["match"])).is_equal("C:\\Users\\")


func test_scanner_edge_cases() -> void:
	# 검사할 파일이 없으면 통과하지 않는다
	var miss := PrivacyScan.scan_file("res://tests/unit/infrastructure/logging/fixtures/none.log", TERMS)
	assert_int(miss.size()).is_equal(1)
	assert_str(String(miss[0]["kind"])).is_equal("missing")
	# 대소문자: 경로 표지·사용자 이름은 무시, 닉네임은 그대로
	assert_int(PrivacyScan.scan_text("/USERS/x", {}).size()).is_equal(1)
	assert_int(PrivacyScan.scan_text("by FIXTURE_USER.", TERMS).size()).is_equal(1)
	# "user" 같은 짧은 이름도 user:// 체계 이름에는 걸리지 않는다
	assert_array(PrivacyScan.scan_text("saved user://saves/slot_1.json", {"usernames": ["user"]})).is_empty()
	assert_int(PrivacyScan.scan_text("hello user", {"usernames": ["user"]}).size()).is_equal(1)
	# BokoLog.redact()를 거친 줄은 깨끗하다(2차 방어가 검사기 기준을 만족)
	var redacted := BokoLog.redact("open /Users/fixture_user/Library/x and C:\\Users\\fixture_user\\y and /home/fixture_user/z")
	assert_array(PrivacyScan.scan_text(redacted, {"usernames": ["fixture_user"]})).override_failure_message(redacted).is_empty()
