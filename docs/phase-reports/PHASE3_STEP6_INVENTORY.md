> **작업자 이름 대응(Queen, D-065)**: 아래 묶음 "W1 엔진 코드" = **P3-I** · "W2 화면 코드" = **P3-J** · "W3 도구·시험 인프라" = **P3-K** · "W4 엔진 계약 정본" = **P3-L** · "W5 UX·게임·성능 정본" = **P3-N**. 결정은 §6 초안이 아니라 `PHASE3_STEP6_BRIEF.md` §2(D-065)가 정본이다. R-β 결과(B1~B25)는 이 목록에 없다 — `PHASE3_REVIEW.md` §3과 지시문 §4.

# Phase 3 단계 6 변경 요청 전체 목록 (읽기 전용 조사 — main `aff7abe`, 2026-12-08)

## 0. 요약

| 구분 | 수 |
|---|---|
| **총 항목** | **111** |
| 완료(main에 이미 반영) | **25** (그중 부분 완료 5건은 남은 몫이 §1 표에 따로 한 행씩 있다) |
| **남은 항목** | **86** |
| 남은 항목 중 **Queen 결정 필요** | **18** (일괄 승인 가능 3 · 선택 항목 2 포함 — §5) |

- **조사 범위**: `PHASE3_NOTES_{S,A,B,C,D,E,F,V,G,H,M}.md`의 CR-*·Q-*·N-*(정본·코드를 바꿔야 하는 것만) · `PHASE3_REVIEW.md`(R-α A1~A12 · 정본 어긋남 ①~⑦ · M1) · BRIEF D-056~D-064 · `PHASE3_PLAN.md`(단계 6 행 l.36 · 부록 C C-15 l.121 · 단계 진행 기록) · `PHASE3_STEP4_BRIEF.md`(§2-5 l.18 · §3-1 l.26). R-β(단계 5 둘째 검토)는 아직 없다 — 그 결과는 이 목록에 없다.
- **확인 방법**: 항목마다 정본 문서·코드를 main에서 직접 열어 확인(grep·행 번호). 정본 판: AR 0.9.8 · CE 0.4.4 · DM 0.7.4 · UI_UX 0.4.4 · TP 0.7.8 · PP 0.5.1 · GD 0.4.2 · MS 0.7.2. **P3 단계 2 이후 정본에 들어간 것은 AR 0.9.7(CR-E4 일부)·0.9.8(CR-F1·Q-F2), CE 0.4.2(CR-19·Q-7)·0.4.3(CR-E2)·0.4.4(sense.blocked.height)뿐**이다.
- `git diff --stat 65518e5 aff7abe -- core presentation localization` = 변경 0 → R-α가 본 코드 그대로다(A1~A12 모두 남음. A1 = `execution_controller.gd` 542-547, A2 = `prepare`가 restore·sync_to·bind_world만 하고 디버거 clear 없음 — 직접 확인).
- **조사 중 새로 찾은 것(메모·검토에 없거나 상태가 다름)**
  1. **CR-A1 미반영**: D-058이 `EditOp.duplicate_node`를 정본 이름으로 정했는데 CE §3.2 코드 블록(443행)은 아직 `static func duplicate(node_id)`.
  2. **CR-A3 범위 더 넓음**: 옛 블록 이름이 CE §8.3(1335행 `~할 때까지 반복(목표에 도착했나?)`)·§10.3 endless_loop "해 볼 것"(1647행)에도 있다 — 메모 목록(§3.2·§9.3)에 없던 곳. (코드 카탈로그 `localization/ko/*.json`은 이미 새 이름.)
  3. **VM-P1 ↔ 열쇠 계약 충돌**: "열쇠 = 바뀌는 상태만"은 AR §5.2(603-608 "별도 직렬화 금지", AR3-020)·DM TP-7(797)·§10.5(1460)·CE VM-E2a(862)·SIM-T52 기대("`state_key()` == 정규 직렬화", CE 2001)와 정면으로 어긋난다 → Queen 결정(§5 Q1).
  4. **VM-P2 ↔ VirtualClock 충돌**: HeadlessRunner의 `InstantPresenter`는 `present()` 안에서 VirtualClock을 명목 시간(600 ms~)만큼 앞당긴다(CE §6.12). tick 안 2.0 ms 상한을 같은 `ClockPort`로 재면 headless에서 명령마다 tick이 끊겨 루프 수(+100 ms씩)·LIM-T8 누적·EC-T38 기대가 바뀔 수 있다 → Queen 결정(§5 Q2).
  5. **N-B14 결함 후보**: `core.fail.goals_not_met.reach` = "깃발까지 {n}칸 남았어!"인데 `StageEvaluator.goals_not_met_failure`(68행) message_args에 `n`이 없고 다른 곳도 채우지 않는다. `GodotTranslationAdapter`(59행)·`LocText`(34행)는 `String.format(args)`라 `{n}`이 글자 그대로 남을 것(코드 경로 확인 — 실행 확인 전).
  6. **WF-10 키 틀림**: 표(35행)의 월드맵 키 `core.ui.world_map` ↔ 코드 `core.ui.menu.world_map`(CR-H2에 포함).
  7. **TEST_PLAN C6 행(690) 낡음**: "파이썬 시험 지금 20개 — 18개 아래로 줄면 실패" ↔ 실제 `MIN_TESTS` 24(D-REQ5).

## 1. 남은 항목 표

종류: **정본** = 정본 문서 · **코드** = 제품 코드 · **시험** = 시험 코드 · **도구** = CI·검사기·벤치·대장. 결정 상태의 "**Queen**" = §5에 선택지·권장.

### 1-A. R-α 코드 결함 (PHASE3_REVIEW §1 — 모두 BRIEF D-064로 단계 6)

| # | ID | 출처 | 종류 | 바꿀 파일(§) | 무엇 | 결정 상태 |
|---|---|---|---|---|---|---|
| 1 | R-A1 | REVIEW l.12 | 코드·시험 | `core/application/coding/execution_controller.gd`(542-547 표현 완료) · `tests/unit/coding/test_execution_controller.gd` | 한 단계 모드면 다른 일시정지 이유(focus 등)가 있어도 `user`를 넣는다(포커스 복귀 때 저절로 한 단계 더 가는 결함). 재현: step → WAITING → pause(focus) → 완료 → resume(focus) → tick 5 → PAUSED·명령 1 | 결정됨(D-064, Queen 코드 확인) |
| 2 | R-A2 | REVIEW l.13 | 코드·시험·정본 | `execution_controller.gd` `prepare`(95-116) · `presentation/editor/coding_editor_screen.gd` IDLE 처리·`refresh_run_view` · `tests/integration/coding/test_puzzle_assembly.gd` · CE §6.2 IDLE `prepare` 칸·§6.3 | prepare가 디버거도 지운다(IDLE 불변식) + 조립 시험 3길(FAILED 뒤 오류 프로그램 실행 · 일시정지 「다시 실행」(오류) · 둘러보기 뒤 실행(오류)) + 「살펴볼 것 n」 단추 남지 않음 · CE에 "prepare = 디버거 지움" 한 줄 | 결정됨(D-064) |
| 3 | R-A3 | REVIEW l.14 · D-063 R-β ① | 코드·도구 | `coding_editor_screen.gd`(338-339·452·665-669 — `_session.get_world()` 직접 질의) · `core/application/stage/stage_session.gd` 또는 `execution_debugger.gd`(목표 진행 질의 — 표현 기준) · `tools/development/layer_rules.json`·`layer_check.gd`·`tests/fixtures/layer_check/`(R-14 위반 견본) | 목표 칩·구름 확인을 세션/디버거 질의(표현 기준)로 — "해 보기 뒤 목표 칩 1/1"(h_08) 원인 제거 · R-14 검사에 "편집기가 월드 포트를 받는 것" 금지 + 견본. 정본 문구는 #15 R-D3 | 결정됨(D-064) |
| 4 | R-A4 | REVIEW l.15 | 코드 | `coding_editor_screen.gd` 해 보기 시작 | 해 보기 시작에도 실행 표시 초기화(상태 칩 "실행 중 · 2번째"·「길을 찾았어!」 배너 남음) | 결정됨(D-064) |
| 5 | R-A5 | REVIEW l.16 | 코드 | `presentation/hud/board_overlay.gd` | 둘러보기(exploration) 실패는 연속 실패 횟수에 넣지 않음(IX-4·IX-R2) | 결정됨(D-064) |
| 6 | R-A6 | REVIEW l.17 | 코드 | `presentation/editor/block_editor.gd` 기록하기 | 넣은 노드로 바로 실행(넣은 블록이 강조되게 — CE §11.4·IX-1) | 결정됨(D-064) |
| 7 | R-A7 | REVIEW l.18 (PLAUSIBLE) | 코드·시험 | `execution_controller.gd` 시간 한도 · `test_execution_controller.gd` | 표현 대기 중 time_limit이면 결론 전에 cancel + 스냅숏 맞춤. 재현: 한도 1 s · 완료 안 보내는 표현기 · 시계 +250/tick | 결정됨(D-064) |
| 8 | R-A8 | REVIEW l.19 | 코드·시험 | `execution_controller.gd` resume·run·step | 없는 이유 resume · 다른 이유가 남은 PAUSED의 run·step → `ignored_call` 로그(REQ-EXEC-004 "무시 + 로그") | 결정됨(D-064) |
| 9 | R-A9 | REVIEW l.20 | 코드(주석)·시험 | `core/domain/coding/step_result.gd`·`core/application/coding/failure_explanation.gd`·`core/application/coding/run_options.gd`(3행 "스텁") · `tests/integration/ui/test_screen_hit_areas.gd` 머리말 | 머리말 "스텁" 정정(보고서 스텁 표 grep 거짓 양성) | 결정됨(D-064) |
| 10 | R-A10 | REVIEW l.21 | 시험·보고서 | `tests/integration/coding/test_execution_safety.gd`·`tests/integration/ui/test_screen_hit_areas.gd` 머리 주석 · (PHASE3_REPORT) ES-T10 변형 행 | VR-2 대역 목록(SceneManager 자리 대역·흉내 트리 일시정지·custom_step 프레임 / RecordingRig·BoardFixtures) · ES-T10 섬으로 변형 행 "추가 범위 없음" | 결정됨(D-064) |
| 11 | R-A11 | REVIEW l.22 | 코드 | `stage_session.gd` 구름 파라미터 | 시뮬레이션의 파라미터 대응(TP-8)을 그대로 쓴다 — 키 이름 고정 재조립 제거 | 결정됨(D-064) |
| 12 | R-A12 | REVIEW l.23 (PLAUSIBLE) · NOTES_E N-E17 l.68 | 코드·시험·정본 | `core/domain/coding/program_interpreter.gd` · `tests/unit/coding/test_program_interpreter.gd` · CE §5.8 VM-V7(841) | VM이 수 리터럴도 범위 확인. 재현: 검증 없이 시작, 2^62 × 4 → `value_out_of_range` · VM-V7 "식 결과" → "식 결과·리터럴" | 결정됨(D-064) |

### 1-B. 정본 어긋남 (PHASE3_REVIEW l.25 ①~⑦)

| # | ID | 출처 | 종류 | 바꿀 파일(§) | 무엇 | 결정 상태 |
|---|---|---|---|---|---|---|
| 13 | R-D1 | REVIEW ① · NOTES_E Q-E1 l.148·N-E13 l.64 | 정본 | CE §6.1 상태도(951 `PAUSED --> RUNNING: run() / resume()`) | resume = "멈추기 전 모드"(STEPPING 포함) — 전이 표가 정본 | 결정됨(D-058 Q-E1) |
| 14 | R-D2 | REVIEW ② · A1 | 정본 | CE §6.2 WAITING 행(983) | 한 단계 모드 + 일시정지 이유 집합 규칙(표현 완료 때 `user` 추가) | 결정됨(D-064) |
| 15 | R-D3 | REVIEW ③ · A3 | 정본 | AR §2.4 R-14(269) | "클래스 이름·경로" → REQ-BLOCK-040 뜻(세션을 거친 월드 포트·VM·디스패처 받기도 금지) | 결정됨(D-064) |
| 16 | R-D4 | REVIEW ④ | 정본(또는 코드) | CE §7.2 표(1213~ "그 노드를 품은 가장 안쪽 반복") | 블록 구조 뜻 vs 구현 = 실행 스택(함수 호출 너머) | **Queen**(§5 Q3) |
| 17 | R-D5 | REVIEW ⑤ · Q-E2 l.149 · N-E01 l.52 | 정본 | CE §6.4 EC-GEN1(1032) ↔ §6.2 | "호출의 몫": 실행 중 reset·close = 정지 +1, restart = +2, ENDING의 stop은 세대 그대로 — EC-GEN1에 한 줄 | 결정됨(D-058 Q-E2) |
| 18 | R-D6 | REVIEW ⑥ | 시험 또는 정본 | `tests/unit/stage/test_stage_evaluator.gd` SC-T18 / TEST_PLAN SC-T18(266) | 기대 "EC-T18·T19의 보고서" vs 구현 = 파일 안 대역 보고서(`_report()`) | **Queen**(§5 Q4) |
| 19 | CR-E1 (= R-D7) | NOTES_E l.78 · REVIEW ⑦ | 정본 | CE §6.2 내부 사건 "VM `command`" 행(995) | `node_entered(statement_id, g)` → WAITING → dispatch(명령 단위도 보이는 단계 — EC-T11) | 결정됨(D-058) |

### 1-C. 성능·CI (REVIEW M1 · NOTES_M · C-15)

| # | ID | 출처 | 종류 | 바꿀 파일(§) | 무엇 | 결정 상태 |
|---|---|---|---|---|---|---|
| 20 | VM-P1 | NOTES_M l.127 · REVIEW l.33 | 코드·정본·시험 | `program_interpreter.gd` `_state_key` · `core/domain/board/board_simulation.gd` `state_key()` · `core/domain/board/board_snapshot.gd` (+ 갈래에 따라 AR §5.2(603-608) · DM §6.3 TP-7(797)·§10.5(1460) · CE §5.9 VM-E2a(862) · SIM-T52 기대(CE 2001)) | 무한 반복 열쇠 비용 — 보드 상태 세대 캐시(+ "바뀌는 상태만"). 최악 보드 busy 548 µs/단계 → 목표 ≈ 15 µs | 필수(D-064) · 범위 **Queen**(§5 Q1) |
| 21 | VM-P2 | NOTES_M l.131 | 코드·정본·시험 | `execution_controller.gd` tick 루프(+ `core/domain/coding/execution_limits.gd` 또는 `run_options.gd`) · CE §6.7(1085 "보류")·§0 K-19·§14.4 · PP §5.7(400)·§12.3 AP-PP-3(770 "보류")·§11 OPT-11b · `test_execution_controller.gd` | tick 안 시간 상한 2.0 ms 채택(단계 예산만으로 110 ms 프레임) | 필수(D-064) · 시간원 **Queen**(§5 Q2) |
| 22 | VM-P3 | NOTES_M l.134 | 코드 | `program_interpreter.gd` | 단계마다 할당 줄이기(호출 스택 공유 · 둘러싼 문장 기억 · kind/op 미리 풀기) | 권장(D-064) |
| 23 | VM-P4 | NOTES_M l.136 | 코드 | `core/application/coding/execution_debugger.gd` | 변수 복사·가장 안쪽 반복은 `get_step_info()` 때 계산 · trace 고리 버퍼(앞 버리기 O(1)) · 문장→블록 표 1회 | 권장(D-064) |
| 24 | VM-P5 · CR-M3 | NOTES_M l.138·l.234 | 도구·시험·정본 | `tests/performance/bench/vm_microbench.gd`·`tests/performance/test_vm_step_cost.gd` · PP §7.1 BENCH-07(486)·§5.7 · CE §5.12 · TEST_PLAN PB-T07 행 | BENCH-07 = tick 루프만(vm_profile L2 방식) + "최악 보드 forever" 묶음, PB-T07 직전 값 비교 기준이 바뀜(이력 새로 시작 표시) — **#25 전·후 측정이 끝난 뒤**에 바꾼다 | 결정됨(D-064 "VM-P5 단계 6") |
| 25 | M1-측정 | REVIEW l.33 · D-064 | 측정·정본 | (실행만) `tests/performance/bench/vm_profile.gd` · `bench_puzzle --puzzle-program=busy` · BENCH-07 · 정본 수치 PP §0.2 F-4(52)·§5.7 "현재 기본"(397) · CE §5.12(911)·§7.1(1203) | 같은 벤치 명령으로 고치기 전·후(109.6 ms → ≤ 2 ms/프레임 목표, 조용한 기계 load ≤ 4) + "200단계 ≈ 1.1~1.2 ms" 문구를 실측으로 | 결정됨(D-064 필수) |
| 26 | CR-M1 | NOTES_M l.232 · N-M-02 | 코드·정본 | `presentation/puzzle/puzzle_stage.gd`·`coding_editor_screen.gd`·`presentation/app/scene_manager.gd`(PUZZLE content_args에 `perf_sampler`) · AR §5.14.3 PUZZLE 행(1515)·§7.2 | 퍼즐 `vm_sim`·`editor` 계측(`add_script_usec`)·`set_vm_steps_this_frame` — 벤치가 `_process`를 끄지 않게 | 결정됨(D-064) |
| 27 | CR-M4 | NOTES_M l.235 | 정본 | PP §5.1 SC-PUZZLE(314)·U-PP-05(318·743) | draw call 예산 뜻(3D만 / UI 포함) — 측정: 2D 630 + 3D low 219 · medium 427 | **Queen**(D-064 "단계 6 결정", §5 Q5) |
| 28 | CR-M5 · C-15 | NOTES_M l.236 · PLAN l.121 · STEP4_BRIEF l.26 | 정본·도구 | TEST_PLAN §4.1 C6 행(690) · `tools/ci/ci_pipeline.py` `TIMEOUTS["C6"]`(27) · `tools/ci/run_tests.sh` `TIMEOUT`(13)·머리 주석(4) | 2100 → **2,400 s**(476.2 s × 5, 잠정) — **같은 커밋** + TP 변경 이력 | 결정됨(D-064 Q-M2) |
| 29 | W1-TO | NOTES_M l.236 · D-064 | 정본·도구 | TEST_PLAN §4.1 W1 · `ci_pipeline.py` `TIMEOUTS["W1"]`(28 — 1200) | 잠금 풀린 때 3회 → 최대 × 5 | 결정됨(D-064) · **보류(창 실행 대기)** |
| 30 | Q-M4 | NOTES_M l.240 | 시험(조건부) | `tests/ui/test_perf_windowed.gd`·`tests/ui/test_explore_visuals.gd` | 잠금 풀린 W1에서도 그리기 suite가 실패하면 창 크기(1920×1080 > 화면)·앞으로 가져오기 확인 | 결정됨(D-064) · 조건부(단계 6·7) |

### 1-D. 엔진 계약 정본 (CE · AR · DM · MODULE_SYSTEM)

| # | ID | 출처 | 종류 | 바꿀 파일(§) | 무엇 | 결정 상태 |
|---|---|---|---|---|---|---|
| 31 | Q-6 | NOTES_S l.226·l.218 | 정본 | DM §10.5·§14 (또는 AR §5.2) | `BoardSnapshot.state_key(cycle_lcm)`·`canonical_string()`·`MsgCodec`(`core/domain/coding/msg_codec.gd`) + §9.2 보조(`FailureInfo.make`·`ValidationIssue.make`·`VariableDecl.make`·`PaletteSpec.has_block`·`ExecutionLimits` LIM-2 상수·`CommandDispatcher.logger/discarded/get_generation/get_pending_kind`) 기록 — #20 결정과 함께 | 결정됨(D-057 "단계 6 정본 반영") |
| 32 | CR-A1 | NOTES_A l.74 | 정본 | CE §3.2 EditOp 코드 블록(443) | `static func duplicate(node_id)` → **`duplicate_node`**(종류 값 `&"duplicate"` 그대로) — D-058 결정이 정본에 아직 없음 | 결정됨(D-058) |
| 33 | CR-A2 | NOTES_A l.75 · AR 0.9.7 이력 | 정본 | CE §3.9·§2.2·§4.1 | §3.9 `set_edit_context`·`from_raw`·`tap_target`·`is_read_only`·`clear_history`·`depth_of` · §2.2 `check_definition`·`find_slot`·`find_input` · §4.1 `input_range` | 결정됨(D-058) |
| 34 | N-A | NOTES_A l.53·54·61·62 | 정본 | CE §2.5(292-)·§2.6(315-316)·§3.4 표·§4.4 | 구현 해석 기록: CP-4를 CP-3보다 먼저(N-A-01) · `function_define`을 버튼 대신 팔레트 항목 하나로(N-A-02) · §3.4 표 밖 실패 코드 9개(N-A-09) · 검증 순서 세부(N-A-10) | **Queen**(일괄 승인 권장, §5 Q12) |
| 35 | CR-A3 | NOTES_A l.76 · CE 0.4.2 이력 | 정본·도구 | CE §3.2 ED-R3(412)·**§8.3(1335)**·§9.3(1526)·**§10.3(1647)** · BRIEF §4(160·165) · UI_UX §6.8(814) · GD `worlds/mystery_forest.md`(15·43·71·78·85·96·97·117·216·231) + 생성기 `worlds/sim/world_texts.py`(121·134·148·152·153·157·184·187) · `docs/coding-system/prototype/gen_catalog.py`(92·122) | "~할 때까지 반복" → "될 때까지 반복", "목표에 도착했나?" → "목표에 왔나?". 생성기(world_texts.py·gen_catalog.py) 먼저 고치고 다시 생성. 216·231·187행은 자연어 힌트("도착할 때까지 반복") — 블록 이름 인용인지 작가 판단. PRD 810·1129는 해소된 질문 기록이라 두는 것을 권장 | 결정됨(D-058) |
| 36 | CR-B4 | NOTES_B l.93 · N-B02 | 정본 | DM §6.2 MechanicDefinition `params`(731) | 파라미터 타입 `entity_list`·`item_list`(`values` 필수)·`ns_id`·`loc_key` 한 줄 | 결정됨(D-058) |
| 37 | CR-B5 | NOTES_B l.94 · N-B03 | 정본 | DM §6.4 obstacle 행(824) | interaction "—" → `{reach: front, rules: []}`(앞 장애물 = `interacted_nothing{not_usable}`, CE §8.5와 맞춤) | 결정됨(D-058) |
| 38 | CR-B6 | NOTES_B l.95 · N-B05·06 | 정본 | AR §5.14.5 StageEvaluator 주석(1650) | `exploration = true` 보고서도 null · 필드 출처(stars 0 · `step_mode_used` · `fixed_after_failure` · `failure_code` · `coins_collected`) 한 줄 | 결정됨(D-058) |
| 39 | Q-E3 · N-B13 | NOTES_E l.150·N-E11 l.62 · NOTES_B l.78 | 정본 | CE §6.6 EC-G1(1055) · §6.2 즉시 실행의 끝(999)·§11 IX-R2 · §8.3 `sense_goal`(1335 ②) | "모두 충족"은 목표 ≥ 1일 때만(중간 확인 · 즉시 실행 배너 · sense_goal `goals_met`) | 결정됨(D-058 Q-E3) |
| 40 | N-B14 | NOTES_B l.79 | 코드(+정본) | `core/domain/stage/stage_evaluator.gd`(68) · (갈래) DM §10.7 GoalStatus 또는 CE §10.3 reach 행(1637)·`localization/{ko,en}/coding.json` | reach 실패 문장의 `{n}`(깃발까지 칸 수)을 채우는 곳이 없음 — 화면에 "{n}" 그대로 나올 것(실행 확인 필요) | **Queen**(§5 Q6) |
| 41 | Q-C2a | NOTES_C l.126 ① · N-C01 | 정본 | CE §8.1 CD-5(1271) | 버림 경고 로그 이름 = `completion_seq_mismatch`(CD-T11 기대와 같게) | 결정됨(D-058) |
| 42 | Q-C2b | NOTES_C l.126 ② · N-C06 | 정본 | CE §7.3 LIM-T6(1233) | 표현 계약 이행 방식 = 계획 합이 ①~③을 넘으면 전체 비례 축소 | 결정됨(D-058) |
| 43 | Q-C2c | NOTES_C l.126 ③ · N-C03·04·05 | 정본 | AR §7.2 BoardFrame(2483-2487) · PP §5.10 SV-1·SV-2(438-439) | BoardFrame 보조(`bind_services`·`set_quality`·`set_reduce_motion`·`get_update_mode`·`step_frame`·`update_render_size`·`capped_size`) · SV-1 1 MP = 10⁶ px·넘으면 내림·한 변 ≥ 64 · SV-2 30 Hz = ONCE/DISABLED 교대 | 결정됨(D-058) |
| 44 | CR-E2-DM | NOTES_E l.79(DM 몫) | 정본 | DM §3.2 키 표 · §10.6 메시지 키 규칙(1501) | `core.fail.cheer.*`·`core.validate.cheer` 예약 · 변형 `tip_key` = 변형 키 + `.hint` — CE 0.4.3 §10.2에는 반영됨, DM만 남음 | 결정됨(D-058 — 정본 맞춤) |
| 45 | CR-E3 | NOTES_E l.80 · N-E21 | 정본 | CE §9.4·§9.6 API · AR §5.14.5 StageSession | `ExecutionDebugger.set_cloud_params` + StageSession이 bind 때 1회(코드는 P3-G가 이미 함) | 결정됨(D-058) |
| 46 | CR-E4 | NOTES_E l.81 · N-E14 · AR 0.9.7 이력 | 정본 | AR §5.11 · CE §5.3·§6.10·§9.6 | 남은 보조: `ExecutionController.logger`·`get_normalized_run_ms()`·`allow_experimental`(N-G08) · `ExecutionDebugger.next_hint_level`·`bind_world`·`set_cloud_params` · `VmFrame.KEY_FIELDS`·`KEY_EXCLUDED`·`signature()`·`list()`·`of()` · `HeadlessRunner._make_world` | 결정됨(D-058 — 나머지 단계 6) |
| 47 | CR-E6 | NOTES_E l.83 · N-E07 | 정본 | CE §6.12 · MODULE_SYSTEM §3.7 | 실행할 수 없을 때 RunReport(`failed` · `internal_error` · details `program_missing` \| `world_unavailable: …` \| `program_invalid: <code>` \| `not_started`) | 결정됨(D-058) |
| 48 | CR-E7 | NOTES_E l.84 · N-E05 | 정본 | CE §13.4 VM-T45(1928) | 대조 픽스처 위치(`tests/support/`) — 시험 파일 안 내부 클래스 허용 또는 옮김 | **Queen**(§5 Q7) |
| 49 | N-E08 | NOTES_E l.59 | 정본 | CE §2.6 이유 표(322-326)·§3.4 | 편집기 거절·팔레트 문장 예의 `{max}` — DropTarget·PaletteItem에 max 인수가 없어 구현은 UI_UX §5.4 꼴("이 블록은 다 썼어") | **Queen**(일괄 승인 권장, §5 Q13) |
| 50 | CR-G2 | NOTES_G l.104 · N-G03 | 정본 | AR §5.14.5 · §5.11 · §5.8 프레임 구동(1341) · §7.1 Main 행(2400) · §7.2 | StageSession `attach_engine`·`prepare()`·`prepared(issues)`·`cloud_params()` · StageManager `poll()`·`is_draft_pending()`·`allow_experimental` · BoardPresenter `command_started` · PuzzleStage `get_controller()`·`teardown()` · EntityView `primary_generator`·`KNOWN_TYPES`·`SCRIPT_PATH` · BoardView `SCRIPT_PATH` · Main이 매 프레임 `stage_manager.poll()` | 결정됨(D-061) |
| 51 | CR-G4 | NOTES_G l.106 · N-G09 | 정본 | CE §10.3 goals_not_met 행(1636) · §6.6 EC-G2(1056) | `node_id` = 마지막 보이는 단계 문장, `command_seq` = 마지막 명령 seq | 결정됨(D-061) |
| 52 | CR-H1 | NOTES_H l.193 · N-H01 | 정본 | AR §7.2 · §7.4 S5(2550) | 화면 ↔ PuzzleStage 연결 시점(호스트 `child_entered_tree` → `bind_controller`) · CodingEditorScreen의 `refresh_run_view` · SceneManager `SCREEN_ROUTES`·`has_destination` · PauseMenu `leave_items` · BoardPresenter `sync_calls` · BlockEditor `step_badge_key()` | 결정됨(D-063) |
| 53 | CR-H3 | NOTES_H l.195 · N-H05 | 정본 | CE §9.4·§9.6 · PP §5.7 | 화면은 `step_info_changed`를 구독하지 않고 프레임마다 `get_step_info()` 1번(측정 근거: 구독 시 +4.5~6 µs/단계 — NOTES_M §4.1) | 결정됨(D-063) |
| 54 | V-REQ8 | NOTES_V l.100 · NOTES_F N-F-01 l.59 | 정본 | AR §7.2 | CodingEditorScreen `bind_controller`·`compute_layout`·`layout_problems` · BoardOverlay `set_projector`·`show_path`·`show_hint`·`set_rhythm`·`fold_failure`… · BoardFrame `request_redraw` · BlockEditor 조회 보조(`get_program`·`is_compact`·`is_locked`·…·`instant_program_for_node/item`). N-V14 덕 타이핑 제안은 N-V23에서 폐기 — 적지 않음 | 결정됨(D-061) |

### 1-E. UX·게임·성능 정본 (UI_UX · GAME_DESIGN · WF · PERFORMANCE_PLAN · release/perf)

| # | ID | 출처 | 종류 | 바꿀 파일(§) | 무엇 | 결정 상태 |
|---|---|---|---|---|---|---|
| 55 | Q-C1 | NOTES_C l.125 · N-C15·16 | 정본 | PP §5.4 SH-3(355)·§6 glow(461)·§11 OPT-4c·5b(722-723) · UI_UX §4.6 "실측 필요"(478)·§12.1 U-UX-02(1331) · AR §15 U-AR-14(3010) | 퍼즐 그림자 거리 = max(표 값, 카메라 → 맞춤 상자 먼 꼭짓점 + 2 m) · 퍼즐 SubViewport glow 끔(high 순백 80.6 %) · own_world_3d 조명·그림자·안개 실측으로 미결정 닫기 | 결정됨(D-058 Q-C1) |
| 56 | Q-C2d | NOTES_C l.126 ④ · N-C10 · NOTES_G N-G23 l.79 | 정본 | UI_UX §4.7 맞춤 줄(491) | yaw = 남쪽(+Z)에서 동쪽으로 15°, 여백 6 % = 정규 좌표 ≤ 0.88, 투영한 상자 가운데 맞춤(높이 채움 79 → 88 %) | 결정됨(D-058·D-060) |
| 57 | V-REQ2 | NOTES_V l.94 · N-V09 | 정본 | UI_UX §4.7 칸 크기 하한(492) · §11.2 UX-A10 행(1275) | "≥ 40 px(추정)" → 실측 기준: 8꼭짓점 전 보드 엄격 · ≤ 8×8 가운데 칸 R ≥ 40 · C ≥ 32 · 10×10~16×16·iso_low = 보고 줄 · `hills_8x8` 탐침(D-062) | 결정됨(D-060) |
| 58 | GD-1 | NOTES_H l.196 · STEP4_BRIEF l.18 · NOTES_V l.94 | 정본 | GAME_DESIGN §4.2.1(346-353) · §4.2.2 iso_low(363) · 결정 표(43) · U-DM-04(1023 "40 px과 일치") | W1 설계 규칙(8×8 + 높이 차 ≥ 3 `iso_default` → top_down·작은 보드·높이 차 줄이기) · 12×12 Compact 위험(P5 재검토) · iso_low 깊이 ≈ 너비 0.7배(작은 보드·완만한 피치) | 결정됨(D-060·D-062·D-063) |
| 59 | V-REQ1 | NOTES_V l.93 | 정본 | UI_UX §11.2 UX-A03 행(1268) | xx × Compact(논리 너비 < 1760) 제어 바 넘침 = "사람 확인 요청" 보고 줄(실패 아님), 실패 패널은 예외 없음 · P6·P7 Compact 두 줄 제어 바 재검토 | 결정됨(D-059) |
| 60 | N-H14 | NOTES_H l.88 | 정본 | UI_UX §11.2 UX-A03 행(1268) | 판정 = 보이는 사각형(자르는 조상 `clip_contents`까지 적용) — 다 가려진 컨트롤은 판정 밖(도구 몫은 #79 CR-F4) | 결정됨(D-063) |
| 61 | D-REQ6 | NOTES_D l.118 · N-D-02·03 | 정본 | UI_UX §11.2 UX-A01·A02 행(1266-1267) | 편집기 보조 ≥ 48 대상 = 그룹 `ui_aux_target` · 제어 바 16 = 변형 `ControlBarButton`·`RunButton` | 결정됨(D-058) |
| 62 | Q-D1 | NOTES_D l.122 · N-D-01 | 정본 | UI_UX §1.2 UX-R01(49) | 주 행동 없는 화면(설정 WF-11 §1)·누를 것 없는 화면(부팅·토스트) 예외 — 근거 = 시험의 `NO_PRIMARY`·`NOTHING_TO_PRESS` 표 | 결정됨(D-058) |
| 63 | CR-E5 | NOTES_E l.82 · N-E09 | 정본 | UI_UX §6.15(931) · §12.4(1397) | `core.debug.sense.clear.cloud` → `core.debug.sense.blocked.clear.cloud`(CE §9.3·DBG-T10·카탈로그와 같게) | 결정됨(D-058) |
| 64 | CR-F3 | NOTES_F l.166 · N-F-04·05·08·09·13 | 정본 | UI_UX §4.3 블록 줄(395 "64 + 간격 8") · §5.2 · §1.5 아이콘만 목록 · §5.7 | 줄 간격 8 → 12(UX-R06, 10줄 그대로) · 끄는 동안 "틈 벌어짐" → 겹쳐 그린 미리 보기 · Compact 머리줄 "● 기록하기" 아이콘만 · 도구 띠 2×2 · 여러 개 뺌 안내 = 편집기 말풍선 + [되돌리기] | 결정됨(D-061) · §5.2 갈래 **Queen**(§5 Q8) |
| 65 | N-F-20 | NOTES_F l.77 · PLAN l.131(868dfdd) | 정본 | UI_UX §4.3 ProgramArea·Palette 내부(395·397) · §4.4 Compact(411-412) · §9.1 · (필요하면) WF-06 | 팔레트 ▲를 머리줄에서 아래 띠(▲▼)로 · "내 코드" 제목을 내용 맨 위 줄로 · 맞춤 라벨 규칙(100 → 85 % → 띄어쓰기 2줄 → 마지막 수단 줄바꿈) | 결정됨(Queen — 단계 3 후속 수정 병합) |
| 66 | N-H06 | NOTES_H l.199·l.73 · NOTES_F N-F-18 ⑥ l.78 · D-063 | 정본(+코드 갈래) | UI_UX §5.6(618)·§6.3(740-746)·§6.4(752-754) · (코드 갈래) `block_editor.gd`·`program_area_view.gd`·`coding_editor_screen.gd` | 편집기 한 단계 표시 범위: 지금 = 꼬리표 1 + 변수 띠 값(한 단계 모드만) · 없음 = 고른 분기 흐림·식 값 "= 6"·"다음" 점선·실행 중 변수 값 | **Queen**(범위, §5 Q9) |
| 67 | V-REQ3 | NOTES_V l.95 · N-V01·02·04·06 | 정본 | UI_UX §4.4 Compact ControlBar(410) · §4.3 ControlBar(393)·TopBar(391) | Compact 버튼 간격 12 → 16 · Compact 실행 176×64 → 200×80 · 버튼 칸 = 정본 이상 + 글자 맞춤, 상태 칩 = 남는 너비·좁아짐 단계 · 보상 미리보기 = P4 | 결정됨(D-061) |
| 68 | V-REQ4 | NOTES_V l.96 · N-V08·10 | 정본 | UI_UX §4.3·§4.4 제목 블록 · §6.8 실패 패널 | Regular 미션 두 줄 허용·칩 수 줄이기, Compact 미션 말줄임 · 실패 패널 높이 = 줄 수 있는 높이 + 몸통 넘김(머리말·단추 늘 보임) | 결정됨(D-059 ②·D-061) |
| 69 | V-REQ5 | NOTES_V l.97 · N-V05 | 정본(+도구 갈래) | UI_UX §9.3 L-3(1158) · §1.3 표(76-91) · §11.2 UX-A07 방법 칸(1272) · (갈래) `tools/development/text_limits.json` | 범주 표 정본 위치(지금 파일 없음 — 시험 `RULES`) · §1.3에 없는 범주 행(상태 칩·한 단계·사건·박자·배너 줄 30/64, 편집기 안내 줄 30/64, `core.dialog.*.body` 40/90, 자리표시자 2자) | 행 추가 = 결정됨(D-061·Queen 수용) · 위치 **Queen**(§5 Q10) |
| 70 | V-REQ6 | NOTES_V l.98 · N-V03·13 | 정본 | UI_UX §6.4(752) · §6.9(833) · §12 | `core.ui.event.<SimulationEvent.type>`(16)·`core.ui.rhythm.next_appear|next_vanish` · "살펴볼 것" = ⚠ + 개수(전문 = 툴팁), 누르면 보드 말풍선으로 하나씩 | 결정됨(D-061) |
| 71 | V-REQ7 | NOTES_V l.99 · N-V16 | 정본 | PP §5.10 SV-2 ②(439) | 움직임 줄이기 편집 중 ONCE = 상태 변화 + 크기·3D 씬·카메라 변화 때도 | 결정됨(D-061) |
| 72 | N-V19 | NOTES_V l.84 | 정본(또는 코드) | UI_UX §6.3 발자국 길 행(745) · (코드 갈래) `presentation/hud/overlay_marks.gd` | 번호 = 그 칸에 처음 들어간 `Command.seq`(정본) vs 구현 = `get_path_cells()` 순서(칸마다 최근) | **Queen**(일괄 승인 권장, §5 Q11) |
| 73 | CR-H2 | NOTES_H l.194 | 정본 | `docs/game-design/wireframes/WF-10_pause_menu.md`(18·35) | 떠나는 항목 = 목적지 화면이 있을 때만(P3 = 없음, D-061) · 섬으로 `core.ui.pause.to_hub` · 월드맵 키 `core.ui.world_map` → 실제 `core.ui.menu.world_map` | 결정됨(D-063) |
| 74 | D-REQ4 | NOTES_D l.115 | 정본 | PP §2.3 "v0.5 실제 런처"(208) · `docs/release/perf/MEASUREMENT_FORM.md` · `docs/release/perf/WINDOWS_BENCH_HOWTO.md` | 런처 인수 `--cpu-max-pct`·`--cpu-sample-s`(시험 전용 `--cpu-override`·`--mc2-metric`) · conditions.json `mc2_metric`·`cpu_load_pct_10s_before`·`load_avg_1m_record` (+ P3-M이 더한 `--layout`·`--puzzle-mode`·`--puzzle-program`·`--plan p3`·`frames_drawn`) | 결정됨(D-058) |

### 1-F. 화면 코드·도구·시험 인프라

| # | ID | 출처 | 종류 | 바꿀 파일(§) | 무엇 | 결정 상태 |
|---|---|---|---|---|---|---|
| 75 | CR-F2 | NOTES_F l.165 · N-F-03 · NOTES_D N-D-04 l.84 | 코드·시험 | 새 `presentation/ui/theme/block_styles.gd`(BlockStyles — UI_UX §7.8 경로) · `presentation/editor/block_view.gd` `CATEGORY_FILL` 등(17~) · `tests/integration/ui/test_theme_tokens_fonts.gd` `SPEC_BLOCKS`(29) | 블록 색 표를 BlockStyles로, UX-A05가 정본 사본 대신 코드 값을 잰다 | 결정됨(D-061) |
| 76 | CR-G1 | NOTES_G l.103 · N-G07 | 시험·데이터(또는 정본) | `tests/unit/presentation/procedural/test_lowpoly_generators.gd` · `core/data/assets/asset_keys.json`(75 npc) / DM §1.6 | visual kind source 대조(리그로 그리는 npc) — 시험 확대 + `procedural:npc_basic` 또는 지금 꼴(`res://…/entity_view.gd`)을 DM §1.6 예에 | 결정됨(D-061) · 갈래 **Queen**(§5 Q14) |
| 77 | Q-H2 | NOTES_H l.198 | 시험 | `tests/ui/test_block_editor_scenarios.gd`(75·84·94·102 `+ 0.15`) | 고정 벽시계 기다림 → "유령 0이 될 때까지(상한)" — 기대 그대로 | 결정됨(D-063) |
| 78 | D063-② | BRIEF D-063 (R-β로 넘긴 ②) | 코드 | `presentation/editor/block_editor.gd` 꼬리표(`step_badge`) 배치 | 한 단계 꼬리표가 "내 코드" 머리·「시작」 블록을 가림(h_04) | **Queen**(§5 Q15 — R-β 전 단계 6에 넣을지) |
| 79 | CR-F4 | NOTES_F l.167 · N-H14 | 도구 | `tools/development/ui_check.gd` `hit_controls`(지금 clip 처리 없음) · (선택) `tests/ui/test_puzzle_layout_windowed.gd` `visible_rect`(92) | 자르는 조상 사각형 밖 컨트롤 제외·일부 보이면 보이는 부분 — 지금은 창 시험에만 있어 headless UX-A01·A02는 옛 규칙 | 결정됨(D-063) |
| 80 | D-REQ1 | NOTES_D l.109 | 도구(대장) | `assets/THIRD_PARTY.md` 머리 3~4행 | PS-T08 범위 문장(옛 "`addons/` 폴더마다, `assets/fonts/` 파일마다 … 확장은 요청 중") → "`addons/**`·`assets/**` 모든 파일 = 표 행 또는 자체 제작 접두어(TEST_PLAN v0.7.7 C-13)" | 결정됨(D-058) |
| 81 | D-REQ3 | NOTES_D l.113 | 도구 | `tools/development/summarize_bench.py` 머리 주석(11-12) · 요약 문장(722) | MC-2 문구 "macOS·Linux load" → "macOS·Windows CPU 10 s ≤ 15 %, Linux load"(판정 코드 `MC2_KEYS` 그대로) | 결정됨(D-058) |
| 82 | D-REQ5 | NOTES_D l.117 · N-D-10 | 정본 | TEST_PLAN §4.1 C6 행(690) | 분석기 파이썬 시험 "지금 20개 · 18개 아래" → 24개 · 24 아래면 실패 | 결정됨(D-058) |
| 83 | CR-G3 | NOTES_G l.105 · N-G10 | 정본 | TEST_PLAN §3.4 머리(339) | IT-CE 프레임 = `simulate_frames` 또는 같은 Tween·tick을 FakeClock + `custom_step`으로(결정적) | 결정됨(D-061) |
| 84 | Q-F3 | NOTES_F l.170 | 도구 | `tools/ci/ci_pipeline.py`·`tools/ci/judge_ci.py`(W1) | W1 공통 사전 조건 "창이 그렸음"(못 그리면 W1 = 실행 대기) | **Queen**(§5 Q16) |
| 85 | S-OBS | NOTES_S l.151 | 도구(선택) | `tools/ci/extract_planned_tests.py` | 이름 칸 첫 백틱 뒤 꼬리가 `name`에 붙음(`SCN-03 name = "test_block_editor_drag_and_tap\` (P3) (창 모드)"` — 실측, R 게이트 영향 없음) | **Queen**(선택, §5 Q17) |
| 86 | N-D-09 | NOTES_D l.97 | 도구(선택) | `tests/performance/launcher/run_bench.ps1` `Wait-Conditions`(104-113) | 표본 10 s + 쉼 `McPollS` = 주기 20 s ↔ PP §3.1 "10 s마다" | **Queen**(선택, §5 Q18) |

## 2. 파일별 묶음 (같은 파일을 두 작업자가 고치지 않게)

### 2.1 파일 → 항목

| 파일 | 항목 # (ID) |
|---|---|
| `docs/coding-system/CODING_ENGINE.md` | 2(R-A2 문구) · 12(VM-V7) · 13 · 14 · 16(정본 갈래) · 17 · 19 · 20(갈래 b) · 21 · 24 · 25(수치) · 32 · 33 · 34 · 35 · 39 · 40(갈래) · 41 · 42 · 45 · 46 · 47 · 48 · 49 · 51 · 53 |
| `docs/coding-system/prototype/gen_catalog.py` | 35 |
| `docs/architecture/ARCHITECTURE.md` | 15 · 20(갈래 b) · 26 · 31(대안) · 38 · 43(AR 몫) · 45 · 46 · 50 · 52 · 54 · 55(U-AR-14) |
| `docs/architecture/DATA_MODEL.md` | 20(갈래 b) · 31 · 36 · 37 · 40(갈래) · 44 · 76(갈래) |
| `docs/module-system/MODULE_SYSTEM.md` | 47 |
| `docs/game-design/UI_UX_SPEC.md` | 35 · 55 · 56 · 57 · 59 · 60 · 61 · 62 · 63 · 64 · 65 · 66 · 67 · 68 · 69 · 70 · 72 |
| `docs/game-design/GAME_DESIGN.md` | 58 |
| `docs/game-design/wireframes/WF-10_pause_menu.md` · `WF-06_coding_editor.md`(필요 시) | 73 · 65 |
| `docs/game-design/worlds/mystery_forest.md` · `worlds/sim/world_texts.py` | 35 |
| `docs/quality/PERFORMANCE_PLAN.md` | 21 · 24 · 25(수치) · 27 · 43(PP 몫) · 53 · 55 · 71 · 74 |
| `docs/release/perf/MEASUREMENT_FORM.md` · `WINDOWS_BENCH_HOWTO.md` | 74 |
| `docs/quality/TEST_PLAN.md` | 18(문서 갈래) · 24(PB-T07) · 28 · 29 · 82 · 83 |
| `docs/_shared/BRIEF.md` §4 | 35 (Queen 파일) |
| `tools/ci/ci_pipeline.py` | 28 · 29 · 84 |
| `tools/ci/run_tests.sh` | 28 |
| `tools/ci/judge_ci.py` | 84 |
| `tools/ci/extract_planned_tests.py` | 85 |
| `tools/development/ui_check.gd` | 79 |
| `tools/development/layer_rules.json` · `layer_check.gd` · `tests/fixtures/layer_check/**` · `tests/unit/tools/test_layer_rules.gd` | 3(R-14 규칙·견본) |
| `tools/development/summarize_bench.py` | 81 |
| `tools/development/text_limits.json`(새 — 갈래) | 69 |
| `assets/THIRD_PARTY.md` | 80 |
| `tests/performance/bench/vm_microbench.gd` · `tests/performance/test_vm_step_cost.gd` | 24 |
| `tests/performance/launcher/run_bench.ps1` | 86 |
| `core/application/coding/execution_controller.gd` | 1 · 2 · 7 · 8 · 21 |
| `core/application/coding/execution_debugger.gd` | 3(질의 갈래) · 23 |
| `core/application/coding/run_options.gd` · `core/domain/coding/execution_limits.gd` | 9(run_options 머리말) · 21(상한 인수) |
| `core/application/coding/failure_explanation.gd` · `core/domain/coding/step_result.gd` | 9 |
| `core/domain/coding/program_interpreter.gd` | 12 · 20 · 22 |
| `core/domain/board/board_simulation.gd` · `board_snapshot.gd` | 20 |
| `core/application/stage/stage_session.gd` | 3 · 11 |
| `core/domain/stage/stage_evaluator.gd` | 40 |
| `localization/{ko,en}/coding.json` | 40(문장 갈래) |
| `tests/unit/coding/test_execution_controller.gd` | 1 · 7 · 8 · 21 |
| `tests/unit/coding/test_program_interpreter.gd` | 12 · 20 · 22(회귀) |
| `tests/unit/coding/test_execution_debugger.gd` | 23(회귀) |
| `tests/unit/board/test_board_simulation.gd` | 20(갈래 b — SIM-T52) |
| `tests/unit/stage/test_stage_evaluator.gd` | 18(시험 갈래) · 40 |
| `presentation/editor/coding_editor_screen.gd` | 2 · 3 · 4 · 26 · 66(코드 갈래) |
| `presentation/editor/block_editor.gd` | 6 · 66(코드 갈래) · 78 |
| `presentation/editor/program_area_view.gd` | 66(코드 갈래) |
| `presentation/editor/block_view.gd` · 새 `presentation/ui/theme/block_styles.gd` | 75 |
| `presentation/hud/board_overlay.gd` | 5 |
| `presentation/hud/overlay_marks.gd` | 72(코드 갈래) |
| `presentation/puzzle/puzzle_stage.gd` · `presentation/app/scene_manager.gd` | 26 |
| `core/data/assets/asset_keys.json` | 76 |
| `tests/integration/coding/test_puzzle_assembly.gd` | 2 (+ 3·4·5·6 회귀 시험 자리) |
| `tests/integration/coding/test_execution_safety.gd` | 10 |
| `tests/integration/ui/test_screen_hit_areas.gd` | 9 · 10 |
| `tests/integration/ui/test_theme_tokens_fonts.gd` | 75 |
| `tests/unit/presentation/procedural/test_lowpoly_generators.gd` | 76 |
| `tests/ui/test_block_editor_scenarios.gd` | 77 |
| `tests/ui/test_perf_windowed.gd` · `tests/ui/test_explore_visuals.gd` | 30 |
| `tests/ui/test_puzzle_layout_windowed.gd` | 79(선택 — 공용 규칙으로 바꿀 때) |
| (보고서) PHASE3_REPORT 변형 표 | 10 (Queen) |

### 2.2 작업자 묶음 제안 (5묶음 + Queen — 소유 경로가 서로 겹치지 않음)

| 묶음 | 소유 경로 | 항목 # |
|---|---|---|
| **W1 엔진 코드** | `core/domain/**` · `core/application/**` · `core/data/**`(단 `core/data/assets/**` 제외) · `localization/{ko,en}/{coding,blocks,board}.json` · `tests/unit/{coding,board,stage,domain,application}/**` | 1 · 2(컨트롤러 몫) · 3(세션/디버거 질의 몫) · 7 · 8 · 9(core 3파일) · 11 · 12(코드·시험) · 18(시험 갈래) · 20 · 21 · 22 · 23 · 40 |
| **W2 화면 코드** | `presentation/**` · `assets/ui/**` · `core/data/assets/asset_keys.json` · `localization/{ko,en}/{puzzle,editor,ui}.json` · `tests/integration/{coding,ui,app,scene,localization,save}/**` · `tests/ui/**` · `tests/unit/presentation/**` | 2(화면·조립 시험 몫) · 3(화면 몫) · 4 · 5 · 6 · 9(시험 머리말) · 10 · 26(코드) · 30(조건부) · 66(코드 갈래) · 72(코드 갈래) · 75 · 76 · 77 · 78 |
| **W3 도구·시험 인프라·TEST_PLAN** | `tools/**` · `tests/fixtures/layer_check/**` · `tests/unit/tools/**` · `tests/performance/**` · `docs/quality/TEST_PLAN.md` · `assets/THIRD_PARTY.md` | 3(R-14 규칙·견본) · 18(문서 갈래) · 24(도구·PB-T07) · 25(측정 실행) · 28 · 29(보류) · 69(json 갈래) · 79 · 80 · 81 · 82 · 83 · 84 · 85 · 86 |
| **W4 엔진 계약 정본** | `docs/coding-system/**`(CE + `prototype/gen_catalog.py`) · `docs/architecture/{ARCHITECTURE,DATA_MODEL}.md` · `docs/module-system/MODULE_SYSTEM.md` | 2(CE 문구) · 12(VM-V7) · 13 · 14 · 15 · 16 · 17 · 19 · 20(계약) · 21(CE) · 24(CE §5.12) · 25(CE 수치) · 26(AR) · 31 · 32 · 33 · 34 · 35(CE·gen_catalog) · 36 · 37 · 38 · 39 · 40(DM·CE 갈래) · 41 · 42 · 43(AR) · 44 · 45 · 46 · 47 · 48 · 49 · 50 · 51 · 52 · 53(CE) · 54 · 55(AR U-AR-14) · 76(DM 갈래) |
| **W5 UX·게임·성능 정본** | `docs/game-design/**`(UI_UX_SPEC · GAME_DESIGN · wireframes · worlds — `sim/world_texts.py` 포함) · `docs/quality/PERFORMANCE_PLAN.md` · `docs/release/perf/{MEASUREMENT_FORM,WINDOWS_BENCH_HOWTO}.md` | 21(PP) · 24(PP) · 25(PP 수치) · 27 · 35(UI_UX·worlds) · 43(PP) · 53(PP) · 55(PP·UI_UX) · 56 · 57 · 58 · 59 · 60 · 61 · 62 · 63 · 64 · 65 · 66(정본) · 67 · 68 · 69(정본) · 70 · 71 · 72(정본 갈래) · 73 · 74 |
| **Queen** | `docs/_shared/BRIEF.md` · `docs/phase-reports/**`(PLAN·REPORT·STEP6_BRIEF) | 35(BRIEF §4) · 10(보고서 변형 표 행) · §5 결정 18건 |

**순서·의존(묶음 사이)**
1. Queen 결정(특히 Q1 VM-P1 · Q2 VM-P2 · Q3 · Q4 · Q5 · Q6) → 2. **정본 먼저**(AR §13.1): W4가 VM-P1·P2 계약(AR §5.2·DM TP-7·CE §5.9·§6.7·K-19)·R-D1·R-D2·R-D5·CR-E1을, W5가 PP §5.7 AP-PP-3을 먼저 고친다 → 3. W1 엔진(VM-P1~P4·R-A1·A2·A7·A8·A12) → 4. W2 화면(R-A2 IDLE 화면 몫·R-A3 소비 — W1이 만든 목표 진행 질의 API를 씀) → 5. W3가 R-14 규칙을 **마지막에** 켠다(화면이 고쳐지기 전에 켜면 CI가 깨짐).
- R-A2·R-A3는 두 묶음에 걸친다 — 파일로 나눈다(컨트롤러·세션·디버거 = W1, 화면·조립 시험 = W2, 규칙 = W3).
- M1 전·후 측정(#25)은 W1 병합 뒤 **조용한 때**(P3-M 규칙: load ≤ 4, 다른 Godot 없음) 지금 벤치 그대로 → 그다음 W3가 BENCH-07 방법(#24 VM-P5)을 바꾸고 → W4·W5가 수치를 정본에.
- #28 CR-M5는 W3 **한 커밋**(TEST_PLAN + `ci_pipeline.py` + `run_tests.sh`).
- #66 N-H06·#72 N-V19·#76 CR-G1은 Queen 갈래에 따라 W2(코드)·W4/W5(정본) 중 한쪽만 움직인다.
- 계획 ID·합계 불변(R4): #18(SC-T18)·#20 갈래 b(SIM-T52)·#24(PB-T07)는 ID 그대로 기대·방법 문구만 바뀐다 — 추출 전후 비교로 확인.

## 3. (참고) 단계 6 밖 — 목록에 넣지 않음

- Q-H1(D-063): 창 ID 판정은 단계 7에서 잠금 풀린 화면으로 재실행.
- Q-M3(D-064): Windows zip(`BoKo_bench_windows_faeb934.zip`) 실행 = 사람 몫 · PT-AB "판정 불가(A 유지)". (#86을 고치면 zip을 다시 만들어야 한다.)
- R-β(단계 5 둘째 검토): 아직 없음 — 결과가 오면 이 목록에 더한다(D-063이 넘긴 ①은 #3 R-A3로, ②는 #78로 이미 들어 있음).

## 4. 완료(main에 이미 반영) — 25

| # | ID | 근거 |
|---|---|---|
| C1 | CR-19(NOTES_S l.224) | CE 0.4.2 §1.3·§1.5 · `localization/ko/blocks.json` 72 "될 때까지 반복"·78 "목표에 왔나?" |
| C2 | Q-7(NOTES_S l.227) | CE 0.4.2 §1.5 · ko·en `blocks.json` `core.func.preset_a~h` |
| C3 | CR-A4(NOTES_A l.77) | ko·en `coding.json` `core.editor.drop.function_limit`·`bad_slot`(각 2키) |
| C4 | Q-A1(NOTES_A l.78) | ko·en `blocks.json` `core.var.preset_a~h`(P3-F) |
| C5 | CR-B1(NOTES_B l.90) | `localization/{ko,en}/board.json`(D-058 수용) |
| C6 | CR-B2(NOTES_B l.91) | `tests/unit/localization/test_core_catalogs.gd` 109·143·147 `not LocKey.is_asset_key` |
| C7 | CR-B3(NOTES_B l.92) | `core/data/assets/asset_keys.json` `core.visual.*` 18개(P3-G) |
| C8 | CR-E2 — CE·R1 몫(부분) | CE 0.4.3 §10.2 cheer_key·변형 tip_key · `docs/_shared/review/r1/check_ids.py` 474-475 cheer 제외 · `check_misc.py` 36 변이 표 건너뜀 (DM 몫 = #44) |
| C9 | CR-E4 — 일부(부분) | AR 0.9.7 §5.11 `set_input_limits`·`get_innermost_loop_id` (나머지 = #46) |
| C10 | CR-E3 — 코드 몫(부분) | `stage_session.gd` 8·41·67 `attach_engine`이 logger·`set_cloud_params` 넣음 (정본 = #45) |
| C11 | CR-F1(NOTES_F l.164) | AR 0.9.8 §7.2 `bind_services`·`set_reduce_motion`·`show_issues` |
| C12 | Q-F2(NOTES_F l.169) | AR 0.9.8 §7.2 `BlockEditor.show_step_info(info: StepInfo)` + `block_editor.gd` 구현(P3-H) |
| C13 | Q-D2(NOTES_D l.123) | `tests/integration/ui/screen_tour.gd` 퍼즐 4상태(P3-H) |
| C14 | Q-D3(NOTES_D l.125) | NOTES_M §7 — 자동 점검 창 실행 M14 → `cam_close` 통과, `evidence/P3/m_playcheck_summary.md` |
| C15 | Q-D4(NOTES_D l.126) | `tests/integration/app/shell_fixture.gd` 9·52-55 벽시계 상한 |
| C16 | P3-D 요청 2(NOTES_D l.111) | `assets/THIRD_PARTY.md` 54 자체 제작 접두어 `icons/editor/`·`icons/ui/` 미리 등록(D-058) |
| C17 | P3-V 요청 9 · D-061(NOTES_V l.101) | `tests/integration/ui/test_screen_hit_areas.gd` 8·21-24 — `NOTHING_TO_PRESS`에 `coding_editor` 줄 없음 |
| C18 | Q-G1(NOTES_G l.107) | 병합 순서 V → G — 단계 4 run `20261207T125126Z-dfba032-3dmj` failed 0(L10N-T03 통과) |
| C19 | Q-G3 · D-061(NOTES_G l.109) | `presentation/app/scene_manager.gd` 32 `SCREEN_ROUTES`·105 `has_destination` · `pause_menu.gd` 84 `leave_items` |
| C20 | D-062 — 시험 몫(부분) | `tests/integration/ui/test_puzzle_board_fit.gd` 35 `PROBES = ["hills_8x8"]` 음성 시험 (GD 정본 = #58) |
| C21 | D-059·D-060 — 시험 몫(부분) | UX-A03·A08 xx 보고 줄(`is_xx_compact_bar_line`·`test_xx_exemption_is_narrow`)·UX-A10 실측 기준(NOTES_V N-V09·N-V22) (정본 = #57·#59) |
| C22 | Q-B2 · Q-C3(검증 기준) | D-058 "작업자 검증 = R1 + R3(창 모드만)" — 문서 변경 불필요 |
| C23 | 부록 C C-1~C-14·C-16 | 단계 0~2 반영(AR 0.9.5 · CE 0.4 · DM 0.7.4 · UI_UX 0.4.3 · TP 0.7.7 · PP 0.5.1 이력 · C-16 `quality_presets.gd` 주석 P3-C). C-15만 남음(#28) |
| C24 | Q-M1(NOTES_M l.237) | D-064 수용 — PT-AB 보고서 `docs/release/perf/2026-12-07_M4-DEV_P3_puzzle_view_ab.md` "잠김 Yes(그림 확인)" |
| C25 | N-H09(NOTES_H l.79) | D-063 수용 — ES-T09 프레임 tick 벽시계 = 기록 전용(변경 불필요) |

## 5. Queen 결정 필요 — 18 (선택지 · 권장)

| Q | 항목 | 선택지 | 권장 |
|---|---|---|---|
| Q1 | #20 VM-P1 범위 | (a) 열쇠 정의 유지(스냅숏 정규 직렬화) + BoardSimulation **상태 세대 캐시**(apply_command·tick이 세대를 올리고, 같은 세대면 저장한 문자열 재사용) — AR3-020·SIM-T52 그대로, 정본은 캐시 한 줄 (b) 열쇠 = 실행 중 바뀌는 상태만 — AR §5.2·DM TP-7·§10.5·CE VM-E2a·SIM-T52 기대 개정 + 완전성 논증 다시 | **(a) 먼저** → 같은 벤치로 전·후 측정(명령 없는 반복은 보드가 안 바뀌어 열쇠 비용 ≈ 0). 명령 있는 반복 머리(최악 보드 1.56 ms/열쇠)는 VM-P2가 프레임을 묶으므로 (b)는 측정이 요구할 때만 |
| Q2 | #21 VM-P2 시간원 | (a) `ClockPort` 그대로 + 상한을 인수로(`frame_time_cap_ms`, 0 = 끔) — HeadlessRunner(VirtualClock)·시험은 끔 (b) 상한 전용 실시간 시계(`Time.get_ticks_usec`)를 따로 — "시간원 하나"(K-19·LIM-T0)는 시간 한도에만이라고 문구 정리 (c) `ClockPort` 그대로 모든 곳 — headless 루프 수·LIM-T8 누적·EC-T38·IT-CE-15 기대 재검토 | **(a)** — D-064 문구("ClockPort") 유지, headless 결과·EC-T38 불변, FakeClock 시험은 tick 안에서 시계가 안 가 영향 없음 |
| Q3 | #16 R-D4 "가장 안쪽 반복" | (a) 정본을 구현(실행 스택 — 함수 호출 너머 실제로 돌고 있는 반복)으로 (b) 구현을 블록 구조(문법상 그 노드를 품은 반복)로 | **(a)** — 아이에게 실제로 맴도는 곳을 가리키고 코드 변경 없음 |
| Q4 | #18 R-D6 SC-T18 | (a) 시험을 실제 ExecutionController(+ BoardSimulation) 보고서로(TEST_PLAN 문구 그대로, 파일 안 대역의 EC-G 규칙 중복 제거) (b) TEST_PLAN 기대를 "EC-G1~G3 규칙으로 만든 보고서(파일 안 대역 허용)"로 | **(a)** — 컨트롤러가 이제 실물, 규칙 이중 구현이 사라짐(`tests` 계층 참조 허용 확인) |
| Q5 | #27 CR-M4 SC-PUZZLE draw call | (a) 예산 = 3D(SubViewport)만 + 2D UI는 따로 한 행(실측 630) (b) UI 포함 전체로 두고 예산 상향 | **(a)** + U-PP-05를 "2D 포함" 실측으로 닫음 · medium 3D 427 > 400은 MM-3 엔티티 묶기 검토(기준 기기 측정 뒤 — P3 필수 아님) |
| Q6 | #40 N-B14 reach `{n}` | (a) `goals_not_met_failure`가 `n`(보코 칸 ↔ reach 칸 맨해튼 거리)을 채움 — reach 칸이 GoalStatus에 없어 DM §10.7 GoalStatus 선택 필드 또는 함수 인수 추가 (b) 문장에서 `{n}` 제거(CE §10.3 1637 · ko·en 카탈로그) | **먼저 재현 시험 하나**(화면에 "{n}"이 보이는지) → **(a)**(정본 문장 유지, 아이에게 구체적) |
| Q7 | #48 CR-E7 VM-T45 픽스처 | (a) CE §13.4 문구 "시험 파일 안 내부 클래스도 됨" (b) 픽스처를 `tests/support/`로 | **(a)** |
| Q8 | #64 CR-F3 §5.2 끌기 미리 보기 | (a) 정본을 "겹쳐 그린 미리 보기(점선 윤곽 + 레일 점)"로 (b) 정본 유지 — 틈 벌어짐 구현 | **(a)** + "틈 벌어짐은 P6 사람 확인 뒤 재검토" 메모 |
| Q9 | #66 N-H06 편집기 한 단계 표시 범위 | (a) 단계 6에서 나머지(분기 흐림 · 식 값 "= 6" · "다음" 점선 · 실행 중 변수 띠) 구현 (b) 정본에 "P3 = 꼬리표 1 + 변수 띠(한 단계)" 명시, 나머지 P6 + 보고서 미구현 표 (c) 실행 중 변수 띠 갱신(REQ-BLOCK-020 "실행 중 현재 값")만 단계 6, 나머지 P6 | **(c)** |
| Q10 | #69 V-REQ5 글자 수 범주 표 위치 | (a) `tools/development/text_limits.json`을 만들고 시험이 읽음(§9.3 L-3 그대로) (b) 시험 `RULES`를 정본으로 보고 L-3 문구 정정 | **(a)** — P4 모듈 카탈로그 검사(MT-130~137)도 같은 표를 써야 함 |
| Q11 | #72 N-V19 발자국 번호 | (a) 정본을 구현(지나간 길 순서 번호, 칸마다 최근)으로 (b) 구현을 `Command.seq`로(디버거가 칸과 seq를 함께 주는 API 추가) | **(a)** (일괄 승인 가능) |
| Q12 | #34 N-A(CE §2.5·§2.6·§3.4·§4.4 해석 기록) | 승인(정본을 구현 해석으로) / 구현을 정본대로 | **승인**(일괄) — 특히 N-A-02는 버튼 상태를 한 곳에서 계산하는 이점 |
| Q13 | #49 N-E08(CE §2.6·§3.4 `{max}`) | 승인(예 문장을 UI_UX §5.4 꼴로) / DropTarget·PaletteItem에 max 인수 추가 | **승인**(일괄) |
| Q14 | #76 CR-G1 npc visual source | (a) 시험이 visual kind에 RIG_SOURCES 허용 + npc → `procedural:npc_basic` (b) 지금 꼴(`res://presentation/puzzle/entity_view.gd`) 유지 + DM §1.6 예 한 줄 | **(b)** — 시험 완화 없음, 코드·데이터 그대로 |
| Q15 | #78 D063-② 꼬리표가 머리·「시작」을 가림 | (a) 단계 6에 넣음(꼬리표를 블록 오른쪽 바깥·아래로 + 겹침 시험) (b) R-β 결과를 기다림 | **(a)** — Queen이 그림(h_04)으로 본 결함, 고침 범위 작음 |
| Q16 | #84 Q-F3 W1 "창이 그렸음" 사전 조건 | (a) 도구화(못 그리면 W1 = 실행 대기) (b) 도구 변경 없이 D-063 Q-H1(게이트에서 잠금 풀린 화면 재실행) 운영으로 닫음 | **(b)** |
| Q17 | #85 S-OBS 추출기 이름 꼬리(선택) | (a) 이름 칸의 첫 백틱 쌍만 옮김 (b) 그대로 | **(a)** — 작고 R4 영향 없음(전후 추출 비교로 확인). 바쁘면 (b) |
| Q18 | #86 N-D-09 Windows MC-2 주기(선택) | (a) `run_bench.ps1` 쉼에서 표본 시간 빼기(주기 10 s) (b) 그대로 | **(b)** — 이미 만든 Windows zip을 다시 만들지 않게, P7 RD-LOW 전에 함께 |

## 6. Queen 결정 초안 (2026-12-08 — R-β 결과와 함께 D-065로 기록)
- Q1~Q18 모두 권장안 채택. Q1 = (a) 열쇠 정의 유지 + 상태 세대 캐시 → 같은 벤치로 전·후 측정, (b)는 측정이 요구할 때만. Q2 = (a) ClockPort + `frame_time_cap_ms` 인수(0 = 끔, headless·시험 끔). Q6 = 재현 시험 먼저 → (a). Q9 = (c) 실행 중 변수 띠(REQ-BLOCK-020)만 단계 6, 분기 흐림·식 값·"다음" 점선은 P6 + 보고서 미구현 표. Q8 = (a) + "틈 벌어짐은 P6 사람 확인 뒤 재검토". Q15 = (a) 단계 6.
- 묶음 W1~W5 + Queen(§2.2) 그대로, 순서: Queen 결정 → 정본(W4·W5) → 엔진(W1) → 화면(W2) → 도구(W3, R-14 규칙 마지막) · M1 전·후 측정은 W1 병합 뒤 조용한 때.
