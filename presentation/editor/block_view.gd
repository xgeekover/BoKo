class_name BlockView
extends Container
## 블록 하나의 모습(P3-F — UI_UX_SPEC §5.1 생김새 · §5.4 ㄷ자 중첩 · §5.5 숫자 칩 · §5.6 값 칸 · §4.9 BoKo 고유 모양 · §7.2 색).
## **발판 타일**: 윗면 = 카테고리 색, 아래 6 px 옆면 = 같은 색 × 0.75, 홈·돌기로 맞물리지 않고 왼쪽 **레일(길)** 위에 순서대로 놓인다
## (레일과 점은 블록을 담은 목록 RailList가 그린다). 시작은 모자 블록이 아니라 레일 위 "시작" 깃발 발판(ProgramAreaView).
## 모양: stack = 발판 타일 · c_block = 머리 + 왼쪽 팔 + 꼬리 캡 · e_block = 두 칸 + "그렇지 않으면" 띠 · hat = 위가 둥근 이름표 발판 ·
##   hexagon = 양끝이 뾰족한 알약(예·아니요 값) · reporter = 양끝이 둥근 알약(숫자 값).
## 배치는 AST에서 매번 계산한다(AST에 화면 좌표 없음 — CODING_ENGINE §3.1). 색은 Theme이 아니라 BlockStyles 표(§7.2·§7.8 — presentation/ui/theme/
## block_styles.gd, Queen D-061 CR-F2)에서 읽어 직접 그린다(모양이 StyleBox로 표현되지 않음).
## 누를 수 있는 부분(머리·칩·칸·빈 자리)은 Part 하나로 만들고 입력을 handler(Callable)로 넘긴다 — 해석은 BlockEditor.
## 보조 대상(숫자·이름 칩·식 칸·빈 몸통 ≥ 48 px)은 그룹 `ui_aux_target`(P3-D N-D-02 — 아니면 64로 잰다).

const AUX_GROUP: StringName = &"ui_aux_target"
const ICON_DIR: String = "res://assets/ui/icons/editor/"

const PROGRAM_BG := Color("#EEF5FF")        # §7.1 program.bg
const PROGRAM_GRID := Color("#D6E4F5")      # §7.1 program.grid
const WARN_YELLOW := Color("#FFD43B")       # §7.1 warn.yellow — 삽입 커서
const GLOW_STAR := Color("#FFE066")         # §7.1 glow.star — 현재 블록 레일 점
const RAIL := Color(0.1176, 0.1647, 0.2314, 0.35)     # 레일(ink 35%)
## (P5-E2) 힌트 2단계 빛남 테두리(UI_UX_SPEC §6.10 "accent 테두리 3 px" — accent = brand.blue §7.1 강조·선택): 타일 사각형 **안쪽**에 그린다
## (팔레트 스크롤이 자식을 잘라 바깥 테두리는 왼쪽이 잘린다 — 안쪽 흰 2 px 줄이 카테고리 색과 테두리를 가른다)
const GLOW_WIDTH: float = 3.0
const GLOW_GROW: float = 0.0
## (P6-ED CR-AX-4) 고대비에서 둘레 3 px 검정을 두르는 조각 모양(UI_UX_SPEC §7.1 "모든 컨트롤 3 px 테두리" · 블록 행 "3 px #000000 윤곽").
## 띠(band — 블록 안쪽 줄) · 아이콘 돌 · 빈 칸(점선이 이미 잉크) · 꾸밈 없는 줄은 뺀다
const HC_EDGED: Array[StringName] = [&"tile", &"tail", &"start", &"end", &"tool", &"palette", &"hat", &"pill", &"hex", &"chip", &"tag",
		&"trash", &"toggle_on", &"try"]

# --- (P8-E) 실행을 따라가는 표시(UI_UX_SPEC §5.6 · §6.2~§6.4 — 다음 블록 · 함수 실행 중 · 값 · 고르지 않은 몸통)
const NEXT_GROW: float = 4.0                # "다음" 점선 테두리 = 머리 바깥 4 px(블록 사이 12 px 안 — 바로 위의 커진 지금 블록 테두리와 닿지 않게)
const NEXT_GROW_NOW: float = 6.0            # 다음이 지금 블록 자신일 때(앞으로 가기 1/2) = 흰 · 잉크 테두리 바깥
const NEXT_WIDTH: float = 3.0
const SKIP_ALPHA: float = 0.4               # 고르지 않은 몸통의 불투명도(§6.3 "40 % 흐리게") — 고대비는 흐림 대신 빗금 + 점선(RailList)
const SKIP_HATCH: float = 22.0              # 고대비 빗금 간격
const GROW_SCALE: float = 1.04              # 지금 실행 중인 블록 머리(§6.2 "1.04배로 커짐 80 ms") — 그림만 커진다(칸 · 이웃 배치 · 누르는 자리는 그대로)
const GROW_SEC: float = 0.08
const FLASH_HOLD_SEC: float = 0.35          # 바뀐 값 반짝(§5.6): 노랗게 머묾 → 흐려짐. 머무는 동안 또 바뀌면 그대로 노랗다(깜빡임 1초 3번 넘지 않음 — UX-R19)
const FLASH_FADE_SEC: float = 0.35
# --- (P8-L) 어디가 문제였나 — 실패한 블록(BUG-0116 — UI_UX_SPEC §6.8-2) · 경고가 난 블록(BUG-0118 — §6.9)
const FAIL_RING: float = 5.0                # 실패 테두리 굵기(주황) — 바깥에 잉크 선, 안쪽에 종이 선(주황 · 노랑 블록 위에서도 끊겨 보이게)
const FAIL_GROW: float = 6.0                # 머리 밖으로 나가는 만큼(블록 사이 틈 12 안 — 잉크 선까지 8)
const GLOW_TIMES: int = 2                   # "빛" 두 번(1.2 s — 1초 3번 넘지 않음, UX-R19)
# --- (P8-L — BUG-0131, §6.14) 집기 · 끼움 반응
const LIFT_SHADOW: float = 20.0             # 끄는 블록의 그림자 번짐(놓인 블록의 옆면 6보다 훨씬 크다 — 들려 있다)
const LIFT_DROP: float = 14.0               #   그림자가 아래로 떨어진 거리
const RIM: float = 2.0                     # 블록 · 도구의 네 변 테두리(옆면과 같은 색 — 바탕이 비슷한 색이어도 또렷하게)
const SPARK_SEC: float = 0.35               # 끼운 자리의 레일 점 반짝
## 판단하는 문장(다음이면 "다음: 확인하기" — 어느 쪽으로 갈지는 판단한 뒤에야 안다). 디버거가 조건 설명을 만드는 블록과 같다
const JUDGE_BLOCKS: Array[StringName] = [&"if", &"if_else", &"repeat_until"]

# --- 모양별 기본(§5.1 표). 값 블록 유형 → 모양
const TYPE_SHAPE: Dictionary = {
	&"command": &"stack", &"variable": &"stack", &"function_call": &"stack", &"control": &"c_block",
	&"function_define": &"hat", &"sensor": &"hexagon", &"compare": &"hexagon", &"logic": &"hexagon",
	&"value": &"reporter", &"operator": &"reporter",
}
const EXPRESSION_TYPES: Array[StringName] = [&"sensor", &"compare", &"logic", &"value", &"operator"]
## 실행 중 꼬리에 진행을 보이는 반복(§6.3 반복 횟수 행)
const WRAPPED_LOOPS: Array[StringName] = [&"repeat_times", &"repeat_until", &"repeat_forever"]
## 변수 그림 이름 프리셋(GAME_DESIGN §8.5 — 함수는 ProgramModel.FUNC_LABELS). 아이콘 = editor/func_<a~h>.svg · var_<a~h>.svg
const VAR_LABELS: Array[String] = ["core.var.preset_a", "core.var.preset_b", "core.var.preset_c", "core.var.preset_d",
		"core.var.preset_e", "core.var.preset_f", "core.var.preset_g", "core.var.preset_h"]
const PRESET_LETTERS: String = "abcdefgh"


## 크기(논리 px — UI_UX_SPEC §4.2 표·§5.1·§5.4·§5.5. Regular / Compact)
class Metrics:
	extends RefCounted
	var compact: bool = false
	var row_h: float = 64.0          # 문장 블록 머리(옆면 포함)
	var expr_h: float = 48.0         # 값 블록(알약)
	var indent: float = 40.0         # 중첩 들여쓰기 = 팔 24 + 여백 16
	var arm: float = 24.0
	var tail_h: float = 40.0
	var band_h: float = 48.0
	var empty_h: float = 56.0
	var sep: float = 12.0            # 블록 줄 사이(UX-R06 히트 영역 간격 ≥ 12 — 메모 N-F-04)
	var root_pad: float = 28.0       # 맨 바깥 목록: 레일 칸(레일 = 블록 왼쪽 끝 − 12)
	var dot: float = 28.0            # 레일 점 지름
	var icon: float = 40.0
	var font: int = 26               # 블록 이름(§7.4 block)
	var chip_w: float = 56.0
	var chip_h: float = 48.0
	var socket_hex_w: float = 120.0
	var socket_round_w: float = 96.0
	var min_w: float = 200.0
	var lip: float = 6.0
	var radius: float = 14.0

	static func of(p_compact: bool) -> Metrics:
		var m := Metrics.new()
		m.compact = p_compact
		if p_compact:
			m.indent = 32.0
			m.icon = 32.0
			m.font = 24
		return m

	func nested_pad() -> float:
		return indent - arm


## 만들 때 쓰는 문맥
class Ctx:
	extends RefCounted
	var registry: BlockRegistry = null
	var program: ProgramModel = null     # 함수 이름 찾기(부르기 블록) — 없으면 함수 번호만
	var palette: PaletteSpec = null      # input_limits(숫자 칩 범위·고정 표시 — CE §3.8)
	var m: Metrics = null
	var handler: Callable = Callable()   # Part 입력 → BlockEditor
	var interactive: bool = true         # false = 끄는 유령·팔레트 미리 보기(입력 없음)
	var views: Dictionary = {}           # node_id → BlockView(만들면서 채움)
	var parts: Array = []                # 만든 Part 전부(칸·칩 — 드롭 후보 측정)
	var lists: Array = []                # 만든 RailList 전부
	var patterns: bool = false           # (P6-ED CR-AX-3) 설정 accessibility.color_patterns — 문장 블록 머리 왼쪽에 무늬 띠(Part.pattern)


# =====================================================================================================================
# Part — 누를 수 있거나 모양을 그리는 한 조각(머리·칩·칸·빈 몸통·꼬리·띠·시작/끝 발판·팔레트 타일·작은 단추)
# 자식은 가로 한 줄로 놓는다(가운데 맞춤). overlay = true인 자식은 줄에 넣지 않는다(겹쳐 그리는 단추).
# =====================================================================================================================
class Part:
	extends Container
	var role: StringName = &""          # head · chip · name_chip · socket · empty · start · end · palette · tool · try · deco
	var style: StringName = &"plain"    # tile · hat · pill · hex · chip · socket_hex · socket_round · empty · stone · band · tail · start · end · tool · try · plain
	var node_id: String = ""            # head: 자기 · chip/name_chip: 블록 · socket/empty: 부모 노드(""= 루트)
	var slot: StringName = &""          # socket: 식 슬롯 · input:<이름> / empty: 문장 슬롯 / chip: input:<이름>
	var param: StringName = &""         # chip·name_chip: 입력 이름
	var block_id: StringName = &""
	var block: BlockView = null         # 이 조각이 속한 블록(head·chip·socket)
	var fill: Color = Color.WHITE
	var side: Color = Color.WHITE
	var pad_l: float = 12.0
	var pad_t: float = 4.0
	var pad_r: float = 12.0
	var pad_b: float = 4.0
	var gap: float = 8.0
	var min_size: Vector2 = Vector2.ZERO
	var handler: Callable = Callable()
	var payload: Variant = null         # 팔레트: PaletteItem · 칩: {min,max,value} · 이름 칩: 현재 값
	# 상태(그리기)
	var selected: bool = false
	var highlight: bool = false
	var flagged: bool = false           # 놓을 수 없는 자리·검증 표시(주황)
	var cursor_on: bool = false         # 삽입 커서가 이 칸에(노란 점선)
	var hover: bool = false
	var dim: bool = false
	var pressed_look: bool = false
	var grow: float = 1.0               # (P8-E — §6.2) 그림 배율(지금 실행 중인 블록 머리 1.04) — apply_grow
	var flash: float = 0.0              # (P8-E — §5.6) 바뀐 값 반짝의 세기(1 = 노랑 → 0) — chip 꼴만
	var flash_ring: bool = false        # 움직임 줄이기 = 반짝 대신 둘레 고리만(같은 시간)
	var _flash_tween: Tween = null
	var next_mark: bool = false         # (P8-E) 한 단계에서 멈춰 있을 때 다음에 실행할 블록 — 바깥 점선 테두리(꼬리표는 RunTag)
	var shift: float = 0.0              # (P8-L — §6.8) 그림만 옆으로(실패 흔들기) — 배치 · 누르는 자리는 그대로(apply_grow)
	var fail_mark: bool = false         # (P8-L — §6.8) 실패한 블록 — 굵은 주황 테두리(배지는 BlockMark)
	var fail_ring: float = 1.0          #   그 테두리의 진하기(움직임 줄이기 = 흔들기 대신 두 번 깜빡)
	var fail_glow: float = 0.0          #   "빛"의 세기 0~1(한도 · 끝없는 되풀이)
	var warn_ring: float = 0.0          # (P8-L — §6.9) 「살펴볼 것」을 눌렀을 때 그 블록 반짝(노란 테두리)
	var glow: bool = false              # (P5-E2) 힌트 2단계 팔레트 빛남 — accent(brand.blue) 3 px 테두리 + 안쪽 흰 줄(흐린 타일에도 보임, UI_UX_SPEC §6.10)
	# (P6-ED CR-AX-4) 흰 조각(도구 단추·이름 칸·끝 발판 …)은 색 대신 테마 색 묶음 이름을 쥔다 — 그릴 때 읽어 고대비를 따라간다(빈 이름 = fill·side 그대로)
	var fill_token: StringName = &""
	var side_token: StringName = &""
	# (P6-ED CR-AX-3) 색 보조 무늬 띠(BlockStyles 색 이름 — 설정 color_patterns가 켜졌을 때만 채운다, 빈 이름 = 띠 없음)
	var pattern: StringName = &""
	# 마지막으로 그린 값(시험·진단 — _draw가 쓴 그대로): 바탕 · 고대비 윤곽(투명 = 없음) · 무늬 띠 사각형(크기 0 = 없음)
	var drawn_face: Color = Color(0, 0, 0, 0)
	var drawn_edge: Color = Color(0, 0, 0, 0)
	var drawn_band: Rect2 = Rect2()

	func _init(p_role: StringName = &"deco", p_style: StringName = &"plain") -> void:
		role = p_role
		style = p_style
		mouse_filter = Control.MOUSE_FILTER_IGNORE if p_role == &"deco" else Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_NONE if p_role == &"deco" else Control.FOCUS_CLICK
		if p_role != &"deco":
			mouse_entered.connect(_on_hover.bind(true))
			mouse_exited.connect(_on_hover.bind(false))

	func set_pad(l: float, t: float, r: float, b: float) -> void:
		pad_l = l
		pad_t = t
		pad_r = r
		pad_b = b

	## (P6-ED CR-AX-4) 바탕·옆면을 테마 색 묶음 이름으로(그릴 때 읽는다 — 고대비를 따라감)
	func use_tokens(p_fill: StringName, p_side: StringName) -> void:
		fill_token = p_fill
		side_token = p_side
		queue_redraw()

	## (P6-ED CR-AX-3) 무늬 띠 자리: 왼쪽 가장자리 안쪽 4 px — 둥근 모서리(모자 = 위 30)와 아래 옆면을 비킨다. 무늬가 없으면 크기 0
	func band_rect() -> Rect2:
		if pattern == &"":
			return Rect2()
		var top: float = 16.0 if style == &"hat" else 6.0
		var lip: float = 6.0 if style == &"tile" or style == &"hat" else 0.0
		return Rect2(4.0, top, ColorPatterns.BAND_WIDTH, maxf(0.0, size.y - lip - top - 6.0))

	func _on_hover(on: bool) -> void:
		hover = on
		queue_redraw()

	## 그림만 배율 grow로(가운데 기준 — 안에 든 글 · 칩도 함께). Control.scale이 아니라 **그리기 변환**에만 건다: scale은 누르는 자리까지 키워 이웃 머리와의
	## 간격이 12보다 좁아진다(UX-R06 — 10.7 px). 엔진은 다시 그릴 때마다 그리기 변환을 배치 값으로 되돌리므로 _draw에서도 다시 건다
	func apply_grow() -> void:
		RenderingServer.canvas_item_set_transform(get_canvas_item(), Transform2D(0.0, Vector2.ONE * grow, 0.0, position + size * 0.5 * (1.0 - grow) + Vector2(shift, 0.0)))

	## 값이 바뀌었다 — 잠깐 반짝(노랑 → 원래 바탕). reduce = 움직임 줄이기: 흐려지는 움직임 없이 둘레 고리만 같은 시간 보인다
	func flash_change(reduce: bool) -> void:
		if not is_inside_tree():
			return
		if _flash_tween != null and _flash_tween.is_valid():
			_flash_tween.kill()
		flash_ring = reduce
		_set_flash(0.0 if reduce else 1.0)
		_flash_tween = create_tween()
		_flash_tween.tween_interval(FLASH_HOLD_SEC)
		if reduce:
			_flash_tween.tween_interval(FLASH_FADE_SEC)
		else:
			_flash_tween.tween_method(_set_flash, 1.0, 0.0, FLASH_FADE_SEC)
		_flash_tween.tween_callback(end_flash)

	func end_flash() -> void:
		if _flash_tween != null and _flash_tween.is_valid():
			_flash_tween.kill()
		_flash_tween = null
		flash_ring = false
		_set_flash(0.0)

	func _set_flash(v: float) -> void:
		flash = v
		queue_redraw()

	func _row_children() -> Array[Control]:
		var out: Array[Control] = []
		for c: Node in get_children():
			if c is Control and (c as Control).visible and not (c as Control).has_meta(&"overlay"):
				out.append(c as Control)
		return out

	func _get_minimum_size() -> Vector2:
		var w: float = 0.0
		var h: float = 0.0
		var kids: Array[Control] = _row_children()
		for i: int in range(kids.size()):
			var s: Vector2 = kids[i].get_combined_minimum_size()
			w += s.x + (gap if i > 0 else 0.0)
			h = maxf(h, s.y)
		return Vector2(maxf(min_size.x, w + pad_l + pad_r), maxf(min_size.y, h + pad_t + pad_b))

	func _notification(what: int) -> void:
		if what == NOTIFICATION_SORT_CHILDREN:
			var x: float = pad_l
			var inner_h: float = size.y - pad_t - pad_b
			var kids: Array[Control] = _row_children()
			var used: float = 0.0
			var expanders: int = 0
			for i: int in range(kids.size()):
				used += kids[i].get_combined_minimum_size().x + (gap if i > 0 else 0.0)
				if kids[i].size_flags_horizontal & Control.SIZE_EXPAND:
					expanders += 1
			var extra: float = maxf(0.0, size.x - pad_l - pad_r - used) / float(maxi(1, expanders))   # 남는 폭 = 넓어지는 자식(맞춤 라벨)
			for c: Control in kids:
				var s: Vector2 = c.get_combined_minimum_size()
				var w: float = s.x + (extra if c.size_flags_horizontal & Control.SIZE_EXPAND else 0.0)
				fit_child_in_rect(c, Rect2(x, pad_t + (inner_h - s.y) * 0.5, w, s.y))
				x += w + gap
		elif what == NOTIFICATION_FOCUS_ENTER or what == NOTIFICATION_FOCUS_EXIT:
			queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if handler.is_valid():
			handler.call(self, event)

	func _draw() -> void:
		if grow != 1.0 or shift != 0.0:
			apply_grow()
		var r := Rect2(Vector2.ZERO, size)
		var hc: bool = BlockView.is_high_contrast(self)
		var ink: Color = BlockView.pal(self, &"ink")
		var ink_soft: Color = BlockView.pal(self, &"ink_soft")
		var paper: Color = BlockView.pal(self, &"paper")
		var face: Color = fill if fill_token == &"" else BlockView.pal(self, fill_token)
		var edge_c: Color = side if side_token == &"" else BlockView.pal(self, side_token)
		if dim:
			face = face.lerp(BlockView.pal(self, &"disabled_bg"), 0.6)
		var veil: float = 1.0 if hc else 0.55               # 고대비 = 투명도 효과 끔(§7.1)
		match style:
			&"tool":
				_draw_tool(r, face, edge_c, hc)
			&"tile", &"tail", &"start", &"end", &"palette":
				var lip: float = 6.0 if not pressed_look else 2.0
				draw_style_box(BlockView.box(face.lightened(0.12) if hover and role != &"head" else face, edge_c, 14.0, lip, RIM), r)
			&"hat":
				var b: StyleBoxFlat = BlockView.box(face, edge_c, 14.0, 6.0, RIM)
				b.corner_radius_top_left = 30
				b.corner_radius_top_right = 30
				draw_style_box(b, r)
			&"pill":
				draw_style_box(BlockView.box(face, edge_c, r.size.y * 0.5, 0.0, 2.0), r)
			&"hex":
				BlockView.draw_hex(self, r, face, edge_c)
			&"chip":
				var cb: StyleBoxFlat = BlockView.box(paper.lerp(BlockView.pal(self, &"warn_yellow"), flash), ink_soft if hover else BlockView.soft(edge_c), 12.0, 0.0, 2.0)
				draw_style_box(cb, r)
			&"socket_hex":
				BlockView.draw_hex(self, r, Color(paper, veil), ink_soft, true)
			&"socket_round":
				BlockView.draw_dashed_rect(self, r, Color(paper, veil), ink_soft, r.size.y * 0.5)
			&"empty":
				BlockView.draw_dashed_rect(self, r.grow(-2.0), Color(face, 0.10), ink_soft, 12.0)
			&"stone":
				draw_circle(r.get_center(), minf(r.size.x, r.size.y) * 0.5, Color(paper, 1.0 if hc else 0.92))
			&"tag":
				var wy: Color = BlockView.pal(self, &"warn_yellow")
				draw_style_box(BlockView.box(wy, wy.darkened(0.25), 10.0, 0.0, 2.0), r)
			&"trash":
				var oops: Color = BlockView.pal(self, &"oops_orange")
				draw_style_box(BlockView.box(oops.lightened(0.2) if hover else paper, BlockView.pal(self, &"oops_line"), 24.0, 0.0, 3.0), r)
			&"toggle_on":
				var by: Color = BlockView.pal(self, &"brand_yellow")
				draw_style_box(BlockView.box(by, by.darkened(0.25), 14.0, 2.0), r)
			&"band":
				draw_rect(r, face)
			&"try":
				var go: Color = BlockView.pal(self, &"go_green")
				draw_circle(r.get_center(), minf(r.size.x, r.size.y) * 0.5 - 1.0, go.lightened(0.1) if hover else go)
				draw_arc(r.get_center(), minf(r.size.x, r.size.y) * 0.5 - 1.0, 0.0, TAU, 32, ink, 2.0, true)
		drawn_face = face
		drawn_band = band_rect()
		if drawn_band.size.x > 0.0:
			ColorPatterns.draw_band(self, drawn_band, pattern, hc)       # (P6-ED CR-AX-3) 무늬 띠 — 고대비면 띠 둘레 3 px 검정
		drawn_edge = Color(0, 0, 0, 0)
		if hc and HC_EDGED.has(style):
			_hc_edge(r, ink)                                            # (P6-ED CR-AX-4) 고대비 = 블록·조각 둘레 3 px 검정(§7.1)
		if flagged:
			BlockView.outline(self, r, BlockView.pal(self, &"oops_line"), 4.0)
		if selected:
			BlockView.outline(self, r, paper, 4.0)
		if highlight:
			BlockView.outline(self, r.grow(3.0), ink, 2.0)
			BlockView.outline(self, r, paper, 4.0)
		if warn_ring > 0.0:
			BlockView.outline(self, r.grow(FAIL_GROW + 2.0), Color(ink, warn_ring), 2.0, 22.0)
			BlockView.outline(self, r.grow(FAIL_GROW), Color(BlockView.pal(self, &"warn_yellow"), warn_ring), FAIL_RING, 20.0)
		if fail_mark:
			_draw_fail(r, ink, paper, hc)
		if flash_ring:
			BlockView.outline(self, r.grow(5.0), BlockView.pal(self, &"brand_blue"), 4.0, 16.0)
		if next_mark:
			BlockView.draw_dashed_rect(self, r.grow(NEXT_GROW_NOW if highlight else NEXT_GROW), Color(0, 0, 0, 0), BlockView.pal(self, &"brand_blue"), 16.0, NEXT_WIDTH)
		if cursor_on:
			BlockView.draw_dashed_rect(self, r.grow(3.0), Color(0, 0, 0, 0), BlockView.pal(self, &"warn_yellow").darkened(0.15), 12.0, 3.0)
		if glow:
			BlockView.outline(self, r.grow(GLOW_GROW), BlockView.pal(self, &"brand_blue"), GLOW_WIDTH)
			BlockView.outline(self, r.grow(GLOW_GROW - GLOW_WIDTH), paper, 2.0)
		if has_focus() and role != &"head" and role != &"palette":
			BlockView.outline(self, r.grow(3.0), ink, float(UiTokens.HC_FOCUS_OUTER) if hc else 3.0)

	## (그림 다듬기 — D-193) 흰 도구 단추(되돌리기 · ▲▼ · ⋯ …): 테마 단추와 같은 말 — 네 변 테두리 + 옆면 · 올리면 하늘빛 · 못 누르면 눌린 채 회색(옆면 없음)
	func _draw_tool(r: Rect2, face: Color, edge_c: Color, hc: bool) -> void:
		var down: bool = dim or pressed_look
		var b: StyleBoxFlat = BlockView.box(face, edge_c, float(UiTokens.RADIUS_M), float(UiTokens.LIP_PRESSED if down else UiTokens.LIP), RIM)
		if down and not hc:                                         # 고대비 = 둘레 선(_hc_edge)이 조각 사각형 그대로라 내려앉히지 않는다
			b.expand_margin_top = -float(UiTokens.LIP - UiTokens.LIP_PRESSED)
		if not hc:
			if dim:
				b.border_color = UiTokens.DISABLED_LINE
			elif hover and fill_token == &"paper":
				b.bg_color = UiTokens.PRESS_BG if pressed_look else UiTokens.HOVER_BG
				b.border_color = UiTokens.HOVER_LINE
		draw_style_box(b, r)

	## (P8-L — §6.8) 실패한 블록의 테두리: 종이 선 · 굵은 주황 · 잉크 선(고대비 = 진한 주황 + 검정 3 px). 실행 중 강조(흰 테두리 + ▶ 별 점)와 굵기 · 색 · 배지가
	## 모두 다르다. 빛 = 주황 번짐이 바깥으로(두 번)
	func _draw_fail(r: Rect2, ink: Color, paper: Color, hc: bool) -> void:
		var rad: float = r.size.y * 0.5 if style == &"pill" else 14.0
		if fail_glow > 0.0:
			var warm: Color = BlockView.pal(self, &"oops_orange")
			for i: int in range(4):
				BlockView.outline(self, r.grow(FAIL_GROW + 6.0 + 4.0 * float(i)), Color(warm, fail_glow * (0.6 - 0.13 * float(i))), 5.0, rad + 10.0 + 4.0 * float(i))
		var line: Color = BlockView.pal(self, &"oops_line")
		BlockView.outline(self, r.grow(1.0), paper, 2.0, rad + 1.0)
		BlockView.outline(self, r.grow(FAIL_GROW + (3.0 if hc else 2.0)), Color(ink, fail_ring), 3.0 if hc else 2.0, rad + 8.0)
		BlockView.outline(self, r.grow(FAIL_GROW), Color(line, fail_ring), FAIL_RING, rad + 6.0)

	## 고대비 둘레(모양마다 — 육각 = 꺾은선 · 알약 = 반지름 h/2 · 모자 = 위 30 · 동그라미 = 원)
	func _hc_edge(r: Rect2, ink: Color) -> void:
		var w: float = float(UiTokens.HC_BORDER)
		match style:
			&"hex":
				var pts: PackedVector2Array = BlockView.hex_points(r.grow(-w * 0.5))
				pts.append(pts[0])
				draw_polyline(pts, ink, w, true)
			&"pill":
				BlockView.outline(self, r, ink, w, r.size.y * 0.5)
			&"hat":
				var b := StyleBoxFlat.new()
				b.draw_center = false
				b.set_border_width_all(int(w))
				b.border_color = ink
				b.set_corner_radius_all(14)
				b.corner_radius_top_left = 30
				b.corner_radius_top_right = 30
				b.anti_aliasing = true
				draw_style_box(b, r)
			&"try":
				draw_arc(r.get_center(), minf(r.size.x, r.size.y) * 0.5 - w * 0.5, 0.0, TAU, 32, ink, w, true)
			&"chip":
				BlockView.outline(self, r, ink, w, 12.0)
			&"tag":
				BlockView.outline(self, r, ink, w, 10.0)
			&"trash":
				BlockView.outline(self, r, ink, w, 24.0)
			_:
				BlockView.outline(self, r, ink, w)
		drawn_edge = ink


# =====================================================================================================================
# RunTag — (P8-E) 실행 중 블록 가장자리에 걸치는 작은 꼬리표(흰 바탕 · 잉크 글 · 색 테두리 — 잠금 베일 아래에서도 글이 읽힌다):
#   next · check = 머리 위 왼쪽("다음" · "다음: 확인하기") · calling = 부르기 블록 아래 오른쪽("⤵ 함수 실행 중" — 화살표는 그림, 동봉 글꼴에 ⤵가 없다) ·
#   value = 변수 이름 칩 아래 오른쪽("= 6").
# 겹쳐 그리는 조각이라 머리 크기·줄 배치를 바꾸지 않는다: 블록 사이 틈(12)과 머리 여백만 쓰고 글자·숫자 칩을 가리지 않는다. 누를 수 없다.
# =====================================================================================================================
class RunTag:
	extends Control
	const H: float = 26.0
	const PAD: float = 9.0
	const ARROW: float = 20.0           # ⤵ 그림 폭(글 앞)
	const FONT_PX: int = UiTokens.FONT_CAPTION
	const TOP: float = -18.0            # next · check: 머리 위로 나가는 만큼(틈 12 + 앞 블록 옆면 6 — 앞 블록 글에 닿지 않음)
	const HANG: float = 10.0            # calling: 머리 아래로 나가는 만큼(이름 칩 글을 가리지 않게)
	var kind: StringName = &""          # &"next" · &"check" · &"calling" · &"value"
	var edge: Color = UiTokens.INK
	var edge_token: StringName = &""
	var inset: float = 6.0              # next · check의 왼쪽 자리(P8-L — "!" 배지가 있으면 그 오른쪽으로)
	var _key: String = ""
	var _raw: String = ""

	func _init(p_kind: StringName, p_edge: Color = UiTokens.INK, p_edge_token: StringName = &"") -> void:
		kind = p_kind
		edge = p_edge
		edge_token = p_edge_token
		name = "Tag_" + String(p_kind)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false
		set_meta(&"overlay", true)

	## 문장 키로 보이기
	func show_key(key: String) -> void:
		_set_content(key, "")

	## 글자 그대로(숫자) 보이기
	func show_raw(t: String) -> void:
		_set_content("", t)

	func _set_content(key: String, raw: String) -> void:
		if visible and _key == key and _raw == raw:
			return
		var same_place: bool = visible and is_inside_tree()
		_key = key
		_raw = raw
		visible = true
		if same_place and is_equal_approx(_width(), size.x):
			queue_redraw()                                  # 숫자만 바뀌고 폭이 같다 — 자리는 그대로
		else:
			place()

	func shown_text() -> String:
		return tr(_key) if not _key.is_empty() else _raw

	func _notification(what: int) -> void:
		match what:
			NOTIFICATION_PARENTED:
				var p: Control = get_parent_control()
				if p != null and not p.resized.is_connected(place):
					p.resized.connect(place)                     # 블록을 다시 만든 뒤 첫 배치에서 부모 폭이 정해진다
			NOTIFICATION_TRANSLATION_CHANGED, NOTIFICATION_THEME_CHANGED, NOTIFICATION_ENTER_TREE:
				place()

	func _font() -> Font:
		return get_theme_font(&"font", &"MessageLabel")

	func _width() -> float:
		return ceilf(_font().get_string_size(shown_text(), HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_PX).x) + PAD * 2.0 + (ARROW if kind == &"calling" else 0.0)

	## 폭 = 글 폭, 자리 = 부모(머리 · 이름 칩) 가장자리
	func place() -> void:
		var p: Control = get_parent_control()
		if p == null or not visible or not is_inside_tree():
			return
		var w: float = _width()
		size = Vector2(w, H)
		match kind:
			&"calling":
				position = Vector2(_fit_x(p, maxf(18.0, p.size.x - w - 8.0)), p.size.y + HANG - H)
			&"value":
				position = Vector2(_fit_x(p, p.size.x - w + 3.0), p.size.y - 9.0)
			_:
				position = Vector2(_fit_x(p, inset), TOP)
		queue_redraw()

	## 좁은 화면에서 오른쪽 끝이 보이는 폭 밖이면 그만큼 왼쪽으로(가로로 넘기지 않아도 보이게 — 넘김 0일 때 자리로 센다)
	func _fit_x(p: Control, x: float) -> float:
		var left: float = 0.0                       # 내용 왼쪽 끝 → 부모 왼쪽 끝
		var n: Control = p
		while n != null:
			var up: Control = n.get_parent_control()
			if up is ScrollContainer:
				# 세로 막대 자리는 언제나 비운다 — 막대는 꼬리표 틈이 열리고 닫힐 때 생겼다 사라졌다 한다
				var seen: float = up.size.x
				if n is ProgramAreaView.Content and (n as ProgramAreaView.Content).visible_w > 0.0:
					seen = minf(seen, (n as ProgramAreaView.Content).visible_w)     # 긴 변수 이름이 띠를 넓히면 넘김 칸이 영역보다 넓어진다 — 보이는 폭으로
				seen -= (up as ScrollContainer).get_v_scroll_bar().get_combined_minimum_size().x + 4.0
				return maxf(-left, minf(x, seen - left - size.x))
			left += n.position.x
			n = up
		return x

	func _draw() -> void:
		var hc: bool = BlockView.is_high_contrast(self)
		var ink: Color = BlockView.pal(self, &"ink")
		var line: Color = ink if hc else (edge if edge_token == &"" else BlockView.pal(self, edge_token))
		draw_style_box(BlockView.box(BlockView.pal(self, &"paper"), line, H * 0.5, 0.0, float(UiTokens.HC_BORDER) if hc else 2.0), Rect2(Vector2.ZERO, size))
		var x: float = PAD
		if kind == &"calling":
			var c := Vector2(PAD + 6.0, H * 0.5)
			draw_polyline(PackedVector2Array([c + Vector2(-6.0, -6.0), c + Vector2(1.0, -5.0), c + Vector2(4.0, 0.0), c + Vector2(4.0, 5.0)]), ink, 2.5, true)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.5, 2.0), c + Vector2(8.5, 2.0), c + Vector2(4.0, 8.0)]), ink)
			x += ARROW
		var f: Font = _font()
		var base: float = H * 0.5 + (f.get_ascent(FONT_PX) - f.get_descent(FONT_PX)) * 0.5
		draw_string(f, Vector2(x, base), shown_text(), HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_PX, ink)


# =====================================================================================================================
# BlockMark — (P8-L) 블록 머리 왼쪽 위 모서리의 "!" 배지. 글이 아니라 그림이라 읽지 않아도 안다. 누를 수 없다.
#   fail(§6.8 — BUG-0116) = 큰 주황 **톱니**(만화의 "앗!") · warn(§6.9 — BUG-0118) = 작은 노란 **세모**(⚠ — 바로 옆의 노란 레일 점과도 모양이 다르다).
#   색 · 크기 · 모양이 모두 달라 색만으로 가르지 않는다. 자리 = 레일 점과 아이콘 돌 사이(번호 · 아이콘 · 글 · 숫자 칩을 가리지 않는다 — 왼쪽이라 가로로 넘기지 않아도 보인다).
# =====================================================================================================================
class BlockMark:
	extends Control
	const FAIL_R: float = 22.0
	const WARN_R: float = 18.0
	const FAIL_AT := Vector2(8.0, 0.0)      # 머리 왼쪽 위 모서리에서 배지 가운데까지
	const WARN_AT := Vector2(8.0, -1.0)
	const PILL_UP := Vector2(-4.0, -5.0)    # 값 알약(높이 48 — 안쪽 내용이 더 가깝다)은 조금 더 바깥으로
	const SPIKES: int = 11
	var kind: StringName = &"fail"

	func _init(p_kind: StringName) -> void:
		kind = p_kind
		name = "Mark_" + String(p_kind)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false
		set_meta(&"overlay", true)
		var r: float = radius()
		size = Vector2(r, r) * 2.0
		position = (FAIL_AT if kind == &"fail" else WARN_AT) - Vector2(r, r)

	func on_pill() -> void:
		position += PILL_UP

	func radius() -> float:
		return FAIL_R if kind == &"fail" else WARN_R

	func _notification(what: int) -> void:
		if what == NOTIFICATION_THEME_CHANGED:
			queue_redraw()

	func _draw() -> void:
		var hc: bool = BlockView.is_high_contrast(self)
		var ink: Color = BlockView.pal(self, &"ink")
		var c: Vector2 = size * 0.5
		var r: float = radius()
		var line: float = 3.0 if hc else 2.5
		var bar := Vector2(r * 0.21, r * 0.62)           # "!" 막대(폭 · 길이)
		if kind == &"fail":
			var pts: PackedVector2Array = spike_points(c, r - 1.5)
			draw_colored_polygon(pts, BlockView.pal(self, &"oops_orange"))
			pts.append(pts[0])
			draw_polyline(pts, ink, line, true)
		else:
			var tri: PackedVector2Array = triangle_points(c, r - 1.5)
			draw_colored_polygon(tri, BlockView.pal(self, &"warn_yellow"))
			tri.append(tri[0])
			draw_polyline(tri, ink, line, true)
			draw_line(Vector2(c.x, c.y - r * 0.3), Vector2(c.x, c.y + r * 0.18), ink, 4.0, true)
			draw_circle(Vector2(c.x, c.y + r * 0.46), 2.4, ink)
			return
		var top: float = c.y - r * 0.52
		draw_line(Vector2(c.x, top), Vector2(c.x, top + bar.y), ink, bar.x, true)
		draw_circle(Vector2(c.x, top), bar.x * 0.5, ink)
		draw_circle(Vector2(c.x, top + bar.y), bar.x * 0.5, ink)
		draw_circle(Vector2(c.x, c.y + r * 0.46), bar.x * 0.62, ink)

	## 모서리가 둥근 세모(위가 뾰족 — 아래로 조금 내려 앉혀 눈으로 가운데)
	static func triangle_points(c: Vector2, r: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		var soft_r: float = r * 0.24
		for i: int in range(3):
			var a: float = -PI * 0.5 + TAU * float(i) / 3.0
			var corner: Vector2 = c + Vector2(0.0, r * 0.12) + Vector2.from_angle(a) * (r - soft_r)
			for j: int in range(5):
				pts.append(corner + Vector2.from_angle(a - PI / 3.0 + TAU / 3.0 * float(j) / 4.0) * soft_r)
		return pts

	static func spike_points(c: Vector2, r: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i: int in range(SPIKES * 2):
			var a: float = -PI * 0.5 + PI * float(i) / float(SPIKES)
			pts.append(c + Vector2.from_angle(a) * (r if i % 2 == 0 else r * 0.76))
		return pts


# =====================================================================================================================
# InkLabel — (P6-ED CR-AX-4) 편집기 글의 색을 만들 때 굳히지 않고 테마 색 묶음(BokoPalette)에서 읽는다 → 고대비가 켜지고 꺼질 때 따라간다.
#   set_ink(색, on_block): 잉크·옅은 잉크·종이 색이면 그 묶음 이름으로, 그 밖(카테고리 글자색)은 그대로. on_block = 블록 윗면 위 글 —
#   고대비면 흰 이름판 위 검정(UI_UX_SPEC §7.1 블록 행). set_ink를 부르지 않은 라벨(맞춤 라벨 기본)은 테마 글자색 그대로(손대지 않음).
# =====================================================================================================================
class InkLabel:
	extends Label
	var ink_token: StringName = &""
	var ink_fixed: Color = UiTokens.INK
	var on_block: bool = false
	var _managed: bool = false
	var _hc_applied: int = -1           # 마지막으로 건 상태(0 보통 · 1 고대비) — 덮어쓰기가 부르는 THEME_CHANGED에서 다시 돌지 않게

	func set_ink(color: Color, p_on_block: bool = false) -> void:
		_managed = true
		ink_fixed = color
		ink_token = BlockView.token_of(color) if not p_on_block else &""
		on_block = p_on_block
		_hc_applied = -1
		restyle()

	func is_plated() -> bool:
		return has_theme_stylebox_override(&"normal")

	func restyle() -> void:
		if not _managed:
			return
		var hc: int = 1 if BlockView.is_high_contrast(self) else 0
		if hc == _hc_applied:
			return
		_hc_applied = hc
		BlockView.style_text(self, ink_token, ink_fixed, on_block, hc == 1)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_ENTER_TREE or what == NOTIFICATION_THEME_CHANGED:
			restyle()


# =====================================================================================================================
# FitLabel — 좁은 칸의 1줄 글(영역 제목 "블록"·"내 코드", 팔레트 타일 이름, 팔레트 묶음 머리) 맞춤(UI_UX_SPEC §9.1 — 말줄임 금지):
#   ① 1줄: 글자 크기를 100 %에서 85 %(UX-R09 최소 22)까지 2 px씩 줄여 지금 너비에 넣는다
#   ② (max_lines ≥ 2 — 팔레트 Compact 이름 §9.1 "2줄 허용") 띄어쓰기에서 두 줄로(한글 음절 사이에서 끊지 않게 — 엔진 줄바꿈은 끊는다, 실측)
#   ③ 그래도 넘치면(의사 로케일 xx 같은 길이 스트레스) 잘라 그리지 않고 단어 단위 줄바꿈으로 전부 보인다(줄 수만큼 높이가 늘어남)
# 키를 쥐고 지금 언어 문장을 text에 넣는다(LocText와 같은 방식 — 언어가 바뀌면 다시 그리고 다시 맞춘다). 시작 크기 = 테마 값(글자 크게 large를
# 그대로 따른다) 또는 base_px(블록 이름처럼 정해진 크기).
# =====================================================================================================================
class FitLabel:
	extends InkLabel
	const STEP_PX: int = 2
	const MIN_RATIO: float = 0.85
	var max_lines: int = 1
	var base_px: int = 0
	var lines_used: int = 1             # 마지막 맞춤: 1 · 2(띄어쓰기) · 0(줄바꿈 — 마지막 수단)
	var _key: String = ""
	var _busy: bool = false

	func _init() -> void:
		auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		clip_text = true
		text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		size_flags_horizontal = Control.SIZE_EXPAND_FILL

	func set_key(key: String) -> void:
		_key = key
		text = tr(key) if not key.is_empty() else ""
		if is_inside_tree():
			fit.call_deferred()

	func get_key() -> String:
		return _key

	func _notification(what: int) -> void:
		if what == NOTIFICATION_TRANSLATION_CHANGED:
			text = tr(_key) if not _key.is_empty() else ""
		if what == NOTIFICATION_RESIZED or what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_TRANSLATION_CHANGED \
				or what == NOTIFICATION_ENTER_TREE:
			if not _busy:
				fit.call_deferred()

	## 시작 글자 크기(맞추려고 건 덮어쓰기를 뺀 테마 값, 또는 base_px)
	func base_size() -> int:
		if base_px > 0:
			return base_px
		var had: bool = has_theme_font_size_override(&"font_size")
		var keep: int = get_theme_font_size(&"font_size") if had else 0
		if had:
			remove_theme_font_size_override(&"font_size")
		var base: int = get_theme_font_size(&"font_size")
		if had:
			add_theme_font_size_override(&"font_size", keep)
		return base

	func min_size(base: int) -> int:
		return mini(base, maxi(UiTokens.FONT_CAPTION, floori(float(base) * MIN_RATIO)))

	func width_of(t: String, px: int) -> float:
		var font: Font = get_theme_font(&"font")
		return font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1.0, px).x if font != null and not t.is_empty() else 0.0

	## 지금 보이는 글의 가장 긴 줄 폭(지금 글자 크기)
	func shown_width() -> float:
		var w: float = 0.0
		for line: String in text.split("\n"):
			w = maxf(w, width_of(line, get_theme_font_size(&"font_size")))
		return w

	## 맞춘다 — 1·2 = 그 줄 수로 들어감, 0 = 줄바꿈(마지막 수단)
	func fit() -> int:
		if not is_inside_tree() or size.x <= 1.0:
			return lines_used
		_busy = true
		var full: String = tr(_key) if not _key.is_empty() else text.replace("\n", " ")
		var base: int = base_size()
		var lo: int = min_size(base)
		var w: float = size.x + 0.5
		var result: int = 0
		for px: int in _sizes(base, lo):
			if width_of(full, px) <= w:
				_apply(full, px, 1)
				result = 1
				break
		if result == 0 and max_lines >= 2 and full.contains(" "):
			for px2: int in _sizes(base, lo):
				var two: PackedStringArray = _split(full, px2)
				if width_of(two[0], px2) <= w and width_of(two[1], px2) <= w:
					_apply(two[0] + "\n" + two[1], px2, 2)
					result = 2
					break
		if result == 0:
			_apply(full, lo, 0)
		lines_used = result
		_busy = false
		return result

	static func _sizes(base: int, lo: int) -> Array[int]:
		var out: Array[int] = []
		var px: int = base
		while px > lo:
			out.append(px)
			px -= STEP_PX
		out.append(lo)
		return out

	## 띄어쓰기 중 두 줄의 긴 쪽이 가장 짧아지는 곳
	func _split(t: String, px: int) -> PackedStringArray:
		var best: int = -1
		var best_w: float = INF
		for i: int in range(t.length()):
			if t[i] != " ":
				continue
			var mw: float = maxf(width_of(t.substr(0, i), px), width_of(t.substr(i + 1), px))
			if mw < best_w:
				best_w = mw
				best = i
		return PackedStringArray([t.substr(0, best), t.substr(best + 1)]) if best >= 0 else PackedStringArray([t, ""])

	func _apply(t: String, px: int, lines: int) -> void:
		if text != t:
			text = t
		var mode: TextServer.AutowrapMode = TextServer.AUTOWRAP_WORD_SMART if lines == 0 else TextServer.AUTOWRAP_OFF
		if autowrap_mode != mode:
			autowrap_mode = mode
		var clip: bool = lines == 1
		if clip_text != clip:
			clip_text = clip
		if base_px <= 0 and px == base_size():
			if has_theme_font_size_override(&"font_size"):
				remove_theme_font_size_override(&"font_size")
		elif not has_theme_font_size_override(&"font_size") or get_theme_font_size(&"font_size") != px:
			add_theme_font_size_override(&"font_size", px)


## 맞춤 라벨(키 — 지금 언어 문장으로 맞춘다). base_px = 0이면 테마 크기에서 시작
static func fit_label(key: String, variation: StringName = &"MessageLabel", base_px: int = 0, max_lines: int = 1) -> FitLabel:
	var l := FitLabel.new()
	l.theme_type_variation = variation
	l.base_px = base_px
	l.max_lines = max_lines
	if base_px > 0:
		l.add_theme_font_size_override(&"font_size", base_px)
	l.set_key(key)
	return l


# =====================================================================================================================
# RailList — 문장 목록(main · functions · body · then · else). 레일(4 px 길)과 블록마다 점(지름 28)을 그리고,
# 실행 순번·횟수(§6.3)와 현재 블록 별 점(§6.2)을 점 위에 찍는다.
# =====================================================================================================================
class RailList:
	extends Container
	var parent_id: String = ""
	var slot: StringName = &"main"
	var pad_left: float = 28.0
	var pad_top: float = 0.0
	var pad_bottom: float = 0.0
	var sep: float = 12.0
	var dot: float = 28.0
	var depth: int = 1
	var draw_rail: bool = true
	var run_counts: Dictionary = {}     # node_id → {count, last_visible_index}
	var show_numbers: bool = true
	var highlight_id: String = ""
	var skipped: bool = false           # (P8-E — §6.3) 마지막 판단에서 고르지 않은 몸통 — 40 %로 흐리게 / 고대비 = 빗금 + 점선(글은 그대로 읽힌다)
	var items: Array[Control] = []      # 블록(BlockView) 또는 빈 자리(Part empty)

	var pulsing: bool = false           # (P8-E — §6.2) 지금 블록의 별 점이 맥박 뛰나(도는 동안만 · 움직임 줄이기 = 끔)
	var _star: PulseStar = null
	var _spark: DotSpark = null        # (BUG-0131) 방금 끼운 블록의 점 반짝(끝나면 스스로 사라진다)
	var _spark_id: String = ""
	var _dots: Control = null           # 점·번호·횟수는 블록 위에 그린다(블록 왼쪽 끝이 레일 점에 얹힌 모습 — §5.1)

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_dots = Control.new()
		_dots.name = "Dots"
		_dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_dots.draw.connect(_draw_dots)
		add_child(_dots)

	## 별 점 맥박 켜고 끄기 — 켜면 별을 따로 떼어(PulseStar) 그 크기만 움직인다(점 · 번호는 다시 그리지 않는다)
	func set_pulsing(on: bool) -> void:
		if pulsing == on:
			return
		pulsing = on
		if on:
			_star = PulseStar.new()
			_star.radius = dot * 0.5 + 3.0
			_dots.add_child(_star)
			_star.start()
		elif _star != null:
			_star.queue_free()
			_star = null
		_dots.queue_redraw()

	func pulse_star() -> Node2D:
		return _star

	## (BUG-0131 — §6.14 "블록 끼움") 방금 끼운 블록의 레일 점이 한 번 반짝(움직임 줄이기 = 번지지 않는 테두리 한 번). 자리는 배치가 끝난 뒤 _draw_dots가 맞춘다
	func sparkle(id: String, reduce: bool) -> void:
		if not is_inside_tree():
			return
		if is_instance_valid(_spark):
			_spark.queue_free()
		_spark = DotSpark.new()
		_spark.radius = dot * 0.5
		_spark_id = id
		_dots.add_child(_spark)
		_spark.play(reduce)
		_dots.queue_redraw()

	func spark() -> DotSpark:
		return _spark if is_instance_valid(_spark) and not _spark.is_queued_for_deletion() else null

	func add_item(c: Control) -> void:
		items.append(c)
		add_child(c)
		move_child(_dots, get_child_count() - 1)

	func _get_minimum_size() -> Vector2:
		var w: float = 0.0
		var h: float = pad_top + pad_bottom
		for i: int in range(items.size()):
			var s: Vector2 = items[i].get_combined_minimum_size()
			w = maxf(w, s.x)
			h += s.y + (sep if i > 0 else 0.0)
		return Vector2(pad_left + w, h)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_SORT_CHILDREN:
			var y: float = pad_top
			for c: Control in items:
				var s: Vector2 = c.get_combined_minimum_size()
				fit_child_in_rect(c, Rect2(pad_left, y, s.x, s.y))
				y += s.y + sep
			fit_child_in_rect(_dots, Rect2(Vector2.ZERO, size))
			queue_redraw()
			_dots.queue_redraw()
		elif (what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_ENTER_TREE) and skipped:
			_apply_skipped()

	func set_skipped(on: bool) -> void:
		if skipped == on:
			return
		skipped = on
		_apply_skipped()

	## (BUG-0123) 흐림은 가장 바깥 하나에만 — 안쪽에 또 걸면 곱해져 0.4 × 0.4 = 16 %가 된다(글을 읽을 수 없다). 바깥이 바뀌면 안쪽도 다시 센다
	func _apply_skipped() -> void:
		modulate.a = SKIP_ALPHA if skipped and not _is_faded_above() and not BlockView.is_high_contrast(self) else 1.0
		queue_redraw()
		for c: Control in items:
			if c is BlockView:
				for rl: RailList in (c as BlockView).lists:
					rl._apply_skipped()

	func _is_faded_above() -> bool:
		var p: Node = get_parent()
		while p != null and not (p is ProgramAreaView.Content):
			if p is RailList and (p as RailList).skipped:
				return true
			p = p.get_parent()
		return false

	## 고대비에서 고르지 않은 몸통: 바탕 빗금(블록 · 빈 자리 뒤 — 그 자리는 바탕색으로 비워 글 대비를 지킨다) + 굵은 점선 둘레
	func _draw_skipped() -> void:
		var ink: Color = BlockView.pal(self, &"ink")
		var body: Control = get_parent_control()                # 빗금 = 몸통 폭 전체(블록 오른쪽 빈자리에서 뚜렷하게 보인다)
		var w: float = maxf(size.x, body.size.x - position.x) if body is BlockView else size.x
		var r := Rect2(2.0, 3.0, w - 4.0, size.y - 6.0)
		var pts := PackedVector2Array()
		var x: float = r.position.x - r.size.y + SKIP_HATCH * 0.5
		while x < r.end.x:                                      # 왼쪽 아래 → 오른쪽 위(45°), 사각형 안으로 자른다
			var a := Vector2(x, r.end.y)
			var b := Vector2(x + r.size.y, r.position.y)
			if a.x < r.position.x:
				a = Vector2(r.position.x, r.end.y - (r.position.x - a.x))
			if b.x > r.end.x:
				b = Vector2(r.end.x, r.position.y + (b.x - r.end.x))
			pts.append(a)
			pts.append(b)
			x += SKIP_HATCH
		if not pts.is_empty():
			draw_multiline(pts, ink, 2.0)
		var paper: Color = BlockView.pal(self, &"paper")
		for c: Control in items:
			draw_rect(Rect2(c.position, c.size).grow(5.0), paper)
		BlockView.draw_dashed_rect(self, r, Color(0, 0, 0, 0), ink, 10.0, float(UiTokens.HC_BORDER))

	## 다시 그리기(실행 번호·강조가 바뀔 때)
	func refresh() -> void:
		queue_redraw()
		_dots.queue_redraw()

	## 목록 안 블록 수(빈 자리 제외)
	func block_count() -> int:
		var n: int = 0
		for c: Control in items:
			if c is BlockView:
				n += 1
		return n

	## 틈 i의 가로선 y(이 목록 좌표). 빈 목록 = 빈 자리 가운데
	func gap_y(i: int) -> float:
		var blocks: Array[Control] = []
		for c: Control in items:
			if c is BlockView:
				blocks.append(c)
		if blocks.is_empty():
			return (items[0].position.y + items[0].size.y * 0.5) if not items.is_empty() else pad_top
		if i < blocks.size():
			return blocks[i].position.y - sep * 0.5
		var last: Control = blocks[blocks.size() - 1]
		return last.position.y + last.size.y + sep * 0.5

	## 삽입 커서 띠의 y — 틈 가로선과 같다. 빈 목록이면 빈 자리 **위 틈**(블록이 있을 때 첫 블록 앞과 같은 자리): 가운데에 두면 안내 글 "여기에 넣어요"를
	## 가로질러 지운 글처럼 보인다(BUG-0107)
	func cursor_y(i: int) -> float:
		if block_count() == 0 and not items.is_empty():
			return items[0].position.y - sep * 0.5
		return gap_y(i)

	func rail_x() -> float:
		return pad_left - 12.0

	func _draw() -> void:
		if skipped and BlockView.is_high_contrast(self):
			_draw_skipped()
		if items.is_empty() or not draw_rail:
			return
		var top: float = items[0].position.y + _dot_y(items[0])
		var last: Control = items[items.size() - 1]
		var bottom: float = last.position.y + _dot_y(last)
		if bottom > top:
			draw_line(Vector2(rail_x(), top), Vector2(rail_x(), bottom), BlockView.rail_color(self), 4.0)

	## 레일 점 하나하나의 모습(§6.2 ③④·§6.3 — _draw_dots가 그대로 그린다, 시험이 같은 값을 읽는다):
	## {node_id, center, kind: &"current"(노란 별 + ▶) | &"done"(채운 점) | &"idle"(빈 점), number: 실행 번호 글("" = 숫자 없음 — 강조 중이거나
	## 설정 show_step_numbers가 끔), badge: "×n"(두 번 이상 실행) 또는 ""}
	func dot_marks() -> Array[Dictionary]:
		var out: Array[Dictionary] = []
		var x: float = rail_x()
		for c: Control in items:
			if not (c is BlockView):
				continue
			var bv: BlockView = c as BlockView
			var info: Variant = run_counts.get(bv.node_id, null)
			var current: bool = bv.node_id == highlight_id and not highlight_id.is_empty()
			var m: Dictionary = {"node_id": bv.node_id, "center": Vector2(x, c.position.y + _dot_y(c)),
					"kind": &"current" if current else (&"done" if info != null else &"idle"), "number": "", "badge": ""}
			if info != null:
				var di: Dictionary = info
				if show_numbers and not current:
					m["number"] = str(int(di.get("last_visible_index", 0)))
				if int(di.get("count", 0)) > 1:
					m["badge"] = "×%d" % int(di.get("count", 0))
			out.append(m)
		return out

	## 점·번호·횟수 그리기. (P3-J2 — Queen D-067 K-Q3) 점 모양(원·테두리·별·▶·채운 점)은 CanvasBatch 묶음 하나로(점마다 draw call 2~3개였다 —
	## 실행 중 화면의 레일 점 draw call ≈ 350), 그 위에 번호 글 → 횟수 배지 상자 → 배지 글(점 하나 안의 겹침 순서는 그대로)
	func _draw_dots() -> void:
		var d: Control = _dots
		var font: Font = get_theme_font(&"font", &"Label")
		var r: float = dot * 0.5
		var ink: Color = BlockView.pal(self, &"ink")                # (P6-ED CR-AX-4) 색 묶음(고대비를 따라감)
		var paper: Color = BlockView.pal(self, &"paper")
		var star_c: Color = BlockView.pal(self, &"glow_star")
		var rail: Color = BlockView.rail_color(self)
		var b: CanvasBatch = BlockView.shared_batch()
		b.clear()
		var face: Array = CanvasBatch.disc(r)
		var edge: Array = CanvasBatch.band(r, 0.0, TAU, 32, 2.0, true)
		var inner: Array = CanvasBatch.disc(r * 0.45)
		var texts: Array = []                  # [자리, 번호]
		var badges: Array = []                 # [사각형, "×n"]
		for m: Dictionary in dot_marks():
			var center: Vector2 = m["center"]
			if is_instance_valid(_spark) and String(m["node_id"]) == _spark_id:
				_spark.position = center
			match StringName(m["kind"]):
				&"current":
					if _star != null:
						_star.place(center, star_c, ink)          # 맥박 뛰는 별은 따로 그린다
					else:
						var star: PackedVector2Array = BlockView.star_points(center, r + 3.0)
						b.fan(center, star, star_c)
						b.closed_outline(star, ink, 2.0)
					b.triangle(center + Vector2(-r - 18.0, -9.0), center + Vector2(-r - 4.0, 0.0), center + Vector2(-r - 18.0, 9.0), ink)
				&"done":
					b.put(face, center, star_c)
					b.put(edge, center, ink)
				_:
					b.put(face, center, paper)
					b.put(edge, center, rail)
			if font == null:
				continue
			var num: String = String(m["number"])
			if not num.is_empty():
				var tw: float = font.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 20).x
				texts.append([center + Vector2(-tw * 0.5, 7.0), num])
			elif StringName(m["kind"]) == &"done":
				b.put(inner, center, ink)                     # 번호를 끈 설정(show_step_numbers) — 채운 점
			var badge: String = String(m["badge"])
			if not badge.is_empty():
				var bw: float = font.get_string_size(badge, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 16).x + 10.0
				badges.append([Rect2(center + Vector2(r - 8.0, r - 10.0), Vector2(bw, 20.0)), badge])
		b.draw_into(d)
		for t: Array in texts:
			d.draw_string(font, t[0] as Vector2, String(t[1]), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 20, ink)
		if badges.is_empty():
			return
		var box: StyleBoxFlat = BlockView.box(ink, ink, 10.0, 0.0)
		for bg: Array in badges:
			d.draw_style_box(box, bg[0] as Rect2)
		for bg2: Array in badges:
			d.draw_string(font, (bg2[0] as Rect2).position + Vector2(5.0, 15.0), String(bg2[1]), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 16, paper)

	func _dot_y(c: Control) -> float:
		if c is BlockView:
			return (c as BlockView).head_center_y()
		return c.size.y * 0.5


## 맥박 뛰는 별 점(P8-E — UI_UX_SPEC §6.2 · §7.7 "주기 1.2 s, 진폭 ≤ 4 %"): 한 번만 그리고 크기만 바꾼다(Node2D scale = 다시 그리기 없음 — 실행 중 틀마다
## 스크립트가 하는 일 0). 점 층 **뒤에** 그려 횟수 배지 "×3"을 가리지 않는다
class PulseStar:
	extends Node2D
	var radius: float = 17.0
	var _face: Color = Color.TRANSPARENT
	var _edge: Color = Color.TRANSPARENT

	func _init() -> void:
		name = "PulseStar"
		show_behind_parent = true

	func place(at: Vector2, face: Color, edge: Color) -> void:
		position = at
		if face != _face or edge != _edge:
			_face = face
			_edge = edge
			queue_redraw()

	func start() -> void:
		var half: float = UiTokens.PULSE_PERIOD_SEC * 0.5
		var tw: Tween = create_tween().set_loops()
		tw.tween_property(self, ^"scale", Vector2.ONE * (1.0 + UiTokens.PULSE_AMPLITUDE), half).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(self, ^"scale", Vector2.ONE, half).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	func _draw() -> void:
		if _face.a > 0.0:
			BlockView.draw_star(self, Vector2.ZERO, radius, _face, _edge)


## (BUG-0131 — §6.14) 끼운 자리의 반짝: 노란 고리와 빛살 여덟이 한 번 번지며 사라진다. 한 번만 그리고 크기 · 진하기만 바꾼다.
## 움직임 줄이기 = 같은 시간 동안 멈춘 고리 하나
class DotSpark:
	extends Node2D
	var radius: float = 14.0
	var still: bool = false

	func _init() -> void:
		name = "DotSpark"

	func play(reduce: bool) -> void:
		still = reduce
		queue_redraw()
		var tw: Tween = create_tween()
		if reduce:
			tw.tween_interval(SPARK_SEC)
		else:
			scale = Vector2.ONE * 0.7
			tw.tween_property(self, ^"scale", Vector2.ONE * 1.35, SPARK_SEC).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(self, ^"modulate:a", 0.0, SPARK_SEC).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(queue_free)

	func _draw() -> void:
		var host: Control = get_parent() as Control
		var ink: Color = BlockView.pal(host, &"ink")
		var glow: Color = BlockView.pal(host, &"glow_star")
		var r: float = radius + 6.0
		draw_arc(Vector2.ZERO, r, 0.0, TAU, 40, ink, 7.0, true)
		draw_arc(Vector2.ZERO, r, 0.0, TAU, 40, glow, 5.0, true)
		if still:
			return
		for i: int in range(8):
			var ray: Vector2 = Vector2.from_angle(TAU * float(i) / 8.0)
			draw_line(ray * (r + 6.0), ray * (r + 15.0), ink, 6.0, true)
			draw_line(ray * (r + 7.0), ray * (r + 14.0), glow, 4.0, true)


# =====================================================================================================================
# BlockView 본체
# =====================================================================================================================

var node_id: String = ""
var block_id: StringName = &""
var def: BlockDefinition = null
var shape: StringName = &"stack"
var category: StringName = &""
var fill: Color = Color.WHITE
var side: Color = Color.WHITE
var text_color: Color = Color.BLACK
var depth: int = 1
var locked_node: bool = false
var head: Part = null
var lists: Array[RailList] = []
var band: Part = null
var tail: Part = null
var m: Metrics = null
var _palette: PaletteSpec = null
var lift: float = 0.0                      # (BUG-0131 — §6.14 "블록 집기") 끄는 블록이 들린 정도 0~1 — 큰 그림자
var badge_gap: float = 0.0                 # 한 단계 꼬리표 자리 — 머리 아래 틈(BlockEditor — R-β B3)
var _unit_label: Label = null              # 첫 숫자 칩의 글(실행 중 단위 진행 "2/3" — §6.3)
var _unit_text: String = ""                #   그 칩의 원래 글
var _tail_count: Label = null              # 꼬리 "×3"
var _tail_run: LocText = null              # 꼬리 실행 진행("2/3" · "2번째" · "∞ 5번째")
var _tail_hc: int = 0                      #   그 글에 건 고대비 상태(0 보통 · 1 고대비 — 처음 = 보통 색)
var _branch_icon: TextureRect = null       # 고른 분기 배지 ✔/✘(판단 머리 끝)
var _branch_value: Variant = null
var _next_tag: RunTag = null               # (P8-E) "다음" · "다음: 확인하기"
var _calling_tag: RunTag = null            # (P8-E) "⤵ 함수 실행 중"
var _value_tag: RunTag = null              # (P8-E) "= 6"(변수 이름 칩)
var _lively: bool = false                  # (P8-E) 지금 실행 중인 블록 — 머리 1.04배
var _grow_tween: Tween = null
var _fail_badge: BlockMark = null          # (P8-L) 실패 "!"
var _warn_badge: BlockMark = null          # (P8-L) 경고 "!"
var _warned: bool = false
var _mark_tween: Tween = null
var _variable_chip: Part = null            # (P8-E) 이 블록의 변수 이름 칩(변수 블록 · 변수 알약만)
static var _shared_batch: CanvasBatch = null    # 레일 점 묶음(shared_batch)
static var _normal_palette: Dictionary = {}     # (P6-ED CR-AX-4) 테마 밖에서 쓸 보통 색 묶음(pal)
static var _name_plate: StyleBoxFlat = null      # (P6-ED CR-AX-4) 고대비 블록 이름판(name_plate)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## 식 블록(감지·비교·논리·숫자·계산)인가
static func is_expression_type(block_type: StringName) -> bool:
	return EXPRESSION_TYPES.has(block_type)


static func shape_of(d: BlockDefinition) -> StringName:
	if d == null:
		return &"stack"
	if d.ui_shape != &"":
		return d.ui_shape
	return TYPE_SHAPE.get(d.block_type, &"stack")


static func colors_of(d: BlockDefinition) -> Array[Color]:
	if d == null:
		return [UiTokens.DISABLED_BG, UiTokens.DISABLED_BG.darkened(0.2), UiTokens.INK]
	var n: StringName = BlockStyles.style_name(d.category, d.block_type)
	return [BlockStyles.fill_of(n), BlockStyles.side_of(n), BlockStyles.text_of(n)]


static func box(bg: Color, lip_color: Color, radius: float, lip: float, border: float = 0.0) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.set_corner_radius_all(int(radius))
	b.border_color = lip_color
	if border > 0.0:
		b.set_border_width_all(int(border))
	if lip > 0.0:
		b.border_width_bottom = int(lip)
	b.anti_aliasing = true
	return b


static func soft(c: Color) -> Color:
	return Color(c, 0.6)


## (P6-ED CR-AX-4) 테마 색 묶음 BokoPalette(UiTokens.PALETTE_TYPE — P6-AX)의 색. 직접 그리는 색을 여기서 읽어 고대비(UI_UX_SPEC §7.1)를 따라간다.
## 묶음이 없는 테마(트리 밖 · 셸 없는 장면)면 보통 값(UiTokens.palette(false))
static func pal(c: Control, token: StringName) -> Color:
	if c != null and c.has_theme_color(token, UiTokens.PALETTE_TYPE):
		return c.get_theme_color(token, UiTokens.PALETTE_TYPE)
	if _normal_palette.is_empty():
		_normal_palette = UiTokens.palette(false)
	return _normal_palette.get(token, UiTokens.INK) as Color


## (P6-ED CR-AX-4) 지금 테마가 고대비인가(색 묶음 상수 high_contrast = 1)
static func is_high_contrast(c: Control) -> bool:
	return c != null and c.has_theme_constant(&"high_contrast", UiTokens.PALETTE_TYPE) \
			and c.get_theme_constant(&"high_contrast", UiTokens.PALETTE_TYPE) == 1


## (P6-ED CR-AX-4) 레일 색 — 보통 = 잉크 35 %, 고대비 = 투명도 없는 점 격자 회색(§7.1 program.grid)
static func rail_color(c: Control) -> Color:
	return pal(c, &"program_grid") if is_high_contrast(c) else Color(pal(c, &"ink"), RAIL.a)


## (P6-ED CR-AX-4) 고대비 블록 이름판(§7.1 블록 행 "흰 이름판 위 검정 글자") — 넓힘 여백(expand)으로만 그려 줄 배치·크기를 바꾸지 않는다
static func name_plate() -> StyleBoxFlat:
	if _name_plate == null:
		var b := StyleBoxFlat.new()
		b.bg_color = UiTokens.HC_PAPER
		b.set_corner_radius_all(8)
		b.expand_margin_left = 5.0
		b.expand_margin_right = 5.0
		b.expand_margin_top = 1.0
		b.expand_margin_bottom = 1.0
		b.anti_aliasing = true
		_name_plate = b
	return _name_plate


## (P6-ED CR-AX-4) 글자 색 걸기 — token = 색 묶음 이름(&"" = fixed 그대로) · on_block = 블록 윗면 위 글(고대비면 흰 이름판 위 검정, 아니면 fixed =
## 카테고리 글자색 BlockStyles.text_of)
static func style_text(l: Label, token: StringName, fixed: Color, on_block: bool, hc: bool) -> void:
	l.begin_bulk_theme_override()
	if on_block and hc:
		l.add_theme_color_override(&"font_color", pal(l, &"ink"))
		l.add_theme_stylebox_override(&"normal", name_plate())
	else:
		l.add_theme_color_override(&"font_color", fixed if token == &"" else pal(l, token))
		if l.has_theme_stylebox_override(&"normal"):
			l.remove_theme_stylebox_override(&"normal")
	l.end_bulk_theme_override()


## 보통 색 → 색 묶음 이름(잉크 · 옅은 잉크 · 종이 — 그 밖 = &"" 그대로 쓰는 색)
static func token_of(c: Color) -> StringName:
	if c == UiTokens.INK:
		return &"ink"
	if c == UiTokens.INK_SOFT:
		return &"ink_soft"
	if c == UiTokens.PAPER:
		return &"paper"
	return &""


static func outline(ci: CanvasItem, r: Rect2, color: Color, width: float, radius: float = 14.0) -> void:
	var b := StyleBoxFlat.new()
	b.draw_center = false
	b.set_border_width_all(int(width))
	b.border_color = color
	b.set_corner_radius_all(int(radius))
	b.anti_aliasing = true
	ci.draw_style_box(b, r)


static func hex_points(r: Rect2) -> PackedVector2Array:
	var h: float = r.size.y * 0.5
	var p: Vector2 = r.position
	var w: float = r.size.x
	return PackedVector2Array([p + Vector2(h * 0.6, 0.0), p + Vector2(w - h * 0.6, 0.0), p + Vector2(w, h),
			p + Vector2(w - h * 0.6, r.size.y), p + Vector2(h * 0.6, r.size.y), p + Vector2(0.0, h)])


static func draw_hex(ci: CanvasItem, r: Rect2, face: Color, edge: Color, dashed: bool = false) -> void:
	var pts: PackedVector2Array = hex_points(r.grow(-1.0))
	ci.draw_colored_polygon(pts, face)
	for i: int in range(pts.size()):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % pts.size()]
		if dashed:
			ci.draw_dashed_line(a, b, edge, 2.0, 6.0)
		else:
			ci.draw_line(a, b, edge, 2.0, true)


static func draw_dashed_rect(ci: CanvasItem, r: Rect2, face: Color, edge: Color, radius: float, width: float = 2.0) -> void:
	if face.a > 0.0:
		var b := StyleBoxFlat.new()
		b.bg_color = face
		b.set_corner_radius_all(int(radius))
		ci.draw_style_box(b, r)
	var rr: float = minf(radius, minf(r.size.x, r.size.y) * 0.5)
	var p: Vector2 = r.position
	var e: Vector2 = r.end
	ci.draw_dashed_line(Vector2(p.x + rr, p.y), Vector2(e.x - rr, p.y), edge, width, 8.0)
	ci.draw_dashed_line(Vector2(p.x + rr, e.y), Vector2(e.x - rr, e.y), edge, width, 8.0)
	ci.draw_dashed_line(Vector2(p.x, p.y + rr), Vector2(p.x, e.y - rr), edge, width, 8.0)
	ci.draw_dashed_line(Vector2(e.x, p.y + rr), Vector2(e.x, e.y - rr), edge, width, 8.0)
	if rr > 1.0:
		ci.draw_arc(Vector2(p.x + rr, p.y + rr), rr, PI, PI * 1.5, 8, edge, width, true)
		ci.draw_arc(Vector2(e.x - rr, p.y + rr), rr, PI * 1.5, TAU, 8, edge, width, true)
		ci.draw_arc(Vector2(e.x - rr, e.y - rr), rr, 0.0, PI * 0.5, 8, edge, width, true)
		ci.draw_arc(Vector2(p.x + rr, e.y - rr), rr, PI * 0.5, PI, 8, edge, width, true)


## 다섯 꼭짓점 별의 꼭짓점 10개(바깥 r · 안 r/2 — 위에서 시작). draw_star·레일 점 묶음이 같은 모양을 쓴다
static func star_points(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i: int in range(10):
		var a: float = -PI * 0.5 + float(i) * PI / 5.0
		var rr: float = r if i % 2 == 0 else r * 0.5
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	return pts


## 레일 점 그리기가 함께 쓰는 묶음 하나(P3-J2 — 그리기는 주 스레드에서 차례로 — draw_into가 비운다)
static func shared_batch() -> CanvasBatch:
	if _shared_batch == null:
		_shared_batch = CanvasBatch.new()
	return _shared_batch


static func draw_star(ci: CanvasItem, c: Vector2, r: float, face: Color, edge: Color) -> void:
	var pts: PackedVector2Array = star_points(c, r)
	ci.draw_colored_polygon(pts, face)
	pts.append(pts[0])
	ci.draw_polyline(pts, edge, 2.0, true)


## 아이콘 텍스처(없으면 null — 아이콘 존재는 부팅 검사 REG-04가 블록 아이콘을 보증, 편집기 아이콘은 PS-T08 대장)
static func texture(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


## 함수·변수 이름 키 → 그림(프리셋이면 그 그림, 아니면 무리 아이콘)
static func preset_icon(label_key: String) -> String:
	var i: int = ProgramModel.FUNC_LABELS.find(label_key)
	if i >= 0:
		return ICON_DIR + "func_" + PRESET_LETTERS[i] + ".svg"
	i = VAR_LABELS.find(label_key)
	if i >= 0:
		return ICON_DIR + "var_" + PRESET_LETTERS[i] + ".svg"
	return ICON_DIR + "var_generic.svg"


## 아이콘을 흰 둥근 돌 위에 얹은 조각(카테고리 색이 진해도 아이콘이 보이게 — 보라·남색 블록)
static func icon_stone(path: String, size_px: float) -> Part:
	var stone := Part.new(&"deco", &"stone")
	stone.set_pad(4.0, 4.0, 4.0, 4.0)
	stone.min_size = Vector2(size_px + 8.0, size_px + 8.0)
	var tr := TextureRect.new()
	tr.texture = texture(path)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(size_px, size_px)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stone.add_child(tr)
	return stone


## 번역 키를 text에 둔 라벨(자동 번역 — UI_UX_SPEC §9.2). (P6-ED CR-AX-4) 색 = 색 묶음(잉크·옅은 잉크·종이는 테마에서 읽음) ·
## on_block = 블록 윗면 위 글(고대비 = 흰 이름판 위 검정)
static func name_label(key: String, color: Color, font_px: int, on_block: bool = false) -> Label:
	var l := InkLabel.new()
	l.text = key
	l.theme_type_variation = &"MessageLabel"
	l.add_theme_font_size_override(&"font_size", font_px)
	l.set_ink(color, on_block)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


## 글자가 아닌 짧은 표시(숫자·기호 — 번역 대상 아님). 색 = name_label과 같은 규칙
static func plain_label(t: String, color: Color, font_px: int, on_block: bool = false) -> Label:
	var l := InkLabel.new()
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.text = t
	l.theme_type_variation = &"MessageLabel"
	l.add_theme_font_size_override(&"font_size", font_px)
	l.set_ink(color, on_block)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


# =====================================================================================================================
# 만들기 — ProgramNode → BlockView(자식 블록·칸 포함)
# =====================================================================================================================

static func create(node: ProgramNode, ctx: Ctx, p_depth: int = 1) -> BlockView:
	var v := BlockView.new()
	v.m = ctx.m
	v._palette = ctx.palette
	v.depth = p_depth
	v.node_id = node.node_id
	v.block_id = node.block_id
	v.locked_node = node.locked
	v.def = ctx.registry.get_block(node.block_id) if ctx.registry != null else null
	v.shape = shape_of(v.def)
	var cs: Array[Color] = colors_of(v.def)
	v.fill = cs[0]
	v.side = cs[1]
	v.text_color = cs[2]
	v.category = v.def.category if v.def != null else &""
	v.name = "Block_" + (node.node_id if not node.node_id.is_empty() else String(node.block_id))
	if not node.node_id.is_empty():
		ctx.views[node.node_id] = v
	v._build(node, ctx)
	return v


func is_expression() -> bool:
	return shape == &"hexagon" or shape == &"reporter"


func is_statement() -> bool:
	return not is_expression() and shape != &"hat"


func head_center_y() -> float:
	return head.position.y + (head.size.y - (m.lip if not is_expression() else 0.0)) * 0.5 if head != null else 0.0


func _build(node: ProgramNode, ctx: Ctx) -> void:
	var head_style: StringName = &"tile"
	match shape:
		&"hat":
			head_style = &"hat"
		&"hexagon":
			head_style = &"hex"
		&"reporter":
			head_style = &"pill"
	head = Part.new(&"head" if ctx.interactive else &"deco", head_style)
	head.name = "Head"
	head.block = self
	head.node_id = node_id
	head.block_id = block_id
	head.fill = fill
	head.side = side
	head.handler = ctx.handler
	if ctx.patterns and def != null and not is_expression():
		head.pattern = BlockStyles.style_name(def.category, def.block_type)   # (P6-ED CR-AX-3) 문장 블록 머리 왼쪽 무늬 띠(식 블록 = 모양이 이미 구분 — 띠 없음)
	if is_expression():
		head.set_pad(m.expr_h * 0.35, 4.0, m.expr_h * 0.35, 4.0)
		head.min_size = Vector2(m.socket_round_w if shape == &"reporter" else m.socket_hex_w, m.expr_h)
	else:
		head.set_pad(22.0, 5.0, 14.0, 5.0 + m.lip)
		head.min_size = Vector2(m.min_w, m.row_h + (8.0 if shape == &"hat" else 0.0))
	if def != null:
		head.tooltip_text = def.description_key
	add_child(head)
	_fill_head(node, ctx)
	if locked_node:
		head.add_child(icon_stone(ICON_DIR + "lock.svg", 24.0))
	# 문장 슬롯(ㄷ자·이름표)
	if def != null and not is_expression():
		var list_slots: Array[StringName] = []
		for sd: BlockDefinition.BlockSlotDef in def.slots:
			if sd.kind == &"statements":
				list_slots.append(sd.name)
		for i: int in range(list_slots.size()):
			var s: StringName = list_slots[i]
			if i > 0:
				band = Part.new(&"deco", &"band")
				band.name = "Band"
				band.fill = fill
				band.min_size = Vector2(m.min_w, m.band_h)
				band.set_pad(12.0, 0.0, 12.0, 0.0)
				band.add_child(name_label("core.editor.branch.else", text_color, m.font - 2, true))
				add_child(band)
			var rl: RailList = _make_list(node_id, s, node.get_list(String(s)), ctx, depth + 1)
			lists.append(rl)
			add_child(rl)
		if not list_slots.is_empty():
			tail = Part.new(&"deco", &"tail")
			tail.name = "Tail"
			tail.fill = fill
			tail.side = side
			tail.min_size = Vector2(m.min_w * 0.6, m.tail_h)
			tail.set_pad(16.0, 2.0, 12.0, 2.0 + m.lip)
			_fill_tail(node)
			add_child(tail)


## 문장 목록 하나(빈 목록 = "여기에 넣어요" 빈 자리 — 누르면 커서가 그리로, ED-CUR1)
static func _make_list(parent: String, s: StringName, nodes: Array[ProgramNode], ctx: Ctx, p_depth: int) -> RailList:
	var rl := RailList.new()
	rl.name = "List_" + String(s)
	rl.parent_id = parent
	rl.slot = s
	rl.depth = p_depth
	rl.sep = ctx.m.sep
	rl.dot = ctx.m.dot
	if parent.is_empty():
		rl.pad_left = ctx.m.root_pad
	else:
		rl.pad_left = ctx.m.nested_pad() + 12.0
		rl.pad_top = ctx.m.sep
		rl.pad_bottom = ctx.m.sep
	for n: ProgramNode in nodes:
		rl.add_item(create(n, ctx, p_depth))
	if nodes.is_empty():
		var e := Part.new(&"empty" if ctx.interactive else &"deco", &"empty")
		e.name = "Empty"
		e.node_id = parent
		e.slot = s
		e.handler = ctx.handler
		e.use_tokens(&"ink_soft", &"")
		e.min_size = Vector2(ctx.m.min_w, ctx.m.empty_h)
		e.set_pad(16.0, 0.0, 16.0, 0.0)
		var lbl: Label = name_label("core.ui.slot.empty_body", UiTokens.INK_SOFT, UiTokens.FONT_CAPTION)
		lbl.theme_type_variation = &"CaptionLabel"
		e.add_child(lbl)
		if ctx.interactive:
			e.add_to_group(AUX_GROUP)
		rl.add_item(e)
	ctx.lists.append(rl)
	return rl


## 머리 줄: [아이콘][이름][칩·칸] — 유형마다 순서(§5.1·§5.6)
func _fill_head(node: ProgramNode, ctx: Ctx) -> void:
	var icon_path: String = def.icon if def != null else ""
	var bt: StringName = def.block_type if def != null else &""
	var name_key: String = def.name_key if def != null else ""
	match bt:
		&"value":
			if block_id == &"value_number":
				head.add_child(_chip(node, &"value", ctx))
			else:
				head.add_child(icon_stone(icon_path, m.icon * 0.7))
				head.add_child(_name_chip(node, &"variable_id", ctx))
		&"operator", &"compare":
			head.add_child(_socket(node, &"left", ctx))
			head.add_child(icon_stone(icon_path, m.icon * 0.7))
			head.add_child(_socket(node, &"right", ctx))
		&"logic":
			if block_id == &"logic_not":
				head.add_child(name_label(name_key, text_color, m.font - 2, true))
				head.add_child(_socket(node, &"operand", ctx))
			else:
				head.add_child(_socket(node, &"left", ctx))
				head.add_child(name_label(name_key, text_color, m.font - 2, true))
				head.add_child(_socket(node, &"right", ctx))
		&"sensor":
			head.add_child(icon_stone(icon_path, m.icon * 0.7))
			head.add_child(name_label(name_key, text_color, m.font - 2, true))
		&"function_define":
			head.add_child(icon_stone(icon_path, m.icon))
			head.add_child(_name_chip(node, &"label_key", ctx))
		&"function_call":
			head.add_child(icon_stone(icon_path, m.icon))
			head.add_child(_name_chip(node, &"function_id", ctx))
		&"variable":
			head.add_child(icon_stone(icon_path, m.icon))
			head.add_child(name_label(name_key, text_color, m.font, true))
			head.add_child(_name_chip(node, &"variable_id", ctx))
			head.add_child(_socket(node, &"value", ctx))
		_:
			head.add_child(icon_stone(icon_path, m.icon))
			head.add_child(name_label(name_key, text_color, m.font, true))
			if def != null:
				for ip: BlockDefinition.BlockInputParam in def.inputs:
					if ip.type == &"int":
						var fixed: Variant = _fixed_value(ip)
						var pv: Variant = node.params.get(String(ip.name), null)
						if pv is ProgramNode:
							head.add_child(_socket(node, StringName("input:" + String(ip.name)), ctx))
						elif fixed != null:
							head.add_child(plain_label(str(fixed), text_color, 28, true))
						else:
							head.add_child(_chip(node, ip.name, ctx))
				for sd: BlockDefinition.BlockSlotDef in def.slots:
					if sd.kind == &"expression":
						head.add_child(_socket(node, sd.name, ctx))


## input_limits(CE §3.8)로 min == max이면 칩을 숨기고 그 값을 고정 표시
func _fixed_value(ip: BlockDefinition.BlockInputParam) -> Variant:
	var r: Vector2i = BlockView.input_range(def, ip.name, _palette)
	return r.x if r.x == r.y else null


## 숫자 칩의 범위 = 블록 min~max ∩ palette.input_limits ∩ ±9999(편집 모델 SetParam·검증기와 같은 함수 — ProgramValidator.input_range)
static func input_range(d: BlockDefinition, input_name: StringName, palette: PaletteSpec) -> Vector2i:
	var ip: BlockDefinition.BlockInputParam = BlockRegistry.find_input(d, input_name)
	if ip == null:
		return Vector2i(ExecutionLimits.INT_MIN, ExecutionLimits.INT_MAX)
	var r: Array[int] = ProgramValidator.input_range(d.block_id, ip, palette)
	return Vector2i(r[0], r[1])


func _chip(node: ProgramNode, input_name: StringName, ctx: Ctx) -> Part:
	var ip: BlockDefinition.BlockInputParam = BlockRegistry.find_input(def, input_name)
	var r: Vector2i = BlockView.input_range(def, input_name, ctx.palette)
	var raw: Variant = node.params.get(String(input_name), null)
	var value: int = int(raw) if (typeof(raw) == TYPE_INT or typeof(raw) == TYPE_FLOAT) else (
			int(ip.default_value) if ip != null and ip.default_value != null else r.x)
	var c := Part.new(&"chip" if ctx.interactive else &"deco", &"chip")
	c.name = "Chip_" + String(input_name)
	c.block = self
	c.node_id = node_id
	c.param = input_name
	c.slot = StringName("input:" + String(input_name)) if block_id != &"value_number" else &""
	c.side = side
	c.handler = ctx.handler
	c.payload = {"min": r.x, "max": r.y, "value": value}
	c.min_size = Vector2(m.chip_w, m.chip_h)
	c.set_pad(10.0, 0.0, 10.0, 0.0)
	var vl: Label = plain_label(str(value), UiTokens.INK, 28)
	c.add_child(vl)
	if _unit_label == null and block_id != &"value_number":
		_unit_label = vl                                     # 단위 진행 "2/3"을 보일 칩(블록의 첫 숫자 칩 — §6.3)
		_unit_text = vl.text
	if ctx.interactive:
		c.add_to_group(AUX_GROUP)
	ctx.parts.append(c)
	return c


## 함수·변수 이름 칩(그림 + 이름 — 타이핑 없음, UI_UX_SPEC §5.10)
func _name_chip(node: ProgramNode, input_name: StringName, ctx: Ctx) -> Part:
	var raw: Variant = node.params.get(String(input_name), "")
	var value: String = str(raw) if raw != null else ""
	var label_key: String = ""
	match input_name:
		&"label_key":
			label_key = value
		&"function_id":
			label_key = BlockView.function_label(ctx.program, value)
		&"variable_id":
			label_key = BlockView.variable_label(ctx.program, value)
	var c := Part.new(&"name_chip" if ctx.interactive else &"deco", &"chip")
	c.name = "Name_" + String(input_name)
	c.block = self
	c.node_id = node_id
	c.param = input_name
	c.side = side
	c.handler = ctx.handler
	c.payload = value
	c.min_size = Vector2(m.chip_w, m.chip_h)
	c.set_pad(6.0, 0.0, 10.0, 0.0)
	c.gap = 4.0
	if input_name == &"variable_id":
		_variable_chip = c
	c.add_child(icon_stone(preset_icon(label_key), 28.0))
	if not label_key.is_empty():
		c.add_child(name_label(label_key, UiTokens.INK, m.font - 2))
	else:
		c.add_child(plain_label("?", UiTokens.INK, 28))
	if ctx.interactive:
		c.add_to_group(AUX_GROUP)
	return c


## 식 칸(빈 칸 = 점선 육각·둥근 자리, 찬 칸 = 그 식 블록)
func _socket(node: ProgramNode, s: StringName, ctx: Ctx) -> Part:
	var expects: StringName = &"number"
	var child: ProgramNode = null
	if String(s).begins_with("input:"):
		var ip: BlockDefinition.BlockInputParam = BlockRegistry.find_input(def, StringName(String(s).substr(6)))
		expects = ip.expression_type if ip != null else &"number"
		var pv: Variant = node.params.get(String(s).substr(6), null)
		child = pv as ProgramNode if pv is ProgramNode else null
	else:
		var sd: BlockDefinition.BlockSlotDef = BlockRegistry.find_slot(def, s)
		expects = sd.expects if sd != null else &"boolean"
		child = node.get_expr(String(s))
	var p := Part.new(&"socket" if ctx.interactive else &"deco", &"plain")
	p.name = "Socket_" + String(s).replace(":", "_")
	p.block = self
	p.node_id = node_id
	p.slot = s
	p.handler = ctx.handler
	p.set_pad(0.0, 0.0, 0.0, 0.0)
	if child != null:
		p.add_child(create(child, ctx, depth + 1))
	else:
		p.style = &"socket_hex" if expects == &"boolean" else &"socket_round"
		p.min_size = Vector2(m.socket_hex_w if expects == &"boolean" else m.socket_round_w, m.expr_h)
		var q: Label = plain_label("?", UiTokens.INK_SOFT, 26)
		q.size_flags_horizontal = Control.SIZE_EXPAND_FILL            # 칸 가운데(전에는 왼쪽 끝 점선에 걸쳤다)
		q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		p.add_child(q)
		if ctx.interactive:
			p.add_to_group(AUX_GROUP)
	ctx.parts.append(p)
	return p


## 꼬리 캡: 반복 = ↻ + 횟수 배지 "×3", 계속 반복 = "∞", 될 때까지 = ⟲ 그림(§5.4)
func _fill_tail(node: ProgramNode) -> void:
	match block_id:
		&"repeat_times":
			tail.add_child(icon_stone(ICON_DIR + "loop_cap.svg", 24.0))
			var c: Variant = node.params.get("count", null)
			if typeof(c) == TYPE_INT or typeof(c) == TYPE_FLOAT:
				_tail_count = plain_label("×%d" % int(c), text_color, 24, true)
				tail.add_child(_tail_count)
		&"repeat_forever":
			tail.add_child(icon_stone(ICON_DIR + "forever_cap.svg", 24.0))
		&"repeat_until":
			tail.add_child(icon_stone(ICON_DIR + "loop_cap.svg", 24.0))
	if WRAPPED_LOOPS.has(block_id):
		_tail_run = LocText.new()
		_tail_run.name = "RunProgress"
		_tail_run.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		_tail_run.add_theme_font_size_override(&"font_size", 24)
		_tail_run.add_theme_color_override(&"font_color", text_color)
		_tail_run.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tail_run.visible = false
		tail.add_child(_tail_run)


# =====================================================================================================================
# 실행 표시(UI_UX_SPEC §6.3 — BlockEditor.flush_run_progress가 부른다, 다시 만들지 않고 글·배지만 바꾼다)
# =====================================================================================================================

## 단위 진행: k/n(n ≥ 2)이면 첫 숫자 칩에 "k/n", 0이면 원래 값
func set_unit_progress(k: int, n: int) -> void:
	if _unit_label == null or not is_instance_valid(_unit_label):
		return
	_unit_label.text = "%d/%d" % [k, n] if k > 0 and n > 1 else _unit_text


## 반복 꼬리: repeat_times "i/전체" · repeat_until "i번째" · repeat_forever "∞ i번째"(i = 0이면 숨김)
func set_loop_progress(i: int, total: int) -> void:
	if _tail_run == null:
		return
	if i <= 0:
		_tail_run.visible = false
		if _tail_count != null:
			_tail_count.visible = true
		return
	match block_id:
		&"repeat_times":
			_tail_run.set_key("core.editor.loop.of", {"i": mini(i, maxi(total, i)), "n": total})
		_:
			_tail_run.set_key("core.editor.loop.nth", {"n": i})     # repeat_forever = 꼬리의 ∞ 그림(forever_cap) + "i번째"
	_tail_run.visible = true
	if _tail_count != null:
		_tail_count.visible = false


## 고른 분기 배지(판단 머리 끝 — ✔ 예 / ✘ 아니요). null = 숨김
func set_branch_result(value: Variant) -> void:
	_branch_value = value if typeof(value) == TYPE_BOOL else null
	if _branch_value == null:
		if _branch_icon != null:
			_branch_icon.visible = false
		return
	if _branch_icon == null:
		_branch_icon = TextureRect.new()
		_branch_icon.name = "BranchResult"
		_branch_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_branch_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_branch_icon.custom_minimum_size = Vector2(32.0, 32.0)
		_branch_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head.add_child(_branch_icon)
	_branch_icon.texture = BlockView.texture(answer_icon(bool(_branch_value)))
	_branch_icon.visible = true


## 예 ✔ / 아니요 ✘ 그림(판단 머리 배지 · 판단 까닭 꼬리표). (P8-E — 이전 결함) 전에는 "예"에 tick.svg를 썼는데 그 그림은 ✔가 아니라 **박자 시계**다
static func answer_icon(yes: bool) -> String:
	return "res://assets/ui/icons/ui/%s.svg" % ("check" if yes else "close")


func clear_run_marks() -> void:
	set_unit_progress(0, 0)
	set_loop_progress(0, 0)
	set_branch_result(null)
	set_skipped(PackedStringArray())


# ---- (P8-E) 실행을 따라가는 표시 — 바뀔 때만 그린다 ----

## 다음에 실행할 블록(§6.4): 바깥 점선 테두리 + 꼬리표. 판단 블록이면 "다음: 확인하기"(어느 쪽으로 갈지는 아직 모른다)
func set_next(on: bool) -> void:
	if head == null or head.next_mark == on:
		return
	head.next_mark = on
	head.queue_redraw()
	if on:
		if _next_tag == null:
			_next_tag = RunTag.new(&"check" if JUDGE_BLOCKS.has(block_id) else &"next", UiTokens.BRAND_BLUE, &"brand_blue")
			head.add_child(_next_tag)
		_next_tag.inset = _tag_inset()
		_next_tag.show_key("core.ui.step.next_check" if JUDGE_BLOCKS.has(block_id) else "core.ui.step.next")
	elif _next_tag != null:
		_next_tag.visible = false


## 지금 실행 중인 블록(§6.2 ② "1.04배로 커짐 80 ms"): 머리의 **그림만** 가운데를 중심으로 커진다(Part.apply_grow) — 최소 크기 · 이웃 배치 · 누르는 자리는
## 바뀌지 않고, 다시 그리지도 않는다. now = 움직임 없이
func set_lively(on: bool, now: bool = false) -> void:
	if head == null:
		return
	_lively = on
	var to: float = GROW_SCALE if on else 1.0
	if _grow_tween != null and _grow_tween.is_valid():
		_grow_tween.kill()
	if is_equal_approx(head.grow, to):
		return
	if now or not is_inside_tree():
		_set_grow(to)
		return
	_grow_tween = create_tween()
	_grow_tween.tween_method(_set_grow, head.grow, to, GROW_SEC).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _set_grow(v: float) -> void:
	head.grow = v
	head.apply_grow()


## 커진 머리가 원래 칸 밖으로 나가는 몫(가로 · 세로 한쪽 — 꼬리표가 비켜 놓인다). 커지는 도중에도 끝 크기로 센다
func grow_margin() -> Vector2:
	return (head.size * (GROW_SCALE - 1.0) * 0.5).ceil() if _lively and head != null else Vector2.ZERO


## 부른 함수가 도는 동안의 꼬리표(§6.2)
func set_calling(on: bool) -> void:
	if on == is_calling() or head == null:
		return
	if on:
		if _calling_tag == null:
			_calling_tag = RunTag.new(&"calling", side)
			head.add_child(_calling_tag)
		_calling_tag.show_key("core.ui.step.calling")
	else:
		_calling_tag.visible = false


func is_calling() -> bool:
	return _calling_tag != null and _calling_tag.visible


## 이 블록이 가리키는 변수(변수 블록 · 변수 알약 — 그 밖 "")
func variable_id() -> String:
	return String(_variable_chip.payload) if _variable_chip != null else ""


## 변수 이름 칩에 걸친 지금 값 "= 6"(§5.6 — 변수 띠와 같은 글). null = 숨김
func set_variable_value(value: Variant) -> void:
	if _variable_chip == null:
		return
	if typeof(value) != TYPE_INT:
		if _value_tag != null:
			_value_tag.visible = false
		return
	if _value_tag == null:
		_value_tag = RunTag.new(&"value", BlockStyles.side_of(&"variable"))
		_variable_chip.add_child(_value_tag)
	_value_tag.show_raw("= %d" % int(value))


## 마지막 판단에서 고르지 않은 몸통(문장 슬롯 이름들 — §6.3). 빈 목록 = 모두 원래대로
func set_skipped(slots: PackedStringArray) -> void:
	for rl: RailList in lists:
		rl.set_skipped(slots.has(String(rl.slot)))


# ---- (P8-L) 어디가 문제였나 — 실패한 블록 · 경고가 난 블록 ----

## 이 블록 때문에 실행이 멈췄다(§6.8-2): 굵은 주황 테두리 + 주황 "!" 배지(남는 표시 — 움직임은 play_failure). false = 지움
func set_failed(on: bool) -> void:
	if head == null or head.fail_mark == on:
		return
	_stop_mark_motion()
	head.fail_mark = on
	head.queue_redraw()
	if on and _fail_badge == null:
		_fail_badge = BlockMark.new(&"fail")
		if is_expression():
			_fail_badge.on_pill()
		head.add_child(_fail_badge)
	_refresh_badges()


## 실패를 알리는 움직임 한 번(§6.8-2 · §7.7): shake = 3회 × 6 px, 300 ms(움직임 줄이기 = 테두리 깜빡 2회) · glow = 빛 두 번 · outline = 없음.
## 배지는 셋 다 튀어 오른다. 그림만 움직인다 — 칸 · 누르는 자리는 그대로
func play_failure(marker: StringName, reduce: bool) -> void:
	if head == null or not head.fail_mark or not is_inside_tree():
		return
	_stop_mark_motion()
	UiMotion.pop_in(_fail_badge, reduce)
	if marker == &"shake":
		_mark_tween = create_tween()
		if reduce:
			var beat: float = UiTokens.SHAKE_SEC / float(UiTokens.BLINK_TIMES * 2)
			for i: int in range(UiTokens.BLINK_TIMES):
				_mark_tween.tween_method(_set_fail_ring, 1.0, 0.15, beat)
				_mark_tween.tween_method(_set_fail_ring, 0.15, 1.0, beat)
			return
		var step: float = UiTokens.SHAKE_SEC / float(UiTokens.SHAKE_TIMES * 2)
		var from: float = 0.0
		for i: int in range(UiTokens.SHAKE_TIMES * 2):
			var to: float = UiTokens.SHAKE_PX if i % 2 == 0 else -UiTokens.SHAKE_PX
			_mark_tween.tween_method(_set_shift, from, to, step)
			from = to
		_mark_tween.tween_callback(_set_shift.bind(0.0))
	elif marker == &"glow" and not reduce:
		_mark_tween = create_tween()
		var half: float = UiTokens.PULSE_PERIOD_SEC / float(GLOW_TIMES * 2)
		for i: int in range(GLOW_TIMES):
			_mark_tween.tween_method(_set_fail_glow, 0.0, 1.0, half).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			_mark_tween.tween_method(_set_fail_glow, 1.0, 0.0, half).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


## 이 블록에서 부딪히거나 헛손질했다(§6.9 — 실행은 계속): 작은 노란 "!" 배지. 실패가 같은 블록이면 실패 배지만 보인다
func set_warned(on: bool) -> void:
	if head == null or _warned == on:
		return
	_warned = on
	if on and _warn_badge == null:
		_warn_badge = BlockMark.new(&"warn")
		if is_expression():
			_warn_badge.on_pill()
		head.add_child(_warn_badge)
	_refresh_badges()


## 「⚠ 살펴볼 것」을 누름(§6.9): 그 블록이 반짝 — 노란 테두리 두 번 + 배지 튀어 오름(움직임 줄이기 = 같은 시간 동안 멈춘 테두리)
func flash_warned(reduce: bool) -> void:
	if head == null or not _warned or not is_inside_tree():
		return
	_stop_mark_motion()
	if _warn_badge.visible:
		UiMotion.pop_in(_warn_badge, reduce)
	_mark_tween = create_tween()
	if reduce:
		_set_warn_ring(1.0)
		_mark_tween.tween_interval(UiTokens.PULSE_PERIOD_SEC)
	else:
		var half: float = UiTokens.PULSE_PERIOD_SEC / float(GLOW_TIMES * 2)
		for i: int in range(GLOW_TIMES):
			_mark_tween.tween_method(_set_warn_ring, 0.0, 1.0, half)
			_mark_tween.tween_method(_set_warn_ring, 1.0, 0.0, half)
	_mark_tween.tween_callback(_set_warn_ring.bind(0.0))


func _refresh_badges() -> void:
	if _fail_badge != null:
		_fail_badge.visible = head.fail_mark
	if _warn_badge != null:
		_warn_badge.visible = _warned and not head.fail_mark
	if _next_tag != null:
		_next_tag.inset = _tag_inset()
		_next_tag.place()


## 배지 오른쪽 끝(머리 왼쪽 끝에서 — 배지가 없으면 0)
func badge_right() -> float:
	for b: BlockMark in [_fail_badge, _warn_badge]:
		if b != null and b.visible:
			return b.position.x + b.size.x
	return 0.0


func _tag_inset() -> float:
	return maxf(6.0, badge_right() + 2.0)


## 배지가 머리 위로 나온 만큼(도구 띠 · 보이게 넘기기가 이것을 비켜 놓인다)
func badge_rise() -> float:
	for b: BlockMark in [_fail_badge, _warn_badge]:
		if b != null and b.visible:
			return maxf(0.0, -b.position.y)
	return 0.0


func _stop_mark_motion() -> void:
	if _mark_tween != null and _mark_tween.is_valid():
		_mark_tween.kill()
	_mark_tween = null
	_set_shift(0.0)
	if head.fail_ring != 1.0 or head.fail_glow != 0.0 or head.warn_ring != 0.0:
		head.fail_ring = 1.0
		head.fail_glow = 0.0
		head.warn_ring = 0.0
		head.queue_redraw()


func _set_shift(v: float) -> void:
	if head.shift != v:
		head.shift = v
		head.apply_grow()


func _set_fail_ring(v: float) -> void:
	head.fail_ring = v
	head.queue_redraw()


func _set_fail_glow(v: float) -> void:
	head.fail_glow = v
	head.queue_redraw()


func _set_warn_ring(v: float) -> void:
	head.warn_ring = v
	head.queue_redraw()


## 지금 문제 표시(시험 · 진단): {fail: 실패 표시가 보이나, warn: 경고 배지가 보이나, moving: 흔들기 · 빛 · 반짝 중인가}
func problem_marks() -> Dictionary:
	return {"fail": head != null and head.fail_mark and _fail_badge != null and _fail_badge.visible,
			"warn": _warn_badge != null and _warn_badge.visible, "moving": _mark_tween != null and _mark_tween.is_running()}


## 머리 아래로 나온 꼬리표의 높이(한 단계 꼬리표가 그만큼 비켜 놓인다)
func tag_hang() -> float:
	if is_calling():
		return RunTag.HANG
	return 6.0 if _value_tag != null and _value_tag.visible else 0.0


## 지금 따라가기 표시(시험·진단): {next: "" | "next" | "check", calling: bool, value: "= 6" | "", skipped: [슬롯…]}
func run_aids() -> Dictionary:
	var out: Array[String] = []
	for rl: RailList in lists:
		if rl.skipped:
			out.append(String(rl.slot))
	return {"next": String(_next_tag.kind) if _next_tag != null and _next_tag.visible else "", "calling": is_calling(),
			"value": _value_tag.shown_text() if _value_tag != null and _value_tag.visible else "", "skipped": out}


## 지금 실행 표시(시험·진단): {unit: "k/n" | "", loop: 꼬리 진행 글 키·인수 | "", branch: true | false | null}
func run_marks() -> Dictionary:
	var unit: String = ""
	if _unit_label != null and is_instance_valid(_unit_label) and _unit_label.text != _unit_text:
		unit = _unit_label.text
	var loop: String = ""
	if _tail_run != null and _tail_run.visible:
		loop = _tail_run.text
	return {"unit": unit, "loop": loop, "branch": _branch_value}


## 머리 아래 틈(꼬리표 자리). 바뀌었으면 true(다시 배치가 필요)
func set_badge_gap(px: float) -> bool:
	var v: float = maxf(0.0, roundf(px))
	if absf(v - badge_gap) < 0.5:
		return false
	badge_gap = v
	update_minimum_size()
	queue_sort()
	return true


## 함수 번호 → 그 함수 이름 키(프로그램의 function_define.label_key). 없으면 ""
static func function_label(program: ProgramModel, function_id: String) -> String:
	if program == null or function_id.is_empty():
		return ""
	for f: ProgramNode in program.get_functions():
		if str(f.params.get("function_id", "")) == function_id:
			return str(f.params.get("label_key", ""))
	return ""


static func variable_label(program: ProgramModel, variable_id: String) -> String:
	if program == null or variable_id.is_empty():
		return ""
	for v: VariableDecl in program.get_variables():
		if v.variable_id == variable_id:
			return v.label_key
	return ""


# =====================================================================================================================
# 배치·그리기
# =====================================================================================================================

func _get_minimum_size() -> Vector2:
	if head == null:
		return Vector2.ZERO
	var hs: Vector2 = head.get_combined_minimum_size()
	var w: float = hs.x
	var h: float = hs.y + badge_gap
	for i: int in range(lists.size()):
		var ls: Vector2 = lists[i].get_combined_minimum_size()
		w = maxf(w, m.arm + ls.x)
		h += ls.y
		if i > 0 and band != null:
			h += band.get_combined_minimum_size().y
	if tail != null:
		h += tail.get_combined_minimum_size().y
	return Vector2(w, h)


func _notification(what: int) -> void:
	if (what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_ENTER_TREE) and _tail_run != null:
		var hc: int = 1 if BlockView.is_high_contrast(self) else 0
		if hc != _tail_hc:                                  # (P6-ED CR-AX-4) 꼬리 진행 글 = 블록 윗면 위 글(고대비 = 흰 판 검정)
			_tail_hc = hc
			BlockView.style_text(_tail_run, &"", text_color, true, hc == 1)
	if what != NOTIFICATION_SORT_CHILDREN or head == null:
		return
	var hs: Vector2 = head.get_combined_minimum_size()
	fit_child_in_rect(head, Rect2(Vector2.ZERO, hs))
	var y: float = hs.y + badge_gap
	for i: int in range(lists.size()):
		if i > 0 and band != null:
			var bs: Vector2 = band.get_combined_minimum_size()
			fit_child_in_rect(band, Rect2(0.0, y, maxf(bs.x, hs.x), bs.y))
			y += bs.y
		var ls: Vector2 = lists[i].get_combined_minimum_size()
		fit_child_in_rect(lists[i], Rect2(m.arm, y, ls.x, ls.y))
		y += ls.y
	if tail != null:
		var ts: Vector2 = tail.get_combined_minimum_size()
		fit_child_in_rect(tail, Rect2(0.0, y, maxf(ts.x, hs.x * 0.6), ts.y))
	queue_redraw()


## (BUG-0131) 끄는 블록을 들어 올린다 — 그림자가 커진다(80~120 ms · 움직임 줄이기 = 바로)
func raise(reduce: bool) -> void:
	if reduce or not is_inside_tree():
		_set_lift(1.0)
		return
	create_tween().tween_method(_set_lift, 0.0, 1.0, UiTokens.PRESS_SEC).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _set_lift(v: float) -> void:
	lift = v
	queue_redraw()


## 들린 블록의 그림자 — 블록 모양을 따라(ㄷ자 = 머리 · 팔 · 꼬리. 몸통의 빈 오른쪽에는 그리지 않는다)
func _draw_lift() -> void:
	var sh := StyleBoxFlat.new()
	sh.bg_color = Color(BlockView.pal(self, &"ink"), 0.3 * lift)
	sh.set_corner_radius_all(int(m.radius))
	sh.shadow_color = Color(BlockView.pal(self, &"ink"), 0.3 * lift)
	sh.shadow_size = int(LIFT_SHADOW * lift)
	var parts: Array[Rect2] = [Rect2(head.position, head.size)]
	if tail != null:
		parts.append(Rect2(0.0, head.position.y + head.size.y, m.arm, tail.position.y - head.position.y - head.size.y))
		parts.append(Rect2(tail.position, tail.size))
	for r: Rect2 in parts:
		draw_style_box(sh, Rect2(r.position + Vector2(4.0, LIFT_DROP * lift), Vector2(maxf(8.0, r.size.x - 8.0), r.size.y)))


func _draw() -> void:
	if lift > 0.0 and head != null:
		_draw_lift()
	if lists.is_empty() or head == null:
		return
	# 몸통 바탕(카테고리 색 — 깊이 짝·홀 6%·12%로 번갈아, §5.4) + 왼쪽 팔(폭 24)
	var top: float = head.position.y + head.size.y - m.lip - m.radius
	var bottom: float = tail.position.y + m.radius if tail != null else size.y
	var body_w: float = size.x
	var tint: float = 0.06 if depth % 2 == 0 else 0.12
	draw_rect(Rect2(m.arm, head.position.y + head.size.y, body_w - m.arm, maxf(0.0, (tail.position.y if tail != null else size.y)
			- head.position.y - head.size.y)), Color(fill, tint))
	draw_style_box(BlockView.box(fill, side, 6.0, 0.0), Rect2(0.0, top, m.arm, bottom - top))
	if depth >= 4:
		for i: int in range(mini(depth, 6)):
			draw_circle(Vector2(m.arm * 0.5, top + m.radius + 10.0 + float(i) * 10.0), 3.0, text_color)
