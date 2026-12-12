# P6-PA 조사 — Phase 6 게이트·시험·CI (2026-12-13, 읽기 전용 조사)

> **Phase 6 착수 조사 원본**(읽기 전용 조사 작업자 산출 — 게이트·시험·CI). Queen이 대조해 `PHASE6_PLAN.md`를 쓴다. **결정은 `PHASE6_PLAN.md`와 BRIEF가 정본** — 이 문서의 권장안·추정과 다르면 PLAN을 따른다. 줄 번호는 조사 시점(HEAD `ba71c0d` — D-110 커밋) 기준.

- 범위: 시험·게이트·CI 관점만(구조·콘텐츠·작업 분해는 P6-PB 몫). 저장소는 읽기만 했다(Godot 미실행 · git 쓰기 0 · `build/` 안 건드림).
- 이미 정해진 것(다시 묻지 않음 — BRIEF D-110 L136, 커밋 `ba71c0d`): OD-23 = P6도 어린이 플레이테스트 못 함 → REQ-PROC-163 ② "판정 불가" · OD-28 = 꾸미기 23 · 바람방울 32 · OD-10 = 소리 자체 합성 + CC0 · OD-17 = 읽어 주기(OS 음성, 기본 꺼짐) · 쉬어 가기 안내 둘 다 넣음.
- 기계 근거
  - `python3 -I tools/ci/extract_planned_tests.py --repo . --out <scratch>/planned.json` → `PLANNED_TESTS RESULT: PASS total=658 r4=pass`(CE 241 · MS 164 · UX 11 · TP 242). Phase별: P1 118(창 3) · P2 9(창 2) · P3 301(창 4) · P4 217 · P5 9 · **P6 3** · P8 1.
  - `check_required_tests.py <scratch>/run_p6 --phase 6 --repo .`(스크래치 실행 폴더에 `planned_tests.json`만 — XML 없음이라 R3는 의미 없음) → `required=657 missing=3` · `missing_in_source: IT-SL-07, IT-SL-08, SCN-06` · `removed_since_last_gate: []`(비교 = `evidence/P5/20261212T220128Z-4e99025-fzva/planned_tests.json`). 같은 방법 `--phase 5` = required 654 · missing 0(P5 게이트와 같음).
  - 태그 위치는 `check_required_tests.py`의 `scan_sources()`를 그대로 불러 셈(스크래치 스크립트 — 저장소 안 고침). 첫 태그 커밋 = `git log --reverse -S"@test-id <ID>" -- tests`(읽기만).
  - 단계 시간 = P5 게이트 증거 `docs/phase-reports/evidence/P5/20261212T220128Z-4e99025-fzva/run.json`·`summary.md`.
- 표기: **(추정)** = 코드·문서로 확인하지 않은 판단. "fzva" = P5 게이트 run `20261212T220128Z-4e99025-fzva`.

---

## A. 게이트 판정표 — 기준 단위(G-RULE-7)

정본: 원문 §13 Phase 6(ORIGINAL_SPEC L857~873 — 게이트 4줄) → TEST_PLAN §6.2 P6 행 L953~956(REQ-PROC-161~164) · PRD L1040~1043 수용 기준 · UI_UX_SPEC §11.5 P6 행 L1438 · TEST_PLAN §7.2 L1066(MAN-P6-01) · §7.4 L1093 · ARCHITECTURE §13 P6 행 L3297("전체 흐름·저장·예외 상황 검증").
전제(G-RULE-2, TEST_PLAN L898): 커밋된 깨끗한 트리에서 `run_ci.sh --phase 6 --windowed --w2 --rehearsal` → `CI_VERDICT RESULT: PASS`(G1 포함). `tools/development/run_windowed_gate.sh --phase 6`이 그대로 이 명령을 만든다(L27 `--phase ≥ 5`면 `--rehearsal`).

### A-1. 기준별 요구 · 자동/사람 · 지금 있는가

| 게이트 · 기준 | 자동/사람 | 시험 ID · 판정 도구 | 지금 상태 |
|---|---|---|---|
| **161 전체 게임 흐름** ① SCN-06 | 자동 | SCN-06 `test_full_game_autoplay`(TEST_PLAN L593 — headless: 새 게임 → 4개 월드 44스테이지 → 보상·업적·꾸미기 구매·장착 → 저장 → 다시 조립 → 상태 동일) → C6 XML + C8 R1·R3 | **없음**(R1 missing). 꾸미기 구매·장착 화면(`character_status` — UI_UX_SPEC L156)이 아직 없다(`presentation/menus/`에 boot·ending·first_run·main_menu·pause·reward·settings·stage_select·world_map뿐). 그래서 SCN-06은 P6 기능이 생긴 뒤에야 쓸 수 있다 |
| 161 ② MAN-P6-01 | **사람**(작성자 아닌 사람) | 체크리스트 §7.1 양식 → `evidence/P6/MAN-P6-01_<날짜>.md`(E 게이트 — `--evidence`는 코드에 없음, Queen 수작업) | 없음. 증거 칸 "CI·W1·체크리스트"(L953)의 W1은 창 짝을 뜻하는 듯하나 SCN-06 모드는 headless뿐 — 애매(Q-PA-2) |
| **162 진행률 저장** ① IT-SL-07 | 자동 | `test_each_of_seven_items_persists`(L399 — 원문 §11.1 7항목을 게임 흐름으로 하나씩, 표 구동 7행) | **없음**. 7항목 중 "캐릭터 설정"(REQ-SAVE-007 — P6, PRD L509)·"획득 보상"의 꾸미기·수집품이 P6 기능에 기댄다. `SaveData.equipped`(core/domain/save/save_data.gd L36)는 있으나 장착 흐름·바람방울은 코드에 없음(grep `wind_drop|collectible` = core 0) |
| 162 ② IT-SL-08 | 자동 | `test_kill_mid_session_recovers`(L400) — 바깥 하네스 `tests/integration/save/kill_harness.sh` | **없음**. 하네스는 있으나 모드가 `ending`(IT-SL-10)뿐 — L12 "P6 IT-SL-08은 같은 틀에 모드를 더한다", L27이 `ending` 밖 모드를 거부 |
| 162 ③ IT-SL-09·10 | 자동 | tests/integration/save/test_save_load_flow.gd 태그 L364·L417 | 있음(P4, `0da6e4b`) · fzva에서 통과(R3) |
| 162 ④ IT-SM-11 | 자동 | tests/integration/stage/test_stage_mission_flow.gd 태그 L470 | 있음(P4, `1958f7c`) · fzva 통과 |
| **163 UX** ① P4의 ①②(새 화면 포함) — UX-A01~A11 | 자동 | C6(headless 9) + W1(UX-A03·A09 창) · 해상도 = 16:9·16:10·21:9 각 2 + 1280×720 | ID는 모두 있음(P3) · fzva 통과. **새 화면**(보코 상태·배움 노트·보호자 공간 — UI_UX_SPEC L1438)은 화면 표 열거로 들어온다(screen_tour.gd 머리 L10~11 "뒤에 생기는 화면도 자동") — 단 그 화면의 의미 있는 상태는 `states_of()`에 넣어야 잰다(추정) |
| 163 ① — UX-H01~H14 | **사람**(작성자 아닌 어른 1명 이상 · H12는 리뷰어 2명) | UI_UX_SPEC §11.1 L1364~1381 · 객관 몫은 AUTO-UXH(자동 대리 — 통과로 안 셈) | 사람 기록 **한 번도 없음**(P4·P5 모두 "사람 확인 대기" — D-092 · D-109). **UX-H14**(보호자 공간 1분 과제)는 P4에서 P6로 넘긴 것(L1381). **UX-H13 고대비** = 지금 미구현 판정 불가(L1380) — P6에 고대비를 만들면 판정 대상이 된다 |
| 163 ② 어린이 확인 | 사람(어린이) | §7.4 | **판정 불가 확정**(OD-23 · D-110). 진행은 "REQ-PROC-163 ②" 이름 지정 승인으로만(G-RULE-3·6·7). REQ-PLAY-016~020 = 미확인 |
| 163 ③ '상' 문제 0(P4에서 넘어온 것 100 % 해결) | 자동 몫 + 사람 몫 | 결함 기록 `docs/quality/defects/`(TEST_PLAN §8.1·§8.4) · UX-H 문제 목록 · MAN 기록 | **입력 목록이 없다**: `docs/quality/defects/` 폴더 없음 · P4·P5 보고서 §9에 심각도 표시 0(grep) · P4 ④ = "자동 몫 '상' 0 · 사람 몫 대기"(PHASE4_REPORT L42). 사람 리뷰가 없으니 "P4에서 넘어온 '상'"은 아직 모른다 → 자동 몫만으로는 ③을 통과로 못 쓴다 |
| **164 오류·예외** ① ES-T01~T14 | 자동 | C6(+ES-T05 W1) | 모두 있음 · fzva 통과(C-1 표) |
| 164 ② 손상 저장 SD-T14·T15 · IT-SL-05 | 자동 | C6 | 있음(P1) · fzva 통과 |
| 164 ③ 잘못된 모듈 MT-150 · MT-156 | 자동 | C6 | 있음(P4, MT-150 원형은 P5에서 실행) · fzva 통과 |
| 164 ④ 창 크기 변경 ES-T05 | 자동(창) | W1 | 있음(P3, `0418194`) · fzva W1 통과 |

### A-2. 행 판정 예상(G-RULE-7 — 가장 나쁜 기준 값)

| 행 | 자동만으로 닿는 값 | 사람 없이는 | 막는 것 |
|---|---|---|---|
| 161 | ① 통과 가능 | ② MAN-P6-01 = **미실행**("사람 확인 대기") → 행 통과 불가 | SCN-06 작성(꾸미기 상점·장착·업적 화면 뒤) |
| 162 | **통과 가능** | 사람 몫 없음 | IT-SL-07(P6 기능 뒤) · IT-SL-08(하네스 새 모드) |
| 163 | UX-A 몫만 통과 가능 | ① UX-H 미실행 · ② 판정 불가(확정) · ③ 사람 몫 미정 → 행 통과 불가 | 새 화면 UX-A 열거 · 고대비 구현 뒤 H13 · '상' 목록 만들기 |
| 164 | **통과 가능** — 새 ID 0, 지금 모두 통과 | 사람 몫 없음 | 회귀만 막으면 됨(P6 화면·흐름 변경이 ES·SD·MT를 깨지 않게) |

- **사람 없이 통과할 수 없는 행 = 161 · 163.** 162 · 164는 자동만으로 끝난다.
- G-RULE-7 엄밀 읽기: 사람이 안 한 MAN-P6-01·UX-H는 4값 중 "미실행"이다(TEST_PLAN L895). "미실행"은 "판정 불가"보다 나쁜 값이라 판정 불가 승인 뒤에 숨지 못한다(L903). P4 보고서는 이것을 "사람 확인 대기 — 이름 지정 승인 요청"으로 적었다(PHASE4_REPORT L39·L42).
- 선례: P2 D-054 · P3 D-071 · **P4 D-092**(L118 — "REQ-PROC-144 ③ 판정 불가 상태로 진행" + "141 ③ · 144 ②④ 사람 확인 대기는 나중에" 이름 지정) · **P5 D-109**(L135 — 게이트 네 행은 모두 자동, 게이트 밖 사람 몫만 이름 지정으로 미룸). **P6는 P4처럼 게이트 행 안에 사람 몫이 있다** — 이름 지정 승인을 기준 단위로 받아야 한다(예: "REQ-PROC-161 ② MAN-P6-01" · "REQ-PROC-163 ① UX-H01~H14" · "REQ-PROC-163 ② 판정 불가" · "REQ-PROC-163 ③ 사람 몫").
- 누적: P5 §9 사람 확인 대기 = 1~13 + P4에서 넘어온 14~35(PHASE5_REPORT L288~304). P6가 마지막 UX 게이트(원문 §13 — P7·P8에는 UX 게이트 없음)라 여기서도 미루면 릴리스 문서 "알려진 문제"로 간다(G-RULE-3 L899).

### A-3. E 게이트 증거(TEST_PLAN §5.6 L838~840) — P6 보고서에 있어야 할 것

- MAN-P6-01 기록 · UX-H01~H14 기록(문제 목록 + 심각도) · 어린이 플레이테스트 "판정 불가" 줄 + 이름 지정 승인 기록 · MAN-SAFE-01(P6 몫 — 꾸미기·업적 문구 등, L1070) · MAN-BRAND-01(P6 몫, 리뷰어 2명 — L1071).
- 변형 원형 재실행(VR-4) 표: **IT-LO-06 나머지 화면**(L863 "P3·P4·P6") · **UX-A01·A02·A06 변형(원형 P4·P6)**(PHASE3_REPORT L59) — 둘 다 태그가 이미 있어 R 게이트는 못 본다. 행마다 원형 run_id.
- `check_required_tests.py --evidence`는 **여전히 코드에 없다**(인수 `--phase`·`--repo`만 — check_required_tests.py L144~158) → Queen 수작업.
- 측정(기록형 — 게이트 아님): PERFORMANCE_PLAN L681 P6 = 다듬기 뒤 BENCH-01~04 회귀 비교(P3·P4 값 대비 10 % 넘게 나빠지면 조사, M4).

---

## B. 필수 ID 수(`--phase 6`) — `check_required_tests.py`로 계산

| 구분 | 수 | 근거 |
|---|---|---|
| P1~P5 | 654(창 9) | fzva R1 `required=654 missing=0` · R3 `not_executed=0 failed=0` |
| **P6 새로** | **3**: IT-SL-07 · IT-SL-08 · SCN-06(모두 headless) | IT-SL-07·08 = extract_planned_tests.py `PHASE_EXCEPTIONS` L36 · SCN-06 = TEST_PLAN L593 이름 칸 "(P6)" |
| **합계 required** | **657** | 스크래치 재현 |
| 조건부 | 0 보류 — INST-T01·T02(D-018 채택)·RW-T08(끈기 보너스 채택) 모두 `tests/plan_decisions.json` `adopted`, phase 3·4라 이미 필수 | `conditional_pending: []` |
| 창 모드 required | 9(P6 새 창 ID 0) | — |
| 지금 소스에 없는 필수 | **3**: IT-SL-07 · IT-SL-08 · SCN-06 | `missing_in_source` |
| 면제 | 0(`tests/waivers.json` `waivers: []`) | |
| 사라진 ID 경고 | 0(fzva 계획 658 = 지금 658, 더함·뺌 0) | `removed_since_last_gate: []` |
| 태그된 ID | 655 = 필수 654 + TP-SOLVE 1(허용 접두) | 스크래치 스캔 |
| P8 | SD-T24 1(P6 요구 아님) | |

- **R 게이트가 잡지 않는 P6 요구**(ID 수에 안 보임):
  1. IT-LO-06 원형(화면 19종 나머지 — 보코 상태·배움 노트·보호자 공간, tests/ui/test_shell_windowed.gd L15·L199 주석) · UX-A01·A02·A06 원형(새 화면) · UX-A03 창 행렬에 새 화면(163 ①).
  2. P6 기능 자체(업적·꾸미기 상점·장착·바람방울·보호자 공간·배움 노트·소리·튜토리얼 다시 보기·고대비·**읽어 주기·쉬어 가기**)에 계획 ID가 **없다**. 계획 이름 검색(achiev|cosmetic|equip|shop|parent|audio|tts|break …)에 걸린 것은 RW-T11·RW-T12(P4)·SIM/SC 수집(P3)뿐. 기능 검증은 SCN-06·IT-SL-07을 거쳐 간접으로만 요구된다.
  3. D-110으로 들어온 REQ-UI-809(읽어 주기 — PRD L777 "설정을 켜면 미션 문장을 읽어 주고 네트워크 사용 0") · REQ-SAFE-803(쉬어 가기 — PRD L762 "설정한 시간이 지나면 안내가 한 번 나온다(UI 테스트)")은 TEST_PLAN에 시험 줄이 **0**(grep `UI-809|SAFE-803|tts|read_aloud|break_reminder` = 0). 게이트 행은 아니지만 PRD 수용 기준이 시험을 요구한다(Q-PA-3).
  4. "없음을 단언하는" 기존 시험 — P6 기능이 들어오면 일부러 바꿔야 한다(회귀로 오해하지 않게, C-3).

---

## C. 게이트 ID의 위치 · 만든 Phase · 빈 것

### C-1. 있는 것(모두 fzva에서 통과 — 필수 654에 들어 있고 R3 `not_executed=0 failed=0`)

| ID | 계획 Phase | 파일:태그 줄(func 줄) | 첫 태그 커밋 |
|---|---|---|---|
| ES-T01~T04 | P3 | tests/integration/coding/test_execution_safety.gd:68(71) · 105(109) · 160(163) · 197(200) | `faea06e` P3-H(2026-12-07) |
| ES-T05(창) | P3 | tests/ui/test_puzzle_windowed.gd:56(59) | `0418194` P3-H |
| ES-T06~T09 | P3 | test_execution_safety.gd:235(238) · 294(297) · 329(331) · 371(374) | `faea06e` |
| ES-T10 · T11 | P3 | test_execution_safety.gd:419(425) · 649(652) | `faea06e`(T10 원형 = P4 단계 3 `0da6e4b`) |
| ES-T12 | P1 | tests/integration/scene/test_shell_pause.gd:103(104) | `8ad343b` P1-E |
| ES-T13 · T14 | P4 | test_execution_safety.gd:506(509) · 552(556) | `0da6e4b` P4 단계 3 |
| SD-T14 · T15 | P1 | tests/unit/application/save/test_save_manager.gd:100(101) · 166(167) | `9a60244` P1-B |
| IT-SL-05 | P1 | tests/integration/save/test_save_load_services.gd:83(84) | `8f15bd9` P1-B |
| MT-150 · MT-156 | P4 | tests/integration/module/test_module_registry_flow.gd:136(140) · 200(204) | `0da6e4b` |
| IT-SL-09 · 10 | P4 | tests/integration/save/test_save_load_flow.gd:364(367) · 417(420) | `0da6e4b` |
| IT-SM-11 | P4 | tests/integration/stage/test_stage_mission_flow.gd:470(471) | `1958f7c` P4 단계 2 |
| (참고) SCN-04 · SCN-07 | P4 · P5 | tests/scenario/test_w1_playthrough.gd:56(57) · test_w2_w4_playthrough.gd:37(40) | — · `ab99c1e`(2026-12-12) |

- 태그 방식: `func test_` 바로 위 `## @test-id <ID>` 주석 줄(check_required_tests.py L27 `TAG_RE` · L80~83). 표의 첫 숫자 = 태그 줄, 괄호 = func 줄.
- REQ-PROC-164는 **새 ID가 0**이다. P6 일은 "다시 통과"(새 화면·흐름이 이 시험들을 깨지 않게)뿐.

### C-2. 없는 것(P6에 만들 것)

| ID | 계획 줄 | 기댈 것 | 메모 |
|---|---|---|---|
| **SCN-06** | TEST_PLAN L593 | 꾸미기 상점·장착·업적(P6 화면) · 실제 W1~W4 | SCN-04(W1 12, 118 s)·SCN-07(W2~W4, 557 s)과 같은 몸통(화면 단추 `pressed` · 입력 의도 · 편집 연산 — VR-2) 재사용 가능(추정). GdUnit 기본 시험 한도 300 s를 넘으므로 `timeout` 인수 필수(SCN-07 = 1,800,000 ms — test_w2_w4_playthrough.gd L40). P7 REQ-PROC-171이 "SCN-06 3회"를 쓴다(TEST_PLAN L958) → 반복 가능하게 |
| **IT-SL-07** | L399 | 7항목 각각을 **게임 흐름으로** 바꿈(원문 §11.1 L611~619(ORIGINAL_SPEC): 설정·완료 월드·완료 스테이지·획득 보상·경험치·캐릭터 설정·진행 중 미션) | "캐릭터 설정"(장착)·"획득 보상"(꾸미기·업적·바람방울)이 P6 기능 뒤. 저장을 직접 꾸미면 VR-2 위반 |
| **IT-SL-08** | L400 | `kill_harness.sh` 새 모드(지금 `ending`만 — L27) | "플레이 중"의 뜻(허브 · 퍼즐 초안 · 실행 중)을 정해야 함(Q-PA-9) |

### C-3. P6 기능이 들어오면 바꿔야 하는 "없음 단언"

| 파일:줄 | 지금 단언 | P6 |
|---|---|---|
| tests/integration/ui/test_menu_p4.gd:158 | 메인 메뉴에 `Parent`(보호자 공간) 없음 | 보호자 공간 = P6 화면 → 뒤집힘 |
| tests/integration/ui/test_reward_screen.gd:73 | 정의 없는 Core 꾸미기 `core.cos_level5_hat` 카드 안 그림(P6 카탈로그 전) | 카탈로그가 생기면 카드가 그려짐 |
| tests/integration/ui/test_settings_p4.gd:2 | 설정 탭 6(보호자 = P6) | 탭 수·보호자 탭 |
| tests/integration/explore/test_fh_hub.gd:222 | 먼 NPC 클릭 → "가까이 가서 눌러 봐" 토스트(클릭 이동 OD-11 = P6) | 클릭 이동을 만들면 기대가 바뀜 |
| tests/unit/tools/test_uxh_check.gd:10·256·285 | H13 고대비 = `NOT_JUDGED` | 고대비가 테마에 닿으면 판정 대상 |
| tests/unit/tools/test_uxh_check.gd:670 | H05 업적 = HUMAN(업적 토스트 P6) | 토스트가 생기면 자동 몫 |

---

## D. 사람·어린이 몫 — 무엇을 사람 없이 못 넘나

| 항목 | 게이트 기준 | 지금 | 선례·근거 |
|---|---|---|---|
| MAN-P6-01 새 게임 → 4개 월드 → 보상·업적·꾸미기(나눠도 됨, 이어 하기 포함) | 161 ② | 없음. 객관 몫은 자동 대리(AUTO-P4-01 `all_worlds` 870걸음 — D-105·D-107)를 꾸미기·업적까지 넓히면 됨(추정) | D-052: 자동은 "작성자 아닌 사람"을 채우지 않음 |
| UX-H01~H14(작성자 아닌 어른, H12 = 2명) | 163 ① | 사람 기록 0(P4·P5 미룸). UX-H14 = P6 처음. UX-H13 고대비 = P6 구현 뒤 판정 | D-092 ③ · D-109 ④ · UI_UX_SPEC L1380·L1381 |
| 어린이 확인 | 163 ② | **판정 불가 확정** | OD-23(OPEN_DECISIONS L63) · D-110 |
| '상' 문제 0(P4에서 넘어온 것 100 %) | 163 ③ | **기록된 목록이 없다**: `docs/quality/defects/` 없음 · P4·P5 §9에 심각도 0 · OD-04("모든 Phase '상' 0" — L44) 답 칸 비어 있음 · U-TP-05(TEST_PLAN L1165) 미결 | P4 ④ = "자동 몫 '상' 0 · 사람 몫 대기"(PHASE4_REPORT L42) |
| MAN-SAFE-01 · MAN-BRAND-01(P6 몫) | 게이트 행 밖(SAFE-802 · BRAND-016·017) | 사람 | TEST_PLAN L1070·L1071 |
| 읽어 주기 OS 한국어 음성 유무 | 게이트 행 밖(REQ-UI-809) | M4에서만 확인 가능 · Windows = 기기 필요 | UI_UX_SPEC L128 · U-UX-14 L1464 "Phase 6 실기기" |

- 정리: **161 ②, 163 ①(UX-H 몫), 163 ②, 163 ③(사람 몫)** 은 사람 없이는 "통과"가 될 수 없다. 163 ②는 사람이 있어도 어린이가 없어 판정 불가로 끝난다.
- 163 ③의 "P4에서 넘어온 것"은 지금 빈 목록이 아니라 **아직 만들어지지 않은 목록**이다. 사람 리뷰를 안 하면 "100 % 해결"을 주장할 근거가 없다.

---

## E. CI — `--phase 6`에서 무엇이 바뀌나

### E-1. 지금 코드가 `--phase`로 하는 일

- `tools/ci/run_ci.sh` = `ci_pipeline.py` 그대로 부름(L12).
- `ci_pipeline.py`: phase는 ① `BOKO_CI_PHASE` 환경(L110 — 쓰는 곳 tests/unit/tools/test_project_settings.gd뿐, P6 분기 없음) ② C0 G1 경고(L221~224) ③ **CU 단계 `phase ≥ 5`면 언제나**(L42 `GATE_PHASE_G1 = 5` · L148~151) ④ C8 `--phase`(L185~186) ⑤ PR 리허설은 `--rehearsal`일 때(L169~172).
- `judge_ci.py`: `DUE_PHASE`(L34~35) = MODULE_CLI 4 · I18N 1 · SCENE_PERF 2 · ASSET 2 · CU(Core 미변경 검사) 5 · PLUG_REHEARSAL 5 — **P6 항목 없음**. `phase ≥ 5`면 CU1·PR1 필수(L386 · L423 — 단계가 없으면 `not_run` FAIL). G1 = phase ≥ 1 깨끗한 트리(L543).
- `plug_rehearsal.py`: phase는 안쪽 실행의 `BOKO_CI_PHASE`로만(L224·L243).
- `run_windowed_gate.sh`: `--phase N`(L21) · N ≥ 5면 `--rehearsal`(L27) · 화면 잠김·더러운 트리 검사(L28~37).
- **결론: `--phase 6`이 `--phase 5`와 다른 점은 C8 required 654 → 657뿐이다.** 새 판정 검사·새 단계는 필요 없다(필수 변경 0).

### E-2. G-3 리허설(PR)은 P6에도 필수인가 — **예**

- 코드: `DUE_PHASE["PLUG_REHEARSAL"] = 5` → `--phase 6`에서 PR 단계가 없으면 PR1 FAIL(judge_ci.py L421~428). 정본: TEST_PLAN §4.1 PR 행 "`--phase ≥ 5`면 필수". `run_windowed_gate.sh` L27도 자동으로 붙인다.
- 값: P6는 Core를 크게 바꾼다 → "Core를 안 고치고 월드를 꽂을 수 있다"가 P6 변경 뒤에도 유지되는지 보는 유일한 검사(권장 = 유지 — Q-PA-6).
- 주의: 리허설은 C6를 5번째 월드(`sky_garden`)를 넣고 **한 번 더** 돈다. P6 새 시험(SCN-06·업적·꾸미기·IT-SL-07 등)이 "등록된 모든 월드"를 열거하면 5번째 월드에서 결과가 달라져 PR1 diffs가 생긴다. P5 규칙대로 **출시 월드 목록(`content_rules.json` `release_worlds` — SCN-07이 `TestModuleRoots.release_worlds()`로 씀) 기준 + 표에 없는 월드 = 경고**로 만들어야 한다(P5 D-100·D-106이 실제로 잡힌 사례).
- 예제 모듈 `docs/module-system/examples/sky_garden/`이 P6 스키마 변경(예: 꾸미기·업적 정의 필드)을 못 따라가면 PR1 + MT-163이 깨진다(추정).

### E-3. CU1(G-1·G-1′)이 P6에 거는 조건

- `phase ≥ 5`면 CU가 언제나 돌고, `since`(= P5 시작 `beddddf…`) 뒤 **first-parent 커밋 중 `modules/`를 바꾼 것이 선언된 병합이 아니면 `undeclared` FAIL**(check_core_untouched.sh L22~25 · L150~164, 목록 `tools/ci/check_core_untouched.json`).
- P6에 `modules/`를 건드릴 후보: W4 s12 다시 만들기(D-109 ⑤) · W1 음악·앰비언스(PHASE4_REPORT 7절) · NPC 대화 연출 훅 실사용 · `tile_style` 무늬(D-095) · 허브 놀이 요소 · 모듈 문구. → **모듈 수정은 따로 no-ff 병합 + 목록 `mode: modify`(G-1′ — 모듈 밖 경로 0) 한 줄씩.** Core와 모듈을 한 병합에 섞으면 G-1′ FAIL, main에 직접 커밋하면 `undeclared` FAIL.
- Core 쪽 변경(대부분의 P6 일)은 CU1에 걸리지 않는다(모듈을 안 건드리면).

### E-4. SCN-06 비용 · 게이트 시간(추정)

fzva 실측: 전체 81분(22:01:28Z → 23:23:03Z) · C6 2,048.4 s · PR 2,079.7 s · W1 576.0 s · W2 159.8 s · 나머지 ≈ 33 s. 한도(ci_pipeline.py L40~41): C6 9,900 · PR 11,000 · W1 3,000 · W2 1,500.

| 단계 | fzva → P6 추정 | 근거 |
|---|---|---|
| SCN-06 하나 | — → **약 700~800 s** | SCN-04 118 s(W1 12) + SCN-07 557 s(W2 184 · W3 141 · W4 232 — PHASE5_NOTES_I L72~74·L105) = 675 s + 첫 실행·오프닝·상점·장착·업적 화면·다시 조립 몇십 s. 한 저장으로 44 스테이지를 이어 돌면 길어질 수 있음(추정) |
| C6 | 2,048 → **약 2,850~3,100 s**(한도의 29~31 %) | + SCN-06 + IT-SL-07·08(하위 프로세스 하네스 — IT-SL-10 꼴) + P6 기능 시험 몇백 s |
| PR | 2,080 → **약 2,900~3,150 s**(26~29 %) | 안쪽에서 C6를 한 번 더(SCN-06 포함) |
| W1 | 576 → **약 620~700 s**(21~23 %) | UX-A03·IT-LO-06 창 순회에 새 화면 몇 개(보코 상태·배움 노트·보호자 공간·쉬어 가기 카드) |
| W2 | 160 → 160 | 대표 6화면 고정(UI_UX_SPEC §11.2) — 바꾸지 않으면 그대로 |
| 게이트 전체 | 81분 → **약 105~115분** | 전체 상한 없음(TEST_PLAN §4.1 "단계 타임아웃 합") |

- 한도는 지금도 충분하다(모두 31 % 안쪽 — "50 % 넘으면 원인부터" 선 아래). 다만 "실측 × 5" 규칙(D-106 3표본 최대 × 5)을 지키면 P6 끝에 C6 ≈ 15,000 s · PR(안쪽 합) ≈ 16,000 s로 다시 정해야 한다(Q-PA-8).
- W2는 주 모니터 **2560×1440 이상**에서만 통과한다(D-108 — 1회차 1920×1080에서 W2만 FAIL). `run_windowed_gate.sh`에 이 검사가 없어 ~2시간 실행이 끝에서 W2 하나로 버려질 수 있다(Q-PA-7). 같은 파일 L69 안내문 "W1 한도 2900 s"는 지금 3000 s와 어긋남(문구만).

### E-5. 고쳐야 할 것 / 하면 좋은 것(도구)

| 무엇 | 필수? | 내용 |
|---|---|---|
| `kill_harness.sh` 새 모드 | 필수(IT-SL-08) | L27이 `ending`만 받음. 같은 틀(격리 HOME · SIGKILL · 다시 실행 · 대조 C)에 "플레이 중" 모드 |
| SCN-06 시험 한도 | 필수 | `timeout` 인수(SCN-07 1,800,000 ms 참고 — 2,400,000 ms 정도, 추정) |
| `run_windowed_gate.sh` 주 모니터 크기 사전 검사 | 권장 | ≥ 2560×1440 아니면 시작 전에 `WAITING reason=display_too_small` |
| CI 한도 재측정 | 권장 | P6 끝 3표본 → 최대 × 5(D-106 방식), TEST_PLAN §4.1·ci_pipeline.py·run_tests.sh·plug_rehearsal.py 같은 커밋 |
| 읽어 주기 플랫폼 포트 | 필수(구조 규칙) | `DisplayServer.tts_*`를 presentation에서 부르면 C3 L1 R-16 위반(layer_check_core.gd L752~759 · layer_rules.json L204) → 플랫폼 포트 + 시험용 가짜. 네트워크 0은 R-12가 이미 본다 |
| 음악·효과음 출처 | 이미 있음 | `assets/THIRD_PARTY.md` 대장 검사(test_project_settings.gd L120~136 · test_core_sfx_keys.gd L49) — CC0 음악도 여기에 걸린다 |
| W3 성능 스모크 | 선택 | 아직 없음(TEST_PLAN §4.1 W3 행) — P6 BENCH 회귀 비교(PERFORMANCE_PLAN L681)는 측정 기록으로 따로 |

---

## F. 문서에서 "P6"라고 적힌 것 중 게이트가 기대는 것(한 줄씩)

- TEST_PLAN L139 — I4 IT-SL-01~12: "07·08은 P6 — REQ-PROC-162".
- TEST_PLAN L166 — X6 실행 안전(ES-T01~T14) "P3 / P6"(REQ-PROC-164).
- TEST_PLAN L172 — X12 SCN-01~06 "P2~P6"(SCN-06 = REQ-PROC-161).
- TEST_PLAN L399·L400 — IT-SL-07·08 "(P6)".
- TEST_PLAN L593 — SCN-06 "(P6)" 정의.
- TEST_PLAN L863 — IT-LO-06 원형 재실행 "P3·P4·P6"(화면 19종 나머지).
- TEST_PLAN L945 — REQ-PROC-144 ② "UX-H14 = P4 해당 없음 … P6 게이트 REQ-PROC-163에서 판정".
- TEST_PLAN L953~956 — P6 게이트 네 행.
- TEST_PLAN L958 — P7 REQ-PROC-171 "전체 흐름 반복(SCN-06 3회)"(SCN-06을 P7이 다시 씀).
- TEST_PLAN L976 — §6.3 "REQ-PROC-163 ② 어린이 확인 = 판정 불가".
- TEST_PLAN L1066 — MAN-P6-01(작성자 아닌 사람).
- TEST_PLAN L1070·L1071 — MAN-SAFE-01(P4·P5·P6) · MAN-BRAND-01(P4·P6).
- TEST_PLAN L1093 — §7.4 대리 점검은 어린이 확인을 대신하지 않음 · '상' 문제는 163 ③에 들어감.
- TEST_PLAN L1100 — §7.5 MAN-P6-01 자동화 못 하는 사유(SCN-06이 기술적 완주).
- TEST_PLAN L1136·L1165 — '상' 결함 0을 모든 Phase로(제안 U-TP-05, 미결).
- UI_UX_SPEC L128 — 읽어 주기: "Phase 6 실기기 확인, 음성이 없으면 버튼 숨김".
- UI_UX_SPEC L156·L160·L167·L168 — 새 화면 `character_status`·`learning_guide`·`parent_corner`(P6) · 오버레이 `break_reminder`(P1~P6).
- UI_UX_SPEC L1087·L1229 — 고대비 모드 = P6(UX-A05 ≥ 7:1).
- UI_UX_SPEC L1380 — UX-H13 고대비 = 미구현(P6) 판정 불가.
- UI_UX_SPEC L1381 — UX-H14 보호자 공간 = P6 게이트에서 판정.
- UI_UX_SPEC L1438 — §11.5 P6 행(① 새 화면 포함 ② 판정 불가 ③ '상' 0).
- UI_UX_SPEC L447·L1472 — Compact 두 줄 제어 바 재검토 "P6·P7"(UX-A03 `xx` 예외 줄과 연결).
- UI_UX_SPEC L1464 — U-UX-14 읽어 주기 OS 음성 = 사용자 · Phase 6 실기기.
- PERFORMANCE_PLAN L421 — 예산 위반은 P2~P6 경고(P7부터 실패).
- PERFORMANCE_PLAN L681 — P6 BENCH-01~04 회귀 비교(M4 기록).
- PERFORMANCE_PLAN L733 — OPT-8 화면 밖 처리 중지 "P2 / P6 / P7"(LK-T07).
- PRD L1040~1043 — REQ-PROC-161~164 수용 기준.
- PRD L762·L777 — REQ-SAFE-803 · REQ-UI-809 수용 기준(시험 요구, D-110으로 채택).
- PRD L1066 — P6 담당 REQ 25개(SAVE-007 · PROG-008~010 · PLAY-006 · UI-809 · SAFE-803 등).
- ARCHITECTURE L3297 — §13 P6 행(업적·꾸미기·사운드·튜토리얼 다시 보기·힌트 UI·Learning Guide·보호자 공간·NPC 대화 연출 훅 실사용).

---

## G. 위험 · Queen에게 묻는 것(각각 권장안)

### G-1. 위험

1. **163 ③ 근거 목록 없음** — '상' 문제를 적은 곳이 없다(defects 폴더 없음 · 보고서 심각도 0). 게이트 때 "P4에서 넘어온 것 100 % 해결"을 쓸 수 없다.
2. **사람 몫이 게이트 행 안에 있다**(161 ② · 163 ①③) — P5와 달리 자동 PASS만으로 행 통과 불가. P6가 마지막 UX 게이트라 미루면 릴리스 "알려진 문제"로.
3. **SCN-06·IT-SL-07이 P6 기능 맨 끝에 묶인다** — 상점·장착·업적·바람방울이 다 들어와야 쓸 수 있다. 늦게 쓰면 게이트 직전 실패 위험.
4. **리허설·출시 목록**: P6 새 시험이 등록 월드를 열거하면 PR1 diffs(P5 D-100·D-106과 같은 꼴).
5. **CU1 undeclared**: P6 모듈 수정을 Core 병합에 섞거나 main에 직접 넣으면 게이트 CU1 FAIL.
6. **게이트 시간 ~2시간 · 2560×1440 모니터 · 화면 잠김 0** — 한 번 실패하면 다시 2시간.
7. **"없음 단언" 시험 6곳**(C-3)이 P6 기능과 함께 깨진다 — 작업자가 기대를 지우는 것과 회귀를 구분해야 한다.
8. **R 게이트가 P6 기능을 보지 않는다**(계획 ID 3개뿐) — 기능이 빠져도 R은 통과한다.

### G-2. 질문

| # | 질문 | 권장안 |
|---|---|---|
| **Q-PA-1** | SCN-06 모양: 한 저장으로 새 게임부터 44 스테이지를 이어 도나, SCN-07처럼 월드마다 시작 저장을 만드나? | **한 저장으로 이어서**(새 게임 → 끝 → 상점 구매·장착 → 업적 확인 → 저장 → 다시 조립 → 상태 비교). 셸을 월드마다 새로 띄우려면 실제 저장 → 다시 조립으로만(그 자체가 저장 검사). 월드 목록 = `release_worlds`(리허설 5번째 월드 무시). 저장 = 테스트 루트의 실제 `FileSaveStorage`(IT-SL-01 꼴 — P7 "SCN-06 3회" 재사용). `timeout` 인수 2,400,000 ms(추정) |
| **Q-PA-2** | 161 증거 칸 "CI·W1" — SCN-06에 창 짝이 필요한가? | **새 창 ID는 만들지 않는다**(계획 모드 = headless). MAN-P6-01의 객관 몫은 자동 대리 점검(`all_worlds` 대본을 상점·장착·업적까지 — AUTO-P6-01, 창)으로 기록하고 통과로 세지 않는다(D-052) |
| **Q-PA-3** | P6 기능(업적·꾸미기 상점·장착·바람방울·보호자 공간·배움 노트·고대비·읽어 주기·쉬어 가기)에 계획 ID를 더하나? | **더한다 — 작게**. 최소: REQ-SAFE-803(PRD "UI 테스트") · REQ-UI-809(가짜 플랫폼 포트로 "켜면 읽음 · 음성 없으면 버튼 숨김 · 네트워크 0") · 꾸미기 구매·장착 · 업적 달성·토스트. P5 선례(MT-165 · SCN-07 — D-095 · D-102). 늘어난 수는 TEST_PLAN §3.0·합계·`--phase 6` required에 반영(P6-PB와 맞출 것) |
| **Q-PA-4** | 163 ③ "'상' 0 · P4에서 넘어온 것 100 %"의 목록은 어디서? | **P6 단계 0에 목록을 만든다**: `docs/quality/defects/`(TEST_PLAN §8.1) 또는 PHASE6 문제 표 — P4 §9 · P5 §9 항목과 자동 대리 점검 발견을 Queen이 심각도(§8.2)와 함께 옮김. 자동 몫은 0으로 판정, 사람 몫은 "사람 확인 대기"로 따로. 사람 리뷰 없이 ③을 "통과"로 쓰지 않는다 |
| **Q-PA-5** | 사람 몫(MAN-P6-01 · UX-H01~H14 · UX-H14 · MAN-SAFE-01 · MAN-BRAND-01)을 이번엔 실제로 할 수 있나? | **P6 착수 때 사용자에게 한 번 묻는다**(D-052 이후 "나중에"가 다섯 Phase째 · P6가 마지막 UX 게이트). 못 하면 게이트 보고서에 기준 단위로 "미실행(사람 확인 대기)"·"판정 불가"를 나눠 적고 이름 지정 승인(D-092 꼴): "161 ②" · "163 ①(UX-H)" · "163 ②(판정 불가 — D-110)" · "163 ③ 사람 몫" |
| **Q-PA-6** | `--phase 6` 게이트에 G-3 리허설(PR)을 그대로 둘까? | **둔다**(코드·TEST_PLAN 모두 `≥ 5` 필수 — 빼려면 도구·정본 변경 = 축소). P6 새 시험은 "출시 목록 기준 + 표에 없는 월드 = 경고" 규칙을 작업 지시에 넣는다. 예제 `sky_garden`이 P6 스키마 변경을 따라가는지 첫 단계에서 확인 |
| **Q-PA-7** | W2 모니터 조건(D-108)을 도구로 막을까? | **막는다**: `run_windowed_gate.sh`가 시작 전에 주 모니터 ≥ 2560×1440을 확인하고 아니면 `WAITING`(화면 잠김 검사와 같은 꼴). L69 안내문 2900 → 3000도 같이 |
| **Q-PA-8** | CI 한도를 언제 다시 정하나? | 지금 값으로 충분(추정 31 % 안쪽). **P6 끝(게이트 전) 3표본 → 최대 × 5**(D-106 방식 — C6 ≈ 15,000 s · PR 안쪽 합 다시 계산). 줄이는 개정은 없음 |
| **Q-PA-9** | IT-SL-08 "플레이 중 강제 종료"의 지점은? | `kill_harness.sh`에 모드 하나(예: `mid`) — 저장 로그 줄을 기준으로 정해진 세 지점(허브 걷기 중 · 퍼즐 초안 저장 직후 · 실행 중)에서 SIGKILL → 다시 실행: 불러오기 `loaded`(복구·새로 만듦 아님) · 손상 보관 0 · 마지막 확정 상태 = 대조 실행. 시험 함수 하나(ID 하나) 안에 세 갈래 |
| **Q-PA-10** | P6 모듈 수정(W4 s12 · W1 음악 · NPC 대화 훅 · `tile_style` · 허브 놀이 요소)을 어떻게 병합하나? | **모듈만 바꾸는 가지 → no-ff 병합 → `check_core_untouched.json`에 `modify` 한 줄**(G-1′). Core 쪽 가지와 섞지 않는다. 순서는 Core 먼저(새 필드 = Core) → 모듈 수정 |
| **Q-PA-11** | OD-04("모든 Phase '상' 결함 0")는 답이 비어 있다(OPEN_DECISIONS L44) — P6에서 정하나? | 163 ③이 P6에 이미 '상' 0을 요구하므로 **P6에는 영향 없음**. 묻는다면 P7 착수 때(권장 = 넣음, 제안 U-TP-05) |
| **Q-PA-12** | 읽어 주기 실제 음성 확인은 누가·어디서? | M4(macOS) 한국어·영어 음성으로 작성자 측 확인 기록 + **Windows 음성 = 사람 확인 대기**(U-UX-14 — 기기 필요). 시험은 가짜 포트로 결정적으로(headless는 말하지 않음 — 추정) |

---

## 부록 — 이번 조사에서 돌린 명령(모두 읽기 전용 · 스크래치 출력)

- `python3 -I tools/ci/extract_planned_tests.py --repo . --out <scratch>/planned.json`
- `python3 -I tools/ci/check_required_tests.py <scratch>/run_p{5,6} --phase {5,6} --repo .`(스크래치 폴더에 `planned_tests.json` 사본만 — `required_tests.json`도 스크래치에 생김)
- 스크래치 스크립트가 `tools/ci/check_required_tests.py`의 `scan_sources()`를 불러 태그 위치를 셈(저장소 쓰기 0)
- `git log --reverse -S"@test-id <ID>" -- tests`(첫 태그 커밋 — 읽기만) · `git log --oneline` · `git status --short`
- `docs/phase-reports/evidence/P5/20261212T220128Z-4e99025-fzva/{run.json, summary.md, required_tests.json, planned_tests.json}` 읽기
