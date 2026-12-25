class_name RewardScreen
extends Control
## 보상 화면 `reward`(UI_UX_SPEC §2.1 #7 · §6.11·§6.12 · WF-09 P4분 — 퍼즐 화면 위 모달). 구현 P4-R(단계 3).
## 화면 계약: setup(services, args)(UIManager — 트리에 붙이기 전, ARCHITECTURE §4.3). args = {stage_id}(+ 선택 audio: AudioManager — 별 소리,
##   퍼즐 화면이 넘긴다 · 선택 result·grant: StageResult·RewardGrant — 시험·다시 보기용, 없으면 GameManager).
## **값 = GameManager.get_last_result()·get_last_grant()(RESULT일 때 — ARCHITECTURE §5.14.2)를 그대로 보인다(다시 계산하지 않는다)**:
##   별 = result.stars(0.4 s 간격으로 채움) · 코인 = grant.coins · XP = grant.xp(600 ms 카운트업, 0이면 카드 숨김) · 🌱 끈기 = grant.xp_breakdown.persistence
##   (있을 때만, XP 카드 안) · 🔓 = grant.unlocked(stages·missions·worlds·cosmetics — 이름 키는 레지스트리 정의) · 레벨 = level_before/after(바뀔 때만 한 줄,
##   **레벨 업 연출은 P6**) · 꾸미기·배지 = grant.items·achievements 중 **정의가 있는 것만** 카드(Queen D-076 Q-S7 — 정의가 아직 없는 레벨 보상 Core 꾸미기
##   (P6 카탈로그)는 그리지 않고 undrawn_rewards()에 남긴다 → 보고서 미구현 표).
## 기준 문장(§6.12 — 아이가 "왜 ★2인지" 안다): ★ "목표 달성!" · ★★ "블록 {n}개 이하"(n = StarRater가 ★★를 주는 가장 큰 블록 수 — 공식을 다시 쓰지
##   않고 StarRater.rate로 잰다, 메모 N-R) · ★★★ = 스테이지 par("· 걸음 {m}번 이하"는 par.commands가 있을 때). 블록·걸음 vs 기준 한 줄(기준 이하 ✓) ·
##   이번 별 < 최고 기록이면 "최고 기록은 그대로야!" · 과정 격려 하나(attempt_index > 1 → 포기하지 않았구나 · 한 단계 → 따라가서 · 힌트 → 실마리 —
##   실패 횟수 숫자 없음, F10) · ★3 미만이면 도전 제안(블록 차이, 없으면 걸음 차이).
## 버튼(§6.12 · WF-09 — 높이 88): [↺ 다시 하기] = 모달 닫고 GameManager.dismiss_result()(T9) + controller.reset()(프로그램 그대로, 실행 안 함 —
##   Restart와 다름, QD-8) · [🏝 섬으로] = leave_stage(HUB)(T11) · [다음 단계 ▶] = next_stage()(T10 — 같은 미션의 다음, 미션 끝이면 허브 + 완료 대사) =
##   **주 행동**. 미션의 마지막 스테이지면 주 행동 = [🏝 섬으로](next_stage — NPC 완료 대사로) · 새 월드가 열렸으면 주 행동 = [🗺 새 섬 보기](leave_stage(WORLD_MAP)).
##   허브로 가는 단추는 그 목적지 화면이 있을 때만(일시정지 메뉴와 같은 규칙 — SceneManager.has_destination, D-061).
## 입력: 연출 중 누름(0.5 s 뒤부터 — 단추 위여도) = 남은 연출 바로 끝 · Enter = 주 행동(초점) · Esc = 모달만 닫고 퍼즐로(dismiss_result — 잃는 것 없음).
##   **(BUG-0127) 성공 하나 = 보상 화면 하나**: 성공 말풍선을 두 번 · 여러 번 누르는 손이 별 · 코인을 보기 전에 단추를 누르지 않게 ① 열린 지 0.5 s 안의
##   마우스 누름 · Enter · Space · Esc = 아무것도 안 함 ② 연출 중의 누름 = 연출만 끝냄 ③ 그렇게 먹힌 누름과 **같은 자리**(SAME_SPOT_PX)를 0.5 s 안에 또 누르면
##   그것도 먹음(이어 누르는 손 — 손을 멈추거나 다른 자리를 누르면 바로 듣는다). Enter · Space도 ③.
##   **(P4-FP RB-10)** Enter·Space(ui_accept)에도 같은 0.5 s 지킴이: 열린 지 0.5 s 안 = 무시(실행 단추를 Enter로 누르던 손이 보상을 못 보고 넘어가지 않게) ·
##   그 뒤 연출 중 = 남은 연출 끝내기(마우스 규칙과 같음) · 연출이 끝난 뒤 = 초점 단추(주 행동). "아무 곳 클릭"이 되게 바탕 어둠은 누름을 이 화면으로 넘긴다.
##   (CR-I2-3) 새 섬 한 줄 이름 = NewWorldNote — 단추 Buttons/NewWorld와 이름이 겹치지 않게(이름으로 찾는 도구).
## (P5-E1 — UI_UX_SPEC §2.4·§6.12) 월드를 처음 완료한 결과(GameManager 대기 값 GM-8)면 한 줄 더 WorldStory "🎬 섬에 이야기가 기다려!"
##   (`core.ui.banner.reward_world_story`). 단추·주 행동은 그대로 — 「다음으로」·「섬으로」 = 월드 완료 흐름, 「다시 하기」 = 흐름 미룸(GameManager).
## 움직임 줄이기(accessibility.reduce_motion — UX-R20) = 별·카운트업 없이 값 바로.
## **(P6-CS — 단계 1b)** ① 꾸미기·배지 카드 = ProgressionService.get_cosmetic·get_achievement(Core 카탈로그 먼저, 없으면 모듈 — CR-T-2: Core 레벨 보상
##   core.cos_acc_flag 같은 카탈로그 id도 그린다. 정의가 정말 없는 id만 undrawn_rewards) · 카드 아이콘 = 그 정의의 아이콘(없으면 반짝·배지 기본).
##   ② **레벨 업 연출**(§6.12·§6.14 · WF-09): 제목 줄 끝 배너 "Level"(BannerPanel — ⬆ + "레벨 n!" + 새 칭호) — 별 다음 튀어 오름(움직임 줄이기 = 페이드) +
##   `core.sfx.level_up` 한 번(짝 그림 = 배너). ③ 코인 카운트업이 시작될 때 `core.sfx.coin` 한 번(짝 그림 = 숫자 세기). 연출을 건너뛰어도 소리는 한 번씩
##   (값이 바로 보이는 그림과 짝). 소리 = args audio(AudioManager — 퍼즐 화면이 넘김), 없으면 UIManager.request_sfx(CR-SN-1). 업적 소리는 내지 않는다
##   (AudioManager가 events.achievement_unlocked로 — 배지 카드가 있는 업적은 UIManager가 토스트를 건너뛴다).
##   ④ **🎬 다시 보여 주기**(CR-ED-6 · §6.12 "왼쪽 아래 작은 버튼 200×72" — U-UX-16): 아래 퍼즐 화면(UIManager.get_screen(coding_editor))에
##   start_replay가 있을 때만 몸통 맨 아래 왼쪽에 「보여 주기」. 누르면 start_replay() — 받아들이면 모달 닫기 + dismiss_result(T9 — RESULT → PUZZLE,
##   다시 하기·Esc와 같은 흐름 길)로 퍼즐 위에서 같은 프로그램을 처음부터 보여 준다(평가·보상 없음, 끝 = "해냈어!" 배너만 — 보상 화면을 다시 열지
##   않는다). 거절(실행·연출 중 등)이면 모달 그대로 두고 단추를 흐리게(disabled). 단추 줄 actions·주 행동 규칙 밖(보조 — get_shown()["replay"]).

## **(D-193 검토)** 숫자를 세는 동안 카드가 자라 옆 카드를 다음 줄(잘린 곳)로 밀지 않는다 — 숫자 칸은 처음부터 **끝 값의 폭**(_fix_counts). 레벨 배너는 제목과 섞이지
##   않고 제목 줄 오른쪽 끝 제자리(TitleLine — 자리가 없으면 제목 아래 한 줄). 1280×720에서 넘치면 먼저 촘촘한 배치(_tighten — 카드를 한 줄에 더 많이, 모자라면 별도 조금 작게),
##   그래도 넘칠 때만 넘김(넘김 막대가 늘 보인다). 셈이 시작되기 전(처음 몇 틀)에 끝난다.
## **(0.5.0 검토)** 출시 콘텐츠에서 나올 수 있는 가장 큰 보상 = 카드 여덟(마지막 스테이지를 모두 별 셋으로: 코인 · XP · 꾸미기 셋 · 배지 셋) + 레벨 배너 + 격려 한 줄 + 🎬 단추 — 1280×720에서 두 단계로는
##   넘쳤다(보통 글자 7~39 px, 큰 글자 54~91 px — 둘째 카드 줄이 실처럼 잘림). 셋째 단계 = 별 옆에 기준 글 · 격려를 비교 줄에 이어서(또는 🎬 단추 옆에 두 줄로) → ko · en · 큰 글자 모두 넘기지 않는다.
##   그래도 넘치는 것(의사 로케일 · 새 모듈)은 카드 줄을 가늘게 자르지 않고(반 가까이 보이거나 아예 그 줄 앞에서 끊음) 아래 끝에 "더 있음" 화살표(MoreBelow)를 띄운다 — 끝까지 넘기면 사라진다.

const STAR_SEC: float = 0.4
const COUNT_SEC: float = 0.6
const SKIP_AFTER_SEC: float = 0.5
const MASH_MAX_SEC: float = 1.5             # (BUG-0136) 이어 누름을 먹는 것도 연출이 끝난 뒤 이만큼까지 — 마구 누르는 아이도 단추가 죽었다고 느끼지 않게
const SAME_SPOT_PX: float = 48.0           # (BUG-0127) 이어 누르는 손으로 보는 거리 — 누를 곳(64)보다 작게
const KEY_SPOT := Vector2(-9999.0, -9999.0)  # Enter · Space의 "자리"(마우스 자리와 겹치지 않게)
const MODAL_W: Dictionary = {"regular": 1200.0, "compact": 1040.0}
const STAR_PX: Dictionary = {"regular": 128.0, "compact": 84.0}
const STAR_MID: float = 1.25                 # 가운데 별은 더 크다
const CARD_SIZE: Dictionary = {"regular": Vector2(260.0, 104.0), "compact": Vector2(200.0, 80.0)}
const CARD_ICON_PX: float = 56.0
## 촘촘한 배치(카드가 많아 화면 높이를 넘을 때 — _tighten): 모달 폭 · 카드 폭 · 카드 그림 · 별
const TIGHT: Dictionary = {"regular": {"modal": 1480.0, "card": 236.0, "icon": 52.0, "star": 80.0},
		"compact": {"modal": 1168.0, "card": 188.0, "icon": 44.0, "star": 60.0}}
const TIGHT_GAP: int = 4
const TIGHT_PAD: float = 8.0                 # 카드 · 별 무대 안쪽 위아래 여백
const TIGHT_STEPS: int = 3                   # 1 = 카드를 촘촘히(한 줄에 더 많이) · 2 = 별 · 줄 사이도 줄임 · 3 = 별 옆에 글, 격려는 비교 줄에 이어서
const TIGHT_EDGE: float = 10.0               # 셋째 단계: 카드 안쪽 · 화면과 카드 사이의 위아래 여백을 저마다 이만큼 줄인다
const ROW_SHOWN_MIN: float = 0.45            # 넘칠 때 카드 한 줄이 이만큼은 보이거나 아예 안 보인다
const UNLOCK_CARDS: Dictionary = {"regular": 3, "compact": 2}   # 넘치는 것은 마지막 카드에 "+n"(한 줄에 카드 4~5장 — Compact 높이 안에)
const BUTTON_H: float = 88.0
const BUTTON_W: float = 240.0
const PRIMARY_W: float = 320.0
const ICON_UI: String = "res://assets/ui/icons/ui/"
const ICON_EDITOR: String = "res://assets/ui/icons/editor/"
const STAR_SFX: StringName = &"core.sfx.star"
const LEVEL_UP_SFX: StringName = &"core.sfx.level_up"
const COIN_SFX: StringName = &"core.sfx.coin"
const EDITOR_SCREEN: StringName = &"coding_editor"
const REPLAY_METHOD: StringName = &"start_replay"
const REPLAY_SIZE := Vector2(200.0, 72.0)
const TWO_STAR_PROBE: int = 40          # ★★ 기준 블록 수를 StarRater로 잴 때 par 위로 볼 칸 수
## 단추: 동작 → [노드 이름, 글 키, 아이콘]
const BUTTONS: Dictionary = {
	&"retry": ["Retry", "core.ui.reward.retry", "retry.svg"],
	&"to_island": ["ToIsland", "core.ui.reward.to_island", "island.svg"],
	&"next": ["Next", "core.ui.reward.next", "next.svg"],
	&"mission_end": ["MissionEnd", "core.ui.reward.to_island", "island.svg"],
	&"new_world": ["NewWorld", "core.ui.reward.new_world", "map.svg"],
}


## (그림 다듬기 — D-193) 별 무대: 별 세 칸 뒤에 햇살(가운데 별에서 칸 끝까지 퍼지는 옅은 빛줄기 + 둥근 빛)과 옅은 노란 바닥을 그린다. 고대비 = 흰 바탕 + 검정 테두리만
class StarStage:
	extends PanelContainer
	const RAYS: int = 14

	func _notification(what: int) -> void:
		if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_RESIZED:
			queue_redraw()

	func _draw() -> void:
		if get_theme_constant(&"high_contrast", UiTokens.PALETTE_TYPE) == 1:
			return
		var c := Vector2(size.x * 0.5, size.y * 0.42)
		var glow: Color = get_theme_color(&"glow_star", UiTokens.PALETTE_TYPE)
		for i: int in range(RAYS):
			var a: float = TAU * (float(i) + 0.5) / float(RAYS)
			var w: float = TAU / float(RAYS) * 0.25
			draw_colored_polygon(PackedVector2Array([c, _edge(c, a - w), _edge(c, a + w)]), Color(glow, 0.42))
		draw_circle(c, size.y * 0.40, Color(glow, 0.45), true, -1.0, true)

	## 가운데에서 그 방향으로 칸 안쪽 끝까지(테두리 밖으로 나가지 않게)
	func _edge(c: Vector2, a: float) -> Vector2:
		var d := Vector2(cos(a), sin(a))
		var room := Vector2(size.x - 6.0 - c.x if d.x > 0.0 else c.x - 6.0, size.y - 6.0 - c.y if d.y > 0.0 else c.y - 6.0)
		return c + d * minf(room.x / maxf(0.001, absf(d.x)), room.y / maxf(0.001, absf(d.y)))


## 제목 줄: 제목 + 스테이지 이름은 가운데(글자 가운데끼리 한 줄로), 레벨 배너는 오른쪽 끝 제자리. 좁으면 배너가 아래 줄로
class TitleLine:
	extends Container
	var titles: Control = null
	var chip: Control = null

	func _notification(what: int) -> void:
		if what == NOTIFICATION_SORT_CHILDREN:
			_place()
		elif what == NOTIFICATION_RESIZED:
			update_minimum_size()

	func _natural() -> float:
		var w: float = 0.0
		for c: Node in titles.get_children():
			w += (c as Control).get_combined_minimum_size().x + (float(UiTokens.GAP_M) if w > 0.0 else 0.0)
		return ceilf(w) + 1.0

	func _beside(w: float) -> bool:
		return chip != null and _natural() + float(UiTokens.GAP_L) + chip.get_combined_minimum_size().x <= w

	func _get_minimum_size() -> Vector2:
		if titles == null:
			return Vector2.ZERO
		var t: Vector2 = titles.get_combined_minimum_size()
		if chip == null:
			return t
		var c: Vector2 = chip.get_combined_minimum_size()
		return Vector2(maxf(t.x, c.x), maxf(t.y, c.y) if _beside(size.x) else t.y + float(UiTokens.GAP_S) + c.y)

	func _place() -> void:
		var t: Vector2 = titles.get_combined_minimum_size()
		if chip == null:
			fit_child_in_rect(titles, Rect2(0.0, 0.0, size.x, size.y))
			return
		var c: Vector2 = chip.get_combined_minimum_size()
		if _beside(size.x):
			var w: float = _natural()
			var x: float = clampf((size.x - w) * 0.5, 0.0, size.x - c.x - float(UiTokens.GAP_L) - w)
			fit_child_in_rect(titles, Rect2(x, (size.y - t.y) * 0.5, w, t.y))
			fit_child_in_rect(chip, Rect2(size.x - c.x, (size.y - c.y) * 0.5, c.x, c.y))
		else:
			fit_child_in_rect(titles, Rect2(0.0, 0.0, size.x, t.y))
			fit_child_in_rect(chip, Rect2((size.x - c.x) * 0.5, t.y + float(UiTokens.GAP_S), c.x, c.y))


var _services: AppServices = null
var _ui: UIManager = null
var _audio: AudioManager = null
var _stage_id: StringName = &""
var _stage: StageDefinition = null
var _result: StageResult = null
var _grant: RewardGrant = null
var _reduce: bool = false
var _compact: bool = false
var _stars: Array[TextureRect] = []
var _counters: Array[Dictionary] = []          # {label: LocText, key, value}
var _tween: Tween = null
var _pops: Array[Tween] = []                    # (0.2.2 — RA-06) 별마다 따로 도는 튀어 오름(UiMotion.pop_in) — 끝내기가 함께 멈춘다
var _opened_at: float = 0.0
var _eaten_at: float = -INF                     # (BUG-0127) 마지막으로 먹은 누름의 때 · 자리
var _eaten_where: Vector2 = KEY_SPOT
var _mash_from: float = -INF                    # (BUG-0136) 이어 누름이 시작된 때(지킴이가 먹었거나 연출을 끝낸 누름) — MASH_MAX_SEC까지만 먹는다
var _animating: bool = false
var _primary: Button = null
var _buttons: Dictionary = {}                   # action → Button
var _shown: Dictionary = {}                     # 시험·진단: 보인 값
var _undrawn: PackedStringArray = PackedStringArray()
var _modal_card: PanelContainer = null
var _body: ScrollContainer = null
var _built: bool = false
var _level_banner: Control = null               # (P6-CS) 레벨 업 배너(오를 때만)
var _level_announced: bool = false              # 레벨 업 소리·튀어 오름을 냈는가(한 번)
var _coins_announced: bool = false              # 코인 소리를 냈는가(한 번)
var _tight: int = 0                             # (D-193 검토) 촘촘한 배치 단계(0 = 보통)
var _settling: bool = false
var _notes: Array[Control] = []                 # 최고 기록 · 격려 · 새 섬 · 도전 한 줄들
var _more: Control = null                       # (0.5.0) "더 있음" 화살표(몸통이 넘칠 때만)
var _replay_button: Button = null               # (P6-CS — CR-ED-6) 🎬 보여 주기


func setup(services: AppServices, args: Dictionary) -> void:
	_services = services
	_stage_id = StringName(String(args.get("stage_id", "")))
	_audio = args.get("audio", null) as AudioManager
	_result = args.get("result", null) as StageResult
	_grant = args.get("grant", null) as RewardGrant
	if services != null and services.game != null:
		if _result == null:
			_result = services.game.get_last_result()
		if _grant == null:
			_grant = services.game.get_last_grant()
	if _stage_id == &"" and _result != null:
		_stage_id = _result.stage_id
	if services != null and services.worlds != null and _stage_id != &"":
		_stage = services.worlds.get_stage(_stage_id)
	if _stage == null and services != null and services.stage_manager != null and services.stage_manager.get_session() != null:
		_stage = services.stage_manager.get_session().stage
	if services != null and services.settings != null and services.settings.is_loaded():
		_reduce = bool(services.settings.get_settings().get_value("accessibility", "reduce_motion"))


func bind_ui(ui: UIManager) -> void:
	_ui = ui


func _ready() -> void:
	if _services == null and not DevSceneFallback.ensure(self):
		return
	_opened_at = _now()
	get_tree().process_frame.connect(_on_first_frame, CONNECT_ONE_SHOT)
	var view: Vector2 = get_viewport_rect().size
	_compact = view.x < UiTokens.PUZZLE_REGULAR_MIN.x or view.y < UiTokens.PUZZLE_REGULAR_MIN.y
	_build()
	_fix_counts()
	_slim_banner()
	_clamp_body.call_deferred()
	_settle()
	_play_in()
	if _primary != null:
		_primary.grab_focus()


## 지금 보인 값(시험·진단): stars · coins · xp · persistence · unlocked(이름 키) · items·badges(그린 것) · star_keys · stats · praise · try ·
## best_kept · level · title · primary(주 행동 이름) · actions(보이는 단추 이름)
func get_shown() -> Dictionary:
	return _shown.duplicate(true)


## 정의가 아직 없어 그리지 않은 꾸미기·배지 id(Queen D-076 Q-S7 — 보고서 미구현 표)
func undrawn_rewards() -> PackedStringArray:
	return _undrawn


func is_animating() -> bool:
	return _animating


## 열린 지 몇 초(지킴이 SKIP_AFTER_SEC 판단 — 시험·진단)
func opened_for_sec() -> float:
	return _now() - _opened_at


## 남은 연출(별 채움·카운트업)을 바로 끝낸다
func finish_animation() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
	for tw: Tween in _pops:                  # (0.2.2 — RA-06 이전 Phase 결함) 건너뛴 뒤에도 별 크기가 0.3 s 더 자랐다(끝 화면 CD-7과 같은 꼴)
		if tw != null and tw.is_valid():
			tw.kill()
	_pops.clear()
	for i: int in range(_stars.size()):
		_set_star(i, i < _star_count())
		_stars[i].scale = Vector2.ONE
		_stars[i].modulate.a = 1.0
	for c: Dictionary in _counters:
		(c["label"] as LocText).set_key(String(c["key"]), {"n": int(c["value"])})
	_announce_level(false)                   # (P6-CS) 소리 차례 = 연출과 같게(레벨 업 → 코인)
	_announce_coins()
	if _level_banner != null:
		_level_banner.scale = Vector2.ONE
		_level_banner.modulate.a = 1.0
	_animating = false


func handle_back() -> bool:
	_close_and_dismiss(false)
	return true


## (Core 0.3.2 BUG-0092) 창 크기 · UI 배율이 바뀌면 몸통 한도를 다시 잰다(언어 · 글자 크기로 몸통 길이가 바뀌면 몸통 최소 크기 신호로 — _build).
## 전에는 열 때 한 번만 재서, 큰 논리 화면(예: 1536×864)에서 연 카드가 그 뒤 작아진 화면(1280×720)에서 단추 줄을 화면 아래로 밀었다
## (창 게이트 UX-A03 162줄 — 보상이 열리는 순간의 화면 크기에 따라 가끔). 미션 패널 · 새 블록 카드와 같은 꼴
func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_inside_tree():
		_clamp_body.call_deferred()
		if _body != null and not _settling:              # 창이 작아져 넘치면 그때 촘촘하게(열 때와 같은 길)
			_settle()
	elif (what == NOTIFICATION_TRANSLATION_CHANGED or what == NOTIFICATION_THEME_CHANGED) and is_inside_tree():
		_fix_counts()
		_slim_banner()


## 숫자 칸의 폭 = 끝 값의 폭(자릿수마다 가장 넓은 숫자로) — 0에서 세어 올라가는 동안 카드가 움직이지 않는다. 언어 · 글자 크기가 바뀌면 다시
func _fix_counts() -> void:
	for c: Dictionary in _counters:
		var lab: LocText = c["label"]
		var font: Font = lab.get_theme_font(&"font")
		var px: int = lab.get_theme_font_size(&"font_size")
		var widest: String = "0"
		for d: int in range(10):
			if font.get_string_size(str(d), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > font.get_string_size(widest, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x:
				widest = str(d)
		var full: String = tr(String(c["key"])).format({"n": widest.repeat(str(int(c["value"])).length())})
		lab.custom_minimum_size.x = ceilf(font.get_string_size(full, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x) + 2.0


## 글 줄바꿈이 끝나 높이를 믿을 수 있을 때(두 틀 — 그 전에는 글 폭이 0이라 길게 잰다) 넘치면 한 단계씩 촘촘하게
func _settle() -> void:
	_settling = true
	await _settle_steps()
	_settling = false


func _settle_steps() -> void:
	while _tight < TIGHT_STEPS:
		for k: int in range(2):
			await get_tree().process_frame
			if not is_inside_tree():
				return
		if (_body.get_child(0) as Control).get_combined_minimum_size().y <= _body_room():
			break
		_tight += 1
		_tighten(_tight)
	_clamp_body()
	await get_tree().process_frame
	if not is_inside_tree():
		return
	for box: Node in _body.find_children("Box", "BoxContainer", true, false):   # 폭이 줄며 두 줄이 된 이름 — 엔진이 가운데 맞춤을 한 줄 높이로 남겨 둔다
		(box as Container).queue_sort()
	_clamp_body()


func _tighten(step: int) -> void:
	var look: Dictionary = TIGHT[_mode()]
	var content: VBoxContainer = _body.get_child(0) as VBoxContainer
	if step == 1:
		_fit_modal_width()
		_join_notes(content)
		var cards: HFlowContainer = content.find_child("Cards", true, false) as HFlowContainer
		cards.add_theme_constant_override(&"h_separation", UiTokens.GAP_S)
		cards.add_theme_constant_override(&"v_separation", UiTokens.GAP_S)
		for n: Node in cards.get_children():
			_slim_card(n as PanelContainer, look)
		return
	if step == 3:
		_lay_stars_beside_text()
		_join_how(content)
		var box: StyleBox = _modal_card.get_theme_stylebox(&"panel").duplicate() as StyleBox
		box.content_margin_top -= TIGHT_EDGE
		box.content_margin_bottom -= TIGHT_EDGE
		_modal_card.add_theme_stylebox_override(&"panel", box)
		return
	content.add_theme_constant_override(&"separation", TIGHT_GAP)
	for i: int in range(_stars.size()):
		var px: float = float(look["star"])
		_stars[i].custom_minimum_size = Vector2(roundf(px * (STAR_MID if i == 1 else 1.0)), roundf(px * STAR_MID))
		(_stars[i].get_parent() as BoxContainer).add_theme_constant_override(&"separation", 0)
	_slim_box(content.find_child("StarStage", true, false) as PanelContainer, 0.0, -1.0)
	if _replay_button != null:
		_replay_button.custom_minimum_size.y = float(UiTokens.TARGET_MIN)


## (0.5.0) 별 칸을 눕힌다: 별 옆에 기준 글(칸 폭은 그대로 — 글이 짧으면 별과 함께 칸 가운데, 길면 별 옆에서 줄바꿈)
func _lay_stars_beside_text() -> void:
	for star: TextureRect in _stars:
		var col := star.get_parent() as BoxContainer
		var lab := col.get_node(^"Criterion") as Label
		var room: float = lab.custom_minimum_size.x - star.custom_minimum_size.x - float(UiTokens.GAP_S)
		col.custom_minimum_size.x = lab.custom_minimum_size.x
		col.vertical = false
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override(&"separation", UiTokens.GAP_S)
		star.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lab.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		lab.custom_minimum_size.x = minf(room, ceilf(AutoFit.text_width(lab, lab.text, lab.get_theme_font_size(&"font_size"))) + 2.0)


## (0.5.0) 격려 글을 블록 · 걸음 비교와 함께: 모두 한 줄에 들어가면 그 줄 끝에 이어서, 아니면 비교 아래에 쌓아 🎬 단추 옆에(단추 높이 안에 두 줄이 든다)
func _join_how(content: VBoxContainer) -> void:
	var how := content.get_node_or_null(^"How") as HFlowContainer
	var notes := content.get_node_or_null(^"Notes") as HFlowContainer
	if how == null or notes == null:
		return
	var room: float = _modal_card.custom_minimum_size.x - 2.0 * UiTokens.GAP_XL - 2.0 * UiTokens.GAP_M
	var gap: float = float(UiTokens.GAP_L)
	var wide: float = -gap
	for c: Node in how.get_children() + notes.get_children():
		wide += (c as Control).get_combined_minimum_size().x + gap
		(c as Control).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if wide <= room:
		for n: Node in notes.get_children():
			n.reparent(how, false)
		notes.queue_free()
		return
	var stats := how.get_node_or_null(^"Stats") as Control
	if _replay_button == null or stats == null:
		return
	var lines: VBoxContainer = UiBuild.vbox(TIGHT_GAP)
	lines.name = "HowLines"
	lines.custom_minimum_size.x = room - _replay_button.get_combined_minimum_size().x - gap
	lines.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	how.add_child(lines)
	how.move_child(lines, 0)
	stats.reparent(lines, false)
	notes.reparent(lines, false)


## 촘촘한 배치의 모달 폭 — 화면이 작아지면 함께 줄어든다
func _fit_modal_width() -> void:
	_modal_card.custom_minimum_size.x = minf(float((TIGHT[_mode()] as Dictionary)["modal"]), get_viewport_rect().size.x - 2.0 * UiTokens.GAP_L)


## 카드 하나를 촘촘하게: 그림 · 여백을 줄이고, 이름은 두 줄 안에 들 만큼의 폭으로
func _slim_card(card: PanelContainer, look: Dictionary) -> void:
	var icon: float = float(look["icon"])
	_slim_box(card, float(UiTokens.LIP), float(UiTokens.GAP_S + 4))
	card.custom_minimum_size = Vector2(float(look["card"]), 0.0)
	for b: Node in card.find_children("*", "RoundBadge", true, false):
		(b as Control).custom_minimum_size = Vector2(icon, icon)
		(b.get_parent() as BoxContainer).add_theme_constant_override(&"separation", UiTokens.GAP_S)
	var title: Label = card.find_child("Name", true, false) as Label
	if title != null:
		var font: Font = title.get_theme_font(&"font")
		var px: int = title.get_theme_font_size(&"font_size")
		var words: PackedStringArray = tr(title.text).split(" ", false)
		var need: float = font.get_string_size(tr(title.text), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		if words.size() > 1 and need > float(look["card"]) - icon - 40.0:      # 두 줄로 나눴을 때의 긴 쪽
			var best: float = need
			for k: int in range(1, words.size()):
				var a: float = font.get_string_size(" ".join(words.slice(0, k)), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
				var c: float = font.get_string_size(" ".join(words.slice(k)), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
				best = minf(best, maxf(a, c))
			need = best
		title.custom_minimum_size.x = clampf(ceilf(need) + 10.0, float(look["card"]) - icon - 40.0, float(look["card"]) * 1.4)


func _slim_box(card: PanelContainer, lip: float, side: float) -> void:
	var box: StyleBox = card.get_theme_stylebox(&"panel").duplicate() as StyleBox
	box.content_margin_top = TIGHT_PAD
	box.content_margin_bottom = TIGHT_PAD + lip
	if side >= 0.0:
		box.content_margin_left = side
		box.content_margin_right = side
	card.add_theme_stylebox_override(&"panel", box)


## 한 줄씩이던 격려 글들을 한 줄에 나란히(한 줄에 들어가는 것만 — 긴 번역은 제 줄 그대로)
func _join_notes(content: VBoxContainer) -> void:
	var room: float = _modal_card.custom_minimum_size.x - 2.0 * UiTokens.GAP_XL - 2.0 * UiTokens.GAP_M
	var row := HFlowContainer.new()
	row.name = "Notes"
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"h_separation", UiTokens.GAP_L)
	for n: Control in _notes:
		var l := n as Label
		if l != null:
			var w: float = l.get_theme_font(&"font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size(&"font_size")).x
			if w > room:
				continue
			l.autowrap_mode = TextServer.AUTOWRAP_OFF
		elif n.get_combined_minimum_size().x > room:
			continue
		if row.get_parent() == null:
			content.add_child(row)
			content.move_child(row, n.get_index())
		n.reparent(row, false)
	if row.get_parent() == null:
		row.free()


## 화면 높이 안전망: 몸통(단추 줄 위 전부)이 화면보다 길면(큰 글자·긴 번역) 몸통만 세로로 넘겨 보게 하고 단추 줄은 늘 보인다(실패 패널 §6.8과 같은 꼴).
## 지금 화면 높이로 잰다 — 열 때 · 화면 크기가 바뀔 때 · 몸통 내용 높이가 바뀔 때(BUG-0092)
func _clamp_body() -> void:
	if _body == null or not is_inside_tree():
		return
	if _tight > 0:
		_fit_modal_width()
	var content: Control = _body.get_child(0) as Control
	var avail: float = _body_room()
	var full: float = content.get_combined_minimum_size().y
	_body.custom_minimum_size.y = maxf(0.0, full if full <= avail else _cut_between_cards(content, _cut_above_pressable(content, avail)))
	_body.clip_contents = full > avail                      # 다 보이면 자르지 않는다 — 카드 그림자가 끝에서 끊기지 않게
	_show_more.call_deferred()


## (0.5.0) 넘칠 때 아래 끝(h)이 카드 줄을 가늘게(ROW_SHOWN_MIN 아래로) 자르면 그 줄 앞에서 끊는다. 줄 = 흐름 줄이 놓은 카드들의 실제 자리
func _cut_between_cards(content: Control, h: float) -> float:
	var cards: Control = content.get_node_or_null(^"Cards") as Control
	if cards == null:
		return h
	for c: Node in cards.get_children():
		var top: float = cards.position.y + (c as Control).position.y
		var shown: float = h - top
		if top > 0.0 and shown > 0.0 and shown < (c as Control).size.y * ROW_SHOWN_MIN:
			return top - float(cards.get_theme_constant(&"v_separation")) * 0.5
	return h


## (0.5.0) 아래에 더 있으면 몸통 아래 끝 가운데에 화살표(누르는 것이 아니다 — 넘김은 휠 · 막대). 끝까지 넘기면 사라진다
func _show_more() -> void:
	if _body == null or not is_inside_tree():
		return
	var bar: VScrollBar = _body.get_v_scroll_bar()
	var below: bool = bar.visible and bar.value < bar.max_value - bar.page - 8.0
	if below and _more == null:
		_more = RoundBadge.with_icon(load(ICON_EDITOR + "down.svg") as Texture2D, float(UiTokens.TARGET_MIN) * 0.75, &"paper_sky", &"line", 0.6)
		_more.name = "MoreBelow"
		_more.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_more.top_level = true
		_body.add_child(_more, false, Node.INTERNAL_MODE_BACK)
		bar.value_changed.connect(func(_v: float) -> void: _show_more())
	if _more == null:
		return
	_more.visible = below
	_more.size = _more.custom_minimum_size
	var box: Rect2 = _body.get_global_rect()
	_more.global_position = Vector2(box.get_center().x, box.end.y) - _more.size * Vector2(0.5, 0.6)


## 몸통이 쓸 수 있는 높이 = 화면 − 바깥 여백 − 카드 안 여백 · 옆면 − 단추 줄
func _body_room() -> float:
	return get_viewport_rect().size.y - 4.0 * float(UiTokens.GAP_L) - BUTTON_H - float(UiTokens.GAP_M + UiTokens.LIP) - 2.0 + (4.0 * TIGHT_EDGE if _tight >= 3 else 0.0)


## (Core 0.3.2 BUG-0092) 몸통이 넘칠 때 아래 끝(한도 h)이 누를 것이 든 줄(🎬 다시 보기 등)을 가로지르면 그 줄 위에서 끊는다 — 단추가 몇 px만
## 보이는(누를 곳이 64보다 작은) 채로 서지 않고 넘겨서 다 보게(UX-A01 · CR-F4). 다시 재면서 한도가 화면마다 달라져 드러남(xx · Compact 카드를
## 1920×1080에서: 내용 929 · 한도 864 → 다시 보기 단추 7 px만 보임 · ko · en 1536×864에서 57 · 25 px — 창 폴더 IT-LO-08). 줄 위치 = 앞 줄 최소 높이 +
## 줄 사이(내용 VBox — 늘어나는 줄 없음)
func _cut_above_pressable(content: Control, h: float) -> float:
	var sep: float = float(content.get_theme_constant(&"separation"))
	var top: float = 0.0
	for c: Node in content.get_children():
		var row := c as Control
		if row == null or not row.visible:
			continue
		var bottom: float = top + row.get_combined_minimum_size().y
		if top > 0.0 and top < h and h < bottom and _has_pressable(row):
			return top
		top = bottom + sep
	return h


static func _has_pressable(n: Node) -> bool:
	if n is BaseButton and (n as Control).visible:
		return true
	for c: Node in n.get_children():
		if c is Control and (c as Control).visible and _has_pressable(c):
			return true
	return false


## 0.5 s 지킴이는 화면이 처음 그려질 때부터 센다(느린 컴퓨터에서 카드를 만드는 시간이 지킴이를 다 쓰지 않게)
func _on_first_frame() -> void:
	_opened_at = _now()


## (P4-FP RB-10 · BUG-0127) 누름 지킴이 — 단추 · 초점보다 먼저 본다(_input). 맨 위 화면일 때만. 마우스 바퀴 · 뗌은 그대로 지나간다
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or (_ui != null and _ui.get_top_screen() != self):
		return
	var mouse := event as InputEventMouseButton
	if mouse != null:
		if mouse.pressed and (mouse.button_index < MOUSE_BUTTON_WHEEL_UP or mouse.button_index > MOUSE_BUTTON_WHEEL_RIGHT) \
				and _eats_press(mouse.global_position):
			get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.is_action(&"ui_accept", true):
		if _eats_press(KEY_SPOT) if event.is_pressed() else (opened_for_sec() < SKIP_AFTER_SEC or _animating):
			get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.is_action(&"ui_back") and opened_for_sec() < SKIP_AFTER_SEC:
		get_viewport().set_input_as_handled()


## 이 누름을 먹는가(단추까지 가지 않는다 — 머리 주석 ①②③). 연출 중이면 연출을 끝낸다
func _eats_press(at: Vector2) -> bool:
	var eat: bool = opened_for_sec() < SKIP_AFTER_SEC
	if not eat and _animating:
		finish_animation()
		eat = true
	elif not eat:
		if _now() - _eaten_at < SKIP_AFTER_SEC and at.distance_to(_eaten_where) <= SAME_SPOT_PX and _now() - _mash_from < MASH_MAX_SEC:
			_eaten_at = _now()
			_eaten_where = at
			return true
		return false
	if eat:
		_mash_from = _now()
		_eaten_at = _now()
		_eaten_where = at
	return eat


# ------------------------------------------------------------------ 조립

## 조립(트리에 들어온 뒤 한 번 — 논리 화면으로 Regular·Compact를 고른다: WF-09 모달 1200 / 1040, 별 120 / 72, 카드 260×120 / 220×96).
## 카드 = [몸통(제목·별·비교·격려·카드·도전 — 넘치면 세로로 넘김)] + [단추 줄(늘 보임)]
func _build() -> void:
	if _built:
		return
	_built = true
	name = "RewardScreen"
	UiBuild.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var mode: String = _mode()
	var dim: ColorRect = UiBuild.dim()
	add_child(dim)
	var card := PanelContainer.new()
	_modal_card = card
	card.name = "Card"
	card.theme_type_variation = &"ModalPanel"
	var view: Vector2 = get_viewport_rect().size if is_inside_tree() else Vector2(float(MODAL_W[mode]) + 64.0, 1080.0)
	card.custom_minimum_size = Vector2(minf(float(MODAL_W[mode]), view.x - 2.0 * UiTokens.GAP_L), 0.0)
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_M)
	box.name = "Box"
	card.add_child(box)
	_body = ScrollContainer.new()
	_body.name = "Body"
	_body.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body.focus_mode = Control.FOCUS_NONE
	box.add_child(_body)
	var col: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S if _compact else UiTokens.GAP_M)
	col.name = "Content"
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_child(col)
	col.minimum_size_changed.connect(_clamp_body, CONNECT_DEFERRED)   # (Core 0.3.2 BUG-0092) 언어 · 글자 크기 · 줄바꿈으로 몸통 길이가 바뀌면 다시
	col.add_child(_title_row())
	col.add_child(_stars_row(float(STAR_PX[mode]), card.custom_minimum_size.x - 2.0 * UiTokens.GAP_XL - 2.0 * UiTokens.GAP_M))   # ModalPanel 좌우 여백 = GAP_XL
	# 어떻게 풀었나: 블록 · 걸음 비교 + 🎬 다시 보기를 한 줄에(넘치면 다음 줄)
	var how := HFlowContainer.new()
	how.name = "How"
	how.alignment = FlowContainer.ALIGNMENT_CENTER
	how.add_theme_constant_override(&"h_separation", UiTokens.GAP_L)
	how.add_theme_constant_override(&"v_separation", UiTokens.GAP_S)
	var stats: Control = _stats_line()
	if stats != null:
		stats.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		how.add_child(stats)
	var replay: Control = _replay_row()
	if replay != null:
		how.add_child(replay)
	if how.get_child_count() > 0:
		col.add_child(how)
	else:
		how.free()
	_notes = _note_lines()
	for line: Control in _notes:
		col.add_child(line)
	col.add_child(_cards_row())
	var tr_line: Control = _try_line()
	if tr_line != null:
		col.add_child(tr_line)
		_notes.append(tr_line)
	box.add_child(_buttons_row())
	add_child(UiBuild.centered(card))


func _mode() -> String:
	return "compact" if _compact else "regular"


## 제목 · 스테이지 이름 · (레벨이 오르면) 레벨 배너 = TitleLine. (Core 0.2.1 — CD-5와 같은 꼴, P5-F1) 제목과 이름은 흐름 줄 — 카드 안 폭을 넘으면 다음 줄로(가운데 맞춤)
func _title_row() -> Control:
	var line := TitleLine.new()
	line.name = "TitleRow"
	var row := HFlowContainer.new()
	row.name = "Titles"
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"h_separation", UiTokens.GAP_M)
	row.add_theme_constant_override(&"v_separation", UiTokens.GAP_S)
	var t: Label = UiBuild.label("core.ui.reward.title", &"DisplayLabel" if not _compact else &"TitleLabel")
	t.name = "Title"
	row.add_child(t)
	if _stage != null and not _stage.title_key.is_empty():
		var st: Label = UiBuild.label(_stage.title_key, &"HeadingLabel" if not _compact else &"MessageLabel")
		st.name = "StageTitle"
		row.add_child(st)
	for l: Node in row.get_children():
		(l as Label).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(row)
	line.titles = row
	var level: Control = _level_line()
	if level != null:
		line.add_child(level)
		line.chip = level
	return line


## 별 3칸 + 칸마다 기준 문장(채워진 별 = 칠한 별 모양, 빈 별 = 테두리만 — 색만으로 가르지 않는다).
## (P4-I2 결함 D4) 기준 문장은 칸 폭(카드 안 폭 − 칸 사이 2개 ÷ 3)에서 줄바꿈 — 큰 글자·긴 번역에서도 별 줄이 카드(화면)보다 넓어지지 않는다
func _stars_row(px: float, inner_w: float) -> Control:
	var stage := StarStage.new()
	stage.name = "StarStage"
	stage.theme_type_variation = &"SunnyPanel"
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	var col_w: float = floorf(maxf(px, (inner_w - 2.0 * float(UiTokens.GAP_L)) / 3.0))
	row.name = "Stars"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	stage.add_child(row)
	var criteria: Array[Dictionary] = star_criteria(_stage)
	var keys: Array = []
	for i: int in range(3):
		var col := BoxContainer.new()                        # 세워 놓은 상자 — 카드가 많으면 눕힌다(_lay_stars_beside_text)
		col.vertical = true
		col.add_theme_constant_override(&"separation", UiTokens.GAP_S)
		col.name = "Star%d" % (i + 1)
		var tex := TextureRect.new()
		tex.name = "Icon"
		var side: float = roundf(px * (STAR_MID if i == 1 else 1.0))
		tex.custom_minimum_size = Vector2(side, roundf(px * STAR_MID))      # 칸 높이는 셋이 같고 그림은 칸 가운데(가운데 별만 크다)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		col.add_child(tex)
		_stars.append(tex)
		var c: Dictionary = criteria[i]
		var lab: LocText = UiBuild.loc_text(String(c["key"]), c["args"] as Dictionary, &"CaptionLabel" if i >= _star_count() else &"BodyLabel")
		lab.name = "Criterion"
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lab.custom_minimum_size.x = col_w
		col.add_child(lab)
		keys.append(String(c["key"]))
		row.add_child(col)
		_set_star(i, false)
	_shown["stars"] = _star_count()
	_shown["star_keys"] = keys
	return stage


## 별 기준 문장(§6.12): [{key, args}] × 3. ★★ 블록 수는 StarRater.rate로 잰다(같은 공식 — UI가 다시 쓰지 않음)
static func star_criteria(stage: StageDefinition) -> Array[Dictionary]:
	var out: Array[Dictionary] = [{"key": "core.ui.banner.reward_star1", "args": {}}]
	if stage == null:
		out.append({"key": "core.ui.banner.reward_star1", "args": {}})
		out.append({"key": "core.ui.banner.reward_star1", "args": {}})
		return out
	var par_b: int = stage.par_blocks()
	var par_c: int = stage.par_commands()
	out.append({"key": "core.ui.banner.reward_star_blocks", "args": {"n": two_star_blocks(stage)}})
	if par_c >= 0:
		out.append({"key": "core.ui.banner.reward_star_both", "args": {"n": par_b, "m": par_c}})
	else:
		out.append({"key": "core.ui.banner.reward_star_blocks", "args": {"n": par_b}})
	return out


## ★★를 받는 가장 큰 블록 수(명령 수는 par 그대로 — ★★ 조건의 블록 몫). StarRater.rate로 par부터 위로 잰다
static func two_star_blocks(stage: StageDefinition) -> int:
	var probe := StageResult.new()
	probe.success = true
	probe.commands_executed = maxi(0, stage.par_commands())
	var best: int = stage.par_blocks()
	for n: int in range(stage.par_blocks(), stage.par_blocks() + TWO_STAR_PROBE + 1):
		probe.blocks_used = n
		if StarRater.rate(stage, probe) >= 2:
			best = n
		else:
			break
	return best


func _stats_line() -> Control:
	if _result == null or _stage == null:
		return null
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	row.name = "Stats"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var stats: Dictionary = {"blocks": [_result.blocks_used, _stage.par_blocks()]}
	row.add_child(_compare("Blocks", "core.ui.banner.reward_blocks", _result.blocks_used, _stage.par_blocks()))
	if _stage.par_commands() >= 0:
		row.add_child(_compare("Steps", "core.ui.banner.reward_steps", _result.commands_executed, _stage.par_commands()))
		stats["steps"] = [_result.commands_executed, _stage.par_commands()]
	_shown["stats"] = stats
	return row


## "블록 9 / 기준 7" + 기준 이하면 ✓(초록 원 + 체크 — 모양으로도 보인다)
func _compare(node_name: String, key: String, used: int, par: int) -> Control:
	var h: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	h.name = node_name
	if used <= par:
		var ok: TextureRect = _icon(ICON_EDITOR + "check.svg", 32.0)
		ok.name = "Ok"
		h.add_child(ok)
	h.add_child(UiBuild.loc_text(key, {"used": used, "par": par}, &"BodyLabel"))
	return h


## 최고 기록 유지 · 과정 격려 · 새 섬(있을 때만, 각 한 줄)
func _note_lines() -> Array[Control]:
	var out: Array[Control] = []
	var best: int = 0
	if _services != null and _services.save != null and _stage_id != &"":
		best = _services.save.get_progress_view().get_stage_best_stars(_stage_id)
	var kept: bool = _result != null and best > _result.stars
	_shown["best_kept"] = kept
	if kept:
		out.append(_line("BestKept", "core.ui.banner.reward_best_kept"))
	var praise: String = praise_key(_result)
	_shown["praise"] = praise
	if not praise.is_empty():
		out.append(_line("Praise", praise))
	if _new_world():
		out.append(_line("NewWorldNote", "core.ui.banner.reward_new_world"))   # (CR-I2-3) 단추 NewWorld와 다른 이름
	var story: bool = world_story_waiting()
	_shown["world_story"] = story
	if story:
		out.append(_story_line())
	return out


## (P5-E1 — UI_UX_SPEC §2.4·§6.12 월드 완료 결과) 이 결과로 월드 완료 흐름이 기다리는가 = GameManager 대기 값(GM-8 — 그 월드가 처음 완료됐고
## completion.cutscene·finale을 선언). 단추 수·주 행동 규칙은 그대로 — 「다음으로」·「섬으로」가 흐름으로 가는 것은 GameManager(T10·T11)가 한다
func world_story_waiting() -> bool:
	return _services != null and _services.game != null and _services.game.get_pending_world_complete() != &""


## 🎬 + "섬에 이야기가 기다려!"(한 줄 — 이모지 글꼴이 없어 아이콘 + 글, N-H15와 같음)
func _story_line() -> Control:
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	row.name = "WorldStory"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var icon: TextureRect = _icon(ICON_UI + "story.svg", 40.0)
	icon.name = "Icon"
	row.add_child(icon)
	var l: LocText = UiBuild.loc_text("core.ui.banner.reward_world_story", {}, &"BodyLabel")
	l.name = "Text"
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER   # 한 줄(한 줄 안내 범주 30/64자 — 카드 폭 안, 가로 상자 안 줄바꿈 라벨은 폭 0으로 줄어든다)
	row.add_child(l)
	return row


## 과정 격려 키(GAME_DESIGN §7.2 ③ — 하나만): 다시 시도 → 한 단계 → 힌트. 없으면 ""
static func praise_key(result: StageResult) -> String:
	if result == null:
		return ""
	if result.attempt_index > 1:
		return "core.ui.banner.reward_praise_retry"
	if result.step_mode_used:
		return "core.ui.banner.reward_praise_step"
	if result.hints_used_max_level > 0:
		return "core.ui.banner.reward_praise_hint"
	return ""


func _line(node_name: String, key: String, args: Dictionary = {}) -> Control:
	var l: LocText = UiBuild.loc_text(key, args, &"BodyLabel")
	l.name = node_name
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


## 코인 · XP(+ 🌱 끈기) · 🔓 새로 열림 · 꾸미기 · 배지 카드(값이 0이면 그 카드 없음)
func _cards_row() -> Control:
	var row := HFlowContainer.new()
	row.name = "Cards"
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"h_separation", UiTokens.GAP_M)
	row.add_theme_constant_override(&"v_separation", UiTokens.GAP_M)
	var coins: int = _grant.coins if _grant != null else 0
	var xp: int = _grant.xp if _grant != null else 0
	var persist: int = int(_grant.xp_breakdown.get(&"persistence", 0)) if _grant != null else 0
	_shown["coins"] = coins
	_shown["xp"] = xp
	_shown["persistence"] = persist
	if coins > 0:
		row.add_child(_count_card("Coins", ICON_EDITOR + "coin.svg", "core.ui.reward.coins", coins))
	if xp > 0:
		var xc: Control = _count_card("Xp", ICON_EDITOR + "sparkle.svg", "core.ui.reward.xp", xp)
		if persist > 0:
			var p: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
			p.name = "Persistence"
			p.add_child(_icon(ICON_EDITOR + "sprout.svg", 32.0))
			p.add_child(UiBuild.loc_text("core.ui.reward.persist", {"n": persist}, &"CaptionLabel"))
			(xc.get_node(^"Box") as VBoxContainer).add_child(p)
		row.add_child(xc)
	var unlocked: Array = _unlocked_names()
	_shown["unlocked"] = unlocked
	var cap: int = int(UNLOCK_CARDS[_mode()])
	for i: int in range(mini(unlocked.size(), cap)):
		var uc: Control = _name_card("Unlocked%d" % i, ICON_EDITOR + "unlock.svg", "core.ui.reward.unlocked", String(unlocked[i]))
		if i == cap - 1 and unlocked.size() > cap:
			var more: LocText = UiBuild.loc_text("core.ui.goal.more", {"n": unlocked.size() - cap}, &"CaptionLabel")
			more.name = "More"
			uc.find_child("Head", true, false).add_child(more)            # "새로 열림 +2" — 카드 높이가 늘지 않게 머리 글 옆
		row.add_child(uc)
	var items: Array = []
	var badges: Array = []
	if _grant != null:
		for id: String in _grant.items:
			var cd: CosmeticDefinition = _cosmetic_def(StringName(id))
			if cd == null:
				_undrawn.append(id)
				continue
			items.append(id)
			row.add_child(_name_card("Item_" + id.replace(".", "_"), _def_icon(UiBuild.cosmetic_picture_path(_services, cd),
					ICON_EDITOR + "sparkle.svg"), "core.ui.reward.item", cd.name_key, 0.86))
		for id2: String in _grant.achievements:
			var ad: AchievementDefinition = _achievement_def(StringName(id2))
			if ad == null:
				_undrawn.append(id2)
				continue
			badges.append(id2)
			row.add_child(_name_card("Badge_" + id2.replace(".", "_"), _def_icon(UiBuild.def_icon_path(_services, ad.achievement_id, ad.icon),
					ICON_EDITOR + "badge.svg"), "core.ui.reward.badge", ad.name_key))
	_shown["items"] = items
	_shown["badges"] = badges
	return row


## (P6-CS — CR-T-2) 꾸미기 정의: ProgressionService(Core 카탈로그 → 모듈) 먼저, 진행 서비스가 없는 조립이면 WorldRegistry
func _cosmetic_def(id: StringName) -> CosmeticDefinition:
	if _services == null:
		return null
	if _services.progression != null:
		return _services.progression.get_cosmetic(id)
	return _services.worlds.get_cosmetic(id) if _services.worlds != null else null


func _achievement_def(id: StringName) -> AchievementDefinition:
	if _services == null:
		return null
	if _services.progression != null:
		return _services.progression.get_achievement(id)
	return _services.worlds.get_achievement(id) if _services.worlds != null else null


## 정의 아이콘(있는 파일이면), 아니면 기본 아이콘
static func _def_icon(path: String, fallback: String) -> String:
	return path if not path.is_empty() and ResourceLoader.exists(path) else fallback


func _card(node_name: String) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = node_name
	card.theme_type_variation = &"SlimPanel"
	card.custom_minimum_size = CARD_SIZE[_mode()] as Vector2
	var box: VBoxContainer = UiBuild.vbox(UiTokens.GAP_S)
	box.name = "Box"
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(box)
	return card


## 숫자 카드: 아이콘 + "코인 +n"(0에서 n까지 600 ms — 움직임 줄이기면 바로)
func _count_card(node_name: String, icon: String, key: String, value: int) -> Control:
	var card: PanelContainer = _card(node_name)
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(RoundBadge.with_icon(load(icon) as Texture2D, CARD_ICON_PX, &"sunny", &"line_yellow", 0.72))
	var lab: LocText = UiBuild.loc_text(key, {"n": 0 if not _reduce else value}, &"HeadingLabel")
	lab.name = "Value"
	row.add_child(lab)
	(card.get_node(^"Box") as VBoxContainer).add_child(row)
	_counters.append({"label": lab, "key": key, "value": value})
	return card


## 이름 카드: 아이콘 + 머리(새로 열림 · 새 꾸미기 · 새 배지) + 이름(모듈·Core 키)
func _name_card(node_name: String, icon: String, head_key: String, name_key: String, icon_ratio: float = 0.72) -> Control:
	var card: PanelContainer = _card(node_name)
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	row.add_child(RoundBadge.with_icon(load(icon) as Texture2D, CARD_ICON_PX, &"paper_sky", &"line", icon_ratio))
	var texts: VBoxContainer = UiBuild.vbox(0)
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var head: HBoxContainer = UiBuild.hbox(UiTokens.GAP_S)
	head.name = "Head"
	head.add_child(UiBuild.label(head_key, &"CaptionLabel"))
	texts.add_child(head)
	var n: Label = UiBuild.label(name_key, &"BodyLabel")
	n.name = "Name"
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	n.custom_minimum_size.x = (CARD_SIZE[_mode()] as Vector2).x - 72.0
	texts.add_child(n)
	row.add_child(texts)
	(card.get_node(^"Box") as VBoxContainer).add_child(row)
	return card


## 새로 열린 것의 이름 키(스테이지 제목 · 미션 제목 · 월드 이름 · 정의가 있는 꾸미기 이름)
func _unlocked_names() -> Array:
	var out: Array = []
	if _grant == null or _services == null or _services.worlds == null:
		return out
	var reg: WorldRegistry = _services.worlds
	for id: Variant in (_grant.unlocked.get(&"worlds", []) as Array):
		var w: RegisteredWorld = reg.get_world(StringName(String(id)))
		if w != null and w.manifest != null:
			out.append(w.manifest.display_name)
	for id2: Variant in (_grant.unlocked.get(&"missions", []) as Array):
		var m: MissionDefinition = reg.get_mission(StringName(String(id2)))
		if m != null:
			out.append(m.title_key)
	for id3: Variant in (_grant.unlocked.get(&"stages", []) as Array):
		var s: StageDefinition = reg.get_stage(StringName(String(id3)))
		if s != null:
			out.append(s.title_key)
	for id4: Variant in (_grant.unlocked.get(&"cosmetics", []) as Array):
		var c: CosmeticDefinition = reg.get_cosmetic(StringName(String(id4)))
		if c != null:
			out.append(c.name_key)
	return out


func _new_world() -> bool:
	return _grant != null and not (_grant.unlocked.get(&"worlds", []) as Array).is_empty()


## 레벨이 올랐으면 제목 줄 끝에 레벨 업 배너(P6-CS — §6.12 "⬆ 레벨 3!" · WF-09 새 칭호도 배너에): ⬆ 아이콘 + "레벨 n!" + 새 칭호.
## 튀어 오름·소리(core.sfx.level_up)는 별 다음(_play_in — _announce_level). 따로 줄을 두지 않는다(Compact 높이)
func _level_line() -> Control:
	if _grant == null or _grant.level_after <= _grant.level_before:
		_shown["level"] = 0
		_shown["title"] = ""
		return null
	_shown["level"] = _grant.level_after
	_shown["title"] = _grant.new_title_key
	var banner := PanelContainer.new()
	banner.name = "Level"
	banner.theme_type_variation = &"BannerPanel"
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	row.name = "Row"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var up: TextureRect = _icon(ICON_EDITOR + "up.svg", 40.0)
	up.name = "Up"
	row.add_child(up)
	var lv: LocText = UiBuild.loc_text("core.ui.reward.level", {"n": _grant.level_after}, &"HeadingLabel")
	lv.name = "Value"
	lv.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(lv)
	if not _grant.new_title_key.is_empty():
		var t: Label = UiBuild.label(_grant.new_title_key, &"BodyLabel")
		t.name = "RankTitle"
		t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(t)
	banner.add_child(row)
	_level_banner = banner
	return banner


## 레벨 배너는 제목 줄 높이 안에(위아래 여백만 줄인다 — 색 · 테두리는 테마 그대로)
func _slim_banner() -> void:
	var banner := _level_banner as PanelContainer
	if banner == null:
		return
	banner.remove_theme_stylebox_override(&"panel")
	var box: StyleBox = banner.get_theme_stylebox(&"panel").duplicate() as StyleBox
	box.content_margin_top = float(UiTokens.GAP_S)
	box.content_margin_bottom = float(UiTokens.GAP_S + UiTokens.LIP)
	banner.add_theme_stylebox_override(&"panel", box)


## 레벨 업 배너 알림(한 번): 튀어 오름(pop = true — 움직임 줄이기면 페이드) + core.sfx.level_up(짝 그림 = 배너)
func _announce_level(pop: bool) -> void:
	if _level_banner == null or _level_announced:
		return
	_level_announced = true
	if pop:
		var tw: Tween = UiMotion.pop_in(_level_banner, _reduce)
		if tw != null:
			_pops.append(tw)
	_play_sfx(LEVEL_UP_SFX)


## 코인 세기 시작 알림(한 번 — 코인이 있을 때): core.sfx.coin(짝 그림 = 코인 카드 숫자)
func _announce_coins() -> void:
	if _coins_announced or _grant == null or _grant.coins <= 0:
		return
	_coins_announced = true
	_play_sfx(COIN_SFX)


## 효과음(보인 차례를 get_shown()["sfx"]에): AudioManager(args audio)가 있으면 그것, 없으면 UIManager.request_sfx(CR-SN-1)
func _play_sfx(ref: StringName) -> void:
	if not _shown.has("sfx"):
		_shown["sfx"] = []
	(_shown["sfx"] as Array).append(String(ref))
	if _audio != null:
		_audio.play_sfx(ref)
	elif _ui != null:
		_ui.request_sfx(ref)


## (P6-CS — CR-ED-6) 🎬 보여 주기(블록 · 걸음 비교 옆 — 아래 퍼즐 화면에 start_replay가 있을 때만)
func _replay_row() -> Control:
	_shown["replay"] = ""
	var editor: Control = _ui.get_screen(EDITOR_SCREEN) if _ui != null else null
	if editor == null or not editor.has_method(REPLAY_METHOD):
		return null
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_M)
	row.name = "ReplayRow"
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	_replay_button = UiBuild.button("core.ui.reward.replay", &"SecondaryButton", REPLAY_SIZE)
	_replay_button.name = "Replay"
	UiBuild.set_icon(_replay_button, "story", 40)
	_replay_button.pressed.connect(_on_replay)
	row.add_child(_replay_button)
	_shown["replay"] = "shown"
	return row


## 🎬 누름: 퍼즐 화면 start_replay() — 받아들이면 모달 닫기 + dismiss_result(T9), 거절이면 단추 흐림(모달 그대로)
func _on_replay() -> void:
	var editor: Control = _ui.get_screen(EDITOR_SCREEN) if _ui != null else null
	if editor == null or not editor.has_method(REPLAY_METHOD) or not bool(editor.call(REPLAY_METHOD)):
		if _replay_button != null:
			_replay_button.disabled = true
		_shown["replay"] = "rejected"
		return
	_shown["replay"] = "started"
	if _ui != null:
		_ui.close_modal(&"reward")
	if _services != null and _services.game != null:
		_services.game.dismiss_result()


## 🎬 단추(없으면 null — 시험·진단)
func get_replay_button() -> Button:
	return _replay_button


## ★3 미만이면 도전 제안 한 줄(블록이 기준보다 많으면 블록 차이, 아니면 걸음 차이)
func _try_line() -> Control:
	_shown["try"] = ""
	if _result == null or _stage == null or _result.stars >= 3:
		return null
	var over_b: int = _result.blocks_used - _stage.par_blocks()
	if over_b > 0:
		_shown["try"] = "core.ui.banner.reward_try_blocks"
		return _line("TryPar", "core.ui.banner.reward_try_blocks", {"n": over_b})
	var over_c: int = _result.commands_executed - _stage.par_commands()
	if _stage.par_commands() >= 0 and over_c > 0:
		_shown["try"] = "core.ui.banner.reward_try_steps"
		return _line("TryPar", "core.ui.banner.reward_try_steps", {"n": over_c})
	return null


## 단추 줄: [다시 하기] [섬으로] [주 행동] — 주 행동은 오른쪽·가장 큼(§6.12)
func _buttons_row() -> Control:
	var row: HBoxContainer = UiBuild.hbox(UiTokens.GAP_L)
	row.name = "Buttons"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var to_hub_ok: bool = SceneManager.has_destination(Route.Kind.HUB) and SceneManager.has_destination(Route.Kind.WORLD_MAP)
	var map_ok: bool = SceneManager.has_destination(Route.Kind.WORLD_MAP)
	var last_in_mission: bool = _last_in_mission()
	var primary: StringName = &"next"
	if _new_world() and map_ok:
		primary = &"new_world"
	elif last_in_mission:
		primary = &"mission_end" if to_hub_ok else &"retry"
	var actions: Array[StringName] = [&"retry"]
	if to_hub_ok and primary != &"mission_end":
		actions.append(&"to_island")
	if primary != &"retry":
		actions.append(primary)
	for a: StringName in actions:
		var b: Button = _make_button(a, a == primary)
		row.add_child(b)
		_buttons[a] = b
		if a == primary:
			_primary = b
	if primary == &"retry":
		_primary = _buttons[&"retry"]
		_primary.theme_type_variation = &"PrimaryButton"
	_shown["primary"] = String(primary)
	var names: Array = []
	for a2: StringName in actions:
		names.append(String(a2))
	_shown["actions"] = names
	return row


func _make_button(action: StringName, primary: bool) -> Button:
	var spec: Array = BUTTONS[action]
	var b: Button = UiBuild.button(String(spec[1]), &"PrimaryButton" if primary else &"SecondaryButton",
			Vector2(PRIMARY_W if primary else BUTTON_W, BUTTON_H))
	b.name = String(spec[0])
	b.icon = load(ICON_EDITOR + String(spec[2])) as Texture2D
	b.expand_icon = false
	b.add_theme_constant_override(&"icon_max_width", 40)
	b.add_theme_constant_override(&"h_separation", UiTokens.GAP_S)
	b.pressed.connect(_on_action.bind(action))
	return b


func _last_in_mission() -> bool:
	if _services == null or _services.missions == null or _stage_id == &"":
		return false
	if _services.missions.mission_for_stage(_stage_id) == null:
		return false
	return _services.missions.next_stage_in_mission(_stage_id) == &""


# ------------------------------------------------------------------ 연출

func _star_count() -> int:
	return clampi(_result.stars if _result != null else 0, 0, 3)


func _set_star(i: int, filled: bool) -> void:
	if i < 0 or i >= _stars.size():
		return
	_stars[i].texture = load(ICON_UI + ("banner_star.svg" if filled else "star_outline.svg")) as Texture2D
	_stars[i].set_meta(&"filled", filled)


## 별 0.4 s 간격 → 카운트업 600 ms(움직임 줄이기 = 바로 끝 모양)
func _play_in() -> void:
	if _reduce:
		finish_animation()
		return
	_animating = true
	_tween = create_tween()
	for i: int in range(_star_count()):
		_tween.tween_interval(STAR_SEC)
		_tween.tween_callback(_fill_star.bind(i))
	_tween.tween_callback(_announce_level.bind(true))
	_tween.tween_callback(_announce_coins)
	for c: Dictionary in _counters:
		var lab: LocText = c["label"]
		var key: String = String(c["key"])
		_tween.tween_method(func(v: float) -> void: lab.set_key(key, {"n": int(roundf(v))}), 0.0, float(int(c["value"])), COUNT_SEC)
	_tween.tween_callback(func() -> void: _animating = false)


func _fill_star(i: int) -> void:
	_set_star(i, true)
	var tw: Tween = UiMotion.pop_in(_stars[i], _reduce)
	if tw != null:
		_pops.append(tw)
	if _audio != null:
		_audio.play_sfx(STAR_SFX)


# ------------------------------------------------------------------ 단추

func _on_action(action: StringName) -> void:
	if _services == null or _services.game == null:
		return
	var game: GameManager = _services.game
	match action:
		&"retry":
			_close_and_dismiss(true)
		&"to_island":
			_after_request(game.leave_stage(Route.Kind.HUB))
		&"new_world":
			_after_request(game.leave_stage(Route.Kind.WORLD_MAP))
		&"next", &"mission_end":
			_after_request(game.next_stage())


## 다시 하기(reset = true — 처음 자리로, 프로그램 그대로) · Esc(reset = false): 모달 닫기 → RESULT → PUZZLE(T9)
func _close_and_dismiss(reset: bool) -> void:
	var controller: ExecutionController = null
	if _services != null and _services.stage_manager != null and _services.stage_manager.get_session() != null:
		controller = _services.stage_manager.get_session().get_controller()
	if _ui != null:
		_ui.close_modal(&"reward")
	if _services != null and _services.game != null:
		_services.game.dismiss_result()
	if reset and controller != null:
		controller.reset()


## 흐름 요청이 받아들여지면 모달을 닫는다(전환이 화면을 바꾼다). 거부되면 그대로(다시 누를 수 있다)
func _after_request(r: Result) -> void:
	if r.ok and _ui != null:
		_ui.close_modal(&"reward")


func _icon(path: String, px: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(path) as Texture2D
	t.custom_minimum_size = Vector2(px, px)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _now() -> float:
	return float(Time.get_ticks_msec()) / 1000.0
