class_name UiTokens
extends RefCounted
## UI 디자인 토큰의 단일 정본 코드(UI_UX_SPEC §7.1·§7.4·§7.5·§7.7 값 그대로 — 화면 코드는 색·크기 숫자를 직접 쓰지 않는다, §7.8).
## Phase 1에 쓰는 것 + P3 퍼즐 화면(P3-V — 경고·별빛·프로그램 바탕·퍼즐 배치 §4.2·모션 §7.7)을 옮겼다(블록 색 §7.2는 BlockStyles(P3-F)).
## (P6-AX) §7.1 고대비 토큰 값(HC_*) · `palette(high_contrast)`(토큰 이름 → 색 — ThemeFactory가 테마 색 묶음 `BokoPalette`로 건다).

# --- §7.1 색
const INK := Color("#1E2A3B")
const INK_SOFT := Color("#4A5A70")
const INK_DISABLED := Color("#5B6B80")
const PAPER := Color("#FFFFFF")
const PAPER_CREAM := Color("#FFF7E6")
const SKY_TOP := Color("#8FD3FF")
const SKY_BOTTOM := Color("#EAF7FF")
const BRAND_BLUE := Color("#1F6FE0")
const BRAND_YELLOW := Color("#FFC83D")
const GO_GREEN := Color("#3DDC84")
const OOPS_ORANGE := Color("#FFA24C")
const WARN_YELLOW := Color("#FFD43B")                   # 비종료 경고 배지(§7.3 — 실행이 계속되는 경고만)
const GLOW_STAR := Color("#FFE066")                     # 힌트 별빛 고리·현재 블록 레일 점
const PROGRAM_BG := Color("#EEF5FF")
const PROGRAM_GRID := Color("#D6E4F5")
const DISABLED_BG := Color("#DCE3EB")
const DIM := Color(0.1176, 0.1647, 0.2314, 0.5)        # #1E2A3B α 0.5 — 모달 배경
const VEIL := Color(1.0, 1.0, 1.0, 0.3)                 # 실행 중 편집 잠금 베일(§6.6 — 흰 30 %)
const BORDER_SOFT := Color("#C3D3E6")                   # 패널 · 칩의 옅은 테두리(그림 다듬기 — 전에는 ink 12 %: 하늘 · 흰 바탕에서 안 보였다)
const SIDE_FACTOR: float = 0.75                         # 옆면(lip) = 바탕 × 0.75(§7.5)
# (그림 다듬기 — D-193) 면을 나누는 색: 흰 단추가 흰 카드 위에서 아래 줄만 보이던 것 → 카드 = 따뜻한 종이 · 단추 = 흰 바탕에 푸른 테두리
const PAPER_WARM := Color("#FFFCF3")                    # 화면 카드 바탕(흰색보다 따뜻하고 크림보다 밝다) — ink 14.1
const PAPER_SKY := Color("#F1F8FF")                     # 카드 안의 조용한 칸(목록 줄 · 미리 보기 상자) — ink 13.5
const LINE := Color("#A9BFD9")                          # 흰 단추의 테두리 · 옆면
const LINE_WARM := Color("#EBD3A0")                     # 크림 카드(모달 · 말풍선)의 테두리 · 옆면
const LINE_GREEN := Color("#1E9E5A")                    # 초록 단추의 테두리 · 옆면(× 0.75보다 맑게)
const LINE_YELLOW := Color("#DB9712")                   # 노란 단추의 테두리 · 옆면(× 0.75는 흙빛이었다)
const HOVER_BG := Color("#E9F4FF")                      # 흰 단추 — 마우스 올림
const HOVER_LINE := Color("#6CA5EE")
const PRESS_BG := Color("#D5E8FD")                      # 흰 단추 — 누름
const SUNNY_BG := Color("#FFF3CC")                      # 지금 할 것의 바탕(노란 테두리와 함께) — ink 13.1
const LOCKED_BG := Color("#E9EEF4")                     # 잠긴 타일(못 누르는 단추보다 옅게 — 눌러서 까닭을 볼 수 있다) — ink.soft 6.0
const BAR_BG := Color("#CFE5FA")                        # 퍼즐 제어 바 바탕 띠(글은 단추 · 칩 안에만)
const DISABLED_LINE := Color("#C4CFDB")                 # 못 누르는 단추 — 옆면 없이 눌린 채
const GO_GREEN_OFF := Color("#CDE9DA")                  # 못 누르는 초록 단추(무슨 단추인지는 보이게) — ink.disabled 4.2
const LINE_GREEN_OFF := Color("#A9D2BC")
const SHADOW := Color(0.1176, 0.1647, 0.2314, 0.14)     # 떠 있는 카드 그림자
const SHADOW_DEEP := Color(0.1176, 0.1647, 0.2314, 0.24)  # 모달 · 토스트 그림자
const DANGER := Color("#E5484D")                        # 보호자 공간 위험 단추만(아이 화면에는 쓰지 않음 — §7.1)

# --- §7.1 고대비 토큰 값(v0.4.17 — P6, Queen D-111 Q-PB-11 · N-S-11: 단계 0 계산값, 사람 눈 확인은 UX-H13 대기). `accessibility.high_contrast`가 켜지면
#     UI 테마(2D)가 위 값 대신 이 값을 쓴다 — 3D 장면·퍼즐 안개는 바꾸지 않는다. 이름 = HC_ + 토큰 이름(UX-A05가 `hc.ink` → HC_INK로 읽는다)
const HC_INK := Color("#000000")                        # ink · ink.soft 같은 검정 — 흰 바탕 21.0
const HC_INK_SOFT := Color("#000000")
const HC_INK_DISABLED := Color("#595959")               # + 🔒 — 흰 바탕 7.0
const HC_PAPER := Color("#FFFFFF")
const HC_PAPER_CREAM := Color("#FFFFFF")                # 크림 없음
const HC_PROGRAM_BG := Color("#FFFFFF")
const HC_PROGRAM_GRID := Color("#595959")               # 점 격자
const HC_SKY_TOP := Color("#FFFFFF")                    # 메뉴 하늘 그라데이션 끔
const HC_SKY_BOTTOM := Color("#FFFFFF")
const HC_BRAND_BLUE := Color("#0A3D8F")                 # 흰 글자 10.11
const HC_BRAND_YELLOW := Color("#FFD43B")               # + 3 px 검정 테두리 — 검정 글자 14.73
const HC_WARN_YELLOW := Color("#FFD43B")
const HC_GO_GREEN := Color("#3DDC84")                   # 그대로 + 3 px 검정 테두리 — 검정 글자 11.77
const HC_OOPS_ORANGE := Color("#FFA24C")                # 채움 — 검정 글자 10.52
const HC_OOPS_LINE := Color("#B34700")                  # 윤곽선(흰 바탕 위 선이 보이게 — 5.5)
const HC_DANGER := Color("#9E1B1B")                     # 흰 글자 8.0
const HC_DISABLED_BG := Color("#E6E6E6")                # + 🔒 — 검정 글자 16.83
const HC_DIM := Color(0.0, 0.0, 0.0, 0.75)              # 단색(흐림 효과 없음)
const HC_GLOW_STAR := Color("#FFE066")                  # + 3 px 검정 테두리 — 검정 글자 16.11
const HC_PAPER_WARM := Color("#FFFFFF")                 # 따뜻한 종이 · 하늘 종이 없음
const HC_PAPER_SKY := Color("#FFFFFF")
const HC_LINE := Color("#000000")
const HC_BORDER: int = 3                                # 모든 컨트롤 3 px #000000 테두리(§7.5 테두리 줄)
const HC_FOCUS_OUTER: int = 4                           # 포커스 링 바깥 4 px #000000
## 테마 색 묶음 타입 이름(ThemeFactory가 거는 이름 → 색 — 직접 그리는 화면 코드는 `get_theme_color(&"ink", UiTokens.PALETTE_TYPE)`로 읽으면 고대비를 따라간다)
const PALETTE_TYPE: StringName = &"BokoPalette"

# --- §7.4 크기 단계(논리 px, text_size normal)
const FONT_DISPLAY: int = 56
const FONT_H1: int = 40
const FONT_H2: int = 32
const FONT_H3: int = 28
const FONT_BUTTON: int = 26
const FONT_BODY: int = 24
const FONT_CAPTION: int = 22

# --- §7.5 간격·모서리·옆면
const GAP_S: int = 8
const GAP_M: int = 16
const GAP_L: int = 24
const GAP_XL: int = 48
const RADIUS_M: int = 14
const RADIUS_L: int = 24
const LIP: int = 6
const BORDER: int = 2

const RADIUS_S: int = 8
const RADIUS_BUTTON: int = 18          # 단추(블록 14보다 둥글게 — 누르는 것이 한눈에 다르다)
const LIP_PRESSED: int = 2             # 누르면 옆면이 6 → 2, 윗면은 4 내려앉는다(§7.5)
const RADIUS_PILL: int = 999
const TEXT_LARGE_SCALE: float = 1.2    # accessibility.text_size = large(§7.4 — ×1.2 후 2 px 단위 반올림)
const AUTOFIT_MIN_RATIO: float = 0.85  # 버튼·칩 1줄 글자 자동 맞춤 하한(§9.1 — 100 % → 85 %, 2 px씩)

# --- 터치 타깃·버튼(UX-R05, WF-02·WF-10·WF-14)
const TARGET_MIN: int = 64
## (Core 0.2.2 — RB-06 · UI_UX_SPEC §5.6 "긴 프로그램 넘김") 프로그램 영역 넘김 막대 두께(엔진 기본 8 → 24): 넘김 막대는 누를 것이 아니다(UX-A01 —
## ScrollContainer는 판정 밖, §8 표) — 주된 넘김 수단은 고른 칩·넣은 블록 자동 넘김 + 휠(Shift+휠 = 가로)이고 막대는 보조. 24 = 보조 대상 48의 절반
## (Compact 프로그램 영역 400 폭의 6 % — 블록 자리를 덜 먹음) · 손잡이 최소 길이 = 보조 대상 48
const PROGRAM_SCROLLBAR: int = 24
const PROGRAM_SCROLL_GRABBER_MIN: int = 48
const MENU_BUTTON_W: int = 544
const MENU_PRIMARY_H: int = 104
const MENU_BUTTON_H: int = 80
const DIALOG_BUTTON_W: int = 280
const DIALOG_BUTTON_H: int = 88
const PAUSE_BUTTON_W: int = 560
const PAUSE_PRIMARY_H: int = 96

# --- §7.7 모션(초)
const PANEL_OPEN_SEC: float = 0.2
const PANEL_CLOSE_SEC: float = 0.15
const WIPE_SEC: float = 0.3            # 화면 전환 구름 와이프 300 ms(UI_UX_SPEC §2.2) — P1은 페이드로 대신(N-E10)
const TILE_FLIP_SEC: float = 0.8
const TOAST_SEC: float = 2.5           # §2.3-4 토스트 2.5 s
const TOAST_LONG_SEC: float = 10.0     # 저장 실패 토스트(보호자용) 10 s — WF-14 §2
const PRESS_SEC: float = 0.1           # 누름·끼움 80~120 ms
const POP_SEC: float = 0.3             # 튀어 오름(배너·별·카드) — out_back
const POP_REDUCED_SEC: float = 0.15    # 움직임 줄이기: 페이드 150 ms
const PANEL_REDUCED_SEC: float = 0.12  # 움직임 줄이기: 패널 페이드 120 ms
const SHAKE_SEC: float = 0.3           # 흔들림 3회 × 6 px, 300 ms(§6.7·§7.7)
const SHAKE_PX: float = 6.0
const SHAKE_TIMES: int = 3
const BLINK_TIMES: int = 2             # 움직임 줄이기: 흔들림 대신 테두리 깜빡 2회
const PULSE_PERIOD_SEC: float = 1.2    # 숨쉬기·맥박 주기, 진폭 ≤ 4 %
const PULSE_AMPLITUDE: float = 0.04
const WARNING_SEC: float = 1.2         # 경고 말풍선(§6.9 — 배속에 맞춰 1.2 s)
const BANNER_SEC: float = 1.2          # 성공 배너 → 보상 화면까지(§6.11)
const CONFETTI_SEC: float = 2.5        # 색종이·반짝이 ≤ 2.5 s

# --- §4.2 퍼즐 화면(Coding Editor) 배치 — Regular / Compact(논리 px)
const PUZZLE_REGULAR_MIN := Vector2(1760.0, 900.0)   # 논리 너비 ≥ 1760 그리고 높이 ≥ 900 → Regular


## (P6-AX) 색 토큰 묶음 — 토큰 이름(§7.1 이름의 `.`→`_`) → 색. high_contrast면 §7.1 고대비 값, 아니면 보통 값. ThemeFactory가 테마 색 묶음
## (PALETTE_TYPE)으로 건다 — 직접 그리는 화면은 `get_theme_color(이름, UiTokens.PALETTE_TYPE)`로 읽는다(테마가 바뀌면 NOTIFICATION_THEME_CHANGED).
## oops_line = 실패 윤곽선(보통 = oops.orange 그대로, 고대비 = #B34700) · border = 컨트롤 테두리 색(보통 = 옅은 하늘 회색, 고대비 = 검정) ·
## line · line_warm · line_green · line_yellow = 흰 · 크림 · 초록 · 노란 단추와 카드의 테두리 · 옆면(고대비 = 모두 검정).
static func palette(high_contrast: bool) -> Dictionary:
	if high_contrast:
		return {
			&"ink": HC_INK, &"ink_soft": HC_INK_SOFT, &"ink_disabled": HC_INK_DISABLED, &"paper": HC_PAPER, &"paper_cream": HC_PAPER_CREAM,
			&"program_bg": HC_PROGRAM_BG, &"program_grid": HC_PROGRAM_GRID, &"sky_top": HC_SKY_TOP, &"sky_bottom": HC_SKY_BOTTOM,
			&"brand_blue": HC_BRAND_BLUE, &"brand_yellow": HC_BRAND_YELLOW, &"go_green": HC_GO_GREEN, &"oops_orange": HC_OOPS_ORANGE,
			&"oops_line": HC_OOPS_LINE, &"warn_yellow": HC_WARN_YELLOW, &"danger": HC_DANGER, &"disabled_bg": HC_DISABLED_BG, &"dim": HC_DIM,
			&"glow_star": HC_GLOW_STAR, &"border": HC_INK, &"paper_warm": HC_PAPER_WARM, &"paper_sky": HC_PAPER_SKY, &"line": HC_LINE, &"sunny": HC_PAPER,
			&"line_warm": HC_LINE, &"line_green": HC_LINE, &"line_yellow": HC_LINE,
		}
	return {
		&"ink": INK, &"ink_soft": INK_SOFT, &"ink_disabled": INK_DISABLED, &"paper": PAPER, &"paper_cream": PAPER_CREAM,
		&"program_bg": PROGRAM_BG, &"program_grid": PROGRAM_GRID, &"sky_top": SKY_TOP, &"sky_bottom": SKY_BOTTOM,
		&"brand_blue": BRAND_BLUE, &"brand_yellow": BRAND_YELLOW, &"go_green": GO_GREEN, &"oops_orange": OOPS_ORANGE,
		&"oops_line": OOPS_ORANGE, &"warn_yellow": WARN_YELLOW, &"danger": DANGER, &"disabled_bg": DISABLED_BG, &"dim": DIM,
		&"glow_star": GLOW_STAR, &"border": BORDER_SOFT, &"paper_warm": PAPER_WARM, &"paper_sky": PAPER_SKY, &"line": LINE, &"sunny": SUNNY_BG,
		&"line_warm": LINE_WARM, &"line_green": LINE_GREEN, &"line_yellow": LINE_YELLOW,
	}
