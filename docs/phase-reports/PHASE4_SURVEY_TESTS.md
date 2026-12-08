# P4-PA 조사 — Phase 4 게이트·시험 배정·CI (2026-12-08, 읽기 전용 조사)

> **Phase 4 착수 조사 원본**(읽기 전용 조사 작업자 산출 — 게이트·시험 배정·CI, 2026-12-08). Queen이 대조해 `PHASE4_PLAN.md`를 썼다. **결정은 `PHASE4_PLAN.md` 부록 C(D-074)가 정본** — 이 문서의 권장안·추정과 다르면 PLAN을 따른다. 줄 번호는 조사 시점 기준.

- 범위: 시험·게이트·CI 관점만(구조 설계·작업자 분해·W1 콘텐츠 설계는 P4-PB 몫). 저장소는 읽기만 했다.
- 기계 근거: `python3 -I tools/ci/extract_planned_tests.py --repo . --out <scratch>/planned.json` → `PLANNED_TESTS RESULT: PASS total=656 r4=pass`(CE 241 · MS 163 · UX 11 · TP 241). P4 = **217**(MT 155 · ST 10 · RW 18 · IT-SM 11 · IT-MR 5 · IT-SL 2 · IT-LO 1 · LK 3 · ES 2 · SCN 2 · CT 8), 창 모드 0, 조건부 1(RW-T08 pending).
- 기존 시험 대조: `check_required_tests.scan_sources()`를 그대로 불러 태그를 셌다 — 태그된 ID 428개, **P4 ID에 붙은 태그 0**, 배치 문제 0, 고아 0. MT 태그는 MT-067(P1, `tests/unit/domain/module/test_semver.gd`) 하나뿐.
- 산출물: `PHASE4_SURVEY_IDS.tsv`(217행 + 머리 1행 — 8열: id · 출처(문서 §·줄) · func · mode · 제안 파일 · 영역 태그 · 필요한 제품 기능 · 기존 태그), 이 문서, 생성기 `gen_ids.py`·원자료 `planned.json`·`p4_raw.tsv`.
- 표기: **(추정)** = 코드·문서로 확인하지 않은 판단. 줄 번호는 조사 시점(2026-12-08) 파일 기준.

---

## A. 게이트 판정표 — 기준 단위(G-RULE-7)

정본: 원문 §13 Phase 4(ORIGINAL_SPEC L815~836) → TEST_PLAN §6.2 REQ-PROC-141~145(L908~912) · UI_UX_SPEC §11.5 P4 행(L1343) · TEST_PLAN §6.3(L938~)·§6.4(L955~)·§7.2(L1021~)·§7.3(L1039~)·§7.4(L1049~). 모든 행의 전제 = **G-RULE-2**(L864): 커밋된 깨끗한 트리에서 `tools/ci/run_ci.sh --phase 4 --windowed` → `CI_VERDICT RESULT: PASS`(G1 포함).

### A-1. 기준별 요구

| 게이트 · 기준 | 요구 ID · 도구 · 문서 | 자동 대리 점검(D-052) 가능? | 사람만 할 수 있는 몫 |
|---|---|---|---|
| **141 처음부터 끝까지** ① SCN-04 headless | `tests/scenario/` + `ScenarioDriver`(없음 — 새로) · 새 저장 → W1 s01~s12 ★3 기준 해답 → 월드 완료·W2 열림 · 막힘·BokoLog ERROR 0(TEST_PLAN §3.14 L591) | 자동(R1·R3) | — |
| 141 ② SCN-04 창 모드 1회 | 계획 표 "headless + 창 1회"(L591)·§6.2 L908. **추출기는 headless만 요구**(이름 칸에 `(창 모드)` 없음 → mode=headless) — 창 1회는 R 게이트가 잡지 않는다(질문 E-4) | 자동(W1, ID 없는 짝 시험 또는 별도 ID) | — |
| 141 ③ MAN-P4-01 사람 1회 수동 플레이 | TEST_PLAN §7.2 L1030 — **작성자 아닌 사람**, 기준 해답을 보지 않고 손으로, 막힘·크래시·이상 동작 기록(§7.1 양식, `evidence/P4/MAN-P4-01_<날짜>.md`) | **객관 몫만** — 아래 AUTO-P4-01(창 모드 GUI 봇: 실제 입력 경로로 메뉴→월드맵→허브→NPC→미션→퍼즐(블록을 팔레트 탭/끌기로)→실행→보상→다음, 크래시·ERROR·전환 막힘·끼임·화면별 그림). P2 `tools/development/auto_playcheck/**`(pc_input·pc_nav·pc_core·playcheck_driver·run_playcheck.sh·analyze_playcheck.py)와 SCN-03의 `Viewport.push_input` 입력 방식을 재사용(추정 — 지금 봇은 탐험 허브 물리 전용, 퍼즐 GUI 대본은 새로) | "기준 해답을 보지 않고" 이해해서 푼다 · 어디서 헷갈렸나 · 난이도 곡선 · 재미 — **작성자 아닌 사람**(자동 봇은 작성자 측이라 이 조건을 채우지 못함 — P2 REQ-PROC-122·123 선례, PHASE2_REPORT §2) |
| 141 ④ `adventure_island` FULL PASS | MODULE_SYSTEM §9.5 표(L1408~) — C5 `check_modules.sh --all --profile full`(P4엔 모듈 = W1 하나라 `--all` PASS = W1 FULL PASS) · 판정 M1~M7(judge_ci.py `check_m`) · **CLI 없음**(`tools/module_validator/`에 `.gitkeep`만 — D-3) | 자동 | — |
| 141 ⑤ CT-T01~T08 W1 몫 | `tests/module/test_content_rules.gd` + 표 `tests/module/content_rules.json`(§3.15 L596~609) | 자동 — 단 CT-T03·T07·T08은 P4에 원형 성립 곤란(E-5) | — |
| **142 핵심 미션 완료 가능** ① | W1 예시 미션 유형(PRD REQ-WORLD-006 L349: 보물 s03 · 다리 s07 · 장애물 s08 · 전달 s09 — adventure_island.md §4.0) 스테이지 전부 **TP-SOLVE** 통과 = C5 F3(`stages_solved`) + C6 `test_reference_solutions.gd`(`@test-id MT-120, TP-SOLVE`) + C7 S1 대조 | 자동 — **S1 ↔ V6 ↔ R3 도구 충돌**(D-2)을 먼저 풀어야 함 | — |
| **143 학습 목표 확인** ① (이 게이트의 판정 기준) | SCN-05: W1 학습 주제 5개(원문 (a)~(e)) ↔ `learning_objectives` 8개(adventure_island.md §2.1 L49~60)·스테이지 ≥ 1 + 완료 기록으로 달성 계산(PRD REQ-PROG-022 L457 — "보여 준다"의 화면 `learning_guide`·`parent_corner`는 P6, UI_UX_SPEC §2.1) | 자동 | — |
| 143 ② 어린이 개념 퀴즈 | **미실시**(D-072 — OD-23 못 함) → REQ-PLAY-019 "미확인". ①을 통과로도 불통과로도 바꾸지 않음(L910) | 해당 없음(대리 점검으로 판정 금지 — G-RULE-6) | 보고서에 "미실시" 줄 |
| **144 UI/UX** ① UX-A01~A11 실패 0 | P3 ID(이미 필수) — **원형 = P4 화면**: world_map · stage_select · mission_panel · reward · first_run · hub HUD · dialogue · cutscene(오프닝) · pause(전체) · settings(전체)(UI_UX_SPEC §2.1). 해상도 = 16:9·16:10·21:9 각 2 + 1280×720(L911, UX-A03 L1295 "P3·P4 게이트 범위" — P3에 이미 7해상도×3배율×3언어×2글자 = 126조합). 실제 W1 12 스테이지로 UX-A08·A10 | 자동(C6 + W1) | 그림 차이(W2 기준 그림 48장 — **도구 없음**, D-7)는 "사람 확인 요청" |
| 144 ② UX-H01~H14 작성자 아닌 리뷰어 | UI_UX_SPEC §11.1(L1270~1287) · TEST_PLAN §7.2 L1037(작성자 아닌 어른 ≥ 1) · E 게이트(§5.6) | **객관 몫 일부**(AUTO-UXH): H01(=UX-A06) · H02(뒤로·일시정지·설정 사각형이 화면마다 같은 자리 — `ui_check` 확장) · H05(§6.14 피드백 행마다 시각 노드 변화) · H06(`expect.success=false` 해답마다 보드·블록·말풍선 3곳 표시) · H07(회색조 휘도 차 — UX-A05 확장) · H08(음소거로 SCN-04) · H09(키보드만으로 AUTO-P4-01) · H10(화면 문자열·노드 목록에 URL·결제·광고 0) · H11(ES-T 계열) · H13(UX-A03 행렬에 움직임 줄이기·고대비·큰 글자 조합) | H03(처음 보는 사람이 말 없이 블록 추가→실행) · H04(톤 — 길이는 UX-A07) · H12(참고 서비스 대조, 리뷰어 2명 = MAN-BRAND-01) · 전 항목의 "작성자 아닌 사람" 조건 자체. **H14 보호자 공간 = P4 해당 없음**(화면 P6 — UI_UX_SPEC §2.1 #17, §11.5 P6 행) |
| 144 ③ 어린이 확인 | 어린이 플레이테스트(§7.4) | **판정 불가 고정**(D-072 OD-23 — 대리 점검으로 바꾸지 않음, G-RULE-6) | 사용자가 **"REQ-PROC-144 ③ — 판정 불가 상태로 진행"을 이름으로 승인**해야 P5(G-RULE-3·7) |
| 144 ④ T1~T6 과제를 막는 '상' 문제 0 | T1~T6 = PRD §7.2(L898: 첫 스테이지 시작 · 블록 추가 후 Run · 실패 후 고쳐서 성공 · Step · Hint · 다음 스테이지) — 어린이 세션 또는 대리 점검에서 나온 문제 전부 | 부분 — AUTO-P4-01이 T1·T2·T4·T5·T6의 기술적 막힘(버튼 못 찾음 = 노드 없음/가림, 전이 안 됨)을 잡을 수 있음. T3(실패 후 고쳐서 성공)은 `expect.success=false` 해답 → 고친 해답 대본으로 | 사람 리뷰(②·MAN-P4-01)가 없으면 ④는 자동 몫만 — 행 판정은 ②가 미실행이면 "미실행"(G-RULE-7 최악값) |
| **145 통합 테스트 통과** | REQ-TEST-008~012 = IT-CE-01~15(P3) · IT-SM-01~11(P4) · IT-MR-01~05(P4) · IT-SL-01~06·09~12(P1·P4 — 07·08은 P6) · IT-LO-01~08(P1·P4) 실패 0, R3 회귀 IT-CE-14·15·IT-MR-05·IT-SM-11·IT-SL-09·10 포함(L912) | 자동 — **VR-4 원형 재실행 포함**(IT-CE-01·15, IT-SL-01·02·03, IT-LO-06 — C절) | — |
| (기록, 게이트 아님) BENCH-05 축약 | PERFORMANCE_PLAN L678 "P4: W1로 BENCH-05 축약 — `world_enter_ms`·`stage_enter_ms` 첫 값, 예산 대조(경고)" · TEST_PLAN §2.1 P1·P2(TEST-019·020 "P4(첫 측정)") · PT-01 첫 판정 `judge_perf.py` = P4(PERFORMANCE_PLAN L169 — 도구 없음) | 자동(M4 참고) | — |
| (P4 Should 체크) MAN-SAFE-01 · MAN-BRAND-01 | TEST_PLAN §7.2 L1035·1036 — SAFE-802(P4·P5·P6) 콘텐츠 적합성 · BRAND-016·017(P4·P6) 리뷰어 2명 | 문자열 금지어 검사로 일부(§7.5 L1069) | 판단 전부 — 사람 확인 대기 |

### A-2. 행 판정 예상(G-RULE-7 — 가장 나쁜 기준 값)

| 행 | 자동만으로 닿는 값 | 막는 것 |
|---|---|---|
| 141 | ①②④⑤ 통과 가능 · ③ "자동 몫 통과 + 사람 확인 대기" | ③ 작성자 아닌 사람 → 사용자 이름 지정 승인 필요(P2 D-054·P3 D-071 선례) |
| 142 | 통과 가능 | D-2 도구 충돌 해소 |
| 143 | ① 통과 가능 · ② 미실시(판정에 영향 없음) | — |
| 144 | ① 통과 가능 · ② 자동 몫 + 사람 확인 대기 · ③ **판정 불가** · ④ 자동 몫 | ③ 이름 지정 승인 "REQ-PROC-144 ③" + ②·④ 사람 몫 승인 |
| 145 | 통과 가능 | VR-4 원형 재실행·W2 의존 ID(E-3) |

### A-3. E 게이트 증거(TEST_PLAN §5.6 L823~825) — 보고서에 있어야 할 것

MAN-P4-01 기록(또는 AUTO-P4-01 + 사람 확인 대기 줄) · UX-H01~H14 기록(또는 AUTO-UXH + 사람 확인 대기) · 어린이 플레이테스트 = "판정 불가" 줄 + 이름 지정 승인 기록 · 개념 퀴즈 "미실시" 줄 · **VR-4 표**(C절 행마다 원형 run_id) · `verdict.json` SHA-256. ※ §5.6은 `check_required_tests.py --evidence`를 적었지만 **코드에 그 옵션이 없다**(L144~158: `--phase`·`--repo`만, 그 밖은 `unknown arg` 종료 2) — E 게이트는 지금 Queen 수작업(D-7).

---

## B. 필수 ID 수(`--phase 4`) — `check_required_tests.py` 코드로 확인

| 구분 | 수 | 근거 |
|---|---|---|
| P1 | 118 | `phase ≤ 4`(L177) |
| P2 | 9 | 〃 |
| P3 | 301(INST-T01·T02 포함 — `plan_decisions.json` `"INST": "adopted"`, 키 = ID에 없으면 접두 `INST`, L174) | 〃 |
| P4 | 216 = 217 − RW-T08 | RW-T08: `conditional` 있음 → 키 `RW-T08`(ID 자체가 decisions에 있음) → `"pending"` → `adopted()` 거짓 → 요구 집합 밖, `conditional_pending`에 보고(L178) |
| **합계 required** | **644** | 같은 계산을 스크래치에서 재현 |
| 창 모드 required | 9(P1 IT-SL-04·IT-LO-06·IT-LO-08 · P2 SCN-01·02 · P3 UX-A03·A09·ES-T05·SCN-03) — P4 새 창 ID 0 | R3은 창 ID를 `gdunit_wnd/` XML에서만 찾음(L191) → **`--windowed` 없이는 R3 FAIL**(not_executed `…(windowed)`) |
| RW-T08 채택 시 | 645 | `tests/plan_decisions.json` `"RW-T08": "adopted"` — 파일 머리 주석 "값을 바꾸는 것은 사용자 결정 기록이 있을 때만" |

- **RW-T14 함정**: TEST_PLAN §3.2 L297 이름 칸은 "(**조건부** — DM-GD-02 채택 시)", §9.1 U-TP-11 L1136도 "RW-T08·T14 pending"인데, 추출기 `CONDITIONAL`(extract_planned_tests.py L41)에는 RW-T14가 없다 → **지금 RW-T14는 필수**(216에 들어 있음). 질문 E-1.
- 면제: `tests/waivers.json` `waivers: []` — 없음.
- 사라진 ID 경고: 최근 증거 `evidence/P3/…/planned_tests.json`(656)과 비교 — 지금 계획 656 그대로면 경고 0.
- R5: `solvability.json` status가 `not_applicable`이 아니면(P4엔 CLI가 있어야 하므로 그렇다) `TP-SOLVE` 태그 함수가 ≥ 1 있어야 PASS(L204~209). TP-SOLVE는 계획 ID가 아니고 허용 접두라 R1 수엔 안 든다.
- PS-T11(P1 ID, `tests/unit/tools/test_project_settings.gd` L196~203): `BOKO_CI_PHASE ≥ 4`면 `tests/module`에 suite ≥ 1 요구 — 지금 `tests/module/`은 비어 있음 → MT 시험이 생기면 자동 해소.

---

## C. 변형 실행 의무(VR-4, TEST_PLAN §5.7 L828~848) — 원형 재실행이 P4인 ID

P2는 변형 표가 없다(PHASE2_REPORT·PLAN에 "변형" 0건). 아래는 PHASE1_REPORT §3(L45~57)·TEST_PLAN §5.7 표(L842~848)·PHASE3_REPORT §3(L53~66)·PHASE3_PLAN 부록 A(L91~101)·시험 파일 머리 주석(`P1/P3 변형 — 원형은 P4`)을 대조한 것.

| ID(Phase) | 지금 파일 · 함수 | 변형이 쓴 견본 | P4 원형에 필요한 것 |
|---|---|---|---|
| IT-SL-01 (P1) | `tests/integration/save/test_save_load_flow.gd` · `test_progress_round_trip_through_rebuild` | 견본 모듈 흐름·초안·설정만(진행 바꾸는 공개 경로 없음 — 기본값끼리만 비교) | W1 s01~s03 기준 해답으로 진행(실제 FileSaveStorage) → 별·코인·XP·미션·업적·통계 동일 — ProgressionService·MissionService·RewardCalculator·평가 사슬 |
| IT-SL-02 (P1) | 같은 파일 · `test_screen_state_restored_on_continue` | 견본 `last_location`·en·배율 1.25(1920×1080) | 「이어하기」 → `adventure_island` 허브·`NpcPip` 마커로 실제 이동(메인 메뉴 「이어하기」·허브 진입 T3). ※ W1 NPC 표(adventure_island.md §2.2)엔 `NpcPip`가 없다(lumi·bau·sol) — 계획 표 입력 문구 정정 필요(E-13) |
| IT-SL-03 (P1, P3에서 퍼즐 몫 원형) | 같은 파일 · `test_draft_restored_on_stage_enter` | P3: 퍼즐 화면 블록 표시 원형, "허브·월드맵 진입 길은 P4"(PHASE3_REPORT L73) | 허브/스테이지 선택 → 퍼즐 진입 경로로 초안 복원 |
| IT-LO-06 (P1, 창) | `tests/ui/test_shell_windowed.gd` · `test_ui_tour_no_raw_keys` | P1 화면 13 + P3 퍼즐 5상태 × ko·en(`presentation/app/debug/ui_tour.gd`) | P4 새 화면(월드맵·스테이지 선택·미션 패널·보상·첫 실행·허브 HUD·대화·컷신 자막·일시정지 전체) 순회 추가 — 나머지(보코 상태·학습 가이드·보호자 공간)는 P6 |
| (암묵) IT-LO-08 (P1, 창) | 같은 파일 · `test_pseudo_locale_xx_no_overflow` | P1 화면 13 상태 | TEST_PLAN §3.8 L419 "화면 19종은 그 화면이 생기는 Phase에 같은 순회로 더한다" — 변형 표엔 없지만 같은 의무(추정) |
| UX-A01·A02·A06 (P3) | `tests/integration/ui/test_screen_hit_areas.gd` | UIManager 화면 표의 지금 화면 + 퍼즐 실제 세션 4상태 | P4 새 화면 열거(화면 표에서 자동 — 화면 등록만 하면 포함). 원형 P4·P6 |
| UX-A03 (P3, 창) | `tests/ui/test_puzzle_layout_windowed.gd` | 지금 화면 + 견본 세션 퍼즐 8상태 × 126조합 | P4 화면 × 같은 126조합 + 실제 W1 스테이지(퍼즐 상태). W1 시간 가장 큰 증가 몫(D-5) |
| UX-A08 (P3) | `tests/integration/ui/test_puzzle_layout.gd` | 견본 8×8 스테이지 + 8상태 | 실제 W1 12 스테이지(보상 미리보기 자리·제목 블록 포함 — UI_UX_SPEC §4.3·§4.4 v0.4.5 "보상 미리보기 P4") |
| UX-A10 (P3) | `tests/integration/ui/test_puzzle_board_fit.gd` | 견본 보드 7 × 해상도 17 + 탐침 hills_8x8 | W1 12 스테이지 × 해상도 17(원형 P4 W1 · P5 전 월드). D-060 `iso_low` W1 점프 스테이지 재측정·D-062 "P4에서 실제 W1 스테이지로 다시 잰다" |
| IT-CE-01·IT-CE-15 (P3) | `tests/integration/coding/test_engine_rig_sync.gd` | `tests/fixtures/modules/p3_engine/engine_lab` 8 스테이지(메커닉 18종·구름) | W1 스테이지 열거 × ★3 기준 해답(IT-CE-15는 속도 1.0·3.0, 30 FPS) — `res://modules/adventure_island` |
| INST-T02◐ (P3) | `tests/unit/coding/test_engine_on_board.gd` · `test_instant_never_succeeds` | "StageResult 없음"이 평가 사슬(ST-1) 부재로 자명 | 평가 사슬(StageEvaluator → StarRater → RewardCalculator → ProgressionService)이 생긴 뒤 즉시 실행 보고서가 StageResult·보상·진행을 만들지 않음을 실제 사슬로 |
| ES-T03 (P3) | `tests/integration/coding/test_execution_safety.gd` · `test_exit_to_hub_during_run` | 목적지 = 메인 메뉴(D-061) | 목적지 = 실제 허브(「섬으로」) |
| ES-T10◐ (P3) | 같은 파일 · `test_pause_menu_leave_completes_transition` | 섬·월드맵 행 → 메인 메뉴(입력 같음), 허브 일시정지 행 없음 | 「섬으로」·「월드맵」 실제 목적지 + **허브 일시정지 → 메인 메뉴** 행(P4) |

- 절차(VR-4): 같은 함수 본문을 원형 입력으로 바꾸고 머리 주석 `P1/P3 변형 — 원형은 P4`를 지운다. P4 보고서 "변형 실행" 표에 행마다 원형 run_id. 없으면 그 게이트 미실행.
- P4가 새로 만들 변형(VR-1, 원형 P5) 후보: E-2·E-3·E-5의 ID(4개 모듈·W2 의존). 머리 주석 `P4 변형 — 원형은 P5`.
- 판단 메모(추정): SCN-01·02(P2, 창)는 "시험 허브 단독·FakeRig"(TEST_PLAN §3.14 L584)로 돌았지만 변형으로 선언되지 않았다 → VR-4 의무는 아님. 실제 W1 허브가 생기므로 AUTO-P2-02·03(auto_playcheck)를 W1 허브에서 한 번 다시 돌리는 것을 권장(게이트 아님).

---

## D. CI·도구 변경 필요

### D-1. `--phase 4` 지원 — 이미 받는다(코드 확인)

- `run_ci.sh` → `ci_pipeline.py parse_args`(L245~)가 `--phase`를 int로 받아 C8에 넘기고 `BOKO_CI_PHASE` 환경 변수로 C6에 넘긴다(L96·L158). 상한 없음.
- `check_required_tests.py`: `phase ≤ N` 일반식(L177). `extract_planned_tests.py`: Phase 상수표(L27~40)에 P4 접두 이미 있음(ST·RW·IT-SM·IT-MR·CT = 4, MT 기본 4·M군 5).
- **`--phase 4`가 바꾸는 판정**: `judge_ci.py DUE_PHASE["MODULE_CLI"] = 4`(L31) → `phase ≥ 4`면 CLI 없음(`validator_not_implemented`)이 **M1~M7 fail + S1 fail**(L379~387·L408~417). 즉 P4 게이트는 **모듈 검증 CLI 완성이 필수**. PS-T11 `tests/module` suite ≥ 1. G1 깨끗한 커밋.
- 결론: 도구 자체는 고칠 것 없이 `--phase 4`를 돈다. 통과하려면 아래 D-2~D-7이 필요.

### D-2. TP-SOLVE를 W1 실제 모듈에 돌리는 경로 — **도구 충돌 있음**

경로: C5 `check_modules.sh --all --profile full --out <run>/module_report.json` → `validate_modules.gd` F3가 모든 기준 해답 실행 → 표식 `stages_solved=12` · C6 `tests/module/test_reference_solutions.gd`(WorldRegistry 열거, `## @test-id MT-120, TP-SOLVE`) · C7 `check_solvability.py`: `modules/*/manifest.json` stage_list 합(12) = CLI `stages_solved` = **suite `test_reference_solutions`의 통과 testcase 수**(L66~76).

충돌(코드로 확인, GdUnit 동작은 애드온 소스로 확인 — 실행은 안 함):
- S1은 그 suite에 **스테이지 수만큼(12) testcase**가 있어야 한다.
- V6(judge_ci.py L200~214)은 suite마다 `<testcase>` 수 = 정적 `^func test_` 수를 요구. 함수 1개가 스테이지를 돌면 XML testcase 1 → S1 실패(1 ≠ 12).
- GdUnit 매개변수 시험(`test_parameters`)으로 늘리면 XML testcase 이름 = `display_name` = `"<func>:<i> (<params>)"`(addons/gdUnit4/src/core/discovery/GdUnitTestCase.gd L118~122, reporter hook L66·L71) → V6(정적 1 ≠ 12) 실패 + R3 키 `(classname, func)`(check_required_tests.py L190~192)로 못 찾아 `not_executed`.
- 지금까지 저장소에 `test_parameters`를 쓴 시험 0 — 한 번도 부딪히지 않았던 조합.
- 권장안: **(b) C7이 testcase 대신 시험이 남긴 줄을 센다** — `test_reference_solutions.gd`가 스테이지마다 `SOLVE_CASE <stage_id> PASS|FAIL` 표식 줄을 표준 출력(C6 로그)에 쓰고, `check_solvability.py`가 C6 로그에서 PASS 줄 수를 센다(V11처럼 로그 파싱). V6·R3 손대지 않음. TEST_PLAN §4.2 S1 문구·§2.2 X2·MODULE_SYSTEM §3.7 L673 "스테이지 하나 = 테스트 케이스 하나"를 같은 커밋에서. 대안 (a) 매개변수 시험 + V6·R3에 `func:` 접두 일치 규칙 — 판정기 두 곳 + SELF 견본 갱신 필요, 동적 열거를 GdUnit 발견 단계에서 해야 해 더 위험(추정).
- MT-110~119는 **다른 suite**(`tests/module/test_solvability.gd` 제안)에 둔다 — 같은 suite면 S1 셈에 섞임(어느 안이든).

### D-3. `adventure_island` FULL PASS 판정 경로 — 지금 빠진 것

| 필요 | 상태 | 근거 |
|---|---|---|
| `tools/module_validator/validate_modules.gd`·`raw_dir_module_source.gd` | 없음(`.gitkeep`만) | MODULE_SYSTEM §9.1 L1333~1339 · `check_modules.sh` L30~35 |
| `modules/adventure_island/**` | 없음(`modules/.gitkeep`만) | P4-PB 몫 |
| 표식 줄 `checks ≥ 157`(M6) | CLI가 코드 표 157개를 "검사함"으로 세야 PASS | judge_ci.py L36·L402 · MODULE_SYSTEM §9.5 M6 |
| `core/data/modules/module_script_rules.json`(`scene_rules`) | 없음 — C0b는 내장 기본값으로 돌고 첫 줄에 적음 | pre_import_check.py 머리 L16~17 · TEST_PLAN §4.1 C0b "P4 데이터" · MT-189 "같은 scene_rules 파일" |
| C0b가 `modules/**`를 처음으로 실제 콘텐츠에 돎 | W1 씬·`.import`·훅 `.gd`(OD-25 3종 — `modules/adventure_island/scripts/`, manifest `scripts` 선언)가 PASS여야 C1 `--import`로 감(FAIL = 중단) | ci_pipeline.py L105~108 |
| C4 `scene_perf_check` 모듈 안 바이너리 | `BINARY_SCENE_UNCHECKED` = 위반 유지 중 — "P4 모듈 보안 규칙과 함께 builtin 경고 / external 거부로 다시 정한다"(PERFORMANCE_PLAN L383, MODULE_SYSTEM U-MS-20). W1이 `.scn`·`.glb`를 쓰면 T1 FAIL | — |
| C2 `check_scripts.gd`가 `tests/fixtures/modules/**/*.gd`(훅 견본·`external_root/side_effect_world/scripts/marker.gd`)까지 로드 | 견본은 "문법상 올바르게·class_name 금지"(MODULE_SYSTEM §12.2) — 로드 부작용은 C2 프로세스 안에서만(추정: C6 표지 판정에 영향 없음). 계층 검사 제외 목록(layer_rules.json L323~325)에 `tests/fixtures/modules/` 없음 → R-규칙에 걸리는지 확인 필요(추정) | — |

증거로 남길 것: C5 로그 `[adventure_island] loaded builtin … errors=0 … stages_solved=12` 줄 + 표식 줄 + `module_report.json`(M4·V9 ④ 신선도).

### D-4. CT-T01~T08 콘텐츠 규칙

- 파일: `tests/module/test_content_rules.gd` + `tests/module/content_rules.json`(TEST_PLAN §3.15 L598 — 값 원천 GAME_DESIGN §4.2.1·§5.1·§6·§7.1·QD-7). R-8 예외 = tests 계층(LC-T08). `res://modules` 열거, 표에 없는 모듈 = 경고 1줄.
- W1 값(adventure_island.md §4.0 L248~266 대조): 보드 3×3~7×6(≤ 8×8 OK) · h 0~2 · 12 스테이지(OD-18 D-072 확정) · s01·s02 `on_goals_met`. CT-T04 `intro_stages`는 "월드 파일 스테이지 표 '역할' 열"에서 옮긴다고 했지만 W1 표엔 **'역할' 열이 없다**(열 = 종류 tutorial/normal/challenge · 개념·새 블록) → 무엇이 도입·연습인지 표 작성자가 정해야 함(E-5).
- P4 성립 문제: CT-T03 "합 = C7 S1"은 W1만이면 12로 성립하나 W2~W4 행을 표에 넣으면 CT-T08 "표 module_id ⊆ 열거한 모듈"이 깨짐 / 안 넣으면 CT-T08 "출시 4개 월드는 모두 표에 있음"이 깨짐 → **CT-T08은 P4에 원형으로 통과 불가**. CT-T07은 W1 자신의 해금 조건이 없고 W2 `world.json`이 없어 공허 통과(검사 0건) 위험(E-5).

### D-5. C6·W1 타임아웃 영향 (추정)

기준: P3 게이트 C6 474.9 s(testcase 1,064) · W1 170.9 s(창 14) — PHASE3_REPORT 0절 L12 · 한도 C6 2,400 s · W1 1,200 s(ci_pipeline.py L27~28, TEST_PLAN §4.1 L690·L695) · 규칙 "실측 × 5"(L703) · GdUnit 시험 하나 기본 한도 300 s(`GdUnitSettings.DEFAULT_TEST_TIMEOUT = 60*5`, project.godot `[gdunit4]`에 덮어쓰기 없음).

| 더해지는 것 | C6 증가(추정) | W1 증가(추정) |
|---|---|---|
| MT 155(견본 소스 검증 대부분 수 ms~수백 ms, FULL probe 씬 로드) | +40~120 s | — |
| MT-194 하위 프로세스 `--import` 2회 + 검사(임시 프로젝트) | +40~120 s | — |
| SCN-04 headless(12 스테이지, InstantPresenter면 빠름 / 실제 씬 흐름이면 느림) | +20~120 s | — |
| SCN-04 창 1회(실제 표현, 12 스테이지 × 속도 3 가정) | — | +120~360 s · **한 시험이 300 s를 넘을 수 있음** → 함수에 `timeout` 인수 필요 |
| IT-CE-01·15 원형(W1 12 × 속도 2 × 30 FPS 모사) | +30~90 s | — |
| IT-MR-03 왕복 10회 · LK-T02 허브↔퍼즐 10회 · IT-SM·IT-SL·ES | +30~90 s | — |
| UX-A01·02·06·08·10 원형(새 화면·W1 보드) | +10~40 s | — |
| UX-A03 원형(새 화면 ~10 상태 × 126조합) · IT-LO-06·08 새 화면 | — | +100~300 s |
| **합** | **~640~1,050 s → × 5 = 3,200~5,250 s > 2,400** | **~390~830 s → × 5 = 1,950~4,150 s > 1,200** |

→ P4 중간에 실측하고 TEST_PLAN §4.1·`ci_pipeline.py TIMEOUTS`·`run_tests.sh TIMEOUT` 같은 커밋으로 다시 정하는 단계를 계획에 넣는다(P3 D-064·D-070 방식). TEST_PLAN §4.1 L701 "전체 상한 45분"과 한도 합(C6 + W1 + 나머지)이 이미 어긋날 수 있다 — 그 문장이 실측 합인지 한도 합인지 정의 필요(E-12). `selftest_live.sh`(게이트마다 실제 실행 자기 검증)도 모듈 CLI·MT 때문에 길어진다(추정).

### D-6. P3에서 넘어온 도구 일(PHASE3_REPORT 11절 ③, BRIEF D-068·D-069)

| 항목 | 파일 | 할 일 |
|---|---|---|
| CR-J2-1 글자 수 대조 시험 지우기 | `tests/unit/tools/test_text_limits.gd`(L4·L8 `preload(test_puzzle_translation_keys.gd)`·L21 `A07.PLACEHOLDER_CHARS`·L44 `A07.RULES`) → 그다음 `tests/integration/ui/test_puzzle_translation_keys.gd`의 사본 `const RULES`(L16)·`const PLACEHOLDER_CHARS`(L32) | 대조 함수(`test_text_limits_match_the_ux_a07_rules`의 RULES·PLACEHOLDER 부분) 삭제 → 사본 삭제. 두 파일 소유자가 다르면 순서대로(PHASE3_NOTES_J2 L166) |
| CR-J2-2 `ui_check` 사각지대 | `tools/development/ui_check.gd` `hit_controls`(L96~)·`visible_rect`(L125~) + 시험 `tests/unit/tools/test_ui_check.gd` + 소비자 `tests/integration/ui/test_screen_hit_areas.gd`·`tests/ui/test_puzzle_layout_windowed.gd` | 자르는 조상이 **ScrollContainer가 아닌데** 다 가려진 누를 것 = 실패(또는 따로 줄), 쪽 넘김 영역(팔레트)은 예외 표. UI_UX_SPEC §11.2 UX-A01·A03 행 문구도(PHASE3_NOTES_J2 L167). 변이 J01(en ↷ 밀림) 재현 견본 |
| CR-J2-4 벤치 요약 "10 ms 넘는 프레임" | `tools/development/summarize_bench.py`(실행별 지표 L270~295 · 표 필드 목록 L512~515) + `tests/unit/tools/test_summarize_bench.gd` | 실행별 10 ms 초과 프레임 수·%·몰림 간격 칸(PHASE3_NOTES_J2 L169) — 측정 도구, 선택 |
| D-069 후보 — 그릴 수 없으면 바로 끝내기 | `tests/ui/*.gd` 7개(`test_puzzle_layout_windowed`·`test_puzzle_windowed`·`test_explore_visuals`·`test_perf_windowed`·`test_shell_windowed`·`test_block_editor_scenarios`·`test_explore_scenarios`) — 공용 도우미 `tests/support/`(이름 규칙 R-17) 제안 | suite `before()`에서 창 되살리기 후 몇 프레임 안에 `DisplayServer.window_can_draw()`가 거짓이면 그 suite를 즉시 실패("창 실행 대기"), `await RenderingServer.frame_post_draw`에 시간 상한. 지금은 그리지 못하면 GdUnit 기본 300 s 한도까지 기다림(추정 — 5분 = DEFAULT_TEST_TIMEOUT) |

### D-7. 그 밖에 P4가 새로 필요로 하는 시험 도구·견본

| 무엇 | 왜(ID) | 상태 |
|---|---|---|
| `tests/integration/save/kill_harness.sh` | IT-SL-10(P4) — IT-SL-08(P6)과 공유 | 없음(`instance_harness.sh`만 있음) |
| `tests/support/module_fixture_patcher.gd` · `raw_dir_module_source.gd` · `fake_module_probe.gd` · `flaky_headless_runner.gd` | MT B·D·K·L 패치 표 · MT-163/CLI raw · ModuleProbePort 가짜 · MT-119 | 없음(`in_memory_module_source.gd`는 있음) — MODULE_SYSTEM §12.2 |
| 견본 트리 `tests/fixtures/modules/{base,valid_hooks,mechanic_zoo,deps/*,dup_module,resources_missing,scenes_bad,scenes_exec,scenes_uid,uid_victim,scenes_glb,hooks_bad,external_root,progression,solvability,rehearsal}` + `tests/fixtures/modules_text/{json,scripts,scenes,imports,cases}` | MT 155 전부 | 지금 `valid/{alpha,beta}_world`·`p3_engine/engine_lab`만. `valid/gamma_world` 없음(MT-003) |
| `ScenarioDriver`(tests/support 또는 tests/scenario) | SCN-04·05 | 없음 |
| `core/data/progression/{rewards,xp_levels}.json` | RW-T18 등 | 폴더 비어 있음(제품 데이터 — P4-PB) |
| W2 화면 순회·기준 그림 단계 | §6.2 PROC-144 증거 "CI·W1·W2" · UI_UX_SPEC §11.2 기준 그림 48장(`tests/baselines/ui/` — 메인·월드맵·퍼즐 준비·퍼즐 실패·보상·설정) | 파이프라인에 없음(ci_pipeline.py 머리 "W2·W3 아직 없다") · `tests/baselines/` 없음 · `ui_tour.gd`는 있음(E-7) |
| E 게이트 대조 `check_required_tests.py --evidence` | TEST_PLAN §5.6 | 문서엔 있고 코드엔 없음 |
| `judge_perf.py`(PT-01 첫 판정) | PERFORMANCE_PLAN L169·L678 — 게이트 아님 | 없음 |
| AUTO-P4-01 · AUTO-UXH(D-052 대리 점검) | A절 | 새로(auto_playcheck 재사용 + 퍼즐 GUI 대본). 고장 시험(검출기마다 넣은 고장) 필수(TEST_PLAN §7.2 L1029 방식) |
| 추출기·결정 파일 갱신 | E-1(RW-T08)·E-2(MT P5 예외) 결정 시 `tests/plan_decisions.json`·`extract_planned_tests.py PHASE_EXCEPTIONS`·TEST_PLAN §2.4 같은 커밋 | 결정 대기 |

---

## E. 조건부·애매한 ID와 질문(각각 권장안)

**E-1. RW-T08 끈기 보너스 · RW-T14 표기**
- 사실: DATA_MODEL §11.1 규칙 9(L1603)·`xp_breakdown.persistence`(L1612)·GAME_DESIGN §7.3 표(L600)·UI_UX_SPEC 보상 화면 "🌱 끈기 보너스 +5"(L892)·INTEGRATION_LOG #61 "수용"이 이미 끈기 보너스를 **설계에 넣었다**. 그런데 TEST_PLAN RW-T08(L291)·U-TP-11(L1136)·`plan_decisions.json`은 "조건부 pending". 사용자 결정 기록(BRIEF·OPEN_DECISIONS)엔 없음(OD-19는 별 기준만).
- 위험: 제품은 규칙 9대로 +5 XP를 주는데 필수 시험이 없다 — 시험 없는 제품 동작.
- 권장: 사용자에게 "끈기 보너스(첫 성공 전 실패가 있으면 XP +5, 스테이지당 1회) 넣기"를 OD처럼 물어 **채택** → `plan_decisions.json` `"RW-T08": "adopted"`(필수 645). 채택 안 하면 DATA_MODEL·GAME_DESIGN·UI_UX_SPEC에서 규칙 9를 빼는 정본 변경을 같은 커밋에.
- RW-T14: 이름 칸·U-TP-11은 조건부, 추출기는 필수 — **필수 유지(지금 동작) + TEST_PLAN 이름 칸·U-TP-11의 "조건부" 지우기** 권장(DM-GD-02 "반영됨", 코인 파밍 방지는 경제 핵심 — 축소가 아니라 문서 정리). 사용자에게는 알림만.

**E-2. "실제 4개 모듈"이 입력인 MT를 P4에서 어떻게(MT-002·006·007·150, + MT-120 확인)**
- 사실: 추출기는 MT 전부(M군·MT-067 빼고)를 P4 필수로 본다(L33~39, `default_phase`). TEST_PLAN §2.4 A행(L198)은 "P4(base·W1·훅) / P5(MT-002·006·007 — 실제 4개 모듈 필요)"라고 적었지만 추출기에 예외가 없다. P4엔 실제 모듈이 W1 하나 → MT-006 "module_filter 4번"·MT-007 "하나씩 뺀 4구성"은 원형 불가, MT-002·150은 W1 + 견본으로만.
- 권장: **P4 변형(VR-1) — 원형 P5**: 실제 `res://modules` 열거(W1) + `tests/fixtures/modules/valid/*`를 더한 루트로 같은 공개 경로를 돌리고 머리 주석 `P4 변형 — 원형은 P5`. 요구 축소가 아니므로 사용자 승인 불요. (대안: `PHASE_EXCEPTIONS`로 P5 이동 = P4 요구 축소 → 사용자 승인 필요 — 비권장.) MT-120은 열거 규칙("케이스 수 = 전체 스테이지 수")이라 P4엔 W1 12로 같은 단언이 성립하고 4개 몫은 P5에 저절로 늘어난다 — 변형 표시는 불필요(판단, Queen 확인 권장).

**E-3. W2가 있어야 하는 P4 ID — RW-T16 · IT-SM-08 · IT-MR-02 · IT-MR-03 · LK-T04 · SCN-04 "W2 열림"**
- 사실: W2 `robo_factory`는 P5 콘텐츠. RW-T16·IT-SM-08은 robo_factory `world.json` 해금 조건을 읽고, IT-MR-02·03·LK-T04는 두 번째 월드 진입·왕복, SCN-04는 "월드 완료·W2 열림".
- 권장: P4 변형 견본 `tests/fixtures/modules/p4_*/robo_factory`(world.json 해금 = GAME_DESIGN §7.1·adventure_island.md §2.2 "m04 완료" 그대로, 스테이지 1~2개 최소) + 실제 W1을 함께 등록하는 루트로 돌리고 원형 P5. SCN-04 "W2 열림"은 P4에선 `UnlockEvaluator` 결과(robo_factory 견본) 또는 월드맵 카드 상태로 단언. 질문: 월드맵이 P4에서 설치 안 된 W2~W4를 어떻게 보이나("곧 열려요" 카드 vs 없음) — P4-PB·UI_UX_SPEC 결정 필요.

**E-4. SCN-04 "headless + 창 1회"의 창 몫**
- 사실: 추출기는 SCN-04를 headless 하나로만 요구(이름 칸에 `(창 모드)` 없음). §6.2 PROC-141은 창 1회를 기준에 넣음. 한 ID = 한 함수(ID-4)라 같은 ID로 두 함수를 둘 수 없다.
- 권장: 창 몫 = **ID 없는 짝 시험** `tests/ui/test_w1_playthrough_windowed.gd`(W1, V6 셈에는 들어감) + PROC-141 판정 줄에 그 testcase 이름·run_id를 적는다. 이 짝 시험을 **실제 GUI 입력**(SCN-03 방식)으로 만들면 AUTO-P4-01(MAN-P4-01 객관 몫)·UX-H08·H09와 겸한다. GdUnit 300 s 한도 → 함수 `timeout` 인수.

**E-5. CT-T03·T07·T08 · CT-T04 "역할" 열**
- 권장: 표 `content_rules.json`엔 **W1 행만** 두고(값 = 확정), CT-T08의 "출시 4개 월드 모두 표에" 부분은 P4 변형(원형 P5 — 머리 주석). CT-T07은 P4 변형 견본 robo_factory(E-3)의 `world.json`을 대상으로 돌려 공허 통과를 막는다. CT-T04 `intro_stages`는 W1 표 "종류"·"개념·새 블록" 열로 Queen/P4-PB가 목록을 정하고 GAME_DESIGN에 "역할" 근거를 적는다(TEST_PLAN L605 문구 정정). CT-T03 문구 "OD-18 결정 전까지 기본안 값"(L604)은 D-072로 확정 — 문구 정리.

**E-6. S1 ↔ V6 ↔ R3 충돌(D-2) 해법**
- 권장: (b) C7이 C6 로그의 `SOLVE_CASE` 표식 줄을 센다 — 판정기 V6·R3 무변경, `check_solvability.py` + SELF 견본 1~2개 + TEST_PLAN §4.2 S1·§2.2 X2·MODULE_SYSTEM §3.7 문구. Queen 결정 필요(도구 계약 변경).

**E-7. REQ-PROC-144 ②④·141 ③의 D-052 처리와 ③ 승인, W2 기준 그림**
- 권장: P2·P3와 같은 꼴 — AUTO-P4-01·AUTO-UXH를 고장 시험과 함께 만들어 "자동 몫 통과"로 보고, 사람 몫(MAN-P4-01 · UX-H 리뷰 · H03·H04·H12 · MAN-SAFE-01 · MAN-BRAND-01)은 "사람 확인 대기" 목록 → 사용자 이름 지정 승인. ③은 "판정 불가" + **"REQ-PROC-144 ③" 이름 지정 승인**을 보고서 §12 요청에 따로 줄로. UX-H14 = "해당 없음(P6 화면)". W2 기준 그림 48장은 P4에 만들지(월드맵·보상 포함 6화면) P7로 미룰지 Queen 결정 — 판정이 "사람 확인 요청"(자동 실패 아님)이라 미루면 PROC-144 증거 칸 "W2"가 비는 것을 보고서에 적는다.

**E-8. 원문 P4 목표 중 계획 ID가 약한 곳**
- 스테이지 선택(잠김·별 표시·진입)·보상 화면 표시·미션 패널 동작에 **기능 시험 ID가 없다**(UX-A는 기하만, IT-SM은 서비스 수준). 월드 선택은 IT-MR-01(카드 수·순서)뿐.
- REQ-PROC-142 "핵심 **미션** 완료"를 TP-SOLVE(스테이지 풀이 가능성)로만 판정 — 미션 상태 `completed`는 IT-SM-04·SCN-04가 본다. 보고서 판정 줄에 WORLD-006 ↔ 스테이지 ↔ 미션 표(보물 s03/m02 · 다리 s07/m03 · 장애물 s08/m03 · 전달 s09/m04)와 IT-SM-04·SCN-04 run을 보조 근거로 적기를 권장.
- 권장: 계획 ID를 늘리면 R4 합계·문서 변경(확장 — 승인 불요). 최소안 = ID 없는 화면 시험(스테이지 선택 잠김/별/진입, 보상 화면 = RewardGrant 값 표시)을 P4 작업 범위에 명시. 원하면 TEST_PLAN §3에 IT-UI 같은 새 ID(합계 갱신).

**E-9. 모듈 문장 글자 수·글꼴 범위(UI_UX_SPEC §9.3 L-3 L1185)**
- L-3은 "UX-A07과 P4 모듈 카탈로그 검사(MT-130~137)가 같은 표를 읽는다"고 하지만, `text_limits.json`은 tools 데이터라 Core 검증기가 읽을 수 없다(계층) — MT-130~137은 견본 음성 시험이라 **실제 W1 문장(대사 ≤ 40자 등)의 상한을 지키는 ID가 사실상 없다**. UX-A11(글꼴 ⊇ 카탈로그 글자)도 모듈 카탈로그 포함 여부 미정.
- 권장: UX-A07·UX-A11(P3 ID)이 P4부터 `res://modules/*/locales`도 열거하게 확장(같은 ID — 요구 확장) + L-3 문구를 "UX-A07이 모듈 카탈로그도 읽는다"로 정정.

**E-10. 모듈 CLI 시험(MT-160~164)은 P5인데 CLI 자체는 P4 필수**
- `DUE_PHASE MODULE_CLI = 4`로 P4 게이트가 CLI 표식 줄(M1~M7)을 믿는데, CLI ↔ 부팅 패리티(MT-162)·FAIL 표식·타임아웃 판정(MT-161)은 P5에야 시험된다 → P4에 CLI 거짓 PASS 위험. MT-194(P4)가 `check_modules.sh --all`을 하위 프로세스로 쓰므로 일부만 덮는다.
- 권장: MT-160~162를 P4에 함께 구현(요구는 P5 그대로 — 앞당겨 만드는 것은 축소 아님), 최소한 ID 없는 연기 시험(오류 모듈 → exit 1·FAIL 표식).

**E-11. 141 ① SCN-04가 GUI를 지나가나**
- TEST_PLAN은 "ScenarioDriver·headless"라 서비스 수준 완주일 수 있다 — 그러면 "처음부터 끝까지 플레이"의 화면 경로(월드맵→스테이지 선택→미션 패널→퍼즐→보상)는 E-4 창 짝 시험·AUTO-P4-01만 본다. 권장: headless SCN-04도 SceneManager 화면 전이(실제 화면 씬)를 지나가게 설계(입력은 공개 신호) — P4-PB와 합의.

**E-12. 타임아웃·45분 상한(D-5)** — P4 단계 중 실측 → 같은 커밋으로 C6·W1 한도 재설정, "전체 상한 45분"(L701)을 실측 합으로 정의할지 Queen 결정.

**E-13. 정본 문구 어긋남(계획 ID 수는 그대로 — R4 영향 없음)**
- TEST_PLAN §5 머리(L767) "MODULE_SYSTEM §12.3의 162개" → 163.
- IT-SL-02(L394)·변형 표(L845) 입력 `last_location {adventure_island, NpcPip}` — W1 NPC 마커는 `NpcLumi`·`NpcBau`·`NpcSol`(adventure_island.md §2.2) → 원형 재실행 전 정정.
- CT-T03 "OD-18 결정 전까지"(L604) · CT-T04 "'역할' 열"(L605) — E-5.
- RW-T08·RW-T14 조건부 표기 — E-1.
- SCN-04 모드 칸 "headless + 창 1회" ↔ 추출 mode=headless — E-4.
- MT B군 함수 이름: 계획 표에 이름 칸이 없다(MT 전부) — §2.4 B행 "하나의 표 구동 함수(`@test-id MT-010..MT-037`)"를 따르면 R1·R3 판정은 범위 태그로 충분(check_required_tests.py `expand()` L32~43, 같은 접두·자리수 연속이면 펼침). 함수 이름은 작업자가 정한다.
- 시험 파일 미지정: MT J군(제안 `tests/module/test_locale_completeness.gd`) · MT-110~119(제안 `tests/module/test_solvability.gd` — D-2 이유로 분리 필수) · G′군(TEST_PLAN X11은 `test_security.gd`에 묶음 — 27함수가 한 파일에 몰림, 분리는 선택).

---

### 부록 — `PHASE4_SURVEY_IDS.tsv` 파일 배정 요약(제안)

| 제안 파일 | ID 수 |
|---|---|
| `tests/module/test_manifest_errors.gd`(MT-010~037, 표 구동) | 28 |
| `tests/module/test_security.gd`(G 15 + G′ 12) | 27 |
| `tests/unit/progression/test_reward_calculator.gd`(RW, 새 폴더 — TEST_PLAN §2.1 U6) | 18 |
| `tests/integration/module/test_module_registry_flow.gd`(IT-MR 5 + MT-005·006·008·046·080·150·155·156 — TEST_PLAN §3.6 L379 + MT-188·192 제안) | 15 |
| `tests/integration/stage/test_stage_mission_flow.gd`(IT-SM, 새 폴더 — §2.1 I2) | 11 |
| `tests/module/test_{dependency_errors,json_strict,stage_structure}.gd` | 10 · 10 · 10 |
| `tests/module/test_solvability.gd`(MT-110~119, 제안) | 10 |
| `tests/unit/stage/test_star_rater.gd`(ST) | 10 |
| `tests/module/test_{missing_resources,duplicate_ids,locale_completeness,content_rules}.gd` | 8 · 8 · 8 · 8 |
| `tests/module/test_version_mismatch.gd` · `test_module_loading.gd` · `test_isolation_report.gd` | 7 · 6 · 6 |
| `tests/integration/module/test_hook_host.gd`(MT-095·096·098·099, 제안) | 4 |
| `tests/integration/scene/test_scene_transition_leaks.gd`(LK) | 3 |
| `tests/integration/save/test_save_load_flow.gd`(IT-SL-09·10) · `tests/integration/coding/test_execution_safety.gd`(ES-T13·14) | 2 · 2 |
| `tests/module/test_reference_solutions.gd`(MT-120 + TP-SOLVE) · `tests/unit/tools/test_module_cli.gd`(MT-194) · `tests/unit/tools/test_pre_import_check.gd`(MT-189, 제안) · `tests/integration/localization/test_localization_screens.gd`(IT-LO-02) · `tests/scenario/test_w1_playthrough.gd`(SCN-04) · `tests/scenario/test_learning_objectives.gd`(SCN-05) | 1씩 |
| **합** | **217** |
