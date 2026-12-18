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
## (P6-M — PHASE6_STEP4_BRIEF 6 · D-121) 고친 것:
##   ⓐ 카메라: 색마다 바꿔 입힌 뒤 퍼즐 시작 소개(PuzzleStage의 `is_intro_playing`)가 끝나고 그 자리 카메라(리그가 든 뷰포트의 Camera3D)가
##      STILL_FRAMES 틀 동안 움직이지 않을 때까지 기다린다(상한 SETTLE_MAX_MS — 넘으면 cam_still=false로 적고 잰다). 세 장마다 카메라 변환을 적어
##      셋이 같은지(cam_same) 확인 — 다르면 INVALID. 장마다 바꾼 뒤 SHOT_FRAMES 틀을 기다린다(보드 SubViewport는 편집 중 30 Hz — 두 틀에 한 번
##      그리므로 바로 찍으면 지난 그림이 찍혀 몸 가면이 0이 됐다 — D-121의 0 px 12건).
##   ⓑ 퍼즐 상자: 보코가 보드 SubViewport(BoardViewport) 안에 있으면 그 뷰포트 카메라로 투영 → 보드 그림(BoardTexture) 화면 사각형으로 옮긴다
##      (예전 = 루트 뷰포트에 Camera3D가 없어 화면 전체로 물러남). 그림을 찾지 못하면 rect_fallback → INVALID.
##   ⓒ INVALID: 몸 가면 < MIN_BODY_PX 또는 가장자리 쌍 < MIN_PAIRS 또는 cam_same=false 또는 rect_fallback → `proposed=INVALID`(PASS·FAIL 아님) +
##      발견(mismatch, check boko_sep:invalid) — 대본이 실패로 센다.
##   ⓓ ΔE00(CIEDE2000 — Sharma·Wu·Dalal 2005, sRGB D65 → CIELAB): 가장자리 쌍의 ΔE00 중앙값 · 10번째 백분위(de_med · de_p10) +
##      몸 영역 평균색 ↔ 둘레 바닥 평균색(몸 가면에서 RING_IN~RING_OUT px 떨어진 고리, 몸 · 그림자 가면 화소 빼고 — full 그림) ΔE00(region_de) +
##      몸 영역 평균색 ↔ 같은 화소의 보코 뒤(none 그림) ΔE00(behind_de). 평균색 = 화소 Lab의 평균.

const PcContract = preload("res://tools/development/auto_playcheck/pc_contract.gd")
const COSMETICS_JSON: String = "res://core/data/progression/cosmetics.json"
const MASK_THR: float = 0.03            # 채널 차(0~1) — 이보다 크면 "보코가 바꾼 화소"
const EDGE_STEP: int = 2                # 가장자리에서 안·밖으로 2 px(테두리 섞인 화소를 피함)
const BOX_HALF: float = 0.9             # 보코 둘레 상자(m) — 몸 + 모자 + 그림자
const BOX_HEIGHT: float = 1.6
const BOX_MARGIN: int = 8
const SETTLE_FRAMES: int = 8
const SHOT_FRAMES: int = 4              # (P6-M ⓐ) 장마다 바꾼 뒤 기다리는 틀 — 보드 SubViewport 30 Hz(두 틀에 한 번)여도 두 번은 그린다
const STILL_FRAMES: int = 10            # (P6-M ⓐ) 카메라가 이만큼 연속 틀 동안 그대로면 "멈춤"
const SETTLE_MAX_MS: int = 8000
const MIN_BODY_PX: int = 300            # (P6-M ⓒ) 이보다 작은 몸 가면 = INVALID(판정할 수 없음)
const MIN_PAIRS: int = 40
const RING_IN: int = 3                  # (P6-M ⓓ) 둘레 바닥 고리 — 몸 가면에서 3~10 px(체비쇼프)
const RING_OUT: int = 10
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
		var settle: Dictionary = await _settle_camera(flow, rig)
		var got: Color = rig.call(&"get_body_color") as Color
		var want: Color = Color.html(String(row["color"])) if String(row["color"]) != "" else got
		var applied: bool = got.is_equal_approx(want) or (got - want).get_luminance() < 0.02
		var ev: Dictionary = {"type": "boko_sep", "step": sid, "world": wid, "where": where, "color": String(row["id"]),
			"hex": String(row["color"]), "applied": applied, "shadow_node": shadow != null, "cam_still": bool(settle["still"]),
			"settle_ms": int(settle["ms"]), "intro_at_start": bool(settle["intro_at_start"])}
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
		var box: Dictionary = screen_box_of(rig, (shots["full"] as Image).get_size())
		var rect: Rect2i = box["rect"] as Rect2i
		var m: Dictionary = metrics(shots["full"] as Image, shots["no_shadow"] as Image, shots["none"] as Image, rect)
		ev.merge(m)
		ev["judged"] = true
		ev["box_space"] = String(box["space"])
		ev["cam_same"] = bool(shots["cam_same"])
		var why: PackedStringArray = invalid_reasons(m, bool(shots["cam_same"]), bool(box["fallback"]))
		ev["invalid"] = why
		ev["proposed_pass"] = why.is_empty() and proposed_pass(m)
		var verdict: String = "INVALID" if not why.is_empty() else ("PASS" if bool(ev["proposed_pass"]) else "FAIL")
		ev["verdict"] = verdict
		var file: String = "shots/boko_%s_%s_%s.png" % [wid.get_slice(".", 0), where, String(row["id"]).get_slice("_", 2)]
		overlay(shots["full"] as Image, shots["no_shadow"] as Image, shots["none"] as Image, rect).save_png(String(flow.rec.out_dir).path_join(file))
		ev["file"] = file
		flow.rec.event(ev)
		if not why.is_empty():
			flow.call(&"_finding", "mismatch", sid, {"check": "boko_sep:invalid", "color": String(row["id"]), "where": where, "world": wid,
				"want": "body_px>=%d pairs>=%d cam_same rect" % [MIN_BODY_PX, MIN_PAIRS], "got": ",".join(why)})
		print(("BOKO_SEP %s %s %s body_px=%d pairs=%d dl_med=%.1f dl_p10=%.1f dl_ge15=%.2f cr_med=%.2f cr_ge3=%.2f dl_med_noshadow=%.1f region_dl=%.1f"
			+ " de_med=%.1f de_p10=%.1f region_de=%.1f behind_de=%.1f ring_px=%d shadow_px=%d box=%s cam_same=%s cam_still=%s proposed=%s%s") % [
			wid, where, String(row["id"]), int(m["body_px"]), int(m["pairs"]), float(m["dl_median"]), float(m["dl_p10"]), float(m["dl_share_ge15"]),
			float(m["cr_median"]), float(m["cr_share_ge3"]), float(m["dl_median_no_shadow"]), float(m["region_dl"]),
			float(m["de_median"]), float(m["de_p10"]), float(m["region_de"]), float(m["behind_de"]), int(m["ring_px"]), int(m["shadow_px"]),
			String(box["space"]), str(bool(shots["cam_same"])), str(bool(settle["still"])), verdict,
			("" if why.is_empty() else " invalid=" + ",".join(why))])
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


## (P6-M ⓐ) 리그를 그리는 카메라(리그가 든 뷰포트 — 허브 = 루트, 퍼즐 = 보드 SubViewport)
static func camera_of(rig: Node3D) -> Camera3D:
	var vp: Viewport = rig.get_viewport() if rig != null and rig.is_inside_tree() else null
	return vp.get_camera_3d() if vp != null else null


## (P6-M ⓐ) 리그 위쪽에서 시작 소개를 아는 노드(퍼즐 = PuzzleStage의 `is_intro_playing`). 없으면 null(허브)
static func _intro_owner(rig: Node3D) -> Node:
	var n: Node = rig.get_parent() if rig != null else null
	while n != null:
		if n.has_method(&"is_intro_playing") and n.has_method(&"get_camera_rig"):
			return n
		n = n.get_parent()
	return null


## (P6-M ⓐ) 소개가 끝나고 카메라가 STILL_FRAMES 틀 동안 그대로일 때까지(상한 SETTLE_MAX_MS) → {still, ms, intro_at_start}
static func _settle_camera(flow: Object, rig: Node3D) -> Dictionary:
	var owner: Node = _intro_owner(rig)
	var intro0: bool = owner != null and bool(owner.call(&"is_intro_playing"))
	var t0: int = Time.get_ticks_msec()
	var cam: Camera3D = camera_of(rig)
	var last: Transform3D = cam.global_transform if cam != null else Transform3D.IDENTITY
	var still: int = 0
	while Time.get_ticks_msec() - t0 < SETTLE_MAX_MS:
		await flow.frames(1)
		cam = camera_of(rig)
		var now: Transform3D = cam.global_transform if cam != null else Transform3D.IDENTITY
		var intro: bool = owner != null and is_instance_valid(owner) and bool(owner.call(&"is_intro_playing"))
		still = still + 1 if (not intro and now.is_equal_approx(last)) else 0
		last = now
		if still >= STILL_FRAMES:
			return {"still": true, "ms": Time.get_ticks_msec() - t0, "intro_at_start": intro0}
	return {"still": false, "ms": Time.get_ticks_msec() - t0, "intro_at_start": intro0}


## 멈춘 같은 장면을 세 장(full · no_shadow · none) + 장마다 카메라 변환이 같은가(cam_same). 그림이 없으면 빈 사전
static func _three_frames(flow: Object, rig: Node3D, shadow: Node3D) -> Dictionary:
	if not bool(flow.get(&"can_capture")):
		return {}
	var scale: float = Engine.time_scale
	Engine.time_scale = 0.0
	await flow.frames(SHOT_FRAMES)
	var out: Dictionary = {}
	var cams: Array[Transform3D] = []
	cams.append(_cam_xf(rig))
	out["full"] = await flow.capture()
	if shadow != null:
		shadow.visible = false
	var casters: Dictionary = {}                          # 해 그림자(그림자 지도)도 끈다 — 몸 가면에 땅 그림자가 섞이지 않게
	for g: Node in rig.find_children("*", "GeometryInstance3D", true, false):
		casters[g] = (g as GeometryInstance3D).cast_shadow
		(g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	await flow.frames(SHOT_FRAMES)
	cams.append(_cam_xf(rig))
	out["no_shadow"] = await flow.capture()
	rig.visible = false
	await flow.frames(SHOT_FRAMES)
	cams.append(_cam_xf(rig))
	out["none"] = await flow.capture()
	cams.append(_cam_xf(rig))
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
	var same: bool = true
	for c: Transform3D in cams:
		same = same and c.is_equal_approx(cams[0])
	out["cam_same"] = same
	return out


static func _cam_xf(rig: Node3D) -> Transform3D:
	var cam: Camera3D = camera_of(rig)
	return cam.global_transform if cam != null else Transform3D.IDENTITY


## (P6-M ⓑ) 보코 둘레 상자를 화면 그림 px로 → {rect, fallback, space(root|board|none)}. 리그가 보드 SubViewport 안이면 그 카메라로 투영해
## 보드 그림(BoardTexture — SubViewport 그림을 보드 사각형에 늘려 그림) 화면 자리로 옮기고 보드 사각형으로 자른다
static func screen_box_of(rig: Node3D, size: Vector2i) -> Dictionary:
	var whole := {"rect": Rect2i(Vector2i.ZERO, size), "fallback": true, "space": "none"}
	var vp: Viewport = rig.get_viewport() if rig != null and rig.is_inside_tree() else null
	if vp == null:
		return whole
	var root: Viewport = rig.get_window()                 # 루트 창(보드 SubViewport 안 노드도 바깥 창을 돌려준다)
	if vp == root:
		var r0: Rect2i = screen_box(vp, rig, size)
		return {"rect": r0, "fallback": vp.get_camera_3d() == null or r0 == Rect2i(Vector2i.ZERO, size), "space": "root"}
	var cam: Camera3D = vp.get_camera_3d()
	var host: Control = vp.get_parent() as Control
	var tex: Control = host.get_node_or_null(^"BoardTexture") as Control if host != null else null
	if tex == null:
		tex = host
	if cam == null or tex == null or not (vp is SubViewport):
		return whole
	var span: Rect2 = _project_box(cam, rig.global_position)
	if span.size == Vector2.ZERO:
		return whole
	var sv: Vector2 = Vector2((vp as SubViewport).size)
	var sc := Vector2(tex.size.x / maxf(1.0, sv.x), tex.size.y / maxf(1.0, sv.y))     # SubViewport px → 보드 그림 지역 좌표
	var xf: Transform2D = tex.get_global_transform_with_canvas()
	var a: Vector2 = xf * (span.position * sc)
	var b: Vector2 = xf * (span.end * sc)
	var t0: Vector2 = xf * Vector2.ZERO
	var t1: Vector2 = xf * tex.size
	var vsize: Vector2 = root.get_visible_rect().size
	var k := Vector2(float(size.x) / maxf(1.0, vsize.x), float(size.y) / maxf(1.0, vsize.y))   # 루트 논리 px → 그림 px
	var lo: Vector2 = a.min(b) * k
	var hi: Vector2 = a.max(b) * k
	var r := Rect2i(Vector2i(int(lo.x) - BOX_MARGIN, int(lo.y) - BOX_MARGIN), Vector2i(int(hi.x - lo.x) + 2 * BOX_MARGIN, int(hi.y - lo.y) + 2 * BOX_MARGIN))
	var board := Rect2i(Vector2i(t0.min(t1) * k), Vector2i((t1 - t0).abs() * k))
	r = r.intersection(board).intersection(Rect2i(Vector2i.ZERO, size))
	return {"rect": r, "fallback": r.size.x <= 0 or r.size.y <= 0, "space": "board"}


## 리그 자리 ± BOX_HALF · 높이 0~BOX_HEIGHT를 cam으로 투영한 범위(그 뷰포트 좌표). 모두 카메라 뒤면 빈 Rect2
static func _project_box(cam: Camera3D, p: Vector3) -> Rect2:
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
		return Rect2()
	return Rect2(lo, hi - lo)


## 보코 둘레 상자(리그 자리 ± BOX_HALF · 높이 0~BOX_HEIGHT를 카메라로 투영 + 여백, 그림 안으로 자름)
static func screen_box(vp: Viewport, rig: Node3D, size: Vector2i) -> Rect2i:
	var cam: Camera3D = vp.get_camera_3d() if vp != null else null
	if cam == null:
		return Rect2i(Vector2i.ZERO, size)
	var span: Rect2 = _project_box(cam, rig.global_position)
	if span.size == Vector2.ZERO:
		return Rect2i(Vector2i.ZERO, size)
	var lo: Vector2 = span.position
	var hi: Vector2 = span.end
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


## (P6-M ⓓ) sRGB(D65) → CIELAB(Vector3 L, a, b) — XYZ 행렬 = IEC 61966-2-1, 백색점 D65(0.95047, 1, 1.08883)
static func lab(c: Color) -> Vector3:
	var r: float = srgb_to_linear(c.r)
	var g: float = srgb_to_linear(c.g)
	var b: float = srgb_to_linear(c.b)
	var x: float = (0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / 0.95047
	var y: float = 0.2126729 * r + 0.7151522 * g + 0.0721750 * b
	var z: float = (0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / 1.08883
	var fx: float = _lab_f(x)
	var fy: float = _lab_f(y)
	var fz: float = _lab_f(z)
	return Vector3(116.0 * fy - 16.0, 500.0 * (fx - fy), 200.0 * (fy - fz))


static func _lab_f(t: float) -> float:
	return pow(t, 1.0 / 3.0) if t > 216.0 / 24389.0 else (24389.0 / 27.0 * t + 16.0) / 116.0


## (P6-M ⓓ) CIEDE2000 색차(kL = kC = kH = 1 — Sharma·Wu·Dalal 2005). 입력 = Lab
static func de2000(p: Vector3, q: Vector3) -> float:
	var c1: float = sqrt(p.y * p.y + p.z * p.z)
	var c2: float = sqrt(q.y * q.y + q.z * q.z)
	var cb7: float = pow((c1 + c2) / 2.0, 7.0)
	var g: float = 0.5 * (1.0 - sqrt(cb7 / (cb7 + 6103515625.0)))          # 25^7
	var a1: float = (1.0 + g) * p.y
	var a2: float = (1.0 + g) * q.y
	var c1p: float = sqrt(a1 * a1 + p.z * p.z)
	var c2p: float = sqrt(a2 * a2 + q.z * q.z)
	var h1: float = 0.0 if (a1 == 0.0 and p.z == 0.0) else fposmod(rad_to_deg(atan2(p.z, a1)), 360.0)
	var h2: float = 0.0 if (a2 == 0.0 and q.z == 0.0) else fposmod(rad_to_deg(atan2(q.z, a2)), 360.0)
	var dl: float = q.x - p.x
	var dc: float = c2p - c1p
	var dh: float = 0.0
	if c1p * c2p != 0.0:
		dh = h2 - h1
		if dh > 180.0:
			dh -= 360.0
		elif dh < -180.0:
			dh += 360.0
	var dhh: float = 2.0 * sqrt(c1p * c2p) * sin(deg_to_rad(dh / 2.0))
	var lbar: float = (p.x + q.x) / 2.0
	var cbar: float = (c1p + c2p) / 2.0
	var hbar: float = h1 + h2
	if c1p * c2p != 0.0:
		if absf(h1 - h2) <= 180.0:
			hbar = (h1 + h2) / 2.0
		elif h1 + h2 < 360.0:
			hbar = (h1 + h2 + 360.0) / 2.0
		else:
			hbar = (h1 + h2 - 360.0) / 2.0
	var t: float = 1.0 - 0.17 * cos(deg_to_rad(hbar - 30.0)) + 0.24 * cos(deg_to_rad(2.0 * hbar)) \
		+ 0.32 * cos(deg_to_rad(3.0 * hbar + 6.0)) - 0.20 * cos(deg_to_rad(4.0 * hbar - 63.0))
	var dtheta: float = 30.0 * exp(-pow((hbar - 275.0) / 25.0, 2.0))
	var cbar7: float = pow(cbar, 7.0)
	var rc: float = 2.0 * sqrt(cbar7 / (cbar7 + 6103515625.0))
	var l50: float = (lbar - 50.0) * (lbar - 50.0)
	var sl: float = 1.0 + 0.015 * l50 / sqrt(20.0 + l50)
	var sc: float = 1.0 + 0.045 * cbar
	var sh: float = 1.0 + 0.015 * cbar * t
	var rt: float = -sin(deg_to_rad(2.0 * dtheta)) * rc
	var x: float = dl / sl
	var y: float = dc / sc
	var z: float = dhh / sh
	return sqrt(maxf(0.0, x * x + y * y + z * z + rt * y * z))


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
	var des := PackedFloat32Array()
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
				des.append(de2000(lab(ci), lab(co)))
				break
	dls.sort()
	crs.sort()
	des.sort()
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
		"cr_share_ge3": snappedf(float(ge_cr) / float(maxi(1, n)), 0.01), "de_median": snappedf(_pct(des, 0.5), 0.1),
		"de_p10": snappedf(_pct(des, 0.1), 0.1)}


## 세 그림 → 숫자 전부(머리 주석 ①②③)
static func metrics(full: Image, no_shadow: Image, none: Image, rect: Rect2i) -> Dictionary:
	var body: PackedByteArray = diff_mask(no_shadow, none, rect)
	var all: PackedByteArray = diff_mask(full, none, rect)
	var body_px: int = 0
	var shadow_px: int = 0
	var sum_in: float = 0.0
	var sum_behind: float = 0.0
	var lab_in := Vector3.ZERO
	var lab_behind := Vector3.ZERO
	var lab_ring := Vector3.ZERO
	var ring_px: int = 0
	var near: PackedByteArray = dilate(body, rect.size, RING_OUT)
	var core: PackedByteArray = dilate(body, rect.size, RING_IN)
	for y: int in range(rect.size.y):
		for x: int in range(rect.size.x):
			var i: int = y * rect.size.x + x
			var px := rect.position + Vector2i(x, y)
			if body[i] != 0:
				body_px += 1
				var cf: Color = full.get_pixelv(px)
				var cn: Color = none.get_pixelv(px)
				sum_in += lstar(cf)
				sum_behind += lstar(cn)
				lab_in += lab(cf)
				lab_behind += lab(cn)
			elif all[i] != 0:
				shadow_px += 1
			elif near[i] != 0 and core[i] == 0:
				ring_px += 1
				lab_ring += lab(full.get_pixelv(px))
	var e_full: Dictionary = edge_pairs(body, rect, full)
	var e_ns: Dictionary = edge_pairs(body, rect, no_shadow)
	var out: Dictionary = {"rect": [rect.position.x, rect.position.y, rect.size.x, rect.size.y], "body_px": body_px, "shadow_px": shadow_px,
		"region_dl": snappedf((sum_in - sum_behind) / float(maxi(1, body_px)), 0.1),
		"body_lstar": snappedf(sum_in / float(maxi(1, body_px)), 0.1), "behind_lstar": snappedf(sum_behind / float(maxi(1, body_px)), 0.1)}
	out.merge(e_full)
	out["dl_median_no_shadow"] = e_ns["dl_median"]
	out["dl_p10_no_shadow"] = e_ns["dl_p10"]
	out["de_median_no_shadow"] = e_ns["de_median"]
	out["ring_px"] = ring_px
	var mi: Vector3 = lab_in / float(maxi(1, body_px))
	out["region_de"] = snappedf(de2000(mi, lab_ring / float(ring_px)), 0.1) if body_px > 0 and ring_px > 0 else 0.0
	out["behind_de"] = snappedf(de2000(mi, lab_behind / float(body_px)), 0.1) if body_px > 0 else 0.0
	return out


## (P6-M ⓓ) 가면 팽창(체비쇼프 반지름 r — 가로·세로 두 번, 누적합)
static func dilate(m: PackedByteArray, size: Vector2i, r: int) -> PackedByteArray:
	var w: int = size.x
	var h: int = size.y
	var tmp := PackedByteArray()
	tmp.resize(w * h)
	var out := PackedByteArray()
	out.resize(w * h)
	var acc := PackedInt32Array()
	for y: int in range(h):
		acc.resize(w + 1)
		acc[0] = 0
		for x: int in range(w):
			acc[x + 1] = acc[x] + (1 if m[y * w + x] != 0 else 0)
		for x2: int in range(w):
			tmp[y * w + x2] = 1 if acc[mini(w, x2 + r + 1)] - acc[maxi(0, x2 - r)] > 0 else 0
	for x3: int in range(w):
		acc.resize(h + 1)
		acc[0] = 0
		for y2: int in range(h):
			acc[y2 + 1] = acc[y2] + int(tmp[y2 * w + x3])
		for y3: int in range(h):
			out[y3 * w + x3] = 1 if acc[mini(h, y3 + r + 1)] - acc[maxi(0, y3 - r)] > 0 else 0
	return out


## (P6-M ⓒ) 판정할 수 없는 까닭(빈 = 판정 가능): 몸 가면 작음 · 쌍 적음 · 세 장 카메라 다름 · 상자를 찾지 못함
static func invalid_reasons(m: Dictionary, cam_same: bool, rect_fallback: bool) -> PackedStringArray:
	var why := PackedStringArray()
	if int(m.get("body_px", 0)) < MIN_BODY_PX:
		why.append("body_px<%d" % MIN_BODY_PX)
	if int(m.get("pairs", 0)) < MIN_PAIRS:
		why.append("pairs<%d" % MIN_PAIRS)
	if not cam_same:
		why.append("camera_moved")
	if rect_fallback:
		why.append("rect_fallback")
	return why


## 제안 문턱(머리 주석 — 판정 아님): 가장자리 |ΔL*| 중앙값 ≥ 15 그리고 10번째 백분위 ≥ 5(쌍이 있어야)
static func proposed_pass(m: Dictionary) -> bool:
	return int(m.get("pairs", 0)) > 0 and float(m.get("dl_median", 0.0)) >= PROPOSED_MEDIAN_DL and float(m.get("dl_p10", 0.0)) >= PROPOSED_P10_DL


## 확인용 그림: 상자 안 full 그림 + 몸 가면 테두리(자홍) · 상자 테두리(노랑)
static func overlay(full: Image, no_shadow: Image, none: Image, rect: Rect2i) -> Image:
	if rect.size.x <= 0 or rect.size.y <= 0:
		return full.duplicate() as Image
	var img: Image = full.get_region(rect)
	img.convert(Image.FORMAT_RGB8)
	var body: PackedByteArray = diff_mask(no_shadow, none, rect)
	for y0: int in range(rect.size.y):
		for x0: int in range(rect.size.x):
			if _at(body, rect, x0, y0) != 0 and (_at(body, rect, x0 + 1, y0) == 0 or _at(body, rect, x0 - 1, y0) == 0
					or _at(body, rect, x0, y0 + 1) == 0 or _at(body, rect, x0, y0 - 1) == 0):
				img.set_pixel(x0, y0, Color.MAGENTA)
	var body_rect := Rect2i(Vector2i.ZERO, rect.size)
	for x: int in range(body_rect.size.x):
		img.set_pixel(x, 0, Color.YELLOW)
		img.set_pixel(x, body_rect.size.y - 1, Color.YELLOW)
	for y: int in range(body_rect.size.y):
		img.set_pixel(0, y, Color.YELLOW)
		img.set_pixel(body_rect.size.x - 1, y, Color.YELLOW)
	return img
