# Phase 3 메모 — P3-J 화면 코드 (단계 6) (작업자 메모, 정본 아님)

> 지시: Queen → P3-J(2026-12-08). 읽은 것: `PHASE3_STEP6_BRIEF.md` §1·§2(D-065)·§3(C6-1~C6-7)·§4.2·§5 · `PHASE3_STEP6_INVENTORY.md`(§2.2 W2 행 · §1 표) ·
> `PHASE3_REVIEW.md`(R-α A2~A6·A9·A10 · R-β B1~B11·B17~B20·B22·B23·B25 · 정본 어긋남 ⑥) · UI_UX_SPEC 0.4.5(§5·§6.2~§6.4·§6.8·§6.15·§7.7·§9.1·§11.2) ·
> AR 0.9.9·CE 0.4.5 · `PHASE3_NOTES_I.md`(C6-1 뜻) · `PHASE3_STEP2_BRIEF.md` §1~§4 · `PHASE3_STEP3_BRIEF.md` §2. 시작 커밋 `565e9fe`.
> main을 세 번 받음: P3-N 정본(`355240a`) · P3-L 정본(`f0f6f4b`) · **P3-I 엔진(`f7353ad` "Merge P3-I")** — C6-1 소비는 그 뒤에 했다(대역·스텁 없음).
> 작업 중 Queen 추가 결정: **Q-N2**(「모두 지우기」 = 잠긴 블록은 빼고 지움 + 시험) · **Q-L1**(설명 문장의 이름 인수 = 아이가 읽는 이름; 목표·실패의
> `item`·`npc` 값 = 메커닉 id → `core.mechanic.<id>.name`, 변수·함수 `name` = 그림 이름 키) · §6.2~§6.4 "조건 블록 누르면 설명"·"직접 스크롤 3초 쉼" = P6,
> "한 단계 첫 코치 말풍선" = P4(이번에 하지 않음).

## 1. 진행

| 단계 | 상태 | 커밋 |
|---|---|---|
| 화면 수정 1(실행 시각화·A2·A4·A5·A6·B1~B7·B18~B23·CR-F2·CR-M1·C6-2·C6-6) | 완료 | `af79e6a` |
| main 받기(P3-N·P3-L 정본 — 문서만) | 완료 | `2e508fa` · `49c1d74` |
| 화면 수정 2(Q-L1 이름 인수 · 실패 패널 첫 줄 · ⋯ 폭 · 판별 시험 · Q-H2 · A9·A10) | 완료 | `b74741d` |
| 시연 그림에서 찾은 결함("함수 안이야") · 팝오버 바깥 닫힘 · 꼬리표 줄바꿈 | 완료 | `3eb091f` |
| 시연 그림 s6_* | 완료 | `a2c3cf3` |
| ⋯ 아이콘 가져오기 배율(첫 CI에서 PB-T02) | 완료 | `8c382e7` |
| P3-I 병합 받기 → C6-1 소비(목표 칩·박자 표현 기준) · 월드 포트 호출 0 | 완료 | `6dcbea2` · `c4c64c6` |
| 변이 43 · headless CI · 창 CI · 문서 R1 | 완료 | §4·§5 |

## 2. 항목 처리

### 2.1 목록 §2.2 W2 행

| # | ID | 처리 | 무엇 |
|---|---|---|---|
| 2 | R-A2(화면 몫) | 완료 | 화면 IDLE = 실행 표시 전부 처음으로(발자국·실행 번호·강조·꼬리표·변수 띠·단위/반복/분기·**「살펴볼 것 n」·명령 수**·실패 패널) + IDLE 동안 디버거를 당겨 그리지 않음(엔진 prepare의 디버거 지움 — P3-I — 과 겹쳐 지킴). 조립 시험 세 길(실패 뒤 오류 프로그램 실행 · 세션 prepare = 일시정지 메뉴 「다시 실행」 길 · 둘러보기 뒤 오류 실행) |
| 3 | R-A3(화면 몫) | 완료(P3-I 병합 뒤) | 편집기·HUD의 `get_world` 호출 **0**(grep): 목표 칩 = `ExecutionDebugger.get_goal_status()`(C6-1 — 표현 기준·해 보기 안 바꿈) · 박자·보코 칩 = 디버거 StepInfo · 구름 파라미터 = `StageSession.cloud_params()` · 처음 보코 칸 = 스테이지 `actor.start` · prepare = 언제나 세션 prepare. R-14 규칙·견본(C6-7)은 P3-K가 켠다 |
| 4 | R-A4 | 완료 | 해 보기 시작에 같은 초기화(명령 수·경고 묶음·배너·실패 패널·편집기 표시) |
| 5 | R-A5 | 완료 | 오버레이 실패 표시의 "세기" 인수 — 둘러보기 실패는 같은 실패 횟수를 바꾸지 않고 처음 실패 모습 |
| 6 | R-A6 | 완료 | 기록 중 ▶ 해 보기 = 방금 넣은 블록(같은 node_id)으로 즉시 실행 프로그램 |
| 9 | R-A9(시험 머리말) | 완료 | `test_screen_hit_areas.gd` 머리말 "스텁" 표현 정정(core 3파일은 P3-I) |
| 10 | R-A10 | 완료(머리 주석) · 보고서 행은 Queen | `test_execution_safety.gd`·`test_screen_hit_areas.gd` VR-2 대역 목록 + ES-T10 「섬으로」 행 "추가 범위 없음" 한 줄 |
| 26 | CR-M1(코드) | 완료(N-J07) | PuzzleStage·화면이 `args.perf_sampler` — tick = 구간 `vm_sim`, 화면 반영 = `editor`, 프레임 실행 기록 수 = VM 단계(하한). SceneManager가 PUZZLE 화면 args에도 표본기 |
| 30 | Q-M4 | 할 일 없음 | 조건(잠금 풀린 W1에서도 그리기 suite 실패) 미충족 — §4 창 CI |
| 66 | N-H06(코드 갈래) | 완료(D-065 이번 범위 다섯) | 아래 B2·B8 |
| 72 | N-V19 | 코드 변경 없음 | Q11 (a) — 정본이 구현을 따름(P3-N) |
| 75 | CR-F2 | 완료 | 새 `presentation/ui/theme/block_styles.gd`(BlockStyles — 9색 바탕·옆면·글자색) · 블록 모습이 이 표를 읽음 · UX-A05가 **코드 값**으로 대비·ΔE를 재고 정본 §7.2 사본과 다르면 실패 |
| 76 | CR-G1 | 코드·데이터 변경 없음 | Q14 (b) — 지금 꼴 유지(DM 예는 P3-L) |
| 77 | Q-H2 | 완료 | SCN-03 고정 벽시계 기다림 5곳 → "유령 0이 될 때까지(상한 5 s)", 기대 그대로 |
| 78 | D063-② | 완료 | = R-β B3 |

### 2.2 R-β · ⑥ · Queen 추가

| ID | 처리 | 무엇 |
|---|---|---|
| B1 | 완료 | 화면 루트 Tab·Shift+Tab 사슬: 상단 바(≡ · 말줄임이면 미션 줄 · 목표 칩 · 미션 · 배움) → 팔레트 → 프로그램 → 제어 바(실행 … 살펴볼 것) → 보드 위(카메라 · 실패 패널 넘친 몸통·단추 · 접힌 칩 · 힌트 카드) → 처음으로. 보이고 켜진 것만, 모달·팝오버 위에서는 끼어들지 않음 |
| B2 | 완료(C6-6) | `BlockEditor.show_variable_values(values)` — 화면이 프레임마다(모드 무관), 끝난 뒤 유지, IDLE = 처음 값. 꼬리표는 한 단계 전용 |
| B3 | 완료 | 꼬리표: ① 머리 오른쪽(프로그램 영역 안, 남는 폭에 줄바꿈, 머리 줄 높이 안일 때) ② 아니면 그 블록 **머리 아래 틈을 열고** 그 틈에(아래 블록·몸통이 내려감). 틈이 보이는 곳 밖이면 한 번 스크롤, 머리가 보이는 곳 밖이면 그리지 않음 |
| B4 | 완료(C6-2 · Q-N2) | 제목 줄 ⋯(N-J01) → 「모두 지우기」 → 확인 대화 상자(그대로 두기 = 기본) → `EditOp.composite` 하나(main 문장 → 함수 정의, **잠긴 블록 제외**) → 되돌리기 1칸 · 지울 것 없음 = 아무것도 안 함(기록 없음) · 실행 중 = 잠금 안내 |
| B5 | 완료(N-J02) | 실패 패널 높이 = min(필요, 상한, 줄 수 있는 높이), 상한 = max(WF-08 R 200·C 176, 머리말·단추 + 문장 첫 줄) — 나머지 몸통 넘김 |
| B6 | 완료 | 3D 움직임 줄이기: 구름 = 박자 시작에 즉시 바뀜 · 상태 튐(1.15)·등 맥박(1.4)·반응 튐(1.12) 없음 · 수집 = 떠오르지 않고 박자 끝에 사라짐 |
| B7 | 완료(+ 안 한 것 N-J08) | 박자 구슬(period개 · 구슬 j = 틱 ≡ j mod period · 있음 = 꽉 찬 원 · 없음 = 점선 원) · 지금 틱 노란 테두리 · 다음 틱 ▶ · 4상태(곧 사라짐 = 점선 네모 + ⏳ · 없음 = 점선 윤곽 · 곧 나타남 = 진한 윤곽). TimedPlatformRule.is_solid만 부름. 박자 = 표현 기준 StepInfo.tick(C6-1) |
| B8 | 완료(이번 범위) | 강조 최소 250 ms ÷ 배속(명령 없는 단계만 · 표시 전용 — N-J03) · 단위 진행 "k/n" · 반복 꼬리 "i/n"·"i번째"·"∞ i번째"(N-J04) · 고른 분기 ✔/✘(N-J05) · 변수 띠(B2). P6로 옮긴 넷은 안 함 |
| B9 | 완료(시험) | 다섯 키(F5·F6·F7·F8·F1)를 키 코드로 만든 진짜 InputEventKey로 — 키마다 자기 단추 신호 하나 |
| B10 | 완료(시험) | 실행 중 강조 = VM이 들어간 문장(순서), 명령 표현 중 최소 시간이 지나면 강조 == 디버거 지금 문장 · 레일 점 모습 = 데이터(그리기와 시험이 같은 값) |
| B11 | 완료(시험) | 움직임 줄이기 켠 경우: PB-T10 함수 안(SV-2 ② ONCE·다시 그리기·소개 중 매 프레임) · 편집기 날아가기 없음 · 성공 배너 색종이·튐 없음 · 3D(B6·⑥) |
| B17 | 완료(시험) | R10 힌트 열린 채 실패 겹침 0 · R15b 해 보기 검증 말풍선 · R21 같은 실패 2회 = 힌트 빛남 · R23 Ctrl/Cmd+Shift+Z = 다시하기 · R18 넘친 몸통 Tab 도달 |
| B18 | 완료 | Compact 미션 줄이 말줄임일 때만 제목 블록 = 단추 → 전문 팝오버(다시 누르기·팝오버·바깥 누르기·Esc = 닫힘) |
| B19 | 완료 | 블록 수 칩 한도 없음 = 🧩 + "블록 n"(`core.editor.counter.plain`) |
| B20 | 완료 | `gameplay.show_step_numbers` 끄면 번호 대신 채운 점 |
| B22 | 완료 | 소개(카메라 1.2 s·목표 반짝임) 동안 BoardFrame 매 프레임 |
| B23 | 완료 | 카메라 맞춤이 바뀌면(카메라 새 신호 `board_fit_changed`) 그림자 거리 다시 |
| B25 | 완료 | 새 시연 그림 §6 |
| ⑥ | 완료 | 움직임 줄이기 소개 반짝임 = 크기 튐 없이 같은 박자 동안 발밑 고정 테두리(깃발·물건) |
| Q-N2 | 완료 | 잠긴 블록 제외 + 시험 "잠긴 블록만 남음 → 되돌리기 1칸으로 전부" |
| Q-L1 | 완료 | 새 `presentation/ui/widgets/name_args.gd`(NameArgs — 한 함수): `item` = 메커닉 id(또는 엔티티 id) → `core.mechanic.<id>.name` · `npc` = 같은 규칙(친구) · `name` = 변수 id → 그 변수의 그림 이름(`label_key`, 없으면 사람이 붙인 이름)·함수 id → `core.func.preset_*`. 화면의 실패·경고 설명(한 곳) + 편집기 검증 말풍선·한 단계 꼬리표. 이름 키는 board·blocks 카탈로그에 이미 있음 — 새 키·변경 요청 없음 |

## 3. 정본과 다르게 한 곳 · 내가 정한 것(N-J)

- **N-J01 ⋯ 자리**: 정본 §4.3·§5.7은 "머리줄 ⋯"이지만 Compact 머리줄(424 — 블록 수 칩·기록하기·↶·↷)에 64 단추 하나가 더 들어가지 않는다(머리줄 최소 폭 ≈ 371 + 76 > 400). 그래서 **"내 코드" 제목 줄 오른쪽 끝**(48×48 편집기 보조 — `ui_aux_target`)에 둔다(Regular·Compact 같은 자리). 제목 줄 폭 = 보이는 프로그램 영역 폭(머리줄이 넘쳐 열이 넓어져도 ⋯가 영역 밖으로 밀리지 않게 — xx Compact에서 찾음). → 결정 요청 D1
- **N-J02 실패 패널 상한**: 상한 = max(WF-08 상한, 머리말·단추 줄 + 문장 첫 줄). Regular는 200 안(머리말·단추 ≈ 164 + 첫 줄 36), **Compact는 ≈ 198 > 176**(머리말 44 + 단추 64 + 간격·여백 + 첫 줄 — s6_06 실측 198). 176으로 자르면 몸통이 11 px라 "보코가 구멍에 빠졌어"가 안 보인다 → 첫 줄은 넘기지 않는다. → 결정 요청 D2(U-UX-19 Compact 값 또는 Compact 패널 배치)
- **N-J03 강조 최소 시간**: 명령 없는 단계(판단·반복 머리·변수)만 250 ms ÷ 배속 붙든다(명령은 표현 동안 이미 보임 — VM이 다음으로 가면 바로 넘김). 대기열 = [아직 못 보인 첫 단계, 마지막 단계] 둘(중간은 버림 — 끝나지 않는 반복에서 뒤처짐이 쌓이지 않게). 한 단계 모드는 붙들지 않음. 시계 = 화면 표시 시계(프레임 delta 누적 — 결정적 시험은 리그 frame(ms)이 같은 ms를 흘림)
- **N-J04 "∞ 5번째"**: 동봉 글꼴에 ∞ 글자가 없다(UX-A11) → 꼬리의 ∞ 그림(forever_cap) + "5번째" 글(`core.editor.loop.nth`)
- **N-J05 고른 분기 ✔/✘**: 판단 머리 끝에 그림 배지(tick·close — 글자 없음, 꼬리표·조건 설명이 글 몫)
- **N-J06 UX-A01 예외 한 줄**: 넘친 실패 패널 몸통(ScrollContainer — R18이 요구한 키보드 초점 때문에 검사기가 "누를 것"으로 셈)이 상한 때문에 64보다 낮다 → `test_screen_hit_areas.gd` SIZE_EXEMPT에 근거와 함께 한 줄(경로 고정 위해 패널 안 줄 이름 `Row`). → 결정 요청 D3(또는 도구 변경)
- **N-J07 CR-M1 VM 단계 수**: 컨트롤러가 tick의 단계 수를 내지 않아 그 프레임의 실행 기록(trace_appended — 보이는 단계·감지) 수를 넣는다(보이지 않는 식 단계는 빠진 하한). → 변경 요청 CR-J3
- **N-J08 B7 안 한 것**: 박자 구슬 툴팁("2박자 있고 1박자 없어" — §6.15 툴팁 행) · 보코가 선 발판이 곧 사라짐일 때 발밑 ⏳ 1회 통통 · 3D 구름 자체가 엷어지는 모습(4상태는 2D 오버레이로 그림). → 결정 요청 D4
- **N-J09 "함수 안이야"(시연 그림에서 찾음)**: VM call_stack은 언제나 "main"으로 시작한다 — 꼬리표·상태 둘째 줄의 "함수 안이야"는 길이 > 1일 때만(전에는 main 기다리기에도 떴다). 시험 + 변이
- **N-J10 이름 인수 번역 시점**: 그릴 때 지금 언어의 이름 글을 넣는다 — 패널이 열린 채 언어를 바꾸면 문장 틀은 바뀌고 이름은 다음 그리기 때 바뀐다
- **N-J11 꼬리표 키**: 꼬리표의 문장 키(`step_badge_key`)는 머리가 스크롤로 보이는 곳 밖이어도 남는다(그림만 안 그림)
- **N-J12 화면 프레임 진입점**: 화면 `_process`의 몸통을 보조 `step_run_view(delta)`로(표시 시계 + 소개 중 매 프레임 + 반영). 퍼즐 리그 frame()이 이것을 부른다. P3-K 벤치(`bench_puzzle.gd`)는 아직 반영 함수를 직접 부른다 → 변경 요청 CR-J1
- **N-J13 보조 이름(정본에 없음 — AR §7.2 보조 목록 후보)**: 화면 `focus_chain`·`step_run_view`·`get_highlighted_node`·`explain_failure` · 편집기 `note_run_step`·`flush_run_progress`·`clear_run_progress`·`run_marks_of`·`clear_program`·`more_menu`·`set_show_step_numbers`·신호 `clear_requested` · 제어 바 `focus_order`·`get_counter`·`get_status_key`·`is_hint_glowing` · 상단 바 `focus_order`·`toggle_briefing`·`close_briefing`·`is_briefing_ellipsized` · 오버레이 `set_tick`·`set_cloud_beads`·`focus_order`·`failure_height_cap`·`is_confetti_playing` · BoardFrame `set_live`·`is_live` · PuzzleStage `is_intro_playing` · BoardPresenter `set_reduce_motion`·`is_sparkle_playing`·`advance_sparkle` · 카메라 신호 `board_fit_changed`

## 4. 실제로 돌린 명령과 결과

| 무엇 | 명령 | 결과 |
|---|---|---|
| 스크립트 전수 로드(여러 번) | `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd`(격리 HOME) | `CHECK files=431 errors=0` |
| 시험 묶음(작업 중) | GdUnitCmdTool `-a res://tests/integration/coding -a res://tests/integration/ui -a res://tests/unit/presentation` 등 | 고친 뒤 모두 통과 |
| headless CI 1(중간) | `tools/ci/run_ci.sh --phase 3`(`a2c3cf3`) | FAIL 4 — ⋯ 아이콘 `svg/scale=1.0`(TX-2 — PB-T02·C4 asset·V2·V5) + R3 창 9 → `8c382e7`에서 고침 |
| **headless CI(최종 코드)** | `tools/ci/run_ci.sh --phase 3`(`c4c64c6`, 깨끗한 트리) | run_id **`20261207T174030Z-c4c64c6-h72p`** · FAIL 1 = **R3만**(`not_executed` = 창 ID 9: ES-T05·IT-LO-06·IT-LO-08·IT-SL-04·SCN-01·SCN-02·SCN-03·UX-A03·UX-A09) · `required_tests.json`: R1 required 428 **missing 0** · `failed` [] · R2 dup 0·orphan 0 · R4 **planned_total 656**(시작 때와 같음) · G1 `dirty=False` · testcase 1053 · C6 476,054 ms(첫 CI 482,121 ms) |
| **창 CI** | `ioreg … CGSSessionScreenIsLocked` = **Yes** → `tools/ci/run_ci.sh --phase 3 --windowed`(`c4c64c6`) | run_id **`20261207T174859Z-c4c64c6-1y0h`** · **R3 pass(not_executed 0 · failed 0)** — P3 창 ID 9개 모두 그려서 통과(UX-A03 행렬 55 s · SCN-03 · ES-T05 · UX-A09 · IT-LO-06 …) · R1 missing 0 · R4 656 · G1 깨끗 · 판정 FAIL 1 = **W1**: 14개 중 P2 그리기 suite 4개(`test_perf_windowed.gd` 2 · `test_explore_visuals.gd` 2)가 "창이 그리지 못함(can_draw=false)" — 잠긴 화면에서 P2 suite만 그리지 못하는 알려진 조건(P3-H Q-H1 · 목록 #30 Q-M4) → **그 넷은 "창 실행 대기"**(잠금 풀린 때 Queen 재실행). W1 166,314 ms |
| 문서 R1 | `python3 docs/_shared/review/r1/run_all.py > <log> 2>&1; echo $?` | **ALL PASS** — exit 0 · checks 192 · passed 192 · findings 0(CRITICAL 0 / MAJOR 0 / MINOR 0) · known-excluded 1(이 메모를 넣은 트리) |
| 변이 | 스크래치 변이 도구(파일 패치 → 그 시험 파일만 GdUnit → 되돌림) | 43/43 잡힘(§5) |
| 시연 그림 | 스크래치 창 시험(`tools/ci/g --windowed --resolution 1920x1080`) | 6장(§6) |

## 5. 변이(판별력) — 고친 결함마다 결함을 다시 넣어 새 시험이 실패하는지(코드는 되돌림 — 스크래치 변이 도구, 시험 파일만 돌림)

43개 모두 잡힘. (처음 5개 — A6·B5·B8-hold·R15b·R21 — 는 변이가 "안 쓰는 변수" 경고 = 컴파일 오류를 만들어 무효 → 경고 없는 꼴로 고쳐 다시 돌려 잡힘)

| 변이 | 결함(다시 넣은 것) | 잡은 시험 |
|---|---|---|
| A2-guard | IDLE에도 디버거를 당겨 그림 | `test_idle_after_failed_validation_shows_no_old_run` |
| A2-warn | IDLE에 「살펴볼 것 n」·명령 수를 안 지움 | 같은 시험 |
| A3-sim | 목표 칩을 세션 월드(시뮬레이션)에서 | `test_goal_chip_follows_presentation_and_ignores_try` |
| A4 | 해 보기 시작에 초기화 없음 | `test_instant_run_start_resets_run_display` |
| A5 | 둘러보기 실패도 셈 | `test_exploration_failures_do_not_count_toward_hint_glow` |
| A6 | 기록 중 해 보기 = 임시 블록 | `test_instant_try_and_record` |
| B1 | Tab 사슬 없음 | `test_tab_chain_reaches_every_area_and_wraps` |
| R18 | 넘친 몸통이 초점을 안 받음 | 같은 시험 |
| B2 | 변수 띠 = 한 단계에서만 | `test_variable_band_shows_values_while_running_and_after` |
| B3 | 꼬리표를 머리 위로 | `test_step_badge_never_covers_other_heads` |
| B4-batch | 묶음 대신 연산 하나씩 | `test_clear_all_confirm_keeps_locked_and_undoes_in_one_step` |
| QN2-locked | 잠긴 블록도 지움(묶음 전체 실패) | 같은 시험 |
| B5 | 상한 없음 | `test_tab_chain…`(몸통 넘침 전제) · UX-A08 `test_puzzle_board_not_covered` |
| B6 | 구름 즉시 바뀜 끔 | `test_reduce_motion_board_has_no_bounces_and_intro_uses_fixed_outline` |
| R6-sparkle | 움직임 줄이기 반짝임 = 크기 튐 | 같은 시험 |
| B7-bead · B7-state | 지금 구슬 한 칸 밀림 · 4상태 → 2상태 | `test_cloud_rhythm_beads_and_four_state_preview` |
| B8-hold | 최소 표시 없음 | `test_highlight_follows_vm_statement_and_holds_decisions` |
| B8-unit · B8-loop · B8-branch | 단위 진행 없음 · 꼬리 늘 n/n · 분기 늘 ✔ | `test_unit_loop_and_branch_progress` |
| R08-hl | 강조가 첫 블록에서 안 움직임 | `test_highlight_follows…` · `test_rail_numbers…` |
| R09-num | 레일 번호 = 실행 횟수 | `test_rail_numbers_and_show_step_numbers_setting` |
| B20 | 번호 설정 무시 | 같은 시험 |
| R11-F6F7 · R12-F1 | 한 단계↔멈춤 뒤바꿈 · 힌트 단축키 끊김 | `test_function_keys_drive_their_own_buttons` |
| R10 | 힌트 열린 채 실패가 위 가장자리 | `test_failure_while_hint_open_does_not_overlap` |
| R13 | 움직임 줄이기에도 색종이 | `test_reduce_motion_success_banner_has_no_confetti_or_pop` |
| R14 | BoardFrame 움직임 줄이기 분기 끔 | PB-T10 `test_puzzle_subviewport_pixel_cap_and_update_policy` |
| R15b | 해 보기 검증 표시 없음 | `test_instant_run_start_resets_run_display` |
| R20 | 움직임 줄이기에도 날아가기 | `test_reduce_motion_tap_add_has_no_flying_ghost` |
| R21 | 힌트 빛남 끔 | `test_exploration_failures…` |
| R23 | Ctrl/Cmd+Shift+Z = 되돌리기 | `test_keyboard_only_editing` |
| B18 · B18-out | 말줄임 단추 숨김 · 바깥 누르기 안 닫힘 | `test_compact_briefing_ellipsis_opens_full_text_popover` |
| B19 · B19b-text | 아이콘 숨김 · 글 없음 | `test_block_counter_shows_icon_and_words` |
| B22 | 소개 중 매 프레임 끔 | `test_board_frame_is_live_during_intro` |
| B23 | 맞춤 바뀜 연결 없음 | `test_puzzle_stage_assembles_tree_adapter_and_board_camera` |
| CR-F2 | BlockStyles 한 색 1 바꿈 | UX-A05 `test_token_contrast_ratios` |
| QL1 · QL1-item | 이름 인수 번역 끔 · 이름 키 틀림 | `test_failure_and_step_texts_show_names_not_ids` · `test_goal_failure_text_names_the_item_in_each_language` |
| N-J09-fn | "함수 안이야" = call_stack 비지 않으면 | `test_in_function_line_only_inside_functions` |

R-β 변이 표(R08~R15b·R18·R20·R21·R23)는 Queen 스크래치 원본을 보지 못해 같은 뜻으로 다시 만들었다(이름 = R-β 번호). P3-K가 원본 도구로 다시 돌릴 때 바뀐 코드(강조 대기열·꼬리표 배치 등)에 원본 패치가 글자 그대로 안 붙을 수 있다 — 위 표의 변이 자리를 참고.

## 6. 시연 그림(실제 창 — 화면 잠김 `CGSSessionScreenIsLocked=Yes`인데 `window_can_draw=true`, 창 1900×920, 스크래치 시험 — 커밋 안 함)

실제 셸(UIManager·테마·글꼴) + coding_editor 화면 + PuzzleStage(실제 보코 리그) + 엔진이 붙은 세션(BoardFixtures 견본 보드). 그림을 직접 열어 확인했다.

| 그림 | 보이는 것 | 크기 |
|---|---|---|
| `evidence/P3/s6_01_step_badge_gap.png` | Compact(1280×720) 한 단계 — 「만약 앞이 막혔나?」 머리 **아래 틈**에 꼬리표 "✘ 앞 칸으로 갈 수 있어서 '아니요'"(위의 변수 바꾸기·아래 오른쪽으로 돌기 머리를 가리지 않음) · 판단 머리 끝 ✘ 배지 · 변수 띠 "칸 수 = 1" · 상태 칩 "한 단계 · 0번째 / 2번 중 1번째" | 246 KB |
| `evidence/P3/s6_02_running_var_loop_branch.png` | 실행 중(0.5배) — 변수 띠 "칸 수 = 4" · 반복 꼬리 "2/3" · 앞으로 가기 칩 "1/2" · 판단 ✘ · 레일 번호·발자국 · 상태 "실행 중 · n번째" | 212 KB |
| `evidence/P3/s6_04_rhythm_beads.png` | 구름 발판 둘(period 4·있음 2, 위상 0·2) 박자 1 — 왼쪽 = 곧 사라짐(점선 네모 + ⏳), 오른쪽 = 곧 나타남(진한 윤곽), 구슬 4개(꽉 찬/점선), 지금 틱 노란 테두리·다음 틱 ▶ · 박자 칩 ⏱ 1 · "한 박자 기다렸어" | 169 KB |
| `evidence/P3/s6_05_clear_all_confirm.png` | ⋯ → 「모두 지우기」 확인 대화 상자 — "블록을 모두 뺄까? / 되돌리기로 다시 가져올 수 있어." [그대로 두기(기본·초점)] [모두 빼기] | 172 KB |
| `evidence/P3/s6_06_compact_failure_panel.png` | Compact 실패 패널(높이 198 = 상한 — N-J02): "아깝다! / 보코가 구멍에 빠졌어." 첫 줄 + 몸통 스크롤 막대 + [힌트 보기][고쳐 볼게] — 보코(구멍 아래)·고리 보임 | 228 KB |
| `evidence/P3/s6_07_focus_control_bar.png` | 프로그램 영역에서 Tab → 제어 바 「실행」에 초점 테두리(키보드 덫 없음 — B1) | 212 KB |

## 7. 변경 요청

- **CR-J1(P3-K — `tests/performance/bench/bench_puzzle.gd`)**: CR-M1로 퍼즐도 `_process`가 계측한다(PuzzleStage `vm_sim`·화면 `editor`, args.perf_sampler). 벤치가 `_process`를 끄고 반영 함수를 직접 부르면 강조 최소 시간의 표시 시계가 흐르지 않는다 → `_process`를 켜 두거나 화면 보조 `step_run_view(delta)`를 부를 것
- **CR-J2(P3-K — R-14 C6-7 규칙)**: `presentation/editor/**`·`presentation/hud/**`의 `get_world` = 0(grep — 이 브랜치 `c4c64c6`) → 병합 뒤 규칙·견본을 켜도 된다. `presentation/puzzle/puzzle_stage.gd` 173행(보드 만들기)은 대상 밖(AR 0.9.9)
- **CR-J3(P3-I/P3-L — 선택)**: 컨트롤러가 tick 하나의 VM 단계 수를 읽기 질의로 내면 CR-M1 "VM 단계/프레임"이 하한이 아니라 정확해진다(N-J07)
- **CR-J4(P3-N — UI_UX_SPEC)**: ⋯ 자리(N-J01) · Compact 실패 패널 상한(N-J02) · "∞ n번째" 표기(N-J04) · B7 툴팁·⏳ 통통·3D 엷어짐(N-J08) — 결정(§8)에 따라 정본 한 줄씩
- **CR-J5(P3-K — `tools/development/ui_check.gd` 선택)**: 넘기는 글 영역(ScrollContainer — 초점만 받는 것)을 "누를 것"에서 빼면 N-J06 예외 줄이 필요 없다
- **(Queen — 보고서)** R-α A10: PHASE3_REPORT 변형 표 ES-T10 「섬으로」 행 "추가 범위 없음"

## 8. 결정 요청

- **D1** ⋯ 자리 = 제목 줄 오른쪽 끝(N-J01) — 승인 / 머리줄(Compact는 기록하기를 ⋯ 안으로 옮김 등 재배치)
- **D2** Compact 실패 패널 상한 176 vs 머리말·단추 + 첫 줄 198(N-J02) — 승인(상한 = max(176, 첫 줄까지)) / 176 엄수(첫 줄도 넘김) / Compact 배치 변경(P6)
- **D3** UX-A01 넘친 몸통 예외 한 줄(N-J06) — 승인 / 도구 변경(CR-J5)
- **D4** B7 남은 셋(툴팁·⏳ 통통·3D 엷어짐 — N-J08) — P6로 / 이번 범위
