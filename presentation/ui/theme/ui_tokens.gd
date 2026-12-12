class_name UiTokens
extends RefCounted
## UI 디자인 토큰의 단일 정본 코드(UI_UX_SPEC §7.1·§7.4·§7.5·§7.7 값 그대로 — 화면 코드는 색·크기 숫자를 직접 쓰지 않는다, §7.8).
## Phase 1에 쓰는 것 + P3 퍼즐 화면(P3-V — 경고·별빛·프로그램 바탕·퍼즐 배치 §4.2·모션 §7.7)을 옮겼다(블록 색 §7.2는 BlockStyles(P3-F)·고대비는 P4).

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
const BORDER_SOFT := Color(0.1176, 0.1647, 0.2314, 0.12)  # 흰 패널 2 px ink 12%
const SIDE_FACTOR: float = 0.75                         # 옆면(lip) = 바탕 × 0.75(§7.5)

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
