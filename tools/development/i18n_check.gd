extends SceneTree
## 하드코딩 표시 문자열 검사기 — 범위 정본 ADR-0008 결정 6(= UI_UX_SPEC §9.3 L-1), REQ-L10N-003. CI C4가 매 실행 돈다.
## 자립 스크립트: class_name을 쓰지도 참조하지도 않는다(G-5 — 가져오기 전에도 돈다). 파일은 FileAccess로 직접 읽는다.
##
## 실행: godot --headless --path . --script res://tools/development/i18n_check.gd [-- --root res://<폴더>/ --rules <json>]
##   --root   검사 뿌리(기본 res://). 대상 경로 규칙은 뿌리 기준 상대 경로로 본다(자기 검증 견본 tests/fixtures/i18n_check/<case>/).
##   --rules  예외 설정 파일(기본 res://tools/development/i18n_check_rules.json, 없으면 예외 0).
## 출력: 위반마다 `I18N_VIOLATION <파일>:<줄> <표시 지점> "<리터럴>"`, 끝에 표식 줄 한 번
##   `I18N_CHECK RESULT: PASS|FAIL violations=<n> files=<m>` → quit(0 | 1). 판정기 judge_ci.py T1은 이 표식 한 줄을 본다.
##
## 대상 파일: core/**/*.gd · presentation/**/*.gd · modules/*/scripts/**/*.gd · presentation/**/*.tscn|*.tres · modules/**/*.tscn|*.tres
##   (presentation/app/debug/** 제외 — 디버그·벤치 오버레이). `.gdignore`가 있는 하위 폴더와 숨김 폴더는 들어가지 않는다.
## 표시 지점: .gd — `text =`·`tooltip_text =`·`placeholder_text =`·`dialog_text =`·`ok_button_text =`·`title =`(+ `+=`),
##   `set_text(`·`add_item(`·`set_item_text(`·`add_tab(`·`set_tab_title(`·`append_text(`·`add_text(`·`tr(`·`tr_n(`·
##   `show_bubble(`·`show_line(`의 인수, 그리고 `"…".format(`의 틀 문자열 / .tscn·.tres — 같은 속성 이름의 값.
## 위반 = 그 표시 지점의 문자열 리터럴(이어 붙인 조각 각각)이 키 정규식 `^[a-z0-9_]+(\.[a-z0-9_]+){2,}$`에 맞지 않음.
## 예외: 빈 문자열 · 글자(유니코드 문자)가 하나도 없는 것(숫자·기호·`%d` 같은 서식·`{name}` 자리표시자만) · 규칙 파일 exceptions
##   [{file, line_text, reason, approved_by}](파일이 같고 그 줄에 line_text가 들어 있으면 면제 — 코드 주석으로 끄지 않는다).
## 한계(ADR-0008): 변수·식으로 만든 문자열(`label.text = name`)은 못 잡는다 → 의사 로케일 `xx` 화면 순회(L-4)·전환 검사(L-5).

const DEFAULT_RULES := "res://tools/development/i18n_check_rules.json"
const GD_PROPERTIES: Array[String] = ["text", "tooltip_text", "placeholder_text", "dialog_text", "ok_button_text", "title"]
const GD_CALLS: Array[String] = ["set_text", "add_item", "set_item_text", "add_tab", "set_tab_title", "append_text", "add_text", "tr",
		"tr_n", "show_bubble", "show_line"]
const SCENE_PROPERTIES: Array[String] = ["text", "tooltip_text", "placeholder_text", "dialog_text", "ok_button_text", "title"]


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var root := "res://"
	var rules_path := DEFAULT_RULES
	var i := 0
	while i < args.size():
		if args[i] == "--root" and i + 1 < args.size():
			root = args[i + 1]
			i += 2
		elif args[i] == "--rules" and i + 1 < args.size():
			rules_path = args[i + 1]
			i += 2
		else:
			i += 1
	var report := run(root, load_exceptions(rules_path))
	for v: Dictionary in report["violations"]:
		print(format_violation(v))
	var n: int = (report["violations"] as Array).size()
	print("I18N_CHECK RESULT: %s violations=%d files=%d" % ["PASS" if n == 0 else "FAIL", n, int(report["files"])])
	quit(0 if n == 0 else 1)


static func format_violation(v: Dictionary) -> String:
	var lit: String = String(v["literal"]).replace("\\", "\\\\").replace("\n", "\\n").replace("\"", "\\\"")
	return "I18N_VIOLATION %s:%d %s \"%s\"" % [String(v["file"]), int(v["line"]), String(v["point"]), lit]


static func load_exceptions(path: String) -> Array:
	if not FileAccess.file_exists(path):
		return []
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(data) != TYPE_DICTIONARY:
		return []
	var ex: Variant = (data as Dictionary).get("exceptions", [])
	return ex if typeof(ex) == TYPE_ARRAY else []


## 검사 본체(테스트가 같은 프로세스에서 부른다). → {"violations": Array[Dictionary{file, line, point, literal}], "files": int}
static func run(root: String, exceptions: Array = []) -> Dictionary:
	var base := root if root.ends_with("/") else root + "/"
	var files: PackedStringArray = PackedStringArray()
	_collect(base, base, files)
	files.sort()
	var violations: Array[Dictionary] = []
	for rel: String in files:
		var text := FileAccess.get_file_as_string(base + rel)
		var found: Array[Dictionary] = scan_gd(text) if rel.ends_with(".gd") else scan_scene(text)
		for v: Dictionary in found:
			v["file"] = rel
			if not _excepted(rel, int(v["line"]), text, exceptions):
				violations.append(v)
	return {"violations": violations, "files": files.size()}


## 뿌리 기준 상대 경로가 대상인가.
static func is_target(rel: String) -> bool:
	if rel.begins_with("presentation/app/debug/"):
		return false
	var ext := rel.get_extension().to_lower()
	if ext == "gd":
		if rel.begins_with("core/") or rel.begins_with("presentation/"):
			return true
		# modules/<id>/scripts/**
		var parts := rel.split("/")
		return parts.size() >= 4 and parts[0] == "modules" and parts[2] == "scripts"
	if ext == "tscn" or ext == "tres":
		return rel.begins_with("presentation/") or rel.begins_with("modules/")
	return false


static func _collect(base: String, dir: String, out: PackedStringArray) -> void:
	var rel_dir := dir.substr(base.length())
	for f: String in DirAccess.get_files_at(dir):
		var rel := rel_dir + f
		if is_target(rel):
			out.append(rel)
	for d: String in DirAccess.get_directories_at(dir):
		if d.begins_with(".") or d == "addons":
			continue
		var sub := dir + d + "/"
		if FileAccess.file_exists(sub + ".gdignore"):
			continue
		# 대상 경로의 뿌리 폴더만 들어간다(tests·tools·docs·build 등은 보지 않는다)
		var rel_sub := rel_dir + d + "/"
		if not (rel_sub.begins_with("core/") or rel_sub.begins_with("presentation/") or rel_sub.begins_with("modules/")
				or "core/".begins_with(rel_sub) or "presentation/".begins_with(rel_sub) or "modules/".begins_with(rel_sub)):
			continue
		_collect(base, sub, out)


static func _excepted(rel: String, line: int, text: String, exceptions: Array) -> bool:
	if exceptions.is_empty():
		return false
	var lines := text.split("\n")
	var line_text: String = lines[line - 1] if line >= 1 and line <= lines.size() else ""
	for e: Variant in exceptions:
		if typeof(e) != TYPE_DICTIONARY:
			continue
		var ed: Dictionary = e
		if String(ed.get("file", "")) == rel and not String(ed.get("line_text", "")).is_empty() \
				and line_text.contains(String(ed.get("line_text", ""))) and not String(ed.get("approved_by", "")).is_empty():
			return true
	return false


## 리터럴 하나가 허용인가(빈 문자열 · 글자 없음 · 키 모양).
static func literal_allowed(s: String) -> bool:
	if s.is_empty():
		return true
	if is_key(s):
		return true
	return not _has_letter(_strip_format(s))


static func is_key(s: String) -> bool:
	var n := s.length()
	if n == 0:
		return false
	var segments := 1
	var seg_len := 0
	for i: int in range(n):
		var c := s.unicode_at(i)
		if c == 46:
			if seg_len == 0:
				return false
			segments += 1
			seg_len = 0
		elif (c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c == 95:
			seg_len += 1
		else:
			return false
	return seg_len > 0 and segments >= 3


## `%d`·`%05.2f`·`%s`·`%%` 같은 서식과 `{name}` 자리표시자를 뺀다.
static func _strip_format(s: String) -> String:
	var out := ""
	var i := 0
	var n := s.length()
	while i < n:
		var ch := s[i]
		if ch == "%" and i + 1 < n:
			var j := i + 1
			while j < n and "+-#0123456789. *".contains(s[j]):
				j += 1
			if j < n and "sdifxXocv%".contains(s[j]):
				i = j + 1
				continue
		if ch == "{":
			var k := s.find("}", i + 1)
			if k > i:
				i = k + 1
				continue
		out += ch
		i += 1
	return out


static func _has_letter(s: String) -> bool:
	for i: int in range(s.length()):
		var c := s.unicode_at(i)
		if (c >= 65 and c <= 90) or (c >= 97 and c <= 122):
			return true
		if c >= 0xC0 and c != 0xD7 and c != 0xF7 and not _is_symbol_block(c):
			return true
	return false


## 글자가 아닌 넓은 기호 영역(일반 구두점·화살표·수학·도형·딩뱃·CJK 기호·전각 기호 일부)
static func _is_symbol_block(c: int) -> bool:
	return (c >= 0x2000 and c <= 0x2BFF) or (c >= 0x3000 and c <= 0x303F) or (c >= 0xFF00 and c <= 0xFF20) \
			or (c >= 0xFE30 and c <= 0xFE4F) or (c >= 0x1F000 and c <= 0x1FAFF)


# ---------------------------------------------------------------- .gd

## 주석을 걷어 낸 코드와 문자열 리터럴 목록으로 나눈다. 리터럴 = {"start", "end", "value", "line"}(start·end = code 안 위치).
## code에서 리터럴 자리는 같은 길이의 "§"로 바꿔 둔다(위치 계산·패턴 찾기가 리터럴 안 글자에 속지 않게).
static func _tokenize(text: String) -> Dictionary:
	var code := ""
	var lits: Array[Dictionary] = []
	var i := 0
	var n := text.length()
	var line := 1
	while i < n:
		var ch := text[i]
		if ch == "\n":
			line += 1
			code += ch
			i += 1
			continue
		if ch == "#":
			while i < n and text[i] != "\n":
				code += " "
				i += 1
			continue
		var prefix_len := 0
		if (ch == "&" or ch == "^" or ch == "r") and i + 1 < n and (text[i + 1] == "\"" or text[i + 1] == "'"):
			prefix_len = 1
		var q_at := i + prefix_len
		var q := text[q_at] if q_at < n else ""
		if q == "\"" or q == "'":
			var triple := text.substr(q_at, 3) == q.repeat(3)
			var delim := q.repeat(3) if triple else q
			var j := q_at + delim.length()
			var value := ""
			var start_line := line
			while j < n:
				if text.substr(j, delim.length()) == delim:
					break
				var c := text[j]
				if c == "\\" and j + 1 < n:
					var e := text[j + 1]
					value += {"n": "\n", "t": "\t", "\"": "\"", "'": "'", "\\": "\\"}.get(e, e)
					j += 2
					continue
				if c == "\n":
					line += 1
				value += c
				j += 1
			var end := mini(n, j + delim.length())
			var start := code.length()
			for _k: int in range(i, end):
				code += "§"
			lits.append({"start": start, "end": code.length(), "value": value, "line": start_line, "prefixed": prefix_len > 0 and ch != "r"})
			i = end
			continue
		code += ch
		i += 1
	return {"code": code, "lits": lits}


## 코드의 문자열 리터럴(주석 제외) — {"value", "line", "prefixed"(&"" ^"")} 목록. L10N-T03(참조 키가 카탈로그에 있나)이 쓴다.
static func string_literals(text: String) -> Array[Dictionary]:
	var tok := _tokenize(text)
	var lits: Array[Dictionary] = tok["lits"]
	return lits


static func scan_gd(text: String) -> Array[Dictionary]:
	var tok := _tokenize(text)
	var code: String = tok["code"]
	var lits: Array[Dictionary] = tok["lits"]
	var out: Array[Dictionary] = []
	var seen: Dictionary = {}   # 리터럴 시작 위치 → 이미 보고
	# 1) 호출 인수: name( … ) — 그 호출의 바로 안쪽 인수 자리 리터럴(다른 호출·사전·배열 안은 보지 않는다)
	for fn: String in GD_CALLS:
		var at := code.find(fn + "(")
		while at >= 0:
			if _word_boundary(code, at, fn.length()) and not _is_definition(code, at):
				var open := at + fn.length()
				var close := _matching_paren(code, open)
				for lit: Dictionary in _top_level_literals(code, lits, open + 1, close):
					_report_literal(lit, fn + "(", out, seen)
			at = code.find(fn + "(", at + fn.length())
	# 2) 속성 대입: <식별자 경계>text = … / += … — 문장 끝까지, 식의 맨 바깥 리터럴(이어 붙인 조각 각각)
	for prop: String in GD_PROPERTIES:
		var at := code.find(prop)
		while at >= 0:
			if _word_boundary(code, at, prop.length()):
				var k := _skip_spaces(code, at + prop.length())
				var op_len := 0
				if code.substr(k, 2) == "+=":
					op_len = 2
				elif code.substr(k, 1) == "=" and code.substr(k, 2) != "==":
					op_len = 1
				if op_len > 0:
					var s := k + op_len
					var e := _statement_end(code, s)
					for lit: Dictionary in _top_level_literals(code, lits, s, e):
						_report_literal(lit, prop + " =", out, seen)
			at = code.find(prop, at + prop.length())
	# 3) "…".format( — 틀 문자열 리터럴 바로 뒤의 .format(
	for lit: Dictionary in lits:
		var after := _skip_spaces(code, int(lit["end"]))
		if code.substr(after, 8) == ".format(":
			_report_literal(lit, "format(", out, seen)
	return out


## [s, e) 안 리터럴 중 괄호 묶음(식 묶기)만 거친 맨 바깥 것. 호출 괄호·[]·{} 안은 뺀다. StringName·NodePath 리터럴(&"" ^"")은 ID로 보고 뺀다.
static func _top_level_literals(code: String, lits: Array[Dictionary], s: int, e: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var by_start: Dictionary = {}
	for lit: Dictionary in lits:
		var st := int(lit["start"])
		if st >= s and int(lit["end"]) <= e:
			by_start[st] = lit
	if by_start.is_empty():
		return out
	var stack: Array[String] = []
	var k := s
	while k < e:
		if by_start.has(k):
			var lit: Dictionary = by_start[k]
			if not bool(lit["prefixed"]) and not stack.has("call") and not stack.has("index") and not stack.has("dict"):
				out.append(lit)
			k = int(lit["end"])
			continue
		var c := code[k]
		if c == "(":
			stack.append("call" if _is_call_paren(code, k) else "group")
		elif c == "[":
			stack.append("index")
		elif c == "{":
			stack.append("dict")
		elif (c == ")" or c == "]" or c == "}") and not stack.is_empty():
			stack.pop_back()
		k += 1
	return out


## "(" 앞(공백 건너뜀)이 식별자 글자·")"·"]"면 호출 괄호.
static func _is_call_paren(code: String, at: int) -> bool:
	var k := at - 1
	while k >= 0 and (code[k] == " " or code[k] == "\t"):
		k -= 1
	if k < 0:
		return false
	var b := code.unicode_at(k)
	return (b >= 97 and b <= 122) or (b >= 65 and b <= 90) or (b >= 48 and b <= 57) or b == 95 or b == 41 or b == 93


## `func set_text(` 처럼 함수 정의 줄이면 호출이 아니다.
static func _is_definition(code: String, at: int) -> bool:
	var line_start := code.rfind("\n", at) + 1
	return code.substr(line_start, at - line_start).strip_edges().ends_with("func")


static func _report_literal(lit: Dictionary, point: String, out: Array[Dictionary], seen: Dictionary) -> void:
	var start := int(lit["start"])
	if seen.has(start):
		return
	var value := String(lit["value"])
	if point == "tr(" or point == "tr_n(":
		# 번역 함수 인수는 키여야 한다(문장을 번역 함수에 넣는 것 = 위반)
		if not value.is_empty() and not is_key(value):
			seen[start] = true
			out.append({"line": int(lit["line"]), "point": point, "literal": value})
		return
	if not literal_allowed(value):
		seen[start] = true
		out.append({"line": int(lit["line"]), "point": point, "literal": value})


static func _word_boundary(code: String, at: int, length: int) -> bool:
	if at > 0:
		var b := code.unicode_at(at - 1)
		if (b >= 97 and b <= 122) or (b >= 65 and b <= 90) or (b >= 48 and b <= 57) or b == 95:
			return false
	var end := at + length
	if end < code.length():
		var a := code.unicode_at(end)
		if (a >= 97 and a <= 122) or (a >= 65 and a <= 90) or (a >= 48 and a <= 57) or a == 95:
			return false
	return true


static func _skip_spaces(code: String, i: int) -> int:
	var k := i
	while k < code.length() and (code[k] == " " or code[k] == "\t"):
		k += 1
	return k


## 줄바꿈에서 끝나되 괄호가 열려 있거나 줄 끝이 `\`이면 다음 줄까지.
static func _statement_end(code: String, s: int) -> int:
	var depth := 0
	var k := s
	while k < code.length():
		var c := code[k]
		if c == "(" or c == "[" or c == "{":
			depth += 1
		elif c == ")" or c == "]" or c == "}":
			if depth == 0:
				return k
			depth -= 1
		elif c == "\n":
			var prev := code.substr(maxi(s, k - 1), 1)
			if depth == 0 and prev != "\\":
				return k
		elif c == ";" and depth == 0:
			return k
		k += 1
	return k


static func _matching_paren(code: String, open: int) -> int:
	var depth := 0
	var k := open
	while k < code.length():
		var c := code[k]
		if c == "(":
			depth += 1
		elif c == ")":
			depth -= 1
			if depth == 0:
				return k
		k += 1
	return k


# ---------------------------------------------------------------- .tscn / .tres

## `<속성> = "…"` 줄(값은 여러 줄일 수 있다). 따옴표 없는 값(숫자·리소스 참조)은 보지 않는다.
static func scan_scene(text: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var lines := text.split("\n")
	var idx := 0
	while idx < lines.size():
		var raw: String = lines[idx]
		var line_no := idx + 1
		var eq := raw.find(" = ")
		var prop := raw.substr(0, eq).strip_edges() if eq > 0 else ""
		if eq > 0 and SCENE_PROPERTIES.has(prop):
			var rest := raw.substr(eq + 3)
			if rest.begins_with("\""):
				# 닫는 따옴표(앞 역슬래시가 짝수)까지 이어 읽는다
				var value := ""
				var body := rest.substr(1)
				var closed := false
				while true:
					var j := 0
					while j < body.length():
						var c := body[j]
						if c == "\\" and j + 1 < body.length():
							var e := body[j + 1]
							value += {"n": "\n", "t": "\t", "\"": "\"", "\\": "\\"}.get(e, e)
							j += 2
							continue
						if c == "\"":
							closed = true
							break
						value += c
						j += 1
					if closed or idx + 1 >= lines.size():
						break
					idx += 1
					value += "\n"
					body = lines[idx]
				if not literal_allowed(value):
					out.append({"line": line_no, "point": prop, "literal": value})
		idx += 1
	return out
