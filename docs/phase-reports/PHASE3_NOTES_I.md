# Phase 3 단계 6 — P3-I 엔진 코드 메모

> 지시 = `PHASE3_STEP6_BRIEF.md` §2(Queen D-065)·§3(계약 C6-1~C6-7)·§4.1·§5 · 항목 = `PHASE3_STEP6_INVENTORY.md` §2.2 "W1 엔진 코드" 행(#1·2·3·7·8·9·11·12·18·20·21·22·23·40) ·
> 근거 = `PHASE3_REVIEW.md`(R-α A1~A12 · M1 · R-β B12~B16·B21 · R-β ⑤) · `PHASE3_NOTES_M.md` §4(VM 비용·VM-P1~P4·측정 명령) · 공통 규칙 `PHASE3_STEP2_BRIEF.md` §1~§4.
> 시작 커밋 `565e9fe`(지시를 담은 커밋 — merge 불필요). 단계 중간에 Queen 알림으로 `main`(P3-L 엔진 정본 CE 0.4.5 · AR 0.9.9 · DM 0.7.5, P3-N)을 병합했다 — 문서만, 코드 겹침 없음.
> 고친 파일 = 소유 경로만: `core/**`(`core/data/assets/**` 제외) · `localization/{ko,en}/coding.json` · `tests/unit/{coding,board,stage,application}/**` · 이 메모.

## 1. 진행 표

| 우선 | 묶음 | 상태 |
|---|---|---|
| ① | M1 = C6-5 열쇠 캐시 + C6-4 `frame_time_cap_ms` (+ VM-P3 일부) · 전·후 `vm_profile` | 완료 — §4 |
| ② | R-α A1 · A2(엔진 몫) · C6-1 `get_goal_status`·표현 기준 StepInfo · C6-3 ENDING 감시 | 완료 — P3-J가 기다리는 C6-1 포함 |
| ③ | R-α A7·A8·A9·A11·A12 · R-β B12~B16·B21 · R-β ⑤ · Q6(N-B14) · 목록 #18(Q4) | 완료 |
| — | PLAUSIBLE 재현 시험 먼저(A7·A12·N-B14 + B12) | 4건 모두 고치기 전에 실패 확인 — §5 |
| — | 변이(고친 결함마다) | §6 |
| — | 검증(CI headless · 문서 R1) | §7 |

## 2. 항목별 처리

### 2.1 목록 W1 행(`PHASE3_STEP6_INVENTORY.md` §1 행 번호)

| # | ID | 처리 | 파일 | 시험(계획 ID 새로 만들지 않음) | 상태 |
|---|---|---|---|---|---|
| 1 | R-A1 | 한 단계(STEPPING) 모드의 표현 완료 = 다른 일시정지 이유(focus·menu)가 있어도 언제나 `user`를 넣는다 → 포커스가 돌아와도 누르지 않은 한 단계를 더 가지 않는다 | `execution_controller.gd` `_on_command_completed` | ID 없는 보조 `test_step_completion_adds_user_reason_with_other_reasons`(REVIEW 재현 순서 그대로: step → WAITING → pause(focus) → 완료 → resume(focus) → tick 5 → PAUSED·명령 1) | 완료 |
| 2 | R-A2(엔진 몫) | `prepare`가 디버거도 지운다(`clear()` — IDLE 불변식, reset과 같음). 화면 몫(「살펴볼 것 n」·조립 시험)은 P3-J | `execution_controller.gd` `prepare` · `execution_debugger.gd` `clear` | `test_prepare_clears_debugger`(FAILED 뒤 검증 오류 프로그램으로 prepare → 실행 기록·블록 번호·발자국·한 단계 정보 빔, run 무시 뒤에도 빔) | 완료 |
| 3 | R-A3(엔진 몫) | C6-1 — 아래 2.2 | `execution_debugger.gd` · `execution_controller.gd` | `test_goal_status_and_step_info_follow_presentation` | 완료 |
| 7 | R-A7 | 표현을 기다리는 중 시간 한도 → 결과 연출(`present_outcome`) **전에** 진행 중 명령 표현을 멈추고 보드를 시뮬레이션 자리로(`sync_to`) + 대기 비움 + 디버거에 "표현됨"으로 넘김(N-I-03) | `execution_controller.gd` `_settle_pending_presentation` | `test_time_limit_while_waiting_settles_presentation_first`(재현 먼저 — §5) | 완료 |
| 8 | R-A8 | 없는 이유 `resume`(PAUSED·WAITING) · 다른 이유가 남은 PAUSED의 `run`·`step` → debug `ignored_call` 1줄(이유 `reason_not_set`·`other_pause_reasons`). 상태 효과는 CE §6.2 표 그대로(PAUSED `run` = {user} 제거, 남은 이유가 있으면 멈춘 채) | `execution_controller.gd` | `test_ignored_resume_run_step_are_logged` | 완료 |
| 9 | R-A9(core 3파일) | 머리말 "스텁" 정정(구현이 끝난 값 객체) — 진짜 P4 스텁(`mission_service`·`progression_service`·`star_rater`·`unlock_condition`·`reward_grant`)은 그대로 | `step_result.gd` · `failure_explanation.gd` · `run_options.gd` | (주석) | 완료 |
| 11 | R-A11 | 세션 구름 파라미터 = 시뮬레이션과 **같은 대응**(그 메커닉 CycleSpec의 `*_param` 이름 → TimedPlatformRule 입력 — TP-8). 순환이 있는 엔티티 메커닉이면 모두, 종류 이름·키 이름 고정 재조립을 없앴다. 대응은 CycleSpec 보조 하나(`rule_params`)를 BoardSimulation과 같이 쓴다(변경 요청 §8 ②) | `stage_session.gd` `cloud_params` · `mechanic_definition.gd` · `board_simulation.gd` | `test_cloud_params_follow_cycle_spec_mapping`(파라미터 이름이 다른 순환 메커닉 — 고치기 전 코드는 이 메커닉을 빠뜨림) | 완료 |
| 12 | R-A12 | VM이 수 리터럴(`value_number`)의 범위도 본다 — VM-V4 정수 범위(±9999) 밖이면 `value_out_of_range`(VM-V5 "넘침 없음 증명"의 전제를 검증 없이도 지킨다, N-I-04) | `program_interpreter.gd` `_eval_expr` | `test_unvalidated_literal_out_of_range_faults`(재현 먼저 — §5) | 완료 |
| 18 | R-D6(시험 갈래 — Q4 (a)) | SC-T18 보고서 = **실제** ExecutionController + BoardSimulation(HeadlessRunner — EC-T18·T19와 같은 조립). 파일 안 대역 `_report()`는 SC-T01~T17에만 남김 | `tests/unit/stage/test_stage_evaluator.gd` | SC-T18(같은 ID·이름 — 기대 문구 그대로) | 완료 |
| 20 | VM-P1 | C6-5 — 아래 2.2 | `board_simulation.gd` | `test_state_key_reuses_serialization_within_state_generation` · SIM-T51·T52·T53·T54 그대로 통과 | 완료 |
| 21 | VM-P2 | C6-4 — 아래 2.2 | `execution_limits.gd` · `execution_controller.gd` · `headless_runner.gd` | `test_frame_time_cap_ends_tick_without_changing_result` | 완료 |
| 22 | VM-P3(권장) | 일부: 호출 스택 공유(CALL 프레임을 넣고 뺄 때만 새 배열 — `get_call_stack` 0.415 → 0.107 µs) · 블록 execution(kind·op·repeat_input·command·sensor) 블록별 1회 풀어 둠. "둘러싼 문장 기억"은 하지 않음(판별 유지 확인 시간) | `program_interpreter.gd` | VM-T01~T45 · DBG-T05(호출 스택) 그대로 통과 · 변이 M24 | 부분 완료 |
| 23 | VM-P4(권장) | C6-1로 `get_step_info()`가 월드 스냅숏을 만들지 않게 됨(최악 보드 L1s 589 → 21 µs/단계 — 화면이 프레임마다 부르는 값). 변수 복사·가장 안쪽 반복의 게으른 계산·실행 기록 고리 버퍼는 **하지 않음**(끝난 뒤 값 뜻이 바뀌는 곳이 있어 — 마지막 단계 뒤 `get_innermost_loop_id`는 프레임이 비면 다른 값 — 판별 근거를 새로 세울 시간이 없었다) | `execution_debugger.gd` | — | 부분(대기 — 결정 요청 §9 ②) |
| 40 | N-B14 | Q6 (a) — reach 실패 문장 `{n}` = 끝 스냅숏 보코 칸 ↔ 목표 칸 맨해튼 거리(`cell` 없으면 가장 가까운 goal 타일). 넘기는 방법 = **GoalStatus 선택 필드 `message_args`**(메모리 전용 — `to_dict` 꼴 불변) → `goals_not_met_failure`가 합친다(시그니처 불변). 같은 길로 R-β ⑤(collect `item`)·deliver(`item`·`npc`)도 채운다(N-I-05) | `board_simulation.gd` · `goal_status.gd` · `stage_evaluator.gd` · `coding.json` | `test_goals_not_met_message_placeholders_are_filled`(재현 먼저 — §5) | 완료 |

### 2.2 계약(지시 §3) — 엔진 몫

| 계약 | 구현 | 상태 |
|---|---|---|
| **C6-1** | 디버거 `get_goal_status` = **표현까지 끝난 상태**(CE DBG-G1~G4). 고친 원인: 컨트롤러가 디버거 `on_outcome`을 **디스패치가 돌려준 때**(표현 전 — 시뮬레이션은 이미 한 명령 앞)에 불렀고 디버거가 박자·보코를 질의 때 지금 월드에서 읽었다(P3-L N-L-5와 같은 진단). 이제 **표현 기준 상태**(목표 진행·`StepInfo.tick`·`actor`·`next_tick_cloud` — DBG-G4)는 `on_outcome`(presented = true — 정본 시그니처의 기본 뜻)에서만 월드에서 읽는다: ① 완료 통지(EC-SEQ1 — EC-W1 감시 완료 포함) ② 정지(`_halt` — `sync_to`로 맞춘 뒤) ③ 표현 대기 중 시간 한도(A7 — `sync_to` 뒤) + IDLE `clear()`. 디스패치 때는 `on_outcome`(presented = false)으로 **결과만**(실행 기록 결과·발자국·방금 일어난 일·경고) 넘긴다 — 경고 "콩!" 말풍선이 부딪히는 연출과 함께 뜨게(N-I-08). 해 보기 실행은 목표 진행을 갱신하지 않는다(DBG-G3 — 디버거 `begin_run`의 네 번째 선택 인수 `exploration`). 값은 사본. 새 선택 인수 둘 = 변경 요청 §8 ① | 완료 |
| **C6-3** | `tick()`이 ENDING에서도 돈다 → 결과 연출 감시만(EC-W3): 잘린 dt(250 ms) 누적, 문턱 `max(8000, 8000/속도)` "넘으면", 일시정지 이유가 있으면 안 셈, 시간 한도는 안 셈(LIM-T3). 넘으면 warn `outcome_presentation_timeout` → `outcome_presented(g)`와 같은 처리(SUCCEEDED/FAILED + `run_finished` 1회). ENDING 진입(`_conclude`)에서 감시를 0부터 걸고 기준 시각을 다시 잡으며, 끝난 실행의 일시정지 이유를 비운다(N-I-02) | 완료 |
| **C6-4** | `ExecutionLimits.frame_time_cap_ms: float`(제품 2.0, 0 = 끔, Core 기본만 — `FIELDS` 밖이라 스테이지 JSON이 쓰면 `STAGE_LIMITS_INVALID`, `merge`는 바탕 한도의 값을 옮긴다 — P3-L N-L-7 확인 거리 해소). `tick()` 루프: 루프 앞 `t0 = now_msec()`, 단계마다 `now − t0 ≥ cap`이면 그 tick을 끝냄(CE §6.7 의사 코드 그대로 — 1 ms 해상도, Queen 알림 ④ 수용). HeadlessRunner는 받은 한도의 **사본**에 0(호출자 객체 불변) | 완료 |
| **C6-5** | BoardSimulation **상태 세대** `_state_gen`(④ 단조 — `apply_command`·`restore`·불러오기에서 +1, 줄지 않음) + 캐시 `_key_cache`·`_key_cache_gen`·`_key_cache_lcm`(③ 파생 캐시). `state_key()` = 같은 세대·같은 L이면 지난 문자열, 아니면 `snapshot().state_key(L)` 새로(VM-E2e). SIM-T53 분류 표에 새 필드 4개를 넣었다 | 완료 |

### 2.3 R-β

| ID | 처리 | 상태 |
|---|---|---|
| B12 | C6-3(위). 재현 시험 먼저 — 죽은 표현기(완료를 안 보내는 RecordingPresenter)로 결과 연출 → 고치기 전 ENDING에 머묾(§5) | 완료 |
| B13 | EC-T13 함수 안 단언 더함 — Run → 표현 대기(WAITING) 중 Step → 완료 → PAUSED → Run → 끝 `mode = mixed` | 완료 |
| B14 | SIM-T20 함수 안 단언 — 처음부터 열린 문 `d2`를 스위치 링크에 넣어 "이미 그 상태면 이벤트 없음"(켬: 이벤트 3, 끔: d2 open→closed 포함 4) | 완료 |
| B15 | PV-T23 함수 안 단언 — 하한 −10000 = `param_out_of_range` · −9999 = 통과 | 완료 |
| B16 | PM-T05 함수 안 단언 — 다시하기 뒤 되돌리기 · 깊이 100(연산 105개 → 되돌리기 100번만) | 완료 |
| B21 | `coding.json` 조사 병기·압박형: ko `core.debug.value.variable` "{name}은(는) 지금 {value}" → "{name} 값은 지금 {value}" · ko `core.fail.value_out_of_range.input` "{min}~{max}여야 해." → "{min}부터 {max}까지의 수로 바꿔 볼까? 지금은 {value}." · en "It must be …" → "Try a number from {min} to {max}. Now it's {value}." | 완료 |
| ⑤ | collect_all·collect_count 문장 = CE §10.3 v0.4.5 그대로: ko "{item} {left}개가 남았어." · en "{item}: {left} still to find." · 힌트 ko "그 위에서 손을 써 볼까?" · en "Try using your hand on it?" — `item` = 목표의 `entity_type`(메커닉 id). collect_all도 같은 결함이라 함께(CE 행이 둘을 한 행으로 적음) | 완료(화면 번역은 변경 요청 §8 ③) |

## 3. 정본과 다르게 한 곳 · 구현 해석 (N-I)

- **N-I-01 디버거 `begin_run`의 네 번째 선택 인수 `exploration`(기본 false)**: CE §9.6 시그니처는 세 인수다. 해 보기 실행이 목표 진행을 갱신하지 않으려면(DBG-G3) 디버거가 실행 종류를 알아야 해서 컨트롤러 `_start_run`이 넘긴다. 기존 호출(세 인수)은 그대로 동작. → 변경 요청 §8 ①.
- **N-I-02 ENDING 진입 때 일시정지 이유를 비운다**: ENDING에서는 `pause`·`resume`이 무시(CE §6.2)라, WAITING 중 걸린 이유(menu·focus)가 남으면 EC-W3 감시가 영원히 못 센다. 끝난 실행의 이유이므로 `_conclude`에서 비운다(EC-W3 "이유가 있으면 세지 않음"은 그대로 코드에 있다 — 트리 일시정지 중에는 tick이 안 불려 쌓이지 않음).
- **N-I-03 A7의 "취소"는 `sync_to`**: 같은 세대 `cancel(g)`를 부르면 어댑터(`BoardPresenterAdapter` — `_cancelled_upto`)가 뒤이은 `present_outcome(g)`까지 버려 ENDING에 머문다(B12와 같은 멈춤). 그래서 EC-W1과 같은 길 — `sync_to(world.snapshot())`(BoardPresenter는 진행 중 트윈을 완료 신호 없이 멈추고 즉시 배치) → 대기 비움 → 결과 확정. 디스패처의 명령 대기는 뒤이은 `present_outcome`이 덮는다.
- **N-I-04 A12 리터럴 범위 = VM-V4 정수 범위(±9999)**: 블록 정의의 리터럴 범위(`value_number.value` −99~99)는 검증기 몫(`param_out_of_range`)으로 두고, VM은 넘침 없음(VM-V5)의 전제인 ±9999만 본다(`message_args` = {value, min −9999, max 9999}, `input` 없음). 명령·반복 입력의 리터럴은 이미 `_resolve_input`이 입력 범위로 보고 있었다(CE VM-V7 v0.4.5 "식 결과·리터럴"과 같음).
- **N-I-05 목표 문장 인수 값 = 메커닉 id**: CE §10.3 v0.4.5 — `item` = 대상 종류(`entity_type`). deliver도 같은 꼴: `item` = 건넬 물건 종류(`package` …), `npc` = 받는 엔티티의 메커닉 id(`npc`). 화면은 `core.mechanic.<id>.name`으로 번역해 넣는다(§8 ③). NPC 고유 이름(월드 NPC `name_key`)은 보드가 모른다 — 지금은 "친구".
- **N-I-06 C6-4 첫 단계**: CE §6.7 의사 코드대로 첫 단계 앞에서도 상한을 본다(실제 시계는 첫 확인이 0 ms라 첫 단계는 돈다). 상한은 Core 상수 2.0뿐이라 1 ms 아래 값으로 진행이 멈추는 일은 없다.
- **N-I-08 디버거 `on_outcome` 두 번(결과 = 디스패치 때, 표현 기준 상태 = 표현 완료 때)**: 처음에는 `on_outcome`을 표현 완료 때만 불렀더니
  CI(run `20261207T171419Z-5287675-ntpx`)에서 **IT-LO-03 실패** — 부딪힌 명령이 프로그램 마지막이면 경고가 표현 완료 뒤에야 오고 곧바로
  결과 확정 → 실패 패널이 말풍선을 접어, 실행 중 경고 말풍선이 한 번도 안 보였다(UI_UX_SPEC §6.9 "실행 중 표시"와도 어긋남). 그래서
  네 번째 선택 인수 `presented`(기본 true = 정본 뜻)를 두고 컨트롤러가 디스패치 때 false로 결과만 먼저 넘긴다(같은 seq는 한 번만 기록 —
  InstantPresenter는 완료가 먼저 온다). 목표 진행·박자·보코는 그대로 표현 완료 기준(DBG-G1·G4). 발자국(`get_path_cells`)은 예전처럼 디스패치
  기준이다(정본 DBG-G에 없음 — 화면이 연출에 맞추고 싶으면 P3-J·P3-N 결정). 변이 M14·M25.
- **N-I-07 vm_profile L2와 C6-4**: 측정 도구 `vm_profile.gd`의 L2는 HeadlessRunner 본문을 옮겼지만 한도를 `core_defaults()`(이제 상한 2.0)로 만든다 — VirtualClock이 tick 안에서 흐르는 **명령 있는** 프로그램(maze·nested_12)은 명령마다 tick이 끊겨 루프 수가 는다(단계당 값에 tick 고정 비용이 조금 더 얹힘). 명령 없는 프로그램(no_command_loop·sense_worst·forever_change*)은 영향 없음. 도구는 P3-K 소유라 고치지 않았다(§8 ④).

## 4. M1 — 전·후 마이크로 벤치(`vm_profile.gd` reps 100 · `vm_microbench.gd` reps 1000, headless, M4, 다른 Godot 0)

명령: `tools/ci/to 900 tools/ci/g --headless --path . --script res://tests/performance/bench/vm_profile.gd -- --reps=100 --out=res://build/scratch/p3i_<tag>/` 다음
`tools/ci/to 600 tools/ci/g --headless --path . --script res://tests/performance/bench/vm_microbench.gd -- --reps=1000 --out=res://build/scratch/p3i_<tag>/`(격리 HOME). 조용한 값 = 시작·끝 load ≤ 4.

| 실행 | 때(UTC) · load(1분) | 코드 |
|---|---|---|
| **전** | 16:39:45~16:43:55 · 1.56 → 2.16 → 2.08 | `565e9fe`(고치기 전) |
| 중간(참고) | 16:46:06~16:47:29 · 1.37 → 2.00 | C6-5 + C6-4만 |
| **후** | 17:05:01~17:07:25 · 2.10 → 2.34 → 2.04 · 다른 Godot 0 | C6-5·C6-4·C6-1·VM-P3 전부(정본 맞춤 전 트리 — 뒤의 정본 맞춤은 상한 비교 `≥`·목표 인수 값·디버거 결과 시점뿐이라 벤치 경로 영향 없음) |
| 후(참고 — 커밋 `0263217`) | 17:11:26~17:14:03 · 1.98 → 3.20 → 3.46 · **다른 작업자 Godot 1개 동시 실행**(조용한 값 아님) | 같은 코드 + 정본 맞춤 — §4.1 |

µs/단계(L2 = 제품 조립 tick 루프만 — P3-M §4 표와 같은 열):

| 프로그램 | 전 L0 / L1 / L1s / **L2** | 중간 L2 | 후 L0 / L1 / L1s / **L2** |
|---|---|---|---|
| maze (57) | 19.83 / 28.21 / 33.16 / **30.64** | 31.07 | 19.06 / 28.94 / 33.51 / **32.38**(N-I-07) |
| sense_worst (1,641) | 9.28 / 16.52 / 18.95 / **17.43** | 17.10 | 8.59 / 15.72 / 17.13 / **16.42** |
| no_command_loop (3,241) | 7.30 / 11.34 / 15.96 / **11.79** | 12.01 | 6.54 / 10.47 / 13.70 / **11.41** |
| nested_12 (23) | 8.92 / 13.84 / 20.15 / **15.52** | 15.89 | 7.97 / 13.01 / 17.31 / **14.83** |
| forever_change 2×1 (10,000) | 14.14 / 18.86 / 23.88 / **20.00** | 13.19 | 7.42 / 11.74 / 14.54 / **12.54** |
| **forever_change 최악 보드 16×16·엔티티 128** (10,000) | 537.27 / 546.85 / 589.20 / **549.67** | **20.87** | 14.88 / 18.62 / 21.45 / **20.82** |

연산 단가(µs): `world.state_key()` 최악 보드 **1,563.17 → 0.95**(같은 세대 재사용) · 6×6 16.85 → 0.14 · `vm._state_key()`(6×6) 21.30 → 4.15 · `vm.get_call_stack` 0.415 → 0.107(VM-P3) · `dbg.get_step_info`(maze) 4.39 → 2.70(스냅숏 없음 — C6-1) · `world.evaluate_goals` 1.77 → 2.42(목표 문장 인수 사전 — Q6).
BENCH-07(`vm_us_per_step`, 1000회): 전 maze 34.01 · nested_12 34.11 · no_command_loop 12.09 · sense_worst 17.25 → worst 34.11 · `frame_step_budget_low` 58 /
후 maze 34.74 · nested_12 31.44 · no_command_loop 11.30 · sense_worst 16.45 → worst 34.74 · `frame_step_budget_low` 57(실행마다 준비 비용 maze 142 → 177 µs —
prepare가 디버거를 지우고 처음 목표 진행을 읽음(A2·C6-1) + HeadlessRunner 한도 사본(C6-4)).

해석: 최악 보드 명령 없는 반복의 단계 비용 **549.7 → 약 21 µs**(×26 — 열쇠의 보드 몫이 세대 캐시로 0). 예산 200단계 프레임 = 약 4.2 ms(M4)이고, 이제 C6-4 상한 2.0 ms가 프레임을 묶는다(실제 퍼즐 `--puzzle-program=busy` 프레임 측정은 P3-K의 M1 전·후 측정 몫 — 이 메모는 마이크로 벤치만). 남은 최악 보드 몫(작은 보드 L0 7~8 µs 대비 +7 µs)은 VM 열쇠 문자열 연결(보드 몫 문자열이 길다)·사전 해시다 — VM-P1 (b)(바뀌는 상태만)는 측정이 요구할 때만(Q1).
BENCH-07은 짧은 실행의 고정 비용(prepare·보고서)에 끌리는 값이라(P3-M §4 ⑤) 열쇠 캐시가 거의 안 보인다 — VM-P5(P3-K) 뒤에 비교.

### 4.1 후(참고 — 커밋 `0263217`, 조용하지 않음)

17:11~17:14Z, 다른 작업자의 GdUnit Godot이 함께 돌았다(load 1.98 → 3.46) — 표 근거로 쓰지 않는다: L2 maze 33.84 · sense_worst 16.61 · no_command_loop 11.35 ·
nested_12 16.74 · forever_change 13.82 · **최악 보드 22.63**(L0 16.57 · L1s 23.53) · BENCH-07 worst 38.55(maze) · `frame_step_budget_low` 51. 방향은 같다
(최악 보드 549.7 → 20~23 µs/단계). 실제 퍼즐 프레임 전·후(`--puzzle-program=busy`)는 P3-K(조용한 때).

## 5. 재현 시험(PLAUSIBLE — 먼저 쓰고 고치기 전 코드에서 실패 확인)

고치기 전 상태 = 그 결함의 고침만 뺀 트리(A12는 고치기 전, A7·B12·N-B14는 고침 줄을 잠시 끈 사본 — 끝나고 되돌림). 명령: `tools/ci/to 900 tools/ci/g --headless --path . -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd --ignoreHeadlessMode -c -a <suite> -rd res://build/scratch/gd_repro`(16:58Z, load 2.28).

| 결함 | 시험 | 고치기 전 결과(한 줄) | 판정 |
|---|---|---|---|
| A12 | `test_unvalidated_literal_out_of_range_faults` | `Expecting: 'faulted' but was 'finished'` — 2^62 × 4가 int64에서 0으로 넘쳐 범위 검사를 통과, v1 = 0으로 끝 | **재현됨 → 고침** |
| A7 | `test_time_limit_while_waiting_settles_presentation_first` | `could not find elements: ["sync_to"]` — 시간 한도 결과 연출 전에 표현 멈춤·보드 맞춤 없음(걷기 트윈이 남은 채 연출) | **재현됨 → 고침** |
| N-B14 | `test_goals_not_met_message_placeholders_are_filled` | `ko core.fail.goals_not_met.reach → 깃발까지 {n}칸 남았어!` · `en … {n} more tiles` · `ko core.fail.goals_not_met.deliver → {item}, 아직 {npc}에게 안 줬어.` | **재현됨 → 고침**(deliver도 같은 결함 — 목록에 없던 것) |
| B12 | `test_ending_watchdog_finishes_without_outcome_signal` | `Expecting: 'SUCCEEDED' but was 'ENDING'` — 결과 연출 완료가 안 오면 ENDING에 머묾 | **재현됨 → 고침(C6-3)** |

## 6. 변이 표(고친 결함을 다시 넣음 → 새 시험 실패 확인, 코드는 되돌림)

도구: 스크래치 변이 실행기(파일 한 곳을 바꿈 → 그 suite만 headless 실행 → 대상 시험 FAILED 확인 → 원본으로 되돌림, 한 번에 변이 하나).
17:08~17:11Z(커밋 `c0b0382` 트리, 시작 load 1.62) · **25개 모두 잡힘** · 끝난 뒤 `git status` 깨끗(코드 되돌림 확인). N-I-08 고친 뒤 C6-1 쪽 5개(M06·M14·M15·M16 + 새 M25)를 다시 돌려 모두 잡힘(17:3x Z).

| # | 결함·고침 | 변이 | 잡은 시험 | 실패 출력(한 줄) |
|---|---|---|---|---|
| M01 | C6-5 캐시 | 세대 비교를 늘 거짓(매번 새 직렬화) | `test_state_key_reuses_serialization_within_state_generation` | `읽기만 한 동안 다시 직렬화했다 … Expecting: 3 but was 10` |
| M02 | C6-5 세대 | `restore`가 세대를 안 올림 | SIM-T52 · 위 시험 | `leaf ["actor", "cell"] did not change the key` |
| M03 | C6-4 | 상한에 닿아도 `break` 안 함 | `test_frame_time_cap_ends_tick_without_changing_result` | `Expecting: 4 but was 62` |
| M03b | C6-4 경계 | `≥` → `>`(넘으면) | 같은 시험 | `Expecting: 4 but was 5` |
| M04 | C6-4 headless | HeadlessRunner가 상한을 안 끔 | 같은 시험 ⑤ · `test_headless_runner_drives_controller_with_virtual_clock` | `Expecting: 2200 but was 2500` |
| M05 | A1 | 다른 이유가 있으면 `user`를 안 넣음(옛 순서) | `test_step_completion_adds_user_reason_with_other_reasons` | `Expecting: 'PAUSED' but was 'STEPPING'` · 명령 1 대신 2 |
| M06 | A2 | `prepare`의 디버거 `clear()` 지움 | `test_prepare_clears_debugger`(+ C6-1 시험) | `Expecting: must be empty but was '[<RefCounted…>, <RefCounted…>]'` |
| M07 | A7 | 표현 대기 중 시간 한도에서 `sync_to` 안 함 | `test_time_limit_while_waiting_settles_presentation_first` | `could not find elements: ["sync_to"]` |
| M08 | A8 | 없는 이유 `resume` 로그 지움 | `test_ignored_resume_run_step_are_logged` | `Expecting: 1 but was 0` |
| M09 | A8 | 다른 이유가 남은 PAUSED `run` 로그 지움 | 같은 시험 | `Expecting: 2 but was 1` |
| M10 | A11 | 구름 파라미터를 종류 이름(timed_platform)·고정 키로(옛 꼴) | `test_cloud_params_follow_cycle_spec_mapping` | `Invalid access to property or key 'b1'` |
| M11 | A12 | 리터럴 범위 확인 끔 | `test_unvalidated_literal_out_of_range_faults` | `Expecting: 'faulted' but was 'finished'` |
| M12 | Q6·R-β ⑤ | `goals_not_met_failure`가 목표 문장 인수를 안 합침 | `test_goals_not_met_message_placeholders_are_filled` | `ko core.fail.goals_not_met.reach → 깃발까지 {n}칸 남았어!` |
| M13 | Q6 | reach 거리 `n` 계산 빠짐 | 같은 시험 | `Invalid access to property or key 'n'` |
| M14 | C6-1 | 디스패치 때 표현 기준 상태까지 갱신(presented = true — 옛 시점, N-I-08 뒤 다시 돌림) | `test_goal_status_and_step_info_follow_presentation`(+ `test_goal_checks_with_scripted_goals`) | `Expecting: 'false' but is 'true'`(표현 전에 목표 1/1) |
| M25 | N-I-08 | 디스패치 때 결과(경고·사건)를 안 넘김 | 같은 시험 | `Expecting to be greater than: 0 but was 0`(표현 중 방금 일어난 일 없음 — IT-LO-03 실패와 같은 원인) |
| M15 | C6-1 DBG-G3 | 해 보기도 목표 진행 갱신 | 같은 시험 | `Expecting: 'false' but is 'true'`(해 보기 뒤 칩 1/1) |
| M16 | C6-1 DBG-G4 | `StepInfo.tick`을 지금 월드(시뮬레이션)에서 | 같은 시험 | `Expecting: 0 but was 1` |
| M17 | C6-3 | ENDING tick에서 감시 안 함 | `test_ending_watchdog_finishes_without_outcome_signal` | `Out of bounds get index '0' (on base: 'Array[RunReport]')`(ENDING에 머묾) |
| M18 | C6-3 경계 | "넘으면" → "이상" | 같은 시험 | `speed 1.0 … Expecting: 0 but was 1`(문턱에서 미리 끝냄) |
| M19 | B13 | WAITING 중 `step`이 `_used_step`을 안 셈 | EC-T13 `test_mode_switch_mixed` | `Expecting: 'mixed' but was 'run'` |
| M20 | B14 | 링크 대상이 이미 그 상태여도 이벤트 | SIM-T20 `test_switch_toggle_and_links` | `Expecting: 3 but was 4` |
| M21 | B15 | 변수 `initial` 하한 검사 지움 | PV-T23 `test_variable_initial_out_of_range` | `Invalid access to property or key 'message_args' on … 'Nil'`(−10000 오류 없음) |
| M22 | B16 | 되돌리기 깊이 101 | PM-T05 `test_undo_insert_keeps_seq` | `Expecting: 100 but was 101` |
| M23 | B16 | 다시하기가 되돌리기 스택에 안 올림 | 같은 시험 | `Expecting: 'true' but is 'false'` |
| M24 | VM-P3 | CALL 프레임을 뺄 때 호출 스택을 안 줄임 | VM-T24 `test_function_call_and_return` | `…["turn:left", ["main", "f1"]]` (기대 `["main"]`) |

## 7. 실제로 돌린 명령과 결과

| 때(UTC) | 명령 | 결과 |
|---|---|---|
| 16:39 | `tools/ci/to 300 tools/ci/g --headless --path . --import`(격리 HOME) | 종료 0 |
| 16:39~16:44 | 전 벤치(§4) | vm_profile 종료 0 · BENCH-07 종료 0 |
| 16:46~16:47 | 중간 벤치(C6-5 + C6-4) | 종료 0 |
| 16:58 | 재현 실행(§5) | 대상 4건 FAILED(기대) |
| 17:00 · 17:03 · 17:08 | 소유 suite(`tests/unit/{coding,board,stage}` → + `tests/unit/domain` · `tests/unit/application/{stage,coding}`) | 302 → 431 testcase, 실패 0 |
| 17:00 | 다른 작업자 suite 영향 확인(`tests/integration/{coding,app,ui}` · `tests/unit/presentation` · `tests/scenario` · `tests/module`) | 258 testcase, 실패 0 |
| 17:05~17:07 | 후 벤치 1(VM-P3·C6-1 포함, 정본 맞춤 전) | 종료 0 — 최종 값은 §4.1 |
| 17:08~17:11 | 변이 25(§6) | 모두 잡힘 |
| 17:14~17:22 | CI 1 `tools/ci/run_ci.sh --phase 3`(커밋 `5287675`, 깨끗한 트리) | run `20261207T171419Z-5287675-ntpx` · FAIL 3 = R3(창 모드 9 + **IT-LO-03 실패 1**) · V2(C6 종료 100) · V5(실패 3) — 원인 N-I-08 → 고침 |
| 17:2x | IT-LO-03 단독 재현 + 진단(컨트롤러 상태 출력 — 임시, 되돌림) | 실행은 정상 종료, 경고 말풍선만 안 뜸(결과가 표현 완료 뒤에 와서) |
| 17:3x | 고친 뒤 소유 suite + `tests/integration/{localization,coding}` | 468 testcase, 실패 0 |
| 17:28~17:37 | **CI 2** `tools/ci/run_ci.sh --phase 3`(커밋 `9881a7d`, 깨끗한 트리 — headless) | run **`20261207T172848Z-9881a7d-0aei`** · `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3만**(`not_executed=9 failed=0` — 창 모드 ID: ES-T05·IT-LO-06·IT-LO-08·IT-SL-04·SCN-01·SCN-02·SCN-03·UX-A03·UX-A09) · **R1 `required=428 missing=0`** · V1~V11(testcase **1028**, orphans 0) · PI · L1(`violations=0 files=453`) · T1 · R2 · **R4 `planned_total=656`(불변)** · R5 · **G1 `commit=9881a7d dirty=False`** pass · `required_tests.json`: required 428 · found_in_source 428 · executed_passed 419 · missing_in_source [] · failed [] · C6 477,485 ms |
| 17:37 | 문서 R1(CI 2 뒤, 같은 트리) | `r1_exit=0` · `checks=192 passed=192 findings=0` · R1 ALL PASS |
| 17:11 | 문서 R1 `python3 docs/_shared/review/r1/run_all.py > log; echo $?`(메모 커밋 전) | `exit=0` · `checks=192 passed=192 findings=0` · **R1 ALL PASS** |

## 8. 변경 요청(소유 밖 — 무엇·왜·제안)

| # | 대상 | 무엇·왜 | 제안 |
|---|---|---|---|
| ① | P3-L(CE §9.6 · AR §5.11) | 디버거 선택 인수 둘: `begin_run`의 네 번째 `exploration: bool = false`(N-I-01 — 해 보기 실행이 목표 진행을 갱신하지 않게, DBG-G3) · `on_outcome`의 네 번째 `presented: bool = true`(N-I-08 — 디스패치 때 false로 결과·경고만, 표현 기준 상태는 true일 때만) | §9.6 선언 두 줄 고침(기본값 있어 기존 호출 그대로) + DBG-G1에 "presented = true인 on_outcome" 한 마디 |
| ② | P3-L(DM §6.2·§7.5·§14) | 새 이름 두 개: CycleSpec 보조 `rule_params`(엔티티 params → {period, solid_ticks, phase} — TP-8 대응, A11) · GoalStatus 선택 필드 `message_args`(목표 문장 인수 — 메모리 전용, `to_dict` 꼴 불변 — N-L-4의 "넘기는 방법" = 이것) | DM §6.2 CycleSpec 줄·§7.5/§14 GoalStatus 행에 한 줄씩(Queen 확인 — N-L-4) |
| ③ | P3-J(화면 문장 그리기)·P3-N(UI_UX_SPEC §9.2) | **인수 값 이름 번역**: `goals_not_met`의 `item`·`npc`는 메커닉 id(N-I-05) — 화면이 `core.mechanic.<id>.name`으로 번역해 넣어야 "보석 2개가 남았어."가 된다. 지금 `LocText`는 `tr(key).format(args)`라 그대로면 "gem 2개가 남았어."(P3-L 변경 요청 1과 같은 일) | 실패 패널(`failure_panel.gd`)이 `message_key`가 `core.fail.goals_not_met.*`일 때 `item`·`npc`를 이름 키로 바꿔 넘기거나 LocText 공용 규칙 |
| ④ | P3-K(`tests/performance/bench/vm_profile.gd`) | L2가 `core_defaults()` 한도라 C6-4 뒤 명령 있는 프로그램은 tick이 명령마다 끊긴다(N-I-07) — HeadlessRunner와 같게 사본에 `frame_time_cap_ms = 0` | VM-P5(BENCH-07 방법)와 함께 |
| ⑤ | P3-J(편집기) | 조건 설명 `core.debug.value.variable`의 `{name}` = 변수 id(`v1`)를 그대로 넘긴다(디버거) — 보이는 이름(프리셋 `label_key`)으로의 번역은 화면 몫(P3-L 변경 요청 1과 같음) | ③과 같은 규칙 |

## 9. 결정 요청

| # | 무엇 | 선택지 · 권장 |
|---|---|---|
| ① | VM-P1 (b)(열쇠 = 바뀌는 상태만) | C6-5 뒤 최악 보드 549.7 → 약 21 µs/단계 · 프레임은 C6-4가 묶음 → **(b) 안 함** 권장(Q1 "측정이 요구할 때만") — P3-K 실제 퍼즐 전·후 측정 뒤 다시 |
| ② | VM-P4 나머지(변수·가장 안쪽 반복 게으르게 · 실행 기록 고리 버퍼) | 디버거 몫 약 +4 µs/단계 · 2,000개 뒤 +1.2 µs. 끝난 뒤 값 뜻(가장 안쪽 반복)이 바뀌어 판별 시험을 새로 세워야 함 → **P6 성능 다듬기로 미룸** 권장 |
