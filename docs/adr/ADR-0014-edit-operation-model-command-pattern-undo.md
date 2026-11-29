# ADR-0014: 편집 연산 모델 — 명령 패턴 · 실행 취소 · 드래그/탭 공통 연산

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-28
- **작성**: B1 코딩 엔진 설계자
- **근거 자료**: `docs/coding-system/CODING_ENGINE.md` §3, §2.5, §4 / `DATA_MODEL.md` §5.2(`next_node_seq` — ID 재사용 금지), §5.3(`locked`·`ui`) / ADR-0005 / 원문 §2.3-A, §4.1-B

## 맥락

- 원문 §2.3-A: "블록을 드래그하거나 선택해서 연결". 원문 §4.1-B: "블록 UI를 변경하더라도 실행 엔진은 영향을 받지 않아야 한다". REQ-BLOCK-040: BlockEditor는 ProgramModel만 만들고 고친다.
- 실행 강조·실패 표시·힌트는 `node_id`로 블록을 가리킨다(D-006). 편집·되돌리기 뒤에도 같은 블록은 같은 ID여야 한다.
- 대상 아이는 드래그가 서툴 수 있다(PRD 페르소나 A) — 탭만으로도 프로그램을 만들 수 있어야 한다. 실수를 쉽게 되돌릴 수 있어야 한다.

## 결정

1. 모든 프로그램 변경은 **`EditOp` 값 객체**(Insert·Move·Remove·SetParam·Wrap·Unwrap·Duplicate·함수/변수 선언·Composite)로 표현하고 `ProgramModel.apply(op)`로만 적용한다. 적용 때 **역연산**을 만들어 실행 취소 스택(100단계)에 넣는다.
2. **드래그와 탭은 같은 연산을 만든다**: 둘의 차이는 자리(`SlotAddress`)를 고르는 방법뿐(포인터 아래 유효 대상 vs 삽입 커서 ED-CUR). 판정(어디에 놓을 수 있나)은 domain `ProgramModel.drop_targets()` + `BlockRegistry.can_place()` 한 곳.
3. **node_id는 다시 쓰지 않는다**: `next_node_seq`는 줄지 않고, 삭제를 되돌리면 같은 ID가 돌아온다. 옮기기는 ID를 유지한다.
4. **떠 있는 블록 없음**: AST 밖 블록은 존재하지 않는다. 놓을 수 없는 곳에 놓으면 연산이 생기지 않는다(블록이 돌아감). 삭제는 휴지통·버튼으로만.
5. 실행 중(RUNNING·STEPPING·WAITING·PAUSED·ENDING)에는 `set_read_only(true)` — 편집·되돌리기 모두 `edit_locked`.
6. 숫자 칸은 `value_number`로 자동 채우고, 이 블록은 블록 수에 세지 않는다(리터럴과 같은 취급).
7. AST에 화면 좌표를 두지 않는다. 편집기 전용 정보는 `node.ui`·`program.meta`에만.

## 근거

- 명령 패턴은 실행 취소·다시 실행·연산 합치기(슬라이더)·원자적 묶음(Composite)을 한 구조로 해결하고, 각 연산을 단위 테스트(PM-T01~T26)로 고정할 수 있다.
- 입력 방식이 연산으로 수렴하므로 블록 UI(모양·배치·드래그 구현)를 바꿔도 domain 규칙·AST·검증·VM이 그대로다 — 원문 §4.1-B를 구조로 보장.
- ID 고정은 강조·실패 위치·힌트·실행 기록이 편집을 넘어 안정적이게 한다(REQ-EXEC-902).
- 떠 있는 블록이 없으면 "놓았는데 실행 안 되는 블록" 혼란이 없다.

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| 편집 전후 전체 AST 스냅숏으로 되돌리기 | 단순하지만 연산 합치기·변경 알림(어느 블록이 바뀌었나)이 어렵고, 큰 프로그램에서 메모리 낭비 |
| 화면(Control) 트리를 진실로 두고 실행 때 AST로 변환 | UI 변경이 엔진에 새어 듦(원문 §4.1-B 위반), 테스트에 화면 필요 |
| 떠 있는 블록(작업대) 허용 | AST 형식(DM §5)에 자리가 없고, 아이가 "왜 안 움직이지?"를 겪는다 |
| node_id를 배열 위치·매번 재발급 | 편집마다 강조·힌트가 어긋남(ADR-0005에서도 기각) |
| 실행 중에도 편집 허용(복사본이므로 안전) | 기술적으로는 가능하지만 보는 블록과 실행 중인 블록이 달라져 아이가 혼란 |

## 결과

- 장점: 입력 방식·UI와 무관한 단일 편집 규칙, 안정된 ID, 쉬운 되돌리기, 탭만으로 완성 가능.
- 단점: 연산마다 역연산을 정확히 구현해야 한다(테스트로 보완). 삽입 커서 규칙(ED-CUR)은 플레이테스트로 다듬어야 한다.
- 후속: UI_UX_SPEC이 커서·드롭 대상·거절 피드백의 그림을 정한다. ARCHITECTURE 변경 제안 AMP-1(`can_place` 부모 인수)·AMP-9(편집기 금지 참조 계층 규칙).

## 관련 REQ·문서

- REQ-BLOCK-002·003·033·040·041, REQ-EXEC-001·018·902, REQ-PROC-131
- CODING_ENGINE §2.5·§3·§13.2, DATA_MODEL §5, ARCHITECTURE §3.2, ADR-0005

## 개정 이력

- 개정(2026-11-28, 수정 라운드 1 — 결정 유지): 결과 절 후속의 ARCHITECTURE 변경 제안 **AMP-1**(`can_place(block_id, parent_block_id, slot)` + `can_place_in_input`)은 ARCHITECTURE v0.3 §3.2·§5.11에, **AMP-9**(편집기 → 실행 엔진 참조 금지)는 ARCHITECTURE v0.3 §2.4 계층 검사 규칙 **R-14**(TEST_PLAN LC-T16)로 반영됐다.
- 개정(2026-11-28): 결정 5의 "WAITING"은 실행 상태 `WAITING_PRESENTATION`이다(ARCHITECTURE v0.3 §5.11 enum, 편집 잠금 = `is_editing_locked()`). 근거 절의 "실행 취소·다시 실행"은 편집 연산의 **되돌리기 / 다시하기(undo / redo)**를 말한다 — 실행 버튼 "다시 실행"(Restart, 원문 §5.3 재시작)과 다르다(UI_UX_SPEC §5.7 표기, CODING_ENGINE §3.7).
- 개정(2026-11-28): 결정 6 보충 — 스테이지 `palette.input_limits`(DATA_MODEL v0.3 §7.6)가 블록 입력 리터럴 범위를 좁히면 `SetParam`은 좁힌 범위 안의 값만 만들고, `min == max`이면 편집기가 숫자 칩을 숨긴다(CODING_ENGINE §3.8). 블록 정의와 블록 수 규칙은 그대로다.
