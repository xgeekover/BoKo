extends RefCounted
## 계층 검사기 본체 (ARCHITECTURE v0.7 §2.4 — R-1~R-19, 알고리즘 1~11 · v0.9.10 R-14 ② `forbidden_calls_from` 규칙 칸). `class_name` 없음(자립 — G-5).
## 진입점: tools/development/layer_check.gd(CLI, extends SceneTree) · tests/unit/tools/test_layer_rules.gd(LC-T, 같은 프로세스).
## run(root, rules_path) → {violations: Array[Dictionary], lines: PackedStringArray, errors: PackedStringArray,
##                         files: int, result: "PASS"|"FAIL", marker: String}
##
## root = 검사할 트리. "res://"(본 프로젝트) 또는 고정 견본 폴더(예: "res://tests/fixtures/layer_check/lc_t01/").
##   root 안의 파일은 가상 경로 "res://<root 기준 상대 경로>"로 판정한다(견본이 프로젝트 배치를 흉내 낸다).
## 판정 재료(알고리즘 4, v0.7): root == "res://"(엔진이 아는 프로젝트)이면 `.tscn`/`.tres` 의존을
##   ResourceLoader.get_dependencies()와 ResourceUID 엔진 표로 얻고, 견본 루트(엔진이 모르는 `.gdignore` 폴더)에서는
##   같은 결과를 텍스트로 흉내 낸다(키는 소문자 uid·path, 따옴표 값, 같은 키 둘이면 뒤 값, 여러 줄 태그, 상대 path 정규화).
## 한계(ARCHITECTURE §2.4 "한계"): 조립 문자열 경로·Variant 동적 호출은 정적으로 못 잡는다 → R-11·리뷰.

const SOURCE_EXTS: Array[String] = ["gd", "tscn", "tres"]
const NATIVE_EXTS: Array[String] = ["cs", "gdextension", "dll", "so", "dylib", "a", "lib", "framework", "xcframework"]
const SCRIPT_EXTS: Array[String] = ["gd", "gdc", "cs"]
const DECL_KEYWORDS: Array[String] = ["func", "var", "const", "signal", "class", "class_name", "enum"]
const LOADER_FUNCS: Array[String] = ["load", "preload"]
const R19_RULE: String = "R-19"

var _rules: Dictionary = {}
var _root: String = "res://"
var _engine_mode: bool = true
var _layers: Array[Dictionary] = []
var _allow: Dictionary = {}
var _core_layers: Array = []
var _pres_layers: Array = []
var _allowed_exact: Dictionary = {}      # layer → {name: true}
var _allowed_wild: Dictionary = {}       # layer → Array[[prefix, suffix]]
var _engine_names: Dictionary = {}
var _global_funcs: Dictionary = {}
var _classes: Dictionary = {}            # class_name → Array[vpath]
var _class_of: Dictionary = {}           # vpath → class_name
var _autoloads: Dictionary = {}          # name → vpath
var _uid_files: Dictionary = {}          # int id → Array[vpath]
var _uid_declared_by: Dictionary = {}    # vpath → int id
var _module_ids: Dictionary = {}         # module_id → true
var _declared_scripts: Dictionary = {}   # vpath → true
var _module_scene_deps: Dictionary = {}  # res:// path → true
var _exceptions: Array[Dictionary] = []
var _module_script_allowed: Dictionary = {}
var _tok_cache: Dictionary = {}          # vpath → tokens
var _extends_cache: Dictionary = {}
var _all_files: PackedStringArray = PackedStringArray()      # 표 범위(가상 경로)
var _checked: PackedStringArray = PackedStringArray()        # 검사 범위(가상 경로)
var _violations: Array[Dictionary] = []
var _seen: Dictionary = {}
var _errors: PackedStringArray = PackedStringArray()


# =====================================================================================
# 진입
# =====================================================================================
func run(root: String, rules_path: String) -> Dictionary:
	_root = root if root.ends_with("/") else root + "/"
	_engine_mode = _root == "res://"
	if not _load_rules(rules_path):
		return _finish()
	_collect_files()
	_build_tables()
	for vp: String in _checked:
		var ext: String = vp.get_extension().to_lower()
		if ext == "gd":
			_check_gd(vp)
		elif ext == "tscn" or ext == "tres":
			_check_scene(vp)
	_check_natives()
	_check_class_names()
	_check_uid_duplicates()
	return _finish()


func _finish() -> Dictionary:
	_violations.sort_custom(_violation_less)
	var lines := PackedStringArray()
	for v: Dictionary in _violations:
		lines.append("LAYER_VIOLATION %s:%d %s->%s %s %s" % [v["file"], v["line"], v["from"], v["to"], v["rule"], v["symbol"]])
	var files_n: int = 0
	for vp: String in _checked:
		if SOURCE_EXTS.has(vp.get_extension().to_lower()):
			files_n += 1
	var ok: bool = _violations.is_empty() and _errors.is_empty()
	var res: String = "PASS" if ok else "FAIL"
	return {
		"violations": _violations, "lines": lines, "errors": _errors, "files": files_n, "result": res,
		"marker": "LAYER_CHECK RESULT: %s violations=%d files=%d" % [res, _violations.size(), files_n],
	}


static func _violation_less(a: Dictionary, b: Dictionary) -> bool:
	if a["file"] != b["file"]:
		return String(a["file"]) < String(b["file"])
	if a["line"] != b["line"]:
		return int(a["line"]) < int(b["line"])
	if a["rule"] != b["rule"]:
		return String(a["rule"]) < String(b["rule"])
	return String(a["symbol"]) < String(b["symbol"])


# =====================================================================================
# 규칙 파일
# =====================================================================================
func _load_rules(rules_path: String) -> bool:
	if not FileAccess.file_exists(rules_path):
		_errors.append("rules-not-found " + rules_path)
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(rules_path))
	if typeof(parsed) != TYPE_DICTIONARY:
		_errors.append("rules-not-json " + rules_path)
		return false
	_rules = parsed
	for l: Variant in _rules.get("layers", []):
		var d: Dictionary = l
		_layers.append({"name": String(d.get("name", "")), "prefix": String(d.get("prefix", ""))})
	_allow = _rules.get("allow", {})
	_core_layers = _rules.get("core_layers", ["domain", "application", "infrastructure"])
	_pres_layers = _rules.get("presentation_layers", ["presentation", "composition", "module_hooks"])
	var ag: Dictionary = _rules.get("allowed_globals", {})
	for layer: String in ag.keys():
		_allowed_exact[layer] = {}
		_allowed_wild[layer] = []
	for layer: String in ag.keys():
		_add_allowed(layer, ag[layer], ag, 0)
	for cname: String in ClassDB.get_class_list():
		_engine_names[cname] = true
	for sname: String in Engine.get_singleton_list():
		_engine_names[sname] = true
	var gpath: String = String(_rules.get("gdscript_global_functions", ""))
	if gpath != "":
		var g: Variant = JSON.parse_string(FileAccess.get_file_as_string(gpath)) if FileAccess.file_exists(gpath) else null
		if typeof(g) != TYPE_DICTIONARY:
			_errors.append("globals-not-found " + gpath)
		else:
			var gd: Dictionary = g
			for key: String in ["global_scope_functions", "gdscript_functions"]:
				for fname: Variant in gd.get(key, []):
					_global_funcs[String(fname)] = true
	for e: Variant in _rules.get("exceptions", []):
		var ex: Dictionary = e if typeof(e) == TYPE_DICTIONARY else {}
		var ok: bool = true
		for k: String in ["file", "symbol", "rule", "reason", "approved_by"]:
			if typeof(ex.get(k, null)) != TYPE_STRING or String(ex.get(k, "")).strip_edges() == "":
				ok = false
		if ok:
			_exceptions.append(ex)
		else:
			_errors.append("exception-invalid %s %s %s (file·symbol·rule·reason·approved_by 모두 필요)" % [
				ex.get("file", "?"), ex.get("symbol", "?"), ex.get("rule", "?")])
	return true


func _add_allowed(layer: String, items: Variant, all: Dictionary, depth: int) -> void:
	if depth > 4:
		return
	for it: Variant in items:
		var s: String = String(it)
		if s.begins_with("@"):
			var other: String = s.substr(1)
			if all.has(other):
				_add_allowed(layer, all[other], all, depth + 1)
		elif s.contains("*"):
			var star: int = s.find("*")
			(_allowed_wild[layer] as Array).append([s.substr(0, star), s.substr(star + 1)])
		else:
			(_allowed_exact[layer] as Dictionary)[s] = true


func _is_allowed_global(layer: String, name: String) -> bool:
	if not _allowed_exact.has(layer):
		return true
	if (_allowed_exact[layer] as Dictionary).has(name):
		return true
	for pair: Array in _allowed_wild[layer]:
		if name.begins_with(String(pair[0])) and name.ends_with(String(pair[1])) \
				and name.length() >= String(pair[0]).length() + String(pair[1]).length():
			return true
	return false


# =====================================================================================
# 파일 모으기 (알고리즘 1)
# =====================================================================================
func _real(vp: String) -> String:
	return _root + vp.substr(6)


func _collect_files() -> void:
	_walk(_root, "")
	_all_files.sort()
	var excl: Array = _rules.get("exclude", [])
	for vp: String in _all_files:
		var skip: bool = false
		for p: Variant in excl:
			if vp.begins_with(String(p)):
				skip = true
				break
		if not skip:
			_checked.append(vp)


func _walk(real_dir: String, rel: String) -> void:
	for f: String in DirAccess.get_files_at(real_dir):
		_all_files.append("res://" + rel + f)
	for d: String in DirAccess.get_directories_at(real_dir):
		if d.begins_with("."):
			continue
		var sub: String = real_dir.path_join(d)
		if FileAccess.file_exists(sub.path_join(".gdignore")):
			continue   # 엔진이 가져오지 않는 폴더 — 프로젝트 일부가 아니다(docs/·build/·자기 검증 견본)
		_walk(sub + "/", rel + d + "/")


func _layer_of(vp: String) -> String:
	var best: String = ""
	var best_len: int = -1
	for l: Dictionary in _layers:
		var p: String = l["prefix"]
		if _prefix_match(p, vp) and p.length() > best_len:
			best = l["name"]
			best_len = p.length()
	return best


static func _prefix_match(prefix: String, vp: String) -> bool:
	if not prefix.contains("*"):
		return vp.begins_with(prefix)
	var ps: PackedStringArray = prefix.split("/")
	var vs: PackedStringArray = vp.split("/")
	var n: int = ps.size()
	if ps[n - 1] == "":
		n -= 1
	if vs.size() <= n:
		return false
	for i: int in range(n):
		if ps[i] == "*":
			if vs[i] == "":
				return false
		elif ps[i] != vs[i]:
			return false
	return true


static func _module_of(vp: String) -> String:
	if not vp.begins_with("res://modules/"):
		return ""
	var rest: String = vp.substr(14)
	var slash: int = rest.find("/")
	return rest.substr(0, slash) if slash > 0 else ""


func _is_core(layer: String) -> bool:
	return _core_layers.has(layer)


func _is_pres(layer: String) -> bool:
	return _pres_layers.has(layer)


# =====================================================================================
# 표 만들기 (알고리즘 2)
# =====================================================================================
func _build_tables() -> void:
	for vp: String in _all_files:
		var ext: String = vp.get_extension().to_lower()
		if ext == "gd":
			var cn: String = _read_class_name(vp)
			if cn != "":
				_class_of[vp] = cn
				if not _classes.has(cn):
					_classes[cn] = []
				(_classes[cn] as Array).append(vp)
		elif ext == "uid":
			_add_uid(_read_text(vp).strip_edges(), vp.get_basename())
		elif ext == "tscn" or ext == "tres":
			_add_uid(_header_uid(vp), vp)
		elif ext == "import":
			_add_uid(_import_uid(vp), vp.get_basename())
	_read_autoloads()
	_read_manifests()
	_read_asset_keys()
	_read_module_script_rules()


func _read_text(vp: String) -> String:
	var real: String = _real(vp)
	if not FileAccess.file_exists(real):
		return ""
	return FileAccess.get_file_as_string(real)


func _read_class_name(vp: String) -> String:
	for raw: String in _read_text(vp).split("\n"):
		var line: String = raw.strip_edges()
		if line.begins_with("@abstract"):
			line = line.substr(9).strip_edges()
		if line.begins_with("class_name"):
			var rest: String = line.substr(10).strip_edges()
			var name: String = ""
			for i: int in range(rest.length()):
				var c: int = rest.unicode_at(i)
				if _is_ident_char(c):
					name += rest.substr(i, 1)
				else:
					break
			return name
		if line.begins_with("func ") or line.begins_with("class "):
			return ""
	return ""


func _header_uid(vp: String) -> String:
	var text: String = _read_text(vp)
	var end: int = text.find("]")
	if end < 0 or not (text.begins_with("[gd_scene") or text.begins_with("[gd_resource")):
		return ""
	return _attr_last(text.substr(0, end + 1), "uid")


func _import_uid(vp: String) -> String:
	for raw: String in _read_text(vp).split("\n"):
		var line: String = raw.strip_edges()
		if line.begins_with("uid="):
			return line.substr(4).strip_edges().trim_prefix("\"").trim_suffix("\"")
	return ""


func _add_uid(text: String, target_vp: String) -> void:
	if not text.begins_with("uid://"):
		return
	var rid: int = ResourceUID.text_to_id(text)
	if rid == ResourceUID.INVALID_ID:
		return
	if not _uid_files.has(rid):
		_uid_files[rid] = []
	if not (_uid_files[rid] as Array).has(target_vp):
		(_uid_files[rid] as Array).append(target_vp)
	_uid_declared_by[target_vp] = rid


func _read_autoloads() -> void:
	var in_section: bool = false
	for raw: String in _read_text("res://project.godot").split("\n"):
		var line: String = raw.strip_edges()
		if line.begins_with("["):
			in_section = line == "[autoload]"
			continue
		if in_section and line.contains("="):
			var eq: int = line.find("=")
			var name: String = line.substr(0, eq).strip_edges()
			var val: String = line.substr(eq + 1).strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("*")
			_autoloads[name] = val


func _read_manifests() -> void:
	for vp: String in _all_files:
		if not vp.begins_with("res://modules/") or vp.get_file() != "manifest.json":
			continue
		var mod_dir: String = _module_of(vp)
		if vp != "res://modules/" + mod_dir + "/manifest.json":
			continue
		var parsed: Variant = JSON.parse_string(_read_text(vp))
		var mid: String = mod_dir
		if typeof(parsed) == TYPE_DICTIONARY:
			var d: Dictionary = parsed
			if typeof(d.get("module_id", null)) == TYPE_STRING:
				mid = d["module_id"]
			for s: Variant in d.get("scripts", []):
				if typeof(s) == TYPE_DICTIONARY and typeof((s as Dictionary).get("path", null)) == TYPE_STRING:
					_declared_scripts[_normalize("res://modules/" + mod_dir + "/" + String((s as Dictionary)["path"]))] = true
		_module_ids[mid] = true


func _read_asset_keys() -> void:
	var vp: String = String(_rules.get("asset_keys", "res://core/data/assets/asset_keys.json"))
	var parsed: Variant = JSON.parse_string(_read_text(vp)) if _read_text(vp) != "" else null
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	for k: Variant in (parsed as Dictionary).get("keys", []):
		if typeof(k) == TYPE_DICTIONARY and (k as Dictionary).get("module_scene_dependency", false) == true:
			_module_scene_deps[String((k as Dictionary).get("source", ""))] = true


func _read_module_script_rules() -> void:
	var has_module_scripts: bool = false
	for vp: String in _checked:
		if _layer_of(vp) == "module_scripts" and vp.get_extension() == "gd":
			has_module_scripts = true
			break
	if not has_module_scripts:
		return
	var vp_rules: String = String(_rules.get("module_script_rules", ""))
	var parsed: Variant = JSON.parse_string(_read_text(vp_rules)) if _read_text(vp_rules) != "" else null
	if typeof(parsed) != TYPE_DICTIONARY:
		_errors.append("module-script-rules-missing " + vp_rules)
		return
	for name: Variant in (parsed as Dictionary).get("allowed_identifiers", []):
		_module_script_allowed[String(name)] = true


# =====================================================================================
# 경로 풀기 (R-1)
# =====================================================================================
## → {"kind": "res"|"uid"|"rel"|"other", "vp": 가상 경로 또는 "", "err": ""|"outside"|"unresolved"}
func _resolve_literal(literal: String, from_vp: String, written_path: String = "") -> Dictionary:
	if literal.begins_with("uid://"):
		var target: String = _resolve_uid(literal, written_path)
		return {"kind": "uid", "vp": target, "err": "" if target != "" else "unresolved"}
	if literal.begins_with("res://"):
		var n: String = _normalize(literal)
		return {"kind": "res", "vp": n, "err": "" if n != "" else "outside"}
	if literal.contains("://"):
		return {"kind": "other", "vp": "", "err": ""}
	var joined: String = _normalize(from_vp.get_base_dir() + "/" + literal)
	return {"kind": "rel", "vp": joined, "err": "" if joined != "" else "outside"}


## "res://a/../b" 정규화. res:// 밖으로 나가면 "".
static func _normalize(path: String) -> String:
	if not path.begins_with("res://"):
		return ""
	var out: Array[String] = []
	for seg: String in path.substr(6).split("/"):
		if seg == "" or seg == ".":
			continue
		if seg == "..":
			if out.is_empty():
				return ""
			out.pop_back()
		else:
			out.append(seg)
	return "res://" + "/".join(out)


func _resolve_uid(text: String, written_path: String) -> String:
	var rid: int = ResourceUID.text_to_id(text)
	if rid == ResourceUID.INVALID_ID:
		return ""
	if _engine_mode and ResourceUID.has_id(rid):
		return ResourceUID.get_id_path(rid)
	if not _uid_files.has(rid):
		return ""
	var cands: Array = _uid_files[rid]
	if written_path != "" and cands.has(written_path):
		return written_path
	return String(cands[0])


# =====================================================================================
# 위반 기록
# =====================================================================================
func _add(vp: String, line: int, to: String, rule: String, symbol: String) -> void:
	if _excepted(vp, symbol, rule):
		return
	var key: String = "%s|%d|%s|%s" % [vp, line, rule, symbol]
	if _seen.has(key):
		return
	_seen[key] = true
	var from: String = _layer_of(vp)
	_violations.append({"file": vp, "line": line, "from": from if from != "" else "none", "to": to if to != "" else "-",
		"rule": rule, "symbol": symbol})


func _excepted(vp: String, symbol: String, rule: String) -> bool:
	for ex: Dictionary in _exceptions:
		if String(ex["file"]) != vp or String(ex["rule"]) != rule:
			continue
		if String(ex["symbol"]) == symbol or (rule == "R-11" and String(ex["symbol"]) == "load"):
			return true
	return false


func _allowed(from_layer: String, to_layer: String, from_vp: String, to_vp: String) -> bool:
	if from_layer == "" or to_layer == "":
		return true
	var allow: Array = _allow.get(from_layer, [from_layer])
	if allow.has("*") or allow.has(to_layer):
		return true
	if allow.has("module_scripts:same_module") and to_layer == "module_scripts" and _module_of(from_vp) == _module_of(to_vp):
		return true
	return false


## R-1·R-2 공통: 참조 대상 파일의 계층을 allow 표와 비교.
func _check_target(vp: String, line: int, target_vp: String, rule: String, symbol: String) -> void:
	var from_layer: String = _layer_of(vp)
	var to_layer: String = _layer_of(target_vp)
	if not _allowed(from_layer, to_layer, vp, target_vp):
		_add(vp, line, to_layer, rule, symbol)


# =====================================================================================
# GDScript 토큰 (주석 제거, 문자열은 값으로 보존)
# =====================================================================================
static func _is_ident_start(c: int) -> bool:
	return (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95


static func _is_ident_char(c: int) -> bool:
	return _is_ident_start(c) or (c >= 48 and c <= 57)


static func _is_quote(c: int) -> bool:
	return c == 34 or c == 39


func _tokens(vp: String) -> Array:
	if _tok_cache.has(vp):
		return _tok_cache[vp]
	var toks: Array = tokenize(_read_text(vp))
	_tok_cache[vp] = toks
	return toks


## 토큰: {"t": "id"|"str"|"num"|"op"|"ann", "v": String, "line": int, "pre": 문자열 접두("&"·"^"·"r"·"")}
static func tokenize(src: String) -> Array:
	var toks: Array = []
	var i: int = 0
	var n: int = src.length()
	var line: int = 1
	while i < n:
		var c: int = src.unicode_at(i)
		if c == 10:
			line += 1
			i += 1
			continue
		if c == 32 or c == 9 or c == 13 or c == 92:
			i += 1
			continue
		if c == 35:
			while i < n and src.unicode_at(i) != 10:
				i += 1
			continue
		var pre: String = ""
		if (c == 38 or c == 94 or c == 114) and i + 1 < n and _is_quote(src.unicode_at(i + 1)):
			pre = src.substr(i, 1)
			i += 1
			c = src.unicode_at(i)
		if _is_quote(c):
			var q: int = c
			var triple: bool = i + 2 < n and src.unicode_at(i + 1) == q and src.unicode_at(i + 2) == q
			var start_line: int = line
			var j: int = i + (3 if triple else 1)
			var buf: String = ""
			while j < n:
				var d: int = src.unicode_at(j)
				if d == 92 and pre != "r" and j + 1 < n:
					if src.unicode_at(j + 1) == 10:
						line += 1
					buf += src.substr(j + 1, 1)
					j += 2
					continue
				if triple:
					if d == q and j + 2 < n and src.unicode_at(j + 1) == q and src.unicode_at(j + 2) == q:
						j += 3
						break
				elif d == q:
					j += 1
					break
				elif d == 10:
					break
				if d == 10:
					line += 1
				buf += src.substr(j, 1)
				j += 1
			toks.append({"t": "str", "v": buf, "line": start_line, "pre": pre})
			i = j
			continue
		if _is_ident_start(c):
			var k: int = i + 1
			while k < n and _is_ident_char(src.unicode_at(k)):
				k += 1
			toks.append({"t": "id", "v": src.substr(i, k - i), "line": line, "pre": ""})
			i = k
			continue
		if c >= 48 and c <= 57:
			var k2: int = i + 1
			while k2 < n and (_is_ident_char(src.unicode_at(k2)) or src.unicode_at(k2) == 46):
				k2 += 1
			toks.append({"t": "num", "v": src.substr(i, k2 - i), "line": line, "pre": ""})
			i = k2
			continue
		if c == 64 and i + 1 < n and _is_ident_start(src.unicode_at(i + 1)):
			var k3: int = i + 1
			while k3 < n and _is_ident_char(src.unicode_at(k3)):
				k3 += 1
			toks.append({"t": "ann", "v": src.substr(i + 1, k3 - i - 1), "line": line, "pre": ""})
			i = k3
			continue
		var two: String = src.substr(i, 2)
		if two in ["==", "!=", "<=", ">=", "->", "**", "<<", ">>", "&&", "||", ":=", "+=", "-=", "*=", "/=", "%=", "&=", "|=", "^="]:
			toks.append({"t": "op", "v": two, "line": line, "pre": ""})
			i += 2
			continue
		toks.append({"t": "op", "v": src.substr(i, 1), "line": line, "pre": ""})
		i += 1
	return toks


static func _tv(toks: Array, i: int) -> String:
	if i < 0 or i >= toks.size():
		return ""
	return String((toks[i] as Dictionary)["v"])


static func _tt(toks: Array, i: int) -> String:
	if i < 0 or i >= toks.size():
		return ""
	return String((toks[i] as Dictionary)["t"])


## 줄마다 공백 없는 코드(문자열 = "S") — 호출 사슬 패턴(get_tree().root 등) 찾기용.
static func compact_lines(toks: Array) -> Dictionary:
	var out: Dictionary = {}
	for t: Dictionary in toks:
		var ln: int = t["line"]
		var piece: String = String(t["v"])
		if t["t"] == "str":
			piece = String(t["pre"]) + "\"S\""
		elif t["t"] == "ann":
			piece = "@" + piece
		var cur: String = String(out.get(ln, ""))
		# 낱말 두 개가 붙지 않게(예: "if get_tree()" → "if get_tree()"), 그 밖 공백은 없앤다
		if cur != "" and (t["t"] == "id" or t["t"] == "num") and _is_ident_char(cur.unicode_at(cur.length() - 1)):
			cur += " "
		out[ln] = cur + piece
	return out


## 패턴(공백 제거)이 나오는가 — 앞 글자가 식별자 글자가 아니고, 식별자로 끝나면 뒤 글자도 식별자 글자가 아니다.
## '='로 끝나는 패턴(대입)은 뒤 글자가 '='면(비교) 맞지 않는다.
static func pattern_hits(code: String, pattern: String) -> bool:
	var p: String = pattern.replace(" ", "")
	var from: int = 0
	while true:
		var at: int = code.find(p, from)
		if at < 0:
			return false
		from = at + 1
		if at > 0 and _is_ident_char(code.unicode_at(at - 1)):
			continue
		var end: int = at + p.length()
		var last: int = p.unicode_at(p.length() - 1)
		if end < code.length():
			var nx: int = code.unicode_at(end)
			if _is_ident_char(last) and _is_ident_char(nx):
				continue
			if last == 61 and nx == 61:
				continue
		return true
	return false


# =====================================================================================
# .gd 검사 (알고리즘 3·5~9)
# =====================================================================================
func _check_gd(vp: String) -> void:
	var layer: String = _layer_of(vp)
	var toks: Array = _tokens(vp)
	var lines: Dictionary = compact_lines(toks)
	var is_tests: bool = layer == "tests"
	var is_core: bool = _is_core(layer)
	var is_pres: bool = _is_pres(layer)
	var entry_extends: String = _extends_of(vp).get("v", "")
	var scene_tree_entry: bool = layer == "tools" and entry_extends == "SceneTree"
	# --- R-9 모듈 .gd 위치·선언 ---
	if vp.begins_with("res://modules/"):
		if layer != "module_scripts":
			_add(vp, 1, "", "R-9", "gd-outside-scripts")
		elif not _declared_scripts.has(vp):
			_add(vp, 1, "", "R-9", "undeclared-script")
	# --- R-5 Node 상속 (domain·application·infrastructure) ---
	if is_core and _is_node_family(vp, 0):
		_add(vp, _first_line_of(toks, "extends"), "", "R-5", "extends " + entry_extends)
	var fbp: Dictionary = _forbidden_by_path_for(vp)
	# R-18(트리 일시정지 쓰기는 main.gd 하나 — C-4 토큰 판정): forbidden_outside["res://presentation/app/main.gd"]
	var pause_spec: Dictionary = (_rules.get("forbidden_outside", {}) as Dictionary).get("res://presentation/app/main.gd", {})
	var check_pause: bool = not is_tests and vp != "res://presentation/app/main.gd" and not pause_spec.is_empty()
	for i: int in range(toks.size()):
		var t: Dictionary = toks[i]
		var tt: String = t["t"]
		var v: String = t["v"]
		var ln: int = t["line"]
		var prev: String = _tv(toks, i - 1)
		var after_dot: bool = prev == "." and _tt(toks, i - 1) == "op"
		var declared: bool = DECL_KEYWORDS.has(prev) and _tt(toks, i - 1) == "id"
		if tt == "ann":
			if v == "tool" and is_core:
				_add(vp, ln, "", "R-6", "@tool")
			continue
		if tt == "str":
			if not is_tests and not vp.begins_with("res://presentation/app/"):
				for sp: Variant in _string_prefixes_root():
					if v.begins_with(String(sp)):
						_add(vp, ln, "", "R-3", "\"" + v + "\"")
			if (is_core or is_pres) and _module_ids.has(v) and (String(t["pre"]) == "" or String(t["pre"]) == "&"):
				_add(vp, ln, "", "R-8", "\"" + v + "\"")
			# --- R-19(·R-14 ②) 금지 메서드 이름을 문자열·&"…"로(call·callv·Callable(…, "…") 등 — C-4: 받는 쪽 식과 무관, 이름 기준) ---
			var call_rule_s: String = _forbidden_call_rule(vp, v)
			if call_rule_s != "":
				_add(vp, ln, "", call_rule_s, v)
			# --- R-18 이름(문자열)으로 쓰는 트리 일시정지(C-4) ---
			if check_pause:
				var r18s: String = _r18_string_hit(toks, i, pause_spec)
				if r18s != "":
					_add(vp, ln, "", "R-18", r18s)
			continue
		if tt != "id":
			continue
		# --- R-1 경로 리터럴: preload/load("…") · extends "…" · ResourceLoader.*("…") ---
		var call_path_idx: int = -1
		var call_name: String = ""
		if LOADER_FUNCS.has(v) and not after_dot and _tv(toks, i + 1) == "(":
			call_path_idx = i + 2
			call_name = v
		elif v == "ResourceLoader" and not after_dot and _tv(toks, i + 1) == "." and _tv(toks, i + 3) == "(":
			call_path_idx = i + 4
			call_name = "ResourceLoader." + _tv(toks, i + 2)
		elif v == "extends" and _tt(toks, i + 1) == "str":
			_check_path_literal(vp, ln, _tv(toks, i + 1), layer)
		if call_path_idx >= 0:
			if _tt(toks, call_path_idx) == "str" and _tv(toks, call_path_idx + 1) in [")", ","]:
				_check_path_literal(vp, ln, _tv(toks, call_path_idx), layer)
			elif is_core:
				_add(vp, ln, "", "R-11", call_name)   # 문자열 리터럴이 아닌 첫 인수(조립 경로·변수)
		# --- R-13 static var (core) ---
		if v == "static" and is_core and _tv(toks, i + 1) == "var":
			_add(vp, ln, "", "R-13", "static var")
		# --- R-2 클래스 이름 참조 ---
		if _classes.has(v) and not after_dot and not declared:
			var targets: Array = _classes[v]
			_check_target(vp, ln, String(targets[0]), "R-2", v)
		# --- R-3 Autoload 이름 (presentation 밖) ---
		if _autoloads.has(v) and not after_dot and not declared and not is_tests and not is_pres:
			_add(vp, ln, "presentation", "R-3", v)
		# --- R-4 domain·application 전역 허용 목록 ---
		if (layer == "domain" or layer == "application") and not after_dot and not declared:
			var cand: bool = _engine_names.has(v) or (_global_funcs.has(v) and _tv(toks, i + 1) == "(")
			if cand and not _is_allowed_global(layer, v) and not _classes.has(v):
				_add(vp, ln, "", "R-4", v)
		# --- R-9 module_scripts 허용 식별자(정본 §5.12.3 — P4에서 S-4 문법까지 완성) ---
		if layer == "module_scripts" and not after_dot and not declared:
			var cand2: bool = _engine_names.has(v) or (_global_funcs.has(v) and _tv(toks, i + 1) == "(")
			if cand2 and not _module_script_allowed.has(v):
				_add(vp, ln, "", "R-9", "forbidden-identifier:" + v)
		# --- 경로별 금지(R-14·R-15·R-16 change_scene_*) ---
		if not declared and fbp.has(v):
			_add(vp, ln, "", String(fbp[v]), v)
		# --- R-15 JSON.to_native(…, true) ---
		if v == "JSON" and _tv(toks, i + 1) == "." and _tv(toks, i + 2) == "to_native" and _tv(toks, i + 3) == "(" \
				and _r15_path(vp) and _second_arg_is_true(toks, i + 3):
			_add(vp, ln, "", "R-15", "JSON.to_native(…, true)")
		# --- R-12 네트워크·외부 실행 / R-16 OS.·DisplayServer. ---
		if not is_tests and not after_dot:
			var dotted: String = ""
			if _tv(toks, i + 1) == "." and _tt(toks, i + 2) == "id":
				dotted = v + "." + _tv(toks, i + 2)
			var r12: Array = _rules.get("r12_forbidden", [])
			if r12.has(v) or (dotted != "" and r12.has(dotted)):
				_add(vp, ln, "", "R-12", dotted if r12.has(dotted) else v)
			elif dotted != "" and _r16_hit(dotted) and not _r16_allowed(vp, layer, dotted, scene_tree_entry):
				_add(vp, ln, "", "R-16", dotted)
		# --- R-19 presentation 흐름·저장 쓰기 · R-14 ② 편집기·HUD의 월드 포트 받기(C6-7) — 호출 `.m(`과 저장한 참조 `.m`(괄호 없음) 모두(C-4) ---
		if after_dot:
			var call_rule: String = _forbidden_call_rule(vp, v)
			if call_rule != "":
				_add(vp, ln, "", call_rule, v)
		# --- R-18 트리 일시정지 쓰기(C-4 — main.gd 밖): `<아무 식>.paused =` · set_pause(호출·참조·맨 이름) ---
		if check_pause:
			if after_dot and (pause_spec.get("property_writes", []) as Array).has(v) and _tv(toks, i + 1) == "=" and _tt(toks, i + 1) == "op":
				_add(vp, ln, "", "R-18", v + "=")
			elif (pause_spec.get("setter_methods", []) as Array).has(v) and not declared:
				_add(vp, ln, "", "R-18", v)
	# --- 줄 패턴: R-3(트리 루트 접근 — forbidden_outside["res://presentation/app/"].names) ---
	#     (platform 항목의 names = ProjectSettings.globalize_path는 위 R-16 토큰 판정이 맡는다.
	#      R-18은 v0.9 수정 라운드 C-4부터 위 토큰 판정 — 글자 패턴은 별칭(`var t := get_tree(); t.paused = …`)을 놓쳤다)
	if not is_tests:
		var fo: Dictionary = _rules.get("forbidden_outside", {})
		var root_spec: Dictionary = fo.get("res://presentation/app/", {})
		var check_root: bool = not vp.begins_with("res://presentation/app/")
		for ln2: int in lines.keys():
			var code: String = lines[ln2]
			if check_root:
				for name: Variant in root_spec.get("names", []):
					if pattern_hits(code, String(name)):
						_add(vp, ln2, "", "R-3", String(name))


func _string_prefixes_root() -> Array:
	var fo: Dictionary = _rules.get("forbidden_outside", {})
	var spec: Dictionary = fo.get("res://presentation/app/", {})
	return spec.get("string_prefixes", [])


func _first_line_of(toks: Array, word: String) -> int:
	for t: Dictionary in toks:
		if t["t"] == "id" and t["v"] == word:
			return t["line"]
	return 1


func _check_path_literal(vp: String, ln: int, literal: String, layer: String) -> void:
	var r: Dictionary = _resolve_literal(literal, vp)
	if r["err"] == "outside":
		_add(vp, ln, "", "R-1", "path-outside-res:" + literal)
		return
	if r["err"] == "unresolved":
		if _is_core(layer) or _is_pres(layer):
			_add(vp, ln, "", "R-1", "uid-unresolved:" + literal)
		return
	var target: String = r["vp"]
	if target == "":
		return
	_check_target(vp, ln, target, "R-1", literal)
	# R-14: 편집기 → 실행 엔진 경로(대상 파일의 class_name이 금지 이름)
	var fbp: Dictionary = _forbidden_by_path_for(vp)
	var cn: String = String(_class_of.get(target, ""))
	if cn != "" and fbp.has(cn):
		_add(vp, ln, "", String(fbp[cn]), cn + "(path)")


func _forbidden_by_path_for(vp: String) -> Dictionary:
	var out: Dictionary = {}
	var fbp: Dictionary = _rules.get("forbidden_by_path", {})
	var rule_of: Dictionary = _rules.get("forbidden_by_path_rule", {})
	for prefix: String in fbp.keys():
		if vp.begins_with(prefix):
			for name: Variant in fbp[prefix]:
				out[String(name)] = String(rule_of.get(prefix, "R-4"))
	return out


func _r15_path(vp: String) -> bool:
	var rule_of: Dictionary = _rules.get("forbidden_by_path_rule", {})
	for prefix: String in rule_of.keys():
		if rule_of[prefix] == "R-15" and vp.begins_with(prefix):
			return true
	return false


static func _second_arg_is_true(toks: Array, open_idx: int) -> bool:
	var depth: int = 0
	var arg: int = 0
	var second: Array[String] = []
	for k: int in range(open_idx, toks.size()):
		var v: String = _tv(toks, k)
		if v == "(" or v == "[" or v == "{":
			depth += 1
			if depth == 1:
				continue
		elif v == ")" or v == "]" or v == "}":
			depth -= 1
			if depth == 0:
				break
		if depth == 1 and v == ",":
			arg += 1
			continue
		if arg == 1:
			second.append(v)
	return second.size() == 1 and second[0] == "true"


func _r16_hit(dotted: String) -> bool:
	var spec: Dictionary = (_rules.get("forbidden_outside", {}) as Dictionary).get("res://core/infrastructure/platform/", {})
	for p: Variant in spec.get("prefixes", []):
		if dotted.begins_with(String(p)):
			return true
	return (spec.get("names", []) as Array).has(dotted)


func _r16_allowed(vp: String, layer: String, dotted: String, scene_tree_entry: bool) -> bool:
	if vp.begins_with("res://core/infrastructure/platform/"):
		return true
	var spec: Dictionary = (_rules.get("forbidden_outside", {}) as Dictionary).get("res://core/infrastructure/platform/", {})
	var allow: Dictionary = spec.get("allow", {})
	for key: String in allow.keys():
		var names: Array = allow[key]
		if not names.has(dotted):
			continue
		if key == "presentation" and vp.begins_with("res://presentation/"):
			return true
		if key == "tools:scene_tree_entry" and scene_tree_entry:
			return true
		if key.begins_with("res://") and vp.begins_with(key):
			return true
	return false


## forbidden_calls_from(경로 접두 → {methods, except?, rule?}): vp에서 method 이름을 부르면(호출·저장한 참조·이름 문자열) 그 항목의 규칙 번호,
## 아니면 "". `rule` 칸이 없으면 R-19(v0.9.3 C-4). v0.9.10(P3-K 6b — Queen D-065 C6-7): R-14 ② 편집기·HUD의 `get_world` 항목이 `rule: "R-14"`.
## 여러 항목이 맞으면 규칙 파일 순서의 첫 항목
func _forbidden_call_rule(vp: String, method: String) -> String:
	var fc: Dictionary = _rules.get("forbidden_calls_from", {})
	for prefix: String in fc.keys():
		if not vp.begins_with(prefix):
			continue
		var spec: Dictionary = fc[prefix]
		if not (spec.get("methods", []) as Array).has(method):
			continue
		var excepted: bool = false
		for e: Variant in spec.get("except", []):
			var s: String = String(e)
			if s.ends_with("/"):
				if vp.begins_with(s):
					excepted = true
			else:
				var colon: int = s.rfind(":")
				if vp.begins_with(s.substr(0, colon)) and s.substr(colon + 1) == method:
					excepted = true
		if not excepted:
			return String(spec.get("rule", R19_RULE))
	return ""


## R-18 문자열 판정(C-4): 문자열 토큰 i가 일시정지 쓰기를 이름으로 하는가 → 위반 기호("" = 아님).
## ① setter 이름 "set_pause"(call·callv·Callable(…, "…")·&"…" — 이름 기준) ② set·set_deferred·set_indexed(&"paused", …)
## ③ call(&"set", &"paused", …)처럼 set 계열 이름 뒤 인수 ④ 첨자 대입 obj["paused"] = …  (읽기 get("paused")·사전 키는 통과)
func _r18_string_hit(toks: Array, i: int, spec: Dictionary) -> String:
	var v: String = _tv(toks, i)
	if (spec.get("setter_methods", []) as Array).has(v):
		return v
	if not (spec.get("property_writes", []) as Array).has(v):
		return ""
	var setters: Array = spec.get("set_methods", [])
	var prev: String = _tv(toks, i - 1)
	if prev == "(" and _tt(toks, i - 2) == "id" and setters.has(_tv(toks, i - 2)):
		return "set(%s)" % v
	if prev == "," and _tt(toks, i - 2) == "str" and setters.has(_tv(toks, i - 2)) and _tv(toks, i - 3) == "(":
		return "set(%s)" % v
	if prev == "[" and _tv(toks, i + 1) == "]" and _tv(toks, i + 2) == "=" and _tt(toks, i + 2) == "op":
		return "[%s]=" % v
	return ""


## 첫 `extends` — {"kind": "class"|"path"|"none", "v": 이름 또는 경로}
func _extends_of(vp: String) -> Dictionary:
	if _extends_cache.has(vp):
		return _extends_cache[vp]
	var toks: Array = _tokens(vp)
	var out: Dictionary = {"kind": "none", "v": ""}
	for i: int in range(toks.size()):
		if _tt(toks, i) == "id" and _tv(toks, i) == "extends":
			if _tt(toks, i + 1) == "str":
				out = {"kind": "path", "v": _tv(toks, i + 1)}
			elif _tt(toks, i + 1) == "id":
				out = {"kind": "class", "v": _tv(toks, i + 1)}
			break
	_extends_cache[vp] = out
	return out


func _is_node_family(vp: String, depth: int) -> bool:
	if depth > 16:
		return false
	var e: Dictionary = _extends_of(vp)
	if e["kind"] == "class":
		var name: String = e["v"]
		if _classes.has(name):
			return _is_node_family(String((_classes[name] as Array)[0]), depth + 1)
		if ClassDB.class_exists(name):
			return name == "Node" or ClassDB.is_parent_class(name, "Node")
		return false
	if e["kind"] == "path":
		var r: Dictionary = _resolve_literal(String(e["v"]), vp)
		if r["vp"] != "":
			return _is_node_family(String(r["vp"]), depth + 1)
	return false


# =====================================================================================
# .tscn/.tres 검사 (알고리즘 4 · R-3 NodePath · R-7)
# =====================================================================================
func _check_scene(vp: String) -> void:
	var layer: String = _layer_of(vp)
	if layer == "tests":
		return
	var text: String = _read_text(vp)
	# R-3: NodePath("/root…")
	if not vp.begins_with("res://presentation/app/"):
		var ln: int = 0
		for raw: String in text.split("\n"):
			ln += 1
			if raw.contains("NodePath(\"/root"):
				_add(vp, ln, "", "R-3", "NodePath(\"/root…\")")
	var module_id: String = _module_of(vp)
	for entry: Dictionary in _scene_entries(vp, text):
		var ln2: int = entry["line"]
		var uid: String = entry["uid"]
		var written: String = entry["path"]
		var target: String = ""
		var unresolved: bool = false
		if uid != "":
			target = _resolve_uid(uid, written)
			if target == "":
				unresolved = true
				if _is_core(layer) or _is_pres(layer) or layer == "modules" or layer == "module_scripts":
					_add(vp, ln2, "", "R-1", "uid-unresolved")
			elif written != "" and target != written:
				_add(vp, ln2, _layer_of(target), "R-1", "uid-mismatch")
		else:
			target = written
			if target == "":
				_add(vp, ln2, "", "R-1", "path-outside-res")
				continue
		if unresolved:
			continue
		if module_id != "":
			var ext: String = target.get_extension().to_lower()
			if SCRIPT_EXTS.has(ext):
				_add(vp, ln2, _layer_of(target), "R-7", "script:" + target)
			elif not target.begins_with("res://modules/" + module_id + "/") and not _module_scene_deps.has(target):
				_add(vp, ln2, _layer_of(target), "R-7", "outside-module:" + target)
			continue
		var to_layer: String = _layer_of(target)
		if to_layer != "":
			_check_target(vp, ln2, target, "R-1", target)
		else:
			var asset: bool = false
			for p: Variant in _rules.get("asset_prefixes", []):
				if target.begins_with(String(p)):
					asset = true
			if not asset and layer != "":
				_add(vp, ln2, "", "R-1", "target-unknown")


## ext_resource 항목 — 엔진 모드는 get_dependencies(), 견본은 텍스트 흉내. 각 {"line", "uid", "path"(정규화)}
func _scene_entries(vp: String, text: String) -> Array:
	var out: Array = []
	var text_entries: Array = _scene_entries_text(vp, text)
	if _engine_mode and ResourceLoader.exists(vp):
		var idx: int = -1
		for dep: String in ResourceLoader.get_dependencies(vp):
			idx += 1
			var parts: PackedStringArray = dep.split("::")
			var uid: String = ""
			var path: String = ""
			if parts.size() >= 3:
				uid = parts[0]
				path = parts[parts.size() - 1]
			elif dep.begins_with("uid://"):
				uid = dep
			else:
				path = dep
			var norm: String = _normalize(path) if path.begins_with("res://") else ""
			# 줄 번호는 같은 순서의 텍스트 태그 머리 줄(엔진 출력에는 줄이 없다) — 텍스트 흉내와 같은 줄을 쓰게
			var line: int = int((text_entries[idx] as Dictionary)["line"]) if idx < text_entries.size() \
					else _line_containing(text, uid if uid != "" else path)
			out.append({"line": line, "uid": uid, "path": norm if path != "" else ""})
		return out
	return text_entries


## 텍스트 흉내(알고리즘 4 v0.7): [ext_resource …]를 ']'까지 여러 줄로, 소문자 키만, 같은 키는 뒤 값
func _scene_entries_text(vp: String, text: String) -> Array:
	var out: Array = []
	var at: int = 0
	while true:
		var start: int = text.find("[ext_resource", at)
		if start < 0:
			break
		var end: int = text.find("]", start)
		if end < 0:
			break
		var tag: String = text.substr(start, end - start + 1)
		at = end + 1
		var line: int = text.substr(0, start).count("\n") + 1
		var uid2: String = _attr_last(tag, "uid")
		var path2: String = _attr_last(tag, "path")
		if uid2 == "" and path2.begins_with("uid://"):
			uid2 = path2
			path2 = ""
		var norm2: String = ""
		if path2 != "":
			if path2.begins_with("res://"):
				norm2 = _normalize(path2)
			elif not path2.contains("://"):
				norm2 = _normalize(vp.get_base_dir() + "/" + path2)
		out.append({"line": line, "uid": uid2, "path": norm2})
	return out


static func _line_containing(text: String, needle: String) -> int:
	if needle == "":
		return 1
	var idx: int = text.find(needle)
	if idx < 0:
		var file_part: String = needle.get_file()
		idx = text.find(file_part) if file_part != "" else -1
	if idx < 0:
		return 1
	return text.substr(0, idx).count("\n") + 1


## 태그 글자에서 key="값"의 마지막 값(공백 허용: key = "값"). 소문자 키만.
static func _attr_last(tag: String, key: String) -> String:
	var found: String = ""
	var i: int = 0
	var n: int = tag.length()
	while i < n:
		var k: int = tag.find(key, i)
		if k < 0:
			break
		i = k + key.length()
		if k > 0 and _is_ident_char(tag.unicode_at(k - 1)):
			continue
		var j: int = i
		while j < n and (tag.unicode_at(j) == 32 or tag.unicode_at(j) == 9 or tag.unicode_at(j) == 10 or tag.unicode_at(j) == 13):
			j += 1
		if j >= n or tag.unicode_at(j) != 61:
			continue
		j += 1
		while j < n and (tag.unicode_at(j) == 32 or tag.unicode_at(j) == 9 or tag.unicode_at(j) == 10 or tag.unicode_at(j) == 13):
			j += 1
		if j >= n or tag.unicode_at(j) != 34:
			continue
		var close: int = tag.find("\"", j + 1)
		if close < 0:
			break
		found = tag.substr(j + 1, close - j - 1)
		i = close + 1
	return found


# =====================================================================================
# 파일 단위 규칙: R-9 네이티브 · R-10 class_name · R-17 대역 위치 · uid 중복
# =====================================================================================
func _check_natives() -> void:
	for vp: String in _checked:
		if NATIVE_EXTS.has(vp.get_extension().to_lower()):
			_add(vp, 1, "", "R-9", "native:" + vp.get_extension().to_lower())


func _check_class_names() -> void:
	var tdp: Dictionary = _rules.get("test_double_prefixes", {})
	var prefixes: Array = tdp.get("prefixes", [])
	var only_under: String = String(tdp.get("only_under", "res://tests/support/"))
	var names: Array = _classes.keys()
	names.sort()
	for cn: String in names:
		var files: Array = (_classes[cn] as Array).duplicate()
		files.sort()
		for k: int in range(files.size()):
			var vp: String = files[k]
			if not _checked.has(vp):
				continue
			if k > 0:
				_add(vp, 1, "", "R-10", "duplicate:" + cn)
			if ClassDB.class_exists(cn):
				_add(vp, 1, "", "R-10", "hides-native")
			for p: Variant in prefixes:
				if cn.begins_with(String(p)) and not vp.begins_with(only_under):
					_add(vp, 1, "", "R-17", cn)


func _check_uid_duplicates() -> void:
	for vp: String in _uid_declared_by.keys():
		var rid: int = _uid_declared_by[vp]
		var dup: bool = (_uid_files[rid] as Array).size() > 1
		if not dup and _engine_mode and ResourceUID.has_id(rid) and ResourceUID.get_id_path(rid) != vp:
			dup = true
		if dup and _checked.has(vp) and _layer_of(vp) != "tests":
			_add(vp, 1, "", "R-1", "uid-duplicate")
