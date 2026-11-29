extends RefCounted
## 로그·보고서 개인정보 검사기(TEST_PLAN §3.10 LG-T01·LG-T02, ADR-0028 결정 5, REQ-SAFE-001·902·905).
## LG-T01(P1-E)이 실제로 만들어진 로그 파일·module_report.json·to_dict() 결과·perf 표식 줄에 돌리고,
## LG-T02가 고정 견본으로 이 검사기 자체를 검증한다(아무것도 안 잡는 거짓 통과 방지).
## class_name 없이 static 함수만 — 쓰는 쪽: `const PrivacyScan = preload("res://tools/development/privacy_scan.gd")`.
## 판정은 글자 비교만 한다(OS를 부르지 않는다 — scan_file()은 FileAccess로 읽기만). OS 사용자 이름·user:// 실제 경로는
## 부르는 쪽(tests 계층 — R-16 예외)이 구해서 terms로 넘긴다.
##
## 찾는 것(kind):
##   "nickname"  — terms.nicknames의 각 글자(그대로, 대소문자 구분)
##   "abs_path"  — OS 절대 경로 표지 `/Users/`·`/home/`·`<드라이브>:\Users\`·`<드라이브>:/Users/`(대소문자 무시)
##                 + terms.absolute_paths(예: ProjectSettings.globalize_path("user://") 결과, 그대로)
##   "username"  — terms.usernames의 각 글자(대소문자 무시, **낱말 경계**에서만 — "kim"이 "skimming"에 걸리지 않게.
##                 `user://`·`res://`의 "user"처럼 경로 체계 이름 바로 앞은 건너뛴다)
## 결과: Array[Dictionary] {"line": int(1부터), "kind": String, "match": String, "text": String(그 줄)} — 비면 깨끗하다.

const PATH_MARKERS: Array[String] = ["/users/", "/home/"]
const WIN_MARKERS: Array[String] = [":\\users\\", ":/users/"]


static func scan_text(text: String, terms: Dictionary = {}) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var nicknames: PackedStringArray = _strings(terms.get("nicknames", []))
	var usernames: PackedStringArray = _strings(terms.get("usernames", []))
	var abs_paths: PackedStringArray = _strings(terms.get("absolute_paths", []))
	var lines: PackedStringArray = text.split("\n")
	for i: int in range(lines.size()):
		var line: String = lines[i]
		var low: String = line.to_lower()
		for nick: String in nicknames:
			if not nick.is_empty() and line.contains(nick):
				out.append(_hit(i + 1, "nickname", nick, line))
		for m: String in PATH_MARKERS:
			if low.contains(m):
				out.append(_hit(i + 1, "abs_path", m, line))
		for m: String in WIN_MARKERS:
			var at: int = low.find(m)
			while at >= 0:
				if at >= 1 and _is_ascii_letter(low.unicode_at(at - 1)):
					out.append(_hit(i + 1, "abs_path", line.substr(at - 1, m.length() + 1), line))
					break
				at = low.find(m, at + 1)
		for p: String in abs_paths:
			if not p.is_empty() and line.contains(p):
				out.append(_hit(i + 1, "abs_path", p, line))
		for u: String in usernames:
			if not u.is_empty() and _contains_word(low, u.to_lower()):
				out.append(_hit(i + 1, "username", u, line))
	return out


## 파일 하나(없으면 빈 결과 + "missing" 표시 1건 — 검사할 파일이 없는데 통과하지 않게).
static func scan_file(path: String, terms: Dictionary = {}) -> Array[Dictionary]:
	if not FileAccess.file_exists(path):
		var miss: Array[Dictionary] = [_hit(0, "missing", path, "")]
		return miss
	return scan_text(FileAccess.get_file_as_string(path), terms)


## 사람이 읽는 한 줄 요약(실패 메시지용).
static func describe(findings: Array[Dictionary]) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for f: Dictionary in findings:
		parts.append("L%d %s \"%s\"" % [int(f["line"]), String(f["kind"]), String(f["match"])])
	return "; ".join(parts)


static func _hit(line: int, kind: String, found: String, text: String) -> Dictionary:
	return {"line": line, "kind": kind, "match": found, "text": text}


static func _strings(v: Variant) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	if typeof(v) == TYPE_STRING:
		out.append(v)
	elif typeof(v) == TYPE_ARRAY or typeof(v) == TYPE_PACKED_STRING_ARRAY:
		for s: Variant in v:
			out.append(String(s))
	return out


static func _is_ascii_letter(c: int) -> bool:
	return (c >= 97 and c <= 122) or (c >= 65 and c <= 90)


static func _is_word_char(c: int) -> bool:
	return _is_ascii_letter(c) or (c >= 48 and c <= 57) or c == 95 or c > 127


static func _contains_word(low: String, word: String) -> bool:
	var at: int = low.find(word)
	while at >= 0:
		var before_ok: bool = at == 0 or not _is_word_char(low.unicode_at(at - 1))
		var end: int = at + word.length()
		var after_ok: bool = end >= low.length() or not _is_word_char(low.unicode_at(end))
		var scheme: bool = low.substr(end, 3) == "://"
		if before_ok and after_ok and not scheme:
			return true
		at = low.find(word, at + 1)
	return false
