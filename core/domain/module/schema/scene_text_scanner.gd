class_name SceneTextScanner
extends RefCounted
## 모듈 씬·리소스(.tscn·.tres)와 가져오기 설정(.import) **텍스트** 검사(domain — 엔진 API 없음, MODULE_SYSTEM §3.6.2 ②·③).
## 규칙 = ModuleScriptRules.scene_rules(허용 목록 §3.6.2a — 목록 밖이면 거부). path = 모듈 루트 기준 파일 경로(문제 위치·확장자 판정).
## 결과 = 위반마다 SchemaIssue 하나(code = §3.4.9 SECURITY_SCENE_* · SECURITY_IMPORT_SCRIPT, line = 1부터,
## details = {what, name, node, stage = "B*"}). GodotModuleProbe.probe_scene(SceneState·Animation API)과 같은 씬에서 같은 코드 집합을
## 내야 한다(패리티 MT-187). **로드보다 먼저** 돈다 — 이 검사를 통과하지 못한 텍스트 씬은 GodotModuleProbe도 로드하지 않는다.
##
## 읽는 법(fail-closed): Godot 텍스트 리소스 형식을 토큰으로 읽되, 한 줄에 값 하나·절 하나만 받는다. 값 뒤·절 `]` 뒤에 같은 줄에
## 다른 것이 오면(엔진은 그 자리에서 새 절·키를 읽는다) `SECURITY_SCENE_FORBIDDEN_PROPERTY`(what = syntax)로 거부한다 — 편집기는 그렇게
## 쓰지 않으므로 오탐이 아니고, 숨긴 `[connection]` 같은 우회를 막는다. `;` 주석은 해석하지 않는다(주석이라고 믿고 건너뛰지 않는다).
## 값 안 생성자는 허용 목록만(Vector3·Color·NodePath·SubResource·ExtResource·Packed*Array …) — `Resource("…")`(로드할 때 그 경로를
## 바로 로드해 정적 초기화가 돈다 — P4-K 실측 E-K1)·`Object(…)`(로드할 때 엔진 객체를 만든다)는 거부.

const STAGE: String = "B*"
## 값 안에서 허용하는 생성자(Godot 텍스트 리소스 형식 — 데이터만 만드는 것)
const VALUE_CONSTRUCTORS: Array[String] = ["Vector2", "Vector2i", "Rect2", "Rect2i", "Vector3", "Vector3i", "Vector4", "Vector4i",
		"Transform2D", "Plane", "Quaternion", "AABB", "Basis", "Transform3D", "Projection", "Color", "NodePath", "SubResource",
		"ExtResource", "PackedByteArray", "PackedInt32Array", "PackedInt64Array", "PackedFloat32Array", "PackedFloat64Array",
		"PackedStringArray", "PackedVector2Array", "PackedVector3Array", "PackedColorArray", "PackedVector4Array", "Array",
		"Dictionary"]
## 스크립트로 읽히는 확장자
const SCRIPT_EXTS: Array[String] = [".gd", ".gdc", ".cs"]
## 뼈 이름·블렌드 모양 이름이 `:` 뒤에 오는 트랙(속성 규칙을 적용하지 않음 — §3.6.2a, E-16)
const TRANSFORM_TRACKS: Array[String] = ["position_3d", "rotation_3d", "scale_3d", "blend_shape"]

enum T { STR, WORD, LB, RB, LP, RP, LC, RC, EQ, COMMA, COLON, NL, EOF }


static func scan(path: String, text: String, rules: ModuleScriptRules) -> Array[SchemaIssue]:
	var sr: Dictionary = ModuleScriptRules.effective(rules).scene_rules   # 규칙 없음 = 정본 허용 목록(D-082)
	if path.to_lower().ends_with(".import"):
		return _scan_import(text)
	var doc := _Doc.new(text)
	var out: Array[SchemaIssue] = []
	doc.parse(out)
	_Rules.new(sr, doc, out).check()
	return out


## 노드 구조만 읽는다(inspect_scene의 node_names·node_paths·node_types — 로드 없음). 규칙 판정은 하지 않는다.
## 반환 {ok: bool, names: PackedStringArray, paths: PackedStringArray, types: PackedStringArray, instances: Dictionary(path → ext id)}
static func read_nodes(text: String) -> Dictionary:
	var doc := _Doc.new(text)
	var sink: Array[SchemaIssue] = []
	doc.parse(sink)
	var names := PackedStringArray()
	var paths := PackedStringArray()
	var types := PackedStringArray()
	var instances: Dictionary = {}
	for sec: _Section in doc.sections:
		if sec.kind != "node":
			continue
		names.append(String(sec.attr_value("name")))
		paths.append(sec.node_path)
		types.append(String(sec.attr_value("type")))
		if sec.attrs.has("instance"):
			instances[sec.node_path] = sec.attr_ref_id("instance")
	return {"ok": sink.is_empty(), "names": names, "paths": paths, "types": types, "instances": instances}


static func _issue(code: StringName, line: int, what: String, name: String, node: String, message: String) -> SchemaIssue:
	var i := SchemaIssue.error(code, "$", message, {"what": what, "name": name, "node": node, "stage": STAGE})
	i.line = line
	return i


## .import(ConfigFile 꼴) — 가져오기 후처리 스크립트·루트 스크립트(§3.6.2 ③). 줄 단위 + 따옴표 안 줄바꿈 추적(값이 여러 줄일 수 있다)
static func _scan_import(text: String) -> Array[SchemaIssue]:
	var out: Array[SchemaIssue] = []
	var lines: PackedStringArray = text.split("\n")
	for idx: int in range(lines.size()):
		var raw: String = lines[idx].strip_edges()
		var eq: int = raw.find("=")
		if eq <= 0:
			# 여러 줄 값의 안쪽 줄(_subresources 사전 등) — 스크립트 경로를 가리키면 그것만으로 거부
			if _mentions_script(raw):
				out.append(_issue(&"SECURITY_IMPORT_SCRIPT", idx + 1, "script reference", raw, "",
						"import option references a script"))
			continue
		var key: String = raw.substr(0, eq).strip_edges().trim_prefix("\"").trim_suffix("\"")
		var value: String = raw.substr(eq + 1).strip_edges()
		var empty: bool = value == "" or value == "\"\"" or value == "null" or value == "&\"\""
		if key.ends_with("import_script/path") and not empty:
			out.append(_issue(&"SECURITY_IMPORT_SCRIPT", idx + 1, "import_script/path", key, "",
					"import file sets an import script (%s)" % key))
		elif key.ends_with("root_script") and not empty:
			out.append(_issue(&"SECURITY_IMPORT_SCRIPT", idx + 1, "nodes/root_script", key, "",
					"import file sets a root script (%s)" % key))
		elif _mentions_script(value):
			out.append(_issue(&"SECURITY_IMPORT_SCRIPT", idx + 1, "script reference", key, "",
					"import option %s references a script" % key))
	return out


## .import 값(ConfigFile — 엔진이 읽을 때 Resource()·Object()를 그 자리에서 로드·생성한다)이 스크립트·리소스 로드·객체 생성을 담는가.
## 공백·탭을 지우고 본다(`Resource ( "…" )` 꼴도 같은 토큰)
static func _mentions_script(value: String) -> bool:
	var v: String = value.to_lower().replace(" ", "").replace("\t", "")
	for ext: String in SCRIPT_EXTS:
		if v.find(ext + "\"") >= 0:
			return true
	return v.find("resource(") >= 0 or v.find("object(") >= 0


# ------------------------------------------------------------------------------------------------
class _Tok:
	extends RefCounted
	var kind: int = 0
	var text: String = ""
	var line: int = 0
	var prefix: String = ""   # 문자열 앞 & · ^

	func _init(p_kind: int, p_text: String, p_line: int) -> void:
		kind = p_kind
		text = p_text
		line = p_line


## 절 하나: [kind attrs…] + 속성 줄
class _Section:
	extends RefCounted
	var kind: String = ""
	var line: int = 0
	var attrs: Dictionary = {}       # 키 → 값 토큰 목록(Array[_Tok])
	var props: Array[Dictionary] = []  # {key, line, toks: Array[_Tok]}
	var node_path: String = ""       # node 절: 씬 루트 기준 경로("." = 루트)
	var depth: int = 0               # node 절: 루트 = 0

	## 속성 값이 문자열 하나면 그 글자
	func attr_value(key: String) -> String:
		var toks: Array = attrs.get(key, [])
		if toks.size() == 1 and (toks[0] as _Tok).kind == T.STR:
			return (toks[0] as _Tok).text
		return ""

	## ExtResource("id") / SubResource("id") 의 id
	func attr_ref_id(key: String) -> String:
		var toks: Array = attrs.get(key, [])
		for t: _Tok in toks:
			if t.kind == T.STR:
				return t.text
		return ""


# ------------------------------------------------------------------------------------------------
class _Doc:
	extends RefCounted
	var sections: Array[_Section] = []
	var _toks: Array[_Tok] = []
	var _p: int = 0
	var _text: String
	var _lex_ok: bool = true
	var _lex_line: int = 0

	func _init(text: String) -> void:
		_text = text

	func _lex() -> void:
		var n: int = _text.length()
		var i: int = 0
		var line: int = 1
		while i < n:
			var c: int = _text.unicode_at(i)
			if c == 10:
				_toks.append(_Tok.new(T.NL, "", line))
				line += 1
				i += 1
			elif c == 32 or c == 9 or c == 13:
				i += 1
			elif c == 34 or ((c == 38 or c == 94) and i + 1 < n and _text.unicode_at(i + 1) == 34):
				var prefix: String = ""
				if c != 34:
					prefix = String.chr(c)
					i += 1
				var start_line: int = line
				var j: int = i + 1
				var buf: String = ""
				var closed: bool = false
				while j < n:
					var ch: int = _text.unicode_at(j)
					if ch == 92 and j + 1 < n:
						var e: int = _text.unicode_at(j + 1)
						if e == 10:
							line += 1
						buf += String.chr(e) if e != 110 else "\n"
						j += 2
						continue
					if ch == 34:
						closed = true
						j += 1
						break
					if ch == 10:
						line += 1
					buf += String.chr(ch)
					j += 1
				if not closed:
					_lex_ok = false
					_lex_line = start_line
					return
				var tok := _Tok.new(T.STR, buf, start_line)
				tok.prefix = prefix
				_toks.append(tok)
				i = j
			else:
				var kind: int = -1
				match c:
					91:
						kind = T.LB
					93:
						kind = T.RB
					40:
						kind = T.LP
					41:
						kind = T.RP
					123:
						kind = T.LC
					125:
						kind = T.RC
					61:
						kind = T.EQ
					44:
						kind = T.COMMA
					58:
						kind = T.COLON
				if kind >= 0:
					_toks.append(_Tok.new(kind, String.chr(c), line))
					i += 1
				else:
					var s: int = i
					while i < n:
						var w: int = _text.unicode_at(i)
						if w == 10 or w == 32 or w == 9 or w == 13 or w == 34 or w == 91 or w == 93 or w == 40 or w == 41 \
								or w == 123 or w == 125 or w == 61 or w == 44 or w == 58:
							break
						i += 1
					_toks.append(_Tok.new(T.WORD, _text.substr(s, i - s), line))
		_toks.append(_Tok.new(T.EOF, "", line))

	func _peek() -> _Tok:
		return _toks[mini(_p, _toks.size() - 1)]

	func _next() -> _Tok:
		var t: _Tok = _peek()
		if _p < _toks.size() - 1:
			_p += 1
		return t

	func _syntax(out: Array[SchemaIssue], line: int, detail: String) -> void:
		out.append(SceneTextScanner._issue(&"SECURITY_SCENE_FORBIDDEN_PROPERTY", line, "syntax", detail, "",
				"unexpected text structure (%s)" % detail))

	func parse(out: Array[SchemaIssue]) -> void:
		_lex()
		if not _lex_ok:
			_syntax(out, _lex_line, "unterminated string")
			return
		var cur: _Section = null
		while _peek().kind != T.EOF:
			var t: _Tok = _peek()
			if t.kind == T.NL:
				_next()
				continue
			if t.kind == T.LB:
				cur = _parse_header(out)
				if cur == null:
					return
				sections.append(cur)
				continue
			# key = value
			var key_parts: PackedStringArray = PackedStringArray()
			var key_line: int = t.line
			while _peek().kind == T.WORD or _peek().kind == T.STR or _peek().kind == T.COLON:
				var kt: _Tok = _next()
				key_parts.append(kt.text if kt.kind != T.COLON else ":")
			if _peek().kind != T.EQ or key_parts.is_empty():
				_syntax(out, _peek().line, "expected key = value")
				return
			_next()
			var vals: Array[_Tok] = []
			if not _parse_value(vals, 0):
				_syntax(out, key_line, "malformed value")
				return
			if _peek().kind != T.NL and _peek().kind != T.EOF:
				_syntax(out, _peek().line, "more than one value on a line")
				return
			if cur == null:
				_syntax(out, key_line, "property before any section")
				return
			cur.props.append({"key": "".join(key_parts), "line": key_line, "toks": vals})
		_resolve_node_paths()

	func _parse_header(out: Array[SchemaIssue]) -> _Section:
		var lb: _Tok = _next()
		var sec := _Section.new()
		sec.line = lb.line
		if _peek().kind != T.WORD:
			_syntax(out, lb.line, "section without a name")
			return null
		sec.kind = _next().text
		while true:
			while _peek().kind == T.NL:   # 여러 줄 절 머리(엔진은 공백으로 읽는다 — MT-195 ④)
				_next()
			if _peek().kind == T.RB:
				break
			var kt: _Tok = _peek()
			if kt.kind != T.WORD or kt.text.is_empty():
				_syntax(out, kt.line, "malformed section attribute")
				return null
			_next()
			if _peek().kind != T.EQ:
				_syntax(out, kt.line, "malformed section attribute")
				return null
			_next()
			var vals: Array[_Tok] = []
			if not _parse_value(vals, 0):
				_syntax(out, kt.line, "malformed section attribute value")
				return null
			sec.attrs[kt.text] = vals
		_next()   # ]
		if _peek().kind != T.NL and _peek().kind != T.EOF:
			_syntax(out, _peek().line, "text after a section header")
			return null
		return sec

	## 값 하나(재귀) — 토큰을 vals에 모은다. 실패면 false
	func _parse_value(vals: Array[_Tok], depth: int) -> bool:
		if depth > 64:
			return false
		while _peek().kind == T.NL and depth > 0:
			_next()
		var t: _Tok = _peek()
		match t.kind:
			T.STR:
				vals.append(_next())
				return true
			T.WORD:
				var w: _Tok = _next()
				vals.append(w)
				if (w.text == "Array" or w.text == "Dictionary") and _peek().kind == T.LB:
					# 타입 있는 모음 Array[Type](…) · Dictionary[K, V](…) — 타입 인수는 값이 아니다(버린다). 스크립트 타입이면
					# 그 ExtResource 절이 type="Script"로 따로 걸린다
					_next()
					var guard: int = 0
					while _peek().kind != T.RB:
						if _peek().kind == T.EOF or _peek().kind == T.NL or guard > 64:
							return false
						_next()
						guard += 1
					_next()
					if _peek().kind != T.LP:
						return false
				if _peek().kind == T.LP:
					return _parse_value_parens(vals, depth + 1)
				return true
			T.LB:
				_next()
				return _parse_list(vals, T.RB, depth + 1, false)
			T.LC:
				_next()
				return _parse_list(vals, T.RC, depth + 1, true)
		return false

	func _parse_value_parens(vals: Array[_Tok], depth: int) -> bool:
		_next()   # (
		vals.append(_Tok.new(T.LP, "(", _peek().line))
		var ok: bool = _parse_list(vals, T.RP, depth, true)
		vals.append(_Tok.new(T.RP, ")", _peek().line))
		return ok

	## 쉼표로 나눈 값 목록(사전·Object 인수는 "키: 값"). close 토큰까지 먹는다
	func _parse_list(vals: Array[_Tok], close: int, depth: int, allow_pairs: bool) -> bool:
		while true:
			while _peek().kind == T.NL:
				_next()
			if _peek().kind == close:
				_next()
				return true
			if not _parse_value(vals, depth):
				return false
			while _peek().kind == T.NL:
				_next()
			if allow_pairs and _peek().kind == T.COLON:
				_next()
				if not _parse_value(vals, depth):
					return false
				while _peek().kind == T.NL:
					_next()
			if _peek().kind == T.COMMA:
				_next()
				continue
			while _peek().kind == T.NL:
				_next()
			if _peek().kind == close:
				_next()
				return true
			return false
		return false

	## node 절의 씬 안 경로·깊이(parent 사슬)
	func _resolve_node_paths() -> void:
		for sec: _Section in sections:
			if sec.kind != "node":
				continue
			var nm: String = sec.attr_value("name")
			if not sec.attrs.has("parent"):
				sec.node_path = "."
				sec.depth = 0
				continue
			var parent: String = sec.attr_value("parent")
			if parent == "." or parent == "":
				sec.node_path = nm
				sec.depth = 1
			else:
				sec.node_path = parent + "/" + nm
				sec.depth = parent.split("/", false).size() + 1


# ------------------------------------------------------------------------------------------------
class _Rules:
	extends RefCounted
	var _doc: _Doc
	var _out: Array[SchemaIssue]
	var _nodes: Dictionary = {}
	var _resources: Dictionary = {}
	var _ext_only: Dictionary = {}
	var _track_types: Dictionary = {}
	var _track_props: Dictionary = {}
	var _forbidden_props: Dictionary = {}
	var _sections: Dictionary = {}
	var _header_keys: Dictionary = {}
	var _ap_root_ok: bool = false
	var _ap_root_node_ok: bool = false
	var _sub_types: Dictionary = {}   # sub_resource id → type
	var _ext_types: Dictionary = {}   # ext_resource id → type

	func _init(sr: Dictionary, doc: _Doc, out: Array[SchemaIssue]) -> void:
		_doc = doc
		_out = out
		_nodes = _set_of(sr.get("allowed_node_types", []))
		_resources = _set_of(sr.get("allowed_resource_types", []))
		_ext_only = _set_of(sr.get("external_only_resource_types", []))
		_track_types = _set_of(sr.get("allowed_track_types", []))
		_track_props = _set_of(sr.get("allowed_track_properties", []))
		_forbidden_props = _set_of(sr.get("forbidden_properties", []))
		_sections = _set_of(sr.get("allowed_sections", []))
		_header_keys = _set_of(sr.get("allowed_node_header_keys", []))
		var ap: Variant = sr.get("animation_player", {})
		if typeof(ap) == TYPE_DICTIONARY:
			_ap_root_ok = bool((ap as Dictionary).get("allow_as_scene_root", false))
			_ap_root_node_ok = bool((ap as Dictionary).get("allow_root_node_override", false))

	static func _set_of(v: Variant) -> Dictionary:
		var d: Dictionary = {}
		if typeof(v) == TYPE_ARRAY:
			for item: Variant in (v as Array):
				d[str(item)] = true
		return d

	func _add(code: StringName, line: int, what: String, name: String, node: String, message: String) -> void:
		_out.append(SceneTextScanner._issue(code, line, what, name, node, message))

	func check() -> void:
		for sec: _Section in _doc.sections:
			if sec.kind == "sub_resource":
				_sub_types[sec.attr_value("id")] = sec.attr_value("type")
			elif sec.kind == "ext_resource":
				_ext_types[sec.attr_value("id")] = sec.attr_value("type")
		var gd_resource_type: String = ""
		for sec: _Section in _doc.sections:
			if sec.kind == "gd_resource":
				gd_resource_type = sec.attr_value("type")
		for sec: _Section in _doc.sections:
			_check_section(sec, gd_resource_type)

	func _check_section(sec: _Section, gd_resource_type: String) -> void:
		if sec.kind == "connection":
			_add(&"SECURITY_SCENE_CONNECTION", sec.line, "connection", sec.attr_value("signal"), sec.attr_value("from"),
					"signal connection %s -> %s is not allowed" % [sec.attr_value("signal"), sec.attr_value("method")])
			return
		if not _sections.has(sec.kind):
			_add(&"SECURITY_SCENE_FORBIDDEN_PROPERTY", sec.line, "section", sec.kind, "", "section [%s] is not allowed" % sec.kind)
			return
		match sec.kind:
			"gd_resource":
				var ty: String = sec.attr_value("type")
				if sec.attrs.has("script_class"):
					_add(&"SECURITY_SCENE_HAS_SCRIPT", sec.line, "script_class", sec.attr_value("script_class"), "",
							"resource declares a script class")
				if ty != "" and not _resources.has(ty):
					_type(sec.line, ty, "", "resource")
			"ext_resource":
				var et: String = sec.attr_value("type")
				var ep: String = sec.attr_value("path")
				if et == "Script" or et == "GDScript" or _is_script_path(ep):
					_add(&"SECURITY_SCENE_HAS_SCRIPT", sec.line, "ext_resource", ep, "", "references a script (ext_resource)")
				elif not _resources.has(et) and not _ext_only.has(et):
					_type(sec.line, et, "", "ext_resource")
			"sub_resource":
				var st: String = sec.attr_value("type")
				if st == "GDScript" or st == "Script" or st == "CSharpScript":
					_add(&"SECURITY_SCENE_HAS_SCRIPT", sec.line, "sub_resource", st, "", "references a script (embedded)")
				elif not _resources.has(st):
					_type(sec.line, st, "", "sub_resource")
				_check_props(sec, "", -1, st)
			"resource":
				_check_props(sec, "", -1, gd_resource_type)
			"node":
				_check_node(sec)
			"gd_scene", "editable":
				pass

	func _type(line: int, ty: String, node: String, where: String) -> void:
		_add(&"SECURITY_SCENE_FORBIDDEN_TYPE", line, where, ty, node, "type \"%s\" is not allowed in module scenes" % ty)

	static func _is_script_path(p: String) -> bool:
		var low: String = p.to_lower()
		for ext: String in SceneTextScanner.SCRIPT_EXTS:
			if low.ends_with(ext):
				return true
		return false

	func _check_node(sec: _Section) -> void:
		var node: String = sec.node_path
		for key: String in sec.attrs.keys():
			if not _header_keys.has(key):
				_add(&"SECURITY_SCENE_FORBIDDEN_PROPERTY", sec.line, "node header", key, node,
						"node header key \"%s\" is not allowed" % key)
		var ty: String = sec.attr_value("type")
		if not sec.attrs.has("instance") and not sec.attrs.has("instance_placeholder"):
			if not _nodes.has(ty):
				_type(sec.line, ty, node, "node")
		if ty == "AnimationPlayer" and sec.depth == 0 and not _ap_root_ok:
			_add(&"SECURITY_SCENE_PATH_ESCAPE", sec.line, "animation_player_root", ty, node,
					"an AnimationPlayer scene root targets nodes outside the scene")
		_check_props(sec, node, sec.depth, ty)

	## 속성 줄 — 스크립트 · 식 · 생성자 · NodePath · 트랙
	func _check_props(sec: _Section, node: String, depth: int, owner_type: String) -> void:
		var track_types: Dictionary = {}   # 트랙 번호 → 종류
		for prop: Dictionary in sec.props:
			var key: String = String(prop["key"])
			if key.begins_with("tracks/") and key.ends_with("/type"):
				var vt: Array = prop["toks"]
				if vt.size() == 1 and (vt[0] as _Tok).kind == T.STR:
					track_types[key.get_slice("/", 1)] = (vt[0] as _Tok).text
		for prop: Dictionary in sec.props:
			var key2: String = String(prop["key"])
			var line: int = int(prop["line"])
			var toks: Array = prop["toks"]
			var leaf: String = key2.get_slice("/", key2.get_slice_count("/") - 1)
			if key2 == "script" or leaf == "script":
				_add(&"SECURITY_SCENE_HAS_SCRIPT", line, "script property", key2, node, "references a script (script = )")
				continue
			if _forbidden_props.has(leaf) and not _empty_value(toks):
				_add(&"SECURITY_SCENE_EXPRESSION", line, "expression", leaf, node, "property \"%s\" holds an expression" % leaf)
			if owner_type == "AnimationPlayer" and key2 == "root_node" and not _ap_root_node_ok:
				_add(&"SECURITY_SCENE_PATH_ESCAPE", line, "root_node", key2, node, "AnimationPlayer root_node must stay default")
				continue
			if owner_type == "BoneAttachment3D" and (key2 == "use_external_skeleton" or key2 == "external_skeleton"):
				_add(&"SECURITY_SCENE_FORBIDDEN_PROPERTY", line, "property", key2, node, "\"%s\" must stay default" % key2)
				continue
			if key2.begins_with("tracks/"):
				var idx: String = key2.get_slice("/", 1)
				var field: String = key2.substr(("tracks/" + idx + "/").length())
				if field == "type":
					var tt: String = String(track_types.get(idx, ""))
					if tt == "method":
						_add(&"SECURITY_SCENE_METHOD_TRACK", line, "track", tt, node, "animation has a method track")
					elif not _track_types.has(tt):
						_add(&"SECURITY_SCENE_FORBIDDEN_PROPERTY", line, "track type", tt, node, "track type \"%s\" is not allowed" % tt)
					continue
				if field == "path":
					_check_track_path(toks, line, node, String(track_types.get(idx, "")))
					continue
			_check_value_tokens(toks, line, node, depth)

	static func _empty_value(toks: Array) -> bool:
		if toks.is_empty():
			return true
		if toks.size() == 1 and (toks[0] as _Tok).kind == T.STR and (toks[0] as _Tok).text.is_empty():
			return true
		if toks.size() == 1 and (toks[0] as _Tok).kind == T.WORD and (toks[0] as _Tok).text == "null":
			return true
		# NodePath("")
		if toks.size() == 4 and (toks[0] as _Tok).text == "NodePath" and (toks[2] as _Tok).kind == T.STR \
				and (toks[2] as _Tok).text.is_empty():
			return true
		return false

	## 값 안 생성자 허용 목록 + NodePath 경로 규칙(노드 속성 = 그 노드 기준, 리소스 속성 = 기준 모름 → .. 금지)
	func _check_value_tokens(toks: Array, line: int, node: String, depth: int) -> void:
		for k: int in range(toks.size()):
			var t: _Tok = toks[k]
			if t.kind == T.STR and t.prefix == "^":
				_check_node_path(t.text, line, node, depth, false)
				continue
			if t.kind != T.WORD:
				continue
			var is_call: bool = k + 1 < toks.size() and (toks[k + 1] as _Tok).kind == T.LP
			if not is_call:
				continue
			var ctor: String = t.text
			if ctor == "Resource":
				var target: String = _first_string(toks, k + 1)
				if _is_script_path(target):
					_add(&"SECURITY_SCENE_HAS_SCRIPT", line, "value Resource()", target, node, "references a script (Resource())")
				else:
					_type(line, "Resource()", node, "value")
				continue
			if not SceneTextScanner.VALUE_CONSTRUCTORS.has(ctor):
				_type(line, ctor + "()", node, "value")
				continue
			if ctor == "NodePath":
				_check_node_path(_first_string(toks, k + 1), line, node, depth, false)

	static func _first_string(toks: Array, from: int) -> String:
		for k: int in range(from, toks.size()):
			var t: _Tok = toks[k]
			if t.kind == T.STR:
				return t.text
			if t.kind == T.RP:
				break
		return ""

	## 경로 규칙(§3.6.2a): / 시작 거부 · .. 를 풀어 루트 위로 가면 거부 · %이름 허용. depth < 0 = 기준 모름(.. 금지)
	func _check_node_path(p: String, line: int, node: String, depth: int, is_track: bool) -> void:
		if p.is_empty():
			return
		var node_part: String = p.get_slice(":", 0)
		if node_part.begins_with("/"):
			_add(&"SECURITY_SCENE_PATH_ESCAPE", line, "node path", p, node, "node path \"%s\" leaves the scene" % p)
			return
		if node_part.begins_with("%"):
			return
		var level: int = depth
		for seg: String in node_part.split("/", false):
			if seg == "..":
				if is_track or depth < 0:
					_add(&"SECURITY_SCENE_PATH_ESCAPE", line, "node path", p, node, "node path \"%s\" leaves the scene" % p)
					return
				level -= 1
				if level < 0:
					_add(&"SECURITY_SCENE_PATH_ESCAPE", line, "node path", p, node, "node path \"%s\" leaves the scene" % p)
					return
			elif seg != ".":
				level += 1

	## 트랙 경로: 경로 규칙(.. 금지) + 값·베지어 트랙의 속성 허용 목록
	func _check_track_path(toks: Array, line: int, node: String, track_type: String) -> void:
		var p: String = _first_string(toks, 0)
		_check_node_path(p, line, node, -1, true)
		if track_type != "value" and track_type != "bezier":
			return
		var parts: PackedStringArray = p.split(":")
		if parts.size() < 2:
			_add(&"SECURITY_SCENE_FORBIDDEN_PROPERTY", line, "track property", p, node, "value track without a property")
			return
		var prop: String = parts[parts.size() - 1]
		if not _track_props.has(prop):
			_add(&"SECURITY_SCENE_FORBIDDEN_PROPERTY", line, "track property", prop, node,
					"track property \"%s\" is not allowed" % prop)
