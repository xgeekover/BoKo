# ADR-0005: 프로그램 = JSON 직렬화 AST(고정 node_id) + 명시적 스택 단계 실행 VM

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-28
- **작성**: A2 아키텍트
- **근거 자료**: BRIEF D-006·D-007·D-018·D-027, `DATA_MODEL.md` §4·§5·§10, `ARCHITECTURE.md` §5.11·§6.3·§6.4

## 맥락

- 원문 §4.1-B: "프로그램은 내부적으로 명확한 데이터 모델 또는 AST 형태로 표현한다", "블록 UI를 변경하더라도 실행 엔진은 영향을 받지 않아야 한다". 원문 §2.3: 방식 A·B는 "동일한 프로그램 실행 엔진을 사용해야 한다".
- 원문 §5.3: 전체 실행·중지·재시작·한 단계 실행·현재 블록 표시·실행 순서 표시, 그리고 실행 횟수·시간 제한·취소.
- GDScript의 재귀 + `await` 인터프리터는 한 단계 실행·취소·한도를 각각 따로 구현해야 하고, 깊은 중첩·재귀에서 스택 넘침 위험이 있다.
- 실행 중 강조·추적·힌트·실패 위치는 "블록 하나"를 가리킬 안정된 이름이 필요하다.

## 결정

1. **AST 형식**(DATA_MODEL §5): 최상위 `{format:"boko.program", schema_version, next_node_seq, variables[], functions[], main[]}`. 노드 = `{node_id, block_id, params, 슬롯(body/then/else/condition/value/left/right/operand)}`. `params` 값은 리터럴 또는 식 노드(객체). START…END = `main` 배열.
2. **`node_id` 고정**: `"n" + next_node_seq`로 발급하고 **재사용하지 않는다** — 편집 후에도 기존 노드 ID가 바뀌지 않는다.
3. 블록 메타데이터는 `core/data/blocks/blocks.json`의 BlockDefinition(원문 §5.2 속성 10종)이고, 실행 의미는 `execution.kind`+`op`로 Core 처리기를 고른다(레지스트리 기반, 원문 §5.2).
4. **VM**: `ProgramInterpreter`는 명시적 스택(프레임: 노드·슬롯·반복 카운터·호출 프레임)을 가진 단계 실행기. `step()` 한 번 = 노드 하나 평가. 명령 블록은 `StepResult{kind:"command"}`로 **단위 명령**(예: `move_forward(3)` → `move` 3개)을 내보내고 `AWAITING_COMMAND`로 멈춘다. `resume(outcome)`으로 이어 간다. 재귀·`await` 없음.
5. 실행 제어(`ExecutionController`)는 같은 `step()`으로 Run(프레임 예산만큼 반복)·Step(다음 보이는 단계까지)·Pause·Stop·Reset·Restart를 구현한다. 한도: `max_steps`, `max_commands`, `max_call_depth`, `max_run_ms`(ClockPort), `frame_step_budget`(DATA_MODEL §7.11).
6. 실행은 ProgramModel의 **깊은 복사본**으로 한다(실행 중 편집이 VM을 망가뜨리지 않음).
7. `repeat_forever`(D-027)는 스스로 끝나지 않는 반복이며, 목표 달성(`ended_by=goals_met`)·종료 실패·한도 중 먼저 오는 것에서 끝난다.
8. 방식 A(블록 조립)와 방식 B(명령 실행), 제안된 "즉시 실행"(D-018)이 모두 이 AST → Validator → Interpreter 한 경로를 지난다.

## 근거

- JSON AST는 저장(초안)·스테이지 데이터(`starter_program`, `reference_solutions`)·테스트 견본·향후 Creator SDK가 같은 형식을 쓴다.
- 고정 `node_id`는 강조·추적·실패 위치·힌트(`highlight_nodes`)의 공통 열쇠다(REQ-EXEC-014·902).
- 명시적 스택 VM은 한 단계 실행·취소·한도를 "루프를 언제 멈추나"라는 한 가지 문제로 줄인다. 스택이 데이터라 깊이 제한이 정확하다(REQ-EXEC-903).
- 단위 명령은 시뮬레이션(1칸 이동만)과 애니메이션(1칸 걷기)을 단순하게 하고 "명령 실행 횟수"(원문 §8)를 명확히 센다.

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| 재귀 트리 워커 + `await` | D-007 위반. Step·취소·한도를 따로 구현, 스택 넘침, 늦은 콜백 문제 |
| 바이트코드로 컴파일 후 실행 | 강조·추적을 위해 바이트코드 → node_id 대응표가 또 필요. 프로그램이 작아(≤300 노드) 성능 이득이 없다 |
| Godot `Expression`/GDScript 생성 후 실행 | 보안(임의 코드), 한 단계 실행 불가, 블록 UI와 강하게 묶임 |
| 노드 ID를 배열 위치로 | 블록을 끼워 넣으면 모든 ID가 바뀌어 강조·힌트가 어긋남 |
| 노드 ID를 UUID로 | 사람이 읽기 어렵고 JSON 견본 작성이 불편. 프로그램 안 유일성이면 충분 |

## 결과

- 장점: 같은 엔진으로 모든 실행 모드, 정확한 한도, headless 테스트, 데이터 재사용(초안·해답·SDK).
- 단점: VM 상태 기계가 재귀 구현보다 코드가 길다. CODING_ENGINE이 프레임 구조·처리기 표를 자세히 정해야 한다.
- 후속 작업(B1): 처리기 표, 단계 경계(Step 단위) 정의, 검증 규칙 추가 목록, 실패 코드·문구 매핑, `repeat_forever` 목표 확인 시점(U-DM-14), 기본 한도 값(U-DM-13).

## 관련 REQ·문서

- REQ-EXEC-001~005·008·009·011~015·019~021·902·903, REQ-BLOCK-010·027~039·903, REQ-ARCH-025·026
- BRIEF D-006·D-007·D-018·D-027, DATA_MODEL §4·§5·§7.11·§10, ARCHITECTURE §5.11·§6.3·§6.4, ADR-0004

## 개정 이력

- 개정(2026-11-28, I1 통합 — 결정 유지): ExecutionController 상태를 `FINISHED` 하나에서 **`ENDING`(연출 재생)·`SUCCEEDED`·`FAILED`** 로 나누고 **`CLOSED`**(세션 닫힘)를 더한다 — 전이 표 정본 CODING_ENGINE §6.1·§6.2. 공개 API 추가: `prepare(…, options: RunOptions)`, `pause(reason)`/`resume(reason)`, `close()`, `get_last_report()`, `is_editing_locked()`, 신호 `run_started(generation, started_by)`(ARCHITECTURE §5.11).
- 개정(2026-11-28): 결정 5의 한도 값 확정(CODING_ENGINE §7.1) — `max_steps` 10000 · `max_commands` 300 · `max_call_depth` 16 · `max_run_ms` 240000(**1배속 환산**, 일시정지·연출 제외) · `frame_step_budget` 200(최소 10). 반복 머리에서 같은 전체 상태가 되풀이되면 한도 전에 **`endless_loop`** 종료 실패(항상 켬). 엔진 내부 불변식 위반은 `internal_error`.
- 개정(2026-11-28): StepResult에 `phase`·`statement_id`·`value`·`branch`·`iteration`·`iteration_total`·`call_stack`·`visible` 추가, 인터프리터 조회 `get_current_statement_id()`·`is_inside_forever()`·`get_variables()`·`get_call_stack()`(CODING_ENGINE AMP-2). 보이는 단계(Step 1회) = 문장 블록 1개 진입 또는 단위 명령 1개.
