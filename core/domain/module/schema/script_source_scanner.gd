class_name ScriptSourceScanner
extends RefCounted
## 모듈 스크립트(.gd) **텍스트** 검사 — S-4 허용 문법 부분집합(ARCHITECTURE §5.12.3 S4-G1~G5) + MODULE_SYSTEM §6.4 H-3. domain(파일·엔진 API 없음).
## **로드보다 먼저** 돈다 — load()만 해도 정적 초기화가 돈다(BRIEF §8 B2). 결과 = 위반마다 SchemaIssue 하나
## (code = SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER, line = 1부터, details = {token, rule, column}) — ModuleValidator가 파일 이름을 붙여
## ModuleIssue로 옮긴다. 비면 통과.
##
## 방식 = **허용 목록**: 아래 문법(정본 ARCHITECTURE §5.12.3)으로 읽을 수 없는 것은 모두 거부한다(금지 목록을 세지 않는다).
##   script  := "extends" HookBase { member }
##   member  := "const" NAME [":" Type] "=" literal | "var" NAME ":" Type ["=" expr] | "func" NAME "(" [NAME ":" Type {"," …}] ")" ["->" Type] ":" block
##   stmt    := "var" NAME ":" Type ["=" expr] | lvalue ("="|"+="|"-="|"*=") expr | call | if/elif/else | for NAME in range(INT_CONST…) | match | return | pass
##   expr    := literal | NAME | expr BINOP expr | UNOP expr | expr "[" expr "]" | "(" expr ")" | expr if expr else expr | call | NAME "." FIELD
##   call    := NAME "(" args ")"(자기 메서드 · 허용 전역 함수 · 값 타입 생성자) | RECV "." METHOD "(" args ")"(S4-G1)
## 이름 목록은 ModuleScriptRules(module_script_rules.json — allowed_identifiers·forbidden_keywords·limits)와 이 파일의 문법 표가
## **둘 다** 허락해야 쓸 수 있다(교집합 — JSON에 이름만 더해도 문법 표가 모르면 거부: 넓히기 = 표 + JSON + 견본 쌍, S4-G5).
## 문법 표(파사드 메서드·뷰 필드·값 타입 메서드)가 정본 클래스와 같은지는 tests/module/test_security.gd가 실제 클래스와 대조한다.
##
## 정본보다 좁힌 곳(PHASE4_NOTES_K N-K 목록): 어휘 단계 실패(삼중 따옴표·raw 문자열·모르는 이스케이프·줄 이음 문자열·ASCII 밖 이름·
## 외톨이 CR·제어 문자·탭/공백 섞은 들여쓰기·`;`) = 파일 하나에 문제 하나로 즉시 거부(Godot 토큰화와 어긋날 수 있는 꼴을 받지 않는다) ·
## 문자열 리터럴에 `uid://`도 금지 · `range` 반복 횟수 ≤ max_range_constant · 선언 이름 꼴(snake_case — 상수는 UPPER_SNAKE도) ·
## Object·엔진 가상 메서드·GDScript 전역 함수 이름으로 선언 금지 · 첨자는 값 타입 수신자만(객체 첨자 = get/set 리플렉션).

const CODE: StringName = &"SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER"
## 한 파일 문제 상한(넘으면 멈춘다 — I-8, 검증기는 멈추지 않는다)
const MAX_ISSUES: int = 200
## 식·블록 중첩 상한(재귀 하강 파서의 스택 보호 — 넘으면 거부)
const MAX_NESTING: int = 48

## 훅 기반 클래스 → 모듈이 구현·재정의할 수 있는 메서드(ARCHITECTURE §5.12.1)
const HOOK_METHODS: Dictionary = {
	"HubPresentationHook": ["on_hub_entered", "on_progress_changed", "on_hub_exiting"],
	"CutsceneHook": ["play", "on_skipped"],
	"NpcDialogueHook": ["on_line", "on_dialogue_finished"],
}
## 파사드 → 추상 클래스에 선언된 메서드(ARCHITECTURE §5.12.2 — S4-G1 ①). 반환 타입(값만)
const FACADE_METHODS: Dictionary = {
	"HubFacade": {"is_valid": "bool", "has_marker": "bool", "get_marker_position": "Vector3", "set_marker_visible": "bool",
			"play_scene_animation": "bool", "spawn_effect": "bool", "play_sfx": "bool", "show_bubble": "bool", "schedule": "bool"},
	"CutsceneFacade": {"is_valid": "bool", "move_camera_to": "bool", "play_actor_state": "bool", "move_actor_to": "bool",
			"show_line": "bool", "fade": "bool", "schedule": "bool", "finish": "void"},
	"DialogueFacade": {"is_valid": "bool", "set_emote": "bool", "focus_camera": "bool", "play_actor_state": "bool"},
}
## 읽기 전용 뷰 → 필드 타입(ARCHITECTURE §5.12.1 — NAME "." FIELD)
const VIEW_FIELDS: Dictionary = {
	"HubProgressView": {"world_id": "StringName", "world_completed": "bool", "stages_completed": "int", "stages_total": "int",
			"missions_completed": "PackedStringArray"},
	"CutsceneContext": {"cutscene_id": "StringName", "trigger": "StringName", "mission_id": "StringName"},
}
## 값 타입 → 허용 메서드(S4-G1 ②). 표에 없는 값 타입 = 메서드 0
const VALUE_TYPE_METHODS: Dictionary = {
	"String": ["length", "is_empty", "begins_with", "ends_with", "format", "to_lower", "to_upper", "strip_edges", "split", "substr"],
	"Array": ["size", "is_empty", "append", "push_back", "pop_back", "clear", "has", "find", "erase"],
	"Dictionary": ["size", "is_empty", "has", "get", "keys", "values", "erase"],
	"Vector3": ["lerp", "distance_to", "normalized", "length"],
	"int": [], "float": [], "bool": [], "StringName": [], "Vector2": [], "Color": [], "PackedStringArray": [],
}
## 첨자 읽기·쓰기를 받는 값 타입(객체 첨자는 get/set 리플렉션이라 거부)
const SUBSCRIPT_READ: Array[String] = ["Array", "Dictionary", "PackedStringArray", "String"]
const SUBSCRIPT_WRITE: Array[String] = ["Array", "Dictionary", "PackedStringArray"]
## 허용 전역 함수(문법 표 — allowed_identifiers와 교집합). range는 for 머리에서만
const GLOBAL_FUNCTIONS: Array[String] = ["sin", "cos", "lerp", "clamp", "min", "max", "abs", "floor", "ceil", "round", "str", "len",
		"randf_range", "randi_range"]
const COMPARE_OPS: Array[String] = ["==", "!=", "<", ">", "<=", ">="]
## S4-G2 — 어떤 수신자에도 금지인 Object 메서드(+ instance_from_id·Callable 은 이름 검사에서)
const OBJECT_METHODS: Array[String] = ["set", "get", "set_meta", "get_meta", "has_meta", "remove_meta", "get_meta_list", "emit_signal",
		"connect", "disconnect", "is_connected", "notification", "has_method", "call", "callv", "call_deferred", "set_deferred",
		"set_indexed", "get_indexed", "free", "queue_free", "set_script", "get_script", "get_class", "is_class", "get_property_list",
		"get_method_list", "get_signal_list", "propagate_call", "get_instance_id", "bind", "bindv", "add_user_signal", "has_signal",
		"property_list_changed", "notify_property_list_changed", "set_block_signals", "tr", "tr_n", "can_translate_messages",
		"set_message_translation", "get_incoming_connections", "get_signal_connection_list", "is_queued_for_deletion",
		"cancel_free", "reference", "unreference", "init_ref", "get_reference_count", "get_hook_kind"]
## 엔진이 부르는 가상 메서드 — 모듈 스크립트가 정의하면 Core 호출 밖에서 코드가 돈다
const ENGINE_VIRTUALS: Array[String] = ["_init", "_static_init", "_notification", "_get", "_set", "_get_property_list",
		"_validate_property", "_property_can_revert", "_property_get_revert", "_to_string", "_iter_init", "_iter_next", "_iter_get",
		"_ready", "_process", "_physics_process", "_input", "_enter_tree", "_exit_tree"]
## GDScript 키워드·내장 상수(선언 이름으로 쓸 수 없음)
const KEYWORDS: Array[String] = ["if", "elif", "else", "for", "while", "match", "when", "break", "continue", "pass", "return", "class",
		"class_name", "extends", "is", "in", "as", "self", "super", "signal", "func", "static", "const", "enum", "var", "breakpoint",
		"preload", "await", "yield", "assert", "void", "PI", "TAU", "INF", "NAN", "true", "false", "null", "not", "and", "or",
		"trait", "namespace", "load", "script"]
## GDScript 4.7 전역 함수 이름(@GlobalScope + @GDScript — tools/development/gdscript_globals_4_7.json 과 같은 목록) — 선언 이름 금지
const GDSCRIPT_GLOBALS: Array[String] = ["abs", "absf", "absi", "acos", "acosh", "angle_difference", "asin", "asinh", "atan", "atan2",
		"atanh", "bezier_derivative", "bezier_interpolate", "bytes_to_var", "bytes_to_var_with_objects", "ceil", "ceilf", "ceili", "clamp",
		"clampf", "clampi", "cos", "cosh", "cubic_interpolate", "cubic_interpolate_angle", "cubic_interpolate_angle_in_time",
		"cubic_interpolate_in_time", "db_to_linear", "deg_to_rad", "ease", "error_string", "exp", "floor", "floorf", "floori", "fmod",
		"fposmod", "hash", "instance_from_id", "inverse_lerp", "is_equal_approx", "is_finite", "is_inf", "is_instance_id_valid",
		"is_instance_valid", "is_nan", "is_same", "is_zero_approx", "lerp", "lerp_angle", "lerpf", "linear_to_db", "log", "max", "maxf",
		"maxi", "min", "minf", "mini", "move_toward", "nearest_po2", "pingpong", "posmod", "pow", "print", "print_rich", "print_verbose",
		"printerr", "printraw", "prints", "printt", "push_error", "push_warning", "rad_to_deg", "rand_from_seed", "randf", "randf_range",
		"randfn", "randi", "randi_range", "randomize", "remap", "rid_allocate_id", "rid_from_int64", "rotate_toward", "round", "roundf",
		"roundi", "seed", "sign", "signf", "signi", "sin", "sinh", "smoothstep", "snapped", "snappedf", "snappedi", "sqrt",
		"step_decimals", "str", "str_to_var", "tan", "tanh", "type_convert", "type_string", "typeof", "var_to_bytes",
		"var_to_bytes_with_objects", "var_to_str", "weakref", "wrap", "wrapf", "wrapi", "Color8", "assert", "char", "convert",
		"dict_to_inst", "get_stack", "inst_to_dict", "is_instance_of", "len", "load", "ord", "preload", "print_debug", "print_stack",
		"range", "type_exists"]
## 문자열 리터럴 금지 조각(H-3 ⑤ + uid://)
const FORBIDDEN_STRING_PARTS: Array[String] = ["res://", "user://", "uid://"]
## 연산자(긴 것 먼저)
const OPERATORS: Array[String] = ["**=", "<<=", ">>=", "->", ":=", "**", "==", "!=", "<=", ">=", "&&", "||", "+=", "-=", "*=", "/=",
		"%=", "&=", "|=", "^=", "<<", ">>", "(", ")", "[", "]", "{", "}", ",", ":", ";", ".", "+", "-", "*", "/", "%", "<", ">", "=",
		"!", "&", "|", "^", "~"]

enum K { NAME, INT, FLOAT, STRING, SNAME, OP, ANNOT, NEWLINE, INDENT, DEDENT, EOF }


static func scan(text: String, rules: ModuleScriptRules) -> Array[SchemaIssue]:
	var out: Array[SchemaIssue] = []
	var lexer := _Lexer.new(text)
	if not lexer.run():
		out.append(_issue(lexer.err_line, lexer.err_col, lexer.err_token, lexer.err_rule, lexer.err_message))
		return out
	var parser := _Parser.new(lexer.tokens, ModuleScriptRules.effective(rules))   # 규칙 없음 = 정본 허용 목록(D-082)
	parser.run()
	return parser.issues


static func _issue(line: int, column: int, token: String, rule: String, message: String) -> SchemaIssue:
	var i := SchemaIssue.error(CODE, "$", "%d uses forbidden \"%s\" (%s)" % [line, token, message],
			{"token": token, "rule": rule, "column": column})
	i.line = line
	return i


static func _is_ident_start(c: int) -> bool:
	return (c >= 97 and c <= 122) or (c >= 65 and c <= 90) or c == 95


static func _is_ident_char(c: int) -> bool:
	return _is_ident_start(c) or (c >= 48 and c <= 57)


static func _is_digit(c: int) -> bool:
	return c >= 48 and c <= 57


## 선언 이름 꼴: snake_case(앞 밑줄 하나 허용). is_const면 UPPER_SNAKE도
static func _good_decl_name(name: String, is_const: bool) -> bool:
	if name.is_empty():
		return false
	var lower_ok: bool = true
	var upper_ok: bool = is_const
	var start: int = 1 if name.begins_with("_") else 0
	if start >= name.length():
		return false
	var first: int = name.unicode_at(start)
	if not (first >= 97 and first <= 122):
		lower_ok = false
	if not (first >= 65 and first <= 90) or start != 0:
		upper_ok = false
	for idx: int in range(start, name.length()):
		var c: int = name.unicode_at(idx)
		var is_lower: bool = c >= 97 and c <= 122
		var is_upper: bool = c >= 65 and c <= 90
		if not (is_lower or _is_digit(c) or c == 95):
			lower_ok = false
		if not (is_upper or _is_digit(c) or c == 95):
			upper_ok = false
	return lower_ok or upper_ok


# ------------------------------------------------------------------------------------------------
# 토큰
class _Tok:
	extends RefCounted
	var kind: int = 0
	var text: String = ""
	var line: int = 0
	var col: int = 0
	var value: int = 0      # INT 값(range 상수 판정)

	func _init(p_kind: int, p_text: String, p_line: int, p_col: int) -> void:
		kind = p_kind
		text = p_text
		line = p_line
		col = p_col


# ------------------------------------------------------------------------------------------------
# 어휘 — Godot 토큰화와 어긋날 수 있는 꼴은 모두 실패(err_*)로 끝낸다(fail-closed)
class _Lexer:
	extends RefCounted
	var tokens: Array[_Tok] = []
	var err_line: int = 0
	var err_col: int = 0
	var err_token: String = ""
	var err_rule: String = "lexical"
	var err_message: String = ""
	var _t: String
	var _n: int
	var _i: int = 0
	var _line: int = 1
	var _line_start: int = 0
	var _depth: int = 0
	var _indents: Array[int] = [0]
	var _indent_char: int = 0   # 9 = 탭, 32 = 공백, 0 = 아직 모름

	func _init(text: String) -> void:
		_t = text
		_n = text.length()

	func _c(at: int) -> int:
		return _t.unicode_at(at) if at < _n else 0

	func _fail(token: String, message: String) -> bool:
		err_line = _line
		err_col = _i - _line_start + 1
		err_token = token
		err_message = message
		return false

	func _emit(kind: int, text: String, col: int) -> _Tok:
		var tok := _Tok.new(kind, text, _line, col)
		tokens.append(tok)
		return tok

	func _last_kind() -> int:
		return tokens[tokens.size() - 1].kind if not tokens.is_empty() else K.NEWLINE

	func run() -> bool:
		var at_line_start: bool = true
		while _i < _n:
			if at_line_start and _depth == 0:
				if not _indentation():
					return false
				at_line_start = false
				continue
			var c: int = _c(_i)
			if c == 10:
				if _depth == 0:
					if _last_kind() != K.NEWLINE and _last_kind() != K.INDENT and _last_kind() != K.DEDENT:
						_emit(K.NEWLINE, "\\n", _i - _line_start + 1)
					at_line_start = true
				_i += 1
				_line += 1
				_line_start = _i
			elif c == 32 or c == 9:
				_i += 1
			elif c == 13:
				if _c(_i + 1) != 10:
					return _fail("\\r", "lone carriage return")
				_i += 1
			elif c == 92:   # \ 줄 이음 — 바로 뒤가 줄바꿈일 때만
				var nx: int = _c(_i + 1)
				if nx == 13 and _c(_i + 2) == 10:
					_i += 3
				elif nx == 10:
					_i += 2
				else:
					return _fail("\\", "backslash must end the line")
				_line += 1
				_line_start = _i
			elif c == 35:   # # 주석 — 줄바꿈(\n)까지. 제어 문자는 거부
				while _i < _n and _c(_i) != 10:
					var cc: int = _c(_i)
					if cc == 13 and _c(_i + 1) == 10:
						_i += 1
						continue
					if (cc < 32 and cc != 9) or cc == 0xFEFF:
						return _fail("\\u%04x" % cc, "control character in comment")
					_i += 1
			elif c == 34 or c == 39:
				if not _string(K.STRING, _i):
					return false
			elif c == 38 and (_c(_i + 1) == 34 or _c(_i + 1) == 39):   # &"…" StringName
				if not _string(K.SNAME, _i + 1):
					return false
			elif c == 94 and (_c(_i + 1) == 34 or _c(_i + 1) == 39):   # ^"…" NodePath
				return _fail("^\"", "node path literal")
			elif ScriptSourceScanner._is_ident_start(c):
				var s: int = _i
				while _i < _n and ScriptSourceScanner._is_ident_char(_c(_i)):
					_i += 1
				var nc: int = _c(_i)
				if nc == 34 or nc == 39 or nc >= 128:
					var bad: String = _t.substr(s, _i - s + 1)
					_i = s
					return _fail(bad, "prefixed string literal" if nc < 128 else "non-ASCII identifier")
				_emit(K.NAME, _t.substr(s, _i - s), s - _line_start + 1)
			elif ScriptSourceScanner._is_digit(c) or (c == 46 and ScriptSourceScanner._is_digit(_c(_i + 1))):
				if not _number():
					return false
			elif c == 64:   # @annotation
				var s2: int = _i
				_i += 1
				while _i < _n and ScriptSourceScanner._is_ident_char(_c(_i)):
					_i += 1
				_emit(K.ANNOT, _t.substr(s2, _i - s2), s2 - _line_start + 1)
			elif c == 36:   # $Node
				_emit(K.OP, "$", _i - _line_start + 1)
				_i += 1
			else:
				if c >= 128 or c < 32:
					return _fail(String.chr(c) if c >= 32 else "\\u%04x" % c, "character outside the grammar")
				var matched: String = ""
				for op: String in ScriptSourceScanner.OPERATORS:
					if _t.substr(_i, op.length()) == op:
						matched = op
						break
				if matched.is_empty():
					return _fail(String.chr(c), "character outside the grammar")
				if matched == "(" or matched == "[" or matched == "{":
					_depth += 1
				elif matched == ")" or matched == "]" or matched == "}":
					if _depth == 0:
						return _fail(matched, "unbalanced bracket")
					_depth -= 1
				_emit(K.OP, matched, _i - _line_start + 1)
				_i += matched.length()
		if _depth != 0:
			return _fail("EOF", "unclosed bracket")
		if _last_kind() != K.NEWLINE and _last_kind() != K.DEDENT and _last_kind() != K.INDENT and not tokens.is_empty():
			_emit(K.NEWLINE, "\\n", 1)
		while _indents.size() > 1:
			_indents.pop_back()
			_emit(K.DEDENT, "", 1)
		_emit(K.EOF, "EOF", 1)
		return true

	## 줄 머리 들여쓰기 → INDENT/DEDENT. 빈 줄·주석 줄은 들여쓰기를 보지 않는다. 탭·공백을 섞으면 거부
	func _indentation() -> bool:
		var width: int = 0
		var s: int = _i
		while _i < _n and (_c(_i) == 32 or _c(_i) == 9):
			var ch: int = _c(_i)
			if _indent_char == 0:
				_indent_char = ch
			elif ch != _indent_char:
				return _fail("indent", "tabs and spaces mixed in indentation")
			width += 1
			_i += 1
		var nc: int = _c(_i)
		if _i >= _n or nc == 10 or nc == 35 or (nc == 13 and _c(_i + 1) == 10):
			return true   # 빈 줄·주석 줄
		if s == 0 and _i == 0 and nc == 0xFEFF:
			return _fail("BOM", "byte order mark")
		var top: int = _indents[_indents.size() - 1]
		if width > top:
			_indents.append(width)
			_emit(K.INDENT, "", 1)
		elif width < top:
			while width < _indents[_indents.size() - 1]:
				_indents.pop_back()
				_emit(K.DEDENT, "", 1)
			if width != _indents[_indents.size() - 1]:
				return _fail("indent", "inconsistent dedent")
		return true

	## 한 줄 문자열만(삼중 따옴표·줄 이음 거부), 이스케이프 = \\ \" \' \n \t 만
	func _string(kind: int, quote_at: int) -> bool:
		var q: int = _c(quote_at)
		var col: int = _i - _line_start + 1
		if _c(quote_at + 1) == q and _c(quote_at + 2) == q:
			return _fail(String.chr(q).repeat(3), "triple-quoted string")
		var j: int = quote_at + 1
		var buf: String = ""
		while true:
			if j >= _n:
				_i = j
				return _fail("EOF", "unterminated string")
			var ch: int = _c(j)
			if ch == 10 or ch == 13:
				_i = j
				return _fail("\\n", "line break inside string")
			if ch == 92:
				var e: int = _c(j + 1)
				if e == 92 or e == 34 or e == 39:
					buf += String.chr(e)
				elif e == 110:
					buf += "\n"
				elif e == 116:
					buf += "\t"
				else:
					_i = j
					return _fail("\\" + (String.chr(e) if e >= 32 else ""), "escape sequence outside the grammar")
				j += 2
				continue
			if ch == q:
				j += 1
				break
			if (ch < 32 and ch != 9) or ch == 0xFEFF:
				_i = j
				return _fail("\\u%04x" % ch, "control character in string")
			buf += String.chr(ch)
			j += 1
		_emit(kind, buf, col)
		_i = j
		return true

	func _number() -> bool:
		var s: int = _i
		var is_float: bool = false
		if _c(_i) == 48 and (_c(_i + 1) == 120 or _c(_i + 1) == 98 or _c(_i + 1) == 88 or _c(_i + 1) == 66):
			return _fail(_t.substr(_i, 2), "hex/binary number")
		while _i < _n and (ScriptSourceScanner._is_digit(_c(_i)) or _c(_i) == 95):
			_i += 1
		if _c(_i) == 46 and ScriptSourceScanner._is_digit(_c(_i + 1)):
			is_float = true
			_i += 1
			while _i < _n and (ScriptSourceScanner._is_digit(_c(_i)) or _c(_i) == 95):
				_i += 1
		elif _c(_i) == 46 and not ScriptSourceScanner._is_ident_start(_c(_i + 1)):
			is_float = true
			_i += 1
		if _c(_i) == 101 or _c(_i) == 69:
			is_float = true
			_i += 1
			if _c(_i) == 43 or _c(_i) == 45:
				_i += 1
			if not ScriptSourceScanner._is_digit(_c(_i)):
				return _fail(_t.substr(s, _i - s), "malformed number")
			while _i < _n and ScriptSourceScanner._is_digit(_c(_i)):
				_i += 1
		if ScriptSourceScanner._is_ident_char(_c(_i)) or _c(_i) >= 128:
			return _fail(_t.substr(s, _i - s + 1), "malformed number")
		var txt: String = _t.substr(s, _i - s)
		var tok := _emit(K.FLOAT if is_float else K.INT, txt, s - _line_start + 1)
		if not is_float:
			var digits: String = txt.replace("_", "")
			tok.value = digits.to_int() if digits.length() <= 9 else 1000000000
		return true


# ------------------------------------------------------------------------------------------------
# 구문·의미 — 재귀 하강. 문장 하나에서 위반이 나면 그 문장(과 딸린 블록)을 건너뛰고 다음 문장부터 계속(연쇄 문제 억제)
class _Parser:
	extends RefCounted
	var issues: Array[SchemaIssue] = []
	var _toks: Array[_Tok]
	var _p: int = 0
	var _rules: ModuleScriptRules
	var _allowed: Dictionary = {}       # 이름 → true (rules.allowed_identifiers)
	var _forbidden_kw: Dictionary = {}  # 이름 → true (rules.forbidden_keywords)
	var _max_nesting: int = 2
	var _max_range: int = 1000
	var _allow_recursion: bool = false
	var _base: String = ""
	var _members: Dictionary = {}       # 이름 → {"kind": "var"|"const"|"func", "type": String, "value": int, "has_value": bool}
	var _funcs: Dictionary = {}         # 함수 이름 → {"line": int, "calls": Array[Dictionary]{callee, line, col}}
	var _cur_func: String = ""
	var _scopes: Array[Dictionary] = []
	var _for_depth: int = 0
	var _nest: int = 0
	var _err: bool = false
	var _stopped: bool = false
	## 멤버 변수 초기화식을 읽는 중(P4-FS — R-α RA-02, Queen D-086): GDScript는 멤버 초기화식을 `new()` 안에서 돌린다 — Core가 훅 메서드를
	## 부르는 자리가 아니라 HookHost 시간 상한(H-6) 밖. 그래서 상수 식만: 리터럴 · const 이름 · 값 타입 생성자(인수도 상수 식) · 그 연산.
	## 자기 함수·전역 함수·메서드 호출과 var 멤버 참조는 rule "member_init"
	var _const_init: bool = false

	func _init(tokens: Array[_Tok], rules: ModuleScriptRules) -> void:
		_toks = tokens
		_rules = rules
		for n: String in rules.allowed_identifiers:
			_allowed[n] = true
		for k: String in rules.forbidden_keywords:
			_forbidden_kw[k] = true
		if rules.limits.has("max_for_nesting"):
			_max_nesting = int(rules.limits["max_for_nesting"])
		if rules.limits.has("max_range_constant"):
			_max_range = int(rules.limits["max_range_constant"])
		if rules.limits.has("allow_recursion"):
			_allow_recursion = bool(rules.limits["allow_recursion"])

	# ---- 토큰 보조 ----
	func _peek(off: int = 0) -> _Tok:
		var at: int = mini(_p + off, _toks.size() - 1)
		return _toks[at]

	func _next() -> _Tok:
		var t: _Tok = _toks[_p]
		if _p < _toks.size() - 1:
			_p += 1
		return t

	func _is(text: String, off: int = 0) -> bool:
		var t: _Tok = _peek(off)
		return (t.kind == K.OP or t.kind == K.NAME) and t.text == text

	func _accept(text: String) -> bool:
		if _is(text):
			_next()
			return true
		return false

	## 위반 하나 기록 — 같은 문장에서는 첫 위반만(_err)
	func _fail(tok: _Tok, rule: String, message: String, token_text: String = "") -> void:
		if _err or _stopped:
			_err = true
			return
		_err = true
		var shown: String = token_text if not token_text.is_empty() else tok.text
		if tok.kind == K.EOF:
			shown = "EOF"
		elif tok.kind == K.NEWLINE:
			shown = "end of line"
		elif tok.kind == K.INDENT:
			shown = "indent"
		elif tok.kind == K.DEDENT:
			shown = "dedent"
		var r: String = rule
		if _forbidden_kw.has(shown):
			r = "forbidden_keyword"
		_add(tok.line, tok.col, shown, r, message)

	func _add(line: int, col: int, token: String, rule: String, message: String) -> void:
		if _stopped:
			return
		issues.append(ScriptSourceScanner._issue(line, col, token, rule, message))
		if issues.size() >= ScriptSourceScanner.MAX_ISSUES:
			_stopped = true

	func _expect(text: String, rule: String = "grammar") -> bool:
		if _err:
			return false
		if _accept(text):
			return true
		_fail(_peek(), rule, "expected \"%s\"" % text)
		return false

	func _expect_name(rule: String = "grammar") -> _Tok:
		if _err:
			return null
		var t: _Tok = _peek()
		if t.kind != K.NAME or ScriptSourceScanner.KEYWORDS.has(t.text):
			_fail(t, rule, "expected a name")
			return null
		return _next()

	## 문장 끝까지(그리고 딸린 들여쓴 블록까지) 건너뛴다
	func _sync() -> void:
		while _peek().kind != K.NEWLINE and _peek().kind != K.EOF and _peek().kind != K.DEDENT:
			_next()
		if _peek().kind == K.NEWLINE:
			_next()
		if _peek().kind == K.INDENT:
			_skip_block()

	func _skip_block() -> void:
		var depth: int = 0
		while _peek().kind != K.EOF:
			var t: _Tok = _next()
			if t.kind == K.INDENT:
				depth += 1
			elif t.kind == K.DEDENT:
				depth -= 1
				if depth == 0:
					return

	func _end_statement() -> void:
		if _err:
			return
		var t: _Tok = _peek()
		if t.kind == K.NEWLINE:
			_next()
		elif t.kind == K.EOF or t.kind == K.DEDENT:
			pass
		else:
			_fail(t, "grammar", "expected end of statement")

	# ---- 이름·타입 표 ----
	func _allowed_name(n: String) -> bool:
		return _allowed.has(n)

	func _is_value_type(n: String) -> bool:
		return ScriptSourceScanner.VALUE_TYPE_METHODS.has(n) and _allowed_name(n)

	func _is_facade(n: String) -> bool:
		return ScriptSourceScanner.FACADE_METHODS.has(n) and _allowed_name(n)

	func _is_view(n: String) -> bool:
		return ScriptSourceScanner.VIEW_FIELDS.has(n) and _allowed_name(n)

	func _is_global_fn(n: String) -> bool:
		return ScriptSourceScanner.GLOBAL_FUNCTIONS.has(n) and _allowed_name(n)

	func _base_type(t: String) -> String:
		return "Array" if t.begins_with("Array[") else t

	## 선언 이름이 쓸 수 있는가(꼴·예약어·전역·Object 메서드·엔진 가상·문법 이름과 겹침)
	func _check_decl_name(tok: _Tok, is_const: bool, is_func: bool) -> bool:
		var n: String = tok.text
		if not ScriptSourceScanner._good_decl_name(n, is_const):
			_fail(tok, "declaration", "declared names must be ASCII snake_case")
			return false
		if ScriptSourceScanner.KEYWORDS.has(n) or ScriptSourceScanner.GDSCRIPT_GLOBALS.has(n) \
				or ScriptSourceScanner.OBJECT_METHODS.has(n) or ScriptSourceScanner.ENGINE_VIRTUALS.has(n) \
				or _allowed.has(n) or _forbidden_kw.has(n) or ScriptSourceScanner.VALUE_TYPE_METHODS.has(n):
			_fail(tok, "declaration", "name is reserved")
			return false
		if not is_func and _funcs.has(n):
			_fail(tok, "declaration", "name already used by a function")
			return false
		return true

	## Type := 값 타입 | 파사드·뷰 | "Array[" Type "]" | "Dictionary" (+ 반환 자리의 void)
	func _parse_type(allow_void: bool) -> String:
		if _err:
			return ""
		var t: _Tok = _peek()
		if t.kind != K.NAME:
			_fail(t, "type", "expected a type")
			return ""
		if t.text == "void" and allow_void:
			_next()
			return "void"
		if t.text == "Array" and _allowed_name("Array") and _is("[", 1):
			_next()
			_next()
			var inner: String = _parse_type(false)
			if not _expect("]", "type"):
				return ""
			return "Array[%s]" % inner
		if _is_value_type(t.text) or _is_facade(t.text) or _is_view(t.text):
			_next()
			return t.text
		_fail(t, "type", "type outside the allowed list")
		return ""

	# ---- 스코프 ----
	func _lookup(n: String) -> Dictionary:
		for idx: int in range(_scopes.size() - 1, -1, -1):
			var sc: Dictionary = _scopes[idx]
			if sc.has(n):
				return sc[n]
		if _members.has(n):
			return _members[n]
		return {}

	func _declare_local(tok: _Tok, type_name: String) -> void:
		if _err:
			return
		if not _check_decl_name(tok, false, false):
			return
		if not _lookup(tok.text).is_empty() or _funcs.has(tok.text):
			_fail(tok, "declaration", "name shadows another declaration")
			return
		var sc: Dictionary = _scopes[_scopes.size() - 1]
		sc[tok.text] = {"kind": "var", "type": type_name}

	# ================================================================================================
	func run() -> void:
		_collect_members()
		if issues.size() > 0:
			return
		_parse_extends()
		while _peek().kind != K.EOF and not _stopped:
			_err = false
			_parse_member()
			if _err:
				_sync()
		if not _allow_recursion and not _stopped:
			_check_recursion()

	## 1차: 최상위 func·var·const 이름(앞 참조 — GDScript 멤버는 선언 순서와 무관)
	func _collect_members() -> void:
		var depth: int = 0
		var line_start: bool = true
		for idx: int in range(_toks.size()):
			var t: _Tok = _toks[idx]
			if t.kind == K.INDENT:
				depth += 1
				continue
			if t.kind == K.DEDENT:
				depth -= 1
				continue
			if t.kind == K.NEWLINE:
				line_start = true
				continue
			if line_start and depth == 0 and t.kind == K.NAME and idx + 1 < _toks.size() and _toks[idx + 1].kind == K.NAME:
				var nm: String = _toks[idx + 1].text
				if t.text == "func" and not _funcs.has(nm):
					_funcs[nm] = {"line": t.line, "calls": []}
				elif (t.text == "var" or t.text == "const") and not _members.has(nm):
					var ty: String = "!error"   # 타입 없는 선언 = 위반(선언 자리에서 한 번 보고, 쓰는 자리에서는 연쇄 문제를 내지 않음)
					var val: int = 0
					var has_val: bool = false
					if idx + 3 < _toks.size() and _toks[idx + 2].text == ":" and _toks[idx + 3].kind == K.NAME:
						ty = _toks[idx + 3].text
						if ty == "Array" and idx + 6 < _toks.size() and _toks[idx + 4].text == "[" and _toks[idx + 6].text == "]":
							ty = "Array[%s]" % _toks[idx + 5].text
					if t.text == "const":
						var eq: int = idx + 2
						while eq < _toks.size() and _toks[eq].kind != K.NEWLINE and _toks[eq].text != "=":
							eq += 1
						if eq + 1 < _toks.size() and _toks[eq].text == "=":
							var neg: bool = _toks[eq + 1].text == "-"
							var vt: _Tok = _toks[eq + 2] if neg and eq + 2 < _toks.size() else _toks[eq + 1]
							if vt.kind == K.INT:
								val = -vt.value if neg else vt.value
								has_val = true
							if ty == "!error":
								ty = _literal_type(vt)
					_members[nm] = {"kind": t.text, "type": ty, "value": val, "has_value": has_val}
			line_start = false

	static func _literal_type(vt: _Tok) -> String:
		match vt.kind:
			K.INT:
				return "int"
			K.FLOAT:
				return "float"
			K.STRING:
				return "String"
			K.SNAME:
				return "StringName"
		if vt.kind == K.NAME and (vt.text == "true" or vt.text == "false"):
			return "bool"
		return "!error"

	## 첫 문장 = extends <훅 기반 이름>. 앞에 다른 줄(@tool · class_name …)이 있으면 그 줄을 보고하고 다음 줄의 extends를 읽는다
	func _parse_extends() -> void:
		_err = false
		var t: _Tok = _peek()
		if not _is("extends"):
			_fail(t, "extends", "the script must start with extends <hook base>")
			_sync()
			_err = false
			if not _is("extends"):
				return
		_next()
		var b: _Tok = _peek()
		if b.kind != K.NAME or not ScriptSourceScanner.HOOK_METHODS.has(b.text) or not _allowed_name(b.text):
			_fail(b, "extends", "extends must name one of the three hook base classes")
			_sync()
			return
		_next()
		_base = b.text
		_end_statement()
		if _err:
			_sync()

	func _parse_member() -> void:
		_nest = 0
		_scopes = []
		_cur_func = ""
		_for_depth = 0
		_const_init = false
		var t: _Tok = _peek()
		if t.kind == K.NEWLINE or t.kind == K.DEDENT:
			_next()
			return
		if t.kind == K.ANNOT:
			_fail(t, "annotation", "annotations are not allowed")
			return
		if t.kind != K.NAME:
			_fail(t, "grammar", "expected const, var or func")
			return
		match t.text:
			"const":
				_next()
				_parse_const()
			"var":
				_next()
				_parse_var_decl(true)
				_end_statement()
			"func":
				_next()
				_parse_func()
			_:
				_fail(t, "grammar", "only const, var and func are allowed at the top level")

	func _parse_const() -> void:
		var nt: _Tok = _expect_name("declaration")
		if nt == null or not _check_decl_name(nt, true, false):
			return
		if _accept(":"):
			_parse_type(false)
		if not _expect("="):
			return
		var neg: bool = _accept("-")
		var v: _Tok = _peek()
		if v.kind == K.INT or v.kind == K.FLOAT or (not neg and (v.kind == K.STRING or v.kind == K.SNAME
				or (v.kind == K.NAME and (v.text == "true" or v.text == "false")))):
			_next()
			if v.kind == K.STRING or v.kind == K.SNAME:
				_check_string_literal(v)
		else:
			_fail(v, "const", "a constant must be a literal")
			return
		_end_statement()

	## var NAME ":" Type ["=" expr] — 멤버(is_member) 또는 지역
	func _parse_var_decl(is_member: bool) -> void:
		var nt: _Tok = _expect_name("declaration")
		if nt == null:
			return
		if is_member and not _check_decl_name(nt, false, false):
			return
		if _is(":="):
			_fail(_peek(), "untyped", "declarations need an explicit type (\": Type\")")
			return
		if not _is(":"):
			_fail(_peek(), "untyped", "declarations need an explicit type (\": Type\")")
			if not is_member and not _scopes.is_empty():
				(_scopes[_scopes.size() - 1] as Dictionary)[nt.text] = {"kind": "var", "type": "!error"}
			return
		_next()
		var ty: String = _parse_type(false)
		if _err:
			return
		if _accept("="):
			_const_init = is_member
			_parse_expr()
			_const_init = false
		if not is_member:
			_declare_local(nt, ty)

	func _parse_func() -> void:
		var nt: _Tok = _expect_name("declaration")
		if nt == null:
			return
		var name: String = nt.text
		var is_hook_method: bool = (ScriptSourceScanner.HOOK_METHODS[_base] as Array).has(name) if _base != "" else false
		if not is_hook_method and not _check_decl_name(nt, false, true):
			return
		if _members.has(name):
			_fail(nt, "declaration", "name already used by a member")
			return
		_cur_func = name
		_scopes = [{}]
		_for_depth = 0
		if not _expect("("):
			return
		if not _is(")"):
			while true:
				var pt: _Tok = _expect_name("declaration")
				if pt == null:
					return
				if not _is(":"):
					_fail(_peek(), "untyped", "parameters need an explicit type")
					return
				_next()
				var pty: String = _parse_type(false)
				if _err:
					return
				if _is("="):
					_fail(_peek(), "grammar", "default parameter values are not allowed")
					return
				_declare_local(pt, pty)
				if _err:
					return
				if not _accept(","):
					break
		if not _expect(")"):
			return
		if _accept("->"):
			_parse_type(true)
		if not _expect(":"):
			return
		_parse_block()
		_cur_func = ""

	## block := NEWLINE INDENT stmt+ DEDENT | 같은 줄 단순 문장 하나
	func _parse_block() -> void:
		if _err:
			return
		_nest += 1
		if _nest > ScriptSourceScanner.MAX_NESTING:
			_fail(_peek(), "nesting", "blocks nested too deeply")
			_nest -= 1
			return
		if _peek().kind == K.NEWLINE:
			_next()
			if _peek().kind != K.INDENT:
				_fail(_peek(), "grammar", "expected an indented block")
				_nest -= 1
				return
			_next()
			_scopes.append({})
			while _peek().kind != K.DEDENT and _peek().kind != K.EOF and not _stopped:
				_parse_statement()
				if _err:
					_sync()
					_err = false
			_scopes.pop_back()
			if _peek().kind == K.DEDENT:
				_next()
		else:
			_scopes.append({})
			_parse_simple_statement()
			_scopes.pop_back()
			if not _err:
				_end_statement()
		_nest -= 1

	func _parse_statement() -> void:
		var t: _Tok = _peek()
		if t.kind == K.NEWLINE:
			_next()
			return
		if t.kind == K.NAME:
			match t.text:
				"if":
					_parse_if()
					return
				"for":
					_parse_for()
					return
				"match":
					_parse_match()
					return
		_parse_simple_statement()
		if not _err:
			_end_statement()

	func _parse_simple_statement() -> void:
		var t: _Tok = _peek()
		if t.kind == K.ANNOT:
			_fail(t, "annotation", "annotations are not allowed")
			return
		if t.kind == K.NAME:
			match t.text:
				"var":
					_next()
					_parse_var_decl(false)
					return
				"pass":
					_next()
					return
				"return":
					_next()
					if _peek().kind != K.NEWLINE and _peek().kind != K.EOF and _peek().kind != K.DEDENT:
						_parse_expr()
					return
				"if", "for", "match", "elif", "else", "while", "await", "break", "continue", "signal", "static", "class", \
						"class_name", "enum", "const", "func", "extends", "breakpoint", "assert", "super", "self":
					_fail(t, "grammar", "statement outside the allowed subset")
					return
		# 식 문장: 호출 또는 대입
		var info: Dictionary = _parse_expr()
		if _err:
			return
		var op: _Tok = _peek()
		if op.kind == K.OP and (ASSIGN_OPS_SET.has(op.text) or OTHER_ASSIGN.has(op.text)):
			if not ASSIGN_OPS_SET.has(op.text):
				_fail(op, "grammar", "assignment operator outside the allowed subset")
				return
			if not bool(info.get("lvalue", false)):
				_fail(t, "lvalue", "only local variables, parameters, own member variables and their [index] can be assigned")
				return
			_next()
			_parse_expr()
			return
		if info.get("kind", "") != "call":
			_fail(t, "grammar", "only calls and assignments can be statements")

	const ASSIGN_OPS_SET: Array[String] = ["=", "+=", "-=", "*="]
	const OTHER_ASSIGN: Array[String] = ["/=", "%=", "**=", "&=", "|=", "^=", "<<=", ">>=", ":="]

	func _parse_if() -> void:
		_next()
		_parse_expr()
		if not _expect(":"):
			return
		_parse_block()
		if _err:
			return
		while _is("elif"):
			_next()
			_parse_expr()
			if not _expect(":"):
				return
			_parse_block()
			if _err:
				return
		if _is("else"):
			_next()
			if not _expect(":"):
				return
			_parse_block()

	## for NAME [":" int] in range(INT_CONST {"," INT_CONST}) ":" block — 상수 ≤ max_range, 중첩 ≤ max_nesting
	func _parse_for() -> void:
		var ft: _Tok = _next()
		if _for_depth + 1 > _max_nesting:
			_fail(ft, "for_nesting", "for loops nested deeper than %d" % _max_nesting)
			return
		var nt: _Tok = _expect_name("declaration")
		if nt == null:
			return
		if _accept(":"):
			var it: _Tok = _peek()
			if not (it.kind == K.NAME and it.text == "int" and _allowed_name("int")):
				_fail(it, "type", "loop variable type must be int")
				return
			_next()
		if not _expect("in"):
			return
		var rt: _Tok = _peek()
		if not (rt.kind == K.NAME and rt.text == "range" and _allowed_name("range")) or not _is("(", 1):
			_fail(rt, "for_range", "for loops may only iterate over range(<constants>)")
			return
		_next()
		_next()
		var vals: Array[int] = []
		while true:
			var neg: bool = _accept("-")
			var vt: _Tok = _peek()
			var v: int = 0
			if vt.kind == K.INT:
				v = vt.value
			elif vt.kind == K.NAME and _members.has(vt.text) and (_members[vt.text] as Dictionary)["kind"] == "const" \
					and bool((_members[vt.text] as Dictionary)["has_value"]):
				v = int((_members[vt.text] as Dictionary)["value"])
			else:
				_fail(vt, "range_constant", "range() arguments must be integer constants")
				return
			_next()
			if neg:
				v = -v
			if absi(v) > _max_range:
				_fail(vt, "range_constant", "range() argument %d is larger than %d" % [v, _max_range])
				return
			vals.append(v)
			if not _accept(","):
				break
		if not _expect(")"):
			return
		if vals.size() > 3:
			_fail(rt, "range_constant", "range() takes at most three arguments")
			return
		var count: int = _range_count(vals)
		if count < 0:
			_fail(rt, "range_constant", "range() step must not be 0")
			return
		if count > _max_range:
			_fail(rt, "range_constant", "range() runs %d times (limit %d)" % [count, _max_range])
			return
		if not _expect(":"):
			return
		_for_depth += 1
		_scopes.append({})
		_declare_local(nt, "int")
		if not _err:
			_parse_block()
		_scopes.pop_back()
		_for_depth -= 1

	static func _range_count(vals: Array[int]) -> int:
		var start: int = 0
		var stop: int = 0
		var step: int = 1
		if vals.size() == 1:
			stop = vals[0]
		else:
			start = vals[0]
			stop = vals[1]
			if vals.size() == 3:
				step = vals[2]
		if step == 0:
			return -1
		if step > 0:
			return maxi(0, ceili(float(stop - start) / float(step)))
		return maxi(0, ceili(float(start - stop) / float(-step)))

	## match expr ":" { literal ":" block } — 패턴은 리터럴·_ 만
	func _parse_match() -> void:
		_next()
		_parse_expr()
		if not _expect(":"):
			return
		if _peek().kind != K.NEWLINE:
			_fail(_peek(), "grammar", "expected a new line")
			return
		_next()
		if _peek().kind != K.INDENT:
			_fail(_peek(), "grammar", "expected match branches")
			return
		_next()
		while _peek().kind != K.DEDENT and _peek().kind != K.EOF and not _stopped:
			if _peek().kind == K.NEWLINE:
				_next()
				continue
			var neg: bool = _accept("-")
			var pt: _Tok = _peek()
			var ok: bool = pt.kind == K.INT or pt.kind == K.FLOAT
			if not neg:
				ok = ok or pt.kind == K.STRING or pt.kind == K.SNAME or (pt.kind == K.NAME and pt.text in ["true", "false", "_"])
			if not ok:
				_fail(pt, "match", "match patterns must be literals")
				return
			_next()
			if pt.kind == K.STRING or pt.kind == K.SNAME:
				_check_string_literal(pt)
			if not _expect(":"):
				return
			_parse_block()
			if _err:
				return
		if _peek().kind == K.DEDENT:
			_next()

	# ================================================================================================
	# 식 — 결과 정보 {kind, type, lvalue}
	func _parse_expr() -> Dictionary:
		if _err:
			return {}
		_nest += 1
		if _nest > ScriptSourceScanner.MAX_NESTING:
			_fail(_peek(), "nesting", "expression nested too deeply")
			_nest -= 1
			return {}
		var a: Dictionary = _parse_or()
		if _is("if") and not _err:
			_next()
			_parse_or()
			if _expect("else"):
				_parse_expr()
			a = {"kind": "expr", "type": ""}
		_nest -= 1
		return a

	func _parse_or() -> Dictionary:
		var a: Dictionary = _parse_and()
		while not _err and (_is("or") or _is("||")):
			_next()
			_parse_and()
			a = {"kind": "expr", "type": "bool"}
		return a

	func _parse_and() -> Dictionary:
		var a: Dictionary = _parse_not()
		while not _err and (_is("and") or _is("&&")):
			_next()
			_parse_not()
			a = {"kind": "expr", "type": "bool"}
		return a

	func _parse_not() -> Dictionary:
		if _is("not") or _is("!"):
			_next()
			_nest += 1
			if _nest > ScriptSourceScanner.MAX_NESTING:
				_fail(_peek(), "nesting", "expression nested too deeply")
				_nest -= 1
				return {}
			_parse_not()
			_nest -= 1
			return {"kind": "expr", "type": "bool"}
		return _parse_cmp()

	func _parse_cmp() -> Dictionary:
		var a: Dictionary = _parse_add()
		while not _err:
			var t: _Tok = _peek()
			if t.kind == K.OP and COMPARE_OPS.has(t.text):
				_next()
				_parse_add()
				a = {"kind": "expr", "type": "bool"}
			elif t.kind == K.NAME and (t.text == "in" or t.text == "is" or t.text == "as"):
				_fail(t, "grammar", "operator outside the allowed subset")
				break
			elif t.kind == K.OP and (t.text == "&" or t.text == "|" or t.text == "^" or t.text == "<<" or t.text == ">>"):
				_fail(t, "grammar", "bitwise operators are outside the allowed subset")
				break
			else:
				break
		return a

	func _parse_add() -> Dictionary:
		var a: Dictionary = _parse_mul()
		while not _err and (_is("+") or _is("-")):
			_next()
			_parse_mul()
			a = {"kind": "expr", "type": ""}
		return a

	func _parse_mul() -> Dictionary:
		var a: Dictionary = _parse_unary()
		while not _err and (_is("*") or _is("/") or _is("%")):
			_next()
			_parse_unary()
			a = {"kind": "expr", "type": ""}
		return a

	func _parse_unary() -> Dictionary:
		if _is("-") or _is("+"):
			_next()
			_nest += 1
			if _nest > ScriptSourceScanner.MAX_NESTING:
				_fail(_peek(), "nesting", "expression nested too deeply")
				_nest -= 1
				return {}
			_parse_unary()
			_nest -= 1
			return {"kind": "expr", "type": ""}
		if _is("~"):
			_fail(_peek(), "grammar", "bitwise operators are outside the allowed subset")
			return {}
		var a: Dictionary = _parse_postfix()
		while not _err and _is("**"):
			_next()
			_parse_unary()
			a = {"kind": "expr", "type": ""}
		return a

	## primary + 첨자. 멤버 접근(.)은 NAME 수신자에서만(_parse_name) — 그 밖의 식 뒤 "."는 사슬 접근이라 거부
	func _parse_postfix() -> Dictionary:
		var a: Dictionary = _parse_primary()
		while not _err:
			if _is("["):
				var bt: _Tok = _peek()
				var ty: String = _base_type(String(a.get("type", "")))
				if ty == "!error":
					_err = true
					return {}
				if not SUBSCRIPT_READ.has(ty):
					_fail(bt, "subscript", "[ ] only on Array, Dictionary, PackedStringArray or String values")
					return {}
				_next()
				_parse_expr()
				if not _expect("]"):
					return {}
				var lv: bool = bool(a.get("name_lvalue", false)) and SUBSCRIPT_WRITE.has(ty)
				a = {"kind": "subscript", "type": "", "lvalue": lv}
			elif _is("."):
				_fail(_peek(), "member", "member access is allowed only on a typed variable name (no chains)")
				return {}
			elif _is("("):
				_fail(_peek(), "grammar", "only names can be called")
				return {}
			else:
				break
		return a

	func _parse_primary() -> Dictionary:
		if _err:
			return {}
		var t: _Tok = _peek()
		match t.kind:
			K.INT:
				_next()
				return {"kind": "literal", "type": "int"}
			K.FLOAT:
				_next()
				return {"kind": "literal", "type": "float"}
			K.STRING:
				_next()
				_check_string_literal(t)
				return {"kind": "literal", "type": "String"}
			K.SNAME:
				_next()
				_check_string_literal(t)
				return {"kind": "literal", "type": "StringName"}
			K.ANNOT:
				_fail(t, "annotation", "annotations are not allowed")
				return {}
			K.NAME:
				if t.text == "true" or t.text == "false":
					_next()
					return {"kind": "literal", "type": "bool"}
				if t.text == "null":
					_next()
					return {"kind": "literal", "type": ""}
				if t.text == "func":
					_fail(t, "lambda", "lambdas are not allowed")
					return {}
				return _parse_name()
			K.OP:
				if t.text == "(":
					_next()
					var inner: Dictionary = _parse_expr()
					_expect(")")
					return {"kind": "expr", "type": inner.get("type", "")}
				if t.text == "[":
					_next()
					while not _is("]") and not _err:
						_parse_expr()
						if not _accept(","):
							break
					_expect("]")
					return {"kind": "literal", "type": "Array"}
				if t.text == "{":
					_next()
					while not _is("}") and not _err:
						_parse_expr()
						if not _expect(":"):
							return {}
						_parse_expr()
						if not _accept(","):
							break
					_expect("}")
					return {"kind": "literal", "type": "Dictionary"}
				if t.text == "$" or t.text == "%":
					_fail(t, "node_path", "node paths ($, %) are not allowed")
					return {}
		_fail(t, "grammar", "unexpected token")
		return {}

	## NAME 으로 시작하는 primary: 호출 · 수신자.멤버 · 값 이름
	func _parse_name() -> Dictionary:
		var t: _Tok = _next()
		var n: String = t.text
		if _is("("):
			return _parse_bare_call(t)
		if _is("."):
			if _const_init:
				_fail(t, "member_init", "member initializers may only use literals, constants and value constructors (they run in new())")
				return {}
			return _parse_member_access(t)
		var d: Dictionary = _lookup(n)
		if not d.is_empty():
			var kind: String = String(d["kind"])
			var ty: String = String(d["type"])
			if ty == "!error":
				_err = true   # 이미 보고한 타입 없는 선언 — 연쇄 문제를 내지 않는다
				return {}
			if _const_init and kind != "const":
				_fail(t, "member_init", "member initializers may only use literals, constants and value constructors (they run in new())")
				return {}
			return {"kind": "name", "type": ty, "lvalue": kind == "var", "name_lvalue": kind == "var"}
		if _funcs.has(n):
			_fail(t, "callable", "a method can be passed as a value only as the callback of schedule()")
			return {}
		_fail(t, "identifier", "identifier outside the allowed list")
		return {}

	## NAME "(" args ")" — 자기 메서드 · 허용 전역 함수 · 값 타입 생성자
	func _parse_bare_call(t: _Tok) -> Dictionary:
		var n: String = t.text
		var ret: String = ""
		if _const_init and not _is_value_type(n):
			_fail(t, "member_init", "member initializers may only use literals, constants and value constructors (they run in new())")
			return {}
		if _funcs.has(n):
			if _cur_func != "":
				((_funcs[_cur_func] as Dictionary)["calls"] as Array).append({"callee": n, "line": t.line, "col": t.col})
		elif _is_global_fn(n):
			pass
		elif _is_value_type(n):
			ret = n
		elif ScriptSourceScanner.OBJECT_METHODS.has(n):
			_fail(t, "object_method", "Object methods are not allowed")
			return {}
		else:
			_fail(t, "identifier", "call outside the allowed list")
			return {}
		_parse_args(false)
		return {"kind": "call", "type": ret}

	## RECV "." METHOD "(" args ")" | VIEW "." FIELD — RECV는 정적 타입이 선언된 변수 이름(S4-G1)
	func _parse_member_access(recv: _Tok) -> Dictionary:
		_next()   # "."
		var mt: _Tok = _peek()
		if mt.kind != K.NAME:
			_fail(mt, "member", "expected a member name")
			return {}
		_next()
		var m: String = mt.text
		var d: Dictionary = _lookup(recv.text)
		if d.is_empty():
			if _funcs.has(recv.text):
				_fail(recv, "callable", "methods cannot be used as values")
			else:
				_fail(recv, "identifier", "identifier outside the allowed list", recv.text)
			return {}
		var ty: String = String(d["type"])
		if ty == "!error":
			_err = true
			return {}
		var base: String = _base_type(ty)
		# S4-G2: Object 메서드는 어떤 수신자에도 금지 — Dictionary.get 같은 값 타입 표의 이름만 S4-G1 ②로 통과
		var value_method: bool = _is_value_type(base) and (ScriptSourceScanner.VALUE_TYPE_METHODS[base] as Array).has(m)
		if ScriptSourceScanner.OBJECT_METHODS.has(m) and not value_method:
			_fail(mt, "object_method", "Object methods are not allowed")
			return {}
		if _is("("):
			if _is_facade(base):
				var methods: Dictionary = ScriptSourceScanner.FACADE_METHODS[base]
				if not methods.has(m):
					_fail(mt, "member", "%s has no allowed method \"%s\"" % [base, m])
					return {}
				_parse_args(m == "schedule")
				return {"kind": "call", "type": String(methods[m])}
			if _is_value_type(base):
				if not (ScriptSourceScanner.VALUE_TYPE_METHODS[base] as Array).has(m):
					_fail(mt, "member", "%s has no allowed method \"%s\"" % [base, m])
					return {}
				_parse_args(false)
				return {"kind": "call", "type": ""}
			_fail(mt, "member", "methods can be called only on facade or value-typed variables")
			return {}
		if _is_view(base):
			var fields: Dictionary = ScriptSourceScanner.VIEW_FIELDS[base]
			if not fields.has(m):
				_fail(mt, "member", "%s has no field \"%s\"" % [base, m])
				return {}
			if _is("."):
				_fail(_peek(), "member", "member access is allowed only on a typed variable name (no chains)")
				return {}
			return {"kind": "field", "type": String(fields[m]), "lvalue": false}
		_fail(mt, "member", "fields can be read only from view types")
		return {}

	## 인수 목록. schedule_callback이면 둘째 인수는 자기 메서드 이름 하나만(S4-G3)
	func _parse_args(schedule_callback: bool) -> void:
		if not _expect("("):
			return
		var index: int = 0
		while not _is(")") and not _err:
			if schedule_callback and index == 1:
				var ct: _Tok = _peek()
				if ct.kind == K.NAME and _funcs.has(ct.text) and (_is(")", 1) or _is(",", 1)):
					_next()
				else:
					_fail(ct, "callable", "the schedule() callback must be the name of one of this script's methods")
					return
			else:
				_parse_expr()
			index += 1
			if not _accept(","):
				break
		_expect(")")

	func _check_string_literal(t: _Tok) -> void:
		for part: String in ScriptSourceScanner.FORBIDDEN_STRING_PARTS:
			if t.text.find(part) >= 0:
				_fail(t, "resource_path_literal", "string literals must not contain %s" % part, part)
				return

	# ---- H-3 ① 재귀 금지(직접·간접) ----
	func _check_recursion() -> void:
		var state: Dictionary = {}   # 0 = 방문 전, 1 = 스택 위, 2 = 끝
		for f: String in _funcs.keys():
			if int(state.get(f, 0)) == 0:
				if _dfs(f, state):
					return

	func _dfs(f: String, state: Dictionary) -> bool:
		state[f] = 1
		var calls: Array = (_funcs[f] as Dictionary)["calls"]
		for c: Dictionary in calls:
			var callee: String = String(c["callee"])
			var st: int = int(state.get(callee, 0))
			if st == 1:
				_add(int(c["line"]), int(c["col"]), callee, "recursion", "recursive call (%s -> %s)" % [f, callee])
				return true
			if st == 0 and _funcs.has(callee):
				if _dfs(callee, state):
					return true
		state[f] = 2
		return false
