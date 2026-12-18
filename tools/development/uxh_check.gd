extends RefCounted
## AUTO-UXH — UX-H 휴리스틱(UI_UX_SPEC §11.1)의 **객관 몫 검출기**(Queen D-052·D-073 — 사람 몫 H03·H04·H12와 "작성자 아닌 사람" 조건은
## 만들지 않는다: 사람 확인 대기). 판정 몸통만 — 화면 노드·색·글·설정 조합은 **부르는 쪽이 넘긴다**(ui_check.gd와 같은 방식, tools는
## presentation 클래스를 모른다 — ARCHITECTURE R-1·R-2). 실제 W1 화면에 돌리는 실행 기록은 단계 4 P4-I. 검출기마다 고장 시험 =
## `tests/unit/tools/test_uxh_check.gd`(일부러 넣은 고장을 잡는지 — 판별력 없는 검출기는 통과로 세지 않는다).
##   H02 뒤로·일시정지·설정이 모든 화면에서 같은 자리(UX-R02 — 왼쪽 위 = 뒤로/일시정지, 오른쪽 위 = 보조(설정·가이드)): 자리(slot — 이름 표
##       → 자리)마다 화면별 사각형을 모아 ① 화면끼리 자리(왼쪽 위, 논리 px)가 POS_TOL보다 어긋나면 ② 그 자리 구역(화면 위 띠의 왼쪽·오른쪽 끝)
##       밖이면 문제(`position_problems` · `slot_region_problems`)
##   H05 §6.14 피드백 행마다 시각 반응: 행 = (행동 전 · 뒤) 시각 서명(보이는 CanvasItem의 보임·사각형·색 조절·크기·글) 차이 + 그 사이 다시 그린
##       노드(`DrawWatch` — 직접 그리는 모양 변화). 둘 다 없으면 문제(`feedback_problems`). (P4-I2 — 실제 W1 실행) 3D 반응은 `visual_signature_3d`,
##       행동 없이도 바뀌는 것(깜빡임·도는 동전·앞 행 연출)은 `reaction`으로 뺀다. DrawWatch는 관찰 나무의 뿌리 자신도 본다.
##   H07 회색조에서 구분: 무리(성공/실패 · 잠김/열림 · 블록 범주)마다 쌍의 회색조 밝기 차(CIE L*)가 GRAY_DL_MIN 미만이면 **색 말고 다른 표지**
##       (아이콘·모양·글 — UX-R21)가 서로 달라야 한다. 둘 다 없으면 문제(`grayscale_problems`)
##   H10 외부 링크·결제·계정·광고·압박 장치 0: 화면 문자열(번역된 글·툴팁)에 URL·결제·광고·계정·압박 낱말 · 노드에 LinkButton·[url] 태그(`text_problems`·
##       `node_problems`)
##   H13 움직임 줄이기·고대비·큰 글자 조합(2³ = 8)에서 화면을 쓸 수 있음: 조합마다 히트 영역·볼 길이 없이 가려진 누를 것·화면 밖 누를 것(ui_check
##       재사용 — `usable_problems`). 조합 표 = COMBOS(부르는 쪽이 설정을 바꾸고 화면을 연다).
##       (P4-FT — Queen D-086 · 반박 검토 RB-06) **고대비 조합은 고대비가 화면에 실제로 닿을 때만 판정**한다: 부르는 쪽이 같은 화면의 테마 색 서명
##       (`contrast_signature` — 글자색·상자 바탕·테두리색, 움직임과 무관)을 고대비 끔·켬으로 재 `contrast_applies`가 거짓이면(지금 — 고대비 모드
##       UI_UX_SPEC §7.1 = P6, 테마가 고대비를 쓰지 않음) 그 조합은 **NOT_JUDGED(미구현 — 판정 불가)** 보고 줄로 세고 통과 수에 넣지 않는다.
##       고대비가 생기면(서명이 달라지면) 저절로 판정 조합에 들어온다. (P6 — 고대비 테마가 닿아 이제 8조합 모두 판정, P6-AX)
##       (P6-D — 브리프 §3 4) **숫자**: `h13_numbers` = 글자–바탕 대비(ui_check `text_contrast` — 고대비면 7:1) · 글 잘림(`text_clip_problems`) ·
##       포커스 링 두께·대비(`focus_ring` — N-AX-03 · Q-AX-3의 "사람 확인" 몫 중 잴 수 있는 것). 실제 화면 순회 시험이 조합 × ko·en·xx마다 보고 줄.

const UiCheck = preload("res://tools/development/ui_check.gd")

const POS_TOL: float = 8.0          # H02 같은 자리 허용(논리 px) — 레이아웃 반올림·여백 차이
## H07 회색조 밝기 차 문턱(CIE L* 단위 — 정본 수치 없음, **제안값**: L* 15 ≈ 회색조에서 한눈에 다른 두 단계). 이보다 가까우면 다른 표지가 있어야 한다
const GRAY_DL_MIN: float = 15.0
## H13 설정 조합(accessibility.reduce_motion · high_contrast · text_size)
const COMBOS: Array[Dictionary] = [
	{"reduce_motion": false, "high_contrast": false, "text_size": "normal"},
	{"reduce_motion": true, "high_contrast": false, "text_size": "normal"},
	{"reduce_motion": false, "high_contrast": true, "text_size": "normal"},
	{"reduce_motion": false, "high_contrast": false, "text_size": "large"},
	{"reduce_motion": true, "high_contrast": true, "text_size": "normal"},
	{"reduce_motion": true, "high_contrast": false, "text_size": "large"},
	{"reduce_motion": false, "high_contrast": true, "text_size": "large"},
	{"reduce_motion": true, "high_contrast": true, "text_size": "large"},
]
## H10 금지 표지(UI_UX_SPEC §10.1). 낱말 경계로 — "add"·"address" 같은 보통 낱말에 걸리지 않게. ko는 낱말 조각(조사 붙음)
const FORBIDDEN_PATTERNS: Dictionary = {
	"url": "(?i)(https?://|www\\.|\\b[a-z0-9-]+\\.(com|net|org|io|kr|co\\.kr|app|gg)\\b|\\bqr\\s*code\\b|QR 코드)",
	"payment": "(?i)(\\bbuy\\b|\\bpurchase|\\bprice\\b|\\bdiscount|\\bsubscri|\\bpay\\b|\\bpayment|[$€£₩]\\s*\\d|\\d\\s*원(?![가-힣])|구매|결제|할인|구독|유료|가격)",
	"ad": "(?i)(\\bads?\\b|\\badvert|\\bsponsor|광고|스폰서)",
	"account": "(?i)(\\blog\\s?in\\b|\\bsign\\s?(in|up)\\b|\\baccount\\b|로그인|회원\\s*가입|계정)",
	"pressure": "(?i)(\\benergy\\b|\\blives? left\\b|\\bcool\\s?down\\b|\\btime limit|남은 기회|에너지|쿨타임|제한 시간)",
}


# ================================================================================================ H02 — 같은 자리
## 화면 루트 아래에서 역할 이름표(노드 이름 → 역할)에 맞는 보이는 컨트롤의 사각형 → {역할: Rect2}(전역 캔버스 좌표 — 논리 px)
static func role_rects(root: Node, roles: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for node_name: Variant in roles.keys():
		for n: Node in root.find_children(String(node_name), "Control", true, false):
			var c: Control = n as Control
			if c.is_visible_in_tree() and not out.has(roles[node_name]):
				out[roles[node_name]] = Rect2(c.get_global_transform_with_canvas().origin, c.size)
	return out


## per_screen = {화면: {역할: Rect2}} → 역할마다 첫 화면 자리와 POS_TOL 넘게 다른 화면 줄
static func position_problems(per_screen: Dictionary, tol: float = POS_TOL) -> PackedStringArray:
	var out := PackedStringArray()
	var first: Dictionary = {}            # 역할 → [화면, Rect2]
	var screens: Array = per_screen.keys()
	screens.sort()
	for s: Variant in screens:
		var rects: Dictionary = per_screen[s]
		for role: Variant in rects.keys():
			var r: Rect2 = rects[role]
			if not first.has(role):
				first[role] = [String(s), r]
				continue
			var ref: Rect2 = (first[role] as Array)[1]
			var d: float = ref.position.distance_to(r.position)
			if d > tol:
				out.append("UX-H02 %s: %s at %s but %s at %s (%.1f px apart > %.0f)" % [String(role), String(s), str(r.position),
						String((first[role] as Array)[0]), str(ref.position), d, tol])
	return out


## UX-R02 자리 구역: 위 띠(높이의 SLOT_BAND) 안 왼쪽 끝 / 오른쪽 끝(너비의 SLOT_SIDE 안). per_screen = {화면: {자리: Rect2}}, view = {화면: Vector2(논리 크기)}
const SLOT_BAND: float = 0.15
const SLOT_SIDE: float = 0.25


static func slot_region_problems(per_screen: Dictionary, views: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	var screens: Array = per_screen.keys()
	screens.sort()
	for s: Variant in screens:
		var view: Vector2 = views.get(s, Vector2(1920, 1080))
		var rects: Dictionary = per_screen[s]
		for slot: Variant in rects.keys():
			var r: Rect2 = rects[slot]
			var top_ok: bool = r.position.y <= view.y * SLOT_BAND
			var side_ok: bool = true
			if String(slot) == "top_left":
				side_ok = r.position.x <= view.x * SLOT_SIDE
			elif String(slot) == "top_right":
				side_ok = r.end.x >= view.x * (1.0 - SLOT_SIDE)
			if not (top_ok and side_ok):
				out.append("UX-H02 %s: %s control at %s is outside its UX-R02 region (view %s)" % [String(s), String(slot), str(r), str(view)])
	return out


# ================================================================================================ H05 — 시각 반응
## 보이는 CanvasItem마다 [사각형, 색 조절, 크기, 글, 보임] — 경로 → 값(비교용 문자열)
static func visual_signature(root: Node) -> Dictionary:
	var out: Dictionary = {}
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch: Node in n.get_children():
			stack.append(ch)
		if not n is CanvasItem:
			continue
		var ci: CanvasItem = n
		if not ci.is_visible_in_tree():
			continue
		var parts: Array = [str(ci.modulate), str(ci.self_modulate)]
		if ci is Control:
			var c: Control = ci
			parts.append_array([str(Rect2(c.get_global_transform_with_canvas().origin, c.size)), str(c.scale), c.theme_type_variation])
		elif ci is Node2D:
			parts.append_array([str((ci as Node2D).global_transform), str((ci as Node2D).scale)])
		if ci.get(&"text") != null:
			parts.append(str(ci.get(&"text")))
		if ci.get(&"texture") != null:
			parts.append(str(ci.get(&"texture")))
		out[String(root.get_path_to(n))] = "|".join(parts)
	return out


## (P4-I2 — 실제 W1 실행) 3D 시각 서명: 보이는 Node3D마다 [전역 변환, 보임] + 있으면 투명도·파티클 방출·글(Label3D) — 경로 → 값.
## §6.14의 3D 반응(처음 자리로 = 보코 순간 이동 + 연기, 구름 발판 부풀기·흩어지기)은 캔버스 서명(visual_signature)에 잡히지 않는다(SubViewport 그림은
## 같은 텍스처 객체). 숨은 노드는 넣지 않는다(새로 보이거나 사라지면 차이로 잡힌다)
static func visual_signature_3d(root: Node) -> Dictionary:
	var out: Dictionary = {}
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch: Node in n.get_children():
			stack.append(ch)
		if not n is Node3D:
			continue
		var n3: Node3D = n
		if not n3.is_visible_in_tree():
			continue
		var parts: Array = [str(n3.global_transform)]
		for prop: StringName in [&"transparency", &"emitting", &"text", &"modulate"]:
			var v: Variant = n3.get(prop)
			if v != null:
				parts.append(str(v))
		out[String(root.get_path_to(n))] = "|".join(parts)
	return out


## 두 서명의 차이(바뀐·새로 보인·사라진 경로)
static func visual_changes(before: Dictionary, after: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	for k: Variant in after.keys():
		if not before.has(k):
			out.append("+" + String(k))
		elif String(before[k]) != String(after[k]):
			out.append("~" + String(k))
	for k2: Variant in before.keys():
		if not after.has(k2):
			out.append("-" + String(k2))
	return out


## (P4-I2 — 실제 W1 실행) 행동의 반응에서 **행동 없이도 바뀌는 것**을 뺀다: 같은 나무를 같은 프레임 동안 행동 없이 지켜본 idle(깜빡이는 커서·도는 동전·
## 앞 행의 남은 연출)에서 바뀐 경로·다시 그린 노드는 반응으로 세지 않는다. idle·act = {changes: PackedStringArray("+경로"·"~경로"·"-경로"),
## drawn: Array(다시 그린 인스턴스 ID)} → {changes, redrawn(int), drawn}(행동에만 있는 것) — feedback_problems에 그대로 넣는다
static func reaction(idle: Dictionary, act: Dictionary) -> Dictionary:
	var noisy: Dictionary = {}
	for c: String in (idle.get("changes", PackedStringArray()) as PackedStringArray):
		noisy[c.substr(1)] = true
	var changes := PackedStringArray()
	for c2: String in (act.get("changes", PackedStringArray()) as PackedStringArray):
		if not noisy.has(c2.substr(1)):
			changes.append(c2)
	var idle_drawn: Dictionary = {}
	for id: Variant in (idle.get("drawn", []) as Array):
		idle_drawn[id] = true
	var drawn: Array = (act.get("drawn", []) as Array).filter(func(id2: Variant) -> bool: return not idle_drawn.has(id2))
	return {"changes": changes, "redrawn": drawn.size(), "drawn": drawn}


## 행마다 {row, changes(PackedStringArray), redrawn(int)} → 둘 다 없는 행 줄
static func feedback_problems(rows: Array) -> PackedStringArray:
	var out := PackedStringArray()
	for r: Variant in rows:
		var d: Dictionary = r
		if (d.get("changes", PackedStringArray()) as PackedStringArray).is_empty() and int(d.get("redrawn", 0)) == 0:
			out.append("UX-H05 %s: no visual reaction (no visible node changed or redrew)" % String(d.get("row", "?")))
	return out


## 그 사이 다시 그린 보이는 CanvasItem 수(직접 그리는 모양 — 눌림 옆면·반짝 등 속성 밖 변화). start(root) → (행동) → stop() = 수
class DrawWatch:
	extends RefCounted
	var _items: Array[CanvasItem] = []
	var _drawn: Dictionary = {}

	func start(root: Node) -> void:
		stop()
		var nodes: Array[Node] = root.find_children("*", "CanvasItem", true, false)
		if root is CanvasItem:
			nodes.push_front(root)                 # (P4-I2) 관찰 나무의 뿌리 자신도(단추 하나를 관찰하면 그 단추의 눌림·올림 그림이 뿌리의 다시 그림)
		for n: Node in nodes:
			var ci: CanvasItem = n
			if ci.is_visible_in_tree():
				var cb := _on_draw.bind(ci.get_instance_id())
				ci.draw.connect(cb)
				_items.append(ci)
		_drawn.clear()

	func _on_draw(id: int) -> void:
		_drawn[id] = true

	## 마지막 관찰 동안 다시 그린 CanvasItem 인스턴스 ID(stop 뒤에도 남는다 — 다음 start가 비운다)
	func drawn_ids() -> Array:
		return _drawn.keys()

	func stop() -> int:
		for ci: CanvasItem in _items:
			if is_instance_valid(ci):
				for c: Dictionary in ci.draw.get_connections():
					if (c["callable"] as Callable).get_object() == self:
						ci.draw.disconnect(c["callable"] as Callable)
		_items.clear()
		return _drawn.size()


# ================================================================================================ H07 — 회색조
## CIE L*(0~100) — 회색조 밝기(WCAG 상대 휘도 → L*)
static func lstar(c: Color) -> float:
	var y: float = UiCheck.relative_luminance(c)
	return 116.0 * (pow(y, 1.0 / 3.0) if y > 216.0 / 24389.0 else (24389.0 / 27.0 * y + 16.0) / 116.0) - 16.0


## 무리 이름 · {이름: Color} · {이름: 다른 표지(아이콘 경로·모양 이름 — 비면 없음)} → 회색조로 가깝고(ΔL* < min) 다른 표지도 같거나 없는 쌍
static func grayscale_problems(group: String, colors: Dictionary, cues: Dictionary = {}, min_dl: float = GRAY_DL_MIN) -> PackedStringArray:
	var out := PackedStringArray()
	var names: Array = colors.keys()
	names.sort()
	for i: int in range(names.size()):
		for j: int in range(i + 1, names.size()):
			var a: String = String(names[i])
			var b: String = String(names[j])
			var dl: float = absf(lstar(colors[a] as Color) - lstar(colors[b] as Color))
			if dl >= min_dl:
				continue
			var ca: String = String(cues.get(a, ""))
			var cb: String = String(cues.get(b, ""))
			if ca != "" and cb != "" and ca != cb:
				continue
			out.append("UX-H07 %s: %s and %s look alike in grayscale (ΔL* %.1f < %.0f) and have no distinct non-colour cue (%s / %s)" % [group, a, b,
					dl, min_dl, ca if ca != "" else "none", cb if cb != "" else "none"])
	return out


# ================================================================================================ H10 — 없는 것
## (P6-I1 · Queen D-120 Q-F3-2) 라이선스 원문 Label 표지(메타 — 설정 정보 탭 `_build_licenses`가 붙임, 같은 이름 글자). 그 Label 글은 **웹 주소 범주만** 예외:
## 원문은 바꿀 수 없고 누를 수 없는 글(Label — LinkButton · RichTextLabel 아님)이다. 다른 범주(결제 · 광고 · 계정 · 압박)와 노드 검사는 그대로.
const LICENSE_ORIGINAL_META: StringName = &"license_original"
const LICENSE_EXEMPT_CATEGORIES: Array[String] = ["url"]


## {출처: 글} → 금지 표지가 든 글 줄(범주 이름과 맞은 조각). skip = 보지 않을 범주(라이선스 원문만 — node_problems)
static func text_problems(texts: Dictionary, skip: Array[String] = []) -> PackedStringArray:
	var out := PackedStringArray()
	var res: Dictionary = {}
	for cat: Variant in FORBIDDEN_PATTERNS.keys():
		if skip.has(String(cat)):
			continue
		var re := RegEx.new()
		re.compile(String(FORBIDDEN_PATTERNS[cat]))
		res[cat] = re
	var keys: Array = texts.keys()
	keys.sort()
	for k: Variant in keys:
		var s: String = String(texts[k])
		for cat2: Variant in res.keys():
			var m: RegExMatch = (res[cat2] as RegEx).search(s)
			if m != null:
				out.append("UX-H10 %s: %s '%s' in \"%s\"" % [String(k), String(cat2), m.get_string(), s.left(80)])
	return out


## 화면 나무: LinkButton(누를 수 있는 링크) · RichTextLabel의 [url] 태그·메타 클릭 · 보이는 글·툴팁의 금지 표지
static func node_problems(root: Node, where: String) -> PackedStringArray:
	var out := PackedStringArray()
	var texts: Dictionary = {}
	var licence_texts: Dictionary = {}
	for n: Node in root.find_children("*", "Control", true, false):
		var c: Control = n
		if not c.is_visible_in_tree():
			continue
		var path: String = "%s:%s" % [where, String(root.get_path_to(c))]
		if c is LinkButton:
			out.append("UX-H10 %s: LinkButton (a clickable link)" % path)
		if c is RichTextLabel:
			var rt: RichTextLabel = c
			if rt.text.findn("[url") >= 0:
				out.append("UX-H10 %s: [url] tag in rich text" % path)
		if c.get(&"text") != null and String(c.get(&"text")) != "":
			if c is Label and bool(c.get_meta(LICENSE_ORIGINAL_META, false)):
				licence_texts[path] = String(c.get(&"text"))
			else:
				texts[path] = String(c.get(&"text"))
		if c.tooltip_text != "":
			texts[path + "(tooltip)"] = c.tooltip_text
	out.append_array(text_problems(texts))
	out.append_array(text_problems(licence_texts, LICENSE_EXEMPT_CATEGORIES))
	return out


# ================================================================================================ H13 — 설정 조합에서도 쓸 수 있음
## 지금 화면(이미 조합을 적용해 연 것)의 쓸 수 없음 줄: 히트 영역 < 64(ui_check) · 볼 길이 없이 가려진 누를 것 · 화면 밖으로 나간 누를 것
static func usable_problems(root: Node, view: Rect2, where: String, size_exempt: Dictionary = {}) -> PackedStringArray:
	var out := PackedStringArray()
	var controls: Array[Control] = UiCheck.hit_controls(root)
	for line: String in UiCheck.min_size_problems(controls, root, where, size_exempt, true):      # (P6-D — CR-AX-7) 넘긴 뒤 크기
		out.append("UX-H13 " + line)
	for line2: String in UiCheck.clipped_away_problems(root, where):
		out.append("UX-H13 " + line2)
	for c: Control in controls:
		var r: Rect2 = UiCheck.visible_rect(c, root)
		if not view.grow(UiCheck.EPS).encloses(r):
			out.append("UX-H13 %s: %s %s leaves the screen %s" % [where, UiCheck.label_of(c, root), str(r), str(view)])
	return out


## (RB-06) 고대비 조합을 판정하지 않을 때 보고 줄(통과로 세지 않는다 — 보고서 미구현 표의 근거)
const HIGH_CONTRAST_NOT_JUDGED: String = "UX-H13 NOT_JUDGED high_contrast — 미구현(UI_UX_SPEC §7.1 고대비 모드 = P6, Queen D-086): 테마가 고대비를 쓰지 않아 " + \
		"고대비 조합은 같은 화면을 다시 잰 것 — 판정 불가"


## 테마 색 서명: 보이는 Control마다 [글자색 · 상자(panel·normal) 바탕색·테두리색] — 경로 → 값. 고대비(§7.1)가 바꾸는 것만 본다(움직임·
## 크기와 무관 — 움직임 줄이기·큰 글자 조합의 차이는 여기 들지 않는다)
static func contrast_signature(root: Node) -> Dictionary:
	var out: Dictionary = {}
	var nodes: Array[Node] = root.find_children("*", "Control", true, false)
	if root is Control:
		nodes.push_front(root)
	for n: Node in nodes:
		var c: Control = n
		if not c.is_visible_in_tree():
			continue
		var parts: Array = [str(c.get_theme_color(&"font_color"))]
		for box_name: StringName in [&"panel", &"normal"]:
			if c.has_theme_stylebox(box_name):
				var sb: StyleBox = c.get_theme_stylebox(box_name)
				if sb is StyleBoxFlat:
					parts.append("%s:%s/%s" % [box_name, str((sb as StyleBoxFlat).bg_color), str((sb as StyleBoxFlat).border_color)])
		out[String(root.get_path_to(c))] = "|".join(parts)
	return out


## 고대비를 켜서 테마 색이 하나라도 달라졌는가(같은 화면 — 고대비 끔 서명 · 켬 서명). 거짓 = 고대비 미구현(조합 판정 불가)
static func contrast_applies(sig_off: Dictionary, sig_on: Dictionary) -> bool:
	if sig_off.size() != sig_on.size():
		return true
	for k: Variant in sig_off.keys():
		if not sig_on.has(k) or String(sig_on[k]) != String(sig_off[k]):
			return true
	return false


## 판정할 조합 · 판정하지 않을(NOT_JUDGED) 조합 — 고대비가 닿지 않으면 고대비 켬 조합 4개는 판정 밖
static func judged_combos(contrast_live: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c: Dictionary in COMBOS:
		if contrast_live or not bool(c["high_contrast"]):
			out.append(c)
	return out


static func not_judged_combos(contrast_live: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c: Dictionary in COMBOS:
		if not contrast_live and bool(c["high_contrast"]):
			out.append(c)
	return out


# ------------------------------------------------------------------------------------------------ H13 숫자(P6-D — 브리프 §3 4 · N-AX-03 · Q-AX-3)
## 포커스 링 문턱(제안 — 정본 수치 없음): 두께 ≥ 2 px(WCAG 2.4.13 둘레 2 CSS px) · 링 색 ↔ 링이 덮는 바깥 바탕 대비 ≥ 3:1(WCAG 1.4.11 · 2.4.13)
const FOCUS_RING_MIN_PX: float = 2.0
const FOCUS_RING_CONTRAST_MIN: float = 3.0


## Tab으로 닿는(focus_mode = FOCUS_ALL — 누를 때만 초점을 받는 FOCUS_CLICK은 키보드 링 대상이 아니다) 보이는 누를 것마다 포커스 링(테마 focus 상자):
## 두께(가장 얇은 변, 논리 px) · 링 색 ↔ 바깥 바탕(부모 쪽 채운 상자 — 링은 expand_margin으로 컨트롤 밖에 그려진다, 바깥 바탕이 없으면 자기 normal 바탕) 대비.
## 링 없음(StyleBoxEmpty · 두께 0) = no_ring. 테마 상자 대신 스크립트 _draw가 그리는 컨트롤 = drawn(수만 — 창 그림 몫).
## (P6-F1 BUG-0077 — R-β RB-04) **초점을 받는 넘기는 글 영역**(FOCUS_ALL ScrollContainer — 배움 노트 글 쪽 · 넘친 실패 패널 몸통)도 링 대상으로 센다
##   (UX-A01 누를 것 셈은 D-066 D3 그대로 — `focus_scrolls`는 이 링 판정에만). 넘김 영역은 `draw_focus_border`가 켜져 있어야 엔진이 링을 그린다(꺼짐 = no_ring).
## (P6-F1 BUG-0074) **엔진이 그 종류에 focus 상자를 그리지 않으면**(테마 항목 목록에 focus가 없음 — Godot 4.7 Slider) 테마에 상자가 있어도 링이 아니다:
##   그리는 내부 자식(`is_drawing`을 가진 링 노드 — 제품 FocusRing)이 붙어 있어야 센다(없음 = no_ring).
## → {"n", "min_px", "min_cr", "min_at", "below": [줄], "no_ring", "no_bg", "drawn", "scroll"}
static func focus_ring(root: Node, where: String) -> Dictionary:
	var out: Dictionary = {"n": 0, "min_px": INF, "min_cr": INF, "min_at": "", "below": PackedStringArray(), "no_ring": 0, "no_bg": 0, "drawn": 0,
		"scroll": 0}
	var below := PackedStringArray()
	var targets: Array[Control] = UiCheck.hit_controls(root)
	var scrolls: Array[Control] = focus_scrolls(root)
	out["scroll"] = scrolls.size()
	targets.append_array(scrolls)
	for c: Control in targets:
		if c.focus_mode != Control.FOCUS_ALL or (c is BaseButton and (c as BaseButton).disabled):
			continue
		out["n"] = int(out["n"]) + 1
		var sb: StyleBox = c.get_theme_stylebox(&"focus") if c.has_theme_stylebox(&"focus") else null
		var flat: StyleBoxFlat = sb as StyleBoxFlat
		var px: float = 0.0
		if flat != null:
			px = float(mini(mini(flat.border_width_left, flat.border_width_right), mini(flat.border_width_top, flat.border_width_bottom)))
		if (flat == null or px <= 0.0) and _draws_itself(c):
			out["drawn"] = int(out["drawn"]) + 1          # 스크립트 _draw가 링을 그림(편집기 Part · 팔레트 · 프로그램 영역 — 잉크 외곽선) — 창 그림 몫
			continue
		if flat == null or px <= 0.0:
			out["no_ring"] = int(out["no_ring"]) + 1
			below.append("%s: %s has no focus ring (%s)" % [where, UiCheck.label_of(c, root), sb.get_class() if sb != null else "none"])
			continue
		var gap: String = ring_not_drawn(c)
		if not gap.is_empty():
			out["no_ring"] = int(out["no_ring"]) + 1
			below.append("%s: %s has no focus ring (%s)" % [where, UiCheck.label_of(c, root), gap])
			continue
		var bg: Variant = UiCheck.backdrop_color(c, true)
		if bg == null:
			bg = UiCheck.backdrop_color(c)
		if bg == null:
			out["no_bg"] = int(out["no_bg"]) + 1
			continue
		var cr: float = UiCheck.contrast_ratio(flat.border_color, bg as Color)
		out["min_px"] = minf(float(out["min_px"]), px)
		if cr < float(out["min_cr"]):
			out["min_cr"] = cr
			out["min_at"] = UiCheck.label_of(c, root)
		if px + 0.001 < FOCUS_RING_MIN_PX or cr + 0.005 < FOCUS_RING_CONTRAST_MIN:
			below.append("%s: %s focus ring %.0f px contrast %.2f (ring %s on %s)" % [where, UiCheck.label_of(c, root),
					px, cr, flat.border_color.to_html(false), (bg as Color).to_html(false)])
	out["below"] = below
	if int(out["n"]) == 0 or float(out["min_px"]) == INF:
		out["min_px"] = 0.0
	if float(out["min_cr"]) == INF:
		out["min_cr"] = 0.0
	return out


## (P6-F1 BUG-0077) 초점을 받는(FOCUS_ALL) 보이는 넘기는 글 영역(ScrollContainer — 보이는 사각형이 있는 것)
static func focus_scrolls(root: Node) -> Array[Control]:
	var out: Array[Control] = []
	_collect_scrolls(root, out, root)
	return out


static func _collect_scrolls(n: Node, out: Array[Control], root: Node) -> void:
	if n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
		return
	if n is ScrollContainer and (n as Control).focus_mode == Control.FOCUS_ALL and UiCheck.visible_rect(n as Control, root).has_area():
		out.append(n as Control)
	for c: Node in n.get_children():
		_collect_scrolls(c, out, root)


## (P6-F1 BUG-0074 · BUG-0077) 테마 focus 상자가 있어도 엔진이 그리지 않는 까닭("" = 그린다): ScrollContainer = draw_focus_border 꺼짐 ·
## 그 종류의 테마 항목에 focus가 없음(엔진 실측 — Slider) ∧ 그리는 링 자식(is_drawing을 가진 내부 자식) 없음
static func ring_not_drawn(c: Control) -> String:
	if c is ScrollContainer:
		return "" if (c as ScrollContainer).draw_focus_border else "draw_focus_border off"
	if _engine_draws_focus(c):
		return ""
	for k: Node in c.get_children(true):
		if k.has_method(&"is_drawing"):
			return ""
	return "the engine draws no focus box for %s" % c.get_class()


## 그 엔진 종류가 테마 항목 focus 상자를 가지는가(= 초점이면 엔진이 그린다 — 종류마다 한 번 재어 둔다)
static var _focus_by_class: Dictionary = {}
static func _engine_draws_focus(c: Control) -> bool:
	var cls: String = c.get_class()
	if not _focus_by_class.has(cls):
		var has: bool = false
		for p: Dictionary in c.get_property_list():
			if String(p.get("name", "")) == "theme_override_styles/focus":
				has = true
				break
		_focus_by_class[cls] = has
	return bool(_focus_by_class[cls])


## 한 화면 한 조합의 H13 숫자(대비 · 잘림 · 포커스 링) — 보고 줄 몸통 {contrast, clip, focus}
## 스크립트가 _draw를 가진 컨트롤(테마 focus 상자 대신 스스로 그린다 — BlockView.Part · PaletteView · ProgramAreaView는 has_focus()면 잉크 외곽선)
static func _draws_itself(c: Control) -> bool:
	var s: Script = c.get_script() as Script
	if s == null:
		return false
	for m: Dictionary in s.get_script_method_list():
		if String(m.get("name", "")) == "_draw":
			return true
	return false


static func h13_numbers(root: Node, where: String, high_contrast: bool) -> Dictionary:
	return {"contrast": UiCheck.text_contrast(root, where, high_contrast), "clip": UiCheck.text_clip_problems(root, where),
		"focus": focus_ring(root, where)}


static func combo_label(combo: Dictionary) -> String:
	return "motion=%s contrast=%s text=%s" % ["reduced" if bool(combo["reduce_motion"]) else "full",
			"high" if bool(combo["high_contrast"]) else "normal", String(combo["text_size"])]
