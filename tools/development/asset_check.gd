extends SceneTree
## 자산 정적 검사기 — 정본 PERFORMANCE_PLAN §5.3(텍스처 TX-1~3 — REQ-PERF-002)·§5.2(가져온 메시 삼각형 상한 — REQ-PLAT-008).
## TEST_PLAN PB-T02(텍스처 크기·밉맵·압축). CI C4가 매 실행 돈다(D-041 — 도입 Phase P2, 없으면 FAIL).
## 자립 스크립트: class_name을 쓰지도 참조하지도 않는다(G-5). 자산은 **글자·바이트로만** 읽는다 — 씬·모델을 load()하지 않는다
## (BRIEF §8 B2). 텍스처 크기는 원본 그림 바이트를 Image로 풀어 얻고(코드 실행 없음), 가져오기 설정은 옆의 `.import`(ConfigFile)에서 읽는다.
##
## 실행: godot --headless --path . --script res://tools/development/asset_check.gd [-- --root res://<폴더>/]
## 출력: 위반마다 `ASSET_VIOLATION <파일>[:<줄>] <코드> <내용>`, 참고 경고 `ASSET_WARNING …`(세지 않음), 끝에 표식 줄 한 번
##   `ASSET_CHECK RESULT: PASS|FAIL violations=<n> files=<m> textures=<t> meshes=<k> warnings=<w>` → quit(0 | 1). judge_ci.py T1이 본다.
##
## 대상: SCAN_ROOTS 아래 그림(png·jpg·jpeg·webp·svg·tga·bmp), 가져온 모델(glb·gltf·obj), 씬·리소스 글 안의 ArrayMesh(`_surfaces`).
##   `.gdignore` 폴더·숨김 폴더·addons 제외. 절차 생성 메시(코드)는 PB-T01(P2-A — tests/performance/budgets.json)이 본다.
## 텍스처 분류(경로 규칙): 파일 이름이 `thumbnail*` → TX-3 썸네일 · 경로 조각에 `ui`가 있음 → TX-2 UI · 그 밖 → TX-1 3D 재질.
##   TX-1  ≤ 512×512 · `mipmaps/generate=true` · `compress/mode=2`(VRAM 압축)             → TEXTURE_3D_TOO_LARGE·_NO_MIPMAPS·_NOT_VRAM
##   TX-2  ≤ 1024×1024(이름에 `atlas` = ≤ 2048×2048) · 무손실 `compress/mode=0` · SVG `svg/scale=2.0` → UI_TEXTURE_TOO_LARGE·_NOT_LOSSLESS·UI_SVG_SCALE
##   TX-3  ≤ 512×288(정확히 512×288이 아니면 경고 — MODULE_SYSTEM SIZE_THUMBNAIL)         → THUMBNAIL_TOO_LARGE
##   공통  `.import`가 없음 → TEXTURE_NOT_IMPORTED · 그림을 풀 수 없음 → TEXTURE_UNREADABLE · 크기는 `process/size_limit`을 반영
##   프로젝트 `rendering/textures/vram_compression/import_etc2_astc=true`(ADR-0001 — macOS용 VRAM 압축) 없음 → PROJECT_ETC2_ASTC_OFF
##   (뿌리에 project.godot이 있을 때만)
## 메시 상한(§5.2 — 경로 낱말로 분류, 첫 일치): MESH_BUDGETS. 분류 낱말이 없으면 "unclassified" 2,500(허브 건물 상한 = 소품 최대).
##   넘으면 MESH_OVER_BUDGET. glTF는 accessor count(인덱스, 없으면 POSITION)로, OBJ는 면(f) 다각형 n → n−2, ArrayMesh는 index_count(없으면
##   vertex_count) ÷ 3(primitive 3 = 삼각형만). 한계: fbx·dae·blend·바이너리 .mesh·.res·.scn(바이너리 씬 — 안의 메시)은 풀지 않는다
##   (파일마다 ASSET_WARNING MESH_NOT_PARSED 한 줄 — 세지 않는 경고. 수정 라운드 B-07: 전에는 .res·.scn이 대상 밖이라 경고도 없었다).
## 대장(P6-F3 — BUG-0084 · BUG-0087): 뿌리에 `assets/THIRD_PARTY.md`가 있으면 `asset_check_ledger.gd`도 돈다 — 배포되는 모든 자산(`modules/**`
##   포함)이 대장에 있음(ASSET_NOT_IN_LEDGER) · 대장 행이 무언가를 가리킴(LEDGER_ROW_DANGLING) · 대장의 라이선스 글이 모든 내보내기 프리셋
##   `include_filter`에 있음(LICENSE_NOT_EXPORTED). 끝 표식 줄에 ` ledger_assets=<n> licenses=<l>`(대장이 없으면 0)을 덧붙인다.
##   (P6-I1 — Queen D-120 Q-F3-1) 모듈 자산은 Core 대장 또는 그 모듈 대장(`modules/<id>/third_party.md`, 선택) — 표식 줄 끝 ` module_ledgers=<k>`.

const SCAN_ROOTS: Array[String] = ["assets/", "presentation/", "modules/", "core/", "tests/performance/"]
const IMAGE_EXTS: Array[String] = ["png", "jpg", "jpeg", "webp", "svg", "tga", "bmp"]
const MODEL_EXTS: Array[String] = ["glb", "gltf", "obj"]
const UNPARSED_MODEL_EXTS: Array[String] = ["fbx", "dae", "blend", "mesh", "res", "scn"]
const SCENE_EXTS: Array[String] = ["tscn", "tres"]
const TX1_MAX: int = 512
const TX2_MAX: int = 1024
const TX2_ATLAS_MAX: int = 2048
const TX3_W: int = 512
const TX3_H: int = 288
const UI_SVG_SCALE_WANT: float = 2.0
const COMPRESS_LOSSLESS: int = 0
const COMPRESS_VRAM: int = 2
## §5.2 표 — [분류 낱말(경로 조각, 복수 s 허용), 삼각형 상한, 분류 이름]. 순서 = 우선순위.
const MESH_BUDGETS: Array = [
	["cosmetic", 600, "cosmetic"], ["boko", 3000, "boko"], ["npc", 2000, "npc"], ["world_map", 8000, "world_map_island"],
	["worldmap", 8000, "world_map_island"], ["terrain", 40000, "hub_terrain"], ["island", 40000, "hub_terrain"],
	["tile", 60, "board_tile"], ["door", 800, "entity_large"], ["device", 800, "entity_large"], ["entity", 400, "entity"],
	["tree", 300, "prop_tree"], ["rock", 150, "prop_rock"], ["grass", 50, "prop_grass"], ["flower", 50, "prop_grass"],
	["fence", 80, "prop_fence"], ["building", 2500, "prop_building"], ["house", 2500, "prop_building"],
]
const MESH_DEFAULT_BUDGET: int = 2500
const Ledger = preload("res://tools/development/asset_check_ledger.gd")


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
		print(format_line("ASSET_WARNING", w))
	for v: Dictionary in report["violations"]:
		print(format_line("ASSET_VIOLATION", v))
	var n: int = (report["violations"] as Array).size()
	print("ASSET_CHECK RESULT: %s violations=%d files=%d textures=%d meshes=%d warnings=%d ledger_assets=%d licenses=%d module_ledgers=%d" % [
			"PASS" if n == 0 else "FAIL", n, int(report["files"]), int(report["textures"]), int(report["meshes"]),
			(report["warnings"] as Array).size(), int(report["ledger_assets"]), int(report["licenses"]), int(report["module_ledgers"])])
	quit(0 if n == 0 else 1)


static func format_line(prefix: String, v: Dictionary) -> String:
	var where := String(v["file"])
	if int(v.get("line", 0)) > 0:
		where += ":%d" % int(v["line"])
	return "%s %s %s %s" % [prefix, where, String(v["code"]), String(v["detail"])]


## 검사 본체. → {"violations", "warnings": Array[Dictionary{file, line, code, detail}], "files", "textures", "meshes": int,
##   "texture_info": Array[Dictionary{file, category, width, height}], "mesh_info": Array[Dictionary{file, line, category, triangles, budget}],
##   "ledger_assets", "licenses": int(대장 검사가 본 자산 · 라이선스 글 수 — 뿌리에 대장이 없으면 0)}
static func run(root: String) -> Dictionary:
	var base := root if root.ends_with("/") else root + "/"
	var files: PackedStringArray = PackedStringArray()
	for r: String in SCAN_ROOTS:
		if DirAccess.dir_exists_absolute(base + r):
			_collect(base, base + r, files)
	files.sort()
	var out: Dictionary = {"violations": [] as Array[Dictionary], "warnings": [] as Array[Dictionary], "files": files.size(),
			"textures": 0, "meshes": 0, "texture_info": [] as Array[Dictionary], "mesh_info": [] as Array[Dictionary],
			"ledger_assets": 0, "licenses": 0, "module_ledgers": 0}
	if FileAccess.file_exists(base + "project.godot"):
		_check_project(base, out)
	if FileAccess.file_exists(base + Ledger.LEDGER):
		var led: Dictionary = Ledger.check(base)
		(out["violations"] as Array).append_array(led["violations"] as Array)
		out["ledger_assets"] = int(led["assets"])
		out["licenses"] = int(led["licenses"])
		out["module_ledgers"] = int(led["module_ledgers"])
	for rel: String in files:
		var ext := rel.get_extension().to_lower()
		if IMAGE_EXTS.has(ext):
			out["textures"] = int(out["textures"]) + 1
			_check_texture(base, rel, out)
		elif MODEL_EXTS.has(ext):
			_check_model(base, rel, out)
		elif UNPARSED_MODEL_EXTS.has(ext):
			_add(out, "warnings", rel, 0, "MESH_NOT_PARSED", "%s is not parsed by asset_check (budget not checked)" % ext)
		elif SCENE_EXTS.has(ext):
			_check_scene_meshes(base, rel, out)
	return out


static func is_target(rel: String) -> bool:
	var ext := rel.get_extension().to_lower()
	return IMAGE_EXTS.has(ext) or MODEL_EXTS.has(ext) or UNPARSED_MODEL_EXTS.has(ext) or SCENE_EXTS.has(ext)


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


static func _add(out: Dictionary, kind: String, rel: String, line: int, code: String, detail: String) -> void:
	(out[kind] as Array).append({"file": rel, "line": line, "code": code, "detail": detail})


static func _check_project(base: String, out: Dictionary) -> void:
	var text := FileAccess.get_file_as_string(base + "project.godot")
	if not text.contains("textures/vram_compression/import_etc2_astc=true"):
		_add(out, "violations", "project.godot", 0, "PROJECT_ETC2_ASTC_OFF",
				"rendering/textures/vram_compression/import_etc2_astc must be true (ADR-0001)")


# ------------------------------------------------------------------------------------------------ 텍스처
## 경로 규칙으로 분류: thumbnail / ui / 3d
static func texture_category(rel: String) -> String:
	if rel.get_file().to_lower().begins_with("thumbnail"):
		return "thumbnail"
	for seg: String in rel.to_lower().split("/"):
		if seg == "ui":
			return "ui"
	return "3d"


static func _check_texture(base: String, rel: String, out: Dictionary) -> void:
	var import_path := base + rel + ".import"
	if not FileAccess.file_exists(import_path):
		_add(out, "violations", rel, 0, "TEXTURE_NOT_IMPORTED", "no .import file (run --import first)")
		return
	var cfg := ConfigFile.new()
	if cfg.load(import_path) != OK:
		_add(out, "violations", rel, 0, "TEXTURE_NOT_IMPORTED", "unreadable .import file")
		return
	var importer := String(cfg.get_value("remap", "importer", ""))
	if importer != "texture":
		_add(out, "warnings", rel, 0, "TEXTURE_IMPORTER", "importer %s is not checked" % importer)
		return
	var ext := rel.get_extension().to_lower()
	var svg_scale := float(cfg.get_value("params", "svg/scale", 1.0))
	var size := _image_size(base + rel, ext, svg_scale)
	if size.x <= 0 or size.y <= 0:
		_add(out, "violations", rel, 0, "TEXTURE_UNREADABLE", "image could not be decoded")
		return
	var limit := int(cfg.get_value("params", "process/size_limit", 0))
	if limit > 0 and maxi(size.x, size.y) > limit:
		var k := float(limit) / float(maxi(size.x, size.y))
		size = Vector2i(maxi(int(round(size.x * k)), 1), maxi(int(round(size.y * k)), 1))
	var mode := int(cfg.get_value("params", "compress/mode", 0))
	var mipmaps := bool(cfg.get_value("params", "mipmaps/generate", false))
	var cat := texture_category(rel)
	(out["texture_info"] as Array).append({"file": rel, "category": cat, "width": size.x, "height": size.y})
	var dims := "%dx%d" % [size.x, size.y]
	match cat:
		"thumbnail":
			if size.x > TX3_W or size.y > TX3_H:
				_add(out, "violations", rel, 0, "THUMBNAIL_TOO_LARGE", "%s > %dx%d (TX-3)" % [dims, TX3_W, TX3_H])
			elif size.x != TX3_W or size.y != TX3_H:
				_add(out, "warnings", rel, 0, "THUMBNAIL_SIZE", "%s, recommended %dx%d" % [dims, TX3_W, TX3_H])
		"ui":
			var cap := TX2_ATLAS_MAX if rel.get_file().to_lower().contains("atlas") else TX2_MAX
			if size.x > cap or size.y > cap:
				_add(out, "violations", rel, 0, "UI_TEXTURE_TOO_LARGE", "%s > %dx%d (TX-2)" % [dims, cap, cap])
			if mode != COMPRESS_LOSSLESS:
				_add(out, "violations", rel, 0, "UI_TEXTURE_NOT_LOSSLESS", "compress/mode=%d, want 0 lossless (TX-2)" % mode)
			if ext == "svg" and not is_equal_approx(svg_scale, UI_SVG_SCALE_WANT):
				_add(out, "violations", rel, 0, "UI_SVG_SCALE", "svg/scale=%s, want 2.0 (TX-2)" % str(svg_scale))
		_:
			if size.x > TX1_MAX or size.y > TX1_MAX:
				_add(out, "violations", rel, 0, "TEXTURE_3D_TOO_LARGE", "%s > %dx%d (TX-1)" % [dims, TX1_MAX, TX1_MAX])
			if not mipmaps:
				_add(out, "violations", rel, 0, "TEXTURE_3D_NO_MIPMAPS", "mipmaps/generate=false (TX-1)")
			if mode != COMPRESS_VRAM:
				_add(out, "violations", rel, 0, "TEXTURE_3D_NOT_VRAM", "compress/mode=%d, want 2 VRAM compressed (TX-1)" % mode)


## 원본 그림을 바이트로 풀어 크기를 얻는다(load() 없음 — "이 그림은 내보내면 안 된다" 경고도 없다). SVG는 가져오기 배율을 곱한 크기.
static func _image_size(path: String, ext: String, svg_scale: float) -> Vector2i:
	var bytes := FileAccess.get_file_as_bytes(path)
	if not _signature_ok(bytes, ext):
		return Vector2i.ZERO   # 풀기 전에 거른다 — 깨진 파일을 디코더에 넘기면 엔진 ERROR 줄이 남는다
	if ext == "png":
		# IHDR: 너비·높이(빅 엔디언) — 전체를 풀 필요가 없다
		return Vector2i(_be32(bytes, 16), _be32(bytes, 20))
	var img := Image.new()
	var err: Error = ERR_FILE_UNRECOGNIZED
	match ext:
		"png":
			err = img.load_png_from_buffer(bytes)
		"jpg", "jpeg":
			err = img.load_jpg_from_buffer(bytes)
		"webp":
			err = img.load_webp_from_buffer(bytes)
		"svg":
			err = img.load_svg_from_buffer(bytes, svg_scale)
		"tga":
			err = img.load_tga_from_buffer(bytes)
		"bmp":
			err = img.load_bmp_from_buffer(bytes)
	if err != OK:
		return Vector2i.ZERO
	return Vector2i(img.get_width(), img.get_height())


## 형식 머리 확인(png·jpg·webp·bmp·svg). tga는 머리 표식이 없어 길이만 본다.
static func _signature_ok(bytes: PackedByteArray, ext: String) -> bool:
	match ext:
		"png":
			return bytes.size() >= 24 and bytes.slice(0, 8) == PackedByteArray([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]) \
					and bytes.slice(12, 16).get_string_from_ascii() == "IHDR"
		"jpg", "jpeg":
			return bytes.size() >= 4 and bytes[0] == 0xFF and bytes[1] == 0xD8 and bytes[2] == 0xFF
		"webp":
			return bytes.size() >= 16 and bytes.slice(0, 4).get_string_from_ascii() == "RIFF" \
					and bytes.slice(8, 12).get_string_from_ascii() == "WEBP"
		"bmp":
			return bytes.size() >= 26 and bytes.slice(0, 2).get_string_from_ascii() == "BM"
		"svg":
			return bytes.get_string_from_utf8().contains("<svg")
		_:
			return bytes.size() >= 18


static func _be32(bytes: PackedByteArray, at: int) -> int:
	return (bytes[at] << 24) | (bytes[at + 1] << 16) | (bytes[at + 2] << 8) | bytes[at + 3]


# ------------------------------------------------------------------------------------------------ 메시
## 경로 낱말 → [분류 이름, 상한]. 낱말 = 경로를 / _ - . 로 나눈 조각(복수 s 허용, world_map은 두 조각 연속).
static func mesh_budget(rel: String) -> Array:
	var tokens: PackedStringArray = PackedStringArray()
	for seg: String in rel.to_lower().get_basename().replace("-", "_").replace(".", "_").split("/"):
		for t: String in seg.split("_", false):
			tokens.append(t)
	var joined := "_" + "_".join(tokens) + "_"
	for row: Variant in MESH_BUDGETS:
		var r: Array = row
		var kw := String(r[0])
		if joined.contains("_" + kw + "_") or joined.contains("_" + kw + "s_"):
			return [String(r[2]), int(r[1])]
	return ["unclassified", MESH_DEFAULT_BUDGET]


static func _check_model(base: String, rel: String, out: Dictionary) -> void:
	var ext := rel.get_extension().to_lower()
	var tris := -1
	if ext == "obj":
		tris = obj_triangles(FileAccess.get_file_as_string(base + rel))
	else:
		var json_text := ""
		if ext == "gltf":
			json_text = FileAccess.get_file_as_string(base + rel)
		else:
			json_text = glb_json(FileAccess.get_file_as_bytes(base + rel))
		tris = gltf_triangles(json_text)
	if tris < 0:
		_add(out, "violations", rel, 0, "MESH_UNREADABLE", "%s could not be parsed" % ext)
		return
	_judge_mesh(rel, 0, tris, out)


static func _judge_mesh(rel: String, line: int, tris: int, out: Dictionary) -> void:
	out["meshes"] = int(out["meshes"]) + 1
	var b: Array = mesh_budget(rel)
	(out["mesh_info"] as Array).append({"file": rel, "line": line, "category": String(b[0]), "triangles": tris, "budget": int(b[1])})
	if tris > int(b[1]):
		_add(out, "violations", rel, line, "MESH_OVER_BUDGET", "%d triangles > %d (%s, PERFORMANCE_PLAN §5.2)" % [tris, int(b[1]),
				String(b[0])])


## GLB 컨테이너 → 첫 청크(JSON) 글. 형식이 틀리면 "".
static func glb_json(bytes: PackedByteArray) -> String:
	if bytes.size() < 20 or bytes.slice(0, 4).get_string_from_ascii() != "glTF":
		return ""
	var chunk_len := bytes.decode_u32(12)
	if bytes.slice(16, 20).get_string_from_ascii() != "JSON" or 20 + chunk_len > bytes.size():
		return ""
	return bytes.slice(20, 20 + chunk_len).get_string_from_utf8()


## glTF JSON → 모든 메시(메시마다 한 번)의 삼각형 합. 해석 실패 = -1.
static func gltf_triangles(json_text: String) -> int:
	var parser := JSON.new()   # JSON.parse_string은 실패 때 엔진 ERROR를 남긴다 — parse()는 오류 값만 돌려준다
	if parser.parse(json_text) != OK or typeof(parser.data) != TYPE_DICTIONARY:
		return -1
	var d: Dictionary = parser.data
	var accessors: Array = d.get("accessors", []) as Array
	var total := 0
	for mesh: Variant in (d.get("meshes", []) as Array):
		if typeof(mesh) != TYPE_DICTIONARY:
			return -1
		for prim: Variant in ((mesh as Dictionary).get("primitives", []) as Array):
			if typeof(prim) != TYPE_DICTIONARY:
				return -1
			var pd: Dictionary = prim
			var mode := int(pd.get("mode", 4))
			var count := -1
			if pd.has("indices"):
				count = _accessor_count(accessors, int(pd["indices"]))
			elif typeof(pd.get("attributes")) == TYPE_DICTIONARY and (pd["attributes"] as Dictionary).has("POSITION"):
				count = _accessor_count(accessors, int((pd["attributes"] as Dictionary)["POSITION"]))
			if count < 0:
				return -1
			match mode:
				4:
					total += floori(count / 3.0)
				5, 6:
					total += maxi(count - 2, 0)
				_:
					pass   # 점·선은 삼각형 0
	return total


static func _accessor_count(accessors: Array, idx: int) -> int:
	if idx < 0 or idx >= accessors.size() or typeof(accessors[idx]) != TYPE_DICTIONARY:
		return -1
	return int((accessors[idx] as Dictionary).get("count", -1))


## OBJ 글 → 면(f) 다각형 꼭짓점 n마다 n − 2개의 삼각형.
static func obj_triangles(text: String) -> int:
	var total := 0
	for line: String in text.split("\n"):
		var s := line.strip_edges()
		if s.begins_with("f "):
			var n := s.substr(2).split(" ", false).size()
			total += maxi(n - 2, 0)
	return total


## 씬·리소스 글 안의 ArrayMesh(sub_resource 또는 gd_resource) — 섹션마다 `_surfaces`의 삼각형 합을 상한과 비교한다.
static func _check_scene_meshes(base: String, rel: String, out: Dictionary) -> void:
	var text := FileAccess.get_file_as_string(base + rel)
	if not text.contains("ArrayMesh"):
		return
	var header_re := RegEx.create_from_string("^\\[(\\w+)([^\\]]*)\\]\\s*$")
	var type_re := RegEx.create_from_string("type=\"([^\"]*)\"")
	var lines := text.split("\n")
	var resource_type := ""
	var cur_is_mesh := false
	var cur_line := 0
	var cur_text := ""
	for idx: int in range(lines.size()):
		var line: String = lines[idx]
		var h := header_re.search(line)
		if h != null and not line.begins_with("[{") and not line.begins_with("[\""):
			if cur_is_mesh:
				_judge_array_mesh(rel, cur_line, cur_text, out)
			var tm := type_re.search(h.get_string(2))
			var t := tm.get_string(1) if tm != null else ""
			if h.get_string(1) == "gd_resource":
				resource_type = t
				cur_is_mesh = false
			elif h.get_string(1) == "resource":
				cur_is_mesh = resource_type == "ArrayMesh"
			else:
				cur_is_mesh = h.get_string(1) == "sub_resource" and t == "ArrayMesh"
			cur_line = idx + 1
			cur_text = ""
			continue
		if cur_is_mesh:
			cur_text += line + "\n"
	if cur_is_mesh:
		_judge_array_mesh(rel, cur_line, cur_text, out)


static func _judge_array_mesh(rel: String, line: int, section_text: String, out: Dictionary) -> void:
	var tris := array_mesh_triangles(section_text)
	if tris < 0:
		_add(out, "warnings", rel, line, "MESH_NOT_PARSED", "ArrayMesh surfaces could not be read")
		return
	_judge_mesh(rel, line, tris, out)


## ArrayMesh 섹션 글 → 삼각형 수. 표면 사전마다 "primitive": 3일 때만 index_count(없으면 vertex_count) ÷ 3. 표면이 없으면 -1.
static func array_mesh_triangles(section_text: String) -> int:
	var surf_re := RegEx.create_from_string("\\{[^{}]*?\"primitive\"\\s*:\\s*(\\d+)[^{}]*?\\}")
	var idx_re := RegEx.create_from_string("\"index_count\"\\s*:\\s*(\\d+)")
	var vtx_re := RegEx.create_from_string("\"vertex_count\"\\s*:\\s*(\\d+)")
	var flat := section_text.replace("\n", " ")
	# 표면 사전 안의 AABB(…)·PackedByteArray(…)는 중괄호가 없어 [^{}]가 지나간다
	var matches := surf_re.search_all(flat)
	if matches.is_empty():
		return -1
	var total := 0
	for m: RegExMatch in matches:
		if int(m.get_string(1)) != 3:
			continue
		var body := m.get_string(0)
		var im := idx_re.search(body)
		var vm := vtx_re.search(body)
		var n := int(im.get_string(1)) if im != null else (int(vm.get_string(1)) if vm != null else 0)
		total += floori(n / 3.0)
	return total
