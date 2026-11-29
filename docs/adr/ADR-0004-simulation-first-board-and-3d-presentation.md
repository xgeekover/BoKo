# ADR-0004: 시뮬레이션 우선 — 순수 보드 시뮬레이션이 결과를 정하고 3D 표현은 이벤트를 따라간다

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-28
- **작성**: A2 아키텍트
- **근거 자료**: BRIEF D-005, `ARCHITECTURE.md` §3.2·§5.2·§5.3·§6.3·§6.4·§9, `DATA_MODEL.md` §6·§10

## 맥락

- 원문 흐름은 "Program Interpreter → Command Dispatcher → 3D Character Controller"이고, 방식 B는 "캐릭터가 3D 공간에서 실제 행동을 수행", "잘못된 명령으로 실패했을 때 원인을 확인", "실행 중 게임 상태가 변경되면 안전하게 처리"를 요구한다(원문 §2.3-B, §4.1-B, §5.3).
- 퍼즐 결과를 3D 물리(충돌·중력)로 정하면 프레임 속도·부동소수 오차에 따라 결과가 달라질 수 있고, 화면 없이 테스트할 수 없으며, 실패 원인을 "어느 칸·어느 블록"으로 정확히 말하기 어렵다.
- D-021은 모든 스테이지의 기준 해답을 자동 테스트로 검증하라고 한다 — 수십 개 스테이지를 화면 없이 빠르게 돌려야 한다.

## 결정

1. 퍼즐 결과는 **`BoardSimulation`**(domain, Node 없음)이 격자 위에서 결정적으로 계산한다. 규칙은 `MechanicRegistry`(DATA_MODEL §6)가 준다.
2. 인터프리터는 `ProgramWorldPort`(domain 포트: `sense()`, `apply_command()`, `evaluate_goals()`, `snapshot()`, `restore()`)로만 월드를 본다. 실구현 = BoardSimulation.
3. `CommandDispatcher`(application)는 명령을 시뮬레이션에 **즉시** 적용해 `CommandOutcome`(SimulationEvent 목록·실패 정보)을 얻고, 그 이벤트를 `CommandPresenterPort.present(events, generation, command_seq)`로 표현 계층에 넘긴 뒤 `presentation_completed`를 기다렸다가 인터프리터를 이어 간다.
4. 표현 계층(`BoardPresenter`·`ActorView`·`CharacterRig`)은 이벤트를 애니메이션으로 **따라가기만** 한다 — 애니메이션이 빠르든 느리든 결과는 바뀌지 않는다. 캐릭터 이동은 노드에 묶인 Tween, 리그 애니메이션은 제자리(in-place).
5. 모든 표현 요청·완료는 **실행 세대 번호**를 단다. Stop·Reset·Restart·씬 전환 때 세대를 올리고, 세대가 다른 늦은 완료는 버린다.
6. 같은 VM과 시뮬레이션을 표현 없이 끝까지 돌리는 `HeadlessRunner`(**application** — `core/application/coding/headless_runner.gd`, `InstantPresenter`·`VirtualClock`으로 실제 화면과 같은 ExecutionController 경로를 돈다)를 둔다 — 기준 해답 검증·단위 테스트용.
7. 탐험 모드(허브)는 물리(`CharacterBody3D`)를 쓰지만 퍼즐 결과와 무관하다. 두 모드는 같은 CharacterRig를 쓴다(D-004, ADR-0010).

## 근거

- 결정적 시뮬레이션은 "같은 입력 100번 → 같은 이벤트열"(REQ-EXEC-901 수용 기준)을 보장한다.
- 실패 원인이 시뮬레이션 이벤트(`actor_fell{into:[1,1]}`, 원인 `node_id`)로 나오므로 아이에게 "이 블록에서, 이 칸에서, 이래서"를 정확히 보여 줄 수 있다(REQ-EXEC-016·017).
- 결과가 먼저 정해지므로 표현을 멈추거나 건너뛰거나 속도를 바꿔도 안전하다(REQ-EXEC-011·021·022).
- headless로 전 스테이지 해답을 몇 초 안에 검증할 수 있다(D-021).

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| 3D 물리·충돌로 퍼즐 결과 결정 | 비결정성(프레임·부동소수), headless 테스트 불가, 실패 원인 설명 부정확 |
| 인터프리터가 3D 캐릭터 노드를 직접 호출(`await` 애니메이션) | D-007(재귀·await 없음) 위반, 원문 §4.1-B "엔진과 3D 캐릭터 분리" 위반, 씬 전환 중 늦은 콜백 처리 어려움 |
| 표현이 끝난 뒤 시뮬레이션 적용 | 표현 실패·취소가 결과에 영향을 준다. 감지(`sense_blocked`)가 애니메이션 진행 상태에 묶인다 |
| 프로그램 전체를 먼저 시뮬레이션하고 결과를 한꺼번에 재생 | 한 단계 실행(Step)·실행 중 상태 표시·무한 반복 중 취소와 맞지 않는다. 다만 HeadlessRunner로 같은 결과를 얻을 수 있어 테스트에는 이 방식을 쓴다 |

## 결과

- 장점: 결정성·테스트성·정확한 실패 설명·안전한 취소. 아트·애니메이션 교체가 퍼즐 규칙에 영향 없음.
- 단점: 퍼즐 규칙과 3D 표현을 따로 맞춰야 한다(예: 높이 차 표현). 통합 테스트로 "3D 최종 위치 == 시뮬레이션 최종 칸"을 확인한다(REQ-EXEC-010).
- 후속 작업: B1(CODING_ENGINE)이 명령 의미·감지 의미·실패 코드 목록을 확정(DATA_MODEL U-DM-01·02). Phase 3에서 BRIEF §5의 메커닉 **전부**를 구현(Phase 5에서 Core 변경 0을 지키기 위해).

## 관련 REQ·문서

- REQ-EXEC-006·007·010·011·016·017·021·022·901, REQ-MODE-902·903, REQ-ARCH-007·025
- BRIEF D-004·D-005·D-021, ARCHITECTURE §5.2·§5.3·§6.3·§6.4, DATA_MODEL §6·§10, ADR-0005, ADR-0010

## 개정 이력

- 개정(2026-11-28, I1 통합 — 결정 유지): D-031로 보드에 **전역 `tick`**(단위 명령 1개 = 1틱, 명령 처리 맨 처음 `tick += 1`)이 생겼고 `timed_platform`(구름 발판) 판정에 쓰인다 — 결정성은 그대로(틱도 명령열로만 정해짐). 서 있던 구름이 틱이 넘어갈 때 사라지면 `fell_void`, `sense_blocked`는 다음 이동이 판정될 틱(`tick + 1`) 기준(DATA_MODEL §6.3 TP-1~TP-8).
- 개정(2026-11-28): `ProgramWorldPort`에 `state_key() -> String`(무한 반복 감지 열쇠, `tick mod L` 포함 — L은 보드만 앎)을 **필수** 메서드로 추가(ARCHITECTURE §5.2).
- 개정(2026-11-28): 결정 6의 `HeadlessRunner`는 **application** 계층(`core/application/coding/headless_runner.gd`)이다 — 실제 화면과 같은 ExecutionController 경로를 `InstantPresenter`·`VirtualClock`(제품 코드)으로 돌리므로 domain에 둘 수 없다(정본 모순 INT-1 수정, CODING_ENGINE §6.7·MODULE_SYSTEM §3.7). 표현 포트의 사용자는 CommandDispatcher 하나(`present_outcome`·`cancel`·`sync_to`·`set_speed`도 디스패처 경유).
- 개정(2026-11-29, 수정 라운드 2 — 결정 유지, ARCH_REVIEW AR3-019·AR3-020): ① 결정 6 본문에 남아 있던 `HeadlessRunner(domain)`을 **application**으로 고쳤다(2026-11-28 개정 줄의 내용을 본문에 반영 — ADR만 읽는 구현자가 domain에 두지 않게). 위 개정 줄은 이력으로 남긴다 ② `state_key()`의 **정의**를 고정: `snapshot().to_dict()`에서 `tick`만 `tick mod L`로 바꾼 정규 직렬화(별도 직렬화 금지) — 무한 반복 감지의 정당성이 `BoardSnapshot` 완전성(restore 뒤 계속 == 연속 실행) 하나에 기대게 했다(ARCHITECTURE §5.2, DATA_MODEL §6.3 TP-7·§10.5). 속성 테스트는 CODING_ENGINE §13.
