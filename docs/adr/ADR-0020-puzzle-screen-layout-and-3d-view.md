# ADR-0020: 퍼즐 화면 레이아웃과 3D 뷰 배치 — 3D는 자기 사각형의 SubViewport에, UI 배율은 자동, 블록은 끌기와 탭 둘 다

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-28 (개정: 2026-11-28 수정 라운드 1 — 결정 3 수동 배율 하한 1.0, 끝의 "개정" 참조)
- **작성**: B4 UI/UX 디자이너
- **근거 자료**: 원문 §9.2·§2.3·§10, BRIEF D-016·D-017·D-018, `docs/game-design/UI_UX_SPEC.md` §0(S-1·S-2 실측)·§4·§5, `ARCHITECTURE.md` §7.1·§7.2·§15(U-AR-02), `CODING_ENGINE.md` §1.2·§6, `GAME_DESIGN.md` §4.2.2

## 맥락

- 원문 §9.2는 퍼즐 화면을 "상단 월드명·미션/보상, 왼쪽 3D 게임 뷰, 오른쪽 블록·프로그램 영역, 하단 Run/Step/Stop/Reset/Hint"로 권장하고, 「3D 플레이 영역과 코딩 영역이 서로 가려지지 않도록 한다」(REQ-UI-021, Must), 「PC 해상도와 화면 비율에 맞춰 유연하게」(REQ-UI-020)를 요구한다.
- 아키텍트는 3D 배치 방식(① `SubViewportContainer` 안 3D ② 전체 화면 3D + 카메라 오프셋)을 미결정 U-AR-02로 넘겼다.
- D-017(`canvas_items` + `expand`, 기준 1920×1080)만으로는 1280×720 창에서 캔버스 배율이 0.667이 되어 64 px 버튼이 **물리 43 px**가 된다(S-1 실측). D-016은 "큰 터치 타깃 64 px"를 요구한다.
- 실측(S-2): `SubViewportContainer(stretch=true)`는 SubViewport를 **논리 크기**로 만든다 — 작은 창에서는 필요 이상으로 크게 그리고, 큰 화면·UI 배율에서는 작게 그려 확대(흐림)된다.
- 원문 §10 저사양 목표(30 FPS 이상)와 Compatibility 렌더러(자동 배칭 없음, TECH_SPIKE §4.4).
- 원문 §2.3 방식 A는 「블록을 드래그하거나 선택해서 연결」(REQ-BLOCK-002), 8~9세는 드래그가 서툴다(PRD 페르소나 A, 가정 A-2).

## 결정

1. **배치**: `TopBar`(위) · `BoardView`(왼쪽 3D) · `ProgramArea`(가운데) · `Palette`(오른쪽 끝) · `ControlBar`(아래 전체 폭). 원문 §9.2의 바깥 구조는 그대로이고, 오른쪽 영역 안에서 블록 팔레트와 프로그램 영역을 위아래가 아니라 **나란히** 둔다(프로그램이 아래로 길어지므로 — 1920×1080에서 보이는 줄 10 vs 7).
2. **수치**(논리 px): Regular(논리 ≥ 1760×900) — TopBar 88, ControlBar 112, 여백·간격 16, Program `clamp(0.30W, 576, 720)`, Palette `clamp(0.1417W, 272, 320)`, 나머지 = 3D. 1920×1080: BoardView `(16,104) 1008×848`, Program `(1040,104) 576×848`, Palette `(1632,104) 272×848`. Compact(그 밖) — TopBar 72, ControlBar 88, 여백 12, Program `clamp(0.33W, 424, 576)`, Palette `clamp(0.156W, 200, 272)`. 1280×720(자동 배율): BoardView `(12,84) 608×536`, Program `(632,84) 424×536`, Palette `(1068,84) 200×536`.
3. **UI 배율 자동**: 루트 `Window.content_scale_factor = clamp(1 / min(창W/1920, 창H/1080), 1.0, 1.5)`가 기본(설정 "자동", `display.ui_scale_auto = true`). 수동은 **1.0·1.25·1.5**(DATA_MODEL §12.4 `display.ui_scale` 1.0~1.5 — **하한 1.0, D-036**)이고 **자동 배율 이상만 적용**한다: 실제 배율 = `max(자동 배율, 수동 값)`(ARCHITECTURE §3.1 UIManager). 1.0보다 작은 배율은 어떤 설정으로도 만들 수 없다. 결과적으로 1080p보다 작은 창에서는 논리 px = 물리 px(64 px 버튼이 실제 64 px), 레이아웃은 논리 1280×720 이상에서 반응형(최대 배율 1.5에서도 논리 화면은 수학적으로 ≥ 1280×720).
4. **3D 뷰 = 방식 A(SubViewport)**: `CodingEditorScreen`의 `BoardFrame` 안에 `SubViewport(own_world_3d=true)`를 두고 `TextureRect`(expand 무시, 확대 표시)로 그린다. **`SubViewportContainer`의 stretch는 쓰지 않고** `SubViewport.size = 사각형 논리 크기 × 캔버스 최종 배율 × render_scale`을 직접 계산(창 크기·UI 배율·품질 변경 시, 100 ms 디바운스). PuzzleStage는 SceneManager가 화면의 `get_3d_host()` 자리에 인스턴스한다(퍼즐 중 루트 `ContentRoot`는 빔). 메뉴 배경·월드맵·허브(탐험)는 옆 패널이 없으므로 루트 뷰포트 전체 화면 그대로.
5. **3D 위 UI**: 실패 패널(실패 칸 반대쪽 가장자리에 붙음)·경고 말풍선·힌트 카드·성공 배너·카메라 버튼은 `BoardFrame` 안의 `BoardOverlay`에만 둔다(코딩 영역을 가리지 않음). 3D 좌표 → 화면 위치는 `camera.unproject_position()` 결과를 SubViewport 크기와 사각형 크기의 비로 변환.
6. **블록 편집 입력**: 드래그 앤 드롭과 탭(클릭) 추가를 **같은 편집 연산**(ProgramModel Insert·Move…)으로 둘 다 1급 지원. 탭 추가는 레일 위 "삽입 커서"에 넣는다. 드롭 판정은 넉넉하게(세로 48 px, 영역 밖 96 px까지, 히스테리시스 12 px — UI_UX_SPEC §5.3), 놓을 곳이 없으면 블록은 원래 자리로 돌아간다(떠 있는 블록 없음, CE K-14). Godot 기본 Control 끌어 놓기(`_get_drag_data`/`_drop_data`) 대신 **편집기 전용 끌기 컨트롤러**를 쓰고, 유효한 자리는 끌기 시작 때 `ProgramModel.drop_targets()`(CODING_ENGINE §3.4)로 한 번 받아 그중 가장 가까운 것을 순수 함수 `DropResolver`가 고른다. 삽입 커서 규칙은 CODING_ENGINE ED-CUR1~5.

## 근거

- **비가림을 구조로 보장**: 3D는 BoardFrame 사각형 밖에 그려질 수 없다 → REQ-UI-021 검사가 "Control 사각형 교집합 = ∅"로 단순해진다(UI_UX_SPEC UX-A08).
- **저사양**: 1920×1080에서 3D가 그리는 픽셀이 0.85 MP(방식 B는 2.07 MP를 그리고 45%를 덮음) — 약 2.4배 차이(계산값). `render_scale`로 3D만 낮은 해상도로 그리고 UI 글자는 선명하게 둘 수 있다.
- **선명도**: S-2 실측으로 컨테이너 stretch의 함정을 확인했고, 직접 크기 계산으로 모든 창·배율에서 물리 해상도로 그린다.
- **아이에게**: 3D가 둥근 액자 안 "게임 창"처럼 분리되어 어디를 볼지 분명하다. 자동 UI 배율로 작은 노트북 화면에서도 버튼·글자가 실제로 크다.
- **입력**: 탭 추가만으로도 모든 스테이지를 풀 수 있어 드래그가 서툰 아이·터치패드 사용자를 막지 않는다(REQ-BLOCK-002 (a)(b) 같은 결과).

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| B. 전체 화면 3D + 비대칭 투영(`frustum_offset`)·`h_offset`, 코딩 패널을 위에 덮기 | 3D가 패널 밑까지 그려져 저사양에서 픽셀 비용 약 2.4배, 비가림이 카메라 수학에 의존(비율·배율마다 재계산), 패널 투명도에 따라 3D가 비침. 장점(추가 렌더 타깃 없음)은 A의 비용(색+깊이 약 7 MB, 추정)보다 작다고 판단 — Phase 3 측정으로 재확인 |
| A'. `SubViewportContainer(stretch=true)` 그대로 | 논리 크기로 그려 작은 창에서 낭비·큰 화면에서 흐림(S-2 실측) |
| A''. SubViewport가 루트 World3D를 공유하고 카메라만 옮김 | 퍼즐 환경(WorldEnvironment·조명)이 메뉴·허브와 섞이고, 루트 뷰포트의 3D 렌더를 따로 꺼야 해서 실수 여지가 크다. 허브는 퍼즐 진입 때 어차피 해제된다(ARCHITECTURE §6.2) |
| 원문 그림 그대로 팔레트를 위·프로그램을 아래로 | 프로그램 영역 높이가 줄어(1080p 7줄) 스크롤이 잦다. REQ-UI-018은 Should이고 사유 기록으로 충족 |
| UI 배율을 Theme 글자·여백 크기로만 구현 | 모든 위젯이 배율을 따로 계산해야 하고 3D 오버레이·스크린샷 좌표가 어긋나기 쉽다. `content_scale_factor` 하나로 일관 |
| 드래그 전용(탭 추가 없음) | 원문 「드래그하거나 선택해서」의 절반 누락, 8~9세 접근성 저하 |
| Godot 기본 Control DnD | 드롭 대상이 마우스 아래 Control로 정해져 "넉넉한 판정"·틈 미리 보기·히스테리시스를 넣기 어렵다 |

## 결과

**좋은 점**
- 비가림·해상도 대응을 자동 검사로 판정할 수 있다(UX-A03·A08·A10).
- 3D 품질 손잡이(`render_scale`)가 생긴다.
- 화면 구조가 BoardFrame 안만 바뀌므로 B로 되돌리는 비용이 작다.

**나쁜 점·위험**
- 렌더 타깃 1개 추가(VRAM·프레임 비용 — 미측정).
- SceneManager의 "퍼즐 씬 = ContentRoot 자식" 가정이 바뀐다 → ARCHITECTURE v0.3 §7.1·§7.2에 반영됨(D-037).
- `own_world_3d=true`에서 조명·그림자·안개가 기대대로인지 Compatibility에서 확인 필요.
- 레이아웃 모드가 둘(Regular/Compact)이라 화면 검사 조합이 늘어난다.

**후속 작업**
1. Phase 3 첫 주 스파이크: A/B 프레임 시간·VRAM 비교(PERFORMANCE_PLAN), `own_world_3d` 조명 확인, 방향 화살표 `no_depth_test` 동작 확인. **A가 저사양 기준 기기(또는 합의 환경, PRD Q-01)에서 B보다 프레임 시간 10% 이상 나쁘면 이 ADR을 다시 연다.**
2. ~~A2: ARCHITECTURE §7.1·§7.2·§15 U-AR-02 갱신(BP-UX-4), UIManager 책임에 UI 배율 자동·레이아웃 모드 통지 추가~~ → **반영됨**: ARCHITECTURE v0.3 §3.1(UIManager 자동 배율·`layout_mode_changed`), §6.2·§7.1·§7.2(퍼즐 3D = CodingEditorScreen BoardViewport), §15 U-AR-02 해결(BRIEF D-036·D-037).
3. ~~A2: DATA_MODEL Settings `display.ui_scale_auto`(DM-UX-01)~~ → **반영됨**: DATA_MODEL v0.3 §12.4(`ui_scale_auto` 기본 true, `ui_scale` 1.0~1.5, 실제 = max(자동, 수동)).
4. B5: 자동 검사 UX-A01~A11과 해상도 목록을 TEST_PLAN에 등록(TEST_PLAN이 UX-A 인용 — 테스트 ID 확정은 B5).
5. Phase 1: headless에서 창 크기를 지정해 배치 검사를 돌릴 수 있는지 확인(U-UX-12).

## 관련 REQ · 문서

REQ-UI-004·018·019·020·021·901·902·905(D-036 UI 배율 자동)·906(D-037 퍼즐 3D = SubViewport), REQ-BLOCK-002·003·040, REQ-MODE-902, REQ-CHAR-014, REQ-PERF-001·011, REQ-TEST-026, REQ-PROC-123·144 · `docs/game-design/UI_UX_SPEC.md` §4·§5·§11, `docs/game-design/wireframes/WF-06_coding_editor.md`, `docs/architecture/ARCHITECTURE.md` §7, ADR-0001(Compatibility 렌더러), ADR-0004(시뮬레이션 우선 — BoardPresenter는 배치 방식과 무관)

## 개정

| 날짜 | 내용 |
|---|---|
| 2026-11-28 | 수정 라운드 1(R1-003): 결정 3의 수동 UI 배율 선택지에서 1.0 미만 값을 없앴다 — BRIEF D-036 "UI 배율 하한 1.0", DATA_MODEL v0.3 §12.4(`display.ui_scale` 1.0~1.5, 선택지 1.0·1.25·1.5 + 자동, 실제 = `max(자동, 수동)`)과 맞춤. 후속 작업 2·3은 ARCHITECTURE·DATA_MODEL v0.3에 반영되어 완료 표시. 관련 REQ에 REQ-UI-905·906(D-036·D-037) 추가 |
