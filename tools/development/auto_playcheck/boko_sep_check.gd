extends SceneTree
## [BUG-0064 실측 도구 자가 시험 — 창 없이] (P6-D) boko_sep.gd의 숫자 몸통을 합성 그림으로 확인한다(렌더 없이 — 창 확인 대기 동안 headless로 도는 몫):
##   ① 같은 명도의 몸·바닥(색만 다름) → 가장자리 |ΔL*| ≈ 0 · 제안 문턱 FAIL  ② 명도 차가 큰 몸·바닥 → |ΔL*| = 계산값 · PASS
##   ③ 바닥 그림자 고리 → full 그림 가장자리 차 > no_shadow 그림 가장자리 차(그림자 몫이 숫자로 잡힘)  ④ 카탈로그 몸 색 = 5개 · 기본(산호) 첫째
##   ⑤ 정본 규칙 ②(색 값 ΔL* ≥ 25) 계산 재현: 산호 #FF7A59 ↔ W1 tile_top — 메모 BUG-0064 절의 표와 같은 값.
## 실행: tools/ci/g --headless --path . --script res://tools/development/auto_playcheck/boko_sep_check.gd → 끝 줄 `BOKO_SEP_CHECK PASS|FAIL n/m`.

const BokoSep = preload("res://tools/development/auto_playcheck/boko_sep.gd")
const W: int = 96
const H: int = 96

var _ok: int = 0
var _all: int = 0


func _initialize() -> void:
	_case_same_lightness()
	_case_dark_on_light()
	_case_shadow_ring()
	_case_catalogue()
	_case_rule_two()
	print("BOKO_SEP_CHECK %s %d/%d" % ["PASS" if _ok == _all else "FAIL", _ok, _all])
	quit(0 if _ok == _all else 1)


func _check(what: String, cond: bool, got: Variant) -> void:
	_all += 1
	if cond:
		_ok += 1
	print("  %s %s — %s" % ["ok  " if cond else "FAIL", what, str(got)])


## 바탕 bg 위 원(반지름 r, 가운데) 몸 body · 선택: 원 아래 그림자 고리(ring 색, 몸 밖 6 px)
static func _scene(bg: Color, body: Color, r: int, ring: Color = Color(0, 0, 0, 0), with_body: bool = true) -> Image:
	var img := Image.create(W, H, false, Image.FORMAT_RGB8)
	img.fill(bg)
	var c := Vector2(W / 2.0, H / 2.0)
	for y: int in range(H):
		for x: int in range(W):
			var d: float = Vector2(x + 0.5, y + 0.5).distance_to(c)
			if with_body and d <= float(r):
				img.set_pixel(x, y, body)
			elif ring.a > 0.0 and d <= float(r + 6) and float(y) > c.y:
				img.set_pixel(x, y, ring)
	return img


func _case_same_lightness() -> void:
	# 같은 L*의 두 색(회색 L*≈60 · 같은 휘도를 가진 초록빛) — 색 값 규칙과 같이 명도 분리 없음
	var grey := Color(0.5776, 0.5776, 0.5776)
	var green := _match_lum(Color(0.35, 0.65, 0.40), BokoSep.rel_lum(grey))
	var full: Image = _scene(grey, green, 24)
	var none: Image = _scene(grey, green, 24, Color(0, 0, 0, 0), false)
	var m: Dictionary = BokoSep.metrics(full, full, none, Rect2i(0, 0, W, H))
	_check("same lightness: edge |dL*| median < 1", float(m["dl_median"]) < 1.0, m["dl_median"])
	_check("same lightness: proposed rule FAIL", not BokoSep.proposed_pass(m), m["pairs"])


func _case_dark_on_light() -> void:
	var tile := Color(0.85, 0.80, 0.60)
	var body := Color(0.30, 0.25, 0.45)
	var full: Image = _scene(tile, body, 24)
	var none: Image = _scene(tile, body, 24, Color(0, 0, 0, 0), false)
	var m: Dictionary = BokoSep.metrics(full, full, none, Rect2i(0, 0, W, H))
	var want: float = absf(BokoSep.lstar(_q(tile)) - BokoSep.lstar(_q(body)))
	_check("dark on light: edge |dL*| median = colour dL* (±1)", absf(float(m["dl_median"]) - want) <= 1.0, [m["dl_median"], snappedf(want, 0.1)])
	_check("dark on light: region dL* = -colour dL* (±1)", absf(float(m["region_dl"]) + want) <= 1.0, m["region_dl"])
	_check("dark on light: body px ~ pi r^2 (±10%)", absf(float(m["body_px"]) - PI * 576.0) < 0.1 * PI * 576.0, m["body_px"])
	_check("dark on light: proposed rule PASS", BokoSep.proposed_pass(m), m["cr_median"])


func _case_shadow_ring() -> void:
	var tile := Color(0.80, 0.62, 0.50)
	var body := Color(0.86, 0.60, 0.48)
	var ring := Color(0.30, 0.22, 0.18)
	var full: Image = _scene(tile, body, 24, ring)
	var ns: Image = _scene(tile, body, 24)
	var none: Image = _scene(tile, body, 24, Color(0, 0, 0, 0), false)
	var m: Dictionary = BokoSep.metrics(full, ns, none, Rect2i(0, 0, W, H))
	_check("shadow ring: shadow px > 0", int(m["shadow_px"]) > 0, m["shadow_px"])
	_check("shadow ring: p90-ish share with shadow > without", float(m["dl_share_ge15"]) > 0.3, [m["dl_share_ge15"], m["dl_median_no_shadow"]])
	_check("shadow ring: without shadow edge |dL*| < 5", float(m["dl_median_no_shadow"]) < 5.0, m["dl_median_no_shadow"])


func _case_catalogue() -> void:
	var rows: Array[Dictionary] = BokoSep.body_colors()
	_check("catalogue: body colours >= 5", rows.size() >= 5, rows.size())
	_check("catalogue: default first", not rows.is_empty() and bool(rows[0]["default"]), rows[0]["id"] if not rows.is_empty() else "")


func _case_rule_two() -> void:
	var coral := Color.html("#FF7A59")
	_check("rule 2 recompute: coral L* in (60, 70)", BokoSep.lstar(coral) > 60.0 and BokoSep.lstar(coral) < 70.0, snappedf(BokoSep.lstar(coral), 0.1))


## 8비트로 저장된 뒤의 색(합성 그림이 RGB8이라)
static func _q(c: Color) -> Color:
	return Color(roundf(c.r * 255.0) / 255.0, roundf(c.g * 255.0) / 255.0, roundf(c.b * 255.0) / 255.0)


## 색의 상대 휘도를 want에 맞추게 밝기만 조절(이분법)
static func _match_lum(c: Color, want: float) -> Color:
	var lo: float = 0.0
	var hi: float = 1.0 / maxf(c.r, maxf(c.g, c.b))
	for i: int in range(40):
		var mid: float = (lo + hi) / 2.0
		if BokoSep.rel_lum(Color(c.r * mid, c.g * mid, c.b * mid)) < want:
			lo = mid
		else:
			hi = mid
	return Color(c.r * lo, c.g * lo, c.b * lo)
