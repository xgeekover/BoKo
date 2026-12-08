extends SceneTree
## 씬·리소스 성능 정적 검사기 — 정본 PERFORMANCE_PLAN §5.5(후처리 금지 목록 — REQ-PERF-004)·§5.4(그림자 정책 — REQ-PERF-003).
## TEST_PLAN PB-T03(금지 후처리·노드 종류)·PB-T04(그림자 정책의 정적 부분). CI C4가 매 실행 돈다(D-041 — 도입 Phase P2, 없으면 FAIL).
## 자립 스크립트: class_name을 쓰지도 참조하지도 않는다(G-5 — 가져오기 전에도 돈다). **파일은 FileAccess로 글자만 읽는다** — 씬·리소스를
## load()하지 않는다(BRIEF §8 B2: load만 해도 코드가 돈다). 그래서 모듈 씬·견본도 안전하게 본다.
##
## 실행: godot --headless --path . --script res://tools/development/scene_perf_check.gd [-- --root res://<폴더>/]
##   --root  검사 뿌리(기본 res://). 대상 폴더는 뿌리 기준 SCAN_ROOTS(자기 검증 견본 tests/fixtures/scene_perf_check/<case>/).
## 출력: 위반마다 `SCENE_PERF_VIOLATION <파일>:<줄> <코드> <내용>`, 참고 경고 `SCENE_PERF_WARNING …`(세지 않음), 끝에 표식 줄 한 번
##   `SCENE_PERF_CHECK RESULT: PASS|FAIL violations=<n> files=<m> warnings=<w>` → quit(0 | 1). 판정기 judge_ci.py T1이 이 표식 한 줄을 본다.
##
## 대상: SCAN_ROOTS 아래 `.tscn`·`.tres`(씬·리소스 글), `.gdshader`·`.gdshaderinc`(셰이더), `.gd`(코드로 만드는 노드·설정),
##   `.scn`·`.res`(바이너리 씬·리소스 — 글로 읽을 수 없다: 수정 라운드 B-07) = 경고 BINARY_SCENE_UNCHECKED(세지 않음). 모듈 안도 경고 —
##   U-MS-20(Queen D-074 Q-P4-13 · D-082 CR-K2): res://modules 는 builtin, 보안 규칙은 FULL GodotModuleProbe(SceneState)가 보고
##   external 바이너리는 검증기 B가 거부(SECURITY_EXTERNAL_BINARY_RESOURCE). 텍스트로 저장 권장(MODULE_SYSTEM §3.6.2 ④)은 그대로.
##   `.gdignore` 폴더·숨김 폴더·addons는 들어가지 않는다.
## 규칙(코드 — 어떤 품질에서도 금지, §5.5 표):
##   ENV_FORBIDDEN        Environment의 ssao·ssil·ssr·sdfgi·volumetric_fog·glow `_enabled = true`(glow는 high에서 품질 적용이 실행 중에만 켠다 —
##                        저장된 씬의 기본값은 low 정책)
##   CAMERA_ATTR_FORBIDDEN CameraAttributes(Practical·Physical)의 dof_blur_far·dof_blur_near·auto_exposure `_enabled = true`
##   FORBIDDEN_NODE       VoxelGI · LightmapGI · ReflectionProbe · BackBufferCopy(UI 흐림) · GPUParticlesAttractor*·GPUParticlesCollision*
##   SCREEN_READ_SHADER   셰이더 글의 hint_screen_texture · hint_depth_texture(.gdshader·씬 안 Shader code·.gd 문자열)
##   PARTICLE_COLLISION   ParticleProcessMaterial collision_mode ≠ 0(GPUParticles3D 충돌)
##   PARTICLES_OVER_LIMIT 한 씬 파일의 입자 amount 합 > 200(기본 amount 8 — 값을 저장하지 않은 노드)
##   SHADOW_OMNI_SPOT     OmniLight3D·SpotLight3D `shadow_enabled = true`(SH-2 — 어떤 품질에서도 0)
##   SHADOW_SAVED_ON      DirectionalLight3D(또는 타입을 모르는 인스턴스 덮어쓰기)의 `shadow_enabled = true` 저장 — 씬 기본값은 low 정책
##                        (그림자 0개, SH-1). medium·high의 Directional 그림자 1개는 품질 적용(QualityPresets)이 실행 중에만 켠다
##   .gd: 같은 속성을 리터럴 true로 켜는 꼴 → GD_FORBIDDEN_SETTING — 대입(`x.ssao_enabled = true`·`light.shadow_enabled = true`), 세터
##        (`x.set_ssao_enabled(true)`·`light.set_shadow(true)` — shadow_enabled의 세터는 set_shadow), 이름으로 쓰기(`x.set("sdfgi_enabled", true)`·
##        `set_deferred`·`set_indexed`, 따옴표 두 꼴·`&"…"`) · 금지 노드 만들기(`VoxelGI.new(`·`ClassDB.instantiate("ReflectionProbe")`) → GD_FORBIDDEN_NODE
## 한계: 식으로 만든 값(`env.glow_enabled = flag`·`set_shadow(on)`)·문자열 조립(`set("ssao_" + "enabled", true)`)·`Object.call("set_…")`은 못 잡는다
##   → 품질 적용 테스트(PB-T06)·그림자 정책 테스트(PB-T04)가 실행 결과를 본다. 바이너리 씬 내용은 읽지 않는다(위 대상 줄).

const SCAN_ROOTS: Array[String] = ["presentation/", "modules/", "assets/", "core/", "tests/performance/"]
const ENV_PROPS: Array[String] = ["ssao_enabled", "ssil_enabled", "ssr_enabled", "sdfgi_enabled", "volumetric_fog_enabled", "glow_enabled"]
const CAM_ATTR_PROPS: Array[String] = ["dof_blur_far_enabled", "dof_blur_near_enabled", "auto_exposure_enabled"]
const CAM_ATTR_TYPES: Array[String] = ["CameraAttributes", "CameraAttributesPractical", "CameraAttributesPhysical"]
const FORBIDDEN_NODES: Array[String] = ["VoxelGI", "LightmapGI", "ReflectionProbe", "BackBufferCopy"]
const FORBIDDEN_NODE_PREFIXES: Array[String] = ["GPUParticlesAttractor", "GPUParticlesCollision"]
const SCREEN_READ_HINTS: Array[String] = ["hint_screen_texture", "hint_depth_texture"]
const PARTICLE_TYPES: Array[String] = ["GPUParticles3D", "CPUParticles3D", "GPUParticles2D", "CPUParticles2D"]
const PARTICLE_DEFAULT_AMOUNT: int = 8
const PARTICLE_LIMIT: int = 200
const OMNI_SPOT: Array[String] = ["OmniLight3D", "SpotLight3D"]
const LIGHT_2D: Array[String] = ["PointLight2D", "DirectionalLight2D", "Light2D"]
const BINARY_EXTS: Array[String] = ["scn", "res"]
const MODULES_ROOT: String = "modules/"
## 속성 → 세터 이름(엔진 이름 그대로 — shadow_enabled만 set_shadow, 나머지는 set_<속성>)
const SETTER_OF: Dictionary = {"shadow_enabled": "set_shadow"}


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var root := "res://"
	var i := 0
	while i < args.size():
		if args[i] == "--root" and i + 1 < args.size():
			root = args[i + 1]
			i += 2
		else:
			i += 1
	var report := run(root)
	for w: Dictionary in report["warnings"]:
		print(format_violation(w, "SCENE_PERF_WARNING"))
	for v: Dictionary in report["violations"]:
		print(format_violation(v))
	var n: int = (report["violations"] as Array).size()
	print("SCENE_PERF_CHECK RESULT: %s violations=%d files=%d warnings=%d" % ["PASS" if n == 0 else "FAIL", n, int(report["files"]),
			(report["warnings"] as Array).size()])
	quit(0 if n == 0 else 1)


static func format_violation(v: Dictionary, prefix: String = "SCENE_PERF_VIOLATION") -> String:
	return "%s %s:%d %s %s" % [prefix, String(v["file"]), int(v["line"]), String(v["code"]), String(v["detail"])]


## 검사 본체(테스트가 같은 프로세스에서 부른다).
## → {"violations": Array[Dictionary{file, line, code, detail}], "warnings": Array[같은 꼴], "files": int}
static func run(root: String) -> Dictionary:
	var base := root if root.ends_with("/") else root + "/"
	var files: PackedStringArray = PackedStringArray()
	for r: String in SCAN_ROOTS:
		if DirAccess.dir_exists_absolute(base + r):
			_collect(base, base + r, files)
	files.sort()
	var violations: Array[Dictionary] = []
	var warnings: Array[Dictionary] = []
	for rel: String in files:
		var ext := rel.get_extension().to_lower()
		if BINARY_EXTS.has(ext):
			# U-MS-20(Queen D-074 Q-P4-13 · D-082 CR-K2): res://modules 는 builtin — 모듈 안 바이너리 = 경고(텍스트 검사 불가 —
			# 보안 규칙은 FULL GodotModuleProbe 가 SceneState 로 본다). external(user://)은 여기 오지 않는다(검증기 B가 거부)
			if rel.begins_with(MODULES_ROOT):
				warnings.append({"file": rel, "line": 0, "code": "BINARY_SCENE_UNCHECKED",
						"detail": "builtin binary .%s in a module is not checked by scene_perf_check — save it as text (.tscn/.tres)" % ext})
			else:
				warnings.append({"file": rel, "line": 0, "code": "BINARY_SCENE_UNCHECKED",
						"detail": "binary .%s is not checked by scene_perf_check — save it as text (.tscn/.tres)" % ext})
			continue
		var text := FileAccess.get_file_as_string(base + rel)
		var found: Array[Dictionary] = []
		if ext == "tscn" or ext == "tres":
			found = scan_scene(text)
		elif ext == "gdshader" or ext == "gdshaderinc":
			found = scan_shader(text)
		elif ext == "gd":
			found = scan_gd(text)
		for v: Dictionary in found:
			v["file"] = rel
			violations.append(v)
	return {"violations": violations, "warnings": warnings, "files": files.size()}


static func is_target(rel: String) -> bool:
	var ext := rel.get_extension().to_lower()
	return ext in ["tscn", "tres", "gdshader", "gdshaderinc", "gd"] or BINARY_EXTS.has(ext)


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
		_collect(base, sub, out)


## `.tscn`·`.tres` 글 검사. 섹션 머리 `[kind attr="…" …]`와 그 아래 `key = value` 줄만 본다(여러 줄 문자열 안의 줄은 머리·속성으로 읽지 않는다).
static func scan_scene(text: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var lines := text.split("\n")
	var header_re := RegEx.create_from_string("^\\[(\\w+)([^\\]]*)\\]\\s*$")
	var prop_re := RegEx.create_from_string("^([A-Za-z0-9_/]+)\\s*=\\s*(.*)$")
	var resource_type := ""          # gd_resource type(= [resource] 섹션 타입)
	var sec_kind := ""
	var sec_type := ""
	var sec_name := ""
	var sec_instanced := false
	var particle_total := 0
	var particle_first_line := 0
	var sec_amount := -1
	var in_string := false
	for idx: int in range(lines.size()):
		var line: String = lines[idx]
		var ln := idx + 1
		var starts_in_string := in_string
		in_string = _ends_in_string(line, in_string)
		if starts_in_string:
			continue
		var h := header_re.search(line)
		if h != null:
			particle_total += _close_particle(sec_kind, sec_type, sec_amount)
			sec_kind = h.get_string(1)
			var attrs := h.get_string(2)
			sec_type = _attr(attrs, "type")
			sec_name = _attr(attrs, "name")
			sec_instanced = attrs.contains("instance=")
			sec_amount = -1
			if sec_kind == "gd_resource":
				resource_type = sec_type
			elif sec_kind == "resource":
				sec_type = resource_type
			if sec_kind == "node" or sec_kind == "sub_resource" or sec_kind == "resource":
				if _forbidden_node(sec_type):
					out.append({"line": ln, "code": "FORBIDDEN_NODE", "detail": "%s %s" % [sec_type, sec_name]})
				if PARTICLE_TYPES.has(sec_type) and particle_first_line == 0:
					particle_first_line = ln
			continue
		var p := prop_re.search(line)
		if p == null:
			continue
		var key := p.get_string(1)
		var value := p.get_string(2).strip_edges()
		if sec_type == "Environment" and ENV_PROPS.has(key) and value == "true":
			out.append({"line": ln, "code": "ENV_FORBIDDEN", "detail": key})
		elif CAM_ATTR_TYPES.has(sec_type) and CAM_ATTR_PROPS.has(key) and value == "true":
			out.append({"line": ln, "code": "CAMERA_ATTR_FORBIDDEN", "detail": "%s %s" % [sec_type, key]})
		elif sec_type == "ParticleProcessMaterial" and key == "collision_mode" and value != "0":
			out.append({"line": ln, "code": "PARTICLE_COLLISION", "detail": "collision_mode = %s" % value})
		elif sec_kind == "node" and key == "shadow_enabled" and value == "true":
			if OMNI_SPOT.has(sec_type):
				out.append({"line": ln, "code": "SHADOW_OMNI_SPOT", "detail": "%s %s" % [sec_type, sec_name]})
			elif sec_type == "DirectionalLight3D" or (sec_type.is_empty() and sec_instanced):
				out.append({"line": ln, "code": "SHADOW_SAVED_ON", "detail": "%s %s" % [sec_type if not sec_type.is_empty() else "(instance)",
						sec_name]})
			elif not LIGHT_2D.has(sec_type):
				out.append({"line": ln, "code": "SHADOW_SAVED_ON", "detail": "%s %s" % [sec_type, sec_name]})
		elif sec_kind == "node" and key == "amount" and PARTICLE_TYPES.has(sec_type):
			sec_amount = int(value)
	particle_total += _close_particle(sec_kind, sec_type, sec_amount)
	if particle_total > PARTICLE_LIMIT:
		out.append({"line": particle_first_line, "code": "PARTICLES_OVER_LIMIT", "detail": "amount total %d > %d" % [particle_total,
				PARTICLE_LIMIT]})
	_scan_hints(text, out)
	return out


static func scan_shader(text: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	_scan_hints(_strip_shader_comments(text), out)
	return out


## `.gd` — 주석을 뺀 줄에서 금지 설정을 리터럴 true로 켜는 꼴(대입·세터·set 이름 쓰기), 금지 노드 생성(.new·ClassDB.instantiate),
## 화면 읽기 셰이더 문자열.
static func scan_gd(text: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var props: Array[String] = []
	props.append_array(ENV_PROPS)
	props.append_array(CAM_ATTR_PROPS)
	props.append("shadow_enabled")
	var alt := "|".join(PackedStringArray(props))
	var set_re := RegEx.create_from_string("(?<![A-Za-z0-9_])(%s)\\s*=(?!=)\\s*true(?![A-Za-z0-9_])" % alt)
	var setter_of: Dictionary = {}        # 세터 이름 → 속성
	for p: String in props:
		setter_of[String(SETTER_OF.get(p, "set_" + p))] = p
	var setter_re := RegEx.create_from_string("(?<![A-Za-z0-9_])(%s)\\s*\\(\\s*true\\s*\\)" % "|".join(PackedStringArray(setter_of.keys())))
	var by_name_re := RegEx.create_from_string(
			"(?<![A-Za-z0-9_])(set|set_deferred|set_indexed)\\s*\\(\\s*&?[\"'](%s)[\"']\\s*,\\s*true\\s*\\)" % alt)
	var node_names: Array[String] = []
	node_names.append_array(FORBIDDEN_NODES)
	for p: String in FORBIDDEN_NODE_PREFIXES:
		node_names.append(p + "\\w*")
	var node_alt := "|".join(PackedStringArray(node_names))
	var new_re := RegEx.create_from_string("(?<![A-Za-z0-9_])(%s)\\.new\\s*\\(" % node_alt)
	var classdb_re := RegEx.create_from_string("(?<![A-Za-z0-9_])ClassDB\\s*\\.\\s*instantiate\\s*\\(\\s*&?[\"'](%s)[\"']\\s*\\)" % node_alt)
	var lines := text.split("\n")
	for idx: int in range(lines.size()):
		var code := _strip_gd_comment(lines[idx])
		for m: RegExMatch in set_re.search_all(code):
			out.append({"line": idx + 1, "code": "GD_FORBIDDEN_SETTING", "detail": "%s = true" % m.get_string(1)})
		for m: RegExMatch in setter_re.search_all(code):
			out.append({"line": idx + 1, "code": "GD_FORBIDDEN_SETTING", "detail": "%s = true (%s)" % [String(setter_of[m.get_string(1)]),
					m.get_string(1)]})
		for m: RegExMatch in by_name_re.search_all(code):
			out.append({"line": idx + 1, "code": "GD_FORBIDDEN_SETTING", "detail": "%s = true (%s)" % [m.get_string(2), m.get_string(1)]})
		for m: RegExMatch in new_re.search_all(code):
			out.append({"line": idx + 1, "code": "GD_FORBIDDEN_NODE", "detail": "%s.new()" % m.get_string(1)})
		for m: RegExMatch in classdb_re.search_all(code):
			out.append({"line": idx + 1, "code": "GD_FORBIDDEN_NODE", "detail": "%s (ClassDB.instantiate)" % m.get_string(1)})
		for hint: String in SCREEN_READ_HINTS:
			if code.contains(hint):
				out.append({"line": idx + 1, "code": "SCREEN_READ_SHADER", "detail": hint})
	return out


static func _scan_hints(text: String, out: Array[Dictionary]) -> void:
	var lines := text.split("\n")
	for idx: int in range(lines.size()):
		for hint: String in SCREEN_READ_HINTS:
			if lines[idx].contains(hint):
				out.append({"line": idx + 1, "code": "SCREEN_READ_SHADER", "detail": hint})


static func _forbidden_node(type_name: String) -> bool:
	if FORBIDDEN_NODES.has(type_name):
		return true
	for p: String in FORBIDDEN_NODE_PREFIXES:
		if type_name.begins_with(p):
			return true
	return false


static func _close_particle(kind: String, type_name: String, amount: int) -> int:
	if kind != "node" or not PARTICLE_TYPES.has(type_name):
		return 0
	return amount if amount >= 0 else PARTICLE_DEFAULT_AMOUNT


static func _attr(attrs: String, key: String) -> String:
	var re := RegEx.create_from_string("(?<![A-Za-z0-9_])%s=\"([^\"]*)\"" % key)
	var m := re.search(attrs)
	return m.get_string(1) if m != null else ""


## 줄 끝에서 큰따옴표 문자열 안에 있는가(백슬래시 이스케이프 처리). 씬 글의 여러 줄 문자열(셰이더 code 등)을 건너뛰는 데 쓴다.
static func _ends_in_string(line: String, in_string: bool) -> bool:
	var inside := in_string
	var i := 0
	while i < line.length():
		var c := line[i]
		if inside and c == "\\":
			i += 2
			continue
		if c == "\"":
			inside = not inside
		i += 1
	return inside


## `.gd` 한 줄에서 문자열 밖 `#` 뒤를 버린다.
static func _strip_gd_comment(line: String) -> String:
	var quote := ""
	var i := 0
	while i < line.length():
		var c := line[i]
		if not quote.is_empty():
			if c == "\\":
				i += 2
				continue
			if c == quote:
				quote = ""
		elif c == "\"" or c == "'":
			quote = c
		elif c == "#":
			return line.substr(0, i)
		i += 1
	return line


## 셰이더 `//` 줄 주석과 `/* */` 묶음 주석을 뺀다(줄 수는 유지).
static func _strip_shader_comments(text: String) -> String:
	var out := ""
	var i := 0
	var block := false
	while i < text.length():
		var c := text[i]
		var nxt := text[i + 1] if i + 1 < text.length() else ""
		if block:
			if c == "*" and nxt == "/":
				block = false
				i += 2
				continue
			if c == "\n":
				out += "\n"
			i += 1
			continue
		if c == "/" and nxt == "*":
			block = true
			i += 2
			continue
		if c == "/" and nxt == "/":
			while i < text.length() and text[i] != "\n":
				i += 1
			continue
		out += c
		i += 1
	return out
