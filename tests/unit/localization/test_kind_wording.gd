extends GdUnitTestSuite
## (P8-N N6 — 계획 ID 없음, 회귀 시험) REQ-PROG-017 · REQ-UI-904: 아이가 보는 글에 꾸짖는 말 · 낙인 · 비교 · 재촉 · 되풀이를 짚는 말이 없다.
## 금지 낱말의 근거 = GAME_DESIGN 7.8절 F5 · UI_UX_SPEC 1.4절 표의 "금지" 줄. 전에는 사람이 읽는 확인 목록뿐이었다(R-γ 2차 5절).
## 보는 글: 실패 · 경고 · 힌트 · 격려만 고르지 않고 **ko · en 글 파일 전부**(Core 전부 + 모듈 전부)의 모든 문장 — 종류를 고르면 새 키가 빠진다.
## "또" · "again"은 문장의 일이 되풀이인 곳(반복 블록 · 로봇 셋의 말버릇)도 있어 **실패 뒤에 보이는 글**(AFTER_FAILURE)에서만 넓게 막는다.
## 실물: localization/ · modules/*/locales/ 파일, 정본 문서 두 장. 대역 없음.

const GAME_DESIGN: String = "res://docs/game-design/GAME_DESIGN.md"
const UI_UX: String = "res://docs/game-design/UI_UX_SPEC.md"
## 규칙마다 {ko, en, only(있으면 그 머리의 키만)} — 정규식, 대소문자 무관
const RULES: Dictionary = {
	"calls it wrong": {
		"ko": "틀렸|틀린|틀려|틀리|오답",
		"en": "\\bwrong\\b|\\bincorrect\\b|\\bnot right\\b|\\bmistakes?\\b"},
	"says failure": {
		"ko": "실패",
		"en": "\\bfail(s|ed|ing|ure|ures)?\\b"},
	"points at doing it again": {
		"ko": "(^|[\\s'\"])또\\s*[?!…]|또 여기|또 틀|또 떨어졌|또 빠졌|자꾸|(\\d|\\})번(째)? (틀|실패|떨어)",
		"en": "^again\\b\\s*[?!]|\\b(not|here|wrong|failed|fell|stuck) again\\b|\\bkeep (failing|falling|missing)\\b"},
	"points at doing it again (after a failure)": {
		"ko": "(^|[\\s'\"])또([\\s?!….,]|$)",
		"en": "\\b(blocked|down|there|this|that|it) again\\b|\\byet again\\b|\\bonce more\\b",
		"only": ["core.fail.", "core.warn.", "core.validate.", "core.ui.fail.", "core.ui.status.", "core.ui.event.", "core.ui.banner."]},
	"blames or labels the child": {
		"ko": "왜 (못|안|아직|이것)|이것도 못|바보|멍청|한심|답답하|게으|못난|못하네|못하는구나|쉬운데|네 (잘못|탓)|너 때문|혼나",
		"en": "\\bwhy (can't|couldn't|didn't|don't|won't) you\\b|\\byour fault\\b|\\bstupid\\b|\\bdumb\\b|\\blazy\\b|\\bshame\\b|\\bbad (job|at)\\b|\\bnot good enough\\b|\\byou (failed|lost|missed)\\b"},
	"compares with others": {
		"ko": "다른 친구들|친구들은|다른 아이|남들|꼴찌",
		"en": "\\bother (kids|children|friends|players)\\b|\\beveryone else\\b|\\bthan (others|your friends|other)\\b"},
	"hurries the child": {
		"ko": "시간이 (얼마|없|다 됐)|얼마 안 남|서둘|서두르|빨리|얼른|늦었|늦기 전|마지막 기회",
		"en": "\\bhurry\\b|\\bquick(ly)?\\b|\\brunning out\\b|\\btime('s| is) (up|almost)\\b|\\btime left\\b|\\btoo late\\b|\\blast chance\\b"},
	"counts tries or chances": {
		"ko": "남은 (기회|횟수)|기회(가|는)|목숨|\\{(attempts?|tries|fails?|failures|fail_count)\\}",
		"en": "\\b(tries|attempts|lives|chances) (left|remaining)\\b|\\{(attempts?|tries|fails?|failures|fail_count)\\}"},
}
## 규칙에 걸리지만 괜찮은 문장 — 까닭 필수, 더는 걸리지 않는 줄이 남으면 실패(낡은 예외 금지). [로케일, 키, 규칙] → 까닭
const EXCEPTIONS: Array[Array] = [
	["en", "core.fail.internal_error", "calls it wrong", "게임이 스스로 잘못됐다고 말함 — 아이가 아니라 게임이 주어"],
	["en", "core.validate.bad_node_id", "calls it wrong", "블록 자료가 깨짐(편집기로는 만들 수 없는 상태) — 주어가 블록 이름표"],
	["en", "core.validate.bad_node_seq", "calls it wrong", "위와 같음 — 주어가 블록 번호"],
	["ko", "core.learn.problem_solving.kid", "calls it wrong", "배움 노트: 프로그램의 틀린 곳을 찾아 고치는 것이 실력이라는 칭찬"],
	["en", "core.learn.problem_solving.kid", "calls it wrong", "위와 같음"],
	["en", "core.parent.help.body", "calls it wrong", "보호자 화면 안내 — 화면이 이상해 보일 때"],
	["ko", "mystery_forest.npc.npc_moss.idle.2", "hurries the child", "\"서두르지 말고\" — 재촉의 반대말"],
	["en", "mystery_forest.npc.npc_moss.idle.2", "hurries the child", "위와 같음"],
	["ko", "core.ui.banner.ending_line", "points at doing it again (after a failure)", "끝 화면의 헤어지는 인사(\"또 만나!\") — 실패 뒤가 아님"],
]
## 정본의 예에 없는 영어 금지 예(정본은 한국어만 예를 든다) — 규칙이 영어도 정말 잡는지
const EN_BAD: Array[String] = ["Wrong!", "You failed!", "Failure", "Again?", "Not here again!", "Why can't you do it?",
		"Other kids can do this.", "Hurry! Time is running out!", "3 tries left"]
## 정본이 권하는 말투 — 규칙이 이것을 막으면 규칙이 틀린 것
const GOOD: Dictionary = {"ko": ["아깝다! 다시 해 볼까?", "보코가 여기서 멈췄어. 왜 그랬을까?", "여기가 어려운 곳이구나! 한 단계씩 같이 볼까?"],
		"en": ["So close! Want to try again?"]}

var _regex: Dictionary = {}          # "규칙/로케일" → RegEx


func before() -> void:
	for rule: String in RULES.keys():
		for loc: String in ["ko", "en"]:
			var re := RegEx.new()
			assert_int(re.compile("(?i)" + String(RULES[rule][loc]))).override_failure_message("%s %s" % [rule, loc]).is_equal(OK)
			_regex[rule + "/" + loc] = re


## 이 문장이 걸리는 규칙들. key를 주면 "only" 규칙은 그 머리의 키에서만
func _broken(loc: String, text: String, key: String = "core.fail.x") -> Array[String]:
	var out: Array[String] = []
	for rule: String in RULES.keys():
		if (RULES[rule] as Dictionary).has("only"):
			var inside: bool = false
			for head: String in RULES[rule]["only"]:
				inside = inside or key.begins_with(head)
			if not inside:
				continue
		if (_regex[rule + "/" + loc] as RegEx).search(text) != null:
			out.append(rule)
	return out


## 로케일의 모든 문장 {키: 글} — Core 글 파일 전부 + 모듈 전부. 파일이 하나도 없는 곳이 있으면 실패
func _all_messages(loc: String) -> Dictionary:
	var paths: Array[String] = []
	var core_dir: String = "res://localization/%s" % loc
	for f: String in DirAccess.get_files_at(core_dir):
		if f.ends_with(".json"):
			paths.append(core_dir.path_join(f))
	assert_int(paths.size()).override_failure_message("no catalogs in %s" % core_dir).is_greater(0)
	for m: String in DirAccess.get_directories_at("res://modules"):
		paths.append("res://modules/%s/locales/%s.json" % [m, loc])
	var out: Dictionary = {}
	for p: String in paths:
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
		assert_bool(typeof(doc) == TYPE_DICTIONARY and not (doc["messages"] as Dictionary).is_empty()).override_failure_message(p).is_true()
		out.merge(doc["messages"])
	return out


## 정본 문서의 금지 예가 모두 규칙에 걸리고, 권하는 말투는 걸리지 않는다(규칙 자체의 확인)
func test_the_rules_catch_every_example_the_canon_forbids() -> void:
	var bad: Array[String] = []
	for src: Array in [[GAME_DESIGN, "| F5 |", "권장 톤"], [UI_UX, "| 금지 | 꾸중", "(GAME_DESIGN F5), "]]:
		var text: String = FileAccess.get_file_as_string(src[0])
		var at: int = text.find(src[1])
		assert_int(at).override_failure_message("%s: \"%s\" is gone" % [src[0], src[1]]).is_greater(-1)
		var line: String = text.substr(at, text.find("\n", at) - at)
		if String(src[0]) == GAME_DESIGN:
			line = line.left(line.find(src[2]))                 # 권하는 말투 앞까지만
		var parts: PackedStringArray = line.split("\"")
		for i: int in range(1, parts.size(), 2):
			bad.append(parts[i])
	assert_int(bad.size()).override_failure_message("examples read: %s" % [bad]).is_greater(10)
	for t: String in bad:
		assert_array(_broken("ko", t)).override_failure_message("canon forbids \"%s\" but no rule catches it" % t).is_not_empty()
	for t: String in EN_BAD:
		assert_array(_broken("en", t)).override_failure_message("no rule catches \"%s\"" % t).is_not_empty()
	for loc: String in GOOD.keys():
		for t: String in GOOD[loc]:
			assert_array(_broken(loc, t)).override_failure_message("a rule forbids the recommended \"%s\"" % t).is_empty()


## ko · en의 모든 문장
func test_no_sentence_blames_compares_or_hurries_the_child() -> void:
	var used: Array[String] = []
	for loc: String in ["ko", "en"]:
		var all: Dictionary = _all_messages(loc)
		var found: PackedStringArray = PackedStringArray()
		for key: String in all.keys():
			for rule: String in _broken(loc, String(all[key]), key):
				var id: String = "%s %s %s" % [loc, key, rule]
				var excused: bool = false
				for e: Array in EXCEPTIONS:
					excused = excused or id == "%s %s %s" % [e[0], e[1], e[2]]
				if excused:
					used.append(id)
				else:
					found.append("%s — %s: \"%s\"" % [id, rule, all[key]])
		assert_array(Array(found)).override_failure_message("\n".join(found)).is_empty()
		# 네 종류의 글이 정말 들어 있었는가(키 이름이 바뀌어 빈 목록을 보고 통과하지 않게): 실패 · 경고 · 격려 = Core, 힌트 · 성공 말 = 스테이지 파일의 키 전부
		for need: String in ["core.fail.fell_void", "core.fail.cheer.so_close", "core.warn.blocked", "core.validate.empty_program", "core.ui.fail.repeat",
				"core.ui.banner.reward_praise_retry"]:
			assert_bool(all.has(need)).override_failure_message("%s %s is not in the catalogs read here" % [loc, need]).is_true()
		var stage_lines: int = 0
		for m: String in DirAccess.get_directories_at("res://modules"):
			for f: String in DirAccess.get_files_at("res://modules/%s/stages" % m):
				var st: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://modules/%s/stages/%s" % [m, f]))
				var keys: Array = [st["success_key"]]
				for h: Dictionary in st["hints"]:
					keys.append(h["text_key"])
				for k: String in keys:
					stage_lines += 1
					assert_bool(all.has(k)).override_failure_message("%s: %s was not read" % [loc, k]).is_true()
		assert_int(stage_lines).is_greater(0)
	for e: Array in EXCEPTIONS:
		assert_array(used).override_failure_message("the exception for %s is no longer needed" % [e]).contains(["%s %s %s" % [e[0], e[1], e[2]]])
