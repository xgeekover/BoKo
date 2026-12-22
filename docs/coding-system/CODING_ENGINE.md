# BoKo CODING_ENGINE — 코딩 엔진 설계 (v0.4.13, Phase 8 — 다음 단계 미리 보기 · 묶은 조건의 까닭 · 블록 아이콘 확인 자리)

| 항목 | 내용 |
|---|---|
| 목적 | BoKo의 핵심 차별화 기능인 **코딩 엔진**(원문 §4.1-B: BlockRegistry · BlockDefinition · BlockEditor · ProgramModel · ProgramValidator · ProgramInterpreter · ExecutionController · ExecutionDebugger · CommandDispatcher)과 그 결과를 정하는 **BoardSimulation 의미 규칙**을 Phase 3 구현자가 그대로 코딩할 수 있는 수준으로 확정한다 |
| 범위 | 블록 30종의 속성 값(원문 §5.2 10종), 레지스트리·팔레트 규칙, 편집 연산 모델(논리 — 시각 디자인은 `UI_UX_SPEC.md`), 검증 규칙, 스택 VM, 실행 제어 상태 기계, 안전 한도, 명령·감지·메커닉 의미, 디버거, 실패 설명 카탈로그, 즉시 실행(v0.4 — D-055 채택), 평가 입력값 산출, 단위 테스트 목록. **스키마(필드·타입)는 다시 정의하지 않고 `DATA_MODEL.md` 절 번호로 인용**한다. 별점 기준 수치·스테이지 내용은 `GAME_DESIGN.md`, 블록 색·모양 그림은 `UI_UX_SPEC.md`, 모듈 검증 절차는 `MODULE_SYSTEM.md`, 전체 테스트 계획은 `TEST_PLAN.md` 소관 |
| 작성 | B1 코딩 엔진 설계자 · 2026-11-28 · 상태 **Proposed** (Phase 0 승인 시 Accepted) · v0.4 Phase 3 착수 계약(P3-S(Queen 배정), 2026-12-07 — Queen D-056 `docs/phase-reports/PHASE3_PLAN.md` 부록 C: 즉시 실행 채택 반영·ScriptedWorld 목표·HeadlessRunner 생성자) · v0.4.5 Phase 3 단계 6 정본 맞춤(P3-L, 2026-12-08 — Queen D-065: 계약 C6-1~C6-7 · R-α 정본 어긋남 · 단계 2~4 작업자 요청 — §14.6) · v0.4.6 Phase 3 단계 6b 정본 마무리(P3-K(Queen 배정), 2026-12-08 — Queen D-066: 디버거 선택 인수 · M1 고친 뒤 실측 · BENCH-07 방법 v2) · v0.4.7 Phase 5 단계 1.5(Queen D-099 — 10.3절 실패 원인 변형 두 행, 구현 P5-I0) · v0.4.8 Core PATCH 0.2.1(Queen D-101 — 3.3절 숫자 칩을 고른 뒤 탭 = 그 입력 자리, 입력 경로만 · 편집 연산 그대로, 구현 P5-F1) · v0.4.10 Phase 6 단계 1.5 정본 동기화(P6-ID(Queen 배정), 2026-12-13 — Queen D-114 Q-ED-1 · D-115 Q-CS-2: 컨트롤러 `replay` = 다시 보여 주기, 6.10절·6.11절·11.3절 끝, 반영표 `docs/phase-reports/PHASE6_NOTES_ID.md`) · v0.4.11 Phase 6 단계 6 통합 정본 줄(P6-I1(Queen 배정), 2026-12-18 — Queen D-119 · D-120 Q-F2-2: 1.5절 로캘 블록 설명 `desc` · `help` 반말 · help ≠ desc, 줄인 문장 표 반말) |
| 산출물 | 이 문서 · `docs/coding-system/blocks.catalog.json`(= Phase 3 `core/data/blocks/blocks.json` 초안, §1.6) · `docs/coding-system/prototype/`(Phase 0 시제품 VM, §5.12) · ADR-0012·0013·0014 |
| 관련 문서 | `docs/_shared/BRIEF.md`(D-001~D-038, 용어집, §4 블록 목록, §5 메커닉 목록), `docs/_shared/ORIGINAL_SPEC.md` §2.3·§4.1-B·§5.1·§5.2·§5.3·§8·§14, `docs/architecture/DATA_MODEL.md` v0.3(§1·§4·§5·§6 — 특히 §6.2 CycleSpec·§6.3 TP-1~TP-8·§6.4, §7.5~7.11·§10 — **스키마 정본**), `docs/architecture/ARCHITECTURE.md` v0.3(§3.2·§4.5·§5.2·§5.3·§5.6·§5.11·§6.3·§6.4·§6.6 — **API 정본**), `docs/_shared/INTEGRATION_LOG_DM_AR.md`(이 문서 제안의 처리 결과 §1.1), ADR-0004(시뮬레이션 우선), ADR-0005(AST·VM), ADR-0002(GdUnit4), `docs/PRD.md` |
| 관련 REQ ID (PRD §0.2) | BLOCK-001~041·901~904(블록·레지스트리·편집·`repeat_forever`), EXEC-001~022·901~906(모델·검증·실행·디버깅·한도·안전·전역 틱·경고/실패 구분·구름 발판), PLAY-002·011·012(블록 실행으로만 클리어·조립·실행), CHAR-002·004·005·006·008(명령 ↔ 애니메이션 상태 대응), PROG-012~020(평가 입력·목표 판정·힌트 연결), UI-004(코딩 편집기 논리 모델)·UI-904(문구 톤), ARCH-025·026·902(3계층 분리·블록 UI 독립·좌표), BRAND-017(참고 서비스와 다른 점), TEST-001~004(단위 테스트), TEST-008(연동), PROC-008(이 산출물)·PROC-131~136(P3 게이트) — 절마다 머리에 다시 적고, 전부는 **부록 A REQ 추적표** |
| 반영한 결정 | D-005(시뮬레이션 우선, REQ-EXEC-901), D-006(JSON AST, REQ-EXEC-902·BLOCK-901), D-007(스택 VM, REQ-EXEC-903), D-018(방식 A/B 같은 엔진, 즉시 실행 제안, REQ-BLOCK-903), D-021(기준 해답, REQ-TEST-902), D-025(좌표, REQ-ARCH-902), D-026(실패 압박 완화, REQ-PROG-904), D-027(`repeat_forever`, REQ-BLOCK-904), D-029(Autoload `App`만, REQ-ARCH-903), **D-031**(전역 `tick`·구름 발판 `timed_platform`·감지 `tick + 1`·사라지면 낙하, REQ-EXEC-904·906), **D-032**(경고와 종료 실패 구분, REQ-EXEC-905), **D-035**(문구 톤 — 실행 피드백은 반말, 실패 표시는 주황, REQ-UI-904), Queen 수정 라운드 1 결정 QD-1(`InstantPresenter`·`VirtualClock` = 제품 코드)·QD-5(REQ 추적표)·QD-9(경고·초과 표시 주황), **수정 라운드 2 결정 QD-11**(트리 일시정지 = GameManager 소유, 떠나기 순서, 표현 감시는 일시정지 시간을 세지 않음)·**QD-12**(ENDING 진입 즉시 결과 확정·저장 — `run_concluded`, 시도 ID 멱등) — R3 독립 검토 `docs/_shared/review/ARCH_REVIEW.md` AR3-003·004·008·009·020 |

> **읽는 법**: 표기 `DM §x` = `DATA_MODEL.md` 절, `AR §x` = `ARCHITECTURE.md` 절, `원문 §x` = `ORIGINAL_SPEC.md` 절. 이 문서가 새로 정한 규칙에는 ID(`REG-`, `ED-`, `PV-`, `VM-`, `EC-`, `SIM-`, `LIM-`, `DBG-`, `FX-`)를 붙였고, 테스트 목록(§13)이 이 ID를 인용한다. "Phase 0 시제품 실측"이라고 쓴 수치는 §5.12의 headless 시제품을 실제로 돌려 얻은 값이다. 그 밖의 수치는 **제안**이며 "추정"이면 그렇게 적었다.

---

## 0. 이 문서가 확정한 것 (요약)

| # | 주제 | 확정 내용 | 절 |
|---|---|---|---|
| K-1 | **`sense_blocked`** (U-DM-01) | "`move_forward` 하면 한 칸 제대로 가지 못하는가?" — 보드 밖·`void`·`water`·접힌 다리·벽·장애물·NPC·닫힌 문·**높이 차 ≠ 0** 모두 **참**. 이유(`reason`)를 디버거가 보여 준다 | §8.3 |
| K-2 | **벽에 부딪힘** (U-DM-02) | **비종료 경고**(`blocked`). 보코는 제자리에서 "콩" 하고 프로그램은 계속. 같은 블록의 남은 단위 명령은 건너뛴다(결과가 같으므로) | §8.4 |
| K-3 | **`jump`** | 앞 1칸으로, 높이 차 −1·0·+1만. \|Δh\| ≥ 2 → `too_high` 경고(제자리). 구멍·물 칸에 착지하면 떨어짐(높이와 무관). **틈(2칸) 건너뛰기 없음** | §8.4 |
| K-4 | **`interact`** | 후보 = 발밑(`reach=here`) → 앞 칸(`reach=front`). **규칙이 맞는 첫 후보**에 적용(발밑에 할 일이 없으면 앞 칸으로 넘어감). 대상별 결과 표 | §8.5 |
| K-5 | 메커닉 동작 | conveyor(들어갈 때 1칸씩 연쇄, 칸 재방문 = `conveyor_loop`), door·switch·bridge(연결 신호), fuel_cell(자원), device(켜기만), 수집(보석·열쇠·소포·연료 = 손, 코인 = 자동) | §8.6 |
| K-6 | `sense_goal` | 목표 칸(`goal` 타일 또는 `reach` 목표 칸) 위 **또는** 스테이지 목표를 모두 이룸 | §8.3 |
| K-7 | VM 단위 | `step()` 1회 = 노드 1개 평가(식 노드 포함). 아이에게 보이는 "한 단계" = 문장 블록 1개 진입 또는 단위 명령 1개 | §5.3, §6.5 |
| K-8 | 반복 의미 | `repeat_times` 횟수는 진입 때 1번 계산, `repeat_until`은 **앞에서 검사**(처음부터 참이면 0회), `repeat_forever`는 **명령마다 + 반복 머리마다** 목표 확인(U-DM-14) | §5.6 |
| K-9 | 무한 반복 조기 감지 | 결정적이므로 반복 머리에서 (VM 상태 + 보드 상태 + **`tick mod L`**)가 **똑같이 되풀이되면** 끝나지 않는 것이 증명된다 → `endless_loop`로 바로 멈춤(한도까지 기다리지 않음). 보드 부분은 `ProgramWorldPort.state_key()`(L = 구름 발판 주기의 최소공배수, 없으면 1 — DM §6.3 TP-7) | §5.9 |
| K-10 | 정수 | 범위 −9999~9999, 연산마다 범위 검사(`value_out_of_range`), 나눗셈 블록 없음(0 나누기 없음), 64비트 안에서 넘침 불가 | §5.8 |
| K-11 | 재귀 | **검증 오류**(`recursive_call`, 직접·간접). 인터프리터는 검증을 믿지 않고 `max_call_depth`로 한 번 더 막는다 | §4.3, §5.7 |
| K-12 | 실행 한도 기본값 | `max_steps` 10000 · `max_commands` 300 · `max_call_depth` 16 · `max_run_ms` 240000(**1배속 환산** 시간) · `frame_step_budget` 200 · **`frame_time_cap_ms` 2.0**(v0.4.5 — Queen D-065 C6-4: 한 `tick()` 안 VM 실행 시간 상한, 0 = 끔, Core 기본만 — 스테이지가 덮어쓰지 않는다. headless 경로는 0) | §7, §6.7 |
| K-13 | 상태 기계 | IDLE · RUNNING · STEPPING · WAITING_PRESENTATION · PAUSED · ENDING · SUCCEEDED · FAILED · STOPPED · CLOSED (AMP-4 — ARCHITECTURE v0.3 §5.11에 반영됨) | §6 |
| K-14 | 편집 연산 | 명령 패턴(Insert·Move·Remove·SetParam·Wrap·Unwrap·Duplicate·변수/함수 선언) + 되돌리기(undo) 100단계. 드래그·탭이 **같은 연산**을 만든다. 떠 있는 블록 없음 | §3 |
| K-15 | 블록 수 집계 | `value_number`(숫자 칸)만 **세지 않음** — 리터럴 파라미터와 같은 취급(DM §5.6) | §1.4, §12 |
| K-16 | **전역 틱 · 구름 발판** (D-031, REQ-EXEC-904·906) | 단위 명령 1개(`wait` 포함) = 1틱, 명령 처리 **맨 처음 `tick += 1`**. 구름 발판(`timed_platform`)은 `((tick + phase) mod period) < solid_ticks`일 때만 밟을 수 있고 아니면 `void`와 같다. 틱이 넘어갈 때 상태가 바뀐 발판마다 `entity_state_changed{cause: tick}`가 그 명령 이벤트 열 **맨 앞**, 보코가 선 발판이 사라지면 그 명령은 실행하지 않고 `fell_void`(`cause = vanish`). 들어가는 칸은 **새 틱** 기준. **`sense_blocked`는 `tick + 1` 기준**(다음 이동이 판정될 틱 — 감지 결과와 바로 다음 이동의 앞 칸 판정이 늘 일치), `sense_item`·`sense_goal`은 현재 상태 | §8.2, §8.3, §8.4, §8.6 |
| K-17 | 문구 톤 (D-035, REQ-UI-904) | 아이가 보는 실행 피드백(실패·경고·검증·감지 설명·힌트 연결 문장) = **친근한 반말**("아깝다! 보코가 구멍에 빠졌어."), 표시 색(Queen 확정): **종료 실패 = 주황**(`oops.orange`, 빨강 금지), **실행이 계속되는 비종료 경고(D-032) = 노랑**(`warn.yellow`). 실행 전 검증 오류·블록 수 초과도 주황(QD-9). 문장 최종본은 UI_UX_SPEC(§6.8·§6.9·§1.4) | §10.1, §3.8 |
| K-18 | **결과 확정과 결과 연출 분리** (수정 라운드 2 — AR3-004, Queen QD-12) | 끝(성공·실패)이 정해지면 **ENDING에 들어가는 순간** 보고서를 쓰고 **`run_concluded(report)`**를 1회 낸다 → StageManager가 평가·보상(시도 ID 멱등)·`save_now`를 먼저 끝낸다 → 그다음 결과 연출. `run_finished`는 화면용 끝 알림(연출 뒤·건너뛰기 뒤)으로 남는다(ARCHITECTURE §5.11 v0.5). ENDING 중 stop·reset·restart·close·앱 종료·크래시에도 결과는 남는다 | §6.2, §6.11 |
| K-19 | **일시정지와 시간** (수정 라운드 2 — AR3-003·009, Queen QD-11) | 트리 일시정지(`get_tree().paused`)는 GameManager 소유 — 실행 엔진·퍼즐 화면은 켜고 끄지 않는다. 시간원은 `ClockPort` **하나**, 시간 한도와 표현 감시(EC-W1)·결과 연출 감시(EC-W3 — v0.4.5)는 같은 "잘린 dt 누적"이고 `pause(reason)` 동안 세지 않는다(감시는 `resume`이 다시 건다). 프레임 시간 상한(`frame_time_cap_ms`, v0.4.5)도 같은 `ClockPort`로 한 `tick()` 안 경과를 잰다(DET-4 — 결과·단계 순서 불변). headless는 명령마다 **명목 1배속 표현 시간**(LIM-T6)만큼 시계를 앞당겨 "기준 해답 풀이 가능 ⇒ 화면에서도 `time_limit` 없음"을 보증 | §6.8, §6.9, §7.3, §6.12 |

---

## 1. 블록 카탈로그 (원문 §5.2 속성 10종)

관련 REQ: BLOCK-001·004~036·039·901·902, PLAY-014 / 형식: DM §4.1~§4.5 (이 절은 **값**만 정한다)

### 1.1 모든 블록에 공통인 값

| 원문 속성 | 필드 (DM §4.1) | 모든 블록의 값 |
|---|---|---|
| 고유 ID | `block_id` | BRIEF §4의 30개 그대로(추가·삭제 없음 — REG-15가 자동 대조) |
| 표시 이름 | `name_key` | `core.block.<block_id>.name` (ko/en 문장은 §1.3 표) |
| 설명 | `description_key` / `help_key` | `core.block.<block_id>.desc` / `core.block.<block_id>.help` (help = 학습 가이드의 긴 설명, 문장은 UI_UX_SPEC·GAME_DESIGN 작성자가 채움) |
| 아이콘 | `icon` | `res://assets/ui/icons/blocks/<block_id>.svg` (그림은 UI_UX_SPEC, 존재 확인은 REG-04) |
| 사용 가능 여부 | `availability` | `{enabled: true, since_core: "0.1.0", experimental: false}` (전역). 스테이지별 허용은 스테이지 `palette`(DM §7.6, §2.6) |
| 입력칸 라벨 | `inputs[].label_key` | `core.block.<block_id>.input.<name>` |

나머지 6종(블록 유형·입력 파라미터·허용 연결 관계·실행 명령·학습 난이도 + 표시 이름 문장)은 블록마다 §1.3 표.

### 1.2 카테고리 ID와 모양 힌트 (UI/UX와 공유하는 계약)

색은 **UI_UX_SPEC 소관**이다. 이 문서는 카테고리 ID와 그 뜻, 모양 힌트(`ui.shape`)의 *의미*만 정한다. 팔레트는 카테고리 순서(아래 표 순)로 묶고, 카테고리 안에서는 카탈로그 순서를 따른다(§2.6) — 스테이지가 달라도 같은 블록이 같은 자리에 있게.

| 순서 | `category` | 뜻(아이에게) | 들어 있는 블록 |
|---|---|---|---|
| 1 | `motion` | 몸을 움직여요 | move_forward, move_backward, turn_left, turn_right, jump |
| 2 | `action` | 멈추거나 손을 써요 | wait, interact |
| 3 | `loop` | 되풀이해요 | repeat_times, repeat_until, repeat_forever |
| 4 | `condition` | 살펴보고 골라요 | if, if_else, sense_blocked, sense_item, sense_goal |
| 5 | `function` | 묶어서 이름 붙여요 | function_define, function_call |
| 6 | `variable` | 숫자를 기억해요 | variable_set, variable_change, value_variable |
| 7 | `math` | 계산하고 비교해요 | value_number, op_add, op_subtract, op_multiply, compare_less, compare_equal, compare_greater |
| 8 | `logic` | 조건을 합쳐요 | logic_and, logic_or, logic_not |

| `ui.shape` | 의미(편집기 계약) | 블록 |
|---|---|---|
| `stack` | 문장 블록. 위아래로 이어 붙는다 | 명령 7종, function_call, variable_set/change |
| `c_block` | 문장 블록 + 안쪽 문장 슬롯 1개(입)를 가진다 | repeat_times/until/forever, if |
| `e_block` | 문장 블록 + 안쪽 문장 슬롯 2개(then·else) | if_else |
| `hat` | 최상위에만 놓이는 정의 블록(아래에 몸체) | function_define |
| `reporter` | **숫자**를 내는 값 블록 — 숫자 칸에만 끼운다 | value_number, value_variable, op_* |
| `hexagon` | **예/아니요**를 내는 값 블록 — 조건 칸(◇)에만 끼운다 | sense_*, compare_*, logic_* |

> 모양 계약: **숫자 칸에 예/아니요 블록, 조건 칸에 숫자 블록은 모양부터 맞지 않게** 그린다(UI_UX_SPEC). 엔진은 같은 규칙을 `type_mismatch`(§4)로 한 번 더 검사한다.

### 1.3 블록 카탈로그 표 (30종)

열 설명: "허용 연결 관계"는 이 블록이 **놓이는 곳**(`placement.contexts`)과 이 블록이 **품는 슬롯**(`slots`). 문장 슬롯(`body`·`then`·`else`)은 `command`·`control`·`function_call`·`variable` 유형을 받고, 식 슬롯은 `expects`와 출력이 같은 유형만 받는다(number ← `value`·`operator`, boolean ← `sensor`·`compare`·`logic`) — DM §4.5 표와 같다. "집계" = `counts_as_block`(DM §5.6).

| # | block_id | 표시 이름 ko / en (`name_key`) | 설명 ko (전문 = `help_key` · 한 줄 `description_key`는 §1.5) | 유형 · 카테고리 · 출력 · 모양 | 입력 파라미터 (타입·범위·기본값) | 허용 연결 관계 | 실행 명령 (`execution`) | 레벨 · 개념 | 집계 |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `move_forward` | 앞으로 가기 / Move forward | 보코가 보고 있는 쪽으로 칸 수만큼 걸어가요. | command · motion · none · stack | `steps`: int 1~9, 기본 1, 식 허용(number) | 놓이는 곳: statement | `command:move` {direction=forward} × `steps` 단위 | L1 · sequencing | 센다 |
| 2 | `move_backward` | 뒤로 가기 / Move back | 보는 쪽은 그대로 두고 뒤로 칸 수만큼 걸어가요. | command · motion · none · stack | `steps`: int 1~9, 기본 1, 식 허용(number) | 놓이는 곳: statement | `command:move` {direction=backward} × `steps` 단위 | L1 · sequencing | 센다 |
| 3 | `turn_left` | 왼쪽으로 돌기 / Turn left | 제자리에서 왼쪽으로 한 번(90도) 돌아요. | command · motion · none · stack | — | 놓이는 곳: statement | `command:turn` {turn=left} | L1 · sequencing | 센다 |
| 4 | `turn_right` | 오른쪽으로 돌기 / Turn right | 제자리에서 오른쪽으로 한 번(90도) 돌아요. | command · motion · none · stack | — | 놓이는 곳: statement | `command:turn` {turn=right} | L1 · sequencing | 센다 |
| 5 | `jump` | 점프 / Jump | 앞 칸으로 뛰어요. 한 칸 높거나 낮은 곳에도 갈 수 있어요. | command · motion · none · stack | — | 놓이는 곳: statement | `command:jump` | L1 · sequencing | 센다 |
| 6 | `wait` | 기다리기 / Wait | 그 자리에서 한 박자 쉬어요. | command · action · none · stack | — | 놓이는 곳: statement | `command:wait` | L1 · sequencing | 센다 |
| 7 | `interact` | 상호작용 / Use hand | 발밑이나 바로 앞에 있는 것을 손으로 써요: 줍기, 스위치 누르기, 문 열기, 건네주기. | command · action · none · stack | — | 놓이는 곳: statement | `command:interact` | L1 · sequencing | 센다 |
| 8 | `repeat_times` | N번 반복 / Repeat N times | 안에 넣은 블록을 정한 횟수만큼 되풀이해요. | control · loop · none · c_block | `count`: int 0~20, 기본 2, 식 허용(number) | 놓이는 곳: statement<br>슬롯 `body`: 문장 목록(비어도 됨) | `control:repeat_times` | L2 · loops | 센다 |
| 9 | `repeat_until` | 될 때까지 반복 / Repeat until | 조건이 '예'가 될 때까지 안의 블록을 되풀이해요. 처음부터 '예'면 한 번도 하지 않아요. | control · loop · none · c_block | — | 놓이는 곳: statement<br>슬롯 `condition`: boolean 식 1개(필수)<br>슬롯 `body`: 문장 목록(비어도 됨) | `control:repeat_until` | L2 · loops, conditionals | 센다 |
| 10 | `repeat_forever` | 계속 반복 / Repeat forever | 안의 블록을 계속 되풀이해요. 목표를 이루면 거기서 끝나요. | control · loop · none · c_block | — | 놓이는 곳: statement<br>슬롯 `body`: 문장 목록(비어도 됨) | `control:repeat_forever` | L2 · loops | 센다 |
| 11 | `if` | 만약 / If | 조건이 '예'일 때만 안의 블록을 해요. | control · condition · none · c_block | — | 놓이는 곳: statement<br>슬롯 `condition`: boolean 식 1개(필수)<br>슬롯 `then`: 문장 목록(비어도 됨) | `control:if` | L3 · conditionals | 센다 |
| 12 | `if_else` | 만약-아니면 / If / else | 조건이 '예'면 위쪽을, '아니요'면 아래쪽을 해요. | control · condition · none · e_block | — | 놓이는 곳: statement<br>슬롯 `condition`: boolean 식 1개(필수)<br>슬롯 `then`: 문장 목록(비어도 됨)<br>슬롯 `else`: 문장 목록(비어도 됨) | `control:if_else` | L3 · conditionals | 센다 |
| 13 | `sense_blocked` | 앞이 막혔나? / Way blocked? | 바로 앞 칸으로 걸어갈 수 없으면 '예'예요. 벽·바위·닫힌 문·구멍·물·높이가 다른 칸이 그래요. | sensor · condition · boolean · hexagon | — | 놓이는 곳: expression | `sensor:blocked` → `sense()` | L3 · conditionals | 센다 |
| 14 | `sense_item` | 아이템 위인가? / On an item? | 발밑에 주울 수 있는 것(보석·열쇠·소포·연료)이 있으면 '예'예요. | sensor · condition · boolean · hexagon | — | 놓이는 곳: expression | `sensor:item` → `sense()` | L3 · conditionals | 센다 |
| 15 | `sense_goal` | 목표에 왔나? / At the goal? | 목표 칸 위에 있거나, 미션 목표를 모두 이뤘으면 '예'예요. | sensor · condition · boolean · hexagon | — | 놓이는 곳: expression | `sensor:goal` → `sense()` | L3 · conditionals | 센다 |
| 16 | `function_define` | 함수 만들기 / Make a function | 블록 묶음에 이름을 붙여 둬요. 만들기만 해서는 실행되지 않아요. | function_define · function · none · hat | `function_id`: function_ref, 필수(기본 없음)<br>`label_key`: enum (8개 프리셋), 기본 `preset_a`<br>`label`: text ≤12자, 선택 | 놓이는 곳: top_level<br>슬롯 `body`: 문장 목록(비어도 됨) | `function:define` | L4 · functions | 센다 |
| 17 | `function_call` | 함수 부르기 / Call function | 만들어 둔 함수의 블록을 실행하고, 끝나면 다음 블록으로 돌아와요. | function_call · function · none · stack | `function_id`: function_ref, 필수(기본 없음) | 놓이는 곳: statement | `function:call` | L4 · functions | 센다 |
| 18 | `variable_set` | 변수 정하기 / Set variable | 변수에 새 숫자를 넣어요. | variable · variable · none · stack | `variable_id`: variable_ref, 필수(기본 없음) | 놓이는 곳: statement<br>슬롯 `value`: number 식 1개(필수) | `variable:set` | L4 · variables | 센다 |
| 19 | `variable_change` | 변수 바꾸기 / Change variable | 변수에 숫자를 더해요. 음수를 넣으면 줄어요. | variable · variable · none · stack | `variable_id`: variable_ref, 필수(기본 없음) | 놓이는 곳: statement<br>슬롯 `value`: number 식 1개(필수) | `variable:change` | L4 · variables | 센다 |
| 20 | `value_number` | 숫자 / Number | 숫자 하나예요. | value · math · number · reporter | `value`: int -99~99, 기본 1 | 놓이는 곳: expression | `expression:literal` | L4 · variables | **안 셈** |
| 21 | `value_variable` | 변수 값 / Variable value | 변수에 지금 들어 있는 숫자예요. | value · variable · number · reporter | `variable_id`: variable_ref, 필수(기본 없음) | 놓이는 곳: expression | `expression:variable` | L4 · variables | 센다 |
| 22 | `op_add` | 더하기 / Add | 두 숫자를 더해요. | operator · math · number · reporter | — | 놓이는 곳: expression<br>슬롯 `left`: number 식 1개(필수)<br>슬롯 `right`: number 식 1개(필수) | `expression:add` | L4 · variables | 센다 |
| 23 | `op_subtract` | 빼기 / Subtract | 앞 숫자에서 뒤 숫자를 빼요. | operator · math · number · reporter | — | 놓이는 곳: expression<br>슬롯 `left`: number 식 1개(필수)<br>슬롯 `right`: number 식 1개(필수) | `expression:subtract` | L4 · variables | 센다 |
| 24 | `op_multiply` | 곱하기 / Multiply | 두 숫자를 곱해요. | operator · math · number · reporter | — | 놓이는 곳: expression<br>슬롯 `left`: number 식 1개(필수)<br>슬롯 `right`: number 식 1개(필수) | `expression:multiply` | L4 · variables | 센다 |
| 25 | `compare_less` | 작다(<) / Less than | 앞 숫자가 뒤 숫자보다 작으면 '예'예요. | compare · math · boolean · hexagon | — | 놓이는 곳: expression<br>슬롯 `left`: number 식 1개(필수)<br>슬롯 `right`: number 식 1개(필수) | `expression:less` | L4 · variables, conditionals | 센다 |
| 26 | `compare_equal` | 같다(=) / Equals | 두 숫자가 같으면 '예'예요. | compare · math · boolean · hexagon | — | 놓이는 곳: expression<br>슬롯 `left`: number 식 1개(필수)<br>슬롯 `right`: number 식 1개(필수) | `expression:equal` | L4 · variables, conditionals | 센다 |
| 27 | `compare_greater` | 크다(>) / Greater than | 앞 숫자가 뒤 숫자보다 크면 '예'예요. | compare · math · boolean · hexagon | — | 놓이는 곳: expression<br>슬롯 `left`: number 식 1개(필수)<br>슬롯 `right`: number 식 1개(필수) | `expression:greater` | L4 · variables, conditionals | 센다 |
| 28 | `logic_and` | 그리고 / And | 두 조건이 모두 '예'일 때만 '예'예요. | logic · logic · boolean · hexagon | — | 놓이는 곳: expression<br>슬롯 `left`: boolean 식 1개(필수)<br>슬롯 `right`: boolean 식 1개(필수) | `expression:and` | L5 · conditionals, problem_solving | 센다 |
| 29 | `logic_or` | 또는 / Or | 둘 중 하나라도 '예'면 '예'예요. | logic · logic · boolean · hexagon | — | 놓이는 곳: expression<br>슬롯 `left`: boolean 식 1개(필수)<br>슬롯 `right`: boolean 식 1개(필수) | `expression:or` | L5 · conditionals, problem_solving | 센다 |
| 30 | `logic_not` | 아니다 / Not | '예'를 '아니요'로, '아니요'를 '예'로 바꿔요. | logic · logic · boolean · hexagon | — | 놓이는 곳: expression<br>슬롯 `operand`: boolean 식 1개(필수) | `expression:not` | L5 · conditionals, problem_solving | 센다 |

### 1.4 블록별 설계 결정 (값을 이렇게 정한 이유)

| # | 블록 | 결정 | 이유 · 영향 |
|---|---|---|---|
| BD-1 | `move_forward`·`move_backward` `steps` | 1~9, 기본 1, 식 허용 | 숫자 한 자리라 입력이 쉽다. 16칸 보드에서도 반복과 섞으면 충분. 식 결과가 범위 밖이면 `value_out_of_range`(§5.8) — 메시지가 "칸 수는 1~9야. 지금은 12."처럼 이유를 말한다 |
| BD-2 | `repeat_times` `count` | **0~20**, 기본 2, 식 허용 | 변수로 횟수를 정하는 W4 문제(예: "연료만큼 가기")에서 값이 0이면 **0번 반복**이 자연스러운 의미다(실패가 아님). 리터럴 0은 쓸모가 없으므로 검증 **경고** `repeat_zero_times`(§4). 20 상한: 20×20 중첩도 `max_commands`(300)에 걸려 안전하게 끝난다 |
| BD-3 | `value_number` `value` | −99~99, 기본 1, **블록 수에 안 셈** | 숫자 칸 하나는 리터럴 파라미터(`steps: 2`)와 같은 것 — 리터럴을 세지 않는 DM §5.6과 일관. 편집기가 숫자 슬롯을 `value_number`로 자동 채우므로(§3.6) 변수를 쓰는 해답이 블록 수에서 손해 보지 않는다. 음수는 `variable_change`로 줄이기 위해 필요 |
| BD-4 | `function_define` 이름 | `label_key` = 프리셋 8개(`core.func.preset_a`~`preset_h`, 그림 이름 예: 별·달·구름…), `label` = 자유 문자(≤12자, **v1 편집기는 노출 안 함**) | 8~12세에게 이름 타이핑은 부담이고, 자유 입력은 개인정보(실명) 유입 경로다(D-011). `label`은 DM §5.3에 있으므로 형식만 받아 둔다 → InputParam 타입 `text`가 DM §4.4에 없어 **DMP-1**로 추가 제안 |
| BD-5 | `function_define` `function_id` | 편집기가 `f1`~`f8` 중 빈 번호를 배정(아이에게 안 보임). 정의 블록에서는 "선언", 호출 블록에서는 "참조" | 검증 PV-S03·PV-S05가 선언 유일성·참조 존재를 검사 |
| BD-6 | `variable_set`·`variable_change` 값 | 값은 **슬롯**(`value`, number 식, 필수). 삽입 시 편집기가 `value_number`(set=0, change=1)로 자동 채움 | DM §5.3 고정 형식. 자동 채움 숫자는 안 세므로 "변수 정하기 3" = 1블록 |
| BD-7 | 변수 이름 | 변수는 `program.variables`(DM §5.2 VariableDecl)에 선언. 이름 = 프리셋 키(`core.var.preset_a`…, 스테이지 프리셋 예 `core.var.fuel`) 또는 `label`(v1 편집기는 프리셋만) | BD-4와 같은 이유 |
| BD-8 | 비교 블록의 카테고리 | `math` (출력은 boolean, 모양 `hexagon`) | 원문 §5.2 L4 "간단한 계산"에 들어 있어 숫자 블록과 같은 묶음에서 찾게 한다. 모양(육각형)으로 조건 칸용임을 구분 |
| BD-9 | `logic_*` 개념 태그 | `conditionals` + `problem_solving` | 원문 L5 "복합 조건" = 문제 해결 레벨 |
| BD-10 | `repeat_until` 레벨 L2 | BRIEF 그대로 L2. **단 조건 블록(감지)은 L3**이므로 L2 스테이지에서 쓰려면 ① 스테이지 `starter_program`에 `locked` 조건(예: `sense_goal`)을 미리 넣어 두거나(DM §7.2 — 팔레트 밖 블록은 locked일 때만 허용) ② `repeat_forever`(조건 불필요, 목표 달성 시 종료)를 쓴다 | REQ-PLAY-014(미도입 레벨 블록을 팔레트에 넣지 않음)와 충돌하지 않게 하는 방법. **GAME_DESIGN 결정 사항**(§14 U-CE-03) |
| BD-11 | `interact` 표시 이름 | BRIEF 그대로 "상호작용"(en "Use hand") | 8세에게 어려운 낱말일 수 있다 → "손 쓰기" 등은 UX 문구 검토 대상(§14 U-CE-04). 아이콘(손)이 1차 신호 |
| BD-12 | `wait` | 입력 없음, 1틱 | 개정(D-031 — BP-CE-2 채택): 보드 전역 `tick`과 구름 발판(`timed_platform`)이 생겨 `wait` = "구름이 올 때까지 한 박자 기다리기"로 퍼즐에서 쓸모가 있다(W1 s10 첫 사용, REQ-BLOCK-009·EXEC-906). 의미는 §8.4, 구름 규칙은 §8.6 |
| BD-13 | 전역 `availability` | 30종 모두 `enabled`, `experimental=false` | 실험 블록은 Phase 3 확장 테스트용 픽스처에서만(§2.7) |

### 1.5 블록 이름·설명 문장의 위치

§1.3의 ko/en 이름·설명은 Phase 3에서 Core 카탈로그 `localization/ko/blocks.json`·`localization/en/blocks.json`(`boko.locale`, DM §3.3)의 값이 된다. `help_key`(긴 설명), 입력칸 라벨, 함수·변수 프리셋 이름(`core.func.preset_*`, `core.var.preset_*`)의 문장은 UI_UX_SPEC(문구 톤)·GAME_DESIGN(학습 가이드)이 채운다. 키 누락은 부팅 검사 REG-03과 i18n 검사가 잡는다.

**글자 수 규칙(v0.4.2 — Queen D-057 CR-19, UI_UX_SPEC §1.3 UX-R12)**: ko 블록 이름 ≤ 8자, 한 줄 설명(`desc`) ≤ 30자. §1.3 "설명" 열은 **전문**이고 `help`가 된다(v0.4.11 — 끝맺음은 반말, `desc`와 같던 블록의 `help`는 「더 알아보기」 한 줄 — 아래 "말투 · help"). `desc`는 전문이 30자 이하면 전문, 넘으면 **첫 문장**, 첫 문장도 30자를 넘으면(한 문장짜리 설명) 아래 표의 줄인 문장이다. 전문이 30자를 넘는 블록은 9개 — 첫 문장 5(`jump`·`repeat_until`·`repeat_forever`·`sense_blocked`·`function_define`) + 줄인 문장 4(아래 표).

| block_id | `desc` ko (줄인 문장) |
|---|---|
| `interact` | 발밑이나 앞에 있는 것을 손으로 써. |
| `sense_item` | 발밑에 주울 것이 있으면 '예'야. |
| `sense_goal` | 목표 칸 위거나 목표를 다 이뤘으면 '예'야. |
| `function_call` | 만들어 둔 함수를 실행하고 돌아와. |

**말투 · help(v0.4.11 — Queen D-119 · D-120 Q-F2-2, Core 0.3.1)**: 로캘 `desc` · `help`는 배움 노트 · 팔레트 풍선에서 아이에게 보이는 글이라 **반말**이다(D-035 — 위 줄인 문장 표도 반말). §1.3 "설명" 열(해요체)은 뜻의 정본이고 로캘은 끝맺음만 반말로 바꾼다. `help`는 `desc`와 **다른 문장**이다(같으면 배움 노트에 같은 글이 두 번 보이고 🔊가 두 번 읽음 — BUG-0068): 전문이 30자를 넘는 9개는 전문, 전문이 곧 `desc`이던 21개는 쓰는 까닭 · 요령을 담은 「더 알아보기」 한 줄(예: `repeat_times` 「같은 블록을 여러 번 놓지 않아도 돼. 블록 수가 줄어서 별을 받기 쉬워.」). 시험 `tests/unit/domain/localization/test_kid_text_tone.gd`가 30개 블록 `desc` · `help`의 말투와 help ≠ desc를 본다.

함수 프리셋 이름(BD-4, Queen D-057 Q-7): `core.func.preset_a`~`preset_h` = ko 별·달·구름·무지개·잎·방울·로켓·물고기 / en Star·Moon·Cloud·Rainbow·Leaf·Bell·Rocket·Fish(GAME_DESIGN §8.5 — 그림은 편집기 몫, 카탈로그는 이름 낱말만). 위치 = Core 카탈로그 `localization/{ko,en}/blocks.json`.

### 1.6 `blocks.catalog.json` — Phase 3 `core/data/blocks/blocks.json` 초안

- 위치: `docs/coding-system/blocks.catalog.json` (형식 `boko.blocks`, `schema_version` 1, 블록 30개, 35 KB). Phase 3에서 **그대로 복사**해 `core/data/blocks/blocks.json`으로 쓴다(최상위 `x_source`는 R-4에 따라 로더가 무시).
- 이 파일과 §1.3 표는 **같은 생성기**(`docs/coding-system/prototype/gen_catalog.py`)에서 나왔고, 검사기(`prototype/check_catalog.py`)가 DM §4 규칙 + BRIEF §4 ID·레벨 대조(REG-01~REG-16)를 통과했다 — **Phase 0 시제품 실측**: `CATALOG_CHECK blocks=30 issues=0`.
- **Phase 0 시제품 실측**: Godot 4.7.2 `JSON.parse()`로 이 파일을 읽으면 오류 없음, 블록 30개, 정수 필드에 소수 없음(`schema_version`은 DM F-1대로 `1.0` float로 읽힘 → 로더가 `int()` 변환). 스크립트: `docs/coding-system/prototype/parse_catalog.gd`(외부 시간 제한 30 s로 실행).
- 이 파일이 DM에 없는 것을 쓰는 곳 하나: `function_define.inputs[label]`의 `"type": "text", "max_length": 12` (DMP-1). DMP-1이 기각되면 그 입력 항목을 지우고 DM §5.3에서 `label`을 빼는 쪽으로 맞춘다.
- 파일 순서 = 팔레트 안 순서(§2.6).

### 1.7 참고 서비스와 다른 점 (REQ-BRAND-017 — 코딩 엔진 몫)

원문 §2.3은 Apple Swift Playgrounds의 블록형 코딩 **학습 방식**에서 아이디어를 얻되 UI·콘텐츠를 복제하지 말라고 한다. 화면·블록 그림 쪽 차이는 UI_UX_SPEC §4.9가 정하고, 이 절은 **엔진이 정하는 것**(블록 목록·실행 의미·피드백 규칙)이 BoKo 고유임을 적는다. 비교 대상의 세부 동작은 이 문서에서 단정하지 않고(기억에 의존하지 않기 위해), 구현 리뷰 때 UI_UX_SPEC UX-H12 점검과 함께 실제 화면·명령 목록과 나란히 대조한다.

| 항목 | BoKo 고유 설계(이 문서) | 하지 않는 것 |
|---|---|---|
| 명령·블록 목록 | BRIEF §4의 30종(ID·이름·입력 범위·레벨 — §1.3)과 Core 처리기 표(§2.4). 이름은 아이 말("앞으로 가기", "앞이 막혔나?") | 참고 서비스의 명령 이름·함수 이름·문법을 그대로 옮기기, 텍스트 코드 입력 |
| 실행 모델 | 명시적 스택 VM + "보이는 단계" Step(§5·§6.5), 단위 명령 = 1틱, 구름 발판 박자 퍼즐(§8.6, D-031) | 참고 서비스의 실행 방식·속도 조절 UI를 흉내 내기 |
| 실패와 피드백 | 경고(계속)와 종료 실패의 구분(D-032), 무한 반복 조기 감지(§5.9), 칸·블록·말풍선을 동시에 보이는 원인 설명(§10), 정답 비공개 + 단계 힌트 | 콘솔식 오류 문장, 정답 보여 주기 |
| 보드 규칙 | Core 메커닉 18종(DM §6.4 — 컨베이어·연료·구름 발판·NPC 배달 등)의 의미(§8) | 참고 서비스의 퍼즐 장치·레벨 구성을 그대로 재현 |
| 점검 | 구현 리뷰(Phase 3·4) 때 리뷰어가 블록 목록·피드백 문장·스테이지를 참고 서비스와 나란히 비교해 같은 구성이 없음을 기록(UI_UX_SPEC UX-H12, REQ-BRAND-016) | — |

> **어린이 관점 확인**: 블록 이름은 "~하기", 감지는 "~했나?" 질문형이라 소리 내어 읽으면 뜻이 된다. 숫자는 한두 자리, 함수·변수 이름은 그림 프리셋에서 고르므로 타자를 몰라도 된다. 모양이 맞지 않는 칸에는 아예 끼워지지 않는다.

## 2. BlockRegistry — 등록 · 조회 · 연결 질의 · 팔레트 · 확장

관련 REQ: BLOCK-027~038·041·901, EXEC-007 / 형식: DM §4, 위치: AR §3.2 (`core/domain/coding/block_registry.gd`, domain, RC)

### 2.1 책임과 수명

- 부팅 때 `CoreDataLoader`(infrastructure)가 `core/data/blocks/blocks.json`을 읽어 `BlockDefinition.from_dict()`(DM §14)로 바꾸고 `BlockRegistry.register_catalog()`에 넘긴다. 모두 통과하면 `freeze()` — 이후 등록은 거부된다(실행 중 블록 목록이 바뀌지 않음).
- 레지스트리는 `AppServices.blocks`에 하나 있고(AR §4.2), 편집기·검증기·인터프리터·모듈 검증기·학습 가이드가 **같은 인스턴스**를 읽는다 → "에디터와 검증기가 같은 데이터를 쓴다"(REQ-BLOCK-033).
- **모듈은 블록을 추가할 수 없다**(D-008: 규칙은 Core 소유). 모듈은 스테이지 `palette`에서 ID로 고르기만 한다.
- 레지스트리는 프로그램 상태를 모른다(무상태 질의). 프로그램에 따라 달라지는 제약(깊이·개수·잠금·재귀)은 편집기 모델(§3.4)과 검증기(§4)가 본다.

### 2.2 공개 API (GDScript 4.7 정적 타입)

```gdscript
# core/domain/coding/block_registry.gd
class_name BlockRegistry
extends RefCounted

const CATEGORY_ORDER: Array[StringName] = [&"motion", &"action", &"loop", &"condition",
		&"function", &"variable", &"math", &"logic"]

func _init(core_version: SemVer) -> void: ...
## 정의 1개 등록. REG-01~REG-14 위반 → Result.failure(code=&"block_def_invalid", args={block_id, rule}),
## 중복 → &"block_duplicate", freeze 뒤 → &"registry_frozen".
func register(def: BlockDefinition) -> Result: ...
## blocks.json 전체(Dictionary). 하나라도 실패하면 아무것도 등록하지 않는다(전부 아니면 전무).
func register_catalog(catalog: Dictionary) -> Result: ...
func freeze() -> void: ...
func is_frozen() -> bool: ...

func has_block(block_id: StringName) -> bool: ...
func get_block(block_id: StringName) -> BlockDefinition: ...          # 없으면 null
func get_all() -> Array[BlockDefinition]: ...                          # 카탈로그(파일) 순서
func get_by_category(category: StringName) -> Array[BlockDefinition]: ...
func get_up_to_level(level: int) -> Array[BlockDefinition]: ...       # 학습 가이드·디버그 샌드박스
func counts_as_block(block_id: StringName) -> bool: ...
func handler_of(block_id: StringName) -> StringName: ...               # §2.4 처리기 키, 예: &"command.move"

## 연결 질의 — 편집기(드롭 대상 계산)와 검증기(wrong_context/type_mismatch/bad_slot)가 함께 쓴다.
## parent_block_id = &"" 이면 루트 목록(slot = &"main" | &"functions").
func can_place(block_id: StringName, parent_block_id: StringName, slot: StringName) -> PlacementCheck: ...
func can_place_in_input(block_id: StringName, parent_block_id: StringName, input_name: StringName) -> PlacementCheck: ...

## 스테이지 팔레트 → 화면에 보일 항목(§2.6)
func build_palette(palette: PaletteSpec, program: ProgramModel, flags: PaletteFlags) -> Array[PaletteItem]: ...

## v0.4.5(Queen D-058 CR-A2 — P3-A N-A-13, 더하기만): 등록 검사·정의 조회 보조(정적 — 검증기·편집 모델이 같은 판정을 쓴다)
static func check_definition(def: BlockDefinition, core_version: SemVer) -> Result: ...   # REG-01~REG-14 한 정의(register가 부른다)
static func find_slot(def: BlockDefinition, slot: StringName) -> BlockDefinition.BlockSlotDef: ...          # 없으면 null
static func find_input(def: BlockDefinition, input_name: StringName) -> BlockDefinition.BlockInputParam: ... # 없으면 null
```

```gdscript
# core/domain/coding/placement_check.gd — 값 객체
class_name PlacementCheck
extends RefCounted
var ok: bool
var code: StringName        # &"" | &"wrong_context" | &"type_mismatch" | &"bad_slot" (§4 코드와 같음)
var message_key: String     # core.validate.<code>

# core/domain/coding/palette_item.gd — 값 객체
class_name PaletteItem
extends RefCounted
var block_id: StringName
var category: StringName
var preset_params: Dictionary   # 예: function_call → {"function_id": "f1"}
var enabled: bool               # false면 회색 + 이유
var disabled_reason_key: String # core.editor.palette.<reason>
var remaining: int              # block_limits 남은 개수, -1 = 제한 없음
var is_dynamic: bool            # 프로그램 내용에 따라 생긴 항목(함수 부르기 등)

# core/domain/coding/palette_flags.gd
class_name PaletteFlags
extends RefCounted
var debug_build: bool = false   # true면 experimental 블록도 허용
```

> 슬롯 이름(`value`, `body` …)이 여러 블록에 겹치므로 **부모 블록 ID를 인수에 더했다**(AMP-1 — ARCHITECTURE v0.3 §3.2에 반영됨).

### 2.3 등록 검증 규칙 REG-01 ~ REG-16

| ID | 규칙 | 검사 주체 | 위반 시 |
|---|---|---|---|
| REG-01 | `block_id`가 CoreId 형식(DM §1.3) | BlockRegistry | 등록 거부 |
| REG-02 | `block_id` 유일 | BlockRegistry | 거부 (REQ-BLOCK-027) |
| REG-03 | `name_key`·`description_key`·`help_key`·`label_key`가 LocKey 형식, **ko·en 카탈로그에 존재** | 형식: BlockRegistry / 존재: 부팅 후 `LocalizationManager` 검사 + CI `i18n_check` | 형식 위반 거부 / 키 누락은 CI 실패(REQ-BLOCK-028·029) |
| REG-04 | `icon`이 `res://`이고 `ResourceLoader.exists()` | 조립 루트 `CompositionRoot.missing_block_icons`(등록 바로 뒤 — domain은 파일을 모름. v0.4.13 — P8-K: 그전에는 CoreDataLoader라고 적혀 있었으나 구현이 없었다) | 부팅 오류(REQ-BLOCK-030) — 어느 블록인지 기록 |
| REG-05 | `block_type`·`category`가 DM §4.3 열거 안 | BlockRegistry | 거부(REQ-BLOCK-031) |
| REG-06 | `output`이 유형 표(DM §4.3)와 일치 | BlockRegistry | 거부 |
| REG-07 | `placement.contexts`: output=none → statement(정의 블록만 top_level), 그 밖 → expression | BlockRegistry | 거부 |
| REG-08 | `execution.kind`+`op/command/sensor`가 **처리기 표(§2.4)**에 있음. `repeat_input`은 `int` 입력 이름 | BlockRegistry (`BlockHandlers.KNOWN`) | 거부(REQ-BLOCK-034) |
| REG-09 | 입력: 이름 유일, 타입 열거 안, int·bool·enum은 `default` 필수, `min ≤ default ≤ max`, 범위가 정수 범위(±9999) 안, enum `values` 비어 있지 않음, `accepts_expression`이면 `expression_type` | BlockRegistry | 거부(REQ-BLOCK-032) |
| REG-10 | 슬롯: 이름이 DM §4.4 열거 안·유일, expression이면 `expects` 필수 | BlockRegistry | 거부 |
| REG-11 | `accepts_block_types`가 슬롯 종류와 맞음(statements ← output none 유형(정의 제외), expression ← 출력 = `expects`) | BlockRegistry | 거부(REQ-BLOCK-033) |
| REG-12 | `level` 1~5, `concepts` ⊆ DM §8.5 | BlockRegistry | 거부(REQ-BLOCK-035) |
| REG-13 | `ui.shape` 열거 안 | BlockRegistry | **경고**(UI 힌트일 뿐 — 기본 모양으로) |
| REG-14 | `since_core`가 SemVer이고 ≤ 현재 Core | BlockRegistry | 거부 |
| REG-15 | 등록된 ID 집합 = BRIEF §4 + 승인된 추가분 | CI 테스트(`test_catalog_matches_brief`) | CI 실패(REQ-BLOCK-901) |
| REG-16 | 블록 `level` = BRIEF §4의 레벨 | CI 테스트 | CI 실패 |

Core 데이터 오류는 **개발 버그**다(DM §2.3: Core 부팅 실패). 실제 `blocks.json`을 읽는 테스트(REG 테스트, §13.1)가 CI에서 매번 돌아 릴리스에 들어갈 수 없게 한다. 디버그 빌드에서 부팅 실패 시 개발용 오류 화면 + 로그.

### 2.4 Core 처리기 표 (DM §4.3 `execution` 검증 기준 — `core/domain/coding/block_handlers.gd`의 `KNOWN`)

| `kind` | 값 | 처리기 키 | VM이 하는 일(§5.5) | StepResult.kind | 이 처리기가 낼 수 있는 실패 |
|---|---|---|---|---|---|
| `command` | `move` (args.direction: forward/backward) | `command.move` | `repeat_input` 값을 정수 범위·입력 범위로 확인 → 단위 명령 `move` 1개 발행, 나머지 단위는 UNITS 프레임으로 | `command` | `value_out_of_range`, `command_limit` |
| `command` | `turn` (args.turn: left/right) | `command.turn` | 단위 명령 1개 | `command` | `command_limit` |
| `command` | `jump` · `interact` · `wait` | `command.jump` 등 | 단위 명령 1개 | `command` | `command_limit` |
| `control` | `repeat_times` | `control.repeat_times` | 횟수 평가(1회) → LOOP_TIMES 프레임. 머리 방문마다 1단계 | `advanced` | `value_out_of_range` |
| `control` | `repeat_until` | `control.repeat_until` | LOOP_UNTIL 프레임. 머리 방문마다 조건 평가 후 1단계 | `advanced` | `endless_loop` |
| `control` | `repeat_forever` | `control.repeat_forever` | LOOP_FOREVER 프레임. 머리 방문마다 1단계 | `advanced` | `endless_loop` |
| `control` | `if` · `if_else` | `control.if` | 조건 값으로 `then`/`else` 목록을 쌓음 | `advanced` | — |
| `sensor` | `blocked` · `item` · `goal` | `sensor.*` | `ProgramWorldPort.sense()` → 값 스택에 bool | `advanced` (+`sense`) | — |
| `function` | `define` | `function.define` | **실행되지 않음**(호출로만 몸체 진입). main·몸체에서 만나면 `internal_error` | — | `internal_error` |
| `function` | `call` | `function.call` | 깊이 검사 → CALL 표식 + 몸체 LIST | `advanced` | `call_depth_limit`, `internal_error`(정의 없음) |
| `variable` | `set` · `change` | `variable.*` | 값 → 정수 범위 검사 → 저장 | `advanced` | `value_out_of_range` |
| `expression` | `literal` · `variable` · `add` · `subtract` · `multiply` · `less` · `equal` · `greater` · `and` · `or` · `not` | `expression.*` | 값 계산 → 값 스택 | `advanced` | `value_out_of_range`(산술) |

### 2.5 연결 질의 규칙 (`can_place`) — REQ-BLOCK-003·033

자식 블록 C를 부모 P의 슬롯 S(또는 입력 I)에 놓을 수 있는 조건(모두 참):

| # | 조건 | 거짓이면 `code` |
|---|---|---|
| CP-1 | S가 P의 `slots`에 있다(루트: `main`·`functions`) / I가 P의 `inputs`에 있고 `accepts_expression` | `bad_slot` |
| CP-2 | 문맥: S가 statements → C.placement ∋ `statement` / S가 expression 또는 I → ∋ `expression` / 루트 `functions` → ∋ `top_level` / 루트 `main` → ∋ `statement` | `wrong_context` |
| CP-3 | C.block_type ∈ S.accepts_block_types (I는 number ← value·operator, boolean ← sensor·compare·logic) | `wrong_context` |
| CP-4 | expression이면 C.output = S.expects (I는 = `expression_type`) | `type_mismatch` |

예: `sense_goal` → `repeat_until.condition` ✔ / `value_number` → `if.condition` ✘ `type_mismatch` / `function_define` → `repeat_times.body` ✘ `wrong_context` / `op_add` → `move_forward` 입력 `steps` ✔.

**판정 순서**(v0.4.5 — Queen D-065 Q12 승인, P3-A N-A-01): CP-1 → CP-2 → (식 자리·입력이면) **CP-4 → CP-3** / (문장 슬롯이면) CP-3. 식 자리에서 출력 타입을 먼저 본다 — 위 예 `value_number` → `if.condition`이 `type_mismatch`("여기에는 예·아니요 블록(◇)이 들어가")가 되는 순서이고 REG-T11 기대와 같다(CP-3 먼저면 `wrong_context`로 덜 구체적인 문구).

### 2.6 팔레트 필터 (스테이지별 "사용 가능 여부", REQ-BLOCK-036·041)

**블록이 그 스테이지 팔레트에 나올 조건** = `availability.enabled` ∧ (`experimental` = false ∨ 디버그 빌드) ∧ `block_id` ∈ `palette.blocks`(DM §7.6). 레벨·진행에 따른 허용은 스테이지 데이터가 정한다(스테이지가 자기 레벨까지의 블록만 넣는다 — 모듈 검증 §2.8). `starter_program`의 `locked` 노드는 팔레트 밖 블록이어도 **화면에 보이지만 팔레트에서 새로 꺼낼 수는 없다**.

`build_palette()` 알고리즘:
1. `palette.blocks`의 각 ID를 레지스트리에서 찾는다(없거나 disabled면 건너뛰고 로그 — 모듈 검증이 먼저 막으므로 정상 흐름에서는 일어나지 않음).
2. `CATEGORY_ORDER` 순으로 묶고, 카테고리 안은 **카탈로그 순서**(스테이지 목록 순서 아님) — 모든 스테이지에서 같은 블록이 같은 자리에.
3. 동적 항목:
   - `function_call` → 프로그램에 정의된 함수마다 1개(`function_id` 오름차순, `preset_params={"function_id": "fN"}`). 정의가 하나도 없으면 비활성 항목 1개(이유 `need_function` "먼저 함수를 만들어 봐").
   - `variable_set`·`variable_change`·`value_variable` → 항목 1개씩, `preset_params.variable_id` = 첫 번째 선언 변수(블록 위 드롭다운으로 바꿈 = `SetParam`). 변수가 없으면 비활성(`need_variable`).
   - `function_define` → **항목 1개**(v0.4.5 — Queen D-065 Q12 승인, P3-A N-A-02: v0.4.4까지는 "항목 대신 편집기 버튼"). 편집기의 "함수 만들기" 버튼은 이 항목의 `enabled`를 그대로 쓴다 — 정의 수 = `max_functions`이면 비활성(`function_limit`). 버튼 상태를 편집기가 따로 계산하지 않게 한 곳(레지스트리)에서 정한다. 누르면 §3.2 `define_function`.
   - 변수 선언은 편집기 버튼 "변수 만들기"(`DeclareVariable`). 개수 = `max_variables`이면 비활성(`variable_limit`).
4. 개수 상태: `block_limits[id]`가 있으면 `remaining = 한도 − 프로그램 안 개수`, 0이면 비활성(`block_limit`). `max_blocks`가 있고 `blocks_used = max_blocks`이면 **세는 블록 전부** 비활성(`max_blocks`) — `value_number`처럼 안 세는 블록은 계속 가능.
5. 결과는 **매 편집 뒤 다시 계산**한다(값 객체 배열, 30개 이하라 비용 무시 가능).

| `disabled_reason_key` (`core.editor.palette.*`) | ko 예시 |
|---|---|
| `block_limit` | 이 블록은 다 썼어 |
| `max_blocks` | 블록을 더 놓을 수 없어. 줄여 볼까? |
| `need_function` | 먼저 '함수 만들기'를 해 봐 |
| `need_variable` | 먼저 '변수 만들기'를 해 봐 |
| `function_limit` / `variable_limit` | 함수(변수)를 더 만들 수 없어 |
| `locked_tutorial` | 지금은 이 블록만 쓸 수 있어 |

(ko 예시는 D-035 톤 — 아이에게 하는 말은 반말. 최종 문장은 UI_UX_SPEC. **v0.4.5**(Queen D-065 Q13 승인, P3-E N-E08): 팔레트 이유·드롭 거절 문장에는 **자리표시자가 없다** — `PaletteItem`·`DropTarget`에 한도 값 인수가 없으므로 v0.4.4의 `{max}` 예를 UI_UX_SPEC §5.4 꼴로 바꿨다. 남은 개수는 팔레트 타일 배지 "×2"(`remaining`)가 보인다. `{max}`·`{min}`은 검증 문장(§4.2 — `ValidationIssue.message_args`가 싣는다)에만 쓴다.)

레벨 조회: 학습 가이드의 "배운 블록"은 레지스트리가 아니라 **완료한 스테이지들의 팔레트 합집합**으로 계산한다(GAME_DESIGN·UI_UX_SPEC). `get_up_to_level()`은 디버그 샌드박스·학습 가이드 미리 보기용.

### 2.7 확장 — 새 블록 추가 절차 (원문 §5.2 "Registry 기반", REQ-BLOCK-037)

**A. 기존 처리기로 표현되는 블록 = Core 데이터 추가만**(코드 수정 0줄):
1. `core/data/blocks/blocks.json`에 정의 1개 추가(§2.3 규칙, 기존 `execution.kind`/`op` 사용).
2. `localization/{ko,en}/blocks.json`에 `name`·`desc`(·`help`·입력 라벨) 키 추가.
3. `assets/ui/icons/blocks/<block_id>.svg` 추가.
4. BRIEF §4 목록 변경(브리프 변경 제안 → Queen 승인) + REG-15 허용 목록 갱신.
5. 테스트: 카탈로그 테스트, 팔레트 테스트, 그 블록 하나짜리 프로그램 실행 테스트.

예 — **확장 시험용 블록 `turn_around`**(뒤로 돌기, Phase 3 테스트 픽스처 `tests/fixtures/blocks/blocks_plus_turn_around.json`에만 넣는다):
```json
{ "block_id": "turn_around", "name_key": "core.block.turn_around.name", "description_key": "core.block.turn_around.desc",
  "icon": "res://assets/ui/icons/blocks/turn_right.svg", "block_type": "command", "category": "motion", "output": "none",
  "inputs": [ { "name": "times", "type": "int", "default": 2, "min": 2, "max": 2 } ], "slots": [],
  "placement": { "contexts": ["statement"] },
  "execution": { "kind": "command", "command": "turn", "args": { "turn": "right" }, "repeat_input": "times" },
  "level": 1, "concepts": ["sequencing"],
  "availability": { "enabled": true, "since_core": "0.1.0", "experimental": true }, "counts_as_block": true,
  "ui": { "shape": "stack" } }
```
이 픽스처로 레지스트리를 만들면 편집기 팔레트(디버그 플래그)에 나타나고, 검증·실행되어 `turn` 단위 명령 2개를 낸다 → REQ-BLOCK-037 통합 테스트(REG-T10).

**B. 새 처리기가 필요한 블록**(예: 상자 밀기 `push`): Core 코드 변경 = `BlockHandlers.KNOWN` + VM 처리기 + `Command.command` 열거(DM §10.1) + BoardSimulation 규칙 + 표현 애니메이션 → **Core 버전 MINOR** 올림 + DM 변경(A2) + 메커닉 추가(A2). 모듈 쪽은 그 블록을 쓰는 스테이지의 `minimum_core_version`을 올린다.

### 2.8 모듈 검증기와의 계약 (B2 MODULE_SYSTEM이 호출)

스테이지 검증 중 블록 관련 항목은 **이 엔진의 domain 클래스를 그대로 호출**한다(구현 하나 — 규칙이 두 군데로 갈라지지 않게).

| 검사 | 쓰는 것 |
|---|---|
| `palette.blocks` ⊆ 등록·enabled, 중복 없음 | `BlockRegistry.has_block/get_block` |
| `block_limits` 키 ⊆ `palette.blocks` | 단순 비교 |
| 팔레트 블록의 최고 `level` ≤ 스테이지 `learning.level` (REQ-PLAY-014). `locked` 시작 블록은 제외 | `BlockDefinition.level` |
| `max_functions > 0` ⇒ `function_define`·`function_call`이 팔레트에 / `max_variables > 0` ⇒ 변수 블록이 팔레트에 / `preset_variables` 수 ≤ `max_variables` | 단순 비교(불일치는 **경고**) |
| `starter_program`·`reference_solutions[].program`이 그 스테이지 문맥에서 **오류 없이** 검증됨 | `ProgramValidator.validate(program, ValidationContext.for_stage(stage))` (§4) |
| `expect`와 실제 실행 결과 대조(D-021) | `HeadlessRunner.run(stage, program, limits) -> RunReport`(**application** `core/application/coding/headless_runner.gd`, AR v0.3 §3.2 — §6.12) — TEST_PLAN |
| 구름 발판 배치·파라미터(D-031) | 범위·`allowed_tiles`·`state` 금지·시작 칸은 틱 0에 `solid`(DM §6.2 CycleSpec, §6.3 TP-6 — 검사는 MODULE_SYSTEM). 시간에 따른 실제 통과 여부는 기준 해답 실행(위 줄)이 확인 |
| 시작 상태에서 이미 목표가 모두 충족된 스테이지 → 오류 `STAGE_GOALS_PRESATISFIED`(제안) | `BoardSimulation.evaluate_goals()` |
| `coin`(자동 수집)이 액터 시작 칸에 있음 → 오류 제안(들어간 적이 없어 수집되지 않음, §8.6) | 배치 비교 |

> **어린이 관점 확인**: 팔레트는 언제나 같은 순서·같은 자리라 "앞으로 가기는 맨 위" 같은 기억이 다음 스테이지에서도 통한다. 쓸 수 없는 블록은 사라지지 않고 회색 + 짧은 이유가 붙어 "왜 안 되지?"를 바로 안다.

## 3. BlockEditor 논리 모델 — 편집 연산 (시각 디자인은 UI_UX_SPEC)

관련 REQ: BLOCK-002·003·040·041, EXEC-001·007·018·902, PROC-131 / 데이터: DM §5(AST) / 위치: 모델 = `core/domain/coding/program_model.gd`(domain), 화면 = `presentation/editor/*`(AR §3.2)

### 3.1 경계 — 블록 UI가 바뀌어도 엔진은 그대로 (원문 §4.1-B)

| BlockEditor(화면)가 쓰는 것 | 쓰지 않는 것 |
|---|---|
| `ProgramModel` 편집 API(§3.9) · `BlockRegistry` 질의(§2.2) · `ExecutionController` API·신호(§6.10) · `ExecutionDebugger` 읽기 API(§9.6) | `ProgramInterpreter` · `CommandDispatcher` · `BoardSimulation` · `ProgramWorldPort` (계층 검사 규칙 AMP-9 — ARCHITECTURE v0.3 §2.4 **R-14**로 반영됨: `presentation/editor/**`에서 이 네 이름이 나오면 위반, TEST_PLAN LC-T16) · **세션을 거친 월드 포트**(v0.4.5 — R-α ③·Queen D-065 C6-7: 편집기·HUD는 `StageSession.get_world()`를 부르지 않는다 — 이름 없이 우회해도 같은 위반. 목표 진행·박자는 §9.6 `get_goal_status()`·`StepInfo`·세션 `cloud_params()`) |

- AST에는 **화면 좌표가 없다**. 블록 배치는 편집기가 AST 구조에서 매번 계산한다(세로 쌓기·들여쓰기 등). 그래서 블록 모양·배치·애니메이션을 바꿔도 AST·검증·VM·저장 형식은 바뀌지 않는다.
- 편집기만 쓰는 정보는 `node.ui`(예: `collapsed`)와 `program.meta`에만 둔다. 엔진은 무시한다(DM §5.2·§5.3).
- 드래그·탭·키보드 등 **입력 방식은 모두 같은 편집 연산**(§3.2)으로 바뀐다. 연산의 유효성 판정은 domain(`ProgramModel` + `BlockRegistry`)에 있으므로 화면을 갈아 끼워도 규칙은 하나다(REQ-BLOCK-033 "에디터와 검증기가 같은 데이터").
- **블록 UI 독립성 증명(REQ-ARCH-026·025)**: 단위 테스트는 화면 없이 텍스트 빌더 `ProgramBuilder`(§13.0 — "대체 프론트엔드")와 `EditOp`만으로 ProgramModel을 만들어 §13의 엔진 테스트 전부를 돌린다. 편집기(presentation)를 바꾸는 변경에서 `core/domain/coding/**`·`core/application/coding/**` 파일 diff가 0이어야 한다(Phase 3 리뷰 항목). 코딩 도메인은 UI·3D 노드 타입을 참조하지 않는다(AR §2.4 계층 검사).

### 3.2 편집 연산 (명령 패턴 — ADR-0014)

모든 변경은 `EditOp`(RefCounted 값 객체)로 표현하고 `ProgramModel.apply(op) -> Result`로만 적용한다. `apply`는 ① 사전 조건 확인(§3.4) ② 적용 ③ **역연산**을 되돌리기(undo) 스택에 넣기 ④ `changed(change)` 신호를 한 번에 한다.

**SlotAddress** — 블록이 들어갈 자리: `{parent_id: String ("" = 루트), slot: StringName, index: int}`. `slot` ∈ 루트 `main`·`functions` / 문장 슬롯 `body`·`then`·`else` / 식 슬롯 `condition`·`value`·`left`·`right`·`operand` / 입력 식 `input:<name>`(예: `input:steps`). 문장 목록은 `index`(0…n, 그 사이 틈), 식 자리는 `index = -1`.

| ID | 연산 | 인수 | 효과 | 역연산 | 블록 수 변화 |
|---|---|---|---|---|---|
| ED-INS | `InsertNode` | `template`(block_id + params + 자동 채움 자식, §3.6), `at` | 새 노드(들)에 `"n"+next_node_seq`를 앞순서로 발급하고 `next_node_seq` 증가. 식 자리가 차 있으면 **바꿔 끼우기**(옛 식은 지움) | `RemoveNode(새 루트)` (+바꿔 끼웠으면 옛 식 복원) | +세는 블록 수 |
| ED-MOV | `MoveNode` | `node_id`, `to` | 부분 트리를 그대로 옮김(**node_id 유지**). 같은 목록 안 이동은 index 보정 | `MoveNode(옛 자리)` | 0 |
| ED-DEL | `RemoveNode` | `node_id` | 부분 트리 삭제(자식 포함) | 같은 node_id들로 옛 자리에 다시 넣기 | −세는 블록 수 |
| ED-SET | `SetParam` | `node_id`, `name`, `value`(리터럴·ref·enum) | 입력값 변경. 같은 상호작용 안의 연속 변경은 `merge_key`로 한 항목에 합침(슬라이더) | `SetParam(옛 값)` | 0 |
| ED-WRAP | `Wrap` | 한 목록 안 **연속** 문장들 `node_ids`, `wrapper_block_id` | 첫 문장 자리에 감싸는 블록(`repeat_*`·`if`·`if_else`)을 만들고 문장들을 그 첫 문장 슬롯(`body`/`then`)으로 옮김 | `Unwrap(새 감싸개)` | +1 |
| ED-UNWRAP | `Unwrap` | 감싸는 블록 `node_id` | 감싸개를 없애고 안쪽 문장을 그 자리에 펼침(`if_else`는 then 다음 else 순). 조건·횟수 식은 지움 | 원래대로 감싸기(같은 ID) | −(감싸개 + 지운 식) |
| ED-DUP | `Duplicate`(생성자 `EditOp.duplicate_node` — v0.4.5, 종류 값 `&"duplicate"` 그대로) | 문장 `node_id` | 부분 트리를 **새 ID**로 복사해 바로 뒤에 넣음 | `RemoveNode(복사본)` | +복사본 |
| ED-FN | `DefineFunction` / 함수 삭제 | `label_key` / `node_id` | `functions`에 `function_define` 추가, `function_id` = 쓰지 않은 가장 작은 `fN`(N ≤ 8). 삭제는 그 함수를 부르는 블록이 없을 때만(있으면 `function_in_use` + 그 블록들 강조) | 반대 | ±1 |
| ED-VAR | `DeclareVariable` / `RemoveVariable` / `SetVariableLabel` / `SetVariableInitial` | 이름 프리셋·초기값 / `variable_id` | `variables`에 추가(`vN` = 쓰지 않은 가장 작은 번호). 삭제는 참조가 없을 때만(`variable_in_use`). 스테이지 프리셋 변수(DM §7.6 `preset_variables`)는 삭제·이름 변경 불가(`locked`) | 반대 | 0 (변수 선언은 블록이 아님) |
| ED-BATCH | `Composite` | 연산 목록 | 전부 적용하거나 하나도 안 함. 되돌리기 1칸. 하위 연산은 앞에서부터 차례로(앞 연산의 결과 위에서) 판정·적용하고, 하나라도 실패하면 이미 적용한 것을 되돌리고 그 실패를 돌려준다. 바뀐 것이 없으면(빈 목록) 되돌리기 기록 없음 | 역순 역연산 | 합 |

규칙:
- **ED-R1 node_id는 다시 쓰지 않는다**: `next_node_seq`는 줄지 않는다(되돌리기로 삽입을 취소해도). 삭제를 되돌리면 **같은 ID**가 돌아온다 → 실행 강조·실패 표시·힌트가 편집 뒤에도 같은 블록을 가리킨다(REQ-EXEC-902, DM §5.2).
- **ED-R2 떠 있는 블록 없음**: AST에는 `main`·`functions` 밖의 블록이 존재하지 않는다(DM §5.2). 놓을 수 없는 곳에 놓으면 연산이 만들어지지 않고 블록이 제자리로 돌아간다(삭제는 휴지통·팔레트 영역에 놓거나 삭제 버튼으로만). 아이가 "왜 이 블록은 실행 안 돼?"를 겪지 않는다.
- **ED-R3 잠긴 노드**(`locked`, 튜토리얼 시작 프로그램): 그 노드 자체는 옮기기·지우기·입력 변경·풀기 불가. **그 노드의 슬롯 안은 편집 가능**(예: 잠긴 `될 때까지 반복(목표에 왔나?)`(`repeat_until(sense_goal)`)의 몸체를 아이가 채움 — BD-10).
- **ED-R4 「모두 지우기」**(v0.4.5 — Queen D-065 C6-2, REQ-UI-811 Should P3 — 화면 = UI_UX_SPEC §5.7 머리줄 ⋯ → 확인 대화 상자): **새 연산 종류를 만들지 않는다**(EditOp 14종 그대로). 화면이 고정 블록(시작·끝 — 화면 머리·꼬리 표시, AST 노드 아님) 밖의 **최상위 노드**를 지우는 연산을 모아 `EditOp.composite(ops)` **하나**로 `apply`한다: ① `main`의 문장마다 `remove_node`(목록 순) ② 그다음 `functions`의 정의마다 `remove_function` — 부르는 쪽이 먼저 지워지게 호출 그래프 순(재귀는 검증·편집이 막으므로 순서가 언제나 있다. 초안에 재귀가 남아 순서가 없으면 묶음이 `function_in_use`로 거절되고 아무것도 바뀌지 않는다). **잠긴 노드(ED-R3)는 묶음에 넣지 않는다**(넣으면 묶음 전체가 `locked`로 거절 — 최상위만 지우므로 잠긴 노드 슬롯 안의 블록도 남는다). 변수 선언은 블록이 아니므로 그대로 둔다. 결과: 전부 아니면 전무, **되돌리기 1칸**으로 전부 복원(같은 node_id — ED-R1). 지울 것이 없으면(이미 빔) 연산을 만들지 않는다 — 되돌리기 기록 없음. 실행 중 잠금(§3.5 — `edit_locked`)은 다른 연산과 같다. 엔진 변경 없음 — 묶음이 실제로 되돌리기 1칸인지는 화면 시험(P3-J)이 본다

**EditOp 모양**(v0.4.1 — Queen D-057 CR-1, 위 표 전부가 계약이다 — 줄이지 않는다): 한 클래스 + 종류 값 14가지 + 종류마다 정적 생성자. ED-FN의 함수 삭제 = `remove_function`, ED-VAR 네 연산 = `declare_variable`·`remove_variable`·`set_variable_label`·`set_variable_initial`. **복사 생성자 이름 = `duplicate_node`**(v0.4.5 — Queen D-058 CR-A1: 클래스 이름으로 부른 `EditOp.duplicate(…)`는 `GDScript`(Resource)의 `duplicate(bool)`에 잡혀 파싱 오류 — P3-A 실측. 종류 값은 `&"duplicate"` 그대로).

```gdscript
# core/domain/coding/edit/edit_op.gd
class_name EditOp
extends RefCounted
const KINDS: Array[StringName] = [&"insert_node", &"move_node", &"remove_node", &"set_param", &"wrap", &"unwrap",
		&"duplicate", &"define_function", &"remove_function", &"declare_variable", &"remove_variable",
		&"set_variable_label", &"set_variable_initial", &"composite"]
var kind: StringName
var template: Dictionary          # insert_node — block_id + params + 자동 채움 자식(§3.6)
var at: SlotAddress               # insert_node
var node_id: String               # move_node·remove_node·set_param·unwrap·duplicate·remove_function
var to: SlotAddress               # move_node
var name: StringName              # set_param 입력 이름
var value: Variant                # set_param 값(리터럴·ref·enum)
var merge_key: String             # set_param — 한 상호작용 안 연속 변경을 합치는 열쇠(ED-U2)
var node_ids: PackedStringArray   # wrap — 한 목록 안 연속 문장
var wrapper_block_id: StringName  # wrap
var label_key: String             # define_function·declare_variable·set_variable_label
var variable_id: String           # remove_variable·set_variable_label·set_variable_initial
var initial: int                  # declare_variable·set_variable_initial
var ops: Array[EditOp]            # composite(ED-BATCH)
static func insert_node(template: Dictionary, at: SlotAddress) -> EditOp: ...
static func move_node(node_id: String, to: SlotAddress) -> EditOp: ...
static func remove_node(node_id: String) -> EditOp: ...
static func set_param(node_id: String, name: StringName, value: Variant, merge_key: String = "") -> EditOp: ...
static func wrap(node_ids: PackedStringArray, wrapper_block_id: StringName) -> EditOp: ...
static func unwrap(node_id: String) -> EditOp: ...
static func duplicate_node(node_id: String) -> EditOp: ...     # 종류 &"duplicate"(ED-DUP) — v0.4.5 CR-A1
static func duplicate(node_id: String) -> EditOp: ...          # 옛 이름(v0.4.4까지) — duplicate_node를 부르는 남은 별칭. 클래스 이름으로는 GDScript.duplicate(bool)에 잡혀 부를 수 없다 — 새 코드는 쓰지 않는다
static func define_function(label_key: String) -> EditOp: ...
static func remove_function(node_id: String) -> EditOp: ...
static func declare_variable(label_key: String, initial: int = 0) -> EditOp: ...
static func remove_variable(variable_id: String) -> EditOp: ...
static func set_variable_label(variable_id: String, label_key: String) -> EditOp: ...
static func set_variable_initial(variable_id: String, initial: int) -> EditOp: ...
static func composite(ops: Array[EditOp]) -> EditOp: ...
```


### 3.3 드래그 앤 드롭과 탭으로 추가(방식 A) — 같은 연산 (REQ-BLOCK-002)

| 입력 | 만들어지는 연산 | 자리(SlotAddress) 고르는 법 |
|---|---|---|
| 팔레트 → 프로그램 영역으로 끌어 놓기 | `InsertNode(template, at)` | 손가락·포인터 아래의 **유효한 드롭 대상**(§3.4) 중 가장 가까운 것 |
| 프로그램 안 블록 끌어 옮기기 | `MoveNode(id, to)` | 〃 (자기 자신·자기 안쪽은 대상 아님) |
| 블록을 휴지통·팔레트로 끌기 / 선택 후 삭제 버튼 | `RemoveNode(id)` | — |
| 유효하지 않은 곳에 놓기 | **연산 없음**(취소) + 블록이 돌아가며 짧은 이유(§3.4 표) | — |
| 팔레트 블록 **탭**(선택해서 추가) | `InsertNode(template, at = 커서)` | **삽입 커서**(ED-CUR) |
| (v0.4.8) **숫자 칩을 고른 뒤**(칩 누름 · 키보드 — UI_UX_SPEC 5.2절·5.11절) 팔레트 식 블록 탭 | `InsertNode(template, at = 커서)` — 같은 연산(새 연산 없음) | 커서 = 그 칩 자리: 입력 `input:<이름>`(리터럴을 바꿔 끼움) · 자동 채움 숫자 블록의 칩이면 그 숫자가 놓인 식 칸(바꿔 끼움) — ED-CUR1 |
| 프로그램 블록 탭 | 선택(큰 버튼: 지우기·복사·감싸기·풀기) | — |
| 숫자 칸·드롭다운 바꾸기 | `SetParam` | — |

**삽입 커서 규칙(ED-CUR)** — 탭으로만 프로그램을 만들 수 있게(드래그가 어려운 아이, PRD 페르소나 A):
| ID | 규칙 |
|---|---|
| ED-CUR1 | 처음 커서 = `main` 끝. 프로그램의 틈·빈 칸을 탭하면 커서가 그리로 간다(화면에 깜빡이는 막대·빈 칸 테두리). (v0.4.8) **숫자 칩을 고르면**(`accepts_expression` 입력의 칩 · §3.6 자동 채움 숫자 블록의 칩) 커서 = 그 칩 자리(입력 `input:<이름>` · 그 숫자가 놓인 식 칸) — 식 블록을 탭하면 ED-CUR3대로 그 자리에. **(v0.4.9 — Core 0.2.2, Queen D-103 ③ · R-α RA-03·R-β RB-07) 칩 자리는 그 칩이 "골라진 동안"만 커서다**: 편집기(표현 계층)가 칩을 열기 전 커서를 기억해 두고, 식 블록을 넣지 않고 칩 고르기를 닫으면(Esc · Enter · 프로그램 영역 다른 곳 누름 · 팔레트를 떠남) 커서를 그 자리로 되돌린다. 칩이 골라진 동안 **문장** 블록을 탭하면 먼저 되돌린 뒤 그 자리에 넣는다(0.2.1의 "그 칩 문장 뒤"는 W1에서도 탭 자리를 바꿔 되돌림). 팔레트로 옮겨 가는 것(누름 · 키보드)은 닫기가 아니다 — UI_UX_SPEC 5.2절. 모델(`ProgramModel` 커서 · `tap_target`)은 그대로(입력 경로·편집기 몫) |
| ED-CUR2 | 문장 블록을 넣으면 커서 = 그 블록 **바로 뒤**. 단, 넣은 블록에 비어 있는 **필수 식 칸**이 있으면 커서 = 그 칸(예: `만약` → 조건 칸 ◇), 식 칸이 다 찼고 감싸는 블록이면 커서 = 첫 문장 슬롯 안 |
| ED-CUR3 | 식 블록(감지·숫자·계산)을 탭하면 커서가 가리키는 식 칸에 넣는다. 커서가 식 칸이 아니면 **선택된 블록 → 바로 앞 블록** 순으로 첫 번째 빈 호환 식 칸을 찾고, 없으면 거절("이 블록은 빈칸(◇)에 끼워 줘") |
| ED-CUR4 | 식 칸을 채우면 커서 = 같은 문장의 다음 빈 필수 식 칸 → 없으면 ED-CUR2의 문장 규칙 |
| ED-CUR5 | 커서 자리가 지워지면 커서 = 지운 자리의 틈(같은 목록), 목록이 없어졌으면 `main` 끝 |

### 3.4 연결 가능성 판정 — 어디에 놓을 수 있나 (REQ-BLOCK-003)

`ProgramModel.drop_targets(source: DragSource, registry, palette, limits) -> Array[DropTarget]` — 끄는 동안 유효한 자리만 빛낸다. `DropTarget = {address: SlotAddress, mode: &"insert"|&"replace", ok: bool, reason_code: StringName}`.

| 순서 | 검사 | 실패 코드(아이 문구 키 `core.editor.drop.<code>`) | ko 예시 |
|---|---|---|---|
| DT-1 | 레지스트리 `can_place`(§2.5 CP-1~4) | `wrong_context` / `type_mismatch` | "이 블록은 여기에 둘 수 없어" / "여기에는 예·아니요 블록(◇)이 들어가" |
| DT-2 | 결과 중첩 깊이 ≤ 12(DM §1.5) | `too_deep` | "블록을 너무 깊이 겹쳤어" |
| DT-3 | (넣기) 노드 수 + 새 부분 트리 ≤ 300 | `too_many_nodes` | "블록이 너무 많아" |
| DT-4 | (넣기·복사·감싸기) `block_limits`·`max_blocks`(§3.8) | `block_limit` / `max_blocks` | §2.6 표 |
| DT-5 | (옮기기) 자기 자신·자기 안쪽으로 | `into_itself` | "자기 안에는 넣을 수 없어" |
| DT-6 | `function_call(fX)`가 fX 몸체 안에 들어가거나 간접 고리를 만듦(호출 그래프) | `recursive_call` | "함수 안에서 자기 자신을 부르면 끝나지 않아" |
| DT-7 | 잠긴 노드를 옮김·잠긴 식을 바꿔 끼움 | `locked` | "이 블록은 지금 움직일 수 없어(튜토리얼)" |
| DT-8 | 실행 중(§3.5) | `edit_locked` | "멈추고 고쳐 볼까?" |

```gdscript
# core/domain/coding/edit/drag_source.gd — v0.4.1(Queen D-057 CR-3): 팔레트 블록 또는 프로그램 안 노드
class_name DragSource
extends RefCounted
var block_id: StringName          # 팔레트에서: 넣을 블록
var preset_params: Dictionary     # 팔레트에서: PaletteItem.preset_params
var node_id: String               # 프로그램 안 노드를 끌 때(비면 팔레트에서)
static func from_palette(item: PaletteItem) -> DragSource: ...
static func from_node(node_id: String) -> DragSource: ...

# core/domain/coding/edit/drop_target.gd
class_name DropTarget
extends RefCounted
var address: SlotAddress
var mode: StringName              # &"insert" | &"replace"
var ok: bool
var reason_code: StringName       # DT-1~DT-8 코드, ok면 &""
```

편집기가 미리 막는 것(DT-6 재귀, DT-4 한도)은 검증기(§4)도 다시 검사한다 — 초안 불러오기·스테이지 데이터처럼 편집기를 거치지 않은 프로그램이 있기 때문.

**위 표 밖의 연산 실패 코드**(v0.4.5 — Queen D-065 Q12 승인, P3-A N-A-09 — `apply`·`can_apply`의 `Result.error.code`, 드롭 미리 보기에는 나오지 않음): `not_found`(없는 node_id·variable_id) · `not_contiguous`(ED-WRAP — 한 목록 안 연속이 아님) · `not_wrapper`(ED-UNWRAP 대상이 감싸는 블록이 아님) · `bad_op`(빈 연산·모르는 종류) · `function_limit`·`variable_limit`(ED-FN·ED-VAR 상한) · `bad_param`·`param_out_of_range`(ED-SET 타입·범위) · `function_in_use`·`variable_in_use`(삭제 — `args.node_ids` = 부르는·쓰는 블록, 문서 순). 끌기 중 팔레트의 `function_define`이 상한이면 `DropTarget.reason_code = function_limit`(키 `core.editor.drop.function_limit`).

### 3.5 실행 중 편집 잠금

- `ExecutionController.is_editing_locked()`가 참(RUNNING·STEPPING·WAITING_PRESENTATION·PAUSED·ENDING)인 동안 `ProgramModel.set_read_only(true)` — `apply()`·`undo()`·`redo()`가 `Result.failure(&"edit_locked")`. 화면은 블록을 살짝 흐리게 하고, 끌려고 하면 "멈추고 고쳐 볼까?" 말풍선 + [멈추기] 버튼(= `stop()`).
- 실행은 복사본으로 돌기 때문에(AR §3.2) 잠금이 없어도 VM은 망가지지 않는다. 잠금의 목적은 **아이의 혼란 방지**(보고 있는 블록과 실행 중인 블록이 달라지지 않게).
- 끝난 뒤(SUCCEEDED·FAILED·STOPPED)에는 바로 편집 가능. 보드는 끝 자리(실패 표시 포함)를 유지해 "어디서 틀렸는지" 보면서 고친다. 다음 Run 때 자동으로 처음 자리로(§6.3). 실패 표시가 붙은 블록을 지우거나 바꾸면 그 표시는 사라진다. 옮겨도 같다. 되돌리면 같은 `node_id` · 같은 내용이니 다시 보인다(ED-R1).

### 3.6 자동 채움 (블록 수에 영향 없음 — BD-3)

| 넣는 블록 | 자동으로 함께 만드는 것 |
|---|---|
| `variable_set` | `value` = `value_number(0)` |
| `variable_change` | `value` = `value_number(1)` |
| `op_add`·`op_subtract`·`op_multiply` | `left` = `value_number(1)`, `right` = `value_number(1)` |
| `compare_*` | `left` = `value_number(0)`, `right` = `value_number(0)` |
| `function_call` · 변수 블록 | 팔레트 항목의 `preset_params`(§2.6) |
| 조건 칸(`condition`·`logic_*` 피연산자) | **비워 둔다**(◇ 자리 표시) — 실행하면 `empty_slot`으로 "여기 ◇ 칸에 질문 블록을 넣어 줘"가 나와 조건이 필요하다는 것을 배운다 |
| 명령 블록의 숫자 칸(`steps` 등) | 블록 기본값. 스테이지 `palette.input_limits`(DM §7.6)가 있으면 그 범위로 좁힌 값(기본값이 범위 밖이면 `min`) — §3.8 |

### 3.7 되돌리기 / 다시하기 (undo / redo — UI_UX_SPEC §5.7 표기. 실행 버튼 "다시 실행"(Restart, §6.3)과 다른 것)

| ID | 규칙 |
|---|---|
| ED-U1 | 스택 깊이 100. 새 연산이 들어오면 다시하기(redo) 스택은 비운다 |
| ED-U2 | 한 번의 드래그·탭 = 1항목. 슬라이더처럼 이어지는 `SetParam`은 상호작용 시작~끝을 1항목으로 합친다(`merge_key = node_id + name`) |
| ED-U3 | 되돌려도 node_id는 그대로(ED-R1), `next_node_seq`는 줄지 않는다 |
| ED-U4 | 기록은 스테이지 세션 동안만(저장 안 함). 스테이지를 나가면 비운다. 초안 저장(AR §6.6)은 별개 |
| ED-U5 | 실행 중에는 잠금(§3.5). 실행이 끝난 뒤 되돌리기는 프로그램만 바꾸고 보드에는 영향 없음 |

### 3.8 블록 수 한도와 팔레트 제한 (REQ-BLOCK-041, W2 "제한된 블록으로")

- 편집기는 `blocks_used`(DM §5.6, `counts_as_block`)를 실시간으로 보여 준다("블록 7 / 12"). 계산은 `ProgramModel.count_blocks(registry)` 하나뿐 — 별점(§12)·검증(§4)·편집기가 같은 함수를 쓴다.
- 늘리는 연산(넣기·복사·감싸기)은 적용 **전에** 확인: `max_blocks`·`block_limits` 넘으면 거부(DT-4) + 팔레트 항목 회색(§2.6). 옮기기·입력 변경은 개수를 바꾸지 않으므로 언제나 허용.
- 초안을 불러왔는데 지금 한도를 넘으면(스테이지 데이터가 바뀐 경우 등) **블록을 지우지 않는다**. 카운터가 **주황**(`oops.orange` + "!", D-035·QD-9 — 빨강 쓰지 않음)으로 바뀌고 검증 오류 `max_blocks_exceeded`로 Run이 막히며 "블록이 너무 많아. 몇 개 빼 볼까?"가 나온다(UI_UX_SPEC §5).
- **입력 범위 좁히기 `palette.input_limits`**(DM v0.3 §7.6, GAME_DESIGN DM-GD-10 채택 — W1 s01~s03 튜토리얼): 키 `"<block_id>.<input>"` → `{min, max}`. ① 편집기: 숫자 칩의 선택 범위를 `블록 min~max ∩ input_limits`로 좁히고, `min == max`이면 **숫자 칩을 숨기고 그 값을 고정 표시**한다(`SetParam`이 범위 밖 값을 만들지 않음 — ED-SET 사전 조건). ② 검증기: 리터럴이 좁힌 범위 밖이면 `param_out_of_range`(§4.2, `args.min/max` = 좁힌 값). ③ VM: 식이 꽂힌 입력의 런타임 값도 같은 좁힌 범위로 확인해 벗어나면 `value_out_of_range`(VM-V7). `ValidationContext.for_stage()`와 `ExecutionLimits`처럼 스테이지에서 읽어 넘긴다 — 블록 정의(BlockRegistry)는 바뀌지 않는다.

### 3.9 `ProgramModel` 편집 API (GDScript)

```gdscript
# core/domain/coding/program_model.gd
class_name ProgramModel
extends RefCounted
signal changed(change: ProgramChange)        # 연산 1개마다 1회 (ProgramChange: op 종류, 영향받은 node_id들)

static func from_dict(d: Dictionary) -> Result: ...      # DM §5. 초안 복구(ED-L1) 포함
func to_dict() -> Dictionary: ...
static func empty(preset_variables: Array[VariableDecl] = []) -> ProgramModel: ...
func duplicate_deep() -> ProgramModel: ...                # 실행용 복사본(AR §3.2)

func apply(op: EditOp) -> Result: ...                     # §3.2. 실패 코드 = §3.4 표 / edit_locked
func can_apply(op: EditOp) -> Result: ...                 # 적용 없이 판정만(드롭 미리 보기)
func drop_targets(source: DragSource, registry: BlockRegistry, palette: PaletteSpec, limits: ExecutionLimits) -> Array[DropTarget]: ...
func undo() -> bool: ...
func redo() -> bool: ...
func can_undo() -> bool: ...
func can_redo() -> bool: ...
func set_read_only(locked: bool) -> void: ...

func find_node(node_id: String) -> ProgramNode: ...
func address_of(node_id: String) -> SlotAddress: ...
func count_blocks(registry: BlockRegistry) -> int: ...    # DM §5.6 — 유일한 블록 수 계산
func count_block(block_id: StringName) -> int: ...
func max_depth() -> int: ...
func node_count() -> int: ...
func get_cursor() -> SlotAddress: ...                     # ED-CUR
func set_cursor(at: SlotAddress) -> void: ...

## v0.4.5(Queen D-058 CR-A2 — P3-A N-A-03·04·13, P3 척추 §9.2 — 더하기만, 위 계약 불변)
## 편집 문맥: apply()에는 레지스트리·팔레트가 없어 DT-1·DT-4·ED-SET 타입/범위·§3.6 기본값·ED-CUR 필수 칸·프리셋 변수 잠금을 판정할 재료를
## 여기서 받는다(세션 StageSession.attach_engine이 넣는다). 문맥이 없으면 그 판정만 건너뛴다(구조 규칙은 언제나)
func set_edit_context(registry: BlockRegistry, palette: PaletteSpec = null, limits: ExecutionLimits = null) -> void: ...
static func from_raw(d: Dictionary) -> ProgramModel: ...  # 검사·복구 없이 원본을 쥔다(검증기 bad_format·bad_node_seq·모듈 검증기용)
func is_read_only() -> bool: ...
func clear_history() -> void: ...                          # ED-U4 — 되돌리기·다시하기 기록 비움
func depth_of(node_id: String) -> int: ...                 # 그 노드의 중첩 깊이(DT-2)
func tap_target(block_id: StringName, selected_node_id: String = "") -> SlotAddress: ...   # ED-CUR3 탭 자리, 거절 = null
func get_main() -> Array[ProgramNode]: ...
func get_functions() -> Array[ProgramNode]: ...
func get_variables() -> Array[VariableDecl]: ...
```

```gdscript
# core/domain/coding/program_change.gd — v0.4.1(Queen D-057 CR-2): changed 신호의 값
class_name ProgramChange
extends RefCounted
var op: StringName                # EditOp.kind, 되돌리기·다시하기면 &"undo" / &"redo"
var node_ids: PackedStringArray   # 영향받은 node_id들
```

**초안 불러오기 복구(ED-L1)**: `next_node_seq ≤ 가장 큰 node 번호`이면 `max+1`로 고치고 로그(아이 데이터를 버리지 않는다). 알 수 없는 블록(나중 Core에서 빠진 블록 등)은 노드를 남겨 두고 검증 오류 `unknown_block`으로 표시 — "이 블록은 지금 쓸 수 없어. 빼 볼까?"

> **어린이 관점 확인**: 끌기가 서툴러도 탭만으로 블록을 차례대로 쌓을 수 있고, 잘못 놓으면 블록이 제자리로 돌아올 뿐 사라지지 않는다. 실수는 되돌리기 버튼 한 번으로 고쳐진다. 실행 중에 블록을 건드리면 "멈추고 고쳐 볼까?"가 먼저 나온다.

## 4. ProgramValidator — 실행 전 검사

관련 REQ: EXEC-002·007·016, BLOCK-003·019·021·032·036·041, TEST-002, PROC-132·135 / 최소 계약: DM §5.5(구조 규칙), DM §10.7(ValidationIssue) / 위치 `core/domain/coding/program_validator.gd`(domain)

### 4.1 API와 사용처

```gdscript
class_name ProgramValidator
extends RefCounted
func _init(registry: BlockRegistry) -> void: ...
## 문제 목록(심각도·코드·node_id·slot·block_id·message_key·message_args). 순서는 결정적(§4.4).
func validate(program: ProgramModel, context: ValidationContext) -> Array[ValidationIssue]: ...
static func has_errors(issues: Array[ValidationIssue]) -> bool: ...
## v0.4.5(Queen D-058 CR-A2 — P3-A N-A-13): 입력의 허용 범위 = 블록 min~max ∩ palette.input_limits(§3.8) → [min, max]. 검증기·편집 모델(ED-SET)·편집기 숫자 칩이 같은 함수
static func input_range(block_id: StringName, ip: BlockDefinition.BlockInputParam, palette: PaletteSpec) -> Array[int]: ...

class_name ValidationContext
extends RefCounted
var palette: PaletteSpec = null          # null = 스테이지 문맥 없음(팔레트·개수 검사 생략)
var limits: ExecutionLimits              # 노드 수·깊이·함수·변수 상한(DM §1.5)
var allow_experimental: bool = false     # 디버그 빌드
static func for_stage(stage: StageDefinition, limits: ExecutionLimits) -> ValidationContext: ...
```

- 사용처 셋이 **같은 함수**를 부른다: ① 컨트롤러의 `prepare()`(§6.10 — Run·Step 전, 오류가 있으면 인터프리터에 닿지 않는다, REQ-EXEC-007) ② 편집기의 실시간 표시(편집마다, 오류 블록에 **주황** 테두리 — D-035) ③ 모듈 검증기의 스테이지 `starter_program`·`reference_solutions` 검사(§2.8).
- 오류(`error`)가 하나라도 있으면 실행하지 않는다. 경고(`warning`)는 실행을 막지 않고 블록 옆에 작은 표시만.
- 메시지 키 = `core.validate.<code>`(DM §3.2). 아래 ko 예시는 D-035 톤(아이에게 반말 권유형)의 초안이고, 문장 최종본은 UI_UX_SPEC §6(검증 안내 30자 상한 §1.3). "(개발 오류)"는 정상 흐름에서 아이가 볼 일이 없는 코드다.

### 4.2 구조 규칙 (DM §5.5 — 모두 구현)

| 코드 | 심각도 | 규칙 | 강조할 node_id | ko 메시지 예시 |
|---|---|---|---|---|
| `bad_format` | error | `format`·`schema_version`·최상위 필드 형식 | null(프로그램 전체) | 프로그램을 읽을 수 없어. 새로 만들어 볼까? |
| `duplicate_node_id` | error | node_id 중복 | 두 번째 노드 | (개발 오류) 블록 정보가 겹쳤어 |
| `bad_node_id` | error | node_id 형식(DM §2.1) | 그 노드 | (개발 오류) |
| `unknown_block` | error | 레지스트리에 없는 블록 | 그 노드 | 이 블록은 지금 쓸 수 없어. 빼 볼까? |
| `disabled_block` | error | `availability.enabled=false` 또는 실험 블록(릴리스) | 그 노드 | 〃 |
| `block_not_in_palette` | error | 스테이지 팔레트 밖 블록(**`locked` 노드는 예외**, DM §7.2) | 그 노드 | 이 스테이지에서는 이 블록을 쓸 수 없어 |
| `block_limit_exceeded` | error | `block_limits` 초과 | 한도를 넘는 노드들(문서 순서상 뒤쪽) | '{block}' 블록은 {max}개까지 쓸 수 있어 |
| `max_blocks_exceeded` | error | `blocks_used > max_blocks` | null(블록 수 표시를 강조) | 블록이 너무 많아({count}개). {max}개까지 줄여 볼까? |
| `bad_slot` | error | 블록이 정의하지 않은 슬롯 | 그 노드 | (개발 오류) |
| `wrong_context` | error | 문맥·슬롯에 맞지 않는 블록(CP-2·CP-3) | 그 노드 | 이 블록은 여기에 둘 수 없어 |
| `type_mismatch` | error | 식 출력 ≠ 슬롯 `expects`/입력 `expression_type`(CP-4) | 그 식 노드 | 여기에는 {expects_label} 블록이 들어가 |
| `empty_slot` | error | 필수 식 칸이 비었음 | 부모 노드 + `slot` | 여기 ◇ 칸에 질문 블록을 넣어 줘 / 빈칸에 숫자를 넣어 줘 |
| `bad_param` | error | 입력 타입이 틀림·없는 입력 키·식을 받지 않는 입력에 식 | 그 노드 | 블록 설정을 다시 볼까? |
| `param_out_of_range` | error | 리터럴이 `min`~`max` 밖, 변수 `initial`이 ±9999 밖 | 그 노드(변수면 null + `args.variable_id`) | {label}은 {min}~{max} 사이 숫자여야 해 |
| `unknown_function` | error | 정의 없는 `function_id` 호출 | 호출 노드 | 이 함수는 아직 안 만들었어 |
| `unknown_variable` | error | 선언 없는 `variable_id` 참조 | 그 노드 | 이 변수는 아직 안 만들었어 |
| `too_many_nodes` | error | 노드 > 300 | null | 블록이 너무 많아 |
| `too_deep` | error | 슬롯 깊이 > 12 | 가장 깊은 노드 | 블록을 너무 깊이 겹쳤어({max}겹까지) |
| `too_many_functions` | error | 정의 수 > `palette.max_functions` 또는 > 8 | 넘친 정의 | 함수는 {max}개까지 만들 수 있어 |
| `too_many_variables` | error | 변수 수 > `palette.max_variables` 또는 > 8 | null | 변수는 {max}개까지 만들 수 있어 |
| `unused_function` | warning | 정의했지만 어디서도 부르지 않음 | 정의 노드 | 만든 함수를 아직 안 불렀어 |
| `empty_program` | warning | `main`이 비었음 | null | 블록을 하나 넣어 볼까? (편집기는 이때 Run 버튼을 비활성 — §4.5) |

### 4.3 의미 규칙 (B1 추가)

| 코드 | 심각도 | 규칙 | 강조할 node_id | ko 메시지 예시 | 근거 |
|---|---|---|---|---|---|
| `bad_node_seq` | error(불러오기에서는 자동 복구 ED-L1) | `next_node_seq ≤` 가장 큰 node 번호 | null | (개발 오류) | DM §5.2 |
| `missing_param` | error | 기본값 없는 필수 입력(`function_id`·`variable_id`)이 없음 | 그 노드 | 어떤 함수(변수)인지 골라 줘 | REG-09 |
| `duplicate_function_id` | error | 같은 `function_id` 정의 2개 | 두 번째 정의 | (개발 오류) | DM §2.3 |
| `duplicate_variable_id` | error | 같은 `variable_id` 선언 2개 | null | (개발 오류) | DM §2.3 |
| `recursive_call` | error | 함수가 직접·간접으로 자기 자신을 부름(호출 그래프 고리) | 고리를 닫는 호출 노드 | 함수 안에서 자기 자신을 부르면 끝나지 않아 | K-11, §5.7 |
| `loop_body_required` | error | `repeat_until`·`repeat_forever` 몸체가 비었음 | 그 반복 | 반복 안에 블록을 넣어 줘 | 빈 몸체 = 아무것도 안 하거나 영원히 돈다(명령 없이는 보드가 안 바뀜) |
| `empty_loop_body` | warning | `repeat_times` 몸체가 비었음 | 그 반복 | 반복 안이 비어 있어 | 무해(머리만 돈다) |
| `repeat_zero_times` | warning | `repeat_times.count` 리터럴 0 | 그 반복 | 0번 반복이면 안쪽 블록은 안 해 | BD-2 |
| `empty_branch` | warning | `if`의 `then`이 비었음 / `if_else`의 then·else가 **둘 다** 비었음 | 그 블록 + `slot` | '만약' 안이 비어 있어 | |
| `empty_function_body` | warning | 함수 몸체가 비었음 | 정의 노드 | 함수 안이 비어 있어 | |
| `unreachable_after_forever` | warning | 같은 목록에서 `repeat_forever` 뒤에 문장이 있음 | 첫 번째 실행 안 되는 문장 | '계속 반복' 아래 블록은 실행되지 않아 | §5.6 |
| `unused_variable` | warning | 선언했지만 어디서도 읽거나 쓰지 않음(스테이지 프리셋 변수 제외) | null(`args.variable_id`) | 만든 변수를 아직 안 썼어 | |

검사하지 **않는** 것(의도): 조건이 늘 참/거짓인지(상수 조건), 프로그램이 목표를 이루는지, 무한 반복 여부 — 이것들은 실행해 봐야 알고, 실행 결과 설명(§10)이 더 잘 가르친다.

### 4.4 검사 순서 (결정적)

1. **P1 형식**: `bad_format`, `bad_node_seq` — 실패하면 여기서 끝(나머지는 의미 없음).
2. **P2 노드 순회**(명시적 스택, 재귀 없음): `main` 앞순서 → `functions` 앞순서. 노드마다 id·블록·문맥·슬롯·유형·입력(`duplicate_node_id`, `bad_node_id`, `unknown_block`, `disabled_block`, `wrong_context`, `bad_slot`, `type_mismatch`, `empty_slot`, `bad_param`, `param_out_of_range`, `missing_param`, 깊이).
3. **P3 참조**: 함수·변수 선언 표 → `unknown_*`, `duplicate_*_id`, 호출 그래프(반복적 DFS)로 `recursive_call`.
4. **P4 한도·팔레트**: 노드 수·깊이·함수·변수 수, `block_not_in_palette`, `block_limit_exceeded`, `max_blocks_exceeded`.
5. **P5 경고**: `loop_body_required`(오류지만 여기서), 빈 몸체·빈 분기·0번 반복·도달 불가·미사용.

결과는 P2~P5 순서 그대로(같은 단계 안은 노드 순회 순서). 같은 프로그램 → 같은 목록(테스트 비교 가능).

**세부 순서**(v0.4.5 — Queen D-065 Q12 승인, P3-A N-A-10): 변수 `initial` 범위(`param_out_of_range`, `node_id` = null)는 P2 **맨 앞** · P3은 `unknown_function`·`unknown_variable`을 순회 순으로 섞어서 → `duplicate_function_id` → `duplicate_variable_id` → `recursive_call` · P5 = 노드별 경고(순회 순) → `unused_function` → `unused_variable` → `empty_program` · `empty_branch`(if_else 두 분기 모두 빔)의 `slot` = `then` · `too_many_functions`는 넘친 정의마다 1개 · `bad_slot`은 슬롯 값의 JSON 꼴이 틀려도(목록이 아님 등) · 함수 정의가 아닌 노드가 `functions`에 있으면 `wrong_context` · `function_define` 몸체 안 자기 호출도 "부름"으로 세어 `unused_function`이 아니다(그 자리는 `recursive_call`).

### 4.5 아이에게 보여 주는 방식

- 한 번에 **말풍선은 1개**: 목록의 첫 번째 오류. 나머지 오류 블록은 **주황** 테두리만(D-035). 오류를 고치면 다음 오류의 말풍선.
- "오류·에러" 낱말을 쓰지 않는다: 말풍선 머리 "아직 준비가 덜 됐어" + 한 문장(§10.1 톤).
- 경고는 실행을 막지 않고, 실행 결과 화면에서 "이것도 살펴볼까?"로 다시 보여 준다.
- `empty_program`: 편집기가 Run·Step 버튼을 비활성으로 두고 팔레트를 반짝인다(실행해서 바로 "목표 미달"이 나오는 허무한 경험을 막음). 엔진 쪽 심각도는 DM 그대로 경고.

> **어린이 관점 확인**: 실행 버튼을 누르기 전에 "여기 ◇ 칸에 질문 블록을 넣어 줘"처럼 한 가지씩만 알려 주고, 그 블록이 반짝인다. 고칠 것이 여러 개여도 한꺼번에 쏟아지지 않는다.

## 5. ProgramInterpreter — 명시적 스택 단계 실행 VM

관련 REQ: EXEC-003·008·013·019·021·901·903, BLOCK-004~026 / 계약: AR §5.11(시그니처), ADR-0005, D-007 / 데이터: DM §5(AST), §10.1(Command), §10.2(SenseResult), §10.6(FailureInfo)

### 5.1 책임과 경계

- 위치 `core/domain/coding/program_interpreter.gd`(domain, RC). 아는 것: `BlockRegistry`, `ProgramModel`(실행 전용 **깊은 복사본**), `ProgramWorldPort`(감지만 — 명령 적용은 하지 않는다), `ExecutionLimits`. 모르는 것: 시간·Node·표현·세대 번호·스테이지 목표 판정 방식.
- **재귀 0, `await` 0**(REQ-EXEC-903 코드 리뷰 항목). 식 평가도 명시적 스택으로 한다(§5.4). 모든 상태는 데이터(프레임 배열)라 깊이 한도가 정확하고, 어느 순간에 멈춰도 다시 이어 갈 수 있다.
- 명령은 VM이 **내보내기만** 한다(`StepResult.kind = command`). 적용은 ExecutionController → CommandDispatcher → `ProgramWorldPort.apply_command()`(§8). VM은 `resume(outcome)`으로 결과만 받는다 — 같은 VM이 HeadlessRunner(표현 없음)와 실제 화면(표현 있음)에서 똑같이 돈다(REQ-EXEC-008).

### 5.2 `start()` — 실행 준비와 최소 구조 확인

`start(program, world, limits) -> Result` 는 **검증기를 믿지 않는다**(AR §5.11). 다음만 확인하고(전체 검증은 §4의 몫), 어기면 `Result.failure(code=&"vm_bad_program")` → 컨트롤러가 `internal_error`로 보고(§10).

| ID | 확인 | 이유 |
|---|---|---|
| VM-S1 | `format == "boko.program"`, `main`·`functions`·`variables`가 배열 | 형식이 깨진 초안이 들어와도 크래시 없이 |
| VM-S2 | 모든 노드에 `node_id`·`block_id`, `block_id`가 레지스트리에 있음 | 처리기를 고를 수 없으면 실행 불가 |
| VM-S3 | 필수 식 슬롯(`condition`·`value`·`left`·`right`·`operand`)이 객체로 있음 | 빈 칸을 만나면 값 스택이 어긋남 |
| VM-S4 | `function_define`마다 `params.function_id`가 있고 서로 다름 | 호출 표 작성 |
| VM-S5 | 변수 `initial`이 정수 범위(±9999) 안 | §5.8 |

준비 동작: 변수 표 = `variables[].initial`(없으면 0)로 **매 실행 새로** 만든다(재시작하면 변수도 처음 값 — REQ-EXEC-012). 함수 표 = `function_id → 정의 노드`. 프레임 스택 = `[LIST(main)]`. 카운터(`steps`·`commands`·`command_seq`·`call_depth`) = 0. 순환 감지 기록(§5.9) 비움. 상태 `RUNNING`(AR enum `READY`는 `start()` 전).

### 5.3 프레임(작업) 구조

VM은 **프레임 스택**(`Array[VmFrame]`)과 **값 스택**(`Array`, int·bool)을 가진다. 프레임 = "앞으로 할 일 하나". 따로 된 명령 포인터 레지스터는 없다 — **명령 포인터 = 스택 맨 위 `LIST` 프레임의 (`nodes`, `index`)**이고, 그 아래 프레임들이 "돌아갈 곳"(반복 머리·호출 표식)이다. 그래서 중지·재개·한 단계 실행이 "스택을 그대로 두고 `step()`을 안 부르기"만으로 된다.

```gdscript
# core/domain/coding/vm_frame.gd (내부 클래스여도 됨)
class_name VmFrame
extends RefCounted
enum Kind { LIST, STMT, EXPR, LOOP, CALL, UNITS }
enum LoopKind { TIMES, UNTIL, FOREVER }
var kind: Kind
var node: ProgramNode            # STMT·EXPR·LOOP·UNITS의 대상 노드
var nodes: Array[ProgramNode]    # LIST: 문장 목록
var index: int = 0               # LIST: 다음 문장 위치
var phase: int = 0               # STMT·EXPR·LOOP: 0 = 자식 식을 아직 안 쌓음, 1 = 값 준비됨
var loop_kind: LoopKind          # LOOP
var iteration: int = 0           # LOOP: 지금까지 방문한 머리 수(1부터 = 몇 번째)
var total: int = -1              # LOOP TIMES: 횟수(진입 때 1번 계산). 그 밖 -1
var command: StringName          # UNITS: &"move" …
var args: Dictionary             # UNITS: {"direction": "forward"} …
var unit_index: int = 0          # UNITS: 이미 낸 단위 수
var unit_count: int = 1          # UNITS: 전체 단위 수(steps)
var function_id: String          # CALL: 돌아갈 때 깊이를 줄일 표식
## v0.4.5(Queen D-058 CR-E4 — P3-E N-E14, 더하기만): VM-E2c 분류 표와 생성·열쇠 보조
const KEY_FIELDS: Dictionary = { … }    # 열쇠에 넣는 변수 → 넣는 방법(예 "total": TIMES 남은 횟수로)
const KEY_EXCLUDED: Dictionary = { … }  # 열쇠에서 빼는 변수 → 사유(예 "command"·"args": 노드의 블록 정의에서 다시 계산되는 파생 값)
static func list(p_nodes: Array[ProgramNode]) -> VmFrame: ...
static func of(p_kind: Kind, p_node: ProgramNode) -> VmFrame: ...
func signature() -> String: ...       # 무한 반복 열쇠의 이 프레임 몫(KEY_FIELDS만 — 같은 동작 ⇔ 같은 문자열, §5.9)
```

| 프레임 | 생기는 때 | 방문하면 | 사라지는 때 |
|---|---|---|---|
| `LIST` | 실행 시작(`main`), 반복 몸체·분기·함수 몸체 진입 | 다음 문장으로 `STMT`를 쌓는다(정리 동작) | 목록 끝 |
| `STMT` | `LIST`가 문장을 꺼낼 때 | phase 0: 이 문장의 식 자식을 `EXPR`로 쌓음 → phase 1: 문장 실행(**세는 단계**) | 실행 직후(반복·명령은 `LOOP`·`UNITS`로 바뀜) |
| `EXPR` | 문장·식이 값이 필요할 때 | phase 0: 자식 식을 오른쪽부터 쌓음(왼쪽이 먼저 계산되도록) → phase 1: 값 계산(**세는 단계**) → 값 스택에 넣음 | 계산 직후 |
| `LOOP` | 반복 블록 문장 | 반복 머리 1회 방문(**세는 단계**): 끝낼지 정하고, 계속이면 몸체 `LIST`를 쌓음 | 반복 끝 |
| `CALL` | 함수 부르기 | (정리 동작) 호출 깊이 −1 | 함수 몸체 `LIST`가 끝난 뒤 |
| `UNITS` | 명령 블록 문장(첫 단위를 낸 뒤 남은 단위) | 단위 명령 1개 발행(**세는 단계**) | 단위를 다 냈거나, 막힘 결과를 받았을 때(§5.5 VM-R3) |

### 5.4 `step()` 한 번이 하는 일

규칙 **VM-1**: `step()` 1회 = **세는 단계(counted step) 정확히 1개**(노드 1개 평가 — AR §5.11) 또는 종료 보고. 세는 단계 앞의 정리 동작(목록 넘기기, 표식 꺼내기, 자식 식 쌓기)은 같은 호출 안에서 처리한다. 정리 동작은 매번 스택을 줄이거나 유한한 트리를 쌓기만 하므로 호출 하나 안의 반복 횟수는 노드 수(≤300)로 묶인다 — 그래도 방어용 상한(10,000회 → `internal_error`)을 둔다.

```text
step():
  AWAITING_COMMAND → kind=waiting (아무것도 안 함)       # resume() 전
  FINISHED / FAULTED → 같은 결과를 다시 돌려줌(멱등)
  loop:
    스택이 비었으면 → FINISHED, kind=finished
    top = 스택 맨 위
    LIST:  목록 끝 → pop, continue / 아니면 index++ 하고 STMT(다음 문장) push, continue
    CALL:  pop, call_depth -= 1, continue
    STMT:  phase 0 → 식 자식 push, phase=1, continue
           phase 1 → [세는 단계] 문장 실행(§5.5) → StepResult 반환
                     (반복 블록은 LOOP로 바뀌기만 하고 continue — 세는 단계는 LOOP 머리에서)
    EXPR:  phase 0 → 자식 push(right, left 순), phase=1, continue
           phase 1 → [세는 단계] 값 계산 → 값 스택 push → StepResult(advanced, 식) 반환
    LOOP:  UNTIL이고 phase 0 → 조건 EXPR push, phase=1, continue
           [세는 단계] 반복 머리 방문(§5.6) → StepResult 반환
    UNITS: 다 냈으면 pop, continue / 아니면 [세는 단계] 단위 명령 발행 → AWAITING_COMMAND
  [세는 단계] 직전마다: steps ≥ max_steps → FAULTED(step_limit) — VM-L1
```

**StepResult** (AR §5.11 필드 + 이 문서가 제안하는 추가 필드 — AMP-2, 모두 기존 필드와 호환):

| 필드 | 값 |
|---|---|
| `kind` | `advanced` · `command` · `waiting` · `finished` · `faulted` (AR 그대로) |
| `node_id` | 이번에 평가한 노드 |
| `command` · `sense` · `failure` | AR 그대로 |
| **`phase`** (추가) | `&"expr"`(식 노드) · `&"stmt"`(if·변수·함수 부르기) · `&"loop_head"`(반복 머리) · `&"unit"`(명령 단위) |
| **`statement_id`** (추가) | 이 단계가 속한 **문장 블록**(식이면 그 식을 품은 문장). 편집기 강조는 이 값(§6.5) |
| **`value`** (추가) | 식 값 / 조건 값 / 변수의 새 값 / null |
| **`branch`** (추가) | if: `&"then"`·`&"else"`·`&"none"` / 반복 머리: `&"enter"`(몸체로)·`&"exit"`(끝) |
| **`iteration`**·**`iteration_total`** (추가) | 반복 머리: 몇 번째(1부터) · 전체(TIMES만, 그 밖 −1) / 명령 단위: `unit_index`·`unit_count`와 같은 값 |
| **`call_stack`** (추가) | `["main", "f1"]` (DM §10.1과 같은 형식) |
| **`visible`** (추가) | 아이에게 보이는 단계 경계인가: `phase ≠ expr`이면 true(§6.5) |

### 5.5 노드별 실행 의미 (처리기 표 §2.4의 상세)

| 노드 | 식 자식(phase 0에 쌓는 것) | 세는 단계에서 하는 일 | StepResult |
|---|---|---|---|
| 명령 블록 7종 | `steps`가 식이면 그 식 | (VM-C1) `steps` 값 결정(리터럴 또는 값 스택) → **입력 범위 확인**(1~9, 벗어나면 `value_out_of_range`) → `UNITS(count=steps)` push → **단위 1 발행** | `command`, `phase=unit`, `iteration=1/steps` |
| (UNITS 방문) | — | (VM-C2) `commands ≥ max_commands` → `command_limit` / 아니면 단위 k 발행(`unit_index=k`) | `command` |
| `repeat_times` | `count`가 식이면 그 식 | (정리) 횟수 결정·범위 확인(0~20) → `LOOP(TIMES, total)` | (LOOP 머리에서) |
| `repeat_until` | — (조건은 머리마다) | (정리) `LOOP(UNTIL)` | (LOOP 머리에서) |
| `repeat_forever` | — | (정리) `LOOP(FOREVER)` | (LOOP 머리에서) |
| `if` / `if_else` | `condition` | 조건 값 pop → 참이면 `then` LIST, 거짓이면 `else` LIST(if_else) 또는 아무것도 | `advanced`, `phase=stmt`, `value`, `branch` |
| `variable_set` | `value` | 값 pop → 변수 = 값 | `advanced`, `value`=새 값 |
| `variable_change` | `value` | 값 pop → 변수 += 값 → **정수 범위 확인** | `advanced`, `value`=새 값 |
| `function_call` | — | 깊이 확인(VM-F1) → `CALL` + 몸체 `LIST` push | `advanced`, `call_stack` 늘어남 |
| `function_define` | — | main·몸체에서 만나면 `internal_error`(검증기가 막으므로 정상 흐름에서 없음) | `faulted` |
| `sense_*` | — | `world.sense(&"blocked"\|&"item"\|&"goal")` → `SenseResult` → 값 스택에 `value` | `advanced`, `phase=expr`, `sense` |
| `value_number` · `value_variable` | — | 리터럴 / 변수 현재 값 push | `advanced`, `phase=expr` |
| `op_add` · `op_subtract` · `op_multiply` | `left`, `right` | right·left pop → 계산 → **정수 범위 확인** → push | `advanced` |
| `compare_*` | `left`, `right` | 정수 비교 → bool push | `advanced` |
| `logic_and` · `logic_or` | `left`, `right` | bool 2개 → push. **단락 평가 없음**(양쪽 모두 평가) | `advanced` |
| `logic_not` | `operand` | 반전 | `advanced` |

`resume(outcome)` 규칙:

| ID | outcome | VM 동작 |
|---|---|---|
| VM-R1 | `status = ok` | `RUNNING`(남은 단위가 있으면 다음 `step()`이 낸다) |
| VM-R2 | `status = failed` | `FAULTED`, `failure = outcome.failure`(낙하·연료 등 — §8) |
| VM-R3 | `status = blocked` | 지금 블록의 **남은 단위를 버린다**(UNITS pop) 후 `RUNNING` — 보드 상태가 바뀌지 않았으므로 남은 단위도 똑같이 막힌다(결정적). 아이는 "콩" 한 번만 보고 다음 블록으로 넘어간다(§8.4 SIM-M6) |
| VM-R4 | `AWAITING_COMMAND`가 아닐 때 호출 | 무시(늦은 호출 방어 — 세대 필터는 디스패처가 먼저 한다) |

단락 평가를 하지 않는 이유: 감지 블록은 부작용이 없어 결과가 같고, "그리고"의 **양쪽 값을 모두** 보여 줘야 "왜 거짓이었나" 설명이 완전하다(§9.3). 대가: 오른쪽 식의 산술 범위 초과는 왼쪽이 이미 답을 정했어도 실패로 나온다(결정적이고 드묾).

### 5.6 반복 3종과 조건 — 정확한 의미

| 블록 | 의미 | 머리 방문(세는 단계) | 예 |
|---|---|---|---|
| `repeat_times(N)` | N은 **진입할 때 1번** 계산한다(몸체에서 변수를 바꿔도 횟수는 그대로). 머리 방문 k = 1…N은 몸체로, k = N+1은 끝 | N+1번 | N=0 → 머리 1번(끝), 몸체 0번 |
| `repeat_until(C)` | **앞에서 검사**: 머리마다 C를 계산해 참이면 끝, 거짓이면 몸체. 처음부터 참이면 몸체 0번 | 몸체 실행 수 + 1 | `repeat_until(sense_goal){move}` — 이미 목표면 아무것도 안 함 |
| `repeat_forever` | 끝나지 않는다. 실행은 **목표 달성(§6.6) · 종료 실패 · 실행 한도 · 무한 반복 감지(§5.9) · 중지** 중 먼저 오는 것에서 끝(D-027) | 몸체 실행마다 1 | 뒤에 이어진 문장은 실행되지 않음(검증 경고 `unreachable_after_forever`) |
| `if(C)` | C 참 → `then`, 거짓 → 건너뜀 | — (문장 단계 1) | |
| `if_else(C)` | C 참 → `then`, 거짓 → `else` | — (문장 단계 1) | |

- 중첩 반복: 프레임이 쌓일 뿐 깊이 제한은 AST 깊이(DM §1.5: 12)뿐이다(REQ-BLOCK-012, 시제품 T6: 12겹 중첩 실행).
- 빈 몸체: `repeat_times`는 머리만 돈다(검증 경고). `repeat_until`·`repeat_forever`의 빈 몸체는 검증 **오류**(§4) — VM은 그래도 받으면 무한 반복 감지/`max_steps`로 끝낸다(시제품 T3).

### 5.7 함수 — 호출 스택과 깊이 한도

- v1 함수는 매개변수·반환값이 없다(BRIEF §4, U-DM-06). 호출 = "그 함수의 몸체를 그 자리에서 실행하고 다음 블록으로 돌아오기"(REQ-BLOCK-019).
- **VM-F1**: `function_call` 단계에서 `call_depth + 1 > max_call_depth`이면 `FAULTED(call_depth_limit)`, `node_id` = 그 호출 블록. 아니면 깊이 +1, `CALL` 표식, 몸체 `LIST`.
- 몸체 `LIST`가 끝나면 `CALL` 표식을 꺼내며 깊이 −1(정리 동작, 세지 않음, 보이는 단계도 아님 — 강조는 곧바로 호출 다음 블록으로 간다). 디버거는 `call_stack` 변화로 "함수에서 돌아옴"을 기록한다(§9).
- 재귀(직접·간접)는 **검증 오류** `recursive_call`(§4)이라 정상 흐름에서는 깊이가 함수 수(≤8)를 넘지 않는다. 그래도 VM은 검증을 믿지 않으므로 `max_call_depth`로 막는다 — **Phase 0 시제품 실측**(T5): 검증 없이 넣은 자기 호출 함수가 깊이 16에서 `call_depth_limit`으로 끝났고 스택 넘침 없음(REQ-EXEC-903 수용 기준).
- `Command.call_stack` = 바깥→안 함수 ID 목록(`["main","f1"]`, DM §10.1).

### 5.8 변수와 정수 연산

| ID | 규칙 |
|---|---|
| VM-V1 | 변수는 **프로그램 전역**(함수 안·밖이 같은 변수). 지역 변수 없음(매개변수가 없으므로) |
| VM-V2 | 실행마다 `initial`로 새로 시작. 실행 사이에 값이 남지 않는다 |
| VM-V3 | 모든 값은 **정수**(GDScript `int`, 64비트). 실수 없음 — JSON의 float는 로더가 정수로 바꿔 넘긴다(DM §1.3) |
| VM-V4 | **정수 범위 −9999 ~ 9999**(U-DM-07 확정). `op_*` 결과, `variable_change` 결과, `variable_set` 값이 범위를 벗어나면 `FAULTED(value_out_of_range)`, `node_id` = 그 노드, `message_args = {value, min, max}`. **수 리터럴(`value_number`)도 VM이 이 정수 범위로 확인한다**(블록 입력 범위 −99~99는 검증기 `param_out_of_range` 몫 — v0.4.5, R-α A12: VM은 검증을 믿지 않으므로(§5.2) 검증 없이 들어온 초안의 큰 리터럴이 아래 증명의 전제를 깨지 않게. 제품 경로는 늘 검증을 거쳐 닿지 않는다) |
| VM-V5 | **넘침 없음 증명**: 피연산자가 ±9999 안이면(리터럴·변수·연산 결과 모두 VM-V4가 보장) 곱의 절댓값 ≤ 99,980,001 < 2^63 → 연산 후 범위 검사만으로 충분(시제품 T9: 99×99×2 → `value_out_of_range`) |
| VM-V6 | **0으로 나누기 없음**: 나눗셈·나머지 블록이 없다(BRIEF §4). 새로 추가하려면 처리기 변경(§2.7-B)과 함께 0 나누기 실패 코드를 정해야 한다 |
| VM-V7 | 입력 범위: 명령 `steps` 1~9, `repeat_times.count` 0~20(스테이지 `palette.input_limits`가 있으면 그 범위로 좁힘 — §3.8 ③) — **식 결과·리터럴**이 벗어나면 `value_out_of_range`(`message_args.input` = 입력 이름). v0.4.5(R-α A12·P3-E N-E17): v0.4.4는 "식 결과"만 적었으나 VM은 검증을 믿지 않으므로 리터럴 입력도 같은 범위로 확인한다 |
| VM-V8 | 비교는 정수 비교, 논리는 bool. 유형이 섞이는 일은 검증(`type_mismatch`)과 VM-S3가 막는다. 그래도 섞이면 `internal_error` |

### 5.9 무한 반복 조기 감지 (`endless_loop`) — VM-E1

**규칙**: `repeat_until`·`repeat_forever`의 반복 머리를 방문할 때마다 **전체 상태 열쇠** = (프레임 스택 서명 + 변수 표 + **`world.state_key()`**)를 만든다. 같은 실행 안에서 **같은 열쇠가 다시 나오면** `FAULTED(endless_loop)`, `node_id` = 그 반복 블록. 보드 부분 `ProgramWorldPort.state_key() -> String`은 **필수** 포트 메서드다(AMP-3 → ARCHITECTURE v0.3 §5.2에서 필수로 격상, DM §6.3 TP-7): `BoardSnapshot`(DM §10.5)에서 `tick`을 빼고 **`tick mod L`**을 넣은 문자열, `L` = 그 스테이지 모든 `cycle` 엔티티(구름 발판) `period`의 최소공배수(없으면 1, 최대 lcm(2..8) = 840). `L`은 보드만 알므로 VM이 스냅숏으로 대신 만들지 않는다.

**왜 맞는가(증명 요지)**: VM과 BoardSimulation은 결정적이고(난수·시간 없음, §5.11·§8.9) 다음 동작은 (VM 상태, 틱을 뺀 보드 상태, **틱이 앞으로 만들 구름 상태**)로만 정해진다. 구름 발판의 상태는 틱 `t`에서 `((t + phase) mod period) < solid_ticks`로 계산되므로(§8.6, DM §6.2 CycleSpec) `t mod period`만 알면 되고, 모든 `period`가 `L`을 나누므로 `t mod L`이 같으면 앞으로의 구름 박자도 똑같다. 그래서 (VM 상태 + 변수 + 틱을 뺀 보드 + `tick mod L`)이 다시 오면 그 사이 동작이 영원히 되풀이되어 프로그램은 스스로 끝나지 않는다. 목표 판정도 이 상태로만 정해지므로, 첫 방문 때 목표가 충족되지 않았다면 다음에도 충족되지 않는다. 따라서 이 규칙이 멈추게 하는 프로그램은 **어차피 실행 한도에서 실패할 프로그램뿐**이다 — 결과(실패)는 같고, 더 빨리·더 정확한 이유("같은 일을 끝없이 되풀이하고 있어")로 끝난다. 거짓 양성 없음.

> **개정(2026-11-28, 수정 라운드 1 — R1-001·D-031)**: v0.1은 보드 부분에서 `tick`을 통째로 뺐다(그때는 시간 메커닉이 없었다). 구름 발판이 있는 보드에서 그 열쇠는 **거짓 양성**을 낸다 — W1 s10 구름(`period 4 · solid_ticks 2 · phase 1`) 앞에서 `repeat_until(logic_not(sense_blocked)){wait}`("구름이 올 때까지 기다리기")를 돌리면 머리 1(틱 0, 구름 있음)·머리 2(틱 1, 구름 없음)·머리 3(틱 2, 구름 없음)에서 머리 2와 3의 틱 없는 보드가 같아 `endless_loop`로 끊기는데, 실제로는 머리 3에서 `sense_blocked`(틱 3 기준, 구름 생김) = 아니요라 반복이 끝난다. `tick mod L`(여기서 L = 4)을 넣으면 머리 2(1)·머리 3(2)이 달라 감지되지 않고 정상 종료한다 — 단위 테스트 VM-T43(재현 사례), 진짜 무한 반복은 VM-T44가 `L`번 안에 잡는다.

| 열쇠에 넣는 것 | 넣지 않는 것(이유) |
|---|---|
| 프레임마다: 종류 + `node_id` + `LIST.index` + `phase` + `TIMES`의 **남은 횟수** + `UNITS.unit_index` + `CALL.function_id` | `UNTIL`·`FOREVER`의 `iteration`(표시용일 뿐 동작에 영향 없음 — 넣으면 영원히 같아지지 않음) |
| 변수 표 전체 | `steps`·`commands`(한도 판정에만 쓰임) |
| 보드: `world.state_key()` = 액터 칸·높이·방향·인벤토리·자원, 엔티티별 상태·수집 여부(구름 발판 상태는 틱에서 계산한 값) + **`tick mod L`** | 틱의 절댓값(`tick mod L`로 대신한다 — 절댓값을 넣으면 같은 상태가 영원히 다시 오지 않아 감지가 꺼진다). 구름 발판이 없는 보드는 `L = 1`이라 틱이 열쇠에 영향을 주지 않는다 |

**열쇠 완전성 — 증명이 구현에서도 성립하게 (VM-E2, 수정 라운드 2 — AR3-020)**: 위 증명은 "열쇠가 다음 동작을 정하는 상태를 **빠짐없이** 담는다"에 기댄다. 구현자가 동작에 영향을 주는 필드를 더하고 열쇠에 빠뜨리면 **거짓 양성**(정상 프로그램을 "같은 일을 끝없이 되풀이"로 끊음 — 아이에게 가장 나쁜 실패)이 난다. 그래서 열쇠를 따로 짜지 않고 **스냅숏에서 기계적으로 만든다**:

| ID | 규칙 |
|---|---|
| VM-E2a | **`state_key()` = `snapshot().to_dict()`에서 `tick`만 `tick mod L`로 바꾼 사전의 정규 직렬화**(키 정렬 JSON 문자열 — 같은 상태 ⇔ 같은 문자열). 별도 직렬화 코드 금지. 정본 계약은 ARCHITECTURE §5.2(`state_key()` 주석)·DATA_MODEL §6.3 TP-7·§10.5 |
| VM-E2b | `BoardSimulation`의 인스턴스 변수는 넷 중 하나로 **분류해 이름을 적는다**: ① 스냅숏 필드(DM §10.5 `actor`·`entities`·`tick` — 동작을 정하는 상태는 모두 여기) ② 불변(스테이지 데이터·메커닉 정의·구름 파라미터·`L`) ③ 파생 캐시(①+②에서 다시 계산 — 예: 구름 `state`, 목표 상태 캐시) ④ 앞으로의 동작에 영향이 없는 단조 계수(예: 이벤트 순번). ②~④는 `BoardSimulation`의 상수 목록(이름 → 분류·사유)에 적고, ①은 `to_dict()` 키로 드러난다. **어디에도 없는 변수가 생기면 SIM-T53이 실패**한다 — 새 메커닉이 상태를 더할 때 스냅숏(따라서 열쇠)에 넣을지 결정을 강제한다 |
| VM-E2c | VM 쪽 열쇠(프레임 서명)도 같은 방식: `VmFrame`의 필드는 "열쇠에 넣음" 또는 "제외(사유 — 예: `UNTIL`·`FOREVER`의 `iteration`)" 목록에 있어야 하고, 둘 다 아니면 VM-T45가 실패 |
| VM-E2d | 분류가 틀렸는지(③·④로 적었는데 사실은 동작에 영향)는 성질 테스트가 잡는다: 실행 중간 스냅숏으로 새 보드를 `restore()`해 남은 명령을 이어 돌린 결과 == 끊지 않은 결과(SIM-T54). 스냅숏이 완전하면 열쇠도 완전하다(VM-E2a) |
| VM-E2e | **열쇠 캐시 — 상태 세대**(v0.4.5 — Queen D-065 C6-5·Q1 (a), R-α M1): `BoardSimulation`은 **상태 세대**(정수)를 두고 **상태를 바꾸는 모든 경로**(`apply_command`·`restore`·그 밖 스냅숏 필드를 바꾸는 곳 — 틱 넘김 포함)에서 +1 한다. `state_key()`는 **같은 세대·같은 `L`**이면 지난번 문자열을 그대로 돌려주고, 다르면 VM-E2a 정의대로 새로 만들어 기억한다. **열쇠 정의·SIM-T52 기대·AR3-020 "별도 직렬화 금지"는 그대로** — 캐시는 같은 정규 직렬화의 재사용일 뿐이다. 세대 변수는 VM-E2b 분류 ④(앞으로의 동작에 영향 없는 단조 계수), 캐시 문자열은 ③(파생 캐시). 효과: 명령을 내지 않고 도는 반복(예: 변수만 바꾸며 도는 `repeat_forever` — VM 상태가 달라 `endless_loop`로 잡히지 않고 반복 머리 사이에 보드는 그대로)은 열쇠 비용 ≈ 0(최악 보드 반복 머리 1,562 µs — P3-M 실측, D-064). "열쇠 = 바뀌는 상태만"(Q1 (b))은 전·후 측정(P3-K)이 요구할 때만 다시 연다 |

- 저장: 실행마다 비우는 `Dictionary[String, bool]`. 항목 수 ≤ 반복 머리 방문 수 ≤ `max_steps`. 열쇠 하나는 보통 수백 바이트(추정) → 최악 수 MB, 실행이 끝나면 버린다.
- `repeat_times` 머리에서는 기록하지 않는다(스스로 끝나는 반복). 그 안에서 도는 무한 반복은 바깥 `until`/`forever` 머리에서 잡힌다.
- 구름 발판이 있으면 같은 상태가 다시 오기까지 최대 `L`번 더 돌 수 있다(예: `forever{wait}`, L = 4 → 명령 4개 뒤 감지). `L`이 큰 보드(예: 7과 8 → 56)는 감지가 늦어지지만 `max_commands`·`max_steps`가 그 전에 멈춘다 — GAME_DESIGN은 한 스테이지 구름 주기를 서로 나누어떨어지게(예: 2·4·8) 고르면 아이가 덜 기다린다(권고).
- **Phase 0 시제품 실측**(Apple M4, Godot 4.7.2 headless, 구름 발판 도입 전 열쇠): `repeat_forever{turn_right}` → 명령 **4개** 뒤 `endless_loop`(감지 없으면 300개 뒤 `command_limit` — 1배속 약 2분). 빈 `repeat_forever` → 2번째 머리에서 감지. 감지 비용: 3단계마다 열쇠를 만드는 최악 프로그램에서 **단계당 3.10 µs → 4.09 µs**(+32 %), 일반 미로 프로그램(감지 포함) 단계당 5.5~6.1 µs. `tick mod L` 정수 하나를 더하는 비용은 측정하지 않았다(무시할 만하다고 **추정** — Phase 3 벤치 T-6에서 재측정).

### 5.10 `repeat_forever` 실행 중 목표 확인 시점 (U-DM-14 확정)

- **명령마다 + 반복 머리마다**. VM은 `is_inside_forever() -> bool`(스택에 FOREVER 프레임이 있는가)만 알려 주고, 확인과 종료는 ExecutionController가 한다(§6.6 EC-G1): ① 명령 결과를 받은 직후(`status ≠ failed`) ② FOREVER 머리 단계 직후 — 그 시점에 `world.evaluate_goals()`가 모두 충족이면 `ended_by = goals_met`.
- "반복 1회마다"를 고르지 않은 이유: 목표 칸에 닿은 뒤에도 몸체 나머지를 실행하면 보코가 목표를 지나쳐 떨어질 수 있다 — 아이 눈에는 "도착했는데 왜 실패?"가 된다. 명령마다 확인하면 **닿는 순간** 성공한다.
- 반복 머리에서도 확인하는 이유: `repeat_forever`에 들어가기 **전에** 이미 목표를 이룬 경우(명령 없이 머리만 돌아도) 곧바로 끝내기 위해.
- 성공 판정 시점은 시뮬레이션 기준(즉시)이지만, 성공 연출은 그 명령의 애니메이션이 끝난 뒤에 시작한다(§6.4).

### 5.11 결정성 보장 (REQ-EXEC-901)

| # | 보장 |
|---|---|
| DET-1 | VM·BoardSimulation은 난수·시계·파일·`Engine`·프레임 수를 쓰지 않는다(AR §2.3 금지 식별자 + 계층 검사) |
| DET-2 | 정수만 쓴다(부동소수 오차 없음). JSON 숫자는 로더가 정수로 바꾼다 |
| DET-3 | 순회 순서가 고정: 문장 목록·슬롯은 배열 순서, 식은 왼쪽→오른쪽, 엔티티는 스테이지 배치 순서, 스위치 연결은 `links` 순서(GDScript `Dictionary`는 넣은 순서를 지킨다) |
| DET-4 | VM 진행은 `step()` 호출 순서로만 정해지고 프레임 예산·속도·표현 완료 시각과 무관하다 — Run·Step·HeadlessRunner가 같은 명령열을 낸다(Step만 반복한 최종 상태 == Run 최종 상태, REQ-EXEC-013) |
| DET-5 | 실행마다 변수·카운터·순환 기록을 새로 만든다(이전 실행 상태가 새지 않음). `static var` 금지(AR §2.3) |
| 실측 | **Phase 0 시제품 실측** T7: 같은 미로 프로그램 100회 실행 → 이벤트 기록·단계 수 100회 모두 같음 |

### 5.12 Phase 0 시제품 (설계 검증)

- 출처: `docs/coding-system/prototype/vm_proto.gd`(+`project.godot`). 실행: `godot --headless --path docs/coding-system/prototype --script res://vm_proto.gd` — **외부 시간 제한을 걸고**(BRIEF §8; 사용한 래퍼 = `docs/architecture/spike/tools/to 60 …`), 판정은 마지막 줄 `PROTO RESULT: PASS|FAIL`. 시제품은 `class_name`을 쓰지 않아 `--import` 없이 돈다. 실측 일시 2026-11-28, Apple M4 / macOS 27.2 / Godot 4.7.2.stable.
- 범위: 이 절의 프레임 구조·`step()`·반복·조건·함수·변수·순환 감지·막힘 건너뛰기 + 작은 보드 시뮬레이션(ground·wall·void·water·goal·높이·보석). Mock이며 Phase 3 코드가 아니다(원문 §16-5: Mock 구분).
- **시제품에 없는 것**: 전역 틱 판정·구름 발판(`timed_platform`)·`tick mod L` 열쇠(D-031은 시제품 뒤에 결정됨). 이 규칙들은 실행해 확인하지 않았다 — Phase 3 단위 테스트 VM-T42~T44·SIM-T43~T51·EC-T33·T34·DBG-T10(§13)이 처음 검증한다. R1 검토 스크립트(`docs/_shared/review/r1/check_misc.py`의 열쇠 데모)가 R1-001 사례를 문서 수준에서 재현했을 뿐이다.

| 시험 | 결과 |
|---|---|
| T1 원문 §4.1 예시 | 명령열 MOVE, MOVE, TURN_RIGHT, JUMP, MOVE, MOVE, MOVE (REQ-EXEC-003) · 단계 11 · 명령 7 |
| T2 `forever{turn_right}` | 감지 있음: 명령 4개 뒤 `endless_loop` / 감지 없음: `command_limit` |
| T3 빈 `forever` | 감지 있음: `endless_loop` / 없음: `step_limit` |
| T4 벽 따라가기 미로(`repeat_until`+`if_else`+감지 2종) | 목표 도착, 명령 10, 단계 52(명령당 5.2단계) |
| T5 재귀 함수(검증 없이) | 깊이 16에서 `call_depth_limit`, 스택 넘침 없음 |
| T6 12겹 중첩 `repeat_times(1)` | 정상 실행 |
| T7 결정성 100회 | 모두 같음 |
| T8 `v1 = 2×3; repeat v1 {move}` | 이동 6 |
| T9 `99×99×2` | `value_out_of_range` |
| T10 `forever{move}`, 목표가 3칸 앞 | 3번째 명령 뒤 `goals_met` |
| T11 `move_forward(3)`, 2칸 앞 벽 | 명령 2개(1 이동 + 1 막힘), 3번째 단위 건너뜀 |
| T12 `and`·`or`·`not` 진리표 10가지 | 모두 맞음 |
| T13 높이 `0123`에서 jump·jump·move | +1 점프 2번 성공, 높이 차 move는 막힘 |
| 성능 | 단계당 3.1 µs(감지 없음) / 4.1 µs(감지 최악) / 5.5~6.1 µs(미로, 시뮬레이션 포함) → `frame_step_budget` 200 ≈ **1.1~1.2 ms/프레임**(M4). 저사양 기기는 3~5배 느리다고 가정하면 3.5~6 ms(**추정** — PERFORMANCE_PLAN이 실기기 측정) |
| 성능 (Phase 3 실측 — v0.4.5 기록) | 제품 VM(디버거·시뮬레이션 포함)은 시제품보다 무겁다: 단계당 12~18 µs(Queen D-061 Q-G2) · 작은 보드 약 20 µs · **최악 보드(16×16·엔티티 128)에서 명령 없는 끝나지 않는 반복이 예산 200을 다 쓰는 프레임 = 109.6 ms**(단계당 548 µs — 반복 머리마다 보드 정규 JSON 열쇠 1,562 µs, P3-M `PHASE3_NOTES_M.md` §4, D-064 결함 M1). 그래서 위 시제품 값은 **프레임 시간 근거로 쓰지 않는다** — 프레임은 `frame_time_cap_ms`(§6.7, C6-4)가 묶고 열쇠 비용은 VM-E2e(C6-5)가 줄인다 |
| 성능 (Phase 3 고친 뒤 — v0.4.6, P3-K 측정 `docs/release/perf/2026-12-08_M4-DEV_P3_vm_cost.md`) | M4 headless, load 1.7~2.3, 다른 Godot 0 — 기준 기기 아님(판정 불가). 같은 벤치 명령으로: 최악 보드 명령 없는 반복 **548 → 22.6 µs/단계**(무한 반복 열쇠 1,562 → 0.95 µs — VM-E2e 세대 캐시) · 실제 퍼즐 장면에서 그 프레임 **109.6 → 1.42 ms**(VM이 돈 프레임 중앙값, 최대 3.5 ms — 시간 상한 C6-4, 프레임당 단계 82~93). **BENCH-07 방법 v2**(VM-P5 — tick 루프만 + 최악 보드 forever 묶음, PERFORMANCE_PLAN §7.1): 미로 31.37 · 감지 최악 15.93 · 명령 없는 반복 10.89 · 12겹 14.64 · 최악 보드 forever 20.32 µs/단계 → `frame_step_budget_low` 63. **남은 것**: 명령이 있는 반복은 명령마다 보드가 바뀌어(세대 +1) 반복 머리마다 열쇠를 다시 직렬화한다 — 최악 보드 BENCH-01 300노드 3배속에서 반복 머리가 든 프레임 2.26 ms(상한은 단계 하나를 나누지 못한다, DET-4). 열쇠 = "바뀌는 상태만"(VM-P1 (b))은 하지 않았다(Queen D-066 — P3-K 측정 뒤 재검토, 결정 요청) |

> **어린이 관점 확인**: 보코가 같은 자리를 빙글빙글 도는 프로그램을 만들어도 몇 바퀴 안에 "보코가 같은 일을 끝없이 되풀이하고 있어"가 나온다 — 2분 동안 지켜보다 지루해지지 않는다. 구름이 오기를 기다리는 반복은 박자가 바뀌므로 잘못 끊기지 않는다(§5.9 개정). 함수가 자기 자신을 부르는 실수는 실행 전에 "함수 안에서 자기 자신을 부르면 끝나지 않아"로 막힌다.

## 6. ExecutionController — 실행 제어 상태 기계

관련 REQ: EXEC-004·009·011·012·013·014·018·020·021·022, UI-019 / 계약: AR §5.11·§6.3·§6.4·§6.6, ADR-0005 / 데이터: DM §7.11(한도), §10.8(RunReport)

위치 `core/application/coding/execution_controller.gd`(application, RC). VM·디스패처·디버거·시계(ClockPort)를 묶어 **Run · Step · Pause · Stop · Reset · Restart**를 하나의 상태 기계로 제공한다. 편집기와 하단 버튼은 이 클래스만 부른다(BlockEditor는 VM을 직접 부르지 않는다 — REQ-BLOCK-040).

### 6.1 상태

| 상태 | 뜻 | 보드 | 편집 | 하단 버튼(Run/Step/Stop/Reset) |
|---|---|---|---|---|
| `IDLE` | 준비됨, 실행 안 함 | **처음 상태**(불변식) | 가능 | Run ✔ Step ✔ Stop – Reset ✔ |
| `RUNNING` | 자동 실행 중(`tick`이 VM을 진행) | 바뀌는 중 | 잠금 | Run – Step ✔(한 단계 모드로) Stop ✔ Reset ✔ |
| `STEPPING` | 다음 "보이는 단계"까지 진행 중 | 바뀌는 중 | 잠금 | Run ✔(자동으로) Step – Stop ✔ Reset ✔ |
| `WAITING_PRESENTATION` | 명령 1개를 보드에 적용했고 애니메이션 완료를 기다림(VM 멈춤) | 바뀌는 중 | 잠금 | 위 두 상태 중 원래 것과 같음 |
| `PAUSED` | 프로그램 도중 멈춤(이유 집합 `{user, menu, focus}`) | 멈춘 자리 | 잠금 | Run ✔ Step ✔ Stop ✔ Reset ✔ |
| `ENDING` | 결과가 **확정됐고**(보고서·`run_concluded` 이미 발신 — StageManager가 평가·저장을 마침, §6.2 EC-END1) 성공·실패 연출 재생 중 | 끝 자리 | 잠금 | Stop ✔(연출 건너뛰기) Reset ✔ |
| `SUCCEEDED` | 성공으로 끝남(`last_report`) | 끝 자리 | 가능 | Run ✔ Step ✔ Reset ✔ |
| `FAILED` | 실패로 끝남(종료 실패·목표 미달·한도) | 끝 자리(실패 표시) | 가능 | Run ✔ Step ✔ Reset ✔ |
| `STOPPED` | 아이가 중지함 | **멈춘 자리 그대로**(PRD I-31) | 가능 | Run ✔ Step ✔ Reset ✔ |
| `CLOSED` | 세션 닫힘(스테이지 나감) | — | — | 모든 호출 무시 |
| `EXPLORED` (v0.4) | 즉시 실행(§11)이 끝나 보드가 처음과 다름 — 결과가 아니다(평가·보상 없음) | 즉시 실행 끝 자리(틱도 그대로) | 가능 | Run ✔(prepare가 처음으로 — IX-R4) Step ✔ Stop – Reset ✔ · ▶ 해 보기 ✔ |

AR §5.11 enum과 같다: v0.1이 제안한 `FINISHED` → **`ENDING`·`SUCCEEDED`·`FAILED`** 분리와 **`CLOSED`** 추가(AMP-4)는 ARCHITECTURE v0.3 §5.11·§6.3·§6.4에 반영됐다 — 화면이 보고서를 열어 보지 않고도 성공·실패 연출과 버튼 상태를 정한다(UI_UX_SPEC §6.1). **v0.4**: 즉시 실행 채택(D-055 OD-15)으로 `EXPLORED`를 enum **맨 뒤**에 더했다(기존 순번 불변 — ARCHITECTURE v0.9.5 §5.11, Queen D-056 C-3).

```mermaid
stateDiagram-v2
    [*] --> IDLE: prepare()
    IDLE --> RUNNING: run()
    IDLE --> STEPPING: step()
    RUNNING --> WAITING_PRESENTATION: 명령 발행
    STEPPING --> WAITING_PRESENTATION: 명령 발행
    WAITING_PRESENTATION --> RUNNING: 표현 완료(run 모드)
    WAITING_PRESENTATION --> PAUSED: 표현 완료(step 모드·pause 요청)
    STEPPING --> PAUSED: 보이는 단계 도달
    RUNNING --> PAUSED: pause()
    RUNNING --> STEPPING: step()
    PAUSED --> RUNNING: run() · resume()(이유가 모두 지워지고 멈추기 전 모드 = 자동)
    PAUSED --> STEPPING: step() · resume()(이유가 모두 지워지고 멈추기 전 모드 = 한 단계)
    RUNNING --> ENDING: 끝남·실패·목표 달성·한도 (진입 = 결과 확정, run_concluded)
    STEPPING --> ENDING: 끝남·실패·한도 (진입 = 결과 확정, run_concluded)
    WAITING_PRESENTATION --> ENDING: 낙하·목표 달성 (진입 = 결과 확정, run_concluded)
    ENDING --> SUCCEEDED: 연출 완료·건너뛰기(성공 — 상태 + run_finished 화면 알림)
    ENDING --> FAILED: 연출 완료·건너뛰기(실패 — 상태 + run_finished 화면 알림)
    ENDING --> CLOSED: close() (결과는 이미 확정)
    RUNNING --> STOPPED: stop()
    STEPPING --> STOPPED: stop()
    WAITING_PRESENTATION --> STOPPED: stop()
    PAUSED --> STOPPED: stop()
    SUCCEEDED --> IDLE: prepare() / reset()
    FAILED --> IDLE: prepare() / reset()
    STOPPED --> IDLE: prepare() / reset()
    IDLE --> CLOSED: close()
    IDLE --> RUNNING: instant_run() (v0.4, §11 — 지금 자리에서)
    RUNNING --> EXPLORED: 즉시 실행 끝(성공 아님)
    EXPLORED --> RUNNING: instant_run() (이어서)
    EXPLORED --> IDLE: prepare() / reset()
```
(모든 상태에서 `reset()` → IDLE, `close()` → CLOSED. 그림에서는 일부만 그렸다. **그림과 §6.2 표가 다르면 표가 정본**(Queen D-058 Q-E1 — REQ-EXEC-004 시험 기준). v0.4.5(R-α ①): `resume()`은 "멈추기 전 모드"로 돌아간다 — 한 단계 경계에서 멈춘 PAUSED{user}의 `resume(&"user")`는 STEPPING(한 단계 더 가고 다시 멈춤)이다. **ENDING 진입 = 결과 확정**: `run_concluded`는 연출 *전에* 나가고, ENDING을 떠나는 어떤 길(연출 완료·stop·reset·restart·close·앱 종료)도 `run_concluded`를 다시 내거나 결과를 바꾸지 않는다 — 수정 라운드 2, AR3-004·QD-12.)

### 6.2 전이 표 (REQ-EXEC-004: 모든 전이에 테스트, 허용 안 된 전이는 **무시 + 로그**)

`g` = 실행 세대. **신호 두 개**(ARCHITECTURE §5.11 v0.5 정본): `run_concluded(RunReport)` = **결과 확정** — ENDING 진입 때 1회(`ended_by ∈ {finished, goals_met, failed}`, stop에는 없음), StageManager가 평가·보상·저장에 쓴다 / `run_finished(RunReport)` = **화면용 끝 알림** — 실행 세대마다 정확히 1회(연출이 끝났을 때·ENDING을 건너뛰었을 때·stop), 평가에 쓰지 않는다. 아래 표의 "보고서" = 그 세대의 RunReport(두 신호가 같은 객체를 싣는다).

| 현재 \ 호출 | `prepare(p,…)` | `run()` | `step()` | `pause(r)` | `resume(r)` | `stop()` | `reset()` | `restart()` | `close()` | `instant_run(p)` (v0.4 — 즉시 실행 §11) |
|---|---|---|---|---|---|---|---|---|---|---|
| **IDLE** | 보드 restore + sync, **디버거 지움**(v0.4.5 — IDLE 불변식, R-α A2), 검증 → IDLE | 오류 없음이면 g++, VM start → RUNNING (아니면 무시) | g++, start → STEPPING | 무시 | 무시 | 무시 | g++, restore → IDLE | = reset+run | → CLOSED | 검증(IX-2 — 스테이지 팔레트·한도, `max_blocks`는 적용 안 함) — 오류면 그 문제 목록을 돌려주고 그대로. 없으면 g++, **보드·틱을 되돌리지 않고** 지금 자리에서 VM start(IX-3, `started_by = instant`) → RUNNING |
| **RUNNING** | 무시(`run_in_progress`) | 무시 | → STEPPING(mode=mixed) | → PAUSED{r} | 무시 | **정지**(§6.3) → STOPPED | 정지 → reset → IDLE | 정지 → reset → run | 정지 → CLOSED | 무시(`run_in_progress` — IX-R1) |
| **STEPPING** | 무시 | → RUNNING(mixed) | 무시 | → PAUSED{r} | 무시 | 정지 → STOPPED | 정지·reset → IDLE | 〃 | 정지 → CLOSED | 무시 |
| **WAITING_PRESENTATION** | 무시 | 완료 뒤 RUNNING으로 표시 | 완료 뒤 PAUSED{user}로 표시(자동 실행 중이었으면 `mode = mixed`) | 완료 뒤 PAUSED{r}로 표시 + **표현 감시 멈춤**(EC-W2) | 표시된 이유에서 r 제거 — 비면 완료 뒤 원래 모드로, 감시 **다시 걸기**(EC-W2). (v0.2 "무시"는 표현 중 메뉴를 열고 닫으면 완료 뒤 PAUSED{menu}에 갇히는 결함 — 수정 라운드 2) | 정지 → STOPPED | 정지·reset → IDLE | 〃 | 정지 → CLOSED | 무시 |
| **PAUSED** | 무시 | {user} 제거 → 이유 없으면 RUNNING(다른 이유가 남으면 PAUSED 그대로 + `ignored_call` 로그 — v0.4.5 R-α A8) | {user} 제거 → 이유 없으면 STEPPING(남으면 PAUSED 그대로 + `ignored_call`) | 이유 추가 | 이유 제거, 비면 **멈추기 전 모드**로(RUNNING 또는 STEPPING — 시간 기준 다시 잡기, LIM-T3). 없는 이유면 무시 + `ignored_call`(A8) | 정지 → STOPPED | 정지·reset → IDLE | 〃 | 정지 → CLOSED | 무시 |
| **ENDING** | 무시 | 무시 | 무시 | 무시 | 무시 | **연출 건너뛰기** → SUCCEEDED/FAILED + `run_finished`(결과 유지, `run_concluded` 다시 없음 — EC-END2) | 건너뛰기 → `run_finished` → reset → IDLE | 건너뛰기 → `run_finished` → reset → run | 건너뛰기 → `run_finished` → CLOSED(결과는 ENDING 진입 때 이미 확정·저장 요청됨 — EC-END1·2) | 무시 |
| **SUCCEEDED / FAILED / STOPPED** | → IDLE(보드 처음으로, 디버거 지움, 검증) | 무시(`run_without_prepare` — 화면은 항상 prepare 뒤 run) | 〃 | 무시 | 무시 | 무시 | → IDLE | reset → run | → CLOSED | STOPPED = IDLE 칸과 같음(멈춘 자리에서) / SUCCEEDED·FAILED = 자동 reset(g++, restore → IDLE — 떨어진 보코에서 이어 가지 않게, IX-R1) 뒤 IDLE 칸과 같음 |
| **EXPLORED** (v0.4 — 즉시 실행 뒤, Queen D-056 C-3) | → IDLE(보드·틱을 처음으로 restore + sync, 디버거 지움, 검증 — IX-R4: 프로그램 실행은 언제나 처음 상태에서) | 무시(`run_without_prepare` — 화면은 prepare 뒤 run) | 〃 | 무시 | 무시 | 무시 | → IDLE | reset → run | → CLOSED | IDLE 칸과 같음 — 지금 자리·틱에서 이어서(IX-3) |
| **CLOSED** | 무시 | 무시 | 무시 | 무시 | 무시 | 무시 | 무시 | 무시 | 무시 | 무시 |

내부 사건:

| 사건 | 처리 |
|---|---|
| VM `advanced`(보이는 단계) | `node_entered(statement_id, g)`. STEPPING이면 → PAUSED{user}. FOREVER 머리면 목표 확인(EC-G1) |
| VM `command` | `node_entered(statement_id, g)`(명령 단위도 보이는 단계 — §6.5, EC-T11: `move_forward(2)`는 n1, n1) → `command.generation = g` → 상태 WAITING_PRESENTATION으로 **먼저** 바꾸고 → `dispatcher.dispatch()`(§8.1). (v0.4.5 — R-α ⑦·Queen D-058 CR-E1: v0.4.4 표는 `node_entered`를 `advanced`에만 적었다) |
| `command_completed(g', seq', outcome)` | `g' ≠ g` · WAITING이 아님 · **`seq' ≠ 대기 seq`**(EC-SEQ1) 중 하나면 **버림**. 받으면 대기 seq를 비우고(−1) 시간 누적·판정(LIM-T7) → `vm.resume(outcome)` → `failed`면 끝(실패) / 목표 확인(EC-G1) / 표시된 모드로(RUNNING·PAUSED) |
| VM `finished` | `world.evaluate_goals()` → 모두 충족 = 성공(`ended_by=finished`) / 아니면 `goals_not_met` 실패(§6.6) |
| VM `faulted` | 실패(`failure` = VM이 준 것: 한도·범위·무한 반복·내부 오류) |
| 즉시 실행의 끝(v0.4 — `started_by = instant`, Queen D-056 C-3 · 실패 길 v0.4.1 Queen D-057 Q-1 = IX-R6) | VM `finished` 또는 EC-G1 목표 확인에서 모두 충족: 보고서(`exploration = true`, `failure = null`, `ended_by` = `finished`/`goals_met`) → 상태 EXPLORED → 목표가 1개 이상이고 모두 이뤘으면 `exploration_goals_reached(g)` 1회(배너 — IX-R2, Q-E3) → `run_finished(report)`. 목표 미달도 실패가 아니다(`goals_not_met`을 만들지 않는다). **`run_concluded`·`present_outcome` 없음**(성공이 아니고 평가하지 않는다 — IX-4, ARCHITECTURE ST-2). 종료 실패·한도·시간(VM `faulted`·낙하 등)은 보통 실패와 같은 길(ENDING → FAILED, 실패 설명 — IX-R3)이고 그 보고서도 `exploration = true`라 StageManager가 평가하지 않는다(ST-2). `stop()`은 보통과 같다(STOPPED, `exploration = true`) |
| 시간 한도 | 실패(`time_limit`, §7) |
| 표현 감시 시간 초과(EC-W1) | 로그 경고 → `sync_to(world.snapshot())` → 완료로 간주 |
| 결과 연출 감시 시간 초과(EC-W3 — v0.4.5) | ENDING에서 `outcome_presented(g)`가 오지 않은 채 감시 시간을 넘음 → 경고 로그 `outcome_presentation_timeout` → `outcome_presented(g)`와 같은 처리(SUCCEEDED/FAILED + `run_finished` 1회 — EC-END2). §6.8 |
| 끝(성공·실패) | **결과 확정 먼저**(EC-END1): 보고서 작성 → 상태 ENDING → **`run_concluded(report)` 1회**(StageManager가 이 호출 안에서 평가·보상·`save_now`) → 그다음 `dispatcher.present_outcome(success, failure, g)`. (v0.2는 연출 완료 뒤의 `run_finished`에서만 평가가 시작돼 ENDING 중 close·종료 때 성공이 저장되지 않았다 — AR3-004) |
| `outcome_presented(g')` | `g' ≠ g` 또는 ENDING이 아니면 버림. 받으면 SUCCEEDED/FAILED + `run_finished(report)`(화면 알림 — 평가 없음, `run_concluded` 다시 없음) |

**WAITING 완료 때의 이유 집합 — 한 단계 모드**(v0.4.5 — R-α A1·②, Queen D-064): 명령의 표현 완료를 받을 때 **한 단계 모드**(STEPPING에서 명령을 냈거나 WAITING 중 `step()`이 표시됨)이면 이유 집합에 **언제나 `user`를 더한다** — 다른 이유 r(`focus`·`menu`)이 이미 있어도 결과는 PAUSED{r, user}. 그래서 r만 지우는 `resume(r)`(창 포커스 복귀·메뉴 닫기)는 PAUSED{user}에 머물고, 아이가 누르지 않은 한 단계가 저절로 더 가지 않는다(v0.4.4 구현은 r이 있으면 `user`를 넣지 않아 포커스가 돌아오면 한 단계를 더 갔다 — 재현: step → WAITING → `pause(&"focus")` → 표현 완료 → `resume(&"focus")` → tick 5번 → PAUSED·명령 기록 1개). 자동 모드(RUNNING)의 완료는 이유가 있으면 PAUSED{그 이유들}, 없으면 RUNNING.

**결과 확정 규칙 (수정 라운드 2 — AR3-004, Queen QD-12)**

| ID | 규칙 |
|---|---|
| EC-END1 | **ENDING 진입 순서 고정**: ① 보고서 작성(`ended_by`·`failure`·`goal_status`·`final_snapshot` …, §6.11) ② `last_report` 보관, 상태 = ENDING(`state_changed`) ③ **`run_concluded(report)` 1회** — 구독자 StageManager(ARCHITECTURE §5.14.5 ST-1, `StageSession` 중계)가 **같은 호출 안에서** 평가·보상·진행 반영·`SaveManager.save_now(&"stage_success")`까지 끝낸다(동기 — 트리가 멈춰 있어도, 다음 프레임이 오지 않아도 끝난다) ④ `dispatcher.present_outcome(success, failure, g)`. 실패도 같은 순서다(시도 횟수 등) |
| EC-END2 | ENDING을 떠나는 **모든 길**(연출 완료 → `outcome_presented(g)` · `stop()` · `reset()` · `restart()` · `close()` · 앱 종료 요청)은 결과를 바꾸지 않고 `run_concluded`를 **다시 내지 않는다**. 각 길에서 `run_finished`(같은 보고서)는 **정확히 1회** — 연출 완료·stop이면 SUCCEEDED/FAILED와 함께, reset·restart면 reset 전에, close면 CLOSED 전에. 연출을 끊는 길은 `cancel(g)` + `sync_to(final_snapshot)`. 세션을 닫는 중(`StageManager.close_stage()` 안 — T14 ②·T16)에 나온 `run_finished`로 화면이 보상 모달을 열지 않는다(결과는 이미 저장 — 화면 규칙 정본 ARCHITECTURE §5.14.2 T8) |
| EC-END3 | `run_concluded`는 **실행 세대 하나에 최대 1번**(stop으로 끝난 세대는 0번), `run_finished`는 **정확히 1번**. 같은 세대로 두 번 내지 않는 것이 엔진의 보장이고, 같은 확정이 두 번 전달돼도 보상을 한 번만 주는 **시도 ID 멱등**(`"<session_serial>:<generation>"`)은 StageManager 몫이다(ARCHITECTURE §5.14.5 ST-5 정본 — 엔진은 `RunReport.generation`을 채워 준다) |
| EC-END4 | 앱 종료 요청(`NOTIFICATION_WM_CLOSE_REQUEST`)이 ENDING 중에 오면: 결과는 이미 확정·`save_now` 요청됨 → `close()` → SaveManager `flush()` 뒤 종료(QD-12, §6.9). 크래시는 원자적 저장(ADR-0007)이 마지막으로 끝난 쓰기를 남긴다 — 확정이 연출 **앞**이므로 연출 시간(1~2 s, 일시정지 메뉴로 무기한)이 손실 창이 되지 않는다 |
| EC-SEQ1 | **완료 통지의 `(g, seq)` 완전 일치**(수정 라운드 2 — AR3-008): 컨트롤러는 `dispatch()` 직전 그 명령의 `command_seq`를 **대기 seq**로 기억하고, `command_completed`는 `(g, seq)`가 대기 값과 정확히 같을 때 **한 번만** 받는다(받으면 대기 seq = −1 → 같은 완료가 두 번 와도 두 번째는 버림). 디스패처 CD-2가 먼저 거르고 컨트롤러가 한 번 더 거른다(EC-GEN3와 같은 이중 방어). 버린 통지는 경고 로그 1줄 `completion_seq_mismatch g=7 seq=12 pending=13`(세대가 다른 것은 EC-GEN4 디버그 로그) |

### 6.3 Run · Step · Stop · Reset · Restart — 정확한 뜻 (BRIEF 용어집)

| 동작 | 화면에서 | 엔진이 하는 일 | 보드 | 프로그램 | RunReport |
|---|---|---|---|---|---|
| **Run** (실행) | 편집기가 `prepare(PM.duplicate_deep(), world, limits, palette, options)` → 오류 없으면 `run()` | 세대 +1, VM 시작, 프레임마다 예산만큼 진행 | 처음 상태에서 시작(끝난 뒤 다시 누르면 자동으로 처음 자리로 — prepare가 restore) | 그대로(복사본 실행) | 끝날 때 1개, `started_by=run` |
| **Run** (PAUSED에서) | `run()`만(prepare 안 함 — 일시정지 중엔 편집 잠금이라 프로그램이 같다) | 이어서 자동 실행 | 멈춘 자리에서 계속 | 그대로 | 끝날 때 1개, `mode=mixed` |
| **Step** (한 단계) | IDLE·끝 상태: prepare → `step()` / PAUSED: `step()` | 다음 **보이는 단계**(§6.5)까지 진행 후 PAUSED | 한 칸·한 동작만 | 그대로 | 끝날 때 1개, `started_by=step` |
| **Stop** (중지) | `stop()` | 세대 +1, 진행 중 표현 `cancel(이전 g)` + `sync_to(현재 스냅숏)`(3D를 시뮬레이션 결과 자리에 즉시 맞춤), VM 버림 | **멈춘 자리 그대로**. 진행 중이던 명령은 이미 적용됐으므로 그 결과 자리 | 그대로 | `ended_by=stopped`, `failure=null`(실패 아님) |
| **Reset** (초기화) | `reset()` | (실행 중이면 Stop 먼저) 세대 +1, `world.restore(처음)`, `sync_to(처음)`, 디버거 지움 → IDLE | **처음 상태** | 그대로 | 만들지 않음(Stop이 먼저 일어났으면 그 보고서만) |
| **Restart** (재시작) | 편집기가 prepare → `restart()` | `reset()` + `run()` (세대 +2) | 처음에서 다시 | 그대로 | `started_by=restart` |

"블록은 절대 지워지지 않는다": 위 어떤 동작도 ProgramModel을 바꾸지 않는다(REQ-EXEC-012·018). 실행은 항상 복사본이다.

**IDLE 불변식**(v0.4.5 — R-α A2, Queen D-064): IDLE이면 보드 = 처음 상태**이고** 디버거 기록(trace·블록별 실행 번호·발자국·조건 설명·한 단계 정보·마지막 경고)이 비어 있다 — `reset()`뿐 아니라 **`prepare()`도 디버거를 지운다**(`ExecutionDebugger.clear()`). v0.4.4 구현은 prepare가 보드만 되돌려, 화면이 IDLE에서 표시를 지운 다음 프레임에 지난 실행의 발자국·실행 번호를 디버거에서 다시 그렸다(길: FAILED 뒤 오류 있는 프로그램으로 실행 · 일시정지 메뉴 「다시 실행」(오류) · 둘러보기 뒤 실행(오류)). 화면은 IDLE을 보면 실행 표시(강조·번호·발자국·꼬리표·변수 값·실패 패널·「살펴볼 것 n」)를 모두 지운다(화면 몫 — 조립 시험이 위 세 길을 본다). IDLE의 목표 진행 질의는 그 보드의 처음 상태 값이다(§9.6 `get_goal_status()`).

### 6.4 실행 세대(generation)로 늦은 콜백 버리기

| ID | 규칙 |
|---|---|
| EC-GEN1 | `g`는 세션 동안 단조 증가하는 정수. **올리는 때**: 실행 시작(run·step 시작·`instant_run`), stop, reset, close (restart = 2번). **호출의 몫**(v0.4.5 — R-α ⑤·Queen D-058 Q-E2): 어느 상태에서 불러도 그 호출의 몫만큼만 오른다 — 실행 중 `reset` = 정지(+1) 뒤 처음으로(추가 없음), 실행 중 `close` = 정지(+1) 뒤 CLOSED, `restart` = 정지 또는 reset(+1) + run(+1) = **+2**. **ENDING의 `stop`은 세대 그대로**(EC-END2 — `cancel(g)` + `sync_to(final_snapshot)`만, 연출 건너뛰기), ENDING의 reset·restart·close는 건너뛰기 → `run_finished` → 각자 몫(+1 / +2 / +1). 무시되는 호출(§6.2 "무시")은 올리지 않는다 |
| EC-GEN2 | 올릴 때마다 `dispatcher.set_generation(g)` 후 `dispatcher.cancel(g−1)` — 표현 계층은 그 세대 이하의 트윈을 죽이고 **완료 신호를 보내지 않는다**(AR §5.3 계약) |
| EC-GEN3 | 모든 `Command`·`present()`·`present_outcome()`·`node_entered`에 `g`가 붙는다. 완료 통지의 `g`가 현재와 다르면 디스패처가 먼저 버리고, 컨트롤러도 한 번 더 확인한다(이중 방어) |
| EC-GEN4 | 버린 통지는 디버그 로그 1줄(`late_callback_dropped g=7 seq=12`) — 오류가 아니다 |
| EC-GEN5 | 같은 방식을 표현 감시 타이머·성공 연출 완료에도 쓴다(타이머는 시작할 때의 `g`를 기억) |

아이가 Stop·Reset·Run을 마구 눌러도 화면이 꼬이지 않는 이유가 이것이다(AR §14).

### 6.5 "보이는 단계"와 블록 강조 (REQ-EXEC-013·014, PRD I-16 확정)

- **한 단계(Step) = 문장 블록 1개 진입 또는 단위 명령 1개.** 구체적으로 StepResult `visible = true`인 단계: `phase ∈ {stmt, loop_head, unit}`. 식 노드(`phase = expr` — 감지·계산)는 그 식을 품은 문장의 단계에 포함된다.
  - `move_forward(3)` → Step 3번(한 칸씩, 블록 위에 "2/3").
  - `if (앞이 막혔나?)` → Step 1번(감지와 판단을 함께 — 설명 패널에 "앞이 막혔나? → 아니요 → 건너뛰어").
  - `repeat_times(3)` → 머리 방문이 단계(시작·2번째·3번째·끝: "1/3" … "끝").
  - 함수에서 돌아오기는 단계가 아니다(강조가 바로 다음 블록으로).
- 명령 단계는 **애니메이션이 끝난 뒤** PAUSED가 된다(아이는 보코가 한 칸 다 걸은 것을 본 뒤 다음을 누른다).
- 강조할 블록 = `StepResult.statement_id`. REQ-EXEC-014 테스트는 `node_entered`의 ID == `vm.get_current_statement_id()`를 확인한다(AMP-2).
- **DET-4**에 따라 Step만 눌러 끝까지 간 결과 == Run 결과(같은 VM·같은 명령열).

### 6.6 목표 판정과 끝내기

| ID | 규칙 |
|---|---|
| EC-G1 | **중간 목표 확인**: (VM이 `repeat_forever` 안 ∨ 스테이지 `goals.evaluate = on_goals_met`)이면 ① 명령 결과(`ok`·`blocked`) 직후 ② FOREVER 머리 단계 직후에 `world.evaluate_goals()` — **목표가 1개 이상이고** 모두 충족이면 성공으로 끝(`ended_by = goals_met`). 그 밖에는 중간 확인을 하지 않는다. (v0.4.5 — Queen D-058 Q-E3, P3-E N-E11: 빈 목록의 "모두 충족"을 참으로 두면 목표 없는 대본에서 `repeat_forever`가 첫 명령에 끝난다. 실제 스테이지는 목표 ≥ 1 — DM §7.5. 같은 규칙: 즉시 실행 배너 IX-R2, `sense_goal` `goals_met` §8.3) |
| EC-G2 | **프로그램 끝**(VM `finished`): 목표 모두 충족 → 성공(`ended_by=finished`) / 하나라도 미달 → `FailureInfo(goals_not_met)`(만드는 곳: `StageEvaluator.goals_not_met_failure(goal_status, snapshot)` 정적 함수 — DM §10.6의 "StageEvaluator"), `ended_by=finished` + `failure` 있음. 그 함수가 비워 둔 "어느 블록·몇 번째 명령"은 컨트롤러가 채운다: `node_id` = 마지막 보이는 단계의 문장, `command_seq` = 마지막으로 디스패치한 명령(없으면 −1)(v0.4.5 — Queen D-061 CR-G4, §10.3). 목표가 0개면(ScriptedWorld 기본 — §13.0) 끝 = 성공 |
| EC-G3 | 종료 실패(낙하·연료·컨베이어 고리·한도·범위·무한 반복)는 목표보다 먼저: 실패한 명령에서 목표 확인을 하지 않는다 |
| EC-G4 | `goals.evaluate` 기본값 **`on_program_end` 유지**(U-DM-12 확정) — "목적지에서 멈추는 것까지가 프로그램"을 가르친다. 앞쪽 튜토리얼처럼 너그럽게 할 스테이지는 GAME_DESIGN이 `on_goals_met`를 고른다 |
| EC-G5 | `prepare()`는 `options.goal_evaluate`(스테이지의 `goals.evaluate`)를 받는다 — 선택 인수 `options: RunOptions = null`(AMP-5 — AR v0.3 §5.11에 반영됨) |
| EC-G6 | **보드를 바꾸는 길은 실행뿐**(REQ-PLAY-002): 퍼즐 모드의 보드 상태는 `ExecutionController`가 돌린 프로그램의 명령(`CommandDispatcher` → `apply_command`)으로만 바뀐다. 화면·입력이 보코를 직접 움직이는 API는 없다(키보드 이동은 탐험 모드 전용 — D-004). 성공(StageResult `success`)은 Run·Step·Restart 실행에서만 나오고, 즉시 실행(채택 시)은 목표를 이뤄도 성공이 아니다(§11 IX-R2) |
| EC-G7 | **목표 판정 시점과 틱**(DM §6.3 TP-4): 프로그램이 끝나면(또는 `goals_met`으로 끝나면) 틱이 더 넘어가지 않는다 — 끝난 뒤 구름이 사라질 차례여도 보코는 떨어지지 않고, 목표는 끝난 순간의 상태로 판정한다. 성공·실패 연출(ENDING) 동안에도 틱은 오르지 않는다 |

### 6.7 `tick(delta)` — 프레임 예산 루프 (재귀 없음)

```text
tick(delta):                                    # PuzzleStage._process 가 매 프레임 호출 (delta는 시간 판정에 안 씀 — LIM-T0)
  상태 ∉ {RUNNING, STEPPING, WAITING_PRESENTATION, ENDING} → return
  ENDING → 결과 연출 감시 누적·확인(EC-W3 — v0.4.5)만, return    # 시간 한도 누적은 없다(LIM-T3)
  시간 누적(§7.3: ClockPort 경과, 한 번에 최대 250 ms, 1배속 환산) → max_run_ms 넘으면 실패(time_limit), return
  WAITING_PRESENTATION → 감시 누적·확인(EC-W1·W2 — 일시정지 이유가 있으면 세지 않음)만, return
  budget = limits.frame_step_budget
  cap = limits.frame_time_cap_ms; t0 = clock.now_msec()   # v0.4.5 C6-4 — cap 0 = 시간 상한 없음
  while budget > 0 and 상태 ∈ {RUNNING, STEPPING}:
      if cap > 0 and clock.now_msec() − t0 ≥ cap: break   # 이 tick을 끝냄 — 상태·VM 그대로, 다음 프레임에 이어 감
      budget -= 1
      r = vm.step(); debugger.on_step(r, vm)
      advanced  → 보이면 node_entered; FOREVER 머리면 EC-G1; STEPPING이고 보이면 PAUSED, break
      command   → 상태 = WAITING_PRESENTATION; dispatcher.dispatch(r.command, world)
                  (InstantPresenter처럼 같은 호출 안에서 완료되면 상태가 이미 RUNNING으로 돌아와 있고
                   while 조건이 그대로 이어 간다 — 재귀가 아니라 루프)
      finished  → EC-G2, break
      faulted   → 실패, break
```

- 프레임마다 최대 `frame_step_budget` 단계(기본 200 — 시제품 실측 1.1~1.2 ms는 작은 보드 기준이고, 제품 VM은 최악 보드에서 이 예산으로 109.6 ms가 될 수 있다 — §5.12 Phase 3 실측) **그리고** 최대 `frame_time_cap_ms`(아래) — 둘 중 먼저 닿는 쪽에서 그 프레임의 VM 진행을 끝낸다. 명령 없는 긴 계산·무한 반복에서도 화면이 멈추지 않는다(REQ-EXEC-020).
- 보드의 `tick`(D-031)과 이 `tick(delta)`는 **다른 것**이다: 보드 틱은 단위 명령 수로만 오르고(§8.2 SIM-G1) 프레임·실제 시간·속도와 무관하다 — 그래서 HeadlessRunner·Step·Run이 같은 구름 박자를 본다(DET-4).
- 화면 없는 실행: **HeadlessRunner**(application, §6.12)는 제품 코드 `InstantPresenter` + `VirtualClock`(application — AR v0.3 §3.2, QD-1)으로 이 `tick()`을 루프에서 부른다. 단위 테스트는 같은 `InstantPresenter`에 `tests/support/`의 `FakeClock` 또는 `RecordingPresenter`를 끼운다(AR §4.5) — 어느 쪽이든 같은 코드 경로.
- **시간 상한 병행 — 채택**(v0.4.5 — Queen D-065 C6-4·Q2 (a), D-064 결함 M1 필수, PERFORMANCE_PLAN AP-PP-3): `ExecutionLimits.frame_time_cap_ms: float`(**제품 기본 2.0**, 0 = 끔). 한 `tick()`의 VM 루프가 루프 시작부터 `ClockPort`로 잰 경과가 상한 이상이면 그 tick을 끝낸다 — 상태(RUNNING·STEPPING)와 VM 스택은 그대로라 다음 프레임에 이어 간다. VM 진행은 `step()` 호출 순서로만 정해지므로 결과·명령열·단계 순서는 바뀌지 않는다(DET-4). 시간원은 LIM-T0의 **같은 `ClockPort`**(따로 실시간 시계를 두지 않는다 — Q2 (a)). `now_msec()`는 1 ms 해상도라 실제로 끊기는 경과는 상한 이상·상한 + 1 ms 미만이다. **headless 경로는 0(끔)**: HeadlessRunner(§6.12)는 받은 한도의 사본에 `frame_time_cap_ms = 0`을 넣어 실행한다 — `VirtualClock`은 `InstantPresenter`가 명령마다 명목 표현 시간(600 ms~ — LIM-T6)만큼 tick 안에서 앞당기므로, 켜 두면 명령마다 tick이 끊겨 루프 수·LIM-T8 누적·EC-T38·IT-CE 기대가 바뀐다. 시험이 시계를 앞당기는 `InstantPresenter`로 컨트롤러를 직접 조립할 때도 0을 넣는다. `FakeClock` 시험은 tick 안에서 시계가 가지 않아 영향이 없다. 값은 **Core 기본만** — 스테이지 `execution_limits`의 필드가 아니다(DM §7.11 — 모듈 JSON으로 덮어쓰지 않음, `ExecutionLimits.merge`가 다루지 않는다). 측정(전·후, v0.4.6 — P3-K): 최악 보드 명령 없는 반복 프레임 109.6 → 1.42 ms(§5.12 Phase 3 고친 뒤 행)

### 6.8 표현 대기 감시 (EC-W1 · EC-W2 · EC-W3)

| ID | 규칙 |
|---|---|
| EC-W1 | WAITING_PRESENTATION에서 쌓은 **감시 시간**이 `max(8000, 8000 / speed)` ms를 넘으면(애니메이션 하나는 1배속 0.3~0.8 s — UI_UX_SPEC, 명목 상한 LIM-T6) 표현 계층 고장으로 보고: 로그 경고 `presentation_timeout` → `sync_to(world.snapshot())` → 저장해 둔 결과로 완료 처리. 화면이 영원히 멈추는 일을 막는다. `presenter.is_alive() == false`이면 디스패처가 기다리지 않고 즉시 완료시킨다(§8.1 CD-3) |
| EC-W2 | **감시 시간 = 시간 한도와 같은 "잘린 dt 누적"**(수정 라운드 2 — AR3-003, Queen QD-11): `tick()`마다 `ClockPort` 경과(LIM-T0)를 **250 ms로 잘라**(LIM-T2) 더한다 — 속도를 곱하지 않은 실제 시간(문턱값 쪽이 `8000 / speed`로 속도를 반영). **일시정지 이유가 하나라도 있으면 세지 않는다**: `pause(r)`가 감시를 멈추고(WAITING 중 `pause`도 — §6.2 표), 이유가 모두 지워지는 `resume`이 감시를 **0부터 다시 건다**(기준 시각도 다시 잡음). 트리가 멈추면 `tick()`이 불리지 않으므로 그 동안도 쌓이지 않는다. 그래서 일시정지 메뉴를 오래 열어 두어도 닫은 뒤 거짓 `presentation_timeout`·순간 이동(`sync_to`)이 나지 않는다(v0.2는 "실시간"이라 메뉴 8 s 뒤 재개 즉시 시간 초과 — AR3-003). 감시 타이머는 시작할 때의 `g`를 기억한다(EC-GEN5) |
| EC-W3 | **결과 연출 감시**(v0.4.5 — Queen D-065 C6-3, R-β B12): ENDING에 들어갈 때(EC-END1 ④ `present_outcome` 직후) EC-W1과 **같은 감시**를 건다 — 문턱 `max(8000, 8000 / speed)` ms, `tick()`마다 `ClockPort` 경과를 250 ms로 잘라 더하고(EC-W2와 같은 "잘린 dt 누적"), 일시정지 이유가 있으면 세지 않는다(트리 일시정지 중에는 `tick()`이 불리지 않아 쌓이지 않는다). 넘으면 표현 계층 고장으로 보고: 경고 로그 `outcome_presentation_timeout` → `outcome_presented(g)`와 **같은 처리**(SUCCEEDED/FAILED + `run_finished` 정확히 1회 — EC-END2·3, 결과는 ENDING 진입 때 이미 확정). 그 뒤 늦게 온 진짜 `outcome_presented(g)`는 ENDING이 아니므로 버린다(§6.2 내부 사건). 감시는 시작할 때의 `g`를 기억한다(EC-GEN5). v0.4.4까지는 결과 연출 완료 신호가 오지 않으면(살아 있지만 완료를 보내지 않는 표현기) ENDING에 머물렀다 — CD-3은 `is_alive() == false`만 즉시 완료하고 EC-W1은 명령 완료만 지켰다 |

### 6.9 실행 중 게임 상태 변화 처리 (원문 §5.3 "안전하게 처리", REQ-EXEC-022)

| 상황 | 감지(누가) | 엔진 처리 | 아이가 보는 것 |
|---|---|---|---|
| 일시정지 메뉴 열기 | Esc·일시정지 버튼 → GameManager `set_overlay(PAUSED, true)`(T14) → `overlay_changed(PAUSED, true)` | 퍼즐 화면이 `pause(&"menu")`(VM 정지 + 표현 감시 멈춤 — EC-W2). **트리 일시정지(`get_tree().paused = true`, 트윈도 멈춤)는 GameManager 소유**(QD-11) — 트리에 적용하는 코드는 `Main` 하나(ARCHITECTURE §5.14.2 GM-7, 계층 검사 R-18), 노드별 `process_mode`는 §7.1 표 정본. 퍼즐 화면·실행 엔진은 트리 일시정지를 켜고 끄지 않는다 | 모든 게 그 자리에서 멈춤 |
| 일시정지 메뉴 닫기 | GameManager `set_overlay(PAUSED, false)` → `overlay_changed(PAUSED, false)` | 트리 해제(GameManager 쪽) + 퍼즐 화면이 `resume(&"menu")` → 멈추기 전 모드로. 시간 누적·표현 감시는 기준 시각을 다시 잡고 이어 간다(멈춘 시간 빼기 — LIM-T3, EC-W2). 표현 중에 열고 닫아도 WAITING의 `resume`이 이유를 지운다(§6.2 표 — PAUSED{menu}에 갇히지 않음) | 하던 대로 계속 |
| 메뉴 "다시 실행"(Restart) / "처음 자리로"(Reset) | 〃 | `restart()` / `reset()` | |
| 메뉴 "섬으로 돌아가기"·"월드맵"·"메인 메뉴" | GameManager 흐름 호출(T5·T11·T12·T16) | **순서 고정(T14, QD-11)**: ① 일시정지 오버레이 닫기 ② `StageManager.close_stage()` → **`stop()` → `close()`**(RUNNING·STEPPING·WAITING·PAUSED면 stop 보고서 1개 / ENDING이면 결과는 이미 확정 — 보고서 추가 없음, EC-END2) → 초안 저장 ③ **트리 일시정지 해제** ④ `SceneManager.request()` → 씬 해제. `stop()`·`close()`는 동기라 트리가 멈춘 채 불려도 끝난다(프레임을 기다리지 않음). ③ 뒤에 오는 `overlay_changed(PAUSED, false)` → `resume(&"menu")`는 CLOSED에서 무시. 해제 뒤 늦은 콜백은 세대·`is_alive()`로 버림 | 장면 전환(로딩 화면에서 멈추지 않음 — AR3-003) |
| 창 포커스 잃음·최소화 | PuzzleStage `NOTIFICATION_APPLICATION_FOCUS_OUT` | 설정 `auto_pause_on_focus_loss`(기본 true)면 `pause(&"focus")`, 돌아오면 `resume(&"focus")`. false면 계속(시간은 1배속 환산이라 불이익 없음) | 돌아오면 이어서 |
| 스테이지 이탈(뒤로 버튼) | StageManager | `stop()` → `close()`(위와 같은 규칙, 트리 일시정지 없음) | |
| 앱 종료 요청 | `NOTIFICATION_WM_CLOSE_REQUEST` → GameManager `request_quit()` | `close()` → 초안·진행 동기 저장(SaveManager `flush()`) → 종료. ENDING 중이면 결과는 진입 때 이미 확정·저장 요청됨(EC-END4, QD-12) | |
| 저장(디바운스·성공 직후) | SaveManager | 실행 상태는 저장하지 않는다. 초안 = **편집 중인 ProgramModel**(실행 복사본 아님) | 영향 없음 |
| 언어 바꾸기 | LocalizationManager | 영향 없음(엔진은 키만 다룸). 열린 설명 문구는 다시 번역 | 글자만 바뀜 |
| 속도 바꾸기 | 설정·속도 버튼 | `set_speed(m)` 즉시(0.5~3.0으로 자름) → 다음 트윈부터 | 빨라지거나 느려짐 |
| 창 크기·UI 배율 변경 | 표현 | 영향 없음 | |
| 실행 중 힌트 열기 | 힌트 버튼 | 허용, 실행 계속(3단계 "흐린 블록"은 겹쳐 그리기일 뿐 편집 아님) | 힌트 말풍선 |
| 실행 중 블록 끌기·편집 | BlockEditor | 거부(`edit_locked`, §3.5) + 안내 "멈추고 고쳐 볼까?"(버튼 = `stop()`) | 블록이 제자리로 |
| 버튼 연타(Run·Step·Stop·Reset) | — | §6.2 표 그대로(무시·모드 전환·멱등) + 세대 보호 | 꼬이지 않음 |
| 표현 노드가 먼저 사라짐 | 어댑터 `is_alive() == false` | 디스패처가 즉시 완료 처리 + 로그(CD-3) | — |
| 실행 중 모듈 목록 변경 | — | v1 없음(모듈은 부팅 때만, AR §6.6) | — |

### 6.10 공개 API (= ARCHITECTURE v0.5 §5.11 — 정본은 AR, 이 블록은 같은 시그니처를 옮긴 것)

v0.1이 제안한 추가분(AMP-4~7)은 모두 AR v0.3 §5.11에 반영됐다. 아래 주석의 AMP 번호는 출처 표시다.

```gdscript
# core/application/coding/execution_controller.gd
class_name ExecutionController
extends RefCounted
enum State { IDLE, RUNNING, STEPPING, PAUSED, WAITING_PRESENTATION, ENDING, SUCCEEDED, FAILED, STOPPED, CLOSED, EXPLORED }  # AMP-4 · EXPLORED v0.4(맨 뒤 — C-3)
signal state_changed(state: State)
signal node_entered(node_id: String, generation: int)
signal run_started(generation: int, started_by: StringName)   # AMP-7 — stats.runs_total(Stop한 실행도 셈)
signal run_concluded(report: RunReport)   # 수정 라운드 2(QD-12) — ENDING 진입 즉시 1회, 결과 확정(StageManager 평가·보상·저장)
signal run_finished(report: RunReport)    # 화면용 끝 알림 — 세대마다 1회(연출 뒤·건너뛰기·stop). 평가에 쓰지 않는다
signal exploration_goals_reached(generation: int)   # v0.4(C-3) 즉시 실행이 모든 목표를 이룬 채 끝남 — 배너(IX-R2), 성공 아님
func _init(registry: BlockRegistry, dispatcher: CommandDispatcher, debugger: ExecutionDebugger, clock: ClockPort) -> void: ...
func prepare(program: ProgramModel, world: ProgramWorldPort, limits: ExecutionLimits, palette: PaletteSpec,
		options: RunOptions = null) -> Array[ValidationIssue]: ...          # options: AMP-5
func run() -> void: ...
func step() -> void: ...
func pause(reason: StringName = &"user") -> void: ...                     # reason: AMP-6
func resume(reason: StringName = &"user") -> void: ...
func stop() -> void: ...
func reset() -> void: ...
func restart() -> void: ...
func instant_run(program: ProgramModel) -> Array[ValidationIssue]: ...     # v0.4(C-3) 즉시 실행 §11 — 전이 §6.2
func replay(program: ProgramModel) -> Array[ValidationIssue]: ...          # v0.4.10(P6 — 다시 보여 주기, AR v0.9.18 §5.11과 같음) — 11.3절 끝
func close() -> void: ...                                                  # AMP-7
func tick(delta: float) -> void: ...
func get_generation() -> int: ...
func get_state() -> State: ...
func get_last_report() -> RunReport: ...                                   # AMP-7
func is_editing_locked() -> bool: ...                                      # §3.5, AMP-7
func get_next_statement_id() -> String: ...                               # v0.4.12 — PAUSED에서만 VM의 peek_next_statement_id(그 밖 "")
func set_speed(multiplier: float) -> void: ...
## v0.4.5(Queen D-058 CR-E4 · D-061 CR-G2 — P3-E N-E14·P3-G N-G08, 더하기만 — 생성자 계약 불변. AR v0.9.9 §5.11과 같음)
var logger: BokoLog                    # 선택 — ignored_call·late_callback_dropped(debug), completion_seq_mismatch·presentation_timeout·outcome_presentation_timeout(warn)
var allow_experimental: bool = false   # 실험 블록 검증 허용 = 디버그 빌드(ValidationContext.allow_experimental) — 세션(StageSession)이 컨트롤러를 만들 때 넣는다
func get_normalized_run_ms() -> float: ...   # 지금 실행의 1배속 환산 누적(LIM-T4 — max_run_ms와 비교하는 값). 진단·시험

# core/application/coding/run_options.gd (AMP-5)
class_name RunOptions
extends RefCounted
var goal_evaluate: StringName = &"on_program_end"   # 스테이지 goals.evaluate
```

- `RunReport.started_by = restart`는 `restart()`가 세션 안에 기억해 두는 내부 값이다(공개 옵션 아님 — v0.1의 `RunOptions.started_by_override`는 AR v0.3 계약에 맞춰 뺐다).
- `run_started(generation, started_by)`는 실행이 시작될 때마다 1회(Run·Step 시작·Restart — 즉시 실행·다시 보여 주기는 내지 않는다, 11.3절). Stop으로 끝난 실행도 세므로 `stats.runs_total`의 출처다(§12.3). EventManager 이벤트가 아니다(ADR-0009 개정).

### 6.11 RunReport 작성 (DM §10.8 필드 그대로)

| 필드 | 산출 |
|---|---|
| `generation` | 그 실행의 `g` — StageManager 시도 ID(보상 멱등)의 재료(EC-END3) |
| `ended_by` | `finished`(VM 끝 — 성공이든 `goals_not_met`이든) · `failed`(종료 실패·한도) · `stopped` · `goals_met`(EC-G1) |
| `failure` | 종료 실패 FailureInfo 또는 `goals_not_met`. stopped·성공이면 null |
| `warnings` | 실행 중 나온 비종료 경고 전부(`blocked`·`too_high`·`interacted_nothing`·`door_locked`), 순서대로 |
| `blocks_used` | `prepare()` 때의 프로그램 복사본으로 계산(§12, DM §5.6) |
| `commands_executed` | VM이 발행한 단위 명령 수(막힘 1회 포함, 막힘 뒤 건너뛴 단위 제외) |
| `steps_executed` | VM 세는 단계 수 |
| `trace` | 디버거 기록(§9.2, 상한 2,000) |
| `goal_status` | 끝 시점 `world.evaluate_goals()` |
| `final_snapshot` | 끝 시점 `world.snapshot()` |
| `duration_ms` | 실제 경과(일시정지 제외). 한도 판정은 별도의 1배속 환산 값(§7.3). 보고서는 **ENDING 진입 때** 만들므로(EC-END1) 결과 연출 시간은 들어가지 않는다 |
| `mode` | `run`만 · `step`만 · 둘 다 `mixed` |
| `started_by` | `run` · `step` · `restart` · `instant`(v0.4 — 즉시 실행 §11, DATA_MODEL v0.7.4 §10.8) · `replay`(v0.4.10 — 다시 보여 주기 11.3절 끝, DATA_MODEL v0.7.16 §10.8) |
| `exploration` | 즉시 실행 보고서면 `true`(그 밖 `false`) — StageManager는 평가·시도 횟수·`runs_total`에 쓰지 않는다(IX-4, ARCHITECTURE ST-2) |

### 6.12 HeadlessRunner — 화면 없이 끝까지 실행 (application, 제품 코드)

| 항목 | 내용 |
|---|---|
| 위치 | **`core/application/coding/headless_runner.gd`(application)** — ExecutionController(application)를 조립하므로 domain에 둘 수 없다(AR v0.3 §3.2, INTEGRATION_LOG INT-1, ADR-0004 개정) |
| 시그니처 | `_init(blocks: BlockRegistry, mechanics: MechanicRegistry)`(v0.4 — Queen D-056 C-7, AR v0.9.5 §5.11. 상속할 수 있다 — 테스트 대역은 상속, MODULE_SYSTEM MT-119) · `run(stage: StageDefinition, program: ProgramModel, limits: ExecutionLimits) -> RunReport`(AR §3.2 정본, MODULE_SYSTEM §3.7이 호출) |
| 조립 | 실제 화면과 **같은** `BlockRegistry` · `ProgramValidator` · `ProgramInterpreter` · `CommandDispatcher` · `BoardSimulation` · `ExecutionController` 경로. 표현 = `InstantPresenter`(`CommandPresenterPort` 구현, `present()` 안에서 바로 완료 — v0.4.1 Queen D-057 CR-6: 생성자 `_init(clock: VirtualClock = null)`(null = 시계를 앞당기지 않음 — 단위 시험), 명목 시간 `static present_nominal_ms(events) -> int`, 시그니처 AR §5.11), 시계 = `VirtualClock`(`ClockPort` 구현, OS 시간 없음 → 시간 한도까지 결정적). **시계 진행(수정 라운드 2 — AR3-009, LIM-T6·T7)**: ① `tick()` 루프마다 `advance(100)`(30 FPS 한 프레임 33 ms × 최고 속도 3.0 — 명령 없는 계산 프레임의 화면 쪽 상한) ② `InstantPresenter`가 `present(events, g, seq)`마다 완료 신호 **직전**에 `advance(PRESENT_NOMINAL_MS(events))`(LIM-T6 명목 1배속 표현 시간). v0.2의 "루프마다 `advance(16)`"은 한 `tick()`에 명령 수십 개가 지나가도 16 ms만 올라 화면보다 시간이 느리게 흘렀다 |
| 성격 | **`InstantPresenter`·`VirtualClock`은 제품 코드**(`core/application/coding/instant_presenter.gd`·`virtual_clock.gd`)다 — 테스트 대역(Mock)이 아니다(QD-1, R2-003). CLI 모듈 검증기·`StageSolutionChecker`·CI 기준 해답 검사(D-021, REQ-TEST-902)가 쓰고, 이들은 테스트 폴더 코드를 쓸 수 없다. 단위 테스트도 이 둘을 그대로 쓸 수 있다 |
| 진행 | `prepare()` → `run()` → 상태가 끝(SUCCEEDED·FAILED·STOPPED)이 될 때까지 `tick(0.016)` 반복(각 반복 전 `VirtualClock.advance(100)`, 명령마다 위 ②) → `get_last_report()`. 구름 박자(보드 `tick`)는 명령 수로만 정해지므로 화면 실행과 같은 이벤트열·틱 열을 낸다(DET-4, REQ-EXEC-904). 한도는 받은 값의 사본에 **`frame_time_cap_ms = 0`**(v0.4.5 — C6-4, §6.7: `VirtualClock`이 tick 안에서 앞당겨지므로 끈다 — 결과·루프 수·EC-T38 기대 불변) |
| 실행할 수 없을 때 (v0.4.5 — Queen D-058 CR-E6, P3-E N-E07) | 시그니처가 `RunReport`라 null 대신 보고서를 돌려준다: `ended_by = failed`, `failure.code = internal_error`, `failure.details` = `program_missing`(프로그램 없음) \| `world_unavailable: <이유>`(월드를 못 만듦) \| `program_invalid: <첫 오류 코드>`(검증 오류) \| `not_started`(run 뒤에도 IDLE). 모듈 검증기는 기준 해답을 먼저 `ProgramValidator`로 검사하므로(MODULE_SYSTEM §3.7 ②) 정상 흐름에서 `program_invalid`는 나오지 않는다 |
| 상속 지점 (v0.4.5 — CR-E4) | `_make_world(stage: StageDefinition) -> Result`(ok → value = `ProgramWorldPort`, 기본 = `BoardSimulation.from_stage(stage, mechanics)`) — 테스트 대역(MODULE_SYSTEM MT-119)이 덮어쓴다. AR §5.11 |
| 시간 한도 보증 (LIM-T8) | headless의 1배속 환산 누적은 같은 프로그램의 **화면 누적 이상**이다(LIM-T8 조건: 표현이 LIM-T6 표 안에서 완료 신호를 보내고, 화면 ≥ 30 FPS, 속도 ≤ 3.0). 그래서 기준 해답이 headless에서 `time_limit` 없이 성공하면 게임에서도 `time_limit`으로 실패하지 않는다 — 스테이지가 `max_run_ms`를 너무 낮게 덮어쓰면 CI가 `STAGE_SOLUTION_FAILED`(`failure_code = time_limit`, MODULE_SYSTEM §3.7)로 잡는다(새 검증 코드 불필요). 보증의 화면 쪽 전제(LIM-T6 표)는 TEST_PLAN IT-CE-14가, 두 누적의 대소는 IT-CE-15가 확인 |
| 보고 표기 | 통과 기록에 경로를 적는다: "headless 경로(`InstantPresenter`·`VirtualClock`) 통과"와 "창 모드 실제 표현(`BoardPresenterAdapter`) 통과"를 구분(R2-003 제안, TEST_PLAN §1.4) |

> **어린이 관점 확인**: 멈춤(Stop)은 "그 자리에서 얼음", 초기화(Reset)는 "처음 자리로", 재시작(Restart)은 "처음부터 다시 달리기"로 셋이 분명히 다르고, 어떤 버튼도 만든 블록을 지우지 않는다. 다른 창을 보다 와도 보코가 기다리고 있다. 구름 박자도 "처음 자리로"를 누르면 박자 0으로 돌아간다(Reset이 틱을 0으로 restore).

## 7. 안전 한도 — 최대 스텝 · 명령 · 호출 깊이 · 실행 시간 · 취소

관련 REQ: EXEC-019·020·021·903, PROC-135, PERF(프레임 시간) / 데이터: DM §7.11 ExecutionLimits(**값을 여기서 확정**, U-DM-13) / ADR-0013

### 7.1 기본값·상한·스테이지 덮어쓰기 (LIM-1)

| 필드 | Core 기본(확정) | Core 상한 | 스테이지 덮어쓰기 | 근거 |
|---|---|---|---|---|
| `max_steps` | **10000** (DM 제안 5000에서 올림) | 20000 | 1 ~ 상한 | 시제품 미로: 명령당 5.2단계. 함수·변수가 많은 W4 프로그램은 명령당 10~15단계로 추정 → 300명령 × 15 = 4500이 5000에 너무 가깝다. 10000단계 비용 ≈ 31~60 ms CPU(§5.12), 200단계/프레임으로 나누면 **1초 안**(50프레임)에 끝난다 |
| `max_commands` | **300** | 1000 | 1 ~ 상한 | 큰 보드(16×16)의 긴 해답도 100~200명령(추정). 300명령 × 1배속 0.45 s ≈ 2분 15초 |
| `max_call_depth` | **16** | 32 | 1 ~ 상한 | 재귀가 검증에서 막히므로 정상 깊이 ≤ 함수 수(8). 16은 방어용(시제품 T5) |
| `max_run_ms` | **240000** (1배속 환산, §7.3) | 600000 | 1000 ~ 상한 | 300명령 × 0.6 s(가장 긴 애니메이션 가정) = 180 s + 여유. 실제로는 `max_commands`가 먼저 걸리므로 **마지막 방어선** |
| `frame_step_budget` | **200** | 2000 | 10 ~ 상한 | M4 실측 1.1~1.2 ms/프레임(시제품·작은 보드). 저사양 3~5배 가정 시 3.5~6 ms(추정) — PERFORMANCE_PLAN이 실기기로 낮출 수 있다. 제품 VM 최악 보드에서는 이 예산으로 프레임을 묶지 못한다(§5.12 Phase 3 실측) → 아래 시간 상한이 함께 묶는다 |
| `frame_time_cap_ms` (v0.4.5 — Queen D-065 C6-4) | **2.0** ms(float, 0 = 끔) | — | **없음** — Core 기본만(스테이지 `execution_limits`의 필드가 아니다, DM §7.11) | 한 `tick()` 안 VM 실행 시간 상한(§6.7). HeadlessRunner 경로는 0(§6.12 — `VirtualClock`). D-064 결함 M1(최악 보드 109.6 ms/프레임)의 필수 고침 |

- 병합: `ExecutionLimits.merge(core_defaults, stage.execution_limits) -> Result` — 상한 초과·범위 밖이면 오류(모듈 검증이 먼저 잡음, MODULE_SYSTEM). 빠진 필드는 Core 기본.
- 덮어쓸 수 **없는** Core 상수(LIM-2 — 코드 상수 `ExecutionLimits.MAX_NODES`·`MAX_DEPTH`·`MAX_FUNCTIONS`·`MAX_VARIABLES`·`TRACE_MAX`·`INT_MIN`·`INT_MAX`·`WATCHDOG_MIN_MS`, DM §7.11): 무한 반복 감지 항상 켬(§5.9), 표현 감시 `max(8000, 8000/speed)` ms(§6.8), **명목 1배속 표현 시간 표 600·1500·+500·+100 ms와 headless 프레임 100 ms**(§7.3 LIM-T6·T8, 수정 라운드 2), 실행 기록 2,000개(DM §10.8), 프로그램 노드 300·깊이 12·함수 8·변수 8(DM §1.5), 정수 범위 ±9999.
- **GAME_DESIGN 권고**: 긴 무한 반복(순환이 아니라 감지되지 않는 것 — 예: 변수를 계속 키우며 벽에 부딪히기)을 오래 지켜보지 않게, 스테이지 `max_commands`를 `max(50, 3 × par.commands)` 정도로 줄이는 것을 권한다(기준 해답이 한도 안인지는 D-021 자동 검증이 확인).

### 7.2 한도에 닿았을 때

| 한도 | 판정 위치 | FailureInfo `code` | `node_id`(아이에게 강조할 블록) | 보드 |
|---|---|---|---|---|
| 단계 | VM 세는 단계 직전(VM-L1) | `step_limit` | 그 노드를 품은 **가장 안쪽 반복 블록**(없으면 그 노드) — "여기서 너무 오래 돌았어" | 보코 "어질어질" |
| 명령 | 단위 명령 발행 직전(VM-C2) | `command_limit` | 가장 안쪽 반복 블록(없으면 명령 블록) | 〃 |
| 호출 깊이 | `function_call` 단계(VM-F1) | `call_depth_limit` | 그 호출 블록 | 〃 |
| 시간 | `tick()` 시간 누적 뒤 | `time_limit` | 현재 문장의 가장 안쪽 반복 | 〃 |
| 무한 반복 감지 | 반복 머리(VM-E1) | `endless_loop` | 그 반복 블록 | "같은 자리 맴돌기" 표시 |

- 한도에 닿은 실행이 `repeat_forever` 안이었다면 메시지 키를 `core.fail.forever_limit`로 바꾼다(DM §7.5 — 문장 예 "'계속 반복'이 멈추지 않았어. 목표에 닿으면 저절로 끝나."). `code`는 그대로(테스트·기록용).
- `FailureInfo.details`에는 정확한 노드·단계 수를 남긴다(개발 로그).
- 모두 **종료 실패**이지만 D-026대로 차감 없음·재시도 무제한. 설명 문구는 §10.
- **"가장 안쪽 반복"의 뜻 = 실행 스택**(v0.4.5 — Queen D-065 Q3 (a), R-α ④): 한도에 닿은 순간 **실제로 돌고 있는** 반복 중 가장 안쪽 — VM 프레임 스택에서 맨 위에 가까운 `LOOP` 프레임이고, **함수 호출 너머**까지 본다(함수 몸체 안 문장에서 닿았는데 그 함수 안에 반복이 없으면 그 함수를 부른 쪽의 반복). 블록 구조(문법상 그 노드를 품은 반복)가 아니다 — 아이에게 실제로 맴도는 곳을 가리킨다. 스택에 반복이 없으면 그 노드. 구현 = `ProgramInterpreter.get_innermost_loop_id()`(AR §5.11)

### 7.3 시간 제어 — 1배속 환산 실행 시간 (LIM-T)

| ID | 규칙 |
|---|---|
| LIM-T0 | **시간원은 `ClockPort.now_msec()` 하나**(수정 라운드 2 — AR3-009). `tick(delta)`의 `delta` 인수는 시간 판정(LIM-T·EC-W)에 쓰지 않는다 — 시그니처는 AR §5.11 그대로(프레임 콜백 모양 유지). 게임 = `SystemClock`, headless = `VirtualClock`(§6.12), 테스트 = `FakeClock` |
| LIM-T1 | 컨트롤러는 `ClockPort.now_msec()`로 **마지막 표시 시각 이후 경과**를 잰다(domain·VM은 시계를 모른다). 표시 시각은 누적할 때마다 갱신한다 |
| LIM-T2 | **프레임 경계(`tick()` 시작)의 경과**는 한 번에 **최대 250 ms**로 자른다(멈춤·창 끌기·디버거 정지 뒤 큰 점프 방지). 명령 완료 처리(LIM-T7 ②)의 경과는 자르지 않는다 — 화면에서는 같은 프레임 안의 짧은 구간이고, headless에서는 `InstantPresenter`가 앞당긴 명목 표현 시간(LIM-T6)이라 잘리면 안 된다 |
| LIM-T3 | 누적은 RUNNING·STEPPING·WAITING_PRESENTATION에서만. **PAUSED·ENDING·IDLE·끝 상태는 세지 않는다**(일시정지 시간 제외 — AR §6.4). 일시정지 이유가 있는 WAITING(완료 뒤 PAUSED로 갈 예정)도 세지 않는다(EC-W2와 같음). 멈췄다 이어 갈 때 기준 시각을 다시 잡는다. 트리가 멈추면 `tick()`이 불리지 않으므로 그 시간도 들어가지 않는다 |
| LIM-T4 | 한도 판정 값 = `Σ 경과 × 현재 속도`(**1배속 환산**). 0.5배속으로 보는 아이도 같은 양의 프로그램을 실행할 수 있다 — 느리게 보는 것이 불이익이 되지 않는다. `RunReport.duration_ms`는 실제 시간(일시정지 제외) |
| LIM-T5 | 속도 `set_speed(m)`: 0.5~3.0으로 자르고 즉시 표현에 전달(다음 트윈부터) |
| LIM-T6 | **명목 1배속 표현 시간 `PRESENT_NOMINAL_MS(events)`**(Core 상수 — LIM-2, 수정 라운드 2. v0.4.1 Queen D-057 CR-6: 계산 함수 = `InstantPresenter.present_nominal_ms(events)` 하나 — BoardPresenterAdapter·IT-CE-14도 이것을 읽는다): 단위 명령 1개의 결과 이벤트를 **완료 신호까지** 보여 주는 1배속 길이의 상한. ① 기본 **600 ms**(이동·점프·회전·기다리기·상호작용·막힘 — GAME_DESIGN §3.3 walk 0.45·turn 0.30·jump 0.50·interact 0.50 s) ② 종료 실패 명령(`actor_fell`·`out_of_fuel`이 있음)이면 기본 대신 **1500 ms**(fail 0.9~1.4 s) ③ `actor_conveyed` 1개마다 **+500 ms** ④ 프레임 여유 **+100 ms**(완료 뒤 다음 명령까지 화면 1프레임: 30 FPS 33 ms × 최고 속도 3.0). **표현 계약**: `BoardPresenterAdapter`는 1배속에서 ①~③ 안에 완료 신호를 보낸다(별·먼지 같은 장식은 완료 뒤에도 남아도 됨 — 완료를 붙잡지 않음). **이행 방식**(v0.4.5 — Queen D-058 Q-C2b, P3-C N-C06): 표현기는 이벤트마다 박자를 차례로 놓아 계획을 세우고(오브젝트 변화는 박자에 겹침 — 시간을 더하지 않음), 계획 합이 ①~③(= `present_nominal_ms(events)` − 100 ms)을 넘으면 **전체를 같은 비율로 줄인다** — 그래서 1배속 완료 ≤ ①~③이 언제나 성립한다(넘는 예: 컨베이어 2칸 + 낙하). GAME_DESIGN §3.3·UI_UX_SPEC의 애니메이션 길이는 이 표 안에서 정한다 |
| LIM-T7 | **누적·판정 지점**: ① `tick()` 시작(LIM-T2로 자른 경과) ② `command_completed` 처리(EC-SEQ1을 통과한 완료 — 자르지 않은 경과). 두 지점 모두 누적 뒤 `max_run_ms`를 넘었으면 `time_limit` 실패(그 명령의 결과는 이미 보드에 적용됐으므로 보고서 `final_snapshot`은 그 뒤 상태) |
| LIM-T8 | **headless ≥ 화면 보증**(AR3-009): headless(§6.12)는 명령마다 LIM-T6 값, `tick()`마다 100 ms를 더한다. 화면의 1배속 환산 누적은 명령마다 "표현 길이(1배속, ≤ LIM-T6 ①~③) + 1프레임 × 속도(≤ 100 ms)", 계산만 하는 프레임마다 ≤ 100 ms다 — 화면 ≥ 30 FPS·속도 ≤ 3.0이면 **화면 누적 ≤ headless 누적**. 기본 한도에서 일관: 명령 300 × 700 ms(①+④) = 210 s + 계산 프레임(10000단계 ÷ 200 = 50 × 100 ms = 5 s) < `max_run_ms` 240 s → 기본값에서는 `max_commands`가 시간 한도보다 먼저 닿는다. 30 FPS 밑으로 떨어진 기기에서는 화면이 더 셀 수 있다(보증 밖 — 그때도 `time_limit`은 마지막 방어선일 뿐 결과를 망치지 않는다) |

### 7.4 취소 (REQ-EXEC-021)

- 취소 = `stop()`(아이) 또는 `close()`(장면 전환). 보장: ① 호출 직후 **새 명령 0개**(VM 폐기 + 세대 +1 — 이전 세대의 완료 통지는 버려지므로 VM을 이어 갈 길이 없다) ② 진행 중 표현 즉시 중단(`cancel(g)`) + 3D를 시뮬레이션 자리로 맞춤(`sync_to`) ③ 세션 자원 해제: VM·프레임·값 스택·순환 기록을 놓는다(디버거 기록은 보고서로 넘긴 뒤 다음 실행 때 지움).
- 테스트: 실행 중 `stop()` 뒤 `tick()`을 100번 불러도 디스패치 0회, `RecordingPresenter`가 늦게 보낸 완료 통지가 무시됨(§13 EC-T*).

> **어린이 관점 확인**: 끝없이 도는 프로그램을 만들어도 게임은 멈추지 않고, 1초 안에(명령 없는 반복) 또는 몇 바퀴 안에(같은 동작 반복) "멈추는 방법이 필요해!"라는 안내와 함께 그 반복 블록이 반짝인다. 느린 속도로 보는 아이가 시간 때문에 손해 보지 않는다.

## 8. CommandDispatcher와 BoardSimulation 의미 규칙

관련 REQ: EXEC-006·010·901·904·905·906, BLOCK-004~009·015~017·902, CHAR-002·004·005·006·008, PROG-020, ARCH-902 / 계약: AR §5.2(`ProgramWorldPort` — `state_key()` 포함)·§5.3·§5.11, ADR-0004·ADR-0012 / 데이터: DM §6(메커닉 — **§6.3의 "B1 확정" 항목을 여기서 모두 확정**, 전역 틱·구름 발판 규칙 TP-1~TP-8은 DM §6.3이 정본이고 이 절은 판정 순서·이벤트 순서를 그에 맞춰 적는다), §7.5(목표), §10.2~10.6

### 8.1 CommandDispatcher (application) — 전달만, 규칙 없음

```gdscript
# core/application/coding/command_dispatcher.gd
class_name CommandDispatcher
extends RefCounted
signal command_completed(generation: int, command_seq: int, outcome: CommandOutcome)
signal outcome_presented(generation: int)                                   # AMP-8
func _init(presenter: CommandPresenterPort) -> void: ...
func dispatch(command: Command, world: ProgramWorldPort) -> CommandOutcome: ...
func set_generation(generation: int) -> void: ...
func present_outcome(success: bool, failure: FailureInfo, generation: int) -> void: ...   # AMP-8
func cancel(generation: int) -> void: ...                                    # AMP-8 (presenter 전달)
func sync_to(snapshot: BoardSnapshot) -> void: ...                           # AMP-8
func set_speed(multiplier: float) -> void: ...                               # AMP-8
## v0.4.5(Queen D-057 Q-6 — P3 척추 §9.2, 더하기만. AR v0.9.9 §5.11과 같음)
var logger: BokoLog          # 선택 — 버린 완료 통지 로그(CD-2·CD-5 completion_seq_mismatch warn, EC-GEN4 late_callback_dropped debug)
var discarded: int           # 버린 완료 통지 수(시험·진단)
func get_generation() -> int: ...
func get_pending_kind() -> StringName: ...   # 대기 중인 것 &"" | &"command" | &"outcome"(시험·진단)
```

| ID | 규칙 |
|---|---|
| CD-1 | `dispatch()`: ① `outcome = world.apply_command(command)` — **즉시·동기·결정적**(D-005) ② 대기 정보 `{g, seq, outcome}` 저장 ③ `presenter.present(outcome.events, g, seq)` ④ `outcome`을 **바로 반환**(컨트롤러가 경고를 기록하고 디버거가 결과를 본다) |
| CD-2 | `presentation_completed(g', seq')`: `g' ≠ 현재 g` → 버림(EC-GEN3). **대기 정보가 없거나**(이미 완료를 냄) `seq' ≠ 대기 seq` → 버림 + 경고 로그(`completion_seq_mismatch`). 맞으면 대기 정보를 **먼저 비우고** `command_completed(g, seq, outcome)` 1회 — 같은 `(g, seq)` 완료가 두 번 와도(예: 보코 트윈과 구름 트윈이 각각 완료를 보내는 구현 실수) 두 번째는 버려진다. 컨트롤러도 EC-SEQ1로 한 번 더 확인(이중 방어, 수정 라운드 2 — AR3-008) |
| CD-3 | `presenter.is_alive() == false`(씬이 사라짐) → present를 부르지 않고 **같은 호출 안에서** `command_completed` — 기다리다 멈추는 일 없음 |
| CD-4 | 디스패처는 결과를 해석하지 않는다(목표·실패 판단 = 컨트롤러·시뮬레이션). 명령 종류별 차이는 없다 — 모든 명령이 같은 경로(REQ-EXEC-006 "명령 종류별 전달" 테스트는 5종 모두 같은 경로로 가는지를 본다) |
| CD-5 | `present_outcome` 완료(`command_seq = −1`)는 `outcome_presented(g)`로 알린다(세대 필터 동일). 결과 연출 대기 중일 때만 받고 한 번 받으면 비운다 — 명령 대기 중에 온 `−1`, 두 번째 `−1`은 버림 + 경고 로그 **`completion_seq_mismatch`**(v0.4.5 — Queen D-058 Q-C2a: CD-2와 같은 이름 하나, CD-T11 기대). 결과 연출 완료가 아예 오지 않는 경우는 컨트롤러의 EC-W3가 끝낸다 |

### 8.2 BoardSimulation — 상태와 공통 규칙

`core/domain/board/board_simulation.gd`(domain, `ProgramWorldPort` 실구현). `BoardSimulation.from_stage(stage: StageDefinition, mechanics: MechanicRegistry) -> Result`.

```gdscript
# core/domain/board/mechanic_registry.gd — v0.4.1(Queen D-057 CR-17): BlockRegistry(§2.2)와 같은 꼴. 부팅 때 mechanics.json을 등록하고 freeze
class_name MechanicRegistry
extends RefCounted
func register_catalog(catalog: Dictionary) -> Result: ...      # boko.mechanics 전체 — 전부 아니면 전무
func register(def: MechanicDefinition) -> Result: ...
func freeze() -> void: ...
func is_frozen() -> bool: ...
func has_mechanic(mechanic_id: StringName) -> bool: ...
func get_mechanic(mechanic_id: StringName) -> MechanicDefinition: ...   # 없으면 null
func get_tiles() -> Array[MechanicDefinition]: ...
func get_entities() -> Array[MechanicDefinition]: ...
func get_default_legend() -> Dictionary: ...                  # DATA_MODEL §6.1 default_legend(글자 → tile id)
```

- **변하지 않는 것**: 타일·높이(`board.tiles`/`heights`), 메커닉 정의, 구름 발판 파라미터(`period`·`solid_ticks`·`phase`). **변하는 것**: 액터(`cell`·`h`·`facing`·`inventory`·`resources`), 엔티티(`state`·`collected`·전달받은 아이템), **전역 `tick`**(D-031 — 실행 시작·Reset 직후 0), 이벤트 순번, 목표 상태 캐시(`goal_progress` 변화 감지용). `snapshot()`/`restore()`는 변하는 것 전부(DM §10.5). 구름 발판의 `state`는 저장하지 않고 **스냅숏 `tick`에서 계산한 값**이며 `restore()`는 `tick`을 되돌린 뒤 다시 계산한다(DM §6.3 TP-2, §10.5).
- **칸의 유효 속성**(SIM-P1): 그 칸에 *수집되지 않은* 엔티티가 있으면 엔티티의 현재 상태 속성(`properties_by_state[state]` → `properties`)이 타일 속성을 덮어쓴다. 빠진 키는 타일 값을 물려받는다(DM §6.2). 예: 접힌 다리 = 아래 `void`의 `hazard=fall` 그대로, 펼친 다리 = `hazard=none`.
- **판정 틱**(SIM-P3, D-031): 구름 발판처럼 `cycle`을 가진 엔티티의 상태는 "**어느 틱의** 상태인가"를 정해서 본다 — 명령 처리 중 들어가는 칸 = 새 `tick`(SIM-G1 뒤의 값), `sense_blocked`의 앞 칸 = `tick + 1`(§8.3), `sense_item`·`sense_goal`·`snapshot()`·목표 판정 = 현재 `tick`. 계산은 domain 순수 함수 **`TimedPlatformRule.is_solid(params: Dictionary, tick: int) -> bool`**(`core/domain/board/rules/timed_platform_rule.gd`) 하나로만 한다 — 화면 박자 표시도 같은 함수를 부른다(DM §6.3 TP-8, AR §3.2·§5.2, 규칙 중복 금지). 구름 발판이 없는 보드에서는 판정 틱이 결과를 바꾸지 않는다.
- **높이**(SIM-P2): 액터 `h` = 서 있는 칸의 `heights` 값. 엔티티는 그 칸 높이에 있다. `Δh = h(앞 칸) − h(지금 칸)`. 구름 발판의 높이 = 그 칸 `heights` 값(DM §6.3 TP-2).

| ID | 공통 규칙 |
|---|---|
| SIM-G1 | **틱 넘김 먼저**(D-031, DM §6.3 TP-1·TP-3): 단위 명령 5종(`move`·`turn`·`jump`·`interact`·`wait`) 모두 처리의 **맨 처음에 `tick += 1`**, 그다음 SIM-TK 단계를 거친 뒤 명령 자체를 판정한다. 막힌 명령도 1틱이다. 감지(`sense_*`)·계산·반복 머리·`if` 판단·막힌 명령 뒤 건너뛴 남은 단위(VM-R3)는 명령이 아니므로 틱을 쓰지 않는다. 실행이 끝난 뒤에는 틱이 넘어가지 않는다(TP-4, EC-G7) |
| SIM-TK | **틱이 넘어가는 순간의 처리**(DM §6.3 TP-3 — 순서 고정): ① 새 `tick`에서 상태가 바뀐 `cycle` 엔티티마다 `entity_state_changed{entity_id, entity_type: timed_platform, from_state, to_state, cause: tick}`(스테이지 `entities` 배열 순서) — 그 명령 이벤트 열의 **맨 앞** ② 액터가 선 칸의 구름 발판이 새 틱에 `gone`이면 → `actor_fell{into: 선 칸, hazard: fall, by_command: vanish}` + **종료 실패 `fell_void`**(`message_key = core.fail.fell_void.vanish`, `message_args.cause = vanish`, `entity_id` = 그 발판, `cell` = 선 칸) — **그 명령은 실행하지 않는다**(`actor_waited`·`actor_turned`·이동 이벤트 없음) ③ 아니면 명령을 실행하며(§8.4·§8.5) 이동·점프·컨베이어로 **들어가는 칸의 속성은 새 `tick` 기준**(SIM-P3) |
| SIM-G2 | 이벤트는 일어난 순서대로 `events`에 쌓고, 모든 이벤트의 `command_seq`·`node_id`는 원인 명령의 값(연쇄 효과·틱 넘김 이벤트 포함, DM §10.3) |
| SIM-G3 | 명령 처리 끝에 상태가 바뀐 목표마다 `goal_progress`(목표 순서대로) |
| SIM-G4 | 종료 실패가 나면 그 명령의 나머지 처리를 멈추고 `status=failed`, `failure` 채움(SIM-TK ②도 같다) |
| SIM-G5 | 보드 밖 칸은 `hazard=fall`과 같다(DM §6.2), 이유는 `edge` |
| SIM-G6 | v1 칸당 엔티티 최대 1개(U-DM-05)를 전제로 한다(구름 발판 칸에도 다른 엔티티 없음 — TP-6) |

> v0.1의 SIM-G1은 "v1에서 `tick`은 어떤 판정에도 쓰지 않는다"였다. D-031(구름 발판)로 **개정**: `tick`은 구름 발판 판정·감지 기준·무한 반복 열쇠(`tick mod L`)에 쓰인다. "모든 명령 1틱" 모델은 그대로라 명령 수·이벤트 순서의 다른 규칙은 바뀌지 않는다.

### 8.3 감지 의미 (`sense()` → SenseResult, DM §10.2)

**`sense_blocked` — U-DM-01 확정: "`move_forward` 하면 한 칸 제대로 가지 못하는가?"** 앞 칸(`checked_cell`)을 아래 순서로 본다. 처음 맞는 줄이 결과.

**판정 틱 = `tick + 1`**(D-031 갱신, DM §6.3 TP-5 — U-DM-17 해소): 감지는 "지금 앞으로 가면 괜찮나?"를 답하므로, 앞 칸의 유효 속성을 **다음 이동이 판정될 틱**(`tick + 1`)에서 계산한다(SIM-P3). 구름 발판이 아닌 칸은 틱으로 바뀌지 않으므로 결과가 같다. 감지 자체는 틱을 올리지 않고, `SenseResult.tick` = `tick + 1`(기준 틱)을 담는다(DM §10.2).

| 순서 | 앞 칸 상태 | value | reason | entity_id |
|---|---|---|---|---|
| 1 | 보드 밖 | **true** | `edge` | — |
| 2 | 유효 `passable=false` — 벽 타일 | true | `wall` | — |
| 2 | 〃 — 장애물(바위·상자) | true | `obstacle` | 그 엔티티 |
| 2 | 〃 — NPC | true | `npc` | 〃 |
| 2 | 〃 — 닫힌 문 | true | `door_closed` | 〃 |
| 3 | 유효 `hazard=fall` (`void`, 접힌 다리, **`tick + 1`에 `gone`인 구름 발판**) | **true** | `void` | 다리·구름 발판이면 그 엔티티 |
| 3 | 유효 `hazard=water` (`water`, 물 위 접힌 다리) | **true** | `water` | 〃 |
| 4 | 유효 `sense_blocked=true`(메커닉 데이터가 따로 켠 경우) | true | 타일 ID | — |
| 5 | **높이 차 Δh ≠ 0** | **true** | `height` | — |
| 6 | 그 밖(땅·목표·열린 문·펼친 다리·`tick + 1`에 `solid`인 구름 발판·보석·스위치·장치·컨베이어 …) | false | `clear` | — |

- 이유: 반복 + 조건으로 길을 찾는 프로그램(`앞이 막혔으면 돌고 아니면 가기`)이 구멍·물로 걸어 들어가 떨어지지 않게 한다. 이름 "앞이 막혔나?"의 뜻을 설명 문구로 넓혀 둔다(§1.3: "걸어갈 수 없으면 '예'").
- 높이 차는 `move`로는 못 가지만 `jump`로는 갈 수 있다 — 디버거가 `height`이면 "점프해 볼까?"를 덧붙인다(§9.3).
- **감지와 다음 이동의 일치(SIM-S1)**: 감지 바로 뒤의 단위 명령이 `move_forward`이면(그 사이 `if`·반복 머리·계산은 틱을 쓰지 않는다) 그 이동의 앞 칸 판정(M1·M2·M5)은 감지와 **같은 틱의 같은 칸**을 본다 → `sense_blocked` = 아니요이면 그 이동은 앞 칸 때문에 막히거나 떨어지지 않고, 예이면 한 칸 제대로 가지 못한다(v1 메커닉 18종 기준 — 막힘 또는 떨어짐, 연료가 모자라면 그보다 먼저 `out_of_fuel`)(REQ-EXEC-904 수용 기준, 단위 테스트 SIM-T48). 단 **발밑**은 감지 대상이 아니다: 보코가 선 구름이 그 틱에 사라지면 이동 전에 `fell_void{vanish}`(SIM-TK ②) — 감지가 답하는 질문(앞 칸)과 다르다. 감지와 이동 사이에 다른 명령(예: `wait`)이 끼면 기준 틱이 달라지므로 다시 감지해야 한다.
- 구름 발판 앞에서 "구름이 올 때까지 기다리기"는 `repeat_until(logic_not(sense_blocked)){wait}` 뒤 `move_forward` 꼴이 된다 — 감지가 `tick + 1`을 보므로 반복이 끝난 바로 다음 걸음에 구름이 있다. 이 반복은 박자가 바뀌어 `endless_loop`로 잘못 끊기지 않는다(§5.9 `tick mod L`).

**`sense_item`**(판정 틱 = 현재 `tick`, 발밑은 지금 이미 정해져 있다 — TP-5): 선 칸에 *수집되지 않은* 엔티티 중 `sense_item=true`(보석·열쇠·소포·연료 전지)가 있으면 true(`item_here`, entity_id), 아니면 false(`no_item`). 코인은 들어가는 순간 자동 수집이라 대상이 아니다(BP-DM-5). 스위치·장치는 "주울 것"이 아니라 대상이 아니다.

**`sense_goal`** (REQ-BLOCK-017 "목표 칸에 있거나 목표 조건이 충족됐을 때", 판정 틱 = 현재 `tick`): ① 선 칸이 **목표 칸**(= `goal` 타일 ∪ `reach` 목표의 `cell`)이면 true(`on_goal`) ② 아니면 스테이지 목표가 **1개 이상이고 모두** 충족됐으면 true(`goals_met` — SenseResult.reason에 새 값, DMP-2. v0.4.5 — Queen D-058 Q-E3·P3-B N-B13: 빈 목표 목록의 "모두 충족"으로 참이 되지 않는다) ③ 아니면 false(`not_goal`). ②는 도착 목표가 없는 스테이지(모으기·켜기만)에서 `될 때까지 반복(목표에 왔나?)`가 뜻을 갖게 한다.

### 8.4 이동 명령 — `move` · `jump` · `turn` · `wait`

**모든 명령의 앞 단계**: SIM-G1(`tick += 1`) → SIM-TK(① 바뀐 구름 발판의 `entity_state_changed{cause: tick}` ② 선 구름이 사라졌으면 `fell_void{vanish}`로 끝 — 아래 판정을 하지 않음). 아래 표의 "목표 칸"(= 들어가려는 앞·뒤 칸)의 유효 속성은 **새 `tick`** 기준이다(SIM-P3, DM §6.3 TP-3 ③): 새 틱에 `gone`인 구름 발판 칸은 `void`(M5·J5 — 떨어짐), `solid`면 땅과 같다(높이는 그 칸 `heights`).

**`move`** (forward = 보는 쪽, backward = 반대쪽, **방향은 그대로**) — 판정 순서:

| 순서 | 조건 | 결과 | status | 이벤트 | 경고/실패 |
|---|---|---|---|---|---|
| M1 | 목표 칸이 보드 안이고 유효 `passable=false` | 제자리 | `blocked` | `actor_blocked{at, reason, entity_id, by_command:move}` | 경고 `blocked` |
| M2 | 보드 안, `hazard=none`, **Δh ≠ 0** | 제자리 | `blocked` | `actor_blocked{reason:height}` | 경고 `blocked`(`message_args.reason=height`) |
| M3 | 연료 규칙이 있고 `fuel < cost_per_move` | 제자리 | `failed` | `out_of_fuel{cell, needed, have}`(DMP-3) | **종료** `out_of_fuel` |
| M4 | 연료 차감(규칙 있을 때) | | | `resource_changed{fuel, from, to, delta}` | |
| M5 | 목표 칸이 보드 밖 · `hazard=fall` · `hazard=water` (**높이와 무관** — 구멍엔 바닥이 없다) | 그 칸으로 떨어짐 | `failed` | `actor_fell{into, hazard, by_command:move}` | **종료** `fell_void` / `fell_water` |
| M6 | 그 밖 | 이동 | `ok` | `actor_moved{from, to, from_h, to_h, facing, direction}` → 들어감 처리(§8.6 ENTER) | |

- **SIM-M6 — 부딪힘은 경고(U-DM-02 확정)**: 보코는 제자리에서 "콩" 하고 프로그램은 계속된다. 실패 압박 완화(D-026): 한 번 부딪혔다고 처음부터 다시 하지 않아도 된다. 부딪힌 단위는 명령 수에 들어가고(시도한 명령), **같은 블록의 남은 단위는 건너뛴다**(VM-R3 — 다시 해도 똑같이 막히므로 결과는 같다). 경고는 결과 화면에 "벽에 1번 부딪혔어"로 모인다. 부딪힘이 성공을 막지는 않지만 명령 수가 늘어 별에 반영될 수 있다(GAME_DESIGN 판단).
- 막힘·높이 판정이 연료 판정보다 먼저다: 움직이지 못하는 명령에는 연료가 들지 않는다.

**`jump`** (앞 1칸) — 판정 순서:

| 순서 | 조건 | 결과 | status | 이벤트 | 경고/실패 |
|---|---|---|---|---|---|
| J1 | 보드 안, 유효 `passable=false` | 제자리 | `blocked` | `actor_blocked{by_command:jump}` | 경고 `blocked` |
| J2 | 보드 안, `hazard=none`, **\|Δh\| ≥ 2** | 제자리 | `blocked` | `actor_blocked{reason:height}` | 경고 **`too_high`**(`message_args.delta`, 위·아래 모두) |
| J3 | 연료 `< cost_per_jump` | 제자리 | `failed` | `out_of_fuel` | 종료 `out_of_fuel` |
| J4 | 연료 차감 | | | `resource_changed` | |
| J5 | 보드 밖·구멍·물 | 떨어짐 | `failed` | `actor_fell{by_command:jump}` | 종료 `fell_void`/`fell_water` |
| J6 | 그 밖(**Δh ∈ {−1, 0, +1}**) | 이동 | `ok` | `actor_jumped{from, to, from_h, to_h, facing}` → ENTER | |

- **점프는 틈을 건너지 않는다**(v1): 언제나 앞 **1칸**. 구멍 칸으로 점프하면 떨어진다. 다리·스위치 퍼즐("다리를 건너라", 원문 §6 W1)의 뜻을 지키고 규칙을 하나("점프 = 높이")로 유지한다. 틈 점프가 필요하면 GAME_DESIGN이 제안(§14 U-CE-05).
- Δh = 0 점프도 허용(앞으로 가기와 결과가 같다 — 아이가 점프만 써도 평지에서는 막히지 않는다).
- 원문 "REQ-BLOCK-008 밖이면 실패 이벤트"의 "실패"는 **비종료 경고 `too_high`**로 해석한다(이벤트 `actor_blocked` + 경고) — 실패 압박 완화(D-026)와 같은 판단.

**`turn`**: `facing` = 시계(right: N→E→S→W) / 반시계(left), 위치 불변(D-025). (SIM-TK ②로 떨어지지 않았다면) 언제나 `ok`, `actor_turned{from_facing, to_facing, turn}`. 연료 없음.

**`wait`**(개정 — D-031): 위치·방향 불변, 1틱. 이벤트 = [틱 넘김으로 바뀐 구름 발판의 `entity_state_changed{cause: tick}` …] `actor_waited{ticks:1}`, `ok`. **`wait`의 쓸모 = 구름 박자 맞추기**: 구름이 다음 걸음에 있을 때까지 기다렸다 건넌다(W1 s10). 보코가 구름 위에서 기다리다 그 틱에 구름이 사라지면 `actor_waited` 없이 `fell_void{vanish}`(SIM-TK ②). REQ-BLOCK-009 수용 기준("보드 틱이 1 진행하고 구름 발판의 상태가 틱에 따라 바뀐다")은 SIM-T12(구름 없는 보드: 틱만 +1)·SIM-T44(구름 상태 변화 이벤트)·SIM-T46(서 있다 떨어짐)으로 검증한다. 구름 발판이 없는 보드에서는 여전히 "한 박자 쉬기"다.

### 8.5 `interact` — 대상 고르기와 대상별 결과 (REQ-BLOCK-902)

**대상 고르기(SIM-I1)**: 후보 = ① 선 칸의 엔티티(수집 안 됨, `interaction.reach=here` 또는 `collect.mode=interact`) ② 앞 칸의 엔티티(`interaction.reach=front`). 후보를 순서대로 보며 **조건이 모두 맞는 규칙이 있는 첫 후보**에 그 규칙을 적용한다(발밑에 할 일이 없으면 앞 칸으로 넘어간다 — 켜진 장치 위에 서서 앞의 NPC에게 소포를 주는 경우). 어떤 후보에도 맞는 규칙이 없으면 **첫 후보 기준으로** 경고를 만든다(후보가 없으면 `nothing_here`).

| 대상 | 자리 | 조건 | 결과 | 이벤트(순서) | status · 경고 |
|---|---|---|---|---|---|
| 보석 `gem` · 열쇠 `key` · 소포 `package` | 발밑 | 수집 안 됨 | `collected=true`, `inventory[item] += 1` | `item_collected{entity_id, entity_type, cell, inventory}` | ok |
| 연료 전지 `fuel_cell` | 발밑 | 수집 안 됨 | `collected=true`, `resources.fuel += amount`(`max`가 있으면 거기까지) | `item_collected`, `resource_changed` | ok |
| 스위치 `switch` | 발밑 | 언제나 | off ↔ on. 그다음 `params.links` 순서대로 연결 대상 상태 = `state_when_on`/`state_when_off`(이미 그 상태면 이벤트 없음) | `entity_state_changed{cause:interact}` → 대상마다 `entity_state_changed{cause:link}` | ok |
| 장치 `device` | 발밑 | `off` | `on`(끄기 없음) | `entity_state_changed` | ok |
| 장치 `device` | 발밑 | `on` | — | `interacted_nothing{reason:already_on}` | ok · 경고 `interacted_nothing` |
| 문 `door` | 앞 | `closed`, `requires_item=key`, 열쇠 ≥ 1 | 열쇠 1개 소비, `open` | `item_used{item:key, inventory}`(DMP-3) → `entity_state_changed` | ok |
| 문 | 앞 | `closed`, 열쇠 없음 | — | `interacted_nothing{entity_id, reason:needs_key}`(DMP-4) | ok · 경고 **`door_locked`**(`args.needs=key`) |
| 문 | 앞 | `closed`, `requires_item=none`(스위치 전용) | — | `interacted_nothing{reason:needs_switch}` | ok · 경고 `door_locked`(`args.needs=switch`) |
| 문 | 앞 | `open` | — | `interacted_nothing{reason:already_open}` | ok · 경고 `interacted_nothing` |
| NPC `npc` | 앞 | `idle`, 인벤토리에 `accepts` 아이템이 있음(`accepts` 순서로 첫 번째) | 그 아이템 1개 전달, `served`, 전달 기록 | `item_delivered{item, to_entity_id, inventory}` → `entity_state_changed` → `npc_spoke{line_key: core.dialog.npc_thanks}` | ok |
| NPC | 앞 | `idle`, 줄 것 없음 | — | `npc_spoke{line_key: params.line_key}`(부탁 말) | ok (말하기도 올바른 상호작용 — 경고 아님) |
| NPC | 앞 | `served` | — | `npc_spoke{core.dialog.npc_thanks}` | ok |
| 장애물 `obstacle` | 앞 | — | (v1 밀기 없음) | `interacted_nothing{reason:not_usable}` | ok · 경고 `interacted_nothing` |
| 없음 | — | — | — | `interacted_nothing{cell_checked: 선 칸, reason:nothing_here}` | ok · 경고 `interacted_nothing` |

`coin`(자동 수집)·`conveyor`·`bridge`·`timed_platform`(구름 발판)은 후보가 아니다(상호작용 없음 — 구름 발판은 `cycle`이 있어 `interaction`을 가질 수 없다, DM §6.2).

### 8.6 메커닉 동작 확정 (DM §6.4 표의 의미)

**ENTER — 칸에 들어갈 때(SIM-E1)**: `move`·`jump`·컨베이어 이동으로 칸에 들어가면 그 칸에 대해 DM §6.3 순서대로 ① hazard(이미 M5/J5에서 처리 — 구름 발판 칸은 **새 `tick`**의 상태로) ② `on_enter` ③ `collect(mode=enter)`. 한 명령 안의 컨베이어 연쇄는 모두 같은 틱이다(틱은 명령 시작 때 한 번만 오른다).

| 메커닉 | 확정 규칙 |
|---|---|
| **컨베이어** `conveyor` | `on` 상태 칸에 들어가면 `params.dir` 쪽으로 **1칸 실려 간다**(보코 방향은 그대로, 연료 없음). 실려 갈 칸에 대해: 보드 밖·구멍·물 → `actor_fell{by_command:convey}` 종료 실패 / `passable=false` 또는 Δh ≠ 0 → **그 자리에서 멈춤**(이벤트·경고 없음 — 벨트가 밀어도 못 감) / 그 밖 → `actor_conveyed{from, to, entity_id}` 후 그 칸에 ENTER(다음 컨베이어면 이어서). **한 명령 안에서 같은 컨베이어 칸을 다시 지나가면** 즉시 `conveyor_loop` 종료 실패(`cell` = 그 칸) — DM의 "보드 칸 수 초과"보다 빠르고 정확하다(상한 w×d도 방어용으로 유지). `off`면 아무 일 없음. 스위치 연결: on → `on`, off → `off`. **v1은 들어갈 때만** 움직인다(서 있거나 기다려도 움직이지 않음 — 결정적·단순) |
| **문** `door` | `closed`: 지나갈 수 없음·막힘 감지. `open`: 지나감. 여는 방법 = 앞에서 상호작용(열쇠 1개 소비, `requires_item=key`) 또는 스위치 신호(`on` → open, `off` → closed). 상호작용으로 닫지 않는다. 보코가 문 칸에 서 있을 때 닫히는 일은 없다 — 스위치는 발밑에서만 쓰므로 보코는 동시에 두 칸에 있을 수 없다 |
| **스위치** `switch` | 발밑에서 상호작용할 때마다 off ↔ on. 연결 대상(`links`)에 신호. 시작 때 신호를 보내지 않는다(스테이지가 정한 시작 상태 그대로 — 일관성은 모듈 검증 경고) |
| **다리** `bridge` | `void`·`water` 위에만. `retracted`: 아래 타일 그대로(떨어짐·막힘 감지 참). `extended`: 지나감·`hazard=none`·막힘 감지 거짓. 높이 = 그 칸 `heights` 값. `orientation`은 표현용(어느 방향에서든 건널 수 있음) |
| **연료 전지** `fuel_cell` | 상호작용으로 수집 → `resources.fuel += amount`(1~9, 기본 3). 연료 규칙(`resource_rules.fuel`)이 없는 스테이지에 두면 모듈 검증 오류(제안) |
| **연료 규칙** | `move`·`jump`가 **실제로 움직일 때만** 비용(`cost_per_move`·`cost_per_jump`) 차감. 모자라면 움직이지 않고 `out_of_fuel` 종료 실패. 회전·기다리기·상호작용·컨베이어 이동은 비용 없음 |
| **장치** `device` | 발밑 상호작용으로 off → on. 끄기 없음. `activate_all` 목표 대상 |
| **NPC** `npc` | 지나갈 수 없음. 앞에서 상호작용: 줄 것이 있으면 전달·`served`, 없으면 부탁 말(§8.5) |
| **장애물** `obstacle` | 지나갈 수 없음, 막힘 감지 참(`obstacle`). v1 밀기 없음 |
| **보석·열쇠·소포** | 발밑 상호작용으로 수집(인벤토리 +1). 수집되면 보드에서 사라진다(그 칸은 타일 속성으로) |
| **코인** `coin` | **들어가는 순간 자동 수집**(U-DM-03 기본안 유지) → `item_collected`. 시작 칸의 코인은 들어간 적이 없어 수집되지 않으므로 모듈 검증이 금지(제안, §2.8). 스테이지 코인은 엔티티당 1회 지갑 코인이 된다(GAME_DESIGN §7.4, DM v0.3 §11.1 — U-CE-07 해소) |
| **구름 발판** `timed_platform` (D-031, REQ-EXEC-906) | **상태는 틱에서 계산**: `solid` ⇔ `TimedPlatformRule.is_solid(params, t)` = `((t + phase) mod period) < solid_ticks`, 아니면 `gone`(저장·전이 없음, `state`를 주면 검증 오류 — DM §6.3 TP-2·TP-6). `solid` = 지나감·`hazard=none`·막힘 감지 거짓 / `gone` = 아래 `void` 그대로(떨어짐·막힘 감지 참). 파라미터 범위 `period` 2~8 · `solid_ticks` 1~`period`−1 · `phase` 0~`period`−1(DM §6.2 CycleSpec — 늘 있거나 늘 없는 퇴화 발판 금지). **판정 틱**: 들어가기(move·jump·컨베이어) = 새 틱 / `sense_blocked` = `tick + 1` / 그 밖 = 현재 틱(SIM-P3). **틱 넘김**: 상태가 바뀌면 그 명령 이벤트 열 맨 앞에 `entity_state_changed{from_state, to_state, cause: tick}`(엔티티 배열 순서). **서 있는 동안 사라짐**: 틱 넘김 직후 `actor_fell{into: 선 칸, hazard: fall, by_command: vanish}` + 종료 실패 `fell_void`(`core.fail.fell_void.vanish`), 그 명령은 실행 안 함(SIM-TK). 프로그램이 끝나면 틱이 멈추므로 끝난 뒤에는 떨어지지 않는다(TP-4). 연료 비용 없음(이동 규칙 그대로). 배치: `void` 위에만, 칸당 1개, 액터 시작 칸이면 틱 0에 `solid`여야 함(TP-6). 예: W1 s10 `period 4 · solid_ticks 2 · phase 1` → 틱 0 있음 · 1 없음 · 2 없음 · 3 있음 · 4 있음 · 5 없음 … |

### 8.7 목표 상태 (`evaluate_goals()` → `GoalStatus[]`, DM §7.5)

| `type` | satisfied | `current` / `required` |
|---|---|---|
| `reach` | 액터 칸 = `cell`(null이면 아무 `goal` 타일) | 1/1 또는 0/1 |
| `collect_all` | 그 종류 엔티티가 모두 수집됨 | 수집 수 / 전체 수 |
| `collect_count` | 수집 수 ≥ `count` | 수집 수 / `count` |
| `deliver` | `to_entity_id` NPC가 `item`을 전달받음(전달 기록에 있음) | 0/1 · 1/1 |
| `activate_all` | 그 종류 모두 `state`(기본 `on`) | 해당 상태 수 / 전체 수 |
| `entity_state` | 그 엔티티 상태 = `state` | 0/1 · 1/1 |
| `resource_at_least` | `resources[resource] ≥ amount` | 현재 값 / `amount` |

### 8.8 명령 → 결과 이벤트 총괄표 (REQ-TEST-004 기대값의 근거)

**구름 발판이 있는 보드의 공통 머리**(SIM-TK, DM §10.3): 모든 단위 명령의 이벤트 열은 그 틱에 상태가 바뀐 구름 발판의 `entity_state_changed{cause: tick}`(0개 이상, 엔티티 배열 순서)로 **시작**한다. 아래 표의 `[TK…]`가 그것이다(구름 발판이 없는 보드는 언제나 0개).

| 명령 | 경우 | status | 이벤트 순서 | FailureInfo |
|---|---|---|---|---|
| (모든 명령) | 서 있던 구름 발판이 이 틱에 사라짐 | failed | `[TK…]` `actor_fell{into: 선 칸, hazard: fall, by_command: vanish}` (명령 자체의 이벤트 없음) | `fell_void`(`message_key = core.fail.fell_void.vanish`, `args.cause=vanish`) |
| move | 평지 이동(새 틱에 `solid`인 구름 발판 포함) | ok | `[TK…]` [`resource_changed`] `actor_moved` [ENTER: `actor_conveyed`…·`item_collected`(코인)] [`goal_progress`…] | — |
| move | 벽·장애물·NPC·닫힌 문 | blocked | `[TK…]` `actor_blocked` | 경고 `blocked` |
| move | 높이 차 | blocked | `[TK…]` `actor_blocked{reason:height}` | 경고 `blocked` |
| move | 보드 밖·구멍·물·**새 틱에 `gone`인 구름 발판** | failed | `[TK…]` [`resource_changed`] `actor_fell` | `fell_void`/`fell_water` |
| move·jump | 연료 부족 | failed | `[TK…]` `out_of_fuel` | `out_of_fuel` |
| jump | Δh ∈ {−1,0,+1} | ok | `[TK…]` [`resource_changed`] `actor_jumped` [ENTER…] [`goal_progress`] | — |
| jump | \|Δh\| ≥ 2 | blocked | `[TK…]` `actor_blocked{reason:height}` | 경고 `too_high` |
| jump | 막힘 / 떨어짐 | blocked / failed | move와 같음(`by_command:jump`) | |
| (ENTER) | 컨베이어가 구멍으로 | failed | … `actor_conveyed`… `actor_fell{by_command:convey}` | `fell_void`/`fell_water`(`args.cause=conveyor`) |
| (ENTER) | 컨베이어 고리 | failed | … `actor_conveyed`(고리 직전까지) | `conveyor_loop` |
| turn | — | ok | `[TK…]` `actor_turned` | — |
| wait | — | ok | `[TK…]` `actor_waited` | — |
| interact | §8.5 표 | ok | `[TK…]` §8.5 표 [`goal_progress`] | 경고 `interacted_nothing`/`door_locked` 또는 없음 |

모든 단위 명령은 이벤트를 **1개 이상** 만든다 → 표현 계층은 언제나 보여 줄 것이 있고 완료 신호를 보낼 수 있다.

### 8.9 결정성·순서 규칙

이벤트 순서 = 위 표의 순서(틱 넘김 이벤트가 맨 앞, `goal_progress`가 맨 뒤). 엔티티 순회(틱 넘김 포함) = 스테이지 `entities` 배열 순서. 스위치 신호 = `links` 순서. `goal_progress` = 목표 배열 순서. 틱은 명령 수로만 오르므로(SIM-G1) 같은 스테이지 + 같은 명령열 → 항상 같은 틱 열·같은 이벤트열(DM §6.3, REQ-EXEC-901·904).

### 8.10 이벤트 → 캐릭터 애니메이션 (표현 계약 힌트 — 길이·연출은 UI_UX_SPEC·AR §9)

| 이벤트 | CharacterRig 상태(AR §9.1) | 원문 §5.1 |
|---|---|---|
| `actor_moved` | `walk` | 걷기 |
| `actor_turned` | `turn` (`{"direction": left/right}`) | 회전 |
| `actor_jumped` | `jump` (`{"height_delta": to_h − from_h}`) | 점프 |
| `actor_blocked` | `walk` 일부 + `{"bump": true}` (짧게 "콩", 꾸짖지 않는 표정) | — |
| `actor_fell`(`by_command: vanish` 포함 — 구름이 흩어지며 떨어짐) · `out_of_fuel` | `fail` (`{"kind": fall/water/fuel}`) | 실패 애니메이션 |
| `actor_waited` | `idle` 1박자 | 대기 |
| `actor_conveyed` | 미끄러짐(트윈, 리그는 `idle`) | — |
| `entity_state_changed(cause:tick)` | 리그 상태 변화 없음 — 구름 발판 오브젝트만 0.25 s 부풂/흩어짐(UI_UX_SPEC §6.15). 같은 명령의 보코 동작과 **동시에** 재생 | — |
| `item_collected` · `item_delivered` · `item_used` · `entity_state_changed(cause:interact)` · `interacted_nothing` · `npc_spoke` | `interact` (+ 대상 반응) | 상호작용 |
| 성공 (`present_outcome(true)`) | `success` | 성공 애니메이션 |

> **어린이 관점 확인**: 벽에 부딪히면 보코가 "콩" 하고 멈칫할 뿐 처음부터 다시 하지 않아도 된다. "앞이 막혔나?"는 구멍과 물도 "막혔다"고 알려 줘서 반복 프로그램이 보코를 떨어뜨리지 않는다. 구름 발판 앞에서는 "지금 앞으로 가면 구름이 있나?"를 물어보는 것이라, '아니요'를 듣고 걸으면 언제나 구름을 밟는다. 열쇠 없이 문을 두드리면 "열쇠가 필요해!"가 나온다.

## 9. ExecutionDebugger — 강조 · 실행 순서 · "왜?" · 한 단계 정보

관련 REQ: EXEC-005·014·015·016·017, BLOCK-020(변수 값 보기) / 데이터: DM §10.2(SenseResult), §10.8(TraceEntry) / 위치 `core/application/coding/execution_debugger.gd`(application, RC) — 문장을 만들지 않고 **키 + 인수**만 만든다(AR §5.7)

### 9.1 책임

컨트롤러가 VM 단계·명령 결과를 넘겨주면(`on_step`·`on_outcome`) 디버거가 ① 실행 기록(trace) ② 블록별 실행 번호·횟수 ③ 조건 설명 트리 ④ 현재 단계 정보 ⑤ 지나간 길 ⑥ 실패·경고·검증 문제의 설명 모델(FailureExplanation, §10.2)을 만든다. 화면(BlockEditor·HUD·보드)은 이것을 **읽기만** 한다. 실행 세대가 바뀌면(새 실행·Reset) 기록을 비우고, **`prepare()`도 비운다**(v0.4.5 — §6.3 IDLE 불변식, R-α A2).

**현재 실행 블록 강조**: 컨트롤러 신호 `node_entered(node_id, generation)`의 `node_id` = StepResult `statement_id`(§6.5). 편집기는 세대가 현재와 같을 때만 그 블록을 강조하고(늦은 신호 무시), 명령 블록이면 단위 진행 "k/n"을, 반복이면 "i/N번째"를 붙인다. 실패하면 `FailureInfo.node_id` 블록을 흔들고(§10.2) 보드의 `FailureInfo.cell`을 표시한다.

### 9.2 실행 순서 기록(trace) 형식

DM §10.8 `TraceEntry = {seq, node_id, kind: enter|command|sense, sense_value}`를 지키고, **선택 필드를 더한다**(DMP-6, 기존 필드와 호환):

| 필드 | 뜻 |
|---|---|
| `seq` · `node_id` · `kind` · `sense_value` | DM 그대로. `enter` = 문장·반복 머리 단계, `command` = 단위 명령, `sense` = 감지 식 |
| `visible_index` (추가) | 아이에게 보이는 단계 번호(1부터, §6.5). 식(`sense`)은 자기 문장의 번호 |
| `statement_id` (추가) | 그 단계가 속한 문장 블록 |
| `phase` (추가) | `stmt` · `loop_head` · `unit` · `expr` |
| `value` · `branch` (추가) | 조건 값·변수 새 값 / `then`·`else`·`none`·`enter`·`exit` |
| `iteration` · `iteration_total` (추가) | 반복 몇 번째 / 전체(모르면 −1) |
| `unit_index` · `unit_count` (추가) | 명령 단위 k/n |
| `call_stack` (추가) | `["main","f1"]` |
| `outcome` (추가) | 명령: `ok`·`blocked`·`failed` (+ 경고 코드) |

예(3줄):
```json
{ "seq": 7, "node_id": "n14", "kind": "sense", "sense_value": false, "visible_index": 4, "statement_id": "n13", "phase": "expr" }
{ "seq": 8, "node_id": "n13", "kind": "enter", "visible_index": 4, "phase": "stmt", "value": false, "branch": "else" }
{ "seq": 9, "node_id": "n16", "kind": "command", "visible_index": 5, "phase": "unit", "unit_index": 1, "unit_count": 1, "call_stack": ["main"], "outcome": "ok" }
```
- 산술 식(`value_*`·`op_*`·`compare_*`·`logic_*`)은 trace에 넣지 않고 조건 설명 트리(§9.3)에만 둔다 — 기록이 2,000개 상한(DM)에 빨리 닿지 않게.
- 상한을 넘으면 앞에서부터 버리고 `trace_truncated = true`(DM §10.8). 블록별 번호·횟수 표는 상한과 무관하게 유지.

### 9.3 "왜 이 조건이 참/거짓이었나" — 조건 설명 트리 (DBG-W)

`if`·`if_else`·`repeat_until` 머리 단계마다, 그 단계 직전에 평가된 식 노드들로 트리를 만든다: 노드마다 `{node_id, block_id, value, reason_key, args}`. 편집기는 조건 블록 옆 말풍선에 위에서 아래로 보여 준다(한 단계 모드에서 자동, 자동 실행 중에는 조건 블록을 누르면). 감지 노드의 `args`에는 언제나 **`tick`**(= `SenseResult.tick`, 그 감지가 기준으로 삼은 틱 — `sense_blocked`는 `tick + 1`, 나머지는 현재 틱, D-031)과 `x`·`z`(검사한 칸)가 들어간다. 화면은 아이에게 틱을 "박자"로 보여 준다(UI_UX_SPEC §6.15 박자 칩).

| 식 | `reason_key` (`core.debug.*`) | ko 예시 | en 예시 |
|---|---|---|---|
| `sense_blocked` = 예 (`wall`) | `sense.blocked.wall` | 앞 칸에 벽이 있어서 '예' | There is a wall ahead, so: yes |
| 〃 (`void`·`water`·`edge`) | `sense.blocked.void` / `.water` / `.edge` | 앞이 구멍(물·섬 끝)이라서 '예' | A hole (water, the edge) is ahead, so: yes |
| 〃 (`void`, `entity_id` = 구름 발판 — 다음 틱에 `gone`) | `sense.blocked.void.cloud` (`{tick}`) | 앞으로 가면 구름이 없어서 '예' (박자 {tick}) | If Boko steps now, the cloud will be gone, so: yes (beat {tick}) |
| 〃 (`obstacle`·`npc`·`door_closed`) | `sense.blocked.obstacle` … | 앞에 바위(친구·닫힌 문)가 있어서 '예' | A rock (a friend, a closed door) is ahead, so: yes |
| 〃 (`height`) | `sense.blocked.height` | 앞 칸 높이가 달라서 '예' — 점프해 볼까? | The next tile is higher or lower, so: yes — maybe jump? |
| `sense_blocked` = 아니요 | `sense.blocked.clear` | 앞 칸으로 갈 수 있어서 '아니요' | The way is clear, so: no |
| 〃 (`clear`, 앞 칸 = 다음 틱에 `solid`인 구름 발판) | `sense.blocked.clear.cloud` (`{tick}`) | 앞으로 가면 구름이 있어서 '아니요' (박자 {tick}) | If Boko steps now, the cloud will be there, so: no (beat {tick}) |
| `sense_item` 예 / 아니요 | `sense.item.item_here` / `.no_item` | 발밑에 보석이 있어서 '예' / 발밑에 주울 것이 없어서 '아니요' | |
| `sense_goal` 예(`on_goal`·`goals_met`) / 아니요 | `sense.goal.on_goal` / `.goals_met` / `.not_goal` | 목표 칸 위라서 '예' / 목표를 다 이뤄서 '예' / 아직 목표가 아니라서 '아니요' | |
| `compare_less` | `compare.less` | {left} < {right} → '예'/'아니요' | |
| `logic_and` | `logic.and` | 둘 다 '예'여야 '예' — 왼쪽 {l}, 오른쪽 {r} | Both must be yes — left {l}, right {r} |
| `logic_or` · `logic_not` | `logic.or` · `logic.not` | 하나라도 '예'면 '예' / 반대로 바꿔서 {v} | |
| `value_variable` | `value.variable` | {name}은(는) 지금 {value} | {name} is {value} now |
| 반복 머리 | `loop.times` / `loop.until.continue` / `loop.until.exit` / `loop.forever` | 3번 중 2번째 / '목표에 왔나?'가 '아니요'라서 한 번 더 / '예'가 되어서 반복 끝 / 계속 반복 {n}번째 | |

```gdscript
# core/application/coding/condition_explanation.gd — v0.4.1(Queen D-057 CR-4)
class_name ConditionExplanation
extends RefCounted
var statement_id: String          # 판단한 문장(if·if_else·repeat_until 머리)
var value: bool                   # 조건 값
var branch: StringName            # &"then" | &"else" | &"enter" | &"exit" …(StepResult.branch와 같은 값)
var nodes: Array[Dictionary]      # {node_id, block_id, value, reason_key, args} — 화면에 보일 순서(위에서 아래)
```

감지 결과의 `checked_cell`은 보드에 잠깐 표시(앞 칸 테두리), `entity_id`가 있으면 그 오브젝트를 반짝인다.

- **화면이 한 문장만 보일 때**(v0.4.12 — BUG-0108): 그 판단이 **그렇게 나온 쪽**의 노드를 고른다 — logic_or = 예인 쪽 · logic_and(아니요) = 아니요인 쪽 · 둘 다면 감지가 있는 쪽 · logic_not = 안쪽 물음.

### 9.4 한 단계 실행 때 보여 줄 정보 (`get_step_info() -> StepInfo`)

| 항목 | 내용 | 원천 |
|---|---|---|
| 지금 블록 | `statement_id` + 블록 이름 + 단계 번호 | 마지막 보이는 StepResult |
| 박자 | 지금 `tick`과 다음 틱 예고(구름 발판이 있는 스테이지만 — "다음: 구름 생김") | **표현까지 끝난 상태**의 `tick`(아래 C6-1) + `TimedPlatformRule.is_solid(params, tick + 1)`(params = `set_cloud_params`로 받은 값) |
| 진행 표시 | 명령 "2/3", 반복 "3번 중 2번째" | `unit_*`, `iteration*` |
| 판단 | 분기·반복 결정과 조건 설명 트리(§9.3) | 직전 식 평가 |
| 함수 위치 | "함수 ★ 안" (호출 스택을 함수 프리셋 이름으로) | `call_stack` |
| 변수 | 이름 = 값 목록(바뀐 것은 반짝) — REQ-BLOCK-020 "실행 중 현재 값". **한 단계 모드만이 아니라 자동 실행 중에도** 화면이 프레임마다 `BlockEditor.show_variable_values(info.variables)`로 변수 띠에 반영하고 끝난 뒤에도 남기며 IDLE에서 비운다(v0.4.5 — Queen D-065 C6-6, AR §7.2) | `vm.get_variables()` |
| 보코 | 칸·방향 화살표·높이·인벤토리(보석·열쇠·소포 수)·연료 | `world.snapshot()` |
| 방금 일어난 일 | 마지막 명령의 이벤트 요약("보석을 주웠어", "콩! 벽이야", "구름이 생겼어") | `CommandOutcome.events`·`warning` |

```gdscript
# core/application/coding/step_info.gd — v0.4.1(Queen D-057 CR-5): 위 표의 항목을 필드로
class_name StepInfo
extends RefCounted
var statement_id: String          # 지금 블록
var block_id: StringName
var visible_index: int            # 단계 번호(1부터)
var tick: int                     # 박자 — 표현까지 끝난 상태의 틱(v0.4.5 C6-1 — 시뮬레이션이 한 명령 앞선 값이 아님)
var next_tick_cloud: Dictionary   # 구름 발판이 있는 스테이지만: entity_id → 다음 틱에 solid인가(TimedPlatformRule.is_solid(params, tick + 1)) — tick과 같은 기준
var tick_cloud: Dictionary        # v0.4.12 — 구름 발판이 있는 스테이지만: entity_id → 지금(tick) solid인가(next_tick_cloud와 견줘 바뀌는지 안다)
var unit_index: int               # 명령 단위 k/n
var unit_count: int
var iteration: int                # 반복 몇 번째 / 전체(모르면 -1)
var iteration_total: int
var branch: StringName
var condition: ConditionExplanation   # 직전 판단(§9.3), 없으면 null
var call_stack: PackedStringArray
var callers: PackedStringArray    # v0.4.12 — 지금 들어와 있는 함수들을 부른 블록 node_id, 바깥부터(call_stack에서 "main"을 뺀 차례)
var variables: Dictionary         # variable_id → int(vm.get_variables())
var actor: Dictionary             # world.snapshot().actor — 칸·높이·방향·인벤토리·자원
var last_events: Array[SimulationEvent]   # 방금 일어난 일
var last_warning: FailureInfo     # 마지막 명령의 비종료 경고, 없으면 null
```

- **화면은 프레임마다 당겨 쓴다**(v0.4.5 — Queen D-063 CR-H3, P3-H N-H05): 화면은 `step_info_changed`를 **구독하지 않고** 프레임마다 한 번(`CodingEditorScreen.refresh_run_view()`) `get_step_info()`·`get_block_run_counts()`·`get_path_cells()`·`get_goal_status()`를 읽는다. 구독하면 디버거가 VM 단계마다 StepInfo(월드 스냅숏 복사 포함)를 만들어 프레임당 최대 `frame_step_budget`번이 된다(구독 시 단계당 +4.5~6 µs — P3-M `PHASE3_NOTES_M.md` §4.1). `step_info_changed`·`trace_appended`는 "바뀜" 알림으로 남는다(시험·도구용).
- **박자 파라미터의 출처**(v0.4.5 — Queen D-058 CR-E3, P3-E N-E21): `BoardSnapshot`에는 구름 파라미터가 없다 — 스테이지를 아는 쪽이 `set_cloud_params(entity_id → {period, solid_ticks, phase})`로 1회 넣는다(화면 실행 = `StageSession`이 컨트롤러를 만들 때 `cloud_params()`로, AR §5.14.5). 넣지 않으면 `next_tick_cloud`는 빈 사전이다.

### 9.5 실행 순서 표시 (REQ-EXEC-015)

- 블록 배지: 블록마다 **마지막 실행 번호**와 실행 횟수(×3). 설정 `show_step_numbers`(DM §12.4)가 끄면 숨김. 이미 실행한 블록은 옅게 칠해 "지나간 길"이 보인다.
- 보드 발자국: `actor_moved`·`actor_jumped`·`actor_conveyed`의 칸을 순서대로 — `get_path_cells() -> Array[Vector2i]`.
- 같은 정보가 RunReport.trace로 남아 실패 설명·결과 화면에서 다시 쓰인다.

### 9.6 API

```gdscript
class_name ExecutionDebugger
extends RefCounted
signal trace_appended(entry: TraceEntry)
signal step_info_changed(info: StepInfo)
func begin_run(generation: int, program: ProgramModel, registry: BlockRegistry, exploration: bool = false) -> void: ...   # v0.4.6 넷째 선택 인수(DBG-G3)
func on_step(result: StepResult, vm: ProgramInterpreter) -> void: ...
func on_outcome(command: Command, outcome: CommandOutcome, world: ProgramWorldPort, presented: bool = true) -> void: ...   # v0.4.6 넷째 선택 인수(DBG-G1)
func get_trace() -> Array[TraceEntry]: ...
func is_trace_truncated() -> bool: ...
func get_step_info() -> StepInfo: ...
func get_condition_explanation(statement_id: String) -> ConditionExplanation: ...   # 그 문장의 마지막 판단
func get_block_run_counts() -> Dictionary: ...         # node_id → {count, last_visible_index}
func get_path_cells() -> Array[Vector2i]: ...
func get_goal_status() -> Array[GoalStatus]: ...   # v0.4.5 Queen D-065 C6-1 — 표현까지 끝난 상태의 목표 진행(아래 규칙)
func explain(failure: FailureInfo) -> FailureExplanation: ...          # §10
func explain_validation(issue: ValidationIssue) -> FailureExplanation: ...
func clear() -> void: ...
## v0.4.5(Queen D-058 CR-E3·CR-E4 — P3-E N-E14·N-E21, 더하기만)
var next_hint_level: int = 0       # 아직 열지 않은 다음 힌트 단계(0 = 제안 없음) — 세션이 넣고 explain()이 suggest.hint_level로 쓴다(§10.2)
func bind_world(world: ProgramWorldPort) -> void: ...                 # 감지 설명·한 단계 정보·목표 진행이 보는 월드 — 컨트롤러가 prepare·실행 시작 때 넣는다
func set_cloud_params(params_by_entity: Dictionary) -> void: ...      # entity_id → {period, solid_ticks, phase}(§9.4) — 세션이 1회
```

**디버거 선택 인수 둘**(v0.4.6 — Queen D-066, P3-I N-I-01·N-I-08 · 변경 요청 ①, 기본값이 있어 세 인수 호출은 그대로):
- `begin_run(..., exploration: bool = false)` — 컨트롤러 `_start_run`이 해 보기(즉시 실행 — 둘러보기) 실행이면 `true`를 넘긴다. 디버거는 그 실행에서 목표 진행을 갱신하지 않는다(DBG-G3).
- `on_outcome(..., presented: bool = true)` — 컨트롤러는 한 명령에 두 번 부른다: **디스패치가 돌려준 때 `presented = false`**(결과만 — 실행 기록 결과·발자국·방금 일어난 일·경고. 부딪힌 명령이 프로그램 마지막이어도 경고 말풍선이 부딪히는 연출과 함께 뜨게 — 실측 IT-LO-03), **표현이 끝난 때 `presented = true`**(DBG-G1·G4의 표현 기준 상태 — 목표 진행·`StepInfo.tick`·`actor`·`next_tick_cloud`를 월드에서 읽음: ① 완료 통지(EC-SEQ1 — EC-W1 감시 완료 포함) ② 정지(`sync_to` 뒤) ③ 표현 대기 중 시간 한도(R-α A7 — `sync_to` 뒤)). 같은 seq의 결과는 한 번만 기록한다(InstantPresenter는 완료가 먼저 온다). 발자국(`get_path_cells`)은 디스패치 기준 그대로(DBG-G에 없음).

**`get_goal_status()` — 표현 기준 목표 진행**(v0.4.5 — Queen D-065 C6-1, R-α A3):

| ID | 규칙 |
|---|---|
| DBG-G1 | 값 = **표현까지 끝난 상태**의 `world.evaluate_goals()` — 마지막으로 **표현이 끝난**(완료 통지를 받은 — EC-SEQ1, EC-W1 감시 완료 포함) 명령까지 반영된 보드에서, 그 명령의 결과 처리(**`presented = true`인** `on_outcome` — v0.4.6) 때 평가해 둔 목록(`StageDefinition.goals` 순서, DM §7.5). 시뮬레이션은 명령을 즉시 적용하므로(CD-1) 지금 월드를 바로 평가하면 보코가 닿기 **전에** 목표가 1/1로 보인다 — 그 값을 내지 않는다 |
| DBG-G2 | `prepare()`·`reset()`(IDLE) 뒤 = **그 보드의 처음 상태 값**(디버거를 지운 뒤 처음 상태에서 평가 — §6.3 IDLE 불변식). 실행이 끝나면(ENDING 진입·STOPPED) 끝 스냅숏 기준 = `RunReport.goal_status`와 같은 값 — 끝날 때 3D는 시뮬레이션 자리와 같거나(마지막 명령의 표현 완료 뒤) `sync_to`로 맞춰지므로(stop·EC-W1·시간 한도) 그 값이 곧 표현 기준이다. 다음 prepare까지 그대로 둔다 |
| DBG-G3 | **해 보기(즉시 실행 — 둘러보기) 실행은 갱신하지 않는다** — 목표 칩은 해 보기 전 값 그대로(IX-R2 "성공 아님·시도로 세지 않음"과 같은 뜻 — 해 보기로 깃발에 닿아도 칩이 1/1이 되지 않는다, Queen D-063 R-β ①). EXPLORED에서 Run·Step이 prepare하면 DBG-G2대로 처음 상태 값 |
| DBG-G4 | `StepInfo.tick`·`next_tick_cloud`도 같은 **표현 기준**이다(시뮬레이션이 한 명령 앞선 틱을 보이지 않게) |
| DBG-G5 | 화면(목표 칩·박자 구슬·박자 칩)은 목표 진행·박자를 **이 질의 + `StageSession.cloud_params()` + `StepInfo`로만** 읽는다 — 세션의 월드 포트를 받아 `snapshot()`·`evaluate_goals()`를 직접 부르지 않는다(AR §2.4 R-14 ② — Queen D-065 C6-7) |

> **어린이 관점 확인**: 한 단계씩 누르면 "앞 칸에 벽이 있어서 '예' → 오른쪽으로 돌아"처럼 보코의 생각이 말풍선으로 나온다. 구름 앞에서는 "앞으로 가면 구름이 없어서 '예'"처럼 **지금이 아니라 다음 걸음**을 말해 준다. 변수 값이 바뀌면 숫자가 반짝여 "연료가 3에서 2가 됐네"를 바로 본다.

## 10. 실패 원인 설명 카탈로그

관련 REQ: EXEC-016·017, PROG-017·018·019, CHAR-008, UI(실패 표시) / 원칙: D-026 / 데이터: DM §10.6 FailureInfo, §7.8 Hint

### 10.1 문구 원칙 (D-026·**D-035** 톤 — 문장 최종본은 UI_UX_SPEC §1.4·§6.8·§6.9가 다듬는다)

1. **톤 = 친근한 반말, 권유형**(D-035, REQ-UI-904): 아이가 보는 실행 피드백 — 실패·경고·검증 안내·감지 설명·힌트 연결(tip) 문장 — 은 보코·친구가 말하듯 쓴다("보코가 구멍에 빠졌어.", "구멍 앞에서 멈춰 볼까?"). 해요체는 설정·보호자 공간에만(이 문서의 카탈로그에는 없다). 아래 표의 ko 예시는 이 규칙으로 쓴 초안이다(v0.1의 해요체 예시를 수정 라운드 1에서 바꿈).
2. **주어는 보코**, 아이를 탓하지 않는다: "보코가 구멍에 빠졌어"(○) / "틀렸어·실패·오류·잘못"(✕).
3. **무엇이·어디서**를 한 문장으로, 그다음 **해 볼 것** 한 문장(정답이 아님). 실패 설명 한 줄 ko 30자 안(UI_UX_SPEC §1.3 상한).
4. 첫머리 위로 한마디(`cheer_key`): "아깝다!", "거의 다 왔어!", "괜찮아!" 중 하나(돌아가며).
5. 정답(기준 해답)은 실패 설명에 **절대 넣지 않는다**(원문 §8, REQ-PROG-018). 힌트는 아이가 힌트 버튼을 누를 때만 단계대로 열린다.
6. 그림이 먼저: 보드 표시 + 블록 표시가 글보다 먼저 눈에 들어오게(원문 §9.1 "과도한 텍스트 최소화"). **표시 색(Queen 확정)**: 종료 실패(§10.3)의 칸 고리·블록 "!" 배지 = **주황**(`oops.orange` — 빨강 쓰지 않음, D-035, UI_UX_SPEC UX-R22) / 실행이 계속되는 비종료 경고(§10.4, D-032)의 칸 테두리·배지 = **노랑**(`warn.yellow`) / 실행 전 검증 오류 테두리·블록 수 초과 = 주황(QD-9).
7. 경고(비종료)는 실행 중 작은 아이콘, 끝난 뒤 "이것도 살펴볼까?"로 모아서 — 실행을 끊지 않는다.

### 10.2 FailureExplanation (화면용 모델 — ExecutionDebugger가 FailureInfo·ValidationIssue에서 만든다)

`{code, terminal, cheer_key, message_key, message_args, tip_key, node_id, mark_cells: Array[Cell], board_marker: StringName, block_marker: &"shake"|&"glow"|&"outline", suggest: {try_step: bool, hint_level: int}}`
- `message_key` = FailureInfo의 `message_key`(`core.fail.<code>` 또는 변형), `tip_key` = `hint_key`(`core.fail.<code>.hint`).
- `cheer_key`(v0.4.3, Queen D-058 CR-E2) = 종료 실패는 `core.fail.cheer.so_close`·`core.fail.cheer.almost`·`core.fail.cheer.its_ok`를 explain 호출마다 돌아가며, 검증 안내는 `core.validate.cheer`, 비종료 경고는 머리말 없음. **`cheer`는 예약 이름이다 — 실패 코드(DM §10.6)·검증 코드(§4.2·§4.3)가 아니다.** 변형 메시지의 `tip_key` = 그 변형 키 + `.hint`.
- `suggest.hint_level` = 아직 열지 않은 **다음 힌트 단계**(0이면 제안 없음). 연속 실패가 설정 `offer_hints_after_failures`(기본 2)회 이상이면 힌트 버튼을 반짝인다(자동으로 열지 않는다).
- `suggest.try_step` = 한도·무한 반복·목표 미달처럼 "어디서 어긋났는지 따라가 보면 좋은" 실패에서 true → "한 단계씩 실행해 볼까?" 버튼.

### 10.3 종료 실패 (terminal = true)

| `code` | 원인 | `message_key` | ko 예시 | en 예시 | 보드 표시 | 블록 표시 | 연결 힌트(`tip`) |
|---|---|---|---|---|---|---|---|
| `fell_void` | 구멍·보드 밖·새 틱에 사라진 구름 발판 칸으로 이동/점프 | `core.fail.fell_void` | 보코가 구멍에 빠졌어. | Boko fell into a hole. | 그 칸 **주황** 고리 + 떨어짐 연출(`fail{kind:fall}`), 보드 밖이면 섬 끝 표시 | 그 명령 블록 흔들기 | 구멍 앞에서 멈추거나 돌아가 볼까? |
| 〃 (컨베이어가 옮김) | `args.cause=conveyor` | `core.fail.fell_void.conveyor` | 컨베이어가 보코를 구멍으로 옮겼어. | The conveyor carried Boko into a hole. | 컨베이어 화살표 + 떨어진 칸 | 마지막 이동 블록 | 컨베이어가 어디로 가는지 화살표를 볼까? |
| 〃 (서 있던 구름이 사라짐 — D-031) | `args.cause=vanish`(SIM-TK ②) | `core.fail.fell_void.vanish` | 구름이 사라져서 보코가 떨어졌어. | The cloud faded away and Boko fell. | 그 칸 주황 고리 + 흩어진 구름 윤곽 + 박자 칩 강조(UI_UX_SPEC §6.15) | 그 틱을 쓴 명령 블록(예: `wait`) 흔들기 | 구름 박자를 보고 언제 건널지 세어 볼까? |
| `fell_water` | 물로 | `core.fail.fell_water` | 첨벙! 보코가 물에 빠졌어. | Splash! Boko fell into the water. | 물 튀김 + 칸 테두리 | 흔들기 | 다리를 펼 방법이 있을까? |
| 〃 (이번 실행에서 스위치가 접은 다리 — v0.4.7) | `args.cause=bridge_folded`: 떨어진 칸의 다리가 스테이지 **시작 상태 = 펼침**(링크 켜짐 상태)이고 지금 = 접힘(링크 꺼짐 상태). 처음부터 접힌 다리는 위 기본 문장. `fell_void`도 같은 변형(`core.fail.fell_void.bridge_folded`) | `core.fail.fell_water.bridge_folded` | 다리가 접혀서 물에 빠졌어. | The bridge folded and Boko fell in the water. | 물 튀김 + 칸 테두리 + 스위치 → 다리 연결 표시(UI_UX_SPEC 6.17절) | 흔들기 | 스위치를 눌러서 다리가 접혔을까? |
| `out_of_fuel` | 연료 부족 | `core.fail.out_of_fuel` | 연료가 다 떨어졌어. | Out of fuel — Boko can't move. | 연료 게이지 깜빡 + 보코 제자리 | 그 이동 블록 | 연료 전지를 먼저 주워 볼까? |
| `conveyor_loop` | 컨베이어가 빙빙 돎 | `core.fail.conveyor_loop` | 컨베이어가 보코를 계속 돌리고 있어. | The conveyors keep spinning Boko around. | 고리 칸들 표시 | 그 이동 블록 | 스위치로 컨베이어를 꺼 볼까? |
| `goals_not_met` | 프로그램이 끝났는데 목표 미달(첫 미달 목표 — `args.goal_index`, `args.goal_type`, `current`, `required`, `left`) | `core.fail.goals_not_met.<goal_type>` | (아래 줄) | | 못 이룬 목표 대상 표시 | 마지막 블록 옆 "여기서 끝났어" — `FailureInfo.node_id` = **마지막 보이는 단계의 문장**(마지막 `node_entered` — 반복으로 끝나면 그 반복 블록), `command_seq` = **마지막으로 디스패치한 명령의 seq**(없으면 −1). 채우는 곳 = 컨트롤러(EC-G2 — v0.4.5, Queen D-061 CR-G4) | 목표 패널을 다시 볼까? |
| 〃 `reach` | `args.n`(v0.4.5 — Queen D-065 Q6 (a), P3-B N-B14) = 끝 스냅숏의 보코 칸에서 그 목표 칸까지 **맨해튼 거리**(가로 + 세로 칸 수 — 높이·막힘은 보지 않는다. 목표 `cell`이 null이면 가장 가까운 `goal` 타일). 만드는 곳 = `StageEvaluator.goals_not_met_failure`(목표 칸은 시뮬레이션·스테이지가 안다 — 넘기는 방법은 구현, DM §10.6) | `.reach` | 거의 다 왔어! 깃발까지 {n}칸 남았어. | Almost! {n} more tiles to the flag. | 목표 칸 반짝 + 보코에서 거리 | 〃 | 몇 칸 더 가야 할까? |
| 〃 `collect_all` / `collect_count` | `args.item`(v0.4.5 — R-β ⑤, Queen D-065) = 그 목표의 대상 종류(`entity_type` — `gem`·`coin`·`key`·`package`·`fuel_cell`). 문장은 종류를 박지 않고 `{item}`으로 쓴다(v0.4.4 "보석이 …"는 목표가 열쇠·소포여도 보석이라고 했다). 화면에 보이는 이름 = 메커닉 이름 키 `core.mechanic.<item>.name`(DM §6.2)의 번역 — 이름으로 바꾸는 자리는 문장을 그리는 화면(인수 값 번역 — UI_UX_SPEC) | `.collect_all` / `.collect_count` | {item} {left}개가 남았어. | {item}: {left} still to find. | 남은 대상 반짝 | 〃 | 그 위에서 손을 써 볼까? |
| 〃 `deliver` | | `.deliver` | {npc}에게 아직 {item}을(를) 안 건넸어. | {npc} hasn't got the {item} yet. | NPC 머리 위 "?" | 〃 | 친구 앞에서 손을 써 볼까? |
| 〃 `activate_all` / `entity_state` | | `.activate_all` / `.entity_state` | 아직 꺼진 장치가 {left}개 있어. / 문이 아직 닫혀 있어. | {left} devices are still off. / The door is still closed. | 그 오브젝트 반짝 | 〃 | 장치 위에 서서 손을 써 볼까? |
| 〃 `entity_state` "그대로 둬"(v0.4.7) | 목표 상태 = 그 엔티티의 **시작 상태**(주기 엔티티는 틱 0 상태)인데 못 이룸 = 이번 실행이 바꿔 버림 — `GoalStatus.message_args.keep`(메모리 값). 바꿔야 하는 목표는 위 기본 문장 | `.entity_state.keep` | 그대로 둬야 할 것이 바뀌었어. | Something that had to stay the same was changed. | 그 오브젝트 반짝 | 〃 | 어디서 손을 쓰면 안 됐을까? |
| 〃 `resource_at_least` | | `.resource_at_least` | 연료가 {need}만큼 있어야 해. 지금은 {have}. | Need {need} fuel, have {have}. | 연료 게이지 | 〃 | 연료를 얼마나 쓰는지 세어 볼까? |
| `step_limit` | VM 단계 한도 | `core.fail.step_limit` | 너무 오래 걸려서 멈췄어. | Boko thought for too long, so we stopped. | 보코 "어질어질" | 가장 안쪽 반복 반짝 | 반복이 언제 끝나는지 살펴볼까? (`try_step`) |
| `command_limit` | 명령 한도 | `core.fail.command_limit` | 너무 많이 움직여서 멈췄어. | Boko has moved too much and needs a rest. | 〃 | 〃 | 더 짧게 만들 수 있을까? |
| (forever 안의 한도) | 위 둘·`time_limit`이 `repeat_forever` 안에서 | `core.fail.forever_limit` (DM §7.5) | '계속 반복'이 멈추지 않았어. 목표에 닿으면 저절로 끝나. | "Repeat forever" didn't stop. It ends by itself at the goal. | 〃 | 그 계속 반복 블록 | 목표로 가는 길이 맞는지 볼까? |
| `call_depth_limit` | 호출 깊이 | `core.fail.call_depth_limit` | 함수가 너무 깊이 이어져서 멈췄어. | Functions went too deep, so we stopped. | — | 그 호출 블록 | 함수가 다른 함수를 몇 번 부르는지 볼까? |
| `time_limit` | 실행 시간 | `core.fail.time_limit` | 시간이 너무 오래 걸려서 멈췄어. | It took too long, so we stopped. | 시계 아이콘 | 가장 안쪽 반복 | 반복을 줄여 볼까? |
| `endless_loop` | 같은 상태 되풀이(§5.9) | `core.fail.endless_loop` | 보코가 같은 일을 끝없이 되풀이하고 있어. 멈추는 방법이 필요해! | Boko keeps doing the same thing forever. It needs a way to stop. | 되풀이 구간 발자국 강조 | 그 반복 블록 반짝 | '될 때까지 반복'의 조건을 바꿔 볼까? |
| `value_out_of_range` | 계산·입력 범위 밖 | `core.fail.value_out_of_range` / `.input` | 숫자가 너무 커졌어({value}). {min}~{max} 사이여야 해. / 칸 수는 {min}~{max}야. 지금은 {value}. | The number got too big ({value}). | — | 그 계산·블록 + 값 표시 | 변수 값을 단계별로 살펴볼까? |
| `internal_error` | 엔진 내부 문제(정상 흐름에서는 없음) | `core.fail.internal_error` | 앗, 잠깐 문제가 생겼어. 처음 자리에서 다시 해 볼까? | Oops, something went wrong. Shall we try again? | — | — | (로그에 상세) |

### 10.4 비종료 경고 (terminal = false — 실행은 계속)

| `code` | 원인 | `message_key` | ko 예시 | en 예시 | 실행 중 표시 | 끝난 뒤 |
|---|---|---|---|---|---|---|
| `blocked` | 벽·장애물·NPC·닫힌 문 / 높이 차 | `core.warn.blocked.<reason>` (`wall`·`obstacle`·`npc`·`door_closed`·`height`) | 콩! 벽이야. / 높이가 달라. 점프해 볼까? | Bonk! A wall is in the way. / Too high to walk — try a jump? | 보코 "콩" + 앞 칸 **노란** 테두리 + 작은 노란 "!" | "벽에 {n}번 부딪혔어" |
| `too_high` | 점프 높이 차 2 이상 | `core.warn.too_high` | 너무 높아(낮아)! | Too high (or too low) to jump. | 점프 시도 연출 + 칸 노란 테두리 | 모아서 |
| `interacted_nothing` | 손 쓸 대상 없음·이미 켜짐·이미 열림·쓸 수 없는 것 | `core.warn.interacted_nothing.<reason>` | 여기엔 손 쓸 게 없네. / 이미 켜져 있어. | Nothing to use here. / It's already on. | 보코 "갸웃" | 모아서 |
| `door_locked` | 열쇠 없이 문 / 스위치 전용 문 | `core.warn.door_locked.needs_key` / `.needs_switch` | 문이 잠겼어. 열쇠가 필요해! / 이 문은 스위치로 열려. | The door is locked — you need a key. / This door opens with a switch. | 자물쇠 아이콘 | 모아서 |

경고 문구는 `core.warn.*`(DM §3.2 예약 접두)이고 FailureInfo `message_key`에 그대로 들어간다. 경고 표시는 **노랑**(`warn.yellow`) — 종료 실패의 주황 고리·패널과 색과 모양이 달라 아이가 "멈췄다(실패)"와 "부딪혔지만 계속 간다(경고)"를 구분한다(UI_UX_SPEC §6.9, Queen 확정 색 규칙).

### 10.5 검증 문제(§4)의 표시

ValidationIssue도 같은 FailureExplanation 모델로 보인다: `cheer_key` = "아직 준비가 덜 됐어", `message_key` = `core.validate.<code>`, `block_marker = outline`(**주황** 테두리 — D-035), 보드 표시 없음. 실행 전이므로 별·코인·시도 횟수와 무관.

### 10.6 매핑 완전성 (REQ-EXEC-016 "매핑 누락 0 자동 검사")

`FailureCodes.ALL`(§10.3·10.4의 모든 코드와 변형 키)과 `ValidationCodes.ALL`(§4.2·4.3)을 domain 상수로 두고, 테스트 DBG-T06이 각 코드의 `message_key`·`tip_key`가 `ko`·`en` Core 카탈로그에 모두 있는지 검사한다. 새 코드를 넣으면 이 테스트가 문구 누락을 잡는다.

> **어린이 관점 확인**: 실패하면 먼저 그림(빠진 구멍, 남은 보석)이 주황 고리로 보이고, "아깝다! 보코가 구멍에 빠졌어." 다음에 "구멍 앞에서 멈추거나 돌아가 볼까?"처럼 할 일 하나만 나온다. 구름이 사라져 떨어지면 "구름 박자를 보고 언제 건널지 세어 볼까?"로 `wait`를 떠올리게 한다. 정답은 보여 주지 않고, 두 번쯤 막히면 힌트 버튼이 반짝인다.

## 11. 즉시 실행 — 블록 하나를 바로 실행해 보기 (D-018 — **채택**, D-055 OD-15)

관련 REQ: BLOCK-903(Could), EXEC-008 / PRD Q-08, AR U-AR-09 — **v0.4: 사용자가 채택**(D-055 OD-15 — "해 보기"·"기록하기" 넣음, 다시 보여 주기는 P6 여유 시). 계약 = ARCHITECTURE v0.9.5 §5.11(`instant_run`·`EXPLORED`·`exploration_goals_reached`), 전이 = §6.2, 보고서 = DATA_MODEL v0.7.4 §10.8(Queen D-056 C-3).

### 11.1 무엇인가

팔레트 블록이나 프로그램 안 블록에 붙은 작은 ▶를 누르면 **그 블록(안쪽 블록 포함) 하나만** 지금 보드 상태에서 바로 실행한다. 원문 §2.3 방식 B "캐릭터 명령 실행형"을 문자 그대로 체험하는 "리모컨" 놀이 — "`점프`가 뭐 하는 블록이지?"를 보코로 바로 확인.

### 11.2 같은 엔진으로 (D-018)

| 단계 | 동작 |
|---|---|
| IX-1 | 대상 노드를 깊은 복사해 `main = [그 노드]`인 프로그램을 만든다(프로그램 안 블록이면 **같은 node_id**를 유지해 그 블록이 강조되게, 팔레트 블록이면 임시 ID). 자동 채움(§3.6) 적용 |
| IX-2 | `ProgramValidator`로 스테이지 문맥 검증(팔레트 적용, `max_blocks`는 적용 안 함 — 블록 1개). 오류면 보통 검증 말풍선 |
| IX-3 | 컨트롤러 진입점 `instant_run(program) -> Array[ValidationIssue]`(v0.4 — AR v0.9.5 §5.11, Queen D-056 C-3): 세대 +1 → **보드를 처음으로 되돌리지 않고** 지금 상태에서 같은 VM·디스패처·시뮬레이션으로 실행(`started_by = instant` — DATA_MODEL v0.7.4 §10.8). 보드 `tick`도 되돌리지 않고 **이어서 센다** — 구름 박자가 끊기지 않는다(D-031) |
| IX-4 | 끝나면 RunReport(`exploration = true`)를 만들되 StageManager는 **평가·보상·시도 횟수·별에 쓰지 않는다** |

### 11.3 규칙

| ID | 규칙 |
|---|---|
| IX-R1 | 상태: IDLE·STOPPED와 새 상태 **`EXPLORED`**(즉시 실행으로 보드가 처음과 달라진 상태, 편집 가능)에서만. 실행 중·일시정지 중에는 ▶ 비활성. SUCCEEDED·FAILED에서는 먼저 자동 Reset(떨어진 보코에서 이어 가지 않게) |
| IX-R2 | 즉시 실행으로 목표를 모두 이뤄도 **성공이 아니다**. "길을 찾았어! 이제 블록으로 프로그램을 만들어 볼까?" 배너(별·코인 없음 — 목표가 1개 이상일 때만, v0.4.5 Q-E3). 목표 진행 칩도 해 보기로 갱신하지 않는다(§9.6 DBG-G3) |
| IX-R3 | 즉시 실행에서 떨어지면 보통 실패 설명(§10)을 보이고 다음 즉시 실행 전에 자동 Reset |
| IX-R4 | EXPLORED에서 Run·Step·Restart를 누르면 prepare가 보드를 처음으로(틱 0 포함) 되돌린 뒤 보통 실행 — **프로그램 실행은 언제나 처음 상태에서** |
| IX-R5 | 실행 세대·편집 잠금·취소·한도는 보통 실행과 같다(같은 코드) |
| IX-R6 | (v0.4.1 — Queen D-057 Q-1) 즉시 실행이 **종료 실패**(낙하·한도·시간 등)로 끝나면 보통 실패와 같은 길: ENDING → FAILED, ENDING 진입 때 EC-END1대로 `run_concluded(report)`가 나가고(`report.exploration = true`) StageManager가 ARCHITECTURE ST-2로 평가하지 않는다. EC-END1에 예외를 두지 않는다. 실패 없이 끝나면 EXPLORED(§6.2 내부 사건 "즉시 실행의 끝" — `run_concluded` 없음) |

**다시 보여 주기**(v0.4.10 — P6-ED CR-ED-5, Queen D-114 Q-ED-1 · D-115 Q-CS-2, UI_UX_SPEC 6.12절 · U-UX-16 해소): 보상 화면 「🎬 다시 보여 주기」가 같은 프로그램을 **처음 자리에서** 평가 없이 다시 보여 준다. 진입점 `replay(program) -> Array[ValidationIssue]`(6.10절 — 새 옵션 `RunOptions.replay` 대신 메서드). 즉시 실행과 **같은 점**: 탐색 실행(`exploration = true`) — `run_started`를 내지 않아 `stats.runs_total`·시도를 세지 않고, 목표를 다 이루면 EXPLORED + `exploration_goals_reached(g)` + `run_finished`(`run_concluded`·평가·보상 없음 — IX-4), 종료 실패면 IX-R6과 같은 길(ENDING → FAILED, `run_concluded`의 보고서가 `exploration = true`라 평가하지 않음). **다른 점**: ① 받는 상태 = IDLE·STOPPED·EXPLORED·SUCCEEDED·FAILED(CLOSED·실행 중·연출 중 = 무시 + 로그, 빈 목록 · 프로그램이나 보드가 없으면 무시) ② 검증 = 보통 실행과 같음(`max_blocks` 포함) — 오류면 실행하지 않고 그 목록을 돌려준다 ③ 언제나 먼저 `reset()`(세대 +1 · 처음 보드)한 뒤 실행 — 끝난 자리에서 이어 가지 않는다 ④ `started_by = replay`. 6.2절 전이 표에 열을 더하지 않는다 — 위 ①~③이 그 열이다(시험 = P6-ED 1a·1b 시험).

### 11.4 선택 확장 "기록하기"(v0.4 — D-055 채택)

즉시 실행한 블록을 차례로 프로그램 커서 위치에 넣어 주는 토글 — 리모컨으로 길을 찾은 뒤 그대로 프로그램이 된다(방식 B → 방식 A 다리). 편집 연산은 보통 `InsertNode`(§3.2)라 되돌리기(undo)로 취소할 수 있다. 기록 중 ▶는 먼저 넣고 **넣은 노드**(새 node_id)로 IX-1 프로그램을 만들어 실행한다 — 넣은 블록이 강조된다(v0.4.5 — R-α A6: 별도 임시 블록으로 실행하면 넣은 블록이 강조되지 않았다).

### 11.5 위험과 완화

- 아이가 즉시 실행만으로 길을 다 찾고 프로그램을 만들지 않을 수 있다 → IX-R2(성공 아님) + "기록하기". 튜토리얼·W1 앞쪽 스테이지에서 블록 뜻을 익히는 용도로 GAME_DESIGN이 쓸 곳을 정한다.
- 테스트(REQ-BLOCK-903 수용 기준): **처음 상태에서** 블록 X 즉시 실행 결과 == `main=[X]` 프로그램 Run 결과(이벤트열·최종 스냅숏) — INST-T01.

> **어린이 관점 확인**: 새 블록이 나오면 ▶ 한 번으로 "아, 이렇게 움직이는구나"를 보고, 마음껏 눌러 봐도 별이나 코인이 줄지 않는다. 진짜 성공은 블록을 이어서 실행했을 때만 온다.

## 12. 평가 연결 — RunReport → StageResult 입력값 산출

관련 REQ: PROG-005·011~016·020, PROG-901·902, BLOCK-026, TEST-005·006·902 / 데이터: DM §5.6(블록 수), §7.7(Par·별점 공식), §10.8(RunReport), §10.9(StageResult) — **별점 기준 수치는 GAME_DESIGN 소관**. 이 절은 엔진이 넘기는 **입력값의 산출 규칙**만 정한다.

### 12.1 StageResult 필드별 출처

| StageResult (DM §10.9) | 만드는 곳 | 규칙 |
|---|---|---|
| `success` | StageEvaluator | `report.failure == null` ∧ `ended_by ∈ {finished, goals_met}` ∧ `goal_status` 모두 충족 |
| `stars` | StarRater | DM §7.7 공식(입력: success·blocks_used·commands_executed·par·StarRules) — 수치는 GAME_DESIGN |
| `blocks_used` | ExecutionController(prepare 때) → RunReport | 아래 EV-1 |
| `commands_executed` | VM 카운터 → RunReport | EV-2 |
| `steps_executed` | VM 카운터 | 정보용(평가에 쓰지 않음 권장) |
| `attempt_index` | StageManager | 저장 `attempts + 1`. **권장**: `ended_by ∈ {finished, failed, goals_met}`인 실행만 센다(Stop·즉시 실행 제외 — 아이가 중간에 멈춘 것을 "시도"로 세지 않음, U-CE-08) |
| `hints_used_max_level` | StageSession(힌트 패널) | 이번 도전에서 연 최고 단계 |
| `step_mode_used` | RunReport | `mode ≠ run` |
| `failure_code` | RunReport | `failure.code` 또는 null |
| `goal_status` | RunReport | 끝 시점 목표 상태 |

### 12.2 원문 §8 평가 5기준 → 엔진 입력값

| # | 원문 기준 | 엔진 값 | 산출 규칙 |
|---|---|---|---|
| 1 | 목표 달성 여부 | `success`, `goal_status[]` | §12.1. 실패면 별 0(기록 안 함), 성공이면 최소 1(PROG-901) |
| 2 | 사용한 블록 수 | `blocks_used` | **EV-1**: `prepare()` 시점 프로그램 복사본에서 `ProgramModel.count_blocks(registry)` = `functions`·`main`의 모든 노드(식 노드 포함) 중 `counts_as_block = true`인 것. `value_number`만 안 셈(BD-3). 실행되지 않은 블록(도달 불가·부르지 않은 함수)도 **센다** — 프로그램 크기의 기준. 잠긴 시작 블록도 센다 → **par는 시작 블록을 포함해 정한다**(GAME_DESIGN) |
| 3 | 명령 실행 횟수 | `commands_executed` | **EV-2**: VM이 발행한 단위 명령 수. 막힌 명령 1회는 **센다**(시도함), 막힘 뒤 건너뛴 단위는 안 셈(VM-R3), 즉시 실행은 안 셈. `goals_met`으로 끝나면 그 순간까지 |
| 4 | 효율성 | `blocks_used − par.blocks`, `commands_executed − par.commands` | 엔진은 두 차이값을 넘길 뿐. 효율 공식·별 경계는 GAME_DESIGN(DM §7.7 기본 공식이 이미 이 둘을 씀) |
| 5 | 문제 해결 과정 | `attempt_index`, `hints_used_max_level`, `step_mode_used` + 아래 제안 지표 | **별점을 깎는 데 쓰지 않는다**(D-026, DM §7.7). 업적·격려 문구·학습 가이드에만 |

문제 해결 과정 제안 지표(StageSession이 세션 동안 셈, 저장 `stats`로 누적 — 이름은 DM §11.3과 맞춤):

| 지표 | 정의 | 쓰임 예 |
|---|---|---|
| `fixed_after_failure` | 같은 세션에서 직전 실행이 실패였고 이번이 성공 | `retry_success_total` 업적(원문 §2.3 "직접 수정하고 다시 실행") |
| `used_step_after_failure` | 실패 뒤 Step을 써서 다시 도전 | "꼼꼼한 탐정" 격려·`step_mode_runs_total` |
| `runs_before_success` | 이번 성공까지의 실행 수(Stop 제외) | 학습 가이드(보호자용) |
| `warnings_count` | 성공 실행의 비종료 경고 수(부딪힘 등) | 격려 문구("이번엔 한 번도 안 부딪혔어!") |

### 12.3 경계 사례

| 경우 | 결과 |
|---|---|
| 성공 + 부딪힘 경고 있음 | 성공(경고는 별을 직접 깎지 않음 — 다만 부딪힌 명령이 `commands_executed`에 들어가 명령 기준 별에 영향 가능, GAME_DESIGN 판단 U-CE-10) |
| `repeat_forever`에서 `goals_met` | 성공. `commands_executed` = 그 순간까지 |
| 프로그램 끝, 목표 미달 | 실패(`goals_not_met`), 보상 0, 차감 없음(D-026) |
| Stop | StageResult를 만들지 않는다(평가·보상 없음). `stats.runs_total`은 실행 시작마다 센다 — 컨트롤러 신호 `run_started(generation, started_by)`(AMP-7)로 |
| 즉시 실행(v0.4 — D-055 채택) | StageResult 없음(`exploration = true` — ARCHITECTURE ST-2), `runs_total`에도 안 셈 |
| 구름 발판 위에서 프로그램이 끝남 | 틱이 더 넘어가지 않으므로 떨어지지 않는다(EC-G7, DM §6.3 TP-4). 목표를 이뤘으면 성공 |
| 서 있던 구름이 사라져 떨어짐 | 실패(`fell_void`, `message_key = core.fail.fell_void.vanish`), `commands_executed`에 그 명령 1개 포함(명령을 시작했으므로), 차감 없음 |
| 같은 프로그램을 또 Run | 같은 `blocks_used`·`commands_executed`·별(결정성) — 기준 해답 자동 검증(D-021, TEST-902)이 기대하는 성질 |

> **어린이 관점 확인**: 별은 "목표를 이뤘나, 블록을 얼마나 아꼈나"로만 정해지고, 힌트를 보거나 한 단계씩 실행하거나 여러 번 다시 해도 별이 줄지 않는다. 대신 "실패했지만 고쳐서 성공!" 같은 칭찬 배지가 붙는다.

## 13. 단위 테스트 목록 (GdUnit4 6.2.3 — ADR-0002)

관련 REQ: TEST-001(Program Model)·002(Program Validator)·003(Interpreter)·004(Command Dispatcher), TEST-024(자동화), EXEC-004·013·021·901·903, BLOCK-004~037·903, PROC-131~136 / 전체 계획·통합 테스트는 TEST_PLAN(B5) 소관

### 13.0 공통

- 파일: `tests/unit/coding/test_block_registry.gd`(REG) · `test_program_model.gd`(PM) · `test_program_validator.gd`(PV) · `test_program_interpreter.gd`(VM) · `test_command_dispatcher.gd`(CD) · `tests/unit/board/test_board_simulation.gd`(SIM — 원문 §14 "Command Dispatcher"가 명령을 적용하는 대상) · `tests/unit/coding/test_execution_controller.gd`(EC) · `test_execution_debugger.gd`(DBG) · `test_instant_run.gd`(INST, 즉시 실행 채택 시). 각 스위트 `extends GdUnitTestSuite`, 함수 이름 = 아래 "이름".
- **제품 대체 구현**(제품 코드, application — AR v0.3 §3.2, QD-1): `InstantPresenter`(`CommandPresenterPort` 구현, 같은 호출 안 완료)·`VirtualClock`(`ClockPort` 구현, OS 시간 없음). HeadlessRunner(§6.12)의 부품이며 테스트도 그대로 쓴다 — Mock이 아니다.
- 테스트 대역(`tests/support/`, AR §4.5 — 이름 접두 `Fake*`·`Recording*`·`Scripted*`·`InMemory*`·빌더): `FakeClock`(`advance(ms)`), `RecordingPresenter`(호출 기록·수동 완료·`alive` 토글), `ScriptedWorld`(ProgramWorldPort 대역: 감지 값 순서·명령 결과를 미리 정함, 호출 기록, 스냅숏 = 호출 수, `state_key()` = 호출 수 문자열, **`evaluate_goals()` 기본 = `[]`**(목표 없음 → 프로그램 끝 = 성공) + 선택적 목표 대본 — v0.4 Queen D-056 C-12. 실제 보드 의미가 필요한 ID는 실제 `BoardSimulation`으로 돈다), `ProgramBuilder`(AST 빌더 — `P.main([P.move(2), P.repeat(3, [P.move(1)])])`), `BoardFixtures`(텍스트 보드 → StageDefinition, 구름 발판 표기 `c(period, solid_ticks, phase)`), `MemoryLogSink`.
- **대역 API**(v0.4.1 — Queen D-057 CR-12~CR-16, 구현 P3 단계 1):
  - `ProgramBuilder`(정적, 쓰는 쪽 `const P := preload("res://tests/support/program_builder.gd")` — `const P := ProgramBuilder`는 상수 식이 아니라 파싱 오류(척추 실측)) — 노드·프로그램 = `Dictionary`(DATA_MODEL §5). `main(statements, functions = [], variables = [])`가 `boko.program`을 만들며 node_id `n1…`를 **앞순서**(main 문장 → functions, 노드마다 자신 → params 식(키 순) → 슬롯 condition·value·left·right·operand·body·then·else 순)로 주고 `next_node_seq`를 채운다. 블록 함수: `move(n)`·`back(n)`·`left()`·`right()`·`jump()`·`wait()`·`interact()`·`repeat(n, body)`·`until(cond, body)`·`forever(body)`·`if_(cond, then)`·`if_else(cond, then, else_)`·`blocked()`·`item()`·`goal()`·`define(fid, body)`·`call_fn(fid)`(GDScript `Object.call`과 겹쳐 `call` 대신)·`set_var(vid, v)`·`change_var(vid, v)`·`num(n)`·`var_(vid)`·`add`·`sub`·`mul`·`less`·`equal`·`greater`·`and_`·`or_`(l, r)·`not_(x)` + `program(d) -> ProgramModel`(from_dict 감싸개). 숫자 칸에 int를 주면 리터럴, Dictionary면 식 노드.
  - `BoardFixtures` — `stage(rows: PackedStringArray, goals: Array = [], extra: Dictionary = {}) -> StageDefinition`(행 = 위 "보드" 표기, 칸은 공백으로 나눔, 높이는 `extra.heights`) · `simulation(rows, goals = [], extra = {}) -> BoardSimulation`(`BoardSimulation.from_stage` 감싸개).
  - `RecordingPresenter` — `calls` · `alive: bool = true` · `auto_complete: bool = false` · `pending: Array[Dictionary]`({generation, command_seq} — present_outcome은 seq −1) · `complete_next() -> bool` · `complete_all()`. `cancel(g)`는 g 이하 대기를 완료 신호 없이 버린다.
  - `ScriptedWorld` — `calls` · `sense_script: Array[bool]`(순서대로, 비면 false) · `outcome_script: Array[CommandOutcome]`(비면 ok) · `goal_script: Array`(호출마다 한 칸씩 — 각 칸 Array[GoalStatus], 다 쓰면 마지막 칸 반복, **비면 `[]`** — C-12).
  - `RecordingRig extends FakeRig`(P2 기록 리그를 이어받음 — 이름은 TEST_PLAN §1.4대로).
- 결과 기록에는 어떤 경로로 통과했는지 적는다: 제품 대체 구현(headless 경로) 통과 / 대역 통과 / 창 모드 실제 표현 통과(TEST_PLAN §1.4).
- 실행·판정: `--import` 먼저 → GdUnit4 headless → 엔진 밖 판정 V1~V7(ADR-0002), 모든 Godot 호출에 외부 시간 제한(BRIEF §8). 테스트 데이터는 실제 `core/data/blocks/blocks.json`을 쓴다(REG-T01이 이 파일을 검증).
- 표의 "보드" 표기: `E→`=동쪽을 봄, `#` 벽, `_` 구멍, `~` 물, `G` 목표, `c` 구름 발판(파라미터는 괄호), 숫자 행 = 높이. "s10 구름" = W1 s10과 같은 `period 4 · solid_ticks 2 · phase 1`(틱 0·3·4·7… 있음, 1·2·5·6… 없음).

### 13.1 BlockRegistry — REG (14)

| ID | 이름 | 입력 | 기대 결과 | REQ |
|---|---|---|---|---|
| REG-T01 | `test_core_catalog_loads_and_freezes` | 실제 `blocks.json` | 30개 등록, `is_frozen()`, 오류 0 | BLOCK-038·039 |
| REG-T02 | `test_catalog_ids_match_brief` | 〃 | ID 집합 == BRIEF §4 30개(REG-15) | BLOCK-901 |
| REG-T03 | `test_catalog_levels_match_brief` | 〃 | 블록별 level == BRIEF(REG-16) | BLOCK-035 |
| REG-T04 | `test_duplicate_block_id_rejected` | `move_forward` 두 번 `register` | 두 번째 `block_duplicate`, 개수 그대로 | BLOCK-027 |
| REG-T05 | `test_output_type_mismatch_rejected` | `sensor`인데 `output=number` | `block_def_invalid`(REG-06) | BLOCK-031 |
| REG-T06 | `test_unknown_handler_rejected` | `execution {kind:command, command:"fly"}` | `block_def_invalid`(REG-08) | BLOCK-034 |
| REG-T07 | `test_input_default_out_of_range_rejected` | `steps` default 0, min 1 | `block_def_invalid`(REG-09) | BLOCK-032 |
| REG-T08 | `test_register_catalog_all_or_nothing` | 정상 2 + 잘못된 1 | 실패, 등록 0개 | BLOCK-038 |
| REG-T09 | `test_register_after_freeze_rejected` | freeze 뒤 register | `registry_frozen` | BLOCK-038 |
| REG-T10 | `test_extension_block_data_only` | 픽스처 `blocks_plus_turn_around.json`(§2.7) + 디버그 플래그 | 팔레트에 나타남 · `[turn_around]` 검증 통과 · 실행 시 `turn{right}` 단위 2개 · 엔진 코드 변경 없음 | BLOCK-037 |
| REG-T11 | `test_can_place_rules_table` | (sense_goal→repeat_until.condition), (value_number→if.condition), (function_define→repeat_times.body), (op_add→move_forward input:steps), (sense_item→input:steps), (move_forward→main), (function_define→functions), (move_forward→functions) | ok / `type_mismatch` / `wrong_context` / ok / `type_mismatch` / ok / ok / `wrong_context` | BLOCK-003·033 |
| REG-T12 | `test_palette_order_and_dynamic_items` | palette `[interact, move_forward, function_call, turn_left]`, 프로그램에 f2·f1 정의 | 순서 move_forward, turn_left, interact, call f1, call f2(카테고리→카탈로그 순, 함수 ID 오름차순) | BLOCK-036 |
| REG-T13 | `test_palette_disabled_by_limits` | `block_limits {jump:1}` + jump 1개 / `max_blocks` 도달 | jump `enabled=false, remaining=0, reason=block_limit` / 세는 블록 전부 비활성, `value_number` 활성 | BLOCK-041 |
| REG-T14 | `test_experimental_hidden_in_release` | 실험 블록 + `debug_build=false` | 팔레트에 없음, 검증 `disabled_block` | BLOCK-036 |

### 13.2 ProgramModel — PM (26) — 원문 §14 "Program Model"

| ID | 이름 | 입력 | 기대 결과 | REQ |
|---|---|---|---|---|
| PM-T01 | `test_spec_example_round_trip` | DM §5.1 JSON | `from_dict → to_dict` == 원본 | EXEC-001 |
| PM-T02 | `test_functions_variables_round_trip` | DM §5.4 JSON | 왕복 동일 | EXEC-001·902 |
| PM-T03 | `test_insert_assigns_sequential_ids` | 빈 프로그램에 3개 삽입 | `n1,n2,n3`, `next_node_seq=4` | EXEC-902 |
| PM-T04 | `test_ids_never_reused_after_delete` | n1,n2 → n2 삭제 → 삽입 | 새 노드 `n3` | EXEC-902 |
| PM-T05 | `test_undo_insert_keeps_seq` | 삽입(n1) → undo → 삽입 | 새 노드 `n2`, `next_node_seq` 줄지 않음 | EXEC-902 |
| PM-T06 | `test_undo_delete_restores_same_ids` | `repeat(n4){move(n5)}` 삭제 → undo | n4·n5가 같은 자리·같은 ID로 | EXEC-902 |
| PM-T07 | `test_move_preserves_subtree_ids` | `if` 부분 트리를 함수 몸체로 이동 | 모든 하위 ID 그대로 | EXEC-902 |
| PM-T08 | `test_move_within_list_index_adjust` | `[a,b,c]`, a → index 3 | `[b,c,a]` | BLOCK-002 |
| PM-T09 | `test_move_into_own_subtree_rejected` | repeat를 자기 body로 | 실패 `into_itself`, 변화 없음 | BLOCK-003 |
| PM-T10 | `test_wrap_contiguous_into_repeat` | `[a,b,c]` Wrap([a,b], repeat_times) | `[R{a,b}, c]`, 블록 수 +1, undo → 원래대로 | BLOCK-002 |
| PM-T11 | `test_wrap_non_contiguous_rejected` | Wrap([a,c]) | 실패, 변화 없음 | BLOCK-003 |
| PM-T12 | `test_unwrap_if_else_splices` | `if_else(C){a}{b}` Unwrap | `[a,b]`, 조건 노드 삭제, undo → 같은 ID로 복원 | BLOCK-002 |
| PM-T13 | `test_set_param_coalesces_in_interaction` | 같은 `merge_key` SetParam 5번(한 상호작용) | undo 항목 1개, undo 후 처음 값 | BLOCK-032 |
| PM-T14 | `test_insert_into_occupied_expression_replaces` | `if.condition = sense_item`에 sense_goal 삽입 | 조건 교체, undo → sense_item(같은 ID) | BLOCK-002 |
| PM-T15 | `test_autofill_number_slots` | `variable_set`·`op_add` 삽입 | `value_number(0)` / `(1),(1)` 자동 생성, 블록 수 +1씩(숫자 안 셈) | BLOCK-020·022 |
| PM-T16 | `test_count_blocks_rules` | `move_forward(steps=value_variable)` + `variable_set(op_add(1,2))` | `count_blocks = 4`(move·value_variable·variable_set·op_add) | PROG-013 |
| PM-T17 | `test_max_blocks_blocks_insert_not_move` | `max_blocks=2`, 블록 2개 | 삽입·복사 거부(`max_blocks`), 이동 허용 | BLOCK-041 |
| PM-T18 | `test_read_only_rejects_edits_and_undo` | `set_read_only(true)` 후 apply·undo·redo | 모두 `edit_locked`, 변화 없음 | EXEC-022 |
| PM-T19 | `test_locked_node_rules` | 잠긴 `repeat_until` | 이동·삭제·SetParam 거부(`locked`), 몸체 삽입 허용 | BLOCK-003 |
| PM-T20 | `test_duplicate_gets_new_ids` | 부분 트리 3노드 복사 | 새 ID 3개, 원본 그대로 | EXEC-902 |
| PM-T21 | `test_variable_remove_rules` | 참조 있는 변수 삭제 / 스테이지 프리셋 변수 삭제 | `variable_in_use`(참조 노드 목록) / `locked` | BLOCK-021 |
| PM-T22 | `test_function_remove_in_use_rejected` | 호출 있는 f1 삭제 | `function_in_use` + 호출 노드 목록 | BLOCK-019 |
| PM-T23 | `test_draft_repair_next_node_seq` | `next_node_seq=2`, 노드 `n5` 있음 | 불러오기 성공, `next_node_seq=6`, 경고 로그 1 | EXEC-902 |
| PM-T24 | `test_drop_targets_boolean_only` | `[if(◇){}, move_forward]`에 sense_blocked 끌기 | 대상 = `if.condition` 하나 | BLOCK-003 |
| PM-T25 | `test_drop_recursive_call_rejected` | f1 몸체에 `call f1` / f1→f2 있을 때 f2 몸체에 `call f1` | 둘 다 `recursive_call` | BLOCK-019 |
| PM-T26 | `test_tap_cursor_flow` | 빈 프로그램에서 탭: if → sense_blocked → move_forward | 커서: 조건 칸 → then 안 → move 뒤. 결과 `if(sense_blocked){move}` (드래그로 만든 것과 `to_dict` 동일) | BLOCK-002 |

### 13.3 ProgramValidator — PV (40) — 원문 §14 "Program Validator" (코드마다 실패 케이스 1개 이상, REQ-TEST-002)

| ID | 이름 | 입력(문제만 적음) | 기대 결과 |
|---|---|---|---|
| PV-T01 | `test_valid_spec_example_no_issues` | DM §5.1 예시, 팔레트 L1+L2 | issues 0 |
| PV-T02 | `test_bad_format` | `format:"x"` | error `bad_format`, 다른 검사 없음 |
| PV-T03 | `test_duplicate_node_id` | n3 두 개 | error `duplicate_node_id`, node = 두 번째 |
| PV-T04 | `test_bad_node_id` | `node_id:"x7"` | error `bad_node_id` |
| PV-T05 | `test_bad_node_seq` | `next_node_seq ≤ max` | error `bad_node_seq` |
| PV-T06 | `test_unknown_block` | `block_id:"fly"` | error `unknown_block`, node |
| PV-T07 | `test_disabled_block` | enabled=false 블록 | error `disabled_block` |
| PV-T08 | `test_block_not_in_palette` | 팔레트 L1에 `repeat_times` | error `block_not_in_palette`, node |
| PV-T09 | `test_locked_outside_palette_allowed` | 잠긴 `sense_goal`(팔레트 밖) | issues 0 |
| PV-T10 | `test_block_limit_exceeded` | `{jump:1}`에 jump 2개 | error 1개, node = 두 번째 jump |
| PV-T11 | `test_max_blocks_exceeded` | max 3에 4블록(숫자 칸 제외 계산) | error `max_blocks_exceeded`, args count 4 max 3 |
| PV-T12 | `test_bad_slot` | `move_forward`에 `body` | error `bad_slot` |
| PV-T13 | `test_wrong_context_function_define_in_main` | main에 function_define | error `wrong_context` |
| PV-T14 | `test_wrong_context_statement_in_expression` | `if.condition = move_forward` | error `wrong_context` |
| PV-T15 | `test_type_mismatch_number_in_condition` | `if.condition = value_number` | error `type_mismatch`, node = 그 식 |
| PV-T16 | `test_type_mismatch_boolean_in_steps` | `move_forward(steps = sense_item)` | error `type_mismatch` |
| PV-T17 | `test_empty_slot_condition` | `if` 조건 없음 | error `empty_slot`, slot `condition` |
| PV-T18 | `test_empty_slot_operand` | `logic_not` operand 없음 | error `empty_slot`, slot `operand` |
| PV-T19 | `test_bad_param_type` | `steps:"two"` | error `bad_param` |
| PV-T20 | `test_bad_param_expression_on_literal_input` | `turn_left` params `{x:{…}}` | error `bad_param` |
| PV-T21 | `test_param_out_of_range_literal` | `steps:10` / `count:21` / `value_number 100` | error `param_out_of_range` ×3 |
| PV-T22 | `test_param_boundaries_ok` | `steps:1`,`9` · `count:0`,`20` · `value:-99`,`99` | error 0 (count 0은 경고만) |
| PV-T23 | `test_variable_initial_out_of_range` | `initial:10000` | error `param_out_of_range`, args.variable_id |
| PV-T24 | `test_missing_param_function_id` | `function_call` params 없음 | error `missing_param` |
| PV-T25 | `test_unknown_function` | `call f3`, f3 없음 | error `unknown_function` |
| PV-T26 | `test_unknown_variable` | `value_variable v5`, 선언 없음 | error `unknown_variable` |
| PV-T27 | `test_duplicate_function_and_variable_ids` | f1 정의 2개 / v1 선언 2개 | error `duplicate_function_id` / `duplicate_variable_id` |
| PV-T28 | `test_recursive_call_direct_and_indirect` | f1→f1 / f1→f2→f1 | error `recursive_call` ×1씩, node = 고리를 닫는 호출 |
| PV-T29 | `test_too_many_nodes` | 노드 301 | error `too_many_nodes` |
| PV-T30 | `test_too_deep` | 13겹 중첩 / 12겹 | error `too_deep` / 0 |
| PV-T31 | `test_too_many_functions_and_variables` | `max_functions=1`에 2개 / `max_variables=2`에 3개 | error `too_many_functions` / `too_many_variables` |
| PV-T32 | `test_loop_body_required` | 빈 `repeat_until` / 빈 `repeat_forever` | error `loop_body_required` ×2 |
| PV-T33 | `test_empty_loop_body_warning` | 빈 `repeat_times` | warning `empty_loop_body`, `has_errors=false` |
| PV-T34 | `test_repeat_zero_times_warning` | `count:0` | warning `repeat_zero_times` |
| PV-T35 | `test_empty_branch_and_function_body` | `if` then 비었음 / 함수 몸체 비었음 | warning `empty_branch` / `empty_function_body` |
| PV-T36 | `test_unreachable_after_forever` | `[forever{move}, turn_left]` | warning, node = turn_left |
| PV-T37 | `test_unused_function_and_variable` | 부르지 않는 f1 / 안 쓰는 v1 | warning ×2 |
| PV-T38 | `test_empty_program_warning` | main 비었음 | warning `empty_program`, error 0 |
| PV-T39 | `test_issue_order_deterministic` | 오류 5종이 섞인 프로그램, 2회 | 두 목록 동일, P2→P5 순서 |
| PV-T40 | `test_errors_never_reach_interpreter` | 오류 프로그램으로 `EC.prepare` → `run()` | prepare가 오류 반환, VM 시작 0, 디스패치 0 (REQ-EXEC-007) |

### 13.4 ProgramInterpreter — VM (45) — 원문 §14 "Interpreter"

`ScriptedWorld`(대역) 또는 실제 `BoardSimulation`(표기 "보드")을 쓴다. "명령열" = 발행된 Command의 `command`(+args) 순서.

| ID | 이름 | 입력 | 기대 결과 | REQ |
|---|---|---|---|---|
| VM-T01 | `test_spec_example_command_sequence` | 원문 §4.1 예시 | 명령열 MOVE, MOVE, TURN_RIGHT, JUMP, MOVE, MOVE, MOVE · n1의 unit 1/2·2/2 · FINISHED | EXEC-003 |
| VM-T02 | `test_l1_blocks_emit_expected_commands` | L1 7종 한 줄씩 | move{forward}, move{backward}, turn{left}, turn{right}, jump, wait, interact | BLOCK-004~009·902 |
| VM-T03 | `test_move_steps_units` | `move_forward(3)` | 명령 3개, 같은 node_id, unit 1/3·2/3·3/3 | BLOCK-004 |
| VM-T04 | `test_blocked_skips_remaining_units` | `[move(3), turn_left]`, 2번째 단위 blocked | 명령 move, move, turn_left (3번째 move 없음) | EXEC-016 |
| VM-T05 | `test_failed_outcome_faults` | 1번째 명령 결과 failed(fell_void) | FAULTED, failure `fell_void`, 추가 명령 0 | EXEC-017 |
| VM-T06 | `test_repeat_times_exact` | `repeat(3){turn_right}` | 명령 3, 머리 단계 4 | BLOCK-011 |
| VM-T07 | `test_repeat_times_zero` | `repeat(0){move}` | 명령 0, FINISHED | BLOCK-011 |
| VM-T08 | `test_repeat_count_evaluated_once` | `v1=2; repeat(v1){v1+=1; move}` | move 2개, 끝에 v1=4 | BLOCK-011·022 |
| VM-T09 | `test_nested_repeat_depth3` | `repeat2{repeat2{repeat2{turn_right}}}` | turn 8개 | BLOCK-012 |
| VM-T10 | `test_repeat_until_pretest_zero` | `repeat_until(sense_goal){move}`, 첫 감지 true | 명령 0 | BLOCK-010 |
| VM-T11 | `test_repeat_until_stops` | 감지 false, false, true | move 2개, FINISHED | BLOCK-010 |
| VM-T12 | `test_repeat_forever_never_finishes` | `forever{move}`, 결과 항상 ok, 목표 판정 없음 | 50명령 뒤에도 RUNNING, `is_inside_forever()` | BLOCK-010(D-027) |
| VM-T13 | `test_if_then_and_skip` | 조건 true / false | then 실행 / 명령 0, branch then/none | BLOCK-013 |
| VM-T14 | `test_if_else_both_branches` | 조건 true / false | then / else 블록만 | BLOCK-014 |
| VM-T15 | `test_logic_truth_tables` | and·or 4조합 + not 2 | 진리표 10개 모두 일치 | BLOCK-023 |
| VM-T16 | `test_no_short_circuit` | `and(sense_blocked=false, sense_item)` | `sense()` 호출 2번(blocked, item 순) | §5.5 |
| VM-T17 | `test_left_before_right` | `or(sense_goal, sense_item)` | 호출 순서 goal → item | DET-3 |
| VM-T18 | `test_compare_boundaries` | 3<3, 3=3, 3>3, −1<0 | false, true, false, true | BLOCK-022 |
| VM-T19 | `test_arithmetic_and_variables` | `v1=2×3; v1+=−1` | v1=5, step 값 6→5 | BLOCK-020·021·022 |
| VM-T20 | `test_multiply_out_of_range` | `99×99×2` | `value_out_of_range`, node = 바깥 곱하기 | BLOCK-022 |
| VM-T21 | `test_int_range_boundary` | v1=9998; +1; +1 | 9999 성공 후 `value_out_of_range` | BLOCK-022 |
| VM-T22 | `test_steps_expression_out_of_range` | `move_forward(steps=v1)`, v1=0 | `value_out_of_range`, args.input=steps | BLOCK-032 |
| VM-T23 | `test_repeat_count_expression_out_of_range` | count=v1, v1=21 / −1 | `value_out_of_range` 두 경우 | BLOCK-032 |
| VM-T24 | `test_function_call_and_return` | main `[call f1, turn_left]`, f1 `[move]` | move(call_stack main,f1), turn_left(main) | BLOCK-019 |
| VM-T25 | `test_function_reuse_twice` | `[call f1, call f1]` | f1 몸체 명령열 2번 | BLOCK-025 |
| VM-T26 | `test_function_define_alone_not_executed` | f1 정의만, main 비었음 | 명령 0, FINISHED | BLOCK-018 |
| VM-T27 | `test_unvalidated_recursion_depth_limit` | f1 `[turn, call f1]`(검증 생략) | 깊이 16에서 `call_depth_limit`, node = 호출, 크래시·스택 넘침 없음 | EXEC-903 |
| VM-T28 | `test_step_limit_command_free_loop` | `forever{v1+=1}`, max_steps 10000 | `step_limit`, steps=10000, v1 < 9999 | EXEC-019 |
| VM-T29 | `test_command_limit` | `forever{move}`, 대역 월드 상태가 매번 다름 | 300번째 뒤 `command_limit` | EXEC-019 |
| VM-T30 | `test_endless_loop_turn_cycle` | 보드, `forever{turn_right}` | 명령 4개 뒤 `endless_loop`(시제품 T2와 같음) | EXEC-019 |
| VM-T31 | `test_endless_loop_no_false_positive` | 보드, `forever{v1+=1; turn_right}` | `endless_loop` 아님 → `command_limit` | §5.9 |
| VM-T32 | `test_endless_loop_repeat_until` | 보드, 목표에 못 가는 `repeat_until(sense_goal){turn_left}` | `endless_loop`, node = 그 반복 | §5.9 |
| VM-T33 | `test_each_step_counts_exactly_one` | 임의 프로그램 | `step()`마다 `steps` +1(또는 waiting/finished에서 0) | EXEC-903 |
| VM-T34 | `test_waiting_until_resume` | 명령 발행 뒤 `step()` 3번 | 모두 `waiting`, 상태 유지, `resume` 후 진행 | EXEC-010 |
| VM-T35 | `test_terminal_states_idempotent` | FINISHED·FAULTED에서 `step()` | 같은 결과 반복, 카운터 불변 | EXEC-004 |
| VM-T36 | `test_start_rejects_malformed` | VM-S1~S5 위반 5종 | 각각 `Result.failure(vm_bad_program)` | EXEC-002 |
| VM-T37 | `test_deep_nesting_no_recursion` | 12겹 중첩 + 식 12겹 | 정상 실행, 스택 넘침 없음 | EXEC-903 |
| VM-T38 | `test_determinism_100_runs` | 보드 미로 프로그램 100회 | 명령열·이벤트열·단계 수 100회 동일 | EXEC-901 |
| VM-T39 | `test_variables_reset_each_start` | 같은 VM으로 두 번 start | 두 번째도 `initial`에서 시작 | EXEC-012 |
| VM-T40 | `test_statement_id_for_expression_steps` | `if(and(…))` | 식 단계 `visible=false`, `statement_id` = if | EXEC-014 |
| VM-T41 | `test_sense_result_attached` | `if(sense_blocked)` 벽 앞 | 식 단계 `sense.reason=wall`, `checked_cell` = 앞 칸 | EXEC-005 |
| VM-T42 | `test_tick_counts_unit_commands_only` | 보드(구름 없음): `[move_forward(3)]` / `[wait]` / `[if(sense_blocked){turn_left}, repeat_until(sense_goal){move_forward}]`(목표 1칸 앞) / `move_forward(3)`, 2칸 앞 벽 | 끝 `tick` = 3 / 1 / 명령 수와 같음(감지·if·반복 머리는 0틱) / 2(이동 1 + 막힘 1, 건너뛴 3번째 단위 0) | EXEC-904, SIM-G1 |
| VM-T43 | `test_endless_loop_cloud_wait_no_false_positive` | 보드: 보코 앞에 s10 구름, 틱 0. `[repeat_until(logic_not(sense_blocked)){wait}, move_forward]` (R1-001 재현 사례) | `endless_loop` **아님**: 머리 3번째(틱 2, 감지 기준 틱 3 = 구름 있음)에 반복 끝 → `move_forward` ok(구름 위), 명령 3(wait 2 + move 1). 대조: 열쇠에서 `tick mod L`을 빼면 같은 입력이 머리 3에서 `endless_loop`가 됨(회귀 방지 단언 — 테스트 안에서 옛 열쇠 함수로 확인) | EXEC-904·019, §5.9 |
| VM-T44 | `test_endless_loop_detected_with_cloud_cycle` | 보드: 보코는 땅, 옆에 s10 구름(L = 4), 목표 없음 도달 불가. `forever{wait}` / 구름 둘(period 4·6, L = 12) | 명령 4개 뒤 `endless_loop`(머리 5 = 틱 4 ≡ 0) / 명령 12개 뒤 `endless_loop` — 무한 반복은 `L` 안에 잡힌다 | EXEC-904·019, §5.9 |
| VM-T45 | `test_loop_key_fields_classified` | `VmFrame`의 스크립트 변수 목록(`get_script().get_script_property_list()`) vs 열쇠 "넣음"·"제외(사유)" 목록(VM-E2c) | 분류 안 된 변수 0(실패 메시지에 변수 이름). 대조: 분류 안 된 필드를 하나 더한 픽스처 스크립트(`tests/support/` **또는 시험 파일 안 내부 클래스** — v0.4.5 Queen D-065 Q7 (a), P3-E N-E05)로 같은 검사 함수를 돌리면 실패를 보고(검사 자체 검증) | EXEC-019, §5.9 VM-E2c (수정 라운드 2 — AR3-020) |

### 13.5 CommandDispatcher — CD (11) — 원문 §14 "Command Dispatcher"

| ID | 이름 | 입력 | 기대 결과 | REQ |
|---|---|---|---|---|
| CD-T01 | `test_apply_before_present` | `dispatch(move)` + RecordingPresenter + ScriptedWorld | 호출 순서 `apply_command` → `present(events, g, seq)` | EXEC-006 |
| CD-T02 | `test_outcome_returned_immediately` | 〃 | 반환 outcome == world 결과, 완료 신호는 아직 없음 | EXEC-006 |
| CD-T03 | `test_completion_emits_once` | presenter 완료(g, seq) | `command_completed` 정확히 1회(같은 outcome) | EXEC-010 |
| CD-T04 | `test_old_generation_completion_dropped` | `set_generation(2)` 뒤 완료(1, seq) | 신호 0, 디버그 로그 1 | EXEC-021·022 |
| CD-T05 | `test_mismatched_seq_dropped` | 완료(g, 다른 seq) | 신호 0, 경고 로그 | EXEC-022 |
| CD-T06 | `test_dead_presenter_completes_synchronously` | `alive=false` | present 호출 0, 같은 호출 안 `command_completed` | EXEC-022 |
| CD-T07 | `test_all_command_kinds_same_path` | move·turn·jump·interact·wait | 각각 apply 1 + present 1 + 완료 1 | TEST-004 |
| CD-T08 | `test_present_outcome_signal` | `present_outcome(true, null, g)` 완료(g, −1) | `outcome_presented(g)` 1회 | CHAR-007·008 |
| CD-T09 | `test_cancel_and_sync_passthrough` | `cancel(3)`, `sync_to(s)` | presenter가 같은 인수로 받음 | EXEC-011 |
| CD-T10 | `test_speed_passthrough` | `set_speed(2.0)` | presenter `set_speed(2.0)` | EXEC-010 |
| CD-T11 | `test_duplicate_and_stale_completion_dropped` | ① 같은 `(g, seq)` 완료 2번 ② 명령 k 완료 뒤 명령 k+1 대기 중에 명령 k의 늦은 완료(같은 g) ③ 명령 대기 중 `(g, −1)` ④ 결과 연출 완료 `(g, −1)` 2번 | ① `command_completed` 1회만 ②·③ 신호 0, 각각 경고 로그 `completion_seq_mismatch` 1줄, k+1은 계속 기다림 ④ `outcome_presented` 1회만 | EXEC-010·022, CD-2·CD-5 (수정 라운드 2 — AR3-008) |

### 13.6 BoardSimulation 의미 — SIM (54) — 디스패처가 적용하는 결과 이벤트(REQ-TEST-004 "결과 이벤트 케이스")

| ID | 이름 | 입력(보드·명령) | 기대 결과 | REQ |
|---|---|---|---|---|
| SIM-T01 | `test_move_forward_flat` | `...` (0,0)E→, move fwd | ok, `actor_moved (0,0)→(1,0)`, facing E | BLOCK-004 |
| SIM-T02 | `test_move_backward_keeps_facing` | (1,0)E→, move back | ok, (0,0), facing E, direction backward | BLOCK-005 |
| SIM-T03 | `test_turns` | N에서 left / right / right×4 | W / E / N, 위치 불변 | BLOCK-006·007 |
| SIM-T04 | `test_move_into_wall_blocked` | `.#` E→ | blocked, `actor_blocked{reason:wall}`, 경고 `blocked`, 위치 불변 | BLOCK-004, U-DM-02 |
| SIM-T05 | `test_blocked_reasons_entities` | 앞에 obstacle / npc / 닫힌 door | reason `obstacle`/`npc`/`door_closed`, entity_id | §8.4 M1 |
| SIM-T06 | `test_move_height_blocked` | 높이 `01` / `10` | 둘 다 blocked(`height`) | §8.4 M2 |
| SIM-T07 | `test_move_off_board_fell_void` | 동쪽 끝에서 E→ | failed `fell_void`, `actor_fell{into:(w,0)}`, args.edge | §8.4 M5 |
| SIM-T08 | `test_move_into_void_and_water_ignores_height` | `._` (구멍 높이 0, 지금 1) / `.~` | `fell_void`(blocked 아님) / `fell_water` | §8.4 M5 |
| SIM-T09 | `test_jump_delta_minus1_0_plus1` | 높이 `01`, `10`, `00` | 모두 ok `actor_jumped`, to_h 맞음 | BLOCK-008 |
| SIM-T10 | `test_jump_too_high` | 높이 `02`, `20` | blocked, 경고 `too_high`, args.delta ±2 | BLOCK-008 |
| SIM-T11 | `test_jump_into_void_falls` | `._` jump | failed `fell_void`, `by_command:jump` | §8.4 J5 |
| SIM-T12 | `test_wait_changes_only_tick` | wait | ok, `actor_waited`, 스냅숏 = 이전 + tick 1 | BLOCK-009 |
| SIM-T13 | `test_every_command_increments_tick` | 5종 각 1번 | tick 5 | SIM-G1 |
| SIM-T14 | `test_sense_blocked_table` | §8.3 표의 모든 줄(보드 밖·벽·장애물·NPC·닫힌 문·구멍·물·접힌 다리·높이 차) + `clear` 경우(땅·열린 문·펼친 다리·보석·컨베이어) | 표의 value·reason·entity_id와 모두 일치 | BLOCK-015, U-DM-01 |
| SIM-T15 | `test_sense_item` | 발밑 gem / 주운 뒤 / coin / switch / key·package·fuel_cell | true / false / false / false / true | BLOCK-016 |
| SIM-T16 | `test_sense_goal` | goal 타일 위 / reach 칸 위 / 그 밖 / 모으기 전용 스테이지에서 다 모은 뒤 | `on_goal` / `on_goal` / `not_goal` / `goals_met` | BLOCK-017 |
| SIM-T17 | `test_collect_gem_key_package` | 각 칸 위 interact | `item_collected`, 인벤토리 +1, 다시 interact → `interacted_nothing` | BLOCK-902 |
| SIM-T18 | `test_fuel_cell_adds_with_max` | fuel 2, amount 3, max 4 | fuel 4, `resource_changed{delta:2}` | §8.6 |
| SIM-T19 | `test_coin_auto_collect_on_enter` | 앞 칸 coin, move | `actor_moved` 다음 `item_collected`(interact 없이) | U-DM-03 |
| SIM-T20 | `test_switch_toggle_and_links` | sw→[door, bridge], interact 2번 | 1번째: sw on, door open, bridge extended(이벤트 3개 순서대로) / 2번째: 모두 되돌림 | BLOCK-902 |
| SIM-T21 | `test_door_with_key` | 열쇠 1, 앞 닫힌 문 | `item_used`, door open, 열쇠 0 | §8.5 |
| SIM-T22 | `test_door_without_key_locked` | 열쇠 0 | ok + 경고 `door_locked{needs:key}`, 문 그대로 | §8.5 |
| SIM-T23 | `test_switch_only_door` | `requires_item=none`, 열쇠 1 | 경고 `door_locked{needs:switch}`, 열쇠 그대로 | §8.5 |
| SIM-T24 | `test_npc_deliver` | 소포 1, 앞 NPC(accepts package) | `item_delivered`, served, 소포 0, `npc_spoke(thanks)`, deliver 목표 충족 | BLOCK-902, WORLD W1 |
| SIM-T25 | `test_npc_without_item_speaks` | 빈손 | `npc_spoke(line_key)`, 경고 없음 | BLOCK-902 |
| SIM-T26 | `test_device_on_then_already_on` | 장치 위 interact 2번 | on / 경고 `interacted_nothing{already_on}` | §8.5 |
| SIM-T27 | `test_interact_nothing` | 빈 땅 | 경고 `interacted_nothing{nothing_here}` | BLOCK-902 |
| SIM-T28 | `test_interact_fallthrough_to_front` | 켜진 장치 위 + 앞 NPC, 소포 1 | NPC 전달(장치 무변화) | SIM-I1 |
| SIM-T29 | `test_interact_here_priority` | 발밑 gem + 앞 닫힌 문 + 열쇠 1 | gem 수집, 문 그대로 | SIM-I1 |
| SIM-T30 | `test_conveyor_chain` | E→ 컨베이어 2칸 연속(dir E) 앞으로 move | `actor_moved`, `actor_conveyed`×2, 최종 칸, facing 그대로 | §8.6 |
| SIM-T31 | `test_conveyor_into_wall_stops` | 컨베이어 앞이 벽 | 컨베이어 칸에 멈춤, 경고 없음 | §8.6 |
| SIM-T32 | `test_conveyor_into_void_falls` | 컨베이어 앞이 구멍 | `fell_void`, `by_command:convey`, args.cause | §8.6 |
| SIM-T33 | `test_conveyor_loop` | E·S·W·N 고리 4칸 | `conveyor_loop`, cell = 다시 들어간 칸 | §8.6 |
| SIM-T34 | `test_conveyor_off_and_switch_on` | off 컨베이어 진입 / 스위치로 on 후 진입 | 실려 가지 않음 / 실려 감 | §8.6 |
| SIM-T35 | `test_bridge_states` | 접힌 다리 앞 감지·move / 펼친 뒤 | 감지 true(void)·`fell_void` / 감지 false·ok | §8.6 |
| SIM-T36 | `test_fuel_rules` | fuel 1, cost 1: move→ / move→ / (fuel 0) 벽 앞 move / turn | ok fuel 0 / `out_of_fuel`(위치 불변) / blocked(연료 판정 전) / ok | §8.6 |
| SIM-T37 | `test_goal_status_all_types` | 7가지 목표 각각 충족·미충족 | satisfied·current·required 표(§8.7)와 일치 | PROG-020 |
| SIM-T38 | `test_goal_progress_events` | 보석 2개 중 1개 수집 | `goal_progress{current:1, required:2, satisfied:false}` 1개 | §8.2 SIM-G3 |
| SIM-T39 | `test_snapshot_restore_roundtrip` | 명령 10개 뒤 처음 스냅숏 restore | `snapshot()` == 처음(tick 포함) | EXEC-012 |
| SIM-T40 | `test_determinism_events` | 같은 명령열 100회 | 이벤트열 `to_dict()` 100회 동일 | EXEC-901 |
| SIM-T41 | `test_events_reference_command` | 컨베이어 연쇄 포함 명령 | 모든 이벤트 `command_seq`·`node_id` = 원인 명령 | DM §10.3 |
| SIM-T42 | `test_every_command_emits_event` | §8.8 표의 모든 경우 | 이벤트 ≥ 1 | §8.8 |
| SIM-T43 | `test_timed_platform_rule_boundaries` | `TimedPlatformRule.is_solid(params, t)`: (period, solid_ticks, phase) = (2,1,0)·(4,2,1)·(8,7,7)·(5,1,4), t = 0…2×period | 식 `((t + phase) mod period) < solid_ticks`와 모두 일치, 경계 `(t+phase) mod period == solid_ticks − 1` → solid, `== solid_ticks` → gone | EXEC-906, TP-8 |
| SIM-T44 | `test_tick_state_change_events_first` | 보코는 땅, 구름 둘(배열 순서 c1 period 2·solid 1·phase 0, c2 s10 구름). `wait` 3번 / 벽 앞 `move`(막힘) | 바뀐 틱마다 `entity_state_changed{entity_type: timed_platform, from_state, to_state, cause: tick}`가 `actor_waited` **앞**, c1→c2 순서 / 막힌 명령도 1틱이라 틱 넘김 이벤트가 `actor_blocked` 앞에 | EXEC-904·906, BLOCK-009, SIM-TK ① |
| SIM-T45 | `test_move_onto_cloud_uses_new_tick` | 앞 칸 구름이 틱 t에 solid·t+1에 gone / t에 gone·t+1에 solid, move | `actor_fell{by_command: move}` + `fell_void`(`cause` 없음) / ok `actor_moved`(구름 위로) | EXEC-906, TP-3 ③ |
| SIM-T46 | `test_cloud_vanish_under_actor` | 보코가 s10 구름 위(틱 0), `wait` / `turn_left` / `interact`로 틱 1 | 세 경우 모두 `[entity_state_changed{to_state: gone}] actor_fell{into: 선 칸, hazard: fall, by_command: vanish}`, failure `fell_void`·`message_key = core.fail.fell_void.vanish`·`args.cause = vanish`·`entity_id` = 구름, `actor_waited`·`actor_turned`·상호작용 이벤트 없음 | EXEC-906, TP-3 ②, BLOCK-009 |
| SIM-T47 | `test_sense_blocked_uses_next_tick` | 앞 칸 구름: 지금 solid·다음 틱 gone / 지금 gone·다음 틱 solid. 그리고 발밑 gem·목표 칸 | `sense_blocked` = true(`reason: void`, `entity_id` = 구름, `tick` = 현재+1) / false(`clear`, `tick` = 현재+1). `sense_item`·`sense_goal`의 `tick` = 현재. 감지 전후 `tick` 불변 | EXEC-904, BLOCK-015, TP-5 |
| SIM-T48 | `test_sense_blocked_agrees_with_next_move` | s10 구름·(2,1,0)·(8,3,5) 앞에서 시작 틱 0…L−1 각각: `sense_blocked` → 바로 `move_forward` | 모든 경우 "감지 아니요 ⇔ 이동 ok", "감지 예 ⇔ `fell_void`(`by_command: move`)" — 감지와 다음 이동 결과 일치(D-031 갱신의 목적) | EXEC-904 수용 기준, SIM-S1 |
| SIM-T49 | `test_jump_and_conveyor_onto_cloud` | 높이 0→1 구름(새 틱 solid) jump / 새 틱 gone jump / 컨베이어가 새 틱 gone 구름 칸으로 옮김 | ok `actor_jumped`(to_h 1) / `fell_void`(`by_command: jump`) / `actor_conveyed` 뒤 `actor_fell{by_command: convey}`, `args.cause = conveyor` | EXEC-906, SIM-E1 |
| SIM-T50 | `test_snapshot_restore_recomputes_cloud_state` | 명령 5개 뒤 스냅숏(틱 5) → 처음 restore → 다시 틱 5 스냅숏 restore | 스냅숏 `tick` 5 / 0 / 5, 구름 `state` = 그 틱에서 계산한 값(저장 값이 아님), `snapshot()` 왕복 동일 | EXEC-012·906, DM §10.5 |
| SIM-T51 | `test_state_key_uses_tick_mod_lcm` | 구름 없음 / 구름 period 4 / period 4·6 | 틱만 다른 두 상태의 `state_key()`: 같음(L = 1) / 틱 1과 5 같음·1과 2 다름(L = 4) / 틱 1과 13 같음·1과 5 다름(L = 12). 열쇠 안에 틱 절댓값 없음 | EXEC-904, TP-7, §5.9 |
| SIM-T52 | `test_state_key_is_canonical_snapshot` | 보드 3종(구름 없음 · 구름 period 4 · 컨베이어+스위치+문+열쇠+연료) 각각 명령 몇 개 뒤 | `state_key()` == 정규 직렬화(`snapshot().to_dict()`에서 `tick` → `tick mod L`, 키 정렬)(VM-E2a). `to_dict()`의 잎 필드를 **열거**해 하나씩 바꾼 스냅숏을 `restore()`하면 열쇠가 매번 달라짐 — 새 스냅숏 필드는 자동 포함 | EXEC-904·019, TP-7, VM-E2a (수정 라운드 2 — AR3-020) |
| SIM-T53 | `test_board_fields_classified` | `BoardSimulation` 스크립트 변수 목록 vs (스냅숏 `to_dict()` 키 ∪ 불변·파생 캐시·단조 계수 상수 목록 — VM-E2b) | 분류 안 된 변수 0(메시지에 이름) — **새 보드 상태 필드를 스냅숏(=열쇠)에도 분류 목록에도 넣지 않으면 실패**. 대조: 분류 안 된 변수를 더한 픽스처 하위 클래스로 같은 검사 → 실패 보고 | EXEC-904, VM-E2b (수정 라운드 2 — AR3-020) |
| SIM-T54 | `test_restore_mid_run_equals_uninterrupted` | 고정 시드 `20261128`의 무작위 명령열 200개 × 픽스처 보드 4종(구름 주기 2종 · 컨베이어 · 스위치·문·열쇠 · 연료·NPC). 명령열마다 무작위 지점 k에서 스냅숏 → **새** `BoardSimulation`에 `restore()` → 남은 명령 적용 | k 이후 이벤트열·최종 스냅숏·매 명령 뒤 `state_key()`가 끊지 않은 실행과 모두 같음 — 다르면 VM-E2b 분류가 틀린 필드가 있다(VM-E2d, AR3-020 수정 제안의 성질 테스트) | EXEC-901·904, DM §10.5 (수정 라운드 2 — AR3-020) |

### 13.7 ExecutionController — EC (39)

`InstantPresenter`(동기) 또는 `RecordingPresenter`(수동 완료) + `FakeClock` + 보드.

| ID | 이름 | 입력 | 기대 결과 | REQ |
|---|---|---|---|---|
| EC-T01 | `test_prepare_idle_board_initial` | prepare | IDLE, 보드 = 처음, `sync_to(처음)` 1회 | EXEC-004 |
| EC-T02 | `test_prepare_errors_block_run` | 오류 프로그램 prepare → run | 오류 반환, IDLE 유지, VM 시작 0 | EXEC-007 |
| EC-T03 | `test_run_success_finished` | 목표까지 직선 | SUCCEEDED, `ended_by=finished`, failure null, `run_finished` 1회 | EXEC-009 |
| EC-T04 | `test_run_goals_not_met` | 2칸 모자람 | FAILED, `goals_not_met`, args.goal_type reach | EXEC-017 |
| EC-T05 | `test_run_fall_failed` | 구멍으로 | FAILED, `fell_void`, `present_outcome(false, …)` 1회 | EXEC-017 |
| EC-T06 | `test_waiting_presentation_halts_vm` | RecordingPresenter, 첫 명령 뒤 tick 10번 | VM 단계 증가 0, 완료 후 진행 | EXEC-010 |
| EC-T07 | `test_stop_during_presentation` | 명령 표현 중 stop | STOPPED, g+1, `cancel(old g)`, `sync_to(현재)`, 보고서 stopped, 늦은 완료 무시, 이후 tick 100번에 디스패치 0 | EXEC-011·021 |
| EC-T08 | `test_reset_restores_initial` | 실행 끝난 뒤 reset | IDLE, 보드 = 처음, 디버거 비움, 보고서 추가 없음 | EXEC-012 |
| EC-T09 | `test_restart_equals_reset_run` | 실패 뒤 restart | g+2, `started_by=restart`, 명령열 = 첫 실행과 같음 | EXEC-012 |
| EC-T10 | `test_program_unchanged_by_controls` | run·stop·reset·restart 뒤 ProgramModel | `to_dict()` 처음과 같음 | EXEC-018 |
| EC-T11 | `test_step_visible_boundaries` | `[move(2), if(sense_blocked){turn}]`, Step 반복 | 1·2번째 Step = move 단위(표현 완료 뒤 PAUSED), 3번째 = if, `node_entered` 순서 n1,n1,n2(앞순서 ID: move=n1, if=n2, sense_blocked=n3, turn=n4) | EXEC-013·014 |
| EC-T12 | `test_step_only_equals_run` | 미로 프로그램 Step만 / Run만 | 최종 스냅숏·명령열 동일 | EXEC-013 |
| EC-T13 | `test_mode_switch_mixed` | Run → Step → Run | 각 전이 성공, `mode=mixed` | EXEC-004 |
| EC-T14 | `test_pause_waits_for_presentation` | 표현 중 pause | WAITING 유지 → 완료 뒤 PAUSED, VM 진행 0 | EXEC-022 |
| EC-T15 | `test_pause_reasons` | pause(menu)+pause(focus) → resume(menu) → resume(focus) | PAUSED → PAUSED → RUNNING | EXEC-022 |
| EC-T16 | `test_forever_goal_check_per_command` | `forever{move}`, 목표 3칸 앞 | 3번째 명령 완료 뒤 `goals_met`(4번째 없음) | U-DM-14 |
| EC-T17 | `test_forever_goal_check_at_head` | `[move(3), forever{turn_right}]`, 3칸 뒤 목표 | turn 0개로 `goals_met` | U-DM-14 |
| EC-T18 | `test_on_goals_met_mode` | `evaluate=on_goals_met`, `move(5)`로 목표(3칸)를 지나침 | 3번째 단위 뒤 `goals_met` | EC-G1 |
| EC-T19 | `test_on_program_end_mode` | 같은 프로그램, 기본 모드 | 지나쳐서 `goals_not_met`(또는 낙하) | EC-G4 |
| EC-T20 | `test_time_limit_normalized` | max_run_ms 10000, 속도 0.5, FakeClock 프레임당 100 ms / 일시정지 5 s / 한 번에 2 s 점프 | 실시간 20 s에 `time_limit` / 일시정지 시간 제외 / 점프는 250 ms만 셈 | EXEC-020 |
| EC-T21 | `test_frame_step_budget` | 명령 없는 반복, budget 200 | tick 1회당 VM 단계 ≤ 200 | EXEC-020 |
| EC-T22 | `test_limit_failure_points_to_loop` | `repeat_until(…){v1+=1}` step_limit | failure.node_id = 그 반복 블록 | EXEC-019 |
| EC-T23 | `test_forever_limit_message_key` | forever 안에서 `command_limit` | code `command_limit`, `message_key=core.fail.forever_limit` | DM §7.5 |
| EC-T24 | `test_invalid_transitions_ignored` | §6.2 표의 "무시" 칸 전부(표 구동) | 상태 불변, 로그 1줄씩 | EXEC-004 |
| EC-T25 | `test_all_valid_transitions` | §6.2 표의 전이 칸 전부(표 구동) | 기대 상태·세대 변화 | EXEC-004 |
| EC-T26 | `test_close_during_run` | 실행 중 close | CLOSED, 보고서 stopped 1개, 이후 모든 호출 무시, 늦은 완료 무시 | EXEC-022 |
| EC-T27 | `test_presentation_watchdog` | 완료를 보내지 않는 presenter, FakeClock 8 s | 경고 로그 `presentation_timeout`, `sync_to`, 실행 계속 | EXEC-022 |
| EC-T28 | `test_stop_during_ending_keeps_result` | 성공 연출 중 stop | SUCCEEDED, 보고서 1개(ended_by 그대로) | EXEC-011 |
| EC-T29 | `test_run_report_fields` | 벽 1번 부딪힘(move(3)) + 일시정지 포함 실행 | `blocks_used`, `commands_executed`(막힘 1 포함·건너뛴 1 제외), `steps_executed`, `warnings=[blocked]`, `duration_ms`(일시정지 제외), `mode`, `started_by` | PROG-013·014 |
| EC-T30 | `test_generation_rules` | run / stop / reset / restart / close | +1 / +1 / +1 / +2 / +1 | EXEC-021 |
| EC-T31 | `test_set_speed_clamped` | 0.1 / 5.0 | 0.5 / 3.0로 전달 | EXEC-010 |
| EC-T32 | `test_instant_presenter_no_recursion` | 명령 300개 프로그램 + InstantPresenter | tick 루프로 끝남, 디스패치 중첩 깊이 ≤ 1 | EXEC-903 |
| EC-T33 | `test_no_tick_after_program_end` | `reach` 목표의 `cell`이 보코 앞 구름 칸(다음 틱 solid, 그다음 틱 gone — 구름은 `void` 위에만), `[move_forward]` + `on_program_end` | SUCCEEDED, `final_snapshot.tick` = 1, 낙하 없음(끝난 뒤 틱이 넘어가지 않음), ENDING 동안 이벤트 0 | EXEC-904, EC-G7, TP-4 |
| EC-T34 | `test_cloud_vanish_failure_report` | 보코가 s10 구름 위, `[wait]`(틱 1에 사라짐) | FAILED, `ended_by = failed`, `failure.code = fell_void`, `message_key = core.fail.fell_void.vanish`, `node_id` = wait 블록, `cell` = 선 칸, `commands_executed = 1`, `present_outcome(false, …)` 1회 | EXEC-017·906 |
| EC-T35 | `test_controller_checks_pending_seq` | RecordingPresenter, 명령 대기 중에 테스트가 `dispatcher.command_completed`를 직접 낸다(디스패처 거름을 건너뜀): ① 다른 seq ② 맞는 seq ③ 같은 seq 한 번 더 | ① 버림(VM 진행 0, WAITING 유지, 경고 로그 1) ② 진행 ③ 버림 — 컨트롤러 단독 방어(EC-SEQ1) | EXEC-010·022 (수정 라운드 2 — AR3-008) |
| EC-T36 | `test_watchdog_and_time_paused_with_reasons` | 완료를 늦게 보내는 RecordingPresenter + FakeClock: 명령 표현 중 `pause(menu)` → 시계 20 s(`tick()`은 계속 부름 — 트리가 멈추지 않는 최악) → `resume(menu)` → 7 s → 완료 / 같은 흐름에서 `resume` 뒤 완료 없이 9 s | `presentation_timeout` 0, `sync_to` 0, 완료 뒤 **원래 모드(RUNNING)** — PAUSED{menu}에 갇히지 않음, 시간 한도 누적은 일시정지 20 s 동안 0 / `resume` 뒤 8 s에 `presentation_timeout` 1회(감시가 0부터 다시 걸림) | EXEC-022 (수정 라운드 2 — AR3-003, EC-W2·LIM-T3) |
| EC-T37 | `test_result_confirmed_at_ending_entry` | 결과 연출 완료를 보내지 않는 RecordingPresenter: 목표 도달로 ENDING → 이어서 각각 `stop()` · `reset()` · `restart()` · `close()` · 연출 완료 / 낙하 실패로 ENDING → 같은 5가지 | 호출 순서 = 상태 ENDING → `run_concluded(report)` → `present_outcome(…)`(확정이 연출보다 **먼저**). 5가지 모두 그 세대의 `run_concluded` **정확히 1회**·`run_finished` **정확히 1회**(같은 보고서), `ended_by`·`failure` 불변, close 뒤 CLOSED, stop 뒤 SUCCEEDED/FAILED. 대조: Stop으로 끝난 실행은 `run_concluded` 0회·`run_finished` 1회(ST-2) | EXEC-011·022, PROG-012 (수정 라운드 2 — AR3-004, EC-END1~3) |
| EC-T38 | `test_headless_nominal_time_bounds` | HeadlessRunner(InstantPresenter·VirtualClock): 평지 직선 기준 해답 명령 10개 — 먼저 한도 넉넉히 실행해 누적 T(= 10 × 700 + 100 × 루프 수)를 얻고, `max_run_ms` = T − 1 / T로 다시 실행 / 컨베이어 2칸에 실려 가는 명령 1개 · 떨어지는 명령 1개 | T−1: FAILED `time_limit` · T: SUCCEEDED(경계는 "넘으면") / 명령마다 `VirtualClock` 증가 = 600 + 2 × 500 + 100 · 1500 + 100(LIM-T6) | EXEC-020, TEST-902 (수정 라운드 2 — AR3-009, LIM-T6~T8) |
| EC-T39 | `test_single_time_source` | FakeClock: ① 시계는 16 ms씩, `tick(5.0)` ② `tick(0.0)`에 시계 300 ms 점프 ③ RecordingPresenter가 시계를 600 ms 앞당긴 뒤 완료 | ① 누적 16 ms × 속도씩(인수 무시 — LIM-T0) ② 250 ms만 셈(LIM-T2) ③ 완료 지점 경과 600 그대로 누적·판정(LIM-T7 ②) | EXEC-020 (수정 라운드 2 — AR3-009) |

### 13.8 ExecutionDebugger — DBG (10)

| ID | 이름 | 입력 | 기대 결과 | REQ |
|---|---|---|---|---|
| DBG-T01 | `test_trace_kinds_and_order` | `if(sense_blocked){turn}` | trace: sense → enter → command, `visible_index` 1,1,2 | EXEC-005·015 |
| DBG-T02 | `test_trace_cap` | 명령 1500 + 감지 1500 | 길이 2000, `trace_truncated=true`, 블록별 횟수는 전부 유지 | DM §10.8 |
| DBG-T03 | `test_block_run_counts` | `repeat(3){move}` | move 횟수 3, 마지막 번호 = 마지막 보이는 단계 | EXEC-015 |
| DBG-T04 | `test_condition_explanation_tree` | `and(sense_blocked=false(clear), sense_item=true)` | 루트 false, 자식 `sense.blocked.clear`·`sense.item.item_here` | EXEC-005 |
| DBG-T05 | `test_step_info_contents` | 함수 안 반복 2번째, v1=3 | 블록·"2/3"·call_stack·변수·보코 상태 모두 채워짐 | EXEC-005, BLOCK-020 |
| DBG-T06 | `test_every_code_has_messages` | `FailureCodes.ALL` + `ValidationCodes.ALL` × {ko, en} | `message_key`·`tip_key` 누락 0 | EXEC-016·017 |
| DBG-T07 | `test_explanation_never_reveals_solution` | 기준 해답이 있는 스테이지의 실패 | 설명에 해답 노드 없음, `suggest.hint_level` = 다음 미개봉 단계 | PROG-018 |
| DBG-T08 | `test_path_cells` | 이동·점프·컨베이어 | 칸 순서 = 이벤트 순서 | EXEC-015 |
| DBG-T09 | `test_clear_on_new_generation` | reset 뒤 | trace·횟수·경로 비어 있음 | EXEC-012 |
| DBG-T10 | `test_cloud_sense_explanation` | `if(sense_blocked)` 앞 칸 구름: 다음 틱 gone / solid | 설명 노드 `reason_key` = `sense.blocked.void.cloud` / `sense.blocked.clear.cloud`, `args.tick` = 현재+1, 구름 엔티티 반짝 대상 | EXEC-005, UI_UX_SPEC §6.15 |

### 13.9 즉시 실행 — INST (2, D-055 채택)

| ID | 이름 | 입력 | 기대 결과 | REQ |
|---|---|---|---|---|
| INST-T01 | `test_instant_equals_single_block_run` | 처음 상태에서 블록 X 즉시 실행 vs `main=[X]` Run (L1 7종) | 이벤트열·최종 스냅숏 동일 | BLOCK-903 |
| INST-T02 | `test_instant_never_succeeds` | 즉시 실행으로 목표 충족 | StageResult 없음, 상태 EXPLORED, 배너 신호 | BLOCK-903 |

**합계 241개**(REG 14 · PM 26 · PV 40 · VM 45 · CD 11 · SIM 54 · EC 39 · DBG 10 · INST 2). v0.1의 216개에 수정 라운드 1에서 **15개를 새 ID로 추가**했다(기존 ID·내용 불변): VM-T42~T44 · SIM-T43~T51 · EC-T33~T34 · DBG-T10 — 전역 틱·구름 발판·`tick + 1` 감지·`vanish` 낙하·`tick mod L` 무한 반복 열쇠(D-031, R1-001 재현 = VM-T43). 수정 라운드 2(R3 독립 검토 회귀)에서 **10개를 새 ID로 추가**했다(기존 ID·내용 불변): VM-T45 · SIM-T52~T54(열쇠 완전성 — AR3-020) · CD-T11 · EC-T35(완료 `(g, seq)` 완전 일치 — AR3-008) · EC-T36(일시정지 중 감시·시간 — AR3-003) · EC-T37(ENDING 진입 시 결과 확정 — AR3-004) · EC-T38·T39(명목 시간·단일 시간원 — AR3-009). 화면·저장·씬 흐름 쪽 회귀(일시정지 메뉴에서 나가기, ENDING 중 종료 후 재실행, 두 번째 인스턴스 등)는 TEST_PLAN §3.17이 맡는다. 원문 §14의 네 단위 테스트 묶음(Program Model · Program Validator · Interpreter · Command Dispatcher)은 PM·PV·VM·CD+SIM이 맡는다. 경계(입력 범위·정수 범위·깊이·노드 수·구름 식 경계)·오류(검증 코드 전부)·한도(단계·명령·깊이·시간·무한 반복)·결정성(VM-T38·SIM-T40)·실행 세대(CD-T04·EC-T07·EC-T26·EC-T30)를 모두 포함한다. TEST_PLAN §0.2의 CE 합계는 TEST_PLAN 담당이 이 표로 다시 센다.

> **어린이 관점 확인**: 이 테스트들이 지키는 것은 결국 "같은 블록이면 언제나 똑같이 움직인다", "멈춤·처음으로 버튼은 언제 눌러도 안전하다", "실패 설명은 빠짐없이 아이 말로 나온다" 세 가지다.

## 14. 다른 문서와의 계약 · 미결정 · 변경 제안 · 변경 이력

### 14.1 다른 작업자에게 넘기는 계약 (이 문서가 정한 이름 — 바꾸려면 B1과 합의)

| 받는 쪽 | 계약 |
|---|---|
| **GAME_DESIGN (B3)** | 블록 ID 30종·레벨(§1.3) · `value_number`는 블록 수에 안 셈(BD-3) · **par는 잠긴 시작 블록 포함**(EV-1) · 부딪힘 = 비종료 경고, 부딪힌 명령은 `commands_executed`에 셈(SIM-M6, EV-2) · `goals.evaluate` 기본 `on_program_end`, 너그러운 스테이지는 `on_goals_met`(EC-G4) · `repeat_forever`는 명령마다 목표 확인(U-DM-14) · L2에서 `repeat_until`을 쓰려면 잠긴 시작 조건 또는 `repeat_forever`(BD-10) · 점프는 1칸·±1, 틈 없음(K-3) · 스테이지 `max_commands` 권고 `max(50, 3×par.commands)`(§7.1) · 실패 코드 목록(§10.3·10.4)과 목표별 미달 문구 키 `core.fail.goals_not_met.<goal_type>` · 시도 횟수는 Stop 제외 권장(U-CE-08) · **구름 발판(D-031)**: 감지 `tick + 1`, 서 있다 사라지면 `fell_void{vanish}`, 끝난 뒤 낙하 없음(§8.6, EC-G7), 한 스테이지 구름 주기는 서로 나누어떨어지게 권고(§5.9) · 기준 해답 검증은 HeadlessRunner(application, §6.12) |
| **UI_UX_SPEC (B4)** | **카테고리 ID 8개**(`motion`·`action`·`loop`·`condition`·`function`·`variable`·`math`·`logic`)와 순서, `ui.shape` 6종의 의미(§1.2) — 색·그림은 UI_UX_SPEC · 하단 버튼 상태표(§6.1) · 보이는 단계 정의(§6.5) · 삽입 커서 규칙(ED-CUR) · 드롭 거절 문구 키 `core.editor.drop.*`, 팔레트 비활성 이유 키 `core.editor.palette.*` · 설명 키 `core.debug.*`(§9.3) · 실패/경고 키 `core.fail.*`·`core.warn.*`와 보드·블록 표시(§10) · **이벤트 이름**(DM §10.3 + DMP-3: `out_of_fuel`, `item_used`) → 애니메이션 대응(§8.10) · 표현 감시 8 s(애니메이션 하나는 이보다 훨씬 짧게) · 함수·변수 프리셋 이름 8개씩(`core.func.preset_a~h`, `core.var.preset_*`) · **구름 발판**: 이벤트 `entity_state_changed{entity_type: timed_platform, from_state, to_state, cause: tick}`(상태 값 `solid`·`gone`, 명령 이벤트 맨 앞), `BoardSnapshot.tick`, `SenseResult.tick`(기준 틱), 순수 함수 `TimedPlatformRule.is_solid(params, tick)`(DM §6.3 TP-8), 감지 설명 키 `core.debug.sense.blocked.void.cloud`·`.clear.cloud`(`{tick}` — §9.3), 실패 변형 키 `core.fail.fell_void.vanish` · 문구 톤: 이 문서 ko 예시는 반말 초안(D-035), 실패·오류·초과 표시 주황 |
| **MODULE_SYSTEM (B2)** | 스테이지 검증은 `BlockRegistry`·`ProgramValidator.validate(…, ValidationContext.for_stage())`·`HeadlessRunner`(application, `run(stage, program, limits) -> RunReport` — §6.12, AR v0.3 §3.2)를 **그대로 호출**(§2.8) · 블록 관련 검사 목록(§2.8) · 제안 오류: 시작 상태에서 목표 충족(`STAGE_GOALS_PRESATISFIED`), 시작 칸의 코인, 연료 규칙 없는 `fuel_cell` · `execution_limits` 상한(§7.1) · 검증 코드 전체 목록(§4.2·4.3) |
| **TEST_PLAN (B5)** | 단위 테스트 **241개**(§13 — 수정 라운드 1에서 15개 추가: VM-T42~T44·SIM-T43~T51·EC-T33~T34·DBG-T10, 수정 라운드 2에서 10개 추가: VM-T45·CD-T11·SIM-T52~T54·EC-T35~T39)와 제품 대체 구현·대역 구분(§13.0, QD-1 — `InstantPresenter`·`VirtualClock`은 제품 코드) · 시제품 시험 T1~T13(§5.12)을 Phase 3 회귀로 승격 · FailureInfo 코드 전체(`FailureCodes.ALL`)·검증 코드 전체(`ValidationCodes.ALL`) 매핑 검사(DBG-T06) · 결정성 100회(VM-T38·SIM-T40) |
| **PERFORMANCE_PLAN (B5)** | `frame_step_budget` 200 = M4 1.1~1.2 ms/프레임(**Phase 0 시제품 실측** — 작은 보드. 제품 VM 최악 보드는 109.6 ms/프레임, §5.12 Phase 3 실측) — 저사양 실기기로 재측정해 조정(U-CE-06) · **`frame_time_cap_ms` 2.0(v0.4.5 — AP-PP-3 채택, Queen D-065 C6-4 — §6.7)** · 무한 반복 열쇠 캐시(VM-E2e — C6-5) · 무한 반복 감지 비용 +32 %(최악, 시제품) · 시간 한도 보증(LIM-T8)의 전제 "화면 ≥ 30 FPS" = 저사양 목표 하한과 같음 · 화면은 `step_info_changed`를 구독하지 않고 프레임마다 당겨 쓴다(§9.4 — CR-H3) |
| **GAME_DESIGN (B3) · UI_UX_SPEC (B4)** (수정 라운드 2) | 실행 애니메이션의 1배속 **완료 신호까지** 길이는 LIM-T6 표 안: 단위 명령 600 ms · 떨어짐·연료 소진 1500 ms · 컨베이어 칸마다 +500 ms(GAME_DESIGN §3.3의 현재 값 walk 0.45·turn 0.30·jump 0.50·interact 0.50 s는 이미 안에 있음). 장식(별·먼지)은 완료 뒤에도 남아도 된다. 강조 최소 표시 시간(UI_UX_SPEC §6.2, 250 ms)은 VM을 기다리게 하지 않는다 — 기다리게 바꾸면 LIM-T6에 넣어야 한다 |
| **ARCHITECTURE (A2 · 수정 라운드 2 G1)** | 엔진 쪽 결정의 정본 반영 대상(§14.4 AMP-10~12): `run_concluded` = ENDING **진입** 때·`run_finished` = 화면 알림(EC-END1·2 — AR v0.5 §5.11·ST-1·ST-5에 반영됨), `state_key()` = 스냅숏 정규 직렬화(VM-E2a), HeadlessRunner 시계 = 루프마다 `advance(100)` + 명령마다 명목 시간(§6.12 — AR §3.2 표의 `advance(16)` 문구), 트리 일시정지 소유 = GameManager(QD-11 — 이 문서는 GM-7·§7.1을 정본으로 인용만) |
| **MODULE_SYSTEM (B2 · 수정 라운드 2 G1)** | 스테이지 풀이 가능성(§3.7)은 HeadlessRunner 결과를 그대로 대조 — `max_run_ms`를 너무 낮게 덮어쓴 스테이지는 `STAGE_SOLUTION_FAILED`(`failure_code = time_limit`)로 걸린다(LIM-T8, 새 코드 불필요) |

### 14.2 미결정 사항

| ID | 내용 | 이 문서의 기본안 | 결정 주체 |
|---|---|---|---|
| U-CE-01 | 함수 매개변수(PRD Q-09, U-DM-06) | v1 없음. 생기면 지역 변수·재귀 정책을 다시 정한다 | 사용자 |
| U-CE-02 | ~~즉시 실행 채택과 "기록하기"(PRD Q-08, D-018)~~ → **해소(D-055 OD-15)**: 둘 다 채택(다시 보여 주기 = P6 여유 시) — 계약 Queen D-056 C-3(v0.4) | — | 사용자(완료) |
| U-CE-03 | L2 스테이지에서 `repeat_until` 조건을 주는 방법 | 잠긴 시작 조건 또는 `repeat_forever` 사용(BD-10) | GAME_DESIGN |
| U-CE-04 | `interact` 표시 이름("상호작용"이 8세에게 어려움) | BRIEF 그대로, "손 쓰기" 등 문구 검토 | UI_UX_SPEC·Queen(BP-CE-4) |
| U-CE-05 | 틈(구멍 1칸) 건너뛰는 점프 | v1 없음 | GAME_DESIGN |
| U-CE-06 | `frame_step_budget`의 저사양 값 | 200(M4 실측 기준). v0.4.5부터 프레임 시간은 `frame_time_cap_ms` 2.0이 함께 묶는다(§6.7) — 예산 값은 저사양에서 단계 수가 아니라 시간 상한이 먼저 닿는지로 다시 본다 | PERFORMANCE_PLAN 실기기 측정 |
| U-CE-07 | 스테이지 코인이 지갑 코인이 되는가 | **해소**: 엔티티당 1회 지갑 코인(GAME_DESIGN §7.4, DM v0.3 §11.1 — DM-GD-02). 엔진은 인벤토리 `coin`·`StageResult.coins_collected` 입력만 넘긴다 | GAME_DESIGN(결정됨) |
| U-CE-08 | 시도 횟수(`attempts`)에 Stop을 넣는가 | 넣지 않음(권장) | GAME_DESIGN |
| U-CE-09 | 재귀 금지(검증 오류) | 금지. 매개변수가 생기면 다시 검토 | 사용자·GAME_DESIGN |
| U-CE-10 | 부딪힌 명령을 별(명령 수 기준)에 반영하는가 | 엔진은 셈. 별 반영은 GAME_DESIGN(`par.commands`를 null로 두면 영향 없음) | GAME_DESIGN |
| U-CE-11 | 시간 메커닉(대기 블록의 쓸모, BP-CE-2) | **D-031로 해소**(`timed_platform` 구름 발판 + 전역 `tick`, 감지 `tick + 1`, 무한 반복 열쇠 `tick mod L` — §8.6·§5.9, DM §6.3 TP-1~TP-8). 다른 시간 메커닉은 제안으로만 | Queen(결정됨) |
| U-CE-12 | "앞이 막혔나?"가 구멍·물에도 '예'인 것을 아이가 받아들이는가 | 설명 문구로 넓힘(§1.3, §9.3) | 플레이테스트(UI_UX_SPEC) |
| U-CE-13 | 놓을 수 없는 곳에 놓기 = 취소(삭제 아님) | 취소(ED-R2) | 플레이테스트 |
| U-CE-14 | 표현 감시 시간 8 s | 8 s(애니메이션 최장의 10배 이상) | UI_UX_SPEC |
| U-CE-15 | 구름 발판 주기 최소공배수 `L`이 클 때(예: 7·8 → 56) 무한 반복 감지가 늦음 | 한 스테이지 구름 주기를 서로 나누어떨어지게 권고(§5.9), 한도가 마지막 방어선 | GAME_DESIGN |
| U-CE-16 | 블록 툴팁(`core.block.*.desc`)의 문체 — 실행 피드백이 아니라 라벨·설명이라 v0.2도 해요체 초안 그대로 | UI_UX_SPEC 문체 표(§1.4)가 정함 — 바꾸면 `prototype/gen_catalog.py`의 문장도 함께 | UI_UX_SPEC |

### 14.3 DATA_MODEL 변경 제안 (DMP — 처리 결과: `INTEGRATION_LOG_DM_AR.md` §1.1, 수정 라운드 1에 표시)

| # | 제안 | 사유 | 영향 | 처리 |
|---|---|---|---|---|
| DMP-1 | §4.4 InputParam `type`에 **`text`**(+ `max_length`) 추가 | §5.3이 `function_define`의 `label`(문자열)을 params로 정했는데 InputParam 타입에 문자열이 없어 §5.3 규칙("params 키는 inputs에 있어야")과 충돌 | `blocks.catalog.json`이 이미 사용. 기각 시 §5.3에서 `label`을 빼고 카탈로그 항목 삭제 | 반영됨(DATA_MODEL v0.3 §4.4) |
| DMP-2 | §10.2 SenseResult `reason`에 **`goals_met`** 추가 | `sense_goal` = 목표 칸 위 **또는 목표 모두 충족**(REQ-BLOCK-017 수용 기준) | 디버거 설명 키 | 반영됨(DATA_MODEL v0.3 §10.2) |
| DMP-3 | §10.3 SimulationEvent에 **`out_of_fuel{cell, needed, have}`**, **`item_used{item, inventory}`** 추가 | 연료 부족·열쇠 소비를 표현 계층이 보여 줄 이벤트가 없다 | 표현·HUD·테스트 | 반영됨(DATA_MODEL v0.3 §10.3) |
| DMP-4 | §10.3 필드 추가: `actor_fell.by_command`(move\|jump\|convey), `interacted_nothing.entity_id`·`reason`(nothing_here\|already_on\|already_open\|not_usable\|needs_key\|needs_switch) | 떨어지는 연출(걷다가/뛰다가/실려 가다가)과 "갸웃" 이유 표시 | 추가 필드라 호환 | 반영됨(변형 — `by_command`에 `vanish` 추가, DATA_MODEL v0.3 §10.3) |
| DMP-5 | §10.6 FailureInfo 코드 추가: **`endless_loop`**(종료, ProgramInterpreter), **`internal_error`**(종료, VM·컨트롤러). 메시지 변형 키 규칙: `core.fail.goals_not_met.<goal_type>`, `core.fail.fell_void.conveyor`, `core.fail.value_out_of_range.input`, 경고 `core.warn.<code>.<reason>` | §5.9 무한 반복 감지, 엔진 방어 실패, 목표별 설명 | 로케일 카탈로그 키 | 반영됨(DATA_MODEL v0.3 §10.6·§3.2 — 변형 키 `core.fail.fell_void.vanish` 추가) |
| DMP-6 | §10.8 TraceEntry 선택 필드: `visible_index`, `statement_id`, `phase`, `value`, `branch`, `iteration`, `iteration_total`, `unit_index`, `unit_count`, `call_stack`, `outcome` | "실행 순서 표시"·"왜 참/거짓" 설명에 필요(§9.2) | 추가 필드라 호환 | 반영됨(DATA_MODEL v0.3 §10.8) |
| DMP-7 | §7.11 ExecutionLimits: `max_steps` 기본 5000 → **10000**, `max_run_ms` 기본 180000 → **240000**이고 뜻을 "**1배속 환산** 실행 시간(일시정지 제외)"으로, `frame_step_budget` 최소 10 | §7.1 근거(시제품 실측·명령당 단계 추정), 느린 속도의 불이익 제거(LIM-T4) | GAME_DESIGN 스테이지 덮어쓰기 범위 | 반영됨(DATA_MODEL v0.3 §7.11) |
| DMP-8 | (즉시 실행 채택 시) §10.8 RunReport `started_by`에 `instant`, 필드 `exploration: bool` | §11 IX-3·IX-4 | StageManager가 평가에서 제외 | **반영**(v0.4 — D-055 채택, DATA_MODEL v0.7.4 §10.8·U-DM-20 해소. 메모리 객체 필드라 `schema_version` 불변) |
| DMP-9 | (Could) §7.8 Hint에 선택 필드 `for_failure_codes: Array[code]` | 스테이지가 흔한 실패(예: 강에 빠짐)에 맞는 힌트를 먼저 제안 | GAME_DESIGN 저작 | 반영됨(DATA_MODEL v0.3 §7.8 — GAME_DESIGN DM-GD-12와 합쳐 이름 `for_failure_codes`) |
| DMP-10 | §5.5 표 아래에 "B1 의미 규칙 목록 = CODING_ENGINE §4.3" 한 줄 연결 | 검증 코드 정본 위치 명시 | 문서만 | 반영됨(DATA_MODEL v0.3 §5.5) |

### 14.4 ARCHITECTURE 변경 제안 (AMP — 처리 결과: `INTEGRATION_LOG_DM_AR.md` §1.1) · 받은 제안

| # | 제안 | 사유 | 처리 |
|---|---|---|---|
| AMP-1 | `BlockRegistry.can_place(block_id, parent_block_id, slot)` + `can_place_in_input(…)` | 슬롯 이름이 블록마다 겹쳐 부모 없이는 판정 불가(§2.2) | 반영됨(ARCHITECTURE v0.3 §3.2·§5.11) |
| AMP-2 | StepResult 추가 필드(`phase`·`statement_id`·`value`·`branch`·`iteration`·`iteration_total`·`call_stack`·`visible`), ProgramInterpreter 추가 조회(`get_current_statement_id()`·`is_inside_forever()`·`get_variables()`·`get_call_stack()`) | 보이는 단계·강조·디버거·forever 목표 확인(§5.4·§6.5) | 반영됨(ARCHITECTURE v0.3 §5.11) |
| AMP-3 | (선택) `ProgramWorldPort.state_key() -> String` | 무한 반복 감지 열쇠를 스냅숏 없이(§5.9) | 반영됨(변형 — **필수** 메서드로 격상, 열쇠에 `tick mod L`: ARCHITECTURE v0.3 §5.2, DATA_MODEL v0.3 §6.3 TP-7) |
| AMP-4 | `ExecutionController.State`: `FINISHED` → `ENDING`·`SUCCEEDED`·`FAILED`, `CLOSED` 추가 | §6.1 | 반영됨(ARCHITECTURE v0.3 §5.11·§6.3·§6.4) |
| AMP-5 | `prepare(…, options: RunOptions = null)` (`goal_evaluate`) | EC-G1·G5 | 반영됨(ARCHITECTURE v0.3 §5.11) |
| AMP-6 | `pause(reason := &"user")`, `resume(reason := &"user")` | 메뉴·포커스·아이의 일시정지가 서로 덮어쓰지 않게(§6.2) | 반영됨(ARCHITECTURE v0.3 §5.11·§6.4·§6.6) |
| AMP-7 | `close()`, `get_last_report()`, `is_editing_locked()`, 신호 `run_started(generation, started_by)` | 장면 전환 정리·편집 잠금·`runs_total` 통계(§6.10, §12.3) | 반영됨(ARCHITECTURE v0.3 §5.11·§6.4·§6.6) |
| AMP-8 | CommandDispatcher: `present_outcome()`·`cancel()`·`sync_to()`·`set_speed()` 전달 + 신호 `outcome_presented(generation)` | 컨트롤러가 표현 포트를 직접 들지 않고 디스패처 하나로(§8.1) | 반영됨(ARCHITECTURE v0.3 §5.11·§6.3·§6.4) |
| AMP-9 | `layer_rules.json`에 "`presentation/editor/**`는 `ProgramInterpreter`·`CommandDispatcher`·`BoardSimulation`·`ProgramWorldPort`를 참조하지 않는다" 규칙 | REQ-BLOCK-040 의존성 검사 자동화 | 반영됨(ARCHITECTURE v0.3 §2.4 R-14, TEST_PLAN LC-T16) |
| (받음) AP-PP-3 | PERFORMANCE_PLAN §12.3 → 이 문서 §6.7: `tick()` 단계 예산에 시간 상한(기본 2.0 ms, `ClockPort`) 병행 | 저사양에서 프레임 예산 보장 | **채택**(v0.4.5 — Queen D-064 M1 필수 · D-065 C6-4·Q2 (a)): P3-M 측정에서 단계 예산만으로 최악 보드 프레임이 109.6 ms(§5.12) → `ExecutionLimits.frame_time_cap_ms`(제품 2.0, 0 = 끔 — §6.7·§7.1·DATA_MODEL §7.11). 1 ms 해상도는 §6.7에 적었다(실제 끊김 = 상한 이상·상한 + 1 ms 미만). v0.4.4의 "`VirtualClock`은 한 `tick()` 안에서 멈춰 있다"는 틀렸다 — `InstantPresenter`가 명령마다 tick 안에서 앞당기므로 HeadlessRunner 경로는 0(끔)이다. 결정성 영향 없음(DET-4) |
| AMP-10 (수정 라운드 2) | AR §5.11·§5.14.5: 결과 확정 신호를 ENDING **진입** 때(연출 완료 뒤가 아님). ST-1은 이 신호에서 평가·보상(시도 ID 멱등)·`save_now` | AR3-004 · QD-12 — ENDING 중 close·종료·크래시에도 성공 유지(EC-END1~4) | **반영됨**(변형 — 수정자 G1이 새 신호 `run_concluded(report)`를 만들고 `run_finished`는 화면 알림으로 남김, ARCHITECTURE v0.5 §5.11·ST-1·ST-2·ST-5. 이 문서는 그 이름을 따랐다) |
| AMP-11 (수정 라운드 2) | AR §5.2 `state_key()` 주석에 "= `snapshot().to_dict()`에서 `tick`만 `tick mod L`로 바꾼 정규 직렬화, 별도 직렬화 금지" | AR3-020 — 열쇠 완전성을 구현에서 강제(VM-E2a·b, SIM-T52~T54) | 수정자 G1(`state_key` 계약 몫)에 전달 |
| AMP-12 (수정 라운드 2) | AR §3.2 InstantPresenter·VirtualClock 행: "`tick()` 루프마다 `advance(16)`" → "루프마다 `advance(100)` + `InstantPresenter`가 명령마다 명목 1배속 표현 시간(CE LIM-T6)만큼 앞당김" | AR3-009 — headless 시간 누적 ≥ 화면 누적(LIM-T8) | 수정자 G1·Queen 확인 대기(문구 한 줄) |

### 14.5 브리프 변경 제안

| # | 제안 | 사유 | 영향 | 처리 |
|---|---|---|---|---|
| BP-CE-1 | 용어집 추가: **보이는 단계**(visible step — Step 1회 단위), **단위 명령**(unit command — `move_forward(3)` = move 3개), **무한 반복 감지**(`endless_loop`), **경고**(비종료 실패 설명) | 여러 문서(UI_UX·GAME_DESIGN·TEST_PLAN)가 같은 말을 써야 함 | 용어집 | 보류(BRIEF 용어집에 아직 없음 — Queen 판단 대기. 이 문서·UI_UX_SPEC·TEST_PLAN은 같은 말을 쓴다) |
| BP-CE-2 | BRIEF §5에 **시간 메커닉** 검토(예: 일정 틱마다 열리고 닫히는 문·다리, 움직이는 발판) — 추가 권한은 A2 | v1 메커닉에 시간 요소가 없어 L1 `wait` 블록이 퍼즐에 쓸모가 없고, REQ-BLOCK-009 수용 기준("움직이는 오브젝트의 상태 변화")을 의미 있게 검증할 수 없다. 엔진은 이미 "모든 명령 1틱"(SIM-G1)이라 추가가 쉽다 | A2(메커닉), GAME_DESIGN, 무한 반복 감지 열쇠에 `tick mod 주기` 추가 | 반영됨(BRIEF D-031 — 전역 `tick`·`timed_platform`·무한 반복 열쇠 `tick mod L`, DATA_MODEL v0.3 §6.2~§6.4) |
| BP-CE-3 | D-018 "즉시 실행"을 §11 설계(지금 상태에서 실행·성공 아님·EXPLORED 상태)로 사용자에게 확인 | 제안 내용 구체화 | 사용자 결정 | **해소**(D-055 OD-15 채택 — v0.4) |
| BP-CE-4 | BRIEF §4 `interact` 표시(ko) "상호작용(손)" → 문구 검토 후보 "손 쓰기" | 8세 어휘 | UI_UX_SPEC | 보류(BRIEF §4 표시 이름 그대로 — 문구 검토는 UI_UX_SPEC, U-CE-04) |
| BP-CE-5 | BRIEF §4 `jump` 비고를 "앞 1칸, 높이 차 −1·0·+1, 틈 건너기 없음, 2 이상은 `too_high` 경고"로 확정 | "세부는 CODING_ENGINE"을 닫음 | GAME_DESIGN | 부분 반영(BRIEF §4 비고는 그대로, 같은 규칙이 PRD REQ-BLOCK-008 수용 기준에 들어감) |
| BP-CE-6 | D-026 보충: **부딪힘(`blocked`)·`too_high`·`interacted_nothing`·`door_locked`는 비종료 경고**(실행 계속), 낙하·연료·한도·무한 반복·목표 미달은 종료 실패 — D-번호로 승격 | U-DM-02 확정을 모든 문서가 같은 전제로 | GAME_DESIGN·UI_UX | 반영됨(BRIEF D-032, PRD REQ-EXEC-905) |
| BP-CE-7 | 새 블록 추가 없음(30종 그대로). 확장 시험 블록 `turn_around`는 **테스트 픽스처 전용**(카탈로그에 넣지 않음) | REQ-BLOCK-901 대조 유지 | — | 반영됨(30종 유지 — PRD REQ-BLOCK-901 대조) |

### 14.6 변경 이력

| 날짜 | 버전 | 내용 | 작성 |
|---|---|---|---|
| 2026-11-28 | 0.1 | 최초 작성(Phase 0). 블록 카탈로그 30종 + `blocks.catalog.json`(검사 REG-01~16 통과), 레지스트리·편집 모델·검증 규칙 34코드·스택 VM·상태 기계·한도·BoardSimulation 의미 확정(U-DM-01·02·07·12·13·14), 디버거·실패 카탈로그·즉시 실행(제안)·평가 입력, 단위 테스트 216개, Phase 0 시제품 VM 실측(T1~T13, 성능), ADR-0012~0014 | B1 |
| 2026-11-29 | 0.2 | **수정 라운드 1**(수정자 F1, Queen 배정 `docs/_shared/review/FIX_ROUND_1.md`). KNOWN_ISSUES #2: D-031 반영 — §8.2 SIM-G1 개정(틱이 판정에 쓰임)·새 SIM-TK(틱 넘김: 구름 상태 이벤트 맨 앞 → 선 구름이 사라지면 `fell_void{vanish}`)·SIM-P3(판정 틱), §8.3 `sense_blocked` = `tick + 1`·SIM-S1, §8.4 `wait`·이동의 새 틱 판정, §8.6 구름 발판 행, §8.8 `[TK…]` 머리·vanish 행, §8.10, §9.3 감지 설명 `{tick}`·`.cloud` 변형 키, §10.3 `core.fail.fell_void.vanish`, BD-12·U-CE-11 해소, K-16. **R1-001**: §5.9 무한 반복 열쇠 = 프레임 + 변수 + `state_key()`(`tick mod L`) — 증명 갱신·재현 사례 기록. D-035: 실행 피드백 ko 예시(검증·드롭·팔레트·실패·경고·감지·즉시 실행)를 반말로, 빨강 → 주황(R2-020 §3.8 카운터 포함, QD-9), K-17·§10.1. 역방향 정합(INTEGRATION_LOG §5): §14.3·§14.4·§14.5 처리 표시, §6.10 API = AR v0.3(`run_started` 추가, `started_by_override` 삭제), §6.12 HeadlessRunner(application)·QD-1(`InstantPresenter`·`VirtualClock` 제품 코드 — §6.7·§13.0), `palette.input_limits`(§3.6·§3.8), §2.8 HeadlessRunner 시그니처. 새 절 §1.7(참고 서비스와 다른 점, REQ-BRAND-017), EC-G6(REQ-PLAY-002)·EC-G7(TP-4), U-CE-07 해소, U-CE-15·16, AP-PP-3 보류 기록. 단위 테스트 15개 새 ID(VM-T42~T44·SIM-T43~T51·EC-T33~T34·DBG-T10) → 합계 231. QD-5 부록 A REQ 추적표(Must 86건) | F1 |
| 2026-11-29 | 0.3 | **수정 라운드 2 — AR3-003·004·008·009·020**(수정자 G2, Queen `docs/_shared/review/FIX_ROUND_2.md` QD-11·QD-12 — R3 독립 아키텍처 검토 `ARCH_REVIEW.md`). **AR3-003**(MAJOR, QD-11 실행 제어 몫): 트리 일시정지 = GameManager 소유(퍼즐 화면·엔진은 켜고 끄지 않음 — §6.9), 일시정지 메뉴에서 나가기 순서 고정(오버레이 닫기 → `stop()`·`close()` → 트리 해제 → `SceneManager.request()`), 새 EC-W2(표현 감시 = 잘린 dt 누적, `pause`가 멈추고 `resume`이 0부터 다시 검), WAITING 중 `resume`이 이유를 지우게 §6.2 표 정정(v0.2 "무시" → PAUSED{menu}에 갇히던 결함), LIM-T3 보충. **AR3-004**(MAJOR, QD-12): 결과 확정과 연출 분리 — ENDING **진입** 때 보고서 + `run_concluded`(ARCHITECTURE v0.5의 새 신호 — §6.10 API에 추가) → StageManager 평가·보상·`save_now` → 그다음 연출, `run_finished`는 화면 알림(세대마다 1회)(EC-END1~4, §6.1 표·그림·§6.2 표·내부 사건·§6.11), ENDING 중 stop·reset·restart·close·앱 종료에도 결과 유지·`run_concluded` 1회, 보상 멱등은 시도 ID(StageManager ST-5). **AR3-008**: EC-SEQ1·CD-2·CD-5 — 완료 통지 `(g, seq)` 완전 일치, 받은 뒤 대기 정보 비움. **AR3-009**: LIM-T0(시간원 = `ClockPort` 하나, `tick(delta)` 인수 무시)·LIM-T2(자르기는 프레임 경계만)·LIM-T6(명목 1배속 표현 시간 표 + 표현 계약)·LIM-T7(누적·판정 지점 = `tick()` 시작 + 명령 완료)·LIM-T8(headless ≥ 화면 보증, 기본 한도 일관성), §6.12 HeadlessRunner 시계 = 루프마다 100 ms + 명령마다 명목 시간, LIM-2 상수. **AR3-020**: §5.9 VM-E2a~d(`state_key()` = 스냅숏 정규 직렬화, 보드·VM 필드 분류 강제, restore 성질 테스트). 요약 K-18·K-19. §14.1 계약 행(GAME_DESIGN·UI_UX_SPEC·ARCHITECTURE·MODULE_SYSTEM), §14.4 AMP-10~12. 단위 테스트 10개 새 ID(VM-T45·CD-T11·SIM-T52~T54·EC-T35~T39) → 합계 **241** | G2 |
| 2026-12-07 | 0.4 | **Phase 3 착수 계약**(Queen D-056 — `docs/phase-reports/PHASE3_PLAN.md` 부록 C, 반영 P3-S(Queen 배정)): **C-3 즉시 실행 채택**(D-055 OD-15) — §6.1 상태 `EXPLORED`(enum 맨 뒤, 기존 순번 불변)·상태도, §6.2 전이 표에 `instant_run(p)` 열과 EXPLORED 행(IX-R1·IX-R4) + 내부 사건 "즉시 실행의 끝"(EXPLORED·`exploration_goals_reached`·`run_finished`, 실패는 보통 실패 길 — IX-2~4·IX-R2·R3를 옮김), §6.10 API(`instant_run`·`exploration_goals_reached` — ARCHITECTURE v0.9.5 §5.11과 같음), §6.11 `started_by = instant`·`exploration`, §11 머리·IX-3·§11.4 "채택" 표기, §12.3 · **C-7** §6.12 HeadlessRunner `_init(blocks, mechanics)`·상속 가능 · **C-12** §13.0 ScriptedWorld `evaluate_goals()` 기본 `[]`(목표 없음 → 끝 = 성공) + 선택적 목표 대본 · §14.2 U-CE-02·§14.3 DMP-8·§14.5 BP-CE-3 해소. 테스트 ID·이름·합계 241 불변 | P3-S(Queen 배정) |
| 2026-12-07 | 0.4.2 | **Queen D-057 CR-19**(반영 P3-A(Queen 배정), Phase 3 단계 2): §1.3 ko 이름 `repeat_until` "~할 때까지 반복" → **"될 때까지 반복"**, `sense_goal` "목표에 도착했나?" → **"목표에 왔나?"**(UX-R12 이름 ≤ 8자) · "설명" 열 = 전문(`help`) · §1.5 글자 수 규칙(`desc` ≤ 30자 = 전문·첫 문장·줄인 문장 표 4개) · **Q-7** 함수 프리셋 이름 키 `core.func.preset_a~h`(ko·en `blocks.json`). 다른 절의 옛 이름 인용(§3.2 ED-R3·§9.3 표)과 BRIEF §4·UI_UX_SPEC §6.8·GAME_DESIGN W3 문서는 단계 6 정본 반영 몫(PHASE3_NOTES_A 요청). 블록 ID·`blocks.catalog.json` 값·테스트 ID·합계 불변 | P3-A(Queen 배정) |
| 2026-12-07 | 0.4.3 | **Queen D-058 CR-E2**(Phase 3 단계 2 결정, P3-E N-E03·N-E04): §10.2 `cheer_key` 값 = `core.fail.cheer.{so_close, almost, its_ok}`(돌아가며)·`core.validate.cheer`(예약 이름 — 실패·검증 코드 아님), 변형 `tip_key` = 변형 키 + `.hint`. 테스트 ID·합계 불변 | Queen |
| 2026-12-07 | 0.4.4 | **Queen D-058**(P3-V UX-A07 발견): §9.3 `sense.blocked.height` ko "…— 점프로 갈 수 있을지도!"(31자) → "…— 점프해 볼까?"(24자, UX-R13 한 문장 ≤ 30자), §8 해당 설명 줄 같게. en 그대로. 테스트 ID·합계 불변 | Queen |
| 2026-12-07 | 0.4.1 | **Queen D-057**(단계 0 검토 결정, 반영 P3-S(Queen 배정)): **CR-1** §3.2 EditOp 모양(한 클래스·종류 14·정적 생성자 — "8종"은 셈 오류, 표 전부가 계약) · **CR-2** §3.9 ProgramChange · **CR-3** §3.4 DragSource·DropTarget · **CR-4** §9.3 ConditionExplanation · **CR-5** §9.4 StepInfo · **CR-6** §6.12·§7.3 InstantPresenter 생성자·`present_nominal_ms` · **CR-17** §8.2 MechanicRegistry · **CR-12~16** §13.0 대역 API(`call` → `call_fn`) · **Q-1** §11.3 IX-R6·§6.2(즉시 실행 실패 = 보통 실패 길, `run_concluded(exploration = true)`, EC-END1 예외 없음). 테스트 ID·합계 불변 | P3-S(Queen 배정) |
| 2026-12-08 | 0.4.5 | **Queen D-065 — Phase 3 단계 6 정본 맞춤**(반영 P3-L, 근거 `docs/phase-reports/PHASE3_STEP6_BRIEF.md` §2·§3 · `PHASE3_STEP6_INVENTORY.md` W4 · `PHASE3_REVIEW.md`). **계약 C6-1~C6-7**: §9.6 `get_goal_status()` 본문 DBG-G1~G5(표현 기준 목표 진행 · prepare/reset = 처음 상태 값 · 해 보기는 갱신 안 함 · StepInfo `tick`·`next_tick_cloud`도 표현 기준 · 화면은 이 질의 + 세션 `cloud_params()`만) · §3.2 ED-R4 「모두 지우기」 = 기존 ED-BATCH 하나(새 연산 종류 없음 — EditOp 14종 그대로) · §6.8 **EC-W3** 결과 연출 감시(`outcome_presentation_timeout`)·§6.7 tick이 ENDING 감시 · §6.7·§7.1·K-12 **`frame_time_cap_ms`** 2.0(0 = 끔, Core 기본만, headless 0 — AP-PP-3 채택 §14.4) · §5.9 **VM-E2e** 열쇠 캐시(상태 세대 — 열쇠 정의·SIM-T52 불변) · §9.4 변수 띠 = 자동 실행 중에도(C6-6) · §3.1 R-14(세션 월드 포트 받기 금지 — C6-7). **R-α 정본 어긋남**: ① §6.1 그림 resume = 멈추기 전 모드(표가 정본) ② §6.2 WAITING 완료 때 한 단계 모드면 언제나 `user`(A1) ④ §7.2 "가장 안쪽 반복" = 실행 스택(Q3 (a)) ⑤ EC-GEN1 호출의 몫(Q-E2) ⑦ §6.2 VM `command` 행 `node_entered`(CR-E1) · A2 prepare = 디버거 지움(§6.2·§6.3 IDLE 불변식) · A8 `ignored_call`(§6.2 PAUSED 행) · A12 VM-V4·V7 리터럴도 범위 확인 · A6 §11.4 기록하기 = 넣은 노드로 실행. **R-β ⑤** §10.3 `collect_*` 문장 `{item}`. **Q6** §10.3 reach `{n}` = 맨해튼 거리. **CR**: A1 `EditOp.duplicate_node` · A2 §2.2·§3.9·§4.1 보조 이름 · A3 옛 블록 이름(§3.2 ED-R3·§8.3·§9.3·§10.3 + `prototype/gen_catalog.py`) · E3·E4(§5.3 VmFrame 보조·§6.10 `logger`·`allow_experimental`·`get_normalized_run_ms()`·§9.6 `next_hint_level`·`bind_world`·`set_cloud_params`·§6.12 `_make_world`) · E6 §6.12 실행할 수 없을 때의 보고서 · E7·Q7 VM-T45 픽스처 위치 · G4 goals_not_met `node_id`·`command_seq` · H3 §9.4 화면은 프레임마다 당겨 씀 · Q-C2a CD-5 `completion_seq_mismatch` · Q-C2b LIM-T6 비례 축소 · Q-E3 목표 ≥ 1(EC-G1·IX-R2·`sense_goal`) · Q-6 §8.1 디스패처 보조 · Q12 N-A(§2.5 CP-4 먼저·§2.6 `function_define` 항목·§3.4 표 밖 실패 코드·§4.4 세부 순서) · Q13 §2.6 팔레트 문장 자리표시자 없음. §5.12·§6.7·§7.1 Phase 3 실측 기록(최악 보드 109.6 ms — 고친 뒤 값·BENCH-07 방법은 P3-K 측정 대기). 테스트 ID·이름·합계 241 불변 | P3-L |
| 2026-12-08 | 0.4.6 | **Queen D-066 — Phase 3 단계 6b 정본 마무리**(반영 P3-K(Queen 배정), 근거 `docs/phase-reports/PHASE3_NOTES_I.md` N-I-01·N-I-08·변경 요청 ① · `PHASE3_NOTES_K.md`): §9.6 디버거 선택 인수 둘 — `begin_run`의 넷째 `exploration: bool = false`(해 보기는 목표 진행 갱신 안 함 — DBG-G3) · `on_outcome`의 넷째 `presented: bool = true`(디스패치 때 false = 결과·경고만, 표현 완료 때 true = 표현 기준 상태 — DBG-G1) · §5.12 "성능 (Phase 3 고친 뒤)" 행(M1 전·후 실측 + BENCH-07 방법 v2 첫 값 — VM-P5, 남은 것 = 명령 있는 반복의 열쇠 재직렬화) · §6.7 측정 줄. 계약 이름·기존 시그니처 불변(선택 인수만 — 코드와 같음) | P3-K(Queen 배정) |
| 2026-12-12 | 0.4.7 | **Queen D-099 — Phase 5 단계 1.5 실패 원인 변형**(구현·근거 P5-I0 `docs/phase-reports/PHASE5_NOTES_I0.md` 15번·9번, N-I0-03~05 · UI_UX_SPEC 6.8절과 같은 문장): 10.3절 두 행 — `fell_water`·`fell_void` 변형 `.bridge_folded`(이번 실행에서 스위치가 접은 다리 — CR-C3-6) · `goals_not_met` 변형 `.entity_state.keep`("그대로 둬" 목표를 바꿔 버림 — CR-C4-8). 실패 코드·개수 불변(변형 키만), 시뮬레이션 결정성 불변(시작 상태 = 불변 필드) | Queen |
| 2026-12-12 | 0.4.8 | **Queen D-101 — Core PATCH 0.2.1 숫자 칩 = 탭 삽입 대상**(구현·근거 P5-F1 `docs/phase-reports/PHASE5_NOTES_F1.md` CD-2): 3.3절 표 한 줄(숫자 칩을 고른 뒤 식 블록 탭 = 같은 `InsertNode`, 자리 = 그 칩 자리) · ED-CUR1에 칩 자리. 편집 연산·EditOp 14종·검증 규칙 불변(입력 경로만) | P5-F1 |
| 2026-12-12 | 0.4.9 | **Queen D-103 ③ — Core PATCH 0.2.2 칩 삽입 대상의 수명**(구현·근거 P5-F2 `docs/phase-reports/PHASE5_NOTES_F2.md` 3번 · R-α RA-03 · R-β RB-07): ED-CUR1 — 칩 자리 커서는 칩이 골라진 동안만, 식 블록 없이 닫으면 열기 전 자리로 · 문장 탭 = 그 자리에. 편집 연산·EditOp 14종·검증 규칙·`tap_target` 불변(편집기 입력 경로만) | P5-F2 |
| 2026-12-13 | 0.4.10 | **Phase 6 단계 1.5 정본 동기화**(Queen D-114 Q-ED-1 · D-115 Q-CS-2 — `docs/phase-reports/PHASE6_STEP15_BRIEF.md` 5절 1, 반영 P6-ID(Queen 배정) — 반영표 `docs/phase-reports/PHASE6_NOTES_ID.md`, 구현 P6-ED CR-ED-5): 6.10절 `replay(program)` 한 줄(ARCHITECTURE v0.9.18 §5.11과 같은 시그니처) · `run_started` 줄에 "즉시 실행·다시 보여 주기는 내지 않는다" · 6.11절 `started_by` += `replay` · 11.3절 끝 "다시 보여 주기" 문단(받는 상태 · 보통 검증 · reset 먼저 · 평가·보상·통계 없음). 블록·검증 규칙·편집 연산·시험 ID 불변 | P6-ID |
| 2026-12-18 | 0.4.11 | **Phase 6 단계 6 통합 정본 줄**(Queen D-119 · D-120 Q-F2-2 — `docs/phase-reports/PHASE6_STEP6_BRIEF.md` 8절 4 · 5, 반영 P6-I1(Queen 배정) — F2 메모 5절 요청): §1.5 로캘 블록 설명 `desc` · `help` = 반말(줄인 문장 표 넷도) · `help` ≠ `desc`(desc와 같던 21개 = 「더 알아보기」 한 줄, BUG-0068) · 글자 수 규칙 문장. §1.3 표 · 블록 ID · `blocks.catalog.json` 값 · 검증 규칙 · 시험 ID 불변 | P6-I1 |
| 2026-12-22 | 0.4.12 | **Core 0.3.5**(Queen D-176 — P8-E 메모 6 · 11절): §6.10 다음 문장 미리 보기 · §9.3 묶은 조건은 판단이 나온 쪽의 까닭(BUG-0108) · §9.4 `callers` · `tick_cloud` |
| 2026-12-22 | 0.4.13 | **Core 0.3.5 단계 5**(Queen D-179 — P8-K 메모 4절): §2.3 REG-04 검사 자리 = 조립 루트(그전에는 적혀만 있고 구현이 없었다) |

## 부록 A. REQ 추적표 (QD-5)

PRD에서 **CODING_ENGINE이 담당(공동 담당 포함)인 Must REQ 전부**(86건 — 근거 `docs/_shared/review/r2/out/req_coverage.json`, 담당 열 `CE`). "다루는 절"은 이 문서 절·규칙 ID·단위 테스트 ID. R2-011의 "부분 반영" 9건에는 CE 담당이 없다. 비고의 "보강"은 수정 라운드 1에서 내용을 더한 것이다.

| REQ ID | 다루는 절 | 비고 |
|---|---|---|
| REQ-BRAND-017 | §1.7 참고 서비스와 다른 점(엔진 몫) · 화면 몫은 UI_UX_SPEC §4.9 | 보강 — 수정 라운드 1에 §1.7 새로 둠(PRD 수용 기준 "'참고와 다른 점' 절") |
| REQ-PLAY-002 | §6.6 EC-G6(보드를 바꾸는 길은 실행뿐) · §11.3 IX-R2 · §12.1 `success` | 보강 — EC-G6 새로 둠 |
| REQ-PLAY-011 | §3.2 편집 연산 · §3.3 드래그·탭 · §3.9 API |  |
| REQ-PLAY-012 | §6.3 Run · §8.1 CD-1 · §8.10 · §6.12 | 3D 최종 칸 대조는 TEST_PLAN(TEST-008) |
| REQ-BLOCK-001 | §1.2 · §1.3(30종) · §3 |  |
| REQ-BLOCK-002 | §3.3 · ED-CUR · PM-T26 |  |
| REQ-BLOCK-003 | §2.5 CP-1~4 · §3.4 DT-1~8 · PM-T09·T24 |  |
| REQ-BLOCK-004 | §1.3 #1 · §8.4 `move` M1~M6 · SIM-T01·T04 |  |
| REQ-BLOCK-005 | §1.3 #2 · §8.4 `move`(backward) · SIM-T02 |  |
| REQ-BLOCK-006 | §1.3 #3 · §8.4 `turn` · SIM-T03 |  |
| REQ-BLOCK-007 | §1.3 #4 · §8.4 `turn` · SIM-T03 |  |
| REQ-BLOCK-008 | §1.3 #5 · §8.4 `jump` J1~J6(K-3) · SIM-T09~T11·T49 |  |
| REQ-BLOCK-009 | §1.3 #6 · BD-12 · §8.4 `wait` · §8.6 구름 발판 · SIM-T12·T44·T46 | D-031 반영(수정 라운드 1) |
| REQ-BLOCK-010 | §1.3 #9·#10 · §5.6 · §5.9 · §5.10 · VM-T10~T12·T30~T32 | 무한 반복 열쇠 `tick mod L`(R1-001) |
| REQ-BLOCK-011 | §1.3 #8 · BD-2 · §5.6 · VM-T06~T08 |  |
| REQ-BLOCK-012 | §5.6(중첩) · VM-T09·T37 |  |
| REQ-BLOCK-013 | §1.3 #11 · §5.5 · §5.6 · VM-T13 |  |
| REQ-BLOCK-014 | §1.3 #12 · §5.6 · VM-T14 |  |
| REQ-BLOCK-015 | §1.3 #13 · §8.3 `sense_blocked`(`tick + 1`) · SIM-T14·T47·T48 |  |
| REQ-BLOCK-016 | §1.3 #14 · §8.3 `sense_item` · SIM-T15 |  |
| REQ-BLOCK-017 | §1.3 #15 · §8.3 `sense_goal` · SIM-T16 |  |
| REQ-BLOCK-018 | §1.3 #16 · BD-4·BD-5 · §5.7 · VM-T26 |  |
| REQ-BLOCK-019 | §1.3 #17 · §5.7 · §4.3 `recursive_call` · VM-T24·T27 |  |
| REQ-BLOCK-020 | §1.3 #18 · BD-6·BD-7 · §5.8 · §9.4(변수 값 보기) |  |
| REQ-BLOCK-021 | §1.3 #19 · §5.8 · §4.2 `unknown_variable` |  |
| REQ-BLOCK-022 | §1.3 #20~#27 · §5.8 VM-V1~V8 · VM-T18~T21 |  |
| REQ-BLOCK-023 | §1.3 #28~#30 · §5.5(단락 평가 없음) · VM-T15 |  |
| REQ-BLOCK-024 | §5.6 · §5.12 T4 · VM-T38 | 스테이지 쪽은 GAME_DESIGN |
| REQ-BLOCK-025 | §5.7 · VM-T25 | 스테이지 쪽은 GAME_DESIGN |
| REQ-BLOCK-027 | §1.1 · §2.3 REG-01·02 · REG-T04 |  |
| REQ-BLOCK-028 | §1.1 · §1.5 · §2.3 REG-03 |  |
| REQ-BLOCK-029 | §1.1 · §1.5 · §2.3 REG-03 |  |
| REQ-BLOCK-030 | §1.1 · §2.3 REG-04 |  |
| REQ-BLOCK-031 | §1.3 · §2.3 REG-05 · 시험 `tests/unit/coding/test_block_type_enum.gd`(REG-T05는 REG-06을 본다) |  |
| REQ-BLOCK-032 | §1.3 · §2.3 REG-09 · §4.2 `param_out_of_range` · §3.8 `input_limits` |  |
| REQ-BLOCK-033 | §1.3 · §2.5 · §3.1 |  |
| REQ-BLOCK-034 | §2.4 · §2.3 REG-08 · REG-T06 |  |
| REQ-BLOCK-035 | §1.3 · §2.3 REG-12·16 · §2.8 |  |
| REQ-BLOCK-036 | §1.1 · §2.6 · §4.2 · REG-T14 |  |
| REQ-BLOCK-037 | §2.7 · REG-T10 |  |
| REQ-BLOCK-038 | §2.1 · §2.2 · §13.1 |  |
| REQ-BLOCK-039 | §1.1 · §1.6 · §2.1 |  |
| REQ-BLOCK-040 | §3.1 · AR §2.4 R-14 |  |
| REQ-BLOCK-041 | §2.6 · §3.8 · PV-T10·T11 · REG-T13 |  |
| REQ-BLOCK-901 | §1.1 · §2.3 REG-15 · REG-T02 |  |
| REQ-BLOCK-902 | §1.3 #7 · §8.5 · SIM-T17~T29 |  |
| REQ-BLOCK-904 | §1.3 #10 · §5.6 · §5.10 · §6.6 EC-G1 · §7.2(`forever_limit`) · EC-T16·T17 |  |
| REQ-EXEC-001 | §3.9 · §13.2 |  |
| REQ-EXEC-002 | §4 · §13.3 |  |
| REQ-EXEC-003 | §5 · VM-T01 |  |
| REQ-EXEC-004 | §6.1 · §6.2 · EC-T24·T25 |  |
| REQ-EXEC-005 | §9 · §13.8 |  |
| REQ-EXEC-006 | §8.1 · §13.5 |  |
| REQ-EXEC-007 | §4.1 · §6.3 · PV-T40 |  |
| REQ-EXEC-008 | §5.1 · §6.12 · §11.2 |  |
| REQ-EXEC-009 | §6.3 Run · §6.7 |  |
| REQ-EXEC-010 | §6.2(WAITING_PRESENTATION) · §8.1 · §8.10 |  |
| REQ-EXEC-011 | §6.3 Stop · §7.4 · EC-T07 |  |
| REQ-EXEC-012 | §6.3 Reset·Restart · §5.2 · EC-T08·T09 |  |
| REQ-EXEC-013 | §6.5 · §5.11 DET-4 · EC-T11·T12 |  |
| REQ-EXEC-014 | §6.5 · §9.1 |  |
| REQ-EXEC-016 | §4.5 · §10 · §10.6(DBG-T06) |  |
| REQ-EXEC-017 | §10.3 · §10.4 · §10.6 |  |
| REQ-EXEC-018 | §3.5 · §6.3 |  |
| REQ-EXEC-019 | §7.1 · §7.2 · §5.9 |  |
| REQ-EXEC-020 | §7.3 · §6.7 · §6.12 · EC-T20·T21·T38·T39 |  |
| REQ-EXEC-021 | §7.4 · §6.4 |  |
| REQ-EXEC-022 | §6.9 · §6.4 · §6.8 · §6.2(EC-END·EC-SEQ1) · EC-T35~T37 |  |
| REQ-EXEC-901 | §5.11 · §8.9 |  |
| REQ-EXEC-902 | §3.2 ED-R1 · §3.9 |  |
| REQ-EXEC-903 | §5.1 · §5.4 · §5.7 |  |
| REQ-EXEC-904 | §8.2 SIM-G1·SIM-TK·SIM-P3 · §8.3 SIM-S1 · §5.9 · §6.6 EC-G7 · VM-T42~T44 · SIM-T47·T48·T51 | D-031 반영(수정 라운드 1) — v0.1에는 없었음 |
| REQ-EXEC-905 | §8.4 SIM-M6 · §10.3 · §10.4 · §6.11(`warnings`) |  |
| REQ-EXEC-906 | §8.6 구름 발판 · §8.2 SIM-TK · §2.8 · SIM-T43~T50 · EC-T33·T34 | D-031 반영(수정 라운드 1) — 파라미터 범위 검사는 MODULE_SYSTEM |
| REQ-PROG-014 | §12.2 EV-2 · §6.11 |  |
| REQ-PROG-020 | §8.7 · §6.6 · SIM-T37 |  |
| REQ-UI-004 | §3(편집 논리 모델) · §6.1(버튼 상태) | 화면 그림은 UI_UX_SPEC |
| REQ-ARCH-025 | §3.1 · §5.1 · §8(BoardSimulation ↔ 표현 분리) |  |
| REQ-ARCH-026 | §3.1(대체 프론트엔드 `ProgramBuilder`, 엔진 diff 0) | 보강 — 수용 기준 문장 추가 |
| REQ-ARCH-902 | §8.2 SIM-P2 · §8.4 `turn`(D-025) |  |
| REQ-TEST-001 | §13.2 |  |
| REQ-TEST-002 | §13.3 |  |
| REQ-TEST-003 | §13.4 |  |
| REQ-TEST-004 | §13.5 · §13.6 |  |
| REQ-TEST-008 | §8.1 · §8.10 · §6.2 | 통합 테스트 자체는 TEST_PLAN |
| REQ-PROC-008 | 이 문서 전체 · 머리 표 · 부록 A |  |
