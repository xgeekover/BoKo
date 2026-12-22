extends SceneTree
## UI 정적 검사 — UI_UX_SPEC §11.2 자동 검사(A)의 판정 몸통: UX-A01(히트 영역 크기) · A02(간격·겹침) · A04(글자 크기) · A05(토큰 대비 ·
## 블록 9색 색각 모사 ΔE) · A06(화면마다 주 행동 1개) · A11(글꼴 글자 범위). 판정 수치는 정본 사본(UI_UX_SPEC §1.2 UX-R05·R06·R08·R09·R11 ·
## §7.1·§7.4 · S-4 방법 = WCAG 2.x 상대 휘도 · CIEDE2000 · Machado(2009) 심각도 1.0 행렬을 선형 RGB에).
## 자립 스크립트(G-5): class_name을 쓰지도 참조하지도 않는다. 계층 규칙(R-1·R-2 — tools는 presentation을 모른다): 화면 노드·Theme·글꼴·색은
##   **부르는 쪽이 넘긴다**. 화면 열거(UIManager 화면 표)·상태 열기는 계획 시험 `tests/integration/ui/`가 하고, 이 파일은 넘겨받은 나무·값만 잰다.
## 사각형은 컨트롤의 `get_global_rect()` = 그 뷰포트의 논리 px(D-036 — content_scale_factor는 화면 확대일 뿐 논리 크기를 바꾸지 않는다).
## 판정 사각형 = **보이는 사각형**(UI_UX_SPEC §11.2 UX-A01·A03 — CR-F4, P3-K 단계 6b): 자르는 조상(`clip_contents` — ScrollContainer 등, 화면 루트까지)의
## 사각형과 겹친 부분. 스크롤로 다 가려진 컨트롤은 판정 밖, 일부 보이면 보이는 부분으로 잰다(창 시험 UX-A03 `visible_rect`와 같은 규칙).
## (CR-J2-2 — P4-D) 단 **넘겨 볼 수 없는** 자르는 조상(ScrollContainer가 아닌 영역)에 다 가려진 누를 것은 빼지 않고 실패 줄로 따로 낸다
## (`clipped_away_problems` — 쪽 넘김 영역은 부르는 쪽의 예외 표).
##
## CLI(글자 범위만 — 화면이 필요 없는 검사): `godot --headless --path . -s tools/development/ui_check.gd [-- --fonts <폴더> --no-pseudo]`
##   Core 카탈로그(모든 로케일 + 의사 로케일 xx) 전체 글자가 동봉 글꼴(기본 res://assets/fonts/의 .ttf·.otf) **합집합**에 있는지.
##   줄: `UI_CHECK_MISSING U+XXXX '<글자>' <로케일:키>` · `UI_CHECK_FONT <파일> missing=<n>` · 마지막 `UI_CHECK RESULT: PASS|FAIL missing=<n>
##   chars=<n> fonts=<n>`. 테마의 글꼴 사슬(제목 Jua → Pretendard 대체)별 검사는 UX-A11 시험이 ThemeFactory 글꼴로 한다(더 엄하다).

# ------------------------------------------------------------------------------------------------ 정본 수치(사본)
const HIT_MIN: float = 64.0             # UX-R05 누를 수 있는 모든 컨트롤 히트 영역 ≥ 64×64 논리 px
const AUX_HIT_MIN: float = 48.0         # UX-R05 편집기 안 보조 대상(삽입 지점·파라미터 칩·식 슬롯) ≥ 48×48 — AUX_GROUP으로 표시
const PRIMARY_MIN_H: float = 80.0       # UX-R08 주 행동 높이 ≥ 80
const PRIMARY_MIN_W: float = 200.0      # UX-R08 주 행동 너비 ≥ 200
const GAP_MIN: float = 12.0             # UX-R06 이웃한 히트 영역 사이 ≥ 12
const BAR_GAP_MIN: float = 16.0         # UX-R06 퍼즐 하단 제어 바 ≥ 16 — 두 컨트롤이 모두 BAR_VARIATIONS일 때
const EPS: float = 0.5                  # 레이아웃 반올림 여유(논리 px)
const FONT_MIN: int = 22                # UX-R09·UX-A04 테마 최소 글자(캡션·툴팁)
const BODY_MIN: int = 24                # UX-R09 본문
const BUTTON_MIN: int = 26              # UX-R09 버튼 글자
const TITLE_RANGE: Vector2i = Vector2i(40, 56)   # UX-R09 제목 40~56
const CONTRAST_TEXT: float = 4.5        # UX-R11 글자–바탕
const CONTRAST_LARGE: float = 3.0       # UX-R11 24 px 이상 굵은 글자
const CONTRAST_HIGH: float = 7.0        # UX-R11 고대비 모드
## 편집기 보조 대상 표시(P3-F 블록 편집기가 그 컨트롤을 이 그룹에 넣는다 — 그 밖 컨트롤은 64)
const AUX_GROUP: StringName = &"ui_aux_target"
## 주 행동 = Theme 타입 변형(UI_UX_SPEC §7.8 — PrimaryButton · RunButton)
const PRIMARY_VARIATIONS: Array[StringName] = [&"PrimaryButton", &"RunButton"]
## 퍼즐 하단 제어 바 버튼(§7.8 ControlBarButton · RunButton) — 둘 다 이것이면 간격 16
const BAR_VARIATIONS: Array[StringName] = [&"ControlBarButton", &"RunButton"]
## Theme 타입 → 글자 크기 역할(§7.4 표 · §7.8 타입 변형 이름). 표에 없는 타입은 바탕 타입(Button → button)으로, 그것도 없으면 "any"(≥ 22).
const FONT_ROLES: Dictionary = {
	"Label": "body", "BodyLabel": "body", "CaptionLabel": "caption", "TitleLabel": "title", "DisplayLabel": "title",
	"HeadingLabel": "any", "MessageLabel": "any", "BlockLabel": "body", "ParamChipLabel": "any",
	"Button": "button", "PrimaryButton": "button", "SecondaryButton": "button", "QuietButton": "button", "DangerButton": "button",
	"ControlBarButton": "button", "RunButton": "button", "SelectedButton": "button", "IconButton": "button",
}
## Machado, Oliveira & Fernandes(2009) 심각도 1.0 행렬 — 선형 RGB에 곱한다(S-4 — UI_UX_SPEC §7.2 실측값을 이 방법으로 그대로 재현).
const MACHADO_1_0: Dictionary = {
	"protan": [[0.152286, 1.052583, -0.204868], [0.114503, 0.786281, 0.099216], [-0.003882, -0.048116, 1.051998]],
	"deutan": [[0.367322, 0.860646, -0.227968], [0.280085, 0.672501, 0.047413], [-0.011820, 0.042940, 0.968881]],
	"tritan": [[1.255528, -0.076749, -0.178779], [-0.078411, 0.930809, 0.147602], [0.004733, 0.691367, 0.303900]],
}
const VISIONS: Array[String] = ["normal", "protan", "deutan", "tritan"]
const DEFAULT_FONTS_DIR: String = "res://assets/fonts/"


func _init() -> void:
	var fonts_dir := DEFAULT_FONTS_DIR
	var pseudo := true
	var args := OS.get_cmdline_user_args()
	var i := 0
	while i < args.size():
		if args[i] == "--fonts" and i + 1 < args.size():
			fonts_dir = args[i + 1]
			i += 2
		elif args[i] == "--no-pseudo":
			pseudo = false
			i += 1
		else:
			i += 1
	var chars: Dictionary = core_catalog_chars(pseudo)
	var fonts: Dictionary = bundled_fonts(fonts_dir)
	var missing := PackedStringArray()
	for c: Variant in chars.keys():
		var found := false
		for path: Variant in fonts.keys():
			if (fonts[path] as Font).has_char(int(c)):
				found = true
				break
		if not found:
			missing.append("UI_CHECK_MISSING %s" % glyph_label(int(c), String(chars[c])))
	missing.sort()
	for line: String in missing:
		print(line)
	for path: Variant in fonts.keys():
		print("UI_CHECK_FONT %s missing=%d" % [String(path).get_file(), missing_glyphs(fonts[path] as Font, chars).size()])
	var ok: bool = missing.is_empty() and not fonts.is_empty() and not chars.is_empty()
	print("UI_CHECK RESULT: %s missing=%d chars=%d fonts=%d" % ["PASS" if ok else "FAIL", missing.size(), chars.size(), fonts.size()])
	quit(0 if ok else 1)


# ================================================================================================ UX-A01 · A02 · A06 — 사각형
## 누를 수 있는 컨트롤(트리에 보이는 것): BaseButton · Slider · SpinBox · LineEdit · TextEdit · ItemList · Tree · TabBar · 포커스를 받는
## 컨트롤(키보드로 누를 수 있음 — 블록·팔레트 타일 같은 사용자 컨트롤) · AUX_GROUP. 엔진 내부 자식(get_children(true)에만 있는 스크롤바 등)은
## 그 컨트롤의 일부라 따로 세지 않는다. 그 아래는 더 보지 않는다(버튼 안 그림·글자는 버튼의 일부).
## (CR-F4) 자르는 조상으로 **다 가려진** 컨트롤은 넣지 않는다(보이는 사각형이 빔 — `visible_rect`).
## (Queen D-066 D3 — P3-J CR-J5) **넘기는 글 영역(ScrollContainer)은 누를 것이 아니다**: 키보드 초점을 받아도(넘친 실패 패널 몸통 — R-β R18) 그 초점은
## 넘기기용이라 세지 않고, 그 안의 컨트롤(단추 등)을 본다.
static func hit_controls(root: Node) -> Array[Control]:
	var out: Array[Control] = []
	_collect_hit(root, out, root)
	return out


static func _collect_hit(n: Node, out: Array[Control], root: Node) -> void:
	if n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
		return
	if n is Control and is_pressable(n as Control):
		if visible_rect(n as Control, root).has_area():
			out.append(n as Control)
		return
	for c: Node in n.get_children():
		_collect_hit(c, out, root)


static func is_pressable(c: Control) -> bool:
	if c is BaseButton or c is Slider or c is SpinBox or c is LineEdit or c is TextEdit or c is ItemList or c is Tree or c is TabBar:
		return true
	if c.is_in_group(AUX_GROUP):
		return true
	if c is ScrollContainer:
		return false                     # D3 — 넘기는 글 영역(초점 = 넘기기용) — 안을 본다
	return c.focus_mode != Control.FOCUS_NONE and c.mouse_filter != Control.MOUSE_FILTER_IGNORE


## (CR-F4) 보이는 사각형 = 컨트롤 사각형 ∩ 자르는 조상(clip_contents)의 사각형 — 화면 루트(root)까지(root가 null이면 나무 끝까지).
## 다 가려지면 빈 사각형(has_area() = false). 자르는 조상 자신은 따로 판정된다(목록에 있으면)
static func visible_rect(c: Control, root: Node = null) -> Rect2:
	var r: Rect2 = c.get_global_rect()
	var stop: Node = root.get_parent() if root != null else null
	var n: Node = c.get_parent()
	while n != null and n != stop:
		if n is Control and (n as Control).clip_contents:
			r = r.intersection((n as Control).get_global_rect())
			if not r.has_area():
				return Rect2()
		n = n.get_parent()
	return r


## (CR-J2-2 — P4-D, PLAN 부록 C E-14 ②) **볼 길이 없이 다 가려진 누를 것** = 실패 줄. 보이는 사각형 규칙(CR-F4)은 다 가려진 컨트롤을 판정 목록에서
## 빼는데(스크롤로 넘겨 다시 볼 수 있으니까), 자르는 조상이 **넘겨 보는 영역이 아니면** 밀려 나간 컨트롤은 아이가 다시 볼 길이 없다(변이 J01 —
## Compact en ↷가 프로그램 영역 머리줄 밖으로 다 밀려 크기 검사가 보지 못했다, PHASE3_NOTES_J2). 판정:
##   보이는(트리) 누를 것 c의 사각형을 자르는 조상과 차례로 겹쳐 가다 처음 비는 조상 = 가린 조상 H. c와 H 사이(H 포함)에 **넘길 수 있는**
##   ScrollContainer(한 방향이라도 SCROLL_MODE_DISABLED가 아님)가 있고 그 스크롤 자신의 보이는 사각형이 있으면 = 넘겨서 볼 수 있음(통과).
##   아니면 실패. **쪽 넘김 영역 예외 표** paged = {화면 루트 기준 조상 경로: 근거} — c 자신 또는 조상이 표에 있으면 보지 않는다(▲▼·쪽 단추로
##   넘기는데 ScrollContainer가 아닌 영역 — UI_UX_SPEC §11.2 UX-A01·A03 "예외 목록").
## 반환 = 문제 줄(빈 = 통과). 누를 것을 넣지 않는 hit_controls와 같은 걸음(보이지 않는 가지·누를 것 안쪽은 보지 않는다).
static func clipped_away_problems(root: Node, where: String, paged: Dictionary = {}) -> PackedStringArray:
	var out := PackedStringArray()
	for c: Control in clipped_away_controls(root, paged):
		var hider: Control = hidden_by(c, root)
		out.append("%s: %s is hidden by %s which does not scroll (no way to see it — rect %s, area %s)" % [where, label_of(c, root),
				label_of(hider, root) if hider != null else "?", str(c.get_global_rect()), str(hider.get_global_rect()) if hider != null else "?"])
	return out


## 볼 길이 없이 다 가려진 누를 것 목록(clipped_away_problems의 몸통 — 시험·보고용)
static func clipped_away_controls(root: Node, paged: Dictionary = {}) -> Array[Control]:
	var out: Array[Control] = []
	_collect_clipped(root, out, root, paged)
	return out


static func _collect_clipped(n: Node, out: Array[Control], root: Node, paged: Dictionary) -> void:
	if n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
		return
	if n != root and paged.has(label_of(n, root)):
		return                                   # 쪽 넘김 영역(예외 표) — 그 아래는 보지 않는다
	if n is Control and is_pressable(n as Control):
		var c: Control = n
		if not visible_rect(c, root).has_area() and not reachable_by_scrolling(c, root):
			out.append(c)
		return
	for ch: Node in n.get_children():
		_collect_clipped(ch, out, root, paged)


## c를 처음으로 다 가린 자르는 조상(없으면 null — c가 보인다)
static func hidden_by(c: Control, root: Node = null) -> Control:
	var r: Rect2 = c.get_global_rect()
	var stop: Node = root.get_parent() if root != null else null
	var n: Node = c.get_parent()
	while n != null and n != stop:
		if n is Control and (n as Control).clip_contents:
			r = r.intersection((n as Control).get_global_rect())
			if not r.has_area():
				return n as Control
		n = n.get_parent()
	return null


## (CR-AX-7) 넘긴 뒤 보이는 사각형: c가 넘길 수 있는 ScrollContainer 안에서 일부만 보이면 = c 사각형(그 스크롤의 보이는 크기로 자름), 아니면 visible_rect
static func scrolled_rect(c: Control, root: Node = null) -> Rect2:
	var vr: Rect2 = visible_rect(c, root)
	var full: Rect2 = c.get_global_rect()
	if vr.size.x + EPS >= full.size.x and vr.size.y + EPS >= full.size.y:
		return vr
	var n: Node = c.get_parent()
	var stop: Node = root.get_parent() if root != null else null
	while n != null and n != stop:
		if n is ScrollContainer:
			var sc: ScrollContainer = n
			if sc.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED or sc.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
				var room: Vector2 = visible_rect(sc, root).size
				if room.x > 0.0 and room.y > 0.0:
					return Rect2(full.position, Vector2(minf(full.size.x, room.x), minf(full.size.y, room.y)))
		n = n.get_parent()
	return vr


## 다 가려진 c를 넘겨서 볼 수 있는가: c와 가린 조상 사이(가린 조상 포함)에 넘길 수 있는 ScrollContainer가 있고 그 스크롤이 (일부라도) 보인다
static func reachable_by_scrolling(c: Control, root: Node = null) -> bool:
	var hider: Control = hidden_by(c, root)
	if hider == null:
		return true
	var n: Node = c.get_parent()
	while n != null:
		if n is ScrollContainer:
			var s: ScrollContainer = n
			var can_scroll: bool = s.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED \
					or s.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED
			if can_scroll and visible_rect(s, root).has_area():
				return true
		if n == hider:
			break
		n = n.get_parent()
	return false


static func is_primary(c: Control) -> bool:
	return c is BaseButton and PRIMARY_VARIATIONS.has(c.theme_type_variation)


static func is_bar(c: Control) -> bool:
	return BAR_VARIATIONS.has(c.theme_type_variation)


## 표시용 이름(시험 실패 줄) — 화면 루트 기준 상대 경로
static func label_of(c: Node, root: Node) -> String:
	if root != null and (root == c or root.is_ancestor_of(c)):
		return String(root.get_path_to(c))
	return String(c.name)


## UX-A01: 히트 영역 ≥ 64×64(AUX_GROUP ≥ 48), 주 행동 높이 ≥ 80·너비 ≥ 200. exempt = {라벨: 이유}(UI_UX_SPEC §11.2 "예외 목록").
## (P6-D — CR-AX-7) after_scroll = 넘기는 쪽(넘길 수 있는 ScrollContainer)에 일부만 보이는 컨트롤은 **넘겨 다 보이게 한 뒤** 크기로 잰다
## (`scrolled_rect` — 그 스크롤의 보이는 사각형 크기 안에서 컨트롤 크기. 아이가 넘겨서 누르는 크기 — 실제로 넘겨 재는 화면 순회와 같은 값)
static func min_size_problems(controls: Array[Control], root: Node, where: String, exempt: Dictionary = {}, after_scroll: bool = false) -> PackedStringArray:
	var out := PackedStringArray()
	for c: Control in controls:
		var name: String = label_of(c, root)
		if exempt.has(name):
			continue
		var s: Vector2 = (scrolled_rect(c, root) if after_scroll else visible_rect(c, root)).size        # CR-F4 — 보이는 부분
		var need: float = AUX_HIT_MIN if c.is_in_group(AUX_GROUP) else HIT_MIN
		if s.x + EPS < need or s.y + EPS < need:
			out.append("%s: %s hit area %.1fx%.1f < %dx%d" % [where, name, s.x, s.y, int(need), int(need)])
		if is_primary(c) and (s.y + EPS < PRIMARY_MIN_H or s.x + EPS < PRIMARY_MIN_W):
			out.append("%s: %s primary action %.1fx%.1f < %dx%d (UX-R08)" % [where, name, s.x, s.y, int(PRIMARY_MIN_W), int(PRIMARY_MIN_H)])
	return out


## 두 사각형 사이 거리(논리 px). 넓이가 있는 겹침이면 −1(겹침), 맞닿으면 0, 떨어져 있으면 가장 가까운 두 점 사이 거리.
static func rect_gap(a: Rect2, b: Rect2) -> float:
	var dx: float = maxf(0.0, maxf(a.position.x - b.end.x, b.position.x - a.end.x))
	var dy: float = maxf(0.0, maxf(a.position.y - b.end.y, b.position.y - a.end.y))
	if dx == 0.0 and dy == 0.0:
		var ix: float = minf(a.end.x, b.end.x) - maxf(a.position.x, b.position.x)
		var iy: float = minf(a.end.y, b.end.y) - maxf(a.position.y, b.position.y)
		return -1.0 if ix > EPS and iy > EPS else 0.0
	return sqrt(dx * dx + dy * dy)


## UX-A02: 히트 영역 쌍마다 겹침 0, 간격 ≥ 12(둘 다 제어 바 버튼이면 ≥ 16). 한쪽이 다른 쪽 안(조상·자손)인 쌍은 하나의 컨트롤이라 보지 않는다.
static func spacing_problems(controls: Array[Control], root: Node, where: String, exempt: Dictionary = {}) -> PackedStringArray:
	var out := PackedStringArray()
	for i: int in range(controls.size()):
		for j: int in range(i + 1, controls.size()):
			var a: Control = controls[i]
			var b: Control = controls[j]
			if a.is_ancestor_of(b) or b.is_ancestor_of(a):
				continue
			var na: String = label_of(a, root)
			var nb: String = label_of(b, root)
			if exempt.has(na + " | " + nb) or exempt.has(nb + " | " + na):
				continue
			var ra: Rect2 = visible_rect(a, root)                 # CR-F4 — 보이는 사각형끼리(다 가려진 쪽이 있으면 누를 수 없으니 보지 않는다)
			var rb: Rect2 = visible_rect(b, root)
			if not ra.has_area() or not rb.has_area():
				continue
			var gap: float = rect_gap(ra, rb)
			var need: float = BAR_GAP_MIN if is_bar(a) and is_bar(b) else GAP_MIN
			if gap < 0.0:
				out.append("%s: %s overlaps %s" % [where, na, nb])
			elif gap + EPS < need:
				out.append("%s: %s and %s only %.1f px apart (< %d)" % [where, na, nb, gap, int(need)])
	return out


## UX-A06: 화면 루트 아래 보이는 주 행동(PrimaryButton·RunButton 변형) 수
static func primary_count(root: Node) -> int:
	var n := 0
	for c: Control in hit_controls(root):
		if is_primary(c):
			n += 1
	return n


# ================================================================================================ UX-A04 — 글자 크기
## Theme 타입의 글자 크기 역할(FONT_ROLES — 없으면 바탕 타입, 그것도 없으면 "any")
static func font_role(theme: Theme, type_name: String) -> String:
	if FONT_ROLES.has(type_name):
		return String(FONT_ROLES[type_name])
	var base: StringName = theme.get_type_variation_base(type_name)
	if base != &"" and FONT_ROLES.has(String(base)):
		var r := String(FONT_ROLES[String(base)])
		return "button" if r == "button" else "any"
	return "any"


static func role_problem(role: String, size: int, what: String) -> String:
	if size < FONT_MIN:
		return "%s font_size %d < %d (UX-R09 minimum)" % [what, size, FONT_MIN]
	if role == "body" and size < BODY_MIN:
		return "%s body font_size %d < %d" % [what, size, BODY_MIN]
	if role == "button" and size < BUTTON_MIN:
		return "%s button font_size %d < %d" % [what, size, BUTTON_MIN]
	if role == "title" and (size < TITLE_RANGE.x or size > TITLE_RANGE.y):
		return "%s title font_size %d outside %d~%d" % [what, size, TITLE_RANGE.x, TITLE_RANGE.y]
	return ""


## Theme 전체: 기본 글자 크기(본문) · 모든 타입의 font_size 항목. 반환 = 문제 줄(빈 = 통과). checked에 (타입, 크기)를 적는다(보고용).
static func theme_font_problems(theme: Theme, checked: Array[String] = []) -> PackedStringArray:
	var out := PackedStringArray()
	if theme.has_default_font_size():
		checked.append("(default) %d" % theme.default_font_size)
		var p0: String = role_problem("body", theme.default_font_size, "Theme default")
		if p0 != "":
			out.append(p0)
	for t: String in theme.get_font_size_type_list():
		for item: String in theme.get_font_size_list(t):
			var size: int = theme.get_font_size(item, t)
			checked.append("%s.%s %d" % [t, item, size])
			var p: String = role_problem(font_role(theme, t), size, "%s.%s" % [t, item])
			if p != "":
				out.append(p)
	return out


## 화면 나무: 보이는 글자 컨트롤마다 실제로 쓰는 글자 크기(테마 + 덮어쓰기) ≥ 22. 반환 = 문제 줄. count에 잰 컨트롤 수를 더한다.
static func control_font_problems(root: Node, where: String, count: Array[int] = []) -> PackedStringArray:
	var out := PackedStringArray()
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
			continue
		for ch: Node in n.get_children():
			stack.append(ch)
		var item := &""
		if n is Label or n is Button or n is LineEdit or n is TextEdit:
			item = &"font_size"
		elif n is RichTextLabel:
			item = &"normal_font_size"
		if item == &"":
			continue
		var c: Control = n
		var text: String = String(c.get(&"text"))
		if text.strip_edges().is_empty():
			continue
		if not count.is_empty():
			count[0] += 1
		var size: int = c.get_theme_font_size(item)
		if size < FONT_MIN:
			out.append("%s: %s font_size %d < %d" % [where, label_of(c, root), size, FONT_MIN])
	return out


# ================================================================================================ UX-A05 — 대비 · 색각 모사
static func srgb_to_linear(v: float) -> float:
	return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)


## WCAG 2.x 상대 휘도(불투명 색 — 알파는 보지 않는다)
static func relative_luminance(c: Color) -> float:
	return 0.2126 * srgb_to_linear(c.r) + 0.7152 * srgb_to_linear(c.g) + 0.0722 * srgb_to_linear(c.b)


static func contrast_ratio(a: Color, b: Color) -> float:
	var la: float = relative_luminance(a)
	var lb: float = relative_luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


## (P6-D — PHASE6_STEP3_BRIEF §3 4) **화면 위 글자 대비 · 글 잘림 숫자**(테마 값 — 그림 없이, headless). 부르는 쪽이 설정(고대비·글자 크기·언어)을 바꿔
## 연 화면 나무를 넘긴다. 바탕색 = 컨트롤 자기(단추 normal · 패널 panel) → 조상 차례로 처음 만나는 **채운** StyleBoxFlat(draw_center · 알파 ≥ 0.5)의
## bg_color. modulate = 글과 바탕이 같이 받는 몫(바탕 노드부터 위)은 rgb만(알파는 둘을 같이 뒤와 섞을 뿐 — 나타나기·사라지기 연출 중간에 재도 같은 값),
## 글만 받는 몫(글 노드부터 바탕 노드 아래까지)은 알파까지. 그런 상자가 없으면(3D·그림 위 글) 판정 밖(no_bg 수). 글자색 알파 < 1이면 바탕과 섞은 색. 끈 단추 글은 보지 않는다(WCAG 1.4.3 예외).
const BACKDROP_ALPHA_MIN: float = 0.5


## 컨트롤 c의 바탕색(위 규칙). from_parent = 자기 상자를 건너뜀(포커스 링 바깥 바탕). 없으면 null
static func backdrop_color(c: Control, from_parent: bool = false) -> Variant:
	var k: Control = backdrop_node(c, from_parent)
	if k == null:
		return null
	var col: Color = _backdrop_flat(k).bg_color * k.self_modulate * _chain_rgb(k)
	col.a = 1.0
	return col


## 글·링 바로 뒤를 채우는 노드(자기부터 또는 부모부터 위로 첫 채운 StyleBoxFlat — 단추 normal · panel, 알파 ≥ BACKDROP_ALPHA_MIN) — 없으면 null.
## 올라가는 길에 **그림**(TextureRect · SubViewportContainer — 3D 보드·미리보기 그림)이 그 노드 위 · 우리 컨트롤 아래에 깔려 컨트롤 가운데를 덮으면 null
## (바탕 = 그림 — 테마 값으로 정할 수 없음, 창 그림 몫). 예: 보드 덧판 단추 뒤 = BoardTexture(3D 그림)이지 BoardFrame(Panel 기본 상자)이 아니다
static func backdrop_node(c: Control, from_parent: bool = false) -> Control:
	var n: Node = c.get_parent() if from_parent else c
	var above: Node = c if from_parent else null
	while n != null:
		if n is Control and (n as Control).is_visible_in_tree():
			if above != null and _picture_under(n, above, c):
				return null
			if _backdrop_flat(n as Control) != null:
				return n as Control
		above = n
		n = n.get_parent()
	return null


## parent의 자식 중 above보다 먼저 그려지는(앞 차례) 보이는 그림 컨트롤이 c 가운데를 덮는가
static func _picture_under(parent: Node, above: Node, c: Control) -> bool:
	var at: Vector2 = c.get_global_rect().get_center()
	for k: Node in parent.get_children():
		if k == above:
			return false
		if (k is TextureRect or k is SubViewportContainer) and (k as Control).is_visible_in_tree() and (k as Control).get_global_rect().has_point(at):
			return true
	return false


static func _backdrop_flat(k: Control) -> StyleBoxFlat:
	for box_name: StringName in ([&"normal", &"panel"] if k is BaseButton or k is LineEdit else [&"panel"]):
		if k.has_theme_stylebox(box_name):
			var sb: StyleBox = k.get_theme_stylebox(box_name)
			if sb is StyleBoxFlat and (sb as StyleBoxFlat).draw_center and (sb as StyleBoxFlat).bg_color.a >= BACKDROP_ALPHA_MIN:
				return sb as StyleBoxFlat
	return null


## 노드부터 위로 modulate의 rgb 곱(알파 = 1) — 글과 바탕이 같이 받는 몫. 알파는 둘을 같이 뒤 장면과 섞을 뿐(나타나기·사라지기 연출 중간)이라 대비에서 뺀다
static func _chain_rgb(k: CanvasItem) -> Color:
	var m := Color(1, 1, 1, 1)
	var n: Node = k
	while n != null and n is CanvasItem:
		m *= (n as CanvasItem).modulate
		n = n.get_parent()
	m.a = 1.0
	return m


## 글 노드 c의 글자색 곱: c의 self_modulate × c부터 바탕 노드 k 바로 아래까지의 modulate(바탕과 따로 받는 몫 — 알파 포함) × k 위로의 rgb(같이 받는 몫)
static func _text_modulate(c: CanvasItem, k: CanvasItem) -> Color:
	var m: Color = c.self_modulate
	var n: Node = c
	while n != null and n is CanvasItem and n != k:
		m *= (n as CanvasItem).modulate
		n = n.get_parent()
	if k != null:
		m *= _chain_rgb(k)
	return m


## 글이 있는 보이는 컨트롤(Label · Button · 글 칸 LineEdit — 끈 단추 제외)마다 글자–바탕 대비. 글 칸은 쓴 글, 비었으면 자리 글을 재고, 반투명 칸이면 뒤 색과 섞은
## 보이는 색으로 본다(BUG-0115 — 60 % 검정 칸이 카드 위에서 회색으로 보여 글이 흐린데 글 칸을 재지 않아 놓쳤다). → {"n", "min", "min_at", "below": [줄], "no_bg", "need"}.
## need = 고대비면 CONTRAST_HIGH(7) · 아니면 단추(굵은 글) 24 px 이상 CONTRAST_LARGE(3) · 그 밖 CONTRAST_TEXT(4.5)
static func text_contrast(root: Node, where: String, high_contrast: bool) -> Dictionary:
	var out: Dictionary = {"n": 0, "min": INF, "min_at": "", "min_detail": "", "below": PackedStringArray(), "no_bg": 0}
	var below := PackedStringArray()
	var nodes: Array[Node] = root.find_children("*", "Control", true, false)
	for n: Node in nodes:
		var c: Control = n
		if not c.is_visible_in_tree() or not visible_rect(c, root).has_area():
			continue
		var text: String = ""
		var color_name: StringName = &"font_color"
		if c is Label:
			text = (c as Label).text
		elif c is Button:
			if (c as Button).disabled:
				continue
			text = (c as Button).text
		elif c is LineEdit:
			text = (c as LineEdit).text
			if text.is_empty():
				text = (c as LineEdit).placeholder_text
				color_name = &"font_placeholder_color"
		else:
			continue
		if text.strip_edges().is_empty():
			continue
		var k: Control = backdrop_node(c)
		if k == null:
			out["no_bg"] = int(out["no_bg"]) + 1
			continue
		var bg: Variant = backdrop_color(c)
		if k is LineEdit and _backdrop_flat(k).bg_color.a < 1.0:
			var under: Variant = backdrop_color(k, true)
			if under != null:
				bg = (under as Color).lerp(bg as Color, _backdrop_flat(k).bg_color.a)
		var fg: Color = c.get_theme_color(color_name) * _text_modulate(c, k)
		var seen: Color = (bg as Color).lerp(Color(fg.r, fg.g, fg.b, 1.0), clampf(fg.a, 0.0, 1.0))
		var ratio: float = contrast_ratio(seen, bg as Color)
		var size: int = c.get_theme_font_size(&"font_size")
		var need: float = CONTRAST_HIGH if high_contrast else (CONTRAST_LARGE if c is Button and size >= BODY_MIN else CONTRAST_TEXT)
		out["n"] = int(out["n"]) + 1
		var detail: String = "%s: %s text contrast %.2f < %.1f (font %s on %s)" % [where, label_of(c, root), ratio, need, seen.to_html(false),
				(bg as Color).to_html(false)]
		if ratio < float(out["min"]):
			out["min"] = ratio
			out["min_at"] = label_of(c, root)
			out["min_detail"] = detail
		if ratio + 0.005 < need:
			below.append(detail)
	out["below"] = below
	if int(out["n"]) == 0:
		out["min"] = 0.0
	return out


## 글 잘림: 보이는 Label · Button의 글이 자기 사각형에 다 들어가지 않음 — 줄바꿈 Label = 줄 수 > 보이는 줄 수 · 한 줄 = **자르지 않을 때 엔진이 원하는
## 최소 폭**(번역된 글 · 글꼴 · 상자 여백 · 아이콘 상한 — 엔진 계산 그대로: 자르기·줄임표를 잠깐 끄고 get_minimum_size를 읽고 되돌린다) > 실제 폭.
## 자르기·줄임표 설정이면 "cut", 아니면(컨테이너 밖에서 최소보다 작게 놓임) "overflows". 글 폭을 따로 계산하지 않는 까닭: Button·Label.text는 번역 키를
## 담고 화면은 번역된 글을 그린다(자동 번역) · 아이콘은 icon_max_width로 줄어든다 — 손 계산은 둘 다 틀렸다(P6-D 첫 실행 7,449줄 거짓). → 문제 줄
static func text_clip_problems(root: Node, where: String) -> PackedStringArray:
	var out := PackedStringArray()
	for n: Node in root.find_children("*", "Control", true, false):
		var c: Control = n
		if not c.is_visible_in_tree() or not visible_rect(c, root).has_area():
			continue
		if c is Label:
			var l: Label = c
			if l.text.strip_edges().is_empty():
				continue
			if l.autowrap_mode != TextServer.AUTOWRAP_OFF:
				if l.get_line_count() > l.get_visible_line_count():
					out.append("%s: %s shows %d of %d lines" % [where, label_of(c, root), l.get_visible_line_count(), l.get_line_count()])
				continue
			var cuts: bool = l.clip_text or l.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING
			var need: float = _uncut_min_width(l)
			if need > l.size.x + EPS:
				out.append("%s: %s text needs %.0f px > width %.0f px (%s)" % [where, label_of(c, root), need, l.size.x, "cut" if cuts else "overflows"])
		elif c is Button:
			var b: Button = c
			if b.text.strip_edges().is_empty() or b.autowrap_mode != TextServer.AUTOWRAP_OFF:
				continue
			var cuts2: bool = b.clip_text or b.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING
			var need2: float = _uncut_min_width(b)
			if need2 > b.size.x + EPS:
				out.append("%s: %s text needs %.0f px > width %.0f px (%s)" % [where, label_of(c, root), need2, b.size.x, "cut" if cuts2 else "overflows"])
	return out


## 자르기 · 줄임표를 끈 최소 폭(엔진 get_minimum_size — custom_minimum_size 제외). 바꾼 두 속성은 같은 프레임 안에 되돌린다(배치는 다음 프레임 — 같은 값)
static func _uncut_min_width(c: Control) -> float:
	if c is Label:
		var l: Label = c
		var clip0: bool = l.clip_text
		var over0: TextServer.OverrunBehavior = l.text_overrun_behavior
		if not clip0 and over0 == TextServer.OVERRUN_NO_TRIMMING:
			return l.get_minimum_size().x
		l.clip_text = false
		l.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		var w: float = l.get_minimum_size().x
		l.clip_text = clip0
		l.text_overrun_behavior = over0
		return w
	var b: Button = c as Button
	if b == null:
		return 0.0
	var clip1: bool = b.clip_text
	var over1: TextServer.OverrunBehavior = b.text_overrun_behavior
	if not clip1 and over1 == TextServer.OVERRUN_NO_TRIMMING:
		return b.get_minimum_size().x
	b.clip_text = false
	b.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	var w2: float = b.get_minimum_size().x
	b.clip_text = clip1
	b.text_overrun_behavior = over1
	return w2


## 색 → CIE Lab(D65). vision = "normal" | "protan" | "deutan" | "tritan"(Machado 1.0을 선형 RGB에, 0~1로 자른 뒤)
static func to_lab(c: Color, vision: String = "normal") -> PackedFloat64Array:
	var rgb := PackedFloat64Array([srgb_to_linear(c.r), srgb_to_linear(c.g), srgb_to_linear(c.b)])
	if vision != "normal":
		var m: Array = MACHADO_1_0[vision]
		var sim := PackedFloat64Array([0.0, 0.0, 0.0])
		for i: int in range(3):
			var row: Array = m[i]
			sim[i] = clampf(float(row[0]) * rgb[0] + float(row[1]) * rgb[1] + float(row[2]) * rgb[2], 0.0, 1.0)
		rgb = sim
	var x: float = 0.4124564 * rgb[0] + 0.3575761 * rgb[1] + 0.1804375 * rgb[2]
	var y: float = 0.2126729 * rgb[0] + 0.7151522 * rgb[1] + 0.0721750 * rgb[2]
	var z: float = 0.0193339 * rgb[0] + 0.1191920 * rgb[1] + 0.9503041 * rgb[2]
	var fx: float = _lab_f(x / 0.95047)
	var fy: float = _lab_f(y)
	var fz: float = _lab_f(z / 1.08883)
	return PackedFloat64Array([116.0 * fy - 16.0, 500.0 * (fx - fy), 200.0 * (fy - fz)])


static func _lab_f(t: float) -> float:
	const D: float = 6.0 / 29.0
	return pow(t, 1.0 / 3.0) if t > D * D * D else t / (3.0 * D * D) + 4.0 / 29.0


## CIEDE2000 색 차이(Sharma·Wu·Dalal 2005 식 — kL = kC = kH = 1)
static func ciede2000(lab1: PackedFloat64Array, lab2: PackedFloat64Array) -> float:
	var c1: float = sqrt(lab1[1] * lab1[1] + lab1[2] * lab1[2])
	var c2: float = sqrt(lab2[1] * lab2[1] + lab2[2] * lab2[2])
	var cb7: float = pow((c1 + c2) * 0.5, 7.0)
	var g: float = 0.5 * (1.0 - sqrt(cb7 / (cb7 + pow(25.0, 7.0))))
	var a1p: float = (1.0 + g) * lab1[1]
	var a2p: float = (1.0 + g) * lab2[1]
	var c1p: float = sqrt(a1p * a1p + lab1[2] * lab1[2])
	var c2p: float = sqrt(a2p * a2p + lab2[2] * lab2[2])
	var h1p: float = fposmod(rad_to_deg(atan2(lab1[2], a1p)), 360.0) if c1p > 0.0 else 0.0
	var h2p: float = fposmod(rad_to_deg(atan2(lab2[2], a2p)), 360.0) if c2p > 0.0 else 0.0
	var dl: float = lab2[0] - lab1[0]
	var dc: float = c2p - c1p
	var dh := 0.0
	if c1p * c2p != 0.0:
		dh = h2p - h1p
		if dh > 180.0:
			dh -= 360.0
		elif dh < -180.0:
			dh += 360.0
	var d_h: float = 2.0 * sqrt(c1p * c2p) * sin(deg_to_rad(dh * 0.5))
	var lbp: float = (lab1[0] + lab2[0]) * 0.5
	var cbp: float = (c1p + c2p) * 0.5
	var hbp: float = h1p + h2p
	if c1p * c2p != 0.0:
		if absf(h1p - h2p) <= 180.0:
			hbp = (h1p + h2p) * 0.5
		elif h1p + h2p < 360.0:
			hbp = (h1p + h2p + 360.0) * 0.5
		else:
			hbp = (h1p + h2p - 360.0) * 0.5
	var t: float = 1.0 - 0.17 * cos(deg_to_rad(hbp - 30.0)) + 0.24 * cos(deg_to_rad(2.0 * hbp)) \
			+ 0.32 * cos(deg_to_rad(3.0 * hbp + 6.0)) - 0.20 * cos(deg_to_rad(4.0 * hbp - 63.0))
	var d_theta: float = 30.0 * exp(-pow((hbp - 275.0) / 25.0, 2.0))
	var cbp7: float = pow(cbp, 7.0)
	var rc: float = 2.0 * sqrt(cbp7 / (cbp7 + pow(25.0, 7.0)))
	var lm: float = (lbp - 50.0) * (lbp - 50.0)
	var sl: float = 1.0 + 0.015 * lm / sqrt(20.0 + lm)
	var sc: float = 1.0 + 0.045 * cbp
	var sh: float = 1.0 + 0.015 * cbp * t
	var rt: float = -sin(deg_to_rad(2.0 * d_theta)) * rc
	var x: float = dl / sl
	var y: float = dc / sc
	var z: float = d_h / sh
	return sqrt(x * x + y * y + z * z + rt * y * z)


## 색 묶음({이름: Color}) 안 모든 쌍의 CIEDE2000 최솟값 → {"value", "a", "b"}(정렬된 이름 쌍)
static func min_delta_e(colors: Dictionary, vision: String) -> Dictionary:
	var names: Array = colors.keys()
	names.sort()
	var best: Dictionary = {"value": INF, "a": "", "b": ""}
	for i: int in range(names.size()):
		for j: int in range(i + 1, names.size()):
			var d: float = ciede2000(to_lab(colors[names[i]] as Color, vision), to_lab(colors[names[j]] as Color, vision))
			if d < float(best["value"]):
				best = {"value": d, "a": String(names[i]), "b": String(names[j])}
	return best


# ================================================================================================ UX-A11 — 글자 범위
## 글 {출처: 글} → {코드 포인트: 처음 나온 출처}. 공백·줄바꿈·탭은 글리프가 필요 없어 뺀다.
static func text_codepoints(texts: Dictionary, into: Dictionary = {}) -> Dictionary:
	for where: Variant in texts.keys():
		var s: String = String(texts[where])
		for i: int in range(s.length()):
			var c: int = s.unicode_at(i)
			if c == 32 or c == 10 or c == 9 or c == 13:
				continue
			if not into.has(c):
				into[c] = String(where)
	return into


static func glyph_label(c: int, where: String) -> String:
	return "U+%04X '%s' (%s)" % [c, String.chr(c), where]


## 글꼴(대체 사슬 포함 — Font.has_char)이 못 그리는 글자 목록(정렬)
static func missing_glyphs(font: Font, chars: Dictionary) -> PackedStringArray:
	var miss := PackedStringArray()
	for c: Variant in chars.keys():
		if not font.has_char(int(c)):
			miss.append(glyph_label(int(c), String(chars[c])))
	miss.sort()
	return miss


## Core 카탈로그(CoreDataPort가 아는 모든 로케일 · 모든 카탈로그 파일) 글 → 코드 포인트. pseudo면 en에서 만든 의사 로케일 xx도.
## 읽지 못한 카탈로그는 "!<경로>" 키로 넣는다(부르는 쪽이 실패로 본다 — 조용히 빠지지 않게).
static func core_catalog_texts(pseudo: bool = true) -> Dictionary:
	var loader := CoreDataLoader.new()
	var texts: Dictionary = {}
	var en_messages: Dictionary = {}
	for loc: String in loader.list_catalog_locales():
		for path: String in loader.list_catalog_files(loc):
			var r := JsonCatalogLoader.parse(loader.read_catalog(path).text, path, loc, "core")
			if not r.ok:
				texts["!" + path] = ""
				continue
			var msgs: Dictionary = (r.value as Dictionary)["messages"]
			for k: Variant in msgs.keys():
				texts["%s:%s" % [loc, String(k)]] = String(msgs[k])
				if loc == "en":
					en_messages[k] = msgs[k]
	if pseudo:
		var xx: Dictionary = PseudoLocale.build(en_messages)
		for k: Variant in xx.keys():
			texts["xx:%s" % String(k)] = String(xx[k])
	return texts


static func core_catalog_chars(pseudo: bool = true) -> Dictionary:
	return text_codepoints(core_catalog_texts(pseudo))


## 폴더의 .ttf·.otf → {경로: Font}(가져온 FontFile)
static func bundled_fonts(dir: String) -> Dictionary:
	var out: Dictionary = {}
	if not DirAccess.dir_exists_absolute(dir):
		return out
	for f: String in DirAccess.get_files_at(dir):
		if f.get_extension().to_lower() in ["ttf", "otf"]:
			var font := load(dir.path_join(f)) as Font
			if font != null:
				out[dir.path_join(f)] = font
	return out
