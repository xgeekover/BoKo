# Phase 3 단계 6 — P3-L 엔진 계약 정본 메모

> 지시 = `PHASE3_STEP6_BRIEF.md` §2(Queen D-065)·§3(계약 C6-1~C6-7)·§4.3 · 항목 = `PHASE3_STEP6_INVENTORY.md` §2.2 "W4 엔진 계약 정본" 행 · 근거 = `PHASE3_REVIEW.md`(R-α ①~⑦, R-β ⑤)와 작업자 메모 `PHASE3_NOTES_{S,A,B,C,E,G,H,M,V,F}.md`.
> 시작 커밋 `565e9fe`(지시를 담은 커밋 — merge 불필요). 고친 파일 = 소유 경로만: `docs/coding-system/CODING_ENGINE.md`(0.4.4 → **0.4.5**) · `docs/coding-system/prototype/gen_catalog.py` · `docs/architecture/ARCHITECTURE.md`(0.9.8 → **0.9.9**) · `docs/architecture/DATA_MODEL.md`(0.7.4 → **0.7.5**) · `docs/module-system/MODULE_SYSTEM.md`(0.7.2 → 0.7.3) · 이 메모. 각 문서 변경 이력에 "Queen D-065" 행. 코드·시험·다른 정본은 고치지 않았다.

## 1. 진행 표

| 묶음 | 상태 |
|---|---|
| 계약 C6-1~C6-7 본문(AR·CE·DM) + Queen 선언 블록 주석 정리("본문은 P3-L" 3곳) | 완료 |
| R-α 정본 어긋남 ①②③④⑤⑦ · R-β ⑤ | 완료 |
| 목록 W4 항목(코드와 대조한 이름 기록 — CR-*·N-*·Q-*) | 완료(대기 2 — #24·#25 측정 뒤) |
| CR-H1(AR §7.2·§7.4 S5 조립 이름) — 다른 작업자 메모가 R1 API-USE를 통과하게 | 완료 |
| `gen_catalog.py` 옛 블록 이름 → 다시 생성·대조 | 완료 |
| 문서 R1 · R2 | ALL PASS · 종료 0 |

## 2. 항목별 처리 표

목록 # = `PHASE3_STEP6_INVENTORY.md` §1 행 번호. 상태: 완료 / 대기(이유) / 변경 요청(§4).

### 2.1 계약 C6-1~C6-7 (지시 §3)

| 계약 | 문서 § | 무엇 | 상태 |
|---|---|---|---|
| C6-1 | CE §9.6(규칙 DBG-G1~G5 표 + 선언 주석) · §9.4 StepInfo `tick`·`next_tick_cloud` 주석·"박자" 행 · AR §5.11 디버거 줄 · DM §14 GoalStatus 행 | `get_goal_status()` = 표현까지 끝난 상태의 목표 진행(완료 통지를 받은 명령까지 — `on_outcome`에서 평가) · prepare·reset(IDLE) = 그 보드의 처음 상태 값 · 끝나면 끝 스냅숏(= `RunReport.goal_status`) · 해 보기는 갱신 안 함 · StepInfo 박자도 표현 기준 · 화면은 이 질의 + `StageSession.cloud_params()` + StepInfo만 | 완료 |
| C6-2 | CE §3.2 ED-R4(+ ED-BATCH 행에 차례 적용·실패 시 되돌림·빈 묶음 = 기록 없음) · AR §7.2 BE-3 | 「모두 지우기」 = `EditOp.composite` 하나(EditOp 14종 그대로): main 문장 `remove_node` → 함수 정의 `remove_function`(부르는 쪽 먼저) · 잠긴 노드는 넣지 않음 · 변수 선언 그대로 · 되돌리기 1칸 · 이미 비었으면 연산 없음 · 실행 중 잠금 같음 | 완료 |
| C6-3 | CE §6.8 **EC-W3** · §6.7 tick이 ENDING이면 감시만 · §6.2 내부 사건 행 · AR §5.11 v0.9.9 줄 ② · DM §7.11 LIM-2 줄 | ENDING 진입 때 EC-W1과 같은 감시(잘린 dt 누적, 일시정지 이유 있으면 안 셈) → 넘으면 경고 `outcome_presentation_timeout` → `outcome_presented(g)`와 같은 처리 | 완료 |
| C6-4 | CE §0 K-12·K-19 · §6.7(의사 코드 + 채택 줄) · §6.12 진행 행 · §7.1 표 한 행 · §14.1 PP 행 · §14.2 U-CE-06 · §14.4 AP-PP-3 "채택" · AR §5.6 줄·§5.11 v0.9.9 줄 ①·HeadlessRunner 주석 · DM §7.11 "Core 전용 필드" · MS §3.7 ③ | `ExecutionLimits.frame_time_cap_ms: float`(제품 2.0, 0 = 끔) — `ClockPort`로 tick 안 경과를 재고 넘으면 그 tick을 끝냄(DET-4). headless(VirtualClock + InstantPresenter)는 사본에 0. Core 기본만 — 스테이지 필드 아님(`merge`가 core 값을 옮김, 스테이지 JSON에 쓰면 `STAGE_LIMITS_INVALID`) | 완료 |
| C6-5 | CE §5.9 **VM-E2e** · AR §5.2 `state_key()` 주석 · DM §6.3 TP-7 | 상태 세대(상태를 바꾸는 모든 경로 +1) — 같은 세대·같은 `L`이면 지난 문자열 재사용. 열쇠 정의·SIM-T52·AR3-020 그대로(분류: 세대 = ④, 캐시 = ③) | 완료 |
| C6-6 | AR §7.2 선언 주석 + **BE-1·BE-2** · CE §9.4 "변수" 행 | `BlockEditor.show_variable_values(values)` — `refresh_run_view`마다 모드와 상관없이, 끝난 뒤 유지, IDLE에서 비움. `show_step_info`(꼬리표)는 한 단계 전용 | 완료 |
| C6-7 | AR §2.4 **R-14 문구**(① 이름·경로 ② `get_world` — 편집기·HUD) · §5.14.5 SS-1 · CE §3.1 경계 표 · §9.6 DBG-G5 | "ExecutionController만 쓴다" + 세션을 거친 월드 포트 받기 금지(이름 기준, R-19와 같은 잡는 법). ② 규칙·견본은 P3-K가 P3-J 병합 뒤 켠다. `presentation/puzzle/**`는 대상 아님 | 완료(문구) — 규칙은 P3-K |

### 2.2 R-α 정본 어긋남 · R-β ⑤

| ID | 목록 # | 문서 § | 무엇 | 상태 |
|---|---|---|---|---|
| ① | 13 | CE §6.1 그림 + 그림 아래 문단 | `PAUSED → RUNNING/STEPPING: resume()`(멈추기 전 모드) · "그림과 표가 다르면 표" | 완료 |
| ② | 14 | CE §6.2 WAITING 행 step 칸 · 새 문단 "WAITING 완료 때의 이유 집합" · AR §5.11 줄 ④ | 한 단계 모드의 표현 완료 = 다른 이유가 있어도 언제나 `user`(결과 {r, user}) — A1 재현 순서 기록 | 완료 |
| ③ | 15 | AR §2.4 R-14 | 위 C6-7 | 완료 |
| ④ | 16 | CE §7.2 표 아래 줄 | "가장 안쪽 반복" = 실행 스택(함수 호출 너머) — Q3 (a), 구현 `get_innermost_loop_id()`(프레임 스택 — 코드 확인) | 완료 |
| ⑤ | 17 | CE §6.4 EC-GEN1 | 호출의 몫: 실행 중 reset·close = +1, restart = +2, ENDING의 stop = 그대로, ENDING의 reset·restart·close = 건너뛰기 → 각자 몫 | 완료 |
| ⑦ | 19 | CE §6.2 내부 사건 VM `command` 행 | `node_entered(statement_id, g)` → WAITING → dispatch(코드 순서 확인) | 완료 |
| ⑥ | 18 | — | SC-T18은 TEST_PLAN·시험 몫(Q4) — W4 밖 | 해당 없음 |
| A2 | 2 | CE §6.2 IDLE·끝 상태·EXPLORED의 prepare 칸 · §6.3 **IDLE 불변식** 문단 · §9.1 · AR §5.11 줄 ③ | prepare = 디버거 지움 | 완료 |
| A8 | (P3-I) | CE §6.2 PAUSED 행 | 다른 이유가 남은 run·step, 없는 이유 resume = 무시 + `ignored_call` | 완료(정본 문구) |
| A12 | 12 | CE §5.8 VM-V4·V5·V7 | VM이 리터럴도 범위 확인(VM-V7 "식 결과·리터럴", VM-V4 `value_number` = 정수 범위) | 완료 |
| A6 | (P3-J) | CE §11.4 | 기록하기 ▶ = 넣은 노드로 실행 | 완료(정본 문구) |
| R-β ⑤ | — | CE §10.3 `collect_*` 행 · DM §10.6 goals_not_met 행 | 문장 `{item}` + `message_args.item` = 대상 `entity_type`. 화면 표시 이름 = `core.mechanic.<item>.name` 번역 — 번역 자리는 §4 변경 요청 1·§5 결정 요청 Q-L1 | 완료(이름 번역 경로는 결정 요청) |

### 2.3 목록 W4 행

| # | ID | 문서 § | 무엇 | 상태 |
|---|---|---|---|---|
| 12 | R-A12 | CE §5.8 | 위 A12 | 완료 |
| 20 | VM-P1 | CE §5.9 VM-E2e · AR §5.2 · DM TP-7·§10.5 | Q1 (a) — 위 C6-5 | 완료 |
| 21 | VM-P2 | CE §6.7·§7.1·K-12·K-19·§14.4 | Q2 (a) — 위 C6-4 | 완료 |
| 24 | VM-P5·CR-M3 | CE §5.12 | BENCH-07 방법 바뀜(tick 루프만) — **#25 전·후 측정 뒤**에 적는다(목록 §2 순서). 지금은 §5.12에 "Phase 3 실측" 행으로 시제품 값을 프레임 근거로 쓰지 않는다는 것과 대기만 적음 | **대기**(P3-K 측정) |
| 25 | M1-측정 | CE §5.12·§7.1(수치) | 고친 뒤 값 — 같은 이유로 대기. 이미 확정된 실측(최악 보드 109.6 ms · 단계 548 µs · 열쇠 1,562 µs — D-064)만 §5.12·§6.7·§7.1에 기록 | **대기**(P3-K 측정) |
| 26 | CR-M1 | AR §5.14.3 PUZZLE 행 · §7.2 CodingEditorScreen 머리 주석 | 화면·PuzzleStage가 `perf_sampler`로 `vm_sim`·`editor` 계측 + `set_vm_steps_this_frame`(코드는 P3-J) | 완료 |
| 31 | Q-6 | DM §10.5(`canonical_string()`·`state_key(cycle_lcm)`) · §14(`MsgCodec`·`make` 보조·`has_block`·`handler_key`) · §7.11(LIM-2 상수 이름·`FIELDS`) · CE §8.1 + AR §5.11 CommandDispatcher(`logger`·`discarded`·`get_generation()`·`get_pending_kind()`) | 코드 시그니처 그대로 | 완료 |
| 32 | CR-A1 | CE §3.2 표·모양 문단·코드 블록 | `duplicate_node`(종류 `&"duplicate"`). 옛 `duplicate`는 코드에 별칭으로 남아 있어 "쓰지 않음" 주석으로 함께 적었다(§3 N-L-1) | 완료 |
| 33 | CR-A2 | CE §2.2(`check_definition`·`find_slot`·`find_input`) · §3.9(`set_edit_context`·`from_raw`·`tap_target`·`is_read_only`·`clear_history`·`depth_of`·`get_main`·`get_functions`·`get_variables`) · §4.1(`input_range`) | 코드 시그니처 그대로 | 완료 |
| 34 | N-A | CE §2.5(CP-4 먼저) · §2.6(`function_define` 항목) · §3.4 표 밖 실패 코드 · §4.4 세부 순서 | Q12 승인 | 완료 |
| 35 | CR-A3 | CE §3.2 ED-R3 · §8.3 · §9.3 · §10.3 · `prototype/gen_catalog.py` 92·122행 | "될 때까지 반복"·"목표에 왔나?". 생성기 다시 생성: `blocks.catalog.json` 바이트 같음 · ko 이름·설명 30블록 = CE §1.3 표(§6). BRIEF §4·UI_UX·worlds는 다른 소유(§4 변경 요청 4) | 완료(내 몫) |
| 36 | CR-B4 | DM §6.2 `params` | `entity_list`·`item_list`(`values` 필수)·`ns_id`·`loc_key` | 완료 |
| 37 | CR-B5 | DM §6.4 obstacle | `{reach: front, rules: []}` → `interacted_nothing{not_usable}` | 완료 |
| 38 | CR-B6 | AR §5.14.5 StageEvaluator 주석 | exploration → null · 필드 출처 | 완료 |
| 39 | Q-E3·N-B13 | CE §6.6 EC-G1 · §6.2 즉시 실행의 끝 · §8.3 · §11.3 IX-R2 · DM §6.3 `sense_goal` | 목표 ≥ 1일 때만 "모두 충족" | 완료 |
| 40 | N-B14 | CE §10.3 reach 행 · DM §10.6 | Q6 (a) — `message_args.n` = 맨해튼 거리(`cell` null이면 가장 가까운 `goal` 타일). 넘기는 방법(GoalStatus 선택 필드 / 함수 인수)은 구현(P3-I)에 남겼다(§3 N-L-4) | 완료 |
| 41 | Q-C2a | CE §8.1 CD-5 | `completion_seq_mismatch` | 완료 |
| 42 | Q-C2b | CE §7.3 LIM-T6 | 계획 합이 넘으면 전체 비례 축소 | 완료 |
| 43 | Q-C2c(AR 몫) | AR §7.2 BoardFrame | 보조 이름 + SV-1(10⁶ px·내림·64)·SV-2(ONCE/DISABLED 교대) 주석. PP §5.10은 P3-N | 완료 |
| 44 | CR-E2-DM | DM §3.2 표 두 행 · §10.6 메시지 키 규칙 | cheer 예약 · 변형 힌트 = 변형 키 + `.hint` | 완료 |
| 45 | CR-E3 | CE §9.4 · §9.6 · AR §5.14.5 SS-1 | `set_cloud_params` + 세션이 bind 때 1회 | 완료 |
| 46 | CR-E4 | AR §5.11 · CE §5.3(VmFrame)·§6.10·§9.6·§6.12 | `logger`·`get_normalized_run_ms()`·`allow_experimental` · `next_hint_level`·`bind_world`·`set_cloud_params` · `KEY_FIELDS`·`KEY_EXCLUDED`·`signature()`·`list()`·`of()` · `_make_world` | 완료 |
| 47 | CR-E6 | CE §6.12 · MS §3.7 ③ | 실행할 수 없을 때 `internal_error` 보고서(`details` 4가지) | 완료 |
| 48 | CR-E7 | CE §13.4 VM-T45 | Q7 (a) — "시험 파일 안 내부 클래스도 됨"(ID·이름 그대로) | 완료 |
| 49 | N-E08 | CE §2.6 표·괄호 문단 | Q13 — 자리표시자 없는 문장(카탈로그 문장과 같게) | 완료 |
| 50 | CR-G2 | AR §5.14.5(StageSession `attach_engine`·`prepare()`·`prepared` · StageManager `poll()`·`is_draft_pending()`·`allow_experimental`) · §5.14.0·§7.1 Main 행 · §7.2(BoardPresenter `command_started` · PuzzleStage `get_controller()`·`teardown()` · EntityView · BoardView) | 코드 시그니처 그대로 | 완료 |
| 51 | CR-G4 | CE §10.3 goals_not_met 행 · §6.6 EC-G2 · DM §10.6 | `node_id` = 마지막 보이는 단계 문장 · `command_seq` = 마지막 명령(없으면 −1) | 완료 |
| 52 | CR-H1 | AR §7.2(CodingEditorScreen `refresh_run_view` 등 · BoardPresenter `sync_calls` · BlockEditor `step_badge_key()` · 일시정지 메뉴 `leave_items` 문단) · §5.14.3(SceneManager `SCREEN_ROUTES`·`has_destination`) · §7.4 S5(연결 시점) | — | 완료 |
| 53 | CR-H3(CE 몫) | CE §9.4 | 화면은 `step_info_changed`를 구독하지 않고 프레임마다 당겨 씀(PP §5.7은 P3-N) | 완료 |
| 54 | V-REQ8 | AR §7.2 | CodingEditorScreen `bind_controller`·`compute_layout`·`layout_problems` 등 · BoardOverlay 보조·신호 전부 · BoardFrame `request_redraw` · BlockEditor 조회 보조·`instant_program_for_node/item` | 완료 |
| 55 | Q-C1(AR 몫) | AR §15 U-AR-14 | 부분 해소(그림자 거리 = 카메라 맞춤 · glow 끔 — P3-C 스파이크 실측). VRAM·프레임 비용은 PT-AB(사람 몫) | 완료 |
| 76 | CR-G1(DM 갈래) | DM §1.6 | Q14 (b) — `visual`에서 생성기 없는 모습 = Core 스크립트 `res://`(npc·void) + 예 한 줄 | 완료 |
| 2(CE 문구) | R-A2 | 위 A2 | | 완료 |

합계: 완료 = C6 7 + R-α·R-β 12 + W4 36 · **대기 2**(#24·#25 — P3-K 측정 뒤) · 해당 없음 1(⑥).

## 3. 정본과 다르게 한 곳 · 내가 정한 것 (N-L)

- **N-L-1 `EditOp.duplicate` 별칭을 정본에 남김**: 정본 이름은 `duplicate_node`로 바꿨다. 다만 코드(`core/domain/coding/edit/edit_op.gd` 77행)에 `duplicate`가 `duplicate_node`를 부르는 별칭으로 남아 있고, P3-A 메모(`PHASE3_NOTES_A.md` 107행)가 그 이름을 인용해 R1 API-USE가 실패했다 → CE §3.2 코드 블록에 "옛 이름 — 새 코드는 쓰지 않는다" 주석으로 함께 적었다(코드와 일치). 별칭을 지울지는 P3-I 선택(변경 요청 아님).
- **N-L-2 「모두 지우기」 세부**(C6-2를 실행 가능한 규칙으로): 함수 정의는 **부르는 쪽 먼저**(호출 그래프 순 — 아니면 `function_in_use`로 묶음 전체가 거절된다: 코드 `_exec_composite`는 하위 연산을 차례로 적용하고 하나라도 실패하면 모두 되돌린다), **잠긴 노드는 넣지 않는다**(넣으면 묶음 전체가 `locked`), 변수 선언은 그대로. Queen 문구 "고정 블록(시작·끝)"은 화면 머리·꼬리 표시(AST 노드 아님)로 읽었다.
- **N-L-3 C6-1 끝 상태 값**: 지시는 "prepare·처음 자리로 뒤 = 처음 상태 값"만 적었다. 끝(ENDING·STOPPED)에서는 3D가 시뮬레이션 자리와 같거나 `sync_to`로 맞춰지므로(마지막 표현 완료 · stop · EC-W1 · 시간 한도) "끝 스냅숏 = `RunReport.goal_status`"로 적었다(DBG-G2).
- **N-L-4 reach `{n}`의 계산 자리**: 뜻(끝 스냅숏 보코 칸 ↔ 목표 칸 맨해튼 거리, `cell` null이면 가장 가까운 `goal` 타일)만 정하고, `goals_not_met_failure`에 목표 칸을 넘기는 방법(GoalStatus 선택 필드 또는 함수 인수)은 P3-I 구현에 남겼다 — 같은 때 쓰는 두 작업자가 다른 꼴을 고르지 않게. 병합 때 DM §7.5·§14 GoalStatus 행·AR §5.14.5 `goals_not_met_failure` 시그니처를 코드에 맞춰 한 줄 보탤 것(Queen 확인).
- **N-L-5 C6-1 "on_outcome 때 평가"와 지금 코드**: 지금 컨트롤러는 `_note_outcome`(→ `debugger.on_outcome`)을 **디스패치가 돌려준 때**(표현 전 — 시뮬레이션 기준) 먼저 부른다(`execution_controller.gd` 503~513행). 정본(DBG-G1)은 "표현이 끝난 명령까지"로 적었다 — 맞추는 것은 P3-I(지시 C6-1 "지금 뜻을 확인하고 다르면 맞춘다").
- **N-L-6 프레임 시간 상한의 해상도**: `ClockPort.now_msec()`는 1 ms 단위라 2.0 ms 상한의 실제 끊김은 2 ms 이상 3 ms 미만이다(CE §6.7·AR §5.6에 적음). Q2 (a)대로 새 시계 메서드를 두지 않았다. P3-I가 `ClockPort`에 마이크로초 질의를 더하면 AR §5.6 선언이 필요하다(병합 때 확인).
- **N-L-7 `frame_time_cap_ms`와 `merge`**: 지금 `ExecutionLimits.merge`는 `FIELDS` 다섯 개만 core에서 옮긴다. 정본은 "merge가 core의 `frame_time_cap_ms`를 그대로 옮긴다"로 적었다(DM §7.11) — 구현이 놓치면 세션 한도가 0(끔)으로 떨어진다(P3-I 확인 거리).
- **N-L-8 R-14 ② 잡는 법**: "세션의 월드 포트를 받는 호출"을 R-19와 같은 **메서드 이름 기준**(`get_world` 호출·참조·이름 문자열)으로 적었다. 검사 대상 폴더 = `presentation/editor/**`·`presentation/hud/**`(`presentation/puzzle/**`는 3D 보드 조립이라 제외 — 지금 `puzzle_stage.gd` 173행이 쓴다). 지금 `coding_editor_screen.gd`의 `get_world` 4곳(338·339·452·667~669행 — 452행은 prepare 인수)은 P3-J가 `session.prepare()`·`get_goal_status()`로 바꿀 자리.
- **N-L-9 AR §7.2 선언 범위**: CR-H1·V-REQ8 이름만이 아니라 그 클래스의 **지금 공개 메서드 전부**를 코드 시그니처로 적었다(BoardPresenter·BoardOverlay·BlockEditor·BoardFrame·CodingEditorScreen·PuzzleStage·EntityView·BoardView). 한 클래스에 선언이 하나라도 생기면 R1 API-USE가 그 클래스의 모든 `Class.method(` 인용을 대조하므로(예: `PHASE3_NOTES_C.md`의 `BoardPresenter.plan(`), 일부만 적으면 다른 메모가 깨진다. 같은 이유로 AR §9.2 그림의 옛 이름 `present(events)`(BoardPresenter에 없는 메서드)를 실제 이름 `play_command(events, g, seq)`로 고쳤다. **P3-J가 이 클래스들에 새 공개 메서드를 더하면 메모에 `Class.method()` 꼴로 쓰지 말 것**(지시 §5).
- **N-L-10 MODULE_SYSTEM 판 올림**: 지시의 판 올림 목록(AR·CE·DM)에 MS가 없지만 §3.7 ③에 CR-E6 한 줄을 더해 0.7.3 + 변경 이력 행을 두었다(검증 코드 157·케이스 수 불변).
- **N-L-11 측정 값**: #24·#25(고친 뒤 값·BENCH-07 방법)는 지시·목록 순서대로 P3-K 측정 뒤로 남겼다. 대신 **이미 확정된** P3-M 실측(D-064)만 CE §5.12·§6.7·§7.1·§14.1에 적어 "200단계 ≈ 1.1~1.2 ms"가 프레임 근거로 읽히지 않게 했다.

## 4. 변경 요청 (소유 밖)

| # | 대상(소유) | 무엇 | 왜 |
|---|---|---|---|
| 1 | UI_UX_SPEC §9.2·§6.8(P3-N) · 화면 문장 그리기(P3-J) · `coding.json`(P3-I) | **인수 값의 이름 번역 규칙** 한 줄: 실패 문장 인수 중 이름을 담는 값(`collect_*`의 `item` = `entity_type`, `deliver`의 `item`·`npc`, 조건 설명 `value.variable`의 `name`)은 화면이 이름 키(`core.mechanic.<item>.name` · NPC `name_key` · 변수 `label_key`)로 먼저 번역해 넣는다 | 정본(CE §10.3)은 `{item}`을 정했지만 지금 `LocText`·`GodotTranslationAdapter`는 `tr(key).format(args)`라 인수 값이 그대로 나온다(`gem`·`v1`). 지금도 `deliver`의 `{item}`·`{npc}`와 `{name}`이 같은 문제다(`stage_evaluator.gd`는 `item`·`npc`를 채우지 않음 — `execution_debugger.gd` 376행 `name` = variable_id). 결정은 Q-L1 |
| 2 | TEST_PLAN LC-T16 행(P3-K) | R-14 ②(편집기·HUD의 `get_world` — 이름 기준) 위반·통과 견본 한 쌍을 같은 ID 안에 | AR §2.4 R-14 문구가 바뀜(C6-7). 계획 ID 합계 불변 |
| 3 | PERFORMANCE_PLAN §5.7·§12.3 AP-PP-3(P3-N — 지시에 이미 있음) | 채택 문구에 ① headless 경로 0 ② `now_msec()` 1 ms 해상도 ③ 스테이지가 덮어쓰지 않음 | CE §6.7·§14.4와 같게 |
| 4 | BRIEF §4 표(Queen) | `repeat_until` "~할 때까지 반복" → "될 때까지 반복", `sense_goal` "목표에 도착했나?" → "목표에 왔나?"(CR-A3 — 목록 #35 BRIEF 몫) | CE §1.3·카탈로그와 같게 |
| 5 | `core/**`(P3-I — 확인 거리, 새 일 아님) | N-L-5(on_outcome 시점)·N-L-7(merge가 `frame_time_cap_ms` 옮김)·HeadlessRunner 사본 0·EC-W3 tick 처리(ENDING에서 tick이 돌아야 감시가 쌓인다 — 지금 `tick()`은 RUNNING·STEPPING·WAITING만) | 정본과 코드가 같은 뜻이 되게 |

## 5. 결정 요청 (Queen)

| # | 무엇 | 선택지 | 권장 |
|---|---|---|---|
| Q-L1 | `{item}`(과 `{npc}`·`{name}`)을 아이가 읽을 이름으로 바꾸는 자리 | (a) 화면이 인수 값을 이름 키로 번역(LocText 한 곳 — UI_UX_SPEC 규칙 + P3-J) (b) 인수에 이름 키를 싣고 화면이 `*_key` 인수만 번역 (c) 문장마다 종류별 변형 키(`…collect_count.gem`) — 인수 없음 | **(a)** — 정본 `message_args` 값 형식(종류 값)을 바꾸지 않고, 한 곳에서 세 문제(`item`·`npc`·`name`)를 함께 닫는다. 이번 단계에 넣지 않으면 보고서 미구현 표에 "이름 인수 = 종류 값 그대로 보임" 한 줄 |
| Q-L2 | MODULE_SYSTEM 0.7.3 판 올림(N-L-10) | 승인 / 판 올림 없이 문구만 | 승인 |

## 6. 실제로 돌린 명령과 결과

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `git log --oneline -1` | `565e9fe docs: Phase 3 step 5 R-β review + step 6 brief — D-065 …`(merge 불필요) |
| `python3 docs/_shared/review/r1/run_all.py > <log> 2>&1; echo $?`(시작 — 바꾸기 전) | 종료 **0**, `checks=192 passed=192 findings=0 … known-excluded=1`, `R1 ALL PASS` |
| 같은 R1(중간 — CE만 고친 뒤) | 종료 **1**: API-USE `PHASE3_NOTES_A.md:107 EditOp.duplicate() not declared` → N-L-1로 해결 |
| 같은 R1(중간 — AR StageEvaluator 주석 뒤) | 종료 **1**: ID-FAIL-USAGE — StageEvaluator 주석의 "failure_code 등호 report.failure.code" 꼴을 실패 코드 값 `report`로 읽음 → 표기를 `failure_code ← …`로 |
| **`python3 docs/_shared/review/r1/run_all.py > <log> 2>&1; echo $?`(끝 — 커밋한 트리)** | 종료 **0**, `checks=192 passed=192 findings=0 (CRITICAL 0 / MAJOR 0 / MINOR 0) known-excluded=1`, **`R1 ALL PASS`**(known 1 = 시작 때와 같은 `KNOWN#4 MISC-FIELDS` — API-SIG·API-USE의 known 항목 0) |
| **`python3 docs/_shared/review/r2/run_all.py > <log> 2>&1; echo $?`(끝)** | 종료 **0**(`docs/_shared/review/r2/out` 추적 파일 변화 없음) |
| `python3 -I docs/coding-system/prototype/gen_catalog.py <스크래치>/gen` | `blocks: 30` · `cmp` 결과 `docs/coding-system/blocks.catalog.json`과 **바이트 같음** · 생성된 `_names_ko.json`의 블록 30개 이름·설명 = CE §1.3 표(차이 0) |
| `grep -rl '할 때까지 반복\|도착했나?' docs` | 내 소유 파일은 CE 변경 이력(0.4.2 행)만 남음. 나머지 = PRD(해소된 질문 기록)·BRIEF·UI_UX_SPEC·worlds·phase-reports(다른 소유) |
| 코드 대조(`grep -n "^static func\|^func [a-z]\|^signal\|^var [a-z]\|^const"`) | `edit_op.gd`·`program_model.gd`·`block_registry.gd`·`program_validator.gd`·`vm_frame.gd`·`execution_controller.gd`·`execution_debugger.gd`·`command_dispatcher.gd`·`headless_runner.gd`·`stage_session.gd`·`stage_manager.gd`·`scene_manager.gd`·`pause_menu.gd`·`puzzle_stage.gd`·`board_presenter.gd`·`coding_editor_screen.gd`·`board_frame.gd`·`board_overlay.gd`·`block_editor.gd`·`entity_view.gd`·`board_view.gd`·`execution_limits.gd`·`board_snapshot.gd`·`msg_codec.gd`·`goal_status.gd`·`stage_evaluator.gd` — 정본에 적은 이름·인수·반환형은 모두 지금 main 코드 그대로(코드가 틀려 고칠 것은 없음 — 뜻이 다른 곳은 §4 변경 요청 5) |

Godot·CI는 돌리지 않았다(정본만 — 지시 §1·§5).
