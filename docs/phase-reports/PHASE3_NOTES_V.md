# Phase 3 메모 — P3-V 퍼즐 화면·실행 시각화 (단계 3) (작업자 메모, 정본 아님)

> 지시: Queen → P3-V(2026-12-07). 읽은 것: `PHASE3_STEP3_BRIEF.md` 전부 · `PHASE3_STEP2_BRIEF.md` §1~§4 · `PHASE3_PLAN.md`(작업 분해 단계 3 P3-V 행 · 부록 A P3-V ·
> 부록 C C-2·C-8·C-9·C-11) · `PHASE3_NOTES_{C,E,D,S}.md` · 정본 UI_UX_SPEC §1.2~§1.5·§4·§5.13·§6·§7·§8·§9·§11.2, WF-06·WF-08·WF-10, CODING_ENGINE §6.5·§9·§10,
> ARCHITECTURE §7.2, ADR-0026, TEST_PLAN §2.2 X10·§5.7, PERFORMANCE_PLAN §9.
> 기준 커밋 `bb3435e` → 작업 중 main 빨리 감기 2번: `1156d28`(단축키 액션 program_* — Queen) · `ee88a57`(coding.json 한 줄 — Queen, UX-A07이 찾음) →
> 끝 무렵 main(`5e555a8` — P3-F 병합)을 합침(`426c6f2`, 겹치는 파일 없음 — 실제 BlockEditor 위에서 다시 잼) → P3-F 머리줄 수정 main(`868dfdd`)을 다시 합침(`0abc3ae`).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `bb3435e`. 화면 잠김 `CGSSessionScreenIsLocked=Yes`(작업 내내) — 그래도 창이 그려졌다(§8) |
| A. 테마·토큰·글자 크기 | 완료 | UiTokens(경고·별빛·프로그램 바탕·모션·퍼즐 배치) · ThemeFactory 변형 · ThemeOptions(large) · UIManager 글자 크기 교체 |
| B. 공용 도우미 | 완료 | AutoFit(§9.1 85 %) · UiMotion(§7.7 움직임 줄이기) |
| C. 화면 | 완료 | CodingEditorScreen(§4.2 식) · TopBar · ControlBar(§6.1 표) · BoardOverlay + FailurePanel·HintCard·OverlayMarks |
| D. 아이콘·문장 | 완료 | 자체 제작 SVG 52개(`assets/ui/icons/ui/`, svg/scale 2.0) · `localization/{ko,en}/puzzle.json` 65키 |
| E. 시험 4 ID + ID 없는 확인 | 완료 | UX-A07·A08·A10(headless) · UX-A03(창). UX-A10은 이 가지에서 Compact 가운데 칸 깊이 3줄만 실패(Queen D-060 — §4 N-V09) |
| F. Queen 결정 반영 | 완료 | 키 소유(puzzle.json) · 단축키 액션 · coding.json 한 줄 · D-059(xx Compact 제어 바 보고 줄 + 실패 패널 넘김) · D-060(UX-A10) |
| G. 변이 · CI · 커밋 | 완료 | 변이 11개 모두 잡힘(§6) · CI는 §7-1 |
| H. main(P3-F) 합치고 다시 잼 | 완료 | 편집기 실제 API로 잇기(N-V23) · UX-A07 편집기 안내 줄 범주(N-V05) · UX-A03은 P3-F 머리줄 제목 잘림만 실패(N-V24) → P3-F 수정 `868dfdd` 합친 뒤(`0abc3ae`) UX-A03 창 통과 · 증거 그림을 실제 편집기 칸이 보이는 것으로 다시 찍음 |

## 2. 만든 것 · 바꾼 것

| 파일 | 무엇 |
|---|---|
| `presentation/editor/coding_editor_screen.gd` | 화면 루트. `compute_layout(view)` = §4.2 표의 식 그대로(Regular/Compact 경계 1760×900, P·L clamp, V·h), 자식 배치, `layout_problems()`. `setup`(세션 → 제목·목표·힌트·박자·편집기 bind) · `bind_ui`(맨 위일 때만 단축키, 모달 아래 SV-2 suspended) · `handle_back`(힌트 카드 닫기 → 일시정지) · `bind_controller(controller, debugger)`(상태 → 제어 바 · node_entered 세대 대조 → highlight · trace → 발자국·횟수·경고 · run_concluded → 실패 패널/성공 배너 · exploration → 둘러보기 배너) · 의도 → `prepare` → run/step/restart/stop/reset/instant · 속도 저장 · 투영(`_project_cell` — unproject → BoardFrame 비율) |
| `presentation/editor/control_bar.gd` (새) | ControlBar: 상태 표 `model_for(ui_state, program_empty, ending_success)`(순수 — §6.1 9행) · `ui_state_of(State, stepping_busy)` · 실행(RunButton)·한 단계·멈춤·처음 자리로·속도·힌트(ControlBarButton) + 상태 칩 2줄 + "살펴볼 것" 칩 · 단축키(Shortcut(InputEventAction program_*)) · 좁아짐 단계(N-V02) · 흔들림·맥박 |
| `presentation/editor/top_bar.gd` (새) | TopBar: ≡ · 제목 블록(두 줄 직접 배치 — N-V08) · 목표 칩(+n) · 📜 미션 · 📖 배움 노트(Compact `guide.short`) |
| `presentation/editor/board_frame.gd` | (P3-C 파일, 이 단계 V 소유) `request_redraw()` — 움직임 줄이기 편집 중 크기·3D 씬·카메라가 바뀌면 ONCE 다시(N-V16) |
| `presentation/hud/board_overlay.gd` | AR §7.2 5메서드 실구현 + 보조(N-V 목록 §4). 자리 규칙·`layout_problems()`·둥근 액자 그림 |
| `presentation/hud/{failure_panel,hint_card,overlay_marks}.gd` (새) | 실패 패널(§6.8 — 같은 실패 2·3회, 몸통 넘김) · 힌트 카드(§6.10) · 칸 표시(발자국 번호·실패 고리·힌트 별빛 — 2D 투영) |
| `presentation/ui/theme/{ui_tokens,theme_factory}.gd` · `theme_options.gd`(새) | 토큰 추가 · 변형 RunButton·ControlBarButton·IconButton·ChipButton·ChipPanel·BubblePanel·FailurePanel·WarningPanel·HintPanel·BannerPanel·ChipLabel·NumberLabel · `build(options)` |
| `presentation/ui/ui_manager.gd` | `apply_text_size()`·`theme_changed` — settings `accessibility.text_size`를 따라 테마 교체(§7.8) |
| `presentation/ui/widgets/{auto_fit,ui_motion}.gd` (새) | §9.1 맞춤(100 → 85 %, 2 px, 최소 22) · §7.7 움직임(움직임 줄이기 대체) |
| `assets/ui/icons/ui/*.svg` (새 52) | 제어 바·상단 바·오버레이·목표·보드 표시(`marker_<board_marker>`) — 48 격자·둥근 굵은 선·단색 + 포인트 1색, 참고 서비스 아이콘을 따라 그리지 않음. 생성 대본은 저장소 밖(`build/scratch/p3v/gen_icons.py`, git 무시). 대장 접두어 `assets/ui/icons/ui/`는 Queen이 미리 등록 |
| `localization/{ko,en}/puzzle.json` (새) | 65키: `core.ui.{run,continue,restart,step,stop,skip,reset,hint,speed.*,status.*,step.*,rhythm.*,event.*,pause,mission,guide(.short),goal.*,camera.*,fail.*,hint.*,success.header,banner.explore}` · `core.goal.<7종>.summary`. 일시정지 메뉴(P3-G)도 `core.ui.restart`·`core.ui.reset`을 이 파일에서 쓴다(Queen) |
| 시험 | `tests/integration/ui/test_puzzle_translation_keys.gd`(UX-A07 + 1) · `test_puzzle_layout.gd`(UX-A08 + 6, 공유 도우미) · `test_puzzle_board_fit.gd`(UX-A10) · `tests/ui/test_puzzle_layout_windowed.gd`(UX-A03) |
| 증거 | `docs/phase-reports/evidence/P3/p3v_puzzle_screen/` — 퍼즐 화면 Regular(논리 1920×1080, 물리 1656×932 축소 창 — N-V07)·Compact 1280×720 × 준비·실패 PNG 4장(각 ≤ 179 KB, UX-A03 창 시험이 `BOKO_UI_SHOTS_DIR`로 남김 — `0abc3ae` 트리, 실제 P3-F 편집기 칸 · 세션 팔레트는 P3-G 전이라 빈 편집기) |

### 실제 / 스텁 / 대역

| 시험 | 실물 | 대역·스텁 |
|---|---|---|
| UX-A07 | CoreDataLoader·JsonCatalogLoader(실제 `localization/`)·FailureCodes·ValidationCodes | 없음 |
| UX-A08 | 셸(App.boot·UIManager·테마 교체·글꼴·Core 카탈로그·xx)·CodingEditorScreen·BoardFrame·BoardOverlay·PuzzleStage·ExecutionDebugger.explain | TestServices · RecordingRig · BoardFixtures 견본 스테이지 · **BlockEditor = P3-F 스텁**(이 단계 병렬 — 칸 사각형만) |
| UX-A10 | 셸·화면·BoardFrame·PuzzleStage·BoardView·CameraController(실제 맞춤)·BoardSimulation | TestServices · RecordingRig · BoardFixtures 견본 7개 |
| UX-A03(창) | 실제 창 · 셸 전부 · 화면 표 전 화면 · 퍼즐 화면 | TestServices · RecordingRig · 견본 세션 |
| 실행 연결(bind_controller) | ExecutionController·ExecutionDebugger 신호 이름·API(P3-E 실제) | **세션의 컨트롤러는 P3-G**(`StageSession.get_controller()` — 이 worktree에서는 null) → 연결 경로는 계획 ID로 확인하지 않았다(P3-H 조립에서 끝까지) |

## 3. 변형 실행(TEST_PLAN §5.7 VR-1~5 — 파일 머리 `P3 변형 — 원형은 P4`)

| ID | 원형 입력 | 변형 입력 | 원형 재실행 Phase |
|---|---|---|---|
| UX-A03 | 화면 19종(UI_UX_SPEC §2.1) × 실제 스테이지 | 지금 UIManager 화면 표의 화면·상태(screen_tour.gd 표 그대로) + 견본 세션 퍼즐 8상태(준비·실행·한 단계·실패·같은 실패 3회·힌트·둘러보기·성공 — 화면 공개 API로 만듦) | P4 |
| UX-A08 | 실제 스테이지·실제 실행 흐름의 퍼즐 화면 상태 | 견본 스테이지(8×8 — 목표 2·구름·힌트 3) + 같은 8상태(공개 API) | P4 |
| UX-A10 | 모든 스테이지(W1 → P4, 전 월드 → P5) × 해상도 목록 | BoardFixtures 견본 7(8×8 iso_default 2·iso_low·top_down, 10×10·12×12·16×16 wide) × 해상도 17 | P4(W1) · P5(전 월드) |

(UX-A07은 변형 아님 — Core 카탈로그 전체가 원형 입력이다. 모듈 카탈로그(MT-130~137)는 P4.)

## 4. 정본과 다르게 한 곳 · 내가 정한 것 (N-V)

- **N-V01 Compact 제어 바 간격 12 → 16**: §4.4 Compact 수치는 버튼 사이 12인데 UX-R06 "퍼즐 하단 제어 바 ≥ 16"·UX-A02(P3-D `BAR_GAP_MIN`)가 16을 잰다. 규칙 쪽을 따랐다(상태 칩이 그만큼 좁아짐).
- **N-V02 제어 바 칸 너비 = 정본 너비 이상 + 글자 맞춤**: 버튼 칸 = max(정본 칸, 그 버튼이 보일 수 있는 모든 글(실행·계속·다시 실행 / 멈춤·건너뛰기 / 속도 3단) 중 85 %로 넣는 너비).
  남는 너비 = 상태 칩. 칩이 지금 글을 85 %로 못 넣으면 좁아짐 단계: 아이콘 R48·C40 → 32·안쪽 여백 12 → 6 → 지금 글 기준 칸 → 아이콘 24(UX-R07 아이콘 크기는 그때만 작아짐).
  그래도 모자라면 `is_layout_ok() = false`(시험 실패). ko·en은 모든 조합에서 단계 0~1로 들어간다.
- **N-V03 "살펴볼 것" 칩 = ⚠ + 개수**, 전체 문장 "살펴볼 것 n"은 툴팁(좁은 Compact·en에서 상태 칩이 남게). 누르면 묶인 경고를 보드 위 말풍선으로 하나씩 다시(§6.9의 "작은 목록 말풍선" 대신 — 간단화, 사람 확인 대기 후보).
- **N-V04 Compact 실행 버튼 176×64 → 200×80**: UX-R08(주 행동 높이 ≥ 80·너비 ≥ 200)을 P3-D UX-A01이 재는데 §4.4 Compact 실행은 176×64. 규칙을 따랐다(바 88 안 위아래 4, 다른 버튼은 64 가운데). 상태 칩도 실행 높이(한 단계 모드 두 줄이 들어가게).
- **N-V05 UX-A07 범주 표 = 시험 안 `RULES`**: §9.3 L-3의 `tools/development/text_limits.json`은 없다(도구 소유 밖) — §1.3을 키 접두로 옮긴 표를 시험에 두었다. 자리표시자 `{x}`는 2자로 센다. §1.3에 없는 범주의 해석: 디버거·편집기 거절·경고 = "실패 설명" 30/64 + 문장 규칙, 상태 칩·한 단계·사건·박자·배너 줄 = 30/64 + 문장 규칙, 목표 요약·메커닉 = 30/64, `core.dialog.*.body` = 40/90, 제품명·슬로건 = 길이 검사 없음(PS-T13). 범주 없는 새 접두 = 실패.
  P3-F 합친 뒤: 편집기 안 안내 줄 키(`core.ui.slot.*`·`core.ui.cursor.*`·`core.ui.block_count`·`core.ui.palette.limit_reached` — WF-06 §5의 글 그대로, 예 "블록 {used}/{max}")는 버튼 6/14가 아니라 한 줄 안내 30/64(Queen 수용 — §1.3 표 정본 반영 요청 §5-5).
- **N-V06 보상 미리보기 자리 = P4**: R 192 자리(별·코인)는 보상 값이 연결되는 P4에 넣는다 — 빈 자리를 잡아 두지 않는다(xx·en 긴 미션 줄이 그 자리를 쓴다). 📜 미션·📖 배움 노트 버튼은 그 화면(`mission_panel`·`learning_guide`)이 UIManager 화면 표에 생길 때까지 비활성(누르면 아무 일 없는 버튼을 두지 않음 — `bind_ui`가 `has_screen`으로 켠다).
- **N-V07 UX-A03 창 크기**: 모니터보다 큰 목표 창(이번: 1920×1080·1920×1200·2560×1080·3440×1440)은 같은 비율로 줄인 실제 창 + `UIManager.window_size_override = 목표`(배율·모드·논리 화면은 목표와 같다 — 잰 값은 논리 px). 어느 쪽이었는지 시험이 `UX_A03_WINDOWS` 줄로 남긴다. 증거 그림의 Regular 1920×1080도 그래서 물리 1656×932다.
- **N-V08 제목 블록**: 두 줄을 컨테이너 없이 직접 놓고(줄 높이 = 글꼴 높이 식), 블록 높이 = 상단 바 높이 전부. ① 제목·미션 각 1줄(85 %) ② 안 되면 미션 두 줄 ③ Compact는 미션 줄 말줄임(…) — WF-06 §3 Compact 그림이 그렇다(전문은 미션 패널, P4) — Regular는 실패. Regular에서 미션 줄이 정본 칸(760)보다 넓어야 하면 목표 칩 수를 줄여 그 너비를 준다(마지막 칩 "+n").
- **N-V09 UX-A10(Queen D-060)**: 정본 §4.7 "칸 ≥ 40 px"은 추정이었고 실측이 반박 → ① 꼭짓점(보드·맞춤 상자)은 모든 보드·해상도 판정 ② ≤ 8×8 iso_default·top_down = 가운데 칸 너비·깊이 Regular ≥ 40 · Compact ≥ 32 ③ iso_low ≤ 8×8 = 보고("iso_low 깊이 — P4 W1 스테이지 설계 때 재검토") ④ 10×10~16×16 = 보고("칸 크기 보고 — 12×12 콘텐츠는 P5 스테이지 설계 때 재검토"). **하한은 낮추지 않았다**(Queen — 카메라 다시 맞춤(P3-G)이 고칠 것, 판정은 병합 뒤 main). 이 가지의 실패 = 3줄: `w1_8x8@1280x720 가운데 36.2 × 31.0`, `hills_8x8@1280x720 35.1 × 29.9`, `hills_8x8@1280x800 37.3 × 31.8`(모두 Compact 깊이 < 32). 실측 표(가운데 너비 × 깊이 / 먼 줄 가장 짧은 변, 논리 px): 8×8 iso_default C 1280×720 = 36.2 × 31.0 / 25.7, R 1920×1080 = 57.2 × 49.1 / 40.6 · 8×8 top_down C ≥ 44.1 × 43.6 · 8×8 iso_low C 36.0 × 25.3, R 1760 50.3 × 35.3 · 12×12 wide C 26.0 × 23.0, R 1920 41.1 × 36.4 · 16×16 C 20.4 × 18.1. 원인(측정): `frame_board`가 맞춤 상자 가운데를 바라봐 상자가 화면의 약 79 %만 채운다(아래 꼭짓점이 6 % 여백에 닿고 위는 약 13 % 빔).
- **N-V10 실패 패널(Queen D-059 ②)**: 머리말·버튼 줄은 늘 보이고 가운데 문장 몸통만 세로로 넘긴다(ScrollContainer — 넘칠 때만 키보드 포커스, 새 실패마다 맨 위). 위 가장자리 = 카메라 단추 줄 아래(겹치지 않게), 위에 안 들어가면 아래, 패널이 아래 칩 자리를 덮으면 박자·보코 칩을 잠깐 숨김. 패널 높이는 정본 "≤ 200(R)/176(C)"보다 커질 수 있다(긴 문장·큰 글자 — 줄 수 있는 높이 = BoardFrame − 카메라 줄).
- **N-V11 단축키**: 제어 바 버튼의 `Shortcut(InputEventAction program_*)` — 비활성 버튼은 단축키도 안 받고(상태 표 그대로), 툴팁에 키가 붙는다. 화면이 UI 맨 위일 때만 건다(모달·일시정지 메뉴 아래에서는 뗌). 키 코드는 코드에 없다(ADR-0026 결정 1 — InputMap만).
- **N-V12 글자 크기 large(×1.2, 2 px 반올림)**: ThemeOptions(정본은 P4)의 text_scale만 당겨 구현 — UX-A03 글자 크기 축에 필요. 고대비는 P4(필드를 만들지 않음). UIManager가 `settings_changed(&"accessibility")`·주 화면 교체 때 테마를 바꾼다.
- **N-V13 한 단계 정보 문장**: 디버거는 "방금 일어난 일" 키를 주지 않는다 → 화면이 마지막 사건 종류로 `core.ui.event.<SimulationEvent.type>`(16종)을 고르고(움직임·돌기·목표 진행·자원보다 줍기·막힘 등을 먼저), 다음 박자 예고는 `core.ui.rhythm.next_appear|next_vanish`(StepInfo.next_tick_cloud).
- **N-V14 편집기(P3-F)와의 이음 — 계약 제안**: 화면은 BlockEditor 한 칸(ProgramArea ∪ Palette)을 잡고, 편집기가 이 이름들을 구현하면 쓴다(덕 타이핑): `apply_layout(mode: String, program_rect: Rect2, palette_rect: Rect2)`(편집기 좌표 — §4.2 P·L 열) · `show_validation(issues: Array[ValidationIssue])`(§6.7 첫 오류 말풍선). `bind`는 세션의 팔레트·한도가 있을 때만(P3-G 뒤). `block_editor.tscn`이 생기면 씬을, 없으면 BlockEditor 스크립트 노드를 만든다.
- **N-V15 둥근 액자**: BoardFrame(Panel)은 자식을 둥글게 자르지 못한다 → BoardOverlay가 네 모서리를 화면 바탕색(`sky.bottom`)으로 덮고 4 px 테두리(ink 12 %)를 그린다(§4.6 "둥근 액자 안 게임 창").
- **N-V16 BoardFrame `request_redraw()`**: SV-2 "움직임 줄이기 편집 중 = 상태가 바뀔 때 한 번(ONCE)"만으로는 크기 변경·퍼즐 씬 들어옴·카메라(위에서 보기)에서 그림이 안 바뀌어 빈 회색이 남았다(창 그림으로 발견). 그때 ONCE를 다시 건다. PB-T10 기대 불변.
- **N-V17 끝(성공) 화면**: 보상 화면은 P4 → SUCCEEDED는 멈춤처럼 ⟳ 다시 실행·처음 자리로를 둔다. ENDING의 성공 여부 = 보고서 `ended_by ∈ {goals_met, finished}` ∧ 실패 없음.
- **N-V18 패널 바탕은 모두 밝게**: 실패 = 주황 테두리, 경고 = 노랑 테두리, 힌트 = 별빛 테두리, 배너 = 초록 테두리(바탕 paper/cream) — UX-A05가 모든 글자 타입 × 모든 불투명 패널 바탕 대비를 재므로(빨강 0 — UX-R22).
- **N-V19 발자국 번호** = `ExecutionDebugger.get_path_cells()` 순서의 번호(칸마다 가장 최근) — 정본 "그 칸에 처음 들어간 명령의 Command.seq"와 다를 수 있다(디버거가 seq를 칸과 함께 주지 않음).
- **N-V20 UX-A08 headless 크기**: headless 창은 1280×720 고정이라 논리 화면을 §4.2 식(창 ÷ (기준 배율 × UI 배율))으로 계산해 화면 노드 크기로 준다(사각형 계산). 실제 창 경로는 UX-A03이 같은 조합을 돈다.
- **N-V21 실행 일시정지 중계 없음**: 메뉴·포커스 일시정지(`pause(&"menu"|&"focus")`)는 PuzzleStage(P3-G)가 맡는다 — 화면·오버레이는 하지 않는다(Queen 알림). 미션·배움 노트를 열 때의 일시정지도 그쪽(P4).
- **N-V23 편집기(P3-F 실제) 잇기**: main 합친 뒤 N-V14의 덕 타이핑 대신 실제 API — `BlockEditor.show_issues(issues)`(검증 실패 테두리·첫 말풍선, prepare 통과 시 빈 목록으로 지움)·`bind_services(services)`(움직임 줄이기). 두 열(P·L)은 편집기가 같은 §4.2 식으로 스스로 나눈다(편집기는 화면이 준 사각형 하나만 받음 — `apply_layout` 제안은 필요 없어짐).
- **N-V24 UX-A03과 P3-F 머리줄(Queen 확인)**: main 합친 뒤 UX-A03(창)이 P3-F 편집기 머리줄 제목 라벨(`clip_text` + 말줄임)만으로 실패 — `BlockEditor/Columns/PaletteView/Column/Header/<제목>`(`core.ui.palette.title`, Compact 팔레트 200 − 여백 24 − 아이콘 32·간격 12 − ▲ 64·간격 12 = 48 px: en 75 > 48 · en large 91 > 48 · ko large 54 > 48 · xx 전부)와 `…/ProgramAreaView/Column/Header/<제목>`(xx만). 실패 792줄(ko 72 · en 192 · 나머지 xx). §9.1은 UI 라벨 말줄임을 실패로 본다 → P3-F 쪽 수정(Queen이 P3-F에 보냄). 최종 UX-A03 판정 = 병합 main 창 실행.
- **N-V22 xx 길이 스트레스(Queen D-059 ①)**: UX-A03·A08에서 xx × Compact(논리 너비 < 1760)의 **제어 바(상태·경고 칩 포함) 넘침 줄만** "사람 확인 요청 — xx 길이 스트레스(D-059)" 보고 줄(개수 출력, 실패 아님). 판정은 줄의 화면 기준 경로(`ControlBar/…`)·언어·모드로 가른다(`is_xx_compact_bar_line`). 예외가 좁은지 `test_xx_exemption_is_narrow`가 확인(ko·en·Regular·다른 요소 줄은 실패로 남음 + 실제로 넘치게 만든 ko 제어 바도 실패).

## 5. 정본 변경 요청 · 계약 제안 (고치지 않았다 — 단계 6)

1. **정본 변경 요청 — UI_UX_SPEC §11.2 UX-A03 xx Compact 제어 바 = 보고 줄(D-059), 새 실제 언어를 들이기 전 P6·P7에 Compact 두 줄 제어 바 재검토.**
2. **정본 변경 요청 — UI_UX_SPEC §4.7 칸 크기 하한(40 px 추정 → 실측 기준 D-060)·§11.2 UX-A10, GAME_DESIGN §4.2.1 12×12 콘텐츠 Compact 위험 — P4 실제 W1 스테이지로 다시 재고 사람 눈 확인(보석·화살표 알아보기).** + GAME_DESIGN §4.2.2·UI_UX_SPEC §4.7: iso_low(피치 40°)는 깊이가 너비의 약 0.7배 — 작은 보드 또는 ≥ 1600 px 창, 또는 더 완만한 피치가 필요(Queen D-060).
3. UI_UX_SPEC §4.4: Compact 제어 바 간격 16(N-V01) · Compact 실행 200×80(N-V04) · 상태 칩 = 남는 너비(N-V02) · 보상 미리보기 P4(N-V06).
4. UI_UX_SPEC §4.3·§4.4 제목 블록: Regular 미션 줄 두 줄 허용·칩 수 줄이기, Compact 미션 줄 말줄임(N-V08). §6.8 실패 패널 높이 상한 = 줄 수 있는 높이 + 몸통 넘김(N-V10).
5. UI_UX_SPEC §9.3 L-3·§1.3: 범주 표의 정본 위치(N-V05 — `text_limits.json`을 만들지, 시험 RULES를 정본으로 볼지) + §1.3 표에 없는 범주 행 추가 — 상태 칩·한 단계·사건·박자·배너 줄, 편집기 안 안내 줄(`core.ui.slot.*`·`core.ui.cursor.*`·`core.ui.block_count`·`core.ui.palette.limit_reached`) = 한 줄 안내 30/64(Queen 수용).
6. UI_UX_SPEC §6.4·§12: `core.ui.event.*`·`core.ui.rhythm.*`(N-V13) · §6.9 "살펴볼 것" = ⚠ + 개수(N-V03).
7. PERFORMANCE_PLAN §5.10 SV-2 ②: 움직임 줄이기 ONCE는 크기·3D 씬·카메라 변화 때도(N-V16).
8. ARCHITECTURE §7.2 BoardOverlay·CodingEditorScreen 보조 이름(§4 N-V — `bind_controller`·`show_step_info`·`compute_layout`·`layout_problems`, 오버레이 `set_projector`·`show_path`·`show_hint`·`set_rhythm`·`fold_failure`…)과 BlockEditor 덕 타이핑 두 이름(N-V14 — P3-F·P3-H와 맞출 것).
9. P3-D `tests/integration/ui/test_screen_hit_areas.gd`의 `NOTHING_TO_PRESS`에 남은 `coding_editor` 줄(단계 0 스텁 근거)은 이제 쓰이지 않는다(퍼즐 화면에 누를 것이 생겨 판정 대상) — 그 파일 소유자가 지울 것.

## 6. 변이 표 (판별력 — `build/scratch/p3v/mutate.py`: 한 곳을 고장 → 그 시험 파일만 → 원문으로 되돌림, 끝에 `git status` 깨끗)

| # | 대상 ID | 고친 곳 | 결과(출력에서 옮김) |
|---|---|---|---|
| M07-1 | UX-A07 | ko `core.ui.reset` "처음 자리로" → "처음 자리로 가기" | 실패 — `ko core.ui.reset [button] 9 chars > 6: 처음 자리로 가기` |
| M07-2 | UX-A07 | en `core.ui.event.npc_spoke` 줄 지움 | 실패 — `missing in en: core.ui.event.npc_spoke` |
| M07-3 | UX-A07 | ko `core.ui.fail.repeat`를 세 문장으로 | 실패 — `ko core.ui.fail.repeat [explain] 34 chars > 30` |
| M08-1 | UX-A08 | `compute_layout` 프로그램 칸 x = m + v **− g**(3D와 겹침) | 실패 — `1280x720@auto/ko/normal/ready: BoardFrame … is covered by BlockEditor …`(2,016줄) |
| M08-2 | UX-A08 | 실패 패널 위 가장자리 y = m(카메라 줄 아래 아님) | 실패 — `1280x720@auto/ko/normal/failed_again: overlay FailurePanel overlaps CameraTop` |
| M08-3 | UX-A08 | 상태 칩 최소 너비 Compact 160 → 700(**ko 제어 바 넘침** — D-059 예외가 숨기지 못하는지) | 실패 — `1280x720@auto/ko/normal/ready: ControlBar/Hint … leaves its bar` |
| M08-4 | (D-059 자기 확인) | 시험의 예외 조건에서 `lang == "xx"`를 뺌 | `test_xx_exemption_is_narrow` 실패(UX-A08 자체는 통과 — 예외가 넓어진 것을 자기 확인이 잡는다) |
| M10-1 | UX-A10 | `compute_layout` 세 영역 높이 × 0.6(BoardFrame을 줄임) | 실패 — 36줄, `w1_8x8@1280x720(compact 608x321): centre cell 21.7 × 18.6 px … < 32` |
| M10-2 | UX-A10 | Regular 하한 40 → 58(실측 가운데 너비 57.2보다 1 px 위) | 실패 — 21줄(이 가지 기본 3줄 + 18), `w1_8x8@1760x990(regular 848x758): centre cell 51.2 × 43.9 px … < 58` |
| M03-1 | UX-A03(창) | `AUTOFIT_MIN_RATIO` 0.85 → 1.0(줄일 수 없음) | 실패 — 274줄, `1280x720@auto/ko/large/coding_editor:failed: ControlBar: a label does not fit …` |
| M03-2 | UX-A03(창) | `AutoFit.fit_button`이 늘 "맞음"(줄이지 않음) — 시험이 글 폭을 따로 재는지 | 실패 — 4,722줄, `1280x720@auto/ko/normal/coding_editor:ready: ControlBar/Step button text needs 146 > 136 px` |

## 7. 실제로 돌린 명령과 결과

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `godot --headless --import`(격리 HOME) → `--script res://tools/ci/check_scripts.gd` | 마지막 `CHECK files=397 errors=0` |
| `run_tests.sh --add …/test_puzzle_translation_keys.gd` | `2 test cases \| 0 errors \| 0 failures`(UX-A07 통과 — Queen의 coding.json 한 줄 `ee88a57` 뒤. 그 전에는 `ko core.debug.sense.blocked.height 31 > 30` 한 줄로 실패했다) |
| `run_tests.sh --add …/test_puzzle_layout.gd` | `7 test cases \| 0 errors \| 0 failures` · `UX_A08_REPORT 사람 확인 요청 — xx 길이 스트레스(D-059): 179 lines`(조합 1,008 = 창 7 × 배율 3 × 언어 3 × 글자 2 × 상태 8) |
| `run_tests.sh --add …/test_puzzle_board_fit.gd` | `1 failures` — `3 problems`: 위 N-V09의 Compact 깊이 3줄만(Queen 허용) |
| `run_tests.sh --add …/test_screen_hit_areas.gd --add …/test_theme_tokens_fonts.gd --add res://tests/unit/localization --add …/board_frame --add …/test_scene_transition_leaks.gd` | 처음 2 실패(UX-A01 Compact 실행 176×64 < 200×80 · L10N-T04 `top_bar.gd text = "compact"`) → 고친 뒤 모두 통과 |
| 창: `run_tests.sh --windowed --add res://tests/ui/test_puzzle_layout_windowed.gd`(caffeinate, 화면 잠김 Yes) | `test_no_clipping_or_overlap_matrix PASSED 46s` · `UX_A03_WINDOWS {1280x720: real, 1366x768: real, 1920x1080: scaled, 1280x800: real, 1920x1200: scaled, 2560x1080: scaled, 3440x1440: scaled}` · `UX_A03_COMBOS 126 visited=17` · `UX_A03_REPORT …(D-059): 611 lines`(모두 `ControlBar…` 경로) |
| `python3 docs/_shared/review/r1/run_all.py > <log> 2>&1; echo $?` | 종료 1 — `checks=192 passed=191 findings=1` = **REF-D** 이 메모의 `D-059`·`D-060`(Queen 결정 번호 — 아직 BRIEF에 없음, BRIEF 반영 뒤 사라짐). 그 밖 문서 검사 통과(처음 돌렸을 때의 API-USE 한 줄은 메모 글을 고쳐 없앰) |
| CI | §7-1 |

### 7-1. run_ci (커밋 `68c3c2f` — main(P3-F) 합친 뒤, 깨끗한 트리)

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `tools/ci/run_ci.sh --phase 3 > <log> 2>&1` | run **`20261207T113028Z-68c3c2f-zeeg`** — `CI_VERDICT RESULT: FAIL failed_checks=4` = **R1** `required=428 missing=54`(남의 ID — P3-G 42 + P3-H 12, 내 ID 0) · **R3** `not_executed=7 failed=1` — not_executed = 창 모드 ID만(`IT-LO-06·IT-LO-08·IT-SL-04·SCN-01·SCN-02·SCN-03·UX-A03` 모두 `(windowed)`), failed = **UX-A10**(Queen D-060 허용 — XML 실패 글 = 위 N-V09의 Compact 깊이 3줄 그대로) · **V2**(`C6:100`)·**V5**(`<failure>` 1) = 그 UX-A10 하나. 그 밖 V1·V3(`CHECK files=409 errors=0`)·V4·V6(`xml=936 static=936`)·V7~V11·PI·L1(`violations=0 files=432`)·T1(BRAND·I18N·SCENE_PERF·ASSET PASS)·R2·R4(`planned_total=656`)·R5·G1(`commit=68c3c2f22965 dirty=False phase=3`) **pass**. testcase 936, `Overall Summary: 936 test cases \| 0 errors \| 1 failures`. `required_tests.json`: 내 ID — UX-A07·UX-A08 `executed_passed`, UX-A10 `failed`, UX-A03 `not_executed`(창 모드 — 아래), `missing_in_source` 0. C6 `436590 ms` · `UX_A08_REPORT …(D-059): 179 lines` |
| `tools/ci/run_ci.sh --phase 3 --windowed > <log> 2>&1`(caffeinate, 화면 잠김 Yes) | run **`20261207T113833Z-68c3c2f-3jq9`** — `CI_VERDICT RESULT: FAIL failed_checks=5` = R1(위와 같음) · V2·V5(C6의 UX-A10 하나 — 위와 같음) · **W1** `testcases=12 V2:exit=100,V5:failures=10` · **R3** `not_executed=0 failed=2`(**UX-A03**·UX-A10). W1 실패 10 = **UX-A03 1**(`792 problems` — 모두 P3-F 편집기 머리줄 제목 잘림, N-V24 — 이 실행은 P3-F 수정 전 main 위) + **그리기를 재는 P2 suite 4**(`test_perf_windowed` 2 `the W1 window did not draw` · `test_explore_visuals` 2 `window never drew a frame (can_draw=false)` — 잠긴 화면, P3-F 메모 `f042201` 실행과 같은 현상, 내 시험·코드와 무관) + 나머지는 V5 셈의 중복(assert 단위). SCN-03·IT-LO-06·08·IT-SL-04 등 다른 창 모드 ID 통과. UX-A03 자체는 `UX_A03_COMBOS 126` · `UX_A03_REPORT …(D-059): 611 lines` · 44.8 s. C6 `441629 ms` · W1 `140927 ms` · G1 `dirty=False` |
| main(`868dfdd` — P3-F 머리줄 수정) 합친 뒤(`0abc3ae`) 창: `run_tests.sh --windowed --add res://tests/ui/test_puzzle_layout_windowed.gd`(화면 잠김 Yes) | **`test_no_clipping_or_overlap_matrix PASSED 46s`** · `Statistics: 1 test cases \| 0 errors \| 0 failures` · `UX_A03_REPORT 사람 확인 요청 — xx 길이 스트레스(D-059): 611 lines`(보고 줄만, 실패 0) · 창 표·조합은 위와 같음 |
| 같은 트리 headless `run_tests.sh --add res://tests/integration/ui --add res://tests/unit/localization` | `26 test cases \| 0 errors \| 1 failures` — 실패 = UX-A10(Compact 깊이 3줄, D-060 허용)뿐 · UX-A01·A02·A06(P3-D)·A04·A05·A11·A07·A08 통과 |

## 8. 창 모드 ID 판정

- **UX-A03 = 창 실행으로 판정함(창이 그렸다)**: 화면 잠김 표시는 작업 내내 Yes였지만 UX-A03 창 시험은 매번 실제로 돌고 그림을 남겼다(증거 그림 4장).
  · run_ci 창 실행 **`20261207T113833Z-68c3c2f-3jq9`**(main 합친 `68c3c2f` — P3-F 수정 전): UX-A03 **실패** — 실패 줄 792개가 모두 P3-F 편집기 머리줄 제목 잘림(N-V24), 내 화면 요소 실패 0.
  · P3-F 수정(`868dfdd`)을 합친 뒤(`0abc3ae`) 같은 창 시험: **통과**(실패 0, D-059 보고 줄 611). 최종 판정 = Queen의 병합 main 창 실행.
  · 같은 run_ci 창 실행의 P2 그리기 재기 suite 4개 실패(창이 화면에 안 그려짐 — 잠김)는 내 ID 아님(P3-F 메모와 같은 현상).

## 9. C6 소요(전 → 후)

- 전 = P3-F 메모의 기준(`160997c` — **425,961 ms**, 내 suite 없음) · PHASE3_PLAN 기록 406~577 s(동시 실행 부하로 흔들림).
- 후 = **436,590 ms**(`68c3c2f`, testcase 936). 내 suite의 GdUnit 시간 합 ≈ **9.9 s**(UX-A08 8.79 s — 1,008 조합 × 2프레임 · 화면 확인 6개 ≈ 0.6 s · UX-A10 0.47 s · UX-A07 0.02 s) + 셸 여는 시간.
- 창 모드 UX-A03(W1): 단독 실행 **약 46 s**(126 조합 × 화면 표 9상태 + 퍼즐 8상태, 2프레임씩) — W1 1,200 s 예산 안(P3 위험 표 "W1이 1,200 s 규칙에 닿을 수 있음" — 실측 근거로 단계 6 개정에 쓸 것).

## 10. Queen 결정·알림 기록(이 작업 중)

| 날짜 | 무엇 |
|---|---|
| 2026-12-07 | 키 소유: `core.ui.restart`·`reset` 포함 제어 바·상단 바·오버레이 키는 puzzle.json(V) — P3-G는 참조만, P3-F는 프로그램 영역 키(editor.json) |
| 〃 | 단축키: main `1156d28`에 program_* = F5·F6·F7·F8·F1(PS-T14 기대 목록 포함) — 시험이 임시로 액션을 등록하지 않는다(실제 InputMap) |
| 〃 | UX-A07이 찾은 coding.json 한 줄 → Queen이 main `ee88a57`에서 고침(이 작업은 coding.json을 고치지 않음) |
| 〃 | **D-059** ① xx × Compact 제어 바 넘침 = 보고 줄(좁게) ② 실패 패널은 어느 언어에서도 넘치지 않게 — 몸통 넘김 |
| 〃 | **D-060** UX-A10 하한(위 N-V09) · iso_low 보고 · 하한은 낮추지 않음(카메라 다시 맞춤 = P3-G, 판정은 병합 main) |
| 〃 | 일시정지 중계는 PuzzleStage(P3-G) — 화면에서 뺌(N-V21). `get_3d_host()`는 setup 뒤 BoardFrame SubViewport(null 아님) |
