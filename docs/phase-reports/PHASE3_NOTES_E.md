# Phase 3 메모 — P3-E 실행 엔진 (단계 2) (작업자 메모, 정본 아님)

> 지시: Queen → P3-E(2026-12-07). 읽은 것: `PHASE3_STEP2_BRIEF.md` 전부 · `PHASE3_PLAN.md`(작업 분해 P3-E 행·부록 A·부록 C) ·
> `PHASE1_WAVE1_BRIEF.md` §2~§5 · `PHASE3_NOTES_S.md` §3·§9 · 정본 CODING_ENGINE v0.4.1 §5·§6·§7·§9·§10·§11·§13.4·§13.7·§13.8 ·
> ARCHITECTURE §5.11 · DATA_MODEL §10.8 · UI_UX_SPEC §1.3·§6.7~§6.9(문장 기준). 기준 커밋 `ff8976c`(worktree = main 끝 확인).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | `git log --oneline -1` = `ff8976c` |
| A. VM(ProgramInterpreter·VmFrame) | 완료 | 커밋 `e300e9f` |
| B. 디버거·설명 모델 | 완료 | `a2f77a1` |
| C. 컨트롤러(상태 기계·세대·LIM-T·EC-W·즉시 실행) | 완료 | `a2f77a1` |
| D. HeadlessRunner | 완료 | `a2f77a1`(상속 지점 `_make_world`) |
| E. `localization/{ko,en}/coding.json` | 완료 | 152키(ko·en 같은 키·같은 자리표시자) |
| F. 시험 73개 + 계획 ID 없는 확인 4개 + 변이 | 완료 | `dbe73e1` · 변이 20개 모두 잡힘(§6) |
| G. `run_ci.sh --phase 3` | 완료 | 마지막 run `20261207T100211Z-cd189f9-sfe3` — R1·R3만 FAIL(기대), 내 ID 73개 실행·통과 |

## 2. 만든 것

| 파일 | 내용 |
|---|---|
| `core/domain/coding/program_interpreter.gd` | 명시적 스택 VM(CE §5): VM-S1~S5 · VM-1(세는 단계 1개, 정리 동작 방어 상한 10,000) · 처리기 표 §2.4 전부 · 반복 3종(TIMES 횟수 진입 때 1번, UNTIL 앞에서 검사) · if/if_else · 함수(VM-F1 깊이) · 변수·정수 ±9999(VM-V4)·입력 범위(VM-V7, 리터럴 포함) · 단락 평가 없음 · VM-R1~R4 · 한도(VM-L1·VM-C2, 가장 안쪽 반복, `forever_limit` 키) · 무한 반복 열쇠(VM-E1·E2) · 재귀 0·await 0 |
| `core/domain/coding/vm_frame.gd`(새) | VmFrame(CE §5.3 필드) + 열쇠 분류 `KEY_FIELDS`·`KEY_EXCLUDED`(VM-E2c) + `signature()` |
| `core/application/coding/execution_controller.gd` | CE §6.2 전이 표 그대로(EXPLORED 행·열), 무시 + 로그 · 세대 EC-GEN1·2 · 보이는 단계(§6.5) · 목표 EC-G1·G2·G3·G7 · tick 예산 루프(재귀 없음) · EC-SEQ1 · EC-W1·W2 · EC-END1~3 · LIM-T0~T7(시간원 ClockPort 하나) · 즉시 실행 IX-1~R6 · RunReport §6.11 |
| `core/application/coding/execution_debugger.gd` | CE §9 전부(trace 상한 2,000·블록별 횟수·조건 설명 트리·한 단계 정보·지나간 길) + §10 `explain`·`explain_validation` |
| `core/application/coding/headless_runner.gd` | CE §6.12: InstantPresenter + VirtualClock, `advance(100)` → `tick()` 루프, 상속 지점 `_make_world(stage)` |
| `localization/{ko,en}/coding.json`(새) | `core.fail.*`(종료 12 + 변형 + 힌트 + 머리말 3) · `core.warn.*`(경고 4 + 이유 변형) · `core.validate.*`(34 + 머리말) · `core.debug.*`(조건 설명·반복 머리) · `core.editor.drop.*`(DT 10 + P3-A CR-A4의 function_limit·bad_slot) · `core.editor.palette.*`(7) — 152키. 문장 = UI_UX_SPEC §6.7~§6.9 반말 최종안(없으면 CE 예시), ko 실패·검증 ≤ 30자 |
| `tests/support/scripted_world.gd` | 더하기만: `reason_script`·`checked_cell_script`(감지 근거 대본)·`actor`(스냅숏 actor) |
| `tests/unit/coding/test_program_interpreter.gd`(새) | VM 38개 |
| `tests/unit/coding/test_execution_controller.gd`(새) | EC 28개 + 계획 ID 없는 확인 3개 |
| `tests/unit/coding/test_execution_debugger.gd`(새) | DBG 7개 + 계획 ID 없는 확인 1개 |

### 실제 / 스텁 / 대역 사용

| 대상 | 이 단계에서 | 시험에서 |
|---|---|---|
| BlockRegistry·blocks.json | 실제(척추) | 실제 `core/data/blocks/blocks.json` |
| ProgramModel(읽기)·ProgramBuilder | 실제(척추) | 실제 |
| CommandDispatcher | 실제(척추 CD-1~5) | 실제 |
| InstantPresenter·VirtualClock | 실제 **제품 코드**(척추) | EC-T32·DBG-T01·T03·T04·T09·HeadlessRunner 확인 = 제품 경로 |
| ProgramValidator | **스텁**(P3-A — 늘 `[]`) | 컨트롤러는 오류 목록이 오면 실행을 막도록 구현(`severity == error`로 직접 판정 — `has_errors` 스텁에 기대지 않음). 실제 검증 연동은 단계 3 교차 확인 |
| BoardSimulation | **스텁**(P3-B) | 모든 계획 ID = **ScriptedWorld 대역**. HeadlessRunner 기본 경로는 지금 `not_implemented` → internal_error 보고서(계획 ID 없는 확인이 이것을 봄) |
| StageEvaluator.goals_not_met_failure | **스텁**(P3-B — null) | null이면 최소 대체 FailureInfo(N-E15). 계획 ID 시험은 이 값의 세부에 기대지 않음 |
| RecordingPresenter·FakeClock·MemoryLogSink | 대역 | EC 대부분(수동 완료·시계·로그 세기) |

계획 ID별 경로: **VM 38개 = ScriptedWorld 대역 통과** · **EC 28개 = ScriptedWorld + RecordingPresenter(+FakeClock) 대역 통과**(EC-T32만 제품 InstantPresenter, EC-T23은 RecordingPresenter `auto_complete`) · **DBG 7개 = ScriptedWorld 대역 통과**(T01·T03·T04·T09는 제품 InstantPresenter로 컨트롤러를 거침, T02·T05는 VM 직접, T06은 실제 Core 카탈로그).

## 3. 정본과 다르게 한 곳 · 내가 정한 것 (N-E)

- **N-E01 세대 = 호출의 몫**: EC-GEN1(올리는 때 run·step 시작·stop·reset·close, restart = 2)과 EC-T30(+1/+1/+1/+2/+1)이 **어느 상태에서 불러도** 성립하게: 실행 중 `reset` = 정지(+1) 뒤 처음으로(추가 없음), 실행 중 `close` = 정지(+1) 뒤 CLOSED, 실행 중 `restart` = 정지(+1) + run(+1). ENDING에서 `stop`은 EC-END2 문구대로 `cancel(g)` + `sync_to(final)`만(세대 그대로), ENDING에서 reset·restart·close는 건너뛰기 → `run_finished` → 각자 몫(+1/+2/+1).
- **N-E02 명령 단위도 `node_entered`**: CE §6.2 내부 사건 표는 `advanced`(보이는 단계)에만 적었지만 EC-T11이 move 단위마다 `n1, n1`을 기대하고 §6.5가 "한 단계 = 단위 명령 1개"라, 보이는 단계(명령 포함)마다 낸다.
- **N-E03 머리말 키**: 정본에 키 이름이 없다 → 종료 실패 `core.fail.cheer.{so_close, almost, its_ok}`("아깝다!/거의 다 왔어!/괜찮아!")를 explain 호출마다 돌아가며, 검증 `core.validate.cheer`("아직 준비가 덜 됐어"), 경고는 머리말 없음(패널 없음 — UI_UX_SPEC §6.9).
- **N-E04 변형 힌트 키**: CE §10.3 표는 변형마다 다른 tip을 주는데 DM §10.6의 `hint_key`는 `core.fail.<code>.hint` 하나뿐 → explain()은 message_key가 변형(`core.fail.<code>.<variant>`·`core.fail.forever_limit`)이면 tip_key = message_key + `.hint`, 아니면 FailureInfo.hint_key. 카탈로그에 변형 힌트 12개(goals_not_met 7·fell_void 2·value_out_of_range.input·forever_limit·goals_not_met 바탕)를 넣었다. 경고·검증은 tip 없음.
- **N-E05 VM-T45 대조 픽스처**: CE §13.4는 "분류 안 된 필드를 더한 픽스처 스크립트(tests/support/)" — 내 소유 밖이라 시험 파일 안 내부 클래스 `UnclassifiedFrame extends VmFrame`로 했다. 검사 함수도 시험 안 정적 함수(domain은 `get_script_property_list` 같은 Script API를 쓰지 않는다 — 계층 R-4 허용 목록).
- **N-E06 조건 설명 키**: reason_key = 전체 키 `core.debug.<CE §9.3 표의 키>`(표는 접두 없이 적음 — 화면이 그대로 번역). 정본 표에 없는 식 노드 키를 더했다: `value.number`·`op.{add,subtract,multiply}`·`sense.blocked.other`(메커닉 데이터가 켠 `sense_blocked` 타일 이유 — CE §8.3 4번 줄). 트리 노드 = 조건 식 노드만(앞순서), 반복 머리 키 `loop.*`는 카탈로그에만(화면이 branch·iteration으로 고른다). 구름 변형은 감지 칸(또는 감지 entity_id)이 `timed_platform`이면(스냅숏 entities에서 한 번 만든 칸 표).
- **N-E07 HeadlessRunner가 실행할 수 없을 때**: 월드를 못 만들거나(`BoardSimulation.from_stage` 실패) 프로그램 검증 오류면 RunReport(`ended_by = failed`, `failure = internal_error`, `details = program_missing | world_unavailable: … | program_invalid: <code> | not_started`)를 돌려준다(시그니처가 RunReport라 null 대신). 덮어쓸 자리 = `_make_world(stage) -> Result`(MT-119 상속 대역용).
- **N-E08 편집기 거절·팔레트 문장에 자리표시자 없음**: CE §2.6·§3.4 예시는 `{max}`를 쓰지만 DropTarget·PaletteItem에 max 인수가 없다 → UI_UX_SPEC §5.4 꼴("이 블록은 다 썼어")로. 검증 문장은 CE §4.2대로 `{max}`·`{min}` 유지(ValidationIssue.message_args가 싣는다).
- **N-E09 구름 감지 키 이름**: UI_UX_SPEC §6.15·§12는 `core.debug.sense.clear.cloud`, CE §9.3·DBG-T10은 `sense.blocked.clear.cloud` → **CE를 따랐다**(`core.debug.sense.blocked.clear.cloud`). UI_UX_SPEC 정리 요청(CR-E5).
- **N-E10 즉시 실행은 `run_started`를 내지 않는다**: CE §6.10 "Run·Step 시작·Restart마다" + §12.3 "runs_total에 안 셈".
- **N-E11 중간 목표 확인은 목표가 1개 이상일 때만**: EC-G1 "모두 충족"을 빈 목록에도 참으로 두면 목표 없는 대본(ScriptedWorld 기본 — C-12)에서 `repeat_forever`가 첫 명령에 끝난다. 프로그램 끝(EC-G2)은 빈 목록 = 성공(C-12). 실제 스테이지는 목표 ≥ 1(DM §7.5)이라 차이 없음. 즉시 실행 배너도 목표 ≥ 1일 때만.
- **N-E12 로그**: 무시한 호출 debug `ignored_call {call, state, reason}`, 늦은 콜백 debug `late_callback_dropped`, EC-SEQ1 warn `completion_seq_mismatch`, EC-W1 warn `presentation_timeout`(범주 `exec`, data `code`). 로거는 선택 필드 `logger`(CommandDispatcher.logger와 같은 방식 — AR §5.11 생성자 불변). 조립(StageSession, P3-G)이 넣는다.
- **N-E13 PAUSED에서 이유가 모두 지워지는 resume = "멈추기 전 모드"**(§6.2 표 문구): 한 단계 경계의 PAUSED{user}에서 `resume(&"user")`이면 STEPPING(한 단계 더 가고 멈춤). 상태도(§6.1 그림)의 "PAUSED → RUNNING: run() / resume()"과 다를 수 있다 → Q-E1.
- **N-E14 공개 보조(정본에 없는 이름 — 더하기만, 계약 시그니처 불변)**: `ProgramInterpreter.set_input_limits(d)`(CE §3.8 ③ — VM이 palette.input_limits를 알 길이 start()에 없음)·`get_innermost_loop_id()`(시간 한도 node_id) · `ExecutionController.logger`·`get_normalized_run_ms()`(LIM-T4 누적 — 진단·시험) · `ExecutionDebugger.next_hint_level`(suggest.hint_level — 세션이 넣음)·`bind_world(w)`·`set_cloud_params(d)` · `VmFrame.KEY_FIELDS`·`KEY_EXCLUDED`·`signature()`·`list()`·`of()` · `HeadlessRunner._make_world` · ScriptedWorld 대본 3개. → CR-E4.
- **N-E15 goals_not_met FailureInfo**: `StageEvaluator.goals_not_met_failure`(P3-B)를 먼저 부르고, null이면 최소 대체(첫 미달 목표의 `core.fail.goals_not_met.<type>` + `goal_index`·`goal_type`). P3-B 구현 뒤에는 그쪽 값이 쓰인다.
- **N-E16 prepare도 복사**: 편집기가 이미 `duplicate_deep()`를 넘겨도 prepare가 한 번 더 복사한다(실행은 항상 복사본 — AR §3.2, EC-T10). instant_run도 복사.
- **N-E17 리터럴 입력도 범위 확인**: VM-V7은 "식 결과"만 적었지만 VM은 검증기를 믿지 않으므로(§5.2) 리터럴 `steps`·`count`도 같은 범위(입력 범위 ∩ input_limits)로 확인한다. `value_number` 리터럴(−99~99)은 확인하지 않는다(정수 ±9999는 연산 뒤 검사).
- **N-E18 완료 지점의 시간 한도가 그 명령 결과보다 먼저**: LIM-T7 ② "누적 뒤 넘었으면 time_limit"을 `vm.resume(outcome)` 전에 판정(그 명령이 failed여도 time_limit). 보드에는 이미 적용됨(final_snapshot은 그 뒤 상태).
- **N-E19 감시 시간 초과의 완료**: 디스패처 대기를 `cancel(g)`하지 않는다(InstantPresenter는 cancel(g)이면 그 세대의 뒤 요청을 모두 막음) — `sync_to` 뒤 저장해 둔 결과로 컨트롤러가 직접 완료. 그 명령의 늦은 완료가 오면 컨트롤러가 `completion_seq_mismatch`로 버린다.
- **N-E20 블록별 실행 횟수 = 블록에 들어간 수**: 명령은 첫 단위에서, 반복은 첫 머리에서, 그 밖은 보이는 단계마다 +1. `last_visible_index`는 그 문장의 마지막 보이는 단계(DBG-T03: move 3회·마지막 6, 반복 1회·마지막 7).
- **N-E21 StepInfo.next_tick_cloud**: BoardSnapshot에 구름 파라미터가 없어 `set_cloud_params(entity_id → {period, solid_ticks, phase})`를 받은 경우에만 채운다(TimedPlatformRule.is_solid(params, tick + 1)). 조립(StageSession — P3-G)이 스테이지 entities에서 넣어야 한다 → CR-E3.

## 4. 계약/도구 변경 요청

| # | 대상 | 무엇·왜 | 제안 |
|---|---|---|---|
| CR-E1 | CE §6.2 내부 사건 표 | 명령 단위도 보이는 단계(§6.5) — EC-T11이 `node_entered` 기대(N-E02) | "VM `command` → … `node_entered(statement_id, g)` → 상태 WAITING → dispatch" 한 줄 |
| CR-E2 | DM §3.2·§10.6 · CE §10.1·§10.2 | 머리말 키·변형 힌트 키 규칙이 정본에 없음(N-E03·N-E04) | `core.fail.cheer.*`·`core.validate.cheer` 예약, tip_key 규칙("변형 키면 + `.hint`") 한 줄 |
| CR-E3 | CE §9.4 · AR StageSession | next_tick_cloud의 파라미터 출처(N-E21) | `ExecutionDebugger.set_cloud_params`를 정본에 + StageSession(P3-G)이 bind 때 1회 호출. 또는 BoardSnapshot.entities에 cycle 파라미터(열쇠 완전성 VM-E2와 함께 검토) |
| CR-E4 | AR §5.11 · CE §5·§9.6 | 공개 보조 이름(N-E14) | 기록(정본 반영 단계 6) — 특히 `set_input_limits`(CE §3.8 ③을 코드로)와 `logger` |
| CR-E5 | UI_UX_SPEC §6.15·§12 | `core.debug.sense.clear.cloud` ↔ CE `core.debug.sense.blocked.clear.cloud`(N-E09) | UI_UX_SPEC 문구를 CE 키로 |
| CR-E6 | CE §6.12 · MODULE_SYSTEM §3.7 | 실행할 수 없을 때의 HeadlessRunner 보고서(N-E07) | internal_error + details 꼴을 한 줄로 |
| CR-E7 | CE §13.4 VM-T45 | 대조 픽스처 위치(N-E05) | "시험 파일 안 내부 클래스도 됨" 또는 tests/support 소유자가 픽스처를 둠 |

단계 3 교차 확인으로 넘기는 것(전제 없음 — 꾸미지 않음): ProgramValidator 실제 연동(EC-T02는 P3-G), BoardSimulation 위 엔진 25개(P3-G — 부록 A), StageSession이 `logger`·`set_cloud_params`·`next_hint_level`을 넣는 조립.

## 5. 실제로 돌린 명령과 결과

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `tools/ci/to 300 tools/ci/g --headless --path . --import` → `… --script res://tools/ci/check_scripts.gd`(격리 HOME, 매 단계) | 마지막 `CHECK files=365 errors=0` |
| `tools/ci/check_layers.sh`(컨트롤러·디버거 뒤) | `LAYER_CHECK RESULT: PASS violations=0 files=386` |
| `tools/ci/run_tests.sh --add res://tests/unit/coding`(커밋 `dbe73e1` 작업 트리) | `Overall Summary: 77 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans`(VM 38 · EC 31 · DBG 8) |
| `python3 -I build/scratch/p3e/gen_coding_catalog.py <repo>` | `wrote localization/ko/coding.json 152` · en 152(CR-A4 반영 뒤 — 처음 150, 생성기가 ko·en 키·자리표시자 같음, ko 실패·검증 ≤ 30자를 확인) |
| `python3 -I build/scratch/p3e/mutate.py <repo>`(변이 20개 — §6) | 20개 모두 해당 suite에서 실패, 매번 `git checkout`으로 되돌림, 뒤에 `git status` 깨끗 |
| 기준 커밋 `ff8976c` 사본(`git archive`, 격리 HOME)에서 `tools/ci/run_tests.sh`(C6 기본 폴더)만 시간 재기 | `BASE_C6 exit=0 seconds=432` · `Overall Summary: 621 test cases | 0 errors | 0 failures` |
| **`tools/ci/run_ci.sh --phase 3`(커밋 `52d5131`, 깨끗한 트리)** | run **`20261207T094843Z-52d5131-y1p1`** — `CI_VERDICT RESULT: FAIL failed_checks=4`: **R1** `required=428 missing=228`(남의 ID — 기대) · **R3** `not_executed=5 failed=0`(IT-LO-06·IT-LO-08·IT-SL-04·SCN-01·SCN-02 창 모드 — Queen이 기대라고 알림) · **V2 `C6:100`·V5 `1`** = 내 것이 아닌 P1 시간 예산 시험 하나(`test_strict_json_scanner.gd` `test_many_issues_in_a_large_file_scan_in_linear_time` — "980 KB scan took 3362 ms (budget 3000)"). 그때 `uptime` load average 8.9/14.1/15.3(다른 작업자 CI가 함께 돎) — 부하로 인한 벽시계 초과. 그 밖 V1·V3·V4·V6~V11·PI·L1(`violations=0 files=388`)·T1·R2·R4·R5·G1(`dirty=False`) pass. testcase 698(V11 `summary=698 xml=698`) |
| 같은 run의 `required_tests.json` + GdUnit XML에서 내 ID 73개(`build/scratch/p3e/my_ids_in_xml.py`) | `MY_IDS planned=73 executed_passed=73 failed=0 missing_in_source=0 not_executed=0 req_failed=0` |
| Queen 알림(P3-A 병합 `73124fe`, CR-A4) 반영 뒤 교차 확인 — `git archive main` 사본에 내 파일 16개를 덮어쓰고(병합하지 않음) `check_scripts` + `run_tests.sh --add res://tests/unit/coding --add …/application/localization --add …/application/coding` | `CHECK files=375 errors=0` · `Overall Summary: 188 test cases | 0 errors | 0 failures`(P3-A 실제 ProgramValidator 위에서 내 VM 38·EC 31·DBG 8 그대로 통과, P3-A 시험·지역화 시험도 통과) |
| **`tools/ci/run_ci.sh --phase 3`(커밋 `cd189f9`, 깨끗한 트리 — 마지막)** | run **`20261207T100211Z-cd189f9-sfe3`** — `CI_VERDICT RESULT: FAIL failed_checks=2` = **R1** `required=428 missing=228`(남의 ID) · **R3** `not_executed=5 failed=0`(IT-LO-06·IT-LO-08·IT-SL-04·SCN-01·SCN-02 창 모드 — 기대). 나머지 V1~V11·PI·L1(`violations=0 files=388`)·T1(BRAND·I18N·SCENE_PERF·ASSET PASS)·R2·R4·G1(`commit=cd189f9d2749 dirty=False`) **pass**, testcase 698(`xml=698 static=698`), C6 exit 0 |
| 같은 run, 내 ID(`my_ids_in_xml.py`) | `MY_IDS planned=73 executed_passed=73 failed=0 missing_in_source=0 not_executed=0 req_failed=0` |

## 6. 변이 표 (판별력 — 코드는 되돌렸다)

| 시험 파일 | 변이 | 실패한 시험(출력에서 옮김) |
|---|---|---|
| test_program_interpreter | VM-m1 식 자식 순서 뒤집기(오른쪽 먼저) | test_no_short_circuit · test_left_before_right · test_compare_boundaries · test_statement_id_for_expression_steps |
| 〃 | VM-m2 TIMES 머리 경계 `<=` → `<` | test_spec_example_command_sequence · test_repeat_times_exact · test_repeat_count_evaluated_once · test_nested_repeat_depth3 · test_deep_nesting_no_recursion |
| 〃 | VM-m3 막힘 뒤 남은 단위를 버리지 않음 | test_blocked_skips_remaining_units |
| 〃 | VM-m4 단계 한도 `>=` → `>` | test_step_limit_command_free_loop |
| 〃 | VM-m5 호출 깊이 `+1` 빠짐 | test_unvalidated_recursion_depth_limit |
| 〃 | VM-m6 무한 반복 열쇠에서 보드 몫(`world.state_key()`) 뺌 | test_repeat_until_stops · test_repeat_forever_never_finishes · test_command_limit(거짓 양성 endless_loop) |
| 〃 | VM-m7 변수 정수 상한 하나 밀기 | test_int_range_boundary |
| test_execution_controller | EC-m1 tick 경과 자르기 250 → 2500 | test_time_limit_normalized · test_single_time_source |
| 〃 | EC-m2 완료 지점 경과도 자름 | test_single_time_source · test_headless_runner_drives_controller_with_virtual_clock |
| 〃 | EC-m3 이유 있는 WAITING도 시간을 셈 | test_watchdog_and_time_paused_with_reasons |
| 〃 | EC-m4 stop이 세대를 올리지 않음 | test_stop_during_presentation · test_all_valid_transitions · test_generation_rules |
| 〃 | EC-m5 연출(present_outcome)을 확정(run_concluded)보다 먼저 | test_run_fall_failed · test_result_confirmed_at_ending_entry |
| 〃 | EC-m6 감시 문턱 `>` → `>=` | test_presentation_watchdog · test_watchdog_and_time_paused_with_reasons |
| 〃 | EC-m7 무시한 호출을 로그하지 않음 | test_invalid_transitions_ignored · test_close_during_run |
| test_execution_debugger | DBG-m1 trace 상한 하나 밀기 | test_trace_cap |
| 〃 | DBG-m2 감지 기록 번호 = 지난 단계 번호 | test_trace_kinds_and_order |
| 〃 | DBG-m3 블록 횟수 = 보이는 단계마다 | test_block_run_counts |
| 〃 | DBG-m4 조건 트리 앞순서 뒤집기 | test_condition_explanation_tree |
| 〃 | DBG-m5 clear가 지나간 길을 비우지 않음 | test_clear_on_new_generation |
| 〃 | DBG-m6 ko 카탈로그에서 `core.fail.endless_loop.hint` 지움 | test_every_code_has_messages |

## 7. C6 소요 시간

| | 값 | 조건 |
|---|---|---|
| 전 | **432 s**(621 testcase) | `ff8976c` 사본, `run_tests.sh`만, 같은 기계(M4) — 다른 작업자 부하 있음(정확한 load 미기록) |
| 후(부하 큼) | 549 s(`C6 … 548697 ms`, 698 testcase) | run `20261207T094843Z-52d5131-y1p1`, load average 약 14~15 — 이때 P1 벽시계 예산 시험 하나가 넘쳤다(§5) |
| **후(마지막)** | **410 s**(`C6 exit=0 410391 ms`, 698 testcase) | run `20261207T100211Z-cd189f9-sfe3`, 끝난 직후 load average 1.93 / 4.81 / 9.72 |

- 내 시험 77개가 C6에 더하는 시간은 1 s 미만이다(GdUnit 출력: VM 38개 171 ms · EC 31개 213 ms · DBG 8개 158 ms). 전 432 s → 후 410 s의 차이·549 s는 기계 부하(병렬 작업자 CI) 흔들림이라 C6 타임아웃 근거로 쓰지 않는다(단계 6 실측 × 5 — 조용한 기계에서).

## 7-1. Queen 알림 처리 (P3-A 병합 `73124fe`)

- **CR-A4**: `core.editor.drop.function_limit`("함수를 더 만들 수 없어" / "You can't make more functions") · `core.editor.drop.bad_slot`("여기에는 블록을 둘 수 없어" / "No block can go here" — 정상 흐름 밖, 안전용)을 ko·en에 더했다 → DT 10 + 2 = 12키, 카탈로그 152키. `test_debug_and_editor_keys_exist_in_catalogs`가 12개를 본다. P3-A 팔레트 이유 7개는 이미 같은 이름으로 있었다.
- P3-A 검증기의 `message_args`(main에서 읽음): `block_limit_exceeded {block, max}` · `max_blocks_exceeded {count, max}` · `param_out_of_range {param|variable_id, min, max, value}` · `too_deep {max}` · `too_many_functions {max}` · `too_many_variables {count, max}` — 내 `core.validate.*` 자리표시자(`{max}`·`{min}`)는 모두 이 안에 있다.
- CR-A1 `EditOp.duplicate_node` — 엔진은 EditOp를 쓰지 않아 해당 없음.
- 병합하지 않았다. main 사본 교차 확인 = §5 마지막 줄.

## 8. Queen 결정 요청

- **Q-E1**(N-E13): 한 단계 경계에서 멈춘 PAUSED{user}의 `resume(&"user")` = STEPPING(표 "멈추기 전 모드") / RUNNING(그림) 중 어느 쪽?
- **Q-E2**(N-E01): 실행 중 reset·close·restart의 세대 증가를 "호출의 몫"(+1/+1/+2)으로 둔 해석 확인.
- **Q-E3**(N-E11): 중간 목표 확인·즉시 실행 배너를 목표 ≥ 1일 때만 참으로 둔 것 확인(C-12 빈 목록은 프로그램 끝 성공만).
- CR-E1~E7 처리(단계 6 정본 반영 대상).

## 9. 계획 ID 배치 (73개 — 부록 A P3-E)

| 파일 | ID |
|---|---|
| `tests/unit/coding/test_program_interpreter.gd` | VM-T01~T29 · T33~T37 · T39~T41 · T45 (38) |
| `tests/unit/coding/test_execution_controller.gd` | EC-T01 · T05~T11 · T13~T15 · T20~T32 · T35~T37 · T39 (28) |
| `tests/unit/coding/test_execution_debugger.gd` | DBG-T01~T06 · T09 (7) |
