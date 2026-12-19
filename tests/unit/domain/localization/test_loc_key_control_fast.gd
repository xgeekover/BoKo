extends GdUnitTestSuite
## (P7-O3 — 조사 PB C-5, 계획 ID 없음) `LocKey.has_control_char` 빠른 길이 **예전 글자 반복과 같은 판정**인지: 아래 `_reference`는 고치기 전 코드를
## 그대로 옮긴 것이다(글자마다 unicode_at — U+0000–U+001F · U+007F–U+009F · U+202A–U+202E · U+2066–U+2069). 견본 = 범위 경계 앞뒤 · 자리(처음 · 가운데 · 끝) ·
## 코드 포인트 전수(U+0001–U+2FFF, 홀로 · 한글/영문 사이) · BMP 밖(이모지) · 빈 글 · 출시 글 전부(Core 로캘 + res://modules 로캘) · 고정 씨앗 무작위.
## 시간은 재지 않는다(성능 주장은 같은 시각 A/B만 — 메모 PHASE7_NOTES_O3). **실물**: LocKey(domain). 대역 없음.

## 범위 경계(포함 · 바로 바깥)
const EDGES: Array[int] = [1, 9, 10, 13, 31, 32, 126, 127, 128, 159, 160, 0x00B7, 0x2029, 0x202A, 0x202C, 0x202E, 0x202F, 0x2065, 0x2066,
		0x2068, 0x2069, 0x206A, 0xAC00, 0xD7A3, 0xFEFF, 0x1F600]


## 고치기 전 코드 그대로(판정 기준)
static func _reference(text: String) -> bool:
	for i: int in range(text.length()):
		var c: int = text.unicode_at(i)
		if c < 32 or (c >= 127 and c <= 159) or (c >= 0x202A and c <= 0x202E) or (c >= 0x2066 and c <= 0x2069):
			return true
	return false


static func _in_ranges(c: int) -> bool:
	return c < 32 or (c >= 127 and c <= 159) or (c >= 0x202A and c <= 0x202E) or (c >= 0x2066 and c <= 0x2069)


func _check(samples: Array[String], label: String) -> int:
	var bad: PackedStringArray = PackedStringArray()
	for s: String in samples:
		if LocKey.has_control_char(s) != _reference(s):
			bad.append(s.c_escape())
	assert_array(Array(bad)).override_failure_message("%s: %d mismatches, first %s" % [label, bad.size(), str(bad.slice(0, 5))]).is_empty()
	return samples.size()


## 경계 견본: 범위 시작 · 끝과 바로 바깥, 글의 처음 · 가운데 · 끝, 여러 개 섞임 — 기대값을 직접 적는다(기준 함수와도 대조)
func test_boundaries_match_the_ranges() -> void:
	for c: int in EDGES:
		var ch: String = String.chr(c)
		var want: bool = _in_ranges(c)
		for s: String in [ch, "가" + ch, ch + "a", "보코" + ch + "가 웃어요", "a" + ch + "b" + ch, "x".repeat(40) + ch, ch + "·…—→"]:
			assert_bool(LocKey.has_control_char(s)).override_failure_message("U+%04X in %s" % [c, s.c_escape()]).is_equal(want)
	assert_bool(LocKey.has_control_char("")).is_false()
	assert_bool(LocKey.has_control_char("보코가 웃어요 · 길 → 끝… — 「작다(<)」")).is_false()
	assert_bool(LocKey.has_control_char("😀 별 ★ ✓ 가\u00A0나 \u2028")).is_false()        # 줄 구분자 U+2028은 범위 밖(예전과 같음)
	assert_bool(LocKey.has_control_char("😀\u0085")).is_true()
	assert_bool(LocKey.has_control_char("가\u202F나\u2066")).is_true()                    # 둘째 범위 사이 값 다음 넷째 범위
	assert_bool(LocKey.has_control_char("가\u202F나\u206A")).is_false()
	assert_bool(LocKey.has_control_char("\u2067")).is_true()


## 코드 포인트 전수(U+0001–U+2FFF): 홀로 · 한글 사이 · 가운뎃점 뒤 — 기준 함수와 같은 판정
func test_every_code_point_up_to_2fff_matches_the_reference() -> void:
	var samples: Array[String] = []
	for cp: int in range(1, 0x3000):
		var ch: String = String.chr(cp)
		samples.append(ch)
		samples.append("가" + ch + "a")
		samples.append("ab·" + ch)
	assert_int(_check(samples, "code points")).is_equal(3 * 0x2FFF)


## 출시 글 전부(Core 로캘 · res://modules 로캘 messages 값) + 고정 씨앗 무작위 글 — 기준 함수와 같은 판정
func test_shipped_texts_and_random_strings_match_the_reference() -> void:
	var texts: Array[String] = []
	var dirs: Array[String] = []
	for d: String in DirAccess.get_directories_at("res://localization"):
		dirs.append("res://localization".path_join(d))
	for m: String in DirAccess.get_directories_at("res://modules"):
		dirs.append("res://modules".path_join(m).path_join("locales"))
	for dir: String in dirs:
		for f: String in DirAccess.get_files_at(dir):
			if not f.ends_with(".json"):
				continue
			var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(f)))
			if doc is Dictionary and (doc as Dictionary).get("messages", null) is Dictionary:
				for v: Variant in ((doc as Dictionary)["messages"] as Dictionary).values():
					if v is String:
						texts.append(v)
	assert_int(texts.size()).override_failure_message("shipped texts").is_greater(1000)
	_check(texts, "shipped")
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261219
	var random: Array[String] = []
	for _k: int in range(5000):
		var s: String = ""
		for _j: int in range(rng.randi_range(0, 16)):
			var r: float = rng.randf()
			if r < 0.25:
				s += String.chr(EDGES[rng.randi_range(0, EDGES.size() - 1)])
			elif r < 0.6:
				s += String.chr(rng.randi_range(0xAC00, 0xD7A3))
			else:
				s += String.chr(rng.randi_range(33, 126))
		random.append(s)
	_check(random, "random")
