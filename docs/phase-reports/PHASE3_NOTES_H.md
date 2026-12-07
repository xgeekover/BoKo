# Phase 3 메모 — P3-H 조립 (단계 4) (작업자 메모, 정본 아님)

> 지시: Queen → P3-H(2026-12-07). 읽은 것: `PHASE3_STEP4_BRIEF.md` §1·§2(1~9 — §3 측정은 P3-M 몫이라 하지 않음) · `PHASE3_STEP2_BRIEF.md` §1~§4 ·
> `PHASE3_STEP3_BRIEF.md` §2 · `PHASE3_PLAN.md`(부록 A P3-H 12개 · 변형 표 · 부록 C C-4) · BRIEF D-059~D-062 · `PHASE3_NOTES_{F,V,G}.md`(+ E·D 필요한 곳) ·
> `PHASE1_REPORT.md` §3 변형 표 · 정본 CODING_ENGINE §6.9·§11 · TEST_PLAN §3.9(ES 표)·§5.7(VR-1~5) · UI_UX_SPEC §6·§11.2(UX-A09)·WF-10 ·
> ARCHITECTURE §7.2(v0.9.8 BlockEditor.show_step_info)·§5.14.2. 기준 커밋 `5dbd49a`(worktree = main 끝 확인). 브랜치 `worktree-agent-a7563155f0d622575`.

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | HEAD = `5dbd49a`. 화면 잠김 `CGSSessionScreenIsLocked=Yes`(작업 내내) — 그래도 창이 그렸다(UX-A09는 시작에 `window_can_draw()` 단언 통과). 다만 같은 실행의 P2 그리기 suite는 `can_draw=false`를 봤다 → 창 판정은 잠금이 풀린 때 Queen 재실행 권장(Q-H1) |
| A. 조립(화면 ↔ 세션 ↔ 컨트롤러 ↔ 편집기 ↔ 오버레이) | 완료 | `faea06e` — 조립 중 결함 3개를 찾아 고침(N-H02~04) |
| B. 일시정지 메뉴 목적지(D-061) | 완료 | `faea06e` — SceneManager.SCREEN_ROUTES·has_destination + 메뉴 항목 규칙 |
| C. 계획 ID 12 | 완료 | headless 10(`test_execution_safety.gd`) + 창 2(`tests/ui/test_puzzle_windowed.gd`) |
| D. VR-4 P1 변형 원형 재실행 3 | 완료 | IT-LO-03·IT-SL-03(headless) · IT-LO-06(창) |
| E. D-062 · ShellFixture 벽시계 · NOTHING_TO_PRESS · 화면 순회 퍼즐 상태 | 완료 | `0418194` |
| F. 시연 그림 | 완료 | 실제 창(잠김 Yes인데 `window_can_draw=true`) 9장 — §9 |
| G. 변이 · run_ci | 완료 | 변이 33개 — 32개 잡힘(§6: ES-m2·m3·A-m6은 처음 살아남아 시험 보강 뒤 잡힘), W-m6은 결함을 만들지 못한 변이(바깥 PaletteView가 또 자름 — W-m7로 대신) · run_ci §8 |

## 2. 만든 것 · 바꾼 것

| 파일 | 무엇 |
|---|---|
| `presentation/editor/coding_editor_screen.gd` | **조립**: 3D 호스트(BoardViewport)에 PuzzleStage가 들어오면(child_entered_tree) 그 컨트롤러·세션 디버거로 `bind_controller`, 나가면 풂 · 검증 = `session.prepare()` 한 길(세션 `prepared` 신호 → 검증 표시 — 일시정지 메뉴 「다시 실행」과 같은 길) · 실행 표시는 **프레임마다 한 번** `refresh_run_view()`(강조·발자국·실행 번호·한 단계 정보 — N-H05) · 경고 "앗!" = `StepInfo.last_warning`(N-H02) · 즉시 실행 종료 실패도 실패 패널(N-H03) · IDLE(prepare·처음 자리로 — 메뉴 포함)이면 지난 실행 표시 지움 · 한 단계일 때 `editor.show_step_info` |
| `presentation/editor/block_editor.gd` | **`show_step_info(info: StepInfo)`**(AR v0.9.8 — D-061 Q-F2): 지금 블록 옆 꼬리표(조건 설명 트리의 맨 아래 근거 문장 + ✔/✘ 그림 · 반복 `core.debug.loop.times|forever` · 함수 안 `core.ui.step.in_function`) + 변수 띠 지금 값 · null = 지움. 꼬리표는 누를 수 없음(히트 영역 아님) · 보조 `step_badge_key()`·`step_badge()`·`step_badge_content()` |
| `presentation/editor/program_area_view.gd` | `show_variable_values(values)`·`variable_value_texts()` — 변수 띠 "= n" |
| `presentation/app/scene_manager.gd` | `SCREEN_ROUTES`(목적지 화면이 있는 Route 종류 — MAIN_MENU·BOOT_ERROR·TEST_SCENE·PUZZLE) · `static has_destination(kind)` — 표 밖 = S6 screen_unavailable(같은 표) |
| `presentation/menus/pause/pause_menu.gd` | 떠나는 항목 규칙(D-061): `static leave_items(services)` — 퍼즐 「🏝 섬으로」(HUB·WORLD_MAP 둘 다 목적지 화면이 있을 때) · 허브 「🗺 월드맵」(WORLD_MAP) · P3 = 둘 다 없음. `_on_leave`(T14 순서 ① 메뉴 닫기 → 흐름 요청, 거부되면 다시 열기) |
| `presentation/puzzle/board_presenter.gd` | `sync_calls`(즉시 배치 횟수 — ES-T11 "순간 이동 0") |
| `localization/{ko,en}/ui.json` | `core.ui.pause.to_hub` "섬으로" / "To Island"(월드맵은 기존 `core.ui.menu.world_map` — 한 뜻 한 키) |
| `tests/integration/coding/test_execution_safety.gd`(새) | ES-T01·T02·T03ⓥ·T04·T06·T07·T08·T09·T10◐·T11 |
| `tests/ui/test_puzzle_windowed.gd`(새) | ES-T05ⓦ · UX-A09ⓦ |
| `tests/integration/coding/puzzle_screen_support.gd`(새) | 실제 셸 퍼즐 화면 도우미(견본 모듈 → 시험 씬 → T7 → SceneManager PUZZLE) — ES·VR-4·UX-A09 |
| `tests/integration/coding/puzzle_rig_harness.gd` | (P3-G 도우미에 더하기만) `mount_screen()`(실제 화면 + 호스트 안 PuzzleStage) · `enter_flow()`(SceneManager 자리 대역으로 흐름 PUZZLE) · `set_program()` · frame()이 일시정지 메뉴 동안 시계만(트리 일시정지 흉내) + `screen.refresh_run_view()` |
| `tests/integration/coding/test_puzzle_assembly.gd`(새, ID 없음 5) | 목적지 규칙 + 표 = 실제 전환 · 화면 = PuzzleStage 컨트롤러·강조·"앗!"·실패 패널·처음 자리로 · 즉시 실행 낙하 = 실패 패널·EXPLORED 배너 없음 · 검증 한 길 · show_step_info 꼬리표·변수 값 |
| VR-4 | `tests/integration/localization/test_localization_screens.gd`(IT-LO-03 원형) · `tests/integration/save/test_save_load_flow.gd`(IT-SL-03 원형) · `tests/ui/test_shell_windowed.gd`(IT-LO-06 퍼즐 5상태) — §5 |
| `tests/integration/ui/screen_tour.gd` | 퍼즐 화면 = 세션 없는 한 상태 + 실제 세션 4상태(준비·실행·실패·둘러보기 — Q-D2) · `puzzle_reached`·`puzzle_state_problems()` |
| `tests/integration/ui/test_screen_hit_areas.gd` | `NOTHING_TO_PRESS`의 `coding_editor` 줄 삭제 · 퍼즐 4상태를 실제로 만들었는지 · UX-A06이 퍼즐 화면을 판정한 횟수 단언 |
| `tests/integration/ui/test_puzzle_board_fit.gd` | D-062 탐침(§4 N-H07) |
| `tests/integration/app/shell_fixture.gd` | `idle()` 상한 = 벽시계 30 s(Q-D4 — 옛 600 프레임) |

### 실제 / 스텁 / 대역 사용

| 시험 | 실물 | 대역 | 스텁 |
|---|---|---|---|
| ES-T01·T03·T04·T10·T11 · IT-LO-03 · IT-SL-03 · ES-T05·UX-A09·IT-LO-06(창) | 셸 전부(main.tscn·App.boot·SceneManager PUZZLE·UIManager·InputManager·Main 트리 일시정지·일시정지 메뉴) · CodingEditorScreen·BlockEditor·ControlBar·BoardOverlay·BoardFrame · PuzzleStage·BoardPresenter·**실제 절차 보코 리그**(RigFactory core.rig.boko) · StageManager·StageSession·ExecutionController·Debugger·Dispatcher·BoardSimulation · 기준 = 제품 HeadlessRunner(제품 InstantPresenter·VirtualClock) | TestServices(시계 대역·FakePlatform·InMemorySaveStorage·MemoryLogSink — ES-T04·IT-SL-03은 FileSaveStorage) · 견본 모듈 engine_lab(W1 = P4) | 없음 |
| ES-T02·T06·T07·T08·T09 · 조립 확인 | 실제 coding_editor 화면 + 호스트 안 PuzzleStage(실제 리그) · 세션·컨트롤러·디버거·시뮬레이션 · 일시정지 메뉴 씬 | SceneManager 자리 대역(route → on_route_finished — flow_support와 같은 방식) · 결정적 프레임(FakeClock + Tween.custom_step + tick) · BoardFixtures(ES-T09·조립 ③) | 없음 |
| 화면 순회 퍼즐 4상태 | 셸 · 화면 · PuzzleStage · 세션(attach_engine) · 컨트롤러 | RecordingRig · BoardFixtures 1×5 견본 보드 | 없음 |

## 3. 변형 실행(TEST_PLAN §5.7 — 이 작업의 계획 ID)

| ID | 원형 입력 | 변형 입력 | 원형 재실행 Phase |
|---|---|---|---|
| ES-T03 | 실행 중 "월드로 돌아가기" → 허브 | 같은 leave_stage 떠나기 길, 목적지 = 메인 메뉴(일시정지 메뉴 「메인 메뉴」 — 「섬으로」는 목적지 화면이 없어 메뉴에 없음, D-061) | P4 |
| ES-T10◐ | 섬·월드맵·메인 메뉴(매개변수 3) + 허브 일시정지 → 메인 메뉴 | 메인 메뉴 행 = 원형 · 섬·월드맵 행 = 목적지 메인 메뉴(행마다 시점: 걷는 도중 · 한 단계 멈춤) · 허브 일시정지 행 = 없음(허브 P4) | P4 |

## 4. 정본과 다르게 한 곳 · 내가 정한 것 (N-H)

- **N-H01 화면 ↔ 컨트롤러 연결 시점**: SceneManager S5는 화면(replace)을 먼저 만들고 그 호스트에 PuzzleStage를 넣는다 → PuzzleStage.setup의 `session.bind_presenter`가
  컨트롤러를 만드는 때는 화면 `_ready` 뒤. 화면이 호스트의 `child_entered_tree`로 PuzzleStage를 보고 `bind_controller(stage.get_controller(), session.get_debugger())`
  (나가면 `_unbind_controller`). SceneManager는 고치지 않았다(퍼즐 연결을 화면 한 곳에 둠).
- **N-H02 (결함 — P3-V 연결) 경고 "앗!"이 뜨지 않음**: 화면이 `trace_appended`의 `entry.outcome == blocked`로 경고를 찾았는데 그 신호는 명령 단위가 **시작될 때**(디버거
  on_step — 결과 전) 나와 outcome이 늘 비어 있었다. → 결과가 온 뒤의 `StepInfo.last_warning`으로(같은 FailureInfo 객체는 한 번만 — 다음 단계에도 남아 있으므로).
- **N-H03 (결함) 즉시 실행 종료 실패에 실패 패널 없음**: `_on_run_concluded`가 `report.exploration`이면 바로 돌아갔다 — CE IX-R3·R6("즉시 실행에서 떨어지면 보통 실패 설명")와
  다름 → 종료 실패는 exploration이어도 실패 패널(힌트 반짝임만 뺌), 성공 배너는 exploration이 아닐 때만(IX-R2).
- **N-H04 (결함) 처음 자리로·다시 prepare 뒤 지난 실행 표시가 남음**: 일시정지 메뉴 「처음 자리로」처럼 화면 밖에서 reset하면 실패 패널·강조가 남았다 → 컨트롤러가
  IDLE이 되면(prepare·reset) 오버레이·강조·실행 번호·꼬리표를 지운다.
- **N-H05 실행 표시는 프레임마다 한 번(`refresh_run_view`)**: 화면이 디버거 `step_info_changed`를 구독하면 디버거가 **VM 단계마다** StepInfo(월드 스냅숏 복사 포함)를
  만든다(프레임당 최대 frame_step_budget 200번). 또 `trace_appended`마다 실행 번호·발자국을 다시 그렸다(모든 블록 다시 그림). → 구독하지 않고 신호는 "바뀜" 표시만,
  `_process`에서 한 번 `get_step_info()`·`get_block_run_counts()`·`get_path_cells()`·마지막 강조. ES-T09 끝나지 않는 반복의 프레임 tick: 7.3 ms → **4.2 ms**(M4,
  같은 시험 출력 `ES_T09 tick_us median`). 결정적 프레임 시험은 `refresh_run_view()`를 직접(퍼즐 리그 frame()).
- **N-H06 BlockEditor.show_step_info 범위**(AR v0.9.8 "블록 안 값·고른 분기"): 꼬리표 1개(조건 설명 = ConditionExplanation 맨 아래 근거 문장 — 예 "앞 칸에 벽이 있어서 '예'",
  반복 "n번 중 i번째", 함수 안) + 변수 띠 값. 한 단계 모드(PAUSED·STEPPING·한 단계의 표현 대기)일 때만 화면이 넘긴다 — 실행 중에는 강조·번호만(§6.2·§6.3).
  P3-F N-F-18 ⑥의 나머지(고른 분기 흐림·식 값 말풍선 "= 6"·"다음" 점선)는 하지 않았다 → 단계 6·P6 다시 볼 거리.
- **N-H07 D-062 탐침**: `test_puzzle_board_fit.gd`에 `PROBES = ["hills_8x8"]` — 탐침의 **Compact 가운데 칸 미달 줄만** "잡혀야 하는 줄"로 따로 모으고(없으면 실패 —
  음성 시험), 탐침의 꼭짓점·Regular 미달은 그대로 실패, 콘텐츠 견본(w1_8x8·maze_8x8 등)은 그대로 판정. 출력 `UX_A10_PROBE Compact 읽기 한계 탐침(D-062): hills_8x8@1280x720(compact 608x536): centre cell 38.2 × 31.9 px …`.
- **N-H08 ES-T02 "복귀 시 사용자 재개 필요 여부 = 설계대로"**: 설계(CE §6.9 포커스 행 "돌아오면 resume(&"focus")") = **저절로 이어 감** — 시험이 그대로 단언.
- **N-H09 ES-T09 "입력 처리 지연 1프레임 이내"**: ① 끝나지 않는 반복 중 프레임마다 보이는 단계 ≤ 예산(200) ② 그 사이 누른 [멈춤]이 같은 프레임에 STOPPED
  ③ 멈추지 않으면 step_limit(프레임 × 예산 ≥ 단계). 프레임 tick 벽시계는 **기록 전용**(`ES_T09 tick_us … (record only)`) — 처음엔 중앙값 < 16.7 ms를 단언했는데
  첫 run_ci(부하 load 24 + 변이 실행 동시)에서 27 ms로 거짓 실패 → 판정에서 뺌(조용한 M4 4.2 ms). 시간 판정은 P3-M(BENCH-07·실제 퍼즐 frame_step_budget 비용, Q-G2).
- **N-H10 ES-T10 순서 기록**: 오버레이 닫힘 = UIManager `screen_changed`(맨 위가 pause가 아님) · stop/close = 컨트롤러 상태 STOPPED → CLOSED(close_stage → `close()` 안의
  stop 보고서) · 트리 해제 = PAUSABLE 탐침의 `NOTIFICATION_UNPAUSED`(Main 쓰기와 같은 호출 안 — ES-T12 방식) · request = SceneManager `transition_started`.
- **N-H12 상단 바 목표 칩 연결**: 목표 칩이 실행 중에도 0/1 그대로였다(시연 그림에서 찾음) → 화면이 프레임 반영·IDLE 때 세션 월드 `evaluate_goals()`(읽기 전용 질의)로
  `TopBar.set_goal_progress`(P3-V가 "P3-H 연결"로 둔 메서드). 즉시 실행으로 닿아도 칩은 보드 그대로 보인다(둘러보기 — 별·성공은 아님).
- **N-H13 꼬리표 그림 = 보이는 근거 문장의 예/아니요**: "아니다(앞이 막혔나?)"에서 문장 "…구름이 없어서 '예'"에 판단 전체 값(거짓 ✘)을 붙이면 어긋난다(시연 그림에서 찾음) →
  감지 근거(가장 깊은 `sense_*`)가 있으면 그 문장·그 값, 없으면 판단 전체(비교·논리)의 문장·값.
- **N-H14 (P3-V 창 시험 UX-A03 — 조립 뒤 처음 드러남) 스크롤로 가려진 팔레트 타일을 "화면 밖"으로 셈**: V의 증거 그림·통과 실행은 세션 팔레트가 P3-G 전이라
  **빈 편집기**였다(V 메모 §2). P3-G 병합 뒤 실제 팔레트(견본 7종)가 들어오자 Compact 팔레트(536 px)에서 아래 타일이 스크롤 밖 → 창 실행 `…/Tiles/Tile_interact/Name
  outside the screen` 544줄로 실패(run `20261207T125946Z-dfba032-o36n`). 단계 3 합친 실행은 headless라 창 시험이 돌지 않아 아무도 못 봤다. 화면 결함이 아니라
  판정 규칙(P3-F CR-F4와 같은 문제) → `test_puzzle_layout_windowed.gd`에 **보이는 사각형 = 컨트롤 ∩ 자르는 조상(clip_contents)**(`visible_rect`) — 다 가려진 것은 판정 밖,
  일부 보이면 보이는 부분으로 화면·겹침 판정. 판별력: 팔레트 자르기를 모두 끄면(W-m7) 같은 544줄로 실패, 글자 맞춤 하한 변이(W-m5)도 실패, D-059 보고 줄 수는 611 그대로.
- **N-H11 화면 순회 퍼즐 상태**: 견본 보드 1×5(시작 → 빈칸 2 → 구멍 → 깃발), 팔레트 4개(Compact 팔레트 칸에 스크롤 없이 — P3-F CR-F4 "스크롤로 가려진 타일" 거짓 실패를 피함).
  실행 = 걷는 도중(실제 프레임), 실패·둘러보기 = 표현 앞당김(custom_step) + tick으로 결정적으로 끝. 리그 = RecordingRig(UX 판정은 리그와 무관).

## 5. P1 변형의 원형 재실행(VR-4 — 이 Phase 게이트 조건)

| ID | P1 변형(PHASE1_REPORT §3) | P3 원형 입력(같은 함수 본문을 바꿈, 머리 주석 `P1 변형` 지움) | 남은 것 | run_id |
|---|---|---|---|---|
| IT-LO-03 | 시험 씬이 도는 중 + 열린 StageSession, 명령 실행 없음 | 실제 퍼즐 화면에서 **코딩 엔진이 실행 중**(보코 걷기 + 높은 칸 "앗!" 말풍선이 떠 있는 동안) ko → en: 말풍선 같은 키·새 언어 문장, 세션·편집 원본·저장·흐름·씬·로드 세대 그대로, 명령 결과·끝 스냅숏 = 전환 없는 기준(HeadlessRunner), 끝난 뒤 실패 패널도 en | — | 통과 — `20261207T125126Z-dfba032-3dmj`(headless) |
| IT-SL-03 | put_draft로 초안 → 다시 조립 → T7 → 세션 프로그램 = 초안 | 퍼즐 화면에서 블록을 넣고(편집 연산) 떠나면 close_stage가 초안 저장(FileSaveStorage) → 같은 루트로 다시 조립 → 초안이 있는 스테이지 진입 → 세션 프로그램 = 초안 + **퍼즐 화면 편집기에 블록으로 보임**(노드마다 BlockView·블록 수 4·편집기 칸 안) | 들어가는 길 = 시험 씬 T7(C-4) — 허브·월드맵 진입·W1 스테이지는 P4 | 통과 — `20261207T125126Z-dfba032-3dmj`(headless) |
| IT-LO-06 | 실제 창 P1 화면·상태 13 × ko·en | + **퍼즐 화면 5상태**(준비·실행·실패·둘러보기·퍼즐 일시정지 메뉴) × ko·en = 36, 키 모양 글자 0 | 월드맵·허브·보상·미션 등 화면 19종의 나머지 = P4·P6(그 화면이 생길 때) | 통과 — `20261207T131732Z-06b4929-4zgm`(창) |

## 6. 변이 표 (판별력 — 저장소 사본에서 한 곳을 고장 → 그 시험 파일만 → 되돌림)

변이 도구 = 스크래치 패드의 `mutate.py`(저장소 밖 — worktree를 rsync한 사본에서 돌려 run_ci와 겹치지 않게). 출력에서 옮김.

| 변이 | 고장 | 잡은 시험 · 출력 |
|---|---|---|
| ES-m1 | 화면이 호스트의 PuzzleStage 컨트롤러로 연결하지 않음 | ES 10개 모두(T01 "Boko never started walking" 등) |
| ES-m2 | WAITING에서 resume이 시간 기준을 다시 잡지 않음(`_anchor` 뺌) | **처음 살아남음**(LIM-T2 프레임 상한 250 ms가 가림 — 단언 "< 1000 ms") → ES-T11을 "= 0"으로 보강(시계는 일시정지 동안만 흐름) 뒤 `test_long_pause_during_presentation_no_timeout FAILED` |
| ES-m3 | PuzzleStage 메뉴 일시정지 중계 끔(D-061의 한 곳) | **처음 살아남음**(같은 까닭) → 같은 보강 뒤 ES-T11 FAILED |
| ES-m4 | GameManager `_request`가 트리 해제를 route 요청 **뒤**에 | ES-T10 — 순서 단언 |
| ES-m5 | close_stage가 컨트롤러를 닫지 않음 | ES-T03·T04·T10 |
| ES-m6 | 포커스 잃음에 pause 안 함 | ES-T02 |
| ES-m7 | 속도 바꾸면 진행 중 트윈까지 빨라짐 | ES-T08 — 첫 걸음 프레임 수 |
| ES-m8 | tick 예산 × 10 | ES-T09 — "visible steps in one frame … > budget 200" |
| ES-m9 | 일시정지 메뉴가 목적지 화면 없이 「섬으로」를 만듦 | ES-T03·T10 |
| ES-m10 | 잠금 말풍선에 [멈추기] 없음 | ES-T07 |
| W-m1 | BoardFrame 디바운스 없앰(바로 다시 계산) | ES-T05 — "SubViewport resized … ms after the window change (debounce 100 ms)" |
| W-m2 | SubViewport 크기에 캔버스 배율 빠뜨림 | ES-T05(+ UX-A09) |
| W-m3 | Run 의도를 0.4 s 늦게 실행 | UX-A09 — Run → 첫 이동 > 300 ms |
| W-m4 | 실행 버튼이 마우스를 받지 않음 | UX-A09 |
| A-m1 | `has_destination` 늘 true | 목적지 규칙 시험 — `[{ "name": "ToHub", … }]` |
| A-m2 | 경고 "앗!" 반영 끔 | 화면 연결 시험(경고 없음) |
| A-m3 | 즉시 실행 보고서면 실패 패널 없이 돌아감(고치기 전 꼴) | 즉시 실행 실패 시험 |
| A-m4 | 꼬리표 늘 비움 | show_step_info 시험 — `["", "", …]` |
| A-m5 | 세션 prepared 구독 안 함 | 검증 한 길 시험 |
| A-m6 | 꼬리표 그림 = 판단 전체 값(N-H13 전 꼴) | **처음 살아남음** → 시험 보강(근거 문장 값 단언) 뒤 FAILED `…close.svg to end with tick.svg` |
| G-m1 | 목표 칩 갱신 끔 | 목표 칩 시험 — `Expecting: '1/1'` |
| T-m1 | 화면 순회 퍼즐 상태를 끝까지 앞당기지 않음 | UX-A01·A02·A06 — `puzzle state failed: controller was WAITING_PRESENTATION` |
| T-m2 | 화면 순회에서 퍼즐 상태 빠짐 | UX-A01·A02·A06 — `puzzle state ready: controller was none` |
| D-m1 | UX-A10 Compact 하한 32 → 30(탐침을 못 잡음) | UX-A10 — 탐침 음성 시험(D-062) |
| D-m2 | 보드 카메라 여백 6 → 12 % | UX-A10 — 콘텐츠 견본 Compact 미달 |
| V-m1 | LocText가 언어 바뀜에 다시 그리지 않음 | IT-LO-03 — `'높이가 달라. 점프해 볼까?' not equal to` |
| V-m2 | 설정이 바뀌면(언어 포함) 실행을 멈춤 | IT-LO-03 |
| V-m3 | 화면이 편집기에 세션 프로그램을 bind하지 않음 | IT-SL-03 — 블록 수 `4 but was` |
| V-m4 | 스테이지 열 때 초안 복원 안 함 | IT-SL-03 — 초안 비교 |
| V-m5 | 실패 패널이 문장 대신 키를 보임 | IT-LO-06(창) — 키 모양 글자 |
| W-m5 | (UX-A03 판정 규칙 바꾼 뒤) 글자 맞춤 하한 85 → 100 % | UX-A03(창) FAILED |
| W-m6 | 팔레트 ScrollContainer 자르기만 끔 | **살아남음 — 변이가 결함을 만들지 못함**: 바깥 PaletteView가 또 자른다(`palette_view.gd:31`) — 화면에 넘쳐 보이지 않음 |
| W-m7 | 팔레트 자르기 둘 다 끔(타일이 실제로 화면 밖에 그려짐) | UX-A03(창) FAILED — 544 problems `Tile_interact/Name … outside the screen` |

## 8. 실제로 돌린 명령과 결과

격리 HOME = `build/scratch/p3h/home`(`BOKO_GODOT_HOME`). 숫자는 출력에서 옮겼다.

| 명령 | 결과 |
|---|---|
| `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` | 마지막 `CHECK files=424 errors=0` |
| `tools/ci/run_tests.sh --add …/test_execution_safety.gd` | `10 test cases \| 0 errors \| 0 failures \| 0 orphans` · `ES_T06 actions={…6가지…} ignored_logs=78` · `ES_T09 tick_us median=4330 … (record only)` |
| `… --add …/test_puzzle_assembly.gd` | `6 test cases \| 0 failures` |
| `… --add …/test_screen_hit_areas.gd --add …/test_theme_tokens_fonts.gd` | `3 \| 0 failures` · `3 \| 0 failures`(퍼즐 4상태 + 세션 없는 상태, UX-A06 퍼즐 판정 20회) |
| `… --add …/test_puzzle_board_fit.gd` | `1 \| 0 failures` · `UX_A10_PROBE Compact 읽기 한계 탐침(D-062): hills_8x8@1280x720(compact 608x536): centre cell 38.2 × 31.9 px …` |
| `… --add …/test_localization_screens.gd --add …/test_save_load_flow.gd` | `3 \| 0 failures` · `3 \| 0 failures` |
| 창 `run_tests.sh --windowed --add …/test_puzzle_windowed.gd --add …/test_shell_windowed.gd`(잠김 Yes) | `2 \| 0 failures` · `4 \| 0 failures` — `ES_T05 … (recomputed 2, first after 126~249 ms)` · `UX_A09 press_ms=[3.6, 6.8, 2.9] move_ms=[26.0, 18.4, 18.5]`(run_ci 창 실행 값) |
| `python3 docs/_shared/review/r1/run_all.py` | 종료 0, `checks=192 passed=192 findings=0` · `R1 ALL PASS`(처음 1건 API-HEADLESS-WIRING — 메모 글 고침) |
| `tools/ci/run_ci.sh --phase 3`(1회째 `ca2c27d`, load 24 + 변이 동시) | run `20261207T123257Z-ca2c27d-jvy4` — R1 `missing=0` · R3 `not_executed=9 failed=1`(**ES-T09 벽시계 27 ms 거짓 실패** → N-H09로 기록 전용) · V2·V5 같은 1개 · C6 694,819 ms(부하) |
| **`tools/ci/run_ci.sh --phase 3`(headless — `dfba032`, 깨끗한 트리)** | run **`20261207T125126Z-dfba032-3dmj`** — `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3만** `not_executed=9 failed=0`(모두 창 모드: ES-T05·IT-LO-06·IT-LO-08·IT-SL-04·SCN-01·SCN-02·SCN-03·UX-A03·UX-A09) · **R1 `required=428 missing=0`** · V1~V11(testcase **1013**, `xml=1013 static=1013`, orphans 0)·PI·L1(`violations=0 files=448`)·T1·R2·R4·R5·G1(`commit=dfba0327389e dirty=False`) pass · `required_tests.json`: found_in_source 428 · executed_passed 419 · failed [] · C6 **466,493 ms**(시작 load 7.75) |
| `tools/ci/run_ci.sh --phase 3 --windowed`(`dfba032`, 잠김 Yes) | run `20261207T125946Z-dfba032-o36n` — R1 missing 0 · R3 `not_executed=0 failed=2` = **UX-A03**(N-H14 — 판정 규칙, 고침) · **SCN-03**(P3-F 시험 — `_ghosts() 0 but was 1` 하나, 단독 재실행 통과: 돌아가는 유령 0.2 s + 여유 0.15 s 벽시계 기다림이 부하에서 모자람 — 내 코드와 무관, Queen 확인 요청 Q-H2) · W1 실패 = 그 둘 + 그리기 재는 P2 suite 2개(`the W1 window did not draw`·`can_draw=false` — 잠긴 화면, 예전과 같음). **ES-T05·UX-A09·IT-LO-06 창 통과**. C6 469,141 ms · W1 193,463 ms |
| 창 `run_tests.sh --windowed --add …/test_puzzle_layout_windowed.gd --add …/test_block_editor_scenarios.gd`(N-H14 고친 뒤) | `test_no_clipping_or_overlap_matrix PASSED 54s`(`UX_A03_COMBOS 126 visited=17`, D-059 보고 611줄) · SCN-03 `PASSED 2s` |
| **`tools/ci/run_ci.sh --phase 3 --windowed`(마지막 — `06b4929`, 깨끗한 트리, 잠김 Yes)** | run **`20261207T131732Z-06b4929-4zgm`** — `CI_VERDICT RESULT: FAIL failed_checks=1` = **W1만** `testcases=14 V2:exit=100,V5:failures=9` = 그리기를 재는 P2 suite 4개(`test_perf_windowed` 2 `the W1 window did not draw` · `test_explore_visuals` 2 `window never drew a frame (can_draw=false)` — 잠긴 화면, 예전 F·V 실행과 같음). **R1 `missing=0` · R2 pass · R3 `not_executed=0 failed=0`**(`required_tests.json` executed_passed **428**/428) · V2·V5 pass · G1 `commit=06b492949456 dirty=False`. 창 ID 모두 통과: ES-T05(`first after 105~140 ms`) · UX-A09(`press_ms=[1.6, 1.8, 1.7] move_ms=[8.5, 7.7, 7.1]`) · UX-A03(1 min 13 s) · SCN-03 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01·02. C6 468,334 ms · W1 196,782 ms |

### C6 소요(전 → 후)

- 전 = P3-V 메모 `68c3c2f` **436,590 ms**(testcase 936) · P3-G `3b2b93a` 435,550 ms(955) — 단계 3 합친 실행(`7b68721`)의 C6 값은 메모에 없어 이 둘을 기준으로 씀.
- 후 = **466,493 ms**(`dfba032`, testcase 1013, 시작 load 7.75 — 다른 작업 부하 있음). 내 suite GdUnit 시간 합(XML) ≈ **16.9 s**: test_execution_safety 7.73 ·
  test_localization_screens 4.46(IT-LO-03 원형 — 실제 실행) · test_screen_hit_areas 2.36(퍼즐 4상태) · test_theme_tokens_fonts 0.81 · test_puzzle_assembly 0.64 ·
  test_puzzle_board_fit 0.58 · test_save_load_flow 0.31. 나머지 차이는 단계 3 병합분(G·V·F 시험)과 부하.
- 창 W1 = 193,463 ms(14 testcase) — 내 몫 test_puzzle_windowed ≈ 11.4 s, IT-LO-06 퍼즐 5상태 +약 2 s.

## 9. 시연 기록(실제 창 — 화면 잠김 `CGSSessionScreenIsLocked=Yes`, 그래도 `window_can_draw=true`·뷰포트가 그림)

스크래치 시험(`build/scratch/p3h/demo/test_demo_shots.gd`, 커밋 안 함)이 `tools/ci/run_tests.sh --windowed`로 실제 셸 PUZZLE 경로(견본 모듈 engine_lab, 실제 보코 리그)를
돌며 뷰포트 그림을 저장. 창 1900×920(화면 높이로 잡힘 — 논리 1920×1080 Regular를 늘림), 장당 ≤ 300 KB.

| 그림 | 보이는 것 | 크기 |
|---|---|---|
| `evidence/P3/h_01_ready.png` | 퍼즐 준비 — 빈 프로그램, 상태 칩 "블록을 먼저 넣어 줘", 실행·한 단계 비활성 | 147 KB |
| `evidence/P3/h_02_drag.png` | 팔레트 「앞으로 가기」를 실제 마우스 입력으로 끄는 중 — 유령 + 틈 미리 보기(점선) + "여기" 커서 | 155 KB |
| `evidence/P3/h_03_run.png` | 실행 중 — 지금 블록(점프) 별·테두리 강조, 레일 실행 번호 1·2, 보드 발자국 ①②③, 🔒 실행 중, 상태 "실행 중 · 3번째" | 174 KB |
| `evidence/P3/h_03b_success.png` | 성공 — "해냈어!" 배너, 목표 칩 1/1 | 158 KB |
| `evidence/P3/h_04_step.png` | 한 단계(s08 구름) — 반복 머리 옆 꼬리표 "앞으로 가면 구름이 없어서 '예' (박자 2)" ✔(show_step_info), 상태 칩 2줄 "한 단계 · 1번째 / 다음 박자: 구름이 사라져", 박자 칩, [계속] | 177 KB |
| `evidence/P3/h_05_fail.png` | 실패 패널 — "아깝다!" + "보코가 구멍에 빠졌어." + 해 볼 것 + [힌트 보기]·[고쳐 볼게], 구멍 칸 주황 고리, 실행 버튼 "다시 실행" | 184 KB |
| `evidence/P3/h_06_warning.png` | 경고 말풍선(비종료) "높이가 달라. 점프해 볼까?" — 실행은 계속(실행 중 · 2번째) | 162 KB |
| `evidence/P3/h_07_try.png` | ▶ 해 보기(즉시 실행) 블록 4번으로 깃발까지 — "길을 찾았어! 이제 블록으로 프로그램을 만들어 볼까?" 배너, 상태 "둘러보는 중"(성공 아님) | 150 KB |
| `evidence/P3/h_08_pause.png` | 퍼즐 일시정지 메뉴 — 계속하기 · 다시 실행 / 처음 자리로 · 설정 · 메인 메뉴(섬으로·월드맵 없음 — D-061), 목표 칩 1/1 | 136 KB |

## 7. 계약/도구 변경 요청 · Queen 결정 요청 · 정본 요청

| # | 대상 | 무엇·왜 | 제안 |
|---|---|---|---|
| CR-H1 | AR §7.2 · §7.4 S5 | 화면 ↔ PuzzleStage 컨트롤러 연결 시점(N-H01) · CodingEditorScreen 보조 `refresh_run_view()` · SceneManager `SCREEN_ROUTES`·`has_destination` · PauseMenu `leave_items` · BoardPresenter `sync_calls` · BlockEditor 조회 `step_badge_key()` | 단계 6 정본 반영 |
| CR-H2 | UI_UX_SPEC WF-10 | 떠나는 항목 = 목적지 화면이 있을 때만(D-061) · 섬으로 키 `core.ui.pause.to_hub` · 월드맵 = `core.ui.menu.world_map`(같은 뜻 같은 키) | WF-10 표에 한 줄 |
| CR-H3 | CODING_ENGINE §9.4·PERFORMANCE_PLAN §5.7 | `step_info_changed`를 구독하면 디버거가 VM 단계마다 StepInfo(스냅숏 복사)를 만든다 — 화면은 프레임마다 당겨 쓴다(N-H05). P3-M Q-G2 단계 비용 측정에 이 차이를 넣어 볼 것 | 정본에 "화면은 프레임마다 get_step_info" 한 줄 |
| 정본 요청 | GAME_DESIGN §4.2.1 | D-062 — "8×8 + 높이 차 ≥ 3인 iso_default 보드는 Compact 칸 깊이 기준 미달 → top_down·더 작은 보드·높이 차 줄이기"(P4 W1 설계 규칙) | 단계 6 |
| Q-H1 | (보고) P2 그리기 재는 창 suite | 잠긴 화면에서 `test_perf_windowed`·`test_explore_visuals`가 `can_draw=false`로 실패(예전과 같음) — 잠금 풀린 때 Queen 창 실행 | — |
| Q-H2 | (보고) SCN-03(P3-F) | 전체 W1 실행에서 1번 `_ghosts() 0 but was 1`(유령 돌아감 0.2 s + 0.15 s 벽시계) — 단독 재실행 통과. 부하에서의 시간 여유 문제로 보임 | F 소유 시험 — 기다림을 "유령 0이 될 때까지(상한)"로 바꿀지 Queen 판단 |
| 정본 요청 | UI_UX_SPEC §5.6·§6.3·§6.4 | 편집기 안 한 단계 표시 범위(N-H06) — 꼬리표 1개 + 변수 값, 분기 흐림·식 값 말풍선은 다음 | 단계 6 |
