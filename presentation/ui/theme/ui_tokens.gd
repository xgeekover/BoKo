class_name UiTokens
extends RefCounted
## UI 디자인 토큰의 단일 정본 코드(UI_UX_SPEC §7.1·§7.4·§7.5·§7.7 값 그대로 — 화면 코드는 색·크기 숫자를 직접 쓰지 않는다, §7.8).
## Phase 1에 쓰는 것만 옮겼다(블록 색 §7.2·고대비는 P3·P4).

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
const DISABLED_BG := Color("#DCE3EB")
const DIM := Color(0.1176, 0.1647, 0.2314, 0.5)        # #1E2A3B α 0.5 — 모달 배경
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

# --- 터치 타깃·버튼(UX-R05, WF-02·WF-10·WF-14)
const TARGET_MIN: int = 64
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
