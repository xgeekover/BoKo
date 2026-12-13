extends RefCounted
## [BUG-0064 실측 — class_name 없음, preload로 쓴다] (P6-D — PHASE6_STEP3_BRIEF §3 6 · Q-AR-1 · D-114) **보코 몸이 타일 윗면에서 실제 화면에 얼마나
## 갈라져 보이는가**를 잰다. GAME_DESIGN §7.5 규칙 ②("body_color는 네 월드 tile_top과 명도 차 ≥ 25 L*")는 색 값끼리의 차라 정본 몸 색이 하나도 지키지
## 못한다(계산 — BUG-0064). 실제 화면에는 조명 · 그늘 · 바닥 그림자(BlobShadow) · 얼굴판 · 색상 차가 더해지므로, 렌더된 그림에서 **보코 실루엣 가장자리의
## 안팎 명도 차**를 잰다. 걸음 `boko_sep`(p6_steps가 넘김 — 대본 `p6_boko`, p6_plans) · 숫자 몸통은 정적 함수(합성 그림 자가 시험 `boko_sep_check.gd`).
## 방법(같은 틀 — Engine.time_scale = 0으로 멈춘 채 세 장):
##   full = 보이는 그대로 · no_shadow = 바닥 그림자(BlobShadow) 숨김 + 리그 메시 해 그림자 끔 · none = 리그 전체 숨김(꾸미기 포함) →
##   몸 가면 = diff(no_shadow, none)(몸 · 꾸미기 · 얼굴판 화소만) · 그림자 가면 = diff(full, none) − 몸. 차 문턱 = 채널 차 최대 > MASK_THR. 재는 곳 = 보코 둘레 상자(리그 자리 ± BOX_HALF m를 카메라로 투영 + 여백)만.
##   ① 가장자리 표본 쌍: 몸 가면 테두리 화소마다 가면 밖 4-이웃 방향 d로 안 = p − d·EDGE_STEP(가면 안) · 밖 = p + d·EDGE_STEP(가면 밖)을 full 그림에서 —
##      |ΔL*|(CIE L*, D65) · WCAG 대비(상대 휘도 — 1.4.11 비텍스트 3:1). 중앙값 · 10번째 백분위 · |ΔL*| ≥ 15 몫 · 대비 ≥ 3 몫.
##   ② 그림자 몫: 같은 쌍을 no_shadow 그림에서(그림자가 없을 때) — 두 값의 차 = 바닥 그림자가 더한 분리.
##   ③ 몸 ↔ 그 뒤: 몸 가면 화소의 평균 L*(full) − 같은 화소의 평균 L*(none — 보코가 가리던 타일·배경) = 영역 명도 차.
## 몸 색 = Core 카탈로그 cosmetics.json slot body_color 전부(기본 = source default가 첫째) — 리그 공개 apply_cosmetics({body_color: visual})로 바꿔 입히고
##   get_body_color로 확인(저장을 바꾸지 않는다 — 렌더 실측 도구, 게임 흐름 시험 아님) → 끝나면 빈 꾸미기(시작 견본 = 기본 산호색 · 꾸미기 없음)로 되돌림.
## headless(그림 없음)는 숫자 없이 흐름만(리그 찾기 · 색 바꿔 입히기 · 숨김·되돌림)을 밟고 `judged=false` 사건 — 숫자는 창 실행 몫(창 확인 대기).
## 출력: 사건 {"type": "boko_sep", world, where, color, judged, …숫자} · 표준 출력 `BOKO_SEP <world> <where> <color> …` · 가면 겹친 그림 shots/boko_*.png.
## 제안 문턱(PROPOSED — 판정 아님, 메모 PHASE6_NOTES_D BUG-0064 절): 가장자리 |ΔL*| 중앙값 ≥ 15 그리고 10번째 백분위 ≥ 5.

const PcContract = preload("res://tools/development/auto_playcheck/pc_contract.gd")
const COSMETICS_JSON: String = "res://core/data/progression/cosmetics.json"
const MASK_THR: float = 0.03            # 채널 차(0~1) — 이보다 크면 "보코가 바꾼 화소"
const EDGE_STEP: int = 2                # 가장자리에서 안·밖으로 2 px(테두리 섞인 화소를 피함)
const BOX_HALF: float = 0.9             # 보코 둘레 상자(m) — 몸 + 모자 + 그림자
const BOX_HEIGHT: float = 1.6
const BOX_MARGIN: int = 8
const SETTLE_FRAMES: int = 8
const PROPOSED_MEDIAN_DL: float = 15.0
const PROPOSED_P10_DL: float = 5.0
const DL_SHARE_AT: float = 15.0
const CR_SHARE_AT: float = 3.0


## Core 카탈로그의 몸 색(slot body_color) — [{id, color(#hex), visual}], 기본(source default) 첫째
static func body_colors() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var cat: Variant = JSON.parse_string(FileAccess.get_file_as_string(COSMETICS_JSON))
	for c: Variant in ((cat as Dictionary).get("cosmetics", []) as Array if cat is Dictionary else []):
		var d: Dictionary = c as Dictionary
		if String(d.get("slot", "")) != "body_color" or not (d.get("visual", null) is Dictionary):
			continue
		var row: Dictionary = {"id": String(d.get("cosmetic_id", "")), "color": String((d["visual"] as Dictionary).get("color", "")),
			"visual": d["visual"], "default": String(d.get("source", "")) == "default"}
		if bool(row["default"]):
			out.push_front(row)
		else:
			out.append(row)
	return out


# ================================================================================================ 걸음(p6_steps가 넘김)
## step = {"where": hub|puzzle, "world": id}. rig = 그 자리 보코 리그(p6_steps._rig). → 끝까지 했는가
static func measure(flow: Object, step: Dictionary, rig: Node3D) -> bool:
	var sid: String = String(step.get("id", ""))
	var where: String = String(step.get("where", ""))
	var wid: String = String(step.get("world", ""))
	if rig == null or not rig.has_method(&"apply_cosmetics") or not rig.has_method(&"get_body_color"):
		flow.call(&"_finding", "stuck", sid, {"reason": "no Boko rig with apply_cosmetics/get_body_color", "where": where})
		return false
	var shadow: Node3D = _shadow_of(rig)
	var colors: Array[Dictionary] = body_colors()
	var rows: int = 0
	for row: Dictionary in colors:
		rig.call(&"apply_cosmetics", {"body_color": row["visual"]})
		await flow.frames(SETTLE_FRAMES)
		var got: Color = rig.call(&"get_body_color") as Color
		var want: Color = Color.html(String(row["color"])) if String(row["color"]) != "" else got
		var applied: bool = got.is_equal_approx(want) or (got - want).get_luminance() < 0.02
		var ev: Dictionary = {"type": "boko_sep", "step": sid, "world": wid, "where": where, "color": String(row["id"]),
			"hex": String(row["color"]), "applied": applied, "shadow_node": shadow != null}
		if not applied:
			flow.call(&"_finding", "mismatch", sid, {"check": "boko_sep:apply", "want": String(row["color"]), "got": got.to_html(false)})
			rig.call(&"apply_cosmetics", {})
			return false
		var shots: Dictionary = await _three_frames(flow, rig, shadow)
		if shots.is_empty():
			ev["judged"] = false
			ev["note"] = "no picture (headless or the window cannot draw) — 창 확인 대기"
			flow.rec.event(ev)
			print("BOKO_SEP %s %s %s judged=false applied=%s" % [wid, where, String(row["id"]), str(applied)])
			rows += 1
			continue
		var rect: Rect2i = screen_box(flow.tree.root as Viewport, rig, (shots["full"] as Image).get_size())
		var m: Dictionary = metrics(shots["full"] as Image, shots["no_shadow"] as Image, shots["none"] as Image, rect)
		ev.merge(m)
		ev["judged"] = true
		ev["proposed_pass"] = proposed_pass(m)
		var file: String = "shots/boko_%s_%s_%s.png" % [wid.get_slice(".", 0), where, String(row["id"]).get_slice("_", 2)]
		overlay(shots["full"] as Image, m, rect).save_png(String(flow.rec.out_dir).path_join(file))
		ev["file"] = file
		flow.rec.event(ev)
		print("BOKO_SEP %s %s %s body_px=%d pairs=%d dl_med=%.1f dl_p10=%.1f dl_ge15=%.2f cr_med=%.2f cr_ge3=%.2f dl_med_noshadow=%.1f region_dl=%.1f proposed=%s" % [
			wid, where, String(row["id"]), int(m["body_px"]), int(m["pairs"]), float(m["dl_median"]), float(m["dl_p10"]), float(m["dl_share_ge15"]),
			float(m["cr_median"]), float(m["cr_share_ge3"]), float(m["dl_median_no_shadow"]), float(m["region_dl"]),
			"PASS" if bool(ev["proposed_pass"]) else "FAIL"])
		rows += 1
	rig.call(&"apply_cosmetics", {})                     # 시작 견본 = 꾸미기 없음(기본 산호색)
	await flow.frames(2)
	return rows == colors.size()


## 바닥 그림자 노드(리그 바로 아래 자식 — 이름은 pc_contract RIG_NODES)
static func _shadow_of(rig: Node3D) -> Node3D:
	for ch: Node in rig.get_children():
		if String(ch.name) == String(PcContract.RIG_NODES[0]) and ch is Node3D:
			return ch as Node3D
	return null


## 멈춘 같은 장면을 세 장(full · no_shadow · none). 그림이 없으면 빈 사전
static func _three_frames(flow: Object, rig: Node3D, shadow: Node3D) -> Dictionary:
	if not bool(flow.get(&"can_capture")):
		return {}
	var scale: float = Engine.time_scale
	Engine.time_scale = 0.0
	await flow.frames(3)
	var out: Dictionary = {}
	out["full"] = await flow.capture()
	if shadow != null:
		shadow.visible = false
	var casters: Dictionary = {}                          # 해 그림자(그림자 지도)도 끈다 — 몸 가면에 땅 그림자가 섞이지 않게
	for g: Node in rig.find_children("*", "GeometryInstance3D", true, false):
		casters[g] = (g as GeometryInstance3D).cast_shadow
		(g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	out["no_shadow"] = await flow.capture()
	rig.visible = false
	out["none"] = await flow.capture()
	rig.visible = true
	for g2: Variant in casters.keys():
		if is_instance_valid(g2):
			(g2 as GeometryInstance3D).cast_shadow = casters[g2] as GeometryInstance3D.ShadowCastingSetting
	if shadow != null:
		shadow.visible = true
	Engine.time_scale = scale
	for k: String in ["full", "no_shadow", "none"]:
		if out[k] == null:
			return {}
	return out


## 보코 둘레 상자(리그 자리 ± BOX_HALF · 높이 0~BOX_HEIGHT를 카메라로 투영 + 여백, 그림 안으로 자름)
static func screen_box(vp: Viewport, rig: Node3D, size: Vector2i) -> Rect2i:
	var cam: Camera3D = vp.get_camera_3d() if vp != null else null
	if cam == null:
		return Rect2i(Vector2i.ZERO, size)
	var p: Vector3 = rig.global_position
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for dx: float in [-BOX_HALF, BOX_HALF]:
		for dz: float in [-BOX_HALF, BOX_HALF]:
			for dy: float in [0.0, BOX_HEIGHT]:
				var q: Vector3 = p + Vector3(dx, dy, dz)
				if cam.is_position_behind(q):
					continue
				var s: Vector2 = cam.unproject_position(q)
				lo = lo.min(s)
				hi = hi.max(s)
	if lo.x == INF:
		return Rect2i(Vector2i.ZERO, size)
	var vsize: Vector2 = vp.get_visible_rect().size
	var k := Vector2(float(size.x) / maxf(1.0, vsize.x), float(size.y) / maxf(1.0, vsize.y))   # 논리 px → 그림 px
	var r := Rect2i(Vector2i(int(lo.x * k.x) - BOX_MARGIN, int(lo.y * k.y) - BOX_MARGIN),
			Vector2i(int((hi.x - lo.x) * k.x) + 2 * BOX_MARGIN, int((hi.y - lo.y) * k.y) + 2 * BOX_MARGIN))
	return r.intersection(Rect2i(Vector2i.ZERO, size))


# ================================================================================================ 숫자(정적 — 합성 그림 자가 시험)
static func srgb_to_linear(v: float) -> float:
	return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)


static func rel_lum(c: Color) -> float:
	return 0.2126 * srgb_to_linear(c.r) + 0.7152 * srgb_to_linear(c.g) + 0.0722 * srgb_to_linear(c.b)


## CIE L*(D65 — Y = 상대 휘도)
static func lstar(c: Color) -> float:
	var y: float = rel_lum(c)
	var f: float = pow(y, 1.0 / 3.0) if y > 216.0 / 24389.0 else (24389.0 / 27.0 * y + 16.0) / 116.0
	return 116.0 * f - 16.0


static func contrast(a: Color, b: Color) -> float:
	var la: float = rel_lum(a)
	var lb: float = rel_lum(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


static func _diff(a: Color, b: Color) -> float:
	return maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b)))


## 가면(상자 안 — 행 우선 바이트 1/0): a와 b가 MASK_THR보다 다른 화소
static func diff_mask(a: Image, b: Image, rect: Rect2i) -> PackedByteArray:
	var m := PackedByteArray()
	m.resize(rect.size.x * rect.size.y)
	for y: int in range(rect.size.y):
		for x: int in range(rect.size.x):
			var px: Vector2i = rect.position + Vector2i(x, y)
			m[y * rect.size.x + x] = 1 if _diff(a.get_pixelv(px), b.get_pixelv(px)) > MASK_THR else 0
	return m


static func _at(m: PackedByteArray, rect: Rect2i, x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= rect.size.x or y >= rect.size.y:
		return 0
	return m[y * rect.size.x + x]


static func _pct(sorted: PackedFloat32Array, q: float) -> float:
	if sorted.is_empty():
		return 0.0
	return sorted[clampi(int(round(q * float(sorted.size() - 1))), 0, sorted.size() - 1)]


## 가장자리 표본 쌍(머리 주석 ①): body 가면의 테두리 → img에서 안·밖 표본의 |ΔL*| · 대비
static func edge_pairs(body: PackedByteArray, rect: Rect2i, img: Image) -> Dictionary:
	var dls := PackedFloat32Array()
	var crs := PackedFloat32Array()
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for y: int in range(rect.size.y):
		for x: int in range(rect.size.x):
			if _at(body, rect, x, y) == 0:
				continue
			for d: Vector2i in dirs:
				if _at(body, rect, x + d.x, y + d.y) != 0:
					continue
				var inn := Vector2i(x, y) - d * EDGE_STEP
				var out := Vector2i(x, y) + d * EDGE_STEP
				if _at(body, rect, inn.x, inn.y) == 0 or _at(body, rect, out.x, out.y) != 0:
					continue
				if out.x < 0 or out.y < 0 or out.x >= rect.size.x or out.y >= rect.size.y:
					continue
				var ci: Color = img.get_pixelv(rect.position + inn)
				var co: Color = img.get_pixelv(rect.position + out)
				dls.append(absf(lstar(ci) - lstar(co)))
				crs.append(contrast(ci, co))
				break
	dls.sort()
	crs.sort()
	var ge_dl: int = 0
	var ge_cr: int = 0
	for v: float in dls:
		if v >= DL_SHARE_AT:
			ge_dl += 1
	for v2: float in crs:
		if v2 >= CR_SHARE_AT:
			ge_cr += 1
	var n: int = dls.size()
	return {"pairs": n, "dl_median": snappedf(_pct(dls, 0.5), 0.1), "dl_p10": snappedf(_pct(dls, 0.1), 0.1),
		"dl_share_ge15": snappedf(float(ge_dl) / float(maxi(1, n)), 0.01), "cr_median": snappedf(_pct(crs, 0.5), 0.01),
		"cr_share_ge3": snappedf(float(ge_cr) / float(maxi(1, n)), 0.01)}


## 세 그림 → 숫자 전부(머리 주석 ①②③)
static func metrics(full: Image, no_shadow: Image, none: Image, rect: Rect2i) -> Dictionary:
	var body: PackedByteArray = diff_mask(no_shadow, none, rect)
	var all: PackedByteArray = diff_mask(full, none, rect)
	var body_px: int = 0
	var shadow_px: int = 0
	var sum_in: float = 0.0
	var sum_behind: float = 0.0
	for y: int in range(rect.size.y):
		for x: int in range(rect.size.x):
			var i: int = y * rect.size.x + x
			if body[i] != 0:
				body_px += 1
				sum_in += lstar(full.get_pixelv(rect.position + Vector2i(x, y)))
				sum_behind += lstar(none.get_pixelv(rect.position + Vector2i(x, y)))
			elif all[i] != 0:
				shadow_px += 1
	var e_full: Dictionary = edge_pairs(body, rect, full)
	var e_ns: Dictionary = edge_pairs(body, rect, no_shadow)
	var out: Dictionary = {"rect": [rect.position.x, rect.position.y, rect.size.x, rect.size.y], "body_px": body_px, "shadow_px": shadow_px,
		"region_dl": snappedf((sum_in - sum_behind) / float(maxi(1, body_px)), 0.1),
		"body_lstar": snappedf(sum_in / float(maxi(1, body_px)), 0.1), "behind_lstar": snappedf(sum_behind / float(maxi(1, body_px)), 0.1)}
	out.merge(e_full)
	out["dl_median_no_shadow"] = e_ns["dl_median"]
	out["dl_p10_no_shadow"] = e_ns["dl_p10"]
	return out


## 제안 문턱(머리 주석 — 판정 아님): 가장자리 |ΔL*| 중앙값 ≥ 15 그리고 10번째 백분위 ≥ 5(쌍이 있어야)
static func proposed_pass(m: Dictionary) -> bool:
	return int(m.get("pairs", 0)) > 0 and float(m.get("dl_median", 0.0)) >= PROPOSED_MEDIAN_DL and float(m.get("dl_p10", 0.0)) >= PROPOSED_P10_DL


## 확인용 그림: 상자 안 full 그림 + 몸 가면 테두리(자홍) · 상자 테두리(노랑)
static func overlay(full: Image, m: Dictionary, rect: Rect2i) -> Image:
	var img: Image = full.get_region(rect)
	img.convert(Image.FORMAT_RGB8)
	var body_rect := Rect2i(Vector2i.ZERO, rect.size)
	for x: int in range(body_rect.size.x):
		img.set_pixel(x, 0, Color.YELLOW)
		img.set_pixel(x, body_rect.size.y - 1, Color.YELLOW)
	for y: int in range(body_rect.size.y):
		img.set_pixel(0, y, Color.YELLOW)
		img.set_pixel(body_rect.size.x - 1, y, Color.YELLOW)
	var _unused: Dictionary = m
	return img
